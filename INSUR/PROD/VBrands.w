&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\prod\VBrands.w
      PURPOSE:  Vehicle Brands
       AUTHOR:  Nabil J. Salloum
      CREATED:  Aug. 4, 2001.
============================================================================= */
CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           VBrands

&SCOPED-DEFINE MAIN-TABLE       VBRANDS
&SCOPED-DEFINE MAIN-KEY         VBRANDS.BrandName
&SCOPED-DEFINE MAIN-LOG         VBRANDS.BrandName
&SCOPED-DEFINE MAIN-WHERE       
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        "Vehicle Brand: " + {&MAIN-KEY} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          VBRANDS.BodyType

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

&SCOPED-DEFINE MANDATORY-LIST   VBRANDS.BrandName VBRANDS.BodyType
/* &SCOPED-DEFINE CAPS-LIST        BRANCH.Br_Code */
&SCOPED-DEFINE RETURN-LIST      VBRANDS.IsExcluded, VBRANDS.ExcludeTheft, VBRANDS.ExcludeOwnDamage, VBRANDS.ExcludeHoldUp 
/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 1                       /* 3 Indexes */
       LC_ORDLST_MAIN        = ",1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LC_FIELD AS CHAR NO-UNDO.
DEF VAR LH_FIELD AS WIDGET-HANDLE NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES VBRANDS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW VBRANDS.BrandName ~
VBRANDS.IsExcluded VBRANDS.UWLevel VBRANDS.ExcludeOwnDamage ~
VBRANDS.ExcludeTheft VBRANDS.ExcludeHoldUp VBRANDS.BodyType ~
VBRANDS.NbrSeats VBRANDS.HorsePower 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW VBRANDS.BrandName 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}BrandName ~{&FP2}BrandName ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW VBRANDS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW VBRANDS
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH VBRANDS ~
      WHERE VBRANDS.BrandName BEGINS cBegins NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW VBRANDS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW VBRANDS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_MotorClaim B_Open B_Add B_Edit B_Delete ~
B_Copy B_ORDER B_Reports B_HELP Btn_Done cBegins MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS VBRANDS.BrandName VBRANDS.Substandard 
&Scoped-Define DISPLAYED-OBJECTS cBegins ORDER-FILL cClass cType 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL VBRANDS.BrandName VBRANDS.Substandard ~
cClass cType 
&Scoped-define List-2 VBRANDS.BodyType VBRANDS.HorsePower VBRANDS.NbrSeats ~
CB_Class CB_Type VBRANDS.IsExcluded VBRANDS.UWLevel ~
VBRANDS.ExcludeOwnDamage VBRANDS.ExcludeTheft VBRANDS.ExcludeHoldUp ~
VBRANDS.Substandard 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ChangeName 
     LABEL "Edit Brand Name..." 
     SIZE 21.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_MotorClaim 
     IMAGE-UP FILE "icons\cars":U NO-FOCUS
     LABEL "Find Vehicle..." 
     SIZE 8.2 BY 1.81 TOOLTIP "Search for Motor Vehicle"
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

DEFINE BUTTON B_Copy 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Duplicate":L 
     SIZE 5.6 BY 1.38.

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

DEFINE VARIABLE cBegins AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 49.4 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cClass AS CHARACTER FORMAT " X(256)":U 
     LABEL "Class" 
      VIEW-AS TEXT 
     SIZE 35 BY .71 TOOLTIP "Vehicle Class"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cType AS CHARACTER FORMAT " X(256)":U 
     LABEL "Type" 
      VIEW-AS TEXT 
     SIZE 38 BY .71 TOOLTIP "Vehicle Type"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 4 BY .62
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-140
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 52.6 BY 1.62.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.2 BY 1.86
     BGCOLOR 8 .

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

DEFINE VARIABLE CB_Class AS CHARACTER FORMAT "X(256)":U INITIAL "Unknown" 
     LABEL "Class" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Unknown" 
     SIZE 40 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U INITIAL "Unknown" 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Unknown","4 x 4","Sports","Sedan" 
     SIZE 40 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 69.6 BY 7
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.4 BY 1.95.

DEFINE RECTANGLE RECT-100
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 69.6 BY 5.43.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 69.6 BY 2.

DEFINE RECTANGLE RECT-99
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.6 BY 7.33.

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
      VBRANDS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      VBRANDS.BrandName COLUMN-LABEL "! Brand Description" FORMAT "X(53)"
            COLUMN-FONT 4
      VBRANDS.IsExcluded COLUMN-LABEL "! Exl?" FORMAT " yes/" LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      VBRANDS.UWLevel COLUMN-LABEL " U/W!Lvl" FORMAT ">>" LABEL-FGCOLOR 14 LABEL-BGCOLOR 4
      VBRANDS.ExcludeOwnDamage COLUMN-LABEL " ! O/D" FORMAT "Excl/"
            COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      VBRANDS.ExcludeTheft COLUMN-LABEL "! Theft" FORMAT " Excl/"
            COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      VBRANDS.ExcludeHoldUp COLUMN-LABEL " Hold!  Up" FORMAT " Excl/"
            COLUMN-FONT 4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      VBRANDS.BodyType COLUMN-LABEL " Body Type" COLUMN-FONT 4
      VBRANDS.NbrSeats COLUMN-LABEL " Nbr!Seats" FORMAT ">>>"
      VBRANDS.HorsePower COLUMN-LABEL " Horse!Power" FORMAT ">>>>"
  ENABLE
      VBRANDS.BrandName
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 116.4 BY 12
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     VBRANDS.BrandName AT ROW 1.86 COL 2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 66.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     VBRANDS.BodyType AT ROW 4 COL 17.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Body Type"
          VIEW-AS FILL-IN 
          SIZE 40 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     VBRANDS.HorsePower AT ROW 5.1 COL 17.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Horse Power" FORMAT ">>>"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     VBRANDS.NbrSeats AT ROW 5.1 COL 48.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "#Seats" FORMAT ">>>"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CB_Class AT ROW 6.33 COL 17.4 COLON-ALIGNED HELP
          "Select Vehicle Class"
     CB_Type AT ROW 7.48 COL 17.4 COLON-ALIGNED HELP
          "Select Vehicle Type"
     VBRANDS.IsExcluded AT ROW 1.86 COL 73
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .71
          FGCOLOR 1 FONT 4
     VBRANDS.UWLevel AT ROW 2.57 COL 110.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Minimum Allowed U/W Level"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     VBRANDS.ExcludeOwnDamage AT ROW 3.76 COL 76.6
          LABEL "Exclude Own Damage Cover"
          VIEW-AS TOGGLE-BOX
          SIZE 34.2 BY .71
          FGCOLOR 1 FONT 4
     VBRANDS.ExcludeTheft AT ROW 4.67 COL 80.4
          LABEL "Exclude Theft Cover"
          VIEW-AS TOGGLE-BOX
          SIZE 25.4 BY .71
          FGCOLOR 1 FONT 4
     VBRANDS.ExcludeHoldUp AT ROW 5.52 COL 80.4
          LABEL "Exclude Hold-Up Cover"
          VIEW-AS TOGGLE-BOX
          SIZE 28.8 BY .71
          FGCOLOR 1 FONT 4
     VBRANDS.Substandard AT ROW 6.48 COL 100.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Loading"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1.05
          BGCOLOR 15 FGCOLOR 12 
     cHelp AT ROW 8.81 COL 2.2 NO-LABEL
     B_OK_MAIN AT ROW 16.24 COL 3 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.24 COL 18.2 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 16.24 COL 53.6
     BN_Prev_Main AT ROW 16.24 COL 59.2
     BN_Next_Main AT ROW 16.24 COL 64.8
     BN_Last_Main AT ROW 16.24 COL 70.4
     B_HELP_MAIN AT ROW 16.24 COL 77 HELP
          "Help"
     RECT-1 AT ROW 16 COL 1.8
     RECT-100 AT ROW 3.33 COL 2.2
     RECT-98 AT ROW 1.43 COL 2.2
     RECT-99 AT ROW 1.43 COL 71.4
     " Vehicle Known Data" VIEW-AS TEXT
          SIZE 21.2 BY .67 AT ROW 3.05 COL 3.6
          FONT 4
     " Brand Description" VIEW-AS TEXT
          SIZE 18 BY .67 AT ROW 1.14 COL 3.6
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.4 BY 18.19
         FONT 8
         TITLE "Vehicle Brand Record":L.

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
     Bn_MotorClaim AT ROW 3.19 COL 110.4 HELP
          "Find Motor Policy Using Vehicle data"
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_Copy AT ROW 1.52 COL 26.2 HELP
          "Copy Selected Record"
     B_ORDER AT ROW 1.52 COL 95 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 100.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 106.2 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 111.8 HELP
          "Exit this Process"
     Bn_ChangeName AT ROW 1.62 COL 33.2 HELP
          "Modify Brand Name"
     cBegins AT ROW 3.76 COL 2 COLON-ALIGNED HELP
          "Enter Brand Name to Filter on" NO-LABEL DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 5.14 COL 2.2 HELP
          "Select Vehicle Brand"
     ORDER-FILL AT ROW 1.95 COL 82.4 COLON-ALIGNED NO-LABEL
     VBRANDS.BrandName AT ROW 17.33 COL 15.4 COLON-ALIGNED FORMAT " X(40)"
           VIEW-AS TEXT 
          SIZE 101 BY .71
          BGCOLOR 15 FGCOLOR 1 FONT 4
     VBRANDS.Substandard AT ROW 18.14 COL 15.4 COLON-ALIGNED FORMAT " >>>9.99 %"
           VIEW-AS TEXT 
          SIZE 11 BY .71
          BGCOLOR 15 FGCOLOR 12 
     cClass AT ROW 18.14 COL 35.4 COLON-ALIGNED
     cType AT ROW 18.14 COL 78.4 COLON-ALIGNED
     " Filter on Vehicle Brands Starting with" VIEW-AS TEXT
          SIZE 36.2 BY .62 AT ROW 3.1 COL 3.4
          FONT 4
     RECT-140 AT ROW 3.38 COL 2.2
     TOOLBAR-RECT AT ROW 1.29 COL 2.4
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
         TITLE              = "Manage System Vehicle Brands List"
         COLUMN             = 22.8
         ROW                = 5.48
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW cBegins MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_ChangeName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN VBRANDS.BrandName IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "VBRANDS-MAIN".

/* SETTINGS FOR FILL-IN cClass IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN cType IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-140 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN VBRANDS.Substandard IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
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

/* SETTINGS FOR FILL-IN VBRANDS.BodyType IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "VBRANDS-FORM".

/* SETTINGS FOR COMBO-BOX CB_Class IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR COMBO-BOX CB_Type IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR cHelp IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cHelp:HIDDEN IN FRAME MAIN-UPDATE-FRAME           = TRUE
       cHelp:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR TOGGLE-BOX VBRANDS.ExcludeHoldUp IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX VBRANDS.ExcludeOwnDamage IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX VBRANDS.ExcludeTheft IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN VBRANDS.HorsePower IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR TOGGLE-BOX VBRANDS.IsExcluded IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN VBRANDS.NbrSeats IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-100 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-99 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN VBRANDS.Substandard IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN VBRANDS.UWLevel IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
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
     _TblList          = "ims.VBRANDS"
     _Options          = "NO-LOCK"
     _Where[1]         = "VBRANDS.BrandName BEGINS cBegins"
     _FldNameList[1]   > ims.VBRANDS.BrandName
"VBRANDS.BrandName" "! Brand Description" "X(53)" "character" ? ? 4 ? ? ? yes ?
     _FldNameList[2]   > ims.VBRANDS.IsExcluded
"VBRANDS.IsExcluded" "! Exl?" " yes/" "logical" ? ? ? 12 15 ? no ?
     _FldNameList[3]   > ims.VBRANDS.UWLevel
"VBRANDS.UWLevel" " U/W!Lvl" ">>" "integer" ? ? ? 4 14 ? no ?
     _FldNameList[4]   > ims.VBRANDS.ExcludeOwnDamage
"VBRANDS.ExcludeOwnDamage" " ! O/D" "Excl/" "logical" ? ? 4 12 15 ? no ?
     _FldNameList[5]   > ims.VBRANDS.ExcludeTheft
"VBRANDS.ExcludeTheft" "! Theft" " Excl/" "logical" ? ? 4 12 15 ? no ?
     _FldNameList[6]   > ims.VBRANDS.ExcludeHoldUp
"VBRANDS.ExcludeHoldUp" " Hold!  Up" " Excl/" "logical" ? ? 4 12 15 ? no ?
     _FldNameList[7]   > ims.VBRANDS.BodyType
"VBRANDS.BodyType" " Body Type" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[8]   > ims.VBRANDS.NbrSeats
"VBRANDS.NbrSeats" " Nbr!Seats" ">>>" "integer" ? ? ? ? ? ? no ?
     _FldNameList[9]   > ims.VBRANDS.HorsePower
"VBRANDS.HorsePower" " Horse!Power" ">>>>" "integer" ? ? ? ? ? ? no ?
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Vehicle Brand Record */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ChangeName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ChangeName MAIN-WIN
ON CHOOSE OF Bn_ChangeName IN FRAME MAIN-FRAME /* Edit Brand Name... */
DO:
   RUN EditBrandName.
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


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_MotorClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MotorClaim MAIN-WIN
ON CHOOSE OF Bn_MotorClaim IN FRAME MAIN-FRAME /* Find Vehicle... */
DO:
   RUN FindMotorPolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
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


&Scoped-define SELF-NAME VBRANDS.BodyType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL VBRANDS.BodyType MAIN-WIN
ON ENTRY OF VBRANDS.BodyType IN FRAME MAIN-UPDATE-FRAME /* Body Type */
DO:
   APPLY "VALUE-CHANGED" TO VBRANDS.IsExcluded.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME VBRANDS.BrandName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL VBRANDS.BrandName MAIN-WIN
ON ENTRY OF VBRANDS.BrandName IN FRAME MAIN-UPDATE-FRAME /* Brand Name */
DO:
   DISPLAY cHelp WITH FRAME MAIN-UPDATE-FRAME.
   ENABLE  cHelp WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL VBRANDS.BrandName MAIN-WIN
ON LEAVE OF VBRANDS.BrandName IN FRAME MAIN-UPDATE-FRAME /* Brand Name */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.BrandName = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   {incl\NotEmpty.i}
   HIDE cHelp IN FRAME MAIN-UPDATE-FRAME.
  &UNDEFINE MAIN-UNIQUE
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
&Scoped-define SELF-NAME B_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Copy MAIN-WIN
ON CHOOSE OF B_Copy IN FRAME MAIN-FRAME /* Duplicate */
DO:
   RUN CopyRecord.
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


&Scoped-define SELF-NAME cBegins
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cBegins MAIN-WIN
ON LEAVE OF cBegins IN FRAME MAIN-FRAME /* Filter Vehicle Brands Starting with */
DO:
   ASSIGN cBegins.
   OPEN QUERY MAIN-BRW
          FOR EACH VBRANDS WHERE VBRANDS.BrandName BEGINS cBegins NO-LOCK.

   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME CB_Class
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Class MAIN-WIN
ON VALUE-CHANGED OF CB_Class IN FRAME MAIN-UPDATE-FRAME /* Class */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "Unknown" THEN DO:
      VBRANDS.VehClass = "".
   END.
   ELSE DO:
      VBRANDS.VehClass = TRIM(STRING(LOOKUP({&SELF-NAME}:SCREEN-VALUE,{&SELF-NAME}:LIST-ITEMS) - 1)).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type MAIN-WIN
ON VALUE-CHANGED OF CB_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "Unknown" THEN DO:
      VBRANDS.VehType = "".
   END.
   ELSE DO:
      VBRANDS.VehType = TRIM(STRING(LOOKUP({&SELF-NAME}:SCREEN-VALUE,{&SELF-NAME}:LIST-ITEMS) - 1)).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME VBRANDS.ExcludeOwnDamage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL VBRANDS.ExcludeOwnDamage MAIN-WIN
ON VALUE-CHANGED OF VBRANDS.ExcludeOwnDamage IN FRAME MAIN-UPDATE-FRAME /* Exclude Own Damage Cover */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN VBRANDS.ExcludeTheft:SCREEN-VALUE = "yes"
             VBRANDS.ExcludeHoldUp:SCREEN-VALUE = "yes".
      DISABLE VBRANDS.ExcludeTheft VBRANDS.ExcludeHoldUp
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ENABLE  VBRANDS.ExcludeTheft
              VBRANDS.ExcludeHoldUp WHEN NOT VBRANDS.ExcludeTheft
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME VBRANDS.ExcludeTheft
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL VBRANDS.ExcludeTheft MAIN-WIN
ON VALUE-CHANGED OF VBRANDS.ExcludeTheft IN FRAME MAIN-UPDATE-FRAME /* Exclude Theft Cover */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN VBRANDS.ExcludeHoldUp:SCREEN-VALUE = "yes".
      DISABLE VBRANDS.ExcludeHoldUp
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ENABLE VBRANDS.ExcludeHoldUp
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME VBRANDS.IsExcluded
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL VBRANDS.IsExcluded MAIN-WIN
ON VALUE-CHANGED OF VBRANDS.IsExcluded IN FRAME MAIN-UPDATE-FRAME /* Excluded */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN VBRANDS.ExcludeOwnDamage:SCREEN-VALUE = "yes"
             VBRANDS.ExcludeTheft:SCREEN-VALUE = "yes"
             VBRANDS.ExcludeHoldUp:SCREEN-VALUE = "yes"
             VBRANDS.UWLevel:SCREEN-VALUE = "3".

      DISABLE VBRANDS.ExcludeOwnDamage VBRANDS.UWLevel VBRANDS.ExcludeTheft
              VBRANDS.ExcludeHoldUp VBRANDS.SubStandard
         WITH FRAME MAIN-UPDATE-FRAME.
   END.
   ELSE DO:
      ENABLE  VBRANDS.ExcludeOwnDamage 
              VBRANDS.UWLevel
              VBRANDS.ExcludeTheft WHEN NOT VBRANDS.ExcludeOwnDamage
              VBRANDS.ExcludeHoldUp WHEN NOT VBRANDS.ExcludeOwnDamage
              VBRANDS.SubStandard
         WITH FRAME MAIN-UPDATE-FRAME.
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
   IF AVAILABLE VBRANDS THEN DO:
      ASSIGN B_Reports:SENSITIVE = (ENTRY(1, B_Reports:PRIVATE-DATA) = "1")
             Bn_ChangeName:SENSITIVE = (ENTRY(1, Bn_ChangeName:PRIVATE-DATA) = "1")
             B_Copy:SENSITIVE = (ENTRY(1, B_Copy:PRIVATE-DATA) = "1").
   END.
   ELSE DO:
      ASSIGN Bn_ChangeName:SENSITIVE = no
             B_Copy:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\prod\VBrands.msc}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyRecord MAIN-WIN 
PROCEDURE CopyRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cBrandName AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no cBrandName = "".
   RUN util\InpChar.w ("New Vehicle Brand Name",
                       "Copying System Vehicle Brand Data...",
                       "X(40)",
                       "You have Selected to Create a New System Vehicle Brand Name " +
                         "with Data to be Copied from the Brand Name: " + VBRANDS.BrandName + chr(10) + chr(10) +
                         "Please Enter the Brand Name of the Record to Create.",
                       INPUT-OUTPUT cBrandName,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "".
   IF cBrandName = "" OR
      cBrandName = ? THEN DO:
      MESSAGE "Invalid Brand Name!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "".
   END.
   IF CAN-FIND(MAIN-BUFFER WHERE MAIN-BUFFER.BrandName = cBrandName NO-LOCK) THEN DO:
      MESSAGE "The New Brand Name:" cBrandName SKIP(1)
              "Already Exists in the System Brands List!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "".
   END.
   CREATE MAIN-BUFFER.
   BUFFER-COPY VBRANDS
            TO MAIN-BUFFER
        ASSIGN MAIN-BUFFER.BrandName = cBrandName.
   ASSIGN MAIN-REC = RECID(MAIN-BUFFER).
   RUN Open_Query.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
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
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditBrandName MAIN-WIN 
PROCEDURE EditBrandName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DEF VAR cBrandName AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no cBrandName = VBRANDS.BrandName.
   RUN util\InpChar.w ("New Brand Name",
                       "Changing System Vehicle Brand Name...",
                       "X(40)",
                       "The Current System Vehicle Brand Name is: " +
                         cBrandName + chr(10) + chr(10) + "Note that Changing this Data WILL NOT UPDATE " +
                         "any Existing INSURED Vehicle Data.  It will be used in FUTURE " + 
                         "Business Writing Only.",
                       INPUT-OUTPUT cBrandName,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "".
   IF cBrandName = "" OR
      cBrandName = ? THEN DO:
      MESSAGE "Invalid Brand Name!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "".
   END.
   IF cBrandName <> VBRANDS.BrandName AND
      CAN-FIND(MAIN-BUFFER WHERE MAIN-BUFFER.BrandName = cBrandName NO-LOCK) THEN DO:
      MESSAGE "The New Brand Name:" cBrandName SKIP(1)
              "Already Exists in the System Brands List," SKIP
              "and Applying your Changes will Create a" SKIP
              "Duplicate Vehicle Brand Name, a Case that" SKIP
              "should be Avoided." SKIP(1)
              "Sorry, Changes cannot be Applied." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = RECID(VBRANDS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "Someone else is Locking this Record," SKIP
              "Please Try sometimes later!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   ASSIGN MAIN-BUFFER.BrandName = cBrandName.
   FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = RECID(VBRANDS) NO-LOCK NO-ERROR.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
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
  DISPLAY cBegins ORDER-FILL cClass cType 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE VBRANDS THEN 
    DISPLAY VBRANDS.BrandName VBRANDS.Substandard 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE Bn_MotorClaim B_Open B_Add B_Edit B_Delete B_Copy B_ORDER B_Reports 
         B_HELP Btn_Done cBegins MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY CB_Class CB_Type 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE VBRANDS THEN 
    DISPLAY VBRANDS.BrandName VBRANDS.BodyType VBRANDS.HorsePower VBRANDS.NbrSeats 
          VBRANDS.IsExcluded VBRANDS.UWLevel VBRANDS.ExcludeOwnDamage 
          VBRANDS.ExcludeTheft VBRANDS.ExcludeHoldUp VBRANDS.Substandard 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE VBRANDS.BrandName VBRANDS.BodyType VBRANDS.HorsePower VBRANDS.NbrSeats 
         CB_Class CB_Type VBRANDS.IsExcluded VBRANDS.UWLevel 
         VBRANDS.ExcludeOwnDamage VBRANDS.ExcludeTheft VBRANDS.ExcludeHoldUp 
         VBRANDS.Substandard B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-3 ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindMotorPolicy MAIN-WIN 
PROCEDURE FindMotorPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cVClass AS CHAR NO-UNDO.
DEF VAR cVType  AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF AVAILABLE VBRANDS THEN
      LC_Work = ",," + VBRANDS.BrandName.
   ELSE
      LC_Work = "".
   RUN help\Motor.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN DO:
      LI_Work = INTEGER(ENTRY(1, LC_Work)).
      FIND SMAMVI WHERE SMAMVI.Pol_SerNo = LI_Work 
                    AND SMAMVI.SMA_No = 1 NO-LOCK NO-ERROR.
      IF AVAILABLE SMAMVI THEN DO:
         LL_Work = CAN-FIND(FIRST MAIN-BUFFER WHERE MAIN-BUFFER.BrandName = SMAMVI.BrandName NO-LOCK).
         IF LL_Work THEN DO:
            MESSAGE "Selected Policy:" ENTRY(2,LC_Work) "have" SKIP(1)
                    " - Vehicle Brand:" SMAMVI.BrandName SKIP
                    " - Year of Make:" SMAMVI.YearMade SKIP
                    " - Plate no:" SMAMVI.PlateNo SKIP(1)
                    "and is FOUND in the System Brands List" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN "".
         END.
         ASSIGN LL_Work = no
                cVClass = ENTRY(INTEGER(SMAMVI.VehClass) + 1, CB_Class:LIST-ITEMS IN FRAME MAIN-UPDATE-FRAME)
                cVType  = ENTRY(INTEGER(SMAMVI.VehType) + 1, CB_Type:LIST-ITEMS).
         MESSAGE "Selected Policy:" ENTRY(2,LC_Work) "have" SKIP(1)
                 " - Vehicle Brand:" SMAMVI.BrandName SKIP
                 " - Year of Make:" SMAMVI.YearMade SKIP
                 " - Horse Power:" SMAMVI.HorsePower SKIP
                 " - Body Type:" SMAMVI.BodyType SKIP
                 " - Nbr Seats:" SMAMVI.NbrSeats SKIP
                 " - Vehicle Type:" SMAMVI.VehType "-" cVType SKIP
                 " - Vehicle Class:" SMAMVI.VehClass "-" cVClass SKIP(1)
                 "and is NOT FOUND in the System Brands List" SKIP(1)
                 "Would you like to ADD this Vehicle Brand?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Adding a New Vehicle Brand...."
             UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN "".
         CREATE VBRANDS.
         ASSIGN VBRANDS.BrandName  = SMAMVI.BrandName
                VBRANDS.HorsePower = SMAMVI.HorsePower
                VBRANDS.BodyType   = SMAMVI.BodyType
                VBRANDS.NbrSeats   = SMAMVI.NbrSeats
                VBRANDS.VehClass   = SMAMVI.VehClass
                VBRANDS.VehType    = SMAMVI.VehType
                MAIN-REC = RECID(VBRANDS).
         RUN Open_Query.
         REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
         APPLY "ENTRY" TO MAIN-BRW.
      END.
   END.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintBrands MAIN-WIN 
PROCEDURE PrintBrands :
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
   ASSIGN cBegins = ""
          cHelp = "Avoid as much as possible the followings:" + chr(10) + chr(10) +
                  " - Adding the Year of Make," + chr(10) +
                  " - Using special Characters such as: [, ; : $ # ! etc...]," + chr(10) +
                  chr(10) +
                  "Finally, Please Consistent while entering this Information"
          LC_Work = "Unknown".
   FOR EACH CODES WHERE CODES.Tbl_Name = "_$AMI"
                    AND CODES.Code BEGINS "VBC-" NO-LOCK:
       LC_Work = LC_Work + "," + REPLACE(CODES.Eng_Full, ",", " ").
   END.
   ASSIGN CB_Class:LIST-ITEMS = LC_Work
          LC_Work = "Unknown".
   FOR EACH CODES WHERE CODES.Tbl_Name = "_$AMI"
                    AND CODES.Code BEGINS "VTY-" NO-LOCK:
       LC_Work = LC_Work + "," + REPLACE(CODES.Eng_Full, ",", " ").
   END.
   CB_Type:LIST-ITEMS = LC_Work.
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


