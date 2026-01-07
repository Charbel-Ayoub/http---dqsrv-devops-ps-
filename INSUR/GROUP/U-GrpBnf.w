&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
{incl\sysvar.i}

&SCOPED-DEFINE TABLE-NAME       GRPBNF 

/* Parameters Definitions ---                                           */
DEF PARAMETER BUFFER {&TABLE-NAME} FOR {&TABLE-NAME}.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GRPBNF.Product GRPBNF.Policy_No ~
GRPBNF.Pol_SerNo GRPBNF.Class_Code GRPBNF.Path_Seq GRPBNF.SRIAcceptance ~
GRPBNF.Com_Loading GRPBNF.Agt_Com GRPBNF.LoadingType GRPBNF.Intro_Com ~
GRPBNF.MedBnfTables 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Product ~{&FP2}Product ~{&FP3}~
 ~{&FP1}Policy_No ~{&FP2}Policy_No ~{&FP3}~
 ~{&FP1}Pol_SerNo ~{&FP2}Pol_SerNo ~{&FP3}~
 ~{&FP1}Class_Code ~{&FP2}Class_Code ~{&FP3}~
 ~{&FP1}Path_Seq ~{&FP2}Path_Seq ~{&FP3}~
 ~{&FP1}Com_Loading ~{&FP2}Com_Loading ~{&FP3}~
 ~{&FP1}Agt_Com ~{&FP2}Agt_Com ~{&FP3}~
 ~{&FP1}Intro_Com ~{&FP2}Intro_Com ~{&FP3}
&Scoped-define ENABLED-TABLES GRPBNF
&Scoped-define FIRST-ENABLED-TABLE GRPBNF
&Scoped-Define ENABLED-OBJECTS IMAGE-1 Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS GRPBNF.Grp_Serial GRPBNF.Product ~
GRPBNF.Policy_No GRPBNF.Pol_SerNo GRPBNF.Class_Code GRPBNF.Path_Seq ~
GRPBNF.SRIAcceptance GRPBNF.Com_Loading GRPBNF.Agt_Com GRPBNF.LoadingType ~
GRPBNF.Intro_Com GRPBNF.MedBnfTables 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 GRPBNF.Policy_No GRPBNF.Pol_SerNo GRPBNF.Path_Seq ~
GRPBNF.SRIAcceptance GRPBNF.Com_Loading GRPBNF.Agt_Com GRPBNF.LoadingType ~
GRPBNF.Intro_Com GRPBNF.MedBnfTables 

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
     GRPBNF.Grp_Serial AT ROW 1.1 COL 11 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16.6 BY 1
     GRPBNF.Product AT ROW 2.24 COL 11 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Policy no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1
          FGCOLOR 0 
     GRPBNF.Policy_No AT ROW 2.24 COL 23.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 17.6 BY 1
     GRPBNF.Pol_SerNo AT ROW 2.24 COL 52.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Policy s/n"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17.4 BY 1
     GRPBNF.Class_Code AT ROW 3.38 COL 11 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1
     GRPBNF.Path_Seq AT ROW 3.38 COL 21 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.2 BY 1
     GRPBNF.SRIAcceptance AT ROW 4.81 COL 86
          VIEW-AS TOGGLE-BOX
          SIZE 24.2 BY .81
     GRPBNF.Com_Loading AT ROW 4.91 COL 52.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Commission Loading"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.8 BY 1
     GRPBNF.Agt_Com AT ROW 6.05 COL 52.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Agent Commission"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.8 BY 1
     GRPBNF.LoadingType AT ROW 6.05 COL 86 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Standard", "",
"Age Related", "A":U
          SIZE 16.8 BY 2.19
     GRPBNF.Intro_Com AT ROW 7.33 COL 52.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Introducer Commission"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.8 BY 1
     GRPBNF.MedBnfTables AT ROW 8.52 COL 54.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 55.2 BY 2.57 TOOLTIP "MedBnfTables"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Btn_OK AT ROW 15.14 COL 95
     Btn_Cancel AT ROW 16.38 COL 95
     IMAGE-1 AT ROW 11.48 COL 1
     SPACE(79.39) SKIP(0.00)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Developer GRPBNF Edit..."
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
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN GRPBNF.Agt_Com IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GRPBNF.Com_Loading IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GRPBNF.Grp_Serial IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GRPBNF.Intro_Com IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET GRPBNF.LoadingType IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR EDITOR GRPBNF.MedBnfTables IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN GRPBNF.Path_Seq IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GRPBNF.Policy_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN GRPBNF.Pol_SerNo IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GRPBNF.Product IN FRAME Dialog-Frame
   EXP-LABEL                                                            */
/* SETTINGS FOR TOGGLE-BOX GRPBNF.SRIAcceptance IN FRAME Dialog-Frame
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
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Developer GRPBNF Edit... */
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
  IF AVAILABLE GRPBNF THEN 
    DISPLAY GRPBNF.Grp_Serial GRPBNF.Product GRPBNF.Policy_No GRPBNF.Pol_SerNo 
          GRPBNF.Class_Code GRPBNF.Path_Seq GRPBNF.SRIAcceptance 
          GRPBNF.Com_Loading GRPBNF.Agt_Com GRPBNF.LoadingType GRPBNF.Intro_Com 
          GRPBNF.MedBnfTables 
      WITH FRAME Dialog-Frame.
  ENABLE IMAGE-1 GRPBNF.Product GRPBNF.Policy_No GRPBNF.Pol_SerNo 
         GRPBNF.Class_Code GRPBNF.Path_Seq GRPBNF.SRIAcceptance 
         GRPBNF.Com_Loading GRPBNF.Agt_Com GRPBNF.LoadingType GRPBNF.Intro_Com 
         GRPBNF.MedBnfTables Btn_OK Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


