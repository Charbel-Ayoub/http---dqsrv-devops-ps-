&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\re\QxRITable.w
      PURPOSE:  Age Related Tables
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
        NOTES:  This Program is Based on the insur\re\QxTable.w 
                and must be updated for any change done in wither programs.
                Both Programs use the same include file: insur\re\QxTable.msc
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE DIR
&SCOPED-DEFINE MODULE           QXTABLE

&SCOPED-DEFINE MAIN-TABLE       QXTABLE
&SCOPED-DEFINE MAIN-KEY         QXTABLE.QXTable
&SCOPED-DEFINE MAIN-LOG         "Table: " + QXTABLE.QXCode + "/" + QXTABLE.QXTable
&SCOPED-DEFINE MAIN-WHERE       WHERE QXTABLE.QXCode = LC_QxTable AND QXTABLE.QxTable = LC_RIPath
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_QxDesc
&SCOPED-DEFINE MKL              {&MAIN-KEY}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          QXTABLE.QXTblDesc
&SCOPED-DEFINE M-DEL-MSG        {&MAIN-LOG} SKIP ~
                                "Proceed with DELETE"
/*&SCOPED-DEFINE MAIN-VALIDATE     */
&SCOPED-DEFINE MANDATORY-LIST    QXTblDesc QXTable
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST      QXTABLE.QXTable
&SCOPED-DEFINE RETURN-LIST    QXTABLE.QXGender, QXTABLE.QXType

{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* PARAMETERS DEFINITIONS:                                              */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF PARAMETER BUFFER RIPATH FOR RIPATH.
&ELSE
 FIND RIPATH WHERE RIPATH.Class_Code = "TLF"
               AND RIPATH.Path_Seq = 4 NO-LOCK NO-ERROR.
&ENDIF

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */
DEF VAR LC_QxList    AS CHAR  NO-UNDO.
DEF VAR LC_QxCodes   AS CHAR  NO-UNDO.
DEF VAR LC_QxCode    AS CHAR  NO-UNDO.
DEF VAR LC_QxTable   AS CHAR  NO-UNDO.
DEF VAR LC_OldType   AS CHAR  NO-UNDO.
DEF VAR LC_OldGender AS CHAR  NO-UNDO.
DEF VAR LI_OldPeriod AS INT   NO-UNDO.
DEF VAR LI_OldMinAge AS INT   NO-UNDO.
DEF VAR LL_RITable   AS LOG   NO-UNDO.
DEF VAR LC_RIPath    AS CHAR  NO-UNDO.

ASSIGN LC_QXList = ""
       LC_QXCodes = "".
FOR EACH CODES WHERE CODES.Tbl_Name  = "_QX-TABLES" NO-LOCK:
    ASSIGN LC_QxCodes = LC_QxCodes + "," + CODES.Code
           LC_QxList  = LC_QxList  + "," + CODES.Eng_Full.
END.
ASSIGN LC_QxCodes = SUBSTR(LC_QxCodes,2)
       LC_QxList  = SUBSTR(LC_QxList,2)
       LC_QxTable = ENTRY(1, LC_QxCodes).

DEF TEMP-TABLE T-QXRATES NO-UNDO   LIKE QXRATES.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES QXTABLE

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW QXTABLE.QXTable QXTABLE.QXTblDesc ~
ENTRY (Integer(QXTABLE.QXType),"Yearly,Level Term") ~
IF (QXTABLE.QXType =  "1" ) THEN ("") ELSE (String(QXTABLE.QXMinAge,">9")) ~
IF (QXTABLE.QXType =  "1" ) THEN ("120") ELSE (String(QXTABLE.QXPeriod,">9")) ~
ENTRY (Integer(QXTABLE.QXGender),"Same,Seperate") ~
IF (QXTABLE.QXGender = "2") THEN ("") ELSE ((IF (QXTABLE.QXFemaleAge <> 0)  THEN  ((String(QXTABLE.QXFemaleAge,"+>9 years")))   ELSE ("")) +  (IF (QXTABLE.QXFemaleLoading <> 1)  THEN (" x " + String(QXTABLE.QXFemaleLoading,">9.999"))  ELSE (""))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH QXTABLE ~
      WHERE QXTABLE.QXCode = LC_QxTable ~
 AND QXTABLE.QXTable = LC_RIPath NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW QXTABLE
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW QXTABLE


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done Btn_ViewRates Btn_EditRates CB_QxTables MAIN-BRW ~
LC_Notes 
&Scoped-Define DISPLAYED-FIELDS QXTABLE.QXTblDesc 
&Scoped-Define DISPLAYED-OBJECTS CB_QxTables LC_Notes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL LC_Notes QXTABLE.QXTblDesc 
&Scoped-define List-2 QXTABLE.QXTblDesc QXTABLE.QXType QXTABLE.QXMinAge ~
QXTABLE.QXPeriod QXTABLE.QXGender QXTABLE.QXFemaleAge ~
QXTABLE.QXFemaleLoading QXTABLE.QXNotes 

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
     BGCOLOR 8 .

DEFINE BUTTON Btn_EditRates 
     IMAGE-UP FILE "icons\edit-u":U
     LABEL "Edit Rates" 
     SIZE 7 BY 1.62 TOOLTIP "Edit Rates"
     FONT 4.

DEFINE BUTTON Btn_ViewRates 
     IMAGE-UP FILE "icons\open-u":U
     LABEL "View Rates" 
     SIZE 7.2 BY 1.62 TOOLTIP "View Rates"
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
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

DEFINE VARIABLE CB_QxTables AS CHARACTER FORMAT "X(40)":U 
     LABEL "Table Family" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Item 1" 
     SIZE 35.2 BY 1 TOOLTIP "Select Age Related Table Family"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 101.8 BY 2.71
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cPathName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 70.2 BY .62
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIPathCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "of R/I Path" 
      VIEW-AS TEXT 
     SIZE 15.8 BY .62
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2 BY 1
     FGCOLOR 8  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.6 BY 1.86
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

DEFINE VARIABLE LC_QxDesc AS CHARACTER FORMAT " X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 33.2 BY 1.05
     FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.2 BY 1.81.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.8 BY 1.71.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.2 BY 6.81.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 83.2 BY 9.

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
      QXTABLE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      QXTABLE.QXTable COLUMN-LABEL "Qx Table" FORMAT "X(13)" COLUMN-FGCOLOR 4
      QXTABLE.QXTblDesc COLUMN-LABEL "Table Description" FORMAT "X(37)"
            COLUMN-FONT 4
      ENTRY (Integer(QXTABLE.QXType),"Yearly,Level Term") COLUMN-LABEL "Table!T y p e" FORMAT "X(11)"
            COLUMN-FONT 4
      IF (QXTABLE.QXType =  "1" ) THEN ("") ELSE (String(QXTABLE.QXMinAge,">9")) COLUMN-LABEL "Min.!Age" FORMAT "X(3)"
      IF (QXTABLE.QXType =  "1" ) THEN ("120") ELSE (String(QXTABLE.QXPeriod,">9")) COLUMN-LABEL "Max.!Age" FORMAT "X(3)"
      ENTRY (Integer(QXTABLE.QXGender),"Same,Seperate") COLUMN-LABEL "Table!/Gender" FORMAT "X(10)"
            COLUMN-FONT 4
      IF (QXTABLE.QXGender = "2") THEN ("") ELSE ((IF (QXTABLE.QXFemaleAge <> 0)  THEN  ((String(QXTABLE.QXFemaleAge,"+>9 years"))) 
 ELSE ("")) +  (IF (QXTABLE.QXFemaleLoading <> 1)  THEN (" x " + String(QXTABLE.QXFemaleLoading,">9.999"))  ELSE (""))) COLUMN-LABEL "Female Rate =!Male Rate Adjusted as" FORMAT "X(26)"
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 116.6 BY 12.91
         BGCOLOR 15 FGCOLOR 1 FONT 4.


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
         AT COL 28.01 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     QXTABLE.QXTable AT ROW 3.14 COL 8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 18 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     QXTABLE.QXTblDesc AT ROW 4.43 COL 8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Name"
          VIEW-AS FILL-IN 
          SIZE 74.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     QXTABLE.QXType AT ROW 6.52 COL 10 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Yearly", "1":U,
"Level Term", "2":U
          SIZE 15.2 BY 1.95 TOOLTIP "Table Type"
          FGCOLOR 4 FONT 4
     QXTABLE.QXMinAge AT ROW 6.52 COL 68.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">9"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXPeriod AT ROW 7.71 COL 68.8 COLON-ALIGNED HELP
          "Maximum Term" DEBLANK  AUTO-RETURN 
          LABEL "Maximum Term" FORMAT ">9 years"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXGender AT ROW 9.95 COL 10 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Same for Both", "1":U,
"Seperate Tables", "2":U
          SIZE 20 BY 2.14 TOOLTIP "Same Table or Seperate Tables per Gender?"
          FGCOLOR 4 FONT 4
     QXTABLE.QXFemaleAge AT ROW 9.95 COL 68.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Female Age Deviation" FORMAT "->9 years"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXFemaleLoading AT ROW 11.19 COL 68.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXNotes AT ROW 13.14 COL 11.2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 72.4 BY 5.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 18.86 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 18.86 COL 20.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 18.86 COL 55.4
     BN_Prev_Main AT ROW 18.86 COL 61
     BN_Next_Main AT ROW 18.86 COL 66.6
     BN_Last_Main AT ROW 18.86 COL 72.2
     B_HELP_MAIN AT ROW 18.86 COL 78.8 HELP
          "Help"
     LC_QxDesc AT ROW 1.52 COL 3.8 NO-LABEL
     RECT-1 AT ROW 18.62 COL 2.6
     RECT-17 AT ROW 1.19 COL 2.6
     RECT-18 AT ROW 6.1 COL 2.6
     RECT-19 AT ROW 9.48 COL 2.6
     " Notes" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 12.52 COL 4
          FONT 4
     " Table Type" VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 5.71 COL 4
          FONT 4
     " Gender Option" VIEW-AS TEXT
          SIZE 15.4 BY .62 AT ROW 9.14 COL 4
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.2 BY 21.38
         FONT 8
         TITLE "Age Related Rates Table":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.52 COL 95.4 HELP
          "Set Display Order"
     B_Reports AT ROW 1.52 COL 101 HELP
          "Generate Reports"
     B_HELP AT ROW 1.52 COL 106.6 HELP
          "Help"
     Btn_Done AT ROW 1.52 COL 112.2 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.71 COL 25 COLON-ALIGNED NO-LABEL
     Btn_ViewRates AT ROW 3.19 COL 104.6 HELP
          "View Rates"
     Btn_EditRates AT ROW 3.19 COL 112.2 HELP
          "Edit Rates"
     CB_QxTables AT ROW 3.48 COL 2.6 HELP
          "Select Age Related Table Type"
     MAIN-BRW AT ROW 5.67 COL 2.6 HELP
          "Select Rates Table"
     LC_Notes AT ROW 19.52 COL 17.4 HELP
          "Notes about this Table" NO-LABEL
     LC_RIPathCode AT ROW 4.76 COL 15.4 COLON-ALIGNED
     cPathName AT ROW 4.76 COL 33.8 NO-LABEL
     QXTABLE.QXTblDesc AT ROW 18.76 COL 15.4 COLON-ALIGNED FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 101.8 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     "Notes:" VIEW-AS TEXT
          SIZE 7 BY .67 AT ROW 19.52 COL 9.4
     TOOLBAR-RECT AT ROW 1.24 COL 2.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 119.2 BY 21.38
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
         TITLE              = "R/I Path Age Related Rates Tables"
         COLUMN             = 12.2
         ROW                = 4.71
         HEIGHT             = 21.38
         WIDTH              = 119.2
         MAX-HEIGHT         = 21.62
         MAX-WIDTH          = 123.8
         VIRTUAL-HEIGHT     = 21.62
         VIRTUAL-WIDTH      = 123.8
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
/* BROWSE-TAB MAIN-BRW CB_QxTables MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "QXTABLE-MAIN".

/* SETTINGS FOR COMBO-BOX CB_QxTables IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN cPathName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       cPathName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR LC_Notes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_RIPathCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_RIPathCode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN QXTABLE.QXTblDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "QXTABLE-FORM".

/* SETTINGS FOR FILL-IN LC_QxDesc IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN QXTABLE.QXFemaleAge IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN QXTABLE.QXFemaleLoading IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET QXTABLE.QXGender IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN QXTABLE.QXMinAge IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR EDITOR QXTABLE.QXNotes IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       QXTABLE.QXNotes:AUTO-INDENT IN FRAME MAIN-UPDATE-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN QXTABLE.QXPeriod IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT EXP-HELP                                      */
/* SETTINGS FOR FILL-IN QXTABLE.QXTblDesc IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET QXTABLE.QXType IN FRAME MAIN-UPDATE-FRAME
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.QXTABLE"
     _Options          = "NO-LOCK"
     _Where[1]         = "QXTABLE.QXCode = LC_QxTable
 AND QXTABLE.QXTable = LC_RIPath"
     _FldNameList[1]   > ims.QXTABLE.QXTable
"QXTABLE.QXTable" "Qx Table" "X(13)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.QXTABLE.QXTblDesc
"QXTABLE.QXTblDesc" "Table Description" "X(37)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"ENTRY (Integer(QXTABLE.QXType),""Yearly,Level Term"")" "Table!T y p e" "X(11)" ? ? ? 4 ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"IF (QXTABLE.QXType =  ""1"" ) THEN ("""") ELSE (String(QXTABLE.QXMinAge,"">9""))" "Min.!Age" "X(3)" ? ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"IF (QXTABLE.QXType =  ""1"" ) THEN (""120"") ELSE (String(QXTABLE.QXPeriod,"">9""))" "Max.!Age" "X(3)" ? ? ? ? ? ? ? no ?
     _FldNameList[6]   > "_<CALC>"
"ENTRY (Integer(QXTABLE.QXGender),""Same,Seperate"")" "Table!/Gender" "X(10)" ? ? ? 4 ? ? ? no ?
     _FldNameList[7]   > "_<CALC>"
"IF (QXTABLE.QXGender = ""2"") THEN ("""") ELSE ((IF (QXTABLE.QXFemaleAge <> 0)  THEN  ((String(QXTABLE.QXFemaleAge,""+>9 years""))) 
 ELSE ("""")) +  (IF (QXTABLE.QXFemaleLoading <> 1)  THEN ("" x "" + String(QXTABLE.QXFemaleLoading,"">9.999""))  ELSE ("""")))" "Female Rate =!Male Rate Adjusted as" "X(26)" ? ? 12 ? ? ? ? no ?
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Age Related Rates Table */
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


&Scoped-define SELF-NAME Btn_EditRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_EditRates MAIN-WIN
ON CHOOSE OF Btn_EditRates IN FRAME MAIN-FRAME /* Edit Rates */
DO:
   IF NOT LL_RITable AND
      SUBSTR(QXTABLE.QxTable,1,1) = "_" THEN DO:
      MESSAGE "You Cannot Edit this Table Rates from Here!" SKIP(1)
              "Table belongs to R/I Path:" SUBSTR(QXTABLE.QxTable,2) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   RUN CheckRIPath.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   IF QXTABLE.QXType = "1"
      THEN RUN insur\re\QX1Temp.w ("Edit", BUFFER QXTABLE).
      ELSE RUN insur\re\QX2Temp.w ("Edit", BUFFER QXTABLE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ViewRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ViewRates MAIN-WIN
ON CHOOSE OF Btn_ViewRates IN FRAME MAIN-FRAME /* View Rates */
DO:
   IF QXTABLE.QXType = "1"
      THEN RUN insur\re\QX1Temp.w ("View", BUFFER QXTABLE).
      ELSE RUN insur\re\QX2Temp.w ("View", BUFFER QXTABLE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF LL_RITable THEN DO:
      RUN AddRIPathTable.
   END.
   ELSE DO:
      {incl\TM-ADD.i}
   END.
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
   IF NOT LL_RITable AND
      SUBSTR(QXTABLE.QxTable,1,1) = "_" THEN DO:
      MESSAGE "You Cannot Edit this Table from Here!" SKIP(1)
              "Table belongs to R/I Path:" SUBSTR(QXTABLE.QxTable,2) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   
   RUN CheckRIPath.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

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


&Scoped-define SELF-NAME CB_QxTables
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_QxTables MAIN-WIN
ON VALUE-CHANGED OF CB_QxTables IN FRAME MAIN-FRAME /* Table Family */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = LOOKUP(CB_QxTAbles, LC_QxList)
          LC_WORK = ENTRY(LI_WORK, LC_QxCodes)
          LC_QxDesc = ENTRY(LI_Work, LC_QxList).
   IF LC_WORK <> LC_QxTable THEN DO:
      ASSIGN LC_QxTable = LC_Work.
      CLOSE QUERY MAIN-BRW.
      OPEN QUERY MAIN-BRW
             FOR EACH QXTABLE
                     {&MAIN-WHERE} NO-LOCK.
      GET FIRST MAIN-BRW.
      IF AVAILABLE {&MAIN-TABLE} THEN DO:
         MAIN-REC = RECID({&MAIN-TABLE}).
         REPOSITION MAIN-BRW TO RECID(MAIN-REC).
      END.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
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
   ASSIGN CB_QxTables:INNER-LINES = 6.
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN LC_OldType   = QXTABLE.QXType 
             LC_OldGender = QXTABLE.QXGender
             LI_OldPeriod = QXTABLE.QXPeriod
             LI_OldMinAge = QXTABLE.QXMinAge
             Btn_EditRates:SENSITIVE = (ENTRY(1,Btn_EditRates:PRIVATE-DATA) = "1")
             Btn_ViewRates:SENSITIVE = (ENTRY(1,Btn_ViewRates:PRIVATE-DATA) = "1").
   END.
   ELSE DO:
      ASSIGN Btn_EditRates:SENSITIVE = no
             Btn_ViewRates:SENSITIVE = no
             LC_Notes:SCREEN-VALUE = "" 
             QXTABLE.QXTblDesc:SCREEN-VALUE = ""
             LC_OldType   = ""
             LC_OldGender = ""
             LI_OldPeriod = 0
             LI_OldMinAge = 0.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME QXTABLE.QXGender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXGender MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QXGender IN FRAME MAIN-UPDATE-FRAME /* Gender */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "1" THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXFemaleAge:SENSITIVE     = yes
             QXTABLE.QXFemaleLoading:SENSITIVE = yes.
      DISPLAY QXTABLE.QXFemaleAge
              QXTABLE.QXFemaleLoading.
   END.
   ELSE DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXFemaleAge               = 0
             QXTABLE.QXFemaleLoading           = 1
             QXTABLE.QXFemaleAge:SENSITIVE     = no
             QXTABLE.QXFemaleLoading:SENSITIVE = no.
      DISPLAY QXTABLE.QXFemaleAge
              QXTABLE.QXFemaleLoading.
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXMinAge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXMinAge MAIN-WIN
ON LEAVE OF QXTABLE.QXMinAge IN FRAME MAIN-UPDATE-FRAME /* Minimum Age */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < 1 THEN DO:
      MESSAGE "Invalid Minimum Age!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXPeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXPeriod MAIN-WIN
ON LEAVE OF QXTABLE.QXPeriod IN FRAME MAIN-UPDATE-FRAME /* Maximum Term */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 80 THEN DO:
      MESSAGE "Maximum Term Allowed is 80 Years"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} < QXTABLE.QxMinAge THEN DO:
      MESSAGE "Invalid Maximum Term!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXTable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTable MAIN-WIN
ON ENTRY OF QXTABLE.QXTable IN FRAME MAIN-UPDATE-FRAME /* Table */
DO:
   APPLY "VALUE-CHANGED" TO QXTABLE.QXType.
   APPLY "VALUE-CHANGED" TO QXTABLE.QXGender.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTable MAIN-WIN
ON LEAVE OF QXTABLE.QXTable IN FRAME MAIN-UPDATE-FRAME /* Table */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.QXCode = LC_QxTable AND ~
    MAIN-BUFFER.QXTable = {&SELF-NAME}:SCREEN-VALUE
   IF SUBSTR({&SELF-NAME}:SCREEN-VALUE,1,1) = "_" THEN DO:
      MESSAGE "Invalid Table Name!" SKIP(1)
              "Cannot start with Underscore; these" SKIP
              "are Reserved for R/I Treaty Tables!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   {incl\TM-MUniq.i}
   ASSIGN {&SELF-NAME}.
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXTblDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTblDesc MAIN-WIN
ON ENTRY OF QXTABLE.QXTblDesc IN FRAME MAIN-UPDATE-FRAME /* Name */
DO:
   IF LC_Action = "Edit" THEN DO:
      IF LL_RITable THEN DO:
         ASSIGN QXTABLE.QXType = "1"
                QXTABLE.QXType:SCREEN-VALUE = "1"
                LL_Work = QXTABLE.QXType:DISABLE("Level Term").
      END.
      ELSE DO:
         LL_Work = QXTABLE.QXType:ENABLE("Level Term").
      END.
      APPLY "VALUE-CHANGED" TO QXTABLE.QXType.
      APPLY "VALUE-CHANGED" TO QXTABLE.QXGender.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXType MAIN-WIN
ON VALUE-CHANGED OF QXTABLE.QXType IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "1" THEN DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXPeriod = 1
             QXTABLE.QXPeriod:SENSITIVE = no
             QXTABLE.QXMinAge = 1
             QXTABLE.QXMinAge:SENSITIVE = no.
      DISPLAY QXTABLE.QXPeriod
              QXTABLE.QxMinAge.
   END.
   ELSE DO WITH FRAME MAIN-UPDATE-FRAME:
      ASSIGN QXTABLE.QXPeriod = (IF LC_Action = "Add" THEN 80 ELSE QXTABLE.QXPeriod)
             QXTABLE.QXPeriod:SENSITIVE = yes
             QXTABLE.QXMinAge = (IF LC_Action = "Add" THEN 20 ELSE QXTABLE.QXMinAge)
             QXTABLE.QXMinAge:SENSITIVE = yes.
      DISPLAY QXTABLE.QXPeriod
              QXTABLE.QxMinAge.
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN CB_QxTables:LIST-ITEMS IN FRAME MAIN-FRAME    = LC_QxList
       CB_QxTables = ENTRY(1, LC_QxList)
       LC_QxTable  = ENTRY(1, LC_QxCodes)
       LC_QxDesc   = ENTRY(1, LC_QxList)
       LL_RITable  = yes
       LC_RIPath   = ""  LC_RIPathCode = "".

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\QxTable.msc}             /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddRIPathTable MAIN-WIN 
PROCEDURE AddRIPathTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "This will Create a" CB_QxTables:SCREEN-VALUE "for R/I Path:" LC_RIPathCode SKIP
           "then you'll be able to Edit its Values." SKIP(1)
           "Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Creating R/I Path Rates Table..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
 
   IF CAN-FIND(MAIN-BUFFER WHERE MAIN-BUFFER.QXCode = LC_QxTable
                             AND MAIN-BUFFER.QxTable = LC_RIPath NO-LOCK) THEN DO:
      MESSAGE CB_QxTables:SCREEN-VALUE "for R/I Path:" LC_RIPathCode SKIP
              "Named:" LC_RIPath "Already Exists!" SKIP(1)
              "R/I Path can have only One Such Table." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   CREATE QXTABLE.
   ASSIGN QXTABLE.QXCode = LC_QxTable
          QXTABLE.QXTable = LC_RIPath
          QXTABLE.QXTblDesc = CB_QxTables:SCREEN-VALUE + " for R/I Path: " + SUBSTR(LC_RIPath,2)
          QXTABLE.QXType = "1"
          QXTABLE.QxGender = "1"
          QXTABLE.QxPeriod = 1
          QXTABLE.QxMinAge = 1
          QXTABLE.QxNotes = "".
   RUN MAIN-AFTER-EDIT.
   
   MESSAGE CB_QxTables:SCREEN-VALUE "for R/I Path:" SUBSTR(LC_RIPath,2) SKIP
           "was Created. Please Use the [ Edit ] Button to Update this Table." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RUN Open_Query.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckRIPath MAIN-WIN 
PROCEDURE CheckRIPath :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   IF RIPATH.Path_Status > "1" THEN DO:
      LL_Work = no.
      MESSAGE "Attention!" GC_UserID SKIP(1)
              "The R/I Path is Active and in Use, Changing Any" SKIP
              "Information will Not Change any Already Written" SKIP
              "Business.  In Addition, Action will be Logged and" SKIP
              "Reported." SKIP(1)
              "           Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
      LC_Work = "_" + RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999").
      RUN DBSysLog IN DQ-LIB1 ("R/I", "QxTables", 55, 
          "Age Related Rates of: " + LC_Work + " - " + RIPATH.RIPathName + " Was Edited.").
   END.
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
  DISPLAY CB_QxTables LC_Notes 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE QXTABLE THEN 
    DISPLAY QXTABLE.QXTblDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         Btn_ViewRates Btn_EditRates CB_QxTables MAIN-BRW LC_Notes 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_QxDesc 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE QXTABLE THEN 
    DISPLAY QXTABLE.QXTable QXTABLE.QXTblDesc QXTABLE.QXType QXTABLE.QXMinAge 
          QXTABLE.QXPeriod QXTABLE.QXGender QXTABLE.QXFemaleAge 
          QXTABLE.QXFemaleLoading QXTABLE.QXNotes 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-1 RECT-17 RECT-18 RECT-19 QXTABLE.QXTable QXTABLE.QXTblDesc 
         QXTABLE.QXType QXTABLE.QXMinAge QXTABLE.QXPeriod QXTABLE.QXGender 
         QXTABLE.QXFemaleAge QXTABLE.QXFemaleLoading QXTABLE.QXNotes B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
  Parameters: <none>
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


