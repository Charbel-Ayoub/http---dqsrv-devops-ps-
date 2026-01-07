&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\RICess.w
 Description: R/I Cessions by R/I Path
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           RICESS
&SCOPED-DEFINE MAIN-TABLE       CESSION
&SCOPED-DEFINE WHERE-CLAUSE     WHERE CESSION.Rec_Type = LC_StatusCode AND CESSION.Class_Code = LC_Class ~
      AND CESSION.Path_Seq  >= LI_FromSeq    AND CESSION.Path_Seq  <= LI_ToSeq ~
      AND CESSION.Product   >= LC_FromProd   AND CESSION.Product   <= LC_ToProd ~
      AND CESSION.Policy_No >= LI_FromPolicy AND CESSION.Policy_No <= LI_ToPolicy NO-LOCK, ~
 EACH POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK, ~
 EACH CURRENCY OF CESSION NO-LOCK
&SCOPED-DEFINE CAPS-LIST        LC_Class, LC_Product
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PC_Class    AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  PI_PathSeq  AS INT           NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR PC_Class    AS CHAR   INIT "FAP"          NO-UNDO.
 DEF VAR PI_PathSeq  AS INT    INIT 0              NO-UNDO.
 FIND FIRST RIPATH /* WHERE RIPATH.Class_Code = "FG"
               AND RIPATH.Path_Seq   = 001 */ NO-LOCK NO-ERROR.
 IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".
&ENDIF

DEF VAR P_Action       AS CHAR INIT "View"   NO-UNDO.
DEF VAR LC_FromProd    AS CHAR INIT ""       NO-UNDO.
DEF VAR LC_ToProd      AS CHAR INIT "___"    NO-UNDO.
DEF VAR LI_FromSeq     AS INT  INIT 0        NO-UNDO.
DEF VAR LI_ToSeq       AS INT  INIT 9999     NO-UNDO.
DEF VAR LI_FromPolicy  AS INT  INIT 0        NO-UNDO.
DEF VAR LI_ToPolicy    AS INT  INIT 99999999 NO-UNDO.
DEF VAR LH_WORK        AS WIDGET-HANDLE      NO-UNDO.
DEF VAR LL_3UWMember   AS LOG                NO-UNDO.
DEF VAR MAIN-REC       AS RECID              NO-UNDO.
DEF VAR LC_FacobStatus AS CHAR INIT
                          ",Inform,Get OK,Waiting,,,,,Accepted,Refused" NO-UNDO.

DEF VAR LC_StatusCode  AS CHAR INIT "0" NO-UNDO.
DEF VAR LC_AccumList   AS CHAR          NO-UNDO.
DEF VAR LD_AccSAR      AS DEC           NO-UNDO.
DEF VAR LD_AccFac      AS DEC           NO-UNDO.
DEF VAR LD_AccQS       AS DEC           NO-UNDO.
DEF VAR LD_AccSn       AS DEC EXTENT 3  NO-UNDO.
DEF VAR LD_AccFn       AS DEC EXTENT 3  NO-UNDO.
DEF VAR dRemainingSAR  AS DEC NO-UNDO.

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
POLATM.Prm_Rate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define QUERY-STRING-COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.Class_Code = FACESS.Class_Code NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.Class_Code = FACESS.Class_Code NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW POLATM COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW POLATM
&Scoped-define SECOND-TABLE-IN-QUERY-COVER-BRW COVERAGE


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
CESSION.Product +  "/"  + Trim(STRING((IF (POLCOM.Rec_Type = "0" AND POLCOM.Policy_No = POLCOM.Proposal) THEN 0 ELSE POLCOM.Policy_No),">>>>>>>9")) ~
POLCOM.Endors_No (IF (POLCOM.Rec_Type = "0") THEN POLCOM.Proposal ELSE 0) ~
CESSION.CSerNo ~
IF (CESSION.Rec_Sign > "3") THEN (?) ELSE (CESSION.C_Inception) ~
IF (CESSION.Rec_Sign > "3") THEN (?) ELSE (CESSION.C_Expiry) ~
CURRENCY.Cur_Short (IF CESSION.NetPremium > 0 THEN "+" ELSE "-") ~
CESSION.NetPremium ~
(IF (CESSION.FacPct = 0) THEN ("") ELSE (String(CESSION.FacPct,">>9.99"))) ~
(IF (CESSION.QsPct = 0) THEN ("") ELSE (String(CESSION.QsPct,">>9.99"))) ~
(IF (CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] = 0) THEN "" ELSE (string(Round(((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100)  / CESSION.Sum_at_Risk,2),">>9.99"))) ~
(IF ((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) = 0) THEN "" ELSE (string(Round(((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100) / CESSION.Sum_at_Risk,2),">>9.99"))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW POLCOM.Endors_No 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW POLCOM
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CESSION ~
      WHERE CESSION.Rec_Type = LC_StatusCode ~
 AND CESSION.Class_Code = LC_Class ~
 AND CESSION.Path_Seq >= LI_FromSeq  ~
 AND CESSION.Path_Seq <= LI_ToSeq ~
 AND CESSION.Product >= LC_FromProd ~
 AND CESSION.Product <= LC_ToProd ~
 AND CESSION.Policy_No >= LI_FromPolicy ~
 AND CESSION.Policy_No <= LI_ToPolicy NO-LOCK, ~
      EACH POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK, ~
      EACH CURRENCY OF CESSION NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CESSION ~
      WHERE CESSION.Rec_Type = LC_StatusCode ~
 AND CESSION.Class_Code = LC_Class ~
 AND CESSION.Path_Seq >= LI_FromSeq  ~
 AND CESSION.Path_Seq <= LI_ToSeq ~
 AND CESSION.Product >= LC_FromProd ~
 AND CESSION.Product <= LC_ToProd ~
 AND CESSION.Policy_No >= LI_FromPolicy ~
 AND CESSION.Policy_No <= LI_ToPolicy NO-LOCK, ~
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
&Scoped-Define ENABLED-FIELDS POLCOM.OldSystem 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS Btn_GoPolicy B_Edit B_Reports B_Done ~
CB_StatusCode LC_PolRecType LC_Class LI_PathSeq MAIN-BRW COVER-BRW 
&Scoped-Define DISPLAYED-FIELDS POLCOM.OldSystem POLCOM.Und_Yr ~
CESSION.Created_on POLCOM.Inception POLCOM.Expiry POLCOM.EndInception 
&Scoped-define DISPLAYED-TABLES POLCOM CESSION
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE CESSION
&Scoped-Define DISPLAYED-OBJECTS CB_StatusCode LC_PolRecType LC_Class ~
LI_PathSeq LC_PathName LC_Product LI_PolicyNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.OldSystem LL_Proposal LL_Amendment COVER-BRW ~
CESSION.SpcFac LI_Holder LC_Holder CESSION.Pol_SerNo LI_InsPIN LC_Insured ~
POLCOM.Issued POLCOM.Und_Yr LC_Evaluation CESSION.Risk_No LC_COBRisk ~
LC_RecSign CESSION.Class_Code CESSION.Path_Seq CESSION.Risk_ID LC_RIPRisk ~
LC_SARBase LC_StatusDesc LC_CurCode CESSION.Sum_Insured CESSION.NetPremium ~
CESSION.Sum_at_Risk CESSION.FacPct CESSION.FacSAR CESSION.SpcFacSAR ~
CESSION.RI_Ret CESSION.QsPct CESSION.QsSAR LD_S1Pct CESSION.SnSAR[1] ~
LD_S2Pct CESSION.SnSAR[2] LC_FacobStatusHdr LD_S3Pct CESSION.SnSAR[3] ~
LC_F1Status LD_F1Pct CESSION.FoSAR[1] CESSION.Created_on POLCOM.Inception ~
LC_F2Status LD_F2Pct CESSION.FoSAR[2] POLCOM.Expiry LC_F3Status LD_F3Pct ~
CESSION.FoSAR[3] POLCOM.EndInception LC_PolicyStatus 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Facultative 
     LABEL "Facultative" 
     SIZE 19.4 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_GoPolicy 
     LABEL "Open Proposal":L 
     SIZE 18 BY 1.24
     FONT 4.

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
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE CB_StatusCode AS CHARACTER FORMAT "X(256)":U INITIAL "Pending Cessions" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Pending Cessions","Issued Cessions","Rejected Cessions" 
     DROP-DOWN-LIST
     SIZE 28 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ClaimNo AS CHARACTER FORMAT " X(256)":U 
     LABEL "Claim" 
      VIEW-AS TEXT 
     SIZE 27.6 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Class AS CHARACTER FORMAT "X(3)":U 
     LABEL "R/I Path" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_COBRisk AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 75.6 BY .62 TOOLTIP "Class of Business Risk"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "Sum Insured" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Evaluation AS CHARACTER FORMAT " X(256)":U 
     LABEL "Evaluated" 
      VIEW-AS TEXT 
     SIZE 30.4 BY .62
     BGCOLOR 2 FGCOLOR 15  NO-UNDO.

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

DEFINE VARIABLE LC_FacobStatusHdr AS CHARACTER FORMAT "X(256)":U INITIAL "FACOB Status" 
      VIEW-AS TEXT 
     SIZE 22.2 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LC_Holder AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 71.6 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 71.6 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PathName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 61 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolicyStatus AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy Status" 
      VIEW-AS TEXT 
     SIZE 37.2 BY .62
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Policy No" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_RecSign AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 30.4 BY .95
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_RIPRisk AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 57.6 BY .62 TOOLTIP "R/I Treaty Risk"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SARBase AS CHARACTER FORMAT " X(256)":U 
     LABEL "Based on" 
      VIEW-AS TEXT 
     SIZE 29.6 BY .62
     BGCOLOR 8 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_StatusDesc AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 27 BY .62 TOOLTIP "Cession Status"
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LD_AccSumatRisk AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "SAR" 
      VIEW-AS TEXT 
     SIZE 19.6 BY .62 TOOLTIP "Accumulation Sum at Risk in Policy C/Y"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_F1Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "F1" 
      VIEW-AS TEXT 
     SIZE 10.8 BY .62
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_F2Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "F2" 
      VIEW-AS TEXT 
     SIZE 10.8 BY .62
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_F3Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "F3" 
      VIEW-AS TEXT 
     SIZE 10.8 BY .62
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_S1Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "S1" 
      VIEW-AS TEXT 
     SIZE 10.8 BY .62
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_S2Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "S2" 
      VIEW-AS TEXT 
     SIZE 10.8 BY .62
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LD_S3Pct AS DECIMAL FORMAT " >>9.99%":U INITIAL 0 
     LABEL "S3" 
      VIEW-AS TEXT 
     SIZE 10.8 BY .62
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LI_Holder AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 14 .

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT " >>>>>>>>>" INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 1 FGCOLOR 15 .

DEFINE VARIABLE LI_PathSeq AS INTEGER FORMAT "999":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PolicyNo AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_PolRecType AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Records", "A",
"Proposal", "0",
"Policy", "1"
     SIZE 14.6 BY 1.91 TOOLTIP "Set Filter to"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 2.57.

DEFINE VARIABLE LL_Accumulation AS LOGICAL INITIAL no 
     LABEL "Accumulation":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .62 TOOLTIP "Checked if Accumulation exists"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Proposal AS LOGICAL INITIAL no 
     LABEL "Proposal":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.8 BY .62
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
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage" FORMAT "X(100)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      POLATM.SI_Amt COLUMN-LABEL "  Sum Insured" FORMAT ">>>,>>>,>>>,>>9":U
      POLATM.Prm_Rate COLUMN-LABEL "Rate/mil" FORMAT ">,>>9.9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 81 BY 5.29
         BGCOLOR 15 FGCOLOR 4 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CESSION.Product +  "/"  + Trim(STRING((IF (POLCOM.Rec_Type = "0" AND POLCOM.Policy_No = POLCOM.Proposal) THEN 0 ELSE POLCOM.Policy_No),">>>>>>>9")) COLUMN-LABEL " Policy No" FORMAT "X(16)":U
            COLUMN-FGCOLOR 4
      POLCOM.Endors_No COLUMN-LABEL "Endors#" FORMAT ">>>>>>>>":U
            COLUMN-FGCOLOR 4
      (IF (POLCOM.Rec_Type = "0") THEN POLCOM.Proposal ELSE 0) COLUMN-LABEL "Proposal" FORMAT ">>>>>>>>":U
            COLUMN-FGCOLOR 4
      CESSION.CSerNo COLUMN-LABEL "Reference" FORMAT ">>>>>>>>>":U
      IF (CESSION.Rec_Sign > "3") THEN (?) ELSE (CESSION.C_Inception) COLUMN-LABEL "Incep.date" FORMAT "99/99/9999":U
      IF (CESSION.Rec_Sign > "3") THEN (?) ELSE (CESSION.C_Expiry) COLUMN-LABEL "  E x p i r y" FORMAT "99/99/9999":U
      CURRENCY.Cur_Short COLUMN-LABEL "C/y" FORMAT "X(6)":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (IF CESSION.NetPremium > 0 THEN "+" ELSE "-") COLUMN-LABEL " *" FORMAT " X(1)":U
            COLUMN-FONT 4
      CESSION.NetPremium COLUMN-LABEL " Cession Amount" FORMAT "->>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (IF (CESSION.FacPct = 0) THEN ("") ELSE (String(CESSION.FacPct,">>9.99"))) COLUMN-LABEL "Fac. %" FORMAT "X(6)":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      (IF (CESSION.QsPct = 0) THEN ("") ELSE (String(CESSION.QsPct,">>9.99"))) COLUMN-LABEL "Q/S. %" FORMAT "X(6)":U
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15
      (IF (CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] = 0) THEN "" ELSE (string(Round(((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100)  / CESSION.Sum_at_Risk,2),">>9.99"))) COLUMN-LABEL "Surp%" FORMAT "X(6)":U
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (IF ((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) = 0) THEN "" ELSE (string(Round(((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100) / CESSION.Sum_at_Risk,2),">>9.99"))) COLUMN-LABEL "Facob" FORMAT "X(6)":U
            COLUMN-FGCOLOR 3 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 3 LABEL-BGCOLOR 15
  ENABLE
      POLCOM.Endors_No
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 138.8 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Facultative AT ROW 1.14 COL 66.8 HELP
          "See Facultative Cessions"
     Btn_GoPolicy AT ROW 1.14 COL 107.6 HELP
          "Open Policy/Proposal Record"
     B_Edit AT ROW 1.14 COL 126 HELP
          "Reports"
     B_Reports AT ROW 1.14 COL 131.4 HELP
          "Reports"
     B_Done AT ROW 1.14 COL 136.8 HELP
          "Done"
     CB_StatusCode AT ROW 1.38 COL 10 COLON-ALIGNED HELP
          "Select what to Show"
     LC_PolRecType AT ROW 1.71 COL 92.2 HELP
          "Select Option" NO-LABEL
     LC_Class AT ROW 2.57 COL 10 COLON-ALIGNED HELP
          "Class of Business" DEBLANK  AUTO-RETURN 
     LI_PathSeq AT ROW 2.57 COL 19.2 COLON-ALIGNED HELP
          "Enter R/I Path Sequence or 0 for All" NO-LABEL AUTO-RETURN 
     LC_PathName AT ROW 2.57 COL 29.2 NO-LABEL
     LC_Product AT ROW 2.67 COL 117 COLON-ALIGNED HELP
          "Enter Product Code" DEBLANK  AUTO-RETURN 
     LI_PolicyNo AT ROW 2.67 COL 125.8 COLON-ALIGNED HELP
          "Policy No" NO-LABEL AUTO-RETURN 
     MAIN-BRW AT ROW 3.86 COL 2.6 HELP
          "R/I Path Cessions"
     POLCOM.OldSystem AT ROW 11.71 COL 134.2
          LABEL "Old"
          VIEW-AS TOGGLE-BOX
          SIZE 7.4 BY .62 TOOLTIP "Old System Policy"
          FGCOLOR 3 FONT 4
     LL_Accumulation AT ROW 12.43 COL 2 HELP
          "Policy is Member of an Accumulation Card?"
     LL_Proposal AT ROW 16 COL 3 HELP
          "Proposal Record"
     LL_Amendment AT ROW 16 COL 18 HELP
          "Amendment"
     COVER-BRW AT ROW 16.86 COL 3 HELP
          "Risks"
     CESSION.SpcFac AT ROW 18.43 COL 103.6
          LABEL "  In Excess of:"
          VIEW-AS TOGGLE-BOX
          SIZE 19 BY .62
     LI_Holder AT ROW 11.05 COL 10.2 COLON-ALIGNED HELP
          "Policy Holder PIN"
     LC_Holder AT ROW 11.05 COL 23.6 COLON-ALIGNED NO-LABEL
     CESSION.Pol_SerNo AT ROW 11.05 COL 109.2 COLON-ALIGNED
          LABEL "Policy s/n" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 13.8 BY .62 TOOLTIP "Policy Serial no"
          FGCOLOR 7 
     LI_InsPIN AT ROW 11.71 COL 10.2 COLON-ALIGNED
     LC_Insured AT ROW 11.71 COL 23.6 COLON-ALIGNED NO-LABEL
     POLCOM.Issued AT ROW 11.71 COL 109.2 COLON-ALIGNED
          LABEL "Issued on"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 11 
     POLCOM.Und_Yr AT ROW 11.71 COL 123.6 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.8 BY .62 TOOLTIP "U/Year"
          BGCOLOR 7 FGCOLOR 11 
     LC_Evaluation AT ROW 12.38 COL 109.2 COLON-ALIGNED
     LD_AccSumatRisk AT ROW 12.43 COL 29.2 COLON-ALIGNED
     CESSION.ACardNo AT ROW 12.43 COL 33.4 COLON-ALIGNED
          LABEL "Card No" FORMAT " >>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 15 BY .62 TOOLTIP "Accumulation Card no"
          BGCOLOR 7 FGCOLOR 10 
     CESSION.ACPolShare AT ROW 12.43 COL 65 COLON-ALIGNED FORMAT " >>9.99 %"
           VIEW-AS TEXT 
          SIZE 12.6 BY .62 TOOLTIP "Policy Share of Accumulation Card"
          BGCOLOR 7 FGCOLOR 10 
     CESSION.Risk_No AT ROW 13.33 COL 10.2 COLON-ALIGNED
          LABEL "COB Risk" FORMAT " >>>9"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 15 FGCOLOR 4 
     LC_COBRisk AT ROW 13.33 COL 19.6 COLON-ALIGNED NO-LABEL
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.6 BY 23.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_RecSign AT ROW 13.33 COL 109.2 COLON-ALIGNED NO-LABEL
     CESSION.Class_Code AT ROW 14.1 COL 10.2 COLON-ALIGNED
          LABEL "R/I Path" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 15 FGCOLOR 1 
     CESSION.Path_Seq AT ROW 14.1 COL 19.6 COLON-ALIGNED NO-LABEL FORMAT " 999"
           VIEW-AS TEXT 
          SIZE 5.8 BY .62
          BGCOLOR 15 FGCOLOR 4 
     CESSION.Risk_ID AT ROW 14.1 COL 31.8 COLON-ALIGNED
          LABEL "Risk" FORMAT " 99"
           VIEW-AS TEXT 
          SIZE 5.4 BY .62 TOOLTIP "R/I Path Risk Category"
          BGCOLOR 15 FGCOLOR 1 
     LC_RIPRisk AT ROW 14.1 COL 37.6 COLON-ALIGNED NO-LABEL
     LC_SARBase AT ROW 14.43 COL 109.2 COLON-ALIGNED
     LC_StatusDesc AT ROW 14.86 COL 10.2 COLON-ALIGNED
     LC_CurCode AT ROW 15.14 COL 109.2 COLON-ALIGNED
     CESSION.Sum_Insured AT ROW 15.14 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 1 FGCOLOR 15 
     LC_ClaimNo AT ROW 16 COL 75.4 COLON-ALIGNED
     CESSION.NetPremium AT ROW 16 COL 121.2 COLON-ALIGNED
          LABEL "Claim Amount" FORMAT " ->,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 1 FGCOLOR 15 
     CESSION.Sum_at_Risk AT ROW 16.86 COL 121.2 COLON-ALIGNED FORMAT " >>>,>>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 1 FGCOLOR 15 
     CESSION.FacPct AT ROW 17.62 COL 109.8 COLON-ALIGNED
          LABEL "Facultative" FORMAT " >>9.99%"
           VIEW-AS TEXT 
          SIZE 10.8 BY .62
          BGCOLOR 15 FGCOLOR 12 
     CESSION.FacSAR AT ROW 17.62 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 15 FGCOLOR 12 
     CESSION.SpcFacSAR AT ROW 18.43 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 1 FGCOLOR 14 
     CESSION.RI_Ret AT ROW 19.24 COL 94.6 COLON-ALIGNED
          LABEL "Ret(Q/S)" FORMAT " >>9%"
           VIEW-AS TEXT 
          SIZE 9.6 BY .62 TOOLTIP "Retained of Q/S limit"
          BGCOLOR 7 FGCOLOR 14 
     CESSION.QsPct AT ROW 19.24 COL 109.8 COLON-ALIGNED
          LABEL "Q/S" FORMAT " >>9.99%"
           VIEW-AS TEXT 
          SIZE 10.8 BY .62
          BGCOLOR 15 FGCOLOR 9 
     CESSION.QsSAR AT ROW 19.24 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LD_S1Pct AT ROW 19.91 COL 109.8 COLON-ALIGNED
     CESSION.SnSAR[1] AT ROW 19.91 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LD_S2Pct AT ROW 20.57 COL 109.8 COLON-ALIGNED
     CESSION.SnSAR[2] AT ROW 20.57 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.6 BY 23.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_FacobStatusHdr AT ROW 21.24 COL 83.2 COLON-ALIGNED NO-LABEL
     LD_S3Pct AT ROW 21.24 COL 109.8 COLON-ALIGNED
     CESSION.SnSAR[3] AT ROW 21.24 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_F1Status AT ROW 21.91 COL 83.2 COLON-ALIGNED NO-LABEL
     LD_F1Pct AT ROW 21.91 COL 109.8 COLON-ALIGNED
     CESSION.FoSAR[1] AT ROW 21.91 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     CESSION.Created_on AT ROW 22.33 COL 10.8 COLON-ALIGNED
          LABEL "Created"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     POLCOM.Inception AT ROW 22.33 COL 40.2 COLON-ALIGNED
          LABEL "Period-From"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception"
          BGCOLOR 3 FGCOLOR 15 
     LC_F2Status AT ROW 22.57 COL 83.2 COLON-ALIGNED NO-LABEL
     LD_F2Pct AT ROW 22.57 COL 109.8 COLON-ALIGNED
     CESSION.FoSAR[2] AT ROW 22.57 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Expiry AT ROW 23 COL 40.2 COLON-ALIGNED
          LABEL "To"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry"
          BGCOLOR 3 FGCOLOR 15 
     LC_F3Status AT ROW 23.24 COL 83.2 COLON-ALIGNED NO-LABEL
     LD_F3Pct AT ROW 23.24 COL 109.8 COLON-ALIGNED
     CESSION.FoSAR[3] AT ROW 23.24 COL 121.2 COLON-ALIGNED NO-LABEL FORMAT " >>>,>>>,>>>,>>>"
           VIEW-AS TEXT 
          SIZE 18.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 23.67 COL 40.2 COLON-ALIGNED
          LABEL "Amendment Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 3 FGCOLOR 14 
     LC_PolicyStatus AT ROW 23.95 COL 102.4 COLON-ALIGNED
     RECT-5 AT ROW 1.24 COL 90.8
     " List" VIEW-AS TEXT
          SIZE 4.8 BY .62 AT ROW 1 COL 91.8
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 141.6 BY 23.86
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
         COLUMN             = 38.8
         ROW                = 5.71
         HEIGHT             = 24
         WIDTH              = 141.8
         MAX-HEIGHT         = 25.71
         MAX-WIDTH          = 158.2
         VIRTUAL-HEIGHT     = 25.71
         VIRTUAL-WIDTH      = 158.2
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
/* BROWSE-TAB MAIN-BRW LI_PolicyNo MAIN-FRAME */
/* BROWSE-TAB COVER-BRW LL_Amendment MAIN-FRAME */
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
/* SETTINGS FOR FILL-IN CESSION.Class_Code IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR BROWSE COVER-BRW IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN CESSION.Created_on IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CESSION.FacPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.FacSAR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[1] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[2] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[3] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Issued IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN LC_ClaimNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_ClaimNo:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_COBRisk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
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
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_PathName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PolicyStatus IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RecSign IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_RIPRisk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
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
/* SETTINGS FOR FILL-IN LI_Holder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LI_PolicyNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Accumulation IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Accumulation:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Amendment IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR TOGGLE-BOX LL_Proposal IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN CESSION.NetPremium IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR TOGGLE-BOX POLCOM.OldSystem IN FRAME MAIN-FRAME
   1 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.Path_Seq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.Pol_SerNo IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.QsPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.QsSAR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CESSION.Risk_ID IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.Risk_No IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.RI_Ret IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[1] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[2] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[3] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR TOGGLE-BOX CESSION.SpcFac IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN CESSION.SpcFacSAR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
/* SETTINGS FOR FILL-IN CESSION.Sum_at_Risk IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-FORMAT                                    */
/* SETTINGS FOR FILL-IN CESSION.Sum_Insured IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL EXP-FORMAT                          */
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
 AND POLATM.Class_Code = FACESS.Class_Code"
     _FldNameList[1]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Coverage" ? "character" ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLATM.SI_Amt
"POLATM.SI_Amt" "  Sum Insured" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.POLATM.Prm_Rate
"POLATM.Prm_Rate" "Rate/mil" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CESSION,ims.POLCOM WHERE ims.CESSION ...,ims.CURRENCY OF ims.CESSION"
     _Options          = "NO-LOCK"
     _Where[1]         = "CESSION.Rec_Type = LC_StatusCode
 AND CESSION.Class_Code = LC_Class
 AND CESSION.Path_Seq >= LI_FromSeq 
 AND CESSION.Path_Seq <= LI_ToSeq
 AND CESSION.Product >= LC_FromProd
 AND CESSION.Product <= LC_ToProd
 AND CESSION.Policy_No >= LI_FromPolicy
 AND CESSION.Policy_No <= LI_ToPolicy"
     _JoinCode[2]      = "POLCOM.Pol_SerNo = CESSION.Pol_SerNo"
     _FldNameList[1]   > "_<CALC>"
"CESSION.Product +  ""/""  + Trim(STRING((IF (POLCOM.Rec_Type = ""0"" AND POLCOM.Policy_No = POLCOM.Proposal) THEN 0 ELSE POLCOM.Policy_No),"">>>>>>>9""))" " Policy No" "X(16)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.POLCOM.Endors_No
"POLCOM.Endors_No" "Endors#" ">>>>>>>>" "integer" ? 4 ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF (POLCOM.Rec_Type = ""0"") THEN POLCOM.Proposal ELSE 0)" "Proposal" ">>>>>>>>" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CESSION.CSerNo
"CESSION.CSerNo" "Reference" ">>>>>>>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > "_<CALC>"
"IF (CESSION.Rec_Sign > ""3"") THEN (?) ELSE (CESSION.C_Inception)" "Incep.date" "99/99/9999" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > "_<CALC>"
"IF (CESSION.Rec_Sign > ""3"") THEN (?) ELSE (CESSION.C_Expiry)" "  E x p i r y" "99/99/9999" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" "C/y" "X(6)" "character" 15 4 4 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"(IF CESSION.NetPremium > 0 THEN ""+"" ELSE ""-"")" " *" " X(1)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"CESSION.NetPremium" " Cession Amount" "->>>,>>>,>>9.99<" ? 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > "_<CALC>"
"(IF (CESSION.FacPct = 0) THEN ("""") ELSE (String(CESSION.FacPct,"">>9.99"")))" "Fac. %" "X(6)" ? 15 12 ? 15 12 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > "_<CALC>"
"(IF (CESSION.QsPct = 0) THEN ("""") ELSE (String(CESSION.QsPct,"">>9.99"")))" "Q/S. %" "X(6)" ? 15 9 ? 15 9 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > "_<CALC>"
"(IF (CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] = 0) THEN """" ELSE (string(Round(((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100)  / CESSION.Sum_at_Risk,2),"">>9.99"")))" "Surp%" "X(6)" ? 15 4 ? 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > "_<CALC>"
"(IF ((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) = 0) THEN """" ELSE (string(Round(((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100) / CESSION.Sum_at_Risk,2),"">>9.99"")))" "Facob" "X(6)" ? 15 3 ? 15 3 ? no ? no no ? yes no no "U" "" ""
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
ON CHOOSE OF Bn_Facultative IN FRAME MAIN-FRAME /* Facultative */
DO:
   RUN insur\FacPol.w (CESSION.Pol_SerNo).
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_GoPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_GoPolicy MAIN-WIN
ON CHOOSE OF Btn_GoPolicy IN FRAME MAIN-FRAME /* Open Proposal */
DO:
   DEF VAR LC_PolicyAction AS CHAR NO-UNDO.
   IF LL_3UWMember THEN DO:
      IF INDEX("012", CESSION.CessStatus) > 0    OR
         (CESSION.CessStatus = "9" AND
          INDEX("ACISRX",POLCOM.Status_Code) = 0) THEN
         ASSIGN LC_PolicyAction = "Edit"
                LC_PolicyAction = "View".   /* Always View */
      ELSE
         ASSIGN LC_PolicyAction = "View".
   END.
   IF LC_PolicyAction = "Edit" THEN DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Policy Record currently Locked by another user" SKIP
                 "Please, Try sometimes later"
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Couldn't Find Policy: " + 
                  CESSION.Product + "/" + trim(string(CESSION.Policy_No,">>>>>>>9")) SKIP
                 "(Serial# " + trim(string(CESSION.Pol_SerNo,">>>>>>>>9")) + ")"  SKIP(1)
                 "Please, Inform System Admin."
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   RUN insur\PolMain.w (BUFFER POLCOM, LC_PolicyAction, MAIN-WIN).
   IF LC_PolicyAction = "Edit" THEN DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK NO-ERROR.   
      RUN OpenQuery.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN insur\re\U-RICess.w (RECID(CESSION)).
   RUN OpenQuery.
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


&Scoped-define SELF-NAME CB_StatusCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_StatusCode MAIN-WIN
ON VALUE-CHANGED OF CB_StatusCode IN FRAME MAIN-FRAME /* Show */
DO:
   ASSIGN CB_StatusCode.
   LC_Work = SUBSTR(CB_StatusCode,1,1).
   CASE LC_Work:
        WHEN "P" THEN ASSIGN LL_WORK = LC_PolRecType:DISABLE("Policy")
                             LL_WORK = LC_PolRecType:ENABLE("Proposal")
                             LC_Product:Label = "Proposal"
                             LC_StatusCode = "0".
        WHEN "I" THEN ASSIGN LL_WORK = LC_PolRecType:ENABLE("Policy")
                             LL_WORK = LC_PolRecType:DISABLE("Proposal")
                             LC_Product:Label = "Policy No"
                             LC_StatusCode = "1".
        WHEN "R" THEN ASSIGN LL_WORK = LC_PolRecType:ENABLE("Policy")
                             LL_WORK = LC_PolRecType:ENABLE("Proposal")
                             LC_StatusCode = "9".
   END CASE.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Class
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Class MAIN-WIN
ON ENTRY OF LC_Class IN FRAME MAIN-FRAME /* R/I Path */
DO:
   OPEN QUERY MAIN-BRW 
              FOR EACH CESSION WHERE CESSION.Class_Code = ? NO-LOCK,
                  EACH POLCOM  WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK, ~
                  EACH CURRENCY OF CESSION NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Class MAIN-WIN
ON HELP OF LC_Class IN FRAME MAIN-FRAME /* R/I Path */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_PathName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\CLOFBUS.w (False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Class MAIN-WIN
ON LEAVE OF LC_Class IN FRAME MAIN-FRAME /* R/I Path */
DO:
   ASSIGN LH_Work = LAST-EVENT:WIDGET-ENTER.
   IF LH_Work:Name = "B_Done" OR 
      LH_Work:Name = "CB_StatusCode" THEN RETURN.

   ASSIGN LC_Class.
   FIND CLOFBUS WHERE CLOFBUS.Class_Code = LC_Class NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CLOFBUS THEN DO:
      ASSIGN LC_PathName:SCREEN-VALUE = "*** Class of Business NOT FOUND ***".
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_PathName = CLOFBUS.Class_Desc.
   DISPLAY LC_PathName
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LI_PathSeq.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PolRecType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PolRecType MAIN-WIN
ON VALUE-CHANGED OF LC_PolRecType IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_PolRecType.
   CASE LC_PolRecType:
        WHEN "A" THEN DO:
           ASSIGN LC_Product = ""
                  LC_Product:SCREEN-VALUE = ""
                  LC_Product:SENSITIVE    = no
                  LI_PolicyNo = 0
                  LI_PolicyNo:SCREEN-VALUE = "0"
                  LI_PolicyNo:SENSITIVE    = no
                  LC_FromProd = ""
                  LC_ToProd   = "___"
                  LI_FromPolicy = 0
                  LI_ToPolicy   = 99999999.
           RUN OpenQuery.
         END.
        WHEN "0" THEN DO:
           ASSIGN LC_Product:Label      = "Proposal"
                  LC_Product:SENSITIVE  = yes
                  LI_PolicyNo:SENSITIVE = yes.
         END.
        WHEN "1" THEN DO:
           ASSIGN LC_Product:Label      = "Policy No"
                  LC_Product:SENSITIVE  = yes
                  LI_PolicyNo:SENSITIVE = yes.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON HELP OF LC_Product IN FRAME MAIN-FRAME /* Policy No */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\Product.w (False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-WIN
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Policy No */
DO:
   ASSIGN LH_Work = LAST-EVENT:WIDGET-ENTER.
   IF LH_Work:Name = "B_Done" OR
      LH_Work:Name = "CB_StatusCode" OR
      LH_Work:Name = "LC_Class" OR
      LH_Work:Name = "LI_PathSeq" THEN RETURN.

   ASSIGN LC_Product.
   IF LC_Product = "" THEN DO:
      ASSIGN LI_PolicyNo = 0
             LI_PolicyNo:SCREEN-VALUE = "0"
             LI_PolicyNo:SENSITIVE    = no
             LC_FromProd   = ""
             LC_ToProd     = "___"
             LI_FromPolicy = 0
             LI_ToPolicy   = 99999999.
   END.
   ELSE DO:
      FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_PolicyNo:SENSITIVE = yes
             LC_FromProd   = LC_Product
             LC_ToProd     = LC_Product
             LI_FromPolicy = 0
             LI_ToPolicy   = 99999999.
      
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PathSeq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PathSeq MAIN-WIN
ON HELP OF LI_PathSeq IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_PathName
  &SCOPED-DEFINE DISPLAY-MSG   yes
/*  incl\FldHelp.i "help\RIPATHS.w (False, LC_Class, INPUT-OUTPUT LC_RETURN)" */
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PathSeq MAIN-WIN
ON LEAVE OF LI_PathSeq IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}
          LC_PathName = CLOFBUS.Class_Desc + 
                        (IF LI_PathSeq = 0
                            THEN " (All Path Nos.)"
                            ELSE " (Path Seq: " + STRING(LI_PathSeq,"999") + ")")
          LI_FromSeq  = LI_PathSeq
          LI_ToSeq    = (IF LI_PathSeq = 0 THEN 9999 ELSE LI_PathSeq).
   DISPLAY LC_PathName
      WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PolicyNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PolicyNo MAIN-WIN
ON LEAVE OF LI_PolicyNo IN FRAME MAIN-FRAME
DO:
   ASSIGN LH_Work = LAST-EVENT:WIDGET-ENTER.
   IF LH_Work:Name = "B_Done" OR
      LH_Work:Name = "CB_StatusCode" OR
      LH_Work:Name = "LC_Class" OR
      LH_Work:Name = "LI_PathSeq" OR
      LH_Work:Name = "LC_Product" THEN RETURN.

   ASSIGN LI_PolicyNo.
   IF LI_PolicyNo = 0 THEN DO:
      ASSIGN LI_FromPolicy = 0
             LI_ToPolicy   = 99999999.
   END.
   ELSE DO:
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = LC_PolRecType
                      AND B-POLCOM.Product   = LC_Product 
                      AND B-POLCOM.Policy_No = LI_PolicyNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-POLCOM THEN DO:
         MESSAGE (IF LC_PolRecType = "0" THEN "Proposal" ELSE "Policy No.") +
                 " Not Found!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LI_FromPolicy = LI_PolicyNo
             LI_ToPolicy   = LI_PolicyNo.
   END.
   RUN OpenQuery.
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


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CESSION THEN DO WITH FRAME MAIN-FRAME:
      FIND PRODUCT WHERE PRODUCT.Product = CESSION.Product NO-LOCK NO-ERROR.
      ASSIGN LC_AccumList = CESSION.AccumList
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
             Btn_GoPolicy:SENSITIVE = yes
             Bn_Facultative:SENSITIVE = (CESSION.FacPct > 0)
             B_Reports:SENSITIVE = yes
             MAIN-REC               = RECID(CESSION)
             LC_CurCode             = CURRENCY.Cur_Short
             LI_Holder              = POLCOM.PIN
             LI_InsPIN              = POLCOM.InsPIN
             LL_Accumulation        = (CESSION.ACardNo > 0) OR (LD_AccSAR > 0)
             LC_SARBase    = ENTRY(INTEGER(CESSION.SAR_Base),
                             "Sum Insured,Max.Probable Loss,Greatest Risk")
             LI_Work       = (POLCOM.Policy_Seq MODULO 100)
             LL_Proposal   = (POLCOM.Rec_Type = "0")
             LL_Amendment  = (LI_Work > 0)
             LC_StatusDesc = ENTRY(INDEX("01289",CESSION.CessStatus),
                     "Pending,Needs Facultative,Waiving for R/I,Rejected,Proceed")
             dRemainingSAR = (IF CESSION.SpcFac THEN CESSION.SpcFacSAR ELSE CESSION.Sum_at_Risk)
             LD_S1Pct = Round(CESSION.SnSAR[1] * 100 / dRemainingSAR, 2)
             LD_S2Pct = Round(CESSION.SnSAR[2] * 100 / dRemainingSAR, 2)
             LD_S3Pct = Round(CESSION.SnSAR[3] * 100 / dRemainingSAR, 2)
             LD_F1Pct = Round(CESSION.FoSAR[1] * 100 / dRemainingSAR, 2)
             LD_F2Pct = Round(CESSION.FoSAR[2] * 100 / dRemainingSAR, 2)
             LD_F3Pct = Round(CESSION.FoSAR[3] * 100 / dRemainingSAR, 2)
             LI_Work  = (IF CESSION.UW_Eval = 0 THEN 5 ELSE CESSION.UW_Eval)
             LC_Evaluation = ENTRY(LI_Work, "Very Bad,Bad,Acceptable,Good,Very Good")
             LC_F1Status  = ENTRY(INTEGER(Cession.FoStatus[1]) + 1, LC_FacobStatus)
             LC_F2Status  = ENTRY(INTEGER(Cession.FoStatus[2]) + 1, LC_FacobStatus)
             LC_F3Status  = ENTRY(INTEGER(Cession.FoStatus[3]) + 1, LC_FacobStatus).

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

      RUN lib\GetFull.p  ("_RI-CESSION-SIGN", CESSION.Rec_Sign, "0", no, 
                          OUTPUT LC_RecSign).
      ASSIGN LC_RecSign:BGCOLOR = INTEGER(ENTRY(INTEGER(CESSION.Rec_Sign) + 1, "9,9,9,9,4,4,4,12,3"))
             CESSION.NetPremium:BGCOLOR = LC_RecSign:BGCOLOR.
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

      RUN lib\GetPName.p (POLCOM.PIN,    no, OUTPUT LC_Holder).
      IF POLCOM.InsPIN > 0 THEN
         RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_Insured).
      ELSE
         ASSIGN LC_Insured = "".
      
      IF LL_Proposal THEN 
         ASSIGN Btn_GoPolicy:LABEL    = "Open Proposal"
                LC_PolicyStatus:LABEL = "Proposal Status"
                LC_Work               = POLCOM.Status_Code.
      ELSE DO:                     /* Get Current In Force Policy Status */
         ASSIGN Btn_GoPolicy:LABEL    = "Open Policy"
                LC_PolicyStatus:LABEL = "Policy Status".
         FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "1" 
                               AND B-POLCOM.Product   = CESSION.Product
                               AND B-POLCOM.Policy_No = CESSION.Policy_No
                                NO-LOCK NO-ERROR.
         IF NOT AVAILABLE B-POLCOM 
            THEN ASSIGN LC_Work = "".
            ELSE ASSIGN LC_Work = B-POLCOM.Status_Code.
      END.
      RUN lib\GetFull.p  ("_POL-STATUS", LC_Work, "0", no, OUTPUT LC_PolicyStatus).
      ASSIGN CESSION.NetPremium:LABEL = ENTRY(INTEGER(CESSION.Rec_Sign) + 1,
             "Net Premium,Net Premium,Net Premium,Net Premium,,,Cash Loss,Claim Amount,Recovery Amount").

      OPEN QUERY COVER-BRW 
             FOR EACH POLATM WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
                               AND POLATM.Class_Code = CESSION.Class_Code NO-LOCK,
                 EACH COVERAGE OF POLATM NO-LOCK.

      DISPLAY {&LIST-1}.
      ENABLE LL_Proposal LL_Amendment POLCOM.OldSystem WITH FRAME MAIN-FRAME.
      IF LL_Accumulation THEN DO:
         IF AVAILABLE PRODUCT AND
            PRODUCT.Ins_Person THEN DO:
            HIDE    CESSION.ACardNo CESSION.ACPolShare IN FRAME MAIN-FRAME.
            DISPLAY LL_Accumulation LD_AccSumatRisk  WITH FRAME MAIN-FRAME.
         END.
         ELSE DO:
            HIDE    LD_AccSumatRisk IN FRAME MAIN-FRAME.
            DISPLAY LL_Accumulation CESSION.ACardNo CESSION.ACPolShare WITH FRAME MAIN-FRAME.
         END.
         ENABLE LL_Accumulation WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE LL_Accumulation LD_AccSumatRisk CESSION.ACardNo CESSION.ACPolShare
           IN FRAME MAIN-FRAME.
      END.
      RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).
   END.
   ELSE DO WITH FRAME MAIN-FRAME:
      ASSIGN Btn_GoPolicy:SENSITIVE = no
             Bn_Facultative:SENSITIVE = no
             B_Reports:SENSITIVE = no
             MAIN-REC               = ?
             LL_3UWMember           = no
             LC_CurCode             = ""
             LC_Evaluation          = "".
      OPEN QUERY COVER-BRW 
             FOR EACH POLATM WHERE POLATM.Pol_SerNo  = ?
                               AND POLATM.Class_Code = ? NO-LOCK, 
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


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* HOUSEKEEPING Code */
ASSIGN MAIN-WIN:TITLE = "Reinsurance Cessions by Path (Class of Business)"
       POLCOM.Endors_No:READ-ONLY IN BROWSE MAIN-BRW = yes.

IF PC_Class <> "" THEN DO:
   IF PI_PathSeq > 0 THEN
      FIND RIPATH WHERE RIPATH.Class_Code = PC_Class 
                    AND RIPATH.Path_Seq   = PI_PathSeq NO-LOCK NO-ERROR.
   ELSE
      FIND FIRST RIPATH WHERE RIPATH.Class_Code = PC_Class NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RIPATH THEN RETURN "ERROR".

   FIND CLOFBUS WHERE CLOFBUS.Class_Code = RIPATH.Class_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CLOFBUS THEN RETURN "ERROR".

   ASSIGN LC_Class       = CLOFBUS.Class_Code
          LI_PathSeq     = RIPATH.Path_Seq
          LC_PathName    = CLOFBUS.Class_Desc +
                           (IF LI_PathSeq = 0
                               THEN " (All Path Nos.)"
                               ELSE " (Path Seq: " + STRING(LI_PathSeq,"999") + ")")
          LI_FromSeq     = LI_PathSeq
          LI_ToSeq       = (IF LI_PathSeq = 0 THEN 9999 ELSE LI_PathSeq).
END.
ELSE DO:
   ASSIGN LC_Class       = ""
          LI_PathSeq     = 0
          LC_PathName    = ""
          LI_FromSeq     = 0
          LI_ToSeq       = 9999.
END.

{incl\TM-MainX.i}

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
  DISPLAY CB_StatusCode LC_PolRecType LC_Class LI_PathSeq LC_PathName LC_Product 
          LI_PolicyNo 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CESSION THEN 
    DISPLAY CESSION.Created_on 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.OldSystem POLCOM.Und_Yr POLCOM.Inception POLCOM.Expiry 
          POLCOM.EndInception 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE Btn_GoPolicy B_Edit B_Reports B_Done CB_StatusCode LC_PolRecType 
         LC_Class LI_PathSeq MAIN-BRW POLCOM.OldSystem COVER-BRW 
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
   IF PC_Class <> "" THEN DO:
      ASSIGN LC_Class:SENSITIVE   = no
             LC_Class:FGCOLOR     = 14
             LC_Class:BGCOLOR     = 7.
      IF PI_PathSeq > 0 THEN
         ASSIGN LI_PathSeq:SENSITIVE = no
                LI_PathSeq:FGCOLOR   = 14
                LI_PathSeq:FGCOLOR   = 7.
   END.
   
   OPEN QUERY MAIN-BRW
        FOR EACH {&MAIN-TABLE}
                 {&WHERE-CLAUSE}.
   IF AVAILABLE {&MAIN-TABLE} THEN DO:
      ASSIGN Btn_GoPolicy:SENSITIVE = yes
           Bn_Facultative:SENSITIVE = (CESSION.FacPct > 0).
      GET FIRST MAIN-BRW.
      ASSIGN MAIN-REC = RECID({&MAIN-TABLE}).
      REPOSITION MAIN-BRW TO RECID MAIN-REC NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
      APPLY "VALUE-CHANGED" TO MAIN-BRW.
   END.
   ELSE DO:
      ASSIGN Btn_GoPolicy:SENSITIVE = no
             Bn_Facultative:SENSITIVE = no.
      HIDE {&LIST-1}.
      IF LC_Class = "" THEN
         APPLY "ENTRY" TO LC_Class.
      ELSE
         APPLY "ENTRY" TO CB_StatusCode.
   END.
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
          MAIN-BRW:PRIVATE-DATA = (IF LC_StatusCode = "0" THEN "Pending"
                               ELSE (IF LC_StatusCode = "1" THEN "Issued" ELSE "Rejected")) +
                           " Cessions of R/I Path: " + LC_Class + "-" + 
                           (IF LI_PathSeq = 0 THEN "ALL" ELSE LI_PathSeq:SCREEN-VALUE) +
                           " - " + LC_PathName + " (" +
                           (IF LC_PolRecType = "A" THEN "All Policies)"
                               ELSE (IF LC_PolRecType = "0" 
                                        THEN "Proposal: "
                                        ELSE "Policy no: ") +
                                    LC_Product + "/" + LI_PolicyNo:SCREEN-VALUE) + ")".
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
   ASSIGN LL_Work = LC_PolRecType:MOVE-AFTER-TAB(LI_PathSeq:Handle)
          LL_Work = LC_PRoduct:MOVE-AFTER-TAB(LC_PolRecType:Handle)
          LL_Work = Btn_GoPolicy:MOVE-AFTER-TAB(COVER-BRW:Handle).
   Run OpenQuery.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

