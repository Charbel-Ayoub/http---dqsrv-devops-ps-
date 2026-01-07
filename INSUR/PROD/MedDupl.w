&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-Frame 
/*------------------------------------------------------------------------
         File: insur\prod\MedDupl.w
  Description: PIN Attribution to Individual Medical Insurance Dependants
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LI_PIN        AS INT         NO-UNDO.
DEF VAR LI_MainPIN    AS INT         NO-UNDO.
DEF VAR CRLF          AS CHAR        NO-UNDO.
DEF VAR LC_Work       AS CHAR        NO-UNDO.
DEF VAR LI_Work       AS INT         NO-UNDO.
DEF VAR LL_Work       AS LOG         NO-UNDO.
DEF VAR LC_CorLang    AS CHAR        NO-UNDO.
DEF VAR LC_NotFound   AS CHAR        NO-UNDO.
DEF VAR LC_HitNotes   AS CHAR        NO-UNDO.
DEF VAR LC_Words      AS CHAR        NO-UNDO.

DEF SHARED TEMP-TABLE T-MSMADEP   NO-UNDO LIKE MSMADEP.
DEF SHARED TEMP-TABLE T-RELATIONS NO-UNDO LIKE RELATIONS.
DEF SHARED TEMP-TABLE T-CODES     NO-UNDO LIKE CODES.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-Frame
&Scoped-define BROWSE-NAME DUPL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-RELATIONS PERSONS T-CODES

/* Definitions for BROWSE DUPL-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-DUPL-BRW T-RELATIONS.To_PIN (IF (PERSONS.DOB_Day > 0) THEN (String(PERSONS.DOB_Day,"99/")) ELSE ("")) + (IF (PERSONS.DOB_Month > 0) THEN (String(PERSONS.DOB_Month,"99/")) ELSE ("")) + (IF (PERSONS.DOB_Year > 0) THEN (String(PERSONS.DOB_Year,"9999")) ELSE ("")) Integer(T-RELATIONS.Notes) (IF T-CODES.Frn_Short = Trim(String(T-RELATIONS.TO_PIN,">>>>>>>9")) THEN "* " ELSE "") + PERSONS.FirstName + " " + (IF (PERSONS.Father <> "" ) THEN (PERSONS.Father + " " ) ELSE ("")) + PERSONS.Family + (IF (PERSONS.Maiden <> "" ) THEN (" (" + PERSONS.Maiden + ")") ELSE (""))   
&Scoped-define ENABLED-FIELDS-IN-QUERY-DUPL-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-DUPL-BRW
&Scoped-define SELF-NAME DUPL-BRW
&Scoped-define OPEN-QUERY-DUPL-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-RELATIONS       WHERE T-RELATIONS.PIN = LI_PIN NO-LOCK, ~
             EACH PERSONS WHERE PERSONS.PIN = T-RELATIONS.To_PIN NO-LOCK     BY T-RELATIONS.Notes DESCENDING.
&Scoped-define TABLES-IN-QUERY-DUPL-BRW T-RELATIONS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-DUPL-BRW T-RELATIONS


/* Definitions for BROWSE INSURED-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-INSURED-BRW INTEGER (Substr(T-CODES.Tbl_Name,1,2) ) T-CODES.Eng_Full T-CODES.Frn_Short   
&Scoped-define ENABLED-FIELDS-IN-QUERY-INSURED-BRW   
&Scoped-define FIELD-PAIRS-IN-QUERY-INSURED-BRW
&Scoped-define SELF-NAME INSURED-BRW
&Scoped-define OPEN-QUERY-INSURED-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-CODES       WHERE CODES.Code_Status = LL_Show NO-LOCK.
&Scoped-define TABLES-IN-QUERY-INSURED-BRW T-CODES
&Scoped-define FIRST-TABLE-IN-QUERY-INSURED-BRW T-CODES


/* Definitions for DIALOG-BOX MAIN-Frame                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-Frame ~
    ~{&OPEN-QUERY-INSURED-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_Show RECT-10 B_Find Btn_OK INSURED-BRW ~
DUPL-BRW Btn_AssignNew LC_Notes Btn_AssignSelected Btn_AssignNewAll ~
Btn_Commit Btn_RemoveAll 
&Scoped-Define DISPLAYED-OBJECTS LC_GroupName LL_Show LI_NotFound LI_Found ~
LI_Assigned LI_Remaining LC_Gender LD_DOB LC_Matching 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_AssignNew 
     LABEL "Assign New PIN" 
     SIZE 25.2 BY 1.14 TOOLTIP "Assign a New PIN"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_AssignNewAll 
     LABEL "Assign New PIN to All" 
     SIZE 25.2 BY 1.14 TOOLTIP "Assign a New PIN to All Not Found Insureds"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_AssignSelected 
     LABEL "Assign Selected PIN" 
     SIZE 31.2 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Commit 
     LABEL "Commit All Assignement(s) Now" 
     SIZE 38.2 BY 1.14 TOOLTIP "Commit All Assigned PIN(s)"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U NO-FOCUS
     LABEL "Done" 
     SIZE 5.6 BY 1.38 TOOLTIP "Exit"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_RemoveAll 
     LABEL "Remove All PIN(s)" 
     SIZE 25.2 BY 1.14 TOOLTIP "Remove All PIN Assignements"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Find 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U NO-FOCUS
     LABEL "Find Person":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Manual Alpha-Seach".

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 24.4 BY 4.76 TOOLTIP "Hit % Column Description"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Gender AS CHARACTER FORMAT "X(256)":U INITIAL "(Female)" 
     VIEW-AS FILL-IN 
     SIZE 11.8 BY 1
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GroupName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Main Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 121.6 BY 1.05 TOOLTIP "Main Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Matching AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 50 BY 1.05 TOOLTIP "Insured's Name to Match"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Relation AS CHARACTER FORMAT "X(256)":U 
     LABEL "Relation" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_DOB AS CHARACTER FORMAT "X(10)" 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.6 BY 1.05 TOOLTIP "Insured's date of Birth"
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_Assigned AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Assigned" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Nbr. of Insureds with an Assigned PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Found AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Possibly Found" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Nbr. of Insureds Possibly Found on File"
     BGCOLOR 14 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_NotFound AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Not Found" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Nbr. of Insureds Not Found on File"
     BGCOLOR 14 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LI_Remaining AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Remaining" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05 TOOLTIP "Nbr. of Insureds with NO Assigned PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LL_Show AS LOGICAL INITIAL yes 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Not Found", yes,
"Found", no
     SIZE 43 BY 1 TOOLTIP "Select what to Show"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY DUPL-BRW FOR 
      T-RELATIONS, 
      PERSONS SCROLLING.

DEFINE QUERY INSURED-BRW FOR 
      T-CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DUPL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DUPL-BRW MAIN-Frame _FREEFORM
  QUERY DUPL-BRW NO-LOCK DISPLAY
      T-RELATIONS.To_PIN COLUMN-LABEL "Found PIN" COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      (IF (PERSONS.DOB_Day > 0) THEN (String(PERSONS.DOB_Day,"99/")) ELSE ("")) +
(IF (PERSONS.DOB_Month > 0) THEN (String(PERSONS.DOB_Month,"99/")) ELSE ("")) +
(IF (PERSONS.DOB_Year > 0) THEN 
(String(PERSONS.DOB_Year,"9999")) ELSE ("")) COLUMN-LABEL "Birth date" FORMAT "X(13)"
      Integer(T-RELATIONS.Notes) COLUMN-LABEL "Hit %" FORMAT ">>>9 %"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      (IF T-CODES.Frn_Short = Trim(String(T-RELATIONS.TO_PIN,">>>>>>>9")) THEN "* " ELSE "") + PERSONS.FirstName +  " "  +  (IF (PERSONS.Father <>  "" ) THEN (PERSONS.Father +  " " ) ELSE ("")) + PERSONS.Family +  (IF (PERSONS.Maiden <>  "" ) THEN (" (" + PERSONS.Maiden + ")") ELSE ("")) COLUMN-LABEL "Matching Person(s) (* = Selected)" FORMAT "X(45)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 82.4 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "List of Possible Matching Persons".

DEFINE BROWSE INSURED-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS INSURED-BRW MAIN-Frame _FREEFORM
  QUERY INSURED-BRW DISPLAY
      INTEGER (Substr(T-CODES.Tbl_Name,1,2) ) COLUMN-LABEL "D#" FORMAT ">>"
            COLUMN-FGCOLOR 4
      T-CODES.Eng_Full COLUMN-LABEL "Insured Name" COLUMN-FONT 4 FORMAT "X(49)"
      T-CODES.Frn_Short COLUMN-LABEL "PIN" FORMAT "X(11)" COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 69.4 BY 18.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Insured(s) NOT Found on File".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-Frame
     LC_GroupName AT ROW 1.1 COL 15.6 COLON-ALIGNED
     LL_Show AT ROW 2.24 COL 24.8 HELP
          "Select Option" NO-LABEL
     LI_NotFound AT ROW 2.24 COL 88 COLON-ALIGNED
     LI_Found AT ROW 2.24 COL 123.2 COLON-ALIGNED
     B_Find AT ROW 2.67 COL 142
     Btn_OK AT ROW 2.67 COL 147.6
     INSURED-BRW AT ROW 3.38 COL 1.6 HELP
          "List of Insureds that need a PIN"
     LI_Assigned AT ROW 3.43 COL 88 COLON-ALIGNED
     LI_Remaining AT ROW 3.43 COL 123.2 COLON-ALIGNED
     LC_Gender AT ROW 4.43 COL 140.4 COLON-ALIGNED NO-LABEL
     LD_DOB AT ROW 5.52 COL 81.4 COLON-ALIGNED
     LC_Matching AT ROW 5.52 COL 102.2 COLON-ALIGNED NO-LABEL
     DUPL-BRW AT ROW 6.71 COL 71.8 HELP
          "List of Possible Matching Persons"
     Btn_AssignNew AT ROW 18.19 COL 71.8
     LC_Notes AT ROW 18.19 COL 97.8 NO-LABEL
     Btn_AssignSelected AT ROW 18.19 COL 123
     Btn_AssignNewAll AT ROW 19.48 COL 71.8
     LC_Relation AT ROW 21.71 COL 9.6 COLON-ALIGNED
     Btn_Commit AT ROW 21.71 COL 32.8
     Btn_RemoveAll AT ROW 21.71 COL 71.8
     "Show:" VIEW-AS TEXT
          SIZE 6.8 BY 1 AT ROW 2.24 COL 17.2
     RECT-10 AT ROW 2.52 COL 141.2
     "Birth date" VIEW-AS TEXT
          SIZE 12.6 BY .67 AT ROW 4.76 COL 83.8
     "Insured's Name to Match:" VIEW-AS TEXT
          SIZE 30.8 BY .67 AT ROW 4.76 COL 104.8
     SPACE(19.59) SKIP(17.66)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Medical Insurance Dependant(s) Requiring PIN".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-Frame
                                                                        */
/* BROWSE-TAB INSURED-BRW Btn_OK MAIN-Frame */
/* BROWSE-TAB DUPL-BRW LC_Matching MAIN-Frame */
ASSIGN 
       FRAME MAIN-Frame:SCROLLABLE       = FALSE
       FRAME MAIN-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_Gender IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GroupName IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Matching IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_Notes IN FRAME MAIN-Frame
   NO-DISPLAY                                                           */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME MAIN-Frame        = TRUE.

/* SETTINGS FOR FILL-IN LC_Relation IN FRAME MAIN-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Relation:HIDDEN IN FRAME MAIN-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_DOB IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Assigned IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Found IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NotFound IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Remaining IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DUPL-BRW
/* Query rebuild information for BROWSE DUPL-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-RELATIONS
      WHERE T-RELATIONS.PIN = LI_PIN NO-LOCK,
      EACH PERSONS WHERE PERSONS.PIN = T-RELATIONS.To_PIN NO-LOCK
    BY T-RELATIONS.Notes DESCENDING.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _OrdList          = "ims.RELATIONS.Notes|no"
     _Where[1]         = "RELATIONS.PIN = LI_PIN"
     _JoinCode[2]      = "PERSONS.PIN = RELATIONS.To_PIN"
     _Query            is NOT OPENED
*/  /* BROWSE DUPL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE INSURED-BRW
/* Query rebuild information for BROWSE INSURED-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-CODES
      WHERE CODES.Code_Status = LL_Show NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "CODES.Code_Status = LL_Show"
     _Query            is OPENED
*/  /* BROWSE INSURED-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-Frame
/* Query rebuild information for DIALOG-BOX MAIN-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-Frame */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-Frame MAIN-Frame
ON WINDOW-CLOSE OF FRAME MAIN-Frame /* Medical Insurance Dependant(s) Requiring PIN */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_AssignNew
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_AssignNew MAIN-Frame
ON CHOOSE OF Btn_AssignNew IN FRAME MAIN-Frame /* Assign New PIN */
DO:
   FIND CURRENT T-CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-CODES THEN DO:
      IF T-CODES.Frn_Short = "" THEN
         ASSIGN T-CODES.Frn_Short = "New PIN"
                T-CODES.Repl_with = ""
                LI_Work = 1.
      ELSE DO:
         IF T-CODES.Frn_Short = "New PIN" THEN
            ASSIGN T-CODES.Frn_Short = ""
                   T-CODES.Repl_with = ""
                   LI_Work = -1.
         ELSE DO:
            ASSIGN LL_Work = no.
            MESSAGE T-CODES.Eng_Full + " has been Assigned the PIN: " + 
                    T-CODES.Frn_Short SKIP(1)
                    "Would you Still wish to Assign " +
                    (IF T-CODES.Arb_Full = "M" THEN "him" ELSE "her") +
                    "a New PIN?" 
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please Confirm"
             UPDATE LL_Work.
            IF NOT LL_Work THEN RETURN NO-APPLY.
            ASSIGN T-CODES.Frn_Short = "New PIN"
                   T-CODES.Repl_with = ""
                   LI_Work = 0.
         END.
      END.
   END.
   FIND CURRENT T-CODES NO-LOCK NO-ERROR.
   INSURED-BRW:REFRESH().
   RUN SetCounters (LI_Work).
   APPLY "ENTRY" TO INSURED-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_AssignNewAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_AssignNewAll MAIN-Frame
ON CHOOSE OF Btn_AssignNewAll IN FRAME MAIN-Frame /* Assign New PIN to All */
DO:
   FOR EACH T-CODES WHERE T-CODES.Code_Status = yes:
       IF T-CODES.Frn_Short = "" THEN
          ASSIGN LI_Work = 1.
       ELSE 
          ASSIGN LI_Work = 0.
       ASSIGN T-CODES.Frn_Short = "New PIN"
              T-CODES.Repl_with = "".
       RUN SetCounters (LI_Work).
   END.
   INSURED-BRW:REFRESH().
   APPLY "ENTRY" TO INSURED-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_AssignSelected
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_AssignSelected MAIN-Frame
ON CHOOSE OF Btn_AssignSelected IN FRAME MAIN-Frame /* Assign Selected PIN */
DO:
   FIND CURRENT T-CODES EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-CODES THEN DO:
      IF T-CODES.Frn_Short = "" THEN DO:
         RUN CheckDates.
         ASSIGN T-CODES.Frn_Short = TRIM(STRING(T-RELATIONS.TO_PIN,">>>>>>>9"))
                LI_Work = 1.
      END.
      ELSE DO:
         IF T-CODES.Frn_Short = "New PIN" THEN DO:
            ASSIGN LL_Work = no.
            MESSAGE T-CODES.Eng_Full + " has been Assigned a NEW PIN." SKIP(1)
                    "Would you Still wish to Assign " +
                    (IF T-CODES.Arb_Full = "M" THEN "him" ELSE "her") +
                    " the PIN: " +
                    TRIM(STRING(T-RELATIONS.TO_PIN,">>>>>>>9"))
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please Confirm"
             UPDATE LL_Work.
            IF NOT LL_Work THEN RETURN NO-APPLY.
            RUN CheckDates.
            ASSIGN T-CODES.Frn_Short = TRIM(STRING(T-RELATIONS.TO_PIN,">>>>>>>9"))
                   LI_Work = 0.
         END.
         ELSE DO:
            IF INTEGER(T-CODES.Frn_Short) = T-RELATIONS.TO_PIN THEN DO:
               ASSIGN LL_Work = no.
               MESSAGE T-CODES.Eng_Full + " has been Assigned the PIN: " + 
                       T-CODES.Frn_Short SKIP(1)
                       "Would you Still wish to REMOVE the Assigned PIN?"
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Please Confirm"
                UPDATE LL_Work.
               IF NOT LL_Work THEN RETURN NO-APPLY.
               ASSIGN T-CODES.Frn_Short = ""
                      LI_Work = -1.
            END.
            ELSE DO:
               ASSIGN LL_Work = no.
               MESSAGE T-CODES.Eng_Full + " has been Assigned the PIN: " + 
                       T-CODES.Frn_Short SKIP(1)
                       "Would you Still wish to Assign " +
                       (IF T-CODES.Arb_Full = "M" THEN "him" ELSE "her") +
                       " the PIN: " + 
                    TRIM(STRING(T-RELATIONS.TO_PIN,">>>>>>>9"))
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Please Confirm"
                UPDATE LL_Work.
               IF NOT LL_Work THEN RETURN NO-APPLY.
               RUN CheckDates.
               ASSIGN T-CODES.Frn_Short = TRIM(STRING(T-RELATIONS.TO_PIN,">>>>>>>9"))
                      LI_Work = 0.
            END.
         END.
      END.
   END.
   FIND CURRENT T-CODES NO-LOCK NO-ERROR.
   INSURED-BRW:REFRESH().
   RUN SetCounters (LI_Work).
   APPLY "ENTRY" TO INSURED-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Commit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Commit MAIN-Frame
ON CHOOSE OF Btn_Commit IN FRAME MAIN-Frame /* Commit All Assignement(s) Now */
DO:
   ASSIGN LL_Work = no.
   MESSAGE "You have " + TRIM(STRING(LI_Assigned,">>>,>>9")) + " PIN(s) Assigned so far," SKIP(1)
           "Sure you want to COMMIT All Assignments?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN AssignPINS.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-Frame
ON CHOOSE OF Btn_OK IN FRAME MAIN-Frame /* Done */
DO:
   IF LI_Remaining > 0 THEN DO:
      ASSIGN LL_Work = no.
      MESSAGE "You still have " + Trim(STRING(LI_Remaining,">>>,>>9")) +
              " Insured(s) with NO PIN Assigned." SKIP(1)
              "Would you Still wish to Close this Process?" 
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm"
        UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   IF LI_Assigned > 0 THEN DO:
      ASSIGN LL_Work = no.
      MESSAGE "You have Assigned PIN(s) to " + Trim(STRING(LI_Assigned,">>>,>>9")) +
              " Insured(s), that are Not yet Committed!" SKIP(1)
              "Note: Assigned PIN(s) will be Lost"       SKIP(1)
              "Would you Still wish to Close this Process?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm"
        UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_RemoveAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_RemoveAll MAIN-Frame
ON CHOOSE OF Btn_RemoveAll IN FRAME MAIN-Frame /* Remove All PIN(s) */
DO:
   ASSIGN LL_Work = no.
   MESSAGE "You have " + TRIM(STRING(LI_Assigned,">>>,>>9")) + " PIN(s) Assigned so far," SKIP(1)
           "Sure you want to REMOVE All Assignments?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.

   FOR EACH T-CODES:
       ASSIGN T-CODES.Frn_Short = ""
              T-CODES.Repl_with = "".
   END.
   ASSIGN LI_Assigned  = 0
          LI_Remaining = LI_NotFound + LI_Found
          Btn_Commit:SENSITIVE    = no
          Btn_RemoveAll:SENSITIVE = no.
   DISPLAY LI_Assigned LI_Remaining
      WITH FRAME MAIN-FRAME.
   INSURED-BRW:REFRESH().
   APPLY "ENTRY" TO INSURED-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Find MAIN-Frame
ON CHOOSE OF B_Find IN FRAME MAIN-Frame /* Find Person */
DO:
  ASSIGN LC_Work = "".
  RUN help\Persons.w(False, "", INPUT-OUTPUT LC_Work).
  IF LC_Work <> "" THEN DO:
     Assign LI_Work = INTEGER(ENTRY(1,LC_Work)).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DUPL-BRW
&Scoped-define SELF-NAME DUPL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DUPL-BRW MAIN-Frame
ON ENTRY OF DUPL-BRW IN FRAME MAIN-Frame
DO:
  APPLY "VALUE-CHANGED" TO DUPL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DUPL-BRW MAIN-Frame
ON LEFT-MOUSE-DBLCLICK OF DUPL-BRW IN FRAME MAIN-Frame
DO:
   IF AVAILABLE T-RELATIONS THEN DO:
      IF T-CODES.Frn_Short <> TRIM(STRING(T-RELATIONS.TO_PIN)) AND
         Btn_AssignSelected:SENSITIVE THEN 
         APPLY "CHOOSE" TO Btn_AssignSelected.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DUPL-BRW MAIN-Frame
ON VALUE-CHANGED OF DUPL-BRW IN FRAME MAIN-Frame
DO:
  IF AVAILABLE T-RELATIONS THEN DO:
     ASSIGN Btn_AssignNew:SENSITIVE = yes
            Btn_AssignNew:LABEL     = "Assign New PIN"
            Btn_AssignNew:TOOLTIP   = "Assign a NEW PIN for: " + T-CODES.Eng_Full
            Btn_AssignSelected:SENSITIVE = yes
            Btn_AssignSelected:LABEL     = "Assign Selected PIN"
            Btn_AssignSelected:TOOLTIP = "Assign PIN: " + 
                        TRIM(STRING(T-RELATIONS.TO_PIN,">>>>>>>9")) + " to: " +
                        T-CODES.Eng_Full.
      IF T-CODES.Frn_Short = "New PIN" THEN 
         ASSIGN Btn_AssignNew:LABEL     = "Remove Assigned PIN"
                Btn_AssignNew:TOOLTIP   = "Remove Assigned PIN for: " + T-CODES.Eng_Full.
      ELSE
         IF T-CODES.Frn_Short <> "" THEN DO:
            IF INTEGER(T-CODES.Frn_Short) = T-RELATIONS.TO_PIN THEN
               ASSIGN Btn_AssignSelected:LABEL   = "Remove Selected PIN"
                      Btn_AssignSelected:TOOLTIP = "Remove Selected PIN for: " + T-CODES.Eng_Full.
         END.
  END.
  ELSE DO:
     ASSIGN Btn_AssignNew:SENSITIVE = no
            Btn_AssignNew:TOOLTIP   = ""
            Btn_AssignSelected:SENSITIVE = no
            Btn_AssignSelected:TOOLTIP = "".       
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME INSURED-BRW
&Scoped-define SELF-NAME INSURED-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURED-BRW MAIN-Frame
ON ENTRY OF INSURED-BRW IN FRAME MAIN-Frame
DO:
   APPLY "VALUE-CHANGED" TO INSURED-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURED-BRW MAIN-Frame
ON VALUE-CHANGED OF INSURED-BRW IN FRAME MAIN-Frame
DO:
   IF AVAILABLE T-CODES THEN DO:
      ASSIGN LC_Relation = Entry(Integer(T-CODES.Eng_Short) + 1, "Self,Spouse,Child,Parent")
             LC_Matching = T-CODES.Eng_Full
             LC_Gender   = (IF T-CODES.Arb_Full = "M" THEN "(Male)" ELSE "(Female)")
             LD_DOB      = T-CODES.Code.
      DISPLAY LD_DOB LC_Relation LC_Matching LC_Gender
         WITH FRAME MAIN-FRAME.
      IF LL_Show THEN DO:
         HIDE DUPL-BRW IN FRAME MAIN-FRAME.
         ASSIGN LC_Notes = LC_NotFound.
         DISPLAY LC_Notes WITH FRAME MAIN-FRAME.
         ASSIGN Btn_AssignNewAll:VISIBLE   = yes
                Btn_AssignNewAll:SENSITIVE = yes.
         IF T-CODES.Frn_Short = "New PIN" THEN 
            ASSIGN Btn_AssignNew:SENSITIVE = yes
                   Btn_AssignNew:LABEL     = "Remove Assigned PIN"
                   Btn_AssignNew:TOOLTIP   = "Remove Assigned PIN for: " + T-CODES.Eng_Full.
         ELSE
            ASSIGN Btn_AssignNew:SENSITIVE = Yes
                   Btn_AssignNew:LABEL     = "Assign New PIN"
                   Btn_AssignNew:TOOLTIP   = "Assign a NEW PIN for: " + T-CODES.Eng_Full.

         ASSIGN Btn_AssignSelected:SENSITIVE = no
                Btn_AssignSelected:TOOLTIP   = "".
      END.
      ELSE DO:
         ASSIGN Btn_AssignNewAll:VISIBLE   = no
                LI_PIN = INTEGER(T-CODES.Tbl_Name)
                DUPL-BRW:TOOLTIP = "Possible Matches of: " + T-CODES.Eng_Full
                Btn_AssignNew:SENSITIVE = yes
                Btn_AssignNew:LABEL     = "Assign New PIN"
                Btn_AssignNew:TOOLTIP   = "Assign a NEW PIN for: " + T-CODES.Eng_Full
                Btn_AssignSelected:SENSITIVE = no
                Btn_AssignSelected:TOOLTIP = ""
                LC_Notes:SENSITIVE = yes.
         IF T-CODES.Frn_Short = "New PIN" THEN 
            ASSIGN Btn_AssignNew:LABEL     = "Remove Assigned PIN"
                   Btn_AssignNew:TOOLTIP   = "Remove Assigned PIN for: " + T-CODES.Eng_Full.
         ASSIGN LC_Notes = LC_HitNotes.
         DISPLAY LC_Notes WITH FRAME MAIN-FRAME.
         OPEN QUERY DUPL-BRW
                FOR EACH T-RELATIONS WHERE T-RELATIONS.PIN = LI_PIN NO-LOCK,
                    EACH PERSONS WHERE PERSONS.PIN = T-RELATIONS.To_PIN NO-LOCK
                 BY T-RELATIONS.Notes DESCENDING.
         DISPLAY DUPL-BRW
            WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN Btn_AssignNewAll:VISIBLE     = no
             Btn_AssignNew:SENSITIVE      = no
             Btn_AssignNew:TOOLTIP        = ""
             Btn_AssignSelected:SENSITIVE = no
             Btn_AssignSelected:TOOLTIP   = "".
      HIDE DUPL-BRW   LC_Notes
           LD_DOB LC_Relation LC_Matching
        IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Show MAIN-Frame
ON VALUE-CHANGED OF LL_Show IN FRAME MAIN-Frame
DO:
  ASSIGN LL_Show
         INSURED-BRW:TOOLTIP = (IF LL_Show THEN "Insured(s) NOT Found on File"
                                   ELSE "Insured(s) Possibly Found on File").
  OPEN QUERY INSURED-BRW
         FOR EACH T-CODES WHERE T-CODES.Code_Status = LL_Show NO-LOCK.
  APPLY "ENTRY" TO INSURED-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DUPL-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-Frame 


/* ***************************  Main Block  *************************** */
FIND FIRST T-MSMADEP NO-LOCK NO-ERROR.
  IF NOT AVAILABLE T-MSMADEP THEN RETURN "ERROR".

FIND PERSONS WHERE PERSONS.PIN = T-MSMADEP.PIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LC_CorLang    = PERSONS.Cor_Lang
       LC_GROUPName  = {incl\FullName.i}
       LI_MainPIN    = PERSONS.PIN
       LI_Found      = 0
       LI_NotFound   = 0
       LI_Assigned   = 0
       LI_Remaining  = 0
       CRLF          = Chr(13) + Chr(10)
       LC_NotFound   = "No Matching Person was Found on File!"
       LC_HitNotes   = "100 % Highly Problable" + CRLF +
                       "  98 % Very Probable" + CRLF +
                       "  96 % Probable" + CRLF +
                       "  94 % Possible" + CRLF +
                       "  92 % Likely" + CRLF +
                       "<90 % Unlikely" + CRLF +
                       "<50 % Most Unlikely".
FOR EACH T-CODES NO-LOCK:
    IF T-CODES.Code_Status THEN
       ASSIGN LI_NotFound = LI_NotFound + 1.
    ELSE
       ASSIGN LI_Found    = LI_Found    + 1.
END.
ASSIGN LI_Remaining = LI_NotFound + LI_Found.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   IF LI_NotFound = 0 THEN DO:
      ASSIGN LL_Show = no.
             INSURED-BRW:TOOLTIP = "Insured(s) Possibly Found on File".
   END.
   RUN enable_UI.
   RUN SetCounters (0).
   APPLY "VALUE-CHANGED" TO LL_Show.
   APPLY "ENTRY" TO INSURED-BRW.
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AssignPINS MAIN-Frame 
PROCEDURE AssignPINS :
/*------------------------------------------------------------------------------
  Purpose:     
-----------------------------------------------------------------------------*/
DEF VAR LI_DepNo      AS INT     NO-UNDO.
DEF VAR LC_RecType    AS CHAR    NO-UNDO.
DEF VAR LC_Done       AS CHAR    NO-UNDO.
DEF VAR LI_Errors     AS INT     NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Done   = ""
          LI_Errors = 0.
   FOR EACH T-CODES WHERE T-CODES.Frn_Short <> "" NO-LOCK:
       ASSIGN-PIN:
       DO TRANSACTION
          ON ENDKEY UNDO ASSIGN-PIN, LEAVE ASSIGN-PIN
          ON ERROR  UNDO ASSIGN-PIN, LEAVE ASSIGN-PIN
          ON STOP   UNDO ASSIGN-PIN, LEAVE ASSIGN-PIN
          ON QUIT   UNDO ASSIGN-PIN, LEAVE ASSIGN-PIN
          WITH FRAME MAIN-FRAME:
          ASSIGN LI_DepNo   = INTEGER(SUBSTR(T-CODES.Tbl_Name,1,2))
                 LC_RecType = T-CODES.Arb_Short.
          IF T-CODES.Frn_Short = "New PIN" THEN 
             LI_PIN = 0.
          ELSE
             LI_PIN = INTEGER(T-CODES.Frn_Short).
          FIND T-MSMADEP WHERE T-MSMADEP.Dep_No = LI_DepNo 
                               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE T-MSMADEP THEN UNDO ASSIGN-PIN, LEAVE ASSIGN-PIN.
          IF LI_PIN = 0 THEN DO:
             RUN CreatePerson (OUTPUT LI_PIN).
             IF RETURN-VALUE = "ERROR" THEN UNDO ASSIGN-PIN, LEAVE ASSIGN-PIN.
          END. 
          ASSIGN T-MSMADEP.PIN     = LI_PIN
                 T-MSMADEP.DepName = "||||"
                 LC_Done        = LC_Done + "," + TRIM(T-CODES.Tbl_Name).

          RUN CreateRelation (LI_PIN, LI_MainPIN, T-MSMADEP.DepRelation).
          IF RETURN-VALUE = "ERROR" THEN UNDO ASSIGN-PIN, LEAVE ASSIGN-PIN.

          IF SUBSTR(T-CODES.Repl_with,1,1) = "I" THEN DO:
             ASSIGN T-MSMADEP.DOB_Day   = INTEGER(ENTRY(2,T-CODES.Repl_with))
                    T-MSMADEP.DOB_Month = INTEGER(ENTRY(3,T-CODES.Repl_with))
                    T-MSMADEP.DOB_Year  = INTEGER(ENTRY(4,T-CODES.Repl_with)).
          END.
          ELSE DO:   
             IF SUBSTR(T-CODES.Repl_with,1,1) = "P" THEN DO: /* Update PERSONS */
                FIND PERSONS WHERE PERSONS.PIN = LI_PIN 
                             EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF NOT AVAILABLE PERSONS THEN UNDO ASSIGN-PIN, LEAVE ASSIGN-PIN.
                ASSIGN PERSONS.DOB_Day   = T-MSMADEP.DOB_Day
                       PERSONS.DOB_Month = T-MSMADEP.DOB_Month
                       PERSONS.DOB_Year  = T-MSMADEP.DOB_Year.
                RUN UpdateWordIndex (OUTPUT LC_Words).
                ASSIGN PERSONS.Word_index = LC_Words.
                FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
             END.
          END.
       END.
   END.
   
   IF LC_Done <> "" THEN 
      ASSIGN LC_Done = SUBSTR(LC_Done,2).
      
   FOR EACH T-CODES WHERE T-CODES.Frn_Short <> "":
       IF LOOKUP(TRIM(T-CODES.Tbl_Name), LC_Done) > 0 THEN
          DELETE T-CODES.
       ELSE
          ASSIGN LI_Errors = LI_Errors + 1.
   END.
   
   ASSIGN LI_NotFound = 0
          LI_Found    = 0
          LI_Assigned = 0.
   FOR EACH T-CODES NO-LOCK:
       IF T-CODES.Code_Status THEN
          ASSIGN LI_NotFound = LI_NotFound + 1.
       ELSE
          ASSIGN LI_Found    = LI_Found    + 1.
       IF T-CODES.Frn_Short <> "" THEN
          ASSIGN LI_Assigned = LI_Assigned + 1.
   END.
   ASSIGN LI_Remaining = LI_NotFound + LI_Found - LI_Assigned.
   RUN SetCounters (0).
   IF LI_NotFound = 0 THEN       
      ASSIGN LL_Show = no.
   ELSE
      ASSIGN LL_Show = yes.
   DISPLAY LI_NotFound
           LI_Found
           LL_Show
      WITH FRAME MAIN-FRAME.
   IF LI_Errors > 0 THEN DO:
      MESSAGE TRIM(STRING(LI_Errors, ">>>,>>9")) + " Errors were Encountered" SKIP
              "while Assigning PIN(s). Assignements are Kept on File"
         VIEW-AS ALERT-BOX ERROR.
   END.
   APPLY "VALUE-CHANGED" TO LL_Show.   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckDates MAIN-Frame 
PROCEDURE CheckDates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_PersonDOB  AS CHAR    NO-UNDO.
DEF VAR LC_Update     AS CHAR    NO-UNDO.   /* (P)ersons or (I)nsured Record */

DO WITH FRAME MAIN-FRAME:
         IF INTEGER(T-RELATIONS.Notes) < 90 THEN DO:
            MESSAGE "Match is " + 
                    (IF INTEGER(T-RELATIONS.Notes) < 50 THEN "most" ELSE "") +
                    " Unlikely to be True" SKIP(1)
               VIEW-AS ALERT-BOX WARNING.
         END.
         ASSIGN LC_PersonDOB = (IF (PERSONS.DOB_Day > 0) THEN (String(PERSONS.DOB_Day,"99/")) ELSE ("")) +
                               (IF (PERSONS.DOB_Month > 0) THEN (String(PERSONS.DOB_Month,"99/")) ELSE ("")) +
                               (IF (PERSONS.DOB_Year > 0) 
                                   THEN (String(PERSONS.DOB_Year,"9999")) 
                                   ELSE ("")).
         IF LC_PersonDOB <> T-CODES.Code THEN DO:
            ASSIGN LL_Work = no.
            IF LC_PersonDOB <> "" THEN DO:
               ASSIGN LC_Update = "I".
               MESSAGE "Dates of Birth are Different:" SKIP(1)
                       "- Yours is: " + T-CODES.Code     SKIP
                       "- On  file: " + LC_PersonDOB   SKIP(1)
                       "CONSIDER the Date On File?"
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Please Confirm"
                 UPDATE LL_Work.
         END.
         ELSE DO:
               ASSIGN LC_Update = "P".
               MESSAGE "Dates of Birth are Different:" SKIP(1)
                       "- Yours is: " + T-CODES.Code     SKIP
                       "- On  file: Unkown"            SKIP(1)
                       "UPDATE the Date On File?"
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Please Confirm"
                 UPDATE LL_Work.
         END.
         IF LL_Work THEN DO:
            IF LC_Update = "I" THEN
               ASSIGN T-CODES.Repl_With = "I" + "," +
                                        STRING(PERSONS.DOB_Day,"99") + "," +
                                        STRING(PERSONS.DOB_Month,"99") + "," +
                                        STRING(PERSONS.DOB_Year,"9999").
            ELSE
               ASSIGN T-CODES.Repl_With = "P".
         END.
         ELSE 
            ASSIGN T-CODES.Repl_With = "".
         END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePerson MAIN-Frame 
PROCEDURE CreatePerson :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PI_PIN    AS INT   NO-UNDO.

DO TRANSACTION
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND LAST PERSONS NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN
      PI_PIN = 1.
   ELSE DO:
      PI_PIN = INTEGER(SUBSTR(STRING(PERSONS.PIN,"99999999"),1,7)) + 1.
   END.
   RUN lib\CkPIN.p(INPUT-OUTPUT PI_PIN).
   CREATE PERSONS.
   ASSIGN PERSONS.PIN         = PI_PIN
          PERSONS.In_Date     = T-MSMADEP.EntryDate
          PERSONS.Status_Code = "0"
          PERSONS.Status_Date = T-MSMADEP.EntryDate
          PERSONS.Cor_Lang    = LC_CorLang
          PERSONS.DOB_Day     = T-MSMADEP.DOB_Day
          PERSONS.DOB_Month   = T-MSMADEP.DOB_Month
          PERSONS.DOB_Year    = T-MSMADEP.DOB_Year
          PERSONS.Gender      = T-MSMADEP.Gender
          PERSONS.FirstName   = ENTRY(1, T-MSMADEP.DepName, "|")
          PERSONS.Father      = ENTRY(2, T-MSMADEP.DepName, "|")
          PERSONS.Family      = ENTRY(3, T-MSMADEP.DepName, "|")
          PERSONS.Maiden      = ENTRY(4, T-MSMADEP.DepName, "|")
          PERSONS.Per_Title   = (IF T-MSMADEP.Gender = "M" 
                                    THEN "Mr."
                                    ELSE "Mrs.")
          PERSONS.Per_Title   = (IF T-MSMADEP.Gender = "F" AND
                                    T-MSMADEP.DepRelation = "2"
                                    THEN "Miss."
                                    ELSE PERSONS.Per_Title)            
          PERSONS.Prof_Code   = 0.

   RUN UpdateWordIndex (OUTPUT LC_Words).
      
   ASSIGN PERSONS.Word_index = LC_Words.  

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRelation MAIN-Frame 
PROCEDURE CreateRelation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_PIN      AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_Parent   AS INT   NO-UNDO.
DEF INPUT PARAMETER PC_Relation AS CHAR  NO-UNDO.

DO TRANSACTION
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   ASSIGN LI_Work = INTEGER(PC_Relation).
   /* MSMADED       DESCRIPTION     RELATIONS   DESCRIPTION
      -------       -----------     ---------   -----------
         1          Spouse              S       Spouse
         2          Child               C       Child
         3          Parent              P       Parent
         4          Other               F       Family Member
   */
   FIND RELATIONS WHERE RELATIONS.PIN    = PI_PIN
                     AND RELATIONS.To_PIN = PI_Parent NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RELATIONS THEN DO:
      CREATE RELATIONS.
      ASSIGN RELATIONS.PIN      = PI_PIN
             RELATIONS.To_PIN   = PI_Parent
             RELATIONS.Relation = ENTRY(LI_Work, "S,C,P,F").
          
      CREATE RELATIONS.
      ASSIGN RELATIONS.PIN      = PI_Parent
             RELATIONS.To_PIN   = PI_PIN
             RELATIONS.Relation = ENTRY(LI_Work, "S,P,C,F").
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-Frame _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-Frame _DEFAULT-ENABLE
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
  DISPLAY LC_GroupName LL_Show LI_NotFound LI_Found LI_Assigned LI_Remaining 
          LC_Gender LD_DOB LC_Matching 
      WITH FRAME MAIN-Frame.
  ENABLE LL_Show RECT-10 B_Find Btn_OK INSURED-BRW DUPL-BRW Btn_AssignNew 
         LC_Notes Btn_AssignSelected Btn_AssignNewAll Btn_Commit Btn_RemoveAll 
      WITH FRAME MAIN-Frame.
  VIEW FRAME MAIN-Frame.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCounters MAIN-Frame 
PROCEDURE SetCounters :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LI_Count AS INT    NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Assigned  = LI_Assigned  + LI_Count
          LI_Remaining = LI_Remaining - LI_Count
          Btn_Commit:SENSITIVE = (LI_Assigned > 0)
          Btn_RemoveAll:SENSITIVE = (LI_Assigned > 0).
   DISPLAY LI_Assigned
           LI_Remaining.   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateWordIndex MAIN-Frame 
PROCEDURE UpdateWordIndex :
/*------------------------------------------------------------------------------
  Purpose: UPDATE PERSONS Word-Index  
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PC_Words   AS CHAR NO-UNDO.
DEF VAR LC_IDCard               AS CHAR NO-UNDO.
DEF VAR i                       AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Words = "".
   RUN lib\AdjToken.p (PERSONS.FirstName, INPUT-OUTPUT LC_WORK).
   DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
      ASSIGN LC_Words = LC_Words + " %1" + ENTRY(i, LC_WORK," ").
   END.
   IF TRIM(PERSONS.Father) = "" THEN
      ASSIGN LC_Words = LC_Words + " %2_".
   ELSE DO:
      RUN lib\AdjToken.p (PERSONS.Father, INPUT-OUTPUT LC_WORK).
      DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
         ASSIGN LC_Words = LC_Words + " %2" + ENTRY(i, LC_WORK," ").
      END.
   END.
   RUN lib\AdjToken.p (PERSONS.Family, INPUT-OUTPUT LC_WORK).
   DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
      ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
   END.
   IF TRIM(PERSONS.Maiden) <> "" THEN DO:
      RUN lib\AdjToken.p (PERSONS.Maiden, INPUT-OUTPUT LC_WORK).
      DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
         ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
      END.
   END.                                                            
   IF TRIM(PERSONS.ID_Card) <> "" THEN DO:
      RUN lib\AdjIDCrd.p (PERSONS.ID_Card, INPUT-OUTPUT LC_IDCard).
      ASSIGN LC_Words = LC_Words + " %I" + PERSONS.ID_Type + "%" + LC_IDCard.
   END.
   ASSIGN LC_Words = LC_Words +
          " %D" + (IF Persons.DOB_Day > 0 THEN string(PERSONS.DOB_Day, "99") ELSE "_") +
          " %M" + (IF Persons.DOB_Month > 0 THEN string(PERSONS.DOB_Month, "99") ELSE "_") +
          " %Y" + (IF Persons.DOB_Year > 0 THEN string(PERSONS.DOB_Year, "9999") ELSE "_").

   IF PERSONS.Prof_Code > 0 THEN
      ASSIGN lc_Words = lc_Words + 
                        " %P" + trim(string(PERSONS.Prof_Code, ">>>>>9")).
           
   ASSIGN PC_Words = LC_Words + " $" + PERSONS.Gender.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


