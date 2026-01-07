&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: util\InpSMA.w
Description: Input Subject Matter Assured Field
 Parameters: Input PC_Label
             Input PC_Help
             Input PC_Format
             I/O   PC_Value
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER    BUFFER SMAFIELD FOR SMAFIELD.
DEF INPUT        PARAMETER PC_Lang   AS CHAR NO-UNDO.
DEF OUTPUT       PARAMETER PL_Cancel AS LOG  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_Value  AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_SumIns AS DEC  NO-UNDO.
&ELSE
FIND SMAFIELD WHERE SMAFIELD.FieldID = "FIR007" NO-LOCK NO-ERROR.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PD_SumIns AS DEC  NO-UNDO.
DEF VAR PC_Lang   AS CHAR NO-UNDO.
ASSIGN PC_Lang   = "0"
       PL_Cancel = no
       PC_Value  = "3"
       PD_SumIns = 150000.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work  AS CHAR NO-UNDO.
DEF VAR LI_Work  AS INT  NO-UNDO.
DEF VAR LC_List  AS CHAR NO-UNDO.
DEF VAR LC_Codes AS CHAR NO-UNDO.
DEF VAR LC_OldValue AS CHAR NO-UNDO.
DEF VAR LD_OldSI    AS DEC  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Assist Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Assist 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_SumIns 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_COMBO AS CHARACTER FORMAT "X(256)":U 
     LABEL "Combo 1" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 49.28 BY 1.24
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Assist AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 70 BY 4.95
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 105 BY 5.13
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Text AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 105 BY 1.06
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Fill 3" 
     VIEW-AS FILL-IN 
     SIZE 12.88 BY 1.06
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Numeric AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Fill 4" 
     VIEW-AS FILL-IN 
     SIZE 21.84 BY 1.06
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_SumIns AS DECIMAL FORMAT ">>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Sum Insured" 
     VIEW-AS FILL-IN 
     SIZE 17.92 BY 1.06
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_Value AS LOGICAL INITIAL no 
     LABEL "Toggle 1" 
     VIEW-AS TOGGLE-BOX
     SIZE 83.16 BY 1
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_Editor AT ROW 1.3 COL 1.84 NO-LABEL
     LL_Value AT ROW 6.6 COL 2.12
     LD_Numeric AT ROW 6.6 COL 83 COLON-ALIGNED AUTO-RETURN 
     LD_Date AT ROW 6.6 COL 91.68 COLON-ALIGNED AUTO-RETURN 
     LC_COMBO AT ROW 7.83 COL 55.56 COLON-ALIGNED
     LC_Text AT ROW 9.07 COL 2.12 NO-LABEL DEBLANK  AUTO-RETURN 
     LD_SumIns AT ROW 10.31 COL 86.92 COLON-ALIGNED AUTO-RETURN 
     LC_Assist AT ROW 10.37 COL 1.84 NO-LABEL
     Btn_OK AT ROW 12.68 COL 88.92
     Btn_Cancel AT ROW 14.02 COL 88.92
     SPACE(4.89) SKIP(0.29)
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
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

ASSIGN 
       LC_Assist:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Assist:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR COMBO-BOX LC_COMBO IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_COMBO:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR EDITOR LC_Editor IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Editor:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Editor:HIDDEN IN FRAME Main-Dlg           = TRUE
       LC_Editor:RETURN-INSERTED IN FRAME Main-Dlg  = TRUE.

/* SETTINGS FOR FILL-IN LC_Text IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LC_Text:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Date IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Date:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Numeric IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Numeric:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_SumIns IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LD_SumIns:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Value IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Value:HIDDEN IN FRAME Main-Dlg           = TRUE.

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
ON END-ERROR OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
  APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   ASSIGN PL_Cancel = no
          PD_SumIns = LD_SumIns.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PC_Value  SKIP
           PD_SumIns SKIP
           PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN PC_Value  = LC_OldValue
         PD_SumIns = LD_OldSI
         PL_Cancel = yes.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
   MESSAGE PC_Value  SKIP
           PD_SumIns SKIP
           PL_Cancel.
  &ENDIF
   RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_COMBO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_COMBO Main-Dlg
ON RETURN OF LC_COMBO IN FRAME Main-Dlg /* Combo 1 */
DO:
   ASSIGN {&SELF-NAME}
          LI_Work = LOOKUP({&SELF-NAME},LC_List)
          PC_Value = ENTRY(LI_Work, LC_Codes) + " (" + {&SELF-NAME} + ")".
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "GO" TO FRAME Main-Dlg.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_COMBO Main-Dlg
ON VALUE-CHANGED OF LC_COMBO IN FRAME Main-Dlg /* Combo 1 */
DO:
   ASSIGN {&SELF-NAME}
          LI_Work = LOOKUP({&SELF-NAME},LC_List)
          PC_Value = ENTRY(LI_Work, LC_Codes) + " (" + {&SELF-NAME} + ")".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Editor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Editor Main-Dlg
ON LEAVE OF LC_Editor IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
   IF SMAFIELD.FieldLength > 0 AND 
      LENGTH({&SELF-NAME}) > SMAFIELD.FieldLength THEN DO:
      MESSAGE "You've exceeded max. length of " + 
              STRING(SMAFIELD.FieldLength,">>9") + " Chars.".
      RETURN NO-APPLY.
   END.
   PC_Value = LEFT-TRIM(RIGHT-TRIM({&SELF-NAME})).
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "ENTRY" TO Btn_OK.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Text
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Text Main-Dlg
ON LEAVE OF LC_Text IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
   IF SMAFIELD.FieldLength > 0 AND 
      LENGTH({&SELF-NAME}) > SMAFIELD.FieldLength THEN DO:
      MESSAGE "You've exceeded max. length of " + 
              STRING(SMAFIELD.FieldLength,">>9") + " Chars.".
      RETURN NO-APPLY.
   END.
   PC_Value = {&SELF-NAME}.
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "ENTRY" TO Btn_OK.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Text Main-Dlg
ON RETURN OF LC_Text IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
   IF SMAFIELD.FieldLength > 0 AND 
      LENGTH({&SELF-NAME}) > SMAFIELD.FieldLength THEN DO:
      MESSAGE "You've exceeded max. length of " + 
              STRING(SMAFIELD.FieldLength,">>9") + " Chars.".
      RETURN NO-APPLY.
   END.
   PC_Value = {&SELF-NAME}.
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "GO" TO FRAME Main-Dlg.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date Main-Dlg
ON LEAVE OF LD_Date IN FRAME Main-Dlg /* Fill 3 */
DO:
   ASSIGN {&SELF-NAME}.
   PC_Value = STRING({&SELF-NAME},"99/99/9999").
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "ENTRY" TO Btn_OK.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date Main-Dlg
ON RETURN OF LD_Date IN FRAME Main-Dlg /* Fill 3 */
DO:
   ASSIGN {&SELF-NAME}.
   PC_Value = STRING({&SELF-NAME},"99/99/9999").
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "ENTRY" TO Btn_OK.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Numeric
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Numeric Main-Dlg
ON LEAVE OF LD_Numeric IN FRAME Main-Dlg /* Fill 4 */
DO:
   ASSIGN {&SELF-NAME}.
          PC_Value = TRIM(RIGHT-TRIM(STRING({&SELF-NAME},"->>>,>>>,>>>,>>9.<<<<"))).
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "ENTRY" TO Btn_OK.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Numeric Main-Dlg
ON RETURN OF LD_Numeric IN FRAME Main-Dlg /* Fill 4 */
DO:
   ASSIGN {&SELF-NAME}.
          PC_Value = TRIM(STRING({&SELF-NAME},"->>>,>>>,>>>,>>9.9999")).
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "ENTRY" TO Btn_OK.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_SumIns
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SumIns Main-Dlg
ON LEAVE OF LD_SumIns IN FRAME Main-Dlg /* Sum Insured */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SumIns Main-Dlg
ON RETURN OF LD_SumIns IN FRAME Main-Dlg /* Sum Insured */
DO:
   APPLY "LEAVE" TO SELF.
   APPLY "GO" TO FRAME Main-Dlg.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Value Main-Dlg
ON RETURN OF LL_Value IN FRAME Main-Dlg /* Toggle 1 */
DO:
   ASSIGN {&SELF-NAME}
          PC_Value = STRING({&SELF-NAME},"yes/no").
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "GO" TO FRAME Main-Dlg.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Value Main-Dlg
ON VALUE-CHANGED OF LL_Value IN FRAME Main-Dlg /* Toggle 1 */
DO:
   ASSIGN {&SELF-NAME}
          PC_Value = STRING({&SELF-NAME},"yes/no").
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
   ASSIGN LC_OldValue = PC_Value
          LD_OldSI    = PD_SumIns
          LC_WORK = (IF PC_Lang = "0" THEN SMAFIELD.EngLabel
                        ELSE (IF PC_Lang = "0" THEN SMAFIELD.FrnLabel
                                 ELSE               SMAFIELD.ArbLabel))
          FRAME Main-Dlg:TITLE = "Enter " + LC_Work
          LC_Assist            = SMAFIELD.FieldAssist.
   RUN enable_UI.
     
   CASE SMAFIELD.FieldType:
      WHEN "T" THEN DO:
           ASSIGN LC_Text:FORMAT    = SMAFIELD.FieldFormat
                  LC_Text           = PC_Value
                  LC_Text:HIDDEN    = no
                  LC_Text:SENSITIVE = yes
                  LC_Text:SCREEN-VALUE = LC_Text.
       END.
      WHEN "N" THEN DO:
           ASSIGN LD_Numeric:FORMAT = SMAFIELD.FieldFormat
                  LD_Numeric:LABEL  = LC_Work
                  LD_Numeric        = DECIMAL(PC_Value)
                  LD_Numeric:HIDDEN = no
                  LD_Numeric:SENSITIVE = yes.
           DISPLAY LD_Numeric
              WITH FRAME Main-Dlg.
       END.
      WHEN "E" THEN DO:
           ASSIGN LC_Editor           = PC_Value
                  LC_Editor:HIDDEN    = no
                  LC_Editor:SENSITIVE = yes
                  LC_Editor:SCREEN-VALUE = LC_Editor.
       END.
      WHEN "D" THEN DO:
           ASSIGN LD_Date:Format      = (IF SMAFIELD.FieldFormat = ""
                                            THEN "99/99/9999" 
                                            ELSE SMAFIELD.FieldFormat)
                  LD_Date:LABEL       = LC_Work
                  LD_Date             = DATE(PC_Value)
                  LD_Date:HIDDEN      = no
                  LD_Date:SENSITIVE = yes.
           DISPLAY LD_Date
              WITH FRAME Main-Dlg.
       END.
      WHEN "L" THEN DO:
           ASSIGN LL_Value            = (PC_Value = "yes")
                  LL_Value:LABEL      = LC_Work
                  LL_Value:HIDDEN     = no
                  LL_Value:SENSITIVE  = yes.
           DISPLAY LL_Value
              WITH FRAME Main-Dlg.
       END.
      WHEN "C" THEN DO:
          ASSIGN LC_Combo:LABEL       = LC_Work
                 LC_List = ""
                 LC_Codes = "".
          FOR EACH CODES WHERE CODES.Tbl_Name = SMAFIELD.Tbl_Name AND
                               CODES.Code_Status NO-LOCK:
              ASSIGN LC_List = LC_List + "," +
                               (IF PC_Lang = "0" THEN CODES.Eng_Full
                                   ELSE (IF PC_Lang = "1" THEN CODES.Frn_Full
                                            ELSE               CODES.Arb_Full))
                     LC_Codes = LC_Codes + "," + CODES.Code.
          END.
          ASSIGN LC_Combo:LIST-ITEMS  = LC_List
                 LC_Combo:INNER-LINES = MIN(NUM-ENTRIES(LC_List),8)
                 LI_Work = LOOKUP(PC_Value,LC_Codes)
                 LC_Combo:HIDDEN = no
                 LC_Combo:SENSITIVE = yes.
          IF LI_Work > 0 THEN DO:
             ASSIGN LC_Combo  = ENTRY(LI_Work, LC_List).
             DISPLAY LC_Combo
                WITH FRAME Main-Dlg.
          END.
       END.
   END CASE.
   IF SMAFIELD.GetSI THEN DO:
      ASSIGN LD_SumIns         = PD_SumIns
             LD_SumIns:Hidden  = no
             LD_SumIns:Sensitive = yes.
      DISPLAY LD_SumIns
         WITH FRAME Main-Dlg.
   END.
   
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
  DISPLAY LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LC_Assist Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


