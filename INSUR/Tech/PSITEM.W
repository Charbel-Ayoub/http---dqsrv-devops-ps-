&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: insur\tech\PSItem.w
Description: Product Strategy Section Item Update
 Parameters: Input  CODES-REC
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT  PARAMETER PC_ProdKey AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER PC_Section AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER CODES-REC  AS RECID NO-UNDO.
DEF OUTPUT PARAMETER LL_Cancel  AS LOG   NO-UNDO.
&ELSE
DEF VAR PC_ProdKey AS CHAR  INIT "_MVI-UW" NO-UNDO.
DEF VAR PC_Section AS CHAR  INIT "A01"     NO-UNDO.
DEF VAR CODES-REC  AS RECID NO-UNDO.
DEF VAR LL_Cancel  AS LOG   NO-UNDO.
FIND FIRST CODES WHERE CODES.Tbl_Name = PC_ProdKey
                   AND CODES.Code BEGINS PC_Section + "-DTFTR"
                   AND NOT CODES.Code_Status NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN RETURN "ERROR".
ASSIGN CODES-REC = RECID(CODES).
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR LL_WORK AS LOG  NO-UNDO.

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
&Scoped-define FIELDS-IN-QUERY-Main-Dlg CODES.Eng_Full CODES.Repl_With ~
CODES.Eng_Short CODES.Frn_Short CODES.Arb_Short CODES.Arb_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Main-Dlg CODES.Eng_Full ~
CODES.Repl_With CODES.Eng_Short CODES.Frn_Short CODES.Arb_Short ~
CODES.Arb_Full 
&Scoped-define ENABLED-TABLES-IN-QUERY-Main-Dlg CODES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Main-Dlg CODES

&Scoped-define FIELD-PAIRS-IN-QUERY-Main-Dlg~
 ~{&FP1}Eng_Full ~{&FP2}Eng_Full ~{&FP3}~
 ~{&FP1}Eng_Short ~{&FP2}Eng_Short ~{&FP3}~
 ~{&FP1}Frn_Short ~{&FP2}Frn_Short ~{&FP3}~
 ~{&FP1}Arb_Short ~{&FP2}Arb_Short ~{&FP3}~
 ~{&FP1}Arb_Full ~{&FP2}Arb_Full ~{&FP3}
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH CODES SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg CODES
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg CODES


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CODES.Eng_Full CODES.Repl_With ~
CODES.Eng_Short CODES.Frn_Short CODES.Arb_Short CODES.Arb_Full 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Eng_Full ~{&FP2}Eng_Full ~{&FP3}~
 ~{&FP1}Eng_Short ~{&FP2}Eng_Short ~{&FP3}~
 ~{&FP1}Frn_Short ~{&FP2}Frn_Short ~{&FP3}~
 ~{&FP1}Arb_Short ~{&FP2}Arb_Short ~{&FP3}~
 ~{&FP1}Arb_Full ~{&FP2}Arb_Full ~{&FP3}
&Scoped-define ENABLED-TABLES CODES
&Scoped-define FIRST-ENABLED-TABLE CODES
&Scoped-Define ENABLED-OBJECTS LC_Code Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS CODES.Eng_Full CODES.Repl_With ~
CODES.Eng_Short CODES.Frn_Short CODES.Arb_Short CODES.Arb_Full 
&Scoped-Define DISPLAYED-OBJECTS LC_Section LC_SecName LC_Type LC_Code 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.14 TOOLTIP "Save"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Type AS CHARACTER FORMAT "X(256)":U INITIAL "Loading" 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Loading","Rate %","Rate/mil","Premium","Amount/Nbr","Parameters" 
     SIZE 28 BY 1 TOOLTIP "Section Type"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Code AS CHARACTER FORMAT "X(20)" 
     LABEL "Item Code" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_SecName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 58.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Section AS CHARACTER FORMAT "X(256)":U 
     LABEL "Section" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_Section AT ROW 1.19 COL 17 COLON-ALIGNED
     LC_SecName AT ROW 1.19 COL 26.8 COLON-ALIGNED NO-LABEL
     LC_Type AT ROW 2.43 COL 17 COLON-ALIGNED HELP
          "Section Type"
     LC_Code AT ROW 3.95 COL 17 COLON-ALIGNED HELP
          "Enter Item Code" DEBLANK  AUTO-RETURN 
     CODES.Eng_Full AT ROW 5.19 COL 17 COLON-ALIGNED HELP
          "Section Name or Subject" DEBLANK  AUTO-RETURN 
          LABEL "Description" FORMAT "X(60)"
          VIEW-AS FILL-IN 
          SIZE 67.4 BY 1.05
          FGCOLOR 1 FONT 4
     CODES.Repl_With AT ROW 6.48 COL 19 HELP
          "Select Item Type" NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "&Decimal", "D":U,
"&Character", "C":U,
"Combo-&Box", "CB":U,
"&Not Applicable", ""
          SIZE 18.2 BY 3.71 TOOLTIP "Select Item Type"
          FGCOLOR 1 FONT 4
     CODES.Eng_Short AT ROW 6.48 COL 56.4 COLON-ALIGNED HELP
          "Parameter Format" DEBLANK  AUTO-RETURN 
          LABEL "Format" FORMAT "X(20)"
          VIEW-AS FILL-IN 
          SIZE 28 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Frn_Short AT ROW 10.38 COL 17 COLON-ALIGNED HELP
          "Enter Comma-separated List Items" DEBLANK  AUTO-RETURN 
          LABEL "List Items" FORMAT "X(100)"
          VIEW-AS FILL-IN 
          SIZE 67.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Arb_Short AT ROW 11.62 COL 17 COLON-ALIGNED HELP
          "Enter Corrsponding Comma-separated Codes for above items" DEBLANK  AUTO-RETURN 
          LABEL "Code Items" FORMAT "X(50)"
          VIEW-AS FILL-IN 
          SIZE 67.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CODES.Arb_Full AT ROW 12.86 COL 17 COLON-ALIGNED HELP
          "Enter Condition to Edit Item at Runtime" DEBLANK  AUTO-RETURN 
          LABEL "Condition" FORMAT "X(40)"
          VIEW-AS FILL-IN 
          SIZE 67.2 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     Btn_OK AT ROW 14.29 COL 29.4
     Btn_Cancel AT ROW 14.29 COL 47
     SPACE(27.19) SKIP(0.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Product Strategy Section's Item":L.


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

/* SETTINGS FOR FILL-IN CODES.Arb_Full IN FRAME Main-Dlg
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
/* SETTINGS FOR FILL-IN CODES.Arb_Short IN FRAME Main-Dlg
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
/* SETTINGS FOR FILL-IN CODES.Eng_Full IN FRAME Main-Dlg
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
/* SETTINGS FOR FILL-IN CODES.Eng_Short IN FRAME Main-Dlg
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
/* SETTINGS FOR FILL-IN CODES.Frn_Short IN FRAME Main-Dlg
   EXP-LABEL EXP-FORMAT EXP-HELP                                        */
/* SETTINGS FOR FILL-IN LC_SecName IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Section IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX LC_Type IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET CODES.Repl_With IN FRAME Main-Dlg
   EXP-HELP                                                             */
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

&Scoped-define SELF-NAME CODES.Arb_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Arb_Full Main-Dlg
ON LEAVE OF CODES.Arb_Full IN FRAME Main-Dlg /* Condition */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = CAPS({&SELF-NAME}:SCREEN-VALUE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Arb_Short
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Arb_Short Main-Dlg
ON LEAVE OF CODES.Arb_Short IN FRAME Main-Dlg /* Code Items */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = CAPS({&SELF-NAME}:SCREEN-VALUE).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* OK */
DO:
   ASSIGN LC_Code
          CODES.Code = LC_Section + "-" + LC_Code
          CODES.Eng_Full
          CODES.Eng_Short
          CODES.Frn_Short
          CODES.Arb_Full
          CODES.Arb_Short
          CODES.Repl_With
          LL_Cancel = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CODES.Eng_Full
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Eng_Full Main-Dlg
ON LEAVE OF CODES.Eng_Full IN FRAME Main-Dlg /* Description */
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


&Scoped-define SELF-NAME LC_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Code Main-Dlg
ON LEAVE OF LC_Code IN FRAME Main-Dlg /* Item Code */
DO:
   ASSIGN LC_Work = CAPS({&SELF-NAME}:SCREEN-VALUE)
          LC_WORK = REPLACE(LC_WORK, " ", "")
          {&SELF-NAME}:SCREEN-VALUE = LC_Work.
   IF LC_Work = "" THEN DO:
      MESSAGE "Item Code is Mandatory"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   FIND B-CODES WHERE B-CODES.Tbl_Name = PC_ProdKey
                  AND B-CODES.Code     = LC_Section + "-" + LC_Work NO-LOCK NO-ERROR.
   IF AVAILABLE B-CODES THEN DO:
      MESSAGE "Item Already Exists with Description of" SKIP
              B-CODES.Eng_Full
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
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


&Scoped-define SELF-NAME CODES.Repl_With
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Repl_With Main-Dlg
ON RETURN OF CODES.Repl_With IN FRAME Main-Dlg /* Replace */
DO:
   APPLY "VALUE-CHANGED" TO SELF.
   APPLY "ENTRY" TO CODES.Eng_Short.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CODES.Repl_With Main-Dlg
ON VALUE-CHANGED OF CODES.Repl_With IN FRAME Main-Dlg /* Replace */
DO:
   ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   IF LC_Work = "CB" THEN
      ASSIGN CODES.Frn_Short:SENSITIVE    = yes
             CODES.Frn_Short:SCREEN-VALUE = CODES.Frn_Short
             CODES.Arb_Short:SENSITIVE    = yes
             CODES.Arb_Short:SCREEN-VALUE = CODES.Arb_Short.
   ELSE
      ASSIGN CODES.Frn_Short:SENSITIVE    = no
             CODES.Frn_Short:SCREEN-VALUE = ""
             CODES.Arb_Short:SENSITIVE    = no
             CODES.Arb_Short:SCREEN-VALUE = "".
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
   FIND B-CODES WHERE B-CODES.Tbl_Name = PC_ProdKey
                  AND B-CODES.Code     = PC_Section
                  AND B-CODES.Code_Status NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-CODES THEN DO:
      MESSAGE "Section " + PC_Section + " Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_Section = B-CODES.Code
          LC_Type    = B-CODES.Repl_With
          LC_SecName = B-CODES.Eng_Full.
   FIND CODES WHERE RECID(CODES) = CODES-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Record ID: " + TRIM(STRING(CODES-REC,">>>>>>>>>>9")) +
              " Not Found!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_Code        = SUBSTR(CODES.Code,5)
          LC_Code:FORMAT = B-CODES.Eng_Short
          LC_Code:HELP   = "Enter Item Code as " + B-CODES.Eng_Short
          LL_Cancel      = yes.
   RUN enable_UI.
   ASSIGN LC_Code:SENSITIVE = (LC_Code = "")
          CODES.Eng_Short:SENSITIVE = (LC_Type = "Parameters")   /* Format */
          CODES.Frn_Short:SENSITIVE = CODES.Eng_Short:SENSITIVE  
                                      AND CODES.Repl_With = "CB" /* LIST-ITEMS */
          CODES.Arb_Short:SENSITIVE = CODES.Eng_Short:SENSITIVE  
                                      AND CODES.Repl_With = "CB" /* CODE-ITEMS */
          CODES.Arb_Full:SENSITIVE  = CODES.Eng_Short:SENSITIVE  /* Condition  */
          CODES.Repl_With:SENSITIVE = CODES.Eng_Short:SENSITIVE. /* Type */
   IF LC_Type = "Parameters"
      THEN LL_WORK = CODES.Repl_With:DISABLE("Not Applicable").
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
  DISPLAY LC_Section LC_SecName LC_Type LC_Code 
      WITH FRAME Main-Dlg.
  IF AVAILABLE CODES THEN 
    DISPLAY CODES.Eng_Full CODES.Repl_With CODES.Eng_Short CODES.Frn_Short 
          CODES.Arb_Short CODES.Arb_Full 
      WITH FRAME Main-Dlg.
  ENABLE LC_Code CODES.Eng_Full CODES.Repl_With CODES.Eng_Short CODES.Frn_Short 
         CODES.Arb_Short CODES.Arb_Full Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


