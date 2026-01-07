&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: util\BldDbles.w
  Description: Build Persons DOUBLES table
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRun.i}
&ENDIF
/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LC_Code AS CHAR NO-UNDO.
DEF VAR LC_List      AS CHAR   NO-UNDO.
DEF VAR LC_First     AS CHAR   NO-UNDO.
DEF VAR LC_Father    AS CHAR   NO-UNDO.
DEF VAR LC_Family    AS CHAR   NO-UNDO.
DEF VAR LC_Maiden    AS CHAR   NO-UNDO.
DEF VAR LI_Hit       AS INT    NO-UNDO.
DEF VAR LC_HitList   AS CHAR   NO-UNDO.
DEF VAR LL_Person    AS LOG    NO-UNDO.
DEF VAR LL_Work      AS LOG    NO-UNDO.
DEF VAR LL_Halted    AS LOG    NO-UNDO.
DEF VAR LI_Work      AS INT    NO-UNDO.
DEF VAR LC_Work      AS CHAR   NO-UNDO.
DEF VAR i            AS INT    NO-UNDO.
DEF VAR LL_CanDoIt   AS LOG    NO-UNDO.
DEF VAR LI_OnFile    AS INT    NO-UNDO.
DEF VAR LI_Solved    AS INT    NO-UNDO.
DEF VAR LI_Done      AS INT    NO-UNDO.
DEF VAR LI_Unsolved  AS INT    NO-UNDO.
/* Progress Bar Variables */
DEF VAR PB_NRecords  AS INT          NO-UNDO.
DEF VAR PB_Total     AS INT          NO-UNDO.
DEF VAR iSinglePINS AS INT NO-UNDO.
DEF VAR LL_Access AS LOG NO-UNDO.

DEF BUFFER B-PERSONS FOR PERSONS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PERSONS DOUBLES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW DOUBLES.PIN ~
PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family ~
PERSONS.Gender ~
(IF PERSONS.DOB_Day > 0 then String(PERSONS.DOB_Day,"99")  ELSE "__") + "/" + (IF PERSONS.DOB_Month > 0 then string(PERSONS.DOB_Month, "99") ELSE "__") + "/" + (IF PERSONS.DOB_Year > 0 then string(PERSONS.DOB_Year, "9999") else "____") ~
DOUBLES.IsUsed 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH DOUBLES ~
      WHERE DOUBLES.IsUpdated = FALSE NO-LOCK, ~
      EACH PERSONS OF DOUBLES NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH DOUBLES ~
      WHERE DOUBLES.IsUpdated = FALSE NO-LOCK, ~
      EACH PERSONS OF DOUBLES NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW DOUBLES PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW DOUBLES
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define FIELDS-IN-QUERY-Dialog-Frame PERSONS.PIN 
&Scoped-define QUERY-STRING-Dialog-Frame FOR EACH PERSONS SHARE-LOCK
&Scoped-define OPEN-QUERY-Dialog-Frame OPEN QUERY Dialog-Frame FOR EACH PERSONS SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Dialog-Frame PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-Dialog-Frame PERSONS


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_Type Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS PERSONS.PIN 
&Scoped-define DISPLAYED-TABLES PERSONS
&Scoped-define FIRST-DISPLAYED-TABLE PERSONS
&Scoped-Define DISPLAYED-OBJECTS CB_Type cPerson LI_NbrToDo LC_Header ~
LI_TotalRecs LI_NbrRead LD_Done LI_Ambiguous LD_PctDoubles LD_PctDoublesAll ~
LC_Started LC_Ended LC_User 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Start" 
     SIZE 14 BY 1.14 TOOLTIP "Start Processing"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U INITIAL "Physical Persons" 
     LABEL "Type" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "All","Physical Persons","Moral Persons" 
     DROP-DOWN-LIST
     SIZE 24.2 BY 1 TOOLTIP "Type of agents"
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cPerson AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 52.2 BY 2.14
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE iPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Single Person PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Ended AS CHARACTER FORMAT " X(16)":U 
     LABEL "Ended at" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "  X(256)":U INITIAL " WARNING - This is a Lengthy Process" 
      VIEW-AS TEXT 
     SIZE 98.4 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Started AS CHARACTER FORMAT " X(16)":U 
     LABEL "Started at" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Done AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "% Done" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .67 TOOLTIP "% Done"
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_PctDoubles AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "%Ambuigous of Processed" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_PctDoublesAll AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "%Ambuigous of All" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Ambiguous AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Ambiguities Found" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_NbrRead AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Processed" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_NbrToDo AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "#Persons to Process" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_TotalRecs AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Persons on File" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .67 TOOLTIP "#Persons on File"
     BGCOLOR 15 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 98.4 BY 7.76.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      DOUBLES, 
      PERSONS SCROLLING.

DEFINE QUERY Dialog-Frame FOR 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Dialog-Frame _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      DOUBLES.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U WIDTH 10.6
            COLUMN-FGCOLOR 1 COLUMN-FONT 8
      PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family COLUMN-LABEL " Person's Name to Resolve" FORMAT "X(45)":U
            WIDTH 60 COLUMN-FGCOLOR 1
      PERSONS.Gender COLUMN-LABEL "G" FORMAT "X(1)":U WIDTH 2.4
            COLUMN-FGCOLOR 1
      (IF PERSONS.DOB_Day > 0 then String(PERSONS.DOB_Day,"99")  ELSE "__") + "/" + (IF PERSONS.DOB_Month > 0 then string(PERSONS.DOB_Month, "99") ELSE "__") + "/" + (IF PERSONS.DOB_Year > 0 then string(PERSONS.DOB_Year, "9999") else "____") COLUMN-LABEL "Birthdate" FORMAT "X(10)":U
            WIDTH 11.6 COLUMN-FGCOLOR 1 COLUMN-FONT 8
      DOUBLES.IsUsed FORMAT "yes/no":U WIDTH 6.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 98.4 BY 10.67
         FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     CB_Type AT ROW 2.43 COL 19.6 COLON-ALIGNED
     cPerson AT ROW 3.52 COL 46.6 NO-LABEL
     LI_NbrToDo AT ROW 3.57 COL 29.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     iPIN AT ROW 4.67 COL 29.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 8.67 COL 31.8
     Btn_Cancel AT ROW 8.67 COL 56
     MAIN-BRW AT ROW 10.1 COL 1.6 HELP
          "PIN(s) to Clean"
     LC_Header AT ROW 1.1 COL 1.6 NO-LABEL
     LI_TotalRecs AT ROW 2.62 COL 78 COLON-ALIGNED
     LI_NbrRead AT ROW 5.76 COL 29.8 COLON-ALIGNED
     LD_Done AT ROW 5.81 COL 78 COLON-ALIGNED
     LI_Ambiguous AT ROW 6.48 COL 29.8 COLON-ALIGNED
     LD_PctDoubles AT ROW 6.52 COL 78 COLON-ALIGNED
     PERSONS.PIN AT ROW 7.19 COL 29.8 COLON-ALIGNED
          LABEL "PIN" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LD_PctDoublesAll AT ROW 7.19 COL 78 COLON-ALIGNED
     LC_Started AT ROW 7.86 COL 29.8 COLON-ALIGNED
     LC_Ended AT ROW 7.86 COL 78 COLON-ALIGNED
     LC_User AT ROW 8.52 COL 78 COLON-ALIGNED
     RECT-1 AT ROW 2.24 COL 1.6
     SPACE(0.79) SKIP(10.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Building List of Doubles".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Cancel Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_OK IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cPerson IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       cPerson:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR FILL-IN iPIN IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iPIN:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Ended IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Started IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_User IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Done IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_PctDoubles IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_PctDoublesAll IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Ambiguous IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrRead IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrToDo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_TotalRecs IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:HIDDEN  IN FRAME Dialog-Frame                = TRUE.

/* SETTINGS FOR FILL-IN PERSONS.PIN IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _TblList          = "ims.PERSONS"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.DOUBLES,ims.PERSONS OF ims.DOUBLES"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "DOUBLES.IsUpdated = FALSE"
     _FldNameList[1]   > ims.DOUBLES.PIN
"DOUBLES.PIN" "PIN" ? "integer" ? 1 8 ? ? ? no ? no no "10.6" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" ""  + PERSONS.Family" " Person's Name to Resolve" "X(45)" ? ? 1 ? ? ? ? no ? no no "60" yes no no "U" "" ""
     _FldNameList[3]   > ims.PERSONS.Gender
"PERSONS.Gender" "G" ? "character" ? 1 ? ? ? ? no ? no no "2.4" yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF PERSONS.DOB_Day > 0 then String(PERSONS.DOB_Day,""99"")  ELSE ""__"") + ""/"" + (IF PERSONS.DOB_Month > 0 then string(PERSONS.DOB_Month, ""99"") ELSE ""__"") + ""/"" + (IF PERSONS.DOB_Year > 0 then string(PERSONS.DOB_Year, ""9999"") else ""____"")" "Birthdate" "X(10)" ? ? 1 8 ? ? ? no ? no no "11.6" yes no no "U" "" ""
     _FldNameList[5]   > ims.DOUBLES.IsUsed
"DOUBLES.IsUsed" ? ? "logical" ? ? ? ? ? ? no ? no no "6.2" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Building List of Doubles */
DO:
   APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
      LL_Halted = yes.
      RETURN NO-APPLY.
   END.
   IF LC_Code = "1" AND 
      iSinglePINS > 0 THEN DO:
      RUN CreateTxtFile.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Start */
DO:
   IF CB_Type:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Please Select Type First!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LI_NbrToDo
          LI_NbrToDo:SENSITIVE = no
          Btn_OK:SENSITIVE = no
          Btn_Cancel:SENSITIVE = yes
          CB_Type:SENSITIVE = NO
          Btn_Cancel:LABEL = "Stop"
          LC_Started = STRING(TIME, "HH:MM:SS").
   DISPLAY LC_Started WITH FRAME Dialog-Frame.
   RUN FindDoubles.
   IF LC_Code <> "1" THEN DO:
       RUN CreateTxtFile.
       ASSIGN  LC_Ended = STRING(TIME, "HH:MM:SS").
       DISPLAY LC_Ended
          WITH FRAME Dialog-Frame.
       ASSIGN Btn_Cancel:LABEL = "Done".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type Dialog-Frame
ON VALUE-CHANGED OF CB_Type IN FRAME Dialog-Frame /* Type */
DO:
   ASSIGN {&SELF-NAME}
          LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   CASE LC_Work:
        WHEN "ALL" THEN LC_Code = "MFIBJOG".
        WHEN "Physical Persons" THEN LC_Code = "MF".
        WHEN "Moral Persons" THEN LC_Code = "IBJOG".
        WHEN "One Single Person" THEN LC_Code = "1".
   END CASE.
   IF LC_Code = "1" THEN DO:
      ASSIGN iPIN:SENSITIVE = YES
             iPIN:SCREEN-VALUE = "0"
             cPerson:VISIBLE = YES
             LI_NbrToDo:SENSITIVE = NO
             Btn_OK:SENSITIVE = NO
             cPerson:SCREEN-VALUE = "Enter PIN of Person you wish to Find Doubles for"
             Btn_OK:LABEL = "Add".
      DISPLAY MAIN-BRW WITH FRAME Dialog-Frame.
      OPEN QUERY MAIN-BRW
             FOR EACH DOUBLES WHERE DOUBLES.IsUpdated = FALSE NO-LOCK,
                 EACH PERSONS OF DOUBLES NO-LOCK.
      ENABLE MAIN-BRW WITH FRAME Dialog-Frame.
      APPLY "ENTRY" TO iPIN.
   END.
   ELSE DO:
      CLOSE QUERY MAIN-BRW.
      HIDE MAIN-BRW IN FRAME Dialog-Frame.
      RUN lib\SysParam.p ("_SYSTEM.INI", "_SYSTEM-ACCESS", OUTPUT LC_Work).
      IF RETURN-VALUE = "ERROR" THEN 
         LL_Access = no.
      ELSE
         LL_Access = (LC_Work = "yes").
      IF LL_Access 
/*          AND NOT GL_Develop  */
          THEN DO:
          MESSAGE "Building the Doubles List in Batch Mode" SKIP(1)
                  "Requires an Exclusive Access to the" SKIP(1)
                  "Database. Please Stop Access and Retry." SKIP(1)
             VIEW-AS ALERT-BOX INFORMATION
            TITLE "Exclusive Access is Required!".
          APPLY "CHOOSE" TO Btn_Cancel.
          RETURN NO-APPLY.
      END.
      ASSIGN iPIN:SCREEN-VALUE = ""
             iPIN:SENSITIVE = NO
             cPerson:VISIBLE = NO
             LI_NbrToDo:SENSITIVE = GL_Develop
             Btn_OK:SENSITIVE = YES
             LL_Work = no.
      IF LI_OnFile > 0 THEN DO:
          MESSAGE "A Doubles List Already Exists, with:" SKIP(1)
                  LI_OnFile "Records on File," LI_UnSolved "Unsolved Cases," SKIP
                  LI_Solved "Solved Cases, with" LI_Done "Updated Cases."    SKIP(1)
                  "If you Proceed, a Whole NEW List will be" SKIP 
                  "Created and the Current List will be Lost." SKIP(1)
                  "        Would you like to Proceed?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
           UPDATE LL_Work.
          IF NOT LL_Work THEN DO: 
             APPLY "CHOOSE" TO Btn_Cancel.
             RETURN NO-APPLY.
          END.
          ASSIGN LC_Header = "Existing Doubles List will be Lost.".
          DISPLAY LC_Header WITH FRAME Dialog-Frame.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Dialog-Frame
ON HELP OF iPIN IN FRAME Dialog-Frame /* Single Person PIN */
DO:
    ASSIGN LC_Work = "".
    RUN help\Persons.w(False, "", INPUT-OUTPUT LC_Work).
    IF LC_Work <> "" THEN DO:
       ASSIGN iPIN:SCREEN-VALUE = ENTRY(1,LC_Work).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Dialog-Frame
ON LEAVE OF iPIN IN FRAME Dialog-Frame /* Single Person PIN */
DO:
   ASSIGN iPIN.
   IF iPIN > 0 THEN DO:
      FIND PERSONS WHERE PERSONS.PIN = iPIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         ASSIGN cPerson:SCREEN-VALUE = "Entered PIN was NOT Found!"
                Btn_OK:SENSITIVE = NO.
      END.
      ELSE DO:
         ASSIGN cPerson:SCREEN-VALUE = {incl\FullName.i}.
         IF PERSONS.Status_Code = "7" THEN DO:
            ASSIGN cPerson:SCREEN-VALUE = cPerson:SCREEN-VALUE + CHR(10) +
                           "-> Already Flagged as Double!"
                   Btn_OK:SENSITIVE = NO.
            MESSAGE cPerson:SCREEN-VALUE SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
         END.
         ELSE DO:
            FIND DOUBLES WHERE DOUBLES.PIN = iPIN NO-LOCK NO-ERROR.
            IF AVAILABLE DOUBLES THEN DO:
                IF DOUBLES.PIN <> DOUBLES.NewPIN THEN DO:
                    ASSIGN cPerson:SCREEN-VALUE = cPerson:SCREEN-VALUE + CHR(10) +
                                   "-> Already Exists in DOUBLES Table!"
                           Btn_OK:SENSITIVE = NO.
                    MESSAGE cPerson:SCREEN-VALUE SKIP(1)
                        VIEW-AS ALERT-BOX ERROR.
                END.
            END.
            ELSE DO: 
               ASSIGN Btn_OK:SENSITIVE = YES.
            END.
         END.
         RUN CheckValidPIN (iPIN).
         IF RETURN-VALUE <> "" THEN DO:
             ASSIGN cPerson:SCREEN-VALUE = cPerson:SCREEN-VALUE + CHR(10) +
                            "-> " + RETURN-VALUE
                    Btn_OK:SENSITIVE = NO.
             MESSAGE cPerson:SCREEN-VALUE SKIP(1)
                 VIEW-AS ALERT-BOX ERROR.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN Btn_OK:SENSITIVE = NO.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_NbrToDo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_NbrToDo Dialog-Frame
ON LEAVE OF LI_NbrToDo IN FRAME Dialog-Frame /* #Persons to Process */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON ROW-DISPLAY OF MAIN-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE DOUBLES THEN DO:
      IF DOUBLES.NewPIN > 0 THEN DO:
         IF DOUBLES.PIN = DOUBLES.NewPIN THEN DO:
            ASSIGN DOUBLES.PIN:BGCOLOR IN BROWSE MAIN-BRW = 9
                   DOUBLES.PIN:FGCOLOR IN BROWSE MAIN-BRW = 15.
         END.
         ELSE DO:
             ASSIGN DOUBLES.PIN:BGCOLOR IN BROWSE MAIN-BRW = 12
                    DOUBLES.PIN:FGCOLOR IN BROWSE MAIN-BRW = 15.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE DOUBLES THEN DO:
   END.
   ELSE DO:
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
{incl\SnglMode.i}
/**************
LC_Code = "".
for each CODES WHERE CODES.Tbl_Name = "entity type"  NO-LOCK .
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Missing Entity Type Data!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   CB_Type:LIST-ITEMS = CB_Type:LIST-ITEMS +  "," + CODES.Code + "|" + TRIM(CODES.Eng_Full).
END.

**************/          

RUN lib\CanDoIt.p  ("BldDoubles", "BUILD-LIST", OUTPUT LL_CanDoIt).
IF NOT LL_CanDoIt THEN DO:
   LC_Work = "*** Unauthorized Attempt to Build Doubles List ***".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   RUN DBSyslog IN DQ-LIB1 ("DB", "UnAuthorized", 99, LC_Work).
   MESSAGE "Sorry, but you're not Authorized to run this Process." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  &ENDIF
   RETURN.
END.
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   ASSIGN LC_User = GC_UserID
       LC_Code = "MF".
   RUN enable_UI.
   ASSIGN LI_NbrToDo:VISIBLE = GL_Develop.
   FIND FIRST DOUBLES NO-LOCK NO-ERROR.
   IF AVAILABLE DOUBLES THEN DO:
      ASSIGN LI_OnFile   = 0
             LI_Solved   = 0
             LI_Done     = 0
             LI_Unsolved = 0
             LC_Header   = "Doubles List Already Exists, Counting Records...".
      DISPLAY LC_Header WITH FRAME Dialog-Frame.
      FOR EACH DOUBLES NO-LOCK:
          ASSIGN LI_OnFile = LI_OnFile + 1.
          IF DOUBLES.NewPIN = 0 THEN DO:
             ASSIGN LI_UnSolved = LI_UnSolved + 1.
          END.
          ELSE DO:
             IF DOUBLES.PIN <> DOUBLES.NewPIN THEN DO:
                ASSIGN LI_Solved   = LI_Solved   + 1
                       LI_Done     = LI_Done + (IF DOUBLES.IsUpdated THEN 1 ELSE 0).
             END.
          END.
      END.
      LC_Header = " WARNING - This is a Lengthy Process".
      DISPLAY LC_Header WITH FRAME Dialog-Frame.
   END.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckValidPIN Dialog-Frame 
PROCEDURE CheckValidPIN :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_PIN AS INT NO-UNDO.
DO WITH FRAME Dialog-Frame:
   FIND BANKS WHERE BANKS.PIN = PI_PIN NO-LOCK NO-ERROR.
   IF AVAILABLE BANKS THEN DO:
      RETURN "is a BANK".
   END.
   FIND HOSPITAL WHERE HOSPITAL.PIN = PI_PIN NO-LOCK NO-ERROR.
   IF AVAILABLE HOSPITAL THEN DO:
      RETURN "is a Health Care Provider!".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmStop Dialog-Frame 
PROCEDURE ConfirmStop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LL_Halted = no.
   MESSAGE "The Running Process was Halted!"  SKIP(1)
           "Sure you wish to STOP Processing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Halted.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTxtFile Dialog-Frame 
PROCEDURE CreateTxtFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO:
   OUTPUT TO C:\IMS\TxtDoubles.txt.
   FOR EACH DOUBLES NO-LOCK:
       EXPORT DOUBLES.
   END.
   OUTPUT CLOSE.
   ASSIGN LC_Work = "Build Doubles File Export - " + " (" +
                    Trim(String(LI_NbrRead)) + " Processed (" +
                    Trim(String(LD_Done,">>9.99 %")) + ") Done - " +
                    Trim(String(LI_Ambiguous)) + " Ambiguous Found." +
                    " File Exported to: C:\IMS\TxtDoubles.txt".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   RUN DBSysLog IN DQ-LIB1 ("DBL", "BuildExport", 90, LC_Work).
/*    MESSAGE "File Exported to C:\IMS\TxtDoubles.txt" SKIP(1)  */
/*        VIEW-AS ALERT-BOX INFORMATION.                        */
END. 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteDoubles Dialog-Frame 
PROCEDURE DeleteDoubles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iCount AS INT NO-UNDO.
DO WITH FRAME Dialog-Frame:
   ASSIGN PB_NRecords = 0
          LD_Done     = 0.
   DISPLAY LD_Done WITH FRAME Dialog-Frame.
   REPEAT TRANSACTION:
       FOR EACH DOUBLES EXCLUSIVE iCount = 1 TO 500:
           DELETE DOUBLES.
       END.
       ASSIGN PB_NRecords = PB_NRecords + 500
              LD_Done     = ROUND((PB_NRecords * 100) / PB_Total, 2).
       DISPLAY LD_Done WITH FRAME Dialog-Frame.
       IF NOT CAN-FIND(FIRST DOUBLES NO-LOCK) THEN LEAVE.
   END.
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
  DISPLAY CB_Type cPerson LI_NbrToDo LC_Header LI_TotalRecs LI_NbrRead LD_Done 
          LI_Ambiguous LD_PctDoubles LD_PctDoublesAll LC_Started LC_Ended 
          LC_User 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.PIN 
      WITH FRAME Dialog-Frame.
  ENABLE CB_Type Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindDoubles Dialog-Frame 
PROCEDURE FindDoubles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_BYear AS INT NO-UNDO.
DEF VAR LI_PYear AS INT NO-UNDO.

DO WITH FRAME Dialog-Frame:
   IF LC_Code = "1" THEN DO:
      IF AVAILABLE PERSONS THEN DO:
         RUN ProcessRecord.
         LC_Work = "PIN: " + iPIN:SCREEN-VALUE + " " +
                   REPLACE(cPerson:SCREEN-VALUE, ",", " ").
         RUN SysLog IN DQ-LIB1 (LC_Work).
         RUN DBSysLog IN DQ-LIB1 ("DBL", "BuildOnePIN", 90, LC_Work).
         ASSIGN CB_Type:SENSITIVE = NO
                Btn_Cancel:LABEL = "Done"
                iSinglePINS = iSinglePINS + 1
                LI_NbrRead = LI_NbrRead + 1.
         DISPLAY LI_NbrRead
                 LI_Ambiguous
                 LD_PctDoubles
                 LD_PctDoublesAll
                 PERSONS.PIN
            WITH FRAME Dialog-Frame.
      END.
      RETURN "".
   END.
   ASSIGN LC_Header = "Deleting Existing List, Please wait...".
   DISPLAY LC_Header WITH FRAME Dialog-Frame.
   ASSIGN PB_Total = LI_OnFile.
   RUN DeleteDoubles.
   LC_Work = "Build Doubles - " + Trim(String(LI_OnFile)) + " Records/File Deleted (" +
       Trim(String(LI_Unsolved)) + " Unsolved- " +
       Trim(String(LI_Solved)) + " Solved- "   +
       Trim(String(LI_Done)) + " Updated)".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   RUN DBSysLog IN DQ-LIB1 ("DBL", "DeleteDoubles", 90, LC_Work).
   ASSIGN LI_Ambiguous = 0
          LI_NbrRead   = 0
          LL_Halted    = no.
   ASSIGN LC_Header = "Counting Persons/File, Please wait... it'll take around 2 minutes".
   DISPLAY LC_Header WITH FRAME Dialog-Frame.
   /* Count Records */
   {incl\DBCount.i &DB-TABLE     = "PERSONS" 
                   &WHERE-CLAUSE = " " 
                   &COUNTER      = "PB_Total"}
   ASSIGN LI_TotalRecs = PB_Total
          LC_Header    = "Building New Doubles List, Please wait... (or press Stop to Interrupt)".
   DISPLAY LC_Header LI_TotalRecs WITH FRAME Dialog-Frame.
   LC_Work = "Build Doubles - " + Trim(String(LI_TotalRecs)) +
                          " Persons/File - Started.".
   RUN SetProgressBar(0).
   RUN SysLog IN DQ-LIB1 (LC_Work).
   RUN DBSysLog IN DQ-LIB1 ("DBL", "BuildDoubles", 90, LC_Work).
   
   MAIN-LOOP:
      FOR EACH PERSONS WHERE PERSONS.PIN > 0
                         AND INDEX(LC_Code, PERSONS.Gender) > 0 
                         AND INDEX("79", PERSONS.Status_Code) = 0 NO-LOCK:
/*      IF LC_CODE <> "" THEN DO:
         IF PERSONS.Gender <> LC_Code THEN NEXT.
         END.*/
      PROCESS EVENTS.
      IF LL_Halted THEN DO:
         RUN ConfirmStop.
         IF LL_Halted THEN LEAVE MAIN-LOOP.
      END.
      RUN ProcessRecord.
      IF (LI_NbrRead MODULO 100) = 0 THEN DO:
          DISPLAY LI_NbrRead
                  LI_Ambiguous
                  LD_PctDoubles
                  LD_PctDoublesAll
                  PERSONS.PIN
             WITH FRAME Dialog-Frame.
          RUN SetProgressBar(1).
      END.
      IF GL_Develop AND 
         LI_NbrToDo > 0 AND
         LI_NbrRead >= LI_NbrToDo THEN LEAVE MAIN-LOOP.
   END.
   
   IF LL_Halted THEN DO:
      ASSIGN LC_Header = "Process was Interrupted by User".
   END.
   ELSE
      ASSIGN LD_Done = 100
       LD_PctDoubles    = Round((LI_Ambiguous * 100 / LI_NbrRead),2)
       LD_PctDoublesAll = Round((LI_Ambiguous * 100 / LI_NbrRead),2)
       LC_Header = "New Doubles List Successfully Created"
       LC_Work = "Build Doubles - " + LC_Header + " (" +
                       Trim(String(LI_NbrRead)) + " Processed (" +
                       Trim(String(LD_Done,">>9.99 %")) + ") Done - " +
                       Trim(String(LI_Ambiguous)) + " Ambiguous Found.".
   RUN SysLog IN DQ-LIB1 (LC_Work).
   RUN DBSysLog IN DQ-LIB1 ("DBL", "BuildDoubles", 90, LC_Work).
   DISPLAY LI_NbrRead LC_Header LD_Done
           LI_Ambiguous
           LD_PctDoubles LD_PctDoublesAll
      WITH FRAME Dialog-Frame.
   
   RETURN  "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessRecord Dialog-Frame 
PROCEDURE ProcessRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    IF INDEX("MF", PERSONS.Gender) > 0 THEN
       ASSIGN LC_First   = PERSONS.FirstName
              LC_Father  = PERSONS.Father 
              LC_Family  = PERSONS.Family 
              LC_Maiden  = PERSONS.Maiden
              LL_Person  = yes.
    ELSE
       ASSIGN LC_First   = PERSONS.FirstName
              LC_Father  = ""
              LC_Family  = ""
              LC_Maiden  = PERSONS.Maiden
              LL_Person  = no.

    ASSIGN LI_NbrRead = LI_NbrRead + 1.

    RUN util\GetDBles.p (PERSONS.PIN, PERSONS.Gender,
                         LC_First, LC_Father, LC_Family, LC_Maiden,
                         PERSONS.DOB_Day, 
                         PERSONS.DOB_Month, 
                         PERSONS.DOB_Year, 
                         OUTPUT LC_List).
    IF LC_List <> "" THEN DO:
       CREATE DOUBLES.
       ASSIGN DOUBLES.PIN            = PERSONS.PIN
              DOUBLES.DuplicateList  = LC_List
              DOUBLES.HitList        = ""
              DOUBLES.IsUpdated      = no
              DOUBLES.NewPIN         = 0.
       RUN util\IsPINUsed.p (PERSONS.PIN, PERSONS.Gender).
       ASSIGN DOUBLES.IsUsed = (RETURN-VALUE = "Yes").
       FOR EACH RELATIONS WHERE RELATIONS.PIN = PERSONS.PIN
                            AND RELATIONS.Relation = "R" NO-LOCK:
           ASSIGN DOUBLES.NewPIN = DOUBLES.PIN.
           LEAVE.
       END.
       ASSIGN 
          LI_Work = NUM-ENTRIES(LC_List)
              LI_Ambiguous     = LI_Ambiguous + 1
              LD_PctDoubles    = Round((LI_Ambiguous * 100 / LI_NbrRead),2)
              LD_PctDoublesAll = Round((LI_Ambiguous * 100 / LI_TotalRecs),2)
              LC_HitList       = "".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Dialog-Frame 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Dialog-Frame:
   IF iIncrementValue = 0 THEN
      ASSIGN /*chCtrlFrame:CONTROLS:ITEM(1):Value = 0*/
             PB_NRecords = 0
             LD_Done     = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + 100
             LD_Done     = ROUND((PB_NRecords * 100) / PB_Total, 2)
             /*chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total*/.
   DISPLAY LD_Done
      WITH FRAME Dialog-Frame.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

