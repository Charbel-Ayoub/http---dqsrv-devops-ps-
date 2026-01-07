&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\InpRadio.w
Description: Input String from COMBO-BOX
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
/*DEF INPUT        PARAMETER PC_Format AS CHAR NO-UNDO.*/
DEF INPUT        PARAMETER PC_Assist AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_Value  AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PL_Cancel AS LOG  NO-UNDO.
&ELSE
DEF VAR PC_Label  AS CHAR NO-UNDO.
DEF VAR PC_Title  AS CHAR NO-UNDO.
/*DEF VAR PC_Format AS CHAR NO-UNDO.*/
DEF VAR PC_Assist AS CHAR NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
ASSIGN PC_Label  = "4"
       PC_Title  = "Select Option..."
       /*PC_Format = "Changed his mind,Better Price,|1,2"*/
       PC_Assist = "User Assistance Message," + chr(10) + "Second line..."
       PC_Value  = "2".
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_OldValue  AS CHAR NO-UNDO.
DEF VAR LC_Codes     AS CHAR NO-UNDO.
DEF VAR LI_Pos       AS INT  NO-UNDO.
DEF VAR LL_Work      AS LOG  NO-UNDO.
DEF VAR LC_Work      AS CHAR NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_Life LD_NLife Btn_Cancel Btn_OK LC_Assist 
&Scoped-Define DISPLAYED-OBJECTS LD_Life LD_NLife LC_Assist 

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
     SIZE 47.6 BY 3.19
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Life AS DECIMAL FORMAT ">>9.99%":U INITIAL 0 
     LABEL "Life Perc. %" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1.1 NO-UNDO.

DEFINE VARIABLE LD_NLife AS DECIMAL FORMAT ">>9.99%":U INITIAL 0 
     LABEL "Non Life Perc. %" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1.1 NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 30.8 BY 7.1.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.6 BY 3.19.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LD_Life AT ROW 5.33 COL 65 COLON-ALIGNED
     LD_NLife AT ROW 6.71 COL 65 COLON-ALIGNED
     Btn_Cancel AT ROW 8.43 COL 46.8
     Btn_OK AT ROW 8.43 COL 64.6
     LC_Assist AT ROW 1.33 COL 32.8 NO-LABEL
     IMAGE-1 AT ROW 1.33 COL 1.8
     RECT-1 AT ROW 4.95 COL 32.8
     SPACE(1.39) SKIP(1.71)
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
  ASSIGN PC_Value  = ""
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
  IF  LD_Life + LD_Nlife <> 100 THEN  DO:
      MESSAGE "Total Should be 100%" VIEW-AS ALERT-BOX ERROR .
      RETURN NO-APPLY .
  END.
  PC_Value = "L-" + STRING (LD_Life)  + "|" + "N-" + STRING (LD_NLife) .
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


&Scoped-define SELF-NAME LD_Life
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Life Main-Dlg
ON LEAVE OF LD_Life IN FRAME Main-Dlg /* Life Perc. % */
DO:
  ASSIGN {&self-name} .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_NLife
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_NLife Main-Dlg
ON LEAVE OF LD_NLife IN FRAME Main-Dlg /* Non Life Perc. % */
DO:
  ASSIGN {&self-name} .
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
          LC_Assist            = PC_Assist .
          LD_Life              = IF PC_Value <> "" THEN DEC (ENTRY (2,ENTRY (1,PC_Value,"|"),"-")) ELSE 0 NO-ERROR .
          LD_NLife             = IF PC_Value <> "" THEN DEC (ENTRY (2,ENTRY (2,PC_Value,"|"),"-")) ELSE 0 NO-ERROR .
          /*LC_Work  = ENTRY(1,PC_Format,"|")
          LC_Codes = ENTRY(2,PC_Format,"|")
          LL_Work  = LC_Value:REPLACE(ENTRY(1,LC_Work), ENTRY(1,LC_Codes), "Item 1")
          LL_Work  = LC_Value:REPLACE(ENTRY(2,LC_Work), ENTRY(2,LC_Codes), "Item 2").
   IF NUM-ENTRIES(LC_Codes) > 2 THEN DO:
      DO i = 3 TO NUM-ENTRIES(LC_Codes):
         LL_Work = LC_Value:ADD-LAST(ENTRY(i,LC_Work), ENTRY(i,LC_Codes)).
      END.
   END.
   ASSIGN i = MAXIMUM(1,LOOKUP(PC_Value, LC_Codes))
          LC_Value = ENTRY(i,LC_Codes).
          LC_Value:FONT = INTEGER(PC_Label).*/
   RUN enable_UI.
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
  DISPLAY LD_Life LD_NLife LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LD_Life LD_NLife Btn_Cancel Btn_OK LC_Assist 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

