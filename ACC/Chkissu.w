&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN


/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-BANKAC FOR BANKAC.
DEFINE TEMP-TABLE T-COMFILE NO-UNDO LIKE COMFILE.



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
         File: acc\ChkIssu.w
  Description: Checks Issuing
------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

&SCOPED-DEFINE MODULE        CHKISSU

/* Parameters Definitions ---                                           */

&SCOPED-DEFINE GL-CHECKS        "_GL-CASH"
&SCOPED-DEFINE GL-CHECKS-PAYM   "CHK-PAYM-TRN"

/* TEMPLATE VARIABLES:                                                */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.
&ELSE
    {incl\sysvar.i}
&ENDIF

{\dqprog\incl\Process.i}        /* Variables used to Disbale/Enable Menu Item */

{incl\GetProg.i}
DEF VAR LC_Program          AS CHAR                  NO-UNDO.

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
DEF VAR LC_WORK2            AS CHAR                  NO-UNDO.
DEF VAR WH_WORK             AS WIDGET-HANDLE         NO-UNDO.
DEF VAR WH_FIELD-WIDGET     AS WIDGET-HANDLE         NO-UNDO.
DEF VAR H_WORK              AS HANDLE                NO-UNDO.
DEF VAR LL_WORK             AS LOG                   NO-UNDO.
DEF VAR LI_WORK             AS INT                   NO-UNDO.
DEF VAR LI_USRNO            AS INT                   NO-UNDO.
DEF VAR LC_LOGMSG           AS CHAR                  NO-UNDO.
DEF VAR LL_HELP             AS LOG INIT False        NO-UNDO.
DEF VAR LL_MODIFIED         AS LOG                   NO-UNDO.
DEF VAR LL_TRANSWARN        AS LOG INIT False        NO-UNDO.
DEF VAR Ld_UnpaidDate       AS DATE                  NO-UNDO.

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
DEF VAR LI_sav_accno        AS INT     NO-UNDO.
DEF VAR LI_sav_pin          AS INT     NO-UNDO.
DEF VAR LI_sav_accno1       AS INT     NO-UNDO.
DEF VAR LI_sav_pin1         AS INT     NO-UNDO.
DEF VAR LI_sav_CESSNO       AS INT     NO-UNDO.
DEF VAR LC_ChecksGLNo       AS CHAR    NO-UNDO.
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
DEF VAR LL_ParallelRun      AS LOG     NO-UNDO.
DEF VAR LC_DefSign1         AS CHAR    NO-UNDO.
DEF VAR LC_DefSign1Label    AS CHAR    NO-UNDO.
DEF VAR LL_DefSign1Label    AS LOG     NO-UNDO.
DEF VAR LC_DefSign21        AS CHAR    NO-UNDO.
DEF VAR LC_DefSign22        AS CHAR    NO-UNDO.
DEF VAR LC_DefSign2Label    AS CHAR    NO-UNDO.
DEF VAR LL_DefSign2Label    AS LOG     NO-UNDO.
DEF VAR LR_HdrRecID         AS RECID   NO-UNDO.
DEF VAR LC_CheckSignLevels  AS CHAR    NO-UNDO.
DEF VAR LL_KclSignedCheck   AS LOG     NO-UNDO.
DEF VAR LC_SignedBy         AS CHAR    NO-UNDO.
DEF VAR LC_DeliveredTo      AS CHAR    NO-UNDO.
DEF VAR LC_CheckDocNo       AS CHAR    NO-UNDO.
DEF VAR LR_OrgDocRecID      AS RECID   NO-UNDO.
DEF VAR Ll_DiffMonth        AS LOG     NO-UNDO.
DEF VAR LD_PAIDDATE         AS DATE    NO-UNDO.

DEF STREAM R-STREAM.

DEF NEW SHARED TEMP-TABLE T-CHECKS
    FIELD T-CFYear   LIKE CFLOWDET.CFYear 
    FIELD T-CFDocNo  LIKE CFLOWDET.CFDocNo 
    FIELD T-CFSeq    LIKE CFLOWDET.CFSeq.

{incl\RollBack.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME ISSUE-CHECKS
&Scoped-define BROWSE-NAME JOURNAL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES BANKAC CFLOWDET CFLOWTRN CURRENCY USERS ~
OGCHK PERSONS ACCOUNTS

/* Definitions for BROWSE JOURNAL-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-JOURNAL-BRW ~
String(CFLOWDET.CFYear,"9999") + "/" + Substr(String (CFLOWDET.CFDocNo,"99999999999"),1,4) + "-" + Substr(String (CFLOWDET.CFDocNo,"99999999999"),5) ~
CURRENCY.Cur_Short +  " "  + Trim(String(Absolute(CFLOWDET.CheckAmt),">>>,>>>,>>>,>>9.99<")) ~
CFLOWDET.Drawer ~
Trim(String(CFLOWDET.Drawee,">>>>>>>9")) + "-" + String(CFLOWTRN.BankPINSeq, "99") ~
CFLOWDET.ChkNo CFLOWDET.ChkDate CFLOWDET.ValueDate CFLOWDET.ClearSession 
&Scoped-define ENABLED-FIELDS-IN-QUERY-JOURNAL-BRW 
&Scoped-define QUERY-STRING-JOURNAL-BRW FOR EACH CFLOWDET ~
      WHERE CFLOWDET.BankNo = 0 ~
 AND CFLOWDET.Cur_Code >= LC_fromCur ~
 AND CFLOWDET.Cur_Code <= LC_toCur  ~
 AND ((LI_SHOW = 0 AND CFLOWDET.ClearSession = 0 AND CFLOWDET.CFStatus = "P")  ~
 OR   (LI_SHOW = 1 AND CFLOWDET.CFToBe = "P") ~
 OR   (LI_SHOW = 2 AND CFLOWDET.CFToBe = "S") ~
 OR   (LI_SHOW = 3 AND CFLOWDET.CFStatus = "I") ~
 OR   (LI_SHOW = 4 AND CFLOWDET.CFStatus = "C"))  ~
 AND ((CFLOWDET.Drawee = LI_PIN AND LI_PIN <> 0) OR (LI_PIN = 0))  ~
 AND CFLOWDET.CFMode = "K" NO-LOCK, ~
      EACH CFLOWTRN OF CFLOWDET ~
      WHERE CFLOWTRN.BankPINSeq = LI_ACCNO OR LI_ACCNO = 0 OR LI_PIN = 0 NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET NO-LOCK
&Scoped-define OPEN-QUERY-JOURNAL-BRW OPEN QUERY JOURNAL-BRW FOR EACH CFLOWDET ~
      WHERE CFLOWDET.BankNo = 0 ~
 AND CFLOWDET.Cur_Code >= LC_fromCur ~
 AND CFLOWDET.Cur_Code <= LC_toCur  ~
 AND ((LI_SHOW = 0 AND CFLOWDET.ClearSession = 0 AND CFLOWDET.CFStatus = "P")  ~
 OR   (LI_SHOW = 1 AND CFLOWDET.CFToBe = "P") ~
 OR   (LI_SHOW = 2 AND CFLOWDET.CFToBe = "S") ~
 OR   (LI_SHOW = 3 AND CFLOWDET.CFStatus = "I") ~
 OR   (LI_SHOW = 4 AND CFLOWDET.CFStatus = "C"))  ~
 AND ((CFLOWDET.Drawee = LI_PIN AND LI_PIN <> 0) OR (LI_PIN = 0))  ~
 AND CFLOWDET.CFMode = "K" NO-LOCK, ~
      EACH CFLOWTRN OF CFLOWDET ~
      WHERE CFLOWTRN.BankPINSeq = LI_ACCNO OR LI_ACCNO = 0 OR LI_PIN = 0 NO-LOCK, ~
      EACH CURRENCY OF CFLOWDET NO-LOCK.
&Scoped-define TABLES-IN-QUERY-JOURNAL-BRW CFLOWDET CFLOWTRN CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-JOURNAL-BRW CFLOWDET
&Scoped-define SECOND-TABLE-IN-QUERY-JOURNAL-BRW CFLOWTRN
&Scoped-define THIRD-TABLE-IN-QUERY-JOURNAL-BRW CURRENCY


/* Definitions for BROWSE VOID-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-VOID-BRW ~
(STRING(OGCHK.PIN) + "-" + STRING(OGCHK.PIN_Seq,"99")) ~
(PERSONS.FirstName + " / " + ACCOUNTS.Acc_Name) OGCHK.CheckNo ~
OGCHK.CheckDate OGCHK.User_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-VOID-BRW 
&Scoped-define QUERY-STRING-VOID-BRW FOR EACH OGCHK ~
      WHERE OGCHK.RecType = "4"  ~
AND ((OGCHK.PIN = LI_PIN AND LI_PIN <> 0) OR (LI_PIN = 0))  ~
AND ((OGCHK.PIN_Seq = LI_ACCNO AND LI_ACCNO <> 0) OR (LI_ACCNO = 0))  NO-LOCK, ~
      EACH PERSONS OF OGCHK NO-LOCK, ~
      EACH ACCOUNTS OF OGCHK NO-LOCK
&Scoped-define OPEN-QUERY-VOID-BRW OPEN QUERY VOID-BRW FOR EACH OGCHK ~
      WHERE OGCHK.RecType = "4"  ~
AND ((OGCHK.PIN = LI_PIN AND LI_PIN <> 0) OR (LI_PIN = 0))  ~
AND ((OGCHK.PIN_Seq = LI_ACCNO AND LI_ACCNO <> 0) OR (LI_ACCNO = 0))  NO-LOCK, ~
      EACH PERSONS OF OGCHK NO-LOCK, ~
      EACH ACCOUNTS OF OGCHK NO-LOCK.
&Scoped-define TABLES-IN-QUERY-VOID-BRW OGCHK PERSONS ACCOUNTS
&Scoped-define FIRST-TABLE-IN-QUERY-VOID-BRW OGCHK
&Scoped-define SECOND-TABLE-IN-QUERY-VOID-BRW PERSONS
&Scoped-define THIRD-TABLE-IN-QUERY-VOID-BRW ACCOUNTS


/* Definitions for FRAME ISSUE-CHECKS                                   */
&Scoped-define FIELDS-IN-QUERY-ISSUE-CHECKS BANKAC.PIN BANKAC.PIN_Seq ~
BANKAC.CheckBooks BANKAC.BankAccNo 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ISSUE-CHECKS BANKAC.CheckBooks 
&Scoped-define ENABLED-TABLES-IN-QUERY-ISSUE-CHECKS BANKAC
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-ISSUE-CHECKS BANKAC
&Scoped-define QUERY-STRING-ISSUE-CHECKS FOR EACH BANKAC SHARE-LOCK
&Scoped-define OPEN-QUERY-ISSUE-CHECKS OPEN QUERY ISSUE-CHECKS FOR EACH BANKAC SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-ISSUE-CHECKS BANKAC
&Scoped-define FIRST-TABLE-IN-QUERY-ISSUE-CHECKS BANKAC


/* Definitions for FRAME MAIN-FRAME                                     */

/* Definitions for FRAME MODIFY-CHECK                                   */
&Scoped-define FIELDS-IN-QUERY-MODIFY-CHECK CFLOWDET.CFDocNo CFLOWDET.CFSeq ~
CFLOWDET.CheckAmt CFLOWDET.Drawer 
&Scoped-define QUERY-STRING-MODIFY-CHECK FOR EACH CFLOWDET SHARE-LOCK
&Scoped-define OPEN-QUERY-MODIFY-CHECK OPEN QUERY MODIFY-CHECK FOR EACH CFLOWDET SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MODIFY-CHECK CFLOWDET
&Scoped-define FIRST-TABLE-IN-QUERY-MODIFY-CHECK CFLOWDET


/* Definitions for FRAME Sign_Check                                     */
&Scoped-define FIELDS-IN-QUERY-Sign_Check CFLOWDET.ChkNo CFLOWDET.Drawer ~
CFLOWTRN.BankPIN CFLOWTRN.BankPINSeq 
&Scoped-define QUERY-STRING-Sign_Check FOR EACH CFLOWDET SHARE-LOCK, ~
      EACH CFLOWTRN OF CFLOWDET SHARE-LOCK, ~
      EACH USERS WHERE TRUE /* Join to CFLOWDET incomplete */ SHARE-LOCK
&Scoped-define OPEN-QUERY-Sign_Check OPEN QUERY Sign_Check FOR EACH CFLOWDET SHARE-LOCK, ~
      EACH CFLOWTRN OF CFLOWDET SHARE-LOCK, ~
      EACH USERS WHERE TRUE /* Join to CFLOWDET incomplete */ SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Sign_Check CFLOWDET CFLOWTRN USERS
&Scoped-define FIRST-TABLE-IN-QUERY-Sign_Check CFLOWDET
&Scoped-define SECOND-TABLE-IN-QUERY-Sign_Check CFLOWTRN
&Scoped-define THIRD-TABLE-IN-QUERY-Sign_Check USERS


/* Definitions for FRAME VOID-CHECK                                     */
&Scoped-define FIELDS-IN-QUERY-VOID-CHECK BANKAC.BankAccNo ~
BANKAC.CheckBooks 
&Scoped-define ENABLED-FIELDS-IN-QUERY-VOID-CHECK BANKAC.CheckBooks 
&Scoped-define ENABLED-TABLES-IN-QUERY-VOID-CHECK BANKAC
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-VOID-CHECK BANKAC
&Scoped-define QUERY-STRING-VOID-CHECK FOR EACH BANKAC SHARE-LOCK
&Scoped-define OPEN-QUERY-VOID-CHECK OPEN QUERY VOID-CHECK FOR EACH BANKAC SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-VOID-CHECK BANKAC
&Scoped-define FIRST-TABLE-IN-QUERY-VOID-CHECK BANKAC


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS BANKAC.CheckBooks 
&Scoped-define ENABLED-TABLES BANKAC
&Scoped-define FIRST-ENABLED-TABLE BANKAC
&Scoped-Define ENABLED-OBJECTS B_OK_ISSUE B_Cancel_ISSUE 
&Scoped-Define DISPLAYED-FIELDS BANKAC.PIN BANKAC.PIN_Seq BANKAC.CheckBooks ~
BANKAC.BankAccNo 
&Scoped-define DISPLAYED-TABLES BANKAC
&Scoped-define FIRST-DISPLAYED-TABLE BANKAC
&Scoped-Define DISPLAYED-OBJECTS LI_STARTCHKNO LI_CESSNO LI_TOTNBRCHK ~
LI_REMNBRCHK 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-JOURNAL-BRW 
       MENU-ITEM m_SetBank      LABEL "Set Bank"      
       MENU-ITEM m_SetBankAccount LABEL "Set Bank Account"
       MENU-ITEM m_AllBankAccounts LABEL "All Bank Accounts"
       MENU-ITEM m_ViewAllChecks LABEL "View All Checks".


/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel_ISSUE 
     LABEL "Cancel":L 
     SIZE 22.8 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_OK_ISSUE 
     LABEL "Issue Checks":L 
     SIZE 22.8 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE VARIABLE LC_Name_bk AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 76.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_CESSNO AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Cession Number" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_REMNBRCHK AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Remaining Number of Checks" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_STARTCHKNO AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Starting Check Number" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18 BY 1.1
     BGCOLOR 15 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_TOTNBRCHK AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Total Number of Checks" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 107.8 BY 1.86.

DEFINE BUTTON Bn_Delivered 
     LABEL "Delivered To..." 
     SIZE 20 BY 1.24
     FONT 4.

DEFINE BUTTON B_CANCEL_CHK 
     LABEL "Cancel Check":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_CheckDetails 
     LABEL "Print Check Details" 
     SIZE 24.6 BY 1.14
     FONT 4.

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
     LABEL "A/c D&ocument":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_ISSU-1 
     LABEL "Issue One Check":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_ISSU_ALL 
     LABEL "Issue All Checks":L 
     SIZE 20 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_MODI_CHK 
     LABEL "Modify Check":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_PRNT_CHKS 
     LABEL "Print Checks":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_RVAC_DOC 
     LABEL "Reversed A/C Doc.":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_RVRSE_CHK 
     LABEL "Reverse Check":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_SettlementDetails 
     LABEL "Settlement &Details":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_SIGN_DOC 
     LABEL "Issuing A/C Doc.":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_SIGN_ONE 
     LABEL "Sign Selected Check":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_VOIDCHK 
     LABEL "Add Void Check":L 
     SIZE 22.4 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 84 BY 3.05
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ACstat AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 37.8 BY 1.05
     BGCOLOR 7 FGCOLOR 12 FONT 1 NO-UNDO.

DEFINE VARIABLE LC_Cashier AS CHARACTER FORMAT " X(256)":U 
     LABEL "Cashier" 
      VIEW-AS TEXT 
     SIZE 30 BY .62
     BGCOLOR 14 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FullName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 64.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PrintStatus AS CHARACTER FORMAT "X(256)":U INITIAL "Printing Session is Pending" 
     VIEW-AS FILL-IN 
     SIZE 37.8 BY 1.1
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " XXXX":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 8.2 BY .62
     BGCOLOR 14 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_CashBal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DR":U INITIAL 0 
     LABEL "a/c Bal/WWWW" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Accno AS INTEGER FORMAT "99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 4.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "&Bank A/C" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Show AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "To Issue ", 0,
"To Print ", 1,
"To Sign ", 2,
"Issued ", 3,
"Cancelled ", 4,
"Void ", 5
     SIZE 14.8 BY 4.67 TOOLTIP "Select what to List"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 39 BY 3
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 99.4 BY 5.33
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 99.4 BY 2.81
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 24 BY 8.24
     FGCOLOR 4 .

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 22.2 BY 5.33.

DEFINE VARIABLE SEL-CurList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13.4 BY 4.67
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE BUTTON B_Cancel_MODCHK 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_OK_MODCHK 
     LABEL "Save":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE VARIABLE LC_bkACstat AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 42.2 BY 1.05 TOOLTIP "Bank a/c Status"
     BGCOLOR 7 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_bkName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 66.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_curdes AS CHARACTER FORMAT "X(5)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_bkBal AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99< DR":U INITIAL 0 
     LABEL "A/C Bal./WWWW" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.4 BY 1.05 TOOLTIP "Bank a/c Balance"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_bkAccno AS INTEGER FORMAT "99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_bkpin AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Bank A/C no." 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_nmbrofchk AS INTEGER FORMAT ">>,>>>,>>>":U INITIAL 0 
     LABEL "Number of Checks" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL   
     SIZE 100.8 BY 1.86.

DEFINE BUTTON Bn_Signedby 
     LABEL "Signed by: Single Signature" 
     SIZE 62.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Signedby2 
     LABEL "Signed by: Joint Signatures" 
     SIZE 62.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Cancel_SIGN 
     LABEL "Not Signed":L 
     SIZE 40 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_OK_SIGN DEFAULT 
     LABEL "Signed":L 
     SIZE 40 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE VARIABLE LC_SIGN_1 AS CHARACTER FORMAT "X(10)":U 
     LABEL "First" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SIGN_2 AS CHARACTER FORMAT "X(10)":U 
     LABEL "Second" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserName1 AS CHARACTER FORMAT "X(30)" 
     VIEW-AS FILL-IN 
     SIZE 40 BY 1.05 TOOLTIP "1st Signature"
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserName2 AS CHARACTER FORMAT "X(30)" 
     VIEW-AS FILL-IN 
     SIZE 40 BY 1.05 TOOLTIP "2nd Signature"
     BGCOLOR 9 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_CHKAMT AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Check Amount" 
     VIEW-AS FILL-IN 
     SIZE 29.4 BY 1.1
     BGCOLOR 15 FGCOLOR 4 FONT 23.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 93 BY 3.43.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 111.8 BY 12.43.

DEFINE BUTTON B_Cancel_VOID 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 FONT 23.

DEFINE BUTTON B_OK_VOID 
     LABEL "Save":L 
     SIZE 14 BY 1.14 TOOLTIP "Confirm Void Check"
     BGCOLOR 8 FONT 23.

DEFINE VARIABLE LI_VbkAccno AS INTEGER FORMAT "99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_VbkPIN AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "&Bank A/C no." 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_voidchkno AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Void Check Number" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 101.4 BY 1.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY JOURNAL-BRW FOR 
      CFLOWDET, 
      CFLOWTRN, 
      CURRENCY SCROLLING.

DEFINE QUERY VOID-BRW FOR 
      OGCHK, 
      PERSONS, 
      ACCOUNTS SCROLLING.

DEFINE QUERY ISSUE-CHECKS FOR 
      BANKAC SCROLLING.

DEFINE QUERY MODIFY-CHECK FOR 
      CFLOWDET SCROLLING.

DEFINE QUERY Sign_Check FOR 
      CFLOWDET, 
      CFLOWTRN, 
      USERS SCROLLING.

DEFINE QUERY VOID-CHECK FOR 
      BANKAC SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE JOURNAL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS JOURNAL-BRW MAIN-WIN _STRUCTURED
  QUERY JOURNAL-BRW NO-LOCK DISPLAY
      String(CFLOWDET.CFYear,"9999") + "/" + Substr(String (CFLOWDET.CFDocNo,"99999999999"),1,4) + "-" + Substr(String (CFLOWDET.CFDocNo,"99999999999"),5) COLUMN-LABEL "Document#" FORMAT "X(20)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      CURRENCY.Cur_Short +  " "  + Trim(String(Absolute(CFLOWDET.CheckAmt),">>>,>>>,>>>,>>9.99<")) COLUMN-LABEL "Check Amount" FORMAT "X(25)":U
      CFLOWDET.Drawer COLUMN-LABEL "Order of / Beneficiary" FORMAT "X(30)":U
            COLUMN-FONT 4
      Trim(String(CFLOWDET.Drawee,">>>>>>>9")) + "-" + String(CFLOWTRN.BankPINSeq, "99") COLUMN-LABEL "Bank A/c no" FORMAT "X(11)":U
      CFLOWDET.ChkNo FORMAT "X(9)":U
      CFLOWDET.ChkDate FORMAT "99/99/9999":U
      CFLOWDET.ValueDate COLUMN-LABEL "Value Date" FORMAT "99/99/9999":U
      CFLOWDET.ClearSession COLUMN-LABEL "Session" FORMAT ">>>>>>":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 123.4 BY 12.05
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE VOID-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS VOID-BRW MAIN-WIN _STRUCTURED
  QUERY VOID-BRW NO-LOCK DISPLAY
      (STRING(OGCHK.PIN) + "-" + STRING(OGCHK.PIN_Seq,"99")) COLUMN-LABEL "Bank A/c no" FORMAT "X(11)":U
            COLUMN-FGCOLOR 4
      (PERSONS.FirstName + " / " + ACCOUNTS.Acc_Name) COLUMN-LABEL "Bank A/c Name" FORMAT "x(69)":U
            COLUMN-FONT 4
      OGCHK.CheckNo COLUMN-LABEL "Check no." FORMAT ">>>>>>>>>>9":U
      OGCHK.CheckDate COLUMN-LABEL "Check Date" FORMAT "99/99/9999":U
      OGCHK.User_No FORMAT ">>>>>9":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 123.4 BY 15.48
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Void Checks".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ISSUE-CHECKS
     BANKAC.PIN AT ROW 1.48 COL 14 COLON-ALIGNED HELP
          "Personal Identification No."
          LABEL "Account no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     BANKAC.PIN_Seq AT ROW 1.48 COL 29.4 HELP
          "Account Sequence No." NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Name_bk AT ROW 1.48 COL 33.8 COLON-ALIGNED NO-LABEL
     BANKAC.CheckBooks AT ROW 2.71 COL 36 HELP
          "Checks Book code" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Manual Checks ", "1":U,
"Pre-Numbered Checks ", "2":U,
"Generated Checks ", "3":U
          SIZE 34.2 BY 2.81 TOOLTIP "Checkbook type"
          FGCOLOR 1 FONT 23
     LI_STARTCHKNO AT ROW 7.1 COL 33.8 COLON-ALIGNED HELP
          "Enter Starting Check Number" DEBLANK  AUTO-RETURN 
     LI_CESSNO AT ROW 7.14 COL 92.4 COLON-ALIGNED
     LI_TOTNBRCHK AT ROW 8.52 COL 33.8 COLON-ALIGNED
     LI_REMNBRCHK AT ROW 8.52 COL 92.4 COLON-ALIGNED
     BANKAC.BankAccNo AT ROW 9.86 COL 33.8 COLON-ALIGNED
          LABEL "Bank A/c No" FORMAT "X(22)"
          VIEW-AS FILL-IN 
          SIZE 76.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_ISSUE AT ROW 13.05 COL 8 HELP
          "OK & Exit"
     B_Cancel_ISSUE AT ROW 13.05 COL 89.8 HELP
          "Cancel & Exit"
     "Note: This operation will simply Assign Check Nos." VIEW-AS TEXT
          SIZE 47.8 BY .67 AT ROW 13.29 COL 35.8
          FGCOLOR 4 FONT 4
     RECT-3 AT ROW 12.71 COL 6.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3.8 ROW 9.24
         SCROLLABLE SIZE 120.2 BY 15.14
         FONT 8
         TITLE "Issue Checks":L.

DEFINE FRAME MODIFY-CHECK
     LI_bkpin AT ROW 7.19 COL 15 COLON-ALIGNED HELP
          "Enter Bank PIN" DEBLANK  AUTO-RETURN 
     LI_bkAccno AT ROW 7.19 COL 30.6 HELP
          "Enter Your A/C number at the Bank" NO-LABEL DEBLANK  AUTO-RETURN 
     B_OK_MODCHK AT ROW 12.95 COL 5 HELP
          "OK & Exit"
     B_Cancel_MODCHK AT ROW 12.95 COL 87.4 HELP
          "Cancel & Exit"
     CFLOWDET.CFDocNo AT ROW 1.24 COL 18 COLON-ALIGNED
          LABEL "Document" FORMAT ">>>>>>>>>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CFLOWDET.CFSeq AT ROW 1.24 COL 39.8 NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CFLOWDET.CheckAmt AT ROW 1.24 COL 53.6
          LABEL "Check Amount"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_curdes AT ROW 1.24 COL 94 HELP
          "Currency Description" NO-LABEL
     CFLOWDET.Drawer AT ROW 2.62 COL 6.6
          LABEL "Beneficiary"
          VIEW-AS FILL-IN NATIVE 
          SIZE 82.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_Editor AT ROW 3.95 COL 2.2 HELP
          "A/c Document Description" NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 100.6 BY 2.86
          BGCOLOR 3 FGCOLOR 14 FONT 4
     LC_bkName AT ROW 7.19 COL 34 COLON-ALIGNED NO-LABEL
     LI_nmbrofchk AT ROW 8.48 COL 86.8 COLON-ALIGNED HELP
          "Number of Checks" AUTO-RETURN 
     BANKAC.CheckBooks AT ROW 8.81 COL 4 HELP
          "Checks Book code" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Manual Checks ", "1":U,
"Pre-Numbered Checks ", "2":U,
"Generated Checks ", "3":U
          SIZE 34.8 BY 3.14 TOOLTIP "Checkbook type"
          FGCOLOR 1 FONT 23
     LD_bkBal AT ROW 9.91 COL 74.2 COLON-ALIGNED
     LC_bkACstat AT ROW 11.14 COL 58.8 COLON-ALIGNED NO-LABEL
     RECT-4 AT ROW 12.62 COL 2.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 12.2 ROW 8.95
         SCROLLABLE SIZE 104 BY 14.71
         FONT 8
         TITLE "Modify Check":L.

DEFINE FRAME MAIN-FRAME
     B_Find AT ROW 1.29 COL 102.4 HELP
          "Query on Accepted Checks"
     B_Reports AT ROW 1.29 COL 108.8 HELP
          "Reporting"
     B_Help AT ROW 1.29 COL 114 HELP
          "Help"
     B_Done AT ROW 1.29 COL 119.4 HELP
          "Exit Process"
     SEL-CurList AT ROW 1.81 COL 44 HELP
          "Available Cash Currencies" NO-LABEL
     LI_Show AT ROW 1.95 COL 81.4 HELP
          "Show Checks by Status" NO-LABEL
     B_GLDoc AT ROW 2.62 COL 102.6 HELP
          "Show Accounting Document"
     B_VOIDCHK AT ROW 2.62 COL 102.6 HELP
          "Add Void Check"
     STATIONS.AcceptCash AT ROW 2.95 COL 59.6
          VIEW-AS TOGGLE-BOX
          SIZE 17.6 BY .71
          FGCOLOR 4 FONT 4
     STATIONS.PayCash AT ROW 3.95 COL 59.6
          VIEW-AS TOGGLE-BOX
          SIZE 14.4 BY .71
          FGCOLOR 4 FONT 4
     B_SettlementDetails AT ROW 3.95 COL 102.6 HELP
          "Show Settlement Details"
     B_CheckDetails AT ROW 4.05 COL 3.6 HELP
          "Print Check Details"
     STATIONS.AccountSettle AT ROW 4.81 COL 59.6
          LABEL "Current a/c"
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .71 TOOLTIP "Current a/c Settlement"
          FGCOLOR 4 FONT 4
     B_SIGN_DOC AT ROW 5.29 COL 102.6 HELP
          "Issuing A/C Document"
     B_CANCEL_CHK AT ROW 5.29 COL 102.6 HELP
          "Cancel Check and A/C Operation"
     B_RVAC_DOC AT ROW 5.29 COL 102.6 HELP
          "Reversed A/C Document"
     STATIONS.CheckPayment AT ROW 5.76 COL 59.6
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .71
          FGCOLOR 4 FONT 4
     B_RVRSE_CHK AT ROW 6.67 COL 102.6 HELP
          "Reverse Check to not issued and consider check no. as void"
     B_MODI_CHK AT ROW 6.67 COL 102.6 HELP
          "Modify Check Bank A/C no."
     LI_PIN AT ROW 6.91 COL 14.4 COLON-ALIGNED HELP
          "Enter Bank PIN" DEBLANK  AUTO-RETURN 
     LI_Accno AT ROW 6.91 COL 30 HELP
          "Enter Your A/C number at the Bank" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_FullName AT ROW 6.91 COL 33.8 COLON-ALIGNED NO-LABEL
     Bn_Delivered AT ROW 8 COL 57.6 HELP
          "Check Delivery"
     B_ISSU_ALL AT ROW 8 COL 80.2 HELP
          "Issue All Checks"
     B_ISSU-1 AT ROW 8 COL 102.6 HELP
          "Issue One Check"
     B_SIGN_ONE AT ROW 8 COL 102.6 HELP
          "Sign Selected Check"
     B_PRNT_CHKS AT ROW 8 COL 102.6 HELP
          "Print Checks"
     LC_PrintStatus AT ROW 8.14 COL 14.6 COLON-ALIGNED NO-LABEL
     VOID-BRW AT ROW 9.57 COL 124.6 RIGHT-ALIGNED HELP
          "Void Checks Journal"
     JOURNAL-BRW AT ROW 9.57 COL 124.6 RIGHT-ALIGNED HELP
          "Checks Journal"
     LC_Editor AT ROW 21.76 COL 2.2 HELP
          "A/c Document Description" NO-LABEL
     LD_CashBal AT ROW 22.14 COL 103 COLON-ALIGNED
     LC_ACstat AT ROW 23.48 COL 85.4 COLON-ALIGNED NO-LABEL
     LC_Station AT ROW 1.76 COL 11.4 COLON-ALIGNED
     STATIONS.CashName AT ROW 2.48 COL 11.4 COLON-ALIGNED
          LABEL "Name" FORMAT " X(16)"
           VIEW-AS TEXT 
          SIZE 30 BY .62
          BGCOLOR 14 FGCOLOR 9 FONT 4
     LC_Cashier AT ROW 3.19 COL 11.4 COLON-ALIGNED
     " View Checks" VIEW-AS TEXT
          SIZE 14.4 BY .62 AT ROW 1.1 COL 81
          FONT 4
     " Currencies" VIEW-AS TEXT
          SIZE 11.4 BY .62 AT ROW 1.1 COL 44.2
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.4 BY 24.14
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-98 AT ROW 1.43 COL 79.4
     RECT-5 AT ROW 1.43 COL 2.2
     RECT-6 AT ROW 6.67 COL 2.2
     RECT-7 AT ROW 1.19 COL 101.8
     RECT-16 AT ROW 21.76 COL 86.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.4 BY 24.14
         FONT 8.

DEFINE FRAME VOID-CHECK
     LI_VbkPIN AT ROW 1.48 COL 15 COLON-ALIGNED HELP
          "Enter Bank PIN" DEBLANK  AUTO-RETURN 
     LI_VbkAccno AT ROW 1.48 COL 30.4 HELP
          "Enter Your A/C number at the Bank" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_voidchkno AT ROW 6.05 COL 28.4 COLON-ALIGNED HELP
          "Enter Void Check Number" DEBLANK  AUTO-RETURN 
     LI_REMNBRCHK AT ROW 6.05 COL 88 COLON-ALIGNED
          LABEL "Remaining Number of Checks" FORMAT ">>,>>>,>>>":U
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     BANKAC.BankAccNo AT ROW 7.19 COL 28.4 COLON-ALIGNED
          LABEL "Bank A/c No" FORMAT "X(22)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 49.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     B_OK_VOID AT ROW 8.67 COL 4.2 HELP
          "OK & Exit"
     B_Cancel_VOID AT ROW 8.67 COL 89 HELP
          "Cancel & Exit"
     BANKAC.CheckBooks AT ROW 2.57 COL 36.8 HELP
          "Checks Book code" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Manual Checks ", "1":U,
"Pre-Numbered Checks ", "2":U,
"Generated Checks ", "3":U
          SIZE 36.2 BY 2.81 TOOLTIP "Checkbook type"
          FGCOLOR 1 FONT 23
     LC_bkName AT ROW 1.48 COL 34.6 COLON-ALIGNED NO-LABEL FORMAT "X(256)":U
          VIEW-AS FILL-IN NATIVE 
          SIZE 67.2 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     RECT-8 AT ROW 8.33 COL 3
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 11.8 ROW 9.52
         SCROLLABLE SIZE 105 BY 10.67
         FONT 8
         TITLE "Adding a New Void Check":L.

DEFINE FRAME Sign_Check
     Bn_Signedby AT ROW 1.52 COL 4.2
     CFLOWDET.ChkNo AT ROW 2.19 COL 87.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 23 BY 1.1
          BGCOLOR 9 FGCOLOR 14 FONT 23
     Bn_Signedby2 AT ROW 2.86 COL 4.2
     LI_CHKAMT AT ROW 4 COL 51.4
     LC_curdes AT ROW 4 COL 111.2 RIGHT-ALIGNED HELP
          "Currency Description" NO-LABEL FORMAT "X(5)":U
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1.1
          BGCOLOR 15 FGCOLOR 4 FONT 23
     CFLOWDET.Drawer AT ROW 5.43 COL 111.4 RIGHT-ALIGNED
          LABEL "Beneficiary"
          VIEW-AS FILL-IN 
          SIZE 91.2 BY 1.1
          BGCOLOR 3 FGCOLOR 15 FONT 4
     CFLOWTRN.BankPIN AT ROW 6.81 COL 33 RIGHT-ALIGNED
          LABEL "Bank a/c no."
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 15 FONT 8
     CFLOWTRN.BankPINSeq AT ROW 6.81 COL 34.4 NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 5 BY 1.05
          BGCOLOR 7 FGCOLOR 15 FONT 8
     LC_bkName AT ROW 6.81 COL 111.2 RIGHT-ALIGNED NO-LABEL FORMAT "X(256)":U
          VIEW-AS FILL-IN 
          SIZE 72 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LC_SIGN_1 AT ROW 9.29 COL 55.8 RIGHT-ALIGNED HELP
          "User ID signing as 1st Signature" DEBLANK  AUTO-RETURN 
     LC_SIGN_2 AT ROW 9.29 COL 97.8 RIGHT-ALIGNED HELP
          "User ID signing as 1st Signature" DEBLANK  AUTO-RETURN 
     LC_UserName1 AT ROW 10.57 COL 69.2 RIGHT-ALIGNED HELP
          "User's Full Name" NO-LABEL
     LC_UserName2 AT ROW 10.57 COL 111.2 RIGHT-ALIGNED HELP
          "User's Full Name" NO-LABEL
     B_Cancel_SIGN AT ROW 12.33 COL 4.2 HELP
          "Cancel & Exit"
     B_OK_SIGN AT ROW 12.33 COL 72.2 HELP
          "OK & Exit"
     " Signed by" VIEW-AS TEXT
          SIZE 14.2 BY .95 AT ROW 8.05 COL 22.8
          FONT 23
     RECT-73 AT ROW 8.48 COL 21
     RECT-9 AT ROW 1.33 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 6 ROW 9.48
         SIZE 114.6 BY 14.05
         FONT 8
         TITLE "Check Signature".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-BANKAC B "?" ? ims BANKAC
      TABLE: T-COMFILE T "?" NO-UNDO ims COMFILE
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Checks Issuing"
         COLUMN             = 22.8
         ROW                = 6.95
         HEIGHT             = 24.19
         WIDTH              = 125.4
         MAX-HEIGHT         = 28.71
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 28.71
         VIRTUAL-WIDTH      = 160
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
/* SETTINGS FOR FRAME ISSUE-CHECKS
   NOT-VISIBLE FRAME-NAME                                               */
ASSIGN 
       FRAME ISSUE-CHECKS:HIDDEN           = TRUE
       FRAME ISSUE-CHECKS:HEIGHT           = 15.14
       FRAME ISSUE-CHECKS:WIDTH            = 120.2.

/* SETTINGS FOR FILL-IN BANKAC.BankAccNo IN FRAME ISSUE-CHECKS
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RADIO-SET BANKAC.CheckBooks IN FRAME ISSUE-CHECKS
   EXP-HELP                                                             */
/* SETTINGS FOR FILL-IN LC_Name_bk IN FRAME ISSUE-CHECKS
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Name_bk:HIDDEN IN FRAME ISSUE-CHECKS           = TRUE.

/* SETTINGS FOR FILL-IN LI_CESSNO IN FRAME ISSUE-CHECKS
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_REMNBRCHK IN FRAME ISSUE-CHECKS
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_STARTCHKNO IN FRAME ISSUE-CHECKS
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_TOTNBRCHK IN FRAME ISSUE-CHECKS
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN BANKAC.PIN IN FRAME ISSUE-CHECKS
   NO-ENABLE EXP-LABEL EXP-HELP                                         */
/* SETTINGS FOR FILL-IN BANKAC.PIN_Seq IN FRAME ISSUE-CHECKS
   NO-ENABLE ALIGN-L EXP-LABEL EXP-HELP                                 */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ISSUE-CHECKS
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB VOID-BRW LC_PrintStatus MAIN-FRAME */
/* BROWSE-TAB JOURNAL-BRW VOID-BRW MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX STATIONS.AccountSettle IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR BUTTON Bn_Delivered IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Delivered:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_CANCEL_CHK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_CheckDetails IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Find:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CHKACC-HELP".

/* SETTINGS FOR BUTTON B_GLDoc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CHKISSU-FORM".

/* SETTINGS FOR BUTTON B_ISSU-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_ISSU_ALL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_MODI_CHK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_PRNT_CHKS IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_RVAC_DOC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_RVRSE_CHK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SettlementDetails IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SIGN_DOC IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SIGN_ONE IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_VOIDCHK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN STATIONS.CashName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR BROWSE JOURNAL-BRW IN FRAME MAIN-FRAME
   ALIGN-R                                                              */
ASSIGN 
       JOURNAL-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
       JOURNAL-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-JOURNAL-BRW:HANDLE
       JOURNAL-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3.

/* SETTINGS FOR FILL-IN LC_ACstat IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Cashier IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Editor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_FullName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PrintStatus IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_PrintStatus:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CashBal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_CashBal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Accno IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR RADIO-SET LI_Show IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE VOID-BRW IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-R                                                    */
ASSIGN 
       VOID-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR FRAME MODIFY-CHECK
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MODIFY-CHECK:HIDDEN           = TRUE
       FRAME MODIFY-CHECK:HEIGHT           = 14.71
       FRAME MODIFY-CHECK:WIDTH            = 104.01
       FRAME MODIFY-CHECK:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN CFLOWDET.CFDocNo IN FRAME MODIFY-CHECK
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN CFLOWDET.CFSeq IN FRAME MODIFY-CHECK
   NO-ENABLE ALIGN-L EXP-LABEL                                          */
/* SETTINGS FOR FILL-IN CFLOWDET.CheckAmt IN FRAME MODIFY-CHECK
   NO-ENABLE ALIGN-L EXP-LABEL                                          */
/* SETTINGS FOR RADIO-SET BANKAC.CheckBooks IN FRAME MODIFY-CHECK
   EXP-HELP                                                             */
/* SETTINGS FOR FILL-IN CFLOWDET.Drawer IN FRAME MODIFY-CHECK
   NO-ENABLE ALIGN-L EXP-LABEL                                          */
/* SETTINGS FOR FILL-IN LC_bkACstat IN FRAME MODIFY-CHECK
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_bkName IN FRAME MODIFY-CHECK
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_bkName:HIDDEN IN FRAME MODIFY-CHECK           = TRUE.

/* SETTINGS FOR FILL-IN LC_curdes IN FRAME MODIFY-CHECK
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       LC_Editor:READ-ONLY IN FRAME MODIFY-CHECK        = TRUE.

/* SETTINGS FOR FILL-IN LD_bkBal IN FRAME MODIFY-CHECK
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_bkAccno IN FRAME MODIFY-CHECK
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN LI_nmbrofchk IN FRAME MODIFY-CHECK
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MODIFY-CHECK
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME Sign_Check
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME Sign_Check:HIDDEN           = TRUE
       FRAME Sign_Check:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN CFLOWTRN.BankPIN IN FRAME Sign_Check
   NO-ENABLE ALIGN-R EXP-LABEL                                          */
/* SETTINGS FOR FILL-IN CFLOWTRN.BankPINSeq IN FRAME Sign_Check
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN CFLOWDET.ChkNo IN FRAME Sign_Check
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CFLOWDET.Drawer IN FRAME Sign_Check
   NO-ENABLE ALIGN-R EXP-LABEL                                          */
/* SETTINGS FOR FILL-IN LC_bkName IN FRAME Sign_Check
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN LC_curdes IN FRAME Sign_Check
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN LC_SIGN_1 IN FRAME Sign_Check
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LC_SIGN_2 IN FRAME Sign_Check
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN LC_UserName1 IN FRAME Sign_Check
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN LC_UserName2 IN FRAME Sign_Check
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN LI_CHKAMT IN FRAME Sign_Check
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME Sign_Check
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Sign_Check
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME VOID-CHECK
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME VOID-CHECK:HIDDEN           = TRUE
       FRAME VOID-CHECK:HEIGHT           = 10.67
       FRAME VOID-CHECK:WIDTH            = 105
       FRAME VOID-CHECK:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN BANKAC.BankAccNo IN FRAME VOID-CHECK
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RADIO-SET BANKAC.CheckBooks IN FRAME VOID-CHECK
   EXP-HELP                                                             */
/* SETTINGS FOR FILL-IN LC_bkName IN FRAME VOID-CHECK
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_bkName:HIDDEN IN FRAME VOID-CHECK           = TRUE.

/* SETTINGS FOR FILL-IN LI_REMNBRCHK IN FRAME VOID-CHECK
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_VbkAccno IN FRAME VOID-CHECK
   ALIGN-L                                                              */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME VOID-CHECK
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ISSUE-CHECKS
/* Query rebuild information for FRAME ISSUE-CHECKS
     _TblList          = "ims.BANKAC"
     _Query            is NOT OPENED
*/  /* FRAME ISSUE-CHECKS */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE JOURNAL-BRW
/* Query rebuild information for BROWSE JOURNAL-BRW
     _TblList          = "ims.CFLOWDET,ims.CFLOWTRN OF ims.CFLOWDET,ims.CURRENCY OF ims.CFLOWDET"
     _Options          = "NO-LOCK"
     _Where[1]         = "CFLOWDET.BankNo = 0
 AND CFLOWDET.Cur_Code >= LC_fromCur
 AND CFLOWDET.Cur_Code <= LC_toCur 
 AND ((LI_SHOW = 0 AND CFLOWDET.ClearSession = 0 AND CFLOWDET.CFStatus = ""P"") 
 OR   (LI_SHOW = 1 AND CFLOWDET.CFToBe = ""P"")
 OR   (LI_SHOW = 2 AND CFLOWDET.CFToBe = ""S"")
 OR   (LI_SHOW = 3 AND CFLOWDET.CFStatus = ""I"")
 OR   (LI_SHOW = 4 AND CFLOWDET.CFStatus = ""C"")) 
 AND ((CFLOWDET.Drawee = LI_PIN AND LI_PIN <> 0) OR (LI_PIN = 0)) 
 AND CFLOWDET.CFMode = ""K"""
     _Where[2]         = "CFLOWTRN.BankPINSeq = LI_ACCNO OR LI_ACCNO = 0 OR LI_PIN = 0"
     _JoinCode[3]      = "BANKAC.PIN = CFLOWTRN.BankPIN AND BANKAC.PIN_Seq = CFLOWTRN.BankPINSeq"
     _FldNameList[1]   > "_<CALC>"
"String(CFLOWDET.CFYear,""9999"") + ""/"" + Substr(String (CFLOWDET.CFDocNo,""99999999999""),1,4) + ""-"" + Substr(String (CFLOWDET.CFDocNo,""99999999999""),5)" "Document#" "X(20)" ? 15 4 ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > "_<CALC>"
"CURRENCY.Cur_Short +  "" ""  + Trim(String(Absolute(CFLOWDET.CheckAmt),"">>>,>>>,>>>,>>9.99<""))" "Check Amount" "X(25)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[3]   > ims.CFLOWDET.Drawer
"CFLOWDET.Drawer" "Order of / Beneficiary" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[4]   > "_<CALC>"
"Trim(String(CFLOWDET.Drawee,"">>>>>>>9"")) + ""-"" + String(CFLOWTRN.BankPINSeq, ""99"")" "Bank A/c no" "X(11)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[5]   > ims.CFLOWDET.ChkNo
"CFLOWDET.ChkNo" ? "X(9)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[6]   = ims.CFLOWDET.ChkDate
     _FldNameList[7]   > ims.CFLOWDET.ValueDate
"CFLOWDET.ValueDate" "Value Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[8]   > ims.CFLOWDET.ClearSession
"CFLOWDET.ClearSession" "Session" ">>>>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is NOT OPENED
*/  /* BROWSE JOURNAL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MODIFY-CHECK
/* Query rebuild information for FRAME MODIFY-CHECK
     _TblList          = "ims.CFLOWDET"
     _Query            is NOT OPENED
*/  /* FRAME MODIFY-CHECK */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME Sign_Check
/* Query rebuild information for FRAME Sign_Check
     _TblList          = "ims.CFLOWDET,ims.CFLOWTRN OF ims.CFLOWDET,ims.USERS WHERE ims.CFLOWDET ..."
     _Query            is NOT OPENED
*/  /* FRAME Sign_Check */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE VOID-BRW
/* Query rebuild information for BROWSE VOID-BRW
     _TblList          = "ims.OGCHK,ims.PERSONS OF ims.OGCHK,ims.ACCOUNTS OF ims.OGCHK"
     _Options          = "NO-LOCK"
     _Where[1]         = "OGCHK.RecType = ""4"" 
AND ((OGCHK.PIN = LI_PIN AND LI_PIN <> 0) OR (LI_PIN = 0)) 
AND ((OGCHK.PIN_Seq = LI_ACCNO AND LI_ACCNO <> 0) OR (LI_ACCNO = 0)) "
     _FldNameList[1]   > "_<CALC>"
"(STRING(OGCHK.PIN) + ""-"" + STRING(OGCHK.PIN_Seq,""99""))" "Bank A/c no" "X(11)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > "_<CALC>"
"(PERSONS.FirstName + "" / "" + ACCOUNTS.Acc_Name)" "Bank A/c Name" "x(69)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[3]   > ims.OGCHK.CheckNo
"OGCHK.CheckNo" "Check no." ">>>>>>>>>>9" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[4]   > ims.OGCHK.CheckDate
"OGCHK.CheckDate" "Check Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[5]   = ims.OGCHK.User_No
     _Query            is NOT OPENED
*/  /* BROWSE VOID-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME VOID-CHECK
/* Query rebuild information for FRAME VOID-CHECK
     _TblList          = "ims.BANKAC"
     _Query            is NOT OPENED
*/  /* FRAME VOID-CHECK */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME ISSUE-CHECKS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ISSUE-CHECKS MAIN-WIN
ON END-ERROR OF FRAME ISSUE-CHECKS /* Issue Checks */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
         FRAME VOID-CHECK:VISIBLE = NO
         FRAME MODIFY-CHECK:VISIBLE = NO
         FRAME ISSUE-CHECKS:VISIBLE = NO
         LI_SHOW = 0.
    APPLY "VALUE-CHANGED" TO LI_SHOW.
    APPLY "VALUE-CHANGED" TO JOURNAL-BRW.    */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MODIFY-CHECK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MODIFY-CHECK MAIN-WIN
ON END-ERROR OF FRAME MODIFY-CHECK /* Modify Check */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Sign_Check
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Sign_Check MAIN-WIN
ON END-ERROR OF FRAME Sign_Check /* Check Signature */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME VOID-CHECK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL VOID-CHECK MAIN-WIN
ON END-ERROR OF FRAME VOID-CHECK /* Adding a New Void Check */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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


&Scoped-define SELF-NAME Bn_Delivered
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Delivered MAIN-WIN
ON CHOOSE OF Bn_Delivered IN FRAME MAIN-FRAME /* Delivered To... */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN DeliveredTo.
   APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Sign_Check
&Scoped-define SELF-NAME Bn_Signedby
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Signedby MAIN-WIN
ON CHOOSE OF Bn_Signedby IN FRAME Sign_Check /* Signed by: Single Signature */
DO:
   ASSIGN LC_SIGN_1 = LC_DefSign1
          LC_SIGN_2 = "".
   DISPLAY LC_SIGN_1
           LC_SIGN_2
      WITH FRAME Sign_Check.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Signedby2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Signedby2 MAIN-WIN
ON CHOOSE OF Bn_Signedby2 IN FRAME Sign_Check /* Signed by: Joint Signatures */
DO:
   ASSIGN LC_SIGN_1 = LC_DefSign21
          LC_SIGN_2 = LC_DefSign22.
   DISPLAY LC_SIGN_1
           LC_SIGN_2
      WITH FRAME Sign_Check.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_CANCEL_CHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CANCEL_CHK MAIN-WIN
ON CHOOSE OF B_CANCEL_CHK IN FRAME MAIN-FRAME /* Cancel Check */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   LL_Work = no.
   IF LI_Show <> 3 THEN DO:
      MESSAGE "Sure you Want to CANCEL the Selected Check" SKIP(1)
              "  and REVERSE its Related a/c Operation?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Cancelling Check..." 
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      RUN CANCL_CHK.  
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "An Error occured while Cancelling Selected check!" SKIP(1) 
                 "OPERATION was ABORTED - Check was NOT Cancelled." 
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END. 
      RUN OpenQuery. 
   END.
   ELSE DO:
      IF MONTH(CFLOWTRN.CFDate) <> MONTH(TODAY) OR
         YEAR (CFLOWTRN.CFDate) <> YEAR (TODAY) THEN DO:
         MESSAGE "Operation is Allowed ONLY for a Check Signed in" SKIP
                 "the Current Month, which is Not the Case here." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      IF LC_CheckDocNo = "" THEN DO:
         MESSAGE "Could Not Find Check A/c Document!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      LC_Work = (IF LC_DeliveredTo = "" THEN " - and is STILL ON-HAND"
                        ELSE " - and DELIVERED to: " + CAPS(LC_DeliveredTo) ).
      MESSAGE "Sure you Want to CANCEL the Check#" CFLOWDET.ChkNo "which was:" SKIP(1)
              " - SIGNED by:" CAPS(LC_SignedBy) SKIP(1)
              LC_Work SKIP(1)
              "and REVERSE ALL its Related a/c Operation?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Cancelling a SIGNED Check..." 
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      LL_Work = no.
      IF LC_DeliveredTo <> "" THEN DO:
         MESSAGE "Did you RECOVER the Check#" CFLOWDET.ChkNo SKIP(1)
                 "From:" CAPS(LC_DeliveredTo) SKIP(1)
                 "and Do You HAVE IT ON-HAND?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Cancelling a SIGNED Check..." 
          UPDATE LL_Work.
      END.
      ELSE DO:
         MESSAGE "Do you HAVE the Check#" CFLOWDET.ChkNo "ON-HAND?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Cancelling a SIGNED Check..." 
          UPDATE LL_Work.
      END.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      RUN CANCEL-SIGNED-CHK.
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "An Error occured while Cancelling Selected Signed Check!" SKIP(1) 
                 "OPERATION was ABORTED - Check was NOT Cancelled." 
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END. 
      RUN OpenQuery. 
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ISSUE-CHECKS
&Scoped-define SELF-NAME B_Cancel_ISSUE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_ISSUE MAIN-WIN
ON CHOOSE OF B_Cancel_ISSUE IN FRAME ISSUE-CHECKS /* Cancel */
DO:
  ASSIGN FRAME MAIN-FRAME:VISIBLE = YES
         FRAME ISSUE-CHECKS:VISIBLE = NO.
  RETURN NO-APPLY.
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


&Scoped-define FRAME-NAME Sign_Check
&Scoped-define SELF-NAME B_Cancel_SIGN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_SIGN MAIN-WIN
ON CHOOSE OF B_Cancel_SIGN IN FRAME Sign_Check /* Not Signed */
DO:
  ASSIGN FRAME MAIN-FRAME:VISIBLE = YES
         FRAME Sign_Check:VISIBLE = NO.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME VOID-CHECK
&Scoped-define SELF-NAME B_Cancel_VOID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_VOID MAIN-WIN
ON CHOOSE OF B_Cancel_VOID IN FRAME VOID-CHECK /* Cancel */
DO:
  ASSIGN FRAME MAIN-FRAME:VISIBLE = YES
         FRAME VOID-CHECK:VISIBLE = NO.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_CheckDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CheckDetails MAIN-WIN
ON CHOOSE OF B_CheckDetails IN FRAME MAIN-FRAME /* Print Check Details */
DO:
   RUN PrintCKDetails.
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
   RUN help\IssChk.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> ? AND
      LC_Work <> "" THEN DO:

      FIND CFLOWDET WHERE CFLOWDET.CFYear  = INTEGER(ENTRY(1,LC_Work))
                      AND CFLOWDET.CFDocNo = INTEGER(ENTRY(2,LC_Work)) NO-LOCK NO-ERROR.
      IF AVAILABLE CFLOWDET THEN DO:
         IF CFLOWDET.ClearSession  = 0 AND CFLOWDET.CFStatus = "P" THEN LI_Show = 0.
         ELSE IF CFLOWDET.CFToBe   = "P" THEN LI_Show = 1.
         ELSE IF CFLOWDET.CFToBe   = "S" THEN LI_Show = 2.
         ELSE IF CFLOWDET.CFStatus = "I" THEN LI_Show = 3.
         ELSE IF CFLOWDET.CFStatus = "C" THEN LI_Show = 4.
         ASSIGN LI_PIN    = CFLOWDET.Drawee
                LR_RecID  = RECID(CFLOWDET)
                SEL-CurList = ENTRY(1,SEL-CurList:LIST-ITEMS)
                LC_FromCur = "01"
                LC_ToCur   = "99".
         DISPLAY SEL-CurList LI_Show LI_PIN WITH FRAME MAIN-FRAME.
         RUN JournalQuery.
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
ON CHOOSE OF B_GLDoc IN FRAME MAIN-FRAME /* A/c Document */
DO:
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), no).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
  {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ISSU-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ISSU-1 MAIN-WIN
ON CHOOSE OF B_ISSU-1 IN FRAME MAIN-FRAME /* Issue One Check */
DO:
  RUN lib\CheckTrn.p.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  RUN lib\GetPName.p (BANKAC.PIN, no, OUTPUT LC_Name_bk).
  FIND ACCOUNTS WHERE ACCOUNTS.PIN = BANKAC.PIN
              AND ACCOUNTS.PIN_Seq = BANKAC.PIN_SEQ NO-LOCK NO-ERROR.
  IF NOT AVAILABLE ACCOUNTS THEN DO:
     MESSAGE "Invalid Bank a/c Number!"  SKIP(1) VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.      
  END.
  ELSE ASSIGN LC_Name_bk = LC_Name_bk + "/" + ACCOUNTS.Acc_Name.
  
  RUN GetCheckSource.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  
  ASSIGN LI_CESSNO = BANKAC.LastSession + 1
         LI_TOTNBRCHK = 1
         LI_STARTCHKNO = 0
         LI_REMNBRCHK = B-BANKAC.NbrChecks - B-BANKAC.NbrUsed.
  IF LI_REMNBRCHK < LI_TOTNBRCHK THEN DO:
     MESSAGE "There is NO ENOUGH Checks To Print!" SKIP(1)
             "You're Printing" TRIM(STRING(LI_TOTNBRCHK,">>>,>>9")) "Checks, and" SKIP
             "the Remaining #Checks is:" TRIM(STRING(LI_RemNbrChk,">>>,>>9")) SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN FRAME MAIN-FRAME:VISIBLE = NO
         FRAME ISSUE-CHECKS:VISIBLE = YES.
  DISPLAY BANKAC.PIN BANKAC.PIN_Seq LC_Name_bk BANKAC.CheckBooks LI_CESSNO 
          LI_TOTNBRCHK LI_STARTCHKNO LI_REMNBRCHK BANKAC.BankAccNo 
     WITH FRAME ISSUE-CHECKS.
  IF BANKAC.CheckBooks = "3" THEN DO:
     ASSIGN  LI_STARTCHKNO = B-BANKAC.CheckNo.
     DISABLE LI_STARTCHKNO WITH FRAME ISSUE-CHECKS.
     DISPLAY LI_STARTCHKNO WITH FRAME ISSUE-CHECKS.
     APPLY "ENTRY" TO B_OK_ISSUE.
  END.
  ELSE DO:
       ENABLE LI_STARTCHKNO WITH FRAME ISSUE-CHECKS.
       APPLY "ENTRY" TO LI_STARTCHKNO.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ISSU_ALL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ISSU_ALL MAIN-WIN
ON CHOOSE OF B_ISSU_ALL IN FRAME MAIN-FRAME /* Issue All Checks */
DO:
  RUN lib\CheckTrn.p.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  RUN lib\GetPName.p (BANKAC.PIN, no, OUTPUT LC_Name_bk).
  FIND ACCOUNTS WHERE ACCOUNTS.PIN = BANKAC.PIN
              AND ACCOUNTS.PIN_Seq = BANKAC.PIN_SEQ NO-LOCK NO-ERROR.
  IF NOT AVAILABLE ACCOUNTS THEN DO:
     MESSAGE "Invalid Account Number "  VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.      
  END.
  ELSE ASSIGN LC_Name_bk = LC_Name_bk + "/" + ACCOUNTS.Acc_Name.

  RUN GetCheckSource.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  
  ASSIGN LI_CESSNO = BANKAC.LastSession + 1
         LI_TOTNBRCHK = 0
         LI_STARTCHKNO = 0
         LI_REMNBRCHK = B-BANKAC.NbrChecks - B-BANKAC.NbrUsed.
  GET FIRST JOURNAL-BRW.
  DO WHILE AVAILABLE CFLOWDET:
     ASSIGN LI_TOTNBRCHK = LI_TOTNBRCHK + 1.
     GET NEXT JOURNAL-BRW.
  END.   
  IF LI_TOTNBRCHK = 1 THEN GET FIRST JOURNAL-BRW.

  IF LI_REMNBRCHK < LI_TOTNBRCHK THEN DO:
     MESSAGE "There is NO ENOUGH Checks To Print!"  
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN FRAME MAIN-FRAME:VISIBLE = NO
         FRAME ISSUE-CHECKS:VISIBLE = YES. 
  DISPLAY BANKAC.PIN BANKAC.PIN_Seq LC_Name_bk BANKAC.CheckBooks LI_CESSNO 
          LI_TOTNBRCHK LI_STARTCHKNO LI_REMNBRCHK BANKAC.BankAccNo 
          WITH FRAME ISSUE-CHECKS.

  IF BANKAC.CheckBooks = "3" THEN DO:
     ASSIGN LI_STARTCHKNO = B-BANKAC.CheckNo.
     DISPLAY LI_STARTCHKNO
       WITH FRAME ISSUE-CHECKS.
     APPLY "ENTRY" TO B_OK_ISSUE.
  END.
  ELSE DO:
       ENABLE LI_STARTCHKNO WITH FRAME ISSUE-CHECKS.
       APPLY "ENTRY" TO LI_STARTCHKNO.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_MODI_CHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_MODI_CHK MAIN-WIN
ON CHOOSE OF B_MODI_CHK IN FRAME MAIN-FRAME /* Modify Check */
DO:
     RUN lib\CheckTrn.p.
     IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
     ASSIGN FRAME MAIN-FRAME:VISIBLE = NO
            FRAME MODIFY-CHECK:VISIBLE = YES
            LI_bkpin   = CFLOWTRN.BankPIN
            LI_bkaccno = CFLOWTRN.BankPINSeq
            LI_sav_accno1 = LI_BKACCNO
            LI_sav_pin1   = LI_BKPIN
            LI_nmbrofchk = BANKAC.NbrChecks - BANKAC.NbrUsed
            LD_bkBal = LD_CashBal
            LD_bkBal:LABEL = LD_CashBal:LABEL
            LC_bkACstat = LC_ACstat
            LC_curdes = SUBSTRING(LD_CashBal:LABEL,10).
     RUN lib\GetPName.p (BANKAC.PIN, no, OUTPUT LC_BKName).
     FIND ACCOUNTS WHERE ACCOUNTS.PIN = BANKAC.PIN
                 AND ACCOUNTS.PIN_Seq = BANKAC.PIN_SEQ NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ACCOUNTS THEN DO:
        MESSAGE "Invalid Account Number "  VIEW-AS ALERT-BOX ERROR.
        ASSIGN FRAME MODIFY-CHECK:VISIBLE = no
               FRAME MAIN-FRAME:VISIBLE = yes.
        RETURN NO-APPLY.      
     END.
     ELSE ASSIGN LC_bkName = LC_bkName + "/" + ACCOUNTS.Acc_Name.

     DISPLAY CFLOWDET.CFDocNo CFLOWDET.CFSeq CFLOWDET.CheckAmt CFLOWDET.Drawer
             LC_curdes LC_EDITOR LI_BKPIN LI_BKACCNO LC_BKNAME BANKAC.CheckBooks
             LI_nmbrofchk LD_bkBal LC_bkACstat 
        WITH FRAME MODIFY-CHECK.
     ENABLE LI_BKPIN LI_BKACCNO WITH FRAME MODIFY-CHECK.
     APPLY "ENTRY" TO LI_BKPIN.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ISSUE-CHECKS
&Scoped-define SELF-NAME B_OK_ISSUE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ISSUE MAIN-WIN
ON CHOOSE OF B_OK_ISSUE IN FRAME ISSUE-CHECKS /* Issue Checks */
DO:
  IF /* LL_ParallelRun AND */
     LI_STARTCHKNO = 0 THEN DO:
     MESSAGE "You Must Supply a Check No." SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO LI_STARTCHKNO.
     RETURN NO-APPLY.
  END.
  RUN ISSU_CHKS. 
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  ELSE DO:
    ASSIGN FRAME MAIN-FRAME:VISIBLE   = YES
           FRAME ISSUE-CHECKS:VISIBLE = NO
           LI_Show = 1
           JOURNAL-BRW:TOOLTIP = "Checks To Print". 
    DISPLAY LI_Show WITH FRAME MAIN-FRAME.
    RUN OpenQuery.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MODIFY-CHECK
&Scoped-define SELF-NAME B_OK_MODCHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MODCHK MAIN-WIN
ON CHOOSE OF B_OK_MODCHK IN FRAME MODIFY-CHECK /* Save */
DO:
  IF LI_SAV_PIN1 = LI_BKPIN AND LI_SAV_ACCNO1 = LI_BKACCNO THEN DO:
     MESSAGE "Bank A/c no. was not modified !" 
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY. 
  END.
  IF LI_BKACCNO = 0 THEN DO:
     MESSAGE "Invalid Bank Account No!" VIEW-AS ALERT-BOX ERROR.
    RETURN NO-APPLY. 
  END.
  LC_LOGMSG = "Change Bank A/c no. From: " + 
              TRIM(STRING(LI_SAV_PIN1,">>>>>>>9")) + "-" + STRING(LI_SAV_ACCNO1,"99") +
              " To: " +
              TRIM(STRING(LI_BKPIN,">>>>>>>9")) + "-" + STRING(LI_BKACCNO,"99").
  RUN MODI_CHKS.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  RUN DBSysLog IN DQ-LIB1 ("Acc","CheckModif",31, LC_LogMsg).
  ASSIGN FRAME MAIN-FRAME:VISIBLE   = YES
         FRAME MODIFY-CHECK:VISIBLE = NO.
  RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Sign_Check
&Scoped-define SELF-NAME B_OK_SIGN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_SIGN MAIN-WIN
ON CHOOSE OF B_OK_SIGN IN FRAME Sign_Check /* Signed */
DO:
  DEF VAR LC_LimString  AS CHAR NO-UNDO.
  DEF VAR LC_CurCode    AS CHAR NO-UNDO.
  DEF VAR LC_SignLvl    AS CHAR NO-UNDO.
  DEF VAR LD_SrcRate    AS DEC  NO-UNDO.
  DEF VAR LD_AccRate    AS DEC  NO-UNDO.
  DEF VAR LD_CvRate     AS DEC  NO-UNDO.
  DEF VAR LD_CheckAmt   AS DEC  NO-UNDO.

  ASSIGN LC_SIGN_1
         LC_SIGN_2.
  IF LC_SIGN_1 = "" THEN DO:
     MESSAGE "Signature 1 is Mandatory!"  VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_WORK1   = ""
         LC_WORK2   = ""
         LC_CurCode = BANKAC.Cur_Code
         LD_CvRate  = 1.
  RUN GetCheckSource.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  IF B-BANKAC.Cur_Code <> LC_CurCode THEN DO:
     RUN lib\GetCYRat.p (TODAY, B-BANKAC.Cur_Code, OUTPUT LD_SrcRate).
     RUN lib\GetCYRat.p (TODAY, LC_CurCode,        OUTPUT LD_AccRate).
     LD_CVRate = LD_AccRate / LD_SrcRate.
  END.
  ASSIGN LD_CheckAmt = ROUND((LI_CHKAMT * LD_CVRate) + .49, 0).
  /*
  MESSAGE "Original Amt:" LI_ChkAmt SKIP
          "-Source Rate:" LD_SrcRate B-BANKAC.Cur_Code SKIP
          "-AccountRate:" LD_AccRate LC_CurCode SKIP
          "CounterValue:" LD_CheckAmt. */

  REPEAT LI_WORK = 1 TO NUM-ENTRIES(B-BANKAC.SIGNATAIRE,"\"):
     LC_LimString = ENTRY(LI_WORK, B-BANKAC.SIGNATAIRE,"\").
     IF LD_CheckAmt <= DECIMAL(ENTRY(1,LC_LimString,":")) THEN DO:
           ASSIGN LC_WORK1 = ENTRY(2,LC_LimString,":")
                  LC_WORK2 = ENTRY(3,LC_LimString,":")
                  LC_SignLvl = (IF LC_CheckSignLevels <> "" 
                                   THEN ENTRY(4,LC_LimString,":")
                                   ELSE "").
           IF LOOKUP(LC_SIGN_1,LC_WORK1) > 0   THEN  ASSIGN LI_WORK  = -1.
           IF (LC_SIGN_2 <> "") AND 
              (LOOKUP(LC_SIGN_2,LC_WORK1) > 0) THEN  ASSIGN LI_WORK  = -2.
           IF (LOOKUP(LC_SIGN_1,LC_WORK2) > 0) AND 
              ((LC_SIGN_2 <> "") AND LOOKUP(LC_SIGN_2,LC_WORK2) > 0) 
                                               THEN  ASSIGN LI_WORK  = -3.
           IF LI_WORK < 0 THEN LEAVE.                
     END.
  END.
  IF LI_WORK >= 0 THEN DO:
     MESSAGE "Signatures as Entered Cannot Sign this Check!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.     
  IF LI_WORK <> -3 
     AND LC_SIGN_2 <> "" THEN DO:
     MESSAGE "Signature of: " + (IF LI_WORK = -1 THEN LC_SIGN_1 ELSE LC_SIGN_2)
             " is enough for this check! " skip(1)
             "Do you confirm Signature(s) as Entered?"
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "ATTENTION!" UPDATE LL_choice AS LOGICAL.
     IF NOT LL_choice THEN RETURN NO-APPLY.
  END.
  /* Do we need to Check Signatures Levels (i.e. A B or C)? */
  IF LC_SignLvl <> "" AND
     LC_SIGN_2 <> "" THEN DO:
     RUN CheckSigningLevel (LC_SIGN_1, LC_SIGN_2, LC_SignLvl, OUTPUT LL_Work).
     IF NOT LL_Work THEN RETURN NO-APPLY.
  END.
  ASSIGN LI_WORK = 1.
  RUN SIGN_CHKS.  
  IF RETURN-VALUE <> "" THEN DO:
     MESSAGE "The Error [" RETURN-VALUE "] occured while Signing check!" SKIP(1) 
             "Operation was Aborted!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END. 
  ELSE DO:
       ASSIGN FRAME MAIN-FRAME:VISIBLE   = YES
              FRAME Sign_Check:VISIBLE = NO.
       RUN OpenQuery.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME VOID-CHECK
&Scoped-define SELF-NAME B_OK_VOID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_VOID MAIN-WIN
ON CHOOSE OF B_OK_VOID IN FRAME VOID-CHECK /* Save */
DO:
  IF LI_voidchkno = 0 THEN DO:
     MESSAGE "Invalid Check Number!"  SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF LI_VbkAccno = 0 then DO:
     MESSAGE "Invalid Bank A/C Number!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  RUN VOID_CHKS. 
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  ELSE DO:
       ASSIGN FRAME MAIN-FRAME:VISIBLE   = YES
              FRAME VOID-CHECK:VISIBLE = NO.
       RUN OpenQuery.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_PRNT_CHKS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PRNT_CHKS MAIN-WIN
ON CHOOSE OF B_PRNT_CHKS IN FRAME MAIN-FRAME /* Print Checks */
DO:
   DEF VAR LL_Choice AS LOG NO-UNDO.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   LL_Choice = no.
   MESSAGE "Printing Checks, Please Make Sure that:" SKIP(1) 
           " 1 - THE CHECKS PRINTER IS READY," SKIP
           " 2 - ENOUGH CHECK FORMS ARE LOADED." SKIP(1)
           "Once Above Conditions are ALL TRUE, " SKIP
           "You may Press [ Yes ] to Start Printing." SKIP(1)
           "      Proceed with Checks Printing?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Printing Checks..." 
    UPDATE LL_Choice.
   IF NOT LL_Choice THEN RETURN NO-APPLY.
   RUN PRNT_CHKS.
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error Occured while Printing check(s)." SKIP(1)
              "Some checks may not have been printed!"  SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
   END.
   ELSE DO:
      ASSIGN LI_Show = 2
             JOURNAL-BRW:TOOLTIP = "Checks To Sign". 
      DISPLAY LI_Show WITH FRAME MAIN-FRAME.
      RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   IF LI_SHOW <> 5 THEN RUN print_report (OUTPUT LC_WORK).
      ELSE RUN print_repvoid (OUTPUT LC_WORK).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.   
   RUN util\ViewFilD.w (LC_WORK).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_RVAC_DOC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_RVAC_DOC MAIN-WIN
ON CHOOSE OF B_RVAC_DOC IN FRAME MAIN-FRAME /* Reversed A/C Doc. */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LC_WORK = SUBSTRING(LC_EDITOR,18,2) + SUBSTRING(LC_EDITOR,21,7).
   FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(CFLOWDET.CFYear,"9999")
                   AND GLDOCHDR.Station_No  = INTEGER(SUBSTR(LC_Work,1,2))
                   AND GLDOCHDR.Doc_No      = INTEGER(SUBSTR(LC_Work,3))
                   NO-LOCK NO-ERROR.
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), no).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_RVRSE_CHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_RVRSE_CHK MAIN-WIN
ON CHOOSE OF B_RVRSE_CHK IN FRAME MAIN-FRAME /* Reverse Check */
DO:
   DEF VAR LL_Choice        AS LOG   NO-UNDO.  
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   MESSAGE "You have Selected To Reverse Check No.:" CFLOWDET.ChkNo SKIP(1)
           "This would Flag Check No:" CFLOWDET.ChkNo "as VOID, and" SKIP 
           "the Transaction Check Status will become TO ISSUE"  SKIP(1)
           "   Do you really want to Reverse the Check?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Reversing Selected Check..." 
    UPDATE LL_Choice.
   IF NOT LL_Choice THEN RETURN NO-APPLY.
   RUN RVRS_CHKS. 
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error occured while Reversing the Check!" SKIP(1)
              "Operation was Aborted!" 
         VIEW-AS ALERT-BOX ERROR.
   END. 
   ELSE DO:
      RUN OpenQuery. 
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SettlementDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SettlementDetails MAIN-WIN
ON CHOOSE OF B_SettlementDetails IN FRAME MAIN-FRAME /* Settlement Details */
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


&Scoped-define SELF-NAME B_SIGN_DOC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SIGN_DOC MAIN-WIN
ON CHOOSE OF B_SIGN_DOC IN FRAME MAIN-FRAME /* Issuing A/C Doc. */
DO:
   FIND OGCHK WHERE OGCHK.PIN         = CFLOWTRN.BankPIN    AND 
                    OGCHK.PIN_Seq     = CFLOWTRN.BankPINSeq AND
                    OGCHK.CheckNo     = INTEGER(CFLOWDET.ChkNo) NO-LOCK NO-ERROR.
   IF NOT AVAILABLE OGCHK THEN DO:
      MESSAGE "Check record is not available! may be deleted by another user!" 
               VIEW-AS ALERT-BOX ERROR.      
      RETURN "NO-APPLY".         
   END.
   FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = SUBSTRING(OGCHK.Acop_Refer,1,4)
                   AND GLDOCHDR.Station_No  = INTEGER(SUBSTRING(OGCHK.Acop_Refer,5,4))
                   AND GLDOCHDR.Doc_No      = INTEGER(SUBSTRING(OGCHK.Acop_Refer,9,7))
                   NO-LOCK NO-ERROR.
   ASSIGN MAIN-WIN:VISIBLE = no.
   RUN acc\gl\GLDoc-DB.w (RECID(GLDOCHDR), no).
   ASSIGN MAIN-WIN:VISIBLE = yes
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SIGN_ONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SIGN_ONE MAIN-WIN
ON CHOOSE OF B_SIGN_ONE IN FRAME MAIN-FRAME /* Sign Selected Check */
DO:
     RUN lib\CheckTrn.p.
     IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
     ASSIGN FRAME MAIN-FRAME:VISIBLE = NO
            FRAME Sign_Check:VISIBLE = YES
            LC_curdes = SUBSTRING(LD_CashBal:LABEL,10)
            LI_CHKAMT = ABSOLUTE(ims.CFLOWDET.CheckAmt)
            LC_SIGN_1 = ""
            LC_USERNAME1 = ""
            LC_SIGN_2 = ""
            LC_USERNAME2 = ""
            Bn_Signedby:LABEL = LC_DefSign1Label
            Bn_Signedby:SENSITIVE = LL_DefSign1Label
            Bn_Signedby2:LABEL = LC_DefSign2Label
            Bn_Signedby2:SENSITIVE = LL_DefSign2Label.
     RUN lib\GetPName.p (BANKAC.PIN, no, OUTPUT LC_BKName).
     FIND ACCOUNTS WHERE ACCOUNTS.PIN = BANKAC.PIN
                 AND ACCOUNTS.PIN_Seq = BANKAC.PIN_SEQ NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ACCOUNTS THEN DO:
        MESSAGE "Invalid Account Number "  VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.      
     END.
     ELSE ASSIGN LC_bkName = LC_bkName + "/" + ACCOUNTS.Acc_Name.
     DISPLAY CFLOWDET.ChkNo LI_CHKAMT CFLOWDET.Drawer
             LC_curdes CFLOWTRN.BankPIN CFLOWTRN.BankPINSeq
             LC_BKNAME LC_SIGN_1 LC_SIGN_2 LC_USERNAME1 LC_USERNAME2
             WITH FRAME Sign_Check.
     ENABLE LC_SIGN_1 LC_SIGN_2 WITH FRAME Sign_Check.
     APPLY "ENTRY" TO LC_SIGN_1. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_VOIDCHK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_VOIDCHK MAIN-WIN
ON CHOOSE OF B_VOIDCHK IN FRAME MAIN-FRAME /* Add Void Check */
DO:
  ASSIGN FRAME MAIN-FRAME:VISIBLE = NO
         FRAME VOID-CHECK:VISIBLE = YES.
         
  IF AVAILABLE OGCHK THEN DO:
     ASSIGN LI_VbkPIN    = OGCHK.PIN
            LI_SAV_PIN1  = LI_VbkPIN
            LI_VbkAccno  = OGCHK.PIN_Seq
            LC_BKNAME    = PERSONS.FirstName + "/" + ACCOUNTS.Acc_Name
            LI_voidchkno = 0.
     FIND BANKAC WHERE BANKAC.PIN = LI_VBKPIN
               AND BANKAC.PIN_Seq = LI_VBKAccno NO-LOCK NO-ERROR.       
     IF NOT AVAILABLE BANKAC OR BANKAC.AccType = "0" OR
        BANKAC.CheckBooks = "0" THEN DO:  
        ASSIGN LI_VbkPIN    = 0
               LI_VbkAccno  = 0
               LI_SAV_PIN1  = 0
               LI_nmbrofchk = 0
               LC_BKNAME    = ""
               LI_voidchkno = 0.
      END.
      ELSE DO:
           ASSIGN LI_REMNBRCHK = BANKAC.NbrChecks - BANKAC.NbrUsed.
           DISPLAY LI_VbkPIN LI_VbkAccno LC_BKName LI_REMNBRCHK BANKAC.CheckBooks 
                   LI_voidchkno BANKAC.BankAccNo WITH FRAME VOID-CHECK.      
      END.     
  END.
  ELSE DO:
       ASSIGN LI_VbkPIN    = 0
              LI_VbkAccno  = 0
              LI_REMNBRCHK = 0
              LI_SAV_PIN1  = 0
              LC_BKNAME    = ""
              LI_voidchkno = 0.
  END.            
  ENABLE LI_VbkPIN LI_VbkAccno LI_voidchkno WITH FRAME VOID-CHECK.
  APPLY "ENTRY" TO LI_VBKPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME VOID-CHECK
&Scoped-define SELF-NAME BANKAC.CheckBooks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.CheckBooks MAIN-WIN
ON VALUE-CHANGED OF BANKAC.CheckBooks IN FRAME VOID-CHECK /* Check Book */
DO:
    {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MODIFY-CHECK
&Scoped-define SELF-NAME BANKAC.CheckBooks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.CheckBooks MAIN-WIN
ON VALUE-CHANGED OF BANKAC.CheckBooks IN FRAME MODIFY-CHECK /* Check Book */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ISSUE-CHECKS
&Scoped-define SELF-NAME BANKAC.CheckBooks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BANKAC.CheckBooks MAIN-WIN
ON VALUE-CHANGED OF BANKAC.CheckBooks IN FRAME ISSUE-CHECKS /* Check Book */
DO:
   {incl\NoChgRB.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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
             LC_SignedBy = "".
      IF LI_Show < 4 THEN
         ENABLE B_CheckDetails WITH FRAME MAIN-FRAME.
      ELSE
         DISABLE B_CheckDetails WITH FRAME MAIN-FRAME.
      FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(CFLOWDET.CFYear,"9999")
                      AND GLDOCHDR.Station_No  = INTEGER(SUBSTR(LC_Work,1,4))
                      AND GLDOCHDR.Doc_No      = INTEGER(SUBSTR(LC_Work,5))
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE GLDOCHDR THEN DO:
         MESSAGE "Could not Find Document: " + STRING(CFLOWDET.CFYear,"9999") +
                     "/" + SUBSTR(LC_Work,1,4) + "-" + SUBSTR(LC_Work,5) SKIP(1)
                 "Please, Inform System Administrator !" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LC_Editor:SCREEN-VALUE = ""
                LC_Editor = ?
                LC_EDITOR:BGCOLOR = 8
                LC_EDITOR:FGCOLOR = 4
                LR_OrgDocRecID = ?.
      END.
      ELSE DO:
         ASSIGN LR_OrgDocRecID = RECID(GLDOCHDR)
                LC_Editor:SCREEN-VALUE = GLDOCHDR.Doc_Desc
                LC_Editor = GLDOCHDR.Doc_Desc
                LC_EDITOR:BGCOLOR = 3
                LC_EDITOR:FGCOLOR = 15.
         /*
         IF LI_Show = 3 THEN DO:
            ASSIGN LC_Editor = "Check Signed by: " + 
                    REPLACE(CFLOWDET.SignedBy, ",", " & ") + chr(13) + chr(10) +
                    chr(13) + chr(10) + LC_Editor.
         END.
         */
      END.
   END.
   ELSE DO:
      DISABLE B_CheckDetails WITH FRAME MAIN-FRAME.
      ASSIGN LC_Editor:SCREEN-VALUE        = ""
             LC_Editor = ?.
   END.
   ASSIGN LC_DeliveredTo = ""
          LC_CheckDocNo  = "".
   CASE LI_Show:
        WHEN 0 THEN ASSIGN LC_EDITOR:BGCOLOR = 3
                           LC_EDITOR:FGCOLOR = 15.
        WHEN 1 THEN ASSIGN LC_EDITOR:BGCOLOR = 15
                           LC_EDITOR:FGCOLOR = 4.
        WHEN 2 THEN ASSIGN LC_EDITOR:BGCOLOR = 15
                           LC_EDITOR:FGCOLOR = 12.
        WHEN 3 THEN DO:
           ASSIGN LC_EDITOR:BGCOLOR = 15
                  LC_EDITOR:FGCOLOR = 9
                  LC_DeliveredTo    = ""
                  LC_SignedBy       = REPLACE(CFLOWDET.SignedBy, ",", " & ").
           IF AVAILABLE CFLOWTRN THEN DO:
              FIND OGCHK WHERE OGCHK.PIN     = CFLOWTRN.BankPIN
                           AND OGCHK.PIN_Seq = CFLOWTRN.BankPINSeq 
                           AND OGCHK.CheckNo = INTEGER(CFLOWDET.ChkNo) NO-LOCK NO-ERROR.
              IF NOT AVAILABLE OGCHK THEN DO:
                 ASSIGN LC_Editor = "Check Signed by: " + 
                                    LC_SignedBy + 
                                    " - NOT YET DELIVERED!" +
                                    chr(13) + chr(10) + chr(13) + chr(10) + 
                                    LC_Editor
                        LC_EDITOR:BGCOLOR = 15
                        LC_EDITOR:FGCOLOR = 12.
                 MESSAGE "Could Not Find Check Record in Out Going File!" SKIP(1)
                    VIEW-AS ALERT-BOX ERROR.
              END.
              ELSE DO:
                 ASSIGN LC_CheckDocNo  = OGCHK.Acop_Refer.
                 IF OGCHK.RecType <> "5" THEN
                    ASSIGN Bn_Delivered:SENSITIVE = (ENTRY(1,Bn_Delivered:PRIVATE-DATA) = "1")
                           LC_Editor = "Check Signed by: " + 
                                       LC_SignedBy  + 
                                       " - NOT YET DELIVERED!" +
                                       chr(13) + chr(10) + chr(13) + chr(10) + 
                                       LC_Editor
                           LC_EDITOR:BGCOLOR = 14
                           LC_EDITOR:FGCOLOR = 9.
                 ELSE
                    ASSIGN Bn_Delivered:SENSITIVE = (ENTRY(1,Bn_Delivered:PRIVATE-DATA) = "1")
                           LC_DeliveredTo = OGCHK.DeliveredTo
                           LC_Editor = "Check Signed by: " + 
                                       LC_SignedBy + chr(10) +
                                       "Delivered to: " + OGCHK.DeliveredTo +
                                       chr(13) + chr(10) + chr(13) + chr(10) + 
                                       LC_Editor.
                 END.
              END.
           END.

        WHEN 4 THEN ASSIGN LC_EDITOR:BGCOLOR = 12
                           LC_EDITOR:FGCOLOR = 15.
   END CASE.
   ASSIGN LC_ACstat = ?
          LD_CashBal = 0
          LD_CashBal:LABEL = "".
   HIDE LD_CashBal.
   IF LC_Editor <> ? THEN DO:
      RUN lib\GetCYDes.p (CFLOWTRN.Cur_Code, no, OUTPUT LC_Work).
      ASSIGN LD_CashBal:LABEL = "A/C Bal./" + ENTRY(2,LC_Work)
             LC_ACstat = "".
      FIND ACCOUNTS WHERE ACCOUNTS.PIN = CFLOWTRN.BankPIN
           AND ACCOUNTS.PIN_Seq = CFLOWTRN.BankPINSeq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ACCOUNTS THEN DO:
         ASSIGN LD_CashBal = ?
                LC_ACstat  = "Invalid Account Number".
      END.
      ELSE IF ACCOUNTS.Acc_Status THEN ASSIGN LC_ACstat = "Account Stopped".
      ELSE DO:
         ASSIGN LD_CashBal = 0
                LC_Work = String(CFLOWTRN.CFYear,"9999").         
         RUN acc\getacbal.p(LC_WORK, CFLOWTRN.BankPIN, 
                            CFLOWTRN.BankPINSeq, "FC", OUTPUT LD_CashBal).
         IF RETURN-VALUE = "ERROR" THEN DO:
            ASSIGN LD_CashBal = ?
                   LC_ACstat  = "Invalid Account Balance".
         END. 
/*         ELSE IF LD_CashBal <= 0 THEN ASSIGN LC_ACstat  = "Invalid Account Balance".*/
         FIND BANKAC WHERE BANKAC.PIN = CFLOWTRN.BankPIN
                     AND BANKAC.PIN_Seq = CFLOWTRN.BankPINSeq NO-LOCK NO-ERROR.       
         IF NOT AVAILABLE BANKAC OR BANKAC.AccType = "0" OR BANKAC.CheckBooks = "0" THEN DO:  
            ASSIGN LC_ACstat = "Invalid Bank A/c No.".
         END.
      END.
      DISPLAY LD_CashBal WITH FRAME MAIN-FRAME.
   END.
   DISPLAY LC_ACstat LC_EDITOR WITH FRAME MAIN-FRAME.   
   RUN UpdateButtons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Sign_Check
&Scoped-define SELF-NAME LC_SIGN_1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SIGN_1 MAIN-WIN
ON HELP OF LC_SIGN_1 IN FRAME Sign_Check /* First */
DO:
 &SCOPED-DEFINE DISPLAY-MSG       no
 {incl\FldHelp.i "help\USER_ID.w (no, INPUT-OUTPUT LC_RETURN)"}
 &UNDEFINE DISPLAY-MSG    

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SIGN_1 MAIN-WIN
ON LEAVE OF LC_SIGN_1 IN FRAME Sign_Check /* First */
DO:
  ASSIGN LC_SIGN_1.
  IF LC_SIGN_1 = "" THEN RETURN.
  FIND FIRST USERS WHERE ims.USERS.User_ID = LC_SIGN_1 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE USERS THEN DO:
     ASSIGN LC_UserName1 = ""
            LC_SIGN_1 = "".
     DISPLAY LC_UserName1 WITH FRAME Sign_Check.
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY. 
  END.
  ELSE ASSIGN LC_UserName1 = ims.USERS.User_Name.
  DISPLAY LC_UserName1 WITH FRAME Sign_Check.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_SIGN_2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SIGN_2 MAIN-WIN
ON HELP OF LC_SIGN_2 IN FRAME Sign_Check /* Second */
DO:
 &SCOPED-DEFINE DISPLAY-MSG       no
 {incl\FldHelp.i "help\USER_ID.w (no, INPUT-OUTPUT LC_RETURN)"}
 &UNDEFINE DISPLAY-MSG    

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_SIGN_2 MAIN-WIN
ON LEAVE OF LC_SIGN_2 IN FRAME Sign_Check /* Second */
DO:
  ASSIGN LC_SIGN_2.
  IF LC_SIGN_2 <> "" THEN DO: 
     FIND FIRST USERS WHERE ims.USERS.User_ID = LC_SIGN_2 NO-LOCK NO-ERROR.
     IF NOT AVAILABLE USERS OR LC_SIGN_2 = LC_SIGN_1 THEN DO:
        ASSIGN LC_UserName2 = ""
               LC_SIGN_2 = "".
        DISPLAY LC_UserName2 WITH FRAME Sign_Check.
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY. 
     END.
     ELSE ASSIGN LC_UserName2 = ims.USERS.User_Name.
  END.   
  ELSE ASSIGN LC_UserName2 = "".
  DISPLAY LC_UserName2 WITH FRAME Sign_Check.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LI_Accno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Accno MAIN-WIN
ON HELP OF LI_Accno IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DISPLAY-MSG       no
  {incl\FldHelp.i "help\PIN_Seq.w (LI_PIN, no, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Accno MAIN-WIN
ON LEAVE OF LI_Accno IN FRAME MAIN-FRAME
DO:
   RUN OnLeaveAcc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MODIFY-CHECK
&Scoped-define SELF-NAME LI_bkAccno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_bkAccno MAIN-WIN
ON HELP OF LI_bkAccno IN FRAME MODIFY-CHECK
DO:
  &SCOPED-DEFINE DISPLAY-MSG       no
  {incl\FldHelp.i "help\PIN_Seq.w (LI_BKPIN, no, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_bkAccno MAIN-WIN
ON LEAVE OF LI_bkAccno IN FRAME MODIFY-CHECK
DO:
   ASSIGN LI_BKAccno
          LI_BKAccno:SCREEN-VALUE = STRING(LI_BKAccno,"99")
          LC_bkACstat = ?
          LD_bkBal = 0
          LC_BKName = LC_BnkName1 
          LI_nmbrofchk = 0
          LD_bkBal:LABEL = "".

 IF LI_BKAccno > 0 THEN DO:

   FIND ACCOUNTS WHERE ACCOUNTS.PIN = LI_BKPIN
                   AND ACCOUNTS.PIN_Seq = LI_BKACCNO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCOUNTS OR CFLOWDET.Cur_Code <> ACCOUNTS.Cur_Code or 
      ACCOUNTS.Acc_Status THEN DO:
      MESSAGE "Invalid Account Number or Currency is not the same !" 
              VIEW-AS ALERT-BOX ERROR.
      ASSIGN LI_BKAccno = 0
             LI_BKAccno:SCREEN-VALUE = STRING(LI_BKAccno,"99").
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ELSE ASSIGN LC_BKName = LC_BnkName1 + "/" + ACCOUNTS.Acc_Name.

   FIND BANKAC WHERE BANKAC.PIN = LI_BKPIN
                 AND BANKAC.PIN_Seq = LI_BKACCNO NO-LOCK NO-ERROR.       
   IF NOT AVAILABLE BANKAC OR BANKAC.AccType = "0" OR
      BANKAC.CheckBooks = "0" THEN DO:  
      MESSAGE "Invalid Account Number " VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.      
   END.
   ASSIGN LI_nmbrofchk = BANKAC.NbrChecks - BANKAC.NbrUsed.
   RUN lib\GetCYDes.p (ACCOUNTS.Cur_Code, no, OUTPUT LC_Work).
   ASSIGN LD_bkBal:LABEL = "A/C Bal./" + ENTRY(2,LC_Work)
          LC_BKACstat = "".
   ASSIGN LC_Work = String(CFLOWTRN.CFYear,"9999").         
   RUN acc\getacbal.p(LC_WORK, LI_BKPIN,LI_BKACCNO, "FC", OUTPUT LD_BKBal).
   IF RETURN-VALUE = "ERROR" THEN DO:
      ASSIGN LD_BKBal = ?
             LC_BKACstat  = "Invalid Account Ballance".
   END. 
   ELSE IF LD_BKBal <= 0 THEN ASSIGN LC_BKACstat  = "Invalid Account Ballance".
 END.

   DISPLAY LC_BKName LD_BKBal LC_BKACstat LI_nmbrofchk BANKAC.CheckBooks 
           WITH FRAME MODIFY-CHECK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_bkpin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_bkpin MAIN-WIN
ON HELP OF LI_bkpin IN FRAME MODIFY-CHECK /* Bank A/C no. */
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
   &UNDEFINE DISPLAY-MSG  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_bkpin MAIN-WIN
ON LEAVE OF LI_bkpin IN FRAME MODIFY-CHECK /* Bank A/C no. */
DO:
 DO WITH FRAME MODIFY-CHECK:
   ASSIGN LI_bkpin.
   RUN lib\GetPName.p (LI_bkpin, no, OUTPUT LC_BKName).
   ASSIGN LC_BnkName1 = LC_BKName.
   IF RETURN-VALUE = "ERROR" THEN DO:
      ASSIGN ims.BANKAC.CheckBooks:SCREEN-VALUE = STRING(ims.BANKAC.CheckBooks).   
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ELSE DO:
        FIND PERSONS WHERE PERSONS.PIN = LI_bkpin NO-LOCK NO-ERROR.
        IF PERSONS.GENDER <> "B" THEN DO:
           ASSIGN ims.BANKAC.CheckBooks:SCREEN-VALUE = STRING(ims.BANKAC.CheckBooks).
           MESSAGE "Invalid Bank Pin Number ! " VIEW-AS ALERT-BOX ERROR.
           RETURN NO-APPLY.      
        END.
   END.
 END.
 IF LI_SAV_PIN1 <> LI_bkpin THEN DO:
    ASSIGN LI_BKAccno = 0
           LI_BKAccno:SCREEN-VALUE = STRING(LI_BKAccno,"99").
    DISPLAY LC_BKName WITH FRAME MODIFY-CHECK. 
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* Bank A/C */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_FullName
   &SCOPED-DEFINE DISPLAY-MSG       no
   {incl\FldHelp.i "help\Banks.w (no, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG  

/*   &SCOPED-DEFINE DESC-FIELD        LC_FullName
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
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* Bank A/C */
DO:
   RUN OnLeaveBank.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Show MAIN-WIN
ON VALUE-CHANGED OF LI_Show IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_WORK = LI_Show.
   ASSIGN {&SELF-NAME}.
   IF LI_Show < 5 THEN
      JOURNAL-BRW:TOOLTIP = ENTRY(LI_Show + 1, 
       "Checks To Issue,Checks To Print,Checks to Sign,Issued Checks,Cancelled Checks,").
   IF LI_WORK <> LI_SHOW THEN RUN OpenQuery.
/*   RETURN NO-APPLY.   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ISSUE-CHECKS
&Scoped-define SELF-NAME LI_STARTCHKNO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_STARTCHKNO MAIN-WIN
ON END-ERROR OF LI_STARTCHKNO IN FRAME ISSUE-CHECKS /* Starting Check Number */
DO:
   APPLY "CHOOSE" TO B_Cancel_ISSUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_STARTCHKNO MAIN-WIN
ON ENTRY OF LI_STARTCHKNO IN FRAME ISSUE-CHECKS /* Starting Check Number */
DO:
   IF LL_ParallelRun THEN
      LI_StartChkNo:LABEL = "Enter Check No".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_STARTCHKNO MAIN-WIN
ON LEAVE OF LI_STARTCHKNO IN FRAME ISSUE-CHECKS /* Starting Check Number */
DO:
    ASSIGN LI_STARTCHKNO.
    IF LL_ParallelRun THEN DO:
       FIND OGCHK WHERE OGCHK.PIN     = CFLOWTRN.BankPIN
                    AND OGCHK.PIN_Seq = CFLOWTRN.BankPINSeq 
                    AND OGCHK.CheckNo = LI_STARTCHKNO NO-LOCK NO-ERROR.
       IF AVAILABLE OGCHK THEN DO:
          LC_Work = ENTRY(INTEGER(OGCHK.RecType), "Pending,Issued,Cancelled,Void,Delivered").
          MESSAGE "Check No." LI_STARTCHKNO " Already Exists with" SKIP(1)
                  "a Status of:" LC_Work SKIP(1)
                  "          Invalid Operation."
             VIEW-AS ALERT-BOX ERROR.
          RETURN NO-APPLY.
       END.
       RETURN.
    END.
    IF LI_STARTCHKNO <> B-BANKAC.CheckNo THEN DO:
       ASSIGN BANKAC.CheckBooks:SCREEN-VALUE = STRING(BANKAC.CheckBooks).
       MESSAGE "Invalid Starting Check Number!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN NO-APPLY.
    END.
    ELSE DO:
       IF LI_StartChkNo = 0 THEN RETURN.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME VOID-CHECK
&Scoped-define SELF-NAME LI_VbkAccno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_VbkAccno MAIN-WIN
ON HELP OF LI_VbkAccno IN FRAME VOID-CHECK
DO:
  &SCOPED-DEFINE DISPLAY-MSG       no
  {incl\FldHelp.i "help\PIN_Seq.w (LI_VBKPIN, no, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_VbkAccno MAIN-WIN
ON LEAVE OF LI_VbkAccno IN FRAME VOID-CHECK
DO:
   ASSIGN LI_VBKAccno
          LC_BKName = LC_BnkName1 
          LI_REMNBRCHK = 0.
   IF LI_VBKAccno > 0 THEN DO:
      FIND ACCOUNTS WHERE ACCOUNTS.PIN = LI_VBKPIN
                  AND ACCOUNTS.PIN_Seq = LI_VBKAccno NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ACCOUNTS THEN DO:
         IF AVAILABLE BANKAC THEN ASSIGN BANKAC.CheckBooks:SCREEN-VALUE = 
                                                STRING(BANKAC.CheckBooks).
         MESSAGE "Invalid Account Number! Press F1 for help"
                  VIEW-AS ALERT-BOX ERROR.
         ASSIGN LI_VBKAccno = 0
                LI_VBKAccno:SCREEN-VALUE = STRING(LI_VBKAccno,"99").
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
     END.
     ELSE ASSIGN LC_BKName = LC_BnkName1 + "/" + ACCOUNTS.Acc_Name.
     FIND BANKAC WHERE BANKAC.PIN = LI_VBKPIN
               AND BANKAC.PIN_Seq = LI_VBKAccno NO-LOCK NO-ERROR.       
     IF NOT AVAILABLE BANKAC OR BANKAC.AccType = "0" OR
                             BANKAC.CheckBooks = "0" THEN DO:  
        IF AVAILABLE BANKAC THEN ASSIGN BANKAC.CheckBooks:SCREEN-VALUE = 
                                                STRING(BANKAC.CheckBooks).        MESSAGE "Invalid Bank Account number or Type " VIEW-AS ALERT-BOX ERROR.
        ASSIGN LI_VBKAccno = 0
               LI_VBKAccno:SCREEN-VALUE = STRING(LI_VBKAccno,"99").
        RETURN NO-APPLY.      
     END.
     ASSIGN LI_REMNBRCHK = BANKAC.NbrChecks - BANKAC.NbrUsed
            LI_voidchkno = 0.
     DISPLAY LC_BKName LI_REMNBRCHK BANKAC.CheckBooks
             LI_voidchkno BANKAC.BankAccNo WITH FRAME VOID-CHECK.         
   END.
   DISPLAY LC_BKName LI_REMNBRCHK LI_voidchkno WITH FRAME VOID-CHECK.
   IF LI_REMNBRCHK = 0 AND LI_VBKAccno > 0 AND BANKAC.CheckBooks = "3" THEN DO:
      ASSIGN BANKAC.CheckBooks:SCREEN-VALUE = STRING(BANKAC.CheckBooks).
      MESSAGE "Invalid check book type !"  VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.   
   END.
   IF LI_REMNBRCHK = 0 AND LI_VBKAccno > 0 THEN DO:
      ASSIGN BANKAC.CheckBooks:SCREEN-VALUE = STRING(BANKAC.CheckBooks).
      MESSAGE "There is no remaining checks !"  VIEW-AS ALERT-BOX ERROR.
      ASSIGN LI_VBKAccno = 0
             LI_VBKAccno:SCREEN-VALUE = STRING(LI_VBKAccno,"99").      
      RETURN NO-APPLY.   
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_VbkPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_VbkPIN MAIN-WIN
ON HELP OF LI_VbkPIN IN FRAME VOID-CHECK /* Bank A/C no. */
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_VbkPIN MAIN-WIN
ON LEAVE OF LI_VbkPIN IN FRAME VOID-CHECK /* Bank A/C no. */
DO:
 DO WITH FRAME VOID-CHECK:
   ASSIGN LI_VbkPIN.
   RUN lib\GetPName.p (LI_VbkPIN, no, OUTPUT LC_BKName).
   ASSIGN LC_BnkName1 = LC_BKName.
   IF RETURN-VALUE = "ERROR" THEN DO:
      ASSIGN ims.BANKAC.CheckBooks:SCREEN-VALUE = STRING(ims.BANKAC.CheckBooks).
      MESSAGE "Invalid Bank Pin Number! Press F1 for help"
               VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ELSE DO:
        FIND PERSONS WHERE PERSONS.PIN = LI_VbkPIN NO-LOCK NO-ERROR.
        IF PERSONS.GENDER <> "B" THEN DO:
           ASSIGN ims.BANKAC.CheckBooks:SCREEN-VALUE = STRING(ims.BANKAC.CheckBooks).
           MESSAGE "Invalid Bank Pin Number! Press F1 for help"
                    VIEW-AS ALERT-BOX ERROR.
           RETURN NO-APPLY.                    
        END.
   END.
 END.
 IF LI_SAV_PIN1 <> LI_VbkPIN THEN DO:
    ASSIGN LI_VBKAccno = 0
           LI_VBKAccno:SCREEN-VALUE = STRING(LI_VBKAccno,"99").
    DISPLAY LC_BKName WITH FRAME VOID-CHECK.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_voidchkno
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_voidchkno MAIN-WIN
ON LEAVE OF LI_voidchkno IN FRAME VOID-CHECK /* Void Check Number */
DO:
    ASSIGN LI_voidchkno.
    IF LI_voidchkno > 0 AND LI_VbkAccno = 0 THEN DO:
       MESSAGE "Invalid Account Number !"  VIEW-AS ALERT-BOX ERROR.
       ASSIGN LI_voidchkno = 0
              LI_voidchkno:SCREEN-VALUE = STRING(LI_voidchkno).
    END.
    ELSE DO:
        IF LL_ParallelRun THEN DO:
           FIND OGCHK WHERE OGCHK.PIN     = LI_VbkPIN
                        AND OGCHK.PIN_Seq = LI_VbkAccno
                        AND OGCHK.CheckNo = LI_VoidChkNo NO-LOCK NO-ERROR.
           IF AVAILABLE OGCHK THEN DO:
              LC_Work = ENTRY(INTEGER(OGCHK.RecType), "Pending,Issued,Cancelled,Void,Delivered").
              MESSAGE "Check no." LI_VoidChkNo "Already Exists with" SKIP(1)
                      "a Status of:" LC_Work SKIP(1)
                      "          Invalid Operation."
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
           END.
           RETURN.
        END.
        IF LI_voidchkno <> BANKAC.CheckNo AND LI_voidchkno <> 0 THEN DO:
           ASSIGN BANKAC.CheckBooks:SCREEN-VALUE = STRING(BANKAC.CheckBooks).
           MESSAGE "Invalid Check No!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           RETURN NO-APPLY.
        END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AllBankAccounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AllBankAccounts MAIN-WIN
ON CHOOSE OF MENU-ITEM m_AllBankAccounts /* All Bank Accounts */
DO:
   IF LI_PIN > 0 THEN DO:
      ASSIGN LI_AccNo = 0 SEL-CurList = "(All)".
      DISPLAY LI_AccNo SEL-CurList WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO SEL-CurList.
      RUN OnLeaveAcc.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SetBank
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SetBank MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SetBank /* Set Bank */
DO:
   ASSIGN LI_PIN = CFLOWDET.Drawee.
   DISPLAY LI_PIN WITH FRAME MAIN-FRAME.
   RUN OnLeaveBank.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SetBankAccount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SetBankAccount MAIN-WIN
ON CHOOSE OF MENU-ITEM m_SetBankAccount /* Set Bank Account */
DO:
   IF LI_PIN > 0 THEN DO:
      ASSIGN LI_AccNo = CFLOWTRN.BankPINSeq.
      DISPLAY LI_AccNo WITH FRAME MAIN-FRAME.
      RUN OnLeaveAcc.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewAllChecks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewAllChecks MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ViewAllChecks /* View All Checks */
DO:
   ASSIGN LI_PIN = 0 LI_AccNo = 0 SEL-CurList = "(All)".
   DISPLAY LI_PIN LI_AccNo SEL-CurList WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO SEL-CurList.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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
      HIDE LC_PrintStatus IN FRAME MAIN-FRAME.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FromCur = ENTRY(LI_Work - 1, STATIONS.CashCurList)
             LC_ToCur   = LC_FromCur.
   END.
   IF LI_ACCNO <> 0 AND (NOT AVAILABLE ACCOUNTS OR LC_ToCur <> ACCOUNTS.Cur_Code)
      THEN DO:
           ASSIGN LI_Accno = 0.
           ASSIGN LI_Accno:SCREEN-VALUE = STRING(LI_Accno,"99").
           APPLY "LEAVE" TO LI_Accno.
      END.      
   IF LI_SAV <> SEL-CurList:LOOKUP(SEL-CurList) THEN RUN OpenQuery.
 /*  RETURN NO-APPLY.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ISSUE-CHECKS
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN MAIN-WIN:STATUS-AREA-FONT = 4
       CURRENT-WINDOW                = {&WINDOW-NAME} 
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
   RUN lib\CanDoIt.p ("{&MODULE}", "CANCEL-SIGNED-CHECK", OUTPUT LL_KclSignedCheck).
   RUN UpdateButtons.
   Assign GC_STACK   = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                       THIS-PROCEDURE:PRIVATE-DATA
          LD_Today   = TODAY
          LD_Date    = TODAY
          LC_Station = GC_Station.
   RUN lib\GetUser.p (GI_UserNo, no, OUTPUT LC_Cashier).

   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   ASSIGN LC_CCurCode = SYSENV.Budget_Cur.

   FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
   IF NOT AVAILABLE STATIONS THEN RETURN "ERROR".
   IF NOT STATIONS.CheckPayment THEN DO:
      MESSAGE "This is Not a Checks Issuing Station" SKIP
              "Operation Not Allowed"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "CLOSE" TO THIS-PROCEDURE.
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
          LL_Work = SEL-CurList:MOVE-AFTER-TAB(LD_CashBal:Handle) 
          LI_FromDoc = INTEGER(GC_Station) * 10000000
          LI_ToDoc   = LI_FromDoc + 9999999
          LC_FromCur = "00"
          LC_ToCur   = "99"
          LL_Work = JOURNAL-BRW:MOVE-BEFORE-TAB(B_ISSU-1:Handle)
          LL_Work = LI_Accno:MOVE-BEFORE-TAB(JOURNAL-BRW:Handle)
          LL_Work = LI_PIN:MOVE-BEFORE-TAB(LI_Accno:Handle)
          LI_Show = 0.
   RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
   ASSIGN LC_LocalCY = ENTRY(2,LC_Work).
   RUN lib\GetParam.p ("_SYSTEM.INI", "_PARALLEL-RUN", OUTPUT LC_Work).
   LL_ParallelRun = (LC_Work = "yes").

   RUN lib\GetParam.p ("_SYSTEM.INI", "CHECK-DEF-SIGN1", OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN
      LC_DefSign1 = "".
   ELSE
      LC_DefSign1 = LC_Work.

   RUN lib\GetParam.p ("_SYSTEM.INI", "CHECK-DEF-SIGN21", OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN
      LC_DefSign21 = "".
   ELSE
      LC_DefSign21 = LC_Work.
   RUN lib\GetParam.p ("_SYSTEM.INI", "CHECK-DEF-SIGN22", OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN
      LC_DefSign22 = "".
   ELSE
      LC_DefSign22 = LC_Work.
   ASSIGN LL_DefSign1Label = (LC_DefSign1 <> "")
          LC_DefSign1Label = (IF LL_DefSign1Label
                                THEN ("Signed by: " + LC_DefSign1)
                                ELSE "No Default Single Signature is Defined")
          LL_DefSign2Label = ((LC_DefSign21 + LC_DefSign22) <> "")
          LC_DefSign2Label = (IF LL_DefSign2Label
                                THEN ("Signed by: " + LC_DefSign21 + " and " + LC_DefSign22)
                                ELSE "No Default Joint Signatures are Defined").
   RUN lib\GetParam.p ("_SYSTEM.INI", "CHECK-SIGN-LEVELS", OUTPUT LC_CheckSignLevels).

   RUN enable_UI.
   RUN JournalQuery.
   LL_VIEWED = TRUE.
   APPLY "ENTRY" TO LI_PIN.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Cancel-Signed-Chk MAIN-WIN 
PROCEDURE Cancel-Signed-Chk :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RevDocNo     AS CHAR  NO-UNDO.
DEF VAR LR_OrgWork      AS RECID NO-UNDO.

CANCEL-SIGNED:
DO TRANSACTION 
   ON ERROR  UNDO CANCEL-SIGNED,RETURN "ERROR"
   ON ENDKEY UNDO CANCEL-SIGNED,RETURN "ERROR"
   ON STOP   UNDO CANCEL-SIGNED,RETURN "ERROR"
   ON QUIT   UNDO CANCEL-SIGNED,RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   IF GL_Develop THEN DO:
      OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + "KCLCheck.prn") PAGED PAGE-SIZE 60.
      DISPLAY STREAM R-STREAM
       "CANCELLATION OF THE CHECK# " + CFLOWDET.ChkNo + " REF:" +
           STRING(CFLOWDET.CFYear,"9999") + "/" + LC_Station + "/" +
           SUBSTR(String(CFLOWTRN.CFDocNo,"99999999999"),5) + 
           " DATED: " + STRING(CFLOWTRN.CFDate,"99/99/9999") FORMAT "X(200)" SKIP
        " POSTED BY DOCUMENT:" STRING(LC_CheckDocNo,"9999/9999/9999999") FORMAT "X(200)" SKIP(1)
       "  Reference       Policy No         Serial# PIN-Seq      CY S Paid on           Total Due/CY             Paid/CY        Uncleared/CY Add.Discount/CY        Total Due/LC             Paid/LC        Uncleared/LC Add.Discount/LC"
       "  ---------       ---------         ------- -------      -- - ---------- ------------------- ------------------- ------------------- --------------- ------------------- ------------------- ------------------- ---------------"
         WITH FRAME UNP-HDR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 240.
      FOR EACH T-COMFILE:
          DELETE T-COMFILE.
      END.
   END.
   ASSIGN LR_WORK = RECID(CFLOWDET).
   FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN DO:
      IF LOCKED CFLOWDET THEN DO:
         MESSAGE "Check record is Locked by another User." SKIP(1) 
                 "        Please Try Sometimes Later" 
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Check record was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
      END.
      UNDO CANCEL-SIGNED, RETURN "ERROR".
   END.

   ASSIGN CFLOWDET.CFStatus = "C"
          LI_WORK = INTEGER(CFLOWDET.ChkNo).
   FIND OGCHK WHERE OGCHK.PIN         = CFLOWTRN.BankPIN   
                AND OGCHK.PIN_Seq     = CFLOWTRN.BankPINSeq
                AND OGCHK.CheckNo     = LI_WORK 
                EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE OGCHK THEN DO:
      IF LOCKED OGCHK THEN DO:
         MESSAGE "Check record is Locked by Another User!" SKIP
                 "Please try sometime later!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Check record was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO CANCEL-SIGNED,RETURN "ERROR".
   END.
   ASSIGN OGCHK.RecType     = "6"    /* Signed+Cancelled */
          LC_LogMsg = "Check No. " + TRIM(STRING(LI_Work,">>>>>>>>>>9")) + 
             " Bank A/c: " + Trim(String(OGCHK.PIN,">>>>>>>9")) + "-" + String(OGCHK.PIN_Seq, "99") +
             " WAS EXPLICITLY CANCELLED AFTER BEING SIGNED BY: " + CAPS(LC_SignedBy) + ", AND " +
             (IF LC_DeliveredTo = "" 
                 THEN "NOT YET DELIVERED."
                 ELSE "WAS DELIVERED TO: " + LC_DeliveredTo).
   RUN DBSysLog IN DQ-LIB1 ("Acc","KclSignedCk",56, LC_LogMsg).

   /* Reverse Bank Credit A/c Document */
   FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = SUBSTR(LC_CheckDocNo,1,4)
                   AND GLDOCHDR.Station_No  = INTEGER(SUBSTR(LC_CheckDocNo,5,4))
                   AND GLDOCHDR.Doc_No      = INTEGER(SUBSTR(LC_CheckDocNo,9))
                    NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN DO:
      MESSAGE "Bank Credit A/c Document was Not Found!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO CANCEL-SIGNED, RETURN "ERROR".
   END.
   RUN acc\gl\Doc-Revr.p (RECID(GLDOCHDR), OUTPUT LC_Work, OUTPUT LR_OrgWork).
   IF RETURN-VALUE = "ERROR" THEN DO:
      UNDO CANCEL-SIGNED,RETURN "ERROR".
   END.

   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_OrgWork EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN DO:
      MESSAGE "Reversed Document is not available!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      UNDO CANCEL-SIGNED,RETURN "ERROR".
   END.
   ASSIGN GLDOCHDR.Doc_Desc = "Cancellation of a Check" + chr(10) + GLDOCHDR.Doc_Desc
          OGCHK.Acop_Refer  = OGCHK.Acop_Refer  + "|" + GLDOCHDR.Fiscal_Year + STRING(GLDOCHDR.Station_No,"9999") + STRING(GLDOCHDR.Doc_No)
          CFLOWDET.SignedBy = CFLOWDET.SignedBy + "|" + GLDOCHDR.Fiscal_Year + STRING(GLDOCHDR.Station_No,"9999") + STRING(GLDOCHDR.Doc_No).

   /* Reverse Original A/c Document */
   RUN acc\gl\Doc-Revr.p (LR_OrgDocRecID, OUTPUT LC_Work, OUTPUT LR_Work).
   IF RETURN-VALUE = "ERROR" THEN DO:
      UNDO CANCEL-SIGNED,RETURN "ERROR".
   END.

   FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_Work EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN DO:
      MESSAGE "Reversed Document is not available!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      UNDO CANCEL-SIGNED,RETURN "ERROR".
   END.
   ASSIGN GLDOCHDR.Doc_Desc = "Cancellation of a Check" + chr(10) + GLDOCHDR.Doc_Desc
          LR_HdrRecID = LR_Work
          OGCHK.Acop_Refer  = OGCHK.Acop_Refer  + "|" + GLDOCHDR.Fiscal_Year + STRING(GLDOCHDR.Station_No,"9999") + STRING(GLDOCHDR.Doc_No)
          CFLOWDET.SignedBy = CFLOWDET.SignedBy + "|" + GLDOCHDR.Fiscal_Year + STRING(GLDOCHDR.Station_No,"9999") + STRING(GLDOCHDR.Doc_No).
   
   FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear     = CFLOWDET.CFYear
                       AND CFLOWSTL.CFDocNo    = CFLOWDET.CFDocNo 
                       AND CFLOWSTL.ReferCode <> "#ACC" 
                       AND CFLOWSTL.ReferCode <> "STP#" NO-LOCK:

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
          UNDO CANCEL-SIGNED,RETURN "ERROR".
       END.    
       IF GL_Develop THEN
          RUN DisplayUnpaid ("B").
       IF UNPAID.Prm_Status = "P" THEN DO:
          IF UNPAID.ReferCode  = "POL#" OR 
             UNPAID.ReferCode  = "REF#" THEN DO:
              ASSIGN Ld_UnpaidDate = UNPAID.PaidDate.
             /*RUN UpdateCOMFYL. req#14665*/  RUN Create-NegCom.
             IF RETURN-VALUE <> "" THEN
                UNDO CANCEL-SIGNED, RETURN "COMFYL".
          END.
          ELSE DO:
             IF UNPAID.ReferCode = "COM#" THEN DO:
                FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF NOT AVAILABLE COMBRD THEN UNDO CANCEL-SIGNED, RETURN "COMBRD".
                ASSIGN COMBRD.BrdStatus = "U".
                FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
             END.
          END.
       END.
       ASSIGN UNPAID.PaidFC = UNPAID.PaidFC - CFLOWSTL.FCPaid
              UNPAID.PaidLC = UNPAID.PaidLC - CFLOWSTL.LCPaid
              UNPAID.Prm_Status = "U"
              UNPAID.PaidDate   = ?.
       IF GL_Develop THEN
          RUN DisplayUnpaid ("").
   END.
   IF GL_Develop THEN DO:
      RUN DumpComFile.
      OUTPUT STREAM R-STREAM CLOSE.
      LL_WORK = no.
      MESSAGE " ROLL-BACK OPTION" SKIP(1)
              "Commit Transaction?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN DO:
         RUN acc\gl\R-AcDoc.p (LR_OrgWork, OUTPUT LC_WORK).
         RUN util\ViewFilD.w (LC_WORK).
         RUN acc\gl\R-AcDoc.p (LR_HdrRecID, OUTPUT LC_WORK).
         RUN util\ViewFilD.w (LC_WORK).
         RUN util\ViewFilD.w (GC_Dir + "KCLCheck.prn").
         UNDO CANCEL-SIGNED, RETURN "ABORTED-BY-USER".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CANCL_CHK MAIN-WIN 
PROCEDURE CANCL_CHK :
/* -----------------------------------------------------------
  Purpose: CANCEL CHECK 
-------------------------------------------------------------*/
CANCL-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO CANCL-LOOP,RETURN "ERROR"
   ON ENDKEY UNDO CANCL-LOOP,RETURN "ERROR"
   ON STOP   UNDO CANCL-LOOP,RETURN "ERROR"
   ON QUIT   UNDO CANCL-LOOP,RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   ASSIGN LR_WORK = RECID(CFLOWDET).
   FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN DO:
      IF LOCKED CFLOWDET THEN DO:
         MESSAGE "Settlement Detail record is Locked by Another User!" SKIP 
                 "Please try sometimes later!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Settlement Detail record was Not Found!" SKIP(1) 
            VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO CANCL-LOOP,RETURN "ERROR".
   END.
   ASSIGN CFLOWDET.CFStatus = "C"
          CFLOWDET.CFToBe   = " ".

   IF LI_SHOW > 0 THEN DO:
      ASSIGN LI_WORK = INTEGER(CFLOWDET.ChkNo).
      FIND OGCHK WHERE OGCHK.PIN         = CFLOWTRN.BankPIN    AND 
                       OGCHK.PIN_Seq     = CFLOWTRN.BankPINSeq AND
                       OGCHK.CheckNo     = LI_WORK 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE OGCHK THEN DO:
         IF LOCKED OGCHK THEN DO:
            MESSAGE "Check record is Locked by Another User!" SKIP
                    "Please try sometime later!" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
         ELSE DO:
            MESSAGE "Check record was Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
         END.
         UNDO CANCL-LOOP,RETURN "ERROR".
      END.
      ASSIGN OGCHK.RecType     = "3"
             LC_LogMsg = "Check No. " + TRIM(STRING(LI_Work,">>>>>>>>>>9")) + 
                 " Bank A/c: " + Trim(String(OGCHK.PIN,">>>>>>>9")) + "-" + String(OGCHK.PIN_Seq, "99") +
                 " WAS EXPLICITLY CANCELLED".
      RUN DBSysLog IN DQ-LIB1 ("Acc","IssuedCheck",36, LC_LogMsg).
   END.
   ELSE DO:
      ASSIGN LC_LogMsg = "Payment by Check Drawn on" + 
                 " Bank A/c: " + Trim(String(CFLOWTRN.BankPIN,">>>>>>>9")) + "-" + String(CFLOWTRN.BankPINSeq, "99") +
                 " WAS EXPLICITLY CANCELLED BEFORE ISSUANCE.".
      RUN DBSysLog IN DQ-LIB1 ("Acc","IssuedCheck",36, LC_LogMsg).
   END.
 
   RUN acc\gl\doc-revr.p (INPUT RECID(GLDOCHDR), OUTPUT LC_Work, OUTPUT LR_Work).
   IF RETURN-VALUE = "ERROR" THEN DO:
      UNDO CANCL-LOOP,RETURN "ERROR".
   END.
   ELSE DO:
      FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_Work EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE GLDOCHDR THEN DO:
         MESSAGE "Reversed Document is not available!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         UNDO CANCL-LOOP,RETURN "ERROR".
      END.
      ASSIGN GLDOCHDR.Doc_Desc = GLDOCHDR.Doc_Desc + chr(13) + chr(10) + "Cancellation of a Check"
             LR_HdrRecID = LR_Work.
      IF LI_SHOW > 0 THEN 
         ASSIGN OGCHK.Acop_Refer = GLDOCHDR.Fiscal_Year + STRING(GLDOCHDR.Station_No,"9999") + STRING(GLDOCHDR.Doc_No).
   END.

   FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear     = CFLOWDET.CFYear
                       AND CFLOWSTL.CFDocNo    = CFLOWDET.CFDocNo 
                       AND CFLOWSTL.ReferCode <> "#ACC" 
                       AND CFLOWSTL.ReferCode <> "STP#" NO-LOCK:

       FIND UNPAID WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode
                     AND UNPAID.SerialNo  = CFLOWSTL.SerialNo
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE UNPAID THEN DO:
          IF LOCKED UNPAID THEN DO:
             MESSAGE "Unpaid record is Locked by Another User!" SKIP
                     "Please try sometimes later!" SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
          END.
          ELSE DO:
             MESSAGE "Unpaid record was Not Found!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.      
          END.
          UNDO CANCL-LOOP,RETURN "ERROR".
       END.                       

       ASSIGN UNPAID.PaidFC      = UNPAID.PaidFC - CFLOWSTL.FCPaid
              UNPAID.PaidLC      = UNPAID.PaidLC - CFLOWSTL.LCPaid
              UNPAID.UnclearedFC = UNPAID.UnclearedFC - CFLOWSTL.FCPaid
              UNPAID.UnclearedLC = UNPAID.UnclearedLC - CFLOWSTL.LCPaid.

       IF UNPAID.UnclearedFC = 0 THEN ASSIGN UNPAID.Prm_Status = "U"
                                             UNPAID.PaidDate   = ?.
       /* In case of check cancellation of a Down Payment */
       IF UNPAID.ReferCode = "PAR#" AND UNPAID.PaidFC = UNPAID.TotalFC THEN UNPAID.Prm_Status = "C".
   END.
   
   IF LI_SHOW = 1 THEN DO:
      RUN JournalQuery.
      GET FIRST JOURNAL-BRW.
      IF NOT AVAILABLE CFLOWDET THEN DO:
         ASSIGN LR_WORK = RECID(BANKAC).
         FIND BANKAC WHERE RECID(BANKAC) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE BANKAC THEN DO:
            IF LOCKED BANKAC THEN DO:
               MESSAGE "Bank a/c record is Locked by Another User!" SKIP 
                       "Please try sometimes later!" SKIP(1)
                  VIEW-AS ALERT-BOX INFORMATION.
            END.
            ELSE DO:
               MESSAGE "Could Not Find Bank a/c record!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
            END.
            UNDO CANCL-LOOP,RETURN "ERROR".
         END.
         ASSIGN BANKAC.IssuingStatus = "1".
      END.     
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckSigningLevel MAIN-WIN 
PROCEDURE CheckSigningLevel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_First   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Second  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_SignLvl AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PL_OK      AS LOG  NO-UNDO.

DEF VAR LC_Signatures           AS CHAR NO-UNDO.

ASSIGN PL_OK = yes
       LC_Signatures = "".
FIND USERS WHERE USERS.User_Id = PC_First NO-LOCK NO-ERROR.
IF AVAILABLE USERS THEN LC_Signatures = (IF USERS.UserSCode = "" THEN "Z" ELSE USERS.UserSCode).
FIND USERS WHERE USERS.User_Id = PC_Second NO-LOCK NO-ERROR.
IF AVAILABLE USERS THEN LC_Signatures = LC_Signatures + 
                                        (IF USERS.UserSCode = "" THEN "Z" ELSE USERS.UserSCode).
IF SUBSTR(LC_Signatures,1,1) <= PC_SignLvl OR
   SUBSTR(LC_Signatures,2,1) <= PC_SignLvl THEN RETURN "".

PL_OK = no.
MESSAGE "Signatures as Entered Cannot Sign this Check!" SKIP(1)
        "At Least a Signature [" PC_SignLvl "] is Required." SKIP(1)
   VIEW-AS ALERT-BOX ERROR.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanChecks MAIN-WIN 
PROCEDURE CleanChecks :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-CHECKS:
       DELETE T-CHECKS.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create-NegCom MAIN-WIN 
PROCEDURE Create-NegCom :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
NegCOMFILE-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO NegCOMFILE-LOOP, RETURN "ERROR"
   ON ENDKEY UNDO NegCOMFILE-LOOP, RETURN "ERROR"
   ON STOP   UNDO NegCOMFILE-LOOP, RETURN "ERROR"
   ON QUIT   UNDO NegCOMFILE-LOOP, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   DEF VAR  iComVal AS INTEGER NO-UNDO.
   DEF BUFFER BCOMFILE FOR COMFILE.
   
   IF Ld_UnpaidDate = ?  THEN RETURN "Error" .
   iComVal = YEAR(Ld_UnpaidDate) * 100 + MONTH(Ld_UnpaidDate).
   FOR EACH COMFILE WHERE COMFILE.ComSerNo = SUBFYL.Sub_SerNo
                      AND COMFILE.RecType < "3"
                      AND COMFILE.COMVALUE = iComVal:
   
       FIND  COMBRD WHERE COMBRD.BRDDATE  = iComVal 
                      AND COMBRD.AGT_CODE = COMFILE.AGT_CODE
                      AND COMBRD.CUR_CODE = COMFILE.CUR_CODE NO-LOCK NO-ERROR.
       IF GL_Develop THEN DO:
          CREATE T-COMFILE.
          BUFFER-COPY   COMFILE
                   TO T-COMFILE.
       END.
       IF NOT AVAIL COMBRD THEN DO:
          DELETE COMFILE.
       END.
       ELSE DO:
          CREATE BCOMFILE.
          BUFFER-COPY   COMFILE
                   TO   BCOMFILE
               ASSIGN   BCOMFILE.COMVALUE    = YEAR(TODAY) * 100 + MONTH(TODAY)
                        BCOMFILE.RECTYPE     = ENTRY(LOOKUP(COMFILE.RECTYPE,"0,1,2"),"A,B,C") 
                        BCOMFILE.FC_ComAmt   = -1 * COMFILE.FC_ComAmt 
                        BCOMFILE.FC_Discount = -1 * COMFILE.FC_Discount 
                        BCOMFILE.LC_ComAmt   = -1 * COMFILE.LC_ComAmt 
                        BCOMFILE.LC_Discount = -1 * COMFILE.LC_Discount.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeliveredTo MAIN-WIN 
PROCEDURE DeliveredTo :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_ChkAmt AS CHAR NO-UNDO.
DEF VAR LC_BankAc AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = OGCHK.DeliveredTo
          LC_ChkAmt = " (Amount: " + CURRENCY.Cur_Short + " " + 
                      Trim(String(Absolute(CFLOWDET.CheckAmt),">>>,>>>,>>>,>>9.99<")) + ")"
          LC_BankAc = Trim(String(CFLOWDET.Drawee,">>>>>>>9")) + "-" + String(CFLOWTRN.BankPINSeq, "99").
   RUN util\InpChar.w ("Delivered to",
                       "Check Delivery...",
                       "X(50)",
                       ("Please Enter the Name of the Person to whom was Delivered the Check No." +
                        CFLOWDET.ChkNo + " Drawn on: " + LC_BankAc + LC_ChkAmt),
                       INPUT-OUTPUT LC_Work,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work OR 
      (LC_Work = OGCHK.DeliveredTo) THEN RETURN "".
   IF LC_Work = "" THEN DO:
      MESSAGE "Name of Receipient is Mandatory." SKIP(1)
              "Transaction was not Completed!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "".
   END.
   DELIVERY-LOOP:
   DO TRANSACTION 
      ON ERROR  UNDO DELIVERY-LOOP, RETURN "ERROR"
      ON ENDKEY UNDO DELIVERY-LOOP, RETURN "ERROR"
      ON STOP   UNDO DELIVERY-LOOP, RETURN "ERROR"
      ON QUIT   UNDO DELIVERY-LOOP, RETURN "ERROR"
      WITH FRAME MAIN-FRAME:
      ASSIGN LC_ChkAmt = " (Amount: " + CURRENCY.Cur_Short + " " + 
                         Trim(String(Absolute(CFLOWDET.CheckAmt),">>>>>>>>>>>9.99<")) + ")".
      IF OGCHK.DeliveredTo <> "" AND
         OGCHK.DeliveredTo <> LC_Work THEN DO:
         ASSIGN LI_Work = 25
                LC_LogMsg = "Check No. " + CFLOWDET.ChkNo + " Drawn on: " + LC_BankAc + LC_ChkAmt + 
                     " Receipient Changed from: " + OGCHK.DeliveredTo + 
                     " To: " + LC_Work.
      END.
      ELSE DO:
         ASSIGN LI_Work   = 15
                LC_LogMsg = "Check No. " + CFLOWDET.ChkNo + " Drawn on: " + LC_BankAc + LC_ChkAmt + " Delivered to: " + LC_Work.
      END.
      RUN DBSysLog IN DQ-LIB1 ("Acc", "IssuedCheck", LI_Work, LC_LogMsg).
      FIND OGCHK WHERE OGCHK.PIN         = CFLOWTRN.BankPIN    AND 
                       OGCHK.PIN_Seq     = CFLOWTRN.BankPINSeq AND
                       OGCHK.CheckNo     = INTEGER(CFLOWDET.ChkNo)
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

      IF NOT AVAILABLE OGCHK THEN DO:
         IF LOCKED OGCHK THEN DO:
            MESSAGE "Check record is Locked by Another User!" SKIP
                    "Please try sometimes later." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
         ELSE DO:
            MESSAGE "Check record was Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
         END.
         UNDO DELIVERY-LOOP, RETURN "ERROR".         
      END.
      ASSIGN OGCHK.RecType     = "5"   /* Delivered */
             OGCHK.DeliveredTo = LC_Work.
      FIND OGCHK WHERE OGCHK.PIN     = CFLOWTRN.BankPIN    AND 
                       OGCHK.PIN_Seq = CFLOWTRN.BankPINSeq AND
                       OGCHK.CheckNo = INTEGER(CFLOWDET.ChkNo) NO-LOCK NO-ERROR.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisplayUnpaid MAIN-WIN 
PROCEDURE DisplayUnpaid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_String   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   DISPLAY STREAM R-STREAM
           PC_String        NO-LABEL FORMAT "X(1)" WHEN no
           UNPAID.ReferCode + " " + TRIM(STRING(UNPAID.SerialNo)) 
                            COLUMN-LABEL "Reference" FORMAT "X(15)" WHEN PC_String <> ""
           UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No))
                            COLUMN-LABEL "Policy No" FORMAT "X(15)" WHEN PC_String <> ""
           UNPAID.ReferNo   COLUMN-LABEL "Serial#" FORMAT ">>>>>>>>>" WHEN PC_String <> ""
           TRIM(STRING(UNPAID.PIN)) + "-" + TRIM(STRING(UNPAID.PINSeq,">99"))
                            COLUMN-LABEL "PIN-Seq" FORMAT "X(12)" WHEN PC_String <> ""
           UNPAID.Cur_Code      COLUMN-LABEL "CY" FORMAT "99" WHEN PC_String <> ""
           UNPAID.Prm_Status    COLUMN-LABEL "S" FORMAT "X(1)"
           UNPAID.PaidDate      COLUMN-LABEL "Paid on" FORMAT "99/99/9999"
           UNPAID.TotalFC       COLUMN-LABEL "Total Due/CY"
           UNPAID.PaidFC        COLUMN-LABEL "Paid/CY"
           UNPAID.UnclearedFC   COLUMN-LABEL "Uncleared/CY" WHEN UNPAID.UnclearedFC <> 0
           UNPAID.AddDiscountFC COLUMN-LABEL "Add.Discount/CY" WHEN UNPAID.AddDiscountFC <>0
           UNPAID.TotalLC       COLUMN-LABEL "Total Due/LC"
           UNPAID.PaidLC        COLUMN-LABEL "Paid/LC"
           UNPAID.UnclearedLC   COLUMN-LABEL "Uncleared/LC" WHEN UNPAID.UnclearedLC <> 0
           UNPAID.AddDiscountLC COLUMN-LABEL "Add.Discount/LC" WHEN UNPAID.AddDiscountLC <> 0
      WITH FRAME UNPAID-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpComFile MAIN-WIN 
PROCEDURE DumpComFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISPLAY STREAM R-STREAM
           "" SKIP(1)
           "The Following COMMISSION Records were Deleted:" SKIP(1)
      WITH FRAME COM1-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 240.
   FOR EACH T-COMFILE:
       DISPLAY STREAM R-STREAM
               T-COMFILE.ComSerNo     COLUMN-LABEL "Com. s/n"
               T-COMFILE.RecType      COLUMN-LABEL "T"
               T-COMFILE.ComValue     COLUMN-LABEL "YrMonth"
               T-COMFILE.Agt_Code     COLUMN-LABEL "Agnt"
               T-COMFILE.Cur_Code     COLUMN-LABEL "CY"
               T-COMFILE.ComType      COLUMN-LABEL "C"
               T-COMFILE.FC_ComAmt    COLUMN-LABEL "Amount /CY"
               T-COMFILE.FC_Discount  COLUMN-LABEL "Discount /CY" WHEN T-COMFILE.FC_Discount <> 0
               T-COMFILE.LC_ComAmt    COLUMN-LABEL "Amount /LC"
               T-COMFILE.LC_Discount  COLUMN-LABEL "Discount /LC" WHEN T-COMFILE.LC_Discount <> 0
               T-COMFILE.ComRate      COLUMN-LABEL "Com %"
               T-COMFILE.AppliedRate  COLUMN-LABEL "A-Com"
               T-COMFILE.IntRate      COLUMN-LABEL "Intr%" WHEN T-COMFILE.IntRate <> 0
               T-COMFILE.OvrRate      COLUMN-LABEL "Ovr %" WHEN T-COMFILE.OvrRate <> 0
               T-COMFILE.SrcAgt       COLUMN-LABEL "S-Agt" WHEN T-COMFILE.SrcAgt <> T-COMFILE.Agt_Code
               T-COMFILE.ComStatus    COLUMN-LABEL "S"
          WITH FRAME COM2-FRAME DOWN NO-BOX STREAM-IO WIDTH 240.
   END.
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
  DISPLAY SEL-CurList LI_PIN LI_Accno LC_FullName LC_Editor LC_ACstat LC_Station 
          LC_Cashier 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE STATIONS THEN 
    DISPLAY STATIONS.AcceptCash STATIONS.PayCash STATIONS.AccountSettle 
          STATIONS.CheckPayment STATIONS.CashName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Find B_Reports B_Help B_Done SEL-CurList LI_Show STATIONS.AcceptCash 
         STATIONS.PayCash STATIONS.AccountSettle STATIONS.CheckPayment LI_PIN 
         LI_Accno JOURNAL-BRW LC_Editor 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LI_bkpin LI_bkAccno LC_curdes LC_Editor LI_nmbrofchk LD_bkBal 
          LC_bkACstat 
      WITH FRAME MODIFY-CHECK IN WINDOW MAIN-WIN.
  IF AVAILABLE BANKAC THEN 
    DISPLAY BANKAC.CheckBooks 
      WITH FRAME MODIFY-CHECK IN WINDOW MAIN-WIN.
  IF AVAILABLE CFLOWDET THEN 
    DISPLAY CFLOWDET.CFDocNo CFLOWDET.CFSeq CFLOWDET.CheckAmt CFLOWDET.Drawer 
      WITH FRAME MODIFY-CHECK IN WINDOW MAIN-WIN.
  ENABLE LI_bkpin LI_bkAccno B_OK_MODCHK B_Cancel_MODCHK LC_Editor 
         BANKAC.CheckBooks 
      WITH FRAME MODIFY-CHECK IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MODIFY-CHECK}
  FRAME MODIFY-CHECK:SENSITIVE = NO.
  DISPLAY LI_STARTCHKNO LI_CESSNO LI_TOTNBRCHK LI_REMNBRCHK 
      WITH FRAME ISSUE-CHECKS IN WINDOW MAIN-WIN.
  IF AVAILABLE BANKAC THEN 
    DISPLAY BANKAC.PIN BANKAC.PIN_Seq BANKAC.CheckBooks BANKAC.BankAccNo 
      WITH FRAME ISSUE-CHECKS IN WINDOW MAIN-WIN.
  ENABLE BANKAC.CheckBooks B_OK_ISSUE B_Cancel_ISSUE 
      WITH FRAME ISSUE-CHECKS IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ISSUE-CHECKS}
  DISPLAY LI_CHKAMT LC_curdes LC_bkName LC_SIGN_1 LC_SIGN_2 LC_UserName1 
          LC_UserName2 
      WITH FRAME Sign_Check IN WINDOW MAIN-WIN.
  IF AVAILABLE CFLOWDET THEN 
    DISPLAY CFLOWDET.ChkNo CFLOWDET.Drawer 
      WITH FRAME Sign_Check IN WINDOW MAIN-WIN.
  IF AVAILABLE CFLOWTRN THEN 
    DISPLAY CFLOWTRN.BankPIN CFLOWTRN.BankPINSeq 
      WITH FRAME Sign_Check IN WINDOW MAIN-WIN.
  ENABLE Bn_Signedby Bn_Signedby2 LC_SIGN_1 LC_SIGN_2 B_Cancel_SIGN B_OK_SIGN 
      WITH FRAME Sign_Check IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-Sign_Check}
  FRAME Sign_Check:SENSITIVE = NO.
  DISPLAY LI_VbkPIN LI_VbkAccno LI_voidchkno LI_REMNBRCHK 
      WITH FRAME VOID-CHECK IN WINDOW MAIN-WIN.
  IF AVAILABLE BANKAC THEN 
    DISPLAY BANKAC.BankAccNo BANKAC.CheckBooks 
      WITH FRAME VOID-CHECK IN WINDOW MAIN-WIN.
  ENABLE LI_VbkPIN LI_VbkAccno LI_voidchkno B_OK_VOID B_Cancel_VOID 
         BANKAC.CheckBooks 
      WITH FRAME VOID-CHECK IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-VOID-CHECK}
  FRAME VOID-CHECK:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCheckSource MAIN-WIN 
PROCEDURE GetCheckSource :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  IF BANKAC.CheckSource = BANKAC.PIN_Seq THEN
     FIND B-BANKAC WHERE RECID(B-BANKAC) = RECID(BANKAC) NO-LOCK NO-ERROR.
  ELSE
     FIND B-BANKAC WHERE B-BANKAC.PIN     = BANKAC.PIN 
                     AND B-BANKAC.PIN_Seq = BANKAC.CheckSource NO-LOCK NO-ERROR.
  IF NOT AVAILABLE B-BANKAC THEN DO:
     MESSAGE "Could Not Find Checks Source Account!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ISSU_CHKS MAIN-WIN 
PROCEDURE ISSU_CHKS :
/* -----------------------------------------------------------
  Purpose: ISSUE CHECKS NUMBERS 1 OR MANY    
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
ISSU-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO ISSU-LOOP, RETURN "ERROR"
   ON ENDKEY UNDO ISSU-LOOP, RETURN "ERROR"
   ON STOP   UNDO ISSU-LOOP, RETURN "ERROR"
   ON QUIT   UNDO ISSU-LOOP, RETURN "ERROR"
   WITH FRAME ISSUE-CHECKS:

   IF LI_TOTNBRCHK = 0 THEN DO:
      MESSAGE "Invalid Number of checks!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      UNDO ISSU-LOOP, RETURN "ERROR".         
   END.
   
   ASSIGN LR_WORK  = RECID(BANKAC).
   FIND BANKAC WHERE RECID(BANKAC) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE BANKAC THEN DO:
      IF LOCKED BANKAC THEN DO:
         MESSAGE "Bank a/c Record is Locked by another User" SKIP
                 "Please try sometimes later!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
        MESSAGE "Bank a/c Record was Not Found!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO ISSU-LOOP,RETURN "ERROR".         
   END.

   ASSIGN BANKAC.LastSession   = LI_CESSNO
          BANKAC.IssuingStatus = (IF BANKAC.CheckBooks = "1" THEN "1" ELSE "2").
          LR_WORK  = RECID(B-BANKAC).

   FIND B-BANKAC WHERE RECID(B-BANKAC) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-BANKAC THEN DO:
      IF LOCKED B-BANKAC THEN DO:
         MESSAGE "Bank a/c Record is Locked by another User" SKIP
                 "Please try sometimes later!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
        MESSAGE "Bank a/c Record was Not Found!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO ISSU-LOOP,RETURN "ERROR".         
   END.
   ASSIGN B-BANKAC.CheckNo = B-BANKAC.CheckNo + LI_TOTNBRCHK
          B-BANKAC.NbrUsed = B-BANKAC.NbrUsed + LI_TOTNBRCHK
          LI_WORK = 0.
       
   IF LI_TOTNBRCHK > 1 THEN GET FIRST JOURNAL-BRW.

   DO WHILE LI_WORK < LI_TOTNBRCHK AND AVAILABLE CFLOWDET:

      ASSIGN LR_WORK = RECID(CFLOWDET).
      FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CFLOWDET THEN DO:
         IF LOCKED CFLOWDET THEN DO:
            MESSAGE "Settlement Detail Record is Locked by another User" SKIP
                    "Please try sometimes later." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
         ELSE DO:
            MESSAGE "Could Not Find Settlement Detail Record!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
         END.
         UNDO ISSU-LOOP,RETURN "ERROR".         
      END.
      ASSIGN CFLOWDET.ChkNo         = STRING(LI_STARTCHKNO)
             CFLOWDET.ClearSession  = LI_CESSNO
             CFLOWDET.ValueDate     = TODAY 
             CFLOWDET.CFToBe        = (IF B-BANKAC.CheckBooks = "1" THEN "S" ELSE "P").
      CREATE OGCHK.
      ASSIGN OGCHK.PIN         = CFLOWTRN.BankPIN
             OGCHK.PIN_Seq     = CFLOWTRN.BankPINSeq
             OGCHK.RecType     = "1"
             OGCHK.CheckNo     = LI_STARTCHKNO
             OGCHK.CheckDate   = TODAY
             OGCHK.StlDocNo    = STRING(CFLOWDET.CFYear,"9999") +
                                 STRING(CFLOWDET.CFDocNo,"99999999999")
             OGCHK.User_No     = GI_UserNo.

      ASSIGN LI_STARTCHKNO = LI_STARTCHKNO + 1
             LI_WORK = LI_WORK + 1.
      GET NEXT JOURNAL-BRW.      
   END.
   FIND CURRENT   BANKAC NO-LOCK NO-ERROR.
   FIND CURRENT B-BANKAC NO-LOCK NO-ERROR.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE JournalQuery MAIN-WIN 
PROCEDURE JournalQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_FromPIN  AS INT NO-UNDO.
DEF VAR LI_ToPIN    AS INT NO-UNDO.
IF LI_PIN = 0 THEN 
   ASSIGN LI_FromPIN = 0
          LI_ToPIN = 99999999.
ELSE
   ASSIGN LI_FromPIN = LI_PIN
          LI_ToPIN = LI_PIN.

CASE LI_Show:
     WHEN 0 THEN DO:
          OPEN QUERY JOURNAL-BRW
                 FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = "P"
                                     AND CFLOWDET.BankNo = 0
                                     AND CFLOWDET.Drawee >= LI_FromPIN
                                     AND CFLOWDET.Drawee <= LI_ToPIN
                                     AND CFLOWDET.Cur_Code >= LC_FromCur
                                     AND CFLOWDET.Cur_Code <= LC_ToCur 
                                     AND CFLOWDET.ClearSession = 0
                                     AND CFLOWDET.CFToBe = ""
                                     AND CFLOWDET.CFMode = "K" 
                                     USE-INDEX CHKSTATUS NO-LOCK,
                     EACH CFLOWTRN OF CFLOWDET NO-LOCK,
                     EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
     WHEN 1 THEN DO:
          OPEN QUERY JOURNAL-BRW
                 FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = "P"
                                     AND CFLOWDET.BankNo = 0
                                     AND CFLOWDET.Drawee >= LI_FromPIN
                                     AND CFLOWDET.Drawee <= LI_ToPIN
                                     AND CFLOWDET.Cur_Code >= LC_FromCur
                                     AND CFLOWDET.Cur_Code <= LC_ToCur 
                                     AND CFLOWDET.ClearSession > 0
                                     AND CFLOWDET.CFToBe = "P"
                                     AND CFLOWDET.CFMode = "K"
                                     USE-INDEX CHKSTATUS NO-LOCK,
                     EACH CFLOWTRN OF CFLOWDET NO-LOCK,
                     EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
     WHEN 2 THEN DO:
          OPEN QUERY JOURNAL-BRW
                 FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = "P"
                                     AND CFLOWDET.BankNo = 0
                                     AND CFLOWDET.Drawee >= LI_FromPIN
                                     AND CFLOWDET.Drawee <= LI_ToPIN
                                     AND CFLOWDET.Cur_Code >= LC_FromCur
                                     AND CFLOWDET.Cur_Code <= LC_ToCur 
                                     AND CFLOWDET.ClearSession > 0
                                     AND CFLOWDET.CFToBe = "S"
                                     AND CFLOWDET.CFMode = "K"
                                     USE-INDEX CHKSTATUS NO-LOCK,
                     EACH CFLOWTRN OF CFLOWDET NO-LOCK,
                     EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
     WHEN 3 THEN DO:
          OPEN QUERY JOURNAL-BRW
                 FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = "I"
                                     AND CFLOWDET.BankNo = 0
                                     AND CFLOWDET.Drawee >= LI_FromPIN
                                     AND CFLOWDET.Drawee <= LI_ToPIN
                                     AND CFLOWDET.Cur_Code >= LC_FromCur
                                     AND CFLOWDET.Cur_Code <= LC_ToCur 
                                     AND CFLOWDET.ClearSession > 0
                                     AND CFLOWDET.CFToBe = ""
                                     AND CFLOWDET.CFMode = "K"
                                     USE-INDEX CHKSTATUS NO-LOCK,
                     EACH CFLOWTRN OF CFLOWDET NO-LOCK,
                     EACH CURRENCY OF CFLOWDET NO-LOCK.
      END.
     WHEN 4 THEN DO:
          OPEN QUERY JOURNAL-BRW
                 FOR EACH CFLOWDET WHERE CFLOWDET.CFStatus = "C"
                                     AND CFLOWDET.BankNo = 0
                                     AND CFLOWDET.Drawee >= LI_FromPIN
                                     AND CFLOWDET.Drawee <= LI_ToPIN
                                     AND CFLOWDET.Cur_Code >= LC_FromCur
                                     AND CFLOWDET.Cur_Code <= LC_ToCur 
                                     AND CFLOWDET.ClearSession >= 0
                                     AND CFLOWDET.CFToBe = ""
                                     AND CFLOWDET.CFMode = "K"
                                     USE-INDEX CHKSTATUS NO-LOCK,
                     EACH CFLOWTRN OF CFLOWDET NO-LOCK,
                     EACH CURRENCY OF CFLOWDET NO-LOCK.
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
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MODIFY-CHECK:

   ASSIGN LR_WORK = RECID(CFLOWDET).
   FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN DO:
      IF LOCKED CFLOWDET THEN DO:
         MESSAGE "Settlement Detail is Locked by Another User!" SKIP
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Settlement Detail record was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO MODIFY-LOOP,RETURN "ERROR".         
   END.
   ASSIGN CFLOWDET.Drawee = LI_bkpin.

   ASSIGN LR_WORK = RECID(CFLOWTRN).
   FIND CFLOWTRN WHERE RECID(CFLOWTRN) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CFLOWTRN THEN DO:
      IF LOCKED CFLOWTRN THEN DO:
         MESSAGE "Settlement Transaction Record is Locked by Another User!" SKIP
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Settlement Transaction was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO MODIFY-LOOP,RETURN "ERROR".         
   END.
   ASSIGN CFLOWTRN.BankPIN     = LI_bkpin
          CFLOWTRN.BankPINSeq  = LI_bkAccno.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnLeaveAcc MAIN-WIN 
PROCEDURE OnLeaveAcc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Accno
          LC_FullName = LC_BnkName.
   IF LI_PIN = 0 THEN DO: 
      ASSIGN LI_Accno = 0
             LI_Accno:SCREEN-VALUE = STRING(LI_Accno).
   END.
   IF LI_ACCNO <> 0 THEN DO:
      FIND ACCOUNTS WHERE ACCOUNTS.PIN = LI_PIN
                    AND ACCOUNTS.PIN_Seq = LI_ACCNO NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ACCOUNTS THEN DO:
         ASSIGN LI_Accno = 0
                LI_Accno:SCREEN-VALUE = STRING(LI_Accno).
         RUN Refresh_Box.         
         IF RETURN-VALUE = "TO-QUIT" THEN RETURN.         
         MESSAGE "Invalid Bank A/c Number!" SKIP(1) 
                  VIEW-AS ALERT-BOX ERROR.                
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY. 
      END.
      ELSE DO:
         ASSIGN LC_FullName = LC_BnkName + "/" + ACCOUNTS.Acc_Name.
      END.
   END.   
   ELSE DO:
      HIDE LC_PrintStatus IN FRAME MAIN-FRAME.
   END.
   IF LI_ACCNO <> 0 THEN DO:
      FIND BANKAC WHERE BANKAC.PIN = LI_PIN
                    AND BANKAC.PIN_Seq = LI_ACCNO NO-LOCK NO-ERROR.       
      ASSIGN LI_WORK = LOOKUP(ACCOUNTS.Cur_Code,STATIONS.CashCurList).
      IF NOT AVAILABLE BANKAC OR LI_WORK = 0 THEN DO:
         ASSIGN LC_FullName = "** Invalid A/C number ** ".
         DISPLAY LC_FullName WITH FRAME MAIN-FRAME.   
         RUN Refresh_Box.         
         IF RETURN-VALUE = "TO-QUIT" THEN RETURN.          
         MESSAGE "Invalid A/c no. or C/Y not Allowed, Press F1 for help." SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.                
         RETURN NO-APPLY.       
      END.
      ELSE DO:
          IF BANKAC.AccType <> "1" THEN DO:
             MESSAGE "Selected A/c Does Not Support Checks!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.                
             RETURN NO-APPLY.       
          END.
          ASSIGN SEL-CurList:SCREEN-VALUE = ENTRY(LI_WORK + 1,LC_CurList).
          APPLY "VALUE-CHANGED" TO SEL-CurList.
      END.
   END.
   DISPLAY LC_FullName WITH FRAME MAIN-FRAME.   
   IF LI_sav_accno <> LI_ACCNO THEN RUN OpenQuery.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnLeaveBank MAIN-WIN 
PROCEDURE OnLeaveBank :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  ASSIGN LI_PIN.
  IF LI_PIN = 0 THEN DO:
     ASSIGN LC_FullName = "".
     DISPLAY LC_FullName.
  END.
  ELSE DO:
       RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_FullName).
       IF RETURN-VALUE = "ERROR" THEN DO:
          ASSIGN  LC_FullName = "** Invalid Bank Pin number ** ".
          DISPLAY LC_FullName.
          RUN Refresh_Box.
          IF RETURN-VALUE = "TO-QUIT" THEN RETURN.
          MESSAGE "Invalid Bank Pin Number! Press F1 for help " VIEW-AS ALERT-BOX ERROR.
          APPLY "HELP" TO SELF.
          RETURN NO-APPLY. 
       END.
       FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
       IF PERSONS.GENDER <> "B" THEN DO:
          ASSIGN LC_FullName = "** Invalid Bank Pin number ** ".           
          DISPLAY LC_FullName.          
          RUN Refresh_Box.
          IF RETURN-VALUE = "TO-QUIT" THEN RETURN.
            MESSAGE "Invalid Bank Pin Number! Press F1 for help " 
                   VIEW-AS ALERT-BOX ERROR.
          RETURN NO-APPLY.       
       END.
    END.
    DISPLAY LC_FullName.
    ASSIGN LC_BnkName = LC_FullName.
    IF LI_sav_pin <> LI_PIN THEN RUN OpenQuery.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
   Purpose:
   -----------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_sav_pin   = LI_PIN
          LI_sav_accno = LI_ACCNO.
   IF LI_SHOW = 5 THEN DO:
      ASSIGN JOURNAL-BRW:VISIBLE = no.
      /* OPEN-QUERY-VOID-BRW */
      IF LI_PIN = 0 THEN DO:
         OPEN QUERY VOID-BRW 
              FOR EACH OGCHK WHERE OGCHK.RecType = "4" NO-LOCK,
                  EACH PERSONS  OF OGCHK NO-LOCK,
                  EACH ACCOUNTS OF OGCHK NO-LOCK.
      END.
      ELSE DO:
         IF LI_AccNo = 0 THEN DO:
            OPEN QUERY VOID-BRW 
                 FOR EACH OGCHK WHERE OGCHK.RecType = "4"
                                  AND OGCHK.PIN = LI_PIN NO-LOCK,
                     EACH PERSONS  OF OGCHK NO-LOCK,
                     EACH ACCOUNTS OF OGCHK NO-LOCK.
         END.
         ELSE DO:
            OPEN QUERY VOID-BRW 
                 FOR EACH OGCHK WHERE OGCHK.RecType = "4"
                                  AND OGCHK.PIN = LI_PIN 
                                  AND OGCHK.PIN_Seq = LI_ACCNO NO-LOCK,
                     EACH PERSONS  OF OGCHK NO-LOCK,
                     EACH ACCOUNTS OF OGCHK NO-LOCK.
         END.
      END.
      DISPLAY VOID-BRW WITH FRAME MAIN-FRAME.
      ENABLE VOID-BRW WITH FRAME MAIN-FRAME.
      GET FIRST VOID-BRW.
      IF AVAILABLE OGCHK THEN DO:
         REPOSITION VOID-BRW TO RECID RECID(OGCHK) NO-ERROR.
      END.
      APPLY "VALUE-CHANGED" TO VOID-BRW.
      APPLY "ENTRY" TO VOID-BRW.
      RUN UpdateButtons.
      ASSIGN LC_ACstat:VISIBLE   = no
             LD_CashBal:VISIBLE  = no
             RECT-16:VISIBLE     = no
             SEL-CurList:VISIBLE = no
             LC_Editor:VISIBLE   = no.
   END.
   ELSE DO:
      ASSIGN VOID-BRW:VISIBLE = no
          SEL-CurList:VISIBLE = yes
             RECT-16:VISIBLE  = yes.
      RUN JournalQuery.
      DISPLAY JOURNAL-BRW WITH FRAME MAIN-FRAME.
      ENABLE JOURNAL-BRW WITH FRAME MAIN-FRAME.
      GET FIRST JOURNAL-BRW.
      IF AVAILABLE CFLOWDET THEN DO:
         REPOSITION JOURNAL-BRW TO RECID RECID(CFLOWDET) NO-ERROR.
      END.
      APPLY "ENTRY" TO JOURNAL-BRW.      
      APPLY "VALUE-CHANGED" TO JOURNAL-BRW.
   END.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintCKDetails MAIN-WIN 
PROCEDURE PrintCKDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{acc\reports\CkDetail.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE print_report MAIN-WIN 
PROCEDURE print_report :
/* -----------------------------------------------------------
  Purpose: Print Selected Checks    
-------------------------------------------------------------*/
DO: 
/* REPORT DEFINITION: ****************************************/
&SCOPED-DEFINE PAGE_WIDTH   130
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE REP_TEMP     "OUTCHKS" + STRING(LI_SHOW) + ".PRN"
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

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM").

ASSIGN LC_head_1 = ENTRY(LI_SHOW + 1,"Not Issued Checks  ,Not Printed Checks ,Not Signed Checks  ,Issued Checks      ,Canceled Checks    ,Void Checks        ").
                                      
IF SEL-CurList <> "(ALL)" THEN 
      ASSIGN LC_head_1 = LC_head_1 + " - [ Currency : " + SEL-CurList + " ]".
 ELSE ASSIGN LC_head_1 = LC_head_1 + " - [ All Currencies. ]".

IF LC_FullName = "" THEN ASSIGN LC_head_2 = LC_FullName.
   ELSE IF LI_ACCNO = 0 THEN ASSIGN LC_head_2 = "Drawn on  : " + STRING(LI_PIN) +
                                                "  " + LC_FullName.
        ELSE                 ASSIGN LC_head_2 = "Drawn on  : " + STRING(LI_PIN) + 
                                    "-" + STRING(LI_ACCNO,"99") + 
                                    "  " + LC_FullName.

/* IF LI_SHOW = 2 THEN 
 IF LI_CESS_NO = 0 THEN ASSIGN LC_head_2 = LC_head_2 + " - [ All Cessions. ]".
 ELSE ASSIGN LC_head_2 = LC_head_2 + " - [ Cession number : " + 
                         STRING(LI_CESS_NO) + " ]". */

IF LC_head_2 <> "" THEN 
      ASSIGN LC_head_3 = "                                                                                               by   ".
 ELSE ASSIGN LC_head_3 = "                                           Drawn on Bank A/C number                              by   ".

OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/
   FORM HEADER  CAPS(GC_CoName)                 AT 1         FORMAT "X(45)" 
                "Date:"                         AT 85 
                LC_RepDate                                   FORMAT "X(10)"
                SKIP
                "List of Outgoing Checks"       AT 35
                "Page:"                         AT 85
                TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))    FORMAT "X(3)"
                SKIP
                "-----------------------"       AT 35 
                SKIP(1)
                "Option(s) : "                  AT 1      
                LC_head_1                       AT 13         FORMAT "X(70)"
                SKIP
                LC_head_2                       AT 1          FORMAT "X(90)"
                SKIP
                "----------------------------------------------------------------------------------------------------" AT 1
                "Document  Number  no. Check Amount    C/Y. Beneficiary                    Check No. Value Date Signed " AT 1
                LC_head_3                       AT 1          FORMAT "X(100)"
                "-------------------- ---------------- ---- ------------------------------ --------- ---------- -------" AT 1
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
   WITH FRAME REP-TOTAL-1 DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO.  

   FORM 
   WITH FRAME REP-TOTAL-2 DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO. 
             
/* END OF FORMS DEFINITION:   **************************************/

ASSIGN LI_NBR = 0
       LD_AMT = 0.
GET FIRST JOURNAL-BRW.
DO WHILE AVAILABLE CFLOWDET:

    ASSIGN LC_FILL = STRING(CFLOWDET.CFYear) + STRING(CFLOWDET.CFDocNo,"99999999999") + 
                     STRING(CFLOWDET.CFSeq,"99").
                     
    DISPLAY STREAM R-STREAM 
                   LC_FILL                     FORMAT "9999-9999-9999999-99" AT 1
                   ABSOLUTE(CFLOWDET.CheckAmt) FORMAT "->>>>,>>>,>>9.99<"   
                   CURRENCY.Cur_Short          FORMAT "X(4)"               
                   CFLOWDET.Drawer             FORMAT "X(30)"              
                   CFLOWDET.ChkNo              FORMAT "X(9)"               
                   CFLOWDET.ValueDate                                      
                   CFLOWDET.SignedBy           FORMAT "X(30)"
    WITH FRAME REP-Detail.

    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
    
    IF LC_head_2 = "" THEN 
       DO: 
         RUN lib\GetPName.p (CFLOWDET.Drawee, no, OUTPUT LC_ACNAME).
         FIND ACCOUNTS WHERE ACCOUNTS.PIN   = CFLOWDET.Drawee
                       AND ACCOUNTS.PIN_Seq = CFLOWTRN.BankPINSeq
                       NO-LOCK NO-ERROR.
         IF AVAILABLE ACCOUNTS THEN 
            ASSIGN LC_ACNAME = LC_ACNAME + "/" + ACCOUNTS.Acc_Name.
         DISPLAY STREAM R-STREAM 
            TRIM(STRING(CFLOWDET.Drawee)) + 
            "-" + STRING(CFLOWTRN.BankPINSeq,"99") +
            " " + LC_ACNAME FORMAT "X(58)" AT 44 WITH FRAME REP-Detail-2.
         DOWN STREAM R-STREAM  WITH FRAME REP-Detail-2.
       END.
    
    ASSIGN LI_NBR = LI_NBR + 1
           LD_AMT = LD_AMT + CFLOWDET.CheckAmt.
           
    GET NEXT JOURNAL-BRW.
END.

DISPLAY STREAM R-STREAM 
        "====================================================================================================" AT 1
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

/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.                                           Date: dd/mm/yyyy     
                                        List of Outgoing Checks                          Page: >>>9    
                                        -----------------------                                      
Option(s) : Not Issued Checks - Currency xxxx                                                         
Drawn on  : 9999999-99 xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.- Cession number >>>>>9                            
----------------------------------------------------------------------------------------------------
Document Number no. Check Amount    C/Y. Beneficiary                    Check No. Value Date Signed    
                                         Drawn on Bank A/C number                              by    
------------------ ---------------- ---- ------------------------------ --------- ---------- -------
9999-99-9999999-99 ->>>,>>>,>>9.99< XXXX xxxxxxxxx.xxxxxxxxx.xxxxxxxxx. xxxxxxxxx 99/99/9999 >>>>>9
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE print_repvoid MAIN-WIN 
PROCEDURE print_repvoid :
/* -----------------------------------------------------------
   Purpose: Print Void Checks    
   -----------------------------------------------------------*/
DO: 
/* REPORT DEFINITION: ****************************************/
&SCOPED-DEFINE PAGE_WIDTH   100
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE REP_TEMP     "VOIDCHK" + STRING(LI_SHOW) + ".PRN"

/* END REPORT DEFINITION.   *****************************************/

DEF OUTPUT PARAMETER P_Filename AS CHAR  NO-UNDO.

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_nbr          AS INTEGER                  NO-UNDO.
DEF VAR LC_ACNAME       AS CHAR                     NO-UNDO.

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM").

OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/
   FORM HEADER  CAPS(GC_CoName)                 AT 1         FORMAT "X(45)" 
                "Date:"                         AT 68 
                LC_RepDate                                   FORMAT "X(10)"
                SKIP
                "Page:"                         AT 68
                TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))    FORMAT "X(3)"
                SKIP
                "List of Outgoing Checks"       AT 35
                SKIP
                "-----------------------"       AT 35 
                SKIP(1)
                "-----------------------------------------------------------------------------------" AT 1
                "Bank A/C no. Description                              Check No. as of Date User no." AT 1
                "------------ ---------------------------------------- --------- ---------- --------" AT 1
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM 
   WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO. 

   FORM 
   WITH FRAME REP-TOTAL-1 DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO.  

   FORM 
   WITH FRAME REP-TOTAL-2 DOWN WIDTH {&PAGE_WIDTH}
             NO-LABELS NO-BOX USE-TEXT STREAM-IO. 
             
/* END OF FORMS DEFINITION:   **************************************/

ASSIGN LI_NBR     = 0
       LC_ACNAME  = "".
GET FIRST VOID-BRW.
DO WHILE AVAILABLE OGCHK:

    ASSIGN LC_FILL = STRING(OGCHK.PIN,">>>>>>>9") + "-" + 
                     STRING(OGCHK.PIN_Seq,"99") + "  " +
                     PERSONS.FirstName + " / " + ACCOUNTS.Acc_Name.

    IF LC_ACNAME = LC_FILL THEN ASSIGN LC_FILL = "".
       ELSE  ASSIGN LC_ACNAME = LC_FILL.
    
    DISPLAY STREAM R-STREAM LC_FILL             FORMAT "X(53)"  AT 1 
                            OGCHK.CheckNo       FORMAT ">>>>>>>>>"
                            OGCHK.CheckDate 
                            OGCHK.User_No       FORMAT ">>>>>>9"
    WITH FRAME REP-Detail.

    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
    
    ASSIGN LI_NBR = LI_NBR + 1.
           
    GET NEXT VOID-BRW.
END.

DISPLAY STREAM R-STREAM 
        "===================================================================================" AT 1
        WITH FRAME REP-TOTAL-1.
DOWN STREAM R-STREAM  WITH FRAME REP-TOTAL-1.

DISPLAY STREAM R-STREAM "Totals: " AT 1 
        LI_NBR FORMAT ">>>>>>>>9" WITH FRAME REP-TOTAL-2.
DOWN STREAM R-STREAM  WITH FRAME REP-TOTAL-2.
        
OUTPUT STREAM R-STREAM CLOSE.

END.

/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.                           Date: dd/mm/yyyy            
                                                                   Page: >>>>9                        
                                  List  of   Void  Checks                                              
                                  -----------------------                                      
                                                                                                    
-----------------------------------------------------------------------------------
Bank A/C no. Description                              Check No. as of Date User no.
------------ ---------------------------------------- --------- ---------- --------
99999999-99  xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx. xxxxxxxxx 99/99/9999  >>>>>9
===================================================================================
Totals: >>>>>>>>>9 

....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRNT_CHKS MAIN-WIN 
PROCEDURE PRNT_CHKS :
/* -----------------------------------------------------------
   Purpose: PRINT CHECKS 
   -----------------------------------------------------------*/
DEF VAR LL_Printed    AS LOG  NO-UNDO.
DEF VAR LC_Printed    AS CHAR NO-UNDO.
DEF VAR LI_Printed    AS INT  NO-UNDO.
DEF VAR LC_PrintProg  AS CHAR NO-UNDO.
DO:
  ASSIGN LL_Printed = yes
         LI_Printed = 0
         LC_Printed = ""
         LC_PrintProg = "acc\reports\" + GC_CoDir + "Ck.p".
  RUN CleanChecks.
  GET FIRST JOURNAL-BRW.
  DO WHILE AVAILABLE CFLOWDET:
     PRINT-LOOP1:
     DO TRANSACTION 
        ON ERROR  UNDO PRINT-LOOP1, LEAVE PRINT-LOOP1
        ON ENDKEY UNDO PRINT-LOOP1, LEAVE PRINT-LOOP1
        ON STOP   UNDO PRINT-LOOP1, LEAVE PRINT-LOOP1
        ON QUIT   UNDO PRINT-LOOP1, LEAVE PRINT-LOOP1
        WITH FRAME MAIN-FRAME:
        ASSIGN LR_WORK = RECID(CFLOWDET).
        FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE CFLOWDET THEN DO:
           ASSIGN LL_Printed = no.
           MESSAGE "Check record is Locked by Another User!" SKIP
                   "Please try sometimes later." SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
           UNDO PRINT-LOOP1, LEAVE PRINT-LOOP1.         
        END.
        ASSIGN CFLOWDET.CFToBe = "S"
               LI_Printed = LI_Printed + 1
               LC_Printed = LC_Printed + "," + CFLOWDET.ChkNo.
        CREATE T-CHECKS.
        ASSIGN T-CHECKS.T-CFYear  = CFLOWDET.CFYear 
               T-CHECKS.T-CFDocNo = CFLOWDET.CFDocNo 
               T-CHECKS.T-CFSeq   = CFLOWDET.CFSeq.
     /* IF RETURN-VALUE = "ERROR" THEN DO:
           LL_Printed = no.
           LEAVE PRINT-LOOP1.
        END. */
     END.
     /* IF NOT LL_Printed THEN LEAVE. */
     GET NEXT JOURNAL-BRW.
  END.
  
  RUN VALUE(LC_PrintProg).

  IF NOT LL_Printed THEN DO:
     IF LI_Printed > 0 THEN DO:
        ASSIGN LC_LogMsg = TRIM(STRING(LI_Printed,">>>>>9")) + " Checks PRINTED (" + SUBSTR(LC_Printed,2) + 
                           ") Drawn on A/c: " + TRIM(STRING(LI_PIN,">>>>>>>>9")) + "-" +
                           STRING(LI_Accno,"99") + " - " + LC_FullName + chr(13) + chr(10) +
                           "WARNING - NOT ALL CHECKS WERE PRINTED!".
        RUN DBSysLog IN DQ-LIB1 ("Acc","IssuedCheck",45, LC_LogMsg).
     END.
     RETURN "ERROR".
  END.
  ELSE DO:
     ASSIGN LC_LogMsg = TRIM(STRING(LI_Printed,">>>>>9")) + " Checks PRINTED (" + SUBSTR(LC_Printed,2) + 
                        ") Drawn on A/c: " + TRIM(STRING(LI_PIN,">>>>>>>>9")) + "-" +
                        STRING(LI_Accno,"99") + " - " + LC_FullName + chr(13) + chr(10) +
                        "NOTE: ALL CHECKS WERE PRINTED NORMALLY.".
     RUN DBSysLog IN DQ-LIB1 ("Acc","IssuedCheck",45, LC_LogMsg).
  END.

  PRINT-LOOP2:
  DO TRANSACTION 
     ON ERROR  UNDO PRINT-LOOP2, RETURN "ERROR"
     ON ENDKEY UNDO PRINT-LOOP2, RETURN "ERROR"
     ON STOP   UNDO PRINT-LOOP2, RETURN "ERROR"
     ON QUIT   UNDO PRINT-LOOP2, RETURN "ERROR"
     WITH FRAME MAIN-FRAME:
     ASSIGN LR_WORK = RECID(BANKAC).
     FIND BANKAC WHERE RECID(BANKAC) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF NOT AVAILABLE BANKAC THEN DO:
        MESSAGE "Bank Account Record is not available!" SKIP(1)
                "may be deleted by another user!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.      
        UNDO PRINT-LOOP2,RETURN "ERROR".         
     END.
     ASSIGN BANKAC.IssuingStatus = "1".
  END.           
  MESSAGE "     CHECKS PRINTING WAS DONE" SKIP(1)
          "Please, make sure that ALL CHECKS were" SKIP
          "        CORRECTLY PRINTED." SKIP(1)
          "A Check with an ERROR MUST BE REVERSED" SKIP
          "   and RE-ISSUED with a NEW Check No." SKIP(1)
     VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Refresh_box MAIN-WIN 
PROCEDURE Refresh_box :
/* --------------------------------------------------------------------
  Purpose:
  ---------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Show:SCREEN-VALUE = STRING(LI_Show)
          STATIONS.CheckPayment:SCREEN-VALUE = STRING(STATIONS.CheckPayment)
          STATIONS.AcceptCash:SCREEN-VALUE = STRING(STATIONS.AcceptCash)
          STATIONS.AccountSettle:SCREEN-VALUE = STRING(STATIONS.AccountSettle)
          STATIONS.PayCash:SCREEN-VALUE = STRING(STATIONS.PayCash)
          SEL-CurList:SCREEN-VALUE = SEL-CurList
          WH_WORK = LAST-EVENT:WIDGET-ENTER.
   IF VALID-HANDLE(WH_WORK) AND WH_WORK:NAME = "B_Done" THEN RETURN "TO-QUIT".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RVRS_CHKS MAIN-WIN 
PROCEDURE RVRS_CHKS :
/* -----------------------------------------------------------
   Purpose: REVERSE CHECK ISSUING 
   -----------------------------------------------------------*/
RVRS-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   ASSIGN LR_WORK = RECID(CFLOWDET).
   FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CFLOWDET THEN DO:
      IF LOCKED CFLOWDET THEN DO:
         MESSAGE "Settlement Detail record is Locked by Another User!" SKIP
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Settlement Detail record was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO RVRS-LOOP,RETURN "ERROR".         
   END.
   
   ASSIGN LI_WORK                = INTEGER(CFLOWDET.ChkNo)
          CFLOWDET.ChkNo         = ""
          CFLOWDET.ClearSession  = 0
          CFLOWDET.ValueDate     = ? 
          CFLOWDET.CFToBe        = "". 

   FIND OGCHK WHERE OGCHK.PIN         = CFLOWTRN.BankPIN    AND 
                    OGCHK.PIN_Seq     = CFLOWTRN.BankPINSeq AND
                    OGCHK.CheckNo     = LI_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE OGCHK THEN DO:
      IF LOCKED OGCHK THEN DO:
         MESSAGE "Check record is Locked by Another User!" SKIP 
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "Check record was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO RVRS-LOOP,RETURN "ERROR".         
   END.

   ASSIGN OGCHK.RecType     = "4"
          OGCHK.CheckDate   = TODAY
          LC_LogMsg = "Check No. " + TRIM(STRING(LI_Work,">>>>>>>>>>9")) + 
              " Bank A/c: " + Trim(String(OGCHK.PIN,">>>>>>>9")) + "-" + String(OGCHK.PIN_Seq, "99") +
              " WAS MADE VOID BY REVERSING THE CHECK.".
   RUN DBSysLog IN DQ-LIB1 ("Acc","IssuedCheck",35, LC_LogMsg).

   IF LI_SHOW = 1 THEN DO:
      RUN JournalQuery.
      GET FIRST JOURNAL-BRW.
      IF NOT AVAILABLE CFLOWDET THEN DO:
         ASSIGN LR_WORK = RECID(BANKAC).
         FIND BANKAC WHERE RECID(BANKAC) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE BANKAC THEN DO:
            IF LOCKED BANKAC THEN DO:
               MESSAGE "Bank a/c record is Locked by Another User!" SKIP
                       "Please try sometimes later." SKIP(1)
                  VIEW-AS ALERT-BOX INFORMATION.
            END.
            ELSE DO:
               MESSAGE "Could Not Find Bank a/c record!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.      
            END.
            UNDO RVRS-LOOP,RETURN "ERROR".         
         END.
         ASSIGN BANKAC.IssuingStatus = "1".
      END.     
   END.           
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SIGN_CHKS MAIN-WIN 
PROCEDURE SIGN_CHKS :
/* -----------------------------------------------------------
   Purpose: SIGN CHECKS ONE OR MANY    
   -----------------------------------------------------------*/
SIGN-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   /* Create Header Document */
   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                        AND GLDOCHDR.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
      ELSE LI_Doc_No = 1.
   
   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = INTEGER(GC_Station)
          GLDOCHDR.Doc_No       = LI_Doc_No
          GLDOCHDR.Doc_Desc     = "Issuing of check(s) #: "
          GLDOCHDR.Doc_Date     = TODAY
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Doc_Source   = "IK"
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

   IF LI_WORK <> 1 THEN GET FIRST JOURNAL-BRW.

   DO WHILE LI_WORK <> 0 AND AVAILABLE CFLOWDET:
      
      ASSIGN LR_WORK = RECID(CFLOWDET).
      FIND CFLOWDET WHERE RECID(CFLOWDET) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE CFLOWDET THEN DO:
         IF LOCKED CFLOWDET THEN DO:
            MESSAGE "Settlement Detail Record is Locked by Another User!" SKIP
                    "Please try sometimes later." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
         ELSE DO:
            MESSAGE "Settlement Detail Record was Not Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
         END.
         UNDO SIGN-LOOP, RETURN "ERROR".         
      END.

      ASSIGN CFLOWDET.CFStatus      = "I"
             CFLOWDET.CFToBe        = " "
             CFLOWDET.SignedBy      = LC_SIGN_1. 

      IF LC_SIGN_2 <> "" THEN 
         ASSIGN CFLOWDET.SignedBy   = LC_SIGN_1 + "," + LC_SIGN_2.
  
      FIND OGCHK WHERE OGCHK.PIN         = CFLOWTRN.BankPIN    AND 
                       OGCHK.PIN_Seq     = CFLOWTRN.BankPINSeq AND
                       OGCHK.CheckNo     = INTEGER(CFLOWDET.ChkNo)
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE OGCHK THEN DO:
         IF LOCKED OGCHK THEN DO:
            MESSAGE "Check record is Locked by Another User!" SKIP 
                    "Please try sometimes later." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
         ELSE DO:
            MESSAGE "Check record was Not Found!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
         END.
         UNDO SIGN-LOOP, RETURN "ERROR".         
      END.
      ASSIGN OGCHK.RecType     = "2"
             OGCHK.Acop_Refer  = GLDOCHDR.Fiscal_Year + 
                                 STRING(GLDOCHDR.Station_No,"9999") + 
                                 STRING(GLDOCHDR.Doc_No)
             LC_WORK           = STRING(OGCHK.PIN) + "-" + STRING(OGCHK.PIN_Seq,"99").

/*  A/C Movement */

      CREATE GLDOCDET.
      ASSIGN LI_DocDetail         = LI_DocDetail + 1
             GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
             GLDOCDET.Station_No  = GLDOCHDR.Station_No
             GLDOCDET.Doc_No      = LI_Doc_No
             GLDOCDET.Doc_Seq     = LI_DocDetail
             GLDOCDET.Third_Party = yes
             GLDOCDET.PIN         = OGCHK.PIN
             GLDOCDET.PIN_Seq     = OGCHK.PIN_Seq
             GLDOCDET.GL_No       = ACCOUNTS.GL_No
             GLDOCDET.Cur_Code    = ACCOUNTS.Cur_Code
             GLDOCDET.Doc_Date    = TODAY          
             GLDOCDET.Doc_Libelle = "CK. " + TRIM(STRING(OGCHK.CheckNo)) + "- " + CFLOWDET.Drawer
             GLDOCHDR.Doc_Desc    = GLDOCHDR.Doc_Desc + TRIM(STRING(OGCHK.CheckNo,">>>>>>>>9")) + " ,"
             GLDOCDET.Org_Cur     = CFLOWDET.Cur_Code
             GLDOCDET.OC_Amount   = ABSOLUTE(CFLOWDET.OC_Amt)
             GLDOCDET.FC_Amount   = - CFLOWDET.CheckAmt
             GLDOCDET.LC_Amount   = - CFLOWDET.LC_Amt
             GLDOCDET.CC_Amount   = - CFLOWDET.CC_Amt
             GLDOCDET.Anl_Status  = ""
             GLDOCDET.Formula_ID  = ""
             LD_CCAmount          = LD_CCAmount + GLDOCDET.CC_Amount
             LD_OCAmount          = LD_OCAmount + GLDOCDET.OC_Amount
             LD_FCAmount          = LD_FCAmount + GLDOCDET.FC_Amount
             LD_LCAmount          = LD_LCAmount + GLDOCDET.LC_Amount.

      IF GLDOCDET.LC_Amount < 0 THEN ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
      ELSE ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.

/*  END A/C Movement */

      FOR EACH CFLOWSTL WHERE CFLOWSTL.CFYear     = CFLOWDET.CFYear
                          AND CFLOWSTL.CFDocNo    = CFLOWDET.CFDocNo 
                          AND CFLOWSTL.ReferCode <> "#ACC" 
                          AND CFLOWSTL.ReferCode <> "STP#" NO-LOCK:                           
  
          FIND UNPAID WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode
                        AND UNPAID.SerialNo  = CFLOWSTL.SerialNo 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE UNPAID THEN DO:
             IF LOCKED UNPAID THEN DO:
                MESSAGE "Unpaid record is Locked by Another User!" SKIP
                        "Please try sometimes later." SKIP(1)
                   VIEW-AS ALERT-BOX INFORMATION.
             END.
             ELSE DO:
                MESSAGE "Unpaid record was Not Found!"  SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
             END.
             UNDO SIGN-LOOP,RETURN "ERROR".         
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
                   RUN UpdateCOMFYL.
                   IF RETURN-VALUE <> "" THEN UNDO SIGN-LOOP,RETURN "ERROR".
                END.
                ELSE DO:
                   IF UNPAID.ReferCode = "COM#" THEN DO:
                      FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                      IF NOT AVAILABLE COMBRD THEN UNDO SIGN-LOOP, RETURN "COMBRD".
                      ASSIGN COMBRD.BrdStatus = "P".
                      FIND COMBRD WHERE COMBRD.BordSerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
                   END.
                END.
             END.
             ELSE DO: 
                ASSIGN UNPAID.Prm_Status = "U"
                         UNPAID.PaidDate = ?.
             END.
          END.
      END.

      IF LI_WORK = 1 THEN ASSIGN LI_WORK = 0.
         ELSE GET NEXT JOURNAL-BRW.      
   END.
   
/*   Get Ledger A/C. */
   
   GET FIRST JOURNAL-BRW.
   
   RUN lib\GetGLAcc.p ({&GL-CHECKS}, {&GL-CHECKS-PAYM}, CFLOWDET.Cur_Code,
                       OUTPUT LC_ChecksGLNo).
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "Missing Check Payment G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      UNDO SIGN-LOOP,RETURN "ERROR".
   END.
   FIND CHART WHERE CHART.GL_No = LC_ChecksGLNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      MESSAGE "Missing Check Payment G/L a/c: " + String(LC_ChecksGLNo,"99-999-99.9") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO SIGN-LOOP,RETURN "ERROR".
   END.   

/*  LEDGER A/C Movement */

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
          GLDOCDET.Doc_Libelle = "Issuing " + TRIM(STRING(LI_DocDetail - 1,">>>>9")) + 
                                 " Check(s) on A/C # " + LC_WORK
          GLDOCDET.Org_Cur     = CFLOWDET.Cur_Code
          GLDOCDET.OC_Amount   = LD_OCAmount
          GLDOCDET.FC_Amount   = - LD_FCAmount
          GLDOCDET.LC_Amount   = - LD_LCAmount
          GLDOCDET.CC_Amount   = - LD_CCAmount
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".

   IF GLDOCDET.LC_Amount < 0 THEN ASSIGN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
   ELSE ASSIGN LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
   
   ASSIGN GLDOCHDR.Nbr_Details  = LI_DocDetail
          GLDOCHDR.LC_Credit    = LD_TotCRLC
          GLDOCHDR.LC_Debit     = LD_TotDBLC
          GLDOCHDR.Balanced     = (LD_TotDBLC = LD_TotCRLC)
          LR_WORK               = RECID(GLDOCHDR).

   IF NOT GLDOCHDR.Balanced THEN DO:
      /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                  LC Amounts              Date: Sep. 27th, 1999 */
      RUN acc\gl\DocAdjLC.p (LR_WORK).   /* Try to Adjust */
      IF RETURN-VALUE = "" THEN DO:
         ASSIGN LD_TotCRLC = 0
                LD_TotDBLC = 0.
         FOR EACH GLDOCDET OF GLDOCHDR NO-LOCK:
             IF GLDOCDET.LC_Amount < 0
                THEN LD_TotDBLC = LD_TotDBLC - GLDOCDET.LC_Amount.
                ELSE LD_TotCRLC = LD_TotCRLC + GLDOCDET.LC_Amount.
         END.
         ASSIGN GLDOCHDR.LC_Credit = LD_TotCRLC
                GLDOCHDR.LC_Debit  = LD_TotDBLC
                GLDOCHDR.Balanced  = (LD_TotDBLC = LD_TotCRLC).
         IF NOT GLDOCHDR.Balanced THEN DO:
            MESSAGE "ERROR - Generated Document Not Balanced!" SKIP(1)
                    "Please Call Data Quest Immediately." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.      
            LC_Work = GC_Dir + "GLDocErr.txt".
            RUN acc\gl\R-AcDoc.p (LR_Work, OUTPUT LC_WORK).
            RUN util\ViewFilD.w (LC_WORK).
            UNDO SIGN-LOOP,RETURN "ERROR".
         END.
      END.
      ELSE DO:
         LC_Work = RETURN-VALUE.
         MESSAGE "ERROR - Generated Document Not Balanced!" SKIP(1)
                 "Attempt to Adjust Resulted in [" LC_Work "]" SKIP(1)
                 "Please Call Data Quest Immediately." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.      
         LC_Work = GC_Dir + "GLDocErr.txt".
         RUN acc\gl\R-AcDoc.p (LR_Work, OUTPUT LC_WORK).
         RUN util\ViewFilD.w (LC_WORK).
         UNDO SIGN-LOOP,RETURN "ERROR".
      END.
   END. 

   RUN acc\gl\Doc-Post.p (LR_WORK). 
   IF RETURN-VALUE = "ERROR" THEN DO:
      MESSAGE "ERROR Occured while trying to post document!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.      
      UNDO SIGN-LOOP,RETURN "ERROR".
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
         UNDO SIGN-LOOP, RETURN "ABORTED-BY-USER".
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
   -----------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LI_AccNo <> 0 AND 
      AVAILABLE BANKAC AND
      BANKAC.IssuingStatus = "2" THEN DO:
      ASSIGN LC_PrintStatus = "Printing Session is Pending".
      DISPLAY LC_PrintStatus WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN LC_PrintStatus = "".
      HIDE LC_PrintStatus IN FRAME MAIN-FRAME.
   END.
   CASE LI_SHOW:
           WHEN 0 THEN DO:             /* To Issue */
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = yes
                           B_MODI_CHK:VISIBLE          = yes
                           B_ISSU-1:VISIBLE            = yes
                           B_ISSU_ALL:VISIBLE          = no
                           B_SIGN_DOC:VISIBLE          = no
                           B_PRNT_CHKS:VISIBLE         = no 
                           B_RVRSE_CHK:VISIBLE         = no
                           B_RVAC_DOC:VISIBLE          = no
                           B_VOIDCHK:VISIBLE           = no
                           Bn_Delivered:VISIBLE        = no
                           B_SIGN_ONE:VISIBLE          = no.
                    END.
        WHEN 1 THEN DO:             /* To Print */
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = yes
                           B_MODI_CHK:VISIBLE          = no
                           B_ISSU-1:VISIBLE            = no
                           B_ISSU_ALL:VISIBLE          = no
                           B_SIGN_DOC:VISIBLE          = no
                           B_PRNT_CHKS:VISIBLE         = yes
                           B_RVRSE_CHK:VISIBLE         = yes
                           B_RVAC_DOC:VISIBLE          = no 
                           B_VOIDCHK:VISIBLE           = no
                           Bn_Delivered:VISIBLE        = no
                           B_SIGN_ONE:VISIBLE          = no.
                    END.
        WHEN 2 THEN DO:             /* To Sign */
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = yes
                           B_MODI_CHK:VISIBLE          = no
                           B_ISSU-1:VISIBLE            = no
                           B_ISSU_ALL:VISIBLE          = no
                           B_SIGN_DOC:VISIBLE          = no
                           B_PRNT_CHKS:VISIBLE         = no
                           B_RVAC_DOC:VISIBLE          = no 
                           B_VOIDCHK:VISIBLE           = no
                           B_RVRSE_CHK:VISIBLE         = yes
                           Bn_Delivered:VISIBLE        = no
                           B_SIGN_ONE:VISIBLE          = yes.
                    END.
        WHEN 3 THEN DO:             /* Issued Checks */
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = yes
                           B_MODI_CHK:VISIBLE          = no
                           B_ISSU-1:VISIBLE            = no
                           B_ISSU_ALL:VISIBLE          = no
                           B_SIGN_DOC:VISIBLE          = no
                           B_PRNT_CHKS:VISIBLE         = no
                           B_RVAC_DOC:VISIBLE          = no                           
                           B_RVRSE_CHK:VISIBLE         = no
                           B_VOIDCHK:VISIBLE           = no
                           Bn_Delivered:VISIBLE        = yes
                           B_SIGN_ONE:VISIBLE          = no.
                    END.
        WHEN 4 THEN DO:             /* Cancelled */
                    ASSIGN B_SettlementDetails:VISIBLE = yes
                           B_GLDoc:VISIBLE             = yes
                           B_CANCEL_CHK:VISIBLE        = no
                           B_MODI_CHK:VISIBLE          = no
                           B_ISSU-1:VISIBLE            = no
                           B_ISSU_ALL:VISIBLE          = no
                           B_SIGN_DOC:VISIBLE          = no
                           B_PRNT_CHKS:VISIBLE         = no
                           B_RVAC_DOC:VISIBLE          = yes
                           B_RVRSE_CHK:VISIBLE         = no
                           B_VOIDCHK:VISIBLE           = no
                           Bn_Delivered:VISIBLE        = no
                           B_SIGN_ONE:VISIBLE          = no.
                    END.
        WHEN 5 THEN DO:             /* Void Checks */
                    ASSIGN B_SettlementDetails:VISIBLE = no
                           B_GLDoc:VISIBLE             = no
                           B_CANCEL_CHK:VISIBLE        = no
                           B_MODI_CHK:VISIBLE          = no
                           B_ISSU-1:VISIBLE            = no
                           B_ISSU_ALL:VISIBLE          = no
                           B_SIGN_DOC:VISIBLE          = no
                           B_PRNT_CHKS:VISIBLE         = no
                           B_RVRSE_CHK:VISIBLE         = no
                           B_RVAC_DOC:VISIBLE          = no
                           B_VOIDCHK:VISIBLE           = yes
                           Bn_Delivered:VISIBLE        = no
                           B_SIGN_ONE:VISIBLE          = no.
                    END.
   END CASE.
   IF LC_Editor = ? THEN DO:
                    ASSIGN B_SettlementDetails:SENSITIVE = no
                           B_GLDoc:SENSITIVE             = no
                           B_CANCEL_CHK:SENSITIVE        = no
                           B_MODI_CHK:SENSITIVE          = no
                           B_ISSU-1:SENSITIVE            = no
                           B_ISSU_ALL:SENSITIVE          = no
                           B_SIGN_DOC:SENSITIVE          = no
                           B_PRNT_CHKS:SENSITIVE         = no
                           B_RVRSE_CHK:SENSITIVE         = no
                           B_RVAC_DOC:SENSITIVE          = no
                           Bn_Delivered:VISIBLE          = no
                           B_SIGN_ONE:SENSITIVE          = no.
                    
                    IF LI_SHOW = 5 THEN
                       ASSIGN B_VOIDCHK:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1").
                    END.
   ELSE DO:
    CASE LI_SHOW:
         WHEN 0 THEN DO: /* To Issue */
                       ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                              B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1")
                              B_CANCEL_CHK:SENSITIVE        = (ENTRY(1,B_CANCEL_CHK:PRIVATE-DATA) = "1")
                              B_MODI_CHK:SENSITIVE          = (ENTRY(1,B_MODI_CHK:PRIVATE-DATA) = "1").
                       IF LC_ACstat = "" AND AVAILABLE  BANKAC AND 
                          (BANKAC.IssuingStatus = "1" OR  BANKAC.IssuingStatus = " ") THEN DO:
                           ASSIGN B_ISSU-1:SENSITIVE    = (ENTRY(1,B_ISSU-1:PRIVATE-DATA) = "1")
                                  B_ISSU-1:VISIBLE      = B_ISSU-1:SENSITIVE.
                           IF LI_ACCNO <> 0 AND BANKAC.CheckBooks <> "1" THEN
                              ASSIGN B_ISSU-1:VISIBLE     = B_ISSU-1:SENSITIVE
                                     B_ISSU_ALL:SENSITIVE = (ENTRY(1,B_ISSU_ALL:PRIVATE-DATA) = "1")
                                                            AND (NOT LL_ParallelRun or GC_CoDir = "NISR")
                                     B_ISSU_ALL:VISIBLE   = B_ISSU_ALL:SENSITIVE.
                           ELSE 
                              ASSIGN B_ISSU_ALL:SENSITIVE = no.
                       END.
                       ELSE DO:
                          ASSIGN B_ISSU-1:SENSITIVE     = no
                                 B_ISSU_ALL:SENSITIVE   = no.
                       END.
                     END.
         WHEN 1 THEN DO: /* To Print */
                       ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                              B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1")
                              B_CANCEL_CHK:SENSITIVE        = (ENTRY(1,B_CANCEL_CHK:PRIVATE-DATA) = "1")
                              B_RVRSE_CHK:SENSITIVE         = (ENTRY(1,B_RVRSE_CHK:PRIVATE-DATA) = "1").
                       IF LI_ACCNO <> 0 THEN 
                          ASSIGN B_PRNT_CHKS:SENSITIVE  = (ENTRY(1,B_PRNT_CHKS:PRIVATE-DATA) = "1").
                       ELSE ASSIGN B_PRNT_CHKS:SENSITIVE  = no.
                     END.
         WHEN 2 THEN DO: /* To Sign */
                       ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                              B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1")
                              B_CANCEL_CHK:SENSITIVE        = (ENTRY(1,B_CANCEL_CHK:PRIVATE-DATA) = "1")
                              B_RVRSE_CHK:SENSITIVE         = (ENTRY(1,B_RVRSE_CHK:PRIVATE-DATA) = "1").
                       IF LC_ACstat = "" THEN DO:
                          ASSIGN B_SIGN_ONE:SENSITIVE    = (ENTRY(1,B_SIGN_ONE:PRIVATE-DATA) = "1")
                                 B_SIGN_ONE:VISIBLE      = yes.
                       END.
                       ELSE ASSIGN B_SIGN_ONE:SENSITIVE   = no.
                     END.
         WHEN 3 THEN DO: /* Issued Checks */ 
                       ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                              B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1")
                              B_SIGN_DOC:SENSITIVE          = (ENTRY(1,B_SIGN_DOC:PRIVATE-DATA) = "1")
                              B_CANCEL_CHK:SENSITIVE        = LL_KclSignedCheck.
                     END.
         WHEN 4 THEN DO: /* Cancelled Checks */
                       ASSIGN B_SettlementDetails:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1")
                              B_GLDoc:SENSITIVE             = (ENTRY(1,B_GLDoc:PRIVATE-DATA) = "1")
                              B_RVAC_DOC:SENSITIVE          = (ENTRY(1,B_RVAC_DOC:PRIVATE-DATA) = "1").                              
                     END.
         WHEN 5 THEN DO: /* Void Checks */
                       ASSIGN B_VOIDCHK:SENSITIVE = (ENTRY(1,B_SettlementDetails:PRIVATE-DATA) = "1").
                     END.
    END CASE.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateCOMFYL MAIN-WIN 
PROCEDURE UpdateCOMFYL :
/*-------------------------------------------------------------------------
  Purpose:     
  -------------------------------------------------------------------------*/
DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":
   FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo  
               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SUBFYL  THEN UNDO, RETURN "SUBFYL-ERROR".
   ASSIGN SUBFYL.Sub_Status  = "P"
          SUBFYL.AddDiscount = UNPAID.AddDiscountFC.
   IF SUBFYL.Com_Rate = 0 OR
      SUBFYL.FC_Net   = 0 THEN DO:
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo  NO-LOCK NO-ERROR.
      RETURN "".
   END.
   FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM  THEN UNDO, RETURN "POLCOM-ERROR".
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product   NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "PRODUCT-ERROR".
   {insur\SeekProdStr.i}
   /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                  AND PRODSTR.Str_No  = POLCOM.Str_No    NO-LOCK NO-ERROR. */
   IF NOT AVAILABLE PRODSTR THEN UNDO, RETURN "PRODSTR-ERROR".

   RUN insur\CrSubCom.p (BUFFER POLCOM, 
                         BUFFER SUBFYL,
                         BUFFER PRODUCT,
                         BUFFER PRODSTR).
   IF RETURN-VALUE <> "" THEN DO:
      LC_WORK = RETURN-VALUE.
      UNDO, RETURN LC_WORK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VOID_CHKS MAIN-WIN 
PROCEDURE VOID_CHKS :
/* -----------------------------------------------------------
   Purpose: VOID CHECK
   -----------------------------------------------------------*/
VOID-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME VOID-CHECK:

   ASSIGN LR_WORK = RECID(BANKAC).
   FIND BANKAC WHERE RECID(BANKAC) = LR_WORK EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE BANKAC THEN DO:
      IF LOCKED BANKAC THEN DO:
         MESSAGE "Bank a/c record is Locked by Another User!" SKIP
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
        MESSAGE "Bank a/c was Not Found!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
      END.
      UNDO VOID-LOOP,RETURN "ERROR".         
   END.

   ASSIGN BANKAC.CheckNo       = BANKAC.CheckNo + 1
          BANKAC.NbrUsed       = BANKAC.NbrUsed + 1
          LC_LogMsg = "Check No. " + TRIM(STRING(LI_voidchkno,">>>>>>>>>>9")) + 
              " Bank A/c: " + Trim(String(BANKAC.PIN,">>>>>>>9")) + "-" + String(BANKAC.PIN_Seq, "99") +
              " WAS EXPLICITLY MADE VOID.".
   RUN DBSysLog IN DQ-LIB1 ("Acc","IssuedCheck",35, LC_LogMsg).

   CREATE OGCHK.
   ASSIGN OGCHK.PIN         = BANKAC.PIN
          OGCHK.PIN_Seq     = BANKAC.PIN_Seq
          OGCHK.RecType     = "4"
          OGCHK.CheckNo     = LI_voidchkno
          OGCHK.CheckDate   = TODAY
          OGCHK.User_No     = GI_UserNo.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

