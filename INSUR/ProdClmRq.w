&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PRODCLMRQ FOR ims.PRODCLMRQ.
DEFINE BUFFER B-PRODUCT FOR ims.PRODUCT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\ProdSpcl.w
      PURPOSE:  Product Special Clauses
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  Oct. 7, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           PRODCLMRQ
&SCOPED-DEFINE MAIN-TABLE       PRODCLMRQ
&SCOPED-DEFINE MAIN-KEY         PRODCLMRQ.ClmReqCode
&SCOPED-DEFINE MAIN-LOG         PRODCLMRQ.Product + "-" + PRODCLMRQ.ClmReqCode
&SCOPED-DEFINE MAIN-WHERE       WHERE PRODCLMRQ.Product = LC_Product NO-LOCK, ~
 EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ" AND CODES.Code = PRODCLMRQ.ClmReqCode 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_PRODUCT LC_ProdDesc LC_CondName PRODCLMRQ.ReqSDate
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Req: " + PRODCLMRQ.Product + "-" + PRODCLMRQ.ClmReqCode SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          PRODCLMRQ.IsMandatory

&SCOPED-DEFINE CAPS-LIST        PRODCLMRQ.ClmReqCode
&SCOPED-DEFINE MANDATORY-LIST   PRODCLMRQ.EffectiveDate
&SCOPED-DEFINE RETURN-LIST      PRODCLMRQ.IsMandatory

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID NO-UNDO.
      FIND PRODUCT WHERE PRODUCT.Product = "PA" NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN ENTITY-RECID = RECID(PRODUCT).
                           ELSE ENTITY-RECID = ?.
   END.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN    = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN = ",1".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODCLMRQ CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODCLMRQ.ClmReqCode CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODCLMRQ ~
      WHERE PRODCLMRQ.Product = LC_Product NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ" ~
  AND CODES.Code = PRODCLMRQ.ClmReqCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODCLMRQ CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODCLMRQ


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PRODCLMRQ.IncludeRef PRODCLMRQ.ReqNotes ~
PRODCLMRQ.IsMandatory PRODCLMRQ.ReqSCode 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}IncludeRef ~{&FP2}IncludeRef ~{&FP3}~
 ~{&FP1}ReqNotes ~{&FP2}ReqNotes ~{&FP3}~
 ~{&FP1}IsMandatory ~{&FP2}IsMandatory ~{&FP3}~
 ~{&FP1}ReqSCode ~{&FP2}ReqSCode ~{&FP3}
&Scoped-define ENABLED-TABLES PRODCLMRQ
&Scoped-define FIRST-ENABLED-TABLE PRODCLMRQ
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_Dupl B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW SEL-Covers 
&Scoped-Define DISPLAYED-FIELDS PRODCLMRQ.IncludeRef PRODCLMRQ.ReqNotes ~
PRODCLMRQ.IsMandatory PRODCLMRQ.ReqSCode PRODCLMRQ.EffectiveDate ~
PRODCLMRQ.ClaimLimit PRODCLMRQ.ReqSDate 
&Scoped-Define DISPLAYED-OBJECTS SEL-Covers cCoverDesc LC_Product-1 ~
LC_ProdDes1 ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 PRODCLMRQ.IncludeRef cCoverDesc PRODCLMRQ.ReqNotes ~
PRODCLMRQ.IsMandatory PRODCLMRQ.ReqSCode PRODCLMRQ.EffectiveDate ~
PRODCLMRQ.ReqSDate 
&Scoped-define List-2 PRODCLMRQ.EffectiveDate PRODCLMRQ.IsMandatory ~
PRODCLMRQ.ClaimLimit PRODCLMRQ.ReqSCode PRODCLMRQ.IncludeRef SEL_CoversList ~
PRODCLMRQ.ReqNotes 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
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

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Dupl 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Copy":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Copy From...".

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

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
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

DEFINE VARIABLE cCoverDesc AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 26.2 BY 2.57 NO-BOX 
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDes1 AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 92.2 BY .81
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product-1 AS CHARACTER FORMAT " X(5)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .81
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 5 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 1.24.

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 38.4 BY 1.33
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-89
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32.6 BY 12.

DEFINE RECTANGLE RECT-90
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32.6 BY 4.38.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 119.2 BY 1.86.

DEFINE VARIABLE SEL-Covers AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 26.2 BY 6
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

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

DEFINE VARIABLE LC_CondName AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 85.6 BY 2.38 NO-BOX 
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CoverDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Cover" 
     VIEW-AS FILL-IN 
     SIZE 86 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 90.4 BY .81
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(5)":U 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 14 BY .81
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-29
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.6 BY 1.95.

DEFINE RECTANGLE RECT-30
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 66.2 BY 6.81.

DEFINE RECTANGLE RECT-31
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.6 BY 8.38.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 106.6 BY 1.86.

DEFINE VARIABLE SEL_CoversList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 20.8 BY 6 TOOLTIP "Covers where Requirement applies"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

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
      PRODCLMRQ, 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODCLMRQ.ClmReqCode COLUMN-LABEL " C  o  d  e" FORMAT "X(13)"
      CODES.Eng_Full COLUMN-LABEL "Requirement Description" FORMAT "X(67)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 85.6 BY 12.19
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
         AT COL 32.2 ROW 3.76
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     PRODCLMRQ.ClmReqCode AT ROW 2.19 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(5)"
          VIEW-AS FILL-IN 
          SIZE 18.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_CondName AT ROW 2.19 COL 34.6 NO-LABEL
     PRODCLMRQ.EffectiveDate AT ROW 3.38 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Effective" FORMAT "99/99/9999"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODCLMRQ.IsMandatory AT ROW 4.62 COL 15.4
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .86
          FGCOLOR 1 
     PRODCLMRQ.ClaimLimit AT ROW 6.57 COL 13.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PRODCLMRQ.ReqSDate AT ROW 8.14 COL 30.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
     PRODCLMRQ.ReqSCode AT ROW 8.24 COL 15.4
          LABEL "Active as at:"
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .86
          FGCOLOR 0 
     PRODCLMRQ.IncludeRef AT ROW 10.1 COL 15.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Manually", "0":U,
"Always", "1":U,
"Cover Based", "2":U
          SIZE 16.4 BY 2.57
          FGCOLOR 1 FONT 4
     SEL_CoversList AT ROW 10.1 COL 32.6 HELP
          "Covers where Requirement Applies (Press F1 for Help)" NO-LABEL
     PRODCLMRQ.ReqNotes AT ROW 10.1 COL 55.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 63.2 BY 6
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_CoverDesc AT ROW 16.62 COL 30.6 COLON-ALIGNED
     B_OK_MAIN AT ROW 18.76 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.76 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.76 COL 77.6
     BN_Prev_Main AT ROW 18.76 COL 83.2
     BN_Next_Main AT ROW 18.76 COL 88.8
     BN_Last_Main AT ROW 18.76 COL 94.4
     B_HELP_MAIN AT ROW 18.76 COL 101 HELP
          "Help"
     LC_Product AT ROW 1.14 COL 13.2 COLON-ALIGNED
     LC_ProdDesc AT ROW 1.14 COL 27.8 COLON-ALIGNED NO-LABEL
     " Required when Claim Amount is Greater than" VIEW-AS TEXT
          SIZE 45.2 BY .67 AT ROW 5.71 COL 15.2
          FONT 4
     RECT-29 AT ROW 6 COL 13.6
     "USD" VIEW-AS TEXT
          SIZE 5.8 BY 1.05 AT ROW 6.57 COL 34.4
     "(Enter 0 if Always required)" VIEW-AS TEXT
          SIZE 26.4 BY .67 AT ROW 6.76 COL 40.8
          FGCOLOR 1 FONT 4
     " Include" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 9.38 COL 15.2
          FONT 4
     " Notes" VIEW-AS TEXT
          SIZE 7.2 BY .62 AT ROW 9.38 COL 55.4
          FONT 4
     RECT-31 AT ROW 9.62 COL 13.6
     RECT-30 AT ROW 9.62 COL 54
     RECT-8 AT ROW 18.48 COL 2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.8 BY 20.52
         FONT 8
         TITLE "Product Claim Requirement":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_Dupl AT ROW 1.38 COL 26.4 HELP
          "Copy Requirement from another Product"
     B_ORDER AT ROW 1.38 COL 97.8 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 103.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 109 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 114.6 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 4.57 COL 2.8 HELP
          "Select Product Component"
     PRODCLMRQ.IncludeRef AT ROW 5.14 COL 90.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Manually", "0":U,
"Always", "1":U,
"Cover Based", "2":U
          SIZE 16.6 BY 2.38
          FGCOLOR 1 FONT 4
     SEL-Covers AT ROW 7.62 COL 94.6 NO-LABEL
     cCoverDesc AT ROW 13.71 COL 94.6 NO-LABEL
     PRODCLMRQ.ReqNotes AT ROW 17.05 COL 10.2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 78.4 BY 4 TOOLTIP "Notes"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     PRODCLMRQ.IsMandatory AT ROW 17.05 COL 90
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .62
          FGCOLOR 1 FONT 4
     PRODCLMRQ.ReqSCode AT ROW 20.1 COL 90
          LABEL "Active"
          VIEW-AS TOGGLE-BOX
          SIZE 10.6 BY .62
          FGCOLOR 1 FONT 4
     LC_Product-1 AT ROW 3.38 COL 12.4 COLON-ALIGNED
     LC_ProdDes1 AT ROW 3.38 COL 26.2 COLON-ALIGNED NO-LABEL
     PRODCLMRQ.EffectiveDate AT ROW 18 COL 100.2 COLON-ALIGNED
          LABEL "Effective" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 1 
     PRODCLMRQ.ClaimLimit AT ROW 18.86 COL 100.2 COLON-ALIGNED
          LABEL "Claim/USD" FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.6 BY .62
          BGCOLOR 15 FGCOLOR 1 
     ORDER-FILL AT ROW 19 COL 3 NO-LABEL
     PRODCLMRQ.ReqSDate AT ROW 20.1 COL 104.8 COLON-ALIGNED
          LABEL "as at"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 1 
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-25 AT ROW 1.43 COL 40.4
     "  Claim Requirements for" VIEW-AS TEXT
          SIZE 36.6 BY 1 AT ROW 1.57 COL 41.2
          BGCOLOR 15 FGCOLOR 9 FONT 23
     RECT-14 AT ROW 3.14 COL 2.4
     " Include" VIEW-AS TEXT
          SIZE 9 BY .67 AT ROW 4.43 COL 90.4
          FONT 4
     RECT-89 AT ROW 4.76 COL 89
     " Requirement is" VIEW-AS TEXT
          SIZE 15.4 BY .67 AT ROW 16.33 COL 90.4
          FONT 4
     RECT-90 AT ROW 16.67 COL 89
     "Notes:" VIEW-AS TEXT
          SIZE 7 BY .71 AT ROW 17 COL 2.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121.8 BY 20.52
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-PRODCLMRQ B "?" ? ims PRODCLMRQ
      TABLE: B-PRODUCT B "?" ? ims PRODUCT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Product Claim Requirements"
         COLUMN             = 10.4
         ROW                = 5.24
         HEIGHT             = 20.52
         WIDTH              = 121.8
         MAX-HEIGHT         = 20.52
         MAX-WIDTH          = 121.8
         VIRTUAL-HEIGHT     = 20.52
         VIRTUAL-WIDTH      = 121.8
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



/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW TEXT-7 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRODCLMRQ-MAIN".

/* SETTINGS FOR EDITOR cCoverDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       cCoverDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN PRODCLMRQ.ClaimLimit IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PRODCLMRQ.EffectiveDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RADIO-SET PRODCLMRQ.IncludeRef IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODCLMRQ.IsMandatory IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_ProdDes1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-25 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-89 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-90 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR PRODCLMRQ.ReqNotes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       PRODCLMRQ.ReqNotes:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       PRODCLMRQ.ReqNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR TOGGLE-BOX PRODCLMRQ.ReqSCode IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODCLMRQ.ReqSDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PRODCLMRQ-FORM".

/* SETTINGS FOR FILL-IN PRODCLMRQ.ClaimLimit IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN PRODCLMRQ.ClmReqCode IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN PRODCLMRQ.EffectiveDate IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RADIO-SET PRODCLMRQ.IncludeRef IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODCLMRQ.IsMandatory IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR LC_CondName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_CondName:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_CoverDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProdDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-29 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-30 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-31 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR PRODCLMRQ.ReqNotes IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX PRODCLMRQ.ReqSCode IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PRODCLMRQ.ReqSDate IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL_CoversList IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       SEL_CoversList:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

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
     _TblList          = "ims.PRODCLMRQ,ims.CODES WHERE ims.PRODCLMRQ ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODCLMRQ.Product = LC_Product"
     _JoinCode[2]      = "CODES.Tbl_Name = ""_CLAIM-REQ""
  AND CODES.Code = PRODCLMRQ.ClmReqCode"
     _FldNameList[1]   > ims.PRODCLMRQ.ClmReqCode
"PRODCLMRQ.ClmReqCode" " C  o  d  e" "X(13)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Requirement Description" "X(67)" "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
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
ON CTRL-C OF FRAME MAIN-UPDATE-FRAME /* Product Claim Requirement */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Product Claim Requirement */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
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


&Scoped-define SELF-NAME B_Dupl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Dupl MAIN-WIN
ON CHOOSE OF B_Dupl IN FRAME MAIN-FRAME /* Copy */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN CopyFrom.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
  {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON ENTRY OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   IF LC_Action = "View" THEN
      ASSIGN SEL_CoversList:SENSITIVE = yes.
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODCLMRQ.ClmReqCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCLMRQ.ClmReqCode MAIN-WIN
ON HELP OF PRODCLMRQ.ClmReqCode IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_CondName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  &SCOPED-DEFINE NO-ASSIGN     yes
  {incl\FldHelp.i "help\Codes.w('_CLAIM-REQ', False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE NO-ASSIGN
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCLMRQ.ClmReqCode MAIN-WIN
ON LEAVE OF PRODCLMRQ.ClmReqCode IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.PRODUCT = LC_Product ~
                     AND MAIN-BUFFER.ClmReqCode = {&SELF-NAME}:SCREEN-VALUE
  &SCOPED-DEFINE DESC-FIELD    LC_CondName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\IFHelpGo.i}
  {incl\TM-MUniq.i}
  {incl\NotEmpty.i}
  ASSIGN LC_WORK = {&SELF-NAME}:SCREEN-VALUE.
  IF LC_Work = "_UDF" THEN DO:
     MESSAGE "The User-Defined Requirement Cannot be Added here!" SKIP(1)
             "It can only be Attached to a Specific Claim." SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  FIND CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ"
               AND CODES.Code = LC_WORK NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CODES THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  ASSIGN LC_CondName:SCREEN-VALUE = CODES.Eng_Full + chr(10) + 
                                    ENTRY(INTEGER(CODES.Eng_Short),"Internal,External") + " Document" +
                                    (IF CODES.Frn_Short <> "" THEN (", Reference: " + CODES.Frn_Short)
                                                              ELSE "") + ".".
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODCLMRQ.EffectiveDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCLMRQ.EffectiveDate MAIN-WIN
ON LEAVE OF PRODCLMRQ.EffectiveDate IN FRAME MAIN-UPDATE-FRAME /* Effective */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      {&SELF-NAME} = ? THEN DO:
      MESSAGE "Invalid Effective Date!" SKIP(1)
              "Please Retry" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODCLMRQ.IncludeRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCLMRQ.IncludeRef MAIN-WIN
ON VALUE-CHANGED OF PRODCLMRQ.IncludeRef IN FRAME MAIN-UPDATE-FRAME /* Include */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < "2" THEN DO:
      ASSIGN SEL_CoversList:LIST-ITEMS = ""
             SEL_CoversList = ""
             SEL_CoversList:SENSITIVE = no.
      DISPLAY SEL_CoversList
         WITH FRAME MAIN-UPDATE-FRAME.
      HIDE LC_CoverDesc IN FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ASSIGN SEL_CoversList:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PRODCLMRQ.IncludeRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCLMRQ.IncludeRef MAIN-WIN
ON VALUE-CHANGED OF PRODCLMRQ.IncludeRef IN FRAME MAIN-FRAME /* Include */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME PRODCLMRQ.IsMandatory
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCLMRQ.IsMandatory MAIN-WIN
ON ENTRY OF PRODCLMRQ.IsMandatory IN FRAME MAIN-UPDATE-FRAME /* Mandatory */
DO:
   IF LC_Action = "Edit" THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      PRODCLMRQ.EffectiveDate:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PRODCLMRQ.IsMandatory
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCLMRQ.IsMandatory MAIN-WIN
ON VALUE-CHANGED OF PRODCLMRQ.IsMandatory IN FRAME MAIN-FRAME /* Mandatory */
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
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      IF PRODCLMRQ.IncludeRef = "2" THEN DO:
         ASSIGN SEL-Covers:LIST-ITEMS = PRODCLMRQ.CoversList
                SEL-Covers:TOOLTIP    = "Covers where " + PRODCLMRQ.ClmReqCode + " applies"
                SEL-Covers            = ENTRY(1, PRODCLMRQ.CoversList)
                SEL-Covers:SENSITIVE  = yes.
                SEL-Covers:VISIBLE    = yes.
         FIND COVERAGE WHERE COVERAGE.Cover = SEL-Covers NO-LOCK NO-ERROR.
         cCoverDesc = (IF AVAILABLE COVERAGE 
                          THEN COVERAGE.Eng_Desc 
                          ELSE ("Cover " + SEL-Covers + " Not Found!")).
         DISPLAY SEL-Covers cCoverDesc WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN SEL-Covers:LIST-ITEMS = ""
                SEL-Covers:TOOLTIP    = ""
                SEL-Covers            = ""
                SEL-Covers:VISIBLE    = no
                cCoverDesc:VISIBLE    = no.
      END.
   END.
   ELSE DO:
      HIDE {&LIST-1} IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PRODCLMRQ.ReqSCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODCLMRQ.ReqSCode MAIN-WIN
ON VALUE-CHANGED OF PRODCLMRQ.ReqSCode IN FRAME MAIN-FRAME /* Active */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Covers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Covers MAIN-WIN
ON VALUE-CHANGED OF SEL-Covers IN FRAME MAIN-FRAME
DO:
   IF SEL-Covers:SCREEN-VALUE = "" OR
      SEL-Covers:SCREEN-VALUE = ? THEN DO:
      HIDE cCoverDesc IN FRAME MAIN-FRAME.
   END.
   ELSE DO:
      FIND COVERAGE WHERE COVERAGE.Cover = SEL-Covers:SCREEN-VALUE NO-LOCK NO-ERROR.
      cCoverDesc = (IF AVAILABLE COVERAGE 
                       THEN COVERAGE.Eng_Desc 
                       ELSE ("Cover " + SEL-Covers:SCREEN-VALUE + " Not Found!")).
      DISPLAY cCoverDesc WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SEL_CoversList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_CoversList MAIN-WIN
ON HELP OF SEL_CoversList IN FRAME MAIN-UPDATE-FRAME
DO:
   IF LC_Action = "View" THEN RETURN NO-APPLY.
   ASSIGN LC_Work = SEL_CoversList:LIST-ITEMS
          LI_Work = PRODUCT.Prod_Str.
   RUN help\PTmplSel.w(False, LC_Product, LI_Work, INPUT-OUTPUT LC_Work).
   IF TRIM(LC_WORK) = "" THEN DO:
      ASSIGN SEL_CoversList:LIST-ITEMS = ""
             SEL_CoversList            = "".
   END.
   ELSE DO:
      ASSIGN SEL_CoversList:LIST-ITEMS = LC_Work
             SEL_CoversList            = ENTRY(1,LC_Work).
   END.
   DISPLAY SEL_CoversList
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL_CoversList MAIN-WIN
ON VALUE-CHANGED OF SEL_CoversList IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   IF LC_Work = "" THEN DO:
      HIDE LC_CoverDesc IN FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      FIND COVERAGE WHERE COVERAGE.Cover = LC_Work NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COVERAGE THEN
         ASSIGN LC_CoverDesc = "*** Error - Covergae Not Found! ***".
      ELSE
         ASSIGN LC_CoverDesc = COVERAGE.Eng_Desc.
      DISPLAY LC_CoverDesc
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
ASSIGN LC_PRODUCT   = PRODUCT.Product
       LC_PRODUCT-1 = LC_PRODUCT
       LC_ProdDesc  = PRODUCT.Prod_Desc
       LC_ProdDes1  = PRODUCT.Prod_Desc.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\NoWindow.i}
&ELSE
{incl\UIB_NoW.i}
&ENDIF

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\ProdClmRq.msc}        /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyFrom MAIN-WIN 
PROCEDURE CopyFrom :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cList  AS CHAR NO-UNDO.
DEF VAR cFromProduct AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cList = "".
   FOR EACH B-PRODUCT NO-LOCK:
       IF B-PRODUCT.Product = PRODUCT.Product THEN NEXT.
       IF NOT CAN-FIND(FIRST B-PRODCLMRQ WHERE B-PRODCLMRQ.Product = B-PRODUCT.Product NO-LOCK) THEN NEXT.
       cList = cList + "," + B-PRODUCT.Product + " - " + REPLACE(B-PRODUCT.Prod_Desc,",", " ").
   END.
   IF cList = "" THEN RETURN "ERROR".
   ASSIGN cList = SUBSTR(cList,2)
          cFromProduct = "" 
          LC_Work = "".
   RUN util\InpSel.w ("Product",
                     "Copy Claim Requirements from Product...",
                     cList,
                     "Please Select the Product which Claim Requirements" +
                        " are to be Copied to " + LC_ProdDes1,
                     INPUT-OUTPUT cFromProduct).
   IF cFromProduct = "" OR
      cFromProduct = ? THEN DO:
      MESSAGE "No Product was Selected!" SKIP
              "Operation wsa Aborted." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   IF CAN-FIND (FIRST B-PRODCLMRQ WHERE B-PRODCLMRQ.Product = LC_Product NO-LOCK) THEN DO:
      LC_Work = "Product Existing Claim Requirements will be DELETED!".
   END.
   LL_Work = no.
   MESSAGE "You've Selected to Copy Claim Requirements:" SKIP(1)
           " - From:" cFromProduct SKIP
           " - To:" LC_ProdDes1 SKIP
           LC_Work SKIP(1)
           "    Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN cFromProduct = SUBSTR(cFromProduct,1,3)
          LC_Work = "".

   CLOSE QUERY MAIN-BRW.
   FOR EACH B-PRODCLMRQ  WHERE B-PRODCLMRQ.Product = LC_Product:
       DELETE B-PRODCLMRQ.
   END.

   FOR EACH B-PRODCLMRQ WHERE B-PRODCLMRQ.Product = cFromProduct NO-LOCK:
       CREATE PRODCLMRQ.
       BUFFER-COPY B-PRODCLMRQ
                TO   PRODCLMRQ
            ASSIGN   PRODCLMRQ.Product = LC_Product.
   END.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-UPDATE-FRAME.
  HIDE FRAME ORDER-FRAME.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
  DISPLAY SEL-Covers cCoverDesc LC_Product-1 LC_ProdDes1 ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODCLMRQ THEN 
    DISPLAY PRODCLMRQ.IncludeRef PRODCLMRQ.ReqNotes PRODCLMRQ.IsMandatory 
          PRODCLMRQ.ReqSCode PRODCLMRQ.EffectiveDate PRODCLMRQ.ClaimLimit 
          PRODCLMRQ.ReqSDate 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Open B_Add B_Edit B_Delete B_Dupl B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW PRODCLMRQ.IncludeRef SEL-Covers PRODCLMRQ.ReqNotes 
         PRODCLMRQ.IsMandatory PRODCLMRQ.ReqSCode 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_CondName SEL_CoversList LC_CoverDesc LC_Product LC_ProdDesc 
      WITH FRAME MAIN-UPDATE-FRAME.
  IF AVAILABLE PRODCLMRQ THEN 
    DISPLAY PRODCLMRQ.ClmReqCode PRODCLMRQ.EffectiveDate PRODCLMRQ.IsMandatory 
          PRODCLMRQ.ClaimLimit PRODCLMRQ.ReqSDate PRODCLMRQ.ReqSCode 
          PRODCLMRQ.IncludeRef PRODCLMRQ.ReqNotes 
      WITH FRAME MAIN-UPDATE-FRAME.
  ENABLE PRODCLMRQ.EffectiveDate PRODCLMRQ.IsMandatory PRODCLMRQ.ClaimLimit 
         PRODCLMRQ.ReqSCode PRODCLMRQ.IncludeRef SEL_CoversList 
         PRODCLMRQ.ReqNotes B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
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
  {incl\TM-IPUBt.i}
  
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


