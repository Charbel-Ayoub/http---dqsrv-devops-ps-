&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\InpInt.w
Description: Input Integer Value
 Parameters: Input PC_Label
             Input PC_Help
             Input PC_Format
             I/O   PD_Value
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PC_Label   AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Title   AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Format  AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Assist  AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Product AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PL_Cancel  AS LOG  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Value   AS INT  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Value2  AS DATE NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Value3  AS DATE NO-UNDO.

&ELSE
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PD_Value  AS INT  NO-UNDO.
ASSIGN PC_Label  = "#Years"
       PC_Title   = "Enter Nbr of Years"
       PC_Format = ">>9"
       PC_Assist = "User Assistance..."
       PD_Value  = 15.
&ENDIF
/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_Value LD_Value-2 LD_Value-3 LC_Assist ~
Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_Value LD_Value-2 LD_Value-3 LC_Assist 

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
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Assist AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 76.6 BY 2.81
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Value AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "Fill 5" 
     VIEW-AS FILL-IN 
     SIZE 19.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Value-2 AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 19.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Value-3 AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 19.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 91.6 BY 1.86.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LD_Value AT ROW 1.48 COL 17.6 COLON-ALIGNED AUTO-RETURN 
     LD_Value-2 AT ROW 1.48 COL 45.8 COLON-ALIGNED AUTO-RETURN 
     LD_Value-3 AT ROW 1.48 COL 71 COLON-ALIGNED AUTO-RETURN 
     LC_Assist AT ROW 3.24 COL 2.6 NO-LABEL
     Btn_OK AT ROW 3.24 COL 80.2
     Btn_Cancel AT ROW 4.91 COL 80.2
     RECT-1 AT ROW 1.14 COL 2.6
     SPACE(0.99) SKIP(3.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Dialog Box 1":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

ASSIGN 
       LC_Assist:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Assist:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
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

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   PD_Value = LD_Value.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PD_Value.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN PL_Cancel = ?.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* OK */
DO:
   ASSIGN LD_VALUE-2 LD_VALUE-3.
   IF (LD_VALUE-2 <> ? AND LD_VALUE-3 = ?)   THEN DO:
        MESSAGE "Invalid Date!!" VIEW-AS ALERT-BOX TITLE "Warning".
        Apply "ENTRY" TO LD_VALUE-3.
        RETURN NO-APPLY.
   END.
   ELSE 
    IF (LD_VALUE-2 = ? AND LD_VALUE-3 <> ?) THEN DO:
        MESSAGE "Invalid Date!!" VIEW-AS ALERT-BOX TITLE "Warning".
        Apply "ENTRY" TO LD_VALUE-2.
        RETURN NO-APPLY.        
    END.
    ELSE APPLY "GO" TO FRAME Main-Dlg.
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
ON LEAVE OF LD_Value IN FRAME Main-Dlg /* Fill 5 */
DO:
   ASSIGN {&SELF-NAME}.
   IF LD_VALUE <> 0 THEN DO:
        IF NOT CAN-FIND (FIRST POLCOM WHERE POLCOM.PRODUCT = PC_PRODUCT AND POLCOM.POLICY_NO = LD_VALUE) THEN DO:
             MESSAGE "Sorry,Wrong Polciy No!!" VIEW-AS ALERT-BOX TITLE "Warning".
             APPLY "Entry" TO LD_VALUE.
        END.
        ELSE DO:
            ASSIGN PL_CANCEL = FALSE.
            APPLY "ENTRY" TO LD_VALUE-2.
        END.
            
    END.
    ELSE DO:
        PL_CANCEL = TRUE.
        APPLY "ENTRY" TO LD_VALUE-2.
    END.    
        
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value Main-Dlg
ON RETURN OF LD_Value IN FRAME Main-Dlg /* Fill 5 */
DO:
   APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Value-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value-2 Main-Dlg
ON LEAVE OF LD_Value-2 IN FRAME Main-Dlg /* From */
DO:
   ASSIGN {&SELF-NAME}.
   ASSIGN PD_VALUE2 = LD_VALUE-2.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value-2 Main-Dlg
ON RETURN OF LD_Value-2 IN FRAME Main-Dlg /* From */
DO:
   APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Value-3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value-3 Main-Dlg
ON LEAVE OF LD_Value-3 IN FRAME Main-Dlg /* To */
DO:
   ASSIGN {&SELF-NAME}.
   ASSIGN PD_VALUE3 = LD_VALUE-3.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value-3 Main-Dlg
ON RETURN OF LD_Value-3 IN FRAME Main-Dlg /* To */
DO:
   APPLY "LEAVE" TO SELF.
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
   ASSIGN FRAME Main-Dlg:TITLE = PC_Title
          LD_Value:LABEL       = PC_Label
          LD_Value:FORMAT      = PC_Format
          LC_Assist            = PC_Assist
          LD_Value             = PD_Value.          
   RUN enable_UI.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  DISPLAY LD_Value LD_Value-2 LD_Value-3 LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LD_Value LD_Value-2 LD_Value-3 LC_Assist Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


