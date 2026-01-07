&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\re\ttysecur.w
      PURPOSE:  R/I Path Treaties
   PARAMETERS:  Input        PATH-Recid
                Input        TTY-Type
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  July 12, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           TTYSECUR
&SCOPED-DEFINE MAIN-TABLE       TTYSECUR
&SCOPED-DEFINE MAIN-KEY         TTYSECUR.Class_Code
&SCOPED-DEFINE MAIN-KEY1        TTYSECUR.Path_Seq
&SCOPED-DEFINE MAIN-KEY2        TTYSECUR.Type
&SCOPED-DEFINE MAIN-KEY3        TTYSECUR.PIN
&SCOPED-DEFINE MAIN-LOG         TTYSECUR.Class_Code + "-" + string(TTYSECUR.Path_Seq,"999")~
  + "-" + TTYSECUR.Type + "." + trim(string(TTYSECUR.PIN,">>>>>>>9"))
&SCOPED-DEFINE MAIN-WHERE       WHERE TTYSECUR.Class_Code = RIPATH.Class_Code AND ~
 TTYSECUR.Path_Seq = RIPATH.Path_Seq AND TTYSECUR.Type = TTY-Type NO-LOCK,~
 EACH PERSONS OF TTYSECUR
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     LC_RIPATH1 RIPATH-NAME1 LC_Treaty1 SEC_NAME cNote
&SCOPED-DEFINE MKL              {&MAIN-KEY3}
&SCOPED-DEFINE M-DEL-MSG        "Security PIN: " + string({&MAIN-KEY3},">>>>>>>9") SKIP(1) ~
                                "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY3}:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          TTYSECUR.Sec_Refer
&SCOPED-DEFINE MAIN-VALIDATE    insur\re\TTYSecur.vld

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER PATH-RECID AS RECID.
    DEF INPUT PARAMETER TTY-Type   AS CHAR.
    DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE.
&ELSE
   DO:
      DEF VAR PATH-RECID AS RECID NO-UNDO.
      DEF VAR TTY-Type   AS CHAR  NO-UNDO.
      TTY-Type = "S1".
      FIND RIPATH WHERE RIPATH.Class_Code = "FAP" AND RIPATH.Path_Seq = 13
           NO-LOCK NO-ERROR.
      IF AVAILABLE RIPATH THEN PATH-RECID = RECID(RIPATH).
                          ELSE PATH-RECID = ?.
   END.
&ENDIF


{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LL_AllowCo      AS LOG   NO-UNDO.
DEF VAR LL_CanEdit      AS LOG   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES TTYSECUR PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW TTYSECUR.PIN ~
(PERSONS.FirstName +  " "  +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) ~
TTYSECUR.Sec_Share TTYSECUR.Sec_Refer 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH TTYSECUR ~
      WHERE TTYSECUR.Class_Code = RIPATH.Class_Code ~
 AND TTYSECUR.Path_Seq = RIPATH.Path_Seq ~
 AND TTYSECUR.Type = TTY-Type NO-LOCK, ~
      EACH PERSONS OF TTYSECUR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW TTYSECUR PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW TTYSECUR


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS RIPATH.PathType RIPATH.ActivePath 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES RIPATH
&Scoped-define FIRST-ENABLED-TABLE RIPATH
&Scoped-Define ENABLED-OBJECTS RECT-17 B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS RIPATH.PathType RIPATH.ActivePath ~
RIPATH.RIPathName RIPATH.HeaderName 
&Scoped-Define DISPLAYED-OBJECTS LC_Treaty Tot_Shares Shares_Msg LC_RIPATH 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL LC_Treaty Tot_Shares Shares_Msg 
&Scoped-define List-2 TTYSECUR.Sec_Refer TTYSECUR.Sec_Share ~
TTYSECUR.Brokerage 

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
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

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

DEFINE VARIABLE LC_RIPATH AS CHARACTER FORMAT " X(256)":U 
     LABEL "R/I Path" 
      VIEW-AS TEXT 
     SIZE 15.6 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Treaty AS CHARACTER FORMAT "X(256)":U INITIAL "Catastrophy Excess of Loss 3 Treaty Securities" 
     VIEW-AS FILL-IN 
     SIZE 72.6 BY 1.24
     BGCOLOR 15 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05 NO-UNDO.

DEFINE VARIABLE Shares_Msg AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 87 BY 1.24
     BGCOLOR 15 FGCOLOR 12 FONT 23.

DEFINE VARIABLE Tot_Shares AS DECIMAL FORMAT ">>>9.99%":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 16.6 BY 1.24
     BGCOLOR 14 FGCOLOR 1 FONT 23.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 18.8 BY 1.81
     BGCOLOR 14 .

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 75 BY 1.81
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 89.8 BY 1.86
     BGCOLOR 15 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 108.6 BY 1.86.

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

DEFINE VARIABLE cNote AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 51 BY 1.71 NO-BOX 
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIPATH1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "R/I Path" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Treaty1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 79.6 BY 1.38
     BGCOLOR 15 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE RIPATH-NAME1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 66.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE SEC_NAME AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 81.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 83.2 BY 2
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-35
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 52.6 BY 3.62.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 109.6 BY 1.86.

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
      TTYSECUR, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      TTYSECUR.PIN FORMAT ">>>>>>>>9" COLUMN-FGCOLOR 4
      (PERSONS.FirstName +  " "  +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) COLUMN-LABEL "Security / Risk Carrier Name" FORMAT "X(64)"
            COLUMN-FONT 4
      TTYSECUR.Sec_Share
      TTYSECUR.Sec_Refer
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 108.8 BY 10.43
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
         AT COL 25.21 ROW 3.64
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_RIPATH1 AT ROW 1.43 COL 14.2 COLON-ALIGNED
     RIPATH-NAME1 AT ROW 1.43 COL 30.4 COLON-ALIGNED NO-LABEL
     LC_Treaty1 AT ROW 3.29 COL 15.8 COLON-ALIGNED NO-LABEL
     TTYSECUR.PIN AT ROW 5.57 COL 14.2 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     SEC_NAME AT ROW 5.57 COL 27.8 COLON-ALIGNED NO-LABEL
     TTYSECUR.Sec_Refer AT ROW 7.43 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 42 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TTYSECUR.Sec_Share AT ROW 9 COL 14.2 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     TTYSECUR.Brokerage AT ROW 9 COL 97.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Brokerage Fee"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     cNote AT ROW 10.33 COL 59.6 NO-LABEL
     B_OK_MAIN AT ROW 17.33 COL 4 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.33 COL 20 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 17.33 COL 80.2
     BN_Prev_Main AT ROW 17.33 COL 85.8
     BN_Next_Main AT ROW 17.33 COL 91.4
     BN_Last_Main AT ROW 17.33 COL 97
     B_HELP_MAIN AT ROW 17.33 COL 103.8 HELP
          "Help"
     RECT-18 AT ROW 2.95 COL 16.2
     RECT-8 AT ROW 17.1 COL 2.2
     RECT-35 AT ROW 8.81 COL 58.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 112.2 BY 19.29
         FONT 8
         TITLE "R/I Path Treaty Security":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.38 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.38 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.38 COL 87.6 HELP
          "Change Order"
     B_Reports AT ROW 1.38 COL 93.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 98.8 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 104.4 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.52 COL 79.4 COLON-ALIGNED NO-LABEL
     RIPATH.PathType AT ROW 3.1 COL 95.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standalone", "1":U,
"Header", "2":U,
"Child", "3":U
          SIZE 14.8 BY 2.05 TOOLTIP "Path type"
          FGCOLOR 4 FONT 4
     RIPATH.ActivePath AT ROW 4.33 COL 81
          VIEW-AS TOGGLE-BOX
          SIZE 10.2 BY .86 TOOLTIP "R/I Path Active?"
          FGCOLOR 3 FONT 4
     LC_Treaty AT ROW 5.67 COL 3.8 NO-LABEL
     Tot_Shares AT ROW 5.67 COL 91.8 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 7.29 COL 2.6 HELP
          "Select Risk Carrier"
     Shares_Msg AT ROW 18.38 COL 12.2 NO-LABEL
     LC_RIPATH AT ROW 3.14 COL 9.8 COLON-ALIGNED
     RIPATH.RIPathName AT ROW 3.14 COL 25.8 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 67.4 BY .62 TOOLTIP "R/I Path Name"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     RIPATH.HeaderName AT ROW 3.86 COL 9.8 COLON-ALIGNED
          LABEL "Header" FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 65.8 BY .62 TOOLTIP "R/I Path Header Name"
          BGCOLOR 7 FGCOLOR 11 FONT 4
     "Status:" VIEW-AS TEXT
          SIZE 7.8 BY 1.24 AT ROW 18.38 COL 2.6
     "Tot.Shares:" VIEW-AS TEXT
          SIZE 12.8 BY 1.24 AT ROW 5.67 COL 79
     RECT-17 AT ROW 5.38 COL 92.4
     RECT-19 AT ROW 5.38 COL 2.6
     TOOLBAR-RECT AT ROW 1.14 COL 2.4
     RECT-20 AT ROW 18.1 COL 10.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 112.4 BY 19.29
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
         TITLE              = "R/I Path Treaty Securities"
         COLUMN             = 15.6
         ROW                = 2.67
         HEIGHT             = 19.29
         WIDTH              = 112.4
         MAX-HEIGHT         = 19.29
         MAX-WIDTH          = 123.4
         VIRTUAL-HEIGHT     = 19.29
         VIRTUAL-WIDTH      = 123.4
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
/* BROWSE-TAB MAIN-BRW Tot_Shares MAIN-FRAME */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "TTYSECUR-MAIN".

/* SETTINGS FOR FILL-IN RIPATH.HeaderName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN LC_RIPATH IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Treaty IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       ORDER-FILL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.RIPathName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN Shares_Msg IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Tot_Shares IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN TTYSECUR.Brokerage IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "TTYSECUR-FORM".

/* SETTINGS FOR EDITOR cNote IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cNote:READ-ONLY IN FRAME MAIN-UPDATE-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_RIPATH1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Treaty1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TTYSECUR.PIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-35 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH-NAME1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SEC_NAME IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN TTYSECUR.Sec_Refer IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN TTYSECUR.Sec_Share IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.TTYSECUR,ims.PERSONS OF ims.TTYSECUR"
     _Options          = "NO-LOCK"
     _Where[1]         = "TTYSECUR.Class_Code = RIPATH.Class_Code
 AND TTYSECUR.Path_Seq = RIPATH.Path_Seq
 AND TTYSECUR.Type = TTY-Type"
     _FldNameList[1]   > ims.TTYSECUR.PIN
"TTYSECUR.PIN" ? ">>>>>>>>9" "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  +  IF (TRIM(PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + PERSONS.Maiden + "")""))" "Security / Risk Carrier Name" "X(64)" ? ? ? 4 ? ? ? no ?
     _FldNameList[3]   = ims.TTYSECUR.Sec_Share
     _FldNameList[4]   = ims.TTYSECUR.Sec_Refer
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* R/I Path Treaty Security */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.ActivePath
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.ActivePath MAIN-WIN
ON VALUE-CHANGED OF RIPATH.ActivePath IN FRAME MAIN-FRAME /* Active */
DO:
  {incl\NoChgTB.i}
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


&Scoped-define SELF-NAME TTYSECUR.Brokerage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TTYSECUR.Brokerage MAIN-WIN
ON ENTRY OF TTYSECUR.Brokerage IN FRAME MAIN-UPDATE-FRAME /* Brokerage Fee */
DO:
   cNote:SCREEN-VALUE = "Enter 0% to apply the Related Treaty Account Brokerage Fee%," +
                        " therwise enter the Brokerage Fee% to use for this Security.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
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
   IF AVAILABLE TTYSECUR THEN
      IF TTY-Type = "QS" AND 
         NOT RIPATH.Quota_Share 
         THEN Assign B_Add:Sensitive = no.
         ELSE Assign B_Add:Sensitive = yes AND
                                      (ENTRY(1,B_Add:PRIVATE-DATA) = "1").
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
   IF AVAILABLE TTYSECUR THEN DO:
      IF INDEX("234", RIPATH.Path_Status) > 0 THEN
         ASSIGN B_Add:Sensitive    = GL_Develop
                B_Edit:Sensitive   = LL_CanEdit AND (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
                B_Delete:Sensitive = LL_CanEdit AND (ENTRY(1,B_Delete:PRIVATE-DATA) = "1").
      IF TTY-Type = "QS" AND
         TTYSECUR.PIN = GI_COPIN THEN
         ASSIGN B_Delete:Sensitive = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.PathType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.PathType MAIN-WIN
ON VALUE-CHANGED OF RIPATH.PathType IN FRAME MAIN-FRAME /* Type */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME TTYSECUR.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TTYSECUR.PIN MAIN-WIN
ON HELP OF TTYSECUR.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        SEC_NAME
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\FldHelp.i "help\InsurCo.w (no, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TTYSECUR.PIN MAIN-WIN
ON LEAVE OF TTYSECUR.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        SEC_NAME
  &SCOPED-DEFINE DISPLAY-MSG       yes
  &SCOPED-DEFINE MAIN-UNIQUE       MAIN-BUFFER.Class_Code = RIPATH.Class_Code AND ~
      MAIN-BUFFER.Path_Seq = RIPATH.Path_Seq AND ~
      MAIN-BUFFER.Type = TTY-Type AND ~
      MAIN-BUFFER.PIN = INTEGER({&SELF-NAME}:SCREEN-VALUE)
  {incl\TM-MUniq.i}
  Assign {&SELF-NAME}.
  {incl\IFHelpGo.i}
  FIND PERSONS WHERE PERSONS.PIN = TTYSECUR.PIN NO-LOCK NO-ERROR.
  IF AVAILABLE PERSONS THEN DO:
     ASSIGN SEC_NAME:SCREEN-VALUE = {incl\FullName.i}.
     IF PERSONS.Gender <> "I" THEN DO:
        RUN ErrorMsg(TRIM(SEC_NAME:SCREEN-VALUE) + " must be an INSURANCE Co.").
        RETURN NO-APPLY.
     END.
     FIND INSURCO WHERE INSURCO.PIN = TTYSECUR.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE INSURCO THEN DO:
        RUN ErrorMsg(TRIM(SEC_NAME:SCREEN-VALUE) + " is Not Defined in Insurance Cies. Table!").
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
  IF NOT LL_AllowCo AND
     TTYSECUR.PIN = GI_CoPIN THEN DO:
     RUN ErrorMsg("As the Issuing Company, you Cannot be a Security under this Treaty!").
     RETURN NO-APPLY.
  END.
  ASSIGN TTYSECUR.Class_Code = RIPATH.Class_Code
         TTYSECUR.Path_Seq   = RIPATH.Path_Seq
         TTYSECUR.Type       = TTY-Type.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TTYSECUR.Sec_Share
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TTYSECUR.Sec_Share MAIN-WIN
ON LEAVE OF TTYSECUR.Sec_Share IN FRAME MAIN-UPDATE-FRAME /* Share% */
DO:
  Assign TTYSECUR.Sec_Share
         TTYSECUR.PIN.
         
  IF TTYSECUR.Sec_Share <= 0 OR TTYSECUR.Sec_Share > 100 THEN
     RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND RIPATH WHERE RECID(RIPATH) = PATH-RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".

FIND CLOFBUS WHERE CLOFBUS.Class_Code = RIPATH.Class_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CLOFBUS THEN RETURN "ERROR".

ASSIGN LC_RIPATH  = RIPATH.Class_Code + "-" + string(RIPATH.Path_Seq,"999")
       LI_Work    = LOOKUP(TTY-Type, "QS,S1,S2,S3,F1,F2,F3,W1,W2,W3,C1,C2,C3,L1,L2,L3").
IF LI_Work = 0 THEN RETURN "ERROR".
IF LI_Work < 2 THEN
   ASSIGN LC_Treaty  = "Quota Share"
          LL_AllowCo = yes.
ELSE DO:
   IF LI_Work < 8 THEN DO:      /* Surplus */
      ASSIGN LC_Treaty = "RI-" + (IF LI_Work < 5 THEN "SURPLUS" ELSE "FACOB") +
                         "-SEC-MBR".
      RUN lib\GetParam.p ("_SYSTEM.INI", LC_Treaty, OUTPUT LC_Work).
      IF RETURN-VALUE = "ERROR" THEN
         ASSIGN LL_AllowCo = no.
      ELSE
         ASSIGN LL_AllowCo = (LC_Work = "Yes").
   END.
   ELSE
      ASSIGN LL_AllowCo = no.

   ASSIGN LI_Work   = LOOKUP(SUBSTR(TTY-Type,1,1), "S,F,W,C,L")
          LC_Treaty = ENTRY(LI_Work, "Surplus,Facob,Working Excess of Loss,Catastrophy Excess of Loss,Stop Loss") +
                      " " + SUBSTR(TTY-Type,2,1).       
END.
ASSIGN LC_Treaty1   = LC_Treaty + " Treaty Security"
       LC_Treaty    = LC_Treaty + " Treaty Securities"
       RIPATH-NAME1 = RIPATH.RIPathName
       LC_RIPATH1   = LC_RIPATH.     

RUN lib\CanDoIt.p  ("RIPATH", "EditLocked", OUTPUT LL_CanEdit).
LL_CanEdit = LL_CanEdit OR GL_Develop.
RUN MAIN-AFTER-EDIT.
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\re\ttysecur.msc}             /* TTYSECUR Special Code */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Accounts MAIN-WIN 
PROCEDURE Accounts :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  DO WITH FRAME MAIN-FRAME:  
     ASSIGN FRAME MAIN-UPDATE-FRAME:Visible = no
            FRAME ORDER-FRAME:Visible = no
            FRAME MAIN-FRAME:Sensitive = no
            FRAME MAIN-FRAME:Visible = no
            GH_MENU-ITEM = ?
            GI_RUNNING   = GI_RUNNING + 1.

     RUN insur\re\treaty.w (PATH-RECID, TTY-Type).

     ASSIGN FRAME MAIN-FRAME:Visible   = yes
            FRAME MAIN-FRAME:Sensitive = yes.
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
  DISPLAY LC_Treaty Tot_Shares Shares_Msg LC_RIPATH 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE RIPATH THEN 
    DISPLAY RIPATH.PathType RIPATH.ActivePath RIPATH.RIPathName RIPATH.HeaderName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-17 B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         RIPATH.PathType RIPATH.ActivePath MAIN-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_RIPATH1 RIPATH-NAME1 LC_Treaty1 SEC_NAME cNote 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE TTYSECUR THEN 
    DISPLAY TTYSECUR.PIN TTYSECUR.Sec_Refer TTYSECUR.Sec_Share TTYSECUR.Brokerage 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE TTYSECUR.PIN TTYSECUR.Sec_Refer TTYSECUR.Sec_Share B_OK_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-WIN 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
{incl\ErrorMsg.i}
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
   Purpose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
            of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
            holds the Security Vector.
-----------------------------------------------------------------*/
  {incl\TM-IPUBt.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


