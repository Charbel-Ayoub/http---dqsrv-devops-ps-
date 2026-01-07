&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: insur\tech\PSection.w
Description: Product Strategy Section Update
 Parameters: Input  CODES-REC
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER CODES-REC AS RECID NO-UNDO.
DEF OUTPUT PARAMETER LL_Cancel AS LOG   NO-UNDO.
&ELSE
DEF VAR CODES-REC AS RECID NO-UNDO.
DEF VAR LL_Cancel AS LOG   NO-UNDO.
FIND FIRST CODES WHERE CODES.Tbl_Name = "_MVI-UW" NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN RETURN "ERROR".
ASSIGN CODES-REC = RECID(CODES).
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_Work AS CHAR NO-UNDO.

DEF BUFFER B-CODES FOR CODES.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define FIELDS-IN-QUERY-Main-Dlg CODES.Code CODES.Frn_Short ~
CODES.Eng_Full CODES.Eng_Short 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Main-Dlg CODES.Code CODES.Frn_Short ~
CODES.Eng_Full CODES.Eng_Short 
&Scoped-define ENABLED-TABLES-IN-QUERY-Main-Dlg CODES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Main-Dlg CODES

&Scoped-define FIELD-PAIRS-IN-QUERY-Main-Dlg~
 ~{&FP1}Code ~{&FP2}Code ~{&FP3}~
 ~{&FP1}Frn_Short ~{&FP2}Frn_Short ~{&FP3}~
 ~{&FP1}Eng_Full ~{&FP2}Eng_Full ~{&FP3}~
 ~{&FP1}Eng_Short ~{&FP2}Eng_Short ~{&FP3}
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH CODES SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg CODES
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg CODES


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CODES.Code CODES.Frn_Short CODES.Eng_Full ~
CODES.Eng_Short 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Code ~{&FP2}Code ~{&FP3}~
 ~{&FP1}Frn_Short ~{&FP2}Frn_Short ~{&FP3}~
 ~{&FP1}Eng_Full ~{&FP2}Eng_Full ~{&FP3}~
 ~{&FP1}Eng_Short ~{&FP2}Eng_Short ~{&FP3}
&Scoped-define ENABLED-TABLES CODES
&Scoped-define FIRST-ENABLED-TABLE CODES
&Scoped-Define ENABLED-OBJECTS LC_Type Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS CODES.Code CODES.Frn_Short CODES.Eng_Full ~
CODES.Eng_Short 
&Scoped-Define DISPLAYED-OBJECTS LC_Type 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 12 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 12 BY 1.14 TOOLTIP "Save"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Type AS CHARACTER FORMAT "X(256)":U INITIAL "Loading" 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Loading","Rate %","Rate/mil","Premium","Amount/Nbr","Parameters" 
     SIZE 28 BY 1 TOOLTIP "Select Section Type"
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     CODES.Code AT ROW 1.24 COL 17.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Section Code"
          VIEW-AS FILL-IN 
          SIZE 11.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CODES.Frn_Short AT ROW 1.24 COL 70.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Section ID"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          FGCOLOR 1 
     CODES.Eng_Full AT ROW 2.48 COL 17.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Section Name" FORMAT "X(65)"
          VIEW-AS FILL-IN 
          SIZE 63 BY 1.05
          FGCOLOR 1 FONT 4
     LC_Type AT ROW 3.76 COL 17.2 COLON-ALIGNED HELP
          "Section Type"
     CODES.Eng_Short AT ROW 5.05 COL 17.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Format"
          VIEW-AS FILL-IN 
          SIZE 28 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     Btn_OK AT ROW 6.48 COL 32
     Btn_Cancel AT ROW 6.48 COL 45
     SPACE(31.19) SKIP(0.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Product Strategy Section":L.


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

/* SETTINGS FOR FILL-IN CODES.Code IN FRAME Main-Dlg
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN CODES.Eng_Full IN FRAME Main-Dlg
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN CODES.Eng_Short IN FRAME Main-Dlg
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN CODES.Frn_Short IN FRAME Main-Dlg
   EXP-LABEL                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.CODES"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* OK */
DO:
   ASSIGN LL_Cancel = no
          CODES.Code
          CODES.Frn_Short
          CODES.Eng_Full
          CODES.Repl_With = LC_Type
          CODES.Eng_Short.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Code Main-Dlg
ON LEAVE OF CODES.Code IN FRAME Main-Dlg /* Section Code */
DO:
   ASSIGN LC_Work = CAPS({&SELF-NAME}:SCREEN-VALUE)
          LC_Work = REPLACE(LC_WORK," ","")
          {&SELF-NAME}:SCREEN-VALUE = LC_Work.
   IF LC_Work = "" THEN DO:
      MESSAGE "Section Code is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF LENGTH(TRIM(LC_Work)) <> 3 THEN DO:
      MESSAGE "Section Code must be 3 Characters"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   FIND B-CODES WHERE B-CODES.Tbl_Name = CODES.Tbl_Name
                  AND B-CODES.Code     = LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE B-CODES THEN DO:
      MESSAGE "Section Code Already Exists with Description of" SKIP
              B-CODES.Eng_Full
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Eng_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Full Main-Dlg
ON LEAVE OF CODES.Eng_Full IN FRAME Main-Dlg /* Section Name */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Section Description is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Eng_Short
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Short Main-Dlg
ON LEAVE OF CODES.Eng_Short IN FRAME Main-Dlg /* Format */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = CAPS({&SELF-NAME}:SCREEN-VALUE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Frn_Short
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Frn_Short Main-Dlg
ON LEAVE OF CODES.Frn_Short IN FRAME Main-Dlg /* Section ID */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = CAPS({&SELF-NAME}:SCREEN-VALUE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type Main-Dlg
ON RETURN OF LC_Type IN FRAME Main-Dlg /* Type */
DO:
   APPLY "VALUE-CHANGED" TO SELF.
   IF LC_Type = "Parameters"
      THEN APPLY "ENTRY" TO Btn_OK.
      ELSE APPLY "ENTRY" TO CODES.Eng_Short.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type Main-Dlg
ON VALUE-CHANGED OF LC_Type IN FRAME Main-Dlg /* Type */
DO:
   ASSIGN {&SELF-NAME}.
   IF LC_Type <> "Parameters" THEN 
      ASSIGN CODES.Eng_Short:SENSITIVE = yes.
   ELSE
      ASSIGN CODES.Eng_Short:SENSITIVE = no
             CODES.Eng_Short:SCREEN-VALUE = "X(5)".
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
   FIND CODES WHERE RECID(CODES) = CODES-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN RETURN "ERROR".
   ASSIGN LC_Type   = CODES.Repl_With
          LL_Cancel = yes.
   RUN enable_UI.
   ASSIGN CODES.Code:SENSITIVE = (CODES.Code = "")
          CODES.Eng_Short:SENSITIVE = (LC_Type <> "Parameters").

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
  DISPLAY LC_Type 
      WITH FRAME Main-Dlg.
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Code CODES.Frn_Short CODES.Eng_Full CODES.Eng_Short 
      WITH FRAME Main-Dlg.
  ENABLE CODES.Code CODES.Frn_Short CODES.Eng_Full LC_Type CODES.Eng_Short 
         Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


