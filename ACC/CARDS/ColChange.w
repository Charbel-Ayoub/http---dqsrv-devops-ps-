&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-ALPSUBS FOR ALPSUBS.
DEFINE BUFFER B-CURRENCY FOR CURRENCY.
DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER B-SUBFYL FOR SUBFYL.
DEFINE BUFFER B-UNPAID FOR UNPAID.
DEFINE BUFFER BUF-SUBFYL FOR SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\cards\Colhange.w
 Description: Modify Collector
      Author: N. Salloum
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

/* ***************************  Definitions  ************************** */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR cMsg            AS CHAR     NO-UNDO.
DEF VAR LC_What         AS CHAR     NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LR_Persons      AS RECID    NO-UNDO.
DEF VAR LR_Polcom       AS RECID    NO-UNDO.
DEF VAR LR_Unpaid       AS RECID    NO-UNDO.
DEF VAR LC_Program      AS CHAR     NO-UNDO.
DEF VAR LL_GrpOldNoData AS LOG      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.
DEF VAR LL_AllowEdit    AS LOG      NO-UNDO.
DEF VAR LL_ChgCollect   AS LOG      NO-UNDO.
DEF VAR LL_View         AS LOG      NO-UNDO.
DEF VAR cUnpStatus      AS CHAR     NO-UNDO.
DEF VAR LC_NewColCode   AS CHAR     NO-UNDO.
DEF VAR cPINVar         AS CHAR     NO-UNDO.

DEF VAR LC_CancelList   AS CHAR NO-UNDO.
DEF VAR LC_CancelCol    AS CHAR NO-UNDO.
DEF VAR LI_Error        AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CARDS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CRCARDS CCARDSP POLCOM CURRENCY PRODUCT ~
UNPAID B-CURRENCY SUBFYL

/* Definitions for BROWSE CARDS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CARDS-BRW CRCARDS.CC_Seq ~
CRCARDS.CC_ID +  "/"  + String(CRCARDS.CC_NO,CCARDSP.CC_Format) ~
(IF CRCARDS.CC_Stopped THEN "Stopped" ELSE (IF CRCARDS.CC_Expiry <> ? AND CRCARDS.CC_Expiry <= TODAY THEN "Expired" ELSE "")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CARDS-BRW 
&Scoped-define QUERY-STRING-CARDS-BRW FOR EACH CRCARDS ~
      WHERE CRCARDS.PIN = LI_PIN NO-LOCK, ~
      EACH CCARDSP OF CRCARDS NO-LOCK
&Scoped-define OPEN-QUERY-CARDS-BRW OPEN QUERY CARDS-BRW FOR EACH CRCARDS ~
      WHERE CRCARDS.PIN = LI_PIN NO-LOCK, ~
      EACH CCARDSP OF CRCARDS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CARDS-BRW CRCARDS CCARDSP
&Scoped-define FIRST-TABLE-IN-QUERY-CARDS-BRW CRCARDS
&Scoped-define SECOND-TABLE-IN-QUERY-CARDS-BRW CCARDSP


/* Definitions for BROWSE main-brw                                      */
&Scoped-define FIELDS-IN-QUERY-main-brw ~
POLCOM.Product +  "/"  + TRIM(STRING(POLCOM.Policy_No)) POLCOM.PolicyName ~
(IF POLCOM.Status_Code = "I" THEN "" ELSE POLCOM.Status_Code) ~
CURRENCY.Cur_Short POLCOM.Agt_Code POLCOM.Col_Code GetPaymentMode() 
&Scoped-define ENABLED-FIELDS-IN-QUERY-main-brw 
&Scoped-define QUERY-STRING-main-brw FOR EACH POLCOM NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK, ~
      EACH PRODUCT OF POLCOM NO-LOCK
&Scoped-define OPEN-QUERY-main-brw OPEN QUERY main-brw FOR EACH POLCOM NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK, ~
      EACH PRODUCT OF POLCOM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-main-brw POLCOM CURRENCY PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-main-brw POLCOM
&Scoped-define SECOND-TABLE-IN-QUERY-main-brw CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-main-brw PRODUCT


/* Definitions for BROWSE UNP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-UNP-BRW ~
(IF UNPAID.Policy_No > 0 THEN (UNPAID.Product +  "/"  + trim(string(UNPAID.Policy_No))) ELSE "") ~
UNPAID.DueDate ~
GetUnpaidStatus(UNPAID.Prm_Status,UNPAID.SerialNo, SUBFYL.CC_Seq) ~
UNPAID.TotalFC B-CURRENCY.Cur_Short ~
UNPAID.TotalFC - (UNPAID.PaidFC + UNPAID.Discount) UNPAID.CollectorCode ~
UNPAID.Agt_Code UNPAID.Col_Code ~
GetUnpaidPaymentMode(UNPAID.ReferCode,UNPAID.TotalFC, UNPAID.Prm_Status, SUBFYL.Acc_PIN,  SUBFYL.Acc_PIN_Seq, SUBFYL.CC_Seq, SUBFYL.Pay_Mode) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNP-BRW 
&Scoped-define QUERY-STRING-UNP-BRW FOR EACH UNPAID ~
      WHERE UNPAID.PIN = LI_PIN ~
 AND (ims.UNPAID.Prm_Status = "U" ~
 OR UNPAID.Prm_Status = "W") ~
 AND UNPAID.Policy_No > 0 ~
 AND (IF LI_Unpaid = 1 THEN yes ELSE (UNPAID.Product = POLCOM.Product AND UNPAID.Policy_No = POLCOM.Policy_no)) ~
 NO-LOCK, ~
      EACH B-CURRENCY OF UNPAID NO-LOCK, ~
      EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK ~
    BY UNPAID.DueDate ~
       BY UNPAID.Product ~
        BY UNPAID.Policy_No
&Scoped-define OPEN-QUERY-UNP-BRW OPEN QUERY UNP-BRW FOR EACH UNPAID ~
      WHERE UNPAID.PIN = LI_PIN ~
 AND (ims.UNPAID.Prm_Status = "U" ~
 OR UNPAID.Prm_Status = "W") ~
 AND UNPAID.Policy_No > 0 ~
 AND (IF LI_Unpaid = 1 THEN yes ELSE (UNPAID.Product = POLCOM.Product AND UNPAID.Policy_No = POLCOM.Policy_no)) ~
 NO-LOCK, ~
      EACH B-CURRENCY OF UNPAID NO-LOCK, ~
      EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK ~
    BY UNPAID.DueDate ~
       BY UNPAID.Product ~
        BY UNPAID.Policy_No.
&Scoped-define TABLES-IN-QUERY-UNP-BRW UNPAID B-CURRENCY SUBFYL
&Scoped-define FIRST-TABLE-IN-QUERY-UNP-BRW UNPAID
&Scoped-define SECOND-TABLE-IN-QUERY-UNP-BRW B-CURRENCY
&Scoped-define THIRD-TABLE-IN-QUERY-UNP-BRW SUBFYL


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-UNP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LI_PIN Btn_Print Btn_Help Btn_Close ~
CARDS-BRW main-brw UNP-BRW cNotes 
&Scoped-Define DISPLAYED-OBJECTS LI_PIN LC_HolderName LI_Status LI_Unpaid ~
LI_Option CB_Option LC_Collector cNotes cDispatcher 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 B_ColAddr B_CCards B_ChgPremStatus 
&Scoped-define List-6 B_Change 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetPaymentMode MAIN-FRAME 
FUNCTION GetPaymentMode RETURNS CHARACTER
  ( /* parameter-definitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetUnpaidPaymentMode MAIN-FRAME 
FUNCTION GetUnpaidPaymentMode RETURNS CHARACTER
  ( uReferCode AS CHAR,
    uTotalFC   AS DEC,
    uPrm_Status AS CHAR,
    sAcc_PIN   AS INT,
    sACC_PIN_Seq AS INT,
    sCC_Seq    AS INT,
    sPay_Mode  AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetUnpaidStatus MAIN-FRAME 
FUNCTION GetUnpaidStatus RETURNS CHARACTER
  ( uPrm_Status AS CHAR,
    uSerialNo   AS INT,
    sCC_Seq AS INT)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_CCards 
     LABEL "Credit Cards" 
     SIZE 14.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Change 
     LABEL "Change Collector" 
     SIZE 24.4 BY 1.14
     FONT 4.

DEFINE BUTTON B_ChgPremStatus 
     LABEL "Change Premium Status" 
     SIZE 24.4 BY 1.14
     FONT 4.

DEFINE BUTTON B_ColAddr 
     LABEL "Change Collection Address" 
     SIZE 29.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_OpenPolicy 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "Open Policy" 
     SIZE 5.6 BY 1.24 TOOLTIP "Open Policy"
     FONT 4.

DEFINE VARIABLE CB_Option AS CHARACTER FORMAT "X(256)":U 
     LABEL "Change Collector on" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "   Select what to Change","1- ALL In Force Policies","2- Selected Policy Only","3- Selected Unpaid Premium Only" 
     DROP-DOWN-LIST
     SIZE 43.6 BY 1 TOOLTIP "Set Modification Scope"
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 120 BY 2
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE cDispatcher AS CHARACTER FORMAT "X(256)":U 
     LABEL "Dispatcher" 
      VIEW-AS TEXT 
     SIZE 68.6 BY .62
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_Collector AS CHARACTER FORMAT "X(5)":U 
     LABEL "to New Collector" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ColName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 48.4 BY 1.05
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_HolderName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 93.6 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>9":U INITIAL 0 
     LABEL "P/Holder" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Option AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "From Now On", 1,
"Including Unpaids", 2
     SIZE 21 BY 1.81
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Status AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Policies", 1,
"In Force Only", 2
     SIZE 17 BY 1.81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Unpaid AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Policies", 1,
"Selected Policy", 2
     SIZE 19 BY 1.81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 2.52.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.8 BY 2.52.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23 BY 2.52.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 70 BY 1.52.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CARDS-BRW FOR 
      CRCARDS, 
      CCARDSP SCROLLING.

DEFINE QUERY main-brw FOR 
      POLCOM, 
      CURRENCY, 
      PRODUCT SCROLLING.

DEFINE QUERY UNP-BRW FOR 
      UNPAID, 
      B-CURRENCY, 
      SUBFYL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CARDS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CARDS-BRW MAIN-FRAME _STRUCTURED
  QUERY CARDS-BRW NO-LOCK DISPLAY
      CRCARDS.CC_Seq COLUMN-LABEL " S#" FORMAT "99":U
      CRCARDS.CC_ID +  "/"  + String(CRCARDS.CC_NO,CCARDSP.CC_Format) COLUMN-LABEL "C a r d   No" FORMAT "X(42)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      (IF CRCARDS.CC_Stopped THEN "Stopped" ELSE (IF CRCARDS.CC_Expiry <> ? AND CRCARDS.CC_Expiry <= TODAY THEN "Expired" ELSE "")) COLUMN-LABEL "Status" FORMAT "X(10)":U
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 62 BY 3.43
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE main-brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS main-brw MAIN-FRAME _STRUCTURED
  QUERY main-brw NO-LOCK DISPLAY
      POLCOM.Product +  "/"  + TRIM(STRING(POLCOM.Policy_No)) COLUMN-LABEL "Policy no" FORMAT "X(15)":U
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder Name" FORMAT "X(62)":U
            COLUMN-FONT 4
      (IF POLCOM.Status_Code = "I" THEN "" ELSE POLCOM.Status_Code) COLUMN-LABEL " S" FORMAT "X(1)":U
            COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(7)":U
      POLCOM.Agt_Code COLUMN-LABEL " Agent" FORMAT "x(4)":U COLUMN-FGCOLOR 9
      POLCOM.Col_Code COLUMN-LABEL "Dispatch" FORMAT "X(5)":U COLUMN-FGCOLOR 4
      GetPaymentMode() COLUMN-LABEL "Payment Mode" FORMAT "X(37)":U
            COLUMN-FGCOLOR 3
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 146.2 BY 5.86
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE UNP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNP-BRW MAIN-FRAME _STRUCTURED
  QUERY UNP-BRW NO-LOCK DISPLAY
      (IF UNPAID.Policy_No > 0 THEN (UNPAID.Product +  "/"  + trim(string(UNPAID.Policy_No))) ELSE "") COLUMN-LABEL "Policy No" FORMAT "X(15)":U
            COLUMN-FGCOLOR 4
      UNPAID.DueDate COLUMN-LABEL " D u e   date" FORMAT "99/99/9999":U
      GetUnpaidStatus(UNPAID.Prm_Status,UNPAID.SerialNo, SUBFYL.CC_Seq) COLUMN-LABEL "Status (*)" FORMAT "X(10)":U
            COLUMN-FGCOLOR 4
      UNPAID.TotalFC COLUMN-LABEL "Due Amount" FORMAT "->>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9
      B-CURRENCY.Cur_Short COLUMN-LABEL "C/Y" FORMAT "X(7)":U
      UNPAID.TotalFC - (UNPAID.PaidFC + UNPAID.Discount) COLUMN-LABEL "O/S Amount" FORMAT "->>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12
      UNPAID.CollectorCode COLUMN-LABEL " Collector" FORMAT " X(6)":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      UNPAID.Agt_Code COLUMN-LABEL " Agent" FORMAT "x(4)":U
      UNPAID.Col_Code COLUMN-LABEL "Dispatch" FORMAT "x(5)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      GetUnpaidPaymentMode(UNPAID.ReferCode,UNPAID.TotalFC, UNPAID.Prm_Status, SUBFYL.Acc_PIN,  SUBFYL.Acc_PIN_Seq, SUBFYL.CC_Seq, SUBFYL.Pay_Mode) COLUMN-LABEL "Payment Mode" FORMAT "X(37)":U
            COLUMN-FGCOLOR 3
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 146.2 BY 7.43
         BGCOLOR 8 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_PIN AT ROW 1.14 COL 11.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_HolderName AT ROW 1.14 COL 24.8 COLON-ALIGNED NO-LABEL
     B_OpenPolicy AT ROW 2.57 COL 80
     Btn_Print AT ROW 2.57 COL 131.8
     Btn_Help AT ROW 2.57 COL 137.6
     Btn_Close AT ROW 2.57 COL 141.8
     B_ColAddr AT ROW 2.62 COL 85.8
     B_CCards AT ROW 2.62 COL 116.4
     LI_Status AT ROW 3.14 COL 3.2 NO-LABEL
     LI_Unpaid AT ROW 3.14 COL 24.6 NO-LABEL
     LI_Option AT ROW 3.14 COL 47 NO-LABEL
     CARDS-BRW AT ROW 4.05 COL 85.2 HELP
          "Select Card"
     CB_Option AT ROW 5.33 COL 23.4 COLON-ALIGNED
     LC_Collector AT ROW 6.43 COL 23.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_ColName AT ROW 6.43 COL 36.8 COLON-ALIGNED NO-LABEL
     main-brw AT ROW 7.57 COL 1 HELP
          "Select Policy"
     UNP-BRW AT ROW 13.57 COL 1 HELP
          "Select Outstanding Premium"
     B_Change AT ROW 21.05 COL 122.8
     cNotes AT ROW 21.86 COL 1.8 HELP
          "Premium Status" NO-LABEL
     B_ChgPremStatus AT ROW 22.33 COL 122.8
     SUBFYL.Endors_No AT ROW 21.05 COL 9.6 COLON-ALIGNED
          LABEL "Receipt" FORMAT ">>>>>>>>"
           VIEW-AS TEXT 
          SIZE 15.4 BY .62
          FGCOLOR 1 
     cDispatcher AT ROW 21.05 COL 29.6
     RECT-13 AT ROW 2.62 COL 45.6
     RECT-12 AT ROW 2.62 COL 22.8
     RECT-7 AT ROW 2.43 COL 77.2
     RECT-11 AT ROW 2.62 COL 1.6
     " Show" VIEW-AS TEXT
          SIZE 7.2 BY .67 AT ROW 2.33 COL 2.8
          FONT 4
     " List Unpaid of" VIEW-AS TEXT
          SIZE 14.6 BY .67 AT ROW 2.33 COL 24.4
          FONT 4
     " Change Collector" VIEW-AS TEXT
          SIZE 18.2 BY .67 AT ROW 2.33 COL 47.2
          FONT 4
     SPACE(84.99) SKIP(20.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Modify Collection Information...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-ALPSUBS B "?" ? ims ALPSUBS
      TABLE: B-CURRENCY B "?" ? ims CURRENCY
      TABLE: B-POLCOM B "?" ? ims POLCOM
      TABLE: B-SUBFYL B "?" ? ims SUBFYL
      TABLE: B-UNPAID B "?" ? ims UNPAID
      TABLE: BUF-SUBFYL B "?" ? ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   EXP-POSITION                                                         */
/* BROWSE-TAB CARDS-BRW LI_Option MAIN-FRAME */
/* BROWSE-TAB main-brw LC_ColName MAIN-FRAME */
/* BROWSE-TAB UNP-BRW main-brw MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:ROW              = 1
       FRAME MAIN-FRAME:COLUMN           = 1
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_CCards IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR BUTTON B_Change IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_ChgPremStatus IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR BUTTON B_ColAddr IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR BUTTON B_OpenPolicy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_Option IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cDispatcher IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       cDispatcher:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       cNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.Endors_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       SUBFYL.Endors_No:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Collector IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ColName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ColName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_HolderName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LI_Option IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LI_Status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LI_Unpaid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-13 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CARDS-BRW
/* Query rebuild information for BROWSE CARDS-BRW
     _TblList          = "ims.CRCARDS,ims.CCARDSP OF ims.CRCARDS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ims.CRCARDS.PIN = LI_PIN"
     _FldNameList[1]   > ims.CRCARDS.CC_Seq
"CRCARDS.CC_Seq" " S#" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"CRCARDS.CC_ID +  ""/""  + String(CRCARDS.CC_NO,CCARDSP.CC_Format)" "C a r d   No" "X(42)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF CRCARDS.CC_Stopped THEN ""Stopped"" ELSE (IF CRCARDS.CC_Expiry <> ? AND CRCARDS.CC_Expiry <= TODAY THEN ""Expired"" ELSE """"))" "Status" "X(10)" ? ? 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CARDS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE main-brw
/* Query rebuild information for BROWSE main-brw
     _TblList          = "ims.POLCOM,ims.CURRENCY OF ims.POLCOM,ims.PRODUCT OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"POLCOM.Product +  ""/""  + TRIM(STRING(POLCOM.Policy_No))" "Policy no" "X(15)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLCOM.PolicyName
"POLCOM.PolicyName" "Policy Holder Name" "X(62)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF POLCOM.Status_Code = ""I"" THEN """" ELSE POLCOM.Status_Code)" " S" "X(1)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.POLCOM.Agt_Code
"POLCOM.Agt_Code" " Agent" ? "character" ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.POLCOM.Col_Code
"POLCOM.Col_Code" "Dispatch" ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"GetPaymentMode()" "Payment Mode" "X(37)" ? ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE main-brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNP-BRW
/* Query rebuild information for BROWSE UNP-BRW
     _TblList          = "ims.UNPAID,B-CURRENCY OF ims.UNPAID,ims.SUBFYL WHERE ims.UNPAID ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ",,"
     _OrdList          = "ims.UNPAID.DueDate|yes,ims.UNPAID.Product|yes,ims.UNPAID.Policy_No|yes"
     _Where[1]         = "ims.UNPAID.PIN = LI_PIN
 AND (ims.UNPAID.Prm_Status = ""U""
 OR ims.UNPAID.Prm_Status = ""W"")
 AND UNPAID.Policy_No > 0
 AND (IF LI_Unpaid = 1 THEN yes ELSE (UNPAID.Product = POLCOM.Product AND UNPAID.Policy_No = POLCOM.Policy_no))
"
     _JoinCode[3]      = "SUBFYL.Sub_SerNo = UNPAID.SerialNo"
     _FldNameList[1]   > "_<CALC>"
"(IF UNPAID.Policy_No > 0 THEN (UNPAID.Product +  ""/""  + trim(string(UNPAID.Policy_No))) ELSE """")" "Policy No" "X(15)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.UNPAID.DueDate
"UNPAID.DueDate" " D u e   date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"GetUnpaidStatus(UNPAID.Prm_Status,UNPAID.SerialNo, SUBFYL.CC_Seq)" "Status (*)" "X(10)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"UNPAID.TotalFC" "Due Amount" "->>>,>>>,>>9.99<" ? ? 9 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.B-CURRENCY.Cur_Short
"B-CURRENCY.Cur_Short" "C/Y" "X(7)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"UNPAID.TotalFC - (UNPAID.PaidFC + UNPAID.Discount)" "O/S Amount" "->>>,>>>,>>9.99<" ? ? 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"UNPAID.CollectorCode" " Collector" " X(6)" ? ? 9 ? 9 15 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.UNPAID.Agt_Code
"UNPAID.Agt_Code" " Agent" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"UNPAID.Col_Code" "Dispatch" "x(5)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"GetUnpaidPaymentMode(UNPAID.ReferCode,UNPAID.TotalFC, UNPAID.Prm_Status, SUBFYL.Acc_PIN,  SUBFYL.Acc_PIN_Seq, SUBFYL.CC_Seq, SUBFYL.Pay_Mode)" "Payment Mode" "X(37)" ? ? 3 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE UNP-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Modify Collection Information... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Modify Collection Information... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_CCards
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CCards MAIN-FRAME
ON CHOOSE OF B_CCards IN FRAME MAIN-FRAME /* Credit Cards */
DO:
   RUN CreditCards.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Change
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Change MAIN-FRAME
ON CHOOSE OF B_Change IN FRAME MAIN-FRAME /* Change Collector */
DO:
   RUN UpdateCollector.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ChgPremStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ChgPremStatus MAIN-FRAME
ON CHOOSE OF B_ChgPremStatus IN FRAME MAIN-FRAME /* Change Premium Status */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN ChangePremiumStatus.
   UNP-BRW:REFRESH().
   APPLY "ENTRY" TO UNP-BRW.
   APPLY "VALUE-CHANGED" TO UNP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ColAddr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ColAddr MAIN-FRAME
ON CHOOSE OF B_ColAddr IN FRAME MAIN-FRAME /* Change Collection Address */
DO:
   RUN ChangeColAddress.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OpenPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OpenPolicy MAIN-FRAME
ON CHOOSE OF B_OpenPolicy IN FRAME MAIN-FRAME /* Open Policy */
DO:
   RUN OpenPolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CARDS-BRW
&Scoped-define SELF-NAME CARDS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CARDS-BRW MAIN-FRAME
ON ENTRY OF CARDS-BRW IN FRAME MAIN-FRAME
DO:
    {incl\TM-FixAVC.i}
   DISABLE B_Change B_ChgPremStatus WITH FRAME MAIN-FRAME.
   HIDE SUBFYL.Endors_No cDispatcher cNotes IN FRAME MAIN-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Option MAIN-FRAME
ON ENTRY OF CB_Option IN FRAME MAIN-FRAME /* Change Collector on */
DO:
   cNotes = "Attention! This will define the Scope of the Change you are about to do.".
   DISPLAY cNotes WITH FRAME MAIN-FRAME.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Option MAIN-FRAME
ON VALUE-CHANGED OF CB_Option IN FRAME MAIN-FRAME /* Change Collector on */
DO:
   ASSIGN CB_Option
          LC_What = SUBSTR(CB_Option,1,1)
          B_Change:SENSITIVE = (LC_What <> "") AND LC_Collector <> "" AND LL_ChgCollect.
   IF (LC_What = "1" OR LC_What = "2") AND
      LR_Polcom = ? THEN DO:
      DISABLE B_Change WITH FRAME MAIN-FRAME.
   END.
   B_Change:TOOLTIP = "".
   IF LC_What = "3" THEN DO:
      B_Change:TOOLTIP = "on Selected Premium Only".
      IF LR_Unpaid = ? THEN
         DISABLE B_Change WITH FRAME MAIN-FRAME.
      ELSE
         APPLY "ENTRY" TO UNP-BRW.
   END.
   ELSE DO:
      B_Change:TOOLTIP = (IF LC_What = "1" 
                             THEN "on All In Force Policies"
                             ELSE "on Selected Policy Only").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Collector
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Collector MAIN-FRAME
ON ENTRY OF LC_Collector IN FRAME MAIN-FRAME /* to New Collector */
DO:
   cNotes = "What is the New Collector Code?  Enter the word 'Agent' in case the Agent is the Collector, or Enter the New Collector Code (Press F1 to Get Help).".
   DISPLAY cNotes WITH FRAME MAIN-FRAME.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Collector MAIN-FRAME
ON HELP OF LC_Collector IN FRAME MAIN-FRAME /* to New Collector */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_ColName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help/col_code.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Collector MAIN-FRAME
ON LEAVE OF LC_Collector IN FRAME MAIN-FRAME /* to New Collector */
DO:
   HIDE cNotes IN FRAME MAIN-FRAME.
   ASSIGN LC_Collector = CAPS(LC_Collector:SCREEN-VALUE).
   DISPLAY LC_Collector WITH FRAME MAIN-FRAME.
   IF LC_Collector BEGINS "_" THEN DO:
      MESSAGE "Invalid Collector Code!" SKIP(1)
              "To Set C/Card Collection Use Credit Cards Button." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      LC_Collector = "".
   END.
   CASE LC_Collector:
        WHEN "" THEN DO:
             HIDE LC_ColName IN FRAME MAIN-FRAME.
         END.
        WHEN "Agent" THEN DO:
             ASSIGN LC_ColName = "** Collection Done by Agent **".
             DISPLAY LC_ColName WITH FRAME MAIN-FRAME.
         END.
        OTHERWISE DO:
             RUN lib\GetColct.p (LC_Collector, yes, OUTPUT LC_ColName).
             IF RETURN-VALUE = "" THEN DO:
                DISPLAY LC_ColName WITH FRAME MAIN-FRAME.
                LC_NewColCode = LC_Collector.
             END.
             ELSE DO:
                APPLY "HELP" TO LC_Collector.
                RETURN NO-APPLY.
             END.
         END.
   END CASE.
   APPLY "VALUE-CHANGED" TO CB_Option.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Option MAIN-FRAME
ON VALUE-CHANGED OF LI_Option IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Option.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-FRAME
ON ENTRY OF LI_PIN IN FRAME MAIN-FRAME /* P/Holder */
DO:
   ASSIGN LR_Persons = ?
          CB_Option:SCREEN-VALUE = "   Select what to Change"
          cNotes = "Please Enter the PIN of the Policy Holder, Subject of the Change you want to do (Press F1 to Get Help).".
   DISPLAY cNotes WITH FRAME MAIN-FRAME.
   DISABLE LI_Status CB_Option LI_Option LI_Unpaid LC_Collector B_ColAddr B_CCards
      WITH FRAME MAIN-FRAME.
   IF cPINVar <> "" AND
      cPINVar <> "*" THEN DO:
      APPLY "LEAVE" TO SELF.
      DISABLE LI_PIN WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-FRAME
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* P/Holder */
DO:
   DEF VAR LC_RETURN AS CHAR        NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\Persons.w(yes,"", INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
             LC_HolderName = ENTRY(2,LC_RETURN).
   END.
   APPLY "ENTRY" TO SELF.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-FRAME
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* P/Holder */
DO:
  HIDE cNotes IN FRAME MAIN-FRAME.
  ASSIGN LI_PIN.
  IF LI_PIN > 0 THEN DO:
     RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_HolderName).
     IF RETURN-VALUE = "ERROR" THEN DO:
        MESSAGE "Invalid PIN!" SKIP(1)
                "Press F1 for Help"
           VIEW-AS ALERT-BOX ERROR.
        APPLY "HELP" TO SELF.
        RETURN.
     END.
     FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
     LR_Persons = RECID(PERSONS).
     DISPLAY LC_HolderName WITH FRAME MAIN-FRAME.
     IF LL_ALLOWEDIT or LL_ChgCollect THEN DO:
        ENABLE LI_Status CB_Option LI_Option LI_Unpaid LC_Collector B_ColAddr B_CCards
          WITH FRAME MAIN-FRAME.
     END.  
     ASSIGN CARDS-BRW:TOOLTIP = LC_HolderName + " Cards"
            MAIN-BRW:TOOLTIP = LC_HolderName + " Portfolio"
            UNP-BRW:TOOLTIP = LC_HolderName + " Unpaid Premiums".
     RUN OpenQuery.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Status MAIN-FRAME
ON VALUE-CHANGED OF LI_Status IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Status.
   IF LI_Status = 1 THEN
      MAIN-BRW:TOOLTIP = LC_HolderName + " Portfolio".
   ELSE
      MAIN-BRW:TOOLTIP = LC_HolderName + " In Force Portfolio".
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Unpaid MAIN-FRAME
ON VALUE-CHANGED OF LI_Unpaid IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Unpaid.
   IF LI_Unpaid = 1 THEN
      UNP-BRW:TOOLTIP = LC_HolderName + " Unpaid Premiums".
   ELSE
      UNP-BRW:TOOLTIP = "Policy " + POLCOM.Product + "/" +
                        TRIM(STRING(POLCOM.Policy_No)) + " Unpaid Premiums".
   RUN OpenUnpaidQuery. 
   APPLY "VALUE-CHANGED" TO UNP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME main-brw
&Scoped-define SELF-NAME main-brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL main-brw MAIN-FRAME
ON ENTRY OF main-brw IN FRAME MAIN-FRAME
DO:
   DISABLE B_ChgPremStatus WITH FRAME MAIN-FRAME.
   HIDE SUBFYL.Endors_No IN FRAME MAIN-FRAME.
   {\dqprog\incl\tm-fixavc.i}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL main-brw MAIN-FRAME
ON VALUE-CHANGED OF main-brw IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLCOM THEN DO:
      ASSIGN cNotes = ""
             LR_Polcom = RECID(POLCOM).
       IF LI_Unpaid = 2 THEN DO:
         RUN OpenUnpaidQuery.
         APPLY "VALUE-CHANGED" TO UNP-BRW.
      END.
      ENABLE B_OpenPolicy WITH FRAME MAIN-FRAME.
      IF INDEX("12",LC_What) = 0 THEN DO:
         DISABLE B_Change WITH FRAME MAIN-FRAME.  
      END.
      ELSE DO:
         IF INDEX("IS",POLCOM.Status_Code) = 0 AND
            LC_What <> "1" THEN DO:
            DISABLE B_Change WITH FRAME MAIN-FRAME.
         END.
         ELSE DO:
            /* APPLY "VALUE-CHANGED" TO CB_Option. */
         END.
      END.
      IF POLCOM.CC_Seq = 0 THEN DO:
         HIDE cDispatcher IN FRAME MAIN-FRAME.
      END.
      ELSE DO:
         CASE POLCOM.Col_Code:
              WHEN "" THEN cDispatcher = "Agent: " + POLCOM.Agt_Code.
              OTHERWISE DO:
                   IF AVAILABLE UNPAID AND
                      SUBSTR(UNPAID.Col_Code,1,1) = "%" THEN DO:
                      RUN lib\GetAName.p(POLCOM.Agt_Code, no, OUTPUT cDispatcher).
                   END.
                   ELSE DO:     
                      RUN lib\GetColct.p (POLCOM.Col_Code, no, OUTPUT cDispatcher).
                   END.
               END.
         END CASE.
         cDispatcher = cDispatcher + " (" + REPLACE(POLCOM.Col_Code, "%","Agent: ") + ")".
         DISPLAY cDispatcher WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN LR_Polcom = ?
             cNotes = "No Policy was Found based on your Query!".
      DISABLE B_OpenPolicy B_Change WITH FRAME MAIN-FRAME.
      HIDE cDispatcher IN FRAME MAIN-FRAME.
   END.
   DISPLAY cNotes WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNP-BRW
&Scoped-define SELF-NAME UNP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNP-BRW MAIN-FRAME
ON ENTRY OF UNP-BRW IN FRAME MAIN-FRAME
DO:
  {\dqprog\incl\tm-fixavc.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNP-BRW MAIN-FRAME
ON VALUE-CHANGED OF UNP-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE UNPAID THEN DO:
     ASSIGN cUnpStatus = GetUnpaidStatus(UNPAID.Prm_Status,UNPAID.SerialNo, SUBFYL.CC_Seq).
            LR_Unpaid = RECID(UNPAID).
       
     IF LC_What <> "3" THEN DO:
        DISABLE B_Change WITH FRAME MAIN-FRAME.
     END.
     ELSE DO:
        IF cUnpStatus = "To Send" OR
           cUnpStatus = "Sent..." THEN DO:
           DISABLE B_Change WITH FRAME MAIN-FRAME.
        END.
        ELSE DO:
           /*MESSAGE "APPLY VALUE CHANGE".*/
        /*cHRISTI 23/08/2006 */
            /*   APPLY "VALUE-CHANGED" TO CB_Option.*/
        END.
     END.
     /* Adjusted by V.Beylouni 08/09/2005 */
     IF SUBFYL.CC_Seq > 0 AND LL_ALLOWEDIT AND (SUBFYL.Pay_Mode <> "C" OR UNPAID.Prm_Status <> "W") THEN DO:
        ENABLE B_ChgPremStatus WITH FRAME MAIN-FRAME.
     END.
     ELSE DO:
        DISABLE B_ChgPremStatus WITH FRAME MAIN-FRAME.
     END.
     IF /*SUBFYL.CC_Seq > 0 AND */ LL_ChgCollect THEN DO:
        /*MESSAGE   LL_ChgCollect.*/
        ENABLE B_Change WITH FRAME MAIN-FRAME.
     END.
     ELSE DO:
        /*MESSAGE " NOT SUBFYL.CC_Seq > 0 AND LL_ChgCollect ".*/
        DISABLE B_Change WITH FRAME MAIN-FRAME.
     END.
     IF SUBSTR(UNPAID.Col_Code,1,1) = "%" THEN DO:
        RUN lib\GetAName.p(UNPAID.Agt_Code, no, OUTPUT cDispatcher).
     END.
     ELSE DO:
        RUN lib\GetColct.p (UNPAID.Col_Code, no, OUTPUT cDispatcher).
     END.
     cDispatcher = cDispatcher + " (" + REPLACE(UNPAID.Col_Code,"%","Agent: ") + ", Col: " + UNPAID.CollectorCode + ")".
     
     CASE cUnpStatus:
        WHEN "Unpaid"    THEN cNotes = "is to be Collected Manually and is Still Unpaid.".
        WHEN "Waiting"   THEN cNotes = "was COLLECTED by a Check that is Still UNCLEARED.".
        WHEN "Recalled"  THEN cNotes = "was SENT for E-Collection but was RECALLED Prior to Receiving Clearance.".
        WHEN "Held Back" THEN cNotes = "was SUPPOSED to be SENT for E-Collection but was HELD BACK before sending it.".
        WHEN "Sent..."   THEN cNotes = "was SENT for E-Collection and we're Still Waiting to Receive Clearance.".
        WHEN "To Send"   THEN cNotes = "is TO BE SENT for E-Collection but is Not Yet Sent (Still in our Possession).".
     END CASE.
     cNotes = "(*)  Premium " + cNotes.
     DISPLAY SUBFYL.Endors_No cDispatcher cNotes WITH FRAME MAIN-FRAME.
  END.
  ELSE DO:
     LR_Unpaid = ?.
     /*MESSAGE "disable_change".*/
     DISABLE B_Change B_ChgPremStatus WITH FRAME MAIN-FRAME.
     HIDE cDispatcher cNotes SUBFYL.Endors_No IN FRAME MAIN-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CARDS-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN lib\CanDoIt.p ("ColChange", "ALLOW_EDIT", OUTPUT LL_AllowEdit).
   RUN lib\CanDoIt.p ("ColChange", "CHG_COLLECT", OUTPUT LL_ChgCollect).
   RUN lib\CanDoIt.p ("ColChange", "VIEW", OUTPUT LL_View).
   IF Not LL_AllowEdit THEN DO:
      DISABLE {&LIST-5} WITH FRAME {&FRAME-NAME}.
   END.
   IF Not LL_ChgCollect THEN DO:
      DISABLE {&LIST-6} WITH FRAME {&FRAME-NAME}.
   END.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Close.
END.

RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CCOLLECT_STS MAIN-FRAME 
PROCEDURE CCOLLECT_STS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:    Naja : case of waiting status in ccollect noting should be changed    
------------------------------------------------------------------------------*/
DEFINE BUFFER B-CCOLLECT FOR CCOLLECT .

FIND FIRST B-CCOLLECT WHERE B-CCOLLECT.SUB_SERNO = UNPAID.SerialNo 
                        AND B-CCOLLECT.StatusCode = "W" NO-LOCK NO-ERROR.
    IF AVAILABLE B-CCOLLECT THEN 
       RETURN "ERROR" .
    ELSE RETURN "" .

 RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeColAddress MAIN-FRAME 
PROCEDURE ChangeColAddress :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN root\address.w (LR_Persons, ? /*FRAME MAIN-FRAME:PARENT */, no).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangePremiumStatus MAIN-FRAME 
PROCEDURE ChangePremiumStatus :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_NewStatus    AS CHAR NO-UNDO.
DEF VAR LD_CYRate       AS DEC  NO-UNDO.
DEF VAR LC_UnpaidStatus AS CHAR NO-UNDO.
DEF VAR LC_Collector    AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.

RUN CCOLLECT_STS .
IF RETURN-VALUE <> "" THEN DO:
   MESSAGE "Premium of Policy#" TRIM(SUBFYL.Product) + "/" + TRIM(STRING(SUBFYL.Policy_No)) +
           (IF SUBFYL.Endors_No > 0 THEN "-" + TRIM(STRING(SUBFYL.Endors_No)) ELSE "") SKIP
              "is WAITING FOR Collection, Changing Premium Status is not Allowed" SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
   RETURN "ERROR".
END.
                     

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_UnpaidStatus = GetUnpaidStatus(UNPAID.Prm_Status,UNPAID.SerialNo, SUBFYL.CC_Seq)
          LC_NewStatus = (IF LC_UnpaidStatus = "Unpaid" THEN "Waiting" ELSE "Unpaid")
          LL_Work = no.
   CASE LC_UnpaidStatus:
        WHEN "To Send" OR
        WHEN "Sent..."   THEN LC_NewStatus = "Unpaid".
        WHEN "Recalled"  THEN LC_NewStatus = "Sent...".
        WHEN "Held Back" THEN LC_NewStatus = "To Send".
   END CASE.

   LC_Work = "Policy No:" + UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No)) +
             "   Receipt:" + TRIM(STRING(SUBFYL.Endors_No)) + CHR(10) +
             "The Status is Changed "  + "From: " + CAPS(LC_UnpaidStatus) + "    To: " + CAPS(LC_NewStatus). 

   MESSAGE "Sure you want to Change the Status of:"  SKIP(1)
           "Policy No:" UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No))  
           "Receipt:" TRIM(STRING(SUBFYL.Endors_No)) SKIP(1)
           "From:" CAPS(LC_UnpaidStatus) "   To:" CAPS(LC_NewStatus) SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".

   LD_CYRate = SUBFYL.LC_Net / SUBFYL.FC_Net.
   FIND B-UNPAID WHERE RECID(B-UNPAID) = LR_Unpaid EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-UNPAID THEN DO:
      MESSAGE "Premium Unpaid Record is Currently Locked by Another User," SKIP(1)
              "Please Try sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO, RETURN "ERROR".
   END.   

   IF (B-UNPAID.PaidFC = 0 AND
       B-UNPAID.Prm_Status = "U") OR
      (B-UNPAID.PaidFC = B-UNPAID.UnclearedFC AND
       B-UNPAID.Prm_Status = "W") THEN DO:
      IF LC_NewStatus <> "Unpaid" THEN DO:
         FIND BUF-SUBFYL WHERE RECID(BUF-SUBFYL) = RECID(SUBFYL) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE BUF-SUBFYL THEN DO:
            MESSAGE "Premium Subscription Record is Currently Locked by Another User," SKIP(1)
                    "Please Try sometimes later." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            UNDO, RETURN "ERROR".
         END.   
         /* Adjusted by V.Beylouni 08/09/2005 */
         IF BUF-SUBFYL.Pay_Mode = "K" OR BUF-SUBFYL.CC_Seq > 0 THEN DO:
            FIND CRCARDS WHERE CRCARDS.PIN = B-UNPAID.PIN
                           AND CRCARDS.CC_Seq = BUF-SUBFYL.CC_Seq NO-LOCK NO-ERROR.
            IF NOT AVAILABLE CRCARDS THEN DO:
               MESSAGE "Could Not find Card#" BUF-SUBFYL.CC_Seq "for PIN:" B-UNPAID.PIN SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               UNDO, RETURN "ERROR".
            END.
            ASSIGN LC_Collector = "_" + CRCARDS.CC_ID.
         END.
         ELSE DO:
            FIND BANKS WHERE BANKS.PIN = BUF-SUBFYL.Acc_PIN NO-LOCK NO-ERROR.
            IF NOT AVAILABLE BANKS THEN DO:
               MESSAGE "Could Not find Bank#" BUF-SUBFYL.ACC_PIN SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               UNDO, RETURN "ERROR".
            END.
            LC_Collector = "$" + STRING(BANKS.BankNo,"999") + STRING(BUF-SUBFYL.CC_Seq,"999").
         END.

         ASSIGN B-UNPAID.Prm_Status = "W"
                B-UNPAID.PaidFC = B-UNPAID.TotalFC - B-UNPAID.Discount
                B-UNPAID.PaidLC = B-UNPAID.TotalLC - ROUND(B-UNPAID.Discount * LD_CYRate, 2)
                B-UNPAID.UnclearedFC = B-UNPAID.PaidFC
                B-UNPAID.UnclearedLC = B-UNPAID.PaidLC
                B-UNPAID.CollectorCode = LC_Collector
                B-UNPAID.Col_Code = LC_Collector
                BUF-SUBFYL.Sub_Status = "W"
                BUF-SUBFYL.Pay_Mode   = "K".  /* Adjusted by V.Beylouni 08/09/2005 */
         FIND ALPSUBS WHERE ALPSUBS.ReferCode = B-UNPAID.ReferCode
                        AND ALPSUBS.SerialNo  = B-UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAIL ALPSUBS THEN DO:
             ASSIGN ALPSUBS.Sub_Status = "W".
         END.
         FIND BUF-SUBFYL WHERE RECID(BUF-SUBFYL) = RECID(SUBFYL) NO-LOCK NO-ERROR.
      END.
      ELSE DO:
         FIND BUF-SUBFYL WHERE RECID(BUF-SUBFYL) = RECID(SUBFYL) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE BUF-SUBFYL THEN DO:
            MESSAGE "Premium Subscription Record is Currently Locked by Another User," SKIP(1)
                    "Please Try sometimes later." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            UNDO, RETURN "ERROR".
         END.   
         ASSIGN B-UNPAID.Prm_Status = "U"
                B-UNPAID.PaidFC = 0
                B-UNPAID.PaidLC = 0
                B-UNPAID.UnclearedFC = 0
                B-UNPAID.UnclearedLC = 0
                BUF-SUBFYL.Sub_Status = "U"
                BUF-SUBFYL.Pay_Mode   = "C". /* Adjusted by V.Beylouni 08/09/2005 */
         FIND B-ALPSUBS WHERE B-ALPSUBS.ReferCode = B-UNPAID.ReferCode
                          AND B-ALPSUBS.SerialNo  = B-UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAIL B-ALPSUBS THEN DO:
             ASSIGN B-ALPSUBS.Sub_Status = "U".
         END.
         FIND BUF-SUBFYL WHERE RECID(BUF-SUBFYL) = RECID(SUBFYL) NO-LOCK NO-ERROR.
      END.
      FIND B-UNPAID WHERE RECID(B-UNPAID) = LR_Unpaid NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      FIND B-UNPAID WHERE RECID(B-UNPAID) = LR_Unpaid NO-LOCK NO-ERROR.
      MESSAGE "Premium Status has Changed - Please Redo Operation." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
END.
RUN DBSysLog IN DQ-LIB1 ("ACC", "ChangePremiumStatus", 20, LC_Work).
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreditCards MAIN-FRAME 
PROCEDURE CreditCards :
/*------------------------------------------------------------------------------
  Purpose:     RUN acc\CrCards.w (MAIN-REC, MAIN-WIN).
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN acc\CrCards.w (LR_Persons, ? /*FRAME MAIN-FRAME:PARENT */).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LI_PIN LC_HolderName LI_Status LI_Unpaid LI_Option CB_Option 
          LC_Collector cNotes cDispatcher 
      WITH FRAME MAIN-FRAME.
  ENABLE LI_PIN Btn_Print Btn_Help Btn_Close CARDS-BRW main-brw UNP-BRW cNotes 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenPolicy MAIN-FRAME 
PROCEDURE OpenPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   IF NOT PRODUCT.Group_Pol OR
      (PRODUCT.Group_Pol AND
       LL_GrpOldNoData) THEN DO:
      ASSIGN LC_Program = GetProgram("insur\PolMain.w", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM, "View", ?).
   END.
   ELSE DO:
      ASSIGN LC_Program = GetProgram("insur\group\Groups.w", GL_Develop).
      RUN VALUE(LC_Program) (POLCOM.PIN).
   END.
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW
          FOR EACH POLCOM WHERE POLCOM.PIN = LI_PIN
                            AND POLCOM.Rec_Type = "1" 
                            AND (IF LI_Status = 1 
                                    THEN yes ELSE 
                                    INDEX("AIS",POLCOM.Status_Code) > 0)NO-LOCK,
              EACH CURRENCY OF POLCOM NO-LOCK,
              EACH PRODUCT OF POLCOM NO-LOCK.
   OPEN QUERY CARDS-BRW 
          FOR EACH CRCARDS WHERE CRCARDS.PIN = LI_PIN NO-LOCK,
              EACH CCARDSP OF CRCARDS NO-LOCK.
   RUN OpenUnpaidQuery.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenUnpaidQuery MAIN-FRAME 
PROCEDURE OpenUnpaidQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LI_Unpaid = 1 THEN DO:
      OPEN QUERY UNP-BRW
             FOR EACH UNPAID WHERE UNPAID.PIN = LI_PIN
                               AND (UNPAID.Prm_Status = "U" OR
                                    UNPAID.Prm_Status = "W") 
                               AND (UNPAID.ReferCode = "POL#" OR
                                    UNPAID.ReferCode = "REF#") NO-LOCK,
                 EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = UNPAID.Cur_Code NO-LOCK,
                 EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK
                   BY UNPAID.DueDate
                   BY UNPAID.Product
                   BY UNPAID.Policy_No.
   END.
   ELSE DO:
      OPEN QUERY UNP-BRW
             FOR EACH UNPAID WHERE UNPAID.PIN = LI_PIN
                               AND (UNPAID.Prm_Status = "U" OR
                                    UNPAID.Prm_Status = "W") 
                               AND (UNPAID.ReferCode = "POL#" OR
                                    UNPAID.ReferCode = "REF#") 
                               AND UNPAID.Product = POLCOM.Product
                               AND UNPAID.Policy_no = POLCOM.Policy_no NO-LOCK,
                 EACH B-CURRENCY WHERE B-CURRENCY.Cur_Code = UNPAID.Cur_Code NO-LOCK,
                 EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK
                   BY UNPAID.DueDate
                   BY UNPAID.Product
                   BY UNPAID.Policy_No.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_GrpOldNoData = no.
   RUN lib\SysParam.p ("_SYSTEM.INI", "_GRP-OLD-NODATA", OUTPUT LC_Work).

    IF RETURN-VALUE = "" THEN 
       LL_GrpOldNoData = (LC_Work = "no").
   ASSIGN LL_GrpOldNoData = LL_GrpOldNoData AND POLCOM.OldSystem
          cPINVar = "".
   RUN lib\GetUVar.p ("VAR", "PIN", OUTPUT cPINVar).
   IF cPINVar <> "*" THEN DO:
      LI_PIN = INTEGER(cPINVar).
   END.
   FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
                AND CODES.Code = "CANCEL-LIST" NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN
      ASSIGN LC_CancelList = CODES.Eng_Full
             LC_CancelCol  = CODES.Eng_Short.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateAllPolicies MAIN-FRAME 
PROCEDURE UpdateAllPolicies :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LI_Unpaid = 2 THEN DO:  /* Selected Policy Only */
      RUN UpdateOnePolicy.
      RETURN "".
   END.
   GET FIRST MAIN-BRW.
   DO WHILE AVAILABLE POLCOM:
      RUN UpdateOnePolicy.
      GET NEXT MAIN-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateCollector MAIN-FRAME 
PROCEDURE UpdateCollector :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_Error = 0.
   CASE LC_What:
        WHEN "1" THEN DO:   /* Change ALL In Force Policies */
           LL_Work = no.
           MESSAGE "Sure you want to Change the Collector to" SKIP(1)
                   "become:" LC_Collector "-" LC_ColName SKIP(1)
                   "on ALL " (IF LI_Status = 1 THEN "" ELSE "IN FORCE") 
                       "POLICIES of" SKIP
                   "PIN:" TRIM(STRING(LI_PIN)) "-" LC_HolderName SKIP(1)
                   "Notes:  1- Only IN Force Policies will be Updated," SKIP
                   "            2- Unpaid Premium WILL" (IF LI_Option = 1 THEN "NOT" ELSE "") 
                              "BE UPDATED." SKIP(1)
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Changing Collector on PolicyHolder Policies..."
            UPDATE LL_Work.
           IF NOT LL_Work THEN RETURN "ERROR".
           RUN UpdateAllPolicies.
         END.
        WHEN "2" THEN DO:   /* Change Selected Policy Only */
           ASSIGN LL_Work = no
                  LC_Work = "Unpaid Premiums WILL " + (IF LI_Option = 1 THEN "NOT" ELSE "") +
                            " BE UPDATED.".
           MESSAGE "Sure you want to Change the Collector on" SKIP(1)
                   "Policy:" POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No)) SKIP(1)
                   "From:" POLCOM.Col_Code  "  To:" LC_Collector SKIP(1)
                   LC_Work SKIP(1)
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Changing Collector on On Policiy..."
            UPDATE LL_Work.
           IF NOT LL_Work THEN RETURN "ERROR".
           RUN UpdateOnePolicy.
         END.
        WHEN "3" THEN DO:   /* Change Unpaid Premium Only */
           LC_Work = "".
           IF cUnpStatus = "To Send" OR
              cUnpStatus = "Sent..." THEN DO:
              LC_Work = "ATTENTION! Only the Dispatcher will be Changed.".
           END.
           LL_Work = no.
           MESSAGE "Sure you want to Change the Collector on" SKIP(1)
                   "Premium:" UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No)) + "/" +
                     TRIM(STRING(SUBFYL.Endors_No)) SKIP(1)
                   "From:" UNPAID.Col_Code  "  To:" LC_Collector SKIP(1)
                   LC_Work SKIP(1)
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Changing Collector on Unpaid Premium..."
            UPDATE LL_Work.
           IF NOT LL_Work THEN RETURN "ERROR".
           FIND B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                           AND B-POLCOM.Product = UNPAID.Product
                           AND B-POLCOM.Policy_No = UNPAID.Policy_No NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-POLCOM THEN DO:
              MESSAGE "Could Not Find Premium Current Policy Record!" SKIP(1)
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
           END.
           RUN UpdateOnePremium.
         END.
   END CASE.
   IF RETURN-VALUE = "" THEN DO:
      IF LI_Error = 0 THEN DO:
         MESSAGE "Update Successfully Done." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         MESSAGE "At Least" TRIM(STRING(LI_Error)) "Unpaid Premiums were Not Updated" SKIP(1)
                 "but, Policy was Successfully Updated." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      CASE LC_What:
           WHEN "1" THEN DO:   /* Change ALL In Force Policies */
              RUN OpenQuery.
              APPLY "ENTRY" TO MAIN-BRW.
              APPLY "VALUE-CHANGED" TO MAIN-BRW.
            END.
           WHEN "2" THEN DO:   /* Change Selected Policy Only */
              MAIN-BRW:REFRESH().
              RUN OpenUnpaidQuery.
              APPLY "ENTRY" TO MAIN-BRW.
              APPLY "VALUE-CHANGED" TO MAIN-BRW.
            END.
           WHEN "3" THEN DO:   /* Change Unpaid Premium Only */
              UNP-BRW:REFRESH().
              APPLY "ENTRY" TO UNP-BRW.
              APPLY "VALUE-CHANGED" TO UNP-BRW.
            END.
      END CASE.
   END.
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateOnePolicy MAIN-FRAME 
PROCEDURE UpdateOnePolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Collector = "Agent" THEN
      LC_NewColCode = "%" + POLCOM.Agt_Code.
   UPDATE-POLICY:
   DO TRANSACTION:
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                      AND B-POLCOM.Product = POLCOM.Product
                      AND B-POLCOM.Policy_No = POLCOM.Policy_No 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE B-POLCOM THEN DO:
         MESSAGE "Policy Record is Currently Locked by another User!" SKIP(1)
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO, RETURN "ERROR".
      END.
      IF INDEX("IAS",B-POLCOM.Status_Code) > 0 THEN DO:
         ASSIGN B-POLCOM.Col_Code = LC_NewColCode.
         IF SUBSTR (LC_NewColCode,1,1) <> "_" THEN 
            ASSIGN B-POLCOM.CC_Seq = 0 
                   B-POLCOM.Pay_Mode = "C" .
      END.
   END.
   FIND B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                   AND B-POLCOM.Product = POLCOM.Product
                   AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF LI_Option = 1 THEN RETURN "". /* From Now On */
   FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                     AND UNPAID.Product = POLCOM.Product
                     AND UNPAID.Policy_No = POLCOM.Policy_No NO-LOCK:
       IF LOOKUP(UNPAID.ReferCode, "POL#,REF#") > 0 THEN DO:
          FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
       END.
       LR_Unpaid = RECID(UNPAID).
       RUN UpdateOnePremium.
   END.
   FOR EACH UNPAID WHERE UNPAID.Prm_Status = "W"
                     AND UNPAID.Product = POLCOM.Product
                     AND UNPAID.Policy_No = POLCOM.Policy_No NO-LOCK:
       IF LOOKUP(UNPAID.ReferCode, "POL#,REF#") > 0 THEN DO:
          FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
       END.
       LR_Unpaid = RECID(UNPAID).
       RUN UpdateOnePremium.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateOnePremium MAIN-FRAME 
PROCEDURE UpdateOnePremium :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
UPDATE-UNPAID:
DO TRANSACTION 
   ON ERROR  UNDO UPDATE-UNPAID, RETURN "ERROR"
   ON ENDKEY UNDO UPDATE-UNPAID, RETURN "ERROR"
   ON QUIT   UNDO UPDATE-UNPAID, RETURN "ERROR"
   ON STOP   UNDO UPDATE-UNPAID, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

    RUN CCOLLECT_STS .
    IF RETURN-VALUE = "error" THEN DO:
       MESSAGE "Premium of Policy#" TRIM(SUBFYL.Product) + "/" + TRIM(STRING(SUBFYL.Policy_No)) +
            (IF SUBFYL.Endors_No > 0 THEN "-" + TRIM(STRING(SUBFYL.Endors_No)) ELSE "") SKIP
             "is WAITING FOR Collection, therefore, Neither Collector" SKIP 
              "Nor Dispatcher can be Changed!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
       LI_Error = LI_Error + 1.
       RETURN "ERROR".
    END.
   IF LC_Collector = "Agent" THEN
      LC_NewColCode = "%" + UNPAID.Agt_Code.
   FIND B-UNPAID WHERE RECID(B-UNPAID) = LR_Unpaid EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-UNPAID THEN DO:
       MESSAGE "Premium Unpaid Record for: " 
                UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No)) + "/" +
                TRIM(STRING(SUBFYL.Endors_no)) SKIP(1)
               "is Currently Locked by another User!" SKIP(1)
               "Please try sometimes Later." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       UNDO UPDATE-UNPAID, RETURN "ERROR".
    END.
   
   IF LOOKUP(B-UNPAID.ReferCode, "POL#,REF#") = 0 THEN DO:
      ASSIGN B-UNPAID.Collector = LC_NewColCode
             B-UNPAID.Col_Code  = LC_NewColCode.  /* Col_Code = DISPATCHER */
   END.
   ELSE DO:
      IF AVAILABLE SUBFYL THEN DO:
         IF B-UNPAID.Prm_Status = "W" THEN DO:
            /* LOOKUP(B-UNPAID.Product, LC_CancelList) > 0 AND
            LOOKUP(LC_NewColCode, LC_CancelCol) > 0 THEN DO: */
            LI_Error = LI_Error + 1.
            MESSAGE "Premium of Policy#" TRIM(SUBFYL.Product) + "/" + TRIM(STRING(SUBFYL.Policy_No)) +
                    (IF SUBFYL.Endors_No > 0 THEN "-" + TRIM(STRING(SUBFYL.Endors_No)) ELSE "") SKIP
                    "is WAITING FOR Collection, therefore, Neither Collector" SKIP 
                    "Nor Dispatcher can be Changed!" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
         ELSE DO: 
            IF INDEX("KB", SUBFYL.Pay_Mode) = 0 THEN DO:
               ASSIGN B-UNPAID.Col_Code  = LC_NewColCode        /* Dispatcher */
                      B-UNPAID.Collector = LC_NewColCode.       /* Collector */
                      
            END.
            ELSE DO:
               ASSIGN B-UNPAID.Col_Code  = LC_NewColCode        /* Dispatcher */
                      B-UNPAID.Collector = LC_NewColCode.       /* Collector */
            END.
         END.
      END.
   END.
   FIND B-UNPAID WHERE RECID(B-UNPAID) = LR_Unpaid NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetPaymentMode MAIN-FRAME 
FUNCTION GetPaymentMode RETURNS CHARACTER
  ( /* parameter-definitions */ ) :
DEF VAR cPaymentMode   AS CHAR NO-UNDO.
  CASE POLCOM.Pay_Mode:
       WHEN "A" THEN cPaymentMode = "in A/c: " + TRIM(STRING(POLCOM.Acc_PIN)) + "-" + STRING(POLCOM.Acc_PIN_Seq,"99").
       WHEN "B" THEN cPaymentMode = "B/Order:" + TRIM(STRING(POLCOM.Acc_PIN)) + "-" + STRING(POLCOM.Acc_PIN_Seq,"999").
       WHEN "C" THEN cPaymentMode = "".
       WHEN "K" THEN DO:
            RUN lib\GetCrdNo.p (POLCOM.Acc_PIN, POLCOM.CC_Seq, no, OUTPUT cPaymentMode).
            cPaymentMode = "(C#" + STRING(POLCOM.CC_Seq,"99") + ") " + cPaymentMode.
        END.
  END CASE.
  RETURN cPaymentMode.   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetUnpaidPaymentMode MAIN-FRAME 
FUNCTION GetUnpaidPaymentMode RETURNS CHARACTER
  ( uReferCode AS CHAR,
    uTotalFC   AS DEC,
    uPrm_Status AS CHAR,
    sAcc_PIN   AS INT,
    sACC_PIN_Seq AS INT,
    sCC_Seq    AS INT,
    sPay_Mode  AS CHAR) :
DEF VAR cPaymentMode   AS CHAR NO-UNDO.
  cPaymentMode = "".
  IF uReferCode = "POL#" AND
     uTotalFC > 0 THEN DO:
     CASE sPay_Mode:
          WHEN "A" THEN cPaymentMode = "in A/c: " + TRIM(STRING(sAcc_PIN)) + "-" + STRING(sAcc_PIN_Seq,"99").
          WHEN "B" THEN cPaymentMode = "B/Order:" + TRIM(STRING(sAcc_PIN)) + "-" + STRING(sAcc_PIN_Seq,"999").
          WHEN "C" THEN cPaymentMode = "Cash/Check".
          WHEN "K" THEN DO:
               RUN lib\GetCrdNo.p (sAcc_PIN, sCC_Seq, no, OUTPUT cPaymentMode).
               cPaymentMode = "(C#" + STRING(sCC_Seq,"99") + ") " + cPaymentMode.
               IF uPrm_Status = "U" THEN
                  cPaymentMode = "(C#" + STRING(sCC_Seq,"99") + ") " + 
                                 " Changed to Cash/Check!!!".
           END.
     END CASE.
  END.
  RETURN cPaymentMode.   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetUnpaidStatus MAIN-FRAME 
FUNCTION GetUnpaidStatus RETURNS CHARACTER
  ( uPrm_Status AS CHAR,
    uSerialNo   AS INT,
    sCC_Seq AS INT) :
DEF VAR cStatus AS CHAR NO-UNDO.
  cStatus = "Unpaid".
  IF uPrm_Status = "W" THEN DO:
     IF sCC_Seq > 0 THEN DO:
        cStatus = "To Send".
        FIND FIRST CCOLLECT WHERE CCOLLECT.Sub_SerNo = uSerialNo
                              AND CCOLLECT.StatusCode = "W" NO-LOCK NO-ERROR.
        IF AVAILABLE CCOLLECT THEN
           cStatus = "Sent...".
     END.
     ELSE DO:
        cStatus = "Waiting".
     END.
  END.
  ELSE DO:
     IF sCC_Seq > 0 THEN DO:
        FIND FIRST CCOLLECT WHERE CCOLLECT.Sub_SerNo = uSerialNo
                              AND CCOLLECT.StatusCode = "W" NO-LOCK NO-ERROR.
        IF AVAILABLE CCOLLECT THEN
           cStatus = "Recalled".
        ELSE
           cStatus = "Held Back".
     END.
  END.
  RETURN cStatus.   /* Function return value. */
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

