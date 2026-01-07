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

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME REPORT-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_Stations LL-WithOSPrm Btn_Print ~
Btn_Cancel RECT-23 
&Scoped-Define DISPLAYED-OBJECTS FL_Desc CB_Stations LL-WithOSPrm 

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

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE CB_Stations AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station No" 
     VIEW-AS COMBO-BOX INNER-LINES 12
     LIST-ITEMS "0001" 
     DROP-DOWN-LIST
     SIZE 13 BY 1 TOOLTIP "Select Cash Station"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FL_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 71.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.6 BY 3.48.

DEFINE VARIABLE LL-WithOSPrm AS LOGICAL INITIAL no 
     LABEL "With O~\S Premiums" 
     VIEW-AS TOGGLE-BOX
     SIZE 33.2 BY .81 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME REPORT-FRAME
     FL_Desc AT ROW 2.19 COL 31.6 NO-LABEL
     CB_Stations AT ROW 2.29 COL 14.2 COLON-ALIGNED
     LL-WithOSPrm AT ROW 3.76 COL 5.2
     Btn_Print AT ROW 5.24 COL 60.8 HELP
          "Generate Report"
     Btn_Cancel AT ROW 5.29 COL 90.8
     RECT-23 AT ROW 1.57 COL 1.4
     SPACE(1.59) SKIP(1.61)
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX REPORT-FRAME
   EXP-POSITION                                                         */
ASSIGN 
       FRAME REPORT-FRAME:SCROLLABLE       = FALSE
       FRAME REPORT-FRAME:ROW              = 10
       FRAME REPORT-FRAME:COLUMN           = 35
       FRAME REPORT-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN FL_Desc IN FRAME REPORT-FRAME
   NO-ENABLE ALIGN-L                                                    */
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


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print REPORT-FRAME
ON CHOOSE OF Btn_Print IN FRAME REPORT-FRAME /* Print */
DO:
   
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   ASSIGN Btn_Cancel:LABEL = "Stop".


   RUN acc\reports\r-unpaidSTATIONStat.p(LC_Station,LL-WithOSPrm:CHECKED).

   
   ASSIGN Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Stations
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Stations REPORT-FRAME
ON VALUE-CHANGED OF CB_Stations IN FRAME REPORT-FRAME /* Station No */
DO:
    ASSIGN LC_Work    = CB_Stations
           CB_Stations
           LC_Station = CB_Stations.

    IF LC_STATION = "All" THEN
        ASSIGN FL_Desc:SCREEN-VALUE = "All Stations"
               LC_Station           = "*".
    ELSE DO:
    FIND STATIONS WHERE STATIONS.Stno = LC_STATION NO-LOCK NO-ERROR.
        IF NOT AVAILABLE STATIONS THEN DO:
            MESSAGE "Station No. Not Found !" VIEW-AS ALERT-BOX ERROR.
           /* APPLY "help" TO SELF.*/
            RETURN NO-APPLY.
        END.
        ELSE DO:
            FIND USERS WHERE USERS.User_No = STATIONS.User_No NO-LOCK NO-ERROR.
            IF NOT AVAILABLE USERS THEN DO:
                /*MESSAGE "Users No. Not Found !" VIEW-AS ALERT-BOX ERROR.*/
                MESSAGE "You are not allowed to generate this report from the selected station number." VIEW-AS ALERT-BOX ERROR.
               /* APPLY "help" TO SELF.*/
                RETURN NO-APPLY.
            END.
            ELSE DO:
                ASSIGN FL_Desc:SCREEN-VALUE = USERS.User_Name.
            END.
        END. 
    END.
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

/*
ON CLOSE OF THIS-PROCEDURE
    RUN disable_UI.

PAUSE 0 BEFORE-HIDE.
*/

ASSIGN LC_Station = GC_Station.
       LC_Work    = " All".
   FOR EACH STATIONS WHERE STATIONS.CashStation = YES NO-LOCK:
       LC_Work = LC_Work + "," + STATIONS.Stno.
   END.
    ASSIGN LC_Work = SUBSTR(LC_Work,2)
          CB_Stations:LIST-ITEMS = LC_Work
          CB_Stations = LC_Station.
   ASSIGN LL_Done    = NO 
          LL_Stopped = NO.
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI REPORT-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI REPORT-FRAME  _DEFAULT-ENABLE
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
  DISPLAY FL_Desc CB_Stations LL-WithOSPrm 
      WITH FRAME REPORT-FRAME.
  ENABLE CB_Stations LL-WithOSPrm Btn_Print Btn_Cancel RECT-23 
      WITH FRAME REPORT-FRAME.
  VIEW FRAME REPORT-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-REPORT-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE generate REPORT-FRAME 
PROCEDURE generate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  /* RUN acc\reports\r-unpSTATION.p(LC_Station).*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

