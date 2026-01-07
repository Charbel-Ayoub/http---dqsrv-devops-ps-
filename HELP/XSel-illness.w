&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\XSel-Illness.w
  Description:  Selecting Surgical Procedures & Medical Treatments
   Parameters:  
       Author:  N.Salloum
------------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    TABLES
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    util\TABLES.w
&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         cType + ":" + CODES.Code
&SCOPED-DEFINE MAIN-DESC        ""
&SCOPED-DEFINE WHERE-CLAUSE     WHERE CODES.WordIndex CONTAINS LC_LookFor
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
    DEF VAR P_Type AS CHAR INIT "1234" NO-UNDO.
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG NO-UNDO.
    DEF INPUT  PARAMETER P_Type    AS CHAR NO-UNDO.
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

DEF VAR LC_String  AS CHAR NO-UNDO.
DEF VAR LC_Words   AS CHAR NO-UNDO.
DEF VAR cType AS CHAR NO-UNDO.
DEF VAR LC_CString  AS CHAR NO-UNDO.
DEF VAR cDesc  AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
CODES.Code +  " - "  + IF (length(CODES.Eng_Full) <= 82) THEN (CODES.Eng_Full) ELSE (Substr(CODES.Eng_Full,1,79) + "...") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH CODES NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH CODES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW CODES


/* Definitions for FRAME HELP-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_NEW B_OK B_Cancel CB_Type Bn_Search ~
LC_Search HELP-BRW SEL-LIST Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove ~
LC_Description 
&Scoped-Define DISPLAYED-OBJECTS CB_Type LI_Choice LC_Search SEL-LIST ~
LC_Description 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_Choice LI_NbrSel LI_Length 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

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
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24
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
     SIZE 5.6 BY 1.24 TOOLTIP "Return Selected Risk(s)"
     FONT 4.

DEFINE VARIABLE CB_Type AS CHARACTER FORMAT "X(256)":U INITIAL "2- ICD Diagnosis" 
     LABEL "Select" 
     VIEW-AS COMBO-BOX INNER-LINES 7
     LIST-ITEMS "1- Surgical Procedures","2- ICD Diagnosis","3- Imaging Procedures","4- Laboratory Codes","5- Pathology Procedures","6- Nuclear Medicine","9- External Causes of Injury" 
     DROP-DOWN-LIST
     SIZE 36.4 BY 1 TOOLTIP "Select what to View"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Description AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 96.6 BY 3.48
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AltCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Alternate" 
     VIEW-AS FILL-IN 
     SIZE 20.4 BY 1.05 TOOLTIP "Alternate Code"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_OldCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Old Code" 
     VIEW-AS FILL-IN 
     SIZE 20.4 BY 1.05
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Search AS CHARACTER FORMAT "X(256)":U 
     LABEL "Search &For" 
     VIEW-AS FILL-IN 
     SIZE 83.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Length AS INTEGER FORMAT ">>,>>9 bytes":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_NbrSel AS INTEGER FORMAT ">,>>9":U INITIAL 0 
     LABEL "#Selected" 
     VIEW-AS FILL-IN 
     SIZE 7.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Choice AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "", 3
     SIZE 3.4 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE SEL-LIST AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 26.2 BY 11 TOOLTIP "Selected Codes"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      CODES.Code +  " - "  + IF (length(CODES.Eng_Full) <= 82) THEN (CODES.Eng_Full) ELSE (Substr(CODES.Eng_Full,1,79) + "...") COLUMN-LABEL "Medical Act" FORMAT "X(92)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 96.6 BY 12.19
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_Help AT ROW 1.05 COL 129.6 HELP
          "Help"
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New Lot"
     B_OK AT ROW 1.14 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 13.2
     CB_Type AT ROW 1.43 COL 59.8 COLON-ALIGNED HELP
          "Select Option"
     Bn_Search AT ROW 2.43 COL 100 HELP
          "Search for Entered Token(s)"
     LI_Choice AT ROW 2.57 COL 116 HELP
          "All Users,  All users Except List or Only the Selected Userst?" NO-LABEL
     LC_Search AT ROW 2.62 COL 12.6 COLON-ALIGNED HELP
          "Enter Tokens to Search for and Press [ Search ]" DEBLANK  AUTO-RETURN 
     HELP-BRW AT ROW 3.76 COL 1.6 HELP
          "Double-Click or Press [ Enter ] to Select Risk"
     B_Not AT ROW 3.86 COL 100
     SEL-LIST AT ROW 4.86 COL 109 HELP
          "Selected Risks" NO-LABEL
     Bn_SelectAll AT ROW 6.19 COL 100 HELP
          "Select All Listed Risks"
     Bn_Select AT ROW 7.48 COL 100 HELP
          "Select Highlighted Risk"
     Bn_RemoveAll AT ROW 11.05 COL 100 HELP
          "Remove All Selected Risks"
     Bn_Remove AT ROW 12.33 COL 100 HELP
          "Remove Highlighted Selected Risk"
     LC_Description AT ROW 16.14 COL 1.6 NO-LABEL
     LC_OldCode AT ROW 16.14 COL 112.8 COLON-ALIGNED
     LC_AltCode AT ROW 17.24 COL 112.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_NbrSel AT ROW 18.33 COL 109.2 COLON-ALIGNED
     LI_Length AT ROW 18.33 COL 117.2 COLON-ALIGNED NO-LABEL
     "Selected Codes" VIEW-AS TEXT
          SIZE 22 BY .91 AT ROW 3.67 COL 109.6
          FGCOLOR 0 FONT 23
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
         TITLE              = "Selecting Medical Surgical Procedures & Medical Treatments"
         COLUMN             = 5.8
         ROW                = 4.38
         HEIGHT             = 20.24
         WIDTH              = 135.2
         MAX-HEIGHT         = 21
         MAX-WIDTH          = 135.2
         VIRTUAL-HEIGHT     = 21
         VIRTUAL-WIDTH      = 135.2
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW LC_Search HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR BUTTON B_Not IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AltCode IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_AltCode:HIDDEN IN FRAME HELP-FRAME           = TRUE.

ASSIGN 
       LC_Description:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_OldCode IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_OldCode:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LI_Choice IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Length IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LI_Length:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_NbrSel IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LI_NbrSel:HIDDEN IN FRAME HELP-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > "_<CALC>"
"CODES.Code +  "" - ""  + IF (length(CODES.Eng_Full) <= 82) THEN (CODES.Eng_Full) ELSE (Substr(CODES.Eng_Full,1,79) + ""..."")" "Medical Act" "X(92)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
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
    OPEN QUERY HELP-BRW FOR EACH CODES 
              WHERE CODES.WordIndex CONTAINS LC_LookFor NO-LOCK.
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
  LC_Work = SEL-LIST:LIST-ITEMS.
  RUN CheckLength.
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      GET FIRST HELP-BRW.
      DO WHILE AVAILABLE {&MAIN-TABLE}:
         IF LOOKUP({&MAIN-KEY}, LC_WORK) = 0 THEN
             LC_WORK = LC_WORK + "," + {&MAIN-KEY}.
         GET NEXT HELP-BRW.
      END.
   END.
   RUN CheckLength.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   /* Old Code 
   IF LC_LookFor <> "" THEN DO:
      FOR EACH {&MAIN-TABLE} WHERE CODES.WordIndex CONTAINS LC_LookFor NO-LOCK:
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
   Old Code */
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


&Scoped-define SELF-NAME CB_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Type HELP-WIN
ON VALUE-CHANGED OF CB_Type IN FRAME HELP-FRAME /* Select */
DO:
   ASSIGN CB_Type
          cType = SUBSTR(CB_Type:SCREEN-VALUE,1,1).
   IF TRIM(P_Type) <> "" THEN DO:
      IF INDEX(P_Type, cType) = 0 THEN DO:
         MESSAGE "You are Restricted to Medical Acts of:" SKIP(1)
                 "Type(s):" P_Type SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   ASSIGN LC_Search = "___".
   CASE cType:
       WHEN "1" THEN ASSIGN LC_CString = "%MED-NSP" + "S%"
                            HELP-BRW:TOOLTIP = "Surgical Codes".
       WHEN "2" THEN ASSIGN LC_CString = "%MED-NSP" + "D%"
                            HELP-BRW:TOOLTIP = "Diagnosis Codes".
       WHEN "3" THEN ASSIGN LC_CString = "%MED-NSP-IMG" + "%"
                            HELP-BRW:TOOLTIP = "Imaging Procedures".
       WHEN "4" THEN ASSIGN LC_CString = "%MED-NSP-LAB" + "%"
                            HELP-BRW:TOOLTIP = "Laboratory Codes".
       WHEN "5" THEN ASSIGN LC_CString = "%MED-NSP-PAT" + "%"
                            HELP-BRW:TOOLTIP = "Pathology Procedures".
       WHEN "6" THEN ASSIGN LC_CString = "%MED-NSP-NUC" + "%"
                            HELP-BRW:TOOLTIP = "Nuclear Medicine".
       WHEN "9" THEN ASSIGN LC_CString = "%MED-NSP" + "X%"
                            HELP-BRW:TOOLTIP = "Injury Causes".
   END CASE.
   APPLY "LEAVE" TO LC_Search.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
  LC_Work = SEL-LIST:LIST-ITEMS.
  RUN CheckLength.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  {help\FH-DefSl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
  HIDE LI_Length LI_NbrSel IN FRAME HELP-FRAME.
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
   DEF VAR iPos    AS INT  NO-UNDO.
   DEF VAR i       AS INT  NO-UNDO.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN Bn_Select:SENSITIVE = (SEL-LIST:LOOKUP({&MAIN-KEY}) = 0) AND
                                   (SEL-LIST:LOOKUP("!" + {&MAIN-KEY}) = 0)
             LC_AltCode     = "" /* (IF Eng_Short = "" THEN "" ELSE ENTRY(2, Eng_Short)) */
             LC_Description = CODES.Eng_Full /* + " (" + LC_AltCode + ")" */
             LC_OldCode     = CODES.Frn_Short
             LC_Description:BGCOLOR = 15.
      DISPLAY LC_Description /* LC_OldCode LC_AltCode */
         WITH FRAME HELP-FRAME.
      ASSIGN LI_Work = NUM-ENTRIES(LC_Search, " ").
      IF LI_WORK > 0 THEN DO:
         DO i = 1 TO LI_Work:
            ASSIGN LC_Work = ENTRY(i, LC_Search, " ").
            IF LENGTH(LC_Work) < 3 OR
               LC_Work = "and" THEN NEXT.
            IF INDEX(LC_Work, "*") > 0 THEN
               LC_Work = REPLACE(LC_Work, "*", "").
            ASSIGN iPos = INDEX(LC_Description, LC_Work).
            IF iPos > 0 THEN DO:
               LC_Description:SET-SELECTION(iPos, iPos + Length(LC_Work)).
               LEAVE.
            END.
         END.
      END.
   END.
   ELSE DO:
      HIDE LC_Description LC_OldCode LC_AltCode IN FRAME HELP-FRAME.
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
  ASSIGN LC_WORK = LC_Search
         LC_Search.
  IF LC_WORK <> LC_Search OR 
     LC_Search = "" THEN DO:
     IF LC_Search = "" THEN DO:
        LC_LookFor = LC_CString.
     END.
     ELSE DO:
        RUN CleanDesc (LC_Search, OUTPUT LC_Words).
        ASSIGN LC_LookFor  = LC_CString + " (" + LC_Words + ")".
     END.
     OPEN QUERY HELP-BRW FOR EACH CODES
                 WHERE CODES.WordIndex CONTAINS LC_LookFor NO-LOCK.
     IF AVAILABLE CODES THEN DO:
        REPOSITION HELP-BRW TO RECID RECID(CODES).
        APPLY "ENTRY" TO HELP-BRW.
     END.
     ELSE
        RETURN NO-APPLY.
  END.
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


&Scoped-define SELF-NAME SEL-LIST
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-LIST HELP-WIN
ON ENTRY OF SEL-LIST IN FRAME HELP-FRAME
DO:
  ASSIGN LC_Focus = "S"
         Bn_Remove:SENSITIVE    = (SEL-LIST:NUM-ITEMS > 0)
         Bn_RemoveAll:SENSITIVE = (SEL-LIST:NUM-ITEMS > 0)
         Bn_Select:SENSITIVE    = no
         Bn_SelectAll:SENSITIVE = no
         LI_Length = LENGTH(SEL-LIST:LIST-ITEMS)
         LI_NbrSel = NUM-ENTRIES(SEL-LIST:LIST-ITEMS)
         B_Not:SENSITIVE        = False AND (LI_Choice = 3) AND 
                                  (SEL-LIST:NUM-ITEMS > 0).
  DISPLAY LI_Length LI_NbrSel WITH FRAME HELP-FRAME.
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
      RUN lib\GetxMedAct.p (LC_Cover, OUTPUT cDesc).
      ASSIGN LC_Description:SCREEN-VALUE = cDesc
             LC_Description:BGCOLOR = 14.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN LC_String  = ""
       LC_LookFor = LC_String
       LC_Saved   = LC_LookFor
       LC_Search  = "".

{help\FH-MainS.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckLength HELP-WIN 
PROCEDURE CheckLength :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   ASSIGN LI_Length = LENGTH(LC_Work)
          LI_NbrSel = NUM-ENTRIES(LC_Work).
   IF LI_Length > 5000 OR
      LI_NbrSel >= 800 THEN DO:
      MESSAGE "You've Selected" TRIM(STRING(LI_NbrSel,">>>,>>9"))
                      "Codes, with a Length of:" 
              TRIM(STRING(LI_Length,">>>,>>9")) "bytes" SKIP
              "which exceeds the Maximum Allowed length!" SKIP(1)
              "Operation will not be carried forward." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      ASSIGN LC_Work = "".
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDesc HELP-WIN 
PROCEDURE CleanDesc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER IN_String  AS CHAR.
DEF OUTPUT PARAMETER OUT_String AS CHAR.

DEF VAR lc_Buffer      AS CHAR NO-UNDO.
DEF VAR lc_String      AS CHAR NO-UNDO.
DEF VAR lc_Rule        AS CHAR NO-UNDO.
DEF VAR lc_Token       AS CHAR NO-UNDO.
DEF VAR lc_char        AS CHAR NO-UNDO.
DEF VAR ll_Wild_Char   AS LOG  NO-UNDO.
DEF VAR lc_Alt         AS CHAR NO-UNDO.

DEF VAR Noise_Char AS CHAR NO-UNDO 
        INIT "~`!@#$%_+={}|[]\:;'<>?,.Ü".      /* skipping: & ( ) * ^  */
DEF VAR li_length      AS INT NO-UNDO.
DEF VAR li_TokenLength AS INT NO-UNDO.
DEF VAR i              AS INT NO-UNDO.
DEF VAR j              AS INT NO-UNDO.
   
/* Eliminate Noise characters */
ASSIGN li_Length = LENGTH(Noise_Char)
       LC_Buffer = IN_String.
       
DO i = 1 TO li_Length:
   Assign lc_char   = substr(Noise_Char, i , 1).
          lc_Buffer = REPLACE(lc_Buffer, lc_Char, "").
END.

Assign lc_Buffer = REPLACE(lc_Buffer, " and ", " & ")
       lc_Buffer = REPLACE(lc_Buffer, " et ", " & ")
       lc_Buffer = REPLACE(lc_Buffer, " or ", " ^ ")
       lc_Buffer = REPLACE(lc_Buffer, " ou ", " ^ ")
       lc_Buffer = REPLACE(lc_Buffer, "-", " ")
       lc_Buffer = REPLACE(lc_Buffer, "^ ^", "^")
       lc_Buffer = REPLACE(lc_Buffer, "^*" , "^")
       lc_Buffer = REPLACE(lc_Buffer, " *" , "*")
       lc_Buffer = REPLACE(lc_Buffer, "**" , "*")
       lc_Buffer = REPLACE(lc_Buffer, "^", " ^ ")
       lc_Buffer = REPLACE(lc_Buffer, "(" , " ( ")
       lc_Buffer = REPLACE(lc_Buffer, ")" , " ) ")
       lc_Buffer = REPLACE(lc_Buffer, "&" , " & ")
       /* Special Disregards for Medical Codes */
          LC_Buffer = REPLACE(LC_Buffer, "(s)" , "")
          LC_Buffer = REPLACE(LC_Buffer, "(es)" , "")
          LC_Buffer = REPLACE(LC_Buffer, " requiring " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " with " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " without " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " into " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " per " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " for " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " than " , " ")
       {incl\WIdxRule.i}
       li_Length = NUM-ENTRIES(lc_BUFFER, " ")
       lc_String = "".

PROCESS-STRING:
DO i = 1 TO li_Length:
   lc_Token = ENTRY(i, lc_BUFFER, " ").
   IF INDEX("^&()",TRIM(lc_Token)) > 0 THEN DO:       /* OR Operator */
      lc_String = lc_String + TRIM(lc_Token).
      NEXT PROCESS-STRING.
   END.
         
   IF INDEX(lc_Token, "*") > 0
      THEN Assign ll_Wild_Char = true
                  lc_Token     = REPLACE(lc_Token, "*", "").
      ELSE Assign ll_Wild_Char = false.
          
   /* Check Minimum Token Length */
      
   IF LENGTH(lc_Token) < 3 AND
      NOT LL_Wild_Char THEN NEXT PROCESS-STRING.
      
   /* Eliminate DOUBLE Letters and Last Character is {e,h} AND
         LENGTH of Token > 3  ------ TO BE DONE */
   RUN lib\TokenAdj.p (INPUT-OUTPUT LC_Token).

   IF LL_Wild_Char THEN
      ASSIGN LC_String = LC_String + " " + LC_Token + "*".
   ELSE DO:
      ASSIGN LC_String = LC_String + " " + LC_Token.
   END.
END.
            
ASSIGN OUT_String = SUBSTR(LC_String, 2).
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN  _DEFAULT-ENABLE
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
  DISPLAY CB_Type LI_Choice LC_Search SEL-LIST LC_Description 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_Help B_NEW B_OK B_Cancel CB_Type Bn_Search LC_Search HELP-BRW 
         SEL-LIST Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove LC_Description 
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
DEF VAR nItems AS INT NO-UNDO.
DEF VAR nCodes AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cList AS CHAR NO-UNDO.
DO WITH FRAME HELP-FRAME:
   IF P_Type <> "" THEN DO:
      ASSIGN nItems = NUM-ENTRIES(CB_Type:LIST-ITEMS)
             nCodes = LENGTH(TRIM(P_Type))
             cList = "".
      DO i = 1 TO nItems:
         IF INDEX(P_Type, SUBSTR(ENTRY(i,CB_Type:LIST-ITEMS),1,1)) > 0 THEN DO:
            cList = cList + "," + ENTRY(i,CB_Type:LIST-ITEMS).
         END.
      END.
      IF cList <> "" THEN DO: 
         ASSIGN CB_Type:LIST-ITEMS = SUBSTR(cList,2)
                CB_Type = ENTRY(1, CB_Type:LIST-ITEMS).
      END.
      DISPLAY CB_Type WITH FRAME HELP-FRAME.
      IF NUM-ENTRIES(CB_Type:LIST-ITEMS) = 1 THEN DO:
         APPLY "VALUE-CHANGED" TO CB_Type.
         DISABLE CB_Type WITH FRAME HELP-FRAME.
         RETURN "".
      END.
   END.
   APPLY "VALUE-CHANGED" TO CB_Type.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

