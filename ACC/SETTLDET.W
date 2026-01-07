&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: acc\SettlDet.w
Description: Settlement Details
 Parameters: Input BUFFER UNPAID
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER    BUFFER UNPAID FOR UNPAID.
&ELSE
FIND UNPAID WHERE UNPAID.ReferCode = "POL#" 
              AND UNPAID.SerialNo  = 22 NO-LOCK NO-ERROR.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work      AS CHAR NO-UNDO.
DEF VAR LI_Work      AS INT  NO-UNDO.
DEF VAR LL_Work      AS LOG  NO-UNDO.
DEF VAR LC_ReferCode AS CHAR NO-UNDO.
DEF VAR LI_Serial    AS INT  NO-UNDO.
DEF VAR LC_Cur4      AS CHAR NO-UNDO.
DEF VAR LC_CurLC     AS CHAR NO-UNDO.
DEF VAR LC_CurCC     AS CHAR NO-UNDO.
DEF VAR LI_Fiscal    AS INT  NO-UNDO.
DEF VAR LI_DocNo     AS INT  NO-UNDO.
DEF VAR LC_Program   AS CHAR NO-UNDO.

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
&Scoped-define INTERNAL-TABLES CFLOWSTL CFLOWTRN CFLOWDET CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CFLOWTRN.CFDate ~
(String (CFLOWSTL.CFYear,"9999")  +  "/"  +  substr(String(CFLOWSTL.CFDocNo, "999999999"),1,2) + "-" + substr(String(CFLOWSTL.CFDocNo, "999999999"),3)) ~
CURRENCY.Cur_Short CFLOWSTL.OCPaid CFLOWSTL.FCPaid ~
IF INDEX("5C", CFLOWDET.CFStatus) > 0 Then "Y" ELSE "" 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CFLOWSTL ~
      WHERE CFLOWSTL.ReferCode = LC_ReferCode ~
 AND CFLOWSTL.SerialNo = LI_Serial NO-LOCK, ~
      EACH CFLOWTRN OF CFLOWSTL NO-LOCK, ~
      EACH CFLOWDET OF CFLOWTRN NO-LOCK, ~
      EACH CURRENCY OF CFLOWSTL NO-LOCK ~
    BY CFLOWTRN.CFDate DESCENDING ~
       BY CFLOWSTL.CFYear DESCENDING ~
        BY CFLOWSTL.CFDocNo DESCENDING
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CFLOWSTL ~
      WHERE CFLOWSTL.ReferCode = LC_ReferCode ~
 AND CFLOWSTL.SerialNo = LI_Serial NO-LOCK, ~
      EACH CFLOWTRN OF CFLOWSTL NO-LOCK, ~
      EACH CFLOWDET OF CFLOWTRN NO-LOCK, ~
      EACH CURRENCY OF CFLOWSTL NO-LOCK ~
    BY CFLOWTRN.CFDate DESCENDING ~
       BY CFLOWSTL.CFYear DESCENDING ~
        BY CFLOWSTL.CFDocNo DESCENDING.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CFLOWSTL CFLOWTRN CFLOWDET CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CFLOWSTL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CFLOWTRN
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CFLOWDET
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CFLOWTRN.CFType CFLOWTRN.CFMode ~
CFLOWDET.CFStatus 
&Scoped-define ENABLED-TABLES CFLOWTRN CFLOWDET
&Scoped-define FIRST-ENABLED-TABLE CFLOWTRN
&Scoped-define SECOND-ENABLED-TABLE CFLOWDET
&Scoped-Define ENABLED-OBJECTS MAIN-BRW Bn_Print Btn_OK Bn_ShowSettlement 
&Scoped-Define DISPLAYED-FIELDS CFLOWTRN.CFType CFLOWTRN.CFMode ~
CFLOWTRN.OCAmount CFLOWDET.CFStatus UNPAID.ReferCode UNPAID.SerialNo ~
UNPAID.Product UNPAID.Policy_No UNPAID.TotalFC UNPAID.TotalLC ~
UNPAID.UnclearedFC UNPAID.PaidLC UNPAID.PaidFC 
&Scoped-define DISPLAYED-TABLES CFLOWTRN CFLOWDET UNPAID
&Scoped-define FIRST-DISPLAYED-TABLE CFLOWTRN
&Scoped-define SECOND-DISPLAYED-TABLE CFLOWDET
&Scoped-define THIRD-DISPLAYED-TABLE UNPAID
&Scoped-Define DISPLAYED-OBJECTS LC_CurDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-1 LC_CheckStatus CFLOWDET.ChkNo CFLOWDET.ChkDate ~
CFLOWDET.CFStatus CFLOWDET.Drawee LC_Drawee CURRENCY.Cur_Short ~
CFLOWDET.Drawer LD_OC_Amt CFLOWDET.BankNo LC_Clearing CFLOWDET.ValueDate ~
CFLOWDET.ClearSession CFLOWDET.CC_Amt CFLOWDET.LC_Amt LD_CashAmt 
&Scoped-define List-2 CFLOWDET.BankNo LC_Clearing CFLOWDET.ClearSession 
&Scoped-define List-3 RECT-3 CFLOWTRN.PIN CFLOWTRN.PIN_Seq LC_AccName 
&Scoped-define List-6 CFLOWDET.SignedBy 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Setllement Details".

DEFINE BUTTON Bn_ShowSettlement 
     LABEL "&Show Settlement Details":L 
     SIZE 25.8 BY 1.14 TOOLTIP "Show Selected Settlement Details"
     FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Done"
     BGCOLOR 8 .

DEFINE VARIABLE LC_AccName AS CHARACTER FORMAT "X(256)":U 
     LABEL "A/c Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 85.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CheckStatus AS CHARACTER FORMAT "X(256)":U INITIAL " CANCELLED" 
     VIEW-AS FILL-IN 
     SIZE 23.2 BY 1.19
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Clearing AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 53.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 35 BY .62
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Document AS CHARACTER FORMAT " X(256)":U 
     LABEL "Document" 
      VIEW-AS TEXT 
     SIZE 25 BY .62 TOOLTIP "Document no."
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Drawee AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 47.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_CashAmt AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Cash Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LD_OC_Amt AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Check Amt" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.2 BY 1.05
     BGCOLOR 14 FGCOLOR 4 .

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.8 BY 7.81.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.8 BY 6.33.

DEFINE RECTANGLE RECT-152
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.6 BY 6.33.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 40 BY 13.29.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.4 BY 2.71.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      CFLOWSTL, 
      CFLOWTRN, 
      CFLOWDET, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CFLOWTRN.CFDate COLUMN-LABEL "Settled on" FORMAT "99/99/9999":U
            WIDTH 11 COLUMN-FGCOLOR 4
      (String (CFLOWSTL.CFYear,"9999")  +  "/"  +  substr(String(CFLOWSTL.CFDocNo, "999999999"),1,2) + "-" + substr(String(CFLOWSTL.CFDocNo, "999999999"),3)) COLUMN-LABEL "Document No" FORMAT "X(19)":U
            WIDTH 18 COLUMN-FGCOLOR 4
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)":U WIDTH 5.6
            COLUMN-FGCOLOR 3
      CFLOWSTL.OCPaid COLUMN-LABEL "Settled amount" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 19
      CFLOWSTL.FCPaid COLUMN-LABEL "Settled amt in FC" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 19
      IF INDEX("5C", CFLOWDET.CFStatus) > 0 Then "Y" ELSE "" COLUMN-LABEL "Can" FORMAT "X(2)":U
            WIDTH 5
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 84.5 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     CFLOWTRN.CFType AT ROW 3 COL 88 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Collection", "I":U,
"Payment", "O":U,
"Clearing", "L":U
          SIZE 17.6 BY 4 TOOLTIP "Transaction Type"
          FGCOLOR 1 FONT 23
     CFLOWTRN.CFMode AT ROW 3.24 COL 106.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Cash", "C":U,
"Check", "K":U,
"Transfer", "T":U,
"In Account", "A":U,
"Clearing", "L":U
          SIZE 18.8 BY 5.57 TOOLTIP "Settement Mode"
          FGCOLOR 4 FONT 23
     MAIN-BRW AT ROW 5.67 COL 2.4 HELP
          "Settlements"
     CFLOWTRN.OCAmount AT ROW 9.52 COL 98 COLON-ALIGNED
          LABEL "WWWW"
          VIEW-AS FILL-IN 
          SIZE 25 BY 1.05 TOOLTIP "Settlement Amount"
          BGCOLOR 15 FGCOLOR 1 
     Bn_Print AT ROW 13 COL 114 HELP
          "Print Settlement Details"
     Btn_OK AT ROW 13 COL 120 HELP
          "Close Settlement Details window"
     Bn_ShowSettlement AT ROW 13.05 COL 87.2 HELP
          "Show Settlement Details"
     LC_CheckStatus AT ROW 14.76 COL 52 COLON-ALIGNED NO-LABEL
     CFLOWTRN.PIN AT ROW 14.81 COL 13.6 COLON-ALIGNED
          LABEL "A/c" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CFLOWDET.ChkNo AT ROW 14.81 COL 13.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 28 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CFLOWTRN.PIN_Seq AT ROW 14.81 COL 27.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CFLOWDET.ChkDate AT ROW 14.81 COL 85.2 COLON-ALIGNED
          LABEL "Dated"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CFLOWDET.CFStatus AT ROW 14.81 COL 103 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "on Hand", "1":U,
"in Bank a/c", "2":U,
"for Collection", "3":U,
"Cleared", "4":U,
"Returned", "5":U,
"Pending", "P":U,
"Issued", "I":U,
"Void", "V":U,
"Cancelled", "C":U,
"N/A", ""
          SIZE 22.2 BY 7.38 TOOLTIP "Check Status"
          FGCOLOR 1 FONT 4
     CFLOWDET.Drawee AT ROW 16.05 COL 13.8 COLON-ALIGNED
          LABEL "Drawn on"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_AccName AT ROW 16.05 COL 13.8 COLON-ALIGNED
     LC_Drawee AT ROW 16.05 COL 27.4 COLON-ALIGNED NO-LABEL
     CURRENCY.Cur_Short AT ROW 16.05 COL 75.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05 TOOLTIP "Check c/y"
          BGCOLOR 14 FGCOLOR 4 
     CFLOWDET.Drawer AT ROW 17.29 COL 13.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 47.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LD_OC_Amt AT ROW 17.29 COL 75.8 COLON-ALIGNED HELP
          "Amount in C/y"
     CFLOWDET.BankNo AT ROW 18.52 COL 13.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_Clearing AT ROW 18.52 COL 22 COLON-ALIGNED NO-LABEL
     CFLOWDET.ValueDate AT ROW 18.52 COL 85 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Main-Dlg
     CFLOWDET.ClearSession AT ROW 19.76 COL 13.8 COLON-ALIGNED
          LABEL "Session#"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CFLOWDET.CC_Amt AT ROW 19.81 COL 40.4 COLON-ALIGNED
          LABEL "Amount"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.4 BY 1.05 TOOLTIP "Check Amount in Control c/y"
          BGCOLOR 15 FGCOLOR 4 
     CFLOWDET.LC_Amt AT ROW 19.81 COL 75.8 COLON-ALIGNED
          LABEL "Amount"
          VIEW-AS FILL-IN NATIVE 
          SIZE 23.2 BY 1.05 TOOLTIP "Check Amount in Local c/y"
          BGCOLOR 15 FGCOLOR 4 
     CFLOWDET.SignedBy AT ROW 21 COL 13.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 44.8 BY 1.05
          BGCOLOR 7 FGCOLOR 11 FONT 4
     LD_CashAmt AT ROW 21.05 COL 75.8 COLON-ALIGNED HELP
          "Check Amount in C/y"
     UNPAID.ReferCode AT ROW 1.14 COL 14.2 COLON-ALIGNED FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 11 BY .62
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.SerialNo AT ROW 1.14 COL 25.4 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_CurDesc AT ROW 1.14 COL 48.8 COLON-ALIGNED
     LC_Document AT ROW 1.43 COL 98 COLON-ALIGNED
     UNPAID.Product AT ROW 1.86 COL 14.2 COLON-ALIGNED
          LABEL "Policy no" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 11 BY .62
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.Policy_No AT ROW 1.86 COL 25.4 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.TotalFC AT ROW 1.86 COL 60.4 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.TotalLC AT ROW 2.57 COL 14.2 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 25.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.UnclearedFC AT ROW 2.57 COL 60.4 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23.6 BY .62 TOOLTIP "Due to Uncleared Checks"
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.PaidLC AT ROW 3.29 COL 14.2 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 25.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     UNPAID.PaidFC AT ROW 3.29 COL 60.4 COLON-ALIGNED FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 23.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RECT-152 AT ROW 2.67 COL 105.8
     RECT-2 AT ROW 1.14 COL 86.4
     RECT-3 AT ROW 14.57 COL 2.6
     RECT-1 AT ROW 14.57 COL 2.6
     RECT-151 AT ROW 2.67 COL 86.4
     " Mode" VIEW-AS TEXT
          SIZE 7.2 BY .62 AT ROW 2.33 COL 107
          FONT 4
     " Operation" VIEW-AS TEXT
          SIZE 10.6 BY .62 AT ROW 2.33 COL 87.6
          FONT 4
     SPACE(29.19) SKIP(19.61)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "S  e  t  t  l  e  m  e  n  t  s":L.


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
/* BROWSE-TAB MAIN-BRW CFMode Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN CFLOWDET.BankNo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 2                                             */
ASSIGN 
       CFLOWDET.BankNo:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.CC_Amt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.CC_Amt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RADIO-SET CFLOWDET.CFStatus IN FRAME Main-Dlg
   1                                                                    */
/* SETTINGS FOR FILL-IN CFLOWDET.ChkDate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.ChkDate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.ChkNo IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CFLOWDET.ChkNo:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.ClearSession IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 2 EXP-LABEL                                   */
ASSIGN 
       CFLOWDET.ClearSession:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CURRENCY.Cur_Short:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.Drawee IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.Drawee:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.Drawer IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CFLOWDET.Drawer:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_AccName IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LC_AccName:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWDET.LC_Amt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       CFLOWDET.LC_Amt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_CheckStatus IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_CheckStatus:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_Clearing IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1 2                                             */
ASSIGN 
       LC_Clearing:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Document IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Document:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_Drawee IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_Drawee:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_CashAmt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LD_CashAmt:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_OC_Amt IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LD_OC_Amt:HIDDEN IN FRAME Main-Dlg           = TRUE.

ASSIGN 
       MAIN-BRW:COLUMN-RESIZABLE IN FRAME Main-Dlg       = TRUE.

/* SETTINGS FOR FILL-IN CFLOWTRN.OCAmount IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN UNPAID.PaidFC IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN UNPAID.PaidLC IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN CFLOWTRN.PIN IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       CFLOWTRN.PIN:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN CFLOWTRN.PIN_Seq IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       CFLOWTRN.PIN_Seq:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.Policy_No IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN UNPAID.Product IN FRAME Main-Dlg
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE 1                                                          */
ASSIGN 
       RECT-1:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-151 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-152 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE 3                                                          */
ASSIGN 
       RECT-3:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.ReferCode IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN UNPAID.SerialNo IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN CFLOWDET.SignedBy IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       CFLOWDET.SignedBy:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN UNPAID.TotalFC IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN UNPAID.TotalLC IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN UNPAID.UnclearedFC IN FRAME Main-Dlg
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN CFLOWDET.ValueDate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       CFLOWDET.ValueDate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CFLOWSTL,ims.CFLOWTRN OF ims.CFLOWSTL,ims.CFLOWDET OF ims.CFLOWTRN,ims.CURRENCY OF ims.CFLOWSTL"
     _Options          = "NO-LOCK"
     _OrdList          = "sna.CFLOWTRN.CFDate|no,sna.CFLOWSTL.CFYear|no,sna.CFLOWSTL.CFDocNo|no"
     _Where[1]         = "CFLOWSTL.ReferCode = LC_ReferCode
 AND CFLOWSTL.SerialNo = LI_Serial"
     _FldNameList[1]   > ims.CFLOWTRN.CFDate
"CFLOWTRN.CFDate" "Settled on" ? "date" ? 4 ? ? ? ? no ? no no "11" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(String (CFLOWSTL.CFYear,""9999"")  +  ""/""  +  substr(String(CFLOWSTL.CFDocNo, ""999999999""),1,2) + ""-"" + substr(String(CFLOWSTL.CFDocNo, ""999999999""),3))" "Document No" "X(19)" ? ? 4 ? ? ? ? no ? no no "18" yes no no "U" "" ""
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" ? 3 ? ? ? ? no ? no no "5.6" yes no no "U" "" ""
     _FldNameList[4]   > ims.CFLOWSTL.OCPaid
"CFLOWSTL.OCPaid" "Settled amount" ? "decimal" ? ? ? ? ? ? no ? no no "19" yes no no "U" "" ""
     _FldNameList[5]   > ims.CFLOWSTL.FCPaid
"CFLOWSTL.FCPaid" "Settled amt in FC" ? "decimal" ? ? ? ? ? ? no ? no no "19" yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"IF INDEX(""5C"", CFLOWDET.CFStatus) > 0 Then ""Y"" ELSE """"" "Can" "X(2)" ? ? ? ? ? ? ? no "Is Cancelled" no no "5" yes no no "U" "" ""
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
ON ALT-ENTER OF FRAME Main-Dlg /* S  e  t  t  l  e  m  e  n  t  s */
DO:
   APPLY "CHOOSE" TO Btn_OK.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* S  e  t  t  l  e  m  e  n  t  s */
DO:
  APPLY "GO" TO FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print Main-Dlg
ON CHOOSE OF Bn_Print IN FRAME Main-Dlg /* Print */
DO:
   IF AVAILABLE CFLOWTRN THEN
      RUN PrintStlDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ShowSettlement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ShowSettlement Main-Dlg
ON CHOOSE OF Bn_ShowSettlement IN FRAME Main-Dlg /* Show Settlement Details */
DO:
   ASSIGN LI_Fiscal = CFLOWTRN.CFYear
          LI_DocNo  = CFLOWTRN.CFDocNo.
   RUN acc\SettlOpr.w (LI_Fiscal, LI_DocNo).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CFLOWTRN.CFMode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CFLOWTRN.CFMode Main-Dlg
ON VALUE-CHANGED OF CFLOWTRN.CFMode IN FRAME Main-Dlg /* Mode */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CFLOWDET.CFStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CFLOWDET.CFStatus Main-Dlg
ON VALUE-CHANGED OF CFLOWDET.CFStatus IN FRAME Main-Dlg /* Status */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CFLOWTRN.CFType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CFLOWTRN.CFType Main-Dlg
ON VALUE-CHANGED OF CFLOWTRN.CFType IN FRAME Main-Dlg /* Flow */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ROW-DISPLAY OF MAIN-BRW IN FRAME Main-Dlg
DO:
    IF AVAILABLE CFLOWSTL THEN DO WITH FRAME Main-Dlg:
        IF INDEX("5C", CFLOWDET.CFStatus) > 0 THEN DO:
            ASSIGN CFLOWSTL.FCPaid:BGCOLOR IN BROWSE MAIN-BRW = 12.
        END.
    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE CFLOWSTL THEN DO WITH FRAME Main-Dlg:
      ASSIGN CFLOWTRN.OCAmount:LABEL   = CURRENCY.Cur_Short
             CFLOWTRN.OCAmount:FGCOLOR = (IF CFLOWTRN.CFType = "O" THEN 12 ELSE 1)
             LC_CheckStatus = ""
             LC_CheckStatus:BGCOLOR = 8
             LC_CheckStatus:TOOLTIP = ""
             LC_WORK = String(CFLOWTRN.CFDocNo, "999999999")
             LC_Document = STRING(CFLOWTRN.CFYear,"9999") + "/" +
                           SUBSTR(LC_Work,1,2) + "-" + SUBSTR(LC_Work,3).
      DISPLAY LC_Document
              CFLOWTRN.OCAmount
              CFLOWTRN.CFMode 
              CFLOWTRN.CFType.
      IF CFLOWTRN.CFMode = "A" THEN DO:
         RUN lib\GetAcNam.p (CFLOWTRN.PIN, CFLOWTRN.PIN_Seq, no, OUTPUT LC_AccName).
         HIDE    {&LIST-1} {&LIST-2} CFLOWDET.SignedBy.
         DISPLAY {&LIST-3}.
      END.
      ELSE DO:
         HIDE    {&LIST-3} CFLOWDET.SignedBy.
      END.
      
      IF CFLOWTRN.CFMode = "K" THEN DO:
         ASSIGN LI_Work = INDEX("12345PIVC", CFLOWDET.CFStatus)
                CFLOWDET.SignedBy:LABEL = "Bills".
         IF LI_Work > 0 THEN
            ASSIGN LC_CheckStatus = 
             ENTRY(LI_Work," ON HAND, UNCLEARED, UNCLEARED, CLEARED, RETURNED, PENDING, ISSUED, V O I D, CANCELLED")
                   LC_CheckStatus:BGCOLOR = INTEGER(ENTRY(LI_Work,"3,4,4,1,12,2,9,2,12"))
                   LC_CheckStatus:TOOLTIP = (IF CFLOWTRN.CFType = "I" 
                                                THEN "Collected Check Status" 
                                                ELSE "Our Check Status"). 

         ELSE
            ASSIGN LC_CheckStatus = ""
                   LC_CheckStatus:BGCOLOR = 8
                   LC_CheckStatus:TOOLTIP = "".
         DISPLAY LC_CheckStatus.

         ASSIGN CFLOWDET.LC_Amt:LABEL = LC_CurLC
                CFLOWDET.CC_Amt:LABEL = LC_CurCC.
         RUN lib\GetPName.p (CFLOWDET.Drawee, no, OUTPUT LC_Drawee).
         
         IF CFLOWTRN.CFType = "I" THEN DO:
            ASSIGN CFLOWDET.Drawer:LABEL = "Drawer"
                   LD_CashAmt            = CFLOWDET.OC_Amt - CFLOWDET.CheckAmt
                   LD_OC_Amt             = CFLOWDET.CheckAmt
                   LD_OC_Amt:FGCOLOR     = 1
                   CURRENCY.Cur_Short:FGCOLOR = 1
                   LD_CashAmt:FGCOLOR    = (IF LD_CashAmt < 0 THEN 4 ELSE 11).
            FIND BANKS WHERE BANKS.BankNo = CFLOWDET.BankNo NO-LOCK NO-ERROR.
            IF NOT AVAILABLE BANKS THEN
               ASSIGN LC_Clearing = "** Error - Not Found **".
            ELSE
               RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_Clearing).
            DISPLAY {&LIST-1}
                    {&LIST-2}.
         END.
         ELSE DO:
            ASSIGN CFLOWDET.Drawer:LABEL = "Order of"
                   CFLOWDET.SignedBy:LABEL = "Signed by"
                   LD_OC_Amt:FGCOLOR     = 4
                   CURRENCY.Cur_Short:FGCOLOR = 4
                   LD_OC_Amt             = CFLOWDET.OC_Amt.
            DISPLAY {&LIST-1} CFLOWDET.SignedBy.
            HIDE {&LIST-2}.
         END.
      END.
      ELSE DO:
         HIDE {&LIST-1} {&LIST-2}.
         IF INDEX("5C", CFLOWDET.CFStatus) > 0 THEN DO:
            ASSIGN LC_CheckStatus = "CANCELLED"
                   LC_CheckStatus:BGCOLOR = 12
                   LC_CheckStatus:TOOLTIP = Entry(Index("CKTAL",CFLOWTRN.CFMode), "C a s h,Check,Transfer,in Account,Clearing"). 
            DISPLAY LC_CheckStatus.
         END.
      END.
      IF CFLOWTRN.CFMode = "C" THEN DO:
         ASSIGN CFLOWDET.Drawer:LABEL = "Name"
                CFLOWDET.SignedBy:LABEL = "Bills".
         DISPLAY CFLOWDET.Drawer
                CFLOWDET.SignedBy.
      END.
   END.
   ELSE DO WITH FRAME Main-Dlg.
      HIDE CFLOWTRN.CFType CFLOWTRN.CFMode CFLOWTRN.OCAmount CFLOWDET.CFStatus.
      DISABLE Bn_ShowSettlement Bn_Print.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".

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
   ASSIGN LC_ReferCode = UNPAID.ReferCode
          LI_Serial    = UNPAID.SerialNo.
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
   ASSIGN LC_CurCC   = ENTRY(2, LC_Work).
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   ASSIGN LC_CurLC   = ENTRY(2, LC_Work).
   RUN lib\GetCYDes.p (UNPAID.Cur_Code, no, OUTPUT LC_Work).
   ASSIGN LC_CurDesc = ENTRY(1, LC_Work)
          LC_Cur4    = ENTRY(2, LC_Work).
   DO WITH FRAME Main-Dlg:
      ASSIGN UNPAID.TotalFC:LABEL = "Due /"  + LC_Cur4
             UNPAID.PaidFC:LABEL  = "Paid /" + LC_Cur4
             UNPAID.UnclearedFC:LABEL = "Uncleared /" + LC_Cur4
             UNPAID.TotalLC:LABEL = "Due /"  + LC_CurLC
             UNPAID.PaidLC:LABEL  = "Paid /" + LC_CurLC
             LL_Work = CFLOWTRN.CFMode:MOVE-AFTER-TAB(MAIN-BRW:Handle)
             LL_Work = CFLOWTRN.CFType:MOVE-AFTER-TAB(CFLOWTRN.CFMode:Handle).

      RUN enable_UI.
      GET FIRST MAIN-BRW.
      IF AVAILABLE CFLOWSTL THEN DO:
         REPOSITION MAIN-BRW TO RECID RECID(CFLOWSTL) NO-ERROR.
      END.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_CurDesc 
      WITH FRAME Main-Dlg.
  IF AVAILABLE CFLOWDET THEN 
    DISPLAY CFLOWDET.CFStatus 
      WITH FRAME Main-Dlg.
  IF AVAILABLE CFLOWTRN THEN 
    DISPLAY CFLOWTRN.CFType CFLOWTRN.CFMode CFLOWTRN.OCAmount 
      WITH FRAME Main-Dlg.
  IF AVAILABLE UNPAID THEN 
    DISPLAY UNPAID.ReferCode UNPAID.SerialNo UNPAID.Product UNPAID.Policy_No 
          UNPAID.TotalFC UNPAID.TotalLC UNPAID.UnclearedFC UNPAID.PaidLC 
          UNPAID.PaidFC 
      WITH FRAME Main-Dlg.
  ENABLE CFLOWTRN.CFType CFLOWTRN.CFMode MAIN-BRW Bn_Print Btn_OK 
         Bn_ShowSettlement CFLOWDET.CFStatus 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintStlDetails Main-Dlg 
PROCEDURE PrintStlDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Filter    AS CHAR  NO-UNDO.
DEF VAR LC_Report    AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    FIND FIRST CFLOWDET OF CFLOWTRN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CFLOWDET THEN DO:
       MESSAGE "Could Not Find Settlement Detail Record!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    ASSIGN LC_Program = GetProgram("acc\reports\accrep.prl", GL_Develop)
           LC_Filter  = "CFLOWDET.CFYEAR = " + STRING(CFLOWDET.CFYEAR,"9999") + 
                        " AND CFLOWDET.CFDocNo = " + STRING(CFLOWDET.CFDocNo,"999999999").
    IF CFLOWTRN.CFType = "O" AND
       CFLOWTRN.CFMode = "K" THEN DO:
       LC_Report = "Check_Details".
    END.
    ELSE DO:
       LC_Report = "Settllement_Details".
    END.
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_Program SKIP
               " - Report:"  LC_Report SKIP
               " - Filter:"  LC_Filter.
    END.
    /* Call Report Engine Here */
    IF GL_NetWork THEN DO: 
       RUN util\R-Print.w (LC_Program,      /* Library Name */
                           LC_Report,       /* Report Name */
                           "Settlement Details...",
                           "O",           /* Override Filter */
                           LC_Filter,     /* Filter */
                           "",            /* Parameters */
                           0).            /* #Copies */
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

