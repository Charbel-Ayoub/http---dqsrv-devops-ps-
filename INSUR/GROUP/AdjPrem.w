&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: insur\group\AdjPrem.w
Description: Manual Premium Adjustment
     Author: Nabil J. Salloum
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PC_Cur        AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Assist     AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PL_FixedAdj   AS LOG  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_AdjPrem    AS DEC  NO-UNDO.
&ELSE
DEF VAR PC_Cur        AS CHAR NO-UNDO.
DEF VAR PC_Assist     AS CHAR NO-UNDO.
DEF VAR PL_FixedAdj   AS LOG  NO-UNDO.
DEF VAR PD_AdjPrem    AS DEC  NO-UNDO.
ASSIGN PC_Cur     = "USD"
       PC_Assist  = "Enter Premium Adjustment..."
       PL_FixedAdj = no
       PD_AdjPrem = 12.345.
&ENDIF

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GRPMBSI

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH GRPMBSI SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg GRPMBSI
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg GRPMBSI


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_AdjPrem LC_Assist Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_AdjPrem LL_FixedAdj LC_Assist 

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
     SIZE 75.6 BY 2.81
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_AdjPrem AS DECIMAL FORMAT "->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Premium Adjustment" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 91.8 BY 3.19.

DEFINE VARIABLE LL_FixedAdj AS LOGICAL INITIAL no 
     LABEL "Reccuring Adjustment" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      GRPMBSI SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LD_AdjPrem AT ROW 1.62 COL 66 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_FixedAdj AT ROW 3.38 COL 68
     LC_Assist AT ROW 4.67 COL 2.6 NO-LABEL
     Btn_OK AT ROW 4.67 COL 80.4
     Btn_Cancel AT ROW 6.33 COL 80.4
     RECT-1 AT ROW 1.24 COL 2.6
     SPACE(0.59) SKIP(3.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Manual Premium Adjustment":L.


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

/* SETTINGS FOR TOGGLE-BOX LL_FixedAdj IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.GRPMBSI"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Manual Premium Adjustment */
DO:
   ASSIGN LD_AdjPrem
          LL_FixedAdj
          PD_AdjPrem  = LD_AdjPrem
          PL_FixedAdj = LL_FixedAdj.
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


&Scoped-define SELF-NAME LD_AdjPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_AdjPrem Main-Dlg
ON LEAVE OF LD_AdjPrem IN FRAME Main-Dlg /* Premium Adjustment */
DO:
   ASSIGN {&SELF-NAME}.
   IF LD_AdjPrem = 0 THEN DO:
      ASSIGN LL_FixedAdj = no
             LL_FixedAdj:SCREEN-VALUE = "no"
             LL_FixedAdj:SENSITIVE = no.
   END.
   ELSE DO:
      LL_FixedAdj:SENSITIVE = yes.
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
   ASSIGN LC_Assist   = PC_Assist
          LD_AdjPrem  = PD_AdjPrem
          LL_FixedAdj = PL_FixedAdj.
   RUN enable_UI.
   RUN SetFrame.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    MESSAGE PD_AdjPrem SKIP PL_FixedAdj.
&ENDIF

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
  DISPLAY LD_AdjPrem LL_FixedAdj LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LD_AdjPrem LC_Assist Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Dlg 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN LD_AdjPrem:LABEL = "Premium Ajustment/" + PC_Cur.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


