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

&SCOPED-DEFINE MODULE           KYN-TRN        /* Change to desired module name*/
&SCOPED-DEFINE MODULE_DESC      "Kynetic Products Transactions "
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
&SCOPED-DEFINE ADD_TAB_HEADER  NO
/********************************************************************************************************/


{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */
{incl\DQ-LOOKUP.I}
/* SPECIAL VARIABLES DEFINITIONS:                                                    */
DEF VAR PC_GKEY     AS CHAR     NO-UNDO.
DEF VAR LC_PRG_LST  AS CHAR     NO-UNDO.
DEF VAR LC_PRG_ACT  AS CHAR     NO-UNDO.
/*ll_recmodified as init false changed to true in the modification of any 
  field from the tab programs*/
DEF NEW SHARED VAR LL_RECMODIFIED AS LOG NO-UNDO.

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
     /*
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
     */
     DEF PARAMETER BUFFER POLCOM    FOR POLCOM.
     DEF PARAMETER BUFFER ULPTRANS  FOR ULPTRANS.
     DEF VAR WIN-HANDLE     AS WIDGET-HANDLE    NO-UNDO.
    /* ASSIGN WIN-HANDLE = THIS-PROCEDURE:PREV-SIBLING.
    
     DEF PARAMETER BUFFER PERSONS   FOR PERSONS.
     DEF PARAMETER BUFFER PRODUCT   FOR PRODUCT.
     DEF PARAMETER BUFFER PRODSTR   FOR PRODSTR.
     DEF PARAMETER BUFFER SYSENV    FOR SYSENV.
     */
     DEF INPUT PARAMETER Pc_Action      AS CHAR             NO-UNDO.
     /*
     DEF INPUT PARAMETER WIN-HANDLE     AS WIDGET-HANDLE    NO-UNDO.
     */
&ELSE
     /*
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
      */
     
     DEF VAR WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
    
    /*ASSIGN WIN-HANDLE = ?.*/
     
     FIND POLCOM WHERE POLCOM.REC_TYPE = "1" AND polcom.product = "Kyn" 
                   AND POLCOM.POLicy_no = 34419 NO-ERROR.
     IF NOT AVAILABLE POLCOM THEN DO:
        FIND LAST POLCOM WHERE POLCOM.REC_TYPE = "1" AND POLCOM.PRODUCT = "KYN" NO-ERROR.
     END.
     IF NOT AVAILABLE POLCOM THEN DO:
        MESSAGE "At least One proposal must exist".
        RETURN "ERROR".
     END.
     /*
     FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
     FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
     FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                    AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
     FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
     */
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
DEFINE VARIABLE LH                      AS HANDLE  NO-UNDO.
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

/*DEFINE NEW SHARED TEMP-TABLE T-ALPINS1      NO-UNDO LIKE ALPINS.
DEFINE NEW SHARED TEMP-TABLE T-ALPINS2      NO-UNDO LIKE ALPINS.*/
DEFINE NEW SHARED TEMP-TABLE T-POLSPCL     NO-UNDO LIKE POLSPCL.
DEFINE NEW SHARED TEMP-TABLE T-ALPDPND     NO-UNDO LIKE ALPDPND.
DEFINE NEW SHARED TEMP-TABLE T-ULPTRANS    NO-UNDO LIKE ULPTRANS.
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL      NO-UNDO LIKE Subfyl.
DEFINE NEW SHARED TEMP-TABLE T-ALPSUBS     NO-UNDO LIKE ALPSubS.
DEFINE NEW SHARED TEMP-TABLE T-UNPAID      no-undo LIKE unpaid
    FIELD totalunpaid AS DEC.
    .

{insur\prod\alp\TRANSACTIONS\ulptrans.i "new"}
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
DEF VAR LC_type             AS CHAR     NO-UNDO.
DEF VAR lc_tabcode          AS CHAR     NO-UNDO.
DEF VAR LC_CODEDES          AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_SOPCODE          AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_ACCCODE          AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_RPDES            AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_acctype          AS CHAR INIT ""  NO-UNDO.
DEF VAR PC_List             AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_ACCKEY           AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_OLD              AS CHAR NO-UNDO.
DEF VAR LC_typecode         AS CHAR INIT ""  NO-UNDO.
DEF VAR ll_error            AS LOG       NO-UNDO. 

/*
DEF  VAR LC_ACCCODE          AS CHAR INIT ""  NO-UNDO.
DEF  VAR LC_RPDES            AS CHAR INIT ""  NO-UNDO.
DEF  VAR LC_type             AS CHAR          NO-UNDO. 
DEF  VAR LC_ACCKEY           AS CHAR INIT ""  NO-UNDO.*/
DEF  VAR LC_trntype          AS CHAR INIT ""  NO-UNDO.



DEF NEW SHARED VAR pI_polserno         AS INT           NO-UNDO.
DEF NEW SHARED VAR PC_From             AS CHAR          NO-UNDO.

 /*DEF NEW SHARED VAR ll_error      AS LOG   NO-UNDO.*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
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
&Scoped-Define ENABLED-OBJECTS LLL_Amendment LL_KYNET BUTTON-1 Bn_Validate ~
B_Reports B_HELP B_Done Bn_KYNET Bn_SOP CB_TYPE RECT-149 RECT-3 RECT-4 
&Scoped-Define DISPLAYED-FIELDS T-POLCOM.Rec_Type T-POLCOM.PIN ~
T-POLCOM.PolicyName T-POLCOM.Policy_No T-POLCOM.Policy_Seq T-POLCOM.Product ~
T-POLCOM.Proposal T-POLCOM.Cur_Code T-POLCOM.Inception T-POLCOM.Expiry ~
T-POLCOM.Next_Premium 
&Scoped-define DISPLAYED-TABLES T-POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE T-POLCOM
&Scoped-Define DISPLAYED-OBJECTS LLL_Amendment LL_KYNET CB_TYPE LC_Product ~
LC_curdesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 FIXED-FRAME T-POLCOM.PIN T-POLCOM.PolicyName ~
T-POLCOM.Policy_No T-POLCOM.Product LC_Product T-POLCOM.Proposal ~
T-POLCOM.Cur_Code LC_curdesc T-POLCOM.Inception T-POLCOM.Expiry ~
T-POLCOM.Next_Premium 
&Scoped-define List-2 FIXED-FRAME 
&Scoped-define List-3 Btn_ERRORS Bn_Validate Bn_TCHTBL Bn_KYNET Bn_SOP 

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
DEFINE BUTTON Bn_KYNET 
     LABEL "&KYNET":L 
     SIZE 17.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_SOP 
     LABEL "&Print SOP":L 
     SIZE 17.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_TCHTBL 
     LABEL "&Technical Table":L 
     SIZE 17.6 BY 1.14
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
     SIZE .8 BY .24
     FONT 4.

DEFINE BUTTON BUTTON-1 
     IMAGE-UP FILE "icons/ok1_u.bmp":U
     IMAGE-DOWN FILE "icons/check.bmp":U
     LABEL "Button 1" 
     SIZE 5.8 BY 1.29.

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

DEFINE VARIABLE CB_TYPE AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS COMBO-BOX INNER-LINES 27
     DROP-DOWN-LIST
     SIZE 39.6 BY 1 TOOLTIP "Select Product"
     FGCOLOR 1 FONT 9 NO-UNDO.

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

DEFINE VARIABLE LL_KYNET AS LOGICAL INITIAL no 
     LABEL "KYNET" 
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
     LLL_Amendment AT ROW 3.62 COL 21.6 HELP
          "Cannot change this setting"
     LL_KYNET AT ROW 5.57 COL 21.6 HELP
          "Cannot change this setting"
     Btn_ERRORS AT ROW 6.52 COL 127.4 HELP
          "View Errors"
     BUTTON-1 AT ROW 7.24 COL 42.2
     Bn_Validate AT ROW 7.24 COL 106.4 HELP
          "Save Policy Record"
     B_Reports AT ROW 7.24 COL 112.2 HELP
          "Reports"
     B_HELP AT ROW 7.24 COL 117.8 HELP
          "Help"
     B_Done AT ROW 7.24 COL 123.4 HELP
          "Exit"
     Bn_TCHTBL AT ROW 7.29 COL 48.4 HELP
          "view technical table"
     Bn_KYNET AT ROW 7.29 COL 67.2 HELP
          "KYNET"
     Bn_SOP AT ROW 7.29 COL 85.8 HELP
          "KYNET"
     CB_TYPE AT ROW 7.33 COL 2.2 HELP
          "Select Product you want to Display" NO-LABEL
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
         TITLE              = "Policy Transactions"
         COLUMN             = 2.4
         ROW                = 9.33
         HEIGHT             = 21.33
         WIDTH              = 130.6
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
   1 2                                                                  */
/* SETTINGS FOR BUTTON Bn_KYNET IN FRAME FIXED-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Bn_SOP IN FRAME FIXED-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Bn_TCHTBL IN FRAME FIXED-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Bn_TCHTBL:HIDDEN IN FRAME FIXED-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Validate IN FRAME FIXED-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_ERRORS IN FRAME FIXED-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       Btn_ERRORS:HIDDEN IN FRAME FIXED-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME FIXED-FRAME     = 
                "POLMAIN-FORM".

/* SETTINGS FOR COMBO-BOX CB_TYPE IN FRAME FIXED-FRAME
   ALIGN-L                                                              */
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
ON END-ERROR OF MAIN-WIN /* Policy Transactions */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Policy Transactions */
DO:
  /* This event will close the window and terminate the procedure.  */
  IF VALID-HANDLE(hTabProc) THEN APPLY "CLOSE":U TO hTabProc.
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  ASSIGN bClose = TRUE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_KYNET
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_KYNET MAIN-WIN
ON CHOOSE OF Bn_KYNET IN FRAME FIXED-FRAME /* KYNET */
DO: 
    RUN SetKYNET.
    IF RETURN-VALUE <> "" THEN DO:
        IF GL_DEVELOP THEN MESSAGE RETURN-VALUE.
        RETURN NO-APPLY.
    END.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SOP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SOP MAIN-WIN
ON CHOOSE OF Bn_SOP IN FRAME FIXED-FRAME /* Print SOP */
DO: 
    RUN SetSOP.
    IF RETURN-VALUE <> "" THEN DO:
        IF GL_DEVELOP THEN MESSAGE RETURN-VALUE.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_TCHTBL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TCHTBL MAIN-WIN
ON CHOOSE OF Bn_TCHTBL IN FRAME FIXED-FRAME /* Technical Table */
DO:
    DEF VAR Lret        AS CHAR     NO-UNDO.
    DEF VAR LP_NAME     AS CHAR     NO-UNDO.
    IF GL_DEVELOP THEN DO:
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

    IF PC_ACTION <> "View" AND VALID-HANDLE(hTabProc) THEN DO:
        RUN nop.
        MESSAGE "Are You Sure You Want To Save Informations"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                UPDATE LL_ANSWER.
        IF NOT LL_ANSWER THEN RETURN NO-APPLY.
        RUN nop.
        
        APPLY "U1":U TO hTabProc.
/*         IF RETURN-VALUE <> "" THEN DO: */
/*            RETURN NO-APPLY.            */
/*         END.                           */
        
        APPLY "CLOSE":U TO hTabProc.
        
        SESSION:SET-WAIT-STATE("GENERAL"). /* To Block the user Input  */
        /*RUN Save-Validate.*/
        PROCESS EVENTS. /* To Clean The waiting process events (clearing the buffered input)*/
        SESSION:SET-WAIT-STATE("").
        RUN InitialiseVariables.
        RUN Update_Button.
        ASSIGN hTabControl = 0
                LC_PRG_LST = ""
                LC_PRG_ACT = ""
                CB_TYPE:SENSITIVE = YES.
         RETURN.
        /*RUN RunProgram(iCurTab + 1).*/
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ERRORS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ERRORS MAIN-WIN
ON CHOOSE OF Btn_ERRORS IN FRAME FIXED-FRAME /* View Errors */
DO:
   IF VALID-HANDLE(hTabProc) THEN MESSAGE hTabProc:PRIVATE-DATA SKIP
                                          hTabProc:FILE-NAME.
   /*
   DEF VAR LC_ACTION       AS CHAR     NO-UNDO.
   DEF VAR LC_PROGRAM      AS CHAR     NO-UNDO.

   ASSIGN LC_Action    = Pc_Action
          LC_Program   = getprogram("insur\PolSpcl.w",YES).

   RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PERSONS,
                          BUFFER PRODUCT, BUFFER PRODSTR,
                          LC_Action, MAIN-WIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO CURRENT-WINDOW.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BUTTON-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-1 MAIN-WIN
ON CHOOSE OF BUTTON-1 IN FRAME FIXED-FRAME /* Button 1 */
DO:

  /*RUN PreMainBlock.
  IF RETURN-VALUE <> "" THEN RETURN "ERROR".*/
  RUN nop.
  IF CB_TYPE:SENSITIVE = NO THEN DO:
     MESSAGE "Are You Sure You to Cancel this operation" 
         VIEW-AS ALERT-BOX BUTTONS YES-NO UPDATE choice AS LOG.
     IF NOT choice  THEN RETURN NO-APPLY.
     IF VALID-HANDLE(hTabProc) THEN APPLY "CLOSE":U TO hTabProc.
     ASSIGN hTabControl = 0
            LC_PRG_LST = ""
            LC_PRG_ACT = ""
            CB_TYPE:SENSITIVE = YES.
     RETURN.
  END.
  CB_TYPE:SENSITIVE = NO.
  /*MESSAGE LC_Type CB_TYPE.*/
  ASSIGN PC_From = LC_Type.
  /*RUN LIB\GETORDERKEY.P(INPUT-OUTPUT LC_ACCKEY,OUTPUT PC_LIST).
  IF RETURN-VALUE  <> "" THEN RETURN "Error".
  ASSIGN LC_acctype =  trim(t-polcom.product) + "/" + string(t-polcom.policy_no) + "/" + LC_ACCKEY.
  ASSIGN T-ULPTRANS.Acc_Type      = LC_acctype.*/
  RUN Initialize.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME FIXED-FRAME /* Done */
DO:
  DEF VAR LL_ANSWER   AS LOG    NO-UNDO.

  
  /*IF LL_RECMODIFIED AND PC_ACTION <> "VIEW" THEN DO:
         MESSAGE "You Are About To Leave The Program Without Save" SKIP
                 "Proceed?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         UPDATE LL_ANSWER.
         IF NOT LL_ANSWER THEN RETURN NO-APPLY.
  END.
  */
  IF CB_TYPE:SENSITIVE = NO THEN DO:
     MESSAGE "Are You Sure You to Cancel this operation" 
         VIEW-AS ALERT-BOX BUTTONS YES-NO UPDATE choice AS LOG.
     IF NOT choice  THEN RETURN NO-APPLY.
  END.
     IF VALID-HANDLE(hTabProc) THEN APPLY "CLOSE":U TO hTabProc.
     ASSIGN hTabControl = 0
            LC_PRG_LST = ""
            LC_PRG_ACT = ""
            CB_TYPE:SENSITIVE = YES.
     RUN nop.
     APPLY "CLOSE" TO THIS-PROCEDURE.
  

  /*IF VALID-HANDLE(hTabProc) THEN APPLY "CLOSE":U TO hTabProc.
  APPLY "CLOSE" TO THIS-PROCEDURE.*/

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


&Scoped-define SELF-NAME CB_TYPE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_TYPE MAIN-WIN
ON VALUE-CHANGED OF CB_TYPE IN FRAME FIXED-FRAME
DO:
  ASSIGN LC_OLD = {&self-name}
         {&self-name}.
  ASSIGN hTabControl = 0
         LC_PRG_LST = ""
         LC_PRG_ACT = "".
  {incl\GETCOMBO.I LC_Type CB_TYPE}. 
  ASSIGN PC_GKEY = entry(LOOKUP(LC_Type,LC_SOPCODE,","),LC_tabcode,",")
         LC_ACCKEY = entry(LOOKUP(LC_Type,LC_SOPCODE,","),LC_ACCCODE,",").
  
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


&Scoped-define SELF-NAME LL_KYNET
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_KYNET MAIN-WIN
ON VALUE-CHANGED OF LL_KYNET IN FRAME FIXED-FRAME /* KYNET */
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
/*IF VALID-HANDLE(WIN-HANDLE) THEN HIDE WIN-HANDLE.*/
/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it. */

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
   RUN FILL_type. 

   /*IF LC_PRG_LST <> "" THEN DO:*/ /* this IS wrong ?????????? */

       REPEAT WHILE NOT bClose:
           IF NOT VALID-HANDLE(hTabProc) AND CB_TYPE:SENSITIVE = NO 
              THEN  ASSIGN CB_TYPE:SENSITIVE = YES.
           IF LC_PRG_LST <> "" THEN DO: 
             RUN WaitMessage.  /* Suspend thread until message in queue = 0% CPU usaged */
             IF PeekMsg(strMsg,FRAME MAIN-FRAME:HWND) THEN DO: /* Is message for use */
                PROCESS EVENTS.      /* Let progress do default handling */
                RUN ProcMsg(strMsg). /* Now do our custom handling */
             END.
             ELSE do:
                 /*PROCESS EVENTS.*/
                 WAIT-FOR CLOSE OF THIS-PROCEDURE PAUSE 0.
             END. 
           END.
           ELSE PROCESS EVENTS.
       END.

   /*END.*/  /* this is also wrong ??????? */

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
/* to decide who can edit the surrender transactions*/
FIND ACCESS WHERE ACCESS.Module = "{&module}"
             AND ACCESS.Button = "Surrender-Amount"
             NO-LOCK NO-ERROR.
IF NOT AVAILABLE ACCESS THEN DO:
  CREATE ACCESS.
  ASSIGN ACCESS.Module       = "{&module}"
         ACCESS.Button       = "Surrender-Amount"
         ACCESS.Button_Desc  = "Modify Surrender Amount"
         ACCESS.Calls_Module = ""
         ACCESS.Level        = 1
         ACCESS.Log_Event    = no
         ACCESS.Password     = ""
         ACCESS.Units        = "*"
         ACCESS.Users        = "*".
END.
FIND ACCESS WHERE ACCESS.Module = "{&MODULE}"
              AND ACCESS.Button = TRIM(PC_ACTION) + " " + trim(PC_GKEY) + " " + TRIM(LC_BUTTON)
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
  DISPLAY LLL_Amendment LL_KYNET CB_TYPE LC_Product LC_curdesc 
      WITH FRAME FIXED-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE T-POLCOM THEN 
    DISPLAY T-POLCOM.Rec_Type T-POLCOM.PIN T-POLCOM.PolicyName T-POLCOM.Policy_No 
          T-POLCOM.Policy_Seq T-POLCOM.Product T-POLCOM.Proposal 
          T-POLCOM.Cur_Code T-POLCOM.Inception T-POLCOM.Expiry 
          T-POLCOM.Next_Premium 
      WITH FRAME FIXED-FRAME IN WINDOW MAIN-WIN.
  ENABLE T-POLCOM.Rec_Type LLL_Amendment LL_KYNET BUTTON-1 Bn_Validate 
         B_Reports B_HELP B_Done Bn_KYNET Bn_SOP CB_TYPE RECT-149 RECT-3 RECT-4 
      WITH FRAME FIXED-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-FIXED-FRAME}
  VIEW FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Type MAIN-WIN 
PROCEDURE Fill_Type :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME FIXED-FRAME:
    ASSIGN LC_CODEDES     = ""
           LC_SOPCODE     = ""
           LC_RPDES       = ""
           LC_tabcode     = ""
           LC_ACCCODE     = ""
           LC_typecode    = ""
           PC_GKEY        = ""   
           LC_ACCKEY      = ""
           LC_trntype     = "" .

/* IMPORTANT to decide whether a defined product can use this transaction or not please fill the french
             short in the _trans-type sytem table use * for all products */
    
    FOR EACH CODES WHERE CODES.TBL_NAME = "_Trans-TYPE" 
                                     AND lookup("B",CODES.Repl_With) > 0 NO-LOCK: /* X = F/O and B = B/O */
        IF CODES.Frn_Short <> "" AND  NOT CAN-DO(CODES.Frn_Short,product.product) THEN NEXT. /* TO HAVE CONTROL ON SPECIFIC PRODUCT TRANSACTIONS*/
        LC_RPDES = REPLACE(CODES.Eng_Full,",",";").
        ASSIGN LC_CODEDES  = LC_CODEDES + "," + LC_RPDES
               LC_SOPCODE  = LC_SOPCODE + "," + CODES.Code
               LC_tabcode  = LC_tabcode + "," + codes.frn_full
               LC_ACCCODE  = LC_ACCCODE + "," + codes.ENG_SHORT
               LC_typecode  = LC_typecode + "," + CODES.Arb_Short.
    END.
    ASSIGN LC_CODEDES = SUBSTR(LC_CODEDES,2)
           LC_SOPCODE = SUBSTR(LC_SOPCODE,2)
           LC_TabCode = SUBSTR(LC_TABCODE,2)
           LC_ACCCode = SUBSTR(LC_ACCCODE,2).
                                          
   ASSIGN LC_TYPE = "sop"
          CB_TYPE:PRIVATE-DATA = LC_CODEDES + "|" + LC_SOPCODE.
          {INCL\INICOMBO.I CB_TYPE}.
          {INCL\SETCOMBO.I LC_type CB_TYPE}.
   ASSIGN CB_TYPE:SCREEN-VALUE = CB_TYPE.
   ASSIGN PC_GKEY = entry(LOOKUP(LC_Type,LC_SOPCODE,","),LC_tabcode,",")
          LC_ACCKEY = entry(LOOKUP(LC_Type,LC_SOPCODE,","),LC_ACCCODE,",")
          LC_trntype = entry(LOOKUP(LC_Type,LC_SOPCODE,","),LC_typecode ,",").
   RUN Update_Button.
END.

    /*ASSIGN LC_CODEDES     = ""
           LC_SOPCODE     = ""
           LC_RPDES       = ""
           LC_tabcode     = ""
           LC_ACCCODE     = ""
           LC_typecode    = ""
           PC_GKEY        = ""   
           LC_ACCKEY      = ""
           LC_trntype     = "" .

    FOR EACH CODES WHERE CODES.TBL_NAME = "_Trans-TYPE" NO-LOCK:
        LC_RPDES = REPLACE(CODES.Eng_Full,",",";").
        ASSIGN LC_CODEDES  = LC_CODEDES + "," + LC_RPDES
               LC_SOPCODE  = LC_SOPCODE + "," + CODES.Code
               LC_tabcode  = LC_tabcode + "," + codes.frn_full
               LC_ACCCODE  = LC_ACCCODE + "," + codes.ENG_SHORT
               LC_typecode  = LC_typecode + "," + CODES.Arb_Short.
    END.
    ASSIGN LC_CODEDES = SUBSTR(LC_CODEDES,2)
           LC_SOPCODE = SUBSTR(LC_SOPCODE,2)
           LC_TabCode = SUBSTR(LC_TABCODE,2)
           LC_ACCCode = SUBSTR(LC_ACCCODE,2).
                                          
   ASSIGN LC_TYPE = "sop"
          CB_TYPE:PRIVATE-DATA = LC_CODEDES + "|" + LC_SOPCODE.
          {INCL\INICOMBO.I CB_TYPE}.
          {INCL\SETCOMBO.I LC_type CB_TYPE}.
   ASSIGN CB_TYPE:SCREEN-VALUE = CB_TYPE.
   ASSIGN PC_GKEY = entry(LOOKUP(LC_Type,LC_SOPCODE,","),LC_tabcode,",")
          LC_ACCKEY = entry(LOOKUP(LC_Type,LC_SOPCODE,","),LC_ACCCODE,",")
          LC_trntype = entry(LOOKUP(LC_Type,LC_SOPCODE,","),LC_typecode ,",").
   RUN Update_Button.*/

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
    
    FOR EACH T-UlpTrans:
        DELETE T-UlpTrans.
    END.
    FOR EACH T-POLCOM:
        DELETE T-POLCOM.
    END.
    FOR EACH T-SMAALP:
        DELETE T-SMAALP.
    END.
    /* 
    FOR EACH t-unpaid:
        DELETE t-unpaid.
    END.
    FOR EACH t-alpsubs:
        DELETE t-alpsubs.
    END.
    */
    /* POLCOM RECORD */ 
    CREATE T-POLCOM.
    BUFFER-COPY POLCOM TO T-POLCOM.
    FIND CURRENT T-POLCOM NO-WAIT NO-ERROR.
    /*
    FOR EACH unpaid WHERE unpaid.prm_status = "U" AND 
                          unpaid.product = t-polcom.product AND 
                          unpaid.policy_no = t-polcom.policy_no NO-LOCK:
        
        FIND ALPSUBS WHERE ALPSUBS.REFERCODE = UNPAID.REFERCODE
                       AND ALPSUBS.SERIALNO  = UNPAID.SERIALNO NO-LOCK NO-ERROR.
        IF AVAILABLE alpsubs THEN DO:
           CREATE t-alpsubs.
           BUFFER-COPY alpsubs TO t-alpsubs.
        END.                                

        CREATE t-unpaid.
        BUFFER-COPY unpaid TO t-unpaid.
        t-unpaid.totalunpaid = (T-UNPAID.TotalFC - T-UNPAID.PaidFC  - T-UNPAID.Discount - T-UNPAID.AddDiscountFC). 
    END.
    */     
    CREATE T-ULPTRANS.
    ASSIGN T-ULPTRANS.Trn_Type      = LC_trntype 
           T-ULPTRANS.Trn_Fiscal    = gc_fiscal
           T-ULPTRANS.Trn_refer     = 0
           T-ULPTRANS.AgencyNo      = T-POLCOM.AGENCYNO     
           T-ULPTRANS.Cur_Code      = T-POLCOM.CUR_CODE
           T-ULPTRANS.PIN           = T-POLCOM.pin
           T-ULPTRANS.Policy_No     = T-POLCOM.policy_no
           T-ULPTRANS.Pol_SerNo     = T-POLCOM.pol_Serno 
           T-ULPTRANS.Product       = T-POLCOM.product
           T-ULPTRANS.Trn_date      = TODAY
           T-ULPTRANS.trn_cost      = 0
           T-ULPTRANS.trn_status    = "W" /* SET TO "P" WHEN DONE*/
           T-ULPTRANS.trn_Time      = string(TIME,"HH:MM:SS")
           T-ULPTRANS.User_No       = GI_USERNO
           T-ULPTRANS.CC_Seq        = 0
           T-ULPTRANS.trn_rectyp    = "1" /*SET TO "3" WHEN DONE */


           /*T-ULPTRANS.CC_Seq      = 
           T-ULPTRANS.Fee_InDisc    =          
           T-ULPTRANS.Fee_InStruct  =       
           T-ULPTRANS.Fee_OutDisc   =       
           T-ULPTRANS.Fee_OutStruct =       
           T-ULPTRANS.Fund_in       =        
           T-ULPTRANS.Fund_out      =        
           T-ULPTRANS.Loan_Fiscal   =        
           T-ULPTRANS.Loan_Interest =       
           T-ULPTRANS.Loan_refer    =       
           T-ULPTRANS.ReferCode     =  
           T-ULPTRANS.SerialNo      =  
           T-ULPTRANS.Surr_out_Acc  =  
           T-ULPTRANS.Trn_date      =  
           T-ULPTRANS.trn_dCost     =  
           T-ULPTRANS.Trn_Fees      =  
           T-ULPTRANS.TRN_HDR       =  
           T-ULPTRANS.trn_rectyp    =  
           T-ULPTRANS.Trn_refer     =  
           T-ULPTRANS.TRN_SHDR      =  "" */ .
           
    


    
    /* SMAALP RECORD*/
    CREATE T-SMAALP.
    FIND SMAALP WHERE SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo 
                      NO-LOCK NO-ERROR.
    IF AVAILABLE SMAALP THEN DO:
       BUFFER-COPY SMAALP TO T-SMAALP.
    END.
    FIND FIRST t-smaalp NO-WAIT NO-ERROR.
    
    /*** Product Special Code Starts Here *****/
    RUN lib\GetCYDes.p (T-POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LC_CurDesc       = ENTRY(1,LC_work)
           LC_Product       = PRODUCT.Prod_Desc
           LL_KYNET         = (IF DQ-lookup("KYNET",T-SMAALP.DATA_LOC,"","=|") = "YES" THEN YES ELSE NO) 
         /*  LLL_Amendment    = (T-POLCOM.Rec_Type = "0" AND T-SMAALP.PLAMD)*/ .
    ASSIGN LC_WORK = "Policy Transactions"
           MAIN-WIN:TITLE = LC_Work + " - " + PRODUCT.Prod_Desc.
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
  
  /* Add the tabs */
  
  FOR EACH {&TAB_TABLE} WHERE {&TAB_KEY} = {&WORK_KEY} NO-LOCK BREAK BY {&TAB_ORDER}:
      IF LC_TABDIS <> "" AND INDEX(LC_TABDIS,{&TAB_LABEL}) = 0 THEN NEXT.
      IF {&ADD_TAB_HEADER} <> NO THEN ADDTAB({&TAB_LABEL},{&TAB_ORDER}).
      ASSIGN LC_PRG_LST = LC_PRG_LST + "^" + {&TAB_PROGRAM}.
      ASSIGN LC_ACTION = PC_ACTION.
      RUN Chk_Access({&TAB_LABEL},OUTPUT LC_HANDLE).
      IF RETURN-VALUE <> "" OR ENTRY(1,LC_HANDLE) <> "1" THEN ASSIGN LC_ACTION = "View".
      ASSIGN LC_PRG_ACT = LC_PRG_ACT + "^" + LC_ACTION.
  END.
  IF SUBSTR(LC_PRG_LST,1,1) = "^" THEN ASSIGN LC_PRG_LST = SUBSTR(LC_PRG_LST,2).
  IF SUBSTR(LC_PRG_ACT,1,1) = "^" THEN ASSIGN LC_PRG_ACT = SUBSTR(LC_PRG_ACT,2). 
  RUN Update_Button.
  
  RUN RunProgram(1).
  
  IF RETURN-VALUE <> "" THEN DO:
    ASSIGN hTabControl = 0
            LC_PRG_LST = ""
            LC_PRG_ACT = ""
            CB_TYPE:SENSITIVE = YES
            BUTTON-1:SENSITIVE = YES
            ll_error = YES.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE nop MAIN-WIN 
PROCEDURE nop :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PreMainBlock MAIN-WIN 
PROCEDURE PreMainBlock :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME FIXED-FRAME:
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
    FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
    FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                   AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
    FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".

    RUN loadstr.
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE RETURN-VALUE.
        RETURN RETURN-VALUE.
    END.
    ASSIGN PC_GKEY = "" /*T-STRALP.PrefixCode*/
           PI_polserno = POLCOM.POL_SERNO.
    run InitialiseVariables.
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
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
        PROCESS EVENTS.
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
        
    IF LC_ACTION = "VIEW" THEN DO:
        MESSAGE "You Don't Have Access to this Process!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
    END.
     
    run value(getprogram(LC_PROG,YES)) PERSISTENT SET hTabProc  (THIS-PROCEDURE,LC_ACTION).
    IF RETURN-VALUE = "PROCEDURE IS CLOSED" THEN 
       DO WITH FRAME FIXED-FRAME:
          RUN nop.
          ASSIGN CB_TYPE:SENSITIVE = YES
                 hTabProc = ?.
          APPLY "VALUE-CHANGED" TO CB_TYPE.
       END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetKYNET MAIN-WIN 
PROCEDURE SetKYNET :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
DEF VAR LC_KYNET  AS CHAR NO-UNDO.


ASSIGN PC_Label  = "4"
       PC_Title  = "KYNET..."
       PC_Format = "Has KYNET,Does NOT have KYNET|YES,NO"
       PC_Assist = "Select ...".
       
ASSIGN LC_KYNET  = DQ-lookup("KYNET", SMAALP.DATA_LOC  , "" , "=|")
       PC_Value  = (IF LC_KYNET = "YES" THEN "YES" ELSE "NO").

RUN util\Inpradio.w ( PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
IF PL_CANCEL THEN RETURN "".

KYNET:
DO TRANSACTION
    ON ERROR  UNDO KYNET,  RETURN "ERROR-1"
    ON ENDKEY UNDO KYNET,  RETURN "ERROR-2"
    ON STOP   UNDO KYNET,  RETURN "ERROR-3"
    ON QUIT   UNDO KYNET,  RETURN "ERROR-4":

    FIND CURRENT T-SMAALP NO-ERROR.
    IF AVAIL T-SMAALP THEN DO:
         FIND SMAALP WHERE SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo EXCLUSIVE NO-WAIT NO-ERROR.
         IF NOT AVAIL SMAALP THEN UNDO KYNET, RETURN "SMAALP NOT FOUND-1".
         IF INDEX(SMAALP.DATA_LOC,"KYNET") > 0 THEN
               ASSIGN SMAALP.DATA_LOC = DQ-SETENTRY("KYNET",SMAALP.DATA_LOC,PC_VALUE,"=|").
         ELSE ASSIGN SMAALP.DATA_LOC = SMAALP.DATA_LOC + "|KYNET=" + PC_VALUE + "|".
    END.
    
    FIND CURRENT SMAALP NO-LOCK NO-ERROR.
    IF NOT AVAIL SMAALP THEN UNDO KYNET, RETURN "SMAALP NOT FOUND-2".

    LL_KYNET = (IF DQ-lookup("KYNET",SMAALP.DATA_LOC,"","=|") = "YES" THEN YES ELSE NO) .
    DISPLAY LL_KYNET WITH FRAME FIXED-FRAME.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSOP MAIN-WIN 
PROCEDURE SetSOP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
DEF VAR LC_SOP  AS CHAR NO-UNDO.

ASSIGN PC_Label  = "4"
       PC_Title  = "Statement of Portfolio..."
       PC_Format = "Print SOP on Anniversary,Do NOT Print SOP on Anniversary|YES,NO"
       PC_Assist = "Select ...".
       
ASSIGN LC_SOP  = DQ-lookup("SOP", SMAALP.DATA_LOC  , "YES" , "=|")
       PC_Value  = (IF LC_SOP = "YES" THEN "YES" ELSE "NO").

RUN util\Inpradio.w ( PC_Label,PC_Title,PC_Format,PC_Assist,INPUT-OUTPUT PC_Value,INPUT-OUTPUT PL_Cancel).
IF PL_CANCEL THEN RETURN "".

SOP:
DO TRANSACTION
    ON ERROR  UNDO SOP,  RETURN "ERROR-1"
    ON ENDKEY UNDO SOP,  RETURN "ERROR-2"
    ON STOP   UNDO SOP,  RETURN "ERROR-3"
    ON QUIT   UNDO SOP,  RETURN "ERROR-4":

    FIND CURRENT T-SMAALP NO-ERROR.
    IF AVAIL T-SMAALP THEN DO:
         FIND SMAALP WHERE SMAALP.Pol_SerNo = T-POLCOM.Pol_SerNo EXCLUSIVE NO-WAIT NO-ERROR.
         IF NOT AVAIL SMAALP THEN UNDO SOP, RETURN "SMAALP NOT FOUND-1".
         IF INDEX(SMAALP.DATA_LOC,"SOP") > 0 THEN
               ASSIGN SMAALP.DATA_LOC = DQ-SETENTRY("SOP",SMAALP.DATA_LOC,PC_VALUE,"=|").
         ELSE ASSIGN SMAALP.DATA_LOC = SMAALP.DATA_LOC + "|SOP=" + PC_VALUE + "|".
    END.
    
    FIND CURRENT SMAALP NO-LOCK NO-ERROR.
    IF NOT AVAIL SMAALP THEN UNDO SOP, RETURN "SMAALP NOT FOUND-2".

    /*LL_SOP = (IF DQ-lookup("SOP",SMAALP.DATA_LOC,"","=|") = "YES" THEN YES ELSE NO) .
    DISPLAY LL_SOP WITH FRAME FIXED-FRAME.*/
END.


/** r.k 09/06/2006 **/


/** end r.k **/

RETURN "".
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
           Bn_TCHTBL:VISIBLE     = GL_DEVELOP
           Bn_TCHTBL:SENSITIVE   = (GL_DEVELOP)
           Btn_ERRORS:SENSITIVE  = YES /*(CAN-FIND (FIRST POLSPCL WHERE  POLSPCL.Pol_SerNo = PI_PolSerNo
                                                              AND POLSPCL.RecType   = "9"))*/
           Bn_SOP:SENSITIVE      = ((LOOKUP("ANV-LTR",PRODUCT.productscope) > 0)).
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

