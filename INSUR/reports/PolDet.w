&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: 
  Description: System Users List
       Author: Cosette A. 
  XLS Password: SysAdmin
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "Production Details"
&SCOPED-DEFINE REP_DESC     "Production Details"
&SCOPED-DEFINE REP_TABLE    POLCOM
&SCOPED-DEFINE REP_SCOPE    T           /* T=Table R=Record */
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "Insur\Reports\"
&SCOPED-DEFINE PROG_NAME    "PolDet.w"
&SCOPED-DEFINE REP_TEMP     "PolDet.XLS"

DEF VAR LL_Halted           AS LOG          NO-UNDO.
DEF VAR PB_NRecords         AS INT          NO-UNDO.
DEF VAR PB_Total            AS INT          NO-UNDO.
DEF VAR LC_Work             AS CHAR         NO-UNDO.
DEF VAR LI_Work             AS INT          NO-UNDO.
DEF VAR LL_Work             AS LOG          NO-UNDO.
DEF VAR i                   AS INT          NO-UNDO.
{incl\ExcelDef.i}
{incl\MakeRep.i}

/* Parameters Definitions ---                                           */
&IF "{&REP_SCOPE}" = "R" &THEN          /* IF Printing 1 Record Only */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
DEF VAR LR_RECID AS RECID NO-UNDO.
FIND FIRST USERS NO-LOCK.
ASSIGN LR_RECID = RECID(USERS).
&ELSE
DEF INPUT PARAMETER LR_RECID AS RECID NO-UNDO.
&ENDIF
&ENDIF

/* Local Variable Definitions ---    */

DEF VAR LC_Program          AS CHAR         NO-UNDO.
DEF VAR LC_FLAG             AS  LOG         NO-UNDO.
Def var s1                  as  char        NO-UNDO.
Def var s2                  as  char        NO-UNDO.
Def var s3                  as  char        NO-UNDO.
Def var s4                  as  char        NO-UNDO.
Def var s5                  as  char        NO-UNDO.
Def var s6                  as  char        NO-UNDO.
Def var D1                  as  Date        NO-UNDO.
Def var D2                  as  Date        NO-UNDO.
DEF VAR VFILENAME           AS  CHAR        NO-UNDO.
DEF VAR VTITLE              AS  CHAR        NO-UNDO.
DEF VAR LL_Stopped          AS  LOG         NO-UNDO.
DEF VAR LL_FLAG             AS  LOG INITIAL FALSE NO-UNDO.
DEF VAR LI_NBR              AS  INT         NO-UNDO.
DEF VAR NCOL                AS  INT         NO-UNDO.
DEF VAR CCOL            AS  CHAR NO-UNDO.
def var m               as  int  no-undo.

/**** Logic Variables ******/
DEF BUFFER B-DATE       FOR PRDREP.
DEF BUFFER B-PRODUCT    FOR PRDREP.
DEF BUFFER B-AGENT      FOR PRDREP.

/**** Logic Variables ******/

DEF NEW SHARED TEMP-TABLE JOIN-TEMP NO-UNDO LIKE PRDREP.
DEF NEW SHARED TEMP-TABLE EXCL-TEMP NO-UNDO LIKE PRDREP.

DEFINE STREAM EStream.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-5 RECT-13 CmbYear1 CmbMonth1 TG_InForce ~
TG_Expired CmbYear2 CmbMonth2 TG_Cancelled TG_WExpire RECT-10 Pin RECT-3 ~
Product rsFOR rsProduct RECT-6 rsFOR-2 AgtCode rsAgt Tg_Introducer RECT-12 ~
Tg_Product tg_address tg_Annual tg_Frq Tg_PolicyNo tg_addinsur tg_cur ~
tg_state Tg_AgtCode tg_dateB tg_inception Tg_Type tg_expiry tg_PolName ~
Tg_Net Tg_Location tg_ren tg_insur Tg_Tot Tg_Activity Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS CmbYear1 CmbMonth1 TG_InForce CmbYear2 ~
CmbMonth2 Pin Product rsFOR rsProduct rsFOR-2 AgtCode rsAgt Tg_Introducer ~
Tg_Product tg_address tg_Annual tg_Frq Tg_PolicyNo tg_addinsur tg_cur ~
tg_state Tg_AgtCode tg_dateB tg_inception Tg_Type tg_expiry tg_PolName ~
Tg_Net Tg_Location tg_ren tg_insur Tg_Tot Tg_Activity LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 CmbYear1 CmbMonth1 TG_InForce TG_Expired CmbYear2 ~
CmbMonth2 TG_Cancelled TG_WExpire Pin Product LC_Product rsFOR rsProduct ~
Bt_Customize rsFOR-2 AgtCode LC_AgtCode rsAgt Bt_Customize2 Tg_Introducer ~
Tg_Product tg_address tg_Annual tg_Frq Tg_PolicyNo tg_addinsur tg_cur ~
tg_state Tg_AgtCode tg_dateB tg_inception Tg_Type tg_expiry tg_PolName ~
Tg_Net Tg_Location tg_ren tg_insur Tg_Tot Tg_Activity Btn_Print 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD DTOS Main-Dlg 
FUNCTION DTOS RETURNS CHARACTER
  ( /* parameter-definitions */
    input dDate as date)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD SubMonth Main-Dlg 
FUNCTION SubMonth RETURNS DATE
  ( INPUT In_Date   AS DATE, INPUT nMonth AS INTEGER, INPUT lLast AS LOGICAL  /* parameter-definitions */ )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Bt_Customize 
     LABEL ">>" 
     SIZE 8 BY .91.

DEFINE BUTTON Bt_Customize2 
     LABEL ">>" 
     SIZE 8 BY .91.

DEFINE VARIABLE CmbMonth1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE CmbMonth2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Month" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "From Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE CmbYear2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "To Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE AgtCode AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Pin AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 99 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 82 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Pin AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05 NO-UNDO.

DEFINE VARIABLE Product AS CHARACTER FORMAT "X(8)":U 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05 NO-UNDO.

DEFINE VARIABLE rsAgt AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Print Agents Details", 1,
"Customize", 2
     SIZE 25 BY 1.76 NO-UNDO.

DEFINE VARIABLE rsFOR AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Product", 1,
"Branch", 2,
"Account Destination", 3
     SIZE 24 BY 2.62 NO-UNDO.

DEFINE VARIABLE rsFOR-2 AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Agent", 1,
"Agent Type", 2,
"Agent Area", 3
     SIZE 24 BY 2.62 NO-UNDO.

DEFINE VARIABLE rsProduct AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Print Products Details", 1,
"Customize", 2
     SIZE 26 BY 1.62 NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 2.05.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 4.76.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 54.2 BY 3.67.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.2 BY 3.57.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 62 BY 3.67.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117 BY 3.81.

DEFINE VARIABLE Tg_Activity AS LOGICAL INITIAL no 
     LABEL "Activity" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

DEFINE VARIABLE tg_addinsur AS LOGICAL INITIAL no 
     LABEL "Insured address" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.2 BY .81 NO-UNDO.

DEFINE VARIABLE tg_address AS LOGICAL INITIAL no 
     LABEL "Address" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.8 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_AgtCode AS LOGICAL INITIAL no 
     LABEL "Agt_code" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY .81 NO-UNDO.

DEFINE VARIABLE tg_Annual AS LOGICAL INITIAL no 
     LABEL "Annual Premium" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.4 BY .81 NO-UNDO.

DEFINE VARIABLE TG_Cancelled AS LOGICAL INITIAL yes 
     LABEL "Cancelled" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.4 BY .81 NO-UNDO.

DEFINE VARIABLE tg_cur AS LOGICAL INITIAL no 
     LABEL "Currency" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.6 BY .81 NO-UNDO.

DEFINE VARIABLE tg_dateB AS LOGICAL INITIAL no 
     LABEL "Date of birth" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.2 BY .81 NO-UNDO.

DEFINE VARIABLE TG_Expired AS LOGICAL INITIAL yes 
     LABEL "Expired" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.2 BY .81 NO-UNDO.

DEFINE VARIABLE tg_expiry AS LOGICAL INITIAL no 
     LABEL "Expiry" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.8 BY .81 NO-UNDO.

DEFINE VARIABLE tg_Frq AS LOGICAL INITIAL no 
     LABEL "Frequency" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY .81 NO-UNDO.

DEFINE VARIABLE tg_inception AS LOGICAL INITIAL no 
     LABEL "Inception" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.4 BY .81 NO-UNDO.

DEFINE VARIABLE TG_InForce AS LOGICAL INITIAL yes 
     LABEL "In  Force" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .81 NO-UNDO.

DEFINE VARIABLE tg_insur AS LOGICAL INITIAL no 
     LABEL "Insured" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_Introducer AS LOGICAL INITIAL no 
     LABEL "Consider Introducer as Agent" 
     VIEW-AS TOGGLE-BOX
     SIZE 40 BY .81
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE Tg_Location AS LOGICAL INITIAL no 
     LABEL "Location" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_Net AS LOGICAL INITIAL no 
     LABEL "Net Premium" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.8 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_PolicyNo AS LOGICAL INITIAL no 
     LABEL "Policy_No" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.2 BY .81 NO-UNDO.

DEFINE VARIABLE tg_PolName AS LOGICAL INITIAL no 
     LABEL "Policy Holder" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.6 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_Product AS LOGICAL INITIAL no 
     LABEL "Product" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.4 BY .81 NO-UNDO.

DEFINE VARIABLE tg_ren AS LOGICAL INITIAL no 
     LABEL "Next Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 18.4 BY .81 NO-UNDO.

DEFINE VARIABLE tg_state AS LOGICAL INITIAL no 
     LABEL "Status code" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.2 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_Tot AS LOGICAL INITIAL no 
     LABEL "Tot Premium" 
     VIEW-AS TOGGLE-BOX
     SIZE 17 BY .81 NO-UNDO.

DEFINE VARIABLE Tg_Type AS LOGICAL INITIAL no 
     LABEL "Type" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

DEFINE VARIABLE TG_WExpire AS LOGICAL INITIAL yes 
     LABEL "Will Expire" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.2 BY .81 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     CmbYear1 AT ROW 1.95 COL 14 COLON-ALIGNED
     CmbMonth1 AT ROW 1.95 COL 40 COLON-ALIGNED
     TG_InForce AT ROW 1.95 COL 74
     TG_Expired AT ROW 2.62 COL 74
     CmbYear2 AT ROW 3.14 COL 14 COLON-ALIGNED
     CmbMonth2 AT ROW 3.14 COL 40 COLON-ALIGNED
     TG_Cancelled AT ROW 3.33 COL 74
     TG_WExpire AT ROW 4.05 COL 74
     Pin AT ROW 5.86 COL 4.4 NO-LABEL
     LC_Pin AT ROW 5.91 COL 19.2 NO-LABEL
     Product AT ROW 8.19 COL 29.2 COLON-ALIGNED NO-LABEL
     LC_Product AT ROW 8.19 COL 47.2 NO-LABEL
     rsFOR AT ROW 8.43 COL 5.2 NO-LABEL
     rsProduct AT ROW 9.43 COL 47.2 NO-LABEL
     Bt_Customize AT ROW 10.14 COL 109.8
     rsFOR-2 AT ROW 11.81 COL 4.8 NO-LABEL
     AgtCode AT ROW 11.81 COL 28.8 COLON-ALIGNED NO-LABEL
     LC_AgtCode AT ROW 11.81 COL 46.8 NO-LABEL
     rsAgt AT ROW 13.24 COL 46.8 NO-LABEL
     Bt_Customize2 AT ROW 14.19 COL 109.8
     Tg_Introducer AT ROW 14.43 COL 4.8
     Tg_Product AT ROW 16.43 COL 5.6
     tg_address AT ROW 16.43 COL 31
     tg_Annual AT ROW 16.43 COL 61
     tg_Frq AT ROW 16.43 COL 91.4
     Tg_PolicyNo AT ROW 17.1 COL 5.6
     tg_addinsur AT ROW 17.1 COL 31
     tg_cur AT ROW 17.1 COL 61
     tg_state AT ROW 17.1 COL 91.4
     Tg_AgtCode AT ROW 17.81 COL 5.6
     tg_dateB AT ROW 17.81 COL 31
     tg_inception AT ROW 17.81 COL 61
     Tg_Type AT ROW 17.81 COL 91.4
     tg_expiry AT ROW 18.43 COL 61
     tg_PolName AT ROW 18.52 COL 5.6
     Tg_Net AT ROW 18.52 COL 31
     Tg_Location AT ROW 18.52 COL 91.4
     tg_ren AT ROW 19.19 COL 61
     tg_insur AT ROW 19.24 COL 5.6
     Tg_Tot AT ROW 19.24 COL 31
     Tg_Activity AT ROW 19.24 COL 91.4
     LC_Status AT ROW 20.95 COL 2.8 NO-LABEL
     Btn_Print AT ROW 21 COL 87.8 HELP
          "Generate Report"
     Btn_Cancel AT ROW 21 COL 104.6
     " Print Period" VIEW-AS TEXT
          SIZE 13 BY .62 AT ROW 1.24 COL 4
     "Policy Type" VIEW-AS TEXT
          SIZE 13 BY .62 AT ROW 1.24 COL 67
     RECT-5 AT ROW 1.48 COL 3
     RECT-13 AT ROW 1.48 COL 65.8
     "For Pin" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 5.14 COL 4.8
     RECT-10 AT ROW 5.33 COL 3
     " Product" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 7.48 COL 5.2
     RECT-3 AT ROW 7.71 COL 3
     " Producer" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 11.33 COL 4.8
     RECT-6 AT ROW 11.57 COL 2.8
     "Print" VIEW-AS TEXT
          SIZE 6.4 BY .62 AT ROW 15.76 COL 6
     RECT-12 AT ROW 16.05 COL 2.8
     SPACE(0.79) SKIP(1.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Production Details"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN AgtCode IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_Print IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR BUTTON Bt_Customize IN FRAME Main-Dlg
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Bt_Customize2 IN FRAME Main-Dlg
   NO-ENABLE 6                                                          */
/* SETTINGS FOR COMBO-BOX CmbMonth1 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbMonth2 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbYear1 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR COMBO-BOX CmbYear2 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
/* SETTINGS FOR FILL-IN LC_Pin IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L 6                                       */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN Pin IN FRAME Main-Dlg
   ALIGN-L 6                                                            */
/* SETTINGS FOR FILL-IN Product IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR RADIO-SET rsAgt IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR RADIO-SET rsFOR IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR RADIO-SET rsFOR-2 IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR RADIO-SET rsProduct IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_Activity IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_addinsur IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_address IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_AgtCode IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_Annual IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX TG_Cancelled IN FRAME Main-Dlg
   NO-DISPLAY 6                                                         */
/* SETTINGS FOR TOGGLE-BOX tg_cur IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_dateB IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX TG_Expired IN FRAME Main-Dlg
   NO-DISPLAY 6                                                         */
/* SETTINGS FOR TOGGLE-BOX tg_expiry IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_Frq IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_inception IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX TG_InForce IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_insur IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_Introducer IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_Location IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_Net IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_PolicyNo IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_PolName IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_Product IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_ren IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX tg_state IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_Tot IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX Tg_Type IN FRAME Main-Dlg
   6                                                                    */
/* SETTINGS FOR TOGGLE-BOX TG_WExpire IN FRAME Main-Dlg
   NO-DISPLAY 6                                                         */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Production Details */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Production Details */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Production Details */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AgtCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON ANY-KEY OF AgtCode IN FRAME Main-Dlg
DO:
   assign {&self-name}.  
   if trim(AgtCode) <> "" then Run EnableRsAgt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON HELP OF AgtCode IN FRAME Main-Dlg
DO:
 &SCOPED-DEFINE DESC-FIELD        LC_AgtCode
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  if integer(rsfor-2:screen-value) = 1 then RUN help\Agents.w(True, INPUT-OUTPUT LC_RETURN).
  if integer(rsfor-2:screen-value) = 2 then run help\codes.w ("Agent Type",false,input-output lc_return).
  if integer(rsfor-2:screen-value) = 3 then run help\codes.w ("Agent Area",false,input-output lc_return).
    
  IF LC_RETURN <> "" THEN DO:
    IF "{&DESC-FIELD}" <> "" AND
        NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&DESC-FIELD}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
        RUN EnableRsagt.
  END.
  APPLY "ENTRY" TO SELF.
 &UNDEFINE DESC-FIELD
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AgtCode Main-Dlg
ON LEAVE OF AgtCode IN FRAME Main-Dlg
DO:
   assign {&self-name}.
   if trim(agtcode) <> "" then do:
      if integer(rsfor-2:screen-value) = 1 then run lib\getagent.p(agtcode,false,output lc_work).
      if integer(rsfor-2:screen-value) = 2 then run lib\getfull.p ("Agent Type",agtcode,gc_language,false,output lc_work).
      if integer(rsfor-2:screen-value) = 3 then run lib\getfull.p ("Agent Area",agtcode,gc_language,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else 
         assign lc_agtcode:screen-value = lc_work.
        run EnableRsagt.
   end.
   else do:
      assign lc_agtcode:screen-value = "All".
      run EnableRsagt.
   end.
  run EnableRsagt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  def var ll_work as log no-undo.
  
   IF SELF:LABEL = "Stop" THEN DO:
    /*    ASSIGN LL_Work = no.
        MESSAGE "Report is being Generated" SKIP(1)
                "You wish to Stop Printing?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          UPDATE LL_Work.
        IF NOT LL_WORK THEN RETURN NO-APPLY.
        ASSIGN LL_Stopped = yes.
        RETURN NO-APPLY.*/
      LL_Halted = yes.      
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
   RUN ValidateForm.   
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   
   /* Count Records */
      
   ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   RUN SetProgressBar (0).         /* Reset Progress Bar */   
   disable {&list-6} with frame main-Dlg.
   li_nbr = 1.
   RUN Generate.
   RUN SETALLCLEAR.
   enable {&list-6} with frame main-Dlg.
   run periodcalculate.
   Run Initialisation.
   
   IF LL_Halted THEN
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Cancelled on your Request!"
             LC_Work = "** Started and Cancelled Report: " + {&REP_DESC} + " **".
   ELSE
      ASSIGN LC_Status:SCREEN-VALUE = "Report was Successfully Generated."
             LC_Work = "Generated Report: " + {&REP_DESC}.
   ASSIGN Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint".
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bt_Customize
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt_Customize Main-Dlg
ON CHOOSE OF Bt_Customize IN FRAME Main-Dlg /* >> */
DO:
  Def var lc_input as char NO-UNDO.
  
  ASSIGN lc_input = ENTRY(integer(rsfor:screen-value), "PR,BR,AC", ",")
         LC_Program = GetProgram({&PATH_NAME} + "R-JoinExcl.w", GL_Develop).

  RUN VALUE(LC_Program) (input lc_input).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bt_Customize2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bt_Customize2 Main-Dlg
ON CHOOSE OF Bt_Customize2 IN FRAME Main-Dlg /* >> */
DO:
    Def var lc_input as char NO-UNDO.
    
    Run CreateAgentBloc.
    ASSIGN lc_input = ENTRY(integer(rsfor-2:screen-value),"AG,AT,AA",",")
           LC_Program = GetProgram({&PATH_NAME} + "R-JoinExcl.w", GL_Develop).

    RUN VALUE(LC_Program) (input lc_input).

  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth1 Main-Dlg
ON ENTRY OF CmbMonth1 IN FRAME Main-Dlg /* Month */
DO:
   Def var li_mois as integer NO-UNDO.
   Def var Lc_mois as char    NO-UNDO INIT "".

    lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".
    
    Assign   CmbMonth1:list-items   = Lc_mois 
             CmbMonth1:screen-value = CmbMonth1:Entry (1).
  
    if integer(CmbYear1:screen-value) > year(today) then assign tg_inforce:sensitive = no
                                                                tg_inforce:checked = no
                                                                tg_expired:sensitive = no
                                                                tg_cancelled:sensitive = no.
    else 
    if integer(CmbYear1:screen-value) = year(today) and lookup(cmbmonth1:screen-value, lc_mois) > month(today)
         then assign tg_inforce:sensitive = no
                     tg_inforce:checked = no
                     tg_expired:sensitive = no
                     tg_cancelled:sensitive = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth1 Main-Dlg
ON VALUE-CHANGED OF CmbMonth1 IN FRAME Main-Dlg /* Month */
DO:
    assign {&self-name}.
    run PeriodCalculate.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbMonth2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth2 Main-Dlg
ON ENTRY OF CmbMonth2 IN FRAME Main-Dlg /* Month */
DO:
   Def var li_mois as integer NO-UNDO.
   Def var Lc_mois as char    NO-UNDO INIT "".

      lc_mois = "January,February,March,April,May,June,July,August,September,October,November,December".
    
    Assign   CmbMonth2:list-items   = Lc_mois
             CmbMonth2:screen-value = CmbMonth2:Entry (1).

    
    if integer(CmbYear2:screen-value) > year(today) then assign tg_inforce:sensitive = no
                                                                tg_inforce:checked = no
                                                                tg_expired:sensitive = no
                                                                tg_cancelled:sensitive = no.
    else 
    if integer(CmbYear2:screen-value) = year(today) and lookup(cmbmonth2:screen-value, lc_mois) > month(today)
         then assign tg_inforce:sensitive = no
                     tg_inforce:checked = no
                     tg_expired:sensitive = no
                     tg_cancelled:sensitive = no.
    else assign tg_inforce:sensitive = yes
                tg_expired:sensitive = yes
                tg_cancelled:sensitive = yes.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbMonth2 Main-Dlg
ON VALUE-CHANGED OF CmbMonth2 IN FRAME Main-Dlg /* Month */
DO:
    assign {&self-name}.        
    run PeriodCalculate.
      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear1 Main-Dlg
ON VALUE-CHANGED OF CmbYear1 IN FRAME Main-Dlg /* From Year */
DO:    
    assign {&self-name}.        
    run PeriodCalculate.
    if integer(CmbYear1:screen-value) > year(today) or integer(CmbYear2:screen-value) > year(today)
                then assign tg_inforce:sensitive   = no
                            tg_inforce:checked     = no
                            tg_expired:sensitive   = no
                            tg_cancelled:sensitive = no.
    else assign tg_inforce:sensitive   = yes
                tg_expired:sensitive   = yes
                tg_cancelled:sensitive = yes.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CmbYear2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CmbYear2 Main-Dlg
ON VALUE-CHANGED OF CmbYear2 IN FRAME Main-Dlg /* To Year */
DO:
    assign {&self-name}.        
    run PeriodCalculate.  
    if integer(CmbYear1:screen-value) > year(today) or integer(CmbYear2:screen-value) > year(today)
                then assign tg_inforce:sensitive   = no
                            tg_inforce:checked     = no
                            tg_expired:sensitive   = no
                            tg_cancelled:sensitive = no.
    else assign tg_inforce:sensitive   = yes
                tg_expired:sensitive   = yes
                tg_cancelled:sensitive = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pin Main-Dlg
ON ANY-KEY OF Pin IN FRAME Main-Dlg
DO:

  assign {&self-name}.    
  if trim(product:screen-value) <> "" then run EnableRsProduct.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pin Main-Dlg
ON HELP OF Pin IN FRAME Main-Dlg
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Pin
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  
  RUN help\Persons.w(True,"", INPUT-OUTPUT LC_RETURN).
    
  IF  "{&DESC-FIELD}" <> "" and LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&Desc-Field}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
  END.
  APPLY "ENTRY" TO SELF.
 &UNDEFINE DESC-FIELD
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pin Main-Dlg
ON LEAVE OF Pin IN FRAME Main-Dlg
DO:
   assign {&self-name}.
   if Pin > 0   then do:
        run lib\Getpname.p(Pin,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else do: 
         assign lc_Pin:screen-value = lc_work.
      end.
   end.   
/*      Assign s1                  = "Pin"
             s2                  = "Type"
             s3                  = "Location"
             s4                  = "Activity"
             s5                  = "Summary"   
             rsPiN:radio-buttons = s1 + ",1," + s2 + ",2," + s3 + ",3," + s4 + ",4," + s5 + ",5".
       rsPin:enable (s1).
       rsPin:disable(s2).
       rsPin:disable(s3).
       rsPin:disable(s4).
       rsPin:disable(s5).
      
   end.
   else do: 
      Assign lc_Pin:screen-value = "All"
             s1                  = "Pin"
             s2                  = "Type"
             s3                  = "Location"
             s4                  = "Activity"
             s5                  = "Summary"   
             rsPiN:radio-buttons = s1 + ",1," + s2 + ",2," + s3 + ",3," + s4 + ",4," + s5 + ",5".
       rsPin:enable (s1).
       rsPin:enable(s2).
       rsPin:enable(s3).
       rsPin:enable(s4).
       rsPin:enable(s5).
   end.  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON ANY-KEY OF Product IN FRAME Main-Dlg
DO:

  assign {&self-name}.    
  if trim(product:screen-value) <> "" then run EnableRsProduct.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON HELP OF Product IN FRAME Main-Dlg
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Product
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  IF integer(rsfor:screen-value) = 1 then RUN help\Product.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 2 then RUN help\Br_code.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 3 then RUN help\Accdest.w(True, INPUT-OUTPUT LC_RETURN).
    
  IF  "{&DESC-FIELD}" <> "" and LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&Desc-Field}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
        RUN ENableRsProduct.
  END.
  APPLY "ENTRY" TO SELF.
 &UNDEFINE DESC-FIELD
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON LEAVE OF Product IN FRAME Main-Dlg
DO:
   assign {&self-name}.
   if trim(Product) <> "" then do:
      if integer(rsfor:screen-value) = 1 then run lib\getprod.p(Product,false,output lc_work).
      else if integer(rsfor:screen-value) = 2 then run lib\getbrnch.p(Product,false,output lc_work).
           else if integer(rsfor:screen-value) = 3 then run lib\GetAdest.p (Product,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else do: 
         assign lc_Product:screen-value = lc_work.
         run EnableRSProduct.
      end.   
   end.
   else do: 
      Assign lc_Product:screen-value = "All".
      run EnableRSProduct.  
   end.
  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsAgt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsAgt Main-Dlg
ON VALUE-CHANGED OF rsAgt IN FRAME Main-Dlg
DO:
  ASSIGN {&self-name}.
  bt_Customize2:sensitive = (integer(rsagt) = 2).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsFOR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsFOR Main-Dlg
ON VALUE-CHANGED OF rsFOR IN FRAME Main-Dlg
DO:
     assign {&self-name}.
     assign lc_product                  = "All"
            product                     = ""
            lc_product:screen-value     = "All"
            product:screen-value        = "".
     run enablersproduct.
      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsFOR-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsFOR-2 Main-Dlg
ON VALUE-CHANGED OF rsFOR-2 IN FRAME Main-Dlg
DO:
     assign {&self-name}.  
     assign lc_agtcode        = "All"
            agtcode           = ""
            lc_agtcode:screen-value  = "All"
            agtcode:screen-value     = "".
     run EnableRsAgt.            

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsProduct Main-Dlg
ON VALUE-CHANGED OF rsProduct IN FRAME Main-Dlg
DO:
  ASSIGN {&SELF-NAME}.
  bt_Customize:sensitive = (RsPRODUCT = 2).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */
/* Define Variables */

Def var li_mois as integer NO-UNDO.
Def var lc_mois as char    NO-UNDO.

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
      
   DELETE FROM PRDREP where PRDREP.Station_No = integer(GC_Station).
   
   FOR EACH JOIN-TEMP WHERE JOIN-TEMP.Station_No = integer(GC_Station) :
     DELETE join-temp .
   END.  

   FOR EACH EXCL-TEMP WHERE EXCL-TEMP.Station_No = integer(GC_Station) :
     DELETE EXCL-temp.
   END. 
         
   Run initialisation.
/**********/
/*   lc_mois = "".
   do li_mois = 1 to month(today) - 1:
      lc_mois = lc_mois + "," + entry(li_mois, 
                "January,February,March,April,May,June,July,August,September,October,November,December",
                ",").
   end.
   lc_mois = (if month(today) = 1 then "January,February,March,April,May,June,July,August,September,October,November,December"
                                  else substring(lc_mois,2)).
    
   Assign CmbMonth1:list-items = LC_Mois
          CmbMonth2:list-items = LC_Mois.
   IF month(today) = 1 then do:
    assign cmbyear1:list-items = string(year(today))
           cmbyear2:list-items = string(year(today)).
        do m = 1 to 30:
            assign CmbYear1:list-items = CmbYear1:list-items + "," + string(year(today) - m)
                   CmbYear2:list-items = CmbYear2:list-items + "," + string(year(today) - m).
        end.
   end.
   ELSE do:
    assign cmbyear1:list-items = string(year(today))
           cmbyear2:list-items = string(year(today)).
        do m = 1 to 30:
            assign CmbYear1:list-items = CmbYear1:list-items + "," + string(year(today) - m)
                   CmbYear2:list-items = CmbYear2:list-items + "," + string(year(today) - m).
        end.
   end.*/
   
   ASSIGN CmbMonth1:list-items = "January,February,March,April,May,June,July,August,September,October,November,December"
          CmbMonth2:list-items = "January,February,March,April,May,June,July,August,September,October,November,December".
   
   ASSIGN cmbyear1:list-items = string(year(today) + 3) + "," + string(year(today) + 2) + "," + string(year(today) + 1) + "," + string(year(today))
          cmbyear2:list-items = string(year(today) + 3) + "," + string(year(today) + 2) + "," + string(year(today) + 1) + "," + string(year(today)).
        do m = 1 to 30:
            assign CmbYear1:list-items = CmbYear1:list-items + "," + string(year(today) - m)
                   CmbYear2:list-items = CmbYear2:list-items + "," + string(year(today) - m).
        end.
          
   Assign Cmbmonth1:screen-value = Cmbmonth1:entry (1)
          Cmbyear1:screen-value  = Cmbyear1:entry (4)          
          Cmbmonth2:screen-value = Cmbmonth1:entry (MONTH(today)) /*(IF Month(today) = 1 THEN Cmbmonth1:entry (12) ELSE Cmbmonth1:entry (MONTH(today) - 1))*/
          Cmbyear2:screen-value  = Cmbyear1:entry (4).
   
    RUN PeriodCalculate.
    Assign lc_product:screen-value = "All"
           LC_AgtCode:screen-value = "All".
       
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

{incl\ExclProc.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmStop Main-Dlg 
PROCEDURE ConfirmStop :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN LL_Halted = no.
   MESSAGE "Would you like to Stop Generating Report:" SKIP(1)
           {&REP_DESC}
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Halted.
   IF LL_Halted THEN DO:
      RUN SETPROGRESSBAR(0). 
   END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateAgentBloc Main-Dlg 
PROCEDURE CreateAgentBloc :
/*------------------------------------------------------------------------------
  Purpose: This Procedure Create the Agent's Records in PRDREP or The Agent type's
           Records or the Agent Area's Records
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:

    ASSIGN RSFOR-2.
    
    FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) and type = "AG" no-lock NO-ERROR.
    if not available prdrep then do:
            FOR EACH AGENTS no-lock,
                 EACH PERSONS OF AGENTS NO-LOCK:               
                     CREATE PRDREP .        
                     Assign PRDREP.Station_No    = integer(GC_Station)
                            PRDREP.Type          = "AG"
                            PRDREP.Code1         = AGENTS.Agt_Code
                            PRDREP.Code2         = AGENTS.Agt_Code
                            PRDREP.Description   = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family. 
            END.
    end.
    
    if rsfor-2 = 2 then do:
        FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) and type = "AT" no-lock NO-ERROR.
           if not available prdrep then do:
                FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Type" NO-LOCK :
                    RUN CREATEPRoDREP(input "AT", input CODES.CODE,input CODES.CODE , INPUT CODES.Eng_Full).
                END.
           END.
    end.
    ELSE
        if rsfor-2 = 3 then do:
             FIND FIRST PRDREP WHERE PRDREP.Station_No = integer(GC_Station) and type = "AA" no-lock NO-ERROR.
               if not available prdrep then do:
                    FOR EACH CODES WHERE CODES.Tbl_Name = "Agent Area" NO-LOCK :
                        RUN CREATEPRoDREP(input "AA", input CODES.CODE,input CODES.CODE ,INPUT CODES.Eng_Full).
                    END.
               END.
        end.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateProdRep Main-Dlg 
PROCEDURE CreateProdRep :
/*------------------------------------------------------------------------------
  Purpose: Create ProdRep
  Parameters:  <none>
  Notes: Input parameters Type, Code1, Code2, Description                           
------------------------------------------------------------------------------*/


DEF INPUT Parameter IType           as      char NO-UNDO.
DEF INPUT Parameter ICode1          as      char NO-UNDO.
DEF INPUT Parameter ICode2          as      char NO-UNDO.
DEF INPUT Parameter IDescription    as      char NO-UNDO.

Create PRDREP.
Assign PRDREP.Station_No    = integer(Gc_Station)
       PRDREP.Type          = IType
       PRDREP.Code1         = ICode1
       PRDREP.Code2         = ICode2
       PRDREP.Description   = IDescription.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableRSAgt Main-Dlg 
PROCEDURE EnableRSAgt :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN RSFOR-2 AGTCODE.
    
    if rsfor-2 = 1 and trim(AgtCode) = "" then do:
     rsagt:enable ("Print Agents Details").
     rsagt:enable ("Customize"). 
     bt_customize2:sensitive = yes.
    end.
    
    if rsfor-2 = 1 and trim(AgtCode) <> "" then do:
     rsagt:enable ("Print Agents Details").
     rsagt:disable ("Customize"). 
     bt_customize2:sensitive = no.
    end.
    
    if (rsfor-2 = 2 or rsfor-2 = 3) and trim(AgtCode) = "" then do:
     rsagt:disable ("Print Agents Details").
     rsagt:enable ("Customize"). 
     bt_customize2:sensitive = yes.
    end.

    if (rsfor-2 = 2 or rsfor-2 = 3) and trim(AgtCode) <> "" then do:
     rsagt:enable ("Print Agents Details").
     rsagt:disable("Customize"). 
     bt_customize2:sensitive = no.
    end.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableRSProduct Main-Dlg 
PROCEDURE EnableRSProduct :
/*------------------------------------------------------------------------------
  Purpose:Enable the Rasio Set buttons     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN RSFOR PRODUCT.
    
    if rsfor = 1 and trim(product)= "" then do:
     rsProduct:enable ("Print Products Details").
/*     rsProduct:enable ("Print Totals Only").*/
     rsProduct:enable ("Customize"). 
     bt_customize:sensitive = yes.
    end. 

    if rsfor = 1 and trim(product) <> "" then do:
     rsProduct:enable ("Print Products Details").
/*     rsProduct:disable ("Print Totals Only").*/
     rsProduct:disable ("Customize"). 
     bt_customize:sensitive = no.
    end.
            
    if (rsfor = 2 or rsfor = 3) and trim(product) = "" then do:
     rsProduct:disable ("Print Products Details").
/*     rsProduct:disable ("Print Totals Only").*/
     rsProduct:enable ("Customize"). 
     bt_customize:sensitive = yes.
    end.        
    
    if (rsfor = 2 or rsfor = 3) and trim(product) <> "" then do:
     rsProduct:enable ("Print Products Details").
/*     rsProduct:enable ("Print Totals Only").*/
     rsProduct:disable ("Customize"). 
     bt_customize:sensitive = no.
    end.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  DISPLAY CmbYear1 CmbMonth1 TG_InForce CmbYear2 CmbMonth2 Pin Product rsFOR 
          rsProduct rsFOR-2 AgtCode rsAgt Tg_Introducer Tg_Product tg_address 
          tg_Annual tg_Frq Tg_PolicyNo tg_addinsur tg_cur tg_state Tg_AgtCode 
          tg_dateB tg_inception Tg_Type tg_expiry tg_PolName Tg_Net Tg_Location 
          tg_ren tg_insur Tg_Tot Tg_Activity LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE RECT-5 RECT-13 CmbYear1 CmbMonth1 TG_InForce TG_Expired CmbYear2 
         CmbMonth2 TG_Cancelled TG_WExpire RECT-10 Pin RECT-3 Product rsFOR 
         rsProduct RECT-6 rsFOR-2 AgtCode rsAgt Tg_Introducer RECT-12 
         Tg_Product tg_address tg_Annual tg_Frq Tg_PolicyNo tg_addinsur tg_cur 
         tg_state Tg_AgtCode tg_dateB tg_inception Tg_Type tg_expiry tg_PolName 
         Tg_Net Tg_Location tg_ren tg_insur Tg_Tot Tg_Activity Btn_Print 
         Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_FileName   AS  CHAR NO-UNDO.
DEF VAR CL_PIN        AS  CHAR NO-UNDO.
DEF VAR CL_PRODUCT    AS  CHAR NO-UNDO.
DEF VAR CL_AGENT      AS  CHAR NO-UNDO.
DEF VAR CL_PREMIUM    AS  CHAR NO-UNDO.

/*RUN ValidateType.*/
IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
Run UpdateDate.
Run UpdateProduct.

/***** to Create the Agents in PRDREP if they are not created */
Run CreateAgentBloc.
Run UpdateAgt.

RUN LOOP.
   
/* --- START --- */

ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "PolDetH.TXT".

DO WITH FRAME Main-Dlg:       
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           VTITLE
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM")
           CCOL. 
    
    ASSIGN cSheetsList = LC_FileName
           cDestSheetCol = ""
           cXLSNRec      = "1".
    
    /* Close Stream */
    OUTPUT STREAM DataStream CLOSE.
    
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "PolDet.TXT"
           cSheetsList   = cSheetsList + "," + LC_FileName + "," + SESSION:TEMP-DIRECTORY + VFILENAME
           cDestSheetCol = cDestSheetCol + "," + ",".
           
    IF LL_Halted THEN RETURN "".
    ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(10,">>>>>>>>9"))
           cOrgXLS  = GetProgram({&PATH_NAME} + {&REP_TEMP}, GL_Develop)
           cXLSFile = SESSION:TEMP-DIRECTORY + {&REP_TEMP}
           cXLSCaption = "IMS.2 Report Production Details" 
           iXLSSetupSheet = 3
           iHideSheetsFrom = 2
           lXLSDelFiles = no
           hXLSParentHndl = FRAME Main-Dlg:handle
           LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
    RUN CreateExcel.
    RUN SETPROGRESSBAR(0).
    RETURN "".
END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDescription Main-Dlg 
PROCEDURE GetDescription :
/*------------------------------------------------------------------------------
  Purpose:Get the description of the Period
  Parameters:  <none>
  Notes: INPUT P_Period as Integer, Output P_Desc
------------------------------------------------------------------------------*/
Define INPUT  PARAMETER P_Period    as  INTEGER.
Define INPUT  PARAMETER P_Date      as  DATE.
Define OUTPUT PARAMETER P_Desc      as  CHAR.

Define Var VEntiere     as      Integer.

CASE P_Period:
    WHEN -12 THEN
        ASSIGN P_DESC = "Year " + STRING(YEAR(P_Date),"9999").
    WHEN -6 THEN    
        ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                        (IF MONTH(P_DATE) > 7 THEN "2nd" ELSE "1st") + " Half Year".
    WHEN -3 THEN    
        IF MONTH(P_DATE) > 7 THEN 
           ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                           (IF MONTH(P_DATE) > 9 THEN "4th" ELSE "3rd") + " Quarter".
         ELSE
           ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + ", " + 
                           (IF MONTH(P_DATE) > 3 THEN "2nd" ELSE "1st") + " Quarter".
    WHEN -1 THEN 
        ASSIGN P_DESC = STRING(YEAR(P_Date),"9999") + "/" + STRING(MONTH(P_Date),"99")
                        + ", " + ENTRY(MONTH(P_DATE), 
                        "January,February,March,April,May,June,July,August,September,October,November,December",
                        ",").
END CASE.
   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialisation Main-Dlg 
PROCEDURE Initialisation :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   FOR EACH PRODUCT no-lock:
        CREATE PRDREP .
        Assign PRDREP.Station_No    = integer(GC_Station)
               PRDREP.Type          = "PR"
               PRDREP.Code1         = PRODUCT.Product
               PRDREP.Code2         = PRODUCT.Product
               PRDREP.Description   = PRODUCT.Prod_Desc.
   END. 
   release prdrep.

   FOR EACH BRANCH no-lock:
        CREATE PRDREP .
        Assign PRDREP.Station_No    = integer(GC_Station)
               PRDREP.Type          = "BR"
               PRDREP.Code1         = BRANCH.Br_Code
               PRDREP.Code2         = BRANCH.Br_Code
               PRDREP.Description   = BRANCH.Eng_Desc.
    END. 
   release prdrep.

   FOR EACH ACCDEST no-lock:
        CREATE PRDREP .
        Assign PRDREP.Station_No    = integer(GC_Station)
               PRDREP.Type          = "AC"
               PRDREP.Code1         = ACCDEST.Acc_Dest
               PRDREP.Code2         = ACCDEST.Acc_Dest
               PRDREP.Description   = ACCDEST.Dest_Name.
   END. 
   release prdrep.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Logic Main-Dlg 
PROCEDURE Logic :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE PARAMETER BUFFER B-POLCOM  FOR POLCOM.
DEFINE PARAMETER BUFFER B-PRODUCT FOR PRDREP.
DEFINE PARAMETER BUFFER B-AGENT   FOR PRDREP.

DEFINE BUFFER B-POLCOM2 FOR POLCOM.

DEF VAR LL_FLGCAN       AS  LOG  NO-UNDO.
DEF VAR LL_FLGEXP       AS  LOG  NO-UNDO.
DEF VAR LL_FLGI         AS  LOG  NO-UNDO.
DEF VAR LL_FLGWEXP      AS  LOG  NO-UNDO.
DEF VAR LL_FLG          AS  LOG  NO-UNDO.
DEF VAR LI_LOOP         AS  INT  NO-UNDO.
DEF VAR LC_LIST         AS  CHAR NO-UNDO.
DEF VAR LC_TYPE         AS  CHAR NO-UNDO.
DEF VAR X               AS  CHAR NO-UNDO.
DEF VAR LI_STATION      AS  INT  NO-UNDO.
DEF VAR VADDRESS        AS  CHAR NO-UNDO.
DEF VAR VPERSONS        AS  CHAR NO-UNDO.
DEF VAR LC_ACTIVITY     AS  CHAR NO-UNDO.
DEF VAR LC_LOCATION     AS  CHAR NO-UNDO.
DEF VAR LC_TYP          AS  CHAR NO-UNDO.
DEF VAR LC_CURRENCY     AS  CHAR NO-UNDO.
DEF VAR INSURADD        AS  CHAR NO-UNDO.

DO WITH FRAME Main-Dlg:

   ASSIGN LI_STATION = INTEGER(GC_STATION)
       X          = "" 
       lc_list    = "".

            ASSIGN LL_FLGCAN   = FALSE
                   LL_FLGEXP   = FALSE
                   LL_FLGI     = FALSE
                   LL_FLGWEXP  = FALSE.


                    IF TG_INFORCE:SCREEN-VALUE = "YES" AND LOOKUP(POLCOM.Status_Code, "A,I,R,S") > 0 THEN DO:
                        FIND CODES WHERE CODES.Tbl_Name = "_POL-STATUS" AND CODES.Code = POLCOM.STATUS_CODE NO-LOCK NO-ERROR.
                          ASSIGN LC_TYPE = CODES.Eng_Full
                                 LL_FLGI = TRUE.
                    END.

                    IF TG_CANCELLED:SCREEN-VALUE = "YES" AND  LOOKUP(POLCOM.STATUS_CODE, "D,C") > 0 AND POLCOM.Status_Date >= D1 AND POLCOM.Status_Date <= D2 THEN DO:
                        FIND CODES WHERE CODES.Tbl_Name = "_POL-STATUS" AND CODES.Code = POLCOM.STATUS_CODE NO-LOCK NO-ERROR.
                          ASSIGN LC_TYPE   = CODES.Eng_Full
                                 LL_FLGCAN = TRUE.
                    END.
                        
                    IF TG_EXPIRED:SCREEN-VALUE = "YES" AND  POLCOM.STATUS_CODE = "X" and POLCOM.Expiry >= D1 and POLCOM.Expiry <= D2 THEN 
                            ASSIGN LL_FLGEXP = TRUE
                                   LC_TYPE   = "EXPIRED".

                    IF TG_WEXPIRE:SCREEN-VALUE = "YES" AND POLCOM.STATUS_CODE = "I" AND POLCOM.Expiry >= D1 and POLCOM.Expiry <= D2 THEN
                            ASSIGN LL_FLGWEXP = TRUE
                                   LC_TYPE    = "WILL EXPIRE".
                                   
    IF LL_FLGCAN OR LL_FLGEXP OR LL_FLGWEXP OR LL_FLGI THEN DO:
               
      FIND B-POLCOM2 WHERE RECID(B-POLCOM2) = RECID(B-POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-POLCOM2 THEN MESSAGE "Record is Locked by another user!" VIEW-AS ALERT-BOX WARNING.
        ELSE ASSIGN B-POLCOM2.FirstInception = B-POLCOM2.Inception.

        FIND B-POLCOM2 WHERE RECID(B-POLCOM2) = RECID(B-POLCOM) NO-LOCK NO-ERROR.
          
          IF ((B-POLCOM.FirstInception >= D1 AND B-POLCOM.FirstInception <= D2) OR
           ((IF B-POLCOM.STATUS_CODE = "C" THEN B-POLCOM.STATUS_Date ELSE B-POLCOM.Expiry) >= D1 
             AND B-POLCOM.FirstInception <= D1) ) THEN DO:
          
 
                               /* export data details */
                               FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN AND ADDRESS.ADR_SEQ = POLCOM.ADR_SEQ NO-LOCK NO-ERROR.
                                     IF AVAILABLE ADDRESS THEN ASSIGN VADDRESS = ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " + ADDRESS.Adr_Line3 + "  Tel:" + ADDRESS.Adr_Phone[1] + "-" + ADDRESS.Adr_Phone[2] + "-" + ADDRESS.Adr_Phone[3].
                                     ELSE ASSIGN VADDRESS = "".
                               FIND PERSONS WHERE PERSONS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
                                     IF AVAILABLE PERSONS THEN ASSIGN VPERSONS = PERSONS.Family + " " + PERSONS.Father + " " + PERSONS.FirstName.
                               FIND LOCATION WHERE LOCATION.Loc_Code = ADDRESS.Loc_Code NO-LOCK NO-ERROR.
                                     IF AVAILABLE LOCATION THEN ASSIGN LC_LOCATION = LOCATION.latin_Name.
                               FIND CODES WHERE CODES.Tbl_Name = "Activity" AND CODES.Code = PERSONS.BA_CODE NO-LOCK NO-ERROR.
                                     IF AVAILABLE CODES THEN ASSIGN LC_ACTIVITY = CODES.Eng_Full.
                               FIND ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN AND PERSONS.Col_Adr = ADDRESS.Adr_Seq NO-LOCK NO-ERROR.
                                     IF AVAILABLE ADDRESS THEN ASSIGN LC_TYP = IF ADDRESS.Adr_Type = "R" THEN "Residence" ELSE  "Business". 
                               FIND CURRENCY OF POLCOM NO-LOCK NO-ERROR.
                                     IF AVAILABLE CURRENCY THEN ASSIGN LC_CURRENCY = CURRENCY.Cur_Short. 
                               LI_NBR = LI_NBR + 1.
                               IF POLCOM.InsPin <> POLCOM.PIN THEN DO:
                                     FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.InsPIN NO-LOCK NO-ERROR.
                                     IF AVAILABLE ADDRESS THEN ASSIGN INSURADD = ADDRESS.Adr_Line1 + " " + ADDRESS.Adr_Line2 + " " + ADDRESS.Adr_Line3 + "  Tel:" + ADDRESS.Adr_Phone[1] + "-" + ADDRESS.Adr_Phone[2] + "-" + ADDRESS.Adr_Phone[3].
                               END.
                               ELSE ASSIGN INSURADD = "Same as P/h".
                               
                             EXPORT STREAM ESTREAM DELIMITER "," 
                                     POLCOM.Product       column-label "Product"       when tg_product  :checked = yes
                                     POLCOM.Policy_No     column-label "Policy No"     when tg_policyno :checked = yes
                                     POLCOM.Agt_Code      column-label "Agent Code"    when tg_agtcode  :checked = yes
                                     STRING(polcom.pin, ">>>>>>>9") + " - " +  polcom.policyname 
                                                          column-label "PolicyHolder"  when tg_polname  :checked = yes
                                     LC_LOCATION          column-label "Location"      when tg_location :checked = yes
                                     LC_TYP               column-label "Type"          when tg_type     :checked = yes
                                     LC_ACTIVITY          column-label "Activity"      when tg_activity :checked = yes
                                     VPERSONS             column-label "Insured"       when tg_insur    :checked = yes
                                     VADDRESS             column-label " Address"      when tg_address  :checked = yes 
                                     INSURADD             column-label "Add. Insured"  when tg_addinsur :checked = yes
                                     STRING(PERSONS.DOB_Month,"99") + "/" + STRING(PERSONS.DOB_Day,"99") + "/" + STRING(PERSONS.DOB_Year,"9999")
                                                          column-label "Date of Birth" when tg_dateb    :checked = yes
                                     POLCOM.Pay_Frq       column-label "Frq"           when tg_frq      :checked = yes
                                     LC_CURRENCY          column-label "Currency"      when tg_cur      :checked = yes
                                     POLCOM.Net_Frq       column-label "Net Premium"   when tg_net      :checked = yes
                                     POLCOM.Anl_Premium   column-label "Annual Premium" when tg_annual  :checked = yes
                                     POLCOM.Total_Premium column-label "Total Premium" when tg_tot      :checked = yes
                                     string(month(POLCOM.Inception),"99") + "/" + string(day(POLCOM.Inception),"99") + "/" + string(year(POLCOM.Inception),"9999")
                                                          column-label "Inception"     when tg_inception:checked = yes
                                     string (month(POLCOM.Expiry),"99") + "/" + string(day(POLCOM.Expiry),"99") + "/" + string(year(POLCOM.Expiry),"9999")
                                                          column-label "Expiry"        when tg_expiry   :checked = yes
                                     string (month(POLCOM.Next_Premium),"99") + "/" + string(day(POLCOM.Next_Premium),"99") + "/" + string(year(POLCOM.Next_Premium),"9999")
                                                          column-label "Next Renewal"  when tg_ren      :checked = yes
                                     LC_TYPE              column-label "Status"        when tg_state    :checked = yes.
                               
                               /* TEMPLATE CODE ***********************/
                               PROCESS EVENTS.
                               IF LL_Stopped THEN LEAVE.
                       /* END OF TEMPLATE CODE ****************/
        END . /* IF TEST DATE */
    END. /* IF LL_FLAG */
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Loop Main-Dlg 
PROCEDURE Loop :
/*------------------------------------------------------------------------------
  Purpose: this Procedure prepare the Temporary File to be Exported in Excel    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_STATION      AS  INT  NO-UNDO.
DEF BUFFER B-AGT FOR PRDREP.

DO WITH FRAME Main-Dlg:
    Assign pin RSFOR-2 AGTCODE TG_INTRODUCER PRODUCT.
    ASSIGN LI_STATION = INTEGER(GC_STATION).
    ASSIGN NCOL = 0.

    OUTPUT STREAM EStream TO C:\IMS\PolDet.Txt.

    EXPORT STREAM ESTREAM delimiter ","
                "Prod"           when tg_product:checked = yes
                "Policy"         when tg_policyno:checked = yes
                "Agent"          when tg_agtcode:checked = yes
                "Policy Holder"  when tg_polname:checked = yes
                "Location"       when tg_location:checked = yes
                "Type"           when tg_type:checked = yes
                "Activity"       when tg_activity:checked = yes
                "Insured"        when tg_insur:checked = yes
                "Address P/h"    when tg_address:checked = yes
                "Add Insured"    when tg_addinsur:checked = yes 
                "Date of Birth"  when tg_dateB:checked = yes
                "Frq"            when tg_frq:checked = yes
                "Cur"            when tg_cur:checked = yes
                "Net.Prem"       when tg_net:checked = yes
                "Ann.Prem"       when tg_annual:checked = yes
                "Tot.Prem"       when tg_tot:checked = yes
                "Inception"      when tg_inception:checked = yes
                "Expiry"         when tg_expiry:checked = yes
                "Next Ren"       when tg_Ren:checked = yes
                "Status"         when tg_state:checked = yes.
                          
    if tg_product  :checked = yes then NCol = NCol + 1.
    if tg_policyno :checked = yes then NCol = NCol + 1.
    if tg_agtcode  :checked = yes then NCol = NCol + 1.
    if tg_polname  :checked = yes then NCol = NCol + 1.
    if tg_location :checked = yes then NCol = NCol + 1.
    if tg_type     :checked = yes then NCol = NCol + 1.
    if tg_activity :checked = yes then NCol = NCol + 1.
    if tg_insur    :checked = yes then NCol = NCol + 1.
    if tg_addinsur :checked = yes then NCol = NCol + 1.
    if tg_address  :checked = yes then NCol = NCol + 1.
    if tg_dateB    :checked = yes then NCol = NCol + 1.
    if tg_frq      :checked = yes then NCol = NCol + 1.
    if tg_cur      :checked = yes then NCol = NCol + 1.
    if tg_net      :checked = yes then NCol = NCol + 1.
    if tg_annual   :checked = yes then NCol = NCol + 1.
    if tg_tot      :checked = yes then NCol = NCol + 1.
    if tg_inception:checked = yes then NCol = NCol + 1.
    if tg_expiry   :checked = yes then NCol = NCol + 1.
    if tg_ren      :checked = yes then NCol = NCol + 1.
    if tg_state    :checked = yes then NCol = NCol + 1.
    ASSIGN CCOL = ENTRY(NCOL + 1, "A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T", ",").

    IF PIN <> 0 THEN DO:
     
        FOR EACH POLCOM    WHERE POLCOM.PIN = PIN AND POLCOM.REC_TYPE = "1" NO-LOCK,
            EACH B-PRODUCT WHERE B-PRODUCT.STATION_NO  = LI_STATION 
                             AND B-PRODUCT.TYPE        =  "PR"
                             AND TRIM(B-PRODUCT.CODE1) =  POLCOM.PRODUCT
                             AND TRIM(B-PRODUCT.CODE2) <> ""             NO-LOCK,
            EACH B-AGENT   WHERE B-AGENT.STATION_NO    =  LI_STATION
                             AND B-AGENT.TYPE          = "AG"
                             AND B-AGENT.CODE1         = (IF TG_INTRODUCER AND TRIM(POLCOM.INTRODAGT)<>"" THEN POLCOM.INTRODAGT
                                                          ELSE POLCOM.AGT_CODE)
                             AND TRIM(B-AGENT.CODE2)   <> ""             NO-LOCK:
            
            RUN LOGIC (BUFFER POLCOM , BUFFER B-PRODUCT,BUFFER B-AGENT).
            RUN SETPROGRESSBAR(1).
        END. /* FOR EACH */
    END. /* if pin <> 0 */
    ELSE DO:    
        IF TRIM(PRODUCT) <> "" THEN DO:
        
            FOR EACH B-PRODUCT WHERE B-PRODUCT.STATION_NO  = LI_STATION 
                                 AND B-PRODUCT.TYPE        =  "PR"
                                 AND TRIM(B-PRODUCT.CODE2) <> ""  /*,*/
                                 /*AND TRIM(B-PRODUCT.CODE1) =  PRODUCT  */    NO-LOCK,                                 
                EACH POLCOM    WHERE POLCOM.REC_TYPE = "1" AND POLCOM.PRODUCT = B-PRODUCT.CODE1 NO-LOCK,
                EACH B-AGENT   WHERE B-AGENT.STATION_NO    =  LI_STATION
                                 AND B-AGENT.TYPE          = "AG"
                                 AND B-AGENT.CODE1         = (IF TG_INTRODUCER AND TRIM(POLCOM.INTRODAGT)<>"" THEN POLCOM.INTRODAGT
                                                              ELSE POLCOM.AGT_CODE)
                                 AND TRIM(B-AGENT.CODE2)   <> ""             NO-LOCK:
                
                RUN LOGIC (BUFFER POLCOM , BUFFER B-PRODUCT,BUFFER B-AGENT).
                RUN SETPROGRESSBAR(1).
            END. /* FOR EACH */
        END. /* PRODUCT */
        ELSE DO:
            IF TRIM(AGTCODE) <> "" AND NOT TG_INTRODUCER THEN DO:
                FOR EACH B-AGENT   WHERE B-AGENT.STATION_NO   = LI_STATION 
                               AND B-AGENT.TYPE    = "AG"
                               AND TRIM(B-AGENT.CODE2) <> "" 
                               /*AND TRIM(B-AGENT.CODE1) = AGTCODE*/ NO-LOCK,
                    EACH POLCOM    WHERE POLCOM.AGT_CODE      = TRIM(B-AGENT.CODE1)
                               AND POLCOM.REC_TYPE = "1"  NO-LOCK,
                    EACH B-PRODUCT WHERE B-PRODUCT.STATION_NO = LI_STATION 
                               AND B-PRODUCT.TYPE  = "PR" 
                               AND TRIM(B-PRODUCT.CODE1) = POLCOM.PRODUCT 
                               AND TRIM(B-PRODUCT.CODE2) <> "" NO-LOCK:

                    RUN LOGIC (BUFFER POLCOM , BUFFER B-PRODUCT,BUFFER B-AGENT).
                    RUN SETPROGRESSBAR(1).                
                END. /* FOR EACH */
            END.
            ELSE DO:
                FIND B-AGT WHERE B-AGT.STATION_NO = LI_STATION
                             AND B-AGT.TYPE = "AG"
                             AND TRIM(PRDREP.CODE2) <> "" NO-LOCK NO-ERROR.
                IF NOT AVAILABLE B-AGT THEN
                    FOR EACH B-PRODUCT WHERE B-PRODUCT.STATION_NO  = LI_STATION 
                                         AND B-PRODUCT.TYPE        =  "PR"
                                         AND TRIM(B-PRODUCT.CODE2) <> "" NO-LOCK,                                 
                        EACH POLCOM    WHERE POLCOM.REC_TYPE = "1" 
                                         AND POLCOM.PRODUCT = TRIM(B-PRODUCT.CODE1) NO-LOCK,
                        EACH B-AGENT   WHERE B-AGENT.STATION_NO    =  LI_STATION
                                         AND B-AGENT.TYPE          = "AG"
                                         AND B-AGENT.CODE1         = (IF TG_INTRODUCER AND TRIM(POLCOM.INTRODAGT)<>"" THEN POLCOM.INTRODAGT
                                                                      ELSE POLCOM.AGT_CODE)
                                         AND TRIM(B-AGENT.CODE2)   <> "" NO-LOCK:
                        RUN LOGIC (BUFFER POLCOM , BUFFER B-PRODUCT,BUFFER B-AGENT).
                        RUN SETPROGRESSBAR(1).
                    END. /* FOR EACH */
                ELSE  /* IF NOT AVAILABLE B-AGT */
                    FOR EACH B-AGENT   WHERE B-AGENT.STATION_NO   = LI_STATION 
                                         AND B-AGENT.TYPE    = "AG" 
                                         AND TRIM(B-AGENT.CODE2) <> "" NO-LOCK,
                        EACH POLCOM    WHERE POLCOM.AGT_CODE      = TRIM(B-AGENT.CODE1)
                                         AND POLCOM.REC_TYPE = "1"  NO-LOCK,
                        EACH B-PRODUCT WHERE B-PRODUCT.STATION_NO = LI_STATION 
                                         AND B-PRODUCT.TYPE  = "PR" 
                                         AND TRIM(B-PRODUCT.CODE1) = POLCOM.PRODUCT 
                                         AND TRIM(B-PRODUCT.CODE2) <> "" NO-LOCK:
    
                        RUN LOGIC (BUFFER POLCOM , BUFFER B-PRODUCT,BUFFER B-AGENT).
                        RUN SETPROGRESSBAR(1).                
                    RUN LOGIC (BUFFER POLCOM , BUFFER B-PRODUCT, BUFFER B-AGENT).
                    RUN SETPROGRESSBAR(1).
                END. /* FOR EACH */
            END.
        END. /*ELSE PRODUCT */
    END.
    OUTPUT STREAM Estream CLOSE.
END. /* DO WITH */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PeriodCalculate Main-Dlg 
PROCEDURE PeriodCalculate :
/*------------------------------------------------------------------------------
  Purpose:  To Calcul the period    
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LD_DATE1    as  DATE.
DEF VAR LD_DATE2    as  DATE.

    DO WITH FRAME Main-Dlg:

        ASSIGN cmbyear1 cmbyear2 cmbmonth1 cmbmonth2.    

        if INTEGER(cmbyear1 ) > integer (cmbyear2) then 
            Assign Cmbyear2:screen-value = cmbyear1:screen-value
                   Cmbyear2.
        if integer(cmbyear1) = integer(cmbyear2) then do:
            if cmbmonth1:Lookup(cmbmonth1) > cmbmonth2:Lookup(cmbmonth2) then 
                  Assign cmbmonth2:screen-value = cmbmonth1:screen-value
                         CmbMonth2.
        end .

        LD_DATE1 = date(cmbmonth1:lookup(cmbmonth1),1,integer(cmbyear1)).
        D1 = Ld_Date1.
        Run lib\lastdate.p (cmbmonth2:lookup(cmbmonth2),input integer(cmbyear2), output ld_date2).
        D2 = ld_Date2.

    END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAllClear Main-Dlg 
PROCEDURE SetAllClear :
/*------------------------------------------------------------------------------
  Purpose: To clear the prdrep,                             
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "DT".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "PR".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "BR".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AG".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AC".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AT".
    DELETE FROM PRDREP WHERE STATION_NO = INTEGER(GC_STATION) AND TYPE = "AA".

    RUN PeriodCalculate.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN /*chCtrlFrame:CONTROLS:ITEM(1):Value = 0*/
             /*lc_status:screen-value = trim(lc_status:screen-value)*/
             LC_STATUS   = "Wait..."
             pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   END.
      
/*             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total */ 
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTitle Main-Dlg 
PROCEDURE SetTitle :
/*------------------------------------------------------------------------------
  Purpose: sets the Title of the Xls file           
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
    ASSIGN RSFOR RSPRODUCT.
    ASSIGN VTITLE = "".
        ASSIGN VTITLE = "From " + string(d1,"99/99/9999") + " To " + string(d2,"99/99/9999"). 
    IF INTEGER(RSFOR) = 2 AND TRIM(PRODUCT) <> "" AND INTEGER(RSPRODUCT) = 1 THEN 
            ASSIGN VTITLE = IF TRIM(VTITLE) <> "" THEN " and " else "" + "For Branch " + 
                            PRODUCT + " " + LC_PRODUCT.
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateAgt Main-Dlg 
PROCEDURE UpdateAgt :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File for Type "AG"
  Parameters:  <none>
  Notes: 
------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.


DO WITH FRAME Main-Dlg:

ASSIGN RSFOR-2 RSAGT AGTCODE LC_AGTCODE.

/************** if AGENT **************/
/*    if rsFor-2 = 1 and Trim(AGTCODE) = "" and integer(RSAGT) = 2 then do:
        UPDATE PRDREP SET PRDREP.CODE2 = "XXX", PRDREP.DESCRIPTION = "All Agents" 
               WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG". 
    End.*/

    if rsFor-2 = 1 and Trim(AGTCODE) = "" and integer(RSAGT) = 1 then do:
        UPDATE PRDREP SET PRDREP.CODE2 = PRDREP.CODE1 
               WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG".  
   end. 

    if rsFor-2 = 1 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK :
            if PRDREP.CODE1 <> Trim(AGTCODE) then 
                ASSIGN PRDREP.CODE2 = "".
            else ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
        END.
    end.

/************** if AGT TYPE **************/

  if rsFor-2 = 2 and Trim(AGTCODE) = "" and integer(RSAGT) = 2 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS THEN DO:
                        FIND FIRST B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "AT"
                                             AND B-PRDREP.CODE1 = AGENTS.AGT_TYPE NO-LOCK NO-ERROR.
                        IF AVAILABLE B-PRDREP THEN DO:
                            ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        END.
                        ELSE ASSIGN PRDREP.CODE2 = "".
                END.
                ELSE ASSIGN PRDREP.CODE2 = "".
        END.
   END.
   
   if rsFor-2 = 2 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 then do:

        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS and AGENTS.AGT_TYPE = TRIM(AGTCODE) THEN 
                   ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
                ELSE ASSIGN PRDREP.CODE2 = "".
        END.
   end.

/*   if rsFor-2 = 2 and Trim(AGTCODE) <> "" and integer(RSAGT) = 2 then do:

        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS AND AGENTS.AGT_TYPE = TRIM(AGTCODE:SCREEN-VALUE) THEN 
                   ASSIGN PRDREP.CODE2 = TRIM(AGTCODE:SCREEN-VALUE)
                          PRDREP.DESCRIPTION = TRIM(LC_AGTCODE:SCREEN-VALUE).
                ELSE ASSIGN PRDREP.CODE2 = "".    
        END.
   end.*/

/************** if AGT AREA **************/

  if rsFor-2 = 3 and Trim(AGTCODE) = ""  and integer(RSAGT) = 2 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS THEN DO:
                        FIND FIRST B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "AA"
                                            AND B-PRDREP.CODE1 = AGENTS.AGT_AREA NO-LOCK NO-ERROR.
                        IF AVAILABLE B-PRDREP THEN DO:
                            ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        END.
                        ELSE ASSIGN PRDREP.CODE2 = "".
                END.
                ELSE ASSIGN PRDREP.CODE2 = "".                
        END.
   END.

   if rsFor-2 = 3 and Trim(AGTCODE) <> "" and integer(RSAGT) = 1 then do:
                                       
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS and AGENTS.AGT_AREA = TRIM(AGTCODE) THEN 
                   ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
                ELSE ASSIGN PRDREP.CODE2 = "".
        END.
   end.

/*   if rsFor-2 = 3 and Trim(AGTCODE) <> "" and integer(RSAGT) = 2 then do:

        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "AG" SHARE-LOCK:
                FIND FIRST AGENTS WHERE AGENTS.AGT_CODE = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE AGENTS AND AGENTS.AGT_AREA = TRIM(AGTCODE) THEN 
                   ASSIGN PRDREP.CODE2 = TRIM(AGTCODE)
                          PRDREP.DESCRIPTION = TRIM(LC_AGTCODE).
                ELSE ASSIGN PRDREP.CODE2 = "".    
        END.
   end.*/

/**** Update the XXX codes *****/
/*
FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "AG" :
        IF TRIM(PRDREP.CODE2) = "XXX" THEN ASSIGN PRDREP.DESCRIPTION = "Others".
        
END.  
FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "PR" :
        IF TRIM(PRDREP.CODE2) = "XXX" THEN ASSIGN PRDREP.DESCRIPTION = "Others".
END.  
*/

UPDATE PRDREP SET PRDREP.DESCRIPTION = "Others" 
       WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "AG" AND PRDREP.CODE2 = "XXX".

UPDATE PRDREP SET PRDREP.DESCRIPTION = "Others" 
       WHERE PRDREP.STATION_NO = INTEGER(GC_STATION) AND PRDREP.TYPE = "PR" AND PRDREP.CODE2 = "XXX".


   
/************** if ACCOUNT DESTINATION **************/
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDate Main-Dlg 
PROCEDURE UpdateDate :
/*------------------------------------------------------------------------------
  Purpose: Adds in the PRODREP file the DATE Records,decrybing all periods
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME Main-Dlg:
    
    Assign cmbyear1 cmbmonth1 cmbyear2 cmbmonth2.
    
Update-Date:
  Do:
    Run CreateProdRep(input "DT",input DTOS(d1 - 1), input DTOS(D2),input "For " + string(d1) + " To " + string(d2) ).
    Leave Update-date.
  end.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateProduct Main-Dlg 
PROCEDURE UpdateProduct :
/*------------------------------------------------------------------------------
  Purpose: Update PRDREP File for Type "PR"
  Parameters:  <none>
  Notes: 
------------------------------------------------------------------------------*/
DEF BUFFER B-PRDREP FOR PRDREP.

DO WITH FRAME Main-Dlg:
/************** if PRODUCT **************/
/******    if integer(rsFor:screen-value) = 1 and Trim(Product:screen-value) = "" 
                                       and integer(RSProduct:screen-value) = 2 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK :
            ASSIGN PRDREP.CODE2 = "XXX"
                   PRDREP.DESCRIPTION = "All Products". 
        END.                                           
    End.*****/

    if integer(rsFor:screen-value) = 1 and Trim(Product:screen-value) = ""
                                       and integer(RSProduct:screen-value) = 1 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK :
            ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
        END.
   end. 

    if integer(rsFor:screen-value) = 1 and Trim(Product:screen-value) <> ""
                                       and integer(RSProduct:screen-value) = 1 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK :
            if PRDREP.CODE1 <> Trim(Product:Screen-value) then 
                ASSIGN PRDREP.CODE2 = "".
            else ASSIGN PRDREP.CODE2 = PRDREP.CODE1.
        END.
    end.

/************** if BRANCH **************/

  if integer(rsFor:screen-value) = 2 and Trim(Product:screen-value) = ""
                                       and integer(RSProduct:screen-value) = 2 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
                FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE PRODUCT THEN DO:
                        FIND FIRST B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "BR"
                                            AND B-PRDREP.CODE1 = PRODUCT.BR_CODE NO-LOCK NO-ERROR.
                        IF AVAILABLE B-PRDREP THEN DO:
                            ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        END.
                        ELSE ASSIGN PRDREP.CODE2 = ""
                                    PRDREP.CODE1 = "".
                END.
                ELSE ASSIGN PRDREP.CODE2 = ""
                            PRDREP.CODE1 = "".                
        END.
   END.

   
   if integer(rsFor:screen-value) = 2 and Trim(Product:screen-value) <> ""
                                      and integer(RSProduct:screen-value) = 1 then do:
                                       
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
                FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE PRODUCT and PRODUCT.BR_CODE = TRIM(PRODUCT:SCREEN-VALUE) THEN 
                   ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
                ELSE ASSIGN PRDREP.CODE2 = ""
                            PRDREP.CODE1 ="".
        END.
   end.

/*****   if integer(rsFor:screen-value) = 2 and Trim(Product:screen-value) <> ""
                                       and integer(RSProduct:screen-value) = 2 then do:

        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
                FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE PRODUCT AND PRODUCT.BR_CODE = TRIM(PRODUCT:SCREEN-VALUE) THEN 
                   ASSIGN PRDREP.CODE2 = TRIM(PRODUCT:SCREEN-VALUE)
                          PRDREP.DESCRIPTION = TRIM(LC_PRODUCT:SCREEN-VALUE).
                ELSE ASSIGN PRDREP.CODE2 = ""
                            PRDREP.CODE1 = "".    
        END.
   end.*******/

/************** if ACCOUNT DESTINATION **************/

  if integer(rsFor:screen-value) = 3 and Trim(Product:screen-value) = ""
                                       and integer(RSProduct:screen-value) = 2 then do:
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
                FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE PRODUCT THEN DO:
                        FIND FIRST B-PRDREP WHERE B-PRDREP.STATION_NO = INTEGER(GC_Station) AND B-PRDREP.TYPE = "AC"
                                            AND B-PRDREP.CODE1 = PRODUCT.Acc_Dest NO-LOCK NO-ERROR.
                        IF AVAILABLE B-PRDREP THEN DO:
                            ASSIGN PRDREP.CODE2 = B-PRDREP.CODE2
                                   PRDREP.DESCRIPTION = B-PRDREP.DESCRIPTION.
                        END.
                        ELSE ASSIGN PRDREP.CODE2 = ""
                                    PRDREP.CODE1 = "".
                END.
                ELSE ASSIGN PRDREP.CODE2 = ""
                            PRDREP.CODE1 = "".                
        END.
   END.

   
   if integer(rsFor:screen-value) = 3 and Trim(Product:screen-value) <> ""
                                      and integer(RSProduct:screen-value) = 1 then do:
                                       
        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
                FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE PRODUCT and PRODUCT.ACC_DEST = TRIM(PRODUCT:SCREEN-VALUE) THEN 
                   ASSIGN PRDREP.CODE2 = PRDREP.CODE1.                               
                ELSE ASSIGN PRDREP.CODE2 = ""
                            PRDREP.CODE1 ="".
        END.
   end.

/*******   if integer(rsFor:screen-value) = 3 and Trim(Product:screen-value) <> ""
                                       and integer(RSProduct:screen-value) = 2 then do:

        FOR EACH PRDREP WHERE PRDREP.STATION_NO = INTEGER(GC_Station) AND PRDREP.TYPE = "PR" SHARE-LOCK:
                FIND PRODUCT WHERE PRODUCT.PRODUCT = PRDREP.CODE1 NO-LOCK NO-ERROR.
                IF AVAILABLE PRODUCT AND PRODUCT.ACC_DEST = TRIM(PRODUCT:SCREEN-VALUE) THEN 
                   ASSIGN PRDREP.CODE2 = TRIM(PRODUCT:SCREEN-VALUE)
                          PRDREP.DESCRIPTION = TRIM(LC_PRODUCT:SCREEN-VALUE).
                ELSE ASSIGN PRDREP.CODE2 = ""
                            PRDREP.CODE1 = "".    
        END.
   end.*******/
/************** if ACCOUNT DESTINATION **************/

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateType Main-Dlg 
PROCEDURE ValidateType :
/*------------------------------------------------------------------------------
  Purpose: To valid the type
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME Main-Dlg:
/*    if tg_inforce:screen-value = "no" and tg_cancelled:screen-value = "no" and tg_Expired:screen-value = "no"
       and tg_all:screen-value = "no"  then do:
           message "Please choose a Policy Status".
           APPLY "ENTRY" TO TG_inforce. 
           Return "ERROR".
    end.    */
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION DTOS Main-Dlg 
FUNCTION DTOS RETURNS CHARACTER
  ( /* parameter-definitions */
    input dDate as date) :
  
/*------------------------------------------------------------------------------
  Purpose: Date to string
    Notes:  
------------------------------------------------------------------------------*/
  
  DEF VAR cString AS CHAR NO-UNDO.
  
  /*ASSIGN cString = STRING(YEAR(dDate) ,"9999") + 
                   STRING(MONTH(dDate),"99")  +
                   STRING(DAY(dDate)  ,"99"). */
                   
  ASSIGN cString = STRING(dDate ,"99/99/9999")
         cString = SUBSTRING(cString,7,4) + SUBSTRING(cString,4,2) + SUBSTRING(cString,1,2). 
                     
  RETURN cString.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION SubMonth Main-Dlg 
FUNCTION SubMonth RETURNS DATE
  ( INPUT In_Date   AS DATE, INPUT nMonth AS INTEGER, INPUT lLast AS LOGICAL  /* parameter-definitions */ ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/

DEF VAR  In_Day      AS INTEGER NO-UNDO.
DEF VAR  In_Month    AS INTEGER NO-UNDO.
DEF VAR  In_Year     AS INTEGER NO-UNDO.
DEF VAR  New_Month   AS INTEGER NO-UNDO.
DEF VAR  Last_Day    AS INTEGER NO-UNDO.

   ASSIGN In_Day    = DAY(in_date)
          In_Month  = MONTH(in_date)
          In_Year   = YEAR(in_date)
          New_Month = In_Month + nMonth
          In_Year = In_Year - TRUNCATE(ABSOLUTE(New_Month) / 12, 0).
   
   IF New_Month <= 0 THEN  
      ASSIGN In_Year    = In_Year - 1   
             New_Month  = 12 - (ABSOLUTE(New_Month) MODULO 12).
             
   In_Date    = DATE(New_Month, 1, In_Year).
   
   RUN lib\LastDay.p (In_Date, OUTPUT Last_Day).
   IF lLast THEN 
      IN_Date = DATE(New_Month, Last_Day, In_Year).
   ELSE DO:
      IF Last_Day < In_Day 
         THEN   In_Day = Last_Day.
      IN_Date = DATE(New_Month, In_Day, In_Year).
   END.   

  RETURN IN_DATE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


