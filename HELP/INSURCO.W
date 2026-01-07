&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\InsurCo.w
  Description:  Help on Insurance Co. by Persons Name (Single Selection)
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/
/*
CREATE WIDGET-POOL.
*/
/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    PERSONS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    root\persons.w
&SCOPED-DEFINE MAIN-TABLE       PERSONS
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(PERSONS.PIN,">>>>>>>9"))
&SCOPED-DEFINE MAIN-DESC        {incl\FullName.i}
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE PERSONS.Word_Index CONTAINS lc_LookFor
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.           /* DNC */
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.           /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */
DEF VAR P_DEFAULT   AS CHAR INIT "I"   NO-UNDO.
DEF VAR LC_LookFor  AS CHAR INIT "$I"  NO-UNDO.
DEF VAR LC_String   AS CHAR            NO-UNDO.
DEF VAR LC_Criteria AS CHAR INIT "$I"  NO-UNDO.

DEF VAR LC_Type         AS CHAR INIT "I"   NO-UNDO.
DEF VAR LL_Agent        AS LOG  INIT no    NO-UNDO.
DEF VAR LL_BlackListed  AS LOG  INIT no    NO-UNDO.
DEF VAR LL_Doctor       AS LOG  INIT no    NO-UNDO.
DEF VAR LC_Family       AS CHAR            NO-UNDO.
DEF VAR LC_Father       AS CHAR            NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME FACULT-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FACULT CLOFBUS PERSONS

/* Definitions for BROWSE FACULT-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-FACULT-BRW FACULT.Class_Code ~
CLOFBUS.Class_Desc FACULT.Max_Cession FACULT.Max_SAR FACULT.Min_Premium ~
FACULT.ComRate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-FACULT-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-FACULT-BRW
&Scoped-define OPEN-QUERY-FACULT-BRW OPEN QUERY FACULT-BRW FOR EACH FACULT ~
      WHERE FACULT.PIN = PERSONS.PIN NO-LOCK, ~
      EACH CLOFBUS OF FACULT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FACULT-BRW FACULT CLOFBUS
&Scoped-define FIRST-TABLE-IN-QUERY-FACULT-BRW FACULT


/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
(PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) ~
PERSONS.PIN 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH PERSONS ~
      WHERE PERSONS.Word_index CONTAINS lc_LookFor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW PERSONS


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_FirstName ~
HELP-BRW BN-Finish LL_Accept LL_Cede FACULT-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LC_FirstName LL_Accept LL_Cede 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header 
&Scoped-define List-2 LC_FirstName 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN-Finish 
     LABEL "&Search":L 
     SIZE 24.8 BY 1.14 TOOLTIP "Start Searching"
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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Insurance Co."
     BGCOLOR 8 .

DEFINE VARIABLE LC_FirstName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Search &for" 
     VIEW-AS FILL-IN 
     SIZE 86.2 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL " Insurance Companies" 
     VIEW-AS FILL-IN 
     SIZE 31.6 BY 1.24
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Accept AS LOGICAL INITIAL no 
     LABEL "Accept Business":L 
     VIEW-AS TOGGLE-BOX
     SIZE 26 BY 1
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Cede AS LOGICAL INITIAL no 
     LABEL "Cede Business":L 
     VIEW-AS TOGGLE-BOX
     SIZE 25.2 BY 1
     FGCOLOR 4 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY FACULT-BRW FOR 
      FACULT, 
      CLOFBUS SCROLLING.

DEFINE QUERY HELP-BRW FOR 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE FACULT-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FACULT-BRW HELP-WIN _STRUCTURED
  QUERY FACULT-BRW NO-LOCK DISPLAY
      FACULT.Class_Code COLUMN-FGCOLOR 4
      CLOFBUS.Class_Desc COLUMN-FONT 4
      FACULT.Max_Cession COLUMN-LABEL "Max. Cession" FORMAT ">>>,>>>,>>>,>>>"
            COLUMN-FONT 4
      FACULT.Max_SAR COLUMN-LABEL "Max% SAR" FORMAT ">>>" COLUMN-FONT 4
      FACULT.Min_Premium COLUMN-LABEL "Min.Prem." FORMAT ">>>,>>>,>>>"
            COLUMN-FONT 4
      FACULT.ComRate COLUMN-LABEL "Com%" FORMAT ">9.99" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 100.2 BY 5.29
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Defined Facultative Strategies with Selected Co.".

DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      (PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) COLUMN-LABEL "Insurance Company" FORMAT "x(60)"
            COLUMN-FONT 4
      PERSONS.PIN FORMAT ">>>>>>>9" COLUMN-FGCOLOR 4 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 74 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Insurance Co.".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.24 COL 2.2 HELP
          "Add a New User"
     B_OK AT ROW 1.24 COL 7.8 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.24 COL 13.4
     LC_Header AT ROW 1.24 COL 36.8 COLON-ALIGNED NO-LABEL
     B_Help AT ROW 1.24 COL 96.2 HELP
          "Help"
     LC_FirstName AT ROW 2.67 COL 3 HELP
          "Enter First Name token(s) to search for" DEBLANK  AUTO-RETURN 
     HELP-BRW AT ROW 3.86 COL 1.6
     BN-Finish AT ROW 3.86 COL 77 HELP
          "Start Searching"
     LL_Accept AT ROW 5.38 COL 76.8
     LL_Cede AT ROW 6.48 COL 76.8
     FACULT-BRW AT ROW 15.33 COL 1.6
     "Amounts in USD" VIEW-AS TEXT
          SIZE 19.4 BY .71 AT ROW 14.57 COL 82.4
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
         TITLE              = "Help on Insurance Companies by Name"
         HEIGHT             = 20.62
         WIDTH              = 102.4
         MAX-HEIGHT         = 22.62
         MAX-WIDTH          = 124
         VIRTUAL-HEIGHT     = 22.62
         VIRTUAL-WIDTH      = 124
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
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
/* BROWSE-TAB HELP-BRW LC_FirstName HELP-FRAME */
/* BROWSE-TAB FACULT-BRW LL_Cede HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR FILL-IN LC_FirstName IN FRAME HELP-FRAME
   ALIGN-L 2                                                            */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FACULT-BRW
/* Query rebuild information for BROWSE FACULT-BRW
     _TblList          = "ims.FACULT,ims.CLOFBUS OF ims.FACULT"
     _Options          = "NO-LOCK"
     _Where[1]         = "FACULT.PIN = PERSONS.PIN"
     _FldNameList[1]   > ims.FACULT.Class_Code
"FACULT.Class_Code" ? ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.CLOFBUS.Class_Desc
"CLOFBUS.Class_Desc" ? ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.FACULT.Max_Cession
"FACULT.Max_Cession" "Max. Cession" ">>>,>>>,>>>,>>>" "decimal" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.FACULT.Max_SAR
"FACULT.Max_SAR" "Max% SAR" ">>>" "integer" ? ? 4 ? ? ? no ?
     _FldNameList[5]   > ims.FACULT.Min_Premium
"FACULT.Min_Premium" "Min.Prem." ">>>,>>>,>>>" "decimal" ? ? 4 ? ? ? no ?
     _FldNameList[6]   > ims.FACULT.ComRate
"FACULT.ComRate" "Com%" ">9.99" "decimal" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE FACULT-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.PERSONS"
     _Options          = "NO-LOCK"
     _Where[1]         = "PERSONS.Word_index CONTAINS lc_LookFor"
     _FldNameList[1]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" "" + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + PERSONS.Maiden + "")""))" "Insurance Company" "x(60)" ? ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.PERSONS.PIN
"PERSONS.PIN" ? ">>>>>>>9" "integer" ? 4 4 ? ? ? no ?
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


&Scoped-define SELF-NAME BN-Finish
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-Finish HELP-WIN
ON CHOOSE OF BN-Finish IN FRAME HELP-FRAME /* Search */
DO:
  DEF VAR LC_First      AS CHAR NO-UNDO.
  DEF VAR LC_Tokens     AS CHAR NO-UNDO.
  DEF VAR LC_Descr      AS CHAR NO-UNDO.
  DEF VAR i             AS INT  NO-UNDO.
  
  Assign LC_FirstName.

  RUN Set_Tokens.
  Assign LC_LookFor = LC_String.

  Assign LC_Descr  = REPLACE(LC_LookFor, "&", " AND ")
         LC_Descr  = REPLACE(LC_Descr , "^", " OR ").
  IF INDEX("PMF", LC_Type) > 0 THEN
     Assign LC_Descr  = REPLACE(LC_Descr , "%1", " 1st Name= ")
            LC_Descr  = REPLACE(LC_Descr , "%2_", " ?")
            LC_Descr  = REPLACE(LC_Descr , "%2", " Father= ")
            LC_Descr  = REPLACE(LC_Descr , "%3", " Family= ")
            LC_Descr  = REPLACE(LC_Descr , "%Y_", " ?")
            LC_Descr  = REPLACE(LC_Descr , "%Y", " Year(Birth)= ")
            LC_Descr  = REPLACE(LC_Descr , "%M_", " ?")
            LC_Descr  = REPLACE(LC_Descr , "%M", " Month(Birth)= ")
            LC_Descr  = REPLACE(LC_Descr , "%D_", " ?")
            LC_Descr  = REPLACE(LC_Descr , "%D", " Day(Birth)= ").
  ELSE
     Assign LC_Descr  = REPLACE(LC_Descr , "%1", " Name= ").

  Assign LC_Descr  = REPLACE(LC_Descr , "#A", " (is an Agent)")
         LC_Descr  = REPLACE(LC_Descr , "#D", " (is a Doctor)")
         LC_Descr  = REPLACE(LC_Descr , "#B", " (is Black Listed)")
         LC_Descr  = REPLACE(LC_Descr , "$O #H", " (is a Hospital)")
         LC_Descr  = REPLACE(LC_Descr , "$M", " (Male)")
         LC_Descr  = REPLACE(LC_Descr , "$F", " (Female)")
         LC_Descr  = REPLACE(LC_Descr , "$J", " (Joint Entity)")
         LC_Descr  = REPLACE(LC_Descr , "$B", " (Bank)")
         LC_Descr  = REPLACE(LC_Descr , "$I", " (Insurance)")
         LC_Descr  = REPLACE(LC_Descr , "$G", " (Holding)")
         LC_Descr  = REPLACE(LC_Descr , "$O", " (Other Co.)")
         LC_Descr  = REPLACE(LC_Descr , "%I", " ID Card= ").
         /*
         LC_Editor_String:SCREEN-VALUE = "Searching for: " + LC_Descr +
            (IF GL_DEVELOP THEN chr(13) + chr(10) + lc_LookFor ELSE ""). */

   CLOSE QUERY HELP-BRW.
   /* MESSAGE "Waiting...".  */
   OPEN  QUERY HELP-BRW FOR EACH PERSONS
               WHERE PERSONS.Word_Index CONTAINS LC_LookFor NO-LOCK.
   IF AVAILABLE PERSONS THEN DO:
      GET FIRST HELP-BRW.
      REPOSITION HELP-BRW TO RECID RECID(PERSONS).
      APPLY "VALUE-CHANGED" TO HELP-BRW.
      APPLY "ENTRY" TO HELP-BRW.
   END.
   ELSE
      APPLY "ENTRY" TO LC_FirstName.
   RETURN NO-APPLY.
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
   ASSIGN LL_Accept  = no
          LL_Cede    = no.
   IF AVAILABLE PERSONS THEN DO:
      FIND INSURCO WHERE INSURCO.PIN = PERSONS.PIN NO-LOCK NO-ERROR.
      IF AVAILABLE INSURCO THEN DO:
         ASSIGN LL_Accept  = INSURCO.Accept 
                LL_Cede    = INSURCO.Cede.
      END.
      OPEN QUERY FACULT-BRW
             FOR EACH FACULT WHERE FACULT.PIN = PERSONS.PIN NO-LOCK,
                 EACH CLOFBUS OF FACULT NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY FACULT-BRW
           FOR EACH FACULT WHERE FACULT.PIN = ? NO-LOCK,
               EACH CLOFBUS OF FACULT NO-LOCK.
   END.
   DISPLAY LL_Accept
           LL_Cede
      WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_FirstName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON END-ERROR OF LC_FirstName IN FRAME HELP-FRAME /* Search for */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON LEAVE OF LC_FirstName IN FRAME HELP-FRAME /* Search for */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON RETURN OF LC_FirstName IN FRAME HELP-FRAME /* Search for */
DO:
   ASSIGN {&SELF-NAME}.
   APPLY "CHOOSE" TO BN-Finish.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Accept
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Accept HELP-WIN
ON VALUE-CHANGED OF LL_Accept IN FRAME HELP-FRAME /* Accept Business */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Cede
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Cede HELP-WIN
ON VALUE-CHANGED OF LL_Cede IN FRAME HELP-FRAME /* Cede Business */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FACULT-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
Assign HELP-WIN:STATUS-AREA-FONT   = 4
       HELP-BRW:NUM-LOCKED-COLUMNS = 1.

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
  DISPLAY LC_Header LC_FirstName LL_Accept LL_Cede 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_FirstName HELP-BRW BN-Finish LL_Accept 
         LL_Cede FACULT-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Tokens HELP-WIN 
PROCEDURE Set_Tokens :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DEF VAR LC_Tokens AS CHAR NO-UNDO.
DEF VAR LC_First  AS CHAR NO-UNDO.
DEF VAR i         AS INT  NO-UNDO.

DO WITH FRAME HELP-FRAME:
  LC_String = "".

  IF INDEX("PMF", LC_Type) > 0 THEN DO:
     IF TRIM(LC_Family) <> "" THEN DO:
        Assign LC_First = LC_Family
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " and ",  " " )
               LC_First = REPLACE(LC_First, "*", "* ")
               LC_First = REPLACE(LC_First, "!",  "^" )
               LC_First = REPLACE(LC_First, "|",  "^" )
               LC_First = REPLACE(LC_First, "^", " ^ ").
        RUN lib\AdjSTokn.p (LC_First, INPUT-OUTPUT LC_Tokens).
        ASSIGN LC_String = LC_String + " (".
        DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
           IF ENTRY(i, LC_Tokens, " ") = "^" 
              THEN LC_String = LC_String + " ^ ".
              ELSE LC_String = LC_String + " %3" + ENTRY(i, LC_Tokens, " ").
        END.
        ASSIGN LC_String = LC_String + ")".
     END.
     
     IF TRIM(LC_FirstName) <> "" THEN DO:
        Assign LC_First = LC_FirstName
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " and ",  " " )
               LC_First = REPLACE(LC_First, "*", "* ")
               LC_First = REPLACE(LC_First, "!",  "^" )
               LC_First = REPLACE(LC_First, "|",  "^" )
               LC_First = REPLACE(LC_First, "^", " ^ ").
        RUN lib\AdjSTokn.p (LC_First, INPUT-OUTPUT LC_Tokens).
        ASSIGN LC_String = LC_String + " (".
        DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
           IF ENTRY(i, LC_Tokens, " ") = "^" 
              THEN LC_String = LC_String + " ^ ".
              ELSE LC_String = LC_String + " %1" + ENTRY(i, LC_Tokens, " ").
        END.
        ASSIGN LC_String = LC_String + ")".

        IF TRIM(LC_Father) <> "" THEN DO:
           Assign LC_First = LC_Father
                  LC_First = REPLACE(LC_First, " or ",  "^" )
                  LC_First = REPLACE(LC_First, " and ",  " " )
                  LC_First = REPLACE(LC_First, "*", "* ")
                  LC_First = REPLACE(LC_First, "!",  "^" )
                  LC_First = REPLACE(LC_First, "|",  "^" )
                  LC_First = REPLACE(LC_First, "^", " ^ ").
           RUN lib\AdjSTokn.p (LC_First, INPUT-OUTPUT LC_Tokens).
           ASSIGN LC_String = LC_String + " (".
           DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
              IF ENTRY(i, LC_Tokens, " ") = "^" 
                 THEN LC_String = LC_String + " ^ ".
                 ELSE LC_String = LC_String + " %2" + ENTRY(i, LC_Tokens, " ").
           END.
           ASSIGN LC_String = LC_String + "^%2_)".
        END.
     END.
  END.
  ELSE DO:
     IF TRIM(LC_FirstName) <> "" THEN DO:
        Assign LC_First = LC_FirstName
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " and ",  " " )
               LC_First = REPLACE(LC_First, "*", "* ")
               LC_First = REPLACE(LC_First, "!",  "^" )
               LC_First = REPLACE(LC_First, "|",  "^" )
               LC_First = REPLACE(LC_First, "^", " ^ ").
        RUN lib\AdjSTokn.p (LC_First, INPUT-OUTPUT LC_Tokens).
        ASSIGN LC_String = LC_String + " (".
        DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
           IF ENTRY(i, LC_Tokens, " ") = "^" 
              THEN LC_String = LC_String + " ^ ".
              ELSE LC_String = LC_String + " %1" + ENTRY(i, LC_Tokens, " ").
        END.
        ASSIGN LC_String = LC_String + ")".
     END.
  END.

  IF LL_Agent       THEN LC_String = LC_String + " (#A)".
  IF LL_BlackListed THEN LC_String = LC_String + " (#B)".
  IF LL_Doctor      THEN LC_String = LC_String + " (#D)".  
  LC_String = LC_STRING + " " + LC_Criteria.
  RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


