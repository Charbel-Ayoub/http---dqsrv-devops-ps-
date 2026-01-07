&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\InpChar.w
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


/* Local Variable Definitions ---                                       */

DEF VAR LC_OldValue AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR LI_Work AS INT NO-UNDO.

{insur\funds\placeorder.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-144 TORD_DATE TORD_Product TORD_prodstr ~
lc_proddes tord_acckey TORD_ACCCUR lc_curdes TORD_PIN lc_name Btn_OK ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS cLabelFirstLine TORD_DATE TORD_Product ~
TORD_prodstr lc_proddes tord_acckey TORD_ACCCUR lc_curdes TORD_PIN lc_name 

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
     LABEL "Create":L 
     SIZE 14 BY 1.14 TOOLTIP "OK"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE cLabelFirstLine AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 80.2 BY .62 NO-UNDO.

DEFINE VARIABLE lc_curdes AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN 
     SIZE 29.4 BY 1.1
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE lc_name AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 60.6 BY 1.1
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE lc_proddes AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN 
     SIZE 51.8 BY 1.1
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE TORD_ACCCUR AS CHARACTER FORMAT "X(2)":U 
     LABEL "Cur." 
     VIEW-AS FILL-IN 
     SIZE 6.6 BY 1.1 NO-UNDO.

DEFINE VARIABLE tord_acckey AS CHARACTER FORMAT "X(20)":U 
     LABEL "Account Key" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1.1 NO-UNDO.

DEFINE VARIABLE TORD_DATE AS DATE FORMAT "99/99/9999":U INITIAL ? 
     LABEL "Order Date" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.1 NO-UNDO.

DEFINE VARIABLE TORD_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.1 NO-UNDO.

DEFINE VARIABLE TORD_prodstr AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Seq." 
     VIEW-AS FILL-IN 
     SIZE 8 BY 1.1 NO-UNDO.

DEFINE VARIABLE TORD_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product Code" 
     VIEW-AS FILL-IN 
     SIZE 8.6 BY 1.1 NO-UNDO.

DEFINE RECTANGLE RECT-144
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 97.8 BY 6.14.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     cLabelFirstLine AT ROW 9.52 COL 3.6 NO-LABEL
     TORD_DATE AT ROW 1.48 COL 16.4 COLON-ALIGNED
     TORD_Product AT ROW 2.81 COL 16.4 COLON-ALIGNED
     TORD_prodstr AT ROW 2.81 COL 33.6 COLON-ALIGNED
     lc_proddes AT ROW 2.76 COL 43.6 COLON-ALIGNED NO-LABEL
     tord_acckey AT ROW 4.05 COL 16.4 COLON-ALIGNED
     TORD_ACCCUR AT ROW 4.05 COL 58.2 COLON-ALIGNED
     lc_curdes AT ROW 4.05 COL 66.2 COLON-ALIGNED NO-LABEL
     TORD_PIN AT ROW 5.52 COL 16.4 COLON-ALIGNED
     lc_name AT ROW 5.57 COL 34.8 COLON-ALIGNED NO-LABEL
     Btn_OK AT ROW 17.57 COL 83.8
     Btn_Cancel AT ROW 17.57 COL 66
     RECT-144 AT ROW 1.19 COL 1.2
     SPACE(0.79) SKIP(11.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Create New Order":L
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
ON END-ERROR OF FRAME Main-Dlg /* Create New Order */
DO:
   APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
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
  DISPLAY cLabelFirstLine TORD_DATE TORD_Product TORD_prodstr lc_proddes 
          tord_acckey TORD_ACCCUR lc_curdes TORD_PIN lc_name 
      WITH FRAME Main-Dlg.
  ENABLE RECT-144 TORD_DATE TORD_Product TORD_prodstr lc_proddes tord_acckey 
         TORD_ACCCUR lc_curdes TORD_PIN lc_name Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


