&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\InpDate.w
Description: Input Date Value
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
DEF INPUT        PARAMETER PC_Label  AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Title  AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Format AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Assist AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Value  AS DATE NO-UNDO.
&ELSE
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
DEF VAR PC_Format AS CHAR NO-UNDO.
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PD_Value  AS DATE NO-UNDO.
ASSIGN PC_Label  = "Date of Birth"
       PC_Title  = "Enter Birthdate"
       PC_Format = "99/99/9999"
       PC_Assist = "User Assistance..."
       PD_Value  = DATE (09,12,1954).
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR i AS INT NO-UNDO.
DEF VAR LI_Work AS INT NO-UNDO.
DEF VAR LL_NEXT AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_Unknown Btn_OK Btn_Cancel LC_Assist 
&Scoped-Define DISPLAYED-OBJECTS LL_Unknown cLabel LC_Assist ~
cLabelFirstLine 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of handles for OCX Containers                            */
DEFINE VARIABLE CtrlFrame AS WIDGET-HANDLE NO-UNDO.
DEFINE VARIABLE chCtrlFrame AS COMPONENT-HANDLE NO-UNDO.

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
     VIEW-AS EDITOR
     SIZE 52 BY 7.48 NO-BOX 
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE cLabel AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 14.4 BY .62 NO-UNDO.

DEFINE VARIABLE cLabelFirstLine AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 63 BY .62 NO-UNDO.

DEFINE VARIABLE LD_Value AS DATE FORMAT "99/99/9999":U 
     LABEL "Fill 5" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 30.8 BY 7.1.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.2 BY 2.62.

DEFINE VARIABLE LL_Unknown AS LOGICAL INITIAL no 
     LABEL "Unkown" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .81
     FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LL_Unknown AT ROW 9.38 COL 67.4
     cLabel AT ROW 10.48 COL 49.2 COLON-ALIGNED NO-LABEL
     LD_Value AT ROW 10.24 COL 65.4 COLON-ALIGNED
     Btn_OK AT ROW 11.76 COL 72
     Btn_Cancel AT ROW 11.76 COL 55.4
     LC_Assist AT ROW 1.33 COL 34.6 NO-LABEL
     cLabelFirstLine AT ROW 9.52 COL 3.6 NO-LABEL
     IMAGE-1 AT ROW 1.33 COL 1.8
     RECT-1 AT ROW 9 COL 2
     SPACE(0.59) SKIP(1.51)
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
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN cLabel IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cLabelFirstLine IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR IMAGE IMAGE-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       LC_Assist:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Assist:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LD_Value IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Value:HIDDEN IN FRAME Main-Dlg           = TRUE.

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

 



/* **********************  Create OCX Containers  ********************** */

&ANALYZE-SUSPEND _CREATE-DYNAMIC

&IF "{&OPSYS}" = "WIN32":U AND "{&WINDOW-SYSTEM}" NE "TTY":U &THEN

CREATE CONTROL-FRAME CtrlFrame ASSIGN
       FRAME        = FRAME Main-Dlg:HANDLE
       ROW          = 10.24
       COLUMN       = 67.4
       HEIGHT       = 1.05
       WIDTH        = 18.6
       HIDDEN       = no
       SENSITIVE    = yes.
      CtrlFrame:NAME = "CtrlFrame":U .
/* CtrlFrame OCXINFO:CREATE-CONTROL from: {20DD1B9E-87C4-11D1-8BE3-0000F8754DA1} type: DTPicker */
      CtrlFrame:MOVE-AFTER(Btn_OK:HANDLE IN FRAME Main-Dlg).

&ENDIF

&ANALYZE-RESUME /* End of _CREATE-DYNAMIC */


/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Next >> */
DO:
   PD_Value = LD_Value.
   LL_NEXT = TRUE.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE string(PD_Value,"99/99/9999").
  &ENDIF
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CtrlFrame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CtrlFrame Main-Dlg
ON LEAVE OF CtrlFrame /* DTPicker */
DO:
   LD_Value = chCtrlFrame:DTPicker:value().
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
   def var ld_old as date no-undo.
   assign ld_old = {&SELF-NAME}.
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN do:
      message "Invalid Date format".
      ASSIGN {&SELF-NAME}:screen-value = string(ld_old)
             {&SELF-NAME}.
      RETURN NO-APPLY.
   end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value Main-Dlg
ON RETURN OF LD_Value IN FRAME Main-Dlg /* Fill 5 */
DO:
   def var ld_old as date no-undo.
   assign ld_old = {&SELF-NAME}.
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN do:
      message "Invalid Date format".
      ASSIGN {&SELF-NAME}:screen-value = string(ld_old)
             {&SELF-NAME}.
      RETURN NO-APPLY.
   end.
   APPLY "CHOOSE" TO Btn_OK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Unknown
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Unknown Main-Dlg
ON VALUE-CHANGED OF LL_Unknown IN FRAME Main-Dlg /* Unkown */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN LD_Value = ?
             chCtrlFrame:DTPicker:enabled() = no.
   
END.
   ELSE DO:
      chCtrlFrame:DTPicker:enabled() = yes.
   END.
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
          LD_Value:FORMAT      = PC_Format
          LC_Assist            = PC_Assist
          LD_Value             = PD_Value.
   IF LENGTH(PC_Label) > 45 THEN DO:
      ASSIGN LI_Work = LENGTH(PC_Label) - 45
             i = INDEX(SUBSTR(PC_Label,LI_Work), " ").
      /* MESSAGE PC_Label LENGTH(PC_Label) SKIP i SKIP(1)
              SUBSTR(PC_Label,1, LI_Work + i - 1) SKIP
              SUBSTR(PC_Label, LI_Work + i). */
      IF i > 0 THEN DO:
         ASSIGN cLabelFirstLine = SUBSTR(PC_Label,1, LI_Work + i - 1)
                LD_Value:LABEL = SUBSTR(PC_Label, LI_Work + i)
                cLabel = SUBSTR(PC_Label, LI_Work + i).
      END.
      ELSE DO:
         ASSIGN cLabelFirstLine = PC_Label
                LD_Value:LABEL = ""
                cLabel = "".
      END.
   END.
   ELSE DO:
      ASSIGN LD_Value:LABEL = PC_Label
             cLabel = PC_Label.
   END.
   RUN enable_UI.
   IF PD_Value <> ? THEN DO:
      ASSIGN LL_Unknown = no
             chCtrlFrame:DTPicker:value() = STRING(PD_Value,"99/99/9999").
   END.
   ELSE DO:
      ASSIGN LL_Unknown = yes
             chCtrlFrame:DTPicker:value() = STRING(TODAY,"99/99/9999").
   END.
   DISPLAY LL_Unknown WITH FRAME Main-Dlg.
   APPLY "VALUE-CHANGED" TO LL_Unknown.
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.
IF NOT LL_NEXT THEN RETURN "ERROR".

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE control_load Main-Dlg _CONTROL-LOAD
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

OCXFile = SEARCH( "InpDate.wrx":U ).
IF OCXFile = ? THEN
  OCXFile = SEARCH(SUBSTRING(THIS-PROCEDURE:FILE-NAME, 1,
                     R-INDEX(THIS-PROCEDURE:FILE-NAME, ".":U), "CHARACTER":U) + "wrx":U).

IF OCXFile <> ? THEN
DO:
  ASSIGN
    chCtrlFrame = CtrlFrame:COM-HANDLE
    UIB_S = chCtrlFrame:LoadControls( OCXFile, "CtrlFrame":U)
  .
  RUN initialize-controls IN THIS-PROCEDURE NO-ERROR.
END.
ELSE MESSAGE "InpDate.wrx":U SKIP(1)
             "The binary control file could not be found. The controls cannot be loaded."
             VIEW-AS ALERT-BOX TITLE "Controls Not Loaded".

&ENDIF

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  RUN control_load.
  DISPLAY LL_Unknown cLabel LC_Assist cLabelFirstLine 
      WITH FRAME Main-Dlg.
  ENABLE LL_Unknown Btn_OK Btn_Cancel LC_Assist 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


