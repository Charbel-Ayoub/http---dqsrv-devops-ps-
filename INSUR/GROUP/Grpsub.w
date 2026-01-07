&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ====================================================================
         FILE:  insur\group\grpsub.w
      PURPOSE:  Sub-Groups
   PARAMETERS:  Input        GROUP-RECID
                Output       <none>
       AUTHOR:  Nabil J. Salloum
      CREATED:  February 17, 1996
======================================================================= */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE DIR              

&SCOPED-DEFINE MODULE           GRPSUB
&SCOPED-DEFINE MAIN-TABLE       GRPSUB
&SCOPED-DEFINE MAIN-KEY         GRPSUB.Sub_Group
&SCOPED-DEFINE MAIN-KEY1        
&SCOPED-DEFINE MAIN-LOG         GROUPS.Group_ID + "-" + GRPSUB.Sub_Group
&SCOPED-DEFINE MAIN-WHERE       WHERE GRPSUB.Grp_SerNo = GROUPS.Grp_SerNo
&SCOPED-DEFINE MAIN-BY-1        
&SCOPED-DEFINE MAIN-ADD-ONE     False
&SCOPED-DEFINE MAIN-DISPLAY     GRPSUB.Grp_Serno LC_GroupID1 LC_GroupName1
 
/* &SCOPED-DEFINE BUTTONS-2     */
/*&SCOPED-DEFINE BUT2-LIST      */
&SCOPED-DEFINE MKL              {&MAIN-KEY} 
&SCOPED-DEFINE MKOFF            {&MAIN-KEY}:SENSITIVE = no 
/*&SCOPED-DEFINE M-ANXT-P         used in case of Add  */
&SCOPED-DEFINE M-NXT-P          GRPSUB.SG_Desc
&SCOPED-DEFINE M-DEL-MSG        "Sub Group ID: " + GROUPS.GRoup_ID + "-" ~
                                + GRPSUB.Sub_Group SKIP(1) ~
                                "Proceed with DELETE"

/* &SCOPED-DEFINE MAIN-VALIDATE    */
&SCOPED-DEFINE MANDATORY-LIST   Sub_Group SG_Desc
/* &SCOPED-DEFINE CALCULATOR-LIST  */
/* &SCOPED-DEFINE CALENDAR-LIST    */
&SCOPED-DEFINE CAPS-LIST        GRPSUB.Sub_Group
&SCOPED-DEFINE RETURN-LIST      GRPSUB.ID_Card


/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER GROUP-RECID AS RECID NO-UNDO.
&ELSE
DEF VAR GROUP-RECID AS RECID NO-UNDO.
FIND FIRST GROUPS NO-LOCK NO-ERROR.
IF AVAILABLE GROUPS THEN GROUP-RECID = RECID(GROUPS).
                    ELSE GROUP-RECID = ?.
&ENDIF

{incl\TM-Init.i}

/* APPLICATION TEMPLATE SETTINGS:                                             */

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_ORD_MAIN           = 0                       /* B_ORDER Disabled    */
       LC_ORDLST_MAIN        = ",1".

DEF VAR GRPMBR-REC    AS RECID   NO-UNDO.
DEF VAR MSMADEP-REC   AS RECID   NO-UNDO.
DEF VAR LC_CurDes     AS CHAR    NO-UNDO.
DEF VAR LC_PolCur     AS CHAR    NO-UNDO.
DEF VAR LC_SalCur     AS CHAR    NO-UNDO.
DEF VAR LC_Benefits   AS CHAR    NO-UNDO.
DEF VAR i             AS INT     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME DEP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES MSMADEP GRPSUB GRPMBR

/* Definitions for BROWSE DEP-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-DEP-BRW MSMADEP.Dep_no ~
ENTRY (Integer(MSMADEP.DepRelation) + 1,"Self,Spouse,Child,Parent,Other") ~
MSMADEP.Gender MSMADEP.PIN ~
(IF (MSMADEP.DOB_Day > 0) THEN (string(MSMADEP.DOB_Day,"99/")) ELSE ("")) +  (IF (MSMADEP.DOB_Month > 0) THEN (string(MSMADEP.DOB_Month,"99/")) ELSE ("")) +   (IF (MSMADEP.DOB_Year > 0) THEN (string(MSMADEP.DOB_Year,"9999")) ELSE ("")) ~
MSMADEP.Age GetInsName(MSMADEP.PIN, MSMADEP.DepName) ~
(IF SUBSTR(MSMADEP.RecType,1,1) < "D" THEN  (ENTRY (Integer(MSMADEP.RecType) + 1,",New,Amd,Kcl")) ELSE "Hst") ~
MSMADEP.EntryDate ~
MSMADEP.IP_Class +  IF (MSMADEP.IP_CNSS) THEN ("  +ss") ELSE (" -ss") ~
ENTRY (Integer(MSMADEP.OP_Cover),"yes,no") ~
IF (MSMADEP.Exclusions <>  "" ) THEN ("yes") ELSE ("") MSMADEP.Cancelled ~
MSMADEP.StatusDate MSMADEP.Last_Modified MSMADEP.ID_Printed 
&Scoped-define ENABLED-FIELDS-IN-QUERY-DEP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-DEP-BRW
&Scoped-define OPEN-QUERY-DEP-BRW OPEN QUERY DEP-BRW FOR EACH MSMADEP ~
      WHERE MSMADEP.Product = "_GR" ~
 AND MSMADEP.Policy_No = GROUPS.Grp_SerNo ~
 AND MSMADEP.CertNo = GRPMBR.Grp_CertNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DEP-BRW MSMADEP
&Scoped-define FIRST-TABLE-IN-QUERY-DEP-BRW MSMADEP


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW GRPSUB.Sub_Group GRPSUB.SG_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH GRPSUB ~
      WHERE GRPSUB.Grp_SerNo = GROUPS.Grp_Serno NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW GRPSUB
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW GRPSUB


/* Definitions for BROWSE MBR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-MBR-BRW GRPMBR.Grp_CertNo GRPMBR.PIN ~
GetInsName(GRPMBR.PIN,GRPMBR.MbrName) GRPMBR.Gender ~
(IF (GRPMBR.DOB_Day > 0) THEN (string(GRPMBR.DOB_Day,"99/")) ELSE ("")) +  (IF (GRPMBR.DOB_Month > 0) THEN (string(GRPMBR.DOB_Month,"99/")) ELSE ("")) +   (IF (GRPMBR.DOB_Year > 0) THEN (string(GRPMBR.DOB_Year,"9999")) ELSE ("")) ~
GRPMBR.Age ~
(IF SUBSTR(GRPMBR.RecType,1,1) < "D" THEN  (ENTRY (Integer(GRPMBR.RecType) + 1,",New,Amd,Kcl")) ELSE "Hst") ~
GRPMBR.Grp_Ktg GRPMBR.BSI GRPMBR.Major_Bnf[1] GRPMBR.Major_Bnf[2] ~
GRPMBR.Major_Bnf[6] ~
GRPMBR.IP_Class +  IF (GRPMBR.IP_CNSS) THEN (" +ss") ELSE (" -ss") ~
ENTRY (Integer(GRPMBR.OP_Cover),"yes,no") GRPMBR.Entry_Date ~
GRPMBR.Cancelled GRPMBR.Status_Date GRPMBR.Last_Modified GRPMBR.UW_Requir ~
GRPMBR.UW_Received GRPMBR.SCY_Salary GRPMBR.PCY_Salary GRPMBR.Nbr_Spouse ~
GRPMBR.Nbr_Child GRPMBR.Grp_EmpID GRPMBR.ID_Printed 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MBR-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MBR-BRW
&Scoped-define OPEN-QUERY-MBR-BRW OPEN QUERY MBR-BRW FOR EACH GRPMBR ~
      WHERE GRPMBR.Grp_SerNo = GRPSUB.Grp_SerNo ~
 AND GRPMBR.Sub_Group = GRPSUB.Sub_Group NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MBR-BRW GRPMBR
&Scoped-define FIRST-TABLE-IN-QUERY-MBR-BRW GRPMBR


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Open B_Add B_Edit B_Delete B_ORDER ~
B_Reports B_HELP Btn_Done MAIN-BRW MBR-BRW DEP-BRW 
&Scoped-Define DISPLAYED-OBJECTS ORDER-FILL LC_GROUPID LC_GroupName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ORDER-FILL LC_GROUPID LC_GroupName 
&Scoped-define List-2 GRPSUB.SG_Desc GRPSUB.ID_Card GRPSUB.ID_Copies 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetInsName MAIN-WIN 
FUNCTION GetInsName RETURNS CHARACTER
  ( PI_PIN AS INT, PC_Name AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-MBR-BRW 
       MENU-ITEM m_ChangeSub-Group LABEL "Change &Sub-Group".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_ChangeSubGroup 
     LABEL "Change &Sub-Group..." 
     SIZE 22.4 BY 1.14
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

DEFINE VARIABLE LC_GROUPID AS CHARACTER FORMAT "X(12)":U INITIAL "0" 
     LABEL "Sub-Groups of" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_GroupName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 73.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE ORDER-FILL AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 2.8 BY 1
     FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-60
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 80.8 BY 1.57.

DEFINE RECTANGLE TOOLBAR-RECT
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 139 BY 1.86.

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

DEFINE VARIABLE LC_GroupID1 AS CHARACTER FORMAT "X(12)":U 
     LABEL "Sub-Group of" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_GroupName1 AS CHARACTER FORMAT "X(50)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 85.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 88.4 BY 2.86.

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
DEFINE QUERY DEP-BRW FOR 
      MSMADEP SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      GRPSUB SCROLLING.

DEFINE QUERY MBR-BRW FOR 
      GRPMBR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DEP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DEP-BRW MAIN-WIN _STRUCTURED
  QUERY DEP-BRW DISPLAY
      MSMADEP.Dep_no COLUMN-LABEL "No" COLUMN-FGCOLOR 4
      ENTRY (Integer(MSMADEP.DepRelation) + 1,"Self,Spouse,Child,Parent,Other") COLUMN-LABEL "Relation" FORMAT "X(6)"
            COLUMN-FGCOLOR 3 COLUMN-FONT 4
      MSMADEP.Gender COLUMN-LABEL "G" COLUMN-FONT 4
      MSMADEP.PIN COLUMN-LABEL "Dep. PIN" FORMAT ">>>>>>>>" COLUMN-FGCOLOR 4
      (IF (MSMADEP.DOB_Day > 0) THEN (string(MSMADEP.DOB_Day,"99/")) ELSE ("")) + 
(IF (MSMADEP.DOB_Month > 0) THEN (string(MSMADEP.DOB_Month,"99/")) ELSE ("")) +  
(IF (MSMADEP.DOB_Year > 0) THEN (string(MSMADEP.DOB_Year,"9999")) ELSE ("")) COLUMN-LABEL "Birth date" FORMAT "X(10)"
      MSMADEP.Age
      GetInsName(MSMADEP.PIN, MSMADEP.DepName) COLUMN-LABEL "Dependant Name" FORMAT "X(40)"
            COLUMN-FONT 4
      (IF SUBSTR(MSMADEP.RecType,1,1) < "D" THEN 
(ENTRY (Integer(MSMADEP.RecType) + 1,",New,Amd,Kcl")) ELSE "Hst") COLUMN-LABEL "Type" FORMAT "X(4)"
            COLUMN-FGCOLOR 11 COLUMN-BGCOLOR 7 COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      MSMADEP.EntryDate
      MSMADEP.IP_Class +  IF (MSMADEP.IP_CNSS) THEN ("  +ss") ELSE (" -ss") COLUMN-LABEL "I/P" FORMAT "X(7)"
            COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      ENTRY (Integer(MSMADEP.OP_Cover),"yes,no") COLUMN-LABEL "O/P" FORMAT "X(4)"
            COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      IF (MSMADEP.Exclusions <>  "" ) THEN ("yes") ELSE ("") COLUMN-LABEL "Excl" FORMAT "X(3)"
            COLUMN-FGCOLOR 12 COLUMN-FONT 4 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      MSMADEP.Cancelled COLUMN-LABEL "Kncl" FORMAT "yes/"
      MSMADEP.StatusDate COLUMN-LABEL "  Effective"
      MSMADEP.Last_Modified COLUMN-LABEL "Last Modif."
      MSMADEP.ID_Printed COLUMN-LABEL "Card" FORMAT "/no" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 131.8 BY 6.91
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      GRPSUB.Sub_Group
      GRPSUB.SG_Desc
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 57.4 BY 4.38
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Define Sub-Groups".

DEFINE BROWSE MBR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MBR-BRW MAIN-WIN _STRUCTURED
  QUERY MBR-BRW DISPLAY
      GRPMBR.Grp_CertNo COLUMN-LABEL "Cert#" COLUMN-FGCOLOR 4
      GRPMBR.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>>" COLUMN-FGCOLOR 4
      GetInsName(GRPMBR.PIN,GRPMBR.MbrName) COLUMN-LABEL "Insured Name" FORMAT "X(40)"
            COLUMN-FONT 4
      GRPMBR.Gender COLUMN-LABEL "G"
      (IF (GRPMBR.DOB_Day > 0) THEN (string(GRPMBR.DOB_Day,"99/")) ELSE ("")) + 
(IF (GRPMBR.DOB_Month > 0) THEN (string(GRPMBR.DOB_Month,"99/")) ELSE ("")) +  
(IF (GRPMBR.DOB_Year > 0) THEN (string(GRPMBR.DOB_Year,"9999")) ELSE ("")) COLUMN-LABEL "Birth date" FORMAT "X(10)"
      GRPMBR.Age
      (IF SUBSTR(GRPMBR.RecType,1,1) < "D" THEN 
(ENTRY (Integer(GRPMBR.RecType) + 1,",New,Amd,Kcl")) ELSE "Hst") COLUMN-LABEL "Type" FORMAT "X(4)"
            COLUMN-FGCOLOR 11 COLUMN-BGCOLOR 7 COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      GRPMBR.Grp_Ktg COLUMN-LABEL "Catg"
      GRPMBR.BSI COLUMN-LABEL "Basic SI /" FORMAT ">>>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      GRPMBR.Major_Bnf[1] COLUMN-LABEL "Lif" FORMAT " X/" COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 COLUMN-FONT 4
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 14 LABEL-FONT 4
      GRPMBR.Major_Bnf[2] COLUMN-LABEL "Acc" FORMAT " X/" COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 COLUMN-FONT 4
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 14 LABEL-FONT 4
      GRPMBR.Major_Bnf[6] COLUMN-LABEL "Med" FORMAT " X/" COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 COLUMN-FONT 4
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 14 LABEL-FONT 4
      GRPMBR.IP_Class +  IF (GRPMBR.IP_CNSS) THEN (" +ss") ELSE (" -ss") COLUMN-LABEL "I/P" FORMAT "X(7)"
            COLUMN-FGCOLOR 11 COLUMN-BGCOLOR 7 COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      ENTRY (Integer(GRPMBR.OP_Cover),"yes,no") COLUMN-LABEL "O/P" FORMAT "X(4)"
            COLUMN-FGCOLOR 11 COLUMN-BGCOLOR 7 COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      GRPMBR.Entry_Date COLUMN-LABEL "Entry  date"
      GRPMBR.Cancelled COLUMN-LABEL "Kncl" FORMAT "yes/"
      GRPMBR.Status_Date COLUMN-LABEL "  Effective"
      GRPMBR.Last_Modified COLUMN-LABEL "Last Modif."
      GRPMBR.UW_Requir COLUMN-LABEL "Requirements" COLUMN-FGCOLOR 12 COLUMN-FONT 4
      GRPMBR.UW_Received COLUMN-FGCOLOR 9 COLUMN-FONT 4
      GRPMBR.SCY_Salary COLUMN-LABEL "Xxx.Sal. /XXX" FORMAT ">,>>>,>>>,>>>"
            COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      GRPMBR.PCY_Salary COLUMN-LABEL "Xxx.Sal. /XXX" FORMAT ">,>>>,>>>,>>>"
            COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      GRPMBR.Nbr_Spouse COLUMN-LABEL "#S" FORMAT ">" COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      GRPMBR.Nbr_Child COLUMN-LABEL "#C" FORMAT ">>" COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      GRPMBR.Grp_EmpID COLUMN-FONT 4
      GRPMBR.ID_Printed COLUMN-LABEL "Card" FORMAT "/no"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 139 BY 7.71
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-UPDATE-FRAME
     LC_GroupID1 AT ROW 1.52 COL 16.8 COLON-ALIGNED
     GRPSUB.Grp_SerNo AT ROW 1.52 COL 68 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     LC_GroupName1 AT ROW 2.67 COL 1.8 COLON-ALIGNED NO-LABEL
     GRPSUB.Sub_Group AT ROW 5.48 COL 15.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1.05
          BGCOLOR 15 FGCOLOR 4 
     GRPSUB.SG_Desc AT ROW 6.71 COL 15.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 58.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     GRPSUB.ID_Card AT ROW 8 COL 17.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "N":U,
"Individual", "I":U,
"Family", "F":U
          SIZE 15.6 BY 2.76 TOOLTIP "ID Card Printing mode"
          FGCOLOR 1 FONT 4
     GRPSUB.ID_Copies AT ROW 11 COL 15.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     B_OK_MAIN AT ROW 21.05 COL 3.8 HELP
          "Save Record & Exit"
     B_Cancel_MAIN AT ROW 21.05 COL 19.8 HELP
          "Abort Update & Exit"
     BN_First_Main AT ROW 21.05 COL 60.2
     BN_Prev_Main AT ROW 21.05 COL 65.8
     BN_Next_Main AT ROW 21.05 COL 71.4
     BN_Last_Main AT ROW 21.05 COL 77
     B_HELP_MAIN AT ROW 21.05 COL 83.6 HELP
          "Help"
     RECT-16 AT ROW 1.24 COL 2.2
     "ID Card:" VIEW-AS TEXT
          SIZE 8.6 BY .76 AT ROW 8 COL 8.2
     RECT-8 AT ROW 20.81 COL 2
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 137.6 BY 22.86
         FONT 8
         TITLE "Sub-Group Record":L.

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
         AT COL 37.4 ROW 2.81
         SIZE 64.4 BY 7.79
         FONT 8
         TITLE "Set Order To":L.

DEFINE FRAME MAIN-FRAME
     B_Open AT ROW 1.33 COL 3.8 HELP
          "View Selected Record"
     B_Add AT ROW 1.33 COL 9.4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.33 COL 15 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.33 COL 20.6 HELP
          "Delete Selected Record"
     B_ORDER AT ROW 1.33 COL 118 HELP
          "Change Order"
     B_Reports AT ROW 1.33 COL 123.6 HELP
          "Generate Reports"
     B_HELP AT ROW 1.33 COL 129.2 HELP
          "Help"
     Btn_Done AT ROW 1.33 COL 134.8 HELP
          "Exit this Process"
     ORDER-FILL AT ROW 1.52 COL 108.2 COLON-ALIGNED NO-LABEL
     LC_GROUPID AT ROW 3.1 COL 17.6 COLON-ALIGNED
     LC_GroupName AT ROW 3.1 COL 39.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 4.19 COL 2.4 HELP
          "Select Sub-Group"
     Bn_ChangeSubGroup AT ROW 7.24 COL 61.4 HELP
          "Change Sub-Group of Selected Member"
     MBR-BRW AT ROW 8.67 COL 2.4 HELP
          "Member of Selected Subgroup"
     DEP-BRW AT ROW 16.52 COL 9.6 HELP
          "Dependants"
     TOOLBAR-RECT AT ROW 1.1 COL 2.6
     RECT-60 AT ROW 7 COL 60.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.6 BY 22.86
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
         TITLE              = "Group Insurance Sub-Groups"
         COLUMN             = 7.6
         ROW                = 1.86
         HEIGHT             = 22.86
         WIDTH              = 141.6
         MAX-HEIGHT         = 22.86
         MAX-WIDTH          = 141.6
         VIRTUAL-HEIGHT     = 22.86
         VIRTUAL-WIDTH      = 141.6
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_GroupName MAIN-FRAME */
/* BROWSE-TAB MBR-BRW Bn_ChangeSubGroup MAIN-FRAME */
/* BROWSE-TAB DEP-BRW MBR-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:RESIZABLE        = TRUE.

/* SETTINGS FOR BUTTON Bn_ChangeSubGroup IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_ChangeSubGroup:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "GRPSUB-MAIN".

ASSIGN 
       DEP-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 3
       DEP-BRW:MAX-DATA-GUESS IN FRAME MAIN-FRAME     = 10.

/* SETTINGS FOR FILL-IN LC_GROUPID IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_GroupName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       MBR-BRW:POPUP-MENU IN FRAME MAIN-FRAME         = MENU POPUP-MENU-MBR-BRW:HANDLE
       MBR-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 3.

/* SETTINGS FOR FILL-IN ORDER-FILL IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-60 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RECT-60:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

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
                "GRPSUB-FORM".

/* SETTINGS FOR FILL-IN GRPSUB.Grp_SerNo IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET GRPSUB.ID_Card IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN GRPSUB.ID_Copies IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_GroupID1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GroupName1 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-UPDATE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GRPSUB.SG_Desc IN FRAME MAIN-UPDATE-FRAME
   2                                                                    */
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DEP-BRW
/* Query rebuild information for BROWSE DEP-BRW
     _TblList          = "ims.MSMADEP"
     _Where[1]         = "MSMADEP.Product = ""_GR""
 AND MSMADEP.Policy_No = GROUPS.Grp_SerNo
 AND MSMADEP.CertNo = GRPMBR.Grp_CertNo"
     _FldNameList[1]   > ims.MSMADEP.Dep_no
"Dep_no" "No" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"ENTRY (Integer(MSMADEP.DepRelation) + 1,""Self,Spouse,Child,Parent,Other"")" "Relation" "X(6)" ? ? 3 4 ? ? ? no ?
     _FldNameList[3]   > ims.MSMADEP.Gender
"Gender" "G" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.MSMADEP.PIN
"PIN" "Dep. PIN" ">>>>>>>>" "integer" ? 4 ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"(IF (MSMADEP.DOB_Day > 0) THEN (string(MSMADEP.DOB_Day,""99/"")) ELSE ("""")) + 
(IF (MSMADEP.DOB_Month > 0) THEN (string(MSMADEP.DOB_Month,""99/"")) ELSE ("""")) +  
(IF (MSMADEP.DOB_Year > 0) THEN (string(MSMADEP.DOB_Year,""9999"")) ELSE (""""))" "Birth date" "X(10)" ? ? ? ? ? ? ? no ?
     _FldNameList[6]   = ims.MSMADEP.Age
     _FldNameList[7]   > "_<CALC>"
"GetInsName(MSMADEP.PIN, MSMADEP.DepName)" "Dependant Name" "X(40)" ? ? ? 4 ? ? ? no ?
     _FldNameList[8]   > "_<CALC>"
"(IF SUBSTR(MSMADEP.RecType,1,1) < ""D"" THEN 
(ENTRY (Integer(MSMADEP.RecType) + 1,"",New,Amd,Kcl"")) ELSE ""Hst"")" "Type" "X(4)" ? 7 11 4 14 1 ? no ?
     _FldNameList[9]   = ims.MSMADEP.EntryDate
     _FldNameList[10]   > "_<CALC>"
"MSMADEP.IP_Class +  IF (MSMADEP.IP_CNSS) THEN (""  +ss"") ELSE ("" -ss"")" "I/P" "X(7)" ? 7 14 4 14 1 ? no ?
     _FldNameList[11]   > "_<CALC>"
"ENTRY (Integer(MSMADEP.OP_Cover),""yes,no"")" "O/P" "X(4)" ? 7 14 4 14 1 ? no ?
     _FldNameList[12]   > "_<CALC>"
"IF (MSMADEP.Exclusions <>  """" ) THEN (""yes"") ELSE ("""")" "Excl" "X(3)" ? ? 12 4 15 12 ? no ?
     _FldNameList[13]   > ims.MSMADEP.Cancelled
"Cancelled" "Kncl" "yes/" "logical" ? ? ? ? ? ? no ?
     _FldNameList[14]   > ims.MSMADEP.StatusDate
"StatusDate" "  Effective" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[15]   > ims.MSMADEP.Last_Modified
"Last_Modified" "Last Modif." ? "date" ? ? ? ? ? ? no ?
     _FldNameList[16]   > ims.MSMADEP.ID_Printed
"ID_Printed" "Card" "/no" "logical" ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE DEP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GRPSUB"
     _Options          = "NO-LOCK"
     _Where[1]         = "GRPSUB.Grp_SerNo = GROUPS.Grp_Serno"
     _FldNameList[1]   = ims.GRPSUB.Sub_Group
     _FldNameList[2]   = ims.GRPSUB.SG_Desc
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-UPDATE-FRAME
/* Query rebuild information for FRAME MAIN-UPDATE-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-UPDATE-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MBR-BRW
/* Query rebuild information for BROWSE MBR-BRW
     _TblList          = "ims.GRPMBR"
     _Where[1]         = "GRPMBR.Grp_SerNo = GRPSUB.Grp_SerNo
 AND GRPMBR.Sub_Group = GRPSUB.Sub_Group"
     _FldNameList[1]   > ims.GRPMBR.Grp_CertNo
"Grp_CertNo" "Cert#" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.GRPMBR.PIN
"PIN" "PIN" ">>>>>>>>" "integer" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"GetInsName(GRPMBR.PIN,GRPMBR.MbrName)" "Insured Name" "X(40)" ? ? ? 4 ? ? ? no ?
     _FldNameList[4]   > ims.GRPMBR.Gender
"Gender" "G" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"(IF (GRPMBR.DOB_Day > 0) THEN (string(GRPMBR.DOB_Day,""99/"")) ELSE ("""")) + 
(IF (GRPMBR.DOB_Month > 0) THEN (string(GRPMBR.DOB_Month,""99/"")) ELSE ("""")) +  
(IF (GRPMBR.DOB_Year > 0) THEN (string(GRPMBR.DOB_Year,""9999"")) ELSE (""""))" "Birth date" "X(10)" ? ? ? ? ? ? ? no ?
     _FldNameList[6]   = ims.GRPMBR.Age
     _FldNameList[7]   > "_<CALC>"
"(IF SUBSTR(GRPMBR.RecType,1,1) < ""D"" THEN 
(ENTRY (Integer(GRPMBR.RecType) + 1,"",New,Amd,Kcl"")) ELSE ""Hst"")" "Type" "X(4)" ? 7 11 4 14 1 ? no ?
     _FldNameList[8]   > ims.GRPMBR.Grp_Ktg
"Grp_Ktg" "Catg" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[9]   > ims.GRPMBR.BSI
"BSI" "Basic SI /" ">>>,>>>,>>>,>>>" "decimal" 7 14 ? 14 1 ? no ?
     _FldNameList[10]   > ims.GRPMBR.Major_Bnf[1]
"Major_Bnf[1]" "Lif" " X/" "logical" 7 14 4 14 1 4 no ?
     _FldNameList[11]   > ims.GRPMBR.Major_Bnf[2]
"Major_Bnf[2]" "Acc" " X/" "logical" 7 14 4 14 1 4 no ?
     _FldNameList[12]   > ims.GRPMBR.Major_Bnf[6]
"Major_Bnf[6]" "Med" " X/" "logical" 7 14 4 14 1 4 no ?
     _FldNameList[13]   > "_<CALC>"
"GRPMBR.IP_Class +  IF (GRPMBR.IP_CNSS) THEN ("" +ss"") ELSE ("" -ss"")" "I/P" "X(7)" ? 7 11 4 15 4 ? no ?
     _FldNameList[14]   > "_<CALC>"
"ENTRY (Integer(GRPMBR.OP_Cover),""yes,no"")" "O/P" "X(4)" ? 7 11 4 15 4 ? no ?
     _FldNameList[15]   > ims.GRPMBR.Entry_Date
"Entry_Date" "Entry  date" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[16]   > ims.GRPMBR.Cancelled
"Cancelled" "Kncl" "yes/" "logical" ? ? ? ? ? ? no ?
     _FldNameList[17]   > ims.GRPMBR.Status_Date
"Status_Date" "  Effective" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[18]   > ims.GRPMBR.Last_Modified
"Last_Modified" "Last Modif." ? "date" ? ? ? ? ? ? no ?
     _FldNameList[19]   > ims.GRPMBR.UW_Requir
"UW_Requir" "Requirements" ? "character" ? 12 4 ? ? ? no ?
     _FldNameList[20]   > ims.GRPMBR.UW_Received
"UW_Received" ? ? "character" ? 9 4 ? ? ? no ?
     _FldNameList[21]   > ims.GRPMBR.SCY_Salary
"SCY_Salary" "Xxx.Sal. /XXX" ">,>>>,>>>,>>>" "decimal" 7 14 ? 14 1 ? no ?
     _FldNameList[22]   > ims.GRPMBR.PCY_Salary
"PCY_Salary" "Xxx.Sal. /XXX" ">,>>>,>>>,>>>" "decimal" 7 14 ? 14 1 ? no ?
     _FldNameList[23]   > ims.GRPMBR.Nbr_Spouse
"Nbr_Spouse" "#S" ">" "integer" 7 14 ? 14 1 ? no ?
     _FldNameList[24]   > ims.GRPMBR.Nbr_Child
"Nbr_Child" "#C" ">>" "integer" 7 14 ? 14 1 ? no ?
     _FldNameList[25]   > ims.GRPMBR.Grp_EmpID
"Grp_EmpID" ? ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[26]   > ims.GRPMBR.ID_Printed
"ID_Printed" "Card" "/no" "logical" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE MBR-BRW */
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
ON HELP OF FRAME MAIN-UPDATE-FRAME /* Sub-Group Record */
DO:
  APPLY "CHOOSE" TO B_HELP_MAIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_ChangeSubGroup
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_ChangeSubGroup MAIN-WIN
ON CHOOSE OF Bn_ChangeSubGroup IN FRAME MAIN-FRAME /* Change Sub-Group... */
DO:
  RUN ChangeSubGroup.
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
  CASE LC_Focus:
       WHEN "M" THEN DO:
          {incl\TM-Open.i}
        END.
       WHEN "C" THEN DO:
          RUN insur\group\GrpMbrD.w ("View",
                                     BUFFER GROUPS,
                                     BUFFER GRPPOL,
                                     BUFFER GRPMBR,
                                     OUTPUT LL_Work).
       END.
       WHEN "D" THEN DO:
          RUN insur\group\GrpDpn.w ("View",
                                    BUFFER GROUPS,
                                    BUFFER GRPPOL,
                                    BUFFER GRPMBR,
                                    MSMADEP.Dep_No,
                                    OUTPUT LL_Work).
        END.
   END CASE.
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


&Scoped-define BROWSE-NAME DEP-BRW
&Scoped-define SELF-NAME DEP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON ENTRY OF DEP-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Delete B_ORDER B_Reports /* Bn_ChangeSubGroup */ B_Add B_Edit
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON RETURN OF DEP-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF DEP-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DEP-BRW MAIN-WIN
ON VALUE-CHANGED OF DEP-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE MSMADEP THEN DO:
      ASSIGN LC_Focus = "D"
             MSMADEP-REC = RECID(MSMADEP).
  END.
  ELSE DO:
      ASSIGN LC_Focus = "X"
             MSMADEP-REC = ?.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GRPSUB.ID_Card
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPSUB.ID_Card MAIN-WIN
ON VALUE-CHANGED OF GRPSUB.ID_Card IN FRAME MAIN-UPDATE-FRAME /* ID Card */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "N" THEN
      ASSIGN GRPSUB.ID_Copies = 0
             GRPSUB.ID_Copies:SCREEN-VALUE = "0"
             GRPSUB.ID_Copies:SENSITIVE = no.
   ELSE
      ASSIGN GRPSUB.ID_Copies:SENSITIVE = yes.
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
   ASSIGN /* Bn_ChangeSubGroup:SENSITIVE = no */
          LC_Focus = "M".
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
  IF B_Open:SENSITIVE THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-MNVCh.i}
   IF AVAILABLE GRPSUB THEN DO:
      OPEN QUERY MBR-BRW 
              FOR EACH GRPMBR WHERE GRPMBR.Grp_SerNo = GRPSUB.Grp_SerNo
                                AND GRPMBR.Sub_Group = GRPSUB.Sub_Group 
                                AND GRPMBR.RecType < "D" NO-LOCK.
      ASSIGN MBR-BRW:TOOLTIP = "Members of: " + GRPSUB.SG_Desc.
      DISPLAY MBR-BRW
         WITH FRAME MAIN-FRAME.
      GET FIRST MBR-BRW NO-LOCK.
      IF AVAILABLE GRPMBR THEN DO:
         OPEN QUERY DEP-BRW
                FOR EACH MSMADEP WHERE MSMADEP.Product = "_GR"
                                   AND MSMADEP.Policy_No = GROUPS.Grp_SerNo
                                   AND MSMADEP.CertNo = GRPMBR.Grp_CertNo 
                                   AND MSMADEP.RecType < "D" NO-LOCK.
         ASSIGN LC_Work = GetInsName(GRPMBR.PIN, GRPMBR.MbrName)
                DEP-BRW:TOOLTIP = "Dependants of: " + LC_Work.
      END.
      ELSE DO:
         OPEN QUERY DEP-BRW
                FOR EACH MSMADEP WHERE MSMADEP.Product = ? NO-LOCK.
         ASSIGN DEP-BRW:TOOLTIP = "".
      END.
      DISPLAY DEP-BRW 
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      OPEN QUERY MBR-BRW 
              FOR EACH GRPMBR WHERE GRPMBR.Grp_SerNo = ?
                                AND GRPMBR.Sub_Group = ? NO-LOCK.
      HIDE MBR-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MBR-BRW
&Scoped-define SELF-NAME MBR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MBR-BRW MAIN-WIN
ON ENTRY OF MBR-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Delete B_ORDER B_Reports B_Add B_Edit
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MBR-BRW MAIN-WIN
ON RETURN OF MBR-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MBR-BRW MAIN-WIN
ON RIGHT-MOUSE-CLICK OF MBR-BRW IN FRAME MAIN-FRAME
DO:
  IF B_Open:SENSITIVE THEN APPLY "CHOOSE" TO B_Open.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MBR-BRW MAIN-WIN
ON VALUE-CHANGED OF MBR-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE GRPMBR THEN DO:
      ASSIGN LC_Focus = "C"
             GRPMBR-REC = RECID(GRPMBR). /*
             Bn_ChangeSubGroup:SENSITIVE = yes. */
      IF GRPMBR.Major_Bnf[6] THEN DO:
         OPEN QUERY DEP-BRW
                FOR EACH MSMADEP WHERE MSMADEP.Product = "_GR"
                                   AND MSMADEP.Policy_No = GROUPS.Grp_SerNo
                                   AND MSMADEP.CertNo = GRPMBR.Grp_CertNo 
                                   AND MSMADEP.RecType < "D" NO-LOCK.
         ASSIGN LC_Work = GetInsName(GRPMBR.PIN, GRPMBR.MbrName)
                DEP-BRW:TOOLTIP = "Dependants of: " + LC_Work.
         DISPLAY DEP-BRW 
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         OPEN QUERY DEP-BRW
                FOR EACH MSMADEP WHERE MSMADEP.Product = ? NO-LOCK.
      END.
   END.
   ELSE DO:
      LC_Focus = "X".
      OPEN QUERY DEP-BRW
             FOR EACH MSMADEP WHERE MSMADEP.Product = ? NO-LOCK.
      ASSIGN GRPMBR-REC = ?. /*
             Bn_ChangeSubGroup:VISIBLE = no. */
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_ChangeSub-Group
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_ChangeSub-Group MAIN-WIN
ON CHOOSE OF MENU-ITEM m_ChangeSub-Group /* Change Sub-Group */
DO:
  IF Bn_ChangeSubGroup:SENSITIVE IN FRAME MAIN-FRAME THEN
     RUN ChangeSubGroup.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-UPDATE-FRAME
&Scoped-define SELF-NAME GRPSUB.Sub_Group
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPSUB.Sub_Group MAIN-WIN
ON LEAVE OF GRPSUB.Sub_Group IN FRAME MAIN-UPDATE-FRAME /* Sub-Group */
DO:
   &SCOPED-DEFINE MAIN-UNIQUE  MAIN-BUFFER.GRP_SerNo = GRPSUB.Grp_SerNo AND MAIN-BUFFER.Sub_Group = {&SELF-NAME}:SCREEN-VALUE
   {incl\TM-MUniq.i}
   &UNDEFINE MAIN-UNIQUE
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME DEP-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

FIND GROUPS WHERE RECID(GROUPS) = GROUP-RECID NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GROUPS THEN RETURN "ERROR".

RUN lib\GetCYDes.p (GROUPS.Cur_Code, no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    ASSIGN LC_CurDes = ENTRY(1, LC_Work)
           LC_PolCur   = ENTRY(2, LC_Work).
IF GROUPS.Sal_Data <> "00" THEN DO:
   RUN lib\GetCYDes.p (GROUPS.Sal_Cur, no, OUTPUT LC_WORK).
       IF RETURN-VALUE = "ERROR" THEN RETURN "".
   ASSIGN LC_SalCur = ENTRY(2, LC_WORK).
END.
ELSE
   ASSIGN LC_SalCur = "****".

FIND FIRST GRPPOL WHERE GRPPOL.Grp_SerNo = GROUPS.Grp_SerNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE GRPPOL THEN RETURN "ERROR".

FIND PERSONS WHERE PERSONS.PIN = GROUPS.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LC_GROUPName  = {incl\FullName.i}
       LC_GroupID    = GROUPS.Group_ID
       LC_GroupID1   = GROUPS.Group_ID
       LC_GroupName1 = LC_GroupName
       LC_Benefits = "".

ASSIGN GRPMBR.BSI:LABEL IN BROWSE MBR-BRW = "Basic SI / " + LC_PolCur.

FOR EACH GRPBNF WHERE GRPBNF.Grp_Serial = GRPPOL.Grp_Serial NO-LOCK:
    ASSIGN LC_Benefits = LC_Benefits + GRPBNF.Major_Benefit.
END.

RUN SetMbrBrowse.

{incl\TM-MainB.i}

{incl\IPAppLib.i}                   /* Application Common Library           */
{incl\TM-IPLib.i}                   /* TBLMAINT  Template Library           */

{insur\group\GRPSUB.msc}                 /* MAIN  Table SPECIAL Code - Void file */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ChangeSubGroup MAIN-WIN 
PROCEDURE ChangeSubGroup :
/*------------------------------------------------------------------------------
  Purpose:     

------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  ASSIGN LC_WORK = "".
  RUN help\grpsub.w (GROUPS.Grp_SerNo, True, INPUT-OUTPUT LC_Work).
  IF LC_Work <> "" THEN DO:
     LC_Work = ENTRY(1,LC_Work).
     IF LC_Work = GRPMBR.Sub_Group THEN DO:
        MESSAGE "You did not change the Sub-Group! "
           VIEW-AS ALERT-BOX INFORMATION.
        RETURN "".
     END.
     FIND GRPMBR WHERE RECID(GRPMBR) = GRPMBR-REC EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
     IF NOT AVAILABLE GRPMBR THEN DO:
        MESSAGE "Sub-Group is Locked by another User" SKIP
                "Please try sometimes later"
           VIEW-AS ALERT-BOX WARNING.
        RETURN "".
     END.
     ASSIGN GRPMBR.Sub_Group = LC_Work.
     FIND GRPMBR WHERE RECID(GRPMBR) = GRPMBR-REC NO-LOCK NO-ERROR.
     APPLY "ENTRY" TO MAIN-BRW.
     APPLY "VALUE-CHANGED" TO MAIN-BRW.
  END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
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
  DISPLAY ORDER-FILL LC_GROUPID LC_GroupName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Open B_Add B_Edit B_Delete B_ORDER B_Reports B_HELP Btn_Done 
         MAIN-BRW MBR-BRW DEP-BRW 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LC_GroupID1 LC_GroupName1 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE GRPSUB THEN 
    DISPLAY GRPSUB.Grp_SerNo GRPSUB.Sub_Group GRPSUB.SG_Desc GRPSUB.ID_Card 
          GRPSUB.ID_Copies 
      WITH FRAME MAIN-UPDATE-FRAME IN WINDOW MAIN-WIN.
  ENABLE GRPSUB.Sub_Group GRPSUB.SG_Desc GRPSUB.ID_Card GRPSUB.ID_Copies 
         B_OK_MAIN B_Cancel_MAIN BN_First_Main BN_Prev_Main BN_Next_Main 
         BN_Last_Main B_HELP_MAIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query MAIN-WIN 
PROCEDURE Open_Query :
&SCOPED-DEFINE MAIN-OTHER-INDEXES    incl\void.i

  {incl\TM-IPOQr.i}

 &UNDEFINE MAIN-OTHER-INDEXES
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMbrBrowse MAIN-WIN 
PROCEDURE SetMbrBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN GRPMBR.BSI:LABEL IN BROWSE MBR-BRW = "Basic SI /" + LC_PolCur.
   CASE GROUPS.Sal_Data:
        WHEN "00" THEN DO:
             ASSIGN GRPMBR.Nbr_Child:LABEL IN BROWSE MBR-BRW  = ""
                    GRPMBR.Nbr_Spouse:LABEL IN BROWSE MBR-BRW = ""
                    GRPMBR.PCY_Salary:LABEL IN BROWSE MBR-BRW = ""
                    GRPMBR.SCY_Salary:LABEL IN BROWSE MBR-BRW = "".
         END.
        WHEN "01" THEN DO:
             ASSIGN GRPMBR.Nbr_Child:LABEL IN BROWSE MBR-BRW  = "#C"
                    GRPMBR.Nbr_Spouse:LABEL IN BROWSE MBR-BRW = "#S"
                    GRPMBR.PCY_Salary:LABEL IN BROWSE MBR-BRW = "Ann.Sal/" + LC_PolCur
                    GRPMBR.SCY_Salary:LABEL IN BROWSE MBR-BRW = "Ann.Sal/" + LC_SalCur.
         END.
        WHEN "12" THEN DO:
             ASSIGN GRPMBR.Nbr_Child:LABEL IN BROWSE MBR-BRW  = "#C"
                    GRPMBR.Nbr_Spouse:LABEL IN BROWSE MBR-BRW = "#S"
                    GRPMBR.PCY_Salary:LABEL IN BROWSE MBR-BRW = "Mth.Sal/" + LC_PolCur
                    GRPMBR.SCY_Salary:LABEL IN BROWSE MBR-BRW = "Mth.Sal/" + LC_SalCur.
         END.
   END CASE.
   DO i = 1 TO 8:
      ASSIGN LC_Work = String(i,"9").
      IF INDEX(LC_Benefits, LC_Work) = 0 THEN DO:
         CASE i:
              WHEN 1 THEN GRPMBR.Major_Bnf[1]:LABEL IN BROWSE MBR-BRW  = "".
              WHEN 2 THEN GRPMBR.Major_Bnf[2]:LABEL IN BROWSE MBR-BRW  = "".
           /* WHEN 3 THEN GRPMBR.Major_Bnf[3]:LABEL IN BROWSE MBR-BRW  = "".
              WHEN 4 THEN GRPMBR.Major_Bnf[4]:LABEL IN BROWSE MBR-BRW  = "".
              WHEN 5 THEN GRPMBR.Major_Bnf[5]:LABEL IN BROWSE MBR-BRW  = "". */
              WHEN 6 THEN GRPMBR.Major_Bnf[6]:LABEL IN BROWSE MBR-BRW  = "".
           /* WHEN 7 THEN GRPMBR.Major_Bnf[7]:LABEL IN BROWSE MBR-BRW  = "".
              WHEN 8 THEN GRPMBR.Major_Bnf[8]:LABEL IN BROWSE MBR-BRW  = "". */
         END CASE.
      END.
   END. 
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowExclusions MAIN-WIN 
PROCEDURE ShowExclusions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowOPBenefits MAIN-WIN 
PROCEDURE ShowOPBenefits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.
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


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetInsName MAIN-WIN 
FUNCTION GetInsName RETURNS CHARACTER
  ( PI_PIN AS INT, PC_Name AS CHAR) :
 {insur\group\GetInsName.i}
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


