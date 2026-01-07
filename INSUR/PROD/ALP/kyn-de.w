&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-POLCOM NO-UNDO LIKE POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
         File: kyn-de.w
  Description: Kynetic Products Subject Matter assured
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.
/* ***************************  Definitions  ************************** */

&SCOPED-DEFINE MODULE           KYN-DE        /* Change to desired module name*/
&SCOPED-DEFINE MODULE_DESC      "Kynetic Products Subject Matter assured"
&SCOPED-DEFINE MAIN-TABLE       T-POLCOM      /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE PRE-RUN          /*InitializeWindow*/
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14
&SCOPED-DEFINE BN_PROG          B_DONE  /*  THE FONT FOR THE BOTTON*/

/************* this is where to declare the table from where to get the tab labels 
               and their corresponding programs using a specific key related to your program ************/
&SCOPED-DEFINE TAB_TABLE       TABTREE  
&SCOPED-DEFINE TAB_KEY         TABTREE.TAB_KEY
&SCOPED-DEFINE WORK_KEY        PC_GKEY    /* you have to speicfy this key in the PreMainBlock procedure*/
&SCOPED-DEFINE TAB_LABEL       TABTREE.TAB_LABEL
&SCOPED-DEFINE TAB_ORDER       TABTREE.TAB_ORDER
&SCOPED-DEFINE TAB_PROGRAM     TABTREE.TAB_PROGRAM
/********************************************************************************************************/


{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */
{incl\dq-lookup.i}

/* SPECIAL VARIABLES DEFINITIONS:                                                    */
DEF VAR PC_GKEY     AS CHAR     NO-UNDO.
DEF VAR LC_PRG_LST  AS CHAR     NO-UNDO.
DEF VAR LC_PRG_ACT  AS CHAR     NO-UNDO.
/*ll_recmodified as init false changed to true in the modification of any 
  field from the tab programs*/
DEF NEW SHARED VAR LL_RECMODIFIED AS LOG NO-UNDO.

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

     DEF SHARED VAR LL_1UWMember       AS LOG           NO-UNDO.
     DEF SHARED VAR LL_2UWMember       AS LOG           NO-UNDO.
     DEF SHARED VAR LL_3UWMember       AS LOG           NO-UNDO.
     DEF SHARED VAR LI_UWLevel         AS INT           NO-UNDO.
     DEF SHARED VAR LL_CanEdit         AS LOG           NO-UNDO.
     DEF SHARED VAR lMainFleet         AS LOG           NO-UNDO.
     DEF SHARED VAR lFleetMbr          AS LOG           NO-UNDO.
     DEF SHARED VAR cFleetMain         AS CHAR          NO-UNDO.
     DEF SHARED VAR cFleetStr          AS CHAR          NO-UNDO.
     DEF SHARED VAR iFleetStrNo        AS INT           NO-UNDO.
    
     DEF PARAMETER BUFFER POLCOM    FOR POLCOM.
     DEF PARAMETER BUFFER PERSONS   FOR PERSONS.
     DEF PARAMETER BUFFER PRODUCT   FOR PRODUCT.
     DEF PARAMETER BUFFER PRODSTR   FOR PRODSTR.
     DEF PARAMETER BUFFER SYSENV    FOR SYSENV.
     DEF INPUT PARAMETER Pc_Action      AS CHAR             NO-UNDO.
     DEF INPUT PARAMETER WIN-HANDLE     AS WIDGET-HANDLE    NO-UNDO.

&ELSE

     DEF VAR LL_CanEdit    AS LOG  INIT yes     NO-UNDO.
     DEF VAR LL_1UWMember  AS LOG  INIT yes     NO-UNDO.
     DEF VAR LL_2UWMember  AS LOG  INIT yes     NO-UNDO.
     DEF VAR LL_3UWMember  AS LOG  INIT yes     NO-UNDO.
     DEF VAR LI_UWLevel    AS INT  INIT 0       NO-UNDO.
     DEF NEW SHARED VAR lMainFleet  AS LOG      NO-UNDO.
     DEF NEW SHARED VAR lFleetMbr   AS LOG      NO-UNDO.
     DEF NEW SHARED VAR cFleetMain  AS CHAR     NO-UNDO.
     DEF NEW SHARED VAR cFleetStr   AS CHAR     NO-UNDO.
     DEF NEW SHARED VAR iFleetStrNo AS INT      NO-UNDO.
    
     DEF VAR WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
     ASSIGN WIN-HANDLE = ?.
     FIND POLCOM WHERE POLCOM.POL_SERNO =  -6666 NO-LOCK NO-ERROR.
     IF NOT AVAILABLE POLCOM THEN DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE = "0" AND POLCOM.PRODUCT = "Kex" 
                      AND polcom.policy_no = 128988 NO-LOCK NO-ERROR.
     END.
     IF NOT AVAILABLE POLCOM THEN DO:
        MESSAGE "At least One proposal must exist".
        RETURN "ERROR".
     END.
     FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
     FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
     FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                    AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
     FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
     DEF VAR Pc_Action      AS CHAR INIT "EDIT" NO-UNDO.

&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                             */

/* TABCONTROL ROUTINES */
&GLOBAL-DEFINE WC_TABCONTROL  "SysTabControl32":U
&GLOBAL-DEFINE WS_CHILD          1073741824  /* 0x40000000L */
&GLOBAL-DEFINE WS_VISIBLE         268435456  /* 0x10000000L */ 

 /* Flags needed to create the Tab item */
&GLOBAL-DEFINE TCIF_TEXT               1
&GLOBAL-DEFINE TCIF_IMAGE              2
&GLOBAL-DEFINE TCIF_RTLREADING         4

 /* Tab insert message id */
&GLOBAL-DEFINE TCM_INSERTITEMA       4871

 /* Messages needed for setting font for tab strip */
&GLOBAL-DEFINE WM_SETFONT             48
&GLOBAL-DEFINE WM_GETFONT             49

 
DEFINE VARIABLE hTabControl             AS INTEGER NO-UNDO.
DEFINE NEW SHARED VARIABLE bClose       AS LOGICAL NO-UNDO.
DEFINE VARIABLE strMsg                  AS MEMPTR  NO-UNDO.
DEFINE VARIABLE hTabProc                AS HANDLE  NO-UNDO.
DEFINE VARIABLE iCurTab                 AS INTEGER NO-UNDO INITIAL 0.

SET-SIZE(strMsg) = 24.

/* API declarations */

PROCEDURE CreateWindowExA EXTERNAL "USER32.DLL":U:
  DEFINE INPUT  PARAMETER CWE_dwExStyles AS LONG.
  DEFINE INPUT  PARAMETER CWE_lpstrClassName AS CHARACTER.
  DEFINE INPUT  PARAMETER CWE_lpstrTitle     AS CHARACTER.
  DEFINE INPUT  PARAMETER CWE_dwStyles       AS LONG.
  DEFINE INPUT  PARAMETER CWE_uX             AS LONG.
  DEFINE INPUT  PARAMETER CWE_uY             AS LONG.
  DEFINE INPUT  PARAMETER CWE_uWidth         AS LONG.
  DEFINE INPUT  PARAMETER CWE_uHeight        AS LONG.
  DEFINE INPUT  PARAMETER CWE_hHWND          AS LONG.
  DEFINE INPUT  PARAMETER CWE_hMenu          AS LONG.
  DEFINE INPUT  PARAMETER CWE_hInstance      AS LONG.
  DEFINE INPUT  PARAMETER CWE_lParam         AS LONG.
  DEFINE RETURN PARAMETER CWE_hWindow        AS LONG.
END PROCEDURE.

PROCEDURE SendMessageA EXTERNAL "USER32.DLL":U:
  DEFINE INPUT PARAMETER SM_hWindow AS LONG.
  DEFINE INPUT PARAMETER SM_Msg     AS LONG.
  DEFINE INPUT PARAMETER SM_wParam  AS LONG.
  DEFINE INPUT PARAMETER SM_lParam  AS LONG.
  DEFINE RETURN PARAMETER lResult   AS LONG.
  
END PROCEDURE.

PROCEDURE WaitMessage EXTERNAL "USER32.DLL":U:
END PROCEDURE.

PROCEDURE PeekMessageA EXTERNAL "USER32.DLL":U:
  DEFINE INPUT  PARAMETER PM_strMsg  AS MEMPTR.
  DEFINE INPUT  PARAMETER PM_hWnd    AS LONG.
  DEFINE INPUT  PARAMETER PM_uMin    AS LONG.
  DEFINE INPUT  PARAMETER PM_uMax    AS LONG.
  DEFINE INPUT  PARAMETER PM_bRemove AS LONG.
  DEFINE RETURN PARAMETER PM_bMsg    AS LONG.
END PROCEDURE.

/******************* DEFINE TEMP TABLES **********************/
{INSUR\PROD\ALPSTR.I "NEW" "SHARED"}
{INSUR\PROD\ALP\ALPTCH.I "NEW"}
{INSUR\PROD\ALP\kyn-prfnd.i "NEW"}
{INSUR\PROD\ALP\kyn-smaalp.i "NEW"}
{INSUR\PROD\ALP\KYNCVRS.I}            
{INSUR\PROD\ALP\kyn-ALPINS1.i "NEW"}
{INSUR\PROD\ALP\kyn-ALPINS2.i "NEW"}
{INSUR\PROD\ALP\kyn-ALPINS3.i "NEW"}

/*DEFINE NEW SHARED TEMP-TABLE T-ALPINS1      NO-UNDO LIKE ALPINS.
DEFINE NEW SHARED TEMP-TABLE T-ALPINS2      NO-UNDO LIKE ALPINS.*/
DEFINE NEW SHARED TEMP-TABLE T-POLSPCL      NO-UNDO LIKE POLSPCL.
DEFINE NEW SHARED TEMP-TABLE T-ALPDPND      NO-UNDO LIKE ALPDPND.
DEFINE NEW SHARED TEMP-TABLE T-ALPTRM       NO-UNDO LIKE ALPTRM .
/*DEF    NEW SHARED TEMP-TABLE T-QXRATES      no-undo LIKE QXRATES.
  DEF    NEW SHARED TEMP-TABLE T-QXTABLE      no-undo LIKE QXTABLE.*/

/******************* DEFINE LOCAL VARIABLES***********************/
DEF NEW SHARED VAR Lc_FleetMain    AS CHAR     NO-UNDO.
DEF NEW SHARED VAR Li_FleetStrNo   AS INT      NO-UNDO.

DEF VAR LC_ACT1             AS CHAR     NO-UNDO.
DEF VAR LC_TABDIS           AS CHAR     NO-UNDO.
DEF VAR LL_NewRecord        AS LOG      NO-UNDO.
DEF VAR LI_NBRDEC           AS INT      NO-UNDO.
DEF VAR LI_ColAdr           AS INT      NO-UNDO.
DEF VAR LD_polrate          AS DEC      NO-UNDO.
DEF VAR LD_COST             AS DEC      NO-UNDO.
DEF VAR LD_ICOST            AS DEC      NO-UNDO.
DEF VAR LI_RoundFixed       AS INT      NO-UNDO.
DEF VAR LL_FxdStpExempt     AS LOG      NO-UNDO.
DEF VAR LD_FixedLC          AS DEC      NO-UNDO.
DEF VAR ld_Acost            AS DEC      NO-UNDO.
DEF VAR LL_Retain_ask       AS LOG      NO-UNDO.
DEF VAR cFundsList          AS CHAR     NO-UNDO.
DEF VAR LC_profil           AS CHAR     NO-UNDO.
DEF VAR LL_CanPrint         AS LOG      NO-UNDO.

DEF NEW SHARED VAR pI_polserno   AS INT   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME FIXED-FRAME

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-POLCOM T-SMAALP

/* Definitions for FRAME FIXED-FRAME                                    */
&Scoped-define FIELDS-IN-QUERY-FIXED-FRAME T-POLCOM.Rec_Type T-POLCOM.PIN ~
T-POLCOM.PolicyName T-POLCOM.Policy_No T-POLCOM.Policy_Seq T-POLCOM.Product ~
T-POLCOM.Proposal T-POLCOM.Cur_Code T-POLCOM.Inception T-POLCOM.Expiry ~
T-POLCOM.Next_Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-FIXED-FRAME T-POLCOM.Rec_Type 
&Scoped-define ENABLED-TABLES-IN-QUERY-FIXED-FRAME T-POLCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-FIXED-FRAME T-POLCOM
&Scoped-define QUERY-STRING-FIXED-FRAME FOR EACH T-POLCOM ~
      WHERE T-POLCOM.Pol_SerNo = pI_polserno SHARE-LOCK, ~
      EACH T-SMAALP WHERE T-SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo SHARE-LOCK
&Scoped-define OPEN-QUERY-FIXED-FRAME OPEN QUERY FIXED-FRAME FOR EACH T-POLCOM ~
      WHERE T-POLCOM.Pol_SerNo = pI_polserno SHARE-LOCK, ~
      EACH T-SMAALP WHERE T-SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-FIXED-FRAME T-POLCOM T-SMAALP
&Scoped-define FIRST-TABLE-IN-QUERY-FIXED-FRAME T-POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-FIXED-FRAME T-SMAALP


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-POLCOM.Rec_Type 
&Scoped-define ENABLED-TABLES T-POLCOM
&Scoped-define FIRST-ENABLED-TABLE T-POLCOM
&Scoped-Define ENABLED-OBJECTS LLL_Amendment Bn_Validate B_Reports B_HELP ~
B_Done RECT-149 RECT-3 RECT-4 
&Scoped-Define DISPLAYED-FIELDS T-POLCOM.Rec_Type T-POLCOM.PIN ~
T-POLCOM.PolicyName T-POLCOM.Policy_No T-POLCOM.Policy_Seq T-POLCOM.Product ~
T-POLCOM.Proposal T-POLCOM.Cur_Code T-POLCOM.Inception T-POLCOM.Expiry ~
T-POLCOM.Next_Premium 
&Scoped-define DISPLAYED-TABLES T-POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE T-POLCOM
&Scoped-Define DISPLAYED-OBJECTS LLL_Amendment LC_Product LC_curdesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 FIXED-FRAME T-POLCOM.PIN T-POLCOM.PolicyName ~
T-POLCOM.Policy_No T-POLCOM.Product LC_Product T-POLCOM.Proposal ~
T-POLCOM.Cur_Code LC_curdesc T-POLCOM.Inception T-POLCOM.Expiry ~
T-POLCOM.Next_Premium 
&Scoped-define List-2 FIXED-FRAME 
&Scoped-define List-3 Bn_Validate Bn_TCHTBL Btn_ERRORS 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD AddTab MAIN-WIN 
FUNCTION AddTab RETURNS LOGICAL
  (INPUT AT_cLabel AS CHARACTER,
   INPUT AT_iIndex AS INTEGER)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD PeekMsg MAIN-WIN 
FUNCTION PeekMsg RETURNS LOGICAL
  (INPUT PM_strMsg AS MEMPTR,
   INPUT PM_hWnd   AS INTEGER)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_TCHTBL 
     LABEL "&Technical Table":L 
     SIZE 18.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Validate 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save and Validate":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save and Validate"
     FONT 4.

DEFINE BUTTON Btn_ERRORS 
     LABEL "&View Errors":L 
     SIZE 18.4 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done AUTO-END-KEY 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LC_curdesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 58.2 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 58.2 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.8 BY 1.57.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 129 BY 1.57.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 129 BY 6.1.

DEFINE VARIABLE LLL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .71
     FGCOLOR 12 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY FIXED-FRAME FOR 
      T-POLCOM, 
      T-SMAALP SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME FIXED-FRAME
     T-POLCOM.Rec_Type AT ROW 3.57 COL 4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.8 BY 2.86
          FGCOLOR 1 FONT 4
     LLL_Amendment AT ROW 3.57 COL 21.6 HELP
          "Cannot change this setting"
     Bn_Validate AT ROW 7.24 COL 106.4 HELP
          "Save Policy Record"
     B_Reports AT ROW 7.24 COL 112.2 HELP
          "Reports"
     B_HELP AT ROW 7.24 COL 117.8 HELP
          "Help"
     B_Done AT ROW 7.24 COL 123.4 HELP
          "Exit"
     Bn_TCHTBL AT ROW 7.33 COL 63.4 HELP
          "view technical table"
     Btn_ERRORS AT ROW 7.33 COL 83.6 HELP
          "View Errors"
     T-POLCOM.PIN AT ROW 1.48 COL 49.6 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     T-POLCOM.PolicyName AT ROW 1.48 COL 66 NO-LABEL FORMAT "X(40)"
           VIEW-AS TEXT 
          SIZE 58.2 BY .62
          BGCOLOR 7 FGCOLOR 14 FONT 4
     T-POLCOM.Policy_No AT ROW 1.52 COL 13.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Policy no" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     T-POLCOM.Policy_Seq AT ROW 1.52 COL 27.8 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.8 BY .62
          BGCOLOR 7 FGCOLOR 14 
     T-POLCOM.Product AT ROW 2.38 COL 49.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 2.38 COL 66 NO-LABEL
     T-POLCOM.Proposal AT ROW 2.43 COL 13.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     T-POLCOM.Cur_Code AT ROW 3.29 COL 49.6 COLON-ALIGNED
          LABEL "Currency"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Currency"
          BGCOLOR 7 FGCOLOR 14 
     LC_curdesc AT ROW 3.29 COL 66 NO-LABEL
     T-POLCOM.Inception AT ROW 4.29 COL 49.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     T-POLCOM.Expiry AT ROW 4.29 COL 73.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Expiry" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     T-POLCOM.Next_Premium AT ROW 4.29 COL 108.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Next Renewal"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RECT-149 AT ROW 7.05 COL 104.4
     RECT-3 AT ROW 7.05 COL 1.2
     RECT-4 AT ROW 1 COL 1.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 130.6 BY 21.57
         FONT 8.

DEFINE FRAME MAIN-FRAME
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 8.86
         SIZE 129.2 BY 13.48
         FGCOLOR 12 .


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: T-POLCOM T "NEW SHARED" NO-UNDO ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Policy Subject Matter Assured"
         COLUMN             = 70.6
         ROW                = 12.48
         HEIGHT             = 21.38
         WIDTH              = 129.8
         MAX-HEIGHT         = 27.67
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 27.67
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 0
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* REPARENT FRAME */
ASSIGN FRAME MAIN-FRAME:FRAME = FRAME FIXED-FRAME:HANDLE.

/* SETTINGS FOR FRAME FIXED-FRAME
   FRAME-NAME 1 2                                                       */
/* SETTINGS FOR BUTTON Bn_TCHTBL IN FRAME FIXED-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_TCHTBL:HIDDEN IN FRAME FIXED-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Validate IN FRAME FIXED-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_ERRORS IN FRAME FIXED-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME FIXED-FRAME     = 
                "POLMAIN-FORM".

/* SETTINGS FOR FILL-IN T-POLCOM.Cur_Code IN FRAME FIXED-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN T-POLCOM.Expiry IN FRAME FIXED-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN T-POLCOM.Inception IN FRAME FIXED-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_curdesc IN FRAME FIXED-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME FIXED-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN T-POLCOM.Next_Premium IN FRAME FIXED-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN T-POLCOM.PIN IN FRAME FIXED-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN T-POLCOM.PolicyName IN FRAME FIXED-FRAME
   NO-ENABLE ALIGN-L 1 EXP-LABEL EXP-FORMAT                             */
/* SETTINGS FOR FILL-IN T-POLCOM.Policy_No IN FRAME FIXED-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN T-POLCOM.Policy_Seq IN FRAME FIXED-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN T-POLCOM.Product IN FRAME FIXED-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       T-POLCOM.Product:PRIVATE-DATA IN FRAME FIXED-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN T-POLCOM.Proposal IN FRAME FIXED-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME FIXED-FRAME
/* Query rebuild information for FRAME FIXED-FRAME
     _TblList          = "Temp-Tables.T-POLCOM,Temp-Tables.T-SMAALP WHERE Temp-Tables.T-POLCOM ..."
     _Where[1]         = "Temp-Tables.T-POLCOM.Pol_SerNo = pI_polserno"
     _JoinCode[2]      = "Temp-Tables.T-SMAALP.Pol_SerNo = Temp-Tables.T-POLCOM.Pol_SerNo"
     _Query            is OPENED
*/  /* FRAME FIXED-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Policy Subject Matter Assured */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Policy Subject Matter Assured */
DO:
  /* This event will close the window and terminate the procedure.  */
  IF VALID-HANDLE(hTabProc) THEN APPLY "CLOSE":U TO hTabProc.
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  ASSIGN bClose = TRUE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_TCHTBL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TCHTBL MAIN-WIN
ON CHOOSE OF Bn_TCHTBL IN FRAME FIXED-FRAME /* Technical Table */
DO:
    DEF VAR Lret        AS CHAR     NO-UNDO.
    DEF VAR LP_NAME     AS CHAR     NO-UNDO.
    IF GL_DEVELOP OR LL_3UWMember THEN DO:
      IF T-POLCOM.Rec_Type = "1" OR Pc_ACTION = "View" THEN DO:
          RUN INSUR\PROD\ALP\PRECOMPUT.P(T-POLCOM.Pol_SerNo,No,"","1").
          If Return-Value <> "" Then DO:
              MESSAGE "Error In Computation Process".
              /*RETURN NO-APPLY.*/
          END.
      END.
      ASSIGN LP_NAME = "INSUR\PROD\ALP\TchTbl.w".
      IF t-stralp.termlifeplan THEN ASSIGN LP_NAME = "INSUR\PROD\ALP\TchTbl_TERM.w".
      RUN VALUE(LP_NAME) (PI_polserno).  
      IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
  END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Validate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Validate MAIN-WIN
ON CHOOSE OF Bn_Validate IN FRAME FIXED-FRAME /* Save and Validate */
DO:
DEF VAR LI_PRVTAB   AS INT      NO-UNDO.
DEF VAR iTabIndex   AS INT      NO-UNDO.
DEF VAR li_time     AS INT      NO-UNDO.

    DEF VAR LL_ANSWER       AS LOG      NO-UNDO.
    IF /*LL_RECMODIFIED AND*/ PC_ACTION <> "View" THEN DO:
       MESSAGE "Are You Sure You Want To Save Informations"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                UPDATE LL_ANSWER.
        IF NOT LL_ANSWER THEN RETURN NO-APPLY.

        APPLY "CLOSE":U TO hTabProc.
        SESSION:SET-WAIT-STATE("GENERAL"). /* To Block the user Input  */

        RUN Save-Validate.
        PROCESS EVENTS. /* To Clean The waiting process events (clearing the buffered input)*/
        SESSION:SET-WAIT-STATE("").
        RUN InitialiseVariables.
        RUN Update_Button. 
        ASSIGN t-polcom.NEXT_premium:SCREEN-VALUE = string(t-polcom.NEXT_premium,"99/99/9999").
        RUN RunProgram(iCurTab + 1).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ERRORS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ERRORS MAIN-WIN
ON CHOOSE OF Btn_ERRORS IN FRAME FIXED-FRAME /* View Errors */
DO:
   DEF VAR LC_ACTION       AS CHAR     NO-UNDO.
   DEF VAR LC_PROGRAM      AS CHAR     NO-UNDO.

   ASSIGN LC_Action    = Pc_Action
          LC_Program   = getprogram("insur\PolSpcl.w",YES).

   RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PERSONS,
                          BUFFER PRODUCT, BUFFER PRODSTR,
                          LC_Action, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO CURRENT-WINDOW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME FIXED-FRAME /* Done */
DO:
  DEF VAR LL_ANSWER   AS LOG    NO-UNDO.
  IF LL_RECMODIFIED AND PC_ACTION <> "VIEW" THEN DO:
         MESSAGE "You Are About To Leave The Program Without Save" SKIP
                 "Proceed?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         UPDATE LL_ANSWER.
         IF NOT LL_ANSWER THEN RETURN NO-APPLY.
  END.
  APPLY "CLOSE":U TO hTabProc.
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME FIXED-FRAME /* Help */
DO:
  /* {incl\OnHelp.i}*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME FIXED-FRAME /* Reports */
DO:
  RUN printpolicyalp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LLL_Amendment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LLL_Amendment MAIN-WIN
ON VALUE-CHANGED OF LLL_Amendment IN FRAME FIXED-FRAME /* Amendment */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-POLCOM.Rec_Type MAIN-WIN
ON VALUE-CHANGED OF T-POLCOM.Rec_Type IN FRAME FIXED-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.
IF VALID-HANDLE(WIN-HANDLE) THEN HIDE WIN-HANDLE.
/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
    RUN disable_UI.
    IF VALID-HANDLE(WIN-HANDLE) THEN VIEW WIN-HANDLE.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
/*    IF PC_ACTION <> "VIEW" THEN RUN CK_TRANS. */
   ASSIGN LC_ACT1 = ENTRY(1,PC_ACTION).
   IF NUM-ENTRIES(PC_ACTION) > 1 THEN DO: 
        ASSIGN ENTRY(1,PC_ACTION) = ""
               LC_TABDIS = SUBSTR(PC_ACTION,2).
   END.
   ELSE ASSIGN LC_TABDIS = "".
   ASSIGN PC_ACTION = LC_ACT1.
   RUN PreMainBlock.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   RUN enable_UI.
   RUN Initialize.
 
   /* Message loop.  Replaces wait-for statement */
   IF LC_PRG_LST <> "" THEN DO:
       REPEAT WHILE NOT bClose:
             RUN WaitMessage.  /* Suspend thread until message in queue = 0% CPU usaged */
             IF PeekMsg(strMsg,FRAME MAIN-FRAME:HWND) THEN DO: /* Is message for use */
                PROCESS EVENTS.      /* Let progress do default handling */
                RUN ProcMsg(strMsg). /* Now do our custom handling */
             END.
             ELSE PROCESS EVENTS.
       END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Chk_Access MAIN-WIN 
PROCEDURE Chk_Access :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER     LC_BUTTON       AS CHAR     NO-UNDO.
DEF INPUT  PARAMETER     LC_VARACTION    AS CHAR     NO-UNDO.
DEF OUTPUT PARAMETER     LC_RESULT       AS CHAR     NO-UNDO.
DEF VAR LC_SEC_i         AS INT     NO-UNDO.
DEF VAR lc_Dept          AS CHAR    NO-UNDO.
DEF VAR LC_PATHPROG      AS CHAR      NO-UNDO.
DEF VAR LI_PATHPROG      AS INT       NO-UNDO.
DEF VAR LC_PATH          AS CHAR      NO-UNDO.
DEF VAR I                AS INT NO-UNDO.
DEF VAR LC_ACTIONS  AS CHAR      NO-UNDO.

ASSIGN LC_ACTIONS = "View,Edit".

FIND MODULES WHERE MODULES.Module = "{&module}" NO-LOCK NO-ERROR.
IF NOT AVAILABLE MODULES THEN DO:
   ASSIGN LC_PATHPROG = FILE-INFO:PATHNAME
          LI_PATHPROG = NUM-ENTRIES(LC_PATHPROG,"\").
   DO I = 3 TO NUM-ENTRIES(LC_PATHPROG,"\") - 1 :
      ASSIGN LC_PATH = LC_PATH + "\" + ENTRY(I,LC_PATHPROG,"\").
   END.
   ASSIGN LC_PATH = SUBSTR(LC_PATH,2).
   CREATE MODULES.
   ASSIGN MODULES.Module        = "{&module}"
          MODULES.Module_Desc   = {&MODULE_DESC}
          MODULES.Pathname      = LC_PATH + "\"
          MODULES.Program       = ENTRY(LI_PATHPROG,LC_PATHPROG,"\")
          MODULES.Author        = "999"
          MODULES.Module_Status = 1
          MODULES.Installed     = TODAY.
END.
DO I = 1 TO NUM-ENTRIES(LC_ACTIONS):
   FIND ACCESS WHERE ACCESS.Module = "{&module}"
                 AND ACCESS.Button = TRIM(ENTRY(I,LC_ACTIONS)) + " " + trim(PC_GKEY) + " " + TRIM(LC_BUTTON)
                 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCESS THEN DO:
      CREATE ACCESS.
      ASSIGN ACCESS.Module       = "{&module}"
             ACCESS.Button       = TRIM(ENTRY(I,LC_ACTIONS)) + " " + trim(PC_GKEY) + " " + TRIM(LC_BUTTON)
             ACCESS.Button_Desc  = (ENTRY(I,LC_ACTIONS) + " Access" + "  (" + PC_GKEY + ")")
             ACCESS.Calls_Module = ""
             ACCESS.Level        = 1
             ACCESS.Log_Event    = no
             ACCESS.Password     = ""
             ACCESS.Units        = "*"
             ACCESS.Users        = "*".
   END.
END.
FIND ACCESS WHERE ACCESS.Module = "{&MODULE}"
              AND ACCESS.Button = TRIM(LC_VARACTION) + " " + trim(PC_GKEY) + " " + TRIM(LC_BUTTON)
              NO-LOCK NO-ERROR.
IF NOT AVAILABLE ACCESS  THEN DO:
   LC_RESULT = "0,N".
   RETURN "".
END.
/* Security Check */
SECURITY-CHECK:
DO:
    IF GL_DEVELOP  THEN DO:
       LC_RESULT = "1,N".
       LEAVE SECURITY-CHECK.
    END.
    
    LC_RESULT = "0,N".
    IF GI_UserLevel < ACCESS.Level OR NOT CAN-DO(ACCESS.Users, GC_UserID) 
       THEN LEAVE SECURITY-CHECK.
    
    IF NOT CAN-DO(ACCESS.Units, GC_UserDept) THEN DO:
      LC_RESULT = "0".
      IF GC_UserUnits = "*"  THEN LC_RESULT = "1".
      ELSE IF GC_UserUnits <> "" THEN 
              DO LC_SEC_i = 1 TO NUM-ENTRIES(GC_UserUnits):
                 lc_Dept = ENTRY(LC_SEC_i, GC_UserUnits).
                 IF CAN-DO(ACCESS.Units, lc_Dept) THEN DO:
                    LC_RESULT = "1".
                    LEAVE SECURITY-CHECK.
                 END.
              END.
    END.
    ELSE LC_RESULT = "1".
      
    ASSIGN LC_RESULT = LC_RESULT + "," + 
                      (IF ACCESS.Log_Event THEN "Y" ELSE "N") + ACCESS.Password.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CK_TRANS MAIN-WIN 
PROCEDURE CK_TRANS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
{incl\ChkTrans.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CloseWindow MAIN-WIN 
PROCEDURE CloseWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  IF VALID-HANDLE(hTabProc) THEN APPLY "CLOSE":U TO hTabProc.
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  ASSIGN bClose = TRUE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateCover MAIN-WIN 
PROCEDURE CreateCover :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
FOR EACH T-ALPINSCVR:
    DELETE T-ALPINSCVR.
END.
    IF T-STRALP.AllowDthCvr THEN DO:
        FOR EACH ALPINSCVR WHERE alpinscvr.pol_SerNo   = T-POLCOM.Pol_SerNo
                             AND alpinscvr.pin         = T-POLCOM.InsPIN
                           NO-LOCK:
            CREATE T-ALPINSCVR.
            BUFFER-COPY ALPINSCVR TO T-ALPINSCVR.
        END.
        FIND ALPINSCVR WHERE alpinscvr.pol_SerNo   = T-POLCOM.Pol_SerNo
                        AND alpinscvr.pin         = T-POLCOM.InsPIN
                        AND alpinscvr.Cover       = T-STRALP.DeathCoverCode
                        AND alpinscvr.CvrOption   = "" NO-LOCK NO-ERROR.
        IF NOT AVAILABLE ALPINSCVR THEN DO:
           CREATE T-ALPINSCVR.
           ASSIGN T-alpinscvr.pol_SerNo   = T-POLCOM.Pol_SerNo
                  T-alpinscvr.pin         = T-POLCOM.InsPIN
                  T-alpinscvr.Cover       = T-STRALP.DeathCoverCode
                  T-alpinscvr.CvrOption   = "".
        END.

    END.
    */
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

  {&OPEN-QUERY-FIXED-FRAME}
  GET FIRST FIXED-FRAME.
  DISPLAY LLL_Amendment LC_Product LC_curdesc 
      WITH FRAME FIXED-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE T-POLCOM THEN 
    DISPLAY T-POLCOM.Rec_Type T-POLCOM.PIN T-POLCOM.PolicyName T-POLCOM.Policy_No 
          T-POLCOM.Policy_Seq T-POLCOM.Product T-POLCOM.Proposal 
          T-POLCOM.Cur_Code T-POLCOM.Inception T-POLCOM.Expiry 
          T-POLCOM.Next_Premium 
      WITH FRAME FIXED-FRAME IN WINDOW MAIN-WIN.
  ENABLE T-POLCOM.Rec_Type LLL_Amendment Bn_Validate B_Reports B_HELP B_Done 
         RECT-149 RECT-3 RECT-4 
      WITH FRAME FIXED-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-FIXED-FRAME}
  VIEW FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseVariables MAIN-WIN 
PROCEDURE InitialiseVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD_DATE           AS DATE  NO-UNDO.
DEF VAR LI_AGE            AS INT   NO-UNDO.
DEF VAR LI_MAX            AS INT   NO-UNDO.
DEF VAR LD_ADD_SUBR       AS DEC   NO-UNDO.
DEF VAR LArate            AS DEC   NO-UNDO.
DEF VAR LWrate            AS DEC   NO-UNDO.
DEF VAR LI_ADD_SUBRYR     AS INT   NO-UNDO.

DO WITH FRAME FIXED-FRAME:  
    /* CLEAN TEMP TABLES */
    FOR EACH T-POLCOM:
        DELETE T-POLCOM.
    END.
    FOR EACH T-ALPDPND:
        DELETE T-ALPDPND.
    END.
    FOR EACH T-SMAALP:
        DELETE T-SMAALP.
    END.
    FOR EACH T-ALPINS1:
        DELETE T-ALPINS1.
    END.
    FOR EACH T-ALPINS2:
        DELETE T-ALPINS2.
    END.
    FOR EACH T-ALPINS3:
        DELETE T-ALPINS3.
    END.
    FOR EACH T-POLSPCL:
        DELETE T-POLSPCL.
    END.
    FOR EACH T-PRODFUND:
        DELETE T-PRODFUND.
    END.                                    
    FOR EACH T-ALPTRM:
        DELETE T-ALPTRM.
    END. 

    /* POLCOM RECORD */
    CREATE T-POLCOM.
    BUFFER-COPY POLCOM TO T-POLCOM.
    FIND CURRENT T-POLCOM NO-WAIT NO-ERROR.
    
    /* ALPDPND RECORDS */
    FOR EACH ALPDPND WHERE ALPDPND.Pol_SerNo = T-POLCOM.POL_SERNO NO-LOCK:
        ASSIGN LI_MAX = ALPDPND.Dp_Schl_Term_Age.
        CREATE T-ALPDPND.
        BUFFER-COPY ALPDPND TO T-ALPDPND.
    END.

/*     FOR EACH POLSPCL WHERE POLSPCL.POL_SERNO = POLCOM.POL_SERNO   */
/*                        AND POLSPCL.RecType   = "9"   /* Error */  */
/*                        :                                          */
/*         DELETE POLSPCL.                                           */
/*     END.                                                          */

    /* SMAALP RECORD*/
    CREATE T-SMAALP.
    FIND SMAALP WHERE SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo 
                      NO-LOCK NO-ERROR.
    IF AVAILABLE SMAALP THEN DO:
       BUFFER-COPY SMAALP TO T-SMAALP.
       
    END.
    ELSE DO:
        ASSIGN T-smaalp.pol_SerNo    = T-POLCOM.Pol_SerNo
               T-SMAALP.Pol_year     = 1
               T-smaalp.PrmFnd       = "0" + "|" + "=" + "|" +
                                       "" + "|" + ""  + "|" + "|" + "|" + "|" + "|".
               T-smaalp.bstFnd       = "".
               
        IF PRODUCT.ULPRODUCT THEN DO:
            FOR EACH PRFIPROF WHERE PRFIPROF.Product = Lc_FleetMain
                                AND PRFIPROF.Str_No  = Li_FleetStrNo
                                AND PRFIPROF.ProfileStatus = "" NO-LOCK:
                FIND funds WHERE funds.fundcode = entry(1,PRFIPROF.FundsList,",") NO-LOCK NO-ERROR.
                IF AVAILABLE funds AND FUNDS.Cur_Code = t-polcom.cur_code THEN DO:
                   ASSIGN T-smaalp.PrmFnd = TRIM(STRING(PRFIPROF.ProfileNo)) + "|" + "=" + "|" +
                                            PRFIPROF.FundsList + "|" + PRFIPROF.FundsPct  + "|" +
                                            "|" + "|" + "|" + "|".
                   ASSIGN T-smaalp.bstFnd = TRIM(STRING(PRFIPROF.ProfileNo)) + "|" + "=" + "|" +
                                            PRFIPROF.FundsList + "|" + PRFIPROF.FundsPct  + "|" +
                                            "|" + "|" + "|" + "|".
                   LEAVE.
                END.
            END.
        END.
    END.
    IF T-SMAALP.TRMP_PIN > 0 THEN DO:
       ASSIGN T-POLCOM.ANL_PREMIUM = POLCOM.ANL_PREMIUM - T-SMAALP.TRMP_ANLPRM
              T-POLCOM.NET_FRQ     = POLCOM.NET_FRQ     - T-SMAALP.TRMP_FRQPRM.
    END.
    ASSIGN T-smaalp.Fleet_Main  = Lc_FleetMain
           T-smaalp.Fleet_Strno = Li_FleetStrNo.

    FIND FIRST ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = T-POLCOM.Pol_SerNo 
                           AND ALPINSCVR.COVER     = {&PTD_CVR_CODE}
                           AND ALPINSCVR.PIN      <> T-SMAALP.TRMP_PIN
                           NO-LOCK NO-ERROR.
    ASSIGN T-SMAALP.CVR_DTHPTD  = (IF AVAILABLE ALPINSCVR THEN ENTRY(1,ALPINSCVR.CVROPTION) ELSE "*").
    FIND FIRST ALPINSCVR WHERE ALPINSCVR.pol_SerNo = T-POLCOM.pol_SerNo 
                           AND ALPINSCVR.COVER     = {&ACC_CVR_CODE} 
                           NO-LOCK NO-ERROR.
    ASSIGN T-SMAALP.CVR_PTDACC   = (IF AVAILABLE ALPINSCVR AND NUM-ENTRIES(ALPINSCVR.CVROPTION) > 1 
                                    THEN ENTRY(2,ALPINSCVR.CVROPTION) ELSE "*")
           T-SMAALP.CVR_DTHACC   = (AVAILABLE ALPINSCVR)
           T-SMAALP.CVR_ACC_RATE = (IF AVAILABLE ALPINSCVR THEN ALPINSCVR.CvrRate ELSE 0).
    
    ASSIGN LARATE = T-SMAALP.ACC_RATE.
    IF T-SMAALP.CVR_DTHACC AND T-SMAALP.CVR_PTDACC <> "*" THEN ASSIGN LARATE = T-STRALP.AccdRateDPTD.
    ELSE IF T-SMAALP.CVR_DTHACC THEN ASSIGN LARATE = T-STRALP.AccdRateDth.

    FIND FIRST ALPINSCVR WHERE ALPINSCVR.pol_SerNo = T-POLCOM.pol_SerNo 
                           AND ALPINSCVR.COVER     = {&WAR_CVR_CODE} 
                           NO-LOCK NO-ERROR.    
    ASSIGN T-SMAALP.CVR_PTDWAR   = (IF AVAILABLE ALPINSCVR AND NUM-ENTRIES(ALPINSCVR.CVROPTION) > 1
                                    THEN ENTRY(2,ALPINSCVR.CVROPTION) ELSE "*")
           T-SMAALP.CVR_DTHWAR   = (AVAILABLE ALPINSCVR)
           T-SMAALP.CVR_WAR_RATE = (IF AVAILABLE ALPINSCVR THEN ALPINSCVR.CvrRate ELSE 0).

    ASSIGN LWRATE = T-SMAALP.WAR_RATE.
    IF T-SMAALP.CVR_DTHWAR AND T-SMAALP.CVR_PTDWAR <> "*" THEN ASSIGN LWRATE = T-STRALP.WarRateDPTD.
    ELSE IF T-SMAALP.CVR_DTHWAR THEN ASSIGN LWRATE = T-STRALP.WarRateDeath.
    
    ASSIGN T-SMAALP.MAX_CHILD   = LI_MAX.

    /*** Product Special Code Starts Here *****/
    RUN lib\GetCYDes.p (T-POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LC_CurDesc       = ENTRY(1,LC_work)
           LC_Product       = PRODUCT.Prod_Desc
           LLL_Amendment    = (T-POLCOM.Rec_Type = "0" AND T-SMAALP.PLAMD).
    
    IF LLL_Amendment THEN ASSIGN LC_WORK = "Policy Amendment".
    ELSE IF T-POLCOM.Rec_Type = "0" THEN ASSIGN LC_WORK = "New Business Proposal".
    ELSE IF T-POLCOM.Rec_Type = "1" THEN ASSIGN LC_WORK = "Most Recent Policy".
    ELSE ASSIGN LC_WORK = "Policy History".
    
    ASSIGN MAIN-WIN:TITLE = LC_Work + " - " + PRODUCT.Prod_Desc.
    
    IF NOT LLL_AMENDMENT THEN ASSIGN T-SMAALP.AgeCompMthod = T-STRALP.AgeCmpMethod.
    
    IF NOT LLL_AMENDMENT OR T-SMAALP.War_max = 0 THEN 
       ASSIGN T-SMAALP.War_max      = T-STRALP.WarMaxAmt.

    /* ALPINS RECORDS */
    CREATE T-alpins1.
    FIND ALPINS WHERE ALPINS.POL_SERNO = T-POLCOM.POL_SERNO 
                  AND ALPINS.PIN       = T-POLCOM.INSPIN
                      NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ALPINS THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = T-POLCOM.InsPIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          MESSAGE "Insured PIN " + TRIM(STRING(T-POLCOM.InsPIN, ">>>>>>>9")) + " Not Found!".
       END.
       ELSE DO:
           ASSIGN LD_DATE = ?
                  LD_DATE = (IF NOT LLL_AMENDMENT AND PC_ACTION <> "VIEW" 
                             THEN DATE(PERSONS.DOB_Month, PERSONS.DOB_Day, PERSONS.DOB_Year) 
                             ELSE alpins.InsDOB ) NO-ERROR.
           IF LD_DATE = ? THEN DO:
              MESSAGE "Insured's Personal Record has no Birthdate!".
           END.
           ASSIGN T-alpins1.pol_SerNo   = T-POLCOM.Pol_SerNo
                  T-alpins1.pin         = T-POLCOM.InsPIN
                  T-alpins1.InsDOB      = LD_DATE
                  T-alpins1.Gender      = (IF LOOKUP(PERSONS.Gender,"M,F") > 0 THEN PERSONS.Gender ELSE "M")
                  T-alpins1.Prof_Code   = PERSONS.Prof_Code.
           IF LD_DATE <> ? THEN DO:
               RUN lib\CMP-Age.p (T-ALPINS1.InsDob, T-POLCOM.Inception, 
                                  T-SMAALP.AgeCompMthod,OUTPUT LI_Age).
               ASSIGN T-ALPINS1.InsAge = MAX(LI_AGE,1). /*LI_AGE 22-11-06 R.S */
           END.
       END.
       FIND CURRENT T-ALPINS1 NO-LOCK NO-ERROR.
    END.
    ELSE DO:
       BUFFER-COPY ALPINS TO T-ALPINS1.
    END.
    RUN Init_Substr({&DEATH_CVR_CODE} , T-ALPINS1.PIN , OUTPUT T-ALPINS1.ADD_SUBR, 
                     OUTPUT T-ALPINS1.ADD_SUBRYR, OUTPUT T-ALPINS1.DTH_SUBR).
    RUN Init_Substr({&PTD_CVR_CODE} , T-ALPINS1.PIN , OUTPUT LD_ADD_SUBR, 
                     OUTPUT LI_ADD_SUBRYR, OUTPUT T-ALPINS1.PTD_SUBR).
    RUN Init_Substr({&ACC_CVR_CODE} , T-ALPINS1.PIN , OUTPUT LD_ADD_SUBR, 
                     OUTPUT LI_ADD_SUBRYR, OUTPUT T-ALPINS1.ACC_SUBR).

    IF LARATE < T-SMAALP.ACC_RATE THEN
       ASSIGN T-ALPINS1.ACC_SUBR = /*T-ALPINS1.ACC_SUBR + */ (T-SMAALP.CVR_ACC_RATE - LARATE).

    RUN Init_Substr({&WAR_CVR_CODE} , T-ALPINS1.PIN , OUTPUT LD_ADD_SUBR, 
                     OUTPUT LI_ADD_SUBRYR, OUTPUT T-ALPINS1.WAR_SUBR).

    IF LWRATE < T-SMAALP.WAR_RATE THEN
       ASSIGN T-ALPINS1.WAR_SUBR = /*T-ALPINS1.WAR_SUBR + */ (T-SMAALP.CVR_WAR_RATE - LWRATE).

    IF T-STRALP.JointLife THEN DO:
       CREATE T-alpins2.
       FIND ALPINS WHERE ALPINS.POL_SERNO =  T-POLCOM.POL_SERNO 
                     AND ALPINS.PIN       <> T-POLCOM.INSPIN
                     AND ALPINS.PIN       <> T-SMAALP.Trmp_PIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ALPINS THEN DO:
          ASSIGN T-alpins2.pol_SerNo   = T-POLCOM.Pol_SerNo
                 T-alpins2.Pin         = 0.
          FIND CURRENT T-ALPINS2 NO-LOCK NO-ERROR.
       END.
       ELSE DO:
          BUFFER-COPY ALPINS TO T-ALPINS2.
       END.
       IF T-ALPINS2.PIN <> 0  THEN DO:
            RUN Init_Substr({&DEATH_CVR_CODE} , T-ALPINS2.PIN , OUTPUT T-ALPINS2.ADD_SUBR, 
                             OUTPUT T-ALPINS2.ADD_SUBRYR, OUTPUT T-ALPINS2.DTH_SUBR).
            RUN Init_Substr({&PTD_CVR_CODE} , T-ALPINS2.PIN , OUTPUT LD_ADD_SUBR, 
                             OUTPUT LI_ADD_SUBRYR, OUTPUT T-ALPINS2.PTD_SUBR).
            RUN Init_Substr({&ACC_CVR_CODE} , T-ALPINS2.PIN , OUTPUT LD_ADD_SUBR, 
                             OUTPUT LI_ADD_SUBRYR, OUTPUT T-ALPINS2.ACC_SUBR).

            IF LARATE < T-SMAALP.ACC_RATE THEN
               ASSIGN T-ALPINS2.ACC_SUBR = /*T-ALPINS2.ACC_SUBR +*/ (T-SMAALP.CVR_ACC_RATE - LARATE).

            RUN Init_Substr({&WAR_CVR_CODE} , T-ALPINS2.PIN , OUTPUT LD_ADD_SUBR, 
                             OUTPUT LI_ADD_SUBRYR, OUTPUT T-ALPINS2.WAR_SUBR).

            IF LWRATE < T-SMAALP.WAR_RATE THEN
               ASSIGN T-ALPINS2.WAR_SUBR = /*T-ALPINS2.WAR_SUBR +*/ (T-SMAALP.CVR_WAR_RATE - LWRATE).
       END.
    END.

    /* Tremplin */    
    IF T-STRALP.AllowTrmp THEN DO:
       CREATE T-ALPINS3.              
       FIND ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo 
                     AND ALPINS.PIN       = T-SMAALP.Trmp_PIN NO-LOCK NO-ERROR.
       IF AVAIL ALPINS THEN DO:
           BUFFER-COPY ALPINS TO T-ALPINS3.
           RUN Init_Substr({&DEATH_CVR_CODE} , T-ALPINS3.PIN , OUTPUT T-ALPINS3.ADD_SUBR, 
                             OUTPUT T-ALPINS3.ADD_SUBRYR, OUTPUT T-ALPINS3.DTH_SUBR).
           RUN Init_Substr({&PTD_CVR_CODE} , T-ALPINS3.PIN , OUTPUT LD_ADD_SUBR, 
                             OUTPUT LI_ADD_SUBRYR, OUTPUT T-ALPINS3.PTD_SUBR).

           /*ASSIGN T-ALPINS3.TRMP_PIN       = T-SMAALP.TRMP_PIN      
                  T-ALPINS3.TRMP_PRD       = T-SMAALP.TRMP_PRD      
                  T-ALPINS3.TRMP_SIAmt     = T-SMAALP.TRMP_SIAmt    
                  T-ALPINS3.TRMP_SARAmt    = T-SMAALP.TRMP_SARAmt   
                  T-ALPINS3.TRMP_AnlPrm    = T-SMAALP.TRMP_AnlPrm   
                  T-ALPINS3.TRMP_FRQPrm    = T-SMAALP.TRMP_FRQPrm   
                  T-ALPINS3.TRMP_AgeCmpMth = T-SMAALP.Trmp_AgeCmpMethod.*/
       END.
       ELSE DO:
           ASSIGN T-ALPINS3.Pol_SerNo   = T-POLCOM.Pol_SerNo
                  T-ALPINS3.PIN         = 0.       
       END.

       FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = T-POLCOM.Pol_SerNo
                        AND ALPINSCVR.PIN       = T-ALPINS3.PIN
                        AND ALPINSCVR.Cover     = {&DEATH_CVR_CODE} NO-LOCK NO-ERROR.
       ASSIGN T-ALPINS3.TRMP_SIAmt = 0.
       IF AVAIL ALPINSCVR THEN DO: 
           ASSIGN T-ALPINS3.TRMP_SIAmt = ALPINSCVR.SI_Amt. 
       END.                                    

       FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = T-POLCOM.Pol_SerNo 
                        AND ALPINSCVR.PIN       = T-SMAALP.TRMP_PIN
                        AND ALPINSCVR.Cover     = {&PTD_CVR_CODE} NO-LOCK NO-ERROR.
       IF AVAIL ALPINSCVR THEN DO:
           ASSIGN T-ALPINS3.TRMP_CVRDTHPTD = ENTRY(1,ALPINSCVR.CvrOpt).
       END.

       FIND CURRENT T-ALPINS3 NO-LOCK NO-ERROR.
    END.

    ASSIGN T-SMAALP.CVR_ACC_RATE = LARATE
           T-SMAALP.ACC_RATE     = LARATE
           T-SMAALP.CVR_WAR_RATE = LWRATE
           T-SMAALP.WAR_RATE     = LWRATE.

    /* POLSPCL RECORDS */
    CREATE T-POLSPCL.
    FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = T-POLCOM.Pol_SerNo
                   AND POLSPCL.RecType     = "8"   /* Beneficiary */
                   AND POLSPCL.RecNo       = 1 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLSPCL THEN DO:
       ASSIGN T-POLSPCL.Pol_SerNo   = T-POLCOM.Pol_SerNo
              T-POLSPCL.RecType     = "8"   /* Beneficiary */
              T-POLSPCL.RecNo       = 1.
       FIND CURRENT T-POLSPCL NO-LOCK NO-ERROR.
    END.
    ELSE DO:
       BUFFER-COPY POLSPCL TO T-POLSPCL.
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                      AND POLSPCL.RecType   = "T"   /* Beneficiary */
                      AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
       IF AVAILABLE POLSPCL THEN DO:
          CREATE T-POLSPCL.
          BUFFER-COPY POLSPCL TO T-POLSPCL.
       END.
    END.
    FIND CURRENT T-SMAALP SHARE-LOCK NO-ERROR.
    
    /*FOR TERM ONLY*/
    CREATE T-ALPTRM.
    FIND ALPTRM WHERE ALPTRM.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF AVAILABLE ALPTRM THEN DO:
        BUFFER-COPY ALPTRM TO T-ALPTRM.
    END.
    ELSE ASSIGN T-ALPTRM.POL_SERNO = POLCOM.POL_SERNO
                T-ALPTRM.TRM_param = "RENEW = NO|".

END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialize MAIN-WIN 
PROCEDURE Initialize :
/*------------------------------------------------------------------------------
  Purpose:   Here we do the following:
             - Create the control
             - Get the font handle used by dummy button
             - Set font of tab control to font of dummy button
             - Add tabs 1,2,3 (Tab id's are 0 based)
             - Run first tab window procedure.  
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE VARIABLE tr_hFont AS INTEGER NO-UNDO.
DEF VAR LC_HANDLE       AS CHAR     NO-UNDO. /*THIS IS FOR SECURITY OF THE TABS */
DEF VAR LC_ACTION       AS CHAR     NO-UNDO.
DEF VAR LC_VARACTION    AS CHAR     NO-UNDO.
DEF VAR LC_EnableProg   AS CHAR     NO-UNDO.

  IF hTabControl > 0 THEN RETURN.
  RUN CreateWindowExA(0,
                      {&WC_TABCONTROL},
                      "",
                      {&WS_CHILD} + {&WS_VISIBLE},
                      0,
                      0,
                      FRAME MAIN-FRAME:WIDTH-PIXELS,
                      FRAME MAIN-FRAME:HEIGHT-PIXELS,
                      FRAME MAIN-FRAME:HWND,
                      0,0,0,OUTPUT hTabControl).

  /* Get the font handle of dummy button */                    
  RUN SendMessageA({&Bn_PROG}:HWND IN FRAME FIXED-FRAME,
                   {&WM_GETFONT},
                   0,0,OUTPUT tr_hFont).
                   
  /* Set tab font to font from previous call */  
  
  RUN SendMessageA(hTabControl,
                   {&WM_SETFONT},
                   tr_hFont,
                   0,OUTPUT tr_hFont).
  ASSIGN LC_EnableProg = "Insured".
  /* Add the tabs */
  FOR EACH {&TAB_TABLE} WHERE {&TAB_KEY} = {&WORK_KEY} NO-LOCK BREAK BY {&TAB_ORDER}:
          IF LC_TABDIS <> "" AND INDEX(LC_TABDIS,{&TAB_LABEL}) = 0 THEN NEXT.
/*           ADDTAB({&TAB_LABEL},{&TAB_ORDER}).                     */
/*           ASSIGN LC_PRG_LST = LC_PRG_LST + "^" + {&TAB_PROGRAM}. */
          /* for KMP when we want only the user to enter the insured TAB*/
          ASSIGN LC_ACTION    = (IF t-stralp.prefixcode = "KMP" AND LOOKUP({&TAB_LABEL},LC_EnableProg) = 0  THEN "VIEW" ELSE pc_action) 
                 LC_VARACTION = (IF t-stralp.prefixcode = "KMP" AND LOOKUP({&TAB_LABEL},LC_EnableProg) = 0  THEN "VIEW" ELSE pc_action). 

          /*ASSIGN LC_ACTION     = PC_ACTION
                 LC_VARACTION  = PC_ACTION.*/

          RUN Chk_Access({&TAB_LABEL},LC_VARACTION,OUTPUT LC_HANDLE).
          IF RETURN-VALUE <> "" OR ENTRY(1,LC_HANDLE) <> "1" THEN DO: /*ASSIGN LC_ACTION = "View".*/
              IF PC_ACTION = "VIEW" THEN NEXT.
              ELSE DO:
                  ASSIGN LC_VARACTION = "VIEW".
                  RUN Chk_Access({&TAB_LABEL},LC_VARACTION,OUTPUT LC_HANDLE).
                  IF RETURN-VALUE <> "" OR ENTRY(1,LC_HANDLE) <> "1" THEN NEXT.
                  ASSIGN LC_ACTION = LC_VARACTION.
              END.
          END.
          ADDTAB({&TAB_LABEL},{&TAB_ORDER}).
          ASSIGN LC_PRG_LST = LC_PRG_LST + "^" + {&TAB_PROGRAM}.
          ASSIGN LC_PRG_ACT = LC_PRG_ACT + "^" + LC_ACTION.
  END.
  ASSIGN LC_PRG_LST = SUBSTR(LC_PRG_LST,2)
         LC_PRG_ACT = SUBSTR(LC_PRG_ACT,2).
  RUN lib\CanDoIt.p  ("PolCom","CanPrint",OUTPUT LL_CanPrint).

  /* Run first tab procedure */
  RUN Update_Button.
  RUN RunProgram(1).
  /*RUN Update_Button.*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Init_Substr MAIN-WIN 
PROCEDURE Init_Substr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEFINE INPUT  PARAMETER PC_MAINCOVER AS CHAR     NO-UNDO.
    DEFINE INPUT  PARAMETER PI_PIN       AS INT      NO-UNDO.
    DEFINE OUTPUT PARAMETER PD_ADDSUB    AS DEC      NO-UNDO.
    DEFINE OUTPUT PARAMETER PI_ADDSUBYR  AS INT      NO-UNDO.  
    DEFINE OUTPUT PARAMETER PD_SUB       AS DEC      NO-UNDO.
    
        FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = T-POLCOM.Pol_SerNo
                         AND ALPINSCVR.PIN       = PI_PIN 
                         AND ALPINSCVR.COVER     = PC_MAINCOVER
                         NO-LOCK NO-ERROR.

        IF NOT AVAILABLE ALPINSCVR THEN DO:
            IF PC_MAINCOVER = {&DEATH_CVR_CODE} THEN ASSIGN PD_ADDSUB    = 0
                                                            PI_ADDSUBYR  = 0.
            ASSIGN PD_SUB   = 0.
        END.
        ELSE DO:
            IF PC_MAINCOVER = {&DEATH_CVR_CODE} THEN ASSIGN PD_ADDSUB    = alpinscvr.Add_Subr  
                                                            PI_ADDSUBYR  = alpinscvr.Add_Subryr.
            ASSIGN PD_SUB   = alpinscvr.CvrSubr.
        END.
       
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE loadStr MAIN-WIN 
PROCEDURE loadStr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/* MESSAGE "BFR: "  cFleetMain SKIP iFleetStrNo.  */
    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT Lc_FleetMain,OUTPUT Li_FleetStrNo).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
/* MESSAGE "AFTER: " cFleetMain SKIP iFleetStrNo.  */
    RUN INSUR\PROD\ALPGETSTR.P (Lc_FleetMain,Li_FleetStrNo,"LstCur","",output lc_work).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    IF LOOKUP(polcom.Cur_Code,LC_WORK) = 0 THEN DO:
       RETURN "Currency Not Defined under Product Strategy".
    END.
    for each T-STRALP:
        delete T-STRALP.
    end.
    CREATE  T-STRALP.
    ASSIGN  T-STRALP.Product = Lc_FleetMain + "/" + TRIM(STRING(POLCOM.POL_SERNO)) + (IF LC_profil <> "" THEN "/" + LC_profil ELSE "")
            T-STRALP.Str_No  = Li_FleetStrNo
            T-STRALP.LstCur  = polcom.Cur_Code.
    RELEASE T-STRALP.
    RUN INSUR\PROD\ALPFILLSTR.P.
    IF RETURN-VALUE <> "" THEN RETURN "Could Not Get Product Strategy".
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PreMainBlock MAIN-WIN 
PROCEDURE PreMainBlock :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME FIXED-FRAME:
    RUN loadstr.
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE RETURN-VALUE.
        RETURN RETURN-VALUE.
    END.
    ASSIGN PC_GKEY = T-STRALP.PrefixCode
           PI_polserno = POLCOM.POL_SERNO.
    RUN InitialiseVariables.
    IF RETURN-VALUE <> "" THEN do:
       MESSAGE RETURN-VALUE.
        RETURN "ERROR".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE printpolicyalp MAIN-WIN 
PROCEDURE printpolicyalp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Report      AS CHAR NO-UNDO.
DEF VAR LC_Library     AS CHAR NO-UNDO.
DEF VAR LC_Filter      AS CHAR NO-UNDO.
DEF VAR LC_WordHdr     AS CHAR NO-UNDO.
DEF VAR LC_WordDoc     AS CHAR NO-UNDO.
DEF VAR LC_Lang        AS CHAR NO-UNDO.
DEF VAR LL_Exists      AS LOG  NO-UNDO.
DEF VAR LC_Sar_Code    AS CHAR NO-UNDO.
DEF VAR cOption        AS CHAR NO-UNDO.
DEF VAR LL_Work        AS LOG  NO-UNDO.
DEF VAR cHeaderProgram AS CHAR NO-UNDO.
DEF VAR cLabel         AS CHAR NO-UNDO.
DEF VAR LC_DocType     AS CHAR NO-UNDO.
DEF VAR li_entry       AS INT  NO-UNDO.
DEF VAR li_subserno    AS INT  NO-UNDO.
DEF VAR LC_Program     AS char NO-UNDO.

DO:
   ASSIGN LL_Work       = NO
          LC_DocType    = "01"
          cLabel        = "Print Contract".
   IF polcom.rec_type = "0" THEN ASSIGN LC_DocType = "00"
                                        cLabel     = "Print Offer".
   MESSAGE "Sure you want to " cLabel "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".

   ASSIGN LC_Program = "insur\reports\pre-polprint.p"
          li_subserno = (IF AVAILABLE subfyl THEN subfyl.sub_serno ELSE 0).
   ASSIGN LC_Program = GetProgram(LC_Program, GL_Develop).

   RUN VALUE(LC_program) (polcom.pol_serno,li_subserno, OUTPUT LC_filter, OUTPUT LC_library, OUTPUT LC_Report).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE RETURN-VALUE.
      RETURN "".
   END.
/*MESSAGE LC_library SKIP LC_Report.*/
   RUN util\R-Print.w (LC_Library,    /* Library Name */
                       LC_Report,     /* Report Name */
                       "Policy/Endorsement Printing...",
                       "O",           /* Override Filter */
                       LC_Filter,     /* Filter */
                       "",            /* Parameters */
                       0).            /* #Copies */
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not print Contract!".
      RETURN "".
   END.
   IF polcom.rec_type = "0" AND polcom.pol_serno > 0 THEN RUN printtechalp.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE printtechalp MAIN-WIN 
PROCEDURE printtechalp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Report      AS CHAR NO-UNDO.
DEF VAR LC_Library     AS CHAR NO-UNDO.
DEF VAR LC_program     AS CHAR NO-UNDO.
DEF VAR LC_Filter      AS CHAR NO-UNDO.
DEF VAR LL_Work        AS LOG  NO-UNDO.
DEF VAR li_subserno    AS INT  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LL_Work       = NO.
   MESSAGE "Do you want to print technical sheet?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".

   ASSIGN LC_Program = "insur\reports\pre-techprint.p"
          li_subserno = (IF AVAILABLE subfyl THEN subfyl.sub_serno ELSE 0).
   ASSIGN LC_Program = GetProgram(LC_Program, GL_Develop).

   RUN VALUE(LC_program) (polcom.pol_serno,li_subserno, OUTPUT LC_filter, OUTPUT LC_library, OUTPUT LC_Report).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE RETURN-VALUE.
      RETURN "".
   END.

   RUN util\R-Print.w (LC_Library,    /* Library Name */
                       LC_Report,     /* Report Name */
                       "Technical Sheet Printing...",
                       "O",           /* Override Filter */
                       LC_Filter,     /* Filter */
                       "",            /* Parameters */
                       0).            /* #Copies */
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Could not print Technical Sheet!".
      RETURN "".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcMsg MAIN-WIN 
PROCEDURE ProcMsg :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
&SCOPED-DEFINE WM_LBUTTONDOWN 513
&SCOPED-DEFINE WM_LBUTTONUP   514
&SCOPED-DEFINE WM_KEYUP       257
&SCOPED-DEFINE WM_KEYDOWN     256
&SCOPED-DEFINE TCM_GETCURSEL  4875

DEFINE INPUT PARAMETER PM_strMsg AS MEMPTR NO-UNDO.
DEFINE VARIABLE iTabIndex AS INTEGER NO-UNDO.
 KEY-LOOP:
 DO TRANSACTION:
 
 CASE GET-LONG(PM_strMsg,5): /* Case on message Id. Handle mouse and keyboard */ 
   WHEN {&WM_LBUTTONDOWN} OR
   WHEN {&WM_LBUTTONUP}   OR
   WHEN {&WM_KEYUP}       OR
   WHEN {&WM_KEYDOWN}     THEN DO:
        /* Get selected tab index */
/*        MESSAGE hTabControl SKIP      */
/*                {&TCM_GETCURSEL} SKIP */
/*            ITABINDEX.                */
        
        RUN SendMessageA(hTabControl,
                         {&TCM_GETCURSEL},
                         0,0,OUTPUT iTabIndex).
/*         MESSAGE ITABINDEX. */
        /* Run window procedure for selected tab id */
        
        IF iCurTab = iTabIndex AND VALID-HANDLE(hTabProc) THEN LEAVE.
        IF VALID-HANDLE(hTabProc) THEN APPLY "CLOSE":U TO hTabProc.
        RUN RunProgram(iTabIndex + 1).
        ASSIGN iCurTab = iTabIndex.
   END.
END CASE.
 END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RunProgram MAIN-WIN 
PROCEDURE RunProgram :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF INPUT PARAMETER PI_TABINDEX     AS INT      NO-UNDO.
    DEF VAR             LC_PROG         AS CHAR     NO-UNDO.
    DEF VAR             LC_ACTION       AS CHAR     NO-UNDO.
    IF NUM-ENTRIES(LC_PRG_LST,"^") < (PI_TABINDEX) OR ENTRY(PI_TABINDEX,LC_PRG_LST,"^") = "" THEN RETURN "".
    ASSIGN LC_PROG      = TRIM(ENTRY(PI_TABINDEX,LC_PRG_LST,"^"))
           LC_ACTION    = TRIM(ENTRY(PI_TABINDEX,LC_PRG_ACT,"^")).
    ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
    APPLY "ENTRY" TO CURRENT-WINDOW.
    run value(getprogram(LC_PROG,YES)) PERSISTENT SET hTabProc  (THIS-PROCEDURE,LC_ACTION).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Save-Validate MAIN-WIN 
PROCEDURE Save-Validate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LL_RECMODIFIED = NO.
RUN INSUR\PROD\ALP\SAVE-VALIDATE.P(LC_TABDIS).
RETURN "".
/*
DEF VAR PC_MESSAGE      AS CHAR     NO-UNDO.
DEF VAR PI_NUMBER       AS INT      NO-UNDO.
DEF VAR LC_PROG         AS CHAR     NO-UNDO.
DEF VAR LC_msg          AS CHAR     NO-UNDO.

IF LC_TABDIS = "" THEN DO:
    ASSIGN LC_PROG = "INSUR\PROD\ALP\SAVE-" + TRIM(T-STRALP.PrefixCode) + ".P".
    RUN VALUE(LC_PROG).
    IF RETURN-VALUE <> "" THEN DO:
       ASSIGN LC_msg = RETURN-VALUE.
       RUN insur\prod\alp\UpdateError.p (T-POLCOM.Pol_SerNo,LC_msg).
       RUN util\viewedit.w("Errors Occured While Saving","Please correct these errors before saving",LC_msg).
       RETURN LC_msg.
    END.
    
    ASSIGN LL_RECMODIFIED = NO.
    RUN INSUR\PROD\ALP\KYN-VAL.P("",OUTPUT PC_MESSAGE).
    IF PC_MESSAGE <> ""  THEN DO:
       ASSIGN LC_msg = PC_MESSAGE.
       RUN insur\prod\alp\UpdateError.p (T-POLCOM.Pol_SerNo,LC_msg).
       RUN util\viewedit.w("Errors Occured after Saving","Please correct these errors ",PC_MESSAGE).
       RETURN LC_msg.
    END.
    
    /***** we have to remove the set-wait-state in precompute!!!!!!!!! **********/
        RUN INSUR\PROD\ALP\PRECOMPUT.P(T-POLCOM.Pol_SerNo,TRUE,"","1").
        IF RETURN-VALUE <> "" THEN DO:
           ASSIGN LC_msg = RETURN-VALUE.
           RUN insur\prod\alp\UpdateError.p (T-POLCOM.Pol_SerNo,LC_msg).
           RUN util\viewedit.w("Errors Occured While Computing Technical data","Please correct these errors then try again",LC_msg).
           RETURN LC_msg.
        END.
    RUN insur\prod\alp\UpdateError.p (T-POLCOM.Pol_SerNo,"").
END.
ELSE DO:
    CASE LC_TABDIS:
        WHEN "FUNDS" THEN DO:
            FIND SMAALP WHERE SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo 
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE SMAALP THEN DO:
                IF LOCKED SMAALP THEN MESSAGE "Subject Mattered Assured Is Locked".
                ELSE MESSAGE "Subject Mattered Assured Is Not Available".
                RETURN "ERROR".
            END.
            ASSIGN smaalp.PrmFnd = T-smaalp.PrmFnd
                   smaalp.BstFnd = T-smaalp.BstFnd.
        END.
    END CASE.
END.
*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Button MAIN-WIN 
PROCEDURE Update_Button :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME fixed-frame:
    ASSIGN Bn_Validate:SENSITIVE = (PC_ACTION <> "VIEW")
           Bn_TCHTBL:VISIBLE     = (GL_DEVELOP OR LL_3UWMember)
           Bn_TCHTBL:SENSITIVE   = (GL_DEVELOP OR LL_3UWMember)
           B_Reports:SENSITIVE   = (GL_DEVELOP OR LL_CanPrint OR POLCOM.POL_SERNO < 0)
           Btn_ERRORS:SENSITIVE  = (CAN-FIND (FIRST POLSPCL WHERE  POLSPCL.Pol_SerNo = PI_PolSerNo
                                                              AND POLSPCL.RecType   = "9")).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION AddTab MAIN-WIN 
FUNCTION AddTab RETURNS LOGICAL
  (INPUT AT_cLabel AS CHARACTER,
   INPUT AT_iIndex AS INTEGER) :
/*------------------------------------------------------------------------------
  Purpose:  This function populates a mem pointer which contains information
            about the tab item to add.  The structure is 28 bytes, however we
            only need to access 3 sections of the structor as follows:
            - Flags . Indicates which values in the structure are valid
              (For us it is:  Text)
            - Take the text pointer value and place it into the structure
            - Set the size information for the lenght of text pointer to by
              TC_strText, into the structure.
            Then we send the message to the tab control.  
    Notes:  
------------------------------------------------------------------------------*/
  DEFINE VARIABLE TC_strItem AS MEMPTR  NO-UNDO.
  DEFINE VARIABLE TC_strText AS MEMPTR  NO-UNDO.
  DEFINE VARIABLE TC_lResult AS INTEGER NO-UNDO.
  
  
  
  IF AT_cLabel = "" OR AT_cLabel = ? THEN RETURN FALSE.
  SET-SIZE(TC_strText) = 0.
  SET-SIZE(TC_strText) = LENGTH(AT_cLabel) + 1.
  PUT-STRING(TC_strText,1) = AT_cLabel.

  SET-SIZE(TC_strItem) = 0.
  SET-SIZE(TC_strItem) = 28.
  PUT-LONG(TC_strItem,1) = {&TCIF_TEXT}.
  PUT-LONG(TC_strItem,13) = GET-POINTER-VALUE(TC_strText).
  PUT-LONG(TC_strItem,17) = LENGTH(AT_cLabel). 
  
  RUN SendMessageA(hTabControl,
                   {&TCM_INSERTITEMA},
                   AT_iIndex, /* Index */
                   GET-POINTER-VALUE(TC_strItem),
                   OUTPUT TC_lResult).
                   
  RETURN TRUE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION PeekMsg MAIN-WIN 
FUNCTION PeekMsg RETURNS LOGICAL
  (INPUT PM_strMsg AS MEMPTR,
   INPUT PM_hWnd   AS INTEGER) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEFINE VARIABLE PM_iResult AS INTEGER NO-UNDO.
  RUN PeekMessageA(PM_strMsg,PM_hWnd,255,515,0,OUTPUT PM_iResult).
  IF PM_iResult > 0 THEN RETURN TRUE.
  RETURN FALSE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

