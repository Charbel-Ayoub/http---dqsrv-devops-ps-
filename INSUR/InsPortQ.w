&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: root\BldIndex.w
  Description: Build Persons Word Index
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRun.i}
&ENDIF
/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LL_Work      AS LOG    NO-UNDO.
DEF VAR LL_Halted    AS LOG    NO-UNDO.
DEF VAR LI_Work      AS INT    NO-UNDO.
DEF VAR LC_Work      AS CHAR   NO-UNDO.
DEF VAR i            AS INT    NO-UNDO.
DEF VAR LL_CanDoIt   AS LOG    NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_ByProduct Bn_Group Bn_ByAgent ~
Bn_ByPHolder Btn_Cancel 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ByAgent 
     LABEL "By Agent / Broker" 
     SIZE 30 BY 1.14.

DEFINE BUTTON Bn_ByPHolder 
     LABEL "By Policy Holder" 
     SIZE 30 BY 1.14.

DEFINE BUTTON Bn_ByProduct 
     LABEL "By Insurance Product" 
     SIZE 30 BY 1.14.

DEFINE BUTTON Bn_Group 
     LABEL "Group Insurance Portfolio" 
     SIZE 30 BY 3.67.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Close" 
     SIZE 61 BY 1.14 TOOLTIP "Exit Process"
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 62.6 BY 5.48.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_ByProduct AT ROW 2.29 COL 7.6
     Bn_Group AT ROW 2.29 COL 38.6
     Bn_ByAgent AT ROW 3.57 COL 7.6
     Bn_ByPHolder AT ROW 4.81 COL 7.6
     Btn_Cancel AT ROW 6.24 COL 7.6
     RECT-2 AT ROW 2.1 COL 6.8
     SPACE(5.19) SKIP(1.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Insurance Portfolio"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Insurance Portfolio */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ByAgent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ByAgent MAIN-FRAME
ON CHOOSE OF Bn_ByAgent IN FRAME MAIN-FRAME /* By Agent / Broker */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN insur\PolComA.w (?, FRAME MAIN-FRAME:Handle).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ByPHolder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ByPHolder MAIN-FRAME
ON CHOOSE OF Bn_ByPHolder IN FRAME MAIN-FRAME /* By Policy Holder */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN insur\PolCom.w (0, FRAME MAIN-FRAME:Handle).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ByProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ByProduct MAIN-FRAME
ON CHOOSE OF Bn_ByProduct IN FRAME MAIN-FRAME /* By Insurance Product */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN insur\PolComP.w.
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Group
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Group MAIN-FRAME
ON CHOOSE OF Bn_Group IN FRAME MAIN-FRAME /* Group Insurance Portfolio */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN insur\Group\Groups.w (0).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  ENABLE Bn_ByProduct Bn_Group Bn_ByAgent Bn_ByPHolder Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


