&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE t-alp NO-UNDO LIKE ims.ALPARAMS.
DEFINE TEMP-TABLE T-STR NO-UNDO LIKE ims.ALPSTR
       FIELD VARdESC AS CHAR
       FIELD PRDVALUE AS CHAR
       FIELD PRFVALUE AS CHAR
       INDEX PRIMARY TABLEKEY TABLEVALUE PARAMKEY.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\prod\ALPDSTR.w
      PURPOSE:  System Parameters
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil Salloum
      CREATED:  October 1st, 1995
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ALPderog
&SCOPED-DEFINE MAIN-TABLE       codes
&SCOPED-DEFINE MAIN-KEY         LC_PROFIL
&SCOPED-DEFINE MAIN-LOG         "Derogation: " + codes.code
&SCOPED-DEFINE MAIN-WHERE       WHERE Codes.Tbl_name = LC_TBLNAME and Codes.code begins lc_derog
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     true
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE MKL              LC_PROFIL
&SCOPED-DEFINE MKOFF            LC_PROFIL:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         LC_PROFIL
&SCOPED-DEFINE M-NXT-P          codes.Eng_full
&SCOPED-DEFINE M-DEL-MSG        {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"
/*&SCOPED-DEFINE MAIN-VALIDATE  */
&SCOPED-DEFINE MANDATORY-LIST     codes.Eng_full

/*&SCOPED-DEFINE CALCULATOR-LIST */
/* &SCOPED-DEFINE CALENDAR-LIST     */
&SCOPED-DEFINE CAPS-LIST      LC_PROFIL
&SCOPED-DEFINE RETURN-LIST    CODES.code_status
&SCOPED-DEFINE widg-entry     B_Open,B_Add,B_Edit,B_Delete,B_ORDER,B_Reports,B_HELP,MAIN-BRW
/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT           PARAMETER  P_Action      AS CHAR  NO-UNDO.
DEF INPUT           PARAMETER  pc_prod       as char  no-undo.
DEF INPUT           PARAMETER  pi_serno      as int   no-undo.
DEF INPUT-output    PARAMETER  pc_profil     as char  no-undo.
&ELSE
DEF VAR P_Action    AS CHAR   INIT "Edit"  NO-UNDO.
DEF var  pc_prod       as char  init "VUP" no-undo.
DEF var  pi_serno      as int   no-undo.
DEF var  pc_profil     as char  init "" no-undo.

FIND last POLCOM WHERE POLCOM.PRODUCT = "VUP" NO-LOCK NO-ERROR.
IF AVAILABLE POLCOM THEN assign pi_serno = POLCOM.POL_SERNO
                                pc_profil = "VIP".

&ENDIF

{incl\TM-Init.i}
{incl\DQ-LOOKUP.i}
/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                    /* B_ORDER Disabled */
       LC_ORDLST_MAIN        = ",1".


def var LC_TBLNAME  AS CHAR   INIT "_DEROGATION" NO-UNDO.

def var lc_derog  as char no-undo.

DEF VAR LL_CHANGES AS LOG NO-UNDO.
DEF VAR LL_NEW     AS LOG NO-UNDO.
DEF VAR LR_RECID AS RECID NO-UNDO.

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
&Scoped-define INTERNAL-TABLES ims.CODES T-STR t-alp

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
IF (NUM-ENTRIES(CODE,"/") > 1) THEN (ENTRY(2,CODE,"/")) ELSE ("") ~
ims.CODES.Eng_Full ims.CODES.Code_Status 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.CODES NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.CODES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.CODES


/* Definitions for BROWSE str-brw                                       */
&Scoped-define FIELDS-IN-QUERY-str-brw ~
IF (T-STR.DEPLPARAM) THEN (" x") ELSE ("") ~
(IF (t-str.VarValue = t-str.prfValue) THEN (" ") ELSE (" x")) T-STR.VARDESC ~
IF (t-alp.ValuesList = "DEFINED" AND t-str.VarValue <> "") THEN ("Defined") ELSE (t-str.VarValue) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-str-brw 
&Scoped-define QUERY-STRING-str-brw FOR EACH T-STR ~
      WHERE T-STR.VarHidden = NO NO-LOCK, ~
      EACH t-alp OF T-STR NO-LOCK
&Scoped-define OPEN-QUERY-str-brw OPEN QUERY str-brw FOR EACH T-STR ~
      WHERE T-STR.VarHidden = NO NO-LOCK, ~
      EACH t-alp OF T-STR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-str-brw T-STR t-alp
&Scoped-define FIRST-TABLE-IN-QUERY-str-brw T-STR
&Scoped-define SECOND-TABLE-IN-QUERY-str-brw t-alp


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-str-brw}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW str-brw STRHELP 
&Scoped-Define DISPLAYED-OBJECTS LC_Product STRHELP 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL LC_Product 
&Scoped-define List-2 ims.CODES.Eng_Full ims.CODES.Code_Status 
&Scoped-define List-5 Bn_Save Bn_Refresh 
&Scoped-define List-6 B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP ~
Btn_Done MAIN-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Refresh 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "&Restore Strategy":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "&Save Strategy":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE STRHELP AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 86.8 BY 3.76
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.2 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 30.2 BY 1.24
     BGCOLOR 5 FGCOLOR 15 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 86.6 BY 1.76.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "gui/pvfirst":U
     IMAGE-DOWN FILE "gui/pvfirstd":U
     IMAGE-INSENSITIVE FILE "gui/pvfirstx":U
     LABEL "First":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "gui/pvlast":U
     IMAGE-DOWN FILE "gui/pvlastd":U
     IMAGE-INSENSITIVE FILE "gui/pvlastx":U
     LABEL "Last":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "gui/pvforw":U
     IMAGE-DOWN FILE "gui/pvforwd":U
     IMAGE-INSENSITIVE FILE "gui/pvforwx":U
     LABEL "Next":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "gui/pvback":U
     IMAGE-DOWN FILE "gui/pvbackd":U
     IMAGE-INSENSITIVE FILE "gui/pvbackx":U
     LABEL "Previous":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     FONT 4.

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "gui/pvmark":U
     IMAGE-DOWN FILE "gui/pvmarkd":U
     IMAGE-INSENSITIVE FILE "gui/pvmark":U
     LABEL "Help":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.24
     FONT 4.

DEFINE VARIABLE LC_PROFIL AS CHARACTER FORMAT "X(4)" 
     LABEL "Code" 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1.1
     BGCOLOR 15 FGCOLOR 4 .

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.2 BY 1.67.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     FONT 4.

DEFINE BUTTON B_Help_ORDER DEFAULT 
     LABEL "Help":L 
     SIZE 8.4 BY 1.24
     FONT 4.

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.24
     FONT 4.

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
     SIZE 56 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ims.CODES SCROLLING.

DEFINE QUERY str-brw FOR 
      T-STR, 
      t-alp SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      IF (NUM-ENTRIES(CODE,"/") > 1) THEN (ENTRY(2,CODE,"/")) ELSE ("") COLUMN-LABEL "Code" FORMAT "x(15)":U
            COLUMN-FONT 4
      ims.CODES.Eng_Full COLUMN-LABEL "Description" FORMAT "X(57)":U
            COLUMN-FONT 4
      ims.CODES.Code_Status FORMAT "yes/no":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 86.6 BY 5.43
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE str-brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS str-brw MAIN-WIN _STRUCTURED
  QUERY str-brw NO-LOCK DISPLAY
      IF (T-STR.DEPLPARAM) THEN (" x") ELSE ("") COLUMN-LABEL "New" FORMAT "xxx":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 8
      (IF (t-str.VarValue = t-str.prfValue) THEN (" ") ELSE (" x")) COLUMN-LABEL "Chg" FORMAT "xxx":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 8
      T-STR.VARDESC COLUMN-LABEL "Parameter" FORMAT "x(50)":U
      IF (t-alp.ValuesList = "DEFINED" AND t-str.VarValue <> "") THEN ("Defined") ELSE (t-str.VarValue) COLUMN-LABEL "Value" FORMAT "x(20)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 86.6 BY 10.71
         FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_PROFIL AT ROW 2.19 COL 14.8 COLON-ALIGNED HELP
          "Code Value" DEBLANK  AUTO-RETURN 
     ims.CODES.Eng_Full AT ROW 3.52 COL 14.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Derogation"
          VIEW-AS FILL-IN 
          SIZE 59.8 BY 1.1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.CODES.Code_Status AT ROW 4.91 COL 16.8
          VIEW-AS TOGGLE-BOX
          SIZE 11.8 BY .86
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 8.19 COL 3.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 8.19 COL 17.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 8.24 COL 40.6
     BN_Prev_Main AT ROW 8.24 COL 47.2
     BN_Next_Main AT ROW 8.24 COL 53.8
     BN_Last_Main AT ROW 8.24 COL 60.2
     B_HELP_MAIN AT ROW 8.24 COL 67.2 HELP
          "Help"
     RECT-8 AT ROW 7.95 COL 1.6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 80 BY 9.52
         FONT 8.

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 19.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 54 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 13.4 ROW 1.52
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 14.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 64 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 70.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 76 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 81.8 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.57 COL 57.6 NO-LABEL
     Bn_Save AT ROW 3.14 COL 75.2 HELP
          "Save Strategy Parameter"
     Bn_Refresh AT ROW 3.14 COL 82.4 HELP
          "Restore Strategy"
     LC_Product AT ROW 3.29 COL 2.8
     MAIN-BRW AT ROW 4.57 COL 2 HELP
          "Product Profile"
     str-brw AT ROW 10.19 COL 2
     STRHELP AT ROW 21.19 COL 2 NO-LABEL
     RECT-21 AT ROW 1.43 COL 26.6
     TOOLBAR-RECT AT ROW 1.19 COL 2
     " Product Derogation" VIEW-AS TEXT
          SIZE 28.6 BY 1.05 AT ROW 1.52 COL 27.4
          BGCOLOR 5 FGCOLOR 14 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 89.6 BY 24.19
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: t-alp T "?" NO-UNDO ims ALPARAMS
      TABLE: T-STR T "?" NO-UNDO ims ALPSTR
      ADDITIONAL-FIELDS:
          FIELD VARdESC AS CHAR
          FIELD PRDVALUE AS CHAR
          FIELD PRFVALUE AS CHAR
          INDEX PRIMARY TABLEKEY TABLEVALUE PARAMKEY
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Product Derogation"
         COLUMN             = 20.2
         ROW                = 4.76
         HEIGHT             = 24.19
         WIDTH              = 89.8
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = 8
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
/* BROWSE-TAB MAIN-BRW LC_Product MAIN-FRAME */
/* BROWSE-TAB str-brw MAIN-BRW MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Refresh IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR BUTTON Bn_Save IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR BUTTON Btn_Done IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_HELP IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SYSINI-MAIN".

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_ORDER IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON B_Reports IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-21 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       STRHELP:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "SYSINI-FORM".

/* SETTINGS FOR TOGGLE-BOX ims.CODES.Code_Status IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.CODES.Eng_Full IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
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
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"IF (NUM-ENTRIES(CODE,""/"") > 1) THEN (ENTRY(2,CODE,""/"")) ELSE ("""")" "Code" "x(15)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Description" "X(57)" "character" ? ? 4 ? ? ? no "" no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CODES.Code_Status
"CODES.Code_Status" ? ? "logical" ? ? 4 ? ? ? no "Active ?" no no ? yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE str-brw
/* Query rebuild information for BROWSE str-brw
     _TblList          = "Temp-Tables.T-STR,Temp-Tables.t-alp OF Temp-Tables.T-STR"
     _Options          = "NO-LOCK"
     _Where[1]         = "T-STR.VarHidden = NO"
     _FldNameList[1]   > "_<CALC>"
"IF (T-STR.DEPLPARAM) THEN ("" x"") ELSE ("""")" "New" "xxx" ? ? 4 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF (t-str.VarValue = t-str.prfValue) THEN ("" "") ELSE ("" x""))" "Chg" "xxx" ? ? 4 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"T-STR.VARDESC" "Parameter" "x(50)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"IF (t-alp.ValuesList = ""DEFINED"" AND t-str.VarValue <> """") THEN (""Defined"") ELSE (t-str.VarValue)" "Value" "x(20)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE str-brw */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Refresh
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Refresh MAIN-WIN
ON CHOOSE OF Bn_Refresh IN FRAME MAIN-FRAME /* Restore Strategy */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to UNDO ALL your Changes?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    APPLY "VALUE-CHANGED" TO MAIN-BRW.
    LL_CHANGES = false.
    DISABLE {&LIST-5} WITH FRAME MAIN-FRAME.
    ENABLE  {&LIST-6} WITH FRAME MAIN-FRAME.
    APPLY "ENTRY" TO MAIN-BRW.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-WIN
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save Strategy */
DO:
    run Save_temp.
    LL_CHANGES = false.
    LL_NEW     = FALSE.
    DISABLE {&LIST-5} WITH FRAME MAIN-FRAME.
    ENABLE  {&LIST-6} WITH FRAME MAIN-FRAME.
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
   IF PI_SERNO <> 0 THEN DO:
      RUN GETPROFIL.
   END.
   ELSE DO:  
      {incl\TM-Add.i}
   END.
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
   IF PI_SERNO <> 0 THEN DO:
      RUN MAIN-PRE-DELETE.
      assign pc_profil = "..."
             lc_derog = TRIM(pc_prod) + "/" + TRIM(pc_profil).
      RUN OPEN_QUERY.
      for each t-str:
         delete t-str.
      end.
      {&OPEN-QUERY-str-brw}
      STRHELP:screen-value = "".
   END.
   ELSE DO:  
     {incl\TM-Del.i}
   end.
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
   if LL_CHANGES then return no-apply.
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
   {incl\TM-Order.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN reports\R-Param.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LC_PROFIL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PROFIL MAIN-WIN
ON LEAVE OF LC_PROFIL IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
   assign {&self-name}.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.TBL_NAME = LC_TBLNAME
                      AND MAIN-BUFFER.CODE     = TRIM(PC_PROD) + "/" + TRIM(LC_PROFIL) NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN DO:
      ASSIGN LC_PROFIL:SCREEN-VALUE = ""
             LC_PROFIL
             CODES.CODE = "".
      RETURN NO-APPLY.
   END.                            
   ASSIGN CODES.CODE = TRIM(PC_PROD) + "/" + TRIM(LC_PROFil).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Delete.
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
  IF B_Add:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   if P_Action = "VIEW" then B_Add:SENSITIVE    = no.
   IF AVAILABLE CODES THEN DO:
      ASSIGN B_Edit:SENSITIVE   = (P_Action <> "VIEW" AND pi_serno = 0)
             B_Delete:SENSITIVE = (P_Action <> "VIEW") AND (GL_Develop OR PI_SERNO <> 0)
             B_Reports:SENSITIVE = NO /*GL_Develop OR (ENTRY(1,B_Reports:PRIVATE-DATA) = "1")*/.
       RUN FILL_STR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME str-brw
&Scoped-define SELF-NAME str-brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL str-brw MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF str-brw IN FRAME MAIN-FRAME
DO:
   IF P_Action = "VIEW" OR T-STR.PARAMKEY = 0 THEN RETURN NO-APPLY.
   IF pi_serno <> 0 and t-alp.Profile <> "2" THEN RETURN NO-APPLY.
   
   IF T-ALP.PROGNAME <> "" THEN DO:
      RUN LUNCHPROG ("EDIT").
   END.
   ELSE DO:
      IF T-STR.PARAMKEY <> 0 THEN DO:
         RUN LUNCHINP.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL str-brw MAIN-WIN
ON ROW-DISPLAY OF str-brw IN FRAME MAIN-FRAME
DO:
   IF pi_serno <> 0 and t-alp.Profile <> "2" then ASSIGN T-STR.VARDESC:BGCOLOR IN BROWSE STR-BRW = 8 
                                                      /* T-ALP.ValuesList:BGCOLOR IN BROWSE STR-BRW = 8*/.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL str-brw MAIN-WIN
ON VALUE-CHANGED OF str-brw IN FRAME MAIN-FRAME
DO:
      assign STRhelp = T-ALP.VarDesc + (IF GL_develop then " (" + t-alp.varid + ")" else "") + chr(13) +
                       T-ALP.ParamUsage.
      IF t-ALP.ValuesList = "DEFINED" AND t-STR.VarVALUE <> "" AND GL_DEVELOP THEN DO:
         STRhelp = STRhelp + chr(13) + t-str.VarVALUE.
      END.
      ASSIGN STRhelp:SCREEN-VALUE = STRhelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library  */
{incl\TM-IPLib.i}                   /* ONE-TABLE TEMPLATE Library  */

{insur\prod\alpdstr.msc}    /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_Product STRHELP 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW str-brw STRHELP 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_PROFIL 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ims.CODES THEN 
    DISPLAY ims.CODES.Eng_Full ims.CODES.Code_Status 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE LC_PROFIL ims.CODES.Eng_Full ims.CODES.Code_Status B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_STR MAIN-WIN 
PROCEDURE FILL_STR :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
DEF BUFFER B-ALPSTR FOR ALPSTR.
DEF BUFFER P-ALPSTR FOR ALPSTR.
DEF BUFFER B-alparams FOR alparams.
DEF BUFFER k-alparams FOR alparams.
def var LC_DESC as char no-undo.
DEF VAR LC_CODE AS CHAR NO-UNDO.
for each t-str:
    delete t-str.
end.
for each t-alp:
    delete t-alp.
end.
LL_NEW     = FALSE.
LC_CODE = TRIM(PC_PROD) + "/" + TRIM(STRING(PI_SERNO)).

FOR EACH ALPSTR WHERE ALPSTR.Product = PC_Prod
                  AND ALPSTR.Str_no  = PRODSTR.str_no NO-LOCK,
    EACH b-ALPARAMS WHERE b-ALPARAMS.ParamKey = ALPSTR.ParamKey
                      AND b-ALPARAMS.Profile  <> "0" 
                      AND B-ALPARAMS.CATEGORY = "F" NO-LOCK:
    FIND B-ALPSTR WHERE B-ALPSTR.Product = CODES.CODE
                    AND B-ALPSTR.Str_no  = 0 
                    AND B-ALPSTR.TABLEKEY    = ALPSTR.TABLEKEY
                    AND B-ALPSTR.TABLEVALUE  = ALPSTR.TABLEVALUE
                    AND B-ALPSTR.PARAMKEY    = ALPSTR.PARAMKEY
                  NO-LOCK NO-ERROR.
    IF PI_SERNO <> 0 THEN DO:
       FIND P-ALPSTR WHERE P-ALPSTR.Product = LC_CODE
                       AND P-ALPSTR.Str_no  = 0 
                       AND P-ALPSTR.TABLEKEY    = ALPSTR.TABLEKEY
                       AND P-ALPSTR.TABLEVALUE  = ALPSTR.TABLEVALUE
                       AND P-ALPSTR.PARAMKEY    = ALPSTR.PARAMKEY
                     NO-LOCK NO-ERROR.
    END.
    IF (B-ALPARAMS.VARHIDDEN OR ALPSTR.VARHIDDEN) OR ALPSTR.DEPLPARAM OR 
       (PI_SERNO <> 0 AND NOT AVAILABLE B-ALPSTR) THEN DO:
       IF (IF PI_SERNO <> 0 THEN AVAILABLE P-ALPSTR ELSE AVAILABLE B-ALPSTR) THEN DO:
          CREATE T-STR.
          BUFFER-COPY ALPSTR TO T-STR ASSIGN T-STR.VARHIDDEN = YES
                                             T-STR.DEPLPARAM = NO.
       END.
       NEXT.
    END.
    ASSIGN LC_WORK = ""
           LC_DESC = "".
    IF ALPSTR.TABLEKey <> 0 THEN DO:
       ASSIGN LC_WORK = ALPSTR.TableValue.
       Find k-ALPARAMS WHERE k-ALPARAMS.ParamKey = ALPSTR.TABLEKey no-lock no-error.
       IF AVAILABLE k-ALPARAMS THEN DO:
          IF PI_SERNO <> 0 and K-ALPARAMS.VARID = "LstCur" and lc_work <> polcom.cur_code then next.
          RUN VALUE(k-ALPARAMS.ProgName) (INPUT-OUTPUT LC_WORK, PC_Prod, PRODSTR.str_no, "D", OUTPUT LC_DESC).
       END.
       FIND T-ALP WHERE T-ALP.PARAMKEY = 0 NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-ALP THEN DO:
          CREATE T-alp.
          BUFFER-COPY K-ALParams TO T-alp ASSIGN T-ALP.PARAMKEY = 0.
       END.
       FIND T-STR WHERE T-STR.TABLEKEY   = ALPSTR.TABLEKey
                    AND T-STR.TABLEVALUE = ALPSTR.TABLEVALUE
                    AND T-STR.PARAMKEY   = 0 NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-STR THEN DO:
          CREATE T-STR.
          ASSIGN T-STR.TABLEKEY   = ALPSTR.TABLEKey
                 T-STR.TABLEVALUE = ALPSTR.TABLEVALUE
                 T-STR.PARAMKEY   = 0
                 T-STR.VARDESC    = LC_DESC
                 T-STR.DEPLPARAM  = NO.
       END.
    END.
    FIND T-ALP WHERE T-ALP.PARAMKEY = B-ALPARAMS.PARAMKEY NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-ALP THEN DO:
       CREATE T-alp.
       BUFFER-COPY b-ALParams TO T-alp.
    END.
    CREATE T-STR.
    BUFFER-COPY ALPSTR TO T-STR ASSIGN T-STR.VARDESC = (IF ALPSTR.TABLEKey <> 0 then "    " else "") + B-ALPARAMS.VARDESC.
 
    IF PI_SERNO = 0 THEN DO:  
       ASSIGN T-STR.PRDVALUE = ALPSTR.VarValue
              T-STR.PRFVALUE = ALPSTR.VarValue.
       IF AVAILABLE B-ALPSTR THEN DO:
          ASSIGN T-STR.VarValue = B-ALPSTR.VarValue
                 T-STR.PRFVALUE = B-ALPSTR.VarValue
                 T-STR.DEPLPARAM = no.
       END.
       ELSE DO:
          T-STR.DEPLPARAM = YES.
          LL_NEW     = TRUE.
       END.
    END.
    ELSE DO:
       ASSIGN T-STR.VARVALUE = B-ALPSTR.VarValue
              T-STR.PRDVALUE = B-ALPSTR.VarValue
              T-STR.PRFVALUE = B-ALPSTR.VarValue.
       IF AVAILABLE P-ALPSTR THEN DO:
          ASSIGN T-STR.VarValue = P-ALPSTR.VarValue
                 T-STR.PRFVALUE = P-ALPSTR.VarValue
                 T-STR.DEPLPARAM = no.
       END.
       ELSE DO:
          T-STR.DEPLPARAM = YES.
          LL_NEW     = TRUE.
       END.
    END.
END.

{&OPEN-QUERY-str-brw}
APPLY "VALUE-CHANGED" TO str-brw.
Bn_Save:SENSITIVE = LL_NEW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GETPROFIL MAIN-WIN 
PROCEDURE GETPROFIL :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_DES      AS CHAR NO-UNDO.
DEF VAR LC_VAL      AS CHAR NO-UNDO.
DEF VAR LL_CANCEL   AS LOG  NO-UNDO.
DEF VAR LC_OLDP     AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_OLDP = PC_PROFIL
           PC_PROFIL = (IF PC_PROFIL = "..." THEN "" ELSE PC_PROFIL).
    FOR EACH CODES WHERE Codes.Tbl_name = LC_TBLNAME 
                     AND Codes.code begins TRIM(pc_prod) + "/"
                     AND CODES.CODE_STATUS NO-LOCK:
        ASSIGN LC_VAL = LC_VAL + "," + ENTRY(2,CODES.CODE,"/")
               LC_DES = LC_DES + "," + REPLACE(ENG_FULL,",",".").
    END.
    LC_WORK = SUBSTR(LC_DES,2) + "|" + SUBSTR(LC_VAL,2).
    RUN UTIL\InpCombo.w("Derogation","Select Derogation",
                        LC_WORK,"", INPUT-OUTPUT PC_PROFIL, INPUT-OUTPUT LL_CANCEL).
    IF RETURN-VALUE = "ERROR" OR LL_CANCEL OR PC_PROFIL = "" OR PC_PROFIL = ? THEN PC_PROFIL = LC_OLDP.
    assign lc_derog = TRIM(pc_prod) + "/" + TRIM(pc_profil).
    RUN OPEN_QUERY.
    APPLY "VALUE-CHANGED" TO MAIN-BRW.
    IF PC_PROFIL <> LC_OLDP THEN DO:
       ASSIGN LL_CHANGES  = yes.
       DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LUNCHINP MAIN-WIN 
PROCEDURE LUNCHINP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_RET      AS CHAR NO-UNDO.
DEF VAR LL_CANCEL   AS LOG  NO-UNDO.
DEF VAR LC_cbLABEL    AS CHAR NO-UNDO.
DEF VAR LC_cbVALUE    AS CHAR NO-UNDO.

def var LC_cValue as char no-undo.
def var LI_cValue as int  no-undo.
def var LD_cValue as dec  no-undo.
def var LD_cDate  as date no-undo.
def var LL_cValue as log  no-undo.

DO WITH FRAME MAIN-FRAME:
        ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.

        assign LC_WORK = t-str.VarValue.
        CASE t-alp.VarType:
             WHEN "Chr" THEN DO:
                  ASSIGN LC_cValue  = LC_WORK.
                  LC_cbLABEL = DQ-LOOKUP ("CB-LABELS",        T-alp.LabelsList, "",   ":;").
                  IF LC_cbLABEL <> "" THEN DO:
                     LC_cbVALUE = DQ-LOOKUP ("VALUES",        T-alp.Valueslist, "",   ":;").
                     RUN UTIL\InpCombo.w(t-str.vardesc,"Select " + t-str.vardesc,
                                         LC_cbLABEL + "|" + LC_cbVALUE,
                                         T-alp.ParamUsage, INPUT-OUTPUT LC_CVALUE, INPUT-OUTPUT LL_CANCEL).
                  END.
                  ELSE DO:
                     RUN UTIL\InpChar.w(t-str.vardesc,"Select " + t-str.vardesc,
                                         T-alp.VarFormat ,
                                         T-alp.ParamUsage, INPUT-OUTPUT LC_CVALUE, INPUT-OUTPUT LL_CANCEL).
                  END.
                  LC_RET = LC_CVALUE.
              END.
             WHEN "Int" THEN DO:
                  ASSIGN LI_cValue  = INTEGER(LC_WORK).
                  RUN UTIL\InpInt.w(t-str.vardesc,"Select " + t-str.vardesc,
                                      T-alp.VarFormat ,
                                      T-alp.ParamUsage, INPUT-OUTPUT Li_CVALUE).
                  LL_CANCEL = no.
                  LC_RET = string(Li_CVALUE).
              END.
             WHEN "Dec" THEN DO:
                  ASSIGN LD_cValue  = DECIMAL(LC_WORK).
                  RUN UTIL\Inpdec.w(t-str.vardesc,"Select " + t-str.vardesc,
                                      T-alp.VarFormat ,
                                      T-alp.ParamUsage, INPUT-OUTPUT LD_CVALUE).
                  LL_CANCEL = no.
                  LC_RET = string(Ld_CVALUE).
              END.
             WHEN "Dat" THEN DO:
                  ASSIGN LD_cDate   = DATE(LC_WORK).
                  RUN UTIL\Inpdate.w(t-str.vardesc,"Select " + t-str.vardesc,
                                      T-alp.VarFormat ,
                                      T-alp.ParamUsage, INPUT-OUTPUT LD_cDate).
                  LL_CANCEL = no.
                  LC_RET = string(Ld_Cdate).
              END.
             WHEN "Log" THEN DO:
                  ASSIGN LL_cValue  = (LC_WORK = "yes").
                  RUN UTIL\Inplog.w(t-str.vardesc,"Select " + t-str.vardesc,
                                      T-alp.VarFormat ,
                                      T-alp.ParamUsage, INPUT-OUTPUT LL_cValue).
                  LL_CANCEL = no.
                  LC_RET = string(Ll_CVALUE).
              END.
        END CASE.
        IF RETURN-VALUE <> "ERROR" AND NOT LL_CANCEL AND lc_ret <> t-STR.VarValue THEN DO:
           RUN REPL_T_STR(lc_ret).
        END.
        ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
        APPLY "ENTRY" TO str-brw IN FRAME MAIN-FRAME.
        str-brw:REFRESH().
        APPLY "VALUE-CHANGED" TO STR-BRW.
        
END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LUNCHPROG MAIN-WIN 
PROCEDURE LUNCHPROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_ACT AS CHAR NO-UNDO.
DEF VAR LC_PROG AS CHAR NO-UNDO.
DEF VAR lc_ret AS CHAR NO-UNDO.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   
   CASE PC_ACT:
        WHEN "VIEW" THEN DO:
           IF AVAILABLE T-STR AND index("F",T-alp.CATEGORY) > 0 AND T-alp.ProgName <> "" THEN DO:
             ASSIGN LC_PROG = T-alp.PROGNAME.
             ASSIGN LC_WORK = T-STR.VarValue.
             RUN VALUE(LC_PROG) (INPUT-OUTPUT LC_WORK, PC_PROD, PRODSTR.str_no, "V").
             ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
           END.
        END.
        OTHERWISE DO:
             /*ASSIGN MAIN-WIN:VISIBLE = no.*/
             ASSIGN LC_PROG = T-alp.PROGNAME.
             ASSIGN lc_ret = ""
                    LC_WORK = T-STR.VarValue.
             RUN VALUE(LC_PROG) (INPUT-OUTPUT LC_WORK, PC_PROD, PRODSTR.str_no, "U").
             ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
             LC_RET = LC_WORK.
             IF RETURN-VALUE <> "ERROR" AND lc_ret <> t-STR.VarValue THEN DO:
                RUN REPL_T_STR(lc_ret).
             END.
             APPLY "ENTRY" TO str-brw IN FRAME MAIN-FRAME.
             str-brw:REFRESH().
             APPLY "VALUE-CHANGED" TO STR-BRW.
        END.
   END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPL_T_STR MAIN-WIN 
PROCEDURE REPL_T_STR :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_VALUE AS CHAR NO-UNDO.

   lc_work = "".
   CASE T-alp.VarType:
        WHEN "Chr" THEN LC_WORK = PC_VALUE.
        WHEN "Int" THEN LC_WORK = TRIM(STRING(int(PC_VALUE),">>>>>>>>9")).
        WHEN "Dec" THEN LC_WORK = TRIM(STRING(dec(PC_VALUE),">>>>>>>>>>>9.99")).
        WHEN "Dat" THEN LC_WORK = IF date(PC_VALUE) <> ? THEN STRING(date(PC_VALUE), "99/99/9999") ELSE "".
        WHEN "Log" THEN LC_WORK = PC_VALUE /*(IF LL_cValue THEN "yes" ELSE "no")*/.
   END CASE.

    /*
    &IF DEFINED(CHILD-VALIDATE) &THEN
     {{&CHILD-VALIDATE}}
    &ENDIF
    */
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT T-STR EXCLUSIVE NO-WAIT NO-ERROR.
         assign t-str.VarValue = lc_work.
         FIND CURRENT T-STR NO-LOCK NO-ERROR.
    END.
    LL_CHANGES  = yes.
    DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
    ENABLE  {&LIST-5} WITH FRAME MAIN-FRAME.
return "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Save_temp MAIN-WIN 
PROCEDURE Save_temp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-ALPSTR FOR ALPSTR.
DEF BUFFER P-ALPSTR FOR ALPSTR.
DEF VAR LC_CODE AS CHAR NO-UNDO.
LC_CODE = (IF PI_SERNO = 0 THEN CODES.CODE ELSE TRIM(PC_PROD) + "/" + TRIM(STRING(PI_SERNO)) ).

FOR EACH T-STR NO-LOCK:
    IF T-STR.PARAMKEY = 0 THEN NEXT.
    IF T-STR.VARHIDDEN OR T-STR.DEPLPARAM OR (t-str.VarValue <> t-str.prfValue) THEN DO:
       FIND B-ALPSTR WHERE B-ALPSTR.Product     = LC_CODE
                       AND B-ALPSTR.Str_no      = 0 
                       AND B-ALPSTR.TABLEKEY    = T-STR.TABLEKEY
                       AND B-ALPSTR.TABLEVALUE  = T-STR.TABLEVALUE
                       AND B-ALPSTR.PARAMKEY    = T-STR.PARAMKEY EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-ALPSTR THEN DO:
          IF T-STR.DEPLPARAM THEN DO:
             FIND P-ALPSTR WHERE P-ALPSTR.Product     = PC_Prod
                             AND P-ALPSTR.Str_no      = PRODSTR.str_no
                             AND P-ALPSTR.TABLEKEY    = T-STR.TABLEKEY
                             AND P-ALPSTR.TABLEVALUE  = T-STR.TABLEVALUE
                             AND P-ALPSTR.PARAMKEY    = T-STR.PARAMKEY EXCLUSIVE NO-WAIT NO-ERROR.
             IF AVAILABLE P-ALPSTR THEN DO:
                CREATE B-ALPSTR.
                BUFFER-COPY P-ALPSTR TO B-ALPSTR ASSIGN B-ALPSTR.Product     = LC_CODE
                                                        B-ALPSTR.Str_no      = 0
                                                        B-ALPSTR.VARVALUE = T-STR.VARVALUE.
             END.
          END.
          NEXT.
       END.
       IF T-STR.VARHIDDEN THEN DO:
          DELETE B-ALPSTR.
       END.
       ELSE DO:
          ASSIGN B-ALPSTR.VARVALUE = T-STR.VARVALUE.
       END.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

