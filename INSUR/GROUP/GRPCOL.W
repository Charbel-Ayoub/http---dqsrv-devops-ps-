&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\group\grpcol.w
      PURPOSE:  Maintain Group Bordereau Columns
   PARAMETERS:  Input        GROUP-RECID
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE DIR              

&SCOPED-DEFINE MODULE           GRPCOL
&SCOPED-DEFINE MAIN-TABLE       GRPCOL
&SCOPED-DEFINE MAIN-KEY         GRPCOL.Col_No
&SCOPED-DEFINE MAIN-KEY1        
&SCOPED-DEFINE MAIN-LOG         GROUPS.Group_ID + "-" + STRING(GRPCOL.Col_No)
&SCOPED-DEFINE MAIN-WHERE       WHERE GRPCOL.Grp_SerNo = GROUPS.Grp_SerNo
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     GRPCOL.Grp_SerNo LC_GroupID1 LC_GroupName1 LC_Cover
/*GRPSUB.Grp_Serno */
 
/* &SCOPED-DEFINE BUTTONS-2     */
/*&SCOPED-DEFINE BUT2-LIST      */
&SCOPED-DEFINE MKL              {&MAIN-KEY} 
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no 
/*&SCOPED-DEFINE M-ANXT-P         used in case of Add  */
&SCOPED-DEFINE M-NXT-P          Col_Desc[1]
&SCOPED-DEFINE M-DEL-MSG        "Group ID: " + GROUPS.GRoup_ID SKIP ~
                                " Column#: " + STRING(GRPCOL.Col_No) SKIP(1) ~
                                "Proceed with DELETE"

&SCOPED-DEFINE MAIN-VALIDATE    insur\group\grpcol.vld
/* &SCOPED-DEFINE MANDATORY-LIST   */
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST        GRPCOL.Col_No
/*&SCOPED-DEFINE RETURN-LIST    */


/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER GROUP-RECID AS RECID.
&ELSE
DO:
   DEF VAR GROUP-RECID AS RECID NO-UNDO.
   FIND GROUPS WHERE GROUPS.Grp_SerNo = 4 NO-LOCK NO-ERROR.
   IF AVAILABLE GROUPS THEN GROUP-RECID = RECID(GROUPS).
                       ELSE GROUP-RECID = ?.
END.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR LI_GrpSerial    AS INT    NO-UNDO.
DEF VAR GRPCVR-REC      AS RECID  NO-UNDO.

DEF BUFFER B-GRPCVR FOR GRPCVR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CVR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GRPCVR GBOPTION GBENEFIT GRPCOL

/* Definitions for BROWSE CVR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-CVR-BRW GRPCVR.GCV_BnfID GRPCVR.GCV_OptID ~
GBENEFIT.GB_EngDesc +  " "  + GBOPTION.GB_OptEng 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CVR-BRW 
&Scoped-define QUERY-STRING-CVR-BRW FOR EACH GRPCVR ~
      WHERE GRPCVR.Grp_Serial = LI_GrpSerial ~
 AND GRPCVR.Col_no = GRPCOL.COl_no NO-LOCK, ~
      EACH GBOPTION WHERE GBOPTION.GB_Minor = GRPCVR.GCV_BnfID ~
  AND GBOPTION.GB_OptID = GRPCVR.GCV_OptID NO-LOCK, ~
      EACH GBENEFIT OF GBOPTION NO-LOCK
&Scoped-define OPEN-QUERY-CVR-BRW OPEN QUERY CVR-BRW FOR EACH GRPCVR ~
      WHERE GRPCVR.Grp_Serial = LI_GrpSerial ~
 AND GRPCVR.Col_no = GRPCOL.COl_no NO-LOCK, ~
      EACH GBOPTION WHERE GBOPTION.GB_Minor = GRPCVR.GCV_BnfID ~
  AND GBOPTION.GB_OptID = GRPCVR.GCV_OptID NO-LOCK, ~
      EACH GBENEFIT OF GBOPTION NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CVR-BRW GRPCVR GBOPTION GBENEFIT
&Scoped-define FIRST-TABLE-IN-QUERY-CVR-BRW GRPCVR
&Scoped-define SECOND-TABLE-IN-QUERY-CVR-BRW GBOPTION
&Scoped-define THIRD-TABLE-IN-QUERY-CVR-BRW GBENEFIT


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GRPCOL.Col_No ~
IF (GRPCOL.Col_No = 0) THEN ("") ELSE (ENTRY (Integer(GRPCOL.Col_Type),"Premium(s),Cover Sum Insured,Basic Sum Insured,Rate/mil")) ~
GRPCOL.Col_Cover 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH GRPCOL ~
      WHERE GRPCOL.Grp_SerNo = GROUPS.Grp_Serno NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GRPCOL ~
      WHERE GRPCOL.Grp_SerNo = GROUPS.Grp_Serno NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GRPCOL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GRPCOL


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GRPCOL.Col_Medical 
&Scoped-define ENABLED-TABLES GRPCOL
&Scoped-define FIRST-ENABLED-TABLE GRPCOL
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW Bn_MoveUp Bn_MoveDown Bn_Renumber ~
Bn_MoveTo CVR-BRW RECT-36 
&Scoped-Define DISPLAYED-FIELDS GRPCOL.Col_Desc[1] GRPCOL.Col_Desc[2] ~
GRPCOL.Col_Desc[3] GRPCOL.Col_Medical 
&Scoped-define DISPLAYED-TABLES GRPCOL
&Scoped-define FIRST-DISPLAYED-TABLE GRPCOL
&Scoped-Define DISPLAYED-OBJECTS LC_GROUPID LC_GroupName ORDER-FILL 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_GROUPID LC_GroupName GRPCOL.Col_Desc[1] ~
GRPCOL.Col_Desc[2] GRPCOL.Col_Desc[3] GRPCOL.Col_Medical ORDER-FILL 
&Scoped-define List-2 GRPCOL.Col_Type GRPCOL.Col_Desc[1] GRPCOL.Col_Desc[2] ~
GRPCOL.Col_Desc[3] GRPCOL.Col_Medical GRPCOL.Col_Cover 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_MoveDown 
     LABEL "Move Down" 
     SIZE 14.2 BY 1.14 TOOLTIP "Move Column Down"
     FONT 4.

DEFINE BUTTON Bn_MoveTo 
     LABEL "Move Benefit to Premium Column..." 
     SIZE 35.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_MoveUp 
     LABEL "Move Up" 
     SIZE 14.2 BY 1.14 TOOLTIP "Move Column Up"
     FONT 4.

DEFINE BUTTON Bn_Renumber 
     LABEL "Renumber" 
     SIZE 14.2 BY 1.14 TOOLTIP "Renumber Columns"
     FONT 4.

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

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38.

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

DEFINE VARIABLE LC_GROUPID AS CHARACTER FORMAT "X(12)":U 
     VIEW-AS FILL-IN 
     SIZE 26 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_GroupName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 84.8 BY 1.05 TOOLTIP "Group Policy Holder"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 2.8 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.2 BY 2.67.

DEFINE RECTANGLE RECT-36
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 21 BY 4.62 TOOLTIP "This is how Column will Print"
     BGCOLOR 7 .

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.4 BY 1.86.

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

DEFINE VARIABLE LC_Cover AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN 
     SIZE 57.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GroupID1 AS CHARACTER FORMAT "X(12)":U 
     LABEL "Group ID" 
     VIEW-AS FILL-IN 
     SIZE 21.8 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_GroupName1 AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN 
     SIZE 84.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.4 BY 2.81.

DEFINE RECTANGLE RECT-35
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 26.8 BY 5.52
     BGCOLOR 7 .

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.8 BY 1.86.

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
DEFINE QUERY CVR-BRW FOR 
      GRPCVR, 
      GBOPTION, 
      GBENEFIT SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      GRPCOL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CVR-BRW MAIN-WIN _STRUCTURED
  QUERY CVR-BRW NO-LOCK DISPLAY
      GRPCVR.GCV_BnfID FORMAT "XX":U COLUMN-FGCOLOR 4
      GRPCVR.GCV_OptID FORMAT "X(2)":U COLUMN-FGCOLOR 4
      GBENEFIT.GB_EngDesc +  " "  + GBOPTION.GB_OptEng COLUMN-LABEL "Coverages Premiums Added to Selected Column" FORMAT "X(65)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 86.8 BY 5.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GRPCOL.Col_No FORMAT ">>":U COLUMN-FGCOLOR 4
      IF (GRPCOL.Col_No = 0) THEN ("") ELSE (ENTRY (Integer(GRPCOL.Col_Type),"Premium(s),Cover Sum Insured,Basic Sum Insured,Rate/mil")) COLUMN-LABEL "Contents" FORMAT "X(30)":U
            COLUMN-FONT 4
      GRPCOL.Col_Cover COLUMN-LABEL "Cover" FORMAT "XX.XX":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 50.2 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Defined Bordereau Premium Columns".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_GroupID1 AT ROW 1.52 COL 12.6 COLON-ALIGNED
     GRPCOL.Grp_SerNo AT ROW 1.57 COL 70.6 COLON-ALIGNED
          LABEL "Group S/n"
          VIEW-AS FILL-IN 
          SIZE 16 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_GroupName1 AT ROW 2.71 COL 2 COLON-ALIGNED NO-LABEL
     GRPCOL.Col_No AT ROW 4.19 COL 28.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Report Column no"
          VIEW-AS FILL-IN 
          SIZE 5.4 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     GRPCOL.Col_Type AT ROW 4.33 COL 65.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Premium(s)", "1":U,
"Cover Sum Insured", "2":U,
"Basic Sum Insured", "3":U,
"Rate/mil", "4":U
          SIZE 22.8 BY 3.43 TOOLTIP "Column Contents"
          FGCOLOR 4 FONT 4
     GRPCOL.Col_Desc[1] AT ROW 7.67 COL 31.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GRPCOL.Col_Desc[2] AT ROW 8.71 COL 31.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GRPCOL.Col_Desc[3] AT ROW 9.76 COL 31.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 22.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GRPCOL.Col_Medical AT ROW 9.95 COL 65.8
          LABEL "Medical Premiums"
          VIEW-AS TOGGLE-BOX
          SIZE 21.2 BY .86
          FGCOLOR 1 FONT 4
     GRPCOL.Col_Cover AT ROW 11.57 COL 20.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 8.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Cover AT ROW 11.57 COL 29.2 COLON-ALIGNED NO-LABEL
     B_OK_MAIN AT ROW 16.14 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 16.14 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 16.14 COL 60.2
     BN_Prev_Main AT ROW 16.14 COL 65.8
     BN_Next_Main AT ROW 16.14 COL 71.4
     BN_Last_Main AT ROW 16.14 COL 77
     B_HELP_MAIN AT ROW 16.14 COL 83.6 HELP
          "Help"
     RECT-16 AT ROW 1.24 COL 2.2
     RECT-35 AT ROW 5.76 COL 31.2
     RECT-8 AT ROW 15.91 COL 2
     "Contents:" VIEW-AS TEXT
          SIZE 10.8 BY .67 AT ROW 4.38 COL 54.4
     "Column Header" VIEW-AS TEXT
          SIZE 17.4 BY .71 AT ROW 6.05 COL 35.4
          BGCOLOR 7 FGCOLOR 11 
     "Description" VIEW-AS TEXT
          SIZE 13.8 BY .71 AT ROW 6.76 COL 37.4
          BGCOLOR 7 FGCOLOR 11 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 91.2 BY 18.1
         FONT 8
         TITLE "Premiums Column Header":L.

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
         AT COL 13 ROW 3.33
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.62 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.62 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.62 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.62 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.62 COL 66.8 HELP
          "Change Order"
     B_Reports AT ROW 1.62 COL 72.4 HELP
          "Generate Reports"
     B_HELP AT ROW 1.62 COL 78 HELP
          "Help"
     Btn_Done AT ROW 1.62 COL 83.6 HELP
          "Exit this Process"
     LC_GROUPID AT ROW 3.67 COL 39.6 COLON-ALIGNED NO-LABEL
     LC_GroupName AT ROW 4.81 COL 2.4 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 6.29 COL 2.6 HELP
          "Select Header Column"
     Bn_MoveUp AT ROW 6.29 COL 53.4 HELP
          "Move Column Up"
     Bn_MoveDown AT ROW 7.57 COL 53.4 HELP
          "Move Column Down"
     GRPCOL.Col_Desc[1] AT ROW 7.81 COL 66.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 20 BY .91
          BGCOLOR 7 FGCOLOR 15 FONT 4
     GRPCOL.Col_Desc[2] AT ROW 8.71 COL 66.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 20 BY .91
          BGCOLOR 7 FGCOLOR 15 FONT 4
     Bn_Renumber AT ROW 8.86 COL 53.4 HELP
          "Renumber Columns"
     GRPCOL.Col_Desc[3] AT ROW 9.62 COL 66.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 20 BY .91
          BGCOLOR 7 FGCOLOR 15 FONT 4
     GRPCOL.Col_Medical AT ROW 11.1 COL 53.6
          LABEL "Medical Premiums"
          VIEW-AS TOGGLE-BOX
          SIZE 21.6 BY .86
          FGCOLOR 4 FONT 4
     Bn_MoveTo AT ROW 12.14 COL 53.6 HELP
          "Move Selected Coverage to another Column"
     CVR-BRW AT ROW 13.43 COL 2.6 HELP
          "Column Premiums Coverages"
     ORDER-FILL AT ROW 3.67 COL 84.2 COLON-ALIGNED NO-LABEL
     RECT-14 AT ROW 3.43 COL 2.6
     TOOLBAR-RECT AT ROW 1.29 COL 2.4
     RECT-36 AT ROW 6.24 COL 68.2
     "Column Headers for Group:" VIEW-AS TEXT
          SIZE 36.6 BY 1.05 AT ROW 3.67 COL 4.4
          FGCOLOR 1 FONT 23
     "Column Header" VIEW-AS TEXT
          SIZE 17 BY .71 AT ROW 6.38 COL 69.2
          BGCOLOR 7 FGCOLOR 11 
     "Description" VIEW-AS TEXT
          SIZE 13.8 BY .71 AT ROW 7.05 COL 70.4
          BGCOLOR 7 FGCOLOR 11 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 91.2 BY 18.1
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
         TITLE              = "Group Policy Premium Columns"
         COLUMN             = 27.6
         ROW                = 4.33
         HEIGHT             = 18.1
         WIDTH              = 91.2
         MAX-HEIGHT         = 18.1
         MAX-WIDTH          = 107
         VIRTUAL-HEIGHT     = 18.1
         VIRTUAL-WIDTH      = 107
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
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_GroupName MAIN-FRAME */
/* BROWSE-TAB CVR-BRW Bn_MoveTo MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GRPCOL-MAIN".

/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[3] IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX GRPCOL.Col_Medical IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN LC_GROUPID IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_GroupName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE TOOLBAR-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME MAIN-UPDATE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-UPDATE-FRAME:HIDDEN           = TRUE
       FRAME MAIN-UPDATE-FRAME:SENSITIVE        = FALSE
       FRAME MAIN-UPDATE-FRAME:RESIZABLE        = TRUE.

ASSIGN 
       B_HELP_MAIN:PRIVATE-DATA IN FRAME MAIN-UPDATE-FRAME     = 
                "GRPCOL-FORM".

/* SETTINGS FOR FILL-IN GRPCOL.Col_Cover IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[1] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[2] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GRPCOL.Col_Desc[3] IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX GRPCOL.Col_Medical IN FRAME MAIN-UPDATE-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN GRPCOL.Col_No IN FRAME MAIN-UPDATE-FRAME
   EXP-LABEL                                                            */
/* SETTINGS FOR RADIO-SET GRPCOL.Col_Type IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GRPCOL.Grp_SerNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_Cover IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GroupID1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GroupName1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-35 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME ORDER-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME ORDER-FRAME:HIDDEN           = TRUE
       FRAME ORDER-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Help_ORDER:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "SET-ORDER".

ASSIGN 
       ORDER-RADIO:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9501".

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME ORDER-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       USE_PRIMARY:PRIVATE-DATA IN FRAME ORDER-FRAME     = 
                "HELP-MSG:GN9502".

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CVR-BRW
/* Query rebuild information for BROWSE CVR-BRW
     _TblList          = "ims.GRPCVR,ims.GBOPTION WHERE ims.GRPCVR ...,ims.GBENEFIT OF ims.GBOPTION"
     _Options          = "NO-LOCK"
     _Where[1]         = "GRPCVR.Grp_Serial = LI_GrpSerial
 AND GRPCVR.Col_no = GRPCOL.COl_no"
     _JoinCode[2]      = "GBOPTION.GB_Minor = GRPCVR.GCV_BnfID
  AND GBOPTION.GB_OptID = GRPCVR.GCV_OptID"
     _FldNameList[1]   > ims.GRPCVR.GCV_BnfID
"GRPCVR.GCV_BnfID" ? ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.GRPCVR.GCV_OptID
"GRPCVR.GCV_OptID" ? ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"GBENEFIT.GB_EngDesc +  "" ""  + GBOPTION.GB_OptEng" "Coverages Premiums Added to Selected Column" "X(65)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CVR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GRPCOL"
     _Options          = "NO-LOCK"
     _Where[1]         = "GRPCOL.Grp_SerNo = GROUPS.Grp_Serno"
     _FldNameList[1]   > ims.GRPCOL.Col_No
"GRPCOL.Col_No" ? ">>" "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF (GRPCOL.Col_No = 0) THEN ("""") ELSE (ENTRY (Integer(GRPCOL.Col_Type),""Premium(s),Cover Sum Insured,Basic Sum Insured,Rate/mil""))" "Contents" "X(30)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.GRPCOL.Col_Cover
"GRPCOL.Col_Cover" "Cover" "XX.XX" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Premiums Column Header */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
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


&Scoped-define SELF-NAME BN_Last_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Last_Main MAIN-WIN
ON CHOOSE OF BN_Last_Main IN FRAME MAIN-UPDATE-FRAME /* Last */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_MoveDown
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MoveDown MAIN-WIN
ON CHOOSE OF Bn_MoveDown IN FRAME MAIN-FRAME /* Move Down */
DO:
   DEF VAR LI_Saved AS INT   NO-UNDO.
   DEF VAR LR_Recid AS RECID NO-UNDO.
   
   FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Grp_SerNo = GROUPS.Grp_SerNo
                            AND MAIN-BUFFER.Col_No    > GRPCOL.Col_No 
                             NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN RETURN NO-APPLY.
   IF MAIN-BUFFER.Col_No = GRPCOL.Col_No THEN DO:
      MESSAGE "This is the very Last Column" SKIP
              "you may not move it further down!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LR_Recid = RECID(MAIN-BUFFER).
   DO TRANSACTION
      ON ENDKEY UNDO, RETURN NO-APPLY
      ON ERROR  UNDO, RETURN NO-APPLY
      ON STOP   UNDO, RETURN NO-APPLY
      ON QUIT   UNDO, RETURN NO-APPLY:
      FIND GRPCOL WHERE RECID(GRPCOL) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE GRPCOL THEN DO:
         MESSAGE "Someone else is Locking the same" SKIP
                 "Record, Please Try Later!"
            VIEW-AS ALERT-BOX ERROR.
         UNDO, RETURN NO-APPLY.
      END.
      ASSIGN LI_Saved      = GRPCOL.Col_No
             GRPCOL.Col_No = 100 + MAIN-BUFFER.Col_No.
      IF GRPCOL.Col_Type = "1" THEN DO:    /* Premium Column */
         FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                           AND GRPCVR.Col_no     = LI_Saved NO-LOCK:
             FIND B-GRPCVR WHERE RECID(B-GRPCVR) = RECID(GRPCVR)
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-GRPCVR THEN DO:
                MESSAGE "Someone else is Locking Required" SKIP
                        "Resources, Please Try Later!"
                   VIEW-AS ALERT-BOX ERROR.
                UNDO, RETURN NO-APPLY.
             END.
             ASSIGN B-GRPCVR.Col_no = GRPCOL.Col_No.
         END.
      END.
      FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = LR_Recid 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "Someone else is Locking Required" SKIP
                 "Resources, Please Try Later!"
            VIEW-AS ALERT-BOX ERROR.
         UNDO, RETURN NO-APPLY.
      END.

      IF MAIN-BUFFER.Col_Type = "1" THEN DO:    /* Premium Column */
         FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                           AND GRPCVR.Col_no     = MAIN-BUFFER.Col_No NO-LOCK:
             FIND B-GRPCVR WHERE RECID(B-GRPCVR) = RECID(GRPCVR)
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-GRPCVR THEN DO:
                MESSAGE "Someone else is Locking Required" SKIP
                        "Resources, Please Try Later!"
                   VIEW-AS ALERT-BOX ERROR.
                UNDO, RETURN NO-APPLY.
             END.
             ASSIGN B-GRPCVR.Col_no = LI_Saved.
         END.
      END.
      ASSIGN MAIN-BUFFER.Col_No = LI_Saved.

      FIND GRPCOL WHERE RECID(GRPCOL) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF GRPCOL.Col_Type = "1" THEN DO:    /* Premium Column */
         FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                           AND GRPCVR.Col_no     = GRPCOL.Col_No NO-LOCK:
             FIND B-GRPCVR WHERE RECID(B-GRPCVR) = RECID(GRPCVR)
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-GRPCVR THEN DO:
                MESSAGE "Someone else is Locking Required" SKIP
                        "Resources, Please Try Later!"
                   VIEW-AS ALERT-BOX ERROR.
                UNDO, RETURN NO-APPLY.
             END.
             ASSIGN B-GRPCVR.Col_no = GRPCOL.Col_No - 100.
         END.
      END.
      ASSIGN GRPCOL.Col_No = GRPCOL.Col_No - 100.

   END.
   RUN Open_Query.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_MoveTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MoveTo MAIN-WIN
ON CHOOSE OF Bn_MoveTo IN FRAME MAIN-FRAME /* Move Benefit to Premium Column... */
DO:
   RUN MoveCover.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_MoveUp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_MoveUp MAIN-WIN
ON CHOOSE OF Bn_MoveUp IN FRAME MAIN-FRAME /* Move Up */
DO:
   DEF VAR LI_Saved AS INT   NO-UNDO.
   DEF VAR LR_Recid AS RECID NO-UNDO.
   
   FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.Grp_SerNo = GROUPS.Grp_SerNo
                            AND MAIN-BUFFER.Col_No   < GRPCOL.Col_No 
                             NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN RETURN NO-APPLY.
   IF MAIN-BUFFER.Col_No = GRPCOL.Col_No OR
      MAIN-BUFFER.COl_No = 0 THEN DO:
      MESSAGE "This is the very First Column" SKIP
              "you may not move it further up!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LR_Recid = RECID(MAIN-BUFFER).
   DO TRANSACTION
      ON ENDKEY UNDO, RETURN NO-APPLY
      ON ERROR  UNDO, RETURN NO-APPLY
      ON STOP   UNDO, RETURN NO-APPLY
      ON QUIT   UNDO, RETURN NO-APPLY:
      FIND GRPCOL WHERE RECID(GRPCOL) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE GRPCOL THEN DO:
         MESSAGE "Someone else is Locking the same" SKIP
                 "Record, Please Try Later!"
            VIEW-AS ALERT-BOX ERROR.
         UNDO, RETURN NO-APPLY.
      END.
      ASSIGN LI_Saved      = GRPCOL.Col_No
             GRPCOL.Col_No = 100 + MAIN-BUFFER.Col_No.
      IF GRPCOL.Col_Type = "1" THEN DO:    /* Premium Column */
         FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                           AND GRPCVR.Col_no     = LI_Saved NO-LOCK:
             FIND B-GRPCVR WHERE RECID(B-GRPCVR) = RECID(GRPCVR)
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-GRPCVR THEN DO:
                MESSAGE "Someone else is Locking Required" SKIP
                        "Resources, Please Try Later!"
                   VIEW-AS ALERT-BOX ERROR.
                UNDO, RETURN NO-APPLY.
             END.
             ASSIGN B-GRPCVR.Col_no = GRPCOL.Col_No.
         END.
      END.
      FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = LR_Recid 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "Someone else is Locking Required" SKIP
                 "Resources, Please Try Later!"
            VIEW-AS ALERT-BOX ERROR.
         UNDO, RETURN NO-APPLY.
      END.
      
      IF MAIN-BUFFER.Col_Type = "1" THEN DO:    /* Premium Column */
         FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                           AND GRPCVR.Col_no     = MAIN-BUFFER.Col_No NO-LOCK:
             FIND B-GRPCVR WHERE RECID(B-GRPCVR) = RECID(GRPCVR)
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-GRPCVR THEN DO:
                MESSAGE "Someone else is Locking Required" SKIP
                        "Resources, Please Try Later!"
                   VIEW-AS ALERT-BOX ERROR.
                UNDO, RETURN NO-APPLY.
             END.
             ASSIGN B-GRPCVR.Col_no = LI_Saved.
         END.
      END.
      ASSIGN MAIN-BUFFER.Col_No = LI_Saved.
      
      FIND GRPCOL WHERE RECID(GRPCOL) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF GRPCOL.Col_Type = "1" THEN DO:    /* Premium Column */
         FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                           AND GRPCVR.Col_no     = GRPCOL.Col_No NO-LOCK:
             FIND B-GRPCVR WHERE RECID(B-GRPCVR) = RECID(GRPCVR)
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-GRPCVR THEN DO:
                MESSAGE "Someone else is Locking Required" SKIP
                        "Resources, Please Try Later!"
                   VIEW-AS ALERT-BOX ERROR.
                UNDO, RETURN NO-APPLY.
             END.
             ASSIGN B-GRPCVR.Col_no = GRPCOL.Col_No - 100.
         END.
      END.
      ASSIGN GRPCOL.Col_No = GRPCOL.Col_No - 100.   
   
   END.
   RUN Open_Query.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define SELF-NAME BN_Prev_Main
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BN_Prev_Main MAIN-WIN
ON CHOOSE OF BN_Prev_Main IN FRAME MAIN-UPDATE-FRAME /* Previous */
DO:
   {incl\OnBNavig.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Bn_Renumber
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Renumber MAIN-WIN
ON CHOOSE OF Bn_Renumber IN FRAME MAIN-FRAME /* Renumber */
DO:
   DEF VAR LI_Saved AS INT   NO-UNDO.
   DEF VAR LR_Recid AS RECID NO-UNDO.
   ASSIGN LI_Work = 0.
   FOR EACH GRPCOL WHERE GRPCOL.Grp_SerNo = GROUPS.Grp_SerNo
                     AND GRPCOL.Col_No    > 0 
                     AND GRPCOL.Col_No    < 100 NO-LOCK:
       FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = RECID(GRPCOL)
                        EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE MAIN-BUFFER THEN DO:
          MESSAGE "Someone else is Locking Required" SKIP
                  "Resources, Please Try Later!"                  
             VIEW-AS ALERT-BOX ERROR.
          UNDO, RETURN NO-APPLY.
       END.
       ASSIGN LI_Saved = GRPCOL.Col_No
              LI_Work  = LI_Work + 2.
              MAIN-BUFFER.Col_No = 100 + LI_Work.
       IF GRPCOL.Col_Type = "1" THEN DO:
          FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                            AND GRPCVR.Col_no     = LI_Saved NO-LOCK:
              FIND B-GRPCVR WHERE RECID(B-GRPCVR) = RECID(GRPCVR)
                            EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
              IF NOT AVAILABLE B-GRPCVR THEN DO:
                 MESSAGE "Someone else is Locking Required" SKIP
                         "Resources, Please Try Later!"                  
                    VIEW-AS ALERT-BOX ERROR.
                   UNDO, RETURN NO-APPLY.
              END.
              ASSIGN B-GRPCVR.Col_no = MAIN-BUFFER.Col_No.
          END.
       END.
   END.

   FOR EACH GRPCOL WHERE GRPCOL.Grp_SerNo = GROUPS.Grp_SerNo
                     AND GRPCOL.Col_No    > 100 NO-LOCK:
       FIND MAIN-BUFFER WHERE RECID(MAIN-BUFFER) = RECID(GRPCOL)
                        EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE MAIN-BUFFER THEN DO:
          MESSAGE "Someone else is Locking Required" SKIP
                  "Resources, Please Try Later!"                  
             VIEW-AS ALERT-BOX ERROR.
          UNDO, RETURN NO-APPLY.
       END.
       ASSIGN LI_Saved = GRPCOL.Col_No
              MAIN-BUFFER.Col_No = MAIN-BUFFER.Col_No - 100.
       IF GRPCOL.Col_Type = "1" THEN DO:
          FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                            AND GRPCVR.Col_no     = LI_Saved NO-LOCK:
              FIND B-GRPCVR WHERE RECID(B-GRPCVR) = RECID(GRPCVR)
                            EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
              IF NOT AVAILABLE B-GRPCVR THEN DO:
                 MESSAGE "Someone else is Locking Required" SKIP
                         "Resources, Please Try Later!"                  
                    VIEW-AS ALERT-BOX ERROR.
                   UNDO, RETURN NO-APPLY.
              END.
              ASSIGN B-GRPCVR.Col_no = MAIN-BUFFER.Col_No.
          END.
       END.
   END.

   RUN Open_Query.
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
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
   {incl\TM-Add.i}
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


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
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


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME B_OK_MAIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK_MAIN MAIN-WIN
ON CHOOSE OF B_OK_MAIN IN FRAME MAIN-UPDATE-FRAME /* OK */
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
&Scoped-define SELF-NAME GRPCOL.Col_Cover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPCOL.Col_Cover MAIN-WIN
ON HELP OF GRPCOL.Col_Cover IN FRAME MAIN-UPDATE-FRAME /* Coverage */
DO:
   &SCOPED-DEFINE DESC-FIELD   LC_Cover
   &SCOPED-DEFINE DISPLAY-MSG  no
   {incl\FldHelp.i "help\GrpCvr.w (GRPPOL.Grp_Serial, False, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
   &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPCOL.Col_Cover MAIN-WIN
ON LEAVE OF GRPCOL.Col_Cover IN FRAME MAIN-UPDATE-FRAME /* Coverage */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <> "" THEN DO:
      RUN PRE-MAIN-DISPLAY.
      IF SUBSTR(LC_Cover,1,2) = "**" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
   END.
   ELSE
      LC_Cover = "".
   DISPLAY LC_Cover
      WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GRPCOL.Col_Desc[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPCOL.Col_Desc[1] MAIN-WIN
ON ENTRY OF GRPCOL.Col_Desc[1] IN FRAME MAIN-UPDATE-FRAME /* Description[1] */
DO:
   IF LC_Action = "Edit" THEN 
      APPLY "VALUE-CHANGED" TO GRPCOL.Col_Type.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME GRPCOL.Col_Medical
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPCOL.Col_Medical MAIN-WIN
ON VALUE-CHANGED OF GRPCOL.Col_Medical IN FRAME MAIN-FRAME /* Medical Premiums */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GRPCOL.Col_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPCOL.Col_No MAIN-WIN
ON ENTRY OF GRPCOL.Col_No IN FRAME MAIN-UPDATE-FRAME /* Report Column no */
DO:
   APPLY "VALUE-CHANGED" TO GRPCOL.Col_Type.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPCOL.Col_No MAIN-WIN
ON LEAVE OF GRPCOL.Col_No IN FRAME MAIN-UPDATE-FRAME /* Report Column no */
DO:
  &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.GRP_SerNo = GRPCOL.Grp_SerNo AND MAIN-BUFFER.Col_No = INTEGER({&SELF-NAME}:SCREEN-VALUE)
   {incl\TM-MUniq.i}                                                                               
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GRPCOL.Col_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPCOL.Col_Type MAIN-WIN
ON VALUE-CHANGED OF GRPCOL.Col_Type IN FRAME MAIN-UPDATE-FRAME /* Contents */
DO:
  ASSIGN {&SELF-NAME}.
         
  IF INDEX("24",{&SELF-NAME}) = 0 THEN DO WITH FRAME MAIN-UPDATE-FRAME:
     ASSIGN GRPCOL.Col_Cover = ""
            LC_Cover         = ""
            GRPCOL.Col_Cover:SENSITIVE = no
            GRPCOL.Col_Medical:SENSITIVE = yes.
  END.
  ELSE DO WITH FRAME MAIN-UPDATE-FRAME:
     ENABLE GRPCOL.Col_Cover.
     DISABLE GRPCOL.Col_Medical.
     ASSIGN  GRPCOL.Col_Medical = no.
  END.
  DISPLAY GRPCOL.Col_Cover
          GRPCOL.Col_Medical
          LC_Cover
     WITH FRAME MAIN-UPDATE-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CVR-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CVR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVR-BRW MAIN-WIN
ON ENTRY OF CVR-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_MoveUp:SENSITIVE   = no
          Bn_MoveDown:SENSITIVE = no
          Bn_Renumber:SENSITIVE = no.
  /* APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVR-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF CVR-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_MoveTo:SENSITIVE THEN 
      APPLY "CHOOSE" TO Bn_MoveTo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CVR-BRW MAIN-WIN
ON VALUE-CHANGED OF CVR-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE GRPCVR THEN DO:
     ASSIGN GRPCVR-REC = RECID(GRPCVR)
            Bn_MoveTo:SENSITIVE = yes
            Bn_MoveTo:TOOLTIP = "Move " + GBENEFIT.GB_EngDesc +  " "  + GBOPTION.GB_OptEng +
                                " to another Column".
  END.
  ELSE DO:
     ASSIGN GRPCVR-REC = ?
            Bn_MoveTo:TOOLTIP = "Move to Column..."
            Bn_MoveTo:SENSITIVE = no.

  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   ASSIGN Bn_MoveTo:SENSITIVE = no
          Bn_MoveTo:TOOLTIP   = "Move to Column...".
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
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE GRPCOL THEN DO:
      RUN Update_Buttons.
      ASSIGN CVR-BRW:TOOLTIP = "Column " + TRIM(STRING(GRPCOL.Col_no,">9")) +
                               " Premium Coverages"
             Bn_Renumber:SENSITIVE = yes.
      IF GRPCOL.Col_No = 0 THEN
         ASSIGN B_Edit:SENSITIVE      = no
                B_Delete:SENSITIVE    = no
                B_Open:SENSITIVE      = no
                Bn_MoveUp:SENSITIVE   = no
                Bn_MoveDown:SENSITIVE = no
                GRPCOL.Col_Desc[1]:SCREEN-VALUE = "Not Yet"
                GRPCOL.Col_Desc[2]:SCREEN-VALUE = "Related"
                GRPCOL.Col_Desc[3]:SCREEN-VALUE = "Coverages"
                CVR-BRW:TOOLTIP = "Not yet Related Premium Coverages".
      ELSE DO:
         ASSIGN Bn_MoveUp:SENSITIVE   = yes
                Bn_MoveDown:SENSITIVE = yes.
      END.
      OPEN QUERY CVR-BRW
             FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_GrpSerial
                               AND GRPCVR.Col_no = GRPCOL.COl_no NO-LOCK,
                 EACH GBOPTION WHERE GBOPTION.GB_Minor = GRPCVR.GCV_BnfID
                                 AND GBOPTION.GB_OptID = GRPCVR.GCV_OptID NO-LOCK,
                 EACH GBENEFIT OF GBOPTION NO-LOCK.
      DISPLAY CVR-BRW
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN Bn_Renumber:SENSITIVE = no.
      OPEN QUERY CVR-BRW
             FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = ?
                               AND GRPCVR.Col_no = GRPCOL.COl_no NO-LOCK,
                 EACH GBOPTION WHERE GBOPTION.GB_Minor = GRPCVR.GCV_BnfID
                                 AND GBOPTION.GB_OptID = GRPCVR.GCV_OptID NO-LOCK,
                 EACH GBENEFIT OF GBOPTION NO-LOCK.
      HIDE CVR-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CVR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND GROUPS WHERE RECID(GROUPS) = GROUP-RECID NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GROUPS THEN RETURN "ERROR".

FIND FIRST GRPPOL OF GROUPS NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GRPPOL THEN RETURN "ERROR".
     ASSIGN LI_GrpSerial = GRPPOL.Grp_Serial.

FIND PERSONS OF GROUPS NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LC_GROUPName  = {incl\FullName.i}
       LC_GroupID    = GROUPS.Group_ID
       LC_GroupID1   = GROUPS.Group_ID
       LC_GroupName1 = LC_GroupName.
       
{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\group\GRPCOL.msc}                 /* MAIN  Table SPECIAL Code - Void file */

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
  DISPLAY LC_GROUPID LC_GroupName ORDER-FILL 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GRPCOL THEN 
    DISPLAY GRPCOL.Col_Desc[1] GRPCOL.Col_Desc[2] GRPCOL.Col_Desc[3] 
          GRPCOL.Col_Medical 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW Bn_MoveUp Bn_MoveDown Bn_Renumber GRPCOL.Col_Medical 
         Bn_MoveTo CVR-BRW RECT-36 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_GroupID1 LC_GroupName1 LC_Cover 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GRPCOL THEN 
    DISPLAY GRPCOL.Grp_SerNo GRPCOL.Col_No GRPCOL.Col_Type GRPCOL.Col_Desc[1] 
          GRPCOL.Col_Desc[2] GRPCOL.Col_Desc[3] GRPCOL.Col_Medical 
          GRPCOL.Col_Cover 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE GRPCOL.Col_No GRPCOL.Col_Type GRPCOL.Col_Desc[1] GRPCOL.Col_Desc[2] 
         GRPCOL.Col_Desc[3] GRPCOL.Col_Medical GRPCOL.Col_Cover B_OK_MAIN 
         B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main BN_Last_Main 
         B_HELP_MAIN 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-UPDATE-FRAME}
  FRAME MAIN-UPDATE-FRAME:SENSITIVE = NO.
  DISPLAY ORDER-RADIO USE_PRIMARY 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  ENABLE ORDER-RADIO USE_PRIMARY B_OK_ORDER B_Cancel_ORDER B_Help_ORDER 
      WITH FRAME ORDER-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-ORDER-FRAME}
  FRAME ORDER-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MoveCover MAIN-WIN 
PROCEDURE MoveCover :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  ASSIGN LC_WORK = "".
  RUN help\grpcol.w (GROUPS.Grp_SerNo, True, INPUT-OUTPUT LC_Work).
  IF LC_Work <> "" THEN DO:
     LI_Work = INTEGER(ENTRY(1,LC_Work)).
     IF LI_Work = GRPCVR.Col_no THEN DO:
        MESSAGE "You did not change the Column No!" SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
        RETURN "".
     END.
     IF LI_Work = 0 THEN DO:
        MESSAGE "You Cannot Un-Relate a Coverage!"  SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
        RETURN "".
     END.
     FIND GRPCVR WHERE RECID(GRPCVR) = GRPCVR-REC EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
     IF NOT AVAILABLE GRPCVR THEN DO:
        MESSAGE "Coverage is Locked by another User" SKIP
                "Please try sometimes later." SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
        RETURN "".
     END.
     ASSIGN GRPCVR.Col_no = LI_Work.
     FIND GRPCVR WHERE RECID(GRPCVR) = GRPCVR-REC NO-LOCK NO-ERROR.
     APPLY "ENTRY" TO MAIN-BRW.
     APPLY "VALUE-CHANGED" TO MAIN-BRW.
     APPLY "ENTRY" TO CVR-BRW.
  END.
END.
RETURN "".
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
  {incl\TM-IPUBt.i}
  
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

