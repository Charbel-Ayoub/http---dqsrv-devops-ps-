&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolEval.w
 Description: 1st and 2nd U/writers Risk Evaluation.
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLEVAL
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/*
&SCOPED-DEFINE MAIN-BROWSE      CESSION-BRW
&SCOPED-DEFINE CHILD-TABLE      CESSION */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE PRE-RUN          SetButtons
&SCOPED-DEFINE B-CANCEL         yes
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */

{incl\TM-InitX.i}
{incl\GetProg.i}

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
 DEF VAR LL_2UWMember  AS LOG  INIT no  NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT no  NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 2   NO-UNDO.
 DEF VAR lMainFleet AS LOG NO-UNDO.
 DEF VAR lFleetMbr AS LOG NO-UNDO.
 DEF VAR cFleetMain AS CHAR NO-UNDO.
 DEF VAR cFleetStr AS CHAR NO-UNDO.
 DEF VAR iFleetStrNo AS INT NO-UNDO.
 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEF VAR PX_Action     AS CHAR INIT "Edit" NO-UNDO.
 FIND LAST POLCOM WHERE POLCOM.Rec_Type = "0"
                    AND POLCOM.Product = "MAR" NO-ERROR.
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

DEF VAR P_Action      AS CHAR  NO-UNDO.
DEF VAR LL_Proposal   AS LOG   NO-UNDO.
DEF VAR CESSION-RECID AS RECID NO-UNDO.
DEF VAR LC_Risk_ID    AS CHAR  NO-UNDO.
DEF VAR LI_UW_Eval    AS INT   NO-UNDO.
DEF VAR LI_UW_Ret     AS INT   NO-UNDO.    
DEF VAR LC_SAR_Base   AS CHAR  NO-UNDO.
DEF VAR LD_PolCurRate AS DEC   NO-UNDO.
DEF VAR LD_LimCurRate AS DEC   NO-UNDO.
DEF VAR LD_CYConvRate AS DEC   NO-UNDO.
DEF VAR LD_CYDate     AS DATE  NO-UNDO.
DEF VAR LH_Widget     AS WIDGET-HANDLE NO-UNDO.

DEF VAR LC_Program    AS CHAR  NO-UNDO.

DEF BUFFER B-POLCOM   FOR POLCOM.
DEF BUFFER B-CESSION  FOR CESSION.
DEF BUFFER B-FACESS   FOR FACESS.

DEF VAR LL_AccumPIN   AS LOG  NO-UNDO.
DEF VAR LC_AccumList  AS CHAR NO-UNDO.

DEF VAR LC_SrcOfBus   AS CHAR NO-UNDO.
DEF VAR LD_FacSAR     AS DEC  NO-UNDO.
DEF VAR LD_FacPct     AS DEC  NO-UNDO.
DEF VAR LD_S1Pct      AS DEC  NO-UNDO.
DEF VAR LD_S2Pct      AS DEC  NO-UNDO.
DEF VAR LD_S3Pct      AS DEC  NO-UNDO.
DEF VAR LD_SXPct      AS DEC  NO-UNDO.
DEF VAR LD_F1Pct      AS DEC  NO-UNDO.
DEF VAR LD_F2Pct      AS DEC  NO-UNDO.
DEF VAR LD_F3Pct      AS DEC  NO-UNDO.
DEF VAR LD_FXPct      AS DEC  NO-UNDO.
DEF VAR cRIDistr AS CHAR NO-UNDO.
DEF VAR cAccumProg AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CESSION-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CESSION CLOFBUS PRODRI

/* Definitions for BROWSE CESSION-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-CESSION-BRW PRODRI.OrderNo ~
(CESSION.Class_Code +  "-"  +  STRING (CESSION.Path_Seq,"999")) ~
CLOFBUS.Class_Desc CESSION.CSerNo CESSION.Risk_No CESSION.Sum_at_Risk 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CESSION-BRW 
&Scoped-define QUERY-STRING-CESSION-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = POLCOM.Product ~
 AND CESSION.Policy_No = POLCOM.Policy_No ~
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK, ~
      EACH CLOFBUS OF CESSION NO-LOCK, ~
      EACH PRODRI OF CESSION NO-LOCK ~
    BY PRODRI.OrderNo
&Scoped-define OPEN-QUERY-CESSION-BRW OPEN QUERY CESSION-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = POLCOM.Product ~
 AND CESSION.Policy_No = POLCOM.Policy_No ~
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK, ~
      EACH CLOFBUS OF CESSION NO-LOCK, ~
      EACH PRODRI OF CESSION NO-LOCK ~
    BY PRODRI.OrderNo.
&Scoped-define TABLES-IN-QUERY-CESSION-BRW CESSION CLOFBUS PRODRI
&Scoped-define FIRST-TABLE-IN-QUERY-CESSION-BRW CESSION
&Scoped-define SECOND-TABLE-IN-QUERY-CESSION-BRW CLOFBUS
&Scoped-define THIRD-TABLE-IN-QUERY-CESSION-BRW PRODRI


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS B_Edit B_Reports LL_Amendment LL_Renewal ~
B_Help B_Done CESSION-BRW LL_ProductExcluded LL_TTYExcluded LL_SendTo2nd ~
LL_SendTo3rd 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
CESSION.UW_Ret POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product ~
POLCOM.Proposal POLCOM.Inception POLCOM.Expiry POLCOM.Endors_No ~
POLCOM.EndInception 
&Scoped-define DISPLAYED-TABLES POLCOM CESSION
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE CESSION
&Scoped-Define DISPLAYED-OBJECTS LL_Amendment LL_Renewal LL_ProductExcluded ~
LL_TTYExcluded LL_SendTo2nd LL_SendTo3rd LC_Status LI_Risk_No LC_RiskNo ~
LI_UwLvl LC_Remarks LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName ~
LC_CurCode FILL-IN-8 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Status LI_Risk_No LC_RiskNo LI_UwLvl LC_Remarks 
&Scoped-define List-3 LI_Risk_No 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Save 
     LABEL "Save":L 
     SIZE 12.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Cancel 
     LABEL "Cancel":L 
     SIZE 12.6 BY 1.14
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
     IMAGE-INSENSITIVE FILE "icons/edit_h":U NO-FOCUS
     LABEL "Edit Selected Risk":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U NO-FOCUS
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LC_Remarks AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 88 BY 2.71
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE FILL-IN-8 AS CHARACTER FORMAT " X(256)":U INITIAL " R/I Cession(s)" 
      VIEW-AS TEXT 
     SIZE 15.2 BY .76
     BGCOLOR 0 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 31.6 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 54.6 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LimCurCode AS CHARACTER FORMAT "X(4)":U 
     LABEL "Sum at Risk in" 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 59 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 59 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RiskNo AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 69.6 BY 1 TOOLTIP "Risk Category Description"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 30.4 BY 1.38 TOOLTIP "Cession Status"
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_AccumSAR AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     LABEL "Sum @ Risk" 
     VIEW-AS FILL-IN 
     SIZE 23.4 BY 1 TOOLTIP "Accumulation Sum @ Risk in Policy C/Y"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_SumAtRisk AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1 TOOLTIP "Policy Sum @ Risk"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Risk_No AS INTEGER FORMAT ">>>9" INITIAL 0 
     LABEL "Risk No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.2 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_UwLvl AS INTEGER FORMAT ">":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 4 BY 1 TOOLTIP "u/w Level"
     BGCOLOR 7 FGCOLOR 8  NO-UNDO.

DEFINE RECTANGLE EDIT-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 30.2 BY 1.86
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-100
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.6 BY 2.71.

DEFINE RECTANGLE RECT-60
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.4 BY 1.76.

DEFINE RECTANGLE RECT-98
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.4 BY 2.14.

DEFINE RECTANGLE RECT-99
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.6 BY 4.19.

DEFINE VARIABLE LL_Accumulation AS LOGICAL INITIAL no 
     LABEL "Accumulation":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY 1
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.4 BY .62
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 50.4 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_ProductExcluded AS LOGICAL INITIAL no 
     LABEL "Violates Product Strategy":L 
     VIEW-AS TOGGLE-BOX
     SIZE 28 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.8 BY .62
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SendTo2nd AS LOGICAL INITIAL no 
     LABEL "Send to 2nd U/writer":L 
     VIEW-AS TOGGLE-BOX
     SIZE 24 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_SendTo3rd AS LOGICAL INITIAL no 
     LABEL "Send to  3rd U/writer":L 
     VIEW-AS TOGGLE-BOX
     SIZE 24 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_TTYExcluded AS LOGICAL INITIAL no 
     LABEL "Excluded from Treaty":L 
     VIEW-AS TOGGLE-BOX
     SIZE 24 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CESSION-BRW FOR 
      CESSION, 
      CLOFBUS, 
      PRODRI SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CESSION-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CESSION-BRW MAIN-WIN _STRUCTURED
  QUERY CESSION-BRW NO-LOCK DISPLAY
      PRODRI.OrderNo COLUMN-LABEL " No" FORMAT "9":U COLUMN-FGCOLOR 4
      (CESSION.Class_Code +  "-"  +  STRING (CESSION.Path_Seq,"999")) COLUMN-LABEL "R/I Path" FORMAT "X(10)":U
            COLUMN-FGCOLOR 4
      CLOFBUS.Class_Desc COLUMN-LABEL "Class of Business" FORMAT "X(35)":U
            WIDTH 33 COLUMN-FONT 4
      CESSION.CSerNo FORMAT ">>>>>>>>9":U
      CESSION.Risk_No COLUMN-LABEL "Risk#" FORMAT ">>>>":U
      CESSION.Sum_at_Risk FORMAT ">>>,>>>,>>>,>>9":U WIDTH 16.4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 88 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Edit AT ROW 6.43 COL 95.4 HELP
          "Modify Cession Information"
     B_Reports AT ROW 6.43 COL 106.4 HELP
          "Generate Reports"
     POLCOM.Rec_Type AT ROW 1.33 COL 81.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.6 BY 3.57
          FGCOLOR 1 FONT 4
     LL_Amendment AT ROW 3.24 COL 64.4 HELP
          "Amendment?"
     LL_FleetPolicy AT ROW 3.86 COL 11.8
     LL_Renewal AT ROW 4 COL 64.4 HELP
          "Renewal?"
     POLCOM.Src_of_Bus AT ROW 5.67 COL 81 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.2 BY 2.05 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     B_Help AT ROW 6.43 COL 111.8 HELP
          "Get Help on R/I Cessions"
     B_Done AT ROW 6.43 COL 117.6 HELP
          "Done"
     CESSION-BRW AT ROW 8.05 COL 1.8 HELP
          "Policy Reinsurance Cessions"
     LL_ProductExcluded AT ROW 8.86 COL 94.6 HELP
          "You cannot change this setting"
     LL_TTYExcluded AT ROW 9.95 COL 94.6 HELP
          "You cannot change this setting"
     LL_SendTo2nd AT ROW 11.05 COL 94.6 HELP
          "You cannot change this setting"
     LL_SendTo3rd AT ROW 12.14 COL 94.6 HELP
          "You cannot change this setting"
     LC_Status AT ROW 14.43 COL 91.8 NO-LABEL
     LI_Risk_No AT ROW 16.05 COL 9.2 COLON-ALIGNED HELP
          "Risk No." AUTO-RETURN 
     LC_RiskNo AT ROW 16.05 COL 20.2 NO-LABEL
     CESSION.UW_Ret AT ROW 16.05 COL 106 COLON-ALIGNED
          LABEL "Q/S Retention"
          VIEW-AS FILL-IN 
          SIZE 9.6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     LI_UwLvl AT ROW 16.05 COL 116.4 COLON-ALIGNED NO-LABEL
     LC_Remarks AT ROW 17.86 COL 1.8 NO-LABEL
     Btn_Save AT ROW 18.14 COL 93.2 HELP
          "Save Record"
     B_Cancel AT ROW 18.14 COL 107.6 HELP
          "Cancel Modifications"
     LL_Accumulation AT ROW 20.71 COL 1.8 HELP
          "You Cannot Change this Setting"
     LD_AccumSAR AT ROW 20.71 COL 37.2 COLON-ALIGNED
     LC_LimCurCode AT ROW 20.71 COL 87.4 COLON-ALIGNED
     LD_SumAtRisk AT ROW 20.71 COL 99 COLON-ALIGNED NO-LABEL
     LI_PIN AT ROW 1.14 COL 5.6 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 21 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 101.6 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 114.8 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.81 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.81 COL 21 NO-LABEL
     POLCOM.Proposal AT ROW 1.81 COL 107 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.48 COL 10 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 25.4 NO-LABEL
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124 BY 20.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Inception AT ROW 2.48 COL 107 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 3.14 COL 10 COLON-ALIGNED
     POLCOM.Expiry AT ROW 3.14 COL 107 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Endors_No AT ROW 4.57 COL 107 COLON-ALIGNED
          LABEL "No" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 5.24 COL 107 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     FILL-IN-8 AT ROW 7.29 COL 1.8 NO-LABEL
     EDIT-RECT AT ROW 17.86 COL 91.8
     RECT-60 AT ROW 6.19 COL 94.6
     RECT-99 AT ROW 1.14 COL 80.4
     RECT-100 AT ROW 5.24 COL 80.4
     RECT-98 AT ROW 4.14 COL 94.6
     " Endorsement" VIEW-AS TEXT
          SIZE 14 BY .62 AT ROW 3.91 COL 95.8
          FONT 4
     " Status" VIEW-AS TEXT
          SIZE 7.8 BY .76 AT ROW 13.76 COL 91.8
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Remarks" VIEW-AS TEXT
          SIZE 10 BY .76 AT ROW 17.14 COL 1.8
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Source" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 4.95 COL 81.4
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124 BY 20.86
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
         TITLE              = "Reinsurance Cession"
         COLUMN             = 11.8
         ROW                = 3.05
         HEIGHT             = 20.86
         WIDTH              = 124
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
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
                                                                        */
/* BROWSE-TAB CESSION-BRW B_Done MAIN-FRAME */
/* SETTINGS FOR BUTTON Btn_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLEVAL-MAIN".

/* SETTINGS FOR RECTANGLE EDIT-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       EDIT-RECT:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FILL-IN-8 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_LimCurCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_LimCurCode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR EDITOR LC_Remarks IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_RiskNo IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_AccumSAR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_AccumSAR:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_SumAtRisk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_SumAtRisk:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Risk_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 3                                                        */
/* SETTINGS FOR FILL-IN LI_UwLvl IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Accumulation IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Accumulation:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-100 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-60 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-98 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-99 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CESSION.UW_Ret IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CESSION-BRW
/* Query rebuild information for BROWSE CESSION-BRW
     _TblList          = "ims.CESSION,ims.CLOFBUS OF ims.CESSION,ims.PRODRI OF ims.CESSION"
     _Options          = "NO-LOCK"
     _OrdList          = "sna.PRODRI.OrderNo|yes"
     _Where[1]         = "CESSION.Product = POLCOM.Product
 AND CESSION.Policy_No = POLCOM.Policy_No
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo"
     _FldNameList[1]   > ims.PRODRI.OrderNo
"PRODRI.OrderNo" " No" ? "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(CESSION.Class_Code +  ""-""  +  STRING (CESSION.Path_Seq,""999""))" "R/I Path" "X(10)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CLOFBUS.Class_Desc
"CLOFBUS.Class_Desc" "Class of Business" "X(35)" "character" ? ? 4 ? ? ? no ? no no "33" yes no no "U" "" ""
     _FldNameList[4]   = ims.CESSION.CSerNo
     _FldNameList[5]   > ims.CESSION.Risk_No
"CESSION.Risk_No" "Risk#" ">>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CESSION.Sum_at_Risk
"CESSION.Sum_at_Risk" ? ? "decimal" ? ? ? ? ? ? no ? no no "16.4" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE CESSION-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-WIN
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:  
   ASSIGN CESSION.UW_Eval = LI_UW_Eval
          CESSION.Risk_No = LI_Risk_No  
          CESSION.Risk_ID = LC_Risk_ID
          CESSION.UW_Ret  = PRODRI.QSPct
          CESSION.RI_Ret  = CESSION.UW_Ret.  /* Set R/I Ret.% to 1st U/W % */

   IF LL_ProductExcluded OR
      LL_TTYExcluded     OR
      LL_SendTo2nd       THEN
      ASSIGN CESSION.CessStatus = (IF LI_UWLevel < 2 
                                      THEN "2" /* Send to 2nd U/W */
                                      ELSE CESSION.CessStatus).    
   ELSE
      ASSIGN CESSION.CessStatus = "0".    /* Pending */
   FIND CESSION WHERE RECID(CESSION) = CESSION-RECID NO-LOCK NO-ERROR.   
   ENABLE  CESSION-BRW B_Done B_Help
      WITH FRAME MAIN-FRAME.
   DISABLE LI_Risk_No 
     WITH  FRAME MAIN-FRAME.
   LL_Work = CESSION-BRW:REFRESH().
   RUN SetButtons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   FIND CESSION WHERE RECID(CESSION) = CESSION-RECID NO-LOCK NO-ERROR.   
   ENABLE  CESSION-BRW B_Done B_Help
      WITH FRAME MAIN-FRAME.
   DISABLE LI_Risk_No 
     WITH  FRAME MAIN-FRAME.
   RUN SetButtons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit Process */
DO:                
   IF P_ACTION <> "VIEW" THEN DO:
      CLOSE QUERY CESSION-BRW.
      RUN DistributeRisk.
      IF RETURN-VALUE = "" THEN DO:
         RUN CheckCessions.
         ASSIGN POLCOM.UW_Eval = 5.    /* Very Good */
      END.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit Selected Risk */
DO:
   FIND CESSION WHERE RECID(CESSION) = CESSION-RECID 
                EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE CESSION THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "   Please, Try again Later."
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   DISABLE CESSION-BRW B_Done B_Edit B_Help B_Reports
      WITH FRAME MAIN-FRAME.
   ASSIGN EDIT-RECT:VISIBLE = yes.
   ENABLE LI_Risk_No 
          B_Cancel   Btn_Save 
     WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LI_Risk_No.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CESSION-BRW
&Scoped-define SELF-NAME CESSION-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION-BRW MAIN-WIN
ON ENTRY OF CESSION-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Cancel:VISIBLE  = no
          Btn_Save:VISIBLE  = no
          EDIT-Rect:VISIBLE = no.
   RUN OVC-CESSION-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF CESSION-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION-BRW MAIN-WIN
ON RETURN OF CESSION-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION-BRW MAIN-WIN
ON VALUE-CHANGED OF CESSION-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-CESSION-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Risk_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Risk_No MAIN-WIN
ON HELP OF LI_Risk_No IN FRAME MAIN-FRAME /* Risk No */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_RiskNo
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\PUwSRisk.w(False, CESSION.Class_Code, CESSION.Path_Seq, CESSION.Product, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Risk_No MAIN-WIN
ON LEAVE OF LI_Risk_No IN FRAME MAIN-FRAME /* Risk No */
DO:
   ASSIGN LH_Widget = LAST-EVENT:WIDGET-ENTER.
   IF LH_Widget:Name = "B_Cancel" THEN RETURN.
   ASSIGN {&SELF-NAME}.
   RUN GetRiskData.
   DISPLAY LC_Remarks
      WITH FRAME MAIN-FRAME.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Accumulation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Accumulation MAIN-WIN
ON VALUE-CHANGED OF LL_Accumulation IN FRAME MAIN-FRAME /* Accumulation */
DO:
   {incl\NoChgTB.i}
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


&Scoped-define SELF-NAME LL_ProductExcluded
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ProductExcluded MAIN-WIN
ON VALUE-CHANGED OF LL_ProductExcluded IN FRAME MAIN-FRAME /* Violates Product Strategy */
DO:
   DISPLAY {&SELF-NAME}
      WITH FRAME MAIN-FRAME.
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


&Scoped-define SELF-NAME LL_SendTo2nd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SendTo2nd MAIN-WIN
ON VALUE-CHANGED OF LL_SendTo2nd IN FRAME MAIN-FRAME /* Send to 2nd U/writer */
DO:
   DISPLAY {&SELF-NAME}
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_SendTo3rd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_SendTo3rd MAIN-WIN
ON VALUE-CHANGED OF LL_SendTo3rd IN FRAME MAIN-FRAME /* Send to  3rd U/writer */
DO:
   DISPLAY {&SELF-NAME}
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_TTYExcluded
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_TTYExcluded MAIN-WIN
ON VALUE-CHANGED OF LL_TTYExcluded IN FRAME MAIN-FRAME /* Excluded from Treaty */
DO:
   DISPLAY {&SELF-NAME}
      WITH FRAME MAIN-FRAME.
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
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckCessions MAIN-WIN 
PROCEDURE CheckCessions :
/* -----------------------------------------------------------
   Purpose: Check all Cessions
      Note: 1ST UNDERWRITER IS WORKING HERE
-------------------------------------------------------------*/
DEF VAR LC_CessStatus AS CHAR NO-UNDO.
DEF VAR dSumAtRisk AS DEC NO-UNDO.

IF LI_UWLevel < 2 AND 
   POLCOM.UW_Eval < PRODUCT.Eval_Limit THEN DO:
   ASSIGN POLCOM.Status_Code = "4"
          POLCOM.Status_Date = TODAY.
   RETURN "".
END.

DO WITH FRAME MAIN-FRAME:
   ASSIGN  LC_CessStatus = "".
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo,
       EACH PRODRI  WHERE PRODRI.Class_Code = CESSION.Class_Code 
                      AND PRODRI.Product    = CESSION.Product NO-LOCK:
       dSumAtRisk = ROUND((CESSION.Sum_at_Risk * LD_CYConvRate), 0).
       IF dSumAtRisk > PRODRI.TTYShieldLimit and PRODRI.TTYShieldLimit <> 0 THEN
          ASSIGN CESSION.CessStatus = "1".
       LC_CessStatus = LC_CessStatus + CESSION.CessStatus.
   END.
   IF INDEX(LC_CessStatus, "8") > 0 THEN           /* Rejected */
      ASSIGN POLCOM.Status_Code = "R".                /* Reject Proposal */
   ELSE DO:
      IF INDEX(LC_CessStatus, "2") > 0 THEN        /* Waiting for R/I */
         ASSIGN POLCOM.Status_Code = "5".             /* Send to 3rd U/W */
      ELSE DO:
         IF INDEX(LC_CessStatus, "1") > 0 THEN     /* Needs Facultative */
            ASSIGN POLCOM.Status_Code = "6".          /* Send to 3rd U/W */
         ELSE DO:
            IF INDEX(LC_CessStatus, "0") > 0 THEN  /* Pending */
               ASSIGN POLCOM.Status_Code = "3".       /* Needs Evaluation */
            ELSE
               ASSIGN POLCOM.Status_Code = "9".       /* Ready to Issue */
         END.
      END.
   END.
   POLCOM.Status_Date = TODAY.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DistributePINAccum MAIN-WIN 
PROCEDURE DistributePINAccum :
/*------------------------------------------------------------------------------
  Purpose:     
   Purpose: Distribute R/I Path Risk with Accumulation
-------------------------------------------------------------*/
DEF VAR LC_FoStatus    AS CHAR NO-UNDO.
DEF VAR LC_RiskID      AS CHAR NO-UNDO.
DEF VAR LC_DistList    AS CHAR NO-UNDO.
DEF VAR LC_RetValue    AS CHAR NO-UNDO.

DEF VAR LD_AccSAR      AS DEC  NO-UNDO.
DEF VAR LD_AccFac      AS DEC  NO-UNDO.
DEF VAR LD_AccQS       AS DEC  NO-UNDO.
DEF VAR LD_AccS1       AS DEC  NO-UNDO.
DEF VAR LD_AccS2       AS DEC  NO-UNDO.
DEF VAR LD_AccS3       AS DEC  NO-UNDO.
DEF VAR LD_AccF1       AS DEC  NO-UNDO.
DEF VAR LD_AccF2       AS DEC  NO-UNDO.
DEF VAR LD_AccF3       AS DEC  NO-UNDO.
DEF VAR LD_TotSAR      AS DEC  NO-UNDO.
DEF VAR LD_TotFac      AS DEC  NO-UNDO.
DEF VAR LD_TotalSAR    AS DEC  NO-UNDO.
DEF VAR LL_SameFacSAR  AS LOG  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_FoStatus = CESSION.FoStatus[1] + CESSION.FoStatus[2] + CESSION.FoStatus[3]
          LD_AccSAR   = DECIMAL(ENTRY(1,LC_AccumList))
          LD_AccFac   = DECIMAL(ENTRY(2,LC_AccumList))
          LD_AccQS    = DECIMAL(ENTRY(3,LC_AccumList))
          LD_AccS1    = DECIMAL(ENTRY(4,LC_AccumList))
          LD_AccS2    = DECIMAL(ENTRY(5,LC_AccumList))
          LD_AccS3    = DECIMAL(ENTRY(6,LC_AccumList))
          LD_AccF1    = DECIMAL(ENTRY(7,LC_AccumList))
          LD_AccF2    = DECIMAL(ENTRY(8,LC_AccumList))
          LD_AccF3    = DECIMAL(ENTRY(9,LC_AccumList))
          LD_TotSAR   = CESSION.Sum_at_Risk + LD_AccSAR
          LD_TotFac   = CESSION.FacSAR      + LD_AccFac.
          
   RUN VALUE(cRIDistr) (TODAY, POLCOM.Pol_SerNo,
                        CESSION.Class_Code,
                        CESSION.Path_Seq,
                        LD_TotSAR,
                        CESSION.Cur_Code,
                        CESSION.Risk_No,
                        LC_SrcOfBus,
                        CESSION.RI_Ret,
                        LD_TotFAC,
                        INPUT-OUTPUT LC_FoStatus,
                        INPUT-OUTPUT LC_RiskID,
                        OUTPUT LC_DistList).

   /* RETURN-VALUE:   ARGUMENT    - Invalid Passed Argument
                      RIPATH      - RIPATH Not Found
                      RIPTHRSK    - R/I Path Risk Not Found
                      RISK-C/Y    - Risk C/Y Rate not Found
                      PATH-C/Y    - R/I Path C/Y Rate not Found
                      MORE-FAC    - Needs More Facultative. */

   ASSIGN LC_RetValue = RETURN-VALUE.
   IF LC_RetValue = "ARGUMENT" OR
      LC_RetValue = "RIPATH"   OR
      LC_RetValue = "RISK-C/Y" OR
      LC_RetValue = "PATH-C/Y" THEN RETURN LC_RetValue.
   /* MESSAGE LC_DistList SKIP LD_AccQS. */
   ASSIGN LD_TotalSAR      = CESSION.Sum_at_Risk
          CESSION.UW_Eval  = POLCOM.UW_Eval
          CESSION.FacSAR   = max(DECIMAL(ENTRY(1,LC_DistList)) - LD_AccFac,0)
          LL_SameFacSAR    = (LD_FacSAR = CESSION.FacSAR)
          LD_FacSAR        = CESSION.FacSAR
          LD_TotalSAR      = max(LD_TotalSAR - CESSION.FacSAR,0)
          CESSION.QsSAR    = MIN(MAX(DECIMAL(ENTRY(2,LC_DistList)) - LD_AccQS, 0), CESSION.Sum_at_Risk)
          LD_TotalSAR      = max(LD_TotalSAR - CESSION.QSSAR,0)
          CESSION.SnSAR    = 0
          CESSION.FoSAR    = 0
          CESSION.AccumList = LC_AccumList.
   IF LD_TotalSAR > 0 THEN DO:
      ASSIGN CESSION.SnSAR[1] = MIN(max(DECIMAL(ENTRY(3,LC_DistList)) - LD_AccS1,0), LD_TotalSAR)
             LD_TotalSAR      = max(LD_TotalSAR - CESSION.SnSAR[1],0).
      IF LD_TotalSAR > 0 THEN DO:
         ASSIGN CESSION.SnSAR[2] = MIN(max(DECIMAL(ENTRY(4,LC_DistList)) - LD_AccS2,0), LD_TotalSAR)
                LD_TotalSAR      = max(LD_TotalSAR - CESSION.SnSAR[2],0).
         IF LD_TotalSAR > 0 THEN DO:
            ASSIGN CESSION.SnSAR[3] = MIN(max(DECIMAL(ENTRY(5,LC_DistList)) - LD_AccS3,0), LD_TotalSAR)
                   LD_TotalSAR      = max(LD_TotalSAR - CESSION.SnSAR[3],0).
            IF LD_TotalSAR > 0 THEN DO:
               ASSIGN CESSION.FoSAR[1]    = MIN(max(DECIMAL(ENTRY(6,LC_DistList)) - LD_AccF1,0), LD_TotalSAR)
                      LD_TotalSAR         = max(LD_TotalSAR - CESSION.FoSAR[1],0)
                      CESSION.FoStatus[1] = SUBSTR(LC_FoStatus,1,1).
               IF LD_TotalSAR > 0 THEN DO:
                  ASSIGN CESSION.FoSAR[2]    = MIN(max(DECIMAL(ENTRY(7,LC_DistList)) - LD_AccF2,0), LD_TotalSAR)
                         LD_TotalSAR         = max(LD_TotalSAR - CESSION.FoSAR[2],0)
                         CESSION.FoStatus[2] = SUBSTR(LC_FoStatus,2,1).
                  IF LD_TotalSAR > 0 THEN DO:
                     ASSIGN CESSION.FoSAR[3]    = MIN(max(DECIMAL(ENTRY(8,LC_DistList)) - LD_AccF3,0), LD_TotalSAR)
                            LD_TotalSAR         = max(LD_TotalSAR - CESSION.FoSAR[3],0)
                            CESSION.FoStatus[3] = SUBSTR(LC_FoStatus,3,1).
                  END.
               END.
            END.
         END.
      END.
   END.
   ASSIGN CESSION.FacPct   = (IF LL_SameFacSAR 
                                 THEN CESSION.FacPct
                                 ELSE ROUND(CESSION.FacSAR   * 100 / CESSION.Sum_at_Risk,2))
          LD_FacPct        = CESSION.FacPct
          CESSION.QsPct    = ROUND(CESSION.QsSAR    * 100 / CESSION.Sum_at_Risk,2)
          LD_S1Pct         = ROUND(CESSION.SnSAR[1] * 100 / CESSION.Sum_at_Risk,2)
          LD_S2Pct         = ROUND(CESSION.SnSAR[2] * 100 / CESSION.Sum_at_Risk,2)
          LD_S3Pct         = ROUND(CESSION.SnSAR[3] * 100 / CESSION.Sum_at_Risk,2)
          LD_SXPct         = ROUND((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3])
                                    * 100 / CESSION.Sum_at_Risk,2)
          LD_F1Pct         = ROUND(CESSION.FoSAR[1] * 100 / CESSION.Sum_at_Risk,2)
          LD_F3Pct         = ROUND(CESSION.FoSAR[2] * 100 / CESSION.Sum_at_Risk,2)
          LD_F3Pct         = ROUND(CESSION.FoSAR[3] * 100 / CESSION.Sum_at_Risk,2)
          LD_FXPct         = ROUND((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3])
                                    * 100 / CESSION.Sum_at_Risk,2)
          CESSION.QsPct    = (100 - (CESSION.FacPct + LD_SXPct + LD_FXPct)).

   IF CESSION.FacPct = 0 THEN DO:
      IF INDEX("23", CESSION.FoStatus[1]) = 0 OR     /* Get OK, or Waiting */
         INDEX("23", CESSION.FoStatus[2]) = 0 OR
         INDEX("23", CESSION.FoStatus[3]) = 0 THEN DO:
         ASSIGN CESSION.CessStatus = "9".     /* Proceed */
      END.
      ELSE DO:
         ASSIGN CESSION.CessStatus = "2".     /* Waiting for R/I */
      END.
   END.
   ELSE DO:
      ASSIGN CESSION.CessStatus = "1".        /* Facultative Incomplete*/
   END.
   IF CESSION.QSPct > 100 THEN DO:
      MESSAGE "Invalid Distribution Result - Q/S > 100%" SKIP(1)
              "           Call Data Quest" SKIP(1) 
         VIEW-AS ALERT-BOX ERROR.
      ASSIGN CESSION.Risk_No = 0.
      RETURN "DIST-ERR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DistributeRisk MAIN-WIN 
PROCEDURE DistributeRisk :
/* -----------------------------------------------------------
   Purpose: Distribute Risk FOR EACH R/I Path, Applying the HIGHEST
            FACULTATIVE % to ALL.
-------------------------------------------------------------*/
DEF VAR LC_FoStatus    AS CHAR NO-UNDO.
DEF VAR LC_RiskID      AS CHAR NO-UNDO.
DEF VAR LC_DistList    AS CHAR NO-UNDO.
DEF VAR LC_RetValue    AS CHAR NO-UNDO.
DEF VAR LD_MaxFacPct   AS DEC  NO-UNDO.
DEF VAR LD_MaxFacPct2  AS DEC  NO-UNDO.
DEF VAR LD_FacPct      AS DEC  NO-UNDO.
DEF VAR LL_Repeat      AS LOG  NO-UNDO.
DEF VAR LINSPIN        AS INT  NO-UNDO.
ASSIGN LD_MaxFacPct = 0
       LD_MaxFacPct2 = 0
       LL_Repeat    = yes.
IF POLCOM.Src_of_Bus = "0" THEN DO:
   LC_SrcofBus = "0".
END.
ELSE DO:
   LC_SrcofBus = "1".
   IF NUM-ENTRIES(POLCOM.AB_Ref,"|") > 1 THEN DO:
      IF ENTRY(2,POLCOM.AB_Ref,"|") = "CoIns" THEN
         LC_SrcofBus = "0".
   END.
END.

IF PRODUCT.Open_Cover AND
   POLCOM.Policy_Seq > 0 THEN DO:
   FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = POLCOM.Proposal NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      MESSAGE "Could Not Find Open Cover Policy Record!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ELSE DO:
      ASSIGN POLCOM.Fac_Share  = B-POLCOM.Fac_Share
             POLCOM.Fac_Share2 = B-POLCOM.Fac_Share2
             LD_MaxFacPct      = B-POLCOM.Fac_Share
             LD_MaxFacPct2     = B-POLCOM.Fac_Share2.
   END.
END.

DO WITH FRAME MAIN-FRAME:
   DO WHILE LL_Repeat:
      LL_Repeat = no.
      FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                         AND CESSION.Policy_No = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo,
          EACH PRODRI  WHERE PRODRI.Class_Code = CESSION.Class_Code 
                         AND PRODRI.Product    = CESSION.Product NO-LOCK:
          IF CESSION.Risk_No = 0 THEN DO:
             MESSAGE "Risk No. for R/I Path [" + CESSION.Class_Code + "-" +
                                 STRING(CESSION.Path_Seq,"999") + "]" SKIP
                     "Still NOT DEFINED" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "QUIT".
          END.
          ASSIGN LINSPIN = (IF CESSION.PIN = 0 THEN POLCOM.INSPIN ELSE CESSION.PIN).
          /* ACCUMULATION LOGIC MUST GO HERE - TO BE DONE */
          ASSIGN LL_AccumPIN  = no
                 LD_AccumSAR  = 0
                 LC_AccumList = (IF CESSION.AccumList <> "" 
                                    THEN CESSION.AccumList
                                    ELSE "0,0,0,0,0,0,0,0,0").
          IF PRODUCT.Ins_Person AND 
             PRODUCT.Category <> "H" AND
             AVAILABLE PRODRI THEN DO:
             RUN VALUE(cAccumProg) (LINSPIN, PRODRI.Class_Code, POLCOM.Pol_SerNo,
                                    OUTPUT LC_AccumList).
          END.
          ASSIGN LD_AccumSAR = DECIMAL(ENTRY(1,LC_AccumList))
                 LL_AccumPIN = (LD_AccumSAR > 0)
                 LL_Accumulation = LL_AccumPIN.
          IF LL_AccumPIN THEN DO:
             RUN DistributePINAccum.
             IF RETURN-VALUE <> "" THEN RETURN "DIST-ERR".   
          END.
          ELSE DO:
             ASSIGN CESSION.FacPct = (IF LINSPIN = POLCOM.INSPIN THEN LD_MaxFacPct ELSE LD_MaxFacPct2)
                    CESSION.FacSAR = ROUND(CESSION.Sum_at_Risk * CESSION.FacPct / 100,0)
                    LD_FacSAR      = CESSION.FacSAR
                    LC_FoStatus    = CESSION.FoStatus[1] + CESSION.FoStatus[2] + CESSION.FoStatus[3]
                    LC_RiskID      = "".
             RUN VALUE(cRIDistr) (TODAY, POLCOM.Pol_SerNo,
                                  CESSION.Class_Code,
                                  CESSION.Path_Seq,
                                  CESSION.Sum_at_Risk,
                                  CESSION.Cur_Code,
                                  CESSION.Risk_No,
                                  LC_SrcOfBus,
                                  CESSION.UW_Ret,
                                  CESSION.FacSAR,
                                  INPUT-OUTPUT LC_FoStatus,
                                  INPUT-OUTPUT LC_RiskID,
                                  OUTPUT LC_DistList).
  
             /* RETURN-VALUE:    ARGUMENT    - Invalid Passed Argument
                                 RIPATH      - RIPATH Not Found
                                 RIPTHRSK    - R/I Path Risk Not Found
                                 RISK-C/Y    - Risk C/Y Rate not Found
                                 PATH-C/Y    - R/I Path C/Y Rate not Found
                                 MORE-FAC    - Needs More Facultative. */
             ASSIGN LC_RetValue = RETURN-VALUE.
             CASE LC_RetValue:
                  WHEN "MORE-FAC" THEN DO:
                       CESSION.CessStatus = "1".    /* Needs Facultative */
                   END.
                  WHEN "" THEN LC_WORK = "".
                  OTHERWISE DO:
                       MESSAGE "ERROR: [" + LC_RetValue + "]" SKIP
                               "Please, Inform System Administrator".
                       RETURN "ERROR".
                  END.
             END CASE.
             ASSIGN CESSION.AccumList = ""
                    CESSION.UW_Eval  = 5
                    CESSION.FacSAR   = DECIMAL(ENTRY(1,LC_DistList))
                    CESSION.QsSAR    = DECIMAL(ENTRY(2,LC_DistList))
                    CESSION.SnSAR[1] = DECIMAL(ENTRY(3,LC_DistList))
                    CESSION.SnSAR[2] = DECIMAL(ENTRY(4,LC_DistList))
                    CESSION.SnSAR[3] = DECIMAL(ENTRY(5,LC_DistList))
                    CESSION.FoSAR[1] = DECIMAL(ENTRY(6,LC_DistList))
                    CESSION.FoSAR[2] = DECIMAL(ENTRY(7,LC_DistList))
                    CESSION.FoSAR[3] = DECIMAL(ENTRY(8,LC_DistList))
                    CESSION.FoStatus[1] = SUBSTR(LC_FoStatus,1,1)
                    CESSION.FoStatus[2] = SUBSTR(LC_FoStatus,2,1)
                    CESSION.FoStatus[3] = SUBSTR(LC_FoStatus,3,1)
                    CESSION.FacPct   = ROUND(CESSION.FacSAR   * 100 / CESSION.Sum_at_Risk,2)
                    CESSION.QsPct    = ROUND(CESSION.QsSAR    * 100 / CESSION.Sum_at_Risk,2).
          END.
          
          IF CESSION.FacSAR > 0 THEN DO:
             ASSIGN CESSION.CessStatus = "1".    /* Send to 2nd U/W */
             IF CESSION.FacPct > LD_FacSAR THEN DO:
                IF LINSPIN = POLCOM.INSPIN THEN 
                     ASSIGN LD_MaxFacPct = CESSION.FacPct.
                ELSE ASSIGN LD_MaxFacPct2 = CESSION.FacPct.
                ASSIGN LL_Repeat    = yes.
                LEAVE.
             END.
          END.
          ELSE DO:
             IF CESSION.CessStatus <> "2" THEN 
                ASSIGN CESSION.CessStatus = "9".    /* Proceed */
          END.
      END. /* FOR EACH CESSION ... */
   END. /* DO WHILE LL_Repeat: */
END.  
ASSIGN POLCOM.Fac_Share = LD_MaxFacPct
       POLCOM.Fac_Share2 = LD_MaxFacPct2.
/*
IF B-POLCOM.Fac_Share > 0 AND
   PRODUCT.Open_Cover AND
   POLCOM.Policy_Seq > 0 THEN DO:
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = B-POLCOM.Pol_SerNo
                     AND FACESS.CSerNo    = 0
                     AND FACESS.CSign     = 0 NO-LOCK:
       CREATE B-FACESS.
       BUFFER-COPY   FACESS
                TO B-FACESS
            ASSIGN B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                   
   END.
END.
*/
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
  DISPLAY LL_Amendment LL_Renewal LL_ProductExcluded LL_TTYExcluded LL_SendTo2nd 
          LL_SendTo3rd LC_Status LI_Risk_No LC_RiskNo LI_UwLvl LC_Remarks LI_PIN 
          LC_PINName LC_Product LI_Insured LC_InsuredName LC_CurCode FILL-IN-8 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CESSION THEN 
    DISPLAY CESSION.UW_Ret 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.Policy_No POLCOM.Policy_Seq 
          POLCOM.Product POLCOM.Proposal POLCOM.Inception POLCOM.Expiry 
          POLCOM.Endors_No POLCOM.EndInception 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Edit B_Reports POLCOM.Rec_Type LL_Amendment LL_Renewal 
         POLCOM.Src_of_Bus B_Help B_Done CESSION-BRW LL_ProductExcluded 
         LL_TTYExcluded LL_SendTo2nd LL_SendTo3rd 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetRiskData MAIN-WIN 
PROCEDURE GetRiskData :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Remarks = "".
   IF LI_Risk_No = 0 THEN DO:
      ASSIGN LC_RiskNo              = "*** NOT YET DEFINED ***"
             LC_RiskNo:SCREEN-VALUE = LC_RiskNo.
      RETURN "NO-RISK".
   END.
   ELSE DO:
      FIND COBRISK WHERE COBRISK.Class_Code = CESSION.Class_Code
                     AND COBRISK.Risk_No    = LI_Risk_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COBRISK THEN DO:
         ASSIGN LC_RiskNo              = "*** Invalid Risk Category ***"
                LC_RiskNo:SCREEN-VALUE = LC_RiskNo
                LC_Remarks = "Risk# was not found in Class of Business Risks".
         RETURN "RISK-NOT-FOUND".
      END.
   END.
   ASSIGN LC_RiskNo          = COBRISK.Risk_Name
          LL_ProductExcluded = no
          LL_TTYExcluded     = no
          LL_SendTo2nd       = no
          LL_SendTo3rd       = no.
          
   IF NOT CAN-DO(PRODRI.RiskList, TRIM(STRING(LI_Risk_No,">>>9"))) THEN DO:
      ASSIGN LL_ProductExcluded = yes
             LL_SendTo2nd       = yes.
   END.
   
   IF (PRODRI.MinSIAmt > 0 AND LD_SumAtRisk > PRODRI.MinSIAmt)
      THEN LL_SendTo2nd = yes.
   IF (PRODRI.MaxSIAmt > 0 AND LD_SumAtRisk > PRODRI.MaxSIAmt) OR
      (PRODRI.TTYShieldLimit > 0 AND LD_SumAtRisk > PRODRI.TTYShieldLimit)
      THEN ASSIGN LL_SendTo3rd = yes
                  LL_SendTo2nd = no.

   IF LI_UWLevel = 2 
      THEN LL_SendTo2nd = no.

   FIND RICOBRSK WHERE RICOBRSK.Class_Code = CESSION.Class_Code
                   AND RICOBRSK.Path_Seq   = CESSION.Path_Seq
                   AND RICOBRSK.Risk_No    = LI_Risk_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RICOBRSK THEN DO:
      ASSIGN LL_TTYExcluded = yes
             LL_SendTo3rd   = yes
             LL_SendTo2nd   = no.
   END.
   ELSE DO:
      ASSIGN LC_Risk_ID = RICOBRSK.Risk_ID.
      FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code
                      AND RIPTHRSK.Path_Seq   = CESSION.Path_Seq
                      AND RIPTHRSK.Risk_ID    = LC_Risk_ID NO-LOCK NO-ERROR.
      IF NOT AVAILABLE RIPTHRSK THEN DO:
         LC_Remarks = "Could not find Treaty data for Risk ID [" + CESSION.Risk_ID + "]" +
                      "Please, Check with R/I Treaty Management Unit".
         RETURN "ERROR".
      END.
      /*** DISABLED CODE                 
      IF LI_UW_Eval > 0 THEN
         ASSIGN LI_UW_Ret  = RIPTHRSK.QS_Ratio[LI_UW_Eval].
      ELSE
         ASSIGN LI_UW_Ret  = 0.
      LC_Remarks = "TTY % of Q/S Retention: " + STRING(LI_UW_Ret, ">>9 %").
      ***/
      
   END.
   DISPLAY LC_RiskNo
           LL_ProductExcluded
           LL_TTYExcluded
           LL_SendTo2nd
           LL_SendTo3rd
           LC_Remarks
      WITH FRAME MAIN-FRAME.
END.  
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-WIN 
PROCEDURE OpenQuery :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY CESSION-BRW
        FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                           AND CESSION.Policy_No = POLCOM.Policy_No
                           AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK,
            EACH CLOFBUS WHERE CLOFBUS.Class_Code = CESSION.Class_Code NO-LOCK,
            EACH PRODRI  WHERE PRODRI.Class_Code  = CESSION.Class 
                           AND PRODRI.Product     = CESSION.Product NO-LOCK
              BY PRODRI.OrderNo.
   GET FIRST CESSION-BRW NO-LOCK.
   IF AVAILABLE CESSION THEN DO:
      REPOSITION CESSION-BRW TO RECID RECID(CESSION) NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-CESSION-BRW MAIN-WIN 
PROCEDURE OVC-CESSION-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE CESSION THEN DO:
       ASSIGN LI_UW_Ret      = CESSION.UW_Ret
              LI_Risk_No     = CESSION.Risk_No
              LC_Risk_ID     = CESSION.Risk_ID
              LI_Insured     = (IF CESSION.PIN = 0 THEN POLCOM.InsPIN ELSE CESSION.PIN)
              LI_UW_Eval     = 5
              LD_SumAtRisk   = ROUND((CESSION.Sum_at_Risk * LD_CYConvRate), 0).
       RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
       RUN lib\GetFull.p ("_RI-CESSION-STATUS", CESSION.CessStatus, "0", no, OUTPUT LC_Status).
       ASSIGN CESSION-RECID = RECID(CESSION).
       RUN GetRiskData.
       DISPLAY {&LIST-1} CESSION.UW_Ret WITH FRAME MAIN-FRAME.
       FIND PRODRI WHERE PRODRI.Product    = CESSION.Product
                     AND PRODRI.Class_Code = CESSION.Class_Code NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PRODRI THEN DO:
          MESSAGE "Product Strategy is Missing Class of Business".
          ASSIGN B_Edit:SENSITIVE = no.
       END.
       IF PRODUCT.TemplateCode <> "" THEN
          ASSIGN B_Edit:SENSITIVE = no.
       ASSIGN LL_AccumPIN  = no
              LD_AccumSAR  = 0
              LC_AccumList = (IF CESSION.AccumList <> "" 
                                 THEN CESSION.AccumList
                                 ELSE "0,0,0,0,0,0,0,0,0").
       IF P_Action <> "View" THEN DO:
          IF PRODUCT.Ins_Person AND 
             PRODUCT.Category <> "H" AND
             AVAILABLE PRODRI THEN DO:
             RUN VALUE(cAccumProg) (LI_Insured, PRODRI.Class_Code, POLCOM.Pol_SerNo,
                                    OUTPUT LC_AccumList).
          END.
       END.
       ASSIGN LD_AccumSAR = DECIMAL(ENTRY(1,LC_AccumList))
              LL_AccumPIN = (LD_AccumSAR > 0)
              LL_Accumulation = LL_AccumPIN.
    END.
    ELSE DO:
       ASSIGN LD_SumAtRisk        = 0
              B_Edit:SENSITIVE    = no
              B_Reports:SENSITIVE = no.
    END.
    DISPLAY LC_LimCurCode LD_SumAtRisk LI_Insured
            LL_Accumulation LD_AccumSAR LC_InsuredName
       WITH FRAME MAIN-FRAME.
    ENABLE  LL_Accumulation WITH FRAME MAIN-FRAME.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetButtons MAIN-WIN 
PROCEDURE SetButtons :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work             = (P_Action <> "VIEW") AND
                                ((POLCOM.Status_Code < "4") OR
                                 (POLCOM.Status_Code = "9"))
                                /* did not yet reach 2nd U/w desk */
          B_Edit:SENSITIVE    = LL_Work
          B_Reports:SENSITIVE = yes.
   RUN OpenQuery.
   GET FIRST CESSION-BRW NO-LOCK.
   IF AVAILABLE CESSION THEN
      LI_Work = (CESSION.CSerNo MODULO 10).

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

   APPLY "ENTRY" TO CESSION-BRW.
   APPLY "VALUE-CHANGED" TO CESSION-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LL_SendTo2nd     = no
           LC_Product       = PRODUCT.Prod_Desc
           LI_PIN           = PERSONS.PIN
           LC_PINName       = {incl\FullName.i}
           LI_Insured       = POLCOM.InsPIN
           LC_InsuredName   = ""
           LI_UWLvl         = LI_UWLevel
           LI_Work          = (POLCOM.Policy_Seq MODULO 100)
           LL_Renewal       = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
           LL_Proposal      = (POLCOM.Rec_Type = "0")
           LL_Amendment     = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
           cAccumProg = GetProgram("insur\prod\PINAccum.p", GL_Develop)
           cRIDIstr = GetProgram("lib\RIDistr.p", GL_Develop)
           LC_Work = (IF LL_Proposal 
                         THEN (IF LL_Amendment 
                                  THEN "Policy Amendment" 
                                  ELSE (IF LL_Renewal 
                                           THEN "Policy Renewal"
                                           ELSE "New Business Proposal"))
                         ELSE (IF POLCOM.Rec_Type = "1"
                                  THEN "Most Recent Policy"
                                  ELSE "Policy History"))
           POLCOM.Endors_No:LABEL = (IF LL_Renewal 
                                        THEN "Renewal"
                                        ELSE POLCOM.Endors_No:LABEL)
           LD_CYDate        = (IF LL_Proposal THEN TODAY 
                                  ELSE (IF POLCOM.Issued <> ? 
                                           THEN POLCOM.Issued
                                           ELSE POLCOM.Status_Date)).
    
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
    ASSIGN MAIN-WIN:TITLE   = LC_Work + " - Risk Evaluation".
    
    {insur\OldSysD.i PX_Action}
    
    RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,  OUTPUT LD_PolCurRate).
    RUN lib\GetCYRat.p (LD_CYDate, PRODUCT.Cur_Code, OUTPUT LD_LimCurRate).   
    
    IF POLCOM.Cur_Code = PRODUCT.Cur_Code THEN
       ASSIGN LD_CYConvRate = 1.
    ELSE
       ASSIGN LD_CYConvRate = LD_PolCurRate / LD_LimCurRate.
    
    IF LI_Insured = LI_PIN THEN
       LC_InsuredName = LC_PINName.
    ELSE DO:
       IF LI_Insured > 0 THEN
          RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    END.
    
    RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    ASSIGN LC_LimCurCode = ENTRY(2,LC_Work).
    
    RUN lib\GetCYDes.p (POLCOM.Cur_Code,  no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    ASSIGN LC_CurCode = ENTRY(1,LC_Work)
           P_Action   = (IF LI_UWLevel < 1 THEN "View" ELSE PX_Action).

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

