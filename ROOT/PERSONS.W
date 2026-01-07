&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  root\Persons.w
      PURPOSE:  Persons Table
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           PERSONS
/*&SCOPED-DEFINE SUB-MODULE       */

&SCOPED-DEFINE MAIN-TABLE       PERSONS
&SCOPED-DEFINE MAIN-KEY         PERSONS.PIN
&SCOPED-DEFINE MAIN-LOG         string(PERSONS.PIN,"99999999")
&SCOPED-DEFINE MAIN-WHERE       WHERE PERSONS.PIN >= LI_FromPIN AND PERSONS.PIN <= LI_ToPIN
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     
/* SCOPED-DEFINE MAIN-DISPLAY     LC_Address In_Date Status_Date ~
 LC_Nationality LC_Nationality2 LC_Activity LC_Profession LC_First_Title LC_Father_Title LC_Family_Title LC_Short_Title PERSONS.PIN ~
 PERSONS.Arab_Name LC_Status LC_Temporary */
&SCOPED-DEFINE M-DEL-MSG        "PIN: " + string({&MAIN-KEY},">>>>>>>9") SKIP(1) ~
      "Note: All of its Related Records will be Deleted too!" SKIP(1)~
      "Proceed with DELETE"
&SCOPED-DEFINE MKOFF            /* CB_Entity:SENSITIVE = no */
&SCOPED-DEFINE M-NXT-P          PERSONS.Per_Title

/* &SCOPED-DEFINE MANDATORY-LIST   */
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */

&SCOPED-DEFINE NO_ADD_CODE      yes
&SCOPED-DEFINE NO_EDIT_CODE     yes
&SCOPED-DEFINE NO_VIEW_CODE     yes

/* PARAMETERS DEFINITIONS:                                              */

{incl\TM-Init.i}                /* Define/Initialize Template Variables */
{incl\GetProg.i}
/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = ",1".

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

DEF NEW SHARED VAR LL_CanEdit    AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_Holder      AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_Insured     AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_Account     AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_Relation    AS LOG     NO-UNDO.
DEF NEW SHARED VAR L_BlackList   AS LOG     NO-UNDO.


DEF VAR ADR-RECID        AS RECID         NO-UNDO.
Def var LI_FromPIN       LIKE PERSONS.PIN NO-UNDO.
Def var LI_ToPIN         LIKE PERSONS.PIN NO-UNDO.

Def var Lc_GenderPage    as char no-undo.
DEF VAR LC_OldName       AS CHAR NO-UNDO.
DEF VAR LL_EditID        AS LOG  NO-UNDO.
DEF VAR LL_1stTime       AS LOG  NO-UNDO.
DEF VAR LC_OldAction     AS CHAR NO-UNDO.
DEF VAR LL_Save          AS LOG  NO-UNDO.
DEF VAR LL_Cancel        AS LOG  NO-UNDO.
DEF VAR LI_LastPIN       AS INT  NO-UNDO.
DEF VAR LI_FirstPIN      AS INT  NO-UNDO.
DEF VAR LL_Border        AS LOG  NO-UNDO.
DEF VAR LC_Program       AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PERSONS.PIN PERSONS.Gender ~
(PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  IF (PERSONS.Maiden <> "") THEN (" (" + PERSONS.Maiden + ")") ELSE ("")) ~
((if PERSONS.DOB_Day = 0 then "" else string(PERSONS.DOB_Day,"99/"))+ (if PERSONS.DOB_Month = 0 then "" else string(PERSONS.DOB_Month,"99/")) +  string(PERSONS.DOB_Year,"zzzz")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PERSONS ~
      WHERE PERSONS.PIN >= LI_FromPIN ~
 AND PERSONS.PIN <= LI_ToPIN NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PERSONS ~
      WHERE PERSONS.PIN >= LI_FromPIN ~
 AND PERSONS.PIN <= LI_ToPIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PERSONS.ID_Card 
&Scoped-define ENABLED-TABLES PERSONS
&Scoped-define FIRST-ENABLED-TABLE PERSONS
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete BN_Search ~
B_ORDER B_Reports Btn_Done MAIN-BRW BN_Address BN_MoreInfor BN_Relations ~
BN_Accounts BN_Policies BN_Insured BN_FindInsured BN_CCards BN_Collection ~
BN_Unpaid BN_Claims BN_Facess li_GoToPin ll_Address ll_Agent ll_Account ~
ll_Insured ll_Relation ll_Holder LL_BlackList BN_OldData BN_Alarms 
&Scoped-Define DISPLAYED-FIELDS PERSONS.ID_Card 
&Scoped-define DISPLAYED-TABLES PERSONS
&Scoped-define FIRST-DISPLAYED-TABLE PERSONS
&Scoped-Define DISPLAYED-OBJECTS ORDER-FILL li_GoToPin lc_PINType ~
ll_Address ll_Agent ll_Account ll_Insured ll_Relation ll_Holder ~
LL_BlackList LC_StatusDesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 B_HELP ORDER-FILL lc_PINType ll_Address ll_Agent ~
ll_Account ll_Insured ll_Relation ll_Holder LL_BlackList 
&Scoped-define List-3 RECT-15 LC_SpouseProf 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_Accounts 
     LABEL "Accou&nts":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Address 
     LABEL "&Addresses...":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Alarms 
     LABEL "&Black-List":L 
     SIZE 15.6 BY 1 TOOLTIP "Black List Information"
     FONT 4.

DEFINE BUTTON BN_CCards 
     LABEL "Cr&edit Cards":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Claims 
     LABEL "Clai&ms":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Collection 
     LABEL "Collection":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Facess 
     LABEL "&Facultative":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_FindInsured 
     LABEL "&Find Insured...":L 
     SIZE 15.6 BY 1 TOOLTIP "Policies where Insured"
     FONT 4.

DEFINE BUTTON BN_Insured 
     LABEL "&Insured...":L 
     SIZE 15.6 BY 1 TOOLTIP "Policies where Insured"
     FONT 4.

DEFINE BUTTON BN_MoreInfor 
     LABEL "&More Info...":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_OldData 
     LABEL "Legacy Data":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Policies 
     LABEL "&Policies":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Relations 
     LABEL "&Relations":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON BN_Search 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U
     LABEL "Alpha Search":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Unpaid 
     LABEL "&Unpaid":L 
     SIZE 15.6 BY 1
     FONT 4.

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u":U
     IMAGE-DOWN FILE "icons/view_d":U
     IMAGE-INSENSITIVE FILE "icons/view_h":U
     LABEL "View":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_ORDER 
     IMAGE-UP FILE "icons/sort_u":U
     IMAGE-DOWN FILE "icons/sort_d":U
     IMAGE-INSENSITIVE FILE "icons/sort_h":U
     LABEL "Order":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_Double AS CHARACTER FORMAT "X(256)":U 
     LABEL "Double of" 
     VIEW-AS FILL-IN 
     SIZE 81 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE lc_PINType AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 30.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_StatusDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 43 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE li_GoToPin AS INTEGER FORMAT "->>>>>>>9":U INITIAL 0 
     LABEL "&Go to PIN" 
     VIEW-AS FILL-IN 
     SIZE 12.6 BY 1
     FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 3 BY 1
     FGCOLOR 12  NO-UNDO.

DEFINE IMAGE IMG-BlakListed
     FILENAME "icons\lighton":U
     SIZE 7.4 BY 1.76.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 18.6 BY 17.95
     BGCOLOR 7 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.2 BY 1.86
     BGCOLOR 8 .

DEFINE VARIABLE ll_Account AS LOGICAL INITIAL no 
     LABEL "Account(s)":L 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE ll_Address AS LOGICAL INITIAL no 
     LABEL "Address/file":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE ll_Agent AS LOGICAL INITIAL no 
     LABEL "Agent/Broker":L 
     VIEW-AS TOGGLE-BOX
     SIZE 17 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_BlackList AS LOGICAL INITIAL no 
     LABEL "Black List Info":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE ll_Holder AS LOGICAL INITIAL no 
     LABEL "Policy Holder":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.6 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE ll_Insured AS LOGICAL INITIAL no 
     LABEL "Insured":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE ll_Relation AS LOGICAL INITIAL no 
     LABEL "Relations":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE BUTTON BN_First_Main 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Main 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Main 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Main 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_MAIN AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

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

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.6 BY 1.86.

DEFINE BUTTON B_Cancel-More 
     LABEL "Cancel":L 
     SIZE 15.4 BY 1.14.

DEFINE BUTTON B_OK-More 
     LABEL "OK":L 
     SIZE 15.4 BY 1.14.

DEFINE VARIABLE LC_BankRef AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 46.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_FullMore AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 83.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SpouseProf AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 49.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 110 BY .19
     BGCOLOR 15 FGCOLOR 1 .

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 110 BY .19
     BGCOLOR 15 FGCOLOR 1 .

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 110 BY .19
     BGCOLOR 15 FGCOLOR 1 .

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 110 BY .19
     BGCOLOR 15 FGCOLOR 1 .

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
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PERSONS.PIN FORMAT "->>>>>>>9":U COLUMN-FGCOLOR 4 COLUMN-FONT 8
      PERSONS.Gender COLUMN-LABEL "G" FORMAT "X(1)":U COLUMN-FONT 8
      (PERSONS.FirstName +  " "  + PERSONS.Father +  " "  + PERSONS.Family +  IF (PERSONS.Maiden <> "") THEN (" (" + PERSONS.Maiden + ")") ELSE ("")) COLUMN-LABEL "Full Name" FORMAT "x(67)":U
      ((if PERSONS.DOB_Day = 0 then "" else string(PERSONS.DOB_Day,"99/"))+ (if PERSONS.DOB_Month = 0 then "" else string(PERSONS.DOB_Month,"99/")) +  string(PERSONS.DOB_Year,"zzzz")) COLUMN-LABEL "Date of birth" FORMAT "x(11)":U
            COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 97 BY 13.1
         BGCOLOR 15 FGCOLOR 1 FONT 4.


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
         AT COL 30.01 ROW 3.88
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     PERSONS.ID_Card AT ROW 1.62 COL 8.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 43.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 3.62 COL 2.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 3.62 COL 18.4 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 3.62 COL 36
     BN_Prev_Main AT ROW 3.62 COL 41.6
     BN_Next_Main AT ROW 3.62 COL 47.2
     BN_Last_Main AT ROW 3.62 COL 52.8
     B_HELP_MAIN AT ROW 3.62 COL 59.8 HELP
          "Help"
     RECT-1 AT ROW 3.24 COL 2.2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 3.4 ROW 1.52
         SIZE 69 BY 6.14
         FONT 8
         TITLE "Void Frame":L.

DEFINE FRAME MORE-FRAME
     PERSONS.PIN AT ROW 1.1 COL 12.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 12.8 BY 1.05
          FGCOLOR 9 
     LC_FullMore AT ROW 1.1 COL 25.8 COLON-ALIGNED NO-LABEL
     PERDATA.NbrChild AT ROW 2.67 COL 17.2 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PERDATA.AgesList AT ROW 2.67 COL 49 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 35 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PERDATA.MarriedOn AT ROW 3.76 COL 17.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PERDATA.SpouseName AT ROW 3.76 COL 49 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 60.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PERDATA.Prof_Code AT ROW 4.86 COL 49 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_SpouseProf AT ROW 4.86 COL 59.8 COLON-ALIGNED NO-LABEL
     PERDATA.AnnIncome AT ROW 6.43 COL 19.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "<$12000", "1":U,
"$12000 - $25000", "2":U,
">$25000", "3":U
          SIZE 20.6 BY 2.76
          FGCOLOR 1 FONT 4
     PERDATA.BankPIN AT ROW 6.43 COL 49 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_BankRef AT ROW 6.43 COL 62.8 COLON-ALIGNED NO-LABEL
     PERDATA.BankCurrent AT ROW 8.24 COL 51
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .95
          FGCOLOR 1 FONT 4
     PERDATA.BankLoan AT ROW 8.24 COL 73.6
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .95
          FGCOLOR 1 FONT 4
     PERDATA.BankSaving AT ROW 8.24 COL 94.8
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .95
          FGCOLOR 1 FONT 4
     PERDATA.FreqTravel AT ROW 9.71 COL 19.2
          VIEW-AS TOGGLE-BOX
          SIZE 25.4 BY .95
          FGCOLOR 1 FONT 4
     PERDATA.BusTravel AT ROW 9.71 COL 51
          VIEW-AS TOGGLE-BOX
          SIZE 15.6 BY .95
          FGCOLOR 1 FONT 4
     PERDATA.LeisureTravel AT ROW 9.71 COL 73.6
          VIEW-AS TOGGLE-BOX
          SIZE 12.8 BY .95
          FGCOLOR 1 FONT 4
     PERDATA.TravelFreq AT ROW 9.71 COL 104 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          FGCOLOR 1 
     PERDATA.Hobbies AT ROW 10.81 COL 17.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 92.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PERDATA.LastUpdate AT ROW 12.43 COL 71.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     PERDATA.User_No AT ROW 12.43 COL 97.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1.05
          BGCOLOR 8 FGCOLOR 4 
     B_OK-More AT ROW 17.38 COL 42.8 HELP
          "Save and Exit"
     B_Cancel-More AT ROW 17.38 COL 64.2
     RECT-12 AT ROW 2.33 COL 1.6
     RECT-15 AT ROW 12.1 COL 1.6
     RECT-14 AT ROW 9.33 COL 1.6
     RECT-13 AT ROW 6.1 COL 1.6
     "Annual Income:" VIEW-AS TEXT
          SIZE 17.2 BY .71 AT ROW 6.43 COL 2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 118.6 BY 20.48
         FONT 8
         TITLE "Person's Additional Information":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.52 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.52 COL 9.4 HELP
          "Add a New Record"
     B_Edit AT ROW 1.52 COL 15 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.52 COL 20.6 HELP
          "Delete Selected Record"
     BN_Search AT ROW 1.57 COL 26.2 HELP
          "Alpha Search for a Person..."
     B_ORDER AT ROW 1.57 COL 93.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.57 COL 99.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.57 COL 105 HELP
          "Help"
     Btn_Done AT ROW 1.57 COL 111.2 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.81 COL 86.8 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 3.29 COL 2.4 HELP
          "Select Person"
     BN_Address AT ROW 3.52 COL 101.6 HELP
          "Person's Addresses"
     BN_MoreInfor AT ROW 4.57 COL 101.6 HELP
          "View Client Addition Information"
     BN_Relations AT ROW 5.62 COL 101.6 HELP
          "Person's Relations with other entities"
     BN_Accounts AT ROW 6.67 COL 101.6 HELP
          "Person's Accounts"
     BN_Policies AT ROW 7.95 COL 101.6 HELP
          "Person's Insurance Portfolio"
     BN_Insured AT ROW 9 COL 101.6 HELP
          "Person's Insurance Portfolio as Insured"
     BN_FindInsured AT ROW 10.05 COL 101.6 HELP
          "Find where Person is Insured"
     BN_CCards AT ROW 11.29 COL 101.6 HELP
          "Person's Credit Cards"
     BN_Collection AT ROW 12.33 COL 101.6 HELP
          "Set Collectors on PIN Portfolio"
     BN_Unpaid AT ROW 13.38 COL 101.6 HELP
          "Unpaid Premiums"
     BN_Claims AT ROW 14.43 COL 101.6 HELP
          "Person's Claims"
     BN_Facess AT ROW 15.71 COL 101.6 HELP
          "Reinsurance Co. Facultative Cessions"
     li_GoToPin AT ROW 16.52 COL 16.6 COLON-ALIGNED HELP
          "Enter PIN" AUTO-RETURN 
     lc_PINType AT ROW 16.52 COL 29.6 COLON-ALIGNED NO-LABEL
     ll_Address AT ROW 16.52 COL 63.2
     ll_Agent AT ROW 16.52 COL 80.6
     ll_Account AT ROW 17.33 COL 63.2
     ll_Insured AT ROW 17.33 COL 80.6
     ll_Relation AT ROW 18.1 COL 63.2
     ll_Holder AT ROW 18.1 COL 80.6
     LL_BlackList AT ROW 19 COL 80.6
     BN_OldData AT ROW 19 COL 101.6 HELP
          "See Person's Data as Brought from Old System"
     BN_Alarms AT ROW 20.05 COL 101.6 HELP
          "Alarming Information"
     LC_Double AT ROW 20.19 COL 16.6 COLON-ALIGNED
     LC_StatusDesc AT ROW 17.62 COL 16.6 COLON-ALIGNED
     PERSONS.ID_Card AT ROW 19.48 COL 16.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 43 BY .62
          BGCOLOR 15 FGCOLOR 1 FONT 4
     IMG-BlakListed AT ROW 17.52 COL 2.4
     RECT-10 AT ROW 3.29 COL 100
     TOOLBAR-RECT AT ROW 1.24 COL 2.4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 118.6 BY 20.48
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
         TITLE              = "Persons File"
         COLUMN             = 24.4
         ROW                = 8.33
         HEIGHT             = 20.48
         WIDTH              = 118.6
         MAX-HEIGHT         = 20.95
         MAX-WIDTH          = 118.6
         VIRTUAL-HEIGHT     = 20.95
         VIRTUAL-WIDTH      = 118.6
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW ORDER-FILL MAIN-FRAME */
/* SETTINGS FOR BUTTON B_HELP IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PERSONS-MAIN".

/* SETTINGS FOR IMAGE IMG-BlakListed IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       IMG-BlakListed:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Double IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Double:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN lc_PINType IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_StatusDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX ll_Account IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX ll_Address IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX ll_Agent IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_BlackList IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX ll_Holder IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX ll_Insured IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX ll_Relation IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR BUTTON B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "PERSONS-FORM".

/* SETTINGS FOR FRAME MORE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MORE-FRAME:HIDDEN           = TRUE
       FRAME MORE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN LC_BankRef IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FullMore IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SpouseProf IN FRAME MORE-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-13 IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME MORE-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PERSONS"
     _Options          = "NO-LOCK"
     _Where[1]         = "PERSONS.PIN >= LI_FromPIN
 AND PERSONS.PIN <= LI_ToPIN"
     _FldNameList[1]   > ims.PERSONS.PIN
"PERSONS.PIN" ? "->>>>>>>9" "integer" ? 4 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PERSONS.Gender
"PERSONS.Gender" "G" ? "character" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(PERSONS.FirstName +  "" ""  + PERSONS.Father +  "" ""  + PERSONS.Family +  IF (PERSONS.Maiden <> """") THEN ("" ("" + PERSONS.Maiden + "")"") ELSE (""""))" "Full Name" "x(67)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"((if PERSONS.DOB_Day = 0 then """" else string(PERSONS.DOB_Day,""99/""))+ (if PERSONS.DOB_Month = 0 then """" else string(PERSONS.DOB_Month,""99/"")) +  string(PERSONS.DOB_Year,""zzzz""))" "Date of birth" "x(11)" ? ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MORE-FRAME
/* Query rebuild information for FRAME MORE-FRAME
     _Options          = "NO-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MORE-FRAME */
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


&Scoped-define SELF-NAME MORE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MORE-FRAME MAIN-WIN
ON END-ERROR OF FRAME MORE-FRAME /* Person's Additional Information */
DO:
   APPLY "CHOOSE" TO B_OK-More.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Accounts MAIN-WIN
ON CHOOSE OF BN_Accounts IN FRAME MAIN-FRAME /* Accounts */
DO:
  RUN Hide_Frames.
  RUN acc\gl\accounts.w (MAIN-REC, MAIN-WIN).
  RUN Show_MAIN_FRAME.
  CURRENT-WINDOW:TITLE = "Persons File".
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Address MAIN-WIN
ON CHOOSE OF BN_Address IN FRAME MAIN-FRAME /* Addresses... */
DO:
  RUN Hide_Frames.
  RUN root\address.w (MAIN-REC, MAIN-WIN, no).
  RUN Show_MAIN_FRAME.
  CURRENT-WINDOW:TITLE = "Persons File".
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Alarms
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Alarms MAIN-WIN
ON CHOOSE OF BN_Alarms IN FRAME MAIN-FRAME /* Black-List */
DO:
  RUN Hide_Frames.
  RUN root\BlackList.w (MAIN-REC, MAIN-WIN).
  RUN Show_MAIN_FRAME.
  CURRENT-WINDOW:TITLE = "Persons File".
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_CCards
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_CCards MAIN-WIN
ON CHOOSE OF BN_CCards IN FRAME MAIN-FRAME /* Credit Cards */
DO:
  IF GC_CoDir <> "SNA" THEN RETURN NO-APPLY.
  RUN Hide_Frames.
  RUN acc\CrCards.w (MAIN-REC, MAIN-WIN).
  RUN Show_MAIN_FRAME.
  CURRENT-WINDOW:TITLE = "Persons File".
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Claims
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Claims MAIN-WIN
ON CHOOSE OF BN_Claims IN FRAME MAIN-FRAME /* Claims */
DO:
   RUN insur\claims\PINClaim.w (PERSONS.PIN).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          CURRENT-WINDOW:TITLE = "Persons File".
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Collection
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Collection MAIN-WIN
ON CHOOSE OF BN_Collection IN FRAME MAIN-FRAME /* Collection */
DO:
  RUN SetCollectors.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Facess
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Facess MAIN-WIN
ON CHOOSE OF BN_Facess IN FRAME MAIN-FRAME /* Facultative */
DO:
  IF CAN-FIND (FIRST FACESS WHERE FACESS.PIN = PERSONS.PIN) THEN DO:
     RUN insur\Facess.w (PERSONS.PIN, MAIN-WIN).
     ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
            CURRENT-WINDOW:TITLE = "Persons File".
  END.
  ELSE DO:
     MESSAGE "No Facultative Cession exists for Selected R/I Carrier" SKIP(1)
        VIEW-AS ALERT-BOX INFORMATION.
  END.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_FindInsured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_FindInsured MAIN-WIN
ON CHOOSE OF BN_FindInsured IN FRAME MAIN-FRAME /* Find Insured... */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
         MAIN-WIN:VISIBLE = no
         LC_RETURN = "".
  RUN help\Insureds.w(False, "", INPUT-OUTPUT LC_RETURN).
  ASSIGN MAIN-WIN:VISIBLE = yes
         FRAME MAIN-FRAME:SENSITIVE = yes
         CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  IF LC_RETURN <> "" THEN DO:
     Assign LI_GoToPIN = INTEGER(ENTRY(1,LC_RETURN))
            LI_FromPIN = LI_GoToPIN
            /* LI_FromPIN = IF LI_FromPIN < 0 THEN 0 ELSE LI_FromPIN */
            LI_ToPIN   = LI_FromPIN + 2000.
     OPEN QUERY MAIN-BRW FOR EACH PERSONS
                WHERE PERSONS.PIN >= LI_FromPIN AND PERSONS.PIN <= LI_ToPIN
                NO-LOCK.
     FIND PERSONS WHERE PERSONS.PIN = LI_GoToPIN NO-LOCK NO-ERROR.
     ASSIGN MAIN-REC = RECID(PERSONS).
     REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
     RUN GetLastPIN.
     APPLY "ENTRY" TO MAIN-BRW.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Insured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Insured MAIN-WIN
ON CHOOSE OF BN_Insured IN FRAME MAIN-FRAME /* Insured... */
DO:
  ASSIGN MAIN-WIN:VISIBLE = no.
  RUN insur\Insureds.w (PERSONS.PIN, MAIN-WIN).
  ASSIGN MAIN-WIN:VISIBLE = yes
         CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         CURRENT-WINDOW:TITLE = "Persons File".
  APPLY "ENTRY" TO MAIN-BRW.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_MoreInfor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_MoreInfor MAIN-WIN
ON CHOOSE OF BN_MoreInfor IN FRAME MAIN-FRAME /* More Info... */
DO:
   ASSIGN LC_OldAction = LC_Action.
   RUN View-MoreInfo.
   LC_Action = LC_OldAction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_OldData
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_OldData MAIN-WIN
ON CHOOSE OF BN_OldData IN FRAME MAIN-FRAME /* Legacy Data */
DO:
  IF CAN-FIND (FIRST UNUSED WHERE UNUSED.PIN = PERSONS.PIN) THEN DO:
     RUN root\Unused.w (MAIN-REC).
     ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  END.
  ELSE DO:
     MESSAGE "No Data Record was Found in Old System!"
        VIEW-AS ALERT-BOX INFORMATION.
  END.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Policies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Policies MAIN-WIN
ON CHOOSE OF BN_Policies IN FRAME MAIN-FRAME /* Policies */
DO:
  ASSIGN MAIN-WIN:VISIBLE = no
         LC_Work = "H," + TRIM(STRING(PERSONS.PIN,">>>>>>>>9")).
  RUN insur\PolCom.w (LC_Work).
  ASSIGN MAIN-WIN:VISIBLE = yes
         CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         CURRENT-WINDOW:TITLE = "Persons File".
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Relations
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Relations MAIN-WIN
ON CHOOSE OF BN_Relations IN FRAME MAIN-FRAME /* Relations */
DO:
  DEF VAR LI_SEEKPIN LIKE PERSONS.PIN NO-UNDO.
  RUN Hide_Frames.
  RUN root\relation.w (MAIN-REC, MAIN-WIN, OUTPUT LI_SEEKPIN).
  RUN Show_MAIN_FRAME.
  CURRENT-WINDOW:TITLE = "Persons File".
  IF LI_SEEKPIN > 0 THEN DO:
     ASSIGN LI_GoToPIN = LI_SEEKPIN
            LI_FromPIN = LI_GoToPIN
            LI_ToPIN   = LI_FromPIN + 2000.
     OPEN QUERY MAIN-BRW FOR EACH PERSONS
                WHERE PERSONS.PIN >= LI_FromPIN AND PERSONS.PIN <= LI_ToPIN
                NO-LOCK.
     FIND PERSONS WHERE PERSONS.PIN = LI_GoToPIN NO-LOCK NO-ERROR.
     ASSIGN MAIN-REC = RECID(PERSONS).
     REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
     RUN GetLastPIN.
  END.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Search MAIN-WIN
ON CHOOSE OF BN_Search IN FRAME MAIN-FRAME /* Alpha Search */
DO:
  DEF VAR LC_RETURN AS CHAR          NO-UNDO.
                   
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
         LC_RETURN = "".
  RUN help\Persons.w(False, "", INPUT-OUTPUT LC_RETURN).
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
  IF LC_RETURN <> "" THEN DO:
     Assign LI_GoToPIN = INTEGER(ENTRY(1,LC_RETURN))
            LI_FromPIN = LI_GoToPIN
            /* LI_FromPIN = IF LI_FromPIN < 0 THEN 0 ELSE LI_FromPIN */
            LI_ToPIN   = LI_FromPIN + 2000.
     OPEN QUERY MAIN-BRW FOR EACH PERSONS
                WHERE PERSONS.PIN >= LI_FromPIN AND PERSONS.PIN <= LI_ToPIN
                NO-LOCK.
     FIND PERSONS WHERE PERSONS.PIN = LI_GoToPIN NO-LOCK NO-ERROR.
     ASSIGN MAIN-REC = RECID(PERSONS).
     REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
     RUN GetLastPIN.
     APPLY "ENTRY" TO MAIN-BRW.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BN_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Unpaid MAIN-WIN
ON CHOOSE OF BN_Unpaid IN FRAME MAIN-FRAME /* Unpaid */
DO:
  IF CAN-FIND (FIRST UNPAID WHERE UNPAID.PIN = PERSONS.PIN) THEN DO:
     RUN insur\UnpPIN.w (PERSONS.PIN, MAIN-WIN).
     ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
            CURRENT-WINDOW:TITLE = "Persons File".
  END.
  ELSE DO:
     MESSAGE "No Unpaid Record was Found for Selected Entity"
        VIEW-AS ALERT-BOX INFORMATION.
  END.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   DEF VAR LI_NewPIN AS INT     NO-UNDO.
   DEF VAR LR_RECID  AS RECID   NO-UNDO.

   ASSIGN LC_Action  = "Add"
          LL_Cancel  = no
          LR_RECID   = MAIN-REC
          L_Holder   = no
          L_Insured  = no
          L_Account  = no
          L_Relation = no.
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
      RUN root\AddPers.p (MAIN-WIN, OUTPUT LI_NewPIN).
      IF RETURN-VALUE = "ERROR" THEN DO:
         ASSIGN MAIN-REC  = LR_RECID
                LI_NewPIN = 0.
         UNDO, LEAVE.
      END.
      FIND PERSONS WHERE PERSONS.PIN = LI_NewPIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         MESSAGE "New Entity's Record (PIN: " + Trim(String(LI_NewPIN, "->>>>>>>9")) + 
                      " could not be Found!" SKIP
                 "Please, Inform System Administrator."
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LI_NewPIN = 0.
         UNDO, LEAVE.  
      END.
      ASSIGN MAIN-REC   = RECID(PERSONS)
             LI_GoToPIN = PERSONS.PIN
             LI_FromPIN = LI_GoToPIN - 1000
             LI_FromPIN = IF LI_FromPIN < 0 THEN 0 ELSE LI_FromPIN
             LI_ToPIN   = LI_FromPIN + 2000.
   END.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   IF LI_NewPIN > 0 THEN DO:
      RUN Open_Query.
   END.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DELETE_BUTTON.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   ASSIGN LC_Action = "Edit"
          LL_Cancel = no.
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
      FIND PERSONS WHERE RECID(PERSONS) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         MESSAGE "Record currently Locked by Another User" SKIP
                 "Please, Retry sometimes Later"
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO, LEAVE.  
      END.
      RUN VALUE(LC_Program) (BUFFER PERSONS, LC_Action, MAIN-WIN,
                             OUTPUT LL_Cancel).
      IF LL_Cancel THEN UNDO, LEAVE.
   END.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          LL_WORK = MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define FRAME-NAME ORDER-FRAME
&Scoped-define SELF-NAME B_Help_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help_ORDER MAIN-WIN
ON CHOOSE OF B_Help_ORDER IN FRAME ORDER-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK_ORDER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_ORDER MAIN-WIN
ON CHOOSE OF B_OK_ORDER IN FRAME ORDER-FRAME /* OK */
DO:
  {incl\TM-OKORD.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   ASSIGN LC_Action = "View".
   RUN VALUE(LC_Program) (BUFFER PERSONS, LC_Action, MAIN-WIN,
                          OUTPUT LL_Cancel).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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


&Scoped-define SELF-NAME li_GoToPin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL li_GoToPin MAIN-WIN
ON RETURN OF li_GoToPin IN FRAME MAIN-FRAME /* Go to PIN */
DO:
   DEF VAR li_PIN LIKE PERSONS.PIN.
   Assign li_PIN = PERSONS.PIN.
   IF INTEGER(Li_GoToPin:SCREEN-VALUE) > 11 THEN
   DO:
     Assign LI_GoToPIN.
     FIND FIRST PERSONS WHERE PERSONS.PIN >= LI_GoToPIN NO-LOCK NO-ERROR.
     IF AVAILABLE PERSONS THEN
        DO:
           ASSIGN LI_GoToPIN  = PERSONS.PIN
                  LI_FromPIN  = PERSONS.PIN
                  LI_ToPIN    = LI_FromPIN + 2000.
           OPEN QUERY MAIN-BRW FOR EACH PERSONS
                   WHERE PERSONS.PIN >= LI_FromPIN AND PERSONS.PIN <= LI_ToPIN
                   NO-LOCK.
           FIND PERSONS WHERE PERSONS.PIN = LI_GoToPIN NO-LOCK NO-ERROR.
           ASSIGN MAIN-REC = RECID(PERSONS).
           REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
           RUN GetLastPIN.
        END.
     ELSE
        DO:
           RUN AppMsg IN DQ-LIB1 ("GN0111", "E", OUTPUT LC_WORK).
           FIND PERSONS WHERE RECID(PERSONS) = MAIN-REC NO-LOCK NO-ERROR.
           REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
        END.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL li_GoToPin MAIN-WIN
ON TAB OF li_GoToPin IN FRAME MAIN-FRAME /* Go to PIN */
DO:
  APPLY "RETURN" TO li_GoToPin.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ll_Account
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ll_Account MAIN-WIN
ON VALUE-CHANGED OF ll_Account IN FRAME MAIN-FRAME /* Account(s) */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ll_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ll_Address MAIN-WIN
ON VALUE-CHANGED OF ll_Address IN FRAME MAIN-FRAME /* Address/file */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ll_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ll_Agent MAIN-WIN
ON VALUE-CHANGED OF ll_Agent IN FRAME MAIN-FRAME /* Agent/Broker */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_BlackList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_BlackList MAIN-WIN
ON VALUE-CHANGED OF LL_BlackList IN FRAME MAIN-FRAME /* Black List Info */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ll_Holder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ll_Holder MAIN-WIN
ON VALUE-CHANGED OF ll_Holder IN FRAME MAIN-FRAME /* Policy Holder */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ll_Insured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ll_Insured MAIN-WIN
ON VALUE-CHANGED OF ll_Insured IN FRAME MAIN-FRAME /* Insured */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ll_Relation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ll_Relation MAIN-WIN
ON VALUE-CHANGED OF ll_Relation IN FRAME MAIN-FRAME /* Relations */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CURSOR-DOWN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF PERSONS.PIN = LI_LastPIN THEN DO:
      APPLY "PAGE-DOWN" TO SELF.
      IF NOT LL_Border THEN APPLY "HOME" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CURSOR-UP OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF PERSONS.PIN = LI_FromPIN THEN DO:
      APPLY "PAGE-UP" TO SELF.
      IF NOT LL_Border THEN APPLY "END" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     RUN DELETE_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNEnt.i}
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
ON PAGE-DOWN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PERSONS THEN DO:
      LL_Border = no.
      IF PERSONS.PIN = LI_LastPIN THEN DO:
         FIND FIRST PERSONS WHERE PERSONS.PIN > LI_LastPIN NO-LOCK NO-ERROR.
         IF AVAILABLE PERSONS THEN DO:  
            ASSIGN LI_GoToPIN = PERSONS.PIN
                   LI_FromPIN = LI_GoToPIN
                   LI_FromPIN = IF LI_FromPIN < 0 THEN 0 ELSE LI_FromPIN
                   LI_ToPIN   = LI_FromPIN + 2000.
            OPEN QUERY MAIN-BRW FOR EACH PERSONS
                    WHERE PERSONS.PIN >= LI_FromPIN AND PERSONS.PIN <= LI_ToPIN
                    NO-LOCK.
            APPLY "HOME" TO MAIN-BRW. /*
            GET FIRST MAIN-BRW NO-LOCK NO-ERROR.
            IF AVAILABLE PERSONS THEN DO:
            FIND PERSONS WHERE PERSONS.PIN = LI_GoToPIN NO-LOCK NO-ERROR.
            ASSIGN MAIN-REC = RECID(PERSONS).
            REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.*/
            RUN GetLastPIN.
         END.
         ELSE DO:
            MESSAGE "No More Persons!"
               VIEW-AS ALERT-BOX INFORMATION. 
            LL_Border = yes.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON PAGE-UP OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PERSONS THEN DO:
      IF PERSONS.PIN = LI_FirstPIN THEN DO:
         MESSAGE "You're at the First Person on file!"
            VIEW-AS ALERT-BOX INFORMATION. 
         LL_Border = yes.
      END.
      ELSE DO:
         LL_Border = no.
         IF PERSONS.PIN = LI_FromPIN THEN DO:
            FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.PIN < PERSONS.PIN NO-LOCK NO-ERROR.
            ASSIGN MAIN-REC   = RECID(MAIN-BUFFER)
                   LI_ToPIN   = MAIN-BUFFER.PIN
                   LI_LastPIN = LI_ToPIN
                   LI_FromPIN = LI_ToPIN - 2000.
            IF LI_FromPIN <= 0 THEN DO:
               ASSIGN LI_FromPIN = LI_FirstPIN
                      LI_ToPIN   = LI_FromPIN + 2000.
               RUN GetLastPIN.
            END.
            ELSE DO:
               FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.PIN >= LI_FromPIN NO-LOCK NO-ERROR.
               ASSIGN LI_FromPIN = MAIN-BUFFER.PIN.
            END.
            OPEN QUERY MAIN-BRW FOR EACH PERSONS
                    WHERE PERSONS.PIN >= LI_FromPIN AND PERSONS.PIN <= LI_ToPIN
                    NO-LOCK.
            APPLY "END" TO MAIN-BRW.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   Def var lc_Code as char no-undo.

   {incl\TM-MNVCh.i}
   IF NOT AVAILABLE PERSONS THEN RETURN NO-APPLY.
   
   ASSIGN LL_1stTime = yes
          ADR-RECID = MAIN-REC
          B_Open:SENSITIVE       = (ENTRY(1,B_Open:PRIVATE-DATA) = "1")
          B_Edit:SENSITIVE       = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1")
          B_Delete:SENSITIVE     = (ENTRY(1,B_Delete:PRIVATE-DATA) = "1")
          BN_Accounts:SENSITIVE  = (ENTRY(1,BN_Accounts:PRIVATE-DATA) = "1")
          BN_Address:SENSITIVE   = (ENTRY(1,BN_Address:PRIVATE-DATA) = "1")
          BN_Alarms:SENSITIVE    = (ENTRY(1,BN_Alarms:PRIVATE-DATA) = "1")
          BN_CCards:SENSITIVE    = (ENTRY(1,BN_CCards:PRIVATE-DATA) = "1")
          BN_Claims:SENSITIVE    = (ENTRY(1,BN_Claims:PRIVATE-DATA) = "1")
          BN_Policies:SENSITIVE  = (ENTRY(1,BN_Policies:PRIVATE-DATA) = "1")
          BN_Insured:SENSITIVE  = (ENTRY(1,BN_Insured:PRIVATE-DATA) = "1")
          BN_Unpaid:SENSITIVE    = (ENTRY(1,BN_Unpaid:PRIVATE-DATA) = "1")
          BN_Collection:SENSITIVE = (ENTRY(1,BN_Collection:PRIVATE-DATA) = "1")
          BN_Relations:SENSITIVE = (ENTRY(1,BN_Relations:PRIVATE-DATA) = "1").

   IF (GC_CoDir = "AROPE") THEN
      ASSIGN BN_OldData:VISIBLE = yes
             BN_OldData:SENSITIVE = (PERSONS.ID_Card <> ""). 
   ELSE
      ASSIGN BN_OldData:VISIBLE = no.

   Run lib\GetFull.p("Entity Type", PERSONS.Gender, GC_APPLANG, no, 
                     OUTPUT lc_Code). 

   Assign li_GoToPin:SCREEN-VALUE  = String(PERSONS.PIN, ">>>>>>>9")
          BN_Facess:SENSITIVE      = (PERSONS.Gender = "I")
          lc_PINType:SCREEN-VALUE  = lc_Code
          ll_Account = CAN-FIND(FIRST ACCOUNTS WHERE ACCOUNTS.PIN = PERSONS.PIN)
          ll_Relation = CAN-FIND(FIRST RELATIONS WHERE RELATIONS.PIN = PERSONS.PIN)
          ll_Holder = CAN-FIND(FIRST POLCOM WHERE POLCOM.PIN = PERSONS.PIN)
          ll_Insured = CAN-FIND(FIRST INSURED WHERE INSURED.PIN = PERSONS.PIN)
          ll_Address = CAN-FIND(FIRST ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN)
          ll_Agent = CAN-FIND(FIRST AGENTS WHERE AGENTS.PIN = PERSONS.PIN)
          l_Holder   = ll_Holder
          l_Insured  = ll_Insured
          l_Account  = ll_Account
          l_Relation = ll_Relation
          BN_MoreInfor:SENSITIVE = (INDEX("MF",PERSONS.GENDER) > 0)
          LC_FullMore = {incl\FullName.i}
          LC_StatusDesc = ENTRY(Integer(PERSONS.Status_Code) + 1,
                                "Normal,,,,,,,Double,Black-Listed,Deceased")
          LL_BlackList = (PERSONS.Status_Code = "8") OR CAN-FIND(FIRST BLACKLST WHERE BLACKLST.PIN = PERSONS.PIN)
          L_BlackList  = LL_BlackList.
          IF INDEX("MF",PERSONS.Gender) = 0 THEN PERSONS.ID_Card:LABEL = "Register".
          ELSE
             PERSONS.ID_Card:LABEL = ENTRY(MINIMUM(INTEGER(PERSONS.ID_Type) + 1,5), "ID#,Citizenship,Wrk.Permit,Passport,Other ID#").
          DISPLAY LL_Account  LL_Relation  LL_Holder LL_Insured LL_Address
                  LL_Agent LC_StatusDesc LL_BlackList
             WITH FRAME MAIN-FRAME.
   IMG-BlakListed:VISIBLE = LL_BlackList.
   IF PERSONS.Status_Code = "7" THEN DO:
      IF NOT GL_Develop THEN
         DISABLE BN_Accounts BN_Address BN_Alarms BN_CCards BN_Claims BN_Facess 
                 BN_MoreInfor BN_OldData BN_Policies BN_Unpaid B_Delete B_Edit
            WITH FRAME MAIN-FRAME.
      FIND FIRST RELATIONS WHERE RELATIONS.PIN = PERSONS.PIN
                             AND RELATIONS.Relation = "D" NO-LOCK NO-ERROR.
      IF AVAILABLE RELATIONS THEN DO:
         RUN lib\GetPName.p (RELATIONS.To_PIN, no, OUTPUT LC_Double).
         ASSIGN LC_Double = "(" + TRIM(STRING(RELATIONS.To_PIN,">>>>>>>>9")) + ") " +
                            LC_Double.
         DISPLAY LC_Double WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN LC_Double:VISIBLE = no.
   END.
   CASE PERSONS.Status_Code:
        WHEN "7" THEN ASSIGN LC_StatusDesc:BGCOLOR = 3
                             LC_StatusDesc:FGCOLOR = 14.
        WHEN "8" THEN ASSIGN LC_StatusDesc:BGCOLOR = 12
                             LC_StatusDesc:FGCOLOR = 15.
        WHEN "9" THEN ASSIGN LC_StatusDesc:BGCOLOR = 12
                             LC_StatusDesc:FGCOLOR = 15.
        OTHERWISE     ASSIGN LC_StatusDesc:BGCOLOR = 7
                             LC_StatusDesc:FGCOLOR = 14.
   END CASE.

   IF NOT GL_Develop AND (PERSONS.PIN < 12 OR 
         PERSONS.PIN = GI_CoPIN) THEN DO:
         DISABLE BN_Accounts BN_Address BN_Alarms BN_CCards BN_Claims BN_Facess 
               BN_MoreInfor BN_OldData BN_Policies BN_Unpaid B_Delete B_Edit
               BN_Relations BN_Collection
         WITH FRAME MAIN-FRAME.
         IF PERSONS.PIN < 12  THEN 
            DISABLE B_Open WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MORE-FRAME
&Scoped-define SELF-NAME PERDATA.Prof_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERDATA.Prof_Code MAIN-WIN
ON HELP OF PERDATA.Prof_Code IN FRAME MORE-FRAME /* Prof. Code */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_SpouseProf
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl/fldhelp.i "help\Profess.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN LC_Program = GetProgram("root\PersonDE.w", GL_Develop).
FIND FIRST PERSONS WHERE PERSONS.PIN > 11 NO-LOCK NO-ERROR.
IF AVAILABLE PERSONS 
   THEN Assign LI_FromPIN = PERSONS.PIN.
   ELSE Assign LI_FromPIN = 20.
ASSIGN LI_ToPIN    = LI_FromPIN + 2000
       LI_FirstPIN = LI_FromPIN.
RUN GetLastPIN.

RUN lib\CanDoIt.p ("Persons", "EDIT_NAME", OUTPUT LL_CanEdit).

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{root\Persons.msc}                  /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY ORDER-FILL li_GoToPin lc_PINType ll_Address ll_Agent ll_Account 
          ll_Insured ll_Relation ll_Holder LL_BlackList LC_StatusDesc 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.ID_Card 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete BN_Search B_ORDER B_Reports Btn_Done 
         MAIN-BRW BN_Address BN_MoreInfor BN_Relations BN_Accounts BN_Policies 
         BN_Insured BN_FindInsured BN_CCards BN_Collection BN_Unpaid BN_Claims 
         BN_Facess li_GoToPin ll_Address ll_Agent ll_Account ll_Insured 
         ll_Relation ll_Holder LL_BlackList BN_OldData BN_Alarms 
         PERSONS.ID_Card 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_FullMore LC_SpouseProf LC_BankRef 
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PERDATA THEN 
    DISPLAY PERDATA.NbrChild PERDATA.AgesList PERDATA.MarriedOn PERDATA.SpouseName 
          PERDATA.Prof_Code PERDATA.AnnIncome PERDATA.BankPIN 
          PERDATA.BankCurrent PERDATA.BankLoan PERDATA.BankSaving 
          PERDATA.FreqTravel PERDATA.BusTravel PERDATA.LeisureTravel 
          PERDATA.TravelFreq PERDATA.Hobbies PERDATA.LastUpdate PERDATA.User_No 
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.PIN 
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PERSONS.PIN PERDATA.NbrChild PERDATA.AgesList PERDATA.MarriedOn 
         PERDATA.SpouseName PERDATA.Prof_Code PERDATA.AnnIncome PERDATA.BankPIN 
         PERDATA.BankCurrent PERDATA.BankLoan PERDATA.BankSaving 
         PERDATA.FreqTravel PERDATA.BusTravel PERDATA.LeisureTravel 
         PERDATA.TravelFreq PERDATA.Hobbies PERDATA.LastUpdate PERDATA.User_No 
         B_OK-More B_Cancel-More 
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MORE-FRAME}
  FRAME MORE-FRAME:SENSITIVE = NO.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.ID_Card 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PERSONS.ID_Card B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main 
         BN_Next_Main BN_Last_Main RECT-1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER RECT-3 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetLastPIN MAIN-WIN 
PROCEDURE GetLastPIN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.PIN <= LI_ToPIN NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER THEN
     LI_LastPIN = MAIN-BUFFER.PIN.
  ELSE
     LI_LastPIN = ?.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
/* -----------------------------------------------------------
  Purpose:    Open Query and Set Index using the BY clause
  Parameters:  <none>
  Notes:      IF No B_ORDER Button is needed adjust this code.
-------------------------------------------------------------*/

 &SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &SCOPED-DEFINE CHILD-OTHER-INDEXES   incl\void.i
&ENDIF

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
&IF DEFINED(CHILD-TABLE) > 0 &THEN
 &UNDEFINE CHILD-OTHER-INDEXES
&ENDIF

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCollectors MAIN-WIN 
PROCEDURE SetCollectors :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  IF GC_CoDir <> "SNA" THEN RETURN "".
  ASSIGN LI_GoToPIN
         MAIN-WIN:VISIBLE = no.
  /*  RUN Hide_Frames. */
  RUN lib\SetUVar.p ("VAR", "PIN", TRIM(STRING(li_GoToPin))).
  RUN acc\cards\ColChange.w.
  RUN lib\DelUVar.p ("VAR", "PIN").
  /*  RUN Show_MAIN_FRAME. */
  ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
         CURRENT-WINDOW:TITLE = "Persons File".
  APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Update_Buttons MAIN-WIN 
PROCEDURE Update_Buttons :
/* -------------------------------------------------------------------------------
     PurPose: Update Buttons Sensitivity Depending on NUM-ITERATIONS
              of MAIN-BRW or CHILD-BRW based on lc_Focus and EACH
              BUTTON's PRIVATE-DATA which holds the Security Vector.
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE View-MoreInfo MAIN-WIN 
PROCEDURE View-MoreInfo :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
       Notes:       
-------------------------------------------------------------*/
DEF VAR LL_FromMain AS LOG         NO-UNDO.

FIND PERDATA WHERE PERDATA.PIN = PERSONS.PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERDATA THEN DO:
   MESSAGE "No More Information is Available"
      VIEW-AS ALERT-BOX INFORMATION
        IN WINDOW MAIN-WIN.
   RETURN "".
END.

ASSIGN LL_FromMain = FRAME MAIN-FRAME:VISIBLE.

HIDE FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
HIDE FRAME MAIN-FRAME        IN WINDOW MAIN-WIN.
DISABLE {&LIST-3} WITH FRAME MORE-FRAME.
VIEW FRAME MORE-FRAME        IN WINDOW MAIN-WIN.

   HIDE B_Cancel-More IN FRAME MORE-FRAME.
   IF PERDATA.Prof_Code > 0 THEN DO:
      RUN lib\GetProf.p (PERDATA.Prof_Code, no, OUTPUT LC_SpouseProf).
      LC_SpouseProf = ENTRY(1,LC_SpouseProf).
   END.
   ELSE LC_SpouseProf = (IF PERDATA.SpouseName = "" THEN "" ELSE "Unknown").
   IF PERDATA.BankPIN > 0 THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN = PERDATA.BankPIN NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER
         THEN LC_BankRef = MAIN-BUFFER.Maiden.
         ELSE LC_BankRef = "*** Error ***".
   END.
   ELSE LC_BankRef = "". 
   
   DISPLAY PERSONS.PIN
           LC_FullMore
           LC_BankRef  
           LC_SpouseProf
           {&LIST-3}
           PERDATA.LastUpdate 
           PERDATA.User_No
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.

   ASSIGN LL_Save = no.

   ENABLE B_OK-More
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.

   LC_Action = "Browse".
   APPLY "ENTRY" TO FRAME MORE-FRAME.
   WAIT-FOR "CHOOSE" OF B_OK-More IN FRAME MORE-FRAME.
   HIDE FRAME MORE-FRAME IN WINDOW MAIN-WIN.
   IF LL_FromMain THEN DO:
      VIEW FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
      APPLY "ENTRY" TO MAIN-BRW IN FRAME MAIN-FRAME.
   END.
   ELSE
      VIEW FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

