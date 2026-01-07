&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-DOUBLES FOR DOUBLES.
DEFINE BUFFER B-PERSONS FOR PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
  File: util\DblClean.w
  Description: Clean DOUBLE PINs Flagged in DOUBLES Table
        Notes: - BANKS ARE EXCLUDED.
               - HOSPITALS ARE EXCLUDED.
------------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF

&SCOPED-DEFINE DOCUMENTS-DIR        "_DOCUMENTS-DIR"

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LC_List      AS CHAR   NO-UNDO.
DEF VAR LL_Work      AS LOG    NO-UNDO.
DEF VAR LL_Halted    AS LOG    NO-UNDO.
DEF VAR LL_Done      AS LOG    NO-UNDO.
DEF VAR LI_Work      AS INT    NO-UNDO.
DEF VAR LC_Work      AS CHAR   NO-UNDO.
DEF VAR i            AS INT    NO-UNDO.
DEF VAR LL_CanDoIt   AS LOG    NO-UNDO.
DEF VAR LI_DoneOK    AS INT    NO-UNDO.
DEF VAR LC_FileName  AS CHAR   NO-UNDO.
DEF VAR LC_FilesLoc  AS CHAR   NO-UNDO.
DEF VAR cTable AS CHAR NO-UNDO.
DEF VAR iFile AS INT NO-UNDO.
DEF VAR cLogFile AS CHAR NO-UNDO.
DEF VAR cFile AS CHAR NO-UNDO.
DEF VAR LI_Created AS INT NO-UNDO.

DEF NEW SHARED STREAM DblStream.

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
&Scoped-define INTERNAL-TABLES DOUBLES PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW DOUBLES.PIN ~
PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family ~
DOUBLES.NewPIN DOUBLES.IsUpdated DOUBLES.IsUsed 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH DOUBLES ~
      WHERE DOUBLES.NewPIN > 0 ~
 AND DOUBLES.IsUpdated = FALSE ~
 AND DOUBLES.PIN <> DOUBLES.NewPIN NO-LOCK, ~
      EACH PERSONS OF DOUBLES NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH DOUBLES ~
      WHERE DOUBLES.NewPIN > 0 ~
 AND DOUBLES.IsUpdated = FALSE ~
 AND DOUBLES.PIN <> DOUBLES.NewPIN NO-LOCK, ~
      EACH PERSONS OF DOUBLES NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW DOUBLES PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW DOUBLES
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW Bn_BuildFiles Btn_Cancel RECT-11 
&Scoped-Define DISPLAYED-OBJECTS LC_Running LI_NbrRead LC_User LI_Total ~
LI_Done LD_PctDone LD_PctRem LI_Errors LC_Started LI_Skipped LC_Ended 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_BuildFiles 
     LABEL "Build Files" 
     SIZE 33 BY 1.14.

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Start" 
     SIZE 14 BY 1.14 TOOLTIP "Start Processing"
     BGCOLOR 8 .

DEFINE VARIABLE cEditor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL LARGE
     SIZE 104.4 BY 11.76
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cReplaceName AS CHARACTER FORMAT " X(256)":U 
     LABEL "Replaced by" 
      VIEW-AS TEXT 
     SIZE 88.8 BY .81
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Ended AS CHARACTER FORMAT " X(16)":U 
     LABEL "Ended at" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Running AS CHARACTER FORMAT " X(256)":U INITIAL " Cleaning Doubles..." 
      VIEW-AS TEXT 
     SIZE 104 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Started AS CHARACTER FORMAT " X(16)":U 
     LABEL "Started at" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 4 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT " X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 21.4 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_PctDone AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "%Done" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_PctRem AS DECIMAL FORMAT " >>9.99 %":U INITIAL 100 
     LABEL "%Remaining" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Done AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Done" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Errors AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Errors" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_NbrRead AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Records Read" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Skipped AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Skipped" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 2 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Total AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
     LABEL "#Doubles" 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 7 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 104 BY 5.67.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      DOUBLES, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Dialog-Frame _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      DOUBLES.PIN COLUMN-LABEL " Old  PIN" FORMAT ">>>>>>>9":U
            WIDTH 10.6 COLUMN-FGCOLOR 12 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family COLUMN-LABEL " Person's Name to Replace" FORMAT "X(45)":U
            WIDTH 61.6
      DOUBLES.NewPIN FORMAT ">>>>>>9":U WIDTH 12.8 COLUMN-FGCOLOR 9 COLUMN-FONT 8
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      DOUBLES.IsUpdated FORMAT "yes/":U WIDTH 6.2 COLUMN-FGCOLOR 9 COLUMN-FONT 8
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      DOUBLES.IsUsed FORMAT "/no":U LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 104.4 BY 10.67
         FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     MAIN-BRW AT ROW 1.19 COL 1.8 HELP
          "PIN(s) to Clean"
     cEditor AT ROW 1.19 COL 1.8 NO-LABEL
     Bn_BuildFiles AT ROW 14.38 COL 36.4
     Btn_OK AT ROW 18.52 COL 22
     Btn_Cancel AT ROW 18.52 COL 69.4
     cReplaceName AT ROW 12 COL 15.4 COLON-ALIGNED
     LC_Running AT ROW 13.05 COL 2.2 NO-LABEL
     LI_NbrRead AT ROW 14.38 COL 20 COLON-ALIGNED
     LC_User AT ROW 14.38 COL 81.4 COLON-ALIGNED
     LI_Total AT ROW 15.1 COL 20 COLON-ALIGNED
     LI_Done AT ROW 15.86 COL 20 COLON-ALIGNED
     LD_PctDone AT ROW 15.86 COL 45.4 COLON-ALIGNED
     LD_PctRem AT ROW 15.86 COL 88.8 COLON-ALIGNED
     LI_Errors AT ROW 16.57 COL 20 COLON-ALIGNED
     LC_Started AT ROW 16.95 COL 67.4 COLON-ALIGNED
     LI_Skipped AT ROW 17.29 COL 20 COLON-ALIGNED
     LC_Ended AT ROW 17.62 COL 67.4 COLON-ALIGNED
     RECT-11 AT ROW 14.19 COL 2.2
     SPACE(0.59) SKIP(0.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Cleaning the Doubles List"
         DEFAULT-BUTTON Btn_OK.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-DOUBLES B "?" ? ims DOUBLES
      TABLE: B-PERSONS B "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB MAIN-BRW 1 Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_OK IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cEditor IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cEditor:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN cReplaceName IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cReplaceName:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Ended IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Running IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Started IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_User IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_PctDone IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_PctRem IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Done IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Errors IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrRead IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Skipped IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Total IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.DOUBLES,ims.PERSONS OF ims.DOUBLES"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "DOUBLES.NewPIN > 0
 AND DOUBLES.IsUpdated = FALSE
 AND DOUBLES.PIN <> DOUBLES.NewPIN"
     _FldNameList[1]   > ims.DOUBLES.PIN
"DOUBLES.PIN" " Old  PIN" ? "integer" ? 12 8 12 15 ? no ? no no "10.6" yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" ""  + PERSONS.Family" " Person's Name to Replace" "X(45)" ? ? ? ? ? ? ? no ? no no "61.6" yes no no "U" "" ""
     _FldNameList[3]   > ims.DOUBLES.NewPIN
"DOUBLES.NewPIN" ? ? "integer" ? 9 8 9 15 ? no ? no no "12.8" yes no no "U" "" ""
     _FldNameList[4]   > ims.DOUBLES.IsUpdated
"DOUBLES.IsUpdated" ? "yes/" "logical" ? 9 8 9 15 ? no ? no no "6.2" yes no no "U" "" ""
     _FldNameList[5]   > ims.DOUBLES.IsUsed
"DOUBLES.IsUsed" ? "/no" "logical" ? ? ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Cleaning the Doubles List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Cleaning the Doubles List */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_BuildFiles
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_BuildFiles Dialog-Frame
ON CHOOSE OF Bn_BuildFiles IN FRAME Dialog-Frame /* Build Files */
DO:
    ASSIGN Bn_BuildFiles:SENSITIVE = NO
           Btn_OK:SENSITIVE = NO
           Btn_Cancel:SENSITIVE = YES
           Btn_Cancel:LABEL = "Stop"
           LC_Started = STRING(TIME, "HH:MM:SS")
           cEditor = "".
    DISPLAY LC_Started cEditor WITH FRAME Dialog-Frame.
    cEditor:SENSITIVE = YES.
    RUN CreateCLEANDBL (YES).
    ASSIGN  LC_Ended = STRING(TIME, "HH:MM:SS").
    DISPLAY LC_Ended WITH FRAME Dialog-Frame.
    IF RETURN-VALUE = "ERROR" THEN DO:
       LC_Work = "Cleaning Doubles Process was Interrupted on SUBFYL Creation.".
       RUN SysLog IN DQ-LIB1 (LC_Work).
       RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanDoubles", 90, LC_Work).
       ASSIGN Btn_Cancel:LABEL = "Cancel".
       RUN LogMsg ("", ?).
       APPLY "CHOOSE" TO Btn_Cancel.
       RETURN NO-APPLY.
    END.
    IF RETURN-VALUE = "NONE" THEN DO:
       ASSIGN Btn_Cancel:LABEL = "Cancel".
       RUN LogMsg ("", ?).
       APPLY "CHOOSE" TO Btn_Cancel.
       RETURN NO-APPLY.
    END.
    ASSIGN Btn_OK:SENSITIVE = YES
           Btn_Cancel:LABEL = "Cancel".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
      LL_Halted = yes.
   END.
   ELSE DO:
      IF Bn_BuildFiles:SENSITIVE = NO AND
         Btn_Cancel:LABEL = "Cancel" AND
         LI_Total > 0 THEN DO:
         LL_Work = NO.
         MESSAGE "This will ABORT the Process" SKIP(1)
                 "Sure you want to do so?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
           UPDATE LL_Work.
         IF LL_Work = NO THEN RETURN NO-APPLY.
         RUN LogMsg ("ABORTED", YES).
         RUN LogMsg ("", ?).
      END.
      APPLY "U1" TO FRAME Dialog-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Start */
DO:
   IF Bn_BuildFiles:SENSITIVE THEN DO:
      IF NOT GL_Develop THEN DO:
          MESSAGE "ATTENTION" GC_UserID SKIP(1)
                  "You MUST BUILD Files Before Starting," SKIP
                  "Otherwise the Cleaning Process will not be Correct." SKIP(1) 
              VIEW-AS ALERT-BOX ERROR
             TITLE "Invalid Operation!".
          RETURN NO-APPLY.
      END.
      LL_Work = NO.
      MESSAGE "ATTENTION" GC_UserID SKIP(1)
              "You MUST BUILD Files Before Starting," SKIP
              "Otherwise the Cleaning Process will not be Correct." SKIP(1) 
              "Sure you want to Proceed?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      ASSIGN LC_Started = STRING(TIME, "HH:MM:SS").
      DISPLAY LC_Started cEditor WITH FRAME Dialog-Frame.
      ASSIGN cEditor:SENSITIVE = YES
             Bn_BuildFiles:SENSITIVE = NO.
      RUN CreateCLEANDBL (NO).
   END.
   ELSE DO:
      RUN LogMsg("Started Cleaning Doubles", YES).
   END.
   ASSIGN Btn_OK:SENSITIVE = NO
          Btn_Cancel:SENSITIVE = YES
          Btn_Cancel:LABEL = "Stop".
   RUN CleanDoubles.
   ASSIGN  LC_Ended = STRING(TIME, "HH:MM:SS").
   DISPLAY LC_Ended WITH FRAME Dialog-Frame.
   IF RETURN-VALUE <> "" THEN DO:
      LC_Work = "Cleaning Doubles Process was Interrupted.".
      RUN SysLog IN DQ-LIB1 (LC_Work).
      RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanDoubles", 90, LC_Work).
      HIDE cEditor IN FRAME Dialog-Frame.
      ASSIGN Btn_Cancel:LABEL = "Cancel".
      APPLY "CHOOSE" TO Btn_Cancel.
      RETURN NO-APPLY.
   END.
   ASSIGN Btn_OK:SENSITIVE = no
          Btn_Cancel:LABEL = "Done".
   HIDE cEditor IN FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON ENTRY OF MAIN-BRW IN FRAME Dialog-Frame
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON ROW-DISPLAY OF MAIN-BRW IN FRAME Dialog-Frame
DO:
  IF AVAILABLE DOUBLES THEN DO:
     IF NOT DOUBLES.IsUsed THEN DO:
        ASSIGN DOUBLES.IsUsed:BGCOLOR IN BROWSE MAIN-BRW = 12
               DOUBLES.IsUsed:FGCOLOR IN BROWSE MAIN-BRW = 15.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE DOUBLES THEN DO:
      RUN lib\GetPName.p (DOUBLES.NewPIN, NO, OUTPUT cReplaceName).
      DISPLAY cReplaceName WITH FRAME {&FRAME-NAME}.
   END.
   ELSE DO:
      HIDE cReplaceName IN FRAME {&FRAME-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
RUN lib\CanDoIt.p  ("BldDoubles", "BUILD-LIST", OUTPUT LL_CanDoIt).
IF NOT LL_CanDoIt THEN DO:
   MESSAGE "Sorry, but you're not Authorized to run this Process."
      VIEW-AS ALERT-BOX INFORMATION.
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  &ENDIF
   RETURN.
END.

RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
  ASSIGN LC_FilesLoc = LC_FilesLoc + "\Doubles\"
         cLogFile = LC_FilesLoc + "CleanDbl-" + REPLACE(STRING(TODAY,"9999/99/99"), "/", "") + "-"
         cFile = cLogFile + STRING(iFile,"999") + ".txt".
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
   ASSIGN LC_User = GC_UserID.
   RUN enable_UI.
   IF GL_Develop THEN DO:
      Btn_OK:SENSITIVE = YES.
   END.
   WAIT-FOR "U1" OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPIN Dialog-Frame 
PROCEDURE CheckPIN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iPIN AS INT NO-UNDO.
DEF INPUT PARAMETER iRecID AS RECID NO-UNDO.
DEF INPUT PARAMETER cTblName AS CHAR NO-UNDO.
DO:
    IF CAN-FIND (FIRST DOUBLES WHERE DOUBLES.PIN = iPIN
                                 AND DOUBLES.NewPIN > 0
                                 AND DOUBLES.PIN <> DOUBLES.NewPIN
                                 AND DOUBLES.IsUpdated = NO NO-LOCK) THEN DO:
       CREATE CLEANDBL.
       ASSIGN LI_Created = LI_Created + 1
           CLEANDBL.Cleaned = NO
           CLEANDBL.PIN = iPIN
           CLEANDBL.RecordID = iRecID
           CLEANDBL.TableName = cTblName.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDoubles Dialog-Frame 
PROCEDURE CleanDoubles :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LI_Done   = 0
       LI_Errors = 0
       LI_Skipped = 0
       LC_FileName = LC_FilesLoc + "CleanDoubles-" + REPLACE(STRING(TODAY,"9999/99/99"), "/", "") + 
                                   "-" + REPLACE(STRING(TIME,"HH:MM:SS:"), ":", "") + ".PRN".

OUTPUT STREAM DblStream TO VALUE(LC_FileName) NO-ECHO PAGED PAGE-SIZE 66.

DISPLAY STREAM DblStream 
        GC_CoName AT 1 FORMAT "X(70)" SKIP(1)
        "CLEANING DOUBLES AT: " 
           TODAY FORMAT "99/99/9999" 
           " - Time: " STRING(TIME, "HH:MM:SS") 
           " - By: " GC_UserID FORMAT "X(25)"
    WITH FRAME CLEAN-HDR NO-LABELS NO-BOX STREAM-IO WIDTH 240.
        
FOR EACH DOUBLES WHERE DOUBLES.NewPIN > 0 
                   AND DOUBLES.IsUpdated = no NO-LOCK:
    PROCESS EVENTS.
    IF LL_Halted THEN DO:
       RUN ConfirmStop.
       IF LL_Halted THEN RETURN "STOPPED".
    END.
    IF DOUBLES.PIN = DOUBLES.NewPIN THEN DO:
        FIND B-DOUBLES WHERE RECID(B-DOUBLES) = RECID(DOUBLES) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF AVAILABLE B-DOUBLES THEN DO:
           B-DOUBLES.IsUpdated = YES.
        END.
       NEXT.
    END.

    IF SUBSTR(DOUBLES.HitList,1,5) = "SKIP-" THEN DO:
       ASSIGN LI_Skipped = LI_Skipped + 1
              LC_Work = "Replacing PIN: " + TRIM(STRING(DOUBLES.PIN)) +
                        " By PIN: " + TRIM(STRING(DOUBLES.NewPIN)) + " - SKIPPED.".
       DISPLAY STREAM DblStream 
                   "" SKIP(1)
                   LC_Work   AT 15 FORMAT "X(150)"
              WITH FRAME ERR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       RUN LogMsg (LC_Work, YES).
       RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanSkipped", 91, LC_Work).
       RUN SysLog IN DQ-LIB1 (LC_Work).
       NEXT.
    END.
    LC_Running:SCREEN-VALUE IN FRAME Dialog-Frame 
               = "Replacing PIN: " + TRIM(STRING(DOUBLES.PIN)) +
                       " By PIN: " + TRIM(STRING(DOUBLES.NewPIN)).
    RUN util\CleanDbl.p (DOUBLES.PIN, DOUBLES.NewPIN, OUTPUT LL_Done).
    IF NOT LL_Done THEN DO:
       ASSIGN LC_Work = "********* FAILED - ERROR [" + RETURN-VALUE + "] ********** (" + STRING(TIME,"HH:MM:SS") + ")".
       DISPLAY STREAM DblStream 
               "" SKIP(1)
               LC_Work   AT 9 FORMAT "X(150)"
          WITH FRAME ERR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       ASSIGN LI_Errors = LI_Errors + 1.
       LC_Work = "Replacing PIN: " + TRIM(STRING(DOUBLES.PIN,">>>>>>>9")) + 
                              " by PIN: " + TRIM(STRING(DOUBLES.NewPIN,">>>>>>>9")) + 
                              " has FAILED!".
       RUN LogMsg (LC_Work, YES).
       RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanFailed", 91, LC_Work).
       RUN SysLog IN DQ-LIB1 (LC_Work).
    END.
    ELSE DO:
        ASSIGN LC_Work = "*********  S U C C E S S F U L  ********** (" + STRING(TIME,"HH:MM:SS") + ")".
        DISPLAY STREAM DblStream 
                "" SKIP(1)
                LC_Work  AT 9 FORMAT "X(150)"
           WITH FRAME ERR-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
       ASSIGN LI_DoneOK = LI_DoneOK + 1
              LC_Work = "Replacing PIN: " + TRIM(STRING(DOUBLES.PIN,">>>>>>>9")) + 
                              " by PIN: " + TRIM(STRING(DOUBLES.NewPIN,">>>>>>>9")) + 
                              " DONE.".
       RUN LogMsg (LC_Work, YES).
       RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanedPIN", 91, LC_Work).
       RUN SysLog IN DQ-LIB1 ("PIN: " + TRIM(STRING(DOUBLES.PIN,">>>>>>>9")) + 
                              " is DOUBLE and was REPLACED by PIN: " + 
                              TRIM(STRING(DOUBLES.NewPIN,">>>>>>>9"))).
    END.
    ASSIGN LI_Done = LI_Done + 1
           LD_PctDone = ROUND((LI_Done * 100) / LI_Total,2)
           LD_PctRem  = 100 - LD_PctDone.
    DISPLAY LI_Done LI_Errors LD_PctDone LD_PctRem
       WITH FRAME Dialog-Frame.
END.
OUTPUT STREAM DblStream CLOSE.
LC_Work = TRIM(STRING(LI_Total, ">>>>>>9")) + " Doubles were Processed - " +
                       TRIM(STRING(LI_DoneOK,">>>>>>9")) + " were OK. " +
                       TRIM(STRING(LI_Skipped,">>>>>>9")) + " were SKIPPED and " +
                       TRIM(STRING(LI_Errors,">>>>>>9")) + " Failed.".
RUN LogMsg (LC_Work, YES).
RUN LogMsg ("", ?).
RUN DBSysLog IN DQ-LIB1 ("DBL", "CleanDoubles", 90, LC_Work).
RUN SysLog IN DQ-LIB1 (LC_Work).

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
   ASSIGN LL_Work = no
          LL_Halted = yes.
   MESSAGE "The Running Process was Halted!"  SKIP(1)
           "Sure you wish to STOP Processing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Work.
    IF NOT LL_Work THEN
       ASSIGN LL_Halted = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateCLEANDBL Dialog-Frame 
PROCEDURE CreateCLEANDBL :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER lBuildFiles AS LOG NO-UNDO.

DO WITH FRAME Dialog-Frame:
    ASSIGN LI_Total   = 0
           LC_Running = "Counting Doubles to Process, Please Wait..."
           cEditor = "Date: " + STRING(TODAY, "99/99/9999") + " User: " + GC_UserID +
                     CHR(10) + "--Time-- Description".
    RUN LogMsg(ENTRY(1, LC_Running), YES).
    DISPLAY LC_Running WITH FRAME Dialog-Frame.
    FOR EACH DOUBLES WHERE DOUBLES.NewPIN > 0 
                       AND DOUBLES.IsUpdated = no
                       AND DOUBLES.PIN <> DOUBLES.NewPIN:
        IF SUBSTR(DOUBLES.HitList, 1,5) = "SKIP-" THEN DO:
            DOUBLES.HitList = SUBSTR(DOUBLES.HitList,6).
            RUN LogMsg ("PIN: " + TRIM(STRING(DOUBLES.PIN)) + " was SKIPPED in Previous RUN - Reconsidered", NO).
        END.
        /* Check Unpaid that are WAITING */
        IF CAN-FIND (FIRST UNPAID WHERE UNPAID.PIN = DOUBLES.PIN
                                    AND UNPAID.Prm_Status = "W" NO-LOCK) THEN DO:
           RUN LogMsg("PIN: " + TRIM(STRING(DOUBLES.PIN)) + " HAVE WAITING UNPAID - DISREGARDED", NO).
           ASSIGN DOUBLES.HitList = "SKIP-" + DOUBLES.HitList.
           NEXT.
        END.
        ASSIGN LI_Total = LI_Total + 1.
        DISPLAY LI_Total WITH FRAME Dialog-Frame.
    END.
    IF LI_Total = 0 THEN DO:
       MESSAGE "All Solved Cases were Updated." SKIP(1)
               "    I have nothing to do!"
          VIEW-AS ALERT-BOX INFORMATION.
       RUN LogMsg ("ALL Solved Cases were UPDATED - NOTHING TO DO!", YES).
       RETURN "NONE".
    END.
    RUN LogMsg ("   Done - #Doubles to Clean: " + TRIM(STRING(LI_Total)), YES).
    IF NOT lBuildFiles THEN DO:
       RUN LogMsg ("Started without BUILDING FILES!", YES).
       RETURN "".
    END.
    ASSIGN LC_Running = "Cleaning Temporary Tables, Please Wait...".
    RUN LogMsg(ENTRY(1, LC_Running), YES).
    DISPLAY LC_Running WITH FRAME Dialog-Frame.
    DELETE FROM CLEANDBL.

    {util\FetchPIN1.i ACCREPDET PIN 1000}
    {util\FetchPIN1.i ALPCOM SrcPIN 10000}
    {util\FetchPIN1.i ARRHES PIN 10000}
  /* util\FetchPIN1.i CCOLLECT PIN 50000 
     util\FetchPIN1.i CCOLTRN PIN 50000 */
    {util\FetchPIN1.i CFLOWTRN PIN 50000}
    {util\FetchPIN1.i CFLOWSTL AccPIN 50000}
    {util\FetchPIN1.i CLMAHDR HCPPIN 1000}
    {util\FetchPIN1.i GRHCPDET HCP-PIN 1000}
    {util\FetchPIN1.i GROUPS Acc_PIN 100}
    {util\FetchPIN1.i GRPAUTH PIN 1000}
    {util\FetchPIN1.i GRPSUB Acc_PIN 100}
    {util\FetchPIN2.i HOSPITAL DoctorPIN MedComPIN 100}
    {util\FetchPIN1.i MEDEST PIN 10000}
    {util\FetchPIN1.i ORDMFEE PIN 10000}
    {util\FetchPIN1.i ORDPLACE PIN 10000}
    {util\FetchPIN2.i POLCOM InsPIN Acc_PIN 50000}
    {util\FetchPIN1.i RISECRES PIN 10000}
    {util\FetchPIN2.i SUBFYL PIN Acc_PIN 50000} 
    {util\FetchPIN1.i TSECSUM PIN 1000}
  /* util\FetchPIN1.i UWQANSWER PIN 10000 */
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
  DISPLAY LC_Running LI_NbrRead LC_User LI_Total LI_Done LD_PctDone LD_PctRem 
          LI_Errors LC_Started LI_Skipped LC_Ended 
      WITH FRAME Dialog-Frame.
  ENABLE MAIN-BRW Bn_BuildFiles Btn_Cancel RECT-11 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LogMsg Dialog-Frame 
PROCEDURE LogMsg :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cMsg AS CHAR NO-UNDO.
DEF INPUT PARAMETER lTime AS LOG NO-UNDO.

DO WITH FRAME Dialog-Frame:
   IF LENGTH(cEditor) > 30000 OR
      lTime = ? THEN DO:
      ASSIGN cFile = cLogFile + REPLACE(STRING(TIME,"HH:MM:SS:"), ":", "") + ".txt"
             cEditor = cEditor + CHR(10) + STRING(TIME,"HH:MM:SS:") + " *** Truncated ***".
      cEditor:SAVE-FILE(cFile).
      IF lTime = ? THEN RETURN "".
      cEditor = "--Time-- Description".
   END.
   cEditor = cEditor + (IF lTime THEN (chr(10) + STRING(TIME, "HH:MM:SS") + " ") ELSE "         ") +
             cMsg.
   cEditor:SCREEN-VALUE = cEditor.
   cEditor:MOVE-TO-EOF().
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

