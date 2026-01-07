&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
/*------------------------------------------------------------------------
  Description: Enable/Disable Issuing.
  Author: E.Bitar
  Created: 28/12/2000
------------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LL_CanRun AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-1 LR_Control Btn_OK IMAGE-1 Btn_Quit ~
LC_MESSAGE 
&Scoped-Define DISPLAYED-OBJECTS LR_Control LC_MESSAGE 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "OK" 
     SIZE 29.8 BY 1.1
     BGCOLOR 8 .

DEFINE BUTTON Btn_Quit AUTO-END-KEY 
     LABEL "Quit" 
     SIZE 29.8 BY 1.1
     BGCOLOR 8 .

DEFINE VARIABLE LC_MESSAGE AS CHARACTER INITIAL "This Program : (Enable/Disable) Subscription Issuing , To Prevent User From Making Undesirable Operations." 
     VIEW-AS EDITOR
     SIZE 30 BY 4
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "adeicon\advisor":U
     SIZE 30.4 BY 6.38.

DEFINE VARIABLE LR_Control AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Stop Issuing", 0,
"Release Issuing", 1
     SIZE 50.8 BY 1.43
     FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 61 BY 1.81.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     LR_Control AT ROW 1.81 COL 6.4 NO-LABEL
     Btn_OK AT ROW 4.29 COL 33.6
     Btn_Quit AT ROW 5.52 COL 33.6
     LC_MESSAGE AT ROW 6.81 COL 33.4 NO-LABEL
     RECT-1 AT ROW 1.52 COL 2.6
     IMAGE-1 AT ROW 4.67 COL 3.4
     SPACE(33.39) SKIP(0.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<Issuing Controller>"
         DEFAULT-BUTTON Btn_OK.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
                                                                        */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

ASSIGN 
       LC_MESSAGE:READ-ONLY IN FRAME Main-Frame        = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* <Issuing Controller> */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Frame
ON CHOOSE OF Btn_OK IN FRAME Main-Frame /* OK */
DO:
  RUN MAIN-LOGIC.
  APPLY "ENTRY" TO BTN_Quit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Quit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Quit Main-Frame
ON CHOOSE OF Btn_Quit IN FRAME Main-Frame /* Quit */
DO:
  MESSAGE "I'll Quit.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LR_Control
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LR_Control Main-Frame
ON VALUE-CHANGED OF LR_Control IN FRAME Main-Frame
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  RUN lib\CanDoIt.p ("Iss-Control", "RUN", OUTPUT LL_CanRun).
  WAIT-FOR CHOOSE OF BTN_QUIT.
END.

RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Frame _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME Main-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Frame _DEFAULT-ENABLE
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
  DISPLAY LR_Control LC_MESSAGE 
      WITH FRAME Main-Frame.
  ENABLE RECT-1 LR_Control Btn_OK IMAGE-1 Btn_Quit LC_MESSAGE 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Main-Logic Main-Frame 
PROCEDURE Main-Logic :
DO WITH FRAME MAIN-FRAME:
   IF LL_CanRun Then DO:
    IF LR_CONTROL = 0 THEN DO:
       FIND CODES WHERE CODES.Tbl_Name = "_GL-TRANSITORY" 
                        ANd CODES.CODE = "REG-ACC-PROD" NO-ERROR.
       IF AVAILABLE CODES THEN DO:                     
        CODES.CODE = REPLACE(CODES.Code, "REG-ACC-PROD", "STOP-REG-ACC-PROD").
        LC_MESSAGE = "You Are No More Able To Issue, Issuing Disabled...".
       END.
       ELSE DO:
         LC_MESSAGE = "Issuing Already Disabled, So Nothing To Do!!!".
       END.         
    END.
    IF LR_CONTROL = 1 THEN DO:
        FIND CODES WHERE CODES.Tbl_Name = "_GL-TRANSITORY" 
                         AND CODES.CODE = "STOP-REG-ACC-PROD" NO-ERROR.
       IF AVAILABLE CODES THEN DO:                     
        CODES.CODE = REPLACE(CODES.Code, "STOP-REG-ACC-PROD", "REG-ACC-PROD").
        LC_MESSAGE = "  You Are Able To Issue, Issuing Enabled...".
       END.
       ELSE DO:
        LC_MESSAGE = "Issuing Already Enabled, I'll Do Nothing!!!".
       END.         
    END.
DISPLAY LC_MESSAGE.
END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


