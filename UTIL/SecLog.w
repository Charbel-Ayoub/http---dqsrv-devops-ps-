&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\SecLog.w
Description: Security Login Parameters
 Parameters: none
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work   AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_BlankPwd LI_PwdLength LL_ChkPwdExpiry ~
LI_PwdExpDays LI_PwdExpGrp LL_UseOldPwd LI_NbrOldPwd LC_Assist Btn_OK ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LL_BlankPwd LI_PwdLength LL_ChkPwdExpiry ~
LI_PwdExpDays LI_PwdExpGrp LL_UseOldPwd LI_NbrOldPwd LC_Assist 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LL_BlankPwd LI_PwdLength LL_ChkPwdExpiry ~
LI_PwdExpDays LI_PwdExpGrp LL_UseOldPwd LI_NbrOldPwd 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 13 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 FONT 8.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 13 BY 1.14 TOOLTIP "Save"
     BGCOLOR 8 FONT 8.

DEFINE VARIABLE LC_Assist AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 74.2 BY 4.05
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_NbrOldPwd AS INTEGER FORMAT ">9 Passwords":U INITIAL 24 
     LABEL "&Keep" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PwdExpDays AS INTEGER FORMAT ">>9 days":U INITIAL 30 
     LABEL "Every" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PwdExpGrp AS INTEGER FORMAT "9 times":U INITIAL 3 
     LABEL "Grace Logins" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PwdLength AS INTEGER FORMAT ">9 char.":U INITIAL 6 
     LABEL "Minimum Pwd &Length" 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74.2 BY 5.1.

DEFINE VARIABLE LL_BlankPwd AS LOGICAL INITIAL no 
     LABEL "&Allow Blank Passwords" 
     VIEW-AS TOGGLE-BOX
     SIZE 26.4 BY 1.05 TOOLTIP "Activate to allow Blank Passwords"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ChkPwdExpiry AS LOGICAL INITIAL yes 
     LABEL "&Force User to Change his Password" 
     VIEW-AS TOGGLE-BOX
     SIZE 38.4 BY 1.05 TOOLTIP "Activate to Force User to Change his Password"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_UseOldPwd AS LOGICAL INITIAL no 
     LABEL "User may &Re-use an Old Password" 
     VIEW-AS TOGGLE-BOX
     SIZE 40.8 BY 1.05 TOOLTIP "Activate to Allow Users re-using their Old Passwords"
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LL_BlankPwd AT ROW 1.48 COL 2.6 HELP
          "Activate to allow Blank Passwords"
     LI_PwdLength AT ROW 1.48 COL 52.8 COLON-ALIGNED HELP
          "Minimum Password Length/Characters" AUTO-RETURN 
     LL_ChkPwdExpiry AT ROW 2.57 COL 2.6 HELP
          "Activate to Force User to Change his Password"
     LI_PwdExpDays AT ROW 2.57 COL 52.8 COLON-ALIGNED HELP
          "Password Expiry in Days" AUTO-RETURN 
     LI_PwdExpGrp AT ROW 3.76 COL 52.8 COLON-ALIGNED AUTO-RETURN 
     LL_UseOldPwd AT ROW 4.86 COL 2.6
     LI_NbrOldPwd AT ROW 4.86 COL 52.8 COLON-ALIGNED AUTO-RETURN 
     LC_Assist AT ROW 6.38 COL 1.6 NO-LABEL
     Btn_OK AT ROW 1.14 COL 76.4
     Btn_Cancel AT ROW 2.52 COL 76.4
     RECT-1 AT ROW 1.14 COL 1.6
     SPACE(13.99) SKIP(4.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FGCOLOR 1 
         TITLE "Dialog Box 1":L.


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

ASSIGN 
       Btn_Cancel:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "Cancel Changes and Exit.".

ASSIGN 
       Btn_OK:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "Save Settings and Exit.".

ASSIGN 
       LC_Assist:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Assist:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LI_NbrOldPwd IN FRAME Main-Dlg
   2                                                                    */
ASSIGN 
       LI_NbrOldPwd:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "This value is the Nbr. of Passwords the system will keep in his History Log per User.".

/* SETTINGS FOR FILL-IN LI_PwdExpDays IN FRAME Main-Dlg
   2                                                                    */
ASSIGN 
       LI_PwdExpDays:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "The Password Expiry in Days is the Period that the system will allow the user to use the same Password. When this Period expires, the System will force the user to Change his Password after the Nbr. of Grace Logins.".

/* SETTINGS FOR FILL-IN LI_PwdExpGrp IN FRAME Main-Dlg
   2                                                                    */
ASSIGN 
       LI_PwdExpGrp:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "This is the Nbr. of times the User may still use his Old Password before Setting  a new one. After these Logins, the System will Force the User to Set a New Password.".

/* SETTINGS FOR FILL-IN LI_PwdLength IN FRAME Main-Dlg
   2                                                                    */
ASSIGN 
       LI_PwdLength:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "The Password length in Characters defines how tough would it be for someone to guess another User's Password. A Length of 6 Characters is a Minimum that you must use.".

/* SETTINGS FOR TOGGLE-BOX LL_BlankPwd IN FRAME Main-Dlg
   2                                                                    */
ASSIGN 
       LL_BlankPwd:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "It is NOT Recommended to allow Blank Passwords, since any user can sign on behalf of another user. 
This of the User's Password as his Personal Signature.".

/* SETTINGS FOR TOGGLE-BOX LL_ChkPwdExpiry IN FRAME Main-Dlg
   2                                                                    */
ASSIGN 
       LL_ChkPwdExpiry:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "When Activated, this setting forces the Users to Change their Password after a certain Nbr. of Days.".

/* SETTINGS FOR TOGGLE-BOX LL_UseOldPwd IN FRAME Main-Dlg
   2                                                                    */
ASSIGN 
       LL_UseOldPwd:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "When Activated, this setting will prevent users from re-using an Old Password they've previously used, based on the Nbr. of Passwords you ask the system to keep in its History Log.".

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
ON GO OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   ASSIGN {&LIST-2}.
   /* Save Security System Parameters */
   ASSIGN LC_Work = STRING(LL_BlankPwd,"yes/no").
       RUN lib\SetParam.p ("_SYSTEM.INI", "_SEC-BLANK-PWD",  LC_Work).

   ASSIGN LC_Work = TRIM(STRING(LI_PwdLength,">9")).
      RUN lib\SetParam.p ("_SYSTEM.INI", "_SEC-PWD",         LC_Work).

   ASSIGN LC_Work = STRING(LL_ChkPwdExpiry,"yes/no").
      RUN lib\SetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXP",     LC_Work).

   ASSIGN LC_Work = TRIM(STRING(LI_PwdExpDays,">>9")).
      RUN lib\SetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXPDAYS", LC_Work).

   ASSIGN LC_Work = TRIM(STRING(LI_PwdExpGrp,"9")).
      RUN lib\SetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXPGRP",  LC_Work).

   ASSIGN LC_Work = STRING(LL_UseOldPwd,"yes/no").
      RUN lib\SetParam.p ("_SYSTEM.INI", "_SEC-PWD-OLD",     LC_Work).

   ASSIGN LC_Work = TRIM(STRING(LI_NbrOldPwd,">>9")).
      RUN lib\SetParam.p ("_SYSTEM.INI", "_SEC-PWD-OLDHIST", LC_Work).
   
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON ENTRY OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON ENTRY OF Btn_OK IN FRAME Main-Dlg /* OK */
DO:
  ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Assist
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Assist Main-Dlg
ON ENTRY OF LC_Assist IN FRAME Main-Dlg
DO:
  ASSIGN {&SELF-NAME}:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Assist Main-Dlg
ON RETURN OF LC_Assist IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NbrOldPwd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NbrOldPwd Main-Dlg
ON ENTRY OF LI_NbrOldPwd IN FRAME Main-Dlg /* Keep */
DO:
  ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NbrOldPwd Main-Dlg
ON LEAVE OF LI_NbrOldPwd IN FRAME Main-Dlg /* Keep */
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_NbrOldPwd < 3 THEN DO:
      MESSAGE "Nbr. of Passwords to Keep cannot < 3!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PwdExpDays
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PwdExpDays Main-Dlg
ON ENTRY OF LI_PwdExpDays IN FRAME Main-Dlg /* Every */
DO:
  ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PwdExpDays Main-Dlg
ON LEAVE OF LI_PwdExpDays IN FRAME Main-Dlg /* Every */
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_PwdExpDays = 0 THEN DO:
      MESSAGE "Password Expiry cannot be 0 Day!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PwdExpGrp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PwdExpGrp Main-Dlg
ON ENTRY OF LI_PwdExpGrp IN FRAME Main-Dlg /* Grace Logins */
DO:
  ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PwdExpGrp Main-Dlg
ON LEAVE OF LI_PwdExpGrp IN FRAME Main-Dlg /* Grace Logins */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PwdLength
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PwdLength Main-Dlg
ON ENTRY OF LI_PwdLength IN FRAME Main-Dlg /* Minimum Pwd Length */
DO:
   ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PwdLength Main-Dlg
ON LEAVE OF LI_PwdLength IN FRAME Main-Dlg /* Minimum Pwd Length */
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_PwdLength = 0 THEN DO:
      ASSIGN LL_BlankPwd = yes
             LI_PwdLength:SENSITIVE = no.
      DISPLAY LL_BlankPwd
         WITH FRAME {&FRAME-NAME}.
   END.
   ELSE IF LI_PwdLength > 16 THEN DO:
      MESSAGE "Maximum Password Length is 16 Characters!"
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN LI_PwdLength = 16.
      DISPLAY LI_PwdLength
         WITH FRAME {&FRAME-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_BlankPwd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BlankPwd Main-Dlg
ON ENTRY OF LL_BlankPwd IN FRAME Main-Dlg /* Allow Blank Passwords */
DO:
   ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BlankPwd Main-Dlg
ON RETURN OF LL_BlankPwd IN FRAME Main-Dlg /* Allow Blank Passwords */
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BlankPwd Main-Dlg
ON VALUE-CHANGED OF LL_BlankPwd IN FRAME Main-Dlg /* Allow Blank Passwords */
DO:
   ASSIGN LL_BlankPwd.
   IF LL_BlankPwd THEN DO:
      ASSIGN LI_PwdLength = 0
             LI_PwdLength:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN LI_PwdLength = (IF LI_PwdLength = 0 THEN 6 ELSE LI_PwdLength)
             LI_PwdLength:SENSITIVE = yes.
   END.
   DISPLAY LI_PwdLength
      WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ChkPwdExpiry
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ChkPwdExpiry Main-Dlg
ON ENTRY OF LL_ChkPwdExpiry IN FRAME Main-Dlg /* Force User to Change his Password */
DO:
  ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ChkPwdExpiry Main-Dlg
ON RETURN OF LL_ChkPwdExpiry IN FRAME Main-Dlg /* Force User to Change his Password */
DO:
  APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ChkPwdExpiry Main-Dlg
ON VALUE-CHANGED OF LL_ChkPwdExpiry IN FRAME Main-Dlg /* Force User to Change his Password */
DO:
  ASSIGN LL_ChkPwdExpiry.
  IF NOT LL_ChkPwdExpiry THEN DO:
     ASSIGN LI_PwdExpDays = 0
            LI_PwdExpDays:SENSITIVE = no
            LI_PwdExpGrp  = 0
            LI_PwdExpGrp:SENSITIVE  = no
            LL_UseOldPwd  = yes
            LL_UseOldPwd:SENSITIVE  = no
            LI_NbrOldPwd  = 0
            LI_NbrOldPwd:SENSITIVE  = no.
     DISPLAY LI_PwdExpDays
             LI_PwdExpGrp
             LL_UseOldPwd
             LI_NbrOldPwd
        WITH FRAME {&FRAME-NAME}.
  END.
  ELSE DO:
     ASSIGN LI_PwdExpDays = (IF LI_PwdExpDays = 0 THEN 30 ELSE LI_PwdExpDays)
            LI_PwdExpGrp  = (IF LI_PwdExpGrp  = 0 THEN 3  ELSE LI_PwdExpGrp)
            LI_PwdExpDays:SENSITIVE = yes
            LI_PwdExpGrp:SENSITIVE  = yes
            LL_UseOldPwd:SENSITIVE  = yes
            LI_NbrOldPwd:SENSITIVE  = NOT LL_UseOldPwd.
     DISPLAY LI_PwdExpDays
             LI_PwdExpGrp
        WITH FRAME {&FRAME-NAME}.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UseOldPwd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UseOldPwd Main-Dlg
ON ENTRY OF LL_UseOldPwd IN FRAME Main-Dlg /* User may Re-use an Old Password */
DO:
  ASSIGN LC_Assist:SCREEN-VALUE = {&SELF-NAME}:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UseOldPwd Main-Dlg
ON RETURN OF LL_UseOldPwd IN FRAME Main-Dlg /* User may Re-use an Old Password */
DO:
  APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UseOldPwd Main-Dlg
ON VALUE-CHANGED OF LL_UseOldPwd IN FRAME Main-Dlg /* User may Re-use an Old Password */
DO:
   ASSIGN LL_UseOldPwd.
   IF LL_UseOldPwd THEN DO:
      ASSIGN LI_NbrOldPwd = 0
             LI_NbrOldPwd:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN LI_NbrOldPwd = (IF LI_NbrOldPwd < 3 THEN 3 ELSE LI_NbrOldPwd)
             LI_NbrOldPwd:SENSITIVE = yes.
   END.
   DISPLAY LI_NbrOldPwd
      WITH FRAME {&FRAME-NAME}.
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
   /* Load Security System Parameters */
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-BLANK-PWD", OUTPUT LC_Work).
       ASSIGN LL_BlankPwd = (LC_Work = "yes").
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD", OUTPUT LC_Work).
       ASSIGN LI_PwdLength = INTEGER(LC_Work).
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXP", OUTPUT LC_Work).
       ASSIGN LL_ChkPwdExpiry = (LC_Work = "yes").
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXPDAYS", OUTPUT LC_Work).
       ASSIGN LI_PwdExpDays = INTEGER(LC_Work).
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXPGRP", OUTPUT LC_Work).
       ASSIGN LI_PwdExpGrp = INTEGER(LC_Work).
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-OLD", OUTPUT LC_Work).
       ASSIGN LL_UseOldPwd = (LC_Work = "yes").
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-OLDHIST", OUTPUT LC_Work).
       ASSIGN LI_NbrOldPwd = INTEGER(LC_Work).

   ASSIGN FRAME Main-Dlg:TITLE = "Setting Login Security Parameters".
   
   RUN enable_UI.
   DISPLAY {&LIST-2}
      WITH FRAME {&FRAME-NAME}.
   APPLY "VALUE-CHANGED" TO LL_BlankPwd.
   APPLY "VALUE-CHANGED" TO LL_UseOldPwd.
   APPLY "VALUE-CHANGED" TO LL_ChkPwdExpiry.
   APPLY "ENTRY" TO LL_BlankPwd.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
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
  DISPLAY LL_BlankPwd LI_PwdLength LL_ChkPwdExpiry LI_PwdExpDays LI_PwdExpGrp 
          LL_UseOldPwd LI_NbrOldPwd LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LL_BlankPwd LI_PwdLength LL_ChkPwdExpiry LI_PwdExpDays LI_PwdExpGrp 
         LL_UseOldPwd LI_NbrOldPwd LC_Assist Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


