&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-DOCPRINT FOR DOCPRINT.
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER C-POLCOM FOR POLCOM.
DEFINE NEW SHARED TEMP-TABLE T-DOCDET NO-UNDO LIKE DOCDET.
DEFINE NEW SHARED TEMP-TABLE T-DOCPRINT NO-UNDO LIKE DOCPRINT.
DEFINE TEMP-TABLE T-PRODUCT NO-UNDO LIKE PRODUCT.
DEFINE TEMP-TABLE T-REMOVED NO-UNDO LIKE DOCPRINT.
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\PrintDoc.w
  Purpose: Print Insurance Documents
------------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\process.i}
{incl\GetProg.i}
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&SCOPED-DEFINE EXCLUDED-COLLECTORS   "/21,/LA"
/* Local Variable Definitions ---                                       */

DEF VAR LC_Work             AS  CHAR        NO-UNDO.
DEF VAR LI_Work             AS  INT         NO-UNDO.
DEF VAR LL_Work             AS  LOG         NO-UNDO.
DEF VAR LL_Date             AS  DATE        NO-UNDO.

DEF VAR LC_DocType          AS  CHAR        NO-UNDO.
DEF VAR LC_Product          AS  CHAR        NO-UNDO.
DEF VAR LC_WordDoc          AS  CHAR        NO-UNDO.
DEF VAR LL_PrintStatus      AS  LOG         NO-UNDO.
DEF VAR LC_Units            AS  CHAR        NO-UNDO.
DEF VAR LC_UnitsList        AS  CHAR        NO-UNDO.
DEF VAR LC_UnitsCodes       AS  CHAR        NO-UNDO.
DEF VAR LC_Languages        AS  CHAR        NO-UNDO.
DEF VAR LC_Focus            AS  CHAR        NO-UNDO.
DEF VAR DOC-REC             AS  RECID       NO-UNDO.
DEF VAR T-DOCREC            AS  RECID       NO-UNDO.
DEF VAR LL_Halted           AS  LOG         NO-UNDO.
DEF VAR LL_CanDoIt          AS  LOG         NO-UNDO.
DEF VAR LC_Directory        AS  CHAR        NO-UNDO.
DEF VAR LC_Program          AS  CHAR        NO-UNDO.
DEF VAR LC_QueueString      AS  CHAR        NO-UNDO.
DEF VAR LC_ReportName       AS  CHAR        NO-UNDO.
DEF VAR LC_FileName         AS  CHAR        NO-UNDO.
DEF VAR LI_Added            AS  INT         NO-UNDO.
DEF VAR LC_Prefix           AS  CHAR        NO-UNDO.
DEF VAR LC_GCondRef         AS  CHAR        NO-UNDO.
DEF VAR LC_Report           AS  CHAR        NO-UNDO.
DEF VAR LC_Filter           AS  CHAR        NO-UNDO.
DEF VAR LL_QueueEnabled     AS  LOG         NO-UNDO.
DEF VAR LC_DocList          AS  CHAR        NO-UNDO.
DEF VAR LC_DocTypes         AS  CHAR        NO-UNDO.
DEF VAR LI_QueueNbr         AS  INT         NO-UNDO.
DEF VAR LC_ChoiceDesc       AS  CHAR        NO-UNDO.
DEF VAR LC_OrdString        AS  CHAR        NO-UNDO.
DEF VAR LC_DocumentName     AS  CHAR        NO-UNDO.
DEF VAR LC_RemovedFile      AS  CHAR        NO-UNDO.
DEF VAR LC_ArchiveDir       AS  CHAR        NO-UNDO.
DEF VAR LC_ArchiveFile      AS  CHAR        NO-UNDO.
DEF VAR LL_CanRemove        AS  LOG         NO-UNDO.
DEF VAR LL_UwPolicies       AS  LOG         NO-UNDO.
DEF VAR LD_Issued     LIKE SUBFYL.Issued NO-UNDO.
DEF VAR LD_FC_Total   LIKE SUBFYL.FC_Total NO-UNDO.
DEF VAR LC_Agt_Code   LIKE SUBFYL.Agt_Code NO-UNDO.

DEF VAR LI_User             AS INT         NO-UNDO.
DEF VAR LC_Date             AS CHAR        NO-UNDO.

DEF VAR LC_PARAMETERS AS CHAR NO-UNDO. 
DEF STREAM R-STREAM.

{insur\reports\PolSerNo.i "NEW"}

DEF NEW SHARED TEMP-TABLE T-WORDDOC  NO-UNDO
    FIELD DocType       LIKE DOCPRINT.DocType
    FIELD WordDoc       LIKE DOCPRINT.WordDoc
    FIELD Product       LIKE PRODUCT.Product
    FIELD Str_No        AS CHAR 
    FIELD DocLang       LIKE DOCPRINT.DocLang
    FIELD TemplateCode  LIKE PRODUCT.TemplateCode
    FIELD HasDoc        AS LOG
    INDEX T-WORDDOC DocType WordDoc
    INDEX T-PRODDOC Product DocType.

/**** DISABLED CODE **************************
/* MS-Word MailMerge Declarations */
/**** Word MailMerge Variables ****/
DEF STREAM DataStream.
DEF VAR chWord          AS COM-HANDLE NO-UNDO.
DEF VAR cOrgDocument    AS CHAR       NO-UNDO. 
DEF VAR cDataFile       AS CHAR       NO-UNDO. 
DEF VAR cMailMergeFile  AS CHAR       NO-UNDO.
DEF VAR cHeaderFile     AS CHAR       NO-UNDO.
DEF VAR cHeaderFields   AS CHAR       NO-UNDO.
DEF VAR cDocument       AS CHAR       NO-UNDO.

FUNCTION MailMerge RETURNS INTEGER
  ( INPUT ipcDoc          AS CHAR,
    INPUT ipcHeaderFile   AS CHAR,
    INPUT ipcHeaderData   AS CHAR,
    INPUT ipcDataFile     AS CHAR,
    INPUT ipcMailMergeDoc AS CHAR,
    INPUT ipcWordCaption  AS CHAR,
    INPUT ipcDestination  AS CHAR)  FORWARD.
**** DISABLED CODE **************************/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME DOC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES DOCPRINT SUBFYL POLCOM T-DOCPRINT C-POLCOM ~
CURRENCY PRODUCT T-WORDDOC

/* Definitions for BROWSE DOC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-DOC-BRW ~
DOCPRINT.Product +  "/"  +  Trim(String(POLCOM.Policy_No,">>>>>>>9")) ~
POLCOM.PolicyName DOCPRINT.CreatedOn DOCPRINT.IsPrinted 
&Scoped-define ENABLED-FIELDS-IN-QUERY-DOC-BRW 
&Scoped-define QUERY-STRING-DOC-BRW FOR EACH DOCPRINT ~
      WHERE DOCPRINT.DocType = LC_DocType ~
 AND DOCPRINT.Product = LC_Product ~
 AND DOCPRINT.WordDoc = LC_WordDoc ~
 AND DOCPRINT.IsPrinted = LL_PrintStatus NO-LOCK, ~
      EACH SUBFYL OF DOCPRINT NO-LOCK, ~
      EACH POLCOM OF DOCPRINT NO-LOCK ~
    BY DOCPRINT.Product
&Scoped-define OPEN-QUERY-DOC-BRW OPEN QUERY DOC-BRW FOR EACH DOCPRINT ~
      WHERE DOCPRINT.DocType = LC_DocType ~
 AND DOCPRINT.Product = LC_Product ~
 AND DOCPRINT.WordDoc = LC_WordDoc ~
 AND DOCPRINT.IsPrinted = LL_PrintStatus NO-LOCK, ~
      EACH SUBFYL OF DOCPRINT NO-LOCK, ~
      EACH POLCOM OF DOCPRINT NO-LOCK ~
    BY DOCPRINT.Product.
&Scoped-define TABLES-IN-QUERY-DOC-BRW DOCPRINT SUBFYL POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-DOC-BRW DOCPRINT
&Scoped-define SECOND-TABLE-IN-QUERY-DOC-BRW SUBFYL
&Scoped-define THIRD-TABLE-IN-QUERY-DOC-BRW POLCOM


/* Definitions for BROWSE PRINT-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-PRINT-BRW T-DOCPRINT.Product + "/" + Trim(String(C-POLCOM.Policy_No,">>>>>>>9") ) (IF SUBFYL.Sub_SerNo = 0 THEN C-POLCOM.Endors_No ELSE SUBFYL.Endors_No) C-POLCOM.PolicyName (IF SUBFYL.Sub_SerNo = 0 THEN C-POLCOM.Issued ELSE SUBFYL.Issued) CURRENCY.Cur_Short + " " + Trim(String((IF SUBFYL.Sub_SerNo = 0 THEN C-POLCOM.Total_Premium ELSE SUBFYL.FC_Total), "->>>,>>>,>>>,>>9.99<")) T-DOCPRINT.PrintedOn   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PRINT-BRW   
&Scoped-define SELF-NAME PRINT-BRW
&Scoped-define QUERY-STRING-PRINT-BRW FOR EACH T-DOCPRINT NO-LOCK, ~
             EACH C-POLCOM OF T-DOCPRINT NO-LOCK, ~
             EACH SUBFYL OF T-DOCPRINT NO-LOCK, ~
             EACH CURRENCY OF C-POLCOM NO-LOCK         BY T-DOCPRINT.WordDoc         BY T-DOCPRINT.Product         BY C-POLCOM.Policy_No
&Scoped-define OPEN-QUERY-PRINT-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-DOCPRINT NO-LOCK, ~
             EACH C-POLCOM OF T-DOCPRINT NO-LOCK, ~
             EACH SUBFYL OF T-DOCPRINT NO-LOCK, ~
             EACH CURRENCY OF C-POLCOM NO-LOCK         BY T-DOCPRINT.WordDoc         BY T-DOCPRINT.Product         BY C-POLCOM.Policy_No.
&Scoped-define TABLES-IN-QUERY-PRINT-BRW T-DOCPRINT C-POLCOM SUBFYL ~
CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-PRINT-BRW T-DOCPRINT
&Scoped-define SECOND-TABLE-IN-QUERY-PRINT-BRW C-POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-PRINT-BRW SUBFYL
&Scoped-define FOURTH-TABLE-IN-QUERY-PRINT-BRW CURRENCY


/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW ~
PRODUCT.Prod_Desc +  " ("  + PRODUCT.Product +  ")" PRODUCT.Issue_Unit 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW 
&Scoped-define QUERY-STRING-PROD-BRW FOR EACH PRODUCT ~
      WHERE CAN-DO(LC_Units,PRODUCT.Issue_Unit) NO-LOCK
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY PROD-BRW FOR EACH PRODUCT ~
      WHERE CAN-DO(LC_Units,PRODUCT.Issue_Unit) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW PRODUCT


/* Definitions for BROWSE WORD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-WORD-BRW STRING(T-WORDDOC.HasDoc,"+/") + T-WORDDOC.WordDoc   
&Scoped-define ENABLED-FIELDS-IN-QUERY-WORD-BRW   
&Scoped-define SELF-NAME WORD-BRW
&Scoped-define QUERY-STRING-WORD-BRW FOR EACH T-WORDDOC       WHERE T-WORDDOC.DocType = LC_DocType         AND T-WORDDOC.Product = LC_Product         AND INDEX(LC_Languages, ~
      T-WORDDOC.DocLang) > 0 NO-LOCK
&Scoped-define OPEN-QUERY-WORD-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-WORDDOC       WHERE T-WORDDOC.DocType = LC_DocType         AND T-WORDDOC.Product = LC_Product         AND INDEX(LC_Languages, ~
      T-WORDDOC.DocLang) > 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-WORD-BRW T-WORDDOC
&Scoped-define FIRST-TABLE-IN-QUERY-WORD-BRW T-WORDDOC


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-PROD-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Print LC_Choice LC_DocLang CB_DocType ~
CB_Units PROD-BRW LC_Show DOC-BRW WORD-BRW B_Help PRINT-BRW Btn_Close ~
LL_PendingSessions 
&Scoped-Define DISPLAYED-OBJECTS LC_User LC_Choice LC_DocLang CB_DocType ~
CB_Units LC_Hdr-3 LC_Show LC_Hdr1 LC_Msg LL_PendingSessions 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-DOC-BRW 
       MENU-ITEM m_AddAll       LABEL "Add All Policies for current u/w to the queue".

DEFINE MENU POPUP-MENU-PRINT-BRW 
       MENU-ITEM m_Export_To_Excel LABEL "Export To Excel".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ListQueue 
     LABEL "List Queue" 
     SIZE 27.2 BY 1.14 TOOLTIP "Print a List of the Queue Contents"
     FONT 4.

DEFINE BUTTON Bn_ViewPrv 
     LABEL "Confirm Session" 
     SIZE 27.2 BY 1.14 TOOLTIP "Confirm Pending Printing Session"
     FONT 4.

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U NO-FOCUS
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit Printing Process"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Count 
     LABEL "Count Documents" 
     SIZE 27.2 BY 1.14 TOOLTIP "Count Documents in Print Queue"
     FONT 4.

DEFINE BUTTON Btn_Remove 
     LABEL "Remove" 
     SIZE 13.2 BY 1.14 TOOLTIP "Remove Document from Queue"
     FONT 4.

DEFINE BUTTON Btn_RemoveAll 
     LABEL "Remove All" 
     SIZE 13.2 BY 1.14 TOOLTIP "Remove All Documents from Queue"
     FONT 4.

DEFINE BUTTON Btn_Select 
     LABEL "Add Selection to Print Queue" 
     SIZE 37 BY 1.14 TOOLTIP "Add Selection to Print Queue"
     FONT 4.

DEFINE BUTTON Btn_SelectAll 
     LABEL "Add All Displayed Products Documents to Queue" 
     SIZE 54 BY 1.14 TOOLTIP "Add Documents of All Displayed Products"
     FONT 4.

DEFINE BUTTON Btn_TechSheet 
     LABEL "Print Technical Sheets" 
     SIZE 27.2 BY 1.14 TOOLTIP "Print Technical Sheets"
     FONT 4.

DEFINE BUTTON B_CleanPrinted 
     LABEL "Delete ALL Printed Documents" 
     SIZE 37 BY 1.14 TOOLTIP "Physically Delete All Printed Documents"
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U NO-FOCUS
     LABEL "Help" 
     SIZE 5.6 BY 1.24 TOOLTIP "Help"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U NO-FOCUS
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Queue List"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE CB_DocType AS CHARACTER FORMAT "X(256)":U INITIAL "Policy/Amendment/Renewal" 
     LABEL "View" 
     VIEW-AS COMBO-BOX INNER-LINES 7
     LIST-ITEMS "Policy/Amendment/Renewal","Reinsurance Slip","Due From Notice","Policy Cancellation","ID Cards","Non-Technical Endorsement","Print Vignette" 
     DROP-DOWN-LIST
     SIZE 38.4 BY 1 TOOLTIP "Select Documents to Print"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE CB_Units AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     LABEL "of Unit" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "All" 
     DROP-DOWN-LIST
     SIZE 38.4 BY 1 TOOLTIP "Select Unit(s)"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Hdr-3 AS CHARACTER FORMAT "X(256)":U INITIAL "Documents" 
     VIEW-AS FILL-IN 
     SIZE 16.6 BY 1.1
     BGCOLOR 3 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Hdr1 AS CHARACTER FORMAT "X(256)":U INITIAL "Queue" 
     VIEW-AS FILL-IN 
     SIZE 11.2 BY 1.14 TOOLTIP " Print Queue"
     BGCOLOR 1 FGCOLOR 11 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Msg AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 56.2 BY 1.14
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN 
     SIZE 38.4 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Done AS DECIMAL FORMAT ">>>9.99%":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 10.6 BY 1.14
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Choice AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Documents", "0",
"To Print Only", "1",
"Printed Documents", "2"
     SIZE 22 BY 2.62 TOOLTIP "What do you want to See?"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DocLang AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", "A",
"English", "0",
"French", "1",
"Arabic", "2"
     SIZE 16.6 BY 3.52 TOOLTIP "Select Language of Documents to Print"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Order AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Policy No", "1",
"PolicyHolder", "2",
"Agent/PolicyHolder", "3",
"Collector/Payer", "4"
     SIZE 22.2 BY 2.95 TOOLTIP "Set Printing Order to"
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Show AS CHARACTER INITIAL "2" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Sections", "1",
"w/Documnts", "2"
     SIZE 15.8 BY 1.71 TOOLTIP "Show All Section?"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-75
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.2 BY 4.19.

DEFINE RECTANGLE RECT-77
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24 BY 3.14.

DEFINE RECTANGLE RECT-78
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.2 BY 1.76.

DEFINE RECTANGLE RECT-79
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.2 BY 9.29.

DEFINE RECTANGLE RECT-80
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 4.19.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.8 BY 2.14.

DEFINE VARIABLE LL_PendingSessions AS LOGICAL INITIAL no 
     LABEL "Pending" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .81 TOOLTIP "Pending Printing Sessions Exist?"
     FGCOLOR 12 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY DOC-BRW FOR 
      DOCPRINT, 
      SUBFYL, 
      POLCOM SCROLLING.

DEFINE QUERY PRINT-BRW FOR 
      T-DOCPRINT, 
      C-POLCOM, 
      SUBFYL, 
      CURRENCY SCROLLING.

DEFINE QUERY PROD-BRW FOR 
      PRODUCT SCROLLING.

DEFINE QUERY WORD-BRW FOR 
      T-WORDDOC SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DOC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DOC-BRW MAIN-FRAME _STRUCTURED
  QUERY DOC-BRW NO-LOCK DISPLAY
      DOCPRINT.Product +  "/"  +  Trim(String(POLCOM.Policy_No,">>>>>>>9")) COLUMN-LABEL "Policy no" FORMAT "X(13)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(45)":U
            COLUMN-FONT 4
      DOCPRINT.CreatedOn FORMAT "99/99/9999":U
      DOCPRINT.IsPrinted COLUMN-LABEL "Pr?" FORMAT " x/":U COLUMN-FGCOLOR 9 COLUMN-FONT 4
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 81.8 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Available Documents".

DEFINE BROWSE PRINT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PRINT-BRW MAIN-FRAME _FREEFORM
  QUERY PRINT-BRW NO-LOCK DISPLAY
      T-DOCPRINT.Product +  "/"  +  Trim(String(C-POLCOM.Policy_No,">>>>>>>9") ) COLUMN-LABEL "Policy no" FORMAT "X(13)"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      (IF SUBFYL.Sub_SerNo = 0 THEN C-POLCOM.Endors_No ELSE SUBFYL.Endors_No) COLUMN-LABEL "End/Rcpt" FORMAT ">>>>>>>>"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      C-POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(42)"
            COLUMN-FONT 4
      (IF SUBFYL.Sub_SerNo = 0 THEN C-POLCOM.Issued ELSE SUBFYL.Issued) COLUMN-LABEL "Issue date" FORMAT "99/99/9999"
      CURRENCY.Cur_Short +  " "  + 
         Trim(String((IF SUBFYL.Sub_SerNo = 0 THEN C-POLCOM.Total_Premium ELSE SUBFYL.FC_Total), "->>>,>>>,>>>,>>9.99<")) COLUMN-LABEL "Total Premium" FORMAT "X(24)"
      T-DOCPRINT.PrintedOn COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 121.2 BY 11.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .81 TOOLTIP "Documents to Print".

DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW MAIN-FRAME _STRUCTURED
  QUERY PROD-BRW DISPLAY
      PRODUCT.Prod_Desc +  " ("  + PRODUCT.Product +  ")" COLUMN-LABEL "Insurance Product" FORMAT "X(40)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      PRODUCT.Issue_Unit COLUMN-LABEL "Unit" FORMAT "99":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 50 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Insurance Products".

DEFINE BROWSE WORD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS WORD-BRW MAIN-FRAME _FREEFORM
  QUERY WORD-BRW DISPLAY
      STRING(T-WORDDOC.HasDoc,"+/") + T-WORDDOC.WordDoc
           COLUMN-FGCOLOR 1 COLUMN-FONT 4 LABEL "Section" FORMAT "X(12)" COLUMN-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 16.6 BY 4.43
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Available Document Types".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Print AT ROW 1.33 COL 134.8
     LC_User AT ROW 1 COL 11.8 COLON-ALIGNED
     LC_Choice AT ROW 1.43 COL 53.8 HELP
          "Select what to List" NO-LABEL
     Btn_Select AT ROW 1.43 COL 97.6
     LC_DocLang AT ROW 1.71 COL 78.2 NO-LABEL
     CB_DocType AT ROW 2.1 COL 11.8 COLON-ALIGNED HELP
          "Select Documents to Print"
     Btn_SelectAll AT ROW 2.76 COL 97.6
     CB_Units AT ROW 3.24 COL 11.8 COLON-ALIGNED HELP
          "Select Issuing Unit(s)"
     B_CleanPrinted AT ROW 4.05 COL 97.6
     LC_Hdr-3 AT ROW 4.19 COL 135 NO-LABEL
     PROD-BRW AT ROW 4.33 COL 2.2 HELP
          "Select Insurance Product"
     LC_Show AT ROW 5.05 COL 53.8 NO-LABEL
     DOC-BRW AT ROW 5.48 COL 71
     WORD-BRW AT ROW 6.91 COL 53.4
     LC_Hdr1 AT ROW 11.48 COL 2.2 NO-LABEL
     LC_Msg AT ROW 11.48 COL 11.8 COLON-ALIGNED NO-LABEL
     B_Help AT ROW 1.33 COL 140.6
     LD_Done AT ROW 11.48 COL 32.6 COLON-ALIGNED NO-LABEL
     PRINT-BRW AT ROW 12.76 COL 2
     Btn_Count AT ROW 13.52 COL 125.4
     Btn_TechSheet AT ROW 14.81 COL 125.4
     Bn_ListQueue AT ROW 16.05 COL 125.2
     Btn_Close AT ROW 1.33 COL 146.2
     LC_Order AT ROW 17.52 COL 129.2 NO-LABEL
     Btn_Remove AT ROW 20.71 COL 125.2
     Btn_RemoveAll AT ROW 20.71 COL 139.4
     LL_PendingSessions AT ROW 21.86 COL 125.4
     Bn_ViewPrv AT ROW 22.67 COL 125.2
     RECT-78 AT ROW 22.24 COL 124.4
     RECT-77 AT ROW 1.14 COL 53
     RECT-80 AT ROW 1.19 COL 77.4
     RECT-75 AT ROW 1.19 COL 96.4
     RECT-79 AT ROW 13.05 COL 124.4
     RECT-81 AT ROW 4.71 COL 53
     " Queue Management" VIEW-AS TEXT
          SIZE 21.4 BY .67 AT ROW 12.67 COL 125.8
          FONT 4
     "By:" VIEW-AS TEXT
          SIZE 3.2 BY .67 AT ROW 17.43 COL 125.2
          FONT 4
     " Language" VIEW-AS TEXT
          SIZE 11.8 BY .62 AT ROW 1.05 COL 79.2
          FONT 4
     "Show" VIEW-AS TEXT
          SIZE 6.2 BY .67 AT ROW 4.33 COL 54.6
          FONT 4
     SPACE(93.39) SKIP(19.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Printing Insurance Documents".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-DOCPRINT B "?" ? ims DOCPRINT
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: C-POLCOM B "?" ? ims POLCOM
      TABLE: T-DOCDET T "NEW SHARED" NO-UNDO ims DOCDET
      TABLE: T-DOCPRINT T "NEW SHARED" NO-UNDO ims DOCPRINT
      TABLE: T-PRODUCT T "?" NO-UNDO ims PRODUCT
      TABLE: T-REMOVED T "?" NO-UNDO ims DOCPRINT
      TABLE: T-SUBFYL T "NEW SHARED" NO-UNDO ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB PROD-BRW LC_Hdr-3 MAIN-FRAME */
/* BROWSE-TAB DOC-BRW LC_Show MAIN-FRAME */
/* BROWSE-TAB WORD-BRW DOC-BRW MAIN-FRAME */
/* BROWSE-TAB PRINT-BRW LD_Done MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_ListQueue IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_ViewPrv IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Count IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Remove IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_RemoveAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Select IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_SelectAll IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_TechSheet IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_CleanPrinted IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "DOCPRINT-FORM".

ASSIGN 
       CB_DocType:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "01,02,03,11,ID,21,VG".

ASSIGN 
       DOC-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-DOC-BRW:HANDLE
       DOC-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN LC_Hdr-3 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Hdr1 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Msg IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_Order IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Order:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_User IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Done IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Done:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       PRINT-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-PRINT-BRW:HANDLE.

/* SETTINGS FOR RECTANGLE RECT-75 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-77 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-78 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-79 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-80 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-81 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DOC-BRW
/* Query rebuild information for BROWSE DOC-BRW
     _TblList          = "ims.DOCPRINT,ims.SUBFYL OF ims.DOCPRINT,ims.POLCOM OF ims.DOCPRINT"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.DOCPRINT.Product|yes"
     _Where[1]         = "DOCPRINT.DocType = LC_DocType
 AND DOCPRINT.Product = LC_Product
 AND DOCPRINT.WordDoc = LC_WordDoc
 AND DOCPRINT.IsPrinted = LL_PrintStatus"
     _FldNameList[1]   > "_<CALC>"
"DOCPRINT.Product +  ""/""  +  Trim(String(POLCOM.Policy_No,"">>>>>>>9""))" "Policy no" "X(13)" ? 15 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLCOM.PolicyName
"POLCOM.PolicyName" "Policy Holder" "X(45)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   = ims.DOCPRINT.CreatedOn
     _FldNameList[4]   > "_<CALC>"
"DOCPRINT.IsPrinted" "Pr?" " x/" ? ? 9 4 9 15 4 no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE DOC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PRINT-BRW
/* Query rebuild information for BROWSE PRINT-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-DOCPRINT NO-LOCK,
      EACH C-POLCOM OF T-DOCPRINT NO-LOCK,
      EACH SUBFYL OF T-DOCPRINT NO-LOCK,
      EACH CURRENCY OF C-POLCOM NO-LOCK
        BY T-DOCPRINT.WordDoc
        BY T-DOCPRINT.Product
        BY C-POLCOM.Policy_No.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Query            is NOT OPENED
*/  /* BROWSE PRINT-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW
/* Query rebuild information for BROWSE PROD-BRW
     _TblList          = "ims.PRODUCT"
     _Where[1]         = "CAN-DO(LC_Units,PRODUCT.Issue_Unit)"
     _FldNameList[1]   > "_<CALC>"
"PRODUCT.Prod_Desc +  "" (""  + PRODUCT.Product +  "")""" "Insurance Product" "X(40)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Issue_Unit
"PRODUCT.Issue_Unit" "Unit" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE WORD-BRW
/* Query rebuild information for BROWSE WORD-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-WORDDOC
      WHERE T-WORDDOC.DocType = LC_DocType
        AND T-WORDDOC.Product = LC_Product
        AND INDEX(LC_Languages,T-WORDDOC.DocLang) > 0 NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "DOCPRINT.Product = LC_Product
 AND INDEX(LC_Languages,DOCPRINT.DocLang) > 0"
     _Query            is NOT OPENED
*/  /* BROWSE WORD-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Printing Insurance Documents */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ListQueue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ListQueue MAIN-FRAME
ON CHOOSE OF Bn_ListQueue IN FRAME MAIN-FRAME /* List Queue */
DO:
   RUN PrintQueueList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ViewPrv
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ViewPrv MAIN-FRAME
ON CHOOSE OF Bn_ViewPrv IN FRAME MAIN-FRAME /* Confirm Session */
DO:
   RUN CreatePrvSession.
   IF CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Prefix NO-LOCK) THEN DO:
      ENABLE Bn_ViewPrv WITH FRAME MAIN-FRAME.
      ASSIGN LL_PendingSessions = yes
             LL_QueueEnabled = no.
   END.
   ELSE DO:
      DISABLE Bn_ViewPrv WITH FRAME MAIN-FRAME.
      ASSIGN LL_PendingSessions = no
             LL_QueueEnabled = yes.
   END.
   DISPLAY LL_PendingSessions WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO PROD-BRW.
   APPLY "ENTRY" TO PROD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Count
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Count MAIN-FRAME
ON CHOOSE OF Btn_Count IN FRAME MAIN-FRAME /* Count Documents */
DO:
   Run CountQueue.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Remove
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Remove MAIN-FRAME
ON CHOOSE OF Btn_Remove IN FRAME MAIN-FRAME /* Remove */
DO:
  FIND T-DOCPRINT WHERE RECID(T-DOCPRINT) = T-DOCREC NO-ERROR. 
  IF AVAILABLE T-DOCPRINT THEN DO:
     DELETE T-DOCPRINT.
     RUN OpenPrintQuery.
     ASSIGN LC_Msg = "Record Removed from Queue.".
     DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
     IF NOT CAN-FIND(FIRST T-DOCPRINT NO-LOCK) THEN DO:
        LC_QueueString = "".
        ENABLE CB_DocType WITH FRAME MAIN-FRAME.
        DISABLE Btn_TechSheet Bn_ListQueue WITH FRAME MAIN-FRAME.
        ASSIGN LC_Msg = "Record Removed from Queue - Queue is Empty.".
        DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
        IF CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Prefix NO-LOCK) THEN DO:
           APPLY "VALUE-CHANGED" TO CB_DocType.
           RETURN.
        END.
     END.
  END.
  APPLY "ENTRY" TO PRINT-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_RemoveAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_RemoveAll MAIN-FRAME
ON CHOOSE OF Btn_RemoveAll IN FRAME MAIN-FRAME /* Remove All */
DO:
  FOR EACH T-DOCPRINT:
      DELETE T-DOCPRINT.
  END.
  RUN OpenPrintQuery.
  ENABLE  CB_DocType    WITH FRAME MAIN-FRAME.
  DISABLE Btn_TechSheet Bn_ListQueue WITH FRAME MAIN-FRAME.
  ASSIGN LC_QueueString = ""
         LC_Msg = "All Records were Removed from Queue - Queue is Empty.".
  DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
  APPLY "VALUE-CHANGED" TO CB_DocType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Select MAIN-FRAME
ON CHOOSE OF Btn_Select IN FRAME MAIN-FRAME /* Add Selection to Print Queue */
DO:
   RUN AddToQueue.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SelectAll MAIN-FRAME
ON CHOOSE OF Btn_SelectAll IN FRAME MAIN-FRAME /* Add All Displayed Products Documents to Queue */
DO:
   RUN AddAllDocuments. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_TechSheet
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_TechSheet MAIN-FRAME
ON CHOOSE OF Btn_TechSheet IN FRAME MAIN-FRAME /* Print Technical Sheets */
DO:
   RUN PrintTechSheets.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_CleanPrinted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CleanPrinted MAIN-FRAME
ON CHOOSE OF B_CleanPrinted IN FRAME MAIN-FRAME /* Delete ALL Printed Documents */
DO:
   RUN RemovePrinted.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN StartPrinting.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_DocType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_DocType MAIN-FRAME
ON END-ERROR OF CB_DocType IN FRAME MAIN-FRAME /* View */
DO:
   APPLY "CHOOSE" TO Btn_Close. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_DocType MAIN-FRAME
ON ENTRY OF CB_DocType IN FRAME MAIN-FRAME /* View */
DO:
   ASSIGN LC_Focus = "DOCTYPE"
          Btn_Select:SENSITIVE = no
          Btn_SelectAll:SENSITIVE = no
          Btn_Remove:SENSITIVE = no
          Btn_RemoveAll:SENSITIVE = no
          B_Print:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_DocType MAIN-FRAME
ON VALUE-CHANGED OF CB_DocType IN FRAME MAIN-FRAME /* View */
DO:
   ASSIGN {&SELF-NAME}
          LC_DocumentName = {&SELF-NAME}:SCREEN-VALUE
          LI_Work = LOOKUP({&SELF-NAME}:SCREEN-VALUE, {&SELF-NAME}:LIST-ITEMS)
          LC_DocType = ENTRY(LI_Work, {&SELF-NAME}:PRIVATE-DATA) 
          LC_Prefix = "S" + GC_Station + LC_DocType
          LL_QueueEnabled = yes.

   IF CAN-FIND(FIRST DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Prefix NO-LOCK) THEN DO:
      MESSAGE "Previous Printing Session is Still Pending Confirmation." SKIP(1)
              "You need to Confirm the Previous Session Status before" SKIP
              "Printing any other" CB_DocType:SCREEN-VALUE "Document!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      ASSIGN LL_QueueEnabled = no
             Bn_ViewPrv:LABEL = "Confirm Session"
             Bn_ViewPrv:TOOLTIP = "Confirm Pending Printing Session".
   END.
   LL_PendingSessions = NOT LL_QueueEnabled.
   DISPLAY LL_PendingSessions WITH FRAME MAIN-FRAME.
   Bn_ViewPrv:SENSITIVE = NOT LL_QueueEnabled.
   IF GL_Develop OR
      GL_Admin THEN DO:
      ASSIGN Bn_ViewPrv:LABEL = "Confirm Sessions"
             Bn_ViewPrv:TOOLTIP = "Confirm Pending Printing Sessions".
      ENABLE Bn_ViewPrv WITH FRAME MAIN-FRAME.
   END.
   RUN OpenWordQuery.
   APPLY "VALUE-CHANGED" TO PROD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Units
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Units MAIN-FRAME
ON ENTRY OF CB_Units IN FRAME MAIN-FRAME /* of Unit */
DO:
   ASSIGN LC_Focus = "SELUNIT"
          Btn_Select:SENSITIVE = no
          Btn_SelectAll:SENSITIVE = no
          Btn_Remove:SENSITIVE = no
          Btn_RemoveAll:SENSITIVE = no
          B_Print:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Units MAIN-FRAME
ON VALUE-CHANGED OF CB_Units IN FRAME MAIN-FRAME /* of Unit */
DO:
   ASSIGN {&SELF-NAME}
          LI_Work = LOOKUP({&SELF-NAME}:SCREEN-VALUE, {&SELF-NAME}:LIST-ITEMS).
   IF LI_Work = 1 THEN
      LC_Units = SUBSTR({&SELF-NAME}:PRIVATE-DATA,4).
   ELSE
      LC_Units = ENTRY(LI_Work, {&SELF-NAME}:PRIVATE-DATA).
   RUN OpenProdQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DOC-BRW
&Scoped-define SELF-NAME DOC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DOC-BRW MAIN-FRAME
ON ENTRY OF DOC-BRW IN FRAME MAIN-FRAME
DO:
    IF AVAILABLE DOCPRINT THEN 
       ASSIGN DOC-REC              = RECID(DOCPRINT).
   ASSIGN LC_Focus = "DOC"
          Btn_SelectAll:SENSITIVE = no
          Btn_Remove:SENSITIVE = no
          B_Print:SENSITIVE = no
          Btn_RemoveAll:SENSITIVE = no.
   {\dqprog\incl\TM-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DOC-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF DOC-BRW IN FRAME MAIN-FRAME
DO:
   IF Btn_Select:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_Select.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DOC-BRW MAIN-FRAME
ON RETURN OF DOC-BRW IN FRAME MAIN-FRAME
DO:
IF Btn_Select:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_Select.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DOC-BRW MAIN-FRAME
ON VALUE-CHANGED OF DOC-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE DOCPRINT THEN DO:
      ASSIGN DOC-REC = RECID(DOCPRINT)
             Btn_Select:SENSITIVE = LL_QueueEnabled
             Btn_Select:TOOLTIP   = "Add Selected Document to Print Queue".
   END.
   ELSE DO:
      ASSIGN DOC-REC = ?
             Btn_Select:SENSITIVE = no
             Btn_TechSheet:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Choice MAIN-FRAME
ON ENTRY OF LC_Choice IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Focus = "SETSTATUS"
          Btn_Select:SENSITIVE = no
          Btn_SelectAll:SENSITIVE = no
          Btn_Remove:SENSITIVE = no
          Btn_RemoveAll:SENSITIVE = no
          B_Print:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Choice MAIN-FRAME
ON VALUE-CHANGED OF LC_Choice IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   CASE LC_Choice:
        WHEN "0" THEN ASSIGN LL_PrintStatus = ?
                             LC_ChoiceDesc  = "".
        WHEN "1" THEN ASSIGN LL_PrintStatus = no
                             LC_ChoiceDesc  = "Not Yet Printed".
        WHEN "2" THEN ASSIGN LL_PrintStatus = yes
                             LC_ChoiceDesc  = "Already Printed".
   END CASE.
   RUN OpenDocQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DocLang
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DocLang MAIN-FRAME
ON ENTRY OF LC_DocLang IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Focus = "SELLANG"
          Btn_Select:SENSITIVE = no
          Btn_SelectAll:SENSITIVE = no
          Btn_Remove:SENSITIVE = no
          Btn_RemoveAll:SENSITIVE = no
          B_Print:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DocLang MAIN-FRAME
ON VALUE-CHANGED OF LC_DocLang IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF LC_DocLang = "A"
      THEN LC_Languages = "012".
      ELSE LC_Languages = LC_DocLang.
   RUN OpenWordQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Order
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Order MAIN-FRAME
ON VALUE-CHANGED OF LC_Order IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Order.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Show MAIN-FRAME
ON VALUE-CHANGED OF LC_Show IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Show.
   RUN OpenProdQuery.
   RUN OpenWordQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PendingSessions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PendingSessions MAIN-FRAME
ON VALUE-CHANGED OF LL_PendingSessions IN FRAME MAIN-FRAME /* Pending */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_AddAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_AddAll MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_AddAll /* Add All Policies for current u/w to the queue */
DO:
    ASSIGN LL_UwPolicies = TRUE.
    RUN AddSelectedRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Export_To_Excel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Export_To_Excel MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_Export_To_Excel /* Export To Excel */
DO:
    APPLY "HOME" TO PRINT-BRW IN FRAME MAIN-FRAME.
    FIND DOCPRINT WHERE RECID(DOCPRINT) = DOC-REC NO-LOCK NO-ERROR.
    IF AVAILABLE DOCPRINT THEN DO:
        ASSIGN DOC-REC = RECID(DOCPRINT)
               PRINT-BRW:PRIVATE-DATA IN FRAME MAIN-FRAME= "Policies: ". 
        RUN util\BrwSend.w (PRINT-BRW:HANDLE IN FRAME MAIN-FRAME).
        REPOSITION PRINT-BRW TO RECID DOC-REC NO-ERROR.
        RETURN "".
    END.
    ELSE DO:
        MESSAGE "No information to export." VIEW-AS ALERT-BOX.
        RETURN "ERROR".
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PRINT-BRW
&Scoped-define SELF-NAME PRINT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRINT-BRW MAIN-FRAME
ON DELETE-CHARACTER OF PRINT-BRW IN FRAME MAIN-FRAME
DO:
  IF Btn_Remove:SENSITIVE THEN
     APPLY "CHOOSE" TO Btn_Remove.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRINT-BRW MAIN-FRAME
ON ENTRY OF PRINT-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Focus = "PRINT"
          Btn_SelectAll:SENSITIVE = no
          Btn_Select:SENSITIVE = no.
   CASE LC_DocType:
        WHEN "01" OR
        WHEN "03" OR
        WHEN "11" OR
        WHEN "VG" THEN DO:
             DISPLAY LC_Order WITH FRAME MAIN-FRAME.
             ENABLE  LC_Order WITH FRAME MAIN-FRAME.
        END.
        WHEN "02" THEN DO:
             HIDE LC_Order IN FRAME MAIN-FRAME.
             LC_Order = "1".   /* by Policy No */
        END.
        WHEN "12" THEN DO:
             HIDE LC_Order IN FRAME MAIN-FRAME.
             LC_Order = "2".   /* by PolicHolder */
        END.
   END CASE.
/*   APPLY "VALUE-CHANGED" TO PRINT-BRW.*/
   {\dqprog\incl\TM-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRINT-BRW MAIN-FRAME
ON VALUE-CHANGED OF PRINT-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-DOCPRINT THEN DO:
      ASSIGN T-DOCREC = RECID(T-DOCPRINT)
             B_Print:SENSITIVE = yes 
             Btn_Remove:SENSITIVE = yes
             Btn_RemoveAll:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN T-DOCREC = ?
             B_Print:SENSITIVE = no
             Btn_Remove:SENSITIVE = no
             Btn_RemoveAll:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON ENTRY OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Focus = "PROD"
          B_Print:SENSITIVE = no
          Btn_Remove:SENSITIVE = no
          Btn_RemoveAll:SENSITIVE = no.
   {\dqprog\incl\TM-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   IF Btn_Select:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_Select.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON VALUE-CHANGED OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PRODUCT THEN DO:
      IF LC_Product <> PRODUCT.Product THEN DO:
         ASSIGN LC_Product = PRODUCT.Product
                LC_Work = "Add " + PRODUCT.Prod_Desc + " Documents to Print Queue".
         RUN OpenWordQuery.
      END.
      ELSE DO:
         APPLY "VALUE-CHANGED" TO WORD-BRW.
      END.
      ASSIGN Btn_SelectAll:SENSITIVE = LL_QueueEnabled AND LC_Choice <> "0" AND LC_DocType <> "01"
             Btn_Select:SENSITIVE    = LL_QueueEnabled AND LC_Choice <> "0"
             Bn_ViewPrv:SENSITIVE    = NOT LL_QueueEnabled OR GL_Develop OR GL_Admin.
   END.
   ELSE DO:
      ASSIGN LC_Product = ?
             Btn_SelectAll:SENSITIVE = no
             Btn_Select:SENSITIVE    = no
             Bn_ViewPrv:SENSITIVE    = NOT LL_QueueEnabled OR GL_Develop OR GL_Admin
             LC_Work                 = "".
   END.
   ASSIGN Btn_Select:TOOLTIP = LC_Work.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME WORD-BRW
&Scoped-define SELF-NAME WORD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL WORD-BRW MAIN-FRAME
ON ENTRY OF WORD-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Focus = "WORD"
          Btn_SelectAll:SENSITIVE = no
          Btn_Remove:SENSITIVE = no
          B_Print:SENSITIVE = no
          Btn_RemoveAll:SENSITIVE = no.
   {\dqprog\incl\TM-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL WORD-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF WORD-BRW IN FRAME MAIN-FRAME
DO:
   IF Btn_Select:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_Select.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL WORD-BRW MAIN-FRAME
ON VALUE-CHANGED OF WORD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-WORDDOC THEN DO:
      ASSIGN LC_WordDoc  = T-WORDDOC.WordDoc
             Btn_Select:SENSITIVE = LL_QueueEnabled AND LC_Choice <> "0"
             Btn_Select:TOOLTIP   = "Add Selected Section Documents to Print Queue".
      /* MESSAGE T-WORDDOC.DocType "/" T-WORDDOC.WordDoc SKIP
              T-WORDDOC.HasDoc. */
   END.
   ELSE DO:
      ASSIGN LC_WordDoc = ?
             Btn_Select:SENSITIVE = no
             Btn_Select:TOOLTIP   = "".
   END.
   RUN OpenDocQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DOC-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN lib\CanDoIt.p  ("POLCOM", "CanPrint", OUTPUT LL_CanDoIt).
IF NOT LL_CanDoIt THEN DO:
   MESSAGE "Sorry, but you're not Authorized to run this Process."
      VIEW-AS ALERT-BOX INFORMATION.
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  &ENDIF
   RETURN.
END.
RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_Directory).
ASSIGN LC_ArchiveDir = LC_Directory + "\Insur\" + GC_CoDir + "\"
       LC_Directory  = LC_Directory + "\Insur\" + GC_CoDir + "\Worddoc\".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO CB_DocType.
   WAIT-FOR CHOOSE OF Btn_Close.
END.

/*** RUN CleanMSWord.             DISABLE CODE ***/

RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF

/*** 
   \dqprog\incl\WordPol.i     /* MS-Word MailMerge Procedures and Functions */
***/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddAllDocuments MAIN-FRAME 
PROCEDURE AddAllDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no.
   MESSAGE "Sure you want ALL" CB_DocType:SCREEN-VALUE SKIP
           LC_ChoiceDesc "Documents Sent to the Print Queue?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   ASSIGN LI_Work  = 0
          LI_Added = 0.
          LC_Msg   = "Adding All Documents, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   LC_Msg = "".
   FOR EACH PRODUCT   WHERE CAN-DO(LC_Units,PRODUCT.Issue_Unit) NO-LOCK,
       EACH T-WORDDOC WHERE T-WORDDOC.Product  = PRODUCT.Product 
                        AND T-WORDDOC.DocType  = LC_DocType 
                        AND T-WORDDOC.HasDoc   = yes NO-LOCK,
       EACH DOCPRINT  WHERE DOCPRINT.DocType   = LC_DocType
                        AND DOCPRINT.IsPrinted = LL_PrintStatus 
                        AND DOCPRINT.Product   = PRODUCT.Product NO-LOCK,
              EACH POLCOM    WHERE POLCOM.pol_Serno  = DOCPRINT.Pol_Serno
                        AND IF LC_DocType = "03" THEN(IF LOOKUP(POLCOM.Col_Code, {&EXCLUDED-COLLECTORS}) = 0 THEN TRUE ELSE FALSE) ELSE TRUE
                        NO-LOCK :
              IF DOCPRINT.Sub_SerNo = 0 AND (MONTH(polcom.issued) <> INT (ENTRY ( 1 , LC_DATe)) 
                                           OR YEAR(polcom.issued) <> INT (ENTRY ( 2 , LC_DATe))) THEN NEXT.
            IF  LI_User <> 0 AND POLCOM.USER_No <> li_user  THEN NEXT.          
            FIND Subfyl WHERE SUBFYL.Sub_Serno   = DOCPRINT.Sub_SerNo  NO-LOCK NO-ERROR.
            IF DOCPRINT.Sub_SerNo > 0  AND AVAILABLE subfyl 
                            AND (MONTH (SUBFYL.Issued) <> INT (ENTRY ( 1 , LC_DATe)) 
                            OR YEAR (SUBFYL.Issued)  <> INT (ENTRY ( 2 , LC_DATe))) THEN NEXT.
           
            
                        

       IF CAN-FIND(T-DOCPRINT WHERE T-DOCPRINT.DocType   = DOCPRINT.DocType
                                AND T-DOCPRINT.Pol_SerNo = DOCPRINT.Pol_SerNo
                                AND T-DOCPRINT.Sub_SerNo = DOCPRINT.Sub_SerNo NO-LOCK)
          THEN NEXT.
       RUN GetReportName (DOCPRINT.DocType, DOCPRINT.WordDoc, DOCPRINT.Product, DOCPRINT.DocLang,
                          OUTPUT LC_ReportName).
       IF LC_QueueString <> "" AND 
          LC_ReportName <> LC_QueueString THEN DO:
          LI_Work = LI_Work + 1.
          NEXT.
       END.
       CREATE T-DOCPRINT.
       BUFFER-COPY DOCPRINT
                TO T-DOCPRINT.
       IF LC_QueueString  = "" THEN LC_QueueString = LC_ReportName.
       ASSIGN LI_Added = LI_Added + 1
              LC_Msg = (IF LENGTH(LC_Msg) >= 45 THEN ">" ELSE LC_Msg + ">").
       DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   END.
   ASSIGN LC_Msg = TRIM(STRING(LI_Added)) + " Added Record(s) - " +
                   TRIM(STRING(LI_Work))  + " Record(s) Excluded.".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   IF LI_Work > 0 THEN DO:
      MESSAGE TRIM(STRING(LI_Work)) "Documents Not Added to the Queue," SKIP(1)
              "because of Discrepancy with Queue's Previous Contents!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   RUN OpenPrintQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddProductDocuments MAIN-FRAME 
PROCEDURE AddProductDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no.
   MESSAGE "Sure you want ALL" CB_DocType:SCREEN-VALUE SKIP
           LC_ChoiceDesc "Documents of:" PRODUCT.Prod_Desc SKIP
           "Sent to the Print Queue?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   ASSIGN LI_Work  = 0
          LI_Added = 0.
          LC_Msg   = "Adding Product's Documents, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   LC_Msg = "".
   FOR EACH T-WORDDOC WHERE T-WORDDOC.Product  = LC_Product NO-LOCK,
       EACH DOCPRINT  WHERE DOCPRINT.DocType   = LC_DocType
                        AND DOCPRINT.WordDoc   = LC_WordDoc
                        AND DOCPRINT.IsPrinted = LL_PrintStatus 
                        AND DOCPRINT.Product   = LC_Product NO-LOCK,
              EACH POLCOM    WHERE POLCOM.pol_Serno  = DOCPRINT.Pol_Serno
                        AND IF LC_DocType = "03" THEN(IF LOOKUP(POLCOM.Col_Code, {&EXCLUDED-COLLECTORS}) = 0 THEN TRUE ELSE FALSE) ELSE TRUE
                        NO-LOCK :
            IF DOCPRINT.Sub_SerNo = 0 AND (MONTH(polcom.issued) <> INT (ENTRY ( 1 , LC_DATe)) 
                                           OR YEAR(polcom.issued) <> INT (ENTRY ( 2 , LC_DATe))) THEN NEXT.
            IF  LI_User <> 0 AND POLCOM.USER_No <> li_user  THEN NEXT.
               FIND Subfyl WHERE SUBFYL.Sub_Serno   = DOCPRINT.Sub_SerNo  NO-LOCK NO-ERROR.
                        IF DOCPRINT.Sub_SerNo > 0  AND AVAILABLE subfyl 
                            AND (MONTH (SUBFYL.Issued) <> INT (ENTRY ( 1 , LC_DATe)) 
                            OR YEAR (SUBFYL.Issued)  <> INT (ENTRY ( 2 , LC_DATe))) THEN NEXT.
            
       IF CAN-FIND(T-DOCPRINT WHERE T-DOCPRINT.DocType   = DOCPRINT.DocType
                                AND T-DOCPRINT.Pol_SerNo = DOCPRINT.Pol_SerNo
                                AND T-DOCPRINT.Sub_SerNo = DOCPRINT.Sub_SerNo NO-LOCK)
          THEN NEXT.
       
       RUN GetReportName (DOCPRINT.DocType, DOCPRINT.WordDoc, DOCPRINT.Product, DOCPRINT.DocLang,
                          OUTPUT LC_ReportName).
       IF LC_QueueString <> "" AND 
          LC_ReportName <> LC_QueueString THEN DO:
          LI_Work = LI_Work + 1.
          NEXT.
       END.
       CREATE T-DOCPRINT.
       BUFFER-COPY DOCPRINT
                TO T-DOCPRINT.
       IF LC_QueueString  = "" THEN LC_QueueString = LC_ReportName.
       ASSIGN LI_Added = LI_Added + 1
              LC_Msg = (IF LENGTH(LC_Msg) >= 45 THEN ">" ELSE LC_Msg + ">").
       DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   END.
   ASSIGN LC_Msg = TRIM(STRING(LI_Added)) + " Added Record(s) - " +
                   TRIM(STRING(LI_Work))  + " Record(s) Excluded.".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   IF LI_Work > 0 THEN DO:
      MESSAGE TRIM(STRING(LI_Work)) "Documents Not Added to the Queue," SKIP(1)
              "because of Discrepancy with Queue's Previous Contents!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   RUN OpenPrintQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddSelectedRecord MAIN-FRAME 
PROCEDURE AddSelectedRecord :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LC_UserNo         AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND DOCPRINT WHERE RECID(DOCPRINT) = DOC-REC NO-LOCK NO-ERROR.
   IF NOT AVAILABLE DOCPRINT THEN RETURN "ERROR".
   ASSIGN LC_UserNo = POLCOM.USER_no.
   RUN GetReportName (DOCPRINT.DocType, DOCPRINT.WordDoc, DOCPRINT.Product, DOCPRINT.DocLang,
                      OUTPUT LC_ReportName).
  IF LC_QueueString <> "" AND 
      LC_ReportName <> LC_QueueString THEN DO:
      MESSAGE "The Queue must Contain Homogeneous Documents." SKIP(1)
              "    Selected Document Cannot be included!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.     
    IF LL_UwPolicies THEN DO:
       FOR EACH T-DOCPRINT:
           DELETE T-DOCPRINT.
       END.
       FOR EACH DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                           AND DOCPRINT.WordDoc   = LC_WordDoc
                           AND DOCPRINT.IsPrinted = LL_PrintStatus
                           AND DOCPRINT.Product   = LC_Product NO-LOCK,
           EACH POLCOM WHERE POLCOM.pol_Serno  = DOCPRINT.Pol_Serno
                            AND IF LC_DocType = "03" THEN(IF LOOKUP(POLCOM.Col_Code, {&EXCLUDED-COLLECTORS}) = 0 THEN TRUE ELSE FALSE) ELSE TRUE
                        NO-LOCK :
            IF DOCPRINT.Sub_SerNo = 0 AND (MONTH(polcom.issued) <> INT (ENTRY ( 1 , LC_DATe)) 
                                           OR YEAR(polcom.issued) <> INT (ENTRY ( 2 , LC_DATe))) THEN NEXT.
            IF  LI_User <> 0 AND POLCOM.USER_No <> li_user  THEN NEXT.
                FIND Subfyl WHERE SUBFYL.Sub_Serno   = DOCPRINT.Sub_SerNo  NO-LOCK NO-ERROR.
                        IF DOCPRINT.Sub_SerNo > 0  AND AVAILABLE subfyl 
                            AND (MONTH (SUBFYL.Issued) <> INT (ENTRY ( 1 , LC_DATe)) 
                            OR YEAR (SUBFYL.Issued)  <> INT (ENTRY ( 2 , LC_DATe))) THEN NEXT.
            
           CREATE T-DOCPRINT.
           BUFFER-COPY DOCPRINT TO T-DOCPRINT.
       END.
   END.
   ELSE DO:
   IF CAN-FIND(T-DOCPRINT WHERE T-DOCPRINT.DocType   = DOCPRINT.DocType
                            AND T-DOCPRINT.Pol_SerNo = DOCPRINT.Pol_SerNo
                            AND T-DOCPRINT.Sub_SerNo = DOCPRINT.Sub_SerNo NO-LOCK)
      THEN RETURN "ERROR".
   CREATE T-DOCPRINT.
   BUFFER-COPY DOCPRINT
            TO T-DOCPRINT.
   END.

   IF LC_QueueString  = "" THEN LC_QueueString = LC_ReportName.
   ASSIGN LC_Msg        = "Selected Record Added to Queue."
          LL_UwPolicies = FALSE.
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   RUN OpenPrintQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddToQueue MAIN-FRAME 
PROCEDURE AddToQueue :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    CASE LC_Focus:
        WHEN "DOC"  THEN RUN AddSelectedRecord.
        WHEN "WORD" THEN RUN AddWordDocuments.
        WHEN "PROD" THEN RUN AddProductDocuments.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddWordDocuments MAIN-FRAME 
PROCEDURE AddWordDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no.
   MESSAGE "Sure you want ALL" CB_DocType:SCREEN-VALUE SKIP
           LC_ChoiceDesc "Documents Sent to the Print Queue?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   ASSIGN LI_Work  = 0
          LI_Added = 0.
          LC_Msg   = "Adding Section's Documents, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   LC_Msg = "".
   FOR EACH DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                       AND DOCPRINT.WordDoc   = LC_WordDoc
                       AND DOCPRINT.IsPrinted = LL_PrintStatus 
                       AND DOCPRINT.Product   = LC_Product NO-LOCK, 
       /*EACH POLCOM    WHERE POLCOM.Pol_Serno   = DOCPRINT.Pol_SerNo
                        AND IF LC_DocType = "03" THEN(IF LOOKUP(POLCOM.Col_Code, {&EXCLUDED-COLLECTORS}) = 0 THEN TRUE ELSE FALSE) ELSE TRUE
       NO-LOCK:*/                                                                                                                
       EACH POLCOM    WHERE POLCOM.pol_Serno  = DOCPRINT.Pol_Serno
                       AND IF LC_DocType = "03" THEN(IF LOOKUP(POLCOM.Col_Code, {&EXCLUDED-COLLECTORS}) = 0 THEN TRUE ELSE FALSE) ELSE TRUE
                       NO-LOCK :
             IF DOCPRINT.Sub_SerNo = 0 AND (MONTH(polcom.issued) <> INT (ENTRY ( 1 , LC_DATe)) 
                                           OR YEAR(polcom.issued) <> INT (ENTRY ( 2 , LC_DATe))) THEN NEXT.
            IF  LI_User <> 0 AND POLCOM.USER_No <> li_user  THEN NEXT.          
                FIND Subfyl WHERE SUBFYL.Sub_Serno   = DOCPRINT.Sub_SerNo  NO-LOCK NO-ERROR.
                        IF  DOCPRINT.Sub_SerNo > 0 AND AVAILABLE SUBFYL  
                            AND (MONTH (SUBFYL.Issued) <> INT (ENTRY ( 1 , LC_DATe)) 
                            OR YEAR (SUBFYL.Issued)  <> INT (ENTRY ( 2 , LC_DATe))) THEN NEXT.
            
                
           IF CAN-FIND(T-DOCPRINT WHERE T-DOCPRINT.DocType   = DOCPRINT.DocType
                                AND T-DOCPRINT.Pol_SerNo = DOCPRINT.Pol_SerNo
                                AND T-DOCPRINT.Sub_SerNo = DOCPRINT.Sub_SerNo NO-LOCK)
          THEN NEXT.
            
       RUN GetReportName (DOCPRINT.DocType, DOCPRINT.WordDoc, DOCPRINT.Product, DOCPRINT.DocLang,
                          OUTPUT LC_ReportName).
       IF LC_QueueString <> "" AND 
          LC_ReportName <> LC_QueueString THEN DO:
          LI_Work = LI_Work + 1.
          NEXT.
       END.
       CREATE T-DOCPRINT.
       BUFFER-COPY DOCPRINT
                TO T-DOCPRINT.
       IF LC_QueueString  = "" THEN LC_QueueString = LC_ReportName.
       ASSIGN LI_Added = LI_Added + 1
              LC_Msg = (IF LENGTH(LC_Msg) >= 45 THEN ">" ELSE LC_Msg + ">").
       DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   END.
   ASSIGN LC_Msg = TRIM(STRING(LI_Added)) + " Added Record(s) - " +
                   TRIM(STRING(LI_Work))  + " Record(s) Excluded.".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   IF LI_Work > 0 THEN DO:
      MESSAGE TRIM(STRING(LI_Work)) "Documents Not Added to the Queue," SKIP(1)
              "because of Discrepancy with Queue's Previous Contents!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   RUN OpenPrintQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDocDet MAIN-FRAME 
PROCEDURE CleanDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_Work    = LC_Prefix + LC_OrdString.
   FOR EACH DOCDET WHERE DOCDET.DocType = LC_Work:
       DELETE DOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanRemoved MAIN-FRAME 
PROCEDURE CleanRemoved :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FOR EACH T-REMOVED:
    DELETE T-REMOVED.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTechSheets MAIN-FRAME 
PROCEDURE CleanTechSheets :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FOR EACH T-POLSERNO:
    DELETE T-POLSERNO.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmStop MAIN-FRAME 
PROCEDURE ConfirmStop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Halted = no.
   MESSAGE "Printing Process was Halted!"  SKIP(1)
           "Sure you wish to STOP Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Halted.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CountQueue MAIN-FRAME 
PROCEDURE CountQueue :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

   ASSIGN LC_Msg = "Counting Documents in Print Queue, Please Wait"
          LI_QueueNbr = 0.
   DISPLAY LC_Msg.
    output to VALUE(GC_Dir + "count.txt").
   FOR EACH T-DOCPRINT NO-LOCK:
    LI_QueueNbr = LI_QueueNbr + 1.
    message pol_serno sub_serno.
   END.
   OUTPUT CLOSE.
   ASSIGN LC_Msg = "Queue Contains " + TRIM(STRING(LI_QueueNbr)) + " Documents.".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDet MAIN-FRAME 
PROCEDURE CreateDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Program = GetProgram("insur\SMAPrint.p", GL_Develop)
          LC_Work    = LC_Prefix + LC_OrdString.
   RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER PRODUCT, LC_GCondRef,
                          LC_Work, DOCPRINT.Sub_SerNo, 85).
   IF RETURN-VALUE = "" THEN DO:
      FOR EACH T-DOCDET NO-LOCK:
          CREATE DOCDET.
          BUFFER-COPY T-DOCDET
                   TO   DOCDET.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePrvSession MAIN-FRAME 
PROCEDURE CreatePrvSession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work = 0
          LC_Prefix = "S" + GC_Station + LC_DocType.
   CLOSE QUERY PRINT-BRW.
   FOR EACH T-DOCPRINT:
       DELETE T-DOCPRINT.
   END.
   FOR EACH DOCPRINT WHERE DOCPRINT.DocType BEGINS LC_Prefix NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1.
       CREATE T-DOCPRINT.
       BUFFER-COPY   DOCPRINT
                TO T-DOCPRINT.
   END.
   RUN insur\reports\ConfPrn.w (LC_DocumentName).
   FOR EACH T-DOCPRINT:
       DELETE T-DOCPRINT.
   END.
   OPEN QUERY PRINT-BRW 
          FOR EACH T-DOCPRINT NO-LOCK,
              EACH C-POLCOM OF T-DOCPRINT NO-LOCK,
              EACH SUBFYL OF T-DOCPRINT NO-LOCK,
              EACH CURRENCY OF C-POLCOM NO-LOCK
                BY T-DOCPRINT.DocType
                BY T-DOCPRINT.WordDoc.
   DISPLAY PRINT-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteOneDocPrint MAIN-FRAME 
PROCEDURE DeleteOneDocPrint :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PR_RecID   AS RECID NO-UNDO.
DELETE-ONE:
DO TRANSACTION
   ON ERROR  UNDO DELETE-ONE, RETURN "ERROR"
   ON ENDKEY UNDO DELETE-ONE, RETURN "ERROR"
   ON STOP   UNDO DELETE-ONE, RETURN "ERROR"
   ON QUIT   UNDO DELETE-ONE, RETURN "ERROR":
   FIND B-DOCPRINT WHERE RECID(B-DOCPRINT) = PR_RecID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-DOCPRINT THEN UNDO DELETE-ONE, RETURN "ERROR".
   FOR EACH DOCDET WHERE DOCDET.DocType   = B-DOCPRINT.DocType
                     AND DOCDET.Pol_SerNo = B-DOCPRINT.Pol_SerNo
                     AND DOCDET.Sub_SerNo = B-DOCPRINT.Sub_SerNo
       ON ERROR  UNDO DELETE-ONE, RETURN "ERROR"
       ON ENDKEY UNDO DELETE-ONE, RETURN "ERROR"
       ON STOP   UNDO DELETE-ONE, RETURN "ERROR"
       ON QUIT   UNDO DELETE-ONE, RETURN "ERROR":
       DELETE DOCDET.
   END.
   CREATE T-REMOVED.
   BUFFER-COPY B-DOCPRINT
            TO T-REMOVED.
   DELETE B-DOCPRINT.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LC_User LC_Choice LC_DocLang CB_DocType CB_Units LC_Hdr-3 LC_Show 
          LC_Hdr1 LC_Msg LL_PendingSessions 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Print LC_Choice LC_DocLang CB_DocType CB_Units PROD-BRW LC_Show 
         DOC-BRW WORD-BRW B_Help PRINT-BRW Btn_Close LL_PendingSessions 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetColString MAIN-FRAME 
PROCEDURE GetColString :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                   AND B-POLCOM.Product   = POLCOM.Product
                   AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      LC_OrdString = "*ERR*".
      RETURN "".
   END.
   IF B-POLCOM.Col_Code = "" THEN
      ASSIGN LC_OrdString = "%" + STRING(B-POLCOM.Agt_Code,"XXXX") + STRING(B-POLCOM.ACC_PIN,"99999999").
   ELSE
      ASSIGN LC_OrdString = STRING(B-POLCOM.Col_Code,"XXXXX") + STRING(B-POLCOM.ACC_PIN,"99999999").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetRecData MAIN-FRAME 
PROCEDURE GetRecData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF SUBFYL.Sub_SerNo = 0 THEN DO:
      ASSIGN LD_Issued   = POLCOM.Issued
             LD_FC_Total = 0
             LC_Agt_Code = POLCOM.Agt_Code.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "P"
                     AND POLSPCL.RecNo     = 1
                     AND POLSPCL.UserDefined = yes NO-LOCK NO-ERROR.
      IF AVAILABLE POLSPCL THEN DO:
         ASSIGN LD_FC_Total = DECIMAL(ENTRY(9,POLSPCL.Details,"|")).
      END.
   END.
   ELSE DO:
      ASSIGN LD_Issued   = SUBFYL.Issued
             LD_FC_Total = SUBFYL.FC_Total
             LC_Agt_Code = SUBFYL.Agt_Code.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetReportName MAIN-FRAME 
PROCEDURE GetReportName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{insur\reports\GRepName.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenDocQuery MAIN-FRAME 
PROCEDURE OpenDocQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Choice <> "0" THEN DO:
      IF LOOKUP(GC_CoDir, "SNA,ADIR") > 0 THEN DO:
         OPEN QUERY DOC-BRW 
              FOR EACH DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                                  AND DOCPRINT.WordDoc   = LC_WordDoc
                                  AND DOCPRINT.IsPrinted = LL_PrintStatus
                                  AND DOCPRINT.Product   = LC_Product 
                                  NO-LOCK,
                        EACH SUBFYL     WHERE SUBFYL.sub_Serno   = DOCPRINT.sub_SerNo
                                  AND MONTH (SUBFYL.Issued) = INT (ENTRY ( 1 , LC_DATe))
                                  AND YEAR (SUBFYL.Issued)  = INT (ENTRY ( 2 , LC_DATe)) NO-LOCK,
                        EACH POLCOM  WHERE POLCOM.pol_Serno  = DOCPRINT.Pol_Serno
                                  AND IF  LI_User <> 0 THEN POLCOM.USER_No = li_user  ELSE TRUE  
                                  AND IF LC_DocType = "03" THEN(IF LOOKUP(POLCOM.Col_Code, {&EXCLUDED-COLLECTORS}) = 0 THEN TRUE ELSE FALSE) ELSE TRUE 
                                    NO-LOCK. 
                  
              END.
      ELSE DO:
         OPEN QUERY DOC-BRW 
              FOR EACH DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                                  AND DOCPRINT.WordDoc   = LC_WordDoc
                                  AND DOCPRINT.IsPrinted = LL_PrintStatus
                                  AND DOCPRINT.Product   = LC_Product NO-LOCK,
                  EACH SUBFYL OF DOCPRINT NO-LOCK,
                  EACH POLCOM OF DOCPRINT NO-LOCK.
      END.
   END.
   ELSE DO:
      IF LOOKUP(GC_CoDir, "SNA,ADIR") > 0 THEN DO:
         OPEN QUERY DOC-BRW 
              FOR EACH DOCPRINT WHERE DOCPRINT.DocType = LC_DocType
                                  AND DOCPRINT.WordDoc = LC_WordDoc
                                  AND DOCPRINT.Product   = LC_Product 
                                  NO-LOCK,
                  EACH SUBFYL WHERE SUBFYL.sub_Serno   = DOCPRINT.sub_SerNo
                                  AND MONTH (SUBFYL.Issued) = INT (ENTRY ( 1 , LC_DATe))
                                  AND YEAR (SUBFYL.Issued)  = INT (ENTRY ( 2 , LC_DATe)) NO-LOCK,
                  EACH POLCOM    WHERE POLCOM.pol_Serno  = DOCPRINT.Pol_Serno
                                  AND IF  LI_User <> 0 THEN POLCOM.USER_No = li_user  ELSE TRUE   
                                  AND IF LC_DocType = "03" THEN(IF LOOKUP(POLCOM.Col_Code, {&EXCLUDED-COLLECTORS}) = 0 THEN TRUE ELSE FALSE) ELSE TRUE  
                                      NO-LOCK.
                            
      END.
      ELSE DO:
         OPEN QUERY DOC-BRW 
              FOR EACH DOCPRINT WHERE DOCPRINT.DocType = LC_DocType
                                  AND DOCPRINT.WordDoc = LC_WordDoc
                                  AND DOCPRINT.Product = LC_Product NO-LOCK,
                  EACH SUBFYL OF DOCPRINT NO-LOCK,
                  EACH POLCOM OF DOCPRINT NO-LOCK.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenPrintQuery MAIN-FRAME 
PROCEDURE OpenPrintQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY PRINT-BRW 
          FOR EACH T-DOCPRINT NO-LOCK,
              EACH C-POLCOM OF T-DOCPRINT NO-LOCK,
              EACH SUBFYL OF T-DOCPRINT NO-LOCK,
              EACH CURRENCY OF C-POLCOM NO-LOCK
                BY T-DOCPRINT.WordDoc
                BY T-DOCPRINT.Product
                BY C-POLCOM.Policy_No.
   IF LC_QueueString = "" THEN DO:
      ENABLE  CB_DocType    WITH FRAME MAIN-FRAME.
      DISABLE Btn_TechSheet Btn_Count Bn_ListQueue WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE CB_DocType WITH FRAME MAIN-FRAME. 
      ENABLE  Btn_Count Bn_ListQueue WITH FRAME MAIN-FRAME.
      IF LC_DocType = "01" THEN 
         ENABLE  Btn_TechSheet WITH FRAME MAIN-FRAME.
      ELSE
         DISABLE Btn_TechSheet WITH FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenProdQuery MAIN-FRAME 
PROCEDURE OpenProdQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY PROD-BRW
          FOR EACH PRODUCT WHERE CAN-DO(LC_Units,PRODUCT.Issue_Unit) 
                             /* AND PRODUCT.Group_Pol = FALSE
                             AND PRODUCT.Prod_Scod <> "X" */
                              NO-LOCK.
   GET FIRST PROD-BRW NO-LOCK.
   IF AVAILABLE PRODUCT THEN 
      REPOSITION PROD-BRW TO RECID RECID(PRODUCT) NO-ERROR.
   APPLY "ENTRY" TO PROD-BRW.
   APPLY "VALUE-CHANGED" TO PROD-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenWordQuery MAIN-FRAME 
PROCEDURE OpenWordQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Show = "1" THEN DO:
      IF LC_DocLang = "A" THEN 
         OPEN QUERY WORD-BRW 
             FOR EACH T-WORDDOC WHERE T-WORDDOC.DocType = LC_DocType
                                  AND T-WORDDOC.Product = LC_Product
                                  AND INDEX(LC_Languages,T-WORDDOC.DocLang) > 0 NO-LOCK.
      ELSE
         OPEN QUERY WORD-BRW 
             FOR EACH T-WORDDOC WHERE T-WORDDOC.DocType = LC_DocType
                                  AND T-WORDDOC.Product = LC_Product
                                  AND T-WORDDOC.DocLang = LC_DocLang NO-LOCK.

   END.
   ELSE DO:
      IF LC_DocLang = "A" THEN 
         OPEN QUERY WORD-BRW 
             FOR EACH T-WORDDOC WHERE T-WORDDOC.DocType = LC_DocType
                                  AND T-WORDDOC.Product = LC_Product
                                  AND INDEX(LC_Languages,T-WORDDOC.DocLang) > 0 
                                  AND T-WORDDOC.HasDoc = yes NO-LOCK.
      ELSE
         OPEN QUERY WORD-BRW 
             FOR EACH T-WORDDOC WHERE T-WORDDOC.DocType = LC_DocType
                                  AND T-WORDDOC.Product = LC_Product
                                  AND T-WORDDOC.DocLang = LC_DocLang
                                  AND T-WORDDOC.HasDoc = yes NO-LOCK.

   END.
   GET FIRST WORD-BRW NO-LOCK.
   IF AVAILABLE T-WORDDOC THEN 
      REPOSITION WORD-BRW TO RECID RECID(T-WORDDOC) NO-ERROR.
   APPLY "VALUE-CHANGED" TO WORD-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Print4GLDueFrom MAIN-FRAME 
PROCEDURE Print4GLDueFrom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-SUBFYL:
       DELETE T-SUBFYL.
   END.
   FOR EACH T-DOCPRINT NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-DOCPRINT.Pol_SerNo NO-LOCK,
       EACH SUBFYL WHERE SUBFYL.Sub_SerNo = T-DOCPRINT.Sub_SerNo 
                     AND SUBFYL.FC_Total  > 0 NO-LOCK:
       CASE LC_Order:
            WHEN "1" THEN LC_OrdString = STRING(SUBFYL.Product,"XXX") + STRING(SUBFYL.Policy_No,"99999999").
            WHEN "2" THEN LC_OrdString = STRING(SUBFYL.PIN,"99999999").
            WHEN "3" THEN LC_OrdString = STRING(SUBFYL.Agt_Code,"XXXX") + STRING(SUBFYL.PIN,"99999999").
            WHEN "4" THEN RUN GetColString.
       END CASE.

       CREATE T-SUBFYL.
       BUFFER-COPY   SUBFYL
                TO T-SUBFYL
            ASSIGN T-SUBFYL.Acc_Dest = LC_OrdString.
       ASSIGN LC_Program  = GetProgram("insur\reports\D-DueFrm.w", GL_Develop)
              LC_FileName = GC_Dir + "DueFrom.Prn".
   END.
   RUN VALUE(LC_Program) (LC_FileName, ?).
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintQueueList MAIN-FRAME 
PROCEDURE PrintQueueList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_NewPage    AS LOG    NO-UNDO.
DEF VAR LC_OrdHdr     AS CHAR   NO-UNDO.
DEF VAR LI_Payer      AS INT    NO-UNDO.
DEF VAR LC_Collector  AS CHAR   NO-UNDO.
DEF VAR LC_PayerName  AS CHAR   NO-UNDO.
DEF VAR LC_Printing   AS CHAR   NO-UNDO.
DEF VAR LC_END        AS CHAR   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   CLOSE QUERY PRINT-BRW.
   ASSIGN LC_Msg  = "Printing List of Queue Contents, Please Wait"
          LC_Work = "TYPE: " + CAPS(CB_DocType:SCREEN-VALUE)
          LI_Work = 0
          LC_FileName = GC_Dir + "QueueLst.prn"
          LC_OrdHdr = "ORDER: " + ENTRY(INTEGER(LC_Order), "BY POLICY NO.,BY POLICYHOLDER,BY AGENT/POLICYHOLDER,BY COLLECTOR/PAYER PIN").
   DISPLAY LC_Msg.
   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE 80.
   FORM HEADER
        CAPS(GC_CoName)           AT 1    FORMAT "X(40)"
          "Date:"                 AT 130
          TODAY                   TO 145     FORMAT "99/99/9999" SKIP(1)
        "INSURANCE DOCUMENTS PRINTING QUEUE LIST"    AT 62
          "User:"                 AT 130
          TRIM(STRING(GI_UserNo)) FORMAT "X(6)"
        LC_OrdHdr    AT 1  FORMAT "X(30)"
        LC_Work      AT 62 FORMAT "X(40)"
          "Page:"                 AT 130
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 11 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.
   FORM
        "[ ]"                AT 11
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        Lc_end               COLUMN-LABEL "ENDORS #" FORMAT "x(8)"
        LD_Issued            COLUMN-LABEL "ISSUED ON" FORMAT "99/99/9999"
        LD_FC_Total          COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>>,>>9.99<" 
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        LC_Agt_Code          COLUMN-LABEL "Agnt"       FORMAT "XXXX"
        POLCOM.Col_Code      COLUMN-LABEL "Colct"      FORMAT "XXXXX"
        LC_Printing          COLUMN-LABEL "Printed"    FORMAT "X(22)"
        POLCOM.PIN           COLUMN-LABEL "P/Holder"   FORMAT ">>>>>>>9"
        POLCOM.PolicyName    COLUMN-LABEL "POLICY HOLDER" FORMAT "X(40)"
   WITH FRAME REP-PolicyNo  DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   FORM
        POLCOM.PIN     AT 11 COLUMN-LABEL "P/Holder" FORMAT ">>>>>>>9"
        "[ ]"
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        Lc_end               COLUMN-LABEL "ENDORS #" FORMAT "x(8)"
        LD_Issued            COLUMN-LABEL "ISSUED ON" FORMAT "99/99/9999"
        LD_FC_Total          COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>>,>>9.99<" 
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        LC_Agt_Code          COLUMN-LABEL "AGNT"       FORMAT "XXXX"
        POLCOM.Col_Code      COLUMN-LABEL "COLCT"      FORMAT "XXXXX"
        LC_Printing          COLUMN-LABEL "PRINTED"    FORMAT "X(22)"
        POLCOM.PolicyName    COLUMN-LABEL "POLICY HOLDER" FORMAT "X(40)"
   WITH FRAME REP-PHolder  DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   FORM
        POLCOM.Agt_Code AT 11 COLUMN-LABEL "AGNT"     FORMAT "X(4)"
        POLCOM.PIN           COLUMN-LABEL "P/HOLDER"  FORMAT ">>>>>>>9"
        "[ ]"
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        Lc_End               COLUMN-LABEL "ENDORS #" FORMAT "X(8)"
        LD_Issued            COLUMN-LABEL "ISSUED ON" FORMAT "99/99/9999"
        LD_FC_Total          COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>>,>>9.99<" 
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        POLCOM.Col_Code      COLUMN-LABEL "COLCT"      FORMAT "XXXXX"
        LC_Printing          COLUMN-LABEL "PRINTED"    FORMAT "X(22)"
        POLCOM.PolicyName    COLUMN-LABEL "POLICY HOLDER" FORMAT "X(40)"
   WITH FRAME REP-Agent  DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_Collector   AT 11 COLUMN-LABEL "COLCT"      FORMAT "XXXXX"
        LI_Payer             COLUMN-LABEL "PAYER"      FORMAT ">>>>>>>9"
        "[ ]"
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        lc_End               COLUMN-LABEL "ENDORS #" FORMAT "x(8)"
        LD_Issued        COLUMN-LABEL "ISSUED ON" FORMAT "99/99/9999"
        LD_FC_Total      COLUMN-LABEL "TOTAL PREMIUM" FORMAT "->>>,>>>,>>>,>>9.99<" 
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        POLCOM.Agt_Code      COLUMN-LABEL "AGNT"       FORMAT "X(4)"
        LC_Printing          COLUMN-LABEL "PRINTED"    FORMAT "X(22)"
        LC_PayerName         COLUMN-LABEL "PAYER NAME" FORMAT "X(40)"
   WITH FRAME REP-Collector  DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.

   CASE LC_Order:
        WHEN "1" THEN DO:    /* by Policy No */
           FOR EACH T-DOCPRINT NO-LOCK,
               EACH POLCOM OF T-DOCPRINT NO-LOCK,
               EACH SUBFYL OF T-DOCPRINT NO-LOCK,
               EACH CURRENCY OF POLCOM NO-LOCK
               BREAK BY T-DOCPRINT.Product
                     BY POLCOM.Policy_No:
               IF FIRST-OF(T-DOCPRINT.Product) THEN DO:
                  DOWN STREAM R-STREAM  1 WITH FRAME REP-PolicyNo.
               END.
               LI_Work = LI_Work + 1.
               IF LINE-COUNTER(R-STREAM) >= 72 THEN DO:
                  PAGE STREAM R-STREAM.
                  VIEW STREAM R-STREAM FRAME REP-Header.
                  LL_NewPage = yes.
               END.
               RUN GetRecData.
               LC_Printing = (IF T-DOCPRINT.PrintedOn = ? 
                                 THEN "" 
                                 ELSE (IF T-DOCPRINT.ReprintOn = ? 
                                          THEN ("U" + TRIM(STRING(T-DOCPRINT.PrintedBy)) + ":" +
                                                STRING(T-DOCPRINT.PrintedOn,"99/99/9999"))
                                          ELSE (TRIM(STRING(T-DOCPRINT.RePrints)) + "x" +
                                                " U" + TRIM(STRING(T-DOCPRINT.RePrintBy)) + ":" +
                                                STRING(T-DOCPRINT.RePrintOn,"99/99/9999")))).
               IF SUBFYL.SUB_SERNO = 0 THEN LC_END = STRING(POLCOM.PROPOSAL,">>>>>>>>").
               ELSE LC_END = STRING(SUBFYL.ENDORS_NO,">>>>>>>>").

               DISPLAY STREAM R-STREAM
                       POLCOM.Product   WHEN FIRST-OF(T-DOCPRINT.Product) OR LL_NewPage
                       POLCOM.Policy_No
                       Lc_End
                       LD_Issued
                       LD_FC_Total
                       CURRENCY.Cur_Short
                       LC_Agt_Code
                       POLCOM.Col_Code
                       LC_Printing
                       LC_Printing
                       POLCOM.PIN
                       POLCOM.PolicyName
                  WITH FRAME REP-PolicyNo.
               DOWN STREAM R-STREAM  WITH FRAME REP-PolicyNo.
               LL_NewPage = no.
           END.
        END.
        WHEN "2" THEN DO:    /* by P/Holder */
           FOR EACH T-DOCPRINT NO-LOCK,
               EACH POLCOM OF T-DOCPRINT NO-LOCK,
               EACH SUBFYL OF T-DOCPRINT NO-LOCK,
               EACH CURRENCY OF POLCOM NO-LOCK
               BREAK BY POLCOM.PIN:
               IF FIRST-OF(POLCOM.PIN) THEN DO:
                  DOWN STREAM R-STREAM  1 WITH FRAME REP-PHolder.
               END.
               LI_Work = LI_Work + 1.
               IF LINE-COUNTER(R-STREAM) >= 72 THEN DO:
                  PAGE STREAM R-STREAM.
                  VIEW STREAM R-STREAM FRAME REP-Header.
                  LL_NewPage = yes.
               END.
               RUN GetRecData.
               LC_Printing = (IF T-DOCPRINT.PrintedOn = ? 
                                 THEN "" 
                                 ELSE (IF T-DOCPRINT.ReprintOn = ? 
                                          THEN ("U" + TRIM(STRING(T-DOCPRINT.PrintedBy)) + ":" +
                                                STRING(T-DOCPRINT.PrintedOn,"99/99/9999"))
                                          ELSE (TRIM(STRING(T-DOCPRINT.RePrints)) + "x" +
                                                " U" + TRIM(STRING(T-DOCPRINT.RePrintBy)) + ":" +
                                                STRING(T-DOCPRINT.RePrintOn,"99/99/9999")))).

               IF SUBFYL.SUB_SERNO = 0 THEN LC_END = STRING(POLCOM.PROPOSAL,">>>>>>>>").
               ELSE LC_END = STRING(SUBFYL.ENDORS_NO,">>>>>>>>").

               DISPLAY STREAM R-STREAM
                       POLCOM.PIN       WHEN FIRST-OF(POLCOM.PIN) OR LL_NewPage
                       POLCOM.Product   
                       POLCOM.Policy_No
                       Lc_End
                       LD_Issued
                       LD_FC_Total
                       CURRENCY.Cur_Short
                       LC_Agt_Code
                       POLCOM.Col_Code
                       LC_Printing
                       POLCOM.PolicyName WHEN FIRST-OF(POLCOM.PIN) OR LL_NewPage
                  WITH FRAME REP-PHolder.
               DOWN STREAM R-STREAM  WITH FRAME REP-PHolder.
               LL_NewPage = no.
           END.
        END.

        WHEN "3" THEN DO:    /* by Agent / P/Holder */
           FOR EACH T-DOCPRINT NO-LOCK,
               EACH POLCOM OF T-DOCPRINT NO-LOCK,
               EACH SUBFYL OF T-DOCPRINT NO-LOCK,
               EACH CURRENCY OF POLCOM NO-LOCK
               BREAK BY POLCOM.Agt_Code
                     BY POLCOM.PIN:
               IF FIRST-OF(POLCOM.PIN) THEN DO:
                  DOWN STREAM R-STREAM  1 WITH FRAME REP-Agent.
               END.
               LI_Work = LI_Work + 1.
               IF LINE-COUNTER(R-STREAM) >= 72 THEN DO:
                  PAGE STREAM R-STREAM.
                  VIEW STREAM R-STREAM FRAME REP-Header.
                  LL_NewPage = yes.
               END.
               RUN GetRecData.
               LC_Printing = (IF T-DOCPRINT.PrintedOn = ? 
                                 THEN "" 
                                 ELSE (IF T-DOCPRINT.ReprintOn = ? 
                                          THEN ("U" + TRIM(STRING(T-DOCPRINT.PrintedBy)) + ":" +
                                                STRING(T-DOCPRINT.PrintedOn,"99/99/9999"))
                                          ELSE (TRIM(STRING(T-DOCPRINT.RePrints)) + "x" +
                                                " U" + TRIM(STRING(T-DOCPRINT.RePrintBy)) + ":" +
                                                STRING(T-DOCPRINT.RePrintOn,"99/99/9999")))).
              
               IF SUBFYL.SUB_SERNO = 0 THEN LC_END = STRING(POLCOM.PROPOSAL,">>>>>>>>").
               ELSE LC_END = STRING(SUBFYL.ENDORS_NO,">>>>>>>>").
              
               DISPLAY STREAM R-STREAM
                       POLCOM.Agt_Code WHEN FIRST-OF(POLCOM.Agt_Code) OR LL_NewPage
                       POLCOM.PIN      WHEN FIRST-OF(POLCOM.PIN) OR LL_NewPage
                       POLCOM.Product   
                       Lc_End
                       POLCOM.PolicyName
                       LD_Issued
                       LD_FC_Total
                       CURRENCY.Cur_Short
                       POLCOM.Col_Code
                       LC_Printing
                       POLCOM.Policy_No WHEN FIRST-OF(POLCOM.PIN) OR LL_NewPage
                  WITH FRAME REP-Agent.
               DOWN STREAM R-STREAM  WITH FRAME REP-Agent.
               LL_NewPage = no.
           END.
        END.
        WHEN "4" THEN DO:    /* by Collector / Payer */
           FOR EACH T-DOCPRINT NO-LOCK,
               EACH POLCOM OF T-DOCPRINT NO-LOCK,
               EACH B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                               AND B-POLCOM.Product   = POLCOM.Product
                               AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK,
               EACH SUBFYL OF T-DOCPRINT NO-LOCK,
               EACH CURRENCY OF POLCOM NO-LOCK
               BREAK BY (IF B-POLCOM.Col_Code = "" THEN "%" + B-POLCOM.Agt_Code ELSE B-POLCOM.Col_Code)
                     BY B-POLCOM.ACC_PIN:
               IF FIRST-OF(B-POLCOM.ACC_PIN) THEN DO:
                  LI_Payer = B-POLCOM.ACC_PIN.
                  RUN lib\GetPName.p (LI_Payer, no, OUTPUT LC_PayerName).
                  DOWN STREAM R-STREAM  1 WITH FRAME REP-Collector.
               END.
               IF FIRST-OF(IF B-POLCOM.Col_Code = "" THEN "%" + B-POLCOM.Agt_Code ELSE B-POLCOM.Col_Code) THEN DO:
                  PAGE STREAM R-STREAM.
                  VIEW STREAM R-STREAM FRAME REP-Header.
                  LL_NewPage = yes.
                  LC_Collector = (IF B-POLCOM.Col_Code = "" THEN "%" + B-POLCOM.Agt_Code ELSE B-POLCOM.Col_Code).
               END.
               LI_Work = LI_Work + 1.
               IF LINE-COUNTER(R-STREAM) >= 72 THEN DO:
                  PAGE STREAM R-STREAM.
                  VIEW STREAM R-STREAM FRAME REP-Header.
                  LL_NewPage = yes.
               END.
               RUN GetRecData.
               LC_Printing = (IF T-DOCPRINT.PrintedOn = ? 
                                 THEN "" 
                                 ELSE (IF T-DOCPRINT.ReprintOn = ? 
                                          THEN ("U" + TRIM(STRING(T-DOCPRINT.PrintedBy)) + ":" +
                                                STRING(T-DOCPRINT.PrintedOn,"99/99/9999"))
                                          ELSE (TRIM(STRING(T-DOCPRINT.RePrints)) + "x" +
                                                " U" + TRIM(STRING(T-DOCPRINT.RePrintBy)) + ":" +
                                                STRING(T-DOCPRINT.RePrintOn,"99/99/9999")))).
               IF SUBFYL.SUB_SERNO = 0 THEN LC_END = STRING(POLCOM.PROPOSAL,">>>>>>>>").
               ELSE LC_END = STRING(SUBFYL.ENDORS_NO,">>>>>>>>").
               DISPLAY STREAM R-STREAM
                       LC_Collector WHEN FIRST-OF(IF B-POLCOM.Col_Code = "" THEN "%" + B-POLCOM.Agt_Code ELSE B-POLCOM.Col_Code) OR LL_NewPage
                       LI_Payer     WHEN FIRST-OF(B-POLCOM.ACC_PIN) OR LL_NewPage
                       POLCOM.Product   
                       POLCOM.Policy_No
                       LC_END
                       LD_Issued
                       LD_FC_Total
                       CURRENCY.Cur_Short
                       POLCOM.Agt_Code 
                       LC_Printing
                       LC_PayerName WHEN FIRST-OF(B-POLCOM.ACC_PIN) OR LL_NewPage
                  WITH FRAME REP-Collector.
               DOWN STREAM R-STREAM  WITH FRAME REP-Collector.
               LL_NewPage = no.
           END.
        END.
   END CASE.
   DISPLAY STREAM R-STREAM
           "" SKIP
           TRIM(STRING(LI_Work,">>>,>>9")) + " Records." AT 11 FORMAT "X(30)"
      WITH FRAME REP-Total  DOWN WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
   DOWN STREAM R-STREAM  WITH FRAME REP-Total.
   OUTPUT STREAM R-STREAM CLOSE.
   ASSIGN LC_Msg = "Queue List was Printed.".
   DISPLAY LC_Msg.
   RUN util\ViewFilD.w (LC_FileName).
   RUN OpenPrintQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintTechSheets MAIN-FRAME 
PROCEDURE PrintTechSheets :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LI_Work = 0
          LC_Msg  = "".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   MESSAGE "Print Technical Sheets for Queue Listed Policies?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   LC_Msg = "Cleaning Technical Sheets, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   RUN CleanTechSheets.
   LC_Msg = "Preparing Technical Sheets, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   FOR EACH T-DOCPRINT NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-DOCPRINT.Pol_SerNo NO-LOCK:
       CASE LC_Order:
            WHEN "1" THEN LC_OrdString = STRING(T-DOCPRINT.Product,"XXX") + STRING(POLCOM.Policy_No,"99999999").
            WHEN "2" THEN LC_OrdString = STRING(POLCOM.PIN,"99999999").
            WHEN "3" THEN LC_OrdString = STRING(POLCOM.Agt_Code,"XXXX") + STRING(POLCOM.PIN,"99999999").
            WHEN "4" THEN RUN GetColString.
       END CASE.
       CREATE T-POLSERNO.
       ASSIGN LI_Work = LI_Work + 1
              T-POLSERNO.PolSerNo = T-DOCPRINT.Pol_SerNo
              T-POLSERNO.OrderKey = LC_OrdString.
   END.
   ASSIGN LC_Program  = GetProgram("insur\reports\TechShet.w", GL_Develop)
          LC_FileName = GC_Dir + "BTchShet.prn"
          LC_Work = "Printed " + TRIM(STRING(LI_Work)) + " Technical Sheets"
          LC_Msg = "Printing Technical Sheets, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   RUN VALUE(LC_Program) (LC_FileName, 0).
   RUN DBSysLog IN DQ-LIB1 ("W/W", "TechSheet", 10, LC_Work).
   LC_Msg = "".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RemovePrinted MAIN-FRAME 
PROCEDURE RemovePrinted :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LR_RecID      AS RECID NO-UNDO.
DEF VAR LI_Err        AS INT   NO-UNDO.
DEF VAR LI_Counter    AS INT   NO-UNDO.
DEF VAR LL_Deleted    AS LOG   NO-UNDO.
DEF VAR LC_ArchivedOn AS CHAR  NO-UNDO.

/* FORMS */
   FORM HEADER
        CAPS(GC_CoName)           AT 1    FORMAT "X(40)"
          "Date:"                 AT 130
          TODAY                   TO 145     FORMAT "99/99/9999" SKIP(1)
        "PRINTED INSURANCE DOCUMENTS CLEANED"    AT 62
          "User:"                 AT 130
          TRIM(STRING(GI_UserNo)) FORMAT "X(6)"
        "Archived on:" AT 62 
          LC_ArchivedOn  FORMAT "X(40)"
          "Page:"                 AT 130
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>>>9")) FORMAT "X(5)"  SKIP(1)
   WITH FRAME REP-RemHeader PAGE-TOP COLUMN 11 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LI_Counter     AT 11 COLUMN-LABEL "Record#"  FORMAT ">>>,>>9"
        LL_Deleted           COLUMN-LABEL "Del?"     FORMAT "/ no"
        POLCOM.Product       COLUMN-LABEL "P O"      FORMAT "XXX"
        POLCOM.Policy_No     COLUMN-LABEL "L I C Y#" FORMAT ">>>>>>>9"
        POLCOM.Endors_No     COLUMN-LABEL "ENDORS #" FORMAT ">>>>>>>>"
        CURRENCY.Cur_Short   COLUMN-LABEL "C/Y"        FORMAT "XXXX"
        POLCOM.Agt_Code      COLUMN-LABEL "Agnt"       FORMAT "XXXX"
        POLCOM.Col_Code      COLUMN-LABEL "Colct"      FORMAT "XXXXX"
        POLCOM.PIN           COLUMN-LABEL "P/Holder"   FORMAT ">>>>>>>9"
        POLCOM.PolicyName    COLUMN-LABEL "POLICY HOLDER" FORMAT "X(40)"
   WITH FRAME REP-RemPolicyNo  DOWN WIDTH 240 NO-BOX USE-TEXT STREAM-IO.
/* END FORMS */

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_ArchivedOn  = "IPD-" + 
                           STRING(YEAR (TODAY),"9999") +
                           STRING(MONTH(TODAY),"99") +
                           STRING(DAY(TODAY),"99") + "-" + 
                           TRIM(STRING(GI_UserNo))
          LC_ArchiveFile = LC_ArchiveDir  + LC_ArchivedOn + ".RD"
          LC_FileName    = LC_ArchiveDir  + LC_ArchivedOn + ".PRN"
          LC_ArchivedOn  = LC_ArchivedOn + ".RD"
          LL_Work = no
          LI_Work = 0
          LI_Err  = 0
          LI_Counter = 0
          LC_Msg  = "".

   OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE 80 APPEND.
   VIEW STREAM R-STREAM FRAME REP-RemHeader.
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   MESSAGE "You have selected to PHYSICALLY" SKIP
           "REMOVE ALL Printed Documents." SKIP(1)
           "Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   LC_Msg = "Removing All Printed Documents, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   RUN CleanRemoved.
   FOR EACH DOCPRINT WHERE DOCPRINT.IsPrinted = yes 
                       AND DOCPRINT.DocType < "S" NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = DOCPRINT.Pol_SerNo NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK:
       ASSIGN LR_RecID = RECID(DOCPRINT)
              LI_Counter = LI_Counter + 1.
       RUN DeleteOneDocPrint (LR_RecID).
       IF RETURN-VALUE = "" THEN
          ASSIGN LL_Deleted = yes
                 LI_Work = LI_Work + 1.
       ELSE
          ASSIGN LL_Deleted = no
                 LI_Err  = LI_Err + 1.
       DISPLAY STREAM R-STREAM
               LI_Counter  
               LL_Deleted     
               POLCOM.Product
               POLCOM.Policy_No
               POLCOM.Endors_No
               CURRENCY.Cur_Short
               POLCOM.Agt_Code
               POLCOM.Col_Code
               POLCOM.PIN
               POLCOM.PolicyName
          WITH FRAME REP-RemPolicyNo.
       DOWN STREAM R-STREAM  WITH FRAME REP-RemPolicyNo.

       LC_Msg = TRIM(STRING(LI_Work)) + " Documents Removed, Please Wait...".
       DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   END.
   IF LI_Err > 0 THEN DO:
      DISPLAY STREAM R-STREAM
              "" SKIP(1)
              "Note: " + TRIM(STRING(LI_Err, ">>>,>>9")) +
               "WER NOT DELETED!" FORMAT "X(100)"
         WITH FRAME REP-RemError WIDTH 240 NO-BOX NO-LABELS USE-TEXT STREAM-IO.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   LC_Msg = TRIM(STRING(LI_Work)) + " were Removed. Saving File, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   RUN SaveDeleted.
   LC_Work = "DocPrint - Removed " + TRIM(STRING(LI_Work)) + " Printed Documents" +
             (IF LI_Err = 0 
                 THEN "" 
                 ELSE (", " + TRIM(STRING(LI_Work)) + " Could Not be Removed!")) +
             " - Archived on: " + LC_ArchivedOn.
   RUN SysLog IN DQ-LIB1 (LC_Work).
   LC_Msg = "".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   RUN util\ViewFilD.w (LC_FileName).
   APPLY "VALUE-CHANGED" TO PROD-BRW.
   APPLY "ENTRY" TO PROD-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveDeleted MAIN-FRAME 
PROCEDURE SaveDeleted :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT STREAM R-STREAM TO VALUE(LC_ArchiveFile) APPEND.
FOR EACH T-REMOVED:
    EXPORT STREAM R-STREAM T-REMOVED.
END.
OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   RUN insur\reports\D-DocPrn.w (OUTPUT LC_UnitsCodes,
                                 OUTPUT LC_UnitsList,
                                 OUTPUT Li_user,
                                 OUTPUT LC_date,
                                 OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
   ASSIGN CB_Units:LIST-ITEMS   = LC_UnitsList
          CB_Units:PRIVATE-DATA = LC_UnitsCodes
          CB_Units = "All"
          LC_Units = LC_UnitsCodes
          LC_Languages   = "012"
          LC_DocType     = "01"
          LL_PrintStatus = no.
   /* MESSAGE LC_UnitsList SKIP
           LC_UnitsCodes SKIP
           CB_Units:LIST-ITEMS SKIP
           CB_Units:PRIVATE-DATA. */
   RUN lib\CanDoIt.p  ("PrintDoc", "Remove", OUTPUT LL_CanRemove).
   IF LL_CanRemove THEN
      ENABLE B_CleanPrinted WITH FRAME MAIN-FRAME.
   RUN lib\GetUser.p (GI_UserNo, no, OUTPUT LC_User).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StartPrinting MAIN-FRAME 
PROCEDURE StartPrinting :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Nb       as Integer  no-undo.
DEF VAR LC_Cancel   AS LOG      NO-UNDO.
DEF VAR LC_Value    AS CHAR     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LI_Work = 0
          LC_Msg  = "".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   MESSAGE "Print ALL Documents Listed in Queue?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   LC_Msg = "Preparing to Print Documents, Please Wait...".
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   RUN UpdateDocPrint.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   ASSIGN LC_Program = ENTRY(2, LC_QueueString, "|")
          LC_Report  = ENTRY(3, LC_QueueString, "|").
   IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
      MESSAGE "Document Type:" ENTRY(1,LC_QueueString,"|") SKIP
              "Document Prfx:" LC_Prefix SKIP(1)
              "Library:" LC_Program SKIP
              "Report:"  LC_Report  SKIP(1)
              "Filter:"  LC_Filter. 
   END.
   IF LC_DocType = "03" THEN DO:
      CASE GC_CoDir:
           WHEN "AROPE" THEN DO:
                LC_Work = LC_Work.     /* DO NOTHING -> REPORT-BUILDER Version */
           END.
           WHEN "NISR" THEN DO:
                LC_Work = LC_Work.     /* DO NOTHING -> REPORT-BUILDER Version */
           END.
           WHEN "SNA" THEN DO:
                LC_Work = LC_Work.     /* DO NOTHING -> REPORT-BUILDER Version */
           END.          
           OTHERWISE DO:
                RUN Print4GLDueFrom.    /* 4GL Version */
                RETURN "".
           END.
      END CASE.
   END.
   /* Call Report Engine Here */
   
   IF GL_NetWork THEN DO:   
      Assign li_nb = LOOKUP(cb_Doctype:SCREEN-VALUE, Cb_DocType:LIST-ITEMS).
      if li_nb = 3 then DO :
        ASSIGN Lc_Filter = Lc_Filter + ' and (POLCOM.Pay_Mode = "C" or POLCOM.Pay_Mode = "A" or SUBFYL.Sub_Status = "U")'.
/*        run util\inpedit.w(input "Print Receipt For Collector...",input "", input-output lc_value , input-output lc_cancel).
        if lc_cancel = false then do:
            LC_Filter = "DOCPRINT.DocType BEGINS " + '"' + trim(LC_Prefix) + trim(lc_value) + '"'  + ' and (POLCOM.Pay_Mode = "C" or POLCOM.Pay_Mode = "A" or SUBFYL.Sub_Status = "U")'.
        end.
        else RETURN "".*/
        
        Run insur\manual-receipts.p  (input lc_prefix , input lc_filter, input 0, input 0,INPUT "Receipts-New" ).
      end.
      else  DO: 
          RUN util\R-Print.w (LC_Program,    /* Library Name */
                          LC_Report,     /* Report Name */
                          "Queue Contents...",
                          "O",           /* Override Filter */
                          LC_Filter,     /* Filter */
                          LC_PARAMETERS,            /* Parameters */
                          0).            /* #Copies */                           

      END.
                                                    
      LC_Work = "DocPrint - PRL:" + LC_Program + " Report:" + LC_Report + " Scope:" + LC_Filter.
      RUN SysLog IN DQ-LIB1 (LC_Work).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StartPrintingOld MAIN-FRAME 
PROCEDURE StartPrintingOld :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/*** DISABLED CODE *********************************
DEF VAR LC_WordCaption  AS CHAR NO-UNDO.
DEF VAR LC_Destination  AS CHAR NO-UNDO.
DEF VAR LC_Document     AS CHAR NO-UNDO.
DEF VAR LC_Program      AS CHAR NO-UNDO.
DEF VAR LC_WordHeader   AS CHAR NO-UNDO.
DEF VAR LC_WordPol      AS CHAR NO-UNDO.
DEF VAR LC_ProductWord  AS CHAR NO-UNDO.
DEF VAR LC_EmptyRecord  AS CHAR NO-UNDO.
DEF VAR LL_Proposal     AS LOG  NO-UNDO.
DEF VAR LL_Amendment    AS LOG  NO-UNDO.
DEF VAR LL_Renewal      AS LOG  NO-UNDO.
DEF VAR LL_Error        AS LOG  NO-UNDO.
DEF VAR LC_Error        AS CHAR NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEF VAR cQ              AS CHAR NO-UNDO.
DEF VAR cQma            AS CHAR NO-UNDO.
DEF VAR LC_PrintedDocs  AS CHAR NO-UNDO.

ASSIGN cQ   = '"'
       cQma = '",'
       cQma = '"~t'
       LC_PrintedDocs = ""
       LL_Error = no.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = ?.
   MESSAGE "Print Documents in Queue Directly of Printer?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
     TITLE "Define Print Destination..."
    UPDATE LL_Work.
   IF LL_Work = ? THEN RETURN "ERROR".
   ASSIGN LC_Focus = "PRINTING"
          Btn_Select:SENSITIVE = no
          Btn_SelectAll:SENSITIVE = no
          Btn_Remove:SENSITIVE = no
          Btn_RemoveAll:SENSITIVE = no
          B_Print:SENSITIVE = no
          Btn_ChangeLanguage:SENSITIVE = no
          LC_Destination = (IF LL_Work THEN "Printer" ELSE "File").

   RUN SysLog IN DQ-LIB1 ("DOCUMENTS PRINTING - Started on " + LC_Destination).

   FOR EACH T-DOCPRINT NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-DOCPRINT.Pol_SerNo NO-LOCK
       BREAK BY T-DOCPRINT.WordDoc:

       IF FIRST-OF(T-DOCPRINT.WordDoc) THEN DO:
          /* NOTE: Process Special Cases OF:
                   - FACPLAC R/I Slip
                   - ACCBUS  Accepted Business and
                   - PRMRCPT Premium Receipt */

          /* Load Merge Header file and Open DataStream */
          FIND PRODUCT WHERE PRODUCT.Product = T-DOCPRINT.Product NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
          IF PRODUCT.TemplateCode <> "" THEN 
             LC_Program = "insur\prod\" + PRODUCT.TemplateCode + "Print.p".
          ELSE DO:
             IF CAN-FIND (FIRST PRODSMA WHERE PRODSMA.Product = PRODUCT.Product
                                          AND PRODSMA.Str_No  = POLCOM.Str_No) THEN
                LC_Program = "insur\SMAPrint.p".
             ELSE
                LC_Program = "insur\ATMPrint.p".
          END.
          ASSIGN LC_Program  = GetProgram(LC_Program, GL_Develop)
                 LC_Document = T-DOCPRINT.WordDoc + ".doc"
                 LC_Work     = POLCOM.Product + STRING(POLCOM.Str_No,"9999")
                 LC_WordHeader  = LC_Directory + LC_Work + ".hdr"
                 LC_WordHeader  = GetProgram (LC_WordHeader, GL_Develop).
          RUN SysLog IN DQ-LIB1 (" - Processing: " + LC_Document).
          IF SEARCH(LC_WordHeader) = ? THEN DO:
             MESSAGE "File:" LC_WordHeader "Was Not Found!"
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
          INPUT STREAM DataStream FROM VALUE(LC_WordHeader) NO-ECHO.
          IMPORT STREAM DataStream UNFORMATTED cHeaderFields.
          INPUT STREAM DataStream CLOSE.

          ASSIGN LC_WordHeader  = LC_Directory + LC_Document
                 cOrgDocument   = GetProgram (LC_WordHeader, GL_Develop)
                 cDocument      = GC_Dir + T-DOCPRINT.WordDoc + ".doc"
                 cDataFile      = GC_Dir + T-DOCPRINT.WordDoc + ".dat"
                 cMailMergeFile = GC_Dir + T-DOCPRINT.WordDoc + "W.doc"
                 cHeaderFile    = GC_Dir + T-DOCPRINT.WordDoc + ".hdr"
                 LC_WordCaption = "Printing Insurance Documents Using " + cDocument.
      
          OS-COPY VALUE(cOrgDocument) VALUE(cDocument).
          OUTPUT STREAM DataStream TO VALUE(cDataFile).  /* create data file */
          Btn_StopPrint:SENSITIVE = yes.
       END.

       /* Process 1 Record Exporting Data to DataStream */
       ASSIGN LI_Work      = POLCOM.Policy_Seq MODULO 100
              LL_Proposal  = (POLCOM.Rec_Type = "0")
              LL_Amendment = (LI_Work > 0)
              LL_Renewal   = (POLCOM.Policy_Seq > 0)  AND (LI_WORK = 0).
              
       RUN insur\WordPol.p (BUFFER POLCOM,
                            BUFFER PRODUCT,
                            LL_Proposal, LL_Amendment, 
                            T-DOCPRINT.DocLang, "",
                            OUTPUT LC_WordPol).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

       RUN VALUE(LC_Program) (BUFFER POLCOM, 
                              T-DOCPRINT.DocLang,
                              OUTPUT LC_ProductWord).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
       /* Export Data */
       PUT STREAM DataStream UNFORMATTED 
              LC_WordPol
              LC_ProductWord SKIP.

       PROCESS EVENTS.
       IF LL_Halted THEN DO:
          RUN ConfirmStop.
          IF LL_Halted THEN LEAVE.
       END.
       
       IF LAST-OF(T-DOCPRINT.WordDoc) THEN DO:
          /* Create Trailer Record and Close DataStream */
          ASSIGN Btn_StopPrint:SENSITIVE = no
                 LI_Work = NUM-ENTRIES(cHeaderFields).
          DO i = 1 TO (NUM-ENTRIES(cHeaderFields) - 1).
             LC_EmptyRecord = LC_EmptyRecord + cQ + cQma.
          END.
          LC_EmptyRecord = LC_EmptyRecord + cQ + cQ.
          PUT STREAM DataStream UNFORMATTED 
                  LC_EmptyRecord SKIP.
          OUTPUT STREAM DataStream CLOSE. /* close data file */
          
          /* Run MailMerge */
          ASSIGN FRAME MAIN-FRAME:SENSITIVE = no.
          RUN MSWord(cDocument,         /* Main Document */
                     cHeaderFile,       /* File to use for Header Document */
                     cHeaderFields,     /* Fields In this Header Document */
                     cDataFile,         /* File that holds all the data */
                     cMailMergeFile,    /* File to hold new mail merge document */
                     LC_WordCaption,
                     LC_Destination).
          IF RETURN-VALUE <> "" THEN DO:
             ASSIGN LL_Error = yes
                    LL_Halted = yes
                    LC_Error  = RETURN-VALUE.
             MESSAGE "Error: (" LC_Error ") Occured in Microsoft Word while" SKIP
                     "Printing Document:" T-DOCPRINT.WordDoc "To:" LC_Destination SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             LEAVE.
          END.
          FOR EACH DOCPRINT WHERE DOCPRINT.WordDoc = T-DOCPRINT.WordDoc:
              IF DOCPRINT.IsPrinted THEN 
                 ASSIGN DOCPRINT.Reprints  = DOCPRINT.Reprints + 1
                        DOCPRINT.ReprintBy = GI_UserNo
                        DOCPRINT.ReprintOn = TODAY.
              ELSE
                 ASSIGN DOCPRINT.IsPrinted = yes
                        DOCPRINT.PrintedBy = GI_UserNo
                        DOCPRINT.PrintedOn = TODAY.
          END.
          ASSIGN LC_PrintedDocs = (IF LC_PrintedDocs = "" 
                                      THEN T-DOCPRINT.WordDoc
                                      ELSE (LC_PrintedDocs + "," + T-DOCPRINT.WordDoc))
                 SEL-PrintedList:LIST-ITEMS = LC_PrintedDocs
                 SEL-PrintedList = T-DOCPRINT.WordDoc
                 LC_Work = " - Document: " + LC_Document + " Successfully Printed".
          DISPLAY SEL-PrintedList
             WITH FRAME MAIN-FRAME.
          RUN SysLog IN DQ-LIB1 (LC_Work).
          IF SEARCH(cDocument) <> ? THEN
             IF NOT GL_Develop THEN OS-DELETE VALUE(cDocument).
          ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
       END.
   END.  /* FOR EACH T-DOCPRINT ... */
   
   FOR EACH T-DOCPRINT WHERE LOOKUP(T-DOCPRINT.WordDoc, LC_PrintedDocs) > 0:
       DELETE T-DOCPRINT.
   END.
   
   IF LL_Halted THEN DO:
      OUTPUT STREAM DataStream CLOSE. /* close data file */
      IF LL_Error THEN 
         ASSIGN LC_Work = " *** Word Error (" + LC_Error + ") Occured While Printing: " + LC_Document + " ***".
      ELSE
         ASSIGN LC_Work = " *** Printing: " + LC_Document + " Interrupted by User ***".
      RUN SysLog IN DQ-LIB1 (LC_Work).
      IF SEARCH(cDocument) <> ? THEN
         IF NOT GL_Develop THEN OS-DELETE VALUE(cDocument).
   END.
   ELSE DO:
      RUN SysLog IN DQ-LIB1 ( "- All Documents were Printed to " + LC_Destination).
   END.
   ASSIGN Btn_StopPrint:SENSITIVE = no
          FRAME MAIN-FRAME:SENSITIVE = yes.
   RUN OpenPrintQuery.
END.
*** DISABLED CODE ********************************/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDocPrint MAIN-FRAME 
PROCEDURE UpdateDocPrint :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_PolSAR     AS DEC   NO-UNDO.
DEF VAR LD_PolPrem    AS DEC   NO-UNDO.
DEF VAR LI_Nbr        AS DEC   NO-UNDO.
DEF VAR LI_Msg        AS INT   NO-UNDO.
DEF var lc_prodkey    AS CHAR  NO-UNDO.
DEF var LC_ProdStr    AS CHAR  NO-UNDO. 
DEF var lc_key        AS CHAR  NO-UNDO. 
DEF var j             AS INT   NO-UNDO.
def var ll_assistance AS CHAR  NO-UNDO.
def var lc_travel     AS CHAR  NO-UNDO.


DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work   = 0
          LI_Added  = 0
          LI_Nbr    = 0
          LC_Prefix = "S" + GC_Station + LC_DocType
          LC_Filter = "DOCPRINT.DocType BEGINS " + '"' + LC_Prefix + '"'
          LC_Msg = "".
   RUN CountQueue.
   IF LI_QueueNbr = 0 THEN DO:
      MESSAGE "Print Queue is Empty!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST T-DOCPRINT NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-DOCPRINT THEN RETURN "ERROR".

   IF T-DOCPRINT.DocType = "01" AND
      T-DOCPRINT.WordDoc <> "ACCBUS" THEN DO:
      RUN CleanDocDet.
   END.
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
   FOR EACH T-DOCPRINT NO-LOCK,
       EACH POLCOM WHERE POLCOM.Pol_SerNo = T-DOCPRINT.Pol_SerNo NO-LOCK:
       If CB_DocType:screen-value = "ID Cards" AND polcom.product = "mdi" then do:
            /* Assistance COVERAGE: */
            ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode
                   LC_ProdStr = "_(" + LC_ProdKey + ")" + PRODUCT.PRODUCT 
                                   + "-" + string(POLCOM.Str_No,"9999")  .
             
            
            FIND CODES WHERE CODES.Tbl_Name = LC_ProdStr 
                         AND CODES.Code     = "A01"
                         AND CODES.Code_Status NO-LOCK NO-ERROR.
            
            IF NOT AVAILABLE CODES THEN RETURN "ERROR".
            
            ASSIGN LC_Key = "\" + "TRV"
                        j = LOOKUP(LC_Key, CODES.Eng_Full)
                  ll_assistance = ENTRY(j + 1, CODES.Eng_Full).
            
            FIND codes where codes.tbl_name = "_printing"
                         and codes.code     = "travel_assistance" no-lock no-error.
            if available codes then assign lc_travel =  CODES.ENG_FULL .       
            if LL_ASSISTANCE = "Y" THEN LC_PARAMETERS = "LC_PARAMETERS = " + LC_TRAVEL.
            ELSE LC_PARAMETERS = "LC_PARAMETERS = " + "".
       END.
   
       ASSIGN LI_Nbr  = LI_Nbr + 1
              LD_Done = ROUND(LI_Nbr * 100 / LI_QueueNbr,2)
              LI_Msg  = ROUND(LD_Done * 45 / 100,0)
              LC_Msg  = FILL(">", LI_Msg).
       DISPLAY LC_Msg LD_Done WITH FRAME MAIN-FRAME.
       FIND DOCPRINT WHERE DOCPRINT.DocType   = T-DOCPRINT.DocType
                       AND DOCPRINT.Pol_SerNo = T-DOCPRINT.Pol_SerNo
                       AND DOCPRINT.Sub_SerNo = T-DOCPRINT.Sub_SerNo
                     EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE DOCPRINT THEN DO:
          LI_Work = LI_Work + 1.
          NEXT.
       END.
       CASE LC_Order:
            WHEN "1" THEN LC_OrdString = STRING(DOCPRINT.Product,"XXX") + STRING(POLCOM.Policy_No,"99999999").
            WHEN "2" THEN LC_OrdString = STRING(POLCOM.PIN,"99999999").
            WHEN "3" THEN LC_OrdString = STRING(POLCOM.Agt_Code,"XXXX") + STRING(POLCOM.PIN,"99999999").
            WHEN "4" THEN RUN GetColString.
       END CASE.
       
       ASSIGN LI_Added = LI_Added + 1
              DOCPRINT.DocType = LC_Prefix + LC_OrdString
              LC_Work          = DOCPRINT.WordDoc
              DOCPRINT.WordHdr = DOCPRINT.WordDoc        + "|" + 
                                 TRIM(STRING(GI_UserNo)) + "|" + 
                                 STRING(TODAY,"99/99/9999")
              DOCPRINT.WordDoc = DOCPRINT.Product + STRING(POLCOM.Policy_No,"99999999").
       
       IF LC_DocType = "02" THEN DO:  /* FACULTATIVE R/I SLIP */
          ASSIGN LD_PolPrem = 0
                 LD_PolSAR  = 0.
          FIND SUBFYL WHERE SUBFYL.Sub_SerNo = T-DOCPRINT.Sub_SerNo NO-LOCK NO-ERROR.
          IF AVAILABLE SUBFYL THEN DO:
             RUN insur\GetRISar.p (BUFFER POLCOM, BUFFER SUBFYL,
                                   OUTPUT LD_PolPrem,
                                  OUTPUT LD_PolSAR).
          END.
          ASSIGN DOCPRINT.WordHdr = DOCPRINT.WordHdr + ";" +
                                    TRIM(STRING(LD_PolSAR,">>>>>>>>>>>9.99")) + ";" +
                                    TRIM(STRING(LD_PolPrem,"->>>>>>>>>>>9.99")).
          /* MESSAGE DOCPRINT.WordHdr SKIP
                  "SAR:" LD_PolSAR SKIP
                  "Prm:" LD_PolPrem. */
       END.
       IF LC_DocType = "01" AND
          LC_Work <> "ACCBUS" THEN DO:
          RUN CreateDocDet.
       END.
       /* LC_Msg = "Preparing Document: " + TRIM(STRING(LI_Added,">>>,>>9")).
       DISPLAY LC_Msg WITH FRAME MAIN-FRAME. */
   END.
   HIDE LD_Done IN FRAME MAIN-FRAME.
   ASSIGN LC_Msg = TRIM(STRING(LI_Added)) + " Document(s) Processed" +
                   (IF LI_Work = 0 THEN "." ELSE 
                       ", " + TRIM(STRING(LI_Work)) + " were Locked/Excluded.").
   DISPLAY LC_Msg WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

