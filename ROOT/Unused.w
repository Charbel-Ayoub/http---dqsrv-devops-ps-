&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: root\Unused.w
  Description: Show Unused Record
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER ENTITY-RECID AS RECID         NO-UNDO.
&ELSE
DEF VAR ENTITY-RECID AS RECID        NO-UNDO.
FIND FIRST UNUSED NO-LOCK NO-ERROR.
FIND PERSONS WHERE PERSONS.PIN = UNUSED.PIN NO-LOCK NO-ERROR.
IF AVAILABLE PERSONS THEN ENTITY-RECID = RECID(PERSONS).
                     ELSE ENTITY-RECID = ?.
&ENDIF

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME UNUSED-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES UNUSED

/* Definitions for BROWSE UNUSED-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-UNUSED-BRW UNUSED.OLD_PIN UNUSED.FULLNAME ~
UNUSED.RELATED_TO UNUSED.CNSS_NO 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNUSED-BRW 
&Scoped-define QUERY-STRING-UNUSED-BRW FOR EACH UNUSED ~
      WHERE UNUSED.PIN = PERSONS.PIN NO-LOCK
&Scoped-define OPEN-QUERY-UNUSED-BRW OPEN QUERY UNUSED-BRW FOR EACH UNUSED ~
      WHERE UNUSED.PIN = PERSONS.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNUSED-BRW UNUSED
&Scoped-define FIRST-TABLE-IN-QUERY-UNUSED-BRW UNUSED


/* Definitions for DIALOG-BOX Dialog-Frame                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS UNUSED-BRW Btn_OK 
&Scoped-Define DISPLAYED-FIELDS PERSONS.PIN UNUSED.OLD_PIN UNUSED.FULLNAME ~
UNUSED.BROKER UNUSED.PROFESSION UNUSED.PHOLDER UNUSED.RELATED_TO ~
UNUSED.SUB_GROUP UNUSED.CNSS_NO UNUSED.CNSS_INCLUDE UNUSED.CLASS ~
UNUSED.MATERNITY UNUSED.EXCLUSION 
&Scoped-define DISPLAYED-TABLES PERSONS UNUSED
&Scoped-define FIRST-DISPLAYED-TABLE PERSONS
&Scoped-define SECOND-DISPLAYED-TABLE UNUSED
&Scoped-Define DISPLAYED-OBJECTS LC_FullName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 UNUSED.OLD_PIN UNUSED.FULLNAME UNUSED.BROKER ~
UNUSED.PROFESSION UNUSED.PHOLDER UNUSED.RELATED_TO UNUSED.SUB_GROUP ~
UNUSED.CNSS_NO UNUSED.CNSS_INCLUDE UNUSED.CLASS UNUSED.MATERNITY ~
UNUSED.EXCLUSION 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "Done" 
     SIZE 12.8 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_FullName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 85.2 BY 1.05 TOOLTIP "Full Name Currently on File"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 86.6 BY 5.48 TOOLTIP "Medical Data that was Embedded in Old System Record".

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY UNUSED-BRW FOR 
      UNUSED SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE UNUSED-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNUSED-BRW Dialog-Frame _STRUCTURED
  QUERY UNUSED-BRW DISPLAY
      UNUSED.OLD_PIN COLUMN-LABEL "Old Number" FORMAT "999999999":U
            COLUMN-FGCOLOR 4
      UNUSED.FULLNAME COLUMN-LABEL "Full Name as Imported" FORMAT "X(55)":U
            COLUMN-FONT 4
      UNUSED.RELATED_TO COLUMN-LABEL "Related to" FORMAT "X(9)":U
      UNUSED.CNSS_NO COLUMN-LABEL "CNSS No" FORMAT "X(13)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 99.8 BY 4.48
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Old System Related Records".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     PERSONS.PIN AT ROW 1.33 COL 10.6 COLON-ALIGNED
          LABEL "IMS.2 PIN" FORMAT ">>>>>>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Current PIN"
          BGCOLOR 7 FGCOLOR 11 
     LC_FullName AT ROW 1.33 COL 25 COLON-ALIGNED NO-LABEL
     UNUSED-BRW AT ROW 2.62 COL 12.4
     UNUSED.OLD_PIN AT ROW 7.48 COL 10.6 COLON-ALIGNED
          LABEL "Old No" FORMAT "999999999"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Person# in Old System"
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.FULLNAME AT ROW 7.48 COL 25.8 COLON-ALIGNED NO-LABEL FORMAT "X(51)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 84.6 BY 1.05 TOOLTIP "Full Name as brought from Old System"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     UNUSED.BROKER AT ROW 8.62 COL 25.8 COLON-ALIGNED
          LABEL "Broker" FORMAT "X(3)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.PROFESSION AT ROW 8.62 COL 83.8 COLON-ALIGNED
          LABEL "Profession" FORMAT "X(6)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.PHOLDER AT ROW 9.81 COL 25.8 COLON-ALIGNED
          LABEL "Policy Holder" FORMAT "X(50)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 70 BY 1.1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     UNUSED.RELATED_TO AT ROW 11.1 COL 25.8 COLON-ALIGNED
          LABEL "Related to" FORMAT "X(9)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.SUB_GROUP AT ROW 11.1 COL 70.4 COLON-ALIGNED
          LABEL "Sub-Group" FORMAT "X(8)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 25.4 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.CNSS_NO AT ROW 12.71 COL 25.8 COLON-ALIGNED
          LABEL "CNSS No" FORMAT "X(13)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 25 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.CNSS_INCLUDE AT ROW 12.71 COL 70.4 COLON-ALIGNED
          LABEL "CNSS Include" FORMAT "X(13)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 25.4 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.CLASS AT ROW 13.95 COL 25.8 COLON-ALIGNED
          LABEL "Class" FORMAT "X(1)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.MATERNITY AT ROW 15.24 COL 25.8 COLON-ALIGNED
          LABEL "Maternity" FORMAT "X(8)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 25 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     UNUSED.EXCLUSION AT ROW 16.48 COL 26 COLON-ALIGNED
          LABEL "Exclusions" FORMAT "X(53)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 70 BY 1.1
          BGCOLOR 7 FGCOLOR 14 FONT 4
     Btn_OK AT ROW 16.76 COL 99.6
     RECT-16 AT ROW 12.43 COL 12.4
     SPACE(14.39) SKIP(0.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Person's Data Brought from Old System"
         DEFAULT-BUTTON Btn_OK.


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
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB UNUSED-BRW LC_FullName Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN UNUSED.BROKER IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNUSED.CLASS IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNUSED.CNSS_INCLUDE IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNUSED.CNSS_NO IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNUSED.EXCLUSION IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNUSED.FULLNAME IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN LC_FullName IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNUSED.MATERNITY IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNUSED.OLD_PIN IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNUSED.PHOLDER IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN PERSONS.PIN IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN UNUSED.PROFESSION IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNUSED.RELATED_TO IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN UNUSED.SUB_GROUP IN FRAME Dialog-Frame
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNUSED-BRW
/* Query rebuild information for BROWSE UNUSED-BRW
     _TblList          = "ims.UNUSED"
     _Where[1]         = "UNUSED.PIN = PERSONS.PIN"
     _FldNameList[1]   > ims.UNUSED.OLD_PIN
"UNUSED.OLD_PIN" "Old Number" ? "integer" ? 4 ? ? ? ? no "" no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.UNUSED.FULLNAME
"UNUSED.FULLNAME" "Full Name as Imported" "X(55)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.UNUSED.RELATED_TO
"UNUSED.RELATED_TO" "Related to" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.UNUSED.CNSS_NO
"UNUSED.CNSS_NO" "CNSS No" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE UNUSED-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Person's Data Brought from Old System */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNUSED-BRW
&Scoped-define SELF-NAME UNUSED-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNUSED-BRW Dialog-Frame
ON ENTRY OF UNUSED-BRW IN FRAME Dialog-Frame
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
  {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNUSED-BRW Dialog-Frame
ON VALUE-CHANGED OF UNUSED-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE UNUSED THEN
      DISPLAY {&LIST-1} WITH FRAME Dialog-Frame.
   ELSE 
      HIDE {&LIST-1}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
FIND PERSONS WHERE RECID(PERSONS) = ENTITY-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN LC_FullName = {incl\FullName.i}.
   RUN enable_UI.
   OPEN QUERY UNUSED-BRW
          FOR EACH UNUSED WHERE UNUSED.PIN = PERSONS.PIN NO-LOCK.
   APPLY "ENTRY" TO UNUSED-BRW.
   WAIT-FOR CHOOSE OF Btn_OK IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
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
  DISPLAY LC_FullName 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.PIN 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE UNUSED THEN 
    DISPLAY UNUSED.OLD_PIN UNUSED.FULLNAME UNUSED.BROKER UNUSED.PROFESSION 
          UNUSED.PHOLDER UNUSED.RELATED_TO UNUSED.SUB_GROUP UNUSED.CNSS_NO 
          UNUSED.CNSS_INCLUDE UNUSED.CLASS UNUSED.MATERNITY UNUSED.EXCLUSION 
      WITH FRAME Dialog-Frame.
  ENABLE UNUSED-BRW Btn_OK 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

