&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\CoverSel.w
  Description:  Help on Insurance Coverages Multiple Selection
   Parameters:  
       Author:  N.Salloum

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    COVERAGE
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\Coverage.w
&SCOPED-DEFINE MAIN-TABLE       COVERAGE
&SCOPED-DEFINE MAIN-KEY         COVERAGE.Cover
&SCOPED-DEFINE MAIN-DESC        ""
&SCOPED-DEFINE WHERE-CLAUSE     WHERE COVERAGE.Cover_Word CONTAINS LC_LookFor
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE SELECTION-LIST   No
&SCOPED-DEFINE CHILD-REC        False
&SCOPED-DEFINE BEFORE-WAIT      ExecuteQuery

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF BUFFER MAIN-BUFFER FOR COVERAGE.
DEF VAR LC_LookFor AS CHAR NO-UNDO.
DEF VAR LC_Saved   AS CHAR NO-UNDO.
DEF VAR LC_Cover   AS CHAR NO-UNDO.
DEF VAR LC_Focus   AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COVERAGE

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW COVERAGE.Eng_Desc COVERAGE.Cover 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH COVERAGE ~
      WHERE COVERAGE.Cover_Word CONTAINS LC_LookFor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW COVERAGE


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_Search ~
Bn_Search HELP-BRW SEL-LIST Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove ~
LC_Notes 
&Scoped-Define DISPLAYED-OBJECTS LC_Search LI_Choice SEL-LIST LC_Notes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_Choice 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-LC_Notes 
       MENU-ITEM m_Copy         LABEL "&Copy"         
       MENU-ITEM m_Search       LABEL "&Search"       
       MENU-ITEM m_And          LABEL "&And"          
       MENU-ITEM m_Or           LABEL "&Or"           .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Remove 
     LABEL "<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove Selected Risk"
     FONT 4.

DEFINE BUTTON Bn_RemoveAll 
     LABEL "<<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove All Selected Risks"
     FONT 4.

DEFINE BUTTON Bn_Search 
     LABEL "&Search":L 
     SIZE 14.6 BY 1.14 TOOLTIP "Start Searching"
     FONT 4.

DEFINE BUTTON Bn_Select 
     LABEL ">":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include Selected Risk"
     FONT 4.

DEFINE BUTTON Bn_SelectAll 
     LABEL ">>":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include All Risks"
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Not 
     LABEL "Not":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Negate Selections"
     FONT 4.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Risk(s)"
     FONT 4.

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 89.8 BY 2.29
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Search AS CHARACTER FORMAT "X(256)":U 
     LABEL "Search &For" 
     VIEW-AS FILL-IN 
     SIZE 62.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Choice AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "", 3
     SIZE 3.4 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SEL-LIST AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 18.8 BY 11 TOOLTIP "Selected Risks"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      COVERAGE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      COVERAGE.Eng_Desc COLUMN-LABEL "Description" FORMAT "X(52)"
            COLUMN-FONT 4
      COVERAGE.Cover COLUMN-LABEL "C  o  d  e" COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 67.2 BY 12.19
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New Lot"
     B_OK AT ROW 1.14 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 13.2
     B_Help AT ROW 1.14 COL 93.2 HELP
          "Help"
     LC_Search AT ROW 2.52 COL 12.6 COLON-ALIGNED HELP
          "Enter Tokens to Search for and Press [ Search ]" DEBLANK  AUTO-RETURN 
     Bn_Search AT ROW 2.52 COL 77.4 HELP
          "Search for Entered Token(s)"
     LI_Choice AT ROW 2.67 COL 92.8 HELP
          "All Users,  All users Except List or Only the Selected Userst?" NO-LABEL
     HELP-BRW AT ROW 3.76 COL 1.6 HELP
          "Double-Click or Press [ Enter ] to Select Risk"
     B_Not AT ROW 3.76 COL 71
     SEL-LIST AT ROW 4.95 COL 80 HELP
          "Selected Risks" NO-LABEL
     Bn_SelectAll AT ROW 6.29 COL 71 HELP
          "Select All Listed Risks"
     Bn_Select AT ROW 7.57 COL 71 HELP
          "Select Highlighted Risk"
     Bn_RemoveAll AT ROW 11.14 COL 71 HELP
          "Remove All Selected Risks"
     Bn_Remove AT ROW 12.43 COL 71 HELP
          "Remove Highlighted Selected Risk"
     LC_Notes AT ROW 16.1 COL 9 HELP
          "Risk Notes (Press Right-mouse Button to select Options)" NO-LABEL
     "Coverages" VIEW-AS TEXT
          SIZE 15.4 BY .91 AT ROW 3.76 COL 80.6
          FGCOLOR 0 FONT 23
     "Notes:" VIEW-AS TEXT
          SIZE 7 BY .71 AT ROW 16.1 COL 1.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on Insurance Coverages"
         COLUMN             = 28.2
         ROW                = 3.29
         HEIGHT             = 19.91
         WIDTH              = 100
         MAX-HEIGHT         = 21
         MAX-WIDTH          = 103.6
         VIRTUAL-HEIGHT     = 21
         VIRTUAL-WIDTH      = 103.6
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = no.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW LI_Choice HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR BUTTON B_Not IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Notes:POPUP-MENU IN FRAME HELP-FRAME       = MENU POPUP-MENU-LC_Notes:HANDLE
       LC_Notes:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR RADIO-SET LI_Choice IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.COVERAGE"
     _Options          = "NO-LOCK"
     _Where[1]         = "COVERAGE.Cover_Word CONTAINS LC_LookFor"
     _FldNameList[1]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Description" "X(52)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.COVERAGE.Cover
"COVERAGE.Cover" "C  o  d  e" ? "character" ? 4 ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Remove
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Remove HELP-WIN
ON CHOOSE OF Bn_Remove IN FRAME HELP-FRAME /* < */
DO:
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  LC_TEXT = SEL-LIST:LIST-ITEMS.
  n = SEL-LIST:NUM-ITEMS.
  IF n > 0 THEN DO:
     DO i = n TO 1 By -1:
        IF SEL-LIST:IS-SELECTED(i) THEN
           LL_WORK = SEL-LIST:DELETE(i).
     END.
     DISPLAY SEL-LIST
        WITH FRAME HELP-FRAME.
     APPLY "ENTRY" TO SEL-LIST.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) in List!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_RemoveAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RemoveAll HELP-WIN
ON CHOOSE OF Bn_RemoveAll IN FRAME HELP-FRAME /* << */
DO:
   ASSIGN SEL-LIST:LIST-ITEMS = "".
   DISPLAY SEL-LIST
      WITH FRAME HELP-FRAME.
   APPLY "ENTRY" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Search HELP-WIN
ON CHOOSE OF Bn_Search IN FRAME HELP-FRAME /* Search */
DO:
   RUN ExecuteQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Select HELP-WIN
ON CHOOSE OF Bn_Select IN FRAME HELP-FRAME /* > */
DO:
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  ASSIGN LC_TEXT = ""
         n = HELP-BRW:NUM-SELECTED-ROWS.
  IF n > 0 THEN DO:
     DO i = 1 TO n:
        IF HELP-BRW:FETCH-SELECTED-ROW(i)     AND
           (SEL-LIST:LOOKUP({&MAIN-KEY}) = 0  AND
            SEL-LIST:LOOKUP("!" + {&MAIN-KEY}) = 0) THEN
           LC_TEXT = LC_TEXT + "," + {&MAIN-KEY}.
     END.
     IF LC_TEXT <> "" THEN
        LL_WORK = SEL-LIST:ADD-LAST(SUBSTR(LC_TEXT,2)).
     DISPLAY SEL-LIST
        WITH FRAME HELP-FRAME.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) in Browse!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SelectAll HELP-WIN
ON CHOOSE OF Bn_SelectAll IN FRAME HELP-FRAME /* >> */
DO:
   IF SEL-LIST:LIST-ITEMS = ? THEN
      LC_WORK = "".
   ELSE
      LC_WORK = SEL-LIST:LIST-ITEMS.
   IF LC_LookFor <> "" THEN DO:
      FOR EACH {&MAIN-TABLE} WHERE COVERAGE.Cover_Word CONTAINS LC_LookFor NO-LOCK:
          IF LOOKUP({&MAIN-KEY}, LC_WORK) = 0 THEN
             LC_WORK = LC_WORK + "," + {&MAIN-KEY}.
      END.
   END.
   ELSE DO:
      FOR EACH {&MAIN-TABLE}  NO-LOCK:
          IF LOOKUP({&MAIN-KEY}, LC_WORK) = 0 THEN
             LC_WORK = LC_WORK + "," + {&MAIN-KEY}.
      END.
   END.
   IF ENTRY(1,LC_WORK) = "" THEN
      ASSIGN SEL-LIST:LIST-ITEMS = SUBSTR(LC_WORK, 2).
   ELSE
      ASSIGN SEL-LIST:LIST-ITEMS = LC_WORK.
   DISPLAY SEL-LIST
      WITH FRAME HELP-FRAME.
   APPLY "ENTRY" TO SEL-LIST.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  {help\FH-Cancl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_NEW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NEW HELP-WIN
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* Add */
DO:
  {help\FH-New.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Not
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Not HELP-WIN
ON CHOOSE OF B_Not IN FRAME HELP-FRAME /* Not */
DO:
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_OLD  AS CHAR NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  ASSIGN LC_TEXT = SEL-LIST:LIST-ITEMS
         n = SEL-LIST:NUM-ITEMS.
  IF n > 0 THEN DO:
     LC_TEXT = "".
     DO i = 1 TO n:
        IF SEL-LIST:IS-SELECTED(i) THEN DO:
           ASSIGN LC_WORK = SEL-LIST:ENTRY(i)
                  LC_OLD  = LC_WORK.
           IF SUBSTR(LC_WORK,1,1) = "!" 
           THEN LC_WORK = SUBSTR(LC_WORK,2).
           ELSE LC_WORK = "!" + LC_WORK.
           ASSIGN LC_TEXT = LC_TEXT + "," + LC_WORK.
        END.
        ELSE
           ASSIGN LC_TEXT = LC_TEXT + "," + SEL-LIST:ENTRY(i).
     END.
     ASSIGN SEL-LIST:LIST-ITEMS = SUBSTR(LC_TEXT,2).
     DISPLAY SEL-LIST
        WITH FRAME HELP-FRAME.
     APPLY "ENTRY" TO SEL-LIST.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) to Negate!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
   DEF VAR i AS INT NO-UNDO.
   CASE LI_Choice:
        WHEN 1 THEN P_RETURN = "*".
        WHEN 2 THEN DO:
             P_RETURN = "".
             DO i = 1 TO SEL-LIST:NUM-ITEMS:
                P_RETURN = P_RETURN + ",!" + SEL-LIST:ENTRY(i).
             END.
             P_RETURN = SUBSTR(P_RETURN,2) + ",*".
         END.
        WHEN 3 THEN P_RETURN = IF SEL-LIST:LIST-ITEMS = ? 
                                  THEN ""
                                  ELSE SEL-LIST:LIST-ITEMS.
   END CASE.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
      MESSAGE "RETURNED VALUE IS:" SKIP(1)
              "[" + P_RETURN + "]"
         VIEW-AS ALERT-BOX INFORMATION.
  &ENDIF
  APPLY "GO" TO FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-DefSl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
  ASSIGN LC_Focus = "B".
  IF NOT AVAILABLE {&MAIN-TABLE} THEN
     ASSIGN Bn_Select:SENSITIVE    = no
            Bn_SelectAll:SENSITIVE = no.
  ELSE DO:
     ASSIGN Bn_Select:SENSITIVE    = (HELP-BRW:NUM-SELECTED-ROWS > 0)
            Bn_SelectAll:SENSITIVE = yes.  
  END.
  ASSIGN Bn_Remove:SENSITIVE    = no
         Bn_RemoveAll:SENSITIVE = no
         B_Not:SENSITIVE        = no.
  APPLY "VALUE-CHANGED" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN Bn_Select:SENSITIVE = (SEL-LIST:LOOKUP({&MAIN-KEY}) = 0) AND
                                   (SEL-LIST:LOOKUP("!" + {&MAIN-KEY}) = 0)
             LC_Notes = (IF COVERAGE.Frn_Desc = "" 
                            THEN "" 
                            ELSE "in French: " + COVERAGE.Frn_Desc + CHR(13) + CHR(10)) + 
                        (IF COVERAGE.Arb_Desc = "" 
                            THEN "" 
                            ELSE "in Arabic: " + COVERAGE.Arb_Desc).
      DISPLAY LC_Notes
         WITH FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Search HELP-WIN
ON END-ERROR OF LC_Search IN FRAME HELP-FRAME /* Search For */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Search HELP-WIN
ON LEAVE OF LC_Search IN FRAME HELP-FRAME /* Search For */
DO:
   Assign {&SELF-NAME}.
   IF {&SELF-NAME} = ? THEN {&SELF-NAME} = "".
   LC_LookFor = TRIM(LC_Search).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Choice HELP-WIN
ON ENTRY OF LI_Choice IN FRAME HELP-FRAME
DO:
   ASSIGN Bn_Remove:SENSITIVE = no
          Bn_RemoveAll:SENSITIVE = no
          Bn_Select:SENSITIVE = no
          Bn_SelectAll:SENSITIVE = no
          B_Not:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Choice HELP-WIN
ON VALUE-CHANGED OF LI_Choice IN FRAME HELP-FRAME
DO:
   ASSIGN LI_Choice
          B_Not:SENSITIVE = (LI_Choice = 3).
   IF LI_Choice = 1 THEN DO:
      ASSIGN LL_WORK = Bn_SelectAll:SENSITIVE
             Bn_SelectAll:SENSITIVE = yes.
      APPLY "CHOOSE" TO Bn_SelectAll.
      ASSIGN Bn_SelectAll:SENSITIVE = LL_WORK.
   END.
   ELSE DO:
      IF SEL-LIST:NUM-ITEMS > 0 THEN
         ASSIGN LC_WORK = REPLACE(SEL-LIST:LIST-ITEMS, "!", "")
                SEL-LIST:LIST-ITEMS = LC_WORK.
   END.
   DISPLAY SEL-LIST
      WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_And
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_And HELP-WIN
ON CHOOSE OF MENU-ITEM m_And /* And */
DO:
  DO WITH FRAME HELP-FRAME:
   ASSIGN LC_SEARCH = LC_SEARCH + " and " + LC_Notes:SELECTION-TEXT
          LC_SEARCH:SCREEN-VALUE = LC_SEARCH.
   APPLY "LEAVE" TO LC_SEARCH.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Copy HELP-WIN
ON CHOOSE OF MENU-ITEM m_Copy /* Copy */
DO:
 DO WITH FRAME HELP-FRAME:
   ASSIGN LC_SEARCH = LC_Notes:SELECTION-TEXT
          LC_SEARCH:SCREEN-VALUE = LC_Notes:SELECTION-TEXT.
   APPLY "LEAVE" TO LC_SEARCH.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Or
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Or HELP-WIN
ON CHOOSE OF MENU-ITEM m_Or /* Or */
DO:
  DO WITH FRAME HELP-FRAME:
   ASSIGN LC_SEARCH = LC_SEARCH + " or " + LC_Notes:SELECTION-TEXT
          LC_SEARCH:SCREEN-VALUE = LC_SEARCH.
   APPLY "LEAVE" TO LC_SEARCH.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Search HELP-WIN
ON CHOOSE OF MENU-ITEM m_Search /* Search */
DO:
   RUN ExecuteQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-LIST
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-LIST HELP-WIN
ON ENTRY OF SEL-LIST IN FRAME HELP-FRAME
DO:
  ASSIGN LC_Focus = "S"
         Bn_Remove:SENSITIVE    = (SEL-LIST:NUM-ITEMS > 0)
         Bn_RemoveAll:SENSITIVE = (SEL-LIST:NUM-ITEMS > 0)
         Bn_Select:SENSITIVE    = no
         Bn_SelectAll:SENSITIVE = no
         B_Not:SENSITIVE        = False AND (LI_Choice = 3) AND 
                                  (SEL-LIST:NUM-ITEMS > 0).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-LIST HELP-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-LIST IN FRAME HELP-FRAME
DO:
   APPLY "CHOOSE" TO Bn_Remove.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-LIST HELP-WIN
ON VALUE-CHANGED OF SEL-LIST IN FRAME HELP-FRAME
DO:
   ASSIGN LC_Cover = {&SELF-NAME}:SCREEN-VALUE.
   IF LC_Cover <> "" THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Cover = LC_Cover NO-LOCK NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN
         ASSIGN LC_Notes = "*** Error - Not Found ***".
      ELSE
         ASSIGN LC_Notes = "Selected Cover: " + MAIN-BUFFER.Eng_Desc + CHR(13) + CHR(10) +
                           (IF MAIN-BUFFER.Frn_Desc = "" 
                               THEN "" 
                               ELSE "in French: " + MAIN-BUFFER.Frn_Desc + CHR(13) + CHR(10)) + 
                           (IF MAIN-BUFFER.Arb_Desc = "" 
                               THEN "" 
                               ELSE "in Arabic: " + MAIN-BUFFER.Arb_Desc).
   END.
   ELSE
      ASSIGN LC_Notes = "".
   DISPLAY LC_Notes
      WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
Assign LC_LookFor = ""
       LC_Saved   = LC_LookFor
       LC_Search  = "".

{help\FH-MainS.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
  THEN DELETE WIDGET HELP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN _DEFAULT-ENABLE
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
  DISPLAY LC_Search LI_Choice SEL-LIST LC_Notes 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_Search Bn_Search HELP-BRW SEL-LIST 
         Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove LC_Notes 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExecuteQuery HELP-WIN 
PROCEDURE ExecuteQuery :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
   DEF VAR LC_INDEX AS CHAR NO-UNDO.
   DEF VAR LC_LIST  AS CHAR NO-UNDO.
   DEF VAR I AS INT NO-UNDO.
   DEF VAR J AS INT NO-UNDO.
   DEF VAR LC_SOUND AS CHAR NO-UNDO.
   IF LC_Search = "" THEN DO:
       OPEN  QUERY HELP-BRW FOR EACH COVERAGE NO-LOCK.
   END.
   ELSE DO:
       ASSIGN LC_LookFor = LC_SEARCH
              LC_LookFor = REPLACE(LC_LookFor, " or ", " ^ ")
              LC_LookFor = REPLACE(LC_LookFor, " and ", " & ")
              LC_INDEX = LC_LookFor
              LC_LIST  = "".
       {insur\AdjSrch.i LC_INDEX}
       ASSIGN J = NUM-ENTRIES(LC_INDEX, " ").
       DO I = 1 TO J:
           LC_WORK = ENTRY(I, LC_INDEX, " ").
           IF LC_WORK = "&" OR
              LC_WORK = "^" THEN DO:
              LC_LIST = LC_LIST + " " + LC_WORK.
           END.
           ELSE DO:   
              IF LENGTH(LC_WORK) > 2 THEN DO:
                 /* RUN LIB\SOUNDEX.P(LC_WORK, OUTPUT LC_SOUND).
                 LC_LIST = LC_LIST + " " + LC_SOUND. */
                 LC_LIST = LC_LIST + " " + LC_WORK.
              END.
           END.
       END.
       ASSIGN LC_LookFor = LC_List
              LC_Saved   = LC_LookFor.

       OPEN  QUERY HELP-BRW FOR EACH COVERAGE
             WHERE COVERAGE.Cover_Word CONTAINS LC_LookFor NO-LOCK. 
       LC_LookFor = LC_SEARCH.
   END.
   IF AVAILABLE COVERAGE THEN DO WITH FRAME HELP-FRAME:
      GET FIRST HELP-BRW.
      ASSIGN LR_RECID = RECID({&MAIN-TABLE}).
      REPOSITION HELP-BRW TO RECID LR_RECID.
      APPLY "ENTRY" TO HELP-BRW.
      APPLY "VALUE-CHANGED" TO HELP-BRW.
   END.
   ELSE
      RETURN "ERROR".    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


