&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-RELATIONS FOR RELATIONS.
DEFINE BUFFER R-RELATIONS FOR RELATIONS.
DEFINE TEMP-TABLE T-RELATIONS NO-UNDO LIKE RELATIONS
       FIELD SameAs AS CHAR FORMAT "X(8)"
       FIELD IsUsed AS LOG FORMAT "/no".
DEFINE BUFFER X-PERSONS FOR PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-Frame 
/*------------------------------------------------------------------------
         File: util\Doubles.w
  Description: Solve Doubles
  Input Param: 
------------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}
{incl\GetProg.i}
{incl\ExcelDef.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRun.i}
&ENDIF
/* Local Variable Definitions ---                                       */
DEF VAR LC_Program    AS CHAR        NO-UNDO.
DEF VAR LI_PIN        AS INT         NO-UNDO.
DEF VAR CRLF          AS CHAR        NO-UNDO.
DEF VAR LC_Work       AS CHAR        NO-UNDO.
DEF VAR LI_Work       AS INT         NO-UNDO.
DEF VAR LL_Work       AS LOG         NO-UNDO.
DEF VAR LC_CorLang    AS CHAR        NO-UNDO.
DEF VAR LI_GrpSerNo   AS INT         NO-UNDO.
DEF VAR LC_NotFound   AS CHAR        NO-UNDO.
DEF VAR LC_HitNotes   AS CHAR        NO-UNDO.
DEF VAR LC_Words      AS CHAR        NO-UNDO.
DEF VAR i             AS INT         NO-UNDO.
DEF VAR LI_SeekPIN    AS INT         NO-UNDO.
DEF VAR LI_DuplPIN    AS INT         NO-UNDO.
DEF VAR LI_DuplDate   AS INT         NO-UNDO.
DEF VAR LC_DuplGender AS CHAR        NO-UNDO.
DEF VAR LI_AmbPIN     AS INT         NO-UNDO.
DEF VAR LI_AmbDate    AS INT         NO-UNDO.
DEF VAR LC_AmbGender  AS CHAR        NO-UNDO.
DEF VAR LC_Focus      AS CHAR        NO-UNDO.
DEF VAR LL_Reopen     AS LOG         NO-UNDO.
DEF VAR LR_Recid      AS RECID       NO-UNDO.
DEF VAR LR_AmbRecid   AS RECID       NO-UNDO.
DEF VAR LC_OldList    AS CHAR        NO-UNDO.
DEF VAR LC_List       AS CHAR        NO-UNDO.
DEF VAR LC_First      AS CHAR        NO-UNDO.
DEF VAR LC_Father     AS CHAR        NO-UNDO.
DEF VAR LC_Family     AS CHAR        NO-UNDO.
DEF VAR LC_Maiden     AS CHAR        NO-UNDO.
DEF VAR LI_From       AS INT         NO-UNDO.
DEF VAR LI_To         AS INT         NO-UNDO.
DEF VAR LC_Unique     AS CHAR        NO-UNDO.
DEF VAR LL_AmdDone    AS LOG         NO-UNDO.
DEF VAR LL_CanDoIt    AS LOG         NO-UNDO.
DEF VAR MAIN-REC  AS RECID NO-UNDO.
DEF VAR iSavedRecID AS RECID NO-UNDO.
DEF VAR whMain AS WIDGET-HANDLE NO-UNDO.
DEF VAR LI_Option AS INT NO-UNDO.
DEF VAR iUnpaidPIN AS INT NO-UNDO.
DEF VAR iUpToPIN AS INT INIT 0 NO-UNDO.
DEF VAR cFilter AS CHAR NO-UNDO.

DEF VAR cFileName           AS CHAR  NO-UNDO.
DEF VAR iXNRec              AS INT   NO-UNDO.

    DEF VAR cFilePath   AS CHAR NO-UNDO.
    DEF VAR ctodate     AS CHAR NO-UNDO.
    DEF VAR cTitle      AS CHAR NO-UNDO.
    Def VAR lBuff       AS LOG  NO-UNDO.
    DEF VAR cBuff       AS CHAR NO-UNDO.
    DEF VAR cName       AS CHAR NO-UNDO.
    DEF VAR cDblDob     AS CHAR NO-UNDO.
    DEF VAR cDoB        AS CHAR NO-UNDO.
    DEF VAR cDblGender  AS CHAR NO-UNDO.
    DEF VAR cFiller     AS CHAR NO-UNDO.
    DEF VAR cGender     AS CHAR NO-UNDO.
    DEF VAR iKeypin     AS INT  NO-UNDO.
    DEF VAR ipin        AS INT  NO-UNDO.
    DEF VAR idblpin     AS INT  NO-UNDO.
    DEF VAR ictr        AS INT  NO-UNDO.


DEF NEW SHARED VAR LL_CanEdit    AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_Holder      AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_Insured     AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_Account     AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_Relation    AS LOG     NO-UNDO.

DEF BUFFER B-PERSONS  FOR PERSONS.
DEF BUFFER C-PERSONS  FOR PERSONS.
DEF BUFFER B1-PERSONS FOR PERSONS.
DEF BUFFER B2-PERSONS FOR PERSONS.
DEF BUFFER B-ADDRESS  FOR ADDRESS.
DEF BUFFER B-DOUBLES  FOR DOUBLES.

DEFINE STREAM X-STREAM.
DEF NEW SHARED STREAM OUT-STREAM.
DEF VAR LL_CanReplace   AS LOG NO-UNDO.


DEF VAR cAMBPID AS CHAR NO-UNDO.
DEF VAR cDPLPID AS CHAR NO-UNDO.
DEF VAR cAmbProf AS CHAR NO-UNDO.
DEF VAR cDuplProf AS CHAR NO-UNDO.

DEF TEMP-TABLE T-AMBPID NO-UNDO
    FIELD SourcePIN LIKE PERFORID.SourcePIN
    FIELD SourceName AS CHAR FORMAT "X(30)"
    FIELD PersonID LIKE PERFORID.PersonID
    INDEX T-AMBAGT SourcePIN.

DEF TEMP-TABLE T-DPLPID NO-UNDO
    FIELD SourcePIN LIKE PERFORID.SourcePIN
    FIELD SourceName AS CHAR FORMAT "X(30)"
    FIELD PersonID LIKE PERFORID.PersonID
    INDEX T-DPLAGT SourcePIN.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-Frame
&Scoped-define BROWSE-NAME DADR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES B-ADDRESS B-RELATIONS B2-PERSONS T-RELATIONS ~
C-PERSONS ADDRESS DOUBLES PERSONS RELATIONS B1-PERSONS

/* Definitions for BROWSE DADR-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-DADR-BRW B-ADDRESS.Adr_Seq   
&Scoped-define ENABLED-FIELDS-IN-QUERY-DADR-BRW   
&Scoped-define SELF-NAME DADR-BRW
&Scoped-define QUERY-STRING-DADR-BRW FOR EACH B-ADDRESS       WHERE B-ADDRESS.PIN = RELATIONS.To_PIN NO-LOCK
&Scoped-define OPEN-QUERY-DADR-BRW OPEN QUERY {&SELF-NAME} FOR EACH B-ADDRESS       WHERE B-ADDRESS.PIN = RELATIONS.To_PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DADR-BRW B-ADDRESS
&Scoped-define FIRST-TABLE-IN-QUERY-DADR-BRW B-ADDRESS


/* Definitions for BROWSE DREL-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-DREL-BRW B-RELATIONS.To_PIN B-RELATIONS.Relation (IF (INDEX("MF",B2-PERSONS.Gender) > 0) THEN (B2-PERSONS.FirstName + " " + B2-PERSONS.Father + " " + B2-PERSONS.Family + IF (B2-PERSONS.Maiden <> "" ) THEN (" (" + B2-PERSONS.Maiden + ")" ) ELSE ("")) ELSE (B2-PERSONS.FirstName + " (" + B2-PERSONS.Maiden + ")" ) ) + " (" + (IF (B2-PERSONS.DOB_Day > 0) THEN (String(B2-PERSONS.DOB_Day,"99/")) ELSE ("")) + (IF (B2-PERSONS.DOB_Month > 0) THEN (String(B2-PERSONS.DOB_Month,"99/")) ELSE ("")) + (IF (B2-PERSONS.DOB_Year > 0) THEN (String(B2-PERSONS.DOB_Year,"9999")) ELSE ("")) + ")"   
&Scoped-define ENABLED-FIELDS-IN-QUERY-DREL-BRW   
&Scoped-define SELF-NAME DREL-BRW
&Scoped-define QUERY-STRING-DREL-BRW FOR EACH B-RELATIONS       WHERE B-RELATIONS.PIN = T-RELATIONS.PIN NO-LOCK, ~
             EACH B2-PERSONS WHERE B2-PERSONS.PIN = B-RELATIONS.To_PIN NO-LOCK
&Scoped-define OPEN-QUERY-DREL-BRW OPEN QUERY {&SELF-NAME} FOR EACH B-RELATIONS       WHERE B-RELATIONS.PIN = T-RELATIONS.PIN NO-LOCK, ~
             EACH B2-PERSONS WHERE B2-PERSONS.PIN = B-RELATIONS.To_PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DREL-BRW B-RELATIONS B2-PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-DREL-BRW B-RELATIONS
&Scoped-define SECOND-TABLE-IN-QUERY-DREL-BRW B2-PERSONS


/* Definitions for BROWSE DUPL-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-DUPL-BRW T-RELATIONS.To_PIN IF (INDEX("MF",C-PERSONS.Gender) > 0) THEN (C-PERSONS.FirstName + " " + C-PERSONS.Father + " " + C-PERSONS.Family + IF (C-PERSONS.Maiden <> "" ) THEN (" (" + C-PERSONS.Maiden + ")" ) ELSE ("")) ELSE (C-PERSONS.FirstName + " (" + C-PERSONS.Maiden + ")" ) C-PERSONS.Gender (IF (C-PERSONS.DOB_Day > 0) THEN (String(C-PERSONS.DOB_Day,"99/")) ELSE ("")) + (IF (C-PERSONS.DOB_Month > 0) THEN (String(C-PERSONS.DOB_Month,"99/")) ELSE ("")) + (IF (C-PERSONS.DOB_Year > 0) THEN (String(C-PERSONS.DOB_Year,"9999")) ELSE ("")) IF (INDEX("MF",C-PERSONS.Gender) > 0) THEN Entry(Integer(C-PERSONS.Marital) + 1,",Sgl,Mar,Dvr,Wid,Sep,,,,") ELSE "" (IF T-RELATIONS.IsUsed = ? THEN "???" ELSE STRING(T-RELATIONS.IsUsed, "/NO")) T-RELATIONS.SameAs C-PERSONS.Prof_Code   
&Scoped-define ENABLED-FIELDS-IN-QUERY-DUPL-BRW   
&Scoped-define SELF-NAME DUPL-BRW
&Scoped-define QUERY-STRING-DUPL-BRW FOR EACH T-RELATIONS       WHERE T-RELATIONS.PIN = LI_PIN NO-LOCK, ~
             EACH C-PERSONS WHERE C-PERSONS.PIN = T-RELATIONS.To_PIN NO-LOCK
&Scoped-define OPEN-QUERY-DUPL-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-RELATIONS       WHERE T-RELATIONS.PIN = LI_PIN NO-LOCK, ~
             EACH C-PERSONS WHERE C-PERSONS.PIN = T-RELATIONS.To_PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DUPL-BRW T-RELATIONS C-PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-DUPL-BRW T-RELATIONS
&Scoped-define SECOND-TABLE-IN-QUERY-DUPL-BRW C-PERSONS


/* Definitions for BROWSE MADR-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MADR-BRW ADDRESS.Adr_Seq 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MADR-BRW 
&Scoped-define QUERY-STRING-MADR-BRW FOR EACH ADDRESS ~
      WHERE ADDRESS.PIN = LI_MainPIN NO-LOCK
&Scoped-define OPEN-QUERY-MADR-BRW OPEN QUERY MADR-BRW FOR EACH ADDRESS ~
      WHERE ADDRESS.PIN = LI_MainPIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MADR-BRW ADDRESS
&Scoped-define FIRST-TABLE-IN-QUERY-MADR-BRW ADDRESS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW DOUBLES.PIN ~
(IF (DOUBLES.NewPIN > 0) THEN (IF(DOUBLES.NewPIN = DOUBLES.PIN) THEN "(u) " ELSE (IF DOUBLES.IsUpdated THEN "(du)" ELSE "(d) ")) ELSE ("")) +  IF (INDEX("MF",PERSONS.Gender) > 0) THEN (PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  IF (PERSONS.Maiden <>  "" ) THEN (" (" + PERSONS.Maiden +  ")" ) ELSE ("")) ELSE (PERSONS.FirstName +  " ("  + PERSONS.Maiden +  ")" ) ~
PERSONS.Gender ~
(IF (PERSONS.DOB_Day > 0) THEN (String(PERSONS.DOB_Day,"99/")) ELSE ("")) +  (IF (PERSONS.DOB_Month > 0) THEN (String(PERSONS.DOB_Month,"99/")) ELSE ("")) +  (IF (PERSONS.DOB_Year > 0) THEN (String(PERSONS.DOB_Year,"9999")) ELSE ("")) ~
IF (INDEX("MF",PERSONS.Gender) > 0) THEN Entry(Integer(PERSONS.Marital) + 1,",Sgl,Mar,Dvr,Wid,Sep,,,,") ELSE "" ~
DOUBLES.IsUsed ~
IF (DOUBLES.NewPIN = 0) THEN ("") ELSE ( IF (DOUBLES.NewPIN = DOUBLES.PIN) THEN ("Unique") ELSE (Trim(String(DOUBLES.NewPIN,">>>>>>>9")))) ~
PERSONS.Prof_Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH DOUBLES NO-LOCK, ~
      EACH PERSONS OF DOUBLES NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH DOUBLES NO-LOCK, ~
      EACH PERSONS OF DOUBLES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW DOUBLES PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW DOUBLES
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for BROWSE MREL-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MREL-BRW RELATIONS.To_PIN RELATIONS.Relation (IF (INDEX("MF",B1-PERSONS.Gender) > 0) THEN (B1-PERSONS.FirstName + " " + B1-PERSONS.Father + " " + B1-PERSONS.Family + IF (B1-PERSONS.Maiden <> "" ) THEN (" (" + B1-PERSONS.Maiden + ")" ) ELSE ("")) ELSE (B1-PERSONS.FirstName + " (" + B1-PERSONS.Maiden + ")" )) + " (" + (IF (B1-PERSONS.DOB_Day > 0) THEN (String(B1-PERSONS.DOB_Day,"99/")) ELSE ("")) + (IF (B1-PERSONS.DOB_Month > 0) THEN (String(B1-PERSONS.DOB_Month,"99/")) ELSE ("")) + (IF (B1-PERSONS.DOB_Year > 0) THEN (String(B1-PERSONS.DOB_Year,"9999")) ELSE ("")) + ")"   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MREL-BRW   
&Scoped-define SELF-NAME MREL-BRW
&Scoped-define QUERY-STRING-MREL-BRW FOR EACH RELATIONS       WHERE RELATIONS.PIN = DOUBLES.PIN NO-LOCK, ~
             EACH B1-PERSONS WHERE B1-PERSONS.PIN = RELATIONS.To_PIN NO-LOCK
&Scoped-define OPEN-QUERY-MREL-BRW OPEN QUERY {&SELF-NAME} FOR EACH RELATIONS       WHERE RELATIONS.PIN = DOUBLES.PIN NO-LOCK, ~
             EACH B1-PERSONS WHERE B1-PERSONS.PIN = RELATIONS.To_PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MREL-BRW RELATIONS B1-PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MREL-BRW RELATIONS
&Scoped-define SECOND-TABLE-IN-QUERY-MREL-BRW B1-PERSONS


/* Definitions for DIALOG-BOX MAIN-Frame                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS CB_Option B_Accounts MAIN-BRW MADR-BRW ~
MAIN-ADR LL_PHolder LL_Insured B_Edit LL_Accounts LL_Agent MREL-BRW ~
LC_AmbFull B_IsUnique B_SameAs B_GoTo B_Find Bn_Unpaid LC_DuplFull iGoTo ~
DUPL-BRW DADR-BRW DAIN-ADR LL_PHolder1 LL_Insured1 B_Insured LL_Accounts1 ~
LL_Agent1 DREL-BRW B_Open B_Portfolio B_Print B_Print-2 B_SeekPIN ~
B_WhereUsed Btn_OK RECT-10 
&Scoped-Define DISPLAYED-OBJECTS CB_Option MAIN-ADR LL_PHolder LL_Insured ~
LL_Accounts LL_Agent LC_AmbFull LC_DuplFull iGoTo DAIN-ADR LL_PHolder1 ~
LL_Insured1 LL_Accounts1 LL_Agent1 LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetDouble MAIN-Frame 
FUNCTION GetDouble RETURNS CHARACTER
  ( PI_PIN AS INT)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-DREL-BRW 
       MENU-ITEM m_ViewTRelationPerson LABEL "View Person"   
       RULE
       MENU-ITEM m_BringBRelationOnFile LABEL "Bring on File" 
       MENU-ITEM m_GoToBRelationPIN LABEL "Go To PIN"     .

DEFINE MENU POPUP-MENU-DUPL-BRW 
       MENU-ITEM m_GotoPerson   LABEL "&Go to Person" 
       MENU-ITEM m_BringonFile  LABEL "&Bring on File"
       RULE
       MENU-ITEM m_ViewDuplPerson LABEL "&View Person"  
       MENU-ITEM m_EditDuplPerson LABEL "&Edit Person"  
       RULE
       MENU-ITEM m_Remove       LABEL "Remove From Duplicates List".

DEFINE MENU POPUP-MENU-MAIN-BRW 
       MENU-ITEM m_ViewAmbPerson LABEL "&View Person"  
       MENU-ITEM m_EditAmbPerson LABEL "&Edit Person"  
       MENU-ITEM m_DeleteRecord LABEL "Delete Record" 
       RULE
       MENU-ITEM m_SearchAmbfor LABEL "&Search for..."
       RULE
       MENU-ITEM m_UndoAssignement LABEL "Undo &Assignement"
       RULE
       MENU-ITEM m_Refresh_Ambiguous_Records LABEL "Refresh Ambiguous Records".

DEFINE MENU POPUP-MENU-MREL-BRW 
       MENU-ITEM m_ViewRelationPerson LABEL "View Person"   
       RULE
       MENU-ITEM m_BringRelationOnFile LABEL "Bring on File" 
       MENU-ITEM m_GoToRelationPIN LABEL "Go To PIN"     .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Unpaid 
     LABEL "Unpaid" 
     SIZE 14 BY 1.14 TOOLTIP "Show Unpaid"
     FONT 4.

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U NO-FOCUS
     LABEL "Done" 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Accounts  NO-FOCUS
     LABEL "Accounts":L 
     SIZE 14 BY 1.14 TOOLTIP "View Current Accounts"
     FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U NO-FOCUS
     LABEL "Edit Person":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Person Record".

DEFINE BUTTON B_Find 
     IMAGE-UP FILE "icons\query1_u":U
     IMAGE-DOWN FILE "icons\query1_d":U
     IMAGE-INSENSITIVE FILE "icons\query1_h":U NO-FOCUS
     LABEL "Find Person":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Manual Alpha-Seach".

DEFINE BUTTON B_GoTo 
     LABEL "&Go to" 
     SIZE 20.6 BY 1.14 TOOLTIP "Go to PIN:"
     FGCOLOR 9 FONT 4.

DEFINE BUTTON B_Insured  NO-FOCUS
     LABEL "Where Insured?":L 
     SIZE 20 BY 1.14 TOOLTIP "View Where Insured"
     FONT 4.

DEFINE BUTTON B_IsUnique 
     LABEL "Is &Unique" 
     SIZE 20.6 BY 1.14 TOOLTIP "is Unique"
     FGCOLOR 9 FONT 4.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U NO-FOCUS
     LABEL "View Details":L 
     SIZE 5.6 BY 1.24 TOOLTIP "View Detailed Record".

DEFINE BUTTON B_Portfolio  NO-FOCUS
     LABEL "Policies":L 
     SIZE 14 BY 1.14 TOOLTIP "View Detailed Policies"
     FONT 4.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons/print_u.bmp":U
     IMAGE-DOWN FILE "icons/print_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/print_h.bmp":U NO-FOCUS
     LABEL "Print List":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Manage Lists".

DEFINE BUTTON B_Print-2 
     IMAGE-UP FILE "icons/sprint.bmp":U NO-FOCUS FLAT-BUTTON
     LABEL "Print List":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Case(s)".

DEFINE BUTTON B_Refresh 
     LABEL "&Refresh List" 
     SIZE 15.8 BY 1.14 TOOLTIP "Refresh List"
     FONT 4.

DEFINE BUTTON B_SameAs 
     LABEL "xyz Replaces 989" 
     SIZE 61 BY 1.14
     FGCOLOR 9 FONT 23.

DEFINE BUTTON B_SeekPIN  NO-FOCUS
     LABEL "Seek PIN":L 
     SIZE 14 BY 1 TOOLTIP "Seek Entered PIN"
     FONT 4.

DEFINE BUTTON B_ShowOne 
     LABEL "Show Only" 
     SIZE 30 BY 1.14 TOOLTIP "Show Only PIN"
     FONT 4.

DEFINE BUTTON B_WhereUsed  NO-FOCUS
     LABEL "Where Used?":L 
     SIZE 20 BY 1.14 TOOLTIP "View Where PIN is Used"
     FONT 4.

DEFINE VARIABLE CB_Option AS CHARACTER FORMAT "X(256)":U INITIAL "1- All Cases on File (Not Updated)" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "1- All Cases on File (Not Updated)","2- Pending Cases Only","3- Solved Cases To Update","4- Solved and Updated Cases" 
     DROP-DOWN-LIST
     SIZE 43.2 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE DAIN-ADR AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 40 BY 4.43 TOOLTIP "Selected Double Address(es)"
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AmbFull AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 103.8 BY 2.14
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DuplFull AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 103.8 BY 2.14
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE MAIN-ADR AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 40 BY 4.43 TOOLTIP "Ambiguous Person's Address(es)"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE iGoTo AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 11.6 BY 1
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Is the Same As" 
      VIEW-AS TEXT 
     SIZE 17.8 BY .62 TOOLTIP "Ambiguous Person's Status"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 49.6 BY 1.62.

DEFINE VARIABLE LL_Accounts AS LOGICAL INITIAL no 
     LABEL "A/c" 
     VIEW-AS TOGGLE-BOX
     SIZE 8 BY .62 TOOLTIP "has Current Accounts"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Accounts1 AS LOGICAL INITIAL no 
     LABEL "A/c" 
     VIEW-AS TOGGLE-BOX
     SIZE 8 BY .62 TOOLTIP "has Current Accounts"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Agent AS LOGICAL INITIAL no 
     LABEL "Agent" 
     VIEW-AS TOGGLE-BOX
     SIZE 10 BY .62 TOOLTIP "is Agent/Broker"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Agent1 AS LOGICAL INITIAL no 
     LABEL "Agent" 
     VIEW-AS TOGGLE-BOX
     SIZE 10 BY .62 TOOLTIP "is Agent/Broker"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Insured AS LOGICAL INITIAL no 
     LABEL "Insured" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.2 BY .62 TOOLTIP "is/was Insured"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Insured1 AS LOGICAL INITIAL no 
     LABEL "Insured" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.2 BY .62 TOOLTIP "is/was Insured"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PHolder AS LOGICAL INITIAL no 
     LABEL "P/Holder" 
     VIEW-AS TOGGLE-BOX
     SIZE 13 BY .62 TOOLTIP "is/was a Policy Holder"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PHolder1 AS LOGICAL INITIAL no 
     LABEL "P/Holder" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .62 TOOLTIP "is/was a Policy Holder"
     FGCOLOR 9 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY DADR-BRW FOR 
      B-ADDRESS SCROLLING.

DEFINE QUERY DREL-BRW FOR 
      B-RELATIONS, 
      B2-PERSONS SCROLLING.

DEFINE QUERY DUPL-BRW FOR 
      T-RELATIONS, 
      C-PERSONS SCROLLING.

DEFINE QUERY MADR-BRW FOR 
      ADDRESS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      DOUBLES, 
      PERSONS SCROLLING.

DEFINE QUERY MREL-BRW FOR 
      RELATIONS, 
      B1-PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DADR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DADR-BRW MAIN-Frame _FREEFORM
  QUERY DADR-BRW DISPLAY
      B-ADDRESS.Adr_Seq COLUMN-LABEL "Adr" COLUMN-FGCOLOR 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS NO-TAB-STOP SIZE 9 BY 4.43
         BGCOLOR 15 FGCOLOR 4 FONT 8 EXPANDABLE TOOLTIP "Selected Double Address(es)".

DEFINE BROWSE DREL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DREL-BRW MAIN-Frame _FREEFORM
  QUERY DREL-BRW NO-LOCK DISPLAY
      B-RELATIONS.To_PIN COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 8
      B-RELATIONS.Relation COLUMN-LABEL "R" COLUMN-FONT 4
      (IF (INDEX("MF",B2-PERSONS.Gender) > 0) THEN 
          (B2-PERSONS.FirstName +  " "  + B2-PERSONS.Father +  " "  + B2-PERSONS.Family +  
              IF (B2-PERSONS.Maiden <>  "" ) THEN (" (" + B2-PERSONS.Maiden +  ")" ) ELSE ("")) 
                  ELSE (B2-PERSONS.FirstName +  " ("  + B2-PERSONS.Maiden +  ")" ) ) +  " (" +
                      (IF (B2-PERSONS.DOB_Day > 0) THEN (String(B2-PERSONS.DOB_Day,"99/")) ELSE ("")) +
                      (IF (B2-PERSONS.DOB_Month > 0) THEN (String(B2-PERSONS.DOB_Month,"99/")) ELSE ("")) +
                      (IF (B2-PERSONS.DOB_Year > 0) THEN 
                      (String(B2-PERSONS.DOB_Year,"9999")) ELSE ("")) + ")"
          COLUMN-LABEL "Related Person" FORMAT "X(65)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS NO-TAB-STOP SIZE 49.2 BY 3.38
         FGCOLOR 4 FONT 4 EXPANDABLE TOOLTIP "Selected Double Relations".

DEFINE BROWSE DUPL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DUPL-BRW MAIN-Frame _FREEFORM
  QUERY DUPL-BRW NO-LOCK DISPLAY
      T-RELATIONS.To_PIN COLUMN-LABEL "PIN" COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 8
      IF (INDEX("MF",C-PERSONS.Gender) > 0) THEN (C-PERSONS.FirstName +  " "  + C-PERSONS.Father +  " "  + C-PERSONS.Family +  IF (C-PERSONS.Maiden <>  "" ) THEN (" (" + C-PERSONS.Maiden +  ")" ) ELSE ("")) ELSE (C-PERSONS.FirstName +  " ("  + C-PERSONS.Maiden +  ")" ) COLUMN-LABEL "Possible Doubles" FORMAT "X(45)"
      C-PERSONS.Gender COLUMN-LABEL "G" 
      (IF (C-PERSONS.DOB_Day > 0) THEN (String(C-PERSONS.DOB_Day,"99/")) ELSE ("")) +
(IF (C-PERSONS.DOB_Month > 0) THEN (String(C-PERSONS.DOB_Month,"99/")) ELSE ("")) +
(IF (C-PERSONS.DOB_Year > 0) THEN 
(String(C-PERSONS.DOB_Year,"9999")) ELSE ("")) COLUMN-LABEL "Birth date" FORMAT "X(11)" COLUMN-FONT 8
      IF (INDEX("MF",C-PERSONS.Gender) > 0) THEN Entry(Integer(C-PERSONS.Marital) + 1,",Sgl,Mar,Dvr,Wid,Sep,,,,") ELSE "" COLUMN-LABEL "M/s" FORMAT "X(3)"
            COLUMN-FONT 4
      (IF T-RELATIONS.IsUsed = ? THEN "???" ELSE STRING(T-RELATIONS.IsUsed, "/NO")) COLUMN-LABEL "Used" FORMAT "X(3)" COLUMN-FONT 8
      T-RELATIONS.SameAs COLUMN-LABEL "Same as" FORMAT "X(8)" COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8
      C-PERSONS.Prof_Code COLUMN-LABEL "Profes" FORMAT ">>>>>>"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 103.6 BY 8.95
         BGCOLOR 15 FGCOLOR 4 FONT 4 EXPANDABLE TOOLTIP "Possible Matching Persons".

DEFINE BROWSE MADR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MADR-BRW MAIN-Frame _STRUCTURED
  QUERY MADR-BRW DISPLAY
      ADDRESS.Adr_Seq COLUMN-LABEL "Adr" FORMAT ">9":U WIDTH 4.6
            COLUMN-FGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS NO-TAB-STOP SIZE 9 BY 4.43
         BGCOLOR 15 FGCOLOR 9 FONT 8 EXPANDABLE TOOLTIP "Ambiguous Person's Address(es)".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-Frame _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      DOUBLES.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U COLUMN-FGCOLOR 9 COLUMN-FONT 8
      (IF (DOUBLES.NewPIN > 0) THEN (IF(DOUBLES.NewPIN = DOUBLES.PIN) THEN "(u) " ELSE (IF DOUBLES.IsUpdated THEN "(du)" ELSE "(d) ")) ELSE ("")) + 
IF (INDEX("MF",PERSONS.Gender) > 0) THEN (PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  IF (PERSONS.Maiden <>  "" ) THEN (" (" + PERSONS.Maiden +  ")" ) ELSE ("")) ELSE (PERSONS.FirstName +  " ("  + PERSONS.Maiden +  ")" ) COLUMN-LABEL "Ambiguous Person Full Name" FORMAT "X(45)":U
            COLUMN-FONT 4
      PERSONS.Gender COLUMN-LABEL "G" FORMAT "X(1)":U COLUMN-FONT 4
      (IF (PERSONS.DOB_Day > 0) THEN (String(PERSONS.DOB_Day,"99/")) ELSE ("")) +
 (IF (PERSONS.DOB_Month > 0) THEN (String(PERSONS.DOB_Month,"99/")) ELSE ("")) +
 (IF (PERSONS.DOB_Year > 0) THEN (String(PERSONS.DOB_Year,"9999")) ELSE ("")) COLUMN-LABEL "Birth Date" FORMAT "X(11)":U
            WIDTH 11.4 COLUMN-FONT 8
      IF (INDEX("MF",PERSONS.Gender) > 0) THEN Entry(Integer(PERSONS.Marital) + 1,",Sgl,Mar,Dvr,Wid,Sep,,,,")
ELSE "" COLUMN-LABEL "M/s" FORMAT "X(3)":U
            COLUMN-FONT 4
      DOUBLES.IsUsed FORMAT "/NO":U COLUMN-FGCOLOR 12 COLUMN-FONT 8
      IF (DOUBLES.NewPIN = 0) THEN ("") ELSE ( IF (DOUBLES.NewPIN = DOUBLES.PIN) THEN ("Unique") ELSE (Trim(String(DOUBLES.NewPIN,">>>>>>>9")))) COLUMN-LABEL "Same as" FORMAT "X(8)":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      PERSONS.Prof_Code COLUMN-LABEL "Profes" FORMAT ">>>>>>":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 103.6 BY 7.43
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE TOOLTIP "Ambiguous Persons on file".

DEFINE BROWSE MREL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MREL-BRW MAIN-Frame _FREEFORM
  QUERY MREL-BRW NO-LOCK DISPLAY
      RELATIONS.To_PIN COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 8
      RELATIONS.Relation COLUMN-LABEL "R" COLUMN-FONT 4
      (IF (INDEX("MF",B1-PERSONS.Gender) > 0) 
          THEN (B1-PERSONS.FirstName +  " "  + B1-PERSONS.Father +  " "  + B1-PERSONS.Family +  
                IF (B1-PERSONS.Maiden <>  "" ) THEN (" (" + B1-PERSONS.Maiden +  ")" ) ELSE ("")) 
                    ELSE (B1-PERSONS.FirstName +  " ("  + B1-PERSONS.Maiden +  ")" )) + " (" + 
                        (IF (B1-PERSONS.DOB_Day > 0) THEN (String(B1-PERSONS.DOB_Day,"99/")) ELSE ("")) +
                        (IF (B1-PERSONS.DOB_Month > 0) THEN (String(B1-PERSONS.DOB_Month,"99/")) ELSE ("")) +
                        (IF (B1-PERSONS.DOB_Year > 0) THEN 
                        (String(B1-PERSONS.DOB_Year,"9999")) ELSE ("")) + ")"
                        COLUMN-LABEL "Related Person" FORMAT "X(65)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS NO-TAB-STOP SIZE 49.2 BY 3.38
         FGCOLOR 9 FONT 4 EXPANDABLE TOOLTIP "Ambiguous Person's Relations".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-Frame
     CB_Option AT ROW 1.05 COL 7 COLON-ALIGNED NO-TAB-STOP 
     B_ShowOne AT ROW 1.67 COL 58.6 NO-TAB-STOP 
     B_Refresh AT ROW 1.67 COL 89.2 NO-TAB-STOP 
     B_Accounts AT ROW 12.62 COL 120.8 NO-TAB-STOP 
     MAIN-BRW AT ROW 2.91 COL 1.4 HELP
          "Persons with Possible Doubles"
     MADR-BRW AT ROW 2.91 COL 106
     MAIN-ADR AT ROW 2.91 COL 115.4 NO-LABEL NO-TAB-STOP 
     LL_PHolder AT ROW 7.57 COL 106.2 NO-TAB-STOP 
     LL_Insured AT ROW 7.57 COL 119.2 NO-TAB-STOP 
     B_Edit AT ROW 1.38 COL 112.2 HELP
          "Edit Person's Record" NO-TAB-STOP 
     LL_Accounts AT ROW 7.57 COL 130.6 NO-TAB-STOP 
     LL_Agent AT ROW 7.57 COL 139.4 NO-TAB-STOP 
     MREL-BRW AT ROW 8.48 COL 106.2
     LC_AmbFull AT ROW 10.38 COL 1.4 NO-LABEL NO-TAB-STOP 
     B_IsUnique AT ROW 12.62 COL 1.4 NO-TAB-STOP 
     B_SameAs AT ROW 12.62 COL 22.6 NO-TAB-STOP 
     B_GoTo AT ROW 12.62 COL 84.4 NO-TAB-STOP 
     B_Find AT ROW 1.38 COL 117.8 NO-TAB-STOP 
     Bn_Unpaid AT ROW 12.62 COL 106.2 NO-TAB-STOP 
     LC_DuplFull AT ROW 13.86 COL 1.4 NO-LABEL NO-TAB-STOP 
     iGoTo AT ROW 15 COL 118.8 COLON-ALIGNED NO-LABEL NO-TAB-STOP 
     DUPL-BRW AT ROW 16.05 COL 1.4 HELP
          "List of Possible Matching Persons"
     DADR-BRW AT ROW 16.05 COL 106
     DAIN-ADR AT ROW 16.05 COL 115.4 NO-LABEL NO-TAB-STOP 
     LL_PHolder1 AT ROW 20.62 COL 106 NO-TAB-STOP 
     LL_Insured1 AT ROW 20.62 COL 119.2 NO-TAB-STOP 
     B_Insured AT ROW 12.62 COL 135.4 NO-TAB-STOP 
     LL_Accounts1 AT ROW 20.62 COL 130.6 NO-TAB-STOP 
     LL_Agent1 AT ROW 20.62 COL 139.4 NO-TAB-STOP 
     DREL-BRW AT ROW 21.57 COL 106.2
     B_Open AT ROW 1.38 COL 106.6 NO-TAB-STOP 
     B_Portfolio AT ROW 13.81 COL 106.2 NO-TAB-STOP 
     B_Print AT ROW 1.38 COL 142.6 NO-TAB-STOP 
     B_Print-2 AT ROW 1.38 COL 136.6 NO-TAB-STOP 
     B_SeekPIN AT ROW 15 COL 106.2 NO-TAB-STOP 
     B_WhereUsed AT ROW 13.81 COL 135.4 NO-TAB-STOP 
     Btn_OK AT ROW 1.38 COL 149
     LC_Status AT ROW 11.95 COL 122.2 COLON-ALIGNED
     RECT-10 AT ROW 1.19 COL 106
     "(U=Unique, D=Double, Du=Double Updated)" VIEW-AS TEXT
          SIZE 44 BY .67 AT ROW 2.14 COL 11.8
          FGCOLOR 3 FONT 4
     " (*) Person's Record Not Loaded on File" VIEW-AS TEXT
          SIZE 38.6 BY .67 AT ROW 25.1 COL 81.8
          FGCOLOR 12 FONT 4
     SPACE(35.79) SKIP(0.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Persons with Double Syndrome".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-RELATIONS B "?" ? ims RELATIONS
      TABLE: R-RELATIONS B "?" ? ims RELATIONS
      TABLE: T-RELATIONS T "?" NO-UNDO ims RELATIONS
      ADDITIONAL-FIELDS:
          FIELD SameAs AS CHAR FORMAT "X(8)"
          FIELD IsUsed AS LOG FORMAT "/no"
      END-FIELDS.
      TABLE: X-PERSONS B "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-Frame
                                                                        */
/* BROWSE-TAB MAIN-BRW B_Accounts MAIN-Frame */
/* BROWSE-TAB MADR-BRW MAIN-BRW MAIN-Frame */
/* BROWSE-TAB MREL-BRW LL_Agent MAIN-Frame */
/* BROWSE-TAB DUPL-BRW iGoTo MAIN-Frame */
/* BROWSE-TAB DADR-BRW DUPL-BRW MAIN-Frame */
/* BROWSE-TAB DREL-BRW LL_Agent1 MAIN-Frame */
ASSIGN 
       FRAME MAIN-Frame:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON B_Refresh IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_ShowOne IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
ASSIGN 
       DAIN-ADR:READ-ONLY IN FRAME MAIN-Frame        = TRUE.

ASSIGN 
       DREL-BRW:POPUP-MENU IN FRAME MAIN-Frame             = MENU POPUP-MENU-DREL-BRW:HANDLE.

ASSIGN 
       DUPL-BRW:POPUP-MENU IN FRAME MAIN-Frame             = MENU POPUP-MENU-DUPL-BRW:HANDLE
       DUPL-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-Frame     = 2.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-Frame
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-ADR:READ-ONLY IN FRAME MAIN-Frame        = TRUE.

ASSIGN 
       MAIN-BRW:POPUP-MENU IN FRAME MAIN-Frame             = MENU POPUP-MENU-MAIN-BRW:HANDLE
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-Frame     = 2.

ASSIGN 
       MREL-BRW:POPUP-MENU IN FRAME MAIN-Frame             = MENU POPUP-MENU-MREL-BRW:HANDLE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DADR-BRW
/* Query rebuild information for BROWSE DADR-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH B-ADDRESS
      WHERE B-ADDRESS.PIN = RELATIONS.To_PIN NO-LOCK.
     _END_FREEFORM
     _Where[1]         = "ADDRESS.PIN = LI_MainPIN"
     _Query            is NOT OPENED
*/  /* BROWSE DADR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DREL-BRW
/* Query rebuild information for BROWSE DREL-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH B-RELATIONS
      WHERE B-RELATIONS.PIN = T-RELATIONS.PIN NO-LOCK,
      EACH B2-PERSONS WHERE B2-PERSONS.PIN = B-RELATIONS.To_PIN NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Where[1]         = "RELATIONS.PIN = T-RELATIONS.PIN"
     _JoinCode[2]      = "PERSONS.PIN = RELATIONS.To_PIN"
     _Query            is NOT OPENED
*/  /* BROWSE DREL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DUPL-BRW
/* Query rebuild information for BROWSE DUPL-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-RELATIONS
      WHERE T-RELATIONS.PIN = LI_PIN NO-LOCK,
      EACH C-PERSONS WHERE C-PERSONS.PIN = T-RELATIONS.To_PIN NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _OrdList          = "ims.RELATIONS.Notes|no"
     _Where[1]         = "RELATIONS.PIN = LI_PIN"
     _JoinCode[2]      = "PERSONS.PIN = RELATIONS.To_PIN"
     _Query            is NOT OPENED
*/  /* BROWSE DUPL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MADR-BRW
/* Query rebuild information for BROWSE MADR-BRW
     _TblList          = "ims.ADDRESS"
     _Where[1]         = "ADDRESS.PIN = LI_MainPIN"
     _FldNameList[1]   > ims.ADDRESS.Adr_Seq
"ADDRESS.Adr_Seq" "Adr" ? "integer" ? 9 ? ? ? ? no ? no no "4.6" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MADR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.DOUBLES,ims.PERSONS OF ims.DOUBLES"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.DOUBLES.PIN
"DOUBLES.PIN" "PIN" ? "integer" ? 9 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(IF (DOUBLES.NewPIN > 0) THEN (IF(DOUBLES.NewPIN = DOUBLES.PIN) THEN ""(u) "" ELSE (IF DOUBLES.IsUpdated THEN ""(du)"" ELSE ""(d) "")) ELSE ("""")) + 
IF (INDEX(""MF"",PERSONS.Gender) > 0) THEN (PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" ""  + PERSONS.Family +  IF (PERSONS.Maiden <>  """" ) THEN ("" ("" + PERSONS.Maiden +  "")"" ) ELSE ("""")) ELSE (PERSONS.FirstName +  "" (""  + PERSONS.Maiden +  "")"" )" "Ambiguous Person Full Name" "X(45)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.PERSONS.Gender
"PERSONS.Gender" "G" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF (PERSONS.DOB_Day > 0) THEN (String(PERSONS.DOB_Day,""99/"")) ELSE ("""")) +
 (IF (PERSONS.DOB_Month > 0) THEN (String(PERSONS.DOB_Month,""99/"")) ELSE ("""")) +
 (IF (PERSONS.DOB_Year > 0) THEN (String(PERSONS.DOB_Year,""9999"")) ELSE (""""))" "Birth Date" "X(11)" ? ? ? 8 ? ? ? no ? no no "11.4" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"IF (INDEX(""MF"",PERSONS.Gender) > 0) THEN Entry(Integer(PERSONS.Marital) + 1,"",Sgl,Mar,Dvr,Wid,Sep,,,,"")
ELSE """"" "M/s" "X(3)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.DOUBLES.IsUsed
"DOUBLES.IsUsed" ? "/NO" "logical" ? 12 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"IF (DOUBLES.NewPIN = 0) THEN ("""") ELSE ( IF (DOUBLES.NewPIN = DOUBLES.PIN) THEN (""Unique"") ELSE (Trim(String(DOUBLES.NewPIN,"">>>>>>>9""))))" "Same as" "X(8)" ? 15 12 8 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.PERSONS.Prof_Code
"PERSONS.Prof_Code" "Profes" ">>>>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-Frame
/* Query rebuild information for DIALOG-BOX MAIN-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MREL-BRW
/* Query rebuild information for BROWSE MREL-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH RELATIONS
      WHERE RELATIONS.PIN = DOUBLES.PIN NO-LOCK,
      EACH B1-PERSONS WHERE B1-PERSONS.PIN = RELATIONS.To_PIN NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Where[1]         = "RELATIONS.PIN = DOUBLES.PIN"
     _JoinCode[2]      = "PERSONS.PIN = RELATIONS.To_PIN"
     _Query            is NOT OPENED
*/  /* BROWSE MREL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-Frame MAIN-Frame
ON WINDOW-CLOSE OF FRAME MAIN-Frame /* Persons with Double Syndrome */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Unpaid MAIN-Frame
ON CHOOSE OF Bn_Unpaid IN FRAME MAIN-Frame /* Unpaid */
DO:
   RUN ShowUnpaid.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Accounts MAIN-Frame
ON CHOOSE OF B_Accounts IN FRAME MAIN-Frame /* Accounts */
DO:
   RUN ShowAccounts.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-Frame
ON CHOOSE OF B_Edit IN FRAME MAIN-Frame /* Edit Person */
DO:
   DEF VAR LC_Gender      AS CHAR     NO-UNDO.
   DEF VAR LI_EditPIN     AS INT      NO-UNDO.
   DEF VAR LL_UpdateList  AS LOG      NO-UNDO.

   CASE LC_Focus:
       WHEN "M" THEN ASSIGN LI_EditPIN = LI_SeekPIN
                            LC_Gender  = LC_AmbGender.
       WHEN "C" THEN ASSIGN LI_EditPIN = LI_DuplPIN
                            LC_Gender  = LC_DuplGender.
       OTHERWISE DO:
           MESSAGE "Related Persons Cannot be Edited!" SKIP(1)
                   "Once Brought on File, you Can Go To" SKIP
                   "this Person's Record in either the" SKIP
                   "Ambiguous Persons Browse or in the" SKIP
                   "Duplicate Persons Browse and then" SKIP
                   "You Can Edit their Record." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
           RETURN NO-APPLY.
       END.
   END CASE.
   ASSIGN LR_Recid  = LR_AmbRecID
          LL_ReOpen = no
          LL_UpdateList = yes.
   LC_Program = GetProgram("util\EditPers.p", GL_Develop).
   RUN VALUE(LC_Program) (LI_EditPIN, FRAME MAIN-Frame:Handle, OUTPUT LL_Work).
   IF LL_Work THEN DO:
      IF LC_Focus = "M"
         THEN APPLY "ENTRY" TO MAIN-BRW.
         ELSE APPLY "ENTRY" TO DUPL-BRW.
      RETURN NO-APPLY.
   END.
   
   IF INDEX("MF",LC_Gender) = 0 THEN DO:
      FIND B-DOUBLES WHERE B-DOUBLES.PIN = LI_EditPIN NO-LOCK NO-ERROR.
      IF AVAILABLE B-DOUBLES AND
         B-DOUBLES.HitList = "F" THEN LL_UpdateList = no.
   END.

   IF LL_UpdateList THEN
      RUN UpdateDouble (LI_EditPIN).

   IF LL_ReOpen THEN DO:
      RUN OpenQuery.
   END.
   ELSE DO:
      IF LC_Focus = "M" THEN DO:
         MAIN-BRW:REFRESH().
         RUN OVC-MainBrw.
      END.
      ELSE DO:
         RUN OVC-MainBrw.
         APPLY "ENTRY" TO DUPL-BRW.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Find MAIN-Frame
ON CHOOSE OF B_Find IN FRAME MAIN-Frame /* Find Person */
DO:
   RUN SearchForPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_GoTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_GoTo MAIN-Frame
ON CHOOSE OF B_GoTo IN FRAME MAIN-Frame /* Go to */
DO:
   RUN GoToPIN (LI_DuplPIN).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Insured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Insured MAIN-Frame
ON CHOOSE OF B_Insured IN FRAME MAIN-Frame /* Where Insured? */
DO:
   RUN WhereInsured.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_IsUnique
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_IsUnique MAIN-Frame
ON CHOOSE OF B_IsUnique IN FRAME MAIN-Frame /* Is Unique */
DO:
   RUN SetAsUnique.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-Frame
ON CHOOSE OF B_Open IN FRAME MAIN-Frame /* View Details */
DO:
   RUN ViewPerson.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Portfolio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Portfolio MAIN-Frame
ON CHOOSE OF B_Portfolio IN FRAME MAIN-Frame /* Policies */
DO:
   RUN ShowPolicies.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-Frame
ON CHOOSE OF B_Print IN FRAME MAIN-Frame /* Print List */
DO:
   RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print-2 MAIN-Frame
ON CHOOSE OF B_Print-2 IN FRAME MAIN-Frame /* Print List */
DO:
   RUN PrintCase.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Refresh
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Refresh MAIN-Frame
ON CHOOSE OF B_Refresh IN FRAME MAIN-Frame /* Refresh List */
DO:
/*    IF LI_Option = 2 THEN DO:                                             */
/*       ASSIGN LI_WORK = 0.                                                */
/*       FIND FIRST B-DOUBLES WHERE B-DOUBLES.PIN >= DOUBLES.PIN            */
/*                              AND B-DOUBLES.NewPIN = 0 USE-INDEX DOUBLES  */
/*                               NO-LOCK NO-ERROR.                          */
/*       IF AVAILABLE B-DOUBLES THEN                                        */
/*          LR_AmbRecID = RECID(B-DOUBLES).                                 */
/*    END.                                                                  */
    LR_AmbRecID = iSavedRecID.
    RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SameAs
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SameAs MAIN-Frame
ON CHOOSE OF B_SameAs IN FRAME MAIN-Frame /* xyz Replaces 989 */
DO:
   RUN ReplacePIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SeekPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SeekPIN MAIN-Frame
ON CHOOSE OF B_SeekPIN IN FRAME MAIN-Frame /* Seek PIN */
DO:
   ASSIGN iGoTo.
   IF iGoTo > 0 THEN DO:
       RUN GoToPIN (iGoTo).
       ASSIGN iGoTo:SCREEN-VALUE = "0".
   END.
   ELSE DO:
       MESSAGE "Enter PIN to Seek and Retry!" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ShowOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ShowOne MAIN-Frame
ON CHOOSE OF B_ShowOne IN FRAME MAIN-Frame /* Show Only */
DO:
   ASSIGN LI_Work = DOUBLES.NewPIN
          iSavedRecID = RECID(DOUBLES).
   OPEN QUERY MAIN-BRW 
          FOR EACH DOUBLES WHERE DOUBLES.NewPIN = LI_Work NO-LOCK,
              EACH PERSONS OF DOUBLES NO-LOCK. 
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_WhereUsed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_WhereUsed MAIN-Frame
ON CHOOSE OF B_WhereUsed IN FRAME MAIN-Frame /* Where Used? */
DO:
   RUN WhereUsed.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Option MAIN-Frame
ON VALUE-CHANGED OF CB_Option IN FRAME MAIN-Frame /* Show */
DO:
   ASSIGN CB_Option
          LI_Option = INTEGER(SUBSTR(CB_Option,1,1)).
   CASE LI_Option:
        WHEN 1 THEN ASSIGN LI_From = 0
                           LI_To   = 99999999
                           B_Refresh:SENSITIVE = no
                           B_ShowOne:SENSITIVE = no.
        WHEN 2 THEN ASSIGN LI_From = 0
                           LI_To   = 0
                           B_Refresh:SENSITIVE = yes
                           B_ShowOne:SENSITIVE = no.
        WHEN 3 THEN ASSIGN LI_From = 1
                           LI_To   = 99999999
                           B_Refresh:SENSITIVE = yes
                           B_ShowOne:SENSITIVE = yes.
   END CASE.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DADR-BRW
&Scoped-define SELF-NAME DADR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DADR-BRW MAIN-Frame
ON ENTRY OF DADR-BRW IN FRAME MAIN-Frame
DO:
  RUN OVC-DADR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DADR-BRW MAIN-Frame
ON VALUE-CHANGED OF DADR-BRW IN FRAME MAIN-Frame
DO:
    RUN OVC-DADR-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DREL-BRW
&Scoped-define SELF-NAME DREL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DREL-BRW MAIN-Frame
ON ENTRY OF DREL-BRW IN FRAME MAIN-Frame
DO:
   RUN OVC-DRELBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DREL-BRW MAIN-Frame
ON VALUE-CHANGED OF DREL-BRW IN FRAME MAIN-Frame
DO:
   RUN OVC-DRELBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DUPL-BRW
&Scoped-define SELF-NAME DUPL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DUPL-BRW MAIN-Frame
ON ENTRY OF DUPL-BRW IN FRAME MAIN-Frame
DO:
   RUN OVC-DuplBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DUPL-BRW MAIN-Frame
ON LEFT-MOUSE-DBLCLICK OF DUPL-BRW IN FRAME MAIN-Frame
DO:
  APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DUPL-BRW MAIN-Frame
ON ROW-DISPLAY OF DUPL-BRW IN FRAME MAIN-Frame
DO:
  IF AVAILABLE T-RELATIONS THEN DO:
      CASE T-RELATIONS.SameAS:
          WHEN "Unique" THEN DO:
             ASSIGN T-RELATIONS.TO_PIN:BGCOLOR IN BROWSE DUPL-BRW = 9
                    T-RELATIONS.TO_PIN:FGCOLOR IN BROWSE DUPL-BRW = 15
                    T-RELATIONS.SameAs:BGCOLOR IN BROWSE DUPL-BRW = 9
                    T-RELATIONS.SameAs:FGCOLOR IN BROWSE DUPL-BRW = 15.
          END.
          WHEN "  (*)" THEN DO:
             ASSIGN T-RELATIONS.SameAs:BGCOLOR IN BROWSE DUPL-BRW = 12
                    T-RELATIONS.SameAs:FGCOLOR IN BROWSE DUPL-BRW = 15.
          END.
          OTHERWISE DO:
             IF T-RELATIONS.SameAs <> "" THEN DO:
                 ASSIGN T-RELATIONS.TO_PIN:BGCOLOR IN BROWSE DUPL-BRW = 2
                        T-RELATIONS.TO_PIN:FGCOLOR IN BROWSE DUPL-BRW = 15
                        T-RELATIONS.SameAs:BGCOLOR IN BROWSE DUPL-BRW = 2
                        T-RELATIONS.SameAs:FGCOLOR IN BROWSE DUPL-BRW = 15.
             END.
          END.
      END CASE.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DUPL-BRW MAIN-Frame
ON VALUE-CHANGED OF DUPL-BRW IN FRAME MAIN-Frame
DO:
  RUN OVC-DuplBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iGoTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iGoTo MAIN-Frame
ON LEAVE OF iGoTo IN FRAME MAIN-Frame
DO:
   /* ASSIGN iGoTo.
   RUN GoToPIN (iGoTo).
   ASSIGN iGoTo:SCREEN-VALUE = "0". */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Accounts MAIN-Frame
ON VALUE-CHANGED OF LL_Accounts IN FRAME MAIN-Frame /* A/c */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Accounts1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Accounts1 MAIN-Frame
ON VALUE-CHANGED OF LL_Accounts1 IN FRAME MAIN-Frame /* A/c */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Agent MAIN-Frame
ON VALUE-CHANGED OF LL_Agent IN FRAME MAIN-Frame /* Agent */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Agent1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Agent1 MAIN-Frame
ON VALUE-CHANGED OF LL_Agent1 IN FRAME MAIN-Frame /* Agent */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Insured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Insured MAIN-Frame
ON VALUE-CHANGED OF LL_Insured IN FRAME MAIN-Frame /* Insured */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Insured1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Insured1 MAIN-Frame
ON VALUE-CHANGED OF LL_Insured1 IN FRAME MAIN-Frame /* Insured */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PHolder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PHolder MAIN-Frame
ON VALUE-CHANGED OF LL_PHolder IN FRAME MAIN-Frame /* P/Holder */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PHolder1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PHolder1 MAIN-Frame
ON VALUE-CHANGED OF LL_PHolder1 IN FRAME MAIN-Frame /* P/Holder */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MADR-BRW
&Scoped-define SELF-NAME MADR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MADR-BRW MAIN-Frame
ON VALUE-CHANGED OF MADR-BRW IN FRAME MAIN-Frame
DO:
   IF AVAILABLE ADDRESS THEN DO:
      ASSIGN MAIN-ADR = ADDRESS.Adr_Line1 + CRLF + 
                        ADDRESS.Adr_Line2 + CRLF +
                        ADDRESS.Adr_Line3 + CRLF +
                        ADDRESS.Adr_Phone[1] + CRLF +
                        ADDRESS.Adr_Phone[2] + CRLF + 
                        ADDRESS.Adr_Phone[3] + CRLF +
                        (IF GL_Develop THEN DOUBLES.DuplicateList ELSE "").
   END.
   ELSE 
      ASSIGN MAIN-ADR = "".
   DISPLAY MAIN-ADR WITH FRAME MAIN-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-Frame
ON ENTRY OF MAIN-BRW IN FRAME MAIN-Frame
DO:
   RUN OVC-MainBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-Frame
ON F3 OF MAIN-BRW IN FRAME MAIN-Frame
DO:
  IF GL_Develop THEN DO:
     LC_Work = "".
     MESSAGE PERSONS.Family.
     RUN util\GetDbles.p (LI_AmbPIN,
                          PERSONS.Gender,
                          PERSONS.FirstName,
                          "",
                          "",
                          PERSONS.Maiden,
                          PERSONS.DOB_Day,
                          PERSONS.DOB_Month,
                          PERSONS.DOB_Year,
                          OUTPUT LC_Work).
     MESSAGE LC_Work.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-Frame
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-Frame
DO:
  APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-Frame
ON ROW-DISPLAY OF MAIN-BRW IN FRAME MAIN-Frame
DO:
  IF (DOUBLES.NewPIN = DOUBLES.PIN) THEN DO:
     ASSIGN DOUBLES.PIN:BGCOLOR IN BROWSE MAIN-BRW = 9
            DOUBLES.PIN:FGCOLOR IN BROWSE MAIN-BRW = 15.
  END.
  ELSE DO:
     IF DOUBLES.NewPIN > 0 THEN DO:
        ASSIGN DOUBLES.PIN:BGCOLOR IN BROWSE MAIN-BRW = 12
               DOUBLES.PIN:FGCOLOR IN BROWSE MAIN-BRW = 15.
     END.
  END.
  IF DOUBLES.IsUpdated THEN DO:
     ASSIGN DOUBLES.PIN:BGCOLOR IN BROWSE MAIN-BRW = 2
            DOUBLES.PIN:FGCOLOR IN BROWSE MAIN-BRW = 15.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-Frame
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-Frame
DO:
   RUN OVC-MainBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MREL-BRW
&Scoped-define SELF-NAME MREL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MREL-BRW MAIN-Frame
ON ENTRY OF MREL-BRW IN FRAME MAIN-Frame
DO:
   RUN OVC-MRELBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MREL-BRW MAIN-Frame
ON VALUE-CHANGED OF MREL-BRW IN FRAME MAIN-Frame
DO:
    RUN OVC-MRELBrw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_BringBRelationOnFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_BringBRelationOnFile MAIN-Frame
ON CHOOSE OF MENU-ITEM m_BringBRelationOnFile /* Bring on File */
DO:
  IF AVAILABLE B-RELATIONS THEN DO:
      IF B-RELATIONS.Relation = "R" THEN DO: 
         MESSAGE "PIN:" B-RELATIONS.To_PIN "is a DOUBLE and Cannot be Brought on File" SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
          RETURN NO-APPLY.
      END.
      FIND B-DOUBLES WHERE B-DOUBLES.PIN = B-RELATIONS.To_PIN NO-LOCK NO-ERROR.
      IF AVAILABLE B-DOUBLES THEN DO:
         MESSAGE "PIN:" B-RELATIONS.To_PIN "is Already on File" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
     LL_Work = NO.
     MESSAGE "Sure you Want to Bring PIN:" B-RELATIONS.To_PIN "On File?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN NO-APPLY.
     RUN BringOnFile (B-RELATIONS.To_PIN, YES).
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_BringonFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_BringonFile MAIN-Frame
ON CHOOSE OF MENU-ITEM m_BringonFile /* Bring on File */
DO:
   IF AVAILABLE T-RELATIONS THEN DO:
       FIND B-DOUBLES WHERE B-DOUBLES.PIN = LI_DuplPIN NO-LOCK NO-ERROR.
       IF AVAILABLE B-DOUBLES THEN DO:
          MESSAGE "PIN:" LI_DuplPIN "is Already on File"
             VIEW-AS ALERT-BOX INFORMATION.
          RETURN NO-APPLY.
       END.
       RUN BringOnFile (LI_DuplPIN, NO).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_BringRelationOnFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_BringRelationOnFile MAIN-Frame
ON CHOOSE OF MENU-ITEM m_BringRelationOnFile /* Bring on File */
DO:
    IF AVAILABLE RELATIONS THEN DO:
        IF RELATIONS.Relation = "R" THEN DO: 
           MESSAGE "PIN:" RELATIONS.To_PIN "is a DOUBLE and Cannot be Brought on File" SKIP(1)
             VIEW-AS ALERT-BOX INFORMATION.
            RETURN NO-APPLY.
        END.
        FIND B-DOUBLES WHERE B-DOUBLES.PIN = RELATIONS.To_PIN NO-LOCK NO-ERROR.
        IF AVAILABLE B-DOUBLES THEN DO:
           MESSAGE "PIN:" RELATIONS.To_PIN "is Already on File" SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
           RETURN NO-APPLY.
        END.
       LL_Work = NO.
       MESSAGE "Sure you Want to Bring PIN:" RELATIONS.To_PIN "On File?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN NO-APPLY.
       RUN BringOnFile (RELATIONS.To_PIN, YES).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DeleteRecord
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DeleteRecord MAIN-Frame
ON CHOOSE OF MENU-ITEM m_DeleteRecord /* Delete Record */
DO:
   IF AVAILABLE DOUBLES THEN DO:
      RUN DeleteRecord.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_EditAmbPerson
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_EditAmbPerson MAIN-Frame
ON CHOOSE OF MENU-ITEM m_EditAmbPerson /* Edit Person */
DO:
   IF B_Edit:SENSITIVE IN FRAME MAIN-Frame AND 
      AVAILABLE DOUBLES THEN DO:
      RUN OVC-MainBrw.
      APPLY "CHOOSE" TO B_Edit IN FRAME MAIN-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_EditDuplPerson
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_EditDuplPerson MAIN-Frame
ON CHOOSE OF MENU-ITEM m_EditDuplPerson /* Edit Person */
DO:
   IF B_Edit:SENSITIVE IN FRAME MAIN-Frame AND 
      AVAILABLE T-RELATIONS THEN DO:
      RUN OVC-DuplBrw.
      APPLY "CHOOSE" TO B_Edit IN FRAME MAIN-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_GoToBRelationPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_GoToBRelationPIN MAIN-Frame
ON CHOOSE OF MENU-ITEM m_GoToBRelationPIN /* Go To PIN */
DO:
    IF AVAILABLE B-RELATIONS THEN DO:
       RUN GoToPIN (B-RELATIONS.TO_PIN).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_GotoPerson
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_GotoPerson MAIN-Frame
ON CHOOSE OF MENU-ITEM m_GotoPerson /* Go to Person */
DO:
   IF AVAILABLE T-RELATIONS THEN DO:
      RUN GoToPIN (LI_DuplPIN).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_GoToRelationPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_GoToRelationPIN MAIN-Frame
ON CHOOSE OF MENU-ITEM m_GoToRelationPIN /* Go To PIN */
DO:
   IF AVAILABLE RELATIONS THEN DO:
      RUN GoToPIN (RELATIONS.TO_PIN).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Refresh_Ambiguous_Records
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Refresh_Ambiguous_Records MAIN-Frame
ON CHOOSE OF MENU-ITEM m_Refresh_Ambiguous_Records /* Refresh Ambiguous Records */
DO:
   IF AVAILABLE DOUBLES THEN DO:
      RUN RefreshAmbiguous.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Remove
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Remove MAIN-Frame
ON CHOOSE OF MENU-ITEM m_Remove /* Remove From Duplicates List */
DO:
   IF AVAILABLE T-RELATIONS THEN DO:
      RUN RemovePIN.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SearchAmbfor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SearchAmbfor MAIN-Frame
ON CHOOSE OF MENU-ITEM m_SearchAmbfor /* Search for... */
DO:
   APPLY "CHOOSE" TO B_Find IN FRAME MAIN-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_UndoAssignement
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_UndoAssignement MAIN-Frame
ON CHOOSE OF MENU-ITEM m_UndoAssignement /* Undo Assignement */
DO: 
 DEF VAR LI_NbrDupl    AS INT    NO-UNDO.
 DO WITH FRAME MAIN-Frame:
    IF NOT AVAILABLE DOUBLES THEN RETURN NO-APPLY.
    IF DOUBLES.IsUpdated = YES THEN RETURN NO-APPLY.
    FIND DOUBLES WHERE RECID(DOUBLES) = LR_AmbRecID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE DOUBLES THEN DO:
       MESSAGE "Currently Locked by another User"
               "Please try sometimes later"
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN NO-APPLY.
    END.
    ASSIGN DOUBLES.NewPIN = 0
           DOUBLES.User_No = GI_UserNo
           LI_NbrDupl = NUM-ENTRIES(DOUBLES.DuplicateList).
    FIND DOUBLES WHERE RECID(DOUBLES) = LR_AmbRecID NO-LOCK NO-ERROR.
    DO i = 1 TO LI_NbrDupl:
       FIND B-DOUBLES WHERE B-DOUBLES.PIN = INTEGER(ENTRY(i,DOUBLES.DuplicateList))
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-DOUBLES THEN NEXT.
       IF NUM-ENTRIES(B-DOUBLES.DuplicateList) = 1 AND
          INTEGER(ENTRY(1,B-DOUBLES.DuplicateList)) = DOUBLES.PIN THEN
          ASSIGN B-DOUBLES.NewPIN = 0
                 B-DOUBLES.User_No = GI_UserNo.
       FIND B-DOUBLES WHERE B-DOUBLES.PIN = INTEGER(ENTRY(i,DOUBLES.DuplicateList))
                         NO-LOCK NO-ERROR.
    END.
    MAIN-BRW:Refresh().
    RUN OVC-MainBrw.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewAmbPerson
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewAmbPerson MAIN-Frame
ON CHOOSE OF MENU-ITEM m_ViewAmbPerson /* View Person */
DO:
    IF AVAILABLE DOUBLES THEN DO:
        RUN OVC-MainBrw.
        RUN ViewPerson.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewDuplPerson
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewDuplPerson MAIN-Frame
ON CHOOSE OF MENU-ITEM m_ViewDuplPerson /* View Person */
DO:
   IF AVAILABLE T-RELATIONS THEN DO:
      RUN OVC-DuplBrw.
      RUN ViewPerson.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewRelationPerson
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewRelationPerson MAIN-Frame
ON CHOOSE OF MENU-ITEM m_ViewRelationPerson /* View Person */
DO:
    IF AVAILABLE RELATIONS THEN DO:
        RUN OVC-MRELBrw.
        RUN ViewPerson.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ViewTRelationPerson
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ViewTRelationPerson MAIN-Frame
ON CHOOSE OF MENU-ITEM m_ViewTRelationPerson /* View Person */
DO:
   IF AVAILABLE B-RELATIONS THEN DO:
       RUN OVC-DRELBrw.
       RUN ViewPerson.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DADR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-Frame 


/* ***************************  Main Block  *************************** */
RUN lib\CanDoIt.p  ("Doubles", "Doubles", OUTPUT LL_CanDoIt).
IF NOT LL_CanDoIt THEN DO:
   MESSAGE "Sorry, but you're not Authorized to run this Process."
      VIEW-AS ALERT-BOX INFORMATION.
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  &ENDIF
   RETURN.
END.
RUN lib\CanDoIt.p ("Doubles", "REPLACE_PIN", OUTPUT LL_CanReplace).

RUN lib\CanDoIt.p ("Persons", "EDIT_NAME", OUTPUT LL_CanEdit).
ASSIGN CRLF = chr(13) + chr(10)
       LI_From = 0
       LI_To   = 99999999
       LI_Option = 1.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
PAUSE 0 BEFORE-HIDE.
/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   RUN OpenQuery.
   WAIT-FOR CHOOSE OF Btn_OK IN FRAME MAIN-Frame.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BringOnFile MAIN-Frame 
PROCEDURE BringOnFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_PIN AS INT  NO-UNDO.
DEF INPUT PARAMETER lFromRelations AS LOG NO-UNDO.

DEF VAR LC_Forced          AS CHAR NO-UNDO.
ASSIGN LL_ReOpen = no
       LC_Forced = ""
       LC_List = "".
DO WITH FRAME MAIN-Frame:
   FIND B-PERSONS WHERE B-PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PERSONS THEN RETURN "ERROR".
   IF B-PERSONS.Status_Code = "7" THEN DO:
      MESSAGE "Person PIN:" PI_PIN "is a BOUBLE and" SKIP
              "Cannot be Brought on File!" SKIP(1)
          VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   RUN util\GetDBles.p (B-PERSONS.PIN,       B-PERSONS.Gender,
                        B-PERSONS.FirstName, B-PERSONS.Father , 
                        B-PERSONS.Family ,   B-PERSONS.Maiden,
                        B-PERSONS.DOB_Day, 
                        B-PERSONS.DOB_Month, 
                        B-PERSONS.DOB_Year, 
                        OUTPUT LC_List).
   IF LC_List = "" AND 
      lFromRelations = NO THEN DO:
       ASSIGN LC_List   = TRIM(STRING(LI_AmbPIN,">>>>>>>9"))
              LC_Forced = "F".         /* Forced on File */
   END.
   CREATE B-DOUBLES.
   ASSIGN B-DOUBLES.PIN       = PI_PIN
          B-DOUBLES.HitList   = LC_Forced   
          B-DOUBLES.IsUpdated = no
          B-DOUBLES.NewPIN    = 0
          B-DOUBLES.DuplicateList = LC_List
          LL_ReOpen         = YES.
   RUN util\IsPINUsed.p (PI_PIN, B-PERSONS.Gender).
   ASSIGN B-DOUBLES.IsUsed = (RETURN-VALUE = "Yes").

   FOR EACH R-RELATIONS WHERE R-RELATIONS.PIN = B-PERSONS.PIN
                          AND R-RELATIONS.Relation = "R" NO-LOCK:
       ASSIGN B-DOUBLES.NewPIN = B-DOUBLES.PIN.
       LEAVE.
   END.
   IF LI_Option >= 3 THEN DO: 
      ASSIGN CB_Option = ENTRY(1, CB_Option:LIST-ITEMS)
             CB_Option:SCREEN-VALUE = ENTRY(1, CB_Option:LIST-ITEMS)
             LI_Option = 1.
   END.
   IF lFromRelations THEN DO:
      LR_AmbRecid = RECID(B-DOUBLES).
   END.
   RUN OpenQuery.
   FIND FIRST T-RELATIONS WHERE T-RELATIONS.To_PIN = PI_PIN NO-LOCK NO-ERROR.
   IF AVAILABLE T-RELATIONS THEN DO:
      REPOSITION DUPL-BRW TO RECID RECID(T-RELATIONS) NO-ERROR.
      APPLY "ENTRY" TO DUPL-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-Frame 
PROCEDURE CallExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/*
ASSIGN cOrgXLS         = GetProgram ("UTIL\Excel\DoublesList.xls", GL_Develop)
       cXLSFile        = GC_Dir + "DoublesList-" +
                         (IF iUpToPIN > 0 
                             THEN (STRING(iUpToPIN,"99999999"))
                             ELSE "EOF") + ".xls"
       cXLSCaption     = "Doubles List : " + STRING(TODAY, "99/99/9999")
       iXLSSetupSheet  = 3
       iHideSheetsFrom = 2
       lXLSDelFiles    = NO.

RUN CreateExcel.
ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-Frame:PARENT.
RETURN "".
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanLists MAIN-Frame 
PROCEDURE CleanLists :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_PIN     AS INT NO-UNDO.

DEF VAR LI_Doubles       AS INT   NO-UNDO.
DEF VAR LI_DblPIN        AS INT   NO-UNDO.
DEF VAR LI_StillPending  AS INT   NO-UNDO.

/* Cleaning is Waived - Nabil Oct. 22, 2003 */
RETURN "".

ASSIGN LC_Work = Trim(String(PI_PIN,">>>>>>>9")).
FOR EACH B-DOUBLES WHERE B-DOUBLES.DuplicateList CONTAINS LC_WORK:
    IF B-DOUBLES.NewPIN > 0 THEN NEXT.                  /* Solved Case */
    ASSIGN LI_Doubles = NUM-ENTRIES(B-DOUBLES.DuplicateList).
    IF LI_Doubles = 1 THEN 
       ASSIGN B-DOUBLES.NewPIN = B-DOUBLES.PIN.         /* Make Unique */
/*  ELSE DO:
       ASSIGN LI_StillPending = 0.
       DO i = 1 TO LI_Doubles:
          ASSIGN LI_DblPIN = INTEGER(ENTRY(i,B-DOUBLES.DuplicateList)).
          IF LI_DblPIN <> PI_PIN THEN DO:
             FIND DOUBLES WHERE DOUBLES.PIN = LI_DblPIN NO-LOCK NO-ERROR.
             IF AVAILABLE DOUBLES THEN DO:
                IF DOUBLES.NewPIN = 0 THEN
                   ASSIGN LI_StillPending = LI_StillPending + 1.
             END.
          END.
       END.
       IF LI_StillPending = 0 THEN
          ASSIGN B-DOUBLES.NewPIN = B-DOUBLES.PIN.         /* Make Unique */
    END.
*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRelations MAIN-Frame 
PROCEDURE CreateRelations :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_DblPIN AS INT   NO-UNDO.
DEF VAR cUnique AS CHAR NO-UNDO.

DO WITH FRAME MAIN-Frame:
   CLOSE QUERY DUPL-BRW.
   FOR EACH T-RELATIONS:   
       DELETE T-RELATIONS.
   END.
   /* MESSAGE DOUBLES.DuplicateList. */
   DO i = 1 TO NUM-ENTRIES (DOUBLES.DuplicateList):
      LI_DblPIN = INTEGER(ENTRY(i, DOUBLES.DuplicateList)).
      IF LI_DblPIN > 0 THEN DO:
         cUnique = GetDouble(LI_DblPIN).
         CREATE T-RELATIONS.
         ASSIGN T-RELATIONS.PIN    = DOUBLES.PIN
                T-RELATIONS.To_PIN = LI_DblPIN
                T-RELATIONS.SameAS = cUnique
                T-RELATIONS.IsUsed = ?.
         FIND B-DOUBLES WHERE B-DOUBLES.PIN = LI_DblPIN NO-LOCK NO-ERROR.
         IF AVAILABLE B-DOUBLES THEN DO:
            T-RELATIONS.IsUsed = B-DOUBLES.IsUsed.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteRecord MAIN-Frame 
PROCEDURE DeleteRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Focus <> "M" THEN DO:
      MESSAGE "Option Available ONLY When Ambiguous Browse has Focus!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN "".
   END.
   IF DOUBLES.IsUpdated THEN RETURN "".
   ASSIGN LL_Work = NO.
   MESSAGE "Sure You Want to DELETE the Record:" SKIP(1)
           LI_AmbPIN "-" LC_AmbFull SKIP(1)
           "From the AMBIGUOUS List?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
     UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   FIND FIRST B-DOUBLES WHERE B-DOUBLES.PIN > LI_AmbPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-DOUBLES THEN DO:
      FIND LAST B-DOUBLES WHERE B-DOUBLES.PIN < LI_AmbPIN NO-LOCK NO-ERROR.
      LR_AmbRecID = (IF NOT AVAILABLE B-DOUBLES THEN ? ELSE RECID(B-DOUBLES)).
   END.
   ELSE DO:
      LR_AmbRecID = RECID(B-DOUBLES).
   END.
   FIND DOUBLES WHERE DOUBLES.PIN = LI_AmbPIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE DOUBLES THEN DO:
      IF LOCKED DOUBLES THEN DO:
         MESSAGE "Record is Locked by Another User!" SKIP(1)
             VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
          MESSAGE "Record has been DELETED by Another User!" SKIP(1)
              VIEW-AS ALERT-BOX INFORMATION.
      END.
      RETURN "".
   END.
   DELETE DOUBLES.
   RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-Frame  _DEFAULT-ENABLE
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
  DISPLAY CB_Option MAIN-ADR LL_PHolder LL_Insured LL_Accounts LL_Agent 
          LC_AmbFull LC_DuplFull iGoTo DAIN-ADR LL_PHolder1 LL_Insured1 
          LL_Accounts1 LL_Agent1 LC_Status 
      WITH FRAME MAIN-Frame.
  ENABLE CB_Option B_Accounts MAIN-BRW MADR-BRW MAIN-ADR LL_PHolder LL_Insured 
         B_Edit LL_Accounts LL_Agent MREL-BRW LC_AmbFull B_IsUnique B_SameAs 
         B_GoTo B_Find Bn_Unpaid LC_DuplFull iGoTo DUPL-BRW DADR-BRW DAIN-ADR 
         LL_PHolder1 LL_Insured1 B_Insured LL_Accounts1 LL_Agent1 DREL-BRW 
         B_Open B_Portfolio B_Print B_Print-2 B_SeekPIN B_WhereUsed Btn_OK 
         RECT-10 
      WITH FRAME MAIN-Frame.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-Frame 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/*
DEF VAR LC_DOB    AS CHAR NO-UNDO.
DEF VAR nEntries AS INT NO-UNDO.
DEF VAR iDouble AS INT NO-UNDO.
DEF VAR cProf AS CHAR NO-UNDO.
DEF VAR LL_EOF AS LOG NO-UNDO.

ASSIGN cFileName   = GC_Dir + "DoublesList.txt"
       cSheetsList = cFileName
       iXNRec      = 0
       LL_EOF = YES.
OUTPUT STREAM X-STREAM TO VALUE(cFileName).

FOR EACH DOUBLES WHERE DOUBLES.PIN > iUpToPIN NO-LOCK,
    EACH PERSONS OF DOUBLES NO-LOCK:
    ASSIGN LC_DOB = (IF PERSONS.DOB_Day > 0 THEN STRING(PERSONS.DOB_Day, "99") + "/" ELSE "") +
                    (IF PERSONS.DOB_Month > 0 THEN STRING(PERSONS.DOB_Month, "99") + "/" ELSE "") +
                    (IF PERSONS.DOB_Year > 0 THEN STRING(PERSONS.DOB_Year, "9999") ELSE "").
    IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
       RUN lib\GetProf.p (PERSONS.Prof_Code, NO, OUTPUT cProf).
    END.
    ELSE DO:
       RUN lib\GetFull.p ("Activity", PERSONS.BA_Code, "0", NO, OUTPUT cProf).
    END.
    cProf = ENTRY(1, cProf).
    EXPORT STREAM X-STREAM DELIMITER ","
        DOUBLES.PIN
        ""
        PERSONS.Gender
        PERSONS.Per_Title
        PERSONS.FirstName
        PERSONS.Father
        PERSONS.Family
        PERSONS.Maiden
        " " + LC_DOB
        cProf.
    ASSIGN iXnRec = iXnRec + 1
           iUpToPIN = DOUBLES.PIN
        nEntries = NUM-ENTRIES(DOUBLES.DuplicateList). 
    IF nEntries > 0 THEN DO:
       DO i = 1 TO nEntries:
           iDouble = INTEGER(ENTRY(i, DOUBLES.DuplicateList)).
           FIND B-PERSONS WHERE B-PERSONS.PIN = iDouble NO-LOCK NO-ERROR.
           IF AVAILABLE B-PERSONS THEN DO:
               ASSIGN LC_DOB = (IF B-PERSONS.DOB_Day > 0 THEN STRING(B-PERSONS.DOB_Day, "99") + "/" ELSE "") +
                               (IF B-PERSONS.DOB_Month > 0 THEN STRING(B-PERSONS.DOB_Month, "99") + "/" ELSE "") +
                               (IF B-PERSONS.DOB_Year > 0 THEN STRING(B-PERSONS.DOB_Year, "9999") ELSE "").
               IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
                  RUN lib\GetProf.p (PERSONS.Prof_Code, NO, OUTPUT cProf).
               END.
               ELSE DO:
                  RUN lib\GetFull.p ("Activity", PERSONS.BA_Code, "0", NO, OUTPUT cProf).
               END.
               cProf = ENTRY(1, cProf).
               EXPORT STREAM X-STREAM DELIMITER ","
                   "" /* DOUBLES.PIN */
                   iDouble
                   B-PERSONS.Gender
                   B-PERSONS.Per_Title
                   B-PERSONS.FirstName
                   B-PERSONS.Father
                   B-PERSONS.Family
                   B-PERSONS.Maiden
                   " " + LC_DOB
                   cProf.
               ASSIGN iXnRec = iXnRec + 1.
           END.
       END.
       EXPORT STREAM X-STREAM DELIMITER ","
           "".
       ASSIGN iXnRec = iXnRec + 1.
    END.
    IF iXnRec > 10000 THEN DO:
        LL_EOF = NO.
        MESSAGE "Only 50,000 Records where Exported!" SKIP(1)
            VIEW-AS ALERT-BOX.
       LEAVE.
    END.
END.
OUTPUT STREAM X-STREAM CLOSE.
IF LL_EOF THEN DO:
   iUpToPIN = 0.
END.
ASSIGN cFilter = "Up to: " + (IF iUpToPIN = 0 THEN "End of File" ELSE ("PIN: " + TRIM(STRING(iUpToPIN))))
    cFileName = GC_Dir + "DoublesListHdr.txt".
OUTPUT STREAM X-STREAM TO VALUE(cFileName).
EXPORT STREAM X-STREAM DELIMITER ","
     CAPS(GC_CoName)
     GC_UserID
     "Date: " + STRING(TODAY,"99/99/9999")
     "Time: " + STRING(TIME, "HH:MM")
     iXnRec.
EXPORT STREAM X-STREAM DELIMITER ","
     cFilter.
OUTPUT STREAM X-STREAM CLOSE.
ASSIGN cSheetsList    = GC_Dir + "DoublesListHdr.txt" + "," + cSheetsList
       cDestSheetCol  = ","
       cXLSNRec       = "2," + TRIM(STRING(iXnRec, ">>>>>9"))
       hXLSParentHndl = FRAME MAIN-Frame:HANDLE.
SESSION:SET-WAIT-STATE ("").

IF iXnRec > 0 THEN DO:
    RUN CallExcel.
END.
RETURN "".
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetAgtBr MAIN-Frame 
PROCEDURE GetAgtBr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iPIN AS INT NO-UNDO.
DEF OUTPUT PARAMETER cList AS CHAR NO-UNDO.
DEF VAR cBranches AS CHAR NO-UNDO.
DEF VAR cAgent AS CHAR NO-UNDO.
DEF VAR cAgtName AS CHAR NO-UNDO.
DEF VAR lLife AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   cList = "".
   FOR EACH POLCOM USE-INDEX HOLDER WHERE POLCOM.PIN      = iPIN
                                      AND POLCOM.Rec_Type = "1" NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK:
       /* Branches List */
       ASSIGN lLife = lLife OR (PRODUCT.Category = "L")
           cBranches = cBranches + (IF LOOKUP(PRODUCT.Br_Code, cBranches) > 0 THEN "" 
                                   ELSE MINIMUM(cBranches, ",") + PRODUCT.Br_Code).
       /*Agent Code */
       IF cAgent = "" THEN cAgent = POLCOM.Agt_Code.
       IF cAgent <> POLCOM.Agt_Code AND 
          cAgent <> "MANY" THEN cAgent = "MANY".
   END.
   IF lLife THEN
       cBranches = cBranches + " (LIFE)".
   IF cAgent <> "" AND cAgent <> "Many" THEN DO:
      RUN lib\GetAgent.p (cAgent, NO, OUTPUT cAgtName).
      cList = "Agent: " + cAgent + " - " + cAgtName +
              "    Brch: " + CAPS(cBranches).
   END.
   ELSE DO:
      IF cAgent <> "" THEN DO:
         cList = "Many Agents..." + "    Brch: " + CAPS(cBranches).
      END.
      ELSE DO:
         cList = "No Agent".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetAmbPID MAIN-Frame 
PROCEDURE GetAmbPID :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cList AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-AMBPID:
       DELETE T-AMBPID.
   END.
   cAMBPID = "".
   FOR EACH PERFORID WHERE PERFORID.PIN = DOUBLES.PIN NO-LOCK,
       EACH X-PERSONS WHERE X-PERSONS.PIN = PERFORID.SourcePIN NO-LOCK:
       CREATE T-AMBPID.
       ASSIGN T-AMBPID.SourcePIN = PERFORID.SourcePIN
           T-AMBPID.SourceName = TRIM(X-PERSONS.Maiden)
           T-AMBPID.PersonID = PERFORID.PersonID.
       cAMBPID = cAMBPID + CRLF + T-AMBPID.SourceName + ": " + T-AMBPID.PersonID.
   END.
   RUN GetAgtBr (DOUBLES.PIN, OUTPUT cList).
   cAMBPID = cAMBPID + CHR(10) + cList.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDplPID MAIN-Frame 
PROCEDURE GetDplPID :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cList AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-DPLPID:
       DELETE T-DPLPID.
   END.
   cDPLPID = "".
   FOR EACH PERFORID WHERE PERFORID.PIN = T-RELATIONS.To_PIN NO-LOCK,
       EACH X-PERSONS WHERE X-PERSONS.PIN = PERFORID.SourcePIN NO-LOCK:
       CREATE T-DPLPID.
       ASSIGN T-DPLPID.SourcePIN = PERFORID.SourcePIN
           T-DPLPID.SourceName = TRIM(X-PERSONS.Maiden)
           T-DPLPID.PersonID = PERFORID.PersonID.
       cDPLPID = cDPLPID + CRLF + T-DPLPID.SourceName + ": " + T-DPLPID.PersonID.
   END.
   RUN GetAgtBr (T-RELATIONS.To_PIN, OUTPUT cList).
   cDPLPID = cDPLPID + CHR(10) + cList.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GoToPIN MAIN-Frame 
PROCEDURE GoToPIN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_PIN AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    FIND B-DOUBLES WHERE B-DOUBLES.PIN = PI_PIN NO-LOCK NO-ERROR.
    IF AVAILABLE B-DOUBLES THEN DO:
       IF (LI_Option = 2 AND B-DOUBLES.NewPIN > 0) OR
          (LI_Option = 3 AND B-DOUBLES.NewPIN = 0) THEN DO:
          ASSIGN LI_Option = 1
                 LR_AmbRecID = RECID(B-DOUBLES)
                 CB_Option = ENTRY(1, CB_Option:LIST-ITEMS)
                 B_Refresh:SENSITIVE = no.
          DISPLAY CB_Option WITH FRAME MAIN-Frame.
          RUN OpenQuery.
       END.
       ELSE DO:
          REPOSITION MAIN-BRW TO RECID RECID(B-DOUBLES) NO-ERROR.
          APPLY "ENTRY" TO MAIN-BRW.
       END.
    END.
    ELSE DO:
       RUN lib\GetPName.p (PI_PIN, no, OUTPUT LC_Work).
       IF RETURN-VALUE <> "" THEN DO: 
           MESSAGE "PIN:" PI_PIN "is INVALID - Not Found On Database!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
       END.
       ELSE DO:
           MESSAGE "PIN:" PI_PIN "-" LC_Work "is Not on Ambiguous List" SKIP(1)
                   "Would you Like to Bring Him on File?" SKIP(1)
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
             TITLE "Please Confirm..."
            UPDATE LL_Work.
           IF NOT LL_Work THEN RETURN "".
           RUN BringOnFile (PI_PIN, YES).
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-Frame:
   CASE LI_Option:
        WHEN 1 THEN
               OPEN QUERY MAIN-BRW 
                      FOR EACH DOUBLES WHERE DOUBLES.IsUpdated = NO USE-INDEX DOUBLES NO-LOCK,
                          EACH PERSONS OF DOUBLES NO-LOCK. 
        WHEN 2 THEN
               OPEN QUERY MAIN-BRW 
                      FOR EACH DOUBLES WHERE DOUBLES.NewPIN = 0 USE-INDEX DNEWPIN NO-LOCK,
                          EACH PERSONS OF DOUBLES NO-LOCK. 
        WHEN 3 THEN
               OPEN QUERY MAIN-BRW 
                      FOR EACH DOUBLES WHERE DOUBLES.NewPIN > 0 
                                         AND DOUBLES.IsUpdated = NO 
                                         AND DOUBLES.NewPIN <> DOUBLES.PIN USE-INDEX DNEWPIN NO-LOCK,
                          EACH PERSONS OF DOUBLES NO-LOCK. 
        WHEN 4 THEN
               OPEN QUERY MAIN-BRW 
                      FOR EACH DOUBLES WHERE DOUBLES.NewPIN > 0 
                                         AND DOUBLES.IsUpdated = YES USE-INDEX DNEWPIN NO-LOCK,
                          EACH PERSONS OF DOUBLES NO-LOCK. 
   END.

   REPOSITION MAIN-BRW TO RECID LR_AmbRecid NO-ERROR.
   IF ERROR-STATUS:ERROR THEN DO:
      GET FIRST MAIN-BRW NO-LOCK.
      REPOSITION MAIN-BRW TO RECID RECID(DOUBLES) NO-ERROR.
   END. 
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-DADR-BRW MAIN-Frame 
PROCEDURE OVC-DADR-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE B-ADDRESS THEN DO:
       ASSIGN DAIN-ADR = B-ADDRESS.Adr_Line1 + CRLF + 
                         B-ADDRESS.Adr_Line2 + CRLF +
                         B-ADDRESS.Adr_Line3 + CRLF +
                         B-ADDRESS.Adr_Phone[1] + CRLF +
                         B-ADDRESS.Adr_Phone[2] + CRLF + 
                         B-ADDRESS.Adr_Phone[3].
    END.
    ELSE 
       ASSIGN DAIN-ADR = "".
    DISPLAY DAIN-ADR
      WITH FRAME MAIN-Frame.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-DRELBrw MAIN-Frame 
PROCEDURE OVC-DRELBrw :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LC_Focus = "R1".
    IF AVAILABLE B-RELATIONS THEN DO:
       ASSIGN iUnpaidPIN = B-RELATIONS.TO_PIN.
    END.
    ELSE DO:
       iUnpaidPIN = 0.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-DuplBrw MAIN-Frame 
PROCEDURE OVC-DuplBrw :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LC_Focus = "C".
    IF AVAILABLE T-RELATIONS THEN DO:
       ASSIGN LI_DuplPIN  = T-RELATIONS.To_PIN
              LI_DuplDate = (C-PERSONS.DOB_Year * 10000) + 
                            (C-PERSONS.DOB_Month *  100) + C-PERSONS.DOB_Day            
              LC_DuplGender = C-PERSONS.Gender
              LC_DuplFull = C-PERSONS.Per_Title + " " +
                            (IF (INDEX("MF",C-PERSONS.Gender) > 0) 
                                THEN (C-PERSONS.FirstName +  " "  + C-PERSONS.Father +  " "  + C-PERSONS.Family +  
                                     (IF (C-PERSONS.Maiden <>  "" ) THEN (" (" + C-PERSONS.Maiden +  ")" ) ELSE ("")))
                                ELSE (C-PERSONS.FirstName +  " ("  + C-PERSONS.Maiden +  ")" ))
              B_Open:SENSITIVE = yes
              B_Edit:SENSITIVE = LL_CanEdit
              LC_Work = TRIM(STRING(LI_DuplPIN,">>>>>>>9"))
              B_GoTo:LABEL = "Go to " + LC_Work 
              B_GoTo:SENSITIVE = yes
              B_GoTo:TOOLTIP = "Go To PIN: " + LC_Work
              LC_Work = Trim(String(LI_DuplPIN,">>>>>>>9"))
              B_Edit:TOOLTIP = "Edit PIN: " + LC_Work
              B_Open:TOOLTIP = "View PIN: " + LC_Work
              LC_Unique = GetDouble(T-RELATIONS.To_PIN)
              LL_PHolder1  = CAN-FIND(FIRST POLCOM WHERE POLCOM.PIN = C-PERSONS.PIN NO-LOCK)
              LL_Insured1  = CAN-FIND(FIRST INSURED WHERE INSURED.PIN = C-PERSONS.PIN NO-LOCK)
              LL_Accounts1 = CAN-FIND(FIRST ACCOUNTS WHERE ACCOUNTS.PIN = C-PERSONS.PIN NO-LOCK)
              LL_Agent1    = CAN-FIND(FIRST AGENTS WHERE AGENTS.PIN = C-PERSONS.PIN NO-LOCK)
              cDuplProf = "".
        IF INDEX("MF",C-PERSONS.Gender) > 0 THEN DO:
           RUN lib\GetProf.p (C-PERSONS.Prof_Code, NO, OUTPUT cDuplProf).
           ASSIGN cDuplProf = (IF C-PERSONS.ID_Card = "" THEN " (Unkown ID)"
                                 ELSE " (ID: " + C-PERSONS.ID_Card + ")") + 
                             " Profession: " + ENTRY(1, cDuplProf).
        END.
        ELSE DO:
           RUN lib\GetFull.p ("Activity", C-PERSONS.BA_Code, "0", NO, OUTPUT cDuplProf).
           ASSIGN cDuplProf = (IF C-PERSONS.ID_Card = "" THEN " (Unkown Reg#)"
                                 ELSE " (Reg# " + C-PERSONS.ID_Card) +
                             " Activity: " + ENTRY(1, cDuplProf).
        END.
        RUN GetDplPID.
        LC_DuplFull = LC_DuplFull + cDuplProf +
                      CHR(10) + REPLACE(cDPLPID, CRLF, " ").
       DISPLAY LL_PHolder1 LL_Insured1 LL_Accounts1 LC_DuplFull LL_Agent1
           WITH FRAME MAIN-Frame.
  /*      MESSAGE LC_Unique SKIP DOUBLES.PIN ":" DOUBLES.NewPIN.  */
       IF DOUBLES.NewPIN = 0 AND
          (SUBSTR(LC_Unique,1,6) = "Unique" OR
           LC_Unique = "") THEN DO:
          ASSIGN B_SameAs:LABEL = "PIN: [ " + 
                                  Trim(String(T-RELATIONS.To_PIN,">>>>>>>9")) +
                                  " ] REPLACES PIN: [ " +
                                  Trim(String(DOUBLES.PIN,">>>>>>>9")) + " ]"
                 B_SameAs:SENSITIVE = yes.
       END.
       ELSE DO:
          ASSIGN B_SameAs:LABEL = ""
                 B_SameAs:SENSITIVE = no.

       END.
       ASSIGN B_GoTo:LABEL = "Go to " + LC_Work 
              B_GoTo:SENSITIVE = (LC_Unique <> "  (*)")
              B_GoTo:TOOLTIP = "Go To PIN: " + LC_Work.

       OPEN QUERY DREL-BRW
            FOR EACH B-RELATIONS WHERE B-RELATIONS.PIN = T-RELATIONS.To_PIN NO-LOCK,
                EACH B2-PERSONS WHERE B2-PERSONS.PIN = B-RELATIONS.To_PIN NO-LOCK.
       DISPLAY DREL-BRW
          WITH FRAME MAIN-FRAME.

       OPEN QUERY DADR-BRW
            FOR EACH B-ADDRESS WHERE B-ADDRESS.PIN = T-RELATIONS.To_PIN NO-LOCK.
       DISPLAY DADR-BRW
          WITH FRAME MAIN-FRAME.
       GET FIRST DADR-BRW NO-LOCK.
       IF AVAILABLE B-ADDRESS THEN DO:
          APPLY "VALUE-CHANGED" TO DADR-BRW.
       END.
       ELSE
          ASSIGN DAIN-ADR:SCREEN-VALUE = "".
    END.
    ELSE DO:
        CLOSE QUERY DADR-BRW.
        CLOSE QUERY DREL-BRW.
        ASSIGN LL_PHolder1  = no
               LL_Insured1  = no
               LL_Accounts1 = NO
               LL_Agent1 = NO
               LI_DuplPIN = 0.
        DISABLE B_SameAs  B_Edit WITH FRAME MAIN-FRAME.
        DISPLAY LL_PHolder1 LL_Insured1 LL_Accounts1 LL_Agent1
           WITH FRAME MAIN-Frame.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MainBrw MAIN-Frame 
PROCEDURE OVC-MainBrw :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE DOUBLES THEN DO:
       ASSIGN LI_AmbPIN  = DOUBLES.PIN
              LI_AmbDate = (PERSONS.DOB_Year * 10000) + 
                           (PERSONS.DOB_Month *  100) + PERSONS.DOB_Day
              LC_AmbGender = PERSONS.Gender
              LC_AmbFull   = PERSONS.Per_Title + " " +
                             (IF (INDEX("MF",PERSONS.Gender) > 0) 
                                 THEN (PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  
                                       (IF (PERSONS.Maiden <>  "" ) THEN (" (" + PERSONS.Maiden +  ")" ) ELSE ("")))
                                 ELSE (PERSONS.FirstName +  " ("  + PERSONS.Maiden +  ")" ))
              LL_AmdDone   = DOUBLES.IsUpdated
              cAmbProf = "".
       RUN CreateRelations.
       RUN GetAmbPID.
       IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
          RUN lib\GetProf.p (PERSONS.Prof_Code, NO, OUTPUT cAmbProf).
          ASSIGN cAmbProf = (IF PERSONS.ID_Card = "" THEN " (Unkown ID)"
                                ELSE " (ID: " + PERSONS.ID_Card + ")") + 
                             " Profession: " + ENTRY(1, cAmbProf).
       END.
       ELSE DO:
          RUN lib\GetFull.p ("Activity", PERSONS.BA_Code, "0", NO, OUTPUT cAmbProf).
          ASSIGN cAmbProf = (IF PERSONS.ID_Card = "" THEN " (Unkown Reg#)"
                                ELSE " (Reg# " + PERSONS.ID_Card) +
                             " Activity: " + ENTRY(1, cAmbProf).
       END.
       LC_AmbFull = LC_AmbFull + cAmbProf +
                    CHR(10) + REPLACE(cAMBPID, CRLF, " ").
       ASSIGN LC_OldList  = DOUBLES.DuplicateList
              LR_AmbRecid = RECID(DOUBLES)
              LL_PHolder  = CAN-FIND(FIRST POLCOM WHERE POLCOM.PIN = PERSONS.PIN NO-LOCK)
              LL_Insured  = CAN-FIND(FIRST INSURED WHERE INSURED.PIN = PERSONS.PIN NO-LOCK)
              LL_Accounts = CAN-FIND(FIRST ACCOUNTS WHERE ACCOUNTS.PIN = PERSONS.PIN NO-LOCK)
              LL_Agent    = CAN-FIND(FIRST AGENTS WHERE AGENTS.PIN = PERSONS.PIN NO-LOCK).
       
       DISPLAY LL_PHolder LL_Insured LL_Accounts LC_AmbFull LL_Agent
          WITH FRAME MAIN-Frame.
       LC_AmbFull:BGCOLOR = (IF INDEX(LC_AmbFull, "(LIFE)") > 0 THEN 11 ELSE 14).
       OPEN QUERY DUPL-BRW
            FOR EACH T-RELATIONS NO-LOCK,
                EACH C-PERSONS WHERE C-PERSONS.PIN = T-RELATIONS.To_PIN NO-LOCK.
       DISPLAY DUPL-BRW WITH FRAME MAIN-FRAME.
       GET FIRST DUPL-BRW NO-LOCK.
       RUN OVC-DuplBrw.
       OPEN QUERY MREL-BRW
            FOR EACH RELATIONS  WHERE RELATIONS.PIN  = DOUBLES.PIN NO-LOCK,
                EACH B1-PERSONS WHERE B1-PERSONS.PIN = RELATIONS.To_PIN NO-LOCK.
       DISPLAY MREL-BRW WITH FRAME MAIN-FRAME.

       OPEN QUERY MADR-BRW
            FOR EACH ADDRESS WHERE ADDRESS.PIN = DOUBLES.PIN NO-LOCK.
       DISPLAY MADR-BRW WITH FRAME MAIN-FRAME.
       GET FIRST MADR-BRW NO-LOCK.
       IF AVAILABLE ADDRESS THEN DO:
          APPLY "VALUE-CHANGED" TO MADR-BRW.
       END.
       ELSE 
          ASSIGN MAIN-ADR:SCREEN-VALUE = "".
       ASSIGN LC_Focus = "M"
              LI_SeekPIN = DOUBLES.PIN
              B_Open:SENSITIVE = yes
              B_Edit:SENSITIVE = LL_CanEdit
              B_GoTo:SENSITIVE = no
              LC_Work = Trim(String(LI_SeekPIN,">>>>>>>9"))
              B_Edit:TOOLTIP = "Edit PIN: " + LC_Work
              B_Open:TOOLTIP = "View PIN: " + LC_Work
              B_SameAs:LABEL = ""
              B_SameAs:SENSITIVE = no
              B_SameAs:TOOLTIP = "" 
              B_GoTo:SENSITIVE = no.

       IF DOUBLES.NewPIN = 0 THEN DO:
           ASSIGN LC_Status:LABEL = "Still"
                  LC_Status = "Unsolved"
                  LC_Work   = Trim(String(DOUBLES.PIN,">>>>>>>9"))
                  B_IsUnique:LABEL = LC_Work + " is Unique"
                  B_IsUnique:SENSITIVE = yes
                  B_IsUnique:TOOLTIP = "Press if PIN: " + LC_Work + " Is Unique".
       END.
       ELSE DO:
           IF DOUBLES.NewPIN = DOUBLES.PIN THEN DO:
               ASSIGN LC_Status:LABEL = "Is"
                      LC_Status = "Unique"
                      B_IsUnique:LABEL = ""
                      B_IsUnique:SENSITIVE = no
                      B_IsUnique:TOOLTIP = "".
           END.
           ELSE DO:
               ASSIGN LC_Status:LABEL = "Is the Same as"
                      LC_Status = TRIM(STRING(DOUBLES.NewPIN,">>>>>>>9"))
                      B_IsUnique:LABEL = ""
                      B_IsUnique:SENSITIVE = no
                      B_IsUnique:TOOLTIP = "".
           END.
       END.

       DISPLAY LC_Status WITH FRAME MAIN-FRAME.
       IF LI_Option >= 3 AND DOUBLES.NewPIN > 0 THEN
          ASSIGN B_ShowOne:LABEL = "Show Doubles of " + TRIM(STRING(DOUBLES.NewPIN,">>>>>>>9"))
                 B_ShowOne:TOOLTIP = B_ShowOne:LABEL
                 B_ShowOne:SENSITIVE = yes.
       ELSE
          ASSIGN B_ShowOne:LABEL = ""
                 B_ShowOne:TOOLTIP = ""
                 B_ShowOne:SENSITIVE = no.

    END.
    ELSE DO:
       CLOSE QUERY DUPL-BRW.
       CLOSE QUERY MADR-BRW.
       CLOSE QUERY MREL-BRW.
       CLOSE QUERY DADR-BRW.
       CLOSE QUERY DREL-BRW.
       DISABLE B_GoTo B_IsUnique B_Open B_SameAs B_Edit
          WITH FRAME MAIN-Frame.
       ASSIGN LC_Focus = "M"
              LL_PHolder  = no
              LI_SeekPIN = 0
              LL_Insured  = no
              LL_Accounts = NO
              LL_Agent = NO
              B_ShowOne:LABEL = ""
              B_ShowOne:TOOLTIP = ""
              B_ShowOne:SENSITIVE = NO
              B_IsUnique:LABEL = ""
              B_IsUnique:SENSITIVE = no
              B_IsUnique:TOOLTIP = ""
              B_SameAs:LABEL = ""
              B_SameAs:SENSITIVE = no
              B_SameAs:TOOLTIP = "" 
              B_GoTo:SENSITIVE = NO
              B_Refresh:SENSITIVE = no
              B_GoTo:LABEL = ""
              MAIN-ADR:SCREEN-VALUE = ""
              DAIN-ADR:SCREEN-VALUE = ""
              LC_Status:SCREEN-VALUE = ""
              LC_AmbFull:SCREEN-VALUE = "".
       DISPLAY LL_PHolder LL_Insured LL_Accounts LL_Agent
          WITH FRAME MAIN-Frame.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MRELBrw MAIN-Frame 
PROCEDURE OVC-MRELBrw :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LC_Focus = "R".
    IF AVAILABLE RELATIONS THEN DO:
       ASSIGN iUnpaidPIN  = RELATIONS.TO_PIN.
    END.
    ELSE DO:
       iUnpaidPIN   = 0.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintCase MAIN-Frame 
PROCEDURE PrintCase :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF LC_Focus <> "M" THEN DO:
        MESSAGE "Option Available ONLY When Ambiguous Browse has Focus!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
        RETURN "".
    END.
    LL_Work = NO.
    MESSAGE "Would you Like to Print Only this Ambiguous Case?" SKIP(1)
            "WARNING: a NO Answer will Print ALL Cases on File." SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
       TITLE "Please Confirm..."
      UPDATE LL_Work.
    IF LL_Work = ? THEN RETURN "".
    IF LL_Work THEN DO:
       LC_Program = GetProgram("util\PrintDoubleCase.p", GL_Develop).
       RUN VALUE(LC_Program) (LI_SeekPIN).
    END.
    ELSE DO:
        LC_Program = GetProgram("util\PrintDoubles.p", GL_Develop).
        RUN VALUE(LC_Program).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintList MAIN-Frame 
PROCEDURE PrintList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LC_Focus <> "M" THEN DO:
       MESSAGE "Option Available ONLY When Ambiguous Browse has Focus!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "".
   END.
   IF LOOKUP(GC_CoDir, "ADIR,SNA,ASF") > 0 THEN DO:
      LL_Work = YES.
      IF LL_Work = YES THEN DO:
         LC_Program = GetProgram("util\ConnectTIMS.p", GL_Develop).
         RUN VALUE(LC_Program).
         IF RETURN-VALUE <> "" THEN DO:
            MESSAGE "Could Not Connect to Temporary Database!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         LC_Program = GetProgram("util\DoublesPrintAgent.w", GL_Develop).
         RUN VALUE(LC_Program).
         DISCONNECT T-IMS.
      END.
   END.
   ELSE DO:
      LC_Program = GetProgram("util\DoublesPrint.w", GL_Develop).
      RUN VALUE(LC_Program).
   END.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RefreshAmbiguous MAIN-Frame 
PROCEDURE RefreshAmbiguous :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iSavedPIN AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF DOUBLES.NewPIN <> 0 THEN DO:
      MESSAGE "This Option is POSSIBLE ONLY When" SKIP(1)
              "NO ASSIGNEMENT is DONE on the PIN!" SKIP(1)
              "Remove Assignment in case you really" SKIP
              "Need to Refresh the Ambiguous Records" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN "".
   END.
   ASSIGN iSavedPIN = LI_AmbPIN
          LL_Work = NO.
   MESSAGE "Sure you want to Refresh Ambiguous Records" SKIP(1)
           "For PIN:" iSavedPIN SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
     UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "".
   FIND B-DOUBLES WHERE B-DOUBLES.PIN = iSavedPIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-DOUBLES THEN DO:
       MESSAGE "Someone is Locking the Record - Cannot Proceed!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "".
   END.
   DELETE B-DOUBLES.
   RUN BringOnFile (iSavedPIN, YES).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RemovePIN MAIN-Frame 
PROCEDURE RemovePIN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cList AS CHAR NO-UNDO.
DEF VAR iSameAs AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF NOT AVAILABLE T-RELATIONS THEN RETURN "".
   IF LC_Focus <> "C" THEN DO:
      MESSAGE "Option Available When Ambiguous Browse has Focus!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN "".
   END.
   IF T-RELATIONS.SameAs <> "  (*)" AND
      T-RELATIONS.SameAs <> "Unique" AND
      T-RELATIONS.SameAs <> "" THEN DO:
      iSameAs = INTEGER(T-RELATIONS.SameAs) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN RETURN "".
      IF iSameAs = DOUBLES.PIN THEN DO:
         MESSAGE "PIN is to be Replaced by:" DOUBLES.PIN SKIP(1)
                 "Cannot Remove!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
         RETURN "".
      END.
   END.
   IF T-RELATIONS.SameAs = "Unique" AND
      DOUBLES.NewPIN = LI_DuplPIN THEN DO:
       MESSAGE "PIN is the Replacement of PIN:" DOUBLES.PIN SKIP(1)
               "Cannot Remove!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "".
   END.
   LC_Work = TRIM(STRING(LI_DuplPIN)).
   FIND B-DOUBLES WHERE RECID(B-DOUBLES) = LR_AmbRecid EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE B-DOUBLES THEN DO:
/*       IF B-DOUBLES.NewPIN = 0 THEN DO:  */
          ASSIGN cList = REPLACE(B-DOUBLES.DuplicateList, LC_Work, "")
                 cList = REPLACE(cList, ", ,", ",")
                 B-DOUBLES.DuplicateList = cList.
/*       END.  */
      FIND B-DOUBLES WHERE RECID(B-DOUBLES) = LR_AmbRecid NO-LOCK NO-ERROR.
   END.
   RUN OVC-MainBrw.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReplacePIN MAIN-Frame 
PROCEDURE ReplacePIN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-Frame:
  IF LC_AmbGender = "B" THEN DO:
      MESSAGE "PIN:" LI_AmbPIN "is a BANK!" SKIP(1)
              "This ENTITY CANNOT BE REPLACED" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
  END.
  IF LI_AmbDate > 0 AND
     LI_DuplDate <> LI_AmbDate THEN DO:
     ASSIGN LC_Work = (IF LI_DuplDate = 0 THEN "has NO Birthdate!"
                          ELSE "has a DIFFERENT One!")
            LL_Work = NO.
     IF LL_CanReplace THEN DO:
         MESSAGE "Ambiguous PIN:" LI_AmbPIN "has a Birthdate, and" SKIP
                 " Selected PIN:"  LI_DuplPIN LC_Work SKIP(1)
                 "** Make sure you're not Loosing any Data **" SKIP(1)
                 "  Proceed to make the Duplicate Assignement?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Decide..."
          UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN "".
     END.
     ELSE DO:
         MESSAGE "Ambiguous PIN:" LI_AmbPIN "has a Birthdate, and" SKIP
                 " Selected PIN:"  LI_DuplPIN LC_Work SKIP(1)
                 "           You cannot Proceed."
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
     END.
  END.
  
  IF LC_AmbGender <> LC_DuplGender THEN DO:
     ASSIGN LL_Work = no.
     MESSAGE "Ambiguous PIN:" LI_AmbPIN "and Selected PIN:" LI_DuplPIN "Has DIFFERENT Genders!" SKIP(1)
             "        ** Make sure you're KEEPING the Right One **" SKIP(1)
             "  Proceed to make the Duplicate Assignement?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Decide..."
      UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN "".
  END.
  IF LC_Unique = "" THEN DO:
     FIND B-DOUBLES WHERE B-DOUBLES.PIN = T-RELATIONS.To_PIN 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF AVAILABLE B-DOUBLES THEN DO:
        ASSIGN B-DOUBLES.NewPIN = B-DOUBLES.PIN
               B-DOUBLES.User_No = GI_UserNo.
     END.
     FIND B-DOUBLES WHERE B-DOUBLES.PIN = T-RELATIONS.To_PIN NO-LOCK NO-ERROR.
  END.
  FIND DOUBLES WHERE RECID(DOUBLES) = LR_AmbRecID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF NOT AVAILABLE DOUBLES THEN DO:
     MESSAGE "Currently Locked by another User"
             "Please try sometimes later"
        VIEW-AS ALERT-BOX INFORMATION.
     RETURN "".
  END.
  ASSIGN DOUBLES.NewPIN = T-RELATIONS.To_PIN
         DOUBLES.User_No = GI_UserNo.
  FIND DOUBLES WHERE RECID(DOUBLES) = LR_AmbRecID NO-LOCK NO-ERROR.
  RUN CleanLists (DOUBLES.PIN).
  MAIN-BRW:Refresh().
  APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SearchForPIN MAIN-Frame 
PROCEDURE SearchForPIN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Work = "".
    RUN help\Persons.w(False, "", INPUT-OUTPUT LC_Work).
    IF LC_Work <> "" THEN DO:
       Assign LI_Work = INTEGER(ENTRY(1,LC_Work))
              LC_Work = ENTRY(2,LC_Work).
       FIND B-DOUBLES WHERE B-DOUBLES.PIN = LI_Work NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-DOUBLES THEN DO:
          MESSAGE "PIN:" LI_Work "-" LC_Work "is Not on Ambiguous List" SKIP(1)
                  "Would you Like to Bring Him on File?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
           UPDATE LL_Work.
          IF NOT LL_Work THEN RETURN "".
          RUN BringOnFile (LI_Work, YES).
       END.
       ELSE DO:
          ASSIGN LR_AmbRecID = RECID(B-DOUBLES).
          IF B-DOUBLES.NewPIN = 0 AND LI_Option = 3 OR
             B-DOUBLES.NewPIN > 0 AND LI_Option = 2 THEN DO:
              ASSIGN LI_Option = 1
                     CB_Option = ENTRY(1, CB_Option:LIST-ITEMS).
              DISPLAY CB_Option WITH FRAME MAIN-Frame.
              RUN OpenQuery.
          END.
          REPOSITION MAIN-BRW TO RECID LR_AmbRecid NO-ERROR.
          IF ERROR-STATUS:ERROR THEN DO:
             GET FIRST MAIN-BRW NO-LOCK.
             REPOSITION MAIN-BRW TO RECID RECID(DOUBLES) NO-ERROR.
          END. 
          RUN OVC-MainBrw.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAsUnique MAIN-Frame 
PROCEDURE SetAsUnique :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-Frame:
   FIND DOUBLES WHERE RECID(DOUBLES) = LR_AmbRecID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE DOUBLES THEN DO:
      MESSAGE "Currently Locked by another User"
              "Please try sometimes later"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.
   ASSIGN DOUBLES.NewPIN = DOUBLES.PIN
          DOUBLES.User_No = GI_UserNo.
   FIND DOUBLES WHERE RECID(DOUBLES) = LR_AmbRecID NO-LOCK NO-ERROR.
   RUN CleanLists (DOUBLES.PIN).
   MAIN-BRW:Refresh().
   RUN OVC-MainBrw.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowAccounts MAIN-Frame 
PROCEDURE ShowAccounts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    CASE LC_Focus:
        WHEN "M" THEN LI_Work = LI_SeekPIN.
        WHEN "C" THEN LI_Work = LI_DuplPIN.
        OTHERWISE LI_Work = iUnpaidPIN.
    END CASE.
    IF LI_Work = 0 THEN DO:
       MESSAGE "No PIN is in Focus!" SKIP(1)
               "Please select PIN First" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
       RETURN "".
    END.
    FIND PERSONS WHERE PERSONS.PIN = LI_Work NO-LOCK NO-ERROR.
    IF AVAILABLE PERSONS THEN DO:
       ASSIGN MAIN-REC = RECID(PERSONS)
              FRAME MAIN-Frame:HIDDEN = YES
              whMain = FRAME MAIN-Frame:PARENT
              whMain:WIDTH = 120
              whMain:HEIGHT = 21.
       LC_Program = GetProgram("acc\gl\accounts.w", GL_Develop).
       RUN VALUE(LC_Program) (MAIN-REC, whMain).
       FRAME MAIN-Frame:HIDDEN = NO.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowPolicies MAIN-Frame 
PROCEDURE ShowPolicies :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    CASE LC_Focus:
        WHEN "M" THEN LI_Work = LI_SeekPIN.
        WHEN "C" THEN LI_Work = LI_DuplPIN.
        OTHERWISE LI_Work = iUnpaidPIN.
    END CASE.
    IF LI_Work = 0 THEN DO:
       MESSAGE "No PIN is in Focus!" SKIP(1)
               "Please select PIN First" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
       RETURN "".
    END.
    ASSIGN LC_Work = "H," + TRIM(STRING(LI_Work,">>>>>>>>9"))
        FRAME MAIN-Frame:HIDDEN = YES
        whMain = FRAME MAIN-Frame:PARENT
        whMain:WIDTH = 120
        whMain:HEIGHT = 21
        LC_Program = GetProgram("insur\PolCom.w", GL_Develop).
    RUN VALUE(LC_Program) (LC_Work).
    FRAME MAIN-Frame:HIDDEN = NO.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowUnpaid MAIN-Frame 
PROCEDURE ShowUnpaid :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iPIN AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    CASE LC_Focus:
        WHEN "M" THEN iPIN = LI_SeekPIN.
        WHEN "C" THEN iPIN = LI_DuplPIN.
        OTHERWISE iPIN = iUnpaidPIN.
    END CASE.
    IF iPIN = 0 THEN DO:
       MESSAGE "No PIN is in Focus!" SKIP(1)
               "Please select PIN First" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
       RETURN "".
    END.
    IF CAN-FIND (FIRST UNPAID WHERE UNPAID.PIN = iPIN) THEN DO:
        ASSIGN FRAME MAIN-Frame:HIDDEN = YES
               whMain = FRAME MAIN-Frame:PARENT
               whMain:WIDTH = 120
               whMain:HEIGHT = 21
               LC_Program = GetProgram("insur\UnpPIN.w", GL_Develop).
       RUN VALUE(LC_Program) (iPIN, whMain).
       FRAME MAIN-Frame:HIDDEN = NO.
    END.
    ELSE DO:
       MESSAGE "No Unpaid Record was Found for PIN:" iPIN SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDouble MAIN-Frame 
PROCEDURE UpdateDouble :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_PIN AS INT NO-UNDO.
DEF VAR LC_Delete    AS CHAR   NO-UNDO.
DEF VAR LI_Nbr       AS INT    NO-UNDO.
DEF VAR LC_OldList   AS CHAR   NO-UNDO.
DEF VAR LI_PIN       AS INT    NO-UNDO.

ASSIGN LL_ReOpen = no
       LC_Delete = "".
DO WITH FRAME MAIN-Frame:
   FIND B-PERSONS WHERE B-PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-PERSONS THEN RETURN "ERROR".
   RUN util\GetDBles.p (B-PERSONS.PIN,       B-PERSONS.Gender,
                        B-PERSONS.FirstName, B-PERSONS.Father , 
                        B-PERSONS.Family ,   B-PERSONS.Maiden,
                        B-PERSONS.DOB_Day, 
                        B-PERSONS.DOB_Month, 
                        B-PERSONS.DOB_Year, 
                        OUTPUT LC_List).
   IF LC_List = "" THEN DO:
      FIND DOUBLES WHERE DOUBLES.PIN = PI_PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE DOUBLES THEN DO:
         FIND FIRST B-DOUBLES WHERE B-DOUBLES.PIN > PI_PIN NO-LOCK NO-ERROR.
         IF NOT AVAILABLE B-DOUBLES THEN DO:
            FIND FIRST B-DOUBLES NO-LOCK NO-ERROR.
         END.
         ASSIGN LR_Recid = RECID(B-DOUBLES).
         DELETE DOUBLES.
         LL_ReOpen = yes.
      END.
   END.
   ELSE DO:
      FIND DOUBLES WHERE DOUBLES.PIN = PI_PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE DOUBLES THEN DO:
         CREATE DOUBLES.
         ASSIGN DOUBLES.PIN       = PI_PIN
                DOUBLES.HitList   = ""
                DOUBLES.IsUpdated = no
                DOUBLES.NewPIN    = 0
                DOUBLES.DuplicateList = LC_List
                LR_Recid          = (IF LC_Focus = "M" THEN RECID(DOUBLES) ELSE LR_RecID)
                LL_ReOpen         = yes.
      END.
      ELSE DO:
         ASSIGN DOUBLES.DuplicateList = LC_List.
         FIND DOUBLES WHERE DOUBLES.PIN = PI_PIN NO-LOCK NO-ERROR.   
      END.
      FOR EACH R-RELATIONS WHERE R-RELATIONS.PIN = B-PERSONS.PIN
                             AND R-RELATIONS.Relation = "R" NO-LOCK:
          ASSIGN DOUBLES.NewPIN = DOUBLES.PIN.
          LEAVE.
      END.
   END.
   IF LC_Focus = "M" THEN DO:
      ASSIGN LI_Nbr = NUM-ENTRIES(LC_OldList).
      DO i = 1 TO LI_Nbr:
         LI_PIN = INTEGER(ENTRY(i,LC_OldList)).
         FIND B-DOUBLES WHERE B-DOUBLES.PIN = LI_PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE B-DOUBLES THEN DO:
            FIND B-PERSONS WHERE B-PERSONS.PIN = B-DOUBLES.PIN NO-LOCK NO-ERROR.
            IF NOT AVAILABLE B-PERSONS THEN RETURN "ERROR".
            RUN util\GetDBles.p (B-PERSONS.PIN,       B-PERSONS.Gender,
                                 B-PERSONS.FirstName, B-PERSONS.Father , 
                                 B-PERSONS.Family ,   B-PERSONS.Maiden,
                                 B-PERSONS.DOB_Day, 
                                 B-PERSONS.DOB_Month, 
                                 B-PERSONS.DOB_Year, 
                                 OUTPUT LC_List).
            IF LC_List = "" THEN DO:
               DELETE B-DOUBLES.
               LL_ReOpen = yes.
            END.
            ELSE
               ASSIGN B-DOUBLES.DuplicateList = LC_List.
         END.
      END.
   END.

   ASSIGN LC_Work = Trim(String(PI_PIN,">>>>>>>9")).
   FOR EACH DOUBLES WHERE DOUBLES.DuplicateList CONTAINS LC_Work NO-LOCK,
       EACH B-PERSONS WHERE B-PERSONS.PIN = DOUBLES.PIN NO-LOCK:
       RUN util\GetDBles.p (B-PERSONS.PIN,       B-PERSONS.Gender,
                            B-PERSONS.FirstName, B-PERSONS.Father , 
                            B-PERSONS.Family ,   B-PERSONS.Maiden,
                            B-PERSONS.DOB_Day, 
                            B-PERSONS.DOB_Month, 
                            B-PERSONS.DOB_Year, 
                            OUTPUT LC_List).
       IF LC_List = "" THEN DO:
          LC_Delete = LC_Delete + "," + Trim(String(DOUBLES.PIN,">>>>>>>9")).
       END.
       ELSE DO:
          FIND B-DOUBLES WHERE B-DOUBLES.PIN = DOUBLES.PIN 
                         EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF AVAILABLE B-DOUBLES THEN
             ASSIGN B-DOUBLES.DuplicateList = LC_List.
       END.
   END.

   IF LC_Delete <> "" THEN DO:
      ASSIGN LC_Delete = SUBSTR(LC_Delete,2)
             LI_Nbr    = NUM-ENTRIES(LC_Delete)
             LL_ReOpen = yes.
      DO i = 1 TO LI_Nbr:
         FIND DOUBLES WHERE DOUBLES.PIN = INTEGER(ENTRY(i,LC_Delete))
              EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE DOUBLES THEN DO:
            DELETE DOUBLES.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewPerson MAIN-Frame 
PROCEDURE ViewPerson :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
/*     MESSAGE LC_Focus iUnpaidPIN.  */
    CASE LC_Focus:
        WHEN "M" THEN LI_Work = LI_SeekPIN.
        WHEN "C" THEN LI_Work = LI_DuplPIN.
        OTHERWISE LI_Work = iUnpaidPIN.
    END CASE.
    IF LI_Work = 0 THEN DO:
       MESSAGE "No PIN is in Focus!" SKIP(1)
               "Please select PIN First" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
       RETURN "".
    END.
    FIND PERSONS WHERE PERSONS.PIN = LI_Work NO-LOCK NO-ERROR.
    IF AVAILABLE PERSONS THEN DO:
       LC_Program = GetProgram("root\PersonDE.w", GL_Develop).
       RUN VALUE(LC_Program) (BUFFER PERSONS, "View", 
                              FRAME MAIN-Frame:Handle, OUTPUT LL_Work).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE WhereInsured MAIN-Frame 
PROCEDURE WhereInsured :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    CASE LC_Focus:
        WHEN "M" THEN LI_Work = LI_SeekPIN.
        WHEN "C" THEN LI_Work = LI_DuplPIN.
        OTHERWISE LI_Work = iUnpaidPIN.
    END CASE.
    IF LI_Work = 0 THEN DO:
       MESSAGE "No PIN is in Focus!" SKIP(1)
               "Please select PIN First" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
       RETURN "".
    END.
    FIND B-PERSONS WHERE B-PERSONS.PIN = LI_Work NO-LOCK NO-ERROR.
    IF AVAILABLE B-PERSONS THEN DO:
        ASSIGN LC_Work = "H," + TRIM(STRING(LI_Work,">>>>>>>>9"))
            FRAME MAIN-Frame:HIDDEN = YES
            whMain = FRAME MAIN-Frame:PARENT
            whMain:WIDTH = 120
            whMain:HEIGHT = 21
            LC_Program = GetProgram("insur\Insureds.w", GL_Develop).
        RUN VALUE(LC_Program) (LI_Work, whMain).
        ASSIGN FRAME MAIN-Frame:HIDDEN = NO.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE WhereUsed MAIN-Frame 
PROCEDURE WhereUsed :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFullName AS CHAR NO-UNDO.
DEF VAR cFile AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    CASE LC_Focus:
        WHEN "M" THEN LI_Work = LI_SeekPIN.
        WHEN "C" THEN LI_Work = LI_DuplPIN.
        OTHERWISE LI_Work = iUnpaidPIN.
    END CASE.
    IF LI_Work = 0 THEN DO:
       MESSAGE "No PIN is in Focus!" SKIP(1)
               "Please select PIN First" SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
       RETURN "".
    END.
    FIND B-PERSONS WHERE B-PERSONS.PIN = LI_Work NO-LOCK NO-ERROR.
    IF AVAILABLE B-PERSONS THEN DO:
        ASSIGN FRAME MAIN-Frame:HIDDEN = NO
               cFullName = B-PERSONS.FirstName + " " +
                           B-PERSONS.Father + " " +
                           B-PERSONS.Family + " " +
                           (IF B-PERSONS.Maiden <> "" THEN "( " + B-PERSONS.Maiden + ")" ELSE "")
               cFile = "C:\IMS\PINWhereUsed.txt".
        OUTPUT STREAM OUT-STREAM TO VALUE(cFile).
        DISPLAY STREAM OUT-STREAM
            "Report Where a PIN is USED - Date:" AT 1 TODAY FORMAT "99/99/9999"
                         "  Time:" STRING(TIME, "HH:MM:SS") SKIP(1)
                "   PIN: " + TRIM(STRING(LI_Work)) + " - " + cFullName AT 5 FORMAT "X(150)"
                "Gender:" AT 5 B-PERSONS.Gender
                "   DOB:" AT 5 B-PERSONS.DOB_Day FORMAT ">>" "/"
                               B-PERSONS.DOB_Month FORMAT ">>" "/"
                               B-PERSONS.DOB_Year FORMAT ">>>>" 
                "Mobile:" AT 5 B-PERSONS.Mobile SKIP(1)
           WITH FRAME WU-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
        RUN util\WherePINisUsed.p (LI_Work, YES).
        OUTPUT STREAM OUT-STREAM CLOSE.
        RUN util\ViewFilD.w (cFile).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetDouble MAIN-Frame 
FUNCTION GetDouble RETURNS CHARACTER
  ( PI_PIN AS INT) :
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  ASSIGN LC_RETURN = "  (*)".
  FIND B-DOUBLES WHERE B-DOUBLES.PIN = PI_PIN NO-LOCK NO-ERROR.
  IF AVAILABLE B-DOUBLES THEN DO:
     IF B-DOUBLES.NewPIN = 0 THEN
        LC_RETURN = "".
     ELSE 
        IF B-DOUBLES.NewPIN <> B-DOUBLES.PIN THEN 
          LC_Return = Trim(String(B-DOUBLES.NewPIN,">>>>>>>9")).
        ELSE
          LC_RETURN = "Unique".
  END.
  RETURN (LC_RETURN).   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

