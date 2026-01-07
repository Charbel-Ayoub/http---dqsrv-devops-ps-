&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  root\relation.w
      PURPOSE:  Entity's Reltions
   PARAMETERS:  Input        ENTITY-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996

======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           RELATIONS
&SCOPED-DEFINE MAIN-TABLE       RELATIONS
&SCOPED-DEFINE MAIN-KEY         RELATIONS.PIN
&SCOPED-DEFINE MAIN-KEY1        RELATIONS.To_PIN
&SCOPED-DEFINE MAIN-LOG         String(RELATIONS.PIN,">>>>>>>9") + "-" + String(RELATIONS.To_PIN,">>>>>>>9")
&SCOPED-DEFINE MAIN-WHERE       WHERE RELATIONS.PIN = LI_PIN NO-LOCK, ~
                                EACH PERSONS WHERE RELATIONS.TO_PIN = PERSONS.PIN
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MAIN-DISPLAY     
&SCOPED-DEFINE MKL              {&MAIN-KEY1}
&SCOPED-DEFINE MKOFF            {&MAIN-KEY1}:SENSITIVE IN FRAME MAIN-FRAME = no
&SCOPED-DEFINE M-NXT-P          RELATIONS.Relation

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT  PARAMETER ENTITY-RECID AS RECID          NO-UNDO.
    DEF INPUT  PARAMETER WIN-HANDLE   AS WIDGET-HANDLE  NO-UNDO.
    DEF OUTPUT PARAMETER P_GOTOPIN    LIKE PERSONS.PIN  NO-UNDO.
&ELSE
    DEF VAR ENTITY-RECID AS RECID         NO-UNDO.
    DEF VAR P_GOTOPIN    LIKE PERSONS.PIN NO-UNDO.
    FIND FIRST PERSONS NO-LOCK NO-ERROR.
    IF AVAILABLE PERSONS THEN ENTITY-RECID = RECID(PERSONS).
                         ELSE ENTITY-RECID = ?.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_PIN           LIKE PERSONS.PIN        NO-UNDO.
DEF VAR LC_OtherRel      LIKE RELATIONS.Relation NO-UNDO.

DEF BUFFER B-PERSONS FOR PERSONS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES RELATIONS PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW RELATIONS.To_PIN ~
(PERSONS.FirstName +  " "  + PERSONS.Father +  " " +  PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden +  ")" )) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH RELATIONS ~
      WHERE RELATIONS.PIN = LI_PIN NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = RELATIONS.To_PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW RELATIONS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW RELATIONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Delete B_ORDER B_Reports ~
B_HELP Btn_Done MAIN-BRW B_GoToPIN 
&Scoped-Define DISPLAYED-FIELDS RELATIONS.To_PIN RELATIONS.Relation ~
RELATIONS.Notes 
&Scoped-Define DISPLAYED-OBJECTS Li_MPIN LC_MName LC_Gender LC_RelatedName ~
LC_RelatedGender LC_RelatedAs ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Gender RELATIONS.To_PIN LC_RelatedGender ~
RELATIONS.Relation RELATIONS.Notes ORDER-FILL 
&Scoped-define List-2 RELATIONS.Relation RELATIONS.Notes 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "E&xit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "&Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "&Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "&Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_GoToPIN 
     LABEL "Exit and &Seek Related PIN":L 
     SIZE 30.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP_MAIN 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_MAIN AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "&View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "&Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "&Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_Gender AS CHARACTER FORMAT "X(1)":U 
     LABEL "Gender" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_MName AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 89.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RelatedAs AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 63.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RelatedGender AS CHARACTER FORMAT "X(1)":U 
     LABEL "Gender" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_RelatedName AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 63.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_MPIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "Entities Related to PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 4 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE Btn-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.2 BY 1.86.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.2 BY 13.1.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.2 BY 1.86.

DEFINE BUTTON B_Cancel_ORDER AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help_ORDER DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_OK_ORDER AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE ORDER-RADIO AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Order 1", "1",
"Order 2", "2",
"Order 3", "3"
     SIZE 35 BY 2.48
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 60 BY 1.86.

DEFINE VARIABLE USE_PRIMARY AS LOGICAL INITIAL yes 
     LABEL "Use Primary":L 
     VIEW-AS TOGGLE-BOX
     SIZE 56 BY .95
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      RELATIONS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      RELATIONS.To_PIN COLUMN-FGCOLOR 4 COLUMN-FONT 4
      (PERSONS.FirstName +  " "  + PERSONS.Father +  " " +  PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = "") THEN ("") ELSE (" (" + PERSONS.Maiden +  ")" )) COLUMN-LABEL "Full Name" FORMAT "x(60)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 73.6 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ORDER-FRAME
     ORDER-RADIO AT ROW 1.48 COL 6 HELP
          "Select Order" NO-LABEL
     USE_PRIMARY AT ROW 4.33 COL 6 HELP
          "Check to Always use the First Index when in ~{&MAIN-TABLE} Table"
     B_OK_ORDER AT ROW 5.71 COL 4.6 HELP
          "OK & Exit"
     B_Cancel_ORDER AT ROW 5.71 COL 21.2 HELP
          "Cancel & Exit"
     B_Help_ORDER AT ROW 5.71 COL 55.8 HELP
          "Help"
     RECT-3 AT ROW 5.43 COL 3.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 21.8 ROW 3.43
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.33 COL 4.2 HELP
          "View Selected Record"
     B_Add AT ROW 1.33 COL 9.8 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.33 COL 15.4 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.33 COL 21 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.33 COL 85.6 HELP
          "Change Order"
     B_Reports AT ROW 1.33 COL 91.2 HELP
          "Generate Reports"
     B_HELP AT ROW 1.33 COL 96.8 HELP
          "Help"
     Btn_Done AT ROW 1.33 COL 102.4 HELP
          "Exit this Process"
     Li_MPIN AT ROW 1.48 COL 60.8 COLON-ALIGNED
     LC_MName AT ROW 3.1 COL 2.4 NO-LABEL
     LC_Gender AT ROW 3.1 COL 102.6 COLON-ALIGNED
     MAIN-BRW AT ROW 4.48 COL 3.4 HELP
          "Defined Relations"
     B_GoToPIN AT ROW 4.48 COL 78.2 HELP
          "Return to PERSONS and Seek Selected PIN"
     RELATIONS.To_PIN AT ROW 12.48 COL 14.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Related To"
          VIEW-AS FILL-IN 
          SIZE 12.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_RelatedName AT ROW 12.48 COL 27.2 COLON-ALIGNED NO-LABEL
     LC_RelatedGender AT ROW 12.48 COL 101.6 COLON-ALIGNED
     RELATIONS.Relation AT ROW 13.62 COL 14.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "As"
          VIEW-AS FILL-IN 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_RelatedAs AT ROW 13.62 COL 27.2 COLON-ALIGNED NO-LABEL
     RELATIONS.Notes AT ROW 14.76 COL 16.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 76.8 BY 2.38
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 17.76 COL 3.2 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 17.76 COL 19.2 HELP
          "Abort Update & Exit"
     B_HELP_MAIN AT ROW 17.76 COL 102 HELP
          "Help"
     ORDER-FILL AT ROW 1.52 COL 26.2 COLON-ALIGNED NO-LABEL
     TOOLBAR-RECT AT ROW 1.1 COL 2.4
     RECT-9 AT ROW 4.29 COL 2.4
     "Notes:" VIEW-AS TEXT
          SIZE 7 BY .76 AT ROW 14.76 COL 9.2
     Btn-RECT AT ROW 17.52 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 109.8 BY 18.67
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Entity's Relations Table"
         COLUMN             = 17.2
         ROW                = 2.67
         HEIGHT             = 18.76
         WIDTH              = 109.8
         MAX-HEIGHT         = 18.76
         MAX-WIDTH          = 109.8
         VIRTUAL-HEIGHT     = 18.76
         VIRTUAL-WIDTH      = 109.8
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.



/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW RECT-9 MAIN-FRAME */
/* SETTINGS FOR RECTANGLE Btn-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "RELATIONS-MAIN".

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "RELATIONS-FORM".

/* SETTINGS FOR BUTTON B_OK_MAIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_OK_MAIN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Gender IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_MName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_RelatedAs IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RelatedGender IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_RelatedName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Li_MPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR RELATIONS.Notes IN FRAME MAIN-FRAME
   NO-ENABLE 1 2                                                        */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RELATIONS.Relation IN FRAME MAIN-FRAME
   NO-ENABLE 1 2 EXP-LABEL                                              */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RELATIONS.To_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
ASSIGN 
       RELATIONS.To_PIN:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.RELATIONS,ims.PERSONS WHERE ims.RELATIONS ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "RELATIONS.PIN = LI_PIN"
     _JoinCode[2]      = "PERSONS.PIN = RELATIONS.To_PIN"
     _FldNameList[1]   > ims.RELATIONS.To_PIN
"RELATIONS.To_PIN" ? ? "integer" ? 4 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" "" +  PERSONS.Family +  IF (TRIM(PERSONS.Maiden) = """") THEN ("""") ELSE ("" ("" + PERSONS.Maiden +  "")"" ))" "Full Name" "x(60)" ? ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   ASSIGN B_GoToPIN:SENSITIVE = no. 
   {incl\TM-Add.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-FRAME /* Cancel */
DO:
   {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   &SCOPED-DEFINE M-MSG      "Relation with: " + string({&MAIN-KEY1},">>>>>>>9") SKIP(1) ~
                             "Proceed with DELETE"
    
    {incl\TM-Del.i}
  
   &UNDEFINE M-MSG

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   ASSIGN B_GoToPIN:SENSITIVE = no.    
   {incl\TM-Edit.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GoToPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GoToPIN MAIN-WIN
ON CHOOSE OF B_GoToPIN IN FRAME MAIN-FRAME /* Exit and Seek Related PIN */
DO:
   ASSIGN P_GOTOPIN = RELATIONS.To_PIN.
   APPLY "CHOOSE" TO Btn_Done.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-FRAME /* OK */
DO:
   {incl\TM-OKM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
  {incl\TM-OKORD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ORDER MAIN-WIN
ON CHOOSE OF B_ORDER IN FRAME MAIN-FRAME /* Order */
DO:
   {incl\TM-Order.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   {incl\TM-Reprt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
   IF AVAILABLE RELATIONS THEN DO:
      Btn-RECT:VISIBLE = no.
      DISABLE &IF DEFINED(MKL) > 0 &THEN
               {&MKL}
              &ENDIF
               {&LIST-2}
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   
   IF AVAILABLE RELATIONS THEN DO:
      ASSIGN B_GoToPIN:SENSITIVE = yes
             LC_RelatedGender = PERSONS.Gender
             LC_RelatedName   = {incl\FullName.i}
             RELATIONS.Notes:READ-ONLY      = yes
             RELATIONS.Notes:SENSITIVE      = yes.
      CASE LC_Gender:
           WHEN "M" OR WHEN "F" THEN DO:
                IF INDEX("MF",LC_RelatedGender) > 0
                THEN RELATIONS.Relation:PRIVATE-DATA = "PP".
                ELSE RELATIONS.Relation:PRIVATE-DATA = "PI".
           END.
           WHEN "J" THEN DO:
                RELATIONS.Relation:PRIVATE-DATA = "JN".
           END.
           OTHERWISE DO:
                IF INDEX("MF",LC_RelatedGender) > 0
                THEN RELATIONS.Relation:PRIVATE-DATA = "IP".
                ELSE RELATIONS.Relation:PRIVATE-DATA = "II".
           END.
      END CASE.
      RELATIONS.Relation:PRIVATE-DATA = "HELP-TBL:Relations-" + 
                                        RELATIONS.Relation:PRIVATE-DATA.
      RUN lib\GetFull.p (SUBSTR(RELATIONS.Relation:PRIVATE-DATA,10), 
                         RELATIONS.Relation, "0", no, 
                         OUTPUT LC_RelatedAs).
      ASSIGN LC_RelatedName:SCREEN-VALUE   = LC_RelatedName
             LC_RelatedGender:SCREEN-VALUE = LC_RelatedGender
             LC_RelatedAs:SCREEN-VALUE     = LC_RelatedAs.
   END.
   ELSE
      ASSIGN RELATIONS.To_PIN:SCREEN-VALUE = ""
             RELATIONS.Relation:SCREEN-VALUE = ""
             RELATIONS.Notes:SCREEN-VALUE = ""
             LC_RelatedName:SCREEN-VALUE = ""
             LC_RelatedAs:SCREEN-VALUE = ""
             LC_RelatedGender:SCREEN-VALUE = ""
             B_GoToPIN:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RELATIONS.Relation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RELATIONS.Relation MAIN-WIN
ON HELP OF RELATIONS.Relation IN FRAME MAIN-FRAME /* As */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_RelatedAs
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RELATIONS.Relation MAIN-WIN
ON LEAVE OF RELATIONS.Relation IN FRAME MAIN-FRAME /* As */
DO:
   ASSIGN {&SELF-NAME}.
   FIND CODES WHERE CODES.Tbl_Name = SUBSTR(RELATIONS.Relation:PRIVATE-DATA,10)
                AND CODES.Code     = RELATIONS.Relation
                 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      ASSIGN LC_RelatedAs:SCREEN-VALUE = "*** Not Found ***".
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME} = "D" THEN DO:
      MESSAGE "This is Not How you Create a DOUBLE Relation!" SKIP(1)
              "Double Relations Must go through the Process"  SKIP
              "of Building a List of Probably Doubles, then"  SKIP
              "assigning the Double Relation in the Process"  SKIP
              "named [ Manage Doubles]. Check IMS.2 Help to"  SKIP
              "read more about this Subject."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_RelatedAs:SCREEN-VALUE = CODES.Eng_Full
          LC_OtherRel = CODES.Eng_Short.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RELATIONS.To_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RELATIONS.To_PIN MAIN-WIN
ON HELP OF RELATIONS.To_PIN IN FRAME MAIN-FRAME /* Related To */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_RelatedName
  &SCOPED-DEFINE DISPLAY-MSG       no
  &SCOPED-DEFINE DEF-FILTER        ""
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE DEF-FILTER
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RELATIONS.To_PIN MAIN-WIN
ON LEAVE OF RELATIONS.To_PIN IN FRAME MAIN-FRAME /* Related To */
DO:
   DEF VAR LI_PINNO AS INT NO-UNDO.
   ASSIGN LI_PINNO = INTEGER({&SELF-NAME}:SCREEN-VALUE).
   {incl\IfHelpGo.i}
   IF LI_PINNO = 0 OR
      LI_PINNO = LI_PIN THEN
      {incl\MsgRNA.i "RS2002"}
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN    = LI_PIN 
                      AND MAIN-BUFFER.To_PIN = LI_PINNO
                       NO-LOCK NO-ERROR.
   IF AVAILABLE MAIN-BUFFER THEN DO:
      IF RECID({&MAIN-TABLE}) <> RECID(MAIN-BUFFER) THEN DO:
         RUN AppMsg IN DQ-LIB1 ("GN0201", "E", OUTPUT LC_WORK).
         RETURN NO-APPLY.
      END.
   END.
   FIND B-PERSONS WHERE B-PERSONS.PIN = LI_PINNO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PERSONS THEN DO:
      ASSIGN LC_RelatedName:SCREEN-VALUE = "*** PIN Not Found ***".
      APPLY "HELP" TO {&SELF-NAME}.
      RETURN NO-APPLY.
   END.
   RUN lib\GetPName.p (LI_PINNO, no, OUTPUT LC_WORK).
   ASSIGN LC_RelatedName              = B-PERSONS.FirstName + " " +
                                        B-PERSONS.Father + " " +
                                        B-PERSONS.Family
          LC_RelatedName:SCREEN-VALUE = LC_RelatedName
          LC_RelatedGender = B-PERSONS.Gender.
   IF B-PERSONS.Status_Code = "7" THEN DO:  /* DOUBLE */
      MESSAGE LC_RelatedName "is a DOUBLE of another PIN" SKIP
              "You may Not use him in this Relation!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}.
   CASE LC_Gender:
        WHEN "M" OR WHEN "F" THEN DO:
             IF LC_RelatedGender = "J" THEN
                {incl\MsgRNA.i "RS2020"}
             
             IF INDEX("MF",LC_RelatedGender) > 0
             THEN RELATIONS.Relation:PRIVATE-DATA = "PP".
             ELSE RELATIONS.Relation:PRIVATE-DATA = "PI".
        END.
        WHEN "J" THEN DO:
             RELATIONS.Relation:PRIVATE-DATA = "JN".
        END.
        OTHERWISE DO:
             IF INDEX("MF",LC_RelatedGender) > 0
             THEN RELATIONS.Relation:PRIVATE-DATA = "IP".
             ELSE RELATIONS.Relation:PRIVATE-DATA = "II".
        END.
   END CASE.
   RELATIONS.Relation:PRIVATE-DATA = "HELP-TBL:Relations-" + 
                                     RELATIONS.Relation:PRIVATE-DATA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND PERSONS WHERE RECID(PERSONS) = ENTITY-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
IF PERSONS.Status_Code = "7" THEN DO:  /* DOUBLE */
   LC_Work = {incl\FullName.i}.
   MESSAGE LC_Work "is a DOUBLE of another PIN" SKIP
           "You may Not Relate him with another PIN!"
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.

ASSIGN LI_PIN    = PERSONS.PIN
       LI_MPIN   = PERSONS.PIN
       LC_MNAME  = {incl\FullName.i}
       LC_Gender = PERSONS.Gender
       P_GOTOPIN = 0.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
{incl\NoWindow.i}
&ELSE
{incl\UIB_NOW.i}
&ENDIF

ASSIGN CURRENT-WINDOW:TITLE = "Person Relations".

{incl\TM-Main1.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLb1.i}                   /* TBLMAINT  Template Library           */

{root\Relation.msc}                /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
  HIDE FRAME ORDER-FRAME.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
  DISPLAY Li_MPIN LC_MName LC_Gender LC_RelatedName LC_RelatedGender 
          LC_RelatedAs ORDER-FILL 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE RELATIONS THEN 
    DISPLAY RELATIONS.To_PIN RELATIONS.Relation RELATIONS.Notes 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done MAIN-BRW 
         B_GoToPIN 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME.
  ENABLE ORDER-RADIO USE_PRIMARY RECT-3 B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* ----------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW based on EACH BUTTON's PRIVATE-DATA which 
              holds the Security Vector.
  Parameters:  <none>
       Notes:       
-----------------------------------------------------------------*/
  {incl\TM-IPUB1.i}
  
  /*** Note: In case you wish to add a new Button then insert the
             following lines

  IF MAIN-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0 THEN
     ASSIGN B_xxxx:SENSITIVE = yes AND (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
            B_yyyy:SENSITIVE = yes AND (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
            etc... .
   ELSE
     ASSIGN B_xxxx:SENSITIVE = no
            B_yyyy:SENSITIVE = no
            etc... .

   where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
   if the relative Browse contains any record, otherwise it will not.

  ***/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


