&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME MAIN-WINDOW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WINDOW 
/*------------------------------------------------------------------------
         File: util\Menu.w
  Description: Modules Menu
------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MY-FRAME       MAIN-FRAME

/* INCLUDES:                                                                  */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW GLOBAL"}.
&ELSE
    {incl\sysvar.i}
&ENDIF

DEF VAR hStatus    AS WIDGET-HANDLE NO-UNDO.
DEF VAR iCount     AS INTEGER       NO-UNDO.
DEF VAR LC_AREA3   AS CHAR          NO-UNDO.
DEF VAR LL_TOP     AS LOG           NO-UNDO.
DEF VAR LL_Work    AS LOG           NO-UNDO.
DEF VAR LI_Work    AS INT           NO-UNDO.
DEF VAR i          AS INTEGER       NO-UNDO.

DEF VAR LC_MenuFile       AS CHAR NO-UNDO.
DEF VAR LC_HelpTopic      AS CHAR NO-UNDO.
DEF VAR LL_XXX            AS LOG  NO-UNDO.
DEF VAR LL_Traffic        AS LOG  NO-UNDO.
DEF VAR LI_Traffic        AS INT  NO-UNDO.
DEF VAR LL_StayIn         AS LOG  NO-UNDO.
DEF VAR LI_InactiveSince  AS INT  NO-UNDO.
DEF VAR LI_AutoQuit       AS INT  NO-UNDO.
DEF VAR LL_WinVisible     AS LOG  NO-UNDO.
DEF VAR LL_CueHelp        AS LOG  NO-UNDO.
DEF VAR LC_CoLogo         AS CHAR NO-UNDO.
DEF VAR LC_CoY2K          AS CHAR NO-UNDO.
DEF VAR LC_Work           AS CHAR NO-UNDO.
DEF VAR LL_Access         AS LOG  NO-UNDO.
DEF VAR LL_CanBlock       AS LOG  NO-UNDO.
DEF VAR LL_Y2K            AS LOG  NO-UNDO.

ASSIGN LC_CoLogo = trim(PDBName("ims"))
       LC_CoLogo = "gui\" + substr(LC_CoLogo, r-index(LC_CoLogo, "\") + 1) + ".bmp"
       LC_CoY2K  = REPLACE(LC_CoLogo, ".bmp", "y.bmp").

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Login Btn_Done LC_CoName IMS-Security ~
IMS-Setup IMS-CentralFiles IMS-Agents IMS-Account IMS-Main LL_HelpMode ~
Btn_CueHelp IMG-CoLogo IMG-DQLogo IMG-Green IMG-Red IMG-Yellow RECT-10 ~
RECT-21 RECT-5 RECT-6 RECT-9 RECT-Main 
&Scoped-Define DISPLAYED-OBJECTS LC_CoName LL_TreeMenu LC_License LC_Agency ~
LC_UserName LC_Station 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 Bn_Login IMS-Security IMS-Setup IMS-CentralFiles ~
IMS-Agents IMS-Account IMS-Main Btn_CueHelp 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WINDOW AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Login 
     IMAGE-UP FILE "gui\login-u":U
     IMAGE-DOWN FILE "gui\login-d":U NO-FOCUS
     LABEL "Button 1":L 
     SIZE 8.2 BY 2.05 TOOLTIP "Login with another User ID".

DEFINE BUTTON Btn_CueHelp 
     IMAGE-UP FILE "gui\cuehelpu":U
     IMAGE-DOWN FILE "gui\cuehelpd":U NO-FOCUS
     LABEL "Button 1":L 
     SIZE 4.4 BY 1.14 TOOLTIP "Toggle Help on Modules".

DEFINE BUTTON Btn_Done AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "gui\net-in1":U
     IMAGE-DOWN FILE "gui\net-out":U NO-FOCUS
     LABEL "Done":L 
     SIZE 7.6 BY 1.91 TOOLTIP "Press this button to Quit IMS"
     BGCOLOR 0 .

DEFINE BUTTON IMG-MAIL 
     IMAGE-UP FILE "icons\mail01":U
     LABEL "Mail" 
     SIZE 8 BY 1.86 TOOLTIP "Press me to read your mail...".

DEFINE BUTTON IMS-Account 
     LABEL "General &Accounting":L 
     SIZE 23.8 BY 1.48 TOOLTIP "General Accounting Module"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON IMS-Agents 
     LABEL "Agent &Portfolio":L 
     SIZE 21 BY 1.48 TOOLTIP "Agent / Broker Portfolio Management"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON IMS-CentralFiles 
     LABEL "Central &File Mg't":L 
     SIZE 21 BY 1.48 TOOLTIP "Central File Management"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON IMS-Main 
     LABEL "&Insurance Processes":L 
     SIZE 23.8 BY 1.48 TOOLTIP "Insurance Business Processes"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON IMS-Security 
     LABEL "System &Security":L 
     SIZE 21 BY 1.48 TOOLTIP "Security Access Administration"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON IMS-Setup 
     LABEL "&Business Setup":L 
     SIZE 21 BY 1.48 TOOLTIP "Business Setup Menu"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON IMS2-Access 
     IMAGE-UP FILE "icons\stop-u":U
     IMAGE-DOWN FILE "adeicon\stop-d":U NO-FOCUS
     LABEL "Disable Access" 
     SIZE 7.2 BY 1.62 TOOLTIP "Database Access"
     FONT 23.

DEFINE VARIABLE LC_CoName AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 54.4 BY 1.57
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Agency AS CHARACTER FORMAT " X(4)":U 
      VIEW-AS TEXT 
     SIZE 8.8 BY .62
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_AutoQuit AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 26.6 BY .62 TOOLTIP "Leaving IMS.2"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_License AS CHARACTER FORMAT " xxxx-xxxx-xxxx-xxxx-xxxx-xxxx":U INITIAL "0" 
      VIEW-AS TEXT 
     SIZE 35 BY .62
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Mail AS CHARACTER FORMAT "X(256)":U INITIAL " You have mail" 
      VIEW-AS TEXT 
     SIZE 60.8 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " X(4)":U 
      VIEW-AS TEXT 
     SIZE 8.8 BY .62
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "  Access Disabled" 
     VIEW-AS FILL-IN 
     SIZE 26.8 BY 1.29 TOOLTIP "Access to IMS.2 will be Denied to Other Users"
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_UserName AS CHARACTER FORMAT " X(20)":U 
      VIEW-AS TEXT 
     SIZE 35 BY .62 TOOLTIP "Logged User"
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Y2K AS CHARACTER FORMAT "X(256)":U INITIAL "Y2K Environment" 
     VIEW-AS FILL-IN 
     SIZE 26.2 BY 1.1 TOOLTIP "Attention! You're in the Year 2000 Testing Environment"
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE IMAGE IMG-CoLogo TRANSPARENT
     SIZE 22.6 BY 5.95.

DEFINE IMAGE IMG-DQLogo
     FILENAME "gui/imslogo":U CONVERT-3D-COLORS
     SIZE 33.4 BY 6.52 TOOLTIP "(c) 1997, Data Quest sal. All rights reserved.".

DEFINE IMAGE IMG-Green
     FILENAME "gui/traffica":U
     SIZE 5.6 BY 1.67.

DEFINE IMAGE IMG-Red
     FILENAME "gui/trafficc":U
     SIZE 5.6 BY 1.67.

DEFINE IMAGE IMG-Yellow
     FILENAME "gui/trafficb":U CONVERT-3D-COLORS
     SIZE 5.6 BY 1.67 TOOLTIP "Timer".

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 3 GRAPHIC-EDGE  
     SIZE 26.6 BY 1.48
     BGCOLOR 1 FGCOLOR 14 .

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE .2 BY 5.1
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 13.8 BY .1
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 6.2 BY .1
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 47 BY .1
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE .2 BY 5.1
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 13.8 BY .1
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE .2 BY 1.05
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE .2 BY 1.05
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 6.2 BY .1
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE .2 BY 1.38
     BGCOLOR 7 FGCOLOR 7 .

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 5 GRAPHIC-EDGE  
     SIZE 70.2 BY 5.91
     BGCOLOR 1 .

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 4 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.4 BY 15.33
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 3 GRAPHIC-EDGE  
     SIZE 21.2 BY 1.48
     BGCOLOR 1 FGCOLOR 14 .

DEFINE RECTANGLE RECT-Main
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 50.8 BY .1
     BGCOLOR 7 FGCOLOR 7 .

DEFINE VARIABLE LL_HelpMode AS LOGICAL INITIAL no 
     LABEL "Press any Button to learn about its function.":L 
     VIEW-AS TOGGLE-BOX
     SIZE 45.2 BY 1
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_TreeMenu AS LOGICAL INITIAL yes 
     LABEL "Tree Structure" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.6 BY .81 TOOLTIP "Menu Style"
     FGCOLOR 7 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Login AT ROW 7.57 COL 4 HELP
          "Login with another User ID"
     Btn_Done AT ROW 7.67 COL 115.6 HELP
          "Leave IMS.2"
     IMS2-Access AT ROW 2.81 COL 109.4 HELP
          "Disable/Enable Access to IMS.2"
     LC_CoName AT ROW 3.43 COL 41.4 NO-LABEL
     LC_Status AT ROW 4.43 COL 97.4 COLON-ALIGNED NO-LABEL
     IMS-Security AT ROW 14.24 COL 6.4 HELP
          "Security Access Administration"
     IMS-Setup AT ROW 14.24 COL 102 HELP
          "System Setup Menu"
     IMS-CentralFiles AT ROW 16.33 COL 13.8 HELP
          "Central File Management"
     IMS-Agents AT ROW 16.33 COL 94.6 HELP
          "Agent / Broker Portfolio Management"
     IMS-Account AT ROW 18.38 COL 29.2 HELP
          "General Accounting Module"
     IMS-Main AT ROW 18.38 COL 76.6 HELP
          "Insurance Business Processes"
     LL_TreeMenu AT ROW 19.05 COL 56.2
     LC_Y2K AT ROW 20 COL 50 COLON-ALIGNED NO-LABEL
     IMG-MAIL AT ROW 20.43 COL 116.4
     LL_HelpMode AT ROW 21.24 COL 8.6
     Btn_CueHelp AT ROW 21.05 COL 3.2 HELP
          "Press this button then Press any other Button to Learn about it"
     LC_License AT ROW 2.71 COL 39.4 COLON-ALIGNED NO-LABEL
     LC_Agency AT ROW 5.29 COL 84.8 COLON-ALIGNED NO-LABEL
     LC_UserName AT ROW 6.05 COL 39.4 COLON-ALIGNED NO-LABEL
     LC_Station AT ROW 6.05 COL 84.8 COLON-ALIGNED NO-LABEL
     LC_AutoQuit AT ROW 7.95 COL 50.2 COLON-ALIGNED NO-LABEL
     LC_Mail AT ROW 21.57 COL 52.2 COLON-ALIGNED NO-LABEL
     RECT-15 AT ROW 13.33 COL 88
     RECT-19 AT ROW 17.05 COL 88
     RECT-18 AT ROW 10.71 COL 88
     RECT-11 AT ROW 13.33 COL 41
     RECT-14 AT ROW 10.71 COL 41
     RECT-17 AT ROW 10.71 COL 41
     RECT-13 AT ROW 17.05 COL 35
     RECT-16 AT ROW 15 COL 88
     RECT-12 AT ROW 15 COL 27.4
     IMG-CoLogo AT ROW 1.19 COL 2.2
     IMG-DQLogo AT ROW 11.29 COL 46
     IMG-Green AT ROW 8.71 COL 62
     IMG-Red AT ROW 8.71 COL 62
     IMG-Yellow AT ROW 8.71 COL 62
     RECT-10 AT ROW 11.86 COL 75.2
     RECT-21 AT ROW 9.43 COL 65.2
     RECT-5 AT ROW 1.19 COL 27.8
     RECT-6 AT ROW 7.24 COL 2.2
     RECT-9 AT ROW 11.86 COL 30.6
     RECT-Main AT ROW 9.43 COL 65.2
     "Station:" VIEW-AS TEXT
          SIZE 7.8 BY .62 AT ROW 6.05 COL 78.2
          BGCOLOR 1 FGCOLOR 15 FONT 4
     "Insurance Business Layer" VIEW-AS TEXT
          SIZE 25 BY 1 AT ROW 12.05 COL 76.4
          BGCOLOR 1 FGCOLOR 14 FONT 4
     "Agency:" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 5.29 COL 77.6
          BGCOLOR 1 FGCOLOR 15 FONT 4
     "Core System Layer" VIEW-AS TEXT
          SIZE 19 BY 1 AT ROW 12.05 COL 32
          BGCOLOR 1 FGCOLOR 14 FONT 4
     "Insurance Management System version 3.0" VIEW-AS TEXT
          SIZE 57.4 BY 1.24 AT ROW 1.52 COL 35.4
          BGCOLOR 1 FGCOLOR 15 FONT 23
     "License:" VIEW-AS TEXT
          SIZE 8.2 BY .62 AT ROW 2.71 COL 32
          BGCOLOR 1 FGCOLOR 15 FONT 4
     "User:" VIEW-AS TEXT
          SIZE 5.4 BY .62 AT ROW 6.05 COL 34.8
          BGCOLOR 1 FGCOLOR 15 FONT 4
     "Company:" VIEW-AS TEXT
          SIZE 9.8 BY .62 AT ROW 3.43 COL 30.4
          BGCOLOR 1 FGCOLOR 15 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126.2 BY 21.88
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
  CREATE WINDOW MAIN-WINDOW ASSIGN
         HIDDEN             = YES
         TITLE              = "Insurance Management System"
         COLUMN             = 30.4
         ROW                = 4.1
         HEIGHT             = 22.95
         WIDTH              = 126.2
         MAX-HEIGHT         = 22.95
         MAX-WIDTH          = 126.2
         VIRTUAL-HEIGHT     = 22.95
         VIRTUAL-WIDTH      = 126.2
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.

&IF '{&WINDOW-SYSTEM}' NE 'TTY' &THEN
IF NOT MAIN-WINDOW:LOAD-ICON("icons\progress":U) THEN
    MESSAGE "Unable to load icon: icons\progress"
            VIEW-AS ALERT-BOX WARNING BUTTONS OK.
&ENDIF
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR BUTTON Bn_Login IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_CueHelp IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON IMG-MAIL IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       IMG-MAIL:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON IMS-Account IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON IMS-Agents IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON IMS-CentralFiles IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON IMS-Main IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON IMS-Security IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON IMS-Setup IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR BUTTON IMS2-Access IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       IMS2-Access:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Agency IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AutoQuit IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_AutoQuit:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_License IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Mail IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Mail:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Status:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_UserName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Y2K IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Y2K:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_HelpMode IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       LL_HelpMode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_TreeMenu IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-13 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WINDOW)
THEN MAIN-WINDOW:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WINDOW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WINDOW MAIN-WINDOW
ON WINDOW-CLOSE OF MAIN-WINDOW /* Insurance Management System */
DO:
  RUN Check-Exit.
  /*APPLY "CLOSE" TO THIS-PROCEDURE.*/
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Login
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Login MAIN-WINDOW
ON CHOOSE OF Bn_Login IN FRAME MAIN-FRAME /* Button 1 */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
   ASSIGN MAIN-WINDOW:VISIBLE = no.
   RUN util\ReLogin.p.
   IF RETURN-VALUE = "QUIT" THEN QUIT.
   
   ASSIGN MAIN-WINDOW:VISIBLE = yes
          LC_UserName = GC_UserID.

   RUN lib\_status.p
        (MAIN-WINDOW,         /* Parent Window   */
         "48,10,17",        /* Size of Boxes   */
         yes,               /* Show Top bar    */
         4,                 /* Font            */
         OUTPUT hStatus,    /* Handle of Frame */
         OUTPUT iCount).    /* Boxes Created   */
   
   Assign hStatus:VISIBLE = yes
          LC_AREA3 = (IF GL_DEMO THEN "(Demo) " ELSE "") +
                     (IF GL_DEVELOP 
                         THEN "Developer"
                         ELSE (IF GL_ADMIN THEN "Sys.Admin"
                                           ELSE GC_UserID)).
   RUN lib\_statdsp.p (hStatus, 1, 
                     chr(169) + " 1997 Data Quest sal. All rights reserved.").
   RUN lib\_statdsp.p (hStatus, 2, STRING(TODAY, "99/99/9999")).
   RUN lib\_statdsp.p (hStatus, 3, LC_AREA3).
   DISPLAY LC_License 
           LC_CoName 
           LC_UserName 
           LC_Station 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WINDOW.
   FIND USERS WHERE USERS.User_Id = GC_UserID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE USERS THEN
      LI_AutoQuit = 90.
   ELSE
      LI_AutoQuit = USERS.Auto_Quit * 60.

   ASSIGN LL_Traffic = IMG-Red:MOVE-TO-TOP()
          LI_Traffic = 1
          LL_TreeMenu = (USERS.MenuType = "T").
   DISPLAY LL_TreeMenu WITH FRAME MAIN-FRAME.
   RUN ResetTimer.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_CueHelp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CueHelp MAIN-WINDOW
ON CHOOSE OF Btn_CueHelp IN FRAME MAIN-FRAME /* Button 1 */
DO:
   IF LL_CueHelp THEN DO:
      ASSIGN LL_CueHelp = no
             LL_HelpMode = no
             LL_HelpMode:VISIBLE = no
             LL_Traffic = Btn_CueHelp:LOAD-IMAGE-UP("gui/CueHelpu").
   END.
   ELSE DO:
      ASSIGN LL_CueHelp = yes
             LL_HelpMode = yes
             LL_HelpMode:SCREEN-VALUE = "yes"
             LL_HelpMode:VISIBLE = yes
             LL_Traffic = Btn_CueHelp:LOAD-IMAGE-UP("gui/CueHelpd").
   END.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WINDOW
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
  RUN Check-Exit.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMG-CoLogo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMG-CoLogo MAIN-WINDOW
ON MOUSE-SELECT-CLICK OF IMG-CoLogo IN FRAME MAIN-FRAME
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMG-DQLogo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMG-DQLogo MAIN-WINDOW
ON MOUSE-SELECT-CLICK OF IMG-DQLogo IN FRAME MAIN-FRAME
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMG-MAIL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMG-MAIL MAIN-WINDOW
ON CHOOSE OF IMG-MAIL IN FRAME MAIN-FRAME /* Mail */
DO:
   RUN util\ReadMail.w.
   RUN CheckMail.
   RUN CheckAccess.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMS-Account
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMS-Account MAIN-WINDOW
ON CHOOSE OF IMS-Account IN FRAME MAIN-FRAME /* General Accounting */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
   RUN RunMenu("IMS-GAM").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMS-Agents
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMS-Agents MAIN-WINDOW
ON CHOOSE OF IMS-Agents IN FRAME MAIN-FRAME /* Agent Portfolio */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
   RUN RunMenu("IMS-AGT").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMS-CentralFiles
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMS-CentralFiles MAIN-WINDOW
ON CHOOSE OF IMS-CentralFiles IN FRAME MAIN-FRAME /* Central File Mg't */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
   RUN RunMenu("IMS-CFM").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMS-Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMS-Main MAIN-WINDOW
ON CHOOSE OF IMS-Main IN FRAME MAIN-FRAME /* Insurance Processes */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
   RUN RunMenu("IMS-IBP").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMS-Security
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMS-Security MAIN-WINDOW
ON CHOOSE OF IMS-Security IN FRAME MAIN-FRAME /* System Security */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
   RUN RunMenu("IMS-SAA").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMS-Setup
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMS-Setup MAIN-WINDOW
ON CHOOSE OF IMS-Setup IN FRAME MAIN-FRAME /* Business Setup */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
   RUN RunMenu("IMS-IBS").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMS2-Access
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMS2-Access MAIN-WINDOW
ON CHOOSE OF IMS2-Access IN FRAME MAIN-FRAME /* Disable Access */
DO:
   IF LL_HelpMode THEN DO:
      LC_HelpTopic = SELF:NAME.
      RUN CueHelp.
      RETURN NO-APPLY.
   END.
   RUN IMS2Access.
   IF RETURN-VALUE = "QUIT" THEN DO:
       DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_HelpMode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_HelpMode MAIN-WINDOW
ON VALUE-CHANGED OF LL_HelpMode IN FRAME MAIN-FRAME /* Press any Button to learn about its function. */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_TreeMenu
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_TreeMenu MAIN-WINDOW
ON VALUE-CHANGED OF LL_TreeMenu IN FRAME MAIN-FRAME /* Tree Structure */
DO:
   ASSIGN LL_TreeMenu.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WINDOW 


/* ***************************  Main Block  *************************** */

ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       LL_Access = no
       LL_Y2K    = no.
RUN lib\SysParam.p ("_SYSTEM.INI", "_Y2K-TESTING", OUTPUT LC_Work).
IF RETURN-VALUE = "" THEN LL_Y2K = (LC_Work = "yes").
IF LL_Y2K THEN
   IMG-CoLogo:LOAD-IMAGE(LC_CoY2K).
ELSE
   IMG-CoLogo:LOAD-IMAGE(LC_CoLogo).

RUN lib\SysParam.p ("_SYSTEM.INI", "_SYSTEM-ACCESS", OUTPUT LC_Work).
IF RETURN-VALUE <> "ERROR" THEN 
   LL_Access = (LC_Work = "yes").

RUN lib\CanDoIt.p  ("Liscence", "BlockAccess", OUTPUT LL_CanBlock).

ON CLOSE OF THIS-PROCEDURE  DO:
   RUN disable_UI.
END.
   
ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  RUN Check-Exit.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  /* RUN Check-Exit. */
  RETURN NO-APPLY.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   ASSIGN LC_CoName   = GC_CoName
          LC_UserName = GC_UserID
          LC_Station  = GC_Station
          LC_Agency   = GC_Agency
          LC_License  = GC_License.
   RUN lib\_status.p
        (MAIN-WINDOW,         /* Parent Window   */
         "40,10,25",        /* Size of Boxes   */
         yes,               /* Show Top bar    */
         4,                 /* Font            */
         OUTPUT hStatus,    /* Handle of Frame */
         OUTPUT iCount).    /* Boxes Created   */
   
   Assign hStatus:VISIBLE = yes
          LC_AREA3 = (IF GL_DEMO THEN "(Demo) " ELSE "") +
                     (IF GL_DEVELOP 
                         THEN "Developer"
                         ELSE (IF GL_ADMIN THEN "Sys.Admin"
                                           ELSE GC_UserID)) +
                     " /WS" + GC_Agency + "-" + GC_Station
          LL_XXX = Btn_Done:LOAD-MOUSE-POINTER("Glove")
          LL_XXX = IMS-Account:LOAD-MOUSE-POINTER("Glove")
          LL_XXX = IMS-CentralFiles:LOAD-MOUSE-POINTER("Glove")
          LL_XXX = IMS-Main:LOAD-MOUSE-POINTER("Glove")
          LL_XXX = IMS-Security:LOAD-MOUSE-POINTER("Glove")
          LL_XXX = IMS-Setup:LOAD-MOUSE-POINTER("Glove")
          LL_XXX = Bn_Login:LOAD-MOUSE-POINTER("Glove").

   RUN lib\_statdsp.p (hStatus, 1, 
                     chr(169) + " 1997 Data Quest sal. All rights reserved.").
   RUN lib\_statdsp.p (hStatus, 2, STRING(TODAY, "99/99/9999")).
   RUN lib\_statdsp.p (hStatus, 3, LC_AREA3).
   /* RUN lib\center.p(input {&window-name}:handle). */
   RUN enable_UI.
   IF LL_Y2K THEN DO:
      DISPLAY LC_Y2K WITH FRAME MAIN-FRAME.
      IF TODAY < DATE(12,31,1999) THEN DO:
         MESSAGE "ATTENTION!" SKIP(1)
                 "Indalid Date Setting for Y2K Testing." SKIP(1)
                 "Server Date must be > 30/12/1999." SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Invalid Y2K Date".
         IF NOT GL_Develop THEN LEAVE MAIN-BLOCK.
      END.
   END.
   /* ASSIGN LL_TOP = IMG-RECT:MOVE-TO-TOP(). */
   IMG-DQLogo:MOVE-TO-BOTTOM().
   FIND USERS WHERE USERS.User_Id = GC_UserID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE USERS THEN
      ASSIGN LI_AutoQuit = 90
             LL_TreeMenu = no.
   ELSE
      ASSIGN LI_AutoQuit = USERS.Auto_Quit * 60
             LL_TreeMenu = (USERS.MenuType = "T").

   ASSIGN LL_Traffic = IMG-Red:MOVE-TO-TOP()
          LI_Traffic = 1
          LL_CueHelp = no.
   DISPLAY LL_TreeMenu WITH FRAME MAIN-FRAME.
   RUN SetAccess.
   RUN ResetTimer.
   ASSIGN LL_HelpMode:VISIBLE = no.
   APPLY "ENTRY" TO IMS-Main.
 
   IF NOT LL_Access AND
      NOT LL_CanBlock THEN DO:
      MESSAGE "Access to  IMS  is Prohibited for Now." SKIP(1)
              "This is Due to a Process that requires" SKIP
              "Exclusive Access to the  IMS Database." SKIP(1)
              "Once this Process is Done, Access will" SKIP
              "be Restored again. For more information," SKIP
              "Please Check with System Administrator," SKIP(1)
              "  THANK YOU FOR YOUR PATIENCE." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "IMS Database is Locked".
      LEAVE MAIN-BLOCK.
   END.

   REPEAT WHILE LL_StayIn:     
      LL_WinVisible = (MAIN-WINDOW:WINDOW-STATE <> 2).
      IF LL_WinVisible THEN DO:
         IF LC_Mail:VISIBLE THEN DO i = 1 to 10:
               IF SUBSTR(LC_Mail:SCREEN-VALUE,1,60) = FILL(" ",60) THEN
                  LC_Mail:SCREEN-VALUE = LC_Mail.
               ELSE
                  LC_Mail:SCREEN-VALUE = " " + LC_Mail:SCREEN-VALUE.
         END.
         CASE LI_Traffic:
              WHEN 1 THEN 
                     ASSIGN LL_Traffic = IMG-Green:MOVE-TO-TOP()
                            LI_Traffic = 2
                            LC_AutoQuit:FGCOLOR = 0
                            LC_AutoQuit:BGCOLOR = 10.
              WHEN 2 THEN 
                     ASSIGN LL_Traffic = IMG-Yellow:MOVE-TO-TOP()                       
                            LI_Traffic = 3
                            LC_AutoQuit:FGCOLOR = 1
                            LC_AutoQuit:BGCOLOR = 14.
              WHEN 3 THEN 
                     ASSIGN LL_Traffic = IMG-Red:MOVE-TO-TOP()
                            LI_Traffic = 1
                            LC_AutoQuit:FGCOLOR = 15
                            LC_AutoQuit:BGCOLOR = 12.
         END CASE.
      END.
      
      ASSIGN LI_InactiveSince = LI_InactiveSince + 1
             LL_StayIn = NOT (LI_AutoQuit = LI_InactiveSince).
      IF (LI_AutoQuit - LI_InactiveSince) < 60 THEN DO:
         ASSIGN LC_AutoQuit:VISIBLE = yes
                LC_AutoQuit:SCREEN-VALUE = 
                   (IF NOT LL_StayIn 
                       THEN "Leaving Now..."
                       ELSE "Leaving in " +
                        TRIM(STRING((LI_AutoQuit - LI_InactiveSince), ">>9")) +
                                           " second" +
                        (IF (LI_AutoQuit - LI_InactiveSince) > 1 THEN "s" ELSE "")).
         IF LL_WinVisible THEN DO:
            IF LI_Traffic = 1 OR NOT LL_StayIn THEN
               ASSIGN LL_Traffic = Btn_Done:LOAD-IMAGE-UP("gui/net-out3")
                      LL_Traffic = Bn_Login:LOAD-IMAGE-UP("gui/login-q").
            ELSE
               IF LI_Traffic = 3 THEN
                  ASSIGN LL_Traffic = Btn_Done:LOAD-IMAGE-UP("gui/net-in2")
                         LL_Traffic = Bn_Login:LOAD-IMAGE-UP("gui/login-r").
               ELSE
                  ASSIGN LL_Traffic = Btn_Done:LOAD-IMAGE-UP("gui/net-in1")
                         LL_Traffic = Bn_Login:LOAD-IMAGE-UP("gui/login-u").
         END.
         ELSE DO:
            IF NOT LL_StayIn THEN DO:
               ASSIGN MAIN-WINDOW:WINDOW-STATE = 3
                      LL_Traffic = Btn_Done:LOAD-IMAGE-UP("gui/net-out3")
                      LL_Traffic = Bn_Login:LOAD-IMAGE-UP("gui/login-q")
                      LL_Traffic = no.
               MESSAGE "IMS Application is about to Quit" SKIP
                       "Due to a Time-out Inactive Status"  SKIP(1)
                       "    Would like to Leave IMS?"     SKIP(1)
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Please Confirm Leaving IMS"
               UPDATE LL_Traffic IN WINDOW ACTIVE-WINDOW.
               IF NOT LL_Traffic THEN
                  ASSIGN LL_StayIn           = yes
                         LI_InactiveSince    = 0
                         LC_AutoQuit:VISIBLE = no
                         LL_Traffic = Bn_Login:LOAD-IMAGE-UP("gui/login-u")
                         LL_Traffic = Btn_Done:LOAD-IMAGE-UP("gui/net-in1").
            END.
         END.
      END.

      IF NOT THIS-PROCEDURE:PERSISTENT THEN
         WAIT-FOR CLOSE OF THIS-PROCEDURE PAUSE 1.
   END.
END.



PROCEDURE Check-Exit:
DEF VAR LL_EXIT AS LOG       NO-UNDO. 
DEF VAR LC_EXIT AS CHAR      NO-UNDO. 
 DO WITH FRAME MAIN-FRAME: 
   ASSIGN LL_EXIT = False
          LL_XXX  = Btn_Done:LOAD-IMAGE-UP("gui/net-out").
   RUN AppMsg IN DQ-LIB1 ("GN9901", "R", OUTPUT LC_EXIT).
   MESSAGE LC_EXIT
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Leaving IMS"
    UPDATE LL_EXIT.
   IF LL_EXIT THEN DO:
      ASSIGN LL_StayIn = no.
      APPLY "CLOSE" TO THIS-PROCEDURE.
   END.
   ELSE DO:
      LL_XXX  = Btn_Done:LOAD-IMAGE-UP("gui/net-in1").
   END.
 END.
 RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckAccess MAIN-WINDOW 
PROCEDURE CheckAccess :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN lib\SysParam.p ("_SYSTEM.INI", "_SYSTEM-ACCESS", OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN 
      LL_Access = no.
   ELSE
      LL_Access = (LC_Work = "yes").
   

   IF NOT LL_Access AND
      NOT LL_CanBlock THEN DO:
      MESSAGE "Access to IMS is Prohibited for Now." SKIP(1)
              "This is Due to a Process that requires" SKIP
              "Exclusive Access to the IMS Database." SKIP(1)
              "Once this Process is Done, Access will" SKIP
              "be Restored again. For more information," SKIP
              "Please Check with System Administrator," SKIP(1)
              "  THANK YOU FOR YOUR PATIENCE." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "IMS is Locked".
      LL_StayIn = no.
      RETURN "ERROR".
   END.
   RUN SetAccess.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckMail MAIN-WINDOW 
PROCEDURE CheckMail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{util\CheckMail.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CueHelp MAIN-WINDOW 
PROCEDURE CueHelp :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  RUN help\AppHelp.p (LC_HelpTopic).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WINDOW  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WINDOW)
  THEN DELETE WIDGET MAIN-WINDOW.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WINDOW  _DEFAULT-ENABLE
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
  DISPLAY LC_CoName LL_TreeMenu LC_License LC_Agency LC_UserName LC_Station 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WINDOW.
  ENABLE Bn_Login Btn_Done LC_CoName IMS-Security IMS-Setup IMS-CentralFiles 
         IMS-Agents IMS-Account IMS-Main LL_HelpMode Btn_CueHelp IMG-CoLogo 
         IMG-DQLogo IMG-Green IMG-Red IMG-Yellow RECT-10 RECT-21 RECT-5 RECT-6 
         RECT-9 RECT-Main 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WINDOW.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WINDOW.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IMS2Access MAIN-WINDOW 
PROCEDURE IMS2Access :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   IF LL_Access THEN DO:
      RUN lib\CountUser.p (OUTPUT LI_Work).
      IF LI_Work > 0 THEN DO:
         LC_Work = TRIM(STRING(LI_Work,">>>>9")) + " Users are Still Logged in.".
         MESSAGE "This will DISABLE Access to ALL Users BUT You." SKIP(1)
                 "                       ATTENTION!" SKIP(1)  
                 LC_Work "Please Ask Users to Log Out." SKIP(1)
                 "     Sure you want to DISABLE Access to IMS?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Disabling Access to IMS"
          UPDATE LL_Work.
      END.
      ELSE DO:
         LC_Work = "Done".
         MESSAGE "                       ATTENTION!" SKIP(1)  
                 "This will DISABLE Access to ALL Users BUT You." SKIP(1)
                 "     Sure you want to DISABLE Access to IMS?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Disabling Access to IMS"
          UPDATE LL_Work.
      END.
      IF NOT LL_Work THEN RETURN.
      RUN lib\SetParam.p ("_SYSTEM.INI", "_SYSTEM-ACCESS", "no").
      ASSIGN LL_Access = no.
      RUN DBSysLog IN DQ-LIB1 ("SEC","AccessDisabled",21,LC_Work).
   END.
   ELSE DO:
      RUN util\CheckIMS.p.
      IF RETURN-VALUE <> "" THEN DO:
          MESSAGE "Due to the Previously Displayed Error(s)" SKIP
                  "You'll be Logged Off for Now!" SKIP(1)
                  "Please Take appropriate Measures to Correct" SKIP
                  "the Error(s) Found and Retry." SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
          RETURN "QUIT".
      END.
      MESSAGE "                       ATTENTION!" SKIP(1)
              "This will ENABLE IMS Access to ALL USERS." SKIP(1)
              "   Sure you want to ENABLE Access to IMS?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Enabling Access to IMS"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN.
      RUN lib\SetParam.p ("_SYSTEM.INI", "_SYSTEM-ACCESS", "yes").
      ASSIGN LL_Access = yes.
      RUN DBSysLog IN DQ-LIB1 ("SEC","AccessEnabled",21,"Done.").
   END.
   RUN SetAccess.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetTimer MAIN-WINDOW 
PROCEDURE ResetTimer :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  DO WITH FRAME MAIN-FRAME:
  ASSIGN LL_StayIn  = yes
         LI_InactiveSince = 0
         LC_AutoQuit:VISIBLE = no
         LL_Traffic = Bn_Login:LOAD-IMAGE-UP("gui/login-u")
         LL_Traffic = Btn_Done:LOAD-IMAGE-UP("gui/net-in1").
  END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RunMenu MAIN-WINDOW 
PROCEDURE RunMenu :
/*------------------------------------------------------------------------------
  Purpose: Run Menu
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_MenuName AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   RUN CheckAccess.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   RUN ResetTimer.
   ASSIGN LC_MenuFile = PC_MenuName + ".mnu".
   IF SEARCH(LC_MenuFile) <> ? THEN DO:
      IF LL_TreeMenu THEN DO:
         RUN util\MenuRead.w (LC_MenuFile).
      END.
      ELSE DO:
         RUN lib\MenuRead.p (LC_MenuFile).
      END.
      IF RETURN-VALUE = "QUIT" THEN
         LL_StayIn = no.
      RUN CheckAccess.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAccess MAIN-WINDOW 
PROCEDURE SetAccess :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME.
   IF LL_CanBlock THEN DO:
      IF LL_Access THEN DO:
         HIDE LC_Status IN FRAME MAIN-FRAME.
         ASSIGN LL_Work = IMS2-Access:LOAD-IMAGE-UP("icons/Stop-u")
                LL_Work = IMS2-Access:LOAD-IMAGE-DOWN("icons/Stop-d")
                IMS2-Access:TOOLTIP = "Disable Access to IMS".
      END.
      ELSE DO:
         ASSIGN LL_Work = IMS2-Access:LOAD-IMAGE-UP("icons/run.ico")
                LL_Work = IMS2-Access:LOAD-IMAGE-DOWN("icons/run-d")
                IMS2-Access:TOOLTIP = "Enable Access to IMS".
         DISPLAY LC_Status WITH FRAME MAIN-FRAME.
      END.
      DISPLAY IMS2-Access WITH FRAME MAIN-FRAME.
      ENABLE IMS2-Access WITH FRAME MAIN-FRAME.
   END.
   RUN CheckMail.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

