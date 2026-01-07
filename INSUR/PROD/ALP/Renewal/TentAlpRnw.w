&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED BUFFER RM_CODES FOR CODES.
DEFINE BUFFER RM_POLCOM FOR POLCOM.
DEFINE NEW SHARED TEMP-TABLE T-ALPDPND LIKE ALPDPND.
DEFINE NEW SHARED TEMP-TABLE T-ALPINS LIKE ALPINS.
DEFINE NEW SHARED TEMP-TABLE T-alpinscvr LIKE alpinscvr.
DEFINE NEW SHARED TEMP-TABLE T-POLCOM LIKE POLCOM
       FIELD PolStatus AS CHAR
       INDEX I-DATE AS PRIMARY Status_Date.
DEFINE NEW SHARED TEMP-TABLE T-RNWMSG LIKE RNWMSG.
DEFINE NEW SHARED TEMP-TABLE T-SMAALP LIKE SMAALP.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
ALP-RNW
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           TALPRNW

&SCOPED-DEFINE MAIN-TABLE       T-POLCOM
&SCOPED-DEFINE MAIN-KEY         T-POLCOM.POL_SERNO
&SCOPED-DEFINE MAIN-LOG         STRING(T-POLCOM.Pol_serno)


&SCOPED-DEFINE MAIN-WHERE      WHERE T-POLCOM.STATUS_date  >= Ld_Fdate ~
                                 AND T-POLCOM.STATUS_date  <= Ld_Tdate ~
                                 AND T-POLCOM.PRODUCT      >= LC_PROD1 ~
                                 AND T-POLCOM.PRODUCT      <= LC_PROD2 ~
                                 AND CAN-DO(LC_AgtCode,T-POLCOM.Agt_Code) NO-LOCK, ~
                                EACH T-SMAALP OF T-POLCOM NO-LOCK,~
                                EACH CURRENCY OF T-POLCOM
                                  
                                /*
                                  WHERE T-ALPSUBS.Issued >= ld_fdate ~
                                  AND T-ALPSUBS.Issued <= ld_tdate ~
                                  AND T-ALPSUBS.AgencyNo >= LI_AGC1  ~
                                  AND T-ALPSUBS.AgencyNo <= LI_AGC2  ~
                                  AND T-ALPSUBS.PRODUCT       >= LC_PROD1 ~
                                  AND T-ALPSUBS.PRODUCT       <= LC_PROD2 ~
                                  and T-ALPSUBS.REFERCODE = LCB_rnw ~
                                  AND CAN-DO(LC_isstyp,T-ALPSUBS.Issu_type)~
                                USE-INDEX ALPISSU NO-LOCK,~
                                EACH POLCOM OF T-ALPSUBS  NO-LOCK,~
                                EACH PRODUCT OF T-ALPSUBS  NO-LOCK,~
                                EACH CURRENCY OF T-ALPSUBS NO-LOCK,~
                                EACH SMAALP OF T-ALPSUBS NO-LOCK,~
                                EACH CODES WHERE CODES.Tbl_Name = "_Sub-types" and ~
                                              codes.code     = T-ALPSUBS.Issu_type */


&SCOPED-DEFINE MAIN-BY-1     BY T-POLCOM.Product BY T-POLCOM.Policy_No
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
/*&SCOPED-DEFINE MAIN-VALIDATE    */
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              LC_HOLDER
&SCOPED-DEFINE M-DEL-MSG        "Bank: " + {&MAIN-LOG} SKIP(1) ~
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
/*{INSUR\Prod\ALP\constant_on.I}*/

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "Code,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

&SCOPED-DEFINE DOCUMENTS-DIR        "_DOCUMENTS-DIR"
DEF VAR DirName     AS CHAR NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR NO-UNDO.
DEF VAR LC_PolFile  AS CHAR NO-UNDO.
DEF VAR LC_MsgFile  AS CHAR NO-UNDO.
DEF VAR LC_SMAFile  AS CHAR NO-UNDO.
DEF VAR LC_INSFile  AS CHAR NO-UNDO.
DEF VAR LC_DPNDFile  AS CHAR NO-UNDO.
DEF VAR LC_INSCVRFile  AS CHAR NO-UNDO.
DEF VAR LL_Found AS LOG NO-UNDO.
DEF VAR LC_Option AS CHAR NO-UNDO.

DEF STREAM R-STREAM.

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

{INSUR\Prod\ALP\ALPTCH.I "NEW"}

/*******************************************/
/*DEF NEW SHARED TEMP-TABLE T-SUBFYL  LIKE SUBFYL.
DEF NEW SHARED TEMP-TABLE T-UNPAID  LIKE UNPAID.*/



DEF TEMP-TABLE TMP-POL NO-UNDO
    FIELD Ti-POL1 as char format "X(30)"
    INDEX T-POL Ti-POL1.
DEF NEW SHARED TEMP-TABLE T-AlpTrm LIKE AlpTrm.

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
&Scoped-define INTERNAL-TABLES T-POLCOM T-SMAALP CURRENCY T-RNWMSG ~
RM_POLCOM RM_CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
T-POLCOM.PRODUCT + "/"  + TRIM(STRING(T-POLCOM.POLICY_NO)) ~
T-POLCOM.Agt_Code T-SMAALP.Pol_year T-POLCOM.FirstInception ~
T-POLCOM.Next_Premium CURRENCY.Cur_Short T-POLCOM.PolStatus ~
T-POLCOM.Anl_Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-POLCOM ~
      WHERE T-POLCOM.STATUS_date  >= Ld_Fdate  ~
AND T-POLCOM.STATUS_date  <= Ld_Tdate  ~
AND T-POLCOM.PRODUCT      >= LC_PROD1  ~
AND T-POLCOM.PRODUCT      <= LC_PROD2  ~
AND CAN-DO(LC_AgtCode,T-POLCOM.Agt_Code)  NO-LOCK, ~
      EACH T-SMAALP OF T-POLCOM NO-LOCK, ~
      EACH CURRENCY OF T-POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-POLCOM ~
      WHERE T-POLCOM.STATUS_date  >= Ld_Fdate  ~
AND T-POLCOM.STATUS_date  <= Ld_Tdate  ~
AND T-POLCOM.PRODUCT      >= LC_PROD1  ~
AND T-POLCOM.PRODUCT      <= LC_PROD2  ~
AND CAN-DO(LC_AgtCode,T-POLCOM.Agt_Code)  NO-LOCK, ~
      EACH T-SMAALP OF T-POLCOM NO-LOCK, ~
      EACH CURRENCY OF T-POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-POLCOM T-SMAALP CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW T-SMAALP
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for BROWSE RM-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-RM-BRW ~
RM_POLCOM.Product + "/" + string(RM_POLCOM.POLICY_NO) RM_POLCOM.PIN ~
RM_CODES.Eng_Full T-RNWMSG.RM_Msg T-RNWMSG.RM_LtrRef 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RM-BRW 
&Scoped-define QUERY-STRING-RM-BRW FOR EACH T-RNWMSG ~
      WHERE T-RNWMSG.RM_FISCAL = LC_Fiscal AND  ~
T-RNWMSG.RM_Month  = STRING(MONTH(LD_TDATE),"99") NO-LOCK, ~
      EACH RM_POLCOM OF T-RNWMSG NO-LOCK, ~
      EACH RM_CODES WHERE RM_CODES.TBL_NAME = "_RNW_MSG" AND ~
RM_CODES.Code = T-RNWMSG.RM_Status NO-LOCK
&Scoped-define OPEN-QUERY-RM-BRW OPEN QUERY RM-BRW FOR EACH T-RNWMSG ~
      WHERE T-RNWMSG.RM_FISCAL = LC_Fiscal AND  ~
T-RNWMSG.RM_Month  = STRING(MONTH(LD_TDATE),"99") NO-LOCK, ~
      EACH RM_POLCOM OF T-RNWMSG NO-LOCK, ~
      EACH RM_CODES WHERE RM_CODES.TBL_NAME = "_RNW_MSG" AND ~
RM_CODES.Code = T-RNWMSG.RM_Status NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RM-BRW T-RNWMSG RM_POLCOM RM_CODES
&Scoped-define FIRST-TABLE-IN-QUERY-RM-BRW T-RNWMSG
&Scoped-define SECOND-TABLE-IN-QUERY-RM-BRW RM_POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-RM-BRW RM_CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-RM-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Delete B_ORDER B_Reports B_HELP ~
Btn_Done Bn_PDay Bn_NDay CB_Months CB_RNW CB_Prod LC_Fiscal LC_AgtCode ~
MAIN-BRW RM-BRW 
&Scoped-Define DISPLAYED-OBJECTS CB_Months CB_RNW CB_Prod LC_Fiscal ~
LD_FDATE LD_TDATE LC_AgtCode LC_AgtName LC_Holder LC_prod LC_INSURED LC_agt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 CB_RNW CB_Prod BN_Extract BN_BOR BN_list BN_ltr 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_BOR 
     LABEL "Bordereau's":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Extract 
     LABEL "Extract":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_list 
     LABEL "List":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_ltr 
     LABEL "Letters":L 
     SIZE 15.6 BY 1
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
     SIZE 24 BY 1 TOOLTIP "Select Month"
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE CB_Prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 29.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE CB_RNW AS CHARACTER FORMAT "X(256)":U 
     LABEL "Renewal" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 18.4 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Agency AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agency" 
      VIEW-AS TEXT 
     SIZE 40 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_agt AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agent" 
      VIEW-AS TEXT 
     SIZE 44.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 61 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Fiscal AS CHARACTER FORMAT "9999":U 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Holder AS CHARACTER FORMAT "X(80)" 
     LABEL "Holder" 
      VIEW-AS TEXT 
     SIZE 40 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_INSURED AS CHARACTER FORMAT "X(256)":U 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 40 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_prod AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 44.4 BY .62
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

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.2 BY 1.76.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 137.8 BY 1.86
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
      CURRENCY SCROLLING.

DEFINE QUERY RM-BRW FOR 
      T-RNWMSG, 
      RM_POLCOM, 
      RM_CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-POLCOM.PRODUCT + "/"  + TRIM(STRING(T-POLCOM.POLICY_NO)) COLUMN-LABEL "Reference" FORMAT "X(21)":U
            COLUMN-FONT 4 LABEL-FONT 4
      T-POLCOM.Agt_Code COLUMN-LABEL "Agent" FORMAT "x(4)":U WIDTH 8.2
      T-SMAALP.Pol_year FORMAT ">>9":U
      T-POLCOM.FirstInception FORMAT "99/99/9999":U
      T-POLCOM.Next_Premium FORMAT "99/99/9999":U WIDTH 15
      CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(4)":U WIDTH 7.6
      T-POLCOM.PolStatus COLUMN-LABEL "Status" FORMAT "x(20)":U
            WIDTH 18.4
      T-POLCOM.Anl_Premium COLUMN-LABEL "Annual Premium" FORMAT "->,>>>,>>>,>>9.99<":U
            WIDTH 16.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 120.6 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67.

DEFINE BROWSE RM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RM-BRW MAIN-WIN _STRUCTURED
  QUERY RM-BRW NO-LOCK DISPLAY
      RM_POLCOM.Product + "/" + string(RM_POLCOM.POLICY_NO) COLUMN-LABEL "Contract" FORMAT "X(21)":U
      RM_POLCOM.PIN FORMAT ">>>>>>>9":U
      RM_CODES.Eng_Full COLUMN-LABEL "Status" FORMAT "X(40)":U
            WIDTH 23.6
      T-RNWMSG.RM_Msg FORMAT "X(40)":U WIDTH 38
      T-RNWMSG.RM_LtrRef FORMAT "X(20)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 119.8 BY 5.29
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
     Bn_PDay AT ROW 3.38 COL 2.8 HELP
          "Get Previous Day's Movements"
     Bn_NDay AT ROW 3.38 COL 17.4 HELP
          "Get Next Day's Movements"
     CB_Months AT ROW 3.48 COL 24.4 HELP
          "Select Month to Set From & To Dates" NO-LABEL
     CB_RNW AT ROW 3.48 COL 61.4 COLON-ALIGNED
     CB_Prod AT ROW 3.48 COL 91.6 COLON-ALIGNED
     LC_Fiscal AT ROW 3.52 COL 7.6 COLON-ALIGNED HELP
          "Enter Fiscal Year" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_FDATE AT ROW 4.81 COL 8.8 COLON-ALIGNED
     LD_TDATE AT ROW 4.81 COL 27.8 COLON-ALIGNED
     LC_AgtCode AT ROW 6.1 COL 8.8 COLON-ALIGNED
     LC_AgtName AT ROW 6.1 COL 27.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 7.52 COL 2.8 HELP
          "Select Bank"
     BN_Extract AT ROW 7.57 COL 124.6 HELP
          "Extract Next Month Renewal"
     BN_BOR AT ROW 8.81 COL 124.6 HELP
          "Print Renewal Bordereau"
     B_OK_MAIN AT ROW 11.86 COL 25.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 11.86 COL 41.6 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 11.86 COL 57.8 HELP
          "Help"
     RM-BRW AT ROW 19.62 COL 3.2
     BN_list AT ROW 19.76 COL 124.6 HELP
          "Print Renewal Messages List"
     BN_ltr AT ROW 20.95 COL 124.6 HELP
          "Print Paidup/Cancellation Letters"
     ORDER-FILL AT ROW 1.71 COL 136.4 NO-LABEL
     LC_Holder AT ROW 17.62 COL 11 COLON-ALIGNED HELP
          "Full Name as to be Printed on Policy/Endorsement"
     LC_prod AT ROW 17.62 COL 63.2 COLON-ALIGNED
     LC_INSURED AT ROW 18.29 COL 11 COLON-ALIGNED
     LC_agt AT ROW 18.33 COL 63.2 COLON-ALIGNED
     LC_Agency AT ROW 18.95 COL 11 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.33 COL 2.4
     Btn-RECT AT ROW 11.62 COL 23.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 140.4 BY 24.29
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: RM_CODES B "NEW SHARED" ? ims CODES
      TABLE: RM_POLCOM B "?" ? ims POLCOM
      TABLE: T-ALPDPND T "NEW SHARED" ? ims ALPDPND
      TABLE: T-ALPINS T "NEW SHARED" ? ims ALPINS
      TABLE: T-alpinscvr T "NEW SHARED" ? ims alpinscvr
      TABLE: T-POLCOM T "NEW SHARED" ? ims POLCOM
      ADDITIONAL-FIELDS:
          FIELD PolStatus AS CHAR
          INDEX I-DATE AS PRIMARY Status_Date
      END-FIELDS.
      TABLE: T-RNWMSG T "NEW SHARED" ? ims RNWMSG
      TABLE: T-SMAALP T "NEW SHARED" ? ims SMAALP
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Next Month Tentative Renewal"
         COLUMN             = 11.4
         ROW                = 6.29
         HEIGHT             = 24.29
         WIDTH              = 140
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
/* BROWSE-TAB RM-BRW B_HELP_MAIN MAIN-FRAME */
/* SETTINGS FOR BUTTON BN_BOR IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON BN_Extract IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON BN_list IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON BN_ltr IN FRAME MAIN-FRAME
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
/* SETTINGS FOR COMBO-BOX CB_RNW IN FRAME MAIN-FRAME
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
     _TblList          = "Temp-Tables.T-POLCOM,Temp-Tables.T-SMAALP OF Temp-Tables.T-POLCOM,ims.CURRENCY OF Temp-Tables.T-POLCOM"
     _Options          = "NO-LOCK"
     _Where[1]         = "T-POLCOM.STATUS_date  >= Ld_Fdate 
AND T-POLCOM.STATUS_date  <= Ld_Tdate 
AND T-POLCOM.PRODUCT      >= LC_PROD1 
AND T-POLCOM.PRODUCT      <= LC_PROD2 
AND CAN-DO(LC_AgtCode,T-POLCOM.Agt_Code) "
     _FldNameList[1]   > "_<CALC>"
"T-POLCOM.PRODUCT + ""/""  + TRIM(STRING(T-POLCOM.POLICY_NO))" "Reference" "X(21)" ? ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-POLCOM.Agt_Code
"T-POLCOM.Agt_Code" "Agent" ? "character" ? ? ? ? ? ? no ? no no "8.2" yes no no "U" "" ""
     _FldNameList[3]   = Temp-Tables.T-SMAALP.Pol_year
     _FldNameList[4]   = Temp-Tables.T-POLCOM.FirstInception
     _FldNameList[5]   > Temp-Tables.T-POLCOM.Next_Premium
"T-POLCOM.Next_Premium" ? ? "date" ? ? ? ? ? ? no ? no no "15" yes no no "U" "" ""
     _FldNameList[6]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/Y" ? "character" ? ? ? ? ? ? no ? no no "7.6" yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"T-POLCOM.PolStatus" "Status" "x(20)" ? ? ? ? ? ? ? no "Renewal Type" no no "18.4" yes no no "U" "" ""
     _FldNameList[8]   > Temp-Tables.T-POLCOM.Anl_Premium
"T-POLCOM.Anl_Premium" "Annual Premium" ? "decimal" ? ? ? ? ? ? no ? no no "16.2" yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RM-BRW
/* Query rebuild information for BROWSE RM-BRW
     _TblList          = "Temp-Tables.T-RNWMSG,RM_POLCOM OF Temp-Tables.T-RNWMSG,RM_CODES WHERE Temp-Tables.T-RNWMSG ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "T-RNWMSG.RM_FISCAL = LC_Fiscal AND 
T-RNWMSG.RM_Month  = STRING(MONTH(LD_TDATE),""99"")"
     _JoinCode[3]      = "RM_CODES.TBL_NAME = ""_RNW_MSG"" AND
RM_CODES.Code = T-RNWMSG.RM_Status"
     _FldNameList[1]   > "_<CALC>"
"RM_POLCOM.Product + ""/"" + string(RM_POLCOM.POLICY_NO)" "Contract" "X(21)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = Temp-Tables.RM_POLCOM.PIN
     _FldNameList[3]   > Temp-Tables.RM_CODES.Eng_Full
"RM_CODES.Eng_Full" "Status" ? "character" ? ? ? ? ? ? no ? no no "23.6" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-RNWMSG.RM_Msg
"T-RNWMSG.RM_Msg" ? ? "character" ? ? ? ? ? ? no ? no no "38" yes no no "U" "" ""
     _FldNameList[5]   = Temp-Tables.T-RNWMSG.RM_LtrRef
     _Query            is OPENED
*/  /* BROWSE RM-BRW */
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
ON CHOOSE OF BN_BOR IN FRAME MAIN-FRAME /* Bordereau's */
DO:
  run PrintData. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Extract
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Extract MAIN-WIN
ON CHOOSE OF BN_Extract IN FRAME MAIN-FRAME /* Extract */
DO:  
  RUN CleanTempTables.

  ASSIGN LD_fdate  = DATE(CB_Months:LOOKUP(CB_Months), 1,INTEGER(LC_Fiscal)).
  /*ASSIGN LD_FDATE = date(MONTH(TODAY) + 1, 1, YEAR(TODAY)).*/

  IF TRIM(LC_AgtCode) = "" THEN ASSIGN LC_AgtCode = "*" .
  
  /*MESSAGE LD_fDate  LD_NextMonth.*/
  
  RUN ValidateData.
  IF RETURN-VALUE <> "" THEN DO: /*data loaded from text file*/
      IF LD_fDate = LD_NextMonth THEN ASSIGN LD_fDate = 1/1/1900.
      {&OPEN-QUERY-RM-BRW}
      RUN OPEN_query.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      IF MAIN-BRW:NUM-ITERATIONS = 0 THEN MESSAGE "No Receipts for this Month.".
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


&Scoped-define SELF-NAME BN_list
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_list MAIN-WIN
ON CHOOSE OF BN_list IN FRAME MAIN-FRAME /* List */
DO:
  run RNWLIST.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_ltr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_ltr MAIN-WIN
ON CHOOSE OF BN_ltr IN FRAME MAIN-FRAME /* Letters */
DO:
  run RNWLetter. 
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
  /*FOR EACH t-polcom:
      MESSAGE t-polcom.product t-polcom.policy_no t-polcom.NEXT_premium.
  END.*/
  /*IF Ld_Tdate < LD_CurrentMonth  THEN ASSIGN Ld_Tdate = LD_CurrentMonth.    
  IF Ld_Fdate > LD_SemaDate      THEN ASSIGN Ld_Fdate = LD_SemaDate.*/                         
  
  DISPLAY LD_fdate LD_tdate WITH FRAME MAIN-FRAME.
  
  IF LD_fDate = LD_NextMonth THEN ASSIGN LD_fDate = 1/1/1900.
 
  {&OPEN-QUERY-RM-BRW}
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


&Scoped-define SELF-NAME CB_RNW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_RNW MAIN-WIN
ON VALUE-CHANGED OF CB_RNW IN FRAME MAIN-FRAME /* Renewal */
DO:
  ASSIGN {&SELF-NAME}
         {INCL\GETCOMBO.I LCB_rnw CB_rnw}
          LC_isstyp = (if LCB_RNW = "POL#" THEN LC_TRNW1 ELSE LC_TRNW2).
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
   END.
   ELSE DO:
      /* HIDE  IN FRAME MAIN-FRAME.*/
      RUN EMPTY_SCR.
   END.
   /*OFF-END*/
   
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
/*ASSIGN LC_WORK    = (IF GC_AGENCY  <> "000" AND GC_AGENCY <> "999" THEN GC_AGENCY ELSE "010")
       LC_WORK    = "AGF,HEAD-OFFICE,Branch|000,999," + LC_WORK.
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    GC_AGENCY = "999".
&ENDIF
FC_DATALOC = ENTRY(LOOKUP(GC_AGENCY,ENTRY(2,LC_WORK,"|")),ENTRY(1,LC_WORK,"|")).*/
assign MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME     = 100.

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library           */

{insur\Prod\ALP\renewal\TENTalprnw.msc}                     /* MAIN  Table SPECIAL Code - Void file */

RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
IF RETURN-VALUE <> "" THEN return "error".
ASSIGN DirName  = LC_IMP_D + "\renewal\ALP".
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
FOR EACH T-POLCOM:
    DELETE T-POLCOM.
END.
FOR EACH T-SMAALP:
    DELETE T-SMAALP.
END.
FOR EACH T-RNWMSG:
    DELETE T-RNWMSG.
END.
FOR EACH T-ALPDPND:
    DELETE T-ALPDPND.
END.
FOR EACH T-ALPINS:
    DELETE T-ALPINS.
END.
FOR EACH T-ALPINSCVR:
    DELETE T-ALPINSCVR.
END.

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
  DISPLAY CB_Months CB_RNW CB_Prod LC_Fiscal LD_FDATE LD_TDATE LC_AgtCode 
          LC_AgtName LC_Holder LC_prod LC_INSURED LC_agt 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Delete B_ORDER B_Reports B_HELP Btn_Done Bn_PDay Bn_NDay 
         CB_Months CB_RNW CB_Prod LC_Fiscal LC_AgtCode MAIN-BRW RM-BRW 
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

   
   RUN INSUR\Prod\ALP\Renewal\TentExt-rnw.w (MAIN-WIN,LD_FDate,OUTPUT LL_WORK).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   RUN OPEN_QUERY.
   APPLY "ENTRY" TO MAIN-BRW.           

   /*IF LL_Work THEN CANCEL WAS PRESSED*/
     
           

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
   
   FOR EACH B-PRODUCT WHERE B-PRODUCT.ALProduct no-lock:
       /*IF B-PRODUCT.Group_Pol THEN NEXT.*/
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
   /****************************/
   ASSIGN LC_WORK = "Contracts" /*"Contract,Claims"*/
          LC_LIST = "POL#" /*"POL#,CPD#"*/
          LC_Trnw1 = "1,2,3,P"
          cb_RNW:PRIVATE-DATA = LC_WORK + "|" + LC_LIST.
   assign LCB_RNW = ENTRY(1,LC_LIST)
          LC_isstyp = LC_TRNW1.
            /*(if LCB_RNW = "POL#" THEN LC_TRNW1 ELSE LC_TRNW2).*/
   ASSIGN {INCL\INICOMBO.I CB_RNW}
          {INCL\SETCOMBO.I LCB_RNW CB_RNW}
          CB_RNW:SCREEN-VALUE = CB_RNW.
   /****************************/
/*      ASSIGN LC_WORK = ""
             LC_LIST = "".
      FOR EACH B-AGENCY no-lock:
          ASSIGN LC_WORK = LC_WORK + "," + B-AGENCY.AgencyName
                 LC_LIST = LC_LIST + "," + STRING(B-AGENCY.AgencyNo,"999").
      END.
      ASSIGN cb_AGC:PRIVATE-DATA = "All" + LC_WORK + "|" + "*" + LC_LIST.
      assign LCB_AGC = "*"
             LI_AGC1 = 0
             LI_AGC2 = 999.
   ASSIGN {INCL\INICOMBO.I CB_AGC}
          {INCL\SETCOMBO.I LCB_AGC CB_AGC}
          CB_AGC:SCREEN-VALUE = CB_AGC.*/
   /****************************/
   
END.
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
    
    ASSIGN LD_FDATE = TODAY.
    run lib\Lastday.p (LD_FDATE, output li_work).  /*last day of this month*/
    
    ASSIGN LD_FDATE = date(month(LD_FDATE),li_work,year(LD_FDATE)) + 1.  /*begining of next month*/
    /*ASSIGN LD_FDATE = date(MONTH(TODAY) + 1, 1, YEAR(TODAY)).        */
    run lib\Lastday.p (LD_FDATE, output li_work).  /*last day of next month*/

    ASSIGN LD_TDATE        = date(month(LD_FDATE),li_work,year(LD_FDATE)) /*ending of next month*/
           LD_NextMonth   = LD_FDATE  /* date(month(TODAY) + 1,1,year(TODAY))  */ /*begining of next month*/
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
   RUN CleanTempTables.
   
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
  
    /* ALPDPND */
   INPUT STREAM R-STREAM FROM VALUE(LC_DPNDFile).
   REPEAT:
      CREATE T-ALPDPND.
      IMPORT STREAM R-STREAM T-ALPDPND.
   END.
   FOR EACH T-ALPDPND WHERE T-ALPDPND.POL_SERNO = 0 :
       DELETE T-ALPDPND.
   END.
   INPUT STREAM R-STREAM CLOSE.

    /* ALPINS */
   INPUT STREAM R-STREAM FROM VALUE(LC_INSFile).
   REPEAT:
      CREATE T-ALPINS.
      IMPORT STREAM R-STREAM T-ALPINS.
   END.
   FOR EACH T-ALPINS WHERE T-ALPINS.POL_SERNO = 0 :
       DELETE T-ALPINS.
   END.
   INPUT STREAM R-STREAM CLOSE.

   /* ALPINSCVR */
   INPUT STREAM R-STREAM FROM VALUE(LC_INSCVRFile).
   REPEAT:
      CREATE T-ALPINSCVR.
      IMPORT STREAM R-STREAM T-ALPINSCVR.
   END.
   FOR EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = 0 :
       DELETE T-ALPINSCVR.
   END.
   INPUT STREAM R-STREAM CLOSE.

   /* RNWMSG */
   INPUT STREAM R-STREAM FROM VALUE(LC_MsgFile).
   REPEAT:
      CREATE T-RNWMSG.
      IMPORT STREAM R-STREAM T-RNWMSG.
   END.
   FIND T-RNWMSG WHERE T-RNWMSG.RM_FISCAL = "" NO-ERROR.
   IF AVAIL T-RNWMSG THEN DELETE T-RNWMSG.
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
/*
IF NOT LL_MAXBRW THEN DO:
   ASSIGN LI_POL1 = ""
          LI_PRVPOL1 = "".
END.
*/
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintData MAIN-WIN 
PROCEDURE PrintData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_REP      AS CHAR NO-UNDO.
DEF VAR LC_POPT     AS CHAR NO-UNDO.
DEF VAR Ll_Cancel   AS LOG  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LC_REP = SUBSTR(STRING(LD_TDATE,"99/99/9999"),4).
   RUN INSUR\Prod\ALP\RENEWAL\TentBOR-RNW.W(LC_REP,MAIN-WIN, OUTPUT LL_CANCEL).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   apply "entry" to MAIN-BRW.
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
         BN_BOR:SENSITIVE       = ( (ENTRY(1,BN_BOR:PRIVATE-DATA) = "1") AND AVAILABLE T-POLCOM)
         /* for now : */
         BN_list:SENSITIVE      = NO /*( (ENTRY(1,BN_list:PRIVATE-DATA) = "1")  AND AVAILABLE T-RNWMSG )*/
         BN_ltr:SENSITIVE       = NO /*( (ENTRY(1,BN_ltr:PRIVATE-DATA) = "1")  AND AVAILABLE T-RNWMSG )*/.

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
          LC_DPNDFile = DirName + "\DPND" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_INSFile = DirName + "\INS" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_INSCVRFile = DirName + "\INSCVR" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_MsgFile  = DirName + "\RM" + 
                        STRING(YEAR(LD_Tdate),"9999") + STRING(MONTH(LD_Tdate),"99") + ".D"
          LC_Option   = "2"  .
  
   
   LL_Found = (SEARCH(LC_PolFile) <> ? AND SEARCH(LC_SMAFile) <> ? 
                                       AND SEARCH(LC_DPNDFile) <> ?
                                       AND SEARCH(LC_INSFile) <> ?
                                       AND SEARCH(LC_INSCVRFile) <> ?
                                       AND SEARCH(LC_MsgFile) <> ?).
   
   IF LL_Found THEN DO: 
       IF LD_Fdate > DATE(MONTH(TODAY),1,YEAR(TODAY)) THEN DO:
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

               LC_Rename = ENTRY(1,LC_DPNDFile,".") + ".old".
               OS-RENAME VALUE(LC_DPNDFile) VALUE(LC_Rename).

               LC_Rename = ENTRY(1,LC_INSCVRFile,".") + ".old".
               OS-RENAME VALUE(LC_INSCVRFile) VALUE(LC_Rename).
         
               LC_Rename = ENTRY(1,LC_MsgFile,".") + ".old".
               OS-RENAME VALUE(LC_MsgFile) VALUE(LC_Rename).
               RETURN "".
           END.
           ELSE DO:
               RUN LoadFiles.
               RETURN "LOADED".
           END.
       END.
       ELSE DO:
           MESSAGE "Data wil be loaded from already extracted Policies.".
           RUN LoadFiles.
           RETURN "LOADED".
       END.
   END.
  
END.  
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

