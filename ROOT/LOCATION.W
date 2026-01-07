&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  root\location.w
      PURPOSE:  System Users Maintenance
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE DIR              dev\<username>\

&SCOPED-DEFINE MODULE           LOCATION

&SCOPED-DEFINE MAIN-TABLE       LOCATION
&SCOPED-DEFINE MAIN-KEY         LOCATION.Loc_Code
&SCOPED-DEFINE MAIN-LOG         LOCATION.Loc_Code
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LOCATION.Loc_Type LC_Caza LC_Mouhafazat LC_Zone LOCATION.PlotZone
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          LOCATION.Latin_Name
&SCOPED-DEFINE M-DEL-MSG        "Location: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
/* &SCOPED-DEFINE BUTTONS-2     */
/* &SCOPED-DEFINE BUT2-LIST     */

/*&SCOPED-DEFINE MAIN-VALIDATE      */
&SCOPED-DEFINE MANDATORY-LIST   LOCATION.Latin_Name LOCATION.Arabic_Name
/* &SCOPED-DEFINE CALCULATOR-LIST   */
/* &SCOPED-DEFINE CALENDAR-LIST     */
/* &SCOPED-DEFINE CAPS-LIST         */
&SCOPED-DEFINE RETURN-LIST      LOCATION.EQRisk, LOCATION.WarRisk


/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */
{incl\GetProg.i}

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_Program  AS CHAR NO-UNDO.
DEF VAR LI_LEN      AS INT             NO-UNDO.
DEF VAR LC_FILTER   AS CHAR INIT "$C*" NO-UNDO.
DEF VAR ADR-RECID   AS RECID           NO-UNDO.
DEF VAR LR_RiskRecID AS RECID          NO-UNDO.
DEF VAR cRiskString AS CHAR            NO-UNDO.
DEF VAR cClassCode  AS CHAR            NO-UNDO.
DEF VAR LC_Location AS CHAR NO-UNDO.
DEF VAR cHostCountry AS CHAR NO-UNDO.

DEF STREAM X-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ADR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ADDRESS LOCATION POLSMA POLCOM

/* Definitions for BROWSE ADR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ADR-BRW ADDRESS.PIN ADDRESS.Adr_Seq ~
IF (SUBSTR(ADDRESS.Loc_Code,1,1) = "0") THEN (String(ADDRESS.Loc_Code,"XXXX-XXXX")) ELSE (String(ADDRESS.Loc_Code,"XXXXX-XXX")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ADR-BRW 
&Scoped-define QUERY-STRING-ADR-BRW FOR EACH ADDRESS ~
      WHERE ADDRESS.Loc_Code = LOCATION.Loc_Code NO-LOCK
&Scoped-define OPEN-QUERY-ADR-BRW OPEN QUERY ADR-BRW FOR EACH ADDRESS ~
      WHERE ADDRESS.Loc_Code = LOCATION.Loc_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ADR-BRW ADDRESS
&Scoped-define FIRST-TABLE-IN-QUERY-ADR-BRW ADDRESS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(IF (LENGTH(TRIM(LOCATION.Loc_Code)) > 3) THEN (IF SUBSTR(LOCATION.Loc_Code,1,1) = "0" THEN STRING(LOCATION.Loc_Code,"XXXX-XXX") ELSE STRING(LOCATION.Loc_Code,"XXXXX-XX")) ELSE (LOCATION.Loc_Code)) ~
(FILL (" ",LENGTH(TRIM(LOCATION.Loc_Code))) + LOCATION.Latin_Name) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH LOCATION NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH LOCATION NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW LOCATION
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW LOCATION


/* Definitions for BROWSE RSK-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-RSK-BRW ~
Trim(POLCOM.Product) + "/" + Trim(String(POLCOM.Policy_No)) POLSMA.SMA_No ~
POLSMA.PlotNo ~
(if POLSMA.PlotZone = 0 THEN "" ELSE string(POLSMA.PlotZone,"9999")) ~
if length(POLSMA.Loc_Code) < 6 THEN POLSMA.Loc_Code ELSE String(POLSMA.Loc_Code,"XXXXX-XX") ~
(IF POLCOM.Rec_Type = "0" THEN "Prop." ELSE (IF POLCOM.Expiry < TODAY THEN " Exp." ELSE "")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RSK-BRW 
&Scoped-define QUERY-STRING-RSK-BRW FOR EACH POLSMA ~
      WHERE POLSMA.WordIndex CONTAINS "C$FAP" NO-LOCK, ~
      EACH POLCOM OF POLSMA NO-LOCK
&Scoped-define OPEN-QUERY-RSK-BRW OPEN QUERY RSK-BRW FOR EACH POLSMA ~
      WHERE POLSMA.WordIndex CONTAINS "C$FAP" NO-LOCK, ~
      EACH POLCOM OF POLSMA NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RSK-BRW POLSMA POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-RSK-BRW POLSMA
&Scoped-define SECOND-TABLE-IN-QUERY-RSK-BRW POLCOM


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS LOCATION.Loc_Type LOCATION.EQRisk ~
LOCATION.WarRisk 
&Scoped-define ENABLED-TABLES LOCATION
&Scoped-define FIRST-ENABLED-TABLE LOCATION
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_Search ~
B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW LI_Show ADR-BRW LC_Address ~
cLocation 
&Scoped-Define DISPLAYED-FIELDS LOCATION.Loc_Type LOCATION.EQRisk ~
LOCATION.WarRisk LOCATION.Arabic_Name 
&Scoped-define DISPLAYED-TABLES LOCATION
&Scoped-define FIRST-DISPLAYED-TABLE LOCATION
&Scoped-Define DISPLAYED-OBJECTS LI_Show LC_Address cLocation LC_LocHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL LOCATION.Loc_Type LOCATION.EQRisk ~
LOCATION.WarRisk LOCATION.Arabic_Name 
&Scoped-define List-2 LOCATION.Latin_Name LOCATION.Arabic_Name ~
LOCATION.PlotArea LOCATION.EQRisk LOCATION.WarRisk 
&Scoped-define List-6 LL_FindRisk LL_UnknownPlot cPlotNo ~
LL_DisregardLocation iPlotZone cAddress cPolType Bn_FindRisk 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-ADR-BRW 
       MENU-ITEM m_ChangeLocation LABEL "Change &Location"
       MENU-ITEM m_EditAddress  LABEL "&Edit Address" 
       RULE
       MENU-ITEM m_UnknownAdress LABEL "Set to &Unknown"
       RULE
       MENU-ITEM m_Goto         LABEL "&Go to Location".

DEFINE MENU POPUP-MENU-RSK-BRW 
       MENU-ITEM m_Find_Plot_No_Risks_without_ LABEL "Find Plot No Risks without Zone"
       MENU-ITEM m_Find_Plot_No_Risks LABEL "Find Plot No Risks with Zone"
       MENU-ITEM m_Back_to_Previous_Risk LABEL "Back to Previous Risk"
       RULE
       MENU-ITEM m_Go_to_Location LABEL "Go to Location"
       RULE
       MENU-ITEM m_Open_Policy  LABEL "Open Policy"   
       RULE
       MENU-ITEM m_Edit_Risk_Address LABEL "Edit Risk Address".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Count 
     LABEL "Count Addresses..." 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_FindRisk 
     LABEL "Find Risk" 
     SIZE 14.6 BY 1.14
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

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save Persons":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Persons".

DEFINE BUTTON B_Search 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U
     LABEL "Search":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Find Location".

DEFINE VARIABLE cAddress AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 42.2 BY 2.29
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Address AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 75 BY 5.57 TOOLTIP "Address Details"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE cLocation AS CHARACTER FORMAT "X(7)":U 
     LABEL "Go to" 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cPlotNo AS CHARACTER FORMAT "X(80)":U 
     LABEL "Plot no" 
     VIEW-AS FILL-IN 
     SIZE 46 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cRiskCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Looking for" 
      VIEW-AS TEXT 
     SIZE 51.8 BY .62
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE iAdded AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "#" 
      VIEW-AS TEXT 
     SIZE 12.6 BY .62 TOOLTIP "#Records"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iPlotZone AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Zone" 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_LocHdr AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 75 BY .62 TOOLTIP "Addresses located at"
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 4.4 BY 1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE cPolType AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Proposals", "0",
"Policies", "1",
"B o t h", "B"
     SIZE 13.2 BY 2.19
     FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Show AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&None", 1,
"&Addresses", 2,
"&Insured Sites", 3
     SIZE 16.4 BY 2.81 TOOLTIP "Select Option"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-139
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.6 BY 3.81.

DEFINE RECTANGLE RECT-140
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 3.81.

DEFINE RECTANGLE RECT-141
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19 BY 3.71.

DEFINE RECTANGLE RECT-142
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.4 BY 3.71.

DEFINE RECTANGLE Rect-By
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 75 BY 2.86.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 142.4 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE LL_DisregardLocation AS LOGICAL INITIAL no 
     LABEL "Disregard Location" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .62 TOOLTIP "Activate to Disregard Location while Finding Risk"
     FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FindRisk AS LOGICAL INITIAL no 
     LABEL "Find Risk where..." 
     VIEW-AS TOGGLE-BOX
     SIZE 21.4 BY .62 TOOLTIP "Activate to Find Risk based on Criteria"
     FONT 4 NO-UNDO.

DEFINE VARIABLE LL_UnknownPlot AS LOGICAL INITIAL no 
     LABEL "with Unknown Plot no" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .62 TOOLTIP "Activate to Get Risks w/o Plot#"
     FONT 4 NO-UNDO.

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

DEFINE VARIABLE LC_Caza AS CHARACTER FORMAT "X(40)":U 
     LABEL "Caza" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Mouhafazat AS CHARACTER FORMAT "X(40)":U 
     LABEL "Mouhafazat" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Zone AS CHARACTER FORMAT "X(40)":U 
     LABEL "Zone" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.6 BY 1.81.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 112 BY 5.1.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 112 BY 3.62.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 112 BY 3.81.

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
DEFINE QUERY ADR-BRW FOR 
      ADDRESS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      LOCATION SCROLLING.

DEFINE QUERY RSK-BRW FOR 
      POLSMA, 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ADR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ADR-BRW MAIN-WIN _STRUCTURED
  QUERY ADR-BRW NO-LOCK DISPLAY
      ADDRESS.PIN COLUMN-LABEL "Person PIN" FORMAT ">>>>>>>9":U
      ADDRESS.Adr_Seq COLUMN-LABEL "No." FORMAT ">9":U
      IF (SUBSTR(ADDRESS.Loc_Code,1,1) = "0") THEN (String(ADDRESS.Loc_Code,"XXXX-XXXX")) ELSE (String(ADDRESS.Loc_Code,"XXXXX-XXX")) COLUMN-LABEL "Location Code" FORMAT " X(9)":U
            COLUMN-FGCOLOR 1
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 34.4 BY 6.67
         BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (IF (LENGTH(TRIM(LOCATION.Loc_Code)) > 3) THEN (IF SUBSTR(LOCATION.Loc_Code,1,1) = "0" THEN STRING(LOCATION.Loc_Code,"XXXX-XXX") ELSE STRING(LOCATION.Loc_Code,"XXXXX-XX")) ELSE (LOCATION.Loc_Code)) COLUMN-LABEL "Location" FORMAT "X(11)":U
            WIDTH 11.8 COLUMN-FGCOLOR 4
      (FILL (" ",LENGTH(TRIM(LOCATION.Loc_Code))) + LOCATION.Latin_Name) COLUMN-LABEL "Latin Name" FORMAT "X(50)":U
            WIDTH 49.6 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 66.6 BY 13.86
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .67 EXPANDABLE.

DEFINE BROWSE RSK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RSK-BRW MAIN-WIN _STRUCTURED
  QUERY RSK-BRW NO-LOCK DISPLAY
      Trim(POLCOM.Product) + "/" + Trim(String(POLCOM.Policy_No)) COLUMN-LABEL " Policy no" FORMAT "X(16)":U
      POLSMA.SMA_No COLUMN-LABEL "SMA#" FORMAT ">>>9":U
      POLSMA.PlotNo COLUMN-LABEL " Plot No" FORMAT "X(20)":U
      (if POLSMA.PlotZone = 0 THEN "" ELSE string(POLSMA.PlotZone,"9999")) COLUMN-LABEL "Zone" FORMAT "XXXX":U
      if length(POLSMA.Loc_Code) < 6 THEN POLSMA.Loc_Code ELSE String(POLSMA.Loc_Code,"XXXXX-XX") COLUMN-LABEL "Location" FORMAT "X(10)":U
      (IF POLCOM.Rec_Type = "0" THEN "Prop." ELSE (IF POLCOM.Expiry < TODAY THEN " Exp." ELSE "")) COLUMN-LABEL " Notes" FORMAT "X(8)":U
            WIDTH 8.8 COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 75 BY 6.67
         FGCOLOR 1 FONT 4 EXPANDABLE TOOLTIP "Insured Sites".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LOCATION.Loc_Code AT ROW 1.48 COL 14.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Code" FORMAT "XXXXX-XX"
          VIEW-AS FILL-IN 
          SIZE 17 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LOCATION.Loc_Type AT ROW 1.48 COL 80.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Mouhafazat", "1":U,
"Caza", "2":U,
"Zone", "3":U,
"Location", "4":U
          SIZE 15.4 BY 4.52 TOOLTIP "Location type"
          FGCOLOR 1 FONT 4
     LC_Mouhafazat AT ROW 2.76 COL 14.8 COLON-ALIGNED
     LC_Caza AT ROW 3.86 COL 14.8 COLON-ALIGNED
     LC_Zone AT ROW 4.95 COL 14.8 COLON-ALIGNED
     LOCATION.Latin_Name AT ROW 7.24 COL 14.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 70 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LOCATION.Arabic_Name AT ROW 8.33 COL 14.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 70 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LOCATION.PlotArea AT ROW 9.43 COL 14.8 COLON-ALIGNED
          LABEL "Plot Area"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LOCATION.PlotZone AT ROW 9.43 COL 76 COLON-ALIGNED
          LABEL "Plot zone" FORMAT "9999"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LOCATION.EQRisk AT ROW 11.81 COL 17.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "0":U,
"Moderate", "1":U,
"Excessive", "2":U
          SIZE 14 BY 2.76 TOOLTIP "Location Exposure to Earthquakes"
          FGCOLOR 1 FONT 4
     LOCATION.WarRisk AT ROW 11.81 COL 57.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "0":U,
"Moderate", "1":U,
"Excessive", "2":U
          SIZE 14 BY 2.76 TOOLTIP "Location Exposure to Wars"
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 20.48 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 20.48 COL 20.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 20.48 COL 43.8
     BN_Prev_Main AT ROW 20.48 COL 49.4
     BN_Next_Main AT ROW 20.48 COL 55
     BN_Last_Main AT ROW 20.48 COL 60.6
     B_HELP_MAIN AT ROW 20.48 COL 67.2 HELP
          "Help"
     RECT-17 AT ROW 1.19 COL 1.6
     RECT-8 AT ROW 6.95 COL 1.6
     RECT-18 AT ROW 11.38 COL 1.6
     RECT-1 AT ROW 20.24 COL 1.8
     "Earthquake:" VIEW-AS TEXT
          SIZE 12.8 BY .71 AT ROW 11.81 COL 3.6
     "War:" VIEW-AS TEXT
          SIZE 4.8 BY .71 AT ROW 11.81 COL 52.6
     " Exposure" VIEW-AS TEXT
          SIZE 14.2 BY .81 AT ROW 10.91 COL 3.6
          FGCOLOR 4 FONT 23
     " Location" VIEW-AS TEXT
          SIZE 13.2 BY .86 AT ROW 6.52 COL 3.6
          FGCOLOR 4 FONT 23
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126.2 BY 22.24
         FONT 8
         TITLE "Location":L.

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
         AT COL 30.4 ROW 3.69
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
     B_Search AT ROW 1.43 COL 26.8 HELP
          "Find Location"
     B_Save AT ROW 1.43 COL 92.8 HELP
          "Save Persons"
     B_ORDER AT ROW 1.43 COL 121.2 HELP
          "Set Display Order"
     B_Reports AT ROW 1.43 COL 126.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.43 COL 132.4 HELP
          "Help"
     Btn_Done AT ROW 1.43 COL 138 HELP
          "Exit this Process"
     Bn_Count AT ROW 1.48 COL 69.6 HELP
          "Count Records"
     ORDER-FILL AT ROW 1.57 COL 50.2 COLON-ALIGNED NO-LABEL
     LL_FindRisk AT ROW 3.24 COL 89.8
     MAIN-BRW AT ROW 3.52 COL 2.4 HELP
          "Select Location"
     LI_Show AT ROW 3.81 COL 71.4 HELP
          "Select Details to Show" NO-LABEL
     LL_UnknownPlot AT ROW 4 COL 93.6 HELP
          "Activate to Find Address without Location"
     cPlotNo AT ROW 4.71 COL 95.8 COLON-ALIGNED HELP
          "Enter Plot No" DEBLANK  AUTO-RETURN 
     LL_DisregardLocation AT ROW 5.91 COL 97.8 HELP
          "Activate to Find Address without Location"
     iPlotZone AT ROW 5.91 COL 134.6 COLON-ALIGNED HELP
          "Enter Plot Zone (if required)" DEBLANK  AUTO-RETURN 
     cAddress AT ROW 7.57 COL 86.4 HELP
          "Enter Address you're searching for" NO-LABEL
     cPolType AT ROW 7.62 COL 71.4 NO-LABEL
     Bn_FindRisk AT ROW 8.71 COL 129.2 HELP
          "Find Risk with entered Criteria"
     ADR-BRW AT ROW 10.76 COL 69.6 HELP
          "Addresses in Selected Location"
     RSK-BRW AT ROW 10.76 COL 69.6 HELP
          "List of Insured Sites"
     LC_Address AT ROW 17.62 COL 69.6 HELP
          "Address details" NO-LABEL
     cLocation AT ROW 18.57 COL 7.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LOCATION.Loc_Type AT ROW 18.76 COL 22.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Mouhafazat", "1":U,
"Caza", "2":U,
"Zone", "3":U,
"Location", "4":U
          SIZE 15.2 BY 3.43 TOOLTIP "Selected Location Type"
          FGCOLOR 0 FONT 4
     LOCATION.EQRisk AT ROW 19.05 COL 39.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "0":U,
"Moderate", "1":U,
"Excessive", "2":U
          SIZE 14 BY 3.1 TOOLTIP "Earthquake Exposure"
          FGCOLOR 4 FONT 4
     LOCATION.WarRisk AT ROW 19.05 COL 54.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "0":U,
"Moderate", "1":U,
"Excessive", "2":U
          SIZE 13.8 BY 3.1 TOOLTIP "War Exposure"
          FGCOLOR 4 FONT 4
     iAdded AT ROW 1.91 COL 99.2 COLON-ALIGNED
     LC_LocHdr AT ROW 10.05 COL 67.6 COLON-ALIGNED NO-LABEL
     LOCATION.Arabic_Name AT ROW 17.52 COL 7.4 COLON-ALIGNED FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 59.6 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     cRiskCode AT ROW 22.57 COL 15.2 COLON-ALIGNED
     Rect-By AT ROW 7.14 COL 69.6
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-141 AT ROW 3.52 COL 69.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 144.8 BY 22.24
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-139 AT ROW 18.57 COL 22
     RECT-140 AT ROW 18.57 COL 38.2
     RECT-142 AT ROW 3.52 COL 88.2
     " Show" VIEW-AS TEXT
          SIZE 6.8 BY .62 AT ROW 3.19 COL 70.6
          FONT 4
     " Consider" VIEW-AS TEXT
          SIZE 9.8 BY .67 AT ROW 6.86 COL 70.6
          FONT 4
     " Risk Address" VIEW-AS TEXT
          SIZE 13.8 BY .67 AT ROW 6.86 COL 89.8
          FONT 4
     " Earthquake" VIEW-AS TEXT
          SIZE 12.8 BY .71 AT ROW 18.29 COL 39.4
          FONT 4
     " War" VIEW-AS TEXT
          SIZE 5.6 BY .62 AT ROW 18.29 COL 55.4
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 144.8 BY 22.24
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
         TITLE              = "Geograhical Locations"
         COLUMN             = 5.4
         ROW                = 1.76
         HEIGHT             = 22.33
         WIDTH              = 145.6
         MAX-HEIGHT         = 22.33
         MAX-WIDTH          = 146.4
         VIRTUAL-HEIGHT     = 22.33
         VIRTUAL-WIDTH      = 146.4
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
/* BROWSE-TAB MAIN-BRW LL_FindRisk MAIN-FRAME */
/* BROWSE-TAB ADR-BRW Bn_FindRisk MAIN-FRAME */
/* BROWSE-TAB RSK-BRW ADR-BRW MAIN-FRAME */
ASSIGN 
       ADR-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
       ADR-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-ADR-BRW:HANDLE.

/* SETTINGS FOR FILL-IN LOCATION.Arabic_Name IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR BUTTON Bn_Count IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_FindRisk IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       Bn_FindRisk:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "LOCATION-MAIN".

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cAddress IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       cAddress:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPlotNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       cPlotNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET cPolType IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       cPolType:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cRiskCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cRiskCode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LOCATION.EQRisk IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN iAdded IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iAdded:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iPlotZone IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       iPlotZone:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LC_Address:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_LocHdr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_DisregardLocation IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LL_DisregardLocation:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_FindRisk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LL_FindRisk:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_UnknownPlot IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LL_UnknownPlot:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LOCATION.Loc_Type IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-139 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-140 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-141 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-142 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE Rect-By IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE RSK-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RSK-BRW:HIDDEN  IN FRAME MAIN-FRAME                = TRUE
       RSK-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-RSK-BRW:HANDLE.

/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LOCATION.WarRisk IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN LOCATION.Arabic_Name IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "LOCATION-FORM".

/* SETTINGS FOR RADIO-SET LOCATION.EQRisk IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LOCATION.Latin_Name IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Caza IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Mouhafazat IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Zone IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LOCATION.Loc_Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR RADIO-SET LOCATION.Loc_Type IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LOCATION.PlotArea IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN LOCATION.PlotZone IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LOCATION.WarRisk IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "ORDER-HELP".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ADR-BRW
/* Query rebuild information for BROWSE ADR-BRW
     _TblList          = "ims.ADDRESS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ADDRESS.Loc_Code = LOCATION.Loc_Code"
     _FldNameList[1]   > ims.ADDRESS.PIN
"ADDRESS.PIN" "Person PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.ADDRESS.Adr_Seq
"ADDRESS.Adr_Seq" "No." ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"IF (SUBSTR(ADDRESS.Loc_Code,1,1) = ""0"") THEN (String(ADDRESS.Loc_Code,""XXXX-XXXX"")) ELSE (String(ADDRESS.Loc_Code,""XXXXX-XXX""))" "Location Code" " X(9)" ? ? 1 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE ADR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.LOCATION"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"(IF (LENGTH(TRIM(LOCATION.Loc_Code)) > 3) THEN (IF SUBSTR(LOCATION.Loc_Code,1,1) = ""0"" THEN STRING(LOCATION.Loc_Code,""XXXX-XXX"") ELSE STRING(LOCATION.Loc_Code,""XXXXX-XX"")) ELSE (LOCATION.Loc_Code))" "Location" "X(11)" ? ? 4 ? ? ? ? no ? no no "11.8" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(FILL ("" "",LENGTH(TRIM(LOCATION.Loc_Code))) + LOCATION.Latin_Name)" "Latin Name" "X(50)" ? ? ? 4 ? ? ? no ? no no "49.6" yes no no "U" "" ""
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RSK-BRW
/* Query rebuild information for BROWSE RSK-BRW
     _TblList          = "ims.POLSMA,ims.POLCOM OF ims.POLSMA"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLSMA.WordIndex CONTAINS ""C$FAP"""
     _FldNameList[1]   > "_<CALC>"
"Trim(POLCOM.Product) + ""/"" + Trim(String(POLCOM.Policy_No))" " Policy no" "X(16)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLSMA.SMA_No
"POLSMA.SMA_No" "SMA#" ">>>9" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLSMA.PlotNo
"POLSMA.PlotNo" " Plot No" "X(20)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(if POLSMA.PlotZone = 0 THEN """" ELSE string(POLSMA.PlotZone,""9999""))" "Zone" "XXXX" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"if length(POLSMA.Loc_Code) < 6 THEN POLSMA.Loc_Code ELSE String(POLSMA.Loc_Code,""XXXXX-XX"")" "Location" "X(10)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"(IF POLCOM.Rec_Type = ""0"" THEN ""Prop."" ELSE (IF POLCOM.Expiry < TODAY THEN "" Exp."" ELSE """"))" " Notes" "X(8)" ? ? 12 ? ? ? ? no ? no no "8.8" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE RSK-BRW */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Location */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ADR-BRW
&Scoped-define SELF-NAME ADR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADR-BRW MAIN-WIN
ON ENTRY OF ADR-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADR-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF ADR-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE ADDRESS AND
      ADR-RECID <> ? THEN DO:
      ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
             FRAME MAIN-FRAME:VISIBLE   = no.
      RUN root\address.w(ADR-RECID, MAIN-WIN, yes).
      ASSIGN FRAME MAIN-FRAME:VISIBLE   = yes
             FRAME MAIN-FRAME:SENSITIVE = yes.
      APPLY "ENTRY" TO ADR-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ADR-BRW MAIN-WIN
ON VALUE-CHANGED OF ADR-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE ADDRESS THEN DO:
      RUN GetAddress.
      ENABLE B_Save WITH FRAME MAIN-FRAME.
      DISPLAY LC_Address
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE B_Save WITH FRAME MAIN-FRAME.
      HIDE LC_Address  IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Count
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Count MAIN-WIN
ON CHOOSE OF Bn_Count IN FRAME MAIN-FRAME /* Count Addresses... */
DO:
   RUN CountAddresses.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FindRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FindRisk MAIN-WIN
ON CHOOSE OF Bn_FindRisk IN FRAME MAIN-FRAME /* Find Risk */
DO:
   RUN FindRisk.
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
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save Persons */
DO:
   RUN SavePersons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Search MAIN-WIN
ON CHOOSE OF B_Search IN FRAME MAIN-FRAME /* Search */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
         LC_RETURN            = "".
  RUN help\Location.w(False, "", INPUT-OUTPUT LC_RETURN).
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO:
     FIND LOCATION WHERE LOCATION.Loc_Code = ENTRY(1,LC_RETURN) NO-LOCK NO-ERROR.
     ASSIGN MAIN-REC = RECID(LOCATION).
     REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
     APPLY "ENTRY" TO MAIN-BRW.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cAddress
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAddress MAIN-WIN
ON LEAVE OF cAddress IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cLocation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cLocation MAIN-WIN
ON LEAVE OF cLocation IN FRAME MAIN-FRAME /* Go to */
DO:
   ASSIGN cLocation.
   IF cLocation <> "" THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Loc_Code BEGINS cLocation NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         REPOSITION MAIN-BRW TO RECID RECID(MAIN-BUFFER) NO-ERROR.
         IF NOT ERROR-STATUS:ERROR THEN DO:
            APPLY "ENTRY" TO MAIN-BRW.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cPlotNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cPlotNo MAIN-WIN
ON LEAVE OF cPlotNo IN FRAME MAIN-FRAME /* Plot no */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cPolType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cPolType MAIN-WIN
ON VALUE-CHANGED OF cPolType IN FRAME MAIN-FRAME
DO:
   ASSIGN cPolType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LOCATION.EQRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LOCATION.EQRisk MAIN-WIN
ON VALUE-CHANGED OF LOCATION.EQRisk IN FRAME MAIN-FRAME /* Earthquake */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPlotZone
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPlotZone MAIN-WIN
ON LEAVE OF iPlotZone IN FRAME MAIN-FRAME /* Zone */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LOCATION.Latin_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LOCATION.Latin_Name MAIN-WIN
ON ENTRY OF LOCATION.Latin_Name IN FRAME MAIN-UPDATE-FRAME /* Latin */
DO:
   ASSIGN LI_Work = LENGTH(TRIM(LOCATION.Loc_Code))
          LC_Work = SUBSTR(LOCATION.Loc_Code,1,1).
   IF LC_WORK = "0" OR
      LI_Work < 7 THEN
      ASSIGN LOCATION.PlotArea = 0
             LOCATION.PlotArea:SCREEN-VALUE = ""
             LOCATION.PlotArea:SENSITIVE    = no
             LOCATION.PlotZone              = 0.
   ELSE DO:
      ASSIGN LOCATION.PlotArea:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LI_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Show MAIN-WIN
ON VALUE-CHANGED OF LI_Show IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 3 THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_LocHdr:TOOLTIP = "Insured Sites Located at"
             Bn_Count:LABEL = "Count Risks...".
      DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
      ENABLE Bn_Count LL_FindRisk 
             cPlotNo   WHEN LL_FindRisk
             iPlotZone WHEN LL_FindRisk
             cAddress  WHEN LL_FindRisk
             LL_DisregardLocation WHEN LL_FindRisk
             LL_UnknownPlot WHEN LL_FindRisk
             Bn_FindRisk WHEN LL_FindRisk
        WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE {&LIST-6} IN FRAME MAIN-FRAME.
      IF {&SELF-NAME} = 2 THEN DO:
         ASSIGN LC_LocHdr:TOOLTIP = "Addresses Located at"
                Bn_Count:LABEL = "Count Addresses...".
         ENABLE Bn_Count WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         DISABLE Bn_Count WITH FRAME MAIN-FRAME.
      END.
   END.
   IF AVAILABLE LOCATION THEN DO:
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_DisregardLocation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_DisregardLocation MAIN-WIN
ON VALUE-CHANGED OF LL_DisregardLocation IN FRAME MAIN-FRAME /* Disregard Location */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FindRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FindRisk MAIN-WIN
ON VALUE-CHANGED OF LL_FindRisk IN FRAME MAIN-FRAME /* Find Risk where... */
DO:
   ASSIGN LL_FindRisk
          cPlotNo:SENSITIVE = LL_FindRisk
          iPlotZone:SENSITIVE = LL_FindRisk
          cAddress:SENSITIVE = LL_FindRisk
          LL_DisregardLocation:SENSITIVE = LL_FindRisk
          LL_UnknownPlot:SENSITIVE = LL_FindRisk
          cPolType:SENSITIVE = LL_FindRisk
          Bn_FindRisk:SENSITIVE = LL_FindRisk.
   IF NOT LL_FindRisk THEN DO:
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UnknownPlot
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UnknownPlot MAIN-WIN
ON VALUE-CHANGED OF LL_UnknownPlot IN FRAME MAIN-FRAME /* with Unknown Plot no */
DO:
   ASSIGN {&SELF-NAME}.
   IF LL_UnknownPlot THEN DO:
      ASSIGN cPlotNo = ""
             cPlotNo:SCREEN-VALUE = "".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LOCATION.Loc_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LOCATION.Loc_Code MAIN-WIN
ON LEAVE OF LOCATION.Loc_Code IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE     MAIN-BUFFER.Loc_Code = REPLACE({&SELF-NAME}:SCREEN-VALUE, "-", "")
   {incl\TM-MUniq.i}
   {incl\NotEmpty.i}.
   
   RUN PRE-MAIN-DISPLAY.
   ASSIGN LOCATION.Loc_Type = IF LI_LEN > 3 THEN "4" ELSE STRING(LI_LEN,"9").
   DISPLAY LOCATION.Loc_Type
           LC_Mouhafazat
           LC_Caza
           LC_Zone
      WITH FRAME MAIN-UPDATE-FRAME.
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LOCATION.Loc_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LOCATION.Loc_Type MAIN-WIN
ON VALUE-CHANGED OF LOCATION.Loc_Type IN FRAME MAIN-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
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
   DISABLE B_Save WITH FRAME MAIN-FRAME.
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
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Back_to_Previous_Risk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Back_to_Previous_Risk MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Back_to_Previous_Risk /* Back to Previous Risk */
DO:
   IF LR_RiskRecID <> ? THEN DO WITH FRAME MAIN-FRAME:
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
      REPOSITION RSK-BRW TO RECID LR_RiskRecID NO-ERROR.
      IF NOT ERROR-STATUS:ERROR THEN
         APPLY "VALUE-CHANGED" TO RSK-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ChangeLocation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ChangeLocation MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ChangeLocation /* Change Location */
DO:
   DEF VAR LC_Addr  AS CHAR   NO-UNDO.
   DEF VAR LR_RECID AS RECID  NO-UNDO.
   
   IF AVAILABLE ADDRESS THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LR_RECID = RECID(ADDRESS)
             MAIN-WIN:SENSITIVE = no.
      ASSIGN LC_Addr = ADDRESS.Adr_Line1 + chr(13) + chr(10) +
                       ADDRESS.Adr_Line2 + chr(13) + chr(10) +
                       ADDRESS.Adr_Line3
             LC_Work = "".
      
      RUN help\Location.w(False, LC_Addr, INPUT-OUTPUT LC_WORK).
      
      ASSIGN MAIN-WIN:SENSITIVE = yes.

      IF LC_WORK <> "" THEN DO:
         LC_WORK = ENTRY(1,LC_WORK).
         FIND ADDRESS WHERE RECID(ADDRESS) = LR_RECID 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE ADDRESS THEN DO:
            MESSAGE "Address currently Locked by another user" SKIP
                    "Please, try sometimes later"
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN.
         END.
         ASSIGN ADDRESS.Loc_Code = LC_Work.
         FIND ADDRESS WHERE RECID(ADDRESS) = LR_RECID NO-LOCK NO-ERROR.
      END.
   END.
   ASSIGN LL_WORK = ADR-BRW:REFRESH().
   APPLY "ENTRY" TO ADR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_EditAddress
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_EditAddress MAIN-WIN
ON CHOOSE OF MENU-ITEM m_EditAddress /* Edit Address */
DO:
   DO WITH FRAME MAIN-FRAME:
      APPLY "LEFT-MOUSE-DBLCLICK" TO ADR-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Edit_Risk_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Edit_Risk_Address MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Edit_Risk_Address /* Edit Risk Address */
DO:
   DO WITH FRAME MAIN-FRAME:
      APPLY "LEFT-MOUSE-DBLCLICK" TO RSK-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Find_Plot_No_Risks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Find_Plot_No_Risks MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Find_Plot_No_Risks /* Find Plot No Risks with Zone */
DO:
   IF AVAILABLE POLSMA AND
      POLSMA.PlotNo <> "" THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LR_RiskRecID = RECID(POLSMA)
             cPlotNo = POLSMA.PlotNo
             LL_FindRisk = yes
             LL_UnknownPlot = no
             LL_DisregardLocation = no
             iPlotZone = POLSMA.PlotZone
             cPolType = "B"
             cAddress = "".
      DISPLAY {&LIST-6} LL_FindRisk WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LL_FindRisk.
      IF NUM-ENTRIES(POLSMA.PlotNo, " ") = 1 AND
         INDEX(POLSMA.PlotNo, "/") = 0 AND
         INDEX(POLSMA.PlotNo, ",") = 0 AND
         INDEX(POLSMA.PlotNo, ";") = 0 THEN DO:
         APPLY "CHOOSE" TO Bn_FindRisk.
      END.
      ELSE DO:
         APPLY "ENTRY" TO cPlotNo.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Find_Plot_No_Risks_without_
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Find_Plot_No_Risks_without_ MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Find_Plot_No_Risks_without_ /* Find Plot No Risks without Zone */
DO:
   IF AVAILABLE POLSMA AND
      POLSMA.PlotNo <> "" THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LR_RiskRecID = RECID(POLSMA)
             cPlotNo = POLSMA.PlotNo
             LL_FindRisk = yes
             LL_UnknownPlot = no
             LL_DisregardLocation = no
             iPlotZone = 0
             cPolType = "B"
             cAddress = "".
      DISPLAY {&LIST-6} LL_FindRisk WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LL_FindRisk.
      IF NUM-ENTRIES(POLSMA.PlotNo, " ") = 1 AND
         INDEX(POLSMA.PlotNo, "/") = 0 AND
         INDEX(POLSMA.PlotNo, ",") = 0 AND
         INDEX(POLSMA.PlotNo, ";") = 0 THEN DO:
         APPLY "CHOOSE" TO Bn_FindRisk.
      END.
      ELSE DO:
         APPLY "ENTRY" TO cPlotNo.
      END.
   END.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Goto
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Goto MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Goto /* Go to Location */
DO:
   DEF VAR LR_RECID AS RECID NO-UNDO.
   IF AVAILABLE ADDRESS AND
      ADDRESS.Loc_Code <> LOCATION.Loc_Code THEN DO WITH FRAME MAIN-FRAME:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Loc_Code = ADDRESS.Loc_Code
                          NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "Location " + STRING(ADDRESS.Loc_Code,"XXXX-XXX") + 
                     " Not Found!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      ASSIGN LR_RECID = RECID(ADDRESS)
             MAIN-REC = RECID(MAIN-BUFFER).
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
      REPOSITION ADR-BRW TO RECID LR_RECID NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Go_to_Location
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Go_to_Location MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Go_to_Location /* Go to Location */
DO:
   DEF VAR LR_RECID AS RECID NO-UNDO.
   IF AVAILABLE POLSMA AND
      POLSMA.Loc_Code <> LOCATION.Loc_Code THEN DO WITH FRAME MAIN-FRAME:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Loc_Code = POLSMA.Loc_Code
                          NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "Location " + STRING(POLSMA.Loc_Code,"XXXX-XXX") + 
                     " Not Found!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      ASSIGN LR_RECID = RECID(POLSMA)
             MAIN-REC = RECID(MAIN-BUFFER).
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
      REPOSITION RSK-BRW TO RECID LR_RECID NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Open_Policy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Open_Policy MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Open_Policy /* Open Policy */
DO:
   RUN OpenPolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_UnknownAdress
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_UnknownAdress MAIN-WIN
ON CHOOSE OF MENU-ITEM m_UnknownAdress /* Set to Unknown */
DO:
   DEF VAR LR_RECID AS RECID  NO-UNDO.
      
   IF AVAILABLE ADDRESS THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LR_RECID = RECID(ADDRESS).
      FIND ADDRESS WHERE RECID(ADDRESS) = LR_RECID 
                   EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE ADDRESS THEN DO:
         MESSAGE "Address currently Locked by another user" SKIP
                 "Please, try sometimes later"
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN.
      END.
      ASSIGN ADDRESS.Loc_Code = "".
      FIND ADDRESS WHERE RECID(ADDRESS) = LR_RECID NO-LOCK NO-ERROR.
   END.
   ASSIGN LL_WORK = ADR-BRW:REFRESH().
   APPLY "ENTRY" TO ADR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LOCATION.PlotArea
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LOCATION.PlotArea MAIN-WIN
ON LEAVE OF LOCATION.PlotArea IN FRAME MAIN-UPDATE-FRAME /* Plot Area */
DO:
   ASSIGN {&SELF-NAME}.
   IF SUBSTR(LOCATION.Loc_Code,1,1) = "0" OR
      LENGTH(LOCATION.Loc_Code) < 7 THEN
      ASSIGN LOCATION.PlotZone = 0.
   ELSE
      ASSIGN LOCATION.PlotZone = INTEGER(SUBSTR(LOCATION.Loc_Code,1,2)) * 100 + 
                                 {&SELF-NAME}.
   DISPLAY LOCATION.PlotZone
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RSK-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME RSK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RSK-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF RSK-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLSMA THEN DO:
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN RETURN NO-APPLY.
      IF NOT PRODUCT.SMAAdr THEN RETURN NO-APPLY.
      FIND FIRST PRODRI WHERE PRODRI.Product = PRODUCT.Product
                          AND PRODRI.OrderNo = 1 NO-LOCK NO-ERROR.
      RUN insur\UpdSMAdr.w(BUFFER PRODUCT, 
                           BUFFER POLSMA,
                           BUFFER POLCOM,
                           PRODRI.Class_Code, "Edit", OUTPUT LL_Work).
      RSK-BRW:REFRESH().
      APPLY "ENTRY" TO RSK-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RSK-BRW MAIN-WIN
ON VALUE-CHANGED OF RSK-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLSMA THEN DO:
      RUN GetRiskAddress.
      IF GL_Develop THEN
         LC_Address = LC_Address + chr(10) + "---------" + chr(10) + POLSMA.WordIndex.
      ENABLE B_Save WITH FRAME MAIN-FRAME.
      DISPLAY LC_Address
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE LC_Address IN FRAME MAIN-FRAME.
      DISABLE B_Save WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LOCATION.WarRisk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LOCATION.WarRisk MAIN-WIN
ON VALUE-CHANGED OF LOCATION.WarRisk IN FRAME MAIN-FRAME /* War Exposure */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ADR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{root\Location.msc}                 /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CountAddresses MAIN-WIN 
PROCEDURE CountAddresses :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iNbr AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN iAdded = 0.
   SESSION:SET-WAIT-STATE ("GENERAL").
   CASE LI_Show:
        WHEN 2 THEN DO:
             GET FIRST ADR-BRW.
             DO WHILE AVAILABLE ADDRESS:
                iAdded = iAdded + 1.
                DISPLAY iAdded WITH FRAME MAIN-FRAME.
                GET NEXT ADR-BRW.
             END.
             MESSAGE TRIM(STRING(iAdded,">>>,>>>,>>9")) "Addresses were Found in" LOCATION.Latin_Name SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
        END.
        WHEN 3 THEN DO:
             GET FIRST RSK-BRW.
             DO WHILE AVAILABLE POLSMA:
                iAdded = iAdded + 1.
                DISPLAY iAdded WITH FRAME MAIN-FRAME.
                GET NEXT RSK-BRW.
             END.
             MESSAGE TRIM(STRING(iAdded,">>>,>>>,>>9")) "Insured Sites were Found in" LOCATION.Latin_Name SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
        END.
   END CASE.
   SESSION:SET-WAIT-STATE ("").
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
  DISPLAY LI_Show LC_Address cLocation LC_LocHdr 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE LOCATION THEN 
    DISPLAY LOCATION.Loc_Type LOCATION.EQRisk LOCATION.WarRisk 
          LOCATION.Arabic_Name 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Search B_ORDER B_Reports B_HELP 
         Btn_Done MAIN-BRW LI_Show ADR-BRW LC_Address cLocation 
         LOCATION.Loc_Type LOCATION.EQRisk LOCATION.WarRisk 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Mouhafazat LC_Caza LC_Zone 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE LOCATION THEN 
    DISPLAY LOCATION.Loc_Code LOCATION.Loc_Type LOCATION.Latin_Name 
          LOCATION.Arabic_Name LOCATION.PlotArea LOCATION.PlotZone 
          LOCATION.EQRisk LOCATION.WarRisk 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE LOCATION.Loc_Code LOCATION.Latin_Name LOCATION.Arabic_Name 
         LOCATION.EQRisk LOCATION.WarRisk B_OK_MAIN B_Cancel_MAIN BN_First_Main 
         BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindRisk MAIN-WIN 
PROCEDURE FindRisk :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWords   AS CHAR  NO-UNDO.
DEF VAR cString  AS CHAR  NO-UNDO.
DEF VAR cEntry   AS CHAR  NO-UNDO.
DEF VAR i        AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cWords = "" cString = ""  LC_Work = "".
   IF cAddress <> "" THEN DO:
      ASSIGN cWords = REPLACE(cAddress, chr(13), " ")
             cWords = REPLACE(cWords, chr(10), " ")
             cWords = REPLACE(cWords, " and ", " ")
             cWords = REPLACE(cWords, " et ",  " ")
             cWords = REPLACE(cWords, " or ",  " OROROR ")
             cWords = REPLACE(cWords, " ou ",  " OROROR ")
             cWords = REPLACE(cWords, "*", "STRST").
      RUN lib\AdjAddress.p(cWords, OUTPUT cString).
      ASSIGN cString = REPLACE(cString, " A$OROROR ", " | ")
             cString = REPLACE(cString, "STRST", "*").
   END.
   cWords = "C$FAP" +
            (IF LL_DisregardLocation
                THEN "" 
                ELSE (IF LC_Location <> "" THEN " L$" + LC_Location ELSE "")) +
            (IF cString <> "" THEN " (" + cString + ") " ELSE "") +
            (IF cPolType = "B"
                THEN ""
                ELSE " T$" + cPolType).
   IF iPlotZone > 0 THEN DO:
      cWords = cWords + " Z$" + TRIM(STRING(iPlotZone)).
   END.
   IF LL_UnknownPlot = no AND
      cPlotNo <> "" THEN DO:
      cWords = cWords + " (".
      LI_Work = NUM-ENTRIES(cPlotNo, " ").
      DO i = 1 TO LI_Work:
         cEntry = ENTRY(i, cPlotNo, " ").
         IF TRIM(cEntry) = "or" THEN DO:
            cWords = cWords + " | ".
         END.
         ELSE DO:
            cWords = cWords + " P$" + TRIM(cEntry).
         END.
      END.
      cWords = cWords + ") ".
   END.
   ELSE DO:
      IF LL_UnknownPlot THEN DO:
         ASSIGN cWords = cWords + " P$_"
                cPlotNo = ""
                cPlotNo:SCREEN-VALUE = "".
      END.
   END.
   cRiskCode = cWords.
   DISPLAY cRiskCode WHEN GL_Develop
      WITH FRAME MAIN-FRAME.
   OPEN QUERY RSK-BRW
        FOR EACH POLSMA WHERE POLSMA.WordIndex CONTAINS cRiskCode NO-LOCK,
            EACH POLCOM OF POLSMA NO-LOCK.
   APPLY "VALUE-CHANGED" TO RSK-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetAddress MAIN-WIN 
PROCEDURE GetAddress :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF ADDRESS.CoName = "" THEN
      LC_Address = "[ " + ADDRESS.Adr_Type + " ]" + CRLF.
   ELSE
      ASSIGN LC_Address = ADDRESS.CoName     + CRLF.

   ASSIGN LC_Address = LC_Address +
                       ADDRESS.Adr_Line1  + CRLF +
                       ADDRESS.Adr_Line2  + CRLF +
                       ADDRESS.Adr_Line3  + CRLF.
   FIND PERSONS WHERE PERSONS.PIN = ADDRESS.PIN NO-LOCK NO-ERROR.
   IF AVAILABLE PERSONS THEN
      ASSIGN LC_Address = {incl\FullName.i} + CRLF + CRLF + LC_Address
             ADR-RECID  = RECID(PERSONS).
   ELSE
      ASSIGN LC_Address = "PIN: " + TRIM(STRING(ADDRESS.PIN,">>>>>>9")) + 
                          CRLF + CRLF + LC_Address
             ADR-RECID  = ?.
   RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetRiskAddress MAIN-WIN 
PROCEDURE GetRiskAddress :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cCurrency   AS CHAR NO-UNDO.
DEF VAR cRiskDesc   AS CHAR NO-UNDO.
DEF VAR dSumAtRisk  AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
   ASSIGN cCurrency = (IF AVAILABLE CURRENCY THEN CURRENCY.Cur_Short ELSE "****")
          cClassCode = "FAP".
   FIND COBRISK WHERE COBRISK.Class_Code = cClassCode
                  AND COBRISK.Risk_No = POLSMA.Risk_No NO-LOCK NO-ERROR.
   cRiskDesc = (IF AVAILABLE COBRISK THEN COBRISK.Risk_Name ELSE "*** Not Found ***").
   dSumAtRisk = 0.
   FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLSMA.Pol_SerNo
                     AND POLATM.SMA_No    = POLSMA.SMA_No NO-LOCK,
       EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_No  = POLCOM.Str_No
                       AND PRODTMPL.Cover   = POLATM.Cover
                       AND PRODTMPL.SAR_Formula = "0" NO-LOCK:
       dSumAtRisk = dSumAtRisk + POLATM.SI_Amt.
   END.
   ASSIGN LC_Address = POLCOM.PolicyName  + CRLF +
                       "Inception: " + STRING(POLCOM.Inception, "99/99/9999") +
                       " - Expiry: " + STRING(POLCOM.Expiry, "99/99/9999") +
                          (IF POLCOM.Expiry < TODAY THEN " (EXPIRED)" ELSE "") + CRLF +
                       (IF POLSMA.ACardNo <> 0 
                           THEN ("Accumulation Card# " + TRIM(STRING(POLSMA.ACardNo)) + CRLF)
                           ELSE "") +
                       "Plot Zone: " + TRIM(STRING(POLSMA.PlotZone)) + ", " +
                         "Plot no: " + POLSMA.PlotNo + CRLF +
                       POLSMA.Building + CRLF +
                       POLSMA.CityName + CRLF +
                       POLSMA.StreetName + CRLF +
                       "Risk: " + TRIM(STRING(POLSMA.Risk_No)) + " - " +
                          
                       "SAR/" + cCurrency + "= " + 
                          TRIM(STRING(POLSMA.SumAtRisk,">>>,>>>,>>>,>>9")) + CRLF +
                       "C-SAR/" + cCurrency + "= " + 
                          TRIM(STRING(dSumAtRisk,">>>,>>>,>>>,>>9")).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenPolicy MAIN-WIN 
PROCEDURE OpenPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
          LC_Program = GetProgram("insur\PolMain.w", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, "View", MAIN-WIN).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES        incl\void.i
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-WIN 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE LOCATION THEN DO:
       ASSIGN LC_LocHdr = LOCATION.Latin_Name
              iAdded = 0.
       DISPLAY iAdded WITH FRAME MAIN-FRAME.
       CASE LI_Show:
         WHEN 1 THEN DO:
              HIDE ADR-BRW RSK-BRW LC_Address LC_LocHdr IN FRAME MAIN-FRAME.
          END.
         WHEN 2 THEN DO:
              CLOSE QUERY RSK-BRW.
              HIDE RSK-BRW IN FRAME MAIN-FRAME.
              IF SUBSTR(LOCATION.Loc_Code,1,4) = "0000" THEN DO:
                 ASSIGN LC_Location = "0" + SUBSTR(LOCATION.Loc_Code,5).
                 ASSIGN LC_Location = LOCATION.Loc_Code.
              END.
              ELSE DO:
                 IF SUBSTR(LOCATION.Loc_Code,1,1) <> "0" THEN
                    ASSIGN LC_Location = LOCATION.Loc_Code.
                 ELSE
                    ASSIGN LC_Location = LOCATION.Loc_Code.
              END.
              IF LC_Location = "" THEN DO:
                 OPEN QUERY ADR-BRW
                      FOR EACH ADDRESS 
                               WHERE ADDRESS.Loc_Code = LC_Location NO-LOCK.
              END.
              ELSE DO:
                 OPEN QUERY ADR-BRW
                      FOR EACH ADDRESS 
                               WHERE ADDRESS.Loc_Code BEGINS LC_Location NO-LOCK.
              END.
              GET FIRST ADR-BRW NO-LOCK.
              APPLY "VALUE-CHANGED" TO ADR-BRW.
              DISPLAY ADR-BRW LC_Address LC_LocHdr
                 WITH FRAME MAIN-FRAME.
          END.
         WHEN 3 THEN DO:
              CLOSE QUERY ADR-BRW.
              HIDE ADR-BRW IN FRAME MAIN-FRAME.
              IF SUBSTR(LOCATION.Loc_Code,1,4) = "0000" THEN DO:
                 ASSIGN LC_Location = "0" + SUBSTR(LOCATION.Loc_Code,5).
                 ASSIGN LC_Location = LOCATION.Loc_Code.
              END.
              ELSE DO:
                 IF SUBSTR(LOCATION.Loc_Code,1,1) <> "0" THEN
                    ASSIGN LC_Location = LOCATION.Loc_Code.
                 ELSE
                    ASSIGN LC_Location = LOCATION.Loc_Code.
              END.
              IF LENGTH(LC_Location) < 7 AND
                 LC_Location <> "" THEN DO:
                 LC_Location = LC_Location + "*".
              END.
              cRiskString = "NOTHING TO FIND".
              IF LC_Location <> "" THEN DO:
                 cRiskString = "C$FAP" + 
                               (IF LC_Location <> "" THEN " L$" + LC_Location ELSE "").
              END.
              OPEN QUERY RSK-BRW
                      FOR EACH POLSMA WHERE POLSMA.WordIndex CONTAINS cRiskString NO-LOCK,
                          EACH POLCOM OF POLSMA NO-LOCK.
              cRiskCode = cRiskString.
              DISPLAY RSK-BRW LC_LocHdr
                      cRiskCode WHEN GL_Develop
                 WITH FRAME MAIN-FRAME.
              ENABLE  RSK-BRW WITH FRAME MAIN-FRAME.
              APPLY "VALUE-CHANGED" TO RSK-BRW.
          END.
       END CASE.
    END.
    ELSE DO WITH FRAME MAIN-FRAME:
       HIDE ADR-BRW LC_Address LC_LocHdr RSK-BRW.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SavePersons MAIN-WIN 
PROCEDURE SavePersons :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed  AS LOG        NO-UNDO.
DEF VAR cImportFile AS CHAR       NO-UNDO.

DO WITH FRAME MAIN-FRAME.
   ASSIGN FileName   = "Persons.pin".
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Enter FileName to Save"
                 FILTERS "Persons PINs (*.pin)"  "*.pin"
                 INITIAL-DIR "c:\ims"
                 UPDATE OK_Pressed
                 RETURN-TO-START-DIR
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN NO-APPLY.
   ASSIGN cImportFile = LC(FileName).
   IF cImportFile <> "" THEN DO:
      IF ENTRY(2,cImportFile,".") <> "pin" THEN DO:
         MESSAGE "Invalid File type!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   IF SEARCH(cImportFile) <> ? THEN DO:
      LL_Work = ?.
      MESSAGE "File:" cImportFile "Already Exists," SKIP(1)
              "Would you like to Overwrite Data?" SKIP(1)
              "a NO answer will APPEND to Existing data." SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF LL_Work = ? THEN RETURN "ERROR".
   END.
   LI_Work = 0.
   IF LL_Work THEN DO:
      OUTPUT STREAM X-STREAM TO VALUE(cImportFile).
      iAdded = 0.
   END.
   ELSE DO:
      OUTPUT STREAM X-STREAM TO VALUE(cImportFile) APPEND.
   END.
   SESSION:SET-WAIT-STATE ("GENERAL").
   CASE LI_Show:
        WHEN 2 THEN DO:
           GET FIRST ADR-BRW.
           DO WHILE AVAILABLE ADDRESS:
              EXPORT STREAM X-STREAM ADDRESS.PIN.
              ASSIGN iAdded = iAdded + 1
                     LI_Work = LI_Work + 1.
              DISPLAY iAdded WITH FRAME MAIN-FRAME.
              GET NEXT ADR-BRW.
           END.
        END.
        WHEN 3 THEN DO:
           GET FIRST RSK-BRW.
           DO WHILE AVAILABLE POLCOM:
              EXPORT STREAM X-STREAM POLCOM.PIN.
              ASSIGN iAdded = iAdded + 1
                     LI_Work = LI_Work + 1.
              DISPLAY iAdded WITH FRAME MAIN-FRAME.
              GET NEXT RSK-BRW.
           END.
        END.
   END CASE.
   OUTPUT STREAM X-STREAM CLOSE.
   MESSAGE TRIM(STRING(LI_Work)) "Persons were Added to:" cImportFile SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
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

