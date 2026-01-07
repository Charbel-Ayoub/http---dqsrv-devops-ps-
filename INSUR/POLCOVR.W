&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolCovr.w
 Description: Policy Covers (Atoms)
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLCOVR
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE MAIN-BROWSE      COVER-BRW
&SCOPED-DEFINE CHILD-TABLE      POLATM
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes
&SCOPED-DEFINE MAX-CHAR-SIZE    8000
&SCOPED-DEFINE MAX-NBR-LINES    40

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR LL_CanEdit    AS LOG  NO-UNDO.
 DEF SHARED VAR LL_1UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_2UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_3UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LI_UWLevel    AS INT  NO-UNDO.
 DEF SHARED VAR lMainFleet AS LOG NO-UNDO.
 DEF SHARED VAR lFleetMbr AS LOG NO-UNDO.
 DEF SHARED VAR cFleetMain AS CHAR NO-UNDO.
 DEF SHARED VAR cFleetStr AS CHAR NO-UNDO.
 DEF SHARED VAR iFleetStrNo AS INT NO-UNDO.

 DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
 DEF INPUT PARAMETER  PX_Action   AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR LL_CanEdit    AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_1UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_2UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 2   NO-UNDO.
 DEF VAR lMainFleet AS LOG NO-UNDO.
 DEF VAR lFleetMbr AS LOG NO-UNDO.
 DEF VAR cFleetMain AS CHAR NO-UNDO.
 DEF VAR cFleetStr AS CHAR NO-UNDO.
 DEF VAR iFleetStrNo AS INT NO-UNDO.
 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEF VAR PX_Action     AS CHAR INIT "Edit" NO-UNDO.
 FIND FIRST POLCOM WHERE POLCOM.Pol_SerNo = 214268 NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
 FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
 FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
&ENDIF

DEF BUFFER B-POLATM FOR POLATM.

DEF VAR LI_AgtPIN     AS INT   NO-UNDO.
DEF VAR LC_FrqList    AS CHAR  NO-UNDO.
DEF VAR LC_AccPINName AS CHAR  NO-UNDO.
DEF VAR LC_Frq        AS CHAR  NO-UNDO.
DEF VAR LC_AgtCode    AS CHAR  NO-UNDO.
DEF VAR LC_CoverList  AS CHAR  NO-UNDO.
DEF VAR LC_CLassList  AS CHAR  NO-UNDO.
DEF VAR POLATM-RECID  AS RECID NO-UNDO.
DEF VAR POLCOM-RECID  AS RECID NO-UNDO.
DEF VAR LD_PolCurRate AS DEC   NO-UNDO.
DEF VAR LD_LimCurRate AS DEC   NO-UNDO.
DEF VAR LC_LimCurCode AS CHAR  NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR  NO-UNDO.
DEF VAR LC_CCurShort  AS CHAR  NO-UNDO.
DEF VAR LD_CCurRate   AS DEC   NO-UNDO.
DEF VAR LI_NCovers    AS INT   NO-UNDO.
DEF VAR LD_CYDate     AS DATE  NO-UNDO.
DEF VAR LD_1CopyLC    LIKE SYSENV.LC_Fxd_Stp NO-UNDO.
DEF VAR LD_StpRate    AS DEC   NO-UNDO.
DEF VAR LD_TaxRate    AS DEC   NO-UNDO.
DEF VAR LI_RoundUp    AS INT   NO-UNDO.
DEF VAR LI_RoundLC    AS INT   NO-UNDO.
DEF VAR LL_Proposal   AS LOG   NO-UNDO.
DEF VAR P_SMANo       AS INT   NO-UNDO.
DEF VAR LL_CreateRI   AS LOG   NO-UNDO.
DEF VAR P_Action      AS CHAR  NO-UNDO.
DEF VAR LL_RIStatus   AS LOG   NO-UNDO.
DEF VAR LD_OldNetPrem AS DEC   FORMAT ">>>,>>>,>>9.99<" NO-UNDO.
DEF VAR LL_Accepted   AS LOG   NO-UNDO.
DEF VAR LD_Rate       AS DEC   NO-UNDO.
DEF VAR LI_RoundCY    AS INT   NO-UNDO.

DEF TEMP-TABLE OLD-POLATM LIKE POLATM.       /* Used for Old System Records */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COVER-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLATM PRODTMPL COVERAGE

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW PRODTMPL.Order COVERAGE.Eng_Desc ~
POLATM.Cover POLATM.SI_Amt ~
IF(POLATM.SAR_AMT < 0) THEN (POLATM.SI_AMT) ELSE (POLATM.SAR_AMT) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define QUERY-STRING-COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.SMA_No = P_SMANo NO-LOCK, ~
      EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product  AND ~
PRODTMPL.Str_No = POLCOM.Str_No AND   ~
PRODTMPL.Cover = POLATM.Cover NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK ~
    BY PRODTMPL.Order
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.SMA_No = P_SMANo NO-LOCK, ~
      EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product  AND ~
PRODTMPL.Str_No = POLCOM.Str_No AND   ~
PRODTMPL.Cover = POLATM.Cover NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK ~
    BY PRODTMPL.Order.
&Scoped-define TABLES-IN-QUERY-COVER-BRW POLATM PRODTMPL COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW POLATM
&Scoped-define SECOND-TABLE-IN-QUERY-COVER-BRW PRODTMPL
&Scoped-define THIRD-TABLE-IN-QUERY-COVER-BRW COVERAGE


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS B_Template B_Edit B_Delete B_Done ~
LL_Amendment LL_Renewal COVER-BRW Btn_Reset Btn_NewSMA Btn_DelSMA ~
LL_ShowNotes 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Nbr_Risks POLCOM.Src_of_Bus POLATM.SI_Amt POLATM.Prm_Rate ~
POLATM.AnnCvrPrem POLATM.Deduct_Mode POLATM.Deduct_Pct POLATM.Deduct_Min ~
POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal ~
POLCOM.Inception POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception ~
POLATM.Cover POLATM.Class_Code POLATM.Path_Seq 
&Scoped-define DISPLAYED-TABLES POLCOM POLATM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE POLATM
&Scoped-Define DISPLAYED-OBJECTS LI_RiskNo LL_Amendment LC_CurCode ~
LL_Renewal LC_CYShort LC_RatePer LI_PIN LC_PINName LC_Product LI_Insured ~
LC_InsuredName LD_TotPrem 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.Nbr_Risks LC_CurCode LI_PIN LC_PINName ~
POLCOM.Policy_No POLCOM.Product LC_Product POLCOM.Proposal LI_Insured ~
LC_InsuredName POLCOM.Inception POLCOM.Expiry LD_TotPrem 
&Scoped-define List-3 POLATM.SI_Amt POLATM.Prm_Rate POLATM.AnnCvrPrem ~
POLATM.Deduct_Mode POLATM.Deduct_Pct POLATM.Deduct_Min POLATM.SMAData 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Next 
     IMAGE-UP FILE "icons\nextsmlu":U
     IMAGE-DOWN FILE "icons\nextsmld":U
     IMAGE-INSENSITIVE FILE "icons\nextsmlh":U NO-FOCUS
     LABEL "Next Subject Matter Assured" 
     SIZE 4.2 BY .67.

DEFINE BUTTON Bn_Previous 
     IMAGE-UP FILE "icons\prevsmlu":U
     IMAGE-DOWN FILE "icons\prevsmld":U
     IMAGE-INSENSITIVE FILE "icons\prevsmlh":U NO-FOCUS
     LABEL "Previous Subject Matter Assured" 
     SIZE 4.2 BY .67.

DEFINE BUTTON Btn_DelSMA  NO-FOCUS
     LABEL "&Delete Subject Assured":L 
     SIZE 25.2 BY 1.05 TOOLTIP "Delete Display Subject Matter Assured"
     FONT 4.

DEFINE BUTTON Btn_NewSMA  NO-FOCUS
     LABEL "&New Subject Assured":L 
     SIZE 23.8 BY 1.05 TOOLTIP "Create a New Subject Matter Assured"
     FONT 4.

DEFINE BUTTON Btn_Reset  NO-FOCUS
     LABEL "&Reset U/writing":L 
     SIZE 26.4 BY 1.05 TOOLTIP "Reset Underwriting Status"
     FONT 4.

DEFINE BUTTON B_Cancel 
     LABEL "Cancel":L 
     SIZE 11 BY 1.14
     FONT 4.

DEFINE BUTTON B_CancelList 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete Selected Coverage":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Exit Process":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit Selected Coverage":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_Save 
     LABEL "&Save":L 
     SIZE 11 BY 1.14
     FONT 4.

DEFINE BUTTON B_Select 
     LABEL "&Add Covers":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON B_Template 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_u":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U NO-FOCUS
     LABEL "Add New Coverages":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 24.2 BY 1 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CYShort AS CHARACTER FORMAT "X(5)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.4 BY 1 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 56.6 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 60 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 60 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RatePer AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1 TOOLTIP "Premium rate Period"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_PolTotal AS DECIMAL FORMAT " >>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Policy Total Net" 
      VIEW-AS TEXT 
     SIZE 22.6 BY .81 TOOLTIP "Policy Total Net Premium"
     BGCOLOR 7 FGCOLOR 11 .

DEFINE VARIABLE LD_TotPrem AS DECIMAL FORMAT " >>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Total Annual Net" 
      VIEW-AS TEXT 
     SIZE 22.6 BY .81 TOOLTIP "All Coverages Net Premium"
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Insured PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_RiskNo AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Risk#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6.6 BY 1 TOOLTIP "Currently Displayed Risk#"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 80 BY 1.52.

DEFINE RECTANGLE RECT-63
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 45.2 BY 7.57.

DEFINE RECTANGLE RECT-87
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 30 BY 1.86.

DEFINE RECTANGLE RECT-88
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 15.6 BY 4.05.

DEFINE RECTANGLE RECT-89
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 15.6 BY 2.62.

DEFINE RECTANGLE RECT-90
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 45.2 BY 3.67.

DEFINE RECTANGLE RECT-EDIT
     EDGE-PIXELS 2 GRAPHIC-EDGE    
     SIZE 12.6 BY 3.43
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-SELECT
     EDGE-PIXELS 2 GRAPHIC-EDGE    
     SIZE 16 BY 2.91
     BGCOLOR 15 .

DEFINE VARIABLE SEL-COVERS AS CHARACTER 
     VIEW-AS SELECTION-LIST MULTIPLE SCROLLBAR-VERTICAL 
     SIZE 80 BY 11.14
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .62
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 56.6 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .62
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ShowNotes AS LOGICAL INITIAL no 
     LABEL "Show Notes":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .71
     FGCOLOR 9 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      POLATM, 
      PRODTMPL, 
      COVERAGE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW MAIN-WIN _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      PRODTMPL.Order COLUMN-LABEL "Seq#" FORMAT "X(3)":U COLUMN-FGCOLOR 4
      COVERAGE.Eng_Desc COLUMN-LABEL "Subject Assured #1 Coverages" FORMAT "X(43)":U
            WIDTH 42.2 COLUMN-FONT 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      POLATM.Cover COLUMN-LABEL "C o v e r" FORMAT "X(5)":U
      POLATM.SI_Amt FORMAT ">>>,>>>,>>>,>>>":U WIDTH 16.6
      IF(POLATM.SAR_AMT < 0) THEN (POLATM.SI_AMT) ELSE (POLATM.SAR_AMT) COLUMN-LABEL "Sum @ Risk" FORMAT ">>>,>>>,>>>,>>>":U
            WIDTH 16.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 80 BY 12.1
         BGCOLOR 15 FGCOLOR 1 FONT 8 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Template AT ROW 4.57 COL 2.2 HELP
          "Add Coverages"
     POLCOM.Rec_Type AT ROW 1.38 COL 83.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.6 BY 3.29 TOOLTIP "Record Type"
          FGCOLOR 1 FONT 4
     LL_FleetPolicy AT ROW 3.43 COL 25.2
     POLCOM.OldSystem AT ROW 3.52 COL 1.8
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .62 TOOLTIP "Old System Record"
          FGCOLOR 3 FONT 4
     B_Edit AT ROW 4.57 COL 7.4 HELP
          "Modify Selected Cover"
     B_Delete AT ROW 4.57 COL 12.6 HELP
          "Delete Selected Cover"
     Bn_Previous AT ROW 4.57 COL 45.6 HELP
          "Display Previous Risk"
     B_Done AT ROW 4.57 COL 75.2 HELP
          "Done"
     LI_RiskNo AT ROW 4.71 COL 55.6 COLON-ALIGNED
     POLCOM.Nbr_Risks AT ROW 4.71 COL 66.2 COLON-ALIGNED
          LABEL "of" FORMAT ">>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.6 BY 1 TOOLTIP "Total # of Risks"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Src_of_Bus AT ROW 5.48 COL 83.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.4 BY 1.95 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     LL_Amendment AT ROW 6.05 COL 112.8 HELP
          "Amendment?"
     LC_CurCode AT ROW 6.14 COL 55.4 COLON-ALIGNED
     LL_Renewal AT ROW 6.95 COL 112.8 HELP
          "Renewal?"
     COVER-BRW AT ROW 7.29 COL 1.6
     B_Select AT ROW 8.05 COL 83.6 HELP
          "Select Coverages"
     SEL-COVERS AT ROW 8.24 COL 1.6 HELP
          "Select 1 or more Cover and press Select" NO-LABEL
     B_CancelList AT ROW 9.29 COL 83.6 HELP
          "Cancel Coverages Selection"
     LC_CYShort AT ROW 10.52 COL 101.8 COLON-ALIGNED NO-LABEL
     POLATM.SI_Amt AT ROW 11.52 COL 101.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     POLATM.Prm_Rate AT ROW 12.57 COL 101.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "x Rate/mil" FORMAT ">>>>>9.9999"
          VIEW-AS FILL-IN NATIVE 
          SIZE 11.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_RatePer AT ROW 12.57 COL 113.4 COLON-ALIGNED NO-LABEL
     Btn_Reset AT ROW 4.67 COL 18.4 HELP
          "Reset Underwriting State"
     Bn_Next AT ROW 5.14 COL 45.6 HELP
          "Display Next Risk"
     POLATM.AnnCvrPrem AT ROW 13.62 COL 101.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Annual Premium" FORMAT "->>>,>>>,>>9.99<"
          VIEW-AS FILL-IN NATIVE 
          SIZE 22.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     Btn_NewSMA AT ROW 6.05 COL 1.6 HELP
          "Add a New Subject Matter Assured"
     POLATM.Deduct_Mode AT ROW 15.24 COL 83.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "See Details", "+":U,
"None", "0":U,
"%Each Loss", "1":U,
"%Sum Ins.", "2":U
          SIZE 15 BY 3.1
          FGCOLOR 1 FONT 4
     Btn_DelSMA AT ROW 6.05 COL 25.8 HELP
          "Reset Underwriting State"
     POLATM.Deduct_Pct AT ROW 16.33 COL 107.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">9 %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127.6 BY 22.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLATM.Deduct_Min AT ROW 17.33 COL 107.2 COLON-ALIGNED HELP
          "Minimum Deductible Amount" DEBLANK  AUTO-RETURN 
          LABEL "Min." FORMAT ">>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17.4 BY 1 TOOLTIP "Minimum Deductible"
          BGCOLOR 15 FGCOLOR 1 
     LL_ShowNotes AT ROW 19.52 COL 1.8
     POLATM.SMAData AT ROW 20.33 COL 1.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 113 BY 3.43
          BGCOLOR 15 FGCOLOR 1 FONT 4
     B_Save AT ROW 20.52 COL 115.8 HELP
          "Save Record"
     B_Cancel AT ROW 22.38 COL 115.8 HELP
          "Cancel"
     LI_PIN AT ROW 1.14 COL 6.6 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 21.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 105.4 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 118.8 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.81 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.81 COL 21.8 NO-LABEL
     POLCOM.Proposal AT ROW 1.81 COL 111 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.48 COL 10 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 25.2 NO-LABEL
     POLCOM.Inception AT ROW 2.48 COL 111 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Expiry AT ROW 3.14 COL 111 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Endors_No AT ROW 4.48 COL 111 COLON-ALIGNED
          LABEL "No" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 5.14 COL 111 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLATM.Cover AT ROW 7.71 COL 109 COLON-ALIGNED FORMAT " X(5)"
           VIEW-AS TEXT 
          SIZE 16 BY .62 TOOLTIP "Insurance Coverage Code"
          BGCOLOR 7 FGCOLOR 14 
     POLATM.Class_Code AT ROW 8.38 COL 109 COLON-ALIGNED
          LABEL "R/I Path" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9.4 BY .62 TOOLTIP "Reinsurance Path"
          BGCOLOR 7 FGCOLOR 14 
     POLATM.Path_Seq AT ROW 8.38 COL 119 COLON-ALIGNED NO-LABEL FORMAT " 999"
           VIEW-AS TEXT 
          SIZE 6 BY .62 TOOLTIP "R/I Path Sequence no"
          BGCOLOR 7 FGCOLOR 14 
     POLATM.AnnRIPrem AT ROW 9.05 COL 109 COLON-ALIGNED
          LABEL "R/I" FORMAT "->>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 16 BY .62 TOOLTIP "R/I Premium"
          FGCOLOR 0 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127.6 BY 22.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLATM.RIComRate AT ROW 9.76 COL 109 COLON-ALIGNED
          LABEL "Com%" FORMAT ">>9.99"
           VIEW-AS TEXT 
          SIZE 8 BY .62
     LD_TotPrem AT ROW 18.57 COL 101.8 COLON-ALIGNED HELP
          "Minimum Premium"
     LD_PolTotal AT ROW 19.43 COL 101.8 COLON-ALIGNED HELP
          "Total Premium"
     " Source" VIEW-AS TEXT
          SIZE 8.8 BY .62 AT ROW 4.76 COL 83.6
          FONT 4
     " Endorsement" VIEW-AS TEXT
          SIZE 13.8 BY .62 AT ROW 3.86 COL 98.8
          FONT 4
     " Deductible" VIEW-AS TEXT
          SIZE 12 BY .62 AT ROW 14.52 COL 83.8
          FONT 4
     RECT-1 AT ROW 4.43 COL 1.6
     RECT-63 AT ROW 10.95 COL 82.6
     RECT-SELECT AT ROW 7.81 COL 82.6
     RECT-88 AT ROW 1.14 COL 82.6
     RECT-87 AT ROW 4.14 COL 97.8
     RECT-90 AT ROW 14.86 COL 82.6
     RECT-89 AT ROW 5.1 COL 82.6
     RECT-EDIT AT ROW 20.33 COL 115.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 127.6 BY 22.86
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
         TITLE              = "Insurance Coverages"
         COLUMN             = 27.8
         ROW                = 4.48
         HEIGHT             = 22.91
         WIDTH              = 127.6
         MAX-HEIGHT         = 22.91
         MAX-WIDTH          = 127.6
         VIRTUAL-HEIGHT     = 22.91
         VIRTUAL-WIDTH      = 127.6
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
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   FRAME-NAME                                                           */
/* BROWSE-TAB COVER-BRW LL_Renewal MAIN-FRAME */
/* SETTINGS FOR FILL-IN POLATM.AnnCvrPrem IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLATM.AnnRIPrem IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       POLATM.AnnRIPrem:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Next IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Previous IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_CancelList IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_CancelList:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Select IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Select:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLATM.Class_Code IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLATM.Cover IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       COVER-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 3.

/* SETTINGS FOR FILL-IN POLATM.Deduct_Min IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT EXP-HELP                            */
/* SETTINGS FOR RADIO-SET POLATM.Deduct_Mode IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN POLATM.Deduct_Pct IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CYShort IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_RatePer IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_PolTotal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_PolTotal:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_TotPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_RiskNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_ShowNotes IN FRAME MAIN-FRAME
   NO-DISPLAY                                                           */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Risks IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLATM.Path_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLATM.Prm_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 3 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-63 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-87 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-88 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-89 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-90 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-EDIT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RECT-EDIT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-SELECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RECT-SELECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLATM.RIComRate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       POLATM.RIComRate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR SELECTION-LIST SEL-COVERS IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SEL-COVERS:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLATM.SI_Amt IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR EDITOR POLATM.SMAData IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       POLATM.SMAData:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE
       POLATM.SMAData:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVER-BRW
/* Query rebuild information for BROWSE COVER-BRW
     _TblList          = "ims.POLATM,ims.PRODTMPL WHERE ims.COVERAGE ...,ims.COVERAGE OF ims.POLATM"
     _Options          = "NO-LOCK"
     _OrdList          = "sna.PRODTMPL.Order|yes"
     _Where[1]         = "POLATM.Pol_SerNo = POLCOM.Pol_SerNo
 AND POLATM.SMA_No = P_SMANo"
     _JoinCode[2]      = "PRODTMPL.Product = POLCOM.Product  AND
PRODTMPL.Str_No = POLCOM.Str_No AND  
PRODTMPL.Cover = POLATM.Cover"
     _FldNameList[1]   > ims.PRODTMPL.Order
"PRODTMPL.Order" "Seq#" ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Subject Assured #1 Coverages" "X(43)" "character" ? ? 4 15 4 ? no ? no no "42.2" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[3]   > ims.POLATM.Cover
"POLATM.Cover" "C o v e r" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[4]   > ims.POLATM.SI_Amt
"POLATM.SI_Amt" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ? no no "16.6" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[5]   > "_<CALC>"
"IF(POLATM.SAR_AMT < 0) THEN (POLATM.SI_AMT) ELSE (POLATM.SAR_AMT)" "Sum @ Risk" ">>>,>>>,>>>,>>>" ? ? ? ? ? ? ? no "Sum @ Risk" no no "16.6" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME POLATM.AnnCvrPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLATM.AnnCvrPrem MAIN-WIN
ON LEAVE OF POLATM.AnnCvrPrem IN FRAME MAIN-FRAME /* Annual Premium */
DO:
   IF LL_Accepted THEN DO:
      ASSIGN LD_Rate = ROUND(DECIMAL(POLATM.AnnCvrPrem:SCREEN-VALUE) * COVERAGE.Rate_Per 
                            / DECIMAL(POLATM.SI_Amt:SCREEN-VALUE),4)
             POLATM.Prm_Rate:SCREEN-VALUE = STRING(LD_Rate, ">>9.9999").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Next MAIN-WIN
ON CHOOSE OF Bn_Next IN FRAME MAIN-FRAME /* Next Subject Matter Assured */
DO:
   IF LI_RiskNo = POLCOM.Nbr_Risks THEN RETURN NO-APPLY.
   ASSIGN LI_RiskNo = LI_RiskNo + 1.
   DISPLAY LI_RiskNo
      WITH FRAME MAIN-FRAME.
   ASSIGN P_SMANo = LI_RiskNo
          COVERAGE.Eng_Desc:LABEL IN BROWSE COVER-BRW = 
               " SUBJECT ASSURED# " + TRIM(STRING(P_SMANO,">>>9")) + " COVERAGES".
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Previous
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Previous MAIN-WIN
ON CHOOSE OF Bn_Previous IN FRAME MAIN-FRAME /* Previous Subject Matter Assured */
DO:
   IF LI_RiskNo = 1 THEN RETURN NO-APPLY.
   ASSIGN LI_RiskNo = LI_RiskNo - 1.
   DISPLAY LI_RiskNo
      WITH FRAME MAIN-FRAME.
   ASSIGN P_SMANo = LI_RiskNo
          COVERAGE.Eng_Desc:LABEL IN BROWSE COVER-BRW = 
               " SUBJECT ASSURED# " + TRIM(STRING(P_SMANO,">>>9")) + " COVERAGES".
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_DelSMA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_DelSMA MAIN-WIN
ON CHOOSE OF Btn_DelSMA IN FRAME MAIN-FRAME /* Delete Subject Assured */
DO:
   RUN DeleteSMA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_NewSMA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_NewSMA MAIN-WIN
ON CHOOSE OF Btn_NewSMA IN FRAME MAIN-FRAME /* New Subject Assured */
DO:
    RUN CreateNewSMA.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Reset MAIN-WIN
ON CHOOSE OF Btn_Reset IN FRAME MAIN-FRAME /* Reset U/writing */
DO:
    RUN ResetUW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
  ASSIGN SEL-COVERS:VISIBLE     = no
         B_Template:SENSITIVE   = yes
         RECT-EDIT:VISIBLE      = no
         B_Select:VISIBLE       = no
         B_Cancel:VISIBLE       = no
         B_Save:VISIBLE         = no
         LL_ShowNotes:SENSITIVE = yes
         POLCOM.OldSystem:SENSITIVE = yes
         COVER-BRW:SENSITIVE    = yes
         B_Done:SENSITIVE       = yes.
   COVER-BRW:REFRESH().
   DISABLE POLATM.SI_Amt      POLATM.Prm_Rate   POLATM.AnnCvrPrem 
           POLATM.Deduct_Mode POLATM.Deduct_Pct POLATM.Deduct_Min 
           POLATM.SMADATA
       WITH FRAME MAIN-FRAME.
  APPLY "ENTRY" TO COVER-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_CancelList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_CancelList MAIN-WIN
ON CHOOSE OF B_CancelList IN FRAME MAIN-FRAME /* Cancel */
DO:
  ASSIGN SEL-COVERS:VISIBLE   = no
         B_Template:SENSITIVE = yes
         B_Select:VISIBLE     = no
         B_CancelList:VISIBLE = no
         COVER-BRW:SENSITIVE  = yes
         RECT-SELECT:VISIBLE  = no
         B_Done:SENSITIVE     = yes.
  RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete Selected Coverage */
DO:
    RUN DeleteCover.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit Process */
DO:
   DEF VAR LD_NewNetPrem AS DEC FORMAT ">>>,>>>,>>9.99<" NO-UNDO.
   IF POLCOM.OldSystem THEN DO:
      ASSIGN LD_NewNetPrem = 0.
      FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
          ASSIGN LD_NewNetPrem = LD_NewNetPrem + POLATM.AnnCvrPrem.
      END.
      IF LD_NewNetPrem <> LD_OldNetPrem THEN DO:
         ASSIGN LL_Work = ?.
         MESSAGE "While Editing this OLD SYSTEM Policy," SKIP
                 "you've Changed the Total Net Premium"  SKIP
                 "From:" LD_OldNetPrem " To:"  LD_NewNetPrem SKIP(1)
                 "Would you like to Commit your Changes?" SKIP(1)
                 "(Answering  NO will Restore OLD Covers)" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
           TITLE "Old System Policy Premium was Changed..."
          UPDATE LL_Work.
         IF LL_Work = ? THEN RETURN NO-APPLY.
         IF NOT LL_Work THEN DO:
            FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo:
                DELETE POLATM.
            END.
            FOR EACH OLD-POLATM:
                CREATE POLATM.
                BUFFER-COPY OLD-POLATM
                         TO     POLATM.
            END.
         END.
         ELSE DO:
            LC_Work = "*** OLD-SYSTEM Policy# " + POLCOM.Product + "/" +
                      TRIM(STRING(POLCOM.Policy_No,">>>>>>>>9")) + 
                      " - Covers Tot.Prem. Changed from: " +
                      TRIM(STRING(LD_OldNetPrem,">>>>>>>>>>>9.999")) + 
                      " To: " + TRIM(STRING(LD_NewNetPrem,">>>>>>>>>>>9.999")) +
                      " ***".
            RUN SysLog IN DQ-LIB1 (LC_Work).
         END.
      END.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit Selected Coverage */
DO:
    RUN EditCover.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
    RUN SaveRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Select MAIN-WIN
ON CHOOSE OF B_Select IN FRAME MAIN-FRAME /* Add Covers */
DO:
    RUN AddCovers.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Template
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Template MAIN-WIN
ON CHOOSE OF B_Template IN FRAME MAIN-FRAME /* Add New Coverages */
DO:
    RUN SelectCovers.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&Scoped-define SELF-NAME COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON CTRL-J OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLATM AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON DELETE-CHARACTER OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLATM AND B_Delete:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON ENTRY OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-COVER-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON INSERT-MODE OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Template:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Template.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLATM AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON RETURN OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE POLATM AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON VALUE-CHANGED OF COVER-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-COVER-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLATM.Deduct_Mode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLATM.Deduct_Mode MAIN-WIN
ON VALUE-CHANGED OF POLATM.Deduct_Mode IN FRAME MAIN-FRAME /* Deductible */
DO:
   CASE {&SELF-NAME}:SCREEN-VALUE:
       WHEN "0" THEN ASSIGN POLATM.Deduct_Pct:SCREEN-VALUE = "0 %"
                            POLATM.Deduct_Min:SCREEN-VALUE = ""
                            POLATM.Deduct_Pct:SENSITIVE    = no
                            POLATM.Deduct_Min:SENSITIVE    = no.
       WHEN "1" THEN ASSIGN POLATM.Deduct_Pct:LABEL = "%Claim"
                            POLATM.Deduct_Pct:SENSITIVE    = yes
                            POLATM.Deduct_Min:SENSITIVE    = yes.
       WHEN "2" THEN ASSIGN POLATM.Deduct_Pct:LABEL = "%SI"
                            POLATM.Deduct_Pct:SENSITIVE    = yes
                            POLATM.Deduct_Min:SENSITIVE    = yes.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Amendment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Amendment MAIN-WIN
ON VALUE-CHANGED OF LL_Amendment IN FRAME MAIN-FRAME /* Amendment */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FleetPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FleetPolicy MAIN-WIN
ON VALUE-CHANGED OF LL_FleetPolicy IN FRAME MAIN-FRAME /* Fleet Member (MAR/99999999) */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Renewal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Renewal MAIN-WIN
ON VALUE-CHANGED OF LL_Renewal IN FRAME MAIN-FRAME /* Renewal */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ShowNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowNotes MAIN-WIN
ON VALUE-CHANGED OF LL_ShowNotes IN FRAME MAIN-FRAME /* Show Notes */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN {&SELF-NAME}:LABEL          = "Hide Notes"
             POLATM.SMAData:VISIBLE      = yes
             POLATM.SMAData:SCREEN-VALUE = ""
             POLATM.SMAData:SENSITIVE    = yes
             POLATM.SMAData:READ-ONLY    = yes
             POLATM.SMAData:TOOLTIP      = COVERAGE.Eng_Desc + " Notes".
      CASE GC_Language:
           WHEN "0" THEN POLATM.SMAData:SCREEN-VALUE = PRODTMPL.NotesEng.
           WHEN "1" THEN POLATM.SMAData:SCREEN-VALUE = (IF PRODTMPL.NotesFrn <> "" 
                                                           THEN PRODTMPL.NotesFrn
                                                           ELSE PRODTMPL.NotesEng).
           WHEN "2" THEN POLATM.SMAData:SCREEN-VALUE = (IF PRODTMPL.NotesArb <> "" 
                                                           THEN PRODTMPL.NotesArb
                                                           ELSE PRODTMPL.NotesEng).
      END CASE.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN {&SELF-NAME}:LABEL     = "Show Notes"
             POLATM.SMAData:TOOLTIP = COVERAGE.Eng_Desc + " Subject Matter Assured".
      DISPLAY POLATM.SMAData.
      ASSIGN  POLATM.SMAData:SENSITIVE = yes
              POLATM.SMAData:READ-ONLY = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem MAIN-WIN
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME MAIN-FRAME /* Old System */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLATM.Prm_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLATM.Prm_Rate MAIN-WIN
ON LEAVE OF POLATM.Prm_Rate IN FRAME MAIN-FRAME /* x Rate/mil */
DO:
   ASSIGN POLATM.AnnCvrPrem:SCREEN-VALUE = 
          STRING(ROUND(DECIMAL(POLATM.SI_Amt:SCREEN-VALUE) *
                       DECIMAL(POLATM.Prm_Rate:SCREEN-VALUE) / COVERAGE.Rate_Per, LI_RoundCY),
                 ">>>,>>>,>>9.99<").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME MAIN-FRAME /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-COVERS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-COVERS MAIN-WIN
ON END-ERROR OF SEL-COVERS IN FRAME MAIN-FRAME
DO:
   APPLY "CHOOSE" TO B_CancelList.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLATM.SI_Amt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLATM.SI_Amt MAIN-WIN
ON ENTRY OF POLATM.SI_Amt IN FRAME MAIN-FRAME /* Sum Insured */
DO:
   IF LL_Accepted THEN DO:   /* Accepted */
      ASSIGN POLATM.Deduct_Min:SCREEN-VALUE = "0"
             POLATM.Deduct_Mode:SCREEN-VALUE = "0"
             POLATM.Deduct_Pct:SCREEN-VALUE = "0 %"
             POLATM.Deduct_Min:SENSITIVE = no
             POLATM.Deduct_Mode:SENSITIVE = no
             POLATM.Deduct_Pct:SENSITIVE = no.
      DISPLAY POLATM.Deduct_Min POLATM.Deduct_Mode POLATM.Deduct_Pct
         WITH FRAME MAIN-FRAME.
   END.
   APPLY "VALUE-CHANGED" TO POLATM.Deduct_Mode.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLATM.SI_Amt MAIN-WIN
ON LEAVE OF POLATM.SI_Amt IN FRAME MAIN-FRAME /* Sum Insured */
DO:
   IF PRODTMPL.Prem_Type = "1" THEN
      ASSIGN POLATM.AnnCvrPrem:SCREEN-VALUE = 
             STRING(ROUND(DECIMAL(POLATM.SI_Amt:SCREEN-VALUE) *
                          DECIMAL(POLATM.Prm_Rate:SCREEN-VALUE) / COVERAGE.Rate_Per,LI_RoundCY),
                    ">>>,>>>,>>9.99<").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLATM.SMAData
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLATM.SMAData MAIN-WIN
ON LEAVE OF POLATM.SMAData IN FRAME MAIN-FRAME /* Descr */
DO:
   IF LENGTH({&SELF-NAME}:SCREEN-VALUE) > {&MAX-CHAR-SIZE} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-CHAR-SIZE},">>,>>9")) +
                  " Characters."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF {&SELF-NAME}:NUM-LINES > {&MAX-NBR-LINES} THEN DO:
      MESSAGE "You Have Exceeded the Maximum Length" SKIP
              "of " + TRIM(STRING({&MAX-NBR-LINES},">>,>>9")) +
                  " Lines."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LL_WORK = {&SELF-NAME}:SET-SELECTION(1,1).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
ASSIGN LD_1CopyLC  = SYSENV.LC_Fxd_Stp
       LC_CCurCode = SYSENV.Budget_Cur
       LL_Accepted = no.
IF POLCOM.Src_of_Bus = "1" THEN
   ASSIGN LI_RoundUp  = 0
          LL_Accepted = yes.
ELSE DO:
  /* insur\GetRound.i POLCOM.Cur_Code LI_RoundUp */
  ASSIGN LI_RoundUP = POLCOM.RoundTo.
END.

RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN P_SMANo       = 1
       LI_RiskNo     = 1
       POLCOM-RECID  = RECID(POLCOM)
       LD_PolTotal   = POLCOM.Net_Premium
       LC_LimCurCode = ENTRY(2,LC_Work)
       LI_Work       = (POLCOM.Policy_Seq MODULO 100)
       LL_Renewal    = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       LL_Proposal   = (POLCOM.Rec_Type = "0")
       LL_Amendment  = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
       LC_Work       = (IF LL_Proposal 
                           THEN (IF LL_Amendment 
                                    THEN "Policy Amendment" 
                                    ELSE (IF LL_Renewal 
                                             THEN "Policy Renewal"
                                             ELSE "New Business Proposal"))
                           ELSE (IF POLCOM.Rec_Type = "1"
                                    THEN "Most Recent Policy"
                                    ELSE "Policy History"))
       LD_CYDate      = (IF LL_Proposal THEN TODAY 
                            ELSE (IF POLCOM.Issued <> ? 
                                     THEN POLCOM.Issued
                                     ELSE POLCOM.Status_Date))
       LD_OldNetPrem  = 0.

IF PRODUCT.Category = "M" AND 
   PRODUCT.Open_Cover THEN DO:
   ASSIGN LL_Amendment  = no
          LL_Renewal    = no
          LD_CYDate     = (IF LL_Proposal THEN TODAY ELSE POLCOM.Issued)
          POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
   IF POLCOM.Policy_Seq = 0 THEN
      LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "").
   ELSE
      LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9")).
END.
ASSIGN MAIN-WIN:TITLE = LC_Work + " Coverages".

IF POLCOM.OldSystem THEN DO:
   {insur\OldSysD.i PX_Action}
   /* We Save Old Records because if the user changes POLATM in a way where
      the Total Net Premium would Change then we need to Restore Old Records */
   FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       ASSIGN LD_OldNetPrem = LD_OldNetPrem + POLATM.AnnCvrPrem.
       CREATE OLD-POLATM.
       BUFFER-COPY     POLATM
                TO OLD-POLATM.
   END.
END.

RUN lib\GetCYRat.p (LD_CYDate, PRODUCT.Cur_Code, OUTPUT LD_LimCurRate).

IF POLCOM.Computation THEN          /* Tax Exempted? */
   ASSIGN LD_TaxRate = 0.
ELSE DO:
   {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_TaxRate}
END.

IF POLCOM.StpExempt  THEN          /* Stamps Exempted? */
   ASSIGN LD_StpRate = 0.
ELSE DO:
   {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StpRate}
END.

ASSIGN LC_FrqList     = PRODSTR.Frq_List
       LC_Product     = PRODUCT.Prod_Desc
       LI_PIN         = PERSONS.PIN
       LC_PINName     = {incl\FullName.i}
       LI_Insured     = POLCOM.InsPIN
       LC_InsuredName = "".

IF LI_Insured = LI_PIN THEN
   LC_InsuredName = LC_PINName.
ELSE DO:
   IF LI_Insured > 0 THEN
      RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
END.

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CurCode = ENTRY(1,LC_Work)
       LC_CYShort = ENTRY(2,LC_Work)
       LI_RoundCY = INTEGER(ENTRY(3,LC_Work)).
RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,  OUTPUT LD_PolCurRate).

/* Control C/Y Rate for U/w Grills Limits */
RUN lib\GetCYDes.p (LC_CCurCode, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CCurShort = ENTRY(2,LC_Work).
RUN lib\GetCYRat.p (LD_CYDate, LC_CCurCode,      OUTPUT LD_CCurRate).

ASSIGN P_Action    = (IF LI_UWLevel = 0 THEN "View" ELSE PX_Action)
       LL_CreateRI = no
       LL_RIStatus = CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo).

IF NOT LL_RIStatus THEN DO:
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       IF CESSION.CessStatus > "0" THEN DO:
          LL_RIStatus = yes.
          LEAVE.
       END.
   END.
END.

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddCovers MAIN-WIN 
PROCEDURE AddCovers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i          AS INT NO-UNDO.
DEF VAR LI_PathSeq AS INT NO-UNDO.
DEF VAR cCover AS CHAR NO-UNDO.
DEF VAR cClass AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN SEL-COVERS:VISIBLE   = no
           B_Template:SENSITIVE = yes
           B_Select:VISIBLE     = no
           B_CancelList:VISIBLE = no
           COVER-BRW:SENSITIVE  = yes
           RECT-SELECT:VISIBLE  = no
           B_Done:SENSITIVE     = yes.
    ADD-COVERS:
    DO TRANSACTION 
       ON ERROR  UNDO ADD-COVERS, RETURN "ERROR"
       ON ENDKEY UNDO ADD-COVERS, RETURN "ERROR"
       ON QUIT   UNDO ADD-COVERS, RETURN "ERROR"
       ON STOP   UNDO ADD-COVERS, RETURN "ERROR":
     DO i = 1 TO NUM-ENTRIES(SEL-COVERS:LIST-ITEMS):
        IF SEL-COVERS:IS-SELECTED(i) THEN DO:
           ASSIGN cCover = ENTRY(i,LC_CoverList)
                  cClass = ENTRY(i,LC_ClassList).
           FIND COVERAGE WHERE COVERAGE.Cover = cCover NO-LOCK NO-ERROR.
           IF NOT AVAILABLE COVERAGE THEN DO:
              UNDO ADD-COVERS, RETURN "ERROR".
           END.

           FIND PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                           AND PRODTMPL.Str_No  = POLCOM.Str_No
                           AND PRODTMPL.Cover   = cCover 
                            NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PRODTMPL THEN DO:
              UNDO ADD-COVERS, RETURN "ERROR".
           END.
           /************ Get R/I Path Logic **************/
           RUN insur\GetRISeq.p (cClass, TODAY, POLCOM.Und_Yr, OUTPUT LI_PathSeq).
           IF RETURN-VALUE <> "" THEN LI_PathSeq = 0.

           CREATE POLATM.
           ASSIGN POLATM.Pol_SerNo     = POLCOM.Pol_SerNo
                  POLATM.SMA_No        = P_SMANO
                  POLATM.Cover         = cCover
                  POLATM.Class_Code    = cClass
                  POLATM.Path_Seq      = LI_PathSeq
                  POLATM.DeductData    = ""
                  POLATM.Prm_Rate      = PRODTMPL.MinRate
                  POLATM.SI_Amt        = (IF PRODTMPL.MinSI_Amt > 0 
                                             THEN ROUND((PRODTMPL.MinSI_Amt * LD_LimCurRate / LD_PolCurRate) + .49,0)
                                             ELSE 0).
           IF PRODTMPL.Prem_Type <> "2" THEN
              POLATM.AnnCvrPrem = ROUND(POLATM.SI_Amt * POLATM.Prm_Rate / 1000,LI_RoundCY).
           ELSE
              IF PRODTMPL.Prem_Type = "2" AND
                 PRODTMPL.FlatPrem  = PRODTMPL.FlatPremMax THEN 
                 POLATM.AnnCvrPrem  = ROUND((PRODTMPL.FlatPrem * LD_LimCurRate / LD_PolCurRate),LI_RoundCY).
           ASSIGN LD_TotPrem = LD_TotPrem + POLATM.AnnCvrPrem.

        END.
     END.
     POLCOM.EndPrem   = "".
    END. /* TRANSACTION */
    DISPLAY LD_TotPrem WITH FRAME MAIN-FRAME.
    RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateNewSMA MAIN-WIN 
PROCEDURE CreateNewSMA :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LL_Work = no.
    MESSAGE "Sure you want to Create a New Subject Matter Assured no." 
                 (POLCOM.Nbr_Risks + 1) "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Creating a New Subject Assured"
     UPDATE LL_WORK.
    IF NOT LL_WORK THEN RETURN "ERROR".
    CREATE-BLOCK:
    DO TRANSACTION 
       ON ERROR  UNDO CREATE-BLOCK, RETURN "ERROR"
       ON ENDKEY UNDO CREATE-BLOCK, RETURN "ERROR"
       ON QUIT   UNDO CREATE-BLOCK, RETURN "ERROR"
       ON STOP   UNDO CREATE-BLOCK, RETURN "ERROR":
       FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID 
                   EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN DO:
          MESSAGE "Record Locked by another user" SKIP
                  "Please Try Later."
             VIEW-AS ALERT-BOX INFORMATION.
          UNDO CREATE-BLOCK, RETURN "ERROR".
       END.

       ASSIGN POLCOM.Nbr_Risks = POLCOM.Nbr_Risks + 1
              POLCOM.EndPrem   = ""
              LI_RiskNo        = POLCOM.Nbr_Risks.
       DISPLAY LI_RiskNo POLCOM.Nbr_Risks
          WITH FRAME MAIN-FRAME.

       FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
       ASSIGN LC_Work = "*** CREATED NEW SMA# " + TRIM(STRING(POLCOM.Nbr_Risks, ">>>9"))  + 
                        " - Proposal# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  +
                        " Policy# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                        "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                        " Serial# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).
       RUN SYSLOG IN DQ-LIB1 (LC_Work).
       ASSIGN P_SMANo = LI_RiskNo
              Btn_NewSMA:TOOLTIP = "Create Subject Matter Assured# " + 
                                   TRIM(STRING(POLCOM.Nbr_Risks + 1, ">>>9"))
              Btn_DelSMA:TOOLTIP = "Delete Subject Matter Assured# " + 
                                   TRIM(STRING(POLCOM.Nbr_Risks, ">>>9"))
              COVERAGE.Eng_Desc:LABEL IN BROWSE COVER-BRW = 
                   " SUBJECT ASSURED# " + TRIM(STRING(P_SMANO,">>>9"))  + " COVERAGES".
       RUN OpenQuery.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteCover MAIN-WIN 
PROCEDURE DeleteCover :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    FIND POLATM WHERE RECID(POLATM) = POLATM-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF AVAILABLE POLATM THEN DO:
       ASSIGN LD_TotPrem  = LD_TotPrem  - POLATM.AnnCvrPrem
              LD_PolTotal = LD_PolTotal - POLATM.AnnCvrPrem
              LC_Work = "*** Cover: " + POLATM.Cover +
                        " DELETED From Proposal# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  + 
                        " Policy# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                        "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                        " Serial# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).
       DELETE POLATM.
       DISPLAY LD_TotPrem LD_PolTotal
          WITH FRAME MAIN-FRAME.
       FIND POLATM WHERE RECID(POLATM) = POLATM-RECID NO-LOCK NO-ERROR.
       RUN SYSLOG IN DQ-LIB1 (LC_Work).
       RUN OpenQuery.
    END.
    ELSE DO:
       MESSAGE "Coverage Record Locked by Another User," SKIP
               "         Please Try sometimes Later."
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteSMA MAIN-WIN 
PROCEDURE DeleteSMA :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    LL_Work = no.
    MESSAGE "Sure you want to DELETE Subject Matter Assured no." LI_RiskNo "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Deleting Subject Assured"
     UPDATE LL_WORK.
    IF NOT LL_WORK THEN RETURN "ERROR".
    DELETE-BLOCK:
    DO TRANSACTION 
       ON ERROR  UNDO DELETE-BLOCK, RETURN "ERROR"
       ON ENDKEY UNDO DELETE-BLOCK, RETURN "ERROR"
       ON QUIT   UNDO DELETE-BLOCK, RETURN "ERROR"
       ON STOP   UNDO DELETE-BLOCK, RETURN "ERROR":
       FOR EACH POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                         AND POLSMA.SMA_No    = LI_RiskNo:
           DELETE POLSMA.
       END.
       FOR EACH POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo
                           AND POLSDATA.SMA_No = LI_RiskNo:
           DELETE POLSDATA.
       END.
       FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                         AND POLATM.SMA_No    = LI_RiskNo:
           ASSIGN LD_PolTotal = LD_PolTotal - POLATM.AnnCvrPrem.
           DELETE POLATM.
       END.
       FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID 
                   EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN DO:
          MESSAGE "Record Locked by another user" SKIP
                  "Please Try Later."
             VIEW-AS ALERT-BOX INFORMATION.
           UNDO DELETE-BLOCK, RETURN "ERROR".
       END.

       ASSIGN POLCOM.Nbr_Risks = POLCOM.Nbr_Risks - 1
              POLCOM.EndPrem   = ""
              LI_RiskNo        = LI_RiskNo - 1.
       DISPLAY LI_RiskNo POLCOM.Nbr_Risks LD_PolTotal
          WITH FRAME MAIN-FRAME.

       FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
       ASSIGN LC_Work = "*** DELETED SMA# " + TRIM(STRING(LI_RiskNo, ">>>9"))  + 
                        " - Proposal# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  +
                        " Policy# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                        "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                        " Serial# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).
       RUN SYSLOG IN DQ-LIB1 (LC_Work).
       ASSIGN P_SMANo = LI_RiskNo
              Btn_NewSMA:TOOLTIP = "Create Subject Matter Assured# " + 
                                   TRIM(STRING(POLCOM.Nbr_Risks + 1, ">>>9"))
              Btn_DelSMA:TOOLTIP = "Delete Subject Matter Assured# " + 
                                   TRIM(STRING(POLCOM.Nbr_Risks, ">>>9"))
              COVERAGE.Eng_Desc:LABEL IN BROWSE COVER-BRW = 
                   " SUBJECT ASSURED# " + TRIM(STRING(P_SMANO,">>>9")) + " COVERAGES".
       RUN OpenQuery.
    END.
END.
RETURN "".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditCover MAIN-WIN 
PROCEDURE EditCover :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
      DISABLE B_Done B_Template B_Edit B_Delete LL_ShowNotes.
      ASSIGN COVER-BRW:SENSITIVE  = no
             LL_ShowNotes:VISIBLE = no
             POLCOM.OldSystem:SENSITIVE = no
             RECT-EDIT:VISIBLE    = yes.
      DISPLAY POLATM.SI_Amt         
              POLATM.Prm_Rate       WHEN PRODTMPL.Prem_Type <> "2" OR LL_Accepted
              POLATM.AnnCvrPrem     WHEN PRODTMPL.Prem_Type =  "2" OR LL_Accepted
              POLATM.Deduct_Mode POLATM.Deduct_Pct POLATM.Deduct_Min
              POLATM.SMAData
         WITH FRAME MAIN-FRAME.
      ENABLE  POLATM.SI_Amt         
              POLATM.Prm_Rate       WHEN PRODTMPL.Prem_Type <> "2" OR LL_Accepted
              POLATM.AnnCvrPrem     WHEN PRODTMPL.Prem_Type =  "2" OR LL_Accepted
              POLATM.Deduct_Mode POLATM.Deduct_Pct POLATM.Deduct_Min
              POLATM.SMAData
              B_Save
              B_Cancel.
      ASSIGN POLATM.SMAData:READ-ONLY = no.
      APPLY "ENTRY" TO POLATM.SI_Amt.
END.
RETURN "".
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
  DISPLAY LI_RiskNo LL_Amendment LC_CurCode LL_Renewal LC_CYShort LC_RatePer 
          LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName LD_TotPrem 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLATM THEN 
    DISPLAY POLATM.SI_Amt POLATM.Prm_Rate POLATM.AnnCvrPrem POLATM.Deduct_Mode 
          POLATM.Deduct_Pct POLATM.Deduct_Min POLATM.Cover POLATM.Class_Code 
          POLATM.Path_Seq 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Nbr_Risks POLCOM.Src_of_Bus 
          POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal 
          POLCOM.Inception POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Template POLCOM.Rec_Type POLCOM.OldSystem B_Edit B_Delete B_Done 
         POLCOM.Src_of_Bus LL_Amendment LL_Renewal COVER-BRW Btn_Reset 
         Btn_NewSMA Btn_DelSMA LL_ShowNotes 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
   Purpose: 
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotPrem = 0.
   FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                     AND POLATM.SMA_No    = P_SMANO NO-LOCK:
       LD_TotPrem = LD_TotPrem + POLATM.AnnCvrPrem.
   END.

   OPEN QUERY COVER-BRW
        FOR EACH POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                            AND POLATM.SMA_No    = P_SMANo NO-LOCK,
            EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product  
                            AND PRODTMPL.Str_No  = POLCOM.Str_No 
                            AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK,
            EACH COVERAGE OF POLATM NO-LOCK
          BY PRODTMPL.Order.

   IF AVAILABLE POLATM THEN DO:
      GET FIRST COVER-BRW.
      REPOSITION COVER-BRW TO RECID RECID(POLATM) NO-ERROR.
      LI_Work = COVER-BRW:GET-REPOSITIONED-ROW().
      COVER-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
   END.
   IF POLCOM.Nbr_Risks = 1 THEN
      ASSIGN COVER-BRW:TOOLTIP = ""
             COVER-BRW:HELP    = "Defined Coverages".
   ELSE
      ASSIGN COVER-BRW:TOOLTIP = "Risk No. " + TRIM(STRING(P_SMANO,">>>>>9")) + " Insurance Coverages"
             COVER-BRW:HELP    = COVER-BRW:TOOLTIP.
   DISPLAY LD_TotPrem
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO COVER-BRW.
   APPLY "VALUE-CHANGED" TO COVER-BRW.  
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-COVER-BRW MAIN-WIN 
PROCEDURE OVC-COVER-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE POLATM THEN DO WITH FRAME MAIN-FRAME:
       ASSIGN LL_CreateRI               = yes
              Bn_Previous:SENSITIVE     = (POLATM.SMA_No > 1)
              Bn_Next:SENSITIVE         = (POLATM.SMA_No < POLCOM.Nbr_Risks)
              LL_ShowNotes              = no
              LL_ShowNotes:SCREEN-VALUE = "no"
              LL_ShowNotes:VISIBLE      = yes
              LL_ShowNotes:SENSITIVE    = yes
              LL_ShowNotes:LABEL        = "Show Notes"
              POLATM-RECID         = RECID(POLATM)
              LL_Work              = (P_Action <> "View")
              Btn_Reset:SENSITIVE  = LL_Work AND LL_RIStatus AND LL_3UWMember
              B_Delete:SENSITIVE   = LL_Work AND NOT LL_RIStatus 
              Btn_NewSMA:SENSITIVE = LL_Work AND PRODUCT.Mutliple_Risks AND NOT LL_RIStatus
              Btn_DelSMA:SENSITIVE = LL_Work AND LI_RiskNo = POLCOM.Nbr_Risks
                                             AND NOT LL_RIStatus AND LI_RiskNo > 1
              B_Edit:SENSITIVE     = LL_Work AND NOT LL_RIStatus
              LD_TotPrem:LABEL     = (IF PRODUCT.WholePeriod 
                                         THEN "Period Premium"
                                         ELSE "Annual Premium").
       IF PRODTMPL.RatePer = "P" THEN
          ASSIGN LC_RatePer = "/Period"
                 POLATM.AnnCvrPrem:LABEL = "Period Premium".
       ELSE
          ASSIGN LC_RatePer = "/Annum"
                 POLATM.AnnCvrPrem:LABEL = "Annual Premium".
       ASSIGN POLATM.Deduct_Pct:LABEL = (IF POLATM.Deduct_Mode = "2" 
                                            THEN "%SI" ELSE "%Claim").
       DISPLAY POLATM.Cover          POLATM.Class_Code   POLATM.Path_Seq 
               POLATM.SI_Amt         POLATM.Prm_Rate     LC_RatePer      
               POLATM.AnnCvrPrem     POLATM.SMAData
               POLATM.Deduct_Mode    POLATM.Deduct_Pct POLATM.Deduct_Min
               POLATM.AnnRIPrem WHEN (GL_Develop OR POLATM.AnnRIPrem > 0)
               POLATM.RIComRate WHEN GL_Develop.
       ASSIGN POLATM.Prm_Rate:VISIBLE  = (PRODTMPL.Prem_Type <> "2")
              LC_RatePer     :VISIBLE  = POLATM.Prm_Rate:VISIBLE
              POLATM.SMAData:TOOLTIP   = COVERAGE.Eng_Desc + " Subject Matter Assured"
              POLATM.SMAData:SENSITIVE = yes
              POLATM.SMAData:READ-ONLY = yes.
    END.
    ELSE DO:
       ASSIGN B_Edit:SENSITIVE     = no
              B_Delete:SENSITIVE   = no
              Bn_Previous:SENSITIVE = (PRODUCT.Mutliple_Risks) AND POLCOM.Nbr_Risks > 1
              Bn_Next:SENSITIVE     = no 
              LL_Work              = (P_Action <> "View")
              Btn_NewSMA:SENSITIVE = LL_Work AND NOT LL_RIStatus 
              Btn_DelSMA:SENSITIVE = LL_Work AND LI_RiskNo > 1 AND NOT LL_RIStatus.
       HIDE POLATM.AnnCvrPrem POLATM.Class_Code  POLATM.Cover 
            POLATM.Path_Seq    POLATM.SI_Amt      POLATM.Prm_Rate    LC_RatePer
            POLATM.Deduct_Mode POLATM.Deduct_Pct  POLATM.Deduct_Min
            POLATM.SMAData      LL_ShowNotes POLATM.AnnRIPrem POLATM.RIComRate .
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetUW MAIN-WIN 
PROCEDURE ResetUW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

    LL_Work = no.
    MESSAGE "This allows you to Modify Coverages, but" SKIP
            "it will Delete the  Risk Evaluation data, plus" SKIP
            "All Reinsurance Cessions including Facultative."    SKIP(1)
            "          Are you sure you want to Proceed?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Resetting Underwriting Data"
     UPDATE LL_WORK.
    IF NOT LL_WORK THEN RETURN "ERROR".
    RESET-BLOCK:
    DO TRANSACTION 
       ON ERROR  UNDO RESET-BLOCK, RETURN "ERROR"
       ON ENDKEY UNDO RESET-BLOCK, RETURN "ERROR"
       ON QUIT   UNDO RESET-BLOCK, RETURN "ERROR"
       ON STOP   UNDO RESET-BLOCK, RETURN "ERROR":
       ASSIGN LL_RIStatus      = no
              POLCOM.Fac_Share = 0
              POLCOM.UW_Eval   = 1
              POLCOM.EndPrem   = "".
       FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                          AND CESSION.Policy_No = POLCOM.Policy_No
                          AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo:
           DELETE CESSION.
       END.
       FOR EACH FACESS  WHERE FACESS.Pol_SerNo  = POLCOM.Pol_SerNo:
           DELETE FACESS.
       END.
       ASSIGN LC_Work = "*** Reset U/W of Proposal# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  + 
                        " Policy# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                        "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                        " Serial# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).
       RUN SYSLOG IN DQ-LIB1 (LC_Work).
    END.
    APPLY "ENTRY" TO COVER-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord MAIN-WIN 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    FIND POLATM WHERE RECID(POLATM) = POLATM-RECID EXCLUSIVE-LOCK NO-ERROR.
    IF NOT AVAILABLE POLATM THEN DO:
       RETURN "ERROR".
    END.
    IF PRODTMPL.Prem_Type <> "2" THEN DO:
       IF NOT LL_Accepted THEN 
          ASSIGN POLATM.AnnCvrPrem:SCREEN-VALUE = 
                 STRING(ROUND(DECIMAL(POLATM.SI_Amt:SCREEN-VALUE) *
                              DECIMAL(POLATM.Prm_Rate:SCREEN-VALUE) / 1000,LI_RoundCY),
                        ">>>,>>>,>>9.99<").
    END. 
    ASSIGN LD_TotPrem  = LD_TotPrem  - POLATM.AnnCvrPrem
           LD_PolTotal = LD_PolTotal - POLATM.AnnCvrPrem
           {&LIST-3}
           POLATM.Ann_Premium = POLATM.AnnCvrPrem
           LD_TotPrem  = LD_TotPrem  + POLATM.AnnCvrPrem
           LD_PolTotal = LD_PolTotal + POLATM.AnnCvrPrem
           RECT-EDIT:VISIBLE = no
           SEL-COVERS:VISIBLE = no
           B_Template:SENSITIVE = yes
           B_Cancel:VISIBLE = no
           B_Save:VISIBLE = no
           COVER-BRW:SENSITIVE = yes
           B_Done:SENSITIVE = yes
           LL_Work = COVER-BRW:REFRESH()
           POLCOM.EndPrem = "".
    FIND POLATM WHERE RECID(POLATM) = POLATM-RECID NO-LOCK NO-ERROR.
    RUN ValidateCover.

    DISABLE POLATM.SI_Amt      POLATM.Prm_Rate    POLATM.AnnCvrPrem 
            POLATM.Deduct_Min POLATM.Deduct_Pct POLATM.Deduct_Mode 
            POLATM.SMAData
       WITH FRAME MAIN-FRAME.
    DISPLAY LD_TotPrem
            LD_PolTotal
       WITH FRAME MAIN-FRAME.
    APPLY "ENTRY" TO COVER-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectCovers MAIN-WIN 
PROCEDURE SelectCovers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_WORK      = ""
           LC_CoverList = ""
           LC_ClassList = "".
    CLOSE QUERY COVER-BRW.
    FOR EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                        AND PRODTMPL.Str_No  = POLCOM.Str_No 
                        AND PRODTMPL.RecStatus NO-LOCK,
        EACH COVERAGE OF PRODTMPL NO-LOCK
          BY PRODTMPL.Order:
        FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                      AND POLATM.SMA_No    = P_SMANO
                      AND POLATM.Cover     = PRODTMPL.Cover NO-LOCK NO-ERROR.
        IF NOT AVAILABLE POLATM THEN DO:
           ASSIGN LC_WORK = LC_WORK + ",- " +
                            REPLACE(COVERAGE.Eng_Desc,",", " ") +
                            " (" + PRODTMPL.Order + ")"
                  LC_CoverList = LC_CoverList + "," + PRODTMPL.Cover
                  LC_ClassList = LC_ClassList + "," + PRODTMPL.Class_Code.
        END.
    END.
    IF LC_WORK = "" THEN DO:
       MESSAGE "All Coverages were Added - No more to Add!"
          VIEW-AS ALERT-BOX INFORMATION.
       RUN OpenQuery.
       RETURN "ERROR".
    END.

    ASSIGN SEL-COVERS:LIST-ITEMS = SUBSTR(LC_WORK,2)
           SEL-COVERS = ENTRY(1,SEL-COVERS:LIST-ITEMS)
           LC_CoverList = SUBSTR(LC_CoverList,2)
           LC_ClassList = SUBSTR(LC_ClassList,2)
           SEL-COVERS:VISIBLE     = yes
           SEL-COVERS:SENSITIVE   = yes
           B_CancelList:VISIBLE   = yes
           B_CancelList:SENSITIVE = yes
           B_Template:SENSITIVE   = no
           RECT-SELECT:VISIBLE    = yes
           B_Select:VISIBLE       = (P_Action <> "View") AND NOT LL_RIStatus
           B_Select:SENSITIVE     = (P_Action <> "View") AND NOT LL_RIStatus
           COVER-BRW:SENSITIVE    = no
           B_Done:SENSITIVE       = no
           B_Delete:SENSITIVE     = no
           B_Edit:SENSITIVE       = no
           LL_ShowNotes:VISIBLE   = no.
    APPLY "ENTRY" TO SEL-COVERS.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_WORK = B_Save:MOVE-AFTER(POLATM.SMAData:HANDLE)
          LL_WORK = B_Cancel:MOVE-AFTER(B_Save:HANDLE).
   IF /*PRODUCT.Mutliple_Risks AND */
      POLCOM.Nbr_Risks > 1 THEN DO:
      ASSIGN Bn_Next:SENSITIVE = yes 
             Bn_Previous:SENSITIVE = yes
             LD_TotPrem:TOOLTIP = "Subject Assured Total Net Premium".
      DISPLAY LD_PolTotal
         WITH FRAME MAIN-FRAME.
   END.
   ELSE
      ASSIGN Bn_Next:VISIBLE = no 
             Bn_Previous:VISIBLE = no
             LD_TotPrem:TOOLTIP = "All Coverages Net Premium".
   ASSIGN Btn_NewSMA:TOOLTIP = "Create Subject Matter Assured# " + 
                               TRIM(STRING(POLCOM.Nbr_Risks + 1, ">>>9"))
          Btn_DelSMA:TOOLTIP = "Delete Subject Matter Assured# " + 
                               TRIM(STRING(POLCOM.Nbr_Risks, ">>>9"))
          Btn_NewSMA:SENSITIVE = no
          Btn_DelSMA:SENSITIVE = NO.
   POLATM.Deduct_Mode:DISABLE("See Details").

   IF POLCOM.Nbr_Risks > 1 /*PRODUCT.Mutliple_Risks*/ THEN
      ASSIGN COVERAGE.Eng_Desc:LABEL IN BROWSE COVER-BRW = 
               " SUBJECT ASSURED# 1 COVERAGES".
   ELSE
      ASSIGN COVERAGE.Eng_Desc:LABEL IN BROWSE COVER-BRW = 
               " INSURANCE COVERAGES".

   IF lFleetMbr THEN DO:
      ASSIGN LL_FleetPolicy:LABEL = "Fleet Member (" + cFleetMain + ")"
             LL_FleetPolicy = yes.
      DISPLAY LL_FleetPolicy.
      ENABLE LL_FleetPolicy.

      FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                      AND FLEETDET.Product  = POLCOM.Product
                      AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETDET THEN DO:
         MESSAGE "Could Not Find Fleet Policy Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = INTEGER(cFleetStr)
                      AND FLEETPOL.FleetSeq = FLEETDET.FleetSeq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN DO:
         MESSAGE "Could Not Find MAIN Fleet Policy Record:" cFleetStr "/" STRING(FLEETDET.FleetSeq,"9999") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF FLEETPOL.BAProduct THEN
         LL_FleetPolicy:LABEL = "BancAssurance (" + cFleetMain + ")".
   END.
   ELSE DO:
      IF lMainFleet THEN DO:
         ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy"
                LL_FleetPolicy = yes.
         DISPLAY LL_FleetPolicy.
         ENABLE LL_FleetPolicy.
         FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo
                         AND FLEETPOL.FleetSeq  = 1 /*POLCOM.Str_No*/ NO-LOCK NO-ERROR.
         IF NOT AVAILABLE FLEETPOL THEN DO:
            MESSAGE "Could Not Find MAIN Fleet Policy Record:" POLCOM.Pol_SerNo 
                /*"/" STRING(POLCOM.Str_No,"9999")*/ SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         IF FLEETPOL.BAProduct THEN
            LL_FleetPolicy:LABEL = "BancAssurance Mother Policy".
      END.
   END.
   /*
   IF NOT GL_Develop OR
      GC_UserID <> "Nabil" THEN DO:
      POLATM.SI_AMT:READ-ONLY IN BROWSE COVER-BRW = yes.
   END.
   */
   RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateCover MAIN-WIN 
PROCEDURE ValidateCover :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_Errors        AS   CHAR NO-UNDO.
DEF VAR LI_Errors        AS   INT  NO-UNDO.
DEF VAR LD_LimSIAmt      LIKE POLATM.SI_Amt      NO-UNDO.
DEF VAR LD_LimPrem       LIKE POLATM.AnnCvrPrem  NO-UNDO.

ASSIGN LC_Errors   = ""
       LI_Errors   = 0
       LD_LimSIAmt = ROUND((POLATM.SI_Amt * LD_PolCurRate / LD_LimCurRate) + .49,0).
/*
IF LI_Errors > 0 THEN DO:
   MESSAGE LC_Errors
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

