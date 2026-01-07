&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME REPORT-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS REPORT-FRAME 
/*------------------------------------------------------------------------
         File: insur\reports\arope\P-Rceipt.w
  Description: Print Premium Receipts
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}

DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LL_Done         AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.

DEF VAR LC_Station      AS CHAR NO-UNDO.
DEF VAR LC_WORK         AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME REPORT-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-23 Btn_Cancel CB_Stations 
&Scoped-Define DISPLAYED-OBJECTS CB_Stations 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Close" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CB_Stations AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station No" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "0001" 
     SIZE 9.8 BY 1 TOOLTIP "Select Cash Station"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37 BY 2.38.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME REPORT-FRAME
     Btn_Cancel AT ROW 2.05 COL 48
     CB_Stations AT ROW 2.24 COL 20 COLON-ALIGNED
     RECT-23 AT ROW 1.57 COL 5.2
     SPACE(28.19) SKIP(0.85)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Printing Outstanding Down Paymnents"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX REPORT-FRAME
   EXP-POSITION                                                         */
ASSIGN 
       FRAME REPORT-FRAME:SCROLLABLE       = FALSE
       FRAME REPORT-FRAME:ROW              = 10
       FRAME REPORT-FRAME:COLUMN           = 35
       FRAME REPORT-FRAME:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME REPORT-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REPORT-FRAME REPORT-FRAME
ON WINDOW-CLOSE OF FRAME REPORT-FRAME /* Printing Outstanding Down Paymnents */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel REPORT-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME REPORT-FRAME /* Close */
DO:
  /* IF NOT LL_Done THEN DO:
      LL_Work = no.
      MESSAGE "Sure you want to Stop Printing?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      LL_Stopped = yes.
   END.*/
   
   APPLY "CLOSE" TO THIS-PROCEDURE.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Stations
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Stations REPORT-FRAME
ON VALUE-CHANGED OF CB_Stations IN FRAME REPORT-FRAME /* Station No */
DO:
   ASSIGN LC_Work = CB_Stations
          CB_Stations.
   /*IF LC_Work = CB_Stations THEN RETURN.*/
   ASSIGN LC_Station = CB_Stations.
   RUN acc\reports\r-unpaidSTATION.p(LC_Station).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK REPORT-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */


ON CLOSE OF THIS-PROCEDURE
    RUN disable_UI.

PAUSE 0 BEFORE-HIDE.

ASSIGN LC_Station = GC_Station.
          LC_Work    = "".
   FOR EACH STATIONS WHERE STATIONS.CashStation = yes NO-LOCK:
       LC_Work = LC_Work + "," + STATIONS.Stno.
   END.
   ASSIGN LC_Work = SUBSTR(LC_Work,2)
          CB_Stations:LIST-ITEMS = LC_Work
          CB_Stations = LC_Station.
   ASSIGN LL_Done    = no
          LL_Stopped = no.


MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.   
END.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI REPORT-FRAME _DEFAULT-DISABLE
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
  HIDE FRAME REPORT-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI REPORT-FRAME _DEFAULT-ENABLE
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
  DISPLAY CB_Stations 
      WITH FRAME REPORT-FRAME.
  ENABLE RECT-23 Btn_Cancel CB_Stations 
      WITH FRAME REPORT-FRAME.
  VIEW FRAME REPORT-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-REPORT-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


