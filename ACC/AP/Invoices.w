&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  acc\ap\Invoices.w
  Description:  Payable/Receivable Invoices
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  October 11, 1995

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE GL-OTHERS        "_GL-OTHERS"
&SCOPED-DEFINE GL-PAYABLE       "PAYABLE-OTHERS"
&SCOPED-DEFINE GL-RECEIVABLE    "RECEIVABLE-OTHERS"

&SCOPED-DEFINE MODULE           INVOICES
&SCOPED-DEFINE MAIN-TABLE       INVOICES
&SCOPED-DEFINE MAIN-KEY         INVOICES.ReferCode 
&SCOPED-DEFINE MAIN-KEY1        INVOICES.SerialNo
&SCOPED-DEFINE MAIN-LOG         INVOICES.ReferCode + "/" + Trim(String(INVOICES.SerialNo,">>>>>>>>9"))
&SCOPED-DEFINE MAIN-WHERE       WHERE INVOICES.InvType >= LC_FromType AND INVOICES.InvType <= LC_ToType AND INVOICES.IsPending = LL_Pending ~
 AND INVOICES.PIN >= LI_FromPIN AND INVOICES.PIN <= LI_ToPIN NO-LOCK, EACH CURRENCY OF INVOICES NO-LOCK, ~
 EACH PERSONS OF INVOICES
&SCOPED-DEFINE MAIN-BY-1        BY INVOICES.InvDate DESCENDING
&SCOPED-DEFINE MAIN-DISPLAY     LC_RefDesc LC_AcName LC_PINName LC_CYDesc INVOICES.Doc_No INVOICES.Fiscal_Year INVOICES.IsPending INVOICES.SerialNo INVOICES.Station_No INVOICES.TotalFC
&SCOPED-DEFINE MAIN-ADD-ONE     yes
&SCOPED-DEFINE MKL              INVOICES.InvType INVOICES.ReferCode INVOICES.Reference INVOICES.PIN
&SCOPED-DEFINE M-DESC           {&MAIN-LOG}
&SCOPED-DEFINE MKOFF            INVOICES.InvType:SENSITIVE = no INVOICES.ReferCode:SENSITIVE = no INVOICES.Reference:SENSITIVE = no INVOICES.PIN:SENSITIVE = no
/*&SCOPED-DEFINE M-ANXT-P       used for Add button   */
&SCOPED-DEFINE M-NXT-P          INVOICES.InvDesc
&SCOPED-DEFINE M-DEL-MSG        "Invoice: " + {&MAIN-LOG} SKIP(1) ~
    "Note: All of its Related Records will be Deleted too!" SKIP(1)~
    "Proceed with DELETE"

&SCOPED-DEFINE MAIN-VALIDATE    acc\ap\Invoices.vld
&SCOPED-DEFINE BACK-DATED-STNO  LI_BackDatedStno



/* &SCOPED-DEFINE MANDATORY-LIST     */

/* &SCOPED-DEFINE CALCULATOR-LIST    */

/* &SCOPED-DEFINE CALENDAR-LIST      */

&SCOPED-DEFINE CAPS-LIST      INVOICES.ReferCode, INVOICES.Reference

/* &SCOPED-DEFINE RETURN-LIST        */

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LI_FromPIN  AS INT      NO-UNDO.
DEF VAR LI_ToPIN    AS INT      NO-UNDO.
DEF VAR INVDET-REC  AS RECID    NO-UNDO.
DEF VAR LI_Error    AS INT      NO-UNDO.
DEF VAR LC_Error    AS CHAR     NO-UNDO.
DEF VAR LD_Total    AS DEC      NO-UNDO.
DEF VAR LC_FromType AS CHAR     NO-UNDO.
DEF VAR LC_ToType   AS CHAR     NO-UNDO.
DEF VAR LC_DefGLNO  AS CHAR     NO-UNDO.
DEF VAR LC_BegGLNO  AS CHAR     NO-UNDO.
DEF VAR LC_CanEdit  AS CHAR     NO-UNDO.
DEF VAR LL_FixdGLNO AS LOG      NO-UNDO.

DEF VAR LI_Cur           AS INT              NO-UNDO.
DEF VAR LI_CCur          AS INT              NO-UNDO.
DEF VAR LI_Doc_No        AS INT              NO-UNDO.
DEF VAR LI_DocDetail     AS INT              NO-UNDO.
DEF VAR LC_CCurCode      AS CHAR             NO-UNDO.
DEF VAR LC_CYCodes       AS CHAR EXTENT 99   NO-UNDO.
DEF VAR LD_CYRates       AS DEC  EXTENT 99   NO-UNDO.
DEF VAR LI_RoundTo       AS INT  EXTENT 99   NO-UNDO.
DEF VAR LD_TotDBLC       AS DEC              NO-UNDO.
DEF VAR LD_TotCRLC       AS DEC              NO-UNDO.
DEF VAR LC_OPCurCode     AS CHAR             NO-UNDO.
DEF VAR LR_HdrRecID      AS RECID            NO-UNDO.
DEF VAR LR_RecID         AS RECID            NO-UNDO.
DEF VAR LL_IsCash        AS LOG              NO-UNDO.

DEF VAR LC_Program       AS CHAR             NO-UNDO.
DEF VAR LC_Report        AS CHAR             NO-UNDO.
DEF VAR LC_Filter        AS CHAR             NO-UNDO.
DEF VAR LC_Type          AS CHAR             NO-UNDO.
DEF VAR LI_BackDatedStno As INT              NO-UNDO.
DEF VAR LI_StationNo     AS INT              NO-UNDO.
DEF VAR LD_DocDate       AS DATE             NO-UNDO.
DEF VAR LI_FirstMonth    AS INT              NO-UNDO.
DEF VAR LD_BackDate      AS DATE             NO-UNDO.
DEF VAR LL_CanDoIt       AS LOG              NO-UNDO.
DEF VAR LL_PostAll       AS LOG              NO-UNDO.
DEF VAR LL_LNLCFLow      AS LOG              NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES INVDET INVOICES CURRENCY PERSONS

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW INVDET.InvLine INVDET.ItemDesc ~
INVDET.AmtFC INVDET.GL_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH INVDET ~
      WHERE INVDET.ReferCode = INVOICES.ReferCode ~
 AND INVDET.SerialNo = INVOICES.SerialNo NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH INVDET ~
      WHERE INVDET.ReferCode = INVOICES.ReferCode ~
 AND INVDET.SerialNo = INVOICES.SerialNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW INVDET
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW INVDET


/* Definitions for BROWSE ITEMS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-ITEMS-BRW INVDET.InvLine ~
IF (INVOICES.InvType = "R") THEN ("CR") ELSE ("DB") INVDET.GL_No ~
INVDET.ItemDesc INVDET.ItemQty INVDET.UnitPrice INVDET.AmtFC 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ITEMS-BRW INVDET.ItemDesc ~
INVDET.ItemQty INVDET.UnitPrice INVDET.AmtFC 
&Scoped-define ENABLED-TABLES-IN-QUERY-ITEMS-BRW INVDET
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-ITEMS-BRW INVDET
&Scoped-define QUERY-STRING-ITEMS-BRW FOR EACH INVDET ~
      WHERE INVDET.ReferCode = INVOICES.ReferCode ~
 AND INVDET.SerialNo = INVOICES.SerialNo SHARE-LOCK
&Scoped-define OPEN-QUERY-ITEMS-BRW OPEN QUERY ITEMS-BRW FOR EACH INVDET ~
      WHERE INVDET.ReferCode = INVOICES.ReferCode ~
 AND INVDET.SerialNo = INVOICES.SerialNo SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-ITEMS-BRW INVDET
&Scoped-define FIRST-TABLE-IN-QUERY-ITEMS-BRW INVDET


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW INVOICES.ReferCode INVOICES.PIN ~
PERSONS.FirstName +  (IF (PERSONS.Father <>  "" ) THEN (  " " + PERSONS.Father) ELSE ("")) +  (IF (PERSONS.Family <>  "" ) THEN (" " + PERSONS.Family) ELSE ("")) ~
INVOICES.Reference INVOICES.InvDate ~
String(INVOICES.InvDate + INVOICES.NbrDays, "99/99/9999") ~
CURRENCY.Cur_Short +  " "  + Trim(String(INVOICES.TotalFC,">>>,>>>,>>>,>>9.99<")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH INVOICES ~
      WHERE INVOICES.InvType = LC_Type ~
 AND INVOICES.IsPending = LL_Pending ~
 AND INVOICES.PIN = LI_PIN NO-LOCK, ~
      EACH CURRENCY OF INVOICES NO-LOCK, ~
      EACH PERSONS OF INVOICES NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH INVOICES ~
      WHERE INVOICES.InvType = LC_Type ~
 AND INVOICES.IsPending = LL_Pending ~
 AND INVOICES.PIN = LI_PIN NO-LOCK, ~
      EACH CURRENCY OF INVOICES NO-LOCK, ~
      EACH PERSONS OF INVOICES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW INVOICES CURRENCY PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW INVOICES
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Definitions for FRAME MAIN-UPDATE-FRAME                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS INVOICES.IsCancelled 
&Scoped-define ENABLED-TABLES INVOICES
&Scoped-define FIRST-ENABLED-TABLE INVOICES
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done Bn_Generate Bn_GenerateAll Bn_Cancel Bn_Settle ~
Bn_Payments CB_Type LI_PIN LL_Pending MAIN-BRW LC_Details CHILD-BRW 
&Scoped-Define DISPLAYED-FIELDS INVOICES.SerialNo INVOICES.NbrDays ~
INVOICES.PIN_Seq INVOICES.Fiscal_Year INVOICES.Station_No INVOICES.Doc_No ~
INVOICES.IsCancelled INVOICES.TotalFC 
&Scoped-define DISPLAYED-TABLES INVOICES
&Scoped-define FIRST-DISPLAYED-TABLE INVOICES
&Scoped-Define DISPLAYED-OBJECTS CB_Type LI_PIN LC_Name LL_Pending ~
LL_IsBackDated LC_ReferenceDesc LC_Details LD_PayDate LC_Alert ~
LC_CurAccName LC_Status LC_CurDesc LD_PaidFC LD_UnclFC LD_OSFC LC_GLName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-5 INVOICES.SerialNo LC_ReferenceDesc LC_Details ~
INVOICES.NbrDays LD_PayDate LC_Alert INVOICES.PIN_Seq LC_CurAccName ~
INVOICES.Fiscal_Year INVOICES.Station_No INVOICES.Doc_No CHILD-BRW ~
LC_Status LC_CurDesc INVOICES.IsCancelled INVOICES.TotalFC LD_PaidFC ~
LD_UnclFC LD_OSFC ORDER-FILL LC_GLName 
&Scoped-define List-2 FI-From FI-To INVOICES.InvDate INVOICES.NbrDays ~
INVOICES.Cur_Code INVOICES.PIN_Seq INVOICES.InvDesc IncDate ExpDate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-MAIN-BRW 
       MENU-ITEM m_Print        LABEL "Print Voucher..."
       RULE
       MENU-ITEM m_ViewPINOnly  LABEL "View this PIN Invoices"
       MENU-ITEM m_View_All_Invoices LABEL "View All Invoices".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Cancel 
     LABEL "Cancel Invoice" 
     SIZE 19 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Generate 
     LABEL "Post Invoice" 
     SIZE 19 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_GenerateAll 
     LABEL "Post All Invoices" 
     SIZE 19 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Payments 
     LABEL "&Show Settlement(s)" 
     SIZE 20 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Settle 
     LABEL "Settle Invoice" 
     SIZE 19 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U INITIAL "Payable" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 2
     LIST-ITEMS "Payable","Receivable" 
     DROP-DOWN-LIST
     SIZE 20.2 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Details AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 76 BY 3.48 TOOLTIP "Invoice Description"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Alert AS CHARACTER FORMAT "X(256)":U INITIAL "Due in 999 day(s)" 
     VIEW-AS FILL-IN 
     SIZE 21.2 BY 1.05
     BGCOLOR 0 FGCOLOR 10 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurAccName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41.2 BY 1.05 TOOLTIP "Invoice type"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.2 BY 1.05 TOOLTIP "Invoice Currency"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLName AS CHARACTER FORMAT "X(256)":U 
     LABEL "G/Ledger" 
     VIEW-AS FILL-IN 
     SIZE 82 BY 1.05 TOOLTIP "Invoice type"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LNLPer AS CHARACTER FORMAT "X(256)":U 
     LABEL "Life/N Life%" 
      VIEW-AS TEXT 
     SIZE 29.2 BY .62 NO-UNDO.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN 
     SIZE 62.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ReferenceDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 54.2 BY 1.05 TOOLTIP "Invoice type"
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.14 TOOLTIP "Invoice Currency"
     BGCOLOR 8 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_OSFC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Outstanding" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PaidFC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Paid Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PayDate AS DATE FORMAT "99/99/9999":U 
     LABEL "on" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 0 FGCOLOR 10  NO-UNDO.

DEFINE VARIABLE LD_UnclFC AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Uncleared" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23.2 BY 1.05 TOOLTIP "Due to Uncleared Checks"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Invoices of PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3.4 BY 1.05
     FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44.6 BY 6.05.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 145.4 BY 1.76
     BGCOLOR 8 .

DEFINE VARIABLE LL_IsBackDated AS LOGICAL INITIAL no 
     LABEL "Is Back-Dated" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY .76
     FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Pending AS LOGICAL INITIAL yes 
     LABEL "Unposted" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.8 BY .86 TOOLTIP "Activate to List Unposted Invoices Only"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE BUTTON Bn_DelItem 
     LABEL "Delete Item" 
     SIZE 17.6 BY 1.14
     FONT 4.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON Bn_NewItem 
     LABEL "New Item" 
     SIZE 17.6 BY 1.14
     FONT 4.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ExpDate AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FI-From AS CHARACTER FORMAT "X(256)":U INITIAL "From" 
      VIEW-AS TEXT 
     SIZE 6 BY .62 NO-UNDO.

DEFINE VARIABLE FI-To AS CHARACTER FORMAT "X(256)":U INITIAL "To" 
      VIEW-AS TEXT 
     SIZE 6.8 BY .62 NO-UNDO.

DEFINE VARIABLE IncDate AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AcName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 69 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CYDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 23 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GLedger AS CHARACTER FORMAT "X(256)":U 
     LABEL "G/L" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 62.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RefDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 62.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.4 BY 1.81.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.6 BY 3.52.

DEFINE VARIABLE LL_BackDated AS LOGICAL INITIAL no 
     LABEL "Back-Dated Invoice" 
     VIEW-AS TOGGLE-BOX
     SIZE 25.8 BY .81 NO-UNDO.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 9  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 9  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CHILD-BRW FOR 
      INVDET SCROLLING.

DEFINE QUERY ITEMS-BRW FOR 
      INVDET SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      INVOICES, 
      CURRENCY, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      INVDET.InvLine FORMAT ">>9":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      INVDET.ItemDesc FORMAT "X(50)":U COLUMN-FONT 4
      INVDET.AmtFC COLUMN-LABEL "Amount in c/y" FORMAT "->>>,>>>,>>>,>>9.99<":U
      INVDET.GL_No COLUMN-LABEL "G/Ledger no" FORMAT "99-999-99.X":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 94.6 BY 6.1
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE ITEMS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ITEMS-BRW MAIN-WIN _STRUCTURED
  QUERY ITEMS-BRW SHARE-LOCK NO-WAIT DISPLAY
      INVDET.InvLine FORMAT ">>9":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      IF (INVOICES.InvType = "R") THEN ("CR") ELSE ("DB") COLUMN-LABEL "DB/CR" FORMAT " X(2)":U
      INVDET.GL_No COLUMN-LABEL "G/Ledger no" FORMAT "XX-XXX-XX.X":U
      INVDET.ItemDesc FORMAT "X(50)":U COLUMN-FONT 4
      INVDET.ItemQty FORMAT ">>>,>>9":U
      INVDET.UnitPrice COLUMN-LABEL " Unit Price" FORMAT ">>>,>>9.99<":U
      INVDET.AmtFC COLUMN-LABEL "Total Amount in C/y" FORMAT "->>>,>>>,>>>,>>9.99<":U
  ENABLE
      INVDET.ItemDesc
      INVDET.ItemQty
      INVDET.UnitPrice
      INVDET.AmtFC
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 126.2 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      INVOICES.ReferCode COLUMN-LABEL " Type" FORMAT "X(6)":U COLUMN-BGCOLOR 15
      INVOICES.PIN COLUMN-LABEL " Due From" FORMAT ">>>>>>>9":U
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      PERSONS.FirstName +  (IF (PERSONS.Father <>  "" ) THEN (  " " + PERSONS.Father) ELSE ("")) +  (IF (PERSONS.Family <>  "" ) THEN (" " + PERSONS.Family) ELSE ("")) COLUMN-LABEL "Full Name" FORMAT "X(47)":U
            COLUMN-FONT 4
      INVOICES.Reference FORMAT "X(20)":U
      INVOICES.InvDate FORMAT "99/99/9999":U
      String(INVOICES.InvDate + INVOICES.NbrDays, "99/99/9999") COLUMN-LABEL " Due Date" FORMAT "X(12)":U
      CURRENCY.Cur_Short +  " "  + Trim(String(INVOICES.TotalFC,">>>,>>>,>>>,>>9.99<")) COLUMN-LABEL "Amount Due" FORMAT "X(25)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 145 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 39.6 ROW 3.14
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     LL_BackDated AT ROW 4.81 COL 119.6
     FI-From AT ROW 6.91 COL 111.2 COLON-ALIGNED NO-LABEL
     FI-To AT ROW 8 COL 111.2 COLON-ALIGNED NO-LABEL
     INVOICES.InvType AT ROW 1.14 COL 3.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Payable", "P":U,
"Receivable", "R":U
          SIZE 18.8 BY 2.14
          FGCOLOR 4 FONT 23
     INVOICES.ReferCode AT ROW 1.14 COL 31.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Type"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_RefDesc AT ROW 1.14 COL 45.2 COLON-ALIGNED NO-LABEL
     INVOICES.SerialNo AT ROW 1.33 COL 118.2 COLON-ALIGNED
          LABEL "s/n" FORMAT " >>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Record s/n"
          BGCOLOR 7 FGCOLOR 11 
     INVOICES.PIN AT ROW 2.24 COL 31.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_PINName AT ROW 2.24 COL 45.2 COLON-ALIGNED NO-LABEL
     INVOICES.IsPending AT ROW 2.19 COL 120.2
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .81
          FGCOLOR 4 FONT 23
     INVOICES.Reference AT ROW 3.38 COL 31.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 30 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     INVOICES.InvDate AT ROW 3.38 COL 68.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Date"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     INVOICES.NbrDays AT ROW 3.38 COL 95.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Payable in" FORMAT ">>9 days"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     INVOICES.Fiscal_Year AT ROW 3.43 COL 118.2 COLON-ALIGNED
          LABEL "A/c Doc" FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.Station_No AT ROW 3.43 COL 124.6 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.Doc_No AT ROW 3.43 COL 131 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>"
           VIEW-AS TEXT 
          SIZE 12.8 BY .62
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.Cur_Code AT ROW 4.52 COL 31.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          FGCOLOR 1 
     LC_CYDesc AT ROW 4.52 COL 38.6 COLON-ALIGNED NO-LABEL
     INVOICES.PIN_Seq AT ROW 5.62 COL 31.6 COLON-ALIGNED HELP
          "Enter A/c Seq# if Payable in Account, otherwise Enter 0" DEBLANK  AUTO-RETURN 
          LABEL "Payable in Current A/c no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_AcName AT ROW 5.62 COL 38.6 COLON-ALIGNED NO-LABEL
     INVOICES.InvDesc AT ROW 6.76 COL 33.6 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 500 SCROLLBAR-VERTICAL
          SIZE 76 BY 3.48 TOOLTIP "Detailed Description"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     IncDate AT ROW 6.62 COL 118 COLON-ALIGNED NO-LABEL
     ExpDate AT ROW 7.91 COL 118 COLON-ALIGNED NO-LABEL
     INVOICES.TotalFC AT ROW 9.19 COL 118 COLON-ALIGNED
          LABEL "Total"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 146.4 BY 22.38
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     Bn_NewItem AT ROW 10.38 COL 1.6 HELP
          "Add a New Invoice Item"
     ITEMS-BRW AT ROW 10.43 COL 19.4 HELP
          "Invoice Items"
     Bn_DelItem AT ROW 11.62 COL 1.6 HELP
          "Delete Selected Invoice Item"
     B_OK_MAIN AT ROW 20.43 COL 3.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 20.43 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 20.43 COL 43.4
     BN_Prev_Main AT ROW 20.43 COL 49
     BN_Next_Main AT ROW 20.43 COL 54.6
     BN_Last_Main AT ROW 20.43 COL 60.2
     B_HELP_MAIN AT ROW 20.43 COL 66.8 HELP
          "Help"
     LC_GLedger AT ROW 20.62 COL 78.6 COLON-ALIGNED
     RECT-1 AT ROW 20.19 COL 2.2
     RECT-4 AT ROW 1.1 COL 110
     "Details:" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 6.76 COL 25
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 146.4 BY 22.38
         FONT 8
         TITLE "Invoice Header":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 2.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 7.2 HELP
          "Add a New Record"
     B_Edit AT ROW 1.38 COL 12.8 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.38 COL 18.4 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 123.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.38 COL 129 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 134.6 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 140.2 HELP
          "Exit this Process"
     Bn_Generate AT ROW 1.48 COL 24.8 HELP
          "Generate A/c Document"
     Bn_GenerateAll AT ROW 1.48 COL 44.2 HELP
          "Generate A/c Documents For All Invoices"
     Bn_Cancel AT ROW 1.48 COL 63.6 HELP
          "Cancel Invoice (Reverse a/c Document)"
     Bn_Settle AT ROW 1.48 COL 83 HELP
          "Settle Invoice"
     Bn_Payments AT ROW 1.48 COL 102.4 HELP
          "Show Settlement(s)"
     CB_Type AT ROW 3.1 COL 7.2 COLON-ALIGNED HELP
          "Select Invoice Type"
     LI_PIN AT ROW 3.1 COL 47 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Name AT ROW 3.1 COL 62.2 COLON-ALIGNED NO-LABEL
     LL_Pending AT ROW 3.24 COL 128.2 HELP
          "List Unposted Invoices?"
     LL_IsBackDated AT ROW 4.14 COL 128.2
     MAIN-BRW AT ROW 5 COL 1.8 HELP
          "Select System Module"
     INVOICES.SerialNo AT ROW 12.1 COL 1.8 NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05 TOOLTIP "Record s/n"
          BGCOLOR 7 FGCOLOR 11 
     LC_ReferenceDesc AT ROW 12.1 COL 14.4 COLON-ALIGNED NO-LABEL
     LC_Details AT ROW 12.14 COL 71 NO-LABEL
     INVOICES.NbrDays AT ROW 13.24 COL 20.2 COLON-ALIGNED
          LABEL "Payable in - #Days" FORMAT ">>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LD_PayDate AT ROW 13.24 COL 32.8 COLON-ALIGNED
     LC_Alert AT ROW 13.24 COL 47.4 COLON-ALIGNED NO-LABEL
     INVOICES.PIN_Seq AT ROW 14.38 COL 20.2 COLON-ALIGNED
          LABEL "- a/c no" FORMAT "99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_CurAccName AT ROW 14.38 COL 27.4 COLON-ALIGNED NO-LABEL
     INVOICES.Fiscal_Year AT ROW 15.52 COL 20.2 COLON-ALIGNED
          LABEL "Document" FORMAT "X(4)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.Station_No AT ROW 15.52 COL 27.4 COLON-ALIGNED NO-LABEL FORMAT ">>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     INVOICES.Doc_No AT ROW 15.52 COL 34.6 COLON-ALIGNED NO-LABEL FORMAT ">>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CHILD-BRW AT ROW 15.76 COL 52.4 HELP
          "Select Invoice line"
     LC_Status AT ROW 16.48 COL 2.6 NO-LABEL
     LC_CurDesc AT ROW 17.14 COL 22.2 NO-LABEL
     INVOICES.IsCancelled AT ROW 17.67 COL 2.8
          VIEW-AS TOGGLE-BOX
          SIZE 13.8 BY .81 TOOLTIP "Posted then Cancelled?"
          FGCOLOR 4 FONT 4
     INVOICES.TotalFC AT ROW 18.38 COL 20.2 COLON-ALIGNED
          LABEL "Total Invoice"
          VIEW-AS FILL-IN NATIVE 
          SIZE 23.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 146.8 BY 23.05
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LD_PaidFC AT ROW 19.48 COL 20.2 COLON-ALIGNED HELP
          "Total amount in Local c/y"
     LD_UnclFC AT ROW 20.57 COL 20.2 COLON-ALIGNED HELP
          "Total amount in Control c/y"
     LD_OSFC AT ROW 21.71 COL 20.2 COLON-ALIGNED HELP
          "Total amount in Control c/y"
     ORDER-FILL AT ROW 21.81 COL 44.8 COLON-ALIGNED NO-LABEL
     LC_GLName AT ROW 21.95 COL 62.6 COLON-ALIGNED
     LC_LNLPer AT ROW 23.05 COL 15.6 COLON-ALIGNED NO-TAB-STOP 
     RECT-5 AT ROW 16.95 COL 1.8
     TOOLBAR-RECT AT ROW 1.14 COL 1.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 146.8 BY 23.05
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Payable / Receivable Miscellaneous Invoices"
         COLUMN             = 15.8
         ROW                = 7.29
         HEIGHT             = 23.05
         WIDTH              = 146.8
         MAX-HEIGHT         = 25.29
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 25.29
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_IsBackDated MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW Doc_No MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "INVOICES-MAIN".

/* SETTINGS FOR BROWSE CHILD-BRW IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN INVOICES.Doc_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN INVOICES.Fiscal_Year IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR TOGGLE-BOX INVOICES.IsCancelled IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_Alert IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurAccName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurDesc IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR EDITOR LC_Details IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Details:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       LC_Details:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_GLName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_LNLPer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_LNLPer:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_LNLPer:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Name IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ReferenceDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_OSFC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_PaidFC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_PayDate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_UnclFC IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_IsBackDated IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-MAIN-BRW:HANDLE.

/* SETTINGS FOR FILL-IN INVOICES.NbrDays IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN INVOICES.PIN_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN INVOICES.SerialNo IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1 EXP-LABEL                                        */
/* SETTINGS FOR FILL-IN INVOICES.Station_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FILL-IN INVOICES.TotalFC IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
/* BROWSE-TAB ITEMS-BRW Bn_NewItem MAIN-UPDATE-FRAME */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "INVOICES-FORM".

/* SETTINGS FOR FILL-IN INVOICES.Cur_Code IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN INVOICES.Doc_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN ExpDate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN FI-From IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN FI-To IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN INVOICES.Fiscal_Year IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN IncDate IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN INVOICES.InvDate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR EDITOR INVOICES.InvDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       INVOICES.InvDesc:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR RADIO-SET INVOICES.InvType IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX INVOICES.IsPending IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       ITEMS-BRW:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME           = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_AcName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CYDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GLedger IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RefDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN INVOICES.NbrDays IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       INVOICES.PIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN INVOICES.PIN_Seq IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-HELP                                                 */
ASSIGN 
       INVOICES.PIN_Seq:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN INVOICES.ReferCode IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       INVOICES.ReferCode:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:_INV-REFER-P".

/* SETTINGS FOR FILL-IN INVOICES.Reference IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN INVOICES.SerialNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN INVOICES.Station_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN INVOICES.TotalFC IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.INVDET"
     _Options          = "NO-LOCK"
     _Where[1]         = "INVDET.ReferCode = INVOICES.ReferCode
 AND INVDET.SerialNo = INVOICES.SerialNo"
     _FldNameList[1]   > ims.INVDET.InvLine
"INVDET.InvLine" ? ? "integer" 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.INVDET.ItemDesc
"INVDET.ItemDesc" ? ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.INVDET.AmtFC
"INVDET.AmtFC" "Amount in c/y" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.INVDET.GL_No
"INVDET.GL_No" "G/Ledger no" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ITEMS-BRW
/* Query rebuild information for BROWSE ITEMS-BRW
     _TblList          = "ims.INVDET"
     _Options          = "SHARE-LOCK"
     _Where[1]         = "INVDET.ReferCode = INVOICES.ReferCode
 AND INVDET.SerialNo = INVOICES.SerialNo"
     _FldNameList[1]   > ims.INVDET.InvLine
"INVDET.InvLine" ? ? "integer" 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF (INVOICES.InvType = ""R"") THEN (""CR"") ELSE (""DB"")" "DB/CR" " X(2)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.INVDET.GL_No
"INVDET.GL_No" "G/Ledger no" "XX-XXX-XX.X" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.INVDET.ItemDesc
"INVDET.ItemDesc" ? ? "character" ? ? 4 ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.INVDET.ItemQty
"INVDET.ItemQty" ? ? "integer" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.INVDET.UnitPrice
"INVDET.UnitPrice" " Unit Price" ? "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.INVDET.AmtFC
"INVDET.AmtFC" "Total Amount in C/y" ? "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE ITEMS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.INVOICES,ims.CURRENCY OF ims.INVOICES,ims.PERSONS OF ims.INVOICES"
     _Options          = "NO-LOCK"
     _Where[1]         = "INVOICES.InvType = LC_Type
 AND INVOICES.IsPending = LL_Pending
 AND INVOICES.PIN = LI_PIN"
     _FldNameList[1]   > ims.INVOICES.ReferCode
"INVOICES.ReferCode" " Type" "X(6)" "character" 15 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.INVOICES.PIN
"INVOICES.PIN" " Due From" ? "integer" ? ? ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"PERSONS.FirstName +  (IF (PERSONS.Father <>  """" ) THEN (  "" "" + PERSONS.Father) ELSE ("""")) +  (IF (PERSONS.Family <>  """" ) THEN ("" "" + PERSONS.Family) ELSE (""""))" "Full Name" "X(47)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.INVOICES.Reference
     _FldNameList[5]   = ims.INVOICES.InvDate
     _FldNameList[6]   > "_<CALC>"
"String(INVOICES.InvDate + INVOICES.NbrDays, ""99/99/9999"")" " Due Date" "X(12)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"CURRENCY.Cur_Short +  "" ""  + Trim(String(INVOICES.TotalFC,"">>>,>>>,>>>,>>9.99<""))" "Amount Due" "X(25)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Invoice Header */
DO:
    DEF VAR LC_DateRange AS CHAR NO-UNDO.
    DO WITH FRAME MAIN-UPDATE-FRAME:
        IF Invoices.ReferCode <> "" THEN DO:
            ASSIGN LC_Work = SUBSTR(INVOICES.ReferCode:PRIVATE-DATA,10).
            FIND CODES WHERE CODES.Tbl_Name = LC_Work
                        AND CODES.Code     = Invoices.ReferCode NO-LOCK NO-ERROR.
            IF CODES.Arb_Short = "" THEN DO:
                ASSIGN INCDATE:SENSITIVE = NO
                       EXPDATE:SENSITIVE = NO
                       INCDATE:HIDDEN    = YES
                       EXPDATE:HIDDEN    = YES
                       FI-FROM:HIDDEN    = YES
                       FI-TO  :HIDDEN    = YES.
            END.
            ELSE DO:
                ASSIGN LC_DateRange = Invoices.InvDesc 
                       LC_DateRange = SUBSTRING(LC_DateRange,INDEX(LC_DateRange,"«") + 1 , 21 )
                       IncDate:SCREEN-VALUE = ENTRY(1, LC_DateRange)
                       ExpDate:SCREEN-VALUE = ENTRY(2, LC_DateRange).
            END.
        END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Invoice Header */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel MAIN-WIN
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Cancel Invoice */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN CancelInvoice.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME Bn_DelItem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_DelItem MAIN-WIN
ON CHOOSE OF Bn_DelItem IN FRAME MAIN-UPDATE-FRAME /* Delete Item */
DO:
   FIND INVDET WHERE RECID(INVDET) = INVDET-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE INVDET THEN DO:
      ASSIGN INVOICES.TotalFC = INVOICES.TotalFC - INVDET.AmtFC 
             INVOICES.TotalLC = INVOICES.TotalLC - INVDET.AmtLC 
             INVOICES.TotalCC = INVOICES.TotalCC - INVDET.AmtCC.
      DELETE INVDET.
      DISPLAY INVOICES.TotalFC 
         WITH FRAME MAIN-UPDATE-FRAME.
      RUN OpenDetails.
   END.
   ELSE DO:
      MESSAGE "Record is Locked by another User" SKIP
              "Please try sometimes later!"
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
   ASSIGN LC_GLedger:VISIBLE = no.
   RUN OpenDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Generate MAIN-WIN
ON CHOOSE OF Bn_Generate IN FRAME MAIN-FRAME /* Post Invoice */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.  

   ASSIGN LL_Work    = NO      
          LL_PostAll = FALSE
          LC_Work    = {incl\FullName.i}.

   IF Invoice.Station_No <> INT(GC_Station) 
       AND invoice.Station_No <> {&BACK-DATED-STNO} THEN DO: /* User Cannot post Invoices entered by other Station */
       MESSAGE "You Are Not Allowed To Post This Invoice" SKIP
           "Invoice Station No. Does Not Match With Your Station No." SKIP
           VIEW-AS ALERT-BOX ERROR.
       RETURN "Error".
   END.
   MESSAGE "Sure you want to POST Invoice:" 
           (INVOICES.ReferCode + "/" + INVOICES.Reference) SKIP
           "of:" LC_Work + "?"
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm"
       UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN LR_Recid = RECID(INVOICES).
   RUN GenerateDocument.   
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LL_Pending = no.
   DISPLAY LL_Pending WITH FRAME MAIN-FRAME.
   RUN PrintVoucher.   
   APPLY "VALUE-CHANGED" TO LL_Pending.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_GenerateAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_GenerateAll MAIN-WIN
ON CHOOSE OF Bn_GenerateAll IN FRAME MAIN-FRAME /* Post All Invoices */
DO:
    DEF VAR LC_FullName AS CHAR NO-UNDO.
    ASSIGN LL_Work = NO
           LL_PostAll = TRUE.
    ASSIGN LC_FullName = {incl\FullName.i} .
    IF LI_PIN > 0 THEN DO:
        MESSAGE "              A  T  T  E  N  T  I  O  N !" SKIP(1)
                "This Will Post All The Invoices Related To The Station: " GC_Station  SKIP(1)
                "             And to Person " LC_FullName   SKIP (1)
                "              Would you like to Proceed?"  SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN NO-APPLY.
        FOR EACH INVOICES WHERE INVOICES.InvType = LC_Type
             AND INVOICES.IsPending AND INVOICES.TotalFC <> 0
             AND INVOICES.PIN = LI_PIN
             AND INVOICES.Station_No = INT(GC_Station) USE-INDEX BYTYPEPIN NO-LOCK,
            EACH CURRENCY OF INVOICES NO-LOCK,
            EACH PERSONS OF INVOICES NO-LOCK:

            ASSIGN MAIN-REC = RECID (Invoices).
            RUN GenerateDocument.
            IF RETURN-VALUE <> "" THEN NEXT .
        END.
    END.
    ELSE DO:
        MESSAGE "              A  T  T  E  N  T  I  O  N !" SKIP(1)
                "This Will Post All The Invoices Related To The Station: " GC_Station  SKIP(1)
                "              Would you like to Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN NO-APPLY.
        FOR EACH INVOICES WHERE INVOICES.InvType = LC_Type
              AND INVOICES.IsPending AND INVOICES.TotalFC <> 0
              AND INVOICES.Station_No = INT(GC_Station) USE-INDEX BYTYPEPIN NO-LOCK,
             EACH CURRENCY OF INVOICES NO-LOCK,
             EACH PERSONS OF INVOICES NO-LOCK:

            ASSIGN MAIN-REC = RECID (Invoices).
            RUN GenerateDocument.  
            IF RETURN-VALUE <> "" THEN NEXT .
        END.
    END.

    ASSIGN  LL_Pending = NO .
    DISPLAY LL_Pending WITH FRAME MAIN-FRAME.
    APPLY "VALUE-CHANGED" TO LL_Pending.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
   ASSIGN LC_GLedger:VISIBLE = no.
   RUN OpenDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_NewItem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_NewItem MAIN-WIN
ON CHOOSE OF Bn_NewItem IN FRAME MAIN-UPDATE-FRAME /* New Item */
DO:
  RUN CreateDetail.
  GET LAST ITEMS-BRW.
  IF AVAILABLE INVDET THEN DO: 
     ASSIGN INVDET-REC = RECID(INVDET).
     REPOSITION ITEMS-BRW TO RECID INVDET-REC NO-ERROR.
     APPLY "ENTRY" TO ITEMS-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
   ASSIGN LC_GLedger:VISIBLE = no.
   RUN OpenDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Payments
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Payments MAIN-WIN
ON CHOOSE OF Bn_Payments IN FRAME MAIN-FRAME /* Show Settlement(s) */
DO:
    IF AVAILABLE UNPAID THEN DO:
       RUN acc\settlDet.w (BUFFER UNPAID).
       APPLY "ENTRY" TO MAIN-BRW.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
   ASSIGN LC_GLedger:VISIBLE = no.
   RUN OpenDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Settle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Settle MAIN-WIN
ON CHOOSE OF Bn_Settle IN FRAME MAIN-FRAME /* Settle Invoice */
DO:
   ASSIGN MAIN-WIN:SENSITIVE = no
          MAIN-WIN:VISIBLE = no.
   RUN acc\PaybPin.w (INVOICES.PIN, "", MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes
          MAIN-WIN:SENSITIVE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
    ASSIGN LC_PINNAME = ""
           LC_REFDESC = ""
           LC_CYDesc  = ""
           CB_Type = (IF LC_Type = "P" THEN "Payable" ELSE "Receivable").
    {incl\TM-ADD.i}
    DISPLAY LI_PIN
            LL_Pending
            CB_Type
       WITH FRAME MAIN-FRAME.
    RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   {incl\TM-Edit.i}

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
  IF INCDATE:SENSITIVE = YES THEN
  IF LC_ACTION <> "View" THEN 
  ASSIGN INVOICES.InvDesc = INVOICES.InvDesc:SCREEN-VALUE + 
          "«" + STRING(INCDATE,"99/99/9999") + 
          "," + STRING(EXPDATE,"99/99/9999") + "»".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  IF LC_Action = "View" THEN RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
  {incl\TM-OKORD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   {incl\TM-Open.i}
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
   {incl\TM-Order.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type MAIN-WIN
ON VALUE-CHANGED OF CB_Type IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN {&SELF-NAME}.
   ASSIGN LC_Type = SUBSTR(CB_Type,1,1)
          LC_FromType = LC_Type
          LC_ToType   = LC_Type.
   RUN Open_Query.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE INVDET THEN DO:
      RUN lib\GetChart.p (INVDET.GL_No, no, OUTPUT LC_GLName).
      DISPLAY LC_GLName
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME INVOICES.Cur_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.Cur_Code MAIN-WIN
ON HELP OF INVOICES.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
   &SCOPED-DEFINE DISPLAY-MSG   no
   &SCOPED-DEFINE DESC-FIELD    LC_CYDesc
   {incl\FldHelp.i "help\Cur_Code.w (no, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DISPLAY-MSG
   &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.Cur_Code MAIN-WIN
ON LEAVE OF INVOICES.Cur_Code IN FRAME MAIN-UPDATE-FRAME /* Currency */
DO:
  ASSIGN {&SELF-NAME}.
  FIND CURRENCY WHERE CURRENCY.Cur_Code = INVOICES.Cur_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN DO:
     ASSIGN LC_CYDesc:SCREEN-VALUE = "(Error)".
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_CYDesc = CURRENCY.Cur_Short
         LC_CYDesc:SCREEN-VALUE = LC_CYDesc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ExpDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ExpDate MAIN-WIN
ON LEAVE OF ExpDate IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  IF {&SELF-NAME} = ?  OR
     {&SELF-NAME} <= IncDate THEN DO:
  MESSAGE "Invalid Date!" VIEW-AS ALERT-BOX ERROR.
  RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IncDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IncDate MAIN-WIN
ON LEAVE OF IncDate IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN {&SELF-NAME}.
   IF ({&SELF-NAME} > TODAY AND INVOICES.INVTYPE = "P")OR
      {&SELF-NAME} = ? THEN DO: 
      MESSAGE "Invalid Invoice Date!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} < (TODAY - 630) THEN DO:
      MESSAGE "Inception Date too old," skip(0)
              "Sure want to proceed?"
         VIEW-AS ALERT-BOX WARNING BUTTONS YES-NO UPDATE CHOICE AS LOGICAL.
      CASE CHOICE:
        WHEN FALSE THEN RETURN NO-APPLY.
      END CASE.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.InvDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.InvDate MAIN-WIN
ON LEAVE OF INVOICES.InvDate IN FRAME MAIN-UPDATE-FRAME /* Date */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > TODAY OR
      {&SELF-NAME} = ? OR 
      {&SELF-NAME} < (TODAY - 1000) THEN DO:
      MESSAGE "Invalid Invoice Date!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.InvDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.InvDesc MAIN-WIN
ON ENTRY OF INVOICES.InvDesc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   ASSIGN ITEMS-BRW:SENSITIVE = yes
          LL_Work = (LC_Action = "View")
          BN_First_Main:SENSITIVE = LL_Work
          BN_Last_Main:SENSITIVE  = LL_Work
          BN_Next_Main:SENSITIVE  = LL_Work          
          BN_Prev_Main:SENSITIVE  = LL_Work.
   IF NUM-ENTRIES(INVOICES.INVDESC,"«") > 0 AND LC_ACTION <> "View" THEN DO:
      ASSIGN LC_CanEdit = ENTRY(1,INVOICES.INVDESC,"«")
             INVOICES.InvDesc:SCREEN-VALUE = LC_CanEdit.
   END.
   ELSE DO:
      ASSIGN LC_CanEdit = "".
   END.
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.InvType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.InvType MAIN-WIN
ON VALUE-CHANGED OF INVOICES.InvType IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}
          INVOICES.ReferCode:PRIVATE-DATA = "HELP-TBL:_INV-REFER-" + {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME INVOICES.IsCancelled
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.IsCancelled MAIN-WIN
ON VALUE-CHANGED OF INVOICES.IsCancelled IN FRAME MAIN-FRAME /* Cancelled */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ITEMS-BRW
&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ITEMS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON ENTRY OF ITEMS-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN ITEMS-BRW:TOOLTIP = "Invoice Items" +
          (IF LC_Action <> "View" AND 
              NOT LL_FixdGLNO THEN " - Press F1 to Select G/Ledger" ELSE "").
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO SELF.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON HELP OF ITEMS-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" OR
      LL_FixdGLNO THEN RETURN NO-APPLY.
   LC_Work = LC_BegGlno.
   RUN help\Chart-d.w(False, INPUT-OUTPUT LC_WORK).
   IF LC_WORK <> "" THEN DO:
      ASSIGN INVDET.GL_No = ENTRY(1,LC_WORK)
             INVDET.GL_No:SCREEN-VALUE IN BROWSE ITEMS-BRW = 
             STRING(ENTRY(1,LC_WORK),"99-999-99.9").
      IF LC_BegGLNO <> "" AND
         NOT (INVDET.GL_No BEGINS LC_BegGLNO) THEN DO:
         MESSAGE "G/Ledger must Begin with" STRING(LC_BegGLNO,"99-999") SKIP
            VIEW-AS ALERT-BOX WARNING.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-WIN
ON VALUE-CHANGED OF ITEMS-BRW IN FRAME MAIN-UPDATE-FRAME
DO:
   IF AVAILABLE INVDET THEN DO:
      ASSIGN INVDET-REC = RECID(INVDET)
             LL_Work    = (LC_Action <> "View")
             Bn_DelItem:SENSITIVE = LL_Work
             Bn_NewItem:SENSITIVE = LL_Work.
      IF INVDET.GL_No <> "" THEN DO:
         RUN lib\GetChart.p (INVDET.GL_NO, no, OUTPUT LC_GLedger).
         DISPLAY LC_GLedger 
            WITH FRAME MAIN-UPDATE-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN INVDET-REC = ?
             LC_GLedger:VISIBLE   = no
             Bn_DelItem:SENSITIVE = no
             Bn_NewItem:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* Invoices of PIN */
DO:
   &SCOPED-DEFINE DISPLAY-MSG   no
   &SCOPED-DEFINE DESC-FIELD    LC_Name
   {incl\PINHelp.i}
   &UNDEFINE DISPLAY-MSG
   &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* Invoices of PIN */
DO:
   &SCOPED-DEFINE DISPLAY-MSG   no
   &SCOPED-DEFINE DESC-FIELD    LC_Name
   ASSIGN LI_PIN.
   IF LI_PIN = 0 THEN DO:
      ASSIGN LI_FromPIN = 0
             LI_ToPIN   = 99999999
             LC_Name    = "All"
             LC_Name:SCREEN-VALUE = LC_Name.
      RUN Open_Query.
      RETURN.
   END.
   {incl\PINLeave.i}
   ASSIGN LI_FromPIN = LI_PIN
          LI_ToPIN   = LI_PIN.
   RUN Open_Query.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   &UNDEFINE DISPLAY-MSG
   &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LL_BackDated
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BackDated MAIN-WIN
ON VALUE-CHANGED OF LL_BackDated IN FRAME MAIN-UPDATE-FRAME /* Back-Dated Invoice */
DO:
    IF SELF:CHECKED THEN DO:
        ASSIGN LL_Work = NO.
        MESSAGE "              A  T  T  E  N  T  I  O  N !" SKIP(1)
                "You're Creating a New BACK-DATED Invoice On:" STRING(LD_BackDate,"99/99/9999") SKIP(1)
                "              Would you like to Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
        IF NOT LL_Work THEN do:
            ASSIGN SELF:CHECKED = FALSE
                   Invoices.Station_No = INT(GC_Station).
            RETURN NO-APPLY.
        END.
        ASSIGN Invoices.Station_No = LI_BackDatedStno.
    END.
    ELSE DO:
        ASSIGN Invoices.Station_No = INT(GC_Station).
    END.
    ASSIGN Invoices.Station_No:SCREEN-VALUE = string(Invoices.Station_No,"9999").
    
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LL_IsBackDated
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_IsBackDated MAIN-WIN
ON VALUE-CHANGED OF LL_IsBackDated IN FRAME MAIN-FRAME /* Is Back-Dated */
DO:
    IF Invoices.Station_No = LI_BackDatedStno  THEN DO:
        ASSIGN LL_IsBackDated:CHECKED = TRUE.
    END.
    ELSE DO:
        ASSIGN LL_IsBackDated:CHECKED = FALSE.
    END.
  /*IF SELF:CHECKED THEN DO:
      ASSIGN LI_StationNo = INT(string(LI_BackDatedStno,"9999")) 
             LD_DocDate   = LD_BackDate.
  END.
  ELSE DO:
      ASSIGN LI_StationNo = INT(GC_Station)
             LD_DocDate   = TODAY.
  END.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Pending
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Pending MAIN-WIN
ON VALUE-CHANGED OF LL_Pending IN FRAME MAIN-FRAME /* Unposted */
DO:
   ASSIGN {&SELF-NAME}
          MAIN-BRW:TOOLTIP = LC_Name + " " +
                    (IF LL_Pending THEN "Pending " ELSE "") +
                    (IF LC_Type = "R" THEN "Receivable" ELSE "Payable") +
                    " Invoices".
   RUN Open_Query.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      RUN EDIT_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      RUN DELETE_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN DO:
      RUN ADD_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      RUN EDIT_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      RUN VIEW_BUTTON.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE IN FRAME MAIN-FRAME THEN
      APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE INVOICES THEN DO:
      ASSIGN LL_IsBackDated:CHECKED = (Invoices.Station_No = LI_BackDatedStno). 
      OPEN QUERY CHILD-BRW
             FOR EACH INVDET WHERE INVDET.ReferCode = INVOICES.ReferCode
                               AND INVDET.SerialNo = INVOICES.SerialNo NO-LOCK.
      ASSIGN LC_GLName:VISIBLE = no
             Bn_Generate:SENSITIVE    = (ENTRY(1,Bn_Generate:PRIVATE-DATA) = "1") AND
                                        INVOICES.IsPending AND (INVOICES.TotalFC <> 0)
             Bn_GenerateAll:SENSITIVE = (ENTRY(1,Bn_Generate:PRIVATE-DATA) = "1") AND
                                        INVOICES.IsPending
             Bn_Cancel:SENSITIVE      = (ENTRY(1,Bn_Cancel:PRIVATE-DATA) = "1") AND
                                        (NOT INVOICES.IsPending) AND (NOT INVOICES.IsCancelled) 
             B_Edit:SENSITIVE         = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") AND
                                        (INVOICES.IsPending)
             B_Delete:SENSITIVE       = (ENTRY(1,B_Delete:PRIVATE-DATA) = "1") AND
                                        (INVOICES.IsPending)
             CHILD-BRW:TOOLTIP = "Invoice " + TRIM(STRING(INVOICES.PIN,">>>>>>>9")) +
                                 "/" + INVOICES.Reference + " Details"
             LC_Details = INVOICES.InvDesc
             LD_PayDate = INVOICES.InvDate + INVOICES.NbrDays
             LI_Work    = LD_PayDate - TODAY
             LC_Alert   = (IF LI_Work >= 0 
                              THEN ("Due in ") 
                              ELSE ("Late "  )) +
                          TRIM(STRING(ABSOLUTE(LI_Work),">,>>9")) + " day(s)"
             LC_Alert:FGCOLOR = (IF LI_Work > 0 THEN 11 ELSE 14)
             LD_PayDate:FGCOLOR = (IF LI_Work > 0 THEN 11 ELSE 14)
             LC_Work = "_INV-REFER-" +  INVOICES.InvType.
      RUN lib\GetFull.p (LC_Work, INVOICES.ReferCode, "0", no, OUTPUT LC_ReferenceDesc).
      IF INVOICES.InvType = "P" THEN
         ASSIGN LC_ReferenceDesc = "PAYABLE - " + LC_ReferenceDesc
                LC_ReferenceDesc:BGCOLOR = 12
                LC_ReferenceDesc:FGCOLOR = 15                 INVOICES.SerialNo:BGCOLOR = 12
                INVOICES.SerialNo:FGCOLOR = 15
                INVOICES.PIN:LABEL IN BROWSE MAIN-BRW = " Due To"
                INVOICES.PIN:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
                Bn_Settle:TOOLTIP = "Pay Selected Invoice".
      ELSE
         ASSIGN LC_ReferenceDesc = "RECEIVABLE - " + LC_ReferenceDesc
                LC_ReferenceDesc:BGCOLOR = 1
                LC_ReferenceDesc:FGCOLOR = 15
                INVOICES.SerialNo:BGCOLOR = 1
                INVOICES.SerialNo:FGCOLOR = 15
                INVOICES.PIN:LABEL IN BROWSE MAIN-BRW = " Due From"
                INVOICES.PIN:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 9
                Bn_Settle:TOOLTIP = "Collect Selected Invoice".

      RUN lib\GetCYDes.p (INVOICES.Cur_Code, no, OUTPUT LC_Work).
      ASSIGN LC_CurDesc = ENTRY(1, LC_Work).
      IF INVOICES.PIN_Seq > 0 THEN DO:
         RUN lib\GetAcNam.p (INVOICES.PIN, INVOICES.PIN_Seq, no, OUTPUT LC_CurAccName).
      END.
      ELSE DO:
         ASSIGN LC_CurAccName = "(No Current A/c)".
      END.
      ASSIGN LD_PaidFC = 0
             LD_UnclFC = 0
             LD_OSFC   = INVOICES.TotalFC.
      IF NOT INVOICES.IsPending THEN DO:
         IF INVOICES.PIN_Seq = 0 THEN DO:
            LC_Work = (IF INVOICES.InvType = "P" THEN "MCR#" ELSE "MDR#").
            FIND UNPAID WHERE UNPAID.ReferCode = LC_Work
                          AND UNPAID.SerialNo  = INVOICES.SerialNo NO-LOCK NO-ERROR.
            IF NOT AVAILABLE UNPAID THEN DO:
               ASSIGN Bn_Payments:SENSITIVE = no.
               MESSAGE "UNPAID Record is Missing!"
                  VIEW-AS ALERT-BOX ERROR.
            END.
            ELSE DO:
              ASSIGN Bn_Payments:SENSITIVE = NOT INVOICES.IsCancelled
                     LD_PaidFC = UNPAID.PaidFC 
                     LD_UnclFC = UNPAID.UnclearedFC 
                     LD_OSFC   = UNPAID.TotalFC - LD_PaidFC
                     LD_PaidFC = ABSOLUTE(LD_PaidFC).
              IF LL_LNLCFLow THEN DO:
                IF unpaid.Otherdata <> "" THEN DO:
                   ASSIGN LC_LNLPer = unpaid.Otherdata .
                   DISP LC_LNLPer WITH FRAME Main-frame .
                END.
                ELSE DO:
                   ASSIGN LC_LNLPer = "" 
                          LC_LNLPer:SCREEN-VALUE = "" .
                   HIDE LC_LNLPer .                    
                END.
              END.
            END.
         END.
         ELSE DO:   /* was Posted in Current a/c */
            ASSIGN LD_PaidFC = INVOICES.TotalFC 
                   LD_UnclFC = 0 
                   LD_UnclFC:TOOLTIP = ""
                   LD_OSFC   = 0
                   Bn_Payments:SENSITIVE = no
                   LC_LNLPer = "" 
                   LC_LNLPer:SCREEN-VALUE = "" .
                   HIDE LC_LNLPer .      
         END.
         ASSIGN B_Delete:SENSITIVE  = no
                B_Edit:SENSITIVE    = no
                Bn_Cancel:SENSITIVE = Bn_Cancel:SENSITIVE AND (LD_PaidFC = 0).
         IF LD_OSFC <> 0 OR LD_UnclFC <> 0 THEN 
            ASSIGN LC_Status = " UNPAID "
                   LC_Status:FGCOLOR = 15
                   LC_Status:BGCOLOR = 12
                   LD_UnclFC:TOOLTIP = (IF LD_UnclFC = 0 THEN "" ELSE
                                        (IF INVOICES.InvType = "P" 
                                            THEN "Due to Un-Issued Check"
                                            ELSE "Due to Uncleared Check")).
         ELSE DO:
            LC_Alert = "".
            IF INVOICES.IsCancelled THEN
               ASSIGN LC_Status = "Cancelled"
                      LC_Status:FGCOLOR = 12
                      LC_Status:BGCOLOR = 15
                      LD_UnclFC:TOOLTIP = "".
            ELSE
               ASSIGN LC_Status = " PAID "
                      LC_Status:FGCOLOR = 15
                      LC_Status:BGCOLOR = 2
                      LD_UnclFC:TOOLTIP = "".
         END.

         ASSIGN Bn_Settle:SENSITIVE = (ENTRY(1,Bn_Settle:PRIVATE-DATA) = "1") AND
                                      (NOT INVOICES.IsPending) AND 
                                      (NOT INVOICES.IsCancelled) AND 
                                      (LD_OSFC <> 0) AND LL_IsCash.
      END.
      ELSE DO:
         ASSIGN Bn_Cancel:SENSITIVE = no
                Bn_Payments:SENSITIVE = no
                Bn_Settle:SENSITIVE = no
                Bn_Settle:TOOLTIP = ""
                LC_Status = " PENDING "
                LC_Status:FGCOLOR = 15
                LC_Status:BGCOLOR = 3.
      END.
      DISPLAY LD_PayDate
              LC_Alert
              LC_CurAccName
              LC_ReferenceDesc
              LC_CurDesc
              LD_PaidFC
              LD_UnclFC
              LD_OSFC
              LC_Details
              LC_Status
              CHILD-BRW
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      OPEN QUERY CHILD-BRW
             FOR EACH INVDET WHERE INVDET.ReferCode = ?
                               AND INVDET.SerialNo  = 0 NO-LOCK.
      HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      ASSIGN Bn_Generate   :SENSITIVE = no
             Bn_GenerateAll:SENSITIVE = no
             Bn_Cancel     :SENSITIVE = no
             Bn_Settle     :SENSITIVE = no
             Bn_Payments   :SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Print MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Print /* Print Voucher... */
DO:
   
IF AVAILABLE INVOICES THEN RUN PrintVoucher.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewPINOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewPINOnly MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ViewPINOnly /* View this PIN Invoices */
DO:
   IF AVAILABLE INVOICES THEN DO:
      ASSIGN LI_PIN = INVOICES.PIN.
      RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_Name).
      DISPLAY LI_PIN LC_Name WITH FRAME MAIN-FRAME.
      RUN Open_Query.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_View_All_Invoices
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_View_All_Invoices MAIN-WIN
ON CHOOSE OF MENU-ITEM m_View_All_Invoices /* View All Invoices */
DO:
   IF AVAILABLE INVOICES THEN DO:
      ASSIGN LI_PIN = 0
             LC_Name = "All".
      DISPLAY LI_PIN LC_Name WITH FRAME MAIN-FRAME.
      RUN Open_Query.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME INVOICES.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.PIN MAIN-WIN
ON HELP OF INVOICES.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
   &SCOPED-DEFINE DISPLAY-MSG   no
   &SCOPED-DEFINE DESC-FIELD    LC_PINName
   {incl\PINHelp.i}
   &UNDEFINE DISPLAY-MSG
   &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.PIN MAIN-WIN
ON LEAVE OF INVOICES.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
   &SCOPED-DEFINE DISPLAY-MSG   no
   &SCOPED-DEFINE DESC-FIELD    LC_PINName
   ASSIGN {&SELF-NAME}.
   {incl\PINLeave.i}
   FIND PERSONS WHERE PERSONS.PIN = INVOICES.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   IF PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "PIN Status Must Be NORMAL."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN = INVOICES.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCOUNTS THEN DO:
      ASSIGN INVOICES.PIN_Seq = 0
             INVOICES.PIN_Seq:SCREEN-VALUE = "00"
             INVOICES.PIN_Seq:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN INVOICES.PIN_Seq:SENSITIVE = yes.
   END.
   &UNDEFINE DISPLAY-MSG
   &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.PIN_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.PIN_Seq MAIN-WIN
ON HELP OF INVOICES.PIN_Seq IN FRAME MAIN-UPDATE-FRAME /* Payable in Current A/c no */
DO:
   &SCOPED-DEFINE DISPLAY-MSG   no
   &SCOPED-DEFINE DESC-FIELD    LC_AcName
   {incl\FldHelp.i "help\PIN_Seq.w (INVOICES.PIN, no, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DISPLAY-MSG
   &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.PIN_Seq MAIN-WIN
ON LEAVE OF INVOICES.PIN_Seq IN FRAME MAIN-UPDATE-FRAME /* Payable in Current A/c no */
DO:
  ASSIGN INVOICES.PIN
         {&SELF-NAME}.
  IF {&SELF-NAME} = 0 THEN DO:
     ASSIGN LC_AcName = "(Not in Current Account)"
            LC_AcName:SCREEN-VALUE = LC_AcName.
     RETURN.
  END.
  FIND ACCOUNTS WHERE ACCOUNTS.PIN     = INVOICES.PIN
                  AND ACCOUNTS.PIN_Seq = INVOICES.PIN_Seq NO-LOCK NO-ERROR.
  IF NOT AVAILABLE ACCOUNTS THEN DO:
     ASSIGN LC_AcName:SCREEN-VALUE = "*** A/c Not Found - F1 for Help ***".
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_AcName = ACCOUNTS.Acc_Name
         LC_AcName:SCREEN-VALUE = LC_AcName.
  IF ACCOUNTS.Cur_Code <> INVOICES.Cur_Code THEN DO:
     MESSAGE "A/c Currency must match Invoice C/Y!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.ReferCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.ReferCode MAIN-WIN
ON ENTRY OF INVOICES.ReferCode IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   ASSIGN INVOICES.InvType
          INVOICES.ReferCode:PRIVATE-DATA = "HELP-TBL:_INV-REFER-" + INVOICES.InvType.
   DISPLAY INVOICES.InvType WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.ReferCode MAIN-WIN
ON HELP OF INVOICES.ReferCode IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   &SCOPED-DEFINE TABLE-NAME    SUBSTR(INVOICES.ReferCode:PRIVATE-DATA,10)
   &SCOPED-DEFINE DESC-FIELD    LC_RefDesc
   &SCOPED-DEFINE DISPLAY-MSG   no
   {incl\CodeHelp.i}
   &UNDEFINE TABLE-NAME
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.ReferCode MAIN-WIN
ON LEAVE OF INVOICES.ReferCode IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   &SCOPED-DEFINE DESC-FIELD    LC_RefDesc
   &SCOPED-DEFINE DISPLAY-MSG   no
   ASSIGN {&SELF-NAME}
          LC_Work = SUBSTR(INVOICES.ReferCode:PRIVATE-DATA,10).
   {\dqprog\incl\IFHelpGo.i}
   FIND CODES WHERE CODES.Tbl_Name = LC_Work
                AND CODES.Code     = {&SELF-NAME} NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      LC_RefDesc:SCREEN-VALUE = "*** Error - Code Not Found ***".
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.

   IF CODES.Arb_Short = ""      THEN ASSIGN INCDATE:SENSITIVE = NO
                                            EXPDATE:SENSITIVE = NO
                                            FI-FROM:HIDDEN = YES
                                            FI-TO:HIDDEN = YES.

   ASSIGN LC_RefDesc  = CODES.Eng_Full
          LC_DefGLNO  = CODES.Eng_Short
          LC_BegGLNO  = CODES.Frn_Short
          LL_FixdGLNO = (CODES.Repl_With = "yes").
   DISPLAY LC_REFDESC WITH FRAME MAIN-UPDATE-FRAME.
   FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.InvType = INVOICES.InvType
                         USE-INDEX INVSERIAL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      IF LOCKED MAIN-BUFFER THEN DO:
         MESSAGE "Please Retry in a few Seconds" SKIP
                 "Someone else is doing the same!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
      ASSIGN INVOICES.SerialNo = 1 NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         MESSAGE "Please Retry in a few Seconds" SKIP
                 "Someone else is doing the same!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      ASSIGN INVOICES.SerialNo = MAIN-BUFFER.SerialNo + 1.
      FIND CURRENT MAIN-BUFFER NO-LOCK NO-ERROR.
   END.
   ASSIGN {&SELF-NAME}:SENSITIVE = no
          INVOICES.InvType:SENSITIVE = no
          INVOICES.IsPending = yes.
   DISPLAY INVOICES.SerialNo
      WITH FRAME MAIN-UPDATE-FRAME.
   RUN CreateDetail.          

   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INVOICES.Reference
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INVOICES.Reference MAIN-WIN
ON LEAVE OF INVOICES.Reference IN FRAME MAIN-UPDATE-FRAME /* Reference */
DO:
   ASSIGN LC_WORK = {&SELF-NAME}:SCREEN-VALUE
          INVOICES.PIN
          INVOICES.InvType.
   IF LC_Work = "" THEN DO:
      MESSAGE "Invoice Reference is Mandatory!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF INVOICES.PIN = 0 THEN DO:
      APPLY "ENTRY" TO INVOICES.PIN.
      RETURN.
   END.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.InvType = INVOICES.InvType
                      AND MAIN-BUFFER.PIN     = INVOICES.PIN
                      AND MAIN-BUFFER.Reference = LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER AND
      RECID(MAIN-BUFFER) <> RECID(INVOICES) THEN DO:
      MESSAGE "Invoice Already Exists!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
ASSIGN LC_CCurCode = SYSENV.Budget_Cur
       LI_CCur     = INTEGER(SYSENV.Budget_Cur).

FOR EACH CURRENCY NO-LOCK:
    ASSIGN LI_Work        = INTEGER(CURRENCY.Cur_Code)
           LC_CYCodes[LI_Work] = CURRENCY.Cur_Short
           LI_RoundTo[LI_Work] = CURRENCY.Nbr_Dec.
    RUN lib\GetCYRat.p (TODAY, CURRENCY.Cur_Code, OUTPUT LD_CYRates[LI_Work]).
END.

ASSIGN LI_FromPIN  = 0
       LI_ToPIN    = 99999999
       LC_FromType = "P"
       LC_ToType   = "P"
       LC_Type = "P"
       LL_IsCash   = yes.

RUN acc\IsCashOk.p.
IF RETURN-VALUE = "ERROR" THEN LL_IsCash = no.

RUN lib\SysParam.p ("_SYSTEM.INI", "_BACK-DATED-STNO", OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN 
    LI_BackDatedStno = 0.
ELSE
    ASSIGN LI_BackDatedStno = INTEGER(LC_Work).

RUN lib\SysParam.p ("_SYSTEM.INI", "LNLCFLOW", OUTPUT LC_Work).
IF RETURN-VALUE <> "" THEN LL_LNLCFLow = NO.
ELSE LL_LNLCFLow = (LC_Work = "yes").


RUN lib\CanDoIt.p ("GLDOCHDR", "BACK-DATED DOCUMENT", OUTPUT LL_CanDoIt).
ASSIGN LL_CanDoIt = LL_CanDoIt AND (LI_BackDatedStno > 0).

RUN GetFirstOpenned.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files */

{acc\ap\Invoices.msc}                 /* MAIN  Table SPECIAL Code - Void file */
&IF DEFINED(CHILD-TABLE) > 0 &THEN
{incl\Void.csc}                   /* CHILD Table SPECIAL Code - Void file */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CancelInvoice MAIN-WIN 
PROCEDURE CancelInvoice :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR DOC-REC         AS RECID        NO-UNDO.
DEF VAR CANCEL-REC      AS RECID        NO-UNDO.
DEF VAR LC_NewDocNo     AS CHAR         NO-UNDO.

ASSIGN LL_Work = no.
MESSAGE "Sure you want to Cancel Invoice:" 
          (INVOICES.ReferCode + "/" + INVOICES.Reference) + "?" SKIP(1)
   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
  TITLE "Please Confirm..."
 UPDATE LL_Work.
IF NOT LL_Work THEN RETURN.
FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = INVOICES.Fiscal_Year 
                AND GLDOCHDR.Station_No  = INVOICES.Station_No
                AND GLDOCHDR.Doc_No      = INVOICES.Doc_No NO-LOCK NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN DO:
   MESSAGE "Cound not find A/c Document:" 
            INVOICES.Fiscal_Year "/" INVOICES.Station_No "-" INVOICES.Doc_No SKIP(1)
            "Cannot Proceed with Cancellation!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
IF GLDOCHDR.Reversed THEN DO:
   MESSAGE "A/c Document:" 
            INVOICES.Fiscal_Year "/" INVOICES.Station_No "-" INVOICES.Doc_No SKIP(1)
            "is Already Reversed - Operational Error!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
ASSIGN DOC-REC = RECID(GLDOCHDR).

CANCEL-COMMIT:
DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND INVOICES WHERE RECID(INVOICES) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE INVOICES THEN DO:
      MESSAGE "Record Locked by Another User" SKIP
              "Please, try sometimes later"
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO CANCEL-COMMIT, RETURN "INV-LOCKED".
   END.

   RUN acc\gl\Doc-Revr.p (DOC-REC, OUTPUT LC_NewDocNo, OUTPUT CANCEL-REC).
   IF RETURN-VALUE <> "" THEN
      UNDO CANCEL-COMMIT, RETURN "REVERSE-ERROR".
   ASSIGN INVOICES.IsCancelled = yes
          INVOICES.InvDesc     = "*** Cancelled by Document: " + GC_Fiscal + "/" + LC_NewDocNo + CRLF +
                                 INVOICES.InvDesc.
   IF INVOICES.PIN_Seq = 0 THEN DO:     /* Update UNPAID RECORD */
      LC_Work = (IF INVOICES.InvType = "P" THEN "MCR#" ELSE "MDR#").
      FIND UNPAID WHERE UNPAID.ReferCode = LC_Work
                    AND UNPAID.SerialNo  = INVOICES.SerialNo 
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE UNPAID THEN DO:
         MESSAGE "Unpaid Record Locked by Another User" SKIP
                 "Please, try sometimes later"
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO CANCEL-COMMIT, RETURN "INV-LOCKED".
      END.
      ASSIGN UNPAID.Prm_Status = "C"
             UNPAID.PaidFC     = UNPAID.TotalFC
             UNPAID.PaidLC     = UNPAID.TotalLC
             UNPAID.PaidDate   = TODAY.
   END.
   ASSIGN LC_Work = "*** CANCELLED INVOICE: " + INVOICES.ReferCode + "/" + 
                    TRIM(STRING(INVOICES.SerialNo,">>>>>>>>9")) + 
                    " (PIN: " + TRIM(STRING(INVOICES.PIN,">>>>>>>9")) + "-" +
                    STRING(INVOICES.PIN_Seq,"99") + " - Refer: " + 
                    REPLACE(INVOICES.Reference, ",", "") + ") ***".
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDetail MAIN-WIN 
PROCEDURE CreateDetail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   FIND LAST INVDET WHERE INVDET.ReferCode = INVOICES.ReferCode
                      AND INVDET.SerialNo  = INVOICES.SerialNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE INVDET THEN LI_Work = 1.
   ELSE LI_Work = INVDET.InvLine + 1.
   CREATE INVDET.
   ASSIGN INVDET.ReferCode = INVOICES.ReferCode
          INVDET.SerialNo  = INVOICES.SerialNo
          INVDET.InvLine   = LI_Work
          INVDET.AmtCC     = 0
          INVDET.AmtFC     = 0
          INVDET.AmtLC     = 0 
          INVDET.GL_No     = LC_DefGLNO
          INVDET.ItemDesc  = "".
   RUN SetFrame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDetail MAIN-WIN 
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

ASSIGN LC_OPCurCode = INVOICES.Cur_Code.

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
                                    LI_RoundTo[LI_Ccur]).
   /*MESSAGE "ýLC:" XLC_Amount SKIP
           "FC:" XFC_Amount SKIP
           "OC:" XOC_Amount SKIP
           LI_CCur "R:" LD_CYRates[LI_CCur] SKIP
           LD_CCAmount. */

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GC_Fiscal
          GLDOCDET.Station_No  = LI_StationNo /*INTEGER(GC_Station)*/    
          GLDOCDET.Doc_No      = LI_Doc_No                    
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Doc_Date    = LD_DocDate /*TODAY*/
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
  DISPLAY CB_Type LI_PIN LC_Name LL_Pending LL_IsBackDated LC_ReferenceDesc 
          LC_Details LD_PayDate LC_Alert LC_CurAccName LC_Status LC_CurDesc 
          LD_PaidFC LD_UnclFC LD_OSFC LC_GLName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE INVOICES THEN 
    DISPLAY INVOICES.SerialNo INVOICES.NbrDays INVOICES.PIN_Seq 
          INVOICES.Fiscal_Year INVOICES.Station_No INVOICES.Doc_No 
          INVOICES.IsCancelled INVOICES.TotalFC 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         Bn_Generate Bn_GenerateAll Bn_Cancel Bn_Settle Bn_Payments CB_Type 
         LI_PIN LL_Pending MAIN-BRW LC_Details CHILD-BRW INVOICES.IsCancelled 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LL_BackDated FI-From FI-To LC_RefDesc LC_PINName LC_CYDesc LC_AcName 
          IncDate ExpDate LC_GLedger 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE INVOICES THEN 
    DISPLAY INVOICES.InvType INVOICES.ReferCode INVOICES.SerialNo INVOICES.PIN 
          INVOICES.IsPending INVOICES.Reference INVOICES.InvDate 
          INVOICES.NbrDays INVOICES.Fiscal_Year INVOICES.Station_No 
          INVOICES.Doc_No INVOICES.Cur_Code INVOICES.PIN_Seq INVOICES.InvDesc 
          INVOICES.TotalFC 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE LL_BackDated FI-From FI-To INVOICES.PIN INVOICES.InvDate 
         INVOICES.NbrDays INVOICES.Cur_Code INVOICES.PIN_Seq INVOICES.InvDesc 
         IncDate ExpDate Bn_NewItem ITEMS-BRW Bn_DelItem B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateDocument MAIN-WIN 
PROCEDURE GenerateDocument :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_CYRate       AS DEC      NO-UNDO.
DEF VAR LD_CCRate       AS DEC      NO-UNDO.
DEF VAR LI_Sign         AS INT      NO-UNDO.
DEF VAR LC_GLNO         AS CHAR     NO-UNDO.
DEF VAR LI_PIN          AS INT      NO-UNDO.
DEF VAR LI_PINSeq       AS INT      NO-UNDO.
DEF VAR LL_3rdParty     AS LOG      NO-UNDO.
DEF VAR LD_AmtOC        AS DEC      NO-UNDO.
DEF VAR LD_AmtFC        AS DEC      NO-UNDO.
DEF VAR LD_AmtLC        AS DEC      NO-UNDO.
DEF VAR LC_Libelle      AS CHAR     NO-UNDO.
DEF VAR LC_PersonName   AS CHAR     NO-UNDO.
DEF VAR LC_INVCateg     AS CHAR     NO-UNDO.  /*Inv.Categ Life/Non Life*/
STL-COMMIT:
DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   IF Invoices.Station_No  = LI_BackDatedStno THEN DO:
       ASSIGN LI_StationNo = LI_BackDatedStno
              LD_DocDate   = LD_BackDate.
   END.
   ELSE DO:
       ASSIGN LI_StationNo = INT(GC_Station)
              LD_DocDate   = TODAY.
   END.
   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                        AND GLDOCHDR.Station_No  = LI_StationNo /*INTEGER(GC_Station)*/
                         NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR
      THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
      ELSE LI_Doc_No = 1.

   FIND INVOICES WHERE RECID(INVOICES) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE INVOICES THEN DO:
      MESSAGE "Record Locked by Another User" SKIP
              "Please, try sometimes later"
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO STL-COMMIT, RETURN "INV-LOCKED".
   END.
   IF LL_LNLCFLow THEN DO:
      RUN INV_Categ (INVOICES.ReferCode + "/" + INVOICES.Reference ,Invoices.Serialno, Invoices.Pin,Invoices.Pin_Seq,OUTPUT LC_INVCateg) .
      IF RETURN-VALUE <> "" THEN DO:
         UNDO STL-COMMIT, RETURN "ERROR-INV-LIFE-NONLIFE".
      END.
   END.
   RUN lib\GetPName.p (INVOICES.PIN, no, OUTPUT LC_PersonName).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "PIN:" INVOICES.PIN "Not Found!" SKIP
              "   Cannot Generate Document."
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO STL-COMMIT, RETURN "PIN-NOT-FOUND".
   END.
   ASSIGN LI_Work = 0
          LI_Sign = (IF INVOICES.InvType = "R" THEN 1 ELSE -1)
          LD_CYRate = LD_CYRates[INTEGER(INVOICES.Cur_Code)]
          LD_CCRate = LD_CYRates[INTEGER(LC_CCurCode)]
          LC_Libelle = "Invoice " + INVOICES.Reference
          LC_OPCurCode = INVOICES.Cur_Code
          INVOICES.TotalLC = 0
          LC_Work = (IF LI_Sign = 1 THEN {&GL-RECEIVABLE} ELSE {&GL-PAYABLE}).
   
   IF INVOICES.PIN_Seq = 0 THEN DO:
      RUN lib\GetGLAcc.p ({&GL-OTHERS}, LC_Work, INVOICES.Cur_Code, OUTPUT LC_GLNO).
      FIND CHART WHERE CHART.GL_No = LC_GLNO NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHART OR
         NOT CHART.GL_Detail THEN DO:
         MESSAGE "Invalid G/L:" STRING(LC_GLNO, "99-999-99.9") SKIP
            VIEW-AS ALERT-BOX ERROR.
         UNDO STL-COMMIT, RETURN "UNPAID-LOCK".
      END.
      ASSIGN LI_PIN      = 0
             LI_PINSeq   = 0
             LL_3rdParty = no.
      FIND UNPAID WHERE UNPAID.ReferCode = INVOICES.ReferCode
                    AND UNPAID.SerialNo  = INVOICES.SerialNo NO-LOCK NO-ERROR.
      IF AVAILABLE UNPAID THEN DO:
         MESSAGE "Unpaid Record Already Exists, Cannot Proceed!" SKIP
            VIEW-AS ALERT-BOX ERROR.
         UNDO STL-COMMIT, RETURN "UNPAID-LOCK".
      END.
      
      ASSIGN LC_Libelle = (IF LI_Sign = 1 THEN "Receivable " ELSE "Payable ") +
                          "Inv. " + INVOICES.Reference + 
                          "(PIN: " + TRIM(STRING(INVOICES.PIN,">>>>>>>9")) + ")".
   END.
   ELSE DO:
      FIND ACCOUNTS WHERE ACCOUNTS.PIN     = INVOICES.PIN
                      AND ACCOUNTS.PIN_Seq = INVOICES.PIN_Seq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ACCOUNTS THEN DO:
         MESSAGE "Account:" INVOICES.PIN "-" INVOICES.PIN_Seq "Not Found!" SKIP
            VIEW-AS ALERT-BOX ERROR.
         UNDO STL-COMMIT, RETURN "INV-LOCKED".
      END.
      ASSIGN LC_GLNO     = ACCOUNTS.GL_No
             LI_PIN      = ACCOUNTS.PIN
             LI_PINSeq   = ACCOUNTS.PIN_Seq
             LL_3rdParty = yes
             LC_Libelle  = "Inv. " + INVOICES.Reference + " in a/c: " +
                           TRIM(STRING(LI_PIN,">>>>>>>9")) + "-" +
                           STRING(LI_PINSeq,"99").
   END.

   /* Create G/L Document */
   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = LI_StationNo /*INTEGER(GC_Station)   */
          GLDOCHDR.Doc_No       = LI_Doc_No               
          GLDOCHDR.Doc_Date     = LD_DocDate /*TODAY*/
          GLDOCHDR.Doc_Source   = "A" + INVOICES.InvType 
          GLDOCHDR.Doc_Desc     = (LC_Libelle + CRLF + LC_PersonName + CRLF + INVOICES.InvDesc)
          GLDOCHDR.LC_Credit    = 0
          GLDOCHDR.LC_Debit     = 0
          GLDOCHDR.Link_Type    = INVOICES.ReferCode
          GLDOCHDR.Link_Refer   = INVOICES.Reference
          GLDOCHDR.Nbr_Details  = 0
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Balanced     = no
          GLDOCHDR.Posted       = no
          GLDOCHDR.Reversed     = no
          LI_DocDetail          = 0
          LD_TotDBLC            = 0
          LD_TotCRLC            = 0.

   FOR EACH INVDET WHERE INVDET.ReferCode = INVOICES.ReferCode
                     AND INVDET.SerialNo  = INVOICES.SerialNo,
       EACH CHART  WHERE CHART.GL_No = INVDET.GL_No NO-LOCK:
       IF LC_OPCurCode = "01"
          THEN INVDET.AmtLC = INVDET.AmtFC.
          ELSE INVDET.AmtLC = ROUND(INVDET.AmtFC * LD_CYRate, LI_RoundTo[INTEGER(INVOICES.Cur_Code)]).
       IF LC_OPCurCode = LC_CCurCode
          THEN INVDET.AmtCC = INVDET.AmtFC.
          ELSE INVDET.AmtCC = ROUND(INVDET.AmtLC / LD_CCRate, LI_RoundTo[INTEGER(LC_CCurCode)]).

       ASSIGN INVOICES.TotalLC = INVOICES.TotalLC + INVDET.AmtLC
              INVOICES.TotalCC = INVOICES.TotalCC + INVDET.AmtCC
              LD_AmtOC = INVDET.AmtFC
              LD_AmtLC = INVDET.AmtLC.

       IF CHART.Cur_Code = LC_OPCurCode THEN
          ASSIGN LD_AmtFC = INVDET.AmtFC.
       ELSE DO:
         IF CHART.Cur_Code = "01" THEN
            ASSIGN LD_AmtFC = LD_AmtLC.
         ELSE DO:
            ASSIGN LD_AmtFC = ROUND(LD_AmtLC / LD_CYRates[INTEGER(CHART.Cur_Code)], LI_RoundTo[INTEGER(CHART.Cur_Code)]).
         END.
       END.
       RUN CreateDocDetail (no, 0, 0, 
                            INVDET.GL_No,
                            LC_Libelle,
                            CHART.Cur_Code,
                            (LD_AmtFC * LI_Sign),
                            (LD_AmtLC * LI_Sign),
                            LD_AmtOC).
       IF RETURN-VALUE = "ERROR" THEN
          UNDO STL-COMMIT, RETURN "DOC-DET-GLNO".
   END.
   /*
   MESSAGE "FC:" INVOICES.TotalFC SKIP
           "LC:" INVOICES.TotalLC SKIP
           "CC:" INVOICES.TotalCC. */

   RUN CreateDocDetail (LL_3rdParty, LI_PIN, LI_PINSeq, 
                        LC_GLNo,
                        LC_Libelle,
                        LC_OPCurCode,
                        - (INVOICES.TotalFC * LI_Sign),
                        - (INVOICES.TotalLC * LI_Sign),
                        INVOICES.TotalFC).
   IF RETURN-VALUE = "ERROR" THEN
      UNDO STL-COMMIT, RETURN "DOC-DET-ACC".

   IF INVOICES.PIN_Seq = 0 THEN DO:
      CREATE UNPAID.
      ASSIGN UNPAID.ReferCode     = (IF INVOICES.InvType = "P" THEN "MCR#" ELSE "MDR#")
             UNPAID.SerialNo      = INVOICES.SerialNo
             UNPAID.Cur_Code      = INVOICES.Cur_Code
             UNPAID.DueDate       = (INVOICES.InvDate + INVOICES.NbrDays)
             UNPAID.PIN           = INVOICES.PIN
             UNPAID.Prm_Status    = "U"
             UNPAID.TotalFC       = (INVOICES.TotalFC * LI_Sign)
             UNPAID.TotalLC       = (INVOICES.TotalLC * LI_Sign)
             UNPAID.PINSeq        = 0
             UNPAID.ReferNo       = 0
             UNPAID.Product       = ""
             UNPAID.Policy_No     = 0
             UNPAID.Agt_Code      = ""
             UNPAID.CollectorCode = ""
             UNPAID.Col_Code      = "_" + INVOICES.ReferCode
             UNPAID.AddDiscountFC = 0
             UNPAID.AddDiscountLC = 0
             UNPAID.DiffXchng     = 0
             UNPAID.Discount      = 0
             Unpaid.OtherData     = LC_INVCateg  .
   END.

   /* Update Document Header */
   /* MESSAGE LI_DocDetail "Details" SKIP
           "DEBIT:" LD_TotDBLC SKIP
           "CREDIT:" LD_TotDBLC SKIP. */
   ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
          GLDOCHDR.LC_Credit    = LD_TotCRLC
          GLDOCHDR.LC_Debit     = LD_TotDBLC
          GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
          LR_HdrRecID           = RECID(GLDOCHDR)
          INVOICES.Fiscal_Year  = GLDOCHDR.Fiscal_Year 
          INVOICES.Station_No   = GLDOCHDR.Station_No 
          INVOICES.Doc_No       = GLDOCHDR.Doc_No
          INVOICES.IsPending    = no
          INVOICES.IsCancelled  = no.

   IF NOT GLDOCHDR.Balanced THEN DO:
      /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                  LC Amounts              Date: Sep. 27th, 1999 */
      RUN acc\gl\DocAdjLC.p (LR_HdrRecID).   /* Try to Adjust */
      IF RETURN-VALUE = "" THEN DO:
         RUN UpdateDocHdr.
         IF NOT GLDOCHDR.Balanced THEN DO:
            MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                    "Please Inform Data Quest Immediately." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            LC_Work = GC_Dir + "GLDocErr.txt".
            RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
            RUN util\ViewFilD.w (LC_WORK).
            UNDO STL-COMMIT, RETURN "UNBALANCED".
         END.
      END.
      ELSE DO:
         LC_Work = RETURN-VALUE.
         MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                 "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                 "Please Inform Data Quest Immediately." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         LC_Work = GC_Dir + "GLDocErr.txt".
         RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
         RUN util\ViewFilD.w (LC_WORK).
         UNDO STL-COMMIT, RETURN "UNBALANCED".
      END.
   END.
   RUN acc\gl\DOC-POST.p (LR_HdrRecID).
   IF RETURN-VALUE = "ERROR" THEN 
      UNDO STL-COMMIT, RETURN "POSTING".

   IF GL_Develop AND LL_PostAll = FALSE THEN DO:
      ASSIGN LL_WORK = NO.
      MESSAGE "ROLL-BACK Option." SKIP(1)
              "Commit Transaction?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN DO:

         RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).

         RUN util\ViewFile.w (LC_WORK).
         UNDO STL-COMMIT, RETURN "ABORTED-BY-USER".
      END.
   END.
   ASSIGN LC_Work = "*** POSTED INVOICE: " + INVOICES.ReferCode + "/" + 
                    TRIM(STRING(INVOICES.SerialNo,">>>>>>>>9")) + 
                    " (PIN: " + TRIM(STRING(INVOICES.PIN,">>>>>>>9")) + "-" +
                    STRING(INVOICES.PIN_Seq,"99") + " - Refer: " + 
                    REPLACE(INVOICES.Reference, ",", "") + ") ***".
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.   /* TRANSACTION */

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFirstOpenned MAIN-WIN 
PROCEDURE GetFirstOpenned :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i   AS INT  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_FirstMonth = 0
          LD_BackDate = TODAY.
   FM-LOOP:
   DO i = 1 TO 12:
      IF SUBSTR(SYSENV.Current_Periods, i, 1) = "" THEN DO:
         LI_FirstMonth = i.
         LEAVE FM-LOOP.
      END.
   END.
   IF LI_FirstMonth = 0 OR 
      LI_FirstMonth >= MONTH(TODAY) THEN DO:
      LL_BackDated = no.
   END.
   ELSE DO:
      LD_BackDate = DATE(LI_FirstMonth,1, YEAR(TODAY)).
      RUN lib\LastDay.p(LD_BackDate, OUTPUT i).
      LD_BackDate = DATE(LI_FirstMonth, i, YEAR(TODAY)).
   END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE INV_Categ MAIN-WIN 
PROCEDURE INV_Categ :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAM P_Refer     AS CHAR  .
DEF INPUT  PARAM P_SerialNo  AS INT   .
DEF INPUT  PARAM P_Pin       AS INT   .
DEF INPUT  PARAM P_PinSeq    AS INT   .
DEF OUTPUT PARAM P_INVCateg  AS CHAR  .

IF P_PinSeq <>  0  THEN DO : /*no unpaid record will be saved */
   FIND Codes WHERE tbl_name   = "_LNLPINACC" 
                AND CODES.CODE = STRING (P_Pin) + "-" + STRING (P_PinSeq,"99") NO-LOCK NO-ERROR .
   IF NOT AVAIL Codes THEN DO:
      MESSAGE "Pin A/c no " + STRING (P_Pin) + "-" + STRING (P_PinSeq,"99") 
          SKIP "Must be either Life or Non Life Type" 
          VIEW-AS ALERT-BOX ERROR .
      RETURN "NO-INV-CATEGORY".
   END.
   P_INVCateg = TRIM (Codes.Eng_Short)  .
END.
ELSE DO:
   ASSIGN LC_Work = "" 
          LL_work = FALSE  .
   /*RUN util\InpCombo.w ("Invoice Category","Life/Non Life Invoice ...",
                       ("Life,Non Life"+ "|" + "L,N" ),
                       ( CHR (10) + chr(10) + chr(10) + 
                       "You have to choose a Life/Non Life Category for your Invoice : " + CHR(10)  
                      ),
                       INPUT-OUTPUT LC_Work, 
                      INPUT-OUTPUT LL_Work).*/
   RUN util\InpFill.w ("Invoice Category",
                       "Life/Non Life Invoice ...",
                       ( "You have to enter Life/Non Life Share Percentages for your Invoice  " + CHR(10)+
                        P_refer  ),
                       INPUT-OUTPUT LC_Work, 
                       INPUT-OUTPUT LL_Work).

   IF LL_Work OR TRIM (LC_Work) = "" OR TRIM (LC_Work) = ? THEN DO:
      MESSAGE "You must enter Life/Non Life Share Percentages !!! "
      VIEW-AS ALERT-BOX ERROR.
      RETURN "NO-INV-CATEGORY".
   END.
   ASSIGN P_INVCateg = LC_Work .
END.

RETURN "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenDetails MAIN-WIN 
PROCEDURE OpenDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   OPEN QUERY ITEMS-BRW
          FOR EACH INVDET WHERE INVDET.ReferCode = INVOICES.ReferCode
                            AND INVDET.SerialNo  = INVOICES.SerialNo NO-LOCK.
   DISPLAY ITEMS-BRW
      WITH FRAME MAIN-UPDATE-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i

  /* incl\TM-IPOQr.i */
 
IF LI_PIN > 0 THEN DO:
    OPEN QUERY MAIN-BRW
        FOR EACH INVOICES WHERE INVOICES.InvType = LC_Type
                            AND INVOICES.IsPending = LL_Pending
                            AND INVOICES.PIN = LI_PIN USE-INDEX BYTYPEPIN NO-LOCK,
            EACH CURRENCY OF INVOICES NO-LOCK,
            EACH PERSONS OF INVOICES NO-LOCK.
 END.
 ELSE DO:
    OPEN QUERY MAIN-BRW
        FOR EACH INVOICES WHERE INVOICES.InvType = LC_Type
                            AND INVOICES.IsPending = LL_Pending USE-INDEX BYTYPEPIN NO-LOCK,
            EACH CURRENCY OF INVOICES NO-LOCK,
            EACH PERSONS OF INVOICES NO-LOCK.
 END.

 /*
 OPEN QUERY MAIN-BRW
        FOR EACH INVOICES WHERE INVOICES.InvType = LC_Type
                            AND INVOICES.InvType <= LC_ToType
                            AND INVOICES.IsPending = LL_Pending
                            AND INVOICES.PIN >= LI_FromPIN
                            AND INVOICES.PIN <= LI_ToPIN USE-INDEX BYTYPEPIN NO-LOCK,
            EACH CURRENCY OF INVOICES NO-LOCK,
            EACH PERSONS OF INVOICES NO-LOCK.
            /* BY INVOICES.InvDate DESCENDING. */
 */
 DO WITH FRAME MAIN-FRAME:
    ASSIGN MAIN-BRW:TOOLTIP = LC_Name + " " +
                     (IF LL_Pending THEN "Pending " ELSE "") +
                     (IF LC_Type = "A" THEN ""
                         ELSE (IF LC_Type = "R" THEN "Receivable" ELSE "Payable")) +
                     " Invoices"
           LI_Work = MAIN-BRW:GET-REPOSITIONED-ROW().
    MAIN-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
 END.
 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintVoucher MAIN-WIN 
PROCEDURE PrintVoucher :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 Assign lc_filter = "Invoices.referCode = '" + Invoices.referCode + "' and INVOICES.SerialNo = " + string(Invoices.SerialNo)
          lc_Program = "insur\reports\sna\reports0.prl"
          Lc_Report  = "Pay_receiv".
      
      
      
   IF GL_DEVELOP THEN MESSAGE lc_filter.
   /* Call the report engine routine: */
   
   IF NOT INVOICES.IsPending THEN 
        RUN util\R-Print.w (LC_Program,    /* Library Name */
                          LC_Report,     /* Report Name */
                          "Payable/Receivale voucher...",
                          "O",           /* Override Filter */
                          LC_Filter,     /* Filter */
                          "",            /* Parameters */
                          0).            /* #Copies */
    ELSE
       MESSAGE "Can not print UNPOSTED Invoices !!" VIEW-AS ALERT-BOX.
       
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   RUN OpenDetails.
   ASSIGN LL_Work = (LC_Action = "View")
          INVDET.AmtFC:READ-ONLY IN BROWSE ITEMS-BRW = LL_Work
          /* INVDET.GL_No:READ-ONLY IN BROWSE ITEMS-BRW = LL_Work AND (LL_FixdGLNO) */
          INVDET.ItemDesc:READ-ONLY IN BROWSE ITEMS-BRW = LL_Work
          INVDET.ItemQty:READ-ONLY IN BROWSE ITEMS-BRW = LL_Work
          INVDET.UnitPrice:READ-ONLY IN BROWSE ITEMS-BRW = LL_Work
          ITEMS-BRW:SENSITIVE = yes
          INVOICES.InvDesc:READ-ONLY = LL_Work
          INVOICES.InvDesc:SENSITIVE = yes.

   DISPLAY ITEMS-BRW 
      WITH FRAME MAIN-UPDATE-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDocHdr MAIN-WIN 
PROCEDURE UpdateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
   ASSIGN LI_Work    = 0
          LD_TotDBLC = 0
          LD_TotCRLC = 0.
   FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                       AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                       AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1.
       IF GLDOCDET.LC_Amount < 0
          THEN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
          ELSE LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
   END.
   ASSIGN GLDOCHDR.Nbr_Details = LI_Work
          GLDOCHDR.LC_Debit    = LD_TotDBLC 
          GLDOCHDR.LC_Credit   = LD_TotCRLC
          GLDOCHDR.Balanced    = (GLDOCHDR.LC_Debit = GLDOCHDR.LC_Credit).
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) OR
     (LC_FOCUS = "C" AND CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

