&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: dev\Wassim\R-ClaimsExcl.w
  Description: 
       Author: Wassim EL-DEEK
 

------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "ClaimsRep.TXT"
&SCOPED-DEFINE REP_NAME2    "ClaimsCond.TXT"
&SCOPED-DEFINE REP_NAME3    "ClaimsTitl.TXT"
&SCOPED-DEFINE REP_DESC     "Claims Report"
&SCOPED-DEFINE REP_TABLE    DOCDET
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "Insur\Claims\reports\"
&SCOPED-DEFINE PROG_NAME    "R-ClaimsByHC"
&SCOPED-DEFINE REP_TEMP     "ClaimsRep.XLS"
&SCOPED-DEFINE REP_LIB      "Dev\Wassim\reports\reportsw.prl" 

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{incl\ExcelDef.i}
{incl\MakeRep.i}

/* Local Variable Definitions ---                                       */
DEF VAR LC_FromDate           AS CHAR NO-UNDO.
DEF VAR LC_ToDate             AS CHAR NO-UNDO.
DEF VAR LC_Options            AS INT  NO-UNDO.
DEF VAR LC_FOR                AS INT  NO-UNDO.
DEF VAR LC_PRD                AS INT  NO-UNDO.
DEF VAR RepTitle              AS CHAR NO-UNDO.
DEF VAR LC_CLASS              AS CHAR NO-UNDO.
DEF VAR LC_COVER              AS CHAR NO-UNDO.
DEF VAR LC_CNSS               AS CHAR NO-UNDO.
DEF VAR LC_GENDER             AS CHAR NO-UNDO.
DEF VAR LC_NETWORK            AS CHAR NO-UNDO.
DEF VAR LC_PROGRAM            AS CHAR NO-UNDO.
DEF VAR LC_RELATION           AS CHAR NO-UNDO.
DEF VAR ALL-FIELDS            AS CHAR NO-UNDO.
DEF VAR SOME-FLDS             AS CHAR NO-UNDO.
DEF VAR GRP-FLDS              AS CHAR NO-UNDO.
DEF VAR GROUPING              AS CHAR NO-UNDO.
DEF VAR SORTING               AS CHAR NO-UNDO.
DEF VAR AMT-FLDS              AS CHAR NO-UNDO.    
DEF VAR TheLim                AS INT  NO-UNDO INIT 90.    
DEF VAR CCURR                 AS CHAR NO-UNDO.  


DEF STREAM R-STREAM.

DEF TEMP-TABLE T-CLAIMS
    FIELD ClaimSerno    AS  INT
    FIELD HealthCare    AS  CHAR
    FIELD Doctor        AS  CHAR
    FIELD PolicyHolder  AS  CHAR
    FIELD InsName       AS  CHAR   
    FIELD ClaimedAmt    AS  DEC
    FIELD ClaimNo       AS  INT
    FIELD BATCH-NO      AS  CHAR
    FIELD ClaimStatus   AS  CHAR
    FIELD ClaimYear     AS  INT
    FIELD DateDeclared  AS  CHAR
    FIELD DateOccured   AS  CHAR
    FIELD Product       AS  CHAR
    FIELD Sub_Journal   AS  CHAR
    FIELD RecoverFrom   AS  CHAR
    FIELD Claimant      AS  CHAR
    FIELD SSShare       AS  DEC
    FIELD AmntNotCov    AS  DEC
    FIELD Deductible    AS  DEC
    FIELD Discount      AS  DEC
    FIELD RecovAmnt     AS  DEC
    FIELD InsClass      AS  CHAR
    FIELD InsCNSS       AS  CHAR
    FIELD InsCover      AS  CHAR
    FIELD InsNetwork    AS  CHAR
    FIELD AdmCause      AS  CHAR
    FIELD InsAge        AS  CHAR
    FIELD EXP-FLD       AS  CHAR EXTENT 30
    FIELD InvRef        AS  CHAR
    FIELD CLITEM        AS  CHAR
    FIELD DRELATION     AS  CHAR
    FIELD EvalAmt       AS  DEC
    FIELD CurrDesc      AS  CHAR
   INDEX ClaimSerno IS UNIQUE PRIMARY ClaimSerno ASCENDING.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Product rsFOR POL-HOLD rsAdmCause ~
FL-CLAIMANT LC_Item Admiss-Cause cmb-Class cmb-Coverage cmb-CNSS ~
cmb-Relation Prod-Batch rsDeclared beg_Date end_Date Age-1 Age-2 Days-From ~
Days-To Amt-From Amt-To rsDeclared-2 RSOptions rsDirAcc RS-Network ~
RS-Gender Btn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Product rsFOR POL-HOLD rsAdmCause ~
FL-CLAIMANT Recov-From LC_Item Admiss-Cause cmb-Class cmb-Coverage cmb-CNSS ~
cmb-Relation Prod-Batch rsDeclared beg_Date end_Date Age-1 Age-2 Days-From ~
Days-To Amt-From Amt-To rsDeclared-2 RSOptions rsDirAcc RS-Network ~
RS-Gender LC_Product LC_PAIDREC LC_Recov LC_ItemDesc LC_Disease LC-DESC 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15.6 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print..." 
     SIZE 15.4 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cmb-Class AS CHARACTER FORMAT "X(256)":U INITIAL "ALL" 
     LABEL "Class" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Delux","1st Class","2nd Class","3rd Class","ALL" 
     DROP-DOWN-LIST
     SIZE 24 BY 1 NO-UNDO.

DEFINE VARIABLE cmb-CNSS AS CHARACTER FORMAT "X(256)":U INITIAL "ALL" 
     LABEL "CNSS" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "With CNSS","Without CNSS","ALL" 
     DROP-DOWN-LIST
     SIZE 24.2 BY 1 NO-UNDO.

DEFINE VARIABLE cmb-Coverage AS CHARACTER FORMAT "X(256)":U INITIAL "In/Out" 
     LABEL "Coverage" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "In-Patient","Out-Patient","In/Out" 
     DROP-DOWN-LIST
     SIZE 24 BY 1 NO-UNDO.

DEFINE VARIABLE cmb-Relation AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     LABEL "Relation" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Self","Spouse","Child","Parent","Other","All" 
     DROP-DOWN-LIST
     SIZE 24.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Admiss-Cause AS CHARACTER FORMAT "X(18)":U 
     LABEL "Reason" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05 NO-UNDO.

DEFINE VARIABLE Age-1 AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1.05 NO-UNDO.

DEFINE VARIABLE Age-2 AS INTEGER FORMAT ">>9":U INITIAL 100 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1.05 NO-UNDO.

DEFINE VARIABLE Amt-From AS INTEGER FORMAT ">,>>>,>>>,>>9":U INITIAL 0 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 17.6 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Amt-To AS INTEGER FORMAT ">,>>>,>>>,>>9":U INITIAL 0 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 18 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE beg_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 23.2 BY 1.05 NO-UNDO.

DEFINE VARIABLE Days-From AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Days-To AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE end_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 23.4 BY 1.05 NO-UNDO.

DEFINE VARIABLE FL-CLAIMANT AS INTEGER FORMAT "->>>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.6 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC-DESC AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 103.6 BY 1.05 TOOLTIP "Medical Act"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Disease AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 64.4 BY 1.05 TOOLTIP "Medical Act"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Item AS CHARACTER FORMAT "X(30)":U 
     LABEL "Claim Item" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.6 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ItemDesc AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 64.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PAIDREC AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_POLHOLD AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U INITIAL "All Medical Products" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Recov AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 65 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE POL-HOLD AS INTEGER FORMAT "->>>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.2 BY 1.05 NO-UNDO.

DEFINE VARIABLE Prod-Batch AS CHARACTER FORMAT "X(18)":U 
     LABEL "Invoice Ref" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 30.2 BY 1.05 NO-UNDO.

DEFINE VARIABLE Product AS CHARACTER FORMAT "X(8)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 15 BY 1.05
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Recov-From AS CHARACTER FORMAT "X(18)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.6 BY 1.05 NO-UNDO.

DEFINE VARIABLE RS-Gender AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Male", 1,
"Female", 2,
"ALL", 3
     SIZE 12.4 BY 2.86
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RS-Network AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Open", 1,
"Closed", 2,
"ALL", 3
     SIZE 12.4 BY 2.62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsAdmCause AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Paid To", 1,
"Recov. From", 2
     SIZE 17 BY 2.19
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsDeclared AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Declared", 1,
"Occured", 2,
"Paid", 3
     SIZE 14.8 BY 2.38
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsDeclared-2 AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Local Currency", 1,
"Control Currency", 2
     SIZE 20.4 BY 2.19
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsDirAcc AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Direct", 0,
"Accepted", 1,
"ALL", 2
     SIZE 14.4 BY 2.86
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE rsFOR AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "H/C", 1,
"Doctor", 2,
"Control. Phys.", 5,
"Policy Holder", 3,
"Insured", 4
     SIZE 17.4 BY 3.62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RSOptions AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Pending", 1,
"Settled", 2,
"Closed", 3,
"ALL", 4
     SIZE 14.2 BY 3.33
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 3.67.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.4 BY 4.1.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.4 BY 3.38.

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.4 BY 3.33.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.4 BY 3.33.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.8 BY 3.33.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 52.8 BY 3.52.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.6 BY 6.86.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.4 BY 6.19.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 4.43.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.2 BY 6.24.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.6 BY 3.52.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.8 BY 1.76.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.4 BY 3.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Product AT ROW 1.76 COL 19.8 COLON-ALIGNED
     rsFOR AT ROW 3.95 COL 3.6 NO-LABEL
     POL-HOLD AT ROW 3.91 COL 19.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     rsAdmCause AT ROW 7.95 COL 3.4 NO-LABEL
     FL-CLAIMANT AT ROW 7.67 COL 19.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Recov-From AT ROW 9.05 COL 19.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Item AT ROW 11.24 COL 19.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Admiss-Cause AT ROW 12.67 COL 19.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cmb-Class AT ROW 14.95 COL 19.2 COLON-ALIGNED
     cmb-Coverage AT ROW 16.38 COL 19.4 COLON-ALIGNED
     cmb-CNSS AT ROW 17.76 COL 19.2 COLON-ALIGNED
     cmb-Relation AT ROW 19.19 COL 19.2 COLON-ALIGNED
     Prod-Batch AT ROW 15.14 COL 70.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     rsDeclared AT ROW 17.43 COL 54.8 NO-LABEL
     beg_Date AT ROW 17.48 COL 76.8 COLON-ALIGNED AUTO-RETURN 
     end_Date AT ROW 18.91 COL 76.8 COLON-ALIGNED AUTO-RETURN 
     Age-1 AT ROW 21.91 COL 9.8 COLON-ALIGNED
     Age-2 AT ROW 23.33 COL 9.8 COLON-ALIGNED
     Days-From AT ROW 22 COL 26.8 COLON-ALIGNED
     Days-To AT ROW 23.33 COL 26.8 COLON-ALIGNED
     Amt-From AT ROW 21.95 COL 51.6 COLON-ALIGNED
     Amt-To AT ROW 23.29 COL 51.4 COLON-ALIGNED
     rsDeclared-2 AT ROW 22.19 COL 75.6 NO-LABEL
     RSOptions AT ROW 1.95 COL 110.4 NO-LABEL
     rsDirAcc AT ROW 7.29 COL 110.2 NO-LABEL
     RS-Network AT ROW 12.1 COL 110.6 NO-LABEL
     RS-Gender AT ROW 16.52 COL 110.8 NO-LABEL
     LC_Product AT ROW 1.76 COL 38.6 NO-LABEL
     LC_POLHOLD AT ROW 3.91 COL 38.8 NO-LABEL
     LC_PAIDREC AT ROW 7.67 COL 38.8 NO-LABEL
     LC_Recov AT ROW 9.05 COL 38.8 NO-LABEL
     LC_ItemDesc AT ROW 11.24 COL 38.6 NO-LABEL
     LC_Disease AT ROW 12.76 COL 36.4 COLON-ALIGNED NO-LABEL
     Btn_Print AT ROW 21.14 COL 110.4 HELP
          "Generate Report"
     Btn_Cancel AT ROW 22.57 COL 110.4
     LC-DESC AT ROW 24.91 COL 3 NO-LABEL
     RECT-10 AT ROW 11.57 COL 108.8
     RECT-11 AT ROW 15.91 COL 109
     RECT-12 AT ROW 21.24 COL 2.6
     RECT-14 AT ROW 21.24 COL 21.6
     RECT-15 AT ROW 21.24 COL 38
     RECT-16 AT ROW 21.24 COL 74.4
     RECT-17 AT ROW 16.81 COL 51.8
     RECT-2 AT ROW 3.52 COL 2
     RECT-3 AT ROW 14.52 COL 49.8
     RECT-5 AT ROW 1.38 COL 108.2
     RECT-6 AT ROW 14.48 COL 2.4
     RECT-7 AT ROW 10.71 COL 2.2
     RECT-8 AT ROW 1.33 COL 1.8
     RECT-9 AT ROW 6.76 COL 108.6
     "Age :" VIEW-AS TEXT
          SIZE 7.6 BY .86 AT ROW 20.81 COL 4
          FONT 8
     "# Days" VIEW-AS TEXT
          SIZE 6.6 BY .86 AT ROW 20.81 COL 23.4
          FONT 8
     "Evaluation amount" VIEW-AS TEXT
          SIZE 20.6 BY .86 AT ROW 20.81 COL 39.8
          FONT 8
     "Date :" VIEW-AS TEXT
          SIZE 7.8 BY .86 AT ROW 16.33 COL 53.6
          FONT 8
     "Amounts Converted in" VIEW-AS TEXT
          SIZE 26.8 BY .86 AT ROW 20.86 COL 76.2
          FONT 8
     "Status :" VIEW-AS TEXT
          SIZE 9.6 BY .91 AT ROW 1 COL 109.6
          FONT 8
     "Business :" VIEW-AS TEXT
          SIZE 12.6 BY .67 AT ROW 6.38 COL 109.8
          FONT 8
     "Network :" VIEW-AS TEXT
          SIZE 12.6 BY .91 AT ROW 11.14 COL 110.4
          FONT 8
     "Gender :" VIEW-AS TEXT
          SIZE 10.8 BY .81 AT ROW 15.48 COL 110.4
          FONT 8
     SPACE(6.19) SKIP(9.84)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Medical Claims Reports"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

ASSIGN 
       Admiss-Cause:HIDDEN IN FRAME Main-Dlg           = TRUE.

ASSIGN 
       FL-CLAIMANT:AUTO-RESIZE IN FRAME Main-Dlg      = TRUE.

/* SETTINGS FOR FILL-IN LC-DESC IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Disease IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       LC_Item:AUTO-RESIZE IN FRAME Main-Dlg      = TRUE.

/* SETTINGS FOR FILL-IN LC_ItemDesc IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PAIDREC IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_POLHOLD IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Recov IN FRAME Main-Dlg
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       POL-HOLD:AUTO-RESIZE IN FRAME Main-Dlg      = TRUE.

/* SETTINGS FOR FILL-IN Recov-From IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       Recov-From:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-10 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-14 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-15 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Medical Claims Reports */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON ENTRY OF FRAME Main-Dlg /* Medical Claims Reports */
DO:
   DISPLAY LC_POLHOLD WITH FRAME MAIN-DLG.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Medical Claims Reports */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Medical Claims Reports */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Admiss-Cause
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Admiss-Cause Main-Dlg
ON LEAVE OF Admiss-Cause IN FRAME Main-Dlg /* Reason */
DO:
  DEF VAR CYEAR  AS  INT  NO-UNDO.
  
  ASSIGN {&self-name}
         CYEAR = INTEGER(SUBSTRING(PROD-BATCH,1,4)) NO-ERROR.
  
  IF ERROR-STATUS:ERROR THEN DO:
    MESSAGE "Invalid character in Batch No." VIEW-AS ALERT-BOX ERROR.
    ASSIGN PROD-BATCH = ""
           PROD-BATCH:SCREEN-VALUE = "".
    RETURN NO-APPLY.
  END.
  
  IF CYEAR > YEAR(TODAY) THEN DO:
      MESSAGE "Year should be less than : " + STRING(YEAR(TODAY)) VIEW-AS ALERT-BOX ERROR.
      ASSIGN PROD-BATCH = ""
             PROD-BATCH:SCREEN-VALUE = "".
      RETURN NO-APPLY.
  END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Age-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Age-1 Main-Dlg
ON LEAVE OF Age-1 IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&Self-Name}.
  IF {&Self-Name} > 100 THEN DO:
      MESSAGE "Starting age cannot be greater than 100 !" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Age-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Age-2 Main-Dlg
ON LEAVE OF Age-2 IN FRAME Main-Dlg /* To */
DO:
  ASSIGN Age-1
        {&Self-Name}.
  IF {&Self-Name} > 100 THEN DO:
      MESSAGE "Ending age cannot be greater than 100 !" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  IF {&Self-Name} < Age-1 THEN DO:
      MESSAGE "Ending age cannot be less than starting Age !" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Amt-From
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Amt-From Main-Dlg
ON LEAVE OF Amt-From IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&Self-Name}.
  IF {&Self-Name} > 100 THEN DO:
      MESSAGE "Starting age cannot be greater than 100 !" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  IF {&Self-Name} < 0 THEN DO:
      MESSAGE "Starting age cannot be less than 0 !" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME beg_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Main-Dlg
ON LEAVE OF beg_Date IN FRAME Main-Dlg /* From */
DO:
  assign {&self-name}.
  if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Main-Dlg
ON RETURN OF beg_Date IN FRAME Main-Dlg /* From */
DO:
 assign {&self-name}.
  if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print... */
DO:
   FOR EACH T-CLAIMS:
        DELETE T-CLAIMS.
   END. 
   
   RUN Select_Fields.
   IF SOME-FLDS = "" THEN
        RETURN NO-APPLY.
   ELSE DO:
       RUN ValidateForm.
       IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
       RUN Generate.
       ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
              Btn_Cancel:LABEL = "Close"
              Btn_Print:LABEL  = "Reprint...".
       APPLY "ENTRY" TO BTN_CANCEL.
       RUN SysLog IN DQ-LIB1 (LC_Work).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cmb-Relation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cmb-Relation Main-Dlg
ON VALUE-CHANGED OF cmb-Relation IN FRAME Main-Dlg /* Relation */
DO:
    ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Days-From
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Days-From Main-Dlg
ON LEAVE OF Days-From IN FRAME Main-Dlg /* From */
DO:
  ASSIGN {&Self-Name}.
  IF {&Self-Name} > 100 THEN DO:
      MESSAGE "Number of days cannot be greater than 365 !" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  IF {&Self-Name} < 0 THEN DO:
      MESSAGE "Number of days cannot be less than 0 !" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME end_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL end_Date Main-Dlg
ON LEAVE OF end_Date IN FRAME Main-Dlg /* To */
DO:
  assign {&self-name}.

  if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL end_Date Main-Dlg
ON RETURN OF end_Date IN FRAME Main-Dlg /* To */
DO:
   assign {&self-name}.

  if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FL-CLAIMANT
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-CLAIMANT Main-Dlg
ON HELP OF FL-CLAIMANT IN FRAME Main-Dlg
DO:
  ASSIGN LC_Work = "".        
 
  RUN help\Insureds.w (no, "", INPUT-OUTPUT LC_Work).  
 
  
  IF LC_Work <> "" THEN DO:
      ASSIGN FL-CLAIMANT:SCREEN-VALUE = ENTRY(1, LC_Work).
  END.
  APPLY "ENTRY" TO SELF.
 
 
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FL-CLAIMANT Main-Dlg
ON LEAVE OF FL-CLAIMANT IN FRAME Main-Dlg
DO:
  ASSIGN FL-CLAIMANT.
  IF FL-CLAIMANT = 0 THEN DO:
     RETURN.
  END.
  FIND PERSONS WHERE PERSONS.PIN = FL-CLAIMANT NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN DO:
     MESSAGE "Invalid Insured/Policy Holder PIN" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
  IF PERSONS.Status_Code <> "0" THEN DO:
       MESSAGE "Insured Status Must Be NORMAL."
             VIEW-AS ALERT-BOX ERROR.
       RETURN NO-APPLY.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC-DESC
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC-DESC Main-Dlg
ON LEAVE OF LC-DESC IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Disease
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Disease Main-Dlg
ON LEAVE OF LC_Disease IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Item Main-Dlg
ON HELP OF LC_Item IN FRAME Main-Dlg /* Claim Item */
DO:
    ASSIGN {&Self-Name}.
    RUN help\Codes.w ("_MED-CLAIM", no, INPUT-OUTPUT LC_Item).
    lc_ItemDesc = ENTRY(2,LC_Item).
    LC_Item = ENTRY(2,LC_ITEM).
    DO WITH FRAME MAIN-DLG:
       DISPLAY LC_ItemDesc LC_Item.
    END.   
    APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Item Main-Dlg
ON LEAVE OF LC_Item IN FRAME Main-Dlg /* Claim Item */
DO:
  /*&SCOPED-DEFINE TABLE-NAME        "_MED-CLAIM"
  &SCOPED-DEFINE DESC-FIELD        LC_ItemDesc
  &SCOPED-DEFINE DISPLAY-MSG        yes
  ASSIGN {&self-name}.
  IF {&SELF-NAME}:SCREEN-VALUE  = "" THEN DO:
     {&DESC-FIELD}:SCREEN-VALUE = "All".
  END.
  ELSE DO:
     {incl\CodeLeav.i}
  END.
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POL-HOLD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-HOLD Main-Dlg
ON HELP OF POL-HOLD IN FRAME Main-Dlg
DO:
  ASSIGN rsFOR
         LC_Work = "".        
  CASE rsFOR:
    WHEN 1 THEN DO:
       RUN help\Persons.w (no, "H", INPUT-OUTPUT LC_Work).
    END.
    WHEN 2 OR WHEN 5 THEN DO:
       RUN help\Persons.w (no, "P,D", INPUT-OUTPUT LC_Work).
    END.
    WHEN 3 OR WHEN 4 THEN DO:
       RUN help\Insureds.w (no, "", INPUT-OUTPUT LC_Work).  
    END.
  END CASE.
  
  IF LC_Work <> "" THEN DO:
      ASSIGN POL-HOLD:SCREEN-VALUE = ENTRY(1, LC_Work)
               LC_POLHOLD = ENTRY(2, LC_Work)
               LC_POLHOLD:SCREEN-VALUE = LC_POLHOLD.
  END.
  APPLY "ENTRY" TO SELF.
 
    
  
  
  
  
  
  
  
  
  
  /*&SCOPED-DEFINE DESC-FIELD        LC_POLHOLD
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  IF integer(rsfor:screen-value) = 1 then RUN help\Product.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 2 then RUN help\Br_code.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 3 then RUN help\Accdest.w(True, INPUT-OUTPUT LC_RETURN).
  IF integer(rsfor:screen-value) = 5 then RUN help\doctors.w(True, INPUT-OUTPUT LC_RETURN).
    
  IF  "{&DESC-FIELD}" <> "" and LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              {&Desc-Field}:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
        RUN ENableRsProduct.
  END.
  APPLY "ENTRY" TO SELF.
 &UNDEFINE DESC-FIELD*/
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POL-HOLD Main-Dlg
ON LEAVE OF POL-HOLD IN FRAME Main-Dlg
DO:
  CASE rsFOR:
    WHEN 1 THEN DO:
       ASSIGN POL-HOLD.
       IF POL-HOLD = 0 THEN DO:
          ASSIGN LC_POLHOLD = "All"
                 LC_POLHOLD:SCREEN-VALUE = LC_POLHOLD.
          RETURN.
       END.
       FIND PERSONS WHERE PERSONS.PIN = POL-HOLD NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          MESSAGE "Invalid Health Care Provider PIN" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "HELP" TO SELF.
          RETURN NO-APPLY.
       END.
       ASSIGN LC_POLHOLD = {incl\FullName.i}
              LC_POLHOLD:SCREEN-VALUE = LC_POLHOLD.
       IF PERSONS.Status_Code <> "0" THEN DO:
          MESSAGE "Health Care Provider Status Must Be NORMAL."
             VIEW-AS ALERT-BOX ERROR.
          RETURN NO-APPLY.
       END.
      /* IF NOT (SUBSTR(PERSONS.BA_Code,1,3) = "621" OR
               SUBSTR(PERSONS.BA_Code,1,3) = "622") THEN DO:
          MESSAGE LC_POLHOLD "is NOT a Health Care Provider!"
             VIEW-AS ALERT-BOX ERROR.
          RETURN NO-APPLY.
       END.*/
       
    END.
    WHEN 2 THEN DO:
       ASSIGN POL-HOLD.
       IF POL-HOLD = 0 THEN DO:
          ASSIGN LC_POLHOLD = "All"
                 LC_POLHOLD:SCREEN-VALUE = LC_POLHOLD.
          RETURN.
       END.
       FIND PERSONS WHERE PERSONS.PIN = POL-HOLD NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          MESSAGE "Invalid Doctor PIN" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "HELP" TO SELF.
          RETURN NO-APPLY.
       END.
       ASSIGN LC_POLHOLD = {incl\FullName.i}
              LC_POLHOLD:SCREEN-VALUE = LC_POLHOLD.
       IF PERSONS.Status_Code <> "0" THEN DO:
          MESSAGE "Doctor Status Must Be NORMAL."
             VIEW-AS ALERT-BOX ERROR.
          RETURN NO-APPLY.
       END.
       IF INDEX(PERSONS.Word_index, "#D") = 0 THEN DO:
          MESSAGE LC_POLHOLD "is NOT a Doctor!"
             VIEW-AS ALERT-BOX ERROR.
          RETURN NO-APPLY.
       END.

    END.
    WHEN 3 OR WHEN 4 THEN DO:
       ASSIGN POL-HOLD.
       IF POL-HOLD = 0 THEN DO:
          ASSIGN LC_POLHOLD = "All"
                 LC_POLHOLD:SCREEN-VALUE = LC_POLHOLD.
          RETURN.
       END.
       FIND PERSONS WHERE PERSONS.PIN = POL-HOLD NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN DO:
          MESSAGE "Invalid Insured/Policy Holder PIN" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          APPLY "HELP" TO SELF.
          RETURN NO-APPLY.
       END.
       ASSIGN LC_POLHOLD = {incl\FullName.i}
              LC_POLHOLD:SCREEN-VALUE = LC_POLHOLD.
       IF PERSONS.Status_Code <> "0" THEN DO:
          MESSAGE "Insured Status Must Be NORMAL."
             VIEW-AS ALERT-BOX ERROR.
          RETURN NO-APPLY.
       END.
    END.
END CASE.

  
  
  
  /* assign {&self-name}.
   if trim(Product) <> "" then do:
      if integer(rsfor:screen-value) = 1 then run lib\getprod.p(Product,false,output lc_work).
      else if integer(rsfor:screen-value) = 2 then run lib\getbrnch.p(Product,false,output lc_work).
           else if integer(rsfor:screen-value) = 3 then run lib\GetAdest.p (Product,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else do: 
         assign LC_POLHOLD:screen-value = lc_work.
         /*run EnableRSProduct.*/
      end.   
   end.
   else do: 
      Assign LC_POLHOLD:screen-value = "All".
      /*run EnableRSProduct.*/  
   end.
  */
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON ANY-KEY OF Product IN FRAME Main-Dlg /* Product */
DO:
  assign {&self-name}.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON HELP OF Product IN FRAME Main-Dlg /* Product */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_POLHOLD
  DEF VAR LC_RETURN AS CHAR       NO-UNDO.
  ASSIGN LC_RETURN = SELF:SCREEN-VALUE.
  RUN dev\wassim\Product.w(True, INPUT-OUTPUT LC_RETURN).
 
     
  IF LC_RETURN <> "" THEN DO:
    IF NUM-ENTRIES(LC_RETURN) > 1 THEN
        ASSIGN SELF:SCREEN-VALUE = ENTRY(1, LC_RETURN)
              LC_Product:SCREEN-VALUE = ENTRY(2, LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.
       
  END.
  APPLY "ENTRY" TO SELF.
  &UNDEFINE DESC-FIELD
 END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Product Main-Dlg
ON LEAVE OF Product IN FRAME Main-Dlg /* Product */
DO:
   assign {&self-name}.
   if trim(Product) <> "" then do:
      if integer(rsfor:screen-value) = 1 then run lib\getprod.p(Product,false,output lc_work).
      else if integer(rsfor:screen-value) = 2 then run lib\getbrnch.p(Product,false,output lc_work).
      if error-status:error then do:
         apply "help" to self.
         return no-apply.                  
      end.   
      else do: 
         assign LC_Product:screen-value = lc_work.
        
      end.   
   end.
   else do: 
      Assign LC_Product:screen-value = "All".
   end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Recov-From
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Recov-From Main-Dlg
ON LEAVE OF Recov-From IN FRAME Main-Dlg
DO:
  DEF VAR CYEAR  AS  INT  NO-UNDO.
  
  ASSIGN {&self-name}
         CYEAR = INTEGER(SUBSTRING(PROD-BATCH,1,4)) NO-ERROR.
  
  IF ERROR-STATUS:ERROR THEN DO:
    MESSAGE "Invalid character in Batch No." VIEW-AS ALERT-BOX ERROR.
    ASSIGN PROD-BATCH = ""
           PROD-BATCH:SCREEN-VALUE = "".
    RETURN NO-APPLY.
  END.
  
  IF CYEAR > YEAR(TODAY) THEN DO:
      MESSAGE "Year should be less than : " + STRING(YEAR(TODAY)) VIEW-AS ALERT-BOX ERROR.
      ASSIGN PROD-BATCH = ""
             PROD-BATCH:SCREEN-VALUE = "".
      RETURN NO-APPLY.
  END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsAdmCause
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsAdmCause Main-Dlg
ON VALUE-CHANGED OF rsAdmCause IN FRAME Main-Dlg
DO:
  ASSIGN {&Self-Name}.
  IF {&Self-Name} = 1 THEN DO:
      ASSIGN Recov-From:SENSITIVE = FALSE
             FL-CLAIMANT:SENSITIVE = TRUE.
      APPLY "ENTRY" TO FL-CLAIMANT.
  END.
  ELSE DO:
      ASSIGN Recov-From:SENSITIVE = TRUE
             FL-CLAIMANT:SENSITIVE = FALSE.
      APPLY "ENTRY" TO Recov-From.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsDeclared-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsDeclared-2 Main-Dlg
ON VALUE-CHANGED OF rsDeclared-2 IN FRAME Main-Dlg
DO:
    ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rsFOR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rsFOR Main-Dlg
ON VALUE-CHANGED OF rsFOR IN FRAME Main-Dlg
DO:
     assign {&self-name}.
     assign LC_POLHOLD                  = "All"
            POL-HOLD                     = 0
            LC_POLHOLD:screen-value     = "All"
            POL-HOLD:screen-value        = "".
                
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RSOptions
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RSOptions Main-Dlg
ON VALUE-CHANGED OF RSOptions IN FRAME Main-Dlg
DO:
  assign {&self-name}
          LC_Options = RSOptions.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   ASSIGN end_Date = today
          Beg_Date = today - 31.
    
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CONO NO-LOCK NO-ERROR.
   IF AVAILABLE SYSENV THEN
        ASSIGN CCURR = SYSENV.BUDGET_CUR.
   
 
   {incl\ExclProc.i}
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_TempTbl Main-Dlg 
PROCEDURE Create_TempTbl :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------------------------*/
DEF VAR     TC-RELATION     AS  CHAR    NO-UNDO.
DEF VAR     TC-RATE         AS  DEC     NO-UNDO.
DEF VAR     CurrRate        AS  DEC     NO-UNDO.
DEF VAR     CCRate        AS  DEC     NO-UNDO.

FIND FIRST T-CLAIMS WHERE T-CLAIMS.ClaimSerno = CLAIMS.ClaimSerno NO-LOCK NO-ERROR.

IF NOT AVAILABLE T-CLAIMS THEN DO:
  IF ((INTEGER(ENTRY(2,ENTRY(11,CLAIMS.MEDINDEX," "),"$")) >= Age-1 AND
                      INTEGER(ENTRY(2,ENTRY(11,CLAIMS.MEDINDEX," "),"$")) <= Age-2) OR Age-2 = 0)
      AND ((INTEGER(ENTRY(2,ENTRY(6,CLAIMS.MEDINDEX," "),"$")) >= Days-From AND
                      INTEGER(ENTRY(2,ENTRY(6,CLAIMS.MEDINDEX," "),"$")) <= Days-To) OR Days-To = 0)
      AND (ENTRY(2,ENTRY(3,CLAIMS.MEDINDEX," "),"$") = Admiss-Cause OR Admiss-Cause = "")
      And ((rsAdmCause = 1 AND (CLAIMDET.PIN = FL-CLAIMANT OR FL-CLAIMANT = 0))
            OR (rsAdmCause = 2 AND (CLAIMS.RecoverFrom = Recov-From OR Recov-From = "")))
      AND (ENTRY(2,ENTRY(12,CLAIMS.MEDINDEX," "),"$") = LC_CLASS OR LC_CLASS = "A") 
      AND (ENTRY(2,ENTRY(8,CLAIMS.MEDINDEX," "),"$") = LC_COVER OR LC_COVER = "0") 
      AND (ENTRY(2,ENTRY(13,CLAIMS.MEDINDEX," "),"$") = LC_CNSS OR LC_CNSS = "0") 
      AND (ENTRY(2,ENTRY(7,CLAIMS.MEDINDEX," "),"$") = LC_NETWORK OR LC_NETWORK = "0")
      AND (ENTRY(2,ENTRY(9,CLAIMS.MEDINDEX," "),"$") = PROD-BATCH OR PROD-BATCH = "")
      AND (PERSONS.GENDER = LC_Gender OR LC_GENDER = "0")
      AND (CODES.Eng_Full = LC_ITEM OR LC_ITEM = "")
      AND (MSMADEP.DEPRELATION = LC_Relation OR LC_Relation = "All") THEN DO:
    
    ASSIGN LC_Program = GetProgram("LIB\GETCYRAT.P", GL_Develop).
     
    RUN VALUE (LC_PROGRAM) (CLAIMDET.RecDate, CURRENCY.CUR_CODE, OUTPUT CurrRate).
    RUN VALUE (LC_PROGRAM) (CLAIMDET.RecDate, CCurr, OUTPUT CCRate).
    
    
      IF rsDeclared-2 = 1 THEN
          ASSIGN TC-RATE = CurrRate.
      ELSE 
          ASSIGN TC-RATE = CurrRate / CCRate.  

    CREATE T-CLAIMS.
        ASSIGN  T-CLAIMS.ClaimSerno   = CLAIMS.ClaimSerNo
                T-CLAIMS.ClaimedAmt   = CLAIMS.ClaimedAmt * TC-RATE
                T-CLAIMS.ClaimNo      = CLAIMS.ClaimNo
                T-CLAIMS.ClaimStatus  = CLAIMS.ClaimStatus
                T-CLAIMS.ClaimYear    = CLAIMS.ClaimYear
                T-CLAIMS.DateDeclared = STRING(CLAIMS.DateDeclared,"99-99-99")
                T-CLAIMS.DateOccured  = STRING(CLAIMS.DateOccured)
                T-CLAIMS.Product      = CLAIMS.Product
                T-CLAIMS.Sub_Journal  = CLAIMS.Sub_Journal
                T-CLAIMS.RecoverFrom  = CLAIMS.RecoverFrom
                T-CLAIMS.SSShare      = CLAIMRI.FeesPaid * TC-RATE
                T-CLAIMS.AmntNotCov   = CLAIMRI.SumInsured * TC-RATE
                T-CLAIMS.Deductible   = CLAIMRI.Deductible * TC-RATE
                T-CLAIMS.Discount     = CLAIMRI.WxoLRecovery * TC-RATE
                T-CLAIMS.RecovAmnt    = CLAIMRI.CashLossAmt * TC-RATE
                T-CLAIMS.InsClass     = ENTRY(2,ENTRY(12,CLAIMS.MEDINDEX," "),"$")  
                T-CLAIMS.InsCNSS      = ENTRY(2,ENTRY(13,CLAIMS.MEDINDEX," "),"$")
                T-CLAIMS.InsCover     = IF ENTRY(2,ENTRY(8,CLAIMS.MEDINDEX," "),"$") = "1I" THEN "In-Patient"
                                        ELSE "Out-Patient"
                T-CLAIMS.InsNetwork   = ENTRY(2,ENTRY(7,CLAIMS.MEDINDEX," "),"$")
                T-CLAIMS.AdmCause     = ENTRY(2,ENTRY(3,CLAIMS.MEDINDEX," "),"$") 
                T-CLAIMS.InsAge       = ENTRY(2,ENTRY(11,CLAIMS.MEDINDEX," "),"$")
                T-CLAIMS.InvRef       = ENTRY(2,ENTRY(9,CLAIMS.MEDINDEX," "),"$")
                T-CLAIMS.CLITEM       = CODES.ENG_FULL
                T-CLAIMS.EvalAmt      = IF rsDeclared-2 = 1 THEN CLAIMS.FeesEval[2]
                                        ELSE CLAIMS.FeesEval[3]
                T-CLAIMS.DRELATION    = IF MSMADEP.DEPRELATION = "0" THEN "Self"
                                        ELSE IF MSMADEP.DEPRELATION = "1" THEN "Spouse"
                                        ELSE IF MSMADEP.DEPRELATION = "2" THEN "Child"
                                        ELSE IF MSMADEP.DEPRELATION = "3" THEN "Parent"
                                        ELSE "Other"
                T-CLAIMS.CurrDesc     = IF rsDeclared-2 = 1 THEN "LBP"
                                        ELSE "USD".
                                                        
    IF rsAdmCause = 2 AND FL-CLAIMANT <> 0 THEN DO:
        FIND FIRST PERSONS WHERE PERSONS.PIN = FL-CLAIMANT NO-LOCK NO-ERROR.
        IF AVAILABLE PERSONS THEN
            ASSIGN T-CLAIMS.CLAIMANT = PERSONS.Per_Title + " " + PERSONS.FirstName + " " +
                                             PERSONS.Father + " " + PERSONS.Family.    
    END.
            
    FIND FIRST POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK NO-ERROR.
    IF AVAILABLE POLCOM THEN DO:
        FIND FIRST PERSONS WHERE PERSONS.PIN = POLCOM.INSPIN NO-LOCK NO-ERROR.
        IF AVAILABLE PERSONS THEN
            ASSIGN  T-CLAIMS.BATCH-NO     = PRODUCT.PRODUCT + "/" + STRING(POLCOM.POLICY_NO)
                    T-CLAIMS.PolicyHolder = PERSONS.Per_Title + " " + PERSONS.FirstName + " " +
                                           PERSONS.Father + " " + PERSONS.Family.
    END.            
    FIND FIRST PERSONS WHERE PERSONS.PIN = CLAIMS.PIN  NO-LOCK NO-ERROR.
    IF AVAILABLE PERSONS THEN
        ASSIGN T-CLAIMS.InsName = PERSONS.Per_Title + " " + PERSONS.FirstName + " " +
                                         PERSONS.Father + " " + PERSONS.Family.
                                               
    FIND FIRST PERSONS WHERE PERSONS.PIN = INTEGER(ENTRY(2,ENTRY(1,CLAIMS.MedIndex," "),"$")) NO-LOCK NO-ERROR.
        IF AVAILABLE PERSONS THEN
            ASSIGN T-CLAIMS.HealthCare = PERSONS.Per_Title + " " + PERSONS.FirstName + " " +
                                         PERSONS.Father + " " + PERSONS.Family.
                        
    FIND FIRST PERSONS WHERE PERSONS.PIN = INTEGER(ENTRY(2,ENTRY(19,CLAIMS.MedIndex," "),"$")) NO-LOCK NO-ERROR.
        IF AVAILABLE PERSONS THEN
            ASSIGN T-CLAIMS.Doctor = PERSONS.Per_Title + " " + PERSONS.FirstName + " " +
                                     PERSONS.Father + " " + PERSONS.Family.

                                             
  END.
                                         
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY Product rsFOR POL-HOLD rsAdmCause FL-CLAIMANT Recov-From LC_Item 
          Admiss-Cause cmb-Class cmb-Coverage cmb-CNSS cmb-Relation Prod-Batch 
          rsDeclared beg_Date end_Date Age-1 Age-2 Days-From Days-To Amt-From 
          Amt-To rsDeclared-2 RSOptions rsDirAcc RS-Network RS-Gender LC_Product 
          LC_PAIDREC LC_Recov LC_ItemDesc LC_Disease LC-DESC 
      WITH FRAME Main-Dlg.
  ENABLE Product rsFOR POL-HOLD rsAdmCause FL-CLAIMANT LC_Item Admiss-Cause 
         cmb-Class cmb-Coverage cmb-CNSS cmb-Relation Prod-Batch rsDeclared 
         beg_Date end_Date Age-1 Age-2 Days-From Days-To Amt-From Amt-To 
         rsDeclared-2 RSOptions rsDirAcc RS-Network RS-Gender Btn_Print 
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
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR REC_NBR         AS INT  NO-UNDO.
DEF VAR INS_TYPE        AS CHAR NO-UNDO.
DEF VAR NewBegDate      AS CHAR NO-UNDO.
DEF VAR NewEndDate      AS CHAR NO-UNDO.
DEF VAR sPRODUCT        AS CHAR NO-UNDO.
DEF VAR ByWhat          AS CHAR NO-UNDO.
DEF VAR LI_NBR          AS INT   NO-UNDO.

ASSIGN REC_NBR = 0
       INS_TYPE = ""
       RepTitle = "Claims Medical Report".

DEF BUFFER TT-CLAIMS FOR T-CLAIMS.

DO WITH FRAME MAIN-DLG:
  /* Set the report parameters: */
   
    FOR EACH T-CLAIMS:
        FIND TT-CLAIMS WHERE ROWID(TT-CLAIMS) = ROWID(T-CLAIMS) 
             NO-WAIT NO-ERROR.
        IF AVAILABLE TT-CLAIMS THEN DELETE TT-CLAIMS.
    END.
    
    RUN Process_Conditions.

    RUN Make_ExpFld(INPUT SOME-FLDS).
    
    /** Export Conditions    **********************/
    
    OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + {&Rep_Name3}).
    
        EXPORT STREAM R-STREAM DELIMITER ","
                GC_CoName
                RepTITLE
                GC_UserID
                "D" + STRING(TODAY,"99/99/9999")
                "T" + STRING(Time, "HH:MM") .
        
    OUTPUT STREAM R-STREAM CLOSE.
 
    ASSIGN cSheetsList = GC_Dir + {&Rep_Name3}
           cDestSheetCol = ""
           cXLSNRec      = "1".
 
    /** Export Data          *********************/
    
    OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + {&Rep_Name2}).
        EXPORT STREAM R-STREAM DELIMITER "," SOME-FLDS.
        EXPORT STREAM R-STREAM DELIMITER "," SORTING GROUPING.
        EXPORT STREAM R-STREAM DELIMITER "," ENTRY(1,AMT-FLDS).
        EXPORT STREAM R-STREAM DELIMITER "," AMT-FLDS.
                      
    OUTPUT STREAM R-STREAM CLOSE.

     
    ASSIGN LI_Nbr = 0
           cSheetsList   = cSheetsList + "," + GC_Dir + {&Rep_Name2} + "," + GC_Dir + {&Rep_Name}.
           cDestSheetCol = cDestSheetCol + "," + ",".
           
    OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + {&Rep_Name}).
    ASSIGN LI_Nbr = 1.
    PUT STREAM R-STREAM UNFORMATTED SOME-FLDS SKIP.
       
    
     
    FOR EACH T-CLAIMS NO-LOCK:
        PUT STREAM R-STREAM UNFORMATTED T-CLAIMS.EXP-FLD SKIP.
        ASSIGN LI_NBR = LI_NBR + 1.
        RUN Set_ProgressBar.
    END.
     
     
    OUTPUT STREAM R-STREAM CLOSE.
    
    ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
           cXLSNRec = cXLSNRec + "," + TRIM(STRING(10,">>>>>>>>9")) + "," + TRIM(STRING(LI_NBR,">>>>>>>>9")) 
           cOrgXLS  = {&PATH_NAME} + {&REP_TEMP}
           cXLSFile = GC_Dir + {&REP_TEMP}
           cXLSCaption = "IMS.2 Report Generation"
           iXLSSetupSheet = 4
           iHideSheetsFrom = 2
           lXLSDelFiles = no
           hXLSParentHndl = FRAME Main-Dlg:handle.
    
    RUN CreateExcel.
    RETURN "".
    
       DELETE FROM DOCDET WHERE DOCDET.DOCTYPE begins "CLAIMS|" + GC_STATION + "|".
    END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Get_Description Main-Dlg 
PROCEDURE Get_Description :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

IF T-CLAIMS.ClaimStatus = "1" THEN 
    ASSIGN T-CLAIMS.ClaimStatus = "P".
ELSE IF T-CLAIMS.ClaimStatus = "2" THEN
        ASSIGN T-CLAIMS.ClaimStatus = "S".
     ELSE ASSIGN T-CLAIMS.ClaimStatus = "C".
     
Case T-CLAIMS.InsClass:    
    WHEN "0" THEN ASSIGN T-CLAIMS.InsClass = "DLX".
    WHEN "1" THEN ASSIGN T-CLAIMS.InsClass = "1st".
    WHEN "2" THEN ASSIGN T-CLAIMS.InsClass = "2nd".
    WHEN "3" THEN ASSIGN T-CLAIMS.InsClass = "3rd".
END CASE.

IF T-CLAIMS.InsNetwork = "1" THEN
    ASSIGN T-CLAIMS.InsNetwork = "Open".
ELSE
    ASSIGN T-CLAIMS.InsNetwork = "Closed".
    
FIND FIRST CODES WHERE CODES.Code = T-CLAIMS.AdmCause AND CODES.TBL_NAME = "_Med-Claim" NO-LOCK NO-ERROR.
IF AVAILABLE CODES THEN
    ASSIGN T-CLAIMS.AdmCause = ENTRY(1,CODES.Eng_Full).

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Make_ExpFld Main-Dlg 
PROCEDURE Make_ExpFld :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER FLD-LIST    AS  CHAR    NO-UNDO.
DEF VAR             INDPOS      AS  INT     NO-UNDO.

ASSIGN INDPOS = NUM-ENTRIES(FLD-LIST).

FOR EACH T-CLAIMS NO-LOCK:
    
    RUN Get_Description.
     
    IF LOOKUP("HealthCare",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("HealthCare",FLD-LIST)] = T-CLAIMS.HealthCare + ",".
    
    IF LOOKUP("Doctor",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Doctor",FLD-LIST)] = T-CLAIMS.Doctor + ",".    
    
    IF LOOKUP("Policy Holder",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Policy Holder",FLD-LIST)] = T-CLAIMS.PolicyHolder + ",".
    
    IF LOOKUP("Batch No",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Batch No",FLD-LIST)] = T-CLAIMS.BATCH-NO + ",".

    IF LOOKUP("Insured",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Insured",FLD-LIST)] = T-CLAIMS.InsName + ",".
    
    IF LOOKUP("Claimed Amnt",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Claimed Amnt",FLD-LIST)] = STRING(T-CLAIMS.ClaimedAmt,">>>>>>>>>>>9.99<") + ",".
        
    IF LOOKUP("Claim Year",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Claim Year",FLD-LIST)] = STRING(T-CLAIMS.ClaimYear,"9999") + ",".
        
    IF LOOKUP("Date Declared",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Date Declared",FLD-LIST)] = T-CLAIMS.DateDeclared + ",".
        
    IF LOOKUP("Date Occurred",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Date Occurred",FLD-LIST)] = T-CLAIMS.DateOccured + ",".
        
    IF LOOKUP("Claimant",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Claimant",FLD-LIST)] = T-CLAIMS.Claimant + ",".
    
    IF LOOKUP("SS. Share",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("SS. Share",FLD-LIST)] = STRING(T-CLAIMS.SSShare,">>>>>>>>>>>9.99<") + ",".
    
    IF LOOKUP("Not Covered",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Not Covered",FLD-LIST)] = STRING(T-CLAIMS.AmntNotCov,">>>>>>>>>>>9.99<") + ",".
        
    IF LOOKUP("Deductible",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Deductible",FLD-LIST)] = STRING(T-CLAIMS.Deductible,">>>>>>>>>>>9.99<") + ",".    
    
    IF LOOKUP("Discount",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Discount",FLD-LIST)] = STRING(T-CLAIMS.Discount,">>>>>>>>>>>9.99<") + ",".
    
    IF LOOKUP("Recovery Amnt.",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Recovery Amnt.",FLD-LIST)] = STRING(T-CLAIMS.RecovAmnt,">>>>>>>>>>>9.99<") + ",".
    
    IF LOOKUP("Claim Status",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Claim Status",FLD-LIST)] = T-CLAIMS.ClaimStatus + ",".    
    
    IF LOOKUP("Class",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Class",FLD-LIST)] = T-CLAIMS.InsClass + ",".
    
    IF LOOKUP("CNSS",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("CNSS",FLD-LIST)] = T-CLAIMS.InsCNSS + ",".
        
    IF LOOKUP("Cover",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Cover",FLD-LIST)] = T-CLAIMS.InsCover + ",".
    
    IF LOOKUP("Network",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Network",FLD-LIST)] = T-CLAIMS.InsNetwork + ",".
    
    IF LOOKUP("Adm. Cause",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Adm. Cause",FLD-LIST)] = T-CLAIMS.AdmCause + ",".

    IF LOOKUP("Age",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Age",FLD-LIST)] = T-CLAIMS.InsAge + ",".
    
    IF LOOKUP("Recover From",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Recover From",FLD-LIST)] = T-CLAIMS.RecoverFrom + ",".
    
    IF LOOKUP("Invoice Ref",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Invoice Ref",FLD-LIST)] = T-CLAIMS.InvRef + ",".
    
    IF LOOKUP("Claim Item",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Claim Item",FLD-LIST)] = T-CLAIMS.CLITEM + ",".
    
    IF LOOKUP("Relation",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Relation",FLD-LIST)] = T-CLAIMS.DRELATION + ",".
    
    IF LOOKUP("Evaluation Amt",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Evaluation Amt",FLD-LIST)] = STRING(T-CLAIMS.EvalAmt,">>>>>>>>>>>9.99<") + ",".
    
    IF LOOKUP("Currency",FLD-LIST) > 0 THEN
        ASSIGN T-CLAIMS.EXP-FLD[LOOKUP("Currency",FLD-LIST)] = T-CLAIMS.CurrDesc + ",".
        
    RUN Set_ProgressBar.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Process_Conditions Main-Dlg 
PROCEDURE Process_Conditions :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LoOption    AS  CHAR    NO-UNDO.


IF POL-HOLD = 0 THEN
    ASSIGN LoOption = IF rsFor = 1 THEN "HC"
                      ELSE "CP". 
ELSE
    ASSIGN LoOption = IF rsFor = 1 THEN "HC" + STRING(POL-HOLD)
                      ELSE "CP" + STRING(POL-HOLD). 


CASE rsFor:
    WHEN 1 OR WHEN 2 THEN DO:
        FOR EACH PRODUCT WHERE PRODUCT.PRODUCT = PRODUCT OR (PRODUCT = "" AND PRODUCT.category = "H") NO-LOCK,
            EACH CLAIMS WHERE CLAIMS.PRODUCT = PRODUCT.PRODUCT AND LOOKUP(LoOption,CLAIMS.MEDINDEX,"$") > 0
                    AND (CLAIMS.ClaimStatus = STRING(RSOptions) OR RSOptions = 4) 
                    AND (CLAIMS.Src_of_Bus = STRING(rsDirAcc) OR rsDirAcc = 2)
                    AND ((CLAIMS.DateDeclared >= Beg_Date AND CLAIMS.DateDeclared <= End_Date AND rsDeclared = 1)
                        OR (CLAIMS.DateOccured >= Beg_Date AND CLAIMS.DateOccured <= End_Date AND rsDeclared = 2) OR rsDeclared = 3)
                    AND (((CLAIMS.FeesEval[2] >= Amt-From AND CLAIMS.FeesEval[2] <= Amt-To AND rsDeclared-2 = 1) OR Amt-To = 0)
                        OR ((CLAIMS.FeesEval[3] >= Amt-From AND CLAIMS.FeesEval[3] <= Amt-To AND rsDeclared-2 = 2) OR Amt-To = 0)) NO-LOCK,
            EACH CLAIMRI WHERE CLAIMRI.ClaimSerno = CLAIMS.ClaimSerno NO-LOCK,
            EACH CODES WHERE CODES.TBL_NAME = "_Med-Claim" AND CODES.CODE = CLAIMRI.COVERCLASS NO-LOCK,
            EACH CLAIMDET WHERE CLAIMDET.ClaimSerno = CLAIMS.ClaimSerno AND ((CLAIMDET.RecType = "4"
                            AND CLAIMDET.RecDate >= Beg_Date AND CLAIMDET.RecDate <= End_Date AND rsDeclared = 3) 
                            OR rsDeclared <> 3)  NO-LOCK,
            EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
            EACH MSMADEP WHERE ((PRODUCT.Group_Pol = TRUE AND MSMADEP.PRODUCT = "_GR" 
                         AND MSMADEP.POLICY_NO = POLCOM.PROPOSAL AND (MSMADEP.PIN = CLAIMS.PIN OR CLAIMS.PIN = 4488))
                         OR (PRODUCT.Group_Pol = FALSE AND MSMADEP.PRODUCT = POLCOM.PRODUCT 
                         AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO AND (MSMADEP.PIN = CLAIMS.PIN OR CLAIMS.PIN = 4488))) NO-LOCK,
            EACH PERSONS WHERE PERSONS.PIN = CLAIMS.PIN NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK:
                            
            RUN Create_TempTbl.
            RUN Set_ProgressBar.
        END.
    END.
    WHEN 3 THEN DO:
        FOR EACH PRODUCT WHERE PRODUCT.PRODUCT = PRODUCT OR (PRODUCT = "" AND PRODUCT.category = "H") NO-LOCK,
            EACH CLAIMS WHERE CLAIMS.PRODUCT = PRODUCT.PRODUCT 
                    AND (CLAIMS.ClaimStatus = STRING(RSOptions) OR RSOptions = 4) 
                    AND (CLAIMS.Src_of_Bus = STRING(rsDirAcc) OR rsDirAcc = 2)
                    AND ((CLAIMS.DateDeclared >= Beg_Date AND CLAIMS.DateDeclared <= End_Date AND rsDeclared = 1)
                        OR (CLAIMS.DateOccured >= Beg_Date AND CLAIMS.DateOccured <= End_Date AND rsDeclared = 2) OR rsDeclared = 3)
                    AND (((CLAIMS.FeesEval[2] >= Amt-From AND CLAIMS.FeesEval[2] <= Amt-To AND rsDeclared-2 = 1) OR Amt-To = 0)
                        OR ((CLAIMS.FeesEval[3] >= Amt-From AND CLAIMS.FeesEval[3] <= Amt-To AND rsDeclared-2 = 2) OR Amt-To = 0)) NO-LOCK,
            EACH CLAIMRI WHERE CLAIMRI.ClaimSerno = CLAIMS.ClaimSerno NO-LOCK,
            EACH CODES WHERE CODES.TBL_NAME = "_Med-Claim" AND CODES.CODE = CLAIMRI.COVERCLASS NO-LOCK,
            EACH CLAIMDET WHERE CLAIMDET.ClaimSerno = CLAIMS.ClaimSerno AND ((CLAIMDET.RecType = "4"
                            AND CLAIMDET.RecDate >= Beg_Date AND CLAIMDET.RecDate <= End_Date AND rsDeclared = 3) 
                            OR rsDeclared <> 3)  NO-LOCK,
            EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo AND (POL-HOLD = 0 OR POLCOM.PIN = POL-HOLD) NO-LOCK,
            EACH MSMADEP WHERE ((PRODUCT.Group_Pol = TRUE AND MSMADEP.PRODUCT = "_GR" 
                         AND MSMADEP.POLICY_NO = POLCOM.PROPOSAL AND (MSMADEP.PIN = CLAIMS.PIN OR CLAIMS.PIN = 4488))
                         OR (PRODUCT.Group_Pol = FALSE AND MSMADEP.PRODUCT = POLCOM.PRODUCT 
                         AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO AND (MSMADEP.PIN = CLAIMS.PIN OR CLAIMS.PIN = 4488))) NO-LOCK,
            EACH PERSONS WHERE PERSONS.PIN = CLAIMS.PIN NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK:
            
            RUN Create_TempTbl.
            RUN Set_ProgressBar.
        END.
    END.
    WHEN 4 THEN DO:
        FOR EACH PRODUCT WHERE PRODUCT.PRODUCT = PRODUCT OR (PRODUCT = "" AND PRODUCT.category = "H") NO-LOCK,
            EACH CLAIMS WHERE CLAIMS.PRODUCT = PRODUCT.PRODUCT 
                    AND (POL-HOLD  = 0 OR CLAIMS.PIN = POL-HOLD)
                    AND (CLAIMS.ClaimStatus = STRING(RSOptions) OR RSOptions = 4) 
                    AND (CLAIMS.Src_of_Bus = STRING(rsDirAcc) OR rsDirAcc = 2)
                    AND ((CLAIMS.DateDeclared >= Beg_Date AND CLAIMS.DateDeclared <= End_Date AND rsDeclared = 1)
                        OR (CLAIMS.DateOccured >= Beg_Date AND CLAIMS.DateOccured <= End_Date AND rsDeclared = 2) OR rsDeclared = 3)
                    AND (((CLAIMS.FeesEval[2] >= Amt-From AND CLAIMS.FeesEval[2] <= Amt-To AND rsDeclared-2 = 1) OR Amt-To = 0)
                        OR ((CLAIMS.FeesEval[3] >= Amt-From AND CLAIMS.FeesEval[3] <= Amt-To AND rsDeclared-2 = 2) OR Amt-To = 0)) NO-LOCK,
            EACH CLAIMRI WHERE CLAIMRI.ClaimSerno = CLAIMS.ClaimSerno NO-LOCK,
            EACH CODES WHERE CODES.TBL_NAME = "_Med-Claim" AND CODES.CODE = CLAIMRI.COVERCLASS NO-LOCK,
            EACH CLAIMDET WHERE CLAIMDET.ClaimSerno = CLAIMS.ClaimSerno AND ((CLAIMDET.RecType = "4"
                            AND CLAIMDET.RecDate >= Beg_Date AND CLAIMDET.RecDate <= End_Date AND rsDeclared = 3) 
                            OR rsDeclared <> 3)  NO-LOCK,
            EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
            EACH MSMADEP WHERE ((PRODUCT.Group_Pol = TRUE AND MSMADEP.PRODUCT = "_GR" 
                         AND MSMADEP.POLICY_NO = POLCOM.PROPOSAL AND (MSMADEP.PIN = CLAIMS.PIN OR CLAIMS.PIN = 4488))
                         OR (PRODUCT.Group_Pol = FALSE AND MSMADEP.PRODUCT = POLCOM.PRODUCT 
                         AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO AND (MSMADEP.PIN = CLAIMS.PIN OR CLAIMS.PIN = 4488))) NO-LOCK,
            EACH PERSONS WHERE PERSONS.PIN = CLAIMS.PIN NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK:
           
            RUN Create_TempTbl.
            RUN Set_ProgressBar.
        END.
    END.
    WHEN 5 THEN DO:
        FOR EACH PRODUCT WHERE PRODUCT.PRODUCT = PRODUCT OR (PRODUCT = "" AND PRODUCT.category = "H") NO-LOCK,
            EACH CLAIMS WHERE CLAIMS.PRODUCT = PRODUCT.PRODUCT 
                    AND (POL-HOLD  = 0 OR CLAIMS.EXPERTPIN = POL-HOLD)
                    AND (CLAIMS.ClaimStatus = STRING(RSOptions) OR RSOptions = 4) 
                    AND (CLAIMS.Src_of_Bus = STRING(rsDirAcc) OR rsDirAcc = 2)
                    AND ((CLAIMS.DateDeclared >= Beg_Date AND CLAIMS.DateDeclared <= End_Date AND rsDeclared = 1)
                        OR (CLAIMS.DateOccured >= Beg_Date AND CLAIMS.DateOccured <= End_Date AND rsDeclared = 2) OR rsDeclared = 3)
                    AND (((CLAIMS.FeesEval[2] >= Amt-From AND CLAIMS.FeesEval[2] <= Amt-To AND rsDeclared-2 = 1) OR Amt-To = 0)
                        OR ((CLAIMS.FeesEval[3] >= Amt-From AND CLAIMS.FeesEval[3] <= Amt-To AND rsDeclared-2 = 2) OR Amt-To = 0)) NO-LOCK,
            EACH CLAIMRI WHERE CLAIMRI.ClaimSerno = CLAIMS.ClaimSerno NO-LOCK,
            EACH CODES WHERE CODES.TBL_NAME = "_Med-Claim" AND CODES.CODE = CLAIMRI.COVERCLASS NO-LOCK,
            EACH CLAIMDET WHERE CLAIMDET.ClaimSerno = CLAIMS.ClaimSerno AND ((CLAIMDET.RecType = "4"
                            AND CLAIMDET.RecDate >= Beg_Date AND CLAIMDET.RecDate <= End_Date AND rsDeclared = 3) 
                            OR rsDeclared <> 3)  NO-LOCK,
            EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
            EACH MSMADEP WHERE ((PRODUCT.Group_Pol = TRUE AND MSMADEP.PRODUCT = "_GR" 
                         AND MSMADEP.POLICY_NO = POLCOM.PROPOSAL AND (MSMADEP.PIN = CLAIMS.PIN OR CLAIMS.PIN = 4488))
                         OR (PRODUCT.Group_Pol = FALSE AND MSMADEP.PRODUCT = POLCOM.PRODUCT 
                         AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO AND (MSMADEP.PIN = CLAIMS.PIN OR CLAIMS.PIN = 4488))) NO-LOCK,                
            EACH PERSONS WHERE PERSONS.PIN = CLAIMS.PIN NO-LOCK,
            EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK:
            
            RUN Create_TempTbl.
            RUN Set_ProgressBar.
        END.
    END.
END CASE.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Select_Fields Main-Dlg 
PROCEDURE Select_Fields :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes: ALL-FIELDS should be the same as the generated fields and in the 
         same order.       
------------------------------------------------------------------------------*/
DEF VAR     I   AS  INT     NO-UNDO.

ASSIGN  ALL-FIELDS = "Insured,1,HealthCare,1,Doctor,1,CNSS,1,Cover,1,Claim Year,1,Date Declared,1,Date Occurred,1,Claimed Amnt,0,Claimant,1,SS. Share,0,Not Covered,0,Claim Status,1,Policy Holder,1,Batch No,1,Deductible,0,Discount,0,Class,1,Network,1,Adm. Cause,1,Age,1,Recover From,1,Invoice Ref,1,Claim Item,1,Relation,1,Evaluation Amt,0,Currency,0"
        LC_Program = GetProgram({&PATH_NAME} + "FldSelect.w", GL_Develop).

RUN VALUE(LC_Program) (Input ALL-FIELDS, OUTPUT SOME-FLDS, OUTPUT GRP-FLDS, OUTPUT AMT-FLDS).

ASSIGN GROUPING = "".
DO I = 1 TO NUM-ENTRIES(GRP-FLDS):
    ASSIGN GROUPING = GROUPING + STRING(LOOKUP(ENTRY(I,GRP-FLDS),SOME-FLDS)) + ",".
END.
ASSIGN GROUPING = SUBSTRING(GROUPING,1,LENGTH(GROUPING) - 1).


CASE NUM-ENTRIES(GROUPING):
    WHEN 1 THEN ASSIGN SORTING = GROUPING + "," + STRING(INTEGER(ENTRY(1,GROUPING)) + 1) + "," + STRING(INTEGER(ENTRY(1,GROUPING)) + 2).
    WHEN 2 THEN ASSIGN SORTING = GROUPING + "," + STRING(INTEGER(ENTRY(2,GROUPING)) + 1).
    WHEN 3 THEN ASSIGN SORTING = GROUPING.
END CASE.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_ProgressBar Main-Dlg 
PROCEDURE Set_ProgressBar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   IF LENGTH(LC-DESC) >= TheLim THEN DO:
        ASSIGN LC-DESC = "".
               DISPLAY LC-DESC WITH FRAME MAIN-DLG. 
   END.
   ELSE DO:
        ASSIGN LC-DESC = LC-DESC + ">".
               DISPLAY LC-DESC WITH FRAME MAIN-DLG.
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
   DEF VAR CCYEAR  AS  INT NO-UNDO.
   
   ASSIGN PRODUCT
          POL-HOLD
          PROD-BATCH
          Admiss-Cause
          rsAdmCause
          Age-1
          Age-2
          cmb-Class
          cmb-Coverage
          cmb-CNSS
          rsFOR
          RS-Gender
          RSOptions
          rsDirAcc
          RS-Network
          rsDeclared
          rsDeclared-2
          beg_Date
          end_Date
          LC_ITEM
          Amt-From
          Amt-To
          cmb-Relation.
  
   
   CASE cmb-Relation:
        WHEN "All" THEN ASSIGN LC_RELATION = "All".
        WHEN "Self" THEN ASSIGN LC_RELATION = "0".
        WHEN "Spouse" THEN ASSIGN LC_RELATION = "1".
        WHEN "Child" THEN ASSIGN LC_RELATION = "2".
        WHEN "Parent" THEN ASSIGN LC_RELATION = "3".
        WHEN "Other" THEN ASSIGN LC_RELATION = "4".
   END CASE.
   
   CASE cmb-Class:
       WHEN "All" THEN ASSIGN LC_CLASS = "A".
       WHEN "Delux" THEN ASSIGN LC_CLASS = "0".
       WHEN "1st Class" THEN ASSIGN LC_CLASS = "1".
       WHEN "2nd Class" THEN ASSIGN LC_CLASS = "2".
       WHEN "3rd Class" THEN ASSIGN LC_CLASS = "3".
   END CASE. 
   
   CASE cmb-Coverage:
       WHEN "In/Out" THEN ASSIGN LC_COVER = "0".
       WHEN "In-Patient" THEN ASSIGN LC_COVER = "1I".
       WHEN "Out-Patient" THEN ASSIGN LC_COVER = "1O". 
   END CASE. 
   
   CASE cmb-CNSS:
       WHEN "With CNSS" THEN ASSIGN LC_CNSS = "Y".
       WHEN "Without CNSS" THEN ASSIGN LC_CNSS = "N". 
       OTHERWISE ASSIGN LC_CNSS = "0".
   END CASE.
           
   CASE RS-Network:
       WHEN 3 THEN ASSIGN LC_NETWORK = "0". 
       WHEN 1 THEN ASSIGN LC_NETWORK = "2".
       WHEN 2 THEN ASSIGN LC_NETWORK = "1". 
   END CASE.
   
   CASE RS-GENDER:
       WHEN 1 THEN ASSIGN LC_GENDER = "M".
       WHEN 2 THEN ASSIGN LC_GENDER = "F".
       OTHERWISE ASSIGN LC_GENDER = "0".  
   END CASE.
   
   
   IF POL-HOLD = ? THEN DO:
       MESSAGE "Invalid Entry !" SKIP(1) 
               "Pls. Correct and Retry..." VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    
  
          
   if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     RETURN "ERROR".
   end.
   
   if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     RETURN "ERROR".
   end.
  
  ASSIGN CCYEAR = INTEGER(SUBSTRING(PROD-BATCH,1,4)) .
  IF RSFOR = 5 THEN DO:
      IF CCYEAR > YEAR(TODAY) THEN DO:
          MESSAGE "Year should be less than : " + STRING(YEAR(TODAY)) VIEW-AS ALERT-BOX ERROR.
          ASSIGN PROD-BATCH = ""
                 PROD-BATCH:SCREEN-VALUE = "".
          RETURN "ERROR".
      END. 
      
 END.
  
  ASSIGN PRODUCT
          POL-HOLD
          PROD-BATCH
          Admiss-Cause
          Age-1
          Age-2
          cmb-Class
          cmb-Coverage
          cmb-CNSS
          rsFOR
          rsAdmCause
          RS-Gender
          RSOptions
          rsDirAcc
          RS-Network
          rsDeclared
          rsDeclared-2
          beg_Date
          end_Date
          Amt-From
          Amt-To
          LC_ITEM.
     
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

