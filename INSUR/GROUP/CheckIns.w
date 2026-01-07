&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-INSURED FOR INSURED.
DEFINE BUFFER B-PERSONS FOR PERSONS.
DEFINE TEMP-TABLE T-INSURED NO-UNDO LIKE INSURED
       FIELD OldCertNo LIKE MSMADEP.CertNo
       FIELD Cancelled LIKE MSMADEP.Cancelled.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\groups\CheckIns.w
  Description: Check/Refresh Insureds
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR   NO-UNDO.
DEF VAR LI_Work     AS INT    NO-UNDO.
DEF VAR LL_Work     AS LOG    NO-UNDO.
DEF VAR lInsured    AS LOG    NO-UNDO.
DEF VAR cName       AS CHAR   NO-UNDO.
DEF VAR cTo         AS CHAR   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME INSURED-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES B-INSURED GROUPS T-INSURED PERSONS

/* Definitions for BROWSE INSURED-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-INSURED-BRW B-INSURED.Product B-INSURED.Policy_No B-INSURED.CertNo B-INSURED.Dep_no B-INSURED.InsStatus   
&Scoped-define ENABLED-FIELDS-IN-QUERY-INSURED-BRW   
&Scoped-define SELF-NAME INSURED-BRW
&Scoped-define QUERY-STRING-INSURED-BRW FOR EACH B-INSURED       WHERE B-INSURED.PIN = T-INSURED.PIN NO-LOCK
&Scoped-define OPEN-QUERY-INSURED-BRW OPEN QUERY INSURED-BRW FOR EACH B-INSURED       WHERE B-INSURED.PIN = T-INSURED.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-INSURED-BRW B-INSURED
&Scoped-define FIRST-TABLE-IN-QUERY-INSURED-BRW B-INSURED


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GROUPS.Group_ID ~
IF (GROUPS.Rec_Type = "1") THEN ("") ELSE ("History") GROUPS.R_Inception ~
GROUPS.R_Expiry IF (GROUPS.R_Expiry <= Today) THEN ("Expired") ELSE ("") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH GROUPS ~
      WHERE GROUPS.Rec_type >= "0" ~
 AND GROUPS.Rec_type <= cTo NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GROUPS ~
      WHERE GROUPS.Rec_type >= "0" ~
 AND GROUPS.Rec_type <= cTo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GROUPS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GROUPS


/* Definitions for BROWSE MISS-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MISS-BRW T-INSURED.PIN T-INSURED.CertNo ~
T-INSURED.Dep_no ~
(if T-INSURED.CertNo <> T-INSURED.OldCertNo THEN "(" + TRIM(STRING(T-INSURED.OldCertNo)) + ") " ELSE "") + PERSONS.Family +  ", "  + PERSONS.FirstName +  " "  + PERSONS.Father ~
T-INSURED.OldCertNo T-Insured.Cancelled 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MISS-BRW 
&Scoped-define QUERY-STRING-MISS-BRW FOR EACH T-INSURED ~
      WHERE T-INSURED.Product = "_GR" ~
 AND T-INSURED.Policy_No = GROUPS.Grp_SerNo NO-LOCK, ~
      EACH PERSONS OF T-INSURED NO-LOCK
&Scoped-define OPEN-QUERY-MISS-BRW OPEN QUERY MISS-BRW FOR EACH T-INSURED ~
      WHERE T-INSURED.Product = "_GR" ~
 AND T-INSURED.Policy_No = GROUPS.Grp_SerNo NO-LOCK, ~
      EACH PERSONS OF T-INSURED NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MISS-BRW T-INSURED PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MISS-BRW T-INSURED
&Scoped-define SECOND-TABLE-IN-QUERY-MISS-BRW PERSONS


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Cancel LL_InForce LL_CheckAll MAIN-BRW ~
INSURED-BRW 
&Scoped-Define DISPLAYED-OBJECTS LL_InForce LL_CheckAll 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 GROUPS.PIN LC_GrpName GROUPS.Nxt_Bordereau ~
GROUPS.Grp_SerNo 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_AddInsured 
     LABEL "Add Missing Insureds" 
     SIZE 26 BY 1.14.

DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Cancel" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Check 
     LABEL "Check Selected Group" 
     SIZE 27.6 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_GrpName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 85.6 BY 1
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_Errors AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "#Missing" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 60 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 60 BY .62
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 71 BY 1.62.

DEFINE VARIABLE LL_CheckAll AS LOGICAL INITIAL no 
     LABEL "Check ALL Groups" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.6 BY .81
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_InForce AS LOGICAL INITIAL yes 
     LABEL "In Force Groups Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 24.6 BY .81
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY INSURED-BRW FOR 
      B-INSURED SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      GROUPS SCROLLING.

DEFINE QUERY MISS-BRW FOR 
      T-INSURED, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE INSURED-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS INSURED-BRW Dialog-Frame _FREEFORM
  QUERY INSURED-BRW DISPLAY
      B-INSURED.Product
      B-INSURED.Policy_No COLUMN-LABEL "Policy no"
      B-INSURED.CertNo
      B-INSURED.Dep_no COLUMN-LABEL "Dep#"
      B-INSURED.InsStatus FORMAT " X"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 45.6 BY 5.62
         BGCOLOR 15 FGCOLOR 4 .

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Dialog-Frame _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      GROUPS.Group_ID FORMAT "X(20)":U COLUMN-FONT 4
      IF (GROUPS.Rec_Type = "1") THEN ("") ELSE ("History") COLUMN-LABEL "Record" FORMAT "X(8)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      GROUPS.R_Inception COLUMN-LABEL "Incept. date" FORMAT "99/99/9999":U
      GROUPS.R_Expiry COLUMN-LABEL "Expiry date" FORMAT "99/99/9999":U
      IF (GROUPS.R_Expiry <= Today) THEN ("Expired") ELSE ("") COLUMN-LABEL "Status" FORMAT "X(7)":U
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 68.6 BY 14.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MISS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MISS-BRW Dialog-Frame _STRUCTURED
  QUERY MISS-BRW NO-LOCK DISPLAY
      T-INSURED.PIN COLUMN-LABEL "Insurd PIN" FORMAT ">>>>>>>9":U
      T-INSURED.CertNo COLUMN-LABEL "Cert. no" FORMAT ">>>,>>>":U
      T-INSURED.Dep_no COLUMN-LABEL "Dp#" FORMAT ">>":U
      (if T-INSURED.CertNo <> T-INSURED.OldCertNo THEN "(" + TRIM(STRING(T-INSURED.OldCertNo)) + ") " ELSE "") + PERSONS.Family +  ", "  + PERSONS.FirstName +  " "  + PERSONS.Father COLUMN-LABEL "Insured Name" FORMAT "X(32)":U
            COLUMN-FONT 4
      T-INSURED.OldCertNo COLUMN-LABEL "Old C#" FORMAT ">>>,>>>":U
      T-Insured.Cancelled COLUMN-LABEL "Kncl?" FORMAT "yes/":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 78.8 BY 12.1
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Missing Insureds".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Btn_Cancel AT ROW 1.48 COL 135.8
     Btn_Check AT ROW 1.52 COL 72.4
     Btn_AddInsured AT ROW 1.52 COL 101
     LL_InForce AT ROW 1.67 COL 1.6
     LL_CheckAll AT ROW 1.67 COL 47.4
     MAIN-BRW AT ROW 2.57 COL 1.6
     MISS-BRW AT ROW 5.19 COL 71
     GROUPS.PIN AT ROW 17.43 COL 10.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 11.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     LC_GrpName AT ROW 17.43 COL 23.4 COLON-ALIGNED NO-LABEL
     GROUPS.Nxt_Bordereau AT ROW 17.43 COL 133.8 COLON-ALIGNED
          LABEL "Next Bordereau"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 1 FGCOLOR 14 FONT 8
     INSURED-BRW AT ROW 18.57 COL 104.2
     REP-MSG1 AT ROW 3 COL 80.6 COLON-ALIGNED
     REP-MSG2 AT ROW 3.71 COL 80.6 COLON-ALIGNED
     LI_Errors AT ROW 4.43 COL 80.6 COLON-ALIGNED
     GROUPS.Grp_SerNo AT ROW 18.57 COL 11 COLON-ALIGNED FORMAT ">>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 14.8 BY .62
          BGCOLOR 15 FGCOLOR 0 
     RECT-9 AT ROW 1.29 COL 71.4
     SPACE(8.39) SKIP(21.75)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Checking Group Members/Dependants".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-INSURED B "?" ? ims INSURED
      TABLE: B-PERSONS B "?" ? ims PERSONS
      TABLE: T-INSURED T "?" NO-UNDO ims INSURED
      ADDITIONAL-FIELDS:
          FIELD OldCertNo LIKE MSMADEP.CertNo
          FIELD Cancelled LIKE MSMADEP.Cancelled
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_CheckAll Dialog-Frame */
/* BROWSE-TAB MISS-BRW MAIN-BRW Dialog-Frame */
/* BROWSE-TAB INSURED-BRW Nxt_Bordereau Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_AddInsured IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Check IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GROUPS.Grp_SerNo IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN LC_GrpName IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LC_GrpName:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LI_Errors IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_Errors:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BROWSE MISS-BRW IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       MISS-BRW:HIDDEN  IN FRAME Dialog-Frame                = TRUE.

/* SETTINGS FOR FILL-IN GROUPS.Nxt_Bordereau IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GROUPS.Nxt_Bordereau:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN GROUPS.PIN IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       GROUPS.PIN:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE INSURED-BRW
/* Query rebuild information for BROWSE INSURED-BRW
     _START_FREEFORM
OPEN QUERY INSURED-BRW FOR EACH B-INSURED
      WHERE B-INSURED.PIN = T-INSURED.PIN NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "ims.INSURED.PIN = 0"
     _Query            is NOT OPENED
*/  /* BROWSE INSURED-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GROUPS"
     _Where[1]         = "GROUPS.Rec_type >= ""0""
 AND GROUPS.Rec_type <= cTo"
     _FldNameList[1]   > ims.GROUPS.Group_ID
"GROUPS.Group_ID" ? ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF (GROUPS.Rec_Type = ""1"") THEN ("""") ELSE (""History"")" "Record" "X(8)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.GROUPS.R_Inception
"GROUPS.R_Inception" "Incept. date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.GROUPS.R_Expiry
"GROUPS.R_Expiry" "Expiry date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"IF (GROUPS.R_Expiry <= Today) THEN (""Expired"") ELSE ("""")" "Status" "X(7)" ? ? 12 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MISS-BRW
/* Query rebuild information for BROWSE MISS-BRW
     _TblList          = "Temp-Tables.T-INSURED,ims.PERSONS OF Temp-Tables.T-INSURED"
     _Options          = "NO-LOCK"
     _Where[1]         = "Temp-Tables.T-INSURED.Product = ""_GR""
 AND Temp-Tables.T-INSURED.Policy_No = GROUPS.Grp_SerNo"
     _FldNameList[1]   > Temp-Tables.T-INSURED.PIN
"T-INSURED.PIN" "Insurd PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-INSURED.CertNo
"T-INSURED.CertNo" "Cert. no" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-INSURED.Dep_no
"T-INSURED.Dep_no" "Dp#" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(if T-INSURED.CertNo <> T-INSURED.OldCertNo THEN ""("" + TRIM(STRING(T-INSURED.OldCertNo)) + "") "" ELSE """") + PERSONS.Family +  "", ""  + PERSONS.FirstName +  "" ""  + PERSONS.Father" "Insured Name" "X(32)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"T-INSURED.OldCertNo" "Old C#" ">>>,>>>" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"T-Insured.Cancelled" "Kncl?" "yes/" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MISS-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Checking Group Members/Dependants */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_AddInsured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_AddInsured Dialog-Frame
ON CHOOSE OF Btn_AddInsured IN FRAME Dialog-Frame /* Add Missing Insureds */
DO:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN AddInsureds.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Check
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Check Dialog-Frame
ON CHOOSE OF Btn_Check IN FRAME Dialog-Frame /* Check Selected Group */
DO:
   RUN CheckGroups.
   ASSIGN REP-MSG1 = "Done".
   IF LI_Errors = 0 THEN 
      HIDE LI_Errors IN FRAME Dialog-Frame.
   ELSE
      REP-MSG1 = "Done - No Insured is Missing.".
   DISPLAY REP-MSG1 WITH FRAME Dialog-Frame.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CheckAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CheckAll Dialog-Frame
ON VALUE-CHANGED OF LL_CheckAll IN FRAME Dialog-Frame /* Check ALL Groups */
DO:
   ASSIGN LL_CheckAll.
   IF LL_CheckAll THEN
      ASSIGN Btn_Check:LABEL = "Check ALL Groups"
             Btn_Check:TOOLTIP = "Check ALL GROUPS Insureds".
   ELSE
      ASSIGN Btn_Check:LABEL = "Check Selected Group"
             Btn_Check:TOOLTIP = "Check Selected Group Insureds".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_InForce
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_InForce Dialog-Frame
ON VALUE-CHANGED OF LL_InForce IN FRAME Dialog-Frame /* In Force Groups Only */
DO:
   ASSIGN LL_Inforce
          cTo = (IF LL_Inforce THEN "1" ELSE "2").
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON ENTRY OF MAIN-BRW IN FRAME Dialog-Frame
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE GROUPS THEN DO:
      RUN lib\GetPName.p (GROUPS.PIN, no, OUTPUT LC_GrpName).
      IF NOT LL_CheckAll THEN 
         ASSIGN Btn_Check:TOOLTIP = "Check " + GROUPS.Group_ID + " Group Insureds".
      ELSE
         ASSIGN Btn_Check:TOOLTIP = "Check ALL GROUPS Insureds".
      IF CAN-FIND (FIRST T-INSURED WHERE T-INSURED.Product = "_GR"
                                     AND T-INSURED.Policy_No = GROUPS.Grp_SerNo NO-LOCK)
         THEN DISABLE Btn_Check WITH FRAME Dialog-Frame.
         ELSE ENABLE Btn_Check WITH FRAME Dialog-Frame.
      RUN OpenMissingQuery.
      DISPLAY {&LIST-1} WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      DISABLE Btn_Check WITH FRAME Dialog-Frame.
      HIDE GROUPS.PIN LC_GrpName MISS-BRW IN FRAME Dialog-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MISS-BRW
&Scoped-define SELF-NAME MISS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MISS-BRW Dialog-Frame
ON VALUE-CHANGED OF MISS-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE T-INSURED THEN DO:
      IF NOT CAN-FIND(INSURED WHERE INSURED.Product = T-INSURED.Product
                                AND INSURED.Policy_No = T-INSURED.Policy_No
                                AND INSURED.PIN = T-INSURED.PIN NO-LOCK) OR
         (T-INSURED.CertNo <> T-INSURED.OldCertNo) THEN DO:
         ENABLE Btn_AddInsured WITH FRAME Dialog-Frame.
      END.
      ELSE DO: 
         DISABLE Btn_AddInsured WITH FRAME Dialog-Frame.
      END.
      OPEN QUERY INSURED-BRW FOR EACH B-INSURED
                 WHERE B-INSURED.PIN = T-INSURED.PIN NO-LOCK.      
   END.
   ELSE DO:
      DISABLE Btn_AddInsured WITH FRAME Dialog-Frame.
      CLOSE QUERY INSURED-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME INSURED-BRW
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
   cTo = "1".
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddInsureds Dialog-Frame 
PROCEDURE AddInsureds :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   LL_Work = no.
   MESSAGE "Sure you want to Add the" TRIM(STRING(LI_Errors)) "Missing Insureds?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
      
   ASSIGN REP-MSG1 = "Adding Missing Insureds, Please wait..."
          REP-MSG2 = ""
          LI_Work  = LI_Errors
          LI_Errors:LABEL = "#Added"
          LI_Errors = 0.
   DISPLAY REP-MSG1 REP-MSG2 LI_Errors WITH FRAME Dialog-Frame.
   UPDATE-LOOP:
   FOR EACH T-INSURED NO-LOCK:
       ASSIGN REP-MSG2 = (IF LENGTH(REP-MSG2) < 50 THEN (REP-MSG2 + ">") ELSE "").
       DISPLAY REP-MSG2 WITH FRAME Dialog-Frame.
       FIND INSURED WHERE INSURED.Product   = T-INSURED.Product
                      AND INSURED.Policy_No = T-INSURED.Policy_No
                      AND INSURED.PIN       = T-INSURED.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE INSURED THEN DO:
          IF LOCKED INSURED THEN DO:
             MESSAGE "Someone else is Locking an Insured Record!" SKIP(1)
                     "You will have to re-run this program sometimes later!" SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
             LEAVE UPDATE-LOOP.
          END.
          LI_Errors = LI_Errors + 1.
          DISPLAY LI_Errors WITH FRAME Dialog-Frame.
          CREATE INSURED.
          BUFFER-COPY T-INSURED
                   TO   INSURED.
       END.
       ELSE DO:
          LI_Errors = LI_Errors + 1.
          DISPLAY LI_Errors WITH FRAME Dialog-Frame.
          ASSIGN INSURED.CertNo = T-INSURED.CertNo
                 INSURED.Dep_no = T-INSURED.Dep_no.
       END.
   END.
   ASSIGN REP-MSG1 = "Adding Insureds Completed.".
   DISPLAY REP-MSG1 WITH FRAME Dialog-Frame.
   IF LI_Errors < LI_Work THEN DO:
      MESSAGE "Only" TRIM(STRING(LI_Errors)) "Insureds were Added!" SKIP
              TRIM(STRING(LI_Work - LI_Errors)) "were Found!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   ELSE DO:
      MESSAGE TRIM(STRING(LI_Errors)) "Insureds were Added!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckGroupMbr Dialog-Frame 
PROCEDURE CheckGroupMbr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iGrpSerNo   AS INT NO-UNDO.
DO WITH FRAME Dialog-Frame:
ASSIGN REP-MSG1 = "Group: " + GROUPS.Group_ID
       REP-MSG2 = "".
DISPLAY REP-MSG1 REP-MSG2 LI_Errors WITH FRAME Dialog-Frame.
for each GRPMBR where GRPMBR.Grp_SerNo = GROUPS.Grp_SerNo 
                  and GRPMBR.RecType < "2" NO-LOCK,
    each persons where persons.pin = GRPMBR.PIN NO-LOCK:
    ASSIGN REP-MSG2 = (IF LENGTH(REP-MSG2) < 50 THEN (REP-MSG2 + ">") ELSE "")
           cName = {incl\fullname.i}.
    DISPLAY REP-MSG2 WITH FRAME Dialog-Frame.
    
    FIND INSURED where insured.product = "_GR"
                   and insured.policy_no = GRPMBR.GRP_SerNo
                   and insured.pin     = GRPMBR.pin NO-LOCK NO-ERROR.
    if not AVAILABLE INSURED then DO:
       FIND T-INSURED WHERE T-insured.product = "_GR"
                        and T-insured.policy_no = GRPMBR.GRP_SerNo
                        and T-insured.pin     = GRPMBR.pin NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-INSURED THEN DO:
            LI_Errors = LI_Errors + 1.
            DISPLAY LI_Errors WITH FRAME Dialog-Frame.
            create t-insured.
            assign T-INSURED.Product = "_GR"
                   T-INSURED.Policy_No = GRPMBR.GRP_SerNo
                   T-INSURED.PIN = GRPMBR.PIN
                   T-INSURED.CertNo = GRPMBR.Grp_CertNo
                   T-INSURED.Dep_no = 0
                   T-INSURED.InsStatus = (IF GRPMBR.Cancelled THEN "2" ELSE "1")
                   T-INSURED.OldCertNo = GRPMBR.Grp_CertNo
                   T-INSURED.Cancelled = GRPMBR.Cancelled.
       END.
    end.
    ELSE DO:
       IF NOT GRPMBR.Cancelled THEN DO:
          IF GRPMBR.Grp_CertNo <> INSURED.CertNo THEN DO:
            FIND T-INSURED WHERE T-insured.product = "_GR"
                             and T-insured.policy_no = GRPMBR.GRP_SerNo
                             and T-insured.pin     = GRPMBR.pin NO-ERROR.
            IF NOT AVAILABLE T-INSURED THEN DO:
               LI_Errors = LI_Errors + 1.
               DISPLAY LI_Errors WITH FRAME Dialog-Frame.
               create t-insured.
            END.
            assign T-INSURED.Product = "_GR"
                   T-INSURED.Policy_No = GRPMBR.GRP_SerNo
                   T-INSURED.PIN = GRPMBR.PIN
                   T-INSURED.CertNo = GRPMBR.Grp_CertNo
                   T-INSURED.Dep_no = 0
                   T-INSURED.InsStatus = (IF GRPMBR.Cancelled THEN "2" ELSE "1")
                   T-INSURED.OldCertNo = INSURED.CertNo
                   T-INSURED.Cancelled = GRPMBR.Cancelled.
          END.
       END.
    END.
end.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckGroups Dialog-Frame 
PROCEDURE CheckGroups :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   DISABLE Btn_Check LL_CheckAll MAIN-BRW WITH FRAME Dialog-Frame.
   HIDE MISS-BRW IN FRAME Dialog-Frame.
   IF LL_CheckALL THEN DO:
      FOR EACH GROUPS WHERE GROUPS.Rec_Type > "0" 
                        AND GROUPS.Rec_Type <= cTo NO-LOCK:
          RUN CheckOneGroup (GROUPS.Grp_SerNo).
          RUN CheckGroupMbr (GROUPS.Grp_SerNo).
      END.
   END.
   ELSE DO:
      RUN CheckOneGroup (GROUPS.Grp_SerNo).
      RUN CheckGroupMbr (GROUPS.Grp_SerNo).
   END.
   HIDE REP-MSG2 IN FRAME Dialog-Frame.
   ENABLE Btn_Check LL_CheckAll MAIN-BRW WITH FRAME Dialog-Frame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckOneGroup Dialog-Frame 
PROCEDURE CheckOneGroup :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iGrpSerNo   AS INT NO-UNDO.
DO WITH FRAME Dialog-Frame:
ASSIGN REP-MSG1 = "Group: " + GROUPS.Group_ID
       REP-MSG2 = "".
DISPLAY REP-MSG1 REP-MSG2 LI_Errors WITH FRAME Dialog-Frame.
for each msmadep where MSMADEP.Product   = "_GR" 
                   and MSMADEP.Policy_No = iGrpSerNo
                   and MSMADEP.RecType   < "2" NO-LOCK,
    each persons where persons.pin = MSMADEP.PIN NO-LOCK:
    ASSIGN REP-MSG2 = (IF LENGTH(REP-MSG2) < 50 THEN (REP-MSG2 + ">") ELSE "")
           cName = {incl\fullname.i}.
    DISPLAY REP-MSG2 WITH FRAME Dialog-Frame.
    
    FIND INSURED where insured.product = "_GR"
                   and insured.policy_no = msmadep.policy_no
                   and insured.pin     = msmadep.pin NO-LOCK NO-ERROR.
    if not AVAILABLE INSURED then DO:
       LI_Errors = LI_Errors + 1.
       DISPLAY LI_Errors WITH FRAME Dialog-Frame.
       create t-insured.
       assign T-INSURED.Product = "_GR"
              T-INSURED.Policy_No = MSMADEP.Policy_No
              T-INSURED.PIN = MSMADEP.PIN
              T-INSURED.CertNo = MSMADEP.CertNo
              T-INSURED.Dep_no = MSMADEP.Dep_no
              T-INSURED.InsStatus = (IF MSMADEP.Cancelled THEN "2" ELSE "1")
              T-INSURED.OldCertNo = MSMADEP.CertNo
              T-INSURED.Cancelled = MSMADEP.Cancelled.
    end.
    ELSE DO:
       IF NOT MSMADEP.Cancelled THEN DO:
          IF MSMADEP.CertNo <> INSURED.CertNo THEN DO:
             LI_Errors = LI_Errors + 1.
             DISPLAY LI_Errors WITH FRAME Dialog-Frame.
             create t-insured.
             assign T-INSURED.Product = "_GR"
                    T-INSURED.Policy_No = MSMADEP.Policy_No
                    T-INSURED.PIN = MSMADEP.PIN
                    T-INSURED.CertNo = MSMADEP.CertNo
                    T-INSURED.Dep_no = MSMADEP.Dep_no
                    T-INSURED.InsStatus = (IF MSMADEP.Cancelled THEN "2" ELSE "1")
                    T-INSURED.OldCertNo = INSURED.CertNo
                    T-INSURED.Cancelled = MSMADEP.Cancelled.
          END.
       END.
    END.
end.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY LL_InForce LL_CheckAll 
      WITH FRAME Dialog-Frame.
  ENABLE Btn_Cancel LL_InForce LL_CheckAll MAIN-BRW INSURED-BRW 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenMissingQuery Dialog-Frame 
PROCEDURE OpenMissingQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   OPEN QUERY MISS-BRW
          FOR EACH T-INSURED WHERE T-INSURED.Product = "_GR"
                               AND T-INSURED.Policy_No = GROUPS.Grp_SerNo NO-LOCK,
              EACH PERSONS WHERE PERSONS.PIN = T-INSURED.PIN NO-LOCK.
   DISPLAY MISS-BRW.
   ENABLE  MISS-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Dialog-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   OPEN QUERY MAIN-BRW
          FOR EACH GROUPS WHERE GROUPS.Rec_type >= "0"
                            AND GROUPS.Rec_type <= cTo NO-LOCK.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

