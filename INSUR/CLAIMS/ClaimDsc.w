&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\claims\ClaimDes.w
  Purpose: Show/Edit Claim Description
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */


/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PC_Action       AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Title        AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PI_Size         AS INT  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_Details      AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_Action       AS CHAR NO-UNDO.
DEF VAR PC_Title        AS CHAR NO-UNDO.
DEF VAR PI_Size         AS INT  NO-UNDO.
DEF VAR PC_Details      AS CHAR NO-UNDO.
ASSIGN PC_Action = "view"
       PI_Size   = 200
       PC_Title  = "Claim Description"
       PC_Details = "Anything...".
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LL_Cancel       AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Editor Btn_Cancel LC_Notes 
&Scoped-Define DISPLAYED-OBJECTS LC_Editor LC_Item LC_Notes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Save" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 95.2 BY 7.24
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Item AS CHARACTER FORMAT "X(256)":U INITIAL "Claim Description" 
      VIEW-AS TEXT 
     SIZE 70.4 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Notes AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 95.2 BY .81
     FGCOLOR 9 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_Editor AT ROW 2.24 COL 2.8 NO-LABEL
     Btn_OK AT ROW 7.05 COL 98.6
     Btn_Cancel AT ROW 8.29 COL 98.6
     LC_Item AT ROW 1.19 COL 1 COLON-ALIGNED NO-LABEL
     LC_Notes AT ROW 9.71 COL 2.8 NO-LABEL
     SPACE(15.39) SKIP(0.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Claim Detail Description".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   EXP-POSITION                                                         */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:ROW              = 9
       FRAME MAIN-FRAME:COLUMN           = 11
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_OK IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_OK:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LC_Editor:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       LC_Editor:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Item IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Notes IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Claim Detail Description */
DO:
  APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Save */
DO:
   ASSIGN LC_Editor.
   IF LENGTH(LC_Editor) > PI_Size THEN DO:
      MESSAGE "You've Exceeded the Maximum of" PI_Size "Characters!" SKIP(1)
              "       Please Adjust your Entry!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   ASSIGN PC_Details = LC_Editor
          LL_Cancel  = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   IF PC_Action <> "View" THEN
      ASSIGN Btn_OK:VISIBLE   = yes
             Btn_OK:SENSITIVE = yes
             Btn_Cancel:LABEL = "Cancel".
   ELSE
      ASSIGN Btn_Cancel:LABEL = "Close".

   WAIT-FOR CHOOSE OF Btn_OK IN FRAME {&FRAME-NAME}
         OR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
&IF DEFINED(UIB_is_Running) NE 0 &THEN
MESSAGE "Editor:" PC_Details SKIP
        "Cancel?" LL_Cancel.
&ENDIF
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LC_Editor LC_Item LC_Notes 
      WITH FRAME MAIN-FRAME.
  ENABLE LC_Editor Btn_Cancel LC_Notes 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Item   = PC_Title
          LC_Editor = PC_Details
          LC_Editor:READ-ONLY = (PC_Action = "View")
          LL_Cancel = yes
          LC_Notes  = "".
   IF (PC_Action <> "View") AND
      ((PC_Title = "Claimant(s) Information") OR
       (PC_Title = "Claim Description")) THEN
      ASSIGN LC_Notes = "Note: Anything you enter here can be used to Search for the Claim.".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


