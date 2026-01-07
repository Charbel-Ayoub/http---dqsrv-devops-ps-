&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\prod\ALParams.w
      PURPOSE:  System Parameters
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  A. El-Khoury
      CREATED:  1st, 2002
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           UWQSTION

&SCOPED-DEFINE MAIN-TABLE       UWQSTION
&SCOPED-DEFINE MAIN-KEY         UWQSTION.QS_CODE
&SCOPED-DEFINE MAIN-KEY1        UWQSTION.QS_SCODE
&SCOPED-DEFINE MAIN-LOG         "UW " + UWQSTION.UR_CODE + " Questions: " + UWQSTION.QS_CODE + " " + UWQSTION.QS_SCODE
&SCOPED-DEFINE MAIN-WHERE       WHERE UWQSTION.UR_CODE = PC_URCODE
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     true
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE MKL              {&MAIN-KEY} {&MAIN-KEY1}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no {&MAIN-KEY1}:SENSITIVE = no
&SCOPED-DEFINE M-ANXT-P         {&MAIN-KEY}
&SCOPED-DEFINE M-NXT-P          UWQSTION.QS_Desc
&SCOPED-DEFINE M-DEL-MSG        {&MAIN-LOG} SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MAIN-VALIDATE    INSUR\RE\UWQSTION.vld

/* DQ-CHANGE - The MAIN-VALIDATE is an include file for TABLE Validation
   on OK Button, UNCOMMENT and use if REQUIRED...
&SCOPED-DEFINE MAIN-VALIDATE    
*/

/* DQ-CHANGE - The MANDATORY-LIST is a SPACE separated list of fields WITHOUT
   the Table-Name PREFIX in the MAIN-UPDATE-FRAME that must not be left empty 
   when OK Button is Pressed */
/*&SCOPED-DEFINE MANDATORY-LIST     */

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
&SCOPED-DEFINE RETURN-LIST    LC_Type, LL_Value, UWQSTION.QS_HIDDEN



/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER  PC_URCODE   AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_URCODE   AS CHAR INIT "M" NO-UNDO.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                    /* B_ORDER Disabled */
       LC_ORDLST_MAIN        = ",1".

DEF BUFFER B-UWQSTION FOR UWQSTION.
DEF VAR LC_Fchr AS CHAR INIT "X(30)" NO-UNDO.
DEF VAR LC_Fint AS CHAR INIT ">>>,>>>9" NO-UNDO.
DEF VAR LC_Fdec AS CHAR INIT ">>>,>>>9.99" NO-UNDO.
DEF VAR LC_Fdat AS CHAR INIT "99/99/9999" NO-UNDO.
DEF VAR LC_Flog AS CHAR INIT "yes/no" NO-UNDO.
DEF VAR lr_alp  as recid no-undo.
DEF VAR LC_QSTYPE AS CHAR INIT "MQ,SQ" NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ims.UWQSTION

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW QS_CODE + "-" + QS_SCODE ~
(IF (QS_SCODE = "00") THEN ("") ELSE ("     ")) + QS_DESC ~
ims.UWQSTION.QS_Type ims.UWQSTION.QS_Format 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.UWQSTION ~
      WHERE UWQSTION.UR_Code = PC_URCODE NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.UWQSTION ~
      WHERE UWQSTION.UR_Code = PC_URCODE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.UWQSTION
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.UWQSTION


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete Bn_Duplicate ~
B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS FC_URCODE 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL 
&Scoped-define List-2 ims.UWQSTION.QS_HIDDEN ims.UWQSTION.QS_DESC ~
ims.UWQSTION.QS_FDESC ims.UWQSTION.QS_ADESC LC_Type ims.UWQSTION.QS_Format ~
ims.UWQSTION.QS_COND ims.UWQSTION.QS_Prog ims.UWQSTION.QS_LIST 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Duplicate 
     IMAGE-UP FILE "icons/copy_u":U
     IMAGE-DOWN FILE "icons/copy_d":U
     IMAGE-INSENSITIVE FILE "icons/copy_h":U
     LABEL "Duplicate Parameter":L 
     SIZE 5.6 BY 1.38
     FONT 8.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE FC_URCODE AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 99.4 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.2 BY 1.05
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 27.8 BY 1.24
     BGCOLOR 5 FGCOLOR 15 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.8 BY 1.76.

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
          "Group", "Grp",
"Character", "Chr",
"Integer", "Int",
"Decimal", "Dec",
"Date", "Dat",
"Logical", "Log"
     SIZE 14.2 BY 4.62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.4 BY 5.38.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 55.6 BY 2.81.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 97 BY 1.86.

DEFINE VARIABLE LL_Value AS LOGICAL INITIAL no 
     LABEL "yes/no":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13 BY 1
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
      ims.UWQSTION SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      QS_CODE + "-" + QS_SCODE COLUMN-LABEL "Code" FORMAT "X(5)":U
      (IF (QS_SCODE = "00") THEN ("") ELSE ("     ")) + QS_DESC COLUMN-LABEL "Question" FORMAT "X(50)":U
      ims.UWQSTION.QS_Type FORMAT "X(3)":U
      ims.UWQSTION.QS_Format FORMAT "X(30)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 99.2 BY 20.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     ims.UWQSTION.QS_CODE AT ROW 1.14 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1
          BGCOLOR 15 FGCOLOR 4 FONT 4
     ims.UWQSTION.QS_Scode AT ROW 1.14 COL 21.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6.4 BY 1
          BGCOLOR 15 FGCOLOR 4 FONT 4
     ims.UWQSTION.QS_HIDDEN AT ROW 1.52 COL 85
          LABEL "Hidden"
          VIEW-AS TOGGLE-BOX
          SIZE 11.6 BY .86
          FGCOLOR 1 FONT 4
     ims.UWQSTION.QS_DESC AT ROW 2.52 COL 16 NO-LABEL
          VIEW-AS EDITOR
          SIZE 84.2 BY 3.14
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.UWQSTION.QS_FDESC AT ROW 5.76 COL 16 NO-LABEL
          VIEW-AS EDITOR
          SIZE 84.6 BY 3.1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.UWQSTION.QS_ADESC AT ROW 9.1 COL 16 NO-LABEL
          VIEW-AS EDITOR
          SIZE 84.6 BY 3.1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_Type AT ROW 12.86 COL 18.2 HELP
          "Select Parameter Type" NO-LABEL
     ims.UWQSTION.QS_Format AT ROW 15.24 COL 61.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 32 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_Value AT ROW 16.48 COL 61.8 COLON-ALIGNED HELP
          "Enter Character Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_Value AT ROW 16.48 COL 61.8 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_Date AT ROW 16.48 COL 61.8 COLON-ALIGNED HELP
          "Enter Date Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Value AT ROW 16.48 COL 61.8 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LL_Value AT ROW 16.52 COL 65 HELP
          "Set to Indicate Yes."
     ims.UWQSTION.QS_COND AT ROW 18.29 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 62 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.UWQSTION.QS_Prog AT ROW 19.43 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Program"
          VIEW-AS FILL-IN 
          SIZE 62 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     ims.UWQSTION.QS_LIST AT ROW 20.76 COL 16.4 NO-LABEL
          VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
          SIZE 82 BY 3.38
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 24.62 COL 5.4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 24.62 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 24.76 COL 65.2
     BN_Prev_Main AT ROW 24.76 COL 71.8
     BN_Next_Main AT ROW 24.76 COL 78.4
     BN_Last_Main AT ROW 24.76 COL 84.8
     B_HELP_MAIN AT ROW 24.76 COL 91.8 HELP
          "Help"
     RECT-22 AT ROW 12.43 COL 16
     RECT-23 AT ROW 15 COL 45.2
     RECT-8 AT ROW 24.33 COL 3
     "List:" VIEW-AS TEXT
          SIZE 5.4 BY .67 AT ROW 20.91 COL 11
     "Question:" VIEW-AS TEXT
          SIZE 10.8 BY .67 AT ROW 2.62 COL 5
     " Type" VIEW-AS TEXT
          SIZE 5.8 BY .62 AT ROW 12.19 COL 18.6
          FONT 4
     "Arabic:" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 9.1 COL 7
     "Right Answer:" VIEW-AS TEXT
          SIZE 16 BY .71 AT ROW 16.67 COL 47.8
     "Frensh:" VIEW-AS TEXT
          SIZE 9 BY .67 AT ROW 5.76 COL 7
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 101.2 BY 25.29
         FONT 8.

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
         AT COL 21.2 ROW 5.24
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 14.8 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     Bn_Duplicate AT ROW 1.38 COL 26 HELP
          "Create Duplicate of Selected Parameter"
     ORDER-FILL AT ROW 1.38 COL 73 NO-LABEL
     B_ORDER AT ROW 1.38 COL 76.6 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 82.8 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 88.6 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 94.4 HELP
          "Exit this Process"
     FC_URCODE AT ROW 3.19 COL 2.2 NO-LABEL
     MAIN-BRW AT ROW 4.71 COL 2 HELP
          "Advanced Life Parameters"
     TOOLBAR-RECT AT ROW 1.19 COL 2
     RECT-21 AT ROW 1.43 COL 38.6
     "U/W Questionnaire" VIEW-AS TEXT
          SIZE 27 BY 1.05 AT ROW 1.52 COL 39.2
          BGCOLOR 5 FGCOLOR 14 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 101.2 BY 25.29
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
         TITLE              = "System Parameters"
         COLUMN             = 47.2
         ROW                = 1.48
         HEIGHT             = 25.29
         WIDTH              = 101.2
         MAX-HEIGHT         = 25.29
         MAX-WIDTH          = 146.4
         VIRTUAL-HEIGHT     = 25.29
         VIRTUAL-WIDTH      = 146.4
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW FC_URCODE MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SYSINI-MAIN".

/* SETTINGS FOR FILL-IN FC_URCODE IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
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
                "SYSINI-FORM".

/* SETTINGS FOR RADIO-SET LC_Type IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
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
/* SETTINGS FOR EDITOR ims.UWQSTION.QS_ADESC IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.UWQSTION.QS_CODE IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.UWQSTION.QS_COND IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR ims.UWQSTION.QS_DESC IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR ims.UWQSTION.QS_FDESC IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.UWQSTION.QS_Format IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX ims.UWQSTION.QS_HIDDEN IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR EDITOR ims.UWQSTION.QS_LIST IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.UWQSTION.QS_Prog IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ims.UWQSTION.QS_Scode IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.UWQSTION"
     _Options          = "NO-LOCK"
     _Where[1]         = "UWQSTION.UR_Code = PC_URCODE"
     _FldNameList[1]   > "_<CALC>"
"QS_CODE + ""-"" + QS_SCODE" "Code" "X(5)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF (QS_SCODE = ""00"") THEN ("""") ELSE (""     "")) + QS_DESC" "Question" "X(50)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.UWQSTION.QS_Type
"UWQSTION.QS_Type" ? "X(3)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.UWQSTION.QS_Format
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
ON HELP OF FRAME MAIN-UPDATE-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Duplicate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Duplicate MAIN-WIN
ON CHOOSE OF Bn_Duplicate IN FRAME MAIN-FRAME /* Duplicate Parameter */
DO:
   assign lr_alp = recid(UWQSTION).
   {incl\TM-Add.i}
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
   assign lr_alp = ?.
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
   RUN reports\R-Param.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type MAIN-WIN
ON VALUE-CHANGED OF LC_Type IN FRAME MAIN-UPDATE-FRAME
DO:
   ASSIGN UWQSTION.QS_FORMAT:SCREEN-VALUE = ""
          UWQSTION.QS_FORMAT
          LC_Type.
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME ims.UWQSTION.QS_CODE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.UWQSTION.QS_CODE MAIN-WIN
ON LEAVE OF ims.UWQSTION.QS_CODE IN FRAME MAIN-UPDATE-FRAME /* Code */
DO:
   IF LENGTH({&self-name}:SCREEN-VALUE) < 2 THEN DO:
      ASSIGN {&self-name}:SCREEN-VALUE = STRING(INT({&self-name}:SCREEN-VALUE),"99").
      RETURN NO-APPLY.
   END.
   assign {&self-name}.
   FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.UR_CODE  = PC_URCODE 
                           AND MAIN-BUFFER.QS_CODE  = UWQSTION.QS_CODE
                         NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER OR MAIN-BUFFER.QS_SCODE = "" THEN ASSIGN UWQSTION.QS_SCODE:SCREEN-VALUE = "00".
   ELSE ASSIGN UWQSTION.QS_SCODE:SCREEN-VALUE = STRING(INT(MAIN-BUFFER.QS_SCODE) + 1,"99").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ims.UWQSTION.QS_DESC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.UWQSTION.QS_DESC MAIN-WIN
ON ENTRY OF ims.UWQSTION.QS_DESC IN FRAME MAIN-UPDATE-FRAME /* Question */
DO:
   RUN AdjustFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ims.UWQSTION.QS_Format
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.UWQSTION.QS_Format MAIN-WIN
ON LEAVE OF ims.UWQSTION.QS_Format IN FRAME MAIN-UPDATE-FRAME /* Format */
DO:
  assign {&self-name}.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ims.UWQSTION.QS_Scode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ims.UWQSTION.QS_Scode MAIN-WIN
ON LEAVE OF ims.UWQSTION.QS_Scode IN FRAME MAIN-UPDATE-FRAME /* Sub-Code */
DO:
   IF LENGTH({&self-name}:SCREEN-VALUE) < 2 THEN DO:
      ASSIGN {&self-name}:SCREEN-VALUE = STRING(INT({&self-name}:SCREEN-VALUE),"99").
      RETURN NO-APPLY.
   END.
   FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.UR_CODE  = PC_URCODE 
                            AND MAIN-BUFFER.QS_CODE  = UWQSTION.QS_CODE
                            AND MAIN-BUFFER.QS_SCODE = {&self-name}:SCREEN-VALUE
                            AND RECID(MAIN-BUFFER) <> RECID(UWQSTION) NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "Code Already exist.".
      RETURN NO-APPLY.
   END.
   assign {&self-name}.
   IF {&self-name} <> "00" THEN DO:
        FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.UR_CODE  = PC_URCODE 
                                 AND MAIN-BUFFER.QS_CODE  = UWQSTION.QS_CODE
                                 AND MAIN-BUFFER.QS_SCODE = "00" NO-LOCK NO-ERROR.
        IF NOT AVAILABLE MAIN-BUFFER THEN do:
           MESSAGE "Please Create Main Question First.".
           RETURN NO-APPLY.
        end.
   END.
   run check_grp.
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

{insur\re\UWQSTION.msc}                   /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustFrame MAIN-WIN 
PROCEDURE AdjustFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF LC_Action <> "Add" THEN 
      LC_WORK = UWQSTION.QS_ANSWER.
   ELSE
      LC_WORK = "".   
   CASE LC_Type:
        WHEN "Grp" THEN DO:
             DISABLE LC_Value LI_Value LD_Value LL_Value LD_Date.
             HIDE    LC_Value LI_Value LD_Value LL_Value LD_Date.
             UWQSTION.QS_Format:sensitive = FALSE.
        END.
        WHEN "Chr" THEN DO:
             DISABLE LI_Value LD_Value LL_Value LD_Date.
             HIDE    LI_Value LD_Value LL_Value LD_Date.
             ASSIGN UWQSTION.QS_Format:sensitive = (LC_Action <> "View").
             IF UWQSTION.QS_Format = ""  THEN ASSIGN UWQSTION.QS_Format:SCREEN-VALUE = LC_Fchr
                                                     UWQSTION.QS_Format.
             LC_Value:format = UWQSTION.QS_Format.
             ASSIGN LC_Value:VISIBLE       = yes
                    LC_Value               = (IF LC_Action = "Add" THEN "" ELSE LC_WORK)
                    LC_Value:SENSITIVE     = (LC_Action <> "View" and UWQSTION.QS_SCODE = "00")
                    LC_Value:SCREEN-VALUE  = LC_Value  no-error.
         END.
        WHEN "Int" THEN DO:
             DISABLE LD_Value LC_Value LL_Value LD_Date.
             HIDE   LD_Value LC_Value LL_Value LD_Date.
             ASSIGN UWQSTION.QS_Format:sensitive = (LC_Action <> "View").
             IF UWQSTION.QS_Format = ""  THEN ASSIGN UWQSTION.QS_Format:SCREEN-VALUE = LC_Fint
                                                     UWQSTION.QS_Format.
             LI_Value:format = UWQSTION.QS_Format.
             ASSIGN LI_Value:VISIBLE   = yes
                    LI_Value           = (IF LC_Action = "Add" THEN 0 ELSE INTEGER(LC_WORK))
                    LI_Value:SENSITIVE = (LC_Action <> "View" and UWQSTION.QS_SCODE = "00")
                    LI_Value:SCREEN-VALUE  = LC_WORK no-error.
         END.
        WHEN "Dec" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Date.
             HIDE    LI_Value LC_Value LL_Value LD_Date.
             ASSIGN UWQSTION.QS_Format:sensitive = (LC_Action <> "View").
             IF UWQSTION.QS_Format = ""  THEN ASSIGN UWQSTION.QS_Format:SCREEN-VALUE = LC_Fdec
                                                     UWQSTION.QS_Format.
             LD_Value:format = UWQSTION.QS_Format.
             ASSIGN LD_Value:VISIBLE   = yes
                    LD_Value           = (IF LC_Action = "Add" THEN 0 ELSE DECIMAL(LC_WORK))
                    LD_Value:SENSITIVE = (LC_Action <> "View" and UWQSTION.QS_SCODE = "00")
                    LD_Value:SCREEN-VALUE  = LC_Work  no-error.
         END.
        WHEN "Dat" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Value.
             HIDE    LI_Value LC_Value LL_Value LD_Value.
             ASSIGN UWQSTION.QS_Format:sensitive = (LC_Action <> "View").
             IF UWQSTION.QS_Format = ""  THEN ASSIGN UWQSTION.QS_Format:SCREEN-VALUE = LC_Fdat
                                                     UWQSTION.QS_Format.
             LD_Date:format = UWQSTION.QS_Format.
             ASSIGN LD_Date:VISIBLE   = yes
                    LD_Date           = (IF LC_Action = "Add" THEN ? ELSE DATE(LC_WORK))
                    LD_Date:SENSITIVE = (LC_Action <> "View" and UWQSTION.QS_SCODE = "00")
                    LD_Date:SCREEN-VALUE  = STRING(LD_Date)  no-error.
         END.
        WHEN "Log" THEN DO:
             DISABLE LI_Value LC_Value LD_Value LD_Date.
             HIDE    LI_Value LC_Value LD_Value LD_Date.
             ASSIGN UWQSTION.QS_Format:sensitive = (LC_Action <> "View").
             IF UWQSTION.QS_Format = ""  THEN ASSIGN UWQSTION.QS_Format:SCREEN-VALUE = LC_Flog
                                                     UWQSTION.QS_Format.
             LL_Value:format = UWQSTION.QS_Format.
             ASSIGN LL_Value:VISIBLE   = yes
                    LL_Value           = (IF LC_WORK = "yes" THEN yes ELSE no)
                    LL_Value:SENSITIVE = (LC_Action <> "View" and UWQSTION.QS_SCODE = "00")
                    LL_Value:SCREEN-VALUE  = STRING(LL_Value)  no-error.
         END.
   END CASE.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE check_grp MAIN-WIN 
PROCEDURE check_grp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
   IF UWQSTION.QS_SCODE <> "00" THEN ll_WORK = LC_Type:disable ("Group").
                                ELSE ll_WORK = LC_Type:ENABLE  ("Group").
end.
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
  DISPLAY FC_URCODE 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete Bn_Duplicate B_ORDER B_Reports B_HELP 
         Btn_Done MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_Type LL_Value 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE ims.UWQSTION THEN 
    DISPLAY ims.UWQSTION.QS_CODE ims.UWQSTION.QS_Scode ims.UWQSTION.QS_HIDDEN 
          ims.UWQSTION.QS_DESC ims.UWQSTION.QS_FDESC ims.UWQSTION.QS_ADESC 
          ims.UWQSTION.QS_Format ims.UWQSTION.QS_COND ims.UWQSTION.QS_Prog 
          ims.UWQSTION.QS_LIST 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE ims.UWQSTION.QS_HIDDEN ims.UWQSTION.QS_DESC ims.UWQSTION.QS_FDESC 
         ims.UWQSTION.QS_ADESC ims.UWQSTION.QS_COND ims.UWQSTION.QS_Prog 
         ims.UWQSTION.QS_LIST B_OK_MAIN B_Cancel_MAIN BN_First_Main 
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

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

