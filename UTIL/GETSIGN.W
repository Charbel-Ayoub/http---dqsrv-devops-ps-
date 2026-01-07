&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\GetSign.w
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
{incl\sysvar.i}
DEF INPUT        PARAMETER PC_Reason AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Assist AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_Value  AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PL_Cancel AS LOG  NO-UNDO.
&ELSE
{incl\sysvar.i NEW}
{incl\UIBisRUN.i}
DEF VAR PC_Reason AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
ASSIGN PC_Assist = "Signing for..."
       PC_Value  = ""
       PC_Reason = "ADV/COM".
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_OldValue AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Value LC_Assist Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_Today LC_UserID LC_Reason LC_ReasonDesc ~
LC_Value LC_Assist 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14 TOOLTIP "Cancel Signature Process"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.14 TOOLTIP "Complete Signature Preocess"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Assist AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 86.2 BY 6.67 TOOLTIP "Reason Description"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Reason AS CHARACTER FORMAT "X(256)":U 
     LABEL "Reason" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_ReasonDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 75.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 27.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Value AS CHARACTER FORMAT "XXXX-XXXX-XXXX-XXXX":U 
     LABEL "Signature" 
     VIEW-AS FILL-IN 
     SIZE 27.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 101.6 BY 4.71
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 42.6 BY 1.62
     FGCOLOR 4 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LD_Today AT ROW 1.52 COL 10.4 COLON-ALIGNED
     LC_UserID AT ROW 1.52 COL 73.6 COLON-ALIGNED
     LC_Reason AT ROW 2.62 COL 10.4 COLON-ALIGNED
     LC_ReasonDesc AT ROW 2.62 COL 25.4 COLON-ALIGNED NO-LABEL
     LC_Value AT ROW 4.19 COL 32.8 HELP
          "Enter SIgnature" DEBLANK  AUTO-RETURN 
     LC_Assist AT ROW 6.19 COL 1.8 NO-LABEL
     Btn_OK AT ROW 10.24 COL 89
     Btn_Cancel AT ROW 11.71 COL 89
     RECT-1 AT ROW 1.29 COL 1.8
     RECT-2 AT ROW 3.91 COL 31.2
     SPACE(30.01) SKIP(7.54)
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

/* SETTINGS FOR FILL-IN LC_Reason IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ReasonDesc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Value IN FRAME Main-Dlg
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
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
ON END-ERROR OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
  ASSIGN PC_Value  = LC_Value.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PC_Value SKIP
           PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN PC_Value  = LC_OldValue
         PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PC_Value SKIP
           PL_Cancel.
  &ENDIF
   RETURN.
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


&Scoped-define SELF-NAME LC_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Value Main-Dlg
ON LEAVE OF LC_Value IN FRAME Main-Dlg /* Signature */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Value Main-Dlg
ON RETURN OF LC_Value IN FRAME Main-Dlg /* Signature */
DO:
   ASSIGN {&SELF-NAME}.
   APPLY "GO" TO FRAME Main-Dlg.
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
   ASSIGN LC_OldValue          = PC_Value
          LD_Today             = TODAY
          LC_UserID            = GC_UserID
          PL_Cancel            = no
          FRAME Main-Dlg:TITLE = "Please, Enter Electronic Signature"
          LC_Assist            = PC_Assist
          LC_Value             = PC_Value
          LC_Reason            = PC_Reason.
   RUN lib\GetFull.p ("_ES-REASONS", PC_Reason, "0", no, OUTPUT LC_ReasonDesc).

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
  DISPLAY LD_Today LC_UserID LC_Reason LC_ReasonDesc LC_Value LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LC_Value LC_Assist Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


