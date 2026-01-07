&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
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
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */


/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
   DEF INPUT PARAMETER PD_CollectionDate AS DATE NO-UNDO.
&ELSE
     DEF VAR PD_CollectionDate AS DATE INIT TODAY NO-UNDO.
&ENDIF

DEFINE VARIABLE LI_Month AS INTEGER    NO-UNDO.

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CBX_Month LI_Year BTN_Print BTN_Extract ~
BTN_Close RECT-142 RECT-143 
&Scoped-Define DISPLAYED-OBJECTS CBX_Month LI_Year 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON BTN_Close 
     LABEL "Close" 
     SIZE 16.6 BY 1.1.

DEFINE BUTTON BTN_Extract 
     LABEL "Extract E-Files" 
     SIZE 16.6 BY 1.1.

DEFINE BUTTON BTN_Print 
     LABEL "Report" 
     SIZE 16.6 BY 1.1.

DEFINE VARIABLE CBX_Month AS CHARACTER FORMAT "X(256)":U INITIAL ? 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     DROP-DOWN-LIST
     SIZE 19.6 BY 1.05
     BGCOLOR 14 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN 
     SIZE 7.6 BY 1
     BGCOLOR 14 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-142
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47 BY 1.62.

DEFINE RECTANGLE RECT-143
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 4.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     CBX_Month AT ROW 1.67 COL 9.8 COLON-ALIGNED HELP
          "Select Month"
     LI_Year AT ROW 1.71 COL 36.2 COLON-ALIGNED HELP
          "Enter Year"
     BTN_Print AT ROW 1.71 COL 58
     BTN_Extract AT ROW 3.19 COL 58
     BTN_Close AT ROW 4.71 COL 58
     RECT-142 AT ROW 1.38 COL 3
     RECT-143 AT ROW 1.38 COL 56.8
     SPACE(1.59) SKIP(0.47)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Generate Medicard Feedback For The Month Of".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME BTN_Extract
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTN_Extract Dialog-Frame
ON CHOOSE OF BTN_Extract IN FRAME Dialog-Frame /* Extract E-Files */
DO:
    DO WITH FRAME DIALOG-FRAME:
        RUN ValidateData.
        IF RETURN-VAL <> "" THEN RETURN NO-APPLY.

        RUN ACC\CARDS\SNA\Medicard-Feedback.p(LI_Month, LI_Year).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BTN_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTN_Print Dialog-Frame
ON CHOOSE OF BTN_Print IN FRAME Dialog-Frame /* Report */
DO:
    DO WITH FRAME DIALOG-FRAME:
        RUN ValidateData.
        IF RETURN-VAL <> "" THEN RETURN NO-APPLY.

        RUN ACC\CARDS\SNA\Medicard-Feedback-Rep.p(LI_Month, LI_Year).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CBX_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CBX_Month Dialog-Frame
ON ENTRY OF CBX_Month IN FRAME Dialog-Frame /* Month */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CBX_Month Dialog-Frame
ON LEAVE OF CBX_Month IN FRAME Dialog-Frame /* Month */
DO:
    DO WITH FRAME DIALOG-FRAME:
        ASSIGN {&self-name}.
        IF LI_Year = YEAR(TODAY) AND CODES.CODE > STRING(MONTH(TODAY),"99") THEN DO:
            MESSAGE "Entered Date must be less or equal to" TODAY
                VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CBX_Month Dialog-Frame
ON VALUE-CHANGED OF CBX_Month IN FRAME Dialog-Frame /* Month */
DO:
    DO WITH FRAME DIALOG-FRAME:
        ASSIGN {&self-name}.
        APPLY "LEAVE" TO SELF.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year Dialog-Frame
ON LEAVE OF LI_Year IN FRAME Dialog-Frame /* Year */
DO:
    DO WITH FRAME DIALOG-FRAME:
        ASSIGN {&SELF-NAME}.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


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
  RUN setFrame.
  IF RETURN-VALUE <> "" THEN DO:
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
  END.
  WAIT-FOR "CHOOSE" OF BTN_Close.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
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
  DISPLAY CBX_Month LI_Year 
      WITH FRAME Dialog-Frame.
  ENABLE CBX_Month LI_Year BTN_Print BTN_Extract BTN_Close RECT-142 RECT-143 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Dialog-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME DIALOG-FRAME:
    CBX_Month:LIST-ITEMS = "".
    FOR EACH CODES WHERE CODES.Tbl_Name = "MONTHS" NO-LOCK:
        CBX_Month:ADD-LAST(CODES.Eng_full).
    END.

    FIND CODES WHERE CODES.Tbl_Name = "MONTHS"
                 AND Codes.CODE     = STRING(MONTH(PD_CollectionDate),"99") NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN DO:
        MESSAGE "Error Occured When Getting Data"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "error".
    END.

    ASSIGN
        CBX_Month = Codes.Eng_Full
        LI_Year   = YEAR(PD_CollectionDate).
    DISPLAY CBX_Month LI_Year.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Dialog-Frame 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME DIALOG-FRAME:
    ASSIGN
        CBX_Month
        LI_YEAr.

    IF LI_Year > YEAR(TODAY) OR LI_Year < YEAR(TODAY) - 10 THEN DO:
        MESSAGE "Invalid Selection Period"
            VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO LI_Year.
        RETURN "ERROR".
    END.

    LI_Month = CBX_Month:LOOKUP(CBX_Month).

    FIND CODES WHERE CODES.Tbl_Name = "MONTHS"
                 AND CODES.CODE     = STRING(LI_Month,"99") NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN DO:
        MESSAGE "Month Not available"
            VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO CBX_Month.
        RETURN "error".
    END.

    IF  LI_Year  = YEAR(TODAY)  AND 
        LI_Month > MONTH(TODAY) THEN DO:

        MESSAGE "Invalid Selection Period"
            VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO CBX_Month.
        RETURN "ERROR".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

