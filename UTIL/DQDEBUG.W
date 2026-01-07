&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME SETUP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS SETUP-WIN 
/*------------------------------------------------------------------------
          File: util\SETUP-F.W
   Description: Debug
   Input Param: <none>
  Output Param: <none>
        Author: N. Salloum
       Created: 09/30/95 -  1:35 pm
------------------------------------------------------------------------*/
DEF VAR LI_SysRes AS INT NO-UNDO.
DEF VAR LI_GDIRes AS INT NO-UNDO.
DEF VAR LI_USERes AS INT NO-UNDO.

/* RUN lib\GetWRes.p (OUTPUT LI_SysRes,
                   OUTPUT LI_GDIRes,
                   OUTPUT LI_USERes). */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

DEF SHARED VAR GC_DIR           AS CHAR INIT ""          NO-UNDO.
DEF SHARED VAR GL_FRAME_OVERLAY AS LOG  INIT No          NO-UNDO.
DEF SHARED VAR GL_CREATE_ACCESS AS LOG  INIT Yes         NO-UNDO.
DEF SHARED VAR GI_RUNNING       AS INT  INIT 0           NO-UNDO.
DEF SHARED VAR GC_FISCAL        AS CHAR FORMAT "9999"    NO-UNDO.
DEF SHARED VAR GI_NbrTrans      AS INT                   NO-UNDO.
DEF SHARED VAR GC_TransLst      AS CHAR                  NO-UNDO.
DEF SHARED VAR GC_STATION       AS CHAR                  NO-UNDO.
DEF SHARED VAR GC_STACK         AS CHAR INIT ""          NO-UNDO.
DEF SHARED VAR GI_STACK-NO      AS INT  INIT 0           NO-UNDO.
DEF SHARED VAR GH_STACK         AS WIDGET-HANDLE         NO-UNDO.

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    RUN \dqprog\util\SesSetup.p.
&ENDIF

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

Def var hnext as Handle.
Def var hCurrent as Handle.      
Def var File-Name as char.
Def var L_Save   as LOG.
Def var L_Print  as LOG.
Def var L_Choice as LOG.
Def var CRLF as char NO-UNDO.
Def var i as int.
Def var Prog_no as int.
Def var L_OK as LOG.
DEF VAR LC_WORK AS CHAR                NO-UNDO.
DEF VAR WH_WORK AS WIDGET-HANDLE       NO-UNDO.
DEF VAR LD_WORK AS DECIMAL             NO-UNDO.
DEF VAR LL_WORK AS LOG                 NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DBG-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS GC_UserDept GI_UserLevel GC_UserUnits ~
L_APPEND GC_AppLang PROG-LIST GC_Language GL_Debug GL_Network GL_Develop ~
GL_UseLang GL_Admin RECT-2 B_PP B_NP B_SP B_GV B_ALL B_WS B_CLEAR B_SAVE ~
B_PRINT B_DONE 
&Scoped-Define DISPLAYED-OBJECTS GC_UserID GI_UserNo GC_UserDept ~
GI_UserLevel GC_UserUnits L_APPEND GC_AppLang PROG-LIST GC_Language ~
GL_Debug GL_Network GL_Develop GL_UseLang GL_Admin SystemRes GDIRes USERes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR SETUP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_ALL 
     LABEL "&All":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_CLEAR 
     IMAGE-UP FILE "icons/clear_u":U
     IMAGE-DOWN FILE "icons/clear_d":U
     LABEL "&Clear":L 
     SIZE 5.6 BY 1.38
     FONT 1.

DEFINE BUTTON B_DONE AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok2_u":U
     IMAGE-DOWN FILE "icons/ok2_d":U
     IMAGE-INSENSITIVE FILE "icons/ok2_h":U
     LABEL "OK":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 FONT 1.

DEFINE BUTTON B_GV 
     LABEL "&Global Variables":L 
     SIZE 23.8 BY 1.24
     FONT 4.

DEFINE BUTTON B_NP 
     LABEL "&Non Persistent":L 
     SIZE 21 BY 1.24
     FONT 4.

DEFINE BUTTON B_PP 
     LABEL "&Persistent":L 
     SIZE 15.4 BY 1.24
     FONT 4.

DEFINE BUTTON B_PRINT 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "P&rint...":L 
     SIZE 5.6 BY 1.38
     FONT 1.

DEFINE BUTTON B_SAVE 
     IMAGE-UP FILE "icons/save_u":U
     IMAGE-DOWN FILE "icons/save_d":U
     IMAGE-INSENSITIVE FILE "icons/save_h":U
     LABEL "&Save...":L 
     SIZE 5.6 BY 1.38
     FONT 1.

DEFINE BUTTON B_SP 
     LABEL "Session &Variables":L 
     SIZE 25.2 BY 1.24
     FONT 4.

DEFINE BUTTON B_WS 
     LABEL "&Windows":L 
     SIZE 15.4 BY 1.24
     FONT 4.

DEFINE {&NEW} SHARED VARIABLE GC_UserUnits AS CHARACTER INITIAL ? 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 67.2 BY 1.86
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE PROG-LIST AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 61.6 BY 8.81
     BGCOLOR 15 FGCOLOR 4 FONT 2 NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GC_UserDept AS CHARACTER FORMAT "XX":U INITIAL ? 
     LABEL "Unit" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     FGCOLOR 9  NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GC_UserID AS CHARACTER FORMAT "X(20)":U INITIAL ? 
     LABEL "User ID" 
     VIEW-AS FILL-IN 
     SIZE 23.8 BY 1.05
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE GDIRes AS DECIMAL FORMAT ">>9 %":U INITIAL 0 
     LABEL "GDI" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1.05
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GI_UserLevel AS INTEGER FORMAT "->,>>>,>>9":U INITIAL ? 
     LABEL "Level" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     FGCOLOR 9  NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GI_UserNo AS INTEGER FORMAT "999":U INITIAL ? 
     LABEL "User No" 
     VIEW-AS FILL-IN 
     SIZE 8.4 BY 1.05
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE SystemRes AS DECIMAL FORMAT ">>9 %":U INITIAL 0 
     LABEL "System" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1.05
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE USERes AS DECIMAL FORMAT ">>9 %":U INITIAL 0 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1.05
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GC_AppLang AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "English", "0",
"French", "1",
"Arabic", "2"
     SIZE 11.4 BY 1.86
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GC_Language AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "English", "0",
"French", "1",
"Arabic", "2"
     SIZE 11.4 BY 1.86
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 100.8 BY 3.43.

DEFINE {&NEW} SHARED VARIABLE GL_Admin AS LOGICAL INITIAL ? 
     LABEL "Administrator":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.4 BY .95
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GL_Debug AS LOGICAL INITIAL ? 
     LABEL "Debugging":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.2 BY .95
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GL_Develop AS LOGICAL INITIAL ? 
     LABEL "Development":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY .95
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GL_Network AS LOGICAL INITIAL ? 
     LABEL "Network":L 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .95
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE {&NEW} SHARED VARIABLE GL_UseLang AS LOGICAL INITIAL ? 
     LABEL "Use App.Lang.":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.4 BY .62
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE L_APPEND AS LOGICAL INITIAL ? 
     LABEL "Append":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .62
     FGCOLOR 9 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DBG-FRAME
     GC_UserID AT ROW 1.29 COL 14.4 COLON-ALIGNED
     GI_UserNo AT ROW 1.29 COL 53.6 COLON-ALIGNED
     GC_UserDept AT ROW 1.29 COL 74.6 COLON-ALIGNED
     GI_UserLevel AT ROW 1.29 COL 92.8 COLON-ALIGNED
     GC_UserUnits AT ROW 2.52 COL 16.4 NO-LABEL
     L_APPEND AT ROW 3.76 COL 89
     GC_AppLang AT ROW 4.62 COL 16.4 NO-LABEL
     PROG-LIST AT ROW 4.62 COL 41.6 NO-LABEL
     GC_Language AT ROW 7.19 COL 16.4 NO-LABEL
     GL_Debug AT ROW 9.38 COL 16.4
     GL_Network AT ROW 10.33 COL 16.4
     GL_Develop AT ROW 11.19 COL 16.4
     GL_UseLang AT ROW 12.14 COL 16.4
     GL_Admin AT ROW 12.81 COL 16.4
     B_PP AT ROW 14 COL 3.8
     B_NP AT ROW 14 COL 20.6
     B_SP AT ROW 14 COL 43
     B_GV AT ROW 14 COL 69.6
     B_ALL AT ROW 14 COL 96.2
     B_WS AT ROW 15.57 COL 3.8
     SystemRes AT ROW 15.57 COL 28.2 COLON-ALIGNED
     GDIRes AT ROW 15.57 COL 45.8 COLON-ALIGNED
     USERes AT ROW 15.57 COL 64.6 COLON-ALIGNED
     B_CLEAR AT ROW 15.57 COL 76.6
     B_SAVE AT ROW 15.57 COL 82.2
     B_PRINT AT ROW 15.57 COL 87.8
     B_DONE AT ROW 15.57 COL 96.2
     "Units:" VIEW-AS TEXT
          SIZE 7 BY .81 AT ROW 2.52 COL 9.4
     "App.Lang:" VIEW-AS TEXT
          SIZE 12 BY .81 AT ROW 4.62 COL 4.4
     "User Lang:" VIEW-AS TEXT
          SIZE 12.6 BY .81 AT ROW 7.19 COL 3.8
     "Settings:" VIEW-AS TEXT
          SIZE 10.6 BY .81 AT ROW 9.38 COL 5.8
     RECT-2 AT ROW 13.67 COL 2.4
    WITH 1 DOWN OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 105 BY 16.88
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
  CREATE WINDOW SETUP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Debugging Window - (c) Copyright 1995, Data Quest SAL"
         COLUMN             = 11.2
         ROW                = 4.52
         HEIGHT             = 17.05
         WIDTH              = 105.2
         MAX-HEIGHT         = 17.86
         MAX-WIDTH          = 109
         VIRTUAL-HEIGHT     = 17.86
         VIRTUAL-WIDTH      = 109
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.

IF NOT SETUP-WIN:LOAD-ICON("adeicon/debug%":U) THEN
    MESSAGE "Unable to load icon: adeicon/debug%"
            VIEW-AS ALERT-BOX WARNING BUTTONS OK.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME DBG-FRAME
                                                                        */
/* SETTINGS FOR RADIO-SET GC_AppLang IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR RADIO-SET GC_Language IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR FILL-IN GC_UserDept IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR FILL-IN GC_UserID IN FRAME DBG-FRAME
   SHARED NO-ENABLE                                                     */
/* SETTINGS FOR EDITOR GC_UserUnits IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR FILL-IN GDIRes IN FRAME DBG-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GI_UserLevel IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR FILL-IN GI_UserNo IN FRAME DBG-FRAME
   SHARED NO-ENABLE                                                     */
/* SETTINGS FOR TOGGLE-BOX GL_Admin IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR TOGGLE-BOX GL_Debug IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR TOGGLE-BOX GL_Develop IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR TOGGLE-BOX GL_Network IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR TOGGLE-BOX GL_UseLang IN FRAME DBG-FRAME
   SHARED                                                               */
/* SETTINGS FOR FILL-IN SystemRes IN FRAME DBG-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN USERes IN FRAME DBG-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(SETUP-WIN)
THEN SETUP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME DBG-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DBG-FRAME SETUP-WIN
ON GO OF FRAME DBG-FRAME
DO:
  APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ALL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ALL SETUP-WIN
ON CHOOSE OF B_ALL IN FRAME DBG-FRAME /* All */
DO:
   B_CLEAR:SENSITIVE = yes.
   APPLY "CHOOSE" TO B_CLEAR IN FRAME DBG-FRAME.
   ASSIGN L_APPEND = yes
          L_APPEND:SCREEN-VALUE = "Yes".
   APPLY "CHOOSE" TO B_NP IN FRAME DBG-FRAME.
   APPLY "CHOOSE" TO B_PP IN FRAME DBG-FRAME.
   APPLY "CHOOSE" TO B_WS IN FRAME DBG-FRAME.
   APPLY "CHOOSE" TO B_GV IN FRAME DBG-FRAME.
   APPLY "CHOOSE" TO B_SP IN FRAME DBG-FRAME.
   ASSIGN L_APPEND = no
          L_APPEND:SCREEN-VALUE = "No".

   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_CLEAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CLEAR SETUP-WIN
ON CHOOSE OF B_CLEAR IN FRAME DBG-FRAME /* Clear */
DO:
   ASSIGN B_ALL:SENSITIVE = yes
          PROG-LIST:SCREEN-VALUE = ""
          B_NP:SENSITIVE  = yes
          B_WS:SENSITIVE  = yes
          B_PP:SENSITIVE  = yes
          B_SP:SENSITIVE  = yes
          B_GV:SENSITIVE  = yes.   
   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DONE SETUP-WIN
ON CHOOSE OF B_DONE IN FRAME DBG-FRAME /* OK */
DO:
   L_OK = False.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GV
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GV SETUP-WIN
ON CHOOSE OF B_GV IN FRAME DBG-FRAME /* Global Variables */
DO:
   DEF VAR i AS INT NO-UNDO.
   DEF VAR LC_STACK AS CHAR NO-UNDO.
   DEF VAR LC_STACK_ENTRY AS CHAR NO-UNDO.
   
   ASSIGN PROG-LIST:SCREEN-VALUE = IF L_APPEND:SCREEN-VALUE = "Yes"
                      THEN PROG-LIST:SCREEN-VALUE + CRLF + CRLF ELSE ""
          PROG-LIST:SCREEN-VALUE = PROG-LIST:SCREEN-VALUE + 
                      "SESSION'S GLOBAL VARIABLES:" + CRLF + CRLF.
   ASSIGN GL_DEBUG 
          GL_DEVELOP
          GL_NETWORK 
          GL_ADMIN 
          GL_USELANG
          GC_APPLANG
          GC_LANGUAGE
          GI_USERLEVEL
          GC_USERDEPT
          GC_USERUNITS.
                              
   IF GC_STACK = "" THEN LC_STACK = "None".
   ELSE DO:
      LC_STACK = CRLF + 
                 " MODULE-NAME  THIS-PROCEDURE  CURRENT-WINDOW  PREV-PROCEDURE" + CRLF +
                 " -----------  --------------  --------------  --------------" + CRLF.
      DO i = 1 TO NUM-ENTRIES(GC_STACK):
         Assign LC_STACK_ENTRY = ENTRY(i, GC_STACK).
                LC_STACK = LC_STACK + " " + 
                           string(       ENTRY(1, LC_STACK_ENTRY, ":")   , "X(12)") + " " +
                           string(substr(ENTRY(2, LC_STACK_ENTRY, ":"),4), "X(15)") + " " +
                           string(substr(ENTRY(3, LC_STACK_ENTRY, ":"),4), "X(15)") + " " +
                           string(substr(ENTRY(4, LC_STACK_ENTRY, ":"),4), "X(15)") +
                           CRLF.
      END.
   END.
   Prog-List:SCREEN-VALUE = Prog-List:SCREEN-VALUE +
        "         PROGRESS = " + PROGRESS + " Version " + PROVERSION + CRLF +
        "       GL_NETWORK = " + (IF GL_NETWORK THEN "Yes" ELSE "No") + CRLF +
        "       GC_STATION = [" + GC_STATION + "]" + CRLF +
        "           GC_DIR = [" + GC_DIR + "]" + CRLF +
        "         GL_DEBUG = " + (IF GL_DEBUG THEN "Yes" ELSE "No") + CRLF +
        " GL_FRAME_OVERLAY = " + (IF GL_FRAME_OVERLAY THEN "Yes" ELSE "No") + CRLF +
        " GL_CREATE_ACCESS = " + (IF GL_CREATE_ACCESS THEN "Yes" ELSE "No") + CRLF +
        "         GL_ADMIN = " + (IF GL_ADMIN THEN "Yes" ELSE "No") + CRLF +
        "       GL_DEVELOP = " + (IF GL_DEVELOP THEN "Yes" ELSE "No") + CRLF +
        "       GC_APPLANG = [" + GC_APPLANG + "]" + CRLF +
        "       GL_USELANG = [" + (IF GL_USELANG THEN "Application" ELSE "User") + "]" + CRLF +
        "        GC_USERID = [" + GC_USERID + "]" + CRLF +
        "      GC_LANGUAGE = [" + GC_LANGUAGE + "]" + CRLF +
        "      GC_USERDEPT = [" + GC_USERDEPT + "]" + CRLF +
        "     GC_USERUNITS = [" + TRIM(GC_USERUNITS) + "]" + CRLF +
        "     GI_USERLEVEL = [" + STRING(GI_USERLEVEL,">9") + "]" + CRLF +
        "        GI_USERNO = [" + STRING(GI_USERNO,">>>9") + "]" + CRLF +
        "        GC_FISCAL = [" + GC_FISCAL + "]" + CRLF + CRLF +
        "       GI_RUNNING = [" + STRING(GI_RUNNING,">>>9") + "]" + CRLF + CRLF +
        "      GI_NBRTRANS = [" + STRING(GI_NbrTrans,">>>9") + "]" + CRLF + CRLF +
        "    WINDOWS STACK :" + LC_STACK + CRLF + CRLF.
    IF GI_NBRTRANS > 0 THEN 
       DO:
          Prog-List:SCREEN-VALUE = Prog-List:SCREEN-VALUE +
                  "     TRANSACTIONS :" + CRLF.
          DO i = 1 TO NUM-ENTRIES(GC_TransLst):
             Prog-List:SCREEN-VALUE = Prog-List:SCREEN-VALUE +
                                      ENTRY(i, GC_TransLst) + CRLF.
          END.
          Prog-List:SCREEN-VALUE = Prog-List:SCREEN-VALUE + 
                             "END OF TRANSACTIONS." + CRLF.
       END.
                                    
   B_GV:SENSITIVE = IF L_APPEND:SCREEN-VALUE = "Yes" THEN no ELSE yes.
   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_NP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NP SETUP-WIN
ON CHOOSE OF B_NP IN FRAME DBG-FRAME /* Non Persistent */
DO:
   ASSIGN Prog_no = 1
          i = 0
          PROG-LIST:SCREEN-VALUE = IF L_APPEND:SCREEN-VALUE = "Yes"
                      THEN PROG-LIST:SCREEN-VALUE + CRLF + CRLF ELSE ""
          PROG-LIST:SCREEN-VALUE = PROG-LIST:SCREEN-VALUE + 
                      "NON-PERSISTENT PROCEDURES STACK:" + CRLF + CRLF.

   DO WHILE PROGRAM-NAME(Prog_no) <> ?:
      i = i + 1.
      Prog-List:SCREEN-VALUE = Prog-List:SCREEN-VALUE + 
                               string(i, ">>>9") + " - " +
                               PROGRAM-NAME(Prog_no) + CRLF.
      Prog_no = Prog_no + 1.
   END.
   B_NP:SENSITIVE = IF L_APPEND:SCREEN-VALUE = "Yes" THEN no ELSE yes.
   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_PP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PP SETUP-WIN
ON CHOOSE OF B_PP IN FRAME DBG-FRAME /* Persistent */
DO:
   ASSIGN hCurrent = SESSION:FIRST-PROCEDURE
          i = 0
          PROG-LIST:SCREEN-VALUE = IF L_APPEND:SCREEN-VALUE = "Yes"
                      THEN PROG-LIST:SCREEN-VALUE + CRLF + CRLF ELSE ""
          PROG-LIST:SCREEN-VALUE = PROG-LIST:SCREEN-VALUE + 
                      "PERSISTENT PROCEDURES STACK:" + CRLF + CRLF.

   DO WHILE VALID-HANDLE(hCurrent):
      hNext = IF VALID-HANDLE(hCurrent:NEXT-SIBLING) 
                 THEN hCurrent:NEXT-SIBLING
                 ELSE ?.
      i = i + 1.
      Prog-List:SCREEN-VALUE = Prog-List:SCREEN-VALUE + 
                               string(i, ">>>9") + " - " + 
                               hCurrent:FILE-NAME + 
                               (IF hCurrent:PRIVATE-DATA <> ? 
                                   THEN ("(" + hCurrent:PRIVATE-DATA + ")")
                                   ELSE ("(?)")) + CRLF. 
      hCurrent = hNext.
   END.
   B_PP:SENSITIVE = IF L_APPEND:SCREEN-VALUE = "Yes" THEN no ELSE yes.
   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_PRINT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PRINT SETUP-WIN
ON CHOOSE OF B_PRINT IN FRAME DBG-FRAME /* Print... */
DO:
   File-Name = "DBG" + string(GI_UserNo, "999") + ".dqd".
   L_SAVE = PROG-LIST:SAVE-FILE(File-Name).
   IF File-Name <> "" 
      THEN RUN lib\PrinTxt.p(File-Name).
   File-Name = "".
   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SAVE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SAVE SETUP-WIN
ON CHOOSE OF B_SAVE IN FRAME DBG-FRAME /* Save... */
DO:
   File-Name = "DBG" + string(GI_UserNo, "999").
   SYSTEM-DIALOG GET-FILE File-Name
          TITLE "Save DQ-DEBUG File on..."
          FILTERS "DQ Debug    *.dqd" "*.dqd"
          INITIAL-FILTER 1
          ASK-OVERWRITE
          SAVE-AS
          CREATE-TEST-FILE
          DEFAULT-EXTENSION "dqd"
          USE-FILENAME
          UPDATE L_SAVE IN WINDOW ACTIVE-WINDOW.
   IF L_SAVE THEN
      DO:
         L_SAVE = PROG-LIST:SAVE-FILE(File-Name).
      END.

   ASSIGN B_NP:SENSITIVE = yes
          B_WS:SENSITIVE = yes
          
          B_PP:SENSITIVE = yes.
   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.       
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SP SETUP-WIN
ON CHOOSE OF B_SP IN FRAME DBG-FRAME /* Session Variables */
DO:
   ASSIGN PROG-LIST:SCREEN-VALUE = IF L_APPEND:SCREEN-VALUE = "Yes"
                      THEN PROG-LIST:SCREEN-VALUE + CRLF + CRLF ELSE ""
          PROG-LIST:SCREEN-VALUE = PROG-LIST:SCREEN-VALUE + 
                      "SESSION PARAMETERS:" + CRLF + CRLF.
   Prog-List:SCREEN-VALUE = Prog-List:SCREEN-VALUE +
        "       APPL-ALERT-BOXES = " + (IF SESSION:APPL-ALERT-BOXES THEN "Yes" ELSE "No") + CRLF +
        "             BATCH-MODE = " + (IF SESSION:BATCH-MODE THEN "Yes" ELSE "No") + CRLF +
        "                CHARSET = [" + SESSION:CHARSET + "]" + CRLF +
        "      DATA-ENTRY-RETURN = " + (IF SESSION:DATA-ENTRY-RETURN THEN "Yes" ELSE "No") + CRLF +
        "            DATE-FORMAT = [" + SESSION:DATE-FORMAT + "]" + CRLF +
        "           DISPLAY-TYPE = [" + SESSION:DISPLAY-TYPE + "]" + CRLF +
        "      IMMEDIATE-DISPLAY = " + (IF SESSION:IMMEDIATE-DISPLAY THEN "Yes" ELSE "No") + CRLF +
        "  MULTITASKING-INTERVAL = " + STRING(SESSION:MULTITASKING-INTERVAL, ">>>9") + CRLF +
        "         NUMERIC-FORMAT = [" + SESSION:NUMERIC-FORMAT + "]" + CRLF +
        " PRINTER-CONTROL-HANDLE = [" + STRING(SESSION:PRINTER-CONTROL-HANDLE,">>>>9") + "]" + CRLF +
        "      SUPPRESS-WARNINGS = " + (IF SESSION:SUPPRESS-WARNINGS THEN "Yes" ELSE "No") + CRLF +
        "     SYSTEM-ALERT-BOXES = " + (IF SESSION:SYSTEM-ALERT-BOXES THEN "Yes" ELSE "No") + CRLF +        
        "         TEMP-DIRECTORY = [" + GC_Dir + "]" + CRLF +
        "                THREE-D = " + (IF SESSION:THREE-D THEN "Yes" ELSE "No").

   B_SP:SENSITIVE = IF L_APPEND:SCREEN-VALUE = "Yes" THEN no ELSE yes.
   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_WS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_WS SETUP-WIN
ON CHOOSE OF B_WS IN FRAME DBG-FRAME /* Windows */
DO:
   ASSIGN hCurrent = SESSION:FIRST-CHILD
          i = 0
          PROG-LIST:SCREEN-VALUE = IF L_APPEND:SCREEN-VALUE = "Yes"
                      THEN PROG-LIST:SCREEN-VALUE + CRLF + CRLF ELSE ""
          PROG-LIST:SCREEN-VALUE = PROG-LIST:SCREEN-VALUE + 
                         "SESSION'S WINDOWS STACK:" + CRLF + CRLF.

   DO WHILE VALID-HANDLE(hCurrent):
      hNext = IF VALID-HANDLE(hCurrent:NEXT-SIBLING) 
                 THEN hCurrent:NEXT-SIBLING
                 ELSE ?.
      i = i + 1.
      Prog-List:SCREEN-VALUE = Prog-List:SCREEN-VALUE + 
                               string(i, ">>>9") + " - " + 
                               hCurrent:TITLE + CRLF.
      hCurrent = hNext.
   END.
   B_WS:SENSITIVE = IF L_APPEND:SCREEN-VALUE = "Yes" THEN no ELSE yes.
   APPLY "ENTRY" TO PROG-LIST IN FRAME DBG-FRAME.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PROG-LIST
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROG-LIST SETUP-WIN
ON ENTRY OF PROG-LIST IN FRAME DBG-FRAME
DO:
   IF L_APPEND:SCREEN-VALUE = "No" 
      THEN ASSIGN B_NP:SENSITIVE  = yes
                  B_WS:SENSITIVE  = yes
                  B_PP:SENSITIVE  = yes
                  B_SP:SENSITIVE  = yes
                  B_GV:SENSITIVE  = yes.

   IF PROG-LIST:SCREEN-VALUE = ""
      THEN ASSIGN B_SAVE:SENSITIVE  = no
                  B_PRINT:SENSITIVE = no
                  B_CLEAR:SENSITIVE = no.
      ELSE ASSIGN B_SAVE:SENSITIVE  = yes
                  B_PRINT:SENSITIVE = yes
                  B_CLEAR:SENSITIVE = yes.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK SETUP-WIN 


/* ***************************  Main Block  *************************** */
{\dqprog\incl\BtnHelp.i}

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME}
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       SystemRes = LI_SysRes
       GDIRes    = LI_GDIRes
       USERes    = LI_USERes.


/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
DO:
   L_OK = False.
   RETURN NO-APPLY.
END.

/* These events will close the window and terminate the procedure.      */
/* (NOTE: this will override any user-defined triggers previously       */
/*  defined on the window.)                                             */

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* Best default for GUI applications is...                              */

PAUSE 0 BEFORE-HIDE.
ENABLE ALL EXCEPT GC_UserID GI_UserNo GL_Network SystemRes GDIRes USERes
  WITH FRAME DBG-FRAME.

DISPLAY GC_UserID 
        GI_UserNo 
        GL_Network
        SystemRes GDIRes USERes
   WITH FRAME DBG-FRAME IN WINDOW {&WINDOW-NAME}.

ASSIGN CRLF = chr(13) + chr(10)
       L_OK = True
       L_APPEND = False.

PROG-LIST = "".

REPEAT WHILE L_OK = True:

  UPDATE 
        GC_UserDept
        GI_UserLevel 
        GC_UserUnits 
        GC_Language 
        GL_UseLang 
        GL_Debug
        GL_Develop 
        GC_AppLang 
        GL_Admin 
        L_APPEND
        PROG-List
        B_PP B_NP B_SP B_GV B_ALL
        B_WS B_CLEAR B_SAVE B_PRINT B_DONE
        WITH FRAME DBG-FRAME
/*              VIEW-AS DIALOG-BOX */
                IN WINDOW {&WINDOW-NAME}.
END.

RETURN.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI SETUP-WIN _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(SETUP-WIN)
  THEN DELETE WIDGET SETUP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI SETUP-WIN _DEFAULT-ENABLE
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
  DISPLAY GC_UserID GI_UserNo GC_UserDept GI_UserLevel GC_UserUnits L_APPEND 
          GC_AppLang PROG-LIST GC_Language GL_Debug GL_Network GL_Develop 
          GL_UseLang GL_Admin SystemRes GDIRes USERes 
      WITH FRAME DBG-FRAME IN WINDOW SETUP-WIN.
  ENABLE GC_UserDept GI_UserLevel GC_UserUnits L_APPEND GC_AppLang PROG-LIST 
         GC_Language GL_Debug GL_Network GL_Develop GL_UseLang GL_Admin RECT-2 
         B_PP B_NP B_SP B_GV B_ALL B_WS B_CLEAR B_SAVE B_PRINT B_DONE 
      WITH FRAME DBG-FRAME IN WINDOW SETUP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-DBG-FRAME}
  VIEW SETUP-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


