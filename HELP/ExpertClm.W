&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Agents.w
  Description:  Help on Agents by Persons Name (Single Selection)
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
&SCOPED-DEFINE MAIN-TABLE       expert
&SCOPED-DEFINE MAIN-KEY         Trim(STRING(expert.PIN,">>>>>>>9")) 
&SCOPED-DEFINE MAIN-DESC        {incl\FullName.i}
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE EXPERT.Br_Code = P_Branch no-lock, EACH persons OF expert WHERE PERSONS.Word_Index CONTAINS lc_LookFor 
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False
&SCOPED-DEFINE BEFORE-WAIT      SetFrame

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.           /* DNC */
    DEF VAR P_Branch  AS CHAR INIT "T"   NO-UNDO.     
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.           /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW          AS LOG  NO-UNDO.    /* DNC */
    DEF INPUT  PARAMETER P_Branch       AS CHAR NO-UNDO.    /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF



/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */
/*DEF VAR P_DEFAULT   AS CHAR INIT "L,P" NO-UNDO.*/
DEF VAR P_DEFAULT   AS CHAR INIT "P,A" NO-UNDO.
DEF VAR LC_LookFor  AS CHAR INIT ""    NO-UNDO.
DEF VAR LC_String   AS CHAR no-undo.
DEF VAR LC_Criteria AS CHAR no-undo.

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
&Scoped-define INTERNAL-TABLES ims.EXPERT ims.PERSONS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
(PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) ~
ims.EXPERT.PIN ~
(IF (EXPERT.StatusCode =  "S" ) THEN ("Stopped") ELSE ("Active")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH ims.EXPERT ~
      WHERE EXPERT.Br_Code = P_Branch NO-LOCK, ~
      EACH ims.PERSONS OF ims.EXPERT ~
      WHERE PERSONS.Word_index contains LC_LookFor NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH ims.EXPERT ~
      WHERE EXPERT.Br_Code = P_Branch NO-LOCK, ~
      EACH ims.PERSONS OF ims.EXPERT ~
      WHERE PERSONS.Word_index contains LC_LookFor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW ims.EXPERT ims.PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW ims.EXPERT
&Scoped-define SECOND-TABLE-IN-QUERY-HELP-BRW ims.PERSONS


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS HELP-BRW LC_FirstName LL_BlackListed ~
BN-Finish LC_Type B_NEW B_OK B_Cancel B_Help LL_Agent LL_Status ~
lc_Editor_String 
&Scoped-Define DISPLAYED-FIELDS ims.EXPERT.StatusDate 
&Scoped-define DISPLAYED-TABLES ims.EXPERT
&Scoped-define FIRST-DISPLAYED-TABLE ims.EXPERT
&Scoped-Define DISPLAYED-OBJECTS LC_FirstName LC_Father LC_Family LL_Doctor ~
LL_BlackListed LC_Type LL_Agent LL_Status lc_Editor_String LC_BrCode 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LL_Status LC_BrCode 
&Scoped-define List-2 LC_FirstName 
&Scoped-define List-6 ims.EXPERT.StatusDate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN-Finish 
     LABEL "&Search":L 
     SIZE 18.4 BY 1.24 TOOLTIP "Start Searching".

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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Agent"
     BGCOLOR 8 .

DEFINE VARIABLE lc_Editor_String AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 59.2 BY 2.67 TOOLTIP "Search Criteria"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_BrCode AS CHARACTER FORMAT "X(8)" 
     LABEL "Branch" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LC_Family AS CHARACTER FORMAT "x(256)":U 
     LABEL "Family" 
     VIEW-AS FILL-IN 
     SIZE 56 BY 1.05
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_Father AS CHARACTER FORMAT "x(80)":U 
     LABEL "Father" 
     VIEW-AS FILL-IN 
     SIZE 56 BY 1.05
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_FirstName AS CHARACTER FORMAT "x(256)":U 
     LABEL "1st Name" 
     VIEW-AS FILL-IN 
     SIZE 64.6 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "PERSON", "P",
"- Male", "M",
"- Female", "F",
"JOINT", "J",
"INSTITUTE", "C",
"- Bank", "B",
"- Insurance", "I",
"- Hospital", "H",
"- Holding", "G",
"- Other Co.", "O"
     SIZE 15.8 BY 10.1 TOOLTIP "Select Agent Entity type"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 11.52.

DEFINE VARIABLE LL_Agent AS LOGICAL INITIAL no 
     LABEL "Agents":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .95
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_BlackListed AS LOGICAL INITIAL no 
     LABEL "Black Listed":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Doctor AS LOGICAL INITIAL no 
     LABEL "Doctor":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.4 BY 1.05
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Status AS LOGICAL INITIAL no 
     LABEL "Stopped":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY 1.05 TOOLTIP "Active if Agent is Stopped"
     FGCOLOR 4 FONT 23.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      ims.EXPERT, 
      ims.PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      (PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) COLUMN-LABEL "Full Name" FORMAT "x(60)":U
            WIDTH 56 COLUMN-FONT 4
      ims.EXPERT.PIN FORMAT ">>>>>>>9":U
      (IF (EXPERT.StatusCode =  "S" ) THEN ("Stopped") ELSE ("Active")) COLUMN-LABEL "Status" FORMAT "X(9)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 80 BY 12.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     HELP-BRW AT ROW 4.81 COL 1.6 HELP
          "Select Expert and press [ Enter ]"
     LC_FirstName AT ROW 1.38 COL 28.6 COLON-ALIGNED HELP
          "Enter First Name token(s) to search for" DEBLANK  AUTO-RETURN 
     LC_Father AT ROW 2.48 COL 28.6 COLON-ALIGNED HELP
          "Enter Father name token(s)" DEBLANK  AUTO-RETURN 
     LC_Family AT ROW 3.57 COL 28.6 COLON-ALIGNED HELP
          "Enter Family Name Token(s)" DEBLANK  AUTO-RETURN 
     LL_Doctor AT ROW 2.48 COL 87.8 HELP
          "Check this BOX if you are Searching for a Doctor/Physician"
     LL_BlackListed AT ROW 3.57 COL 87.8 HELP
          "Check this BOX to Search in the BLACK LIST"
     BN-Finish AT ROW 4.81 COL 82.8 HELP
          "Start Searching"
     LC_Type AT ROW 7.48 COL 84.4 HELP
          "Select Entity Type you are searching for" NO-LABEL
     B_NEW AT ROW 1.24 COL 2.2 HELP
          "Add a New User"
     B_OK AT ROW 1.24 COL 7.8 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.24 COL 13.4
     B_Help AT ROW 1.24 COL 96 HELP
          "Help"
     LL_Agent AT ROW 3.57 COL 5.4 HELP
          "Check this BOX if you are Searching for an Agent"
     LL_Status AT ROW 18.14 COL 25.4 HELP
          "You cannot change this setting from here"
     lc_Editor_String AT ROW 17.95 COL 43.4 HELP
          "This is what was searched for..." NO-LABEL
     LC_BrCode AT ROW 18.14 COL 14 COLON-ALIGNED
     ims.EXPERT.StatusDate AT ROW 19.33 COL 14 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     RECT-7 AT ROW 6.24 COL 82.8
     " Alpha Search" VIEW-AS TEXT
          SIZE 19.6 BY .95 AT ROW 2.62 COL 1.6
          FGCOLOR 1 FONT 23
     "Entity" VIEW-AS TEXT
          SIZE 9 BY .95 AT ROW 6.38 COL 87.6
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
         TITLE              = "Help on Experts by Name"
         HEIGHT             = 19.91
         WIDTH              = 103
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit Custom                                                   */
/* BROWSE-TAB HELP-BRW 1 HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR FILL-IN LC_BrCode IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       lc_Editor_String:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Family IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Father IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FirstName IN FRAME HELP-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Doctor IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Status IN FRAME HELP-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN ims.EXPERT.StatusDate IN FRAME HELP-FRAME
   NO-ENABLE 6                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.EXPERT,ims.PERSONS OF ims.EXPERT"
     _Options          = "NO-LOCK"
     _Where[1]         = "EXPERT.Br_Code = P_Branch"
     _Where[2]         = "PERSONS.Word_index contains LC_LookFor"
     _FldNameList[1]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" "" + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + PERSONS.Maiden + "")""))" "Full Name" "x(60)" ? ? ? 4 ? ? ? no ? no no "56" yes no no "U" "" ""
     _FldNameList[2]   = ims.EXPERT.PIN
     _FldNameList[3]   > "_<CALC>"
"(IF (EXPERT.StatusCode =  ""S"" ) THEN (""Stopped"") ELSE (""Active""))" "Status" "X(9)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME HELP-FRAME
/* Query rebuild information for FRAME HELP-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME HELP-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
   APPLY "CHOOSE" TO B_Cancel.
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
  
  ASSIGN LC_Type:SCREEN-VALUE = LC_Type 
         LC_FirstName
         LL_Agent
         LL_BlackListed.
  IF (LC_FirstName = "" OR length(LC_FirstName) < 3) AND (LC_Family = ""  OR length(LC_Family) < 3) THEN DO:
      MESSAGE "Please enter the First Name or the Family Name with at least 3 characters!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  
  IF LC_Father:SENSITIVE THEN DO:
     Assign LC_Father
            LC_Family
            LL_Doctor.
  END.
  ELSE Assign LL_Doctor = no.
  IF LC_Type = "#" THEN DO:           /* ID Card# */
     Assign LC_First = LC_FirstName
            LC_First = REPLACE(LC_First, " or ",  "^" )
            LC_First = REPLACE(LC_First, " and ",  " " )
            LC_First = REPLACE(LC_First, "*", "* ")
            LC_First = REPLACE(LC_First, "!",  "^" )
            LC_First = REPLACE(LC_First, "|",  "^" )
            LC_First = REPLACE(LC_First, "^", " ^ ").
     RUN lib\AdjIDCrd.p (LC_First, INPUT-OUTPUT LC_Tokens).        
     ASSIGN LC_String = " (".
     DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
        IF ENTRY(i, LC_Tokens, " ") = "^" 
           THEN LC_String = LC_String + " ^ ".
           ELSE LC_String = LC_String + " %I" + ENTRY(i, LC_Tokens, " ").
     END.
     ASSIGN LC_LookFor = "($M^$F) " + LC_String + ")".
  END.
  ELSE DO:
     RUN Set_Tokens.
     Assign LC_LookFor = LC_String.
  END.

  Assign LC_Descr  = REPLACE(LC_LookFor, "&", " and ")
         LC_Descr  = REPLACE(LC_Descr , "^", " or ").
  IF INDEX("PMF", LC_Type) > 0 THEN
     Assign LC_Descr  = REPLACE(LC_Descr , "%1", "FirstName= ")
            LC_Descr  = REPLACE(LC_Descr , "%2_", " ?")
            LC_Descr  = REPLACE(LC_Descr , "%2", "Father= ")
            LC_Descr  = REPLACE(LC_Descr , "%3", "Family= ")
            LC_Descr  = REPLACE(LC_Descr , "%Y_", " ?")
            LC_Descr  = REPLACE(LC_Descr , "%Y", " Year(Birth)= ")
            LC_Descr  = REPLACE(LC_Descr , "%M_", " ?")
            LC_Descr  = REPLACE(LC_Descr , "%M", " Month(Birth)= ")
            LC_Descr  = REPLACE(LC_Descr , "%D_", " ?")
            LC_Descr  = REPLACE(LC_Descr , "%D", " Day(Birth)= ").
  ELSE
     Assign LC_Descr  = REPLACE(LC_Descr , "%1", " Name= ").

  Assign LC_Descr  = REPLACE(LC_Descr , "#A", "Agent")
         LC_Descr  = REPLACE(LC_Descr , "#D", "Doctor")
         LC_Descr  = REPLACE(LC_Descr , "#B", "Blacklisted")
         LC_Descr  = REPLACE(LC_Descr , "$O #H", "Hospital")
         LC_Descr  = REPLACE(LC_Descr , "$M", "Male")
         LC_Descr  = REPLACE(LC_Descr , "$F", "Female")
         LC_Descr  = REPLACE(LC_Descr , "$J", "Joint Entity")
         LC_Descr  = REPLACE(LC_Descr , "$B", "Bank")
         LC_Descr  = REPLACE(LC_Descr , "$I", "Insurance")
         LC_Descr  = REPLACE(LC_Descr , "$G", "Holding")
         LC_Descr  = REPLACE(LC_Descr , "$O", "Other Co.")
         LC_Descr  = REPLACE(LC_Descr , "%I", "ID Card= ")
         LC_Editor_String:SCREEN-VALUE = "Searching for: " + LC_Descr +
            (IF GL_DEVELOP THEN chr(13) + chr(10) + lc_LookFor ELSE "").

   CLOSE QUERY HELP-BRW.
   /* MESSAGE "Waiting...".  */
   OPEN  QUERY HELP-BRW FOR EACH expert WHERE EXPERT.Br_Code = P_Branch no-lock, 
                            EACH persons OF expert WHERE PERSONS.Word_Index CONTAINS lc_LookFor  NO-LOCK. 
              
   IF AVAILABLE expert THEN DO:
      ASSIGN B_OK:SENSITIVE = yes.
      GET FIRST HELP-BRW.
      REPOSITION HELP-BRW TO RECID RECID(expert).
      APPLY "VALUE-CHANGED" TO HELP-BRW.
      APPLY "ENTRY" TO HELP-BRW.
   END.
   ELSE DO:
      ASSIGN B_OK:SENSITIVE = no.
      APPLY "ENTRY" TO LC_FirstName.
   END.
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
   IF AVAILABLE expert THEN DO:
      FIND persons WHERE persons.PIN = expert.PIN NO-LOCK NO-ERROR.
      IF AVAILABLE EXPERT THEN DO:
         ASSIGN LC_BrCode = EXPERT.Br_Code 
                LL_Status  = (IF EXPERT.StatusCode = "A" THEN NO ELSE YES).
      END.
      ELSE
         ASSIGN LC_BrCode = "*"
                LL_Status  = no.
      
      DISPLAY LC_BrCode
              LL_Status
              EXPERT.StatusDate
              
         WITH FRAME HELP-FRAME.      
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Family
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Family HELP-WIN
ON END-ERROR OF LC_Family IN FRAME HELP-FRAME /* Family */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Family HELP-WIN
ON LEAVE OF LC_Family IN FRAME HELP-FRAME /* Family */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Family HELP-WIN
ON RETURN OF LC_Family IN FRAME HELP-FRAME /* Family */
DO:
  Assign LC_Family.
  APPLY "ENTRY" TO LL_Doctor.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Family HELP-WIN
ON TAB OF LC_Family IN FRAME HELP-FRAME /* Family */
DO:
  Assign LC_Family.
  APPLY "ENTRY" TO LL_Doctor.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Father
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Father HELP-WIN
ON END-ERROR OF LC_Father IN FRAME HELP-FRAME /* Father */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Father HELP-WIN
ON LEAVE OF LC_Father IN FRAME HELP-FRAME /* Father */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Father HELP-WIN
ON RETURN OF LC_Father IN FRAME HELP-FRAME /* Father */
DO:
  Assign LC_Father.
  APPLY "ENTRY" TO LC_Family.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Father HELP-WIN
ON TAB OF LC_Father IN FRAME HELP-FRAME /* Father */
DO:
  Assign LC_Father.
  APPLY "ENTRY" TO LC_Family.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_FirstName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON END-ERROR OF LC_FirstName IN FRAME HELP-FRAME /* 1st Name */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON LEAVE OF LC_FirstName IN FRAME HELP-FRAME /* 1st Name */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON RETURN OF LC_FirstName IN FRAME HELP-FRAME /* 1st Name */
DO:
  Assign LC_FirstName.
  IF LC_Father:SENSITIVE 
     THEN APPLY "ENTRY" TO LC_Father.
     ELSE APPLY "ENTRY" TO BN-Finish.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON TAB OF LC_FirstName IN FRAME HELP-FRAME /* 1st Name */
DO:
  Assign LC_FirstName.
  IF LC_Father:SENSITIVE 
     THEN APPLY "ENTRY" TO LC_Father.
     ELSE APPLY "ENTRY" TO BN-Finish.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type HELP-WIN
ON RETURN OF LC_Type IN FRAME HELP-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  APPLY "ENTRY" TO LC_FirstName.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type HELP-WIN
ON VALUE-CHANGED OF LC_Type IN FRAME HELP-FRAME
DO:
  Assign LC_Type.
  RUN SetEntityType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Agent HELP-WIN
ON RETURN OF LL_Agent IN FRAME HELP-FRAME /* Agents */
DO:
  ASSIGN {&SELF-NAME}.
  IF INDEX("PMFL", LC_Type) > 0
     THEN APPLY "ENTRY" TO LL_Doctor.
     ELSE APPLY "ENTRY" TO LL_BlackListed.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_BlackListed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BlackListed HELP-WIN
ON RETURN OF LL_BlackListed IN FRAME HELP-FRAME /* Black Listed */
DO:
  ASSIGN {&SELF-NAME}.
  APPLY "ENTRY" TO BN-Finish.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Doctor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Doctor HELP-WIN
ON RETURN OF LL_Doctor IN FRAME HELP-FRAME /* Doctor */
DO:
  ASSIGN {&SELF-NAME}.
  APPLY "ENTRY" TO LL_BlackListed.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Status HELP-WIN
ON VALUE-CHANGED OF LL_Status IN FRAME HELP-FRAME /* Stopped */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */

FIND BRANCH WHERE BRANCH.Br_Code = P_Branch NO-LOCK NO-ERROR.
IF NOT AVAILABLE BRANCH THEN RETURN "ERROR".
{help\DFHMainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LC_FirstName LC_Father LC_Family LL_Doctor LL_BlackListed LC_Type 
          LL_Agent LL_Status lc_Editor_String LC_BrCode 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE ims.EXPERT THEN 
    DISPLAY ims.EXPERT.StatusDate 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE HELP-BRW LC_FirstName LL_BlackListed BN-Finish LC_Type B_NEW B_OK 
         B_Cancel B_Help LL_Agent LL_Status lc_Editor_String 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEntityType HELP-WIN 
PROCEDURE SetEntityType :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME.
  CASE LC_Type:
       WHEN "P" THEN LC_Criteria = "($M^$F)".
       WHEN "M" THEN LC_Criteria = "$M".
       WHEN "F" THEN LC_Criteria = "$F".
       WHEN "J" THEN LC_Criteria = "$J".
       WHEN "C" THEN LC_Criteria = "($B^$I^$G^$O)".
       WHEN "B" THEN LC_Criteria = "$B".
       WHEN "I" THEN LC_Criteria = "$I".
       WHEN "H" THEN LC_Criteria = "($O #H)".
       WHEN "G" THEN LC_Criteria = "$G".
       WHEN "O" THEN LC_Criteria = "$O".
       WHEN "A" THEN LC_Criteria = "".
       /*WHEN "L" THEN LC_Criteria = "($M^$F)".*/
  END CASE.
  IF INDEX("LPMF", LC_Type) = 0 THEN DO:
     Assign LC_FirstName:LABEL = (IF LC_Type = "#" THEN "ID Card#" 
                                                   ELSE "Token(s)")
            LL_Doctor:SCREEN-VALUE = "no"
            LL_Doctor:SENSITIVE = no
            LL_Doctor = no
            LC_Father:SCREEN-VALUE = ""
            LC_Father:SENSITIVE = no
            LC_Family:SCREEN-VALUE = ""
            LC_Family:SENSITIVE = no.
  END.
  ELSE DO:
     Assign LC_FirstName:LABEL = "1st Name"
            LL_Doctor:SENSITIVE = yes
            LC_Father:SENSITIVE = yes
            LC_Family:SENSITIVE = yes.
     DISPLAY LC_Father
             LC_Family
        WITH FRAME HELP-FRAME.
  END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame HELP-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
    ASSIGN FRAME HELP-FRAME:TITLE = "Help on Experts by Name"
           /*LC_Type = "L"*/ LC_Type = "P"
           LL_Agent = no
           LL_Doctor = no
           LL_BlackListed = no.
  IF P_DEFAULT <> "" THEN DO:
       IF NUM-ENTRIES(P_DEFAULT) = 1 THEN
          ASSIGN LC_TYPE = P_DEFAULT.
       ELSE DO:
          ASSIGN LC_TYPE   = ENTRY(1, P_DEFAULT)
                 LC_WORK   = ENTRY(2, P_DEFAULT)
             LL_AGENT  = (INDEX("A", LC_WORK) > 0)
             LL_DOCTOR = (INDEX("D", LC_WORK) > 0)
             LL_BlackListed = (INDEX("B", LC_WORK) > 0).
        END.
   END.
   /*DELETE WIDGET HELP-WIN.*/
   RUN SetEntityType.
END.
RETURN "".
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
DEF VAR LC_Temp1  AS CHAR NO-UNDO.
DEF VAR LC_Temp2  AS CHAR NO-UNDO.

DO WITH FRAME HELP-FRAME:
  LC_String = "".
  LC_Temp1  = "".
  LC_Temp2  = "".
  IF INDEX("PMFL", LC_Type) > 0 THEN DO:
     IF TRIM(LC_Family) <> "" THEN DO:
        Assign LC_First = LC_Family
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " and ", " " )
               LC_First = REPLACE(LC_First, " ou ",  "^" )
               LC_First = REPLACE(LC_First, " et ",  "^" )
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
        ASSIGN LC_String = LC_String + ")"
               LC_Temp1  = LC_String.
     END.
     
     IF TRIM(LC_FirstName) <> "" THEN DO:
        Assign LC_First = LC_FirstName
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " and ",  " " )
               LC_First = REPLACE(LC_First, " ou ",  "^" )
               LC_First = REPLACE(LC_First, " et ",  "^" )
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
        ASSIGN LC_String = LC_String + ")"
               LC_Temp2  = SUBSTR(LC_String,LENGTH(LC_Temp1) + 1).
        
        IF TRIM(LC_Father) <> "" THEN DO:
           Assign LC_First = LC_Father
                  LC_First = REPLACE(LC_First, " or ",  "^" )
                  LC_First = REPLACE(LC_First, " and ",  " " )
                 LC_First = REPLACE(LC_First, " ou ",  "^" )
                 LC_First = REPLACE(LC_First, " et ",  "^" )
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
     /*
     IF LC_DOB THEN DO:
        IF DOB-Year > 0 THEN DO:
           LC_String = LC_String + " (%Y" + string(DOB-Year, "9999") + "^%Y_)".
           IF DOB-Month > 0 THEN DO:
              LC_String = LC_String + " (%M" + string(DOB-Month, "99") + "^%M_)".
              IF DOB-Day > 0 THEN 
                 LC_String = LC_String + " (%D" + string(DOB-Day, "99") + "^%D_)".
           END.
        END.
        ELSE DO:
           IF DOB-Month > 0 THEN DO:
              LC_String = LC_String + " %M" + string(DOB-Month, "99").
              IF DOB-Day > 0 THEN 
                 LC_String = LC_String + " %D" + string(DOB-Day, "99").
           END.
        END.
     END. */
  END.
  ELSE DO:
     IF TRIM(LC_FirstName) <> "" THEN DO:
        Assign LC_First = LC_FirstName
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " and ",  " " )
               LC_First = REPLACE(LC_First, " ou ",  "^" )
               LC_First = REPLACE(LC_First, " et ",  "^" )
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

  IF LL_Agent       THEN ASSIGN LC_String = LC_String + " (#A)"
                                LC_Temp2  = LC_Temp2  + " (#A)".
  IF LL_BlackListed THEN ASSIGN LC_String = LC_String + " (#B)"
                                LC_Temp2  = LC_Temp2  + " (#B)".
  IF LL_Doctor      THEN ASSIGN LC_String = LC_String + " (#D)"
                                LC_Temp2  = LC_Temp2  + " (#D)".
   
  IF LC_Type = "L" AND LC_Temp2 <> "" THEN
      LC_String =  "(" + LC_STRING + " " + LC_Criteria + ")"
                 + " ^ "  + "(" + LC_Temp2 + "($J^$B^$I^$H^$G^$O))".
                 
  ELSE 
      LC_String = LC_STRING + " " + LC_Criteria.
  
 
  RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

