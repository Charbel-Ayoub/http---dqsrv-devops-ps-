&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
bonds

   SMAALP.Sales_SerNo Value Description

   SMAALP.Sales_SerNo = 0   Not Issued
                      = 1   New Bond Issued
                      = 2   Bond Issued in Old System
                      = 3   Bond Cancelled
                      = 4   Bond Cancelled in Old System


============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

{INSUR\PROD\ALP\BONDS\BONDS.I "NEW" "SHARED"}
{INSUR\PROD\ALP\BONDS\PERSONS.I}

&SCOPED-DEFINE MODULE           BONDS

&SCOPED-DEFINE MAIN-TABLE       T-BONDS
&SCOPED-DEFINE MAIN-KEY         T-BONDS.BondRef
&SCOPED-DEFINE MAIN-LOG         T-BONDS.BondRef

&SCOPED-DEFINE MAIN-WHERE       
                                   

&SCOPED-DEFINE MAIN-BY-1            
&SCOPED-DEFINE MAIN-BY-2       
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
/*&SCOPED-DEFINE MAIN-VALIDATE    */
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              LC_HOLDER
&SCOPED-DEFINE M-DEL-MSG        "POLICY: " + {&MAIN-LOG} SKIP(1) ~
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
    
&ENDIF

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
&SCOPED-DEFINE PROD-LIST        "KSA,KSF"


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
DEF VAR DirName2    AS CHAR                 NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR                 NO-UNDO.
DEF VAR LC_BND_D    AS CHAR                 NO-UNDO.
DEF VAR LC_FILENAME AS CHAR                 NO-UNDO.

DEF STREAM T-STREAM.

DEF BUFFER I-PERSONS FOR PERSONS.
DEF BUFFER SEMA-CODE FOR CODES.
{incl\GetProg.i}
{Incl\GetNewDate.i}

    




/*******************************************/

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
&Scoped-define INTERNAL-TABLES T-BONDS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-BONDS.BondRef T-BONDS.BondPolNo STRING(T-BONDS.EffectiveDate,"99/99/9999") STRING(T-BONDS.MaturityDate,"99/99/9999") T-BONDS.Cur STRING(T-BONDS.Premium) STRING(T-BONDS.BondRate) STRING(T-BONDS.InitialAmt) STRING(T-BONDS.FutureAmt) STRING(T-BONDS.BondSAMT) STRING(T-BONDS.BondRANT)   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW   
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-BONDS
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-BONDS.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-BONDS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-BONDS


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Delete B_ORDER B_Reports B_HELP ~
Btn_Done LD_To MAIN-BRW BN_Extract Bn_Dump 
&Scoped-Define DISPLAYED-OBJECTS LD_To 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 BN_Extract BN_PRINT Bn_Dump 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Dump 
     LABEL "Create File":L 
     SIZE 15.6 BY 1 TOOLTIP "Generate Accounting Transactions"
     FONT 4.

DEFINE BUTTON BN_Extract 
     LABEL "Extract":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_PRINT 
     LABEL "Print":L 
     SIZE 15.6 BY 1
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

DEFINE VARIABLE LD_To AS DATE FORMAT "99/99/9999":U 
     LABEL "Extraction Date" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3 BY 1
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.2 BY 1.76.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 138 BY 1.86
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
      T-BONDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _FREEFORM
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-BONDS.BondRef         COLUMN-LABEL "Reference"     FORMAT "X(21)"
      T-BONDS.BondPolNo       COLUMN-LABEL "Policy Number" FORMAT "X(21)"
      STRING(T-BONDS.EffectiveDate,"99/99/9999")   COLUMN-LABEL "Effective"     FORMAT "X(15)":U COLUMN-FONT 4 LABEL-FONT 4   
      STRING(T-BONDS.MaturityDate,"99/99/9999")    COLUMN-LABEL "Maturity"      FORMAT "X(15)":U COLUMN-FONT 4 LABEL-FONT 4   
      T-BONDS.Cur                                  COLUMN-LABEL "C/Y "          FORMAT "X(5)":U  COLUMN-FONT 4 LABEL-FONT 4                                                               
      STRING(T-BONDS.Premium)                      COLUMN-LABEL "Anl. Prem."    FORMAT "X(15)":U COLUMN-FONT 4 LABEL-FONT 4                                                               
      STRING(T-BONDS.BondRate)                     COLUMN-LABEL "Rate"          FORMAT "X(15)":U COLUMN-FONT 4 LABEL-FONT 4                                                                    
      STRING(T-BONDS.InitialAmt)                   COLUMN-LABEL "Initial Amt."  FORMAT "X(15)":U COLUMN-FONT 4 LABEL-FONT 4                                                               
      STRING(T-BONDS.FutureAmt)                    COLUMN-LABEL "Future Amt."   FORMAT "X(15)":U COLUMN-FONT 4 LABEL-FONT 4                                                                
      STRING(T-BONDS.BondSAMT)                     COLUMN-LABEL "Bond SAMT"     FORMAT "X(15)":U COLUMN-FONT 4 LABEL-FONT 4                                                               
      STRING(T-BONDS.BondRANT)                     COLUMN-LABEL "Bond RANT"     FORMAT "X(15)":U COLUMN-FONT 4 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 120.6 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .67.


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
     B_ORDER AT ROW 1.57 COL 116.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.57 COL 121.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 127.4 HELP
          "Help"
     Btn_Done AT ROW 1.57 COL 133 HELP
          "Exit this Process"
     LD_To AT ROW 4.19 COL 24.8 COLON-ALIGNED
     MAIN-BRW AT ROW 6.52 COL 2.8 HELP
          "Select Bank"
     BN_Extract AT ROW 6.62 COL 124.6 HELP
          "Extract Next Month Renewal"
     BN_PRINT AT ROW 7.86 COL 124.6 HELP
          "Print Renewal Bordereau"
     Bn_Dump AT ROW 9.1 COL 124.6 HELP
          "Generate Accounting"
     B_OK_MAIN AT ROW 11.86 COL 25.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 11.86 COL 41.6 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 11.86 COL 57.8 HELP
          "Help"
     ORDER-FILL AT ROW 1.71 COL 103 NO-LABEL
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
         SIZE 139.4 BY 17.71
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
         TITLE              = "Extraction of Safir Plans for Bonds System"
         COLUMN             = 6.8
         ROW                = 5.81
         HEIGHT             = 17.71
         WIDTH              = 140
         MAX-HEIGHT         = 34.62
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 34.62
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
/* BROWSE-TAB MAIN-BRW LD_To MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Dump IN FRAME MAIN-FRAME
   6                                                                    */
ASSIGN 
       Bn_Dump:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON BN_Extract IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON BN_PRINT IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       BN_PRINT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
/* SETTINGS FOR FILL-IN LC_Agency IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Agency:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_agt IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_agt:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_HOLDER IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_HOLDER:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_INSURED IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_INSURED:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_prod IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_prod:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-BONDS.
     _END_FREEFORM
     _Options          = "NO-LOCK"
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


&Scoped-define SELF-NAME Bn_Dump
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Dump MAIN-WIN
ON CHOOSE OF Bn_Dump IN FRAME MAIN-FRAME /* Create File */
DO: 
    RUN Create_File.        
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE "SMAALP not foun.".
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Extract
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Extract MAIN-WIN
ON CHOOSE OF BN_Extract IN FRAME MAIN-FRAME /* Extract */
DO:
    DEF VAR LD_Date AS DATE NO-UNDO.
    DEF VAR LCANCEL AS LOG  NO-UNDO.
    
    RUN ExtractData(LD_Date).     
    RUN Update_Buttons.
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


&Scoped-define SELF-NAME LC_Agency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agency MAIN-WIN
ON LEAVE OF LC_Agency IN FRAME MAIN-FRAME /* Agency */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_To
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_To MAIN-WIN
ON LEAVE OF LD_To IN FRAME MAIN-FRAME /* Extraction Date */
DO:
    ASSIGN {&SELF-NAME}.  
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

RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

ASSIGN LC_IMP_D = LC_IMP_D + "\BONDS".

RUN lib\GetParam.p ("_SYSTEM.INI", "_BONDS_DIR", OUTPUT LC_BND_D).
IF RETURN-VALUE <> "" THEN LC_BND_D = "".


{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library           */

{insur\Prod\ALP\BONDS\BONDS.msc}                     /* MAIN  Table SPECIAL Code - Void file */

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
FOR EACH T-BONDS:
    DELETE T-BONDS.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_BNDTRNSFile MAIN-WIN 
PROCEDURE Create_BNDTRNSFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FILETRNS AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_FILETRNS = LC_IMP_D + "\" + "SAFIRBNDTRNS"                + 
                                         STRING(DAY(LD_To),"99")    +
                                         STRING(MONTH(LD_To),"99")  +
                                         STRING(YEAR(LD_To),"9999") + ".TXT".      

    OUTPUT STREAM T-STREAM TO VALUE(LC_FILETRNS).

    FOR EACH T-BNDTRNS:            
        PUT STREAM T-STREAM 
                STRING(T-BNDTRNS.PIN,"9999999")                         
                ","
                T-BNDTRNS.BondRef                             FORMAT "X(15)"
                SKIP.      

        /*Update Sales_Serno*/
        FIND SMAALP WHERE SMAALP.POL_SERNO = T-BONDS.POL_SERNO EXCLUSIVE-LOCK NO-ERROR.
        IF AVAIL SMAALP THEN ASSIGN SMAALP.Sales_Serno = 3.

    END.

    OUTPUT STREAM T-STREAM CLOSE.        
    IF LC_BND_D <> "" THEN DO:
       ASSIGN LC_FILENAME = LC_BND_D + "\" + "BNDTRNS.TXT".
       OS-COPY VALUE(LC_FILETRNS) VALUE(LC_FILENAME).
    END.

END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_File MAIN-WIN 
PROCEDURE Create_File :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN DirName = LC_IMP_D + "\" + "SAFIRBONDS"                + 
                                       STRING(DAY(LD_To),"99")    +
                                       STRING(MONTH(LD_To),"99")  +
                                       STRING(YEAR(LD_To),"9999") + ".TXT".      

    OUTPUT STREAM T-STREAM TO VALUE(DirName).

    FOR EACH T-BONDS:            
        RUN Create_Persons.
      
        PUT STREAM T-STREAM 
                STRING(T-BONDS.PIN,"9999999")                         
                ","
                T-BONDS.BondProd                            FORMAT "X(10)"
                ","
                T-BONDS.Cur                                 FORMAT "X(2)"
                "," 
                STRING(YEAR(T-BONDS.IssueDate),"9999")     +
                STRING(MONTH(T-BONDS.IssueDate),"99")      +
                STRING(DAY(T-BONDS.IssueDate),"99")          
                ","                    
                STRING(YEAR(T-BONDS.PrintDate),"9999")     +
                STRING(MONTH(T-BONDS.PrintDate),"99")      +
                STRING(DAY(T-BONDS.PrintDate),"99")          
                ","
                STRING(YEAR(T-BONDS.EffectiveDate),"9999") +
                STRING(MONTH(T-BONDS.EffectiveDate),"99")  +
                STRING(DAY(T-BONDS.EffectiveDate),"99")                   
                ","
                STRING(YEAR(T-BONDS.MaturityDate),"9999")  +
                STRING(MONTH(T-BONDS.MaturityDate),"99")   +
                STRING(DAY(T-BONDS.MaturityDate),"99")                                                               
                ","
                STRING(T-BONDS.InitialAmt)                  FORMAT "X(12)"
                ","
                STRING(T-BONDS.FutureAmt)                   FORMAT "X(12)"
                ","
                T-BONDS.BondStatus                          FORMAT "X(1)"
                ","
                STRING(YEAR(T-BONDS.StatusDate),"9999")    +
                STRING(MONTH(T-BONDS.StatusDate),"99")     +
                STRING(DAY(T-BONDS.StatusDate),"99")                                                                                  
                ","
                STRING(T-BONDS.Sequence)                    FORMAT "X(8)"
                ","
                STRING(T-BONDS.BondSAMT)                    FORMAT "X(12)"
                ","
                STRING(T-BONDS.BondRANT)                    FORMAT "X(12)"
                ","
                T-BONDS.Notes                               FORMAT "X(50)"
                ","
                T-BONDS.BondRef                             FORMAT "X(15)"
                ","
                T-BONDS.BondPolNo                           FORMAT "X(15)"                  
                SKIP.      

        /*Update Sales_Serno*/
        FIND SMAALP WHERE SMAALP.POL_SERNO = T-BONDS.POL_SERNO EXCLUSIVE-LOCK NO-ERROR.
        IF AVAIL SMAALP THEN ASSIGN SMAALP.Sales_Serno = 1.

    END.

    OUTPUT STREAM T-STREAM CLOSE.        
    IF LC_BND_D <> "" THEN DO:
       ASSIGN LC_FILENAME = LC_BND_D + "\" + "BONDS.TXT".
       OS-COPY VALUE(DirName) VALUE(LC_FILENAME).
    END.

    RUN Create_PersonsFile.
    RUN Create_BNDTRNSFile.

    MESSAGE "Files were created under: " SKIP 
            "             " DirName      SKIP
            "             " DirName2.

END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_Persons MAIN-WIN 
PROCEDURE Create_Persons :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Family       AS CHAR NO-UNDO.
DEF VAR LC_Father       AS CHAR NO-UNDO.
DEF VAR LC_First        AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_Sex          AS CHAR NO-UNDO.
DEF VAR LD_DOB          AS DATE NO-UNDO.
DEF VAR LC_ProfCode     AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
      
    FIND PERSONS WHERE PERSONS.PIN = T-BONDS.PIN NO-LOCK NO-ERROR.
    IF AVAIL PERSONS THEN DO:
        ASSIGN LC_Family   = (IF PERSONS.Arb_Family <> "" THEN ENTRY(1,PERSONS.Arb_Family,"|") ELSE PERSONS.Family)
               LC_Father   = (IF PERSONS.Arb_Father <> "" THEN PERSONS.Arb_Father ELSE PERSONS.Father)
               LC_First    = (IF PERSONS.Arb_FirstName <> "" THEN PERSONS.Arb_FirstName ELSE PERSONS.FirstName)
               LC_Title    = PERSONS.Per_Title
               LC_Sex      = PERSONS.Gender
               LD_DOB      = DATE((IF PERSONS.DOB_Month = 0 THEN 01 ELSE PERSONS.DOB_Month),
                                  (IF PERSONS.DOB_Day = 0 THEN 01 ELSE PERSONS.DOB_Day),PERSONS.DOB_Year)
               LC_ProfCode = STRING(PERSONS.Prof_Code).
        
    END.
    ELSE DO:
        ASSIGN LC_Family   = ""
               LC_Father   = ""
               LC_First    = ""
               LC_Title    = ""
               LC_Sex      = ""
               Ld_DOB      = TODAY
               LC_ProfCode = "".
    END.

    CREATE T-PERSONS.
    ASSIGN T-PERSONS.PR_IDNO   = STRING(T-BONDS.PIN,"9999999")
           T-PERSONS.PR_FAMILY = CODEPAGE-CONVERT(TRIM(LC_Family), "711", SESSION:CHARSET)
           T-PERSONS.PR_FATHER = CODEPAGE-CONVERT(TRIM(LC_Father), "711", SESSION:CHARSET)
           T-PERSONS.PR_FIRST  = CODEPAGE-CONVERT(TRIM(LC_First), "711", SESSION:CHARSET)
           T-PERSONS.PR_TITLE  = LC_Title   
           T-PERSONS.PR_SEX    = LC_Sex     
           T-PERSONS.PR_DOB    = Ld_DOB     
           T-PERSONS.PR_PROF   = ""
           T-PERSONS.PR_LANG   = "A"    /*ARABIC*/
           T-PERSONS.PR_IDCARD = ""
           T-PERSONS.PR_SCOD   = ""
           T-PERSONS.PR_SDATE  = ""
           T-PERSONS.PR_FREEZE = ""
           T-PERSONS.PR_CRC    = "".   
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_PersonsFile MAIN-WIN 
PROCEDURE Create_PersonsFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
    ASSIGN DirName2 = LC_IMP_D + "\" + "SAFIRPERSONS"              + 
                                        STRING(DAY(LD_To),"99")    +
                                        STRING(MONTH(LD_To),"99")  +
                                        STRING(YEAR(LD_To),"9999") + ".TXT".      

    OUTPUT STREAM T-STREAM TO VALUE(DirName2).

    FOR EACH T-PERSONS:
        PUT STREAM T-STREAM     
                T-PERSONS.PR_IDNO                   
                ","
                T-PERSONS.PR_FAMILY                 FORMAT "X(30)"
                ","
                T-PERSONS.PR_FATHER                 FORMAT "X(15)"
                ","
                T-PERSONS.PR_FIRST                  FORMAT "X(15)"
                ","
                T-PERSONS.PR_TITLE                  FORMAT "X(4)"
                ","
                T-PERSONS.PR_SEX                    FORMAT "X(1)"
                ","                
                STRING(YEAR(T-PERSONS.PR_DOB),"9999") +                      
                STRING(MONTH(T-PERSONS.PR_DOB),"99")  +                      
                STRING(DAY(T-PERSONS.PR_DOB),"99")      
                ","
                T-PERSONS.PR_PROF                   FORMAT "X(4)"
                ","
                T-PERSONS.PR_LANG                   FORMAT "X(1)"
                ","
                T-PERSONS.PR_IDCARD                 FORMAT "X(14)"
                ","
                T-PERSONS.PR_SCOD                   FORMAT "X(1)"
                ","
                T-PERSONS.PR_SDATE                  FORMAT "X(8)"
                ","
                T-PERSONS.PR_FREEZE                 FORMAT "X(3)"
                ","
                T-PERSONS.PR_CRC                    FORMAT "X(20)"
                SKIP.
    END.

    OUTPUT STREAM T-STREAM CLOSE.   
    IF LC_BND_D <> "" THEN DO:
       ASSIGN LC_FILENAME = LC_BND_D + "\" + "PERSONS.TXT".
       OS-COPY VALUE(DirName2) VALUE(LC_FILENAME).
    END.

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
  DISPLAY LD_To 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Delete B_ORDER B_Reports B_HELP Btn_Done LD_To MAIN-BRW 
         BN_Extract Bn_Dump 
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
DEF INPUT PARAM PD_Date AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
                                        
   RUN CleanTempTables.
   
   RUN INSUR\PROD\ALP\BONDS\Bonds-Ext.p(LD_To).
   IF RETURN-VALUE <> "" THEN DO:       
       MESSAGE "An Error Occured While Extracting Data : [" + RETURN-VALUE + "]"
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.

   APPLY "ENTRY" TO MAIN-BRW.
   RUN OPEN_QUERY.
END.

RETURN "".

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
DEF VAR LD_DATE         AS DATE NO-UNDO.
DEF VAR LC_DATE         AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    {incl\TM-IPUB1.i}
    ASSIGN B_ADD:SENSITIVE = NO.

    IF MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0 THEN DO:
        ASSIGN B_DELETE:SENSITIVE = NO
               B_EDIT:SENSITIVE   = NO.
    END.
        
    ASSIGN /*BN_PRINT:SENSITIVE     = (IF AVAILABLE T-BONDS THEN YES ELSE NO)*/
           BN_Dump:SENSITIVE      = (IF AVAILABLE T-BONDS THEN YES ELSE NO).             
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

