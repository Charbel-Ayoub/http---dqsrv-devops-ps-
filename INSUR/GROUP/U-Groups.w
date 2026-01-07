&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
{incl\sysvar.i}

&SCOPED-DEFINE TABLE-NAME       GROUPS 

/* Parameters Definitions ---                                           */
DEF PARAMETER BUFFER {&TABLE-NAME} FOR {&TABLE-NAME}.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS ims.GROUPS.Grp_SerNo ims.GROUPS.PIN ~
ims.GROUPS.OldGroup ims.GROUPS.Group_ID ims.GROUPS.Grp_Offer ~
ims.GROUPS.Grp_Locked ims.GROUPS.GroupSeq ims.GROUPS.Rec_type ~
ims.GROUPS.Perfect ims.GROUPS.Group_Type ims.GROUPS.R_Inception ~
ims.GROUPS.R_Expiry ims.GROUPS.Nxt_Bordereau ims.GROUPS.BordSerial ~
ims.GROUPS.LockedBy ims.GROUPS.Grp_Status 
&Scoped-define ENABLED-TABLES ims.GROUPS
&Scoped-define FIRST-ENABLED-TABLE ims.GROUPS
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel IMAGE-1 
&Scoped-Define DISPLAYED-FIELDS ims.GROUPS.Grp_SerNo ims.GROUPS.PIN ~
ims.GROUPS.OldGroup ims.GROUPS.Group_ID ims.GROUPS.Grp_Offer ~
ims.GROUPS.Grp_Locked ims.GROUPS.GroupSeq ims.GROUPS.Rec_type ~
ims.GROUPS.Perfect ims.GROUPS.Group_Type ims.GROUPS.R_Inception ~
ims.GROUPS.R_Expiry ims.GROUPS.Nxt_Bordereau ims.GROUPS.BordSerial ~
ims.GROUPS.LockedBy ims.GROUPS.Grp_Status 
&Scoped-define DISPLAYED-TABLES ims.GROUPS
&Scoped-define FIRST-DISPLAYED-TABLE ims.GROUPS


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 ims.GROUPS.PIN ims.GROUPS.OldGroup ~
ims.GROUPS.Group_ID ims.GROUPS.Grp_Offer ims.GROUPS.Grp_Locked ~
ims.GROUPS.GroupSeq ims.GROUPS.Rec_type ims.GROUPS.Perfect ~
ims.GROUPS.Group_Type ims.GROUPS.R_Inception ims.GROUPS.R_Expiry ~
ims.GROUPS.Nxt_Bordereau ims.GROUPS.BordSerial ims.GROUPS.LockedBy ~
ims.GROUPS.Grp_Status 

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

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 31.4 BY 6.91.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     ims.GROUPS.Grp_SerNo AT ROW 1.24 COL 8.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18 BY 1
     ims.GROUPS.PIN AT ROW 1.24 COL 43.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1
     ims.GROUPS.OldGroup AT ROW 1.57 COL 90 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 9.2 BY 1
     ims.GROUPS.Group_ID AT ROW 2.33 COL 8.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 28.2 BY 1
     ims.GROUPS.Grp_Offer AT ROW 2.62 COL 61
          VIEW-AS TOGGLE-BOX
          SIZE 9.6 BY .81
     ims.GROUPS.Grp_Locked AT ROW 2.67 COL 90 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 9.2 BY 1
     ims.GROUPS.GroupSeq AT ROW 3.38 COL 8.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1
     ims.GROUPS.Rec_type AT ROW 3.43 COL 27 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Offer", "0":U,
"Current", "1":U,
"History", "2":U
          SIZE 11.8 BY 2.43
     ims.GROUPS.Perfect AT ROW 3.52 COL 61
          VIEW-AS TOGGLE-BOX
          SIZE 18.2 BY .81
     ims.GROUPS.Group_Type AT ROW 4.38 COL 89 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Perfect Group", "P":U,
"Debtor Policy", "D":U
          SIZE 18.2 BY 1.62
     ims.GROUPS.R_Inception AT ROW 6.33 COL 43.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1
     ims.GROUPS.R_Expiry AT ROW 7.43 COL 43.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1
     ims.GROUPS.Nxt_Bordereau AT ROW 8.57 COL 43.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 16 BY 1
     ims.GROUPS.BordSerial AT ROW 8.57 COL 93.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.4 BY 1
     ims.GROUPS.LockedBy AT ROW 10.1 COL 44 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.4 BY 1
     ims.GROUPS.Grp_Status AT ROW 13 COL 54 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1
     Btn_OK AT ROW 15.14 COL 95
     Btn_Cancel AT ROW 16.38 COL 95
     IMAGE-1 AT ROW 11.48 COL 1
     SPACE(79.39) SKIP(0.00)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Developer GROUPS Edit..."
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
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN ims.GROUPS.BordSerial IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.GroupSeq IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.Group_ID IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET ims.GROUPS.Group_Type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.Grp_Locked IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX ims.GROUPS.Grp_Offer IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.Grp_Status IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.LockedBy IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.Nxt_Bordereau IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.OldGroup IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX ims.GROUPS.Perfect IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.PIN IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET ims.GROUPS.Rec_type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.R_Expiry IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ims.GROUPS.R_Inception IN FRAME Dialog-Frame
   2                                                                    */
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
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Developer GROUPS Edit... */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
   FIND CURRENT {&TABLE-NAME} EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE {&TABLE-NAME} THEN DO:
      ASSIGN {&LIST-2}.
      FIND CURRENT {&TABLE-NAME} NO-LOCK NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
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
  IF AVAILABLE ims.GROUPS THEN 
    DISPLAY ims.GROUPS.Grp_SerNo ims.GROUPS.PIN ims.GROUPS.OldGroup 
          ims.GROUPS.Group_ID ims.GROUPS.Grp_Offer ims.GROUPS.Grp_Locked 
          ims.GROUPS.GroupSeq ims.GROUPS.Rec_type ims.GROUPS.Perfect 
          ims.GROUPS.Group_Type ims.GROUPS.R_Inception ims.GROUPS.R_Expiry 
          ims.GROUPS.Nxt_Bordereau ims.GROUPS.BordSerial ims.GROUPS.LockedBy 
          ims.GROUPS.Grp_Status 
      WITH FRAME Dialog-Frame.
  ENABLE ims.GROUPS.Grp_SerNo ims.GROUPS.PIN ims.GROUPS.OldGroup 
         ims.GROUPS.Group_ID ims.GROUPS.Grp_Offer ims.GROUPS.Grp_Locked 
         ims.GROUPS.GroupSeq ims.GROUPS.Rec_type ims.GROUPS.Perfect 
         ims.GROUPS.Group_Type ims.GROUPS.R_Inception ims.GROUPS.R_Expiry 
         ims.GROUPS.Nxt_Bordereau ims.GROUPS.BordSerial ims.GROUPS.LockedBy 
         ims.GROUPS.Grp_Status Btn_OK Btn_Cancel IMAGE-1 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

