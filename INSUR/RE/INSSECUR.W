&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\re\inssecur.w
      PURPOSE:  Insurance Co. Securities in R/I Treaties
   PARAMETERS:  Input        P_PIN
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  July 12, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           INSSECUR
&SCOPED-DEFINE MAIN-TABLE       TTYSECUR
&SCOPED-DEFINE MAIN-KEY         TTYSECUR.PIN
&SCOPED-DEFINE MAIN-WHERE       WHERE TTYSECUR.PIN = P_PIN AND TTYSECUR.Class_Code >= LC_Begin AND TTYSECUR.Class_Code <= LC_End 
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER P_PIN    AS INT  NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
   DO:
      DEF VAR P_PIN   AS INT  NO-UNDO.
      FIND PERSONS WHERE PERSONS.PIN = 920029 NO-LOCK NO-ERROR.
      IF AVAILABLE PERSONS THEN P_PIN = PERSONS.PIN.
                           ELSE P_PIN = ?.
   END.
&ENDIF


{incl\TM-Initx.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

DEF VAR LC_CLOFBUS      AS CHAR  NO-UNDO.
DEF VAR LC_CLASS_CODES  AS CHAR  NO-UNDO.
DEF VAR LC_BEGIN        LIKE RIPATH.Class_Code NO-UNDO.
DEF VAR LC_END          LIKE RIPATH.Class_Code NO-UNDO.
DEF VAR P_Action        AS CHAR  INIT "View"   NO-UNDO.
DEF VAR LC_Focus        AS CHAR  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES TTYSECUR RIPTHRSK

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(CAPS (TTYSECUR.Class_Code)  +  "-"  +  STRING (TTYSECUR.Path_Seq, "999" )) ~
TTYSECUR.Type TTYSECUR.Sec_Refer TTYSECUR.Sec_Share 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH TTYSECUR ~
      WHERE TTYSECUR.PIN = P_PIN ~
 AND TTYSECUR.Class_Code >= LC_Begin ~
 AND TTYSECUR.Class_Code <= LC_End NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW TTYSECUR
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW TTYSECUR


/* Definitions for BROWSE RSK-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-RSK-BRW RIPTHRSK.Risk_ID RIPTHRSK.Descr 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RSK-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-RSK-BRW
&Scoped-define OPEN-QUERY-RSK-BRW OPEN QUERY RSK-BRW FOR EACH RIPTHRSK ~
      WHERE RIPTHRSK.Class_Code = TTYSECUR.Class_Code ~
 AND RIPTHRSK.Path_Seq = TTYSECUR.Path_Seq NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RSK-BRW RIPTHRSK
&Scoped-define FIRST-TABLE-IN-QUERY-RSK-BRW RIPTHRSK


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS RIPATH.UY_Based RIPATH.Quota_Share ~
RIPATH.Use_MPL RIPATH.Facob_Mode[1] RIPATH.Facob_Mode[2] ~
RIPATH.Facob_Mode[3] 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES RIPATH
&Scoped-define FIRST-ENABLED-TABLE RIPATH
&Scoped-Define ENABLED-OBJECTS TOOLBAR-RECT RECT-21 B_ORDER B_Reports ~
B_HELP B_Done CB_CLOFBUS MAIN-BRW RSK-BRW 
&Scoped-Define DISPLAYED-FIELDS RIPATH.UY_Based RIPATH.Quota_Share ~
RIPATH.Use_MPL RIPATH.Facob_Mode[1] RIPATH.Facob_Mode[2] ~
RIPATH.Facob_Mode[3] RIPATH.Path_Date RIPATH.Und_Year RIPATH.Path_Cur ~
RIPATH.Surplus[1] RIPATH.Facob_Lines[1] RIPATH.Surplus[2] ~
RIPATH.Facob_Lines[2] RIPATH.Surplus[3] RIPATH.Facob_Lines[3] 
&Scoped-Define DISPLAYED-OBJECTS LC_Treaty LC_InsName CB_CLOFBUS LC_Cur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Treaty ORDER-FILL 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE CB_CLOFBUS AS CHARACTER FORMAT "X(256)":U 
     LABEL "Class" 
     VIEW-AS COMBO-BOX INNER-LINES 15
     LIST-ITEMS "Item 1" 
     SIZE 42.8 BY 1
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 10.6 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_InsName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Risk Carrier" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 94.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Treaty AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 51.8 BY 1.05
     BGCOLOR 9 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.8 BY 1.05
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 55.8 BY 1.48
     BGCOLOR 9 .

DEFINE RECTANGLE RECT-27
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.6 BY 2.67.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 110.2 BY 1.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      TTYSECUR SCROLLING.

DEFINE QUERY RSK-BRW FOR 
      RIPTHRSK SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (CAPS (TTYSECUR.Class_Code)  +  "-"  +  STRING (TTYSECUR.Path_Seq, "999" )) COLUMN-LABEL "R/I Path" FORMAT "X(12)"
            COLUMN-FGCOLOR 4
      TTYSECUR.Type
      TTYSECUR.Sec_Refer FORMAT "X(25)"
      TTYSECUR.Sec_Share
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 58.2 BY 12.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE RSK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RSK-BRW MAIN-WIN _STRUCTURED
  QUERY RSK-BRW NO-LOCK DISPLAY
      RIPTHRSK.Risk_ID COLUMN-LABEL "Risk" COLUMN-FGCOLOR 4
      RIPTHRSK.Descr FORMAT "X(40)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 50.4 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.57 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.57 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.57 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.57 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.57 COL 89 HELP
          "Change Order"
     B_Reports AT ROW 1.57 COL 94.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 100.2 HELP
          "Help"
     B_Done AT ROW 1.57 COL 105.8 HELP
          "Exit this Process"
     LC_Treaty AT ROW 1.71 COL 27.2 COLON-ALIGNED NO-LABEL
     LC_InsName AT ROW 3.33 COL 15.8 COLON-ALIGNED
     ORDER-FILL AT ROW 4.43 COL 105 NO-LABEL
     CB_CLOFBUS AT ROW 5.1 COL 16 COLON-ALIGNED HELP
          "Select Class of Business"
     MAIN-BRW AT ROW 6.29 COL 2.6 HELP
          "Select R/I Path"
     RIPATH.UY_Based AT ROW 6.95 COL 62
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .62
          FGCOLOR 9 FONT 4
     RIPATH.Quota_Share AT ROW 7.67 COL 62
          VIEW-AS TOGGLE-BOX
          SIZE 16.6 BY .62
          FGCOLOR 9 FONT 4
     RIPATH.Use_MPL AT ROW 8.43 COL 62
          VIEW-AS TOGGLE-BOX
          SIZE 26.6 BY .62
          FGCOLOR 9 FONT 4
     RIPATH.Facob_Mode[1] AT ROW 10 COL 108.4
          VIEW-AS TOGGLE-BOX
          SIZE 3.6 BY .62
     RIPATH.Facob_Mode[2] AT ROW 10.67 COL 108.4
          VIEW-AS TOGGLE-BOX
          SIZE 3.4 BY .62
     RIPATH.Facob_Mode[3] AT ROW 11.33 COL 108.4
          VIEW-AS TOGGLE-BOX
          SIZE 3 BY .62
     RSK-BRW AT ROW 12.38 COL 62
     RIPATH.Path_Date AT ROW 6.95 COL 93.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Und_Year AT ROW 7.67 COL 93.2 COLON-ALIGNED FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 7 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Path_Cur AT ROW 8.43 COL 93.2 COLON-ALIGNED
          LABEL "C/Y" FORMAT " 99"
           VIEW-AS TEXT 
          SIZE 6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Cur AT ROW 8.43 COL 99.8 COLON-ALIGNED NO-LABEL
     RIPATH.Surplus[1] AT ROW 10 COL 86.4 COLON-ALIGNED
          LABEL "Layer #1" FORMAT " >>9.99"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Facob_Lines[1] AT ROW 10 COL 96.8 COLON-ALIGNED NO-LABEL FORMAT " >>9.99"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Surplus[2] AT ROW 10.67 COL 86.4 COLON-ALIGNED
          LABEL "Layer #2" FORMAT " >>9.99"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Facob_Lines[2] AT ROW 10.67 COL 96.8 COLON-ALIGNED NO-LABEL FORMAT " >>9.99"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Surplus[3] AT ROW 11.33 COL 86.4 COLON-ALIGNED
          LABEL "Layer #3" FORMAT " >>9.99"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPATH.Facob_Lines[3] AT ROW 11.33 COL 96.8 COLON-ALIGNED NO-LABEL FORMAT " >>9.99"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RIPTHRSK.QS_Limit AT ROW 18.62 COL 76 COLON-ALIGNED
          LABEL "Q/Share Limit" FORMAT " >>>,>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 21.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     TOOLBAR-RECT AT ROW 1.33 COL 2.4
     RECT-21 AT ROW 1.52 COL 27.6
     "Surplus" VIEW-AS TEXT
          SIZE 7.6 BY .71 AT ROW 9.19 COL 88.4
          FONT 4
     "Facob" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 9.19 COL 98.8
          FONT 4
     "y/n" VIEW-AS TEXT
          SIZE 3.8 BY .71 AT ROW 9.19 COL 108.2
          FONT 4
     " #Lines" VIEW-AS TEXT
          SIZE 7.8 BY .62 AT ROW 9.29 COL 77.6
          FONT 4
     RECT-27 AT ROW 9.52 COL 76.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 113.8 BY 18.57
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
         TITLE              = "Insurance Co. Securities"
         COLUMN             = 9.6
         ROW                = 1.81
         HEIGHT             = 18.57
         WIDTH              = 114
         MAX-HEIGHT         = 24.76
         MAX-WIDTH          = 128
         VIRTUAL-HEIGHT     = 24.76
         VIRTUAL-WIDTH      = 128
         RESIZE             = yes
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
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW CB_CLOFBUS MAIN-FRAME */
/* BROWSE-TAB RSK-BRW Facob_Mode[3] MAIN-FRAME */
/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "INSSECUR-MAIN".

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[1] IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[2] IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[3] IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_InsName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Treaty IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN RIPATH.Path_Cur IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN RIPATH.Path_Date IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPTHRSK.QS_Limit IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       RIPTHRSK.QS_Limit:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-27 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[1] IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[2] IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN RIPATH.Surplus[3] IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN RIPATH.Und_Year IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.TTYSECUR"
     _Options          = "NO-LOCK"
     _Where[1]         = "TTYSECUR.PIN = P_PIN
 AND TTYSECUR.Class_Code >= LC_Begin
 AND TTYSECUR.Class_Code <= LC_End"
     _FldNameList[1]   > "_<CALC>"
"(CAPS (TTYSECUR.Class_Code)  +  ""-""  +  STRING (TTYSECUR.Path_Seq, ""999"" ))" "R/I Path" "X(12)" ? ? 4 ? ? ? ? no ?
     _FldNameList[2]   = ims.TTYSECUR.Type
     _FldNameList[3]   > ims.TTYSECUR.Sec_Refer
"TTYSECUR.Sec_Refer" ? "X(25)" "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   = ims.TTYSECUR.Sec_Share
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RSK-BRW
/* Query rebuild information for BROWSE RSK-BRW
     _TblList          = "ims.RIPTHRSK"
     _Options          = "NO-LOCK"
     _Where[1]         = "RIPTHRSK.Class_Code = TTYSECUR.Class_Code
 AND RIPTHRSK.Path_Seq = TTYSECUR.Path_Seq"
     _FldNameList[1]   > ims.RIPTHRSK.Risk_ID
"Risk_ID" "Risk" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.RIPTHRSK.Descr
"Descr" ? "X(40)" "character" ? ? 4 ? ? ? no ?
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


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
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


&Scoped-define SELF-NAME CB_CLOFBUS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_CLOFBUS MAIN-WIN
ON VALUE-CHANGED OF CB_CLOFBUS IN FRAME MAIN-FRAME /* Class */
DO:
   DEF VAR i AS INT NO-UNDO.
   Assign i = CB_CLOFBUS:LOOKUP(CB_CLOFBUS:SCREEN-VALUE)
          LC_BEGIN = ENTRY(i,LC_CLASS_CODES).
   IF i = 1 
      THEN Assign LC_BEGIN = ""
                  LC_END   = "ZZZ".
      ELSE Assign LC_END   = LC_BEGIN.
   RUN Open_Query.
   IF AVAILABLE TTYSECUR THEN DO:
      GET FIRST MAIN-BRW.
      REPOSITION MAIN-BRW TO RECID RECID(TTYSECUR).
   END.
   
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Mode[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[1] MAIN-WIN
ON VALUE-CHANGED OF RIPATH.Facob_Mode[1] IN FRAME MAIN-FRAME /* Exists_[1] */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Mode[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[2] MAIN-WIN
ON VALUE-CHANGED OF RIPATH.Facob_Mode[2] IN FRAME MAIN-FRAME /* Exists_[2] */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Mode[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[3] MAIN-WIN
ON VALUE-CHANGED OF RIPATH.Facob_Mode[3] IN FRAME MAIN-FRAME /* Exists_[3] */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Add:SENSITIVE = no
          B_Delete:SENSITIVE = no
          B_Edit:SENSITIVE = no
          B_Open:SENSITIVE = no
          CB_CLOFBUS:INNER-LINES = 15
          RIPTHRSK.QS_Limit:VISIBLE = no.
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO SELF.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE TTYSECUR THEN DO:
      FIND RIPATH OF TTYSECUR NO-LOCK NO-ERROR.
      IF AVAILABLE RIPATH THEN DO:
         FIND CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK NO-ERROR.
         IF AVAILABLE CURRENCY THEN
            LC_CUR = CURRENCY.Cur_Short.
         ELSE
            LC_CUR = "****".
         OPEN QUERY RSK-BRW
              FOR EACH RIPTHRSK
                  WHERE RIPTHRSK.Class_Code = TTYSECUR.Class_Code
                    AND RIPTHRSK.Path_Seq = TTYSECUR.Path_Seq NO-LOCK.
         DISPLAY LC_Cur
                 Facob_Lines[1] 
                 Facob_Lines[2] 
                 Facob_Lines[3] 
                 RIPATH.Path_Cur 
                 RIPATH.Path_Date 
                 RIPATH.Quota_Share 
                 Surplus[1] 
                 Surplus[2] 
                 Surplus[3] 
                 Facob_Mode[1] Facob_Mode[2] Facob_Mode[3]
                 RIPATH.Und_Year 
                 RIPATH.Use_MPL 
                 RIPATH.UY_Based
                 RSK-BRW
            WITH FRAME MAIN-FRAME.
      END.
      ELSE 
         HIDE    LC_Cur
                 Facob_Lines[1] Facob_Lines[2] Facob_Lines[3] 
                 RIPATH.Path_Cur 
                 RIPATH.Path_Date 
                 RIPATH.Quota_Share 
                 Surplus[1] 
                 Surplus[2] 
                 Surplus[3] 
                 Facob_Mode[1] Facob_Mode[2] Facob_Mode[3]
                 RIPATH.Und_Year 
                 RIPATH.Use_MPL 
                 RIPATH.UY_Based
                 RSK-BRW
            IN FRAME MAIN-FRAME.
   END.
   ELSE
         HIDE    LC_Cur Facob_Lines[1] 
                 Facob_Lines[2] 
                 Facob_Lines[3] 
                 RIPATH.Path_Cur 
                 RIPATH.Path_Date 
                 RIPATH.Quota_Share 
                 Surplus[1] 
                 Surplus[2] 
                 Surplus[3] 
                 Facob_Mode[1] Facob_Mode[2] Facob_Mode[3]
                 RIPATH.Und_Year 
                 RIPATH.Use_MPL 
                 RIPATH.UY_Based
                 RSK-BRW
            IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Quota_Share
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Quota_Share MAIN-WIN
ON VALUE-CHANGED OF RIPATH.Quota_Share IN FRAME MAIN-FRAME /* Quota-Share */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RSK-BRW
&Scoped-define SELF-NAME RSK-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RSK-BRW MAIN-WIN
ON VALUE-CHANGED OF RSK-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE RIPTHRSK THEN
      DISPLAY RIPTHRSK.QS_Limit
         WITH FRAME MAIN-FRAME.
   ELSE
      RIPTHRSK.QS_Limit:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Use_MPL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Use_MPL MAIN-WIN
ON VALUE-CHANGED OF RIPATH.Use_MPL IN FRAME MAIN-FRAME /* Use Max.Probable Loss */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.UY_Based
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.UY_Based MAIN-WIN
ON VALUE-CHANGED OF RIPATH.UY_Based IN FRAME MAIN-FRAME /* U/year based */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN MAIN-WIN:TITLE = "Reinsurer Defined Securities"
       LC_CLOFBUS     = "All"
       LC_CLASS_CODES = "".
FOR EACH CLOFBUS NO-LOCK:
    ASSIGN LC_CLOFBUS     = LC_CLOFBUS     + "," + CLOFBUS.Class_Desc
           LC_CLASS_CODES = LC_CLASS_CODES + "," + CLOFBUS.Class_Code.
END.

Assign CB_CLOFBUS:LIST-ITEMS = LC_CLOFBUS
       CB_CLOFBUS            = "All"
       LC_BEGIN              = ""
       LC_END                = "ZZZ".

FIND PERSONS WHERE PERSONS.PIN = P_PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".

ASSIGN LC_InsName  = TRIM(STRING(P_PIN)) + " - " + {incl\FullName.i}
       LC_Treaty   = "Securities in R/I Treaties".

{incl\TM-MainX.i}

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
  DISPLAY LC_Treaty LC_InsName CB_CLOFBUS LC_Cur 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.UY_Based RIPATH.Quota_Share RIPATH.Use_MPL RIPATH.Facob_Mode[1] 
          RIPATH.Facob_Mode[2] RIPATH.Facob_Mode[3] RIPATH.Path_Date 
          RIPATH.Und_Year RIPATH.Path_Cur RIPATH.Surplus[1] 
          RIPATH.Facob_Lines[1] RIPATH.Surplus[2] RIPATH.Facob_Lines[2] 
          RIPATH.Surplus[3] RIPATH.Facob_Lines[3] 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE TOOLBAR-RECT RECT-21 B_ORDER B_Reports B_HELP B_Done CB_CLOFBUS 
         MAIN-BRW RIPATH.UY_Based RIPATH.Quota_Share RIPATH.Use_MPL 
         RIPATH.Facob_Mode[1] RIPATH.Facob_Mode[2] RIPATH.Facob_Mode[3] RSK-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW 
          FOR EACH {&MAIN-TABLE} {&MAIN-WHERE} NO-LOCK.
   GET FIRST MAIN-BRW.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID({&MAIN-TABLE}) NO-ERROR.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
-----------------------------------------------------------------*/
RETURN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


