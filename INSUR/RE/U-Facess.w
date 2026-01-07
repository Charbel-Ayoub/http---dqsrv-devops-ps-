&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-FACESS NO-UNDO LIKE ims.FACESS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: 
  Description: 
------------------------------------------------------------------------*/
{incl\sysvar.i}
/* Parameters Definitions ---                                           */
DEF INPUT PARAMETER LR_RECID   AS RECID  NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LL_Cancel AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS FACESS.C_Inception FACESS.C_Expiry ~
FACESS.CededPct FACESS.CededPrem FACESS.FxdStp FACESS.OrgCededPrem 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}C_Inception ~{&FP2}C_Inception ~{&FP3}~
 ~{&FP1}C_Expiry ~{&FP2}C_Expiry ~{&FP3}~
 ~{&FP1}CededPct ~{&FP2}CededPct ~{&FP3}~
 ~{&FP1}CededPrem ~{&FP2}CededPrem ~{&FP3}~
 ~{&FP1}FxdStp ~{&FP2}FxdStp ~{&FP3}~
 ~{&FP1}OrgCededPrem ~{&FP2}OrgCededPrem ~{&FP3}
&Scoped-define ENABLED-TABLES FACESS
&Scoped-define FIRST-ENABLED-TABLE FACESS
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS FACESS.Pol_SerNo FACESS.CSerNo FACESS.CSign ~
FACESS.PIN FACESS.C_Inception FACESS.C_Expiry FACESS.CededPct ~
FACESS.CededPrem FACESS.FxdStp FACESS.OrgCededPrem 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 FACESS.C_Inception FACESS.C_Expiry FACESS.CededPct ~
FACESS.CededPrem FACESS.FxdStp FACESS.OrgCededPrem 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "OK" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     FACESS.Pol_SerNo AT ROW 1.24 COL 27 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17.4 BY 1
     FACESS.CSerNo AT ROW 2.24 COL 27 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
     FACESS.CSign AT ROW 3.24 COL 27 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
     FACESS.PIN AT ROW 4.24 COL 27 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
     FACESS.C_Inception AT ROW 5.24 COL 27 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1
     FACESS.C_Expiry AT ROW 6.24 COL 27 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1
     FACESS.CededPct AT ROW 7.24 COL 27 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1
     FACESS.CededPrem AT ROW 8.24 COL 27 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 28 BY 1
     FACESS.FxdStp AT ROW 9.24 COL 27 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1
     FACESS.OrgCededPrem AT ROW 10.24 COL 27 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 28 BY 1
     Btn_OK AT ROW 17.43 COL 127
     Btn_Cancel AT ROW 18.86 COL 127
     SPACE(1.59) SKIP(0.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Update Facultative Cession"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-FACESS T "?" NO-UNDO ims FACESS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN FACESS.CededPct IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN FACESS.CededPrem IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN FACESS.CSerNo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.CSign IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.C_Expiry IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN FACESS.C_Inception IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN FACESS.FxdStp IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN FACESS.OrgCededPrem IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN FACESS.PIN IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.Pol_SerNo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Update Facultative Cession */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   LL_Cancel = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
   ASSIGN {&LIST-2}
          LL_Cancel = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
IF NOT GL_DEVELOP THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   FIND FACESS WHERE RECID(FACESS) = LR_RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF NOT AVAILABLE FACESS THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   FIND POLCOM WHERE POLCOM.Pol_SerNo = FACESS.Pol_SerNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE POLCOM THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   FIND CURRENCY OF POLCOM NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CURRENCY THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   CREATE T-FACESS.
   BUFFER-COPY   FACESS
            TO T-FACESS.
   ASSIGN LL_Cancel = yes.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
   IF LL_Cancel THEN DO:
      BUFFER-COPY T-FACESS
               TO   FACESS.
   END.
   FIND FACESS WHERE RECID(FACESS) = LR_RECID NO-LOCK NO-ERROR.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  IF AVAILABLE FACESS THEN 
    DISPLAY FACESS.Pol_SerNo FACESS.CSerNo FACESS.CSign FACESS.PIN 
          FACESS.C_Inception FACESS.C_Expiry FACESS.CededPct FACESS.CededPrem 
          FACESS.FxdStp FACESS.OrgCededPrem 
      WITH FRAME Dialog-Frame.
  ENABLE FACESS.C_Inception FACESS.C_Expiry FACESS.CededPct FACESS.CededPrem 
         FACESS.FxdStp FACESS.OrgCededPrem Btn_OK Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


