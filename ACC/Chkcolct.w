&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
         File: acc\ChkColct.w
  Description: Checks For Collection 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

&SCOPED-DEFINE MODULE        CHKISSU

/* Parameters Definitions ---                                           */

&SCOPED-DEFINE GL-CHECKS        "_GL-CASH"
&SCOPED-DEFINE GL-CHECKS-HAND   "CHECKS-AT-HAND"
&SCOPED-DEFINE GL-CHECKS-SENT   "CHECKS-COLLECTION"
&SCOPED-DEFINE GL-CHECKS-RTRN   "CHK-RETURNED"
&SCOPED-DEFINE GL-CASH          "CASH"
&SCOPED-DEFINE BACK-DATED-LIMIT "CK-BACK-DATED"
&SCOPED-DEFINE POST-DATED-LIMIT "CK-POST-DATED"

/* TEMPLATE VARIABLES:                                                */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.
&ELSE
    {incl\sysvar.i}
&ENDIF

{\dqprog\incl\Process.i}        /* Variables used to Disbale/Enable Menu Item */



DEF VAR CRLF                AS CHAR                  NO-UNDO.
DEF VAR LC_ACTION           AS CHAR                  NO-UNDO.
DEF VAR LC_MOVE             AS CHAR                  NO-UNDO.
DEF VAR LL_VIEWED           AS LOG                   NO-UNDO.
DEF VAR LL_LOOP             AS LOG                   NO-UNDO.
DEF VAR MAIN-REC            AS RECID                 NO-UNDO.
DEF VAR ADDED-REC           AS RECID                 NO-UNDO.
DEF VAR LC_FOCUS            AS CHAR INIT "M"         NO-UNDO.
DEF VAR LL_CHOICE           AS LOG                   NO-UNDO.
DEF VAR LC_ORD_MAIN         AS CHAR INIT "1"         NO-UNDO.
DEF VAR LC_ORDLST_MAIN      AS CHAR                  NO-UNDO.
DEF VAR LI_ORD_MAIN         AS INT                   NO-UNDO.
DEF VAR LR_WORK             AS RECID                 NO-UNDO.
DEF VAR LD_WORK             AS DECIMAL               NO-UNDO.
DEF VAR LC_WORK             AS CHAR                  NO-UNDO.
DEF VAR LC_WORK1            AS CHAR                  NO-UNDO.
DEF VAR WH_WORK             AS WIDGET-HANDLE         NO-UNDO.
DEF VAR WH_FIELD-WIDGET     AS WIDGET-HANDLE         NO-UNDO.
DEF VAR H_WORK              AS HANDLE                NO-UNDO.
DEF VAR LL_WORK             AS LOG                   NO-UNDO.
DEF VAR LI_WORK             AS INT                   NO-UNDO.
DEF VAR LC_LOGMSG           AS CHAR                  NO-UNDO.
DEF VAR LL_HELP             AS LOG INIT False        NO-UNDO.
DEF VAR LL_MODIFIED         AS LOG                   NO-UNDO.
DEF VAR LL_TRANSWARN        AS LOG INIT False        NO-UNDO.

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF

DEF VAR LC_Called_Modules   AS CHAR                  NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LI_Fiscal           AS INT     NO-UNDO.
DEF VAR LI_DocNo            AS INT     NO-UNDO.
DEF VAR LC_CurList          AS CHAR    NO-UNDO.
DEF VAR LC_Option           AS CHAR    NO-UNDO.
DEF VAR LC_FromCur          AS CHAR    NO-UNDO.
DEF VAR LC_ToCur            AS CHAR    NO-UNDO.
DEF VAR LI_FromDoc          AS INT     NO-UNDO.
DEF VAR LI_ToDoc            AS INT     NO-UNDO.
DEF VAR LR_RECID            AS RECID   NO-UNDO.
DEF VAR LC_LocalCY          AS CHAR    NO-UNDO.
DEF VAR LC_CashGL           AS CHAR    NO-UNDO.
DEF VAR LD_Today            AS DATE    NO-UNDO.
DEF VAR LD_Date             AS DATE    NO-UNDO.
DEF VAR LC_BnkName          AS CHAR    NO-UNDO.
DEF VAR LC_BnkName1         AS CHAR    NO-UNDO.
DEF VAR LI_sav              AS INT     NO-UNDO.
DEF VAR LI_sav_dest         AS INT     NO-UNDO.
DEF VAR LI_sav_pin          AS INT     NO-UNDO.
DEF VAR Ld_sav_date         AS DATE    NO-UNDO.
DEF VAR LI_sav_accno1       AS CHAR    NO-UNDO.
DEF VAR LI_sav_pin1         AS INT     NO-UNDO.
DEF VAR LI_sav_CESSNO       AS INT     NO-UNDO.
DEF VAR LC_ChecksGLNo       AS CHAR    NO-UNDO.
DEF VAR LC_CashGLNo         AS CHAR    NO-UNDO.
DEF VAR LI_Doc_No           AS INT     NO-UNDO.
DEF VAR LI_DocDetail        AS INT     NO-UNDO.
DEF VAR LD_TotDBLC          AS DECIMAL NO-UNDO.
DEF VAR LD_TotCRLC          AS DECIMAL NO-UNDO.
DEF VAR LC_CCurCode         AS CHAR    NO-UNDO.
DEF VAR LD_CCAmount         AS DECIMAL NO-UNDO.
DEF VAR LD_OCAmount         AS DECIMAL NO-UNDO.
DEF VAR LD_LCAmount         AS DECIMAL NO-UNDO.
DEF VAR LD_FCAmount         AS DECIMAL NO-UNDO.
DEF VAR LI_sav_USRNO        AS INT     NO-UNDO.
DEF VAR LI_TOTNBRCHK        AS INT     NO-UNDO.
DEF VAR LI_SAVCLR_BNK       AS INT     NO-UNDO.

DEF VAR LI_FromBk       AS INT  NO-UNDO.
DEF VAR LI_ToBk         AS INT  NO-UNDO.
DEF VAR LI_FromDrawee   AS INT  NO-UNDO.
DEF VAR LI_ToDrawee     AS INT  NO-UNDO.
DEF VAR LI_FromCess     AS INT  NO-UNDO.
DEF VAR LI_ToCess       AS INT  NO-UNDO.
DEF VAR LC_Show         AS CHAR NO-UNDO.
DEF VAR LI_BackDays     AS INT  NO-UNDO.
DEF VAR LI_PostDays     AS INT  NO-UNDO.
DEF VAR LL_Sound        AS LOG  NO-UNDO.
DEF VAR LR_HdrRecID     AS RECID NO-UNDO.

DEF NEW SHARED TEMP-TABLE CHECKS NO-UNDO LIKE CFLOWDET.

DEF STREAM R-STREAM.
DEFINE VARIABLE LI_CCDec AS INTEGER    NO-UNDO.

{incl\RollBack.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME JOURNAL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CFLOWDET CFLOWTRN PERSONS CURRENCY

/* Definitions for BROWSE JOURNAL-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-JOURNAL-BRW ~
String(CFLOWDET.CFYear,"9999") + "/" + Substr(STRING (CFLOWDET.CFDocNo,"99999999999"),1,4) + "-" + Substr(STRING (CFLOWDET.CFDocNo,"99999999999"),5) ~
CURRENCY.Cur_Short +  " "  + Trim(String(CFLOWDET.CheckAmt, ">>>,>>>,>>>,>>9.99<")) ~
CFLOWDET.ChkNo CFLOWDET.Drawer CFLOWDET.ChkDate CFLOWDET.BankNo ~
CFLOWDET.ClearSession CFLOWDET.Drawee PERSONS.FirstName CFLOWDET.ValueDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-JOURNAL-BRW 
&Scoped-define QUERY-STRING-JOURNAL-BRW FOR EACH CFLOWDET ~
      WHERE ((CFLOWDET.BankNo = LI_DESTBK AND LI_DESTBK <> 0) ~
 OR (CFLOWDET.BankNo > 0 AND LI_DESTBK = 0)) ~
 AND ((CFLOWDET.ClearSession = LI_CESS_NO AND LI_CESS_NO <> 0) ~
 OR (LI_CESS_NO = 0)) ~
 AND ((CFLOWDET.Drawee = LI_PIN AND LI_PIN <> 0) ~
 OR (LI_PIN = 0))  ~
 AND CFLOWDET.Cur_Code >= LC_fromCur ~
 AND CFLOWDET.Cur_Code <= LC_toCur  ~
 AND ((LI_SHOW = 0 AND CFLOWDET.CFStatus = "1") ~
 OR   (LI_SHOW = 1 AND CFLOWDET.CFStatus = "3") ~
 OR   (LI_SHOW = 2 AND CFLOWDET.CFStatus = "2") ~
 OR   (LI_SHOW = 3 AND CFLOWDET.CFStatus = "4") ~
 OR   (LI_SHOW = 4 AND CFLOWDET.CFStatus = "5") ~
 OR   (LI_SHOW = 5 AND CFLOWDET.CFStatus = "C")) ~
 AND CFLOWDET.CFMode = "K" NO-LOCK, ~
      EACH CFLOWTRN OF CFLOWDET NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET NO-LOCK
&Scoped-define OPEN-QUERY-JOURNAL-BRW OPEN QUERY JOURNAL-BRW FOR EACH CFLOWDET ~
      WHERE ((CFLOWDET.BankNo = LI_DESTBK AND LI_DESTBK <> 0) ~
 OR (CFLOWDET.BankNo > 0 AND LI_DESTBK = 0)) ~
 AND ((CFLOWDET.ClearSession = LI_CESS_NO AND LI_CESS_NO <> 0) ~
 OR (LI_CESS_NO = 0)) ~
 AND ((CFLOWDET.Drawee = LI_PIN AND LI_PIN <> 0) ~
 OR (LI_PIN = 0))  ~
 AND CFLOWDET.Cur_Code >= LC_fromCur ~
 AND CFLOWDET.Cur_Code <= LC_toCur  ~
 AND ((LI_SHOW = 0 AND CFLOWDET.CFStatus = "1") ~
 OR   (LI_SHOW = 1 AND CFLOWDET.CFStatus = "3") ~
 OR   (LI_SHOW = 2 AND CFLOWDET.CFStatus = "2") ~
 OR   (LI_SHOW = 3 AND CFLOWDET.CFStatus = "4") ~
 OR   (LI_SHOW = 4 AND CFLOWDET.CFStatus = "5") ~
 OR   (LI_SHOW = 5 AND CFLOWDET.CFStatus = "C")) ~
 AND CFLOWDET.CFMode = "K" NO-LOCK, ~
      EACH CFLOWTRN OF CFLOWDET NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET NO-LOCK.
&Scoped-define TABLES-IN-QUERY-JOURNAL-BRW CFLOWDET CFLOWTRN PERSONS ~
CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-JOURNAL-BRW CFLOWDET
&Scoped-define SECOND-TABLE-IN-QUERY-JOURNAL-BRW CFLOWTRN
&Scoped-define THIRD-TABLE-IN-QUERY-JOURNAL-BRW PERSONS
&Scoped-define FOURTH-TABLE-IN-QUERY-JOURNAL-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */

/* Definitions for FRAME MODIFY-CHECK                                   */
&Scoped-define FIELDS-IN-QUERY-MODIFY-CHECK CFLOWDET.CFYear ~
CFLOWDET.CFDocNo CFLOWDET.CFSeq CFLOWDET.CheckAmt CFLOWDET.Drawer 
&Scoped-define QUERY-STRING-MODIFY-CHECK FOR EACH CFLOWDET SHARE-LOCK
&Scoped-define OPEN-QUERY-MODIFY-CHECK OPEN QUERY MODIFY-CHECK FOR EACH CFLOWDET SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MODIFY-CHECK CFLOWDET
&Scoped-define FIRST-TABLE-IN-QUERY-MODIFY-CHECK CFLOWDET


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS STATIONS.AcceptCash STATIONS.PayCash ~
STATIONS.AccountSettle STATIONS.CheckPayment 
&Scoped-define ENABLED-TABLES STATIONS
&Scoped-define FIRST-ENABLED-TABLE STATIONS
&Scoped-Define ENABLED-OBJECTS B_Find B_Reports B_Help B_Done SEL-CurList ~
LI_Show LI_DESTBK LI_CESS_NO LI_PIN JOURNAL-BRW LC_Editor RECT-5 RECT-6 ~
RECT-7 RECT-8 
&Scoped-Define DISPLAYED-FIELDS STATIONS.AcceptCash STATIONS.PayCash ~
STATIONS.AccountSettle STATIONS.CheckPayment STATIONS.CashName 
&Scoped-define DISPLAYED-TABLES STATIONS
&Scoped-define FIRST-DISPLAYED-TABLE STATIONS
&Scoped-Define DISPLAYED-OBJECTS SEL-CurList LI_DESTBK LC_DestName LI_PIN ~
LC_FullName LC_Editor LC_Station LC_Cashier 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-JOURNAL-BRW 
       MENU-ITEM m_SetBankNo    LABEL "Set Bank No"   
       MENU-ITEM m_AllBanks     LABEL "  All Banks"   
       MENU-ITEM m_SetSessionNo LABEL "Set Session no"
       MENU-ITEM m_AllSessions  LABEL "  All Sessions"
       MENU-ITEM m_SetDraweeBank LABEL "Set Drawee Bank"
       MENU-ITEM m_AllDraweeBanks LABEL "  All Drawee Banks"
       MENU-ITEM m_ViewAllRecords LABEL "View All Records".


/* Definitions of the field level widgets                               */
DEFINE BUTTON B_CANCEL_CHK 
     LABEL "Cancel Selected Check":L 
     SIZE 30 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_CANCL_DOC 
     LABEL "Show Cancelled A/c Doc":L 
     SIZE 30 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_CLEAR-1 
     LABEL "Selected Check is Cleared":L 
     SIZE 63.6 BY 1.24
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_CLEAR_ALL 
     LABEL "Set All Listed Checks as Cleared":L 
     SIZE 63.6 BY 1.24
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_COLCT-1 
     LABEL "Send Selected Check to Bank":L 
     SIZE 63.6 BY 1.24
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_COLCT_ALL 
     LABEL "Send All Checks to Bank":L 
     SIZE 63.6 BY 1.24
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Find 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U
     LABEL "Find Check":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Find a check"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_GLDoc 
     LABEL "Show Collection A/c D&oc":L 
     SIZE 30 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_INACC 
     LABEL "Receive  Bank Advice":L 
     SIZE 63.6 BY 1.24
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_INACC_ALL 
     LABEL "All Listed Checks Placed in Bank a/c":L 
     SIZE 63.6 BY 1.24
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_MODI_CHK 
     LABEL "Modify Check Information":L 
     SIZE 30 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_RTN_CHK 
     LABEL "Check Returned Unpaid":L 
     SIZE 30 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_RTN_DOC 
     LABEL "Show Returned A/c Doc":L 
     SIZE 30 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_RVOK_CHK 
     LABEL "Check Back on Hand":L 
     SIZE 30 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_SettlementDetails 
     LABEL "Show Settlement &Details":L 
     SIZE 30 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 81.8 BY 3.05 TOOLTIP "Check Settlement Description"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cashier AS CHARACTER FORMAT " X(256)":U 
     LABEL "Cashier" 
      VIEW-AS TEXT 
     SIZE 47.8 BY .62
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_DestName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 67.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FullName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 88.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Remarks AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 57.8 BY 1.05 TOOLTIP "Warning"
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " XXXX":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 8.6 BY .62
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_CESS_NO AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Session" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.2 BY 1.05 TOOLTIP "Clearing Session"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_DESTBK AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Bank no" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Drawee" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Show AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "On Hand ", 0,
"In Collection ", 1,
"In Bank ", 2,
"Cleared ", 3,
"Returned ", 4,
"Cancelled ", 5
     SIZE 17.8 BY 4.52 TOOLTIP "Select what to List"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 5.14.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.6 BY 2.48.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32.6 BY 7.52.

DEFINE RECTANGLE RECT-79
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19.8 BY 5.14.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65 BY 3.1.

DEFINE VARIABLE SEL-CurList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13.4 BY 4.57 TOOLTIP "Select Currency"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE BUTTON B_Cancel_MODCHK AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_MODCHK DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_MODCHK AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_bkName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 80.4 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_chkno AS CHARACTER FORMAT "X(11)":U 
     LABEL "Check No" 
     VIEW-AS FILL-IN 
     SIZE 15.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CLR_BK AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 80.4 BY 1.05
     BGCOLOR 15 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_curdes AS CHARACTER FORMAT "X(5)":U 
     LABEL "Check Amount" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_chkdate AS DATE FORMAT "99/99/9999":U 
     LABEL "Check Date" 
     VIEW-AS FILL-IN 
     SIZE 15.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_CLR_BNK AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Clearing Bank" 
     VIEW-AS FILL-IN 
     SIZE 15.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_drawee AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Drawee Bk" 
     VIEW-AS FILL-IN 
     SIZE 15.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 114.2 BY 1.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY JOURNAL-BRW FOR 
      CFLOWDET, 
      CFLOWTRN, 
      PERSONS, 
      CURRENCY SCROLLING.

DEFINE QUERY MODIFY-CHECK FOR 
      CFLOWDET SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE JOURNAL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS JOURNAL-BRW MAIN-WIN _STRUCTURED
  QUERY JOURNAL-BRW NO-LOCK DISPLAY
      String(CFLOWDET.CFYear,"9999") + "/" + Substr(STRING (CFLOWDET.CFDocNo,"99999999999"),1,4) + "-" + Substr(STRING (CFLOWDET.CFDocNo,"99999999999"),5) COLUMN-LABEL "Document no." FORMAT "X(20)":U
            COLUMN-FGCOLOR 4
      CURRENCY.Cur_Short +  " "  + Trim(String(CFLOWDET.CheckAmt, ">>>,>>>,>>>,>>9.99<")) COLUMN-LABEL "Check Amount" FORMAT "X(25)":U
      CFLOWDET.ChkNo FORMAT "X(11)":U
      CFLOWDET.Drawer COLUMN-LABEL "Drawer Name" FORMAT "X(35)":U
            COLUMN-FONT 4
      CFLOWDET.ChkDate FORMAT "99/99/9999":U
      CFLOWDET.BankNo COLUMN-LABEL "Sent to" FORMAT ">>9":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CFLOWDET.ClearSession COLUMN-LABEL "Sess#" FORMAT ">>>>>>":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      CFLOWDET.Drawee COLUMN-LABEL "Drawee" FORMAT ">>>>>>>9":U
      PERSONS.FirstName COLUMN-LABEL "Drawee Bank Name" FORMAT "X(50)":U
            COLUMN-FONT 4
      CFLOWDET.ValueDate COLUMN-LABEL "Value Date" FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 147.2 BY 12.1
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MODIFY-CHECK
     CFLOWDET.CFYear AT ROW 1.24 COL 16 COLON-ALIGNED
          LABEL "Document"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CFLOWDET.CFDocNo AT ROW 1.24 COL 23.4 COLON-ALIGNED NO-LABEL FORMAT "99999999999"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CFLOWDET.CFSeq AT ROW 1.24 COL 40.6 NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_curdes AT ROW 1.24 COL 54.8 HELP
          "Currency Description"
     CFLOWDET.CheckAmt AT ROW 1.24 COL 85.2 NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30.8 BY 1.05
          BGCOLOR 1 FGCOLOR 15 FONT 23
     CFLOWDET.Drawer AT ROW 2.67 COL 8.8
          LABEL "Drawer"
          VIEW-AS FILL-IN 
          SIZE 98 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 23
     LC_Editor AT ROW 4 COL 2.2 HELP
          "A/c Document Description" NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 114.2 BY 2.71 TOOLTIP "Check Settlement Description"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LI_drawee AT ROW 6.95 COL 34.4 RIGHT-ALIGNED HELP
          "Enter Drawee" DEBLANK  AUTO-RETURN 
     LC_bkName AT ROW 6.95 COL 34 COLON-ALIGNED NO-LABEL
     LC_chkno AT ROW 8.38 COL 34.4 RIGHT-ALIGNED HELP
          "Enter the check number" DEBLANK  AUTO-RETURN 
     LD_chkdate AT ROW 9.81 COL 34.4 RIGHT-ALIGNED HELP
          "Enter the check Date" DEBLANK  AUTO-RETURN 
     LI_CLR_BNK AT ROW 11.24 COL 34.4 RIGHT-ALIGNED DEBLANK  AUTO-RETURN 
     LC_CLR_BK AT ROW 11.24 COL 34 COLON-ALIGNED NO-LABEL
     B_OK_MODCHK AT ROW 12.81 COL 3.2 HELP
          "OK & Exit"
     B_Cancel_MODCHK AT ROW 12.81 COL 19.8 HELP
          "Cancel & Exit"
     B_Help_MODCHK AT ROW 12.81 COL 109.6 HELP
          "Help"
     RECT-4 AT ROW 12.57 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 17.8 ROW 5.57
         SCROLLABLE SIZE 116.8 BY 14.71
         FONT 8
         TITLE "Modifying Check Information":L.

DEFINE FRAME MAIN-FRAME
     B_Find AT ROW 1.62 COL 117.8 HELP
          "Query on Accepted Checks"
     B_Reports AT ROW 1.62 COL 131.6 HELP
          "Reporting"
     B_Help AT ROW 1.62 COL 137 HELP
          "Help"
     B_Done AT ROW 1.62 COL 142.4 HELP
          "Exit Process"
     SEL-CurList AT ROW 1.81 COL 61 HELP
          "Available Cash Currencies" NO-LABEL
     LI_Show AT ROW 1.91 COL 98 HELP
          "Show Checks by Status" NO-LABEL
     STATIONS.AcceptCash AT ROW 2.14 COL 75
          VIEW-AS TOGGLE-BOX
          SIZE 18 BY .71
          FGCOLOR 4 FONT 4
     STATIONS.PayCash AT ROW 3.14 COL 75
          VIEW-AS TOGGLE-BOX
          SIZE 15.2 BY .71
          FGCOLOR 4 FONT 4
     B_GLDoc AT ROW 3.38 COL 118 HELP
          "Show Collection Accounting Document"
     STATIONS.AccountSettle AT ROW 4 COL 75
          LABEL "Current a/c"
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .71 TOOLTIP "Current a/c Settlement"
          FGCOLOR 4 FONT 4
     B_SettlementDetails AT ROW 4.76 COL 118 HELP
          "Show Check Settlement Details"
     STATIONS.CheckPayment AT ROW 4.95 COL 75
          LABEL "Issue Checks"
          VIEW-AS TOGGLE-BOX
          SIZE 17.2 BY .71
          FGCOLOR 4 FONT 4
     LC_Remarks AT ROW 5.33 COL 2.8 NO-LABEL
     B_RTN_CHK AT ROW 6.14 COL 118 HELP
          "Check was Returned Unpaid"
     B_CANCEL_CHK AT ROW 6.14 COL 118 HELP
          "Cancel Selected Check"
     B_RTN_DOC AT ROW 6.14 COL 118 HELP
          "Show Returned  Check A/c Document"
     B_CANCL_DOC AT ROW 6.14 COL 118 HELP
          "Show Cancelled  A/c Document"
     LI_DESTBK AT ROW 6.62 COL 12 COLON-ALIGNED HELP
          "Enter Clearing Destination number" DEBLANK  AUTO-RETURN 
     LC_DestName AT ROW 6.62 COL 25.4 COLON-ALIGNED NO-LABEL
     LI_CESS_NO AT ROW 6.62 COL 103.6 COLON-ALIGNED HELP
          "Enter Session no." AUTO-RETURN 
     B_MODI_CHK AT ROW 7.52 COL 118 HELP
          "Modify Check Information."
     B_RVOK_CHK AT ROW 7.52 COL 118 HELP
          "Selected Check is Back on Hand"
     LI_PIN AT ROW 7.71 COL 12 COLON-ALIGNED HELP
          "Enter Drawee Bank PIN" DEBLANK  AUTO-RETURN 
     LC_FullName AT ROW 7.71 COL 25.4 COLON-ALIGNED NO-LABEL
     JOURNAL-BRW AT ROW 9.05 COL 148.4 RIGHT-ALIGNED HELP
          "Checks Journal"
     LC_Editor AT ROW 21.33 COL 2.2 HELP
          "A/c Document Description" NO-LABEL
     B_COLCT-1 AT ROW 21.57 COL 85.2 HELP
          "Send Selected Check to Bank"
     B_INACC AT ROW 21.57 COL 85.2 HELP
          "Receive Bank Advice"
     B_CLEAR-1 AT ROW 21.57 COL 85.2 HELP
          "Collection of One Check"
     B_COLCT_ALL AT ROW 23 COL 85.2 HELP
          "Send All List Checks to Bank"
     B_CLEAR_ALL AT ROW 23 COL 85.2 HELP
          "Collection of All Checks"
     B_INACC_ALL AT ROW 23 COL 85.2 HELP
          "All Listed Checks Placed in Bank a/c"
     LC_Station AT ROW 1.67 COL 10.8 COLON-ALIGNED
     STATIONS.CashName AT ROW 2.43 COL 10.8 COLON-ALIGNED
          LABEL "Name" FORMAT " X(16)"
           VIEW-AS TEXT 
          SIZE 47.8 BY .62
          BGCOLOR 14 FGCOLOR 1 
     LC_Cashier AT ROW 3.19 COL 10.8 COLON-ALIGNED
     RECT-79 AT ROW 1.43 COL 97
     RECT-5 AT ROW 1.43 COL 2.2
     RECT-6 AT ROW 6.48 COL 2.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149 BY 23.81
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-7 AT ROW 1.43 COL 116.4
     RECT-8 AT ROW 21.33 COL 84.4
     " View Checks" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 1.1 COL 98.2
          FONT 4
     " Currencies" VIEW-AS TEXT
          SIZE 11.4 BY .62 AT ROW 1.1 COL 61
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 149 BY 23.81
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
         TITLE              = "Checks for Collection"
         COLUMN             = 15.6
         ROW                = 7.33
         HEIGHT             = 23.81
         WIDTH              = 149
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = yes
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
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB JOURNAL-BRW LC_FullName MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX STATIONS.AccountSettle IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR BUTTON B_CANCEL_CHK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_CANCL_DOC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_CLEAR-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_CLEAR_ALL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_COLCT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_COLCT_ALL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Find:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CHKACC-HELP".

/* SETTINGS FOR BUTTON B_GLDoc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CHKCOL-FORM".

/* SETTINGS FOR BUTTON B_INACC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_INACC_ALL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_MODI_CHK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_RTN_CHK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_RTN_DOC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_RVOK_CHK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SettlementDetails IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN STATIONS.CashName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR TOGGLE-BOX STATIONS.CheckPayment IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR BROWSE JOURNAL-BRW IN FRAME MAIN-FRAME
   ALIGN-R                                                              */
ASSIGN 
       JOURNAL-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
       JOURNAL-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-JOURNAL-BRW:HANDLE
       JOURNAL-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3.

/* SETTINGS FOR FILL-IN LC_Cashier IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DestName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Editor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_FullName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Remarks IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LC_Remarks:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_CESS_NO IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       LI_CESS_NO:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LI_Show IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
/* SETTINGS FOR RECTANGLE RECT-79 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MODIFY-CHECK
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MODIFY-CHECK:HIDDEN           = TRUE
       FRAME MODIFY-CHECK:HEIGHT           = 14.71
       FRAME MODIFY-CHECK:WIDTH            = 116.8
       FRAME MODIFY-CHECK:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_MODCHK:PRIVATE-DATA IN FRAME MODIFY-CHECK     = 
                "MODCHK-FORM".

/* SETTINGS FOR FILL-IN CFLOWDET.CFDocNo IN FRAME MODIFY-CHECK
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN CFLOWDET.CFSeq IN FRAME MODIFY-CHECK
   NO-ENABLE ALIGN-L EXP-LABEL                                          */
/* SETTINGS FOR FILL-IN CFLOWDET.CFYear IN FRAME MODIFY-CHECK
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CFLOWDET.CheckAmt IN FRAME MODIFY-CHECK
   NO-ENABLE ALIGN-L EXP-LABEL                                          */
/* SETTINGS FOR FILL-IN CFLOWDET.Drawer IN FRAME MODIFY-CHECK
   NO-ENABLE ALIGN-L EXP-LABEL                                          */
/* SETTINGS FOR FILL-IN LC_bkName IN FRAME MODIFY-CHECK
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_bkName:HIDDEN IN FRAME MODIFY-CHECK           = TRUE.

/* SETTINGS FOR FILL-IN LC_chkno IN FRAME MODIFY-CHECK
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LC_CLR_BK IN FRAME MODIFY-CHECK
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_curdes IN FRAME MODIFY-CHECK
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       LC_Editor:READ-ONLY IN FRAME MODIFY-CHECK        = TRUE.

/* SETTINGS FOR FILL-IN LD_chkdate IN FRAME MODIFY-CHECK
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LI_CLR_BNK IN FRAME MODIFY-CHECK
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LI_drawee IN FRAME MODIFY-CHECK
   ALIGN-R                                                              */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MODIFY-CHECK
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE JOURNAL-BRW
/* Query rebuild information for BROWSE JOURNAL-BRW
     _TblList          = "ims.CFLOWDET,ims.CFLOWTRN OF ims.CFLOWDET,ims.PERSONS WHERE ims.CFLOWDET ...,ims.CURRENCY OF ims.CFLOWDET"
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,"
     _Where[1]         = "((CFLOWDET.BankNo = LI_DESTBK AND LI_DESTBK <> 0)
 OR (CFLOWDET.BankNo > 0 AND LI_DESTBK = 0))
 AND ((CFLOWDET.ClearSession = LI_CESS_NO AND LI_CESS_NO <> 0)
 OR (LI_CESS_NO = 0))
 AND ((CFLOWDET.Drawee = LI_PIN AND LI_PIN <> 0)
 OR (LI_PIN = 0)) 
 AND CFLOWDET.Cur_Code >= LC_fromCur
 AND CFLOWDET.Cur_Code <= LC_toCur 
 AND ((LI_SHOW = 0 AND CFLOWDET.CFStatus = ""1"")
 OR   (LI_SHOW = 1 AND CFLOWDET.CFStatus = ""3"")
 OR   (LI_SHOW = 2 AND CFLOWDET.CFStatus = ""2"")
 OR   (LI_SHOW = 3 AND CFLOWDET.CFStatus = ""4"")
 OR   (LI_SHOW = 4 AND CFLOWDET.CFStatus = ""5"")
 OR   (LI_SHOW = 5 AND CFLOWDET.CFStatus = ""C""))
 AND CFLOWDET.CFMode = ""K"""
     _JoinCode[2]      = "CFLOWDET.Drawee = PERSONS.PIN"
     _JoinCode[3]      = "PERSONS.PIN = CFLOWDET.Drawee"
     _FldNameList[1]   > "_<CALC>"
"String(CFLOWDET.CFYear,""9999"") + ""/"" + Substr(STRING (CFLOWDET.CFDocNo,""99999999999""),1,4) + ""-"" + Substr(STRING (CFLOWDET.CFDocNo,""99999999999""),5)" "Document no." "X(20)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"CURRENCY.Cur_Short +  "" ""  + Trim(String(CFLOWDET.CheckAmt, "">>>,>>>,>>>,>>9.99<""))" "Check Amount" "X(25)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CFLOWDET.ChkNo
"CFLOWDET.ChkNo" ? "X(11)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CFLOWDET.Drawer
"CFLOWDET.Drawer" "Drawer Name" "X(35)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   = ims.CFLOWDET.ChkDate
     _FldNameList[6]   > ims.CFLOWDET.BankNo
"CFLOWDET.BankNo" "Sent to" ? "integer" 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.CFLOWDET.ClearSession
"CFLOWDET.ClearSession" "Sess#" ">>>>>>" "integer" 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CFLOWDET.Drawee
"CFLOWDET.Drawee" "Drawee" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "Drawee Bank Name" "X(50)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.CFLOWDET.ValueDate
"CFLOWDET.ValueDate" "Value Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE JOURNAL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MODIFY-CHECK
/* Query rebuild information for FRAME MODIFY-CHECK
     _TblList          = "ims.CFLOWDET"
     _Query            is NOT OPENED
*/  /* FRAME MODIFY-CHECK */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON CTRL-C OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-FRAME
DO:
  /*
    ASSIGN FRAME MAIN-FRAME:VISIBLE = YES
         FRAME MODIFY-CHECK:VISIBLE = NO
         LI_SHOW = 0.
    APPLY "VALUE-CHANGED" TO LI_SHOW.
    APPLY "VALUE-CHANGED" TO JOURNAL-BRW.    */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MODIFY-CHECK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MODIFY-CHECK MAIN-WIN
ON END-ERROR OF FRAME MODIFY-CHECK /* Modifying Check Information */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.AcceptCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AcceptCash MAIN-WIN
ON VALUE-CHANGED OF STATIONS.AcceptCash IN FRAME MAIN-FRAME /* Accepts Cash */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.AccountSettle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.AccountSettle MAIN-WIN
ON VALUE-CHANGED OF STATIONS.AccountSettle IN FRAME MAIN-FRAME /* Current a/c */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_CANCEL_CHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CANCEL_CHK MAIN-WIN
ON CHOOSE OF B_CANCEL_CHK IN FRAME MAIN-FRAME /* Cancel Selected Check */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   RUN CheckStation.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   LL_Work = no.
   MESSAGE "Sure you want to CANCEL Check#" CFLOWDET.ChkNo SKIP
           "Amount:" CURRENCY.Cur_Short Trim(String(CFLOWDET.CheckAmt, ">>>,>>>,>>>,>>9.99<")) SKIP
           "Drawer:" CFLOWDET.Drawer SKIP(1)
           "    and REVERSE the ACCOUNTING Operation?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..." 
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN CANCL_CHK.  
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error Occured while Cancelling Check!" SKIP(1) 
              "          Operation was Aborted" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
   RUN OpenQuery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MODIFY-CHECK
&Scoped-define SELF-NAME B_Cancel_MODCHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MODCHK MAIN-WIN
ON CHOOSE OF B_Cancel_MODCHK IN FRAME MODIFY-CHECK /* Cancel */
DO:
  ASSIGN FRAME MAIN-FRAME:VISIBLE = YES
         FRAME MODIFY-CHECK:VISIBLE = NO.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_CANCL_DOC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CANCL_DOC MAIN-WIN
ON CHOOSE OF B_CANCL_DOC IN FRAME MAIN-FRAME /* Show Cancelled A/c Doc */
DO:
   FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = ENTRY(1,CFLOWDET.SignedBy,"/")
                   AND GLDOCHDR.Station_No  = INTEGER(ENTRY(2,CFLOWDET.SignedBy,"/"))
                   AND GLDOCHDR.Doc_No      = INTEGER(ENTRY(3,CFLOWDET.SignedBy,"/"))
                    NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR THEN DO:
      ASSIGN MAIN-WIN:VISIBLE = no.
      RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), no).
      ASSIGN MAIN-WIN:VISIBLE = yes
             CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
   END.
   ELSE DO:
      MESSAGE "Sorry, Check was Cancelled prior to this Feature." SKIP(1)
              "   A/c Document cannot be viewed from here." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_CLEAR-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CLEAR-1 MAIN-WIN
ON CHOOSE OF B_CLEAR-1 IN FRAME MAIN-FRAME /* Selected Check is Cleared */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   LL_Work = no.
   MESSAGE "Sure that Check#" cflowdet.chkno SKIP
           "Amount:" CURRENCY.Cur_Short Trim(String(CFLOWDET.CheckAmt, ">>>,>>>,>>>,>>9.99<")) SKIP
           "Drawer:" CFLOWDET.Drawer SKIP(1)
           "       has been CLEARED?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..." 
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN LI_TOTNBRCHK = 1.
   RUN CLEAR_CHK.  
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error Occured while trying to Clear Check#" lc_work SKIP(1)
              "    Operation Aborted - Check is Still Uncleared." 
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
   RUN OpenQuery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_CLEAR_ALL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CLEAR_ALL MAIN-WIN
ON CHOOSE OF B_CLEAR_ALL IN FRAME MAIN-FRAME /* Set All Listed Checks as Cleared */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   LL_Work = no.
   MESSAGE "Sure that ALL Checks Sent to:" LC_DestName SKIP(1)
           "Under Session#" TRIM(STRING(LI_CESS_NO,">>>>>>9")) "were CLEARED?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..." 
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN LI_TOTNBRCHK = 0.
   GET FIRST JOURNAL-BRW.
   DO WHILE AVAILABLE CFLOWDET:
      ASSIGN LI_TOTNBRCHK = LI_TOTNBRCHK + 1.
      GET NEXT JOURNAL-BRW.
   END.   
   GET FIRST JOURNAL-BRW.        
   RUN CLEAR_CHK.  
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error Occured while Clearing ALL Checks of Session#" TRIM(STRING(LI_CESS_NO,">>>>>>9")) SKIP(1)
              "   Operation is Aborted - ALL Checks are Still UNCLEARED." 
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
   RUN OpenQuery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_COLCT-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_COLCT-1 MAIN-WIN
ON CHOOSE OF B_COLCT-1 IN FRAME MAIN-FRAME /* Send Selected Check to Bank */
DO:
   DEF VAR LC_WORK2 AS CHAR NO-UNDO.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LC_Work  = CFLOWDET.ChkNo
          LC_WORK2 = ?.
   FIND FIRST BANKCLR WHERE BANKCLR.BankNo = CFLOWDET.BankNo 
        AND BANKCLR.Cur_Code = CFLOWDET.Cur_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKCLR THEN DO:
      MESSAGE "Clearing Destination record was Not Found!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.      
      RETURN NO-APPLY.
   END.        
   IF BANKCLR.STOPPED THEN DO:
      MESSAGE "Clearing Destination is Stopped!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      RETURN NO-APPLY.      
   END.   
   FIND BANKS WHERE BANKS.BankNo = BANKCLR.BankNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKS THEN DO:
      MESSAGE "Invalid Central Bank No!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      RETURN NO-APPLY.      
   END.           

   RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_WORK2).
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "Could not Find Bank Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      RETURN NO-APPLY.         
   END.
   LL_Work = no.
   MESSAGE "You're Sending Check#" lc_work SKIP
           "Amount:" CURRENCY.Cur_Short Trim(String(CFLOWDET.CheckAmt, ">>>,>>>,>>>,>>9.99<")) SKIP
           "Drawer:" CFLOWDET.Drawer SKIP(1)
           "To:" LC_WORK2 "For Collection." SKIP(1)
           "           Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..." 
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   
   ASSIGN LI_TOTNBRCHK = 1.
   RUN COLCT_CHK.  
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error Occured while Sending Check# " lc_work SKIP(1)
              "for Collection at:" LC_WORK2 SKIP(1)
              "Operation Aborted - Check Still on Hand." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
   RUN OpenQuery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_COLCT_ALL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_COLCT_ALL MAIN-WIN
ON CHOOSE OF B_COLCT_ALL IN FRAME MAIN-FRAME /* Send All Checks to Bank */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   LL_Work = no.
   MESSAGE "Sending ALL checks to:" LC_DestName SKIP(1) 
           "For Collection - Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..." 
    UPDATE LL_Work AS LOGICAL.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN LI_TOTNBRCHK = 0
          LI_Work = 0.
   GET FIRST JOURNAL-BRW.
   DO WHILE AVAILABLE CFLOWDET:
      ASSIGN LI_TOTNBRCHK = LI_TOTNBRCHK + 1
             LI_Work = LI_Work + (IF CFLOWDET.ChkDate <= TODAY THEN 1 ELSE 0).
      GET NEXT JOURNAL-BRW.
   END.
   IF LI_Work = 0 THEN DO:
      MESSAGE "ALL Listed Checks are POST DATED." SKIP(1)
              "You Cannot Send them to the Bank Yet!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   GET FIRST JOURNAL-BRW.
   RUN COLCT_CHK.  
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error occured while Sending Checks to:" LC_DestName "- Operation Aborted " 
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
   RUN OpenQuery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit */
DO:
   APPLY "ENTRY" TO SELF.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Find MAIN-WIN
ON CHOOSE OF B_Find IN FRAME MAIN-FRAME /* Find Check */
DO:
   DEF VAR LR_RecID   AS RECID NO-UNDO.
   ASSIGN LC_Work = "".
   RUN help\AccChk.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> ? AND
      LC_Work <> "" THEN DO:
      FIND CFLOWDET WHERE CFLOWDET.CFYear  = INTEGER(ENTRY(1,LC_Work))
                      AND CFLOWDET.CFDocNo = INTEGER(ENTRY(2,LC_Work)) NO-LOCK NO-ERROR.
      IF AVAILABLE CFLOWDET THEN DO:
         ASSIGN LI_Show = (IF CFLOWDET.CFStatus = "C" THEN 5
                              ELSE INTEGER(ENTRY(INTEGER(CFLOWDET.CFStatus),"0,2,1,3,4")))
                LI_DestBk = CFLOWDET.BankNo 
                LI_PIN    = CFLOWDET.Drawee
                LR_RecID  = RECID(CFLOWDET)
                SEL-CurList = ENTRY(1,SEL-CurList:LIST-ITEMS)
                LC_FromCur = "01"
                LC_ToCur   = "99".
         RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_FullName).
         FIND BANKS WHERE BANKS.BankNo = LI_DestBk NO-LOCK NO-ERROR.
         IF AVAILABLE BANKS THEN RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_DestName).
         DISPLAY SEL-CurList LI_Show LI_DestBk LC_DestName LI_PIN LC_FullName
            WITH FRAME MAIN-FRAME.
         RUN OpenQuery.
         REPOSITION JOURNAL-BRW TO RECID LR_RecID NO-ERROR.
         APPLY "ENTRY" TO JOURNAL-BRW.
         APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GLDoc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GLDoc MAIN-WIN
ON CHOOSE OF B_GLDoc IN FRAME MAIN-FRAME /* Show Collection A/c Doc */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), no).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_INACC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_INACC MAIN-WIN
ON CHOOSE OF B_INACC IN FRAME MAIN-FRAME /* Receive  Bank Advice */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   FOR EACH CHECKS:
        DELETE CHECKS.
   END.   
   ASSIGN LI_TOTNBRCHK = 0.
   GET FIRST JOURNAL-BRW.
   DO WHILE AVAILABLE CFLOWDET:
      ASSIGN LI_TOTNBRCHK = LI_TOTNBRCHK + 1.
      CREATE CHECKS.
      ASSIGN CHECKS.BankNo   = CFLOWDET.BankNo
             CHECKS.CC_Amt   = CFLOWDET.CC_Amt 
             CHECKS.CFDocNo  = CFLOWDET.CFDocNo 
             CHECKS.CFMode   = CFLOWDET.CFMode 
             CHECKS.CFSeq    = CFLOWDET.CFSeq 
             CHECKS.CFStatus = " "
             CHECKS.CFToBe   = CFLOWDET.CFToBe 
             CHECKS.CFYear   = CFLOWDET.CFYear 
             CHECKS.CheckAmt = CFLOWDET.CheckAmt 
             CHECKS.ChkDate  = CFLOWDET.ChkDate 
             CHECKS.ChkNo    = CFLOWDET.ChkNo 
             CHECKS.ClearSession = CFLOWDET.ClearSession 
             CHECKS.Cur_Code = CFLOWDET.Cur_Code 
             CHECKS.Drawee   = CFLOWDET.Drawee 
             CHECKS.Drawer   = CFLOWDET.Drawer 
             CHECKS.LC_Amt   = CFLOWDET.LC_Amt 
             CHECKS.OC_Amt   = CFLOWDET.OC_Amt 
             CHECKS.SignedBy = CFLOWDET.SignedBy 
             CHECKS.ValueDate= CFLOWDET.ValueDate.
      GET NEXT JOURNAL-BRW.
   END.   

   IF LI_TOTNBRCHK > 0 THEN DO:
      RUN acc\ChkInAcc.w (LC_DestName). 
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "An Error Occured while Receiving Bank Advice!" SKIP(1) 
                 "        Operation was Aborted." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END. 
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_INACC_ALL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_INACC_ALL MAIN-WIN
ON CHOOSE OF B_INACC_ALL IN FRAME MAIN-FRAME /* All Listed Checks Placed in Bank a/c */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   LL_Work = no.
   MESSAGE "You're Sending ALL Checks of Session#" LI_CESS_NO SKIP(1)
           "To:" LC_DestName SKIP(1)
           "       Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..." 
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN LI_TOTNBRCHK = 0.
   GET FIRST JOURNAL-BRW.
   DO WHILE AVAILABLE CFLOWDET:
      ASSIGN LI_TOTNBRCHK = LI_TOTNBRCHK + 1.
      GET NEXT JOURNAL-BRW.
   END.   
   GET FIRST JOURNAL-BRW.        
   RUN INACC_CHK.  
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error Occured while Sending All Checks of Session#" LI_CESS_NO SKIP(1)
              "to:" LC_DestName SKIP(1)  
              " Operation Aborted - All Checks are Still on Hand." 
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
   RUN OpenQuery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_MODI_CHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_MODI_CHK MAIN-WIN
ON CHOOSE OF B_MODI_CHK IN FRAME MAIN-FRAME /* Modify Check Information */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
     ASSIGN FRAME MAIN-FRAME:VISIBLE = NO
            FRAME MODIFY-CHECK:VISIBLE = YES
            LI_DRAWEE     = CFLOWDET.DRAWEE
            LC_CHKNO      = CFLOWDET.ChkNo
            LD_CHKDATE    = CFLOWDET.Chkdate
            Ld_sav_date   = ld_chkdate
            LI_sav_accno1 = LC_CHKNO
            LI_sav_pin1   = LI_DRAWEE
            LI_CLR_BNK    = CFLOWDET.Bankno 
            LI_SAVCLR_BNK = CFLOWDET.Bankno 
            LC_curdes     = CURRENCY.Cur_Short.

     RUN lib\GetPName.p (LI_DRAWEE, no, OUTPUT LC_BKName).

     FIND BANKS WHERE BANKS.BankNo = LI_CLR_BNK NO-LOCK NO-ERROR.
     IF AVAILABLE BANKS THEN 
        RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_CLR_BK).

     DISPLAY CFLOWDET.CFYear CFLOWDET.CFDocNo CFLOWDET.CFSeq CFLOWDET.CheckAmt CFLOWDET.Drawer
             LC_curdes LC_EDITOR LI_DRAWEE LC_CHKNO LD_CHKDATE LC_BKNAME 
             LI_CLR_BNK LC_CLR_BK WITH FRAME MODIFY-CHECK.
     ENABLE LI_DRAWEE LC_CHKNO LD_CHKDATE LI_CLR_BNK WITH FRAME MODIFY-CHECK.
     APPLY "ENTRY" TO LI_drawee.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MODIFY-CHECK
&Scoped-define SELF-NAME B_OK_MODCHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MODCHK MAIN-WIN
ON CHOOSE OF B_OK_MODCHK IN FRAME MODIFY-CHECK /* OK */
DO:
  IF LI_SAV_PIN1 = LI_DRAWEE  AND LI_SAV_ACCNO1 = LC_CHKNO AND 
     LD_SAV_DATE = LD_CHKDATE AND LI_SAVCLR_BNK = LI_CLR_BNK THEN DO:
     MESSAGE "Check Information were not modified!" 
         VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY. 
  END.
  RUN MODI_CHKS.    
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY. 
  ASSIGN FRAME MAIN-FRAME:VISIBLE   = YES
         FRAME MODIFY-CHECK:VISIBLE = NO.
  JOURNAL-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   APPLY "ENTRY" TO SELF.
   RUN print_report (OUTPUT LC_WORK) .
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.   
   RUN util\ViewFile.w (LC_WORK).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO SELF. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_RTN_CHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_RTN_CHK MAIN-WIN
ON CHOOSE OF B_RTN_CHK IN FRAME MAIN-FRAME /* Check Returned Unpaid */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   RUN CheckStation.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   LL_Work = no.
   MESSAGE "Sure that Check no." CFLOWDET.ChkNo SKIP
           "Amount:" CURRENCY.Cur_Short +  " "  + Trim(String(CFLOWDET.CheckAmt, ">>>,>>>,>>>,>>9.99<")) SKIP
           "Drawer:" CFLOWDET.Drawer SKIP(1)
           "was RETURNED UNCOLLECTED from the Bank?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Check Returned Unpaid..." 
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN CANCL_CHK.
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error Occured while Returning Check!" SKIP(1) 
              "Operation was Aborted - Check Still Uncleared" 
        VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
   RUN OpenQuery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_RTN_DOC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_RTN_DOC MAIN-WIN
ON CHOOSE OF B_RTN_DOC IN FRAME MAIN-FRAME /* Show Returned A/c Doc */
DO:
   FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = ENTRY(1,CFLOWDET.SignedBy,"/")
                   AND GLDOCHDR.Station_No  = INTEGER(ENTRY(2,CFLOWDET.SignedBy,"/"))
                   AND GLDOCHDR.Doc_No      = INTEGER(ENTRY(3,CFLOWDET.SignedBy,"/"))
                    NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR THEN DO:
      ASSIGN MAIN-WIN:VISIBLE = no.
      RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), no).
      ASSIGN MAIN-WIN:VISIBLE = yes
             CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
      APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
   END.
   ELSE DO:
      MESSAGE "Sorry, Check was Returned prior to this Feature." SKIP(1)
              "   A/c Document cannot be viewed from here." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_RVOK_CHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_RVOK_CHK MAIN-WIN
ON CHOOSE OF B_RVOK_CHK IN FRAME MAIN-FRAME /* Check Back on Hand */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   
   RUN CheckStation.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   LL_Work = no.
   MESSAGE "Sure that Check no:" CFLOWDET.ChkNo SKIP
           "Amount:" CURRENCY.Cur_Short +  " "  + Trim(String(CFLOWDET.CheckAmt, ">>>,>>>,>>>,>>9.99<")) SKIP
           "Drawer:" CFLOWDET.Drawer SKIP(1)
           "was NOT ACCEPTED by the Bank, and is BACK on HAND?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..." 
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN LI_TOTNBRCHK = 1.
   RUN RVKE_CHK. 
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error Occured while Returning Check Back on Hand!" SKIP(1) 
              "  Operation Aborted - Check Still For Collection." 
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. 
   RUN OpenQuery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SettlementDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SettlementDetails MAIN-WIN
ON CHOOSE OF B_SettlementDetails IN FRAME MAIN-FRAME /* Show Settlement Details */
DO:
   ASSIGN LI_Fiscal = CFLOWTRN.CFYear
          LI_DocNo  = CFLOWTRN.CFDocNo
          MAIN-WIN:VISIBLE = no.
   RUN acc\SettlOpr.w (LI_Fiscal, LI_DocNo).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          MAIN-WIN:VISIBLE = yes.
   APPLY "ENTRY" TO JOURNAL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.CheckPayment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.CheckPayment MAIN-WIN
ON VALUE-CHANGED OF STATIONS.CheckPayment IN FRAME MAIN-FRAME /* Issue Checks */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME JOURNAL-BRW
&Scoped-define SELF-NAME JOURNAL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL JOURNAL-BRW MAIN-WIN
ON VALUE-CHANGED OF JOURNAL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CFLOWDET THEN DO: 
      ASSIGN LC_Work = String(CFLOWDET.CFDocNo,"99999999999")
             LC_Remarks = ""
             LI_Work = CFLOWDET.ChkDate - TODAY.
      CASE CFLOWDET.CFStatus:
           WHEN "1" THEN DO:   /* On Hand */
                IF LI_Work > 0 THEN DO:
                   ASSIGN LC_Remarks = "Post Dated - Keep Check!!!".
                END.
                ELSE DO:
                   IF LI_Work < - (LI_BackDays - 10) THEN
                      LC_Remarks = "Stale Date in less than 10 days!!!".
                END.
            END.
           WHEN "2" THEN DO:   /* Sent to Bank */
                LC_Remarks = "Waiting for Clearance!".
            END.
           WHEN "3" THEN DO:   /* In Bank A/c */
                LC_Remarks = "Waiting for Bank Advice!".
            END.
      END CASE.

      IF LC_Remarks <> "" THEN
         DISPLAY LC_Remarks WITH FRAME MAIN-FRAME.
      ELSE
         HIDE    LC_Remarks IN FRAME MAIN-FRAME.
      FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(CFLOWDET.CFYear,"9999")
                      AND GLDOCHDR.Station_No  = INTEGER(SUBSTR(LC_Work,1,4))
                      AND GLDOCHDR.Doc_No      = INTEGER(SUBSTR(LC_Work,5))
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GLDOCHDR THEN DO:
         MESSAGE "Could not Find Document: " + STRING(CFLOWDET.CFYear,"9999") +
                     "/" + SUBSTR(LC_Work,1,4) + "-" + SUBSTR(LC_Work,5) SKIP(1)
                 "Please, Inform System Administrator !"
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LC_Editor:SCREEN-VALUE = ""
                LC_Editor = ?.
      END.
      ELSE
         ASSIGN LC_Editor:SCREEN-VALUE = GLDOCHDR.Doc_Desc
                LC_Editor = GLDOCHDR.Doc_Desc.
   END.
   ELSE DO:
      ASSIGN LC_Remarks:VISIBLE = no
             LC_Editor:SCREEN-VALUE = ""
             LC_Editor = ?.
   END.

   RUN UpdateButtons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MODIFY-CHECK
&Scoped-define SELF-NAME LC_chkno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_chkno MAIN-WIN
ON LEAVE OF LC_chkno IN FRAME MODIFY-CHECK /* Check No */
DO:
    ASSIGN LC_CHKNO.
    IF LC_ChkNo = "" THEN DO:
       MESSAGE "Check No is Mandatory!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_chkdate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_chkdate MAIN-WIN
ON LEAVE OF LD_chkdate IN FRAME MODIFY-CHECK /* Check Date */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Please Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} <> ? THEN DO:
      IF {&SELF-NAME} < TODAY THEN DO:
         ASSIGN LI_WORK = TODAY - {&SELF-NAME}.
         IF LI_WORK > LI_BackDays THEN DO:
            MESSAGE "Back Dated Check Prior to Acceptable Limit!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
      END.
      ELSE DO:
         ASSIGN LI_WORK = {&SELF-NAME} - TODAY.
         IF LI_WORK > LI_PostDays THEN DO:
            MESSAGE "Post-Dated Check Beyond Acceptable Limit!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LI_CESS_NO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_CESS_NO MAIN-WIN
ON LEAVE OF LI_CESS_NO IN FRAME MAIN-FRAME /* Session */
DO:
   RUN OnLeaveSession.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MODIFY-CHECK
&Scoped-define SELF-NAME LI_CLR_BNK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_CLR_BNK MAIN-WIN
ON HELP OF LI_CLR_BNK IN FRAME MODIFY-CHECK /* Clearing Bank */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LH_PARENT:SENSITIVE = no.
  ASSIGN LC_WORK = CFLOWDET.Cur_Code.
  RUN help\ClrBanks.w (LC_WORK, no, INPUT-OUTPUT LC_RETURN).
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" AND
      LC_RETURN <> ? THEN DO WITH FRAME MODIFY-CHECK:
      ASSIGN LC_WORK   = ENTRY(1,LC_RETURN)
             LI_CLR_BNK = INTEGER(ENTRY(1,LC_WORK, "-")).
      DISPLAY LI_CLR_BNK.
      APPLY "ENTRY" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_CLR_BNK MAIN-WIN
ON LEAVE OF LI_CLR_BNK IN FRAME MODIFY-CHECK /* Clearing Bank */
DO:
   ASSIGN LI_CLR_BNK
          LC_CLR_BK = "".
   DO WITH FRAME MODIFY-CHECK:
      ASSIGN LC_WORK = CFLOWDET.Cur_Code.
      FIND FIRST BANKCLR WHERE BANKCLR.Cur_Code = LC_WORK and 
                         BANKCLR.BankNo = LI_CLR_BNK NO-LOCK NO-ERROR.
      IF not AVAILABLE BANKCLR OR ims.BANKCLR.Stopped THEN DO:
         MESSAGE "Invalid Clearing Bank number "  VIEW-AS ALERT-BOX ERROR.
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      FIND BANKS WHERE BANKS.BankNo = LI_CLR_BNK NO-LOCK NO-ERROR.
      IF AVAILABLE BANKS THEN 
         RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_CLR_BK).
      IF NOT AVAILABLE BANKS OR RETURN-VALUE = "ERROR" THEN DO:
         MESSAGE "Invalid Bank Pin number "  VIEW-AS ALERT-BOX ERROR.
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
   END.
   DISPLAY LC_CLR_BK WITH FRAME MODIFY-CHECK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LI_DESTBK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DESTBK MAIN-WIN
ON HELP OF LI_DESTBK IN FRAME MAIN-FRAME /* Bank no */
DO:
  IF SEL-CurList:LOOKUP(SEL-CurList) = 1 THEN DO:
     MESSAGE "A valid Currency must be selected first "  VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = SELF:SCREEN-VALUE
         LH_PARENT:SENSITIVE = no.
 
  ASSIGN LI_Work = SEL-CurList:LOOKUP(SEL-CurList).
  ASSIGN LC_WORK = ENTRY(LI_Work - 1, STATIONS.CashCurList).

  RUN help\ClrBanks.w (LC_WORK, no, INPUT-OUTPUT LC_RETURN).
  
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" AND
      LC_RETURN <> ? THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_WORK   = ENTRY(1,LC_RETURN)
             LI_DESTBK = INTEGER(ENTRY(1,LC_WORK, "-")).
      DISPLAY LI_DESTBK.
      APPLY "ENTRY" TO SELF.
   END.

/*  &SCOPED-DEFINE DESC-FIELD   LC_DestName
  &SCOPED-DEFINE DISPLAY-MSG       NO
  ASSIGN {&SELF-NAME}.
  {incl\FldHelp.i "help\bnknam.w (FALSE, INPUT-OUTPUT LC_RETURN)"}
  APPLY "ENTRY" TO SELF.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DESTBK MAIN-WIN
ON LEAVE OF LI_DESTBK IN FRAME MAIN-FRAME /* Bank no */
DO:
   RUN OnLeaveBankNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MODIFY-CHECK
&Scoped-define SELF-NAME LI_drawee
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_drawee MAIN-WIN
ON HELP OF LI_drawee IN FRAME MODIFY-CHECK /* Drawee Bk */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_bkName
   &SCOPED-DEFINE DISPLAY-MSG       no
   {incl\FldHelp.i "help\Banks.w (no, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG  

/*   &SCOPED-DEFINE DESC-FIELD        LC_bkName
   &SCOPED-DEFINE DISPLAY-MSG       no
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = SELF:SCREEN-VALUE
          LH_PARENT:SENSITIVE = no.
   RUN help\Persons.w(no, "B", INPUT-OUTPUT LC_RETURN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" THEN DO:
      ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             {&SELF-NAME}.
      RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), 
                          {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
      ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   END.
   APPLY "ENTRY" TO SELF.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_drawee MAIN-WIN
ON LEAVE OF LI_drawee IN FRAME MODIFY-CHECK /* Drawee Bk */
DO:
 DO WITH FRAME MODIFY-CHECK:
   ASSIGN LI_DRAWEE.
   RUN lib\GetPName.p (LI_DRAWEE, no, OUTPUT LC_BKName).
   ASSIGN LC_BnkName1 = LC_BKName.
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ELSE DO:
        FIND PERSONS WHERE PERSONS.PIN = LI_DRAWEE NO-LOCK NO-ERROR.
        IF PERSONS.GENDER <> "B" THEN DO:
           MESSAGE "Invalid Bank Pin Number ! " VIEW-AS ALERT-BOX ERROR.
           RETURN NO-APPLY.      
        END.
   END.
 END.
 IF LI_SAV_PIN1 <> LI_DRAWEE THEN DO:
    DISPLAY LC_BKName WITH FRAME MODIFY-CHECK. 
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* Drawee */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_FullName
   &SCOPED-DEFINE DISPLAY-MSG       no
   {incl\FldHelp.i "help\Banks.w (no, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG  
/*
   &SCOPED-DEFINE DESC-FIELD        LC_FullName
   &SCOPED-DEFINE DISPLAY-MSG       no
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = SELF:SCREEN-VALUE
          LH_PARENT:SENSITIVE = no.
   RUN help\Persons.w(no, "B", INPUT-OUTPUT LC_RETURN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" THEN DO:
      ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             {&SELF-NAME}.
      RUN lib\GetPName.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), 
                          {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
      ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
   END.
   APPLY "ENTRY" TO SELF.
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* Drawee */
DO:
   RUN OnLeaveDrawee.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Show MAIN-WIN
ON VALUE-CHANGED OF LI_Show IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_WORK = LI_Show.
   ASSIGN {&SELF-NAME}.
   IF LI_SHOW = 0 OR LI_SHOW = 5 THEN 
      ASSIGN LI_CESS_NO = 0
             LI_sav_CESSNO = LI_CESS_NO
             LI_CESS_NO:SCREEN-VALUE = STRING(LI_CESS_NO)
             LI_CESS_NO:VISIBLE      = NO.
   IF LI_WORK <> LI_SHOW THEN DO:
      ASSIGN JOURNAL-BRW:TOOLTIP = "Checks " + 
             ENTRY(LI_Show + 1,
       "on Hand,Sent for Collection,Placed in Bank a/c,Cleared (Collected),Returned Unpaid,Cancelled").
      RUN OpenQuery.
   END.
   APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
   APPLY "ENTRY" TO JOURNAL-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AllBanks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AllBanks MAIN-WIN
ON CHOOSE OF MENU-ITEM m_AllBanks /*   All Banks */
DO:
   ASSIGN LI_DESTBK = 0.
   DISPLAY LI_DestBK WITH FRAME MAIN-FRAME.
   RUN OnLeaveBankNo.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AllDraweeBanks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AllDraweeBanks MAIN-WIN
ON CHOOSE OF MENU-ITEM m_AllDraweeBanks /*   All Drawee Banks */
DO:
   ASSIGN LI_PIN = 0.
   DISPLAY LI_PIN WITH FRAME MAIN-FRAME.
   RUN OnLeaveDrawee.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AllSessions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AllSessions MAIN-WIN
ON CHOOSE OF MENU-ITEM m_AllSessions /*   All Sessions */
DO:
   IF LI_CESS_NO:VISIBLE IN FRAME MAIN-FRAME THEN DO:
      ASSIGN LI_CESS_NO= 0.
      DISPLAY LI_CESS_NO WITH FRAME MAIN-FRAME.
     RUN OnLeaveSession.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SetBankNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SetBankNo MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SetBankNo /* Set Bank No */
DO:
   ASSIGN LI_DESTBK = CFLOWDET.BankNo.
   DISPLAY LI_DestBK WITH FRAME MAIN-FRAME.
   RUN OnLeaveBankNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SetDraweeBank
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SetDraweeBank MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SetDraweeBank /* Set Drawee Bank */
DO:
   ASSIGN LI_PIN = CFLOWDET.Drawee.
   DISPLAY LI_PIN WITH FRAME MAIN-FRAME.
   RUN OnLeaveDrawee.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SetSessionNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SetSessionNo MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SetSessionNo /* Set Session no */
DO:
   IF LI_CESS_NO:VISIBLE IN FRAME MAIN-FRAME THEN DO:
      ASSIGN LI_CESS_NO= CFLOWDET.ClearSession.
      DISPLAY LI_CESS_NO WITH FRAME MAIN-FRAME.
      RUN OnLeaveSession.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewAllRecords
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewAllRecords MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ViewAllRecords /* View All Records */
DO:
   ASSIGN LI_DESTBK = 0
          LI_PIN = 0
          LI_CESS_NO = 0.
   DISPLAY LI_DestBK LI_PIN
           LI_Cess_NO WHEN LI_Cess_NO:VISIBLE
      WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME STATIONS.PayCash
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL STATIONS.PayCash MAIN-WIN
ON VALUE-CHANGED OF STATIONS.PayCash IN FRAME MAIN-FRAME /* Pays Cash */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-CurList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-CurList MAIN-WIN
ON VALUE-CHANGED OF SEL-CurList IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_SAV = SEL-CurList:LOOKUP(SEL-CurList).
   ASSIGN {&SELF-NAME}
          LI_Work = SEL-CurList:LOOKUP(SEL-CurList).
   IF LI_Work = 1 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FromCur = "01"
             LC_ToCur   = "99".
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FromCur = ENTRY(LI_Work - 1, STATIONS.CashCurList)
             LC_ToCur   = LC_FromCur.
   END.
/*   IF LI_ACCNO <> 0 AND LC_ToCur <> ACCOUNTS.Cur_Code THEN DO:
      ASSIGN LI_Accno = 0.
      ASSIGN LI_Accno:SCREEN-VALUE = STRING(LI_Accno,"99").
      APPLY "LEAVE" TO LI_Accno.
   END.      */
   IF LI_SAV <> SEL-CurList:LOOKUP(SEL-CurList) THEN DO: 
      ASSIGN LI_DESTBK = 0
             LI_DESTBK:SCREEN-VALUE = STRING(LI_DESTBK)
             LC_DestName = ""
             LC_DestName:SCREEN-VALUE = ""
             LI_CESS_NO = 0 
             LI_CESS_NO:SCREEN-VALUE = STRING(LI_CESS_NO).
      RUN OpenQuery.
   END.
   APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
   APPLY "ENTRY" TO JOURNAL-BRW.

 /*  RETURN NO-APPLY.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

ASSIGN MAIN-WIN:STATUS-AREA-FONT = 4.
                            
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */

ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       LC_WORK = (IF GC_STACK = "" THEN string(0)
                  ELSE (substr(ENTRY(2,ENTRY(NUM-ENTRIES(GC_STACK), GC_STACK),":"),4))
                 )
       THIS-PROCEDURE:PRIVATE-DATA   = "{&MODULE}" + 
                                       ":TP-" + string(THIS-PROCEDURE) +
                                       ":CW-" + string(CURRENT-WINDOW) +
                                       ":PP-" + LC_WORK
       LL_VIEWED                     = FALSE.
   
/* The CLOSE event can be used from inside or outside the procedure to
   terminate it.                                                        */

ON CLOSE OF THIS-PROCEDURE
DO:
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
   Assign LI_WORK = LOOKUP(THIS-PROCEDURE:PRIVATE-DATA, GC_STACK).
   IF LI_WORK > 0 THEN 
      ASSIGN ENTRY(LI_WORK, GC_STACK) = "*"
             GC_STACK = REPLACE(GC_STACK, ",*,", ",")
             GC_STACK = REPLACE(GC_STACK, ",*", "")
             GC_STACK = REPLACE(GC_STACK, "*,", "")
             GC_STACK = REPLACE(GC_STACK, "*", "").
  &ENDIF

   IF LL_VIEWED THEN DO:
      RUN disable_UI.
   END.
   ELSE IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                                     ELSE RETURN.
END.

/* These events will close the window and terminate the procedure.
   NOTE: a) Yhis will override any user-defined triggers previously
            defined on the window.
         b) The IF FRAME... statement was added to prevent WINDOW-CLOSE 
            if any CHILD FRAME is ACTIVE                                */

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN
     APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN DO:
     APPLY "CLOSE":U TO THIS-PROCEDURE.
     RETURN NO-APPLY.
  END.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.
   NOTE: handle ERROR and END-KEY so cleanup code will always fire.     */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN BtnSecur IN DQ-LIB1 (FRAME MAIN-FRAME:HANDLE, "{&MODULE}").
   RUN UpdateButtons.
   Assign GC_STACK   = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                       THIS-PROCEDURE:PRIVATE-DATA
          LD_Today   = TODAY
          LD_Date    = TODAY
          LL_Sound   = yes
          LC_Station = GC_Station.
   RUN lib\GetUser.p (GI_UserNo, no, OUTPUT LC_Cashier).
   
   RUN lib\GetParam.p ("_SYSTEM.INI", {&BACK-DATED-LIMIT}, OUTPUT LC_WORK).
   ASSIGN LI_BackDays = INTEGER(LC_WORK).
   RUN lib\GetParam.p ("_SYSTEM.INI", {&POST-DATED-LIMIT}, OUTPUT LC_WORK).
   ASSIGN LI_PostDays = INTEGER(LC_WORK).

   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   ASSIGN LC_CCurCode = SYSENV.Budget_Cur.
   RUN lib\GetCYDes.p (LC_CCurCode, no, OUTPUT LC_Work).
   ASSIGN LI_CCDec = INTEGER(ENTRY(3,LC_WORK)).

   FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
   IF NOT AVAILABLE STATIONS THEN RETURN "ERROR".
   IF NOT STATIONS.AcceptCash OR
   (STATIONS.AcceptCash AND
    /* modified by christiane */ 
    NOT CAN-DO(STATIONS.CashUsers,GC_UserID)) THEN DO:
       MESSAGE "This is Not a Checks Collection Station" SKIP
               "Operation Not Allowed"
          VIEW-AS ALERT-BOX ERROR.
        /* modified by christiane 
       IF NOT GL_Develop THEN DO:
          APPLY "CLOSE" TO THIS-PROCEDURE.
       END.*/
       IF NOT GL_Develop THEN DO:
           APPLY "CLOSE":U TO THIS-PROCEDURE.
           RETURN NO-APPLY.
       END.
   END.

   ASSIGN LC_CurList = "(All)"
          LC_Option  = "".
   DO LI_Work = 1 TO NUM-ENTRIES(STATIONS.CashCurList):
      RUN lib\GetCYDes.p (ENTRY(LI_Work, STATIONS.CashCurList), no,
                          OUTPUT LC_Work).
      ASSIGN LC_CurList = LC_CurList + "," + ENTRY(2,LC_Work).
   END.
   ASSIGN SEL-CurList:LIST-ITEMS = LC_CurList
          SEL-CurList = ENTRY(1, LC_CurList)
          LI_FromDoc = INTEGER(GC_Station) * 10000000
          LI_ToDoc   = LI_FromDoc + 9999999
          LC_FromCur = "00"
          LC_ToCur   = "99"
          LL_Work = JOURNAL-BRW:MOVE-BEFORE-TAB(B_GLDoc:Handle)
          LL_Work = LI_PIN:MOVE-BEFORE-TAB(JOURNAL-BRW:Handle)
          LL_Work = LI_CESS_NO:MOVE-BEFORE-TAB(LI_PIN:Handle)
          LL_Work = LI_DESTBK:MOVE-BEFORE-TAB(LI_CESS_NO:Handle).
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   ASSIGN LC_LocalCY = ENTRY(2,LC_Work).
   
   RUN enable_UI.
   LL_VIEWED = TRUE.
   RUN OpenQuery.
   APPLY "ENTRY" TO LI_DESTBK.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CANCL_CHK MAIN-WIN 
PROCEDURE CANCL_CHK :
/* -----------------------------------------------------------
  Purpose: CHECK RETURNED UNPAID
-------------------------------------------------------------*/
DEF VAR LC_RevDocNo     AS CHAR NO-UNDO.
CANCL-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO CANCL-LOOP, RETURN "ERROR"
   ON ENDKEY UNDO CANCL-LOOP, RETURN "ERROR"
   ON STOP   UNDO CANCL-LOOP, RETURN "ERROR"
   ON QUIT   UNDO CANCL-LOOP, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   ASSIGN LR_WORK = RECID(CFLOWDET).
   FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN DO:
      IF LOCKED CFLOWDET THEN DO:
         MESSAGE "Check record is Locked by another User." SKIP
                 "        Please Try Sometimes Later" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Check record was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
      END.
      UNDO CANCL-LOOP, RETURN "ERROR".
   END.

   IF CFLOWDET.CFStatus = "1" THEN ASSIGN CFLOWDET.CFStatus = "C".
   IF CFLOWDET.CFStatus = "2" THEN ASSIGN CFLOWDET.CFStatus = "5".

   RUN CANC_ACCDOC (OUTPUT LC_RevDocNo).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not Create Accounting Movement!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO CANCL-LOOP, RETURN "ERROR".   
   END.
   ASSIGN CFLOWDET.SignedBy = LC_RevDocNo.
   
   FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear     = CFLOWDET.CFYear
                       AND CFLOWSTL.CFDocNo    = CFLOWDET.CFDocNo 
                       AND CFLOWSTL.ReferCode <> "#ACC" 
                       AND CFLOWSTL.ReferCode <> "STP#" NO-LOCK:
       IF CFLOWSTL.FCPaid = 0 THEN NEXT. /* Viviane Request #: 3533 15-June-2006 */ 
       FIND UNPAID WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode
                     AND UNPAID.SerialNo  = CFLOWSTL.SerialNo
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE UNPAID THEN DO:
          IF LOCKED UNPAID THEN DO:
             MESSAGE "Unpaid record is Locked by another User" SKIP(1) 
                     "     Please Try Sometimes Later!" SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
          END.
          ELSE DO:
             MESSAGE "Unpaid Record was Not Found!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.      
          END.
          UNDO CANCL-LOOP,RETURN "ERROR".
       END. 
       IF UNPAID.ReferCode = "POL#" OR
          UNPAID.ReferCode = "REF#" THEN DO:
          FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF AVAILABLE SUBFYL THEN DO:
            ASSIGN SUBFYL.Sub_Status  = "U".
          END.
       END.

       ASSIGN UNPAID.PaidFC      = UNPAID.PaidFC - CFLOWSTL.FCPaid
              UNPAID.PaidLC      = UNPAID.PaidLC - CFLOWSTL.LCPaid
              UNPAID.UnclearedFC = UNPAID.UnclearedFC - CFLOWSTL.FCPaid
              UNPAID.UnclearedLC = UNPAID.UnclearedLC - CFLOWSTL.LCPaid.
              /*UNPAID.PaidDate    = ?
              UNPAID.Prm_Status  = "U".*/

       /* Cancelled checks should return the UNPAID record to Cancelled (in case of down payment) */  
       /* Request # 4424 08/11/2006 */
       IF UNPAID.ReferCode = "PAR#" AND UNPAID.PaidFC = UNPAID.TotalFC THEN
           ASSIGN UNPAID.Prm_Status = "C"
                  UNPAID.PaidDate    = TODAY.
       ELSE
           UNPAID.Prm_Status  = "U".

       /* IF UNPAID.UnclearedFC = 0 THEN 
             ASSIGN UNPAID.Prm_Status = "U"
                    UNPAID.PaidDate    = ?.     Old Code 18/12/99 */
   END.
  IF LL_RollBack THEN DO:
     LL_WORK = no.
     MESSAGE " ROLL-BACK OPTION" SKIP(1)
             "Commit Transaction?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Roll-Back Option..."
      UPDATE LL_WORK.
     IF NOT LL_WORK THEN DO:
        RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO CANCL-LOOP, RETURN "ABORTED-BY-USER".
     END.
  END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CANC_ACCDOC MAIN-WIN 
PROCEDURE CANC_ACCDOC :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PC_RevDocNo AS CHAR NO-UNDO.

   DEF VAR DOC-RECID  AS RECID NO-UNDO.
   DEF VAR NEW-RECID  AS RECID NO-UNDO.
   DEF VAR LI_NewDoc  LIKE GLDOCHDR.Doc_No.
   DEF VAR LC_OrgDoc  AS CHAR  NO-UNDO.
   DEF BUFFER DOC-BUFFER FOR GLDOCHDR.
   DEF BUFFER DET-BUFFER FOR GLDOCDET.

   MAKE-CANCACC:
   DO TRANSACTION 
      ON ERROR   UNDO MAKE-CANCACC, RETURN "ERROR"
      ON QUIT    UNDO MAKE-CANCACC, RETURN "ERROR"
      ON STOP    UNDO MAKE-CANCACC, RETURN "ERROR"
      ON ENDKEY  UNDO MAKE-CANCACC, RETURN "ERROR":

      IF CFLOWDET.CFStatus = "5" THEN DO:
         FIND FIRST BANKCLR WHERE BANKCLR.BankNo = CFLOWDET.BankNo 
                            AND BANKCLR.Cur_Code = CFLOWDET.Cur_Code
                            NO-LOCK NO-ERROR.
         IF NOT AVAILABLE BANKCLR THEN DO:
            MESSAGE "Clearing Destination Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.      
            UNDO MAKE-CANCACC,RETURN "ERROR".         
         END.

         FIND BANKS WHERE BANKS.BankNo = BANKCLR.BankNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE BANKS THEN DO:
            MESSAGE "Clearing Bank was Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.      
            UNDO MAKE-CANCACC,RETURN "ERROR".         
         END.

         RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_WORK1).
         FIND ACCOUNTS WHERE ACCOUNTS.PIN = BANKS.PIN 
                     AND ACCOUNTS.PIN_Seq = BANKCLR.PIN_Seq NO-LOCK NO-ERROR.
      
         IF NOT AVAILABLE ACCOUNTS OR ACCOUNTS.Acc_Status THEN DO:
            MESSAGE "Bank A/c# Not Found or is Stopped!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.      
            UNDO MAKE-CANCACC,RETURN "ERROR".         
         END.  
      /*   RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-HAND}, CFLOWDET.Cur_Code,
                              OUTPUT LC_ChecksGLNo).
         IF RETURN-VALUE = "ERROR" THEN DO:
            MESSAGE "Missing G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
               VIEW-AS ALERT-BOX ERROR.      
            UNDO MAKE-CANCACC,RETURN "ERROR".         
         END. */ 
         /* Patricia 13/12/2005 Request # 2476 Stopped & Adjusted to take Checks on hand GLno. from Station */  
         ASSIGN LI_Work = INTEGER(SUBSTR(STATIONS.ChecksGL_No,1,5) + CFLOWDET.Cur_Code).
         RUN lib\CKGld.p (INPUT-OUTPUT LI_WORK).
         ASSIGN LC_ChecksGLNo = STRING(LI_Work, "99999999").
         IF NOT CAN-FIND(CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK) THEN DO:
               MESSAGE "Checks G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") "Not Found!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.      
               UNDO MAKE-CANCACC,RETURN "ERROR".         
         END.  
      END.

      ASSIGN LI_Work = INTEGER(SUBSTR(STATIONS.CashGL_No,1,5) + CFLOWDET.Cur_Code).
      RUN lib\CKGld.p (INPUT-OUTPUT LI_WORK).
      ASSIGN LC_CashGLNo = STRING(LI_Work, "99999999").
      IF NOT CAN-FIND(CHART WHERE CHART.GL_No = LC_CashGLNo NO-LOCK) THEN DO:
         MESSAGE "Cash G/L a/c:" String(LC_CashGLNo,"99-999-99.9") "Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
         UNDO MAKE-CANCACC,RETURN "ERROR".         
      END.
      ASSIGN DOC-RECID = RECID(GLDOCHDR).
            
      FIND LAST  DOC-BUFFER 
           WHERE DOC-BUFFER.Fiscal_Year = GC_Fiscal
             AND DOC-BUFFER.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.
      IF AVAILABLE DOC-BUFFER
         THEN LI_NewDoc = DOC-BUFFER.Doc_No + 1.
         ELSE LI_NewDoc = 1.
         
      FIND DOC-BUFFER WHERE RECID(DOC-BUFFER) = DOC-RECID 
                    EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE DOC-BUFFER THEN DO:
         UNDO MAKE-CANCACC, RETURN "ERROR".
      END.
      
      CREATE GLDOCHDR.

      ASSIGN LC_OrgDoc   = DOC-BUFFER.Fiscal_Year + "/" +
                           STRING(DOC-BUFFER.Station_No,"9999") + "/" +
                           STRING(DOC-BUFFER.Doc_No,"9999999")
             GLDOCHDR.Fiscal_Year  = GC_Fiscal
             GLDOCHDR.Station_No   = INTEGER(GC_Station)
             GLDOCHDR.Doc_No       = LI_NewDoc
             PC_RevDocNo = GLDOCHDR.Fiscal_Year + "/" +
                           STRING(GLDOCHDR.Station_No,"9999") + "/" +
                           STRING(GLDOCHDR.Doc_No,"9999999")
             GLDOCHDR.Doc_Date     = TODAY
             GLDOCHDR.Doc_Desc     = "Document: " + LC_OrgDoc + " Cancelled due to Returned check# " + CFLOWDET.ChkNo +
                                     " Drawer: " + CFLOWDET.Drawer
             GLDOCHDR.Doc_Source   = "K4" 
             GLDOCHDR.LC_Credit    = 0
             GLDOCHDR.LC_Debit     = 0
             GLDOCHDR.Link_Type    = ""
             GLDOCHDR.Link_Refer   = ""
             GLDOCHDR.Nbr_Details  = DOC-BUFFER.Nbr_Details
             GLDOCHDR.User_No      = GI_UserNo
             GLDOCHDR.Balanced     = no
             GLDOCHDR.Posted       = no
             GLDOCHDR.Reversed     = no
             NEW-RECID             = RECID(GLDOCHDR)
             LR_HdrRecID = RECID(GLDOCHDR).

      IF CFLOWDET.CFStatus = "C" THEN 
         ASSIGN GLDOCHDR.Doc_Source = "K5"
                GLDOCHDR.Doc_Desc   = "Document: " + LC_OrgDoc + " Cancelled due to Cancellation of check# " + CFLOWDET.ChkNo +
                                     " Drawer: " + CFLOWDET.Drawer.
      FOR EACH DET-BUFFER OF DOC-BUFFER NO-LOCK:
          CREATE GLDOCDET.

          ASSIGN GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                 GLDOCDET.Station_No  = GLDOCHDR.Station_No
                 GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                 GLDOCDET.Doc_Seq     = DET-BUFFER.Doc_Seq
                 GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                 GLDOCDET.Cur_Code    = DET-BUFFER.Cur_Code
                 GLDOCDET.Third_Party = DET-BUFFER.Third_Party
                 GLDOCDET.PIN         = DET-BUFFER.PIN
                 GLDOCDET.PIN_Seq     = DET-BUFFER.PIN_Seq
                 GLDOCDET.GL_No       = DET-BUFFER.GL_No
                 GLDOCDET.Doc_Libelle = "Rev/" + DET-BUFFER.Doc_Libelle
                 GLDOCDET.Org_Cur     = DET-BUFFER.Org_Cur
                 GLDOCDET.OC_Amount   =   DET-BUFFER.OC_Amount
                 GLDOCDET.FC_Amount   = - DET-BUFFER.FC_Amount
                 GLDOCDET.LC_Amount   = - DET-BUFFER.LC_Amount
                 GLDOCDET.CC_Amount   = - DET-BUFFER.CC_Amount
                 GLDOCDET.Anl_Status  = ""
                 GLDOCDET.Formula_ID  = DET-BUFFER.Formula_ID.

          IF CFLOWDET.CFStatus = "5" AND LC_ChecksGLNo = GLDOCDET.GL_No THEN 
             ASSIGN GLDOCDET.Third_Party = yes
                    GLDOCDET.PIN         = BANKS.PIN
                    GLDOCDET.PIN_Seq     = BANKCLR.PIN_Seq
                    GLDOCDET.GL_No       = ACCOUNTS.GL_No
                    GLDOCDET.Doc_Libelle = "Rev/" + DET-BUFFER.Doc_Libelle.

          IF SUBSTR(LC_CashGLNo,1,4) = SUBSTR(GLDOCDET.GL_No,1,4) THEN DO:
             RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-RTRN},
                                 GLDOCDET.Cur_Code, OUTPUT LC_WORK1).
             IF RETURN-VALUE = "ERROR" THEN DO:
                MESSAGE "Missing Check Returned G/L a/c:" String(LC_WORK1,"99-999-99.9") SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.      
                UNDO MAKE-CANCACC,RETURN "ERROR".         
             END.

             FIND CHART WHERE CHART.GL_No = LC_WORK1 NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CHART THEN DO:
                MESSAGE "G/L a/c:" String(LC_WORK1,"99-999-99.9") "Not Found!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.      
                UNDO MAKE-CANCACC,RETURN "ERROR".         
             END.
             ASSIGN GLDOCDET.GL_No       = LC_WORK1
                    GLDOCDET.Doc_Libelle = "Rev/" + DET-BUFFER.Doc_Libelle.
          END. 

          IF GLDOCDET.LC_Amount < 0 THEN 
             ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
          ELSE
             ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
      END.

      ASSIGN GLDOCHDR.LC_Credit = LD_TotCRLC
             GLDOCHDR.LC_Debit  = LD_TotDBLC
             GLDOCHDR.Balanced  = (LD_TotDBLC = LD_TotCRLC).

      IF NOT GLDOCHDR.Balanced THEN DO:
         /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                     LC Amounts              Date: Sep. 27th, 1999 */
         RUN acc\gl\DocAdjLC.p (NEW-RECID).  /* Try to Adjust */
         IF RETURN-VALUE = "" THEN DO:
            RUN UpdateDocHdr.
            IF NOT GLDOCHDR.Balanced THEN DO:
               MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                       "Please Inform Data Quest Immediately." SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               LC_Work = GC_Dir + "GLDocErr.txt".
               RUN acc\gl\R-AcDoc.p (NEW-RECID, OUTPUT LC_WORK).
               RUN util\ViewFilD.w (LC_WORK).
               UNDO MAKE-CANCACC,RETURN "ERROR".
            END.
         END.
         ELSE DO:
            LC_Work = RETURN-VALUE.
            MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                    "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                    "Please Inform Data Quest Immediately." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            LC_Work = GC_Dir + "GLDocErr.txt".
            RUN acc\gl\R-AcDoc.p (NEW-RECID, OUTPUT LC_WORK).
            RUN util\ViewFilD.w (LC_WORK).
            UNDO MAKE-CANCACC,RETURN "ERROR".
         END.
      END. 
      RUN acc\gl\DOC-POST.p (NEW-RECID).
      IF RETURN-VALUE = "ERROR" THEN DO:
         MESSAGE "An ERROR Occured while Posting Document!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
         UNDO MAKE-CANCACC, RETURN "ERROR".
      END.

      IF LL_RollBack THEN DO:
         LL_WORK = no.
         MESSAGE "ROLL-BACK OPTION" SKIP(1)
                 "Commit Transaction?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Roll-Back Option..."
          UPDATE LL_WORK.
         IF NOT LL_WORK THEN DO:
            RUN acc\gl\R-AcDoc.p (NEW-RECID, OUTPUT LC_WORK).
            RUN util\ViewFilD.w (LC_WORK).
            UNDO MAKE-CANCACC, RETURN "ABORTED-BY-USER".
         END.
      END.
   END.  /* TRANSACTION */
   RETURN "".   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckStation MAIN-WIN 
PROCEDURE CheckStation :
/* patricia 08/12/2005 Request# 2476 */
   IF INT(GC_Station) <> INT(SUBSTR(STRING(CFLOWDET.CFDocNo,"99999999999"),1,4))  THEN DO:
        MESSAGE 'Document Station ' + SUBSTR(STRING(CFLOWDET.CFDocNo,"99999999999"),1,4)  
             + ' is different than the current station ' + GC_Station + '.' SKIP(1)
                'Cannot proceed with the Operation.' 
            VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
   END.
   RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLEAR_CHK MAIN-WIN 
PROCEDURE CLEAR_CHK :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
CLEARA-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO,RETURN "ERROR"
   ON ENDKEY UNDO,RETURN "ERROR"
   ON STOP   UNDO,RETURN "ERROR"
   ON QUIT   UNDO,RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
  
   ASSIGN LI_WORK = 0.
   IF LI_TOTNBRCHK > 1 THEN GET FIRST JOURNAL-BRW.
   DO WHILE LI_WORK < LI_TOTNBRCHK AND AVAILABLE CFLOWDET:

     ASSIGN LR_WORK = RECID(CFLOWDET).
     FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF NOT AVAILABLE CFLOWDET THEN DO:
        IF LOCKED CFLOWDET THEN DO:
           MESSAGE "Check record is Locked by another User" SKIP
                   "       Please try sometimes later!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
        END.
        ELSE DO:
           MESSAGE "        Check record was Not Found!" SKIP
                   "Probably it was deleted by another user!" SKIP(1) 
              VIEW-AS ALERT-BOX ERROR.      
        END.
        UNDO CLEARA-LOOP,RETURN "ERROR".         
     END.
     ASSIGN CFLOWDET.CFStatus      = "4".

     /* UNPAID */
     RUN CLR_UNPAID.
     IF RETURN-VALUE <> "" THEN DO:
        UNDO CLEARA-LOOP,RETURN "ERROR".         
     END. 
      
     FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK   NO-LOCK NO-ERROR.
 
     ASSIGN LI_WORK = LI_WORK + 1.

     GET NEXT JOURNAL-BRW.
  END.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLR_UNPAID MAIN-WIN 
PROCEDURE CLR_UNPAID :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
CLRUNP-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO CLRUNP-LOOP,RETURN "ERROR"
   ON ENDKEY UNDO CLRUNP-LOOP,RETURN "ERROR"
   ON STOP   UNDO CLRUNP-LOOP,RETURN "ERROR"
   ON QUIT   UNDO CLRUNP-LOOP,RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
  
   FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear     = CFLOWDET.CFYear
                       AND CFLOWSTL.CFDocNo    = CFLOWDET.CFDocNo 
                       AND CFLOWSTL.ReferCode <> "#ACC" 
                       AND CFLOWSTL.ReferCode <> "STP#" NO-LOCK:

       FIND UNPAID WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode
                     AND UNPAID.SerialNo  = CFLOWSTL.SerialNo
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE UNPAID THEN DO:
          IF LOCKED UNPAID THEN DO:
             MESSAGE "Unpaid record is Currently Locked by another User" SKIP
                     "        Please try sometimes later!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
          END.
          ELSE DO:
             MESSAGE "    Unpaid record Not Found!" SKIP
                     "This is an Error - Call Data Quest now." SKIP(1)
                VIEW-AS ALERT-BOX ERROR.      
          END.
          UNDO CLRUNP-LOOP,RETURN "ERROR".
       END.                       

       ASSIGN UNPAID.UnclearedFC = UNPAID.UnclearedFC - CFLOWSTL.FCPaid
              UNPAID.UnclearedLC = UNPAID.UnclearedLC - CFLOWSTL.LCPaid.

       IF UNPAID.UnclearedFC = 0 THEN DO:
          IF (UNPAID.TotalFC - 
             (UNPAID.PaidFC + UNPAID.AddDiscountFC + UNPAID.Discount)) = 0 THEN DO:
             ASSIGN UNPAID.Prm_Status = "P"
                    UNPAID.PaidDate   = TODAY.
             IF UNPAID.ReferCode = "POL#" OR
                UNPAID.ReferCode = "REF#" THEN DO:
                IF CFLOWSTL.FCPaid = 0 THEN NEXT. /* Viviane Request #: 3533 15-June-2006
                This case appears only when a discount is done by this check */
                FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                  IF NOT AVAILABLE SUBFYL THEN DO:
                     MESSAGE "Subscription Record#" UNPAID.SerialNo "Not Found!" SKIP
                             "  OPERATION IS ABORTED. - Call Data Quest." SKIP(1)
                        VIEW-AS ALERT-BOX ERROR.
                     UNDO CLRUNP-LOOP, RETURN "ERROR".
                  END.
                  ASSIGN SUBFYL.Sub_Status  = "P"
                         SUBFYL.AddDiscount = UNPAID.AddDiscountFC.
                FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
                  IF NOT AVAILABLE POLCOM THEN DO:
                     MESSAGE "Policy Record#" SUBFYL.Pol_SerNo "Not Found!" SKIP
                             "  OPERATION IS ABORTED. - Call Data Quest." SKIP(1)
                        VIEW-AS ALERT-BOX ERROR.
                     UNDO CLRUNP-LOOP, RETURN "ERROR".
                  END.
                FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
                  IF NOT AVAILABLE PRODUCT THEN DO:
                     MESSAGE "Product:" POLCOM.Product "Not Found!" SKIP
                             "  OPERATION IS ABORTED. - Call Data Quest." SKIP(1)
                        VIEW-AS ALERT-BOX ERROR.
                     UNDO CLRUNP-LOOP, RETURN "ERROR".
                  END.
                {insur\SeekProdStr.i}
                /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                               AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR. */
                  IF NOT AVAILABLE PRODSTR THEN DO:
                     MESSAGE "Product Strategy:" POLCOM.Product "-" POLCOM.Str_No "Not Found!" SKIP
                             "  OPERATION IS ABORTED. - Call Data Quest." SKIP(1)
                        VIEW-AS ALERT-BOX ERROR.
                     UNDO CLRUNP-LOOP, RETURN "ERROR".
                  END.
                RUN insur\CrSubCom.p (BUFFER POLCOM, 
                                      BUFFER SUBFYL,
                                      BUFFER PRODUCT,
                                      BUFFER PRODSTR).
                FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
                IF RETURN-VALUE <> "" THEN DO:
                   MESSAGE "An Error occured while Creating Commissions!" SKIP
                           "         OPERATION IS ABORTED." SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                     UNDO CLRUNP-LOOP, RETURN "ERROR".
                END.
             END.
             ELSE DO:
                IF UNPAID.ReferCode = "COM#" THEN DO:
                   FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                   IF NOT AVAILABLE COMBRD THEN UNDO CLRUNP-LOOP, RETURN "ERROR".
                   ASSIGN COMBRD.BrdStatus = "P".
                   FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
                END.
             END.
          END.
          ELSE DO:
             IF UNPAID.ReferCode = "POL#" OR
                UNPAID.ReferCode = "REF#" THEN DO:
                 FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                 IF AVAILABLE SUBFYL THEN DO:
                    ASSIGN SUBFYL.Sub_Status  = "U".
                 END.
             END.
             ASSIGN UNPAID.Prm_Status = "U"
                    UNPAID.PaidDate   = ?.

          END.
             
       END.
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE COLCT_CHK MAIN-WIN 
PROCEDURE COLCT_CHK :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NbrSent     AS INT  NO-UNDO.
DEF VAR LC_ChecksList  AS CHAR NO-UNDO.
DEF VAR LC_DrwName     AS CHAR NO-UNDO.

COLCT-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO COLCT-LOOP, RETURN "ERROR"
   ON ENDKEY UNDO COLCT-LOOP, RETURN "ERROR"
   ON STOP   UNDO COLCT-LOOP, RETURN "ERROR"
   ON QUIT   UNDO COLCT-LOOP, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FIND FIRST BANKCLR WHERE BANKCLR.BankNo = CFLOWDET.BankNo 
                      AND BANKCLR.Cur_Code = CFLOWDET.Cur_Code
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE BANKCLR THEN DO:
      IF LOCKED BANKCLR THEN DO:
         MESSAGE "Clearing Destination Not Available for Now" SKIP(1) 
                 "        Please Try sometimes later!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      ELSE DO:
           MESSAGE "Clearing Destination Not Found!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO COLCT-LOOP,RETURN "ERROR".         
   END.
   IF BANKCLR.STOPPED THEN DO:
      MESSAGE "Clearing Destination is Stopped!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO COLCT-LOOP,RETURN "ERROR".         
   END.

   ASSIGN BANKCLR.ClearSession = BANKCLR.ClearSession + 1.
  
   FIND BANKS WHERE BANKS.BankNo = BANKCLR.BankNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKS THEN DO:
      MESSAGE "Invalid Central Bank No!" SKIP(1) 
         VIEW-AS ALERT-BOX ERROR.      
      UNDO COLCT-LOOP,RETURN "ERROR".         
   END.
   RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_WORK1).
   
  /*   Create Header Document */

   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
        AND GLDOCHDR.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.

   IF AVAILABLE GLDOCHDR THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
                         ELSE LI_Doc_No = 1.
   
   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = INTEGER(GC_Station)
          GLDOCHDR.Doc_No       = LI_Doc_No
          GLDOCHDR.Doc_Desc     = "Checks to Bank: " + trim(LC_WORK1) +
           " A/c# " + TRIM(string(BANKS.PIN)) + "-" + STRING(BANKCLR.PIN_Seq,"99") +
           " Sess# " + TRIM(STRING(BANKCLR.ClearSession,">>>>>>>9"))
          GLDOCHDR.Doc_Date     = TODAY
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Doc_Source   = "K1"
          GLDOCHDR.Link_Type    = ""
          GLDOCHDR.Link_Refer   = ""
          GLDOCHDR.Nbr_Details  = 0
          GLDOCHDR.LC_Credit    = 0
          GLDOCHDR.LC_Debit     = 0
          GLDOCHDR.Posted       = no
          GLDOCHDR.Balanced     = no
          GLDOCHDR.Reversed     = no
          LI_DocDetail          = 0
          LD_TotDBLC            = 0
          LD_TotCRLC            = 0
          LD_CCAmount           = 0
          LD_OCAmount           = 0
          LD_LCAmount           = 0
          LD_FCAmount           = 0
          LR_HdrRecID = RECID(GLDOCHDR).

/*   End of Header Document */
/*
   RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-HAND}, CFLOWDET.Cur_Code,
                       OUTPUT LC_ChecksGLNo).
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "Missing Check on Hand G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO COLCT-LOOP,RETURN "ERROR".
   END.
*/ /*Patricia 13/12/2005  Request# 2476 TO TAKE GLNO FROM STATION*/
    ASSIGN LI_Work = INTEGER(SUBSTR(STATIONS.ChecksGL_No,1,5) + CFLOWDET.Cur_Code).
    RUN lib\CKGld.p (INPUT-OUTPUT LI_WORK).
    ASSIGN LC_ChecksGLNo = STRING(LI_Work, "99999999").
    IF NOT CAN-FIND(CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK) THEN DO:
          MESSAGE "Checks G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") "Not Found!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.      
          UNDO COLCT-LOOP,RETURN "ERROR".         
    END. 
   FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      MESSAGE "Check on hand G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9") " Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO COLCT-LOOP,RETURN "ERROR".
   END.   

  /*   A/C Movement */

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_No       = LC_ChecksGLNo
          GLDOCDET.Cur_Code    = CFLOWDET.Cur_Code
          GLDOCDET.Doc_Date    = TODAY          
          GLDOCDET.Doc_Libelle = "Sent for Collection"
          GLDOCDET.Org_Cur     = CFLOWDET.Cur_Code
          GLDOCDET.OC_Amount   = 0
          GLDOCDET.FC_Amount   = 0
          GLDOCDET.LC_Amount   = 0
          GLDOCDET.CC_Amount   = 0
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".

  ASSIGN LI_WORK = 0
         LI_NbrSent = 0
         LC_ChecksList = ""
         LC_DrwName = "".

  IF LI_TOTNBRCHK > 1 THEN DO:
     GET FIRST JOURNAL-BRW.
     LC_DrwName = CFLOWDET.Drawer.
  END.
  ELSE
     LC_DrwName = CFLOWDET.Drawer.

  DO WHILE LI_WORK  < LI_TOTNBRCHK AND AVAILABLE CFLOWDET:
     IF CFLOWDET.ChkDate <= TODAY THEN DO:
        ASSIGN LR_WORK = RECID(CFLOWDET)
               LI_NbrSent = LI_NbrSent + 1
               LC_ChecksList = LC_ChecksList + "," + TRIM(CFLOWDET.ChkNo).
        FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE CFLOWDET THEN DO:
           IF LOCKED CFLOWDET THEN DO:
              MESSAGE "Check Record is Locked by Another User!" SKIP(1)
                      "     Please try sometimes later!" SKIP(1)
                 VIEW-AS ALERT-BOX INFORMATION.
           END.
           ELSE DO:
              MESSAGE "Check record was Not Found!" SKIP(1) 
                      "May be it was Deleted by another user!" 
                 VIEW-AS ALERT-BOX ERROR.      
           END.
           UNDO COLCT-LOOP,RETURN "ERROR".         
        END.
        ASSIGN CFLOWDET.ClearSession = BANKCLR.ClearSession
               CFLOWDET.ValueDate    = TODAY + BANKCLR.NbrDays
               CFLOWDET.CFStatus     = "3"
               LD_CCAmount           = LD_CCAmount + ROUND(CFLOWDET.CheckAmt * CFLOWDET.CC_Amt / CFLOWDET.OC_Amt, 2) /*CFLOWDET.CC_Amt*/
               LD_OCAmount           = LD_OCAmount + CFLOWDET.CheckAmt /*ABSOLUTE(CFLOWDET.OC_Amt)*/
               LD_FCAmount           = LD_FCAmount + CFLOWDET.CheckAmt
               LD_LCAmount           = LD_LCAmount + ROUND(CFLOWDET.CheckAmt * CFLOWDET.LC_Amt / CFLOWDET.OC_Amt, 2). /*CFLOWDET.LC_Amt*/
        FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK   NO-LOCK NO-ERROR.
     END.
     ASSIGN LI_WORK = LI_WORK + 1.
     GET NEXT JOURNAL-BRW.
  END.
  IF LI_NbrSent = 1 THEN 
     ASSIGN GLDOCDET.Doc_Libelle = "Check# " + SUBSTR(LC_ChecksList,2) + "-" + LC_DrwName.
  ELSE 
     ASSIGN GLDOCDET.Doc_Libelle = TRIM(STRING(LI_NbrSent,">>>>>9")) + " Checks " + GLDOCDET.Doc_Libelle
            GLDOCHDR.Doc_Desc    = GLDOCHDR.Doc_Desc + " Checks: " + SUBSTR(LC_ChecksList,2).

  
  ASSIGN GLDOCDET.OC_Amount   = LD_OCAmount
         GLDOCDET.FC_Amount   = LD_FCAmount
         GLDOCDET.LC_Amount   = LD_LCAmount
         GLDOCDET.CC_Amount   = LD_CCAmount.

  IF GLDOCDET.LC_Amount < 0 THEN 
              ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
      ELSE    ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

  GET FIRST JOURNAL-BRW.
   
  RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-SENT}, CFLOWDET.Cur_Code,
                       OUTPUT LC_ChecksGLNo).
  IF RETURN-VALUE = "ERROR" THEN DO:
     MESSAGE "Missing G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO COLCT-LOOP,RETURN "ERROR".
  END.
  FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CHART THEN DO:
      MESSAGE "G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9") " Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO COLCT-LOOP,RETURN "ERROR".
  END.   

/*  LEDGER A/C Movement */

   ASSIGN LC_WORK1 = GLDOCDET.Doc_Libelle.
   
   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_No       = LC_ChecksGLNo
          GLDOCDET.Cur_Code    = CFLOWDET.Cur_Code
          GLDOCDET.Doc_Date    = TODAY          
          GLDOCDET.Doc_Libelle = LC_WORK1
          GLDOCDET.Org_Cur     = CFLOWDET.Cur_Code
          GLDOCDET.OC_Amount   = LD_OCAmount
          GLDOCDET.FC_Amount   = - LD_FCAmount
          GLDOCDET.LC_Amount   = - LD_LCAmount
          GLDOCDET.CC_Amount   = - LD_CCAmount
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".

   IF GLDOCDET.LC_Amount < 0 THEN 
      ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
   ELSE 
      ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

  ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
         GLDOCHDR.LC_Credit    = LD_TotCRLC
         GLDOCHDR.LC_Debit     = LD_TotDBLC
         GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
         LR_WORK               = RECID(GLDOCHDR).
          
  IF NOT GLDOCHDR.Balanced THEN DO:
     /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                 LC Amounts              Date: Sep. 27th, 1999 */
     RUN acc\gl\DocAdjLC.p (LR_WORK).    /* Try to Adjust */
     IF RETURN-VALUE = "" THEN DO:
        RUN UpdateDocHdr.
        IF NOT GLDOCHDR.Balanced THEN DO:
           MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                   "Please Inform Data Quest Immediately." SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           LC_Work = GC_Dir + "GLDocErr.txt".
           RUN acc\gl\R-AcDoc.p (LR_WORK, OUTPUT LC_WORK).
           RUN util\ViewFilD.w (LC_WORK).
           UNDO COLCT-LOOP,RETURN "ERROR".
        END.
     END.
     ELSE DO:
        LC_Work = RETURN-VALUE.
        MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                "Please Inform Data Quest Immediately." SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        LC_Work = GC_Dir + "GLDocErr.txt".
        RUN acc\gl\R-AcDoc.p (LR_WORK, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO COLCT-LOOP,RETURN "ERROR".
     END.
  END. 

  RUN acc\gl\DOC-POST.p (LR_WORK).
  IF RETURN-VALUE <> "" THEN DO:
     MESSAGE "An ERROR Occured while Posting Document!" SKIP(1)
             "        Please, Call Data Quest Now!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO COLCT-LOOP,RETURN "ERROR".
  END.
      
  ASSIGN LR_WORK = RECID(BANKCLR).
  FIND FIRST BANKCLR WHERE RECID(BANKCLR) = LR_WORK  NO-LOCK NO-ERROR. 
  IF LI_NbrSent <> LI_TOTNBRCHK THEN DO:
     MESSAGE LI_NbrSent "Check(s) was/were Sent out of" LI_TotNbrChk SKIP(1)
             "Unsent Checks are Post Dated!"
        VIEW-AS ALERT-BOX WARNING.
  END.
  
  IF LL_RollBack THEN DO:
     LL_WORK = no.
     MESSAGE "ROLL-BACK OPTION" SKIP(1)
             "Commit Transaction?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Roll-Back Option..."
      UPDATE LL_WORK.
     IF NOT LL_WORK THEN DO:
        RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO COLCT-LOOP, RETURN "ABORTED-BY-USER".
     END.
  END.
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
  DISPLAY SEL-CurList LI_DESTBK LC_DestName LI_PIN LC_FullName LC_Editor 
          LC_Station LC_Cashier 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE STATIONS THEN 
    DISPLAY STATIONS.AcceptCash STATIONS.PayCash STATIONS.AccountSettle 
          STATIONS.CheckPayment STATIONS.CashName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Find B_Reports B_Help B_Done SEL-CurList LI_Show STATIONS.AcceptCash 
         STATIONS.PayCash STATIONS.AccountSettle STATIONS.CheckPayment 
         LI_DESTBK LI_CESS_NO LI_PIN JOURNAL-BRW LC_Editor RECT-5 RECT-6 RECT-7 
         RECT-8 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_curdes LC_Editor LI_drawee LC_chkno LD_chkdate LI_CLR_BNK LC_CLR_BK 
      WITH FRAME MODIFY-CHECK IN WINDOW MAIN-WIN.
  IF AVAILABLE CFLOWDET THEN 
    DISPLAY CFLOWDET.CFYear CFLOWDET.CFDocNo CFLOWDET.CFSeq CFLOWDET.CheckAmt 
          CFLOWDET.Drawer 
      WITH FRAME MODIFY-CHECK IN WINDOW MAIN-WIN.
  ENABLE LC_Editor LI_drawee LC_chkno LD_chkdate LI_CLR_BNK B_OK_MODCHK 
         B_Cancel_MODCHK B_Help_MODCHK 
      WITH FRAME MODIFY-CHECK IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MODIFY-CHECK}
  FRAME MODIFY-CHECK:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE INACC_CHK MAIN-WIN 
PROCEDURE INACC_CHK :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
INACC-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO INACC-LOOP,RETURN "ERROR"
   ON ENDKEY UNDO INACC-LOOP,RETURN "ERROR"
   ON STOP   UNDO INACC-LOOP,RETURN "ERROR"
   ON QUIT   UNDO INACC-LOOP,RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND FIRST BANKCLR WHERE BANKCLR.BankNo = CFLOWDET.BankNo 
                      AND BANKCLR.Cur_Code = CFLOWDET.Cur_Code
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
               
   IF NOT AVAILABLE BANKCLR THEN DO:
      IF LOCKED BANKCLR THEN DO:
         MESSAGE "Clearing Destination Locked by another User!" SKIP(1)
                 "         Please Try Sometimes Later!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Clearing Destination record Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
      END.
      UNDO INACC-LOOP,RETURN "ERROR".         
   END.
  
   IF BANKCLR.STOPPED THEN DO:
      MESSAGE "Clearing Destination is Stopped!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO INACC-LOOP,RETURN "ERROR".         
   END.
  
   FIND BANKS WHERE BANKS.BankNo = BANKCLR.BankNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKS THEN DO:
      MESSAGE "Clearing Bank Record Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO INACC-LOOP,RETURN "ERROR".         
   END.
   RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_WORK1).
  
   FIND ACCOUNTS WHERE ACCOUNTS.PIN = BANKS.PIN 
                 AND   ACCOUNTS.PIN_Seq = BANKCLR.PIN_Seq NO-LOCK NO-ERROR.
 
   IF NOT AVAILABLE ACCOUNTS OR ACCOUNTS.Acc_Status THEN DO:
      MESSAGE "Bank A/c Not Found or Stopped!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO INACC-LOOP,RETURN "ERROR".         
   END.  
  
  /*   Create Header Document */

   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
        AND GLDOCHDR.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.

   IF AVAILABLE GLDOCHDR THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
                         ELSE LI_Doc_No = 1.
   
   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = INTEGER(GC_Station)
          GLDOCHDR.Doc_No       = LI_Doc_No
          GLDOCHDR.Doc_Desc     = "Checks in A/c, Bank: " + trim(LC_WORK1) +
           " A/c# " + trim(string(BANKS.PIN,">>>>>>>9")) + "-" + STRING(BANKCLR.PIN_Seq,"99") +
           " Sess# " + trim(STRING(CFLOWDET.ClearSession,">>>>>>"))
          GLDOCHDR.Doc_Date     = TODAY
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Doc_Source   = "K2"
          GLDOCHDR.Link_Type    = ""
          GLDOCHDR.Link_Refer   = ""
          GLDOCHDR.Nbr_Details  = 0
          GLDOCHDR.LC_Credit    = 0
          GLDOCHDR.LC_Debit     = 0
          GLDOCHDR.Posted       = no
          GLDOCHDR.Balanced     = no
          GLDOCHDR.Reversed     = no
          LI_DocDetail          = 0
          LD_TotDBLC            = 0
          LD_TotCRLC            = 0
          LD_CCAmount           = 0
          LD_OCAmount           = 0
          LD_LCAmount           = 0
          LD_FCAmount           = 0
          LR_HdrRecID = RECID(GLDOCHDR).

  /*   End of Header Document */
  /*   A/C Movement */

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Third_Party = yes
          GLDOCDET.PIN         = BANKS.PIN
          GLDOCDET.PIN_Seq     = BANKCLR.PIN_Seq
          GLDOCDET.GL_No       = ACCOUNTS.GL_No
          GLDOCDET.Cur_Code    = ACCOUNTS.Cur_Code
          GLDOCDET.Doc_Date    = TODAY          
          GLDOCDET.Doc_Libelle = "in Account"
          GLDOCDET.Org_Cur     = CFLOWDET.Cur_Code
          GLDOCDET.OC_Amount   = 0
          GLDOCDET.FC_Amount   = 0
          GLDOCDET.LC_Amount   = 0
          GLDOCDET.CC_Amount   = 0
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".

   IF LI_TOTNBRCHK = 1 THEN 
      ASSIGN GLDOCDET.Doc_Libelle = "One check " + GLDOCDET.Doc_Libelle.
   ELSE 
      ASSIGN GLDOCDET.Doc_Libelle = STRING(LI_TOTNBRCHK) + " checks " + GLDOCDET.Doc_Libelle.

  /*   End of A/C Movement */

   ASSIGN LI_WORK = 0.
   IF LI_TOTNBRCHK > 1 THEN GET FIRST JOURNAL-BRW.

   DO WHILE LI_WORK < LI_TOTNBRCHK AND AVAILABLE CFLOWDET:
  
     ASSIGN LR_WORK = RECID(CFLOWDET).
     FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF NOT AVAILABLE CFLOWDET THEN DO:
        IF LOCKED CFLOWDET THEN DO:
           MESSAGE "Check record Locked by Another User!" SKIP(1)
                   "      Please Try Sometimes Later!" SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
        END.
        ELSE DO:
           MESSAGE "Check record Not Found!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.      
        END.
        UNDO INACC-LOOP,RETURN "ERROR".         
     END.

     ASSIGN CFLOWDET.ValueDate     = TODAY + BANKCLR.NbrDays
            CFLOWDET.CFStatus      = "2".

     ASSIGN LD_CCAmount          = LD_CCAmount + CFLOWDET.CC_Amt
            LD_OCAmount          = LD_OCAmount + ABSOLUTE(CFLOWDET.OC_Amt)
            LD_FCAmount          = LD_FCAmount + CFLOWDET.CheckAmt
            LD_LCAmount          = LD_LCAmount + CFLOWDET.LC_Amt.

     FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK   NO-LOCK NO-ERROR.
     ASSIGN LI_WORK = LI_WORK + 1.
     GET NEXT JOURNAL-BRW.

  END.
  
  ASSIGN GLDOCDET.OC_Amount   = LD_OCAmount
         GLDOCDET.FC_Amount   = - LD_FCAmount
         GLDOCDET.LC_Amount   = - LD_LCAmount
         GLDOCDET.CC_Amount   = - LD_CCAmount.

  IF GLDOCDET.LC_Amount < 0 THEN 
              ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
      ELSE    ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

  GET FIRST JOURNAL-BRW.
   
  RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-SENT}, CFLOWDET.Cur_Code,
                       OUTPUT LC_ChecksGLNo).

  IF RETURN-VALUE = "ERROR" THEN DO:
     MESSAGE "Missing G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     UNDO INACC-LOOP,RETURN "ERROR".
  END.

  FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CHART THEN DO:
     MESSAGE "G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") "Not Found!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO INACC-LOOP,RETURN "ERROR".
   END.   

/*  LEDGER A/C Movement */

   ASSIGN LC_WORK1 = GLDOCDET.Doc_Libelle.

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_No       = LC_ChecksGLNo
          GLDOCDET.Cur_Code    = CFLOWDET.Cur_Code
          GLDOCDET.Doc_Date    = TODAY          
          GLDOCDET.Doc_Libelle = LC_WORK1 
          GLDOCDET.Org_Cur     = CFLOWDET.Cur_Code
          GLDOCDET.OC_Amount   = LD_OCAmount
          GLDOCDET.FC_Amount   = LD_FCAmount
          GLDOCDET.LC_Amount   = LD_LCAmount
          GLDOCDET.CC_Amount   = LD_CCAmount
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".

   IF GLDOCDET.LC_Amount < 0 THEN 
      ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
   ELSE 
      ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

  ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
         GLDOCHDR.LC_Credit    = LD_TotCRLC
         GLDOCHDR.LC_Debit     = LD_TotDBLC
         GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
         LR_WORK               = RECID(GLDOCHDR).
          
  IF NOT GLDOCHDR.Balanced THEN DO:
     /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                 LC Amounts              Date: Sep. 27th, 1999 */
     RUN acc\gl\DocAdjLC.p (LR_Work).  /* Try to Adjust */
     IF RETURN-VALUE = "" THEN DO:
        RUN UpdateDocHdr.
        IF NOT GLDOCHDR.Balanced THEN DO:
           MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                   "Please Inform Data Quest Immediately." SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           LC_Work = GC_Dir + "GLDocErr.txt".
           RUN acc\gl\R-AcDoc.p (LR_Work, OUTPUT LC_WORK).
           RUN util\ViewFilD.w (LC_WORK).
           UNDO INACC-LOOP,RETURN "ERROR".
        END.
     END.
     ELSE DO:
        LC_Work = RETURN-VALUE.
        MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                "Please Inform Data Quest Immediately." SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        LC_Work = GC_Dir + "GLDocErr.txt".
        RUN acc\gl\R-AcDoc.p (LR_Work, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO INACC-LOOP,RETURN "ERROR".
     END.
  END. 
      
  RUN acc\gl\DOC-POST.p (LR_WORK).
  IF RETURN-VALUE = "ERROR" THEN DO:
     MESSAGE "An ERROR Occured while Posting Document!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     UNDO INACC-LOOP,RETURN "ERROR".
  END.

  ASSIGN LR_WORK = RECID(BANKCLR).
  FIND FIRST BANKCLR WHERE RECID(BANKCLR) = LR_WORK  NO-LOCK NO-ERROR. 

  IF LL_RollBack THEN DO:
     LL_WORK = no.
     MESSAGE "ROLL-BACK OPTION" SKIP(1)
             "Commit Transaction?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Roll-Back Option..."
      UPDATE LL_WORK.
     IF NOT LL_WORK THEN DO:
        RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO INACC-LOOP, RETURN "ABORTED-BY-USER".
     END.
  END.
END. 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MODI_CHKS MAIN-WIN 
PROCEDURE MODI_CHKS :
/* -----------------------------------------------------------
  Purpose: MODIFY CHECK
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
MODIFY-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO,RETURN "ERROR"
   ON ENDKEY UNDO,RETURN "ERROR"
   ON STOP   UNDO,RETURN "ERROR"
   ON QUIT   UNDO,RETURN "ERROR"
   WITH FRAME MODIFY-CHECK:

   ASSIGN LR_WORK = RECID(CFLOWDET).
   FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN DO:
      IF LOCKED CFLOWDET THEN DO:
         MESSAGE "Check record is not available please try sometime later !" 
                     VIEW-AS ALERT-BOX ERROR.
      END.
      ELSE DO:
         MESSAGE "Check record is not available! may be deleted by another user!" 
                 VIEW-AS ALERT-BOX ERROR.      
      END.
      UNDO MODIFY-LOOP,RETURN "ERROR".         
   END.
   ASSIGN CFLOWDET.Drawee       = LI_drawee
          CFLOWDET.chkno        = LC_chkno
          CFLOWDET.chkdate      = LD_chkdate
          CFLOWDET.Bankno       = LI_CLR_BNK.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnLeaveBankNo MAIN-WIN 
PROCEDURE OnLeaveBankNo :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_DESTBK.
   IF LI_DESTBK = 0 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_DestName = "".
      DISPLAY LC_DestName.
   END.
   ELSE IF SEL-CurList:LOOKUP(SEL-CurList) = 1 THEN DO:
        RUN Refresh_Box.
        IF RETURN-VALUE = "TO-QUIT" THEN RETURN.
        MESSAGE "A valid Currency must be selected first "  VIEW-AS ALERT-BOX ERROR.
        ASSIGN LI_DESTBK = 0
               LI_DESTBK:SCREEN-VALUE = STRING(LI_DESTBK)
               LC_DestName = "".
        DISPLAY LC_DestName.
        RETURN NO-APPLY.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN LI_Work = SEL-CurList:LOOKUP(SEL-CurList).
      ASSIGN LC_WORK = ENTRY(LI_Work - 1, STATIONS.CashCurList).
      FIND FIRST BANKCLR WHERE BANKCLR.Cur_Code = LC_WORK and 
                         BANKCLR.BankNo = LI_DESTBK NO-LOCK NO-ERROR.
      IF not AVAILABLE BANKCLR THEN DO:
         RUN Refresh_Box.
         IF RETURN-VALUE = "TO-QUIT" THEN RETURN.
         MESSAGE "Invalid Clearing Bank number "  VIEW-AS ALERT-BOX ERROR.
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      FIND BANKS WHERE BANKS.BankNo = LI_DESTBK NO-LOCK NO-ERROR.
      IF AVAILABLE BANKS THEN 
         RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_DestName).
      IF NOT AVAILABLE BANKS OR RETURN-VALUE = "ERROR" THEN DO:
         RUN Refresh_Box.
         IF RETURN-VALUE = "TO-QUIT" THEN RETURN.
         MESSAGE "Invalid Bank Pin number "  VIEW-AS ALERT-BOX ERROR.
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
   END.
   DISPLAY LC_DestName.
   IF LI_sav_dest <> LI_DESTBK THEN RUN OpenQuery.
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnLeaveDrawee MAIN-WIN 
PROCEDURE OnLeaveDrawee :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_PIN.
   IF LI_PIN = 0 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FullName = "".
      DISPLAY LC_FullName.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_FullName).
      IF RETURN-VALUE = "ERROR" THEN DO:
         RUN Refresh_Box.
         IF RETURN-VALUE = "TO-QUIT" THEN RETURN.
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ELSE DO:
           FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
           IF PERSONS.GENDER <> "B" THEN DO:
              RUN Refresh_Box.
              IF RETURN-VALUE = "TO-QUIT" THEN RETURN.
              MESSAGE "Invalid Bank Pin Number ! " VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.      
          END.
      END.
   END.
   DISPLAY LC_FullName.
   ASSIGN LC_BnkName = LC_FullName.
   IF LI_sav_pin <> LI_PIN THEN RUN OpenQuery.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnLeaveSession MAIN-WIN 
PROCEDURE OnLeaveSession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_CESS_NO.
   IF LI_DESTBK = 0 THEN ASSIGN LI_CESS_NO = 0
                                LI_CESS_NO:SCREEN-VALUE = STRING(LI_CESS_NO).
   IF LI_sav_CESSNO <> LI_CESS_NO THEN RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_sav_dest = LI_DESTBK
          LI_sav_pin = LI_PIN
          LI_sav_CESSNO = LI_CESS_NO.
   IF LI_SHOW = 0 or LI_SHOW = 5 THEN ASSIGN LI_CESS_NO:VISIBLE = no.
   ELSE ASSIGN LI_CESS_NO:VISIBLE = yes.
   IF LI_PIN = 0 THEN 
      ASSIGN LI_FromDrawee = 0      LI_ToDrawee = 99999999.
   ELSE
      ASSIGN LI_FromDrawee = LI_PIN LI_ToDrawee = LI_PIN.
   ASSIGN LC_Show = ENTRY((LI_Show + 1), "1,3,2,4,5,C").
   
   IF LI_DestBK = 0 THEN DO:
      IF LI_SHOW = 2 THEN DO:
      ASSIGN LI_FromBk = 1          LI_ToBk   = 99999999.
      OPEN QUERY JOURNAL-BRW
           FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = LC_Show
                               AND CFLOWDET.BankNo > 0
                               AND CFLOWDET.Drawee >= LI_FromDrawee
                               AND CFLOWDET.Drawee <= LI_ToDrawee
                               AND CFLOWDET.Cur_Code >= LC_FromCur
                               AND CFLOWDET.Cur_Code <= LC_ToCur
                               AND CFLOWDET.CFMode = "K" NO-LOCK,
               EACH CFLOWTRN OF CFLOWDET NO-LOCK,
               EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
               EACH CURRENCY OF CFLOWDET NO-LOCK
               BY CFLOWDET.ValueDate.
      END.
      ELSE DO:
      ASSIGN LI_FromBk = 1          LI_ToBk   = 99999999.
      OPEN QUERY JOURNAL-BRW
           FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = LC_Show
                               AND CFLOWDET.BankNo > 0
                               AND CFLOWDET.Drawee >= LI_FromDrawee
                               AND CFLOWDET.Drawee <= LI_ToDrawee
                               AND CFLOWDET.Cur_Code >= LC_FromCur
                               AND CFLOWDET.Cur_Code <= LC_ToCur
                               AND CFLOWDET.CFMode = "K" NO-LOCK,
               EACH CFLOWTRN OF CFLOWDET NO-LOCK,
               EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
               EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
      
   END.
   ELSE DO:
      ASSIGN LI_FromBk = LI_DESTBK  LI_ToBk   = LI_DESTBK.
      IF LI_Cess_No = 0 THEN
         ASSIGN LI_FromCess = 0             LI_ToCess = 999999999.
      ELSE
         ASSIGN LI_FromCess = LI_Cess_No    LI_ToCess = LI_Cess_No.
      IF LI_SHOW = 2 THEN DO:
      OPEN QUERY JOURNAL-BRW
           FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = LC_Show
                               AND CFLOWDET.BankNo = LI_DestBk
                               AND CFLOWDET.Drawee >= LI_FromDrawee
                               AND CFLOWDET.Drawee <= LI_ToDrawee
                               AND CFLOWDET.Cur_Code >= LC_FromCur
                               AND CFLOWDET.Cur_Code <= LC_ToCur
                               AND CFLOWDET.ClearSession >= LI_FromCess
                               AND CFLOWDET.ClearSession <= LI_ToCess
                               AND CFLOWDET.CFMode = "K" NO-LOCK,
               EACH CFLOWTRN OF CFLOWDET NO-LOCK,
               EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
               EACH CURRENCY OF CFLOWDET NO-LOCK
               BY CFLOWDET.ValueDate.
      END.
      ELSE DO:
      OPEN QUERY JOURNAL-BRW
           FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = LC_Show
                               AND CFLOWDET.BankNo = LI_DestBk
                               AND CFLOWDET.Drawee >= LI_FromDrawee
                               AND CFLOWDET.Drawee <= LI_ToDrawee
                               AND CFLOWDET.Cur_Code >= LC_FromCur
                               AND CFLOWDET.Cur_Code <= LC_ToCur
                               AND CFLOWDET.ClearSession >= LI_FromCess
                               AND CFLOWDET.ClearSession <= LI_ToCess
                               AND CFLOWDET.CFMode = "K" NO-LOCK,
               EACH CFLOWTRN OF CFLOWDET NO-LOCK,
               EACH PERSONS WHERE PERSONS.PIN = CFLOWDET.Drawee NO-LOCK,
               EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
   END.

   DISPLAY JOURNAL-BRW WITH FRAME MAIN-FRAME.
   ENABLE JOURNAL-BRW WITH FRAME MAIN-FRAME.
   GET FIRST JOURNAL-BRW.
   IF AVAILABLE CFLOWDET THEN DO:
      REPOSITION JOURNAL-BRW TO RECID RECID(CFLOWDET) NO-ERROR.
   END.
   APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
   APPLY "ENTRY" TO JOURNAL-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE print_report MAIN-WIN 
PROCEDURE print_report :
/* -----------------------------------------------------------
  Purpose: Print Selected Checks    
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO: 
/* REPORT DEFINITION: ****************************************/

&SCOPED-DEFINE PAGE_WIDTH   145
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE REP_TEMP     "INCHKS" + STRING(LI_SHOW) + ".PRN"

/* END REPORT DEFINITION.   *****************************************/

DEF OUTPUT PARAMETER P_Filename AS CHAR  NO-UNDO.

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LC_head_1       AS CHAR                     NO-UNDO.
DEF VAR LC_head_2       AS CHAR                     NO-UNDO.
DEF VAR LC_head_3       AS CHAR                     NO-UNDO.
DEF VAR LI_nbr          AS INTEGER                  NO-UNDO.
DEF VAR LD_AMT          AS DECIMAL                  NO-UNDO.
DEF VAR LC_ACNAME       AS CHAR                     NO-UNDO.
DEF VAR LC_FNAME        AS CHAR                     NO-UNDO.

DEF VAR LC_DESCHDR      AS CHAR                     NO-UNDO.


DO WITH FRAME MAIN-FRAME:

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM").

ASSIGN LC_head_1 = "Checks " + ENTRY(LI_SHOW + 1,"On Hand     ,In Collection,In Bank      ,Cleared      ,Returned     ,Cancelled    ").
                                      
IF SEL-CurList <> "(ALL)" THEN 
      ASSIGN LC_head_1 = LC_head_1 + " - [ Currency : " + SEL-CurList + " ]".
 ELSE ASSIGN LC_head_1 = LC_head_1 + " - [ All Currencies. ]".

IF LC_DestName = "" THEN ASSIGN LC_head_2 = "Clearing Destination : All ".
   ELSE ASSIGN LC_head_2 = "Clearing Destination : " + STRING(LI_destbk) +
                                                "  " + LC_DestName.

 
 IF LI_CESS_NO = 0 THEN ASSIGN LC_head_2 = LC_head_2 + " - [ All Cessions. ]".
 ELSE ASSIGN LC_head_2 = LC_head_2 + " - [ Cession number : " + 
                         STRING(LI_CESS_NO) + " ]".

IF LC_DestName <> "" THEN 
      ASSIGN LC_head_3 = "                                                                                                 ".
 ELSE ASSIGN LC_head_3 = "                                                                          Clearing Destination Bank".

OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER  GC_CoName                       AT 1         FORMAT "X(40)" 
                "Date:"                         AT 128
                LC_RepDate                                   FORMAT "X(10)"
                SKIP
                "C O L L E C T E D   C H E C K S"       AT 62
                "Page:"                         AT 128
                TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))    FORMAT "X(3)"
                SKIP
                "-------------------------------"       AT 62 
                SKIP(1)
                "Query : "                      AT 1      
                LC_head_1                       AT 13         FORMAT "X(70)"
                SKIP
                LC_head_2                       AT 1          FORMAT "X(90)"
                SKIP
                "-----------------------------------------------------------------------------------------------------------------------------------------------" AT 1
                "Document  Number  no. Check Amount    C/Y. Beneficiary                     Drawee                                 Check No.   Date     Value Date" AT 1
                LC_head_3                       AT 1          FORMAT "X(145)"
                "-------------------- ---------------- ---- ------------------------------ --------------------------------------- --------- ---------- ----------" AT 1
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM 
   WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO. 

   FORM 
   WITH FRAME REP-Detail-2 DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO.             

   FORM 
   WITH FRAME REP-Detail-3 DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO.             


   FORM 
   WITH FRAME REP-TOTAL-1 DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO.  

   FORM 
   WITH FRAME REP-TOTAL-2 DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO. 
             
/* END OF FORMS DEFINITION:   **************************************/

ASSIGN LI_NBR = 0
       LD_AMT = 0
       LI_SHOW.
       
GET FIRST JOURNAL-BRW.
DO WHILE AVAILABLE CFLOWDET:
    if (substring(string(CFLOWDET.CFDocNo,"99999999999"),1,4) = GC_Station  AND LI_SHOW = 0) OR LI_SHOW <> 0  then do:

        ASSIGN LC_FILL = STRING(CFLOWDET.CFYear,"9999") + STRING(CFLOWDET.CFDocNo,"99999999999") + 
                         STRING(CFLOWDET.CFSeq,"99").
    
        RUN lib\GetPName.p (CFLOWDET.DRAWEE, no, OUTPUT LC_FName).
                     
        DISPLAY STREAM R-STREAM 
                       LC_FILL                     FORMAT "9999-9999-9999999-99" AT 1
                       ABSOLUTE(CFLOWDET.CheckAmt) FORMAT "->>>>,>>>,>>9.99<"
                       CURRENCY.Cur_Short          FORMAT "X(4)"               
                       CFLOWDET.Drawer             FORMAT "X(30)"              
                       CFLOWDET.Drawee             FORMAT ">>>>>>>9" 
                       LC_FName                    FORMAT "X(30)"                    
                       CFLOWDET.ChkNo              FORMAT "X(9)"               
                       CFLOWDET.chkDate
                       CFLOWDET.ValueDate                                      
        WITH FRAME REP-Detail.
    
        DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
        
        IF LC_DestName = "" THEN DO: 
             FIND BANKS WHERE BANKS.BankNo = CFLOWDET.BankNo NO-LOCK NO-ERROR.
             IF AVAILABLE BANKS THEN 
                RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_ACNAME).
                  DISPLAY STREAM R-STREAM 
                          CFLOWDET.BankNo  FORMAT ">>>>>>>9"  AT 75
                          LC_ACNAME FORMAT "X(30)"
                  WITH FRAME REP-Detail-2.
                  DOWN STREAM R-STREAM  WITH FRAME REP-Detail-2.
             IF LI_SHOW = 0 THEN DO:   
                ASSIGN LC_DESCHDR = "".   
                FIND GLDOCHDR WHERE  GLDOCHDR.Fiscal_Year = STRING(CFLOWDET.CFYear,"9999") 
                              AND    GLDOCHDR.Station_No  = INT(substring(string(CFLOWDET.CFDocNo,"99999999999"),1,4)) 
                              AND    GLDOCHDR.Doc_No      = INT(substring(string(CFLOWDET.CFDocNo,"99999999999"),5,7)) 
                              NO-LOCK NO-ERROR.
                     IF  AVAILABLE GLDOCHDR  THEN 
                         ASSIGN LC_DESCHDR = replace(GLDOCHDR.Doc_Desc,chr(10),",")
                                LC_DESCHDR = replace(LC_DESCHDR,chr(13),"").   
                     DISPLAY STREAM R-STREAM 
                             LC_DESCHDR     AT 1  FORMAT "X(145)" 
                     WITH FRAME REP-Detail-3.
                     DOWN STREAM R-STREAM  WITH FRAME REP-Detail-3.
                END.
        END.              
        ASSIGN LI_NBR = LI_NBR + 1
               LD_AMT = LD_AMT + CFLOWDET.CheckAmt.
    End.               
    GET NEXT JOURNAL-BRW.
END.

DISPLAY STREAM R-STREAM 
        "===============================================================================================================================================" AT 1
        WITH FRAME REP-TOTAL-1.
DOWN STREAM R-STREAM  WITH FRAME REP-TOTAL-1.

IF SEL-CurList <> "(ALL)" THEN 
   ASSIGN LC_FILL = STRING(ABSOLUTE(LD_AMT),"->>>,>>>,>>9.99<") + 
                    "  " + SEL-CurList.
   ELSE ASSIGN LC_FILL = " ".

DISPLAY STREAM R-STREAM "Totals: " AT 1 
                        LI_NBR FORMAT ">>>>>>>>9"
                        LC_FILL FORMAT "X(30)" WITH FRAME REP-TOTAL-2.
DOWN STREAM R-STREAM  WITH FRAME REP-TOTAL-2.
        
OUTPUT STREAM R-STREAM CLOSE.
END.

END.

/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0....+....1....+....2....+....3....+....4....+....5
XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.                                           Date: dd/mm/yyyy     
                                        List of InComing Checks                          Page: >>>9    
                                        -----------------------                                      
Option(s) : In Hand Checks - Currency xxxx                                                         
Drawn on  : 9999999 xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.- Cession number >>>>>9                            
-----------------------------------------------------------------------------------------------------------------------------------------------
Document Number no. Check Amount    C/Y. Beneficiary                                                            Check No.   Date     Value Date
                                         Drawn on Bank A/C number                                  
------------------ ---------------- ---- ------------------------------ --------------------------------------- --------- ---------- ----------
9999-99-9999999-99 ->>>,>>>,>>9.99< XXXX xxxxxxxxx.xxxxxxxxx.xxxxxxxxx. xxxxxxxxx 99/99/9999  >>>>>9
                                         99999999-99 xxxxxxxxx.xxxxxxxxx.xxxxxxxx        
9999-99-9999999-99 ->>>,>>>,>>9.99< XXXX xxxxxxxxx.xxxxxxxxx.xxxxxxxxx. xxxxxxxxx 99/99/9999  >>>>>9
                                         99999999-99 xxxxxxxxx.xxxxxxxxx.xxxxxxxx    
9999-99-9999999-99 ->>>,>>>,>>9.99< XXXX xxxxxxxxx.xxxxxxxxx.xxxxxxxxx. xxxxxxxxx 99/99/9999  >>>>>9
                                         99999999-99 xxxxxxxxx.xxxxxxxxx.xxxxxxxx    
----------------------------------------------------------------------------------------------------
Totals: >>>>>>>>>9 ->>>,>>>,>>9.99< XXXX

....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Refresh_Box MAIN-WIN 
PROCEDURE Refresh_Box :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Show:SCREEN-VALUE = STRING(LI_Show)
          ims.STATIONS.CheckPayment:SCREEN-VALUE = STRING(ims.STATIONS.CheckPayment)
          ims.STATIONS.AcceptCash:SCREEN-VALUE = STRING(ims.STATIONS.AcceptCash)
          ims.STATIONS.AccountSettle:SCREEN-VALUE = STRING(ims.STATIONS.AccountSettle)
          ims.STATIONS.PayCash:SCREEN-VALUE = STRING(ims.STATIONS.PayCash)
          SEL-CurList:SCREEN-VALUE = SEL-CurList
          WH_WORK = LAST-EVENT:WIDGET-ENTER.
   IF VALID-HANDLE(WH_WORK) AND WH_WORK:NAME = "B_Done" THEN RETURN "TO-QUIT".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Rvke_chk MAIN-WIN 
PROCEDURE Rvke_chk :
/* -----------------------------------------------------------
  Purpose: Revoke Check From "For Collection" TO "In Hand"    
-------------------------------------------------------------*/
DEF BUFFER E-CURRENCY FOR CURRENCY.
RVKE-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO RVKE-LOOP,RETURN "ERROR"
   ON ENDKEY UNDO RVKE-LOOP,RETURN "ERROR"
   ON STOP   UNDO RVKE-LOOP,RETURN "ERROR"
   ON QUIT   UNDO RVKE-LOOP,RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FIND FIRST BANKCLR WHERE BANKCLR.BankNo = CFLOWDET.BankNo 
                      AND BANKCLR.Cur_Code = CFLOWDET.Cur_Code
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE BANKCLR THEN DO:
      IF LOCKED BANKCLR THEN DO:
         MESSAGE "Clearing Destination Locked by another User" SKIP(1)
                 "         Please Try Sometimes Later!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      ELSE DO:
         MESSAGE "Clearing Destination Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
      END.
      UNDO RVKE-LOOP,RETURN "ERROR".         
   END.
   IF BANKCLR.STOPPED THEN DO:
      MESSAGE "Clearing Destination is Stopped!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO RVKE-LOOP,RETURN "ERROR".         
   END.

   FIND BANKS WHERE BANKS.BankNo = BANKCLR.BankNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKS THEN DO:
      MESSAGE "Could Not Find Central Bank Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO RVKE-LOOP,RETURN "ERROR".         
   END.
   RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_WORK1).
   
  /*   Create Header Document */

   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
        AND GLDOCHDR.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.

   IF AVAILABLE GLDOCHDR THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
                         ELSE LI_Doc_No = 1.
   
   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = INTEGER(GC_Station)
          GLDOCHDR.Doc_No       = LI_Doc_No
          GLDOCHDR.Doc_Desc     = "Check# " + CFLOWDET.ChkNo + " is Back on Hand from Bank : " + trim(LC_WORK1) +
           " A/c# " + trim(string(BANKS.PIN,">>>>>>>9")) + "-" + STRING(BANKCLR.PIN_Seq,"99") +
           " Sess# " + TRIM(STRING(CFLOWDET.ClearSession,">>>>>>"))
          GLDOCHDR.Doc_Date     = TODAY
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Doc_Source   = "K3"
          GLDOCHDR.Link_Type    = ""
          GLDOCHDR.Link_Refer   = ""
          GLDOCHDR.Nbr_Details  = 0
          GLDOCHDR.LC_Credit    = 0
          GLDOCHDR.LC_Debit     = 0
          GLDOCHDR.Posted       = no
          GLDOCHDR.Balanced     = no
          GLDOCHDR.Reversed     = no
          LI_DocDetail          = 0
          LD_TotDBLC            = 0
          LD_TotCRLC            = 0
          LD_CCAmount           = 0
          LD_OCAmount           = 0
          LD_LCAmount           = 0
          LD_FCAmount           = 0
          LR_HdrRecID = RECID(GLDOCHDR).

/*   End of Header Document */

   RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-SENT}, CFLOWDET.Cur_Code,
                       OUTPUT LC_ChecksGLNo).
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "Missing G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO RVKE-LOOP,RETURN "ERROR".
   END.

   FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      MESSAGE "Could Not find G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO RVKE-LOOP,RETURN "ERROR".
   END.   

  /*   A/C Movement */

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_No       = LC_ChecksGLNo
          GLDOCDET.Cur_Code    = CFLOWDET.Cur_Code
          GLDOCDET.Doc_Date    = TODAY          
          GLDOCDET.Doc_Libelle = "Check# " + CFLOWDET.ChkNo + " Back on Hand"
          GLDOCDET.Org_Cur     = CFLOWDET.Cur_Code
          GLDOCDET.OC_Amount   = 0
          GLDOCDET.FC_Amount   = 0
          GLDOCDET.LC_Amount   = 0
          GLDOCDET.CC_Amount   = 0
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".

  /* End of A/C Movement */

  ASSIGN LI_WORK = 0.
  IF LI_TOTNBRCHK > 1 THEN GET FIRST JOURNAL-BRW.

  DO WHILE LI_WORK < LI_TOTNBRCHK AND AVAILABLE CFLOWDET:
  
     ASSIGN LR_WORK = RECID(CFLOWDET).
     FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF NOT AVAILABLE CFLOWDET THEN DO:
        IF LOCKED CFLOWDET THEN DO:
           MESSAGE "Check record is Locked by another User" SKIP(1) 
                   "         Please Try Sometimes Later!" 
              VIEW-AS ALERT-BOX INFORMATION.
        END.
        ELSE DO:
           MESSAGE "Check record was Not Found!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.      
        END.
        UNDO RVKE-LOOP,RETURN "ERROR".         
     END.
     ASSIGN CFLOWDET.ClearSession  = 0
            CFLOWDET.ValueDate     = ?
            CFLOWDET.CFStatus      = "1".

     FIND E-CURRENCY WHERE  E-CURRENCY.Cur_Code = CFLOWDET.Cur_Code NO-LOCK NO-ERROR.
     IF NOT AVAILABLE E-CURRENCY THEN DO:
        MESSAGE "Invalid CURRENCY CODE!" SKIP(1) 
        VIEW-AS ALERT-BOX ERROR.      
        UNDO RVKE-LOOP,RETURN "ERROR".         
     END.
     ASSIGN LD_CCAmount        = LD_CCAmount + ROUND(CFLOWDET.CheckAmt * CFLOWDET.CC_Amt / CFLOWDET.OC_Amt,LI_CCDec) /*CFLOWDET.CC_Amt*/ /*naja req# 8110 */
            LD_OCAmount        = LD_OCAmount + CFLOWDET.CheckAmt /*ABSOLUTE(CFLOWDET.OC_Amt)*/
            LD_FCAmount        = LD_FCAmount + CFLOWDET.CheckAmt
            LD_LCAmount        = LD_LCAmount + ROUND(CFLOWDET.CheckAmt * CFLOWDET.LC_Amt / CFLOWDET.OC_Amt,E-CURRENCY.Nbr_Dec ) . /*CFLOWDET.LC_Amt*/

     FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK   NO-LOCK NO-ERROR.
     ASSIGN LI_WORK = LI_WORK + 1.
     GET NEXT JOURNAL-BRW.

  END.
  
  ASSIGN GLDOCDET.OC_Amount   = LD_OCAmount
         GLDOCDET.FC_Amount   = LD_FCAmount
         GLDOCDET.LC_Amount   = LD_LCAmount
         GLDOCDET.CC_Amount   = LD_CCAmount.

  IF GLDOCDET.LC_Amount < 0 THEN 
     ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
  ELSE
     ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

  GET FIRST JOURNAL-BRW.
  /*   
  RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-HAND}, CFLOWDET.Cur_Code,
                       OUTPUT LC_ChecksGLNo).
  IF RETURN-VALUE = "ERROR" THEN DO:
     MESSAGE "Missing G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO RVKE-LOOP,RETURN "ERROR".
  END.
  */
/* Patricia 13/12/2005 Request# 2476 to take GlNo from Station */
  ASSIGN LI_Work = INTEGER(SUBSTR(STATIONS.ChecksGL_No,1,5) + CFLOWDET.Cur_Code).
  RUN lib\CKGld.p (INPUT-OUTPUT LI_WORK).
  ASSIGN LC_ChecksGLNo = STRING(LI_Work, "99999999").
    IF NOT CAN-FIND(CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK) THEN DO:
          MESSAGE "Checks G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") "Not Found!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.      
          UNDO RVKE-LOOP,RETURN "ERROR".         
  END. 
  FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CHART THEN DO:
     MESSAGE "Could Not FInd G/L a/c:" String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO RVKE-LOOP,RETURN "ERROR".
  END.   

/*  LEDGER A/C Movement */

   ASSIGN LC_WORK1 = GLDOCDET.Doc_Libelle.
   
   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
          GLDOCDET.Station_No  = GLDOCHDR.Station_No
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Third_Party = no
          GLDOCDET.PIN         = 0
          GLDOCDET.PIN_Seq     = 0
          GLDOCDET.GL_No       = LC_ChecksGLNo
          GLDOCDET.Cur_Code    = CFLOWDET.Cur_Code
          GLDOCDET.Doc_Date    = TODAY          
          GLDOCDET.Doc_Libelle = LC_WORK1
          GLDOCDET.Org_Cur     = CFLOWDET.Cur_Code
          GLDOCDET.OC_Amount   = LD_OCAmount
          GLDOCDET.FC_Amount   = - LD_FCAmount
          GLDOCDET.LC_Amount   = - LD_LCAmount
          GLDOCDET.CC_Amount   = - LD_CCAmount
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".

   IF GLDOCDET.LC_Amount < 0 THEN 
      ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
   ELSE 
      ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

  ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
         GLDOCHDR.LC_Credit    = LD_TotCRLC
         GLDOCHDR.LC_Debit     = LD_TotDBLC
         GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
         LR_WORK               = RECID(GLDOCHDR).
          
  IF NOT GLDOCHDR.Balanced THEN DO:
     /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                 LC Amounts              Date: Sep. 27th, 1999 */
     RUN acc\gl\DocAdjLC.p (LR_WORK).    /* Try to Adjust */
     IF RETURN-VALUE = "" THEN DO:
        RUN UpdateDocHdr.
        IF NOT GLDOCHDR.Balanced THEN DO:
           MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                   "Please Inform Data Quest Immediately." SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           LC_Work = GC_Dir + "GLDocErr.txt".
           RUN acc\gl\R-AcDoc.p (LR_WORK, OUTPUT LC_WORK).
           RUN util\ViewFilD.w (LC_WORK).
           UNDO RVKE-LOOP,RETURN "ERROR".
        END.
     END.
     ELSE DO:
        LC_Work = RETURN-VALUE.
        MESSAGE "Generated Document is Not Balanced!"   SKIP(1)
                "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                "Please Inform Data Quest Immediately." SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        LC_Work = GC_Dir + "GLDocErr.txt".
        RUN acc\gl\R-AcDoc.p (LR_WORK, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO RVKE-LOOP,RETURN "ERROR".
     END.
  END. 

  RUN acc\gl\DOC-POST.p (LR_WORK).
  IF RETURN-VALUE = "ERROR" THEN DO:
     MESSAGE "ERROR Occured while Posting Document!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.      
     UNDO RVKE-LOOP,RETURN "ERROR".
  END.
      
  ASSIGN LR_WORK = RECID(BANKCLR).
  FIND FIRST BANKCLR WHERE RECID(BANKCLR) = LR_WORK  NO-LOCK NO-ERROR. 
  IF LL_RollBack THEN DO:
     LL_WORK = no.
     MESSAGE "ROLL-BACK OPTION" SKIP(1)
             "Commit Transaction?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Roll-Back Option..."
      UPDATE LL_WORK.
     IF NOT LL_WORK THEN DO:
        RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
        RUN util\ViewFilD.w (LC_WORK).
        UNDO RVKE-LOOP, RETURN "ABORTED-BY-USER".
     END.
  END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateButtons MAIN-WIN 
PROCEDURE UpdateButtons :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE LI_SHOW:
        WHEN 0 THEN DO:
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = yes
                           B_MODI_CHK:VISIBLE          = yes
                           B_COLCT-1:VISIBLE           = yes
                           B_COLCT_ALL:VISIBLE         = yes
                           B_RVOK_CHK:VISIBLE          = no
                           B_RTN_CHK:VISIBLE           = no
                           B_CLEAR-1:VISIBLE           = no
                           B_CLEAR_ALL:VISIBLE         = no
                           B_INACC:VISIBLE             = no
                           B_INACC_ALL:VISIBLE         = no                           
                           B_RTN_DOC:VISIBLE           = no
                           B_CANCL_DOC:VISIBLE         = no.
                    END.
        WHEN 1 THEN DO:
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = no
                           B_MODI_CHK:VISIBLE          = no
                           B_COLCT-1:VISIBLE           = no
                           B_COLCT_ALL:VISIBLE         = no
                           B_RVOK_CHK:VISIBLE          = yes
                           B_INACC:VISIBLE             = yes
                           B_INACC_ALL:VISIBLE         = no                           
                           B_RTN_CHK:VISIBLE           = no
                           B_CLEAR-1:VISIBLE           = no
                           B_CLEAR_ALL:VISIBLE         = no
                           B_RTN_DOC:VISIBLE           = no
                           B_CANCL_DOC:VISIBLE         = no.
                    END.
        WHEN 2 THEN DO: 
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = no
                           B_MODI_CHK:VISIBLE          = no
                           B_COLCT-1:VISIBLE           = no
                           B_COLCT_ALL:VISIBLE         = no
                           B_RVOK_CHK:VISIBLE          = no
                           B_RTN_CHK:VISIBLE           = yes
                           B_CLEAR-1:VISIBLE           = yes
                           B_CLEAR_ALL:VISIBLE         = yes
                           B_RTN_DOC:VISIBLE           = no
                           B_INACC:VISIBLE             = no
                           B_INACC_ALL:VISIBLE         = no                            
                           B_CANCL_DOC:VISIBLE         = no.
                    END.
        WHEN 3 THEN DO:
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = no
                           B_MODI_CHK:VISIBLE          = no
                           B_COLCT-1:VISIBLE           = no
                           B_COLCT_ALL:VISIBLE         = no
                           B_RVOK_CHK:VISIBLE          = no
                           B_RTN_CHK:VISIBLE           = no
                           B_CLEAR-1:VISIBLE           = no
                           B_CLEAR_ALL:VISIBLE         = no
                           B_RTN_DOC:VISIBLE           = no
                           B_INACC:VISIBLE             = no
                           B_INACC_ALL:VISIBLE         = no                            
                           B_CANCL_DOC:VISIBLE         = no.
                    END.
        WHEN 4 THEN DO: 
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = no
                           B_MODI_CHK:VISIBLE          = no
                           B_COLCT-1:VISIBLE           = no
                           B_COLCT_ALL:VISIBLE         = no
                           B_RVOK_CHK:VISIBLE          = no
                           B_RTN_CHK:VISIBLE           = no
                           B_CLEAR-1:VISIBLE           = no
                           B_CLEAR_ALL:VISIBLE         = no
                           B_RTN_DOC:VISIBLE           = yes
                           B_INACC:VISIBLE             = no
                           B_INACC_ALL:VISIBLE         = no                            
                           B_CANCL_DOC:VISIBLE         = no.
                    END.
        WHEN 5 THEN DO: 
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = no
                           B_MODI_CHK:VISIBLE          = no
                           B_COLCT-1:VISIBLE           = no
                           B_COLCT_ALL:VISIBLE         = no
                           B_RVOK_CHK:VISIBLE          = no
                           B_RTN_CHK:VISIBLE           = no
                           B_CLEAR-1:VISIBLE           = no
                           B_CLEAR_ALL:VISIBLE         = no
                           B_RTN_DOC:VISIBLE           = no
                           B_INACC:VISIBLE             = no
                           B_INACC_ALL:VISIBLE         = no                            
                           B_CANCL_DOC:VISIBLE         = yes.
                    END.
   END CASE.
   IF LC_Editor = ? THEN DO:
                    ASSIGN B_SettlementDetails:SENSITIVE = no
                           B_GLDoc:SENSITIVE             = no
                           B_CANCEL_CHK:SENSITIVE        = no
                           B_MODI_CHK:SENSITIVE          = no
                           B_COLCT-1:SENSITIVE           = no
                           B_COLCT_ALL:SENSITIVE         = no
                           B_RVOK_CHK:SENSITIVE          = no
                           B_RTN_CHK:SENSITIVE           = no
                           B_CLEAR-1:SENSITIVE           = no
                           B_CLEAR_ALL:SENSITIVE         = no
                           B_RTN_DOC:SENSITIVE           = no
                           B_INACC:SENSITIVE             = no
                           B_INACC_ALL:SENSITIVE         = no
                           B_CANCL_DOC:SENSITIVE         = no.
                    END.
   ELSE DO:
    CASE LI_SHOW:
         WHEN 0 THEN DO:
              ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                     B_CANCEL_CHK:SENSITIVE        = (ENTRY(1,B_CANCEL_CHK:PRIVATE-DATA) = "1")
                     B_MODI_CHK:SENSITIVE          = (ENTRY(1,B_MODI_CHK:PRIVATE-DATA) = "1")
                     LL_Work = AVAILABLE CFLOWDET AND ((CFLOWDET.ChkDate - TODAY) <= 0)
                     B_COLCT-1:SENSITIVE           = (ENTRY(1,B_COLCT-1:PRIVATE-DATA) = "1")
                                                     AND LL_Work AND (LC_FromCur = LC_ToCur)
                     B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1").
              IF LI_DESTBK <> 0 and SEL-CurList:LOOKUP(SEL-CurList) > 1 THEN  
                 ASSIGN B_COLCT_ALL:SENSITIVE      = (ENTRY(1,B_COLCT_ALL:PRIVATE-DATA) = "1").
              ELSE 
                 B_COLCT_ALL:SENSITIVE      = no.
         END. 
         WHEN 1 THEN DO:
              ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                     B_RVOK_CHK:SENSITIVE          = (ENTRY(1,B_RVOK_CHK:PRIVATE-DATA) = "1") AND (LC_FromCur = LC_ToCur)
                     B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1").

              IF LI_DESTBK > 0 AND LC_DestName <> "" AND SEL-CurList:LOOKUP(SEL-CurList) > 1
                 THEN ASSIGN B_INACC:SENSITIVE  = (ENTRY(1,B_INACC:PRIVATE-DATA) = "1").
                 ELSE ASSIGN B_INACC:SENSITIVE  = no.
                 
/*              IF LI_CESS_NO > 0 THEN 
                     ASSIGN B_INACC_ALL:SENSITIVE  = (ENTRY(1,B_INACC_ALL:PRIVATE-DATA) = "1").
              ELSE   ASSIGN B_INACC_ALL:SENSITIVE  = no. */
         END. 
         WHEN 2 THEN DO: 
              ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                     B_RTN_CHK:SENSITIVE           = (ENTRY(1,B_RTN_CHK:PRIVATE-DATA) = "1")
                     B_CLEAR-1:SENSITIVE           = (ENTRY(1,B_CLEAR-1:PRIVATE-DATA) = "1") 
                     B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1").
              IF LI_CESS_NO > 0 THEN 
                     ASSIGN B_CLEAR_ALL:SENSITIVE  = (ENTRY(1,B_CLEAR_ALL:PRIVATE-DATA) = "1").
              ELSE   ASSIGN B_CLEAR_ALL:SENSITIVE  = no.
         END.
         WHEN 3 THEN DO:
              ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                     B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1").
         END. 
         WHEN 4 THEN DO:
              ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                     B_RTN_DOC:SENSITIVE           = (ENTRY(1,B_RTN_DOC:PRIVATE-DATA) = "1")
                     B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1").
         END. 
         WHEN 5 THEN DO:
              ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                     B_CANCL_DOC:SENSITIVE         = (ENTRY(1,B_CANCL_DOC:PRIVATE-DATA) = "1")
                     B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1").
         END. 

    END CASE. 

   END.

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

