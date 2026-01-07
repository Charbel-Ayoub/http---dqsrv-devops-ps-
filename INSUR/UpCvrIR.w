&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialg-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialg-Frame 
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

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialg-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS FL_PRODUCT FL_POLICY fl_cover LD_EFFDATE ~
B_Ok LD_expiry Btn_Cancel RS_Status LD_SDate RECT-1 RECT-2 
&Scoped-Define DISPLAYED-OBJECTS FL_PRODUCT FL_POLICY fl_cover LD_EFFDATE ~
LD_expiry RS_Status LD_SDate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON B_Ok 
     LABEL "OK" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE fl_cover AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cover" 
     VIEW-AS FILL-IN 
     SIZE 13.8 BY 1 NO-UNDO.

DEFINE VARIABLE FL_POLICY AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "Policy No" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1 NO-UNDO.

DEFINE VARIABLE FL_PRODUCT AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 12.6 BY 1 NO-UNDO.

DEFINE VARIABLE LD_EFFDATE AS DATE FORMAT "99/99/9999":U 
     LABEL "Effective Date" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1 NO-UNDO.

DEFINE VARIABLE LD_expiry AS DATE FORMAT "99/99/9999":U 
     LABEL "Expiry Date" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1 NO-UNDO.

DEFINE VARIABLE LD_SDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Status Date" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1 NO-UNDO.

DEFINE VARIABLE RS_Status AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Normal", 0,
"Stopped", 1
     SIZE 26.4 BY 1.76 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.6 BY 3.43.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 69.4 BY 5.48.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialg-Frame
     FL_PRODUCT AT ROW 2.52 COL 10 COLON-ALIGNED
     FL_POLICY AT ROW 2.52 COL 37.4 COLON-ALIGNED
     fl_cover AT ROW 2.52 COL 65.2 COLON-ALIGNED
     LD_EFFDATE AT ROW 5.91 COL 17.4 COLON-ALIGNED
     B_Ok AT ROW 6.95 COL 73.8
     LD_expiry AT ROW 7.38 COL 17.4 COLON-ALIGNED
     Btn_Cancel AT ROW 8.48 COL 73.8
     RS_Status AT ROW 8.62 COL 41 NO-LABEL
     LD_SDate AT ROW 8.91 COL 17.4 COLON-ALIGNED
     RECT-1 AT ROW 1.43 COL 1.8
     RECT-2 AT ROW 5.14 COL 2
     SPACE(18.39) SKIP(1.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Update Effective & Expiry For IR"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialg-Frame
                                                                        */
ASSIGN 
       FRAME Dialg-Frame:SCROLLABLE       = FALSE
       FRAME Dialg-Frame:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialg-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialg-Frame Dialg-Frame
ON WINDOW-CLOSE OF FRAME Dialg-Frame /* Update Effective  Expiry For IR */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Ok
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Ok Dialg-Frame
ON CHOOSE OF B_Ok IN FRAME Dialg-Frame /* OK */
DO:
    IF DATE(LD_EFFDATE:SCREEN-VALUE) > DATE(LD_EXPIRY:SCREEN-VALUE) THEN DO:
        MESSAGE "Expiry Date cannot be less than Effective Date.".
        RETURN NO-APPLY.
    END.

    FIND POLCOM WHERE POLCOM.Product   = FL_PRODUCT
                  AND POLCOM.Policy_no = FL_POLICY NO-LOCK NO-ERROR.
    IF AVAILABLE POLCOM THEN DO:
        FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo AND POLATM.Cover = FL_COVER NO-ERROR.
        IF AVAILABLE POLATM THEN DO:
            ASSIGN POLATM.Cov_Inception = DATE(LD_EFFDATE:SCREEN-VALUE)
                   POLATM.Cov_Expiry    = DATE(LD_EXPIRY:SCREEN-VALUE)
                   POLATM.Cov_SDate     = DATE(LD_SDate:SCREEN-VALUE)
                   POLATM.Cov_SCode     = RS_Status:SCREEN-VALUE.
            MESSAGE "It's successfully updated.".
            ASSIGN FL_PRODUCT:SCREEN-VALUE = ""
                   FL_POLICY:SCREEN-VALUE  = "0"
                   LD_EFFDATE:SCREEN-VALUE = ""
                   LD_SDate:SCREEN-VALUE   = ""
                   LD_EXPIRY:SCREEN-VALUE  = "" 
                   FL_COVER:SCREEN-VALUE   = "".
            APPLY "ENTRY" TO FL_PRODUCT.
        END.
        ELSE
            MESSAGE "Policy Atoms (Coverages) record is not found.".
    END.
    ELSE
        MESSAGE "Policy Common Table record is not found.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME fl_cover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fl_cover Dialg-Frame
ON LEAVE OF fl_cover IN FRAME Dialg-Frame /* Cover */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fl_cover Dialg-Frame
ON VALUE-CHANGED OF fl_cover IN FRAME Dialg-Frame /* Cover */
DO:
    ASSIGN  LD_SDate:SCREEN-VALUE   = ""
            LD_EFFDATE:SCREEN-VALUE = ""
            LD_EXPIRY:SCREEN-VALUE  = ""
            RS_Status:SCREEN-VALUE  = "0".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FL_POLICY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL_POLICY Dialg-Frame
ON LEAVE OF FL_POLICY IN FRAME Dialg-Frame /* Policy No */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL_POLICY Dialg-Frame
ON VALUE-CHANGED OF FL_POLICY IN FRAME Dialg-Frame /* Policy No */
DO:
    ASSIGN  LD_SDate:SCREEN-VALUE   = ""
            LD_EFFDATE:SCREEN-VALUE = ""
            LD_EXPIRY:SCREEN-VALUE  = ""
            RS_Status:SCREEN-VALUE  = "0".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FL_PRODUCT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL_PRODUCT Dialg-Frame
ON LEAVE OF FL_PRODUCT IN FRAME Dialg-Frame /* Product */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL_PRODUCT Dialg-Frame
ON VALUE-CHANGED OF FL_PRODUCT IN FRAME Dialg-Frame /* Product */
DO:
    ASSIGN  LD_SDate:SCREEN-VALUE   = ""
            LD_EFFDATE:SCREEN-VALUE = ""
            LD_EXPIRY:SCREEN-VALUE  = ""
            RS_Status:SCREEN-VALUE  = "0".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_EFFDATE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_EFFDATE Dialg-Frame
ON ENTRY OF LD_EFFDATE IN FRAME Dialg-Frame /* Effective Date */
DO:
    FIND POLCOM WHERE POLCOM.Product   = FL_PRODUCT
                  AND POLCOM.Policy_no = FL_POLICY NO-LOCK NO-ERROR.
    IF AVAILABLE POLCOM THEN DO:
        FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo AND POLATM.Cover = FL_COVER NO-ERROR.
        IF AVAILABLE POLATM THEN DO:
            ASSIGN  LD_EFFDATE              = POLATM.Cov_Inception
                    LD_EXPIRY               = POLATM.Cov_Expiry
                    LD_SDate                = POLATM.Cov_SDate
                    LD_SDate:SCREEN-VALUE   = STRING(POLATM.Cov_SDate, "99/99/9999")
                    LD_EFFDATE:SCREEN-VALUE = STRING(POLATM.Cov_Inception, "99/99/9999")
                    LD_EXPIRY:SCREEN-VALUE  = STRING(POLATM.Cov_Expiry, "99/99/9999")
                    RS_Status:SCREEN-VALUE  = POLATM.Cov_SCode.  

        END.
        ELSE
            MESSAGE "Policy Atoms (Coverages) record is not found.".
    END.
    ELSE
        MESSAGE "Policy Common Table record is not found.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialg-Frame 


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
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialg-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Dialg-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialg-Frame  _DEFAULT-ENABLE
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
  DISPLAY FL_PRODUCT FL_POLICY fl_cover LD_EFFDATE LD_expiry RS_Status LD_SDate 
      WITH FRAME Dialg-Frame.
  ENABLE FL_PRODUCT FL_POLICY fl_cover LD_EFFDATE B_Ok LD_expiry Btn_Cancel 
         RS_Status LD_SDate RECT-1 RECT-2 
      WITH FRAME Dialg-Frame.
  VIEW FRAME Dialg-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialg-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

