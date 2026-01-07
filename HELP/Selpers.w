&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\SelPers.w
  Description:  Select a Persons from a Supplied List
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    PERSONS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    root\persons.w
&SCOPED-DEFINE MAIN-TABLE       PERSONS
&SCOPED-DEFINE MAIN-KEY         trim(string(PERSONS.PIN,"->>>>>>>9"))
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE Word_Index CONTAINS LC_LookFor
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False
&SCOPED-DEFINE PRE-RUN          SetFrame

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False    NO-UNDO.         /* DNC */
    DEF VAR P_Gender AS CHAR INIT "M"      NO-UNDO.
    DEF VAR P_First  AS CHAR INIT "Mike"   NO-UNDO.
    DEF VAR P_Father AS CHAR INIT "" NO-UNDO.
    DEF VAR P_Family AS CHAR INIT "Jamra"  NO-UNDO.
    DEF VAR P_Maiden AS CHAR NO-UNDO.
    DEF VAR P_Day    AS INT  NO-UNDO.
    DEF VAR P_Month  AS INT  NO-UNDO.
    DEF VAR P_Year   AS INT  INIT 1976 NO-UNDO.
    DEF VAR P_STRING AS CHAR INIT "%1Michel $M " NO-UNDO.
    DEF VAR P_RETURN AS CHAR INIT "0"  NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER WIN-Handle AS WIDGET-HANDLE NO-UNDO.
    DEF INPUT  PARAMETER P_NEW    AS LOG  NO-UNDO.       /* DNC */
    DEF INPUT  PARAMETER P_Gender AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_First  AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_Father AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_Family AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_Maiden AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_Day    AS INT  NO-UNDO.
    DEF INPUT  PARAMETER P_Month  AS INT  NO-UNDO.
    DEF INPUT  PARAMETER P_Year   AS INT  NO-UNDO.
    DEF INPUT  PARAMETER P_STRING AS CHAR NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.   /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR i            AS INT  NO-UNDO.
DEF VAR LI_inPIN     AS INT  NO-UNDO.
DEF VAR LC_PIN       AS CHAR NO-UNDO.
DEF VAR LI_PIN LIKE  PERSONS.PIN NO-UNDO.
DEF VAR LC_LookFor   AS CHAR NO-UNDO.
DEF VAR LC_OrgString AS CHAR NO-UNDO.
DEF VAR LL_FirstTime AS LOG  INIT yes NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME ADR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ADDRESS PERSONS

/* Definitions for BROWSE ADR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ADR-BRW ADDRESS.Adr_Seq ~
((IF (ADDRESS.CoName <> "") THEN ADDRESS.CoName +  " - " ELSE "") + ADDRESS.Adr_Line1 +  " -  "  + ADDRESS.Adr_Line2  +  " - "  + ADDRESS.Adr_Line3) ~
(ADDRESS.Adr_Line3 + " - Phones: " + ADDRESS.Adr_Phone[1] +  " - "  + ADDRESS.Adr_Phone[2] +  " - "  + ADDRESS.Adr_Phone[3]) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ADR-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-ADR-BRW
&Scoped-define OPEN-QUERY-ADR-BRW OPEN QUERY ADR-BRW FOR EACH ADDRESS ~
      WHERE ADDRESS.PIN = PERSONS.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ADR-BRW ADDRESS
&Scoped-define FIRST-TABLE-IN-QUERY-ADR-BRW ADDRESS


/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
(PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) ~
(IF (PERSONS.PIN = LI_inPIN) THEN (IF (LI_inPIN = - GI_UserNo) THEN ("Current") ELSE ("* " + Trim(STRING(PERSONS.PIN,">>>>>>9")))) ELSE (IF(PERSONS.PIN < 0) THEN "< New >" ELSE Trim(STRING(PERSONS.PIN,">>>>>>9")))) ~
PERSONS.Gender ~
(STRING (PERSONS.DOB_Day ,"zz") +  "/"   +  STRING (PERSONS.DOB_Month,"zz")  +  "/"  +  STRING(PERSONS.DOB_Year, "zzzz")) 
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
&Scoped-Define ENABLED-OBJECTS B_Cancel B_OK B_Help LL_Father LL_DOB ~
Bn_Search HELP-BRW LL_Gender ADR-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_FirstName LC_Father DOB-Day DOB-Month ~
DOB-Year LL_Father LL_DOB LC_Family LL_Gender LC_Type LC_Profession ~
LC_IDCard 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_FirstName LC_Father DOB-Day DOB-Month DOB-Year ~
LC_Family LC_Type LC_Profession LC_IDCard 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-HELP-BRW 
       MENU-ITEM m_SearchwithDOB LABEL "Search with &DOB"
       MENU-ITEM m_SearchwoDOB  LABEL "Search &w/o DOB"
       RULE
       MENU-ITEM m_SearchwithFatherName LABEL "Search with &Father Name"
       MENU-ITEM m_SearchwoFatherName LABEL "Search w/o Father &Name"
       RULE
       MENU-ITEM m_SearchwithGender LABEL "Search with &Gender"
       MENU-ITEM m_SearchwoGender LABEL "Search w/&o Gender".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Search 
     LABEL "&Search" 
     SIZE 17 BY 1.1 TOOLTIP "Start Search"
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT  NO-FOCUS
     LABEL "&Not Found - Assign New PIN":L 
     SIZE 31 BY 1.14 TOOLTIP "Press if Person is Not Found"
     BGCOLOR 8 FONT 4.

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

DEFINE BUTTON B_OK DEFAULT  NO-FOCUS
     LABEL "&Found":L 
     SIZE 11 BY 1.14 TOOLTIP "Press if Person was Found"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE DOB-Day AS INTEGER FORMAT "99/":U INITIAL 0 
     LABEL "DOB" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE DOB-Month AS INTEGER FORMAT "99/":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.6 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE DOB-Year AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.4 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Family AS CHARACTER FORMAT "X(256)":U 
     LABEL "Family" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 78.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Father AS CHARACTER FORMAT "X(80)":U 
     LABEL "Father" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 36 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FirstName AS CHARACTER FORMAT "X(256)":U 
     LABEL "1st Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 78.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IDCard AS CHARACTER FORMAT " X(256)":U 
     LABEL "Work Permit" 
      VIEW-AS TEXT 
     SIZE 39.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Profession AS CHARACTER FORMAT " X(256)":U 
     LABEL "Profession" 
      VIEW-AS TEXT 
     SIZE 62.8 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE IMAGE IMG-BlakListed
     FILENAME "icons\lighton":U
     SIZE 7.4 BY 1.76.

DEFINE VARIABLE LC_Type AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Male", "M",
"Female", "F",
"Joint", "J",
"Bank", "B",
"Insurance", "I",
"Hospital", "H",
"Holding", "G",
"Other Co.", "O"
     SIZE 13.4 BY 7.29 TOOLTIP "Gender of Person you're Looking for"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.4 BY 1.62.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17 BY 8.67.

DEFINE VARIABLE LL_DOB AS LOGICAL INITIAL no 
     LABEL "with &DOB" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .76 TOOLTIP "Search with/without DOB"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Father AS LOGICAL INITIAL yes 
     LABEL "with &Father" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY .76 TOOLTIP "Search with/without Father Name"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Gender AS LOGICAL INITIAL yes 
     LABEL "with &Gender" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .76 TOOLTIP "Search with/without Gender"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_IsBlackListed AS LOGICAL INITIAL no 
     LABEL "Is Blacklisted" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.4 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ADR-BRW FOR 
      ADDRESS SCROLLING.

DEFINE QUERY HELP-BRW FOR 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ADR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ADR-BRW HELP-WIN _STRUCTURED
  QUERY ADR-BRW NO-LOCK DISPLAY
      ADDRESS.Adr_Seq COLUMN-LABEL "No." COLUMN-FONT 4
      ((IF (ADDRESS.CoName <> "") THEN ADDRESS.CoName +  " - " ELSE "") + ADDRESS.Adr_Line1 +  " -  "  + ADDRESS.Adr_Line2  +  " - "  + ADDRESS.Adr_Line3) COLUMN-LABEL "Address" FORMAT "X(110)"
            COLUMN-FONT 4
      (ADDRESS.Adr_Line3 + " - Phones: " + ADDRESS.Adr_Phone[1] +  " - "  + ADDRESS.Adr_Phone[2] +  " - "  + ADDRESS.Adr_Phone[3]) COLUMN-LABEL "Address line 3 - Phones" FORMAT "X(115)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 124.4 BY 4.33
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Selected Person Addresses".

DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      (PERSONS.FirstName +  " "  + PERSONS.Father +  " " + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden + ")")) COLUMN-LABEL "Full Name" FORMAT "x(73)"
            COLUMN-FONT 4
      (IF (PERSONS.PIN = LI_inPIN) THEN (IF (LI_inPIN = - GI_UserNo) THEN ("Current") ELSE ("* " + Trim(STRING(PERSONS.PIN,">>>>>>9")))) ELSE (IF(PERSONS.PIN < 0) THEN "< New >" ELSE Trim(STRING(PERSONS.PIN,">>>>>>9")))) COLUMN-LABEL "PIN No (*)" FORMAT "X(8)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      PERSONS.Gender COLUMN-LABEL "Gn" FORMAT " X(1)" COLUMN-FONT 4
      (STRING (PERSONS.DOB_Day ,"zz") +  "/"   +  STRING (PERSONS.DOB_Month,"zz")  +  "/"  +  STRING(PERSONS.DOB_Year, "zzzz")) COLUMN-LABEL "Date of birth" FORMAT "x(10)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 107 BY 8.67
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Person you're looking for - Right-Click for Options".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_Cancel AT ROW 20.29 COL 81.2 HELP
          "Press this Button to indicate that Entity was NOT FOUND"
     B_OK AT ROW 20.29 COL 114 HELP
          "Press this Button to indicate that you have FOUND the Entity"
     B_NEW AT ROW 1.05 COL 109.2 HELP
          "Add a New User"
     B_Help AT ROW 1.05 COL 119.4 HELP
          "Help"
     LC_FirstName AT ROW 1.14 COL 28.6 COLON-ALIGNED HELP
          "Enter tokens to search for" DEBLANK  AUTO-RETURN 
     LC_Father AT ROW 2.29 COL 28.6 COLON-ALIGNED HELP
          "Father name tokens" DEBLANK  AUTO-RETURN 
     DOB-Day AT ROW 2.29 COL 87.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     DOB-Month AT ROW 2.29 COL 93.2 COLON-ALIGNED HELP
          "Enter Month of Birth" NO-LABEL DEBLANK  AUTO-RETURN 
     DOB-Year AT ROW 2.29 COL 99.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LL_Father AT ROW 2.48 COL 67.2
     LL_DOB AT ROW 2.48 COL 109.2
     LC_Family AT ROW 3.38 COL 28.6 COLON-ALIGNED HELP
          "Family Name Tokens" DEBLANK  AUTO-RETURN 
     Bn_Search AT ROW 3.38 COL 109
     HELP-BRW AT ROW 4.57 COL 1.6
     LL_Gender AT ROW 4.76 COL 109.6
     LC_Type AT ROW 5.71 COL 110.4 NO-LABEL
     ADR-BRW AT ROW 13.43 COL 1.6
     LL_IsBlackListed AT ROW 17.91 COL 93.6
     LC_Profession AT ROW 17.91 COL 16 COLON-ALIGNED
     LC_IDCard AT ROW 18.57 COL 16 COLON-ALIGNED
     RECT-16 AT ROW 20.05 COL 80.6
     "(*) - a * or Current = the PIN you're working with," VIEW-AS TEXT
          SIZE 45.6 BY .62 AT ROW 20 COL 8.8
          FGCOLOR 4 FONT 4
     "Looking for" VIEW-AS TEXT
          SIZE 16.2 BY .95 AT ROW 1.14 COL 1.2
          FGCOLOR 0 FONT 23
     RECT-7 AT ROW 4.57 COL 109
     "- <New> = Entity being added by another user." VIEW-AS TEXT
          SIZE 45.4 BY .62 AT ROW 20.76 COL 11.4
          FGCOLOR 4 FONT 4
     "[ Not Found ] to create a new PIN." VIEW-AS TEXT
          SIZE 32.6 BY .62 AT ROW 19.29 COL 47.8
          FGCOLOR 4 FONT 4
     IMG-BlakListed AT ROW 17.86 COL 117.6
     "Select Entity and Press [ Found ] if so, or" VIEW-AS TEXT
          SIZE 39.2 BY .62 AT ROW 19.29 COL 8.6
          FGCOLOR 4 FONT 4
     "Note:" VIEW-AS TEXT
          SIZE 5.8 BY .62 AT ROW 19.29 COL 2.4
          FGCOLOR 4 FONT 4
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
         TITLE              = "Looking for Duplicate Entities"
         COLUMN             = 19.2
         ROW                = 3.19
         HEIGHT             = 20.86
         WIDTH              = 126.4
         MAX-HEIGHT         = 20.86
         MAX-WIDTH          = 126.4
         VIRTUAL-HEIGHT     = 20.86
         VIRTUAL-WIDTH      = 126.4
         RESIZE             = yes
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
   FRAME-NAME Size-to-Fit                                               */
/* BROWSE-TAB HELP-BRW Bn_Search HELP-FRAME */
/* BROWSE-TAB ADR-BRW LC_Type HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR BUTTON B_NEW IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_NEW:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN DOB-Day IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN DOB-Month IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN DOB-Year IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       HELP-BRW:POPUP-MENU IN FRAME HELP-FRAME         = MENU POPUP-MENU-HELP-BRW:HANDLE.

/* SETTINGS FOR IMAGE IMG-BlakListed IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       IMG-BlakListed:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Family IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Father IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_FirstName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_IDCard IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Profession IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET LC_Type IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_IsBlackListed IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_IsBlackListed:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ADR-BRW
/* Query rebuild information for BROWSE ADR-BRW
     _TblList          = "ims.ADDRESS"
     _Options          = "NO-LOCK"
     _Where[1]         = "ADDRESS.PIN = PERSONS.PIN"
     _FldNameList[1]   > ims.ADDRESS.Adr_Seq
"ADDRESS.Adr_Seq" "No." ? "integer" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"((IF (ADDRESS.CoName <> """") THEN ADDRESS.CoName +  "" - "" ELSE """") + ADDRESS.Adr_Line1 +  "" -  ""  + ADDRESS.Adr_Line2  +  "" - ""  + ADDRESS.Adr_Line3)" "Address" "X(110)" ? ? ? 4 ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"(ADDRESS.Adr_Line3 + "" - Phones: "" + ADDRESS.Adr_Phone[1] +  "" - ""  + ADDRESS.Adr_Phone[2] +  "" - ""  + ADDRESS.Adr_Phone[3])" "Address line 3 - Phones" "X(115)" ? ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE ADR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.PERSONS"
     _Options          = "NO-LOCK"
     _Where[1]         = "PERSONS.Word_index CONTAINS lc_LookFor"
     _FldNameList[1]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" "" + PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + PERSONS.Maiden + "")""))" "Full Name" "x(73)" ? ? ? 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(IF (PERSONS.PIN = LI_inPIN) THEN (IF (LI_inPIN = - GI_UserNo) THEN (""Current"") ELSE (""* "" + Trim(STRING(PERSONS.PIN,"">>>>>>9"")))) ELSE (IF(PERSONS.PIN < 0) THEN ""< New >"" ELSE Trim(STRING(PERSONS.PIN,"">>>>>>9""))))" "PIN No (*)" "X(8)" ? ? 4 4 ? ? ? no ?
     _FldNameList[3]   > ims.PERSONS.Gender
"PERSONS.Gender" "Gn" " X(1)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"(STRING (PERSONS.DOB_Day ,""zz"") +  ""/""   +  STRING (PERSONS.DOB_Month,""zz"")  +  ""/""  +  STRING(PERSONS.DOB_Year, ""zzzz""))" "Date of birth" "x(10)" ? ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME HELP-FRAME
/* Query rebuild information for FRAME HELP-FRAME
     _Query            is NOT OPENED
*/  /* FRAME HELP-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-WIN HELP-WIN
ON WINDOW-CLOSE OF HELP-WIN /* Looking for Duplicate Entities */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Search HELP-WIN
ON CHOOSE OF Bn_Search IN FRAME HELP-FRAME /* Search */
DO:
   ASSIGN LL_Father
          LL_DOB
          LL_Gender.
   IF LL_DOB AND 
      (P_Day = 0 AND P_Month = 0 AND P_Year = 0) THEN DO:
      MESSAGE "Originally No Date of Birth is Available" SKIP
              "So, Data of Birth is already Disabled!"
         VIEW-AS ALERT-BOX INFORMATION.
      ASSIGN LL_DOB = no.
      DISPLAY LL_DOB.
   END.
   IF LL_Father AND 
     (P_Father = "") THEN DO:
      MESSAGE "Originally No Father Name is Available" SKIP
              "So, Father Name is already Disabled!"
         VIEW-AS ALERT-BOX INFORMATION.
      ASSIGN LL_Father = no.
      DISPLAY LL_Father.
   END.

   RUN OpenQuery.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Not Found - Assign New PIN */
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


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Found */
DO:
  APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
DO:
   {help\FH-Deflt.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON END-ERROR OF HELP-BRW IN FRAME HELP-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
  IF AVAILABLE PERSONS THEN DO WITH FRAME HELP-FRAME:
     IF INDEX("MF", PERSONS.Gender) > 0 THEN DO:
        ASSIGN LC_Profession:LABEL = "Profession".
        IF PERSONS.ID_Type <> "" and MINIMUM(INTEGER(PERSONS.ID_Type),4) > 0 then 
           LC_IDCard:LABEL     =  ENTRY(MINIMUM(INTEGER(PERSONS.ID_Type), 4),"Citizenship,Work Permit,Passport,Other ID") .
        else 
           LC_IDCard:LABEL     = "Identity".
        ASSIGN  LC_IDCard           = PERSONS.ID_Card.
        IF PERSONS.Prof_Code = 0 THEN
           ASSIGN LC_Profession = "Unknown".
        ELSE
           RUN lib\GetProf.p (PERSONS.Prof_Code, no, OUTPUT LC_Profession).
           LC_Profession = ENTRY(1,LC_Profession).
     END.
     ELSE DO:
        ASSIGN LC_Profession:LABEL = "Activity"
               LC_IDCard:LABEL     = "Register"
               LC_IDCard           = PERSONS.ID_Card.
        IF PERSONS.BA_Code = "" THEN
           ASSIGN LC_Profession = "Unknown".
        ELSE
           RUN lib\GetFull.p("Activity", PERSONS.BA_Code, "0", no,
                              OUTPUT LC_Profession).
     END.
     LL_IsBlackListed = (PERSONS.Status_Code = "8") OR (INDEX(PERSONS.Word_Index, " #B ") > 0).
     IF LL_IsBlackListed THEN DO:
        DISPLAY LL_IsBlackListed IMG-BlakListed.
        ENABLE  LL_IsBlackListed.
     END.
     ELSE DO:
        IF IMG-BlakListed:VISIBLE THEN
           HIDE LL_IsBlackListed IMG-BlakListed.
     END.
     OPEN QUERY ADR-BRW
            FOR EACH ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN NO-LOCK.
     DISPLAY ADR-BRW
             LC_Profession
             LC_IDCard
        WITH FRAME HELP-FRAME.
     IF (PERSONS.PIN = - GI_UserNo) THEN
        DISABLE B_OK WITH FRAME HELP-FRAME.
     ELSE
        ENABLE  B_OK WITH FRAME HELP-FRAME.
  END.
  ELSE DO WITH FRAME HELP-FRAME:
     OPEN QUERY ADR-BRW
            FOR EACH ADDRESS WHERE ADDRESS.PIN = ? NO-LOCK.     
     HIDE LL_IsBlackListed IMG-BlakListed.
     ASSIGN ADR-BRW:VISIBLE = no
            LC_Profession:VISIBLE = no
            LC_IDCard:VISIBLE = no.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_IsBlackListed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_IsBlackListed HELP-WIN
ON VALUE-CHANGED OF LL_IsBlackListed IN FRAME HELP-FRAME /* Is Blacklisted */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SearchwithDOB
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SearchwithDOB HELP-WIN
ON CHOOSE OF MENU-ITEM m_SearchwithDOB /* Search with DOB */
DO:
   IF LL_DOB:SENSITIVE IN FRAME HELP-FRAME THEN DO:
      ASSIGN LL_DOB = yes.
      DISPLAY LL_DOB WITH FRAME HELP-FRAME.
      RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SearchwithFatherName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SearchwithFatherName HELP-WIN
ON CHOOSE OF MENU-ITEM m_SearchwithFatherName /* Search with Father Name */
DO:
   IF LL_Father:SENSITIVE IN FRAME HELP-FRAME THEN DO:
      ASSIGN LL_Father = yes.
      DISPLAY LL_Father WITH FRAME HELP-FRAME.
      RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SearchwithGender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SearchwithGender HELP-WIN
ON CHOOSE OF MENU-ITEM m_SearchwithGender /* Search with Gender */
DO:
   ASSIGN LL_Gender = yes.
   DISPLAY LL_Gender WITH FRAME HELP-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SearchwoDOB
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SearchwoDOB HELP-WIN
ON CHOOSE OF MENU-ITEM m_SearchwoDOB /* Search w/o DOB */
DO:
   IF LL_DOB:SENSITIVE IN FRAME HELP-FRAME THEN DO:
      ASSIGN LL_DOB = no.
      DISPLAY LL_DOB WITH FRAME HELP-FRAME.
      RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SearchwoFatherName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SearchwoFatherName HELP-WIN
ON CHOOSE OF MENU-ITEM m_SearchwoFatherName /* Search w/o Father Name */
DO:
   IF LL_Father:SENSITIVE IN FRAME HELP-FRAME THEN DO:
      ASSIGN LL_Father = no.
      DISPLAY LL_Father WITH FRAME HELP-FRAME.
      RUN OpenQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SearchwoGender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SearchwoGender HELP-WIN
ON CHOOSE OF MENU-ITEM m_SearchwoGender /* Search w/o Gender */
DO:
   ASSIGN LL_Gender = no.
   DISPLAY LL_Gender WITH FRAME HELP-FRAME.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ADR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN HELP-WIN:STATUS-AREA-FONT   = 4
       HELP-BRW:NUM-LOCKED-COLUMNS = 1
       LI_InPIN = INTEGER(P_RETURN)
       P_RETURN = ""
       LC_OrgString = P_String.
IF INDEX("MF", P_Gender) > 0 THEN DO:
   Assign LC_FirstName = P_First
          LC_Father = P_Father
          LC_Family = P_Family + (IF P_Maiden <> "" THEN " OR " + P_Maiden ELSE "")
          DOB-Day   = P_Day
          DOB-Month = P_Month
          DOB-Year  = P_Year
          LC_Type   = P_Gender
          LL_DOB    = (P_Year > 0)
          LL_Father = (P_Father <> "").
END.
ELSE DO:
   Assign LC_FirstName:LABEL = "Name"
          LC_FirstName = P_First
          LC_Father = ""
          LC_Family    = P_Maiden
          DOB-Day   = 0
          DOB-Month = 0
          DOB-Year  = 0
          LC_Type   = P_Gender
          LL_DOB    = no
          LL_Father = no.
END.

RUN MakeString.

{help\DFHMainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Adjust_Token HELP-WIN 
PROCEDURE Adjust_Token :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{\dqprog\lib\AdjToken.i}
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
  DISPLAY LC_FirstName LC_Father DOB-Day DOB-Month DOB-Year LL_Father LL_DOB 
          LC_Family LL_Gender LC_Type LC_Profession LC_IDCard 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_Cancel B_OK B_Help LL_Father LL_DOB Bn_Search HELP-BRW LL_Gender 
         ADR-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MakeString HELP-WIN 
PROCEDURE MakeString :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Criteria    AS CHAR   NO-UNDO.
DEF VAR LC_String      AS CHAR   NO-UNDO.
DEF VAR LC_DOBStr      AS CHAR   NO-UNDO.
DEF VAR LC_Result      AS CHAR   NO-UNDO.
DEF VAR LC_Family      AS CHAR   NO-UNDO.
DEF VAR LC_First       AS CHAR   NO-UNDO.

DO WITH FRAME HELP-FRAME:
   ASSIGN LC_Criteria = ""
          LC_String   = ""
          LC_Family   = ""
          LC_First    = ""
          LC_DOBStr   = "".

   IF LL_Gender THEN DO:
      CASE P_Gender:
           WHEN "M" THEN LC_Criteria = "$M".
           WHEN "F" THEN LC_Criteria = "$F".
           WHEN "J" THEN LC_Criteria = "$J".
           WHEN "B" THEN LC_Criteria = "$B".
           WHEN "I" THEN LC_Criteria = "$I".
           WHEN "H" THEN LC_Criteria = "($O #H)".
           WHEN "G" THEN LC_Criteria = "$G".
           WHEN "O" THEN LC_Criteria = "$O".
      END CASE.
   END.

  IF INDEX("MF", P_Gender) > 0 THEN DO:

     RUN Adjust_Token (P_Family, " %3", OUTPUT LC_Result).
     IF LC_Result <> "" THEN DO:
        Assign LC_Family = LC_Family + "(" + LC_Result.
        RUN Adjust_Token (P_Maiden, " %3", OUTPUT LC_Result).
        IF LC_Result <> ""
           THEN Assign LC_Family = LC_Family + "^(" + LC_Result + ")".
        Assign LC_Family = LC_Family + ")".
     END.

     IF TRIM(P_First) <> "" THEN DO:
        RUN Adjust_Token (P_First, " %1", OUTPUT LC_Result).
        IF LC_Result <> "" THEN DO:
           Assign LC_First = LC_First + "(" + LC_Result + ")".
           IF LL_Father THEN DO:
              RUN Adjust_Token (P_Father, " %2", OUTPUT LC_Result).
              IF LC_Result <> "" 
                 THEN Assign LC_String = LC_String + "(" + LC_Result + " ^ %2_)".
           END.
        END.
     END.   

     IF INDEX( LC_First, "^") > 0 OR  INDEX( LC_FAMILY, "^") = 0 THEN DO:
        LC_STRING = TRIM(LC_FAMILY) + " " + TRIM(LC_FIRST) + " " + TRIM(LC_STRING).
     END.   
     ELSE DO:
        LC_STRING = TRIM(LC_FIRST) + " " + TRIM(LC_FAMILY) + " " + TRIM(LC_STRING).
     END.

     IF LL_Gender THEN
        ASSIGN LC_String = LC_Criteria + " " + LC_String.
     
     IF P_Year > 0 THEN DO:
        LC_DOBStr = LC_DOBStr + " (%Y" + string(P_Year, "9999") + " ^%Y_)".
        IF P_Month > 0 THEN DO:
           LC_DOBStr = LC_DOBStr + " (%M" + string(P_Month, "99") + " ^%M_)".
           IF P_Day > 0 THEN 
              LC_DOBStr = LC_DOBStr + " (%D" + string(P_Day, "99") + " ^%D_)".
        END.
     END.
     
     IF LL_DOB THEN 
        LC_String = LC_String + LC_DOBStr.
  END.
  ELSE DO:
     RUN Adjust_Token (P_First + " " + P_Maiden, " %1", OUTPUT LC_Result).
     IF LC_Result <> "" 
        THEN Assign LC_String = LC_String + "(" + LC_Result + ")".
  END.

  LC_LookFor = LC_String.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery HELP-WIN 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
-----------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   RUN MakeString.
   OPEN QUERY HELP-BRW
          FOR EACH PERSONS WHERE Word_Index CONTAINS LC_LookFor NO-LOCK.
   APPLY "ENTRY" TO HELP-BRW.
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
   IF INDEX("MF", P_Gender) > 0 THEN
      ASSIGN LL_DOB:SENSITIVE    = LL_DOB
             LL_Father:SENSITIVE = LL_Father.
   ELSE
      ASSIGN LL_DOB:SENSITIVE    = no
             LL_Father:SENSITIVE = no.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


