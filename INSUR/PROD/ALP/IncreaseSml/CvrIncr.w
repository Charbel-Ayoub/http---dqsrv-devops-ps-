&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-ALPDPND LIKE ALPDPND.
DEFINE NEW SHARED TEMP-TABLE T-ALPINS LIKE ALPINS.
DEFINE NEW SHARED TEMP-TABLE T-alpinscvr LIKE alpinscvr.
DEFINE NEW SHARED TEMP-TABLE T-ALPTRM LIKE ALPTRM.
DEFINE NEW SHARED TEMP-TABLE T-POLATM LIKE POLATM.
DEFINE NEW SHARED TEMP-TABLE T-POLCOM LIKE POLCOM.
DEFINE NEW SHARED TEMP-TABLE T-SMAALP LIKE SMAALP.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
ALP-RNW
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           CvrIncr

&SCOPED-DEFINE MAIN-TABLE       T-POLCOM
&SCOPED-DEFINE MAIN-KEY         T-POLCOM.POL_SERNO
&SCOPED-DEFINE MAIN-LOG         STRING(T-POLCOM.Pol_serno)


&SCOPED-DEFINE MAIN-WHERE      WHERE T-POLCOM.PRODUCT    >= LC_PROD1 ~
                                 AND T-POLCOM.PRODUCT    <= LC_PROD2 ~
                                 AND (T-POLCOM.POLICY_SEQ MOD 100) = LI_AmdSeq ~
                                 AND CAN-DO(LC_AgtCode,T-POLCOM.Agt_Code) ~
                                 AND MONTH(T-POLCOM.INCEPTION) = MONTH(Ld_Fdate) NO-LOCK, ~
                                EACH T-SMAALP OF T-POLCOM NO-LOCK, ~
                                EACH CURRENCY OF T-POLCOM NO-LOCK, ~
                                EACH T-ALPINS WHERE T-ALPINS.Pol_SerNo = T-POLCOM.Pol_SerNo AND ~
                                                    T-ALPINS.PIN = T-POLCOM.InsPIN

/*
 T-POLCOM.REC_TYPE    = "1" ~  
 ~*/

&SCOPED-DEFINE MAIN-BY-1 BY T-POLCOM.PRODUCT BY T-POLCOM.POLICY_NO     
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
/*&SCOPED-DEFINE MAIN-VALIDATE    */
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              LC_HOLDER
&SCOPED-DEFINE M-DEL-MSG        "Contract: " + {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            
&SCOPED-DEFINE M-ANXT-P         LC_HOLDER
&SCOPED-DEFINE M-NXT-P          LC_HOLDER
/* SCOPED-DEFINE NO_EDIT_CODE     YES*/

/* DQ-CHANGE -  DELETE THE NEXT LINE IF YOUR PROGRAM MAINTAINS ONE TABLE ONLY */
/* &SCOPED-DEFINE CHILD-TABLE       */

&IF DEFINED(CHILD-TABLE) &THEN
    &SCOPED-DEFINE SUB-MODULE       
    &SCOPED-DEFINE CHILD-RELKEY     
    &SCOPED-DEFINE CHILD-KEY        
    &SCOPED-DEFINE CHILD-WHERE      
    &SCOPED-DEFINE CHILD-BY-1       
    &SCOPED-DEFINE CHILD-BY-2       
    &SCOPED-DEFINE CHILD-ADD-ONE    
    /* &SCOPED-DEFINE CHILD-DISPLAY    */
&ENDIF

/* &SCOPED-DEFINE MAIN-VALIDATE        */
/*&SCOPED-DEFINE MANDATORY-LIST        */
/* &SCOPED-DEFINE CALCULATOR-LIST      */
/* &SCOPED-DEFINE CALENDAR-LIST        */
/* &SCOPED-DEFINE CAPS-LIST            */   
/*&SCOPED-DEFINE RETURN-LIST           */


/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "Code,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"
&SCOPED-DEFINE PROD-LIST        "KYN,KEX"
&SCOPED-DEFINE MAX-DTH-SUBS     25
&SCOPED-DEFINE MAX-PTD-SUBS     25

DEF NEW GLOBAL SHARED VAR GI_OrgSerno    AS INT NO-UNDO.

DEF VAR DirName     AS CHAR NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR NO-UNDO.
DEF VAR LC_PolFile  AS CHAR NO-UNDO.
DEF VAR LC_INSFile  AS CHAR NO-UNDO.
DEF VAR LC_CVRFile  AS CHAR NO-UNDO.
DEF VAR LC_SMAFile  AS CHAR NO-UNDO.
DEF VAR LC_DPNFile  AS CHAR NO-UNDO.
DEF VAR LC_ATMFile  AS CHAR NO-UNDO.
DEF VAR LC_TRMFile  AS CHAR NO-UNDO.
DEF VAR LL_Found    AS LOG  NO-UNDO.
DEF VAR LC_Option   AS CHAR NO-UNDO.
DEF VAR LI_I        AS INT  NO-UNDO.
DEF VAR LI_AmdSeq   AS INT  NO-UNDO.

DEF STREAM T-STREAM.
DEF STREAM R-STREAM.
DEF STREAM E-STREAM.

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */
DEF VAR lc_rtype AS CHAR INIT "1"       NO-UNDO.
DEF VAR LC_STAT1 AS CHAR INIT ""        NO-UNDO.
DEF VAR LC_STAT2 AS CHAR INIT "Z"       NO-UNDO.
DEF VAR LC_PROD1 AS CHAR INIT ""        NO-UNDO.
DEF VAR LC_PROD2 AS CHAR INIT "ZZZ"     NO-UNDO.
DEF VAR LC_CUR1  AS CHAR INIT "00"      NO-UNDO.
DEF VAR LC_CUR2  AS CHAR INIT "99"      NO-UNDO.
DEF VAR LI_AGC1  AS INT  INIT 0         NO-UNDO.
DEF VAR LI_AGC2  AS INT  INIT 999       NO-UNDO.
DEF VAR LC_Trnw1  AS CHAR INIT "1,2,3"  NO-UNDO.
DEF VAR LC_Trnw2  AS CHAR INIT "A,B,C"  NO-UNDO.
DEF VAR LC_isstyp as char               no-undo.
DEF VAR LI_POL1  AS char init ""        NO-UNDO.
DEF VAR LI_PRVPOL1  AS char  INIT ""    NO-UNDO.

DEF VAR LI_MAXROW AS INT INIT 100       NO-UNDO.

DEF VAR LL_MAXBRW  AS LOG NO-UNDO.
DEF VAR LC_AgeCmp as char no-undo.
DEF VAR LI_STR_NO as int  no-undo.
DEF VAR LC_AgtLvl as char no-undo.
DEF VAR LI_PROF   AS INT  NO-UNDO.
DEF VAR LC_FREEZ AS CHAR INIT "MQ,SQ" NO-UNDO.
DEF VAR LL_WAVER AS LOG NO-UNDO.
DEF VAR LL_2UWRITER AS LOG NO-UNDO.
DEF VAR LL_3UWRITER AS LOG NO-UNDO.
DEF VAR LR_REC_ID AS RECID NO-UNDO.
DEF VAR LCB_STATUS AS CHAR INIT "0" NO-UNDO.
DEF VAR LCB_PROD   AS CHAR INIT "*" NO-UNDO.
DEF VAR LCB_CUR    AS CHAR INIT "*" NO-UNDO.
DEF VAR LCB_AGC    AS CHAR INIT "*" NO-UNDO.
DEF VAR LCB_rnw    AS CHAR INIT "*" NO-UNDO.
DEF VAR LC__WORK AS CHAR NO-UNDO.
DEF VAR LC_ST_9 AS CHAR NO-UNDO.
DEF VAR LC_ST_0 AS CHAR NO-UNDO.
DEF VAR LC_ST_1 AS CHAR NO-UNDO.
DEF VAR LL_STAT_7 AS LOG NO-UNDO.
DEF VAR LL_STAT_2 AS LOG NO-UNDO.
DEF VAR LL_STAT_3 AS LOG NO-UNDO.
DEF VAR LL_STAT_8 AS LOG NO-UNDO.
DEF VAR LL_STAT_5 AS LOG NO-UNDO.
DEF VAR LL_STAT_I AS LOG NO-UNDO.
DEF VAR LL_Accss  AS LOG NO-UNDO.
DEF VAR LC_PTDCVR AS CHAR NO-UNDO.
DEF VAR LC_Months AS CHAR NO-UNDO.

DEF VAR LI_Error         AS INT NO-UNDO.
DEF VAR LC_ProcessStatus AS CHAR NO-UNDO.

DEF VAR LD_SemaDate     AS DATE NO-UNDO.
DEF VAR LD_NextMonth    AS DATE NO-UNDO.
DEF VAR LD_CurrentMonth AS DATE NO-UNDO.


DEF BUFFER I-PERSONS FOR PERSONS.
DEF BUFFER SEMA-CODE FOR CODES.
{incl\GetProg.i}
{Incl\GetNewDate.i}
{incl\DQ-LOOKUP.I}
{INSUR\PROD\ALP\KYNCVRS.I}
{INSUR\Prod\ALP\ALPTCH.I "NEW"}
{INSUR\PROD\ALPSTR.I "new" "SHARED"}
/*******************************************/
DEFINE NEW SHARED TEMP-TABLE SM-ALPDPND   LIKE ALPDPND.
DEFINE NEW SHARED TEMP-TABLE SM-ALPINS    LIKE ALPINS.
DEFINE NEW SHARED TEMP-TABLE SM-alpinscvr LIKE alpinscvr.
DEFINE NEW SHARED TEMP-TABLE SM-ALPTRM    LIKE ALPTRM.
/*DEFINE NEW SHARED TEMP-TABLE SM-POLATM    LIKE POLATM.*/
DEFINE NEW SHARED TEMP-TABLE SM-POLCOM    LIKE POLCOM.
DEFINE NEW SHARED TEMP-TABLE SM-SMAALP    LIKE SMAALP.

DEF NEW SHARED VAR LL_CanEdit       AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_1UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_2UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_3UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LI_UWLevel       AS INT  NO-UNDO.
DEF NEW SHARED VAR lMainFleet AS LOG NO-UNDO.
DEF NEW SHARED VAR lFleetMbr AS LOG NO-UNDO.
DEF NEW SHARED VAR cFleetMain AS CHAR NO-UNDO.
DEF NEW SHARED VAR cFleetStr AS CHAR NO-UNDO.
DEF NEW SHARED VAR iFleetStrNo AS INT NO-UNDO.


/*DEFINE  TEMP-TABLE T-PROD NO-UNDO
        FIELD T-PRODCODE AS CHAR.*/

DEF TEMP-TABLE TMP-POL NO-UNDO
    FIELD Ti-POL1 as char format "X(30)"
    INDEX T-POL Ti-POL1.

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
&Scoped-define INTERNAL-TABLES T-POLCOM T-SMAALP CURRENCY T-ALPINS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
T-POLCOM.PRODUCT + "/"  + TRIM(STRING(T-POLCOM.POLICY_NO)) ~
T-POLCOM.Agt_Code T-SMAALP.Pol_year T-POLCOM.Inception T-POLCOM.Expiry ~
T-POLCOM.EndInception CURRENCY.Cur_Short T-POLCOM.Anl_Premium ~
T-POLCOM.Net_Frq T-SMAALP.VarRate T-ALPINS.InsAge T-SMAALP.Income ~
T-POLCOM.POLICY_SEQ MOD 100 T-SMAALP.CvrA_pct 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-POLCOM ~
      WHERE T-POLCOM.PRODUCT      >= LC_PROD1  ~
AND T-POLCOM.PRODUCT      <= LC_PROD2  ~
AND CAN-DO(LC_AgtCode,T-POLCOM.Agt_Code)  NO-LOCK, ~
      EACH T-SMAALP OF T-POLCOM NO-LOCK, ~
      EACH CURRENCY OF T-POLCOM NO-LOCK, ~
      EACH T-ALPINS WHERE T-ALPINS.Pol_SerNo = T-POLCOM.POL_SERNO ~
AND T-ALPINS.PIN = T-POLCOM.INSPIN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-POLCOM ~
      WHERE T-POLCOM.PRODUCT      >= LC_PROD1  ~
AND T-POLCOM.PRODUCT      <= LC_PROD2  ~
AND CAN-DO(LC_AgtCode,T-POLCOM.Agt_Code)  NO-LOCK, ~
      EACH T-SMAALP OF T-POLCOM NO-LOCK, ~
      EACH CURRENCY OF T-POLCOM NO-LOCK, ~
      EACH T-ALPINS WHERE T-ALPINS.Pol_SerNo = T-POLCOM.POL_SERNO ~
AND T-ALPINS.PIN = T-POLCOM.INSPIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-POLCOM T-SMAALP CURRENCY T-ALPINS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW T-SMAALP
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW T-ALPINS


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Delete B_ORDER B_Reports B_HELP ~
Btn_Done Bn_PDay Bn_NDay CB_Prod CB_Months LC_Fiscal LI_Show LC_AgtCode ~
MAIN-BRW Bn_TCHTBL LC_Message 
&Scoped-Define DISPLAYED-OBJECTS CB_Prod CB_Months LC_Fiscal LI_Show ~
LD_TDATE LD_FDATE LC_AgtCode LC_AgtName LC_Message LC_Holder LC_prod ~
LC_INSURED LC_agt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 Bn_TCHTBL 
&Scoped-define List-6 CB_Prod BN_Extract BN_Process BN_BOR BN_Print BN_View 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_BOR 
     LABEL "Bordereau":L 
     SIZE 17 BY 1.19
     FONT 4.

DEFINE BUTTON BN_Extract 
     LABEL "Extract":L 
     SIZE 17 BY 1.19
     FONT 4.

DEFINE BUTTON Bn_NDay 
     IMAGE-UP FILE "gui/pvforw":U
     IMAGE-DOWN FILE "gui/pvforwd":U
     IMAGE-INSENSITIVE FILE "gui/pvforwx":U
     LABEL "Next Day":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON Bn_PDay 
     IMAGE-UP FILE "gui/pvback":U
     IMAGE-DOWN FILE "gui/pvbackd":U
     IMAGE-INSENSITIVE FILE "gui/pvbackx":U
     LABEL "Previous Day":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Print 
     LABEL "Print One":L 
     SIZE 17 BY 1.19
     FONT 4.

DEFINE BUTTON BN_Process 
     LABEL "Process":L 
     SIZE 17 BY 1.19
     FONT 4.

DEFINE BUTTON Bn_TCHTBL 
     LABEL "Technical Table":L 
     SIZE 17 BY 1.19
     FONT 4.

DEFINE BUTTON BN_View 
     LABEL "View Contract":L 
     SIZE 17 BY 1.19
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

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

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

DEFINE VARIABLE CB_Months AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 12
     DROP-DOWN-LIST
     SIZE 20 BY 1 TOOLTIP "Select Month"
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE CB_Prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 28.8 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Message AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 120.4 BY 3
     BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE VARIABLE LC_Agency AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agency" 
      VIEW-AS TEXT 
     SIZE 48.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_agt AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agent" 
      VIEW-AS TEXT 
     SIZE 48.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 54.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Fiscal AS CHARACTER FORMAT "9999":U 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Holder AS CHARACTER FORMAT "X(80)" 
     LABEL "Holder" 
      VIEW-AS TEXT 
     SIZE 48.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_INSURED AS CHARACTER FORMAT "X(256)":U 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 48.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 48.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_FDATE AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_TDATE AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3 BY 1
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LI_Show AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Current Image", 0,
"New Image on Anniversary", 1,
"New Image - Same Increase on Premium && Covers", 2,
"New Image - Higher Increase on Premium", 3
     SIZE 52.2 BY 3.52 TOOLTIP "Select what to show"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.2 BY 1.76.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 137.8 BY 1.86
     BGCOLOR 8 .

DEFINE RECTANGLE TOOLBAR-RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 54 BY 4.05
     BGCOLOR 8 .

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
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-POLCOM, 
      T-SMAALP, 
      CURRENCY, 
      T-ALPINS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-POLCOM.PRODUCT + "/"  + TRIM(STRING(T-POLCOM.POLICY_NO)) COLUMN-LABEL "Reference" FORMAT "X(19)":U
            COLUMN-FONT 4 LABEL-FONT 4
      T-POLCOM.Agt_Code COLUMN-LABEL "Agent" FORMAT "x(4)":U WIDTH 9
      T-SMAALP.Pol_year COLUMN-LABEL "Year" FORMAT ">>9":U
      T-POLCOM.Inception FORMAT "99/99/9999":U WIDTH 13.2
      T-POLCOM.Expiry FORMAT "99/99/9999":U WIDTH 13.4
      T-POLCOM.EndInception COLUMN-LABEL "Amd. Inception" FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(4)":U WIDTH 6
      T-POLCOM.Anl_Premium COLUMN-LABEL "Annual Premium" FORMAT "->,>>>,>>>,>>9.99<":U
            WIDTH 17.2
      T-POLCOM.Net_Frq FORMAT ">>>,>>>,>>9.99<":U
      T-SMAALP.VarRate FORMAT ">>9.99":U
      T-ALPINS.InsAge COLUMN-LABEL "Ins. Age" FORMAT ">>9":U
      T-SMAALP.Income FORMAT ">,>>>,>>>,>>9.99":U
      T-POLCOM.POLICY_SEQ MOD 100 COLUMN-LABEL "Seq#" FORMAT "99":U
      T-SMAALP.CvrA_pct FORMAT ">>9.99":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 120.6 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67.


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
         AT COL 28 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.57 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.57 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.57 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.57 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.57 COL 114.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.57 COL 119.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 125.4 HELP
          "Help"
     Btn_Done AT ROW 1.57 COL 131 HELP
          "Exit this Process"
     Bn_PDay AT ROW 3.48 COL 2.8 HELP
          "Get Previous Day's Movements"
     Bn_NDay AT ROW 3.48 COL 17.4 HELP
          "Get Next Day's Movements"
     CB_Prod AT ROW 3.52 COL 54.2 COLON-ALIGNED
     CB_Months AT ROW 3.57 COL 24.4 HELP
          "Select Month to Set From & To Dates" NO-LABEL
     LC_Fiscal AT ROW 3.62 COL 7.6 COLON-ALIGNED HELP
          "Enter Fiscal Year" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Show AT ROW 3.95 COL 86.8 HELP
          "Select Option to Limit your Query" NO-LABEL
     LD_TDATE AT ROW 5.05 COL 27.8 COLON-ALIGNED
     LD_FDATE AT ROW 5.14 COL 8.8 COLON-ALIGNED
     LC_AgtCode AT ROW 6.52 COL 8.8 COLON-ALIGNED
     LC_AgtName AT ROW 6.52 COL 27.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 8.05 COL 2.8 HELP
          "Select Contract"
     BN_Extract AT ROW 8.1 COL 124.2 HELP
          "Extract Simulation"
     BN_Process AT ROW 9.57 COL 124.2 HELP
          "Process Simulation"
     BN_BOR AT ROW 11.1 COL 124.4 HELP
          "Print Bordereau"
     B_OK_MAIN AT ROW 11.86 COL 25.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 11.86 COL 41.6 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 11.86 COL 57.8 HELP
          "Help"
     BN_Print AT ROW 12.62 COL 124.4 HELP
          "Print One"
     BN_View AT ROW 14.14 COL 124.4 HELP
          "View"
     Bn_TCHTBL AT ROW 16.38 COL 124.4 HELP
          "view technical table"
     LC_Message AT ROW 20.24 COL 3 HELP
          "Data" NO-LABEL
     ORDER-FILL AT ROW 1.71 COL 136.4 NO-LABEL
     LC_Holder AT ROW 18 COL 11 COLON-ALIGNED HELP
          "Full Name as to be Printed on Policy/Endorsement"
     LC_prod AT ROW 18 COL 71.6 COLON-ALIGNED
     LC_INSURED AT ROW 18.67 COL 11 COLON-ALIGNED
     LC_agt AT ROW 18.71 COL 71.6 COLON-ALIGNED
     LC_Agency AT ROW 19.33 COL 11 COLON-ALIGNED
     TOOLBAR-RECT-2 AT ROW 3.57 COL 86
     TOOLBAR-RECT AT ROW 1.33 COL 2.4
     Btn-RECT AT ROW 11.62 COL 23.6
     "  Show" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 3.29 COL 88
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141 BY 22.48
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-ALPDPND T "NEW SHARED" ? ims ALPDPND
      TABLE: T-ALPINS T "NEW SHARED" ? ims ALPINS
      TABLE: T-alpinscvr T "NEW SHARED" ? ims alpinscvr
      TABLE: T-ALPTRM T "NEW SHARED" ? ims ALPTRM
      TABLE: T-POLATM T "NEW SHARED" ? ims POLATM
      TABLE: T-POLCOM T "NEW SHARED" ? ims POLCOM
      TABLE: T-SMAALP T "NEW SHARED" ? ims SMAALP
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Coverage Increase"
         COLUMN             = 7.6
         ROW                = 2.62
         HEIGHT             = 22.71
         WIDTH              = 141.2
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = no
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
/* BROWSE-TAB MAIN-BRW LC_AgtName MAIN-FRAME */
/* SETTINGS FOR BUTTON BN_BOR IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON BN_Extract IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON BN_Print IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON BN_Process IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bn_TCHTBL IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON BN_View IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BANKS-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "BANKS-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Months IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR COMBO-BOX CB_Prod IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_Agency IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Agency:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_agt IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Holder IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_INSURED IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Message:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_prod IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FDATE IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TDATE IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1
       MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME         = 0.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT-2:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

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
     _TblList          = "Temp-Tables.T-POLCOM,Temp-Tables.T-SMAALP OF Temp-Tables.T-POLCOM,ims.CURRENCY OF Temp-Tables.T-POLCOM,Temp-Tables.T-ALPINS WHERE Temp-Tables.T-POLCOM ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "T-POLCOM.PRODUCT      >= LC_PROD1 
AND T-POLCOM.PRODUCT      <= LC_PROD2 
AND CAN-DO(LC_AgtCode,T-POLCOM.Agt_Code) "
     _JoinCode[4]      = "T-ALPINS.Pol_SerNo = T-POLCOM.POL_SERNO
AND T-ALPINS.PIN = T-POLCOM.INSPIN"
     _FldNameList[1]   > "_<CALC>"
"T-POLCOM.PRODUCT + ""/""  + TRIM(STRING(T-POLCOM.POLICY_NO))" "Reference" "X(19)" ? ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-POLCOM.Agt_Code
"T-POLCOM.Agt_Code" "Agent" ? "character" ? ? ? ? ? ? no ? no no "9" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-SMAALP.Pol_year
"T-SMAALP.Pol_year" "Year" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-POLCOM.Inception
"T-POLCOM.Inception" ? ? "date" ? ? ? ? ? ? no ? no no "13.2" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-POLCOM.Expiry
"T-POLCOM.Expiry" ? ? "date" ? ? ? ? ? ? no ? no no "13.4" yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-POLCOM.EndInception
"T-POLCOM.EndInception" "Amd. Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" ? "character" ? ? ? ? ? ? no ? no no "6" yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-POLCOM.Anl_Premium
"T-POLCOM.Anl_Premium" "Annual Premium" ? "decimal" ? ? ? ? ? ? no ? no no "17.2" yes no no "U" "" ""
     _FldNameList[9]   > Temp-Tables.T-POLCOM.Net_Frq
"T-POLCOM.Net_Frq" ? ">>>,>>>,>>9.99<" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   = Temp-Tables.T-SMAALP.VarRate
     _FldNameList[11]   > Temp-Tables.T-ALPINS.InsAge
"T-ALPINS.InsAge" "Ins. Age" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   = Temp-Tables.T-SMAALP.Income
     _FldNameList[13]   > "_<CALC>"
"T-POLCOM.POLICY_SEQ MOD 100" "Seq#" "99" ? ? ? ? ? ? ? no "Sequence no" no no ? yes no no "U" "" ""
     _FldNameList[14]   = Temp-Tables.T-SMAALP.CvrA_pct
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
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


&Scoped-define SELF-NAME BN_BOR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_BOR MAIN-WIN
ON CHOOSE OF BN_BOR IN FRAME MAIN-FRAME /* Bordereau */
DO:
   run PrintBord("All"). 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Extract
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Extract MAIN-WIN
ON CHOOSE OF BN_Extract IN FRAME MAIN-FRAME /* Extract */
DO :
  
  
  ASSIGN LD_fdate  = DATE(CB_Months:LOOKUP(CB_Months), 1,INTEGER(LC_Fiscal)).

  IF TRIM(LC_AgtCode) = "" THEN ASSIGN LC_AgtCode = "*" .
  
  
  RUN ValidateData.
  IF RETURN-VALUE <> "" THEN DO: /*data loaded from text file*/
      RUN OPEN_query.
      GET FIRST MAIN-BRW.
      IF AVAILABLE T-POLCOM THEN DO:
          REPOSITION MAIN-BRW TO RECID RECID(T-POLCOM) NO-ERROR.
          APPLY "ENTRY" TO MAIN-BRW.
          APPLY "VALUE-CHANGED" TO MAIN-BRW.
      END.
      IF MAIN-BRW:NUM-ITERATIONS = 0 THEN MESSAGE "No Contracts Available".
      RETURN NO-APPLY. 
  END.
  
  IF LC_OPTION = "2" THEN DO:
      RUN ExtractData. 
      APPLY "VALUE-CHANGED" TO CB_MONTHS.
  END.
  
  GET FIRST MAIN-BRW.
  IF AVAILABLE T-POLCOM THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(T-POLCOM) NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_NDay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_NDay MAIN-WIN
ON CHOOSE OF Bn_NDay IN FRAME MAIN-FRAME /* Next Day */
DO:
  assign LC_Fiscal:SCREEN-VALUE = string(int(LC_Fiscal:SCREEN-VALUE) + 1).
  APPLY "LEAVE" TO LC_Fiscal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PDay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PDay MAIN-WIN
ON CHOOSE OF Bn_PDay IN FRAME MAIN-FRAME /* Previous Day */
DO:
  assign LC_Fiscal:SCREEN-VALUE = string(int(LC_Fiscal:SCREEN-VALUE) - 1).
  APPLY "LEAVE" TO LC_Fiscal.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Print MAIN-WIN
ON CHOOSE OF BN_Print IN FRAME MAIN-FRAME /* Print One */
DO:
  run PrintBord("One"). 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Process
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Process MAIN-WIN
ON CHOOSE OF BN_Process IN FRAME MAIN-FRAME /* Process */
DO :
  
  RUN ProcessData. 
    
  GET FIRST MAIN-BRW.
  IF AVAILABLE T-POLCOM THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(T-POLCOM) NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_TCHTBL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TCHTBL MAIN-WIN
ON CHOOSE OF Bn_TCHTBL IN FRAME MAIN-FRAME /* Technical Table */
DO:
    DEF VAR Lret        AS CHAR     NO-UNDO.
    DEF VAR LP_NAME     AS CHAR     NO-UNDO.
    
      RUN GetStr.
    /* RUN INSUR\PROD\ALP\IncreaseSml\IncrPRECOMPUT.P(T-POLCOM.Pol_SerNo,No,"","1").*/
      RUN INSUR\PROD\ALP\IncreaseSml\IncrPRECOMPUT.P(T-POLCOM.Pol_SerNo,NO,"","").
      If Return-Value <> "" Then DO:
          MESSAGE "Error In Computation Process".
          /*RETURN NO-APPLY.*/
      END.
  
      ASSIGN LP_NAME = "INSUR\PROD\ALP\TchTbl.w".
      /* check later */
      /*IF t-stralp.termlifeplan THEN ASSIGN LP_NAME = "INSUR\PROD\ALP\TchTbl_TERM.w".*/
      RUN VALUE(LP_NAME) (T-POLCOM.Pol_SerNo).  
      IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_View MAIN-WIN
ON CHOOSE OF BN_View IN FRAME MAIN-FRAME /* View Contract */
DO:
    FOR EACH SM-ALPDPND:
        DELETE SM-ALPDPND.
    END.
    FOR EACH SM-ALPINS:
        DELETE SM-ALPINS.
    END.
    FOR EACH SM-alpinscvr:
        DELETE SM-alpinscvr.
    END.
    FOR EACH SM-ALPTRM:
        DELETE SM-ALPTRM.
    END.
    FOR EACH SM-POLCOM:
        DELETE SM-POLCOM.
    END.
    FOR EACH SM-SMAALP:
        DELETE SM-SMAALP.
    END.
    /**********************/
    FIND CURRENT T-POLCOM NO-LOCK NO-ERROR.
    IF NOT AVAIL T-POLCOM THEN RETURN NO-APPLY.
    CREATE SM-POLCOM.
    BUFFER-COPY T-POLCOM TO SM-POLCOM.
    
    FOR EACH T-ALPDPND WHERE T-ALPDPND.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK:
        CREATE SM-ALPDPND.
            BUFFER-COPY T-ALPDPND TO SM-ALPDPND.
    END.
    FOR EACH T-ALPINS WHERE T-ALPINS.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK:
        CREATE SM-ALPINS.
            BUFFER-COPY T-ALPINS TO SM-ALPINS.
    END.
    FOR EACH T-alpinscvr WHERE T-alpinscvr.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK:
        CREATE SM-alpinscvr.
            BUFFER-COPY T-alpinscvr TO SM-alpinscvr.
    END.
    FOR EACH T-ALPTRM WHERE T-ALPTRM.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK:
        CREATE SM-ALPTRM.
            BUFFER-COPY T-ALPTRM TO SM-ALPTRM.
    END.
    FOR EACH T-SMAALP WHERE T-SMAALP.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK:
        CREATE SM-SMAALP.
            BUFFER-COPY T-SMAALP TO SM-SMAALP.
    END.
    
    
    RUN ViewPol.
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


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-FRAME /* Help */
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


&Scoped-define SELF-NAME CB_Months
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Months MAIN-WIN
ON VALUE-CHANGED OF CB_Months IN FRAME MAIN-FRAME
DO:
  DEF VAR li_Month  as int  no-undo.
  DEF VAR lc_Month  as char no-undo.

  Assign CB_Months
         LC_Month  = CB_Months
         LI_Month  = self:LOOKUP(LC_Month)
         LD_fdate  = DATE(LI_Month, 1,INTEGER(LC_Fiscal))
         LD_tdate  = IF (li_Month = 12)
                        THEN DATE(12,31,INTEGER(LC_Fiscal))
                        ELSE DATE((li_Month + 1),1,INTEGER(LC_Fiscal)) - 1.
  
  DISPLAY LD_fdate LD_tdate WITH FRAME MAIN-FRAME.
  
 /* IF LD_fDate = LD_NextMonth THEN ASSIGN LD_fDate = 1/1/1900.*/
  
 
  RUN OPEN_QUERY.
  APPLY "ENTRY" TO MAIN-BRW.
  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Prod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Prod MAIN-WIN
ON VALUE-CHANGED OF CB_Prod IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN {&SELF-NAME}
         {INCL\GETCOMBO.I LCB_PROD CB_PROD}.
  IF LCB_PROD = "*" THEN ASSIGN LC_PROD1 = ""
                                LC_PROD2 = "ZZZ".
                    ELSE ASSIGN LC_PROD1 = LCB_PROD
                                LC_PROD2 = LC_PROD1.
  RUN OPEN_QUERY.
  APPLY "ENTRY" TO MAIN-BRW.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Agency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agency MAIN-WIN
ON LEAVE OF LC_Agency IN FRAME MAIN-FRAME /* Agency */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_AgtCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgtCode MAIN-WIN
ON HELP OF LC_AgtCode IN FRAME MAIN-FRAME /* Agent */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.

  RUN Help\Agents.w(true, Input-output Lc_Return).
    
  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             LC_AgtName:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.

  APPLY "ENTRY" TO SELF.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgtCode MAIN-WIN
ON LEAVE OF LC_AgtCode IN FRAME MAIN-FRAME /* Agent */
DO:
  ASSIGN {&SELF-NAME}.
  IF TRIM(LC_AgtCode:SCREEN-VALUE) <> "" THEN DO:
        FIND AGENTS WHERE AGENTS.Agt_Code = LC_AgtCode NO-LOCK NO-ERROR.
        IF NOT AVAILABLE AGENTS THEN DO:
             MESSAGE "AGENT CODE Not Found !" VIEW-AS ALERT-BOX ERROR.
             APPLY "HELP" TO SELF.
             RETURN NO-APPLY.
        END.
        find Persons where Persons.Pin = AGENTS.PIN.
        ASSIGN LC_AgtName:SCREEN-VALUE = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
  END.
  ELSE DO: 
      ASSIGN LC_AgtCode = "*".
     /* MESSAGE "Invalid Code!" SKIP(1) VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO SELF.*/
  END.   
  RUN OPEN_Query. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Fiscal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Fiscal MAIN-WIN
ON LEAVE OF LC_Fiscal IN FRAME MAIN-FRAME
DO:
  DEF VAR li_Month  as int  no-undo.
  DEF VAR lc_Month  as char no-undo.
  ASSIGN LI_WORK = INTEGER(LC_Fiscal:SCREEN-VALUE).
  IF LI_Work < 100 THEN DO:
     IF LI_WORK < 90 
        THEN LI_WORK = 2000 + LI_Work.
        ELSE LI_WORK = 1900 + LI_Work.
     ASSIGN LC_Fiscal:SCREEN-VALUE = STRING(LI_WORK,"9999").
  END.
  
  IF (LI_Work > YEAR(TODAY) and month(today) < 2 ) OR
     LI_WORK < (YEAR(TODAY) - 10) THEN DO:
     MESSAGE "Invalid Fiscal Year".
     ASSIGN LC_Fiscal:SCREEN-VALUE = LC_Fiscal.
     RETURN NO-APPLY.
  END.

  ASSIGN LC_Fiscal
         LC_Month  = CB_Months:SCREEN-VALUE.
         LI_Month  = CB_Months:LOOKUP(lc_Month).
         LD_fdate  = DATE(li_Month, 1,INTEGER(LC_Fiscal)).
         LD_tdate = IF (li_Month = 12)
                        THEN DATE(12,31,INTEGER(LC_Fiscal))
                        ELSE DATE((li_Month + 1),1,INTEGER(LC_Fiscal)) - 1.
  DISPLAY LD_fdate
          LD_tdate
     WITH FRAME MAIN-FRAME.
  {&OPEN-QUERY-RM-BRW}
  RUN OPEN_QUERY.
  APPLY "ENTRY" TO MAIN-BRW.

  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Show MAIN-WIN
ON VALUE-CHANGED OF LI_Show IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME}.
    CASE {&SELF-NAME}:
        WHEN 0 THEN ASSIGN LI_AmdSeq = 0.
        WHEN 1 THEN ASSIGN LI_AmdSeq = 1.
        WHEN 2 THEN ASSIGN LI_AmdSeq = 2.
        WHEN 3 THEN ASSIGN LI_AmdSeq = 3.
    END CASE.
    RUN OPEN_QUERY. 
    APPLY "Entry" TO main-brw.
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
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  
   {incl\TM-MNVCh.i}
  
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      RUN UPDATE_BUTTONS.
      RUN FILL_MSG.
   END.
   ELSE DO:
      RUN EMPTY_SCR.
   END.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME     = 100.

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library           */


{INSUR\PROD\ALP\IncreaseSml\CvrIncr.msc}             /* MAIN  Table SPECIAL Code - Void file */
ASSIGN GI_OrgSerno = 0.
    
RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
IF RETURN-VALUE <> "" THEN return "error".
ASSIGN DirName  = LC_IMP_D + "\Increase\ALP".

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".


/*MESSAGE DirName.*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTempTables MAIN-WIN 
PROCEDURE CleanTempTables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM PI_SEQ AS INT NO-UNDO.

FOR EACH T-POLCOM WHERE T-POLCOM.POLICY_SEQ >= PI_SEQ:
    FOR EACH T-SMAALP OF T-POLCOM:
        DELETE T-SMAALP.
    END.
    FOR EACH T-ALPDPND OF T-POLCOM:
        DELETE T-ALPDPND.
    END.
    FOR EACH T-ALPINS OF T-POLCOM:
        DELETE T-ALPINS.
    END.
    FOR EACH T-ALPINSCVR OF T-POLCOM:
        DELETE T-ALPINSCVR.
    END.
    FOR EACH T-ALPTRM OF T-POLCOM:
        DELETE T-ALPTRM.
    END.
    FOR EACH T-POLATM OF T-POLCOM:
        DELETE T-POLATM.
    END.
    
    DELETE T-POLCOM.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRec MAIN-WIN 
PROCEDURE CreateRec :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM PI_SEQ AS INT  NO-UNDO.
DEF INPUT PARAM PI_DEP AS INT  NO-UNDO.
DEF INPUT PARAM PC_DEP AS CHAR NO-UNDO.

DEF VAR LC_NAME      AS CHAR NO-UNDO.
DEF VAR LL_SUBS      AS LOG  NO-UNDO.
DEF VAR LC_CASHVALUE AS CHAR NO-UNDO.
DEF VAR LC_AGT       AS CHAR NO-UNDO.
DEF VAR LC_MTH       AS CHAR NO-UNDO.
DEF VAR LC_Holder    AS CHAR NO-UNDO.
DEF VAR LD_SAR       AS DEC  NO-UNDO.

DEF BUFFER B-PERSONS  FOR PERSONS.
DEF BUFFER BB-PERSONS FOR PERSONS.

FIND PERSONS WHERE PERSONS.PIN = T-POLCOM.INSPIN NO-LOCK NO-ERROR.
IF AVAIL PERSONS THEN ASSIGN LC_NAME = {INCL\FULLNAME.I}.
                 ELSE ASSIGN LC_NAME = "-".

FIND BB-PERSONS WHERE BB-PERSONS.PIN = T-POLCOM.PIN NO-LOCK NO-ERROR.
IF AVAIL BB-PERSONS THEN ASSIGN LC_Holder = STRING(T-POLCOM.PIN) + " - " + T-POLCOM.PolicyName.
                    ELSE ASSIGN LC_Holder = "-".

FIND AGENTS WHERE AGENTS.AGT_CODE = T-POLCOM.AGT_CODE NO-LOCK NO-ERROR.
IF AVAIL AGENTS THEN DO:
    FIND B-PERSONS WHERE B-PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
    IF AVAIL B-PERSONS THEN ASSIGN LC_AGT = B-Persons.FirstName + " " + B-Persons.Father + " " + B-Persons.Family.
                       ELSE ASSIGN LC_AGT = "-".
END.

LL_SUBS = NO.
FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = T-POLCOM.POL_SERNO
                       AND T-ALPINSCVR.COVER     = {&DEATH_CVR_CODE} NO-LOCK:
    IF T-ALPINSCVR.CvrSubr  > {&MAX-DTH-SUBS}
       OR ((T-ALPINSCVR.Add_Subr > 0) AND (T-SMAALP.Pol_year <= T-ALPINSCVR.Add_Subryr) ) 
    THEN ASSIGN LL_SUBS = YES.
END.

FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = T-POLCOM.POL_SERNO
                       AND T-ALPINSCVR.COVER     = {&PTD_CVR_CODE} NO-LOCK:
    IF T-ALPINSCVR.CvrSubr  > {&MAX-PTD-SUBS} THEN ASSIGN LL_SUBS = YES.
END.

FIND T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = T-POLCOM.POL_SERNO 
                   AND T-ALPINSCVR.PIN       = T-POLCOM.INSPIN
                   AND T-ALPINSCVR.COVER     = {&DEATH_CVR_CODE} NO-LOCK NO-ERROR.
IF AVAIL T-ALPINSCVR THEN ASSIGN LD_SAR = T-ALPINSCVR.SumAtRisk.

ASSIGN LC_CASHVALUE = DQ-LOOKUP("CASH_VALUE",T-SMAALP.Amnd_Data,"0","=|")
       LC_MTH       = CB_MONTHS + " " + LC_FISCAL.

CREATE DOCDET.                                             
ASSIGN DOCDET.DOCTYPE     = "INCR" + GC_STATION           
       DOCDET.POL_SERNO   = T-POLCOM.POL_SERNO        
       DOCDET.SUB_SERNO   = PI_SEQ 
       DOCDET.DET_SECTION = T-POLCOM.AGT_CODE 
       DOCDET.Det_Seq     = PI_DEP                              
       DOCDET.DET_TYPE    = "" 
       DOCDET.DET_FLD1    = T-POLCOM.PRODUCT + "|" + STRING(T-POLCOM.POLICY_NO) + "|" + T-POLCOM.Pay_Frq + "|" + T-POLCOM.Pay_Mode + "|" + CURRENCY.CUR_SHORT
       DOCDET.DET_FLD2    = /*STRING(T-POLCOM.NEXT_PREMIUM,"99/99/9999")*/
                            STRING(T-POLCOM.EndInception,"99/99/9999") + "|" + STRING(T-SMAALP.POL_YEAR) + "|" + STRING(T-SMAALP.CNTRPRD)
       DOCDET.DET_FLD3    = TRIM(STRING(T-POLCOM.Anl_Premium,">>>,>>>,>>9")) + "|" + TRIM(STRING(T-POLCOM.Net_Frq,">>>,>>>,>>9")) + "|" 
                          + TRIM(STRING(LD_SAR,">>>,>>>,>>>,>>9"))      
       DOCDET.DET_FLD4    = STRING(T-SMAALP.CvrA_var) + "|" + STRING(T-SMAALP.CvrB_var) + "|" + STRING(T-SMAALP.CvrC_var) + "|" 
                          + STRING(T-SMAALP.CvrA_pct) + "|" + STRING(T-SMAALP.CvrB_pct) + "|" + STRING(T-SMAALP.CvrC_pct)
       DOCDET.DET_FLD5    = TRIM(STRING(T-SMAALP.CvrA_amt,">>>,>>>,>>9")) + "|" + TRIM(STRING(T-SMAALP.CvrB_amt,">>>,>>>,>>9")) + "|" + STRING(T-SMAALP.CvrB_mth) + "|" 
                          + TRIM(STRING(T-SMAALP.CvrC_amt,">>>,>>>,>>9")) 
       DOCDET.DET_FLD6    = PC_Dep
       DOCDET.DET_FLD7    = STRING(T-SMAALP.War_pct) + "|" + STRING(T-SMAALP.Acc_pct) + "|" 
                          + TRIM(STRING(T-SMAALP.Income,">>>,>>>,>>9")) + "|" + STRING(T-SMAALP.PrmPct) + "|" 
                          + STRING(TODAY,"99/99/9999")
       DOCDET.DET_FLD8    = TRIM(STRING(DEC(LC_CASHVALUE),">>>,>>>,>>>,>>9")) + "|" + STRING(LL_SUBS) + "|" + LC_MTH + "|" + STRING(T-POLCOM.INSPIN) + "|" + LC_NAME + "|" 
                          + STRING(T-ALPINS.INSAGE) + "|" + LC_AGT + "|" + LC_Holder.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREAT_TMP MAIN-WIN 
PROCEDURE CREAT_TMP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   DEF INPUT PARAMETER PI_POL AS char NO-UNDO.
   CREATE TMP-POL.
   ASSIGN TMP-POL.Ti-POL1 = PI_POL.
   RELEASE TMP-POL.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DEL_TMP MAIN-WIN 
PROCEDURE DEL_TMP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_POL AS char NO-UNDO.

FIND TMP-POL WHERE TMP-POL.Ti-POL = PI_POL EXCLUSIVE NO-WAIT NO-ERROR.
IF AVAILABLE TMP-POL THEN DO:
   DELETE TMP-POL.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpAll MAIN-WIN 
PROCEDURE DumpAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LC_IMP_D = DirName + "\CvrIncrDump" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".

OUTPUT STREAM t-stream TO VALUE(LC_IMP_D).

EXPORT STREAM t-STREAM DELIMITER ","
                   "AGENT"
                   "Product"       
                   "Policy"   
                   "PIN"  
                   "Name"
                   "Inception"     
                   "Expiry"        
                   "Next Premium"  
                   "C/y"      
                   "Pay Frq"       
                   "Net Frq"       
                   "Ann. Prem."   
                   "Total Prem." 
                   "Status"
                   "Income" "Cover A" "Cover B" "Cover C" 
                   /*"Cover " "Sum Insured" "Sum at Risk"*/ .  

FOR EACH T-POLCOM NO-LOCK,
    EACH T-SMAALP WHERE T-SMAALP.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK,
    EACH PERSONS WHERE PERSONS.PIN = T-POLCOM.INSPIN NO-LOCK,
    EACH CURRENCY OF T-POLCOM NO-LOCK /*,
    EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK */:
    EXPORT STREAM T-stream DELIMITER ","
        T-POLCOM.AGT_CODE
        T-POLCOM.Product 
        T-POLCOM.Policy_No 
        T-POLCOM.INSPIN /*T-alpinscvr.PIN */
        PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
        string(T-POLCOM.Inception,"99/99/9999")
        string(T-POLCOM.Expiry,"99/99/9999") 
        string(T-POLCOM.Next_Premium,"99/99/9999") 
        CURRENCY.CUR_SHORT 
        T-POLCOM.Pay_Frq 
        T-POLCOM.Net_Frq 
        T-POLCOM.Anl_Premium 
        T-POLCOM.Total_Premium
        T-POLCOM.Status_Code
        T-SMAALP.Income
        T-SMAALP.CvrA_amt 
        T-SMAALP.CvrB_amt 
        T-SMAALP.CvrC_amt 
        /*T-alpinscvr.Cover 
        T-alpinscvr.SI_Amt 
        T-alpinscvr.SumAtRisk*/.
       
END.
OUTPUT STREAM T-stream CLOSE.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EMPTY_SCR MAIN-WIN 
PROCEDURE EMPTY_SCR :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
       FIND ALPINS WHERE ALPINS.POL_SERNO = 0
                     AND ALPINS.PIN       = 0 NO-LOCK NO-ERROR.
       FIND PERSONS WHERE PERSONS.PIN = 0 NO-LOCK NO-ERROR.
       FIND I-PERSONS WHERE I-PERSONS.PIN = 0 NO-LOCK NO-ERROR.
       ASSIGN LC_PROD:SCREEN-VALUE = ""
              LC_AGT:SCREEN-VALUE = ""
              LC_Agency:SCREEN-VALUE = ""
              LC_HOLDER:SCREEN-VALUE = ""
              LC_INSURED:SCREEN-VALUE = ""
              .
END.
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
  DISPLAY CB_Prod CB_Months LC_Fiscal LI_Show LD_TDATE LD_FDATE LC_AgtCode 
          LC_AgtName LC_Message LC_Holder LC_prod LC_INSURED LC_agt 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Delete B_ORDER B_Reports B_HELP Btn_Done Bn_PDay Bn_NDay 
         CB_Prod CB_Months LC_Fiscal LI_Show LC_AgtCode MAIN-BRW Bn_TCHTBL 
         LC_Message 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExtractData MAIN-WIN 
PROCEDURE ExtractData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN CleanTempTables(0).

   RUN INSUR\PROD\ALP\IncreaseSml\CvrIncr-Ext.p(LD_FDate,LD_TDate).
   IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "An Error Occured While Extracting Data : [" + RETURN-VALUE + "]"
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   RUN SaveFiles.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   RUN OPEN_QUERY.
   APPLY "ENTRY" TO MAIN-BRW.           
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_CB MAIN-WIN 
PROCEDURE FILL_CB :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_LIST AS CHAR NO-UNDO.
DEF BUFFER B-PRODUCT  FOR PRODUCT.
DEF BUFFER B-CURRENCY FOR CURRENCY.
DEF BUFFER B-AGENCY   FOR AGENCY.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_WORK = ""
          LC_LIST = "".
         
   DO LI_I = 1 TO NUM-ENTRIES({&PROD-LIST}) :
       FIND B-PRODUCT WHERE B-PRODUCT.PRODUCT = ENTRY(LI_I,{&PROD-LIST})
                        AND B-PRODUCT.ALProduct NO-LOCK NO-ERROR.
       IF NOT AVAIL B-PRODUCT THEN NEXT.
       ASSIGN LC_WORK = LC_WORK + "," + B-PRODUCT.Prod_Desc
              LC_LIST = LC_LIST + "," + B-PRODUCT.PRODUCT.
   END.
   
   ASSIGN cb_PROD:PRIVATE-DATA = "All" + LC_WORK + "|" + "*" + LC_LIST.
   assign LCB_PROD = "*"
          LC_PROD1 = ""
          LC_PROD2 = "ZZZ".
   ASSIGN {INCL\INICOMBO.I CB_PROD}
          {INCL\SETCOMBO.I LCB_PROD CB_PROD}
          CB_PROD:SCREEN-VALUE = CB_PROD.
   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Msg MAIN-WIN 
PROCEDURE Fill_Msg :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEFINE BUFFER OLD-POLCOM    FOR T-POLCOM.
    DEFINE BUFFER OLD-ALPINSCVR FOR T-ALPINSCVR.
    DEF VAR LD_WORK2 AS DEC NO-UNDO.

    ASSIGN LD_WORK  = 0 
           LD_WORK2 = 0 .

    ASSIGN LC_Message = "Pol. Serial = " + STRING(t-polcom.pol_serno).
    
    FIND T-SMAALP WHERE T-SMAALP.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF AVAIL T-SMAALP THEN ASSIGN LC_Message = LC_Message + CHR(13) 
                                             + "SOP = " + STRING(T-SMAALP.SoPortFolio).
    FIND T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = T-POLCOM.POL_SERNO 
                       AND T-ALPINSCVR.PIN       = T-POLCOM.INSPIN
                       AND T-ALPINSCVR.COVER     = {&DEATH_CVR_CODE} NO-LOCK NO-ERROR.
    IF AVAIL T-ALPINSCVR THEN ASSIGN LD_WORK = T-ALPINSCVR.SumAtRisk.

    /*FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = T-POLCOM.POL_SERNO 
                           AND T-ALPINSCVR.COVER     = {&DEATH_CVR_CODE} NO-LOCK:
        ASSIGN LD_WORK = LD_WORK + T-ALPINSCVR.SumAtRisk.
    END.*/
    ASSIGN LC_Message = LC_Message + CHR(13) 
                      + "NEW SAR = " + STRING(LD_WORK).
    FIND OLD-POLCOM WHERE OLD-POLCOM.REC_TYPE = "1"
                      AND OLD-POLCOM.PRODUCT  = T-POLCOM.PRODUCT
                      AND OLD-POLCOM.POLICY_NO = T-POLCOM.POLICY_NO
                      AND OLD-POLCOM.POLICY_SEQ MOD 100 = 0 NO-LOCK NO-ERROR.
    IF AVAIL OLD-POLCOM THEN DO:
        ASSIGN GI_ORGSERNO = OLD-POLCOM.POL_SERNO.
    END.
    FIND OLD-POLCOM WHERE OLD-POLCOM.REC_TYPE = "0"
                      AND OLD-POLCOM.PRODUCT  = T-POLCOM.PRODUCT
                      AND OLD-POLCOM.POLICY_NO = T-POLCOM.POLICY_NO
                      AND OLD-POLCOM.POLICY_SEQ MOD 100 = 1 NO-LOCK NO-ERROR.
    IF AVAIL OLD-POLCOM THEN DO:
        FIND OLD-ALPINSCVR WHERE OLD-ALPINSCVR.POL_SERNO = OLD-POLCOM.POL_SERNO 
                             AND OLD-ALPINSCVR.PIN       = OLD-POLCOM.INSPIN
                             AND OLD-ALPINSCVR.COVER     = {&DEATH_CVR_CODE} NO-LOCK NO-ERROR.
        IF AVAIL OLD-ALPINSCVR THEN ASSIGN LD_WORK2 = OLD-ALPINSCVR.SumAtRisk.
        /*FOR EACH OLD-ALPINSCVR WHERE OLD-ALPINSCVR.POL_SERNO = OLD-POLCOM.POL_SERNO 
                                 AND OLD-ALPINSCVR.COVER     = {&DEATH_CVR_CODE} NO-LOCK:
            ASSIGN LD_WORK2 = LD_WORK2 + OLD-ALPINSCVR.SumAtRisk.
        END.*/
        ASSIGN LC_Message = LC_Message + " | "
                          + "OLD SAR = " + STRING(LD_WORK2) + " | "
                          + "DIFFERENCE = " + STRING(LD_WORK - LD_WORK2) + " | "
                          + T-SMAALP.AMND_DATA.
    END.

    DISPLAY LC_MESSAGE.
    RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetStr MAIN-WIN 
PROCEDURE GetStr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_prdalp AS CHAR NO-UNDO.
DEF VAR li_fltseq AS INT  NO-UNDO.

FIND FIRST POLCOM WHERE POLCOM.REC_TYPE     = "1"
              AND POLCOM.PRODUCT            = T-POLCOM.PRODUCT
              AND POLCOM.POLICY_NO          = T-POLCOM.POLICY_NO
              /*AND POLCOM.POLICY_SEQ MOD 100 = 0 */ NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".

RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_prdalp,OUTPUT li_fltseq).
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
for each T-STRALP:
    delete T-STRALP.
end.

CREATE T-STRALP.
ASSIGN T-STRALP.Product = LC_prdalp + "/" + TRIM(STRING(POLCOM.POL_SERNO))
       T-STRALP.Str_No  = li_fltseq
       T-STRALP.LstCur  = polcom.cur_code.
RELEASE T-STRALP.

RUN INSUR\PROD\ALPFILLSTR.P.

IF RETURN-VALUE <> "" THEN RETURN "Could Not Get Product Strategy".
FIND FIRST T-STRALP NO-LOCK NO-ERROR.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET_DATES MAIN-WIN 
PROCEDURE GET_DATES :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    
    ASSIGN LD_FDATE = date(MONTH(TODAY) + 1, 1, YEAR(TODAY)).
    run lib\Lastday.p (LD_FDATE, output li_work).
    ASSIGN LD_TDATE        = date(month(LD_FDATE),li_work,year(LD_FDATE))
           LD_NextMonth    = date(month(TODAY) + 1,1,year(TODAY))
           LD_CurrentMonth = date(month(TODAY),1,year(TODAY)).
    
    assign lc_fiscal = string(year(ld_tdate),"9999")
           CB_Months = entry(month(ld_tdate),LC_Months).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE get_rowid_brw MAIN-WIN 
PROCEDURE get_rowid_brw :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
def output parameter li_firstrow as CHAR no-undo.
def output parameter li_lastrow  as CHAR no-undo.
get first main-brw no-lock.
IF AVAILABLE T-POLCOM THEN assign li_firstrow = T-POLCOM.PRODUCT + string(T-POLCOM.policy_no,"999999999").
                      ELSE assign li_firstrow = "".
        
        /*
        (string(T-ALPSUBS.Issued)  +
         String(T-ALPSUBS.AgencyNo,"999") + 
         T-ALPSUBS.PRODUCT + 
         string(T-ALPSUBS.policy_no,"999999999"))
        */

get LAST main-brw no-lock.
IF AVAILABLE T-POLCOM THEN assign li_LASTrow = T-POLCOM.PRODUCT + string(T-POLCOM.policy_no,"999999999").
                       ELSE assign li_LASTrow = "".
       /*
      (string(T-ALPSUBS.Issued)  + 
       string(T-ALPSUBS.AgencyNo,"999") + 
       T-ALPSUBS.PRODUCT + 
       string(T-ALPSUBS.policy_no,"999999999"))
       */
                     

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFiles MAIN-WIN 
PROCEDURE LoadFiles :
DO WITH FRAME MAIN-FRAME:
   RUN CleanTempTables(0).
   
   /* POLCOM */
   INPUT STREAM R-STREAM FROM VALUE(LC_PolFile).
   REPEAT:
      CREATE T-POLCOM.
      IMPORT STREAM R-STREAM T-POLCOM.
   END.
   FIND T-POLCOM WHERE T-POLCOM.POL_SERNO = 0 NO-ERROR.
   IF AVAIL T-POLCOM THEN DELETE T-POLCOM.
   INPUT STREAM R-STREAM CLOSE.

    /* SMAALP */
   INPUT STREAM R-STREAM FROM VALUE(LC_SMAFile).
   REPEAT:
      CREATE T-SMAALP.
      IMPORT STREAM R-STREAM T-SMAALP.
   END.
   FIND T-SMAALP WHERE T-SMAALP.POL_SERNO = 0 NO-ERROR.
   IF AVAIL T-SMAALP THEN DELETE T-SMAALP.
   INPUT STREAM R-STREAM CLOSE.

    /* ALPINS */
   INPUT STREAM R-STREAM FROM VALUE(LC_INSFile).
   REPEAT:
      CREATE T-ALPINS.
      IMPORT STREAM R-STREAM T-ALPINS.
   END.
   FIND T-ALPINS WHERE T-ALPINS.POL_SERNO = 0 NO-ERROR.
   IF AVAIL T-ALPINS THEN DELETE T-ALPINS.
   INPUT STREAM R-STREAM CLOSE.

    /* ALPINSCVR */
   INPUT STREAM R-STREAM FROM VALUE(LC_CVRFile).
   REPEAT:
      CREATE T-ALPINSCVR.
      IMPORT STREAM R-STREAM T-ALPINSCVR.
   END.
   FIND T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = 0 NO-ERROR.
   IF AVAIL T-ALPINSCVR THEN DELETE T-ALPINSCVR.
   INPUT STREAM R-STREAM CLOSE.

    /* ALPDPND */
   INPUT STREAM R-STREAM FROM VALUE(LC_DPNFile).
   REPEAT:
      CREATE T-ALPDPND.
      IMPORT STREAM R-STREAM T-ALPDPND.
   END.
   FIND T-ALPDPND WHERE T-ALPDPND.POL_SERNO = 0 NO-ERROR.
   IF AVAIL T-ALPDPND THEN DELETE T-ALPDPND.
   INPUT STREAM R-STREAM CLOSE.

   /* ALPTRM */
   INPUT STREAM R-STREAM FROM VALUE(LC_TRMFile).
   REPEAT:
      CREATE T-ALPTRM.
      IMPORT STREAM R-STREAM T-ALPTRM.
   END.
   FIND T-ALPTRM WHERE T-ALPTRM.POL_SERNO = 0 NO-ERROR.
   IF AVAIL T-ALPTRM THEN DELETE T-ALPTRM.
   INPUT STREAM R-STREAM CLOSE.

    /* POLATM */
   INPUT STREAM R-STREAM FROM VALUE(LC_ATMFile).
   REPEAT:
      CREATE T-POLATM.
      IMPORT STREAM R-STREAM T-POLATM.
   END.
   FIND T-POLATM WHERE T-POLATM.POL_SERNO = 0 NO-ERROR.
   IF AVAIL T-POLATM THEN DELETE T-POLATM.
   INPUT STREAM R-STREAM CLOSE.
 
END.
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
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   
&ENDIF

{incl\TM-IPOQr.i} 

&UNDEFINE MAIN-OTHER-INDEXES
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &UNDEFINE CHILD-OTHER-INDEXES
&ENDIF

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

DEF VAR iSeq                AS INT      NO-UNDO.
DEF VAR iDep                AS INT      NO-UNDO.
DEF VAR cDep                AS CHAR     NO-UNDO.
DEF VAR cDepSch             AS CHAR     NO-UNDO.
DEF VAR cDepTrm             AS CHAR     NO-UNDO.

FOR EACH T-POLCOM  NO-LOCK,
    EACH T-SMAALP  WHERE T-SMAALP.POL_SERNO  = T-POLCOM.POL_SERNO NO-LOCK,
    EACH T-ALPINS  WHERE T-ALPINS.POL_SERNO  = T-POLCOM.POL_SERNO 
                     AND T-ALPINS.PIN        = T-POLCOM.INSPIN NO-LOCK,
    EACH CURRENCY  WHERE CURRENCY.CUR_CODE   = T-POLCOM.CUR_CODE NO-LOCK:
    
    ASSIGN iSeq = (T-POLCOM.POLICY_SEQ MOD 100).
    IF iSeq = 0 THEN NEXT.

    ASSIGN cDepSch = ""
           cDepTrm = ""
           cDep    = ""
           iDep    = 0.

    IF T-SMAALP.CvrC_amt > 0 THEN DO:
        FOR EACH T-ALPDPND WHERE T-ALPDPND.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK: 
            ASSIGN iDep    = T-ALPDPND.Dp_seq
                   cDepTrm = STRING(T-ALPDPND.Dp_Schl_Term_Age,"99")
                   cDepSch = cDepSch + "^" + TRIM(STRING(T-ALPDPND.Dp_CvrC_pct)) + " / " + TRIM(STRING(T-ALPDPND.Dp_Schooling,">>>,>>>,>>9")).
        END.
        cDepSch = SUBSTR(cDepSch,2).
    END.
    cDep = cDepSch + "|" + cDepTrm.
    RUN CreateRec(iSeq,iDep,cDep).
END.         

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintBord MAIN-WIN 
PROCEDURE PrintBord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM LC_Option AS CHAR NO-UNDO.

DEF VAR LC_RepLib           AS CHAR     NO-UNDO.
DEF VAR LC_RepName          AS CHAR     NO-UNDO.
DEF VAR LC_Filter           AS CHAR     NO-UNDO     FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR     NO-UNDO.
DEF VAR LC_TITLE            AS CHAR     NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR     NO-UNDO.
DEF VAR LI_Copies           AS INT      NO-UNDO.

FOR EACH DOCPRINT WHERE DOCPRINT.DOCTYPE = "INCR" + GC_STATION 
                   /*and DOCPRINT.Pol_SerNo = INT(GC_STATION)*/: 
    DELETE DOCPRINT.
END.
FOR EACH DOCDET WHERE DOCDET.DOCTYPE = "INCR" + GC_STATION 
                  /*and DOCDET.Pol_SerNo = INT(GC_STATION)*/:  
    DELETE DOCDET.
END.
DO TRANSACTION:
    CREATE DOCPRINT.
    ASSIGN DOCPRINT.DOCTYPE   = "INCR" + GC_STATION
           DOCPRINT.Pol_SerNo = 0 /*INT(GC_STATION)*/
           DOCPRINT.SUB_SERNO = 0
           DOCPRINT.PRODUCT   = ""
           DOCPRINT.WORDDOC   = "INCR"
           DOCPRINT.WORDHDR   = "INCR"
           DOCPRINT.CREATEDON = TODAY 
           DOCPRINT.DOCLANG   = "0"
           DOCPRINT.ISPRINTED = YES
           DOCPRINT.PRINTEDBY = GI_UserNo
           DOCPRINT.PRINTEDON = TODAY
           DOCPRINT.REPRINTBY = 0
           DOCPRINT.REPRINTON = TODAY
           DOCPRINT.REPRINTS  = 0.
END.

IF LC_Option = "All" THEN RUN PrintAll.
                     ELSE RUN PrintOne.
/*
FOR EACH T-POLCOM  NO-LOCK,
    EACH T-SMAALP  WHERE T-SMAALP.POL_SERNO  = T-POLCOM.POL_SERNO NO-LOCK,
    EACH T-ALPINS  WHERE T-ALPINS.POL_SERNO  = T-POLCOM.POL_SERNO 
                     AND T-ALPINS.PIN        = T-POLCOM.INSPIN NO-LOCK,
    EACH CURRENCY  WHERE CURRENCY.CUR_CODE   = T-POLCOM.CUR_CODE NO-LOCK:
    
    ASSIGN iSeq = (T-POLCOM.POLICY_SEQ MOD 100).
    IF iSeq = 0 THEN NEXT.

    ASSIGN cDepSch = ""
           cDepTrm = ""
           cDep    = ""
           iDep    = 0.

    IF T-SMAALP.CvrC_amt > 0 THEN DO:
        FOR EACH T-ALPDPND WHERE T-ALPDPND.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK: 
            ASSIGN iDep    = T-ALPDPND.Dp_seq
                   cDepTrm = STRING(T-ALPDPND.Dp_Schl_Term_Age,"99")
                   cDepSch = cDepSch + "^" + TRIM(STRING(T-ALPDPND.Dp_CvrC_pct)) + " / " + TRIM(STRING(T-ALPDPND.Dp_Schooling,">>>,>>>,>>9")).
        END.
        cDepSch = SUBSTR(cDepSch,2).
    END.
    cDep = cDepSch + "|" + cDepTrm.
    RUN CreateRec(iSeq,iDep,cDep).
END.                                                           
*/

ASSIGN LC_RepLib          = "insur\prod\alp\IncreaseSml\CvrIncr.prl"                          
       LC_Title           = "Coverage Increase Bordereau"
       LC_RepName         = "Bordereau"
       LC_OtherParameters = ""
       LI_Copies          = 0    /* Set to 0 to enable the user to choose */
       LC_FilterType      = "O" 
       LC_Filter = 'DOCPRINT.DOCTYPE = "' +  DOCPRINT.DOCTYPE + '"' /*+ ' AND DOCPRINT.Pol_SerNo = ' + STRING(DOCPRINT.Pol_SerNo)*/. 
    
IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
   MESSAGE "Printing From:" SKIP(1)
           " - Library:" LC_RepLib SKIP
           " - Report:"  LC_RepName SKIP
           " - Filter:"  LC_Filter. 
END.

RUN UTIL\r-print.w (LC_RepLib, LC_RepName, LC_Title, LC_FilterType, LC_Filter, LC_OtherParameters, LI_Copies). 

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintOne MAIN-WIN 
PROCEDURE PrintOne :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR iSeq                AS INT      NO-UNDO.
DEF VAR iDep                AS INT      NO-UNDO.
DEF VAR cDep                AS CHAR     NO-UNDO.
DEF VAR cDepSch             AS CHAR     NO-UNDO.
DEF VAR cDepTrm             AS CHAR     NO-UNDO.

DEF VAR LC_prod AS CHAR NO-UNDO.
DEF VAR li_pol  AS INT  NO-UNDO.

ASSIGN LC_prod = t-polcom.product
       li_pol  = t-polcom.policy_no.

FOR EACH T-POLCOM  WHERE t-polcom.rec_Type = "0"
                     AND t-polcom.product  = LC_prod 
                     AND t-polcom.policy_no = li_pol NO-LOCK,
    EACH T-SMAALP  WHERE T-SMAALP.POL_SERNO  = T-POLCOM.POL_SERNO NO-LOCK,
    EACH T-ALPINS  WHERE T-ALPINS.POL_SERNO  = T-POLCOM.POL_SERNO 
                     AND T-ALPINS.PIN        = T-POLCOM.INSPIN NO-LOCK,
    EACH CURRENCY  WHERE CURRENCY.CUR_CODE   = T-POLCOM.CUR_CODE NO-LOCK:
    
    ASSIGN iSeq = (T-POLCOM.POLICY_SEQ MOD 100).
    IF iSeq = 0 THEN NEXT.

    ASSIGN cDepSch = ""
           cDepTrm = ""
           cDep    = ""
           iDep    = 0.

    IF T-SMAALP.CvrC_amt > 0 THEN DO:
        FOR EACH T-ALPDPND WHERE T-ALPDPND.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK: 
            ASSIGN iDep    = T-ALPDPND.Dp_seq
                   cDepTrm = STRING(T-ALPDPND.Dp_Schl_Term_Age,"99")
                   cDepSch = cDepSch + "^" + TRIM(STRING(T-ALPDPND.Dp_CvrC_pct)) + " / " + TRIM(STRING(T-ALPDPND.Dp_Schooling,">>>,>>>,>>9")).
        END.
        cDepSch = SUBSTR(cDepSch,2).
    END.
    cDep = cDepSch + "|" + cDepTrm.
    RUN CreateRec(iSeq,iDep,cDep).
END.         

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessData MAIN-WIN 
PROCEDURE ProcessData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN CleanTempTables(1).

   RUN INSUR\PROD\ALP\IncreaseSml\CvrIncr-Prc.p.
   IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "An Error Occured While Processing Data : [" + RETURN-VALUE + "]"
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   
   RUN SaveFiles.
   
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   RUN OPEN_QUERY.
   APPLY "ENTRY" TO MAIN-BRW.           
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRV100 MAIN-WIN 
PROCEDURE PRV100 :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PIPOL AS CHAR NO-UNDO.
DEF VAR LI  AS INT NO-UNDO.
DEF VAR LR  AS ROWID NO-UNDO.
DEF VAR LR0 AS ROWID NO-UNDO.
DEFINE BUFFER B-POLCOM FOR T-POLCOM.
ASSIGN LR0 = ROWID(POLCOM).
FIND FIRST B-POLCOM /*  where B-ALPSUBS.Issued >= ld_fdate
                        AND B-ALPSUBS.Issued <= ld_tdate
                        AND B-ALPSUBS.AgencyNo >= LI_AGC1
                        AND B-ALPSUBS.AgencyNo <= LI_AGC2
                        AND B-ALPSUBS.PRODUCT  >= LC_PROD1
                        AND B-ALPSUBS.PRODUCT  <= LC_PROD2
                        and B-ALPSUBS.REFERCODE = LCB_rnw
                        AND CAN-DO(LC_isstyp,B-ALPSUBS.Issu_type)*/ NO-LOCK.
IF NOT AVAILABLE B-POLCOM THEN DO:
                                ASSIGN PIPOL = "".
                                RETURN "".
                             END.
ASSIGN LR = ROWID(B-POLCOM).
FIND B-POLCOM WHERE ROWID(B-POLCOM) = LR0 NO-LOCK.

DO LI = 1 TO LI_MAXROW - 1 :
    FIND PREV  B-POLCOM  /*where B-ALPSUBS.Issued >= ld_fdate
                            AND B-ALPSUBS.Issued <= ld_tdate
                            AND B-ALPSUBS.AgencyNo >= LI_AGC1
                            AND B-ALPSUBS.AgencyNo <= LI_AGC2
                            AND B-ALPSUBS.PRODUCT  >= LC_PROD1
                            AND B-ALPSUBS.PRODUCT  <= LC_PROD2
                            and B-ALPSUBS.REFERCODE = LCB_rnw
                            AND CAN-DO(LC_isstyp,B-ALPSUBS.Issu_type)*/ NO-LOCK.
   IF LR = ROWID(B-POLCOM) THEN LEAVE.
END.
ASSIGN PIPOL = (B-polcom.PRODUCT + string(B-polcom.policy_no,"999999999")).
              /*(string(B-ALPSUBS.Issued) + string(B-ALPSUBS.AgencyNo,"999") + B-ALPSUBS.PRODUCT + string(B-ALPSUBS.policy_no,"999999999")).*/
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RNWLetter MAIN-WIN 
PROCEDURE RNWLetter :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_YEAR     AS CHAR NO-UNDO.
DEF VAR LC_MNTH     AS CHAR NO-UNDO.
DEF VAR Ll_Cancel   AS LOG  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_YEAR = STRING(YEAR (LD_TDATE),"9999")
          LC_MNTH = STRING(MONTH(LD_TDATE),"99"  ).
   RUN INSUR\Prod\ALP\RENEWAL\LTR-RNW.W(LC_YEAR,LC_MNTH,MAIN-WIN, OUTPUT LL_CANCEL).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RNWLIST MAIN-WIN 
PROCEDURE RNWLIST :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_YEAR     AS CHAR NO-UNDO.
DEF VAR LC_MNTH     AS CHAR NO-UNDO.
DEF VAR Ll_Cancel   AS LOG  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_YEAR = STRING(YEAR (LD_TDATE),"9999")
          LC_MNTH = STRING(MONTH(LD_TDATE),"99"  ).
   RUN INSUR\Prod\ALP\RENEWAL\MSG-RNW.W(LC_YEAR,LC_MNTH,MAIN-WIN, OUTPUT LL_CANCEL).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFiles MAIN-WIN 
PROCEDURE SaveFiles :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:

    RUN DumpAll.
    IF RETURN-VALUE = "" THEN MESSAGE "Dump file was created under" SKIP
                                       DirName.
    
    
    /* POLCOM */
    ASSIGN LC_IMP_D = DirName + "\POL" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
       FOR EACH T-POLCOM NO-LOCK,
           EACH T-SMAALP OF T-POLCOM NO-LOCK:
        EXPORT STREAM e-stream T-POLCOM.
    END.
    OUTPUT STREAM e-stream CLOSE.

    /* SMAALP */
    ASSIGN LC_IMP_D = DirName + "\SMA" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
       FOR EACH T-POLCOM NO-LOCK,
           EACH T-SMAALP OF T-POLCOM NO-LOCK:
        EXPORT STREAM e-stream T-SMAALP.
    END.
    OUTPUT STREAM e-stream CLOSE.

   
    /* ALPINS */
    ASSIGN LC_IMP_D = DirName + "\INS" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
    FOR EACH T-ALPINS NO-LOCK:
        EXPORT STREAM e-stream T-ALPINS.
    END.
    OUTPUT STREAM e-stream CLOSE.

    /* ALPINSCVR */
    ASSIGN LC_IMP_D = DirName + "\CVR" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
    FOR EACH T-ALPINSCVR NO-LOCK:
        EXPORT STREAM e-stream T-ALPINSCVR.
    END.
    OUTPUT STREAM e-stream CLOSE.

    /* ALPDPND */
    ASSIGN LC_IMP_D = DirName + "\DPN" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
    FOR EACH T-ALPDPND NO-LOCK:
        EXPORT STREAM e-stream T-ALPDPND.
    END.
    OUTPUT STREAM e-stream CLOSE.

     /* POLATM */
    ASSIGN LC_IMP_D = DirName + "\ATM" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
    FOR EACH T-POLATM NO-LOCK:
        EXPORT STREAM e-stream T-POLATM.
    END.
    OUTPUT STREAM e-stream CLOSE.


    /* ALPTRM */
    ASSIGN LC_IMP_D = DirName + "\TRM" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
    FOR EACH T-ALPTRM NO-LOCK:
        EXPORT STREAM e-stream T-ALPTRM.
    END.
    OUTPUT STREAM e-stream CLOSE.



END.  

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
       Notes: In case you wish to add a new Button then insert the
              following lines:

              IF (LC_FOCUS = "M" AND
                  MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0) OR
                 (LC_FOCUS = "C" AND 
                  CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
                 ASSIGN B_xxxx:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
                        B_yyyy:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
                        etc... .
              ELSE
                 ASSIGN B_xxxx:SENSITIVE = no
                        B_yyyy:SENSITIVE = no
                        etc... .

              where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
              if the relative Browse contains any record, otherwise it will not.
--------------------------------------------------------------------------------*/

  {incl\TM-IPUB1.i}
  ASSIGN B_ADD:SENSITIVE    = NO.
  IF MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0 THEN do:
     ASSIGN B_DELETE:SENSITIVE = NO
            B_EDIT:SENSITIVE   = NO.
  end.
  
  ASSIGN BN_Extract:SENSITIVE   = ( (ENTRY(1,BN_Extract:PRIVATE-DATA) = "1"))
         BN_BOR:SENSITIVE       = ( (ENTRY(1,BN_BOR:PRIVATE-DATA) = "1") AND /*AVAILABLE T-POLCOM*/
                                    CAN-FIND(FIRST T-POLCOM WHERE T-POLCOM.REC_TYPE = "0"))
         BN_Print:SENSITIVE     = ( (ENTRY(1,BN_BOR:PRIVATE-DATA) = "1") AND /*AVAILABLE T-POLCOM*/
                                    CAN-FIND(FIRST T-POLCOM WHERE T-POLCOM.REC_TYPE = "0"))
         BN_Process:SENSITIVE   = ( (ENTRY(1,BN_BOR:PRIVATE-DATA) = "1") AND AVAILABLE T-POLCOM)
         BN_View:SENSITIVE      = ( (ENTRY(1,BN_BOR:PRIVATE-DATA) = "1") AND AVAILABLE T-POLCOM /*AND LI_Show = 0*/)
         Bn_TCHTBL:VISIBLE      = ( (ENTRY(1,BN_BOR:PRIVATE-DATA) = "1") AND AVAILABLE T-POLCOM AND GL_Develop).
         /* for now : */
         /*
         BN_list:SENSITIVE      = NO /*( (ENTRY(1,BN_list:PRIVATE-DATA) = "1")  AND AVAILABLE T-RNWMSG )*/
         BN_ltr:SENSITIVE       = NO /*( (ENTRY(1,BN_ltr:PRIVATE-DATA) = "1")  AND AVAILABLE T-RNWMSG )*/.
         */
  END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE validate MAIN-WIN 
PROCEDURE validate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
    {Insur\AlpCompute\FillTables.i POLCOM SMAALP ALPINS ALPINSCVR ALPDPND ALPTRM}
    RUN Insur\AlpCompute\AlpValidate.P.
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    */
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-WIN 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DEF VAR LC_Rename AS CHAR NO-UNDO.
   ASSIGN LC_PolFile = DirName + "\POL" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_SMAFile = DirName + "\SMA" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_INSFile  = DirName + "\INS" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_CVRFile  = DirName + "\CVR" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_DPNFile  = DirName + "\DPN" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_TRMFile  = DirName + "\TRM" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_ATMFile  = DirName + "\ATM" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_Option   = "2"  .
  
   
   LL_Found = (SEARCH(LC_PolFile) <> ? 
           AND SEARCH(LC_SMAFile) <> ? 
           AND SEARCH(LC_INSFile) <> ?
           AND SEARCH(LC_CVRFile) <> ? 
           AND SEARCH(LC_DPNFile) <> ?
           AND SEARCH(LC_ATMFile) <> ?
           AND SEARCH(LC_TRMFile) <> ?).
   
   IF LL_Found THEN DO: 
       /*IF LD_Fdate > DATE(MONTH(TODAY),1,YEAR(TODAY)) THEN DO:*/
           ASSIGN LL_Work = no
                  LC_Work = "LOAD from already extracted Policies," + 
                            "Start Extraction|1,2".
           
           RUN util\InpRadio.w ("23", "Extracting Tentative Renewals...", LC_Work,
                                "", INPUT-OUTPUT LC_Option, INPUT-OUTPUT LL_Work).
           IF LL_Work THEN DO:
               ASSIGN LC_OPTION = "".
               RETURN "".
           END.
           IF LC_Option = "2" THEN DO:
               LC_Rename = ENTRY(1,LC_PolFile,".") + ".old".
               OS-RENAME VALUE(LC_PolFile) VALUE(LC_Rename).
      
               LC_Rename = ENTRY(1,LC_SMAFile,".") + ".old".
               OS-RENAME VALUE(LC_SMAFile) VALUE(LC_Rename).
         
               LC_Rename = ENTRY(1,LC_INSFile,".") + ".old".
               OS-RENAME VALUE(LC_INSFile) VALUE(LC_Rename).
               
               LC_Rename = ENTRY(1,LC_CVRFile,".") + ".old".
               OS-RENAME VALUE(LC_CVRFile) VALUE(LC_Rename).

               LC_Rename = ENTRY(1,LC_DPNFile,".") + ".old".
               OS-RENAME VALUE(LC_DPNFile) VALUE(LC_Rename).

               LC_Rename = ENTRY(1,LC_ATMFile,".") + ".old".
               OS-RENAME VALUE(LC_ATMFile) VALUE(LC_Rename).

               LC_Rename = ENTRY(1,LC_TRMFile,".") + ".old".
               OS-RENAME VALUE(LC_TRMFile) VALUE(LC_Rename).

               RETURN "".
           END.
           ELSE DO:
               RUN LoadFiles.
               RETURN "LOADED".
           END.
       /*END.
       ELSE DO:
           MESSAGE "Data wil be loaded from already extracted Policies.".
           RUN LoadFiles.
           RETURN "LOADED".
       END.*/
   END.
  
END.  
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewPol MAIN-WIN 
PROCEDURE ViewPol :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DEF VAR LC_Program AS CHAR NO-UNDO.
   
   /*ASSIGN LC_Program = GetProgram("insur\PolMain.w", GL_Develop).

   FIND polcom WHERE polcom.pol_serno = GI_OrgSerno NO-LOCK NO-ERROR.
   IF AVAIL polcom THEN RUN VALUE(LC_Program) (BUFFER POLCOM, "VIEW", MAIN-WIN).*/
   
   FIND polcom WHERE polcom.pol_serno = GI_OrgSerno NO-LOCK NO-ERROR.
   IF NOT AVAIL polcom THEN RETURN NO-APPLY.
   {INSUR\SEEKPRODSTR.I}
   
   FIND SM-POLCOM WHERE SM-POLCOM.pol_serno = T-POLCOM.pol_serno NO-LOCK NO-ERROR.
   IF NOT AVAIL SM-POLCOM THEN RETURN NO-APPLY.
   
   FIND PERSONS WHERE PERSONS.PIN = SM-POLCOM.PIN NO-LOCK NO-ERROR.
   IF NOT AVAIL PERSONS THEN RETURN NO-APPLY.
   
   FIND PRODUCT WHERE PRODUCT.PRODUCT = SM-POLCOM.PRODUCT NO-LOCK NO-ERROR.
   IF NOT AVAIL PRODUCT THEN RETURN NO-APPLY.
   
   RUN lib\CanDoIt.p  ("PolCom",         "Edit_All",      OUTPUT LL_CanEdit).
   /*RUN lib\CanDoIt.p  ("PolCom",         "EditName",      OUTPUT LL_CanEditName).
   RUN lib\CanDoIt.p  ("PolCom",         "EditAgent",     OUTPUT LL_CanEditAgent). 
   RUN lib\CanDoIt.p  ("PolCom",         "CanPrint",      OUTPUT LL_CanPrint). */
   RUN lib\CanDoIt.p  ("UWREQ-1ST-GROUP", POLCOM.Product, OUTPUT LL_1UWMember).
   RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_2UWMember).
   RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).

   ASSIGN LC_Program = "insur\prod\alp\increaseSml\IncrKyn-de.w".
   RUN VALUE(LC_Program) (BUFFER SM-POLCOM,  BUFFER PERSONS,
                          BUFFER PRODUCT, BUFFER PRODSTR, BUFFER SYSENV,
                          "VIEW", MAIN-WIN).

   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

