&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Cur-Sel.w
  Description:  Help on Currencies Multiple Selection
   Parameters:  
       Author:  N.Salloum

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    CURRENCY
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    util\Currency.w
&SCOPED-DEFINE MAIN-TABLE       CURRENCY
&SCOPED-DEFINE MAIN-KEY         CURRENCY.Cur_Code
&SCOPED-DEFINE MAIN-DESC        CURRENCY.Cur_Desc
&SCOPED-DEFINE WHERE-CLAUSE     
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE SELECTION-LIST   No
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CURRENCY

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW CURRENCY.Cur_Code CURRENCY.Cur_Desc ~
CURRENCY.Cur_Short CURRENCY.CBCode CURRENCY.ISOCode 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH CURRENCY NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW CURRENCY


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LI_Choice B_NEW B_OK B_Cancel B_Help ~
HELP-BRW B_Not SEL-LIST Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove 
&Scoped-Define DISPLAYED-OBJECTS LI_Choice SEL-LIST LC_Header 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Remove 
     LABEL "<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove Selected Currency"
     FONT 4.

DEFINE BUTTON Bn_RemoveAll 
     LABEL "<<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove All Selected Currencies"
     FONT 4.

DEFINE BUTTON Bn_Select 
     LABEL ">":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include Selected C/y"
     FONT 4.

DEFINE BUTTON Bn_SelectAll 
     LABEL ">>":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include All Currencies"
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
     SIZE 6.8 BY 1.24 TOOLTIP "Negate Selected List"
     FONT 4.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected C/Y List"
     FONT 4.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "Currencies" 
      VIEW-AS TEXT 
     SIZE 15.4 BY .81
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_Choice AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Currencies", 1,
"All Except List", 2,
"Selected Currencies", 3
     SIZE 23.4 BY 2.33 TOOLTIP "Select option"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.6 BY 1.67.

DEFINE VARIABLE SEL-LIST AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 18.8 BY 10.71 TOOLTIP "Selected Currencies"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      CURRENCY.Cur_Code COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CURRENCY.Cur_Desc FORMAT "X(33)" COLUMN-FONT 4
      CURRENCY.Cur_Short COLUMN-FONT 4
      CURRENCY.CBCode COLUMN-LABEL "CBC" COLUMN-FGCOLOR 3 COLUMN-FONT 4
      CURRENCY.ISOCode COLUMN-LABEL "ISO" COLUMN-FGCOLOR 3 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 59.4 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Available Currencies".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     LI_Choice AT ROW 1.24 COL 37.6 HELP
          "All Currencies, All Except List or Only the Selected Currencies" NO-LABEL
     B_NEW AT ROW 1.24 COL 67.2 HELP
          "Add a New Lot"
     B_OK AT ROW 1.24 COL 72.8 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.24 COL 78.6
     B_Help AT ROW 1.24 COL 84.4 HELP
          "Help"
     HELP-BRW AT ROW 3.76 COL 1.8 HELP
          "Select Currencies and press Select Button when Done"
     B_Not AT ROW 3.76 COL 63.4
     SEL-LIST AT ROW 5.19 COL 71.2 HELP
          "Selected Currencies" NO-LABEL
     Bn_SelectAll AT ROW 6.1 COL 63.4
     Bn_Select AT ROW 7.43 COL 63.4
     Bn_RemoveAll AT ROW 10.95 COL 63.4
     Bn_Remove AT ROW 12.24 COL 63.4
     LC_Header AT ROW 2.81 COL 1.8 NO-LABEL
     RECT-1 AT ROW 1.1 COL 66.2
     "Selected" VIEW-AS TEXT
          SIZE 17.4 BY .62 AT ROW 4.52 COL 71.4
          FGCOLOR 0 FONT 4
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
         TITLE              = "Help on Currencies"
         COLUMN             = 24.2
         ROW                = 3
         HEIGHT             = 15.29
         WIDTH              = 90.4
         MAX-HEIGHT         = 17.95
         MAX-WIDTH          = 103.6
         VIRTUAL-HEIGHT     = 17.95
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
/* BROWSE-TAB HELP-BRW B_Help HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.CURRENCY"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.CURRENCY.Cur_Code
"CURRENCY.Cur_Code" ? ? "character" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.CURRENCY.Cur_Desc
"CURRENCY.Cur_Desc" ? "X(33)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" ? ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.CURRENCY.CBCode
"CURRENCY.CBCode" "CBC" ? "character" ? 3 4 ? ? ? no ?
     _FldNameList[5]   > ims.CURRENCY.ISOCode
"CURRENCY.ISOCode" "ISO" ? "character" ? 3 4 ? ? ? no ?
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
   ASSIGN LC_WORK = "".
   FOR EACH {&MAIN-TABLE} {&WHERE-CLAUSE} NO-LOCK:
       LC_WORK = LC_WORK + "," + {&MAIN-KEY}.
   END.
   ASSIGN SEL-LIST:LIST-ITEMS = SUBSTR(LC_WORK, 2).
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN Bn_Select:SENSITIVE = (SEL-LIST:LOOKUP({&MAIN-KEY}) = 0) AND
                                   (SEL-LIST:LOOKUP("!" + {&MAIN-KEY}) = 0).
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
          B_Not:SENSITIVE = (LI_Choice = 5).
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
  ASSIGN Bn_Remove:SENSITIVE    = (SEL-LIST:NUM-ITEMS > 0)
         Bn_RemoveAll:SENSITIVE = (SEL-LIST:NUM-ITEMS > 0)
         Bn_Select:SENSITIVE    = no
         Bn_SelectAll:SENSITIVE = no
         B_Not:SENSITIVE        = (LI_Choice = 5) AND 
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


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */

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
  DISPLAY LI_Choice SEL-LIST LC_Header 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE LI_Choice B_NEW B_OK B_Cancel B_Help HELP-BRW B_Not SEL-LIST 
         Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


