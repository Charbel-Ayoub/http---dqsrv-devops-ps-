&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Insureds.w
  Description:  Help on Insured Persons Name (Single Selection)
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/
/*
CREATE WIDGET-POOL. */

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    PERSONS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    root\persons.w
&SCOPED-DEFINE MAIN-TABLE       PERSONS
&SCOPED-DEFINE MAIN-KEY         string(PERSONS.PIN,"->>>>>>>9")
&SCOPED-DEFINE MAIN-DESC        {incl\FullName.i}
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE Word_Index CONTAINS lc_LookFor
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

&SCOPED-DEFINE BEFORE-WAIT      SetFrame

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT yes   NO-UNDO.           /* DNC */
    DEF VAR P_DEFAULT AS CHAR INIT "FM,ADB"   NO-UNDO.           /* DNC */
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.           /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT  PARAMETER P_DEFAULT AS CHAR NO-UNDO.         /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */
{incl\GetProg.i}
/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_LookFor  AS CHAR INIT "" NO-UNDO.
DEF VAR LC_String   AS CHAR no-undo.
DEF VAR LC_Criteria AS CHAR no-undo.
DEF VAR LI_PolSerNo AS INT  NO-UNDO.
DEF VAR LI_GroupPIN AS INT  NO-UNDO.
DEF VAR LI_HolderPIN AS INT  NO-UNDO.
DEF VAR LC_Program  AS CHAR no-undo.

DEF NEW SHARED VAR LL_CanEdit       AS LOG   INIT yes NO-UNDO.
DEF NEW SHARED VAR L_Holder         AS LOG   INIT no  NO-UNDO.
DEF NEW SHARED VAR L_Insured        AS LOG   INIT no  NO-UNDO.
DEF NEW SHARED VAR L_Account        AS LOG   INIT no  NO-UNDO.
DEF NEW SHARED VAR L_Relation       AS LOG   INIT no  NO-UNDO.
DEF NEW SHARED VAR L_BlackList      AS LOG   INIT no  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME BRW_INS

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES INSURED PERSONS

/* Definitions for BROWSE BRW_INS                                       */
&Scoped-define FIELDS-IN-QUERY-BRW_INS ~
GetPolicyNo(INSURED.Product, INSURED.Policy_No) INSURED.CertNo ~
INSURED.Dep_no 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRW_INS 
&Scoped-define FIELD-PAIRS-IN-QUERY-BRW_INS
&Scoped-define OPEN-QUERY-BRW_INS OPEN QUERY BRW_INS FOR EACH INSURED ~
      WHERE INSURED.PIN = PERSONS.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRW_INS INSURED
&Scoped-define FIRST-TABLE-IN-QUERY-BRW_INS INSURED


/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
(PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) ~
(IF (PERSONS.PIN < 0) THEN ("  < New >") ELSE (Trim(String(PERSONS.PIN,">>>>>>>9")))) ~
PERSONS.Gender ~
((if PERSONS.DOB_Day = 0 then "" else string(PERSONS.DOB_Day,"99/"))+ (if PERSONS.DOB_Month = 0 then "" else string(PERSONS.DOB_Month,"99/")) +  string(PERSONS.DOB_Year,"zzzz")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH PERSONS ~
      WHERE PERSONS.Word_index CONTAINS lc_LookFor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW PERSONS


/* Definitions for FRAME HELP-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_FirstName B_Help B_NEW B_OK B_Cancel ~
lc_DOB LL_Agent LL_Address LL_BlackListed HELP-BRW BN-Finish LC_Type ~
BRW_INS LL_PHolder LL_Insured LL_Accounts lc_Editor_String 
&Scoped-Define DISPLAYED-OBJECTS LC_FirstName LC_Father lc_DOB LL_Agent ~
LL_Doctor LC_Family DOB-Day DOB-Month DOB-Year LL_Address LL_BlackListed ~
LC_Type LL_PHolder LL_Insured LL_Accounts LC_FatherName LC_FamilyName ~
LC_IDCard lc_Editor_String LC_Prof 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_FatherName LC_FamilyName LC_IDCard LC_Prof 
&Scoped-define List-2 BN-Finish LC_Type 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetPolicyNo HELP-WIN 
FUNCTION GetPolicyNo RETURNS CHARACTER
  ( cProduct AS CHAR, iPolicyNo AS INT)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN-Finish 
     LABEL "&Search":L 
     SIZE 15.8 BY 1.1 TOOLTIP "Start Searching"
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Cancel Search and Return"
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Get Help of Searching for Persons"
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Create a New Person/Entity".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Entity"
     BGCOLOR 8 .

DEFINE VARIABLE lc_Editor_String AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 71.6 BY 2.52 TOOLTIP "Your Query"
     BGCOLOR 15 FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE DOB-Day AS INTEGER FORMAT "99/":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE DOB-Month AS INTEGER FORMAT "99/":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE DOB-Year AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 7.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Family AS CHARACTER FORMAT "X(256)":U 
     LABEL "Famil&y" 
     VIEW-AS FILL-IN 
     SIZE 51.8 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FamilyName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Family" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40.6 BY 1.05 TOOLTIP "Family Name on file"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Father AS CHARACTER FORMAT "X(100)":U 
     LABEL "Fat&her" 
     VIEW-AS FILL-IN 
     SIZE 51.8 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FatherName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Father" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40.6 BY 1.05 TOOLTIP "Father Name on file"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FirstName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Firstname" 
     VIEW-AS FILL-IN 
     SIZE 75.4 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IDCard AS CHARACTER FORMAT "X(256)":U 
     LABEL "ID Card" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Prof AS CHARACTER FORMAT "X(256)":U 
     LABEL "Prof" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 40.6 BY 1.05 TOOLTIP "Prefession / Activity"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&PERSON", "P",
"- &Male", "M",
"- &Female", "F",
"&JOINT", "J",
"I&NSTITUTE", "C",
"- &Bank", "B",
"- &Insurance", "I",
"- Hospital", "H",
"- &Holding", "G",
"- &Other Co.", "O",
"By I&D Card#", "#"
     SIZE 15.6 BY 10.52 TOOLTIP "Select Entity type"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 15.62.

DEFINE VARIABLE lc_DOB AS LOGICAL INITIAL no 
     LABEL "Birthdate":L 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .81 TOOLTIP "Activate to search by birthdate"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Accounts AS LOGICAL INITIAL no 
     LABEL "Accounts" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81 TOOLTIP "has Current Accounts"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Address AS LOGICAL INITIAL yes 
     LABEL "Show Policies":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.8 BY 1 TOOLTIP "Activate to see Where Insured"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Agent AS LOGICAL INITIAL no 
     LABEL "&Agent":L 
     VIEW-AS TOGGLE-BOX
     SIZE 10 BY .86 TOOLTIP "Activate to Filter on Agents"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_BlackListed AS LOGICAL INITIAL no 
     LABEL "Black &Listed":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .86 TOOLTIP "Activate to Filter Black listed"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Doctor AS LOGICAL INITIAL no 
     LABEL "&Doctor":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81 TOOLTIP "Activate to Filter on Doctors"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Insured AS LOGICAL INITIAL no 
     LABEL "Insured" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.4 BY .81 TOOLTIP "is/was Insured"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PHolder AS LOGICAL INITIAL no 
     LABEL "P/Holder" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81 TOOLTIP "is/was a Policy Holder"
     FGCOLOR 4 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BRW_INS FOR 
      INSURED SCROLLING.

DEFINE QUERY HELP-BRW FOR 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BRW_INS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRW_INS HELP-WIN _STRUCTURED
  QUERY BRW_INS NO-LOCK DISPLAY
      GetPolicyNo(INSURED.Product, INSURED.Policy_No) COLUMN-LABEL "Policy No - Policy Holder" FORMAT "X(100)"
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      INSURED.CertNo COLUMN-LABEL "Cert.No" FORMAT ">>>>>>" COLUMN-FONT 4
      INSURED.Dep_no COLUMN-LABEL "Dp" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 103.6 BY 7.62
         BGCOLOR 15 FGCOLOR 4 FONT 8.

DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      (PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) COLUMN-LABEL "Full Name" FORMAT "x(71)"
            COLUMN-FONT 4
      (IF (PERSONS.PIN < 0) THEN ("  < New >") ELSE (Trim(String(PERSONS.PIN,">>>>>>>9")))) COLUMN-LABEL "PIN" FORMAT "X(10)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      PERSONS.Gender COLUMN-LABEL "G" COLUMN-FONT 4
      ((if PERSONS.DOB_Day = 0 then "" else string(PERSONS.DOB_Day,"99/"))+ (if PERSONS.DOB_Month = 0 then "" else string(PERSONS.DOB_Month,"99/")) +  string(PERSONS.DOB_Year,"zzzz")) COLUMN-LABEL "Date of birth" FORMAT "x(10)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 103.6 BY 7.05
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Person and Press [ Enter ]".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     LC_FirstName AT ROW 1.14 COL 30.8 COLON-ALIGNED HELP
          "Enter First Name token(s) to search for" DEBLANK  AUTO-RETURN 
     B_Help AT ROW 1.14 COL 117.4 HELP
          "Help"
     B_NEW AT ROW 1.19 COL 2 HELP
          "Add a New User"
     B_OK AT ROW 1.19 COL 7.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 13.2
     LC_Father AT ROW 2.24 COL 30.8 COLON-ALIGNED HELP
          "Enter Father name token(s)" DEBLANK  AUTO-RETURN 
     lc_DOB AT ROW 2.38 COL 85 HELP
          "Check this Box to Search by Birthdate"
     LL_Agent AT ROW 2.38 COL 105.6 HELP
          "Check this BOX if you are Searching for an Agent"
     LL_Doctor AT ROW 3.19 COL 105.6 HELP
          "Check this BOX if you are Searching for a Doctor/Physician"
     LC_Family AT ROW 3.33 COL 30.8 COLON-ALIGNED HELP
          "Enter Family Name Token(s)" DEBLANK  AUTO-RETURN 
     DOB-Day AT ROW 3.33 COL 83 COLON-ALIGNED HELP
          "Enter Day of Birth if known" NO-LABEL DEBLANK  AUTO-RETURN 
     DOB-Month AT ROW 3.33 COL 89.2 COLON-ALIGNED HELP
          "Enter Month of Birth if known" NO-LABEL DEBLANK  AUTO-RETURN 
     DOB-Year AT ROW 3.33 COL 95.4 COLON-ALIGNED HELP
          "Enter Year of Birth (as YYYY) if known" NO-LABEL DEBLANK  AUTO-RETURN 
     LL_Address AT ROW 3.48 COL 1.8 HELP
          "Select to Display Addresses"
     LL_BlackListed AT ROW 3.95 COL 105.6 HELP
          "Check this BOX to Search in the BLACK LIST"
     HELP-BRW AT ROW 4.57 COL 1.4 HELP
          "Select Entity and press [ Enter ]"
     BN-Finish AT ROW 5 COL 106.4 HELP
          "Start Searching"
     LC_Type AT ROW 7.14 COL 106.8 HELP
          "Select Entity Type you are searching for" NO-LABEL
     BRW_INS AT ROW 11.76 COL 1.4 HELP
          "Person's Address(es)"
     LL_PHolder AT ROW 17.86 COL 106.4
     LL_Insured AT ROW 18.67 COL 106.4
     LL_Accounts AT ROW 19.48 COL 106.4
     LC_FatherName AT ROW 19.57 COL 8 COLON-ALIGNED
     LC_FamilyName AT ROW 19.57 COL 62.6 COLON-ALIGNED
     LC_IDCard AT ROW 20.76 COL 8 COLON-ALIGNED
     lc_Editor_String AT ROW 20.76 COL 51.2 HELP
          "This is what was searched for..." NO-LABEL
     LC_Prof AT ROW 22.14 COL 8 COLON-ALIGNED
     " Alpha Search" VIEW-AS TEXT
          SIZE 19.6 BY .81 AT ROW 2.62 COL 1.6
          FGCOLOR 1 FONT 23
     "Entity" VIEW-AS TEXT
          SIZE 9.2 BY .91 AT ROW 6.19 COL 109.8
          FGCOLOR 4 FONT 23
     RECT-7 AT ROW 4.81 COL 105.6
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
         TITLE              = "Help on Insured Persons (Physical and/or  Moral)"
         HEIGHT             = 23.52
         WIDTH              = 126.8
         MAX-HEIGHT         = 23.52
         MAX-WIDTH          = 142
         VIRTUAL-HEIGHT     = 23.52
         VIRTUAL-WIDTH      = 142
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW LL_BlackListed HELP-FRAME */
/* BROWSE-TAB BRW_INS LC_Type HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE
       FRAME HELP-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON BN-Finish IN FRAME HELP-FRAME
   2                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR FILL-IN DOB-Day IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN DOB-Month IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN DOB-Year IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       lc_Editor_String:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Family IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FamilyName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Father IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FatherName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_IDCard IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Prof IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET LC_Type IN FRAME HELP-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Doctor IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRW_INS
/* Query rebuild information for BROWSE BRW_INS
     _TblList          = "ims.INSURED"
     _Options          = "NO-LOCK"
     _Where[1]         = "INSURED.PIN = PERSONS.PIN"
     _FldNameList[1]   > "_<CALC>"
"GetPolicyNo(INSURED.Product, INSURED.Policy_No)" "Policy No - Policy Holder" "X(100)" ? ? 1 4 ? ? ? no ?
     _FldNameList[2]   > ims.INSURED.CertNo
"INSURED.CertNo" "Cert.No" ">>>>>>" "integer" ? ? 4 ? ? ? no ?
     _FldNameList[3]   > ims.INSURED.Dep_no
"INSURED.Dep_no" "Dp" ? "integer" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE BRW_INS */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.PERSONS"
     _Options          = "NO-LOCK"
     _Where[1]         = "PERSONS.Word_index CONTAINS lc_LookFor"
     _FldNameList[1]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" "" + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + PERSONS.Maiden + "")""))" "Full Name" "x(71)" ? ? ? 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(IF (PERSONS.PIN < 0) THEN (""  < New >"") ELSE (Trim(String(PERSONS.PIN,"">>>>>>>9""))))" "PIN" "X(10)" ? ? 4 4 ? ? ? no ?
     _FldNameList[3]   > ims.PERSONS.Gender
"PERSONS.Gender" "G" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"((if PERSONS.DOB_Day = 0 then """" else string(PERSONS.DOB_Day,""99/""))+ (if PERSONS.DOB_Month = 0 then """" else string(PERSONS.DOB_Month,""99/"")) +  string(PERSONS.DOB_Year,""zzzz""))" "Date of birth" "x(10)" ? ? ? 4 ? ? ? no ?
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


&Scoped-define SELF-NAME BN-Finish
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN-Finish HELP-WIN
ON CHOOSE OF BN-Finish IN FRAME HELP-FRAME /* Search */
DO:
  DEF VAR LC_First      AS CHAR NO-UNDO.
  DEF VAR LC_Tokens     AS CHAR NO-UNDO.
  DEF VAR LC_Descr      AS CHAR NO-UNDO.
  DEF VAR i             AS INT  NO-UNDO.
  
  ASSIGN LC_FirstName
         LC_Type
         LL_Agent
         LL_BlackListed.

  IF LC_Father:SENSITIVE THEN DO:
     Assign LC_Father
            LC_Family
            LC_DOB
            DOB-Day 
            DOB-Month 
            DOB-Year
            LL_Doctor.
     IF LC_Father <> "" AND LC_FirstName = "" THEN DO:
        MESSAGE "Father Name will not be Considered, Since First Name is not Defined!"
           VIEW-AS ALERT-BOX WARNING.
     END.
  END.
  ELSE Assign LC_DOB = no
              DOB-Day = 0
              DOB-Month = 0
              DOB-Year = 0
              LL_Doctor = no.
  IF LC_Type = "#" THEN DO:           /* ID Card# */
     Assign LC_First = LC_FirstName
            LC_First = REPLACE(LC_First, " or ",  "" )
            LC_First = REPLACE(LC_First, " ou ",  "" )
            LC_First = REPLACE(LC_First, " and ", "" )
            LC_First = REPLACE(LC_First, " et ",  "" )
            LC_First = REPLACE(LC_First, "*", "* ")
            LC_First = REPLACE(LC_First, "!",  "^" )
            LC_First = REPLACE(LC_First, "|",  "^" )
            LC_First = REPLACE(LC_First, "^", " ^ ").
     RUN lib\AdjIDCrd.p (LC_First, INPUT-OUTPUT LC_Tokens).        
     IF LC_FirstName = "" THEN DO:
        ASSIGN LC_LookFor = "($M^$F) %I*".
     END.
     ELSE DO:
        ASSIGN LC_String = " (".
        DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
           IF ENTRY(i, LC_Tokens, " ") = "^" 
              THEN LC_String = LC_String + " ^ ".
              ELSE LC_String = LC_String + " %I" + ENTRY(i, LC_Tokens, " ").
        END.
        ASSIGN LC_LookFor = "($M^$F) " + LC_String + ")".
     END.
  END.
  ELSE DO:
     RUN Set_Tokens.
     Assign LC_LookFor = LC_String.
  END.

  Assign LC_Descr  = REPLACE(LC_LookFor, "&", " and ")
         LC_Descr  = REPLACE(LC_Descr , "^", " or ").
  IF INDEX("PMF", LC_Type) > 0 THEN
     Assign LC_Descr  = REPLACE(LC_Descr , "%1", "Firstame= ")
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
     Assign LC_Descr  = REPLACE(LC_Descr , "%1", " Name Contains= ").

  Assign LC_Descr  = REPLACE(LC_Descr , "#A", " Agent")
         LC_Descr  = REPLACE(LC_Descr , "#D", " Doctor")
         LC_Descr  = REPLACE(LC_Descr , "#B", " Black Listed")
         LC_Descr  = REPLACE(LC_Descr , "$O #H", " Hospital")
         LC_Descr  = REPLACE(LC_Descr , "$M", " Male")
         LC_Descr  = REPLACE(LC_Descr , "$F", " Female")
         LC_Descr  = REPLACE(LC_Descr , "$J", " Joint Entity")
         LC_Descr  = REPLACE(LC_Descr , "$B", " Bank")
         LC_Descr  = REPLACE(LC_Descr , "$I", " Insurance")
         LC_Descr  = REPLACE(LC_Descr , "$G", " Holding")
         LC_Descr  = REPLACE(LC_Descr , "$O", " Other Co.")
         LC_Descr  = REPLACE(LC_Descr , "%I", " ID Card= ")
         LC_Editor_String:SCREEN-VALUE = "Searching for: " + LC_Descr +
            (IF GL_DEVELOP THEN chr(13) + chr(10) + lc_LookFor ELSE "").

   CLOSE QUERY HELP-BRW.
   /* MESSAGE "Waiting...".  */
   OPEN  QUERY HELP-BRW FOR EACH PERSONS
               WHERE Word_Index CONTAINS LC_LookFor NO-LOCK.

   IF AVAILABLE PERSONS THEN DO:
      ASSIGN B_OK:SENSITIVE = yes.
      GET FIRST HELP-BRW.
      REPOSITION HELP-BRW TO RECID RECID(PERSONS).
      APPLY "VALUE-CHANGED" TO HELP-BRW.
      APPLY "ENTRY" TO HELP-BRW.
   END.
   ELSE DO:
      ASSIGN B_OK:SENSITIVE = no.
      APPLY "VALUE-CHANGED" TO HELP-BRW.
      APPLY "ENTRY" TO LC_FirstName.
   END.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRW_INS
&Scoped-define SELF-NAME BRW_INS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW_INS HELP-WIN
ON LEFT-MOUSE-DBLCLICK OF BRW_INS IN FRAME HELP-FRAME
DO:
   APPLY "DEFAULT-ACTION" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW_INS HELP-WIN
ON VALUE-CHANGED OF BRW_INS IN FRAME HELP-FRAME
DO:
   IF AVAILABLE INSURED THEN DO:
      IF INSURED.Product = "_GR" THEN DO:
         ASSIGN LI_GroupPIN = 0 LI_PolSerNo = 0.
         FIND GROUPS WHERE GROUPS.Grp_SerNo = INSURED.Policy_No NO-LOCK NO-ERROR.
         IF AVAILABLE GROUPS THEN LI_GroupPIN = GROUPS.PIN.
         ASSIGN LI_HolderPIN = LI_GroupPIN.
      END.
      ELSE DO:
         ASSIGN LI_HolderPIN = 0 LI_GroupPIN = 0 LI_PolSerNo = 0.
         FIND POLCOM WHERE POLCOM.Rec_Type = "1" 
                       AND POLCOM.Product  = INSURED.Product
                       AND POLCOM.Policy_No = INSURED.Policy_No NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM THEN DO:
            ASSIGN LI_PolSerNo = POLCOM.Pol_SerNo
                   LI_HolderPIN = POLCOM.PIN.
         END.
         ELSE DO:
            FIND POLCOM WHERE POLCOM.Rec_Type = "2" 
                          AND POLCOM.Product  = INSURED.Product
                          AND POLCOM.Policy_No = INSURED.Policy_No NO-LOCK NO-ERROR.
            IF AVAILABLE POLCOM THEN DO:
               ASSIGN LI_PolSerNo = POLCOM.Pol_SerNo
                      LI_HolderPIN = POLCOM.PIN.
            END.
        END.
      END.
   END.
   ELSE DO:
      ASSIGN LI_PolSerNo = 0.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  /* help\FH-Cancl.i */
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
   DEF VAR LI_NewPIN   AS INT            NO-UNDO.

   ASSIGN FRAME HELP-FRAME:SENSITIVE = no.
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
      RUN lib\OneWin.p ("Person Record").
      IF RETURN-VALUE = "ERROR" THEN DO:
         ASSIGN LI_NewPIN = 0.
         UNDO, LEAVE.
      END.
      RUN root\AddPers.p (HELP-WIN, OUTPUT LI_NewPIN).
      IF RETURN-VALUE = "ERROR" THEN DO:
         ASSIGN LI_NewPIN = 0.
         UNDO, LEAVE.
      END.
   END.
   ASSIGN FRAME HELP-FRAME:SENSITIVE = yes.
   
   IF LI_NewPIN > 0 THEN DO:
      OPEN QUERY HELP-BRW 
             FOR EACH {&MAIN-TABLE}
                 {&WHERE-CLAUSE}
                 NO-LOCK.
   END.
   APPLY "ENTRY" TO HELP-BRW.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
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


&Scoped-define SELF-NAME DOB-Day
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DOB-Day HELP-WIN
ON LEAVE OF DOB-Day IN FRAME HELP-FRAME
DO:
   Assign {&SELF-NAME}.
   IF {&SELF-NAME} > 31 THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME DOB-Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DOB-Month HELP-WIN
ON LEAVE OF DOB-Month IN FRAME HELP-FRAME
DO:
   Assign {&SELF-NAME}.
   IF {&SELF-NAME} > 12 THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME DOB-Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DOB-Year HELP-WIN
ON LEAVE OF DOB-Year IN FRAME HELP-FRAME
DO:
   Assign {&SELF-NAME}.
   IF DOB-Year > 0 THEN DO:
      IF DOB-Year < 100 THEN DO:
         Assign DOB-Year = DOB-Year + 1900.
         DISPLAY DOB-Year
            WITH FRAME HELP-FRAME.
      END.
      ELSE
         IF DOB-Year < 1900 THEN RETURN NO-APPLY.
   END.
   APPLY "ENTRY" TO LL_Agent.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DOB-Year HELP-WIN
ON RETURN OF DOB-Year IN FRAME HELP-FRAME
DO:
   Assign {&SELF-NAME}.
   IF DOB-Year > 0 THEN DO:
      IF DOB-Year < 100 THEN DO:
         Assign DOB-Year = DOB-Year + 1900.
         DISPLAY DOB-Year
            WITH FRAME HELP-FRAME.
      END.
      ELSE
         IF DOB-Year < 1900 THEN RETURN NO-APPLY.
   END.
   APPLY "ENTRY" TO LL_Agent.
   RETURN NO-APPLY.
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
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE PERSONS THEN DO:
      ASSIGN LL_PHolder  = CAN-FIND(FIRST POLCOM WHERE POLCOM.PIN = PERSONS.PIN NO-LOCK)
             LL_Insured  = CAN-FIND(FIRST INSURED WHERE INSURED.PIN = PERSONS.PIN NO-LOCK)
             LL_Accounts = CAN-FIND(FIRST ACCOUNTS WHERE ACCOUNTS.PIN = PERSONS.PIN NO-LOCK).
      DISPLAY LL_PHolder LL_Insured LL_Accounts
         WITH FRAME HELP-FRAME.
      IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
         IF PERSONS.Prof_Code = 0 THEN
            ASSIGN LC_Prof = "(Unknown)".
         ELSE DO:
            RUN lib\GetProf.p(PERSONS.Prof_Code, no, OUTPUT LC_PROF).
            IF RETURN-VALUE = "ERROR" THEN LC_Prof = "*** Wrong Code (" + Trim(String(PERSONS.Prof_Code,">>>>>9")) + ") ***".
         END.
         ASSIGN LC_Prof         = Entry(1, LC_Prof)
                LC_IDCard:LABEL = "ID Card"
                LC_IDCard       = PERSONS.ID_Card
                LC_FatherName   = (IF PERSONS.Father = "" THEN "(Unknown)" ELSE PERSONS.Father)
                LC_FamilyName   = PERSONS.Family
                LC_Prof:TOOLTIP = (IF PERSONS.Prof_Code = 0 THEN "Unkown Profession" ELSE "")
                LC_IDCard:TOOLTIP = (IF LC_IDCard = "" THEN "Unkown ID Card" ELSE "")
                LC_FatherName:TOOLTIP = (IF PERSONS.Father = "" THEN "Unknown Father Name" ELSE "")
                LC_FamilyName:TOOLTIP = (IF PERSONS.Gender = "M" THEN ""
                          ELSE (IF PERSONS.Maiden = "" THEN "" ELSE "Maiden Name: " + PERSONS.Maiden)).
         DISPLAY LC_FatherName LC_FamilyName
            WITH FRAME HELP-FRAME.
      END.
      ELSE DO:
         IF PERSONS.BA_Code = "" THEN
            ASSIGN LC_Prof = "(Unknown)".
         ELSE DO:
            RUN lib\GetFull.p("ACTIVITY", PERSONS.BA_Code, "0",no, OUTPUT LC_PROF).
            IF RETURN-VALUE = "ERROR" THEN LC_Prof = "*** Wrong Code (" + PERSONS.BA_Code + ") ***".
         END.
         ASSIGN LC_IDCard:LABEL = "Reg.no"
                LC_IDCard       = PERSONS.ID_Card
                LC_Prof:LABEL   = "Actvity"
                LC_Prof:TOOLTIP = (IF PERSONS.BA_Code = "" THEN "Unkown Activity" ELSE "")
                LC_IDCard:TOOLTIP = (IF LC_IDCard = "" THEN "Unkown Register no." ELSE "")
                LC_FatherName:VISIBLE = no
                LC_FamilyName:VISIBLE = no.
      END.
      IF LL_Insured THEN DO:
         ASSIGN BRW_INS:TOOLTIP = "is Insured under...".
         OPEN QUERY BRW_INS
                FOR EACH INSURED WHERE INSURED.PIN = PERSONS.PIN NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY BRW_INS
                FOR EACH INSURED WHERE INSURED.PIN = ? NO-LOCK.
         ASSIGN BRW_INS:TOOLTIP = "Not Insured".
      END.
   END.
   ELSE DO:
      OPEN QUERY BRW_INS
             FOR EACH INSURED WHERE INSURED.PIN = ? NO-LOCK.
      ASSIGN BRW_INS:TOOLTIP = ""
             LC_Prof   = ""
             LC_IDCard = ""
             LC_FatherName:VISIBLE = no
             LC_FamilyName:VISIBLE = no
             LL_PHolder  = no
             LL_Insured  = no
             LL_Accounts = no.
      DISPLAY LL_PHolder LL_Insured LL_Accounts
         WITH FRAME HELP-FRAME.
   END.
   DISPLAY LC_Prof LC_IDCard
      WITH FRAME HELP-FRAME.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME lc_DOB
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lc_DOB HELP-WIN
ON VALUE-CHANGED OF lc_DOB IN FRAME HELP-FRAME /* Birthdate */
DO:
  Assign {&SELF-NAME}.
  IF NOT LC_DOB THEN DO:
     Assign DOB-Day:SENSITIVE        = no
            DOB-Month:SENSITIVE      = no
            DOB-Year:SENSITIVE       = no.
  END.
  ELSE DO:
     Assign DOB-Day:SENSITIVE        = yes
            DOB-Month:SENSITIVE      = yes
            DOB-Year:SENSITIVE       = yes.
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_FirstName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON END-ERROR OF LC_FirstName IN FRAME HELP-FRAME /* Firstname */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON LEAVE OF LC_FirstName IN FRAME HELP-FRAME /* Firstname */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FirstName HELP-WIN
ON RETURN OF LC_FirstName IN FRAME HELP-FRAME /* Firstname */
DO:
  Assign LC_FirstName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type HELP-WIN
ON VALUE-CHANGED OF LC_Type IN FRAME HELP-FRAME
DO:
   ASSIGN LC_Type.
   RUN SetEntityType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Accounts HELP-WIN
ON VALUE-CHANGED OF LL_Accounts IN FRAME HELP-FRAME /* Accounts */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Address HELP-WIN
ON VALUE-CHANGED OF LL_Address IN FRAME HELP-FRAME /* Show Policies */
DO:
   ASSIGN LL_Address.
   IF LL_Address THEN DO:
      BRW_INS:VISIBLE = yes.
      IF AVAILABLE PERSONS THEN
         ASSIGN BRW_INS:TOOLTIP = "Insured Under...".
      OPEN QUERY BRW_INS
             FOR EACH INSURED WHERE INSURED.PIN = PERSONS.PIN NO-LOCK.
   END.
   ELSE DO:
      BRW_INS:VISIBLE = no.
      OPEN QUERY BRW_INS
             FOR EACH INSURED WHERE INSURED.PIN = -1 NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Agent HELP-WIN
ON VALUE-CHANGED OF LL_Agent IN FRAME HELP-FRAME /* Agent */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_BlackListed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BlackListed HELP-WIN
ON RETURN OF LL_BlackListed IN FRAME HELP-FRAME /* Black Listed */
DO:
  {incl/tab-ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BlackListed HELP-WIN
ON VALUE-CHANGED OF LL_BlackListed IN FRAME HELP-FRAME /* Black Listed */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Doctor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Doctor HELP-WIN
ON VALUE-CHANGED OF LL_Doctor IN FRAME HELP-FRAME /* Doctor */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Insured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Insured HELP-WIN
ON VALUE-CHANGED OF LL_Insured IN FRAME HELP-FRAME /* Insured */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PHolder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PHolder HELP-WIN
ON VALUE-CHANGED OF LL_PHolder IN FRAME HELP-FRAME /* P/Holder */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRW_INS
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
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
  DISPLAY LC_FirstName LC_Father lc_DOB LL_Agent LL_Doctor LC_Family DOB-Day 
          DOB-Month DOB-Year LL_Address LL_BlackListed LC_Type LL_PHolder 
          LL_Insured LL_Accounts LC_FatherName LC_FamilyName LC_IDCard 
          lc_Editor_String LC_Prof 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE LC_FirstName B_Help B_NEW B_OK B_Cancel lc_DOB LL_Agent LL_Address 
         LL_BlackListed HELP-BRW BN-Finish LC_Type BRW_INS LL_PHolder 
         LL_Insured LL_Accounts lc_Editor_String 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  VIEW FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEntityType HELP-WIN 
PROCEDURE SetEntityType :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
  CASE LC_Type:
       WHEN "P" THEN LC_Criteria = "($M^$F)".
       WHEN "M" THEN LC_Criteria = "$M".
       WHEN "F" THEN LC_Criteria = "$F".
       WHEN "J" THEN LC_Criteria = "$J".
       WHEN "C" THEN LC_Criteria = "($B^$I^$G^$O)".
       WHEN "B" THEN LC_Criteria = "$B".
       WHEN "I" THEN LC_Criteria = "$I".
       WHEN "H" THEN LC_Criteria = "(($O #H) ^ (%A62*))".
       WHEN "G" THEN LC_Criteria = "$G".
       WHEN "O" THEN LC_Criteria = "$O".
       WHEN "#" THEN LC_Criteria = "".
  END CASE.

  IF INDEX("PMF", LC_Type) = 0 THEN DO:
     Assign LC_FirstName:LABEL = (IF LC_Type = "#" THEN "ID Card#" 
                                                   ELSE "&Token(s)")
            LL_Doctor:SCREEN-VALUE = "no"
            LL_Doctor:SENSITIVE = no
            LL_Doctor = no
            LC_DOB:SCREEN-VALUE = "no"
            LC_DOB:SENSITIVE = no
            DOB-Day:SENSITIVE = no
            DOB-Month:SENSITIVE = no
            DOB-Year:SENSITIVE = no
            LC_Father:SCREEN-VALUE = ""
            LC_Father:SENSITIVE = no
            LC_Family:SCREEN-VALUE = ""
            LC_Family:SENSITIVE = no.
  END.
  ELSE DO:
     Assign LC_FirstName:LABEL = "Firs&tname"
            LC_DOB:SENSITIVE = yes
            LC_DOB:SCREEN-VALUE = (IF LC_DOB THEN "yes" ELSE "no")
            LL_Doctor:SENSITIVE = yes
            LC_Father:SENSITIVE = yes
            LC_Family:SENSITIVE = yes
            DOB-Day:SENSITIVE   = LC_DOB
            DOB-Month:SENSITIVE = LC_DOB                        
            DOB-Year:SENSITIVE  = LC_DOB
            LC_Father:SCREEN-VALUE = LC_Father
            LC_Family:SCREEN-VALUE = LC_Family.
  END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame HELP-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   ASSIGN FRAME HELP-FRAME:TITLE = "Help on Persons (Physical and/or  Moral)"
          B_Help:TOOLTIP = "Get Help of Searching for Persons"
          LC_Type = "P"
          LC_DOB  = no
          LL_Agent = no
          LL_Doctor = no
          LL_BlackListed = no.
   IF P_DEFAULT <> "" THEN DO:
      IF NUM-ENTRIES(P_DEFAULT) = 1 THEN 
         ASSIGN LC_TYPE = SUBSTR(P_DEFAULT,1,1).
      ELSE DO:
         ASSIGN LC_TYPE   = SUBSTR(ENTRY(1, P_DEFAULT),1,1)
                LC_WORK   = ENTRY(2, P_DEFAULT)
                LL_AGENT  = (INDEX(LC_Work,"A") > 0)
                LL_DOCTOR = (INDEX(LC_WORK,"D") > 0)
                LL_BlackListed = (INDEX(LC_Work,"B") > 0).
      END.
   END.
     
   DISPLAY LC_Type 
           LL_Agent
           LL_Doctor
           LL_BlackListed
      WITH FRAME HELP-FRAME.
   RUN SetEntityType.
END.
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
DEF VAR LC_Tokens   AS CHAR NO-UNDO.
DEF VAR LC_First    AS CHAR NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR LC_CFamily  AS CHAR NO-UNDO.
DEF VAR LC_CFirst   AS CHAR NO-UNDO.

DO WITH FRAME HELP-FRAME:
  ASSIGN LC_CFamily = ""
         LC_CFirst  = ""
         LC_String  = "".

  IF INDEX("PMF", LC_Type) > 0 THEN DO:
     IF TRIM(LC_Family) <> "" THEN DO:
        Assign LC_First = LC_Family
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " ou ",  "^" )
               LC_First = REPLACE(LC_First, " and ", " " )
               LC_First = REPLACE(LC_First, " et ",  " " )
               LC_First = REPLACE(LC_First, "*", "* ")
               LC_First = REPLACE(LC_First, "!",  "^" )
               LC_First = REPLACE(LC_First, "|",  "^" )
               LC_First = REPLACE(LC_First, "^", " ^ ").
        RUN lib\AdjSTokn.p (LC_First, INPUT-OUTPUT LC_Tokens).
        ASSIGN LC_CFamily = LC_CFamily + " (".
        DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
           IF ENTRY(i, LC_Tokens, " ") = "^" 
              THEN LC_CFamily = LC_CFamily + " ^ ".
              ELSE LC_CFamily = LC_CFamily + " %3" + ENTRY(i, LC_Tokens, " ").
        END.
        ASSIGN LC_CFamily = LC_CFamily + ")".
     END.
     
     IF TRIM(LC_FirstName) <> "" THEN DO:
        Assign LC_First = LC_FirstName
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " ou ",  "^" )
               LC_First = REPLACE(LC_First, " and ", " " )
               LC_First = REPLACE(LC_First, " et ",  " " )
               LC_First = REPLACE(LC_First, "*", "* ")
               LC_First = REPLACE(LC_First, "!",  "^" )
               LC_First = REPLACE(LC_First, "|",  "^" )
               LC_First = REPLACE(LC_First, "^", " ^ ").
        RUN lib\AdjSTokn.p (LC_First, INPUT-OUTPUT LC_Tokens).
        ASSIGN LC_CFirst = LC_CFirst + " (".
        DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
           IF ENTRY(i, LC_Tokens, " ") = "^" 
              THEN LC_CFirst = LC_CFirst + " ^ ".
              ELSE LC_CFirst = LC_CFirst + " %1" + ENTRY(i, LC_Tokens, " ").
        END.
        ASSIGN LC_CFirst = LC_CFirst + ")".

        IF TRIM(LC_Father) <> "" THEN DO:
           Assign LC_First = LC_Father
                  LC_First = REPLACE(LC_First, " or ",  "^" )
                  LC_First = REPLACE(LC_First, " ou ",  "^" )
                  LC_First = REPLACE(LC_First, " and ", " " )
                  LC_First = REPLACE(LC_First, " et ",  " " )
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
           ASSIGN LC_String = LC_String + " ^%2_)".
        END.
     END.
     
     IF INDEX( LC_CFirst, "^") > 0 OR  INDEX( LC_CFAMILY, "^") = 0 THEN DO:
        LC_STRING = TRIM(LC_CFAMILY) + " " + TRIM(LC_CFIRST) + " " + TRIM(LC_STRING).
     END.   
     ELSE DO:
        LC_STRING = TRIM(LC_CFIRST) + " " + TRIM(LC_CFAMILY) + " " + TRIM(LC_STRING).
     END.

     IF LC_DOB THEN DO:
        IF DOB-Year > 0 THEN DO:
           LC_String = LC_String + " (%Y" + string(DOB-Year, "9999") + " ^%Y_)".
           IF DOB-Month > 0 THEN DO:
              LC_String = LC_String + " (%M" + string(DOB-Month, "99") + " ^%M_)".
              IF DOB-Day > 0 THEN 
                 LC_String = LC_String + " (%D" + string(DOB-Day, "99") + " ^%D_)".
           END.
        END.
        ELSE DO:
           IF DOB-Month > 0 THEN DO:
              LC_String = LC_String + " %M" + string(DOB-Month, "99").
              IF DOB-Day > 0 THEN 
                 LC_String = LC_String + " %D" + string(DOB-Day, "99").
           END.
        END.
     END.
  END.
  ELSE DO:
     IF TRIM(LC_FirstName) <> "" THEN DO:
        Assign LC_First = LC_FirstName
               LC_First = REPLACE(LC_First, " or ",  "^" )
               LC_First = REPLACE(LC_First, " ou ",  "^" )
               LC_First = REPLACE(LC_First, " and ", " " )
               LC_First = REPLACE(LC_First, " et ",  " " )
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


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetPolicyNo HELP-WIN 
FUNCTION GetPolicyNo RETURNS CHARACTER
  ( cProduct AS CHAR, iPolicyNo AS INT) :
  DEF VAR cPolicyNo  AS CHAR NO-UNDO.
  DEF VAR cStatus    AS CHAR NO-UNDO.

  IF cProduct = "_GR" THEN DO:
     FIND GROUPS WHERE GROUPS.Grp_SerNo = iPolicyNo NO-LOCK NO-ERROR.
     IF AVAILABLE GROUPS THEN DO:
        RUN lib\GetPName.p (GROUPS.PIN, no, OUTPUT cPolicyNo).
        IF GROUPS.Rec_Type = "0" THEN
           cPolicyNo = "Group/" + GROUPS.Group_ID + "/O - " + cPolicyNo.
        ELSE IF GROUPS.Rec_Type = "2" THEN
                cPolicyNo = "Grp/" + GROUPS.Group_ID + "/H - " + cPolicyNo.
             ELSE
                cPolicyNo = "Grp/" + GROUPS.Group_ID + " - " + cPolicyNo.
     END.
     ELSE DO:
        cPolicyNo = "Grp/**NotFound** - ".
     END.
  END.
  ELSE DO:
     cPolicyNo = cProduct + "/" + TRIM(STRING(iPolicyNo,">>>>>>>9")).
     FIND POLCOM WHERE POLCOM.Rec_Type = "1" 
                   AND POLCOM.Product  = cProduct
                   AND POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
     IF AVAILABLE POLCOM THEN DO:
        cPolicyNo = cPolicyNo + " - " + POLCOM.PolicyName.
     END.
     ELSE DO:
        FIND POLCOM WHERE POLCOM.Rec_Type = "2" 
                      AND POLCOM.Product  = cProduct
                      AND POLCOM.Policy_No = iPolicyNo NO-LOCK NO-ERROR.
        IF AVAILABLE POLCOM THEN DO:
           cPolicyNo = cPolicyNo + "/H - " + POLCOM.PolicyName.
        END.
        ELSE DO:
           cPolicyNo = cPolicyNo + POLCOM.PolicyName + "*** Policy Not Found! ***".
        END.
     END.
     IF AVAILABLE POLCOM THEN DO:
        RUN lib\GetFull.p ("_POL-STATUS",POLCOM.Status_Code, "0", no, OUTPUT cStatus).
        cPolicyNo = cPolicyNo + " (" + cStatus + ")".
     END.
  END.
  RETURN cPolicyNo.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


