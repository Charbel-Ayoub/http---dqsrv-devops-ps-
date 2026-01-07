&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  insur\agents.w
      PURPOSE:  Agents Table
   PARAMETERS:  Input        <none>
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           AGENTS

&SCOPED-DEFINE MAIN-TABLE       AGENTS
&SCOPED-DEFINE MAIN-KEY         AGENTS.Agt_Code
&SCOPED-DEFINE MAIN-LOG         AGENTS.Agt_Code
/* &SCOPED-DEFINE MAIN-WHERE       WHERE AGENTS.Agt_Code BEGINS LC_Start NO-LOCK, EACH PERSONS OF AGENTS */
&SCOPED-DEFINE MAIN-WHERE       NO-LOCK, EACH PERSONS OF AGENTS 
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-BY-2        
&SCOPED-DEFINE MAIN-BY-3        
&SCOPED-DEFINE MAIN-ADD-ONE     True
&SCOPED-DEFINE MAIN-DISPLAY     LC_Name LC_Recruit LC_Type LC_Region AGENTS.Last_Modified AGENTS.User_No LC_MrkLst LC_BordAgent Bank_Name CB_Status
&SCOPED-DEFINE BUTTONS-2        
&SCOPED-DEFINE MKL              {&MAIN-KEY} AGENTS.PIN AGENTS.In_Date
&SCOPED-DEFINE M-DEL-MSG        "Agent: " + {&MAIN-KEY} SKIP(1) ~
       "All of its Related Records will be Deleted too. Proceed with DELETE"
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no AGENTS.PIN:SENSITIVE = no AGENTS.In_Date:SENSITIVE = no
&SCOPED-DEFINE M-NXT-P          AGENTS.PIN
&SCOPED-DEFINE M-DESC           AGENTS.Agt_Code

/* DQ-CHANGE -  DELETE THE NEXT LINE IF YOUR PROGRAM MAINTAINS ONE TABLE ONLY */

&SCOPED-DEFINE CHILD-TABLE       AGTPYR

&IF DEFINED(CHILD-TABLE) &THEN
    &SCOPED-DEFINE SUB-MODULE       AGTPYR
    &SCOPED-DEFINE CHILD-RELKEY     AGTPYR.Agt_Code
    &SCOPED-DEFINE CHILD-KEY        AGTPYR.Pyr_ID
    &SCOPED-DEFINE CHILD-KEY1       AGTPYR.Level
    &SCOPED-DEFINE CHILD-LOG        AGTPYR.Agt_Code + "-" + AGTPYR.Pyr_ID + "-" + AGTPYR.Level
    &SCOPED-DEFINE CHILD-WHERE      WHERE AGTPYR.Agt_Code = AGENTS.Agt_Code
    &SCOPED-DEFINE CHILD-BY-1       
    &SCOPED-DEFINE CHILD-BY-2       
    &SCOPED-DEFINE CHILD-ADD-ONE    True
    &SCOPED-DEFINE CHILD-DISPLAY    LC_FullName AGTPYR.UH_Code AGTPYR.CN_Code AGTPYR.SL_Code ~
       LC_UnitHead LC_Consultant LC_Salesman AGTPYR.Is_Active
    &SCOPED-DEFINE CKL              {&CHILD-KEY} {&CHILD-KEY1} AGTPYR.Effective
    &SCOPED-DEFINE ACK              AGTPYR.Agt_Code = AGENTS.Agt_Code
    &SCOPED-DEFINE C-DEL-MSG        "Agent: " + {&MAIN-KEY}  SKIP(1)~
                     "Pyramid: " + {&CHILD-KEY} + "-" + {&CHILD-KEY1} SKIP(1)~
                               "Proceed with DELETE"
    &SCOPED-DEFINE CASCADE-DEL      True
    &SCOPED-DEFINE CKOFF           {&CHILD-KEY}:SENSITIVE = no ~
       {&CHILD-KEY1}:SENSITIVE = no AGTPYR.Effective:SENSITIVE = no
    &SCOPED-DEFINE C-NXT-P         B_OK_CHILD
&ENDIF

&SCOPED-DEFINE MANDATORY-LIST  Agt_Type Agt_Area
&SCOPED-DEFINE CAPS-LIST       AGENTS.Agt_Code, AGTPYR.Pyr_ID, AGTPYR.SL_Code, AGTPYR.CN_Code, AGTPYR.UH_Code, AGENTS.Recruit_Agt, AGENTS.Agt_Area, AGENTS.Agt_Type
&SCOPED-DEFINE CALENDAR-LIST   AGTPYR.Effective, AGENTS.In_Date
&SCOPED-DEFINE RETURN-LIST     AGTPYR.Is_Active, AGTPYR.Level, AGENTS.LifePrm, AGENTS.NonLifePrem, AGENTS.Agt_Bord, AGENTS.Agt_Status, AGENTS.Agt_Tax

/* PARAMETERS DEFINITIONS:                                              */


{incl\TM-Init.i}                /* Define/Initialize Template Variables */

/* APPLICATION TEMPLATE SETTINGS:                                       */

ASSIGN CRLF                  = chr(13) + chr(10)
       LI_ORD_MAIN           = 0                       /* Disabled      */
       LC_ORDLST_MAIN        = "Agent Code,1".

&IF DEFINED(CHILD-TABLE) &THEN
    ASSIGN LI_ORD_CHILD          = 0                   /* 0 CHILD Index */
           LC_ORDLST_CHILD       = "".
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */
DEF BUFFER BAGTPYR FOR AGTPYR.
DEF BUFFER B-PERSONS FOR PERSONS.
DEF VAR LH_Field AS WIDGET-HANDLE NO-UNDO.
DEF VAR LC_Field AS CHAR          NO-UNDO.
DEF VAR LC_SLCN  AS CHAR          NO-UNDO.
DEF VAR LC_SLUH  AS CHAR          NO-UNDO.
DEF VAR LC_CNUH  AS CHAR          NO-UNDO.

DEF VAR LC_Agent    LIKE AGTPYR.Agt_Code.
DEF VAR LC_PyrID    LIKE AGTPYR.Pyr_ID.

DEF VAR LC_Start  AS CHAR          NO-UNDO.
DEF VAR LH_Work   AS WIDGET-HANDLE NO-UNDO.
DEF VAR LC_CurAgt AS CHAR          NO-UNDO.
DEF VAR LL_AccExecutive AS CHAR          NO-UNDO.
DEF VAR LI_No     AS INT          NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define BROWSE-NAME CHILD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES AGTPYR AGENTS PERSONS

/* Definitions for BROWSE CHILD-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-CHILD-BRW ~
(Pyr_ID + (IF Is_Active THEN " *" ELSE "")) AGTPYR.Level AGTPYR.SL_Code ~
AGTPYR.CN_Code AGTPYR.UH_Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CHILD-BRW 
&Scoped-define QUERY-STRING-CHILD-BRW FOR EACH AGTPYR ~
      WHERE AGTPYR.Agt_Code = AGENTS.Agt_Code NO-LOCK
&Scoped-define OPEN-QUERY-CHILD-BRW OPEN QUERY CHILD-BRW FOR EACH AGTPYR ~
      WHERE AGTPYR.Agt_Code = AGENTS.Agt_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CHILD-BRW AGTPYR
&Scoped-define FIRST-TABLE-IN-QUERY-CHILD-BRW AGTPYR


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW AGENTS.Agt_Code ~
(PERSONS.FirstName +  " " + PERSONS.Father +  " "  + PERSONS.Family) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH AGENTS ~
      WHERE AGENTS.Agt_Code BEGINS LC_Start NO-LOCK, ~
      EACH PERSONS OF AGENTS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH AGENTS ~
      WHERE AGENTS.Agt_Code BEGINS LC_Start NO-LOCK, ~
      EACH PERSONS OF AGENTS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW AGENTS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW AGENTS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS AGTPYR.Pyr_ID 
&Scoped-define ENABLED-TABLES AGTPYR
&Scoped-define FIRST-ENABLED-TABLE AGTPYR
&Scoped-Define ENABLED-OBJECTS B_OK_CHILD B_Cancel_CHILD BN_First_Child ~
BN_Prev_Child BN_Next_Child BN_Last_Child B_HELP_CHILD 
&Scoped-Define DISPLAYED-FIELDS AGENTS.Agt_Code AGENTS.PIN AGENTS.In_Date ~
AGTPYR.Pyr_ID AGTPYR.Level AGTPYR.Effective AGTPYR.Is_Active AGTPYR.SL_Code ~
AGTPYR.CN_Code AGTPYR.UH_Code 
&Scoped-define DISPLAYED-TABLES AGENTS AGTPYR
&Scoped-define FIRST-DISPLAYED-TABLE AGENTS
&Scoped-define SECOND-DISPLAYED-TABLE AGTPYR
&Scoped-Define DISPLAYED-OBJECTS LC_FullName LC_Pyramid LC_Salesman ~
LC_Consultant LC_UnitHead 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 AGENTS.Agt_Bord AGENTS.Agt_Tax AGENTS.Agt_Status ~
LC_AccountExecutive LC_AccExecName AGENTS.PIN LC_Type1 LC_Region1 ~
AGENTS.PaymentDays 
&Scoped-define List-2 AGENTS.RnwOpt AGENTS.Recruit_Agt AGENTS.Agt_Type ~
AGENTS.PaymentDays AGENTS.Agt_Area AGENTS.Agt_MrkLst AGENTS.Agt_Tax ~
AGENTS.NonLifePrem AGENTS.LifePrm AGENTS.Agt_Bord AGENTS.Borderau_Agt ~
AGENTS.Agt_Status AGENTS.LicDue AGENTS.CardDue AGENTS.Registration ~
AGENTS.BankNo AGENTS.ComRegNum AGENTS.ComType 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BN_First_Child 
     IMAGE-UP FILE "icons/first-u":U
     IMAGE-DOWN FILE "icons/first_d":U
     IMAGE-INSENSITIVE FILE "icons/first_h":U
     LABEL "First":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Last_Child 
     IMAGE-UP FILE "icons/last_u":U
     IMAGE-DOWN FILE "icons/last_d":U
     IMAGE-INSENSITIVE FILE "icons/last_h":U
     LABEL "Last":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Next_Child 
     IMAGE-UP FILE "icons/next_u":U
     IMAGE-DOWN FILE "icons/next_d":U
     IMAGE-INSENSITIVE FILE "icons/next_h":U
     LABEL "Next":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON BN_Prev_Child 
     IMAGE-UP FILE "icons/prev-u":U
     IMAGE-DOWN FILE "icons/prev_d":U
     IMAGE-INSENSITIVE FILE "icons/prev_h":U
     LABEL "Previous":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel_CHILD AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON B_HELP_CHILD 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK_CHILD AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Consultant AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FullName AS CHARACTER FORMAT "X(40)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4.

DEFINE VARIABLE LC_Pyramid AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Salesman AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UnitHead AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 104.2 BY 1.67.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 4.43.

DEFINE BUTTON Bn_Accounts 
     LABEL "&Accounts":L 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_ComBord 
     LABEL "&Commissions":L 
     SIZE 15.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Portfolio 
     LABEL "Insurance &Portfolio":L 
     SIZE 20.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_RelAgents 
     LABEL "Related Agents":L 
     SIZE 20.6 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Unpaid 
     LABEL "&Unpaid":L 
     SIZE 12 BY 1.14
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

DEFINE BUTTON B_Find 
     IMAGE-UP FILE "icons/query1_u":U
     IMAGE-DOWN FILE "icons/query1_d":U
     IMAGE-INSENSITIVE FILE "icons/query1_h":U
     LABEL "Find":L 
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

DEFINE VARIABLE LC_AccExecName AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN 
     SIZE 54.4 BY .76
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AccountExecutive AS CHARACTER FORMAT "X(4)":U 
     LABEL "Account Executive" 
     VIEW-AS FILL-IN 
     SIZE 9 BY .86
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(4)":U 
     LABEL "&Go to Agent" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Region1 AS CHARACTER FORMAT " X(50)":U 
     LABEL "Region" 
      VIEW-AS TEXT 
     SIZE 45 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Type1 AS CHARACTER FORMAT " X(50)":U 
     LABEL "Type" 
      VIEW-AS TEXT 
     SIZE 45 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 3 BY 1.05
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 115.2 BY 1.86
     BGCOLOR 8 .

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

DEFINE VARIABLE CB_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "License Status" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 28.6 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Bank_Name AS CHARACTER FORMAT "X(120)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 51.6 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AccExecutive AS CHARACTER FORMAT "X(4)":U 
     LABEL "Acc. Executive" 
     VIEW-AS FILL-IN 
     SIZE 13.8 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AccExecutiveName AS CHARACTER FORMAT "X(56)":U 
     VIEW-AS FILL-IN 
     SIZE 71 BY 1.1
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_BordAgent AS CHARACTER FORMAT "X(80)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MrkLst AS CHARACTER FORMAT "X(80)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 45 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(80)" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4.

DEFINE VARIABLE LC_Recruit AS CHARACTER FORMAT "X(80)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Region AS CHARACTER FORMAT "X(80)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 45 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER FORMAT "X(80)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 45 BY 1.05
     BGCOLOR 7 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 100.4 BY 1.76.

DEFINE RECTANGLE RECT-101
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35 BY 2.14.

DEFINE RECTANGLE RECT-141
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 4.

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
DEFINE QUERY CHILD-BRW FOR 
      AGTPYR SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      AGENTS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CHILD-BRW MAIN-WIN _STRUCTURED
  QUERY CHILD-BRW NO-LOCK DISPLAY
      (Pyr_ID + (IF Is_Active THEN " *" ELSE "")) COLUMN-LABEL "Pyramid" FORMAT "x(7)":U
      AGTPYR.Level COLUMN-LABEL "Lvl" FORMAT " X(1)":U
      AGTPYR.SL_Code COLUMN-LABEL "Salesm" FORMAT "X(4)":U
      AGTPYR.CN_Code COLUMN-LABEL "Conslt" FORMAT "X(4)":U
      AGTPYR.UH_Code COLUMN-LABEL "U-Head" FORMAT "X(4)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 44 BY 11.29
         BGCOLOR 15 FGCOLOR 4 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      AGENTS.Agt_Code COLUMN-LABEL "Agent" FORMAT "X(4)":U COLUMN-FGCOLOR 4
      (PERSONS.FirstName +  " " + PERSONS.Father +  " "  + PERSONS.Family) COLUMN-LABEL "Full Name" FORMAT "X(53)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 65.2 BY 13.86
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
         AT COL 31.8 ROW 5.86
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-UPDATE-FRAME
     AGENTS.RnwOpt AT ROW 17.29 COL 87.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "No Option", "0":U,
"Option 1", "1":U,
"Option 2", "2":U,
"Option 3", "3":U
          SIZE 14.8 BY 3.57
     LC_AccExecutive AT ROW 12.05 COL 15.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_AccExecutiveName AT ROW 12.05 COL 30.4 COLON-ALIGNED NO-LABEL
     AGENTS.Agt_Code AT ROW 1.24 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Agent Code" FORMAT "X(4)"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     AGENTS.PIN AT ROW 2.48 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     AGENTS.In_Date AT ROW 3.71 COL 15.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.Recruit_Agt AT ROW 4.95 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(4)"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.Agt_Type AT ROW 6.19 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.PaymentDays AT ROW 6.19 COL 92.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "#Payment Days" FORMAT ">>9"
          VIEW-AS FILL-IN 
          SIZE 9 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.Agt_Area AT ROW 7.43 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.Agt_MrkLst AT ROW 8.67 COL 15.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Mrktg List"
          VIEW-AS FILL-IN 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.Agt_Tax AT ROW 7.43 COL 76.4
          VIEW-AS TOGGLE-BOX
          SIZE 17 BY .71
          FGCOLOR 1 FONT 4
     AGENTS.NonLifePrem AT ROW 8.24 COL 76.4
          VIEW-AS TOGGLE-BOX
          SIZE 28.8 BY .71
          FGCOLOR 1 FONT 4
     AGENTS.LifePrm AT ROW 9.05 COL 76.4
          VIEW-AS TOGGLE-BOX
          SIZE 23.8 BY .71
          FGCOLOR 1 FONT 4
     AGENTS.Agt_Bord AT ROW 9.91 COL 17.6
          VIEW-AS TOGGLE-BOX
          SIZE 20.2 BY .71
          FGCOLOR 1 FONT 4
     AGENTS.Borderau_Agt AT ROW 10.81 COL 15.6 COLON-ALIGNED AUTO-RETURN  FORMAT "XXXX"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.Agt_Status AT ROW 13.38 COL 18.2
          VIEW-AS TOGGLE-BOX
          SIZE 13.2 BY .71
          FGCOLOR 1 FONT 4
     B_OK_MAIN AT ROW 21.33 COL 2.6 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.33 COL 17.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21.33 COL 71.8
     BN_Prev_Main AT ROW 21.33 COL 77.4
     BN_Next_Main AT ROW 21.33 COL 83
     BN_Last_Main AT ROW 21.33 COL 88.6
     B_HELP_MAIN AT ROW 21.33 COL 95.2 HELP
          "Help"
     LC_Name AT ROW 2.48 COL 30.2 COLON-ALIGNED HELP
          "Person's Full Name" NO-LABEL
     LC_Recruit AT ROW 4.95 COL 30.2 COLON-ALIGNED NO-LABEL
     LC_Type AT ROW 6.19 COL 22.2 COLON-ALIGNED NO-LABEL
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 117.2 BY 23
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-UPDATE-FRAME
     LC_Region AT ROW 7.43 COL 22.2 COLON-ALIGNED NO-LABEL
     LC_MrkLst AT ROW 8.67 COL 22.2 COLON-ALIGNED NO-LABEL
     LC_BordAgent AT ROW 10.81 COL 30.2 COLON-ALIGNED NO-LABEL
     AGENTS.Last_Modified AT ROW 13.33 COL 48 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 12.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     AGENTS.User_No AT ROW 13.33 COL 74.8 COLON-ALIGNED
          LABEL "By User no" FORMAT " 999999"
           VIEW-AS TEXT 
          SIZE 8.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     AGENTS.LicDue AT ROW 15.1 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.CardDue AT ROW 15.1 COL 49 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.Registration AT ROW 16.14 COL 16 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     AGENTS.BankNo AT ROW 17.24 COL 16.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 9 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CB_Status AT ROW 18.33 COL 49 COLON-ALIGNED
     AGENTS.ComRegNum AT ROW 19.43 COL 49 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 28.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     Bank_Name AT ROW 17.24 COL 26 COLON-ALIGNED NO-LABEL
     AGENTS.ComType AT ROW 14.67 COL 69.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Net Premium Only", "",
"As per Product Unless Specific", "1":U
          SIZE 33.4 BY 1.57
          FGCOLOR 1 FONT 4
     RECT-1 AT ROW 21.14 COL 1.6
     RECT-101 AT ROW 14.33 COL 68.2
     RECT-141 AT ROW 17 COL 86.6
     "Renewal Option" VIEW-AS TEXT
          SIZE 15.2 BY .62 AT ROW 16.62 COL 87.2
          FONT 4
     " Commission Basis" VIEW-AS TEXT
          SIZE 18 BY .62 AT ROW 14 COL 71.6
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 117.2 BY 23
         FONT 8
         TITLE "Agent Record":L.

DEFINE FRAME CHILD-UPDATE-FRAME
     AGENTS.Agt_Code AT ROW 1.24 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Agent Code"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_FullName AT ROW 1.24 COL 34.4 NO-LABEL
     AGENTS.PIN AT ROW 2.48 COL 14.2 COLON-ALIGNED
          LABEL "Agent PIN"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     AGENTS.In_Date AT ROW 3.71 COL 14.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     AGTPYR.Pyr_ID AT ROW 4.95 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 16.6 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     LC_Pyramid AT ROW 4.95 COL 32.4 COLON-ALIGNED NO-LABEL
     AGTPYR.Level AT ROW 7.05 COL 17.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Unit Head", "1":U,
"Consultant", "2":U,
"Salesman", "3":U,
"Trainee", "4":U
          SIZE 14.2 BY 3.76
          FGCOLOR 4 FONT 4
     AGTPYR.Effective AT ROW 9.48 COL 60.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     AGTPYR.Is_Active AT ROW 9.62 COL 34.6
          VIEW-AS TOGGLE-BOX
          SIZE 12.4 BY 1
          FGCOLOR 1 FONT 4
     AGTPYR.SL_Code AT ROW 11.24 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XXXX"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Salesman AT ROW 11.24 COL 32.4 COLON-ALIGNED NO-LABEL
     AGTPYR.CN_Code AT ROW 12.52 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XXXX"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Consultant AT ROW 12.52 COL 32.4 COLON-ALIGNED NO-LABEL
     AGTPYR.UH_Code AT ROW 13.76 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XXXX"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_UnitHead AT ROW 13.76 COL 32.4 COLON-ALIGNED NO-LABEL
     B_OK_CHILD AT ROW 18.76 COL 3.2 HELP
          "Save Record & Exit"
     B_Cancel_CHILD AT ROW 18.76 COL 19 HELP
          "Abort Update & Exit"
     BN_First_Child AT ROW 18.76 COL 75.4
     BN_Prev_Child AT ROW 18.76 COL 81
     BN_Next_Child AT ROW 18.76 COL 86.6
     BN_Last_Child AT ROW 18.76 COL 92.2
     B_HELP_CHILD AT ROW 18.76 COL 99.2 HELP
          "Help"
     RECT-6 AT ROW 6.57 COL 16.2
     RECT-2 AT ROW 18.62 COL 1.8
     " Level" VIEW-AS TEXT
          SIZE 7 BY .62 AT ROW 6.24 COL 17.2
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 117.2 BY 23
         FONT 8
         TITLE "Pyramid Record":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.38 COL 2.6 HELP
          "View Selected Record"
     B_Add AT ROW 1.38 COL 8.2 HELP
          "Add a New Record"
     B_Edit AT ROW 1.38 COL 13.8 HELP
          "Edit/Modify Selected Record"
     B_Delete AT ROW 1.38 COL 19.4 HELP
          "Delete Selected Record"
     B_Find AT ROW 1.38 COL 25 HELP
          "Find Agent"
     B_ORDER AT ROW 1.38 COL 93.8 HELP
          "Set Display Order"
     B_Reports AT ROW 1.38 COL 99.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.38 COL 105 HELP
          "Help"
     Btn_Done AT ROW 1.38 COL 110.6 HELP
          "Exit this Process"
     Bn_Portfolio AT ROW 1.48 COL 31 HELP
          "Get Agent's Insurance Portfolio"
     Bn_Accounts AT ROW 1.48 COL 52 HELP
          "Get Agent's Insurance Portfolio"
     Bn_Unpaid AT ROW 1.48 COL 64.6 HELP
          "Get Agent's Unpaid Records"
     Bn_ComBord AT ROW 1.48 COL 77 HELP
          "Get Agent's Commissions Bordereaux"
     MAIN-BRW AT ROW 3.81 COL 2 HELP
          "Select Agent"
     CHILD-BRW AT ROW 3.81 COL 72.2 HELP
          "Select Sequence"
     Bn_RelAgents AT ROW 15.19 COL 95.6 HELP
          "Get Agent's Insurance Portfolio"
     LC_AgtCode AT ROW 17.86 COL 14.6 COLON-ALIGNED HELP
          "Enter Agent Code or First letters of an Agent Code" DEBLANK  AUTO-RETURN 
     AGENTS.Agt_Bord AT ROW 18.95 COL 16.6
          VIEW-AS TOGGLE-BOX
          SIZE 18.6 BY .71
          FGCOLOR 1 FONT 4
     AGENTS.Agt_Tax AT ROW 19.76 COL 16.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.6 BY .71
          FGCOLOR 1 FONT 4
     AGENTS.Agt_Status AT ROW 20.52 COL 16.6
          VIEW-AS TOGGLE-BOX
          SIZE 12.8 BY .71
          FGCOLOR 4 FONT 4
     LC_AccountExecutive AT ROW 20.81 COL 50.8 COLON-ALIGNED
     LC_AccExecName AT ROW 20.91 COL 61 COLON-ALIGNED NO-LABEL
     ORDER-FILL AT ROW 17.29 COL 109.4 COLON-ALIGNED NO-LABEL
     AGENTS.PIN AT ROW 17.86 COL 50.6 COLON-ALIGNED
          LABEL "Agent PIN" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Type1 AT ROW 18.57 COL 50.6 COLON-ALIGNED
     LC_Region1 AT ROW 19.29 COL 50.6 COLON-ALIGNED
     AGENTS.PaymentDays AT ROW 20 COL 50.6 COLON-ALIGNED
          LABEL "#Payment Days" FORMAT " >>>"
           VIEW-AS TEXT 
          SIZE 6 BY .62
          BGCOLOR 7 FGCOLOR 11 
     TOOLBAR-RECT AT ROW 1.14 COL 1.8
     "(*) Active Status" VIEW-AS TEXT
          SIZE 18.8 BY .81 AT ROW 15.24 COL 72.6
          FGCOLOR 4 FONT 4
     " Agents" VIEW-AS TEXT
          SIZE 10 BY .71 AT ROW 3.1 COL 1.8
          FGCOLOR 0 
     " Pyramid Entries" VIEW-AS TEXT
          SIZE 19.6 BY .71 AT ROW 3.1 COL 72.2
          FGCOLOR 0 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 117.2 BY 23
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
         TITLE              = "Agents / Brokers File"
         COLUMN             = 67.6
         ROW                = 7.14
         HEIGHT             = 23
         WIDTH              = 117.2
         MAX-HEIGHT         = 34.62
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 34.62
         VIRTUAL-WIDTH      = 204.8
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
/* SETTINGS FOR FRAME CHILD-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME CHILD-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME CHILD-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN AGENTS.Agt_Code IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
ASSIGN 
       B_HELP_CHILD:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "AGTPYR-FORM".

/* SETTINGS FOR FILL-IN AGTPYR.CN_Code IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       AGTPYR.CN_Code:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN AGTPYR.Effective IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       AGTPYR.Effective:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN AGENTS.In_Date IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX AGTPYR.Is_Active IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Consultant IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FullName IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Pyramid IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Salesman IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UnitHead IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET AGTPYR.Level IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN AGENTS.PIN IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN AGTPYR.SL_Code IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       AGTPYR.SL_Code:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN AGTPYR.UH_Code IN FRAME CHILD-UPDATE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       AGTPYR.UH_Code:PRIVATE-DATA IN FRAME CHILD-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_ComBord MAIN-FRAME */
/* BROWSE-TAB CHILD-BRW MAIN-BRW MAIN-FRAME */
/* SETTINGS FOR TOGGLE-BOX AGENTS.Agt_Bord IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX AGENTS.Agt_Status IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX AGENTS.Agt_Tax IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "AGENTS-MAIN".

/* SETTINGS FOR FILL-IN LC_AccExecName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_AccountExecutive IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Region1 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Type1 IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN AGENTS.PaymentDays IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN AGENTS.PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       TOOLBAR-RECT:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Open,Add,Edit,Delete,Order,Reports,Help,Exit".

/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE Custom                                                   */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN AGENTS.Agt_Area IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       AGENTS.Agt_Area:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:AGENT AREA".

/* SETTINGS FOR TOGGLE-BOX AGENTS.Agt_Bord IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN AGENTS.Agt_Code IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN AGENTS.Agt_MrkLst IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       AGENTS.Agt_MrkLst:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:Marketing List".

/* SETTINGS FOR TOGGLE-BOX AGENTS.Agt_Status IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX AGENTS.Agt_Tax IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN AGENTS.Agt_Type IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
ASSIGN 
       AGENTS.Agt_Type:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-TBL:AGENT TYPE".

/* SETTINGS FOR FILL-IN AGENTS.BankNo IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN Bank_Name IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN AGENTS.Borderau_Agt IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2 EXP-FORMAT                                               */
ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "AGENT-FORM".

/* SETTINGS FOR FILL-IN AGENTS.CardDue IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       CB_Status:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "Licensed,Pending,Exempt|L,P,E".

/* SETTINGS FOR FILL-IN AGENTS.ComRegNum IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET AGENTS.ComType IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN AGENTS.In_Date IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       AGENTS.In_Date:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN AGENTS.Last_Modified IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AccExecutiveName IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_BordAgent IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_MrkLst IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Name IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Recruit IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Region IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Type IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN AGENTS.LicDue IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX AGENTS.LifePrm IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX AGENTS.NonLifePrem IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN AGENTS.PaymentDays IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       AGENTS.PIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN AGENTS.Recruit_Agt IN FRAME MAIN-UPDATE-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       AGENTS.Recruit_Agt:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-101 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN AGENTS.Registration IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET AGENTS.RnwOpt IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN AGENTS.User_No IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CHILD-BRW
/* Query rebuild information for BROWSE CHILD-BRW
     _TblList          = "ims.AGTPYR"
     _Options          = "NO-LOCK"
     _Where[1]         = "AGTPYR.Agt_Code = AGENTS.Agt_Code"
     _FldNameList[1]   > "_<CALC>"
"(Pyr_ID + (IF Is_Active THEN "" *"" ELSE """"))" "Pyramid" "x(7)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.AGTPYR.Level
"AGTPYR.Level" "Lvl" " X(1)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.AGTPYR.SL_Code
"AGTPYR.SL_Code" "Salesm" "X(4)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.AGTPYR.CN_Code
"AGTPYR.CN_Code" "Conslt" "X(4)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.AGTPYR.UH_Code
"AGTPYR.UH_Code" "U-Head" "X(4)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CHILD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME CHILD-UPDATE-FRAME
/* Query rebuild information for FRAME CHILD-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME CHILD-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.AGENTS,ims.PERSONS OF ims.AGENTS"
     _Options          = "NO-LOCK"
     _Where[1]         = "AGENTS.Agt_Code BEGINS LC_Start"
     _FldNameList[1]   > ims.AGENTS.Agt_Code
"AGENTS.Agt_Code" "Agent" ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(PERSONS.FirstName +  "" "" + PERSONS.Father +  "" ""  + PERSONS.Family)" "Full Name" "X(53)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME ORDER-FRAME
/* Query rebuild information for FRAME ORDER-FRAME
     _Query            is NOT OPENED
*/  /* FRAME ORDER-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME CHILD-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-UPDATE-FRAME MAIN-WIN
ON ENTRY OF FRAME CHILD-UPDATE-FRAME /* Pyramid Record */
DO:
   IF LC_Action <> "Add" THEN DO WITH FRAME CHILD-UPDATE-FRAME:
      RUN CHILD-AFTER-MOVE.
      IF LC_Action = "Edit" THEN DO:
         Assign AGTPYR.Level:SENSITIVE = yes.
         APPLY "VALUE-CHANGED" TO AGTPYR.Level.
         ASSIGN AGTPYR.Level:SENSITIVE   = no
                AGTPYR.UH_Code:SENSITIVE = AGTPYR.Is_Active
                AGTPYR.CN_Code:SENSITIVE = AGTPYR.Is_Active
                AGTPYR.SL_Code:SENSITIVE = AGTPYR.Is_Active.
      END.
   END.
   ELSE DO:
       IF AGTPYR.Pyr_ID = "" THEN 
           Assign LL_WORK = AGTPYR.Level:ENABLE("Unit Head")
                  LL_WORK = AGTPYR.Level:ENABLE("Consultant")
                  LL_WORK = AGTPYR.Level:ENABLE("Salesman")
                  LL_WORK = AGTPYR.Level:ENABLE("Trainee").
       ELSE
           RUN PYR-Leave.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO B_HELP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-UPDATE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-UPDATE-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Agent Record */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME AGENTS.Agt_Area
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Area MAIN-WIN
ON HELP OF AGENTS.Agt_Area IN FRAME MAIN-UPDATE-FRAME /* Region */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Region
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Area MAIN-WIN
ON LEAVE OF AGENTS.Agt_Area IN FRAME MAIN-UPDATE-FRAME /* Region */
DO:
  &SCOPED-DEFINE TABLE-NAME        "AGENT AREA"
  &SCOPED-DEFINE DESC-FIELD        LC_Region
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.Agt_Bord
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Bord MAIN-WIN
ON RETURN OF AGENTS.Agt_Bord IN FRAME MAIN-UPDATE-FRAME /* Print Bordereau */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.Agt_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Code MAIN-WIN
ON LEAVE OF AGENTS.Agt_Code IN FRAME MAIN-UPDATE-FRAME /* Agent Code */
DO:
   {incl\NotEmpty.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.Agt_MrkLst
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_MrkLst MAIN-WIN
ON HELP OF AGENTS.Agt_MrkLst IN FRAME MAIN-UPDATE-FRAME /* Mrktg List */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_MrkLst
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_MrkLst MAIN-WIN
ON LEAVE OF AGENTS.Agt_MrkLst IN FRAME MAIN-UPDATE-FRAME /* Mrktg List */
DO:
  &SCOPED-DEFINE TABLE-NAME        "Marketing List"
  &SCOPED-DEFINE DESC-FIELD        LC_MrkLst
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.Agt_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Status MAIN-WIN
ON RETURN OF AGENTS.Agt_Status IN FRAME MAIN-UPDATE-FRAME /* Stopped */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.Agt_Tax
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Tax MAIN-WIN
ON RETURN OF AGENTS.Agt_Tax IN FRAME MAIN-UPDATE-FRAME /* Deduce Tax */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Tax MAIN-WIN
ON VALUE-CHANGED OF AGENTS.Agt_Tax IN FRAME MAIN-UPDATE-FRAME /* Deduce Tax */
DO:
   ASSIGN {&SELF-NAME}.
  /*        AGENTS.Borderau_Agt:SENSITIVE = {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN
      ASSIGN AGENTS.Borderau_Agt = ""
             AGENTS.Borderau_Agt:SCREEN-VALUE = ""
             LC_BordAgent:SCREEN-VALUE = "".*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.Agt_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Type MAIN-WIN
ON HELP OF AGENTS.Agt_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Type
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Agt_Type MAIN-WIN
ON LEAVE OF AGENTS.Agt_Type IN FRAME MAIN-UPDATE-FRAME /* Type */
DO:
  &SCOPED-DEFINE TABLE-NAME        "AGENT TYPE"
  &SCOPED-DEFINE DESC-FIELD        LC_Type
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\CodeLeav.i}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  FIND PERSONS WHERE PERSONS.PIN = AGENTS.PIN NO-LOCK NO-ERROR.
  IF AVAILABLE PERSONS THEN DO:
     IF (AGENTS.Agt_Type = "I" AND 
         PERSONS.Gender <> "I") OR
        (AGENTS.Agt_Type <> "I" AND 
         PERSONS.Gender = "I") THEN 
          {incl\MsgRNA.i "AG0003"}
  END.
  ELSE
      {incl\MsgRNA.i "AG0006"}
  RUN AdjustMainFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGENTS.BankNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.BankNo MAIN-WIN
ON HELP OF AGENTS.BankNo IN FRAME MAIN-UPDATE-FRAME /* Bank No */
DO:
  
  &SCOPED-DEFINE DESC-FIELD        Bank_Name
   &SCOPED-DEFINE DISPLAY-MSG       no
   {incl\FldHelp.i "help\CBanks.w (no, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.BankNo MAIN-WIN
ON LEAVE OF AGENTS.BankNo IN FRAME MAIN-UPDATE-FRAME /* Bank No */
DO:
 ASSIGN AGENTS.BankNo.
      IF AGENTS.BankNo = 0 THEN DO:
         ASSIGN Bank_Name = "*** Missing Bank Number ***".
         DISPLAY Bank_Name
            WITH FRAME MAIN-UPDATE-FRAME.
         RETURN.
      END.
      FIND BANKS WHERE BANKS.BankNo = AGENTS.BankNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE BANKS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_No = BANKS.PIN.     /* Save Bank PIN */
      FIND B-PERSONS WHERE B-PERSONS.PIN = LI_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-PERSONS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      IF LENGTH(TRIM(B-PERSONS.FirstName)) > 34 THEN
         ASSIGN Bank_Name = B-PERSONS.Maiden.
      ELSE
         ASSIGN Bank_Name = B-PERSONS.FirstName.
      ASSIGN Bank_Name:SCREEN-VALUE = Bank_Name.

      IF B-PERSONS.Gender <> "B" THEN DO:
         MESSAGE "You must Enter a Bank PIN No." SKIP(1)
                 "        Press F1 for Help"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Accounts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Accounts MAIN-WIN
ON CHOOSE OF Bn_Accounts IN FRAME MAIN-FRAME /* Accounts */
DO:
   DEF VAR PERSONS-RECID   AS RECID    NO-UNDO.
   IF AVAILABLE PERSONS THEN DO:
      ASSIGN PERSONS-RECID = RECID(PERSONS).
      RUN Hide_Frames.
      RUN acc\gl\Accounts.w (PERSONS-RECID, MAIN-WIN).
      RUN Show_MAIN_FRAME.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ComBord
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ComBord MAIN-WIN
ON CHOOSE OF Bn_ComBord IN FRAME MAIN-FRAME /* Commissions */
DO:
   IF AVAILABLE AGENTS THEN DO:
      RUN insur\AgtBord.w (AGENTS.Agt_Code, MAIN-WIN).
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Child MAIN-WIN
ON CHOOSE OF BN_First_Child IN FRAME CHILD-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_First_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_First_Main MAIN-WIN
ON CHOOSE OF BN_First_Main IN FRAME MAIN-UPDATE-FRAME /* First */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Child MAIN-WIN
ON CHOOSE OF BN_Last_Child IN FRAME CHILD-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Child MAIN-WIN
ON CHOOSE OF BN_Next_Child IN FRAME CHILD-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Next_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Next_Main MAIN-WIN
ON CHOOSE OF BN_Next_Main IN FRAME MAIN-UPDATE-FRAME /* Next */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Portfolio
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Portfolio MAIN-WIN
ON CHOOSE OF Bn_Portfolio IN FRAME MAIN-FRAME /* Insurance Portfolio */
DO:
  ASSIGN MAIN-WIN:VISIBLE = no
         LC_Work = "A," + AGENTS.Agt_Code.
  RUN insur\PolCom.w (LC_Work).
  ASSIGN MAIN-WIN:VISIBLE = yes
         CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Child MAIN-WIN
ON CHOOSE OF BN_Prev_Child IN FRAME CHILD-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_RelAgents
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RelAgents MAIN-WIN
ON CHOOSE OF Bn_RelAgents IN FRAME MAIN-FRAME /* Related Agents */
DO:
  IF AVAILABLE AGTPYR THEN DO:

    ASSIGN MAIN-WIN:VISIBLE = no
           LC_Work = "A," + AGENTS.Agt_Code.
    RUN insur\RelAgents.w (BUFFER AgtPyr).
    ASSIGN MAIN-WIN:VISIBLE = yes
         CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
    APPLY "ENTRY" TO MAIN-BRW.
      
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Unpaid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Unpaid MAIN-WIN
ON CHOOSE OF Bn_Unpaid IN FRAME MAIN-FRAME /* Unpaid */
DO:
   IF AVAILABLE AGENTS THEN DO:
      RUN insur\UnpAgt.w (AGENTS.Agt_Code, MAIN-WIN).
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME AGENTS.Borderau_Agt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Borderau_Agt MAIN-WIN
ON HELP OF AGENTS.Borderau_Agt IN FRAME MAIN-UPDATE-FRAME /* Bord.Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_BordAgent
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\Agents.w(False,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Borderau_Agt MAIN-WIN
ON LEAVE OF AGENTS.Borderau_Agt IN FRAME MAIN-UPDATE-FRAME /* Bord.Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_BordAgent
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME} = CAPS({&SELF-NAME}:SCREEN-VALUE)
         {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
  IF Agents.Borderau_Agt = "" THEN DO:
     LC_BordAgent:SCREEN-VALUE = "Self".
     RETURN.
  END.
  IF Agents.Borderau_Agt = AGENTS.Agt_Code THEN DO:
     MESSAGE "Cannot be the Same Code!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  {incl\IfHelpGo.i}
  RUN lib\GetAName.p(Agents.Borderau_Agt, yes, OUTPUT LC_BordAgent).
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  DISPLAY LC_BordAgent
     WITH FRAME MAIN-UPDATE-FRAME.
  FIND MAIN-BUFFER WHERE MAIN-BUFFER.Agt_Code = AGENTS.Borderau_Agt NO-LOCK NO-ERROR.
  IF NOT AVAILABLE MAIN-BUFFER THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  IF INDEX("BMG", MAIN-BUFFER.Agt_Type) = 0 OR
     NOT MAIN-BUFFER.Agt_Tax THEN DO:
     MESSAGE "Selected Agent is Invalid:" SKIP(1)
             "- Type is [" + MAIN-BUFFER.Agt_Type + "]" SKIP
             "- Tax Deduction is [" + STRING(MAIN-BUFFER.Agt_Tax,"yes/no") + "]".
    RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done MAIN-WIN
ON CHOOSE OF Btn_Done IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   {incl\TM-Add.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_CHILD MAIN-WIN
ON CHOOSE OF B_Cancel_CHILD IN FRAME CHILD-UPDATE-FRAME /* Cancel */
DO:
   {incl\TM-KCLC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_Cancel_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel_MAIN MAIN-WIN
ON CHOOSE OF B_Cancel_MAIN IN FRAME MAIN-UPDATE-FRAME /* Cancel */
DO:
   {incl\TM-KCLM.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   {incl\TM-Del.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   {incl\TM-Edit.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Find MAIN-WIN
ON CHOOSE OF B_Find IN FRAME MAIN-FRAME /* Find */
DO:
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no.
   RUN help\Agents.w(False, INPUT-OUTPUT LC_WORK).
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
   IF LC_Work <> ? THEN DO:
      LC_Work = ENTRY(1,LC_Work).
      FIND AGENTS WHERE AGENTS.Agt_Code = LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE AGENTS THEN DO:
         MAIN-REC = RECID(AGENTS).
         IF SUBSTR(AGENTS.Agt_Code,1,1) <> LC_Start THEN DO:
            ASSIGN LC_Start = SUBSTR(AGENTS.Agt_Code,1,1).
            RUN Open_Query.
         END.
         REPOSITION MAIN-BRW TO RECID MAIN-REC.
         APPLY "ENTRY" TO MAIN-BRW.
      END.
   END.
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_CHILD MAIN-WIN
ON CHOOSE OF B_HELP_CHILD IN FRAME CHILD-UPDATE-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_HELP_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP_MAIN MAIN-WIN
ON CHOOSE OF B_HELP_MAIN IN FRAME MAIN-UPDATE-FRAME /* Help */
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


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_CHILD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_CHILD MAIN-WIN
ON CHOOSE OF B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME /* OK */
DO:
   IF LC_Action <> "View" THEN DO:
      RUN Check-Parents.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   END.
   {incl\TM-OKC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
DO:
   {incl\TM-OKM.i}.
    IF  LL_AccExecutive = "A" THEN DO:
    FIND codes WHERE CODES.Tbl_Name = "AGENT_UNITHEAD" 
                 AND CODES.Code = AGENTS.Agt_Code NO-ERROR.
    IF AVAILABLE CODES THEN DO:
       IF LC_AccExecutive  = "" THEN DELETE CODES.
       ELSE   CODES.Eng_Full  = LC_AccExecutive.
    END.
    ELSE DO:
        IF LC_AccExecutive <> "" THEN DO:
          CREATE CODES.
          ASSIGN CODES.Tbl_Name  = "AGENT_UNITHEAD"
                 CODES.CODE      = AGENTS.Agt_Code
                 CODES.Eng_Short = "YES"
                 CODES.Eng_Full  = LC_AccExecutive.
        END.
    END.
    END.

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
&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-WIN
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* View */
DO:
   {incl\TM-Open.i}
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME AGENTS.CardDue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.CardDue MAIN-WIN
ON LEAVE OF AGENTS.CardDue IN FRAME MAIN-UPDATE-FRAME /* Card Due Date */
DO:
    IF DATE(AGENTS.CardDue:SCREEN-VALUE) - DATE(AGENTS.LicDue:SCREEN-VALUE) < 730  THEN DO:
        MESSAGE "Card Due Date must be greater than License Date by a min. of 2 years." VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CHILD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON CTRL-J OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
    IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON DELETE-CHARACTER OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON ENTRY OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHEnt.i}
   IF LC_Focus = "C" THEN DO:
      IF AGENTS.Agt_Type = "M" THEN DO:
         Assign B_Add:SENSITIVE     = yes AND B_Add:SENSITIVE
                B_Edit:SENSITIVE    = yes AND B_Edit:SENSITIVE
                B_Delete:SENSITIVE  = yes AND B_Delete:SENSITIVE
                B_Open:SENSITIVE    = AVAILABLE AGTPYR 
                B_Reports:SENSITIVE = yes AND B_Reports:SENSITIVE.
      END.
      ELSE 
         Assign B_Add:SENSITIVE = no
                B_Edit:SENSITIVE = no
                B_Delete:SENSITIVE = no
                B_Open:SENSITIVE = no
                B_Reports:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON INSERT-MODE OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Add:SENSITIVE = yes THEN DO:
     RUN ADD_BUTTON.
     IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
    IF B_Edit:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RETURN OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN APPLY "CHOOSE" TO B_Open.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CHILD-BRW MAIN-WIN
ON VALUE-CHANGED OF CHILD-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-CHVCh.i}
   RUN CHILD-BRW-VALUE-CHG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME AGTPYR.CN_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.CN_Code MAIN-WIN
ON HELP OF AGTPYR.CN_Code IN FRAME CHILD-UPDATE-FRAME /* Consultant */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Consultant
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\PyrMembr.w(AGTPYR.Pyr_ID, '2', False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.CN_Code MAIN-WIN
ON LEAVE OF AGTPYR.CN_Code IN FRAME CHILD-UPDATE-FRAME /* Consultant */
DO:
   Assign AGTPYR.CN_Code.
   {incl\IfHelpGo.i}
   RUN CN-Leave.
   IF RETURN-VALUE = "ERROR"
      THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME LC_AccExecutive
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AccExecutive MAIN-WIN
ON HELP OF LC_AccExecutive IN FRAME MAIN-UPDATE-FRAME /* Acc. Executive */
DO:
    &SCOPED-DEFINE DESC-FIELD        LC_AccExecutiveName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\Agents.w(False,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AccExecutive MAIN-WIN
ON LEAVE OF LC_AccExecutive IN FRAME MAIN-UPDATE-FRAME /* Acc. Executive */
DO:
    &SCOPED-DEFINE DESC-FIELD        LC_AccExecutiveName
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME}.
  IF  LC_AccExecutive <> "" THEN DO:
      IF  LC_AccExecutive = AGENTS.Agt_Code THEN DO:
          MESSAGE "Account Executive Same to Agent Code".
          APPLY "HELP" TO SELF.
          RETURN NO-APPLY.
       END.
      ELSE DO:
          RUN lib\GetAName.p(LC_AccExecutive, yes, OUTPUT LC_AccExecutiveName).
          IF RETURN-VALUE = "ERROR" THEN DO:
             APPLY "HELP" TO SELF.
             RETURN NO-APPLY.
          END.
          DISPLAY LC_AccExecutiveName
             WITH FRAME MAIN-UPDATE-FRAME.
          &UNDEFINE DESC-FIELD
          &UNDEFINE DISPLAY-MSG
      END.
END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME LC_AgtCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgtCode MAIN-WIN
ON END-ERROR OF LC_AgtCode IN FRAME MAIN-FRAME /* Go to Agent */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgtCode MAIN-WIN
ON HELP OF LC_AgtCode IN FRAME MAIN-FRAME /* Go to Agent */
DO:
   APPLY "CHOOSE" TO B_Find.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgtCode MAIN-WIN
ON LEAVE OF LC_AgtCode IN FRAME MAIN-FRAME /* Go to Agent */
DO:
   IF NOT FRAME MAIN-FRAME:VISIBLE THEN RETURN.
   ASSIGN LH_Work = LAST-EVENT:WIDGET-ENTER
          LC_AgtCode = CAPS(LC_AgtCode:SCREEN-VALUE)
          LC_AgtCode:SCREEN-VALUE = LC_AgtCode.
   IF LH_Work:Name = "Btn_Done" OR
      LH_Work:Name = "B_Find" OR 
      LC_AgtCode   = LC_CurAgt THEN RETURN.

   IF LENGTH(TRIM(LC_AgtCode)) = 1 THEN DO:
      ASSIGN LC_Start = SUBSTR(LC_AgtCode,1,1).
      FIND FIRST AGENTS WHERE AGENTS.Agt_Code BEGINS LC_Start NO-LOCK NO-ERROR.
      IF NOT AVAILABLE AGENTS THEN DO:
         MESSAGE "No Agent Code Starts with (" + LC_Start + ")"
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LC_AgtCode:SCREEN-VALUE = LC_CurAgt.
         RETURN NO-APPLY.
      END.
      ASSIGN MAIN-REC = RECID(AGENTS).
   END.
   ELSE DO:
      FIND AGENTS WHERE AGENTS.Agt_Code = LC_AgtCode NO-LOCK NO-ERROR.
      IF NOT AVAILABLE AGENTS THEN DO:
         MESSAGE "Agent Code Not Found"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN MAIN-REC = RECID(AGENTS)
             LC_Start = SUBSTR(AGENTS.Agt_Code,1,1).
   END.
   /* RUN Open_Query. */
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME AGTPYR.Level
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.Level MAIN-WIN
ON RETURN OF AGTPYR.Level IN FRAME CHILD-UPDATE-FRAME /* Level */
DO:
  {incl\Tab-Ret.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.Level MAIN-WIN
ON VALUE-CHANGED OF AGTPYR.Level IN FRAME CHILD-UPDATE-FRAME /* Level */
DO:
   Assign AGTPYR.Level.
   RUN Level-Value-Changed.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME AGENTS.LicDue
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.LicDue MAIN-WIN
ON LEAVE OF AGENTS.LicDue IN FRAME MAIN-UPDATE-FRAME /* License Date */
DO:
DEF VAR TheYear    AS INT NO-UNDO.
DEF VAR TheMonth   AS INT NO-UNDO.
DEF VAR TheDay     AS INT NO-UNDO.

ASSIGN TheYear  = YEAR(DATE(AGENTS.LicDue:SCREEN-VALUE)) + 2
       TheMonth = MONTH(DATE(AGENTS.LicDue:SCREEN-VALUE))
       TheDay   = DAY(DATE(AGENTS.LicDue:SCREEN-VALUE)) 
       AGENTS.CardDue:SCREEN-VALUE = STRING(TheDay) + "/" + STRING(TheMonth) + "/" + STRING(TheYear).

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON CTRL-J OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON DELETE-CHARACTER OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Delete:SENSITIVE = yes THEN DO:
     {incl\TM-Del.i}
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
  IF B_Add:SENSITIVE = yes THEN DO:
     {incl\TM-Add.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Edit:SENSITIVE = yes THEN DO:
     {incl\TM-Edit.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE = yes THEN DO:
     {incl\TM-Open.i}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}            
   IF AVAILABLE PERSONS THEN DO:
      ASSIGN Bn_Portfolio:SENSITIVE = yes
             Bn_Accounts:SENSITIVE  = yes
             Bn_Unpaid:SENSITIVE    = yes
             Bn_ComBord:SENSITIVE   = yes
             LC_FullName  = {incl\FullName.i}
             LC_AgtCode   = AGENTS.Agt_Code
             LC_CurAgt    = AGENTS.Agt_Code.
             
   END.
   ELSE DO:
      ASSIGN Bn_Portfolio:SENSITIVE = no
             Bn_Accounts:SENSITIVE  = no
             Bn_Unpaid:SENSITIVE    = no
             Bn_ComBord:SENSITIVE   = no
             LC_FullName  = ""
             LC_AgtCode   = ""
             LC_CurAgt    = "_".
   END.
   DISPLAY LC_AgtCode
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME AGENTS.PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.PIN MAIN-WIN
ON ENTRY OF AGENTS.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
   ASSIGN AGENTS.In_Date = TODAY
          AGENTS.PaymentDays:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.PIN MAIN-WIN
ON HELP OF AGENTS.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Name
  &SCOPED-DEFINE DISPLAY-MSG       yes
  &SCOPED-DEFINE ADD-NEW           yes
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE ADD-NEW
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.PIN MAIN-WIN
ON LEAVE OF AGENTS.PIN IN FRAME MAIN-UPDATE-FRAME /* PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Name
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\PINLeave.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  FIND PERSONS WHERE PERSONS.PIN = INTEGER(AGENTS.PIN:SCREEN-VALUE) NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN NO-APPLY.
  IF PERSONS.Status_Code <> "0" THEN DO:
     MESSAGE "PIN Status Must Be NORMAL."
        VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
  FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN = INTEGER(AGENTS.PIN:SCREEN-VALUE)
                      NO-LOCK NO-ERROR.
  IF AVAILABLE MAIN-BUFFER THEN
     IF RECID(MAIN-BUFFER) <> RECID({&MAIN-TABLE}) THEN
     {incl\MsgRNA.i "AG0005"}
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME AGTPYR.Pyr_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.Pyr_ID MAIN-WIN
ON ENTRY OF AGTPYR.Pyr_ID IN FRAME CHILD-UPDATE-FRAME /* Pyramid */
DO:
  Assign AGTPYR.Level = "9".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.Pyr_ID MAIN-WIN
ON HELP OF AGTPYR.Pyr_ID IN FRAME CHILD-UPDATE-FRAME /* Pyramid */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_Pyramid
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl/fldhelp.i "help\Pyramid.w(False,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.Pyr_ID MAIN-WIN
ON LEAVE OF AGTPYR.Pyr_ID IN FRAME CHILD-UPDATE-FRAME /* Pyramid */
DO:
   ASSIGN AGTPYR.Pyr_ID.
   RUN PYR-Leave.
   IF RETURN-VALUE = "HELP" THEN DO:
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ELSE 
      IF RETURN-VALUE = "ERROR"
         THEN RETURN NO-APPLY.
         ELSE APPLY "VALUE-CHANGED" TO AGTPYR.Level.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME AGENTS.Recruit_Agt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Recruit_Agt MAIN-WIN
ON ENTRY OF AGENTS.Recruit_Agt IN FRAME MAIN-UPDATE-FRAME /* Recruited by */
DO:
   IF LC_Action = "Edit" THEN DO:
      AGENTS.PaymentDays:SENSITIVE = (AGENTS.Agt_Type = "B").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Recruit_Agt MAIN-WIN
ON HELP OF AGENTS.Recruit_Agt IN FRAME MAIN-UPDATE-FRAME /* Recruited by */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Recruit
  &SCOPED-DEFINE DISPLAY-MSG       yes
  &SCOPED-DEFINE NO-ASSIGN         yes
  {incl/fldhelp.i "help\Agents.w(False,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
  &UNDEFINE NO-ASSIGN
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGENTS.Recruit_Agt MAIN-WIN
ON LEAVE OF AGENTS.Recruit_Agt IN FRAME MAIN-UPDATE-FRAME /* Recruited by */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Recruit
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME}.
  IF Agents.Recruit_Agt = "" THEN DO:
     ASSIGN LC_Recruit = "Direct"
            LC_Recruit:SCREEN-VALUE = LC_Recruit.
     RETURN.
  END.

  IF Agents.Recruit_Agt = Agents.Agt_Code THEN
     {incl\MsgRNA.i "AG0011"}
  {incl\IfHelpGo.i}
  RUN lib\GetAName.p(Agents.Recruit_Agt, yes, OUTPUT LC_Recruit).
  IF RETURN-VALUE = "ERROR" THEN DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  DISPLAY LC_Recruit 
     WITH FRAME MAIN-UPDATE-FRAME.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME CHILD-UPDATE-FRAME
&Scoped-define SELF-NAME AGTPYR.SL_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.SL_Code MAIN-WIN
ON HELP OF AGTPYR.SL_Code IN FRAME CHILD-UPDATE-FRAME /* Salesman */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Salesman
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\PyrMembr.w(AGTPYR.Pyr_ID, '3', False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.SL_Code MAIN-WIN
ON LEAVE OF AGTPYR.SL_Code IN FRAME CHILD-UPDATE-FRAME /* Salesman */
DO:
   Assign AGTPYR.SL_Code.
   {incl\IfHelpGo.i}
   RUN SL-Leave.
   IF RETURN-VALUE = "ERROR"
      THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AGTPYR.UH_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.UH_Code MAIN-WIN
ON HELP OF AGTPYR.UH_Code IN FRAME CHILD-UPDATE-FRAME /* Unit Head */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_UnitHead
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\PyrUnits.w(AGTPYR.Pyr_ID, False,INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGTPYR.UH_Code MAIN-WIN
ON LEAVE OF AGTPYR.UH_Code IN FRAME CHILD-UPDATE-FRAME /* Unit Head */
DO:
   Assign AGTPYR.UH_Code.
   {incl\IfHelpGo.i}
   IF AGTPYR.UH_Code <> "" THEN RUN UH-Leave.
   IF RETURN-VALUE = "ERROR"
      THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CHILD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
ASSIGN LC_Start = "A".
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

/* SPECIAL CODE: Replace the following 2 includes by appropriate files      */

{insur\Agents.msc}                   /* AGENTS SPECIAL Code */
{insur\AgtPyr.csc}                   /* AGTPYR SPECIAL Code */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustMainFrame MAIN-WIN 
PROCEDURE AdjustMainFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-UPDATE-FRAME:
    FIND CODES WHERE CODES.Tbl_Name = "AGENT TYPE" 
                 AND CODES.Code = AGENTS.Agt_Type NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN 
        RETURN NO-APPLY.
  ASSIGN LL_AccExecutive = CODES.Eng_Short.
  ASSIGN LC_AccExecutive = ""
         LC_AccExecutiveName = "".
  IF LL_AccExecutive = "A" THEN DO:
      FIND codes WHERE CODES.Tbl_Name = "AGENT_UNITHEAD" 
                   AND CODES.Code = AGENTS.Agt_Code NO-LOCK NO-ERROR.
      IF AVAILABLE CODES THEN DO:
          ASSIGN LC_AccExecutive = CODE.Eng_Full.
          RUN lib\GetAName.p(CODE.Eng_Full, yes, OUTPUT LC_AccExecutiveName).
      END.
  END.
  CASE AGENTS.Agt_Type:
      /* Serge: Request # 3618  12/07/2006 
       WHEN "I" THEN DO:
           ASSIGN AGENTS.Agt_Tax = no
                  AGENTS.Agt_Bord = no
                  AGENTS.LifePrm = yes
                  AGENTS.NonLifePrem = yes
                  AGENTS.Agt_MrkLst = ""
                  AGENTS.Borderau_Agt = ""
                  AGENTS.PaymentDays = 0
                  LC_BordAgent = ""
                  LC_AccExecutive = ""
                  LC_AccExecutiveName = ""
                  LC_MrkLst = "No List".
           IF  LL_AccExecutive = "A" THEN  ENABLE LC_AccExecutive 
                                           WITH FRAME MAIN-UPDATE-FRAME.
           DISABLE AGENTS.Agt_Tax AGENTS.Agt_Bord AGENTS.LifePrm AGENTS.NonLifePrem AGENTS.Agt_MrkLst 
                   AGENTS.Borderau_Agt AGENTS.PaymentDays LC_AccExecutive LC_AccExecutiveName
              WITH FRAME MAIN-UPDATE-FRAME.
           DISPLAY AGENTS.Agt_Tax AGENTS.Agt_Bord AGENTS.LifePrm AGENTS.NonLifePrem AGENTS.Agt_MrkLst 
                   LC_MrkLst AGENTS.Borderau_Agt LC_BordAgent AGENTS.PaymentDays
              WITH FRAME MAIN-UPDATE-FRAME.                          
       END. */
       WHEN "B" OR WHEN "G" OR WHEN "S" OR WHEN "R" THEN DO:
           ASSIGN AGENTS.Borderau_Agt = (IF AGENTS.AGT_TYPE = "B" THEN AGENTS.BORDERAU_AGT ELSE "")
                  LC_BordAgent = (IF AGENTS.AGT_TYPE = "B" THEN LC_BordAgent ELSE "")
                  AGENTS.PaymentDays:SENSITIVE = (AGENTS.Agt_Type= "B").
           IF LL_AccExecutive = "A" THEN DO:
               ENABLE AGENTS.LifePrm AGENTS.NonLifePrem LC_AccExecutive 
                  WITH FRAME MAIN-UPDATE-FRAME.
               DISPLAY AGENTS.Agt_Tax AGENTS.Borderau_Agt LC_BordAgent LC_AccExecutive LC_AccExecutiveName
                  WITH FRAME MAIN-UPDATE-FRAME.                          
           END.
           ELSE DO:
               DISABLE LC_AccExecutive LC_AccExecutiveName
                      WITH FRAME MAIN-UPDATE-FRAME.
               ENABLE AGENTS.LifePrm AGENTS.NonLifePrem 
                  WITH FRAME MAIN-UPDATE-FRAME.
               DISPLAY AGENTS.Agt_Tax AGENTS.Borderau_Agt LC_BordAgent 
                  WITH FRAME MAIN-UPDATE-FRAME.                          
           END.
        END.
       WHEN "M" THEN DO:
           ASSIGN  AGENTS.Agt_Tax:SENSITIVE = yes
                   AGENTS.Borderau_Agt:SENSITIVE = AGENTS.Agt_Tax
                   AGENTS.LifePrm = no
                   AGENTS.PaymentDays = 0
                   LC_AccExecutive = ""
                   LC_AccExecutiveName = ""
                   AGENTS.NonLifePrem = no.
           IF LL_AccExecutive = "A" THEN ENABLE LC_AccExecutive 
                                         WITH FRAME MAIN-UPDATE-FRAME.
               DISABLE AGENTS.LifePrm AGENTS.NonLifePrem AGENTS.PaymentDays
                  WITH FRAME MAIN-UPDATE-FRAME.
               DISPLAY AGENTS.Agt_Tax AGENTS.Borderau_Agt LC_BordAgent AGENTS.LifePrm AGENTS.NonLifePrem
                       AGENTS.PaymentDays LC_AccExecutive  LC_AccExecutiveName WITH FRAME MAIN-UPDATE-FRAME.                          
       END.
       OTHERWISE DO:
           ASSIGN AGENTS.Borderau_Agt:SENSITIVE = yes
               /* AGENTS.Agt_Tax = yes */
                  AGENTS.LifePrm = no
                  AGENTS.PaymentDays = 0
                  LC_AccExecutive = ""
                  LC_AccExecutiveName = ""
                  AGENTS.NonLifePrem = no.
           IF LL_AccExecutive = "A" THEN  ENABLE LC_AccExecutive 
                                          WITH FRAME MAIN-UPDATE-FRAME.
           /* DISABLE  AGENTS.LifePrm AGENTS.NonLifePrem AGENTS.PaymentDays /*LC_AccExecutive LC_AccExecutiveName*/
              WITH FRAME MAIN-UPDATE-FRAME. */
           DISPLAY AGENTS.LifePrm AGENTS.NonLifePrem LC_AccExecutive  LC_AccExecutiveName
              WITH FRAME MAIN-UPDATE-FRAME.
       END.
  END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Check-Parents MAIN-WIN 
PROCEDURE Check-Parents :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
  Assign AGTPYR.SL_Code
         AGTPYR.CN_Code
         AGTPYR.UH_Code
         AGTPYR.IS_Active.
  CASE AGTPYR.Level:
       WHEN "3" THEN DO:
          IF AGTPYR.CN_Code <> "" AND AGTPYR.UH_Code <> LC_CNUH THEN
             {incl\MsgErr.i "AP0018"}
        END.
       WHEN "4" THEN DO:
          IF (AGTPYR.SL_Code <> "" AND AGTPYR.CN_Code <> LC_SLCN) OR
             (AGTPYR.SL_Code <> "" AND AGTPYR.UH_Code <> LC_SLUH) OR
             (AGTPYR.CN_Code <> "" AND AGTPYR.UH_Code <> LC_CNUH) THEN
             {incl\MsgErr.i "AP0018"}
        END.
  END CASE.

  RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Child-BRW-Value-Chg MAIN-WIN 
PROCEDURE Child-BRW-Value-Chg :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO:
   IF AVAILABLE AGTPYR THEN DO WITH FRAME MAIN-FRAME:
      IF AGTPYR.Is_Active
      THEN Assign B_Edit:SENSITIVE = yes AND (ENTRY(3,B_Edit:PRIVATE-DATA) = "1")
                  B_Delete:SENSITIVE = yes AND (ENTRY(3,B_Delete:PRIVATE-DATA) = "1").
      ELSE Assign B_Edit:SENSITIVE = /*no*/ YES
                  B_Delete:SENSITIVE = no.
      
      CASE AGTPYR.Level:
         WHEN "1" OR WHEN "2"  THEN DO:
              Assign LC_SLUH = ""
                     LC_SLCN = ""
                     LC_CNUH = "".
          END.
         WHEN "3" THEN DO:
              IF AGTPYR.CN_Code = "" 
              THEN LC_CNUH = "".
              ELSE DO:
                   FIND CHILD-BUFFER WHERE CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                                       AND CHILD-BUFFER.Agt_Code = AGTPYR.CN_Code
                                       AND CHILD-BUFFER.Level    = "2" NO-LOCK NO-ERROR.
                   IF AVAILABLE CHILD-BUFFER
                      THEN LC_CNUH = CHILD-BUFFER.UH_Code.
                      ELSE LC_CNUH = "".
              END.
          END.
         WHEN "4" THEN DO:
              IF AGTPYR.SL_Code = "" 
              THEN LC_SLCN = "".
              ELSE DO:
                   FIND CHILD-BUFFER WHERE CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                                       AND CHILD-BUFFER.Agt_Code = AGTPYR.SL_Code
                                       AND CHILD-BUFFER.Level    = "3" NO-LOCK NO-ERROR.
                   IF AVAILABLE CHILD-BUFFER
                      THEN LC_SLCN = CHILD-BUFFER.CN_Code.
                      ELSE LC_SLCN = "".
              END.         
              IF AGTPYR.CN_Code = "" 
              THEN LC_SLUH = "".
              ELSE DO:
                   FIND CHILD-BUFFER WHERE CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                                       AND CHILD-BUFFER.Agt_Code = AGTPYR.CN_Code
                                       AND CHILD-BUFFER.Level    = "2" NO-LOCK NO-ERROR.
                   IF AVAILABLE CHILD-BUFFER
                      THEN LC_SLUH = CHILD-BUFFER.UH_Code.
                      ELSE LC_SLUH = "".
              END.
          END.
      END CASE.
   END.  
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CN-Leave MAIN-WIN 
PROCEDURE CN-Leave :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   IF AGTPYR.CN_Code = "" THEN DO:
      Assign LC_Consultant = ""
             LC_CNUH       = "".
             AGTPYR.UH_Code:SENSITIVE = yes.
      DISPLAY LC_Consultant.
      RETURN "".
   END.
   RUN lib\GetAName.p(AGTPYR.CN_Code, yes, OUTPUT LC_Consultant).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   DISPLAY AGTPYR.SL_Code
           LC_Salesman
           LC_Consultant
      WITH FRAME CHILD-UPDATE-FRAME.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.Agt_Code = AGTPYR.CN_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "Could Not Find Agent:" AGTPYR.CN_Code SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF MAIN-BUFFER.AgtGroup THEN DO:
       MESSAGE "Agent Cannot be a Group of Agents!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.

   IF LC_Action = "Add" THEN DO:
      FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGTPYR.CN_Code
                                AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                                AND CHILD-BUFFER.Is_Active
                                 NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHILD-BUFFER THEN
         {incl\MsgErr.i "AP0017"}
      IF CHILD-BUFFER.Level <> "2" THEN
         {incl\MsgErr.i "AP0009"}
   END.
   ELSE DO:
      FIND CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGTPYR.CN_Code
                          AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                          AND CHILD-BUFFER.Level    = "2"
                          AND CHILD-BUFFER.Is_Active NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHILD-BUFFER THEN
         {incl\MsgErr.i "AP0022"}
   END.


   Assign AGTPYR.UH_Code = CHILD-BUFFER.UH_Code
          LC_CNUH        = CHILD-BUFFER.UH_Code.
   IF AGTPYR.UH_Code <> "" THEN DO:
       RUN lib\GetAName.p(AGTPYR.UH_Code, yes, OUTPUT LC_UnitHead).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   END.
   DISPLAY AGTPYR.UH_Code
           LC_UnitHead
      WITH FRAME CHILD-UPDATE-FRAME.
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Deductible MAIN-WIN 
PROCEDURE Deductible :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DO WITH FRAME MAIN-UPDATE-FRAME:
        ASSIGN AGENTS.ComRegNum:VISIBLE = NOT AGENTS.Agt_Tax.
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
  DISPLAY LC_FullName LC_Pyramid LC_Salesman LC_Consultant LC_UnitHead 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE AGENTS THEN 
    DISPLAY AGENTS.Agt_Code AGENTS.PIN AGENTS.In_Date 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE AGTPYR THEN 
    DISPLAY AGTPYR.Pyr_ID AGTPYR.Level AGTPYR.Effective AGTPYR.Is_Active 
          AGTPYR.SL_Code AGTPYR.CN_Code AGTPYR.UH_Code 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE AGTPYR.Pyr_ID B_OK_CHILD B_Cancel_CHILD BN_First_Child BN_Prev_Child 
         BN_Next_Child BN_Last_Child B_HELP_CHILD 
      WITH FRAME CHILD-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-CHILD-UPDATE-FRAME}
  FRAME CHILD-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY LC_AgtCode LC_AccountExecutive LC_AccExecName LC_Type1 LC_Region1 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE AGENTS THEN 
    DISPLAY AGENTS.Agt_Bord AGENTS.Agt_Tax AGENTS.Agt_Status AGENTS.PIN 
          AGENTS.PaymentDays 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_Find B_ORDER B_Reports B_HELP Btn_Done 
         Bn_Portfolio Bn_Accounts Bn_Unpaid Bn_ComBord MAIN-BRW CHILD-BRW 
         Bn_RelAgents LC_AgtCode 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_AccExecutive LC_AccExecutiveName LC_Name LC_Recruit LC_Type 
          LC_Region LC_MrkLst LC_BordAgent CB_Status Bank_Name 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE AGENTS THEN 
    DISPLAY AGENTS.RnwOpt AGENTS.Agt_Code AGENTS.PIN AGENTS.In_Date 
          AGENTS.Recruit_Agt AGENTS.Agt_Type AGENTS.PaymentDays AGENTS.Agt_Area 
          AGENTS.Agt_MrkLst AGENTS.Agt_Tax AGENTS.NonLifePrem AGENTS.LifePrm 
          AGENTS.Agt_Bord AGENTS.Borderau_Agt AGENTS.Agt_Status 
          AGENTS.Last_Modified AGENTS.User_No AGENTS.LicDue AGENTS.CardDue 
          AGENTS.Registration AGENTS.BankNo AGENTS.ComRegNum AGENTS.ComType 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE AGENTS.RnwOpt LC_AccExecutive AGENTS.Agt_Code AGENTS.PIN 
         AGENTS.Recruit_Agt AGENTS.Agt_Type AGENTS.PaymentDays AGENTS.Agt_Area 
         AGENTS.Agt_MrkLst AGENTS.Agt_Tax AGENTS.NonLifePrem AGENTS.LifePrm 
         AGENTS.Agt_Bord AGENTS.Agt_Status B_OK_MAIN B_Cancel_MAIN 
         BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main B_HELP_MAIN 
         AGENTS.Registration AGENTS.BankNo CB_Status AGENTS.ComRegNum 
         AGENTS.ComType RECT-141 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Level-Value-Changed MAIN-WIN 
PROCEDURE Level-Value-Changed :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   CASE AGTPYR.Level:
        WHEN "1" THEN DO WITH FRAME CHILD-UPDATE-FRAME:
             Assign UH_Code = ""
                    CN_Code = ""
                    SL_Code = ""
                    LC_UnitHead = ""
                    LC_Consultant = ""
                    LC_Salesman = ""
                    UH_Code:SENSITIVE = yes
                    CN_Code:SENSITIVE = yes
                    SL_Code:SENSITIVE = yes.
         END.
        WHEN "2" THEN DO WITH FRAME CHILD-UPDATE-FRAME:
             Assign CN_Code = ""
                    SL_Code = ""
                    LC_Consultant = ""
                    LC_Salesman = ""
                    UH_Code:SENSITIVE = yes
                    CN_Code:SENSITIVE = yes
                    SL_Code:SENSITIVE = yes.
         END.
        WHEN "3" THEN DO WITH FRAME CHILD-UPDATE-FRAME:
             Assign SL_Code = ""
                    LC_Salesman = ""
                    UH_Code:SENSITIVE = yes
                    CN_Code:SENSITIVE = yes
                    SL_Code:SENSITIVE = yes.
         END.
        WHEN "4" THEN DO WITH FRAME CHILD-UPDATE-FRAME:
             Assign UH_Code:SENSITIVE = yes
                    CN_Code:SENSITIVE = yes
                    SL_Code:SENSITIVE = yes.
         END.
   END CASE.
   Assign AGTPYR.Effective = IF LC_Action = "Add" AND AGTPYR.Effective = ?
                                THEN TODAY ELSE AGTPYR.Effective.
   DISPLAY UH_Code
           LC_UnitHead
           CN_Code
           LC_Consultant
           SL_Code
           LC_Salesman
           AGTPYR.Effective
      WITH FRAME CHILD-UPDATE-FRAME.
END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PYR-Leave MAIN-WIN 
PROCEDURE PYR-Leave :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DEF VAR LC_Levels   AS CHAR NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR LL_Avail    AS LOG  NO-UNDO.
DEF VAR LC_LevDesc  AS CHAR NO-UNDO.
DEF VAR LC_LevList  AS CHAR NO-UNDO.
DEF VAR LL_Error    AS LOG  NO-UNDO.
DEF VAR LC_Error    AS CHAR NO-UNDO.

DEFINE BUFFER T-AGTPYR FOR AGTPYR.
DO WITH FRAME CHILD-UPDATE-FRAME:      
   FIND PYRAMID OF AGTPYR NO-LOCK NO-ERROR.
   IF AVAILABLE PYRAMID THEN DO:
      Assign LC_Pyramid = PYRAMID.Pyr_Name
             AGTPYR.Level:SENSITIVE = YES
             LC_Levels  = "1,2,3,4"
             LC_LevDesc = "Unit Head,Consultant,Salesman,Trainee"
             LL_Avail   = FALSE. 
      DISPLAY LC_Pyramid
         WITH FRAME CHILD-UPDATE-FRAME.
      /* To avoid duplications */
      DO i = 1 TO NUM-ENTRIES(LC_Levels):
          FIND CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGENTS.Agt_Code
                              AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                              AND CHILD-BUFFER.Level    = ENTRY(i, LC_Levels) NO-LOCK NO-ERROR.
          IF NOT AVAIL CHILD-BUFFER THEN DO:
              ASSIGN LL_WORK      = AGTPYR.Level:ENABLE(ENTRY(i, LC_LevDesc))
                     LL_Avail     = TRUE
                     AGTPYR.Level = ENTRY(i, LC_Levels).
          END.
          ELSE DO:
              ASSIGN LL_WORK    = AGTPYR.Level:DISABLE(ENTRY(i, LC_LevDesc))
                     LC_LevList = LC_LevList + MINIMUM(LC_LevList, ",") + ENTRY(i, LC_Levels).
          END.
      END.
      IF NOT LL_Avail THEN
          {incl\MsgErr.i "AP0001"}.

      /* To check if the selected agent is Unit Head/Consultant/Salesman of another agent */  
      IF NUM-ENTRIES(LC_LevList) > 0 THEN DO:
          DO i = 1 TO NUM-ENTRIES(LC_LevList):
              CASE ENTRY(i, LC_LevList):
                  WHEN "1" THEN DO:
                      FIND FIRST T-AGTPYR WHERE T-AGTPYR.Pyr_ID    = AGTPYR.Pyr_ID
                                            AND T-AGTPYR.Is_Active   /*Ask*/
                                            AND T-AGTPYR.UH_Code   = AGENTS.Agt_Code NO-LOCK NO-ERROR.
                      IF AVAIL T-AGTPYR THEN
                          ASSIGN LL_WORK  = AGTPYR.Level:DISABLE("Consultant")
                                 LL_WORK  = AGTPYR.Level:DISABLE("Salesman")
                                 LL_WORK  = AGTPYR.Level:DISABLE("Trainee")
                                 LC_Error = "Selected Agent is Unit Head of another agent."
                                 LL_Error = TRUE.
                  END.
                  WHEN "2" THEN DO:
                      FIND FIRST T-AGTPYR WHERE T-AGTPYR.Pyr_ID    = AGTPYR.Pyr_ID
                                            AND T-AGTPYR.Is_Active   
                                            AND T-AGTPYR.CN_Code   = AGENTS.Agt_Code NO-LOCK NO-ERROR.
                      IF AVAIL T-AGTPYR THEN 
                          ASSIGN LL_WORK      = AGTPYR.Level:DISABLE("Salesman")
                                 LL_WORK      = AGTPYR.Level:DISABLE("Trainee")
                                 LC_Error     = "Selected Agent is Consultant of another agent."
                                 LL_Error     = (IF LOOKUP("1", LC_LevList) > 0 THEN TRUE ELSE FALSE)
                                 AGTPYR.Level = (IF NOT LL_Error THEN "1" ELSE AGTPYR.Level). 

                  END.
                  WHEN "3" THEN DO:
                      FIND FIRST T-AGTPYR WHERE T-AGTPYR.Pyr_ID    = AGTPYR.Pyr_ID
                                            AND T-AGTPYR.Is_Active   
                                            AND T-AGTPYR.SL_Code   = AGENTS.Agt_Code NO-LOCK NO-ERROR.
                      IF AVAIL T-AGTPYR THEN 
                          ASSIGN LL_WORK      = AGTPYR.Level:DISABLE("Trainee")
                                 LC_Error     = "Selected Agent is Salesman of another agent."
                                 LL_Error     = (IF LOOKUP("1,2", LC_LevList) > 0 THEN TRUE ELSE FALSE)
                                 AGTPYR.Level = (IF LOOKUP("1", LC_LevList) > 0 THEN "2" ELSE "1").
                  END.
              END CASE.
              IF LL_Error THEN LEAVE.
          END.
      END.
      IF LL_Error THEN DO:
          /*{incl\MsgErr.i "AP0001"}.*/
          MESSAGE LC_Error VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
      END.

      /*FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGENTS.Agt_Code
                                AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                                 NO-LOCK NO-ERROR.
      IF AVAILABLE CHILD-BUFFER THEN DO WITH FRAME CHILD-UPDATE-FRAME:
         CASE CHILD-BUFFER.Level:
              WHEN "1" THEN
                   {incl\MsgErr.i "AP0001"}
              WHEN "2" THEN
                   Assign LL_WORK = AGTPYR.Level:ENABLE("Unit Head")
                          LL_WORK = AGTPYR.Level:DISABLE("Consultant")
                          LL_WORK = AGTPYR.Level:DISABLE("Salesman")
                          LL_WORK = AGTPYR.Level:DISABLE("Trainee")
                          AGTPYR.Level = "1".
              WHEN "3" THEN
                   Assign LL_WORK = AGTPYR.Level:ENABLE("Unit Head")
                          LL_WORK = AGTPYR.Level:ENABLE("Consultant")
                          LL_WORK = AGTPYR.Level:DISABLE("Salesman")
                          LL_WORK = AGTPYR.Level:DISABLE("Trainee")
                          AGTPYR.Level = "2".
              WHEN "4" THEN
                   Assign LL_WORK = AGTPYR.Level:ENABLE("Unit Head")
                          LL_WORK = AGTPYR.Level:ENABLE("Consultant")
                          LL_WORK = AGTPYR.Level:ENABLE("Salesman")
                          LL_WORK = AGTPYR.Level:DISABLE("Trainee")
                          AGTPYR.Level = "3".
              OTHERWISE
                   Assign LL_WORK = AGTPYR.Level:ENABLE("Unit Head")
                          LL_WORK = AGTPYR.Level:ENABLE("Consultant")
                          LL_WORK = AGTPYR.Level:ENABLE("Salesman")
                          LL_WORK = AGTPYR.Level:ENABLE("Trainee")
                          AGTPYR.Level = "4".
         END CASE.
      END.
      ELSE DO WITH FRAME CHILD-UPDATE-FRAME:
         Assign LL_WORK = AGTPYR.Level:ENABLE("Unit Head")
                LL_WORK = AGTPYR.Level:ENABLE("Consultant")
                LL_WORK = AGTPYR.Level:ENABLE("Salesman")
                LL_WORK = AGTPYR.Level:ENABLE("Trainee")
                AGTPYR.Level = "4".
      END.   */
      DISPLAY AGTPYR.Level
         WITH FRAME CHILD-UPDATE-FRAME.       
   END.
   ELSE RETURN "HELP".
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SL-Leave MAIN-WIN 
PROCEDURE SL-Leave :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   IF AGTPYR.SL_Code = "" THEN DO:
      Assign LC_Salesman = ""
             LC_SLCN     = ""
             LC_SLUH     = "".
      DISPLAY LC_Salesman.
      RETURN "".
   END.
   RUN lib\GetAName.p(AGTPYR.SL_Code, yes, OUTPUT LC_Salesman).
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   DISPLAY LC_Salesman.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.Agt_Code = AGTPYR.SL_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "Could Not Find Agent:" AGTPYR.SL_Code SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF MAIN-BUFFER.AgtGroup THEN DO:
       MESSAGE "Agent Cannot be a Group of Agents!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   IF LC_Action = "Add" THEN DO:
      FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGTPYR.SL_Code
                                AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                                AND CHILD-BUFFER.Is_Active
                                 NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHILD-BUFFER THEN
         {incl\MsgErr.i "AP0016"}
      IF CHILD-BUFFER.Level <> "3" THEN
         {incl\MsgErr.i "AP0008"}
   END.
   ELSE DO:
      FIND CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGTPYR.SL_Code
                          AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                          AND CHILD-BUFFER.Level    = "3"
                          AND CHILD-BUFFER.Is_Active NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHILD-BUFFER THEN
         {incl\MsgErr.i "AP0021"}
   END.
   Assign AGTPYR.CN_Code = CHILD-BUFFER.CN_Code
          LC_SLCN        = CHILD-BUFFER.CN_Code
          AGTPYR.UH_Code = CHILD-BUFFER.UH_Code
          LC_SLUH        = CHILD-BUFFER.UH_Code.
   IF AGTPYR.CN_Code <> "" THEN DO:
      RUN lib\GetAName.p(AGTPYR.CN_Code, yes, OUTPUT LC_Consultant).
      IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   END.
   ELSE LC_Consultant = "".
   IF AGTPYR.UH_Code <> "" THEN DO:
       RUN lib\GetAName.p(AGTPYR.UH_Code, yes, OUTPUT LC_UnitHead).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   END.
   DISPLAY AGTPYR.CN_Code
           LC_Consultant
           AGTPYR.UH_Code
           LC_UnitHead
      WITH FRAME CHILD-UPDATE-FRAME.  
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UH-Leave MAIN-WIN 
PROCEDURE UH-Leave :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO WITH FRAME CHILD-UPDATE-FRAME:
   RUN lib\GetAName.p(AGTPYR.UH_Code, yes, OUTPUT LC_UnitHead).
   IF RETURN-VALUE ="ERROR" THEN RETURN "ERROR".
   DISPLAY AGTPYR.CN_Code
           LC_Consultant
           AGTPYR.SL_Code
           LC_Salesman
           LC_UnitHead
      WITH FRAME CHILD-UPDATE-FRAME.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.Agt_Code = AGTPYR.UH_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "Could Not Find Agent:" AGTPYR.UH_Code SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF MAIN-BUFFER.AgtGroup THEN DO:
       MESSAGE "Agent Cannot be a Group of Agents!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   FIND CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGTPYR.UH_Code
                       AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                       AND CHILD-BUFFER.Level    = "1"
                       AND CHILD-BUFFER.Is_Active NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHILD-BUFFER THEN
      {incl\MsgErr.i "AP0022"}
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
  Parameters: <none>
       Notes: In case you wish to add a new Button then insert the
              following lines:

              IF (LC_FOCUS = "M" AND
                  MAIN-BRW:NUM-ITERATIONS  IN FRAME MAIN-FRAME > 0) OR
                 (LC_FOCUS = "C" AND 
                  CHILD-BRW:NUM-ITERATIONS IN FRAME MAIN-FRAME > 0) THEN
                 ASSIGN B_xxxx:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_xxxx:PRIVATE-DATA) = "1")
                        B_yyyy:SENSITIVE = yes AND 
                                           (ENTRY(Pos,B_yyyy:PRIVATE-DATA) = "1")
                        etc... .
              ELSE
                 ASSIGN B_xxxx:SENSITIVE = no
                        B_yyyy:SENSITIVE = no
                        etc... .

              where B_xxxx and B_yyyy are new Button Names that will be SENSITIVE
              if the relative Browse contains any record, otherwise it will not.
--------------------------------------------------------------------------------*/

  {incl\TM-IPUBt.i}
      ASSIGN Bn_RelAgents:SENSITIVE = (LC_Focus = "C" AND AVAIL AGTPYR).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

