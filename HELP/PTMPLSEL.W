&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\PTmplSelSel.w
  Description:  Help on Product Template Coverages Multiple Selection
   Parameters:  
       Author:  N.Salloum

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    PRODTMPL
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\Prodtmpl
&SCOPED-DEFINE MAIN-TABLE       PRODTMPL
&SCOPED-DEFINE MAIN-KEY         PRODTMPL.Cover
&SCOPED-DEFINE MAIN-DESC        ""
&SCOPED-DEFINE WHERE-CLAUSE     WHERE PRODTMPL.Product = P_Product AND PRODTMPL.Str_No = P_StrNo NO-LOCK, ~
 EACH COVERAGE WHERE COVERAGE.Cover = PRODTMPL.Cover
&SCOPED-DEFINE MAIN-BY          BY PRODTMPL.Order
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE SELECTION-LIST   No
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_Product AS CHAR INIT "FAP" NO-UNDO.
    DEF VAR P_StrNo   AS INT  INIT "1"   NO-UNDO.
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.
    DEF INPUT  PARAMETER P_Product AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_StrNo   AS INT  NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR CRLF       AS CHAR  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODTMPL COVERAGE

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW PRODTMPL.Cover COVERAGE.Eng_Desc ~
PRODTMPL.Order 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = P_Product ~
 AND PRODTMPL.Str_No = P_StrNo NO-LOCK, ~
      EACH COVERAGE WHERE COVERAGE.Cover = PRODTMPL.Cover NO-LOCK ~
    BY PRODTMPL.Order.
&Scoped-define TABLES-IN-QUERY-HELP-BRW PRODTMPL COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW PRODTMPL


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW SEL-LIST ~
Bn_SelectAll Bn_Select Bn_RemoveAll Bn_Remove LC_Details LC_Choice 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LI_Choice SEL-LIST LC_Details ~
LC_Choice 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header LI_Choice 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Remove 
     LABEL "<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove Selected Coverage"
     FONT 4.

DEFINE BUTTON Bn_RemoveAll 
     LABEL "<<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove All Coverages"
     FONT 4.

DEFINE BUTTON Bn_Select 
     LABEL ">":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include Selected Coverage"
     FONT 4.

DEFINE BUTTON Bn_SelectAll 
     LABEL ">>":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include All Coverages"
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
     SIZE 6.8 BY 1.24
     FONT 4.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Coverages"
     FONT 4.

DEFINE VARIABLE LC_Details AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 84 BY 4.29
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "  Product Template List of Coverages" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 53 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Choice AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "English", "E",
"French", "F",
"Arabic", "A"
     SIZE 12 BY 1.95 TOOLTIP "Select"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Choice AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Selected Coverages", 3
     SIZE 23.4 BY .86
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 13 BY .1
     BGCOLOR 0 FGCOLOR 0 .

DEFINE VARIABLE SEL-LIST AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 18.8 BY 11.1 TOOLTIP "Selected Coverages"
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      PRODTMPL, 
      COVERAGE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      PRODTMPL.Cover FORMAT "X(9)" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      COVERAGE.Eng_Desc COLUMN-LABEL "Description" FORMAT "X(47)"
            COLUMN-FONT 4
      PRODTMPL.Order FORMAT "X(4)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 68.8 BY 12.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Coverage(s)".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.4 HELP
          "Add a New Lot"
     B_OK AT ROW 1.14 COL 7 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 13
     LC_Header AT ROW 1.14 COL 20 COLON-ALIGNED NO-LABEL
     B_Help AT ROW 1.14 COL 94 HELP
          "Help"
     LI_Choice AT ROW 2.62 COL 1.4 HELP
          "Select Coverages" NO-LABEL
     B_Not AT ROW 3.52 COL 72.6
     HELP-BRW AT ROW 3.57 COL 1.8
     SEL-LIST AT ROW 4.62 COL 80.8 HELP
          "Selected Coverages" NO-LABEL
     Bn_SelectAll AT ROW 5.86 COL 72.6
     Bn_Select AT ROW 7.14 COL 72.6
     Bn_RemoveAll AT ROW 10.71 COL 72.6
     Bn_Remove AT ROW 12 COL 72.6
     PRODTMPL.AsPerCode AT ROW 15.86 COL 1.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "N/A", "0":U,
"G/C Art.", "1":U,
"S/C Ref.", "2":U
          SIZE 12.4 BY 2
          FGCOLOR 1 FONT 4
     LC_Details AT ROW 15.91 COL 15.6 NO-LABEL
     LC_Choice AT ROW 18.19 COL 1.8 NO-LABEL
     "Coverages" VIEW-AS TEXT
          SIZE 15.4 BY 1.05 AT ROW 3.52 COL 80.8
          FGCOLOR 4 FONT 23
     RECT-1 AT ROW 17.91 COL 1.8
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
         TITLE              = "Help on Product Coverages"
         COLUMN             = 44.4
         ROW                = 1.19
         HEIGHT             = 19.24
         WIDTH              = 99.8
         MAX-HEIGHT         = 19.24
         MAX-WIDTH          = 104
         VIRTUAL-HEIGHT     = 19.24
         VIRTUAL-WIDTH      = 104
         RESIZE             = no
         SCROLL-BARS        = no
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
/* BROWSE-TAB HELP-BRW B_Not HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR RADIO-SET PRODTMPL.AsPerCode IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       PRODTMPL.AsPerCode:HIDDEN IN FRAME HELP-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR BUTTON B_Not IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Details:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET LI_Choice IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.PRODTMPL,ims.COVERAGE WHERE ims.PRODTMPL ..."
     _Options          = "NO-LOCK"
     _OrdList          = "ims.PRODTMPL.Order|yes"
     _Where[1]         = "PRODTMPL.Product = P_Product
 AND PRODTMPL.Str_No = P_StrNo"
     _JoinCode[2]      = "COVERAGE.Cover = PRODTMPL.Cover"
     _FldNameList[1]   > ims.PRODTMPL.Cover
"PRODTMPL.Cover" ? "X(9)" "character" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Description" "X(47)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.PRODTMPL.Order
"PRODTMPL.Order" ? "X(4)" "character" ? ? 4 ? ? ? no ?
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


&Scoped-define SELF-NAME PRODTMPL.AsPerCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PRODTMPL.AsPerCode HELP-WIN
ON VALUE-CHANGED OF PRODTMPL.AsPerCode IN FRAME HELP-FRAME /* As per */
DO:
   {incl\NoChgRB.i}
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
   FOR EACH {&MAIN-TABLE} WHERE PRODTMPL.Product = P_Product AND PRODTMPL.Str_No = P_StrNo NO-LOCK:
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
      CASE LC_Choice:
           WHEN "E" THEN ASSIGN LC_Details = PRODTMPL.AsPerEng + 
                                             (IF PRODTMPL.NotesEng = "" 
                                                 THEN ""
                                                 ELSE (CRLF + "Notes: " + PRODTMPL.NotesEng)). 
           WHEN "F" THEN ASSIGN LC_Details = PRODTMPL.AsPerFrn + 
                                             (IF PRODTMPL.NotesFrn = "" 
                                                 THEN ""
                                                 ELSE (CRLF + "Notes: " + PRODTMPL.NotesFrn)). 
           WHEN "A" THEN ASSIGN LC_Details = PRODTMPL.AsPerArb + 
                                             (IF PRODTMPL.NotesArb = "" 
                                                 THEN ""
                                                 ELSE (CRLF + "Notes: " + PRODTMPL.NotesArb)). 

      END CASE.
      ENABLE PRODTMPL.AsPerCode WITH FRAME HELP-FRAME.
      DISPLAY PRODTMPL.AsPerCode LC_Details
         WITH FRAME HELP-FRAME.
   END.
   ELSE DO:
      HIDE PRODTMPL.AsPerCode LC_Choice LC_Details
        IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Choice HELP-WIN
ON VALUE-CHANGED OF LC_Choice IN FRAME HELP-FRAME
DO:
   ASSIGN LC_Choice.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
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
  ASSIGN Bn_Remove:SENSITIVE    = (SEL-LIST:NUM-ITEMS > 0)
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


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN CRLF = CHR(13) + CHR(10).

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
  DISPLAY LC_Header LI_Choice SEL-LIST LC_Details LC_Choice 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW SEL-LIST Bn_SelectAll Bn_Select 
         Bn_RemoveAll Bn_Remove LC_Details LC_Choice 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


