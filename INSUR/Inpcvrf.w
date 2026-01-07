&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: Insur\InpCVRF.w
Description: Input Subject Matter Assured Coverage Details
 Parameters: Input BUFFER SMARATES
             OUTPUT PL_Cancel
     Author: Nabil J. Salloum
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PC_Cover      AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_CoverName  AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_CurCode    AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PL_FlatPrem   AS LOG  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Rate       AS DEC  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PL_Deductible AS LOG  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PI_PctClaim   AS INT  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_MinDeduct  AS DEC  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_DedType    AS CHAR NO-UNDO.

DEF PARAMETER    BUFFER PRODSTR  FOR PRODSTR.
DEF OUTPUT       PARAMETER PL_Cancel AS LOG  NO-UNDO.
&ELSE
DEF VAR PL_Cancel AS LOG  NO-UNDO.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work  AS CHAR NO-UNDO.
DEF VAR LI_Work  AS INT  NO-UNDO.
DEF VAR LL_Work  AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_Deductible Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Cover LC_Notes LL_Deductible ~
LI_PctClaim LD_MinDeduct LC_DedType 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_Rate LL_Deductible LI_PctClaim LD_MinDeduct ~
LC_DedType 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 13 BY 1.14 TOOLTIP "Cancel Changes"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "Save":L 
     SIZE 13 BY 1.14 TOOLTIP "Save and Exit"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Cover AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cover" 
     VIEW-AS FILL-IN 
     SIZE 84.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Notes AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 60.2 BY 1.05
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_MinDeduct AS DECIMAL FORMAT ">>>,>>>,>>>":U INITIAL 0 
     LABEL "&Minimum Deductible" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Rate AS DECIMAL FORMAT ">>9.999":U INITIAL 0 
     LABEL "&Rate/mil" 
     VIEW-AS FILL-IN 
     SIZE 23.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PctClaim AS INTEGER FORMAT ">9 %":U INITIAL 0 
     LABEL "% &Claim" 
     VIEW-AS FILL-IN 
     SIZE 10.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_DedType AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Not Applicable", "0",
"Any &One Claim", "1",
"Any One &Event", "2"
     SIZE 18.8 BY 2.62 TOOLTIP "Deductible Type"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-141
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 21.8 BY 3.29.

DEFINE VARIABLE LL_Deductible AS LOGICAL INITIAL no 
     LABEL "&Deductible" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.4 BY 1.05 TOOLTIP "Activate if Deductible is Applicable"
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_Cover AT ROW 1.29 COL 17.8 COLON-ALIGNED
     LD_Rate AT ROW 2.62 COL 17.6 COLON-ALIGNED HELP
          "Enter Rate/mil" DEBLANK  AUTO-RETURN 
     LC_Notes AT ROW 2.62 COL 41.8 COLON-ALIGNED NO-LABEL
     LL_Deductible AT ROW 3.81 COL 19.6
     LI_PctClaim AT ROW 3.81 COL 44.2 COLON-ALIGNED HELP
          "Enter Rate/mil" DEBLANK  AUTO-RETURN 
     LD_MinDeduct AT ROW 3.81 COL 85.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_DedType AT ROW 5.71 COL 46.8 NO-LABEL
     Btn_OK AT ROW 6.19 COL 91
     Btn_Cancel AT ROW 7.43 COL 91
     RECT-141 AT ROW 5.33 COL 45.4
     " Deductible Type" VIEW-AS TEXT
          SIZE 17 BY .62 AT ROW 5 COL 46.2
          FONT 4
     SPACE(41.39) SKIP(3.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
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

/* SETTINGS FOR FILL-IN LC_Cover IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_DedType IN FRAME Main-Dlg
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_Notes IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_MinDeduct IN FRAME Main-Dlg
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_Rate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       LD_Rate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LI_PctClaim IN FRAME Main-Dlg
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Deductible IN FRAME Main-Dlg
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-141 IN FRAME Main-Dlg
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
ON CTRL-C OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
  APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN PL_Cancel = no.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Save */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DedType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType Main-Dlg
ON RETURN OF LC_DedType IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Rate Main-Dlg
ON ENTRY OF LD_Rate IN FRAME Main-Dlg /* Rate/mil */
DO:
   APPLY "VALUE-CHANGED" TO LL_Deductible.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PctClaim
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PctClaim Main-Dlg
ON RETURN OF LI_PctClaim IN FRAME Main-Dlg /* % Claim */
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Deductible
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Deductible Main-Dlg
ON RETURN OF LL_Deductible IN FRAME Main-Dlg /* Deductible */
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Deductible Main-Dlg
ON VALUE-CHANGED OF LL_Deductible IN FRAME Main-Dlg /* Deductible */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      ASSIGN LI_PctClaim:SENSITIVE  = no
             LD_MinDeduct:SENSITIVE = no
             LC_DedType:SENSITIVE   = no
             LI_PctClaim  = 0
             LD_MinDeduct = 0
             LC_DedType   = "0".
   END.
   ELSE DO:
      ASSIGN LI_PctClaim:SENSITIVE  = yes
             LD_MinDeduct:SENSITIVE = yes
             LC_DedType:SENSITIVE   = yes
             LC_DedType = (IF LC_DedType = "0" THEN "1" ELSE LC_DedType).
      LC_DedType:DISABLE("Not Applicable").
   END.
   DISPLAY LI_PctClaim LD_MinDeduct LC_DedType
      WITH FRAME Main-Dlg.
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
   ASSIGN LD_Rate       = PD_Rate
          LL_Deductible = PL_Deductible
          LI_PctClaim   = PI_PctClaim
          PL_Cancel     = no
          LC_Cover      = PC_CoverName
          LD_MinDeduct  = PD_MinDeduct
          LC_DedType    = PC_DedType
          FRAME Main-Dlg:TITLE = "Cover: " + PC_CoverName + 
              (IF PL_FlatPrem THEN " Premium" ELSE " Rate") + " and Deductible".
   RUN enable_UI.
   IF PL_FlatPrem THEN 
      ASSIGN LD_Rate:FORMAT = ">>>,>>>,>>9.99"
             LD_Rate:LABEL  = "P&remium/" + PC_CurCode
             LC_Notes = "Entering a Premium here will Force it when Writing Business".
   ELSE
      ASSIGN LC_Notes = "Entering a Rate here will Force it when Writing Business".
   ASSIGN LD_MinDeduct:LABEL = "&Minimum Deductible/" + PC_CurCode
          LD_Rate:SENSITIVE = yes.
   DISPLAY LD_Rate LC_Notes
      WITH FRAME {&FRAME-NAME}.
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
  DISPLAY LC_Cover LC_Notes LL_Deductible LI_PctClaim LD_MinDeduct LC_DedType 
      WITH FRAME Main-Dlg.
  ENABLE LL_Deductible Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN {&LIST-2}.
   IF LL_Deductible AND 
      (LI_PctClaim = 0 OR
       LI_PctClaim > 99) THEN DO:
      MESSAGE "Invalid %Claim Deductible!"
         VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LI_PctClaim.
         RETURN "ERROR".
   END.
   ASSIGN PD_Rate       = LD_Rate
          PL_Deductible = LL_Deductible
          PI_PctClaim   = LI_PctClaim
          PD_MinDeduct  = LD_MinDeduct
          PC_DedType    = LC_DedType.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


