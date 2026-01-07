&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\GrpKtg.w
  Description:  Help on Group Categories
   Parameters:  
       Author:  Rana Saliba
      Created:  06/01/97 

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    GRPKTG
&SCOPED-DEFINE CALLED-BUTTON    Add
&SCOPED-DEFINE CALL-SEQUENCE    insur\group\GrpKtg.w
&SCOPED-DEFINE MAIN-TABLE       GRPKTG
&SCOPED-DEFINE MAIN-KEY         GRPKTG.Grp_Ktg
&SCOPED-DEFINE MAIN-DESC        REPLACE(GRPKTG.Ktg_Desc, ",", " ")
&SCOPED-DEFINE WHERE-CLAUSE     WHERE GRPKTG.Grp_SerNo = P_SerNo
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_SerNo  AS INT INIT 1      NO-UNDO.
    DEF VAR P_NEW    AS LOG  INIT True  NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_SerNo  AS INT  NO-UNDO.
    DEF INPUT  PARAMETER P_NEW    AS LOG  NO-UNDO.          /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_Cur1    AS CHAR    NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GRPKTG

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW GRPKTG.Grp_Ktg GRPKTG.Ktg_Desc ~
IF GRPKTG.Med_Cover = "N" THEN "" ELSE (GRPKTG.IP_Class[1] + (IF GRPKTG.IP_CNSS[1] THEN "+ss" ELSE "-ss") + (IF GRPKTG.Med_Cover = "B" THEN (" -O/P" +  (IF GRPKTG.OP_CNSS[1] THEN "+ss" ELSE "-ss")) ELSE "")) ~
GRPKTG.Med_MaxAge[1] ~
IF (GRPKTG.Med_Cover = "N" OR GRPKTG.Med_MaxNbr[1] = 0) THEN "" ELSE (GRPKTG.IP_Class[2] + (IF GRPKTG.IP_CNSS[2] THEN "+ss" ELSE "-ss") + (IF GRPKTG.Med_Cover = "B" THEN (" -O/P" +  (IF GRPKTG.OP_CNSS[2] THEN "+ss" ELSE "-ss")) ELSE "")) ~
GRPKTG.Med_MaxAge[2] GRPKTG.Med_MaxNbr[1] ~
IF (GRPKTG.Med_Cover = "N" OR GRPKTG.Med_MaxNbr[2] = 0) THEN "" ELSE (GRPKTG.IP_Class[3] + (IF GRPKTG.IP_CNSS[3] THEN "+ss" ELSE "-ss") + (IF GRPKTG.Med_Cover = "B" THEN (" -O/P" +  (IF GRPKTG.OP_CNSS[3] THEN "+ss" ELSE "-ss")) ELSE "")) ~
GRPKTG.Med_MaxAge[3] GRPKTG.Med_MaxNbr[2] ~
IF (GRPKTG.Med_Cover = "N" OR GRPKTG.Med_MaxNbr[3] = 0) THEN "" ELSE (GRPKTG.IP_Class[4] + (IF GRPKTG.IP_CNSS[4] THEN "+ss" ELSE "-ss") + (IF GRPKTG.Med_Cover = "B" THEN (" -O/P" +  (IF GRPKTG.OP_CNSS[4] THEN "+ss" ELSE "-ss")) ELSE "")) ~
GRPKTG.Med_MaxAge[4] GRPKTG.Med_MaxNbr[3] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH GRPKTG ~
      WHERE GRPKTG.Grp_SerNo = P_SerNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW GRPKTG
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW GRPKTG


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GRPKTG.Med_Cover GRPKTG.BSI_Formula ~
GRPKTG.ForcePlan 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES GRPKTG
&Scoped-define FIRST-ENABLED-TABLE GRPKTG
&Scoped-Define ENABLED-OBJECTS B_OK B_NEW B_Cancel B_Help HELP-BRW LC_BSI 
&Scoped-Define DISPLAYED-FIELDS GRPKTG.Med_Cover GRPKTG.BSI_Formula ~
GRPKTG.ForcePlan GRPKTG.Ktg_Desc 
&Scoped-Define DISPLAYED-OBJECTS LC_Group LC_BSI 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Group GRPKTG.Bnf_Class[1] GRPKTG.Bnf_Class[2] ~
GRPKTG.Bnf_Class[3] GRPKTG.Bnf_Class[4] GRPKTG.MTrfSerNo ~
GRPKTG.Bnf_Class[5] GRPKTG.Bnf_Class[7] GRPKTG.Bnf_Class[8] GRPKTG.Ktg_Desc 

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
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U NO-FOCUS
     LABEL "Select":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_BSI AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 48.8 BY 3.62 TOOLTIP "Basic Sum Insured Computation Formula"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Group AS CHARACTER FORMAT " X(256)":U 
     LABEL "Group" 
     VIEW-AS FILL-IN 
     SIZE 87.2 BY 1.1
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      GRPKTG SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      GRPKTG.Grp_Ktg COLUMN-LABEL "Ktegory" COLUMN-FGCOLOR 4 COLUMN-FONT 4
            LABEL-FONT 4
      GRPKTG.Ktg_Desc COLUMN-LABEL "Category Description" FORMAT "X(34)"
            COLUMN-FONT 4 LABEL-FONT 4
      IF GRPKTG.Med_Cover = "N" THEN "" ELSE (GRPKTG.IP_Class[1] + (IF GRPKTG.IP_CNSS[1] THEN "+ss" ELSE "-ss") + (IF GRPKTG.Med_Cover = "B" THEN (" -O/P" +  (IF GRPKTG.OP_CNSS[1] THEN "+ss" ELSE "-ss")) ELSE "")) COLUMN-LABEL " Self: Plan" FORMAT "X(15)"
            COLUMN-FGCOLOR 9 COLUMN-FONT 4 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15 LABEL-FONT 4
      GRPKTG.Med_MaxAge[1] COLUMN-LABEL "Age" FORMAT ">>" COLUMN-FGCOLOR 4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15 LABEL-FONT 4
      IF (GRPKTG.Med_Cover = "N" OR GRPKTG.Med_MaxNbr[1] = 0) THEN "" ELSE (GRPKTG.IP_Class[2] + (IF GRPKTG.IP_CNSS[2] THEN "+ss" ELSE "-ss") + (IF GRPKTG.Med_Cover = "B" THEN (" -O/P" +  (IF GRPKTG.OP_CNSS[2] THEN "+ss" ELSE "-ss")) ELSE "")) COLUMN-LABEL " Spouse: Plan" FORMAT "X(15)"
            COLUMN-FGCOLOR 9 COLUMN-FONT 4 LABEL-FGCOLOR 9 LABEL-BGCOLOR 14 LABEL-FONT 4
      GRPKTG.Med_MaxAge[2] COLUMN-LABEL "Age" FORMAT ">>" COLUMN-FGCOLOR 4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 14 LABEL-FONT 4
      GRPKTG.Med_MaxNbr[1] COLUMN-LABEL "#Sp" FORMAT ">>" COLUMN-FGCOLOR 12
            LABEL-FGCOLOR 12 LABEL-BGCOLOR 14 LABEL-FONT 4
      IF (GRPKTG.Med_Cover = "N" OR GRPKTG.Med_MaxNbr[2] = 0) THEN "" ELSE (GRPKTG.IP_Class[3] + (IF GRPKTG.IP_CNSS[3] THEN "+ss" ELSE "-ss") + (IF GRPKTG.Med_Cover = "B" THEN (" -O/P" +  (IF GRPKTG.OP_CNSS[3] THEN "+ss" ELSE "-ss")) ELSE "")) COLUMN-LABEL " Child: Plan" FORMAT "X(15)"
            COLUMN-FGCOLOR 9 COLUMN-FONT 4 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15 LABEL-FONT 4
      GRPKTG.Med_MaxAge[3] COLUMN-LABEL "Age" FORMAT ">>" COLUMN-FGCOLOR 4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15 LABEL-FONT 4
      GRPKTG.Med_MaxNbr[2] COLUMN-LABEL "#Ch" FORMAT ">>" COLUMN-FGCOLOR 12
            LABEL-FGCOLOR 12 LABEL-BGCOLOR 15 LABEL-FONT 4
      IF (GRPKTG.Med_Cover = "N" OR GRPKTG.Med_MaxNbr[3] = 0) THEN "" ELSE (GRPKTG.IP_Class[4] + (IF GRPKTG.IP_CNSS[4] THEN "+ss" ELSE "-ss") + (IF GRPKTG.Med_Cover = "B" THEN (" -O/P" +  (IF GRPKTG.OP_CNSS[4] THEN "+ss" ELSE "-ss")) ELSE "")) COLUMN-LABEL " Parent: Plan" FORMAT "X(15)"
            COLUMN-FGCOLOR 9 COLUMN-FONT 4 LABEL-FGCOLOR 9 LABEL-BGCOLOR 14 LABEL-FONT 4
      GRPKTG.Med_MaxAge[4] COLUMN-LABEL "Age" FORMAT ">>" COLUMN-FGCOLOR 4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 14 LABEL-FONT 4
      GRPKTG.Med_MaxNbr[3] COLUMN-LABEL "#Pr" FORMAT ">>" COLUMN-FGCOLOR 12
            LABEL-FGCOLOR 12 LABEL-BGCOLOR 14 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 64.2 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Insurance Category".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_OK AT ROW 1.24 COL 7.6 HELP
          "Return Selected Item(s)"
     B_NEW AT ROW 1.24 COL 1.8 HELP
          "Add a New User"
     B_Cancel AT ROW 1.24 COL 13
     B_Help AT ROW 1.24 COL 117.8 HELP
          "Help"
     LC_Group AT ROW 1.48 COL 26 COLON-ALIGNED
     HELP-BRW AT ROW 2.81 COL 1.6 HELP
          "Select Category and press Return"
     GRPKTG.Med_Cover AT ROW 3.71 COL 66.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "IN-Patient", "I":U,
"IN and OUT", "B":U,
"None", "N":U
          SIZE 16.2 BY 3.48 TOOLTIP "Medical Plan of Selected Category"
          FGCOLOR 1 FONT 4
     GRPKTG.BSI_Formula AT ROW 3.71 COL 94.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "F(Salary)", "S":U,
"F(Sal.+M/S)", "M":U,
"F(Categ)", "C":U,
"Individual", "I":U
          SIZE 16.4 BY 3.48 TOOLTIP "How Sum Insured is Computed"
          FGCOLOR 1 FONT 4
     GRPKTG.Bnf_Class[1] AT ROW 3.71 COL 129.2 COLON-ALIGNED
          LABEL "Life"
          VIEW-AS FILL-IN 
          SIZE 4.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GRPKTG.Bnf_Class[2] AT ROW 4.81 COL 129.2 COLON-ALIGNED
          LABEL "Accident"
          VIEW-AS FILL-IN 
          SIZE 4.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GRPKTG.Bnf_Class[3] AT ROW 5.91 COL 129.2 COLON-ALIGNED
          LABEL "Dread Disease"
          VIEW-AS FILL-IN 
          SIZE 4.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GRPKTG.Bnf_Class[4] AT ROW 7 COL 129.2 COLON-ALIGNED
          LABEL "LTD"
          VIEW-AS FILL-IN 
          SIZE 4.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GRPKTG.MTrfSerNo AT ROW 7.57 COL 79.2 COLON-ALIGNED
          LABEL "Medical Plan" FORMAT " >>>,>>>,>>9"
          VIEW-AS FILL-IN 
          SIZE 14.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GRPKTG.ForcePlan AT ROW 7.67 COL 100.8
          VIEW-AS TOGGLE-BOX
          SIZE 14.4 BY .86 TOOLTIP "Force Plan to Category Members?"
          FGCOLOR 4 FONT 4
     GRPKTG.Bnf_Class[5] AT ROW 8.1 COL 129.2 COLON-ALIGNED
          LABEL "LOL"
          VIEW-AS FILL-IN 
          SIZE 4.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_BSI AT ROW 8.76 COL 66.4 HELP
          "Basic Sum Insured Computation" NO-LABEL
     GRPKTG.Bnf_Class[7] AT ROW 9.19 COL 129.2 COLON-ALIGNED
          LABEL "Housing"
          VIEW-AS FILL-IN 
          SIZE 4.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GRPKTG.Bnf_Class[8] AT ROW 10.29 COL 129.2 COLON-ALIGNED
          LABEL "Motor"
          VIEW-AS FILL-IN 
          SIZE 4.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GRPKTG.Ktg_Desc AT ROW 12.48 COL 24.4 COLON-ALIGNED
          LABEL "Category Description" FORMAT " X(90)"
          VIEW-AS FILL-IN 
          SIZE 88.6 BY 1.05
          BGCOLOR 14 FGCOLOR 1 FONT 4
     "Class" VIEW-AS TEXT
          SIZE 7.6 BY .76 AT ROW 2.86 COL 128.2
          FGCOLOR 4 FONT 23
     "Sum Insured base" VIEW-AS TEXT
          SIZE 24 BY .76 AT ROW 2.86 COL 94.8
          FGCOLOR 4 FONT 23
     "Medical Plan" VIEW-AS TEXT
          SIZE 18 BY .76 AT ROW 2.86 COL 66.4
          FGCOLOR 4 FONT 23
     "Benefits" VIEW-AS TEXT
          SIZE 11.2 BY .76 AT ROW 2.14 COL 124.6
          FGCOLOR 4 FONT 23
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
         TITLE              = "Help on Group Insurance Category"
         HEIGHT             = 12.76
         WIDTH              = 136
         MAX-HEIGHT         = 17.95
         MAX-WIDTH          = 136
         VIRTUAL-HEIGHT     = 17.95
         VIRTUAL-WIDTH      = 136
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
/* BROWSE-TAB HELP-BRW LC_Group HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN GRPKTG.Bnf_Class[1] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GRPKTG.Bnf_Class[1]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN GRPKTG.Bnf_Class[2] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GRPKTG.Bnf_Class[2]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN GRPKTG.Bnf_Class[3] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GRPKTG.Bnf_Class[3]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN GRPKTG.Bnf_Class[4] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GRPKTG.Bnf_Class[4]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN GRPKTG.Bnf_Class[5] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GRPKTG.Bnf_Class[5]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN GRPKTG.Bnf_Class[7] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GRPKTG.Bnf_Class[7]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN GRPKTG.Bnf_Class[8] IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       GRPKTG.Bnf_Class[8]:HIDDEN IN FRAME HELP-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

ASSIGN 
       HELP-BRW:NUM-LOCKED-COLUMNS IN FRAME HELP-FRAME = 1.

/* SETTINGS FOR FILL-IN GRPKTG.Ktg_Desc IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
ASSIGN 
       LC_BSI:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Group IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GRPKTG.MTrfSerNo IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       GRPKTG.MTrfSerNo:HIDDEN IN FRAME HELP-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.GRPKTG"
     _Options          = "NO-LOCK"
     _Where[1]         = "GRPKTG.Grp_SerNo = P_SerNo"
     _FldNameList[1]   > ims.GRPKTG.Grp_Ktg
"GRPKTG.Grp_Ktg" "Ktegory" ? "character" ? 4 4 ? ? 4 no ?
     _FldNameList[2]   > ims.GRPKTG.Ktg_Desc
"GRPKTG.Ktg_Desc" "Category Description" "X(34)" "character" ? ? 4 ? ? 4 no ?
     _FldNameList[3]   > "_<CALC>"
"IF GRPKTG.Med_Cover = ""N"" THEN """" ELSE (GRPKTG.IP_Class[1] + (IF GRPKTG.IP_CNSS[1] THEN ""+ss"" ELSE ""-ss"") + (IF GRPKTG.Med_Cover = ""B"" THEN ("" -O/P"" +  (IF GRPKTG.OP_CNSS[1] THEN ""+ss"" ELSE ""-ss"")) ELSE """"))" " Self: Plan" "X(15)" ? ? 9 4 15 9 4 no ?
     _FldNameList[4]   > ims.GRPKTG.Med_MaxAge[1]
"GRPKTG.Med_MaxAge[1]" "Age" ">>" "integer" ? 4 ? 15 4 4 no ?
     _FldNameList[5]   > "_<CALC>"
"IF (GRPKTG.Med_Cover = ""N"" OR GRPKTG.Med_MaxNbr[1] = 0) THEN """" ELSE (GRPKTG.IP_Class[2] + (IF GRPKTG.IP_CNSS[2] THEN ""+ss"" ELSE ""-ss"") + (IF GRPKTG.Med_Cover = ""B"" THEN ("" -O/P"" +  (IF GRPKTG.OP_CNSS[2] THEN ""+ss"" ELSE ""-ss"")) ELSE """"))" " Spouse: Plan" "X(15)" ? ? 9 4 14 9 4 no ?
     _FldNameList[6]   > ims.GRPKTG.Med_MaxAge[2]
"GRPKTG.Med_MaxAge[2]" "Age" ">>" "integer" ? 4 ? 14 4 4 no ?
     _FldNameList[7]   > ims.GRPKTG.Med_MaxNbr[1]
"GRPKTG.Med_MaxNbr[1]" "#Sp" ">>" "integer" ? 12 ? 14 12 4 no ?
     _FldNameList[8]   > "_<CALC>"
"IF (GRPKTG.Med_Cover = ""N"" OR GRPKTG.Med_MaxNbr[2] = 0) THEN """" ELSE (GRPKTG.IP_Class[3] + (IF GRPKTG.IP_CNSS[3] THEN ""+ss"" ELSE ""-ss"") + (IF GRPKTG.Med_Cover = ""B"" THEN ("" -O/P"" +  (IF GRPKTG.OP_CNSS[3] THEN ""+ss"" ELSE ""-ss"")) ELSE """"))" " Child: Plan" "X(15)" ? ? 9 4 15 9 4 no ?
     _FldNameList[9]   > ims.GRPKTG.Med_MaxAge[3]
"GRPKTG.Med_MaxAge[3]" "Age" ">>" "integer" ? 4 ? 15 4 4 no ?
     _FldNameList[10]   > ims.GRPKTG.Med_MaxNbr[2]
"GRPKTG.Med_MaxNbr[2]" "#Ch" ">>" "integer" ? 12 ? 15 12 4 no ?
     _FldNameList[11]   > "_<CALC>"
"IF (GRPKTG.Med_Cover = ""N"" OR GRPKTG.Med_MaxNbr[3] = 0) THEN """" ELSE (GRPKTG.IP_Class[4] + (IF GRPKTG.IP_CNSS[4] THEN ""+ss"" ELSE ""-ss"") + (IF GRPKTG.Med_Cover = ""B"" THEN ("" -O/P"" +  (IF GRPKTG.OP_CNSS[4] THEN ""+ss"" ELSE ""-ss"")) ELSE """"))" " Parent: Plan" "X(15)" ? ? 9 4 14 9 4 no ?
     _FldNameList[12]   > ims.GRPKTG.Med_MaxAge[4]
"GRPKTG.Med_MaxAge[4]" "Age" ">>" "integer" ? 4 ? 14 4 4 no ?
     _FldNameList[13]   > ims.GRPKTG.Med_MaxNbr[3]
"GRPKTG.Med_MaxNbr[3]" "#Pr" ">>" "integer" ? 12 ? 14 12 4 no ?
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


&Scoped-define SELF-NAME GRPKTG.BSI_Formula
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPKTG.BSI_Formula HELP-WIN
ON VALUE-CHANGED OF GRPKTG.BSI_Formula IN FRAME HELP-FRAME /* BSI Formula */
DO:
  {incl\NoChgRB.i}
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


&Scoped-define SELF-NAME GRPKTG.ForcePlan
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPKTG.ForcePlan HELP-WIN
ON VALUE-CHANGED OF GRPKTG.ForcePlan IN FRAME HELP-FRAME /* Force Plan */
DO:
  {incl\NoChgTB.i}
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
  IF AVAILABLE GRPKTG THEN DO:
      RUN BSI-CALCULATION.
      ASSIGN GRPKTG.Bnf_Class[1]:VISIBLE = (GRPKTG.Bnf_Class[1] <> "")
             GRPKTG.Bnf_Class[2]:VISIBLE = (GRPKTG.Bnf_Class[2] <> "")
             GRPKTG.Bnf_Class[3]:VISIBLE = (GRPKTG.Bnf_Class[3] <> "")
             GRPKTG.Bnf_Class[4]:VISIBLE = (GRPKTG.Bnf_Class[4] <> "")
             GRPKTG.Bnf_Class[5]:VISIBLE = (GRPKTG.Bnf_Class[5] <> "")
             GRPKTG.Bnf_Class[7]:VISIBLE = (GRPKTG.Bnf_Class[7] <> "")
             GRPKTG.Bnf_Class[8]:VISIBLE = (GRPKTG.Bnf_Class[8] <> "")
             GRPKTG.MTrfSerNo:VISIBLE    = (GRPKTG.Med_Cover <> "N").
      DISPLAY LC_BSI
              GRPKTG.Ktg_Desc
              GRPKTG.Bnf_Class[1]   WHEN (GRPKTG.Bnf_Class[1] <> "")
              GRPKTG.Bnf_Class[2]   WHEN (GRPKTG.Bnf_Class[2] <> "")
              GRPKTG.Bnf_Class[3]   WHEN (GRPKTG.Bnf_Class[3] <> "")
              GRPKTG.Bnf_Class[4]   WHEN (GRPKTG.Bnf_Class[4] <> "")
              GRPKTG.Bnf_Class[5]   WHEN (GRPKTG.Bnf_Class[5] <> "")
              GRPKTG.Bnf_Class[7]   WHEN (GRPKTG.Bnf_Class[7] <> "")
              GRPKTG.Bnf_Class[8]   WHEN (GRPKTG.Bnf_Class[8] <> "")
              GRPKTG.MTrfSerNo      WHEN (GRPKTG.Med_Cover <> "N")
              GRPKTG.Med_Cover
              GRPKTG.ForcePlan
              GRPKTG.BSI_Formula
         WITH FRAME HELP-FRAME.
  END.
  ELSE DO WITH FRAME HELP-FRAME:
      ASSIGN LC_BSI = "No Categories are Defined!".
      HIDE GRPKTG.Med_Cover GRPKTG.BSI_Formula GRPKTG.Ktg_Desc
           GRPKTG.Bnf_Class[1] GRPKTG.Bnf_Class[2] GRPKTG.Bnf_Class[3] 
           GRPKTG.Bnf_Class[4] GRPKTG.Bnf_Class[5] GRPKTG.ForcePlan
           GRPKTG.Bnf_Class[7] GRPKTG.Bnf_Class[8] GRPKTG.MTrfSerNo.
      DISPLAY LC_BSI.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GRPKTG.Med_Cover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPKTG.Med_Cover HELP-WIN
ON VALUE-CHANGED OF GRPKTG.Med_Cover IN FRAME HELP-FRAME /* Medical */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
FIND GROUPS WHERE GROUPS.Grp_SerNo = P_SerNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GROUPS THEN RETURN "ERROR".
FIND PERSONS OF GROUPS NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LC_Group = PERSONS.FirstName.
RUN lib\GetCYDes.p (GROUPS.Cur_Code, no, OUTPUT LC_WORK).
IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_Cur1 = ENTRY(2, LC_Work).

{help\DFHMainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BSI-Calculation HELP-WIN 
PROCEDURE BSI-Calculation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_CRLF AS CHAR NO-UNDO.
DO WITH FRAME HELP-FRAME:
  ASSIGN LC_BSI = ""
         LC_CRLF = CHR(13) + CHR(10).
  CASE GRPKTG.BSI_Formula:
       WHEN "S" THEN
           LC_BSI = "BSI = " + STRING(GRPKTG.Max_Multiple, ">>9") + " x Annual Salary".
       WHEN "M" THEN
           LC_BSI = "BSI = Annual Salary  x" + LC_CRLF +
                    "   Max(" + STRING(GRPKTG.Max_Multiple, ">>9") + ", (" +
                                STRING(GRPKTG.Multiple_Sal[1], ">>9")                +   " + " + 
                    (IF GRPKTG.Multiple_Sal[2] > 0
                        THEN ("(#Spouses x "  + STRING(GRPKTG.Multiple_Sal[2], ">>9")  + " ) + " + LC_CRLF)
                        ELSE ("" + LC_CRLF)) +
                    (IF GRPKTG.Multiple_Sal[3] > 0
                        THEN ("                   (#Children  x " + STRING(GRPKTG.Multiple_Sal[3], ">>9")  + " ) ) ")
                        ELSE " )" ) +
                    " )".
       WHEN "C" THEN
           LC_BSI = "BSI = " + TRIM(STRING(GRPKTG.Min_BSI, ">>>,>>>,>>>,>>9")) + 
                                   " " + LC_Cur1.
       WHEN "I" THEN
           LC_BSI = "BSI is individually defined by Insured".
  END.
  IF GRPKTG.BSI_Formula <> "C" AND
     (GRPKTG.Min_BSI > 0 OR GRPKTG.Max_BSI > 0) THEN DO:
     LC_BSI = LC_BSI + LC_CRLF + " with a ".
     IF GRPKTG.Min_BSI > 0 
        THEN LC_BSI = LC_BSI + "Minimum of " + TRIM(STRING(GRPKTG.Min_BSI, ">>>,>>>,>>>,>>9")) +
                                               "  " + LC_Cur1 +
                      (IF GRPKTG.Max_BSI > 0 THEN (LC_CRLF + "  and a ") ELSE "").
     IF GRPKTG.Max_BSI > 0 
        THEN LC_BSI = LC_BSI + "Maximum of " + TRIM(STRING(GRPKTG.Max_BSI, ">>>,>>>,>>>,>>9")) +
                                               "  " + LC_Cur1.
  END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY LC_Group LC_BSI 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE GRPKTG THEN 
    DISPLAY GRPKTG.Med_Cover GRPKTG.BSI_Formula GRPKTG.ForcePlan GRPKTG.Ktg_Desc 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_OK B_NEW B_Cancel B_Help HELP-BRW GRPKTG.Med_Cover 
         GRPKTG.BSI_Formula GRPKTG.ForcePlan LC_BSI 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


