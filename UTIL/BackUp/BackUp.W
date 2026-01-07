&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-CODES LIKE CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  BackUp.w
      PURPOSE:  
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  
      CREATED:  
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           BACKUPINI

&SCOPED-DEFINE MAIN-TABLE       T-CODES
&SCOPED-DEFINE MAIN-KEY         T-CODES.CODE
&SCOPED-DEFINE MAIN-LOG         T-CODES.CODE
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        BY T-CODES.Eng_Short   
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     TRUE
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Token: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         T-CODES.CODE
&SCOPED-DEFINE M-NXT-P          T-CODES.ENG_FULL

&SCOPED-DEFINE MANDATORY-LIST   T-CODES.ENG_FULL
/*&SCOPED-DEFINE CAPS-LIST    */    

&SCOPED-DEFINE PATH_NAME        "UTIL\Backup\" /*+ gc_codir + "\"*/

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

/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */
DEF VAR LC_LABEL        AS CHAR    INIT "1"  NO-UNDO.

/*s RH*/
DEFINE NEW SHARED TEMP-TABLE T-IniFile 
    FIELD T_Parameter_Line AS CHARACTER
    FIELD T_parameter_seq  AS INTEGER
    INDEX T_index IS PRIMARY T_parameter_seq.

    /*
       FIELD T_Parameter_Name AS CHARACTER 
       FIELD T_Parameter_Value AS CHARACTER LABEL "VALUE"
       FIELD T_Parameter_Desc AS CHARACTER .
       */
      
      /* INDEX T-CHART_UIDX IS PRIMARY UNIQUE T_GL_NO .*/

DEFINE VARIABLE LC_OldValue AS CHARACTER  NO-UNDO. /*assigned in before edit*/
DEFINE VARIABLE LC_New_EngShort AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LC_New_TblName  AS CHARACTER  NO-UNDO.

DEFINE VARIABLE LI_DeletedRec AS INTEGER    NO-UNDO. /*assigned in before delete*/
DEFINE VARIABLE LI_Selected AS INTEGER    NO-UNDO.
DEFINE VARIABLE LI_SelectedTblName AS INTEGER    NO-UNDO.
DEFINE VARIABLE LI_VAR AS INTEGER    NO-UNDO.

DEFINE VARIABLE LL_TCodes_changed  AS LOGICAL    NO-UNDO.
DEFINE VARIABLE LL_initial-Chk-OLF AS LOGICAL    NO-UNDO.
DEFINE VARIABLE LL_initial-Chk-OLI AS LOGICAL    NO-UNDO.


DEFINE BUFFER B_Ini  FOR T-IniFile.
DEFINE BUFFER B_Code FOR T-Codes.

DEFINE VARIABLE MyDelimiter AS CHARACTER  NO-UNDO.
DEF STREAM r-streamOFF.    
DEF STREAM r-streamOLI.
DEF STREAM r-streamOLF.

/*e RH*/

{incl\Arabic.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME INI-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-IniFile T-CODES

/* Definitions for BROWSE INI-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-INI-BRW T_parameter_seq T_Parameter_Line /* T_Parameter_Name T_Parameter_Value T_Parameter_Desc */   
&Scoped-define ENABLED-FIELDS-IN-QUERY-INI-BRW   
&Scoped-define SELF-NAME INI-BRW
&Scoped-define QUERY-STRING-INI-BRW FOR EACH T-IniFile
&Scoped-define OPEN-QUERY-INI-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-IniFile.
&Scoped-define TABLES-IN-QUERY-INI-BRW T-IniFile
&Scoped-define FIRST-TABLE-IN-QUERY-INI-BRW T-IniFile


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-CODES.Code T-CODES.Eng_Full ~
T-CODES.Arb_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-CODES NO-LOCK ~
    BY T-CODES.Eng_Short
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-CODES NO-LOCK ~
    BY T-CODES.Eng_Short.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-INI-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-CODES.Code T-CODES.Eng_Full 
&Scoped-define ENABLED-TABLES T-CODES
&Scoped-define FIRST-ENABLED-TABLE T-CODES
&Scoped-Define ENABLED-OBJECTS B_Edit B_Delete B_ORDER B_Reports B_HELP ~
Btn_Done tg-offline Btn_Load F_token MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS T-CODES.Code T-CODES.Eng_Full ~
T-CODES.Arb_Full 
&Scoped-define DISPLAYED-TABLES T-CODES
&Scoped-define FIRST-DISPLAYED-TABLE T-CODES
&Scoped-Define DISPLAYED-OBJECTS lc_coname tg-offline tg-OLF tg-OLI F_token 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 T-CODES.Arb_Full ORDER-FILL 
&Scoped-define List-2 T-CODES.Eng_Full 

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
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Load 
     LABEL "Load" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_save 
     LABEL "Save" 
     SIZE 15 BY 1.14.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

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

DEFINE VARIABLE F_token AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 21.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE lc_coname AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 66.2 BY 1.1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 6.4 BY .71 TOOLTIP "Order"
     FGCOLOR 7 FONT 4 NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 56 BY 1.76.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 128.6 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE tg-offline AS LOGICAL INITIAL yes 
     LABEL "Off Line" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE tg-OLF AS LOGICAL INITIAL no 
     LABEL "On Line Full" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.2 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE tg-OLI AS LOGICAL INITIAL no 
     LABEL "On Line Incremental" 
     VIEW-AS TOGGLE-BOX
     SIZE 25.4 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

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
     SIZE 43.8 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.8 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY INI-BRW FOR 
      T-IniFile SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      T-CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE INI-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS INI-BRW MAIN-WIN _FREEFORM
  QUERY INI-BRW DISPLAY
      T_parameter_seq  
      T_Parameter_Line FORMAT "X(170)"
          
      
      /*
      T_Parameter_Name FORMAT "x(17)"
      T_Parameter_Value FORMAT "x(20)"
      T_Parameter_Desc FORMAT "x(100)"
      */
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 124.6 BY 4.52
         FONT 8 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-CODES.Code COLUMN-LABEL "Parameter" FORMAT "X(20)":U WIDTH 20.4
      T-CODES.Eng_Full COLUMN-LABEL "Value" FORMAT "X(40)":U
      T-CODES.Arb_Full COLUMN-LABEL "Description" FORMAT "X(90)":U
            WIDTH 59
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 125 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .76 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_Help_ORDER AT ROW 5.67 COL 38.6 HELP
          "Help"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 75.4 ROW 1.29
         SIZE 52 BY 8.1
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.43 COL 3.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.43 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.43 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.43 COL 106.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.43 COL 111.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 117.4 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 123.4 HELP
          "Exit this Process"
     lc_coname AT ROW 1.57 COL 29.4 COLON-ALIGNED NO-LABEL
     tg-offline AT ROW 3 COL 103
     tg-OLF AT ROW 3.67 COL 103
     tg-OLI AT ROW 4.43 COL 103
     Btn_Load AT ROW 3.57 COL 60.6 HELP
          "Load ini file"
     Btn_save AT ROW 3.57 COL 79.6 HELP
          "Save ini file"
     F_token AT ROW 4.1 COL 4.8 HELP
          "Enter Token to Find..." NO-LABEL
     MAIN-BRW AT ROW 5.24 COL 4.8 HELP
          "Select Parameter"
     INI-BRW AT ROW 9.71 COL 3.4
     T-CODES.Code AT ROW 14.95 COL 16 COLON-ALIGNED
          LABEL "Parameter"
          VIEW-AS FILL-IN 
          SIZE 22 BY 1.1
          BGCOLOR 15 FGCOLOR 4 FONT 4
     T-CODES.Eng_Full AT ROW 16.14 COL 16 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Value" FORMAT "X(200)"
          VIEW-AS FILL-IN 
          SIZE 42 BY 1.1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 17.57 COL 6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.57 COL 21.6 HELP
          "Abort Update & Exit"
     T-CODES.Arb_Full AT ROW 15.05 COL 71 NO-LABEL
          VIEW-AS EDITOR
          SIZE 59 BY 3.95
          BGCOLOR 15 FGCOLOR 1 FONT 4 NO-TAB-STOP 
     B_HELP_MAIN AT ROW 17.57 COL 53.8 HELP
          "Help"
     ORDER-FILL AT ROW 1.71 COL 98.6 NO-LABEL DEBLANK 
     Btn-RECT AT ROW 17.33 COL 4.6
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.6 BY 18.71
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-CODES T "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Backup ini file"
         COLUMN             = 13.2
         ROW                = 8.24
         HEIGHT             = 18.71
         WIDTH              = 131.6
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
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
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW F_token MAIN-FRAME */
/* BROWSE-TAB INI-BRW MAIN-BRW MAIN-FRAME */
/* SETTINGS FOR EDITOR T-CODES.Arb_Full IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       T-CODES.Arb_Full:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Btn_save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ARABDICT-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ARABDICT-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-CODES.Code IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN T-CODES.Eng_Full IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN F_token IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR BROWSE INI-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       INI-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE.

/* SETTINGS FOR FILL-IN lc_coname IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       lc_coname:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX tg-OLF IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX tg-OLI IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE INI-BRW
/* Query rebuild information for BROWSE INI-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-IniFile.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE INI-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-CODES"
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.T-CODES.Eng_Short|yes"
     _FldNameList[1]   > Temp-Tables.T-CODES.Code
"T-CODES.Code" "Parameter" ? "character" ? ? ? ? ? ? no ? no no "20.4" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-CODES.Eng_Full
"T-CODES.Eng_Full" "Value" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-CODES.Arb_Full
"T-CODES.Arb_Full" "Description" "X(90)" "character" ? ? ? ? ? ? no ? no no "59" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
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


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
    IF btn_save:SENSITIVE = TRUE THEN
    DO:
        MESSAGE "You didn't save your changes yet." skip(1) "Are you sure you want to close?"
                VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
                TITLE "Exit Without Save?" UPDATE choice AS LOGICAL.
                CASE choice:
                     WHEN TRUE THEN /* Yes */
                         APPLY "CLOSE":U TO THIS-PROCEDURE.
                     WHEN FALSE THEN /* No */
                         RETURN NO-APPLY.
                 END CASE.
    END.
    ELSE
        APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Load MAIN-WIN
ON CHOOSE OF Btn_Load IN FRAME MAIN-FRAME /* Load */
DO: 
    tg-offline:CHECKED = FALSE.
    tg-OLF:CHECKED     = FALSE.
    tg-OLI:CHECKED     = FALSE.
    
    DEFINE VARIABLE LC_FullNameOff AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_FullNameOLF AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_FullNameOLI AS CHARACTER  NO-UNDO.

    LC_FullNameOff = SEARCH( {&PATH_NAME} + "OfflineBackup-" + gc_codir + ".INI").
    LC_FullNameOLF = SEARCH( {&PATH_NAME} + "OLF-Backup-"    + gc_codir + ".INI").
    LC_FullNameOLI = SEARCH( {&PATH_NAME} + "OLI-Backup-"    + gc_codir + ".INI").

    IF(LC_FullNameOff = ?) THEN DO:
        MESSAGE "Offline BackUp file does not exist." Skip(1) 
                "Please create it with name: OfflineBackup-" + gc_codir + ".INI" SKIP(1) 
                "under the path: " + {&PATH_NAME}
            VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
        RETURN.
    END.
    ELSE DO:
        tg-offline:CHECKED = TRUE.
    END.
     
    IF(LC_FullNameOLF <> ?) THEN DO:
        tg-OLF:CHECKED = TRUE.
        LL_initial-Chk-OLF = TRUE.
    END.
    IF(LC_FullNameOLI <> ?) THEN DO:
        tg-OLI:CHECKED = TRUE.
        LL_initial-Chk-OLI = TRUE.
    END.

    ASSIGN MyDelimiter = "|".
    DEFINE VARIABLE LL_MainOne AS LOGICAL    NO-UNDO.
    
    DEFINE VARIABLE li_i  AS INTEGER    NO-UNDO.
    DEFINE VARIABLE seq   AS INTEGER    NO-UNDO.
    DEFINE VARIABLE LC_AllLine AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE Param_Name AS CHARACTER  NO-UNDO.

    DEFINE VARIABLE LC_Directory AS CHARACTER  NO-UNDO.
    
    LC_Directory = {&PATH_NAME} + "OfflineBackup-" + GC_CODIR + ".INI".
    
    INPUT STREAM r-streamOFF FROM VALUE(LC_Directory).
    
    ASSIGN LL_MainOne = FALSE.
    FOR EACH T-IniFile:
        DELETE T-IniFile.
    END.

    FOR EACH T-CODES:
        DELETE T-CODES.
    END.
    REPEAT :
        LC_AllLine = "".
        IMPORT STREAM r-streamOFF DELIMITER "^"  LC_AllLine .

        seq = seq + 50.
        CREATE T-IniFile.
        
        ASSIGN T-IniFile.T_parameter_line = LC_AllLine.
        ASSIGN T-IniFile.T_parameter_seq  = seq.
        IF INDEX (LC_AllLine,"BackupMode") > 0 THEN DO:
            NEXT.
        END.

        IF INDEX (LC_AllLine,"[Backup-DB]") > 0 THEN DO:
            ASSIGN LL_MainOne = TRUE.
        END.
            
        IF INDEX (LC_AllLine,"end of file") > 0 THEN DO:
            LEAVE.
        END.
        /*parameters name and description*/
        IF ((LL_MainOne = FALSE) AND (INDEX (LC_AllLine,MyDelimiter) > 0)) THEN
        DO:
            /*if the description is in two lines*/
            IF ( TRIM( TRIM(ENTRY (1,LC_AllLine ,MyDelimiter),";")) = "") THEN /*if without 1st trim error because the tab is not considered "" */
            DO:
                /*ASSIGN T-IniFile.T_Parameter_Desc = T-IniFile.T_Parameter_Desc + " " + TRIM(TRIM(ENTRY (2,LC_AllLine ,MyDelimiter),";")).*/
                ASSIGN T-codes.arb_full = T-codes.arb_full + " " + TRIM(TRIM(ENTRY (2,LC_AllLine ,MyDelimiter),";")).
            END.
                ELSE 
                DO:
                    li_i = li_i + 1.
                    CREATE T-codes.
                    ASSIGN T-codes.tbl_name = STRING(li_i,"99999999")
                           T-codes.CODE     = TRIM (TRIM(ENTRY (1,LC_AllLine ,MyDelimiter),";"),"")
                           T-codes.arb_full = TRIM (TRIM(ENTRY (2,LC_AllLine ,MyDelimiter),";"),"").
                END.
        END.
        /*parameters values */
        ELSE DO:
            IF (LL_MainOne = TRUE ) THEN DO:
                IF (INDEX (LC_AllLine,"=") > 0 AND SUBSTRING(LC_AllLine,1,1) <> ";") THEN DO:   /*and substring ; <> 1*/
                
                    ASSIGN Param_Name = TRIM (ENTRY (1,LC_AllLine ,"=")).
        
                    FIND FIRST T-codes WHERE T-codes.CODE = Param_Name NO-LOCK NO-ERROR.
                    IF NOT AVAILABLE T-codes THEN DO:
                        li_i = li_i + 1.
                        CREATE T-codes.                                                                          
                        ASSIGN T-codes.tbl_name = STRING(li_i,"99999999")
                               T-codes.CODE     = Param_Name.
                    END.
                    ASSIGN T-codes.eng_short = STRING(seq ,"99999999")
                           T-codes.eng_full = TRIM (TRIM (ENTRY (2,LC_AllLine ,"="),""),CHR(34)). 
                END.
                ELSE IF (SUBSTRING(TRIM(LC_AllLine),1,1) = ";") THEN DO: /*comment is added*/
                        li_i = li_i + 1.
                        CREATE T-codes.                                                                          
                        ASSIGN T-codes.tbl_name  = STRING(li_i,"99999999")                                       
                               T-codes.eng_full  = TRIM(TRIM (LC_AllLine,";"),"")
                               T-codes.eng_short = STRING(seq ,"99999999").
                END.
            END.
        END. /*Else Do*/

    END.
    INPUT STREAM r-streamOFF CLOSE.

    RUN Open_Query.
    tg-OLF:SENSITIVE = TRUE.
    tg-OLI:SENSITIVE = TRUE.
   
    {&OPEN-QUERY-INI-BRW}
    APPLY "ENTRY" TO MAIN-BRW .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_save MAIN-WIN
ON CHOOSE OF Btn_save IN FRAME MAIN-FRAME /* Save */
DO:
    DEFINE VARIABLE LC_lineOFF  AS CHAR       FORMAT "x(150)" NO-UNDO.
    DEFINE VARIABLE LC_lineOLF  AS CHAR       FORMAT "x(150)" NO-UNDO.
    DEFINE VARIABLE LC_lineOLI  AS CHAR       FORMAT "x(150)" NO-UNDO.
    
    DEFINE VARIABLE LC_FileNameOFF AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_FileNameOLF AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_FileNameOLI AS CHARACTER  NO-UNDO.

    DEFINE VARIABLE LC_FullPathOFF AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_FullPathOLF AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_FullPathOLI AS CHARACTER  NO-UNDO.
   
    DEFINE VARIABLE LL_MainOne     AS LOGICAL    NO-UNDO.

    LC_FullPathOFF = {&PATH_NAME} + "OfflineBackup-" + gc_codir + ".INI".
    LC_FullPathOLF = {&PATH_NAME} + "OLF-Backup-"    + gc_codir + ".INI".
    LC_FullPathOLI = {&PATH_NAME} + "OLI-Backup-"    + gc_codir + ".INI".

    OUTPUT STREAM r-streamOFF TO VALUE(LC_FullPathOFF).

    IF(tg-OLF:CHECKED) THEN
        OUTPUT STREAM r-streamOLF TO VALUE(LC_FullPathOLF).
    ELSE DO:
        IF(SEARCH (LC_FullPathOLF) <> ?) THEN DO:
            /*delete the old file if exist and then rename*/
            IF SEARCH({&PATH_NAME} + "Old-OLF-Backup-" + gc_codir + ".INI") <> ? THEN
                OS-DELETE VALUE({&PATH_NAME} + "Old-OLF-Backup-" + gc_codir + ".INI").
            OS-RENAME value({&PATH_NAME} + "OLF-Backup-" + gc_codir + ".INI") value({&PATH_NAME} + "Old-OLF-Backup-" + gc_codir + ".INI").
        END.
    END.
    IF(tg-OLI:CHECKED) THEN
        OUTPUT STREAM r-streamOLI TO VALUE(LC_FullPathOLI).
    ELSE DO:
        IF(SEARCH (LC_FullPathOLI) <> ?) THEN DO:
            /*delete the old file if exist and then rename*/
            IF SEARCH({&PATH_NAME} + "Old-OLI-Backup-" + gc_codir + ".INI") <> ? THEN
                OS-DELETE VALUE({&PATH_NAME} + "Old-OLI-Backup-" + gc_codir + ".INI").
            OS-RENAME value({&PATH_NAME} + "OLI-Backup-" + gc_codir + ".INI") value({&PATH_NAME} + "Old-OLI-Backup-" + gc_codir + ".INI").
        END.
   END.      

    ASSIGN LL_MainOne = FALSE.

    FOR EACH T-IniFile:
        LC_lineOFF = T-IniFile.T_Parameter_Line.
        LC_lineOLF = T-IniFile.T_Parameter_Line.
        LC_lineOLI = T-IniFile.T_Parameter_Line.

        IF INDEX (LC_lineOFF,"[Backup-DB]") > 0 THEN DO:
            ASSIGN LL_MainOne = TRUE.
        END.
        /*
        IF SUBSTR(LC_LINEOFF,1,1) <> ";" THEN DO:
            ASSIGN Param_Name = TRIM (ENTRY (1,LC_lineOFF ,"=")).
            FIND FIRST T-codes WHERE T-codes.CODE = Param_Name NO-LOCK NO-ERROR.
            IF AVAILABLE T-CODES THEN DO:
                ASSIGN LC_lineOFF  = Param_Name + "=" + CHR(34) + T-CODES.ENG_FULL + CHR(34)
                       LC_lineOLF  = Param_Name + "=" + CHR(34) + T-CODES.ENG_FULL + CHR(34)
                       LC_lineOLI  = Param_Name + "=" + CHR(34) + T-CODES.ENG_FULL + CHR(34).
            END.
        END.
        */
        /*change BKMode */
        IF ((INDEX (LC_lineOFF,"BackupMode") > 0) AND (LL_MainOne = TRUE)) THEN DO:
            ASSIGN LC_lineOLF  =  REPLACE (LC_lineOFF,"offline","online-full")
                   LC_lineOLI  =  REPLACE (LC_lineOFF,"offline","online-incr").
        END.
        /*change date to today date*/
        IF ((LL_MainOne = FALSE)AND (INDEX(LC_lineOFF,MyDelimiter) = 0) AND (INDEX(LC_lineOFF,"DATE") > 0 ))  THEN DO:
           LC_lineOFF = "; Date: " + REPLACE(STRING(TODAY,"99/99/9999"),"/"," / ").
           LC_lineOLF = "; Date: " + REPLACE(STRING(TODAY,"99/99/9999"),"/"," / ").
           LC_lineOLI = "; Date: " + REPLACE(STRING(TODAY,"99/99/9999"),"/"," / ").
        END.

        IF(tg-offline:CHECKED) THEN /*no need for if*/
            PUT STREAM r-streamOFF  LC_lineOFF SKIP.
        IF(tg-OLF:CHECKED) THEN
            PUT STREAM r-streamOLF  LC_lineOLF SKIP.
        IF(tg-OLI:CHECKED) THEN
            PUT STREAM r-streamOLI  LC_lineOLI SKIP.
    END.

    /*close the opened stream*/
    IF(tg-offline:CHECKED) THEN
        OUTPUT STREAM r-streamOFF CLOSE.
    IF(tg-OLF:CHECKED) THEN
        OUTPUT STREAM r-streamOLF CLOSE.
    IF(tg-OLI:CHECKED) THEN
        OUTPUT STREAM r-streamOLI CLOSE.

    btn_save:SENSITIVE = FALSE.
    LL_TCodes_changed  = FALSE.
    LL_initial-Chk-OLF = tg-OLF:CHECKED.
    LL_initial-Chk-OLI = tg-OLI:CHECKED.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
  /*  T-CODES.ARB_FULL:VISIBLE = FALSE.*/
  {incl\TM-ADD.i}                    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
  {incl\TM-KCLM.i}
   btn_load:SENSITIVE = TRUE.
   IF LL_TCodes_changed = TRUE THEN
       btn_save:SENSITIVE = TRUE.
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
   ASSIGN F_token:LABEL = ORDER-FILL.
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define SELF-NAME T-CODES.Eng_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-CODES.Eng_Full MAIN-WIN
ON ENTRY OF T-CODES.Eng_Full IN FRAME MAIN-FRAME /* Value */
DO:
  ASSIGN T-Codes.Eng_Full:TOOLTIP = T-Codes.Eng_Full:SCREEN-VALUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-CODES.Eng_Full MAIN-WIN
ON VALUE-CHANGED OF T-CODES.Eng_Full IN FRAME MAIN-FRAME /* Value */
DO:
  ASSIGN T-Codes.Eng_Full:TOOLTIP = T-Codes.Eng_Full:SCREEN-VALUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_token
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_token MAIN-WIN
ON LEAVE OF F_token IN FRAME MAIN-FRAME
DO:
   DEF BUFFER BT-CODES FOR T-CODES.
    DEF VAR LR_REC        AS RECID        NO-UNDO.
    ASSIGN {&SELF-NAME}.
    FIND FIRST BT-CODES WHERE BT-CODES.CODE BEGINS F_TOKEN NO-LOCK NO-ERROR.
    IF AVAILABLE BT-CODES THEN DO:
        ASSIGN LR_REC = RECID(BT-CODES).
        REPOSITION MAIN-BRW TO RECID LR_REC.
        APPLY "ENTRY" TO Main-Brw. /****Rojeh****/
    END.  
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
    ASSIGN Btn-RECT:VISIBLE = no
           T-codes.eng_full:VISIBLE = no
           T-codes.code:VISIBLE = no.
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
ON ROW-DISPLAY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    /*the comments are filled in the "eng_full" attribute and the "code" attribute is empty*/
    IF T-codes.CODE = ""  THEN DO:  
        T-codes.CODE:BGCOLOR IN BROWSE MAIN-BRW = 14.
        T-codes.eng_full:BGCOLOR IN BROWSE MAIN-BRW = 14.
        T-codes.arb_full:BGCOLOR IN BROWSE MAIN-BRW = 14.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:   
   {incl\TM-MNVCh.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-offline
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-offline MAIN-WIN
ON VALUE-CHANGED OF tg-offline IN FRAME MAIN-FRAME /* Off Line */
DO:
  {incl\NOCHGTB.I}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-OLF
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-OLF MAIN-WIN
ON VALUE-CHANGED OF tg-OLF IN FRAME MAIN-FRAME /* On Line Full */
DO:
    IF ((tg-OLF:CHECKED <> LL_initial-Chk-OLF) OR (tg-OLI:CHECKED <> LL_initial-Chk-OLI) OR (LL_TCodes_changed = TRUE)) THEN
        btn_save:SENSITIVE = TRUE.
    ELSE
        btn_save:SENSITIVE = FALSE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-OLI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-OLI MAIN-WIN
ON VALUE-CHANGED OF tg-OLI IN FRAME MAIN-FRAME /* On Line Incremental */
DO:
    IF ((tg-OLF:CHECKED <> LL_initial-Chk-OLF) OR (tg-OLI:CHECKED <> LL_initial-Chk-OLI) OR (LL_TCodes_changed = TRUE)) THEN
        btn_save:SENSITIVE = TRUE.
    ELSE
        btn_save:SENSITIVE = FALSE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME INI-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
lc_coname = gc_coname.

LL_TCodes_changed  = FALSE.
LL_initial-Chk-OLF = FALSE.
LL_initial-Chk-OLI = FALSE.



{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library           */

/*{incl\Void.msc}*/                 /* MAIN  Table SPECIAL Code - Void file */

{UTIL\Backup\BackUp.msc}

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
  DISPLAY lc_coname tg-offline tg-OLF tg-OLI F_token 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE T-CODES THEN 
    DISPLAY T-CODES.Code T-CODES.Eng_Full T-CODES.Arb_Full 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done tg-offline Btn_Load 
         F_token MAIN-BRW T-CODES.Code T-CODES.Eng_Full 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_Help_ORDER B_OK_ORDER B_Cancel_ORDER RECT-3 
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    util\Oq-arbdic.i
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

  {incl\TM-IPUB1.i}
  FIND FIRST B_Ini NO-LOCK NO-ERROR.
  IF AVAILABLE B_Ini THEN
      B_Add:SENSITIVE = YES.
  ELSE
      B_Add:SENSITIVE = NO.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

