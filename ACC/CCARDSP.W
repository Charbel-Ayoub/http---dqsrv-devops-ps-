&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  acc\CCardsP.w
      PURPOSE:  Credit Cards Providers
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           CCARDSP
&SCOPED-DEFINE MAIN-TABLE       CCARDSP
&SCOPED-DEFINE MAIN-KEY         CCARDSP.CC_ID
&SCOPED-DEFINE MAIN-LOG         CCARDSP.CC_ID
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_MinCur
&SCOPED-DEFINE MKL              CCARDSP.CC_ID CCARDSP.PIN
&SCOPED-DEFINE M-DEL-MSG        "Card ID: " + CCARDSP.CC_Name SKIP ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            CCARDSP.CC_ID:SENSITIVE = no CCARDSP.PIN:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         CCARDSP.CC_ID
&SCOPED-DEFINE M-NXT-P          CCARDSP.CC_NAME
&SCOPED-DEFINE MANDATORY-LIST   CC_ID PIN CC_NAME CC_FORMAT CC_Our_No
&SCOPED-DEFINE RETURN-LIST      CCARDSP.BankAccDet, CCARDSP.CC_Status, CCARDSP.GnrCardNo, CCARDSP.MultiCY, CCARDSP.SNACard, CCARDSP.TransByLot
&SCOPED-DEFINE CAPS-LIST        CCARDSP.CC_ID
&SCOPED-DEFINE MAIN-VALIDATE    acc\CCardsP.vld
/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_PIN    LIKE ADDRESS.PIN       NO-UNDO.
DEF VAR LL_Moral  AS LOG                 NO-UNDO.
DEF VAR LC_FORMAT LIKE CCARDSP.CC_Format NO-UNDO.
DEF VAR LC_OldCardID AS CHAR             NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CRD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CRCARDS CCARDSP

/* Definitions for BROWSE CRD-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-CRD-BRW (STRING (CRCARDS.CC_NO,LC_Format)) ~
(TRIM(STRING (CRCARDS.PIN,">>>>>>9") +   "-"  + STRING (CRCARDS.CC_Seq,"99"))) ~
CRCARDS.CC_Stopped CRCARDS.SNACard 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CRD-BRW 
&Scoped-define QUERY-STRING-CRD-BRW FOR EACH CRCARDS ~
      WHERE CRCARDS.CC_ID = CCARDSP.CC_ID NO-LOCK
&Scoped-define OPEN-QUERY-CRD-BRW OPEN QUERY CRD-BRW FOR EACH CRCARDS ~
      WHERE CRCARDS.CC_ID = CCARDSP.CC_ID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CRD-BRW CRCARDS
&Scoped-define FIRST-TABLE-IN-QUERY-CRD-BRW CRCARDS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CCARDSP.CC_ID CCARDSP.CC_NAME 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CCARDSP NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CCARDSP NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CCARDSP
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CCARDSP


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Delete B_ORDER B_Reports ~
B_HELP Btn_Done Bn_Accounts MAIN-BRW CRD-BRW 
&Scoped-Define DISPLAYED-FIELDS CCARDSP.PIN CCARDSP.CC_NAME ~
CCARDSP.CC_Format CCARDSP.CC_Status CCARDSP.SNACard CCARDSP.GnrCardNo ~
CCARDSP.BankAccDet CCARDSP.MultiCY CCARDSP.TransByLot CCARDSP.Cur_List ~
CCARDSP.CC_Our_No CCARDSP.CC_Rate CCARDSP.MinCurCode CCARDSP.CC_Minimum ~
CCARDSP.CC_LotNo CCARDSP.CC_Serial CCARDSP.Card_Serial 
&Scoped-define DISPLAYED-TABLES CCARDSP
&Scoped-define FIRST-DISPLAYED-TABLE CCARDSP
&Scoped-Define DISPLAYED-OBJECTS LC_MinCur ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 CCARDSP.PIN CCARDSP.CC_NAME CCARDSP.CC_Format ~
CCARDSP.CC_Status CCARDSP.SNACard CCARDSP.GnrCardNo CCARDSP.BankAccDet ~
CCARDSP.MultiCY CCARDSP.TransByLot CCARDSP.Cur_List CCARDSP.CC_Our_No ~
CCARDSP.CC_Rate CCARDSP.MinCurCode CCARDSP.CC_Minimum LC_MinCur ~
CCARDSP.CC_LotNo CCARDSP.CC_Serial CCARDSP.Card_Serial ORDER-FILL 
&Scoped-define List-2 CCARDSP.CC_NAME CCARDSP.CC_Format CCARDSP.SNACard ~
CCARDSP.GnrCardNo CCARDSP.BankAccDet CCARDSP.MultiCY CCARDSP.TransByLot ~
CCARDSP.Cur_List CCARDSP.CC_Our_No CCARDSP.CC_Rate CCARDSP.MinCurCode ~
CCARDSP.CC_Minimum CCARDSP.CC_Serial CCARDSP.Card_Serial 
&Scoped-define List-3 CCARDSP.CC_ID 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Accounts 
     LABEL "&Accounts" 
     SIZE 17 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Collection 
     LABEL "Collection &Bordereaux":L 
     SIZE 30 BY 1.14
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
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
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

DEFINE VARIABLE LC_BankName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 72.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Branch AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 72.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MinCur AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT " X(70)":U 
     LABEL "Card Holder" 
      VIEW-AS TEXT 
     SIZE 79.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 6.6 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.4 BY 1.81.

DEFINE RECTANGLE CARD-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 135.8 BY 2.33.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.4 BY 1.43.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.4 BY 9.43.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 79.4 BY 14.71.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 135.4 BY 1.86.

DEFINE VARIABLE LL_Expired AS LOGICAL INITIAL no 
     LABEL "Expired" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.2 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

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
DEFINE QUERY CRD-BRW FOR 
      CRCARDS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CCARDSP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CRD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CRD-BRW MAIN-WIN _STRUCTURED
  QUERY CRD-BRW NO-LOCK DISPLAY
      (STRING (CRCARDS.CC_NO,LC_Format)) COLUMN-LABEL "Card No" FORMAT "X(25)":U
            COLUMN-FGCOLOR 1
      (TRIM(STRING (CRCARDS.PIN,">>>>>>9") +   "-"  + STRING (CRCARDS.CC_Seq,"99"))) COLUMN-LABEL "PIN - Seq" FORMAT "x(12)":U
      CRCARDS.CC_Stopped COLUMN-LABEL "Stop?" FORMAT "yes/":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CRCARDS.SNACard COLUMN-LABEL "Type" FORMAT "Co/":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 55.2 BY 10.62
         BGCOLOR 15 FGCOLOR 9 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CCARDSP.CC_ID FORMAT "XXXX":U COLUMN-FGCOLOR 4
      CCARDSP.CC_NAME FORMAT "X(42)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 55.2 BY 5.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.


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
         AT COL 32.4 ROW 3.57
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.57 COL 2.8 HELP
          "View  Selected Record"
     B_Add AT ROW 1.57 COL 8.6 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.57 COL 14.2 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.57 COL 19.8 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.57 COL 113.6 HELP
          "Change Order"
     B_Reports AT ROW 1.57 COL 119.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 125 HELP
          "Help"
     Btn_Done AT ROW 1.57 COL 131 HELP
          "Exit this Process"
     Bn_Accounts AT ROW 1.67 COL 40.6 HELP
          "Get Credit Card Accounts"
     Bn_Collection AT ROW 1.67 COL 58.4 HELP
          "Get Collection Bordereaux"
     MAIN-BRW AT ROW 3.62 COL 1.8 HELP
          "Select Credit Card"
     CCARDSP.CC_ID AT ROW 3.71 COL 67.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(4)"
          VIEW-AS FILL-IN 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CCARDSP.PIN AT ROW 3.71 COL 121.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     CCARDSP.CC_NAME AT ROW 4.95 COL 67.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Name"
          VIEW-AS FILL-IN 
          SIZE 67 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CCARDSP.CC_Format AT ROW 6.19 COL 67.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Format" FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 38.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CCARDSP.CC_Status AT ROW 6.24 COL 112.2
          VIEW-AS TOGGLE-BOX
          SIZE 15.2 BY .95
          FGCOLOR 4 FONT 23
     CCARDSP.SNACard AT ROW 7.43 COL 69.6 HELP
          "Your Company may issue its own Cards?"
          LABEL "Company Card"
          VIEW-AS TOGGLE-BOX
          SIZE 18.6 BY .81
          FGCOLOR 1 FONT 4
     CCARDSP.GnrCardNo AT ROW 7.48 COL 112.2
          VIEW-AS TOGGLE-BOX
          SIZE 22.2 BY .81
          FGCOLOR 1 FONT 4
     CCARDSP.BankAccDet AT ROW 8.24 COL 69.6
          VIEW-AS TOGGLE-BOX
          SIZE 28.2 BY .81
          FGCOLOR 1 FONT 4
     CCARDSP.MultiCY AT ROW 8.24 COL 112.2
          VIEW-AS TOGGLE-BOX
          SIZE 23.2 BY .81
          FGCOLOR 1 FONT 4
     CCARDSP.TransByLot AT ROW 9.05 COL 69.6
          VIEW-AS TOGGLE-BOX
          SIZE 32.4 BY .81
          FGCOLOR 1 FONT 4
     CCARDSP.Cur_List AT ROW 9.95 COL 67.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 47 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     CCARDSP.CC_Our_No AT ROW 9.95 COL 123.4 COLON-ALIGNED AUTO-RETURN  FORMAT "X(10)"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     CRD-BRW AT ROW 10.19 COL 1.8 HELP
          "Credit Cards"
     CCARDSP.CC_Rate AT ROW 11.86 COL 67.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13.6 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     CCARDSP.MinCurCode AT ROW 11.86 COL 124 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Minimum Fee C/y"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
     CCARDSP.CC_Minimum AT ROW 12.95 COL 111.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Minimum Fee Amount" FORMAT ">,>>9.99<"
          VIEW-AS FILL-IN 
          SIZE 12 BY 1.05
          BGCOLOR 15 FGCOLOR 9 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 137.8 BY 22.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_MinCur AT ROW 12.95 COL 123.6 COLON-ALIGNED NO-LABEL
     CCARDSP.CC_LotNo AT ROW 14.33 COL 79 COLON-ALIGNED
          LABEL "Lot#"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     CCARDSP.CC_Serial AT ROW 14.33 COL 95.2 COLON-ALIGNED
          LABEL "Trn. s/n" FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14.8 BY 1.05 TOOLTIP "Transaction s/n"
          BGCOLOR 15 FGCOLOR 1 
     CCARDSP.Card_Serial AT ROW 14.33 COL 120.8 COLON-ALIGNED
          LABEL "Card s/n"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.8 BY 1.05 TOOLTIP "Card serial#"
          BGCOLOR 7 FGCOLOR 14 
     CCARDSP.ExportCode AT ROW 15.67 COL 67.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 26.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CCARDSP.ImportCode AT ROW 15.67 COL 110.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 23.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CCARDSP.OtherData AT ROW 16.81 COL 67.6 COLON-ALIGNED FORMAT "X(100)"
          VIEW-AS FILL-IN 
          SIZE 67 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LL_Expired AT ROW 21.29 COL 97.2
     B_OK_MAIN AT ROW 21.76 COL 59.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.76 COL 75 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 21.76 COL 131.4 HELP
          "Help"
     ORDER-FILL AT ROW 1.76 COL 97.2 COLON-ALIGNED NO-LABEL
     LC_Name AT ROW 21.29 COL 14.6 COLON-ALIGNED
     CRCARDS.CC_Expiry AT ROW 21.29 COL 120.6 COLON-ALIGNED
          LABEL "Valid until"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 12 
     CRCARDS.CC_BDLNo AT ROW 21.95 COL 14.6 COLON-ALIGNED
          LABEL "Bank" FORMAT " 999"
           VIEW-AS TEXT 
          SIZE 6.4 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_BankName AT ROW 21.95 COL 21.4 COLON-ALIGNED NO-LABEL
     CRCARDS.CC_BranchNo AT ROW 22.62 COL 14.6 COLON-ALIGNED
          LABEL "Branch" FORMAT " 999"
           VIEW-AS TEXT 
          SIZE 6.4 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_Branch AT ROW 22.62 COL 21.4 COLON-ALIGNED NO-LABEL
     CARD-RECT AT ROW 21.1 COL 1.8
     RECT-11 AT ROW 11.43 COL 58.4
     RECT-10 AT ROW 14.14 COL 58.4
     TOOLBAR-RECT AT ROW 1.33 COL 1.8
     RECT-9 AT ROW 3.38 COL 58.4
     Btn-RECT AT ROW 21.52 COL 58.4
     "Card Holders" VIEW-AS TEXT
          SIZE 13.4 BY .62 AT ROW 9.29 COL 2.8
          FGCOLOR 0 FONT 4
     " Collection" VIEW-AS TEXT
          SIZE 10.8 BY .62 AT ROW 11.1 COL 59.6
          FGCOLOR 0 FONT 4
     " Last Generated" VIEW-AS TEXT
          SIZE 16.4 BY .71 AT ROW 13.81 COL 59.6
          FGCOLOR 0 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 137.8 BY 22.86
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
         TITLE              = "Credit Cards Providers"
         COLUMN             = 35.4
         ROW                = 9.1
         HEIGHT             = 22.86
         WIDTH              = 138
         MAX-HEIGHT         = 22.86
         MAX-WIDTH          = 138
         VIRTUAL-HEIGHT     = 22.86
         VIRTUAL-WIDTH      = 138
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
/* BROWSE-TAB MAIN-BRW Bn_Collection MAIN-FRAME */
/* BROWSE-TAB CRD-BRW CC_Our_No MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:MOVABLE          = TRUE.

/* SETTINGS FOR TOGGLE-BOX CCARDSP.BankAccDet IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR BUTTON Bn_Collection IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Collection:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
                "CCARDSP-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "CCARDSP-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE CARD-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       CARD-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CCARDSP.Card_Serial IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN CRCARDS.CC_BDLNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       CRCARDS.CC_BDLNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CRCARDS.CC_BranchNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       CRCARDS.CC_BranchNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CRCARDS.CC_Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       CRCARDS.CC_Expiry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CCARDSP.CC_Format IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR FILL-IN CCARDSP.CC_ID IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3 EXP-FORMAT                                    */
ASSIGN 
       CCARDSP.CC_ID:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CCARDSP.CC_LotNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Minimum IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR FILL-IN CCARDSP.CC_NAME IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Our_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-FORMAT                                             */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN CCARDSP.CC_Serial IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR TOGGLE-BOX CCARDSP.CC_Status IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.Cur_List IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
ASSIGN 
       CCARDSP.Cur_List:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN CCARDSP.ExportCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CCARDSP.ExportCode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX CCARDSP.GnrCardNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN CCARDSP.ImportCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       CCARDSP.ImportCode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_BankName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_BankName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Branch IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Branch:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_MinCur IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Name IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Name:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Expired IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Expired:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CCARDSP.MinCurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
ASSIGN 
       CCARDSP.MinCurCode:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR TOGGLE-BOX CCARDSP.MultiCY IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN CCARDSP.OtherData IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-FORMAT                                      */
ASSIGN 
       CCARDSP.OtherData:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CCARDSP.PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       CCARDSP.PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CCARDSP.SNACard IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL EXP-HELP                                     */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX CCARDSP.TransByLot IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CRD-BRW
/* Query rebuild information for BROWSE CRD-BRW
     _TblList          = "ims.CRCARDS"
     _Options          = "NO-LOCK"
     _Where[1]         = "CRCARDS.CC_ID = CCARDSP.CC_ID"
     _FldNameList[1]   > "_<CALC>"
"(STRING (CRCARDS.CC_NO,LC_Format))" "Card No" "X(25)" ? ? 1 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(TRIM(STRING (CRCARDS.PIN,"">>>>>>9"") +   ""-""  + STRING (CRCARDS.CC_Seq,""99"")))" "PIN - Seq" "x(12)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"CRCARDS.CC_Stopped" "Stop?" "yes/" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CRCARDS.SNACard
"CRCARDS.SNACard" "Type" "Co/" "logical" ? ? 4 ? ? ? no "Is this a Company Issued Card?" no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CRD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CCARDSP"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.CCARDSP.CC_ID
"CCARDSP.CC_ID" ? ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CCARDSP.CC_NAME
"CCARDSP.CC_NAME" ? "X(42)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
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

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Accounts MAIN-WIN
ON CHOOSE OF Bn_Accounts IN FRAME MAIN-FRAME /* Accounts */
DO:
   DEF VAR PERSONS-RECID   AS RECID    NO-UNDO.
   FIND PERSONS WHERE PERSONS.PIN = {&MAIN-TABLE}.PIN NO-LOCK NO-ERROR.
   IF AVAILABLE PERSONS THEN DO:
      ASSIGN PERSONS-RECID = RECID(PERSONS).
      RUN Hide_Frames.
      RUN acc\gl\Accounts.w (PERSONS-RECID, MAIN-WIN).
      RUN Show_MAIN_FRAME.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      MESSAGE "Could not Find Card's PIN!"
         VIEW-AS ALERT-BOX ERROR.
   END.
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
   {incl\TM-Add.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
  IF GL_Develop THEN DO:
     DISABLE CCARDSP.ImportCode CCARDSP.ExportCode CCARDSP.OtherData
         WITH FRAME MAIN-FRAME.
  END.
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
   {incl\TM-Edit.i}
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
  IF GL_Develop THEN DO:
     DISABLE CCARDSP.ImportCode CCARDSP.ExportCode CCARDSP.OtherData
         WITH FRAME MAIN-FRAME.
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
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   {incl\TM-Del.i}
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


&Scoped-define SELF-NAME CCARDSP.Card_Serial
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.Card_Serial MAIN-WIN
ON LEAVE OF CCARDSP.Card_Serial IN FRAME MAIN-FRAME /* Card s/n */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.CC_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.CC_ID MAIN-WIN
ON ENTRY OF CCARDSP.CC_ID IN FRAME MAIN-FRAME /* Card ID */
DO:
   ASSIGN CCARDSP.GnrCardNo = (IF NOT CCARDSP.SNACard 
                                  THEN no ELSE CCARDSP.GnrCardNo)
          CCARDSP.GnrCardNo:SCREEN-VALUE = STRING(CCARDSP.GnrCardNo, "yes/no")
          CCARDSP.GnrCardNo:SENSITIVE    = CCARDSP.SNACard
          CCARDSP.CC_Serial:SENSITIVE    = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.CC_ID MAIN-WIN
ON LEAVE OF CCARDSP.CC_ID IN FRAME MAIN-FRAME /* Card ID */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE    MAIN-BUFFER.CC_ID = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   IF CCARDSP.CC_ID:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Card ID is Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF SUBSTR(CCARDSP.CC_ID:SCREEN-VALUE,1,1) = "_" THEN DO:
      ASSIGN LC_Work = SUBSTR(CCARDSP.CC_ID:SCREEN-VALUE,2,3)
             LI_Work = INTEGER(LC_Work) NO-ERROR.
      IF ERROR-STATUS:ERROR OR
         STRING(LI_Work,"999") <> LC_Work THEN DO:
         MESSAGE "Invalid Card/Bank ID" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      FIND BANKS WHERE BANKS.BankNo = LI_Work NO-LOCK NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         MESSAGE "Invalid Bank CB.No" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_Work).
      ASSIGN CCARDSP.PIN        = BANKS.PIN
             CCARDSP.BankAccDet = yes
             CCARDSP.SNACard    = no
             CCARDSP.GnrCardNo  = no
             CCARDSP.CC_Name    = LC_Work.
      
      DISPLAY CCARDSP.PIN CCARDSP.BankAccDet CCARDSP.SNACard CCARDSP.GnrCardNo 
              CCARDSP.CC_Name
         WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO CCARDSP.SNACard.
      DISABLE CCARDSP.BankAccDet CCARDSP.SNACard CCARDSP.GnrCardNo CCARDSP.PIN
         WITH FRAME MAIN-FRAME.
   END.
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.CC_NAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.CC_NAME MAIN-WIN
ON ENTRY OF CCARDSP.CC_NAME IN FRAME MAIN-FRAME /* Name */
DO:
   ASSIGN CCARDSP.GnrCardNo = (IF NOT CCARDSP.SNACard 
                                  THEN no ELSE CCARDSP.GnrCardNo)
          LL_Work = (SUBSTR(CCARDSP.CC_ID:SCREEN-VALUE,1,1) <> "_")
          CCARDSP.GnrCardNo:SCREEN-VALUE = STRING(CCARDSP.GnrCardNo, "yes/no")
          CCARDSP.GnrCardNo:SENSITIVE    = CCARDSP.SNACard AND (LC_Action = "Add")
          CCARDSP.CC_Serial:SENSITIVE    = (LC_Action = "Add") OR (GL_Develop AND GI_UserNo = 1)
          CCARDSP.Card_Serial:SENSITIVE  = CCARDSP.CC_Serial:SENSITIVE
          CCARDSP.TransByLot:SENSITIVE   = CCARDSP.CC_Serial:SENSITIVE
          CCARDSP.BankAccDet:SENSITIVE   = CCARDSP.CC_Serial:SENSITIVE AND LL_Work
          CCARDSP.Cur_List:SENSITIVE     = CCARDSP.CC_Serial:SENSITIVE
          CCARDSP.MultiCY:SENSITIVE      = CCARDSP.CC_Serial:SENSITIVE
          CCARDSP.SNACard:SENSITIVE      = CCARDSP.CC_Serial:SENSITIVE AND LL_Work
          CCARDSP.CC_Our_No:SENSITIVE    = CCARDSP.CC_Serial:SENSITIVE
          CCARDSP.PIN:SENSITIVE          = CCARDSP.CC_Serial:SENSITIVE AND LL_Work AND (LC_Action = "Add").
   IF GL_Develop THEN DO:
      DISPLAY CCARDSP.ImportCode CCARDSP.ExportCode CCARDSP.OtherData
         WITH FRAME MAIN-FRAME.
      ENABLE  CCARDSP.ImportCode CCARDSP.ExportCode CCARDSP.OtherData
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.CC_NAME MAIN-WIN
ON LEAVE OF CCARDSP.CC_NAME IN FRAME MAIN-FRAME /* Name */
DO:
   IF SUBSTR(CCARDSP.CC_ID:SCREEN-VALUE,1,1) = "_" THEN DO:
      DISPLAY CCARDSP.CC_Name WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CRD-BRW
&Scoped-define SELF-NAME CRD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRD-BRW MAIN-WIN
ON ENTRY OF CRD-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Add:SENSITIVE = no 
          B_Edit:SENSITIVE = no 
          B_Delete:SENSITIVE = no
          B_ORDER:SENSITIVE = no
          B_Reports:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CRD-BRW MAIN-WIN
ON VALUE-CHANGED OF CRD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CRCARDS THEN DO:
      
/* Test ApplyGrqChg.p Routine
      RUN insur\ApplyFrqChg.p (CRCARDS.PIN, CRCARDS.CC_Seq, OUTPUT LL_Work).
      MESSAGE "Apply Frg. CHarges?" LL_Work.
      */
      LL_Expired = (CRCARDS.CC_Expiry <> ?) AND (CRCARDS.CC_Expiry <= TODAY).
      FIND PERSONS WHERE PERSONS.PIN = CRCARDS.PIN NO-LOCK NO-ERROR.
      IF AVAILABLE PERSONS
         THEN LC_Name = {incl\FullName.i}.
         ELSE LC_Name = "*** Person Not Found ***".
      DISPLAY LC_Name CRCARDS.CC_Expiry LL_Expired 
         WITH FRAME MAIN-FRAME.
      ENABLE LL_Expired WITH FRAME MAIN-FRAME.
      IF CCARDSP.BankAccDet THEN DO:
         FIND BANKS WHERE BANKS.BankNo = CRCARDS.CC_BDLNo NO-LOCK NO-ERROR.
         IF AVAILABLE BANKS THEN DO:
            RUN lib\GetPName.p (BANKS.PIN, no, OUTPUT LC_BankName).
            FIND BANKBR WHERE BANKBR.BankNo = BANKS.BankNo
                          AND BANKBR.BranchNo = CRCARDS.CC_BranchNo NO-LOCK NO-ERROR.
            LC_Branch = (IF AVAILABLE BANKBR 
                            THEN BANKBR.BranchName 
                            ELSE "*** Branch Not Found ***").
         END.
         ELSE DO:
            ASSIGN LC_BankName = "*** Error - Bank Not Found ***"
                   LC_Branch   = "".
         END.
         DISPLAY CRCARDS.CC_BDLNo CRCARDS.CC_BranchNo CARD-RECT
                 LC_BankName LC_Branch WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE CRCARDS.CC_BDLNo CRCARDS.CC_BranchNo CARD-RECT
              LC_BankName LC_Branch IN FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
     HIDE LC_Name CRCARDS.CC_Expiry LL_Expired CARD-RECT
          LC_BankName LC_Branch CRCARDS.CC_BDLNo CRCARDS.CC_BranchNo
       IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.Cur_List
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.Cur_List MAIN-WIN
ON HELP OF CCARDSP.Cur_List IN FRAME MAIN-FRAME /* C/Y List */
DO:
   &SCOPED-DEFINE MULTIPLE-SEL      yes
   &SCOPED-DEFINE DISPLAY-MSG      yes
   {incl/fldhelp.i "help\cur_List.w(False, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DISPLAY-MSG
   &UNDEFINE MULTIPLE-SEL
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.Cur_List MAIN-WIN
ON LEAVE OF CCARDSP.Cur_List IN FRAME MAIN-FRAME /* C/Y List */
DO:
   DEF VAR i AS INT NO-UNDO.
   DEF VAR j AS INT NO-UNDO.

   ASSIGN {&SELF-NAME}
          CCARDSP.MultiCY
          i = NUM-ENTRIES({&SELF-NAME}).

   IF i = 0 OR i > 5 THEN
      {incl\MsgRNA.i "CC3001"}
   ELSE DO:
      IF CCARDSP.MultiCY AND 
         i = 1 AND {&SELF-NAME} <> "*" THEN
         {incl\MsgRNA.i "CC3002"}
         
      IF i = 1 AND {&SELF-NAME} = "*" THEN i = 1.
      ELSE DO:
         DO j = 1 to i:
            LC_WORK = ENTRY(j,{&SELF-NAME}).
            FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_WORK NO-LOCK NO-ERROR.
            IF NOT AVAILABLE CURRENCY THEN DO:
               MESSAGE "Currency: " + LC_WORK + " is Invalid."
                  VIEW-AS ALERT-BOX ERROR
                    IN WINDOW MAIN-WIN.
               i = 0.
               LEAVE.
            END.
            IF i = 0 THEN RETURN NO-APPLY.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.ExportCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.ExportCode MAIN-WIN
ON LEAVE OF CCARDSP.ExportCode IN FRAME MAIN-FRAME /* Export */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.ImportCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.ImportCode MAIN-WIN
ON LEAVE OF CCARDSP.ImportCode IN FRAME MAIN-FRAME /* Import */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Expired
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Expired MAIN-WIN
ON VALUE-CHANGED OF LL_Expired IN FRAME MAIN-FRAME /* Expired */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   ASSIGN CRD-BRW:VISIBLE = yes.
   HIDE LC_Name CRCARDS.CC_Expiry LL_Expired CARD-RECT
        LC_BankName LC_Branch CRCARDS.CC_BDLNo CRCARDS.CC_BranchNo
        IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     {incl\TM-Add.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_FORMAT = CCARDSP.CC_Format
             Bn_Accounts:SENSITIVE   = ENTRY(1, Bn_Accounts:PRIVATE-DATA) = "1"
             Bn_Collection:SENSITIVE = ENTRY(1, Bn_Collection:PRIVATE-DATA) = "1"
             CRD-BRW:TOOLTIP = CCARDSP.CC_ID + " Card Holders".
      IF GL_Develop THEN DO:
         DISPLAY CCARDSP.ImportCode CCARDSP.ExportCode CCARDSP.OtherData
             WITH FRAME MAIN-FRAME.
      END.
      OPEN QUERY CRD-BRW
             FOR EACH CRCARDS WHERE CRCARDS.CC_ID = CCARDSP.CC_ID NO-LOCK.
   END.
   ELSE DO:
      ASSIGN LC_Format = "X(20)"
             Bn_Accounts:SENSITIVE   = no
             Bn_Collection:SENSITIVE = no
             CRD-BRW:TOOLTIP = CCARDSP.CC_ID + " Has No Card Holder".
      OPEN QUERY CRD-BRW
             FOR EACH CRCARDS WHERE CRCARDS.CC_ID = ? NO-LOCK.   
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.MinCurCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.MinCurCode MAIN-WIN
ON HELP OF CCARDSP.MinCurCode IN FRAME MAIN-FRAME /* Minimum Fee C/y */
DO:
   &SCOPED-DEFINE DISPLAY-MSG       yes
   {incl/fldhelp.i "help\cur_code.w(False, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.MinCurCode MAIN-WIN
ON LEAVE OF CCARDSP.MinCurCode IN FRAME MAIN-FRAME /* Minimum Fee C/y */
DO:
   &SCOPED-DEFINE DESC-FIELD        LC_MinCur
   &SCOPED-DEFINE DISPLAY-MSG       yes
   {incl\IfHelpGo.i}
   ASSIGN {&SELF-NAME}
          CCARDSP.Cur_List.
   RUN lib\GetCYDes.p({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN {&DESC-FIELD}:SCREEN-VALUE = ENTRY(2, LC_WORK).
   IF NOT CAN-DO(CCARDSP.Cur_List, {&SELF-NAME}) THEN
      {incl\MsgRNA.i "CC0005"}
      
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.MultiCY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.MultiCY MAIN-WIN
ON VALUE-CHANGED OF CCARDSP.MultiCY IN FRAME MAIN-FRAME /* Multi-Currency Card */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.OtherData
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.OtherData MAIN-WIN
ON LEAVE OF CCARDSP.OtherData IN FRAME MAIN-FRAME /* Other */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.PIN MAIN-WIN
ON HELP OF CCARDSP.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD      CCARDSP.CC_NAME
  &SCOPED-DEFINE DISPLAY-MSG     Yes
  &SCOPED-DEFINE ADD-NEW         Yes
  &SCOPED-DEFINE DEF-FILTER      "B"
         
  {incl\PINHelp.i}
  
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE ADD-NEW
  &UNDEFINE DEF-FILTER
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.PIN MAIN-WIN
ON LEAVE OF CCARDSP.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   Yes

  {Incl\PINLeave.I}
  ASSIGN {&SELF-NAME}.
  FIND PERSONS WHERE PERSONS.PIN = CCARDSP.PIN NO-LOCK NO-ERROR.
  IF INDEX("MFJ",PERSONS.Gender) > 0 THEN
     {incl\MsgRNA.i "CC3003"}
  ASSIGN CCARDSP.CC_NAME:SCREEN-VALUE = SUBSTR({incl\FullName.i}, 1,40).
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "PIN Status Must Be NORMAL."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.SNACard
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.SNACard MAIN-WIN
ON VALUE-CHANGED OF CCARDSP.SNACard IN FRAME MAIN-FRAME /* Company Card */
DO:
   ASSIGN {&SELF-NAME}
          CCARDSP.GnrCardNo = (IF NOT CCARDSP.SNACard 
                                  THEN no ELSE CCARDSP.GnrCardNo)
          CCARDSP.GnrCardNo:SCREEN-VALUE = STRING(CCARDSP.GnrCardNo, "yes/no")
          CCARDSP.GnrCardNo:SENSITIVE    = CCARDSP.SNACard.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CCARDSP.TransByLot
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.TransByLot MAIN-WIN
ON ENTRY OF CCARDSP.TransByLot IN FRAME MAIN-FRAME /* Generate Transactions by Lot */
DO:
   CCARDSP.CC_Serial:SENSITIVE = NOT {&SELF-NAME} AND LC_Action = "Add".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CCARDSP.TransByLot MAIN-WIN
ON VALUE-CHANGED OF CCARDSP.TransByLot IN FRAME MAIN-FRAME /* Generate Transactions by Lot */
DO:
   ASSIGN {&SELF-NAME}
          CCARDSP.CC_Serial:SENSITIVE = NOT {&SELF-NAME} AND LC_Action = "Add".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CRD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library #1        */

{acc\CCardsP.msc}                   /* SPECIAL Code */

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
  DISPLAY LC_MinCur ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CCARDSP THEN 
    DISPLAY CCARDSP.PIN CCARDSP.CC_NAME CCARDSP.CC_Format CCARDSP.CC_Status 
          CCARDSP.SNACard CCARDSP.GnrCardNo CCARDSP.BankAccDet CCARDSP.MultiCY 
          CCARDSP.TransByLot CCARDSP.Cur_List CCARDSP.CC_Our_No CCARDSP.CC_Rate 
          CCARDSP.MinCurCode CCARDSP.CC_Minimum CCARDSP.CC_LotNo 
          CCARDSP.CC_Serial CCARDSP.Card_Serial 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done Bn_Accounts 
         MAIN-BRW CRD-BRW 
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

