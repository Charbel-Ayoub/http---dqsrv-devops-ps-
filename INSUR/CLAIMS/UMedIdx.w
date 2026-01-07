&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CLAIMS FOR CLAIMS.
DEFINE TEMP-TABLE T-MEDINDEX NO-UNDO LIKE CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\claims\UMedIdx.w
  Description: Update MedIndex
------------------------------------------------------------------------*/
{incl\sysvar.i}

DEF PARAMETER BUFFER CLAIMS FOR CLAIMS.

DEF VAR pMedIndex  AS CHAR NO-UNDO.
DEF VAR LL_CanEdit AS LOG  NO-UNDO.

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
&Scoped-define INTERNAL-TABLES T-MEDINDEX

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-MEDINDEX.Code T-MEDINDEX.Frn_Full ~
T-MEDINDEX.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-MEDINDEX.Eng_Full 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-MEDINDEX
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-MEDINDEX
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-MEDINDEX NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-MEDINDEX NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-MEDINDEX
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-MEDINDEX


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW cNotes cClaimStatus B_Done B_Cancel ~
LL_ExGracia 
&Scoped-Define DISPLAYED-OBJECTS cNotes cClaimStatus LL_ExGracia cKey 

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
     SIZE 91.6 BY 4
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE cKey AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 45.2 BY .67
     FONT 8 NO-UNDO.

DEFINE VARIABLE cClaimStatus AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pending", "1":U,
"Settled", "2":U,
"Closed", "3":U
     SIZE 12.8 BY 2.81.

DEFINE VARIABLE LL_ExGracia AS LOGICAL INITIAL no 
     LABEL "X/Gracia" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-MEDINDEX SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      T-MEDINDEX.Code COLUMN-LABEL "Nbr" FORMAT "X(5)":U WIDTH 5.2
      T-MEDINDEX.Frn_Full COLUMN-LABEL "Description" FORMAT "X(25)":U
      T-MEDINDEX.Eng_Full COLUMN-LABEL "V a l u e" FORMAT "X(70)":U
            WIDTH 70.8
  ENABLE
      T-MEDINDEX.Eng_Full
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 107 BY 11.48
         BGCOLOR 15 FGCOLOR 1  EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 1.24 COL 1.4 HELP
          "Medical Index Entry"
     cNotes AT ROW 12.86 COL 1.4 NO-LABEL
     cClaimStatus AT ROW 17.1 COL 1.4 HELP
          "Claim Status" NO-LABEL
     B_Done AT ROW 17.71 COL 93.6
     B_Cancel AT ROW 18.95 COL 93.6
     LL_ExGracia AT ROW 19.1 COL 30.2 HELP
          "Accepted on X/Gracia basis."
     cKey AT ROW 19.14 COL 45.8 COLON-ALIGNED NO-LABEL
     SPACE(16.19) SKIP(0.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Medical Index Record Details".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CLAIMS B "?" ? ims CLAIMS
      TABLE: T-MEDINDEX T "?" NO-UNDO ims CODES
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

/* SETTINGS FOR FILL-IN cKey IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-MEDINDEX"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-MEDINDEX.Code
"T-MEDINDEX.Code" "Nbr" "X(5)" "character" ? ? ? ? ? ? no ? no no "5.2" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-MEDINDEX.Frn_Full
"T-MEDINDEX.Frn_Full" "Description" "X(25)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-MEDINDEX.Eng_Full
"T-MEDINDEX.Eng_Full" "V a l u e" "X(70)" "character" ? ? ? ? ? ? yes ? no no "70.8" yes no no "U" "" ""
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
ON END-ERROR OF FRAME MAIN-FRAME /* Medical Index Record Details */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Medical Index Record Details */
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
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   
IF LL_CanEdit AND
      T-MEDINDEX.Eng_Full:READ-ONLY IN BROWSE MAIN-BRW = yes THEN
      T-MEDINDEX.Eng_Full:READ-ONLY IN BROWSE MAIN-BRW = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-MEDINDEX THEN DO:
      ASSIGN cNotes = T-MEDINDEX.Arb_Full.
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
   IF CLAIMS.MedIndex = "" OR
      CLAIMS.MedIndex = ? THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK. 
   RUN SetFrame.
   RUN enable_UI.
   ASSIGN T-MEDINDEX.Eng_Full:READ-ONLY IN BROWSE MAIN-BRW = yes.
   IF NOT LL_CanEdit THEN DO:
      ASSIGN B_Done:VISIBLE = no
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
  DISPLAY cNotes cClaimStatus LL_ExGracia cKey 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW cNotes cClaimStatus B_Done B_Cancel LL_ExGracia 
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
DEF VAR j         AS INT  NO-UNDO.
DEF VAR cKey      AS CHAR NO-UNDO.
DEF VAR cCode     AS CHAR NO-UNDO.
DEF VAR cEntry AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cKey = ""
          LL_CanEdit = no.
   IF SEARCH(GC_Dir + "MIX.txt") <> ? THEN DO:
      INPUT FROM VALUE(GC_Dir + "MIX.txt").
      IMPORT cKey.
      INPUT CLOSE.
      cCode = CAPS(STRING(ENCODE(CLAIMS.Sub_Journal + "." + 
                                 STRING(CLAIMS.ClaimYear,"9999") + "." +
                                 TRIM(STRING(CLAIMS.ClaimNo))),
                          "XXXX-XXXX-XXXX-XXXX")) + "-" +
              CAPS(STRING(ENCODE(STRING(TODAY,"99/99/9999")),"XXXX-XXXX-XXXX-XXXX")) + "-" +
              CAPS(STRING(ENCODE(GC_UserID),"XXXX-XXXX-XXXX-XXXX")).
      /* MESSAGE cCode SKIP(1)
              cKey SKIP. */
      LL_CanEdit = (cKey = cCode).
   END.
   IF GL_Develop THEN DO:
      ASSIGN cCode = CAPS(STRING(ENCODE(CLAIMS.Sub_Journal + "." + 
                                 STRING(CLAIMS.ClaimYear,"9999") + "." +
                                 TRIM(STRING(CLAIMS.ClaimNo))),
                          "XXXX-XXXX-XXXX-XXXX")) + "-" +
                 CAPS(STRING(ENCODE(STRING(TODAY,"99/99/9999")),"XXXX-XXXX-XXXX-XXXX")) + "-" +
                 CAPS(STRING(ENCODE(GC_UserID),"XXXX-XXXX-XXXX-XXXX"))
             cKey = cCode.
   END.
   ASSIGN LL_CanEdit = GL_Develop OR LL_CanEdit.
   ASSIGN pMedIndex = CLAIMS.MedIndex
          cClaimStatus = CLAIMS.ClaimStatus
          LL_ExGracia  = CLAIMS.XGracia
          nEntries = NUM-ENTRIES(pMedIndex, " ").
   DO i = 1 TO nEntries:
      IF i > 20 THEN DO:
         cEntry = ENTRY(i, pMedIndex, " ").
         CASE cEntry:
              WHEN "CD$" THEN j = 21.
              WHEN "ST$" THEN j = 22.
              WHEN "ER$" THEN j = 23.
         END CASE.
      END.
      ELSE DO:
         j = i.
      END.
      FIND CODES WHERE CODES.Tbl_Name = "_MEDINDEX"
                   AND CODES.Code     = STRING(j,"999") NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CODES THEN NEXT.
      FIND T-MEDINDEX WHERE T-MEDINDEX.Tbl_Name  = ""
                        AND T-MEDINDEX.Code      = STRING(j,"999") NO-ERROR.
      IF NOT AVAILABLE T-MEDINDEX THEN DO:
         CREATE T-MEDINDEX.
         ASSIGN T-MEDINDEX.Tbl_Name  = ""
                T-MEDINDEX.Code      = STRING(j,"999").
      END.
      ASSIGN T-MEDINDEX.Frn_Full  = CODES.Eng_Full      /* Description */
             T-MEDINDEX.Eng_Short = CODES.Eng_Short     /* Prefix */
             T-MEDINDEX.Arb_Full  = REPLACE(CODES.Frn_Full,"\",chr(10))  /* Notes */
             T-MEDINDEX.Eng_Full  = (IF j > 21 THEN "Yes" ELSE REPLACE(ENTRY(j, pMedIndex, " "), CODES.Eng_Short, ""))
             . 
   END.
   IF nEntries < 21 THEN DO:
      DO j = (nEntries + 1) TO 23:
         CREATE T-MEDINDEX.
         ASSIGN T-MEDINDEX.Tbl_Name  = ""
                T-MEDINDEX.Code      = STRING(j,"999")
                T-MEDINDEX.Frn_Full  = CODES.Eng_Full      /* Description */
                T-MEDINDEX.Eng_Short = CODES.Eng_Short     /* Prefix */
                T-MEDINDEX.Arb_Full  = REPLACE(CODES.Frn_Full,"\",chr(10))  /* Notes */
                T-MEDINDEX.Eng_Full  = ""
                . 
      END.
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
   ASSIGN cClaimStatus
          LL_ExGracia
          cNewIndex = "".
   FOR EACH T-MEDINDEX NO-LOCK:
       cNewIndex = cNewIndex + " " + 
                   T-MEDINDEX.Eng_Short + 
                   TRIM(REPLACE(T-MEDINDEX.Eng_Full, " ", "")).
   END.
   cNewIndex = SUBSTR(cNewIndex,2).
   MESSAGE pMedIndex SKIP(2)
           cNewIndex.
   IF NUM-ENTRIES(pMedIndex, " ") <> NUM-ENTRIES(cNewIndex, " ") THEN DO:
      MESSAGE "#Entries has Changed!" SKIP(1)
              "Index will NOT be Updated!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
      FIND B-CLAIMS WHERE B-CLAIMS.ClaimSerNo = CLAIMS.ClaimSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE B-CLAIMS THEN DO:
         ASSIGN B-CLAIMS.ClaimStatus = cClaimStatus
                B-CLAIMS.MedIndex = cNewIndex
                B-CLAIMS.XGracia = LL_ExGracia.
         FIND B-CLAIMS WHERE B-CLAIMS.ClaimSerNo = CLAIMS.ClaimSerNo NO-LOCK NO-ERROR.
      END.
      ELSE DO:
         MESSAGE "Claim Record is Locked by another user!" SKIP(1)
                 "Index will NOT be Updated!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

