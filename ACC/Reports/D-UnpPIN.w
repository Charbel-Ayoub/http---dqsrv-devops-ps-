&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PERSONS FOR PERSONS.
DEFINE BUFFER B-UNPAID FOR UNPAID.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\reports\D-UnpPIN.w
 Description: Unpaid
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE  REFUND-PREMIUM   "REFUND-PREMIUM"

&SCOPED-DEFINE REP_NAME     "UNPPIN"
&SCOPED-DEFINE REP_DESC     "Unpaid Premiums Bordereaux by Payer"
&SCOPED-DEFINE REP_TABLE    UNPAID
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   220
&SCOPED-DEFINE PAGE_LENGTH  80
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "D-UNPPIN.W"
&SCOPED-DEFINE REP_TEMP     "UnpByPIN.PRN"

/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(UIB_is_Running) NE 0 &THEN
  {incl\UIBisRun.i}
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  DEF VAR P_Filename     AS CHAR  NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID     AS RECID NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Empty        AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LI_Printed      AS INT  NO-UNDO.
DEF VAR LC_UserID       AS CHAR NO-UNDO.
DEF VAR LC_Station      AS CHAR NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename     AS CHAR NO-UNDO.
DEF VAR LC_HdrDate      AS CHAR NO-UNDO.

/* END VARIABLES.           *****************************************/

DEF VAR LC_AD           AS INT  NO-UNDO.
DEF VAR LC_ACDEsc       AS CHAR NO-UNDO.
DEF VAR LC_FromAD       AS INT  NO-UNDO.
DEF VAR LC_ToAD         AS INT  NO-UNDO.
DEF VAR LC_InclList     AS CHAR NO-UNDO.
DEF VAR LC_Choice       AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_FilesLoc     AS CHAR NO-UNDO.
DEF VAR LC_ViewFile     AS CHAR NO-UNDO.
DEF VAR LL_NewPage      AS LOG  NO-UNDO.
DEF VAR LD_Count        AS INT  EXTENT 99 NO-UNDO.
DEF VAR LD_Totals       AS DEC  EXTENT 99 NO-UNDO.
DEF VAR LC_CYCodes      AS CHAR EXTENT 99 NO-UNDO.
DEF VAR LD_GTotal       AS DEC  EXTENT 99 NO-UNDO.
DEF VAR LD_DBTotal      AS DEC  EXTENT 99 NO-UNDO.
DEF VAR LD_CRTotal      AS DEC  EXTENT 99 NO-UNDO.
DEF VAR LD_APTotal      AS DEC  EXTENT 99 NO-UNDO.
DEF VAR LD_ARTotal      AS DEC  EXTENT 99 NO-UNDO.
DEF VAR LI_FromPIN      AS INT  NO-UNDO.
DEF VAR LI_ToPIN        AS INT  NO-UNDO.

DEF TEMP-TABLE T-Files  NO-UNDO
    field PFileName     AS CHAR FORMAT "X(28)"
    field PFullName     AS CHAR FORMAT "X(70)"
    index by-Aging      is primary PFileName.

DEF TEMP-TABLE T-CLEARED NO-UNDO
    field PIN           like UNPAID.PIN
    field Cur_Code      like UNPAID.Cur_Code
    field NbrTrans      AS INT LABEL "#Records" FORMAT ">>>,>>9"
    index by-PIN       is primary PIN Cur_Code.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ACC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACCOUNTS T-Files PERSONS UNPAID CURRENCY ~
CODES

/* Definitions for BROWSE ACC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ACC-BRW ACCOUNTS.PIN_Seq ACCOUNTS.GL_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ACC-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-ACC-BRW
&Scoped-define OPEN-QUERY-ACC-BRW OPEN QUERY ACC-BRW FOR EACH ACCOUNTS ~
      WHERE ACCOUNTS.PIN = LI_PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ACC-BRW ACCOUNTS
&Scoped-define FIRST-TABLE-IN-QUERY-ACC-BRW ACCOUNTS


/* Definitions for BROWSE FILES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-FILES-BRW T-Files.PFileName   
&Scoped-define ENABLED-FIELDS-IN-QUERY-FILES-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-FILES-BRW
&Scoped-define SELF-NAME FILES-BRW
&Scoped-define OPEN-QUERY-FILES-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-Files NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FILES-BRW T-Files
&Scoped-define FIRST-TABLE-IN-QUERY-FILES-BRW T-Files


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW UNPAID.PIN ~
PERSONS.FirstName + " " + (IF INDEX("MF",PERSONS.Gender) > 0 THEN (PERSONS.Father +  " " ) ELSE "")  +  PERSONS.Family + (IF(PERSONS.Gender = "F" AND PERSONS.Maiden <> "") THEN (" (" + PERSONS.Maiden + ")") ELSE "") ~
PERSONS.Gender 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PERSONS ~
      WHERE PERSONS.PIN >= LI_FromPIN ~
 AND PERSONS.PIN <= LI_ToPIN NO-LOCK, ~
      FIRST UNPAID OF PERSONS ~
      WHERE UNPAID.Prm_Status >= "U" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PERSONS UNPAID
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for BROWSE UNP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-UNP-BRW ~
UNPAID.ReferCode +  " "  +  TRIM(String(UNPAID.SerialNo,">>>>>>>>9")) ~
CODES.Eng_Full UNPAID.DueDate ~
IF UNPAID.Product <> "" THEN (UNPAID.Product +  "/"  + Trim(String(UNPAID.Policy_No,">>>>>>>9"))) ELSE "" ~
UNPAID.TotalFC -  (UNPAID.PaidFC + UNPAID.Discount + UNPAID.AddDiscountFC) ~
CURRENCY.Cur_Short (IF UNPAID.Prm_Status = "W" THEN "x" ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-UNP-BRW
&Scoped-define OPEN-QUERY-UNP-BRW OPEN QUERY UNP-BRW FOR EACH UNPAID ~
      WHERE UNPAID.PIN = LI_PIN ~
 AND UNPAID.Prm_Status = "U" NO-LOCK, ~
      EACH CURRENCY OF UNPAID NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE" ~
  AND CODES.Code = UNPAID.ReferCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNP-BRW UNPAID CURRENCY CODES
&Scoped-define FIRST-TABLE-IN-QUERY-UNP-BRW UNPAID


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Print LL_PrintAll LL_Details BN_PrintSOA ~
Btn_Cancel LL_CurrAcc BN_Search LI_PIN MAIN-BRW FILES-BRW UNP-BRW ~
LL_WithCurrAcc ACC-BRW 
&Scoped-Define DISPLAYED-OBJECTS LL_PrintAll LD_Today LL_Details LL_CurrAcc ~
LI_PIN LL_WithCurrAcc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LL_PrintAll LL_CurrAcc Bn_View MAIN-BRW FILES-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "Print O/S Payables/Receivables":L 
     SIZE 38.4 BY 2.43
     FONT 4.

DEFINE BUTTON BN_PrintSOA 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print Statement":L 
     SIZE 5.6 BY 1.29 TOOLTIP "Print Selected PIN Statement".

DEFINE BUTTON BN_Search 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U
     LABEL "Alpha Search":L 
     SIZE 5.6 BY 1.22 TOOLTIP "Find Person".

DEFINE BUTTON Bn_Settle 
     LABEL "Settle Outstanding" 
     SIZE 31.4 BY 1.62
     FONT 23.

DEFINE BUTTON Bn_View 
     LABEL "View file..." 
     SIZE 31.4 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.29 TOOLTIP "Quit Process"
     BGCOLOR 8 .

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.8 BY 1.1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 55 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 55 BY .62
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56 BY 3.33
     FGCOLOR 9 .

DEFINE VARIABLE LL_CurrAcc AS LOGICAL INITIAL yes 
     LABEL "Including Current A/c" 
     VIEW-AS TOGGLE-BOX
     SIZE 32.6 BY .81 TOOLTIP "Include Current Accounts Balances?"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Details AS LOGICAL INITIAL yes 
     LABEL "with Detailed Transactions" 
     VIEW-AS TOGGLE-BOX
     SIZE 38.8 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PrintAll AS LOGICAL INITIAL no 
     LABEL "Print All Payers as at:" 
     VIEW-AS TOGGLE-BOX
     SIZE 32.4 BY 1.05 TOOLTIP "Activate to Print All Payers Bordereaux"
     FONT 23 NO-UNDO.

DEFINE VARIABLE LL_WithCurrAcc AS LOGICAL INITIAL no 
     LABEL "Current Account(s)" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .81
     FGCOLOR 9 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ACC-BRW FOR 
      ACCOUNTS SCROLLING.

DEFINE QUERY FILES-BRW FOR 
      T-Files SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      PERSONS, 
      UNPAID SCROLLING.

DEFINE QUERY UNP-BRW FOR 
      UNPAID, 
      CURRENCY, 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ACC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ACC-BRW MAIN-FRAME _STRUCTURED
  QUERY ACC-BRW DISPLAY
      ACCOUNTS.PIN_Seq COLUMN-LABEL "No"
      ACCOUNTS.GL_No COLUMN-LABEL " G/Ledger a/c"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 22.2 BY 5.71
         BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE BROWSE FILES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FILES-BRW MAIN-FRAME _FREEFORM
  QUERY FILES-BRW DISPLAY
      T-Files.PFileName  COLUMN-LABEL "Files to View"  FORMAT "X(27)" COLUMN-FONT 4 COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 31.4 BY 7.81
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      UNPAID.PIN COLUMN-LABEL "Payer PIN" COLUMN-FONT 4
      PERSONS.FirstName + " " + (IF INDEX("MF",PERSONS.Gender) > 0 THEN (PERSONS.Father +  " " ) ELSE "")  +  PERSONS.Family + (IF(PERSONS.Gender = "F" AND PERSONS.Maiden <> "") THEN (" (" + PERSONS.Maiden + ")") ELSE "") COLUMN-LABEL "Payer Name" FORMAT "X(74)"
            COLUMN-FONT 4
      PERSONS.Gender COLUMN-LABEL " G" FORMAT " X(1)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 93.2 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "PIN with O/S Balances".

DEFINE BROWSE UNP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNP-BRW MAIN-FRAME _STRUCTURED
  QUERY UNP-BRW NO-LOCK DISPLAY
      UNPAID.ReferCode +  " "  +  TRIM(String(UNPAID.SerialNo,">>>>>>>>9")) COLUMN-LABEL "Reference" FORMAT "X(20)"
      CODES.Eng_Full COLUMN-LABEL "Transaction" FORMAT "X(17)"
            COLUMN-FGCOLOR 4
      UNPAID.DueDate COLUMN-LABEL "   Due   date"
      IF UNPAID.Product <> "" THEN (UNPAID.Product +  "/"  + Trim(String(UNPAID.Policy_No,">>>>>>>9"))) ELSE "" COLUMN-LABEL " Policy No" FORMAT "X(16)"
      UNPAID.TotalFC -  (UNPAID.PaidFC + UNPAID.Discount + UNPAID.AddDiscountFC) COLUMN-LABEL "Outstanding / CY" FORMAT "->>>,>>>,>>>,>>9.99<"
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(6)"
      (IF UNPAID.Prm_Status = "W" THEN "x" ELSE "") COLUMN-LABEL "W" FORMAT "X(1)"
            COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 102.6 BY 6.62
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Print AT ROW 1.14 COL 1.8 HELP
          "Print Report"
     LL_PrintAll AT ROW 1.33 COL 72
     LD_Today AT ROW 1.33 COL 102.8 COLON-ALIGNED NO-LABEL
     LL_Details AT ROW 2.52 COL 74.6
     BN_PrintSOA AT ROW 3 COL 114.6 HELP
          "Print Selected PIN Statement"
     Btn_Cancel AT ROW 3 COL 120.4
     LL_CurrAcc AT ROW 3.48 COL 74.6
     BN_Search AT ROW 4.57 COL 71 HELP
          "Alpha Search for a Person..."
     Bn_View AT ROW 4.71 COL 95.4
     LI_PIN AT ROW 4.76 COL 80 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 5.95 COL 1.6
     FILES-BRW AT ROW 5.95 COL 95.4
     Bn_Settle AT ROW 13.91 COL 95.4
     UNP-BRW AT ROW 15.67 COL 1.6
     LL_WithCurrAcc AT ROW 15.67 COL 104.6
     ACC-BRW AT ROW 16.57 COL 104.6
     REP-MSG1 AT ROW 4.57 COL 13 COLON-ALIGNED
     REP-MSG2 AT ROW 5.24 COL 13 COLON-ALIGNED
     RECT-1 AT ROW 1.14 COL 71
     SPACE(0.79) SKIP(18.00)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Outstanding Payable/Receivable Bordereaux by Payer":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-PERSONS B "?" ? ims PERSONS
      TABLE: B-UNPAID B "?" ? ims UNPAID
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LI_PIN MAIN-FRAME */
/* BROWSE-TAB FILES-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB UNP-BRW Bn_Settle MAIN-FRAME */
/* BROWSE-TAB ACC-BRW LL_WithCurrAcc MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Settle IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_View IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR BROWSE FILES-BRW IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_CurrAcc IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrintAll IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 1.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ACC-BRW
/* Query rebuild information for BROWSE ACC-BRW
     _TblList          = "ims.ACCOUNTS"
     _Where[1]         = "ims.ACCOUNTS.PIN = LI_PIN"
     _FldNameList[1]   > ims.ACCOUNTS.PIN_Seq
"ACCOUNTS.PIN_Seq" "No" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.ACCOUNTS.GL_No
"ACCOUNTS.GL_No" " G/Ledger a/c" ? "character" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE ACC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FILES-BRW
/* Query rebuild information for BROWSE FILES-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH T-Files NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE FILES-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PERSONS,ims.UNPAID OF ims.PERSONS"
     _Options          = "NO-LOCK"
     _TblOptList       = ", FIRST"
     _Where[1]         = "PERSONS.PIN >= LI_FromPIN
 AND PERSONS.PIN <= LI_ToPIN"
     _Where[2]         = "UNPAID.Prm_Status >= ""U"""
     _FldNameList[1]   > ims.UNPAID.PIN
"UNPAID.PIN" "Payer PIN" ? "integer" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"PERSONS.FirstName + "" "" + (IF INDEX(""MF"",PERSONS.Gender) > 0 THEN (PERSONS.Father +  "" "" ) ELSE """")  +  PERSONS.Family + (IF(PERSONS.Gender = ""F"" AND PERSONS.Maiden <> """") THEN ("" ("" + PERSONS.Maiden + "")"") ELSE """")" "Payer Name" "X(74)" ? ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.PERSONS.Gender
"PERSONS.Gender" " G" " X(1)" "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNP-BRW
/* Query rebuild information for BROWSE UNP-BRW
     _TblList          = "ims.UNPAID,ims.CURRENCY OF ims.UNPAID,ims.CODES WHERE ims.UNPAID ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "ims.UNPAID.PIN = LI_PIN
 AND ims.UNPAID.Prm_Status = ""U"""
     _JoinCode[3]      = "ims.CODES.Tbl_Name = ""_UNPAID-REFER-CODE""
  AND ims.CODES.Code = ims.UNPAID.ReferCode"
     _FldNameList[1]   > "_<CALC>"
"UNPAID.ReferCode +  "" ""  +  TRIM(String(UNPAID.SerialNo,"">>>>>>>>9""))" "Reference" "X(20)" ? ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Transaction" "X(17)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.UNPAID.DueDate
"UNPAID.DueDate" "   Due   date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"IF UNPAID.Product <> """" THEN (UNPAID.Product +  ""/""  + Trim(String(UNPAID.Policy_No,"">>>>>>>9""))) ELSE """"" " Policy No" "X(16)" ? ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"UNPAID.TotalFC -  (UNPAID.PaidFC + UNPAID.Discount + UNPAID.AddDiscountFC)" "Outstanding / CY" "->>>,>>>,>>>,>>9.99<" ? ? ? ? ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"CURRENCY.Cur_Short" " C/Y" "X(6)" ? ? ? ? ? ? ? no ?
     _FldNameList[7]   > "_<CALC>"
"(IF UNPAID.Prm_Status = ""W"" THEN ""x"" ELSE """")" "W" "X(1)" ? ? 4 ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE UNP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Outstanding Payable/Receivable Bordereaux by Payer */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print O/S Payables/Receivables */
DO:
   ASSIGN LL_PrintAll LL_Details.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} LL_Details Bn_Print BN_Search Bn_Settle BN_PrintSOA LI_PIN
      WITH FRAME MAIN-FRAME.
   ASSIGN Btn_Cancel:TOOLTIP = "Stop Printing".
   RUN ReportLogic.
   /*
   IF LI_Printed > 0 THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (LC_RepName).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   END.
   */
   ASSIGN Btn_Cancel:TOOLTIP = "Quit Process"
          LL_Started = no.
   ENABLE {&LIST-2} LL_Details Bn_Print BN_Search Bn_Settle BN_PrintSOA LI_PIN
     WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO FILES-BRW.
   APPLY "ENTRY" TO FILES-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_PrintSOA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_PrintSOA MAIN-FRAME
ON CHOOSE OF BN_PrintSOA IN FRAME MAIN-FRAME /* Print Statement */
DO:
   RUN PrintStatement.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Search MAIN-FRAME
ON CHOOSE OF BN_Search IN FRAME MAIN-FRAME /* Alpha Search */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
                   
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
         LC_RETURN = "".
  RUN help\Persons.w(False, "", INPUT-OUTPUT LC_RETURN).
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO WITH FRAME MAIN-FRAME
     ON ENDKEY UNDO, RETURN NO-APPLY
     ON QUIT   UNDO, RETURN NO-APPLY
     ON STOP   UNDO, RETURN NO-APPLY:
     ASSIGN LI_PIN = INTEGER(ENTRY(1,LC_RETURN)).
     DISPLAY LI_PIN WITH FRAME MAIN-FRAME.
     FIND B-PERSONS WHERE B-PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
     IF AVAILABLE B-PERSONS THEN DO:
        IF NOT CAN-FIND(FIRST B-UNPAID WHERE B-UNPAID.PIN = LI_PIN 
                                         AND B-UNPAID.Prm_Status = "U" NO-LOCK) THEN DO:
           MESSAGE "PIN:" LI_PIN "-" (B-PERSONS.FirstName + " " + B-PERSONS.Father + " " +
                            B-PERSONS.Family) SKIP(1)
                   "has no Payable/Receivable Outstanding Records!" SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
        END.
           ASSIGN REP-MSG1 = "Searching for PIN: " + TRIM(STRING(LI_PIN,">>>>>>>9")) +
                             ", Please wait..."
                  REP-MSG1:BGCOLOR = 12
                  REP-MSG1:FGCOLOR = 15
                  LI_FromPIN = LI_PIN
                  LI_ToPIN   = LI_PIN + 10000.
           DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
           RUN OpenQuery.
           REPOSITION MAIN-BRW TO RECID RECID(B-PERSONS) NO-ERROR.
           ASSIGN REP-MSG1:BGCOLOR = 15
                  REP-MSG1:FGCOLOR = 1.
           HIDE REP-MSG1 IN FRAME MAIN-FRAME.
     END.
     APPLY "ENTRY" TO MAIN-BRW.
     APPLY "VALUE-CHANGED" TO MAIN-BRW.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Settle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Settle MAIN-FRAME
ON CHOOSE OF Bn_Settle IN FRAME MAIN-FRAME /* Settle Outstanding */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN acc\PaybPin.w (LI_PIN, "", ?).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_View MAIN-FRAME
ON CHOOSE OF Bn_View IN FRAME MAIN-FRAME /* View file... */
DO:
   IF LC_ViewFile <> "" THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (LC_ViewFile).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   END.
   ELSE DO:
      MESSAGE "No File is Selected!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Close */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FILES-BRW
&Scoped-define SELF-NAME FILES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FILES-BRW MAIN-FRAME
ON VALUE-CHANGED OF FILES-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-FILES THEN DO:
      ASSIGN LC_ViewFile = T-FILES.PFullName
             Bn_View:LABEL = "View file " + T-Files.PFileName
             Bn_View:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN LC_ViewFile = ""
             Bn_View:LABEL = "View file... "
             Bn_View:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-FRAME
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
   APPLY "CHOOSE" TO BN_Search.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-FRAME
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* PIN */
DO:
   ASSIGN {&SELF-NAME}
          LI_FromPIN = LI_PIN
          LI_ToPIN   = LI_PIN + 20000.
   RUN OpenQuery.
   /*
   IF LI_PIN > 0 THEN DO:
      LI_FromPIN = LI_PIN
      FIND B-PERSONS WHERE B-PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
      IF AVAILABLE B-PERSONS THEN DO:
         IF NOT CAN-FIND(FIRST B-UNPAID WHERE B-UNPAID.PIN = LI_PIN 
                                          AND B-UNPAID.Prm_Status = "U" NO-LOCK) THEN DO:
            MESSAGE "PIN:" LI_PIN "-" (B-PERSONS.FirstName + " " + B-PERSONS.Father + " " +
                             B-PERSONS.Family) SKIP(1)
                    "has no Payable/Receivable Outstanding Records!" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
         ELSE DO:
            ASSIGN REP-MSG1 = "Searching for PIN: " + TRIM(STRING(LI_PIN,">>>>>>>9")) +
                              ", Please wait..."
                   REP-MSG1:BGCOLOR = 12
                   REP-MSG1:FGCOLOR = 15.
            DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
            REPOSITION MAIN-BRW TO RECID RECID(B-PERSONS) NO-ERROR.
            ASSIGN REP-MSG1:BGCOLOR = 15
                   REP-MSG1:FGCOLOR = 1.
            HIDE REP-MSG1 IN FRAME MAIN-FRAME.
         END.
      END.
      ELSE DO:
         MESSAGE "PIN:" LI_PIN "Was Not Found!"SKIP(1)
                 "Press F1 for Help or Enter 0 as PIN" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   */
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CurrAcc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CurrAcc MAIN-FRAME
ON VALUE-CHANGED OF LL_CurrAcc IN FRAME MAIN-FRAME /* Including Current A/c */
DO:
  ASSIGN {&SELF-NAME}.
  RUN SetToolTip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Details MAIN-FRAME
ON VALUE-CHANGED OF LL_Details IN FRAME MAIN-FRAME /* with Detailed Transactions */
DO:
  ASSIGN {&SELF-NAME}.
  RUN SetToolTip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintAll MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintAll IN FRAME MAIN-FRAME /* Print All Payers as at: */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetToolTip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_WithCurrAcc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_WithCurrAcc MAIN-FRAME
ON VALUE-CHANGED OF LL_WithCurrAcc IN FRAME MAIN-FRAME /* Current Account(s) */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ANY-PRINTABLE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON OFF-END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_FromPin = LI_PIN
          LI_ToPIN   = LI_PIN + 10000.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON OFF-HOME OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_FromPin = LI_PIN - 10000
          LI_ToPIN   = LI_PIN.
   RUN OpenQuery.
   APPLY "END" TO SELF.
   IF MAIN-BRW:NUM-ITERATIONS = 1 THEN
      APPLY "PAGE-DOWN" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PERSONS THEN DO:
      ASSIGN LC_AD     = PERSONS.PIN
             LC_ACDesc = PERSONS.FirstName + " " + PERSONS.Family
             LI_PIN    = PERSONS.PIN
             LL_WithCurrAcc = CAN-FIND(FIRST ACCOUNTS WHERE ACCOUNTS.PIN = PERSONS.PIN NO-LOCK)
             UNP-BRW:TOOLTIP = LC_ACDesc + " O/S Amounts"
             ACC-BRW:TOOLTIP = LC_ACDesc + " Currenct A/cs"
             Bn_Print:SENSITIVE = yes
             Bn_Settle:SENSITIVE = yes
             Bn_Settle:TOOLTIP = "Settle for " + LC_ACDesc.
      RUN SetToolTip.
      OPEN QUERY UNP-BRW
           FOR EACH UNPAID WHERE UNPAID.PIN = LI_PIN
                             AND INDEX("UW",UNPAID.Prm_Status) > 0 NO-LOCK,
               EACH CURRENCY OF UNPAID NO-LOCK,
               EACH CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE"
                            AND CODES.Code = UNPAID.ReferCode NO-LOCK.
      OPEN QUERY ACC-BRW
           FOR EACH ACCOUNTS WHERE ACCOUNTS.PIN = LI_PIN NO-LOCK.
      DISPLAY LI_PIN LL_WithCurrAcc UNP-BRW ACC-BRW
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN Bn_Print:SENSITIVE = no
             LI_PIN    = 0.
      HIDE LL_WithCurrAcc Bn_Settle UNP-BRW ACC-BRW IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ACC-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* DO NOT CHANGE THIS CODE ************************/
ASSIGN LI_User     = GI_UserNo
       LC_UserID   = GC_UserID
       LD_Today    = TODAY
       LC_Station  = GC_Station
       LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 130)
       LI_Printed  = 0
       LI_FromPIN  = 0
       LI_ToPIN    = 20000.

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
   RUN lib\CanDoIt.p  ("UNPBYPIN", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Program!"
         VIEW-AS ALERT-BOX WARNING.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.
   
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
    IF RETURN-VALUE <> "" THEN UNDO, LEAVE MAIN-BLOCK.
   ASSIGN LC_FilesLoc = LC_FilesLoc + "\acc\eom\".
   
   ASSIGN LL_Started = no
          LC_Choice  = "1".
   CASE LC_Choice:
        WHEN "1" THEN DO:
             ASSIGN LC_InclList = "POL#,REF#"
                    LC_Title    = "OUTSTANDING PAYABLES/RECEIVABLES BY PAYER PIN".
         END.
        WHEN "2" THEN DO:
             ASSIGN LC_InclList = "PAR#"
                    LC_Title    = "OUTSTANDING DOWN PAYMENTS /POLICIES".
         END.
        WHEN "3" THEN DO:
             ASSIGN LC_InclList = "CPA#,CPD#,CRA#,CRD#,PCF#,XPF#"
                    LC_Title    = "OUTSTANDING CLAIM SETTLEMENTS/RECOVERIES".
         END.
   END.

   ASSIGN LC_CYCodes = ""
          LD_GTotal  = 0
          LD_DBTotal = 0
          LD_CRTotal = 0
          LD_ARTotal = 0
          LD_APTotal = 0.
   FOR EACH CURRENCY NO-LOCK:
       ASSIGN i = INTEGER(CURRENCY.Cur_Code)
              LC_CYCodes[i] = ims.CURRENCY.Cur_Short.
   END.
   
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Btn_Cancel.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LL_PrintAll LD_Today LL_Details LL_CurrAcc LI_PIN LL_WithCurrAcc 
      WITH FRAME MAIN-FRAME.
  ENABLE Bn_Print LL_PrintAll LL_Details BN_PrintSOA Btn_Cancel LL_CurrAcc 
         BN_Search LI_PIN MAIN-BRW FILES-BRW UNP-BRW LL_WithCurrAcc ACC-BRW 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW
          FOR EACH PERSONS WHERE PERSONS.PIN >= LI_FromPIN
                             AND PERSONS.PIN <= LI_ToPIN NO-LOCK,
              FIRST UNPAID OF PERSONS
                    WHERE UNPAID.Prm_Status >= "U" NO-LOCK.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintStatement MAIN-FRAME 
PROCEDURE PrintStatement :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
DEF VAR i           AS INT  NO-UNDO.                /* DO NOT CHANGE THIS LINE */
DEF VAR LC_STATUS   AS CHAR NO-UNDO.                /* DO NOT CHANGE THIS LINE */

DEF VAR LC_SumFile          AS CHAR     NO-UNDO.
DEF VAR LC_Cleared          AS CHAR     NO-UNDO.
DEF VAR LC_PrmStatus        AS CHAR     NO-UNDO.
DEF VAR LC_Hdr              AS CHAR     NO-UNDO.
DEF VAR LI_NbrRec           AS INT      NO-UNDO.
DEF VAR LI_Page             AS INT      NO-UNDO.
DEF VAR LC_Product          AS CHAR     NO-UNDO.
DEF VAR LC_Policy           AS CHAR     NO-UNDO.
DEF VAR LC_Payer            AS CHAR     NO-UNDO.
DEF VAR LI_Days             AS INT      NO-UNDO.
DEF VAR LD_Outstanding      AS DEC      NO-UNDO.
DEF VAR LD_AcBal            AS DEC      NO-UNDO.
DEF VAR LL_NamePrinted      AS LOG      NO-UNDO.

/* TEMPLATE CODE ***********************/
ASSIGN LC_RepName = (IF LL_PrintAll 
                        THEN  LC_FilesLoc + "Unp-PIN.Prn" 
                        ELSE  LC_UserDir  + ("U" + TRIM(STRING(LC_FromAD,">>>>>>>9")) + ".Prn"))
       LC_Cleared = " * CLEARED *".
FOR EACH T-Cleared:
    DELETE T-CLEARED.
END.
CLOSE QUERY UNP-BRW.
CLOSE QUERY ACC-BRW.
HIDE UNP-BRW IN FRAME MAIN-FRAME.
HIDE ACC-BRW IN FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started  = yes
       LL_Stopped  = no
       LC_Hdr      = ""
       LD_GTotal   = 0
       LD_DBTotal  = 0
       LD_CRTotal  = 0
       LD_APTotal  = 0
       LD_ARTotal  = 0.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "Date:"                      TO 132
          LC_RepDate                   TO 143   FORMAT "X(10)"     SKIP(1)
        LC_Hdr                         AT 16    FORMAT "X(50)"
          LC_Title                       AT 46  FORMAT "X(50)"
          "Page:"                      TO 132
          STRING(LI_Page,">>,>>9")     TO 143 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "" SKIP(1)
        "Totals:"    TO 156
   WITH FRAME REP-DAILY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

LI_Page = 1.
/* REPORT LOGIC STARTS HERE ********************************** */
FORM                   
    CODES.Eng_Full AT 16 COLUMN-LABEL "Transaction" FORMAT "X(15)"
    LC_Policy            COLUMN-LABEL "Policy No" FORMAT "X(13)"
    CURRENCY.Cur_Short   COLUMN-LABEL "C/Y" FORMAT "X(4)"
    UNPAID.TotalFC       COLUMN-LABEL "Due in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
    UNPAID.PaidFC        COLUMN-LABEL "Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
    UNPAID.Discount      COLUMN-LABEL "Discount in C/Y" FORMAT "->>>,>>>,>>9.99<"
    LD_Outstanding       COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<"
    UNPAID.DueDate       COLUMN-LABEL "Due Date" FORMAT "99/99/9999"
    LI_Days              COLUMN-LABEL "Late" FORMAT ">>>>"
    UNPAID.Prm_Status    COLUMN-LABEL "S" FORMAT "X"
WITH FRAME REPORT-1 DOWN WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.

MAIN-LOOP:
DO WITH FRAME MAIN-FRAME
   ON ERROR UNDO, LEAVE MAIN-LOOP:
   FOR EACH UNPAID WHERE UNPAID.PIN >= LC_FromAD
                     AND UNPAID.PIN <= LC_ToAD 
                     AND UNPAID.Prm_Status >= "U" NO-LOCK,
       EACH PERSONS OF UNPAID NO-LOCK,
       EACH CODES WHERE CODES.Tbl_Name = "_UNPAID-REFER-CODE"
                    AND CODES.Code     = UNPAID.ReferCode NO-LOCK,
       EACH CURRENCY OF UNPAID NO-LOCK
       BREAK BY UNPAID.PIN:
       IF FIRST-OF(UNPAID.PIN) THEN DO:
          ASSIGN LC_ACDesc = {incl\FullName.i}
                 LD_Count  = 0
                 LD_Totals = 0
                 LI_NbrRec = 0.
          IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 10) THEN DO:
             ASSIGN LI_Page = LI_Page + 1.
             PAGE STREAM R-STREAM.
          END.
          IF LL_Details THEN DO:
             DISPLAY STREAM R-STREAM
                     "" SKIP
                     "Payer:" AT 1
                        PERSONS.PIN FORMAT ">>>>>>>9" 
                        " - "
                        LC_ACDesc  FORMAT "X(70)" SKIP(1)
                WITH FRAME REP-PINName WIDTH {&PAGE_WIDTH}
                         NO-LABELS NO-BOX USE-TEXT STREAM-IO.
          END.
          IF LL_CurrAcc THEN DO:
             FOR EACH ACCOUNTS WHERE ACCOUNTS.PIN = UNPAID.PIN NO-LOCK:
                 RUN acc\GetAcBal.p (GC_Fiscal, ACCOUNTS.PIN, ACCOUNTS.PIN_Seq, "FC",
                                     OUTPUT LD_AcBal).
                 IF LD_AcBal <> 0 THEN DO:
                    PROCESS EVENTS.
                    IF LL_Stopped THEN LEAVE MAIN-LOOP.
                    ASSIGN REP-MSG1 = "A/c: " + TRIM(STRING(ACCOUNTS.PIN, ">>>>>>>9")) +
                                      "-"   + STRING(ACCOUNTS.PIN_Seq, "99")
                           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 50 THEN "" ELSE REP-MSG2) + ">".
                    DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
                    IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
                       ASSIGN LI_Page = LI_Page + 1.
                       PAGE STREAM R-STREAM.
                       IF LL_Details THEN DO:
                          DISPLAY STREAM R-STREAM
                                  "" SKIP
                                  "Payer:" AT 1
                                  PERSONS.PIN FORMAT ">>>>>>>9" 
                                  " - (Cont'd) "
                                  LC_ACDesc  FORMAT "X(70)"  SKIP(1)
                             WITH FRAME REP-PINName1 WIDTH {&PAGE_WIDTH}
                                  NO-LABELS NO-BOX USE-TEXT STREAM-IO.
                       END.
                    END.
                    ASSIGN LI_Printed = LI_Printed + 1
                           LI_NbrRec  = LI_NbrRec  + 1
                           i = INTEGER(ACCOUNTS.Cur_Code)
                           LD_AcBal       = - LD_AcBal
                           LD_Outstanding = LD_AcBal.
                    IF LD_Outstanding <> 0 THEN DO:
                       ASSIGN LD_Count [i] = LD_Count [i] + 1
                              LD_Totals[i] = LD_Totals[i] + LD_Outstanding
                              LD_GTotal[i] = LD_GTotal[i] + LD_Outstanding.
                       IF LD_Outstanding > 0 THEN
                          LD_DBTotal[i] = LD_DBTotal[i] + LD_Outstanding.
                       ELSE
                          LD_CRTotal[i] = LD_CRTotal[i] - LD_Outstanding.
                    END.
                    IF LL_Details THEN DO:
                       DISPLAY STREAM R-STREAM
                               REP-MSG1           @ CODES.Eng_Full
                               ACCOUNTS.Acc_Name  @ LC_Policy
                               LC_CYCodes[i]      @ CURRENCY.Cur_Short
                               LD_AcBal           @ UNPAID.TotalFC     
                               ""                 @ UNPAID.PaidFC
                               ""                 @ UNPAID.Discount
                               LD_Outstanding     
                               ACCOUNTS.Last_Trans @ UNPAID.DueDate
                               ""                 @ LI_Days
                               ""                 @ UNPAID.Prm_Status
                          WITH FRAME REPORT-1 DOWN 
                                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
                       DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.
                    END.
                 END.
             END.
          END.
       END.
       ASSIGN LI_Printed = LI_Printed + 1
              LI_NbrRec  = LI_NbrRec  + 1.

       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE MAIN-LOOP.

       ASSIGN REP-MSG1 = "PIN: " + TRIM(STRING(UNPAID.PIN, ">>>>>>>9")) + " - " + 
                         UNPAID.ReferCode + "/" + UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No, ">>>>>>>9"))
              LL_NewPage = no
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1 REP-MSG2
          WITH FRAME MAIN-FRAME.

       IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
          ASSIGN LI_Page = LI_Page + 1.
          PAGE STREAM R-STREAM.
          IF LL_Details THEN DO:
             DISPLAY STREAM R-STREAM
                     "" SKIP
                     "Payer:" AT 1
                     PERSONS.PIN FORMAT ">>>>>>>9" 
                     " - (Cont'd) "
                     LC_ACDesc  FORMAT "X(70)" SKIP(1)
                WITH FRAME REP-PINName2 WIDTH {&PAGE_WIDTH}
                         NO-LABELS NO-BOX USE-TEXT STREAM-IO.
          END.
       END.
               
       ASSIGN LI_Days  = TODAY - UNPAID.DueDate
              LI_Days  = (IF LI_Days < 0 THEN 0 ELSE LI_Days)
              LD_Outstanding = UNPAID.TotalFC - UNPAID.Discount - UNPAID.PaidFC
              LC_Policy = (IF UNPAID.Policy_No > 0 
                              THEN (UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No,">>>>>>>>9")))
                              ELSE (UNPAID.ReferCode + "/" + TRIM(STRING(UNPAID.SerialNo,">>>>>>>>9")))).
       IF LL_Details THEN DO:
          DISPLAY STREAM R-STREAM
                       CODES.Eng_Full AT 16 COLUMN-LABEL "Transaction" FORMAT "X(15)"
                       LC_Policy            COLUMN-LABEL "Policy No" FORMAT "X(13)"
                       CURRENCY.Cur_Short   COLUMN-LABEL "C/Y" FORMAT "X(4)"
                       UNPAID.TotalFC       COLUMN-LABEL "Due in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                       UNPAID.PaidFC        COLUMN-LABEL "Paid in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
                                            WHEN UNPAID.PaidFC <> 0
                       UNPAID.Discount      COLUMN-LABEL "Discount in C/Y" FORMAT "->>>,>>>,>>9.99<"
                                            WHEN UNPAID.Discount <> 0
                       LD_Outstanding       COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<"
                       UNPAID.DueDate       COLUMN-LABEL "Due Date" FORMAT "99/99/9999"
                       LI_Days              COLUMN-LABEL "Late" FORMAT ">>>>"
                       UNPAID.Prm_Status    COLUMN-LABEL "S" FORMAT "X"
                                            WHEN UNPAID.Prm_Status <> "U"
             WITH FRAME REPORT-1 DOWN 
                        WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
          DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.
       END.
       
       IF LD_Outstanding <> 0 THEN DO:
          ASSIGN i = INTEGER(UNPAID.Cur_Code)
                 LD_Count [i] = LD_Count [i] + 1
                 LD_Totals[i] = LD_Totals[i] + LD_Outstanding
                 LD_GTotal[i] = LD_GTotal[i] + LD_Outstanding.
          IF LD_Outstanding < 0 THEN
             LD_APTotal[i] = LD_APTotal[i] - LD_Outstanding.
          ELSE
             LD_ARTotal[i] = LD_ARTotal[i] + LD_Outstanding.
       END.
       IF LAST-OF(UNPAID.PIN) AND 
          (LI_NbrRec > 1 OR yes) THEN DO:
          IF LL_Details THEN DO:
             DISPLAY STREAM R-STREAM
                     "------------------------" AT 102
                WITH FRAME Dash-Frame DOWN 
                           WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX STREAM-IO.
          END.
          LL_NamePrinted = no.
          DO i = 1 TO 99:
             IF LD_Count[i] > 0 THEN DO:
                IF LL_Details THEN DO:
                   DISPLAY STREAM R-STREAM
                           LC_Cleared     FORMAT "X(15)" WHEN LD_Totals[i] = 0
                           LC_CYCodes[i] AT 102 FORMAT "X(4)"
                           LD_Totals [i] FORMAT "->>>,>>>,>>>,>>9.99<"
                      WITH FRAME SUM-Frame DOWN 
                                WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX STREAM-IO.
                   DOWN STREAM R-STREAM 1 WITH FRAME SUM-Frame.
                END.
                ELSE DO:
                   IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
                      ASSIGN LI_Page = LI_Page + 1
                             LL_NamePrinted = no.
                      PAGE STREAM R-STREAM.
                   END.
                   DISPLAY STREAM R-STREAM
                           PERSONS.PIN       AT 10 COLUMN-LABEL "Payer" FORMAT ">>>>>>>9" WHEN NOT LL_NamePrinted
                           LC_Cleared     FORMAT "X(12)" COLUMN-LABEL "O/S Status" WHEN LD_Totals[i] = 0
                           LD_Totals [i]  COLUMN-LABEL "Outstanding" FORMAT "->>>,>>>,>>>,>>9.99<"
                           LC_CYCodes[i]  COLUMN-LABEL "C/Y" FORMAT "X(4)"
                           {incl\FullName.i}       COLUMN-LABEL "Full Name" FORMAT "X(50)" WHEN NOT LL_NamePrinted
                      WITH FRAME SUMMARY-Frame DOWN 
                                WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
                   DOWN STREAM R-STREAM 1 WITH FRAME SUMMARY-Frame.
                   LL_NamePrinted = yes.
                END.
                IF LD_Totals[i] = 0 THEN DO:
                   CREATE T-CLEARED.
                   ASSIGN T-CLEARED.PIN = UNPAID.PIN
                          T-CLEARED.Cur_Code = STRING(i,"99")
                          T-CLEARED.NbrTrans = LD_Count[i].
                END.
             END. 
          END.
       END.
   END.
END.
/*** END OF REPORT MAIN-LOGIC ********************************************/
IF LL_Stopped THEN DO:
   DISPLAY STREAM R-STREAM 
           "*** REPORT CANCELLED BY USER ***"
      WITH FRAME REP-STOPPED WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   DOWN STREAM R-STREAM 1 WITH FRAME REP-STOPPED.
   OUTPUT STREAM R-STREAM CLOSE.
   IF LI_Printed > 0 THEN
      RUN UpdateFiles(LC_RepName).
END.
ELSE DO:
   OUTPUT STREAM R-STREAM CLOSE.
   IF LI_Printed > 0 THEN
      RUN UpdateFiles(LC_RepName).
   ASSIGN LC_SumFile = LC_FilesLoc + "UnpPSum.Prn"
          LI_Page    = 1.
   OUTPUT STREAM R-STREAM TO VALUE(LC_SumFile) PAGED PAGE-SIZE {&PAGE_LENGTH}.

   IF yes or LL_PrintAll THEN DO:
      IF CAN-FIND (FIRST T-CLEARED NO-LOCK) THEN DO:
         ASSIGN LC_Hdr   = "LIST OF PAYERS TO CLEAR"
                LC_Title = "".
         VIEW STREAM R-STREAM FRAME REP-Header.
         FOR EACH T-CLEARED NO-LOCK,
             EACH PERSONS OF T-CLEARED NO-LOCK,
             EACH CURRENCY OF T-CLEARED NO-LOCK:
             IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
                ASSIGN LI_Page = LI_Page + 1.
                PAGE STREAM R-STREAM.
             END.
             LC_Work = {incl\FullName.i}.
             DISPLAY STREAM R-STREAM
                     T-CLEARED.PIN AT 16 COLUMN-LABEL "Payer PIN"
                     CURRENCY.Cur_Short  COLUMN-LABEL "C/Y"
                     T-CLEARED.NbrTrans  
                     LC_Work COLUMN-LABEL "Payer Name To Clear" FORMAT "X(70)"
                WITH FRAME CLEARED-Frame DOWN 
                                WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
         END.
      END.

      ASSIGN LC_Hdr  = "O/S PAYABLES/RECEIVABLES SUMMARY BY C/Y"
             LI_Page = LI_Page + 1.
      PAGE STREAM R-STREAM.
      DO i = 1 TO 99:
         IF LD_GTotal[i] <> 0 OR
            LD_DBTotal[i] <> 0 OR
            LD_CRTotal[i] <> 0 OR
            LD_APTotal[i] <> 0 OR
            LD_ARTotal[i] <> 0   THEN DO:
            IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
               ASSIGN LI_Page = LI_Page + 1.
               PAGE STREAM R-STREAM.
            END.
            DISPLAY STREAM R-STREAM
                    LC_CYCodes[i] AT 1  COLUMN-LABEL "C/Y" FORMAT "X(4)"
                    LD_ARTotal[i]       COLUMN-LABEL "TOTAL RECEIVABLES" FORMAT ">>>,>>>,>>>,>>9.99<"
                                        WHEN LD_ARTotal[i] <> 0
                    LD_APTotal[i]       COLUMN-LABEL "TOTAL PAYABLES"    FORMAT ">>>,>>>,>>>,>>9.99<"
                                        WHEN LD_APTotal[i] <> 0
                    (LD_APTotal[i] - LD_ARTotal[i])
                                        COLUMN-LABEL "REC/PAY. BALANCE"  FORMAT ">>>,>>>,>>>,>>9.99<DR"
                    LD_DBTotal[i]       COLUMN-LABEL "TOTAL DR A/Cs"     FORMAT ">>>,>>>,>>>,>>9.99<"
                                        WHEN LD_DBTotal[i] <> 0
                    LD_CRTotal[i]       COLUMN-LABEL "TOTAL CR A/Cs"     FORMAT ">>>,>>>,>>>,>>9.99<"
                                        WHEN LD_CRTotal[i] <> 0
                    (LD_CRTotal[i] - LD_DBTotal[i])
                                        COLUMN-LABEL "CUR. A/Cs BALANCE" FORMAT ">>>,>>>,>>>,>>9.99<DR"
                                        WHEN LL_CurrAcc
                    (- LD_GTotal[i])    COLUMN-LABEL "TOTAL BALANCE"     FORMAT ">>>,>>>,>>>,>>9.99<DR"
               WITH FRAME CY-Frame DOWN 
                               WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.
            DOWN STREAM R-STREAM 1 WITH FRAME CY-Frame.            
         END.
      END.
      LC_Work = (IF LL_CurrAcc 
                    THEN "NOTE: Current A/cs HAVING at least One Payable/Receivable Transaction were Reported Only."
                    ELSE "NOTE: Current A/cs were not Included in this Report").
      DISPLAY STREAM R-STREAM
              "" SKIP(1)
              LC_Work FORMAT "X(100)" AT 6
         WITH FRAME NOTE-Frame WIDTH {&PAGE_WIDTH} NO-LABELS NO-BOX STREAM-IO.
      OUTPUT STREAM R-STREAM CLOSE.
      RUN UpdateFiles(LC_SumFile).
   END.
END.
ASSIGN LL_Started = no
       REP-MSG1 = (IF LL_Stopped 
                      THEN "Printing was Stopped by User."
                      ELSE (IF LI_Printed > 0 
                               THEN "Printing Normally Terminated."
                               ELSE "Nothing to Print!"))
       REP-MSG2:VISIBLE = no.
DISPLAY REP-MSG1
   WITH FRAME MAIN-FRAME.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetToolTip MAIN-FRAME 
PROCEDURE SetToolTip :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN Bn_Print:TOOLTIP = "Print " +
                             (IF LL_Details THEN "Detailed Report " ELSE "Totals Only ") +
                             "for " + 
                             (IF LL_PrintAll THEN "ALL PAYERS" ELSE LC_ACDesc) +
                             (IF LL_CurrAcc THEN " with" ELSE " w/o") +
                             " Current Accounts".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateFiles MAIN-FRAME 
PROCEDURE UpdateFiles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_FileName AS CHAR NO-UNDO.
DEF VAR LC_File AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work = R-INDEX(PC_FileName, "\").
   IF LI_Work > 0 THEN
      LC_File = SUBSTR(PC_FileName, LI_Work + 1).
   ELSE
      LC_File = PC_FileName.
   FIND T-Files WHERE T-Files.PFileName = LC_File NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-Files THEN DO:
      CREATE T-Files.
      ASSIGN T-Files.PFileName = LC_File
             T-Files.PFullName = PC_FileName.
   END.
   OPEN QUERY FILES-BRW FOR EACH T-FILES NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromAD = 0
             LC_ToAD   = 999999999
             LC_ACDesc = "All Payers' Bordereaux".
   END.
   ELSE DO:
      ASSIGN LC_FromAD = LC_AD
             LC_ToAD   = LC_AD.
   END.
   LL_Work = no.
   MESSAGE "Sure you want to Print" LC_Title SKIP(1)
           "For:" LC_ACDesc SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


