&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME winMain
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS winMain 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
DEF VAR hGetCursorPos AS HANDLE.
DEF VAR hCurwin       AS HANDLE.
DEF VAR lTerminatingExecution AS LOGICAL INITIAL ?. 

DEF VAR iEtime          AS INTEGER.
DEF VAR iUpdateInterval AS INTEGER.
DEF VAR iSecCounter     AS INTEGER.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DEFAULT-FRAME

/* Standard List Definitions                                            */
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-1 filPctFree 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR winMain AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE VARIABLE FILL-IN-1 AS CHARACTER FORMAT "X(24)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE-PIXELS 140 BY 24
     BGCOLOR 8 FGCOLOR 1 FONT 0 NO-UNDO.

DEFINE VARIABLE filPctFree AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41.72 BY 1.41
     BGCOLOR 8 FGCOLOR 1 FONT 5 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DEFAULT-FRAME
     FILL-IN-1 AT Y 0 X 127 NO-LABEL
     filPctFree AT ROW 2.94 COL 19.2 NO-LABEL
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         NO-LABELS THREE-D 
         AT COL 1 ROW 1
         SCROLLABLE SIZE 71.96 BY 7.96
         FONT 2.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW winMain ASSIGN
         HIDDEN             = YES
         TITLE              = "MouseXY"
         HEIGHT-P           = 154
         WIDTH-P            = 360
         MAX-HEIGHT-P       = 1024
         MAX-WIDTH-P        = 1280
         VIRTUAL-HEIGHT-P   = 1024
         VIRTUAL-WIDTH-P    = 1280
         RESIZE             = no
         SCROLL-BARS        = no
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
/* SETTINGS FOR WINDOW winMain
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME DEFAULT-FRAME
   UNDERLINE                                                            */
ASSIGN 
       FRAME DEFAULT-FRAME:HEIGHT           = 7.95
       FRAME DEFAULT-FRAME:WIDTH            = 72.

/* SETTINGS FOR FILL-IN FILL-IN-1 IN FRAME DEFAULT-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN filPctFree IN FRAME DEFAULT-FRAME
   NO-ENABLE ALIGN-L                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(winMain)
THEN winMain:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME winMain
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL winMain winMain
ON END-ERROR OF winMain /* MouseXY */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL winMain winMain
ON WINDOW-CLOSE OF winMain /* MouseXY */
DO:
  /* This event will close the window and terminate the procedure.  */
  lTerminatingExecution = YES.
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK winMain 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  
/***********************************/
/***** START OF USER-CODE AREA *****/
/***********************************/
  hCurwin = THIS-PROCEDURE:CURRENT-WINDOW.

  /* CONFIGURE STATUS WINDOW UPDATE INTERVALS */
  iUpdateInterval = 50. /*  (n / 1000) = seconds */
  iSecCounter = 0.

  /* Reset elapsed time to 0 */
  iEtime = ETIME(YES).

  /* Main iterating block */
  DO WHILE VALID-HANDLE(hCurwin): 
      IF  lTerminatingExecution = YES THEN LEAVE.
      PROCESS EVENTS.
      iEtime = ETIME.
      /* Update Etime in Status Process */
      IF VALID-HANDLE(hCurwin) AND iEtime > (iSecCounter + iUpdateInterval) THEN DO:  
          RUN API_GetFreeSystemResources.
          filPctFree:SCREEN-VALUE = TRIM(RETURN-VALUE) + "%". 
          PROCESS EVENTS.
          
          RUN API_GetCursorPos. /*** THIS GETS MOUSE POS ***/
          
          FILL-IN-1:SCREEN-VALUE = RETURN-VALUE.
          IF hCurwin:WINDOW-STATE = WINDOW-MINIMIZED THEN DO:
              hCurwin:TITLE = filPctFree:SCREEN-VALUE + "__" + STRING(TODAY,"99/99/99") + "__" + STRING(TIME,"HH:MM:SS")
                            + " X=" + ENTRY(1,RETURN-VALUE) + ","
                            + "Y=" + ENTRY(2,RETURN-VALUE). 
          END.
          ELSE hCurwin:TITLE = STRING(TIME,"HH:MM:SS"). 
          iSecCounter = ETIME.
        
      END.

  END.
  
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE API_GetCursorPos winMain 
PROCEDURE API_GetCursorPos :
/*PURPOSE: Make system call to grab mouse cursor position. 
  RETURN:  String in the format of  "Xpos,Ypos" 
  AUTHOR:  Dan Karbowsky / March 1996           
  =========================================================*/
    DEF VAR cCursorPos AS CHARACTER.
    DEF VAR mptMouseXY AS MEMPTR.
    DEF VAR iX AS INTEGER.
    DEF VAR iY AS INTEGER.

    /* Define space for 2 integers */
    SET-SIZE(mptMouseXY) = 4. 

    /* Issue API call */
    RUN GetCursorPos (OUTPUT mptMouseXY).
    iX=GET-SHORT(mptMouseXY,1).
    iY=GET-SHORT(mptMouseXY,3).
    cCursorPos = TRIM(STRING(iX))  + ","
               + TRIM(STRING(iY)).
    RETURN (cCursorPos).
END PROCEDURE.

PROCEDURE GetCursorPos EXTERNAL "user.exe" :
    DEF OUTPUT PARAMETER mptMouseXY AS MEMPTR.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE API_GetFreeSystemResources winMain 
PROCEDURE API_GetFreeSystemResources :
/*------------------------------------------------------------------------------
  Description: Returns Percentage of free system resources.
  Input Parameters:
  Output Parameters:
       rc (int)      - return code (non-zero = ok)
  Author: Dan Karbowsky
  Created: March 5, 1995
------------------------------------------------------------------------*/
DEF VAR rc      AS INTEGER NO-UNDO. /* non-zero = ok */

RUN GetFreeSystemResources ( INPUT 0, OUTPUT rc ).
RETURN STRING(rc).
                   
END PROCEDURE.

PROCEDURE GetFreeSystemResources EXTERNAL "user.exe":
  DEFINE INPUT  PARAMETER rcsmode        AS SHORT. /* 0=System, 1=GDI, 2=User */
  DEFINE RETURN PARAMETER rc             AS SHORT.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI winMain _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(winMain)
  THEN DELETE WIDGET winMain.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI winMain _DEFAULT-ENABLE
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
  DISPLAY FILL-IN-1 filPctFree 
      WITH FRAME DEFAULT-FRAME IN WINDOW winMain.
  VIEW FRAME DEFAULT-FRAME IN WINDOW winMain.
  {&OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME}
  VIEW winMain.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


