&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\InpSel.w
Description: Input String from SELECTION-LIST
 Parameters: Input PC_Label
             Input PC_Help
             Input PC_List
             I/O   PD_Value
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PC_Label  AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Title  AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Format AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Assist AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Value  AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_Policy AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PD_Value  AS CHAR NO-UNDO.
DEF VAR PC_Policy AS CHAR NO-UNDO.
ASSIGN PC_Label  = "Country"
       PC_Title  = "Select Country"
       PC_Format = "Lebanon,Syria,Jordan"
       PC_Assist = "User Assistance..."
       PD_Value  = "Syria".
&ENDIF
/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_Value cPolicyNo Btn_OK Btn_Cancel ~
LC_Assist 
&Scoped-Define DISPLAYED-OBJECTS cPolicyNo LC_Assist 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "Next >>":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Assist AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 52.6 BY 7.1
     FONT 4 NO-UNDO.

DEFINE VARIABLE cPolicyNo AS CHARACTER FORMAT "X(30)":U 
     LABEL "Original Source Policy no" 
     VIEW-AS FILL-IN 
     SIZE 39.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 30.8 BY 7.1.

DEFINE VARIABLE LD_Value AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 85.2 BY 8.43 TOOLTIP "Select Item and Press Ok"
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LD_Value AT ROW 8.76 COL 1.8 NO-LABEL
     cPolicyNo AT ROW 17.29 COL 28.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 18.52 COL 73.2
     Btn_Cancel AT ROW 18.52 COL 55.4
     LC_Assist AT ROW 1.33 COL 34.6 NO-LABEL
     IMAGE-1 AT ROW 1.33 COL 1.8
     SPACE(55.19) SKIP(11.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Change Original Policy Source and Policy No":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR IMAGE IMAGE-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       LC_Assist:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Assist:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR SELECTION-LIST LD_Value IN FRAME Main-Dlg
   NO-DISPLAY                                                           */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Next >> */
DO:
  IF SUBSTR(LD_Value,1,1) <> "1" AND
     cPolicyNo = "" THEN DO:
     MESSAGE "Missing Policy No!" SKIP(1)
             "This is Just a Warning." SKIP(1)
        VIEW-AS ALERT-BOX WARNING.
  END.
  ASSIGN PD_Value = LD_Value
         PC_Policy = cPolicyNo.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PD_Value PC_Policy.
  &ENDIF
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cPolicyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cPolicyNo Main-Dlg
ON LEAVE OF cPolicyNo IN FRAME Main-Dlg /* Original Source Policy no */
DO:
   ASSIGN cPolicyNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Assist
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Assist Main-Dlg
ON RETURN OF LC_Assist IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF LD_Value IN FRAME Main-Dlg
DO:
   RUN OVC-Value.
   APPLY "CHOOSE" TO Btn_OK. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value Main-Dlg
ON RETURN OF LD_Value IN FRAME Main-Dlg
DO:
   RUN OVC-Value.
   APPLY "CHOOSE" TO Btn_OK. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value Main-Dlg
ON VALUE-CHANGED OF LD_Value IN FRAME Main-Dlg
DO:
    RUN OVC-Value.
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LD_Value:LIST-ITEMS  = PC_Format
          /* LD_Value:INNER-LINES = NUM-ENTRIES(PC_Format) */
          LC_Assist             = PC_Assist
          LD_Value              = PD_Value
          LD_Value:SCREEN-VALUE = (IF LOOKUP(PD_Value, PC_Format) > 0 
                                      THEN PD_Value ELSE ?)
          cPolicyNo = PC_Policy.
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO LD_Value.
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY cPolicyNo LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LD_Value cPolicyNo Btn_OK Btn_Cancel LC_Assist 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-Value Main-Dlg 
PROCEDURE OVC-Value :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN LD_Value.
    IF SUBSTR(LD_Value,1,1) = "1" THEN DO:
       ASSIGN cPolicyNo = ""
              cPolicyNo:SCREEN-VALUE = ""
              cPolicyNo:SENSITIVE = no.
    END.
    ELSE DO:
       ASSIGN cPolicyNo = PC_Policy
              cPolicyNo:SCREEN-VALUE = PC_Policy
              cPolicyNo:SENSITIVE = yes.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

