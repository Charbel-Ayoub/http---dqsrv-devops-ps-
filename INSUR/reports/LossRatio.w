&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME C-Win

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-SELECTED NO-UNDO LIKE PRODUCT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF
{incl\GetProg.i}
{incl\ExcelDef.i}
/* Local Variable Definitions ---                                       */

DEF VAR LL_WORK         AS LOG  NO-UNDO.
DEF VAR LC_WORK         AS CHAR NO-UNDO.
DEF VAR LL_VIEWED       AS LOG  NO-UNDO.
DEF VAR LI_WORK         AS INT  NO-UNDO.
DEF VAR LD-LOSClaim     AS DEC  NO-UNDO.
DEF VAR LD-FOSClaim     AS DEC  NO-UNDO.
DEF VAR LD-PaidClaim    AS DEC  NO-UNDO.
DEF VAR LD-Earned       AS DEC  NO-UNDO.
DEF VAR cFileName       AS CHAR NO-UNDO.
DEF VAR LC_Files        AS CHAR NO-UNDO.
DEF VAR iXNRec          AS INT  NO-UNDO.
DEF VAR LL_Found        AS LOG  NO-UNDO.
DEF VAR LC_AgtArea      AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR LC_PremOpt      AS CHAR NO-UNDO.
DEF VAR LD-Net          AS DEC NO-UNDO.
DEF VAR LD-Total        AS DEC NO-UNDO.
DEF STREAM X-STREAM.

DEF TEMP-TABLE T-LRATIO
    FIELD Product    AS CHAR 
    FIELD Policy_No  AS CHAR
    FIELD AgentCode  LIKE AGENTS.Agt_Code
    FIELD AgentName  AS CHAR
    FIELD Inception  LIKE POLCOM.Inception
    FIELD Expiry     LIKE POLCOM.Expiry
    FIELD PinName    AS CHAR
    FIELD Cur_Code   LIKE POLCOM.Cur_Code
    FIELD AgtType    LIKE AGENTS.Agt_Type
    FIELD TypeDesc   AS CHAR 
    FIELD AgtArea    LIKE AGENTS.Agt_Area
    FIELD AreaDesc   AS CHAR
    FIELD Branch     LIKE PRODUCT.Br_Code
    FIELD BranchDesc AS CHAR
    FIELD Earned     AS DEC
    FIELD LOSClaim   AS DEC
    FIELD FOSClaim   AS DEC
    FIELD PaidClaim  AS DEC
    FIELD LossRatio  AS DEC
    INDEX T-LRatio IS PRIMARY 
          Inception  ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME PROD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODUCT T-SELECTED

/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW 
&Scoped-define QUERY-STRING-PROD-BRW FOR EACH PRODUCT NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY PROD-BRW FOR EACH PRODUCT NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-PROD-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW PRODUCT


/* Definitions for BROWSE SEL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW T-SELECTED.Product 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW 
&Scoped-define QUERY-STRING-SEL-BRW FOR EACH T-SELECTED NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-SEL-BRW OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-SEL-BRW T-SELECTED
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW T-SELECTED


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-PROD-BRW}~
    ~{&OPEN-QUERY-SEL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS PROD-BRW SEL-BRW LD-AsAt LL-Charges LL-Comm ~
LL-Cost CB_Area LL_Current LD-FromDate LD-ToDate Rs_Option LI_Pin LC_Agent ~
CB_Currency B_Compute B_Print B_Cancel RECT-147 RECT-148 
&Scoped-Define DISPLAYED-OBJECTS LD-AsAt LL-Charges LL-Comm LL-Cost CB_Area ~
LD-FromDate LD-ToDate Rs_Option LI_Pin LC_Agent CB_Currency LC_AgtName ~
LC_PerName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel 
     LABEL "Cancel" 
     SIZE 12.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Compute 
     LABEL "Compute" 
     SIZE 12.6 BY 1.14.

DEFINE BUTTON B_Print 
     LABEL "Print" 
     SIZE 12.6 BY 1.14
     FONT 4.

DEFINE VARIABLE CB_Area AS CHARACTER FORMAT "X(256)":U 
     LABEL "Area" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 21.6 BY 1 NO-UNDO.

DEFINE VARIABLE CB_Currency AS CHARACTER FORMAT "X(17)":U INITIAL "Control Currency" 
     LABEL "Print Totals In" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Local Curency","Control Currency" 
     DROP-DOWN-LIST
     SIZE 24.8 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(4)":U 
     LABEL "Agent" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1 NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT "X(100)":U 
     VIEW-AS FILL-IN 
     SIZE 55 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_PerName AS CHARACTER FORMAT "X(100)":U 
     VIEW-AS FILL-IN 
     SIZE 55 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD-AsAt AS DATE FORMAT "99/99/9999":U 
     LABEL "As At" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE LD-FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE LD-ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE LI_Pin AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "Person" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     FONT 4 NO-UNDO.

DEFINE VARIABLE Rs_Option AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Product", 3,
"Agent", 2,
"Person", 1,
"Area", 4
     SIZE 45 BY 1.1 NO-UNDO.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 80.8 BY 14.62.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.8 BY 6.48.

DEFINE VARIABLE LL-Charges AS LOGICAL INITIAL no 
     LABEL "(+) Charges" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.2 BY .81 NO-UNDO.

DEFINE VARIABLE LL-Comm AS LOGICAL INITIAL no 
     LABEL "(-) Commission" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .81 NO-UNDO.

DEFINE VARIABLE LL-Cost AS LOGICAL INITIAL no 
     LABEL "(+) Cost" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

DEFINE VARIABLE LL_Current AS LOGICAL INITIAL yes 
     LABEL "Based On Issuance" 
     VIEW-AS TOGGLE-BOX
     SIZE 23 BY .81 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY PROD-BRW FOR 
      PRODUCT SCROLLING.

DEFINE QUERY SEL-BRW FOR 
      T-SELECTED SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW C-Win _STRUCTURED
  QUERY PROD-BRW NO-LOCK DISPLAY
      PRODUCT.Product COLUMN-LABEL "Product" FORMAT "X(6)":U WIDTH 8.4
      PRODUCT.Prod_Desc FORMAT "X(80)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 44.6 BY 7.52 EXPANDABLE.

DEFINE BROWSE SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW C-Win _STRUCTURED
  QUERY SEL-BRW NO-LOCK DISPLAY
      T-SELECTED.Product COLUMN-LABEL "Product" FORMAT "X(3)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 12.6 BY 7.52 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     PROD-BRW AT ROW 4.91 COL 5.8
     SEL-BRW AT ROW 4.91 COL 54.6
     LD-AsAt AT ROW 3.38 COL 57.8 COLON-ALIGNED
     LL-Charges AT ROW 13 COL 15.2
     LL-Comm AT ROW 14.76 COL 15.2
     LL-Cost AT ROW 13.91 COL 15.2
     CB_Area AT ROW 4.91 COL 9.2 COLON-ALIGNED
     LL_Current AT ROW 2.1 COL 3.2
     LD-FromDate AT ROW 1.95 COL 35.6 COLON-ALIGNED
     LD-ToDate AT ROW 1.95 COL 57.8 COLON-ALIGNED
     Rs_Option AT ROW 3.38 COL 4.4 NO-LABEL
     LI_Pin AT ROW 4.91 COL 9.2 COLON-ALIGNED
     LC_Agent AT ROW 4.91 COL 9.2 COLON-ALIGNED
     CB_Currency AT ROW 12.86 COL 51.6 COLON-ALIGNED
     B_Compute AT ROW 2.43 COL 86.2
     B_Print AT ROW 4.19 COL 86.2
     B_Cancel AT ROW 5.91 COL 86
     LC_AgtName AT ROW 4.91 COL 22.4 COLON-ALIGNED NO-LABEL
     LC_PerName AT ROW 4.91 COL 22.4 COLON-ALIGNED NO-LABEL
     RECT-147 AT ROW 1.33 COL 1.6
     RECT-148 AT ROW 1.33 COL 83.6
     "Choice" VIEW-AS TEXT
          SIZE 7 BY .76 AT ROW 1.05 COL 86.4
          FONT 4
     "Include:" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 13 COL 6.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 104.2 BY 15.14.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: T-SELECTED T "?" NO-UNDO ims PRODUCT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Loss Ratio Report"
         COLUMN             = 26.6
         ROW                = 7.91
         HEIGHT             = 15.14
         WIDTH              = 101
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
         MAX-BUTTON         = no
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 4
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB PROD-BRW 1 MAIN-FRAME */
/* BROWSE-TAB SEL-BRW PROD-BRW MAIN-FRAME */
ASSIGN 
       CB_Area:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LC_Agent:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_AgtName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PerName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_PerName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       LI_Pin:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Current IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW
/* Query rebuild information for BROWSE PROD-BRW
     _TblList          = "ims.PRODUCT"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" "Product" "X(6)" "character" ? ? ? ? ? ? no ? no no "8.4" yes no no "U" "" ""
     _FldNameList[2]   = ims.PRODUCT.Prod_Desc
     _Query            is OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW
/* Query rebuild information for BROWSE SEL-BRW
     _TblList          = "Temp-Tables.T-SELECTED"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _FldNameList[1]   > Temp-Tables.T-SELECTED.Product
"T-SELECTED.Product" "Product" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SEL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Loss Ratio Report */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Loss Ratio Report */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel C-Win
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
    APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Compute C-Win
ON CHOOSE OF B_Compute IN FRAME MAIN-FRAME /* Compute */
DO:
    DEF VAR LD-Expiry    AS DATE     NO-UNDO.
    DEF VAR LC-Name      AS CHAR     NO-UNDO.
    DEF VAR LC_RecType   AS CHAR     NO-UNDO.
    DEF VAR j            AS INT      NO-UNDO.
    DEF VAR i            AS INT      NO-UNDO.
    DEF VAR LD_Inception AS DATE     NO-UNDO.
    DEFINE BUFFER T-POLCOM FOR POLCOM.

    SESSION:SET-WAIT-STATE ("GENERAL").
    LC_Product = "".
    FOR EACH T-SELECTED NO-LOCK:
        LC_Product = LC_Product + "," + T-SELECTED.Product.
    END.
    LC_PremOpt = STRING(LL-Charges) + "," +  STRING(LL-Cost) + "," + STRING(LL-Comm).
    LC_Product = SUBSTRING(LC_Product, 2).
    RUN DelLRatio.
    LC_RecType = (IF LL_Current THEN "1,2" ELSE "1").

    CASE RS_Option:
        WHEN 1 THEN
            DO i = 1 TO NUM-ENTRIES(LC_RecType):
                FOR EACH POLCOM USE-INDEX HOLDER WHERE POLCOM.Pin      = LI_Pin
                                                   AND POLCOM.Rec_Type = /*"1"*/ ENTRY(i, LC_RecType) NO-LOCK,
                    EACH AGENTS OF POLCOM NO-LOCK,
                    EACH PRODUCT OF POLCOM NO-LOCK:
                    IF PRODUCT.Open_Cover AND POLCOM.Policy_Seq > 0 THEN NEXT.
                    IF POLCOM.Rec_Type = "2" THEN DO:
                        IF POLCOM.Policy_Seq MOD 100 > 0 THEN NEXT.
                        FIND FIRST T-POLCOM WHERE T-POLCOM.Rec_Type  = "1"
                                              AND T-POLCOM.Product   = POLCOM.Product
                                              AND T-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
                        IF AVAIL T-POLCOM THEN DO:
                            IF T-POLCOM.Inception >= LD-FromDate AND T-POLCOM.Inception <= LD-ToDate THEN
                                NEXT.
                        END.
                    END.
                    IF LL_Current AND (POLCOM.Inception < LD-FromDate OR POLCOM.Inception > LD-ToDate) THEN NEXT.
                    LD-Expiry = POLCOM.Expiry.
                    IF POLCOM.STATUS_Code = "C" THEN LD-Expiry = POLCOM.STATUS_Date.

                    IF POLCOM.FirstInception > LD-Todate THEN NEXT.
                    IF LD-Expiry < LD-FromDate THEN NEXT.
                    
                    RUN lib\GetAName.p (AGENTS.Agt_Code, NO, OUTPUT LC-Name).
                    RUN LossRatio (BUFFER POLCOM, LD-FromDate, LD-Todate, LC-Name).
                END.
            END.
        WHEN 2 OR WHEN 4 THEN DO:
            IF RS_Option = 4 THEN DO:
                FOR EACH AGENTS WHERE AGENTS.Agt_Area = ENTRY(1, CB_Area:SCREEN-VALUE, "|") NO-LOCK:
                    LC_Agent = LC_Agent + AGENTS.Agt_Code + ",".        
                END.
                LC_Agent = SUBSTRING(LC_Agent, 1, LENGTH(LC_Agent) - 1).
            END.
            DO j = 1 TO NUM-ENTRIES(LC_Agent, ","):
                DO i = 1 TO NUM-ENTRIES(LC_RecType):
                    FOR EACH POLCOM USE-INDEX AGENT WHERE POLCOM.Agt_Code = ENTRY(j, LC_Agent, ",")
                                                      AND POLCOM.Rec_Type = /*"1"*/ ENTRY(i, LC_RecType) NO-LOCK,
                        EACH PRODUCT OF POLCOM NO-LOCK:

                        IF PRODUCT.Open_Cover AND POLCOM.Policy_Seq > 0 THEN NEXT.
                        IF POLCOM.Rec_Type = "2" THEN DO:
                            IF POLCOM.Policy_Seq MOD 100 > 0 THEN NEXT.
                            FIND FIRST T-POLCOM WHERE T-POLCOM.Rec_Type  = "1"
                                                  AND T-POLCOM.Product   = POLCOM.Product
                                                  AND T-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
                            IF AVAIL T-POLCOM THEN DO:
                                IF T-POLCOM.Inception >= LD-FromDate AND T-POLCOM.Inception <= LD-ToDate THEN
                                    NEXT.
                            END.
                        END.
                        IF LL_Current AND (POLCOM.Inception < LD-FromDate OR POLCOM.Inception > LD-ToDate) THEN NEXT.

                        LD-Expiry = POLCOM.Expiry.

                        IF POLCOM.STATUS_Code = "C" THEN LD-Expiry = POLCOM.STATUS_Date.
                        IF POLCOM.FirstInception > LD-Todate THEN NEXT.
                        IF LD-Expiry < LD-FromDate THEN NEXT.
                        RUN lib\GetPName.p (POLCOM.Pin, NO, OUTPUT LC-Name).
                        RUN LossRatio (BUFFER POLCOM, LD-FromDate, LD-Todate, LC-Name).
                    END.
                END.
            END.
        END.
        WHEN 3 THEN
            DO j = 1 TO NUM-ENTRIES(LC_Product, ","):
                DO i = 1 TO NUM-ENTRIES(LC_RecType):
                    FOR EACH POLCOM USE-INDEX RENEWAL WHERE POLCOM.Product  = ENTRY(j, LC_Product)
                                                        AND POLCOM.Rec_Type = /*"1"*/ ENTRY(i, LC_RecType) NO-LOCK,
                        EACH PRODUCT OF POLCOM NO-LOCK:

                        IF PRODUCT.Open_Cover AND POLCOM.Policy_Seq > 0 THEN NEXT.
                        IF POLCOM.Rec_Type = "2" THEN DO:
                            IF POLCOM.Policy_Seq MOD 100 > 0 THEN NEXT.
                            FIND FIRST T-POLCOM WHERE T-POLCOM.Rec_Type  = "1"
                                                  AND T-POLCOM.Product   = POLCOM.Product
                                                  AND T-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
                            IF AVAIL T-POLCOM THEN DO:
                                IF T-POLCOM.Inception >= LD-FromDate AND T-POLCOM.Inception <= LD-ToDate THEN
                                    NEXT.
                            END.
                        END.
                        IF LL_Current AND (POLCOM.Inception < LD-FromDate OR POLCOM.Inception > LD-ToDate) THEN NEXT.
                        LD-Expiry = POLCOM.Expiry.
    
                        IF POLCOM.STATUS_Code = "C" THEN LD-Expiry = POLCOM.STATUS_Date.
                        IF POLCOM.FirstInception > LD-Todate THEN NEXT.
                        IF LD-Expiry < LD-FromDate THEN NEXT.
                        RUN lib\GetPName.p (POLCOM.Pin, NO, OUTPUT LC-Name).
                        RUN LossRatio (BUFFER POLCOM, LD-FromDate, LD-Todate, LC-Name).
                    END.
                END.
            END.
    END CASE.
    SESSION:SET-WAIT-STATE ("").
    Message "        Loss Ratio Computation Completed. " skip(1) 
            "Press the Print Button to Export the Result to Excel.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print C-Win
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
  IF LL_Found THEN
      RUN ExportToExcel.
  ELSE DO:
      MESSAGE "No information to export.".
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Currency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Currency C-Win
ON VALUE-CHANGED OF CB_Currency IN FRAME MAIN-FRAME /* Print Totals In */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Agent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent C-Win
ON HELP OF LC_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_AgtName
  &SCOPED-DEFINE DISPLAY-MSG   YES
  {incl\FldHelp.i "help\Agents.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Agent C-Win
ON LEAVE OF LC_Agent IN FRAME MAIN-FRAME /* Agent */
DO:
    ASSIGN {&SELF-NAME}.
    IF LC_Agent = "" THEN RETURN.
    RUN lib\GetAName.p (LC_Agent, NO, OUTPUT LC_AgtName).
    DISPLAY LC_AgtName WITH FRAME MAIN-FRAME.
    IF RETURN-VALUE <> "" THEN DO:
       APPLY "HELP" TO SELF.
       RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD-AsAt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD-AsAt C-Win
ON LEAVE OF LD-AsAt IN FRAME MAIN-FRAME /* As At */
DO:
    ASSIGN {&SELF-NAME}.
    IF TRIM(LD-AsAt:SCREEN-VALUE) = "/  /" OR DATE(LD-AsAt:SCREEN-VALUE) > TODAY THEN DO:
        MESSAGE "Please enter a valid As At Date." VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD-FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD-FromDate C-Win
ON LEAVE OF LD-FromDate IN FRAME MAIN-FRAME /* From */
DO:
    ASSIGN {&SELF-NAME}.
    IF TRIM(LD-FromDate:SCREEN-VALUE) = "/  /" OR DATE(LD-FromDate:SCREEN-VALUE) > TODAY THEN DO:
        MESSAGE "Please enter a valid Starting Date." VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD-ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD-ToDate C-Win
ON LEAVE OF LD-ToDate IN FRAME MAIN-FRAME /* To */
DO:
    ASSIGN {&SELF-NAME}.
    IF TRIM(LD-ToDate:SCREEN-VALUE) = "/  /" /*OR DATE(LD-ToDate:SCREEN-VALUE) > TODAY */
       OR DATE(LD-ToDate:SCREEN-VALUE) <  DATE(LD-FromDate:SCREEN-VALUE) THEN DO:
        MESSAGE "Please enter a valid End Date." VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Pin C-Win
ON HELP OF LI_Pin IN FRAME MAIN-FRAME /* Person */
DO:
    &SCOPED-DEFINE DESC-FIELD    LC_PerName
    &SCOPED-DEFINE DISPLAY-MSG   YES
    {incl\PINHelp.i}
    &UNDEFINE      DESC-FIELD
    &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Pin C-Win
ON LEAVE OF LI_Pin IN FRAME MAIN-FRAME /* Person */
DO:
    ASSIGN {&SELF-NAME}.
    IF LI_Pin = 0 THEN RETURN.
    RUN lib\GetPName.p (LI_Pin, NO, OUTPUT LC_PerName).
    DISPLAY LC_PerName WITH FRAME MAIN-FRAME.
    IF RETURN-VALUE <> "" THEN DO:
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-Charges
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-Charges C-Win
ON VALUE-CHANGED OF LL-Charges IN FRAME MAIN-FRAME /* (+) Charges */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-Comm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-Comm C-Win
ON VALUE-CHANGED OF LL-Comm IN FRAME MAIN-FRAME /* (-) Commission */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL-Cost
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL-Cost C-Win
ON VALUE-CHANGED OF LL-Cost IN FRAME MAIN-FRAME /* (+) Cost */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Current
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Current C-Win
ON VALUE-CHANGED OF LL_Current IN FRAME MAIN-FRAME /* Based On Issuance */
DO:
  ASSIGN {&SELF-NAME}.
  IF LL_Current THEN 
      DISPLAY LD-AsAt WITH FRAME MAIN-FRAME.
  ELSE 
      HIDE LD-AsAt.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW C-Win
ON LEFT-MOUSE-DBLCLICK OF PROD-BRW IN FRAME MAIN-FRAME
DO:
    IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.Product = PRODUCT.Product NO-LOCK) THEN DO:
        CREATE T-SELECTED.
        ASSIGN T-SELECTED.Product = PRODUCT.Product
               /*LI_NbrSelected     = LI_NbrSelected + 1*/.
    END.
    OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rs_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rs_Option C-Win
ON VALUE-CHANGED OF Rs_Option IN FRAME MAIN-FRAME
DO:
DEF VAR LC_Area   AS CHAR NO-UNDO.
  ASSIGN {&SELF-NAME}
         LC_Agent = "".
  CASE RS_Option:
      WHEN 1 THEN
          ASSIGN LI_Pin:SCREEN-VALUE     = "0"
                 LC_PerName:SCREEN-VALUE = ""
                 LI_Pin:VISIBLE          = TRUE
                 LC_PerName:VISIBLE      = TRUE
                 LC_Agent:VISIBLE        = FALSE
                 LC_AgtName:VISIBLE      = FALSE
                 PROD-BRW:VISIBLE        = FALSE
                 SEL-BRW:VISIBLE         = FALSE
                 CB_Area:VISIBLE         = FALSE.
      WHEN 2 THEN
          ASSIGN LI_Pin:VISIBLE          = FALSE
                 LC_PerName:VISIBLE      = FALSE
                 LC_Agent:SCREEN-VALUE   = ""
                 LC_AgtName:SCREEN-VALUE = ""
                 LC_Agent:VISIBLE        = TRUE
                 LC_AgtName:VISIBLE      = TRUE
                 PROD-BRW:VISIBLE        = FALSE
                 SEL-BRW:VISIBLE         = FALSE
                 CB_Area:VISIBLE         = FALSE.
      WHEN 3 THEN
          ASSIGN LI_Pin:VISIBLE           = FALSE
                 LC_PerName:VISIBLE       = FALSE
                 /*PROD-BRW:SCREEN-VALUE    = ""
                 SEL-BRW:SCREEN-VALUE     = ""*/
                 LC_Agent:VISIBLE         = FALSE
                 LC_AgtName:VISIBLE       = FALSE
                 PROD-BRW:VISIBLE         = TRUE
                 SEL-BRW:VISIBLE          = TRUE
                 CB_Area:VISIBLE          = FALSE.
      WHEN 4 THEN DO:
          FOR EACH CODES WHERE CODES.Tbl_Name = "AGENT AREA" NO-LOCK:
              LC_Area = LC_Area + CODES.CODE + " | " + CODES.Eng_Full + ",".               
          END.
          LC_Area = SUBSTRING(LC_Area, 1, LENGTH(LC_Area) - 1).
          ASSIGN LI_Pin:VISIBLE           = FALSE
                 LC_PerName:VISIBLE       = FALSE
                 LC_Agent:VISIBLE         = FALSE
                 LC_AgtName:VISIBLE       = FALSE
                 PROD-BRW:VISIBLE         = FALSE
                 SEL-BRW:VISIBLE          = FALSE
                 CB_Area:VISIBLE          = TRUE
                 CB_Area:LIST-ITEMS       = LC_Area
                 CB_Area:SCREEN-VALUE     = ENTRY(1, LC_Area, ",").
      END.
  END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW
&Scoped-define SELF-NAME SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW C-Win
ON LEFT-MOUSE-DBLCLICK OF SEL-BRW IN FRAME MAIN-FRAME
DO:
   FIND CURRENT T-SELECTED EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-SELECTED THEN DO:
      LC_Work = T-SELECTED.Product.
      DELETE T-SELECTED.
      OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */


ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       LC_WORK = (IF GC_STACK = "" THEN string(0)
                  ELSE (substr(ENTRY(2,ENTRY(NUM-ENTRIES(GC_STACK), GC_STACK),":"),4))
                 )
       THIS-PROCEDURE:PRIVATE-DATA   = "{&MODULE}" + 
                                       ":TP-" + string(THIS-PROCEDURE) +
                                       ":CW-" + string(CURRENT-WINDOW) +
                                       ":PP-" + LC_WORK
       LL_VIEWED                     = FALSE.
/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
/*ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI. */
ON CLOSE OF THIS-PROCEDURE DO:
    &IF DEFINED(UIB_is_Running) EQ 0 &THEN
      RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
      Assign LI_WORK = LOOKUP(THIS-PROCEDURE:PRIVATE-DATA, GC_STACK).
      IF LI_WORK > 0 THEN 
         ASSIGN ENTRY(LI_WORK, GC_STACK) = "*"
                GC_STACK = REPLACE(GC_STACK, ",*,", ",")
                GC_STACK = REPLACE(GC_STACK, ",*", "")
                GC_STACK = REPLACE(GC_STACK, "*,", "")
                GC_STACK = REPLACE(GC_STACK, "*", "").
    &ENDIF
    IF LL_VIEWED THEN DO:
        RUN disable_UI.
    END.
    ELSE IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                                      ELSE RETURN.
   END.

   /* These events will close the window and terminate the procedure.
      NOTE: a) Yhis will override any user-defined triggers previously
               defined on the window.
            b) The IF FRAME... statement was added to prevent WINDOW-CLOSE 
               if any CHILD FRAME is ACTIVE                                */

   ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
     IF FRAME MAIN-FRAME:VISIBLE   = yes AND
        FRAME MAIN-FRAME:SENSITIVE = yes THEN
        APPLY "CLOSE":U TO THIS-PROCEDURE.
     RETURN NO-APPLY.
   END.

   ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
     IF FRAME MAIN-FRAME:VISIBLE   = yes AND
        FRAME MAIN-FRAME:SENSITIVE = yes THEN DO:
        APPLY "CLOSE":U TO THIS-PROCEDURE.
        RETURN NO-APPLY.
     END.
   END.
/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN BtnSecur IN DQ-LIB1 (FRAME MAIN-FRAME:HANDLE, "{&MODULE}").
   ASSIGN GC_STACK    = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                                   THIS-PROCEDURE:PRIVATE-DATA
          LD-FromDate = DATE(MONTH(TODAY), 1, YEAR(TODAY))
          LD-ToDate   = TODAY
          LD-AsAt     = TODAY.

  RUN enable_UI.
  ASSIGN LC_Agent:VISIBLE   = FALSE
         LC_AgtName:VISIBLE = FALSE 
         LI_Pin:VISIBLE     = FALSE
         LC_PerName:VISIBLE = FALSE
         CB_Area:VISIBLE    = FALSE
         LL_VIEWED          = TRUE
         LL_Current         = TRUE
         LL_Current:CHECKED = TRUE.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.
{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel C-Win 
PROCEDURE CallExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN cOrgXLS         = GetProgram ("Insur\Reports\LossRatio.xls", GL_Develop)
           cXLSFile        = GC_Dir + "LossRatio.xls"
           cXLSCaption     = "Loss Ratio report : " + STRING(TODAY,"99/99/9999")
           iXLSSetupSheet  = 4
           iHideSheetsFrom = 3
           lXLSDelFiles    = NO.
    RUN CreateExcel.
    ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateLossRatio C-Win 
PROCEDURE CreateLossRatio :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF PARAM BUFFER POLCOM FOR POLCOM.
DEF VAR LC_CurDesc  AS CHAR NO-UNDO.
DEF VAR LC_Area     AS CHAR NO-UNDO.
DEF VAR LC_Type     AS CHAR NO-UNDO.
DEF VAR LC_Branch   AS CHAR NO-UNDO.
DEF VAR LC_AgtName  AS CHAR NO-UNDO.
DEF VAR LC_AreaDesc AS CHAR NO-UNDO.
DEF VAR LC_TypeDesc AS CHAR NO-UNDO.
DEF VAR LC_BrDesc   AS CHAR NO-UNDO.

DEF INPUT PARAMETER PC-Name     AS CHAR     NO-UNDO.

DEF VAR LD-LossRatio    AS DEC  NO-UNDO.
DEF VAR LD-LRClaimed    AS DEC  NO-UNDO.

LD-LRClaimed = LD-PaidClaim + (LD-LOSClaim - LD-FOSClaim).
IF LD-Earned = 0 THEN 
    LD-LossRatio = 0.
ELSE 
    LD-LossRatio = MAX (LD-LRClaimed / LD-Earned, 0) * 100.

RUN Lib/GetCyDes.p(POLCOM.Cur_Code, NO, OUTPUT LC_CurDesc).
LC_CurDesc = ENTRY(2, LC_CurDesc).

FIND FIRST AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
IF AVAIL AGENTS THEN DO:
    RUN lib/GetAName.p(AGENTS.Agt_Code, NO, OUTPUT LC_AgtName).
    ASSIGN LC_Area = AGENTS.Agt_Area 
           LC_Type = AGENTS.Agt_Type.
    
    FIND FIRST CODES WHERE CODES.Tbl_Name = "AGENT TYPE" 
                       AND CODES.CODE     = LC_Type NO-LOCK NO-ERROR.
    IF AVAIL CODES THEN LC_TypeDesc = CODES.Eng_Full.


    FIND FIRST CODES WHERE CODES.Tbl_Name = "AGENT AREA" 
                       AND CODES.CODE     = LC_Area NO-LOCK NO-ERROR.
    IF AVAIL CODES THEN LC_AreaDesc = CODES.Eng_Full.

END.
FIND FIRST PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
IF AVAIL PRODUCT THEN DO:
    LC_Branch = Br_Code.
    FIND FIRST BRANCH WHERE BRANCH.Br_Code = LC_Branch NO-LOCK NO-ERROR.
    IF AVAIL BRANCH THEN 
        LC_BrDesc = BRANCH.Eng_Desc.
END.
LL_Found = TRUE.
CREATE T-LRATIO.
ASSIGN T-LRATIO.Product    = (IF RS_Option <> 3 THEN POLCOM.Product ELSE POLCOM.Agt_Code)
       T-LRATIO.Policy_No  = (IF RS_Option = 3 THEN POLCOM.Product + "/" ELSE "") + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9"))
       T-LRATIO.AgentCode  = POLCOM.Agt_Code
       T-LRATIO.AgentName  = LC_AgtName
       T-LRATIO.Inception  = POLCOM.Inception /*(IF LL_Current THEN POLCOM.Inception ELSE POLCOM.Expiry)*/
       T-LRATIO.Expiry     = POLCOM.Expiry
       T-LRATIO.PinName    = PC-Name
       T-LRATIO.Cur_Code   = POLCOM.Cur_Code + "," + LC_CurDesc
       T-LRATIO.AgtType    = LC_Type
       T-LRATIO.TypeDesc   = LC_TypeDesc
       T-LRATIO.AgtArea    = LC_Area
       T-LRATIO.AreaDesc   = LC_AreaDesc
       T-LRATIO.Branch     = LC_Branch
       T-LRATIO.BranchDesc = LC_BrDesc
       T-LRATIO.Earned     = LD-Earned
       T-LRATIO.LOSClaim   = LD-LOSClaim
       T-LRATIO.FOSClaim   = LD-FOSClaim
       T-LRATIO.PaidClaim  = LD-PaidClaim
       T-LRATIO.LossRatio  = LD-LossRatio.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelLRatio C-Win 
PROCEDURE DelLRatio :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-LRatio:
    DELETE T-LRatio.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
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
  DISPLAY LD-AsAt LL-Charges LL-Comm LL-Cost CB_Area LD-FromDate LD-ToDate 
          Rs_Option LI_Pin LC_Agent CB_Currency LC_AgtName LC_PerName 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  ENABLE PROD-BRW SEL-BRW LD-AsAt LL-Charges LL-Comm LL-Cost CB_Area LL_Current 
         LD-FromDate LD-ToDate Rs_Option LI_Pin LC_Agent CB_Currency B_Compute 
         B_Print B_Cancel RECT-147 RECT-148 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel C-Win 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LD-FCRate       AS DEC  NO-UNDO.
DEF VAR LD-USDRate      AS DEC  NO-UNDO.
DEF VAR LD-Rate         AS DEC  NO-UNDO.
DEF VAR LD-TotEarned    AS DEC  NO-UNDO.
DEF VAR LD-TotLOSClaim  AS DEC  NO-UNDO.
DEF VAR LD-TotFOSClaim  AS DEC  NO-UNDO.
DEF VAR LD-TotPaidClaim AS DEC  NO-UNDO.
DEF VAR LD-TotLossRatio AS DEC  NO-UNDO.
DEF VAR LC-Header       AS CHAR NO-UNDO.
DEF VAR LC_Date         AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName   = GC_Dir + "LossRatio.txt"
          LC_Files    = cFileName
          cSheetsList = cFileName
          iXNRec      = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").

   RUN Lib/GetCyRat.p(TODAY, "02", OUTPUT LD-USDRate).

   FOR EACH T-LRATIO NO-LOCK:
       RUN Lib/GetCyRat.p(TODAY, ENTRY(1, T-LRATIO.Cur_Code), OUTPUT LD-FCRate).
       IF CB_Currency = "Control Currency" THEN
           LD-Rate = LD-FCRate / LD-USDRate.
       ELSE
           LD-Rate = LD-FCRate.
       ASSIGN LD-TotEarned    = LD-TotEarned    + (T-LRATIO.Earned    * LD-Rate)
              LD-TotLOSClaim  = LD-TotLOSClaim  + (T-LRATIO.LOSClaim  * LD-Rate)
              LD-TotFOSClaim  = LD-TotFOSClaim  + (T-LRATIO.FOSClaim  * LD-Rate)
              LD-TotPaidClaim = LD-TotPaidClaim + (T-LRATIO.PaidClaim * LD-Rate).
       EXPORT STREAM X-STREAM DELIMITER "," 
            T-LRATIO.Product  
           (IF RS_Option <> 4 THEN STRING(T-LRATIO.Policy_No) ELSE STRING(T-LRATIO.Policy_No) + " / " + T-LRATIO.AgentCode)
            "d" + STRING(T-LRATIO.Inception, "99/99/9999")     
            (IF T-LRATIO.Expiry <> ? THEN "d" + STRING(T-LRATIO.Expiry, "99/99/9999") ELSE "")
            T-LRATIO.PinName                                                 
            ENTRY(2, T-LRATIO.Cur_Code)                                                
            STRING(T-LRATIO.Earned, "->>>,>>>,>>9.99")                               
            STRING(T-LRATIO.FOSClaim, "->>>,>>>,>>9.99")                             
            STRING(T-LRATIO.LOSClaim, "->>>,>>>,>>9.99")                             
            STRING(T-LRATIO.PaidClaim, "->>>,>>>,>>9.99")                            
            STRING(T-LRATIO.LossRatio, "->>>,>>>,>>9.99"). 
       iXnRec = iXnRec + 1.
   END.
   IF  LD-TotEarned = 0 THEN 
       LD-TotLossRatio = 0.
   ELSE 
       LD-TotLossRatio = MAX ((LD-TotPaidClaim + LD-TotLOSClaim - LD-TotFOSClaim) / LD-TotEarned, 0) * 100.

   EXPORT STREAM X-STREAM DELIMITER "," "" "" "" "" "" "" "" "" "" "" "".
   EXPORT STREAM X-STREAM DELIMITER "," 
        ""                                                 
        ""
        ""
        ""
        "Totals in:  " + CB_Currency
        ""
        STRING(LD-TotEarned, "->>>,>>>,>>9.99")                               
        STRING(LD-TotFOSClaim, "->>>,>>>,>>9.99")                             
        STRING(LD-TotLOSClaim, "->>>,>>>,>>9.99")                             
        STRING(LD-TotPaidClaim, "->>>,>>>,>>9.99")                            
        STRING(LD-TotLossRatio, "->>>,>>>,>>9.99"). 
   iXnRec = iXnRec + 2.

   OUTPUT STREAM X-STREAM CLOSE.
   cFileName = GC_Dir + "LossRatioHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).

   CASE RS_Option:
       WHEN 1 THEN
           LC-Header = "For Person: " + LC_PerName  + " (" + STRING(LI_Pin, ">>>>>>>>9") + ")". 
       WHEN 2 THEN
           LC-Header = "For Agent: " + LC_AgtName  + " (" + LC_Agent + ")". 
       WHEN 3 THEN
           LC-Header = "For Product(s): " + LC_Product. /*LC_ProdName  + " (" + LC_Product + ")". */
       WHEN 4 THEN
           LC-Header = "For Area: " + ENTRY(2, CB_Area:SCREEN-VALUE, "|")  + " (" + ENTRY(1, CB_Area:SCREEN-VALUE, "|") + ")". 
   END CASE.
   LC_Date = "".
   IF LL_Current THEN
       LC_Date = "Based On Issuance".

   EXPORT STREAM X-STREAM DELIMITER ","
         CAPS(GC_CoName)
         GC_UserID
         "d" + STRING(TODAY,"99/99/9999")
         "t" + STRING(TIME, "HH:MM")
         LC_Date + " From: " + STRING(LD-FromDate, "99/99/9999") + "  To: " + STRING(LD-ToDate, "99/99/9999")
         LC-Header
         iXnRec.

   EXPORT STREAM X-STREAM DELIMITER "," 
        (IF RS_Option <> 3 THEN "Product" ELSE "Agent")
        (IF RS_Option <> 4 THEN "Policy No" ELSE "Policy No / Agent")
        (IF LL_Current THEN "Inception" ELSE "First Inception")
        "Expiry"
        (IF RS_Option = 1 THEN "Agent Name" ELSE "Policy Holder Name")
        "Currency"
        "Earned"
        "O/S Begin"
        "O/S End"
        "Paid"
        "Loss Ratio".

   OUTPUT STREAM X-STREAM CLOSE.


   cFileName = GC_Dir + "LossRatioData.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).

   FOR EACH T-LRATIO NO-LOCK:
       EXPORT STREAM X-STREAM DELIMITER "," 
            (IF RS_Option = 3 THEN ENTRY(1, T-LRATIO.Policy_No, "/") ELSE T-LRATIO.Product)
            T-LRATIO.Policy_No  
            T-LRATIO.AgentCode
            T-LRATIO.AgentName
            "d" + STRING(T-LRATIO.Inception, "99/99/9999")     
            (IF T-LRATIO.Expiry <> ? THEN "d" + STRING(T-LRATIO.Expiry, "99/99/9999") ELSE "")
            IF RS_Option = 1 THEN LC_PerName ELSE T-LRATIO.PinName                                                 
            ENTRY(2, T-LRATIO.Cur_Code) 
            T-LRATIO.AgtType
            T-LRATIO.TypeDesc
            T-LRATIO.AgtArea
            T-LRATIO.AreaDesc
            T-LRATIO.Branch
            T-LRATIO.BranchDesc
            STRING(T-LRATIO.Earned, "->>>,>>>,>>9.99")                               
            STRING(T-LRATIO.FOSClaim, "->>>,>>>,>>9.99")                             
            STRING(T-LRATIO.LOSClaim, "->>>,>>>,>>9.99")                             
            STRING(T-LRATIO.PaidClaim, "->>>,>>>,>>9.99")                            
            STRING(T-LRATIO.LossRatio, "->>>,>>>,>>9.99"). 
   END.
   OUTPUT STREAM X-STREAM CLOSE.


   ASSIGN cSheetsList    = GC_Dir + "LossRatioHdr.txt" + "," + cSheetsList + "," + GC_Dir + "LossRatioData.txt"
          cDestSheetCol  = ",,"
          cXLSNRec       = "2" + "," + TRIM(String(iXnRec,">>>>>9")) + "," + TRIM(String(iXnRec,">>>>>9"))
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.
   SESSION:SET-WAIT-STATE ("").
END.

RUN CallExcel.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LossRatio C-Win 
PROCEDURE LossRatio :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF PARAM BUFFER POLCOM FOR POLCOM.

DEF INPUT PARAMETER PD-From  AS DATE     NO-UNDO.
DEF INPUT PARAMETER PD-To    AS DATE     NO-UNDO.
DEF INPUT PARAMETER PC-Name  AS CHAR     NO-UNDO.

DEF BUFFER BPOLCOM FOR POLCOM.
DEF VAR LD-LOSClaim1    AS DEC NO-UNDO.
DEF VAR LD-FOSClaim1    AS DEC NO-UNDO.
DEF VAR LD-PaidClaim1   AS DEC NO-UNDO.
DEF VAR LD-Earned1      AS DEC NO-UNDO.
DEF VAR LD-Net1         AS DEC NO-UNDO.
DEF VAR LD-Total1       AS DEC NO-UNDO.

    RUN lib\GETCLAIM.P (BUFFER POLCOM, LD-FromDate, ?, "O", LL_Current, OUTPUT LD-FOSClaim).
    IF LL_Current THEN DO:
        RUN lib\GETCLAIM.P (BUFFER POLCOM, LD-AsAt, ?, "O", LL_Current, OUTPUT LD-LOSClaim).
        RUN lib\GETCLAIM.P (BUFFER POLCOM, LD-AsAt, LD-FromDate, "P",  LL_Current, OUTPUT LD-PaidClaim).
        RUN lib\GETSUBSC.P (BUFFER POLCOM, LD-FromDate, LD-AsAt, LL_Current, LC_PremOpt, 75, OUTPUT LD-Earned, OUTPUT LD-Net, OUTPUT LD-Total).
    END.
    ELSE DO:
        RUN lib\GETCLAIM.P (BUFFER POLCOM, LD-ToDate, ?, "O", LL_Current, OUTPUT LD-LOSClaim).
        RUN lib\GETCLAIM.P (BUFFER POLCOM, LD-ToDate, LD-FromDate, "P",  LL_Current, OUTPUT LD-PaidClaim).
        RUN lib\GETSUBSC.P (BUFFER POLCOM, LD-FromDate, LD-ToDate, LL_Current, LC_PremOpt, 75, OUTPUT LD-Earned, OUTPUT LD-Net, OUTPUT LD-Total).
    END.
    FIND FIRST PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
    IF LL_Current THEN
        IF AVAIL PRODUCT AND NOT PRODUCT.Open_Cover THEN
            FOR EACH BPOLCOM WHERE BPOLCOM.Product            = POLCOM.Product
                               AND BPOLCOM.Policy_No          = POLCOM.Policy_No
                               AND BPOLCOM.Rec_Type           = "2"
                               AND SUBSTRING(STRING(BPOLCOM.Policy_Seq,"9999"), 1, 2) <> SUBSTRING(STRING(POLCOM.Policy_Seq,"9999"), 1, 2)
                               AND BPOLCOM.STATUS_Code        = "X" NO-LOCK:
                /*IF RECID(BPOLCOM) = RECID(POLCOM) THEN NEXT.
                IF BPOLCOM.Pol_SerNo = POLCOM.Pol_SerNo THEN NEXT.*/
                IF BPOLCOM.Inception < LD-FromDate OR BPOLCOM.Inception > LD-ToDate THEN NEXT.
                RUN lib\GETCLAIM.P (BUFFER BPOLCOM, LD-AsAt, ?, "O", LL_Current, OUTPUT LD-LOSClaim1).
                RUN lib\GETCLAIM.P (BUFFER BPOLCOM, LD-FromDate, ?, "O", LL_Current, OUTPUT LD-FOSClaim1).
                RUN lib\GETCLAIM.P (BUFFER BPOLCOM, LD-AsAt, LD-FromDate, "P",  LL_Current, OUTPUT LD-PaidClaim1).
                RUN lib\GETSUBSC.P (BUFFER BPOLCOM, LD-FromDate, LD-AsAt,  LL_Current, LC_PremOpt, 75, OUTPUT LD-Earned1, OUTPUT LD-Net1, OUTPUT LD-Total1). 

                ASSIGN LD-LOSClaim  = LD-LOSClaim  + LD-LOSClaim1
                       LD-FOSClaim  = LD-FOSClaim  + LD-FOSClaim1
                       LD-PaidClaim = LD-PaidClaim + LD-PaidClaim1
                       LD-Earned    = LD-Earned    + LD-Earned1.
            END.

RUN CreateLossRatio (BUFFER POLCOM, PC-Name).
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

