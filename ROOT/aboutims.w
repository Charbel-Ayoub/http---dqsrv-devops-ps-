&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
         File: root\AboutIms.w
  Description: About IMS.2
  Author: Nabil Salloum    
------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.
&ELSE
    {incl\sysvar.i}
&ENDIF

{incl\Process.i}        /* Variables used to Disbale/Enable Menu Item */

DEF VAR CRLF                AS CHAR                  NO-UNDO.
DEF VAR LL_VIEWED           AS LOG                   NO-UNDO.
DEF VAR LL_LOOP             AS LOG                   NO-UNDO.
DEF VAR LL_CHOICE           AS LOG                   NO-UNDO.
DEF VAR LR_WORK             AS RECID                 NO-UNDO.
DEF VAR LD_WORK             AS DECIMAL               NO-UNDO.
DEF VAR LC_WORK             AS CHAR                  NO-UNDO.
DEF VAR WH_WORK             AS WIDGET-HANDLE         NO-UNDO.
DEF VAR H_WORK              AS HANDLE                NO-UNDO.
DEF VAR LL_WORK             AS LOG                   NO-UNDO.
DEF VAR LI_WORK             AS INT                   NO-UNDO.
DEF VAR LL_HELP             AS LOG INIT False        NO-UNDO.

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SYSENV

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME SYSENV.Liscence_No SYSENV.Co_Name 
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH SYSENV SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME SYSENV
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME SYSENV


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS IMAGE-4 Btn_OK Bn_WinVer Bn_SysInfo ~
Bn_TechSupport 
&Scoped-Define DISPLAYED-FIELDS SYSENV.Liscence_No SYSENV.Co_Name 
&Scoped-Define DISPLAYED-OBJECTS LC_DB LC_Run LC_Dev LC_ComputerName LL_Net ~
LC_UserName LC_IMS2User LC_Agency LC_STNO LC_Fiscal LC_Copyright 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_SysInfo 
     LABEL "&System Info..." 
     SIZE 16 BY 1 TOOLTIP "Windows System Information"
     FONT 4.

DEFINE BUTTON Bn_TechSupport 
     LABEL "&Tech Support..." 
     SIZE 16 BY 1 TOOLTIP "Fill Technical Support Sheet"
     FONT 4.

DEFINE BUTTON Bn_WinVer 
     LABEL "&Windows..." 
     SIZE 16 BY 1 TOOLTIP "Running Windows Version"
     FONT 4.

DEFINE BUTTON Btn_OK AUTO-END-KEY DEFAULT 
     LABEL "OK":L 
     SIZE 16 BY 1
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Copyright AS CHARACTER INITIAL "Warning: This program is protected by..." 
     VIEW-AS EDITOR
     SIZE 55.6 BY 4.33 TOOLTIP "Copyright Notice" NO-BOX 
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Agency AS CHARACTER FORMAT "X(256)":U 
     LABEL "Agency" 
     VIEW-AS FILL-IN 
     SIZE 8.4 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ComputerName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Computer" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.05 TOOLTIP "Windows Computer Name"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DB AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Dev AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 14.2 BY 1.05
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Fiscal AS CHARACTER FORMAT "X(256)":U 
     LABEL "Fiscal Year" 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1.05 TOOLTIP "Currently Openned Fiscal Year"
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_IMS2User AS CHARACTER FORMAT "X(256)":U 
     LABEL "IMS User" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.05 TOOLTIP "IMS.2 User Name"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Run AS CHARACTER FORMAT "X(256)":U 
     LABEL "Running" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_STNO AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1.05
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_UserName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Windows User" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.05 TOOLTIP "Windows User Name"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE IMAGE IMAGE-4
     FILENAME "gui\dqlogo":U
     SIZE 19.8 BY 5.05.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 51.8 BY 2.43.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 51.8 BY 3.71.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.2 BY 5.91.

DEFINE VARIABLE LL_Net AS LOGICAL INITIAL no 
     LABEL "Network":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY 1 TOOLTIP "DB Location"
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      SYSENV SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     SYSENV.Liscence_No AT ROW 3.91 COL 35.6 COLON-ALIGNED
          LABEL "Liscence no" FORMAT "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX"
          VIEW-AS FILL-IN 
          SIZE 35 BY 1.05 TOOLTIP "Your License no."
          FGCOLOR 1 FONT 4
     LC_DB AT ROW 5 COL 35.6 COLON-ALIGNED
     LC_Run AT ROW 6.1 COL 35.6 COLON-ALIGNED
     LC_Dev AT ROW 6.24 COL 2.6 COLON-ALIGNED NO-LABEL
     LC_ComputerName AT ROW 7.76 COL 35.6 COLON-ALIGNED
     LL_Net AT ROW 7.81 COL 11.6
     LC_UserName AT ROW 8.86 COL 35.6 COLON-ALIGNED
     LC_IMS2User AT ROW 9.95 COL 35.6 COLON-ALIGNED
     SYSENV.Co_Name AT ROW 11.05 COL 12 COLON-ALIGNED
          LABEL "Licensee"
          VIEW-AS FILL-IN 
          SIZE 58.6 BY 1.05
          FGCOLOR 1 FONT 4
     LC_Agency AT ROW 12.14 COL 12 COLON-ALIGNED
     LC_STNO AT ROW 12.14 COL 35.6 COLON-ALIGNED
     LC_Fiscal AT ROW 12.14 COL 63.4 COLON-ALIGNED
     Btn_OK AT ROW 13.57 COL 57.6
     LC_Copyright AT ROW 13.62 COL 1.4 HELP
          "Copyright Notice" NO-LABEL
     Bn_WinVer AT ROW 14.67 COL 57.6
     Bn_SysInfo AT ROW 15.76 COL 57.6
     Bn_TechSupport AT ROW 16.86 COL 57.6
     RECT-2 AT ROW 3.71 COL 21.8
     RECT-3 AT ROW 7.52 COL 1.4
     IMAGE-4 AT ROW 1.1 COL 1.4
     RECT-1 AT ROW 1.1 COL 21.8
     "IMS Version 2.0" VIEW-AS TEXT
          SIZE 27.8 BY .95 AT ROW 1.29 COL 34
          FGCOLOR 1 FONT 23
     "Insurance Management System" VIEW-AS TEXT
          SIZE 41.8 BY 1.05 AT ROW 2.29 COL 27
          FGCOLOR 1 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 73.2 BY 17.29
         FONT 8
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_OK.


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
         TITLE              = "About IMS ver. 2.0"
         COLUMN             = 41.2
         ROW                = 4.43
         HEIGHT             = 17.29
         WIDTH              = 73.2
         MAX-HEIGHT         = 17.29
         MAX-WIDTH          = 73.2
         VIRTUAL-HEIGHT     = 17.29
         VIRTUAL-WIDTH      = 73.2
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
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
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* SETTINGS FOR FILL-IN SYSENV.Co_Name IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_Agency IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ComputerName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_Copyright IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Copyright:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_DB IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Dev IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Fiscal IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_IMS2User IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Run IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_STNO IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SYSENV.Liscence_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR TOGGLE-BOX LL_Net IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "ims.SYSENV"
     _Query            is OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_TechSupport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TechSupport MAIN-WIN
ON CHOOSE OF Bn_TechSupport IN FRAME MAIN-FRAME /* Tech Support... */
DO:
   RUN util\Support.w.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_WinVer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_WinVer MAIN-WIN
ON CHOOSE OF Bn_WinVer IN FRAME MAIN-FRAME /* Windows... */
DO:
   RUN WinAPI\GetVers.p.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Net
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Net MAIN-WIN
ON VALUE-CHANGED OF LL_Net IN FRAME MAIN-FRAME /* Network */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       {incl\PPSign.i "ABOUTIMS"}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
  /* RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).   */
   IF VALID-HANDLE(LH_MENU-ITEM) THEN LH_MENU-ITEM:SENSITIVE = yes.
  &ENDIF
   RUN disable_UI.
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

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   ASSIGN IMAGE-4:TOOLTIP = chr(169) + 
                        " 1997, Data Quest sal. All rights reserved."
          LC_Copyright = "Warning: This program is protected by copyright law and " +
                         "international treaties. Unauthorized reproduction or distribution of this " +
                         "program, or any portion of it, may result in severe civil and criminal penalties, " +
                         "and will be prosecuted to the maximum extent possible under the law.".
   FIND FIRST SYSENV NO-LOCK NO-ERROR.
   IF AVAILABLE SYSENV THEN
      ASSIGN GC_APPLANG         = SYSENV.App_language 
             GC_FISCAL          = string(SYSENV.Fiscal_Year, "9999")
             GI_CoPIN           = SYSENV.Co_PIN
             GC_CoName          = SYSENV.Co_Name
             LC_DB   = "DB " + DBVERSION(1) + " - Progress: " +
                        PROGRESS + " " + PROVERSION
             LC_RUN  = CAPS(LDBNAME(1)) +
                       (IF GL_Network THEN " on Network." ELSE " Locally.")
             LL_NET  = GL_NETWORK
             LC_STNO = GC_Station
             LC_Agency = GC_Agency
             LC_DEV  = IF GL_Develop THEN "Developer" ELSE ""
             LC_Fiscal = GC_Fiscal.
     ELSE DO:
       MESSAGE "Invalid System Environment"
          VIEW-AS ALERT-BOX ERROR.
       IF PROGRESS <> "Full" 
          THEN QUIT. 
          ELSE RETURN.
     END.
   RUN WinAPI\GCpName.p (OUTPUT LC_ComputerName).
   RUN WinAPI\GUsrName.p(OUTPUT LC_UserName).
   ASSIGN LC_IMS2User = GC_UserID.
   RUN enable_UI.
           
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY LC_DB LC_Run LC_Dev LC_ComputerName LL_Net LC_UserName LC_IMS2User 
          LC_Agency LC_STNO LC_Fiscal LC_Copyright 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SYSENV THEN 
    DISPLAY SYSENV.Liscence_No SYSENV.Co_Name 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE IMAGE-4 Btn_OK Bn_WinVer Bn_SysInfo Bn_TechSupport 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


