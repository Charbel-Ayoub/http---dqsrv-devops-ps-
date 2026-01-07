&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
{Incl\Sysvar.i}
{Incl\GetProg.i}
{insur\Claims\MotorClaims\MotorClm-Var.i NEW}     

&SCOPED-DEFINE path_name    "Insur\claims\MotorClaims\"

&SCOPED-DEFINE MENU_RUN     yes
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

DEF STREAM DataStream.

DEF VAR LC_Item        AS CHAR NO-UNDO.
DEF VAR LC_PIN         AS CHAR NO-UNDO.
DEF VAR LC_Header      AS CHAR NO-UNDO.
DEF VAR LI_NbrSelected AS INT  NO-UNDO.
DEF VAR LC_Work        AS CHAR NO-UNDO.
DEF VAR LC_ControlCy   AS CHAR NO-UNDO.
DEF VAR LC_LocalCy     AS CHAR NO-UNDO.
DEF VAR PB_NRecords    AS INT  NO-UNDO.
DEF VAR LD_CYRate      AS DEC  NO-UNDO.
DEF VAR LD_CCRate      AS DEC  NO-UNDO.
DEF VAR LC_BIItem      AS CHAR NO-UNDO.
DEF VAR LL_Stopped     AS LOG  NO-UNDO.
DEF VAR LC_Cur         AS CHAR NO-UNDO.
DEF VAR LC_CurDesc     AS CHAR NO-UNDO.
DEF VAR LC_Program     AS CHAR NO-UNDO.
DEF VAR LC_ATBI        AS CHAR NO-UNDO.
DEF VAR LC_ProdList    AS CHAR NO-UNDO.
DEF VAR i              AS INT  NO-UNDO.
DEF VAR LD_Cur         AS DEC  NO-UNDO EXTENT 3.
DEF NEW SHARED VAR LC_ReportType   AS CHAR NO-UNDO.
DEF NEW SHARED VAR LC_ReportHeader AS CHAR NO-UNDO.
DEF NEW SHARED VAR LC_HeaderLabel  AS CHAR NO-UNDO.
DEF NEW SHARED VAR LD_TotDthEval   AS DEC  NO-UNDO.
DEF NEW SHARED VAR LD_TotDthPaid   AS DEC  NO-UNDO.
DEF NEW SHARED VAR LD_TotIndEval   AS DEC  NO-UNDO.    
DEF NEW SHARED VAR LD_TotIndPaid   AS DEC  NO-UNDO.        
DEF NEW SHARED VAR LD_TotIPEval    AS DEC  NO-UNDO.            
DEF NEW SHARED VAR LD_TotIPPaid    AS DEC  NO-UNDO.                
DEF NEW SHARED VAR LD_TotOPEval    AS DEC  NO-UNDO.                    
DEF NEW SHARED VAR LD_TotOPPaid    AS DEC  NO-UNDO.  
DEF NEW SHARED VAR LL_Garage       AS LOG  NO-UNDO.
DEF NEW SHARED VAR LC_Attention    AS CHAR NO-UNDO.

DEF TEMP-TABLE T-Selected 
    FIELD T-Code LIKE Product.Product.

DEF TEMP-TABLE T-DetClm
    FIELD T-PIN      AS INT 
    FIELD T-Name     AS CHAR 
    FIELD T-Item     AS CHAR
    FIELD NbClaims   AS INT
    FIELD TotalAmt   AS DEC
    FIELD TotalCost  AS DEC
    FIELD PctAmt     AS DEC
    FIELD PctCost    AS DEC
    FIELD PctClaim   AS DEC
    FIELD PctNbr     AS DEC
    INDEX IndDet T-PIN T-Item.

DEF NEW SHARED TEMP-TABLE T-DetailBI
    FIELD T-ClmSerNo    AS INT
    FIELD T-ClaimNo     AS CHAR 
    FIELD T-Product     AS CHAR 
    FIELD T-Policy      AS INT
    FIELD T-Occur       AS DATE
    FIELD T-Declared    AS DATE 
    FIELD T-PIN         AS INT
    FIELD T-Name        AS CHAR
    FIELD T-Cur         AS CHAR
    FIELD T-DthEval     AS DEC
    FIELD T-DthPaid     AS DEC 
    FIELD T-IndEval     AS DEC
    FIELD T-IndPaid     AS DEC 
    FIELD T-IPEval      AS DEC
    FIELD T-IPPaid      AS DEC 
    FIELD T-OPEval      AS DEC
    FIELD T-OPPaid      AS DEC 
    INDEX IndBI T-ClmSerNo .
    
DEF NEW SHARED TEMP-TABLE T-Detail
    FIELD T-ClmSerNo    AS INT 
    FIELD T-ClaimNo     AS CHAR
    FIELD T-Product     AS CHAR 
    FIELD T-PolicyNo    AS INT 
    FIELD T-Occur       AS DATE
    FIELD T-Declared    AS DATE 
    FIELD T-Cur         AS CHAR
    FIELD T-ClmEval     AS DEC 
    FIELD T-ClmOS       AS DEC 
    FIELD T-ClmPaid     AS DEC 
    FIELD T-UnknownPIN  AS INT
    FIELD T-PerPIN      AS INT 
    FIELD T-PerName     AS CHAR 
    FIELD T-PerEval     AS DEC 
    FIELD T-PerPaid     AS DEC 
    FIELD T-SPPerPaid   AS DEC 
    FIELD T-SPPerEval   AS DEC 
    FIELD T-Item        AS CHAR
    INDEX PerDet T-ClmSerNo T-PerPIN  /*unique*/
    INDEX PerPIN T-PerPIN T-Item 
    INDEX IPIN   T-UnknownPIN.

DEF NEW SHARED TEMP-TABLE T-Sum
    FIELD T-PerPin   AS INT 
    FIELD T-PerName  AS CHAR 
    FIELD T-NbClm    AS INT 
    FIELD T-PerPct   AS DEC 
    FIELD T-PerPaid  AS DEC 
    FIELD T-PerEval  AS DEC 
    FIELD T-SPPerPaid AS DEC 
    FIELD T-SPPerEval AS DEC 
    INDEX PerSum T-PerPin 
    INDEX NbClm T-NbClm.

DEF TEMP-TABLE T-Claims
    FIELD ClaimSerNo  AS INT
    FIELD DateOccured AS DATE 
    INDEX I-Clm  ClaimSerNo
    INDEX I-Date DateOccured.

{incl\ExcelDef.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME PROD-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODUCT T-SELECTED

/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW 
&Scoped-define QUERY-STRING-PROD-BRW FOR EACH PRODUCT ~
      WHERE PRODUCT.TemplateCode = "AMI" OR  ~
PRODUCT.TemplateCode = "MFP" NO-LOCK
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY PROD-BRW FOR EACH PRODUCT ~
      WHERE PRODUCT.TemplateCode = "AMI" OR  ~
PRODUCT.TemplateCode = "MFP" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW PRODUCT


/* Definitions for BROWSE SEL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SEL-BRW T-Selected.T-Code 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SEL-BRW 
&Scoped-define QUERY-STRING-SEL-BRW FOR EACH T-SELECTED NO-LOCK
&Scoped-define OPEN-QUERY-SEL-BRW OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
&Scoped-define TABLES-IN-QUERY-SEL-BRW T-SELECTED
&Scoped-define FIRST-TABLE-IN-QUERY-SEL-BRW T-SELECTED


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-PROD-BRW}~
    ~{&OPEN-QUERY-SEL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Cb_Currency dFrom dTo iPIN LL_Bodily ~
TypeChoice LAbSp PROD-BRW SEL-BRW Li_PrintOpt Btn_OK Btn_Cancel Lc_Note ~
RECT-182 RECT-187 
&Scoped-Define DISPLAYED-OBJECTS Cb_Currency dFrom dTo iPIN cName LL_Bodily ~
Li_MedicalType TypeChoice llChoice LAbSp Rs-LabSP Li_PrintOpt LC_Status 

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

DEFINE BUTTON Btn_OK AUTO-GO 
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

DEFINE VARIABLE Cb_Currency AS CHARACTER FORMAT "X(256)":U 
     LABEL "Select Currency" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 22.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 61.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dFrom AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE dTo AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE iPIN AS INTEGER FORMAT ">>>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Lc_Note AS CHARACTER FORMAT "X(256)":U INITIAL "Group and Bancassurance Policies are not included in this report" 
      VIEW-AS TEXT 
     SIZE 83.6 BY .57
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Press Print to Start Generating the Report." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 83.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_MedicalType AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Passenger", 1,
"Bodily Injury", 2,
"Both", 3
     SIZE 55.6 BY .81 NO-UNDO.

DEFINE VARIABLE Li_PrintOpt AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Print Excel", 1,
"Print PDF", 2
     SIZE 14.6 BY 1.62 NO-UNDO.

DEFINE VARIABLE llChoice AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Expert", 1,
"Garage", 2,
"Supplier", 3
     SIZE 65.8 BY .81 NO-UNDO.

DEFINE VARIABLE Rs-LabSP AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Labor", 1,
"Spare Parts", 2
     SIZE 48.2 BY .95 NO-UNDO.

DEFINE RECTANGLE RECT-182
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.4 BY 1.76.

DEFINE RECTANGLE RECT-187
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19 BY 2.14.

DEFINE VARIABLE LAbSp AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.8 BY .81 NO-UNDO.

DEFINE VARIABLE LL_Bodily AS LOGICAL INITIAL no 
     LABEL "Medical Report" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY .81 NO-UNDO.

DEFINE VARIABLE TypeChoice AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.6 BY .81 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY PROD-BRW FOR 
      PRODUCT SCROLLING.

DEFINE QUERY SEL-BRW FOR 
      T-SELECTED SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW Main-Dlg _STRUCTURED
  QUERY PROD-BRW DISPLAY
      PRODUCT.Product FORMAT "X(3)":U COLUMN-FONT 4
      PRODUCT.Prod_Desc FORMAT "X(40)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 50.4 BY 6.29
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "All Insurance Products".

DEFINE BROWSE SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SEL-BRW Main-Dlg _STRUCTURED
  QUERY SEL-BRW DISPLAY
      T-Selected.T-Code COLUMN-LABEL "Product" FORMAT "x(3)":U
            WIDTH 7.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SIZE 12.6 BY 6.29
         BGCOLOR 15 FGCOLOR 9 FONT 4 TOOLTIP "Selected Products".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Cb_Currency AT ROW 3.05 COL 60.6 COLON-ALIGNED
     dFrom AT ROW 3.1 COL 6 COLON-ALIGNED
     dTo AT ROW 3.1 COL 29.2 COLON-ALIGNED
     iPIN AT ROW 4.29 COL 6 COLON-ALIGNED
     cName AT ROW 4.29 COL 20.4 COLON-ALIGNED NO-LABEL
     LL_Bodily AT ROW 5.67 COL 8
     Li_MedicalType AT ROW 5.67 COL 28.6 NO-LABEL
     TypeChoice AT ROW 6.67 COL 8
     llChoice AT ROW 6.71 COL 13.2 NO-LABEL
     LAbSp AT ROW 7.62 COL 8
     Rs-LabSP AT ROW 7.67 COL 13.2 NO-LABEL
     PROD-BRW AT ROW 9 COL 5.4
     SEL-BRW AT ROW 9 COL 68.2
     B_SelectAll AT ROW 9.19 COL 59.6
     B_SelectOne AT ROW 10.62 COL 59.6
     B_DeSelectOne AT ROW 12.57 COL 59.6
     B_DeSelectAll AT ROW 13.95 COL 59.6
     Li_PrintOpt AT ROW 16.48 COL 5.4 NO-LABEL
     Btn_OK AT ROW 16.57 COL 36.4
     Btn_Cancel AT ROW 16.57 COL 56.2
     LC_Status AT ROW 18.52 COL 1.4 NO-LABEL
     Lc_Note AT ROW 19.71 COL 1.4 NO-LABEL
     RECT-182 AT ROW 1.1 COL 2
     RECT-187 AT ROW 16.19 COL 4.2
     "MOTOR STATISTICS" VIEW-AS TEXT
          SIZE 31.2 BY 1.1 AT ROW 1.43 COL 25.4
          FGCOLOR 1 FONT 23
     " Printing Options:" VIEW-AS TEXT
          SIZE 17.2 BY .67 AT ROW 15.52 COL 4.4
          BGCOLOR 0 FGCOLOR 15 
     SPACE(63.99) SKIP(4.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Motor Statisitcs"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB PROD-BRW Rs-LabSP Main-Dlg */
/* BROWSE-TAB SEL-BRW PROD-BRW Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_DeSelectAll IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DeSelectOne IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectAll IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SelectOne IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cName IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Lc_Note IN FRAME Main-Dlg
   NO-DISPLAY ALIGN-L                                                   */
ASSIGN 
       Lc_Note:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RADIO-SET Li_MedicalType IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET llChoice IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       PROD-BRW:MAX-DATA-GUESS IN FRAME Main-Dlg         = 50.

/* SETTINGS FOR RADIO-SET Rs-LabSP IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       SEL-BRW:PRIVATE-DATA IN FRAME Main-Dlg           = 
                "SEL-BRW".

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW
/* Query rebuild information for BROWSE PROD-BRW
     _TblList          = "ims.PRODUCT"
     _Where[1]         = "PRODUCT.TemplateCode = ""AMI"" OR 
PRODUCT.TemplateCode = ""MFP"""
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" ? ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" ? "X(40)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SEL-BRW
/* Query rebuild information for BROWSE SEL-BRW
     _TblList          = "Temp-Tables.T-SELECTED"
     _FldNameList[1]   > "_<CALC>"
"T-Selected.T-Code" "Product" "x(3)" ? ? ? ? ? ? ? no ? no no "7.6" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SEL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Motor Statisitcs */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
  ASSIGN LL_Stopped = YES .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Print */
DO:
  ASSIGN dFrom dTo iPIN LLChoice LL_Bodily TypeChoice Li_MedicalType LabSP Rs-LabSp.
  
  RUN ValidateData.
  IF RETURN-VALUE <> "" THEN RETURN "VALIDATION-ERROR".

  RUN Initialization.
  IF RETURN-VALUE <> "" THEN RETURN "INITIALIZATION-ERROR".

  IF LL_Bodily THEN DO: /*Medical Report*/
      RUN PrintBodily.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
  END.
  ELSE DO:
      MESSAGE "Attention! All Entities with Nbr. Claims < 25 will not show in the report" SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
      RUN GenerateReport.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DeSelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DeSelectAll Main-Dlg
ON CHOOSE OF B_DeSelectAll IN FRAME Main-Dlg /* << */
DO:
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
   LC_Work = T-SELECTED.T-Code.
   FIND CURRENT T-SELECTED EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-SELECTED THEN DO:
       DELETE T-SELECTED.
       LI_NbrSelected  = LI_NbrSelected - 1.
       OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
       FIND LAST T-SELECTED WHERE T-SELECTED.T-Code <= LC_Work NO-LOCK NO-ERROR.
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
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SelectOne
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SelectOne Main-Dlg
ON CHOOSE OF B_SelectOne IN FRAME Main-Dlg /* > */
DO:
   IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.T-Code = PRODUCT.Product NO-LOCK) THEN DO:
       CREATE T-SELECTED.
       ASSIGN T-SELECTED.T-Code = PRODUCT.Product
              LI_NbrSelected  = LI_NbrSelected + 1.
   END.
   OPEN QUERY SEL-BRW FOR EACH T-SELECTED NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Cb_Currency
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cb_Currency Main-Dlg
ON VALUE-CHANGED OF Cb_Currency IN FRAME Main-Dlg /* Select Currency */
DO:
  ASSIGN {&Self-Name}.
  IF Cb_Currency = "Control Currency" THEN
      ASSIGN LC_Cur = "CC".
  ELSE
      ASSIGN LC_Cur = "LC".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFrom Main-Dlg
ON LEAVE OF dFrom IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&Self-Name} NO-ERROR. /*Date Occured*/
  IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date format".
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dTo Main-Dlg
ON LEAVE OF dTo IN FRAME Main-Dlg /* To */
DO:
  ASSIGN {&Self-Name} NO-ERROR. /*Date Occured*/
  IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date format".
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Main-Dlg
ON HELP OF iPIN IN FRAME Main-Dlg /* PIN */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Persons.w(TRUE, "", INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE  = ENTRY(1,LC_RETURN)
                cName:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iPIN Main-Dlg
ON LEAVE OF iPIN IN FRAME Main-Dlg /* PIN */
DO:
  ASSIGN {&Self-Name}.
  IF iPIN = 0 THEN DO :
      IF LL_Bodily THEN DO:
          APPLY "Value-Changed" TO Li_MedicalType.
      END.
      ELSE DO:
          IF LabSP THEN DO:
              APPLY "Value-Changed" TO Rs-LabSP.
          END.
          ELSE DO:
              APPLY "Value-Changed" TO LLChoice.
          END.

      END.
      RETURN "".
  END.
  FIND Persons WHERE Persons.PIN = iPIN NO-LOCK NO-ERROR.
  IF AVAIL Persons THEN DO:
      ASSIGN cName:SCREEN-VALUE = {Incl\FullName.i}
             cName .
  END.
  ELSE DO:
      APPLY "Help" TO SELF .
      RETURN NO-APPLY .
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LAbSp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LAbSp Main-Dlg
ON VALUE-CHANGED OF LAbSp IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}.
  IF LabSP THEN DO:
      ASSIGN Rs-LabSp:SENSITIVE       = TRUE
             TypeChoice:SENSITIVE     = FALSE
             TypeChoice:SCREEN-VALUE  = "no"
             TypeChoice
             LLChoice:SENSITIVE       = FALSE
             LL_Bodily:SENSITIVE      = FALSE
             LL_Bodily:SCREEN-VALUE   = "no"
             LL_Bodily
             Li_MedicalType:SENSITIVE = FALSE .
      APPLY "Value-Changed" TO Rs-LabSP.
  END.
  ELSE DO:
      ASSIGN Rs-LabSp:SENSITIVE       = FALSE
             TypeChoice:SENSITIVE     = TRUE
             LL_Bodily:SENSITIVE      = TRUE.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_MedicalType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_MedicalType Main-Dlg
ON VALUE-CHANGED OF Li_MedicalType IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}
          LC_ProdList = ""
          cName       = (IF iPIN = 0 THEN "All Hospitals" ELSE cName)
          cName:SCREEN-VALUE = cName .

  CASE Li_MedicalType :
      WHEN 1 THEN DO:   /*Passenger*/
          FOR EACH Product WHERE Product.TemplateCode = "Ami" NO-LOCK : /*MFP can't be done coz cover by policy ?*/
              RUN TEMPLATEVALUE(Product.Product, "A01", "ATBI", OUTPUT LC_ATBI) . /* Lc_ATBI = "Y" => Bodily Injury product */
              IF LC_Atbi = "N" THEN
                  ASSIGN LC_ProdList = LC_ProdList + ","  + Product.Product .
          END.
      END.
      WHEN 2 THEN DO: /*Bodily Injury*/
          FOR EACH Product WHERE Product.TemplateCode = "Ami" NO-LOCK :
              RUN TEMPLATEVALUE(Product.Product, "A01", "ATBI", OUTPUT LC_ATBI) . /* Lc_ATBI = "Y" => Bodily Injury product */
              IF LC_Atbi = "Y" THEN
                  ASSIGN LC_ProdList = LC_ProdList + ","  + Product.Product .
          END.
      END.
      OTHERWISE DO:
          FOR EACH Product WHERE Product.TemplateCode = "AMI"
                              OR Product.TemplateCode = "MFP" NO-LOCK :
              ASSIGN LC_ProdList = LC_ProdList + "," + Product.Product .
          END.
      END.
  END CASE.
  
  ASSIGN LC_ProdList = SUBSTR(LC_ProdList,2).

  FOR EACH T-Selected :
      DELETE T-Selected .
  END.
  DO i = 1 TO NUM-ENTRIES(LC_ProdList):
      CREATE T-Selected.
      ASSIGN T-Selected.T-Code = ENTRY(i,LC_ProdList).
  END.
  {&Open-Query-Sel-Brw}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_PrintOpt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_PrintOpt Main-Dlg
ON VALUE-CHANGED OF Li_PrintOpt IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME llChoice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL llChoice Main-Dlg
ON VALUE-CHANGED OF llChoice IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}.
  CASE LLChoice:
      WHEN 1 THEN DO:
          ASSIGN cName     = (IF iPIN = 0 THEN "All Experts" ELSE cName) 
                 LC_Item   = Lc_ItemXP
                 LC_Header = "Expert".
      END.
      WHEN 2  THEN DO:
          ASSIGN cName     = (IF iPIN = 0 THEN "All Garages" ELSE cName)
                 LC_Item   = Lc_ItemLAB + "," + Lc_ItemSP
                 LC_Header = "Garage".
      END.
      WHEN 3 THEN DO:
          ASSIGN cName     = (IF iPIN = 0 THEN "All Suppliers" ELSE cName)
                 LC_Item   = Lc_ItemSP
                 LC_Header = "Supplier".
      END.
  END CASE.
  ASSIGN cName:SCREEN-VALUE = cName .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Bodily
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Bodily Main-Dlg
ON VALUE-CHANGED OF LL_Bodily IN FRAME Main-Dlg /* Medical Report */
DO:
  ASSIGN {&Self-Name}.
  IF LL_Bodily THEN DO:
      ASSIGN Li_MedicalType:SENSITIVE = TRUE
             LabSP:SENSITIVE          = FALSE
             LabSP:SCREEN-VALUE       = "no"
             LabSP                    = NO
             Rs-LabSP:SENSITIVE       = FALSE 
             TypeChoice:SENSITIVE     = FALSE
             TypeChoice:SCREEN-VALUE  = "no"
             TypeChoice               = NO
             LLChoice:SENSITIVE       = FALSE .
      APPLY "Value-changed" TO Li_MedicalType .
  END.
  ELSE DO:
      ASSIGN TypeChoice:SENSITIVE     = TRUE
             LabSP:SENSITIVE          = TRUE
             Li_MedicalType:SENSITIVE = FALSE.
      FOR EACH T-Selected:
          DELETE T-Selected.
      END.
      {&Open-query-Sel-brw}
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW Main-Dlg
ON ENTRY OF PROD-BRW IN FRAME Main-Dlg
DO:
   APPLY "VALUE-CHANGED" TO PROD-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF PROD-BRW IN FRAME Main-Dlg
DO:
IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW Main-Dlg
ON RETURN OF PROD-BRW IN FRAME Main-Dlg
DO:
   IF B_SelectOne:SENSITIVE THEN APPLY "CHOOSE" TO B_SelectOne.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW Main-Dlg
ON VALUE-CHANGED OF PROD-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE PRODUCT THEN DO:
      ENABLE B_SelectAll WITH FRAME MAIN-DLG.
      IF CAN-FIND(T-SELECTED WHERE T-SELECTED.T-Code = PRODUCT.Product NO-LOCK) THEN
          DISABLE B_SelectOne WITH FRAME MAIN-DLG.
      ELSE
         ENABLE B_SelectOne WITH FRAME MAIN-DLG.
     
   END.
   ELSE DO:
      DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-DLG.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rs-LabSP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rs-LabSP Main-Dlg
ON VALUE-CHANGED OF Rs-LabSP IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}.
  ASSIGN cName     = (IF iPIN = 0 THEN "All Garages and Suppliers" ELSE cName)
         cName:SCREEN-VALUE = cName .
  IF Rs-LabSP = 1 THEN /*Item Labor no matter if garage or supplier*/
      ASSIGN LC_Item   = LC_ItemLab
             LC_Header = "Entities".
  ELSE /*Spare Parts*/
      ASSIGN LC_Item   = LC_ItemSP
             LC_Header = "Entities".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SEL-BRW
&Scoped-define SELF-NAME SEL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-BRW Main-Dlg
ON ENTRY OF SEL-BRW IN FRAME Main-Dlg
DO:
   DISABLE B_SelectAll B_SelectOne WITH FRAME MAIN-DLG.
   APPLY "VALUE-CHANGED" TO SEL-BRW.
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
      FIND PRODUCT WHERE PRODUCT.Product = T-SELECTED.T-Code NO-LOCK NO-ERROR.
/*       IF AVAILABLE PRODUCT THEN DO:                      */
/*          ASSIGN LC_Desc:LABEL = "Product"                */
/*                 LC_Desc:SCREEN-VALUE = PRODUCT.Prod_Desc */
/*                 LC_Desc:TOOLTIP = "Product Description". */
/*       END.                                               */
   END.
   ELSE DO:
      DISABLE B_DeSelectAll B_DeSelectOne WITH FRAME MAIN-DLG.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TypeChoice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TypeChoice Main-Dlg
ON VALUE-CHANGED OF TypeChoice IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}.
  IF TypeChoice THEN DO:
      ASSIGN LLChoice:SENSITIVE       = TRUE
             LABSP:SENSITIVE          = FALSE
             LABSP:SCREEN-VALUE       = "no"
             LABSP
             LL_Bodily:SENSITIVE      = FALSE
             LL_Bodily:SCREEN-VALUE   = "no"
             LL_Bodily
             Rs-LabSp:SENSITIVE       = FALSE
             Li_MedicalType:SENSITIVE = FALSE .
      APPLY "Value-Changed" TO LLChoice.
  END.
  ELSE DO:                       
      ASSIGN LLChoice:SENSITIVE  = FALSE
             LABSP:SENSITIVE     = TRUE
             LL_Bodily:SENSITIVE = TRUE.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT EQ ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
    RUN enable_UI.
    RUN SetFrame.
    WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
{incl\ExclProc.i}
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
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
  DISPLAY Cb_Currency dFrom dTo iPIN cName LL_Bodily Li_MedicalType TypeChoice 
          llChoice LAbSp Rs-LabSP Li_PrintOpt LC_Status 
      WITH FRAME Main-Dlg.
  ENABLE Cb_Currency dFrom dTo iPIN LL_Bodily TypeChoice LAbSp PROD-BRW SEL-BRW 
         Li_PrintOpt Btn_OK Btn_Cancel Lc_Note RECT-182 RECT-187 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportBI Main-Dlg 
PROCEDURE ExportBI :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LI_NBR          AS INT  NO-UNDO. /*Nbr records in details sheet*/

DO WITH FRAME Main-Dlg: 
    /*Header*/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "BIStatHdr.TXT"
           cSheetsList   = LC_FileName
           cDestSheetCol = "F"  
           cXLSNRec      = "1".
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM").
    OUTPUT STREAM DataStream CLOSE.

    /*Details sheet records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "BIRec.TXT"
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",Q"    
           LI_Nbr        = 0.
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).

    FOR EACH T-DetailBI NO-LOCK BY T-DetailBI.T-ClmSerNo:
        RUN SetProgressBar(1).
        EXPORT STREAM DataStream DELIMITER ","
            T-DetailBI.T-ClaimNo 
            T-DetailBI.T-Product + " / " + TRIM(STRING(T-DetailBI.T-Policy,">>>>>>>>9"))  
            " " + STRING(T-DetailBI.T-Occur,"99/99/9999")   
            " " + STRING(T-DetailBI.T-Declared,"99/99/9999")
            T-DetailBI.T-PIN
            T-DetailBI.T-Name    
            T-DetailBI.T-Cur
            T-DetailBI.T-DthEval 
            T-DetailBI.T-DthPaid 
            T-DetailBI.T-IndEval 
            T-DetailBI.T-IndPaid 
            T-DetailBI.T-IPEval  
            T-DetailBI.T-IPPaid  
            T-DetailBI.T-OPEval  
            T-DetailBI.T-OPPaid . 
        Li_Nbr = Li_Nbr + 1 .
    END.    
    
    FIND FIRST T-DetailBI NO-LOCK NO-ERROR.
    IF AVAIL T-DetailBI THEN DO:
        EXPORT STREAM DataStream DELIMITER ","
            " " 
            " "
            " "
            " "  
            " "
            " "
            "TOTAL: "
            LD_TotDthEval 
            LD_TotDthPaid 
            LD_TotIndEval 
            LD_TotIndPaid 
            LD_TotIPEval  
            LD_TotIPPaid  
            LD_TotOPEval  
            LD_TotOPPaid.
        Li_Nbr = Li_Nbr + 1 .
    END.
    
    OUTPUT STREAM DataStream CLOSE.

    ASSIGN LC_Status = "".
    ASSIGN Li_NBR   = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))  
           cORgXLS  = {&path_name} + "BIStat.xls"
           cXLSFile = SESSION:TEMP-DIRECTORY + "BIStat.xls"
           cXLSCaption     = "Bodily Injury Statistics"
           iXLSSetupSheet  = 3 
           iHideSheetsFrom = 2
           lXLSDelFiles    = NO
           hXLSParentHndl  = FRAME Main-Dlg:HANDLE .
    RUN CreateExcel.    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportGarage Main-Dlg 
PROCEDURE ExportGarage :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LI_NBR          AS INT  NO-UNDO. /*Nbr records in details sheet*/
DEF VAR LI_NB           AS INT  NO-UNDO. /*Nbr records in summary sheet*/

DO WITH FRAME Main-Dlg: 
    /*Header*/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "GarageHdr.TXT"
           cSheetsList   = LC_FileName
           cDestSheetCol = "E"  
           cXLSNRec      = "1".
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM")
           "Garage with Nbr. Claims < 25 will not show in th report" .
    OUTPUT STREAM DataStream CLOSE.

    /*Details sheet records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "GarageRec.TXT"
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",P"   
           LI_Nbr        = 0.
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-Detail NO-LOCK :
        RUN SetProgressBar(1).
        EXPORT STREAM DataStream DELIMITER ","
            T-Detail.T-Product + " / " + TRIM(STRING(T-Detail.T-PolicyNo,">>>>>>>>9"))
            T-Detail.T-PerPIN
            T-Detail.T-PerName 
            T-Detail.T-ClaimNo
            " " + STRING(T-Detail.T-Occur,"99/99/9999")
            " " + STRING(T-Detail.T-Declared,"99/99/9999")
            T-Detail.T-Cur
            T-Detail.T-ClmEval
            T-Detail.T-ClmOS
            T-Detail.T-ClmPaid
            T-Detail.T-PerEval 
            T-Detail.T-PerPaid 
            T-Detail.T-SPPerEval
            T-Detail.T-SPPerPaid.
        Li_Nbr = Li_Nbr + 1 .
    END.    
    OUTPUT STREAM DataStream CLOSE.

    /*Summary Sheet Records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "SumGarageRec.TXT"
           LI_NB = 0
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",H".     
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-Sum NO-LOCK :
        RUN SetProgressBar(1).
        EXPORT STREAM DataStream DELIMITER ","
            T-Sum.T-PerPIN
            T-Sum.T-PerName
            T-Sum.T-NbClm
            T-Sum.T-PerPct
            T-Sum.T-PerEval
            T-Sum.T-PerPaid
            T-Sum.T-SPPerEval 
            T-Sum.T-SPPerPaid .
            LI_Nb = LI_Nb + 1.
    END.
    OUTPUT STREAM DataStream CLOSE.
    ASSIGN LC_Status = "".
    ASSIGN Li_NBR   = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
           LI_Nb    = (IF LI_Nb  = 0 THEN 1 ELSE LI_Nb)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(LI_Nb,">>>>>>>>9")) 
           cORgXLS  = {&path_name} + "GarageStatistics.xls"
           cXLSFile = SESSION:TEMP-DIRECTORY + "GarageStatistics.xls"
           cXLSCaption     = "Motor Garage Statistics"
           iXLSSetupSheet  = 4 
           iHideSheetsFrom = 3
           lXLSDelFiles    = NO
           hXLSParentHndl  = FRAME Main-Dlg:HANDLE .
                                                 
    RUN CreateExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel Main-Dlg 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LI_NBR          AS INT  NO-UNDO. /*Nbr records in details sheet*/
DEF VAR LI_NB           AS INT  NO-UNDO. /*Nbr records in summary sheet*/

DO WITH FRAME Main-Dlg: 
    /*Header*/
    ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "XPHdr.TXT" 
           cSheetsList   = LC_FileName
           cDestSheetCol = "I"  
           cXLSNRec      = "1".
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    IF LabSp THEN DO:
        IF Rs-LabSP = 1 THEN
            ASSIGN LC_Header = "Labor".
        ELSE
            ASSIGN LC_Header = "Spare Parts".
    END.
    EXPORT STREAM DataStream DELIMITER ","
           GC_CoName
           GC_UserID
           "D" + STRING(TODAY,"99/99/9999")
           "T" + STRING(Time, "HH:MM")
           (IF LabSp THEN "Entities" ELSE LC_Header) + " with Nbr. Claims < 25 will not show in the report" 
           LC_Header + " Eval"
           LC_Header + " Paid"
           LC_Header + " Eval"
           LC_Header + " Paid".
    OUTPUT STREAM DataStream CLOSE.

    /*Details sheet records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "XPRec.TXT"
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",M"   
           LI_Nbr        = 0.
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-Detail NO-LOCK :
        RUN SetProgressBar(1).
        EXPORT STREAM DataStream DELIMITER ","
            T-Detail.T-Product + " / " + TRIM(STRING(T-Detail.T-PolicyNo,">>>>>>>>9"))
            T-Detail.T-PerPIN
            T-Detail.T-PerName 
            T-Detail.T-ClaimNo
            " " + STRING(T-Detail.T-Occur,"99/99/9999")
            " " + STRING(T-Detail.T-Declared,"99/99/9999")
            T-Detail.T-Cur
            T-Detail.T-ClmEval
            T-Detail.T-ClmOS
            T-Detail.T-ClmPaid
            T-Detail.T-PerEval
            T-Detail.T-PerPaid .
        Li_Nbr = Li_Nbr + 1 .
    END.    
    OUTPUT STREAM DataStream CLOSE.

    /*Summary Sheet Records*/
    ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "SumXPRec.TXT"
           LI_NB = 0
           cSheetsList   = cSheetsList + "," + LC_FileName
           cDestSheetCol = cDestSheetCol + ",H".     
    OUTPUT STREAM DataStream TO VALUE(LC_FileName).
    FOR EACH T-Sum NO-LOCK :
        RUN SetProgressBar(1).
        EXPORT STREAM DataStream DELIMITER ","
            T-Sum.T-PerPIN
            T-Sum.T-PerName
            T-Sum.T-NbClm
            T-Sum.T-PerPct
            T-Sum.T-PerEval
            T-Sum.T-PerPaid.
            LI_Nb = LI_Nb + 1.
    END.
    OUTPUT STREAM DataStream CLOSE.
    ASSIGN LC_Status = "".
    ASSIGN Li_NBR   = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
           LI_Nb    = (IF LI_Nb  = 0 THEN 1 ELSE LI_Nb)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) + "," + TRIM(STRING(LI_Nb,">>>>>>>>9")) 
           cORgXLS  = {&path_name} + "MotorStatistics.xls"
           cXLSFile = SESSION:TEMP-DIRECTORY + "MotorStatistics.xls"
           cXLSCaption     = "Motor " + LC_Header + " Statistics"
           iXLSSetupSheet  = 4 
           iHideSheetsFrom = 3
           lXLSDelFiles    = NO
           hXLSParentHndl  = FRAME Main-Dlg:HANDLE .
    RUN CreateExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateReport Main-Dlg 
PROCEDURE GenerateReport :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
  
------------------------------------------------------------------------------*/
DEF VAR Li_NbClaims   AS INT  NO-UNDO .
DEF VAR i             AS INT  NO-UNDO.
DEF VAR LL_Unknown    AS LOG  NO-UNDO.
DEF VAR iNewPIN       AS INT  NO-UNDO.
DEF VAR Li_OrigPIN    AS INT  NO-UNDO.

DEF BUFFER B-Detail FOR T-Detail.

DO WITH FRAME Main-Dlg:

    ASSIGN LL_Stopped = NO
           LL_Garage  = FALSE 
           LC_Attention = "". 
    
    MAIN-LOOP:
    FOR EACH T-Claims WHERE T-Claims.DateOccured >= dFrom
                        AND T-Claims.DateOccured <= dTo NO-LOCK,
        EACH Claims   WHERE Claims.ClaimSerNo     = T-Claims.ClaimSerno NO-LOCK:

        PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE MAIN-LOOP.

        IF Claims.ClaimLink <> 0 THEN NEXT .   /*Linked to an event so claims related already counted Celine 26-01-06*/
        ASSIGN Li_NbClaims = Li_NbClaims + 1.  /*Total number of claims during the selected period*/

        RUN SetProgressBar(1).

        IF LOOKUP(Claims.Cur_Code,"01,02,03") = 0  THEN
            RUN Lib\GetCyRat.p(TODAY, Claims.Cur_Code, OUTPUT LD_CYRate).
        ELSE
            ASSIGN LD_CyRate = LD_Cur[INT(Claims.Cur_Code)]. 

        FOR EACH ClaimItem WHERE ClaimItem.ClaimSerNo = Claims.ClaimSerNo NO-LOCK:

            IF LOOKUP(ClaimItem.ITEM,LC_Item) = 0        THEN NEXT .
            IF LC_Pin <> "All" AND ClaimItem.PIN <> iPIN THEN NEXT .
            ASSIGN LL_Unknown = FALSE.

            IF TypeChoice THEN DO:
                IF ClaimItem.ITEM = LC_ItemSP THEN DO: /*For Spare Parts, check if garage or supplier or even undefined type*/
                    FIND Supplier WHERE Supplier.PIN = ClaimItem.PIN NO-LOCK NO-ERROR.
                    IF NOT AVAIL Supplier THEN DO:
                        ASSIGN LL_Unknown = TRUE.
                    END.
                    ELSE DO:
                        ASSIGN LL_Unknown = FALSE.
                        IF Supplier.TYPE = "S" AND LLChoice = 2 THEN NEXT. /*If it is a supplier but criteria is garage then next*/
                        IF Supplier.TYPE = "G" AND LLChoice = 3 THEN NEXT. /*If it is a garage but criteria is supplier then next*/
                    END.
                END.
                ASSIGN iNewPIN    = (IF LL_Unknown THEN 0 ELSE ClaimItem.PIN)
                       Li_OrigPIN = ClaimItem.PIN. 
            END.
            ELSE DO:       /*LabSP*/
                ASSIGN iNewPIN    = ClaimItem.PIN
                       Li_OrigPIN = ClaimItem.PIN. 
            END.

            FIND T-Detail WHERE T-Detail.T-ClmSerNo = ClaimItem.ClaimSerNo 
                            AND T-Detail.T-PerPin   = LI_OrigPIN NO-ERROR .
            IF NOT AVAIL T-Detail THEN DO:
                FIND Persons WHERE Persons.PIN = Li_OrigPIN NO-LOCK NO-ERROR.
                IF NOT AVAIL Persons THEN RETURN "NO-PERSON".
                
                CREATE T-Detail.
                ASSIGN T-Detail.T-ClmSerNo   = ClaimItem.ClaimSerNo 
                       T-Detail.T-ClaimNo    = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear, "9999") + "/" + TRIM(STRING(Claims.ClaimNo, ">>>>>>>>9"))
                       T-Detail.T-PerPin     = Li_OrigPIN
                       T-Detail.T-UnknownPIN = iNewPIN
                       T-Detail.T-PerName    = (IF iNewPIN = 0 THEN {Incl\FullName.i} + " (Unknown Garage / Supplier)" ELSE {Incl\FullName.i})
                       T-Detail.T-Product    = Claims.Product 
                       T-Detail.T-PolicyNo   = Claims.Policy_No
                       T-Detail.T-Occur      = Claims.DateOccured 
                       T-Detail.T-Declared   = Claims.DateDeclared 
                       T-Detail.T-Cur        = LC_CurDesc
                       T-Detail.T-ClmEval    = (IF LC_Cur = "CC" THEN Claims.ClaimEval[3] /*control currency */ ELSE /*Local Currency*/ Claims.ClaimEval[2])
                       T-Detail.T-ClmOS      = (IF LC_Cur = "CC" /*control currency*/ THEN (Claims.ClaimEval[3] - Claims.ClaimPaid[3]) ELSE /*Local Currency */ (Claims.ClaimEval[2] - Claims.ClaimPaid[2]))
                       T-Detail.T-ClmPaid    = (IF LC_Cur = "CC" /*Control Currency*/ THEN Claims.ClaimPaid[3]  ELSE /*Local Currency*/ Claims.ClaimPaid[2])
                       T-Detail.T-ITem       = ClaimItem.ITEM .
            END.
                
            IF LABSP THEN
                ASSIGN T-Detail.T-PerEval = T-Detail.T-PerEval + ROUND(ClaimItem.ClaimEval * (LD_CYRate / LD_CCRate),2)
                       T-Detail.T-PerPaid = T-Detail.T-PerPaid + ROUND(ClaimItem.ClaimPaid * (LD_CYRate / LD_CCRate) ,2).
            ELSE DO:
                CASE LLChoice:
                    WHEN 1 OR WHEN 3 THEN DO: /*Expert or suppliers*/
                        ASSIGN T-Detail.T-PerEval = T-Detail.T-PerEval + ROUND(ClaimItem.ClaimEval * (LD_CYRate / LD_CCRate),2)
                               T-Detail.T-PerPaid = T-Detail.T-PerPaid + ROUND(ClaimItem.ClaimPaid * (LD_CYRate / LD_CCRate) ,2).
                    END.
                    WHEN 2 THEN DO: /*Garage*/
                        IF ClaimItem.ITEM = LC_ItemLab THEN /*Labor*/
                            ASSIGN T-Detail.T-PerEval = T-Detail.T-PerEval + ROUND(ClaimItem.ClaimEval * (LD_CYRate / LD_CCRate),2)
                                   T-Detail.T-PerPaid = T-Detail.T-PerPaid + ROUND(ClaimItem.ClaimPaid * (LD_CYRate / LD_CCRate) ,2).
                        ELSE /*Spare Parts */
                            ASSIGN T-Detail.T-SPPerEval = T-Detail.T-SPPerEval + ROUND(ClaimItem.ClaimEval * (LD_CYRate / LD_CCRate),2)
                                   T-Detail.T-SPPerPaid = T-Detail.T-SPPerPaid + ROUND(ClaimItem.ClaimPaid * (LD_CYRate / LD_CCRate) ,2).
                    END.
                END CASE.
            END.
        END.   /*for each claimitem*/
    END. /*for each t-claims*/
    
    FOR EACH T-Detail WHERE T-Detail.T-UnknownPIN = 0 : /*If it's unknown but has a labor so it's for sure a garage*/
        FIND FIRST B-Detail WHERE B-Detail.T-PerPIN = T-Detail.T-PerPIN
                              AND B-Detail.T-Item   = LC_ItemLab NO-LOCK NO-ERROR.
        IF AVAIL B-Detail THEN DO:
            FIND Persons WHERE Persons.PIN = T-Detail.T-PerPIN NO-LOCK NO-ERROR.
            IF NOT AVAIL Persons THEN RETURN "NO-PERSON".
            ASSIGN T-Detail.T-UnknownPIN = T-Detail.T-PerPIN
                   T-Detail.T-PerName    = {Incl\FullName.i}. 
        END.
    END.

    FOR EACH T-Detail NO-LOCK BREAK BY T-Detail.T-UnknownPIN : /*Because I want all unknown garages and suppliers together*/
        RUN SetProgressBar(1).
        IF FIRST-OF(T-Detail.T-UnknownPIN) THEN DO:
            FIND T-Sum WHERE T-Sum.T-PerPin = T-Detail.T-UnknownPIN NO-LOCK NO-ERROR.
            IF NOT AVAIL T-Sum THEN DO:
                CREATE T-Sum .
                ASSIGN T-Sum.T-PerPin  = T-Detail.T-UnknownPIN
                       T-Sum.T-PerName = (IF T-Detail.T-UnknownPIN = 0 THEN "Unknown Garage / Supplier" ELSE T-Detail.T-PerName).
            END.
        END.

        FIND T-Sum WHERE T-Sum.T-PerPin = T-Detail.T-UnknownPIN NO-ERROR.
        IF NOT AVAIL T-Sum THEN DO :
            MESSAGE "Error".
            RETURN "Err".
        END.

        ASSIGN T-Sum.T-NbClm     = T-Sum.T-NbClm + 1
               T-Sum.T-PerPaid   = T-Sum.T-PerPaid   + T-Detail.T-PerPaid         
               T-Sum.T-PerEval   = T-Sum.T-PerEval   + T-Detail.T-PerEval 
               T-Sum.T-SPPerPaid = T-Sum.T-SPPerPaid + T-Detail.T-SPPerPaid 
               T-Sum.T-SPPerEval = T-Sum.T-SPPerEval + T-Detail.T-SPPerEval . 

        IF LAST-OF(T-Detail.T-UnknownPIN) THEN
            ASSIGN T-Sum.T-PerPct = ROUND(T-Sum.T-NbClm / Li_NbClaims,3) * 100 .
    END.
    IF NOT Gl_Develop  THEN DO:
        FOR EACH T-Sum WHERE T-Sum.T-NbClm < 25:
            FOR EACH T-Detail WHERE T-Detail.T-UnknownPIN = T-Sum.T-PerPIN :
                DELETE T-Detail.
            END.
            DELETE T-Sum .
        END. 
    END.
    IF LABSP THEN DO:
        IF Li_PrintOpt = 2 /*PDF*/ THEN DO:
            IF Rs-LabSP = 1 THEN
                ASSIGN LC_HeaderLabel = "Labor".
            ELSE
                ASSIGN LC_HeaderLabel = "S/P".
            ASSIGN LC_Attention = "Entities with Nbr. Claims < 25 will not show in the report"
                   LC_ReportHeader = "Statistics Details"
                   LC_ReportType = "XP" 
                   LC_Program    = GetProgram("Insur\Claims\MotorClaims\PrintMotorStat.p",GL_Develop).
            RUN VALUE(LC_Program).
        END.
        ELSE
            RUN ExportToExcel.
        IF RETURN-VALUE <> "" THEN RETURN "Error". 
    END.
    ELSE DO: /*TypeChoice*/
        ASSIGN LC_ReportHeader = "Statistics Details".
        CASE llChoice:
            WHEN 1 OR WHEN 3 THEN DO:
                IF Li_PrintOpt = 2 THEN DO:
                    IF llChoice = 1 THEN
                        ASSIGN LC_HeaderLabel = "Expert"
                               LC_Attention = "Experts with Nbr. Claims < 25 will not show in the report".
                    ELSE
                        ASSIGN LC_Attention = "Suppliers with Nbr. Claims < 25 will not show in the report"
                               LC_HeaderLabel = "Supp.".
                    ASSIGN LC_ReportType = "XP" 
                           LC_Program = GetProgram("Insur\Claims\MotorClaims\PrintMotorStat.p",GL_Develop).
                    RUN VALUE(LC_Program).
                END.
                ELSE
                    RUN ExportToExcel.
                IF RETURN-VALUE <> "" THEN RETURN "Error" .
           END.
           WHEN 2 THEN DO:
               ASSIGN LC_ReportHeader = "Details of Garage Statistics".
               IF Li_PrintOpt = 2 THEN DO:
                   ASSIGN LC_HeaderLabel = "Labor"
                          LL_Garage     = TRUE
                          LC_ReportType = "ST" 
                          LC_Program    = GetProgram("Insur\Claims\MotorClaims\PrintMotorStat.p",GL_Develop).
                   RUN VALUE(LC_Program).
               END.
               ELSE
                   RUN ExportGarage.
               IF RETURN-VALUE <> "" THEN RETURN "Error" .

           END.
        END.
    END.
    ASSIGN LC_Status:SCREEN-VALUE = ""
           LC_Status. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Initialization Main-Dlg 
PROCEDURE Initialization :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_CurrentCur AS CHAR NO-UNDO.

DO WITH FRAME Main-Dlg:
    
    RUN SetProgressBar(0).

    FOR EACH T-DetailBI:
        DELETE T-DetailBI.
    END.

    FOR EACH T-Claims:
        DELETE T-Claims.
    END.

    FOR EACH T-Detail:
        DELETE T-Detail.
    END.

    FOR EACH T-Sum:
        DELETE T-Sum.
    END.

    IF iPIN = 0 THEN
        ASSIGN LC_PIN = "All".
    ELSE
        LC_PIN = "" .

    ASSIGN LL_Stopped = NO.

    IF LC_Cur = "CC" THEN
        ASSIGN LC_CurrentCur = LC_ControlCy.
    ELSE
        ASSIGN LC_CurrentCur = LC_LocalCy.

    /*If the rate is calculated every time in the loop, it takes time*/
    RUN Lib\GetCyRat.p(TODAY,LC_CurrentCur,OUTPUT LD_CCRate).
    FIND Currency WHERE Currency.Cur_Code = LC_CurrentCur NO-LOCK NO-ERROR.
    IF NOT AVAIL Currency THEN DO:
        MESSAGE "Error in currency!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    
    ASSIGN LC_CurDesc = Currency.Cur_Short .

    RUN Lib\GetCyRat.p(TODAY, "01", OUTPUT LD_Cur[1]).
    RUN Lib\GetCyRat.p(TODAY, "02", OUTPUT LD_Cur[2]).
    RUN Lib\GetCyRat.p(TODAY, "03", OUTPUT LD_Cur[3]).

    /*This was done to be able because we want claimserno and dateoccured as index and this index is not available on the Claims table
    so we create it on t-claims temp table created for this purpose*/
    CLM-LOOP:
    FOR EACH T-Selected NO-LOCK,
        EACH Claims WHERE Claims.Product = T-Selected.T-Code
                      AND NOT VoidClaim NO-LOCK :
        PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE CLM-LOOP.
        RUN SetProgressBar(1).

        FIND T-Claims WHERE T-Claims.ClaimSerNo = Claims.ClaimSerNo NO-LOCK NO-ERROR.
        IF NOT AVAIL T-Claims THEN DO:
            CREATE T-Claims.
            ASSIGN T-Claims.ClaimSerNo  = Claims.ClaimSerNo
                   T-Claims.DateOccured = Claims.DateOccured. 
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintBodily Main-Dlg 
PROCEDURE PrintBodily :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_MedCover   AS CHAR NO-UNDO.
DEF VAR LC_Cover      AS CHAR NO-UNDO.

DO WITH FRAME Main-Dlg:
    ASSIGN LC_BIItem       =  LC_ItemDEATH + "," + LC_ItemIND + "," + LC_ItemMEDIN + "," + LC_ItemMEDOUT
           LD_TotDthEval   =  0
           LD_TotDthPaid   =  0
           LD_TotIndEval   =  0
           LD_TotIndPaid   =  0
           LD_TotIPEval    =  0
           LD_TotIPPaid    =  0
           LD_TotOPEval    =  0
           LD_TotOPPaid    =  0
           LL_Garage       = FALSE 
           LC_Attention    = ""
           LL_Stopped      = NO
           Li_MedicalType.

    CASE Li_MedicalType:
        WHEN 1 THEN ASSIGN LC_Cover = "PSG".
        WHEN 2 THEN ASSIGN LC_Cover = "BI".
        OTHERWISE   ASSIGN LC_Cover = "".
    END CASE.

    IF LC_Cover <> "" THEN DO:
        FIND Codes WHERE Codes.Tbl_Name = "_MotorClaims"
                     AND Codes.CODE     = LC_Cover NO-LOCK NO-ERROR.
        IF NOT AVAIL Codes THEN DO:
            MESSAGE "System Table was not found!" SKIP
                    "Please contact your system administrator. " 
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
        ASSIGN LC_MedCover = Codes.Repl_With .
    END.
    ELSE DO:
        ASSIGN LC_MedCover = "".
    END.
    
    MAIN-LOOP:
    FOR EACH T-Claims  WHERE T-Claims.DateOccured   >= dFrom
                         AND T-Claims.DateOccured   <= dTo NO-LOCK,
        EACH Claims    WHERE Claims.ClaimSerNo       = T-Claims.ClaimSerNo NO-LOCK,
        EACH ClaimItem WHERE ClaimItem.ClaimSerNo    = Claims.ClaimSerNo NO-LOCK ,
        EACH Persons WHERE Persons.Pin = Claims.Pin NO-LOCK :

        PROCESS EVENTS.
        IF LL_Stopped THEN LEAVE MAIN-LOOP.
        
        IF LOOKUP(ClaimItem.Item,LC_BIItem) = 0        THEN NEXT .
        IF LC_Pin <> "All"   AND ClaimItem.PIN <> iPIN THEN NEXT .
        IF LC_MedCover <> "" AND LOOKUP(ClaimItem.CoverClass,LC_MedCover) = 0 THEN NEXT .

        RUN SetProgressBar(1).

        IF LOOKUP(Claims.Cur_Code,"01,02,03") = 0  THEN
            RUN Lib\GetCyRat.p(TODAY, Claims.Cur_Code, OUTPUT LD_CYRate).
        ELSE
            ASSIGN LD_CyRate = LD_Cur[INT(Claims.Cur_Code)].  
        
        FIND T-DetailBI WHERE T-DetailBI.T-ClmSerNo = Claims.ClaimSerNo NO-ERROR.
        IF NOT AVAIL T-DetailBI THEN DO:
            CREATE T-DetailBI.
            ASSIGN T-DetailBI.T-ClmSerNo = Claims.ClaimSerNo 
                   T-DetailBI.T-ClaimNo  = Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear, "9999") + "/" + TRIM(STRING(Claims.ClaimNo, ">>>>>>>>9"))
                   T-DetailBI.T-Product  = Claims.Product
                   T-DetailBI.T-Policy   = Claims.Policy_No
                   T-DetailBI.T-Occur    = Claims.DateOccured
                   T-DetailBI.T-Declared = Claims.DateDeclared 
                   T-DetailBI.T-PIN      = Claims.PIN
                   T-DetailBI.T-Name     = {Incl\FullName.i}
                   T-DetailBI.T-Cur      = LC_CurDesc .
        END.
        
        CASE ClaimItem.ITEM :
            WHEN LC_ItemDEATH THEN DO:
                ASSIGN T-DetailBI.T-DthEval = ROUND(ClaimItem.ClaimEval * (LD_CYRate / LD_CCRate),2)
                       T-DetailBI.T-DthPaid = ROUND(ClaimItem.ClaimPaid * (LD_CYRate / LD_CCRate),2).
            END.
            WHEN LC_ItemIND THEN DO:
                ASSIGN T-DetailBI.T-IndEval = ROUND(ClaimItem.ClaimEval * (LD_CYRate / LD_CCRate),2) 
                       T-DetailBI.T-IndPaid = ROUND(ClaimItem.ClaimPaid * (LD_CYRate / LD_CCRate),2).
            END.
            WHEN LC_ItemMEDIN THEN DO:
                ASSIGN  T-DetailBI.T-IPEval = ROUND(ClaimItem.ClaimEval * (LD_CYRate / LD_CCRate),2) 
                        T-DetailBI.T-IPPaid = ROUND(ClaimItem.ClaimPaid * (LD_CYRate / LD_CCRate),2).
            END.
            WHEN LC_ItemMEDOUT THEN DO:
                 ASSIGN T-DetailBI.T-OPEval = ROUND(ClaimItem.ClaimEval * (LD_CYRate / LD_CCRate),2)
                        T-DetailBI.T-OPPaid = ROUND(ClaimItem.ClaimPaid * (LD_CYRate / LD_CCRate),2).
            END.  
        END CASE.
    END.
    
    FOR EACH T-DetailBI NO-LOCK:
        ASSIGN LD_TotDthEval   =  LD_TotDthEval  +  T-DetailBI.T-DthEval
               LD_TotDthPaid   =  LD_TotDthPaid  +  T-DetailBI.T-DthPaid
               LD_TotIndEval   =  LD_TotIndEval  +  T-DetailBI.T-IndEval
               LD_TotIndPaid   =  LD_TotIndPaid  +  T-DetailBI.T-IndPaid
               LD_TotIPEval    =  LD_TotIPEval   +  T-DetailBI.T-IPEval 
               LD_TotIPPaid    =  LD_TotIPPaid   +  T-DetailBI.T-IPPaid 
               LD_TotOPEval    =  LD_TotOPEval   +  T-DetailBI.T-OPEval 
               LD_TotOPPaid    =  LD_TotOPPaid   +  T-DetailBI.T-OPPaid .
    END.
    IF LI_PrintOpt = 2 /*PDF*/ THEN DO:
        ASSIGN LC_ReportType = "BI"
               LC_ReportHeader = "Bodily Injury Statistics"
               LC_Program      = GetProgram("Insur\Claims\MotorClaims\PrintMotorStat.p",GL_Develop).
        RUN VALUE(LC_Program).
    END.
    ELSE
        RUN ExportBI.
    IF RETURN-VALUE <> "" THEN RETURN "Error".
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
   GET FIRST PROD-BRW NO-LOCK.
   DO WHILE AVAILABLE PRODUCT:
       IF NOT CAN-FIND(T-SELECTED WHERE T-SELECTED.T-Code = PRODUCT.Product NO-LOCK) THEN DO:
           CREATE T-SELECTED.
           ASSIGN T-SELECTED.T-Code = PRODUCT.Product
                  LI_NbrSelected  = LI_NbrSelected + 1.
      END.
      GET NEXT PROD-BRW NO-LOCK.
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
DO WITH FRAME Main-Dlg:  

    FIND FIRST Product WHERE Product.TemplateCode = "AMI" NO-LOCK NO-ERROR.
    IF NOT AVAIL Product THEN RETURN "PRODUCT-ERROR".

    OPEN QUERY PROD-BRW
        FOR EACH PRODUCT WHERE Product.TemplateCode = "AMI"
                            OR Product.TemplateCode = "MFP"  NO-LOCK.
        ASSIGN PROD-BRW:TOOLTIP = "All Motor Products" .
        APPLY "VALUE-CHANGED" TO PROD-BRW.

    FIND LAST Sysenv  NO-LOCK NO-ERROR.
    IF NOT AVAIL Sysenv THEN RETURN "Error".
    ASSIGN LC_ControlCy = Sysenv.Budget_Cur
           LC_LocalCy   = "01" .

    ASSIGN Cb_Currency:LIST-ITEMS   = "Control Currency,Local Currency"
           Cb_Currency:SCREEN-VALUE = "Control Currency"
           LC_Cur                   = "CC" 
           dFrom:SCREEN-VALUE       = "01/" + STRING(MONTH(TODAY),"99") + "/" + STRING(YEAR(TODAY),"9999")
           dTo:SCREEN-VALUE         = STRING(TODAY)
           dFrom dTo     
          /* LC_Item   = LC_ItemXP*/
           LC_PIN    = "All"
          /* LC_Header = "Expert"*/
          /* LLChoice:SCREEN-VALUE = "1" */
           /*cName:SCREEN-VALUE    = "All Experts"*/
           LC_Note:SCREEN-VALUE  = "Group and Bancassurance Policies are not included in this report" 
          /* LLChoice cName*/ .  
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
DEF INPUT PARAM iIncrementValue AS INT   NO-UNDO.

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE TemplateValue Main-Dlg 
PROCEDURE TemplateValue :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

      DEF INPUT  PARAM PC_Prod  AS CHAR NO-UNDO.
      DEF INPUT  PARAM PC_Sec   AS CHAR NO-UNDO.
      DEF INPUT  PARAM PC_Val   AS CHAR NO-UNDO.
      DEF OUTPUT PARAM PC_Param AS CHAR NO-UNDO.

      DEF VAR Li_Count          AS INT  NO-UNDO.
      DEF VAR LC_ProdKey        AS CHAR NO-UNDO.
      DEF VAR LC_ProdStr        AS CHAR NO-UNDO.
      DEF VAR LC_Key            AS CHAR NO-UNDO.

      ASSIGN LC_ProdKey = "_$" + Product.TemplateCode
             LC_ProdStr = "_(" + LC_ProdKey + ")" + Product.Product + "-" + STRING(Product.Prod_Str,"9999").

      FIND Codes WHERE Codes.Tbl_Name = LC_ProdStr
                     AND Codes.CODE     = PC_Sec
                     AND Codes.CODE_Status NO-LOCK NO-ERROR.
      IF NOT AVAIL Codes THEN RETURN "CODES-ERROR".

      ASSIGN LC_Key   = "\" + PC_Val
             Li_Count = LOOKUP(LC_Key,Codes.Eng_Full)
             PC_Param = (IF Li_Count  = 0 THEN "" ELSE ENTRY(Li_Count  + 1,Codes.Eng_Full)).

      RETURN PC_PARAM.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Dlg 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:  
    IF dFrom = ? OR dTo = ? THEN DO:
        MESSAGE "Dates must be filled!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
    FIND FIRST T-Selected NO-LOCK NO-ERROR.
    IF NOT AVAIL T-Selected  THEN DO:
       MESSAGE "No Product was Selected!" SKIP
                "Please Select Product(s) and Retry" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
    END.
    IF NOT LL_Bodily AND NOT TypeChoice AND NOT LABSP THEN DO:
        MESSAGE "No criteria was selected!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.

    IF (dFrom > TODAY) OR (dFrom < (TODAY - 3600)) THEN DO:
        MESSAGE "Please enter a valid Starting Date" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO dFrom.
        RETURN "ERROR".
    END.

    IF (dTo > TODAY) OR (dTo < dFrom) THEN DO:
        MESSAGE "Please enter a valid End Date" VIEW-AS ALERT-BOX ERROR.
        APPLY "ENTRY" TO dTo.
        RETURN "ERROR".
    END.  
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

