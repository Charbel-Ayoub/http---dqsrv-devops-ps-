&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
  Description: Add Articles
  Author: Cosete
  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR LC_Action  AS CHAR /* INIT "CH" */  NO-UNDO.
    DEF VAR LI_Article AS INT  /*INIT 123*/   NO-UNDO.
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER LC_Action   AS CHAR.
    DEF INPUT  PARAMETER LI_Article  AS INT.
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_RETVAL  AS CHAR  NO-UNDO.
DEF VAR LI_ARTNO   AS INT   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES DEPArticle

/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define FIELDS-IN-QUERY-Dialog-Frame DEPArticle.Type_Mnemo ~
DEPArticle.Art_Desc DEPArticle.Notes DEPArticle.Sup_Refer DEPArticle.Model 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Dialog-Frame DEPArticle.Type_Mnemo ~
DEPArticle.Art_Desc DEPArticle.Notes DEPArticle.Sup_Refer DEPArticle.Model 
&Scoped-define ENABLED-TABLES-IN-QUERY-Dialog-Frame DEPArticle
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Dialog-Frame DEPArticle

&Scoped-define FIELD-PAIRS-IN-QUERY-Dialog-Frame~
 ~{&FP1}Type_Mnemo ~{&FP2}Type_Mnemo ~{&FP3}~
 ~{&FP1}Art_Desc ~{&FP2}Art_Desc ~{&FP3}~
 ~{&FP1}Notes ~{&FP2}Notes ~{&FP3}~
 ~{&FP1}Sup_Refer ~{&FP2}Sup_Refer ~{&FP3}~
 ~{&FP1}Model ~{&FP2}Model ~{&FP3}
&Scoped-define OPEN-QUERY-Dialog-Frame OPEN QUERY Dialog-Frame FOR EACH DEPArticle SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Dialog-Frame DEPArticle
&Scoped-define FIRST-TABLE-IN-QUERY-Dialog-Frame DEPArticle


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS DEPArticle.Type_Mnemo DEPArticle.Art_Desc ~
DEPArticle.Notes DEPArticle.Sup_Refer DEPArticle.Model 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Type_Mnemo ~{&FP2}Type_Mnemo ~{&FP3}~
 ~{&FP1}Art_Desc ~{&FP2}Art_Desc ~{&FP3}~
 ~{&FP1}Notes ~{&FP2}Notes ~{&FP3}~
 ~{&FP1}Sup_Refer ~{&FP2}Sup_Refer ~{&FP3}~
 ~{&FP1}Model ~{&FP2}Model ~{&FP3}
&Scoped-define ENABLED-TABLES DEPArticle
&Scoped-define FIRST-ENABLED-TABLE DEPArticle
&Scoped-Define ENABLED-OBJECTS RECT-160 RECT-153 LC_Class RECT-161 RECT-154 ~
B_Help Btn_Save Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS DEPArticle.Type_Mnemo DEPArticle.Art_Desc ~
DEPArticle.Notes DEPArticle.Sup_Refer DEPArticle.Model 
&Scoped-Define DISPLAYED-OBJECTS LC_Artno LC_Class LC_ClassDes LC_TypDes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 DEPArticle.Type_Mnemo DEPArticle.Art_Desc ~
DEPArticle.Notes DEPArticle.Sup_Refer DEPArticle.Model 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     IMAGE-UP FILE "P:/ims28/icons\cancel-u":U
     IMAGE-DOWN FILE "P:/ims28/icons\cancel-d":U
     LABEL "Cancel" 
     SIZE 16.6 BY 1.38
     BGCOLOR 8 FONT 6.

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "P:/ims28/icons\save_u":U
     IMAGE-DOWN FILE "P:/ims28/icons\save_d":U
     LABEL "Save" 
     SIZE 7 BY 1.38.

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Artno AS CHARACTER FORMAT "9(8)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FONT 6 NO-UNDO.

DEFINE VARIABLE LC_Class AS CHARACTER FORMAT "XX":U 
     LABEL "Class" 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1 NO-UNDO.

DEFINE VARIABLE LC_ClassDes AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_TypDes AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.6 BY 1
     BGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.8 BY 10.1.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.6 BY 1.71.

DEFINE RECTANGLE RECT-160
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 76.6 BY 1.57.

DEFINE RECTANGLE RECT-161
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 73.6 BY 1.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Dialog-Frame FOR 
      DEPArticle SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     LC_Artno AT ROW 3.1 COL 34 COLON-ALIGNED NO-LABEL
     LC_Class AT ROW 4.33 COL 6.8 COLON-ALIGNED
     LC_ClassDes AT ROW 4.33 COL 19.6 COLON-ALIGNED NO-LABEL
     DEPArticle.Type_Mnemo AT ROW 5.62 COL 6.6 COLON-ALIGNED
          LABEL "Type"
          VIEW-AS FILL-IN 
          SIZE 11.6 BY 1
          BGCOLOR 15 
     LC_TypDes AT ROW 5.62 COL 19.6 COLON-ALIGNED NO-LABEL
     DEPArticle.Art_Desc AT ROW 7.05 COL 12.2 COLON-ALIGNED
          LABEL "Description"
          VIEW-AS FILL-IN 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 
     DEPArticle.Notes AT ROW 8.43 COL 12.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 63 BY 1
          BGCOLOR 15 FGCOLOR 1 
     DEPArticle.Sup_Refer AT ROW 11 COL 13.6 COLON-ALIGNED
          LABEL "Reference"
          VIEW-AS FILL-IN 
          SIZE 19.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     DEPArticle.Model AT ROW 11 COL 42.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 31.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     B_Help AT ROW 13.38 COL 71.6 HELP
          "Help"
     Btn_Save AT ROW 13.43 COL 3.4
     Btn_Cancel AT ROW 13.43 COL 11.4
     RECT-160 AT ROW 1.1 COL 1.6
     "  Add Article" VIEW-AS TEXT
          SIZE 18.6 BY 1 AT ROW 1.38 COL 28
          BGCOLOR 1 FGCOLOR 14 FONT 23
     RECT-153 AT ROW 2.91 COL 1.4
     "Article No." VIEW-AS TEXT
          SIZE 12.6 BY .62 AT ROW 3.29 COL 23.2
          FGCOLOR 1 FONT 6
     " Supplier" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 10.19 COL 5.2
          FGCOLOR 1 FONT 6
     RECT-161 AT ROW 10.48 COL 3
     RECT-154 AT ROW 13.24 COL 1.6
     SPACE(1.59) SKIP(0.33)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Add Article".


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
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN DEPArticle.Art_Desc IN FRAME Dialog-Frame
   1 EXP-LABEL                                                          */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME Dialog-Frame     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN LC_Artno IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ClassDes IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_TypDes IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN DEPArticle.Model IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR FILL-IN DEPArticle.Notes IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR FILL-IN DEPArticle.Sup_Refer IN FRAME Dialog-Frame
   1 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN DEPArticle.Type_Mnemo IN FRAME Dialog-Frame
   1 EXP-LABEL                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _TblList          = "ims.DEPArticle"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Add Article */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save Dialog-Frame
ON CHOOSE OF Btn_Save IN FRAME Dialog-Frame /* Save */
DO:
   LC_ACTION = "ADD". /* FOR TESTING*/
   IF LC_ACTION = "Add" THEN DO:
      run CreateArticle.
      run ResetFrame.
   end.
end.      
/*
     FIND LAST DEPArticle WHERE DEPArticle.Type_Mnemo = DEPArticle.Type_Mnemo:SCREEN-VALUE
                          NO-LOCK  NO-ERROR.
     IF NOT AVAILABLE DEPArticle THEN DO:
        LI_ARTNO = 1.
     END.                          
     ELSE DO:
        LI_ARTNO = DEPArticle.Article_No + 1.
     END.
     ASSIGN LC_ARTNO:SCREEN-VALUE = STRING(LI_ARTNO).
/*        CREATE DEPArticle.
        ASSIGN DEPArticle.Article_No = LI_ARTNO
               DEPArticle.Art_Desc   = DEPArticle.Art_Desc:SCREEN-VALUE
               DEPArticle.Model      = DEPArticle.Model:SCREEN-VALUE
               DEPArticle.Notes      = DEPArticle.Notes:SCREEN-VALUE
               DEPArticle.Sup_Refer  = DEPArticle.Sup_Refer:SCREEN-VALUE
               DEPArticle.Type_Mnemo = DEPArticle.Type_Mnemo:SCREEN-VALUE.*/
   END.
   ELSE IF LC_ACTION = "Edit" THEN DO:
      FIND DEPArticle WHERE DEPArticle.Type_Mnemo = DEPArticle.Type_Mnemo:SCREEN-VALUE
                        AND DEPArticle.Article_No = LI_Article NO-ERROR.
      IF AVAILABLE DEPArticle THEN DO:
      ASSIGN DEPArticle.Art_Desc = DEPArticle.Art_Desc:SCREEN-VALUE
             DEPArticle.Model = DEPArticle.Model:SCREEN-VALUE
             DEPArticle.Notes = DEPArticle.Notes:SCREEN-VALUE
             DEPArticle.Sup_Refer = DEPArticle.Sup_Refer:SCREEN-VALUE.
      END.
   END.
   DO WITH FRAME DIALOG-FRAME:
      MESSAGE LC_ARTNO:screen-value.
   END.

    ASSIGN LC_ARTNO:SCREEN-VALUE = ""
           DEPArticle.Art_Desc:SCREEN-VALUE = ""
           DEPArticle.Model:SCREEN-VALUE = "" 
           DEPArticle.Notes:SCREEN-VALUE = "" 
           DEPArticle.Sup_Refer:SCREEN-VALUE = "" 
           DEPArticle.Type_Mnemo:SCREEN-VALUE = "".
END.

*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help Dialog-Frame
ON CHOOSE OF B_Help IN FRAME Dialog-Frame /* Help */
DO:
    MESSAGE "Help File not yet Implemented!" VIEW-AS ALERT-BOX INFORMATION.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Class
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Class Dialog-Frame
ON HELP OF LC_Class IN FRAME Dialog-Frame /* Class */
DO:
    RUN HELP\CLASS_HELP.W (TRUE , input-output LC_RETVAL).
    ASSIGN LC_ClassDes:SCREEN-VALUE = ENTRY(2,LC_RETVAL)
           LC_Class:SCREEN-VALUE = ENTRY(1,LC_RETVAL).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Class Dialog-Frame
ON LEAVE OF LC_Class IN FRAME Dialog-Frame /* Class */
DO:
     ASSIGN {&SELF-NAME}.
     FIND DEPCLASS WHERE DEPClass.Class_Code = LC_CLASS:SCREEN-VALUE NO-LOCK NO-ERROR.
     IF NOT AVAILABLE DEPCLASS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
     END.   
     ELSE DO:
         LC_ClassDes:SCREEN-VALUE = DEPClass.Class_Desc. 
     END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME DEPArticle.Type_Mnemo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEPArticle.Type_Mnemo Dialog-Frame
ON HELP OF DEPArticle.Type_Mnemo IN FRAME Dialog-Frame /* Type */
DO:
  RUN HELP\TYPE_HELP.W (TRUE , lc_class , input-output LC_RETVAL).
  ASSIGN LC_TypDes:SCREEN-VALUE = ENTRY(2,LC_RETVAL)
         DEPArticle.Type_Mnemo:SCREEN-VALUE = ENTRY(1,LC_RETVAL)
         DEPArticle.Type_Mnemo = ENTRY(1,LC_RETVAL).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEPArticle.Type_Mnemo Dialog-Frame
ON LEAVE OF DEPArticle.Type_Mnemo IN FRAME Dialog-Frame /* Type */
DO:
     ASSIGN {&SELF-NAME}.
     FIND DEPTYPE WHERE DEPType.Type_Mnemo = DEPARTICLE.TYPE_MNEMO:SCREEN-VALUE NO-LOCK NO-ERROR.
     IF NOT AVAILABLE DEPTYPE THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
     END.   
     ELSE DO:
        ASSIGN LC_TypDes:SCREEN-VALUE = DEPType.Type_Desc.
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
  RUN ResetFrame.
/*  IF LC_Action = "Add" THEN DO:
    ASSIGN DEPArticle.Article_No:SCREEN-VALUE = ""
           DEPArticle.Type_Mnemo:SCREEN-VALUE = ""
           DEPArticle.Art_Desc  :SCREEN-VALUE = ""
           DEPArticle.Model     :SCREEN-VALUE = ""
           DEPArticle.Sup_Refer :SCREEN-VALUE = ""
           DEPArticle.Notes     :SCREEN-VALUE = "".
  END.
  ELSE IF LC_ACTION = "Edit" THEN DO:
    FIND DEPArticle WHERE DEPArticle.Article_No = LI_Article NO-LOCK NO-ERROR.
    IF AVAILABLE DEPArticle THEN DO:
        ASSIGN DEPArticle.Article_No:SCREEN-VALUE = STRING(DEPArticle.Article_No)
               DEPArticle.Type_Mnemo:SCREEN-VALUE = DEPArticle.Type_Mnemo
               DEPArticle.Art_Desc  :SCREEN-VALUE = DEPArticle.Art_Desc
               DEPArticle.Model     :SCREEN-VALUE = DEPArticle.Model
               DEPArticle.Sup_Refer :SCREEN-VALUE = DEPArticle.Sup_Refer
               DEPArticle.Notes     :SCREEN-VALUE = DEPArticle.Notes.
    END.
        DISABLE DEPArticle.Article_No DEPArticle.Type_Mnemo WITH FRAME Dialog-Frame.
  END.
  ELSE DO:
    FIND DEPArticle WHERE DEPArticle.Article_No = LI_Article NO-LOCK NO-ERROR.
    IF AVAILABLE DEPArticle THEN DO:
        ASSIGN DEPArticle.Article_No:SCREEN-VALUE = STRING(DEPArticle.Article_No)
               DEPArticle.Type_Mnemo:SCREEN-VALUE = DEPArticle.Type_Mnemo
               DEPArticle.Art_Desc  :SCREEN-VALUE = DEPArticle.Art_Desc
               DEPArticle.Model     :SCREEN-VALUE = DEPArticle.Model
               DEPArticle.Sup_Refer :SCREEN-VALUE = DEPArticle.Sup_Refer
               DEPArticle.Notes     :SCREEN-VALUE = DEPArticle.Notes.
    END.
       DISABLE {&LIST-1} WITH FRAME Dialog-Frame.  
  END.*/
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateArticle Dialog-Frame 
PROCEDURE CreateArticle :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME DIALOG-FRAME:
     FIND LAST DEPArticle WHERE DEPArticle.Type_Mnemo = DEPArticle.Type_Mnemo:SCREEN-VALUE
                          NO-LOCK  NO-ERROR.
     IF NOT AVAILABLE DEPArticle THEN DO:
        LI_ARTNO = 1.
     END.                          
     ELSE DO:
        LI_ARTNO = DEPArticle.Article_No + 1.
     END.
     ASSIGN LC_ARTNO:SCREEN-VALUE = STRING(LI_ARTNO).
/*        CREATE DEPArticle.
        ASSIGN DEPArticle.Article_No = LI_ARTNO
               DEPArticle.Art_Desc   = DEPArticle.Art_Desc:SCREEN-VALUE
               DEPArticle.Model      = DEPArticle.Model:SCREEN-VALUE
               DEPArticle.Notes      = DEPArticle.Notes:SCREEN-VALUE
               DEPArticle.Sup_Refer  = DEPArticle.Sup_Refer:SCREEN-VALUE
               DEPArticle.Type_Mnemo = DEPArticle.Type_Mnemo:SCREEN-VALUE.*/
     MESSAGE LC_ARTNO:screen-value VIEW-AS ALERT-BOX.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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

  {&OPEN-QUERY-Dialog-Frame}
  GET FIRST Dialog-Frame.
  DISPLAY LC_Artno LC_Class LC_ClassDes LC_TypDes 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE DEPArticle THEN 
    DISPLAY DEPArticle.Type_Mnemo DEPArticle.Art_Desc DEPArticle.Notes 
          DEPArticle.Sup_Refer DEPArticle.Model 
      WITH FRAME Dialog-Frame.
  ENABLE RECT-160 RECT-153 LC_Class DEPArticle.Type_Mnemo DEPArticle.Art_Desc 
         DEPArticle.Notes RECT-161 DEPArticle.Sup_Refer DEPArticle.Model 
         RECT-154 B_Help Btn_Save Btn_Cancel 
      WITH FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetFrame Dialog-Frame 
PROCEDURE ResetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME DIALOG-FRAME:
    ASSIGN LC_ARTNO:SCREEN-VALUE = ""
           DEPArticle.Type_Mnemo:SCREEN-VALUE = ""
           DEPArticle.Art_Desc  :SCREEN-VALUE = ""
           DEPArticle.Model     :SCREEN-VALUE = ""
           DEPArticle.Sup_Refer :SCREEN-VALUE = ""
           DEPArticle.Notes     :SCREEN-VALUE = ""
           LC_CLASS:SCREEN-VALUE = ""
           LC_ClassDes:SCREEN-VALUE = ""
           LC_TypDes:SCREEN-VALUE = "".
END.           
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


