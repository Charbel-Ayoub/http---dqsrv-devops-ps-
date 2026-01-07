&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CODES FOR CODES.
DEFINE BUFFER B-MEDNWRK FOR MEDNWRK.
DEFINE BUFFER C-MEDNWRK FOR MEDNWRK.
DEFINE BUFFER D-MEDNWRK FOR MEDNWRK.
DEFINE TEMP-TABLE T-XCODES NO-UNDO LIKE CODES
       FIELD Gender AS CHAR
       FIELD WaitingPeriod AS INT
       FIELD FromAge AS INT
       FIELD ToAge AS INT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*----------------------------------------------------------------------------
         File:  insur\misc\MedNetworks.w
  Description:  Medical Networks
   Parameters:  Input        <none>
                Output       <none>
       Author:  Nabil J. Salloum
      Created:  October 11, 1995
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN and CHILD Table Here ***/

&SCOPED-DEFINE MODULE           MEDNETWORKS
&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         CODES.Code
&SCOPED-DEFINE MAIN-LOG         "Medical Network: " + CODES.Code
&SCOPED-DEFINE MAIN-WHERE       WHERE CODES.Tbl_Name = LC_Table
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
/* &SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE BUT2-LIST        */
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DESC           CODES.Eng_Full
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          CODES.Eng_Full
&SCOPED-DEFINE M-DEL-MSG        "Network: " + {&MAIN-KEY} SKIP(1) ~
    "Proceed with DELETE"

/* &SCOPED-DEFINE MAIN-VALIDATE    */

/* &SCOPED-DEFINE MANDATORY-LIST   */
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST        CODES.Code
/* &SCOPED-DEFINE RETURN-LIST      */

/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}                /* Define and Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled            */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:                                               */

DEF VAR LC_Table         AS CHAR NO-UNDO.
DEF VAR LC_List          AS CHAR NO-UNDO.
DEF VAR i                AS INT  NO-UNDO.
DEF VAR LL_Edit AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME HCP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES MEDNWRK HOSPITAL PERSONS B-MEDNWRK B-CODES ~
CODES

/* Definitions for BROWSE HCP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-HCP-BRW MEDNWRK.PIN MEDNWRK.EffectiveDate ~
ENTRY(INDEX("1234DVZ",HOSPITAL.HCP-Type) + 1, "Hospital,MD,") ~
(IF INDEX("MF",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  " "  + PERSONS.Family) ELSE (PERSONS.FirstName)) ~
MEDNWRK.StatusCode MEDNWRK.StatusDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HCP-BRW MEDNWRK.EffectiveDate 
&Scoped-define ENABLED-TABLES-IN-QUERY-HCP-BRW MEDNWRK
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-HCP-BRW MEDNWRK
&Scoped-define QUERY-STRING-HCP-BRW FOR EACH MEDNWRK ~
      WHERE MEDNWRK.NetCode = "" NO-LOCK, ~
      EACH HOSPITAL OF MEDNWRK NO-LOCK, ~
      EACH PERSONS OF MEDNWRK NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-HCP-BRW OPEN QUERY HCP-BRW FOR EACH MEDNWRK ~
      WHERE MEDNWRK.NetCode = "" NO-LOCK, ~
      EACH HOSPITAL OF MEDNWRK NO-LOCK, ~
      EACH PERSONS OF MEDNWRK NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-HCP-BRW MEDNWRK HOSPITAL PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HCP-BRW MEDNWRK
&Scoped-define SECOND-TABLE-IN-QUERY-HCP-BRW HOSPITAL
&Scoped-define THIRD-TABLE-IN-QUERY-HCP-BRW PERSONS


/* Definitions for BROWSE HCPNET-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-HCPNET-BRW B-MEDNWRK.NetCode ~
B-CODES.Eng_Full B-MEDNWRK.EffectiveDate B-MEDNWRK.StatusCode ~
B-MEDNWRK.StatusDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HCPNET-BRW 
&Scoped-define QUERY-STRING-HCPNET-BRW FOR EACH B-MEDNWRK ~
      WHERE B-MEDNWRK.PIN = MEDNWRK.PIN NO-LOCK, ~
      EACH B-CODES WHERE B-CODES.Tbl_Name = LC_Table ~
  AND B-CODES.Code = B-MEDNWRK.NetCode NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-HCPNET-BRW OPEN QUERY HCPNET-BRW FOR EACH B-MEDNWRK ~
      WHERE B-MEDNWRK.PIN = MEDNWRK.PIN NO-LOCK, ~
      EACH B-CODES WHERE B-CODES.Tbl_Name = LC_Table ~
  AND B-CODES.Code = B-MEDNWRK.NetCode NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-HCPNET-BRW B-MEDNWRK B-CODES
&Scoped-define FIRST-TABLE-IN-QUERY-HCPNET-BRW B-MEDNWRK
&Scoped-define SECOND-TABLE-IN-QUERY-HCPNET-BRW B-CODES


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CODES.Code CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = LC_Table NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = LC_Table NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done B_AddMembers MAIN-BRW HCP-BRW cNotes HCPNET-BRW 
&Scoped-Define DISPLAYED-OBJECTS cNotes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 CODES.Eng_Full 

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

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_AddMembers 
     LABEL "Add Members..." 
     SIZE 19.2 BY 1.14
     FONT 4.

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

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 87.2 BY 2.62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 128.6 BY 1.86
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
     SIZE 82.8 BY 1.57.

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
     FGCOLOR 9  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 9  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HCP-BRW FOR 
      MEDNWRK, 
      HOSPITAL, 
      PERSONS SCROLLING.

DEFINE QUERY HCPNET-BRW FOR 
      B-MEDNWRK, 
      B-CODES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HCP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HCP-BRW MAIN-WIN _STRUCTURED
  QUERY HCP-BRW NO-LOCK DISPLAY
      MEDNWRK.PIN COLUMN-LABEL "HCP PIN" FORMAT ">>>>>>>9":U WIDTH 11
            COLUMN-FONT 8
      MEDNWRK.EffectiveDate COLUMN-LABEL " Effective" FORMAT "99/99/9999":U
            WIDTH 13
      ENTRY(INDEX("1234DVZ",HOSPITAL.HCP-Type) + 1, "Hospital,MD,") COLUMN-LABEL "Type" FORMAT "X(15)":U
            COLUMN-FONT 4
      (IF INDEX("MF",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  " "  + PERSONS.Family) ELSE (PERSONS.FirstName)) COLUMN-LABEL " HCP Name" FORMAT "X(78)":U
            WIDTH 66
      MEDNWRK.StatusCode COLUMN-LABEL "St" FORMAT "X(1)":U WIDTH 3
      MEDNWRK.StatusDate FORMAT "99/99/9999":U WIDTH 12.2
  ENABLE
      MEDNWRK.EffectiveDate
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 128.6 BY 5.91
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE HCPNET-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HCPNET-BRW MAIN-WIN _STRUCTURED
  QUERY HCPNET-BRW NO-LOCK DISPLAY
      B-MEDNWRK.NetCode COLUMN-LABEL "Network Code" FORMAT "X(20)":U
            WIDTH 25
      B-CODES.Eng_Full COLUMN-LABEL " Network Description" FORMAT "X(80)":U
            WIDTH 68.6
      B-MEDNWRK.EffectiveDate COLUMN-LABEL " Effective" FORMAT "99/99/9999":U
            WIDTH 11.8
      B-MEDNWRK.StatusCode COLUMN-LABEL "St" FORMAT "X(1)":U WIDTH 3
      B-MEDNWRK.StatusDate FORMAT "99/99/9999":U WIDTH 12.6 COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 128.6 BY 5.86
         FONT 4 EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CODES.Code COLUMN-LABEL " Network Code" FORMAT "X(20)":U
            WIDTH 25 COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CODES.Eng_Full COLUMN-LABEL " Network  Description" FORMAT "X(83)":U
            WIDTH 98.2 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 128.6 BY 5.29
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     CODES.Code AT ROW 1.29 COL 17.8 COLON-ALIGNED HELP
          "Enter Exclusion Code" DEBLANK  AUTO-RETURN 
          LABEL "Code" FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
          BGCOLOR 15 FGCOLOR 4 
     CODES.Eng_Full AT ROW 2.33 COL 17.8 COLON-ALIGNED HELP
          "Exclusion Description" DEBLANK  AUTO-RETURN 
          LABEL "Description" FORMAT "X(70)"
          VIEW-AS FILL-IN 
          SIZE 104.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 17.95 COL 2.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.95 COL 18.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.95 COL 54.4
     BN_Prev_Main AT ROW 17.95 COL 60
     BN_Next_Main AT ROW 17.95 COL 65.6
     BN_Last_Main AT ROW 17.95 COL 71.2
     B_HELP_MAIN AT ROW 17.95 COL 77.8 HELP
          "Help"
     RECT-1 AT ROW 17.81 COL 1.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.4 BY 22.81
         FONT 8
         TITLE "Medical Network Record":L.

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.76 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.76 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.76 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.48 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 28 ROW 3.1
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.43 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.43 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.43 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.43 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.43 COL 107.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.43 COL 113 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 118.6 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 124.2 HELP
          "Exit this Process"
     B_AddMembers AT ROW 1.48 COL 28.8 HELP
          "Add HCP Network Members"
     ORDER-FILL AT ROW 1.57 COL 97.2 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 3.1 COL 2.4 HELP
          "Select Medical Network"
     HCP-BRW AT ROW 8.48 COL 2.6 HELP
          "Network Members"
     cNotes AT ROW 14.48 COL 44.2 NO-LABEL
     HCPNET-BRW AT ROW 17.24 COL 2.6 HELP
          "Networks of Selected HCP"
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131.4 BY 22.81
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-CODES B "?" ? ims CODES
      TABLE: B-MEDNWRK B "?" ? ims MEDNWRK
      TABLE: C-MEDNWRK B "?" ? ims MEDNWRK
      TABLE: D-MEDNWRK B "?" ? ims MEDNWRK
      TABLE: T-XCODES T "?" NO-UNDO ims CODES
      ADDITIONAL-FIELDS:
          FIELD Gender AS CHAR
          FIELD WaitingPeriod AS INT
          FIELD FromAge AS INT
          FIELD ToAge AS INT
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Medical Networks"
         COLUMN             = 4
         ROW                = 3.05
         HEIGHT             = 22.81
         WIDTH              = 131.4
         MAX-HEIGHT         = 23.48
         MAX-WIDTH          = 134.8
         VIRTUAL-HEIGHT     = 23.48
         VIRTUAL-WIDTH      = 134.8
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
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* BROWSE-TAB HCP-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB HCPNET-BRW cNotes MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GENEXCL-MAIN".

ASSIGN 
       cNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GENEXCL-FORM".

/* SETTINGS FOR FILL-IN CODES.Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
/* SETTINGS FOR FILL-IN CODES.Eng_Full IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT EXP-HELP                                      */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HCP-BRW
/* Query rebuild information for BROWSE HCP-BRW
     _TblList          = "ims.MEDNWRK,ims.HOSPITAL OF ims.MEDNWRK,ims.PERSONS OF ims.MEDNWRK"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "ims.MEDNWRK.NetCode = """""
     _FldNameList[1]   > ims.MEDNWRK.PIN
"MEDNWRK.PIN" "HCP PIN" ? "integer" ? ? 8 ? ? ? no ? no no "11" yes no no "U" "" ""
     _FldNameList[2]   > ims.MEDNWRK.EffectiveDate
"MEDNWRK.EffectiveDate" " Effective" ? "date" ? ? ? ? ? ? yes ? no no "13" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"ENTRY(INDEX(""1234DVZ"",HOSPITAL.HCP-Type) + 1, ""Hospital,MD,"")" "Type" "X(15)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF INDEX(""MF"",PERSONS.Gender) > 0 THEN (PERSONS.FirstName +  "" ""  + PERSONS.Family) ELSE (PERSONS.FirstName))" " HCP Name" "X(78)" ? ? ? ? ? ? ? no ? no no "66" yes no no "U" "" ""
     _FldNameList[5]   > ims.MEDNWRK.StatusCode
"MEDNWRK.StatusCode" "St" ? "character" ? ? ? ? ? ? no ? no no "3" yes no no "U" "" ""
     _FldNameList[6]   > ims.MEDNWRK.StatusDate
"MEDNWRK.StatusDate" ? ? "date" ? ? ? ? ? ? no ? no no "12.2" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE HCP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HCPNET-BRW
/* Query rebuild information for BROWSE HCPNET-BRW
     _TblList          = "B-MEDNWRK,B-CODES WHERE B-MEDNWRK ..."
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "B-MEDNWRK.PIN = MEDNWRK.PIN"
     _JoinCode[2]      = "B-CODES.Tbl_Name = LC_Table
  AND B-CODES.Code = B-MEDNWRK.NetCode"
     _FldNameList[1]   > Temp-Tables.B-MEDNWRK.NetCode
"B-MEDNWRK.NetCode" "Network Code" ? "character" ? ? ? ? ? ? no ? no no "25" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.B-CODES.Eng_Full
"B-CODES.Eng_Full" " Network Description" "X(80)" "character" ? ? ? ? ? ? no ? no no "68.6" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.B-MEDNWRK.EffectiveDate
"B-MEDNWRK.EffectiveDate" " Effective" ? "date" ? ? ? ? ? ? no ? no no "11.8" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.B-MEDNWRK.StatusCode
"B-MEDNWRK.StatusCode" "St" ? "character" ? ? ? ? ? ? no ? no no "3" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.B-MEDNWRK.StatusDate
"B-MEDNWRK.StatusDate" ? ? "date" ? ? 8 ? ? ? no ? no no "12.6" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE HCPNET-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = LC_Table"
     _FldNameList[1]   > ims.CODES.Code
"CODES.Code" " Network Code" ? "character" ? 4 4 ? ? ? no ? no no "25" yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" " Network  Description" "X(83)" "character" ? ? 4 ? ? ? no ? no no "98.2" yes no no "U" "" ""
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Medical Network Record */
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


&Scoped-define SELF-NAME B_AddMembers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_AddMembers MAIN-WIN
ON CHOOSE OF B_AddMembers IN FRAME MAIN-FRAME /* Add Members... */
DO:
   RUN AddHCP.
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
   IF LC_Focus = "C" THEN DO:
      LL_Edit = YES.
      APPLY "ENTRY" TO HCP-BRW.
   END.
   ELSE DO:
      {incl\TM-Edit.i}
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
   IF LC_Action = "View" THEN DO:      
      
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
  /* RUN reports\R-1Table.p ("_MED-EXCLUSIONS", "MEDICAL EXCLUSIONS LIST"). */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cNotes MAIN-WIN
ON LEAVE OF cNotes IN FRAME MAIN-FRAME
DO:
   IF (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") OR GL_Develop THEN DO:
      ASSIGN cNotes.
      FIND C-MEDNWRK WHERE RECID(C-MEDNWRK) = RECID(MEDNWRK) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE C-MEDNWRK THEN DO:
         ASSIGN C-MEDNWRK.StatusNotes = cNotes.
         FIND C-MEDNWRK WHERE RECID(C-MEDNWRK) = RECID(MEDNWRK) NO-LOCK NO-ERROR.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code MAIN-WIN
ON LEAVE OF CODES.Code IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.Tbl_Name = LC_Table AND MAIN-BUFFER.Code = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   &UNDEFINE  MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Eng_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Full MAIN-WIN
ON ENTRY OF CODES.Eng_Full IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   IF LC_Action = "Edit" THEN DO:
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HCP-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME HCP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HCP-BRW MAIN-WIN
ON ENTRY OF HCP-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete B_Open WITH FRAME MAIN-FRAME.
   LC_Focus = "C".
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HCP-BRW MAIN-WIN
ON VALUE-CHANGED OF HCP-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE MEDNWRK THEN DO:
      RUN OpenHCPNet.
      ASSIGN cNotes = MEDNWRK.StatusNotes
             cNotes:READ-ONLY = NOT LL_Edit
             MEDNWRK.EffectiveDate:READ-ONLY IN BROWSE HCP-BRW = NOT LL_Edit.
      DISPLAY cNotes HCPNET-BRW WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE HCPNET-BRW cNotes IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HCPNET-BRW
&Scoped-define SELF-NAME HCPNET-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HCPNET-BRW MAIN-WIN
ON ENTRY OF HCPNET-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete B_Edit B_Open WITH FRAME MAIN-FRAME.
   LC_Focus = "D".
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
   HIDE HCPNET-BRW cNotes IN FRAME MAIN-FRAME.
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
   IF AVAILABLE CODES THEN DO:
      ASSIGN B_Reports:SENSITIVE = (ENTRY(1,B_Reports:PRIVATE-DATA) = "1") OR GL_Develop
             B_AddMembers:SENSITIVE = (ENTRY(1,B_AddMembers:PRIVATE-DATA) = "1") OR GL_Develop.
      RUN ShowRelated.
   END.
   ELSE DO:
       ASSIGN B_Reports:SENSITIVE = NO
              B_AddMembers:SENSITIVE = NO.
      HIDE HCP-BRW IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HCP-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN LC_Table = "_MED-NETWORKS".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library */
{incl\TM-IPLib.i}                   /* PARENT-CHILD Library */

{insur\misc\MedNetworks.msc}                     /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddHCP MAIN-WIN 
PROCEDURE AddHCP :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iEntry AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR nNbrAdded AS INT NO-UNDO.
DEF VAR rRecID AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    LC_Work = "".
    RUN HELP\HCP-Sel.w (NO, INPUT-OUTPUT LC_Work).
    IF LC_Work = "" THEN RETURN "ERROR".
    ASSIGN rRecid = ? 
           LI_Work = NUM-ENTRIES(LC_Work)
           nNbrAdded = 0.
    DO i = 1 TO LI_Work:
       iEntry = INTEGER(ENTRY(i, LC_Work)) NO-ERROR.
       IF ERROR-STATUS:ERROR THEN NEXT.
       FIND D-MEDNWRK WHERE D-MEDNWRK.NetCode = CODES.CODE
                        AND D-MEDNWRK.PIN = iEntry NO-LOCK NO-ERROR.
       IF NOT AVAILABLE D-MEDNWRK THEN DO:
          FIND HOSPITAL WHERE HOSPITAL.PIN = iEntry NO-LOCK NO-ERROR.
          IF AVAILABLE HOSPITAL THEN DO:
          END.
          ASSIGN nNbrAdded = nNbrAdded + 1.
          CREATE D-MEDNWRK.
          ASSIGN D-MEDNWRK.NetCode = CODES.CODE
                 D-MEDNWRK.PIN = iEntry
                 D-MEDNWRK.EffectiveDate = TODAY.
          IF rRecID = ? THEN rRecID = RECID(D-MEDNWRK).
       END.
    END.
    IF nNbrAdded > 0 THEN DO:
       RUN ShowRelated.
       IF rRecID <> ? THEN DO:
          REPOSITION HCP-BRW TO RECID rRecID NO-ERROR.
       END.
    END.
    APPLY "ENTRY" TO HCP-BRW.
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
  DISPLAY cNotes 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         B_AddMembers MAIN-BRW HCP-BRW cNotes HCPNET-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code CODES.Eng_Full 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE CODES.Code CODES.Eng_Full B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenHCPNet MAIN-WIN 
PROCEDURE OpenHCPNet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Edit = NO
          cNotes:READ-ONLY = NOT LL_Edit
          MEDNWRK.EffectiveDate:READ-ONLY IN BROWSE HCP-BRW = NOT LL_Edit.
   OPEN QUERY HCPNET-BRW
          FOR EACH B-MEDNWRK WHERE B-MEDNWRK.PIN = MEDNWRK.PIN NO-LOCK,
              EACH B-CODES WHERE B-CODES.Tbl_Name = LC_Table
                             AND B-CODES.Code = B-MEDNWRK.NetCode NO-LOCK.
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

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowRelated MAIN-WIN 
PROCEDURE ShowRelated :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY HCP-BRW
          FOR EACH MEDNWRK WHERE MEDNWRK.NetCode = CODES.CODE NO-LOCK,
              EACH HOSPITAL WHERE HOSPITAL.PIN = MEDNWRK.PIN NO-LOCK,
              EACH PERSONS WHERE PERSONS.PIN = MEDNWRK.PIN NO-LOCK.
END.
RETURN "".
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

