&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolSpcl.w
 Description: Policy Special Conditions, Clauses, Exclusions, and
              Beneficiary and Miscellaneous Notes
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLSPCL
&SCOPED-DEFINE MAIN-TABLE       POLSPCL
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE RETURN-LIST      CB_RecType, LL_UserDefined, LI_View
&SCOPED-DEFINE MAIN-BROWSE      SPCL-BRW
&SCOPED-DEFINE CHILD-TABLE      POLSPCL
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE MAX-CHAR-SIZE    9900
&SCOPED-DEFINE MAX-NBR-LINES    200

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR lMainFleet AS LOG  NO-UNDO.
 DEF SHARED VAR lFleetMbr  AS LOG  NO-UNDO.
/*  DEF SHARED VAR cFleetMain AS CHAR NO-UNDO. */
/*  DEF SHARED VAR cFleetStr  AS CHAR NO-UNDO. */
DEF SHARED VAR cFleetMain AS CHAR NO-UNDO.
DEF SHARED VAR iFleetStrNo AS INT NO-UNDO.
 DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
 DEF INPUT PARAMETER P_Action   AS CHAR NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR lMainFleet     AS LOG              NO-UNDO.
 DEF VAR lFleetMbr      AS LOG              NO-UNDO.
 DEF VAR cFleetMain     AS CHAR             NO-UNDO.
 DEF VAR IFleetStrNo    AS INT              NO-UNDO.
 DEF VAR ENTITY-RECID   AS RECID            NO-UNDO.
 DEF VAR P_Action       AS CHAR INIT "edit" NO-UNDO.
 
 FIND FIRST POLCOM WHERE /* POLCOM.Rec_Type = "0"
                     AND POLCOM.Product = "MAR" */
                     POLCOM.Pol_SerNo = 130484 NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
 FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
 FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
&ENDIF

DEF VAR LL_EditIssued  AS LOG  NO-UNDO.

DEF BUFFER CHILD-BUFFER  FOR   POLSPCL.

DEF VAR POLSPCL-RECID AS RECID NO-UNDO.
DEF VAR LI_RecType    AS INT   NO-UNDO.
DEF VAR LC_RecType    AS CHAR  NO-UNDO.
DEF VAR LC_Action     AS CHAR  NO-UNDO.
DEF VAR LC_FColors    AS CHAR  NO-UNDO.
DEF VAR LC_FromType   AS CHAR  NO-UNDO.
DEF VAR LC_ToType     AS CHAR  NO-UNDO.
DEF VAR LL_NotesError AS LOG   NO-UNDO.
DEF VAR LC_Signature  AS CHAR  NO-UNDO.
DEF VAR LI_Attempts   AS INT   NO-UNDO.
DEF VAR LL_Proposal   AS LOG   NO-UNDO.
DEF VAR LC_FilesLoc   AS CHAR  NO-UNDO.
DEF VAR LC_Reminder   AS CHAR  NO-UNDO.
DEF VAR LL_ENABLEEDIT AS LOG   NO-UNDO.
DEF VAR LL_Protected  AS LOG   NO-UNDO.
DEF VAR LL_Carla      AS LOG   NO-UNDO. /* TO ELIMINATE ONCE ADIR LIFE PRODUCTION
                                           OF AUGUST 1999 HAS BEEN CORRECTED
                                           WAIT FOR CARLA ABDO TO APPROVE IT */
DEF VAR cHide AS CHAR NO-UNDO.
DEF VAR LL_UWNoteType AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME SPCL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLSPCL

/* Definitions for BROWSE SPCL-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-SPCL-BRW ~
GetComponentName(POLSPCL.RecType, POLSPCL.RecNo, POLSPCL.UserDefined) ~
POLSPCL.RecNo ~
(IF (POLSPCL.UserDefined) THEN ( IF (POLSPCL.RecType =  "9" ) THEN ("Errors") ELSE (IF POLSPCL.RecNo = 0 THEN (IF POLSPCL.RecType = "E" THEN "Text" ELSE "Reminder")  ELSE "User Def.")) ELSE ("List")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SPCL-BRW 
&Scoped-define QUERY-STRING-SPCL-BRW FOR EACH POLSPCL ~
      WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLSPCL.RecType >= LC_FromType ~
 AND POLSPCL.RecType <= LC_ToType ~
 AND INDEX(cHide,POLSPCL.RecType) = 0 NO-LOCK
&Scoped-define OPEN-QUERY-SPCL-BRW OPEN QUERY SPCL-BRW FOR EACH POLSPCL ~
      WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLSPCL.RecType >= LC_FromType ~
 AND POLSPCL.RecType <= LC_ToType ~
 AND INDEX(cHide,POLSPCL.RecType) = 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SPCL-BRW POLSPCL
&Scoped-define FIRST-TABLE-IN-QUERY-SPCL-BRW POLSPCL


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-SPCL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LL_Renewal LL_Amendment B_Edit B_Delete ~
B_Reports B_Help B_Done CB_RecType SPCL-BRW Bn_Select LI_View LC_Notes 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product ~
POLCOM.Proposal POLCOM.Inception POLCOM.Expiry POLCOM.Und_Yr 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LL_Renewal LL_ShowErrors LL_Amendment ~
CB_RecType LI_RecNo LL_UserDefined LC_Warning LC_Status LC_Name LC_Notes ~
LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName LC_CurCode 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Status LI_PIN LC_PINName POLCOM.Policy_No ~
POLCOM.Product LC_Product POLCOM.Proposal LI_Insured LC_InsuredName ~
POLCOM.Inception LC_CurCode POLCOM.Expiry POLCOM.Und_Yr 
&Scoped-define List-2 CB_RecType 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetComponentName MAIN-WIN 
FUNCTION GetComponentName RETURNS CHARACTER
  ( cType AS CHAR, iRecNo AS INT, UserDef AS LOG)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-LC_Notes 
       MENU-ITEM m_PrintNote    LABEL "Print Text"    
       RULE
       MENU-ITEM m_Save         LABEL "Save"          
       MENU-ITEM m_Cancel       LABEL "Cancel"        
       RULE
       MENU-ITEM m_ClearText    LABEL "Clear Text"    
       RULE
       MENU-ITEM m_LoadFile     LABEL "Load File..."  
       MENU-ITEM m_Appendfile   LABEL "Append file..."
       MENU-ITEM m_Saveas       LABEL "Save as..."    .

DEFINE MENU POPUP-MENU-SPCL-BRW 
       MENU-ITEM m_Print        LABEL "Print"         .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AppendUserText 
     LABEL "Append File..." 
     SIZE 17.2 BY 1.14 TOOLTIP "Append User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_LoadUserText 
     LABEL "Load File..." 
     SIZE 17.2 BY 1.14 TOOLTIP "Load User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_SaveUserText 
     LABEL "Save File..." 
     SIZE 17.2 BY 1.14 TOOLTIP "Load User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_Select 
     LABEL "Select...":L 
     SIZE 12 BY 1.14 TOOLTIP "Update Components List"
     FONT 4.

DEFINE BUTTON Bn_SpellCheck 
     IMAGE-UP FILE "icons\spellcku":U
     IMAGE-INSENSITIVE FILE "icons\spellcki":U NO-FOCUS
     LABEL "Spell Check" 
     SIZE 5.6 BY 1.24 TOOLTIP "Spell Check"
     FONT 4.

DEFINE BUTTON Btn_Sign 
     IMAGE-UP FILE "icons\write":U
     LABEL "&Sign":L 
     SIZE 7.2 BY 1.62 TOOLTIP "Press her to Sign"
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_u":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "icons\cross":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Cancel".

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Reminder 
     IMAGE-UP FILE "icons\bell":U
     LABEL "Reminder" 
     SIZE 7.2 BY 1.62 TOOLTIP "Remind me on Renewal".

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Report":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\check":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save".

DEFINE VARIABLE CB_RecType AS CHARACTER FORMAT "X(20)":U 
     LABEL "Component" 
     VIEW-AS COMBO-BOX INNER-LINES 10
     LIST-ITEMS "Special Condition","Special Clause","Exclusion","Payment Note","Medical Note","U/w Note","Special Provision","Beneficiary","*** ERRORS ***","Other Notes" 
     DROP-DOWN-LIST
     SIZE 31.6 BY 1 TOOLTIP "Select Component type"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 107.4 BY 4.76
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 31.4 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 56.8 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(90)":U 
     LABEL "Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 114 BY 1.05 TOOLTIP "Selected Component Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 60.8 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 60.8 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 41.8 BY 1.33
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Warning AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 41.8 BY 1.14
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Insured PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_RecNo AS INTEGER FORMAT ">,>>9" INITIAL 0 
     LABEL "Rec#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.8 BY 1
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_View AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Component Notes", 1,
"English Details", 2,
"French Details", 3,
"Arabic Details", 4
     SIZE 21 BY 4.19 TOOLTIP "Select what to see"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.6 BY 1.67.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 87.6 BY 1.67.

DEFINE RECTANGLE RECT-69
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 53.8 BY 8.91.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 2.05.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.6 BY 3.57.

DEFINE RECTANGLE RECT-96
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.4 BY 5.62.

DEFINE VARIABLE SEL-Notes AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 33.6 BY 8.71 TOOLTIP "Components List"
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.8 BY .62
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 52.2 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Reminder AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.2 BY .81 TOOLTIP "Reminder"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 13 BY .62
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ShowErrors AS LOGICAL INITIAL no 
     LABEL "Errors Only":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY .86 TOOLTIP "Show Errors Only"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_UserDefined AS LOGICAL INITIAL no 
     LABEL "User defined":L 
     VIEW-AS TOGGLE-BOX
     SIZE 21.2 BY 1.05 TOOLTIP "User Defined Component?"
     FGCOLOR 1 FONT 23.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY SPCL-BRW FOR 
      POLSPCL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE SPCL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SPCL-BRW MAIN-WIN _STRUCTURED
  QUERY SPCL-BRW NO-LOCK DISPLAY
      GetComponentName(POLSPCL.RecType, POLSPCL.RecNo, POLSPCL.UserDefined) COLUMN-LABEL "Record type" FORMAT "X(13)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      POLSPCL.RecNo FORMAT ">>>9":U COLUMN-FGCOLOR 4
      (IF (POLSPCL.UserDefined) THEN ( IF (POLSPCL.RecType =  "9" ) THEN ("Errors") ELSE (IF POLSPCL.RecNo = 0 THEN (IF POLSPCL.RecType = "E" THEN "Text" ELSE "Reminder")  ELSE "User Def.")) ELSE ("List")) COLUMN-LABEL "Contents" FORMAT "X(8)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 35.2 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_SpellCheck AT ROW 18.71 COL 112.8 HELP
          "Spell Check"
     POLCOM.Rec_Type AT ROW 1.38 COL 83.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.8 BY 3.14 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     POLCOM.OldSystem AT ROW 3.29 COL 66.6
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .62 TOOLTIP "Old System Record?"
          FGCOLOR 3 FONT 4
     POLCOM.Src_of_Bus AT ROW 4.57 COL 4.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.2 BY 1.57 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     LL_Renewal AT ROW 4.62 COL 19.2 HELP
          "Renewal?"
     LL_ShowErrors AT ROW 5.29 COL 38.6
     LL_FleetPolicy AT ROW 5.29 COL 72.6
     LL_Amendment AT ROW 5.38 COL 19.2 HELP
          "Amendment?"
     B_Add AT ROW 6.43 COL 3.2 HELP
          "Add a New Record"
     B_Edit AT ROW 6.43 COL 9.2 HELP
          "Modify Selected Record"
     B_Delete AT ROW 6.43 COL 14.8 HELP
          "Delete Selected Record"
     B_Reports AT ROW 6.43 COL 20.4 HELP
          "Print Components"
     B_Help AT ROW 6.43 COL 26 HELP
          "Get Help"
     B_Done AT ROW 6.43 COL 31.6 HELP
          "Done"
     CB_RecType AT ROW 6.57 COL 52 COLON-ALIGNED HELP
          "Select Component type"
     LI_RecNo AT ROW 6.62 COL 91.8 COLON-ALIGNED AUTO-RETURN 
     LL_UserDefined AT ROW 6.62 COL 102.8 HELP
          "Check to enter Note"
     SPCL-BRW AT ROW 8 COL 2.4 HELP
          "Policy Special Conditions, Clauses, Exclusions, etc..."
     SEL-Notes AT ROW 8 COL 38.6 HELP
          "Selected Notes" NO-LABEL
     Bn_Select AT ROW 8.05 COL 74.2 HELP
          "Select Option"
     B_Reminder AT ROW 8.05 COL 99.2 HELP
          "Enter Renewal Reminder Note"
     Bn_LoadUserText AT ROW 8.05 COL 107 HELP
          "Load User-Defined Text File"
     LL_Reminder AT ROW 8.38 COL 95.6
     Bn_AppendUserText AT ROW 9.24 COL 107 HELP
          "Append User-Defined Text File"
     LI_View AT ROW 9.38 COL 74 HELP
          "Select what to View" NO-LABEL
     Bn_SaveUserText AT ROW 10.48 COL 107 HELP
          "Save User-Defined Text File"
     Btn_Sign AT ROW 12.19 COL 117 HELP
          "Sign to Issue Policy/Endorsement"
     LC_Warning AT ROW 13.91 COL 80.2 COLON-ALIGNED NO-LABEL
     LC_Status AT ROW 15.1 COL 80.2 COLON-ALIGNED NO-LABEL
     LC_Name AT ROW 16.86 COL 8 COLON-ALIGNED
     LC_Notes AT ROW 18.71 COL 3.8 HELP
          "Note Details" NO-LABEL
     B_Save AT ROW 22.24 COL 112.8 HELP
          "Save Data"
     B_Cancel AT ROW 22.24 COL 118.8 HELP
          "Cancel"
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 20.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 103.8 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 117.2 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.81 COL 9.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.8 BY 23
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_Product AT ROW 1.81 COL 20.8 NO-LABEL
     POLCOM.Proposal AT ROW 1.81 COL 109.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.48 COL 9.4 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 24.8 NO-LABEL
     POLCOM.Inception AT ROW 2.62 COL 109.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception date"
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 3.14 COL 9.4 COLON-ALIGNED
     POLCOM.Expiry AT ROW 3.29 COL 109.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Und_Yr AT ROW 3.95 COL 109.8 COLON-ALIGNED
          LABEL "U/year" FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RECT-69 AT ROW 7.81 COL 72.4
     RECT-68 AT ROW 6.24 COL 38.6
     RECT-73 AT ROW 4.29 COL 2.4
     RECT-96 AT ROW 18.24 COL 2.4
     RECT-67 AT ROW 6.24 COL 2.4
     RECT-74 AT ROW 1.14 COL 82.8
     " Note" VIEW-AS TEXT
          SIZE 6.4 BY .62 AT ROW 17.95 COL 3.8
          FONT 4
     " Source" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 3.95 COL 3.4
          FONT 4
     "Status:" VIEW-AS TEXT
          SIZE 7.8 BY .71 AT ROW 15.43 COL 73.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.8 BY 23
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
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Policy Components"
         COLUMN             = 13.4
         ROW                = 3.24
         HEIGHT             = 23
         WIDTH              = 126
         MAX-HEIGHT         = 23
         MAX-WIDTH          = 126
         VIRTUAL-HEIGHT     = 23
         VIRTUAL-WIDTH      = 126
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB SPCL-BRW LL_UserDefined MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_AppendUserText IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_AppendUserText:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_LoadUserText IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_LoadUserText:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_SaveUserText IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SaveUserText:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       Bn_Select:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_SpellCheck IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SpellCheck:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Btn_Sign IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Sign:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLSPCL-MAIN".

/* SETTINGS FOR BUTTON B_Reminder IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Reminder:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_RecType IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Name IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Notes:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       LC_Notes:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-LC_Notes:HANDLE
       LC_Notes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Warning IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_RecNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LI_View IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
ASSIGN 
       LI_View:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Reminder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Reminder:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_ShowErrors IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_UserDefined IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-68 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-69 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-96 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-Notes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-Notes:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

ASSIGN 
       SPCL-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-SPCL-BRW:HANDLE.

/* SETTINGS FOR FILL-IN POLCOM.Und_Yr IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SPCL-BRW
/* Query rebuild information for BROWSE SPCL-BRW
     _TblList          = "ims.POLSPCL"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
 AND POLSPCL.RecType >= LC_FromType
 AND POLSPCL.RecType <= LC_ToType
 AND INDEX(cHide,POLSPCL.RecType) = 0"
     _FldNameList[1]   > "_<CALC>"
"GetComponentName(POLSPCL.RecType, POLSPCL.RecNo, POLSPCL.UserDefined)" "Record type" "X(13)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLSPCL.RecNo
"POLSPCL.RecNo" ? ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF (POLSPCL.UserDefined) THEN ( IF (POLSPCL.RecType =  ""9"" ) THEN (""Errors"") ELSE (IF POLSPCL.RecNo = 0 THEN (IF POLSPCL.RecType = ""E"" THEN ""Text"" ELSE ""Reminder"")  ELSE ""User Def."")) ELSE (""List""))" "Contents" "X(8)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SPCL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_AppendUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AppendUserText MAIN-WIN
ON CHOOSE OF Bn_AppendUserText IN FRAME MAIN-FRAME /* Append File... */
DO:
   RUN LoadFile("A").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LoadUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LoadUserText MAIN-WIN
ON CHOOSE OF Bn_LoadUserText IN FRAME MAIN-FRAME /* Load File... */
DO:
   RUN LoadFile("L").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SaveUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SaveUserText MAIN-WIN
ON CHOOSE OF Bn_SaveUserText IN FRAME MAIN-FRAME /* Save File... */
DO:
   IF TRIM(LC_Notes:SCREEN-VALUE) = "" THEN DO:
      MESSAGE "There is Nothing to Save!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN SaveFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Select MAIN-WIN
ON CHOOSE OF Bn_Select IN FRAME MAIN-FRAME /* Select... */
DO:
   APPLY "HELP" TO SEL-Notes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SpellCheck
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SpellCheck MAIN-WIN
ON CHOOSE OF Bn_SpellCheck IN FRAME MAIN-FRAME /* Spell Check */
DO:
   IF LC_Notes = "" THEN DO:
      MESSAGE "No Error is Found since there's Nothing to Check!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   SESSION:SET-WAIT-STATE("GENERAL").
   RUN lib\SpellChk.p (LC_Notes:Handle).
   SESSION:SET-WAIT-STATE("").
   ASSIGN LC_Notes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Sign
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Sign MAIN-WIN
ON CHOOSE OF Btn_Sign IN FRAME MAIN-FRAME /* Sign */
DO:
    DEF VAR LC_LogMsg    AS CHAR NO-UNDO.
    
    ASSIGN LC_WORK = "".
    RUN util\InpChar.w ("Signature", 
                       "Electronic Signature",
                       "XXXX-XXXX-XXXX-XXXX",
                       "Please Enter Signature to Override Technical Warnings and Issue Policy or Endorsement",
                       INPUT-OUTPUT LC_WORK,
                       INPUT-OUTPUT LL_Work).
    IF LL_Work THEN RETURN NO-APPLY.
    ASSIGN LI_Attempts = LI_Attempts + 1.
    LC_Signature = "1111222233334444".
    IF LC_WORK <> LC_Signature THEN DO:
       IF LI_Attempts > 2 THEN DO:
          ASSIGN LC_Work = "NB: Failure to Sign is Reported"
                 LC_LogMsg = "*** Signature Failure: Prop# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  + 
                      " Pol# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                              "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                      " Ser# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).
          RUN SYSLOG IN DQ-LIB1 (LC_LogMsg).          
       END.
       ELSE
          LC_Work = "NB:" + STRING(LI_Attempts,">9") + " Failed Signature(s).".
       
       MESSAGE "W R O N G    S I G N A T U R E" SKIP(1)
               LC_WORK
          VIEW-AS ALERT-BOX WARNING.
       RETURN NO-APPLY.
    END.
    
    DO TRANSACTION:
       ASSIGN LC_LogMsg = "- Signature OK: Prop# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  + 
                          " Pol# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                              "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                      " Ser# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).
       RUN SYSLOG IN DQ-LIB1 (LC_LogMsg).          
       FIND USERS WHERE USERS.User_No = GI_UserNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE USERS THEN
          LC_LogMsg = " (*** User Not Found ***)".
       ELSE
          LC_LogMsg = " (" + USERS.User_Name + ")".
       FIND MAIN-BUFFER WHERE MAIN-BUFFER.Pol_SerNo = POLCOM.Pol_SerNo
                          AND MAIN-BUFFER.RecType   = "6"
                          AND MAIN-BUFFER.RecNo     = 0  EXCLUSIVE-LOCK NO-ERROR.
       IF AVAILABLE MAIN-BUFFER THEN DO:
          DELETE MAIN-BUFFER.
       END.
       FIND POLSPCL WHERE RECID(POLSPCL) = POLSPCL-RECID EXCLUSIVE-LOCK NO-ERROR.
       IF NOT AVAILABLE POLSPCL THEN DO:
          MESSAGE "Record Locked by Another User" SKIP
                  "Please, Try Sometimes Later"
             VIEW-AS ALERT-BOX INFORMATION.
          UNDO, RETURN NO-APPLY.
       END.
       
       ASSIGN POLSPCL.RecType = "6"
              POLSPCL.RecNo   = 0
              POLSPCL.Details = "User No: " + TRIM(STRING(GI_UserNo, ">>>>>>9")) + 
                                LC_LogMsg + " Signed for:" + CRLF +
                                POLSPCL.Details.
       FIND POLSPCL WHERE RECID(POLSPCL) = POLSPCL-RECID NO-LOCK NO-ERROR.
       OPEN QUERY SPCL-BRW
              FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK.
       IF AVAILABLE POLSPCL THEN DO:
          GET FIRST SPCL-BRW.
          REPOSITION SPCL-BRW TO RECID POLSPCL-RECID NO-ERROR.
          APPLY "ENTRY" TO SPCL-BRW.
       END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
  IF (P_Action = "View") AND GL_Develop THEN DO:
     MESSAGE "Hey, Watch it." SKIP(1)
             "You should not be doing this!" SKIP(1)
             "Ask Nabil why he put it. If in Doubt Press CANCEL Now" SKIP(1)
        VIEW-AS ALERT-BOX WARNING.
  END.
  ASSIGN LC_Action                = "Add"
         LC_Notes                 = ""
         SEL-NOTES:LIST-ITEMS     = ""
         SEL-NOTES                = ""
         LC_Notes:SCREEN-VALUE    = ""
         LC_NOTES:BGCOLOR         = 15
         LC_NOTES:FGCOLOR         = 1
         LI_RecNo                 = 0.
  HIDE    LC_Warning SEL-NOTES LC_Notes IN FRAME MAIN-FRAME.
  DISABLE LL_ShowErrors Btn_Sign B_Save
          SEL-NOTES SPCL-BRW B_Done B_Delete B_Add B_Edit
     WITH FRAME MAIN-FRAME.
  ENABLE  LL_UserDefined CB_RecType B_Cancel B_Save WITH FRAME MAIN-FRAME.
  IF CB_RecType:SCREEN-VALUE = "*** ERRORS ***" THEN DO:
     ASSIGN CB_RecType:SCREEN-VALUE = "Special Condition"
            CB_RecType = "Special Condition".
  END.
  DISPLAY LI_RecNo LL_UserDefined LC_Notes
     WITH FRAME {&FRAME-NAME}.
  IF LL_UserDefined THEN DO:
     APPLY "VALUE-CHANGED" TO LL_UserDefined.
     DISPLAY Bn_SpellCheck WITH FRAME MAIN-FRAME.
     ENABLE Bn_SpellCheck WITH FRAME MAIN-FRAME.
  END.
  APPLY "VALUE-CHANGED" TO CB_RecType.
  APPLY "ENTRY" TO CB_RecType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
  ASSIGN B_Add:SENSITIVE = yes
         B_Save:VISIBLE = no
         SPCL-BRW:SENSITIVE = yes
         CB_RecType:SENSITIVE = no
         B_Done:SENSITIVE = yes.
  RUN DisablePopup.
  HIDE Bn_SpellCheck Bn_LoadUserText Bn_SaveUserText Bn_AppendUserText IN FRAME MAIN-FRAME.
  APPLY "VALUE-CHANGED" TO SPCL-BRW.
  APPLY "ENTRY" TO SPCL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   IF POLSPCL.RecType = "E" OR
      POLSPCL.RecType = "R" OR
      ((LI_RecType = 6 OR       /* U/W Note 1 is Reserved */
        (LI_RecType = 7 AND NOT GL_Develop)) AND
        (POLSPCL.RecNo < 2)) THEN DO:    /* Other Note 1 is Reserved */
       MESSAGE "Sorry, but you may Not Delete this Component!" SKIP(1)
               "         Component was added by IMS." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN NO-APPLY.
   END.
   LL_Work = no.
   IF NOT LL_UserDefined THEN DO:
      MESSAGE "Sure you want to Delete the Selected Record?" SKIP(1)
              "Note: This will DELETE ALL Listed Components." SKIP(1)
              "      In order to Delete Only One Component," SKIP
              "      Edit Record and Remove Component From" SKIP
              "      the List." SKIP(1) 
              "               Proceed with Delete?" 
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm Action"
      UPDATE LL_Work IN WINDOW MAIN-WIN.
   END.
   ELSE DO:
      MESSAGE "Sure you want to Delete the Selected Record?" SKIP(1)
              "               Proceed with Delete?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm Action"
      UPDATE LL_Work IN WINDOW MAIN-WIN.
   END.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   CLOSE QUERY SPCL-BRW.
   FIND POLSPCL WHERE RECID(POLSPCL) = POLSPCL-RECID EXCLUSIVE-LOCK NO-ERROR.
   IF AVAILABLE POLSPCL THEN DO:
      DELETE POLSPCL.
      OPEN QUERY SPCL-BRW
             FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                                AND POLSPCL.RecType >= LC_FromType
                                AND POLSPCL.RecType <= LC_ToType 
                                AND INDEX(cHide,POLSPCL.RecType) = 0 NO-LOCK.
      IF AVAILABLE POLSPCL THEN DO:
         GET FIRST SPCL-BRW.
         REPOSITION SPCL-BRW TO RECID RECID(POLSPCL).
      END.
      ELSE DO:
         ASSIGN SEL-NOTES:LIST-ITEMS = ""
                LC_Notes = "".
      END.
   END.
   APPLY "ENTRY" TO SPCL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   IF ((LI_RecType = 6 OR       /* U/W Note 1 is Reserved */
        LI_RecType = 7) AND     /* Other Note 1 is Reserved */
        POLSPCL.RecNo < 2) OR 
       POLSPCL.RecType = "R" OR
       POLSPCL.RecType = "P" THEN DO:    
       MESSAGE "Sorry, but you may not Edit this Component!" SKIP(1)
               "        Component was added by IMS" SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN NO-APPLY.
   END.

   DISABLE B_Done B_Add B_Edit B_Delete
      WITH FRAME MAIN-FRAME.
   ASSIGN LC_Action                = "Edit"
          SPCL-BRW:SENSITIVE       = no
          Btn_Sign:SENSITIVE       = no
          LL_UserDefined:SENSITIVE = no
          LL_ShowErrors:SENSITIVE  = no
          CB_RecType:SENSITIVE     = no
          LC_Notes:READ-ONLY       = NOT LL_UserDefined
          LC_NOTES:BGCOLOR         = 15
          LC_NOTES:FGCOLOR         = 1.
   ENABLE SEL-Notes       WHEN NOT LL_UserDefined
          LC_Notes
          B_Save
          B_Cancel
       WITH FRAME MAIN-FRAME.
   IF LL_UserDefined THEN DO:
      DISPLAY Bn_SpellCheck Bn_LoadUserText Bn_SaveUserText Bn_AppendUserText WITH FRAME MAIN-FRAME.
      ENABLE  Bn_SpellCheck Bn_LoadUserText Bn_SaveUserText Bn_AppendUserText WITH FRAME MAIN-FRAME.
      RUN EnablePopup.
      APPLY "ENTRY" TO LC_Notes.
   END.
   ELSE DO:
      HIDE Bn_SpellCheck Bn_LoadUserText Bn_SaveUserText Bn_AppendUserText IN FRAME MAIN-FRAME.
      RUN DisablePopup.
      APPLY "ENTRY" TO SEL-Notes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p ({&SELF-NAME}:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reminder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reminder MAIN-WIN
ON CHOOSE OF B_Reminder IN FRAME MAIN-FRAME /* Reminder */
DO:
   RUN ReminderNote.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Report */
DO:
  FRAME MAIN-FRAME:SENSITIVE = no.
  RUN util\Reports.p("POLSPCL", POLSPCL-RECID).
  FRAME MAIN-FRAME:SENSITIVE = yes.
  APPLY "ENTRY" TO SPCL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
  DEF VAR LR_RECID AS RECID NO-UNDO.
  ASSIGN LL_UserDefined.
  IF LC_Action = "Add" AND
     LI_RecType < 4    AND 
     NOT LL_UserDefined THEN DO:
     FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Pol_SerNo = POLCOM.Pol_SerNo
                               AND CHILD-BUFFER.RecType   = LC_RecType 
                               AND NOT CHILD-BUFFER.UserDefined 
                                NO-LOCK NO-ERROR.        
     IF AVAILABLE CHILD-BUFFER THEN DO:
        MESSAGE "Component Record Already Exists!" SKIP(1)
                "Edit Record to Add More Components." SKIP(1)
           VIEW-AS ALERT-BOX ERROR
          TITLE "Invalid Action...".
        RETURN NO-APPLY.
     END.
  END.
  IF LL_UserDefined THEN DO:
     IF TRIM(LC_Notes:SCREEN-VALUE) = "" AND
        LC_Rectype <> "E" THEN DO:
        MESSAGE "A User-Defined Note Cannot be EMPTY!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR
          TITLE "Invalid Action...".
        RETURN NO-APPLY.
     END.
  END.
  ELSE DO:
     IF SEL-NOTES:LIST-ITEMS = "" OR
        SEL-NOTES:LIST-ITEMS = ?  THEN DO:
        MESSAGE "A Component Record must have at Least One Component!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR
          TITLE "Invalid Action...".
        RETURN NO-APPLY.
     END.
  END.
  ADD-COMPONENT:
  DO TRANSACTION 
     ON ERROR  UNDO ADD-COMPONENT, RETURN NO-APPLY
     ON ENDKEY UNDO ADD-COMPONENT, RETURN NO-APPLY
     ON QUIT   UNDO ADD-COMPONENT, RETURN NO-APPLY
     ON STOP   UNDO ADD-COMPONENT, RETURN NO-APPLY:
     IF LC_Action = "Add" THEN DO:
        FIND LAST CHILD-BUFFER WHERE CHILD-BUFFER.Pol_SerNo = POLCOM.Pol_SerNo
                                 AND CHILD-BUFFER.RecType   = LC_RecType 
                                  NO-LOCK NO-ERROR.
        IF NOT AVAILABLE CHILD-BUFFER 
           THEN LI_RecNo = 1.
           ELSE LI_RecNo = INTEGER(CHILD-BUFFER.RecNo) + 1.
        IF LC_RecType = "6" OR
           LC_RecType = "7" THEN     /* U/W Note 1 is Reserved */
           ASSIGN LI_RecNo = MAXIMUM(2,LI_RecNo).
        CREATE POLSPCL.
        ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
               POLSPCL.RecType     = LC_RecType
               POLSPCL.RecNo       = LI_RecNo
               POLSPCL.UserDefined = LL_UserDefined
               LR_Recid = RECID(POLSPCL).
     END.
     ELSE DO:
        FIND POLSPCL WHERE RECID(POLSPCL) = POLSPCL-RECID EXCLUSIVE-LOCK NO-ERROR.
        IF NOT AVAILABLE POLSPCL THEN DO:
           MESSAGE "Record Currently Locked by another User," SKIP
                   "Please, Try Sometimes Later." SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
           UNDO ADD-COMPONENT, RETURN NO-APPLY.
        END.
        LR_Recid = POLSPCL-RECID.
     END.
     ASSIGN POLSPCL.Details = (IF LL_UserDefined 
                                  THEN LC_Notes:SCREEN-VALUE
                                  ELSE SEL-NOTES:LIST-ITEMS).
  END.
  DISABLE CB_RecType WITH FRAME MAIN-FRAME.
  ENABLE  B_Add SPCL-BRW B_Done WITH FRAME MAIN-FRAME.
  RUN DisablePopup.
  HIDE B_Save B_Cancel Bn_SpellCheck Bn_LoadUserText Bn_SaveUserText Bn_AppendUserText 
    IN FRAME MAIN-FRAME.
  IF LC_Action = "Add" THEN DO:
     OPEN QUERY SPCL-BRW
            FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                               AND POLSPCL.RecType >= LC_FromType
                               AND POLSPCL.RecType <= LC_ToType 
                               AND INDEX(cHide,POLSPCL.RecType) = 0 NO-LOCK.
     REPOSITION SPCL-BRW TO RECID LR_RECID.
  END.
  APPLY "ENTRY" TO SPCL-BRW.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_RecType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_RecType MAIN-WIN
ON VALUE-CHANGED OF CB_RecType IN FRAME MAIN-FRAME /* Component */
DO:
   ASSIGN LC_WORK = CB_RecType:SCREEN-VALUE
          LI_RecType = LOOKUP(LC_WORK,CB_RecType:LIST-ITEMS).
   IF LI_RecType = 9 THEN DO:
      MESSAGE "Errors are ONLY Added by the System!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN CB_RecType:SCREEN-VALUE = CB_RecType:ENTRY(7).
      APPLY "ENTRY" TO SELF.
      RETURN NO-APPLY.
   END.
   
   ASSIGN LC_RecType = STRING(LI_RecType,"9")
          SEL-Notes:LIST-ITEMS = ""
          LL_UWNoteType = (LI_RecType = 6 AND P_Action = "View")
          B_Add:SENSITIVE = LL_UWNoteType
          B_Edit:SENSITIVE = LL_UWNoteType.

   IF LI_RecType <> 8 THEN DO:        /*** NOT Beneficiary ***/
      FIND LAST CHILD-BUFFER WHERE CHILD-BUFFER.Pol_SerNo = POLCOM.Pol_SerNo
                               AND CHILD-BUFFER.RecType   = LC_RecType NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHILD-BUFFER 
         THEN LI_RecNo = 1.
         ELSE LI_RecNo = INTEGER(CHILD-BUFFER.RecNo) + 1.
      IF LI_RecType = 6 OR       /* U/W Note 1 is Reserved */
         LI_RecType = 7 THEN     /* Other Note 1 is Reserved */
         ASSIGN LI_RecNo = MAXIMUM(2,LI_RecNo).
      IF LI_RecType < 4 THEN DO:
         IF NOT LL_UserDefined THEN DO:
            FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Pol_SerNo = POLCOM.Pol_SerNo
                                      AND CHILD-BUFFER.RecType   = LC_RecType 
                                      AND NOT CHILD-BUFFER.UserDefined 
                                       NO-LOCK NO-ERROR.        
            IF LC_Action <> "View" AND
               AVAILABLE CHILD-BUFFER THEN DO:
               MESSAGE "     Component Record Already Exists!" SKIP(1)
                       "TIP: Edit Record to Add More Components." SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN NO-APPLY.
            END.
         END.
      END.
   END.
   ELSE DO:                           /*** Beneficiary Clause ***/
      IF NOT PRODUCT.Beneficiary THEN DO:
         MESSAGE "Beneficiary Clause is Not Required for this Product!" SKIP(1)
                 "TIP: Should you need to Create a Beneficiary Clause," SKIP
                 "      then Create it under Special Provisions." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN CB_RecType:SCREEN-VALUE = CB_RecType:ENTRY(7).
         APPLY "ENTRY" TO SELF.
         RETURN NO-APPLY.
      END.
      FIND CHILD-BUFFER WHERE CHILD-BUFFER.Pol_SerNo = POLCOM.Pol_SerNo
                          AND CHILD-BUFFER.RecType   = LC_RecType 
                          AND CHILD-BUFFER.RecNo     = 1 NO-LOCK NO-ERROR.
      IF AVAILABLE CHILD-BUFFER THEN DO:
         MESSAGE "Only One Beneficiary Clause is Allowed!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN CB_RecType:SCREEN-VALUE = CB_RecType:ENTRY(7).
         APPLY "ENTRY" TO SELF.
         RETURN NO-APPLY.
      END.
   END.

   ASSIGN LI_RecNo:SCREEN-VALUE = STRING(LI_RecNo,">,>>9").

   CASE LI_Rectype:
        WHEN 1 OR WHEN 2 OR WHEN 3 THEN DO:
             ASSIGN SEL-Notes:LIST-ITEMS = ""
                    SEL-NOTES:VISIBLE = yes
                    SEL-NOTES:SENSITIVE = yes
                    LL_UserDefined = no
                    LL_UserDefined:SENSITIVE = yes
                    LL_UserDefined:SCREEN-VALUE = "no"
                    LC_Notes:SCREEN-VALUE = ""
                    LC_Notes:READ-ONLY = yes
                    LC_Notes:SENSITIVE = yes.            
             APPLY "ENTRY" TO SEL-NOTES.
         END.
        OTHERWISE DO:
             ASSIGN SEL-Notes:LIST-ITEMS = ""
                    SEL-NOTES:VISIBLE = no
                    Bn_Select:VISIBLE = no
                    LI_View:VISIBLE = no
                    LC_Name:VISIBLE = no
                    LL_UserDefined = yes
                    LL_UserDefined:SENSITIVE = no
                    LL_UserDefined:SCREEN-VALUE = "yes"
                    LC_Notes:SCREEN-VALUE = ""
                    LC_Notes:READ-ONLY = no
                    LC_Notes:SENSITIVE = yes.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Notes MAIN-WIN
ON ENTRY OF LC_Notes IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete B_Edit WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Notes MAIN-WIN
ON LEAVE OF LC_Notes IN FRAME MAIN-FRAME
DO:
   IF LC_Action = "View" THEN RETURN.
   ASSIGN {&SELF-NAME}
          LL_NotesError = no.
   IF LENGTH({&SELF-NAME}:SCREEN-VALUE) > {&MAX-CHAR-SIZE} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-CHAR-SIZE},">>,>>9")) +
                  " Characters. Please Split your" SKIP
              "Entry to more than one Record"
         VIEW-AS ALERT-BOX ERROR.
      LL_NotesError = yes.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME}:NUM-LINES > {&MAX-NBR-LINES} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-NBR-LINES},">>,>>9")) +
                  " Lines. Please Split your" SKIP
              "Entry to more than one Record"
         VIEW-AS ALERT-BOX ERROR.
      LL_NotesError = yes.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_View MAIN-WIN
ON VALUE-CHANGED OF LI_View IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_View.
   IF AVAILABLE GENCOND THEN DO:
      ASSIGN LC_Notes:READ-ONLY = yes
             LC_Notes:SENSITIVE = yes.
      CASE LI_View:
         WHEN 1 THEN ASSIGN LC_Notes:SCREEN-VALUE = GENCOND.GCondNotes
                            LC_Notes:TOOLTIP      = "Underwriting Notes".
         WHEN 2 THEN ASSIGN LC_Notes:SCREEN-VALUE = GENCOND.EngDetails
                            LC_Notes:TOOLTIP      = "Component English Details".
         WHEN 3 THEN ASSIGN LC_Notes:SCREEN-VALUE = GENCOND.FrnDetails
                            LC_Notes:TOOLTIP      = "Component French Details".
         WHEN 4 THEN ASSIGN LC_Notes:SCREEN-VALUE = GENCOND.ArbDetails
                            LC_Notes:TOOLTIP      = "Component Arabic Details".
      END CASE.
   END.
   ELSE DO:
      ASSIGN LC_Notes:SCREEN-VALUE = ""
             LC_Notes:TOOLTIP      = "Component Details".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Amendment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Amendment MAIN-WIN
ON VALUE-CHANGED OF LL_Amendment IN FRAME MAIN-FRAME /* Amendment */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FleetPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FleetPolicy MAIN-WIN
ON VALUE-CHANGED OF LL_FleetPolicy IN FRAME MAIN-FRAME /* Fleet Member (MAR/99999999) */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Reminder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Reminder MAIN-WIN
ON VALUE-CHANGED OF LL_Reminder IN FRAME MAIN-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Renewal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Renewal MAIN-WIN
ON VALUE-CHANGED OF LL_Renewal IN FRAME MAIN-FRAME /* Renewal */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ShowErrors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowErrors MAIN-WIN
ON VALUE-CHANGED OF LL_ShowErrors IN FRAME MAIN-FRAME /* Errors Only */
DO:
   ASSIGN LL_ShowErrors
          LC_FromType = (IF LL_ShowErrors THEN "9" ELSE "1")
          LC_ToType = (IF LL_ShowErrors THEN "9" ELSE "E")
          LC_ToType = (IF GL_Develop THEN "Z" ELSE LC_ToType)
          B_Add:SENSITIVE = no
          B_Edit:SENSITIVE = no
          B_Delete:SENSITIVE = no.

   OPEN QUERY SPCL-BRW
          FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                             AND POLSPCL.RecType >= LC_FromType
                             AND POLSPCL.RecType <= LC_ToType 
                             AND INDEX(cHide,POLSPCL.RecType) = 0 NO-LOCK.
   IF AVAILABLE POLSPCL THEN DO:
      GET FIRST SPCL-BRW.
      REPOSITION SPCL-BRW TO RECID RECID(POLSPCL).
      APPLY "ENTRY" TO SPCL-BRW.
      APPLY "VALUE-CHANGED" TO SPCL-BRW.
      RETURN NO-APPLY.
   END.
   IF LL_ShowErrors THEN DO:
      ASSIGN SEL-NOTES:LIST-ITEMS = ""
             LC_NOTES = ""
             LC_Name:VISIBLE = no
             LI_View:VISIBLE = no.

      DISPLAY SEL-NOTES LC_NOTES
         WITH FRAME MAIN-FRAME.
   END.
      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UserDefined
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UserDefined MAIN-WIN
ON VALUE-CHANGED OF LL_UserDefined IN FRAME MAIN-FRAME /* User defined */
DO:
   ASSIGN LL_UserDefined.
   IF LI_RecType < 4 THEN DO:
      IF NOT LL_UserDefined THEN DO:
         FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Pol_SerNo = POLCOM.Pol_SerNo
                                   AND CHILD-BUFFER.RecType   = LC_RecType 
                                   AND NOT CHILD-BUFFER.UserDefined 
                                    NO-LOCK NO-ERROR.        
         IF AVAILABLE CHILD-BUFFER THEN DO:
            MESSAGE "Record Already Exists!" SKIP(1)
                    "Edit Record to Add More Components.".
            RETURN NO-APPLY.
         END.
      END.
      ASSIGN SEL-NOTES:VISIBLE = NOT LL_UserDefined
             LC_Name:VISIBLE = NOT LL_UserDefined
             Bn_Select:VISIBLE = NOT LL_UserDefined
             LI_View:VISIBLE = NOT LL_UserDefined
             LC_Notes:READ-ONLY = NOT LL_UserDefined
             LC_Notes:SENSITIVE = yes.
      IF LL_UserDefined THEN
         ASSIGN Bn_LoadUserText:SENSITIVE = yes
                Bn_LoadUserText:VISIBLE   = yes
                Bn_SaveUserText:SENSITIVE = yes
                Bn_SaveUserText:VISIBLE   = yes
                Bn_AppendUserText:SENSITIVE = yes
                Bn_AppendUserText:VISIBLE   = yes
                Bn_SpellCheck:SENSITIVE = yes
                Bn_SpellCheck:VISIBLE   = yes
                LC_Notes:SCREEN-VALUE = "".
      ELSE DO:
         ASSIGN Bn_LoadUserText:SENSITIVE = no
                Bn_LoadUserText:VISIBLE   = no
                Bn_SaveUserText:SENSITIVE = no
                Bn_SaveUserText:VISIBLE   = no
                Bn_AppendUserText:SENSITIVE = no
                Bn_AppendUserText:VISIBLE   = no
                Bn_SpellCheck:SENSITIVE = no
                Bn_SpellCheck:VISIBLE   = no.
         APPLY "VALUE-CHANGED" TO LI_View.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Appendfile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Appendfile MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Appendfile /* Append file... */
DO:
   DO WITH FRAME MAIN-FRAME:
     IF LC_Action = "View" OR
        NOT LL_UserDefined THEN RETURN.
     APPLY "CHOOSE" TO Bn_AppendUserText.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Cancel MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Cancel /* Cancel */
DO: 
   DO WITH FRAME MAIN-FRAME:
     IF LC_Action = "View" THEN RETURN.
     APPLY "CHOOSE" TO B_Cancel.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ClearText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ClearText MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ClearText /* Clear Text */
DO:
   DO WITH FRAME MAIN-FRAME:
     IF LC_Action = "View" OR
        NOT LL_UserDefined THEN RETURN.
     ASSIGN LC_Notes:SCREEN-VALUE = "".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_LoadFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_LoadFile MAIN-WIN
ON CHOOSE OF MENU-ITEM m_LoadFile /* Load File... */
DO:
   DO WITH FRAME MAIN-FRAME:
     IF LC_Action = "View" OR
        NOT LL_UserDefined THEN RETURN.
     APPLY "CHOOSE" TO Bn_LoadUserText.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Print MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Print /* Print */
DO:
   RUN PrintNote.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PrintNote
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PrintNote MAIN-WIN
ON CHOOSE OF MENU-ITEM m_PrintNote /* Print Text */
DO:
   RUN PrintNote.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Save MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Save /* Save */
DO:
   DO WITH FRAME MAIN-FRAME:
      IF LC_Action = "View" THEN RETURN.
      APPLY "LEAVE"  TO LC_NOTES.
      IF LL_NotesError THEN
         APPLY "ENTRY" TO LC_NOTES.
      ELSE
         APPLY "CHOOSE" TO B_Save.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Saveas
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Saveas MAIN-WIN
ON CHOOSE OF MENU-ITEM m_Saveas /* Save as... */
DO:
   DO WITH FRAME MAIN-FRAME:
     IF LC_Action = "View" OR
        NOT LL_UserDefined THEN RETURN.
     APPLY "CHOOSE" TO Bn_SaveUserText.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem MAIN-WIN
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME MAIN-FRAME /* Old System */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME MAIN-FRAME /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Notes MAIN-WIN
ON ENTRY OF SEL-Notes IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_Select:VISIBLE = (LC_Action <> "View")
          LI_View:VISIBLE   = (SEL-NOTES:LIST-ITEMS <> "").
   DISABLE B_Add B_Delete B_Edit WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Notes MAIN-WIN
ON HELP OF SEL-Notes IN FRAME MAIN-FRAME
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  DEF VAR LH_PARENT AS WIDGET-HANDLE NO-UNDO.
  IF LC_Action = "View" THEN RETURN NO-APPLY.
  ASSIGN LH_PARENT           = SELF:FRAME
         LC_RETURN           = (IF LC_Action = "Add" THEN "" ELSE POLSPCL.Details)
         LH_PARENT:SENSITIVE = no.
  RUN help\ProdSpcl.w(False,POLCOM.Product, LC_RecType, INPUT-OUTPUT LC_RETURN). 
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         LH_PARENT:SENSITIVE = yes.
  IF LC_RETURN <> "" AND
     LC_RETURN <> ?  THEN DO:
     SEL-NOTES:LIST-ITEMS = LC_RETURN.
     IF NUM-ENTRIES(LC_RETURN) > 1 
        THEN SELF:SCREEN-VALUE = LC_RETURN.
        ELSE SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN).
     APPLY "ENTRY"         TO SELF.
     APPLY "VALUE-CHANGED" TO SELF.
  END.
  ELSE DO:
     ASSIGN SEL-NOTES:LIST-ITEMS = ""
            SEL-NOTES:SCREEN-VALUE = ""
            SEL-NOTES = ""
            LC_Notes:SCREEN-VALUE = ""
            LC_Name:SCREEN-VALUE = "".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Notes MAIN-WIN
ON LEAVE OF SEL-Notes IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_Select:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Notes MAIN-WIN
ON VALUE-CHANGED OF SEL-Notes IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_WORK = {&SELF-NAME}:SCREEN-VALUE
          LC_Name:VISIBLE = yes.
   IF LC_Work = "" OR
      LC_WORK = ?  THEN DO:
      ASSIGN LC_Name:SCREEN-VALUE = ""
             LC_Notes:SCREEN-VALUE = ""
             LI_View:SENSITIVE = no.
      RETURN NO-APPLY.
   END.
   LI_View:SENSITIVE = yes.
   FIND GENCOND WHERE GENCOND.RecType  = LC_RecType
                  AND GENCOND.GCondRef = LC_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GENCOND THEN DO:
      LC_Name:SCREEN-VALUE = "*** ERROR - Record Not Found! ***".
      MESSAGE "Record was not Found!"
         VIEW-AS ALERT-BOX ERROR.
   END.
   ELSE DO:
      LC_Name:SCREEN-VALUE = (IF POLCOM.Lang = "0" 
                                 THEN GENCOND.EngName
                                 ELSE (IF POLCOM.Lang = "1"
                                          THEN GENCOND.FrnName
                                          ELSE GENCOND.ArbName)).
      APPLY "VALUE-CHANGED" TO LI_View.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SPCL-BRW
&Scoped-define SELF-NAME SPCL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SPCL-BRW MAIN-WIN
ON CTRL-J OF SPCL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLSPCL AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SPCL-BRW MAIN-WIN
ON DELETE-CHARACTER OF SPCL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLSPCL AND 
      POLSPCL.UserDefined AND
      B_Delete:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SPCL-BRW MAIN-WIN
ON ENTRY OF SPCL-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Add:SENSITIVE = ((P_Action <> "View") OR GL_Develop OR LL_ENABLEEDIT) AND NOT LL_ShowErrors
          B_REPORTS:SENSITIVE = CAN-FIND(FIRST REPORTS WHERE REPORTS.Rep_Table = "PRODSPCL" NO-LOCK) AND
                                (ENTRY(1, B_Reports:PRIVATE-DATA) = "1")
          LC_Action = "View"
          CB_RecType:INNER-LINES = 10
          LL_ShowErrors:SENSITIVE = (POLCOM.Status_Code = "0").
   DISABLE CB_Rectype LL_UserDefined WITH FRAME MAIN-FRAME.
   HIDE    LC_Name LI_View Bn_Select B_Save B_Cancel IN FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO SPCL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SPCL-BRW MAIN-WIN
ON INSERT-MODE OF SPCL-BRW IN FRAME MAIN-FRAME
DO:
IF B_Add:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SPCL-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF SPCL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLSPCL AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SPCL-BRW MAIN-WIN
ON RETURN OF SPCL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLSPCL AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SPCL-BRW MAIN-WIN
ON VALUE-CHANGED OF SPCL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLSPCL THEN DO:
      ASSIGN POLSPCL-RECID      = RECID(POLSPCL)
             LL_Protected = (INDEX("123789EPR", POLSPCL.RecType) > 0) OR
                            (POLSPCL.UserDefined = NO) OR
                            (POLSPCL.RecType = "6" AND POLSPCL.RecNo = 0)
             LL_Carla  = (GC_CoDir = "ADIR") AND (GI_UserNo = 22)
             LL_Work = (P_Action <> "View") OR GL_Develop OR LL_Carla
             B_Delete:SENSITIVE = LL_Work AND (ENTRY(1, B_Delete:PRIVATE-DATA) = "1")
             B_Edit:SENSITIVE   = (LL_Work OR LL_ENABLEEDIT OR LL_EditIssued) AND 
                                  (ENTRY(1, B_Edit:PRIVATE-DATA) = "1") AND
                                  (((POLSPCL.RecType < "9") AND (POLSPCL.RecNo > 0))
                                   OR (POLSPCL.RecType = "E"))
             B_Add:SENSITIVE = ((P_Action <> "View") /* OR GL_Develop */ OR POLSPCL.RecType = "6") AND
                               NOT LL_ShowErrors AND
                               (ENTRY(1, B_Add:PRIVATE-DATA) = "1")
             /* Btn_Sign:SENSITIVE = (LL_Work AND (POLSPCL.RecType = "9")
                                           AND (POLSPCL.RecNo   = 0)) */
             LI_RecNo           = POLSPCL.RecNo 
             LI_RecType         = (IF POLSPCL.RecType >= "1" AND 
                                      POLSPCL.RecType <= "9" 
                                      THEN INTEGER(POLSPCL.RecType)
                                      ELSE (IF INDEX("ER",POLSPCL.RecType) > 0 THEN 10 ELSE 9))
             LC_RecType         = POLSPCL.RecType
             /* CB_Rectype = ENTRY(INTEGER(POLSPCL.RecType), CB_Rectype:LIST-ITEMS) */
             CB_Rectype = ENTRY(LI_RecType, CB_Rectype:LIST-ITEMS)
             CB_Rectype:SENSITIVE = NOT POLSPCL.UserDefined
             LL_UserDefined     = POLSPCL.UserDefined
             LC_Notes:READ-ONLY = yes
             LC_Work = ENTRY(LI_RecType, "Special Conditions,Special Clauses,Exclusions,Payment Notes,Medical Notes,U/w Notes,Special Provisions,Beneficiary,Error(s),Other Notes")
             SEL-Notes:TOOLTIP = LC_Work + " List"
             LC_Notes:TOOLTIP = LC_Work.

      IF P_Action <> "View" AND
         /* (INDEX("89EPR", POLSPCL.RecType) > 0) AND)*/
          (INDEX("9EPR", POLSPCL.RecType) > 0) AND
         NOT GL_Develop THEN DO:
         ASSIGN B_Delete:SENSITIVE = NO
                B_Edit:SENSITIVE = NO.
         IF POLSPCL.RecType = "8" AND
            PRODUCT.Category = "L" AND
            POLSPCL.RecType = "8" AND
            PRODUCT.TemplateCode = "" AND
            ALProduct = NO THEN DO:
            B_Edit:SENSITIVE = YES.
         END.
      END.

      IF B_Edit:SENSITIVE AND
         PRODUCT.Category = "L" AND
         POLSPCL.RecType = "8" AND
         (PRODUCT.TemplateCode <> "" OR
          ALProduct = YES) THEN DO:
          DISABLE B_Edit WITH FRAME MAIN-FRAME.
      END.
/* MESSAGE GetComponentName(POLSPCL.RecType, POLSPCL.RecNo). */

/* STRANGE BEHAVIOUR - To Check Later
IF POLSPCL.RecType = "7" THEN DO:
MESSAGE POLSPCL.RecType POLSPCL.RecNo LC_Warning LI_Rectype.
MESSAGE (STRING(POLSPCL.RecType,"9") = "7").
MESSAGE LI_RecType = 7.
MESSAGE LC_RecType (LC_RecType = "7") (TRIM(LC_RecType) = "7").
MESSAGE POLSPCL.RecNo < 2.
MESSAGE POLSPCL.RecType = "9".
MESSAGE POLSPCL.RecType = "6" AND POLSPCL.RecNo < 2.
MESSAGE POLSPCL.RecType = "ý7" AND POLSPCL.RecNo < 2.
MESSAGE POLSPCL.RecType = "9" OR
         (POLSPCL.RecType = "6" AND POLSPCL.RecNo < 2) OR
         (POLSPCL.RecType = "7" AND POLSPCL.RecNo < 2).
END.
*/
      IF (LI_RecType = 9) OR
         (LI_RecType = 6 AND POLSPCL.RecNo < 2) OR
         (LI_RecType = 7 AND POLSPCL.RecNo < 2) THEN DO:
         IF LI_RecType <> 9 THEN DO:
            IF LI_RecType = 6 THEN DO:
               ASSIGN LC_Warning = (IF POLSPCL.RecNo = 0 
                                       THEN "Renewal Reminder"
                                       ELSE "Rejection causes")
                      LC_Notes:FGCOLOR = 15.
            END.
            ELSE DO:
               ASSIGN LC_Warning = "Serious Changes"
                      LC_Warning:BGCOLOR = 12.
            END.
            LC_Notes:TOOLTIP = LC_Warning.
         END.
         ELSE DO:
            LC_Warning = "".
            CASE POLSPCL.RecNo:
                 WHEN 0 THEN LC_Warning = "Technical".
                 WHEN 1 THEN LC_Warning = "Data Entry".
                 WHEN 2 THEN LC_Warning = "Technical".
                 WHEN 3 THEN LC_Warning = "Reinsurance".
                 WHEN 4 THEN LC_Warning = "Earthquake R/I".
                 WHEN 9 THEN LC_Warning = "3rd U/W Warnings".
            END CASE.
            CASE POLSPCL.RecType:
                 WHEN "E" THEN DO:
                      ASSIGN LC_Warning = "Amendment Description"
                             LC_Warning:BGCOLOR = 1
                             LC_Notes:TOOLTIP = "".
                  END.
                 WHEN "R" THEN DO:
                      ASSIGN LC_Warning = ENTRY(POLSPCL.RecNo + 1, ",R/I Special Acceptance")
                             LC_Warning:BGCOLOR = 12
                             LC_Notes:TOOLTIP = "".
                  END.
            END CASE.
         END.
         DISPLAY LC_Warning WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LC_Warning:VISIBLE = no.
      END.
      
      DISPLAY CB_RecType LI_RecNo LL_UserDefined
        WITH FRAME MAIN-FRAME.
      IF LL_UserDefined OR
         LC_RecType = "6" THEN DO:
         ASSIGN LC_Notes = POLSPCL.Details
                LC_NOTES:BGCOLOR = (IF LI_RecType = 9
                                       THEN (IF POLSPCL.RecType = "E" THEN 15 ELSE 12) 
                                       ELSE 15)
                LC_NOTES:FGCOLOR = (IF POLSPCL.RecType = "E" THEN 1 ELSE INTEGER(ENTRY(LI_RECTYPE, LC_FColors)))
                SEL-NOTES:VISIBLE = no.
      END.
      ELSE DO:
         IF LI_RecType <> 8 THEN DO:
            ASSIGN SEL-Notes:LIST-ITEMS = POLSPCL.Details
                   LC_NOTES:BGCOLOR     = 3
                   LC_NOTES:FGCOLOR     = (IF LI_RECTYPE = 3 THEN 14 ELSE 15)
                   SEL-Notes:SENSITIVE  = yes
                   LC_Notes             = "".
         END.
         ELSE DO:
            ASSIGN LC_Notes = POLSPCL.Details
                   LC_NOTES:BGCOLOR     = 3
                   LC_NOTES:FGCOLOR     = 15.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN LI_RecType            = 0
             B_Edit:SENSITIVE      = no
             /* Btn_Sign:SENSITIVE = no */
             B_Delete:SENSITIVE    = no
             B_REPORTS:SENSITIVE   = no
             LC_Notes:SCREEN-VALUE = ""
             LC_Notes              = ""
             SEL-NOTES:VISIBLE     = no
             SEL-NOTES:LIST-ITEMS  = "".
   END.
   IF LI_RecType > 0 AND 
      LI_RecType < 4 AND 
      NOT LL_UserDefined THEN
      DISPLAY SEL-NOTES
         WITH FRAME MAIN-FRAME.

   DISPLAY LC_Notes
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
   /* MESSAGE "Edit:" B_Edit:PRIVATE-DATA SKIP
           "Delete:" B_Delete:PRIVATE-DATA .  */
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisablePopup MAIN-WIN 
PROCEDURE DisablePopup :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MENU-ITEM m_Cancel:SENSITIVE IN MENU POPUP-MENU-LC_Notes = no
          MENU-ITEM m_Save:SENSITIVE IN MENU POPUP-MENU-LC_Notes = no
          MENU-ITEM m_LoadFile:SENSITIVE IN MENU POPUP-MENU-LC_Notes = no
          MENU-ITEM m_ClearText:SENSITIVE IN MENU POPUP-MENU-LC_Notes = no
          MENU-ITEM m_Saveas:SENSITIVE IN MENU POPUP-MENU-LC_Notes = no
          MENU-ITEM m_AppendFile:SENSITIVE IN MENU POPUP-MENU-LC_Notes = no.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnablePopup MAIN-WIN 
PROCEDURE EnablePopup :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MENU-ITEM m_Cancel:SENSITIVE IN MENU POPUP-MENU-LC_Notes = yes
          MENU-ITEM m_Save:SENSITIVE IN MENU POPUP-MENU-LC_Notes = yes
          MENU-ITEM m_LoadFile:SENSITIVE IN MENU POPUP-MENU-LC_Notes = yes
          MENU-ITEM m_ClearText:SENSITIVE IN MENU POPUP-MENU-LC_Notes = yes
          MENU-ITEM m_Saveas:SENSITIVE IN MENU POPUP-MENU-LC_Notes = yes
          MENU-ITEM m_AppendFile:SENSITIVE IN MENU POPUP-MENU-LC_Notes = yes.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  DISPLAY LL_Renewal LL_ShowErrors LL_Amendment CB_RecType LI_RecNo 
          LL_UserDefined LC_Warning LC_Status LC_Name LC_Notes LI_PIN LC_PINName 
          LC_Product LI_Insured LC_InsuredName LC_CurCode 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Src_of_Bus POLCOM.Policy_No 
          POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal POLCOM.Inception 
          POLCOM.Expiry POLCOM.Und_Yr 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Src_of_Bus LL_Renewal 
         LL_Amendment B_Edit B_Delete B_Reports B_Help B_Done CB_RecType 
         SPCL-BRW Bn_Select LI_View LC_Notes 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile MAIN-WIN 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PL_Action AS CHAR NO-UNDO.
DEF VAR LC_Contents AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\UtfFile.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      IF PL_Action = "A" THEN
         LC_Contents = LC_Notes:SCREEN-VALUE + chr(10).
      ELSE 
         LC_Contents = "".
      ASSIGN LC_Work = ENTRY(1,LC_Work)
             LL_Work = LC_Notes:READ-FILE(LC_Work)
             LC_Notes
             LC_Notes = LC_Contents + LC_Notes.
      DISPLAY LC_Notes WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LC_Notes.
   END.
END.
/*
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN FileName = "".
   SYSTEM-DIALOG GET-FILE FileName
                 TITLE "Choose User Text file to Load"
                 FILTERS "User Text files (*.utf)"  "*.utf",
                         "All files     (*.*)"    "*.*"
                 INITIAL-FILTER 1
                 INITIAL-DIR LC_FilesLoc
                 RETURN-TO-START-DIR
                 DEFAULT-EXTENSION "*.utf"
                 MUST-EXIST
                 UPDATE OK_Pressed
              IN WINDOW MAIN-WIN.
   IF NOT OK_Pressed THEN RETURN NO-APPLY.
   ASSIGN LL_Work = LC_Notes:READ-FILE(FileName).
   DISPLAY LC_Notes WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LC_Notes.
END.
RETURN "".
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintNote MAIN-WIN 
PROCEDURE PrintNote :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF LC_Notes:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Well, there's Noting to Print!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   ASSIGN cFileName = GC_Dir + "Note.prn"
          LC_Work = LC_Notes:SCREEN-VALUE
          LC_Notes:SCREEN-VALUE = 
              "  Policy No: " + POLCOM.Product:SCREEN-VALUE + "/" + POLCOM.Policy_No:SCREEN-VALUE + 
                  "-" + POLCOM.Policy_Seq:SCREEN-VALUE + " (" + ENTRY(INTEGER(POLCOM.Rec_Type) + 1, "Proposal,Policy,History,Deleted") + ")" + chr(10) +
              "   Proposal: " + POLCOM.Proposal:SCREEN-VALUE + " (" + LC_Product + ")" + chr(10) +
              "     Source: " + (IF POLCOM.Src_of_Bus = "0" THEN "Direct" ELSE "Accepted") + 
                               "    " + STRING(LL_Renewal,"[X]/[ ]") + " Renewal" +
                               "    " + STRING(LL_Amendment,"[X]/[ ]") + " Amendment" + chr(10) +
              "   P/Holder: " + LI_PIN:SCREEN-VALUE + " - " + LC_PINName + chr(10) +
              "    Insured: " + LI_Insured:SCREEN-VALUE + " - " + LC_InsuredName + chr(10) +
              "Policy Name: " + POLCOM.PolicyName + chr(10) +
              "   Currency: " + LC_CurCode +  "      " + 
                 (IF LL_FleetPolicy
                     THEN ("[X] " + LL_FleetPolicy:LABEL)
                     ELSE "") + chr(10) +
              
              "  Inception: " + POLCOM.Inception:SCREEN-VALUE + chr(10) +
              "     Expiry: " + POLCOM.Expiry:SCREEN-VALUE + chr(10) + chr(10) +
              "     Status: " + LC_Status:SCREEN-VALUE + chr(10) + 
              " Attachment: " + CB_RecType:SCREEN-VALUE + 
                  "     Record no: " + LI_RecNo:SCREEN-VALUE +
                               "    " + STRING(LL_UserDefined,"[X]/[ ]") + " User-Defined" + chr(10) +
              (IF LC_Name:VISIBLE
                  THEN ("       Name: " + LC_Name:SCREEN-VALUE + chr(10))
                  ELSE "") +
              (IF LI_View:VISIBLE 
                  THEN ("Description: " + ENTRY(LI_View,"Component Notes,English Details,French Details,Arabic Details") + chr(10))
                  ELSE "") +
              "   Contents:" + chr(10) + chr(10) +
                  LC_Work + chr(10) + chr(10) +
              "-----------" + chr(10) + 
              "Printed on: " + STRING(TODAY,"99/99/9999") + " at: " + STRING(TIME,"HH:MM:SS") +
                                " by: " + GC_UserID + " From Station: " + GC_Station
           LL_Work = LC_Notes:SAVE-FILE(cFileName).
   IF LL_Work THEN DO:
      RUN util\ViewFilD.w (cFileName).
   END.
   LC_Notes:SCREEN-VALUE = LC_Notes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReminderNote MAIN-WIN 
PROCEDURE ReminderNote :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = LC_Reminder.
   RUN util\InpEdit.w ("Edit Renewal Reminder Note...",
                       "This will be used to Remind you to Review this Policy on Renewal." + chr(10) +
                       "Please enter the Subject of your Reminder." + chr(10) +
                       "Note: Erase Note to Remove Reminder.",
                       INPUT-OUTPUT LC_Reminder,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work OR 
      TRIM(LC_Work) = TRIM(LC_Reminder) OR
      (LC_Reminder = "") AND NOT LL_Reminder THEN RETURN "".
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType = "6"
                  AND POLSPCL.RecNo = 0
                  AND POLSPCL.UserDefined = NO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLSPCL THEN DO:
      IF LOCKED POLSPCL THEN DO:
         MESSAGE "Someone else is Holding the Reminder Record," SKIP(1)
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "".
      END. 
      CREATE POLSPCL.
      ASSIGN POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
             POLSPCL.RecType = "6"
             POLSPCL.RecNo = 0
             POLSPCL.UserDefined = NO.
   END.
   IF LC_Reminder = "" THEN DO:
      DELETE POLSPCL.
      ASSIGN LL_Reminder = no
             LC_Reminder = "".
   END.
   ELSE DO:
      ASSIGN POLSPCL.Details = LC_Reminder
             LL_Reminder = yes.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType = "6"
                     AND POLSPCL.RecNo = 0
                     AND POLSPCL.UserDefined = NO NO-LOCK NO-ERROR.
   END.
   DISPLAY LL_Reminder WITH FRAME MAIN-FRAME.
   OPEN QUERY SPCL-BRW
          FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                             AND POLSPCL.RecType >= LC_FromType
                             AND POLSPCL.RecType <= LC_ToType 
                             AND INDEX(cHide,POLSPCL.RecType) = 0 NO-LOCK.
   APPLY "ENTRY" TO SPCL-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFile MAIN-WIN 
PROCEDURE SaveFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR DirName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN DirName  = LC_FilesLoc
          FileName = "".
   
   DO WHILE True:
      SYSTEM-DIALOG GET-FILE FileName
                    TITLE   "Save Note as User Text File"
                    FILTERS "User Text Files"  "*.UTF"
                    DEFAULT-EXTENSION "prn"
                    INITIAL-DIR DirName
                    RETURN-TO-START-DIR
                    ASK-OVERWRITE
                    SAVE-AS
                    UPDATE OK_Pressed
                 IN WINDOW MAIN-WIN.
      IF OK_Pressed THEN DO:
         IF FileName BEGINS LC_FilesLoc THEN DO:
            LL_Work = LC_Notes:SAVE-FILE(FileName).
            IF NOT LL_Work THEN DO:
               MESSAGE "File Could Not be Saved Due to an Error" SKIP
                       "Returned from the Operating System!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            MESSAGE "Text was Saved on File:" FileName SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
             LEAVE.
         END.
         MESSAGE "User-Defined Text must be Saved under the" SKIP
                 LC_FilesLoc "Directory Structure Only!" SKIP(1)
                 "Text was Not Saved - Please Retry." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         NEXT.
      END.
      MESSAGE "File was NOT SAVED - Operation Aborted!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Reminder = no
          LC_Reminder = "".
   IF NOT PRODUCT.Long_Term AND
      NOT PRODUCT.Group_Pol AND
      NOT PRODUCT.WholePeriod AND
      PRODUCT.Category <> "M" AND
      PRODUCT.Prod_Scod <> "X" THEN DO:
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType = "6"
                     AND POLSPCL.RecNo = 0
                     AND POLSPCL.UserDefined = NO NO-LOCK NO-ERROR.
      IF AVAILABLE POLSPCL THEN
         ASSIGN LL_Reminder = yes
                LC_Reminder = POLSPCL.Details.
      DISPLAY B_Reminder LL_Reminder WITH FRAME MAIN-FRAME.
      ENABLE  B_Reminder LL_Reminder WITH FRAME MAIN-FRAME.
   END.
   IF lFleetMbr THEN DO:
      ASSIGN LL_FleetPolicy:LABEL = "Fleet Member (" + cFleetMain + ")"
             LL_FleetPolicy = yes.
      DISPLAY LL_FleetPolicy.
      ENABLE LL_FleetPolicy.
       FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                      AND FLEETDET.Product  = POLCOM.Product
                      AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETDET THEN DO:
         MESSAGE "Could Not Find Fleet Policy Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = iFleetStrNo /*INTEGER(cFleetStr)*/
                      AND FLEETPOL.FleetSeq = FLEETDET.FleetSeq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN DO:
         MESSAGE "Could Not Find MAIN Fleet Policy Record:" STRING(iFleetStrNo) "/" STRING(FLEETDET.FleetSeq,"9999") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF FLEETPOL.BAProduct THEN
         LL_FleetPolicy:LABEL = "BancAssurance (" + cFleetMain + ")".
   END.
   ELSE DO:
      IF lMainFleet THEN DO:
         ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy"
                LL_FleetPolicy = yes.
         DISPLAY LL_FleetPolicy.
         ENABLE LL_FleetPolicy.

         FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo
                         AND FLEETPOL.FleetSeq  = POLCOM.Str_No NO-LOCK NO-ERROR.
         IF NOT AVAILABLE FLEETPOL THEN DO:
            MESSAGE "Could Not Find MAIN Fleet Policy Record:" POLCOM.Pol_SerNo "/" STRING(POLCOM.Str_No,"9999") SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         IF FLEETPOL.BAProduct THEN
            LL_FleetPolicy:LABEL = "BancAssurance Mother Policy".
      END.
   END.
   RUN DisablePopup.
   APPLY "ENTRY" TO SPCL-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    RUN lib\GetFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT LC_Status).
    RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_FilesLoc).
      ASSIGN LC_FilesLoc = LC_FilesLoc + "\Insur\UserText\".
    RUN lib\CanDoIt.p ("POLCOM", "EditIssued", OUTPUT LL_EditIssued).
    cHide = (IF GL_Develop THEN "" ELSE "P").
    IF P_Action <> "View" THEN
       LL_ENABLEEDIT = no.
    ELSE
       RUN lib\CanDoIt.p  ("PolCom", "EditSub", OUTPUT LL_ENABLEEDIT).
    
    ASSIGN LL_ShowErrors  = (POLCOM.Status_Code = "0") /*AND no*/
           LC_FColors     = "1,1,4,1,4,4,1,1,15"
           LC_Product     = PRODUCT.Prod_Desc
           LI_PIN         = PERSONS.PIN
           LC_PINName     = {incl\FullName.i}
           LI_Insured     = POLCOM.InsPIN
           LC_InsuredName = ""
           LC_FromType    = (IF LL_ShowErrors THEN "9" ELSE "1")
           LC_ToType      = (IF LL_ShowErrors THEN "9" ELSE "R")
           LC_ToType      = (IF GL_Develop THEN "Z" ELSE LC_ToType)
           LI_Work        = (POLCOM.Policy_Seq MODULO 100)
           LL_Renewal     = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
           LL_Proposal    = (POLCOM.Rec_Type = "0")
           LL_Amendment   = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
           LC_Work        = (IF LL_Proposal 
                                THEN (IF LL_Amendment 
                                         THEN "Policy Amendment" 
                                         ELSE (IF LL_Renewal 
                                                  THEN "Policy Renewal"
                                                  ELSE "New Business Proposal"))
                                ELSE (IF POLCOM.Rec_Type = "1"
                                         THEN "Most Recent Policy"
                                         ELSE "Policy History"))
           MAIN-WIN:TITLE = LC_Work + " - Special Conditions, Clauses, Exclusions, etc...".
    
    IF LI_Insured = LI_PIN THEN
       LC_InsuredName = LC_PINName.
    ELSE DO:
       IF LI_Insured > 0 THEN
          RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    END.
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    ASSIGN LC_CurCode  = ENTRY(1,LC_Work).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetComponentName MAIN-WIN 
FUNCTION GetComponentName RETURNS CHARACTER
  ( cType AS CHAR, iRecNo AS INT, UserDef AS LOG) :
  DEF VAR cName  AS CHAR NO-UNDO.
  IF string(cType,"X") = "6" THEN DO:
     IF UserDef THEN
        cName = "U/W Note:".
     ELSE 
        cName = (IF iRecNo = 0 THEN "Reminder" ELSE "Rejected").
     RETURN cName.
  END.
  IF string(cType,"X") = "E" AND iRecNo = 0 Then DO:
     cName = "Amendment".
     RETURN cName.
  END.
  IF string(cType,"X") = "R" AND iRecNo = 0 Then DO:
     cName = "Reinsurance".
     RETURN cName.
  END.
  IF string(cType,"X") = "7" AND iRecNo < 2 Then 
     cName = "Special Note".
  ELSE DO:
     IF cType >= "1" AND cType <= "9" THEN DO:
        IF cType = "9" AND
           iRecNo = 9 THEN
           cName = "Warnings".
        ELSE
           cName = ENTRY(INTEGER(cType), 
                   "S/Condition,S/Clause,Exclusion,Pay.Note,Med.Note,U/w Note,S/Provision,Beneficiary,** Error **,Oth.Note" ).
     END.
     ELSE DO:
        cName = "RecType: " + cType.
     END.
  END.
  RETURN cName.

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

