&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME reinstate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS reinstate 
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
  {incl\UIBisRun.i}
&ENDIF

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

DEF VAR LL_Can-Reinstate  AS LOG   NO-UNDO.
DEF VAR LL_CanDoIt        AS LOG   NO-UNDO.
DEF VAR LL_Work           AS LOG   NO-UNDO.
DEF VAR MAIN-REC          AS RECID NO-UNDO.
DEF VAR LC_Log            AS CHAR  NO-UNDO.
/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Exit Lc_Product LI_PIN Li_PolicyNo ~
Ld_Expiry RECT-3 
&Scoped-Define DISPLAYED-OBJECTS Lc_Product LI_PIN Li_PolicyNo Ld_Expiry ~
Lc_Name Lc_Desc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR reinstate AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BTN-Commit 
     LABEL "Commit" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Exit 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Exit" 
     SIZE 8.2 BY 1.48
     BGCOLOR 8 .

DEFINE VARIABLE Lc_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 47 BY 1
     BGCOLOR 8 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 47.4 BY 1
     BGCOLOR 8 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_Product AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE Ld_Expiry AS DATE FORMAT "99/99/9999":U 
     LABEL "Expiry Date" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1 NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT "->>>>>>9":U INITIAL 0 
     LABEL "Policy Holder" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE Li_PolicyNo AS INTEGER FORMAT "->>>>>>9":U INITIAL 0 
     LABEL "Policy No" 
     VIEW-AS FILL-IN 
     SIZE 13.8 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 5 GRAPHIC-EDGE  NO-FILL 
     SIZE 80 BY 6.05.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Exit AT ROW 1.14 COL 73.2
     Lc_Product AT ROW 4.1 COL 15.4 COLON-ALIGNED
     LI_PIN AT ROW 5.81 COL 15.2 COLON-ALIGNED
     Li_PolicyNo AT ROW 7.57 COL 15.2 COLON-ALIGNED
     Ld_Expiry AT ROW 7.57 COL 61 COLON-ALIGNED
     BTN-Commit AT ROW 1.29 COL 57
     Lc_Name AT ROW 5.81 COL 30.8 COLON-ALIGNED NO-LABEL
     Lc_Desc AT ROW 4.1 COL 31.2 COLON-ALIGNED NO-LABEL
     RECT-3 AT ROW 3.1 COL 2.4
     "  Reinstate Expired Policy" VIEW-AS TEXT
          SIZE 42.4 BY 1.1 AT ROW 2.62 COL 20.2
          FGCOLOR 1 FONT 24
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 82.2 BY 8.38.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW reinstate ASSIGN
         HIDDEN             = YES
         TITLE              = "Reinstate Expired Policy"
         HEIGHT             = 8.38
         WIDTH              = 82.2
         MAX-HEIGHT         = 33.91
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.91
         VIRTUAL-WIDTH      = 204.8
         MAX-BUTTON         = no
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW reinstate
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* SETTINGS FOR BUTTON BTN-Commit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Lc_Desc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Lc_Desc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN Lc_Name IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Lc_Name:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(reinstate)
THEN reinstate:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME reinstate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL reinstate reinstate
ON END-ERROR OF reinstate /* Reinstate Expired Policy */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL reinstate reinstate
ON WINDOW-CLOSE OF reinstate /* Reinstate Expired Policy */
DO:
  /* This event will close the window and terminate the procedure.  */
  /*APPLY "CLOSE":U TO THIS-PROCEDURE.*/
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BTN-Commit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTN-Commit reinstate
ON CHOOSE OF BTN-Commit IN FRAME MAIN-FRAME /* Commit */
DO:

  IF LL_CanDoIt THEN DO:
        MESSAGE "Sure You Want To Reinstate" SKIP(1)
                  "Expired Policy To Inforce?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm Action"
             UPDATE LL_Work.
        IF LL_Work THEN DO: 
            RUN ValidateData.
            
        END.
        ELSE RETURN NO-APPLY.
     END.
    ELSE DO:
       MESSAGE "You Dont Have The Access Rights" SKIP(1)
               "    To Work On This Product"
        VIEW-AS ALERT-BOX.
       APPLY "choose" TO Btn_Exit.
     END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Exit reinstate
ON CHOOSE OF Btn_Exit IN FRAME MAIN-FRAME /* Exit */
DO:
          MESSAGE "Sure You Want To Exit"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm Action"
             UPDATE LL_Work.
        IF LL_Work THEN DO: 
           APPLY "CLOSE":U TO THIS-PROCEDURE.
            
        END.
        ELSE RETURN NO-APPLY. 
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Lc_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Lc_Product reinstate
ON LEAVE OF Lc_Product IN FRAME MAIN-FRAME /* Product */
DO:
  ASSIGN  LC_Product
       LC_Product:SCREEN-VALUE = CAPS(LC_Product).
  IF LC_Product <> "" THEN DO:
    FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
    IF  AVAILABLE PRODUCT THEN DO:
        IF PRODUCT.ALProduct = YES THEN DO:
            MESSAGE "This Is An Advanced Life Product  !" SKIP(1)
                     " You Are Not Allowed To work On it" VIEW-AS ALERT-BOX.
            RUN ResetData.
            RETURN NO-APPLY.
        END.

         RUN lib\CanDoIt.p  ("Reinstate","Can-Update-Expiry", OUTPUT LL_Can-Reinstate).
          /*Create in the System Module (IMS) Reinstate and a buttom Can-Update-Expiry*/
          ASSIGN LL_CanDoIt  = (LL_Can-Reinstate OR GL_Develop).
          ASSIGN Lc_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc.
    END.
    ELSE DO:
      MESSAGE "The Product Code Is invalid!" VIEW-AS ALERT-BOX.
      RUN resetdata.
      RETURN NO-APPLY.
    END.
  END.
  ELSE RETURN NO-APPLY.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Ld_Expiry
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Ld_Expiry reinstate
ON LEAVE OF Ld_Expiry IN FRAME MAIN-FRAME /* Expiry Date */
DO:
    ASSIGN LD_Expiry NO-ERROR.
    ASSIGN LL_Work = YES.
    IF ERROR-STATUS:ERROR  THEN DO :
        MESSAGE "Invalid Date" .
        ASSIGN LL_Work = NO.
        RETURN NO-APPLY.
    END.
    IF LC_Product  <> "" 
        AND LI_PolicyNo <> 0 
        AND LI_PIN      <> 0  
        AND Ld_Expiry   <> ? THEN 
             ASSIGN Btn-Commit:SENSITIVE = YES.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Ld_Expiry reinstate
ON RETURN OF Ld_Expiry IN FRAME MAIN-FRAME /* Expiry Date */
DO:
  APPLY "leave" TO Ld_Expiry.
  IF LL_Work = YES THEN
        APPLY "choose" TO Btn-Commit.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN reinstate
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* Policy Holder */
DO:
  ASSIGN LI_Pin.
  IF Li_pin <> 0 THEN DO:
      FIND PERSONS WHERE PERSONS.Pin = LI_Pin NO-LOCK NO-ERROR.
      IF AVAILABLE PERSONS THEN DO: 
            ASSIGN Lc_Name:SCREEN-VALUE = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family.
        END.
      ELSE DO :
          MESSAGE " The Pin You Entered Is invalid !" VIEW-AS ALERT-BOX.
          RETURN NO-APPLY.
      END.
  END.
  IF LC_Product  <> "" 
        AND LI_PolicyNo <> 0 
        AND LI_PIN      <> 0  
        AND Ld_Expiry   <> ? THEN 
             ASSIGN Btn-Commit:SENSITIVE = YES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_PolicyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_PolicyNo reinstate
ON LEAVE OF Li_PolicyNo IN FRAME MAIN-FRAME /* Policy No */
DO:
  ASSIGN LI_PolicyNo.
   IF LI_PolicyNo <> 0  THEN DO: 
      FIND POLCOM WHERE POLCOM.Rec_type = "1" 
                                AND POLCOM.Product = LC_Product
                                AND POLCOM.Policy_NO = Li_PolicyNO NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
          MESSAGE "This Is An Invalid Policy No !" VIEW-AS ALERT-BOX.
          RETURN NO-APPLY.
        END.
    END.
    IF LC_Product  <> "" 
        AND LI_PolicyNo <> 0 
        AND LI_PIN      <> 0  
        AND Ld_Expiry   <> ? THEN 
             ASSIGN Btn-Commit:SENSITIVE = YES.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK reinstate 


/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = VOID-WIN.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   APPLY "ENTRY" TO LC_Product.
   WAIT-FOR "CHOOSE" OF Btn_Exit.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI reinstate  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(reinstate)
  THEN DELETE WIDGET reinstate.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI reinstate  _DEFAULT-ENABLE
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
  DISPLAY Lc_Product LI_PIN Li_PolicyNo Ld_Expiry Lc_Name Lc_Desc 
      WITH FRAME MAIN-FRAME IN WINDOW reinstate.
  ENABLE Btn_Exit Lc_Product LI_PIN Li_PolicyNo Ld_Expiry RECT-3 
      WITH FRAME MAIN-FRAME IN WINDOW reinstate.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW reinstate.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Reinstate reinstate 
PROCEDURE Reinstate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LC_Log = "Reinstate Policy From Expired To In Force By :" 
                 + STRING (Gc_userId) + " On " 
                 + STRING (TODAY , "99/99/9999") + " Time: "
                 + STRING (TIME , "HH:MM:SS").
DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND POLCOM WHERE RECID(POLCOM) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
      MESSAGE "Policy is Currently Locked by another User" SKIP
              "     Please Try Sometimes Later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO, RETURN "ERROR".
   END.
   ELSE DO:
         ASSIGN POLCOM.Status_Code = "I".
         RUN util\policyLog.p (polcom.pol_serno,LC_Log).
         MESSAGE "Policy: "  Polcom.product  polcom.policy_no SKIP(1)
                     " Is In Force Again" VIEW-AS ALERT-BOX.
         RUN ResetData.
    END.
           
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetData reinstate 
PROCEDURE ResetData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME main-frame:

ASSIGN LC_Product  = "" 
       LI_PolicyNo = 0  
       LI_PIN      = 0  
       Ld_Expiry   = ?
       LC_Product:SCREEN-VALUE  = STRING(LC_Product)
       LI_PolicyNo:SCREEN-VALUE = STRING(LI_PolicyNo)
       LI_PIN:SCREEN-VALUE      = STRING(LI_PIN)
       Ld_Expiry:SCREEN-VALUE   = STRING(Ld_Expiry)
       Lc_Desc:SCREEN-VALUE     = ""
       Lc_Name:SCREEN-VALUE     = ""
       Btn-Commit:SENSITIVE     = NO.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData reinstate 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FIND POLCOM WHERE POLCOM.Pin          = LI_PIN 
             AND POLCOM.Rec_type      = "1"
               AND POLCOM.Product     = LC_Product
                 AND POLCOM.Policy_NO = LI_PolicyNo
                   AND POLCOM.Expiry  = Ld_Expiry NO-LOCK NO-ERROR.
IF AVAILABLE POLCOM THEN DO:
    IF (GC_Agency = "000") OR /* 000 is for the head office in Sna*/
       CAN-DO(STRING (POLCOM.AgencyNo,"999"), GC_Agency) THEN DO: 
           IF POLCOM.Status_Code <> "X" THEN DO:
               MESSAGE "The Policy Status Should Be Expired First" SKIP(1)
                        "     And Than Reinstate It To In Force "
                            VIEW-AS ALERT-BOX.
               RUN resetdata.
             END.
            ELSE DO:
               ASSIGN MAIN-REC = RECID(POLCOM). 
               RUN lib\CheckTrn.p.
               IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
               RUN Reinstate.
             END.                                                     
      END.
    ELSE DO: 
        MESSAGE  "Sorry But You Are Not Allowed"  SKIP(1)
                 " To Work On A Policy Issued" skip(1)
                 "    By Another Agency" VIEW-AS ALERT-BOX. 
        RUN resetdata.
    RETURN NO-APPLY.
    END.
END. 
ELSE DO:
    MESSAGE "       Policy Is Invalid !" SKIP(1)
            "Please Enter A New One Or Leave." VIEW-AS ALERT-BOX.
    RUN resetdata.
    RETURN NO-APPLY.
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

