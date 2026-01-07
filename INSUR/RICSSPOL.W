&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\RICssPol.w
 Description: R/I Cessions by Policy No.
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           RICSSPOL
&SCOPED-DEFINE MAIN-TABLE       CESSION
&SCOPED-DEFINE WHERE-CLAUSE     WHERE CESSION.Product = LC_Product AND CESSION.Policy_No = LI_PolicyNo NO-LOCK, ~
 EACH POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK, ~
 EACH CURRENCY OF CESSION NO-LOCK
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER PI_PolSerNo AS INT  NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR PI_PolSerNo AS INT  NO-UNDO.
 /*
 FIND LAST CESSION WHERE CESSION.Product = "PHO" NO-LOCK NO-ERROR.
 FIND LAST FACESS NO-LOCK. */
 FIND POLCOM WHERE /* POLCOM.Rec_Type = "1"
               AND POLCOM.Product = "GRH"
               AND POLCOM.Policy_No = 100925 */
                   POLCOM.Pol_SerNo = 213496  NO-LOCK NO-ERROR.
 IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".
 ASSIGN PI_PolSerNo = POLCOM.Pol_SerNo.
&ENDIF

DEF VAR P_Action       AS CHAR INIT "View"   NO-UNDO.
DEF VAR LH_WORK        AS WIDGET-HANDLE      NO-UNDO.
DEF VAR MAIN-REC       AS RECID              NO-UNDO.
DEF VAR LI_PolSerNo    AS INT                NO-UNDO.
DEF VAR LC_FacobStatus AS CHAR INIT
                          ",Inform,Get OK,Proceed,,,,,Accepted,Refused" NO-UNDO.

DEF VAR LC_AccumList   AS CHAR          NO-UNDO.
DEF VAR LD_AccSAR      AS DEC           NO-UNDO.
DEF VAR LD_AccFac      AS DEC           NO-UNDO.
DEF VAR LD_AccQS       AS DEC           NO-UNDO.
DEF VAR LD_AccSn       AS DEC EXTENT 3  NO-UNDO.
DEF VAR LD_AccFn       AS DEC EXTENT 3  NO-UNDO.
DEF VAR LR_CESSION     AS RECID NO-UNDO.

DEF VAR iFromPolSerNo  AS INT  NO-UNDO.
DEF VAR iToPolSerNo    AS INT  NO-UNDO.
DEF VAR cFromRecSign   AS CHAR NO-UNDO.
DEF VAR cToRecSign     AS CHAR NO-UNDO.
DEF VAR dRemainingSAR  AS DEC  NO-UNDO.
DEF VAR Li_smano       AS DEC  NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COVER-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLATM COVERAGE CESSION POLCOM CURRENCY

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW COVERAGE.Eng_Desc POLATM.SI_Amt ~
POLATM.Prm_Rate POLATM.SAR_Amt 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define QUERY-STRING-COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.Class_Code = FACESS.Class_Code ~
 AND (POLATM.SMA_No = li_smano or li_smano = 0) NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.Class_Code = FACESS.Class_Code ~
 AND (POLATM.SMA_No = li_smano or li_smano = 0) NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW POLATM COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW POLATM
&Scoped-define SECOND-TABLE-IN-QUERY-COVER-BRW COVERAGE


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(IF (POLCOM.Rec_Type = "0") THEN POLCOM.Proposal ELSE 0) CESSION.EndorsNo ~
(IF POLCOM.Pol_SerNo = LI_PolSerNo THEN "*" ELSE "") CESSION.CSerNo ~
(CESSION.Class_Code +  "-"  + string(CESSION.Path_Seq,"999")) ~
IF (CESSION.Rec_Sign > "3") THEN (?) ELSE (CESSION.C_Inception) ~
IF (CESSION.Rec_Sign > "3") THEN (?) ELSE (CESSION.C_Expiry) ~
CURRENCY.Cur_Short (IF CESSION.NetPremium > 0 THEN " + " ELSE " - ") ~
CESSION.NetPremium ~
(IF (CESSION.FacPct = 0) THEN ("") ELSE (String(CESSION.FacPct,">>9.99"))) ~
(IF (CESSION.QsPct = 0) THEN ("") ELSE (String(CESSION.QsPct,">>9.99"))) ~
(IF (CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] = 0) THEN "" ELSE (string(Round(((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100)  / CESSION.Sum_at_Risk,2),">>9.99"))) ~
(IF ((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) = 0) THEN "" ELSE (string(Round(((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100) / CESSION.Sum_at_Risk,2),">>9.99"))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW CESSION.CSerNo 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW CESSION
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW CESSION
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = LC_Product ~
 AND CESSION.Policy_No = LI_PolicyNo ~
 NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK, ~
      EACH CURRENCY OF CESSION NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = LC_Product ~
 AND CESSION.Policy_No = LI_PolicyNo ~
 NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK, ~
      EACH CURRENCY OF CESSION NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CESSION POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CESSION
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define THIRD-TABLE-IN-QUERY-MAIN-BRW CURRENCY


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CESSION.SpcFac POLCOM.OldSystem 
&Scoped-define ENABLED-TABLES CESSION POLCOM
&Scoped-define FIRST-ENABLED-TABLE CESSION
&Scoped-define SECOND-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS B_Reports B_Done CB_RecType LL_ShowAll ~
MAIN-BRW COVER-BRW RECT-100 
&Scoped-Define DISPLAYED-FIELDS CESSION.SpcFac POLCOM.OldSystem ~
POLCOM.EndInception CESSION.SpcFacSAR POLCOM.Und_Yr 
&Scoped-define DISPLAYED-TABLES CESSION POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE CESSION
&Scoped-define SECOND-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS CB_RecType LL_ShowAll LC_Product ~
LI_PolicyNo LI_PolicySeq LC_ProductName LI_Holder LC_Holder LI_InsPIN ~
LC_Insured LC_CurPolStatus LC_SameCtg 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_RecSign CESSION.SpcFac LL_Proposal LL_Amendment ~
POLCOM.OldSystem COVER-BRW POLCOM.Inception POLCOM.EndInception ~
POLCOM.Expiry LC_CessionType LC_SARBase LC_Evaluation LC_CurCode ~
LD__Sum_Insured LD__NetPremium LC_distribution CESSION.Pol_SerNo ~
LD__Sum_at_Risk CESSION.Risk_No LC_COBRisk CESSION.FacPct LD__FacSAR ~
CESSION.Risk_ID LC_RIPRisk LC_SameCtg CESSION.SpcFacSAR LC_StatusDesc ~
CESSION.Created_on POLCOM.Issued POLCOM.Und_Yr CESSION.RI_Ret CESSION.QsPct ~
Ld__QsSAR LD_S1Pct Ld__SnSAR1 LD_S2Pct Ld__SnSAR2 LC_FacobStatusHdr ~
LD_S3Pct Ld__SnSAR3 LC_F1Status LD_F1Pct Ld__FoSAR1 LC_F2Status LD_F2Pct ~
Ld__FoSAR2 LC_F3Status LD_F3Pct Ld__FoSAR3 LC_PolicyStatus 
&Scoped-define List-2 LD__Sum_Insured LD__NetPremium LC_distribution ~
LD__Sum_at_Risk LD__FacSAR Ld__QsSAR Ld__SnSAR1 Ld__SnSAR2 Ld__SnSAR3 ~
Ld__FoSAR1 Ld__FoSAR2 Ld__FoSAR3 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Facultative 
     LABEL "Facultative Cessions" 
     SIZE 22.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE CB_RecType AS CHARACTER FORMAT "X(256)":U INITIAL "All Cessions" 
     LABEL "Display" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "All Cessions","Premium Cessions Only","All Claim Cessions","Claim Payments Only","Claim Recoveries Only","Cash Loss Transactions" 
     DROP-DOWN-LIST
     SIZE 34.8 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CessionType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cession is" 
      VIEW-AS TEXT 
     SIZE 19.6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ClaimNo AS CHARACTER FORMAT " X(256)":U 
     LABEL "Claim#" 
      VIEW-AS TEXT 
     SIZE 41.4 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_COBRisk AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 51.8 BY .62 TOOLTIP "Class of Bus. Risk Category"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "Sum Insured" 
      VIEW-AS TEXT 
     SIZE 11 BY .62 TOOLTIP "Currency"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_CurPolStatus AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 27.8 BY .62 TOOLTIP "Current Policy Status"
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_distribution AS CHARACTER FORMAT " X(256)":U INITIAL "  Cession Distribution" 
      VIEW-AS TEXT 
     SIZE 27.2 BY .62
     BGCOLOR 12 FGCOLOR 15 FONT 6 NO-UNDO.

DEFINE VARIABLE LC_Evaluation AS CHARACTER FORMAT "X(256)":U 
     LABEL "Evaluated" 
      VIEW-AS TEXT 
     SIZE 19.6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_F1Status AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 22.2 BY .62
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_F2Status AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 22.2 BY .62
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_F3Status AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 22.2 BY .62
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_FacobStatusHdr AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 22.2 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_Holder AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 89 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 60.6 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolicyStatus AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy Status" 
      VIEW-AS TEXT 
     SIZE 41.4 BY .62
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(3)":U 
     LABEL "Policy No" 
      VIEW-AS TEXT 
     SIZE 8.8 BY .62
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_ProductName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 71.8 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RecSign AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cession Type" 
     VIEW-AS FILL-IN 
     SIZE 40.8 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_RIPRisk AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 51.8 BY .62 TOOLTIP "R/I Path Risk Category"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SameCtg AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 15.2 BY .62 TOOLTIP "R/I Risk Status"
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SARBase AS CHARACTER FORMAT "X(256)":U 
     LABEL "Based on" 
      VIEW-AS TEXT 
     SIZE 29.6 BY .62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_StatusDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 21 BY .62 TOOLTIP "Cession Status"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_AccSumatRisk AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "SAR" 
      VIEW-AS TEXT 
     SIZE 19.6 BY .62 TOOLTIP "Accumulation Sum at Risk in Policy C/Y"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_F1Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "F1" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_F2Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "F2" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_F3Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "F3" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_S1Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "S1" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_S2Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "S2" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_S3Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "S3" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD__FacSAR AS DECIMAL FORMAT " >>>,>>>,>>>,>>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 12 .

DEFINE VARIABLE Ld__FoSAR1 AS DECIMAL FORMAT " >>>,>>>,>>>,>>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE Ld__FoSAR2 AS DECIMAL FORMAT " >>>,>>>,>>>,>>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE Ld__FoSAR3 AS DECIMAL FORMAT " >>>,>>>,>>>,>>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD__NetPremium AS DECIMAL FORMAT " ->,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Net Premium" 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 1 FGCOLOR 15 .

DEFINE VARIABLE Ld__QsSAR AS DECIMAL FORMAT " >>>,>>>,>>>,>>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE Ld__SnSAR1 AS DECIMAL FORMAT " >>>,>>>,>>>,>>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE Ld__SnSAR2 AS DECIMAL FORMAT " >>>,>>>,>>>,>>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE Ld__SnSAR3 AS DECIMAL FORMAT " >>>,>>>,>>>,>>>" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD__Sum_at_Risk AS DECIMAL FORMAT " >>>,>>>,>>>,>>9" INITIAL 0 
     LABEL "Sum at Risk" 
      VIEW-AS TEXT 
     SIZE 19 BY .62 TOOLTIP "Sum at Risk Amount"
     BGCOLOR 1 FGCOLOR 15 .

DEFINE VARIABLE LD__Sum_Insured AS DECIMAL FORMAT " >>>,>>>,>>>,>>9" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 19 BY .62 TOOLTIP "Sum Insured Amount"
     BGCOLOR 1 FGCOLOR 15 .

DEFINE VARIABLE LI_Holder AS INTEGER FORMAT " >>>>>>>" INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_PolicyNo AS INTEGER FORMAT " >>>>>>>9" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 14 .

DEFINE VARIABLE LI_PolicySeq AS INTEGER FORMAT " 9999" INITIAL 0 
      VIEW-AS TEXT 
     SIZE 7.4 BY .62
     BGCOLOR 1 FGCOLOR 11 .

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.4 BY 2.81.

DEFINE RECTANGLE RECT-100
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.4 BY .91
     BGCOLOR 12 .

DEFINE VARIABLE LL_Accumulation AS LOGICAL INITIAL no 
     LABEL "Accumulation":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .62 TOOLTIP "Checked if Accumulation Applies"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.4 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Proposal AS LOGICAL INITIAL no 
     LABEL "Proposal":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.8 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_ShowAll AS LOGICAL INITIAL yes 
     LABEL "Show All Policy Images Cessions" 
     VIEW-AS TOGGLE-BOX
     SIZE 35 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      POLATM, 
      COVERAGE SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CESSION, 
      POLCOM, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW MAIN-WIN _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage" FORMAT "X(50)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      POLATM.SI_Amt COLUMN-LABEL "  Sum Insured" FORMAT ">>>,>>>,>>>,>>9":U
      POLATM.Prm_Rate COLUMN-LABEL "Rate/mil" FORMAT ">,>>9.9999":U
      POLATM.SAR_Amt FORMAT "->>>,>>>,>>>,>>9":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 81 BY 5.24
         BGCOLOR 15 FGCOLOR 4 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (IF (POLCOM.Rec_Type = "0") THEN POLCOM.Proposal ELSE 0) COLUMN-LABEL "Proposal" FORMAT ">>>>>>>>":U
      CESSION.EndorsNo COLUMN-LABEL "Endors#" FORMAT ">>>>>>>>":U
            COLUMN-FONT 4
      (IF POLCOM.Pol_SerNo = LI_PolSerNo THEN "*" ELSE "") COLUMN-LABEL "S" FORMAT "X(1)":U
            COLUMN-FONT 4
      CESSION.CSerNo COLUMN-LABEL "Reference#" FORMAT ">>>>>>>>9":U
            WIDTH 13
      (CESSION.Class_Code +  "-"  + string(CESSION.Path_Seq,"999")) COLUMN-LABEL "R / I Path" FORMAT "X(11)":U
      IF (CESSION.Rec_Sign > "3") THEN (?) ELSE (CESSION.C_Inception) COLUMN-LABEL "Incep.Date" FORMAT "99/99/9999":U
      IF (CESSION.Rec_Sign > "3") THEN (?) ELSE (CESSION.C_Expiry) COLUMN-LABEL "  E x p i r y" FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(6)":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (IF CESSION.NetPremium > 0 THEN " + " ELSE " - ") COLUMN-LABEL "(*)" FORMAT "X(3)":U
            WIDTH 4.6
      CESSION.NetPremium COLUMN-LABEL " Cession Amount" FORMAT "->,>>>,>>>,>>9.99<":U
            WIDTH 19.6 COLUMN-FGCOLOR 4 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (IF (CESSION.FacPct = 0) THEN ("") ELSE (String(CESSION.FacPct,">>9.99"))) COLUMN-LABEL "Fac. %" FORMAT "X(6)":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      (IF (CESSION.QsPct = 0) THEN ("") ELSE (String(CESSION.QsPct,">>9.99"))) COLUMN-LABEL "Q/S. %" FORMAT "X(6)":U
            WIDTH 7.2 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      (IF (CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] = 0) THEN "" ELSE (string(Round(((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100)  / CESSION.Sum_at_Risk,2),">>9.99"))) COLUMN-LABEL "Surp%" FORMAT "X(6)":U
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      (IF ((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) = 0) THEN "" ELSE (string(Round(((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100) / CESSION.Sum_at_Risk,2),">>9.99"))) COLUMN-LABEL "Facob" FORMAT "X(6)":U
            WIDTH 6.2 COLUMN-FGCOLOR 3 LABEL-FGCOLOR 3 LABEL-BGCOLOR 15
  ENABLE
      CESSION.CSerNo
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 138.4 BY 8.76
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Edit AT ROW 1.24 COL 117.8 HELP
          "Reports"
     B_Delete AT ROW 1.24 COL 123.6 HELP
          "Reports"
     B_Reports AT ROW 1.24 COL 129.2 HELP
          "Reports"
     B_Done AT ROW 1.24 COL 134.8 HELP
          "Done"
     Bn_Facultative AT ROW 2.52 COL 117.6 HELP
          "See Facultative Cessions"
     CB_RecType AT ROW 3.76 COL 11 COLON-ALIGNED
     LL_ShowAll AT ROW 4.19 COL 106
     MAIN-BRW AT ROW 4.91 COL 2.8 HELP
          "Policy R/I Cessions"
     LC_RecSign AT ROW 13.76 COL 17.8 COLON-ALIGNED
     LL_Accumulation AT ROW 14.86 COL 13 HELP
          "Policy is Member of an Accumulation Card?"
     CESSION.SpcFac AT ROW 17.48 COL 103.8
          LABEL " in Excess of:"
          VIEW-AS TOGGLE-BOX
          SIZE 18.6 BY .62 TOOLTIP "Excess of Loss Facultative?"
     LL_Proposal AT ROW 17.52 COL 34.8 HELP
          "Proposal Record"
     LL_Amendment AT ROW 17.52 COL 48.4 HELP
          "Amendment"
     POLCOM.OldSystem AT ROW 17.52 COL 64.4
          LABEL "Old"
          VIEW-AS TOGGLE-BOX
          SIZE 7.8 BY .62 TOOLTIP "Old System Policy"
          FGCOLOR 3 FONT 4
     COVER-BRW AT ROW 18.91 COL 3 HELP
          "Risks"
     LC_Product AT ROW 1.14 COL 11 COLON-ALIGNED HELP
          "Enter Product Code"
     LI_PolicyNo AT ROW 1.14 COL 20.4 COLON-ALIGNED HELP
          "Policy No" NO-LABEL
     LI_PolicySeq AT ROW 1.14 COL 34 COLON-ALIGNED HELP
          "Policy No" NO-LABEL
     LC_ProductName AT ROW 1.14 COL 43.8 NO-LABEL
     LI_Holder AT ROW 1.86 COL 11 COLON-ALIGNED HELP
          "Policy Holder PIN"
     LC_Holder AT ROW 1.86 COL 24.6 COLON-ALIGNED NO-LABEL
     LI_InsPIN AT ROW 2.57 COL 11 COLON-ALIGNED
     LC_Insured AT ROW 2.57 COL 24.6 COLON-ALIGNED NO-LABEL
     LC_CurPolStatus AT ROW 2.57 COL 85.8 COLON-ALIGNED NO-LABEL
     POLCOM.Inception AT ROW 3.29 COL 78 COLON-ALIGNED
          LABEL "Period-From" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception"
          BGCOLOR 3 FGCOLOR 15 
     POLCOM.EndInception AT ROW 3.29 COL 99.6 COLON-ALIGNED
          LABEL "A.Inc"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Amendment Inception"
          BGCOLOR 3 FGCOLOR 14 
     POLCOM.Expiry AT ROW 3.95 COL 78 COLON-ALIGNED
          LABEL "To"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry"
          BGCOLOR 3 FGCOLOR 15 
     LC_CessionType AT ROW 13.76 COL 74.4 COLON-ALIGNED
     LC_SARBase AT ROW 13.76 COL 109.8 COLON-ALIGNED
     LC_Evaluation AT ROW 14.43 COL 74.4 COLON-ALIGNED
     LC_CurCode AT ROW 14.43 COL 109.8 COLON-ALIGNED
     LD__Sum_Insured AT ROW 14.43 COL 120.6 COLON-ALIGNED NO-LABEL
     LD_AccSumatRisk AT ROW 14.86 COL 39 COLON-ALIGNED
     CESSION.ACardNo AT ROW 14.86 COL 43.6 COLON-ALIGNED
          LABEL "Card No" FORMAT " >>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 15 BY .62 TOOLTIP "Accumulation Card no"
          BGCOLOR 7 FGCOLOR 10 
     LD__NetPremium AT ROW 15.24 COL 120.6 COLON-ALIGNED
     LC_distribution AT ROW 15.38 COL 73.8 COLON-ALIGNED NO-LABEL
     CESSION.Pol_SerNo AT ROW 15.52 COL 11 COLON-ALIGNED
          LABEL "(=S) s/n" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Serial#"
          FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.6 BY 23.29
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     CESSION.ACPolShare AT ROW 15.52 COL 43.6 COLON-ALIGNED FORMAT " >>9.99%"
           VIEW-AS TEXT 
          SIZE 15 BY .62 TOOLTIP "Policy Share of Accumulation Card"
          BGCOLOR 2 FGCOLOR 15 
     LD__Sum_at_Risk AT ROW 16.05 COL 120.6 COLON-ALIGNED
     CESSION.Risk_No AT ROW 16.19 COL 11 COLON-ALIGNED
          LABEL "COB Risk" FORMAT " >>>9"
           VIEW-AS TEXT 
          SIZE 7.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_COBRisk AT ROW 16.19 COL 19 COLON-ALIGNED NO-LABEL
     CESSION.FacPct AT ROW 16.76 COL 109.8 COLON-ALIGNED
          LABEL "Facultative" FORMAT " >>9.99%"
           VIEW-AS TEXT 
          SIZE 10.4 BY .62
          BGCOLOR 15 FGCOLOR 12 
     LD__FacSAR AT ROW 16.76 COL 120.6 COLON-ALIGNED NO-LABEL
     CESSION.Risk_ID AT ROW 16.86 COL 11 COLON-ALIGNED
          LABEL "R/I Risk" FORMAT " 99"
           VIEW-AS TEXT 
          SIZE 7.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_RIPRisk AT ROW 16.86 COL 19 COLON-ALIGNED NO-LABEL
     LC_SameCtg AT ROW 16.86 COL 71 COLON-ALIGNED NO-LABEL
     CESSION.SpcFacSAR AT ROW 17.48 COL 120.6 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 19 BY .62 TOOLTIP "Excess of Loss Facultative"
          BGCOLOR 1 FGCOLOR 14 
     LC_StatusDesc AT ROW 17.52 COL 11 COLON-ALIGNED
     CESSION.Created_on AT ROW 18.19 COL 11 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Cession Creation date"
          FGCOLOR 4 
     POLCOM.Issued AT ROW 18.19 COL 43.6 COLON-ALIGNED
          LABEL "Issued on"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Issue Date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Und_Yr AT ROW 18.19 COL 57.8 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 7 BY .62 TOOLTIP "U/Year"
          BGCOLOR 7 FGCOLOR 11 
     CESSION.RI_Ret AT ROW 18.19 COL 96 COLON-ALIGNED
          LABEL "Retained(Q/S limit)" FORMAT " >>9%"
           VIEW-AS TEXT 
          SIZE 8.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     CESSION.QsPct AT ROW 18.19 COL 109.8 COLON-ALIGNED
          LABEL "Q/S" FORMAT " >>9.99%"
           VIEW-AS TEXT 
          SIZE 10.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     Ld__QsSAR AT ROW 18.19 COL 120.6 COLON-ALIGNED NO-LABEL
     LD_S1Pct AT ROW 18.86 COL 109.8 COLON-ALIGNED
     Ld__SnSAR1 AT ROW 18.86 COL 120.6 COLON-ALIGNED NO-LABEL
     LD_S2Pct AT ROW 19.52 COL 109.8 COLON-ALIGNED
     Ld__SnSAR2 AT ROW 19.52 COL 120.6 COLON-ALIGNED NO-LABEL
     LC_FacobStatusHdr AT ROW 20.19 COL 83.2 COLON-ALIGNED NO-LABEL
     LD_S3Pct AT ROW 20.19 COL 109.8 COLON-ALIGNED
     Ld__SnSAR3 AT ROW 20.19 COL 120.6 COLON-ALIGNED NO-LABEL
     LC_F1Status AT ROW 20.86 COL 83.2 COLON-ALIGNED NO-LABEL
     LD_F1Pct AT ROW 20.86 COL 109.8 COLON-ALIGNED
     Ld__FoSAR1 AT ROW 20.86 COL 120.6 COLON-ALIGNED NO-LABEL
     LC_F2Status AT ROW 21.52 COL 83.2 COLON-ALIGNED NO-LABEL
     LD_F2Pct AT ROW 21.52 COL 109.8 COLON-ALIGNED
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.6 BY 23.29
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     Ld__FoSAR2 AT ROW 21.52 COL 120.6 COLON-ALIGNED NO-LABEL
     LC_F3Status AT ROW 22.19 COL 83.2 COLON-ALIGNED NO-LABEL
     LD_F3Pct AT ROW 22.19 COL 109.8 COLON-ALIGNED
     Ld__FoSAR3 AT ROW 22.19 COL 120.6 COLON-ALIGNED NO-LABEL
     LC_PolicyStatus AT ROW 22.86 COL 98.2 COLON-ALIGNED
     LC_ClaimNo AT ROW 23.52 COL 98.2 COLON-ALIGNED
     RECT-1 AT ROW 1.1 COL 116.6
     RECT-100 AT ROW 15.24 COL 75.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.6 BY 23.29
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
         TITLE              = "R/I Path Cessions"
         COLUMN             = 4
         ROW                = 1.95
         HEIGHT             = 23.29
         WIDTH              = 141.6
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = yes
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
/* BROWSE-TAB MAIN-BRW LL_ShowAll MAIN-FRAME */
/* BROWSE-TAB COVER-BRW OldSystem MAIN-FRAME */
/* SETTINGS FOR FILL-IN CESSION.ACardNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       CESSION.ACardNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CESSION.ACPolShare IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-FORMAT                                      */
ASSIGN 
       CESSION.ACPolShare:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Facultative IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE COVER-BRW IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       COVER-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN CESSION.Created_on IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN CESSION.FacPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN POLCOM.Issued IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN LC_CessionType IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_ClaimNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ClaimNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_COBRisk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_CurPolStatus IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_distribution IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
ASSIGN 
       LC_distribution:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Evaluation IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_F1Status IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_F2Status IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_F3Status IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_FacobStatusHdr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_Holder IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_PolicyStatus IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ProductName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_RecSign IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_RIPRisk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_SameCtg IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_SARBase IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_StatusDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LD_AccSumatRisk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_AccSumatRisk:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_F1Pct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LD_F2Pct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LD_F3Pct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LD_S1Pct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LD_S2Pct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LD_S3Pct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LD__FacSAR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN Ld__FoSAR1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN Ld__FoSAR2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN Ld__FoSAR3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN LD__NetPremium IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN Ld__QsSAR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN Ld__SnSAR1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN Ld__SnSAR2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN Ld__SnSAR3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN LD__Sum_at_Risk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN LD__Sum_Insured IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
/* SETTINGS FOR FILL-IN LI_Holder IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PolicyNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_PolicySeq IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Accumulation IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Accumulation:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Amendment IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR TOGGLE-BOX LL_Proposal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR TOGGLE-BOX POLCOM.OldSystem IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.Pol_SerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.QsPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CESSION.Risk_ID IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.Risk_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.RI_Ret IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR TOGGLE-BOX CESSION.SpcFac IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.SpcFacSAR IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Und_Yr IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COVER-BRW
/* Query rebuild information for BROWSE COVER-BRW
     _TblList          = "ims.POLATM,ims.COVERAGE OF ims.POLATM"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLATM.Pol_SerNo = POLCOM.Pol_SerNo
 AND POLATM.Class_Code = FACESS.Class_Code
 AND (POLATM.SMA_No = li_smano or li_smano = 0)"
     _FldNameList[1]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Coverage" "X(50)" "character" ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLATM.SI_Amt
"POLATM.SI_Amt" "  Sum Insured" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLATM.Prm_Rate
"POLATM.Prm_Rate" "Rate/mil" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   = ims.POLATM.SAR_Amt
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CESSION,ims.POLCOM WHERE ims.CESSION ...,ims.CURRENCY OF ims.CESSION"
     _Options          = "NO-LOCK"
     _Where[1]         = "CESSION.Product = LC_Product
 AND CESSION.Policy_No = LI_PolicyNo
"
     _JoinCode[2]      = "POLCOM.Pol_SerNo = CESSION.Pol_SerNo"
     _FldNameList[1]   > "_<CALC>"
"(IF (POLCOM.Rec_Type = ""0"") THEN POLCOM.Proposal ELSE 0)" "Proposal" ">>>>>>>>" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"CESSION.EndorsNo" "Endors#" ">>>>>>>>" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF POLCOM.Pol_SerNo = LI_PolSerNo THEN ""*"" ELSE """")" "S" "X(1)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CESSION.CSerNo
"CESSION.CSerNo" "Reference#" ? "integer" ? ? ? ? ? ? yes ? no no "13" yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"(CESSION.Class_Code +  ""-""  + string(CESSION.Path_Seq,""999""))" "R / I Path" "X(11)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"IF (CESSION.Rec_Sign > ""3"") THEN (?) ELSE (CESSION.C_Inception)" "Incep.Date" "99/99/9999" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"IF (CESSION.Rec_Sign > ""3"") THEN (?) ELSE (CESSION.C_Expiry)" "  E x p i r y" "99/99/9999" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/Y" "X(6)" "character" 15 4 4 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"(IF CESSION.NetPremium > 0 THEN "" + "" ELSE "" - "")" "(*)" "X(3)" ? ? ? ? ? ? ? no ? no no "4.6" yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"CESSION.NetPremium" " Cession Amount" "->,>>>,>>>,>>9.99<" ? ? 4 ? 15 4 ? no ? no no "19.6" yes no no "U" "" ""
     _FldNameList[11]   > "_<CALC>"
"(IF (CESSION.FacPct = 0) THEN ("""") ELSE (String(CESSION.FacPct,"">>9.99"")))" "Fac. %" "X(6)" ? 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > "_<CALC>"
"(IF (CESSION.QsPct = 0) THEN ("""") ELSE (String(CESSION.QsPct,"">>9.99"")))" "Q/S. %" "X(6)" ? ? 9 ? 15 9 ? no ? no no "7.2" yes no no "U" "" ""
     _FldNameList[13]   > "_<CALC>"
"(IF (CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] = 0) THEN """" ELSE (string(Round(((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100)  / CESSION.Sum_at_Risk,2),"">>9.99"")))" "Surp%" "X(6)" ? ? ? ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[14]   > "_<CALC>"
"(IF ((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) = 0) THEN """" ELSE (string(Round(((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100) / CESSION.Sum_at_Risk,2),"">>9.99"")))" "Facob" "X(6)" ? ? 3 ? 15 3 ? no ? no no "6.2" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON CTRL-C OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facultative
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facultative MAIN-WIN
ON CHOOSE OF Bn_Facultative IN FRAME MAIN-FRAME /* Facultative Cessions */
DO:
   RUN insur\FacPol.w (CESSION.Pol_SerNo).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DeleteCession.
   IF RETURN-VALUE = "" THEN DO:
      RUN OpenQuery.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN insur\re\U-RICess.w (RECID(CESSION)).
   RUN OpenQuery.
   REPOSITION MAIN-BRW TO RECID LR_CESSION NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN PrintCessions.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_RecType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_RecType MAIN-WIN
ON VALUE-CHANGED OF CB_RecType IN FRAME MAIN-FRAME /* Display */
DO:
   ASSIGN CB_RecType.
   CASE CB_RecType:
        WHEN "All Cessions" THEN DO:
             ASSIGN cFromRecSign   = "0"
                    cToRecSign     = "9".
         END.
        WHEN "Premium Cessions Only" THEN DO:
             ASSIGN cFromRecSign   = "0"
                    cToRecSign     = "3".
         END.
        WHEN "All Claim Cessions" THEN DO:
             ASSIGN cFromRecSign   = "6"
                    cToRecSign     = "9".
         END.
        WHEN "Claim Payments Only" THEN DO:
             ASSIGN cFromRecSign   = "7"
                    cToRecSign     = "7".
         END.
        WHEN "Claim Recoveries Only" THEN DO:
             ASSIGN cFromRecSign   = "8"
                    cToRecSign     = "8".
         END.
        WHEN "Cash Loss Transactions" THEN DO:
             ASSIGN cFromRecSign   = "6"
                    cToRecSign     = "6".
         END.
   END CASE.
   RUN OpenQuery.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&Scoped-define SELF-NAME COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON ENTRY OF COVER-BRW IN FRAME MAIN-FRAME
DO:
  {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON VALUE-CHANGED OF COVER-BRW IN FRAME MAIN-FRAME
DO:
  DEFINE VARIABLE ld_sar_ratio AS DEC NO-UNDO.
  IF AVAILABLE polatm THEN DO:
     ASSIGN LC_distribution = "  Covers Distribution"
            Ld__Sum_Insured = POLATM.SI_AMT
            Ld__NetPremium  = POLATM.AnnRIPrem
            Ld__Sum_at_Risk = (IF POLATM.SAR_Amt < 0 THEN POLATM.SI_AMT ELSE POLATM.SAR_Amt)
            ld_sar_ratio    = Ld__Sum_at_Risk / CESSION.SUM_at_risk
            Ld__FacSAR      = ROUND(CESSION.FACSAR   * ld_sar_ratio ,0)
            Ld__QsSAR       = ROUND(CESSION.QSSAR    * ld_sar_ratio ,0)
            Ld__SnSAR1      = ROUND(CESSION.SnSar[1] * ld_sar_ratio ,0)
            Ld__SnSAR2      = ROUND(CESSION.SnSar[2] * ld_sar_ratio ,0)
            Ld__SnSAR3      = ROUND(CESSION.SnSar[3] * ld_sar_ratio ,0)
            Ld__FoSAR1      = ROUND(CESSION.FoSar[1] * ld_sar_ratio ,0)
            Ld__FoSAR2      = ROUND(CESSION.FoSar[2] * ld_sar_ratio ,0)
            Ld__FoSAR3      = ROUND(CESSION.FoSar[3] * ld_sar_ratio ,0).
       ASSIGN COVER-BRW:TOOLTIP = COVERAGE.Eng_Desc.
       DISPLAY {&LIST-2} WITH FRAME MAIN-FRAME.
  END.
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


&Scoped-define SELF-NAME LL_Proposal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Proposal MAIN-WIN
ON VALUE-CHANGED OF LL_Proposal IN FRAME MAIN-FRAME /* Proposal */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ShowAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowAll MAIN-WIN
ON VALUE-CHANGED OF LL_ShowAll IN FRAME MAIN-FRAME /* Show All Policy Images Cessions */
DO:
   ASSIGN LL_ShowAll.
   IF LL_ShowAll THEN DO:
       ASSIGN iFromPolSerNo  = 0
              iToPolSerNo    = 999999999.
   END.
   ELSE DO:
       ASSIGN iFromPolSerNo = PI_PolSerNo
              iToPolSerNo   = PI_PolSerNo.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  /* APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CESSION THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN Ld__Sum_Insured = CESSION.Sum_Insured
             Ld__NetPremium  = CESSION.NetPremium
             Ld__Sum_at_Risk = CESSION.Sum_at_Risk
             Ld__FacSAR      = CESSION.FacSAR
             Ld__QsSAR       = CESSION.QsSAR
             Ld__SnSAR1      = CESSION.SnSAR[1]
             Ld__SnSAR2      = CESSION.SnSAR[2]
             Ld__SnSAR3      = CESSION.SnSAR[3]
             Ld__FoSAR1      = CESSION.FoSAR[1] 
             Ld__FoSAR2      = CESSION.FoSAR[2] 
             Ld__FoSAR3      = CESSION.FoSAR[3]
             LC_distribution = "  Cession Distribution".
          
      ASSIGN LC_AccumList = CESSION.AccumList
             LR_CESSION = RECID(CESSION)
             LI_InsPIN      = (IF CESSION.PIN = 0 THEN POLCOM.InsPIN ELSE CESSION.PIN)
             LC_AccumList = (IF LC_AccumList = "" THEN "0,0,0,0,0,0,0,0,0" ELSE LC_AccumList)
             LD_AccSAR    = DECIMAL(ENTRY(1, LC_AccumList))
             LD_AccSumatRisk = LD_AccSAR
             LD_AccFac    = DECIMAL(ENTRY(2, LC_AccumList))
             LD_AccQS     = DECIMAL(ENTRY(3, LC_AccumList))
             LD_AccSn[1]  = DECIMAL(ENTRY(4, LC_AccumList))
             LD_AccSn[2]  = DECIMAL(ENTRY(5, LC_AccumList))
             LD_AccSn[3]  = DECIMAL(ENTRY(6, LC_AccumList))
             LD_AccFn[1]  = DECIMAL(ENTRY(7, LC_AccumList))
             LD_AccFn[2]  = DECIMAL(ENTRY(8, LC_AccumList))
             LD_AccFn[3]  = DECIMAL(ENTRY(9, LC_AccumList))
             LC_CurCode      = CURRENCY.Cur_Short
             LL_Accumulation = (CESSION.ACardNo > 0) OR (LD_AccSAR > 0)
             LI_Work         = (POLCOM.Policy_Seq MODULO 100)
             LL_Proposal     = (POLCOM.Rec_Type = "0")
             LL_Amendment    = (LI_Work > 0)
             Bn_Facultative:SENSITIVE = (POLCOM.Fac_Share > 0) OR
                                        (CESSION.FacPct > 0)
             LC_SARBase      = ENTRY(INTEGER(CESSION.SAR_Base),
                               "Sum Insured,Max.Probable Loss,Greatest Risk")
             LC_StatusDesc   = ENTRY(INDEX("01289",CESSION.CessStatus),
                  "Pending,Needs Facultative,Waiting for R/I,Rejected,Proceed")
             dRemainingSAR = (IF CESSION.SpcFac THEN CESSION.SpcFacSAR ELSE CESSION.Sum_at_Risk)
             LD_S1Pct = Round(Ld__SnSAR1 * 100 / dRemainingSAR, 2)
             LD_S2Pct = Round(Ld__SnSAR2 * 100 / dRemainingSAR, 2)
             LD_S3Pct = Round(Ld__SnSAR3 * 100 / dRemainingSAR, 2)
             LD_F1Pct = Round(Ld__FoSAR1 * 100 / dRemainingSAR, 2)
             LD_F2Pct = Round(Ld__FoSAR2 * 100 / dRemainingSAR, 2)
             LD_F3Pct = Round(Ld__FoSAR3 * 100 / dRemainingSAR, 2)
             LI_Work       = (IF CESSION.UW_Eval = 0 THEN 5 ELSE CESSION.UW_Eval)
             LC_Evaluation = ENTRY(LI_Work, "Very Bad,Bad,Acceptable,Good,Very Good")
             LC_F1Status   = ENTRY(INTEGER(Cession.FoStatus[1]) + 1, LC_FacobStatus)
             LC_F2Status   = ENTRY(INTEGER(Cession.FoStatus[2]) + 1, LC_FacobStatus)
             LC_F3Status   = ENTRY(INTEGER(Cession.FoStatus[3]) + 1, LC_FacobStatus)
             LC_FacobStatusHdr = (IF (Ld__FoSAR1 + Ld__FoSAR2 + Ld__FoSAR3) > 0
                                     THEN "FACOB Status" ELSE "")
             .
      IF PRODUCT.ALProduct THEN DO:
         IF cession.pin = 0 OR cession.pin = polcom.inspin 
            THEN ASSIGN li_smano = 1.
            ELSE ASSIGN li_smano = 2.
      END.
      RUN lib\GetPName.p (LI_InsPIN, no, OUTPUT LC_Insured).
      DISPLAY LI_InsPIN LC_Insured WITH FRAME MAIN-FRAME.

      FIND COBRISK WHERE COBRISK.Class_Code = CESSION.Class_Code
                     AND COBRISK.Risk_No    = CESSION.Risk_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COBRISK THEN
         ASSIGN LC_COBRisk = "*** Error - COB Risk Not Found! ***".
      ELSE
         ASSIGN LC_COBRisk = COBRISK.Risk_Name.

      FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code
                      AND RIPTHRSK.Path_Seq   = CESSION.Path_Seq 
                      AND RIPTHRSK.Risk_ID    = CESSION.Risk_ID NO-LOCK NO-ERROR.
      IF NOT AVAILABLE RIPTHRSK THEN
         ASSIGN LC_RIPRisk = "*** Error - R/I Path Risk Not Found! ***".
      ELSE
         ASSIGN LC_RIPRisk = RIPTHRSK.Descr.
      ASSIGN LC_SameCtg = " OK"
             LC_COBRisk:TOOLTIP = "Class of Bus. Risk Category".
      FIND RICOBRSK WHERE RICOBRSK.Class_Code = CESSION.Class_Code
                      AND RICOBRSK.Path_Seq   = CESSION.Path_Seq
                      AND RICOBRSK.Risk_No    = CESSION.Risk_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE RICOBRSK THEN DO:
         ASSIGN LC_SameCtg = "(was Excluded)"
                LC_COBRisk:TOOLTIP = "Class of Bus. Risk was EXCLUDED!".
      END.
      ELSE DO:
         IF RICOBRSK.Risk_ID <> CESSION.Risk_ID THEN
            ASSIGN LC_SameCtg = "(Different)"
                   LC_RIPRisk:TOOLTIP = "R/I Path Risk Category"
                   LC_COBRisk:TOOLTIP = "Class of Bus. Risk Link was DIFFERENT!".
      END.
      RUN lib\GetFull.p  ("_RI-CESSION-SIGN", CESSION.Rec_Sign, "0", no, 
                          OUTPUT LC_RecSign).
      ASSIGN LC_RecSign:BGCOLOR = INTEGER(ENTRY(INTEGER(CESSION.Rec_Sign) + 1, "9,9,9,9,4,4,4,12,3"))
             Ld__NetPremium:BGCOLOR = LC_RecSign:BGCOLOR.
      IF CESSION.Rec_Sign > "3" THEN DO:
         LC_ClaimNo = "Not Found!".
         FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = CESSION.CSerNo NO-LOCK NO-ERROR.
         IF AVAILABLE CLAIMDET THEN DO:
            ASSIGN LC_RecSign = "Claim " + ENTRY(INTEGER(CLAIMDET.RecType),",X/Fees,L/Fees,Payment,Recovery").
            IF (CLAIMDET.RecType < "5" AND
                CESSION.NetPremium > 0) OR
               (CLAIMDET.RecType = "5" AND
                CESSION.NetPremium < 0) THEN 
                LC_RecSign = LC_RecSign + " Cancellation".
            FIND CLAIMS WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo NO-LOCK NO-ERROR.
            IF AVAILABLE CLAIMS THEN
               LC_ClaimNo = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" +
                            TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")).
         END.
         DISPLAY LC_ClaimNo WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LC_ClaimNo IN FRAME MAIN-FRAME.
      END.
      RUN lib\GetFull.p  ("_RI-CESSION-TYPE", CESSION.Rec_Type, "0", no, 
                          OUTPUT LC_CessionType).      
      ASSIGN Ld__NetPremium:LABEL = ENTRY(INTEGER(CESSION.Rec_Sign) + 1,
             "Net Premium,Net Premium,Net Premium,Net Premium,,,Cash Loss,Claim Amount,Recovery Amount").
      IF LL_Proposal THEN DO:
         ASSIGN LC_PolicyStatus:LABEL = "Prop. Status".
         RUN lib\GetFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, 
                            OUTPUT LC_PolicyStatus).
      END.
      ELSE
         ASSIGN LC_PolicyStatus:LABEL = "Policy Status"
                LC_PolicyStatus = LC_CurPolStatus.
      
      OPEN QUERY COVER-BRW 
             FOR EACH POLATM WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
                               AND POLATM.Class_Code = CESSION.Class_Code 
                               AND (POLATM.SMA_No = li_smano or li_smano = 0) NO-LOCK, 
                 EACH COVERAGE OF POLATM NO-LOCK.
      
      DISPLAY {&LIST-1} LC_SameCtg.
      ENABLE LL_Proposal LL_Amendment POLCOM.OldSystem WITH FRAME MAIN-FRAME.
      IF LL_Accumulation THEN DO:
         IF PRODUCT.Ins_Person THEN DO:
            HIDE    CESSION.ACardNo CESSION.ACPolShare IN FRAME MAIN-FRAME.
            DISPLAY LL_Accumulation LD_AccSumatRisk  WITH FRAME MAIN-FRAME.
         END.
         ELSE DO:
            HIDE    LD_AccSumatRisk IN FRAME MAIN-FRAME.
            DISPLAY LL_Accumulation CESSION.ACardNo CESSION.ACPolShare WITH FRAME MAIN-FRAME.
         END.
         ENABLE LL_Accumulation WITH FRAME MAIN-FRAME.
      END.
      ELSE
         HIDE LL_Accumulation LD_AccSumatRisk CESSION.ACardNo CESSION.ACPolShare
           IN FRAME MAIN-FRAME.
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN LC_CurCode    = ""
             LC_Evaluation = ""
             LC_FacobStatusHdr = ""
             Bn_Facultative:SENSITIVE = no.
      OPEN QUERY COVER-BRW 
             FOR EACH POLATM WHERE POLATM.Pol_SerNo  = ?
                               AND POLATM.Class_Code = ? 
                               AND (POLATM.SMA_No = li_smano or li_smano = 0) NO-LOCK,
                 EACH COVERAGE OF POLATM NO-LOCK.
      HIDE {&LIST-1}
           LD_AccSumatRisk CESSION.ACardNo CESSION.ACPolShare.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem MAIN-WIN
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME MAIN-FRAME /* Old */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.SpcFac
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.SpcFac MAIN-WIN
ON VALUE-CHANGED OF CESSION.SpcFac IN FRAME MAIN-FRAME /*  in Excess of: */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* HOUSEKEEPING Code */
FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLCOM  THEN RETURN "ERROR".
FIND PRODUCT OF POLCOM NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".

ASSIGN MAIN-WIN:TITLE = "Policy / Proposal Reinsurance Cessions"
       CESSION.CSerno:READ-ONLY IN BROWSE MAIN-BRW = yes
       LC_Product     = POLCOM.Product
       LI_PolicyNo    = POLCOM.Policy_No
       LI_PolicySeq   = POLCOM.Policy_Seq
       LI_PolSerNo    = POLCOM.Pol_SerNo
       LI_Holder      = POLCOM.PIN
       LI_InsPIN      = POLCOM.InsPIN
       LC_ProductName = PRODUCT.Prod_Desc
       li_smano       = 0 
       LC_Insured     = ""
       iFromPolSerNo  = 0
       iToPolSerNo    = 999999999
       cFromRecSign   = "0"
       cToRecSign     = "9".

IF PRODUCT.ALProduct THEN ASSIGN li_smano = 1.

IF POLCOM.InsPIN > 0 THEN 
   RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_Insured).
RUN lib\GetPName.p (POLCOM.PIN,    no, OUTPUT LC_Holder).

FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "1" 
                      AND B-POLCOM.Product   = LC_Product
                      AND B-POLCOM.Policy_No = LI_PolicyNo
                       NO-LOCK NO-ERROR.
IF NOT AVAILABLE B-POLCOM 
   THEN ASSIGN LC_Work = POLCOM.Status_Code.
   ELSE ASSIGN LC_Work = B-POLCOM.Status_Code.
        
RUN lib\GetFull.p  ("_POL-STATUS", LC_Work, "0", no, OUTPUT LC_CurPolStatus).

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteCession MAIN-WIN 
PROCEDURE DeleteCession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF CESSION.NetPremium <> 0 THEN DO:
      MESSAGE "Cession Cannot be Deleted!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   LC_Work = "".
   IF CESSION.FacPct > 0 OR CESSION.FacSAR > 0 THEN
      LC_Work = "Cession has Facultative!".
   LL_Work = no.
   MESSAGE "Sure you want to Delete Selected Cession?" SKIP(1)
           LC_Work SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "ATTENTION Developer!!!!"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   FIND CESSION WHERE RECID(CESSION) = LR_CESSION EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE CESSION THEN DO:
      DELETE CESSION.
   END.
   ELSE DO:
      MESSAGE "Could Not Delete Cession!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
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
  DISPLAY CB_RecType LL_ShowAll LC_Product LI_PolicyNo LI_PolicySeq 
          LC_ProductName LI_Holder LC_Holder LI_InsPIN LC_Insured 
          LC_CurPolStatus LC_SameCtg 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CESSION THEN 
    DISPLAY CESSION.SpcFac CESSION.SpcFacSAR 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.OldSystem POLCOM.EndInception POLCOM.Und_Yr 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Reports B_Done CB_RecType LL_ShowAll MAIN-BRW CESSION.SpcFac 
         POLCOM.OldSystem COVER-BRW RECT-100 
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
   OPEN QUERY MAIN-BRW
          FOR EACH CESSION WHERE CESSION.Product = LC_Product
                             AND CESSION.Policy_No = LI_PolicyNo
                             AND CESSION.Pol_SerNo >= iFromPolSerNo
                             AND CESSION.Pol_SerNo <= iToPolSerNo
                             AND CESSION.Rec_Sign  >= cFromRecSign
                             AND CESSION.Rec_Sign  <= cToRecSign NO-LOCK,
              EACH POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK,
              EACH CURRENCY OF ims.CESSION NO-LOCK.
   /* IF AVAILABLE {&MAIN-TABLE} THEN DO:
      GET FIRST MAIN-BRW.
      ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END. */
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintCessions MAIN-WIN 
PROCEDURE PrintCessions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN MAIN-REC = RECID(CESSION)
          MAIN-BRW:PRIVATE-DATA = CB_RecType:SCREEN-VALUE + " of Policy no: " + LC_Product + "/" + 
                                  TRIM(LI_PolicyNo:SCREEN-VALUE) + "-" + LI_PolicySeq:SCREEN-VALUE +
                                  (IF LL_ShowAll THEN " (All Policy images included)"
                                                 ELSE " (Selected Policy image Cessions Only)").
   RUN util\BrwSend.w (MAIN-BRW:Handle).
   REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   Run OpenQuery.
   IF AVAILABLE POLCOM THEN 
      ASSIGN Bn_Facultative:SENSITIVE = (POLCOM.Fac_Share > 0).
   ASSIGN B_Edit:SENSITIVE = GL_Develop
          B_Delete:SENSITIVE = GL_Develop.
   APPLY "ENTRY" TO MAIN-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

