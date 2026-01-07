&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-SYSCAL FOR SYSCAL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\SysCal.w
  Description: System Calendar
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

/* Local Variable Definitions ---                                       */
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LD_Work             AS DEC          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR LD_Date             AS DATE         NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
DEF VAR LR_RecID            AS RECID        NO-UNDO.
DEF VAR cActionsList AS CHAR NO-UNDO.
DEF VAR cActionsCode AS CHAR NO-UNDO.
DEF VAR cManualActions AS CHAR NO-UNDO.
DEF VAR cFromAction AS CHAR NO-UNDO.
DEF VAR cToAction AS CHAR NO-UNDO.

DEF VAR LI_CalSerNo AS INT NO-UNDO.
DEF VAR LI_MainSerNo AS INT NO-UNDO.
DEF VAR dMaturity   AS DATE NO-UNDO.
DEF VAR cNotes AS CHAR NO-UNDO.
DEF VAR LL_NotifyUsers AS LOG NO-UNDO.
DEF VAR cNotifyUsers AS CHAR NO-UNDO.
DEF VAR LL_ToRun AS LOG NO-UNDO.
DEF VAR cParam AS CHAR NO-UNDO.
DEF VAR cRecurFrq AS CHAR NO-UNDO.
DEF VAR iRecurUnits AS INT NO-UNDO.
DEF VAR LL_Recurring AS LOG NO-UNDO.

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
&Scoped-define INTERNAL-TABLES SYSCAL CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW SYSCAL.Maturity CODES.Eng_Full ~
SYSCAL.CalSubject SYSCAL.CreatedOn 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW SYSCAL.Maturity 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW SYSCAL
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW SYSCAL
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH SYSCAL NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS" ~
  AND CODES.Code = SYSCAL.ActionType NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH SYSCAL NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS" ~
  AND CODES.Code = SYSCAL.ActionType NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW SYSCAL CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW SYSCAL
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SYSCAL.NotifyUsers SYSCAL.CalSubject ~
SYSCAL.Recurring SYSCAL.RecurFrq SYSCAL.LogEvent 
&Scoped-define ENABLED-TABLES SYSCAL
&Scoped-define FIRST-ENABLED-TABLE SYSCAL
&Scoped-Define ENABLED-OBJECTS LL_WholePeriod Bn_Print Bn_Done RB_Status ~
CB_Action LL_Manual BUTTON-2 MAIN-BRW LL_Done cUsersList cProgram 
&Scoped-Define DISPLAYED-FIELDS SYSCAL.NotifyUsers SYSCAL.CalSubject ~
SYSCAL.Recurring SYSCAL.RecurFrq SYSCAL.LogEvent SYSCAL.RecurUnits ~
SYSCAL.ToRunTime SYSCAL.CalSerNo SYSCAL.MainSerNo 
&Scoped-define DISPLAYED-TABLES SYSCAL
&Scoped-define FIRST-DISPLAYED-TABLE SYSCAL
&Scoped-Define DISPLAYED-OBJECTS LL_WholePeriod RB_Status CB_Action ~
LL_Manual LL_RecurringEntries LL_Done cUsersList cProgram cHeader cUserID ~
cRun cCreatedBy 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-92 RECT-91 RECT-93 SYSCAL.NotifyUsers ~
SYSCAL.CalSubject SYSCAL.Recurring cUsersList SYSCAL.RecurFrq ~
SYSCAL.LogEvent cProgram SYSCAL.RecurUnits cRun SYSCAL.ToRunTime ~
SYSCAL.CalSerNo cCreatedBy SYSCAL.MainSerNo 
&Scoped-define List-2 SYSCAL.NotifyUsers SYSCAL.CalSubject SYSCAL.Recurring ~
cUsersList SYSCAL.RecurFrq SYSCAL.LogEvent cProgram 
&Scoped-define List-3 LL_WholePeriod RB_Status dFromDate CB_Action dToDate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Entry"
     BGCOLOR 8 .

DEFINE BUTTON Bn_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Entry"
     BGCOLOR 8 .

DEFINE BUTTON Bn_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Entry"
     BGCOLOR 8 .

DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print List"
     BGCOLOR 8 .

DEFINE BUTTON BUTTON-2 
     LABEL "Button 2" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE CB_Action AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 10
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 32.8 BY 1
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cProgram AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 72 BY 4.71
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cCreatedBy AS CHARACTER FORMAT " X(256)":U 
     LABEL "Created by" 
      VIEW-AS TEXT 
     SIZE 22.8 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cDeleted AS CHARACTER FORMAT " X(256)":U INITIAL "Deleted" 
      VIEW-AS TEXT 
     SIZE 9.2 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE cHeader AS CHARACTER FORMAT "   X(256)":U 
      VIEW-AS TEXT 
     SIZE 31.6 BY .81
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE cRun AS CHARACTER FORMAT "  X(256)":U INITIAL "Run" 
      VIEW-AS TEXT 
     SIZE 8.2 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE cUserID AS CHARACTER FORMAT " X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 20.6 BY .62
     FGCOLOR 7  NO-UNDO.

DEFINE VARIABLE dFromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE RB_Status AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pending", "0",
"Done", "1",
"Deleted", "3"
     SIZE 12 BY 2.24
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-87
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.8 BY 1.67.

DEFINE RECTANGLE RECT-88
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.2 BY 2.86.

DEFINE RECTANGLE RECT-89
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.4 BY 2.86.

DEFINE RECTANGLE RECT-90
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 48.6 BY 1.67.

DEFINE RECTANGLE RECT-91
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25.2 BY 7.95.

DEFINE RECTANGLE RECT-92
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74.8 BY 6.19.

DEFINE RECTANGLE RECT-93
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36 BY 7.95.

DEFINE RECTANGLE RECT-94
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.4 BY 1.29.

DEFINE VARIABLE cUsersList AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 22.8 BY 7.14
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LL_Done AS LOGICAL INITIAL no 
     LABEL "Done" 
     VIEW-AS TOGGLE-BOX
     SIZE 9.4 BY .62
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LL_Manual AS LOGICAL INITIAL no 
     LABEL "Manual" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.4 BY .81 TOOLTIP "Manual Entries are Allowed?"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_RecurringEntries AS LOGICAL INITIAL no 
     LABEL "Show Recurring Entries" 
     VIEW-AS TOGGLE-BOX
     SIZE 26.8 BY .81
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_WholePeriod AS LOGICAL INITIAL yes 
     LABEL "Whole Period" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.2 BY .62
     FGCOLOR 0  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      SYSCAL, 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      SYSCAL.Maturity COLUMN-LABEL "  Maturity   date" FORMAT "99/99/9999":U
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      CODES.Eng_Full COLUMN-LABEL " Action" FORMAT "X(25)":U
      SYSCAL.CalSubject FORMAT "X(74)":U
      SYSCAL.CreatedOn COLUMN-LABEL " Created on" FORMAT "99/99/9999":U
  ENABLE
      SYSCAL.Maturity
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 135.2 BY 8.95
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LL_WholePeriod AT ROW 1.1 COL 17.4
     Bn_Add AT ROW 1.62 COL 89.6
     Bn_Edit AT ROW 1.62 COL 95.4
     Bn_Delete AT ROW 1.62 COL 101
     Bn_Print AT ROW 1.62 COL 124
     Bn_Done AT ROW 1.62 COL 130.4
     RB_Status AT ROW 1.86 COL 3.6 NO-LABEL
     dFromDate AT ROW 1.86 COL 21.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_Action AT ROW 1.86 COL 37.8 COLON-ALIGNED NO-LABEL
     LL_Manual AT ROW 2 COL 74.4
     dToDate AT ROW 3 COL 21.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_RecurringEntries AT ROW 3.24 COL 39.8
     BUTTON-2 AT ROW 3.52 COL 93.2
     MAIN-BRW AT ROW 5.24 COL 1.4
     SYSCAL.NotifyUsers AT ROW 14.38 COL 2.4
          LABEL "Notify"
          VIEW-AS TOGGLE-BOX
          SIZE 9.8 BY .62
          FGCOLOR 1 
     SYSCAL.CalSubject AT ROW 14.38 COL 27.6 NO-LABEL
          VIEW-AS EDITOR
          SIZE 61.6 BY 1.67 TOOLTIP "Entry Subject"
          BGCOLOR 15 FGCOLOR 1 
     LL_Done AT ROW 14.38 COL 90.2
     SYSCAL.Recurring AT ROW 14.38 COL 102
          VIEW-AS TOGGLE-BOX
          SIZE 19.8 BY .62
          FGCOLOR 1 
     cUsersList AT ROW 15.19 COL 2.4 NO-LABEL
     SYSCAL.RecurFrq AT ROW 15.19 COL 121.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Day(s)", "D":U,
"Week(s)", "W":U,
"Month(s)", "M":U,
"Year(s)", "Y":U,
"N/A", ""
          SIZE 14 BY 5.14
          FGCOLOR 4 
     SYSCAL.LogEvent AT ROW 16.19 COL 80.8
          LABEL "Log on Maturity"
          VIEW-AS TOGGLE-BOX
          SIZE 18.8 BY .62
          FGCOLOR 1 
     cProgram AT ROW 16.91 COL 27.6 NO-LABEL
     cHeader AT ROW 4.33 COL 1.4 NO-LABEL
     cUserID AT ROW 4.48 COL 37.8 COLON-ALIGNED
     SYSCAL.RecurUnits AT ROW 15.38 COL 110.4 COLON-ALIGNED
          LABEL "Every" FORMAT " >>>"
           VIEW-AS TEXT 
          SIZE 7.6 BY .62
          BGCOLOR 15 FGCOLOR 4 FONT 8
     cRun AT ROW 16.24 COL 25.6 COLON-ALIGNED NO-LABEL
     SYSCAL.ToRunTime AT ROW 20.29 COL 110.4 COLON-ALIGNED
          LABEL "at" FORMAT " 99:99"
           VIEW-AS TEXT 
          SIZE 7.6 BY .62
          BGCOLOR 15 FGCOLOR 4 FONT 8
     cDeleted AT ROW 21.81 COL 25.8 COLON-ALIGNED NO-LABEL
     SYSCAL.CalSerNo AT ROW 21.81 COL 45 COLON-ALIGNED
          LABEL "Entry s/n" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 14.8 BY .62
          FGCOLOR 1 
     cCreatedBy AT ROW 21.81 COL 75 COLON-ALIGNED
     SYSCAL.MainSerNo AT ROW 21.81 COL 110.4 COLON-ALIGNED
          LABEL "Main s/n" FORMAT " >>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 22.8 BY .62
          BGCOLOR 15 FGCOLOR 4 
     RECT-92 AT ROW 16.48 COL 26.2
     RECT-90 AT ROW 1.43 COL 38.2
     RECT-89 AT ROW 1.43 COL 16.2
     RECT-87 AT ROW 1.43 COL 89
     RECT-91 AT ROW 14.71 COL 1.4
     RECT-88 AT ROW 1.43 COL 1.4
     RECT-93 AT ROW 14.71 COL 100.6
     RECT-94 AT ROW 3 COL 38.2
     " Action" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 1.1 COL 39.2
     " Status" VIEW-AS TEXT
          SIZE 7.8 BY .62 AT ROW 1.1 COL 2.8
     SPACE(127.59) SKIP(21.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "System Calendar".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-SYSCAL B "?" ? ims SYSCAL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW BUTTON-2 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SYSCAL.CalSerNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR EDITOR SYSCAL.CalSubject IN FRAME MAIN-FRAME
   1 2                                                                  */
ASSIGN 
       SYSCAL.CalSubject:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR COMBO-BOX CB_Action IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN cCreatedBy IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN cDeleted IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cDeleted:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cHeader IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR EDITOR cProgram IN FRAME MAIN-FRAME
   1 2                                                                  */
ASSIGN 
       cProgram:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cRun IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN cUserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST cUsersList IN FRAME MAIN-FRAME
   1 2                                                                  */
/* SETTINGS FOR FILL-IN dFromDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       dFromDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dToDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       dToDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_RecurringEntries IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_WholePeriod IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX SYSCAL.LogEvent IN FRAME MAIN-FRAME
   1 2 EXP-LABEL                                                        */
/* SETTINGS FOR FILL-IN SYSCAL.MainSerNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR TOGGLE-BOX SYSCAL.NotifyUsers IN FRAME MAIN-FRAME
   1 2 EXP-LABEL                                                        */
/* SETTINGS FOR RADIO-SET RB_Status IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR RECTANGLE RECT-87 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-88 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-89 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-90 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-91 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-92 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-93 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-94 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET SYSCAL.RecurFrq IN FRAME MAIN-FRAME
   1 2                                                                  */
/* SETTINGS FOR TOGGLE-BOX SYSCAL.Recurring IN FRAME MAIN-FRAME
   1 2                                                                  */
/* SETTINGS FOR FILL-IN SYSCAL.RecurUnits IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN SYSCAL.ToRunTime IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.SYSCAL,ims.CODES WHERE ims.SYSCAL ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "CODES.Tbl_Name = ""_CAL-ACTIONS""
  AND CODES.Code = SYSCAL.ActionType"
     _FldNameList[1]   > ims.SYSCAL.Maturity
"SYSCAL.Maturity" "  Maturity   date" ? "date" ? ? ? 12 15 ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" " Action" "X(25)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.SYSCAL.CalSubject
"SYSCAL.CalSubject" ? "X(74)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.SYSCAL.CreatedOn
"SYSCAL.CreatedOn" " Created on" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* System Calendar */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Add MAIN-FRAME
ON CHOOSE OF Bn_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN AddNewEntry.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Delete MAIN-FRAME
ON CHOOSE OF Bn_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DeleteEntry.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit MAIN-FRAME
ON CHOOSE OF Bn_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN EditEntry.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BUTTON-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-2 MAIN-FRAME
ON CHOOSE OF BUTTON-2 IN FRAME MAIN-FRAME /* Button 2 */
DO:
   RUN VALUE(SYSCAL.RunProgram) (BUFFER SYSCAL).
   RUN util\CalDone.p (BUFFER SYSCAL).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Action
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Action MAIN-FRAME
ON VALUE-CHANGED OF CB_Action IN FRAME MAIN-FRAME
DO:
   ASSIGN CB_Action.
   ASSIGN LI_Work = LOOKUP(CB_Action, cActionsList).
   IF LI_Work = 1 THEN DO:
      ASSIGN cFromAction = ""
             cToAction = "__"
             LL_Manual = no.
   END.
   ELSE DO:
      ASSIGN cFromAction = ENTRY(LI_Work,cActionsCode)
             cToAction = cFromAction
             LL_Manual = (ENTRY(LI_Work, cManualActions) = "yes").
   END.
   Bn_Add:SENSITIVE = LL_Manual.
   DISPLAY LL_Manual WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dFromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFromDate MAIN-FRAME
ON LEAVE OF dFromDate IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      {&SELF-NAME} = ? THEN DO:
      MESSAGE "Invalid Date - Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dToDate MAIN-FRAME
ON LEAVE OF dToDate IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      {&SELF-NAME} = ? OR
      dFromDate > {&SELF-NAME} THEN DO:
      MESSAGE "Invalid Date - Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Done MAIN-FRAME
ON VALUE-CHANGED OF LL_Done IN FRAME MAIN-FRAME /* Done */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Manual
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Manual MAIN-FRAME
ON VALUE-CHANGED OF LL_Manual IN FRAME MAIN-FRAME /* Manual */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_RecurringEntries
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_RecurringEntries MAIN-FRAME
ON VALUE-CHANGED OF LL_RecurringEntries IN FRAME MAIN-FRAME /* Show Recurring Entries */
DO:
   ASSIGN LL_RecurringEntries.
   IF LL_RecurringEntries THEN DO:
      DISABLE {&LIST-3} WITH FRAME MAIN-FRAME.
      cHeader:SCREEN-VALUE = " RECURRING  ENTRIES".
      RUN ShowRecurringEntries.
   END.
   ELSE DO:
      ENABLE {&LIST-3} WITH FRAME MAIN-FRAME.
      IF LL_WholePeriod THEN 
         HIDE dFromDate dToDate IN FRAME MAIN-FRAME.
      RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_WholePeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_WholePeriod MAIN-FRAME
ON VALUE-CHANGED OF LL_WholePeriod IN FRAME MAIN-FRAME /* Whole Period */
DO:
   ASSIGN LL_WholePeriod.
   IF LL_WholePeriod THEN DO:
      HIDE dFromDate dToDate IN FRAME MAIN-FRAME.
      RUN OpenQuery.
   END.
   ELSE DO:
      DISPLAY dFromDate dToDate WITH FRAME MAIN-FRAME.
      ENABLE dFromDate dToDate WITH FRAME MAIN-FRAME.
      RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSCAL.LogEvent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSCAL.LogEvent MAIN-FRAME
ON VALUE-CHANGED OF SYSCAL.LogEvent IN FRAME MAIN-FRAME /* Log on Maturity */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO Bn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Delete:SENSITIVE THEN 
      APPLY "CHOOSE" TO Bn_Delete.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO Bn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE SYSCAL THEN DO:
      RUN lib\GetUserID.p (SYSCAL.CreatedBy, OUTPUT cCreatedBy).
      ASSIGN cUsersList:LIST-ITEMS = SYSCAL.UsersList
             cProgram = ""
             LI_MainSerNo = (IF SYSCAL.MainSerNo = 0 AND SYSCAL.Recurring 
                                THEN SYSCAL.CalSerNo
                                ELSE SYSCAL.MainSerNo)
             LL_Done = (SYSCAL.RecStatus = "1")
             LL_RecurringEntries:SENSITIVE = (LI_MainSerNo > 0).

      IF SYSCAL.ToRun THEN DO:
         ASSIGN cRun = "RUN"
                cProgram = SYSCAL.RunProgram + " (BUFFER SYSCAL" +
                  (IF SYSCAL.PassParam = "" THEN ")."
                      ELSE (", " + '"' + SYSCAL.PassParam + '"' + ").")).
      END.
      ELSE DO:
         ASSIGN cRun = "Notes"
                cProgram = SYSCAL.RunProgram.
      END.
      IF SYSCAL.RecStatus = "0" THEN DO:
         ENABLE Bn_Edit Bn_Delete WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         DISABLE Bn_Edit Bn_Delete WITH FRAME MAIN-FRAME.
      END.
      DISPLAY {&LIST-1} LL_Done WITH FRAME MAIN-FRAME.
      ENABLE  {&LIST-2} Bn_Print WITH FRAME MAIN-FRAME.
      IF SYSCAL.RecStatus = "3" THEN DO:
         DISPLAY cDeleted WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE cDeleted IN FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      HIDE {&LIST-1} cDeleted LL_Done IN FRAME MAIN-FRAME.
      DISABLE Bn_Edit Bn_Delete Bn_Print WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSCAL.NotifyUsers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSCAL.NotifyUsers MAIN-FRAME
ON VALUE-CHANGED OF SYSCAL.NotifyUsers IN FRAME MAIN-FRAME /* Notify */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Status MAIN-FRAME
ON VALUE-CHANGED OF RB_Status IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Status
          cHeader = ENTRY(INTEGER(RB_Status) + 1, "Pending Entries,Entries Done,,Deleted Entries").
   DISPLAY cHeader WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSCAL.RecurFrq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSCAL.RecurFrq MAIN-FRAME
ON VALUE-CHANGED OF SYSCAL.RecurFrq IN FRAME MAIN-FRAME /* Recurring Frequency */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSCAL.Recurring
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSCAL.Recurring MAIN-FRAME
ON VALUE-CHANGED OF SYSCAL.Recurring IN FRAME MAIN-FRAME /* Recurring Event */
DO:
   {incl\NoChgTB.i}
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
   RUN OpenQuery.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Bn_Done.
  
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddNewEntry MAIN-FRAME 
PROCEDURE AddNewEntry :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF cFromAction = "" THEN DO:
      MESSAGE "Please Select a Specific Action" SKIP
              "before Adding a New Entry." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RUN util\CalEntry.w (cFromAction, BUFFER SYSCAL).
   ASSIGN RB_Status = "0".
   DISPLAY RB_Status.
   RUN OpenQuery.
   /*
   RUN util\CalNewEntry.p (cFromAction, dMaturity, cNotes, LL_NotifyUsers, 
                           cNotifyUsers, LL_ToRun, cParam,
                           LL_Recurring, cRecurFrq, iRecurUnits).
   */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteEntry MAIN-FRAME 
PROCEDURE DeleteEntry :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you Want to Delete the Selected Entry?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Deleting Entry..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".

   FIND CURRENT SYSCAL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SYSCAL THEN DO:
      MESSAGE "Record Currently Locked by Another User!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ASSIGN SYSCAL.RecStatus = "3".
   FIND CURRENT SYSCAL NO-LOCK NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditEntry MAIN-FRAME 
PROCEDURE EditEntry :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN util\CalEntry.w ("", BUFFER SYSCAL).
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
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
  DISPLAY LL_WholePeriod RB_Status CB_Action LL_Manual LL_RecurringEntries 
          LL_Done cUsersList cProgram cHeader cUserID cRun cCreatedBy 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE SYSCAL THEN 
    DISPLAY SYSCAL.NotifyUsers SYSCAL.CalSubject SYSCAL.Recurring SYSCAL.RecurFrq 
          SYSCAL.LogEvent SYSCAL.RecurUnits SYSCAL.ToRunTime SYSCAL.CalSerNo 
          SYSCAL.MainSerNo 
      WITH FRAME MAIN-FRAME.
  ENABLE LL_WholePeriod Bn_Print Bn_Done RB_Status CB_Action LL_Manual BUTTON-2 
         MAIN-BRW SYSCAL.NotifyUsers SYSCAL.CalSubject LL_Done SYSCAL.Recurring 
         cUsersList SYSCAL.RecurFrq SYSCAL.LogEvent cProgram 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT LL_WholePeriod THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH SYSCAL WHERE SYSCAL.RecStatus = RB_Status
                               AND SYSCAL.Maturity >= dFromDate
                               AND SYSCAL.Maturity <= dToDate
                               AND SYSCAL.ActionType >= cFromAction
                               AND SYSCAL.ActionType <= cToAction NO-LOCK,
                 EACH CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS"
                              AND CODES.Code = SYSCAL.ActionType NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
             FOR EACH SYSCAL WHERE SYSCAL.RecStatus = RB_Status
                               AND SYSCAL.ActionType >= cFromAction
                               AND SYSCAL.ActionType <= cToAction NO-LOCK,
                 EACH CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS"
                              AND CODES.Code = SYSCAL.ActionType NO-LOCK.
   END.
   DISPLAY cHeader.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintList MAIN-FRAME 
PROCEDURE PrintList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-BRW:PRIVATE-DATA = CB_Action:SCREEN-VALUE + 
                (IF LL_WholePeriod 
                    THEN " - No Defined Period"
                    ELSE (" - From: " + dFromDate:SCREEN-VALUE + " To: " + dToDate:SCREEN-VALUE)) +
                " (" + TRIM(cHeader:SCREEN-VALUE) + ")".
   RUN util\BrwSend.w (MAIN-BRW:Handle).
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
   IF NOT CAN-FIND (FIRST CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS" NO-LOCK) THEN
      RETURN "ERROR".
   ASSIGN dFromDate = DATE(MONTH(TODAY),1,YEAR(TODAY))
          dToDate = dFromDate
          cHeader = "Pending Entries"
          SYSCAL.Maturity:READ-ONLY IN BROWSE MAIN-BRW = yes.
   RUN lib\AddMth.p (INPUT-OUTPUT dToDate, 1).
   ASSIGN dToDate = dToDate - 1
          cActionsList = " All Actions"
          cActionsCode = ""
          cManualActions = ""
          cUserID = GC_UserID.
   FOR EACH CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS" NO-LOCK:
       ASSIGN cActionsCode = cActionsCode + "," + CODES.Code
              cActionsList = cActionsList + "," + CODES.Eng_Full
              cManualActions = cManualActions + "," + CODES.Frn_Short.
   END.
   ASSIGN CB_Action:LIST-ITEMS = cActionsList
          CB_Action = ENTRY(1, cActionsList)
          cFromAction = ""
          cToAction = "__".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowRecurringEntries MAIN-FRAME 
PROCEDURE ShowRecurringEntries :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY MAIN-BRW
          FOR EACH SYSCAL WHERE SYSCAL.MainSerNo = LI_MainSerNo NO-LOCK,
              EACH CODES WHERE CODES.Tbl_Name = "_CAL-ACTIONS"
                           AND CODES.Code = SYSCAL.ActionType NO-LOCK
                BY SYSCAL.Maturity DESCENDING.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

