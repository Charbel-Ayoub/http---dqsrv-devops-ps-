&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\util\OpnExcel.w
  Description: Open Excel File
------------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER cFileName  AS CHAR NO-UNDO.
&ELSE
DEF VAR cFileName  AS CHAR NO-UNDO.
cFileName = GC_Dir + "XBNC-Ofr.doc".
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR lWait      AS LOG   NO-UNDO.
DEF VAR LI_Work    AS INT   NO-UNDO.
DEF VAR lFileFound AS LOG   NO-UNDO.

{incl\WordDef.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Close 
&Scoped-Define DISPLAYED-OBJECTS LC_FileName LC_CoName LC_User LD_Today ~
LC_Header 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetInsName Dialog-Frame 
FUNCTION GetInsName RETURNS CHARACTER
( PI_PIN AS INT, PC_Name AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Close AUTO-END-KEY 
     IMAGE-UP FILE "icons\close":U
     LABEL "Close" 
     SIZE 7.2 BY 1.57 TOOLTIP "Exit"
     FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons\word":U
     LABEL "Open" 
     SIZE 7 BY 1.57 TOOLTIP "Open File"
     FONT 4.

DEFINE VARIABLE LC_CoName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Site" 
      VIEW-AS TEXT 
     SIZE 50 BY .62
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_FileName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Document" 
      VIEW-AS TEXT 
     SIZE 66.4 BY .62
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "is Waiting for you..." 
     LABEL "Process" 
      VIEW-AS TEXT 
     SIZE 49.8 BY .62
     BGCOLOR 9 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 30 BY .62
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 25 BY .62
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     B_Open AT ROW 3.95 COL 64.6
     B_Close AT ROW 3.95 COL 72.2
     LC_FileName AT ROW 1.29 COL 10.6 COLON-ALIGNED
     LC_CoName AT ROW 2.1 COL 10.6 COLON-ALIGNED
     LC_User AT ROW 2.86 COL 10.6 COLON-ALIGNED
     LD_Today AT ROW 3.67 COL 10.6 COLON-ALIGNED
     LC_Header AT ROW 4.57 COL 10.6 COLON-ALIGNED
     SPACE(17.59) SKIP(0.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         BGCOLOR 9 FGCOLOR 8 
         TITLE "Viewing Word Document...".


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

/* SETTINGS FOR FILL-IN LC_CoName IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FileName IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_User IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME Dialog-Frame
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
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Viewing Word Document... */
DO:
   APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open Dialog-Frame
ON CHOOSE OF B_Open IN FRAME Dialog-Frame /* Open */
DO:
   IF NOT lFileFound THEN DO:
      RUN OpenFile.
   END.
   IF lFileFound THEN DO:
      RUN CallWord.
      lFileFound = no.
   END.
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
   ASSIGN LC_FileName = cFileName
          LC_User = GC_UserID
          LC_Header = "is Waiting for you " + GC_UserID + "..."
          LC_CoName = GC_CoName
          LD_Today  = TODAY
          lFileFound = yes
          lWait = no.
   RUN enable_UI.
   IF cFileName = "" THEN DO:
      ASSIGN lFileFound = no
             lWait = yes.
   END.
   ELSE DO:
      IF SEARCH(LC_FileName) = ? THEN DO:
         ASSIGN LC_FileName = LC_FileName + " NOT FOUND!"
                lWait = yes
                lFileFound = no.
         DISPLAY LC_FileName WITH FRAME {&FRAME-NAME}.
      END.
   END.
   IF NOT lWait THEN DO:
      RUN CallWord.
      LEAVE MAIN-BLOCK.      
   END.
   WAIT-FOR CHOOSE OF B_Close.
END.
RUN disable_UI.

{\dqprog\incl\OpnWord.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallWord Dialog-Frame 
PROCEDURE CallWord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWorkFile AS CHAR   NO-UNDO.
DEF VAR lReadOnly AS LOG    NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LC_Header = "Waiting for Word, Please Wait..."
          cWorkFile = GC_Dir + "WordCopy.doc"
          lReadOnly = no.
   DISPLAY LC_Header.
   OS-COPY VALUE(LC_FileName) VALUE(cWorkFile).
   LI_Work = OS-ERROR.
   IF LI_Work <> 0 THEN DO:
      lReadOnly = yes.
      MESSAGE "Could Not Create a Copy of" LC_FileName SKIP
              "on:" cWorkFile SKIP(1)
              "Error:" LI_Work SKIP(1)
              "File will be Openned in READ-ONLY" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   RUN OpenMSWord (LC_FileName, "Copy of: " + LC_FileName, lReadOnly).
   ASSIGN LC_Header:SCREEN-VALUE = ""
          LC_Header:VISIBLE = no
          THIS-PROCEDURE:CURRENT-WINDOW = FRAME Dialog-Frame:PARENT.
   IF NOT lReadOnly THEN DO:
      OS-DELETE VALUE(cWorkFile).
   END.
   APPLY "ENTRY" TO FRAME Dialog-Frame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY LC_FileName LC_CoName LC_User LD_Today LC_Header 
      WITH FRAME Dialog-Frame.
  ENABLE B_Open B_Close 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenFile Dialog-Frame 
PROCEDURE OpenFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR OK_Pressed AS LOG        NO-UNDO.
DO WITH FRAME Dialog-Frame:
   SYSTEM-DIALOG GET-FILE LC_FileName
                 TITLE "Choose Word Document to view"
                 FILTERS "Word documents (*.doc)"  "*.doc"
                 INITIAL-FILTER 1
                 /* INITIAL-DIR DirName
                    RETURN-TO-START-DIR */
                 DEFAULT-EXTENSION "*.doc"
                 MUST-EXIST
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN ERROR.
   ASSIGN LC_FileName = LC(LC_FileName)
          lFileFound  = no.
   IF LC_FileName <> "" THEN DO:
      IF SEARCH(LC_FileName) = ? THEN RETURN "ERROR".
      lFileFound = yes.
      DISPLAY LC_FileName WITH FRAME Dialog-Frame.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetInsName Dialog-Frame 
FUNCTION GetInsName RETURNS CHARACTER
( PI_PIN AS INT, PC_Name AS CHAR) :

  DEF VAR LC_InsName AS CHAR NO-UNDO.
  IF PI_PIN > 0 THEN DO:
     FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN
        ASSIGN LC_InsName = "*** PIN Not Found ***".
     ELSE
        ASSIGN LC_InsName = PERSONS.Family + ", " +
                            PERSONS.FirstName + 
                            (IF PERSONS.Father <> "" 
                                THEN (" " + PERSONS.Father) ELSE "") +
                            (IF PERSONS.Maiden <> "" 
                                THEN " (" + PERSONS.Maiden + ")" ELSE "").
  END.
  ELSE DO:
     ASSIGN LC_InsName = ENTRY(3,PC_Name,"|") + ", " +
                         ENTRY(1,PC_Name,"|") + 
                         (IF ENTRY(2,PC_Name,"|") <> "" 
                             THEN (" " + ENTRY(2,PC_Name,"|")) ELSE "") +
                         (IF ENTRY(4,PC_Name,"|") <> "" 
                             THEN " (" + ENTRY(4,PC_Name,"|") + ")" ELSE "").
  END.
  RETURN LC_InsName.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


