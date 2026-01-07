&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER RM_CODES FOR CODES.
DEFINE BUFFER RM_POLCOM FOR POLCOM.
DEFINE NEW SHARED TEMP-TABLE T-ALPSUBS LIKE ALPSUBS
       FIELD TotUnpaid AS DEC
       FIELD Acq       AS DEC
       FIELD Fees      AS DEC
       FIELD Cur       AS CHAR
       FIELD PIN       AS INT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
ALP-RNW
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           ALPRNW

&SCOPED-DEFINE MAIN-TABLE       ALPSUBS
&SCOPED-DEFINE MAIN-KEY         POLCOM.POL_SERNO
&SCOPED-DEFINE MAIN-LOG         STRING(POLCOM.Pol_serno)
/*                                  and (string(ALPSUBS.Issued) + string(ALPSUBS.AgencyNo,"999") + ALPSUBS.PRODUCT + string(ALPSUBS.policy_no,"999999999")) >= li_pol1 ~
*/
&SCOPED-DEFINE MAIN-WHERE       WHERE ALPSUBS.Issued = ld_fdate ~
                                  AND ALPSUBS.AgencyNo = LI_AGC1  ~
                                  AND ALPSUBS.PRODUCT  >= LC_PROD1 ~
                                  AND ALPSUBS.PRODUCT  <= LC_PROD2 ~
                                  and ALPSUBS.REFERCODE = LCB_rnw ~
                                  USE-INDEX ALPISSU NO-LOCK,~
                                EACH subfyl WHERE subfyl.sub_serno = alpsubs.serialno ~
                                              AND CAN-DO(LC_isstyp,subfyl.sub_type)~ NO-LOCK,~
                                EACH POLCOM OF ALPSUBS  NO-LOCK,~
                                EACH PRODUCT OF ALPSUBS  NO-LOCK,~
                                EACH CURRENCY OF ALPSUBS NO-LOCK,~
                                EACH SMAALP OF ALPSUBS NO-LOCK,~
                                EACH CODES WHERE CODES.Tbl_Name = "_Sub-types" and ~
                                              codes.code     = subfyl.sub_type

&SCOPED-DEFINE MAIN-BY-1        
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

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"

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
DEF VAR LD_CurrentDate  AS DATE NO-UNDO.
DEF VAR LD_CurrentMonth AS DATE NO-UNDO.

DEF VAR DirName     AS CHAR                 NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR                 NO-UNDO.
def stream e-stream.

DEF BUFFER I-PERSONS FOR PERSONS.
DEF BUFFER SEMA-CODE FOR CODES.
{incl\GetProg.i}
{Incl\GetNewDate.i}

{INSUR\Prod\ALP\ALPTCH.I "NEW"}

/*******************************************/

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
&Scoped-define INTERNAL-TABLES ALPSUBS SUBFYL POLCOM PRODUCT CURRENCY ~
SMAALP CODES RNWMSG RM_POLCOM RM_CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
POLCOM.PRODUCT + "/"  + TRIM(STRING(POLCOM.POLICY_NO)) ALPSUBS.Endors_No ~
POLCOM.PIN ALPSUBS.Inception CODES.Eng_Full SMAALP.Pol_year ~
CURRENCY.Cur_Short ~
ALPSUBS.Acq_Bank + ALPSUBS.Acq_Ins + ALPSUBS.Aloc_amt + ALPSUBS.Fees_bank + ALPSUBS.Fees_ins + ALPSUBS.Rsk_Prm 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ALPSUBS ~
      WHERE ALPSUBS.Issued >= ld_fdate and ~
ALPSUBS.Issued <= ld_tdate NO-LOCK, ~
      EACH SUBFYL WHERE TRUE /* Join to ALPSUBS incomplete */ NO-LOCK, ~
      EACH POLCOM OF ALPSUBS NO-LOCK, ~
      EACH PRODUCT OF ALPSUBS NO-LOCK, ~
      EACH CURRENCY OF ALPSUBS NO-LOCK, ~
      EACH SMAALP OF ALPSUBS NO-LOCK, ~
      EACH CODES WHERE TRUE /* Join to SMAALP incomplete */ ~
      AND CODES.Tbl_Name = "_sub-types" and ~
ims.CODES.Code = subfyl.sub_type NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ALPSUBS ~
      WHERE ALPSUBS.Issued >= ld_fdate and ~
ALPSUBS.Issued <= ld_tdate NO-LOCK, ~
      EACH SUBFYL WHERE TRUE /* Join to ALPSUBS incomplete */ NO-LOCK, ~
      EACH POLCOM OF ALPSUBS NO-LOCK, ~
      EACH PRODUCT OF ALPSUBS NO-LOCK, ~
      EACH CURRENCY OF ALPSUBS NO-LOCK, ~
      EACH SMAALP OF ALPSUBS NO-LOCK, ~
      EACH CODES WHERE TRUE /* Join to SMAALP incomplete */ ~
      AND CODES.Tbl_Name = "_sub-types" and ~
ims.CODES.Code = subfyl.sub_type NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ALPSUBS SUBFYL POLCOM PRODUCT ~
CURRENCY SMAALP CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ALPSUBS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW SUBFYL
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define FOURTH-TABLE-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FIFTH-TABLE-IN-QUERY-MAIN-BRW CURRENCY
&Scoped-define SIXTH-TABLE-IN-QUERY-MAIN-BRW SMAALP
&Scoped-define SEVENTH-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for BROWSE RM-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-RM-BRW ~
RM_POLCOM.Product + "/" + string(RM_POLCOM.POLICY_NO) RM_POLCOM.PIN ~
RM_CODES.Eng_Full RNWMSG.RM_Msg RNWMSG.RM_LtrRef 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RM-BRW 
&Scoped-define QUERY-STRING-RM-BRW FOR EACH RNWMSG ~
      WHERE RNWMSG.RM_FISCAL = LC_Fiscal AND  ~
RNWMSG.RM_Month  = STRING(MONTH(LD_TDATE),"99") NO-LOCK, ~
      EACH RM_POLCOM OF RNWMSG NO-LOCK, ~
      EACH RM_CODES WHERE RM_CODES.TBL_NAME = "_RNW_MSG" AND ~
RM_CODES.Code = RNWMSG.RM_Status OUTER-JOIN NO-LOCK
&Scoped-define OPEN-QUERY-RM-BRW OPEN QUERY RM-BRW FOR EACH RNWMSG ~
      WHERE RNWMSG.RM_FISCAL = LC_Fiscal AND  ~
RNWMSG.RM_Month  = STRING(MONTH(LD_TDATE),"99") NO-LOCK, ~
      EACH RM_POLCOM OF RNWMSG NO-LOCK, ~
      EACH RM_CODES WHERE RM_CODES.TBL_NAME = "_RNW_MSG" AND ~
RM_CODES.Code = RNWMSG.RM_Status OUTER-JOIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RM-BRW RNWMSG RM_POLCOM RM_CODES
&Scoped-define FIRST-TABLE-IN-QUERY-RM-BRW RNWMSG
&Scoped-define SECOND-TABLE-IN-QUERY-RM-BRW RM_POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-RM-BRW RM_CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-RM-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Delete B_ORDER B_Reports B_HELP ~
Btn_Done Bn_PDay Bn_NDay CB_Months CB_RNW CB_Prod LC_Fiscal MAIN-BRW RM-BRW 
&Scoped-Define DISPLAYED-OBJECTS CB_Months CB_RNW CB_Prod LC_Fiscal ~
LD_FDATE LD_TDATE LC_HOLDER LC_prod LC_INSURED LC_agt 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 CB_RNW CB_Prod BN_Extract BN_BOR Bn_Generate Bn_Dump ~
BN_list BN_ltr 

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

DEFINE BUTTON Bn_Dump 
     LABEL "Dump":L 
     SIZE 15.6 BY 1 TOOLTIP "Generate Accounting Transactions"
     FONT 4.

DEFINE BUTTON BN_Extract 
     LABEL "Extract":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON Bn_Generate 
     LABEL "Accounting":L 
     SIZE 15.6 BY 1 TOOLTIP "Generate Accounting Transactions"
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

DEFINE VARIABLE LC_Fiscal AS CHARACTER FORMAT "9999":U 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_HOLDER AS CHARACTER FORMAT "X(256)":U 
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
      ALPSUBS, 
      SUBFYL, 
      POLCOM, 
      PRODUCT, 
      CURRENCY, 
      SMAALP, 
      CODES SCROLLING.

DEFINE QUERY RM-BRW FOR 
      RNWMSG, 
      RM_POLCOM, 
      RM_CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      POLCOM.PRODUCT + "/"  + TRIM(STRING(POLCOM.POLICY_NO)) COLUMN-LABEL "Reference" FORMAT "X(21)":U
            COLUMN-FONT 4 LABEL-FONT 4
      ALPSUBS.Endors_No FORMAT ">>>>>>>9":U COLUMN-FONT 4 LABEL-FONT 4
      POLCOM.PIN FORMAT ">>>>>>>9":U COLUMN-FONT 4 LABEL-FONT 4
      ALPSUBS.Inception COLUMN-LABEL "   Inception" FORMAT "99/99/9999":U
            COLUMN-FONT 4 LABEL-FONT 4
      CODES.Eng_Full COLUMN-LABEL "Issue Type" FORMAT "X(28)":U
            WIDTH 27.2 COLUMN-FONT 4 LABEL-FONT 4
      SMAALP.Pol_year COLUMN-LABEL "Year" FORMAT ">>9":U COLUMN-FONT 4
            LABEL-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(5)":U COLUMN-FONT 4
            LABEL-FONT 4
      ALPSUBS.Acq_Bank + ALPSUBS.Acq_Ins + ALPSUBS.Aloc_amt + ALPSUBS.Fees_bank + ALPSUBS.Fees_ins + ALPSUBS.Rsk_Prm COLUMN-LABEL "Amount" FORMAT "->>>,>>>,>>>,>>9":U
            COLUMN-FONT 4 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 120.6 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .67.

DEFINE BROWSE RM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RM-BRW MAIN-WIN _STRUCTURED
  QUERY RM-BRW NO-LOCK DISPLAY
      RM_POLCOM.Product + "/" + string(RM_POLCOM.POLICY_NO) COLUMN-LABEL "Contract" FORMAT "X(21)":U
      RM_POLCOM.PIN FORMAT ">>>>>>>9":U
      RM_CODES.Eng_Full COLUMN-LABEL "Status" FORMAT "X(27)":U
      RNWMSG.RM_Msg FORMAT "X(35)":U WIDTH 32.4
      RNWMSG.RM_LtrRef FORMAT "X(20)":U WIDTH 22.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 119.8 BY 6.24
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .57.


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
     LD_FDATE AT ROW 5.19 COL 8.4 COLON-ALIGNED
     LD_TDATE AT ROW 5.19 COL 32.2 COLON-ALIGNED
     MAIN-BRW AT ROW 6.52 COL 2.8 HELP
          "Select Bank"
     BN_Extract AT ROW 6.62 COL 124.6 HELP
          "Extract Next Month Renewal"
     BN_BOR AT ROW 7.86 COL 124.6 HELP
          "Print Renewal Bordereau"
     Bn_Generate AT ROW 9.1 COL 124.4 HELP
          "Generate Accounting"
     B_OK_MAIN AT ROW 11.86 COL 25.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 11.86 COL 41.6 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 11.86 COL 57.8 HELP
          "Help"
     Bn_Dump AT ROW 15.05 COL 124.2 HELP
          "Generate Accounting"
     RM-BRW AT ROW 18.71 COL 3.2
     BN_list AT ROW 19.14 COL 124.6 HELP
          "Print Renewal Messages List"
     BN_ltr AT ROW 20.33 COL 124.6 HELP
          "Print Paidup/Cancellation Letters"
     ORDER-FILL AT ROW 1.71 COL 136.4 NO-LABEL
     LC_HOLDER AT ROW 16.52 COL 11.2 COLON-ALIGNED
     LC_prod AT ROW 16.52 COL 62.4 COLON-ALIGNED
     LC_INSURED AT ROW 17.19 COL 11.2 COLON-ALIGNED
     LC_agt AT ROW 17.24 COL 62.4 COLON-ALIGNED
     LC_Agency AT ROW 17.86 COL 11.2 COLON-ALIGNED
     Btn-RECT AT ROW 11.62 COL 23.6
     TOOLBAR-RECT AT ROW 1.33 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 140 BY 24.29
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: RM_CODES B "?" ? ims CODES
      TABLE: RM_POLCOM B "?" ? ims POLCOM
      TABLE: T-ALPSUBS T "NEW SHARED" ? ims ALPSUBS
      ADDITIONAL-FIELDS:
          FIELD TotUnpaid AS DEC
          FIELD Acq       AS DEC
          FIELD Fees      AS DEC
          FIELD Cur       AS CHAR
          FIELD PIN       AS INT
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Next Month Renewal"
         COLUMN             = 12
         ROW                = 2.71
         HEIGHT             = 24.29
         WIDTH              = 140
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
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
/* BROWSE-TAB MAIN-BRW LD_TDATE MAIN-FRAME */
/* BROWSE-TAB RM-BRW Bn_Dump MAIN-FRAME */
/* SETTINGS FOR BUTTON BN_BOR IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bn_Dump IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON BN_Extract IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bn_Generate IN FRAME MAIN-FRAME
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
/* SETTINGS FOR FILL-IN LC_HOLDER IN FRAME MAIN-FRAME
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
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 2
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
     _TblList          = "ims.ALPSUBS,ims.SUBFYL WHERE ims.ALPSUBS ...,ims.POLCOM OF ims.ALPSUBS,ims.PRODUCT OF ims.ALPSUBS,ims.CURRENCY OF ims.ALPSUBS,ims.SMAALP OF ims.ALPSUBS,ims.CODES WHERE ims.SMAALP ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,,,,,"
     _Where[1]         = "ALPSUBS.Issued >= ld_fdate and
ALPSUBS.Issued <= ld_tdate"
     _JoinCode[6]      = "CODES.Code = ALPSUBS.Issu_Type"
     _Where[7]         = "ims.CODES.Tbl_Name = ""_sub-types"" and
ims.CODES.Code = subfyl.sub_type"
     _FldNameList[1]   > "_<CALC>"
"POLCOM.PRODUCT + ""/""  + TRIM(STRING(POLCOM.POLICY_NO))" "Reference" "X(21)" ? ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.ALPSUBS.Endors_No
"ALPSUBS.Endors_No" ? ? "integer" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLCOM.PIN
"POLCOM.PIN" ? ? "integer" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.ALPSUBS.Inception
"ALPSUBS.Inception" "   Inception" ? "date" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Issue Type" "X(28)" "character" ? ? 4 ? ? 4 no "" no no "27.2" yes no no "U" "" ""
     _FldNameList[6]   > ims.SMAALP.Pol_year
"SMAALP.Pol_year" "Year" ? "integer" ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(5)" "character" ? ? 4 ? ? 4 no "" no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"ALPSUBS.Acq_Bank + ALPSUBS.Acq_Ins + ALPSUBS.Aloc_amt + ALPSUBS.Fees_bank + ALPSUBS.Fees_ins + ALPSUBS.Rsk_Prm" "Amount" "->>>,>>>,>>>,>>9" ? ? ? 4 ? ? 4 no ? no no ? yes no no "U" "" ""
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
     _TblList          = "ims.RNWMSG,RM_POLCOM OF ims.RNWMSG,RM_CODES WHERE ims.RNWMSG ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",, OUTER"
     _Where[1]         = "RNWMSG.RM_FISCAL = LC_Fiscal AND 
RNWMSG.RM_Month  = STRING(MONTH(LD_TDATE),""99"")"
     _JoinCode[3]      = "RM_CODES.TBL_NAME = ""_RNW_MSG"" AND
RM_CODES.Code = RNWMSG.RM_Status"
     _FldNameList[1]   > "_<CALC>"
"RM_POLCOM.Product + ""/"" + string(RM_POLCOM.POLICY_NO)" "Contract" "X(21)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = Temp-Tables.RM_POLCOM.PIN
     _FldNameList[3]   > Temp-Tables.RM_CODES.Eng_Full
"RM_CODES.Eng_Full" "Status" "X(27)" "character" ? ? ? ? ? ? no "" no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.RNWMSG.RM_Msg
"RNWMSG.RM_Msg" ? "X(35)" "character" ? ? ? ? ? ? no ? no no "32.4" yes no no "U" "" ""
     _FldNameList[5]   > ims.RNWMSG.RM_LtrRef
"RNWMSG.RM_LtrRef" ? ? "character" ? ? ? ? ? ? no ? no no "22.2" yes no no "U" "" ""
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


&Scoped-define SELF-NAME Bn_Dump
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Dump MAIN-WIN
ON CHOOSE OF Bn_Dump IN FRAME MAIN-FRAME /* Dump */
DO:
    IF NOT GL_DEVELOP THEN RETURN NO-APPLY.
    RUN DumpAll.
    IF RETURN-VALUE = "" THEN MESSAGE "Dump file was created under" SKIP
                                       DirName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Extract
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Extract MAIN-WIN
ON CHOOSE OF BN_Extract IN FRAME MAIN-FRAME /* Extract */
DO:
  DEF VAR LD_Date AS DATE NO-UNDO.
  DEF VAR LCANCEL AS LOG  NO-UNDO.

  IF     SEMA-CODE.FRN_FULL <> "2,Done" 
     AND SEMA-CODE.FRN_FULL <> "1,Next Month Aborted"
     AND SEMA-CODE.FRN_FULL <> "1,Next Month Started"   THEN DO:
     MESSAGE "Previous Month is not accounted yet, cannot Extract"
         VIEW-AS ALERT-BOX WARNING.
     RETURN "PRV-MONTH-NOT-ACCOUNTED".
  END.

  LD_SemaDate = DATE(INT(ENTRY(1,SEMA-CODE.Eng_Full,"/")),1,INT(ENTRY(2,SEMA-CODE.Eng_Full,"/"))).
  /*RUN lib\Lastday.p (LD_SemaDate, output li_work).
  LD_Date     = DATE(MONTH(LD_SemaDate),li_work,YEAR(LD_SemaDate)).*/

  LD_Date     = LD_SemaDate.
  /*IF SEMA-CODE.FRN_FULL = "2,Done" THEN DO:*/
     RUN LIB\ADDMTH.P(INPUT-OUTPUT LD_DATE,1).
  /*END.*/

  RUN ExtractData(LD_Date). 

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Generate MAIN-WIN
ON CHOOSE OF Bn_Generate IN FRAME MAIN-FRAME /* Accounting */
DO:
   

   /*IF main-brw:NUM-ITERATIONS = 0 THEN DO:
      MESSAGE "No Accounting to be done!"
               VIEW-AS ALERT-BOX ERROR.
      RETURN "No Accounting to be done". 
   END.*/

   FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "ALP-RNW" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SEMA-CODE THEN DO:
      MESSAGE "Someone Messed up with the Semaphore Record!".
      RETURN "ERROR".
   END.
   IF SEMA-CODE.Frn_Full = "2,Done" THEN DO:
      MESSAGE "Accounting already done!"
               VIEW-AS ALERT-BOX ERROR.
      RETURN "Accounting already done".   
   END.
    
   RUN lib\CountUser.p (OUTPUT LI_Work).
   IF LI_Work > 0 THEN DO:
      MESSAGE "It is Required to Run this Process while" SKIP
              "No Other User is Working on the System."   SKIP
              "Please, Ask Users to Log-off then Retry."
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN RETURN "ERROR".
   END.
   
   LL_Work = no.
   MESSAGE "You're about to Generate Accounting Movements" SKIP(1)
           "         Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
      UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   DISABLE Bn_Generate WITH FRAME MAIN-FRAME.

   RUN UpdateSemaphore ("2","Started").
   LI_Error = -1.
   /*RUN insur\prod\ALP\Renewal\IssueSubfyl.p (OUTPUT LI_ERROR).*/
   ASSIGN MAIN-WIN:VISIBLE = NO.
   RUN insur\prod\ALP\Renewal\ACC-RNW.W(MAIN-WIN,OUTPUT LL_WORK).
   ASSIGN MAIN-WIN:VISIBLE = YES.
   IF RETURN-VALUE <> "" OR LL_WORK THEN DO:
        RUN UpdateSemaphore ("2","Aborted").
        RETURN NO-APPLY.
   END.
   ELSE do:
       RUN UpdateSemaphore ("2","Done").
   END.
   /*
   IF LI_Error = 0 THEN DO:
        /*ASSIGN LD_Date1 = date(MONTH(LD_TDate), 1, YEAR(LD_TDate)).
        run lib\Lastday.p (LD_Date1, output li_work).
        ASSIGN LD_Date1 = date(month(LD_Date1),li_work,year(LD_Date1)) + 1.
        
        MESSAGE "LD_Date1" LD_Date1.
        
        
        run lib\Lastday.p (LD_Date1, output li_work).
        ASSIGN LD_Date2 = date(month(LD_Date1),li_work,year(LD_Date1))
               LC_WORK  = SUBSTR(STRING(LD_Date2,"99/99/9999"),4).
        MESSAGE "LD_Date2 " LD_Date2.
        RUN UpdateSemaphore ("3",LC_WORK).*/
        RUN UpdateSemaphore ("2","Done").
    END.
    */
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
  
  /*IF Ld_Tdate < LD_CurrentMonth  THEN ASSIGN Ld_Tdate = LD_CurrentMonth.    
  IF Ld_Fdate > LD_SemaDate      THEN ASSIGN Ld_Fdate = LD_SemaDate.*/                         
  
  DISPLAY LD_fdate LD_tdate WITH FRAME MAIN-FRAME.
 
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
  
  IF (LI_Work > YEAR(TODAY) and month(today) < 12 ) OR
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
   {incl\TM-MNEnt.i}.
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


&Scoped-define BROWSE-NAME RM-BRW
&Scoped-define SELF-NAME RM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RM-BRW MAIN-WIN
ON ENTRY OF RM-BRW IN FRAME MAIN-FRAME
DO:
  {INCL\TM-FIXAVC.I}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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

{insur\Prod\ALP\renewal\alprnw.msc}                     /* MAIN  Table SPECIAL Code - Void file */

RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
IF RETURN-VALUE <> "" THEN return "error".

ASSIGN DirName  = LC_IMP_D + "\renewal\ALP".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateFile MAIN-WIN 
PROCEDURE CreateFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

ASSIGN LC_IMP_D = DirName + "\Dump" + STRING(YEAR(LD_FDATE),"9999") + STRING(MONTH(LD_FDATE),"99") + ".D".

OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).

EXPORT STREAM E-STREAM DELIMITER " "
                    "Product"    
                    "Policy"  
                    "PIN"
                    "Pol. Year"   
                    "Inception"
                    "End. No"  
                    "C/y"   
                    "Aloc."   
                    "Acq."        
                    "Fees"       
                    "Risk Prem"    
                    "Issue Type"
                    "Refer"  
                    "Serial No"   
                    "Sub. Status"
                    "Total Unpaid"  .

FOR EACH T-ALPSUBS:
    EXPORT STREAM e-stream 
        T-ALPSUBS.Product    
        T-ALPSUBS.Policy_No  
        T-ALPSUBS.PIN  
        T-ALPSUBS.Pol_year   
        T-ALPSUBS.Inception  
        T-ALPSUBS.Endors_No  
        T-ALPSUBS.Cur        
        T-ALPSUBS.Aloc_amt   
        T-ALPSUBS.Acq        
        T-ALPSUBS.Fees       
        T-ALPSUBS.Rsk_Prm    
        T-ALPSUBS.Issu_Type  
        T-ALPSUBS.ReferCode  
        T-ALPSUBS.SerialNo   
        T-ALPSUBS.Sub_Status 
        T-ALPSUBS.TotUnpaid  .
END.
OUTPUT STREAM e-stream CLOSE.

RETURN "".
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
FOR EACH T-ALPSUBS :
    DELETE T-ALPSUBS.
END.

FOR EACH ALPSUBS WHERE ALPSUBS.Issued   = ld_fdate 
                   AND ALPSUBS.AgencyNo = LI_AGC1  
                   AND ALPSUBS.PRODUCT  >= LC_PROD1 
                   AND ALPSUBS.PRODUCT  <= LC_PROD2 
                   AND ALPSUBS.REFERCODE = LCB_rnw 
                   USE-INDEX ALPISSU NO-LOCK, 
    EACH SUBFYL WHERE SUBFYL.SUB_SERNO = ALPSUBS.SERIALNO 
                  AND CAN-DO(LC_isstyp,SUBFYL.SUB_type)  NO-LOCK,
    EACH UNPAID WHERE UNPAID.ReferCode = ALPSUBS.ReferCode 
                  AND UNPAID.SerialNo  = ALPSUBS.SerialNo NO-LOCK,
    EACH CURRENCY OF ALPSUBS NO-LOCK,
    EACH POLCOM OF ALPSUBS NO-LOCK:
    CREATE T-ALPSUBS.
        ASSIGN T-ALPSUBS.Product    = ALPSUBS.Product                       
               T-ALPSUBS.Policy_No  = ALPSUBS.Policy_No   
               T-ALPSUBS.PIN        = POLCOM.PIN   
               T-ALPSUBS.Pol_year   = ALPSUBS.Pol_year                      
               T-ALPSUBS.Inception  = ALPSUBS.Inception                     
               T-ALPSUBS.Endors_No  = ALPSUBS.Endors_No                     
               T-ALPSUBS.Cur        = CURRENCY.Cur_Short                      
               T-ALPSUBS.Aloc_amt   = ALPSUBS.Aloc_amt                      
               T-ALPSUBS.Acq        = ALPSUBS.Acq_Bank + ALPSUBS.Acq_Ins  
               T-ALPSUBS.Fees       = ALPSUBS.Fees_bank + ALPSUBS.Fees_ins
               T-ALPSUBS.Rsk_Prm    = ALPSUBS.Rsk_Prm                       
               T-ALPSUBS.Issu_Type  = ALPSUBS.Issu_Type                     
               T-ALPSUBS.ReferCode  = ALPSUBS.ReferCode                     
               T-ALPSUBS.SerialNo   = ALPSUBS.SerialNo                      
               T-ALPSUBS.Sub_Status = ALPSUBS.Sub_Status                    
               T-ALPSUBS.TotUnpaid  = UNPAID.TotalFC
               T-ALPSUBS.Issu_type  = SUBFYL.SUB_TYPE.


END.
RUN CreateFile.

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
  DISPLAY CB_Months CB_RNW CB_Prod LC_Fiscal LD_FDATE LD_TDATE LC_HOLDER LC_prod 
          LC_INSURED LC_agt 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Delete B_ORDER B_Reports B_HELP Btn_Done Bn_PDay Bn_NDay 
         CB_Months CB_RNW CB_Prod LC_Fiscal MAIN-BRW RM-BRW 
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
DEF INPUT PARAMETER PD_DATE AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:

   /*******************************************************
   DEF VAR LD_Date1 AS DATE NO-UNDO.
   DEF VAR LD_Date2 AS DATE NO-UNDO.

   IF SEMA-CODE.Frn_FULL = "2,Done" THEN DO:
       ASSIGN LD_Date1 = date(INT(ENTRY(1,SEMA-CODE.ENG_FULL,"/")), 1, INT(ENTRY(2,SEMA-CODE.ENG_FULL,"/"))).
       run lib\Lastday.p (LD_Date1, output li_work).
       ASSIGN LD_Date1 = date(month(LD_Date1),li_work,year(LD_Date1)) + 1.
        
       run lib\Lastday.p (LD_Date1, output li_work).
       ASSIGN LD_Date2 = date(month(LD_Date1),li_work,year(LD_Date1)).
    
       LC_WORK = SUBSTR(STRING(LD_Date2,"99/99/9999"),4).
    
       MESSAGE "Extract from " string(LD_Date1) " to " string(LD_Date2).
       RUN UpdateSemaphore ("3",LC_WORK).
   END.
   ******************************************************/

   RUN UpdateSemaphore ("1","Next Month Started"). /*sema date was NOT updated*/
   ASSIGN MAIN-WIN:VISIBLE = NO.
   RUN INSUR\Prod\ALP\Renewal\Ext-rnw.w (MAIN-WIN, PD_DATE, OUTPUT LL_WORK).
   ASSIGN MAIN-WIN:VISIBLE = yes.
   IF RETURN-VALUE <> "" THEN ll_work = TRUE.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.

   /* new */
   /*FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE    = "ALP-RNW" no-lock NO-ERROR.
   IF AVAILABLE SEMA-CODE THEN DO:
       ASSIGN CB_Months:SCREEN-VALUE = ENTRY(INT(ENTRY(1,SEMA-CODE.ENG_FULL,"/")),LC_Months).
   END.
   APPLY "VALUE-CHANGED" TO CB_MONTHS.*/

   RUN OPEN_QUERY.
   
   APPLY "ENTRY" TO MAIN-BRW.           
   /*MESSAGE "cancel ? " ll_work.*/
   IF NOT LL_Work THEN RUN UpdateSemaphore ("1","Done"). /* sema date was updated*/
                  ELSE RUN UpdateSemaphore ("1","Next Month Aborted"). /* sema date was NOT updated*/
              
   IF NOT ll_work THEN RETURN "ERROR".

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
    FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "ALP-RNW" no-lock NO-ERROR.
    LC_WORK = (IF AVAILABLE SEMA-CODE THEN SEMA-CODE.ENG_FULL ELSE STRING(MONTH(TODAY) - 1) + "/" + STRING(YEAR(TODAY)) ).
    
    IF SEMA-CODE.FRN_FULL = "2,Done" 
        THEN ASSIGN LD_FDATE = date(INT(ENTRY(1,LC_WORK,"/")), 1, INT(ENTRY(2,LC_WORK,"/"))).
        ELSE do:
            ASSIGN LD_FDATE = date(INT(ENTRY(1,LC_WORK,"/")), 1, INT(ENTRY(2,LC_WORK,"/"))).
            RUN lib\submth.p (INPUT-OUTPUT ld_fdate,1).
        END.

    run lib\Lastday.p (LD_FDATE, output li_work).
    ASSIGN LD_TDATE = date(month(LD_FDATE),li_work,year(LD_FDATE)).
    
    
    ASSIGN LD_SemaDate     = DATE(INT(ENTRY(1,SEMA-CODE.Eng_Full,"/")),1,INT(ENTRY(2,SEMA-CODE.Eng_Full,"/")))
           LD_CurrentMonth = DATE(MONTH(TODAY),1,YEAR(TODAY)).
    RUN lib\Lastday.p (LD_CurrentMonth, output li_work).
    ASSIGN LD_CurrentMonth  = DATE(MONTH(LD_CurrentMonth),li_work,YEAR(LD_CurrentMonth)).
          
    
    IF Ld_Tdate < LD_CurrentMonth  THEN ASSIGN Ld_Tdate = LD_CurrentMonth.
    
    assign lc_fiscal = string(year(ld_tdate),"9999")
           CB_Months = entry(month(ld_tdate),LC_Months).

    /*MESSAGE sema-code.eng_full sema-code.frn_full.*/

    APPLY "VALUE-CHANGED" TO CB_Months IN FRAME main-frame.

        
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
IF AVAILABLE alpsubs THEN assign li_firstrow = (string(ALPSUBS.Issued)  +
                                                string(ALPSUBS.AgencyNo,"999") + ALPSUBS.PRODUCT + string(ALPSUBS.policy_no,"999999999")).
                     ELSE assign li_firstrow = "".
get LAST main-brw no-lock.
IF AVAILABLE alpsubs THEN assign li_LASTrow = (string(ALPSUBS.Issued)  +
                                                string(ALPSUBS.AgencyNo,"999") + ALPSUBS.PRODUCT + string(ALPSUBS.policy_no,"999999999")).
                     ELSE assign li_LASTrow = "".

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintAmend MAIN-WIN 
PROCEDURE PrintAmend :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LL_Cancel   AS LOG  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-WIN:VISIBLE = NO.
   RUN INSUR\Prod\ALP\RENEWAL\AMD-RNW.W(MAIN-WIN, LD_Date, OUTPUT LL_CANCEL).
   ASSIGN MAIN-WIN:VISIBLE = YES.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "entry" TO MAIN-BRW.
END.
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
   ASSIGN MAIN-WIN:VISIBLE = NO.
   RUN INSUR\Prod\ALP\RENEWAL\BOR-RNW.W(LC_REP,MAIN-WIN, OUTPUT LL_CANCEL).
   ASSIGN MAIN-WIN:VISIBLE = YES.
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
DEFINE BUFFER B-ALPSUBS FOR ALPSUBS.
ASSIGN LR0 = ROWID(ALPSUBS).
FIND FIRST B-ALPSUBS  where B-ALPSUBS.Issued >= ld_fdate
                        AND B-ALPSUBS.Issued <= ld_tdate
                        AND B-ALPSUBS.AgencyNo >= LI_AGC1
                        AND B-ALPSUBS.AgencyNo <= LI_AGC2
                        AND B-ALPSUBS.PRODUCT  >= LC_PROD1
                        AND B-ALPSUBS.PRODUCT  <= LC_PROD2
                        and B-ALPSUBS.REFERCODE = LCB_rnw
                        AND CAN-DO(LC_isstyp,B-ALPSUBS.Issu_type) NO-LOCK.
IF NOT AVAILABLE B-ALPSUBS THEN DO:
                                ASSIGN PIPOL = "".
                                RETURN "".
                             END.
ASSIGN LR = ROWID(B-ALPSUBS).
FIND B-ALPSUBS WHERE ROWID(B-ALPSUBS) = LR0 NO-LOCK.

DO LI = 1 TO LI_MAXROW - 1 :
    FIND PREV  B-ALPSUBS  where B-ALPSUBS.Issued >= ld_fdate
                            AND B-ALPSUBS.Issued <= ld_tdate
                            AND B-ALPSUBS.AgencyNo >= LI_AGC1
                            AND B-ALPSUBS.AgencyNo <= LI_AGC2
                            AND B-ALPSUBS.PRODUCT  >= LC_PROD1
                            AND B-ALPSUBS.PRODUCT  <= LC_PROD2
                            and B-ALPSUBS.REFERCODE = LCB_rnw
                            AND CAN-DO(LC_isstyp,B-ALPSUBS.Issu_type) NO-LOCK.
   IF LR = ROWID(B-ALPSUBS) THEN LEAVE.
END.
ASSIGN PIPOL = (string(B-ALPSUBS.Issued) + string(B-ALPSUBS.AgencyNo,"999") + B-ALPSUBS.PRODUCT + string(B-ALPSUBS.policy_no,"999999999")).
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
   ASSIGN MAIN-WIN:VISIBLE = NO.
   RUN INSUR\Prod\ALP\RENEWAL\LTR-RNW.W(LC_YEAR,LC_MNTH,MAIN-WIN, OUTPUT LL_CANCEL).
   ASSIGN MAIN-WIN:VISIBLE = YES.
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
   ASSIGN MAIN-WIN:VISIBLE = NO.
   RUN INSUR\Prod\ALP\RENEWAL\MSG-RNW.W(LC_YEAR,LC_MNTH,MAIN-WIN, OUTPUT LL_CANCEL).
   ASSIGN MAIN-WIN:VISIBLE = YES.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateSemaphore MAIN-WIN 
PROCEDURE UpdateSemaphore :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF INPUT PARAMETER PC_Phase   AS CHAR NO-UNDO. 
DEF INPUT PARAMETER PC_Status  AS CHAR NO-UNDO.

/* 
   phase  : 1 = extraction + subscriptions (subfyl not issued)
            2 = accounting (subfyl issued)
            3 = update date (add one month)
   status : started , done , aborted , or DATE
*/

DO WITH FRAME MAIN-FRAME
   ON ERROR UNDO, RETURN "ERROR":
   FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                    AND SEMA-CODE.CODE     = "ALP-RNW" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     
   IF AVAIL SEMA-CODE THEN DO: 
       CASE PC_Phase:
           WHEN "1" OR WHEN "2" THEN ASSIGN SEMA-CODE.Frn_Full = PC_Phase + "," + PC_Status.
           WHEN "3"             THEN ASSIGN SEMA-CODE.ENG_FULL = PC_Status.
       END CASE.
   END.
     
   FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "ALP-RNW" NO-LOCK NO-ERROR.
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
  
  ASSIGN BN_Extract:SENSITIVE   = ( (ENTRY(1,BN_Extract:PRIVATE-DATA) = "1")
                                   AND LD_CurrentMonth = LD_tdate
                                   AND    (SEMA-CODE.FRN_FULL = "1,Next Month Aborted" 
                                        OR SEMA-CODE.FRN_FULL = "1,Next Month Started"
                                        OR SEMA-CODE.FRN_FULL = "2,Done"))

         BN_BOR:SENSITIVE       = ( (ENTRY(1,BN_BOR:PRIVATE-DATA) = "1") AND AVAILABLE ALPSUBS)
         Bn_Generate:SENSITIVE  = ( (ENTRY(1,BN_Generate:PRIVATE-DATA) = "1") 
                                     /*AND AVAILABLE ALPSUBS*/
                                     AND (SEMA-CODE.FRN_FULL = "1,Done" OR SEMA-CODE.FRN_FULL = "2,Aborted" OR SEMA-CODE.FRN_FULL = "2,Started")
                                  )
         BN_list:SENSITIVE      = ( (ENTRY(1,BN_list:PRIVATE-DATA) = "1")  AND AVAILABLE RNWMSG )
         BN_ltr:SENSITIVE       = ( (ENTRY(1,BN_ltr:PRIVATE-DATA) = "1")   AND AVAILABLE RNWMSG )
         BN_Dump:SENSITIVE      = ( (ENTRY(1,BN_Dump:PRIVATE-DATA) = "1")  AND GL_DEVELOP = YES ).
         
  IF NOT GL_DEVELOP THEN BN_Dump:VISIBLE = NO.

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

