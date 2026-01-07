&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE: 
      PURPOSE:  Maintenance Table
   PARAMETERS:  
   
       AUTHOR: Rima Semaan
      CREATED March 2005
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           Supplier
&SCOPED-DEFINE MAIN-TABLE       Supplier
&SCOPED-DEFINE MAIN-KEY         Supplier.pin
                
&SCOPED-DEFINE MAIN-LOG         STRING(Supplier.PIN)               
&SCOPED-DEFINE MAIN-BY-1             
&SCOPED-DEFINE MAIN-ADD-ONE     TRUE   
             
&SCOPED-DEFINE MAIN-DISPLAY     Supplier.Pin 
&SCOPED-DEFINE MKL              SUPPLIER.Agency SUPPLIER.LaborDiscPct SUPPLIER.LaborPartsDiscPct SUPPLIER.PartsDiscPct SUPPLIER.Pin SUPPLIER.Type  
&SCOPED-DEFINE M-DEL-MSG        "Proceed with DELETE?"
                                
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = NO  
&SCOPED-DEFINE M-ANXT-P         SUPPLIER.pin
&SCOPED-DEFINE M-NXT-P          SUPPLIER.TYPE
&SCOPED-DEFINE MANDATORY-LIST   SUPPLIER.PIN


/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 1 .  
       LC_ORDLST_MAIN        = "Supplier,1".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME main-frame
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SUPPLIER

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW SUPPLIER.Pin ~
IF (SUPPLIER.Type = "G")  THEN ("Garage") ELSE ( ( "Supplier")) ~
SUPPLIER.Agency SUPPLIER.PartsDiscPct SUPPLIER.LaborDiscPct ~
SUPPLIER.LaborPartsDiscPct 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH SUPPLIER NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH SUPPLIER NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW SUPPLIER
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW SUPPLIER


/* Definitions for FRAME main-frame                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-main-frame ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_ORDER B_Reports B_HELP ~
Btn_Done MAIN-BRW 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 SUPPLIER.Pin SUPPLIER.Type SUPPLIER.LaborDiscPct ~
SUPPLIER.LaborPartsDiscPct SUPPLIER.PartsDiscPct 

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
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE .8 BY .19
     BGCOLOR 8 FGCOLOR 8 FONT 4 NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 86.6 BY 1.67.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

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

DEFINE VARIABLE cName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 42.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cType AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 25.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 62.4 BY 1.71.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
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
     SIZE 42.8 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 36.6 BY .95 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      SUPPLIER SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      SUPPLIER.Pin FORMAT ">>>>>>>9":U
      IF (SUPPLIER.Type = "G")  THEN ("Garage") ELSE ( ( "Supplier")) COLUMN-LABEL "Type" FORMAT "X(10)":U
      SUPPLIER.Agency FORMAT "yes/no":U
      SUPPLIER.PartsDiscPct COLUMN-LABEL "Parts Disc Pct" FORMAT ">>9.99":U
      SUPPLIER.LaborDiscPct COLUMN-LABEL "Labor Disc Pct" FORMAT ">>9.99":U
            WIDTH 13.8
      SUPPLIER.LaborPartsDiscPct COLUMN-LABEL "Labor & Parts Disc Pct" FORMAT ">>9.99":U
            WIDTH 22
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 86.8 BY 11.24
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 TOOLTIP " displaying  fields of Supplier Table".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.76 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.76 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.76 COL 39 HELP
          "Help"
     RECT-3 AT ROW 5.48 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 20.8 ROW 5.05
         SIZE 47.2 BY 7.81
         FONT 9
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     SUPPLIER.Pin AT ROW 3.52 COL 15.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     SUPPLIER.Type AT ROW 4.95 COL 15.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 4.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     cName AT ROW 3.52 COL 27.6 COLON-ALIGNED NO-LABEL
     SUPPLIER.Agency AT ROW 5.05 COL 52
          VIEW-AS TOGGLE-BOX
          SIZE 12.6 BY .81
     SUPPLIER.LaborDiscPct AT ROW 6.38 COL 15.4 COLON-ALIGNED
          LABEL "Labor Disc Pct"
          VIEW-AS FILL-IN 
          SIZE 10.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     SUPPLIER.LaborPartsDiscPct AT ROW 6.38 COL 50 COLON-ALIGNED
          LABEL "Labor Parts Disc Pct"
          VIEW-AS FILL-IN 
          SIZE 10.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     SUPPLIER.PartsDiscPct AT ROW 7.76 COL 15.4 COLON-ALIGNED
          LABEL "Parts Disc Pct"
          VIEW-AS FILL-IN 
          SIZE 10.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     cType AT ROW 4.95 COL 20.2 COLON-ALIGNED NO-LABEL
     B_OK_MAIN AT ROW 10.48 COL 10.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 10.48 COL 25.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 10.48 COL 42.6
     BN_Prev_Main AT ROW 10.48 COL 48.6
     BN_Next_Main AT ROW 10.48 COL 54.8
     BN_Last_Main AT ROW 10.48 COL 60.8
     B_HELP_MAIN AT ROW 10.48 COL 66.4 HELP
          "Help"
     RECT-8 AT ROW 10.29 COL 9.6
     "SUPPLIER DETAILS" VIEW-AS TEXT
          SIZE 30 BY 1.62 AT ROW 1.43 COL 28.6
          FGCOLOR 1 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 2.67
         SIZE 71.2 BY 12.62.

DEFINE FRAME main-frame
     B_Open AT ROW 1.38 COL 5 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 10.6 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 16.2 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 21.8 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 67.4 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 73 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 78.6 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 84.2 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.57 COL 3.8 HELP
          "select record"
     ORDER-FILL AT ROW 1.38 COL 69 NO-LABEL
     TOOLBAR-RECT AT ROW 1.1 COL 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS THREE-D 
         AT COL 1 ROW 1
         SIZE 92.2 BY 13.91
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
         TITLE              = "SupplierTable"
         COLUMN             = 25.4
         ROW                = 7.62
         HEIGHT             = 14.29
         WIDTH              = 92.6
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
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
/* SETTINGS FOR FRAME main-frame
   UNDERLINE                                                            */
/* BROWSE-TAB MAIN-BRW Btn_Done main-frame */
/* SETTINGS FOR BUTTON B_Delete IN FRAME main-frame
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME main-frame     = 
                "LETTERS-MAIN".

ASSIGN 
       MAIN-BRW:MAX-DATA-GUESS IN FRAME main-frame         = 0.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME main-frame
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME main-frame           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME main-frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ADDRESS-FORM".

ASSIGN 
       cName:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

ASSIGN 
       cType:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN SUPPLIER.LaborDiscPct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SUPPLIER.LaborPartsDiscPct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SUPPLIER.PartsDiscPct IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SUPPLIER.Pin IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SUPPLIER.Type IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.SUPPLIER"
     _Options          = "NO-LOCK"
     _FldNameList[1]   = ims.SUPPLIER.Pin
     _FldNameList[2]   > "_<CALC>"
"IF (SUPPLIER.Type = ""G"")  THEN (""Garage"") ELSE ( ( ""Supplier""))" "Type" "X(10)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   = ims.SUPPLIER.Agency
     _FldNameList[4]   > ims.SUPPLIER.PartsDiscPct
"SUPPLIER.PartsDiscPct" "Parts Disc Pct" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.SUPPLIER.LaborDiscPct
"SUPPLIER.LaborDiscPct" "Labor Disc Pct" ? "decimal" ? ? ? ? ? ? no ? no no "13.8" yes no no "U" "" ""
     _FldNameList[6]   > ims.SUPPLIER.LaborPartsDiscPct
"SUPPLIER.LaborPartsDiscPct" "Labor & Parts Disc Pct" ? "decimal" ? ? ? ? ? ? no ? no no "22" yes no no "U" "" ""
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

&Scoped-define SELF-NAME main-frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL main-frame MAIN-WIN
ON HELP OF FRAME main-frame
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME MAIN-UPDATE-FRAME
DO:
  IF LC_Action <> "ADD" THEN DO:
      ASSIGN Supplier.PIN:SENSITIVE = NO.
      RUN FindPersons.
      RUN FindSupplier.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME
DO:  
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SUPPLIER.Agency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.Agency MAIN-WIN
ON VALUE-CHANGED OF SUPPLIER.Agency IN FRAME MAIN-UPDATE-FRAME /* Agency */
DO:
  ASSIGN {&Self-Name}.
  IF Supplier.TYPE <> "G" THEN ASSIGN Supplier.Agency = FALSE.
  DISP Supplier.Agency WITH  FRAME Main-Update-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}    
       IF LC_Action <> "ADD" THEN DO:
           ASSIGN Supplier.PIN:SENSITIVE = NO.
           RUN FindPersons.
           RUN FindSupplier.
       END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
    {incl\OnBNavig.i}
        IF LC_Action <> "ADD" THEN DO:
           ASSIGN Supplier.PIN:SENSITIVE = NO.
           RUN FindPersons.
           RUN FindSupplier.
       END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
       IF LC_Action <> "ADD" THEN DO:
           ASSIGN Supplier.PIN:SENSITIVE = NO.
           RUN FindPersons.
           RUN FindSupplier.
       END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
       IF LC_Action <> "ADD" THEN DO:
           ASSIGN Supplier.PIN:SENSITIVE = NO.
           RUN FindPersons.
           RUN FindSupplier.
       END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME main-frame
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME main-frame /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME main-frame /* Add */
DO:
   {incl\TM-add.i} 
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


&Scoped-define FRAME-NAME main-frame
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME main-frame /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME main-frame /* Edit */
DO:
   {incl\TM-Edit.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME main-frame /* Help */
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
  RUN ValidateData.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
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


&Scoped-define FRAME-NAME main-frame
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME main-frame /* View */
DO:
    {incl\TM-Open.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME main-frame /* Order */
DO:      
   {incl\TM-Order.i}
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME main-frame /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SUPPLIER.LaborDiscPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.LaborDiscPct MAIN-WIN
ON LEAVE OF SUPPLIER.LaborDiscPct IN FRAME MAIN-UPDATE-FRAME /* Labor Disc Pct */
DO:
  ASSIGN {&Self-Name}.
  IF Supplier.LaborDiscPct > 100 THEN DO:
      MESSAGE "Labor Discount Percentage cannot be greater than 100!"
          VIEW-AS ALERT-BOX ERROR .
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SUPPLIER.LaborPartsDiscPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.LaborPartsDiscPct MAIN-WIN
ON LEAVE OF SUPPLIER.LaborPartsDiscPct IN FRAME MAIN-UPDATE-FRAME /* Labor Parts Disc Pct */
DO:
  ASSIGN {&Self-Name}.
  IF Supplier.LaborPartsDiscPct > 100 THEN DO:
      MESSAGE "Labor and Parts Discount Percentage cannot be greater than 100!"
          VIEW-AS ALERT-BOX ERROR .
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME main-frame
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME main-frame
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME main-frame
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON END OF MAIN-BRW IN FRAME main-frame
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME main-frame
DO:
   {incl\TM-MNEnt.i}
      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME main-frame
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME main-frame
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME main-frame
DO:
   {incl\TM-MNVCh.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME SUPPLIER.PartsDiscPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.PartsDiscPct MAIN-WIN
ON LEAVE OF SUPPLIER.PartsDiscPct IN FRAME MAIN-UPDATE-FRAME /* Parts Disc Pct */
DO:
  ASSIGN {&Self-Name}.
  IF Supplier.PartsDiscPct > 100 THEN DO:
      MESSAGE "Parts Discount Percentage cannot be greater than 100!"
          VIEW-AS ALERT-BOX ERROR .
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SUPPLIER.Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.Pin MAIN-WIN
ON ENTRY OF SUPPLIER.Pin IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  /*ASSIGN {&Self-Name}.
  IF Supplier.Pin <> 0 THEN RUN FindPersons.*/

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.Pin MAIN-WIN
ON HELP OF SUPPLIER.Pin IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Persons.w(TRUE, "", INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
      IF NUM-ENTRIES(LC_RETURN) > 1 THEN
          ASSIGN SELF:SCREEN-VALUE  = ENTRY(1,LC_RETURN)
                 cName:SCREEN-VALUE = ENTRY(2,LC_RETURN).
      ELSE
          ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
  ELSE DO:
      ASSIGN Supplier.PIN = 0
             Supplier.PIN:SCREEN-VALUE = ""
             cName        = ""
             cName:SCREEN-VALUE        = "".
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.Pin MAIN-WIN
ON LEAVE OF SUPPLIER.Pin IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  ASSIGN {&Self-Name}.
  IF Supplier.Pin <> 0 THEN DO :
      RUN FindPersons.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SUPPLIER.Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.Type MAIN-WIN
ON HELP OF SUPPLIER.Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
  RUN FindSupplier.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUPPLIER.Type MAIN-WIN
ON LEAVE OF SUPPLIER.Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
  ASSIGN {&Self-Name}.
  IF Supplier.TYPE <> "G" THEN ASSIGN Supplier.Agency = FALSE.
  IF Supplier.TYPE <> "" THEN RUN FindSupplier.
  DISP Supplier.Agency WITH FRAME Main-Update-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME main-frame
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
MAIN-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME     = 100.
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library   */
{incl\TM-IPLib.i}                 /* TBLMAINT  Template Library   */

{incl\void.msc}                     /* Supplier SPECIAL Code         */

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
  ENABLE B_Open B_Add B_Edit B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
      WITH FRAME main-frame IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-main-frame}
  DISPLAY cName cType 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SUPPLIER THEN 
    DISPLAY SUPPLIER.Pin SUPPLIER.Type SUPPLIER.Agency SUPPLIER.LaborDiscPct 
          SUPPLIER.LaborPartsDiscPct SUPPLIER.PartsDiscPct 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE SUPPLIER.Pin SUPPLIER.Type cName SUPPLIER.Agency SUPPLIER.LaborDiscPct 
         SUPPLIER.LaborPartsDiscPct SUPPLIER.PartsDiscPct cType B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN RECT-8 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindPersons MAIN-WIN 
PROCEDURE FindPersons :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Update-Frame:
    IF Supplier.Pin <> 0 THEN DO:
        FIND Persons WHERE Persons.PIN = Supplier.Pin NO-LOCK NO-ERROR.
        IF AVAIL Persons THEN
            ASSIGN cName = {Incl\FullName.i}
            cName:SCREEN-VALUE = cName.
        ELSE DO:
            APPLY "HELP" TO Supplier.PIN.
            RETURN NO-APPLY.
        END.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindSupplier MAIN-WIN 
PROCEDURE FindSupplier :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Work    AS CHAR NO-UNDO.

DO WITH FRAME Main-Update-Frame:
    IF Supplier.TYPE = "" THEN RETURN "".
    FIND Codes WHERE Codes.Tbl_Name = "SupplierType" 
                 AND Codes.CODE     = Supplier.TYPE NO-LOCK NO-ERROR.
    IF AVAIL Codes  THEN DO: 
        ASSIGN cType = Codes.Eng_Full
               cType:SCREEN-VALUE = cType.
    END.
    ELSE DO:
        /*RUN "Help\Supplier.w"("SupplierType",YES,INPUT-OUTPUT LC_work).*/
        RUN "Help\Help-MotorClm.w"("SupplierType",YES,INPUT-OUTPUT LC_work).
        IF LC_work <> ""AND  NUM-ENTRIES(LC_work,"!") <> 2 /* multiple selection */ THEN DO :
            MESSAGE "Please select one type!" 
                VIEW-AS ALERT-BOX ERROR.
            APPLY "Help" TO Supplier.TYPE.
        END.
        IF LC_work <> "" THEN DO:
            FIND Codes WHERE Codes.Tbl_Name = "SupplierType" 
                         AND Codes.CODE     = SUBSTR(ENTRY(1,LC_Work),2) NO-LOCK NO-ERROR.
            IF AVAIL Codes  THEN ASSIGN cType = Codes.Eng_Full
                                        cType:SCREEN-VALUE = cType
                                        Supplier.TYPE      = Codes.CODE 
                                        Supplier.TYPE:SCREEN-VALUE = Supplier.TYPE.
            ELSE
            ASSIGN cTYpe = ""
                   cType:SCREEN-VALUE = ""
                   Supplier.TYPE      = ""
                   Supplier.TYPE:SCREEN-VALUE = "".
        END.
        ELSE DO:
            ASSIGN cTYpe = ""
                   cType:SCREEN-VALUE = ""
                   Supplier.TYPE      = ""
                   Supplier.TYPE:SCREEN-VALUE = "".
        END.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES   incl\void.i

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
   /* ASSIGN B_Add:SENSITIVE    = NO
           B_Open:SENSITIVE   = (AVAILABLE polflow) AND (GL_DEVELOP)
           B_Edit:SENSITIVE   = (AVAILABLE polflow) AND (GL_DEVELOP)
           B_Delete:SENSITIVE = NO*/
           .
           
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
DO WITH FRAME Main-Update-Frame:
    IF Supplier.PIN = 0 THEN DO:
        MESSAGE "PIN is Mandatory!" 
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF Supplier.TYPE = "" THEN DO:
        MESSAGE "Type is Mandatory!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF Supplier.LaborPartsDiscPct <> 0 AND (Supplier.LaborDiscPct <> 0 OR Supplier.PartsDiscPct <> 0) THEN DO:
        MESSAGE "Error in Discounts!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF (Supplier.LaborDiscPct + Supplier.PartsDiscPct) > 100 THEN DO:
        MESSAGE "Sum of Discounts cannot be greater than 100!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

