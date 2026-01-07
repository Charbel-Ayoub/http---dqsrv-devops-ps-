&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-Letters NO-UNDO LIKE Letters.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\SOPLetters.w
      PURPOSE:  
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Raffi Kouzoudjian
      CREATED:  June 18 2006
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           T-Letters
&SCOPED-DEFINE MAIN-TABLE       T-Letters
&SCOPED-DEFINE MAIN-KEY         T-Letters.Pol_SerNo
&SCOPED-DEFINE MAIN-KEY1        T-Letters.ltrtype
&SCOPED-DEFINE MAIN-LOG         String(T-Letters.Pol_SerNo,">>>,>>>,>>9")
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, ~
                                EACH POLCOM OF T-Letters NO-LOCK , ~
                                EACH PRODUCT OF T-Letters NO-LOCK, ~
                                EACH CODES WHERE CODES.Tbl_Name = "_letters_type" ~
                                             AND CODES.CODE     = "SP" NO-LOCK, ~
                                EACH PERSONS WHERE persons.pin = polcom.pin
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     T-Letters.Policy_No 
&SCOPED-DEFINE MKL              T-Letters.Policy_No T-Letters.ltrtype T-Letters.LtrRef T-Letters.PRODUCT T-Letters.Pol_SerNo
&SCOPED-DEFINE M-DEL-MSG        "Letter: " + T-Letters.Ltrtype + "\" + T-Letters.LtrRef SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY1}:SENSITIVE = no 
&SCOPED-DEFINE M-NXT-P          T-Letters.Ltrtype
&SCOPED-DEFINE MANDATORY-LIST   T-Letters.Ltrtype T-Letters.Policy_No T-Letters.Pol_SerNo
&SCOPED-DEFINE PATH_LTR         Insur\LETTERS\OneLtr.p
&SCOPED-DEFINE PATH_SOP         Insur\LETTERS\ONE-SOP.P
                                              
{incl\TM-Init.i}
{thecompanyname.i}
{incl\DQ-LOOKUP.i}
{INCL\GETPROG.I}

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
       LI_ORD_MAIN           = 1                            
       LC_ORDLST_MAIN        = "Letter Type,1,Product,2".
      

DEF VAR LCB_AGC     AS CHAR   init "*"  NO-UNDO.
DEF VAR LC_REP_NAME AS CHAR             NO-UNDO.
DEF VAR Li_i        AS INT              NO-UNDO.
DEF VAR LI_Month    AS INT              NO-UNDO.
DEF VAR LD_Date     AS DATE             NO-UNDO.
DEF VAR LD_Ldate    AS DATE             NO-UNDO.
DEF VAR lc_Month    AS CHAR             NO-UNDO.
DEF VAR LL_CrtFlag  AS LOG  INIT TRUE   NO-UNDO.

DEF TEMP-TABLE T-DOCDET LIKE DOCDET
    FIELD T-FILTER AS CHAR
    FIELD T-LANG   AS CHAR.

DEF TEMP-TABLE T-alpDOCDET LIKE alpDOCDET.

{INSUR\prod\alp\transactions\ALPTRN.I "NEW"}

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
&Scoped-define INTERNAL-TABLES T-Letters POLCOM PRODUCT CODES PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
T-Letters.Ltrtype + "/" + entry(1,trim(T-Letters.LtrRef),"/") + "/" +   string(int(entry(2,T-Letters.LtrRef,"/"))) ~
CODES.Eng_Full T-Letters.LtrDate ~
IF (PERSONS.Gender = "F" and lookup(PERSONS.Marital,"2,4",",") > 0 and PERSONS.Maiden <> "") THEN PERSONS.FirstName + " " + PERSONS.Maiden + " " + PERSONS.Family ELSE PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family ~
TRIM(T-Letters.Product) + "/"  + TRIM(STRING(T-Letters.Policy_No)) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-Letters NO-LOCK, ~
      EACH POLCOM OF T-Letters NO-LOCK, ~
      EACH PRODUCT OF T-Letters NO-LOCK, ~
      EACH CODES WHERE codes.tbl_name = "_Letters_Type" ~
and codes.code = T-letters.ltrtype NO-LOCK, ~
      EACH PERSONS OF POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-Letters NO-LOCK, ~
      EACH POLCOM OF T-Letters NO-LOCK, ~
      EACH PRODUCT OF T-Letters NO-LOCK, ~
      EACH CODES WHERE codes.tbl_name = "_Letters_Type" ~
and codes.code = T-letters.ltrtype NO-LOCK, ~
      EACH PERSONS OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-Letters POLCOM PRODUCT CODES ~
PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-Letters
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW CODES
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_ORDER B_Reports B_HELP Btn_Done B_Open ~
B_Add B_Edit B_Delete LD_Year CB_Months Bn_Create Bn_PRT MAIN-BRW RECT-12 
&Scoped-Define DISPLAYED-OBJECTS ORDER-FILL LD_Year CB_Months 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL Letters.SentOn 
&Scoped-define List-2 Letters.Ltrtype Letters.Cor_Lang Letters.Details 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Create 
     LABEL "Create Letters" 
     SIZE 23.6 BY 1
     FONT 4.

DEFINE BUTTON Bn_PRT 
     LABEL "&Print Current Letter(s)" 
     SIZE 23.6 BY 1 TOOLTIP "Search in Down Payments file"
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

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 27 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE .8 BY .29
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 59.4 BY 1.48.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.2 BY 1.86.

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
      T-Letters, 
      POLCOM, 
      PRODUCT, 
      CODES, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-Letters.Ltrtype + "/" + entry(1,trim(T-Letters.LtrRef),"/") + "/" + 
 string(int(entry(2,T-Letters.LtrRef,"/"))) COLUMN-LABEL "Reference" FORMAT "x(20)":U
      CODES.Eng_Full COLUMN-LABEL "Description" FORMAT "X(40)":U
            WIDTH 26.4
      T-Letters.LtrDate FORMAT "99/99/9999":U
      IF (PERSONS.Gender = "F" and lookup(PERSONS.Marital,"2,4",",") > 0 and PERSONS.Maiden <> "") THEN PERSONS.FirstName + " " + PERSONS.Maiden + " " + PERSONS.Family ELSE PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family COLUMN-LABEL "Client Name" FORMAT "x(45)":U
            WIDTH 38.8
      TRIM(T-Letters.Product) + "/"  + TRIM(STRING(T-Letters.Policy_No)) COLUMN-LABEL "   Proposal~\Contract" FORMAT "x(17)":U
            WIDTH 21.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 126.2 BY 12.33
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
          SIZE 112.4 BY 6.19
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
         SIZE 127.2 BY 17.43
         FONT 8
         TITLE "Letters":L.

DEFINE FRAME MAIN-FRAME
     B_ORDER AT ROW 1.38 COL 105.2 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 110.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 116.4 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 122 HELP
          "Exit this Process"
     B_Open AT ROW 1.48 COL 4.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.48 COL 9.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.48 COL 15.4 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.48 COL 21 HELP
          "Delete Selected Record"
     ORDER-FILL AT ROW 1.95 COL 97.2 NO-LABEL
     LD_Year AT ROW 3.86 COL 7.8 COLON-ALIGNED
     CB_Months AT ROW 3.86 COL 25.6 COLON-ALIGNED
     Bn_Create AT ROW 3.86 COL 77.4 HELP
          "?"
     Bn_PRT AT ROW 3.86 COL 102.8 HELP
          "Letter Printing"
     MAIN-BRW AT ROW 5.29 COL 2 HELP
          "Select Letter"
     Letters.SentOn AT ROW 1.52 COL 2 NO-LABEL
           VIEW-AS TEXT 
          SIZE .8 BY .19
          FGCOLOR 8 FONT 4
     TOOLBAR-RECT AT ROW 1.19 COL 1.4
     RECT-12 AT ROW 1.38 COL 31.2
     "SP Letters With Anniversary in the Selected Month" VIEW-AS TEXT
          SIZE 58.2 BY 1.19 AT ROW 1.52 COL 32
          FGCOLOR 1 FONT 6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127.6 BY 17.52
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-Letters T "?" NO-UNDO ims Letters
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Statement Of Account Letters"
         COLUMN             = 17.4
         ROW                = 9.38
         HEIGHT             = 17.52
         WIDTH              = 127.6
         MAX-HEIGHT         = 32.86
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 32.86
         VIRTUAL-WIDTH      = 204.8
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
/* BROWSE-TAB MAIN-BRW Bn_PRT MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "LETTERS-MAIN".

ASSIGN 
       MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME         = 0.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN Letters.SentOn IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1 EXP-LABEL                             */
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
     _TblList          = "Temp-Tables.T-Letters,ims.POLCOM OF Temp-Tables.T-Letters,ims.PRODUCT OF Temp-Tables.T-Letters,ims.CODES WHERE Temp-Tables.T-Letters ...,ims.PERSONS OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _JoinCode[4]      = "codes.tbl_name = ""_Letters_Type""
and codes.code = T-letters.ltrtype"
     _FldNameList[1]   > "_<CALC>"
"T-Letters.Ltrtype + ""/"" + entry(1,trim(T-Letters.LtrRef),""/"") + ""/"" + 
 string(int(entry(2,T-Letters.LtrRef,""/"")))" "Reference" "x(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Description" ? "character" ? ? ? ? ? ? no ? no no "26.4" yes no no "U" "" ""
     _FldNameList[3]   = Temp-Tables.T-Letters.LtrDate
     _FldNameList[4]   > "_<CALC>"
"IF (PERSONS.Gender = ""F"" and lookup(PERSONS.Marital,""2,4"","","") > 0 and PERSONS.Maiden <> """") THEN PERSONS.FirstName + "" "" + PERSONS.Maiden + "" "" + PERSONS.Family ELSE PERSONS.FirstName + "" "" + PERSONS.Father + "" "" + PERSONS.Family" "Client Name" "x(45)" ? ? ? ? ? ? ? no ? no no "38.8" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"TRIM(T-Letters.Product) + ""/""  + TRIM(STRING(T-Letters.Policy_No))" "   Proposal\Contract" "x(17)" ? ? ? ? ? ? ? no ? no no "21.2" yes no no "U" "" ""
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
ON CHOOSE OF Bn_Create IN FRAME MAIN-FRAME /* Create Letters */
DO:
  IF LI_Month = 0 THEN DO:
      MESSAGE "Choose a month in order to Create Letter(s)".        
  END.
  ELSE DO:
      ASSIGN LC_MSG = "Creating Letters... Please Wait!"
         MAIN-WIN = CURRENT-WINDOW:HANDLE.
      RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

      RUN create-letter("SP").
    
      ASSIGN LC_MSG = ""
      MAIN-WIN = CURRENT-WINDOW:HANDLE.
      RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).
   
  END.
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
ON CHOOSE OF Bn_PRT IN FRAME MAIN-FRAME /* Print Current Letter(s) */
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


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-WIN
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME /* Month */
DO: 
  Assign CB_Months
         LC_Month  = CB_Months
         LI_Month  = SELF:LOOKUP(LC_Month).
  RUN Main_Proc.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Year MAIN-WIN
ON LEAVE OF LD_Year IN FRAME MAIN-FRAME /* Year */
DO:
   ASSIGN {&Self-name}.
   RUN Main_Proc.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-PAGE-DOWN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RETURN NO-APPLY.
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
    
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library   */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library   */

{INSUR\PROD\ALP\RENEWAL\SOPletters.msc}          /* SOPletters SPECIAL Code         */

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
RETURN "".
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

DEF VAR LC_LtrRef       AS CHAR  NO-UNDO.
DEF VAR LC_TmpLtrRef    AS CHAR  NO-UNDO.
DEF VAR LC_LtrTyp       AS CHAR  NO-UNDO.
DEF VAR LC_detail       AS CHAR  NO-UNDO.
DEF VAR LC_PRD          AS CHAR  NO-UNDO.
DEF VAR LI_SEQ          AS INT   NO-UNDO.
DEF VAR LC_SPType       AS CHAR  NO-UNDO.
DEF VAR li_time         AS INT   NO-UNDO.
DEF VAR ld_prvAnv       AS DATE  NO-UNDO.
DEF VAR licntr          AS INT   NO-UNDO.
DEF VAR LC_Status       AS CHAR  NO-UNDO.
DEF VAR LI_I            AS INT   NO-UNDO.
DEF VAR LC_LetterDate   AS CHAR  NO-UNDO.
DEF VAR LC_TempStatus   AS CHAR  NO-UNDO.
DEF VAR LC_TempNxtPrm   AS CHAR  NO-UNDO.
DEF VAR LC_SOP          AS CHAR  NO-UNDO.

DEF VAR LC_ACCKEY       AS CHAR NO-UNDO. 
DEF VAR LD_DATE         AS DATE NO-UNDO.
DEF VAR LC_type         AS CHAR NO-UNDO.
DEF VAR LD_SOP          AS DEC  NO-UNDO.
DEF VAR LD_CASHVALUE    AS DEC  NO-UNDO.
DEF VAR LD_AVAILABLE    AS DEC  NO-UNDO. 
DEF VAR LD_DATE2        AS DATE NO-UNDO.
DEF VAR ld_lastday      AS INT NO-UNDO.

ASSIGN  li_time = TIME.
DEF VAR i AS INTEGER NO-UNDO.
ASSIGN LC_Status = "I,A". 

DO WITH FRAME MAIN-FRAME:
    DO LI_I = 1 TO NUM-ENTRIES(LC_Status) :
        ASSIGN LC_TempStatus = ENTRY(LI_I,LC_Status).

        FOR EACH product WHERE PRODUCT.ALProduct NO-LOCK,
            EACH Polcom  WHERE polcom.rec_type    = "1"
                           AND Polcom.Product     = product.product 
                           AND Polcom.STATUS_code = LC_TempStatus NO-LOCK,
            EACH smaalp OF polcom NO-LOCK:
              
            IF LOOKUP("ANV-LTR", PRODUCT.ProductScope) = 0 THEN NEXT.
            
            /*R.S*/
            ASSIGN LC_SOP  = DQ-lookup("SOP", SMAALP.DATA_LOC  , "yes" , "=|").
            IF LC_SOP = "NO" THEN NEXT.
            
            /* i =  i + 1.
             IF i < 10 THEN MESSAGE "000-".*/
            /* calculating the PREVIOUS ANNIVERSARY for the policyholder */

            ASSIGN ld_prvAnv  = polcom.Expiry
                   licntr     = 0.
            REPEAT WHILE ld_prvAnv >= polcom.Next_Premium: 
                ASSIGN ld_prvAnv = polcom.Expiry
                       licntr    = licntr + 1.
                RUN lib\SubMth.p (INPUT-OUTPUT ld_prvAnv, (licntr * 12)).
            END.

            ASSIGN LC_ACCKEY = TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/"
                   LD_DATE   = DATE ("1" + "/" + STRING(MONTH(LD_LDate)) + "/" + STRING(YEAR(LD_LDate))) /*POLCOM.NEXT_Premium*/
                   LC_type   = "4".

            RUN lib\LastDay.p(INPUT LD_DATE, OUTPUT ld_lastday).
            ASSIGN LD_DATE2 = DATE (STRING(ld_lastday) + "/" + STRING(MONTH(LD_DATE)) + "/" + STRING(YEAR(LD_DATE))).

            
            IF (ld_prvAnv >= LD_Date) AND (ld_prvAnv <= LD_LDate) THEN DO:
                RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRD, OUTPUT LI_SEQ).
                IF RETURN-VALUE <> "" THEN UNDO ,RETURN "Could not find U/W Strategy".
                RUN INSUR\PROD\ALPGETSTR.P (LC_PRD,LI_SEQ,"UnitLnkPlan",POLCOM.cur_code,output LC_work).
                ASSIGN LC_SPType = (IF LC_WORK = "yes" THEN "Linked" ELSE "NotLinked" ).
               
                ASSIGN LC_LtrTyp = "SP"
                       LC_detail = "SP-TYPE=" + LC_SPType + "|SP-DATE=" + STRING(ld_prvAnv ,"99/99/9999").

                /* checking if in the LETTERS table the letter is already created for that policyholder */
                /* if not found we create a new letter for that policy and after creating we assign the */
                /* last day of that date to LETTERS.LtrDAte field */
                FIND FIRST Letters WHERE LETTERS.ltrtype      = pc_type                            
                                     AND LETTERS.LtrDate      >= LD_Date /*beginning of month*/
                                     AND LETTERS.LtrDate      <= LD_DATE2 /*ending of month month*/
                                     AND LETTERS.Policy_No    = Polcom.Policy_No
                                     AND INDEX(Letters.Details,"aniversary") > 0 NO-LOCK NO-ERROR.

                IF NOT AVAIL(Letters) THEN DO:
                    RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY, LC_type, ld_prvAnv /*ld_date*/ , OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).
                    IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.

                    IF LD_CASHVALUE > 0 THEN DO:
                        ASSIGN LC_detail =  LC_detail + "|SP-SOP=" + STRING(LD_SOP,"->>>,>>>,>>>,>>9.99")
                                                      + "|SP-CASH=" + STRING(LD_CASHVALUE,"->>>,>>>,>>>,>>9.99").

                        RUN insur\prod\alp\transactions\Pre-Genltr.p(POLCOM.POL_SERNO,LC_LtrTyp, TODAY /*Ld_date for req 9089*/ ,INPUT-OUTPUT LC_detail).
                        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                        RUN insur\letters\CreateLetter.p(LC_LtrTyp,BUFFER POLCOM, LC_detail,YES,OUTPUT LC_LtrRef).
                        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

                        ASSIGN LC_TmpLtrRef =  entry(2,LC_LtrRef,"/") + "/" + entry(3,LC_LtrRef,"/").
                        FIND Letters WHERE LETTERS.ltrtype   = pc_type 
                                       AND LETTERS.LtrRef    = LC_TmpLtrRef EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

                        IF AVAIL(LETTERS) THEN DO:                                                                         
                            ASSIGN LETTERS.LtrDate = IF ( MONTH(LD_Date) = MONTH(TODAY) AND YEAR(LD_Date) = YEAR(TODAY))  THEN TODAY ELSE  LD_Date /*LD_Date*/ /*R.S req */
                                   Letters.Details = Letters.Details + "|" + "aniversary= " + STRING(MONTH(LD_LDate)) + "-" + string(YEAR(LD_LDate)) 
                                   LETTERS.COR_LANG = IF LC_SPType <> "Linked" THEN "2" ELSE "0". /* R.k to be changed 24 jan 2007 *//*LETTERS.COR_LANG.*/ /*R.S if not unit link then arabic*/                           
                        END.
                    END.
                END.
            END.
        END.
    END.
    MESSAGE "Normal end of process!".
    IF gl_develop THEN MESSAGE string(TIME - li_time,"HH:MM:SS").
    RUN UPDATE_Aniv.
    RUN Open_Query.
    RUN UPDATE_buttons.
    APPLY "VALUE-CHANGED" TO MAIN-BRW.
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
  DISPLAY ORDER-FILL LD_Year CB_Months 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_ORDER B_Reports B_HELP Btn_Done B_Open B_Add B_Edit B_Delete LD_Year 
         CB_Months Bn_Create Bn_PRT MAIN-BRW RECT-12 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Temp MAIN-WIN 
PROCEDURE Fill_Temp :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_ANIV AS CHAR INIT "" NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    FOR EACH T-LETTERS:
        DELETE T-LETTERS.
    END.
    
    FOR EACH LETTERS WHERE LETTERS.ltrtype = "SP" 
                       AND LETTERS.LTRREF BEGINS STRING(LD_year)
                       AND (MONTH(LETTERS.LtrDate)= LI_Month)
                       AND (YEAR(LETTERS.LtrDate) = LD_year) NO-LOCK:
                                                                            
        ASSIGN LC_ANIV  = DQ-lookup("aniversary",Letters.Details,"X","=|").
        
        IF LC_ANIV <> "X" THEN DO: /* should be LC_ANIV <> "X" */
            CREATE T-LETTERS.
            BUFFER-COPY LETTERS TO T-LETTERS. 
                          
            RELEASE T-LETTERS.
        END.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWin MAIN-WIN 
PROCEDURE InitializeWin :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_RNW_Month AS INT INIT 1 NO-UNDO.
DEF VAR LC_Months AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:

    FIND CODES WHERE CODES.Tbl_Name = "_Semaphores"
                 AND CODES.CODE     = "ANV-LETTERS" NO-LOCK NO-ERROR.
    IF AVAIL(CODES) THEN DO:
       LI_RNW_Month = INT(entry(1,CODES.Eng_Full,"/")) + 1.
    END.
    ASSIGN LC_Months  = {incl\Months.i}
           CB_Months:LIST-ITEMS = LC_Months
           CB_Months:SCREEN-VALUE = CB_Months:ENTRY(LI_RNW_Month)
           CB_Months           
           LD_Ldate = 01/01/1900.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Main_Proc MAIN-WIN 
PROCEDURE Main_Proc :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   RUN FILL_Temp.
   RUN validation.
   RUN OPEN_query.
   RUN UPDATE_buttons.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    INCL\VOID.i
  {incl\TM-IPOQr.i}
&UNDEFINE MAIN-OTHER-INDEXES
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
                     AND Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
IF NOT AVAILABLE LETTERS THEN DO:
    MESSAGE PC_REF " NOT avail ".
    RETURN "LETTER NOT FOUND:" + PC_REF.
END.

ASSIGN LC_Type = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 
FOR EACH DOCDET WHERE DOCDET.DocType = LC_Type NO-LOCK: 
    CREATE T-DOCDET.
    BUFFER-COPY DOCDET TO T-DOCDET. 
    FOR EACH alpDOCDET WHERE alpDOCDET.alpDocType    = DOCDET.DocType
                        AND alpdocdet.alppol_serno   = DOCDET.pol_serno
                        AND alpDOCDET.alpSub_SerNo   = DOCDET.Sub_SerNo   
                        /*AND alpdocdet.alpDet_Section = DOCDET.Det_Section*/  NO-LOCK: 
        CREATE T-alpDOCDET.
        BUFFER-COPY alpDOCDET TO T-alpDOCDET. 
    END.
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

DEF VAR li_time       AS INT  NO-UNDO.
DEF VAR LC_Program    AS CHAR NO-UNDO.
DEF VAR LC_Title      AS CHAR NO-UNDO.
DEF VAR LC_Filter     AS CHAR NO-UNDO.
DEF VAR LC_RepName    AS CHAR NO-UNDO.
DEF var lc_rplist     AS CHAR NO-UNDO.
DEF VAR LI_i          AS INT  NO-UNDO.
DEF VAR LC_aniversary AS CHAR NO-UNDO.
DEF VAR PC_Label      AS CHAR NO-UNDO.
DEF VAR PC_Title      AS CHAR NO-UNDO.
DEF VAR PC_Format     AS CHAR NO-UNDO.
DEF VAR PC_Assist     AS CHAR NO-UNDO.
DEF VAR PC_Value      AS CHAR NO-UNDO.
DEF VAR PL_Cancel     AS LOG  NO-UNDO.
DEF VAR LC_Selection  AS CHAR NO-UNDO.


DEF VAR i             AS INT NO-UNDO.

IF gl_develop THEN DO:
    ASSIGN  PC_Label  = "4"
            PC_Title  = "Printing Letters..."
            PC_Format = "Print Selected,Print All|S,A"
            PC_Assist = "Select Printing Mode...".
    RUN util\Inpradio.w ( PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
    IF PL_CANCEL THEN RETURN "ERROR".
    CASE PC_VALUE:
        WHEN "A" THEN DO:
            ASSIGN LC_Selection = "ALL".
        END.
        WHEN "S" THEN DO:
            ASSIGN LC_Selection = "Selected".
        END.
    END.
END.
ELSE ASSIGN PC_VALUE = "A"
            LC_Selection = "ALL".

    ASSIGN  li_time = TIME.    
    /* Initializing the DOCDET emptying them */ 
    FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER} :
        DELETE DOCDET.
    END.
    FOR EACH ALPDOCDET WHERE ALPDOCDET.ALPDocType BEGINS {&REPORT-LETTER} :
        DELETE ALPDOCDET.
    END.
    FOR EACH t-DOCDET :
        DELETE t-DOCDET.
    END.
    FOR EACH t-ALPDOCDET :
        DELETE t-ALPDOCDET.
    END.
    /* Using Letters which is filled in the procedure CREATE-LETTERS 
       in order to make the search accroding to the index */ 
    IF LC_Selection = "Selected" THEN DO:
       ASSIGN LC_REP_NAME = T-Letters.Ltrtype + "/" + T-Letters.LtrRef.
       RUN Insur\LETTERS\OneLtr.p (LC_REP_NAME).
       IF RETURN-VALUE <> "" THEN DO:
           MESSAGE "Insur\LETTERS\OneLtr.p" LC_REP_NAME RETURN-VALUE.
           RETURN "".
       END.
       IF LETTERS.STATUS_CODE = "W" THEN DO:
           LL_Work = no.
           MESSAGE "Sure your Printing Ended Normaly?"
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm..."
            UPDATE LL_Work.
           IF NOT LL_Work THEN RETURN "".
           RUN INSUR\LETTERS\FlagLetter.p(LC_REP_NAME,"P","").
           IF RETURN-VALUE <> "" THEN DO:
              MESSAGE "Could not Update Letter".
           END.
           APPLY "VALUE-CHANGED" TO MAIN-BRW.
       END.
    END.
    ELSE DO:
        ASSIGN LC_MSG = "Processing All Letters... Please Wait!"
        MAIN-WIN = CURRENT-WINDOW:HANDLE.
        RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

        FOR EACH letters WHERE LETTERS.ltrtype = "SP" 
                           AND LETTERS.LTRREF BEGINS string(LD_YEAR)  
                           AND(MONTH(LETTERS.LtrDate)= LI_Month)       
                           AND(YEAR(LETTERS.LtrDate) = LD_year) 
            /*AND LETTERS.PRODUCT = "KUP"*/
                           /*AND letters.Cor_Lang = "2"*/ NO-LOCK:
            ASSIGN LC_aniversary = DQ-LOOKUP("aniversary",LETTERS.DETAILS,"X","=|").
            IF LC_aniversary = "X" THEN NEXT.
            i = i + 1.
            /**IF i = 6 THEN LEAVE.*/
            ASSIGN LC_REP_NAME = LETTERS.Ltrtype + "/" + LETTERS.LtrRef.
            IF LC_REP_NAME <> "" THEN do:
               RUN PRT_All_LETTERS(LC_REP_NAME).
               IF RETURN-VALUE <> "" THEN DO:
                  MESSAGE LETTERS.Product + "/" + STRING(LETTERS.Policy_No) + ": Printing Letter " + LC_REP_NAME +  " Did Not End Normaly".
                  NEXT.
               END.
                FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER} :
                  DELETE DOCDET.
                END.
            END.
        END.        
             
        FOR EACH T-DOCDET NO-LOCK:
           CREATE DOCDET.
           BUFFER-COPY T-DOCDET TO DOCDET.
        END.
    
        FOR EACH ALPDOCDET WHERE ALPDOCDET.ALPDocType BEGINS {&REPORT-LETTER} :
          DELETE ALPDOCDET.
        END.
        FOR EACH T-ALPDOCDET NO-LOCK:
           CREATE ALPDOCDET.
           BUFFER-COPY T-ALPDOCDET TO ALPDOCDET.
        END.
    
        FOR EACH DOCDET WHERE DOCDET.DocType BEGINS {&REPORT-LETTER} NO-LOCK
        BREAK BY DOCDET.DocType:
           IF FIRST-OF(DOCDET.DocType) THEN DO:
               lc_rplist = lc_rplist + "," + DOCDET.DocType.
           END.
        END.
        lc_rplist = SUBSTR(lc_rplist,2).
    
        DO LI_i = 1 to NUM-ENTRIES(lc_rplist):
               LC_WORK = ENTRY(LI_I,lc_rplist).
               MESSAGE "Printing Letters of Type " ENTRY(2,LC_WORK,":") "..."
                   VIEW-AS ALERT-BOX INFORMATION .
    
               ASSIGN LC_Program = {&REPORT_LTR-PRL}
                      LC_Title   = "Printing Letters " + ENTRY(2,LC_WORK,":")
                      LC_Filter  = "DOCDET.DocType = '" + LC_WORK + "'"
                      LC_RepName =  ENTRY(2,LC_WORK,":") . 
               IF GL_NetWork THEN DO: 
                  RUN util\R-Print.w (LC_Program,         /* Library Name */
                                      LC_RepName,         /* Report Name */
                                      LC_Title,
                                      "O",                /* Override Filter */
                                      LC_Filter,          /* Filter */
                                      "",                 /* Parameters */
                                      0).                 /* #Copies */
               END.
        END.
    
        FOR EACH DOCDET WHERE DOCDET.DocType BEGINS "ALP-L" + GC_STATION:
           RUN confirm_prt(DOCDET.Det_Section).
           IF RETURN-VALUE <> "" THEN NEXT.
           DELETE DOCDET.
        END.

        ASSIGN LC_MSG = ""
        MAIN-WIN = CURRENT-WINDOW:HANDLE.
        RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).
    END.
        
    MESSAGE "Printing Ended".    
END.

IF gl_develop THEN MESSAGE string(TIME - li_time,"HH:MM:SS").

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPDATE_Aniv MAIN-WIN 
PROCEDURE UPDATE_Aniv :
/*------------------------------------------------------------------------------
  Purpose: to update the semaphore of anv-letter to the current month    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 FIND codes WHERE CODES.Tbl_Name = "_Semaphores"
                AND CODES.CODE     = "ANV-LETTERS" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

   IF AVAIL(CODES) THEN DO:
        CODES.Eng_Full = STRING(MONTH(ld_date),"99") + "/" + STRING(YEAR(ld_date),"9999") .
   END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
{incl\TM-IPUBt.i} 
DO WITH FRAME Main-frame:
    
    ASSIGN  B_Add:SENSITIVE    = NO
            B_Open:SENSITIVE   = NO
            B_Edit:SENSITIVE   = NO
            B_Delete:SENSITIVE = NO
            BN_PRT:SENSITIVE   = NO.

    FIND FIRST Letters WHERE letters.ltrtype = "SP"
                         AND LETTERS.LTRREF BEGINS STRING(LD_year)
                         AND(MONTH(LETTERS.LtrDate)= LI_Month)
                         AND(YEAR(LETTERS.LtrDate) = LD_year) NO-LOCK NO-ERROR.
    IF AVAIL Letters THEN DO:
       FIND FIRST t-letters WHERE t-letters.ltrtype = "SP" NO-LOCK NO-ERROR.
       IF AVAIL(T-letters) THEN ASSIGN BN_PRT:SENSITIVE = YES.
    END.
    
    FIND codes WHERE CODES.Tbl_Name = "_Semaphores"
                 AND CODES.CODE     = "ANV-LETTERS" NO-LOCK NO-ERROR.
    IF AVAIL(CODES) THEN DO:
       IF (entry(1,CODES.Eng_Full,"/")) = STRING(MONTH(ld_date),"99")  AND (entry(2,CODES.Eng_Full,"/")) = STRING(YEAR(ld_date),"9999")
           THEN ASSIGN Bn_Create:SENSITIVE = FALSE.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE validation MAIN-WIN 
PROCEDURE validation :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

DEF VAR LD_TempDate  AS DATE  NO-UNDO.
DEF VAR LC_Flag      AS CHAR  NO-UNDO.
DEF VAR LC_LastDay   AS CHAR  NO-UNDO.
DEF VAR LD_Temp      AS DATE  NO-UNDO.
DEF VAR LI_year      AS INT   NO-UNDO.
DEF VAR LI_M         AS INT   NO-UNDO.
DEF VAR LC_WORK      AS CHAR  NO-UNDO.

   ASSIGN LL_CrtFlag = TRUE
          Bn_Create:SENSITIVE = FALSE.

   /*******************************************************************/
   /* Searching for ANV-LETTERS and comparing its value with the date */
   /* that user chose                                                 */
   /*******************************************************************/
   FIND codes WHERE CODES.Tbl_Name = "_Semaphores"
                AND CODES.CODE     = "ANV-LETTERS" NO-LOCK NO-ERROR.
   IF AVAIL(CODES) THEN DO:
       ASSIGN LD_TempDate  = DATE(INT(ENTRY(1,CODES.Eng_Full,"/")),01,INT(ENTRY(2,CODES.Eng_Full,"/")))
              LD_Temp      = DATE(LI_Month,01,LD_Year).
       IF LD_TempDate > LD_Temp THEN ASSIGN LL_CrtFlag = FALSE
                                            Bn_Create:SENSITIVE = LL_CrtFlag. 
   END.
   ELSE DO:
       ASSIGN LL_CrtFlag = FALSE
              Bn_Create:SENSITIVE = LL_CrtFlag.      
   END.
   /*******************************************************************/
   IF LL_CrtFlag = FALSE THEN LEAVE.

   /******************************************************************/
   /* Searching for ALP-RNW and comparing its value with the date    */
   /* that user chose                                                */
   /******************************************************************/
   FIND CODES WHERE CODES.Tbl_Name = "_Semaphores"
                AND Codes.CODE     = "ALP-RNW" NO-LOCK NO-ERROR.
   IF AVAIL(CODES) THEN DO:
      ASSIGN LD_TempDate  = DATE(INT(ENTRY(1,CODES.Eng_Full,"/")),01,INT(ENTRY(2,CODES.Eng_Full,"/")))
             LD_Temp      = DATE(LI_Month,01,LD_Year).
      IF LD_TempDate < LD_Temp THEN ASSIGN LL_CrtFlag = FALSE
                                           Bn_Create:SENSITIVE = LL_CrtFlag.
      ELSE ASSIGN LC_Flag = ENTRY(2,CODES.Frn_Full).
   END.
   ELSE ASSIGN LL_CrtFlag = FALSE
               Bn_Create:SENSITIVE = LL_CrtFlag.
   /************************************************************************/

   IF LL_CrtFlag = FALSE THEN LEAVE.
   ASSIGN LI_year = LD_Year /*int(entry(2,LC_TempDate,"/"))*/
          LI_M    = li_month. /*int(entry(1,LC_TempDate,"/")).*/
   IF LC_Flag <> "Done" THEN DO:
       IF LI_M = 1 THEN DO:
           ASSIGN LI_M = 12
                  LI_year = LI_year - 1.
       END.
       ELSE LI_M = LI_M - 1. 
   END.
   LC_WORK = string(LI_M,"99") + "/" + string(LI_year,"9999").
   /*
   IF (LI_M < 10) THEN ASSIGN LC_Temp = "0" + string(LI_M) + "/" + string(LI_year).
   ELSE ASSIGN LC_Temp = string(LI_M) + "/" + string(LI_year).*/

   ASSIGN LD_Date = date("01" + "/" + LC_WORK).
   RUN lib\LastDay.p (INPUT LD_Date,OUTPUT LC_lastday).

   ASSIGN LD_Ldate = date(LC_lastday + "/" + LC_WORK). 
/*MESSAGE "LC_WORK: " LC_WORK SKIP "LD_Ldate: " LD_Ldate.*/
   ASSIGN Bn_Create:SENSITIVE = TRUE.

END. 
 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

