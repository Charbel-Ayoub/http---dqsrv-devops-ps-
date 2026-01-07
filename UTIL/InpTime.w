&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\InpTime.w
Description: Input Time String AS HH:MM:SS in 24 Hours Format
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
DEF INPUT-OUTPUT PARAMETER PC_Value  AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PL_Cancel AS LOG  NO-UNDO.
&ELSE
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
ASSIGN PC_Label  = "Time of Claim"
       PC_Title  = "Enter Time of Claim..."
       PC_Format = "XX:XX:XX"
       PC_Assist = "Enter the Exact Time in 24 Hours format (HH:MM:SS) when the Claim Occured"
       PC_Value  = "11:05:00".
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_OldValue AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR LI_Work AS INT NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Value Btn_OK Btn_Cancel LC_Assist 
&Scoped-Define DISPLAYED-OBJECTS cLabelFirstLine LC_Value LC_Assist 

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
     SIZE 14 BY 1.14 TOOLTIP "OK"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Assist AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 52 BY 7.48 NO-BOX 
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE cLabelFirstLine AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 80.2 BY .62 NO-UNDO.

DEFINE VARIABLE LC_Value AS CHARACTER FORMAT "X(256)":U 
     LABEL "" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 30.8 BY 7.1.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.2 BY 2.24.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     cLabelFirstLine AT ROW 9.52 COL 3.6 NO-LABEL
     LC_Value AT ROW 10.24 COL 73 DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 11.76 COL 73.2
     Btn_Cancel AT ROW 11.76 COL 55.4
     LC_Assist AT ROW 1.33 COL 34.6 NO-LABEL
     IMAGE-1 AT ROW 1.33 COL 1.8
     RECT-1 AT ROW 9.33 COL 2
     SPACE(0.59) SKIP(1.56)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Dialog Box 1":L
         DEFAULT-BUTTON Btn_OK.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN cLabelFirstLine IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR IMAGE IMAGE-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       LC_Assist:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Assist:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LC_Value IN FRAME Main-Dlg
   ALIGN-L                                                              */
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
ON END-ERROR OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   APPLY "CHOOSE" TO Btn_Cancel.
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


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Next >> */
DO:
  RUN ValidateTime.
  IF RETURN-VALUE <> "" THEN  RETURN NO-APPLY.
  ASSIGN PC_Value  = STRING(LC_Value,"XX:XX:XX").
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PC_Value SKIP
           PL_Cancel.
  &ENDIF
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
ON LEAVE OF LC_Value IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Value Main-Dlg
ON RETURN OF LC_Value IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
   APPLY "CHOOSE" TO Btn_OK.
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
          PL_Cancel            = no
          FRAME Main-Dlg:TITLE = PC_Title
          cLabelFirstLine = ""
          LC_Value:FORMAT      = "XX:XX:XX"
          LC_Assist            = PC_Assist
          LC_Value = (IF PC_Value = "" THEN "000000" ELSE REPLACE(PC_Value,":","")).
   IF LENGTH(PC_Label) > 25 THEN DO:
      ASSIGN LI_Work = LENGTH(PC_Label) - 25
             i = INDEX(SUBSTR(PC_Label,LI_Work), " ").
      /* MESSAGE PC_Label LENGTH(PC_Label) SKIP i SKIP(1)
              SUBSTR(PC_Label,1, LI_Work + i - 1) SKIP
              SUBSTR(PC_Label, LI_Work + i). */
      IF i > 0 THEN DO:
         ASSIGN cLabelFirstLine = SUBSTR(PC_Label,1, LI_Work + i - 1)
                LC_Value:LABEL = SUBSTR(PC_Label, LI_Work + i).
      END.
      ELSE DO:
         ASSIGN cLabelFirstLine = PC_Label
                LC_Value:LABEL = "".
      END.
   END.
   ELSE DO:
      LC_Value:LABEL = PC_Label.
   END.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_OK.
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
  DISPLAY cLabelFirstLine LC_Value LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LC_Value Btn_OK Btn_Cancel LC_Assist 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateTime Main-Dlg 
PROCEDURE ValidateTime :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cString AS CHAR NO-UNDO.
DEF VAR cHour   AS CHAR NO-UNDO.
DEF VAR cMin    AS CHAR NO-UNDO.
DEF VAR cSec    AS CHAR NO-UNDO.
DEF VAR iHour   AS INT  NO-UNDO.
DEF VAR iMin    AS INT  NO-UNDO.
DEF VAR iSec    AS INT  NO-UNDO.

DO WITH FRAME MAIN-Dlg:
   ASSIGN cString = LC_Value:SCREEN-VALUE
          cHour = ENTRY(1, cString, ":")
          cMin  = ENTRY(2, cString, ":")
          cSec  = ENTRY(3, cString, ":").
   IF cHour < "00" OR cHour > "23" OR
      cMin  < "00" OR cMin  > "59" OR
      cSec  < "00" OR cSec  > "59" THEN DO:
      MESSAGE "Invalid Time Value:" cString SKIP(1)
              "  - Hours Range: 00 - 23" SKIP
              "  - Minutes: 00 - 59" SKIP
              "  - Seconds: 00 - 59" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LC_Value.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


