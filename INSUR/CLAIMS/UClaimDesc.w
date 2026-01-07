&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CLAIMS FOR ims.CLAIMS.
DEFINE TEMP-TABLE T-DATA NO-UNDO LIKE ims.CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\claims\UMedIdx.w
  Description: Update MedIndex
------------------------------------------------------------------------*/
{incl\sysvar.i}

DEF PARAMETER BUFFER CLAIMS FOR CLAIMS.
DEF INPUT PARAMETER P_Action AS CHAR NO-UNDO.

DEF VAR pClaimIndex  AS CHAR NO-UNDO.
DEF VAR cDescription AS CHAR NO-UNDO.
DEF VAR LL_CanEdit   AS LOG  NO-UNDO.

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
&Scoped-define INTERNAL-TABLES T-DATA

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-DATA.Frn_Full T-DATA.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-DATA.Eng_Full 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-DATA
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-DATA
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-DATA NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-DATA NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-DATA
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-DATA


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW cNotes B_Done B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS cNotes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.14.

DEFINE BUTTON B_Done 
     LABEL "Save" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 53.8 BY 4
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-DATA SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-DATA.Frn_Full COLUMN-LABEL "Data Item" FORMAT "X(20)":U
            WIDTH 23 COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 8
      T-DATA.Eng_Full COLUMN-LABEL "Value" FORMAT "X(40)":U WIDTH 41.6
  ENABLE
      T-DATA.Eng_Full
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 69.8 BY 11.48
         BGCOLOR 15 FGCOLOR 1  EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 1.24 COL 1.4 HELP
          "Medical Index Entry"
     cNotes AT ROW 12.86 COL 1.4 NO-LABEL
     B_Done AT ROW 14.43 COL 55.8
     B_Cancel AT ROW 15.71 COL 55.8
     SPACE(1.19) SKIP(0.24)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Claim Detailed Description".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CLAIMS B "?" ? ims CLAIMS
      TABLE: T-DATA T "?" NO-UNDO ims CODES
   END-TABLES.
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
       cNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-DATA"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-DATA.Frn_Full
"T-DATA.Frn_Full" "Data Item" "X(20)" "character" 8 1 ? ? ? ? no ? no no "23" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-DATA.Eng_Full
"T-DATA.Eng_Full" "Value" ? "character" ? ? ? ? ? ? yes ? no no "41.6" yes no no "U" "" ""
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
ON END-ERROR OF FRAME MAIN-FRAME /* Claim Detailed Description */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Claim Detailed Description */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Save */
DO:
   RUN UpdateIndex.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-DATA THEN DO:
      ASSIGN cNotes = T-DATA.Arb_Full.
      DISPLAY cNotes WITH FRAME MAIN-FRAME.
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
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.

   RUN enable_UI.
   IF NOT LL_CanEdit THEN DO:
      ASSIGN T-DATA.Eng_Full:READ-ONLY IN BROWSE MAIN-BRW = yes
             B_Done:VISIBLE = no
             B_Cancel:LABEL = "Close".
   END.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF B_Done
         OR CHOOSE OF B_Cancel.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY cNotes 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW cNotes B_Done B_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR nEntries  AS INT  NO-UNDO.
DEF VAR i         AS INT  NO-UNDO.
DEF VAR cKey      AS CHAR NO-UNDO.
DEF VAR cCode     AS CHAR NO-UNDO.
DEF VAR cObjID    AS CHAR NO-UNDO.
DEF VAR cToken    AS CHAR NO-UNDO.
DEF VAR cValue    AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_CanEdit = (P_Action <> "View") OR GL_Develop
          i = INDEX(CLAIMS.ClaimDesc, "[CLMOBJ]").
   IF i > 0 THEN DO:
      ASSIGN pClaimIndex = SUBSTR(CLAIMS.ClaimDesc, i + 8).
      IF i > 1 THEN DO:
         cDescription = SUBSTR(CLAIMS.ClaimDesc, 1, (i - 1)).
      END.
   END.
   ELSE DO:
      ASSIGN pClaimIndex = ""
             cDescription = CLAIMS.ClaimDesc.
   END.
   FIND CODES WHERE CODES.Tbl_Name = "_CLAIMS"
                AND CODES.CODE = CLAIMS.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN RETURN "ERROR".
   cObjID = CODES.Eng_Short.
   FOR EACH CODES WHERE CODES.Tbl_Name = "_CLAIMS-" + cObjID NO-LOCK,
       EACH SMAFIELD WHERE SMAFIELD.FieldID = cObjID + CODES.CODE NO-LOCK:
       ASSIGN cToken = CODES.Eng_Short
              i = INDEX(pClaimIndex, cToken).
       IF i = 0 THEN DO:
          cValue = "".
       END.
       ELSE DO:
          cValue = ENTRY(1, SUBSTR(pClaimIndex, (i + LENGTH(cToken))), " ").
       END.
       CREATE T-DATA.
       ASSIGN T-DATA.Tbl_Name = SMAFIELD.FieldID
              T-DATA.CODE = cToken
              T-DATA.Frn_Full = SMAFIELD.EngLabel
              T-DATA.Eng_Full = cValue
              T-DATA.Frn_Short = CODES.Eng_Full   /* Range */
              T-DATA.Arb_Short = SMAFIELD.FieldFormat
              T-DATA.Arb_Full = SMAFIELD.FieldAssist
           .
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateIndex MAIN-FRAME 
PROCEDURE UpdateIndex :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cNewIndex   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cNewIndex = "".
   FOR EACH T-DATA WHERE T-DATA.Eng_Full <> "" NO-LOCK:
       cNewIndex = cNewIndex + " " + 
                   T-DATA.CODE + 
                   TRIM(REPLACE(T-DATA.Eng_Full, " ", "")).
   END.
   IF cNewIndex <> "" THEN DO:
      cNewIndex = SUBSTR(cNewIndex,2).
   END.   
   /* MESSAGE pClaimIndex SKIP(2)
           cNewIndex. */
   FIND B-CLAIMS WHERE B-CLAIMS.ClaimSerNo = CLAIMS.ClaimSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE B-CLAIMS THEN DO:
      ASSIGN B-CLAIMS.ClaimDesc = cDescription + "[CLMOBJ] " + cNewIndex.
      FIND B-CLAIMS WHERE B-CLAIMS.ClaimSerNo = CLAIMS.ClaimSerNo NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      MESSAGE "Claim Record is Locked by another user!" SKIP(1)
              "Index will NOT be Updated!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

