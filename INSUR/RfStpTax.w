&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\RfStpTax.w
  Description: Refund Stamps & Taxes

------------------------------------------------------------------------*/
/* ***************************  Definitions  ************************** */
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
FIND POLCOM WHERE POLCOM.Pol_SerNo = 84267 NO-LOCK NO-ERROR.
DEF VAR PC_AgentName AS CHAR   NO-UNDO.
DEF VAR PD_Net       AS DEC    NO-UNDO.
DEF VAR PD_Stamps    AS DEC    NO-UNDO.
DEF VAR PD_Tax       AS DEC    NO-UNDO.
DEF VAR PD_ComRate   AS DEC    NO-UNDO.
DEF VAR PC_Refund    AS CHAR   NO-UNDO.
ASSIGN PC_AgentName = "Agent Name"
       PD_Net = 1000
       PD_Stamps = 50
       PD_Tax = 50
       PD_ComRate = 20.
&ELSE
DEF PARAMETER BUFFER POLCOM     FOR POLCOM.
DEF INPUT  PARAMETER PC_AgentName AS CHAR   NO-UNDO.
DEF INPUT  PARAMETER PD_Net       AS DEC    NO-UNDO.
DEF INPUT  PARAMETER PD_Stamps    AS DEC    NO-UNDO.
DEF INPUT  PARAMETER PD_Tax       AS DEC    NO-UNDO.
DEF INPUT  PARAMETER PD_ComRate   AS DEC    NO-UNDO.
DEF OUTPUT PARAMETER PC_Refund    AS CHAR   NO-UNDO.
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LL_WHOnAgent     AS LOG   NO-UNDO.
DEF VAR LL_Work          AS LOG   NO-UNDO.
DEF VAR LC_Work          AS CHAR  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_Refund LC_Notes Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Agt_Code 
&Scoped-Define DISPLAYED-OBJECTS LC_AgentName LD_Net LD_Stamps LD_Tax ~
LD_StpTax LL_Refund LC_Refund LC_Notes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_AgentName LD_Net LD_Stamps LD_Tax LD_StpTax 
&Scoped-define List-2 POLCOM.Agt_Code 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14 TOOLTIP "Do not Issue".

DEFINE BUTTON Btn_OK 
     LABEL "Proceed" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 74 BY 2.48 NO-BOX 
     BGCOLOR 8 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_AgentName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 72 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Net AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Refunded Net Premium" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 8.

DEFINE VARIABLE LD_Stamps AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Stamps" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_StpTax AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total withheld Amount" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_Tax AS DECIMAL FORMAT ">,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Taxes" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE IMAGE IMG-Warning
     FILENAME "gui\advisor":U
     SIZE 30.6 BY 7.

DEFINE VARIABLE LC_Refund AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "on Agent's account", "1",
"on Co account", "2",
"Do Not Refund", "3"
     SIZE 38.4 BY 2.52
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.4 BY 4.81.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.4 BY 5.14.

DEFINE VARIABLE LL_Refund AS LOGICAL INITIAL no 
     LABEL "Refund Withheld Amount" 
     VIEW-AS TOGGLE-BOX
     SIZE 38.2 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     POLCOM.Agt_Code AT ROW 1.29 COL 6.2 COLON-ALIGNED
          LABEL "Agent" FORMAT "x(4)"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_AgentName AT ROW 1.29 COL 19 NO-LABEL
     LD_Net AT ROW 2.48 COL 22.6 COLON-ALIGNED HELP
          "Net Premium"
     LD_Stamps AT ROW 3.33 COL 68 COLON-ALIGNED HELP
          "Net Premium"
     LD_Tax AT ROW 4.48 COL 68 COLON-ALIGNED HELP
          "Net Premium"
     LD_StpTax AT ROW 5.95 COL 68 COLON-ALIGNED HELP
          "Net Premium"
     LL_Refund AT ROW 7.05 COL 49
     LC_Refund AT ROW 8 COL 52.8 NO-LABEL
     LC_Notes AT ROW 10.91 COL 2.4 NO-LABEL
     Btn_OK AT ROW 11 COL 77.2
     Btn_Cancel AT ROW 12.29 COL 77.2
     " Withheld Amounts" VIEW-AS TEXT
          SIZE 19 BY .62 AT ROW 2.48 COL 49
     RECT-73 AT ROW 2.71 COL 46.8
     IMG-Warning AT ROW 3.76 COL 15
     RECT-74 AT ROW 5.71 COL 46.8
     SPACE(1.19) SKIP(2.81)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Stamps and Taxes Withheld".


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

/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME Dialog-Frame
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR IMAGE IMG-Warning IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgentName IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L 1                                                  */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR RADIO-SET LC_Refund IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Net IN FRAME Dialog-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Stamps IN FRAME Dialog-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_StpTax IN FRAME Dialog-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Tax IN FRAME Dialog-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME Dialog-Frame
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
ON END-ERROR OF FRAME Dialog-Frame /* Stamps and Taxes Withheld */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Stamps and Taxes Withheld */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   PC_Refund = "4".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Proceed */
DO:
  IF (LL_Refund AND LC_Refund = "3") OR
     (NOT LL_Refund AND LC_Refund <> "3") THEN DO:
     MESSAGE "Invalid Settings!" SKIP(1)
             "Please Correct your Entries and Retry." SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  CASE LC_Refund:
       WHEN "1" THEN LC_Work = "TO REFUND AMOUNT TO CLIENT THAT WILL BE DEDUCED FROM THE AGENT:" + chr(10) + chr(10) +
                               CAPS(POLCOM.Agt_Code) + " - " + CAPS(LC_AgentName).
       WHEN "2" THEN LC_Work = "TO REFUND AMOUNT TO CLIENT THAT WILL CONSIDERED AS A CHARGE ON " + CAPS(GC_CoDir) + ".".
       WHEN "3" THEN LC_Work = "NOT TO REFUND AMOUNT TO CLIENT.".
  END.
  LL_Work = no.
  MESSAGE "ATTENTION" GC_UserID + ", You've decided:" SKIP(1)
          LC_Work SKIP(1)
          "Sure you want to Proceed?" SKIP(1)
     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
    TITLE "Please Confirm..."
   UPDATE LL_Work.
  IF NOT LL_Work THEN RETURN NO-APPLY.
  PC_Refund = LC_Refund.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE LC_Refund.
  &ENDIF
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Refund
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Refund Dialog-Frame
ON VALUE-CHANGED OF LC_Refund IN FRAME Dialog-Frame
DO:
   ASSIGN LC_Refund.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Refund
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Refund Dialog-Frame
ON VALUE-CHANGED OF LL_Refund IN FRAME Dialog-Frame /* Refund Withheld Amount */
DO:
   ASSIGN LL_Refund.
   IF LL_Refund THEN
      ASSIGN LC_Refund:SENSITIVE = yes
             LC_Refund = "3"
             LD_StpTax:LABEL = "Refundable Amount"
             LD_StpTax:FGCOLOR = 12.
   ELSE
      ASSIGN LD_StpTax:LABEL = "Total Withheld Amount"
             LD_StpTax:FGCOLOR = 1.
   DISPLAY LC_Refund WITH FRAME Dialog-Frame.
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
   ASSIGN LC_AgentName = PC_AgentName
          LD_Net       = PD_Net
          LD_Stamps    = PD_Stamps
          LD_Tax       = PD_Tax
          LD_StpTax    = PD_Stamps + PD_Tax
          LL_WHOnAgent = (PD_ComRate <> 0) AND (LD_Net <> 0)
          IMG-Warning:TOOLTIP = "Watch it " + GC_UserID
          LC_Notes = "ATTENTION" + chr(10) +
                     "This is an IRREVOCABLE Action, " + 
                     "Please Make sure you take the Right Decision.".
   LC_Refund:REPLACE("on " + CAPS(GC_CoDir) + "'s account", "", "on Co account").
   IF NOT LL_WHOnAgent THEN DO:
      LC_Refund:DISABLE("on Agent's account").
      LC_Refund = "1".
   END.
   ELSE DO:
      LC_Refund = "2".
   END.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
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
  DISPLAY LC_AgentName LD_Net LD_Stamps LD_Tax LD_StpTax LL_Refund LC_Refund 
          LC_Notes 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Agt_Code 
      WITH FRAME Dialog-Frame.
  ENABLE LL_Refund LC_Notes Btn_OK Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


