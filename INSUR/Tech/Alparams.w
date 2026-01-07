&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  util\SysIni.w
      PURPOSE:  System Parameters
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil Salloum
      CREATED:  October 1st, 1995
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ALPARAMS
&SCOPED-DEFINE MAIN-TABLE       ALPARAMS
&SCOPED-DEFINE MAIN-KEY         ALPARAMS.ParamKey
&SCOPED-DEFINE MAIN-LOG         "System Parameter: " + string(ALPARAMS.ParamKey)
&SCOPED-DEFINE MAIN-WHERE       WHERE ALPARAMS.VarHIDDEN = NO OR GL_Develop
&SCOPED-DEFINE MAIN-BY-1        BY ALPARAMS.Order
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     ALPARAMS.ParamKey LC_Type ALPARAMS.ProgName ALPARAMS.RelatedKey ALPARAMS.VarFormat
&SCOPED-DEFINE MKL              ALPARAMS.VarID Alparams.Category
&SCOPED-DEFINE MKOFF            ALPARAMS.VarID:SENSITIVE = no LC_Type:SENSITIVE = no Alparams.Category:sensitive = no
&SCOPED-DEFINE M-ANXT-P         ALPARAMS.VarID
&SCOPED-DEFINE M-NXT-P          ALPARAMS.VarDesc
&SCOPED-DEFINE M-DEL-MSG        {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"

/* DQ-CHANGE - The MAIN-VALIDATE is an include file for TABLE Validation
   on OK Button, UNCOMMENT and use if REQUIRED...
&SCOPED-DEFINE MAIN-VALIDATE    
*/

/* DQ-CHANGE - The MANDATORY-LIST is a SPACE separated list of fields WITHOUT
   the Table-Name PREFIX in the MAIN-UPDATE-FRAME that must not be left empty 
   when OK Button is Pressed */
&SCOPED-DEFINE MANDATORY-LIST     ALPARAMS.VarID

/* DQ-CHANGE - The CALCULATOR-LIST is a COMMA separated list of NUMERIC fields 
   where HELP will invoke the util\Calc.w program
&SCOPED-DEFINE CALCULATOR-LIST */

/* DQ-CHANGE - The CALENDAR-LIST is a COMMA separated list of DATE fields 
   where HELP will invoke the util\Calendar.w program */
/* &SCOPED-DEFINE CALENDAR-LIST     */

/* DQ-CHANGE - The CAPS-LIST is a COMMA separated list of fields in 
   the MAIN-UPDATE-FRAME that will be changed to CAPS on ANY PRINTABLE */
/*&SCOPED-DEFINE CAPS-LIST       */


/* DQ-CHANGE - The RETURN-LIST is a COMMA separated list of fields of type
   CHECKBOX, RADIO-BUTTONS or COMBO-BOX that will move ON RETURN */
&SCOPED-DEFINE RETURN-LIST    LC_Type, LL_Value, ALPARAMS.Category, ALPARAMS.VarHidden



/* PARAMETERS DEFINITIONS:                                                    */

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                    /* B_ORDER Disabled */
       LC_ORDLST_MAIN        = ",1".

DEF BUFFER B-ALPARAMS FOR ALPARAMS.
DEF VAR LC_Fchr AS CHAR INIT "X(30)" NO-UNDO.
DEF VAR LC_Fint AS CHAR INIT ">>>,>>>9" NO-UNDO.
DEF VAR LC_Fdec AS CHAR INIT ">>>,>>>9.99" NO-UNDO.
DEF VAR LC_Fdat AS CHAR INIT "99/99/9999" NO-UNDO.
DEF VAR LC_Flog AS CHAR INIT "yes/no" NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ALPARAMS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ALPARAMS.Order ALPARAMS.VarDesc ~
ALPARAMS.VarID 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ALPARAMS ~
      WHERE ALPARAMS.VarHidden = NO OR GL_Develop NO-LOCK ~
    BY ALPARAMS.Order.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ALPARAMS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ALPARAMS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW LC_Usage 
&Scoped-Define DISPLAYED-OBJECTS LC_Usage 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 ALPARAMS.Order ALPARAMS.VarDesc ALPARAMS.VarHidden ~
ALPARAMS.ParamUsage 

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
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE VARIABLE LC_Usage AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 109.2 BY 6.43 TOOLTIP "Parameter Description"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.2 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 39.4 BY 1.24
     BGCOLOR 5 FGCOLOR 15 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 109.2 BY 1.76.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "gui/pvfirst":U
     IMAGE-DOWN FILE "gui/pvfirstd":U
     IMAGE-INSENSITIVE FILE "gui/pvfirstx":U
     LABEL "First":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "gui/pvlast":U
     IMAGE-DOWN FILE "gui/pvlastd":U
     IMAGE-INSENSITIVE FILE "gui/pvlastx":U
     LABEL "Last":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "gui/pvforw":U
     IMAGE-DOWN FILE "gui/pvforwd":U
     IMAGE-INSENSITIVE FILE "gui/pvforwx":U
     LABEL "Next":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "gui/pvback":U
     IMAGE-DOWN FILE "gui/pvbackd":U
     IMAGE-INSENSITIVE FILE "gui/pvbackx":U
     LABEL "Previous":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     FONT 4.

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "gui/pvmark":U
     IMAGE-DOWN FILE "gui/pvmarkd":U
     IMAGE-INSENSITIVE FILE "gui/pvmark":U
     LABEL "Help":L 
     SIZE 6.4 BY 1.24.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.24
     FONT 4.

DEFINE VARIABLE LC_Value AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN 
     SIZE 32 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Value AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 27.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Value AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Character", "Chr",
"Integer", "Int",
"Decimal", "Dec",
"Date", "Dat",
"Logical", "Log"
     SIZE 14 BY 4.1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.8 BY 7.81.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 62.4 BY 7.81.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 109.8 BY 1.86.

DEFINE VARIABLE LL_Value AS LOGICAL INITIAL no 
     LABEL "yes/no":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     FONT 4.

DEFINE BUTTON B_Help_ORDER DEFAULT 
     LABEL "Help":L 
     SIZE 8.4 BY 1.24
     FONT 4.

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.24
     FONT 4.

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
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ALPARAMS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ALPARAMS.Order COLUMN-LABEL " Order" FORMAT "X(10)"
      ALPARAMS.VarDesc COLUMN-LABEL " Parameter Description" COLUMN-FONT 4
      ALPARAMS.VarID COLUMN-LABEL " Variable ID" FORMAT "X(32)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 109.2 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 19.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 54 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 28.6 ROW 3.43
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     ALPARAMS.ParamKey AT ROW 1.19 COL 15 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13.6 BY 1
          BGCOLOR 15 FGCOLOR 4 
     ALPARAMS.VarID AT ROW 1.19 COL 43.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 38 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ALPARAMS.Order AT ROW 1.19 COL 90.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 18.8 BY 1 TOOLTIP "Order"
          FGCOLOR 1 FONT 4
     ALPARAMS.VarDesc AT ROW 2.43 COL 15 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 94 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ALPARAMS.Category AT ROW 4.29 COL 3.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Header", "H":U,
"Field", "F":U,
"List", "L":U,
"Table", "T":U,
"Table Element", "E":U
          SIZE 18.2 BY 4.1
          FGCOLOR 1 FONT 4
     ALPARAMS.VarHidden AT ROW 4.29 COL 52
          VIEW-AS TOGGLE-BOX
          SIZE 11.2 BY .62
          FGCOLOR 1 FONT 4
     LC_Type AT ROW 4.29 COL 67.2 HELP
          "Select Parameter Type" NO-LABEL
     ALPARAMS.RelatedKey AT ROW 9.1 COL 47.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ALPARAMS.VarFormat AT ROW 9.1 COL 74.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Format"
          VIEW-AS FILL-IN 
          SIZE 32 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LD_Value AT ROW 10.24 COL 74.4 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LL_Value AT ROW 10.24 COL 76.4 HELP
          "Set to Indicate Yes."
     LI_Value AT ROW 10.24 COL 74.4 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Value AT ROW 10.24 COL 74.4 COLON-ALIGNED HELP
          "Enter Character Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_Date AT ROW 10.24 COL 74.4 COLON-ALIGNED HELP
          "Enter Date Value" NO-LABEL DEBLANK  AUTO-RETURN 
     ALPARAMS.ProgName AT ROW 10.29 COL 12 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Program"
          VIEW-AS FILL-IN 
          SIZE 49 BY 1
          BGCOLOR 15 FGCOLOR 1 
     ALPARAMS.ParamUsage AT ROW 12.14 COL 2.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 109.8 BY 7.33
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 20 COL 5 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 20 COL 19.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 20 COL 76.8
     BN_Prev_Main AT ROW 20 COL 83.4
     BN_Next_Main AT ROW 20 COL 90
     BN_Last_Main AT ROW 20 COL 96.4
     B_HELP_MAIN AT ROW 20 COL 103.4 HELP
          "Help"
     RECT-8 AT ROW 19.71 COL 2.6
     " Category" VIEW-AS TEXT
          SIZE 10.2 BY .62 AT ROW 3.57 COL 3
          FONT 4
     "Initial:" VIEW-AS TEXT
          SIZE 7.4 BY .71 AT ROW 10.38 COL 69
     " Type" VIEW-AS TEXT
          SIZE 6.6 BY .62 AT ROW 3.57 COL 66.4
          FONT 4
     RECT-23 AT ROW 3.91 COL 1.8
     RECT-22 AT ROW 3.91 COL 65.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 113.4 BY 21.67
         FONT 8
         TITLE "Advanced Life Products Parameter":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 14.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 87.4 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 93.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 99.4 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 105.2 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.57 COL 84.6 NO-LABEL
     MAIN-BRW AT ROW 3.1 COL 2.4 HELP
          "Defined Life Parameters"
     LC_Usage AT ROW 15.76 COL 2.4 HELP
          "Parameter Usage" NO-LABEL
     TOOLBAR-RECT AT ROW 1.19 COL 2.4
     RECT-21 AT ROW 1.43 COL 37
     " Advanced Life Parameters" VIEW-AS TEXT
          SIZE 37.4 BY 1.05 AT ROW 1.52 COL 38.2
          BGCOLOR 5 FGCOLOR 14 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 113.4 BY 21.67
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
         TITLE              = "Advanced Life Products Parameters"
         COLUMN             = 20.4
         ROW                = 4.95
         HEIGHT             = 21.67
         WIDTH              = 113.4
         MAX-HEIGHT         = 21.67
         MAX-WIDTH          = 113.4
         VIRTUAL-HEIGHT     = 21.67
         VIRTUAL-WIDTH      = 113.4
         RESIZE             = no
         SCROLL-BARS        = no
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
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "ALPARAMS-MAIN".

ASSIGN 
       LC_Usage:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-21 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "ALPARAMS-FORM".

/* SETTINGS FOR RADIO-SET LC_Type IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Value IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Value IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_Value IN FRAME MAIN-UPDATE-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR TOGGLE-BOX LL_Value IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ALPARAMS.Order IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPARAMS.ParamKey IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR ALPARAMS.ParamUsage IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       ALPARAMS.ParamUsage:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN ALPARAMS.ProgName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ALPARAMS.RelatedKey IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ALPARAMS.VarDesc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPARAMS.VarFormat IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR TOGGLE-BOX ALPARAMS.VarHidden IN FRAME MAIN-UPDATE-FRAME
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
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.ALPARAMS"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.ALPARAMS.Order|yes"
     _Where[1]         = "ALPARAMS.VarHidden = NO OR GL_Develop"
     _FldNameList[1]   > ims.ALPARAMS.Order
"Order" " Order" "X(10)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.ALPARAMS.VarDesc
"VarDesc" " Parameter Description" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.ALPARAMS.VarID
"VarID" " Variable ID" "X(32)" "character" ? ? 4 ? ? ? no ?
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Advanced Life Products Parameter */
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
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
   RUN AdjustFrame.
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
   IF LC_Action = "View" THEN DO:
      RUN AdjustFrame.
      DISPLAY LC_Type
              /*
              CODES.Code_Status  WHEN GL_Develop
              CODES.Protected    WHEN GL_Develop
              */
          WITH FRAME MAIN-UPDATE-FRAME.

      DISABLE LI_Value LD_Value LL_Value LC_Value LD_Date
         WITH FRAME MAIN-UPDATE-FRAME.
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
   RUN PrintParams.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ALPARAMS.Category
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALPARAMS.Category MAIN-WIN
ON VALUE-CHANGED OF ALPARAMS.Category IN FRAME MAIN-UPDATE-FRAME /* Category */
DO:
   assign {&self-name}.
   ASSIGN ALPARAMS.RelatedKey:SENSITIVE = INDEX("TE", {&self-name}) > 0
          ALPARAMS.ProgName:SENSITIVE   = INDEX("LT", {&self-name}) > 0
          LC_TYPE:SENSITIVE = LC_Action = "Add" and INDEX("TH", {&self-name}) = 0
          ALPARAMS.VarFormat:SENSITIVE  = INDEX("TH", {&self-name}) = 0
          .
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type MAIN-WIN
ON VALUE-CHANGED OF LC_Type IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN LC_Type.
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_Usage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Usage MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF LC_Usage IN FRAME MAIN-FRAME
DO:
   IF NOT GL_Develop THEN RETURN NO-APPLY.
   RUN UpdateUsage.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LC_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Value MAIN-WIN
ON LEAVE OF LC_Value IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date MAIN-WIN
ON LEAVE OF LD_Date IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value MAIN-WIN
ON LEAVE OF LD_Value IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Value MAIN-WIN
ON LEAVE OF LI_Value IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Value MAIN-WIN
ON VALUE-CHANGED OF LL_Value IN FRAME MAIN-UPDATE-FRAME /* yes/no */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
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
   IF AVAILABLE alparams THEN DO:
      ASSIGN B_Edit:SENSITIVE   = GL_Develop OR GL_Admin
             B_Add:SENSITIVE    = GL_Develop
             B_Delete:SENSITIVE = GL_Develop
             B_Reports:SENSITIVE = GL_Develop OR (ENTRY(1,B_Reports:PRIVATE-DATA) = "1")
             LC_Usage = alparams.ParamUsage.
      DISPLAY LC_Usage WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ALPARAMS.Order
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALPARAMS.Order MAIN-WIN
ON LEAVE OF ALPARAMS.Order IN FRAME MAIN-UPDATE-FRAME /* Order */
DO:
   
/*
   FIND B-ALPARAMS WHERE B-ALPARAMS.Order = ALPARAMS.Order:SCREEN-VALUE NO-LOCK NO-ERROR.
   IF AVAILABLE B-ALPARAMS THEN ALPARAMS.Order:SCREEN-VALUE = "".
   ASSIGN {&SELF-NAME}.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ALPARAMS.ProgName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALPARAMS.ProgName MAIN-WIN
ON LEAVE OF ALPARAMS.ProgName IN FRAME MAIN-UPDATE-FRAME /* Program */
DO:
  assign {&self-name}.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ALPARAMS.RelatedKey
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALPARAMS.RelatedKey MAIN-WIN
ON LEAVE OF ALPARAMS.RelatedKey IN FRAME MAIN-UPDATE-FRAME /* Related Key */
DO:
  FIND B-ALPARAMS WHERE B-ALPARAMS.PARAMKEY = INT({&self-name}:SCREEN-VALUE) NO-LOCK NO-ERROR.
  IF NOT AVAILABLE B-ALPARAMS THEN {&self-name}:SCREEN-VALUE = "0".
  CASE ALPARAMS.Category:
       WHEN "E" THEN IF B-ALPARAMS.Category <> "T" THEN {&self-name}:SCREEN-VALUE = "0".
       WHEN "T" THEN IF B-ALPARAMS.Category <> "L" THEN {&self-name}:SCREEN-VALUE = "0".
  END.
  assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ALPARAMS.VarDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALPARAMS.VarDesc MAIN-WIN
ON ENTRY OF ALPARAMS.VarDesc IN FRAME MAIN-UPDATE-FRAME /* Description */
DO:
   ASSIGN LC_Value:VISIBLE  = no
          LD_Date:VISIBLE   = no
          LD_Value:VISIBLE  = no
          LI_Value:VISIBLE  = no
          LL_Value:VISIBLE  = no.
   APPLY "VALUE-CHANGED" TO Alparams.Category.
   /*
   RUN AdjustFrame.
   ASSIGN LC_Type:SENSITIVE = (LC_Action = "Add")
          alparams.VarFormat:SENSITIVE = yes
          .
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ALPARAMS.VarFormat
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALPARAMS.VarFormat MAIN-WIN
ON LEAVE OF ALPARAMS.VarFormat IN FRAME MAIN-UPDATE-FRAME /* Format */
DO:
  assign {&self-name}.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ALPARAMS.VarID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALPARAMS.VarID MAIN-WIN
ON ENTRY OF ALPARAMS.VarID IN FRAME MAIN-UPDATE-FRAME /* Variable ID */
DO:
   ASSIGN LC_Value:VISIBLE  = no
          LD_Date:VISIBLE   = no
          LD_Value:VISIBLE  = no
          LI_Value:VISIBLE  = no
          LL_Value:VISIBLE  = no.
   APPLY "VALUE-CHANGED" TO Alparams.Category.
   /* 
   RUN AdjustFrame.
   ASSIGN LC_Type:SENSITIVE = (LC_Action = "Add")
          alparams.VarFormat:SENSITIVE = yes
          .
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ALPARAMS.VarID MAIN-WIN
ON LEAVE OF ALPARAMS.VarID IN FRAME MAIN-UPDATE-FRAME /* Variable ID */
DO:
  FIND B-ALPARAMS WHERE B-ALPARAMS.VarId = ALPARAMS.VarId:SCREEN-VALUE NO-LOCK NO-ERROR.
  IF AVAILABLE B-ALPARAMS THEN ALPARAMS.VarId:SCREEN-VALUE = "".
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
   
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library  */
{incl\TM-IPLib.i}                   /* ONE-TABLE TEMPLATE Library  */

{insur\tech\ALPARAMS.msc}                   /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustFrame MAIN-WIN 
PROCEDURE AdjustFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF LC_Action <> "Add" THEN 
      LC_WORK = alparams.VarInitial.
   ELSE
      LC_WORK = "".   
   CASE LC_Type:
        WHEN "Chr" THEN DO:
             DISABLE LI_Value LD_Value LL_Value LD_Date.
             HIDE    LI_Value LD_Value LL_Value LD_Date.
             IF ALPARAMS.VarFormat <> "" THEN LC_Value:format = ALPARAMS.VarFormat.
                                         ELSE LC_Value:format = LC_Fchr.
             ASSIGN LC_Value:VISIBLE       = yes
                    LC_Value               = IF LC_Action = "Add" THEN "" ELSE LC_WORK
                    LC_Value:SENSITIVE     = NOT (LC_Action = "View" or ALPARAMS.Category = "T")
                    LC_Value:SCREEN-VALUE  = LC_Value.
         END.
        WHEN "Int" THEN DO:
             DISABLE LD_Value LC_Value LL_Value LD_Date.
             HIDE   LD_Value LC_Value LL_Value LD_Date.
             IF ALPARAMS.VarFormat <> "" THEN LI_Value:format = ALPARAMS.VarFormat.
                                         ELSE LI_Value:format = LC_Fint.
             ASSIGN LI_Value:VISIBLE   = yes
                    LI_Value           = IF LC_Action = "Add" THEN 0 ELSE INTEGER(LC_WORK)
                    LI_Value:SENSITIVE = NOT (LC_Action = "View" or ALPARAMS.Category = "T")
                    LI_Value:SCREEN-VALUE  = LC_WORK.
         END.
        WHEN "Dec" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Date.
             HIDE    LI_Value LC_Value LL_Value LD_Date.
             IF ALPARAMS.VarFormat <> "" THEN LD_Value:format = ALPARAMS.VarFormat.
                                         ELSE LD_Value:format = LC_Fdec.
             ASSIGN LD_Value:VISIBLE   = yes
                    LD_Value           = IF LC_Action = "Add" THEN 0 ELSE DECIMAL(LC_WORK)
                    LD_Value:SENSITIVE = NOT (LC_Action = "View" or ALPARAMS.Category = "T")
                    LD_Value:SCREEN-VALUE  = LC_Work.
         END.
        WHEN "Dat" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Value.
             HIDE    LI_Value LC_Value LL_Value LD_Value.
             IF ALPARAMS.VarFormat <> "" THEN LD_Date:format = ALPARAMS.VarFormat.
                                         ELSE LD_Date:format = LC_Fdat.
             ASSIGN LD_Date:VISIBLE   = yes
                    LD_Date           = IF LC_Action = "Add" THEN ? ELSE DATE(LC_WORK)
                    LD_Date:SENSITIVE = NOT (LC_Action = "View" or ALPARAMS.Category = "T")
                    LD_Date:SCREEN-VALUE  = STRING(LD_Date,"99/99/9999").
         END.
        WHEN "Log" THEN DO:
             DISABLE LI_Value LC_Value LD_Value LD_Date.
             HIDE    LI_Value LC_Value LD_Value LD_Date.
/*             IF ALPARAMS.VarFormat <> "" THEN LL_Value:format = ALPARAMS.VarFormat.
 *                                          ELSE LL_Value:format = LC_Flog.*/
             ASSIGN LL_Value:VISIBLE   = yes
                    LL_Value           = (IF LC_WORK = "yes" THEN yes ELSE no)
                    LL_Value:SENSITIVE = NOT (LC_Action = "View" or ALPARAMS.Category = "T")
                    LL_Value:SCREEN-VALUE  = STRING(LL_Value,"yes/no").
         END.
   END CASE.
END.  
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
  DISPLAY LC_Usage 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW LC_Usage 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Type LL_Value 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ALPARAMS THEN 
    DISPLAY ALPARAMS.ParamKey ALPARAMS.VarID ALPARAMS.Order ALPARAMS.VarDesc 
          ALPARAMS.Category ALPARAMS.VarHidden ALPARAMS.RelatedKey 
          ALPARAMS.VarFormat ALPARAMS.ProgName ALPARAMS.ParamUsage 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ALPARAMS.VarID ALPARAMS.Order ALPARAMS.VarDesc ALPARAMS.Category 
         ALPARAMS.VarHidden ALPARAMS.ParamUsage B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintParams MAIN-WIN 
PROCEDURE PrintParams :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END. 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateUsage MAIN-WIN 
PROCEDURE UpdateUsage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN util\InpEdit.w ("Parameter Usage",
                       "Enter why and how this Parameter is being used in IMS.2",
                       INPUT-OUTPUT LC_Usage,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
   FIND b-alparams WHERE RECID(b-alparams) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE b-alparams THEN DO:
      b-alparams.ParamUsage = LC_Usage.
      FIND b-alparams WHERE RECID(b-alparams) = MAIN-REC NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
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

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


