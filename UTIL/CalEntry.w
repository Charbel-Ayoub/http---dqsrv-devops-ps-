&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-SYSCAL FOR ims.SYSCAL.
DEFINE TEMP-TABLE T-SYSCAL NO-UNDO LIKE ims.SYSCAL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\CalEntry.w
  Description: Calendar Entry
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEFINE INPUT PARAMETER pActionCode AS CHAR NO-UNDO.
DEFINE PARAMETER BUFFER SYSCAL FOR SYSCAL.
&ELSE
DEF VAR pActionCode AS CHAR INIT "" NO-UNDO.
FIND FIRST SYSCAL NO-LOCK NO-ERROR.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */
DEF VAR LC_Action           AS CHAR         NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LD_Work             AS DEC          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR LD_Date             AS DATE         NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
DEF VAR LR_RecID            AS RECID        NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-SYSCAL

/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME T-SYSCAL.ActionType ~
T-SYSCAL.CalSubject T-SYSCAL.Maturity T-SYSCAL.LogEvent T-SYSCAL.Recurring ~
T-SYSCAL.NotifyUsers T-SYSCAL.ToRun T-SYSCAL.RecurUnits T-SYSCAL.RecurFrq ~
T-SYSCAL.RunProgram T-SYSCAL.ToRunTime T-SYSCAL.CalSerNo T-SYSCAL.CreatedOn ~
T-SYSCAL.CreatedBy 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME T-SYSCAL.CalSubject ~
T-SYSCAL.Maturity T-SYSCAL.LogEvent T-SYSCAL.Recurring T-SYSCAL.NotifyUsers ~
T-SYSCAL.RunProgram 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME T-SYSCAL
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME T-SYSCAL

&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-FRAME~
 ~{&FP1}CalSubject ~{&FP2}CalSubject ~{&FP3}~
 ~{&FP1}Maturity ~{&FP2}Maturity ~{&FP3}
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH T-SYSCAL SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME T-SYSCAL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME T-SYSCAL


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-SYSCAL.CalSubject T-SYSCAL.Maturity ~
T-SYSCAL.LogEvent T-SYSCAL.Recurring T-SYSCAL.NotifyUsers ~
T-SYSCAL.RunProgram 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}CalSubject ~{&FP2}CalSubject ~{&FP3}~
 ~{&FP1}Maturity ~{&FP2}Maturity ~{&FP3}
&Scoped-define ENABLED-TABLES T-SYSCAL
&Scoped-define FIRST-ENABLED-TABLE T-SYSCAL
&Scoped-Define ENABLED-OBJECTS Bn_Save Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS T-SYSCAL.ActionType T-SYSCAL.CalSubject ~
T-SYSCAL.Maturity T-SYSCAL.LogEvent T-SYSCAL.Recurring T-SYSCAL.NotifyUsers ~
T-SYSCAL.ToRun T-SYSCAL.RecurUnits T-SYSCAL.RecurFrq T-SYSCAL.RunProgram ~
T-SYSCAL.ToRunTime T-SYSCAL.CalSerNo T-SYSCAL.CreatedOn T-SYSCAL.CreatedBy 
&Scoped-Define DISPLAYED-OBJECTS cActionDesc SEL-Users cProgHdr cCreatedBy 

/* Custom List Definitions                                              */
/* NoChangeList,EditList,Recurring,UsersList,RunProgram,EntryNotes      */
&Scoped-define NoChangeList T-SYSCAL.ToRun 
&Scoped-define EditList T-SYSCAL.CalSubject T-SYSCAL.Maturity ~
T-SYSCAL.LogEvent T-SYSCAL.Recurring T-SYSCAL.NotifyUsers T-SYSCAL.ToRun ~
T-SYSCAL.RecurUnits T-SYSCAL.RecurFrq SEL-Users T-SYSCAL.RunProgram ~
T-SYSCAL.ToRunTime T-SYSCAL.PassParam 
&Scoped-define Recurring T-SYSCAL.RecurUnits T-SYSCAL.RecurFrq ~
T-SYSCAL.ToRunTime 
&Scoped-define UsersList SEL-Users 
&Scoped-define RunProgram T-SYSCAL.RunProgram T-SYSCAL.PassParam 
&Scoped-define EntryNotes T-SYSCAL.RunProgram 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Save 
     LABEL "Save" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cActionDesc AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 63.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cCreatedBy AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 26.8 BY .62 NO-UNDO.

DEFINE VARIABLE cParamHdr AS CHARACTER FORMAT "X(256)":U INITIAL "Parameters:" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .62 NO-UNDO.

DEFINE VARIABLE cProgHdr AS CHARACTER FORMAT "X(256)":U INITIAL "Notes:" 
      VIEW-AS TEXT 
     SIZE 8.8 BY .62 NO-UNDO.

DEFINE RECTANGLE RECT-93
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.4 BY 4.14.

DEFINE RECTANGLE RECT-94
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.4 BY 5.43.

DEFINE RECTANGLE RECT-95
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.8 BY 10.62.

DEFINE RECTANGLE RECT-96
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 61 BY 9.33.

DEFINE RECTANGLE RECT-97
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.4 BY 1.33.

DEFINE VARIABLE SEL-Users AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 21.8 BY 9.71
     BGCOLOR 8 FGCOLOR 1 FONT 8 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      T-SYSCAL SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-SYSCAL.ActionType AT ROW 1.33 COL 9.8 COLON-ALIGNED FORMAT "X(5)"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     cActionDesc AT ROW 1.33 COL 24.2 COLON-ALIGNED NO-LABEL
     T-SYSCAL.CalSubject AT ROW 2.48 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(100)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 77.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-SYSCAL.Maturity AT ROW 3.57 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SYSCAL.LogEvent AT ROW 3.76 COL 33.4
          LABEL "Log Event on Maturity"
          VIEW-AS TOGGLE-BOX
          SIZE 26.2 BY .81
          FGCOLOR 1 
     T-SYSCAL.Recurring AT ROW 4.81 COL 3.6
          VIEW-AS TOGGLE-BOX
          SIZE 20.4 BY .81
          FGCOLOR 1 
     T-SYSCAL.NotifyUsers AT ROW 4.81 COL 33.4
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .81
          FGCOLOR 1 
     T-SYSCAL.ToRun AT ROW 4.81 COL 58.4
          LABEL "Run a Program"
          VIEW-AS TOGGLE-BOX
          SIZE 18.8 BY .81
          FGCOLOR 1 
     T-SYSCAL.RecurUnits AT ROW 5.76 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Every" FORMAT ">>9"
          VIEW-AS FILL-IN 
          SIZE 8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SYSCAL.RecurFrq AT ROW 5.76 COL 20.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Days", "D":U,
"Weeks", "W":U,
"Months", "M":U,
"Years", "Y":U,
"N/A", ""
          SIZE 11.4 BY 4.62
          FGCOLOR 1 
     SEL-Users AT ROW 5.76 COL 33.4 NO-LABEL
     T-SYSCAL.RunProgram AT ROW 6.62 COL 58.4 NO-LABEL
          VIEW-AS EDITOR MAX-CHARS 500 SCROLLBAR-VERTICAL
          SIZE 57.8 BY 3.86
          BGCOLOR 15 FGCOLOR 1 
     T-SYSCAL.ToRunTime AT ROW 9.38 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "at" FORMAT "99:99"
          VIEW-AS FILL-IN 
          SIZE 8 BY 1 TOOLTIP "at Time of Day"
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SYSCAL.PassParam AT ROW 11.38 COL 58.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 57.8 BY 2.91
          BGCOLOR 15 FGCOLOR 1 
     Bn_Save AT ROW 14.67 COL 86.2
     Btn_Cancel AT ROW 14.67 COL 102
     T-SYSCAL.CalSerNo AT ROW 1.38 COL 100.6 COLON-ALIGNED FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .67
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SYSCAL.CreatedOn AT ROW 2.19 COL 100.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .67
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SYSCAL.CreatedBy AT ROW 3 COL 100.6 COLON-ALIGNED FORMAT " >>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .67
          BGCOLOR 15 FGCOLOR 1 FONT 8
     cProgHdr AT ROW 5.86 COL 56.4 COLON-ALIGNED NO-LABEL
     cParamHdr AT ROW 10.62 COL 56.4 COLON-ALIGNED NO-LABEL
     cCreatedBy AT ROW 14.91 COL 2.6 COLON-ALIGNED NO-LABEL
     RECT-93 AT ROW 1.14 COL 2
     RECT-94 AT ROW 5.19 COL 2
     RECT-95 AT ROW 5.19 COL 32
     RECT-96 AT ROW 5.19 COL 56.4
     " Created by" VIEW-AS TEXT
          SIZE 11.6 BY .62 AT ROW 14.14 COL 3.6
     RECT-97 AT ROW 14.48 COL 2
     SPACE(85.79) SKIP(0.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "System Calendar Entry"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-SYSCAL B "?" ? ims SYSCAL
      TABLE: T-SYSCAL T "?" NO-UNDO ims SYSCAL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN T-SYSCAL.ActionType IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN cActionDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN T-SYSCAL.CalSerNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN T-SYSCAL.CalSubject IN FRAME MAIN-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN cCreatedBy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cParamHdr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cParamHdr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cProgHdr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cProgHdr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN T-SYSCAL.CreatedBy IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN T-SYSCAL.CreatedOn IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX T-SYSCAL.LogEvent IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN T-SYSCAL.Maturity IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX T-SYSCAL.NotifyUsers IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR EDITOR T-SYSCAL.PassParam IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 5                                             */
ASSIGN 
       T-SYSCAL.PassParam:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-93 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-94 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-95 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-96 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-97 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET T-SYSCAL.RecurFrq IN FRAME MAIN-FRAME
   NO-ENABLE 2 3                                                        */
/* SETTINGS FOR TOGGLE-BOX T-SYSCAL.Recurring IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN T-SYSCAL.RecurUnits IN FRAME MAIN-FRAME
   NO-ENABLE 2 3 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR EDITOR T-SYSCAL.RunProgram IN FRAME MAIN-FRAME
   2 5 6                                                                */
/* SETTINGS FOR SELECTION-LIST SEL-Users IN FRAME MAIN-FRAME
   NO-ENABLE 2 4                                                        */
/* SETTINGS FOR TOGGLE-BOX T-SYSCAL.ToRun IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN T-SYSCAL.ToRunTime IN FRAME MAIN-FRAME
   NO-ENABLE 2 3 EXP-LABEL EXP-FORMAT                                   */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _TblList          = "Temp-Tables.T-SYSCAL"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* System Calendar Entry */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-FRAME
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveRecord.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SYSCAL.Maturity
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SYSCAL.Maturity MAIN-FRAME
ON LEAVE OF T-SYSCAL.Maturity IN FRAME MAIN-FRAME /* Maturity */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date - Please Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} < TODAY THEN DO:
      MESSAGE "Maturity Date already have Passed!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SYSCAL.NotifyUsers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SYSCAL.NotifyUsers MAIN-FRAME
ON VALUE-CHANGED OF T-SYSCAL.NotifyUsers IN FRAME MAIN-FRAME /* Notiy Users */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      SEL-Users:BGCOLOR = 15.
      DISPLAY SEL-Users WITH FRAME MAIN-FRAME.
      ENABLE  SEL-Users WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN SEL-Users:LIST-ITEMS = ""
             SEL-Users = ""
             SEL-Users:BGCOLOR = 8.
      DISPLAY SEL-Users WITH FRAME MAIN-FRAME.
      DISABLE  SEL-Users WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SYSCAL.RecurFrq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SYSCAL.RecurFrq MAIN-FRAME
ON VALUE-CHANGED OF T-SYSCAL.RecurFrq IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SYSCAL.Recurring
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SYSCAL.Recurring MAIN-FRAME
ON VALUE-CHANGED OF T-SYSCAL.Recurring IN FRAME MAIN-FRAME /* Recurring Event */
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN DO:
      ASSIGN T-SYSCAL.RecurUnits = 0
             T-SYSCAL.RecurFrq = ""
             T-SYSCAL.ToRun = no
             T-SYSCAL.ToRunTime = "0000".
      DISPLAY {&Recurring} T-SYSCAL.ToRun WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO T-SYSCAL.ToRun.
      DISABLE {&Recurring} T-SYSCAL.ToRun WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      IF LC_Action <> "Add" THEN DO:
         ASSIGN T-SYSCAL.RecurUnits = SYSCAL.RecurUnits
                T-SYSCAL.RecurFrq = SYSCAL.RecurFrq
                T-SYSCAL.ToRunTime = SYSCAL.ToRunTime.
         DISPLAY {&Recurring} WITH FRAME MAIN-FRAME.
      END.
      ENABLE {&Recurring} WITH FRAME MAIN-FRAME.
      IF GL_Develop OR
         GL_Admin THEN DO:
         ENABLE T-SYSCAL.ToRun WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         DISABLE T-SYSCAL.PassParam T-SYSCAL.RunProgram 
                 T-SYSCAL.ToRun WITH FRAME MAIN-FRAME.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SYSCAL.RunProgram
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SYSCAL.RunProgram MAIN-FRAME
ON HELP OF T-SYSCAL.RunProgram IN FRAME MAIN-FRAME
DO:
   IF NOT T-SYSCAL.ToRun THEN RETURN NO-APPLY.
   RUN GetProgName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SYSCAL.RunProgram MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF T-SYSCAL.RunProgram IN FRAME MAIN-FRAME
DO:
   IF NOT T-SYSCAL.ToRun THEN RETURN NO-APPLY.
   RUN GetProgName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Users MAIN-FRAME
ON HELP OF SEL-Users IN FRAME MAIN-FRAME
DO:
   LC_Work = SEL-USERS:LIST-ITEMS.
   RUN help\User-Sel.w (no, INPUT-OUTPUT LC_Work).
   SEL-USERS:LIST-ITEMS = LC_Work.
   ASSIGN SEL-USERS = ENTRY(1, LC_Work).
   DISPLAY SEL-USERS WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Users MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF SEL-Users IN FRAME MAIN-FRAME
DO:
   APPLY "HELP" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SYSCAL.ToRun
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SYSCAL.ToRun MAIN-FRAME
ON VALUE-CHANGED OF T-SYSCAL.ToRun IN FRAME MAIN-FRAME /* Run a Program */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN cProgHdr = "Program:"
             T-SYSCAL.RunProgram:TOOLTIP = "Program to Run".
      DISPLAY {&RunProgram} cProgHdr cParamHdr WITH FRAME MAIN-FRAME.
      ENABLE {&RunProgram} WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN cProgHdr = "Notes:"
             T-SYSCAL.RunProgram:TOOLTIP = "Entry Notes"
             T-SYSCAL.PassParam = "".
      DISPLAY cProgHdr WITH FRAME MAIN-FRAME.
      ENABLE {&EntryNotes} WITH FRAME MAIN-FRAME.
      HIDE cParamHdr T-SYSCAL.PassParam
        IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SYSCAL.ToRunTime
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SYSCAL.ToRunTime MAIN-FRAME
ON LEAVE OF T-SYSCAL.ToRunTime IN FRAME MAIN-FRAME /* at */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Time!" SKIP(1)
              "Please enter time as HH:MM in" SKIP
              "24 hours format." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} = "" OR
      {&SELF-NAME} = ? THEN DO:
      MESSAGE "Invalid Time!" SKIP(1)
              "Please enter time as HH:MM in" SKIP
              "24 hours format." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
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
   IF RETURN-VALUE <> "" THEN LEAVE MAIN-BLOCK.
   RUN enable_UI.
   IF LC_Action = "Edit" THEN DO:
      DISABLE {&NoChangeList} WITH FRAME MAIN-FRAME.
   END.
   IF T-SYSCAL.Recurring THEN
      ENABLE T-SYSCAL.RecurFrq T-SYSCAL.RecurUnits WITH FRAME MAIN-FRAME.
   IF T-SYSCAL.NotifyUsers THEN DO:
      SEL-Users:BGCOLOR = 15.
      ENABLE SEL-Users WITH FRAME MAIN-FRAME.
   END.

   IF T-SYSCAL.ToRun THEN DO:
      ASSIGN cProgHdr = "Program:".
      DISPLAY cParamHdr T-SYSCAL.ToRunTime T-SYSCAL.PassParam WITH FRAME MAIN-FRAME.
      ENABLE T-SYSCAL.ToRunTime T-SYSCAL.PassParam WITH FRAME MAIN-FRAME.
      IF GL_Develop OR
         GL_Admin THEN DO:
      END.
      ELSE DO:
         DISABLE T-SYSCAL.ToRun T-SYSCAL.PassParam T-SYSCAL.RunProgram T-SYSCAL.ToRunTime
            WITH FRAME MAIN-FRAME.
      END.
   END.

   WAIT-FOR CHOOSE OF Bn_Save 
         OR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY cActionDesc SEL-Users cProgHdr cCreatedBy 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-SYSCAL THEN 
    DISPLAY T-SYSCAL.ActionType T-SYSCAL.CalSubject T-SYSCAL.Maturity 
          T-SYSCAL.LogEvent T-SYSCAL.Recurring T-SYSCAL.NotifyUsers 
          T-SYSCAL.ToRun T-SYSCAL.RecurUnits T-SYSCAL.RecurFrq 
          T-SYSCAL.RunProgram T-SYSCAL.ToRunTime T-SYSCAL.CalSerNo 
          T-SYSCAL.CreatedOn T-SYSCAL.CreatedBy 
      WITH FRAME MAIN-FRAME.
  ENABLE T-SYSCAL.CalSubject T-SYSCAL.Maturity T-SYSCAL.LogEvent 
         T-SYSCAL.Recurring T-SYSCAL.NotifyUsers T-SYSCAL.RunProgram Bn_Save 
         Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetProgName MAIN-FRAME 
PROCEDURE GetProgName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN FileName = T-SYSCAL.RunProgram.
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Choose Program to Run"
                 FILTERS "Program (*.p)"  "*.p"
                 MUST-EXIST
                 UPDATE OK_Pressed
              IN WINDOW ACTIVE-WINDOW.
   IF NOT OK_Pressed THEN RETURN "ERROR".
   T-SYSCAL.RunProgram = FileName.
   DISPLAY T-SYSCAL.RunProgram WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord MAIN-FRAME 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_CalSerNo AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   
   SAVE-BLOCK:
   DO TRANSACTION
      ON ERROR  UNDO SAVE-BLOCK, RETURN "ERROR"
      ON ENDKEY UNDO SAVE-BLOCK, RETURN "ERROR"
      ON QUIT   UNDO SAVE-BLOCK, RETURN "ERROR"
      ON STOP   UNDO SAVE-BLOCK, RETURN "ERROR":
      IF LC_Action = "Add" THEN DO:
         CREATE SYSCAL.
         ASSIGN SYSCAL.CalSerNo = - ((GI_UserNo * 1000) + INTEGER(GC_Station)).
         GET-CALSERNO:
         REPEAT:
            FIND LAST B-SYSCAL USE-INDEX SYSCAL NO-LOCK NO-ERROR.
            LI_CalSerNo = (IF NOT AVAILABLE B-SYSCAL THEN 1 ELSE B-SYSCAL.CalSerNo + 1).
            ASSIGN SYSCAL.CalSerNo = LI_CalSerNo NO-ERROR.
            T-SYSCAL.CalSerNo = LI_CalSerNo.
            IF NOT ERROR-STATUS:ERROR AND
               LI_CalSerNo > 0 THEN LEAVE GET-CALSERNO.
         END.
      END.
      ELSE DO:
         FIND CURRENT SYSCAL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE SYSCAL THEN DO:
            MESSAGE "Record is Currently Locked by Another User!" SKIP(1)
                    "Please Try Sometimes Later." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            UNDO SAVE-BLOCK, RETURN "ERROR".
         END.
      END.
      BUFFER-COPY T-SYSCAL
               TO   SYSCAL
           ASSIGN SYSCAL.CreatedBy = GI_UserNo.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_Action = (IF pActionCode = "" THEN "Edit" ELSE "Add").
   IF LC_Action = "Add" THEN DO:
      FIND CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS"
                   AND CODES.Code = pActionCode NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CODES THEN DO:
         MESSAGE "Invalid Action Code:" pActionCode SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      cActionDesc = CODES.Eng_Full.
      CREATE T-SYSCAL.
      ASSIGN T-SYSCAL.CalSerNo = 0
             T-SYSCAL.ActionType = pActionCode
             T-SYSCAL.CalSubject = ""
             T-SYSCAL.RecStatus  = "0"
             T-SYSCAL.CreatedBy  = GI_UserNo
             T-SYSCAL.CreatedOn  = TODAY
             T-SYSCAL.LogEvent   = no
             T-SYSCAL.Maturity   = TODAY + 1
             T-SYSCAL.Product    = ""
             T-SYSCAL.Policy_No  = 0
             T-SYSCAL.ClaimSerNo = 0
             T-SYSCAL.MainSerNo  = 0
             T-SYSCAL.RecurFrq   = ""
             T-SYSCAL.Recurring  = no
             T-SYSCAL.RecurUnits = 0
             T-SYSCAL.RunProgram = ""
             T-SYSCAL.PassParam  = ""
             T-SYSCAL.ToRun      = no
             T-SYSCAL.ToRunTime  = "0000"
             T-SYSCAL.NotifyUsers = no
             T-SYSCAL.UsersList  = "".
   END.
   ELSE DO:
      CREATE T-SYSCAL.
      BUFFER-COPY   SYSCAL
               TO T-SYSCAL.
      FIND CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS"
                   AND CODES.Code = T-SYSCAL.ActionType NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CODES THEN DO:
         MESSAGE "Invalid Existing Action Code:" T-SYSCAL.ActionType SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      cActionDesc = CODES.Eng_Full.
   END.
   ASSIGN SEL-Users:LIST-ITEMS = T-SYSCAL.UsersList.
   RUN lib\GetUSerID.p (T-SYSCAL.CreatedBy, OUTPUT cCreatedBy).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&EditList}
          T-SYSCAL.UsersList = SEL-Users:LIST-ITEMS.
   IF T-SYSCAL.CalSubject = "" THEN DO:
      MESSAGE "Subject is Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO T-SYSCAL.CalSubject.
      RETURN "ERROR".
   END.
   IF T-SYSCAL.Maturity < TODAY THEN DO:
      MESSAGE "Maturity Date have already Passed!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO T-SYSCAL.Maturity.
      RETURN "ERROR".
   END.
   IF T-SYSCAL.Recurring THEN DO:
      IF T-SYSCAL.RecurFrq = "" OR
         T-SYSCAL.RecurUnits = 0 THEN DO:
         MESSAGE "Invalid Recurring Data!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO T-SYSCAL.RecurUnits.
         RETURN "ERROR".
      END.
   END.
   IF T-SYSCAL.NotifyUsers AND
      (T-SYSCAL.UsersList = "" OR
       T-SYSCAL.UsersList = ?) THEN DO:
      MESSAGE "Missing Users List to Notify at Maturity!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO SEL-Users.
      RETURN "ERROR".
   END.
   IF T-SYSCAL.ToRun THEN DO:
      IF T-SYSCAL.RunProgram = "" THEN DO:
         MESSAGE "Missing Program to Run!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO T-SYSCAL.RunProgram.
         RETURN "ERROR".
      END.
      IF SEARCH(T-SYSCAL.RunProgram) = ? THEN DO:
         MESSAGE "Could Not Find Program to Run!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO T-SYSCAL.RunProgram.
         RETURN "ERROR".
      END.
      IF INTEGER(SUBSTR(T-SYSCAL.ToRunTime:SCREEN-VALUE,1,2)) > 23 OR
         INTEGER(SUBSTR(T-SYSCAL.ToRunTime:SCREEN-VALUE,4,2)) > 59 OR
         T-SYSCAL.ToRunTime:SCREEN-VALUE = "00:00" THEN DO:
         MESSAGE "Invalid Time!" SKIP(1)
                 "Please enter time as HH:MM" SKIP
                 "in a 24 hours format." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


