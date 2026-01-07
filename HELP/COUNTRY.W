&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Countries.w
  Description:  Help on Profession (Single Selection)
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    LOCATION
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    root\Location.w
&SCOPED-DEFINE MAIN-TABLE       LOCATION
&SCOPED-DEFINE MAIN-KEY         substr(LOCATION.Loc_Code,5,3)
&SCOPED-DEFINE MAIN-DESC        LOCATION.Latin_Name
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE LOCATION.Loc_Word CONTAINS LC_LookFor
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        True

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_Address AS CHAR            NO-UNDO.            /* DNC */
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.            /* DNC */
    ASSIGN P_Address = "Hamra ... Line 1..." + chr(13) + chr(10) +
                       "Achrafieh Line 2..." + chr(13) + chr(10) +
                       "Line 3..." + chr(13) + chr(10) +
                       "Line 4...".
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT  PARAMETER P_Address AS CHAR NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_LookFor AS CHAR INIT "$C* $T4" NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES LOCATION

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW LOCATION.Latin_Name ~
(IF (SUBSTR(LOCATION.Loc_Code,1,1) = "0" ) THEN (STRING(LOCATION.Loc_Code,"9999-999")) ELSE (STRING(LOCATION.Loc_Code,"99999-99"))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH LOCATION ~
      WHERE LOCATION.Loc_Word CONTAINS Lc_LookFor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW LOCATION
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW LOCATION


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_Search ~
Bn_Search HELP-BRW LC_EDITOR 
&Scoped-Define DISPLAYED-OBJECTS LC_Scope Lc_ScopeName LC_Header LC_Search ~
LC_EDITOR LC_Mouhafazat LC_Caza LC_Zone 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Scope Lc_ScopeName LC_Header LC_Mouhafazat LC_Caza ~
LC_Zone 
&Scoped-define List-2 LC_Search Bn_Search 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-LC_EDITOR 
       MENU-ITEM m_Copy         LABEL "&Copy"         
       MENU-ITEM m_Search       LABEL "&Search"       
       MENU-ITEM m_And          LABEL "&And"          
       MENU-ITEM m_Or           LABEL "&Or"           .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Search 
     LABEL "&Search":L 
     SIZE 11 BY 1.14 TOOLTIP "Start Searching"
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Country"
     BGCOLOR 8 .

DEFINE VARIABLE LC_EDITOR AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 49.2 BY 4.95 TOOLTIP " Right-Click for options"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Caza AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "Countries" 
     VIEW-AS FILL-IN 
     SIZE 15.4 BY 1.24
     BGCOLOR 7 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Mouhafazat AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Scope AS CHARACTER FORMAT "XXX":U INITIAL "000" 
     LABEL "Scope" 
     VIEW-AS FILL-IN 
     SIZE 7.4 BY 1.29
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE Lc_ScopeName AS CHARACTER FORMAT "X(40)":U INITIAL "Worldwide" 
     VIEW-AS FILL-IN 
     SIZE 52.8 BY 1.29
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Search AS CHARACTER FORMAT "X(256)":U 
     LABEL "Search &For" 
     VIEW-AS FILL-IN 
     SIZE 60 BY 1.14
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Zone AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 49.6 BY 6.43.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      LOCATION SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      LOCATION.Latin_Name COLUMN-LABEL "Latin Name" COLUMN-FONT 4
      (IF (SUBSTR(LOCATION.Loc_Code,1,1) = "0" ) THEN (STRING(LOCATION.Loc_Code,"9999-999")) ELSE (STRING(LOCATION.Loc_Code,"99999-99"))) COLUMN-LABEL "Location" FORMAT "x(8)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 54.8 BY 13.81
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.1 COL 1.8 HELP
          "Add a New User"
     B_OK AT ROW 1.1 COL 7.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.1 COL 13
     B_Help AT ROW 1.1 COL 102 HELP
          "Help"
     LC_Scope AT ROW 1.19 COL 32.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Lc_ScopeName AT ROW 1.19 COL 39.6 COLON-ALIGNED NO-LABEL
     LC_Header AT ROW 2.57 COL 1.8 NO-LABEL
     LC_Search AT ROW 2.62 COL 32.6 COLON-ALIGNED HELP
          "Enter Tokens of Location(s) to search for and press <Enter>" DEBLANK 
     Bn_Search AT ROW 2.62 COL 96.4
     HELP-BRW AT ROW 4.05 COL 1.8 HELP
          "Select Location and press Return"
     LC_EDITOR AT ROW 6.24 COL 57.2 HELP
          "Press Mouse Right-Click for Options" NO-LABEL
     LC_Mouhafazat AT ROW 12.48 COL 56.4 COLON-ALIGNED NO-LABEL
     LC_Caza AT ROW 14.38 COL 56.4 COLON-ALIGNED NO-LABEL
     LC_Zone AT ROW 16.38 COL 56.4 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 11.43 COL 57.2
     "Mouhafazat" VIEW-AS TEXT
          SIZE 13.8 BY .71 AT ROW 11.67 COL 58.4
          FGCOLOR 4 
     "Caza" VIEW-AS TEXT
          SIZE 6.4 BY .71 AT ROW 13.57 COL 58.4
          FGCOLOR 4 
     "Zone" VIEW-AS TEXT
          SIZE 7.2 BY .71 AT ROW 15.57 COL 58.4
          FGCOLOR 4 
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
         TITLE              = "Help on Locations"
         COLUMN             = 25
         ROW                = 4.1
         HEIGHT             = 17.24
         WIDTH              = 107.6
         MAX-HEIGHT         = 30.95
         MAX-WIDTH          = 159.8
         VIRTUAL-HEIGHT     = 30.95
         VIRTUAL-WIDTH      = 159.8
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
/* BROWSE-TAB HELP-BRW Bn_Search HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Search IN FRAME HELP-FRAME
   2                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR FILL-IN LC_Caza IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LC_EDITOR:POPUP-MENU IN FRAME HELP-FRAME       = MENU POPUP-MENU-LC_EDITOR:HANDLE
       LC_EDITOR:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Mouhafazat IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Scope IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Lc_ScopeName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Search IN FRAME HELP-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Zone IN FRAME HELP-FRAME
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
     _TblList          = "ims.LOCATION"
     _Options          = "NO-LOCK"
     _Where[1]         = "LOCATION.Loc_Word CONTAINS Lc_LookFor"
     _FldNameList[1]   > ims.LOCATION.Latin_Name
"LOCATION.Latin_Name" "Latin Name" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(IF (SUBSTR(LOCATION.Loc_Code,1,1) = ""0"" ) THEN (STRING(LOCATION.Loc_Code,""9999-999"")) ELSE (STRING(LOCATION.Loc_Code,""99999-99"")))" "Location" "x(8)" ? ? 4 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON ALT-S OF FRAME HELP-FRAME
DO:
   RUN EXE_QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Search HELP-WIN
ON CHOOSE OF Bn_Search IN FRAME HELP-FRAME /* Search */
DO:
   RUN EXE_QUERY.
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
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* New Unit */
DO:
  {help\FH-New.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
  APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
   {help\FH-Deflt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   DEF VAR LI_LEN AS INT NO-UNDO.
   ASSIGN LI_LEN = LENGTH(TRIM(LOCATION.Loc_Code))
          LC_Mouhafazat = ""
          LC_Caza       = ""
          LC_Zone       = "".
   IF AVAILABLE LOCATION THEN DO:
      IF LI_LEN > 1 THEN 
         RUN lib\GetLoc.p(SUBSTR(LOCATION.Loc_Code,1,1), no, OUTPUT LC_Mouhafazat).
      IF SUBSTR(LOCATION.Loc_Code,1,1) = "0" THEN DO:
         ASSIGN LC_Mouhafazat:SCREEN-VALUE = LC_Mouhafazat.
         IF SUBSTR(LOCATION.Loc_Code,1,4) <> "0000" THEN DO:
            LC_WORK = "0000" + SUBSTR(LOCATION.Loc_Code,2,3).
            RUN lib\GetLoc.p(LC_WORK, no, OUTPUT LC_Zone).
         END.
         ASSIGN LC_Mouhafazat:SCREEN-VALUE = LC_Mouhafazat
                LC_Caza:SCREEN-VALUE = ""
                LC_Zone:SCREEN-VALUE = LC_Zone.
      END.
      ELSE DO:
         IF LI_LEN > 2 THEN       
            RUN lib\GetLoc.p(SUBSTR(LOCATION.Loc_Code,1,2), no, OUTPUT LC_Caza).
         IF LI_LEN > 3 THEN 
            RUN lib\GetLoc.p(SUBSTR(LOCATION.Loc_Code,1,3), no, OUTPUT LC_Zone).
         ASSIGN LC_Mouhafazat:SCREEN-VALUE = LC_Mouhafazat
                LC_Caza:SCREEN-VALUE = LC_Caza
                LC_Zone:SCREEN-VALUE = LC_Zone.
      END.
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
  ASSIGN LC_LookFor = (IF TRIM(LC_Search) <> "" 
                          THEN " (" + LC_Search + ")"
                          ELSE "") + "($C0000* $T4)".
  APPLY "ENTRY" TO Bn_Search.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Search HELP-WIN
ON RETURN OF LC_Search IN FRAME HELP-FRAME /* Search For */
DO:
  APPLY "LEAVE" TO SELF.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_And
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_And HELP-WIN
ON CHOOSE OF MENU-ITEM m_And /* And */
DO:
  DO WITH FRAME HELP-FRAME:
   ASSIGN LC_SEARCH = LC_SEARCH + " and " + LC_EDITOR:SELECTION-TEXT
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
   ASSIGN LC_SEARCH = LC_EDITOR:SELECTION-TEXT
          LC_SEARCH:SCREEN-VALUE = LC_EDITOR:SELECTION-TEXT.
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
   ASSIGN LC_SEARCH = LC_SEARCH + " or " + LC_EDITOR:SELECTION-TEXT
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
   RUN EXE_QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
Assign LC_LookFor = "($C0000* $T4)"
       LC_Scope   = ""
       LC_Search  = ""
       LC_ScopeName = "WorldWide"
       LC_EDITOR    = P_Address.

{help\DFHMainB.i}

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
  DISPLAY LC_Scope Lc_ScopeName LC_Header LC_Search LC_EDITOR LC_Mouhafazat 
          LC_Caza LC_Zone 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_Search Bn_Search HELP-BRW LC_EDITOR 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EXE_QUERY HELP-WIN 
PROCEDURE EXE_QUERY :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   DEF VAR LC_SAVE  AS CHAR NO-UNDO.
   DEF VAR LC_INDEX AS CHAR NO-UNDO.
   DEF VAR LC_LIST  AS CHAR NO-UNDO.
   DEF VAR I AS INT NO-UNDO.
   DEF VAR J AS INT NO-UNDO.
   DEF VAR LC_SOUND AS CHAR NO-UNDO.
   ASSIGN LC_SAVE    = LC_LookFor
          LC_LookFor = REPLACE(LC_LookFor, " or ", " ^ ")
          LC_LookFor = REPLACE(LC_LookFor, " and ", " & ")
          LC_INDEX = LC_LookFor
          LC_LIST  = ""
          LC_INDEX = REPLACE(LC_INDEX, "-", " ")
          LC_INDEX = REPLACE(LC_INDEX, ",", " ")
          LC_INDEX = REPLACE(LC_INDEX, "|", " ")
          LC_INDEX = REPLACE(LC_INDEX, "(", " ")
          LC_INDEX = REPLACE(LC_INDEX, ")", " ")
          LC_INDEX = REPLACE(LC_INDEX, ".", " ")
          LC_INDEX = REPLACE(LC_INDEX, "/", " ")
          J = NUM-ENTRIES(LC_INDEX, " ").
   DO I = 1 TO J:
       LC_WORK = ENTRY(I, LC_INDEX, " ").
       IF LC_WORK = "&" OR
          LC_WORK = "^" OR
          SUBSTR(LC_WORK,1,1) = "$" THEN DO:
          LC_LIST = LC_LIST + " " + LC_WORK.
       END.
       ELSE DO:   
          IF LENGTH(LC_WORK) > 2 THEN DO:
             RUN LIB\SOUNDEX.P(LC_WORK, OUTPUT LC_SOUND).
             LC_LIST = LC_LIST + " " + LC_SOUND.
          END.
       END.
   END.
   LC_LookFor = LC_List.        

   OPEN  QUERY HELP-BRW FOR EACH LOCATION
         WHERE LOCATION.Loc_Word CONTAINS LC_LookFor NO-LOCK.
   LC_LookFor = LC_SEARCH.
   IF AVAILABLE LOCATION THEN DO WITH FRAME HELP-FRAME:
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


