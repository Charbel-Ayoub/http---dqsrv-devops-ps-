&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\Catastrophy.w
      PURPOSE:  Manage Catastrphies
       AUTHOR:  Nabil J. Salloum
      CREATED:  Aug. 4, 2001.
============================================================================= */
CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           KTASTROF

&SCOPED-DEFINE MAIN-TABLE       KTASTROF
&SCOPED-DEFINE MAIN-KEY         KTASTROF.CatastrophyNo 
&SCOPED-DEFINE MAIN-LOG         TRIM(STRING(KTASTROF.CatastrophyNo))
&SCOPED-DEFINE MAIN-WHERE       WHERE KTASTROF.CatastDesc CONTAINS cBegins
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Catastrophy no: " + TRIM(STRING({&MAIN-KEY})) SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no KTASTROF.DateOccured:SENSITIVE = NOT CAN-FIND(FIRST KTASTLNK OF KTASTROF NO-LOCK)
&SCOPED-DEFINE M-NXT-P          KTASTROF.CatastDesc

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
    &SCOPED-DEFINE CKL             {&CHILD-KEY}
&ENDIF

&SCOPED-DEFINE MANDATORY-LIST   KTASTROF.CatastDesc
/* &SCOPED-DEFINE RETURN-LIST */
/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* 3 Indexes */
       LC_ORDLST_MAIN        = ",1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_FIELD AS CHAR NO-UNDO.
DEF VAR LH_FIELD AS WIDGET-HANDLE NO-UNDO.

DEF VAR dDate AS DATE NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CLAIM-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES KTASTLNK CLAIMS KTASTROF

/* Definitions for BROWSE CLAIM-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CLAIM-BRW ~
TRIM(CLAIMS.Sub_Journal) + "/" + STRING(CLAIMS.ClaimYear, "999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CLAIM-BRW 
&Scoped-define QUERY-STRING-CLAIM-BRW FOR EACH KTASTLNK ~
      WHERE KTASTLNK.CatastrophyNo = KTASTROF.Catastrophy NO-LOCK, ~
      EACH CLAIMS WHERE CLAIMS.ClaimSerNo = KTASTLNK.ClaimSerNo NO-LOCK
&Scoped-define OPEN-QUERY-CLAIM-BRW OPEN QUERY CLAIM-BRW FOR EACH KTASTLNK ~
      WHERE KTASTLNK.CatastrophyNo = KTASTROF.Catastrophy NO-LOCK, ~
      EACH CLAIMS WHERE CLAIMS.ClaimSerNo = KTASTLNK.ClaimSerNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CLAIM-BRW KTASTLNK CLAIMS
&Scoped-define FIRST-TABLE-IN-QUERY-CLAIM-BRW KTASTLNK
&Scoped-define SECOND-TABLE-IN-QUERY-CLAIM-BRW CLAIMS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW KTASTROF.CatastrophyNo ~
KTASTROF.DateOccured SUBSTRING (KTASTROF.CatastDesc,1,50) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW KTASTROF.CatastrophyNo 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW KTASTROF
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW KTASTROF
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH KTASTROF NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH KTASTROF NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW KTASTROF
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW KTASTROF


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS KTASTROF.CatastDesc 
&Scoped-define ENABLED-TABLES KTASTROF
&Scoped-define FIRST-ENABLED-TABLE KTASTROF
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done cBegins MAIN-BRW Bn_OpenClaim 
&Scoped-Define DISPLAYED-FIELDS KTASTROF.CatastDesc 
&Scoped-define DISPLAYED-TABLES KTASTROF
&Scoped-define FIRST-DISPLAYED-TABLE KTASTROF
&Scoped-Define DISPLAYED-OBJECTS cBegins ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 KTASTROF.DateOccured KTASTROF.CatastDesc 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_OpenClaim 
     LABEL "Open Claim..." 
     SIZE 28.6 BY 1.14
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

DEFINE VARIABLE cBegins AS CHARACTER FORMAT "X(256)":U 
     LABEL "Find Catastrophies with the Word" 
     VIEW-AS FILL-IN 
     SIZE 76.6 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 4 BY .62
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-101
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 86.2 BY 1.52.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 1.86
     BGCOLOR 8 .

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

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.4 BY 1.95.

DEFINE RECTANGLE RECT-100
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 7.86.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 50.8 BY 1.95.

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
DEFINE QUERY CLAIM-BRW FOR 
      KTASTLNK, 
      CLAIMS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      KTASTROF SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CLAIM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CLAIM-BRW MAIN-WIN _STRUCTURED
  QUERY CLAIM-BRW NO-LOCK DISPLAY
      TRIM(CLAIMS.Sub_Journal) + "/" + STRING(CLAIMS.ClaimYear, "999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) COLUMN-LABEL " Claim Official no" FORMAT "X(24)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 28.6 BY 13.1
         BGCOLOR 15 FGCOLOR 12 FONT 4 ROW-HEIGHT-CHARS .6 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      KTASTROF.CatastrophyNo COLUMN-LABEL "Catastrophy#" FORMAT ">>>,>>>":U
            WIDTH 13.6
      KTASTROF.DateOccured COLUMN-LABEL " Date Occured" FORMAT "99/99/9999":U
            WIDTH 14.4
      SUBSTRING (KTASTROF.CatastDesc,1,50) COLUMN-LABEL " Catastrophy Description" FORMAT "X(50)":U
            WIDTH 52.2 COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 LABEL-FONT 4
  ENABLE
      KTASTROF.CatastrophyNo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 86.2 BY 7.52
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .62 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     KTASTROF.CatastrophyNo AT ROW 1.91 COL 2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT ">>>,>>>"
          VIEW-AS FILL-IN 
          SIZE 15.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     KTASTROF.DateOccured AT ROW 1.91 COL 35.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Occured on" FORMAT "99/99/9999"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     KTASTROF.CatastDesc AT ROW 3.86 COL 4 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 1000
          SIZE 113.6 BY 7
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 16.38 COL 3 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.38 COL 18.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 16.38 COL 53.6
     BN_Prev_Main AT ROW 16.38 COL 59.2
     BN_Next_Main AT ROW 16.38 COL 64.8
     BN_Last_Main AT ROW 16.38 COL 70.4
     B_HELP_MAIN AT ROW 16.38 COL 77 HELP
          "Help"
     RECT-1 AT ROW 16.05 COL 1.8
     RECT-100 AT ROW 3.33 COL 2.2
     RECT-98 AT ROW 1.48 COL 2.2
     " Description" VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 3.05 COL 4
          FONT 4
     " Catastrophy no" VIEW-AS TEXT
          SIZE 16.2 BY .67 AT ROW 1.14 COL 3.6
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.4 BY 18.19
         FONT 8
         TITLE "Catastrophy Record":L.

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
         AT COL 31 ROW 3.84
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.48 COL 3.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.48 COL 8.8 HELP
          "Add a New Record"
     B_Edit AT ROW 1.48 COL 14.4 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.48 COL 20 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.48 COL 95.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.48 COL 101.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.48 COL 107 HELP
          "Help"
     Btn_Done AT ROW 1.48 COL 112.6 HELP
          "Exit this Process"
     cBegins AT ROW 3.29 COL 40.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 4.57 COL 2.2 HELP
          "Select Catastrphy Event"
     Bn_OpenClaim AT ROW 4.57 COL 90.2 HELP
          "Open Selected Claim"
     CLAIM-BRW AT ROW 5.81 COL 90.4 HELP
          "Select Related Claim"
     KTASTROF.CatastDesc AT ROW 12.24 COL 2.2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 86.2 BY 4.95
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ORDER-FILL AT ROW 1.95 COL 82.4 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.19 COL 2.2
     RECT-101 AT ROW 17.38 COL 2.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.4 BY 18.19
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
         TITLE              = "Catastrophies"
         COLUMN             = 17.6
         ROW                = 3.86
         HEIGHT             = 18.19
         WIDTH              = 119.4
         MAX-HEIGHT         = 18.19
         MAX-WIDTH          = 119.4
         VIRTUAL-HEIGHT     = 18.19
         VIRTUAL-WIDTH      = 119.4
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
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW cBegins MAIN-FRAME */
/* BROWSE-TAB CLAIM-BRW Bn_OpenClaim MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "KTASTROF-MAIN".

ASSIGN 
       KTASTROF.CatastDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR BROWSE CLAIM-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-101 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "KTASTROF-FORM".

/* SETTINGS FOR EDITOR KTASTROF.CatastDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN KTASTROF.CatastrophyNo IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN KTASTROF.DateOccured IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-100 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CLAIM-BRW
/* Query rebuild information for BROWSE CLAIM-BRW
     _TblList          = "ims.KTASTLNK,ims.CLAIMS WHERE ims.KTASTLNK ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "KTASTLNK.CatastrophyNo = KTASTROF.Catastrophy"
     _JoinCode[2]      = "CLAIMS.ClaimSerNo = KTASTLNK.ClaimSerNo"
     _FldNameList[1]   > "_<CALC>"
"TRIM(CLAIMS.Sub_Journal) + ""/"" + STRING(CLAIMS.ClaimYear, ""999"") + ""/"" + TRIM(STRING(CLAIMS.ClaimNo))" " Claim Official no" "X(24)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CLAIM-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.KTASTROF"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.KTASTROF.CatastrophyNo
"KTASTROF.CatastrophyNo" "Catastrophy#" ? "integer" ? ? ? ? ? ? yes ? no no "13.6" yes no no "U" "" ""
     _FldNameList[2]   > ims.KTASTROF.DateOccured
"KTASTROF.DateOccured" " Date Occured" ? "date" ? ? ? ? ? ? no ? no no "14.4" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"SUBSTRING (KTASTROF.CatastDesc,1,50)" " Catastrophy Description" "X(50)" ? ? ? 4 12 15 4 no ? no no "52.2" yes no no "U" "" ""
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Catastrophy Record */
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
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   {incl\TM-ADD.i}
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
   RUN PrintBrands.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME KTASTROF.CatastrophyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL KTASTROF.CatastrophyNo MAIN-WIN
ON LEAVE OF KTASTROF.CatastrophyNo IN FRAME MAIN-UPDATE-FRAME /* Catastrophy no */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.CatastrophyNo = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME cBegins
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cBegins MAIN-WIN
ON LEAVE OF cBegins IN FRAME MAIN-FRAME /* Find Catastrophies with the Word */
DO:
   ASSIGN cBegins.
   IF cBegins = "" THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH KTASTROF NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH KTASTROF WHERE KTASTROF.CatastDesc CONTAINS cBegins NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CLAIM-BRW
&Scoped-define SELF-NAME CLAIM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CLAIM-BRW MAIN-WIN
ON VALUE-CHANGED OF CLAIM-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLAIMS THEN DO:
      Bn_OpenClaim:SENSITIVE = yes.
   END.
   ELSE DO:
      Bn_OpenClaim:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME KTASTROF.DateOccured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL KTASTROF.DateOccured MAIN-WIN
ON LEAVE OF KTASTROF.DateOccured IN FRAME MAIN-UPDATE-FRAME /* Occured on */
DO:
   ASSIGN dDate = DATE({&SELF-NAME}:SCREEN-VALUE) NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   {&SELF-NAME}:SCREEN-VALUE = STRING(dDate,"99/99/9999").
   IF dDate > TODAY THEN DO:
      MESSAGE "Are you Predicting a Catastrophy on:" {&SELF-NAME}:SCREEN-VALUE "?" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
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
ON END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   Bn_OpenClaim:SENSITIVE = no.
   {incl\TM-MNEnt.i}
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
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE KTASTROF THEN DO:
      ASSIGN B_Reports:SENSITIVE = (ENTRY(1, B_Reports:PRIVATE-DATA) = "1").
      DISPLAY KTASTROF.CatastDesc WITH FRAME MAIN-FRAME.
      OPEN QUERY CLAIM-BRW
             FOR EACH KTASTLNK WHERE KTASTLNK.CatastrophyNo = KTASTROF.CatastrophyNo NO-LOCK,
                 EACH CLAIMS WHERE CLAIMS.ClaimSerNo = KTASTLNK.ClaimSerNo NO-LOCK.
   END.
   ELSE DO:
      HIDE KTASTROF.CatastDesc IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CLAIM-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\Catastrophy.msc}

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
  DISPLAY cBegins ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE KTASTROF THEN 
    DISPLAY KTASTROF.CatastDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done cBegins 
         MAIN-BRW Bn_OpenClaim KTASTROF.CatastDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE KTASTROF THEN 
    DISPLAY KTASTROF.CatastrophyNo KTASTROF.DateOccured KTASTROF.CatastDesc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE KTASTROF.CatastrophyNo KTASTROF.DateOccured KTASTROF.CatastDesc 
         B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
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
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    insur\OQ-Branc.i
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport MAIN-WIN 
PROCEDURE PrintReport :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN util\BrwSend.w (MAIN-BRW:Handle).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   ASSIGN cBegins = "".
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

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

