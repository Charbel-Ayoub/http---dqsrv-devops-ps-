&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

         File: incur\claims\WordIndx.w
  Description: Recreate Claims Word Index
       Author: Nabil Salloum
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
DEF VAR LL_Stopped AS LOG  NO-UNDO.
DEF VAR LL_Started AS LOG  NO-UNDO.

DEF BUFFER B-CLAIMS FOR CLAIMS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CLAIMS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
CLAIMS.Product +  "/"  +  TRIM(String(CLAIMS.Policy_No,">>>>>>>9")) ~
CLAIMS.Src_of_Bus CLAIMS.ClaimStatus 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CLAIMS NO-LOCK ~
    BY CLAIMS.Product
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CLAIMS NO-LOCK ~
    BY CLAIMS.Product.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CLAIMS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CLAIMS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CLAIMS.Claimants CLAIMS.ClaimDesc 
&Scoped-define ENABLED-TABLES CLAIMS
&Scoped-define FIRST-ENABLED-TABLE CLAIMS
&Scoped-Define ENABLED-OBJECTS MAIN-BRW LC_Words Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS CLAIMS.Claimants CLAIMS.ClaimDesc 
&Scoped-define DISPLAYED-TABLES CLAIMS
&Scoped-define FIRST-DISPLAYED-TABLE CLAIMS
&Scoped-Define DISPLAYED-OBJECTS LC_Words 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 CLAIMS.Sub_Journal CLAIMS.ClaimYear CLAIMS.ClaimNo ~
CLAIMS.Product CLAIMS.Policy_No 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Close" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Create Claims Word Index" 
     SIZE 39 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_Words AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 63 BY 3.57
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      CLAIMS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      CLAIMS.Product +  "/"  +  TRIM(String(CLAIMS.Policy_No,">>>>>>>9")) COLUMN-LABEL " Policy  No." FORMAT "X(17)":U
      CLAIMS.Src_of_Bus COLUMN-LABEL "Src" FORMAT " X(1)":U
      CLAIMS.ClaimStatus COLUMN-LABEL "St" FORMAT "X(1)":U WIDTH 2.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 28.8 BY 14.71 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 1.24 COL 1.6
     CLAIMS.Claimants AT ROW 1.24 COL 31 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 62.8 BY 3.62 TOOLTIP "CLaimants"
          BGCOLOR 15 FGCOLOR 4 
     CLAIMS.ClaimDesc AT ROW 5 COL 31 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 62.8 BY 3.62 TOOLTIP "Description"
          BGCOLOR 15 FGCOLOR 1 
     LC_Words AT ROW 8.86 COL 31 NO-LABEL
     CLAIMS.Sub_Journal AT ROW 12.57 COL 43.4 COLON-ALIGNED
          LABEL "Claim"
          VIEW-AS FILL-IN 
          SIZE 5.8 BY 1
          BGCOLOR 8 FGCOLOR 4 
     CLAIMS.ClaimYear AT ROW 12.57 COL 49.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1
          BGCOLOR 8 FGCOLOR 4 
     CLAIMS.ClaimNo AT ROW 12.57 COL 57.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 16.4 BY 1
          BGCOLOR 8 FGCOLOR 4 
     CLAIMS.Product AT ROW 13.67 COL 43.4 COLON-ALIGNED
          LABEL "Policy no"
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1
          BGCOLOR 8 FGCOLOR 1 
     CLAIMS.Policy_No AT ROW 13.67 COL 53.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          BGCOLOR 8 FGCOLOR 1 
     Btn_OK AT ROW 14.81 COL 31.2
     Btn_Cancel AT ROW 14.81 COL 79
     SPACE(0.79) SKIP(0.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Creating Claims Word Index"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       CLAIMS.Claimants:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       CLAIMS.ClaimDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.ClaimNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       CLAIMS.ClaimNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.ClaimYear IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       CLAIMS.ClaimYear:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LC_Words:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.Policy_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       CLAIMS.Policy_No:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.Product IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       CLAIMS.Product:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLAIMS.Sub_Journal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       CLAIMS.Sub_Journal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CLAIMS"
     _OrdList          = "ims.CLAIMS.Product|yes"
     _FldNameList[1]   > "_<CALC>"
"CLAIMS.Product +  ""/""  +  TRIM(String(CLAIMS.Policy_No,"">>>>>>>9""))" " Policy  No." "X(17)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CLAIMS.Src_of_Bus
"CLAIMS.Src_of_Bus" "Src" " X(1)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CLAIMS.ClaimStatus
"CLAIMS.ClaimStatus" "St" ? "character" ? ? ? ? ? ? no ? no no "2.6" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Creating Claims Word Index */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Close */
DO:
   IF LL_Started THEN DO:
      LL_Stopped = yes.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Create Claims Word Index */
DO:
   RUN BuildWord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLAIMS THEN DO:
      ASSIGN LC_Words = CLAIMS.WordIdx.
      DISPLAY CLAIMS.ClaimDesc
              CLAIMS.Claimants
              LC_Words
         WITH FRAME MAIN-FRAME.
   /* RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
      DISPLAY LC_Words
         WITH FRAME MAIN-FRAME. */
   END.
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
   ASSIGN LL_Started = no.
   RUN enable_UI.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BuildWord MAIN-FRAME 
PROCEDURE BuildWord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Started = yes 
          LL_Stopped = no
          Btn_OK:SENSITIVE = no.
   FOR EACH CLAIMS USE-INDEX CLMOFFICIAL NO-LOCK:
       DISPLAY {&LIST-5} WITH FRAME MAIN-FRAME.
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       
       FIND B-CLAIMS OF CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE B-CLAIMS THEN DO:
          RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
          ASSIGN B-CLAIMS.WordIdx = LC_Words.
          FIND B-CLAIMS OF CLAIMS NO-LOCK NO-ERROR.
       END.
       
   END.
   ASSIGN LL_Started = no
          Btn_OK:SENSITIVE = yes.
   IF LL_Stopped THEN DO:
      MESSAGE "Index Creation was Not Completed!"
         VIEW-AS ALERT-BOX WARNING.
   END.
   ELSE DO:
      MESSAGE "Index Creation Normally Completed!"
         VIEW-AS ALERT-BOX WARNING.
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LC_Words 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE CLAIMS THEN 
    DISPLAY CLAIMS.Claimants CLAIMS.ClaimDesc 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW CLAIMS.Claimants CLAIMS.ClaimDesc LC_Words Btn_OK Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

