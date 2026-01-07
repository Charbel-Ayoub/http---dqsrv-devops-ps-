&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\insurco.w
      PURPOSE:  Insurance Co. Table
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           INSURCO

&SCOPED-DEFINE MAIN-TABLE       INSURCO
&SCOPED-DEFINE MAIN-KEY         INSURCO.PIN
&SCOPED-DEFINE MAIN-LOG         "Insurance PIN: " + TRIM(STRING(INSURCO.PIN,">>>>>>9"))
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, EACH PERSONS OF INSURCO
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_InsName 
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE M-DEL-MSG        {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         INSURCO.PIN
&SCOPED-DEFINE M-NXT-P          INSURCO.YearEst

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

/* &SCOPED-DEFINE MAIN-VALIDATE        */
&SCOPED-DEFINE MANDATORY-LIST          PIN
/* &SCOPED-DEFINE CALCULATOR-LIST      */
/* &SCOPED-DEFINE CALENDAR-LIST        */
&SCOPED-DEFINE CAPS-LIST             INSURCO.CessionGroup
&SCOPED-DEFINE RETURN-LIST        INSURCO.Accept, INSURCO.Cede, INSURCO.Morality, INSURCO.Technicality


/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF VAR LR_Persons AS RECID    NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES INSURCO PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW INSURCO.PIN PERSONS.FirstName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH INSURCO NO-LOCK, ~
      EACH PERSONS OF INSURCO NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW INSURCO PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW INSURCO


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Delete B_ORDER B_Reports ~
B_HELP Btn_Done MAIN-BRW LC_InsName Bn_Facultative Bn_FaCessions ~
Bn_Treaties Bn_Accounts 
&Scoped-Define DISPLAYED-FIELDS INSURCO.PIN INSURCO.YearEst INSURCO.Capital ~
INSURCO.GroupName INSURCO.Morality INSURCO.Technicality INSURCO.Cede ~
INSURCO.CessionGroup INSURCO.CessionOrder INSURCO.Accept INSURCO.CoNotes ~
INSURCO.TotAccepted[1] INSURCO.TotAccepted[2] INSURCO.TotAccClaims[1] ~
INSURCO.TotAccClaims[2] INSURCO.TotCeded[1] INSURCO.TotCeded[2] ~
INSURCO.TotBalance 
&Scoped-Define DISPLAYED-OBJECTS LC_InsName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 INSURCO.PIN LC_InsName INSURCO.YearEst ~
INSURCO.Capital INSURCO.GroupName INSURCO.Morality INSURCO.Technicality ~
INSURCO.Cede INSURCO.CessionGroup INSURCO.CessionOrder INSURCO.Accept ~
INSURCO.CoNotes INSURCO.TotAccepted[1] INSURCO.TotAccepted[2] ~
INSURCO.TotAccClaims[1] INSURCO.TotAccClaims[2] INSURCO.TotCeded[1] ~
INSURCO.TotCeded[2] INSURCO.TotBalance 
&Scoped-define List-2 INSURCO.YearEst INSURCO.Capital INSURCO.GroupName ~
INSURCO.Morality INSURCO.Technicality INSURCO.Cede INSURCO.CessionGroup ~
INSURCO.CessionOrder INSURCO.Accept INSURCO.CoNotes 
&Scoped-define List-3 LC_InsName 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Accounts 
     LABEL "Current &Accounts":L 
     SIZE 28 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_FaCessions 
     LABEL "Facultative Cessions":L 
     SIZE 25.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Facultative 
     LABEL "&Facultative Strategies":L 
     SIZE 28 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Treaties 
     LABEL "&Securities in R/I Path":L 
     SIZE 28 BY 1.14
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
     LABEL "Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_InsName AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 52 BY 1.95
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3 BY 1
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 54 BY 1.81.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.4 BY 4.76.

DEFINE RECTANGLE RECT-29
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 50.2 BY 4.76.

DEFINE RECTANGLE RECT-30
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 67.4 BY 2.33.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 67.4 BY 18.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 122 BY 1.86
     BGCOLOR 8 .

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
      INSURCO, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      INSURCO.PIN COLUMN-LABEL "PIN" COLUMN-FGCOLOR 4
      PERSONS.FirstName COLUMN-LABEL "Insurance Company" FORMAT "X(40)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 53.8 BY 12.14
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
         AT COL 22.8 ROW 4.14
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 100.6 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 106.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 111.8 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 117.4 HELP
          "Exit this Process"
     MAIN-BRW AT ROW 3.38 COL 2.4 HELP
          "Select Insurance Co."
     INSURCO.PIN AT ROW 4.05 COL 56 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_InsName AT ROW 4.05 COL 71.6 NO-LABEL
     INSURCO.YearEst AT ROW 6.1 COL 103.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Established in" FORMAT "ZZZZ"
          VIEW-AS FILL-IN 
          SIZE 7.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.Capital AT ROW 7.29 COL 103.4 COLON-ALIGNED AUTO-RETURN  FORMAT ">,>>>,>>>,>>>"
          VIEW-AS FILL-IN 
          SIZE 18.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.GroupName AT ROW 8.52 COL 64.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 57.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     INSURCO.Morality AT ROW 11.81 COL 59.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Excellent", "0":U,
"Good", "1":U,
"Fair", "3":U,
"Bad", "4":U
          SIZE 12.8 BY 3.38
          FGCOLOR 1 FONT 4
     INSURCO.Technicality AT ROW 11.81 COL 76.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Excellent", "0":U,
"Good", "1":U,
"Fair", "3":U,
"Bad", "4":U
          SIZE 12.8 BY 3.38
          FGCOLOR 1 FONT 4
     INSURCO.Cede AT ROW 11.91 COL 93.6
          LABEL "Cede Business"
          VIEW-AS TOGGLE-BOX
          SIZE 18.2 BY .71
          FGCOLOR 1 FONT 4
     INSURCO.CessionGroup AT ROW 12.62 COL 115.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.CessionOrder AT ROW 13.76 COL 115.4 COLON-ALIGNED AUTO-RETURN  FORMAT ">9"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.Accept AT ROW 15 COL 93.6
          VIEW-AS TOGGLE-BOX
          SIZE 20.4 BY .71
          FGCOLOR 1 FONT 4
     Bn_Facultative AT ROW 15.86 COL 2.4 HELP
          "Go to Facultative Strategies"
     Bn_FaCessions AT ROW 15.86 COL 31 HELP
          "Go to Facultative Cessions"
     INSURCO.CoNotes AT ROW 16.33 COL 56 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT "X(40)"
          VIEW-AS FILL-IN 
          SIZE 65.4 BY 1.1
          BGCOLOR 15 FGCOLOR 4 FONT 4
     Bn_Treaties AT ROW 17.14 COL 2.4 HELP
          "Company links as Security in R/I Path"
     Bn_Accounts AT ROW 18.48 COL 2.4 HELP
          "Go to Company Current Accounts"
     B_OK_MAIN AT ROW 20.05 COL 3.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 20.05 COL 18.8 HELP
          "Abort Update & Exit"
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     B_HELP_MAIN AT ROW 20.05 COL 49.4 HELP
          "Help"
     ORDER-FILL AT ROW 1.71 COL 96.8 NO-LABEL
     INSURCO.TotAccepted[1] AT ROW 18.57 COL 84.2 COLON-ALIGNED
          LABEL "Accepted Premiums" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.2 BY .62
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.TotAccepted[2] AT ROW 18.57 COL 103.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.2 BY .62
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.TotAccClaims[1] AT ROW 19.29 COL 84.2 COLON-ALIGNED
          LABEL "Claims/Accepted Bus." FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.2 BY .62
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.TotAccClaims[2] AT ROW 19.29 COL 103.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.2 BY .62
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.TotCeded[1] AT ROW 20 COL 84.2 COLON-ALIGNED
          LABEL "Ceded Premiums" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.2 BY .62
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.TotCeded[2] AT ROW 20 COL 103.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.2 BY .62
          BGCOLOR 15 FGCOLOR 1 
     INSURCO.TotBalance AT ROW 20.76 COL 84.2 COLON-ALIGNED
          LABEL "Balance" FORMAT " ->>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.2 BY .62
          BGCOLOR 15 FGCOLOR 1 
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
     " PIN" VIEW-AS TEXT
          SIZE 5.4 BY .67 AT ROW 3.29 COL 58.2
          FONT 4
     RECT-4 AT ROW 3.62 COL 57
     " Morality" VIEW-AS TEXT
          SIZE 8.8 BY .71 AT ROW 10.81 COL 58.2
          FONT 4
     " Technicality" VIEW-AS TEXT
          SIZE 13.4 BY .71 AT ROW 10.81 COL 75.6
          FONT 4
     " Do we?" VIEW-AS TEXT
          SIZE 9.2 BY .71 AT ROW 10.81 COL 92.2
          FONT 4
     RECT-28 AT ROW 11.19 COL 57
     RECT-29 AT ROW 11.19 COL 74.2
     " Usual Contact" VIEW-AS TEXT
          SIZE 15 BY .67 AT ROW 15.52 COL 58.2
          FONT 4
     RECT-30 AT ROW 15.86 COL 57
     " Total of" VIEW-AS TEXT
          SIZE 8.8 BY .67 AT ROW 17.76 COL 58.2
          FONT 4
     " Previous Year" VIEW-AS TEXT
          SIZE 14.8 BY .67 AT ROW 17.76 COL 86.2
          FONT 4
     " Current Year" VIEW-AS TEXT
          SIZE 14 BY .67 AT ROW 17.76 COL 105.2
          FONT 4
     Btn-RECT AT ROW 19.81 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.4 BY 20.95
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
         TITLE              = "Insurance Companies"
         COLUMN             = 10.4
         ROW                = 2.86
         HEIGHT             = 20.95
         WIDTH              = 125.4
         MAX-HEIGHT         = 20.95
         MAX-WIDTH          = 125.4
         VIRTUAL-HEIGHT     = 20.95
         VIRTUAL-WIDTH      = 125.4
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW TEXT-16 MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX INSURCO.Accept IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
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
                "INSURCO-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "INSURCO-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN INSURCO.Capital IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-FORMAT                                             */
/* SETTINGS FOR TOGGLE-BOX INSURCO.Cede IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN INSURCO.CessionGroup IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN INSURCO.CessionOrder IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-FORMAT                                             */
/* SETTINGS FOR FILL-IN INSURCO.CoNotes IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR FILL-IN INSURCO.GroupName IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR EDITOR LC_InsName IN FRAME MAIN-FRAME
   1 3                                                                  */
ASSIGN 
       LC_InsName:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 1.

/* SETTINGS FOR RADIO-SET INSURCO.Morality IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR FILL-IN INSURCO.PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       INSURCO.PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-29 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-30 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET INSURCO.Technicality IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FILL-IN INSURCO.TotAccClaims[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN INSURCO.TotAccClaims[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN INSURCO.TotAccepted[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN INSURCO.TotAccepted[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN INSURCO.TotBalance IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN INSURCO.TotCeded[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN INSURCO.TotCeded[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN INSURCO.YearEst IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL EXP-FORMAT                                   */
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
     _TblList          = "ims.INSURCO,ims.PERSONS OF ims.INSURCO"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.INSURCO.PIN
"INSURCO.PIN" "PIN" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "Insurance Company" "X(40)" "character" ? ? 4 ? ? ? no ?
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


&Scoped-define SELF-NAME Bn_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Accounts MAIN-WIN
ON CHOOSE OF Bn_Accounts IN FRAME MAIN-FRAME /* Current Accounts */
DO:
  FIND PERSONS WHERE PERSONS.PIN = INSURCO.PIN NO-LOCK NO-ERROR.
  IF AVAILABLE PERSONS THEN DO:
     LR_Persons = RECID(PERSONS).
     RUN Hide_Frames.
     RUN acc\gl\accounts.w (LR_Persons, MAIN-WIN).
     RUN Show_MAIN_FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FaCessions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FaCessions MAIN-WIN
ON CHOOSE OF Bn_FaCessions IN FRAME MAIN-FRAME /* Facultative Cessions */
DO:
  DEF VAR LI_PIN AS INT NO-UNDO.
  IF CAN-FIND(FIRST FACESS WHERE FACESS.PIN = INSURCO.PIN) THEN DO:
     LI_PIN = INSURCO.PIN.
     RUN insur\facess.w (LI_PIN, MAIN-WIN).
  END.
  ELSE DO:
     MESSAGE "No Facultative Cessions exist for R/I Co."
        VIEW-AS ALERT-BOX INFORMATION.
  END.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facultative
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facultative MAIN-WIN
ON CHOOSE OF Bn_Facultative IN FRAME MAIN-FRAME /* Facultative Strategies */
DO:
  DEF VAR LI_PIN AS INT NO-UNDO.
  LI_PIN = INSURCO.PIN.
  RUN Hide_Frames.
  RUN insur\re\facult-i.w (LI_PIN, MAIN-WIN).
  RUN Show_MAIN_FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Treaties
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Treaties MAIN-WIN
ON CHOOSE OF Bn_Treaties IN FRAME MAIN-FRAME /* Securities in R/I Path */
DO:
  DEF VAR LI_PIN AS INT NO-UNDO.
  LI_PIN = INSURCO.PIN.
  RUN Hide_Frames.
  RUN insur\re\InsSecur.w (LI_PIN, MAIN-WIN).
  RUN Show_MAIN_FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
   {incl/tm-kclm.i}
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
   RUN Open_Query.
   REPOSITION MAIN-BRW TO RECID MAIN-REC.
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
   {incl/tm-okm.i}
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


&Scoped-define SELF-NAME INSURCO.Cede
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.Cede MAIN-WIN
ON VALUE-CHANGED OF INSURCO.Cede IN FRAME MAIN-FRAME /* Cede Business */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      ASSIGN INSURCO.CessionGroup = "_"
             INSURCO.CessionOrder = 99
             INSURCO.CessionGroup:SCREEN-VALUE = "_"
             INSURCO.CessionOrder:SCREEN-VALUE = "99"
             INSURCO.CessionGroup:SENSITIVE = no
             INSURCO.CessionOrder:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN INSURCO.CessionGroup:SENSITIVE = yes
             INSURCO.CessionOrder:SENSITIVE = yes.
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
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     RUN DELETE_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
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
     RUN ADD_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     RUN EDIT_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     RUN VIEW_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LC_InsName = {incl\FullName.i}
             LC_InsName:SCREEN-VALUE = LC_InsName.
   END.
   ELSE DO:
      ASSIGN Bn_Accounts:SENSITIVE = no
             Bn_Facultative:SENSITIVE = no
             Bn_Treaties:SENSITIVE = no
             Bn_FaCessions:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INSURCO.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.PIN MAIN-WIN
ON ENTRY OF INSURCO.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
   ASSIGN Bn_Accounts:SENSITIVE = no
          Bn_Facultative:SENSITIVE = no
          Bn_Treaties:SENSITIVE = no
          Bn_FaCessions:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.PIN MAIN-WIN
ON HELP OF INSURCO.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_iNSName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  &SCOPED-DEFINE NO-ASSIGN         yes
  &SCOPED-DEFINE DEF-FILTER        "I"
  &SCOPED-DEFINE ADD-NEW           yes
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
  &UNDEFINE NO-ASSIGN
  &UNDEFINE DEF-FILTER
  &UNDEFINE ADD-NEW
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.PIN MAIN-WIN
ON LEAVE OF INSURCO.PIN IN FRAME MAIN-FRAME /* PIN */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE MAIN-BUFFER.PIN = INTEGER({&SELF-NAME}:SCREEN-VALUE)
  &SCOPED-DEFINE DESC-FIELD        LC_InsName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\TM-MUNIQ.i}
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  FIND PERSONS WHERE PERSONS.PIN = INSURCO.PIN NO-LOCK NO-ERROR.
  IF AVAILABLE PERSONS THEN DO:
     LC_InsName:SCREEN-VALUE = {incl\FullName.i}.
     IF PERSONS.Gender <> "I" THEN DO:
        Message {incl\FullName.i} + " must be an INSURANCE Co."
           VIEW-AS ALERT-BOX.
        RETURN NO-APPLY.
     END.
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "Insurance Co. Status Must Be NORMAL."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  &UNDEFINE MAIN-UNIQUE
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INSURCO.YearEst
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.YearEst MAIN-WIN
ON ENTRY OF INSURCO.YearEst IN FRAME MAIN-FRAME /* Established in */
DO:
   ASSIGN Bn_Accounts:SENSITIVE = no
          Bn_Facultative:SENSITIVE = no
          Bn_Treaties:SENSITIVE = no
          Bn_FaCessions:SENSITIVE = no.
   APPLY "VALUE-CHANGED" TO INSURCO.Cede.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library           */

{insur\re\insurco.msc}              /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_InsName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE INSURCO THEN 
    DISPLAY INSURCO.PIN INSURCO.YearEst INSURCO.Capital INSURCO.GroupName 
          INSURCO.Morality INSURCO.Technicality INSURCO.Cede 
          INSURCO.CessionGroup INSURCO.CessionOrder INSURCO.Accept 
          INSURCO.CoNotes INSURCO.TotAccepted[1] INSURCO.TotAccepted[2] 
          INSURCO.TotAccClaims[1] INSURCO.TotAccClaims[2] INSURCO.TotCeded[1] 
          INSURCO.TotCeded[2] INSURCO.TotBalance 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
         LC_InsName Bn_Facultative Bn_FaCessions Bn_Treaties Bn_Accounts 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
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

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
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
--------------------------------------------------------------------------------*/

  {incl\TM-IPUB1.i}
  IF MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN Bn_Accounts:SENSITIVE = (ENTRY(1,Bn_Accounts:PRIVATE-DATA) = "1")
            Bn_Facultative:SENSITIVE = (ENTRY(1,Bn_Facultative:PRIVATE-DATA) = "1")
            Bn_Treaties:SENSITIVE = (ENTRY(1,Bn_Treaties:PRIVATE-DATA) = "1")
            Bn_FaCessions:SENSITIVE = (ENTRY(1,Bn_FaCessions:PRIVATE-DATA) = "1").
  ELSE
     ASSIGN Bn_Accounts:SENSITIVE = no
            Bn_Facultative:SENSITIVE = no
            Bn_Treaties:SENSITIVE = no
            Bn_FaCessions:SENSITIVE = no.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


