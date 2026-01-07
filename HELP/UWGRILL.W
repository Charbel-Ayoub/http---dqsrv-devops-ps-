&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\uwgrill.w
  Description:  Help on U/W Grills
   Parameters:  None
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    UWGRILL
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\re\uwgrill.w
&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE MAIN-KEY         CODES.Code
&SCOPED-DEFINE MAIN-DESC        REPLACE(CODES.Eng_Full,","," ")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE CODES.Tbl_Name = "_UWREQ-GRILLS"
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT True       NO-UNDO.       /* DNC */
    DEF VAR P_RETURN AS CHAR                 NO-UNDO.       /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_AgeLimits  AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME Grill-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES UWRGRILL CODES

/* Definitions for BROWSE Grill-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-Grill-BRW UWRGRILL.UW_SI ~
UWRGRILL.UW_ReqList[1] UWRGRILL.UW_ReqList[2] UWRGRILL.UW_ReqList[3] ~
UWRGRILL.UW_ReqList[4] UWRGRILL.UW_ReqList[5] UWRGRILL.UW_ReqList[6] ~
UWRGRILL.UW_ReqList[7] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Grill-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-Grill-BRW
&Scoped-define OPEN-QUERY-Grill-BRW OPEN QUERY Grill-BRW FOR EACH UWRGRILL ~
      WHERE UWRGRILL.UW_Grill = CODES.Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Grill-BRW UWRGRILL
&Scoped-define FIRST-TABLE-IN-QUERY-Grill-BRW UWRGRILL


/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW CODES.Code CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = "_UWREQ-GRILLS" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW CODES


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW ~
Grill-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Header 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected U/w Grill"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL " U/w Requirements" 
     VIEW-AS FILL-IN 
     SIZE 27.6 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Grill-BRW FOR 
      UWRGRILL SCROLLING.

DEFINE QUERY HELP-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Grill-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Grill-BRW HELP-WIN _STRUCTURED
  QUERY Grill-BRW NO-LOCK DISPLAY
      UWRGRILL.UW_SI FORMAT ">>>,>>>,>>9" COLUMN-FGCOLOR 9
      UWRGRILL.UW_ReqList[1] COLUMN-LABEL "Req#1"
      UWRGRILL.UW_ReqList[2] COLUMN-LABEL "Req#2"
      UWRGRILL.UW_ReqList[3] COLUMN-LABEL "Req#3"
      UWRGRILL.UW_ReqList[4] COLUMN-LABEL "Req#4"
      UWRGRILL.UW_ReqList[5] COLUMN-LABEL "Req#5"
      UWRGRILL.UW_ReqList[6] COLUMN-LABEL "Req#6"
      UWRGRILL.UW_ReqList[7]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 60.6 BY 6.62
         BGCOLOR 15 FGCOLOR 4 FONT 4 TOOLTIP "U/w Grill Requirements".

DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      CODES.Code COLUMN-LABEL "Grill" FORMAT "X(7)" COLUMN-FGCOLOR 4 COLUMN-FONT 4
      CODES.Eng_Full COLUMN-LABEL "U/W Grill Description" FORMAT "X(48)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 60.6 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select U/w Grill".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.4 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 12.6
     B_Help AT ROW 1.14 COL 56.4 HELP
          "Help"
     LC_Header AT ROW 1.24 COL 16.8 COLON-ALIGNED NO-LABEL
     HELP-BRW AT ROW 2.57 COL 1.4
     Grill-BRW AT ROW 9.71 COL 1.4 HELP
          "U/w Grill Limits"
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
         TITLE              = "Help on U/W Grills"
         COLUMN             = 75.6
         ROW                = 1.76
         HEIGHT             = 15.67
         WIDTH              = 62
         MAX-HEIGHT         = 19.52
         MAX-WIDTH          = 103.6
         VIRTUAL-HEIGHT     = 19.52
         VIRTUAL-WIDTH      = 103.6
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
/* BROWSE-TAB HELP-BRW LC_Header HELP-FRAME */
/* BROWSE-TAB Grill-BRW HELP-BRW HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

ASSIGN 
       Grill-BRW:NUM-LOCKED-COLUMNS IN FRAME HELP-FRAME = 1.

/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Grill-BRW
/* Query rebuild information for BROWSE Grill-BRW
     _TblList          = "ims.UWRGRILL"
     _Options          = "NO-LOCK"
     _Where[1]         = "UWRGRILL.UW_Grill = CODES.Code"
     _FldNameList[1]   > ims.UWRGRILL.UW_SI
"UWRGRILL.UW_SI" ? ">>>,>>>,>>9" "integer" ? 9 ? ? ? ? no ?
     _FldNameList[2]   > ims.UWRGRILL.UW_ReqList[1]
"UWRGRILL.UW_ReqList[1]" "Req#1" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.UWRGRILL.UW_ReqList[2]
"UWRGRILL.UW_ReqList[2]" "Req#2" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.UWRGRILL.UW_ReqList[3]
"UWRGRILL.UW_ReqList[3]" "Req#3" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.UWRGRILL.UW_ReqList[4]
"UWRGRILL.UW_ReqList[4]" "Req#4" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[6]   > ims.UWRGRILL.UW_ReqList[5]
"UWRGRILL.UW_ReqList[5]" "Req#5" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[7]   > ims.UWRGRILL.UW_ReqList[6]
"UWRGRILL.UW_ReqList[6]" "Req#6" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[8]   = ims.UWRGRILL.UW_ReqList[7]
     _Query            is NOT OPENED
*/  /* BROWSE Grill-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = ""_UWREQ-GRILLS"""
     _FldNameList[1]   > ims.CODES.Code
"CODES.Code" "Grill" "X(7)" "character" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "U/W Grill Description" "X(48)" "character" ? ? 4 ? ? ? no ?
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
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE CODES THEN DO:
      IF INTEGER(ENTRY(1,CODES.Frn_Full)) = 99 THEN DO:
         ASSIGN LC_AgeLimits = " NOT AGE RELATED"
                UWRGRILL.UW_ReqList[1]:LABEL IN BROWSE Grill-BRW = "Required"
                UWRGRILL.UW_ReqList[2]:LABEL IN BROWSE Grill-BRW = ""
                UWRGRILL.UW_ReqList[3]:LABEL IN BROWSE Grill-BRW = ""
                UWRGRILL.UW_ReqList[4]:LABEL IN BROWSE Grill-BRW = ""
                UWRGRILL.UW_ReqList[5]:LABEL IN BROWSE Grill-BRW = ""
                UWRGRILL.UW_ReqList[6]:LABEL IN BROWSE Grill-BRW = ""
                UWRGRILL.UW_ReqList[7]:LABEL IN BROWSE Grill-BRW = "".
      END.
      ELSE DO:
         ASSIGN LC_AgeLimits = REPLACE(CODES.Frn_Full, ",0", ",")
                UWRGRILL.UW_ReqList[1]:LABEL IN BROWSE Grill-BRW = "Age<=" + ENTRY(1,CODES.Frn_Full)
                UWRGRILL.UW_ReqList[2]:LABEL IN BROWSE Grill-BRW = ENTRY(1,LC_AgeLimits) + " - " + ENTRY(2,LC_AgeLimits)
                UWRGRILL.UW_ReqList[3]:LABEL IN BROWSE Grill-BRW = ENTRY(2,LC_AgeLimits) + " - " + ENTRY(3,LC_AgeLimits)
                UWRGRILL.UW_ReqList[4]:LABEL IN BROWSE Grill-BRW = ENTRY(3,LC_AgeLimits) + " - " + ENTRY(4,LC_AgeLimits)
                UWRGRILL.UW_ReqList[5]:LABEL IN BROWSE Grill-BRW = ENTRY(4,LC_AgeLimits) + " - " + ENTRY(5,LC_AgeLimits)
                UWRGRILL.UW_ReqList[6]:LABEL IN BROWSE Grill-BRW = ENTRY(5,LC_AgeLimits) + " - " + ENTRY(6,LC_AgeLimits)
                UWRGRILL.UW_ReqList[7]:LABEL IN BROWSE Grill-BRW = ENTRY(6,LC_AgeLimits) + " - " + ENTRY(7,LC_AgeLimits).
      END.
      OPEN QUERY Grill-BRW
             FOR EACH UWRGRILL WHERE UWRGRILL.UW_Grill = CODES.Code NO-LOCK.
      DISPLAY Grill-BRW
         WITH FRAME HELP-FRAME.
   END.
   ELSE DO:
      OPEN QUERY Grill-BRW
             FOR EACH UWRGRILL WHERE UWRGRILL.UW_Grill = ? NO-LOCK.
      HIDE Grill-BRW
        IN FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Grill-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */

{help\FH-MainB.i}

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
  DISPLAY LC_Header 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW Grill-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


