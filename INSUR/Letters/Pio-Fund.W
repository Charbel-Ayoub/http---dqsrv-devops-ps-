&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  root\address.w
      PURPOSE:  Addresses Table
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           Letters
&SCOPED-DEFINE MAIN-TABLE       Letters
&SCOPED-DEFINE MAIN-KEY         Letters.Pol_SerNo
&SCOPED-DEFINE MAIN-KEY1        Letters.ltrtype
&SCOPED-DEFINE MAIN-LOG         String(Letters.Pol_SerNo,">>>,>>>,>>9")
&SCOPED-DEFINE MAIN-WHERE       WHERE letters.ltrtype = LC_LTRYPE ~
                                  AND Letters.LtrDate = LD_Date NO-LOCK, ~
                                EACH POLCOM  WHERE polcom.Pol_SerNo = letters.Pol_SerNo ~
                                               /*AND polcom.Issued   < LD_Date*/ NO-LOCK , ~
                                EACH CODES WHERE CODES.Tbl_Name = "_letters_type" ~
                                                 and CODES.CODE = letters.ltrtype 
&SCOPED-DEFINE MAIN-WHERE-2 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     Letters.Policy_No 
 &SCOPED-DEFINE MKL             Letters.Policy_No Letters.ltrtype Letters.LtrRef LETTERS.PRODUCT Letters.Pol_SerNo
&SCOPED-DEFINE M-DEL-MSG        "Letter: " + Letters.Ltrtype + "\" + Letters.LtrRef SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY1}:SENSITIVE = no 
&SCOPED-DEFINE M-NXT-P          Letters.Ltrtype
&SCOPED-DEFINE MANDATORY-LIST   Letters.Ltrtype Letters.Policy_No Letters.Pol_SerNo
&SCOPED-DEFINE PATH_LTR         Insur\LETTERS\OneLtr.p
&SCOPED-DEFINE PATH_SOP         Insur\LETTERS\ONE-SOP.P
/* PARAMETERS DEFINITIONS:                                                    */

 {incl\TM-Init.i}
 {incl\dq-lookup.i}
 {incl\getprog.i}
{thecompanyname.i}
{INSUR\prod\alp\transactions\ALPTRN.I NEW}

&SCOPED-DEFINE REPORT_LTR-PRL       "INSUR\letters\" + "{&thecompanyname}" + "\LETTERS.PRL" /*"INSUR\LETTERS\Letters.prl"*/
&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"
&SCOPED-DEFINE LETTER-COMA-DLM      ","

/* APPLICATION TEMPLATE SETTINGS:  */

DEF VAR LC_MSG                  AS CHAR             NO-UNDO.
DEF VAR MAIN-WIN-h              AS WIDGET-HANDLE    NO-UNDO.
DEF VAR LH_PMSG                 AS WIDGET-HANDLE    NO-UNDO.
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                            
       LC_ORDLST_MAIN        = "Letter Type,1".
      
DEF VAR LC_TYPE     AS CHAR   init "*"  NO-UNDO.
DEF VAR LC_PROD     AS CHAR   init "*"  NO-UNDO.
DEF VAR LC_PTYP     AS CHAR   init "*"  NO-UNDO.
DEF VAR LC_PTYPC    AS CHAR             NO-UNDO.
DEF VAR LC_PTYPD    AS CHAR             NO-UNDO.
DEF VAR LC_TYPEC    AS CHAR             NO-UNDO.
DEF VAR LC_PRODC    AS CHAR             NO-UNDO.
DEF VAR LC_TYPED    AS CHAR             NO-UNDO.
DEF VAR LC_PRODT    AS CHAR             NO-UNDO.
DEF VAR LR_REC      AS RECID            NO-UNDO.
DEF VAR LC_ORDER    AS CHAR             NO-UNDO.
DEF VAR LCB_AGC     AS CHAR   init "*"  NO-UNDO.
DEF VAR LI_AGC1     AS INT              NO-UNDO.
DEF VAR LI_AGC2     AS INT              NO-UNDO.
DEF VAR LC_REP_NAME AS CHAR             NO-UNDO.
DEF VAR F_REF       AS CHAR             NO-UNDO.
DEF VAR PC_LtrRef   AS CHAR            NO-UNDO.
DEF VAR LC_PolicyNum AS CHAR            NO-UNDO.

DEF VAR LC_LTRYPE AS CHAR NO-UNDO.
DEF VAR LI_PIN    AS INT  NO-UNDO.
DEF BUFFER B-LETTERS FOR LETTERS.
DEF TEMP-TABLE T-DOCDET LIKE DOCDET
    FIELD T-FILTER AS CHAR
    FIELD T-LANG   AS CHAR.

DEF TEMP-TABLE TT-Letters 
    FIELD Pin          AS INT
    FIELD Letter-Type  AS CHAR
    INDEX T-Pin Pin.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES Letters POLCOM CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW POLCOM.PolicyName ~
Letters.Ltrtype + "/" + entry(1,trim(Letters.LtrRef),"/") + "/" +   string(int(entry(2,Letters.LtrRef,"/"))) ~
CODES.Eng_Full Letters.LtrDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH Letters ~
      WHERE Letters.Ltrtype = LC_LTRYPE ~
 AND Letters.LtrDate = LD_Date NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = Letters.Pol_SerNo NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_letters_type" ~
  AND CODES.Code = Letters.Ltrtype NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH Letters ~
      WHERE Letters.Ltrtype = LC_LTRYPE ~
 AND Letters.LtrDate = LD_Date NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = Letters.Pol_SerNo NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_letters_type" ~
  AND CODES.Code = Letters.Ltrtype NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW Letters POLCOM CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW Letters
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done Bn_Create Bn_PRT LD_Date MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS ORDER-FILL LD_Date 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 Letters.Ltrtype Letters.Cor_Lang Letters.Details 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Create 
     LABEL "Create Letter(s)" 
     SIZE 23.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_PRT 
     LABEL "&Print Letter(s)" 
     SIZE 23.6 BY 1.14 TOOLTIP "Print Letter(s)"
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "AS At" 
     VIEW-AS FILL-IN 
     SIZE 15.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE .8 BY .76
     FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.8 BY 2.52.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.8 BY 1.86.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.8 BY 3.14.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.6 BY 1.86.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      Letters, 
      POLCOM, 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      POLCOM.PolicyName COLUMN-LABEL "Client Name" FORMAT "x(55)":U
      Letters.Ltrtype + "/" + entry(1,trim(Letters.LtrRef),"/") + "/" + 
 string(int(entry(2,Letters.LtrRef,"/"))) COLUMN-LABEL "Reference" FORMAT "x(20)":U
      CODES.Eng_Full COLUMN-LABEL "Description" FORMAT "X(22)":U
      Letters.LtrDate COLUMN-LABEL "      Date" FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 115.6 BY 12.33
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .62.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.76 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.76 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.76 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.48 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 29.4 ROW 1.43
         SIZE 64.4 BY 7.79
         FONT 9
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     Letters.Pol_SerNo AT ROW 1.48 COL 10.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.Ltrtype AT ROW 2.57 COL 10.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.LtrRef AT ROW 2.57 COL 32.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 23.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.Cor_Lang AT ROW 3 COL 60.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "English", "0":U,
"French", "1":U,
"Arabic", "2":U
          SIZE 12.8 BY 2.38
          FONT 4
     Letters.Product AT ROW 3.67 COL 10.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.Policy_No AT ROW 3.67 COL 32.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Letters.Details AT ROW 5.95 COL 12.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 65.2 BY 6.19
     B_OK_MAIN AT ROW 15.29 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 15.29 COL 19.6 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 15.29 COL 39.6
     BN_Prev_Main AT ROW 15.29 COL 45.2
     BN_Next_Main AT ROW 15.29 COL 50.8
     BN_Last_Main AT ROW 15.29 COL 56.4
     B_HELP_MAIN AT ROW 15.29 COL 62.4 HELP
          "Help"
     RECT-10 AT ROW 2.62 COL 58.6
     RECT-8 AT ROW 15 COL 2.6
     "Details" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 5.24 COL 12.6
          FGCOLOR 1 FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 82 BY 17.43
         FONT 8
         TITLE "Letters":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.43 COL 92.8 HELP
          "Change Order"
     B_Reports AT ROW 1.43 COL 98.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 104 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 109.6 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.71 COL 102.4 NO-LABEL
     Bn_Create AT ROW 6.24 COL 68 HELP
          "Create Letters"
     Bn_PRT AT ROW 6.24 COL 93.2 HELP
          "Letter Printing"
     LD_Date AT ROW 6.38 COL 7.4 COLON-ALIGNED
     MAIN-BRW AT ROW 7.67 COL 2 HELP
          "Select Letter"
     Letters.SentOn AT ROW 1.52 COL 2 NO-LABEL
           VIEW-AS TEXT 
          SIZE 2 BY .43
          FGCOLOR 8 FONT 4
     RECT-9 AT ROW 2.95 COL 1
     TOOLBAR-RECT AT ROW 1.19 COL 1
     "Below are the names of all the policy holders that used to hold Fund IF-005(KPP)" VIEW-AS TEXT
          SIZE 89 BY 1.19 AT ROW 4.1 COL 1.8
          FGCOLOR 1 
     "Fund Update to IF-007." VIEW-AS TEXT
          SIZE 26 BY 1.05 AT ROW 3.1 COL 1.8
          FGCOLOR 12 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 117.8 BY 19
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
         TITLE              = "Pioneer Fund"
         COLUMN             = 46.8
         ROW                = 8.81
         HEIGHT             = 19.43
         WIDTH              = 117.8
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
         SHOW-IN-TASKBAR    = no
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
/* BROWSE-TAB MAIN-BRW LD_Date MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:MOVABLE          = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "LETTERS-MAIN".

ASSIGN 
       MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME         = 0.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Letters.SentOn IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L EXP-LABEL                               */
ASSIGN 
       Letters.SentOn:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ADDRESS-FORM".

/* SETTINGS FOR RADIO-SET Letters.Cor_Lang IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR Letters.Details IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN Letters.LtrRef IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Letters.Ltrtype IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN Letters.Policy_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Letters.Pol_SerNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Letters.Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.Letters,ims.POLCOM WHERE ims.Letters ...,ims.CODES WHERE ims.Letters ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "Letters.Ltrtype = LC_LTRYPE
 AND Letters.LtrDate = LD_Date"
     _JoinCode[2]      = "POLCOM.Pol_SerNo = Letters.Pol_SerNo"
     _JoinCode[3]      = "CODES.Tbl_Name = ""_letters_type""
  AND CODES.Code = Letters.Ltrtype"
     _FldNameList[1]   > ims.POLCOM.PolicyName
"POLCOM.PolicyName" "Client Name" "x(55)" "character" ? ? ? ? ? ? no "Client Name" no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"Letters.Ltrtype + ""/"" + entry(1,trim(Letters.LtrRef),""/"") + ""/"" + 
 string(int(entry(2,Letters.LtrRef,""/"")))" "Reference" "x(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Description" "X(22)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.Letters.LtrDate
"Letters.LtrDate" "      Date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Letters */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Create
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Create MAIN-WIN
ON CHOOSE OF Bn_Create IN FRAME MAIN-FRAME /* Create Letter(s) */
DO:
  ASSIGN LC_MSG = "Creating Letters... Please Wait!"
         MAIN-WIN = CURRENT-WINDOW:HANDLE.
  RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

  RUN create-letter("FD").

  ASSIGN LC_MSG = ""
  MAIN-WIN = CURRENT-WINDOW:HANDLE.
  RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_PRT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PRT MAIN-WIN
ON CHOOSE OF Bn_PRT IN FRAME MAIN-FRAME /* Print Letter(s) */
DO:
  RUN PRT_LETTER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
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
   /*ASSIGN LC_TYPE = "*"*/
          /*LC_PROD = "*"*/
         /* {INCL\SETCOMBO.I lc_type cb_type}*/
          /*{INCL\SETCOMBO.I lc_PROD cb_PROD}*/
         /* cb_type:SCREEN-VALUE = cb_type*/
         /* cb_PROD:SCREEN-VALUE = cb_PROD.*/
   /*IF INT(GC_AGENCY) < 100 THEN 
      ASSIGN LCB_AGC = "*"
             {INCL\SETCOMBO.I lcB_AGC cb_AGC}
             CB_Agc:SCREEN-VALUE  = CB_Agc.  */ 

   /*{incl\TM-Order.i}
   ASSIGN LC_ORDER = ORDER-RADIO.
   RUN VC_RADIO.*/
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


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date MAIN-WIN
ON LEAVE OF LD_Date IN FRAME MAIN-FRAME /* AS At */
DO:
    ASSIGN {&self-name} NO-ERROR.
    IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
    IF year(LD_date) < 1900 THEN DO:
       MESSAGE "Year Can not be less then 1900!!!".
       RETURN NO-APPLY.
    END.   
    ELSE IF LD_Date > TODAY THEN DO:
       MESSAGE "Issued Date of the policy can not be greater then the date of today!!!".
       RETURN NO-APPLY.
    END.

    RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-PAGE-DOWN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RETURN NO-APPLY.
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

  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME     = 100.

ASSIGN ld_date              = TODAY
       ld_date:SCREEN-VALUE = STRING(ld_date)
       LC_LTRYPE            = "FD".
APPLY "Leave" TO ld_date.
    
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library   */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library   */

{INSUR\LETTERS\pio-fund.msc}               /* Letters SPECIAL Code         */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE confirm_prt MAIN-WIN 
PROCEDURE confirm_prt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_REPNAME  AS CHAR     NO-UNDO.
DEF VAR LC_REF      AS CHAR     NO-UNDO.

LC_ref = substring(PC_REPNAME, length(ENTRY(1,PC_REPNAME,"/")) + 2).
FIND LETTERS WHERE LETTERS.LtrType      = entry(1,PC_REPNAME,"/")
               AND LETTERS.LtrRef       = LC_ref NO-LOCK NO-ERROR.
IF NOT AVAILABLE LETTERS THEN DO:
   MESSAGE "Could not Update Letter".
END.
IF LETTERS.STATUS_CODE = "W" THEN DO:
    RUN INSUR\LETTERS\FlagLetter.p(PC_REPNAME ,"P","").
    IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not Update Letter".
    END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create-Letter MAIN-WIN 
PROCEDURE Create-Letter :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE INPUT PARAMETER pc_type AS CHAR NO-UNDO.
DEF VAR LC_ACCKEY   AS CHAR NO-UNDO.
DEF VAR LD_SOP      AS DEC  NO-UNDO.
DEF VAR LD_CASHVALUE AS DEC  NO-UNDO.
DEF VAR LD_AVIALBLE  AS DEC  NO-UNDO.
DEF VAR LD_TotFAmt   AS DEC NO-UNDO.
/* checking the KPP Products that are issued before 05/17/2006 having status (inforced,Amended,Lapsed) */
/* creating letter */

/*fill temp table of letteres*/
FOR EACH  LETTERS WHERE LETTERS.LTRTYPE   = pc_type
                    AND LETTERS.Rec_Type  = "1"
                    AND LETTERS.Product   = "KPP"  NO-LOCK:
CREATE TT-Letters .
ASSIGN  Pin          = INT(DQ-LOOKUP("Pin", Letters.Details ,"0", "=|"))
        Letter-Type  = LETTERS.LTRTYPE.

END.

DO WITH FRAME MAIN-FRAME:
    FOR EACH product WHERE product.product = "KPP" NO-LOCK,
        EACH Polcom  WHERE polcom.rec_type = "1"
                       AND Polcom.Product =  product.product
                       AND INDEX("IAL",POLCOM.Status_Code) > 0
                       /*AND polcom.Issued < LD_Date*/ NO-LOCK,
        EACH Smaalp OF polcom WHERE INDEX(SMAALP.PrmFnd,"IF-007") > 0  NO-LOCK
        BREAK BY Polcom.Pin:
            IF FIRST-OF(Polcom.Pin) THEN DO:
                FIND FIRST TT-Letters WHERE  TT-Letters.Pin         = Polcom.Pin               
                                       AND   TT-Letters.Letter-Type = pc_type  NO-LOCK NO-ERROR.
                IF AVAIL TT-Letters  THEN NEXT.

                ASSIGN LC_ACCKEY = TRIM(Polcom.Product) + "/" + TRIM(STRING(Polcom.Policy_no)) + "/"
                       LD_TotFAmt= 0.
                RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY, "0", TODAY, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVIALBLE).
                
                FOR EACH  t-ordtrn WHERE T-ORDTRN.PIN      = polcom.pin
                                      AND T-ORDTRN.Acc_Key  BEGINS LC_ACCKEY + "PRM"
                                      AND T-ORDTRN.FundCode = "IF-005" NO-LOCK:
                    LD_TotFAmt = LD_TotFAmt +  T-ORDTRN.OrdTrn_Amtoday.
                END.
                
                IF LD_TotFAmt > 0 THEN DO:
                    ASSIGN LC_Work =  "|Policy_Holder=" + Polcom.policyname + "|TDate=" + string(TODAY) + 
                                      "|PIN=" + string(Polcom.Pin) + "|TillDate=" + STRING(TODAY).
                    RUN INSUR\LETTERS\CREATELETTER.P(PC_TYPE + ",2",BUFFER POLCOM, LC_work, YES, OUTPUT PC_LtrRef).
                    IF RETURN-VALUE <> "" THEN RETURN "ERROR-LETTER".
                END.
            END.
    END.
    RUN Open_Query.
    APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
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
  DISPLAY ORDER-FILL LD_Date 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         Bn_Create Bn_PRT LD_Date MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE Letters THEN 
    DISPLAY Letters.Pol_SerNo Letters.Ltrtype Letters.LtrRef Letters.Cor_Lang 
          Letters.Product Letters.Policy_No Letters.Details 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE Letters.Cor_Lang Letters.Details B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN RECT-8 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}
&UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAll MAIN-WIN 
PROCEDURE PrintAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Program AS CHAR NO-UNDO.
DEF VAR LC_Title   AS CHAR NO-UNDO.
DEF VAR LC_Filter  AS CHAR NO-UNDO.
DEF VAR LC_RepName AS CHAR NO-UNDO.
def var lc_rplist               as char no-undo.
DEF VAR LI_i                    AS INT  NO-UNDO.

FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER} :
   DELETE DOCDET.
END.

FOR EACH T-DOCDET NO-LOCK:
    CREATE DOCDET.
    BUFFER-COPY T-DOCDET TO DOCDET.
END.

ASSIGN LC_Program = {&REPORT_LTR-PRL}
       LC_Title   = "Printing Letters "
       LC_RepName = "FD-2" 
       LC_Type    = {&REPORT-LETTER} + ":" + LC_RepName
       LC_Filter  = "DOCDET.DocType = '" + LC_Type + "'". 
IF GL_NetWork THEN DO: 
   RUN util\R-Print.w (LC_Program,         /* Library Name */
                       LC_RepName,         /* Report Name */
                       LC_Title,
                       "O",                /* Override Filter */
                       LC_Filter,          /* Filter */
                       "",                 /* Parameters */
                       0).                 /* #Copies */
                       
END.

/*
FOR EACH DOCDET WHERE DOCDET.DocType begins {&REPORT-LETTER}:
    RUN confirm_prt(DOCDET.Det_Section).
    IF RETURN-VALUE <> "" THEN NEXT.
    DELETE DOCDET.
END.
*/

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Print_letter MAIN-WIN 
PROCEDURE Print_letter :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME main-frame:
   ASSIGN LC_REP_NAME = Letters.Ltrtype + "/" + Letters.LtrRef.
   RUN {&PATH_LTR} (LC_REP_NAME).
   IF RETURN-VALUE <> "" THEN RETURN "".
END.
RETURN "".


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_All_Letters MAIN-WIN 
PROCEDURE PRT_All_Letters :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_REF      AS CHAR     NO-UNDO.

DEF VAR LC_LtrTyp  AS CHAR NO-UNDO.
DEF VAR LC_LtrRef  AS CHAR NO-UNDO. 
DEF VAR LC_REFCODE AS CHAR NO-UNDO.
DEF VAR LC_SERNO   AS CHAR NO-UNDO.
DEF VAR LC_Type    AS CHAR NO-UNDO.
DEF VAR LC_DELEM   AS CHAR NO-UNDO.

LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.

RUN Insur\LETTERS\Ltr-Rep.p (PC_REF).
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_REF,"/"))
       LC_LtrRef = substring(PC_REF, length(ENTRY(1,PC_REF,"/")) + 2).

FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp
                     and Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
IF NOT AVAILABLE LETTERS THEN DO:
    MESSAGE PC_REF " NOT avail ".
    RETURN "LETTER NOT FOUND:" + PC_REF.
END.

ASSIGN LC_Type    = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 

FOR EACH DOCDET WHERE DOCDET.DocType BEGINS LC_Type NO-LOCK:
    CREATE T-DOCDET.
    BUFFER-COPY DOCDET TO T-DOCDET. 
END.

RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRT_LETTER MAIN-WIN 
PROCEDURE PRT_LETTER :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

    DEF VAR PC_Label  AS CHAR NO-UNDO.
    DEF VAR PC_Title  AS CHAR NO-UNDO.
    DEF VAR PC_Format AS CHAR NO-UNDO.
    DEF VAR PC_Assist AS CHAR NO-UNDO.
    DEF VAR PC_Value  AS CHAR NO-UNDO.
    DEF VAR PL_Cancel AS LOG  NO-UNDO.
    DEF VAR LC_MSG    AS CHAR NO-UNDO.
    DEF VAR LD_PrDate AS DATE NO-UNDO.

    ASSIGN PC_Label  = "4"
           PC_Title  = "Printing Letters..."
           PC_Format = "All,Selection|A,S"
           PC_Assist = "Select Printing Mode..."
           PC_Value  = "S".
    RUN util\Inpradio.w ( PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
    IF PL_CANCEL THEN RETURN "ERROR".
    CASE PC_VALUE:
         WHEN "A" THEN DO:
               ASSIGN LC_MSG = "Processing All Letters... Please Wait!"
               MAIN-WIN = CURRENT-WINDOW:HANDLE.
               RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

               FOR EACH DOCDET WHERE DOCDET.DocType = {&REPORT-LETTER} :
                   DELETE DOCDET.
               END.
               FOR EACH t-DOCDET :
                   DELETE t-DOCDET.
               END.        
               FOR EACH Letters WHERE LETTERS.ltrType  = "FD"  
                                  AND Letters.LtrDate = LD_Date NO-LOCK:   
                   /*ASSIGN LD_PrDate = date(DQ-LOOKUP("TillDate", LETTERS.Details,"","=|")). */                      
                   ASSIGN LC_REP_NAME = LETTERS.Ltrtype + "/" + LETTERS.LtrRef.
                   IF LC_REP_NAME <> "" THEN do:
                      RUN PRT_All_LETTERS(LC_REP_NAME).
                      IF RETURN-VALUE <> "" THEN DO:
                         MESSAGE LETTERS.Product + "/" + STRING(LETTERS.Policy_No) + ": Printing Letter " + LC_REP_NAME +  " Did Not End Normaly".
                         NEXT.
                      END.
                   END.                               
               END.
               ASSIGN LC_MSG = ""
               MAIN-WIN = CURRENT-WINDOW:HANDLE.
               RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).
               RUN PrintAll.
               MESSAGE "Printing Ended".
         END.
         WHEN "S" THEN DO:                
                RUN Print_LETTER.
                IF RETURN-VALUE <> "" THEN do:
                    MESSAGE "Letter " + LC_REP_NAME + " Did Not End Normaly".
                    RETURN "error".
                END.
        END.
    END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
{incl\TM-IPUBt.i}
  
 
    ASSIGN B_Add:SENSITIVE    = NO
           B_Open:SENSITIVE   = NO
           B_Edit:SENSITIVE   = NO
           B_Delete:SENSITIVE = NO
           BN_PRT:SENSITIVE   = (AVAILABLE letters).
           
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

