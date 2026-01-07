&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\ChngUCom.w
  Description: Update Unpaid Record Commission Rates
------------------------------------------------------------------------*/
/* ***************************  Definitions  ************************** */

/* Parameters Definitions --- */
DEF PARAMETER  BUFFER SUBFYL FOR SUBFYL.
DEF INPUT  PARAMETER  cDesc AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER  dNewComRate       LIKE SUBFYL.Com_Rate NO-UNDO.
DEF OUTPUT PARAMETER  dNewIntComRate    LIKE SUBFYL.IntrodComRate NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR dComAmt     AS DEC   NO-UNDO.
DEF VAR LL_Work     AS LOG   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_NewComRate LD_NewIntComRate Btn_OK ~
Btn_Cancel cNotes 
&Scoped-Define DISPLAYED-FIELDS SUBFYL.Discount SUBFYL.FC_Net ~
SUBFYL.FC_Charges SUBFYL.Com_Rate SUBFYL.IntrodComRate 
&Scoped-define DISPLAYED-TABLES SUBFYL
&Scoped-define FIRST-DISPLAYED-TABLE SUBFYL
&Scoped-Define DISPLAYED-OBJECTS cWarning LD_NewComRate LD_NewIntComRate ~
cNotes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "OK" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 82.6 BY 3
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE cWarning AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 82 BY 1
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_NewComRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_NewIntComRate AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 65.8 BY 3.14.

DEFINE RECTANGLE RECT-139
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.6 BY 3.14.

DEFINE RECTANGLE RECT-141
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.6 BY 7.1.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     cWarning AT ROW 4.43 COL 1.8 NO-LABEL
     LD_NewComRate AT ROW 10.86 COL 50 COLON-ALIGNED NO-LABEL
     SUBFYL.Discount AT ROW 8.19 COL 17.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 25 BY .76
          BGCOLOR 0 FGCOLOR 11 
     SUBFYL.FC_Net AT ROW 6.71 COL 17.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 25 BY .76
          BGCOLOR 0 FGCOLOR 14 
     SUBFYL.FC_Charges AT ROW 7.43 COL 17.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 25 BY .76
          BGCOLOR 0 FGCOLOR 14 
     LD_NewIntComRate AT ROW 12.1 COL 50 COLON-ALIGNED NO-LABEL
     Btn_OK AT ROW 10.76 COL 68.2
     Btn_Cancel AT ROW 12 COL 68.2
     cNotes AT ROW 1.24 COL 1.6 NO-LABEL
     SUBFYL.Com_Rate AT ROW 10.86 COL 34.2 COLON-ALIGNED
          LABEL "Agent's Commission Rate" FORMAT ">>9.99 %"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.IntrodComRate AT ROW 12.1 COL 34.2 COLON-ALIGNED
          LABEL "Introducer % of Commission" FORMAT ">>9.99 %"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Com_Type AT ROW 6.71 COL 53.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Net Premium", "",
"Net+Charges", "1":U,
"Net+Charges+Cost", "2":U,
"Gross Premium", "3":U
          SIZE 22.6 BY 3 TOOLTIP "Commission Basis"
          FGCOLOR 1 FONT 4
     RECT-138 AT ROW 10.24 COL 1.8
     RECT-139 AT ROW 10.24 COL 50.8
     RECT-141 AT ROW 6.24 COL 51
     " To" VIEW-AS TEXT
          SIZE 4.6 BY .71 AT ROW 9.91 COL 52
          FONT 4
     " Change" VIEW-AS TEXT
          SIZE 9 BY .67 AT ROW 9.95 COL 2.8
          FONT 4
     " From" VIEW-AS TEXT
          SIZE 6.4 BY .67 AT ROW 9.95 COL 36.2
          FONT 4
     " Commission Basis" VIEW-AS TEXT
          SIZE 18 BY .62 AT ROW 5.95 COL 50.8
          FONT 4
     SPACE(15.79) SKIP(6.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Changing Unpaid Premium Commission Rates...".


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
   Custom                                                               */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

ASSIGN 
       cNotes:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.Com_Rate IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RADIO-SET POLCOM.Com_Type IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       POLCOM.Com_Type:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN cWarning IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.Discount IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Charges IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Net IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.IntrodComRate IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-138 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-139 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-141 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Changing Unpaid Premium Commission Rates... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   ASSIGN dNewComRate    = SUBFYL.Com_Rate
          dNewIntComRate = SUBFYL.IntrodComRate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
   ASSIGN LD_NewComRate.
   IF LD_NewComRate > 100 THEN DO:
      MESSAGE "Invalid Commission Rate" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_NewComRate. 
      RETURN NO-APPLY.
   END.
   ASSIGN dNewComRate = LD_NewComRate
          dComAmt = ROUND(SUBFYL.FC_Net * LD_NewComRate / 100, 2).
   IF ABSOLUTE(dComAmt) > ABSOLUTE(SUBFYL.FC_Charges) THEN DO:
      MESSAGE "ATTENTION!" SKIP(1)
              "Commission Amount:" TRIM(STRING(dComAmt,"->>>,>>>,>>9.99<")) SKIP
              "is > Charges Amt:" TRIM(STRING(SUBFYL.FC_Charges,"->>>,>>>,>>9.99<")) SKIP(1)
              "Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Commission > Charges!!!"
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         ASSIGN dNewComRate    = SUBFYL.Com_Rate
                dNewIntComRate = SUBFYL.IntrodComRate.
         APPLY "ENTRY" TO LD_NewComRate. 
         RETURN NO-APPLY.
      END.
   END.
   IF SUBFYL.IntrodAgt <> "" THEN DO:
      ASSIGN LD_NewIntComRate.
      IF LD_NewIntComRate > 100 THEN DO:
         MESSAGE "Invalid Introducer % of Commission!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LD_NewIntComRate. 
         RETURN NO-APPLY.
      END.
      ASSIGN dNewIntComRate = LD_NewIntComRate.
   END. 
   IF dNewComRate = 0 THEN
      dNewIntComRate = 0.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
   FIND POLCOM WHERE POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".
   
   ASSIGN cNotes = cDesc
          LD_NewComRate = SUBFYL.Com_Rate
          dNewComRate   = SUBFYL.Com_Rate
          LD_NewIntComRate = SUBFYL.IntrodComRate
          dNewIntComRate   = SUBFYL.IntrodComRate
          cWarning = "Note that this transaction will be Logged and reported.".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   DISPLAY POLCOM.Com_Type WITH FRAME Dialog-Frame.
   IF SUBFYL.IntrodAgt = "" THEN 
      HIDE SUBFYL.IntrodComRate LD_NewIntComRate IN FRAME Dialog-Frame.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel.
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
  DISPLAY cWarning LD_NewComRate LD_NewIntComRate cNotes 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE SUBFYL THEN 
    DISPLAY SUBFYL.Discount SUBFYL.FC_Net SUBFYL.FC_Charges SUBFYL.Com_Rate 
          SUBFYL.IntrodComRate 
      WITH FRAME Dialog-Frame.
  ENABLE LD_NewComRate LD_NewIntComRate Btn_OK Btn_Cancel cNotes 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

