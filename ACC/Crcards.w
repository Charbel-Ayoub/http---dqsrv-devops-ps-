&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-UNPAID FOR UNPAID.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  acc\crcards.w
      PURPOSE:  PIN's Credit Cards
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           CRCARDS
&SCOPED-DEFINE MAIN-TABLE       CRCARDS
&SCOPED-DEFINE MAIN-KEY         CRCARDS.PIN
&SCOPED-DEFINE MAIN-KEY1        CRCARDS.CC_Seq
&SCOPED-DEFINE MAIN-LOG         String(CRCARDS.PIN,">>>>>>>9") + "-" + String(CRCARDS.CC_Seq,">9")
&SCOPED-DEFINE MAIN-WHERE       WHERE CRCARDS.PIN = LI_PIN NO-LOCK, EACH CCARDSP OF CRCARDS 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_BankName LC_Branch LC_CardName
&SCOPED-DEFINE MKL              CRCARDS.CC_ID 
&SCOPED-DEFINE M-DEL-MSG        "Card Seq: " + string({&MAIN-KEY1},"99") SKIP ~
                                "Card No.: " + STRING(CRCARDS.CC_NO,CCARDSP.CC_Format) SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            CRCARDS.CC_ID:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         CRCARDS.CC_ID
&SCOPED-DEFINE M-NXT-P          B_OK_MAIN
&SCOPED-DEFINE MANDATORY-LIST   CC_ID 
&SCOPED-DEFINE RETURN-LIST      CRCARDS.CC_Stopped, CRCARDS.SNACard
&SCOPED-DEFINE CAPS-LIST        CRCARDS.CC_ID
&SCOPED-DEFINE MAIN-VALIDATE    acc\crcards.vld
/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID         NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID        NO-UNDO.
      FIND PERSONS WHERE PERSONS.PIN = 90872 NO-LOCK NO-ERROR.
      IF AVAILABLE PERSONS THEN ENTITY-RECID = RECID(PERSONS).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_PIN     LIKE ADDRESS.PIN       NO-UNDO.
DEF VAR LL_Moral   AS LOG                 NO-UNDO.
DEF VAR LC_FORMAT  LIKE CCARDSP.CC_Format NO-UNDO.
DEF VAR LC_Program AS CHAR                NO-UNDO.
DEF VAR LI_Serial  AS INT                 NO-UNDO.
DEF VAR LL_FirstTime AS LOG INIT False    NO-UNDO.
DEF VAR LI_BankPIN  LIKE ADDRESS.PIN      NO-UNDO.
DEF VAR LI_CCSeq   AS INT   NO-UNDO.
DEF VAR POL-RECID  AS RECID   NO-UNDO.
DEF VAR LL_EditCardNo AS LOG NO-UNDO.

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
&Scoped-define INTERNAL-TABLES CRCARDS CCARDSP POLCOM

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CRCARDS.CC_Seq CRCARDS.CC_ID ~
(STRING (CRCARDS.CC_NO,CCARDSP.CC_Format)) CRCARDS.CC_Expiry 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CRCARDS ~
      WHERE CRCARDS.PIN = LI_PIN NO-LOCK, ~
      EACH CCARDSP OF CRCARDS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CRCARDS ~
      WHERE CRCARDS.PIN = LI_PIN NO-LOCK, ~
      EACH CCARDSP OF CRCARDS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CRCARDS CCARDSP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CRCARDS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CCARDSP


/* Definitions for BROWSE POL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-POL-BRW ~
Trim(POLCOM.Product) +  "/"  + Trim(String(POLCOM.Policy_No)) ~
ENTRY(INDEX("IA", POLCOM.Status_Code), "In Force,Amended") ~
(IF POLCOM.CC_Seq = 0 THEN (Entry(Index("CAB",POLCOM.Pay_Mode),"Cash/Check,In Account,Bank Order") ) ELSE ((IF POLCOM.CC_Seq = LI_CCSeq THEN "Above Selected"  ELSE "Different")  + " Card/Acc")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-POL-BRW 
&Scoped-define QUERY-STRING-POL-BRW FOR EACH POLCOM ~
      WHERE POLCOM.PIN = LI_MPIN ~
 AND POLCOM.Rec_Type = "1" ~
 AND (POLCOM.Status_Code = "I" ~
  OR POLCOM.Status_Code = "A") NO-LOCK
&Scoped-define OPEN-QUERY-POL-BRW OPEN QUERY POL-BRW FOR EACH POLCOM ~
      WHERE POLCOM.PIN = LI_MPIN ~
 AND POLCOM.Rec_Type = "1" ~
 AND (POLCOM.Status_Code = "I" ~
  OR POLCOM.Status_Code = "A") NO-LOCK.
&Scoped-define TABLES-IN-QUERY-POL-BRW POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-POL-BRW POLCOM


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-POL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Delete B_ORDER B_Reports ~
B_HELP Btn_Done MAIN-BRW POL-BRW 
&Scoped-Define DISPLAYED-FIELDS CRCARDS.CC_Seq CRCARDS.Cur_List ~
CRCARDS.SNACard CRCARDS.CC_BDLNo CRCARDS.CC_BranchNo CRCARDS.CC_IntNo ~
CRCARDS.CC_NO CRCARDS.CC_Stopped 
&Scoped-define DISPLAYED-TABLES CRCARDS
&Scoped-define FIRST-DISPLAYED-TABLE CRCARDS
&Scoped-Define DISPLAYED-OBJECTS Li_MPIN LC_MName LC_CardName LC_BankName ~
LC_Branch LC_CCID ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CRCARDS.CC_Seq CRCARDS.Cur_List CRCARDS.SNACard ~
CRCARDS.CC_BDLNo CRCARDS.CC_BranchNo CRCARDS.CC_IntNo CRCARDS.CC_NO ~
CRCARDS.CC_Expiry CRCARDS.CC_Stopped ORDER-FILL 
&Scoped-define List-2 CRCARDS.Cur_List CRCARDS.SNACard CRCARDS.CC_BDLNo ~
CRCARDS.CC_BranchNo CRCARDS.CC_IntNo CRCARDS.CC_Expiry CRCARDS.CC_Stopped 
&Scoped-define List-3 CRCARDS.CC_ID CRCARDS.CC_Expiry CRCARDS.CC_Stopped 
&Scoped-define List-4 RECT-17 RECT-18 POLCOM.Who_Pays POLCOM.Pay_Mode ~
POLCOM.PolicyName LC_Payer hPaidBy hPayMode 
&Scoped-define List-5 CRCARDS.CC_BDLNo LC_BankName CRCARDS.CC_BranchNo ~
LC_Branch CRCARDS.CC_IntNo 
&Scoped-define List-6 RECT-16 RECT-15 LC_CardName 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_SetPayMode 
     LABEL "Pay Policy Using ..." 
     SIZE 77.8 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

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

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE hPaidBy AS CHARACTER FORMAT "X(256)":U INITIAL " Paid by" 
      VIEW-AS TEXT 
     SIZE 8.6 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE hPayMode AS CHARACTER FORMAT "X(256)":U INITIAL " Pay Mode" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_BankName AS CHARACTER FORMAT "X(30)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 38.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LC_BKName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Bank" 
      VIEW-AS TEXT 
     SIZE 69.2 BY .62
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Branch AS CHARACTER FORMAT "X(30)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 38.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LC_BrName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Branch" 
      VIEW-AS TEXT 
     SIZE 69.2 BY .62
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CardName AS CHARACTER FORMAT "X(50)" 
     VIEW-AS FILL-IN 
     SIZE 46.4 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 23.

DEFINE VARIABLE LC_CCID AS CHARACTER FORMAT "X(256)":U 
     LABEL "Card#" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT "X(50)":U 
     LABEL "Card Holder" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 89.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Payer AS CHARACTER FORMAT "X(256)":U 
     LABEL "Payer" 
      VIEW-AS TEXT 
     SIZE 69.2 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_MPIN AS INTEGER FORMAT "->>>>>>>9":U INITIAL 0 
     LABEL "Credit Cards of PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 58.4 BY 1.81.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 57 BY .29
     BGCOLOR 0 FGCOLOR 0 .

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 57 BY .29
     BGCOLOR 0 FGCOLOR 0 .

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.6 BY 3.71.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.6 BY 3.71.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 1 GRAPHIC-EDGE  NO-FILL 
     SIZE 58.4 BY 10.48
     FGCOLOR 0 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.6 BY 1.86.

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
      CRCARDS, 
      CCARDSP SCROLLING.

DEFINE QUERY POL-BRW FOR 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CRCARDS.CC_Seq FORMAT "99":U COLUMN-FGCOLOR 4
      CRCARDS.CC_ID FORMAT "XXXX":U
      (STRING (CRCARDS.CC_NO,CCARDSP.CC_Format)) COLUMN-LABEL "Card No." FORMAT "X(23)":U
      CRCARDS.CC_Expiry COLUMN-LABEL "Expiry date" FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 54.6 BY 4.43
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Credit Cards / Bank A/cs".

DEFINE BROWSE POL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS POL-BRW MAIN-WIN _STRUCTURED
  QUERY POL-BRW DISPLAY
      Trim(POLCOM.Product) +  "/"  + Trim(String(POLCOM.Policy_No)) COLUMN-LABEL "Policy No" FORMAT "X(14)":U
            COLUMN-FONT 4
      ENTRY(INDEX("IA", POLCOM.Status_Code), "In Force,Amended") COLUMN-LABEL "Status" FORMAT "X(9)":U
      (IF POLCOM.CC_Seq = 0 THEN (Entry(Index("CAB",POLCOM.Pay_Mode),"Cash/Check,In Account,Bank Order") )
ELSE ((IF POLCOM.CC_Seq = LI_CCSeq THEN "Above Selected"  ELSE "Different")  + " Card/Acc")) COLUMN-LABEL "Paid using" FORMAT "X(25)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 54.6 BY 5
         BGCOLOR 15 FGCOLOR 1 FONT 4.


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
         AT COL 21.01 ROW 3.17
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 2.4 HELP
          "View  Selected Record"
     B_Add AT ROW 1.38 COL 8.2 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 13.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 19.4 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 91.2 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 96.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 102.4 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 108.4 HELP
          "Exit this Process"
     Li_MPIN AT ROW 1.52 COL 54.8 COLON-ALIGNED
     LC_MName AT ROW 3.29 COL 13.8 COLON-ALIGNED
     MAIN-BRW AT ROW 4.57 COL 1.6 HELP
          "Select Credit Card"
     CRCARDS.CC_ID AT ROW 4.81 COL 65.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Card ID" FORMAT "XXXX"
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CRCARDS.CC_Seq AT ROW 4.81 COL 106 COLON-ALIGNED
          LABEL "Seq#"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_CardName AT ROW 6.05 COL 65.2 COLON-ALIGNED NO-LABEL
     CRCARDS.Cur_List AT ROW 7.48 COL 64.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 28.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CRCARDS.SNACard AT ROW 7.52 COL 113 RIGHT-ALIGNED HELP
          "Your Company Private Card"
          LABEL "Company Card"
          VIEW-AS TOGGLE-BOX
          SIZE 18 BY .95
          FGCOLOR 1 FONT 4
     CRCARDS.CC_BDLNo AT ROW 8.57 COL 64.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Bank#" FORMAT ">>9"
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_BankName AT ROW 8.57 COL 72.2 COLON-ALIGNED NO-LABEL
     CRCARDS.CC_BranchNo AT ROW 9.67 COL 64.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Branch" FORMAT ">99"
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Branch AT ROW 9.67 COL 72.2 COLON-ALIGNED NO-LABEL
     POL-BRW AT ROW 10.05 COL 1.6
     CRCARDS.CC_IntNo AT ROW 10.86 COL 64.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Int#"
          VIEW-AS FILL-IN 
          SIZE 46.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CRCARDS.CC_NO AT ROW 12.05 COL 72.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 38.6 BY 1.05
          FGCOLOR 1 FONT 23
     LC_CCID AT ROW 12.1 COL 64.4 COLON-ALIGNED
     CRCARDS.CC_Expiry AT ROW 13.81 COL 77.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Valid until" FORMAT "99/99/9999"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CRCARDS.CC_Stopped AT ROW 13.95 COL 96
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .95
          FGCOLOR 1 FONT 23
     B_OK_MAIN AT ROW 15.48 COL 57.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 15.48 COL 73 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 15.48 COL 107.6 HELP
          "Help"
     POLCOM.Who_Pays AT ROW 16.62 COL 3.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Client", "C":U,
"Agent", "A":U,
"3rd Party", "3":U
          SIZE 12.8 BY 2.62
          FGCOLOR 1 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 115 BY 19.38
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Pay_Mode AT ROW 16.62 COL 19.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Cash/Check", "C":U,
"in Account", "A":U,
"Bank Order", "B":U,
"Credit Card", "K":U
          SIZE 16 BY 3.14
          FGCOLOR 4 FONT 4
     Bn_SetPayMode AT ROW 18.76 COL 37.6 HELP
          "Pay Policy Using ..."
     ORDER-FILL AT ROW 1.67 COL 82.8 COLON-ALIGNED NO-LABEL
     POLCOM.PolicyName AT ROW 15.14 COL 10.6 COLON-ALIGNED
          LABEL "P/Holder"
           VIEW-AS TEXT 
          SIZE 102.4 BY .62
          BGCOLOR 1 FGCOLOR 15 FONT 4
     LC_Payer AT ROW 15.86 COL 43.8 COLON-ALIGNED
     hPaidBy AT ROW 15.91 COL 2.4 NO-LABEL
     hPayMode AT ROW 15.91 COL 17.2 COLON-ALIGNED NO-LABEL
     LC_BKName AT ROW 16.62 COL 43.8 COLON-ALIGNED
     LC_BrName AT ROW 17.29 COL 43.8 COLON-ALIGNED
     TOOLBAR-RECT AT ROW 1.14 COL 1.6
     RECT-16 AT ROW 7.14 COL 57.4
     Btn-RECT AT ROW 15.24 COL 56.8
     RECT-17 AT ROW 16.19 COL 1.6
     RECT-9 AT ROW 4.57 COL 56.8
     RECT-15 AT ROW 13.38 COL 57.4
     RECT-18 AT ROW 16.19 COL 18
     "Policies" VIEW-AS TEXT
          SIZE 9.2 BY .67 AT ROW 9.29 COL 1.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 115 BY 19.38
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-UNPAID B "?" ? ims UNPAID
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Person's Credit Cards"
         COLUMN             = 37.4
         ROW                = 8
         HEIGHT             = 19.38
         WIDTH              = 115
         MAX-HEIGHT         = 19.38
         MAX-WIDTH          = 127.2
         VIRTUAL-HEIGHT     = 19.38
         VIRTUAL-WIDTH      = 127.2
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_MName MAIN-FRAME */
/* BROWSE-TAB POL-BRW LC_Branch MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:MOVABLE          = TRUE.

/* SETTINGS FOR BUTTON Bn_SetPayMode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SetPayMode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CRCARDS-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CRCARDS-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CRCARDS.CC_BDLNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 5 EXP-LABEL EXP-FORMAT                                 */
ASSIGN 
       CRCARDS.CC_BDLNo:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN CRCARDS.CC_BranchNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 5 EXP-LABEL EXP-FORMAT                                 */
ASSIGN 
       CRCARDS.CC_BranchNo:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN CRCARDS.CC_Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2 3 EXP-LABEL EXP-FORMAT                      */
ASSIGN 
       CRCARDS.CC_Expiry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CRCARDS.CC_ID IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       CRCARDS.CC_ID:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       CRCARDS.CC_ID:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN CRCARDS.CC_IntNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 5 EXP-LABEL                                            */
/* SETTINGS FOR FILL-IN CRCARDS.CC_NO IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CRCARDS.CC_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR TOGGLE-BOX CRCARDS.CC_Stopped IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 3                                                      */
/* SETTINGS FOR FILL-IN CRCARDS.Cur_List IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN hPaidBy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 4                                       */
ASSIGN 
       hPaidBy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN hPayMode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       hPayMode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_BankName IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_BKName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_BKName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Branch IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN LC_BrName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_BrName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_CardName IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_CCID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Payer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LC_Payer:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN Li_MPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET POLCOM.Pay_Mode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       POLCOM.Pay_Mode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL                                     */
ASSIGN 
       POLCOM.PolicyName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
ASSIGN 
       RECT-17:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
ASSIGN 
       RECT-18:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CRCARDS.SNACard IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-R 1 2 EXP-LABEL EXP-HELP                             */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET POLCOM.Who_Pays IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       POLCOM.Who_Pays:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CRCARDS,ims.CCARDSP OF ims.CRCARDS"
     _Options          = "NO-LOCK"
     _Where[1]         = "CRCARDS.PIN = LI_PIN"
     _FldNameList[1]   > ims.CRCARDS.CC_Seq
"CRCARDS.CC_Seq" ? ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.CRCARDS.CC_ID
     _FldNameList[3]   > "_<CALC>"
"(STRING (CRCARDS.CC_NO,CCARDSP.CC_Format))" "Card No." "X(23)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CRCARDS.CC_Expiry
"CRCARDS.CC_Expiry" "Expiry date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE POL-BRW
/* Query rebuild information for BROWSE POL-BRW
     _TblList          = "ims.POLCOM"
     _Where[1]         = "POLCOM.PIN = LI_MPIN
 AND POLCOM.Rec_Type = ""1""
 AND (POLCOM.Status_Code = ""I""
  OR POLCOM.Status_Code = ""A"")"
     _FldNameList[1]   > "_<CALC>"
"Trim(POLCOM.Product) +  ""/""  + Trim(String(POLCOM.Policy_No))" "Policy No" "X(14)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"ENTRY(INDEX(""IA"", POLCOM.Status_Code), ""In Force,Amended"")" "Status" "X(9)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF POLCOM.CC_Seq = 0 THEN (Entry(Index(""CAB"",POLCOM.Pay_Mode),""Cash/Check,In Account,Bank Order"") )
ELSE ((IF POLCOM.CC_Seq = LI_CCSeq THEN ""Above Selected""  ELSE ""Different"")  + "" Card/Acc""))" "Paid using" "X(25)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE POL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  {incl\OnHelpX.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SetPayMode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SetPayMode MAIN-WIN
ON CHOOSE OF Bn_SetPayMode IN FRAME MAIN-FRAME /* Pay Policy Using ... */
DO:
   DEF VAR LL_Done          AS LOG    NO-UNDO.
   DEF VAR LL_UPDATE        AS LOG    NO-UNDO.
   DEF VAR LD_DiscountLC    AS DEC    NO-UNDO.
   DEF VAR LD_CYRate        AS DEC    NO-UNDO.
   DEF VAR i                AS INT    NO-UNDO.
   DEF VAR xStatus          AS CHAR   NO-UNDO .

   LL_Work = NO .  
   MESSAGE "Sure you want to " + Bn_SetPayMode:LABEL + "?" SKIP(1)  
           /*"(Note that Discounted and Partial Payments will be disregarded )" */
             "(Note that Partial Payments will be disregarded )" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Changing Policy Payment Mode..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   LI_Work = 0.

   FOR EACH UNPAID WHERE UNPAID.Prm_Status = "U"
                     AND UNPAID.Product = POLCOM.Product
                     AND UNPAID.Policy_No = POLCOM.Policy_No
                     AND UNPAID.PaidFC = 0 
                     AND UNPAID.ReferCode = "POL#"
                     AND LOOKUP(UNPAID.Cur_Code, CRCARDS.Cur_List) > 0 
                     /*AND UNPAID.DISCOUNT = 0 */  NO-LOCK:
       ASSIGN LI_Work  = LI_Work + 1.
   END.              
   IF LI_Work > 0 THEN DO:
      ASSIGN LL_Work = no
             LC_Work = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)).
      MESSAGE "Policy No." LC_Work "Have:" SKIP(1)
              TRIM(STRING(LI_Work)) "Unpaid Premium(s) which can be" SKIP
              "Settled Using the Same Card or A/c#" SKIP(1)
              "Would you like to do So?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Settling ALL UNPAID Premiums too?"
       UPDATE LL_Work.
   END.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   LL_Done = no.
   CHANGE-PAYMODE:
   DO TRANSACTION
      ON ERROR   UNDO CHANGE-PAYMODE, LEAVE CHANGE-PAYMODE
      ON ENDKEY  UNDO CHANGE-PAYMODE, LEAVE CHANGE-PAYMODE
      ON QUIT    UNDO CHANGE-PAYMODE, LEAVE CHANGE-PAYMODE
      ON STOP    UNDO CHANGE-PAYMODE, LEAVE CHANGE-PAYMODE:
      FIND POLCOM WHERE RECID(POLCOM) = POL-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Policy is currently Locked by Another User" SKIP
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO CHANGE-PAYMODE, RETURN NO-APPLY.
      END.
      IF CRCARDS.PIN = POLCOM.PIN THEN DO:
         ASSIGN POLCOM.Acc_PIN  = POLCOM.PIN
                POLCOM.Acc_PIN_Seq = 0
                POLCOM.CC_Seq   = CRCARDS.CC_Seq
                POLCOM.Col_Code = "_" + CRCARDS.CC_ID
                POLCOM.Pay_Mode = "K"
                POLCOM.Who_Pays = "C".
      END.
      ELSE DO:
         ASSIGN POLCOM.Acc_PIN  = CRCards.PIN
                POLCOM.Acc_PIN_Seq = 0
                POLCOM.Col_Code = "_" + CRCARDS.CC_ID
                POLCOM.CC_Seq   = CRCARDS.CC_Seq
                POLCOM.Pay_Mode = "K"
                POLCOM.Who_Pays = "3".
      END.
      IF LL_Work THEN DO:
         DO i = 1 TO 2:
            xStatus = ENTRY(i,"U,W").
            FOR EACH UNPAID WHERE UNPAID.Prm_Status = xStatus
                              AND UNPAID.Product = POLCOM.Product
                              AND UNPAID.Policy_No = POLCOM.Policy_No
                              AND UNPAID.ReferCode = "POL#"
                              AND UNPAID.PaidFC = 0 /* Patricia 21/06/2005 */
                              AND LOOKUP(UNPAID.Cur_Code, CRCARDS.Cur_List) > 0 
                              /*AND UNPAID.DISCOUNT = 0 */  NO-LOCK:
             
/***ADJ BY E.BITAR FOR 2ND RUN AUDI COLLECTIONS TXT FILE. ON 21/07/2000 */                                    
              LL_UPDATE = NO.                
              FIND FIRST CCOLLECT WHERE CCOLLECT.SUB_SERNO = UNPAID.SerialNo 
                                  AND CCOLLECT.StatusCode = "W" NO-LOCK NO-ERROR.
              IF NOT AVAILABLE CCOLLECT THEN DO:
                 LL_UPDATE = YES.
              END.
              ELSE DO:
                 IF CCOLLECT.CC_ID = "AUD" THEN LL_UPDATE = YES.
              END.
              IF  LL_UPDATE = YES THEN DO:
/***END OF ADJ  */                                    
                FIND B-UNPAID WHERE RECID(B-UNPAID) = RECID(UNPAID) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF NOT AVAILABLE B-UNPAID THEN DO:
                   MESSAGE "At Least 1 UNPAID Premium is currently Locked by Another User" SKIP
                           "Please try sometimes later." SKIP(1)
                      VIEW-AS ALERT-BOX INFORMATION.
                   UNDO CHANGE-PAYMODE, LEAVE CHANGE-PAYMODE.
                END.
                LD_DiscountLC = 0.
                IF UNPAID.Discount <> 0 THEN DO:
                   RUN lib\GetCYRat.p (UNPAID.DueDate, UNPAID.Cur_Code, OUTPUT LD_CYRate).
                   ASSIGN LD_DiscountLC = ROUND(UNPAID.Discount * LD_CYRate, 2).
                END.
                ASSIGN B-UNPAID.PIN      = POLCOM.Acc_PIN
                       B-UNPAID.CollectorCode = "_" + CRCARDS.CC_ID
                       B-UNPAID.Col_Code      = POLCOM.Col_Code
                       B-UNPAID.CollectorCode = POLCOM.Col_Code
                       B-UNPAID.PaidFC        = UNPAID.TotalFC - UNPAID.Discount
                       B-UNPAID.PaidLC        = UNPAID.TotalLC - LD_DiscountLC
                       B-UNPAID.UnclearedFC   = UNPAID.TotalFC - UNPAID.Discount
                       B-UNPAID.UnclearedLC   = UNPAID.TotalLC - LD_DiscountLC  
                       B-UNPAID.Prm_Status    = "W".
                FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF NOT AVAILABLE SUBFYL THEN DO:
                   MESSAGE "At Least 1 SUBSCRIPTION Premium is currently Locked by Another User" SKIP
                           "Please try sometimes later." SKIP(1)
                      VIEW-AS ALERT-BOX INFORMATION.
                   UNDO CHANGE-PAYMODE, LEAVE CHANGE-PAYMODE.
                END.
                ASSIGN SUBFYL.Pay_Mode = POLCOM.Pay_Mode
                       SUBFYL.Acc_PIN  = POLCOM.Acc_PIN
                       SUBFYL.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
                       SUBFYL.CC_Seq = POLCOM.CC_Seq
                       SUBFYL.Sub_Status = "W"
                       SUBFYL.Who_Pays = POLCOM.Who_Pays.
              END.         
            END.
         END.
      END.
      LL_Done = yes.
   END.
   IF NOT LL_Done THEN DO:
      MESSAGE "Operation Was Aborted!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   POL-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO POL-BRW.
   APPLY "ENTRY" TO POL-BRW.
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


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF PERSONS.Status_Code <> "0" THEN DO:
      MESSAGE "PIN Status Must Be NORMAL."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   HIDE {&LIST-4} IN FRAME MAIN-FRAME.
   {incl\TM-Add.i}
   APPLY "VALUE-CHANGED" TO POL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   HIDE {&LIST-4} Bn_SetPayMode LC_BKName LC_BrName
     IN FRAME MAIN-FRAME.
   RUN CheckCardTrn.
   LL_EditCardNo = (RETURN-VALUE = "").
   {incl\TM-Edit.i}
   APPLY "VALUE-CHANGED" TO POL-BRW.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-FRAME /* OK */
DO:
   IF LC_Action = "Edit" THEN DO:
      IF NOT LL_FirstTime THEN DO:
         LL_FirstTime = yes.
         RUN MAIN-PRE-EDIT.
      END.
   END.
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


&Scoped-define SELF-NAME CRCARDS.CC_BDLNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_BDLNo MAIN-WIN
ON HELP OF CRCARDS.CC_BDLNo IN FRAME MAIN-FRAME /* Bank# */
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = SELF:SCREEN-VALUE
          LH_PARENT:SENSITIVE = no.
   RUN help\CBanks.w(False, INPUT-OUTPUT LC_RETURN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" THEN DO:
      SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN).
   END.
   ASSIGN {&SELF-NAME}.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_BDLNo MAIN-WIN
ON LEAVE OF CRCARDS.CC_BDLNo IN FRAME MAIN-FRAME /* Bank# */
DO:
   ASSIGN {&SELF-NAME}.
   IF INTEGER(SUBSTR(CCARDSP.OtherData,1,3)) <> 0
      AND CRCARDS.CC_BDLNo <> INTEGER(SUBSTR(CCARDSP.OtherData,1,3))
      THEN RETURN NO-APPLY.

   FIND BANKS WHERE BANKS.BankNo = {&SELF-NAME} NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BANKS THEN DO:
      ASSIGN LC_BankName = "*** Error - Bank Not Found ***"
             LI_BankPIN  = 0.
      DISPLAY LC_BankName WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_BankName).
      LI_BankPIN = BANKS.PIN.
      DISPLAY LC_BankName WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CRCARDS.CC_BranchNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_BranchNo MAIN-WIN
ON HELP OF CRCARDS.CC_BranchNo IN FRAME MAIN-FRAME /* Branch */
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
   ASSIGN LH_PARENT           = SELF:FRAME
          LC_RETURN           = SELF:SCREEN-VALUE
          LH_PARENT:SENSITIVE = no.
   RUN help\BankBr.w(BANKS.PIN, False, INPUT-OUTPUT LC_RETURN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LH_PARENT:SENSITIVE = yes.
   IF LC_RETURN <> "" THEN DO:
      SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN).
   END.
   ASSIGN {&SELF-NAME}.
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_BranchNo MAIN-WIN
ON LEAVE OF CRCARDS.CC_BranchNo IN FRAME MAIN-FRAME /* Branch */
DO:
   ASSIGN {&SELF-NAME}.
   FIND BANKBR WHERE BANKBR.BankNo = CRCARDS.CC_BDLNo 
                 AND BANKBR.BranchNo= CRCARDS.CC_BranchNo NO-LOCK NO-ERROR.
   IF AVAILABLE BANKBR THEN DO:
      ASSIGN LC_Branch = BANKBR.BranchName.
      DISPLAY LC_Branch WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      LC_Branch = "*** Error - Branch Not Found ***".
      DISPLAY LC_Branch WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CRCARDS.CC_Expiry
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_Expiry MAIN-WIN
ON LEAVE OF CRCARDS.CC_Expiry IN FRAME MAIN-FRAME /* Valid until */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CRCARDS.CC_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_ID MAIN-WIN
ON ENTRY OF CRCARDS.CC_ID IN FRAME MAIN-FRAME /* Card ID */
DO:
   ASSIGN CRCARDS.CC_BDLNo:SENSITIVE = no
          CRCARDS.CC_BranchNo:SENSITIVE = no
          CRCARDS.CC_Expiry:SENSITIVE = no
          CRCARDS.CC_NO:SENSITIVE = no
          CRCARDS.SNACard:SENSITIVE = no
          LC_BankName:SCREEN-VALUE = "0"
          LC_Branch:SCREEN-VALUE = "0"
          LC_CardName:SCREEN-VALUE = ""
          LC_BankName:SCREEN-VALUE = ""
          LC_Branch:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_ID MAIN-WIN
ON HELP OF CRCARDS.CC_ID IN FRAME MAIN-FRAME /* Card ID */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_CardName
  &SCOPED-DEFINE DISPLAY-MSG       no
  ASSIGN {&SELF-NAME}.
  {incl\FldHelp.i "help\CCardSp.w (False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_ID MAIN-WIN
ON LEAVE OF CRCARDS.CC_ID IN FRAME MAIN-FRAME /* Card ID */
DO:
   DEF VAR LC_CardID LIKE CCARDSP.CC_ID NO-UNDO.
   {incl\IfHelpGo.i}
   ASSIGN LC_CardID = {&SELF-NAME}:SCREEN-VALUE
          LC_CCID = LC_CardID.
   FIND CCARDSP WHERE CCARDSP.CC_ID = LC_CardID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CCARDSP THEN DO:
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}
          LC_Format = REPLACE(CCARDSP.CC_Format, "9", "X")
          LC_CardName:SCREEN-VALUE = CCARDSP.CC_NAME.
   IF LC_CCID = "CRL" THEN CRCARDS.CC_NO:FORMAT       = "X(20)".
                ELSE       CRCARDS.CC_NO:FORMAT       = "X(16)".
   ASSIGN CRCARDS.CC_NO:SCREEN-VALUE = ""
          CRCARDS.CC_NO:FORMAT       = LC_FORMAT
          CRCARDS.CC_NO:SCREEN-VALUE = CRCARDS.CC_NO
          CRCARDS.SNACard            = CCARDSP.SNACard
          CRCARDS.SNACard:SCREEN-VALUE = STRING(CCARDSP.SNACard, "yes/no")
          CRCARDS.SNACard:SENSITIVE  = CCARDSP.SNACard
          CRCARDS.CC_BDLNo = (IF CCARDSP.BankAccDet AND
                                 SUBSTR(CRCARDS.CC_ID,1,1) = "_"
                                 THEN INTEGER(SUBSTR(CRCARDS.CC_ID,2,3))
                                 ELSE CRCARDS.CC_BDLNo)
          CRCARDS.CC_BDLNo:VISIBLE   = CCARDSP.BankAccDet
          CRCARDS.CC_BDLNo:SENSITIVE = CCARDSP.BankAccDet AND 
                                       (SUBSTR(CRCARDS.CC_ID,1,1) <> "_") AND
                                       (INDEX(CCARDSP.OtherData, "GetCC") = 0).
   IF (SUBSTR(CRCARDS.CC_ID,1,1) <> "_") AND
      (INDEX(CCARDSP.OtherData, "GetICC") = 0)
         THEN CRCARDS.CC_IntNo:VISIBLE = NO.
   ELSE  CRCARDS.CC_IntNo:VISIBLE = YES. 

   ASSIGN LC_BankName:VISIBLE           = CCARDSP.BankAccDet
          CRCARDS.CC_BranchNo:VISIBLE   = CCARDSP.BankAccDet
          CRCARDS.CC_BranchNo:SENSITIVE = CCARDSP.BankAccDet
          LC_Branch:VISIBLE             = CCARDSP.BankAccDet
          CRCARDS.Cur_List              = IF CCARDSP.MultiCY THEN CCARDSP.Cur_List ELSE ""
          CRCARDS.Cur_List:SCREEN-VALUE = CRCARDS.Cur_List
          CRCARDS.Cur_List:SENSITIVE    = NOT CCARDSP.MultiCY
          CRCARDS.CC_NO:SENSITIVE       = NOT CCARDSP.GnrCardNo AND
                                          NOT CRCARDS.SNACard OR
                                          (INDEX(CCARDSP.OtherData, "GetCC") > 0)
          CRCARDS.CC_Expiry:SENSITIVE   = CRCARDS.CC_NO:SENSITIVE AND
                                          (SUBSTR(CRCARDS.CC_ID,1,1) <> "_") AND
                                          ((INDEX(CCARDSP.OtherData, "GetCC")) = 0 
                                          OR INDEX(CCARDSP.OtherData, "CRD") <> 0). /* Added by P. Soueid */
                                                                                
   IF CCARDSP.BankAccDet AND
      (SUBSTR(CRCARDS.CC_ID,1,1) = "_" OR
       (INDEX(CCARDSP.OtherData, "GetCC") > 0)) THEN DO:
      ASSIGN LC_CCID = ""
             LC_CCID:LABEL = "A/c #".
      IF SUBSTR(CRCARDS.CC_ID,1,1) = "_" THEN DO:
         ASSIGN CRCARDS.CC_BDLNo = INTEGER(SUBSTR(CRCARDS.CC_ID,2,3))
                LC_BankName = LC_CardName.
      END.
      ELSE DO:
         ASSIGN CRCARDS.CC_BDLNo = INTEGER(SUBSTR(CCARDSP.OtherData,1,3)).
         IF CRCARDS.CC_BDLNo <> 0 THEN DO:  
         FIND BANKS WHERE BANKS.BankNo = CRCARDS.CC_BDLNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE BANKS THEN DO:
            MESSAGE "Could Not Find Bank:" SUBSTR(CCARDSP.OtherData,1,3) SKIP(1)
                    "Please Inform System Admin." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
         RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_BankName).
         END.
      END.
         
      DISPLAY CRCARDS.CC_BDLNo LC_BankName 
              LC_CCID CRCARDS.CC_No WITH FRAME MAIN-FRAME.
      ENABLE CRCARDS.CC_No CRCARDS.CC_BDLNo WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CRCARDS.CC_IntNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_IntNo MAIN-WIN
ON LEAVE OF CRCARDS.CC_IntNo IN FRAME MAIN-FRAME /* Int# */
DO:
  IF CRCARDS.CC_IntNo:SCREEN-VALUE = "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CRCARDS.CC_NO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_NO MAIN-WIN
ON LEAVE OF CRCARDS.CC_NO IN FRAME MAIN-FRAME /* Card No. */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CRCARDS.CC_Stopped
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.CC_Stopped MAIN-WIN
ON VALUE-CHANGED OF CRCARDS.CC_Stopped IN FRAME MAIN-FRAME /* Stopped */
DO:
  IF SELF:SCREEN-VALUE = "YES" AND SELF:SCREEN-VALUE <> STRING (SELF) THEN DO:
      FOR EACH POLCOM WHERE POLCOM.PIN = LI_PIN 
                    AND POLCOM.Rec_Type = "1" 
                    AND INDEX("I", POLCOM.Status_Code) > 0 NO-LOCK:
        IF POLCOM.CC_Seq = CRCARDS.CC_Seq AND
         POLCOM.Acc_PIN = CRCARDS.PIN THEN DO: 
         MESSAGE "Policy no: " + POLCOM.Product + "/" + 
                   TRIM(STRING(POLCOM.Policy_No)) + chr(10) + chr(10) +
                   "is Linked to Selected Card - Cannot be Stopped".
         ASSIGN SELF:SCREEN-VALUE = "NO" 
             SELF:CHECKED = NO.
         RETURN NO-APPLY.
        END.
      END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CRCARDS.Cur_List
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.Cur_List MAIN-WIN
ON LEAVE OF CRCARDS.Cur_List IN FRAME MAIN-FRAME /* C/Y List */
DO:
   ASSIGN {&SELF-NAME}
          LL_Work = no.
   IF {&SELF-NAME} = "" THEN DO:
      MESSAGE "Currency List is Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   DO LI_Work = 1 TO NUM-ENTRIES({&SELF-NAME}): 
      LC_Work = ENTRY(LI_Work, {&SELF-NAME}).
      IF NOT CAN-DO (CCARDSP.Cur_List, LC_Work) OR
         NOT CAN-FIND (CURRENCY WHERE CURRENCY.Cur_Code = LC_Work) THEN DO:
         MESSAGE "C/Y:" LC_Work "Was Not Found in C/Y List!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         LL_Work = yes.
      END.
   END.
   IF LL_Work THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   ASSIGN CRCARDS.CC_NO:SENSITIVE = no
          LL_FirstTime = no.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FORMAT                  = REPLACE(CCARDSP.CC_Format, "9", "X")
             LC_CardName:SCREEN-VALUE   = CCARDSP.CC_NAME
             CRCARDS.CC_NO:SCREEN-VALUE = ""
             CRCARDS.CC_NO:FORMAT       = LC_FORMAT
             CRCARDS.CC_NO:SCREEN-VALUE = CRCARDS.CC_NO
             CRCARDS.CC_IntNo:SCREEN-VALUE = CRCARDS.CC_IntNo
             LI_CCSeq = CRCARDS.CC_Seq.
              
      IF SUBSTR(CRCARDS.CC_ID,1,1) = "_" OR
         INDEX(CCARDSP.OtherData,"GetCC") > 0 THEN 
         ASSIGN LC_CCID = ""
                LC_CCID:LABEL = "A/c #".
      ELSE
         ASSIGN LC_CCID = CRCARDS.CC_ID
                LC_CCID:LABEL = "Card#".
      Bn_SetPayMode:LABEL = "Pay Selected Policy Using " + LC_CCID:LABEL + " " +
                            TRIM(CRCARDS.CC_ID) + "/" + STRING(CRCARDS.CC_NO, LC_Format).
      DISPLAY LC_CCID Bn_SetPayMode
         WITH FRAME MAIN-FRAME.
      IF CCARDSP.BankAccDet THEN
         DISPLAY {&LIST-5} WITH FRAME MAIN-FRAME.
      ELSE
         HIDE {&LIST-5} IN FRAME MAIN-FRAME.
      IF AVAILABLE POLCOM THEN 
         POL-BRW:REFRESH().
      IF SUBSTR(CRCARDS.CC_ID,1,1) = "_" OR
         INDEX(CCARDSP.OtherData,"GetICC") = 0 THEN 
         HIDE CRCARDS.CC_IntNo IN FRAME MAIN-FRAME.
   END.
   ELSE DO:
      LI_CCSeq = -1.
      HIDE {&LIST-1} {&LIST-2} {&LIST-5} {&LIST-6} LC_CCID Bn_SetPayMode
        IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Pay_Mode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Pay_Mode MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Pay_Mode IN FRAME MAIN-FRAME /* Payment Mode */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME POL-BRW
&Scoped-define SELF-NAME POL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-BRW MAIN-WIN
ON ENTRY OF POL-BRW IN FRAME MAIN-FRAME
DO:
  {\DQPROG\INCL\TM-FIXAVC.I}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-BRW MAIN-WIN
ON VALUE-CHANGED OF POL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLCOM THEN DO:
      POL-RECID = RECID(POLCOM).
      IF Bn_SetPayMode:VISIBLE THEN DO:
         Bn_SetPayMode:LABEL = "Pay Policy# " + 
                        TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) +
                        " Using " + LC_CCID:LABEL + " " +
                        TRIM(CRCARDS.CC_ID) + "/" + STRING(CRCARDS.CC_NO, LC_Format).
         IF POLCOM.CC_Seq = LI_CCSeq THEN
            DISABLE Bn_SetPayMode WITH FRAME MAIN-FRAME.
         ELSE 
         ENABLE Bn_SetPayMode WITH FRAME MAIN-FRAME.
      END.
      IF POLCOM.Acc_PIN = POLCOM.PIN THEN DO:
         LC_Payer = "Policy Holder".
         DISPLAY {&LIST-4} WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         IF POLCOM.Pay_Mode <> "B" THEN DO:
            RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_Payer).
            IF POLCOM.Acc_PIN = POLCOM.InsPIN THEN DO:
               LC_Payer = "Insured - " + LC_Payer.
            END.
            ELSE DO:
               IF POLCOM.Who_Pays = "A" THEN DO:
                  LC_Payer = "Agent: " + POLCOM.Agt_Code + " - " + LC_Payer.
               END.
               ELSE DO:
                  LC_Payer = "PIN: " + TRIM(STRING(POLCOM.Acc_PIN)) + " - " + LC_Payer.
               END.
            END.
            DISPLAY {&LIST-4} WITH FRAME MAIN-FRAME.
            HIDE LC_BkName LC_BrName IN FRAME MAIN-FRAME.
         END.
         ELSE DO:
            RUN lib\GetPName.p (POLCOM.Acc_PIN, no, LC_Work).
            ASSIGN LC_Payer = "Policy Holder Through Bank Order"
                   LC_BkName = TRIM(STRING(POLCOM.Acc_PIN)) + " " + LC_Work
                   LC_BrName = STRING(POLCOM.Acc_PIN_Seq,"999").
            FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
            IF AVAILABLE BANKS THEN DO:
               FIND BANKBR WHERE BANKBR.BankNo = BANKS.BankNo
                             AND BANKBR.BranchNo = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
               IF AVAILABLE BANKBR THEN 
                  LC_BrName = LC_BrName + " " + BANKBR.BranchName.
               ELSE
                  LC_BrName = LC_BrName + " *** Branch Not Found ***".
            END.
            DISPLAY {&LIST-4} LC_BkName LC_BrName
               WITH FRAME MAIN-FRAME.
         END.
      END.
      ENABLE POLCOM.Pay_Mode POLCOM.Who_Pays 
        WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      IF Bn_SetPayMode:VISIBLE THEN  
         DISABLE Bn_SetPayMode WITH FRAME MAIN-FRAME.
      HIDE {&LIST-4} IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CRCARDS.SNACard
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.SNACard MAIN-WIN
ON ENTRY OF CRCARDS.SNACard IN FRAME MAIN-FRAME /* Company Card */
DO:
   ASSIGN {&SELF-NAME}
          CRCARDS.CC_NO:SENSITIVE     = NOT {&SELF-NAME}
          CRCARDS.CC_Expiry:SENSITIVE = NOT {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRCARDS.SNACard MAIN-WIN
ON VALUE-CHANGED OF CRCARDS.SNACard IN FRAME MAIN-FRAME /* Company Card */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      DISPLAY CRCARDS.CC_NO CRCARDS.CC_Expiry LC_CCID
         WITH FRAME MAIN-FRAME.
      ENABLE  CRCARDS.CC_NO CRCARDS.CC_Expiry WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE  CRCARDS.CC_NO CRCARDS.CC_Expiry WITH FRAME MAIN-FRAME.
      HIDE LC_CCID CRCARDS.CC_NO CRCARDS.CC_Expiry IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Who_Pays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Who_Pays MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Who_Pays IN FRAME MAIN-FRAME /* Who Pays */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND PERSONS WHERE RECID(PERSONS) = ENTITY-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.
ASSIGN LI_PIN   = PERSONS.PIN
       LI_MPin  = LI_PIN
       LC_MNAME = {incl\FullName.i}
       LL_Moral = (INDEX("MF",PERSONS.Gender) = 0)
       LI_CCSeq = -1.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
IF NOT VALID-HANDLE(WIN-HANDLE) THEN DO:
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN           = YES
         TITLE            = "Person's Credit Cards"
         COLUMN           = 1.57
         ROW              = 1.25
         HEIGHT           = 19.0
         WIDTH            = 115.0
         MAX-HEIGHT       = 19.0
         MAX-WIDTH        = 115.0
         VIRTUAL-HEIGHT   = 19.0
         VIRTUAL-WIDTH    = 115
         RESIZE           = yes
         SCROLL-BARS      = yes
         STATUS-AREA      = no
         BGCOLOR          = ?
         FGCOLOR          = ?
         MESSAGE-AREA     = no
         THREE-D          = yes
         SENSITIVE        = yes.
   CURRENT-WINDOW = MAIN-WIN.
END.
ELSE
ASSIGN MAIN-WIN = WIN-HANDLE             /* DO NOT REMOVE */
       CURRENT-WINDOW:TITLE = "Person's Credit Cards".
&ELSE
{incl\UIB_NOW.i}                         /* DO NOT REMOVE */
&ENDIF

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library #1        */

{acc\CrCards.msc}                   /* Address SPECIAL Code */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckCardTrn MAIN-WIN 
PROCEDURE CheckCardTrn :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  FOR EACH UNPAID WHERE UNPAID.PIN = LI_PIN
                    AND UNPAID.Prm_Status = "W" 
                    AND UNPAID.ReferCode = "POL#" NO-LOCK,
      EACH SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK:
      IF SUBFYL.Pay_Mode = "K" AND
         SUBFYL.CC_Seq = CRCARDS.CC_Seq THEN DO:
         LC_Work = "Policy no: " + SUBFYL.Product + "/" + 
                   TRIM(STRING(SUBFYL.Policy_No)) + 
                   (IF SUBFYL.Endors_No > 0 THEN ("-" + TRIM(STRING(SUBFYL.Endors_No))) ELSE "") + chr(10) + chr(10) +
                   "is Waiting for Collection using Selected Card!" + chr(10) + chr(10) +
                 "Card Cannot be Deleted.".
         RETURN "ERROR".
      END.
  END.
  FOR EACH POLCOM WHERE POLCOM.PIN = LI_PIN 
                    AND POLCOM.Rec_Type < "2" 
                    AND INDEX("XC", POLCOM.Status_Code) = 0 NO-LOCK:
/*ADJUSTED BY E.BITAR ON 19/9/2000   
      IF POLCOM.CC_Seq = CRCARDS.CC_Seq THEN DO: */
      IF POLCOM.CC_Seq = CRCARDS.CC_Seq AND
         POLCOM.Acc_PIN = CRCARDS.PIN THEN DO: 
         LC_Work = "Policy no: " + POLCOM.Product + "/" + 
                   TRIM(STRING(POLCOM.Policy_No)) + chr(10) + chr(10) +
                   "is Linked to Selected Card - Cannot Delete".
         RETURN "ERROR".
      END.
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
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
  HIDE FRAME ORDER-FRAME.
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
  DISPLAY Li_MPIN LC_MName LC_CardName LC_BankName LC_Branch LC_CCID ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CRCARDS THEN 
    DISPLAY CRCARDS.CC_Seq CRCARDS.Cur_List CRCARDS.SNACard CRCARDS.CC_BDLNo 
          CRCARDS.CC_BranchNo CRCARDS.CC_IntNo CRCARDS.CC_NO CRCARDS.CC_Stopped 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
         POL-BRW 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUB1.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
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

