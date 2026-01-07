&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE t-alp NO-UNDO LIKE ALPARAMS
       field ktgValue   as char
       field DeplParam  as log
       field ChangParam as log
       INDEX PRIMARY PARAMKEY.
DEFINE TEMP-TABLE T-ALPSTR NO-UNDO LIKE ALPSTR.
DEFINE TEMP-TABLE t-str NO-UNDO LIKE ALPARAMS
       field ktgValue  as char
       field DeplParam as log
       field ChangParam as log
       FIELD HIDPAR AS LOG
       INDEX PRIMARY RELATEDKEY KTGvALUE PARAMKEY.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  TABLES.W
  Description:  System Tables & Codes Maintenance
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           ALPSTR
&SCOPED-DEFINE SUB-MODULE       ALPSTRE
&SCOPED-DEFINE MAIN-TABLE       T-ALP
&SCOPED-DEFINE MAIN-KEY         T-ALP.PARAMKEY
&SCOPED-DEFINE MAIN-LOG         T-ALP.VarDesc
&SCOPED-DEFINE MAIN-WHERE       WHERE (T-ALP.VarHidden = NO AND t-ALP.Profile = "0") OR GL_Develop
&SCOPED-DEFINE MAIN-BY-1        BY T-ALP.Order
&SCOPED-DEFINE MAIN-DISPLAY     T-ALP.VarDesc T-ALP.VarID
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           T-ALP.VarDesc
&SCOPED-DEFINE M-DEL-MSG        "Table: " + T-ALP.VarDesc SKIP(1) ~
      "Note: All of its {&CHILD-TABLE} will be Deleted too!" SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE CASCADE-DEL      True
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE MAIN-VALIDATE    INSUR\PROD\ALPSTR.vld


&SCOPED-DEFINE CHILD-TABLE      T-STR
&SCOPED-DEFINE CHILD-RELKEY     T-STR.RelatedKey
&SCOPED-DEFINE CHILD-RELKEY1    T-STR.KtgValue

&SCOPED-DEFINE CHILD-KEY        T-STR.PARAMKEY
&SCOPED-DEFINE CHILD-LOG        STRING(T-STR.RelatedKey) + " " + T-STR.KtgValue + "-" + STRING(T-STR.PARAMKEY)
&SCOPED-DEFINE CHILD-WHERE      WHERE T-STR.RelatedKey = T-ALP.PARAMKEY AND T-STR.KtgValue = LC_LstValue~
                                      AND ((t-str.Profile = "0" AND T-STR.VarHidden = NO) OR GL_Develop)
&SCOPED-DEFINE CHILD-BY-1       BY T-STR.Order
&SCOPED-DEFINE CHILD-ADD-ONE    False
&SCOPED-DEFINE CKL              {&CHILD-KEY}
&SCOPED-DEFINE ACK              {&CHILD-RELKEY} = {&MAIN-KEY}
&SCOPED-DEFINE C-DEL-MSG        "Parameter  : " + T-ALP.VarDesc  SKIP(1)~
                                "field: " + T-STR.VarDesc SKIP(1)~
                                "Proceed with DELETE"
&SCOPED-DEFINE CKOFF            {&CHILD-KEY}:SENSITIVE = no  
&SCOPED-DEFINE C-NXT-P          T-str.VarDesc
&SCOPED-DEFINE CHILD-DISPLAY    T-str.VarDesc T-STR.VarID T-ALP.VarDesc T-ALP.VarID
&SCOPED-DEFINE CHILD-VALIDATE   INSUR\PROD\ALPCSTR.VLD
/*
&SCOPED-DEFINE CAPS-LIST        TABLES.Tbl_Name, CODES.Code
&SCOPED-DEFINE MANDATORY-LIST   Tbl_Name Eng_Full Picture Code_Len Full_Len Short_Len
&SCOPED-DEFINE RETURN-LIST      TABLES.Modifiable, CODES.Code_Status, CODES.Protected
*/

/* PARAMETERS DEFINITIONS:                                                    */


{incl\TM-Init.i}                /* Define & Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = "Table,1"
       LI_ORD_CHILD          = 0                       /* 2 Indexes for CHILD */
       LC_ORDLST_CHILD       = "Element,1"
       LL_CHILD_ORDER        = True                    /* Primary Index */
       LL_CHILD_ORDER        = False                   /* User-Selected Index */
       .

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER  PC_PROD LIKE ALPSTR.Product  NO-UNDO.
    DEF INPUT PARAMETER  PI_str  LIKE ALPSTR.Str_no   NO-UNDO.
&ELSE
    DEF VAR  PC_PROD LIKE ALPSTR.Product INIT "VL1" NO-UNDO.  /*"VUP-122664"*/
    DEF VAR  PI_str  LIKE ALPSTR.Str_no  INIT 1     NO-UNDO.
&ENDIF


/* APPLICATION LOCAL VARIABLES:                                               */
DEF VAR ll_usedstr AS LOG  NO-UNDO.
DEF VAR ll_usedcur AS LOG  EXTENT 99 NO-UNDO.
DEF VAR LC_TblList AS CHAR NO-UNDO.
DEF VAR LL_CanDoIt AS LOG  NO-UNDO.
def var lc_LstValue as char no-undo.
DEF VAR LC_Fchr AS CHAR INIT "X(30)" NO-UNDO.
DEF VAR LC_Fint AS CHAR INIT ">>>,>>>9" NO-UNDO.
DEF VAR LC_Fdec AS CHAR INIT ">>>,>>>9.99" NO-UNDO.
DEF VAR LC_Fdat AS CHAR INIT "99/99/9999" NO-UNDO.
DEF VAR LC_Flog AS CHAR INIT "yes/no" NO-UNDO.
DEF VAR LL_Mfirst as log no-undo.
DEF VAR LL_Cfirst as log no-undo.
DEF VAR LC_DESC AS CHAR NO-UNDO.
DEF VAR LL_CHANGES AS LOG NO-UNDO.
DEF VAR LC_V_RANGE AS CHAR NO-UNDO.
DEF VAR LC_V_LIST  AS CHAR NO-UNDO.
DEF STREAM d-stream.

{INCL\DQ-LOOKUP.i}
DEF TEMP-TABLE T-PRODFUND LIKE PRODFUND.
DEF TEMP-TABLE T-PRFIPROF LIKE PRFIPROF.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES t-str t-alp

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW t-str.VarDesc ~
IF (t-str.ValuesList = "DEFINED" AND t-str.VarInitial <> "") THEN ("Defined") ELSE (t-str.VarInitial) ~
t-str.Order 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW t-str.Order 
&Scoped-define ENABLED-TABLES-IN-QUERY-CHILD-BRW t-str
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-CHILD-BRW t-str
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH t-str ~
      WHERE T-STR.RelatedKey = T-ALP.PARAMKEY AND  ~
T-STR.KtgValue = LC_LstValue AND ~
(T-STR.VarHidden = NO OR GL_Develop) NO-LOCK ~
    BY t-str.Order
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH t-str ~
      WHERE T-STR.RelatedKey = T-ALP.PARAMKEY AND  ~
T-STR.KtgValue = LC_LstValue AND ~
(T-STR.VarHidden = NO OR GL_Develop) NO-LOCK ~
    BY t-str.Order.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW t-str
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW t-str


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
fill("  ", num-entries(T-Alp.order,".")) + t-alp.Order + " - " +  T-Alp.VarDesc ~
t-alp.Order 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW t-alp.Order 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW t-alp
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW t-alp
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH t-alp ~
      WHERE T-ALP.VarHidden = NO OR GL_Develop NO-LOCK ~
    BY t-alp.Order
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH t-alp ~
      WHERE T-ALP.VarHidden = NO OR GL_Develop NO-LOCK ~
    BY t-alp.Order.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW t-alp
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW t-alp


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS t-str.ParamKey 
&Scoped-define ENABLED-TABLES t-str
&Scoped-define FIRST-ENABLED-TABLE t-str
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS t-alp.ParamKey t-alp.VarID t-alp.VarDesc ~
t-str.VarID t-str.ParamKey t-str.VarDesc 
&Scoped-define DISPLAYED-TABLES t-alp t-str
&Scoped-define FIRST-DISPLAYED-TABLE t-alp
&Scoped-define SECOND-DISPLAYED-TABLE t-str
&Scoped-Define DISPLAYED-OBJECTS lc_kvalue 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_First_Child 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_cValue AS CHARACTER FORMAT "X(1000)":U 
     VIEW-AS FILL-IN 
     SIZE 40.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE lc_kvalue AS CHARACTER FORMAT "X(256)":U 
     LABEL "Value" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 62.2 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_cDate AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_cValue AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99<<":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 31.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_cValue AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 80.4 BY 1.86.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 4.33.

DEFINE VARIABLE LL_cValue AS LOGICAL INITIAL no 
     LABEL "yes/no":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE BUTTON Bn_Load 
     IMAGE-UP FILE "icons\paste-su":U
     IMAGE-DOWN FILE "icons\paste-sd":U
     IMAGE-INSENSITIVE FILE "icons\paste-si":U
     LABEL "&Load Strategy":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Refresh 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "&Restore Strategy":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_reorder 
     IMAGE-UP FILE "icons\switch_u":U
     IMAGE-DOWN FILE "icons\switch_d":U
     IMAGE-INSENSITIVE FILE "icons\switch_h":U
     LABEL "Re&Order Parameter":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "&Save Strategy":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON Bn_SaveInclude 
     IMAGE-UP FILE "gui\savecolor":U
     IMAGE-DOWN FILE "gui\saveicolor":U
     IMAGE-INSENSITIVE FILE "gui\saveicolor":U
     LABEL "&Save Strategy":L 
     SIZE 4.4 BY 1.24
     FONT 4.

DEFINE BUTTON BN_Search 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U
     LABEL "Alpha Search":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON Btn_Discount 
     LABEL "Derogation" 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_LIST AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 49.4 BY 1
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE alpHelp AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 65.4 BY 5.62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE strHelp AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 80.6 BY 5.62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_STR AS CHARACTER FORMAT "X(100)":U 
     VIEW-AS FILL-IN 
     SIZE 47.6 BY 1.05 TOOLTIP "Strategy"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GoTo AS CHARACTER FORMAT "X(20)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 62.4 BY 1.05 TOOLTIP "Enter Table Name"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.4 BY 1.05
     FGCOLOR 8  NO-UNDO.

DEFINE RECTANGLE MAIN-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 148.6 BY 6.19.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 148.8 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE TG-can AS LOGICAL INITIAL no 
     LABEL "Can Change" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.4 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE TG-DEPL AS LOGICAL INITIAL no 
     LABEL "Deployment" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.8 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE TG-hidden AS LOGICAL INITIAL no 
     LABEL "Hidden" 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE TG-mod AS LOGICAL INITIAL no 
     LABEL "Changable" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.4 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Value AS CHARACTER FORMAT "X(1000)":U 
     VIEW-AS FILL-IN 
     SIZE 108 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Value AS DECIMAL FORMAT ">>>,>>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 27.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Value AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 79 BY 1.81.

DEFINE VARIABLE LL_Value AS LOGICAL INITIAL no 
     LABEL "yes/no":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY 1
     FGCOLOR 1  NO-UNDO.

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
DEFINE QUERY CHILD-BRW FOR 
      t-str SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      t-alp SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      t-str.VarDesc COLUMN-LABEL " Description" FORMAT "X(56)":U
            COLUMN-FONT 4 LABEL-FGCOLOR 5 LABEL-BGCOLOR 14 LABEL-FONT 4
      IF (t-str.ValuesList = "DEFINED" AND t-str.VarInitial <> "") THEN ("Defined") ELSE (t-str.VarInitial) COLUMN-LABEL " Initial Value" FORMAT "X(20)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15 LABEL-FONT 4
      t-str.Order COLUMN-LABEL " O  r  d  e  r" FORMAT "X(12)":U
            COLUMN-FONT 4 LABEL-FGCOLOR 14 LABEL-BGCOLOR 1 LABEL-FONT 4
  ENABLE
      t-str.Order
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 81.8 BY 13.81
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      fill("  ", num-entries(T-Alp.order,".")) + t-alp.Order + " - " +  T-Alp.VarDesc COLUMN-LABEL " Available Parameters" FORMAT "X(61)":U
            COLUMN-FONT 4
      t-alp.Order COLUMN-LABEL " O  r  d  e  r" FORMAT "X(12)":U
            COLUMN-FONT 4 LABEL-FGCOLOR 14 LABEL-BGCOLOR 1 LABEL-FONT 4
  ENABLE
      t-alp.Order
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 65.8 BY 13.81
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     t-alp.ParamKey AT ROW 1.43 COL 15.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
          BGCOLOR 15 FGCOLOR 4 
     t-alp.VarID AT ROW 1.43 COL 91.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 32 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     t-alp.VarDesc AT ROW 2.81 COL 15.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 108 BY 1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     LD_Value AT ROW 5 COL 15.4 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_Date AT ROW 5 COL 15.4 COLON-ALIGNED HELP
          "Enter Date Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Value AT ROW 5 COL 15.4 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Value AT ROW 5 COL 15.4 COLON-ALIGNED HELP
          "Enter Character Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LL_Value AT ROW 5.05 COL 17.2 HELP
          "Set to Indicate Yes."
     B_OK_MAIN AT ROW 19.57 COL 5.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 19.57 COL 21.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 19.57 COL 51.4
     BN_Prev_Main AT ROW 19.57 COL 57
     BN_Next_Main AT ROW 19.57 COL 62.6
     BN_Last_Main AT ROW 19.57 COL 68.2
     B_HELP_MAIN AT ROW 19.57 COL 74.8 HELP
          "Help"
     RECT-1 AT ROW 19.33 COL 3
     "Value:" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 5.19 COL 9.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 135.2 BY 21.43
         FONT 8
         TITLE "Product Strategy Parameter":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     t-alp.ParamKey AT ROW 1.67 COL 16 COLON-ALIGNED
          LABEL "Table"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1
          BGCOLOR 7 FGCOLOR 14 
     t-alp.VarID AT ROW 1.76 COL 45.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 32 BY 1
          BGCOLOR 7 FGCOLOR 14 
     t-alp.VarDesc AT ROW 3 COL 15.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 62 BY 1
          BGCOLOR 7 FGCOLOR 14 
     lc_kvalue AT ROW 4.19 COL 15.8 COLON-ALIGNED
     t-str.VarID AT ROW 6.43 COL 45.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 32 BY 1
          BGCOLOR 7 FGCOLOR 14 
     t-str.ParamKey AT ROW 6.48 COL 15.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1
          BGCOLOR 7 FGCOLOR 14 
     t-str.VarDesc AT ROW 7.71 COL 15.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 62 BY 1
          BGCOLOR 7 FGCOLOR 14 
     LD_cValue AT ROW 9.62 COL 23.2 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_cValue AT ROW 9.62 COL 23.2 COLON-ALIGNED HELP
          "Enter Character Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_cDate AT ROW 9.62 COL 23.2 COLON-ALIGNED HELP
          "Enter Date Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_cValue AT ROW 9.62 COL 23.2 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LL_cValue AT ROW 9.67 COL 25.2 HELP
          "Set to Indicate Yes."
     B_OK_CHILD AT ROW 12.1 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 12.1 COL 21.4 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 12.14 COL 50.8
     BN_Prev_Child AT ROW 12.14 COL 56.4
     BN_Next_Child AT ROW 12.14 COL 62
     BN_Last_Child AT ROW 12.14 COL 67.6
     B_HELP_CHILD AT ROW 12.14 COL 74.6 HELP
          "Help"
     RECT-2 AT ROW 11.86 COL 2.6
     RECT-7 AT ROW 1.24 COL 1.2
     "Value:" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 9.71 COL 16.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 27 ROW 4.91
         SIZE 84.8 BY 14.1
         FONT 8
         TITLE "Code":L.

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
         AT COL 45.4 ROW 6.71
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     BN_Search AT ROW 1.38 COL 28.4 HELP
          "Alpha Search for a Parameter"
     Bn_SaveInclude AT ROW 1.38 COL 101.4 HELP
          "Save Strategy Parameter"
     Bn_Load AT ROW 1.38 COL 106.4 HELP
          "Load Strategy"
     Bn_Refresh AT ROW 1.38 COL 112.4 HELP
          "Restore Strategy"
     Bn_Save AT ROW 1.38 COL 118.4 HELP
          "Save Strategy Parameter"
     B_ORDER AT ROW 1.38 COL 127.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.38 COL 133 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 138.6 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 144.2 HELP
          "Exit this Process"
     Bn_reorder AT ROW 1.43 COL 34.6 HELP
          "Restore Strategy"
     Btn_Discount AT ROW 1.43 COL 89.6 HELP
          "Product Derogation"
     ORDER-FILL AT ROW 1.43 COL 122.6 COLON-ALIGNED NO-LABEL
     F_STR AT ROW 1.48 COL 41.4 HELP
          "Strategy" NO-LABEL DEBLANK  AUTO-RETURN 
     TG-DEPL AT ROW 3.1 COL 68.8
     TG-mod AT ROW 3.1 COL 84.2
     CB_LIST AT ROW 3.43 COL 99.8 COLON-ALIGNED NO-LABEL
     LC_GoTo AT ROW 3.48 COL 2.6 HELP
          "Enter Table Name to Seek" NO-LABEL DEBLANK  AUTO-RETURN 
     TG-hidden AT ROW 3.91 COL 68.8
     TG-can AT ROW 3.95 COL 84.2
     MAIN-BRW AT ROW 4.62 COL 2.6 HELP
          "Select System Table"
     CHILD-BRW AT ROW 4.62 COL 69.4
     alpHelp AT ROW 18.86 COL 3.4 HELP
          "Parameter Usage" NO-LABEL
     strHelp AT ROW 18.86 COL 69.4 HELP
          "Parameter Usage" NO-LABEL
     MAIN-RECT AT ROW 18.67 COL 2.6
     TOOLBAR-RECT AT ROW 1.1 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 151.6 BY 23.86
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: t-alp T "?" NO-UNDO ims ALPARAMS
      ADDITIONAL-FIELDS:
          field ktgValue   as char
          field DeplParam  as log
          field ChangParam as log
          INDEX PRIMARY PARAMKEY
      END-FIELDS.
      TABLE: T-ALPSTR T "?" NO-UNDO ims ALPSTR
      TABLE: t-str T "?" NO-UNDO ims ALPARAMS
      ADDITIONAL-FIELDS:
          field ktgValue  as char
          field DeplParam as log
          field ChangParam as log
          FIELD HIDPAR AS LOG
          INDEX PRIMARY RELATEDKEY KTGvALUE PARAMKEY
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Advanced Life Product Strategy Parameters"
         COLUMN             = 1.8
         ROW                = 1.95
         HEIGHT             = 23.86
         WIDTH              = 151.6
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 163.8
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 163.8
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:MOVABLE          = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "CODES-FORM".

/* SETTINGS FOR FILL-IN LC_cValue IN FRAME CHILD-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN lc_kvalue IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_cDate IN FRAME CHILD-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_cValue IN FRAME CHILD-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_cValue IN FRAME CHILD-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR TOGGLE-BOX LL_cValue IN FRAME CHILD-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN t-alp.ParamKey IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN t-str.VarDesc IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN t-alp.VarDesc IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN t-str.VarID IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN t-alp.VarID IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW TG-can MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       alpHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "TABLES-MAIN".

/* SETTINGS FOR COMBO-BOX CB_LIST IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CB_LIST:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN F_STR IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_GoTo IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR RECTANGLE MAIN-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       strHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR TOGGLE-BOX TG-can IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN LC_Value IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Value IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_Value IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR TOGGLE-BOX LL_Value IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN t-alp.VarDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN t-alp.VarID IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "Temp-Tables.t-str"
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.t-str.Order|yes"
     _Where[1]         = "T-STR.RelatedKey = T-ALP.PARAMKEY AND 
T-STR.KtgValue = LC_LstValue AND
(T-STR.VarHidden = NO OR GL_Develop)"
     _FldNameList[1]   > Temp-Tables.t-str.VarDesc
"t-str.VarDesc" " Description" "X(56)" "character" ? ? 4 14 5 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF (t-str.ValuesList = ""DEFINED"" AND t-str.VarInitial <> """") THEN (""Defined"") ELSE (t-str.VarInitial)" " Initial Value" "X(20)" ? ? 1 4 15 1 4 no "Initial Value" no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.t-str.Order
"t-str.Order" " O  r  d  e  r" ? "character" ? ? 4 1 14 4 yes ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.t-alp"
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.t-alp.Order|yes"
     _Where[1]         = "T-ALP.VarHidden = NO OR GL_Develop"
     _FldNameList[1]   > "_<CALC>"
"fill(""  "", num-entries(T-Alp.order,""."")) + t-alp.Order + "" - "" +  T-Alp.VarDesc" " Available Parameters" "X(61)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.t-alp.Order
"t-alp.Order" " O  r  d  e  r" ? "character" ? ? 4 1 14 4 yes ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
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

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* Code */
DO:
   if LL_Cfirst OR LC_ACTION = "VIEW" then do:
        ASSIGN LC_cValue:VISIBLE  = no
               LD_cDate:VISIBLE   = no
               LD_cValue:VISIBLE  = no
               LI_cValue:VISIBLE  = no
               LL_cValue:VISIBLE  = no.
        RUN AdjustcFrame.
        LL_Cfirst = FALSE.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME CHILD-UPDATE-FRAME /* Code */
DO:
  APPLY "CHOOSE" TO B_HELP_CHILD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
ON ENTRY OF FRAME MAIN-UPDATE-FRAME /* Product Strategy Parameter */
DO:
   if LL_Mfirst OR LC_ACTION = "VIEW" then do:
      ASSIGN LC_Value:VISIBLE  = no
             LD_Date:VISIBLE   = no
             LD_Value:VISIBLE  = no
             LI_Value:VISIBLE  = no
             LL_Value:VISIBLE  = no.
      RUN AdjustFrame.
      LL_Mfirst = false.
   end.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Product Strategy Parameter */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ORDER-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON END-ERROR OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Cancel_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON GO OF FRAME ORDER-FRAME /* Set Order To */
DO:
  FRAME MAIN-FRAME:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ORDER-FRAME MAIN-WIN
ON HELP OF FRAME ORDER-FRAME /* Set Order To */
DO:
  APPLY "CHOOSE" TO B_Help_ORDER.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_First_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Child MAIN-WIN
ON CHOOSE OF BN_First_Child IN FRAME CHILD-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
   RUN AdjustcFrame.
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Child MAIN-WIN
ON CHOOSE OF BN_Last_Child IN FRAME CHILD-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
   RUN AdjustcFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Load MAIN-WIN
ON CHOOSE OF Bn_Load IN FRAME MAIN-FRAME /* Load Strategy */
DO:
   DEF VAR LC_FrProd as char no-undo.
   DEF VAR Li_FrStr  as int  no-undo.
   DEF VAR LC_STYP   AS CHAR NO-UNDO.
   DEF VAR LL_CANCEL AS LOG  NO-UNDO.

   RUN UTIL\InpRadio.w ("4","Load Strategy From...","DataBase,File|D,F",
                           "You can choose between existing Strategies in the DataBase or from an external file",
                           INPUT-OUTPUT LC_STYP, INPUT-OUTPUT LL_Cancel).

/*    LL_Work = no.                                                  */
/*    MESSAGE "Sure you want to Load from another Strategy?" SKIP(1) */
/*       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO                   */
/*      TITLE "Please Confirm..."                                    */
/*     UPDATE LL_Work.                                               */

   IF LC_STYP = "" OR LL_CANCEL THEN RETURN NO-APPLY.
   CASE LC_STYP:
       WHEN "D" THEN DO:
           RUN help\alpprod.w (false, INPUT-OUTPUT LC_FrProd).
           IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
           LC_FRPROD = ENTRY(1,LC_FRPROD).
           FIND LAST ALPSTR WHERE ALPSTR.PRODUCT = LC_FrProd NO-LOCK NO-ERROR.
           IF NOT AVAILABLE ALPSTR THEN RETURN NO-APPLY.
           assign Li_FrStr = ALPSTR.STR_NO.
           RUN LOADSTR (LC_FrProd,Li_FrStr).
       END.
       WHEN "F" THEN DO:
          RUN GET_ST_FILE(OUTPUT LC_FrProd, OUTPUT Li_FrStr).
          IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
       END.
   END CASE.

   RUN FILL_TEMP (LC_FrProd,Li_FrStr).
   LL_WORK = T-ALP.Order:READ-ONLY IN BROWSE MAIN-BRW.
   IF NOT LL_WORK THEN APPLY "MOUSE-SELECT-DBLCLICK" TO MAIN-BRW.
   LL_CHANGES = true.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Child MAIN-WIN
ON CHOOSE OF BN_Next_Child IN FRAME CHILD-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
   RUN AdjustcFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Child MAIN-WIN
ON CHOOSE OF BN_Prev_Child IN FRAME CHILD-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
   RUN AdjustcFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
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
   MESSAGE "Sure you want to UNDO ALL your Changes," SKIP(1)
           "and RESTORE Original Strategy?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN REMOVE_EXTERNAL.
   RUN LOADSTR (PC_Prod,PI_Str).
   RUN FILL_TEMP (PC_Prod,PI_Str).
   LL_WORK = T-ALP.Order:READ-ONLY IN BROWSE MAIN-BRW.
   IF NOT LL_WORK THEN APPLY "MOUSE-SELECT-DBLCLICK" TO MAIN-BRW.
   LL_CHANGES = false.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_reorder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_reorder MAIN-WIN
ON CHOOSE OF Bn_reorder IN FRAME MAIN-FRAME /* ReOrder Parameter */
DO:
   
IF LC_Focus = "M" THEN DO:
      IF AVAILABLE T-ALP THEN DO:
         RUN open_query. 
         REPOSITION MAIN-BRW TO RECID MAIN-REC.
      END.
   END.
   ELSE DO:
      
IF AVAILABLE T-STR THEN DO:
         RUN open_query. 
         REPOSITION CHILD-BRW TO RECID CHILD-REC.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-WIN
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save Strategy */
DO:
   run Save_temp.
   LL_WORK = T-ALP.Order:READ-ONLY IN BROWSE MAIN-BRW.
   IF NOT LL_WORK THEN APPLY "MOUSE-SELECT-DBLCLICK" TO MAIN-BRW.
   LL_CHANGES = false.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SaveInclude
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SaveInclude MAIN-WIN
ON CHOOSE OF Bn_SaveInclude IN FRAME MAIN-FRAME /* Save Strategy */
DO:
   RUN SaveStr.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Search MAIN-WIN
ON CHOOSE OF BN_Search IN FRAME MAIN-FRAME /* Alpha Search */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR Li_i      AS int           NO-UNDO.
                   
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
         LC_RETURN = "".
  RUN help\SelAlpPar.w(False,"K", INPUT-OUTPUT LC_RETURN).
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO:
     do li_i = 1 to num-entries(lc_return):
        assign li_work = int(entry(Li_i,lc_return)).
        RUN CHK_Value (input-output li_work).
        if li_work <> 0 then do:
           run creat_alp (li_work).
        end.
     end.
     RUN OPEN_QUERY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Discount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Discount MAIN-WIN
ON CHOOSE OF Btn_Discount IN FRAME MAIN-FRAME /* Derogation */
DO:
  assign lc_work = "".
  ASSIGN MAIN-WIN:VISIBLE = no.
  RUN insur\prod\alpdstr.w("EDIT",PC_PROD, 0, INPUT-output lc_work).
  ASSIGN MAIN-WIN:VISIBLE = yes.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  IF LL_CHANGES THEN DO:
     LL_Work = no.
     MESSAGE "Sure you want to Leave without Saving your Changes?"
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm..."
             UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN NO-APPLY.
     RUN REMOVE_EXTERNAL.
  END.
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF LC_FOCUS = "C" THEN DO:
      RUN LUNCHPROG ("ADD").
   END.
   ELSE DO:
      {incl\TM-ADD.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KclM.i}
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
   IF LC_FOCUS = "C" AND T-STR.PROGNAME <> "" THEN DO:
      RUN LUNCHPROG ("EDIT").
   END.
   ELSE DO:
      IF LC_FOCUS = "C" AND T-STR.PROGNAME = "" THEN DO:
         RUN LUNCHINP.
      END.
      ELSE DO:
          {incl\TM-Edit.i}
      END.
   END.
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_CHILD MAIN-WIN
ON CHOOSE OF B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME /* Help */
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OkM.i}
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
   IF LC_FOCUS = "C" AND ( (T-ALP.CATEGORY = "E" AND T-ALP.ProgName <> "") OR
                           (T-STR.CATEGORY = "F" AND T-STR.ProgName <> "")
                         )
                        THEN DO:
      RUN LUNCHPROG ("View").
   END.
   ELSE DO:
      {incl\TM-Open.i}
   END.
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
  /* IF LC_FOCUS = "M" THEN DO:
      RUN PrintTables.
      LC_GoTo:SCREEN-VALUE = LC_GoTo.
   END.*/

   RUN printparam.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_LIST
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_LIST MAIN-WIN
ON VALUE-CHANGED OF CB_LIST IN FRAME MAIN-FRAME
DO:
    {incl\GetCombo.i LC_LstValue cb_list}.
    run open_query.
    APPLY "VALUE-CHANGED" TO CHILD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Edit.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Delete.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  {incl/tm-chent.i}
  cb_list:SENSITIVE = TRUE.
  APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Add.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF INDEX("TE",T-ALP.CATEGORY) > 0  THEN DO:
        IF B_Add:SENSITIVE = yes THEN DO:
           APPLY "CHOOSE" TO B_Add.
        END.
   END.
   ELSE DO:
        IF B_Edit:SENSITIVE = yes THEN DO:
           APPLY "CHOOSE" TO B_Edit.
        END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Open.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Open:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Open.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   DEF BUFFER BT-STR FOR T-STR.
   {incl\TM-CHVCh.i}
   IF GL_DEVELOP AND available t-str THEN DO:
      ASSIGN CHILD-BRW:TOOLTIP = "Relate KEY: " +  STRING(T-str.RELATEDKEY) + " Value: " + T-str.KTGvALUE + " Key: " + string(T-str.PARAMKEY).
   END.
   
   ASSIGN B_Add:SENSITIVE      = ((GL_Develop OR (ENTRY(3,B_Add:PRIVATE-DATA) = "1")) AND AVAILABLE T-ALP AND INDEX("TE",T-ALP.CATEGORY) > 0)
          B_Edit:SENSITIVE     = ((GL_Develop OR (ENTRY(3,B_Edit:PRIVATE-DATA) = "1")) AND AVAILABLE T-ALP AND T-ALP.PROGNAME = "")
          B_Delete:SENSITIVE   = (ENTRY(3,B_Delete:PRIVATE-DATA) = "1" AND AVAILABLE T-ALP AND INDEX("T",T-ALP.CATEGORY) > 0)
          Bn_Save:SENSITIVE    = ((GL_Develop OR (ENTRY(3,Bn_Save:PRIVATE-DATA) = "1")) AND  LL_CHANGES)
          Bn_SaveInclude:SENSITIVE    = ((GL_Develop OR (ENTRY(3,Bn_SaveInclude:PRIVATE-DATA) = "1")) AND NOT LL_CHANGES)
          Bn_Refresh:SENSITIVE = ((GL_Develop OR (ENTRY(3,Bn_Refresh:PRIVATE-DATA) = "1")) AND  LL_CHANGES).
   IF NOT GL_DEVELOP AND AVAILABLE T-STR AND t-str.DeplParam THEN DO:
      ASSIGN B_Add:SENSITIVE    = NO
             B_Edit:SENSITIVE   = NO.
   END.
   IF /*NOT GL_DEVELOP AND*/ AVAILABLE T-STR AND T-STR.CATEGORY = "F" AND NOT t-str.ChangParam  THEN DO:

      IF (IF T-ALP.TableKey = 3 THEN ll_usedcur[INT(T-str.KTGvALUE)] ELSE ll_usedstr) THEN
         ASSIGN B_Add:SENSITIVE    = NO
                B_Edit:SENSITIVE   = NO.
   END.

   IF AVAILABLE T-STR AND t-str.Profile <> "0" THEN B_Edit:SENSITIVE   = NO.
   TG-can:SCREEN-VALUE = STRING(B_Edit:SENSITIVE OR B_Add:SENSITIVE).
   IF B_Edit:SENSITIVE THEN DO:
        LC_V_RANGE = DQ-LOOKUP ("FIELD",        T-STR.Valueslist, "",   ":;").
        LC_V_LIST  = DQ-LOOKUP ("FIELDVALUE",   T-STR.Valueslist, "",   ":;").
        IF LC_V_RANGE <> "" THEN DO:
           FIND BT-STR WHERE BT-STR.VARID = LC_V_RANGE NO-LOCK NO-ERROR.
           IF NOT AVAILABLE BT-STR OR LOOKUP (BT-STR.VarInitial, LC_V_LIST) = 0 THEN DO:
                  B_Edit:SENSITIVE   = NO.
           END.
        END.
   END.
   RUN DSPL_CHILD. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_STR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_STR MAIN-WIN
ON ANY-PRINTABLE OF F_STR IN FRAME MAIN-FRAME
DO:
  RUN SeekTable. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_STR MAIN-WIN
ON BACKSPACE OF F_STR IN FRAME MAIN-FRAME
DO:
  RUN SeekTable.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_STR MAIN-WIN
ON LEAVE OF F_STR IN FRAME MAIN-FRAME
DO:
/*
   ASSIGN LC_GoTo.
   IF LC_GoTo <> "" THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.VarDesc = LC_GoTo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.VarDesc BEGINS LC_GoTo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE MAIN-BUFFER THEN DO:
            MESSAGE "Table:" CAPS(LC_GoTo) "Not Found, and" SKIP
                    "No Table Starts with" CAPS(LC_GoTo) "was Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO MAIN-BRW.
            RETURN.
         END.
      END.
      MAIN-REC = RECID(MAIN-BUFFER).
      REPOSITION MAIN-BRW TO RECID MAIN-REC.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
*/   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME LC_cValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_cValue MAIN-WIN
ON LEAVE OF LC_cValue IN FRAME CHILD-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_GoTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoTo MAIN-WIN
ON ANY-PRINTABLE OF LC_GoTo IN FRAME MAIN-FRAME
DO:
  RUN SeekTable. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoTo MAIN-WIN
ON BACKSPACE OF LC_GoTo IN FRAME MAIN-FRAME
DO:
  RUN SeekTable.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_GoTo MAIN-WIN
ON LEAVE OF LC_GoTo IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_GoTo.
   IF LC_GoTo <> "" THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.VarDesc = LC_GoTo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.VarDesc BEGINS LC_GoTo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE MAIN-BUFFER THEN DO:
            MESSAGE "Description:" CAPS(LC_GoTo) "Not Found, and" SKIP
                    "No Parameter Starts with" CAPS(LC_GoTo) "was Found!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            APPLY "ENTRY" TO MAIN-BRW.
            RETURN.
         END.
      END.
      MAIN-REC = RECID(MAIN-BUFFER).
      REPOSITION MAIN-BRW TO RECID MAIN-REC.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LC_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Value MAIN-WIN
ON HELP OF LC_Value IN FRAME MAIN-UPDATE-FRAME
DO:
  def var lc_ret as char.
  IF T-ALP.ProgName <> "" THEN DO:
     lc_ret = LC_Value.
     RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_ret, PC_PROD, PI_STR, "U", OUTPUT LC_WORK).
     ASSIGN LC_VALUE:SCREEN-VALUE = lc_ret.
     APPLY "LEAVE" TO SELF.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Value MAIN-WIN
ON LEAVE OF LC_Value IN FRAME MAIN-UPDATE-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  IF T-ALP.ProgName <> "" THEN DO:
     RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_Value, PC_PROD, PI_STR, "C", OUTPUT LC_DESC).
     ASSIGN LC_VALUE:SCREEN-VALUE = LC_Value.
     IF RETURN-VALUE = "ERROR" THEN DO:
        MESSAGE "WRONG LIST".
        RETURN NO-APPLY.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME LD_cDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_cDate MAIN-WIN
ON LEAVE OF LD_cDate IN FRAME CHILD-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_cValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_cValue MAIN-WIN
ON LEAVE OF LD_cValue IN FRAME CHILD-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date MAIN-WIN
ON LEAVE OF LD_Date IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value MAIN-WIN
ON LEAVE OF LD_Value IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME LI_cValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_cValue MAIN-WIN
ON LEAVE OF LI_cValue IN FRAME CHILD-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LI_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Value MAIN-WIN
ON LEAVE OF LI_Value IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME LL_cValue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_cValue MAIN-WIN
ON VALUE-CHANGED OF LL_cValue IN FRAME CHILD-UPDATE-FRAME /* yes/no */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LL_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Value MAIN-WIN
ON VALUE-CHANGED OF LL_Value IN FRAME MAIN-UPDATE-FRAME /* yes/no */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Delete.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   cb_list:SENSITIVE = FALSE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     APPLY "CHOOSE" TO B_Add.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF GL_Develop THEN DO:
     LL_WORK = /*no and*/ T-ALP.Order:READ-ONLY IN BROWSE MAIN-BRW.
     ASSIGN T-ALP.Order:READ-ONLY IN BROWSE MAIN-BRW  = NOT LL_WORK
            T-STR.Order:READ-ONLY IN BROWSE CHILD-BRW = NOT LL_WORK.
     IF LL_WORK THEN    LL_CHANGES = true.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Open.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
      APPLY "CHOOSE" TO B_Open.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Reports:SENSITIVE = TRUE.
   DEF BUFFER BT-ALP FOR T-ALP.
   DEF VAR LC_DESC AS CHAR NO-UNDO.
   IF GL_DEVELOP AND available t-alp THEN DO:
      ASSIGN MAIN-BRW:TOOLTIP = "KEY: " +  STRING(T-ALP.ParamKey) + " Relate Key: " + STRING(T-ALP.RelatedKey) + " Table Key: " + string(T-ALP.TableKey) + " Table Value: " + T-ALP.KtgValue + " Value: " + T-alp.VarInitial.

   END.
   IF available t-alp and T-ALP.Category = "P" AND T-ALP.TableKey <> 0 THEN DO:
      ASSIGN LC_WORK = T-ALP.KtgValue
             LC_DESC = T-ALP.KtgValue
             t-str.VarDesc:LABEL IN BROWSE CHILD-BRW = T-ALP.VarDesc.
      FIND BT-ALP WHERE BT-alp.PARAMKEY = T-ALP.TableKey NO-LOCK NO-ERROR.
      IF AVAILABLE BT-ALP AND BT-ALP.ProgName <> "" THEN DO:
         RUN VALUE(BT-ALP.ProgName) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, "D", OUTPUT LC_DESC).
      END.
      assign cb_list:visible = true
             /*cb_list:SENSITIVE = TRUE*/
             cb_list:private-data = LC_DESC + "|" + T-ALP.KtgValue
             {incl\IniCombo.i cb_list}
             LC_LstValue = entry(1,T-ALP.KtgValue)
             {incl\SetCombo.i LC_LstValue cb_list}
             cb_list:screen-value = cb_list
             .

   END.
   ELSE DO:
      ASSIGN CB_LIST:VISIBLE = FALSE
             LC_LstValue = ""
             t-str.VarDesc:LABEL IN BROWSE CHILD-BRW = T-ALP.VarDesc WHEN AVAILABLE T-ALP.  
   END.

   {incl\TM-MNVCh.i}
   ASSIGN B_Add:SENSITIVE     = NO 
          B_Edit:SENSITIVE    = NO 
          B_Delete:SENSITIVE  = (GL_Develop AND (AVAILABLE T-ALP AND NOT CAN-FIND(FIRST MAIN-BUFFER WHERE MAIN-BUFFER.TABLEKEY = T-ALP.PARAMKEY)) )
          BN_Search:SENSITIVE = GL_Develop
          Bn_Save:SENSITIVE    = ((GL_Develop OR (ENTRY(3,Bn_Save:PRIVATE-DATA) = "1")) AND  LL_CHANGES)
          Bn_SaveInclude:SENSITIVE    = ((GL_Develop OR (ENTRY(3,Bn_SaveInclude:PRIVATE-DATA) = "1")) AND NOT LL_CHANGES)
          Bn_Refresh:SENSITIVE = ((GL_Develop OR (ENTRY(3,Bn_Save:PRIVATE-DATA) = "1")) AND  LL_CHANGES)
          Bn_Load:SENSITIVE =  (GL_Develop OR not AVAILABLE T-ALP).
   alphelp = "".
   IF AVAILABLE T-ALP THEN DO:
      assign alphelp = T-ALP.VarDesc + (IF GL_develop then " (" + t-alp.varid + ")" else "") + chr(13) +
                       t-alp.ParamUsage.
   END.
   DISPLAY alphelp WITH FRAME MAIN-FRAME.
   RUN DSPL_CHILD. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME t-alp.ParamKey
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL t-alp.ParamKey MAIN-WIN
ON LEAVE OF t-alp.ParamKey IN FRAME MAIN-UPDATE-FRAME /* Key */
DO:
  T-ALP.VarDesc:screen-value = "".
  ASSIGN {&SELF-NAME}.
  
  RUN CHK_VALUE (INPUT-OUTPUT {&SELF-NAME}).
  
  T-ALP.PARAMKEY:SCREEN-VALUE = STRING(T-ALP.PARAMKEY).
  T-ALP.VarDesc:screen-value = (IF AVAILABLE ALPARAMS THEN ALPARAMS.VarDesc ELSE "").
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME TG-can
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-can MAIN-WIN
ON VALUE-CHANGED OF TG-can IN FRAME MAIN-FRAME /* Can Change */
DO:
      {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-DEPL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-DEPL MAIN-WIN
ON VALUE-CHANGED OF TG-DEPL IN FRAME MAIN-FRAME /* Deployment */
DO:
   IF GL_DEVELOP AND AVAILABLE T-ALP AND AVAILABLE T-STR AND T-STR.CATEGORY = "F" AND 
     (T-ALP.TABLEKEY = 0 OR T-STR.KtgValue = ENTRY(1,T-ALP.KtgValue) ) THEN DO:
      ASSIGN {&SELF-NAME}.
      RUN REPL_STR_DEPL.
      LL_CHANGES = true.
   END.
   ELSE DO:
      {incl\NoChgTB.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-hidden
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-hidden MAIN-WIN
ON VALUE-CHANGED OF TG-hidden IN FRAME MAIN-FRAME /* Hidden */
DO:
   IF GL_DEVELOP AND AVAILABLE T-ALP AND AVAILABLE T-STR AND ( NOT T-STR.HIDPAR ) AND
      T-STR.CATEGORY = "F" AND 
     (T-ALP.TABLEKEY = 0 OR T-STR.KtgValue = ENTRY(1,T-ALP.KtgValue) ) THEN DO:
      ASSIGN {&SELF-NAME}.
      RUN REPL_STR_hid.
      LL_CHANGES = true.
   END.
   ELSE DO:
      {incl\NoChgTB.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-mod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-mod MAIN-WIN
ON VALUE-CHANGED OF TG-mod IN FRAME MAIN-FRAME /* Changable */
DO:
   IF GL_DEVELOP AND AVAILABLE T-ALP AND AVAILABLE T-STR AND T-STR.CATEGORY = "F" AND 
     (T-ALP.TABLEKEY = 0 OR T-STR.KtgValue = ENTRY(1,T-ALP.KtgValue) ) THEN DO:
      ASSIGN {&SELF-NAME}.
      RUN REPL_STR_mod.
      LL_CHANGES = true.
   END.
   ELSE DO:
      {incl\NoChgTB.i}
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN CHILD-BRW:NUM-LOCKED-COLUMNS = 1
       LL_CanDoIt = GL_Develop
       T-ALP.Order:READ-ONLY IN BROWSE MAIN-BRW = yes
       T-STR.Order:READ-ONLY IN BROWSE CHILD-BRW = yes.

/*OPEN QUERY MAIN-BRW
 *      FOR EACH TABLES
 *          {&MAIN-WHERE} NO-LOCK.*/


{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{INSUR\PROD\ALPSTR.msc}                     /* MAIN  Table SPECIAL Code - Void file */
{INSUR\PROD\ALPSTR.csc}                     /* CHILD Table SPECIAL Code - Void file */

B_Reports:SENSITIVE = YES.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustcFrame MAIN-WIN 
PROCEDURE AdjustcFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   IF LC_Action <> "Add" THEN 
      LC_WORK = T-STR.VarInitial.
   ELSE
      LC_WORK = "".   
   CASE T-STR.VarType:
        WHEN "Chr" THEN DO:
             DISABLE LI_cValue LD_cValue LL_cValue LD_cDate.
             HIDE    LI_cValue LD_cValue LL_cValue LD_cDate.
             IF T-STR.VarFormat <> "" THEN LC_cValue:format = T-STR.VarFormat.
                                      ELSE LC_cValue:format = LC_Fchr.
             ASSIGN LC_cValue:VISIBLE       = yes
                    LC_cValue               = IF LC_Action = "Add" THEN "" ELSE LC_WORK
                    LC_cValue:SENSITIVE     = NOT (LC_Action = "View" or T-STR.Category = "P")
                    LC_cValue:SCREEN-VALUE  = LC_cValue.
            APPLY "ENTRY" TO LC_cVALUE.
         END.
        WHEN "Int" THEN DO:
             DISABLE LD_cValue LC_cValue LL_cValue LD_cDate.
             HIDE    LD_cValue LC_cValue LL_cValue LD_cDate.
             IF T-STR.VarFormat <> "" THEN LI_cValue:format = T-STR.VarFormat.
                                      ELSE LI_cValue:format = LC_Fint.
             ASSIGN LI_cValue:VISIBLE   = yes
                    LI_cValue           = IF LC_Action = "Add" THEN 0 ELSE INTEGER(LC_WORK)
                    LI_cValue:SENSITIVE = NOT (LC_Action = "View" or T-STR.Category = "P")
                    LI_cValue:SCREEN-VALUE  = LC_WORK.
            APPLY "ENTRY" TO LI_cVALUE.
         END.
        WHEN "Dec" THEN DO:
             DISABLE LI_cValue LC_cValue LL_cValue LD_cDate.
             HIDE    LI_cValue LC_cValue LL_cValue LD_cDate.
             IF T-STR.VarFormat <> "" THEN LD_cValue:format = T-STR.VarFormat.
                                      ELSE LD_cValue:format = LC_Fdec.
             ASSIGN LD_cValue:VISIBLE   = yes
                    LD_cValue           = IF LC_Action = "Add" THEN 0 ELSE DECIMAL(LC_WORK)
                    LD_cValue:SENSITIVE = NOT (LC_Action = "View" or T-STR.Category = "P")
                    LD_cValue:SCREEN-VALUE  = LC_Work.
            APPLY "ENTRY" TO LD_cVALUE.
         END.
        WHEN "Dat" THEN DO:
             DISABLE LI_cValue LC_cValue LL_cValue LD_cValue.
             HIDE    LI_cValue LC_cValue LL_cValue LD_cValue.
             IF T-STR.VarFormat <> "" THEN LD_cDate:format = T-STR.VarFormat.
                                      ELSE LD_cDate:format = LC_Fdat.
             ASSIGN LD_cDate:VISIBLE   = yes
                    LD_cDate           = IF LC_Action = "Add" THEN ? ELSE DATE(LC_WORK)
                    LD_cDate:SENSITIVE = NOT (LC_Action = "View" or T-STR.Category = "P")
                    LD_cDate:SCREEN-VALUE  = STRING(LD_cDate,"99/99/9999").
            APPLY "ENTRY" TO LD_cDATE.
         END.
        WHEN "Log" THEN DO:
             DISABLE LI_cValue LC_cValue LD_cValue LD_cDate.
             HIDE    LI_cValue LC_cValue LD_cValue LD_cDate.
             ASSIGN LL_cValue:VISIBLE   = yes
                    LL_cValue           = (IF LC_WORK = "yes" THEN yes ELSE no)
                    LL_cValue:SENSITIVE = NOT (LC_Action = "View" or T-STR.Category = "P")
                    LL_cValue:SCREEN-VALUE  = STRING(LL_cValue,"yes/no").
            APPLY "ENTRY" TO LL_cVALUE.
         END.
   END CASE.
END.  

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustFrame MAIN-WIN 
PROCEDURE AdjustFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF LC_Action <> "Add" THEN 
      LC_WORK = t-alp.VarInitial.
   ELSE
      LC_WORK = "".   
   CASE T-ALP.VarType:
        WHEN "Chr" THEN DO:
             DISABLE LI_Value LD_Value LL_Value LD_Date.
             HIDE    LI_Value LD_Value LL_Value LD_Date.
             IF t-alp.VarFormat <> "" THEN LC_Value:format = t-alp.VarFormat.
                                      ELSE LC_Value:format = LC_Fchr.
             ASSIGN LC_Value:VISIBLE       = yes
                    LC_Value               = IF LC_Action = "Add" THEN "" ELSE LC_WORK
                    LC_Value:SENSITIVE     = NOT (LC_Action = "View" or t-alp.Category = "P")
                    LC_Value:SCREEN-VALUE  = LC_Value.
            APPLY "ENTRY" TO LC_VALUE.
         END.
        WHEN "Int" THEN DO:
             DISABLE LD_Value LC_Value LL_Value LD_Date.
             HIDE   LD_Value LC_Value LL_Value LD_Date.
             IF t-alp.VarFormat <> "" THEN LI_Value:format = t-alp.VarFormat.
                                         ELSE LI_Value:format = LC_Fint.
             ASSIGN LI_Value:VISIBLE   = yes
                    LI_Value           = IF LC_Action = "Add" THEN 0 ELSE INTEGER(LC_WORK)
                    LI_Value:SENSITIVE = NOT (LC_Action = "View" or t-alp.Category = "P")
                    LI_Value:SCREEN-VALUE  = LC_WORK.
            APPLY "ENTRY" TO LI_VALUE.
         END.
        WHEN "Dec" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Date.
             HIDE    LI_Value LC_Value LL_Value LD_Date.
             IF t-alp.VarFormat <> "" THEN LD_Value:format = t-alp.VarFormat.
                                         ELSE LD_Value:format = LC_Fdec.
             ASSIGN LD_Value:VISIBLE   = yes
                    LD_Value           = IF LC_Action = "Add" THEN 0 ELSE DECIMAL(LC_WORK)
                    LD_Value:SENSITIVE = NOT (LC_Action = "View" or t-alp.Category = "P")
                    LD_Value:SCREEN-VALUE  = LC_Work.
            APPLY "ENTRY" TO LD_VALUE.
         END.
        WHEN "Dat" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Value.
             HIDE    LI_Value LC_Value LL_Value LD_Value.
             IF t-alp.VarFormat <> "" THEN LD_Date:format = t-alp.VarFormat.
                                         ELSE LD_Date:format = LC_Fdat.
             ASSIGN LD_Date:VISIBLE   = yes
                    LD_Date           = IF LC_Action = "Add" THEN ? ELSE DATE(LC_WORK)
                    LD_Date:SENSITIVE = NOT (LC_Action = "View" or t-alp.Category = "P")
                    LD_Date:SCREEN-VALUE  = STRING(LD_Date,"99/99/9999").
            APPLY "ENTRY" TO LD_DATE.
         END.
        WHEN "Log" THEN DO:
             DISABLE LI_Value LC_Value LD_Value LD_Date.
             HIDE    LI_Value LC_Value LD_Value LD_Date.
             ASSIGN LL_Value:VISIBLE   = yes
                    LL_Value           = (IF LC_WORK = "yes" THEN yes ELSE no)
                    LL_Value:SENSITIVE = NOT (LC_Action = "View" or t-alp.Category = "P")
                    LL_Value:SCREEN-VALUE  = STRING(LL_Value,"yes/no").
            APPLY "ENTRY" TO LL_VALUE.
         END.
   END CASE.
END.  

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CHK_VALUE MAIN-WIN 
PROCEDURE CHK_VALUE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  DEF INPUT-OUTPUT PARAMETER LI_KEY AS INT NO-UNDO.
  FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PARAMKEY = LI_KEY NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER THEN ASSIGN LI_KEY = 0.
  ELSE DO:
     FIND ALPARAMS WHERE ALPARAMS.PARAMKEY = LI_KEY NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ALPARAMS OR ALPARAMS.Category = "F" THEN LI_KEY = 0.
     ELSE IF ALPARAMS.Category = "P" AND ALPARAMS.TableKey <> 0 THEN DO:
             FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PARAMKEY = ALPARAMS.TableKey NO-LOCK NO-ERROR.
             IF NOT AVAILABLE MAIN-BUFFER or MAIN-BUFFER.VarInitial = "" THEN ASSIGN LI_KEY = 0.
          END.
  END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE creat_alp MAIN-WIN 
PROCEDURE creat_alp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_KEY AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   DO TRANSACTION:
      CREATE T-ALP.
      ASSIGN T-ALP.PARAMKEY = PI_KEY.
      RUN MAIN-AFTER-ADD.
      IF RETURN-VALUE = "ERROR" THEN UNDO, RETURN "".
      RELEASE T-ALP.
   END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DSPL_CHILD MAIN-WIN 
PROCEDURE DSPL_CHILD :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_cbLABEL    AS CHAR NO-UNDO.
DEF VAR LC_cbVALUE    AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN strhelp   = ""
          TG-DEPL   = NO
          TG-mod    = NO
          TG-HIDDEN = NO.
   IF AVAILABLE T-str THEN DO:
      LC_WORK = "".
      IF t-str.VarType = "Chr" THEN DO:
         LC_cbLABEL = DQ-LOOKUP ("CB-LABELS",     T-STR.LabelsList, "",   ":;").
         IF LC_cbLABEL <> "" THEN DO:
            LC_cbVALUE = DQ-LOOKUP ("VALUES",        T-STR.Valueslist, "",   ":;").
            LI_WORK = LOOKUP(t-str.VarInitial,LC_cbVALUE).
            IF LI_WORK > 0 THEN LC_WORK = " = " + ENTRY(LI_WORK,LC_cbLABEL).
         END.
      END.
      assign STRhelp = T-ALP.VarDesc + (IF GL_develop then " (" + t-alp.varid + ")" else "") + chr(13) +
                       T-STR.VarDesc + (IF GL_develop then " (" + t-STR.varid + ")" + LC_WORK else "") + chr(13) +
                       T-STR.ParamUsage.
      IF t-str.ValuesList = "DEFINED" AND t-str.VarInitial <> "" AND GL_DEVELOP THEN DO:
         STRhelp = STRhelp + chr(13) + t-str.VarInitial.
      END.
      assign TG-DEPL   = t-str.DeplParam
             TG-mod    = t-str.changParam
             TG-HIDDEN = T-STR.VARHIDDEN.
   END.
   TG-DEPL:screen-value = string(TG-DEPL).
   TG-mod:screen-value = string(TG-mod).
   TG-HIDDEN:screen-value = string(TG-HIDDEN).
   DISPLAY STRhelp.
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
  DISPLAY F_STR TG-DEPL TG-mod LC_GoTo TG-hidden TG-can alpHelp strHelp 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete BN_Search Bn_SaveInclude Bn_Load 
         Bn_Refresh Bn_Save B_ORDER B_Reports B_HELP Btn_Done Bn_reorder 
         Btn_Discount TG-DEPL TG-mod LC_GoTo TG-hidden MAIN-BRW CHILD-BRW 
         alpHelp strHelp 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE t-alp THEN 
    DISPLAY t-alp.ParamKey t-alp.VarID t-alp.VarDesc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE t-alp.ParamKey B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN RECT-1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY lc_kvalue 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE t-alp THEN 
    DISPLAY t-alp.ParamKey t-alp.VarID t-alp.VarDesc 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE t-str THEN 
    DISPLAY t-str.VarID t-str.ParamKey t-str.VarDesc 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE t-str.ParamKey B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child 
         BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL_TEMP MAIN-WIN 
PROCEDURE FILL_TEMP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pProd AS CHAR NO-UNDO.
DEF INPUT PARAMETER iStr  AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   DEF BUFFER B-alparams FOR alparams.
   DEF VAR LI_I AS INT NO-UNDO.
   APPLY "ENTRY" TO MAIN-BRW.
   FOR EACH T-ALP:
       DELETE T-ALP.
   END.
   FOR EACH T-STR:
       DELETE T-STR.
   END.
   FOR EACH T-ALPSTR WHERE T-ALPSTR.Product = pProd
                     AND T-ALPSTR.Str_no  = iStr NO-LOCK,
       EACH ALPARAMS WHERE ALPARAMS.ParamKey = T-ALPSTR.ParamKey NO-LOCK:

       IF T-ALPSTR.TABLEKey = 0 THEN DO:
          CASE ALPARAMS.CATEGORY:
                WHEN "P" THEN DO:
                   FIND FIRST T-ALP WHERE T-ALP.ParamKey = ALPARAMS.ParamKey NO-ERROR.
                   IF NOT AVAILABLE T-ALP THEN DO:
                      CREATE T-ALP.
                      BUFFER-COPY ALPARAMS TO T-ALP
                                 ASSIGN T-ALP.KtgValue   = ""
                                        T-alp.VarInitial = "".
                   END.
                   T-ALP.ORDER       = T-ALPSTR.ORDER.
                   T-ALP.DEPLPARAM   = T-ALPSTR.DEPLPARAM.
                   T-ALP.CHANGPARAM  = T-ALPSTR.CHANGPARAM.
                END.
                WHEN "F" THEN DO:
                   FIND FIRST T-ALP WHERE T-ALP.ParamKey = ALPARAMS.RelatedKey NO-ERROR.
                   IF NOT AVAILABLE T-ALP THEN DO:
                   END.
                   CREATE T-STR.
                   BUFFER-COPY ALPARAMS TO T-STR
                              ASSIGN T-STR.KtgValue   = ""
                                     t-STR.VarInitial = T-ALPSTR.VarValue
                                     T-STR.ORDER      = T-ALPSTR.ORDER
                                     T-STR.DEPLPARAM  = T-ALPSTR.DEPLPARAM
                                     T-STR.CHANGPARAM = T-ALPSTR.CHANGPARAM
                                     T-STR.VARHIDDEN  = (ALPARAMS.VARHIDDEN OR T-ALPSTR.VARHIDDEN)
                                     T-STR.HIDPAR     = ALPARAMS.VARHIDDEN.
                
                END.
                OTHERWISE DO:
                   CREATE T-ALP.
                   BUFFER-COPY ALPARAMS TO T-ALP
                              ASSIGN t-alp.VarInitial = T-ALPSTR.VarValue
                                     T-ALP.ORDER      = T-ALPSTR.ORDER
                                     T-ALP.DEPLPARAM  = T-ALPSTR.DEPLPARAM
                                     T-ALP.CHANGPARAM  = T-ALPSTR.CHANGPARAM.
                   IF INDEX("TE",ALPARAMS.CATEGORY) > 0 THEN DO:
                      IF T-ALP.ProgName <> "" THEN DO:
                         LC_WORK = t-alp.VarInitial.
                         RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_WORK, pProd, iStr, "D", OUTPUT LC_DESC).
                      END.
                      ELSE LC_DESC = t-alp.VarInitial.
                      DO LI_I = 1 TO NUM-ENTRIES(t-alp.VarInitial):
                         CREATE T-STR.
                         BUFFER-COPY ALPARAMS TO T-STR
                                    ASSIGN T-STR.RELATEDKEY = ALPARAMS.ParamKey
                                           T-STR.VarDesc    = ENTRY(LI_I,LC_DESC)
                                           T-STR.KtgValue   = ""
                                           T-STR.VarInitial = ENTRY(LI_I,t-alp.VarInitial)
                                           T-STR.ORDER      = T-ALPSTR.ORDER
                                           T-STR.DEPLPARAM  = T-ALPSTR.DEPLPARAM
                                           T-STR.CHANGPARAM = T-ALPSTR.CHANGPARAM
                                           T-STR.VARHIDDEN  = (ALPARAMS.VARHIDDEN OR T-ALPSTR.VARHIDDEN)
                                           T-STR.HIDPAR     = ALPARAMS.VARHIDDEN.
                      END.
                   END.
                END.
          END.
       END.
       ELSE DO:
          FIND FIRST T-ALP WHERE T-ALP.ParamKey = ALPARAMS.RelatedKey NO-ERROR.
          IF NOT AVAILABLE T-ALP THEN DO:
             find b-alparams WHERE b-alparams.ParamKey = ALPARAMS.RelatedKey NO-LOCK NO-ERROR.
             CREATE T-ALP.
             BUFFER-COPY B-ALPARAMS TO T-ALP
                        ASSIGN T-ALP.KtgValue   = T-ALPSTR.TABLEValue
                               t-alp.VarInitial = "".
          END.
          else do:
              if lookup(T-ALPSTR.TABLEValue,T-ALP.KtgValue) = 0 then
                 T-ALP.KtgValue = (IF T-ALP.KtgValue <> "" THEN T-ALP.KtgValue + "," ELSE "") + T-ALPSTR.TABLEValue.
                 
          end.
          CREATE T-STR.
          BUFFER-COPY ALPARAMS TO T-STR
                     ASSIGN T-STR.KtgValue   = T-ALPSTR.TABLEValue
                            T-STR.VarInitial = T-ALPSTR.VarValue
                            T-STR.ORDER      = T-ALPSTR.ORDER
                            T-STR.DEPLPARAM  = T-ALPSTR.DEPLPARAM
                            T-STR.CHANGPARAM = T-ALPSTR.CHANGPARAM
                            T-STR.VARHIDDEN  = (ALPARAMS.VARHIDDEN OR T-ALPSTR.VARHIDDEN)
                            T-STR.HIDPAR     = ALPARAMS.VARHIDDEN.
       END.
   END.
   /****NEW****/
   FOR EACH T-ALP WHERE T-alp.CATEGORY = "P" NO-LOCK:
        DO LI_I = 1 TO MAX(1,NUM-ENTRIES(T-ALP.KtgValue)):
           FOR EACH B-alparams WHERE B-alparams.RelatedKey = T-ALP.PARAMKEY NO-LOCK:
               FIND T-STR WHERE T-STR.RelatedKey = B-alparams.RelatedKey
                            AND T-STR.KtgValue   = ENTRY(LI_I,T-ALP.KtgValue)
                            AND T-STR.PARAMKEY   = B-alparams.PARAMKEY
                          NO-LOCK NO-ERROR.
               IF NOT AVAILABLE T-STR THEN DO:
                  CREATE T-STR.
                  BUFFER-COPY B-alparams TO T-STR
                            ASSIGN T-STR.KtgValue = ENTRY(LI_I,T-ALP.KtgValue).
                  RELEASE T-STR.
               END.
           END.
        END.
   END.
   /*
   IF pProd <> PC_PROD OR iStr <> PI_str  THEN DO:
      /*********ONLY FIRST ENTRY OF RELATED KEY ***/
      FOR EACH T-ALP WHERE T-alp.CATEGORY = "P":
          IF NUM-ENTRIES(T-ALP.KtgValue) > 1 THEN DO:
             DO LI_I = 2 TO NUM-ENTRIES(T-ALP.KtgValue):
                FOR EACH B-alparams WHERE B-alparams.RelatedKey = T-ALP.PARAMKEY NO-LOCK:
                    FIND T-STR WHERE T-STR.RelatedKey = B-alparams.RelatedKey
                                 AND T-STR.KtgValue   = ENTRY(LI_I,T-ALP.KtgValue)
                                 AND T-STR.PARAMKEY   = B-alparams.PARAMKEY EXCLUSIVE NO-WAIT NO-ERROR.
                    IF AVAILABLE T-STR THEN DO:
                       DELETE T-STR.
                    END.
                END.
             END.
             T-ALP.KtgValue = ENTRY(1,T-ALP.KtgValue).
          END.
      END.
      FOR EACH T-ALP WHERE T-alp.CATEGORY = "T":
          IF NUM-ENTRIES(t-alp.VarInitial) > 1 THEN DO:
             DO LI_I = 2 TO NUM-ENTRIES(t-alp.VarInitial):
                FIND T-STR WHERE T-STR.RelatedKey = T-ALP.PARAMKEY
                             AND T-STR.KtgValue   = ""
                             AND T-STR.PARAMKEY   = T-ALP.PARAMKEY
                             AND T-STR.VarInitial = ENTRY(LI_I,t-alp.VarInitial)
                           EXCLUSIVE NO-WAIT NO-ERROR.
                IF AVAILABLE T-STR THEN DO:
                   DELETE T-STR.
                END.
             END.
             t-alp.VarInitial = ENTRY(1,t-alp.VarInitial).
          END.
      END.      
      FOR EACH T-ALP WHERE T-alp.CATEGORY = "E":
          IF NUM-ENTRIES(t-alp.VarInitial) > 0 THEN DO:
             DO LI_I = 1 TO NUM-ENTRIES(t-alp.VarInitial):
                FIND T-STR WHERE T-STR.RelatedKey = T-ALP.PARAMKEY
                             AND T-STR.KtgValue   = ""
                             AND T-STR.PARAMKEY   = T-ALP.PARAMKEY
                             AND T-STR.VarInitial = ENTRY(LI_I,t-alp.VarInitial)
                           EXCLUSIVE NO-WAIT NO-ERROR.
                IF AVAILABLE T-STR THEN DO:
                   DELETE T-STR.
                END.
             END.
             t-alp.VarInitial = "".
          END.
      END.      
   END.
   */
   run open_query.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET_ST_FILE MAIN-WIN 
PROCEDURE GET_ST_FILE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER pProd AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER iStr  AS INT  NO-UNDO.

DEF VAR LC_file    AS CHAR NO-UNDO.
DEF VAR DirName    AS CHAR NO-UNDO.
DEF VAR OK_Pressed AS LOG  NO-UNDO.
DEF VAR LC_EXT  AS CHAR NO-UNDO.
DEF VAR LC_file1   AS CHAR NO-UNDO.
DEF VAR LC_file2   AS CHAR NO-UNDO.
DEF BUFFER B-PRODFUND FOR PRODFUND.
DEF BUFFER B-PRFIPROF FOR PRFIPROF.

ASSIGN LC_EXT    = "*.d"
       DirName   = GC_DIR
       LC_file  = DirName + LC_EXT
       LC_file1  = DirName + LC_EXT
       LC_file2  = DirName + LC_EXT.

   SYSTEM-DIALOG GET-FILE LC_file
                 TITLE "Choose File for the Strategy"
                 FILTERS "Data File   (*.d)"  LC_EXT,
                         "All  File   (*.*)"  "*.*" 
                 INITIAL-FILTER 1
                 INITIAL-DIR DirName
                 RETURN-TO-START-DIR
                 MUST-EXIST
                 USE-FILENAME
                 UPDATE OK_Pressed
                 IN WINDOW ACTIVE-WINDOW.
                 
   IF not OK_Pressed THEN return "NOT SELECTED".
   
   SYSTEM-DIALOG GET-FILE LC_file1
                 TITLE "Choose File for the FUND Strategy"
                 FILTERS "Data File   (*.d)"  LC_EXT,
                         "All  File   (*.*)"  "*.*" 
                 INITIAL-FILTER 1
                 INITIAL-DIR DirName
                 RETURN-TO-START-DIR
                 MUST-EXIST
                 USE-FILENAME
                 UPDATE OK_Pressed
                 IN WINDOW ACTIVE-WINDOW.
   IF not OK_Pressed THEN LC_FILE1 = "".
   
   SYSTEM-DIALOG GET-FILE LC_file2
                 TITLE "Choose File for the PROFILE FUND Strategy"
                 FILTERS "Data File   (*.d)"  LC_EXT,
                         "All  File   (*.*)"  "*.*" 
                 INITIAL-FILTER 1
                 INITIAL-DIR DirName
                 RETURN-TO-START-DIR
                 MUST-EXIST
                 USE-FILENAME
                 UPDATE OK_Pressed
                 IN WINDOW ACTIVE-WINDOW.
   IF not OK_Pressed THEN LC_FILE2 = "".

   FOR EACH T-ALPSTR:
       DELETE T-ALPSTR.
   END.
   INPUT STREAM d-stream FROM VALUE(LC_file).
   REPEAT:
       CREATE T-ALPSTR.
       IMPORT STREAM d-stream T-ALPSTR NO-ERROR.
       RELEASE T-ALPSTR.
   END.
   INPUT STREAM d-stream CLOSE.
   FOR EACH T-ALPSTR WHERE T-ALPSTR.Product = "":
       DELETE T-ALPSTR.
   END.
   IF LC_FILE1 <> "" THEN DO:
       FOR EACH T-PRODFUND:
           DELETE T-PRODFUND.
       END.
       FOR EACH B-PRODFUND WHERE B-PRODFUND.PRODUCT = PC_PROD
                             AND B-PRODFUND.Str_No  = PI_str EXCLUSIVE:
           DELETE B-PRODFUND.
       END.
       INPUT STREAM d-stream FROM VALUE(LC_file1).
       REPEAT:
           CREATE T-PRODFUND.
           IMPORT STREAM d-stream T-PRODFUND.
           CREATE B-PRODFUND.
           BUFFER-COPY T-PRODFUND TO B-PRODFUND
                ASSIGN B-PRODFUND.PRODUCT = PC_PROD
                       B-PRODFUND.Str_No  = PI_str.
           RELEASE B-PRODFUND.
       END.
       INPUT STREAM d-stream CLOSE.
       FOR EACH B-PRODFUND WHERE B-PRODFUND.PRODUCT = PC_PROD
                             AND B-PRODFUND.Str_No  = PI_str
                             AND B-PRODFUND.FUNDCODE = "":
           DELETE B-PRODFUND.
       END.
   END.
   IF LC_FILE2 <> "" THEN DO:
       FOR EACH T-PRFIPROF:
           DELETE T-PRFIPROF.
       END.
       FOR EACH B-PRFIPROF WHERE B-PRFIPROF.PRODUCT = PC_PROD
                             AND B-PRFIPROF.Str_No  = PI_str EXCLUSIVE:
           DELETE B-PRFIPROF.
       END.
       INPUT STREAM d-stream FROM VALUE(LC_file2).
       REPEAT:
           CREATE T-PRFIPROF.
           IMPORT STREAM d-stream T-PRFIPROF.
           CREATE B-PRFIPROF.
           BUFFER-COPY T-PRFIPROF TO B-PRFIPROF
                ASSIGN B-PRFIPROF.PRODUCT = PC_PROD
                       B-PRFIPROF.Str_No  = PI_str.
           RELEASE B-PRFIPROF.
       END.
       INPUT STREAM d-stream CLOSE.
       FOR EACH B-PRFIPROF WHERE B-PRFIPROF.PRODUCT = PC_PROD
                             AND B-PRFIPROF.Str_No  = PI_str
                             AND B-PRFIPROF.ProfileNo = 0:
           DELETE B-PRFIPROF.
       END.
   END.
   FIND FIRST T-ALPSTR NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-ALPSTR OR T-ALPSTR.Product = "" THEN RETURN "ERROR". 
   ASSIGN pProd = T-ALPSTR.Product
          iStr  = T-ALPSTR.Str_no.
   RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LOADSTR MAIN-WIN 
PROCEDURE LOADSTR :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pProd AS CHAR NO-UNDO.
DEF INPUT PARAMETER iStr  AS INT  NO-UNDO.
DEF BUFFER B-PRODFUND FOR PRODFUND.
DEF BUFFER B-PRFIPROF FOR PRFIPROF.
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-ALPSTR:
       DELETE T-ALPSTR.
   END.
   FOR EACH ALPSTR WHERE ALPSTR.Product = pProd
                     AND ALPSTR.Str_no  = iStr NO-LOCK:
       CREATE T-ALPSTR.
       BUFFER-COPY ALPSTR TO T-ALPSTR.
   END.
   
   IF pProd <> PC_PROD OR iStr <> PI_str THEN DO:   
       FOR EACH B-PRODFUND WHERE B-PRODFUND.PRODUCT = PC_PROD
                             AND B-PRODFUND.Str_No  = PI_str EXCLUSIVE:
           DELETE B-PRODFUND.
       END.
       FOR EACH PRODFUND WHERE PRODFUND.PRODUCT = pProd
                           AND PRODFUND.Str_No  = iStr NO-LOCK:
           CREATE B-PRODFUND.
           BUFFER-COPY PRODFUND TO B-PRODFUND
                       ASSIGN B-PRODFUND.PRODUCT = PC_PROD
                              B-PRODFUND.Str_No  = PI_str.
       END.
       FOR EACH B-PRFIPROF WHERE B-PRFIPROF.Product = PC_Prod
                             AND B-PRFIPROF.Str_No = PI_Str EXCLUSIVE:
           DELETE B-PRFIPROF.
       END.
       FOR EACH PRFIPROF WHERE PRFIPROF.PRODUCT = pProd
                           AND PRFIPROF.Str_No  = iStr NO-LOCK:
           CREATE B-PRFIPROF.
           BUFFER-COPY PRFIPROF TO B-PRFIPROF
                       ASSIGN B-PRFIPROF.PRODUCT = PC_PROD
                              B-PRFIPROF.Str_No  = PI_str.
       END.
   END.
   
END.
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
DO WITH FRAME CHILD-UPDATE-FRAME:
        assign LC_WORK = t-str.VarInitial.
        CASE t-str.VarType:
             WHEN "Chr" THEN DO:
                  ASSIGN LC_cValue  = LC_WORK.
                  LC_cbLABEL = DQ-LOOKUP ("CB-LABELS",        T-STR.LabelsList, "",   ":;").
                  
                  IF LC_cbLABEL <> "" THEN DO:
                     LC_cbVALUE = DQ-LOOKUP ("VALUES",        T-STR.Valueslist, "",   ":;").
                     RUN UTIL\InpCombo.w(t-str.vardesc,"Select " + t-str.vardesc,
                                         LC_cbLABEL + "|" + LC_cbVALUE,
                                         T-STR.ParamUsage, INPUT-OUTPUT LC_CVALUE, INPUT-OUTPUT LL_CANCEL).
                  END.
                  ELSE DO:
                     RUN UTIL\InpChar.w(t-str.vardesc,"Select " + t-str.vardesc,
                                         T-STR.VarFormat ,
                                         T-STR.ParamUsage, INPUT-OUTPUT LC_CVALUE, INPUT-OUTPUT LL_CANCEL).
                  END.
                  LC_RET = LC_CVALUE.
              END.
             WHEN "Int" THEN DO:
                  ASSIGN LI_cValue  = INTEGER(LC_WORK).
                  RUN UTIL\InpInt.w(t-str.vardesc,"Select " + t-str.vardesc,
                                      T-STR.VarFormat ,
                                      T-STR.ParamUsage, INPUT-OUTPUT Li_CVALUE).
                  LL_CANCEL = no.
                  LC_RET = string(Li_CVALUE).
              END.
             WHEN "Dec" THEN DO:
                  ASSIGN LD_cValue  = DECIMAL(LC_WORK).
                  RUN UTIL\Inpdec.w(t-str.vardesc,"Select " + t-str.vardesc,
                                      T-STR.VarFormat ,
                                      T-STR.ParamUsage, INPUT-OUTPUT LD_CVALUE).
                  LL_CANCEL = no.
                  LC_RET = STRING(LD_CVALUE).
             END.
             WHEN "Dat" THEN DO:
                  ASSIGN LD_cDate   = DATE(LC_WORK).
                  RUN UTIL\Inpdate.w(t-str.vardesc,"Select " + t-str.vardesc,
                                      T-STR.VarFormat ,
                                      T-STR.ParamUsage, INPUT-OUTPUT LD_cDate).
                  LL_CANCEL = no.
                  LC_RET = string(Ld_Cdate).
              END.
             WHEN "Log" THEN DO:
                  ASSIGN LL_cValue  = (LC_WORK = "yes").
                  RUN UTIL\Inplog.w(t-str.vardesc,"Select " + t-str.vardesc,
                                      T-STR.VarFormat ,
                                      T-STR.ParamUsage, INPUT-OUTPUT LL_cValue).
                  LL_CANCEL = no.
                  LC_RET = string(Ll_CVALUE).
              END.
        END CASE.
        IF RETURN-VALUE <> "ERROR" AND NOT LL_CANCEL AND lc_ret <> t-STR.VarInitial THEN DO:
            RUN REPL_T_STR(lc_ret).
        END.
        ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
        IF LC_FOCUS = "M" THEN DO:
           APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
           MAIN-BRW:REFRESH().
        END.
        ELSE DO:
           APPLY "ENTRY" TO CHILD-BRW IN FRAME MAIN-FRAME.
           CHILD-BRW:REFRESH().
        END.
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

    CASE PC_ACT:
        WHEN "VIEW" THEN DO:
           IF index("E",T-ALP.CATEGORY) > 0 AND T-ALP.ProgName <> "" THEN DO:
              ASSIGN MAIN-WIN:VISIBLE = no.
              ASSIGN LC_WORK = t-alp.VarInitial. 
              RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, "V", OUTPUT LC_DESC).
              ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
                     MAIN-WIN:VISIBLE = yes.
              APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
           END.
           IF AVAILABLE T-STR AND index("F",T-STR.CATEGORY) > 0 AND T-STR.ProgName <> "" THEN DO:
             ASSIGN LC_PROG = (IF LC_FOCUS = "M" THEN T-ALP.PROGNAME ELSE T-STR.PROGNAME).
             ASSIGN LC_WORK = (IF LC_FOCUS = "M" THEN "" ELSE T-STR.VarInitial).
             RUN VALUE(LC_PROG) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, LC_LstValue, "V").
             ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
           END.
        END.
        WHEN "ADD" THEN DO:
           IF index("TE",T-ALP.CATEGORY) > 0 AND T-ALP.ProgName <> "" THEN DO:
              ASSIGN MAIN-WIN:VISIBLE = no.
              ASSIGN lc_ret = ""
                     LC_WORK = "". 
              RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, "U", OUTPUT LC_DESC).
              IF RETURN-VALUE <> "error" THEN DO:
                 IF T-ALP.CATEGORY = "T" THEN DO:
                     ASSIGN lc_ret = t-alp.VarInitial.
                     DO LI_WORK = 1 TO NUM-ENTRIES(LC_WORK):
                        IF LOOKUP(ENTRY(LI_WORK,LC_WORK),LC_RET) = 0 THEN
                           LC_RET = LC_RET + "," + ENTRY(LI_WORK,LC_WORK).
                     END.
                     IF SUBSTR(LC_RET,1,1) = "," THEN LC_RET = SUBSTR(LC_RET,2).
                 END.
                 ELSE ASSIGN lc_ret = LC_work.
                 RUN UTIL\_sortstr.p(INPUT-OUTPUT LC_RET,",").
                 RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_RET, PC_PROD, PI_STR, "D", OUTPUT LC_DESC).
                 IF lc_ret <> t-alp.VarInitial THEN DO:
                    RUN REPL_T_ALP(lc_ret).
                 END.
              END.
              ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
                     MAIN-WIN:VISIBLE = yes.
              APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
           END.
        END.
        OTHERWISE DO:
            /*ASSIGN MAIN-WIN:VISIBLE = no.*/
             ASSIGN LC_PROG = (IF LC_FOCUS = "M" THEN T-ALP.PROGNAME ELSE T-STR.PROGNAME).
             ASSIGN lc_ret = ""
                    LC_WORK = (IF LC_FOCUS = "M" THEN "" ELSE T-STR.VarInitial).
             RUN VALUE(LC_PROG) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, LC_LstValue, "U").
             LC_RET = LC_WORK.
             IF RETURN-VALUE <> "ERROR" AND lc_ret <> t-STR.VarInitial THEN DO:
                 RUN REPL_T_STR(lc_ret).
             END.
             ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
                    /*MAIN-WIN:VISIBLE = yes.*/
             IF LC_FOCUS = "M" THEN DO:
                APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
                MAIN-BRW:REFRESH().
             END.
             ELSE DO:
                APPLY "ENTRY" TO CHILD-BRW IN FRAME MAIN-FRAME.
                CHILD-BRW:REFRESH().
             END.
        END.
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
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
 &UNDEFINE CHILD-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ORDER_TABLE MAIN-WIN 
PROCEDURE ORDER_TABLE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER BT-ALP FOR T-ALP.
DEF VAR LI_RKEY AS INT NO-UNDO.
/*
FOR EACH T-ALP:
    IF T-ALP.RELATEDKEY <> 0 THEN DO:
       LI_RKEY = T-ALP.RELATEDKEY.
       
       REPEAT:
          FIND BT-ALP WHERE BT-ALP.ParamKey = LI_RKEY NO-LOCK.
          IF 
       END.   
    END.
END.
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE printparam MAIN-WIN 
PROCEDURE printparam :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LI_RELKEY AS INT  NO-UNDO.
DEF VAR LC_RELVAL AS CHAR NO-UNDO.
DEF BUFFER B-alparams FOR alparams.
DEF VAR LC_Value        AS CHAR NO-UNDO.
DEF VAR LI_Value        AS INT  NO-UNDO.
DEF VAR LD_Value        AS DEC  NO-UNDO.
DEF VAR LD_Date         AS DATE NO-UNDO.
DEF VAR LL_Value        AS LOG  NO-UNDO.
DEF VAR LC_LValue      AS CHAR NO-UNDO.
DEF VAR LC_VarValue     AS CHAR   NO-UNDO.
DEF VAR LC_DISP         AS CHAR  NO-UNDO.
DEF VAR LC_DLM          AS CHAR INIT "^" NO-UNDO.
DEF VAR LC_HDR          AS CHAR  NO-UNDO.
DEF VAR LC_FTR          AS CHAR  NO-UNDO.
DEF VAR LC_CURREC       AS CHAR  NO-UNDO.
DEF VAR LC_PRODREC      AS CHAR  NO-UNDO.
DEF VAR LC_PRDREC       AS CHAR  NO-UNDO.
DEF VAR LC_DELREC      AS CHAR  NO-UNDO.
DEF VAR LL_WORK         AS LOG  NO-UNDO.
DEF VAR LC_FILENAME     AS CHAR NO-UNDO.
DEF VAR li_i            AS INT NO-UNDO.
DEF VAR LC_cur          AS CHAR NO-UNDO.
DEF VAR LC_curdes       AS CHAR NO-UNDO.
DEF VAR LC_hidden       AS CHAR NO-UNDO.
DEF VAR LC_depl         AS CHAR NO-UNDO.
DEF VAR LC_CHANG        AS CHAR NO-UNDO.

DEF BUFFER BT-ALP FOR T-ALP.
DEF VAR LC_DESC AS CHAR NO-UNDO.
DEF VAR n AS INT NO-UNDO.
DEF VAR LC_expfile AS CHAR NO-UNDO.

RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_expfile).
IF RETURN-VALUE <> "" THEN LC_expfile = "c:\tmp".
ASSIGN LC_expfile = LC_expfile + "\doc\StrParam.TXT".
output to value(LC_expfile).

PUT UNFORMATTED gc_coname SKIP (2).
PUT UNFORMATTED F_STR + " Parameters" AT 40 SKIP(3).

FOR EACH t-alp WHERE T-ALP.VarHidden = NO OR GL_Develop 
                NO-LOCK BREAK BY t-alp.Order:
    lc_hdr = fill("  ", num-entries(T-Alp.order,".")) + t-alp.Order + " - " +  T-Alp.VarDesc.
    PUT UNFORMATTED LC_hdr SKIP .
    
     IF T-ALP.Category = "P" AND T-ALP.TableKey <> 0 THEN DO:
         FIND BT-ALP WHERE BT-alp.PARAMKEY = T-ALP.TableKey NO-LOCK NO-ERROR.
         IF AVAILABLE BT-ALP AND BT-ALP.ProgName <> "" THEN DO:
             LC_work = T-ALP.KtgValue.
             RUN VALUE(BT-ALP.ProgName) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, "D", OUTPUT LC_DESC).
         END.
     END.
     ELSE DO:
          LC_DESC = "".
     END.
     DO LI_I = 1 TO MAX(1,NUM-ENTRIES(T-ALP.KtgValue)):
        IF LC_desc <> "" THEN DO:
            LC_cur = "* " + ENTRY(LI_I,LC_DESC).
            PUT UNFORMATTED LC_cur AT 10 SKIP .
        END.
        FOR EACH t-str WHERE T-STR.RelatedKey = T-ALP.PARAMKEY AND 
                             T-STR.KtgValue = ENTRY(LI_I,T-ALP.KtgValue) AND
                            (T-STR.VarHidden = NO OR GL_Develop) NO-LOCK:
               
            IF t-str.profile <> "0" THEN ASSIGN LC_disp = "".
            ELSE ASSIGN lc_disp = IF (t-str.ValuesList = "DEFINED" AND t-str.VarInitial <> "") THEN ("Defined") ELSE (t-str.VarInitial).
            ASSIGN LC_hidden = IF (lc(string(t-str.VarHidden )) = "yes" OR lc(STRING(t-str.VarHidden )) = "true") THEN "(H)" ELSE "".
            ASSIGN LC_depl   = IF (lc(string(t-str.DeplParam )) = "yes" OR lc(STRING(t-str.DeplParam )) = "true") THEN "(D)" ELSE "".         
            ASSIGN LC_CHANG  = IF (lc(string(t-str.CHANGParam)) = "yes" OR lc(STRING(t-str.CHANGParam)) = "true") THEN "(C)" ELSE "".         
            PUT UNFORMATTED t-str.Vardesc  AT 13 SPACE (57 - (LENGTH(t-str.Vardesc)))  LC_disp   SPACE (18 - LENGTH(LC_disp)) t-str.varid SPACE (22 - LENGTH(t-str.varid)) LC_hidden LC_depl LC_CHANG SKIP .
            IF (t-str.ValuesList = "DEFINED" AND t-str.VarInitial <> "") THEN DO:
                PUT UNFORMATTED t-str.VarInitial AT 35 SKIP.
            END.
        END.
     END.
END.   
OUTPUT CLOSE.
RUN util\viewfile.w(LC_expfile).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REMOVE_EXTERNAL MAIN-WIN 
PROCEDURE REMOVE_EXTERNAL :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-ALP NO-LOCK:
    IF T-ALP.CATEGORY = "E" THEN DO:
       LC_WORK = T-ALP.VarInitial.
       RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, "R", OUTPUT LC_DESC).
    END.          
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPL_STR_DEPL MAIN-WIN 
PROCEDURE REPL_STR_DEPL :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT T-STR EXCLUSIVE NO-WAIT NO-ERROR.
         ASSIGN T-STR.DEPLPARAM = TG-DEPL.
         FIND CURRENT T-STR NO-LOCK NO-ERROR.
    END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPL_STR_hid MAIN-WIN 
PROCEDURE REPL_STR_hid :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT T-STR EXCLUSIVE NO-WAIT NO-ERROR.
         ASSIGN T-STR.varHidden = TG-hidden.
         FIND CURRENT T-STR NO-LOCK NO-ERROR.
    END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE repl_str_mod MAIN-WIN 
PROCEDURE repl_str_mod :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT T-STR EXCLUSIVE NO-WAIT NO-ERROR.
         ASSIGN T-STR.changPARAM = TG-mod.
         FIND CURRENT T-STR NO-LOCK NO-ERROR.
    END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPL_T_ALP MAIN-WIN 
PROCEDURE REPL_T_ALP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_VALUE AS CHAR NO-UNDO.

    DO WITH FRAME MAIN-UPDATE-FRAME:
       ASSIGN LC_Value:SCREEN-VALUE = PC_VALUE.
    END.
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT T-ALP EXCLUSIVE NO-WAIT NO-ERROR.
         RUN MAIN-AFTER-EDIT.
         FIND CURRENT T-ALP NO-LOCK NO-ERROR.
    END.
return "".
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
    DO WITH FRAME CHILD-UPDATE-FRAME:
        CASE T-str.VarType:
             WHEN "Chr" THEN ASSIGN LC_CValue:SCREEN-VALUE = PC_VALUE
                                    LC_CVALUE.
             WHEN "Int" THEN ASSIGN LI_cValue:SCREEN-VALUE = PC_VALUE
                                    LI_cValue. 
             WHEN "Dec" THEN ASSIGN LD_cValue:SCREEN-VALUE = PC_VALUE
                                    LD_cValue.
             WHEN "Dat" THEN ASSIGN LD_cDate:SCREEN-VALUE  = PC_VALUE
                                    LD_cDate.
             WHEN "Log" THEN ASSIGN LL_cValue:SCREEN-VALUE = PC_VALUE
                                    LL_cValue.
        END CASE.
    END.
    &IF DEFINED(CHILD-VALIDATE) &THEN
     {{&CHILD-VALIDATE}}
    &ENDIF
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT T-STR EXCLUSIVE NO-WAIT NO-ERROR.
         RUN CHILD-AFTER-EDIT.
         FIND CURRENT T-STR NO-LOCK NO-ERROR.
    END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveIncludes MAIN-WIN 
PROCEDURE SaveIncludes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT GL_Develop THEN RETURN "".
   /*RUN insur\prod\ALP-Includes.p (PC_PROD, PI_Str, GC_CoDir).*/

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveStr MAIN-WIN 
PROCEDURE SaveStr :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_file AS CHAR NO-UNDO.
DEF VAR LC_file1 AS CHAR NO-UNDO.
DEF VAR LC_file2 AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    LC_file = GC_DIR + pc_prod + "-" + STRING(PI_str,"999") + ".d".
    OUTPUT STREAM d-stream TO VALUE(LC_file).
    FOR EACH ALPSTR WHERE ALPSTR.Product = pc_prod
                      AND ALPSTR.Str_no  = PI_str NO-LOCK:
        EXPORT STREAM d-stream alpstr.
    END.
    OUTPUT STREAM d-stream CLOSE.
    LC_file1 = GC_DIR + "F-" + pc_prod + "-" + STRING(PI_str,"999") + ".d".
    OUTPUT STREAM d-stream TO VALUE(LC_file1).
    FOR EACH PRODFUND WHERE PRODFUND.Product = pc_prod
                        AND PRODFUND.Str_no  = PI_str NO-LOCK:
        EXPORT STREAM d-stream PRODFUND.
    END.
    OUTPUT STREAM d-stream CLOSE.
    LC_file2 = GC_DIR + "P-" + pc_prod + "-" + STRING(PI_str,"999") + ".d".
    OUTPUT STREAM d-stream TO VALUE(LC_file2).
    FOR EACH PRFIPROF WHERE PRFIPROF.Product = pc_prod
                        AND PRFIPROF.Str_no  = PI_str NO-LOCK:
        EXPORT STREAM d-stream PRFIPROF.
    END.
    OUTPUT STREAM d-stream CLOSE.

    MESSAGE "Strategy was saved to" SKIP 
             LC_file SKIP
             LC_file1 SKIP LC_FILE2.
END.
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
DO WITH FRAME MAIN-FRAME:
   DEF BUFFER BT-STR FOR T-STR.
   DEF VAR LI_ORD AS INT NO-UNDO.
   do transaction:
      /*IF GL_DEVELOP THEN DO:*/
         FOR EACH ALPSTR WHERE ALPSTR.Product = PC_PROD
                           AND ALPSTR.Str_no  = PI_STR :
             delete alpstr.
         end.
      /*END.*/

      FOR EACH T-ALP NO-LOCK,
          EACH ALPARAMS WHERE ALPARAMS.ParamKey = T-ALP.ParamKey NO-LOCK:
          FIND ALPSTR WHERE ALPSTR.Product    = PC_PROD
                        AND ALPSTR.Str_no     = PI_STR
                        AND ALPSTR.TABLEKEY = 0
                        AND ALPSTR.TABLEValue   = ""
                        AND ALPSTR.ParamKey   = T-ALP.ParamKey EXCLUSIVE NO-WAIT NO-ERROR.
          IF NOT AVAILABLE ALPSTR THEN DO:
             IF LOCKED ALPSTR THEN UNDO, RETRY.
             CREATE ALPSTR.
             ASSIGN ALPSTR.Product    = PC_PROD
                    ALPSTR.Str_no     = PI_STR
                    ALPSTR.TABLEKEY = 0
                    ALPSTR.TABLEValue   = ""
                    ALPSTR.ParamKey   = T-ALP.ParamKey.
          END.
          ASSIGN ALPSTR.VarValue   = T-ALP.VarInitial
                 ALPSTR.ORDER      = T-ALP.ORDER
                 ALPSTR.DEPLPARAM  = T-ALP.DEPLPARAM
                 ALPSTR.CHANGPARAM = T-ALP.CHANGPARAM.
          IF T-ALP.CATEGORY = "E" THEN DO:
             LC_WORK = T-ALP.VarInitial.
             RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, "S", OUTPUT LC_DESC).
          END.
          IF T-ALP.CATEGORY = "P" THEN DO:
             IF T-ALP.TABLEKEY <> 0 AND NUM-ENTRIES(T-ALP.KtgValue) > 1 THEN DO:
                FOR EACH T-STR WHERE T-STR.RelatedKey = T-ALP.paramKey 
                                 AND T-STR.KtgValue   = ENTRY(1,T-ALP.KtgValue) NO-LOCK:
                    DO LI_ORD = 2 TO NUM-ENTRIES(T-ALP.KtgValue):
                       FIND BT-STR WHERE BT-STR.RelatedKey = T-ALP.paramKey
                                     AND BT-STR.KtgValue   = ENTRY(LI_ORD,T-ALP.KtgValue) 
                                     AND BT-STR.PARAMKEY   = T-STR.PARAMKEY NO-WAIT NO-ERROR.
                       IF AVAILABLE BT-STR THEN DO:
                          ASSIGN BT-STR.ORDER = T-STR.ORDER
                                 BT-STR.DEPLPARAM  = T-STR.DEPLPARAM
                                 BT-STR.CHANGPARAM = T-STR.CHANGPARAM.
                          IF NOT T-STR.HIDPAR THEN BT-STR.VARHIDDEN  = T-STR.VARHIDDEN.
                       END.
                    END.
                END.          
             END.
             FOR EACH T-STR WHERE T-STR.RelatedKey = T-ALP.paramKey NO-LOCK:
                IF T-ALP.TABLEKEY = 0 OR INDEX(T-ALP.KtgValue,T-STR.KtgValue) > 0 THEN DO:
                    FIND ALPSTR WHERE ALPSTR.Product    = PC_PROD
                                  AND ALPSTR.Str_no     = PI_STR
                                  AND ALPSTR.TABLEKEY   = T-ALP.TABLEKEY
                                  AND ALPSTR.TABLEValue = T-STR.KtgValue
                                  AND ALPSTR.ParamKey   = T-STR.ParamKey EXCLUSIVE NO-WAIT NO-ERROR.
                    IF NOT AVAILABLE ALPSTR THEN DO:
                       IF LOCKED ALPSTR THEN UNDO, RETRY.
                       CREATE ALPSTR.
                       ASSIGN ALPSTR.Product    = PC_PROD
                              ALPSTR.Str_no     = PI_STR
                              ALPSTR.TABLEKEY   = T-ALP.TABLEKEY
                              ALPSTR.TABLEValue = T-str.KtgValue
                              ALPSTR.ParamKey   = T-STR.ParamKey.
                    END.
                    ASSIGN ALPSTR.VarValue   = T-STR.VarInitial
                           ALPSTR.ORDER      = T-STR.ORDER
                           ALPSTR.DEPLPARAM  = T-STR.DEPLPARAM
                           ALPSTR.CHANGPARAM = T-STR.CHANGPARAM.
                    IF NOT T-STR.HIDPAR THEN ALPSTR.VARHIDDEN  = T-STR.VARHIDDEN.
                END.
             END.
             /****CLEAN ALPSTR***/
             FOR EACH T-STR WHERE T-STR.RelatedKey = T-ALP.paramKey NO-LOCK:
                IF T-ALP.TABLEKEY <> 0 AND INDEX(T-ALP.KtgValue,T-STR.KtgValue) = 0 THEN DO:
                    FIND ALPSTR WHERE ALPSTR.Product    = PC_PROD
                                  AND ALPSTR.Str_no     = PI_STR
                                  AND ALPSTR.TABLEKEY   = T-ALP.TABLEKEY
                                  AND ALPSTR.TABLEValue = T-STR.KtgValue
                                  AND ALPSTR.ParamKey   = T-STR.ParamKey EXCLUSIVE NO-WAIT NO-ERROR.
                    IF NOT AVAILABLE ALPSTR THEN DO:
                       IF LOCKED ALPSTR THEN UNDO, RETRY.
                    END.
                    ELSE DO:
                       DELETE ALPSTR.
                    END.
                END.
             END.
             /************/
          END.
      END.
   end.
end.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SeekTable MAIN-WIN 
PROCEDURE SeekTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
/*
   ASSIGN LC_GoTo = LC_GoTo:SCREEN-VALUE.
   FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Tbl_Name BEGINS LC_GoTo NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(MAIN-BUFFER).
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
*/   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF (LC_FOCUS = "M" AND MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) OR
     (LC_FOCUS = "C" AND CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

