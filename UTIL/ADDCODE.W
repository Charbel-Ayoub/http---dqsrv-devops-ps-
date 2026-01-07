&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-Dialog
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-Dialog 
/*------------------------------------------------------------------------
         File: util\NewCode.w
  Description: Add new Code to CODES
   Parameters: INPUT PC_Table
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

DEF SHARED VAR GC_APPLANG     AS CHAR FORMAT "9"      NO-UNDO.

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER  PC_Table  AS CHAR NO-UNDO.
DEF INPUT PARAMETER  PC_Action AS CHAR NO-UNDO.
DEF INPUT PARAMETER  PC_Code   AS CHAR NO-UNDO.
&ELSE
DEF VAR             PC_Table  AS CHAR INIT "WeekDays" NO-UNDO.
DEF VAR             PC_Action AS CHAR INIT "Edit"     NO-UNDO.
DEF VAR             PC_Code   AS CHAR                 NO-UNDO.
FIND FIRST CODES WHERE CODES.Tbl_Name = PC_Table NO-LOCK NO-ERROR.
ASSIGN PC_Code = CODES.Code.
&ENDIF

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-Dialog

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Eng_Full LC_Frn_Full LC_Arb_Full Btn_OK ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Tbl_Desc LC_Code LC_HdrFUll LC_Eng_Full ~
LC_Frn_Full LC_Arb_Full 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_Eng_Full LC_Frn_Full LC_Arb_Full 
&Scoped-define List-3 LC_Eng_Short LC_Frn_Short LC_Arb_Short 
&Scoped-define List-4 LC_HdrShort LC_Eng_Short LC_Frn_Short LC_Arb_Short 
&Scoped-define List-6 LC_Code 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "&Save" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Arb_Full AS CHARACTER FORMAT "X(40)" 
     LABEL "Arabic" 
     VIEW-AS FILL-IN 
     SIZE 56 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Arb_Short AS CHARACTER FORMAT "X(20)" 
     VIEW-AS FILL-IN 
     SIZE 30 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Code AS CHARACTER FORMAT "X(20)" 
     LABEL "Code" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Eng_Full AS CHARACTER FORMAT "X(40)" 
     LABEL "English" 
     VIEW-AS FILL-IN 
     SIZE 56 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Eng_Short AS CHARACTER FORMAT "X(20)" 
     VIEW-AS FILL-IN 
     SIZE 30 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Frn_Full AS CHARACTER FORMAT "X(40)" 
     LABEL "French" 
     VIEW-AS FILL-IN 
     SIZE 56 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Frn_Short AS CHARACTER FORMAT "X(20)" 
     VIEW-AS FILL-IN 
     SIZE 30 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_HdrFUll AS CHARACTER FORMAT "X(256)":U INITIAL "Full Description" 
     VIEW-AS FILL-IN 
     SIZE 20.4 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_HdrShort AS CHARACTER FORMAT "X(256)":U INITIAL "Short Description" 
     VIEW-AS FILL-IN 
     SIZE 22.8 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_Tbl_Desc AS CHARACTER FORMAT "X(40)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-Dialog
     LC_Tbl_Desc AT ROW 1.19 COL 28.6 COLON-ALIGNED NO-LABEL
     LC_Code AT ROW 2.57 COL 15 COLON-ALIGNED HELP
          "Enter New Code to Create" DEBLANK  AUTO-RETURN 
     LC_HdrFUll AT ROW 4.1 COL 15 COLON-ALIGNED NO-LABEL
     LC_HdrShort AT ROW 4.1 COL 72.8 COLON-ALIGNED NO-LABEL
     LC_Eng_Full AT ROW 5.33 COL 15 COLON-ALIGNED HELP
          "English Full Description" DEBLANK  AUTO-RETURN 
     LC_Eng_Short AT ROW 5.33 COL 72.8 COLON-ALIGNED HELP
          "English Short Description" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Frn_Full AT ROW 6.57 COL 15 COLON-ALIGNED HELP
          "French Full Description" DEBLANK  AUTO-RETURN 
     LC_Frn_Short AT ROW 6.57 COL 72.8 COLON-ALIGNED HELP
          "French Short Description" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Arb_Full AT ROW 7.76 COL 15 COLON-ALIGNED HELP
          "Arabic Full Description" DEBLANK  AUTO-RETURN 
     LC_Arb_Short AT ROW 7.76 COL 72.8 COLON-ALIGNED HELP
          "Arabic Short Description" NO-LABEL DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 9.14 COL 37.4
     Btn_Cancel AT ROW 9.14 COL 58
     SPACE(36.59) SKIP(0.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Adding a Code to"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-Dialog
                                                                        */
ASSIGN 
       FRAME MAIN-Dialog:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN LC_Arb_Full IN FRAME MAIN-Dialog
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Arb_Short IN FRAME MAIN-Dialog
   NO-DISPLAY NO-ENABLE 3 4                                             */
ASSIGN 
       LC_Arb_Short:HIDDEN IN FRAME MAIN-Dialog           = TRUE.

/* SETTINGS FOR FILL-IN LC_Code IN FRAME MAIN-Dialog
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LC_Eng_Full IN FRAME MAIN-Dialog
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Eng_Short IN FRAME MAIN-Dialog
   NO-DISPLAY NO-ENABLE 3 4                                             */
ASSIGN 
       LC_Eng_Short:HIDDEN IN FRAME MAIN-Dialog           = TRUE.

/* SETTINGS FOR FILL-IN LC_Frn_Full IN FRAME MAIN-Dialog
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Frn_Short IN FRAME MAIN-Dialog
   NO-DISPLAY NO-ENABLE 3 4                                             */
ASSIGN 
       LC_Frn_Short:HIDDEN IN FRAME MAIN-Dialog           = TRUE.

/* SETTINGS FOR FILL-IN LC_HdrFUll IN FRAME MAIN-Dialog
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_HdrShort IN FRAME MAIN-Dialog
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LC_HdrShort:HIDDEN IN FRAME MAIN-Dialog           = TRUE.

/* SETTINGS FOR FILL-IN LC_Tbl_Desc IN FRAME MAIN-Dialog
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-Dialog
/* Query rebuild information for DIALOG-BOX MAIN-Dialog
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-Dialog */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-Dialog
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-Dialog MAIN-Dialog
ON ENTRY OF FRAME MAIN-Dialog /* Adding a Code to */
DO:
  IF PC_Action = "Edit" THEN DO WITH FRAME MAIN-Dialog:
     DISABLE LC_Code.
     APPLY "ENTRY" TO LC_Eng_Full.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-Dialog
ON CHOOSE OF Btn_OK IN FRAME MAIN-Dialog /* Save */
DO:
  IF TRIM(LC_Eng_Full:SCREEN-VALUE) = "" THEN DO:
     MESSAGE "Full English Description is Mandatory! - Please Retry."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  ASSIGN {&LIST-2}.
  IF SUBSTR(PC_Table,1,5) <> "_FLD-" THEN DO WITH FRAME MAIN-Dialog:
     ASSIGN {&LIST-3}.
  END.
  DO TRANSACTION 
     ON ERROR  UNDO, RETURN NO-APPLY
     ON ENDKEY UNDO, RETURN NO-APPLY
     ON QUIT   UNDO, RETURN NO-APPLY
     ON STOP   UNDO, RETURN NO-APPLY:
     IF PC_Action = "Add" THEN DO:
        CREATE CODES.
        ASSIGN CODES.Tbl_Name    = PC_Table
               CODES.Code        = LC_Code
               CODES.Code_Status = yes
               CODES.Protected   = no
               CODES.Repl_With   = "".
     END.
     ELSE DO:
        FIND CURRENT CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE CODES THEN DO:
           MESSAGE "Record is Currently Locked by another User" SKIP
                   "Please try later!"
              VIEW-AS ALERT-BOX WARNING.
           UNDO, RETURN NO-APPLY.
        END.
     END.
     ASSIGN CODES.Eng_Full    = LC_Eng_Full
            CODES.Eng_Short   = LC_Eng_Short
            CODES.Frn_Full    = LC_Frn_Full
            CODES.Frn_Short   = LC_Frn_Short
            CODES.Arb_Full    = LC_Arb_Full
            CODES.Arb_Short   = LC_Arb_Short
            CODES.WordIndex   = "".
     IF CODES.Tbl_Name < "_" OR
        SUBSTR(PC_Table,1,5) = "_FLD-" THEN DO:
        ASSIGN CODES.WordIndex = "%" + CODES.Tbl_Name + "% " +
                    (IF GC_APPLANG = "0" 
                        THEN CODES.Eng_Full
                        ELSE (IF GC_APPLANG = "1" 
                                 THEN CODES.Frn_Full
                                 ELSE CODES.Arb_Full)).
     END.
     ELSE DO:
        ASSIGN CODES.WordIndex = "".
     END.    
  END.
  RELEASE CODES.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Code MAIN-Dialog
ON LEAVE OF LC_Code IN FRAME MAIN-Dialog /* Code */
DO:
  FIND CODES WHERE CODES.Tbl_Name = PC_Table
               AND CODES.Code = LC_Code:SCREEN-VALUE NO-LOCK NO-ERROR.
  IF AVAILABLE CODES THEN DO:
     MESSAGE "Code Already Exists in Table" SKIP
             TABLES.Tbl_Desc
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  IF TRIM(LC_Code:SCREEN-VALUE) = "" THEN DO:
     MESSAGE "Code is Mandatory! - Please Retry."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-Dialog 


/* ***************************  Main Block  *************************** */
FIND TABLES WHERE TABLES.Tbl_Name = PC_Table NO-LOCK NO-ERROR.
IF NOT AVAILABLE TABLES THEN RETURN "ERROR".
ASSIGN LC_Tbl_Desc = TABLES.Tbl_Desc.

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
   IF PC_Action = "Add" THEN DO:
      ASSIGN LC_Code = ""
             LC_Arb_Full  = ""
             LC_Arb_Short = ""
             LC_Eng_Full  = ""
             LC_Eng_Short = ""
             LC_Frn_Full  = ""
             LC_Frn_Short = "".
   END.
   ELSE DO:
      FIND CODES WHERE CODES.Tbl_Name = PC_Table
                   AND CODES.Code     = PC_Code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CODES THEN RETURN "ERROR".
      ASSIGN LC_Code      = CODES.Code
             LC_Arb_Full  = CODES.Arb_Full
             LC_Arb_Short = CODES.Arb_Short
             LC_Eng_Full  = CODES.Eng_Full
             LC_Eng_Short = CODES.Eng_Short
             LC_Frn_Full  = CODES.Frn_Full
             LC_Frn_Short = CODES.Frn_Short.
   END.
   RUN enable_UI.
   RUN SetFormat.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-Dialog _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-Dialog.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-Dialog _DEFAULT-ENABLE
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
  DISPLAY LC_Tbl_Desc LC_Code LC_HdrFUll LC_Eng_Full LC_Frn_Full LC_Arb_Full 
      WITH FRAME MAIN-Dialog.
  ENABLE LC_Eng_Full LC_Frn_Full LC_Arb_Full Btn_OK Btn_Cancel 
      WITH FRAME MAIN-Dialog.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-Dialog}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFormat MAIN-Dialog 
PROCEDURE SetFormat :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-Dialog:
   ASSIGN LC_Code:FORMAT      = TABLES.Picture
          LC_Eng_Full:FORMAT  = "X(" + TRIM(STRING(TABLES.Full_Len,">>9"))  + ")"
          LC_Eng_Short:FORMAT = "X(" + TRIM(STRING(TABLES.Short_Len,">>9")) + ")"
          LC_Frn_Full:FORMAT  = LC_Eng_Full:FORMAT
          LC_Frn_Short:FORMAT = LC_Eng_Short:FORMAT
          LC_Arb_Full:FORMAT  = LC_Eng_Full:FORMAT
          LC_Arb_Short:FORMAT = LC_Eng_Short:FORMAT.
   IF SUBSTR(PC_Table,1,5) <> "_FLD-" THEN DO:
      ENABLE {&LIST-3}.
      DISPLAY {&LIST-4}
              LC_Tbl_Desc.
   END.
   IF PC_Action = "ADD" THEN DO:
      ENABLE LC_Code.
      APPLY "ENTRY" TO LC_Code.
   END.
   ELSE DO:
      APPLY "ENTRY" TO LC_Eng_Full.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


