&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME MENU-WINDOW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MENU-WINDOW 
/*-----------------------------------------------------------------------------
         File: util\MenuRead.w 
  Description: Tree Structure Menu
        Notes:
            1) Set lLoadSecurity = yes to Load Security while reading Menu
            2) Set lHideCommands = yes to Load Only Commands that User can Run
                                       (will work only if lLoadSecurity = yes)
            3) lEMail Option depends on CODES record _SYSTEM.LMN/MAIL
-------------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER menu_name AS CHAR NO-UNDO.
&ELSE
 DEF VAR menu_name    AS CHAR INIT "Ims-ibp.mnu" NO-UNDO.
&ENDIF

&SCOPED-DEFINE MY-FRAME       MENU-FRAME

DEF VAR OLD-WINDOW     AS WIDGET-HANDLE  NO-UNDO.
DEF VAR LH_MENU-BAR    AS WIDGET-HANDLE  NO-UNDO.
DEF VAR LH_FIRST-CHILD AS WIDGET-HANDLE  NO-UNDO.
DEF VAR LI_AutoQuit    AS INTEGER        NO-UNDO.

DEF STREAM sMenu.
DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR menu_desc   AS CHAR NO-UNDO.
DEF VAR menu_line   AS CHAR NO-UNDO.
DEF VAR menu_title  AS CHAR NO-UNDO.
DEF VAR LC_AREA3    AS CHAR NO-UNDO.
DEF VAR LC_CoLogo   AS CHAR NO-UNDO.
DEF VAR LL_Access   AS LOG  NO-UNDO.
DEF VAR LL_CanBlock AS LOG  NO-UNDO.
DEF VAR LL_StayIn   AS LOG  NO-UNDO.
DEF VAR LL_Y2K      AS LOG  NO-UNDO.

{\dqprog\lib\MenuCre.i}
RUN lib\SysParam.p ("_SYSTEM.INI", "_Y2K-TESTING", OUTPUT LC_Work).
IF RETURN-VALUE = "" THEN LL_Y2K = (LC_Work = "yes").
ASSIGN OLD-WINDOW = ACTIVE-WINDOW:handle
       OLD-WINDOW:visible = no
       LC_CoLogo = trim(PDBName("ims"))
       LC_CoLogo = "gui\" + substr(LC_CoLogo, r-index(LC_CoLogo, "\") + 1) +
                   (IF LL_Y2K THEN "2.bmp" ELSE "1.bmp").

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR hSelected   AS INT  NO-UNDO.
DEF VAR hNode       AS INT  NO-UNDO.

DEF VAR LC_Program  AS CHAR  NO-UNDO.
DEF VAR cModuleData AS CHAR  NO-UNDO.
DEF VAR cModule     AS CHAR  NO-UNDO.
DEF VAR cPassword   AS CHAR  NO-UNDO.
DEF VAR lCanRun     AS LOG   NO-UNDO.
DEF VAR lRunning    AS LOG   NO-UNDO.

DEF VAR lButtons      AS LOG   INIT yes NO-UNDO.
DEF VAR lIcons        AS LOG   INIT yes NO-UNDO.
DEF VAR lLines        AS LOG   INIT yes NO-UNDO.
DEF VAR lSHowHelp     AS LOG   INIT yes NO-UNDO.
DEF VAR lLoadSecurity AS LOG   INIT yes NO-UNDO.
DEF VAR lHideCommands AS LOG   INIT no  NO-UNDO.
DEF VAR lEMail        AS LOG   NO-UNDO.

FIND CODES WHERE CODES.Tbl_Name = "_SYSTEM.LMN"
             AND CODES.Code = "MAIL" NO-LOCK NO-ERROR.
lEMail = (AVAILABLE CODES).

RUN lib\SysParam.p ("_SYSTEM.INI", "_LOAD-SECURITY", OUTPUT LC_Work).
IF RETURN-VALUE = "" THEN lLoadSecurity = (LC_Work = "yes").

RUN lib\SysParam.p ("_SYSTEM.INI", "HIDE-COMMANDS", OUTPUT LC_Work).
IF RETURN-VALUE = "" THEN lHideCommands = (LC_Work = "yes").

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MENU-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CLIENT-IMG 
&Scoped-Define DISPLAYED-OBJECTS LC_Mail 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MENU-WINDOW AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE SUB-MENU m_File 
       MENU-ITEM m_Expand_All   LABEL "&Expand All"   
       MENU-ITEM m_Collapse_All LABEL "Collapse All"  
       RULE
       MENU-ITEM m_Read_Mail    LABEL "Read &Mail"    
       RULE
       MENU-ITEM m_Open         LABEL "&Open..."      
       MENU-ITEM m_View_Text_File LABEL "&View Text File..."
       RULE
       MENU-ITEM m_Exit         LABEL "E&xit"         .

DEFINE SUB-MENU m_Options 
       MENU-ITEM m_Show_Menu_Help LABEL "Show Command &Help"
              TOGGLE-BOX
       MENU-ITEM m_Show_Lines   LABEL "Hide &Lines"   
              TOGGLE-BOX
       MENU-ITEM m_Show_Buttons LABEL "Hide &Buttons" 
              TOGGLE-BOX
       MENU-ITEM m_Show_Icons   LABEL "Hide &Icons"   
              TOGGLE-BOX.

DEFINE SUB-MENU m_Help 
       MENU-ITEM m_Contents     LABEL "Contents"      
       MENU-ITEM m_Search_Help  LABEL "Search Help"   
       MENU-ITEM m_How_to_use_Help LABEL "How to use Help"
       RULE
       MENU-ITEM m_About_IMS    LABEL "About IMS"     .

DEFINE MENU MENU-BAR-MENU-WINDOW MENUBAR
       SUB-MENU  m_File         LABEL "&File"         
       SUB-MENU  m_Options      LABEL "&Options"      
       SUB-MENU  m_Help         LABEL "&Help"         .

DEFINE MENU POPUP-MENU-cHelp 
       MENU-ITEM m_Print        LABEL "Print Help"    .


/* Definitions of handles for OCX Containers                            */
DEFINE VARIABLE chTreeView AS WIDGET-HANDLE NO-UNDO.
DEFINE VARIABLE chchTreeView AS COMPONENT-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 65.4 BY 13.52 NO-BOX 
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Mail AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 65.4 BY .62
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE IMAGE CLIENT-IMG
     FILENAME "gui\sna1":U
     SIZE 65.8 BY 7.29.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MENU-FRAME
     cHelp AT ROW 1.19 COL 59.6 NO-LABEL
     LC_Mail AT ROW 14.81 COL 59.4 NO-LABEL
     CLIENT-IMG AT ROW 15.71 COL 59.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 22
         BGCOLOR 15 .


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MENU-WINDOW ASSIGN
         HIDDEN             = YES
         TITLE              = "IMS"
         COLUMN             = 3.8
         ROW                = 1.67
         HEIGHT             = 23
         WIDTH              = 125.2
         MAX-HEIGHT         = 33.43
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.43
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.

ASSIGN {&WINDOW-NAME}:MENUBAR    = MENU MENU-BAR-MENU-WINDOW:HANDLE.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MENU-WINDOW
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MENU-FRAME
                                                                        */
/* SETTINGS FOR EDITOR cHelp IN FRAME MENU-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cHelp:HIDDEN IN FRAME MENU-FRAME           = TRUE
       cHelp:POPUP-MENU IN FRAME MENU-FRAME       = MENU POPUP-MENU-cHelp:HANDLE
       cHelp:READ-ONLY IN FRAME MENU-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Mail IN FRAME MENU-FRAME
   NO-ENABLE ALIGN-L                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MENU-WINDOW)
THEN MENU-WINDOW:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MENU-FRAME
/* Query rebuild information for FRAME MENU-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MENU-FRAME */
&ANALYZE-RESUME

 



/* **********************  Create OCX Containers  ********************** */

&ANALYZE-SUSPEND _CREATE-DYNAMIC

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN

CREATE CONTROL-FRAME chTreeView ASSIGN
       FRAME        = FRAME MENU-FRAME:HANDLE
       ROW          = 1.1
       COLUMN       = 1
       HEIGHT       = 21.91
       WIDTH        = 57.8
       HIDDEN       = no
       SENSITIVE    = yes.
      chTreeView:NAME = "chTreeView":U .
/* chTreeView OCXINFO:CREATE-CONTROL from: {6C00BE45-F188-11D2-8CE6-00A0D21A0A6B} type: TreeView4GL */

&ENDIF

&ANALYZE-RESUME /* End of _CREATE-DYNAMIC */


/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MENU-WINDOW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MENU-WINDOW MENU-WINDOW
ON END-ERROR OF MENU-WINDOW /* IMS */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MENU-WINDOW MENU-WINDOW
ON WINDOW-CLOSE OF MENU-WINDOW /* IMS */
DO:
   RUN Exit.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME chTreeView
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL chTreeView MENU-WINDOW
ON ENTRY OF chTreeView /* TreeView4GL */
DO:
   ChChTreeview:TreeView4GL:GotohNode( hNode ) NO-ERROR. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL chTreeView MENU-WINDOW
PROCEDURE chTreeView.TreeView4GL.OnChange .
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  Required for OCX.
    NodeInfo
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER p-NodeInfo AS CHARACTER NO-UNDO.
DEF VAR cEntry     AS CHAR  NO-UNDO.
DEF VAR cType      AS CHAR  NO-UNDO.
DEF VAR cHelpText  AS CHAR  NO-UNDO.

DO WITH FRAME MENU-FRAME:
   ASSIGN hNode     = INTEGER(ENTRY(2,p-nodeinfo,chr(1)))
          cEntry    = ENTRY(6,ENTRY(3,p-nodeinfo,chr(1)), "~t")
          cType     = ENTRY(1, cEntry)
          cModule   = ENTRY(2, cEntry)
          lRunning  = (ENTRY(4, cEntry) = "yes")
          cPassword = ENTRY(6, cEntry).
   IF cType = "" THEN DO:
      ASSIGN cModuleData = ""
             cModule = ""
             lCanRun = no
             cHelp = ""
             cHelp:VISIBLE = no.
      RETURN "".
   END.
   IF lLoadSecurity AND
      NOT lShowHelp THEN DO:
      ASSIGN lCanRun = (ENTRY(5, cEntry) = "yes")
             cModuleData = REPLACE(ENTRY(7, cEntry),"|",",").
   END.
   ELSE DO:
      RUN GetModule (cType, cModule, OUTPUT cModuleData, OUTPUT lCanRun, OUTPUT cHelpText).
   END.
   IF GL_Develop THEN DO:
      cHelp = "Module: "  + cModule + chr(13) +
              "Can Run? " + STRING(lCanRun,"yes/no") + chr(13) +
              "Password: " + (IF cPassword = "" THEN "none" ELSE "") + chr(13) +
              "Result: " + cModuleData + chr(13) + 
              "_______ Help _______" + chr(13) + 
              cHelpText.
   END.
   ELSE DO:
      cHelp = cHelpText.
   END.
   IF lShowHelp THEN DO:
      DISPLAY cHelp WITH FRAME MENU-FRAME.
      /* ENABLE  cHelp WITH FRAME MENU-FRAME. */
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL chTreeView MENU-WINDOW
PROCEDURE chTreeView.TreeView4GL.OnDblClick .
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  None required for OCX.
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MENU-FRAME:
   RUN RunModule.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL chTreeView MENU-WINDOW
PROCEDURE chTreeView.TreeView4GL.OnKeyPress .
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  Required for OCX.
------------------------------------------------------------------------------*/
DEFINE INPUT-OUTPUT PARAMETER p-Key AS INTEGER NO-UNDO.
  CASE p-Key:
       WHEN 13 THEN DO:
          IF cModuleData = "" THEN DO:
             RUN FlipNode.
             p-Key = 0.
             APPLY "ENTRY" TO ChTreeview.
          END.
          ELSE DO:
             p-Key = 0.
             RUN RunModule.
          END.
        END.
       OTHERWISE DO:
          APPLY "ENTRY" TO ChTreeview.
        END.
  END CASE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_About_IMS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_About_IMS MENU-WINDOW
ON CHOOSE OF MENU-ITEM m_About_IMS /* About IMS */
DO:
   LC_Program = GetProgram("root\AboutIms.w", GL_Develop).
   RUN VALUE(LC_Program).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Collapse_All
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Collapse_All MENU-WINDOW
ON CHOOSE OF MENU-ITEM m_Collapse_All /* Collapse All */
DO:
   RUN CollapseAllNodes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Contents
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Contents MENU-WINDOW
ON CHOOSE OF MENU-ITEM m_Contents /* Contents */
DO:
   LC_Program = GetProgram("help\IMSHelp.p", GL_Develop).
   RUN VALUE(LC_Program).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Exit MENU-WINDOW
ON CHOOSE OF MENU-ITEM m_Exit /* Exit */
DO:
   RUN Exit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Expand_All
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Expand_All MENU-WINDOW
ON CHOOSE OF MENU-ITEM m_Expand_All /* Expand All */
DO:
  RUN ExpandAllNodes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Open MENU-WINDOW
ON CHOOSE OF MENU-ITEM m_Open /* Open... */
DO:
   LC_Program = GetProgram("util\OpenFile.w", GL_Develop).
   RUN VALUE(LC_Program).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Read_Mail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Read_Mail MENU-WINDOW
ON CHOOSE OF MENU-ITEM m_Read_Mail /* Read Mail */
DO:
   RUN ReadMail.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Show_Buttons
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Show_Buttons MENU-WINDOW
ON VALUE-CHANGED OF MENU-ITEM m_Show_Buttons /* Hide Buttons */
DO:
  ASSIGN lButtons = NOT lButtons
         chChTreeview:TreeView4GL:Buttons = lButtons. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Show_Icons
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Show_Icons MENU-WINDOW
ON VALUE-CHANGED OF MENU-ITEM m_Show_Icons /* Hide Icons */
DO:
  ASSIGN lIcons = NOT lIcons
         chChTreeview:TreeView4GL:Images = lIcons.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Show_Lines
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Show_Lines MENU-WINDOW
ON VALUE-CHANGED OF MENU-ITEM m_Show_Lines /* Hide Lines */
DO:
  ASSIGN lLines = NOT lLines
         chChTreeview:TreeView4GL:Lines = lLines.     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Show_Menu_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Show_Menu_Help MENU-WINDOW
ON VALUE-CHANGED OF MENU-ITEM m_Show_Menu_Help /* Show Command Help */
DO:
   ASSIGN lSHowHelp = NOT lSHowHelp
          cHelp:VISIBLE IN FRAME MENU-FRAME = lSHowHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_View_Text_File
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_View_Text_File MENU-WINDOW
ON CHOOSE OF MENU-ITEM m_View_Text_File /* View Text File... */
DO:
   LC_Program = GetProgram("util\ViewText.w", GL_Develop).
   RUN VALUE(LC_Program).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MENU-WINDOW 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
DO:
   IF VALID-HANDLE(MENU-WINDOW) THEN DELETE WIDGET MENU-WINDOW.
   ASSIGN OLD-WINDOW:visible = yes.
   APPLY "ENTRY" TO OLD-WINDOW.
   IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   DEF VAR hStatus      AS WIDGET-HANDLE NO-UNDO.
   DEF VAR iCount       AS INTEGER       NO-UNDO.

   RUN lib\CanDoIt.p  ("Liscence", "BlockAccess", OUTPUT LL_CanBlock).
   
   FIND USERS WHERE USERS.User_Id = GC_UserID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE USERS THEN QUIT.
   LI_AutoQuit = (IF USERS.Auto_Quit = 0 THEN 60 ELSE (USERS.Auto_Quit * 60)).
   RUN Enable_UI.
   CLIENT-IMG:LOAD-IMAGE(LC_CoLogo).
   /* 
   chchTreeView:TreeView4GL:AxBorderStyle = 2.
   chchTreeView:TreeView4GL:Refresh().
   */
   RUN LoadMenu.
   ASSIGN MENU-WINDOW:TITLE = menu_title.
   
   /**** DISABLE STATUS ***********************************/
   RUN lib\_status.p
        (MENU-WINDOW,         /* Parent Window   */
         "40,10,25",        /* Size of Boxes   */
         yes,               /* Show Top bar    */
         4,                 /* Font            */
         OUTPUT hStatus,    /* Handle of Frame */
         OUTPUT iCount).    /* Boxes Created   */
   
   ASSIGN hStatus:VISIBLE = yes
          LC_AREA3 = (IF GL_DEMO THEN "(Demo) " ELSE "") +
                     (IF GL_DEVELOP 
                         THEN "Developer"
                         ELSE (IF GL_ADMIN THEN "Admin"
                                           ELSE TRIM(GC_UserID))) +
                     " /WS" + GC_Agency + "-" + GC_Station.
   RUN lib\_statdsp.p (hStatus, 1, 
                     chr(169) + " 1997 Data Quest. All rights reserved.").
   RUN lib\_statdsp.p (hStatus, 2, STRING(TODAY, "99/99/9999")).
   RUN lib\_statdsp.p (hStatus, 3, LC_AREA3).
   /************************************************************************/
   
   HIDE LC_Mail IN FRAME MENU-FRAME.
      
   RUN CheckMail.
   
   chChTreeview:TreeView4GL:Lines = yes.
   chChTreeview:TreeView4GL:Buttons = yes.
   chChTreeview:TreeView4GL:Track = no.
   chChTreeview:TreeView4GL:Images = yes.
   ASSIGN lSHowHelp = no.
   /* MESSAGE chchTreeView:TreeView4GL:AxBorderStyle. */
   APPLY "ENTRY" to ChTreeview.
   APPLY "home"  to ChTreeview.

   WAIT-FOR CLOSE OF THIS-PROCEDURE.
   
   /****** DISABLED 
   REPEAT:
      WAIT-FOR CLOSE OF THIS-PROCEDURE PAUSE LI_AutoQuit.
      RUN CheckRunning.
      IF RETURN-VALUE = "QUIT" THEN DO:
         LI_AutoQuit = -1.
         LEAVE.
      END.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
   *****************/
END.
IF LI_AutoQuit = -1 THEN RETURN "QUIT".
RETURN "".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckAccess MENU-WINDOW 
PROCEDURE CheckAccess :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Work    AS CHAR NO-UNDO.
DEF VAR i          AS INT  NO-UNDO.
DO WITH FRAME MENU-FRAME:
   LL_StayIn = yes.
   RUN lib\SysParam.p ("_SYSTEM.INI", "_SYSTEM-ACCESS", OUTPUT LC_Work).
   IF RETURN-VALUE = "ERROR" THEN 
      LL_Access = no.
   ELSE
      LL_Access = (LC_Work = "yes").
   IF NOT LL_Access AND
      NOT LL_CanBlock THEN DO:
      MESSAGE "Access to IMS.2 is Prohibited for Now." SKIP(1)
              "This is Due to a Process that requires" SKIP
              "Exclusive Access to the IMS.2 Database." SKIP(1)
              "Once this Process is Done, Access will" SKIP
              "be Restored again. Please, Close ALL" SKIP
              "the Processes you're running and Quit." SKIP(1)
              "  For more information, Please Check" SKIP
              "     with the System Administrator," SKIP(1)
              "  THANK YOU FOR YOUR PATIENCE." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "You're Kindly Requested to Quit IMS.2".
      LL_StayIn = no.
      RETURN "ERROR".
   END.
   /*
   RUN CheckMail.
   IF LC_Mail:VISIBLE THEN DO i = 1 to 10:
      IF SUBSTR(LC_Mail:SCREEN-VALUE,1,60) = FILL(" ",60) THEN
         LC_Mail:SCREEN-VALUE = LC_Mail.
      ELSE
         LC_Mail:SCREEN-VALUE = " " + LC_Mail:SCREEN-VALUE.
   END.
   */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckMail MENU-WINDOW 
PROCEDURE CheckMail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{util\CheckEMail.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckRunning MENU-WINDOW 
PROCEDURE CheckRunning :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LH_FirstProc  AS HANDLE    NO-UNDO.
DEF VAR LH_FirstOne   AS HANDLE    NO-UNDO.
   ASSIGN LH_FirstProc = SESSION:FIRST-PROCEDURE
          LH_FirstOne  = SESSION:FIRST-PROCEDURE.
   DO WHILE VALID-HANDLE(LH_FirstProc):
      IF LH_FirstProc:PRIVATE-DATA <> ? AND
         LH_FirstProc:PRIVATE-DATA <> "" THEN RETURN "".
      LH_FirstProc = LH_FirstProc:NEXT-SIBLING.
   END.
RETURN "QUIT".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CollapseAllNodes MENU-WINDOW 
PROCEDURE CollapseAllNodes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i     AS INT  NO-UNDO.
DEF VAR a     AS CHAR NO-UNDO.
DEF VAR hNode AS INT  NO-UNDO.
DO WITH FRAME MENU-FRAME: 
   chChTreeview:TreeView4GL:TreeRefresh = false.
   DO i = 1 TO chChTreeview:TreeView4GL:ChildrenNumber(0) :
      a = chChTreeview:TreeView4GL:GetNode( I - 1).  /* Rel to 0 */
      hNode = int(entry(2, a, chr(1))).       /* Get the node handle */
      IF chChTreeview:TreeView4GL:Expanded( hNode ) THEN
         chChTreeview:TreeView4GL:Expanded( hNode ) = false.
   END.
   chChTreeview:TreeView4GL:TreeRefresh = true.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE control_load MENU-WINDOW _CONTROL-LOAD
PROCEDURE control_load :
/*------------------------------------------------------------------------------
  Purpose:     Load the OCXs    
  Parameters:  <none>
  Notes:       Here we load, initialize and make visible the 
               OCXs in the interface.                        
------------------------------------------------------------------------------*/

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN
DEFINE VARIABLE UIB_S    AS LOGICAL    NO-UNDO.
DEFINE VARIABLE OCXFile  AS CHARACTER  NO-UNDO.

OCXFile = SEARCH( "MenuRead.wrx":U ).
IF OCXFile = ? THEN
  OCXFile = SEARCH(SUBSTRING(THIS-PROCEDURE:FILE-NAME, 1,
                     R-INDEX(THIS-PROCEDURE:FILE-NAME, ".":U), "CHARACTER":U) + "wrx":U).

IF OCXFile <> ? THEN
DO:
  ASSIGN
    chchTreeView = chTreeView:COM-HANDLE
    UIB_S = chchTreeView:LoadControls( OCXFile, "chTreeView":U)
  .
  RUN initialize-controls IN THIS-PROCEDURE NO-ERROR.
END.
ELSE MESSAGE "MenuRead.wrx":U SKIP(1)
             "The binary control file could not be found. The controls cannot be loaded."
             VIEW-AS ALERT-BOX TITLE "Controls Not Loaded".

&ENDIF

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MENU-WINDOW _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MENU-WINDOW)
  THEN DELETE WIDGET MENU-WINDOW.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MENU-WINDOW _DEFAULT-ENABLE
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
  RUN control_load.
  DISPLAY LC_Mail 
      WITH FRAME MENU-FRAME IN WINDOW MENU-WINDOW.
  ENABLE CLIENT-IMG 
      WITH FRAME MENU-FRAME IN WINDOW MENU-WINDOW.
  {&OPEN-BROWSERS-IN-QUERY-MENU-FRAME}
  VIEW MENU-WINDOW.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Execute MENU-WINDOW 
PROCEDURE Execute :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_PROGRAM        AS CHAR NO-UNDO.
DEF VAR LL_OKRUN          AS LOG NO-UNDO.
DEF VAR LI_STACK          AS INT NO-UNDO.
  
   ASSIGN GH_MENU-ITEM = ?
          LC_PROGRAM   = ENTRY(1, cModuleData).
   LL_OKRUN = True.
   /* DISABLED: NO PASSWORD ON MENUS
   IF cPassword <> "" THEN
      RUN lib\GetPwd.p(TRIM(cPassword), OUTPUT LL_OKRUN).
   */

   IF LL_OKRUN THEN DO:
      RUN CheckAccess.
      IF LL_StayIn THEN DO:
         ASSIGN GI_RUNNING  = GI_RUNNING + 1.
         RUN VALUE(LC_PROGRAM) PERSISTENT.
      END.
   END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Exit MENU-WINDOW 
PROCEDURE Exit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_EXIT      AS LOG       NO-UNDO.
DEF VAR LC_EXIT      AS CHAR      NO-UNDO.
DEF VAR LH_FirstProc AS HANDLE    NO-UNDO.
DEF VAR LH_FirstOne  AS HANDLE    NO-UNDO.
DEF VAR LH_WinHandle AS HANDLE    NO-UNDO.
DEF VAR LL_WORK      AS LOG       NO-UNDO.
    ASSIGN LH_FirstProc = SESSION:FIRST-PROCEDURE
           LH_FirstOne  = SESSION:FIRST-PROCEDURE.
    DO WHILE VALID-HANDLE(LH_FirstProc):
       IF LH_FirstProc:PRIVATE-DATA <> ? AND
          LH_FirstProc:PRIVATE-DATA <> "" THEN DO:
          MESSAGE "You still have at least 1 Running" SKIP
                  "Process that has to be Closed!"    SKIP(1)
                  /* "1st: "  + LH_FirstOne:FILENAME     SKIP
                  "File: " + LH_FirstProc:FILENAME    SKIP
                  "Data: " + LH_FirstProc:PRIVATE-DATA */
             VIEW-AS ALERT-BOX ERROR IN WINDOW MENU-WINDOW.
          ASSIGN LH_WinHandle = LH_FirstProc:CURRENT-WINDOW.
          IF VALID-HANDLE(LH_WinHandle) THEN
             ASSIGN LH_WinHandle:WINDOW-STATE = 3
                    LL_WORK = LH_WinHandle:MOVE-TO-TOP().
          RETURN "".
       END.
       LH_FirstProc = LH_FirstProc:NEXT-SIBLING.
    END.
    chchTreeView:TreeView4GL:Clear().
    APPLY "CLOSE" TO THIS-PROCEDURE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExpandAllNodes MENU-WINDOW 
PROCEDURE ExpandAllNodes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i     AS INT  NO-UNDO.
DEF VAR a     AS CHAR NO-UNDO.
DEF VAR hNode AS INT  NO-UNDO.
DO WITH FRAME MENU-FRAME: 
   chChTreeview:TreeView4GL:TreeRefresh = false.
   DO i = 1 TO chChTreeview:TreeView4GL:ChildrenNumber(0) :
      a = chChTreeview:TreeView4GL:GetNode( I - 1).  /* Rel to 0 */
      hNode = int(entry(2, a, chr(1))).       /* Get the node handle */
      IF NOT chChTreeview:TreeView4GL:Expanded( hNode ) THEN
         chChTreeview:TreeView4GL:Expanded( hNode ) = true.      
   END.
   chChTreeview:TreeView4GL:TreeRefresh = true.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlipNode MENU-WINDOW 
PROCEDURE FlipNode :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  chChTreeview:TreeView4GL:Expanded( hNode ) =
     NOT chChTreeview:TreeView4GL:Expanded( hNode ) NO-ERROR.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetModule MENU-WINDOW 
PROCEDURE GetModule :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER pType      AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER pModule    AS CHAR  NO-UNDO.
DEF OUTPUT PARAMETER pResult    AS CHAR  NO-UNDO.
DEF OUTPUT PARAMETER lSensitive AS LOG   NO-UNDO.
DEF OUTPUT PARAMETER pHelpText  AS CHAR  NO-UNDO.

DEF VAR pgm   AS CHAR NO-UNDO.
{\dqprog\lib\SecurDef.i}              /* Define Security Variables */
DO WITH FRAME MENU-FRAME:
   ASSIGN pgm = (IF pModule = "" THEN "notyet" ELSE pModule)
          LC_MODULE  = pgm
          LC_BUTTON  = "View"
          LC_BTNDESC = "Menu Access"
          LC_RESULT  = "0,"
          pResult    = LC_RESULT
          lSensitive = no
          pHelpText  = "".
   FIND MODULES WHERE MODULES.Module = pgm NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MODULES THEN
      IF NOT GL_DEVELOP THEN RETURN "".
      {\dqprog\lib\SecurChk.i flag}        /* Check Security */
      ASSIGN pgm = (IF pModule = "Exit" 
                       THEN "Exit" 
                       ELSE MODULES.Pathname + Modules.Program)
             pResult = pgm + "," + 
                       SUBSTR(LC_RESULT,3) + "," + 
                       MODULES.Module + "," +
                       (IF INDEX(pType, "H") > 0 THEN "H" ELSE "N")
             pHelpText = MODULES.ModDetails
             lSensitive = (IF GL_DEVELOP 
                              THEN (pgm <> "lib\notyet.p")
                              ELSE ((MODULES.Module_Status = 2) AND
                                    (SUBSTR(LC_RESULT,1,1) = "1") AND
                                    (pgm <> "lib\notyet.p")) OR (lbl = "E&xit")).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadMenu MENU-WINDOW 
PROCEDURE LoadMenu :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR A         AS CHAR  NO-UNDO.
DEF VAR cMenu     AS CHAR  NO-UNDO.
DEF VAR iMenuLvl  AS INT   NO-UNDO.
DEF VAR i         AS INT   NO-UNDO.
DEF VAR j         AS INT   NO-UNDO.
DEF VAR cHelp     AS CHAR  NO-UNDO.
DEF VAR cName     AS CHAR  NO-UNDO.
DEF VAR cType     AS CHAR  NO-UNDO.
DEF VAR cRun      AS CHAR  NO-UNDO.
DEF VAR iLevel    AS INT   NO-UNDO.
DEF VAR cIcon     AS CHAR  NO-UNDO.
DEF VAR cIRun     AS CHAR  NO-UNDO.
DEF VAR lAddNode  AS LOG   NO-UNDO.
DEF VAR iNbrCmd   AS INT   NO-UNDO.
DEF VAR cTab      AS CHAR INIT "~t" NO-UNDO.
DEF VAR cRunList  AS CHAR INIT "Open file,View Text/Print file,Exit" NO-UNDO.
DEF VAR cRunProg  AS CHAR INIT "OpenFile,ViewText,Exit" NO-UNDO.
DEF VAR cRunImage AS CHAR INIT "3,17,23" NO-UNDO.

DO WITH FRAME MENU-FRAME:
   ASSIGN CLIENT-IMG:TOOLTIP = GC_CoName + " - IMS " + chr(169) + " 1997, Data Quest".
   INPUT FROM value(menu_name).
   IMPORT UNFORMATTED menu_line.

   IF CAPS(SUBSTR(menu_line,1,10)) = "MENU_NAME="
      THEN ASSIGN menu_title = SUBSTR(menu_line,11).
      ELSE menu_desc = menu_line.
   chChTreeview:TreeView4GL:TreeRefresh = false.
   chchTreeView:TreeView4GL:ReplaceImage(24,"icons\Run.ico").
   chchTreeView:TreeView4GL:ReplaceImage(28,"icons\File.ico").
   chchTreeView:TreeView4GL:ReplaceImage(29,"icons\SecurKey.ico").
   chchTreeView:TreeView4GL:ReplaceImage(30,"gui\Misc06.ico").
   REPEAT:
       IMPORT UNFORMATTED menu_line.
       ASSIGN cName  = TRIM(ENTRY(1, menu_line, "|"))
              cType  = TRIM(ENTRY(2, menu_line, "|"))
              cRun   = ENTRY(3, menu_line, "|")
              iLevel = R-INDEX(cName, "-")
              cName  = REPLACE(cName, "&", "")
              cName  = REPLACE(cName, "-", "")
              cIcon  = ENTRY(INDEX("HPS",cType) + 1, "25,25,28,29")
              cIRun  = "24".
       IF cType = "R" OR
          TRIM(cName) = ""  OR
          cName = "Exit"    OR
          cName = "Open..." OR
          cName = "View Text/Print Files" THEN NEXT.
       IF cName = "Help" THEN LEAVE.
       lAddNode = yes.
       IF lLoadSecurity AND 
          cRun <> "" THEN DO:
          ASSIGN cModule = cRun.
          RUN GetModule (cType, cModule, OUTPUT cModuleData, OUTPUT lCanRun, OUTPUT cHelp).
          IF NOT lCanRun OR
             ENTRY(1,cModuleData) = "" THEN DO:
             ASSIGN cIRun = "30"
                    cIcon = "30"
                    lAddNode = NOT lHideCommands.
          END.
          cModuleData = REPLACE(cModuleData,",","|").
       END.
       ELSE DO:
          ASSIGN cModuleData = ""
                 lCanRun = yes.
       END.
       IF lAddNode THEN DO:
          ASSIGN A = TRIM(STRING(iLevel)) + cTab +
                     cName + cTab +
                     (IF cType = "" THEN "0,1" ELSE cIcon) + cTab + 
                     (IF cType = "" THEN "" ELSE cIRun) + cTab + cTab +
                     cType + "," 
                           + cRun + ","
                           + (IF INDEX("HPS",cType) > 0 THEN "yes" ELSE "no") + "," 
                           + "no"  + ","                       /* Running  */
                           + STRING(lCanRun,"yes/no") + ","    /* CanRun   */
                           + ""    + ","                       /* Password */
                           + cModuleData
                           .
          IF cRun = "" THEN DO:
             ASSIGN iNbrCmd = 0
                    iMenuLvl = iLevel
                    cMenu = A.    /* Save Menu Node until we're sure it has at least 1 Program */
          END.
          ELSE DO:
             iNbrCmd = iNbrCmd + 1.
             IF iNbrCmd = 1 AND
                iLevel > iMenuLvl THEN DO:
                chChTreeview:TreeView4GL:addnodes( cMenu ).
             END.
             chChTreeview:TreeView4GL:addnodes( A ).
          END.
       END.
   END.
   cModuleData = "".
   INPUT STREAM sMenu CLOSE.
   IF SUBSTR(menu_desc,1,1) = "," THEN 
      menu_desc = SUBSTR(menu_desc, 2).
   chChTreeview:TreeView4GL:TreeRefresh = true.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReadMail MENU-WINDOW 
PROCEDURE ReadMail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MENU-FRAME:
   IF NOT lEMail THEN DO:
      MESSAGE "Mail Module Not Implemented!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   LC_Program = GetProgram("util\ReadMail.w", GL_Develop).
   RUN VALUE(LC_Program).
   RUN CheckMail.
   RUN CheckAccess.  
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RunModule MENU-WINDOW 
PROCEDURE RunModule :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MENU-FRAME:
   IF cModuleData = "" OR
      ENTRY(3,cModuleData) = "" THEN RETURN "".
   IF NOT lCanRun THEN DO:
      MESSAGE "You are Not Authorized to Run this Module!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   RUN lib\IsRunning.p (cModule, OUTPUT lRunning).
   IF lRunning THEN DO:
      /* MESSAGE "Module Already Running!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION. */
      RETURN NO-APPLY.
   END.
   RUN Execute.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


