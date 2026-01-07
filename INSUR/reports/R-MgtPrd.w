&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF

&SCOPED-DEFINE REP_NAME     ""
&SCOPED-DEFINE REP_DESC     "Production"
&SCOPED-DEFINE PATH_NAME    "insur\reports\"
&SCOPED-DEFINE PROG_NAME    "R-MgtPrd.W"
&SCOPED-DEFINE REP_TEMP     "Prod.XLS"

DEF VAR LL_Halted           AS LOG  NO-UNDO.
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LI_Work             AS INT  NO-UNDO.

{incl\ExcelDef.i}

/* Local Variable Definitions ---  */ 
DEF VAR I                   AS INT  NO-UNDO.
DEF VAR LI_NBR              AS INT  NO-UNDO.
DEF VAR LC_FileName         AS CHAR NO-UNDO.

DEF VAR LC_COMBO            AS CHAR NO-UNDO.
DEF VAR LC_AGENCY           AS CHAR NO-UNDO.

DEF VAR LC_UnitsCodes       AS CHAR NO-UNDO.
DEF VAR LC_Unit             AS CHAR NO-UNDO.
DEF VAR LC_Branch           AS CHAR NO-UNDO.
DEF VAR LC_AccDest          AS CHAR NO-UNDO.
DEF VAR LC_Product          AS CHAR NO-UNDO.
DEF VAR LC_ProdList         AS CHAR NO-UNDO.
DEF VAR LI_NbrSelected      AS INT  NO-UNDO.

DEFINE TEMP-TABLE T-SELECTED NO-UNDO LIKE CODES.

DEF NEW SHARED TEMP-TABLE T-Prod
FIELD T-IssueDate    AS DATE
FIELD T-SubJournal   AS CHAR
FIELD T-Type         AS CHAR
FIELD T-Policy       AS CHAR
FIELD T-PolStatus    AS CHAR 
FIELD T-SubStatus    AS CHAR 
FIELD T-EndNo        AS INT
FIELD T-PIN          AS INT
FIELD T-Holder       AS CHAR 
FIELD T-Inception    AS DATE
FIELD T-Expiry       AS DATE
/*FIELD T-Cur          AS CHAR*/
FIELD T-FCNet        AS DEC
FIELD T-FCCharges    AS DEC
FIELD T-FCCost       AS DEC
FIELD T-FCFixStp     AS DEC
FIELD T-FCPropStp    AS DEC 
FIELD T-FCTax        AS DEC
FIELD T-FCTotal      AS DEC
FIELD T-LCNet        AS DEC
FIELD T-LCCharges    AS DEC
FIELD T-LCCost       AS DEC
FIELD T-LCFixStp     AS DEC
FIELD T-LCPropStp    AS DEC 
FIELD T-LCTax        AS DEC
FIELD T-LCTotal      AS DEC
FIELD T-AgtCode      AS CHAR
FIELD T-Agent        AS CHAR
FIELD T-AgencyNo     AS INT
FIELD T-Agency       AS CHAR
FIELD T-Registration AS CHAR FORMAT "X(30)"
FIELD T-MarketValue  AS CHAR
FIELD T-Old_Policy   AS CHAR
INDEX I-INDEX        
      T-SubJournal   ASCENDING      
      T-IssueDate    ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME ACC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACCDEST BRANCH PRODUCT T-SELECTED UNITS

/* Definitions for BROWSE ACC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-ACC-BRW ACCDEST.Acc_Dest 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ACC-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-ACC-BRW
&Scoped-define OPEN-QUERY-ACC-BRW OPEN QUERY ACC-BRW FOR EACH ACCDEST NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ACC-BRW ACCDEST
&Scoped-define FIRST-TABLE-IN-QUERY-ACC-BRW ACCDEST


/* Definitions for BROWSE BRANCH-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-BRANCH-BRW BRANCH.Br_Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRANCH-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-BRANCH-BRW
&Scoped-define OPEN-QUERY-BRANCH-BRW OPEN QUERY BRANCH-BRW FOR EACH BRANCH NO-LOCK.
&Scoped-define TABLES-IN-QUERY-BRANCH-BRW BRANCH
&Scoped-define FIRST-TABLE-IN-QUERY-BRANCH-BRW BRANCH


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODUCT ~
      WHERE PRODUCT.Group_Pol = FALSE ~
AND (PRODUCT.Issue_Unit = GC_UserDept ~
 OR CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit)) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODUCT


/* Definitions for BROWSE SEL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW T-SELECTED.Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-SEL-BRW
&Scoped-define OPEN-QUERY-SEL-BRW OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SEL-BRW T-SELECTED
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW T-SELECTED


/* Definitions for BROWSE UNITS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-UNITS-BRW UNITS.Unit_ID 
&Scoped-define ENABLED-FIELDS-IN-QUERY-UNITS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-UNITS-BRW
&Scoped-define OPEN-QUERY-UNITS-BRW OPEN QUERY UNITS-BRW FOR EACH UNITS ~
      WHERE LOOKUP(UNITS.Unit_ID, LC_UnitsCodes) > 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-UNITS-BRW UNITS
&Scoped-define FIRST-TABLE-IN-QUERY-UNITS-BRW UNITS


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-ACC-BRW}~
    ~{&OPEN-QUERY-BRANCH-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-SEL-BRW}~
    ~{&OPEN-QUERY-UNITS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cmb_agency LC_Agent LL_Agent LC_Select ~
MAIN-BRW SEL-BRW Btn_Print dFrom dTo Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS cmb_agency FL_Desc LC_AgtDes LC_Agent ~
LL_Agent LC_Select LC_Desc dFrom dTo LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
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

DEFINE BUTTON B_DeSelectAll 
     LABEL "<<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove All"
     FONT 4.

DEFINE BUTTON B_DeSelectOne 
     LABEL "<" 
     SIZE 5.2 BY 1.14 TOOLTIP "Remove Selected"
     FONT 4.

DEFINE BUTTON B_SelectAll 
     LABEL ">>" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print All"
     FONT 4.

DEFINE BUTTON B_SelectOne 
     LABEL ">" 
     SIZE 5.2 BY 1.14 TOOLTIP "Print Selected"
     FONT 4.

DEFINE VARIABLE cmb_agency AS CHARACTER FORMAT "X(3)":U INITIAL "0" 
     LABEL "Agency" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 12.4 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dFrom AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dTo AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 17.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FL_Desc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 49.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(4)":U 
     VIEW-AS FILL-IN 
     SIZE 9.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtDes AS CHARACTER FORMAT "X(256)":U INITIAL "All Agents" 
     VIEW-AS FILL-IN 
     SIZE 53 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_Desc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Issuing Unit" 
     VIEW-AS FILL-IN 
     SIZE 47.6 BY 1
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press the Print Button to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 73.4 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Select AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Products", "P",
"/Branch", "B",
"/Acc.Dest.", "A",
"/Iss. Unit", "U"
     SIZE 15 BY 3.33 TOOLTIP "View Products by"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 73.4 BY 2.29.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 96.2 BY 11.43.

DEFINE VARIABLE LL_Agent AS LOGICAL INITIAL no 
     LABEL "One Agent:" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.8 BY .81 TOOLTIP "Select One Agent Only?"
     FGCOLOR 0 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ACC-BRW FOR 
      ACCDEST SCROLLING.

DEFINE QUERY BRANCH-BRW FOR 
      BRANCH SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      PRODUCT SCROLLING.

DEFINE QUERY SEL-BRW FOR 
      T-SELECTED SCROLLING.

DEFINE QUERY UNITS-BRW FOR 
      UNITS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ACC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ACC-BRW Main-Dlg _STRUCTURED
  QUERY ACC-BRW DISPLAY
      ACCDEST.Acc_Dest COLUMN-LABEL "A/c Dest"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 6.62
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "A/c Destinations".

DEFINE BROWSE BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRANCH-BRW Main-Dlg _STRUCTURED
  QUERY BRANCH-BRW DISPLAY
      BRANCH.Br_Code COLUMN-LABEL "Brch.Cod" LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 6.62
         BGCOLOR 15 FGCOLOR 4 FONT 4 TOOLTIP "Insurance Branches".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      PRODUCT.Product COLUMN-FONT 4
      PRODUCT.Prod_Desc FORMAT "X(43)" COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 53.6 BY 9
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "All Insurance Products".

DEFINE BROWSE SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW Main-Dlg _STRUCTURED
  QUERY SEL-BRW DISPLAY
      T-SELECTED.Code COLUMN-LABEL " Print" FORMAT "X(5)" COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 COLUMN-FONT 4
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SIZE 13.6 BY 9.29
         BGCOLOR 15 FGCOLOR 9 FONT 4 TOOLTIP "Selected Products".

DEFINE BROWSE UNITS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS UNITS-BRW Main-Dlg _STRUCTURED
  QUERY UNITS-BRW NO-LOCK DISPLAY
      UNITS.Unit_ID COLUMN-LABEL "Issu. Unit"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 13.4 BY 6.62
         BGCOLOR 15 FGCOLOR 3 FONT 4 TOOLTIP "Issuing Units".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     cmb_agency AT ROW 1.38 COL 17.2 COLON-ALIGNED
     FL_Desc AT ROW 1.38 COL 30.8 COLON-ALIGNED NO-LABEL
     LC_AgtDes AT ROW 3.76 COL 30.6 COLON-ALIGNED NO-LABEL
     LC_Agent AT ROW 3.81 COL 17.4 COLON-ALIGNED NO-LABEL
     LL_Agent AT ROW 3.95 COL 2.4
     LC_Select AT ROW 6.38 COL 1.8 NO-LABEL
     MAIN-BRW AT ROW 6.38 COL 19.2
     SEL-BRW AT ROW 6.43 COL 81.2
     B_SelectAll AT ROW 7.38 COL 74.2
     B_SelectOne AT ROW 8.81 COL 74.2
     UNITS-BRW AT ROW 9.76 COL 2.4
     BRANCH-BRW AT ROW 9.86 COL 2.6
     ACC-BRW AT ROW 9.91 COL 2.6
     B_DeSelectOne AT ROW 11.95 COL 74.2
     B_DeSelectAll AT ROW 13.33 COL 74.2
     LC_Desc AT ROW 15.86 COL 30 COLON-ALIGNED
     Btn_Print AT ROW 18.57 COL 76.8 HELP
          "Generate Report"
     dFrom AT ROW 18.81 COL 12 COLON-ALIGNED
     dTo AT ROW 18.81 COL 41.2 COLON-ALIGNED
     Btn_Cancel AT ROW 20.38 COL 76.8
     LC_Status AT ROW 20.81 COL 1 NO-LABEL
     " View" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 5.48 COL 4.8
          FONT 6
     RECT-2 AT ROW 18.19 COL 1
     " Issue Date" VIEW-AS TEXT
          SIZE 14.4 BY .62 AT ROW 17.86 COL 5
          FONT 6
     RECT-74 AT ROW 5.81 COL 1.2
     SPACE(2.39) SKIP(4.89)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Production"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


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
/* BROWSE-TAB MAIN-BRW LC_Select Main-Dlg */
/* BROWSE-TAB SEL-BRW MAIN-BRW Main-Dlg */
/* BROWSE-TAB UNITS-BRW B_SelectOne Main-Dlg */
/* BROWSE-TAB BRANCH-BRW UNITS-BRW Main-Dlg */
/* BROWSE-TAB ACC-BRW BRANCH-BRW Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR BROWSE ACC-BRW IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       ACC-BRW:HIDDEN  IN FRAME Main-Dlg            = TRUE.

/* SETTINGS FOR BROWSE BRANCH-BRW IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       BRANCH-BRW:HIDDEN  IN FRAME Main-Dlg            = TRUE.

/* SETTINGS FOR BUTTON B_DeSelectAll IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectOne IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectAll IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectOne IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FL_Desc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       LC_Agent:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "Agent".

/* SETTINGS FOR FILL-IN LC_AgtDes IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Desc IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       LL_Agent:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "OneAgent".

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       SEL-BRW:PRIVATE-DATA IN FRAME Main-Dlg     = 
                "SEL-BRW".

/* SETTINGS FOR BROWSE UNITS-BRW IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       UNITS-BRW:HIDDEN  IN FRAME Main-Dlg            = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ACC-BRW
/* Query rebuild information for BROWSE ACC-BRW
     _TblList          = "ims.ACCDEST"
     _FldNameList[1]   > ims.ACCDEST.Acc_Dest
"ACCDEST.Acc_Dest" "A/c Dest" ? "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE ACC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRANCH-BRW
/* Query rebuild information for BROWSE BRANCH-BRW
     _TblList          = "ims.BRANCH"
     _FldNameList[1]   > ims.BRANCH.Br_Code
"BRANCH.Br_Code" "Brch.Cod" ? "character" ? ? ? ? ? 4 no ?
     _Query            is OPENED
*/  /* BROWSE BRANCH-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODUCT"
     _Where[1]         = "PRODUCT.Group_Pol = FALSE
AND (PRODUCT.Issue_Unit = GC_UserDept
 OR CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit))"
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" ? ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" ? "X(43)" "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW
/* Query rebuild information for BROWSE SEL-BRW
     _TblList          = "Temp-Tables.T-SELECTED"
     _FldNameList[1]   > Temp-Tables.T-SELECTED.Code
"T-SELECTED.Code" " Print" "X(5)" "character" 15 9 4 9 15 ? no ?
     _Query            is OPENED
*/  /* BROWSE SEL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE UNITS-BRW
/* Query rebuild information for BROWSE UNITS-BRW
     _TblList          = "ims.UNITS"
     _Options          = "NO-LOCK"
     _Where[1]         = "LOOKUP(UNITS.Unit_ID, LC_UnitsCodes) > 0"
     _FldNameList[1]   > ims.UNITS.Unit_ID
"UNITS.Unit_ID" "Issu. Unit" ? "character" ? ? ? ? ? ? no ""
     _Query            is OPENED
*/  /* BROWSE UNITS-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Production */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Production */
DO:
  apply "entry" to dFrom.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Production */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Production */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ACC-BRW
&Scoped-define SELF-NAME ACC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW Main-Dlg
ON ENTRY OF ACC-BRW IN FRAME Main-Dlg
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF ACC-BRW IN FRAME Main-Dlg
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ACC-BRW Main-Dlg
ON VALUE-CHANGED OF ACC-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE ACCDEST THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-DLG.
      IF LC_AccDest <> ACCDEST.Acc_Dest THEN DO:
         ASSIGN LC_AccDest = ACCDEST.Acc_Dest
                LC_Desc:LABEL = "A/c Dest"
                LC_Desc:SCREEN-VALUE = ACCDEST.Dest_Name
                LC_Desc:TOOLTIP = "A/c Destination"
                MAIN-BRW:TOOLTIP = ACCDEST.Dest_Name + " Products".
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Acc_Dest = LC_AccDest NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRANCH-BRW
&Scoped-define SELF-NAME BRANCH-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW Main-Dlg
ON ENTRY OF BRANCH-BRW IN FRAME Main-Dlg
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF BRANCH-BRW IN FRAME Main-Dlg
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRANCH-BRW Main-Dlg
ON VALUE-CHANGED OF BRANCH-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE BRANCH THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-DLG.
      IF LC_Branch <> BRANCH.Br_Code THEN DO:
         ASSIGN LC_Branch = BRANCH.Br_Code
                LC_Desc:LABEL = "Branch"
                LC_Desc:SCREEN-VALUE = BRANCH.Eng_Desc
                LC_Desc:TOOLTIP = "Branch Description"
                MAIN-BRW:TOOLTIP = BRANCH.Eng_Desc + " Products".
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Br_Code = LC_Branch NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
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
   
   ASSIGN dFrom dTo LC_STATUS.
        
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

   RUN SetProgressBar(0).
   
   FOR EACH T-Prod:
       DELETE T-Prod.
   END.

      ASSIGN Btn_Cancel:LABEL = "Stop"
          LC_Status:SCREEN-VALUE = "Generating Report..."
          LL_Halted = no.
   IF LC_AGENCY = "" THEN DO:
      IF NOT LL_AGENT THEN DO:
             RUN Generate.
      END.
      ELSE DO:
             RUN GenerateOneAgent.
      END.
   END.
   ELSE DO:
      IF NOT LL_AGENT THEN DO:
             RUN GenerateAgcAllAgent.
      END.
      ELSE DO:
             RUN GenerateAgcOneAgent.
      END.
   END.
   
   ASSIGN Lc_Status:SCREEN-VALUE = "".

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


&Scoped-define SELF-NAME B_DeSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll Main-Dlg
ON CHOOSE OF B_DeSelectAll IN FRAME Main-Dlg /* << */
DO:
   /*DISABLE Btn_Print WITH FRAME MAIN-DLG.*/
   FOR EACH T-SELECTED:
       DELETE T-SELECTED.
   END.
   LI_NbrSelected  = 0.
   DISABLE B_DeSelectAll B_DeSelectOne 
           WITH FRAME MAIN-DLG.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectOne Main-Dlg
ON CHOOSE OF B_DeSelectOne IN FRAME Main-Dlg /* < */
DO:
   LC_Work = T-SELECTED.Code.
   FIND CURRENT T-SELECTED EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-SELECTED THEN DO:
      /*DISABLE Btn_Print WITH FRAME MAIN-DLG.*/
      DELETE T-SELECTED.
      LI_NbrSelected  = LI_NbrSelected - 1.
      OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
      FIND LAST T-SELECTED WHERE T-SELECTED.Tbl_Name = ""
                              AND T-SELECTED.Code <= LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE T-SELECTED THEN DO:
         REPOSITION SEL-BRW TO RECID RECID(T-SELECTED).
         APPLY "ENTRY" TO SEL-BRW.
      END.
      ELSE 
         DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-DLG.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectAll Main-Dlg
ON CHOOSE OF B_SelectAll IN FRAME Main-Dlg /* >> */
DO:
   RUN SelectAll.
   /*DISABLE Btn_Print WITH FRAME MAIN-DLG.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectOne Main-Dlg
ON CHOOSE OF B_SelectOne IN FRAME Main-Dlg /* > */
DO:
   IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Code = PRODUCT.Product NO-LOCK)
      THEN DO:
      /*DISABLE Btn_Print WITH FRAME MAIN-DLG.*/
      CREATE T-SELECTED.
      ASSIGN T-SELECTED.Code = PRODUCT.Product
             LI_NbrSelected  = LI_NbrSelected + 1.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
   DISABLE B_SelectOne WITH FRAME MAIN-DLG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cmb_agency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cmb_agency Main-Dlg
ON VALUE-CHANGED OF cmb_agency IN FRAME Main-Dlg /* Agency */
DO:
   ASSIGN LC_COMBO = CMB_AGENCY
         CMB_AGENCY.
    
   ASSIGN LC_AGENCY = CMB_AGENCY.

   IF LC_AGENCY = "All" then do:
       ASSIGN FL_Desc:SCREEN-VALUE = "All Agencies".
       return no-apply.
   end.
   else do:
       find AGENCY where AGENCY.AgencyNo = INTEGER(LC_AGENCY) NO-LOCK NO-ERROR.
            ASSIGN FL_Desc:SCREEN-VALUE = AGENCY.AgencyName.
   end.    

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFrom Main-Dlg
ON LEAVE OF dFrom IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(dFrom:SCREEN-VALUE) = "/  /"  OR dFrom > TODAY OR dFrom < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFrom Main-Dlg
ON RETURN OF dFrom IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&SELF-NAME}.

  IF TRIM(dFrom:SCREEN-VALUE) = "/  /"  OR dFrom > TODAY OR dFrom < TODAY - 3600 THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dTo Main-Dlg
ON LEAVE OF dTo IN FRAME Main-Dlg /* To */
DO:
  ASSIGN {&SELF-NAME}.
   
  IF TRIM(dTo:SCREEN-VALUE) = "/  /" OR dTo > TODAY OR dTo < dFrom THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dTo Main-Dlg
ON RETURN OF dTo IN FRAME Main-Dlg /* To */
DO:
   ASSIGN {&SELF-NAME}.
   
  IF TRIM(dTo:SCREEN-VALUE) = "/  /" OR dTo > TODAY OR dTo < dFrom THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent Main-Dlg
ON HELP OF LC_Agent IN FRAME Main-Dlg
DO:
   RUN help\Agents.w (no, input-output LC_Work).
   IF LC_Work <> "" AND
      LC_Work <> ? THEN
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = ENTRY(1,LC_Work)
             LC_AgtDes:SCREEN-VALUE    = ENTRY(2,LC_Work).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent Main-Dlg
ON LEAVE OF LC_Agent IN FRAME Main-Dlg
DO:
   ASSIGN LC_Work = {&SELF-NAME}
          LC_Agent = CAPS(LC_Agent:SCREEN-VALUE)
          LC_Agent:SCREEN-VALUE = LC_Agent.
   IF LC_Work <> {&SELF-NAME} THEN 
      DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   ASSIGN LC_Agent = CAPS(LC_Agent:SCREEN-VALUE)
          LC_Agent:SCREEN-VALUE = LC_Agent
          LC_AgtDes = "All Agents".
   IF LC_Agent <> "" THEN DO:
      RUN lib\GetAName.p (LC_Agent, no, OUTPUT LC_AgtDes).
      IF RETURN-VALUE = "ERROR" THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      ASSIGN LC_AgtDes = "All Agents"
             LL_Agent  = no.
      DISABLE LC_Agent WITH FRAME MAIN-FRAME.
      DISPLAY LL_Agent WITH FRAME MAIN-FRAME.
   END.
   ASSIGN LC_AgtDes:SCREEN-VALUE = LC_AgtDes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Select Main-Dlg
ON VALUE-CHANGED OF LC_Select IN FRAME Main-Dlg
DO:
   ASSIGN LC_Select.
   RUN SetQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Agent Main-Dlg
ON VALUE-CHANGED OF LL_Agent IN FRAME Main-Dlg /* One Agent: */
DO:
   DISABLE Btn_Print WITH FRAME MAIN-FRAME.
   ASSIGN LL_Agent.
   IF LL_Agent THEN DO:
      ENABLE LC_Agent WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LC_Agent.
   END.
   ELSE DO:
      ASSIGN LC_Agent  = ""
             LC_AgtDes = "All Agents".
      DISABLE LC_Agent WITH FRAME MAIN-FRAME.
      DISPLAY LC_Agent LC_AgtDes WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON ENTRY OF MAIN-BRW IN FRAME Main-Dlg
DO:
   DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-DLG.
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO MAIN-BRW.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON RETURN OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Dlg
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE PRODUCT THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-DLG.
      IF CAN-FIND(T-SELECTED WHERE T-SELECTED.Tbl_Name = "" 
                               AND T-SELECTED.Code = PRODUCT.Product NO-LOCK) THEN
         DISABLE B_SelectOne WITH FRAME MAIN-DLG.
      ELSE 
         ENABLE B_SelectOne WITH FRAME MAIN-DLG.
      ASSIGN LC_Desc:LABEL = "Product"
             LC_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc
             LC_Desc:TOOLTIP = "Product Description".
   END.
   ELSE DO:
      DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-DLG.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW
&Scoped-define SELF-NAME SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Dlg
ON ENTRY OF SEL-BRW IN FRAME Main-Dlg
DO:
   DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-DLG.
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO SEL-BRW.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF SEL-BRW IN FRAME Main-Dlg
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Dlg
ON RETURN OF SEL-BRW IN FRAME Main-Dlg
DO:
   IF B_DeSelectOne:SENSITIVE THEN
      APPLY "CHOOSE" TO B_DeSelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Dlg
ON VALUE-CHANGED OF SEL-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE T-SELECTED THEN DO:
      ENABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-DLG.
      FIND PRODUCT WHERE PRODUCT.Product = T-SELECTED.Code NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN DO:
         ASSIGN LC_Desc:LABEL = "Product"
                LC_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc
                LC_Desc:TOOLTIP = "Product Description".
      END.
   END.
   ELSE DO:
      DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-DLG.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME UNITS-BRW
&Scoped-define SELF-NAME UNITS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW Main-Dlg
ON ENTRY OF UNITS-BRW IN FRAME Main-Dlg
DO:
    {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO SELF.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF UNITS-BRW IN FRAME Main-Dlg
DO:
   IF B_SelectAll:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectAll.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL UNITS-BRW Main-Dlg
ON VALUE-CHANGED OF UNITS-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE UNITS THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-DLG.
      IF LC_Unit <> UNITS.Unit_ID THEN DO:
         ASSIGN LC_Unit = UNITS.Unit_ID
                LC_Desc:LABEL = "Issuing Unit"
                LC_Desc:SCREEN-VALUE = UNITS.Unit_Name
                LC_Desc:TOOLTIP = "Issuing Unit"
                MAIN-BRW:TOOLTIP = "Products Issued by " + UNITS.Unit_Name.
         OPEN QUERY MAIN-BRW
                FOR EACH PRODUCT WHERE PRODUCT.Issue_Unit = LC_Unit NO-LOCK.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ACC-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
ASSIGN  LC_COMBO    = " All".
FOR EACH AGENCY WHERE AGENCY.AgencyStatus = "0" NO-LOCK:
   LC_COMBO = LC_COMBO + "," + STRING(AGENCY.AgencyNo,"999").
END.

ASSIGN LC_COMBO = SUBSTR(LC_COMBO,2)
  CMB_AGENCY:LIST-ITEMS = LC_COMBO
  CMB_AGENCY FL_DESC
  CMB_AGENCY = CMB_AGENCY:ENTRY(1)
  FL_DESC    = "All Agencies".

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:

DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:   
   ASSIGN dFrom = date(month(today),01,year(today))
          dTo   = TODAY.
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanPointersS Main-Dlg 
PROCEDURE CleanPointersS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LC_ProdList = "".
FOR EACH T-SELECTED NO-LOCK:
    LC_ProdList = LC_ProdList + "," + T-SELECTED.Code.
END.
IF LC_ProdList = "" THEN DO:
   MESSAGE "No Product was Selested!" SKIP
           "Please Select Product(s) and Retry" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
LC_ProdList = SUBSTR(LC_ProdList,2).
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
/*      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0.*/
   END.
END.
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
  DISPLAY cmb_agency FL_Desc LC_AgtDes LC_Agent LL_Agent LC_Select LC_Desc dFrom 
          dTo LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE cmb_agency LC_Agent LL_Agent LC_Select MAIN-BRW SEL-BRW Btn_Print 
         dFrom dTo Btn_Cancel 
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

DEF BUFFER B-PERSONS   FOR PERSONS.
DEF BUFFER B-POLSTATUS FOR CODES.
DEF BUFFER B-SUBSTATUS FOR CODES.
DEF VAR LD_RATE          AS DEC  NO-UNDO.
DEF VAR LC_TYPE          AS CHAR NO-UNDO.
DEF VAR LC_REGISTRATION  AS CHAR NO-UNDO.
DEF VAR LC_OLD_POLICY    AS CHAR NO-UNDO.
DEF VAR LC_MarketValue   AS CHAR  NO-UNDO.
DEF VAR TEST_RATE        AS DEC  NO-UNDO.

DEF VAR LC_MOTOR         AS CHAR INIT "04" NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "ProdH.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "Prod.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
   ASSIGN dFrom dTo
          Lc_Status:SCREEN-VALUE = "".
   ASSIGN LI_WORK = NUM-ENTRIES(LC_PRODLIST).
  
    DO I = 1 TO LI_WORK:
        LC_Product = ENTRY(i, LC_ProdList).
        FOR EACH SUBFYL    WHERE SUBFYL.Issued         >= dFrom
                             AND SUBFYL.Issued         <= dTo
                             AND SUBFYL.Product         = LC_Product NO-LOCK,
            EACH POLCOM    WHERE POLCOM.Pol_SerNo       = SUBFYL.POL_SERNO NO-LOCK,
            EACH B-POLSTATUS WHERE B-POLSTATUS.TBL_NAME = "_POL-STATUS"
                               AND B-POLSTATUS.CODE     = POLCOM.Status_Code NO-LOCK,
            EACH B-SUBSTATUS WHERE B-SUBSTATUS.TBL_NAME = "_SUB-STATUS"
                               AND B-SUBSTATUS.CODE     = SUBFYL.Sub_Status NO-LOCK,
            EACH PERSONS   WHERE PERSONS.Pin            = SUBFYL.PIN NO-LOCK,
            EACH AGENTS    WHERE AGENTS.Agt_Code        = SUBFYL.Agt_Code NO-LOCK,
            EACH B-PERSONS WHERE B-PERSONS.Pin          = AGENTS.PIN NO-LOCK,
            EACH CURRENCY  WHERE CURRENCY.Cur_Code      = SUBFYL.Cur_Code NO-LOCK,
            EACH AGENCY    WHERE AGENCY.AgencyNo        = SUBFYL.AgencyNo NO-LOCK:
            ASSIGN LC_REGISTRATION = ""
                   LC_MarketValue  = ""
                   LC_OLD_POLICY   = "".
            IF LOOKUP(SUBFYL.Acc_Dest,LC_MOTOR) > 0 THEN DO:
               FIND POLPORTF WHERE POLPORTF.Product = POLCOM.Product 
                    AND POLPORTF.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
               IF AVAILABLE POLPORTF THEN
                  LC_OLD_POLICY =  POLPORTF.SourcePolicyNo.    
               FIND SMAMVI WHERE SMAMVI.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND   SMAMVI.SMA_No = 1 NO-LOCK NO-ERROR.
               IF AVAILABLE SMAMVI THEN 
                  ASSIGN LC_REGISTRATION = TRIM(SMAMVI.PlateNo)
                         LC_MarketValue  = TRIM(STRING(SMAMVI.MarketValue,">>>,>>>,>>9")).          
/*               FIND POLATM  WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND   POLATM.SMA_No = 1 
                               AND   POLATM.Cover  = "MVL" NO-LOCK NO-ERROR.
               IF AVAILABLE POLATM THEN 
                  ASSIGN LC_Sum_Ins = TRIM(STRING(POLATM.SI_Amt,">>>,>>>,>>9")).*/
               END.   
                RUN LIB\GETCYRAT.P(SUBFYL.Issued,"02", OUTPUT LD_RATE).
                IF SUBFYL.CUR_CODE = "02" THEN
                    ASSIGN TEST_RATE = LD_RATE.
                ELSE
                    RUN LIB\GETCYRAT.P(SUBFYL.Issued, SUBFYL.CUR_CODE, OUTPUT TEST_RATE).
                  /*  ASSIGN TEST_RATE = 1.*/
                
                IF STRING(POLCOM.POLICY_SEQ,"9999") = "0000" THEN DO:
                                                           ASSIGN LC_Type = "New".
                                                           END.
                ELSE IF SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) <> "00" THEN DO:
                                                           ASSIGN LC_Type = "Endors.".
                                                           END.
                ELSE IF SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),1,2) <> "00"
                        AND SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) = "00" THEN DO:
                                                           ASSIGN LC_Type = "Renew".
                                                           END.
                                                           
                IF LC_TYPE = "New" AND SUBFYL.Endors_No > 0 THEN ASSIGN LC_Type = "Endors.".                
                IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".
                
                   
                /*IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".
                ELSE IF SUBFYL.SUB_TYPE = "0" 
                    OR (SUBFYL.SUB_TYPE = "1" AND POLCOM.POLICY_SEQ MODULO 100 = 0)
                    OR  SUBFYL.SUB_TYPE = "3" THEN ASSIGN LC_Type = "New".
                ELSE ASSIGN LC_TYPE = "Endor.".
                IF LC_Type = "New" AND SUBFYL.Endors_No > 0 THEN ASSIGN LC_Type = "Renewal". 
                                         IF SUBFYL.FC_TOTAL < 0 THEN ASSIGN LC_TYPE = "Cancel./Refund".
                ELSE IF (SUBFYL.FC_total > 0 AND SUBFYL.Endors_No = 0) THEN ASSIGN LC_Type = "New".
                ELSE IF (SUBFYL.FC_total > 0 AND SUBFYL.Endors_No > 0) THEN ASSIGN LC_TYPE = "Endors./Renew.".*/
     
                CREATE T-Prod.
                ASSIGN T-IssueDate  = SUBFYL.Issued
                       T-SubJournal = SUBFYL.Sub_Journal
                       T-Type       = LC_TYPE
                       T-Policy     = SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>>9"))
                       T-PolStatus  = B-POLSTATUS.Eng_Full 
                       T-SubStatus  = B-SUBSTATUS.Eng_Full 
                       T-EndNo      = SUBFYL.Endors_No
                       T-PIN        = SUBFYL.PIN
                       T-Holder     = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
                       T-Inception  = SUBFYL.Inception 
                       T-Expiry     = SUBFYL.Expiry
                       /*T-Cur        = CURRENCY.Cur_Short*/
                       T-FCNet      = ROUND((SUBFYL.FC_Net * TEST_RATE) / LD_RATE,2)
                       T-FCCharges  = ROUND((SUBFYL.FC_Charges * TEST_RATE) / LD_RATE,2)
                       T-FCCost     = ROUND((SUBFYL.FC_Cost * TEST_RATE) / LD_RATE,2)
                       T-FCFixStp   = ROUND((SUBFYL.FC_Fixed * TEST_RATE) / LD_RATE,2)
                       T-FCPropStp  = ROUND((SUBFYL.FC_Stamps * TEST_RATE) / LD_RATE,2)
                       T-FCTax      = ROUND((SUBFYL.FC_Tax * TEST_RATE) / LD_RATE,2)
                       T-FCTotal    = ROUND((SUBFYL.FC_Total * TEST_RATE) / LD_RATE,2)
                       T-LCNet      = SUBFYL.LC_Net
                       T-LCCharges  = SUBFYL.LC_Charges
                       T-LCCost     = SUBFYL.LC_Cost
                       T-LCFixStp   = SUBFYL.LC_Fixed
                       T-LCPropStp  = SUBFYL.LC_Stamps 
                       T-LCTax      = SUBFYL.LC_Tax 
                       T-LCTotal    = SUBFYL.LC_Total
                       T-AgtCode    = SUBFYL.Agt_Code
                       T-Agent      = B-PERSONS.FirstName + " " + B-PERSONS.Father + " " + B-PERSONS.Family
                       T-AgencyNo   = SUBFYL.AgencyNo
                       T-Agency     = AGENCY.AgencyName     
                       T-Registration = lc_Registration
                       T-MarketValue  = LC_MarketValue
                       T-Old_Policy   = LC_OLD_POLICY.
            ASSIGN LI_Nbr   = LI_NBR + 1.
            RUN SetProgressBar(LI_NBR).                         
        END.
    END. /* DO LOOP*/
FOR EACH T-Prod NO-LOCK USE-INDEX I-INDEX
                        BREAK BY T-Prod.T-IssueDate BY T-Prod.T-SubJournal:
    EXPORT STREAM DataStream DELIMITER ","
        T-Prod.T-Type
        T-Prod.T-Policy
        T-Prod.T-PolStatus
        T-Prod.T-SubStatus
        T-Prod.T-EndNo
        T-Prod.T-IssueDate
        T-Prod.T-PIN
        T-Prod.T-Holder
        T-Prod.T-Inception
        T-Prod.T-Expiry
        /*T-Prod.T-Cur*/
        T-Prod.T-FCNet
        T-Prod.T-FCCharges
        T-Prod.T-FCCost
        T-Prod.T-FCFixStp
        T-Prod.T-FCPropStp
        T-Prod.T-FCTax
        T-Prod.T-FCTotal
        T-Prod.T-LCNet
        T-Prod.T-LCCharges
        T-Prod.T-LCCost
        T-Prod.T-LCFixStp
        T-Prod.T-LCPropStp
        T-Prod.T-LCTax
        T-Prod.T-LCTotal
        T-Prod.T-AgtCode
        T-Prod.T-Agent
        T-Prod.T-AgencyNo  
        T-Prod.T-Agency
        T-PROD.T-Registration
        T-PROD.T-MarketValue
        T-PROD.T-Old_Policy.
END.

END.  /* DO WITH FRAME */
OUTPUT STREAM DataStream CLOSE.

IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "Prod.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "Prod.xls"
       cXLSCaption = "IMS.2 Production"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

FOR EACH T-Prod:
  DELETE T-Prod.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateagcAllAgent Main-Dlg 
PROCEDURE GenerateagcAllAgent :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-PERSONS   FOR PERSONS.
DEF BUFFER B-POLSTATUS FOR CODES.
DEF BUFFER B-SUBSTATUS FOR CODES.
DEF VAR LD_RATE          AS DEC  NO-UNDO.
DEF VAR LC_TYPE          AS CHAR NO-UNDO.
DEF VAR LC_REGISTRATION  AS CHAR NO-UNDO.
DEF VAR LC_OLD_POLICY    AS CHAR NO-UNDO.
DEF VAR LC_MarketValue   AS CHAR  NO-UNDO.
DEF VAR TEST_RATE        AS DEC  NO-UNDO.

DEF VAR LC_MOTOR         AS CHAR INIT "04" NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "ProdH.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "Prod.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
   ASSIGN dFrom dTo
          Lc_Status:SCREEN-VALUE = "".
   ASSIGN LI_WORK = NUM-ENTRIES(LC_PRODLIST).
  
    DO I = 1 TO LI_WORK:
        LC_Product = ENTRY(i, LC_ProdList).
        FOR EACH SUBFYL    WHERE SUBFYL.Issued         >= dFrom
                             AND SUBFYL.Issued         <= dTo
                             AND SUBFYL.Product         = LC_Product 
                             AND SUBFYL.AgencyNo        = INT(LC_AGENCY) NO-LOCK,
            EACH POLCOM    WHERE POLCOM.Pol_SerNo       = SUBFYL.POL_SERNO NO-LOCK,
            EACH B-POLSTATUS WHERE B-POLSTATUS.TBL_NAME = "_POL-STATUS"
                               AND B-POLSTATUS.CODE     = POLCOM.Status_Code NO-LOCK,
            EACH B-SUBSTATUS WHERE B-SUBSTATUS.TBL_NAME = "_SUB-STATUS"
                               AND B-SUBSTATUS.CODE     = SUBFYL.Sub_Status NO-LOCK,
            EACH PERSONS   WHERE PERSONS.Pin            = SUBFYL.PIN NO-LOCK,
            EACH AGENTS    WHERE AGENTS.Agt_Code        = SUBFYL.Agt_Code NO-LOCK,
            EACH B-PERSONS WHERE B-PERSONS.Pin          = AGENTS.PIN NO-LOCK,
            EACH CURRENCY  WHERE CURRENCY.Cur_Code      = SUBFYL.Cur_Code NO-LOCK,
            EACH AGENCY    WHERE AGENCY.AgencyNo        = SUBFYL.AgencyNo NO-LOCK:
            ASSIGN LC_REGISTRATION = ""
                   LC_MarketValue  = ""
                   LC_OLD_POLICY   = "".
            IF LOOKUP(SUBFYL.Acc_Dest,LC_MOTOR) > 0 THEN DO:
               FIND POLPORTF WHERE POLPORTF.Product = POLCOM.Product 
                    AND POLPORTF.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
               IF AVAILABLE POLPORTF THEN
                  LC_OLD_POLICY =  POLPORTF.SourcePolicyNo.    
               FIND SMAMVI WHERE SMAMVI.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND   SMAMVI.SMA_No = 1 NO-LOCK NO-ERROR.
               IF AVAILABLE SMAMVI THEN 
                  ASSIGN LC_REGISTRATION = TRIM(SMAMVI.PlateNo)
                         LC_MarketValue  = TRIM(STRING(SMAMVI.MarketValue,">>>,>>>,>>9")).          
/*               FIND POLATM  WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND   POLATM.SMA_No = 1 
                               AND   POLATM.Cover  = "MVL" NO-LOCK NO-ERROR.
               IF AVAILABLE POLATM THEN 
                  ASSIGN LC_Sum_Ins = TRIM(STRING(POLATM.SI_Amt,">>>,>>>,>>9")).*/
               END.   
                RUN LIB\GETCYRAT.P(SUBFYL.Issued,"02", OUTPUT LD_RATE).
                IF SUBFYL.CUR_CODE = "02" THEN
                    ASSIGN TEST_RATE = LD_RATE.
                ELSE
                    RUN LIB\GETCYRAT.P(SUBFYL.Issued, SUBFYL.CUR_CODE, OUTPUT TEST_RATE).
                  /*  ASSIGN TEST_RATE = 1.*/
                
                IF STRING(POLCOM.POLICY_SEQ,"9999") = "0000" THEN DO:
                                                           ASSIGN LC_Type = "New".
                                                           END.
                ELSE IF SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) <> "00" THEN DO:
                                                           ASSIGN LC_Type = "Endors.".
                                                           END.
                ELSE IF SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),1,2) <> "00"
                        AND SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) = "00" THEN DO:
                                                           ASSIGN LC_Type = "Renew".
                                                           END.
                                                           
                IF LC_TYPE = "New" AND SUBFYL.Endors_No > 0 THEN ASSIGN LC_Type = "Endors.".                
                IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".
                
                   
                /*IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".
                ELSE IF SUBFYL.SUB_TYPE = "0" 
                    OR (SUBFYL.SUB_TYPE = "1" AND POLCOM.POLICY_SEQ MODULO 100 = 0)
                    OR  SUBFYL.SUB_TYPE = "3" THEN ASSIGN LC_Type = "New".
                ELSE ASSIGN LC_TYPE = "Endor.".
                IF LC_Type = "New" AND SUBFYL.Endors_No > 0 THEN ASSIGN LC_Type = "Renewal". 
                                         IF SUBFYL.FC_TOTAL < 0 THEN ASSIGN LC_TYPE = "Cancel./Refund".
                ELSE IF (SUBFYL.FC_total > 0 AND SUBFYL.Endors_No = 0) THEN ASSIGN LC_Type = "New".
                ELSE IF (SUBFYL.FC_total > 0 AND SUBFYL.Endors_No > 0) THEN ASSIGN LC_TYPE = "Endors./Renew.".*/
     
                CREATE T-Prod.
                ASSIGN T-IssueDate  = SUBFYL.Issued
                       T-SubJournal = SUBFYL.Sub_Journal
                       T-Type       = LC_TYPE
                       T-Policy     = SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>>9"))
                       T-PolStatus  = B-POLSTATUS.Eng_Full 
                       T-SubStatus  = B-SUBSTATUS.Eng_Full 
                       T-EndNo      = SUBFYL.Endors_No
                       T-PIN        = SUBFYL.PIN
                       T-Holder     = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
                       T-Inception  = SUBFYL.Inception 
                       T-Expiry     = SUBFYL.Expiry
                       /*T-Cur        = CURRENCY.Cur_Short*/
                       T-FCNet      = ROUND((SUBFYL.FC_Net * TEST_RATE) / LD_RATE,2)
                       T-FCCharges  = ROUND((SUBFYL.FC_Charges * TEST_RATE) / LD_RATE,2)
                       T-FCCost     = ROUND((SUBFYL.FC_Cost * TEST_RATE) / LD_RATE,2)
                       T-FCFixStp   = ROUND((SUBFYL.FC_Fixed * TEST_RATE) / LD_RATE,2)
                       T-FCPropStp  = ROUND((SUBFYL.FC_Stamps * TEST_RATE) / LD_RATE,2)
                       T-FCTax      = ROUND((SUBFYL.FC_Tax * TEST_RATE) / LD_RATE,2)
                       T-FCTotal    = ROUND((SUBFYL.FC_Total * TEST_RATE) / LD_RATE,2)
                       T-LCNet      = SUBFYL.LC_Net
                       T-LCCharges  = SUBFYL.LC_Charges
                       T-LCCost     = SUBFYL.LC_Cost
                       T-LCFixStp   = SUBFYL.LC_Fixed
                       T-LCPropStp  = SUBFYL.LC_Stamps 
                       T-LCTax      = SUBFYL.LC_Tax 
                       T-LCTotal    = SUBFYL.LC_Total
                       T-AgtCode    = SUBFYL.Agt_Code
                       T-Agent      = B-PERSONS.FirstName + " " + B-PERSONS.Father + " " + B-PERSONS.Family
                       T-AgencyNo   = SUBFYL.AgencyNo
                       T-Agency     = AGENCY.AgencyName     
                       T-Registration = lc_Registration
                       T-MarketValue  = LC_MarketValue
                       T-Old_Policy   = LC_OLD_POLICY.
            ASSIGN LI_Nbr   = LI_NBR + 1.
            RUN SetProgressBar(LI_NBR).                         
        END.
    END. /* DO LOOP*/
FOR EACH T-Prod NO-LOCK USE-INDEX I-INDEX
                        BREAK BY T-Prod.T-IssueDate BY T-Prod.T-SubJournal:
    EXPORT STREAM DataStream DELIMITER ","
        T-Prod.T-Type
        T-Prod.T-Policy
        T-Prod.T-PolStatus
        T-Prod.T-SubStatus
        T-Prod.T-EndNo
        T-Prod.T-IssueDate
        T-Prod.T-PIN
        T-Prod.T-Holder
        T-Prod.T-Inception
        T-Prod.T-Expiry
        /*T-Prod.T-Cur*/
        T-Prod.T-FCNet
        T-Prod.T-FCCharges
        T-Prod.T-FCCost
        T-Prod.T-FCFixStp
        T-Prod.T-FCPropStp
        T-Prod.T-FCTax
        T-Prod.T-FCTotal
        T-Prod.T-LCNet
        T-Prod.T-LCCharges
        T-Prod.T-LCCost
        T-Prod.T-LCFixStp
        T-Prod.T-LCPropStp
        T-Prod.T-LCTax
        T-Prod.T-LCTotal
        T-Prod.T-AgtCode
        T-Prod.T-Agent
        T-Prod.T-AgencyNo  
        T-Prod.T-Agency
        T-PROD.T-Registration
        T-PROD.T-MarketValue
        T-PROD.T-Old_Policy.
END.

END.  /* DO WITH FRAME */
OUTPUT STREAM DataStream CLOSE.

IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "Prod.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "Prod.xls"
       cXLSCaption = "IMS.2 Production"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

FOR EACH T-Prod:
  DELETE T-Prod.
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateAgcOneAgent Main-Dlg 
PROCEDURE GenerateAgcOneAgent :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-PERSONS   FOR PERSONS.
DEF BUFFER B-POLSTATUS FOR CODES.
DEF BUFFER B-SUBSTATUS FOR CODES.
DEF VAR LD_RATE          AS DEC  NO-UNDO.
DEF VAR LC_TYPE          AS CHAR NO-UNDO.
DEF VAR LC_REGISTRATION  AS CHAR NO-UNDO.
DEF VAR LC_OLD_POLICY    AS CHAR NO-UNDO.
DEF VAR LC_MarketValue   AS CHAR  NO-UNDO.
DEF VAR TEST_RATE        AS DEC  NO-UNDO.

DEF VAR LC_MOTOR         AS CHAR INIT "04" NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "ProdH.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "Prod.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
   ASSIGN dFrom dTo
          Lc_Status:SCREEN-VALUE = "".
   ASSIGN LI_WORK = NUM-ENTRIES(LC_PRODLIST).
  
    DO I = 1 TO LI_WORK:
        LC_Product = ENTRY(i, LC_ProdList).
        FOR EACH SUBFYL    WHERE SUBFYL.Issued         >= dFrom
                             AND SUBFYL.Issued         <= dTo
                             AND SUBFYL.Product         = LC_Product 
                             AND SUBFYL.AgencyNo        = INT(LC_AGENCY) 
                             AND SUBFYL.Agt_Code        = LC_Agent NO-LOCK,
            EACH POLCOM    WHERE POLCOM.Pol_SerNo       = SUBFYL.POL_SERNO NO-LOCK,
            EACH B-POLSTATUS WHERE B-POLSTATUS.TBL_NAME = "_POL-STATUS"
                               AND B-POLSTATUS.CODE     = POLCOM.Status_Code NO-LOCK,
            EACH B-SUBSTATUS WHERE B-SUBSTATUS.TBL_NAME = "_SUB-STATUS"
                               AND B-SUBSTATUS.CODE     = SUBFYL.Sub_Status NO-LOCK,
            EACH PERSONS   WHERE PERSONS.Pin            = SUBFYL.PIN NO-LOCK,
            EACH AGENTS    WHERE AGENTS.Agt_Code        = SUBFYL.Agt_Code NO-LOCK,
            EACH B-PERSONS WHERE B-PERSONS.Pin          = AGENTS.PIN NO-LOCK,
            EACH CURRENCY  WHERE CURRENCY.Cur_Code      = SUBFYL.Cur_Code NO-LOCK,
            EACH AGENCY    WHERE AGENCY.AgencyNo        = SUBFYL.AgencyNo NO-LOCK:
            ASSIGN LC_REGISTRATION = ""
                   LC_MarketValue  = ""
                   LC_OLD_POLICY   = "".
            IF LOOKUP(SUBFYL.Acc_Dest,LC_MOTOR) > 0 THEN DO:
               FIND POLPORTF WHERE POLPORTF.Product = POLCOM.Product 
                    AND POLPORTF.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
               IF AVAILABLE POLPORTF THEN
                  LC_OLD_POLICY =  POLPORTF.SourcePolicyNo.    
               FIND SMAMVI WHERE SMAMVI.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND   SMAMVI.SMA_No = 1 NO-LOCK NO-ERROR.
               IF AVAILABLE SMAMVI THEN 
                  ASSIGN LC_REGISTRATION = TRIM(SMAMVI.PlateNo)
                         LC_MarketValue  = TRIM(STRING(SMAMVI.MarketValue,">>>,>>>,>>9")).          
/*               FIND POLATM  WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND   POLATM.SMA_No = 1 
                               AND   POLATM.Cover  = "MVL" NO-LOCK NO-ERROR.
               IF AVAILABLE POLATM THEN 
                  ASSIGN LC_Sum_Ins = TRIM(STRING(POLATM.SI_Amt,">>>,>>>,>>9")).*/
               END.   
                RUN LIB\GETCYRAT.P(SUBFYL.Issued,"02", OUTPUT LD_RATE).
                IF SUBFYL.CUR_CODE = "02" THEN
                    ASSIGN TEST_RATE = LD_RATE.
                ELSE
                    RUN LIB\GETCYRAT.P(SUBFYL.Issued, SUBFYL.CUR_CODE, OUTPUT TEST_RATE).
                  /*  ASSIGN TEST_RATE = 1.*/
                
                IF STRING(POLCOM.POLICY_SEQ,"9999") = "0000" THEN DO:
                                                           ASSIGN LC_Type = "New".
                                                           END.
                ELSE IF SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) <> "00" THEN DO:
                                                           ASSIGN LC_Type = "Endors.".
                                                           END.
                ELSE IF SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),1,2) <> "00"
                        AND SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) = "00" THEN DO:
                                                           ASSIGN LC_Type = "Renew".
                                                           END.
                                                           
                IF LC_TYPE = "New" AND SUBFYL.Endors_No > 0 THEN ASSIGN LC_Type = "Endors.".                
                IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".
                
                   
                /*IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".
                ELSE IF SUBFYL.SUB_TYPE = "0" 
                    OR (SUBFYL.SUB_TYPE = "1" AND POLCOM.POLICY_SEQ MODULO 100 = 0)
                    OR  SUBFYL.SUB_TYPE = "3" THEN ASSIGN LC_Type = "New".
                ELSE ASSIGN LC_TYPE = "Endor.".
                IF LC_Type = "New" AND SUBFYL.Endors_No > 0 THEN ASSIGN LC_Type = "Renewal". 
                                         IF SUBFYL.FC_TOTAL < 0 THEN ASSIGN LC_TYPE = "Cancel./Refund".
                ELSE IF (SUBFYL.FC_total > 0 AND SUBFYL.Endors_No = 0) THEN ASSIGN LC_Type = "New".
                ELSE IF (SUBFYL.FC_total > 0 AND SUBFYL.Endors_No > 0) THEN ASSIGN LC_TYPE = "Endors./Renew.".*/
     
                CREATE T-Prod.
                ASSIGN T-IssueDate  = SUBFYL.Issued
                       T-SubJournal = SUBFYL.Sub_Journal
                       T-Type       = LC_TYPE
                       T-Policy     = SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>>9"))
                       T-PolStatus  = B-POLSTATUS.Eng_Full 
                       T-SubStatus  = B-SUBSTATUS.Eng_Full 
                       T-EndNo      = SUBFYL.Endors_No
                       T-PIN        = SUBFYL.PIN
                       T-Holder     = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
                       T-Inception  = SUBFYL.Inception 
                       T-Expiry     = SUBFYL.Expiry
                       /*T-Cur        = CURRENCY.Cur_Short*/
                       T-FCNet      = ROUND((SUBFYL.FC_Net * TEST_RATE) / LD_RATE,2)
                       T-FCCharges  = ROUND((SUBFYL.FC_Charges * TEST_RATE) / LD_RATE,2)
                       T-FCCost     = ROUND((SUBFYL.FC_Cost * TEST_RATE) / LD_RATE,2)
                       T-FCFixStp   = ROUND((SUBFYL.FC_Fixed * TEST_RATE) / LD_RATE,2)
                       T-FCPropStp  = ROUND((SUBFYL.FC_Stamps * TEST_RATE) / LD_RATE,2)
                       T-FCTax      = ROUND((SUBFYL.FC_Tax * TEST_RATE) / LD_RATE,2)
                       T-FCTotal    = ROUND((SUBFYL.FC_Total * TEST_RATE) / LD_RATE,2)
                       T-LCNet      = SUBFYL.LC_Net
                       T-LCCharges  = SUBFYL.LC_Charges
                       T-LCCost     = SUBFYL.LC_Cost
                       T-LCFixStp   = SUBFYL.LC_Fixed
                       T-LCPropStp  = SUBFYL.LC_Stamps 
                       T-LCTax      = SUBFYL.LC_Tax 
                       T-LCTotal    = SUBFYL.LC_Total
                       T-AgtCode    = SUBFYL.Agt_Code
                       T-Agent      = B-PERSONS.FirstName + " " + B-PERSONS.Father + " " + B-PERSONS.Family
                       T-AgencyNo   = SUBFYL.AgencyNo
                       T-Agency     = AGENCY.AgencyName     
                       T-Registration = lc_Registration
                       T-MarketValue  = LC_MarketValue
                       T-Old_Policy   = LC_OLD_POLICY.
            ASSIGN LI_Nbr   = LI_NBR + 1.
            RUN SetProgressBar(LI_NBR).                         
        END.
    END. /* DO LOOP*/
FOR EACH T-Prod NO-LOCK USE-INDEX I-INDEX
                        BREAK BY T-Prod.T-IssueDate BY T-Prod.T-SubJournal:
    EXPORT STREAM DataStream DELIMITER ","
        T-Prod.T-Type
        T-Prod.T-Policy
        T-Prod.T-PolStatus
        T-Prod.T-SubStatus
        T-Prod.T-EndNo
        T-Prod.T-IssueDate
        T-Prod.T-PIN
        T-Prod.T-Holder
        T-Prod.T-Inception
        T-Prod.T-Expiry
        /*T-Prod.T-Cur*/
        T-Prod.T-FCNet
        T-Prod.T-FCCharges
        T-Prod.T-FCCost
        T-Prod.T-FCFixStp
        T-Prod.T-FCPropStp
        T-Prod.T-FCTax
        T-Prod.T-FCTotal
        T-Prod.T-LCNet
        T-Prod.T-LCCharges
        T-Prod.T-LCCost
        T-Prod.T-LCFixStp
        T-Prod.T-LCPropStp
        T-Prod.T-LCTax
        T-Prod.T-LCTotal
        T-Prod.T-AgtCode
        T-Prod.T-Agent
        T-Prod.T-AgencyNo  
        T-Prod.T-Agency
        T-PROD.T-Registration
        T-PROD.T-MarketValue
        T-PROD.T-Old_Policy.
END.

END.  /* DO WITH FRAME */
OUTPUT STREAM DataStream CLOSE.

IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "Prod.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "Prod.xls"
       cXLSCaption = "IMS.2 Production"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

FOR EACH T-Prod:
  DELETE T-Prod.
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateOneAgent Main-Dlg 
PROCEDURE GenerateOneAgent :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-PERSONS   FOR PERSONS.
DEF BUFFER B-POLSTATUS FOR CODES.
DEF BUFFER B-SUBSTATUS FOR CODES.
DEF VAR LD_RATE          AS DEC  NO-UNDO.
DEF VAR LC_TYPE          AS CHAR NO-UNDO.
DEF VAR LC_REGISTRATION  AS CHAR NO-UNDO.
DEF VAR LC_OLD_POLICY    AS CHAR NO-UNDO.
DEF VAR LC_MarketValue   AS CHAR  NO-UNDO.
DEF VAR TEST_RATE        AS DEC  NO-UNDO.

DEF VAR LC_MOTOR         AS CHAR INIT "04" NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "ProdH.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "Prod.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).

MAIN-LOOP:                      
DO WITH FRAME Main-Dlg:
   ASSIGN dFrom dTo
          Lc_Status:SCREEN-VALUE = "".
   ASSIGN LI_WORK = NUM-ENTRIES(LC_PRODLIST).
  
    DO I = 1 TO LI_WORK:
        LC_Product = ENTRY(i, LC_ProdList).
        FOR EACH SUBFYL    WHERE SUBFYL.Issued         >= dFrom
                             AND SUBFYL.Issued         <= dTo
                             AND SUBFYL.Product         = LC_Product 
                             AND SUBFYL.Agt_Code        = LC_Agent NO-LOCK,
            EACH POLCOM    WHERE POLCOM.Pol_SerNo       = SUBFYL.POL_SERNO NO-LOCK,
            EACH B-POLSTATUS WHERE B-POLSTATUS.TBL_NAME = "_POL-STATUS"
                               AND B-POLSTATUS.CODE     = POLCOM.Status_Code NO-LOCK,
            EACH B-SUBSTATUS WHERE B-SUBSTATUS.TBL_NAME = "_SUB-STATUS"
                               AND B-SUBSTATUS.CODE     = SUBFYL.Sub_Status NO-LOCK,
            EACH PERSONS   WHERE PERSONS.Pin            = SUBFYL.PIN NO-LOCK,
            EACH AGENTS    WHERE AGENTS.Agt_Code        = SUBFYL.Agt_Code NO-LOCK,
            EACH B-PERSONS WHERE B-PERSONS.Pin          = AGENTS.PIN NO-LOCK,
            EACH CURRENCY  WHERE CURRENCY.Cur_Code      = SUBFYL.Cur_Code NO-LOCK,
            EACH AGENCY    WHERE AGENCY.AgencyNo        = SUBFYL.AgencyNo NO-LOCK:
            ASSIGN LC_REGISTRATION = ""
                   LC_MarketValue  = ""
                   LC_OLD_POLICY   = "".
            IF LOOKUP(SUBFYL.Acc_Dest,LC_MOTOR) > 0 THEN DO:
               FIND POLPORTF WHERE POLPORTF.Product = POLCOM.Product 
                    AND POLPORTF.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
               IF AVAILABLE POLPORTF THEN
                  LC_OLD_POLICY =  POLPORTF.SourcePolicyNo.    
               FIND SMAMVI WHERE SMAMVI.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND   SMAMVI.SMA_No = 1 NO-LOCK NO-ERROR.
               IF AVAILABLE SMAMVI THEN 
                  ASSIGN LC_REGISTRATION = TRIM(SMAMVI.PlateNo)
                         LC_MarketValue  = TRIM(STRING(SMAMVI.MarketValue,">>>,>>>,>>9")).          
/*               FIND POLATM  WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                               AND   POLATM.SMA_No = 1 
                               AND   POLATM.Cover  = "MVL" NO-LOCK NO-ERROR.
               IF AVAILABLE POLATM THEN 
                  ASSIGN LC_Sum_Ins = TRIM(STRING(POLATM.SI_Amt,">>>,>>>,>>9")).*/
               END.   
                RUN LIB\GETCYRAT.P(SUBFYL.Issued,"02", OUTPUT LD_RATE).
                IF SUBFYL.CUR_CODE = "02" THEN
                    ASSIGN TEST_RATE = LD_RATE.
                ELSE
                    RUN LIB\GETCYRAT.P(SUBFYL.Issued, SUBFYL.CUR_CODE, OUTPUT TEST_RATE).
                  /*  ASSIGN TEST_RATE = 1.*/
                
                IF STRING(POLCOM.POLICY_SEQ,"9999") = "0000" THEN DO:
                                                           ASSIGN LC_Type = "New".
                                                           END.
                ELSE IF SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) <> "00" THEN DO:
                                                           ASSIGN LC_Type = "Endors.".
                                                           END.
                ELSE IF SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),1,2) <> "00"
                        AND SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2) = "00" THEN DO:
                                                           ASSIGN LC_Type = "Renew".
                                                           END.
                                                           
                IF LC_TYPE = "New" AND SUBFYL.Endors_No > 0 THEN ASSIGN LC_Type = "Endors.".                
                IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".
                
                   
                /*IF (SUBFYL.SUB_TYPE  = "7" AND POLCOM.Status_Code = "C")
                  OR (SUBFYL.FC_NET <= 0 AND POLCOM.STATUS_CODE   = "C") 
                  OR SUBFYL.SUB_TYPE = "6" THEN ASSIGN LC_TYPE = "Cancel.".
                ELSE IF SUBFYL.SUB_TYPE = "0" 
                    OR (SUBFYL.SUB_TYPE = "1" AND POLCOM.POLICY_SEQ MODULO 100 = 0)
                    OR  SUBFYL.SUB_TYPE = "3" THEN ASSIGN LC_Type = "New".
                ELSE ASSIGN LC_TYPE = "Endor.".
                IF LC_Type = "New" AND SUBFYL.Endors_No > 0 THEN ASSIGN LC_Type = "Renewal". 
                                         IF SUBFYL.FC_TOTAL < 0 THEN ASSIGN LC_TYPE = "Cancel./Refund".
                ELSE IF (SUBFYL.FC_total > 0 AND SUBFYL.Endors_No = 0) THEN ASSIGN LC_Type = "New".
                ELSE IF (SUBFYL.FC_total > 0 AND SUBFYL.Endors_No > 0) THEN ASSIGN LC_TYPE = "Endors./Renew.".*/
     
                CREATE T-Prod.
                ASSIGN T-IssueDate  = SUBFYL.Issued
                       T-SubJournal = SUBFYL.Sub_Journal
                       T-Type       = LC_TYPE
                       T-Policy     = SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>>9"))
                       T-PolStatus  = B-POLSTATUS.Eng_Full 
                       T-SubStatus  = B-SUBSTATUS.Eng_Full 
                       T-EndNo      = SUBFYL.Endors_No
                       T-PIN        = SUBFYL.PIN
                       T-Holder     = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family
                       T-Inception  = SUBFYL.Inception 
                       T-Expiry     = SUBFYL.Expiry
                       /*T-Cur        = CURRENCY.Cur_Short*/
                       T-FCNet      = ROUND((SUBFYL.FC_Net * TEST_RATE) / LD_RATE,2)
                       T-FCCharges  = ROUND((SUBFYL.FC_Charges * TEST_RATE) / LD_RATE,2)
                       T-FCCost     = ROUND((SUBFYL.FC_Cost * TEST_RATE) / LD_RATE,2)
                       T-FCFixStp   = ROUND((SUBFYL.FC_Fixed * TEST_RATE) / LD_RATE,2)
                       T-FCPropStp  = ROUND((SUBFYL.FC_Stamps * TEST_RATE) / LD_RATE,2)
                       T-FCTax      = ROUND((SUBFYL.FC_Tax * TEST_RATE) / LD_RATE,2)
                       T-FCTotal    = ROUND((SUBFYL.FC_Total * TEST_RATE) / LD_RATE,2)
                       T-LCNet      = SUBFYL.LC_Net
                       T-LCCharges  = SUBFYL.LC_Charges
                       T-LCCost     = SUBFYL.LC_Cost
                       T-LCFixStp   = SUBFYL.LC_Fixed
                       T-LCPropStp  = SUBFYL.LC_Stamps 
                       T-LCTax      = SUBFYL.LC_Tax 
                       T-LCTotal    = SUBFYL.LC_Total
                       T-AgtCode    = SUBFYL.Agt_Code
                       T-Agent      = B-PERSONS.FirstName + " " + B-PERSONS.Father + " " + B-PERSONS.Family
                       T-AgencyNo   = SUBFYL.AgencyNo
                       T-Agency     = AGENCY.AgencyName     
                       T-Registration = lc_Registration
                       T-MarketValue  = LC_MarketValue
                       T-Old_Policy   = LC_OLD_POLICY.
            ASSIGN LI_Nbr   = LI_NBR + 1.
            RUN SetProgressBar(LI_NBR).                         
        END.
    END. /* DO LOOP*/
FOR EACH T-Prod NO-LOCK USE-INDEX I-INDEX
                        BREAK BY T-Prod.T-IssueDate BY T-Prod.T-SubJournal:
    EXPORT STREAM DataStream DELIMITER ","
        T-Prod.T-Type
        T-Prod.T-Policy
        T-Prod.T-PolStatus
        T-Prod.T-SubStatus
        T-Prod.T-EndNo
        T-Prod.T-IssueDate
        T-Prod.T-PIN
        T-Prod.T-Holder
        T-Prod.T-Inception
        T-Prod.T-Expiry
        /*T-Prod.T-Cur*/
        T-Prod.T-FCNet
        T-Prod.T-FCCharges
        T-Prod.T-FCCost
        T-Prod.T-FCFixStp
        T-Prod.T-FCPropStp
        T-Prod.T-FCTax
        T-Prod.T-FCTotal
        T-Prod.T-LCNet
        T-Prod.T-LCCharges
        T-Prod.T-LCCost
        T-Prod.T-LCFixStp
        T-Prod.T-LCPropStp
        T-Prod.T-LCTax
        T-Prod.T-LCTotal
        T-Prod.T-AgtCode
        T-Prod.T-Agent
        T-Prod.T-AgencyNo  
        T-Prod.T-Agency
        T-PROD.T-Registration
        T-PROD.T-MarketValue
        T-PROD.T-Old_Policy.
END.

END.  /* DO WITH FRAME */
OUTPUT STREAM DataStream CLOSE.

IF LL_Halted THEN RETURN "".
ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "Prod.xls"
       cXLSFile = SESSION:TEMP-DIRECTORY + "Prod.xls"
       cXLSCaption = "IMS.2 Production"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle
       LC_Status:SCREEN-VALUE = "Waiting for Excel, Please be Patient...".
RUN CreateExcel.

FOR EACH T-Prod:
  DELETE T-Prod.
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectAll Main-Dlg 
PROCEDURE SelectAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
   LI_NbrSelected  = 0.
   GET FIRST MAIN-BRW NO-LOCK.
   DO WHILE AVAILABLE PRODUCT:
      IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Tbl_Name = "" 
                                   AND T-SELECTED.Code = PRODUCT.Product NO-LOCK)
         THEN DO:
         CREATE T-SELECTED.
         ASSIGN T-SELECTED.Code = PRODUCT.Product
                LI_NbrSelected  = LI_NbrSelected + 1.
      END.
      GET NEXT MAIN-BRW NO-LOCK.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Dlg 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
   ASSIGN LC_UnitsCodes = "".
   FOR EACH PRODUCT NO-LOCK:
       IF LOOKUP(PRODUCT.Issue_Unit, LC_UnitsCodes) = 0 THEN
          ASSIGN LC_UnitsCodes = LC_UnitsCodes + "," + PRODUCT.Issue_Unit.
   END.
   IF LC_UnitsCodes = "" THEN DO:
      MESSAGE "Could Not Find any Issuing Unit!" SKIP(1)
              "   IMS.2 Setup is Incomplete." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   LC_UnitsCodes = SUBSTR(LC_UnitsCodes,2).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR PB_NRecords                 AS INT.
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-Dlg:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   IF PB_NRecords MODULO 5 = 0 THEN DO:
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 65 THEN 
         LC_STATUS = "".
   END.
      
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetQuery Main-Dlg 
PROCEDURE SetQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-DLG:
   CASE LC_Select:
        WHEN "B" THEN DO:
             HIDE ACC-BRW UNITS-BRW IN FRAME MAIN-DLG.
             DISPLAY BRANCH-BRW WITH FRAME MAIN-DLG.
             ENABLE  BRANCH-BRW WITH FRAME MAIN-DLG.
             LC_Branch = "".
             APPLY "ENTRY" TO BRANCH-BRW.
        END.
        WHEN "A" THEN DO:
             HIDE BRANCH-BRW UNITS-BRW IN FRAME MAIN-DLG.
             DISPLAY ACC-BRW WITH FRAME MAIN-DLG.
             ENABLE  ACC-BRW WITH FRAME MAIN-DLG.
             LC_AccDest = "".
             APPLY "ENTRY" TO ACC-BRW.
        END.
        WHEN "U" THEN DO:
             HIDE BRANCH-BRW ACC-BRW IN FRAME MAIN-DLG.
             DISPLAY UNITS-BRW WITH FRAME MAIN-DLG.
             ENABLE  UNITS-BRW WITH FRAME MAIN-DLG.
             LC_Unit = "".
             APPLY "ENTRY" TO UNITS-BRW.
        END.
        WHEN "P" THEN DO:
             HIDE BRANCH-BRW UNITS-BRW ACC-BRW IN FRAME MAIN-DLG.
             OPEN QUERY MAIN-BRW
                    FOR EACH PRODUCT NO-LOCK.
             MAIN-BRW:TOOLTIP = "All Insurance Products".
             APPLY "ENTRY" TO MAIN-BRW.
        END.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN dFrom dTo.
   
    ASSIGN LC_ProdList = "".
    FOR EACH T-SELECTED NO-LOCK:
        LC_ProdList = LC_ProdList + "," + T-SELECTED.Code.
    END.
    IF LC_ProdList = "" THEN DO:
       MESSAGE "No Product was Selested!" SKIP
               "Please Select Product(s) and Retry" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    LC_ProdList = SUBSTR(LC_ProdList,2).
  
      
  IF (TRIM(dFrom:SCREEN-VALUE) = "/  /" OR dFrom > TODAY OR dFrom < TODAY - 3600 ) THEN DO:
     MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO dFrom.
     RETURN "ERROR".
  END.

  IF (TRIM(dTo:SCREEN-VALUE) = "/  /" OR dTo > TODAY OR dTo < dFrom ) THEN DO:
     MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
     APPLY "ENTRY" TO dTo.
     RETURN "ERROR".
  END.
 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


