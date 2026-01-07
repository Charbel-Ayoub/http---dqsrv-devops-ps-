&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\RIManCss.w
 Description: Policy R/I Manual Cessions
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           RIManCss
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE MAIN-BROWSE      CESSION-BRW
&SCOPED-DEFINE CHILD-TABLE      CESSION
&SCOPED-DEFINE B-CANCEL         yes
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE RETURN-LIST      CB_Evaluation, CB_SARBasis
/* &SCOPED-DEFINE PRE-RUN          */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

{incl\TM-InitX.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
 DEF INPUT  PARAMETER PX_Action   AS CHAR          NO-UNDO.
 DEF INPUT  PARAMETER WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_Done     AS LOG           NO-UNDO.
&ELSE
 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEF VAR WIN-HANDLE    AS WIDGET-HANDLE NO-UNDO.
 DEF VAR PX_Action     AS CHAR INIT "Edit" NO-UNDO.
 DEF VAR PL_Done       AS LOG           NO-UNDO.

 FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "1" 
               AND POLCOM.Product  = "KYN"
               AND POLCOM.Status_Code = "I" 
               AND POLCOM.Policy_No = 52444 /*
                   POLCOM.Pol_SerNo = 28320 */
               NO-ERROR.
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

DEF BUFFER B-CESSION  FOR CESSION.
DEF BUFFER B-FACESS   FOR FACESS.
DEF BUFFER B-POLCOM   FOR POLCOM.

 DEF VAR LL_CanEdit    AS LOG  INIT no  NO-UNDO.
 DEF VAR LL_1UWMember  AS LOG  INIT no  NO-UNDO.
 DEF VAR LL_2UWMember  AS LOG  INIT no  NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 3   NO-UNDO.

DEF VAR P_Action      AS CHAR  NO-UNDO.
DEF VAR LC_MainClass  AS CHAR  NO-UNDO.
DEF VAR LL_Proposal   AS LOG   NO-UNDO.
DEF VAR CESSION-RECID AS RECID NO-UNDO.
DEF VAR LL_PathExcludeRisk AS LOG NO-UNDO.
DEF VAR LL_SendTo2Uw       AS LOG NO-UNDO.
DEF VAR LC_Risk_ID    AS CHAR  NO-UNDO.
DEF VAR LI_UW_Eval    AS INT   NO-UNDO.
DEF VAR LC_SAR_Base   AS CHAR  NO-UNDO.
DEF VAR LC_FoStatus1  AS CHAR  NO-UNDO.
DEF VAR LC_FoStatus2  AS CHAR  NO-UNDO.
DEF VAR LC_FoStatus3  AS CHAR  NO-UNDO.
DEF VAR LD_MaxFacPct  AS DEC   NO-UNDO.
DEF VAR LD_MainSAR    AS DEC   NO-UNDO.
DEF VAR LD_MainFac    AS DEC   NO-UNDO.
DEF VAR LL_FirstTime  AS LOG   NO-UNDO.
DEF VAR LC_PolRef     AS CHAR  NO-UNDO.
DEF VAR LC_FacLog     AS CHAR  NO-UNDO.
DEF VAR LL_Certificate AS LOG  NO-UNDO.
DEF VAR LL_TTYLimit   AS LOG   NO-UNDO.
DEF VAR LC_Program    AS CHAR  NO-UNDO.

DEF VAR LD_OldFacPct  AS DEC   NO-UNDO.
DEF VAR LL_UseOldPct  AS LOG   NO-UNDO.

DEF VAR LL_AccumPIN   AS LOG   NO-UNDO.
DEF VAR LC_AccumList  AS CHAR  NO-UNDO.
DEF VAR LI_CurDec     AS INT   NO-UNDO.
DEF VAR LD_CmpFacSAR  AS DEC  NO-UNDO.
DEF VAR LC_SrcOfBus   AS CHAR NO-UNDO.
DEF VAR LD_TTYSAR     AS DEC  NO-UNDO.
DEF VAR LC_RiskID     AS CHAR NO-UNDO.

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
&Scoped-define INTERNAL-TABLES CESSION

/* Definitions for BROWSE CESSION-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-CESSION-BRW ~
(CESSION.Class_Code +  "-"  +  STRING (CESSION.Path_Seq, "999" )) ~
CESSION.CSerNo CESSION.Sum_at_Risk CESSION.Risk_ID CESSION.FacPct ~
CESSION.QsPct ~
(ROUND((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100 / CESSION.Sum_at_Risk,2)) ~
(ROUND((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100  / CESSION.Sum_at_Risk,2)) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CESSION-BRW 
&Scoped-define QUERY-STRING-CESSION-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = POLCOM.Product ~
 AND CESSION.Policy_No = POLCOM.Policy_No ~
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND CESSION.CSerNo = (POLCOM.Policy_Seq * 100) ~
 AND CESSION.Rec_Sign = "0" NO-LOCK
&Scoped-define OPEN-QUERY-CESSION-BRW OPEN QUERY CESSION-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = POLCOM.Product ~
 AND CESSION.Policy_No = POLCOM.Policy_No ~
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND CESSION.CSerNo = (POLCOM.Policy_Seq * 100) ~
 AND CESSION.Rec_Sign = "0" NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CESSION-BRW CESSION
&Scoped-define FIRST-TABLE-IN-QUERY-CESSION-BRW CESSION


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-CESSION-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.OldSystem 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LL_Amendment LL_Renewal LL_ResetFacultative ~
B_Add B_Edit B_Delete B_Reports B_Help B_Done CB_Evaluation Bn_Reject ~
CESSION-BRW Btn_Save B_Cancel 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal POLCOM.Inception ~
POLCOM.Src_of_Bus POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception ~
CESSION.QsPct CESSION.QsSAR CESSION.SnSAR[1] CESSION.SnSAR[2] ~
CESSION.SnSAR[3] CESSION.FoSAR[1] CESSION.FoSAR[2] CESSION.FoSAR[3] ~
POLCOM.OldSystem 
&Scoped-define DISPLAYED-TABLES POLCOM CESSION
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE CESSION
&Scoped-Define DISPLAYED-OBJECTS LI_PIN LC_PINName LC_Product LI_Insured ~
LC_InsuredName LC_CurCode LL_Amendment LL_Renewal LL_ResetFacultative ~
CB_Evaluation LC_CurShort LD_NetPremium LD_SumInsured LD_FacPct LD_FacSAR ~
LL_FacultOK LD_S1Pct LI_Risk_No LC_RiskNo LD_SXPct LD_S2Pct LI_RI_Ret ~
LI_UW_Ret CB_SARBasis LD_Sum_at_Risk LC_Status LD_S3Pct LD_F1Pct LL_F1OK ~
LD_FXPct LD_F2Pct LL_F2OK LD_FacPlaced LD_F3Pct LL_F3OK LD_FacRemaining 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_NetPremium LD_SumInsured LD_FacPct LD_FacSAR ~
LL_FacultOK CESSION.QsPct CESSION.QsSAR LD_S1Pct CESSION.SnSAR[1] ~
LI_Risk_No LC_RiskNo LD_SXPct LD_S2Pct CESSION.SnSAR[2] LI_RI_Ret LI_UW_Ret ~
CB_SARBasis LD_Sum_at_Risk LC_Status LD_S3Pct CESSION.SnSAR[3] LD_F1Pct ~
CESSION.FoSAR[1] LL_F1OK LD_FXPct LD_F2Pct CESSION.FoSAR[2] LL_F2OK ~
LD_FacPlaced LD_AccumSAR LD_F3Pct CESSION.FoSAR[3] LL_F3OK LD_FacRemaining 
&Scoped-define List-2 LL_ResetFacultative CB_Evaluation 
&Scoped-define List-3 CB_Evaluation LD_FacPct LD_FacSAR LI_Risk_No ~
CB_SARBasis LD_Sum_at_Risk 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Facob1  NO-FOCUS
     LABEL "Facob &1 answer":L 
     SIZE 17.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Facob2  NO-FOCUS
     LABEL "Facob &2 answer":L 
     SIZE 17.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Facob3  NO-FOCUS
     LABEL "Facob &3 answer":L 
     SIZE 17.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Facultative 
     LABEL "Facultative Cessions" 
     SIZE 30.8 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reject  NO-FOCUS
     LABEL "&Reject Case":L 
     SIZE 13.6 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Save 
     LABEL "Save":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add a Manual Cession":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Cancel 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete Selected Cession":L 
     SIZE 5.6 BY 1.24.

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
     LABEL "Edit Selected Cession":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_Evaluation AS CHARACTER FORMAT "X(256)":U INITIAL "Acceptable" 
     LABEL "Risk is" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Very Bad","Bad","Acceptable","Good","Very Good" 
     DROP-DOWN-LIST
     SIZE 26.8 BY 1 TOOLTIP "Evaluate Risk"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_SARBasis AS CHARACTER FORMAT "X(256)":U INITIAL "Sum Insured" 
     LABEL "Consider" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Sum Insured","Max.Probable Loss","Greatest Risk" 
     DROP-DOWN-LIST
     SIZE 24.4 BY 1 TOOLTIP "Select Sum @Risk Basis"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 31 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurShort AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Risk Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 57.2 BY 1.05 TOOLTIP "Insured"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.6 BY 1.05 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.6 BY 1.05 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RiskNo AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.4 BY 1.05 TOOLTIP "Class of Business Risk Category"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.4 BY 1.14 TOOLTIP "Selected Cession Status"
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_AccumSAR AS DECIMAL FORMAT ">>>,>>>,>>>,>>>" INITIAL 0 
     LABEL "SAR" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05 TOOLTIP "Accumulation Sum @ Risk"
     BGCOLOR 12 FGCOLOR 15 .

DEFINE VARIABLE LD_F1Pct AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     LABEL "FACOB      #1" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.8 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_F2Pct AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     LABEL "#2" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.8 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_F3Pct AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     LABEL "#3" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.8 BY 1.05
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_FacPct AS DECIMAL FORMAT ">>9.99" INITIAL 0 
     LABEL "Facultative" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_FacPlaced AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "Placed" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "Already Placed as Facultative"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_FacRemaining AS DECIMAL FORMAT "->>9.99 %":U INITIAL 0 
     LABEL "Remaining" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "Remaining to Cede as Facultative"
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_FacSAR AS DECIMAL FORMAT ">>>,>>>,>>>,>>>" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_FXPct AS DECIMAL FORMAT ">>9.99%":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Total FACOB Cession %"
     BGCOLOR 7 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_NetPremium AS DECIMAL FORMAT "->>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_OCFac AS DECIMAL FORMAT ">>9.99 %":U INITIAL 0 
     LABEL "O/C Fac" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "O/Cover Policy Original Fac. Share"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_S1Pct AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     LABEL "Surplus    #1" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_S2Pct AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     LABEL "#2" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_S3Pct AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     LABEL "#3" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_SumInsured AS DECIMAL FORMAT ">>>,>>>,>>>,>>9" INITIAL 0 
     LABEL "Sum Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_Sum_at_Risk AS DECIMAL FORMAT ">>>,>>>,>>>,>>9" INITIAL 0 
     LABEL "Sum at Risk" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_SXPct AS DECIMAL FORMAT ">>9.99%":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11 BY 1.05 TOOLTIP "Total Surplus Cession %"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "Insured PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_Risk_No AS INTEGER FORMAT ">>>9" INITIAL 0 
     LABEL "Risk Catg" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_RI_Ret AS INTEGER FORMAT ">>9%" INITIAL 0 
     LABEL "Retain" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_UW_Ret AS INTEGER FORMAT ">>9%" INITIAL 0 
     LABEL "1st U/w" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.6 BY 1.05 TOOLTIP "1st u/w Retention"
     BGCOLOR 7 FGCOLOR 14 .

DEFINE RECTANGLE EDIT-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 30.2 BY 1.67
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-60
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.2 BY 1.62.

DEFINE RECTANGLE RECT-65
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47 BY 10.38.

DEFINE RECTANGLE RECT-66
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 28.2 BY 3.14.

DEFINE VARIABLE LL_Accumulation AS LOGICAL INITIAL no 
     LABEL "Accumulation":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .81
     FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.4 BY .81
     FGCOLOR 3 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_F1OK AS LOGICAL INITIAL no 
     LABEL "":L 
     VIEW-AS TOGGLE-BOX
     SIZE 3 BY 1.05 TOOLTIP "Facob #1 Cession Status"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_F2OK AS LOGICAL INITIAL no 
     LABEL "":L 
     VIEW-AS TOGGLE-BOX
     SIZE 3 BY 1.05 TOOLTIP "Facob #2 Cession Status"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_F3OK AS LOGICAL INITIAL no 
     LABEL "":L 
     VIEW-AS TOGGLE-BOX
     SIZE 3 BY 1.05 TOOLTIP "Facob #3 Cession Status"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FacultOK AS LOGICAL INITIAL no 
     LABEL "":L 
     VIEW-AS TOGGLE-BOX
     SIZE 3 BY 1.05 TOOLTIP "Facultive Cessions Status"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Manual AS LOGICAL INITIAL no 
     LABEL "Manual":L 
     VIEW-AS TOGGLE-BOX
     SIZE 14.4 BY .81 TOOLTIP "Checked if Manual Cession"
     FGCOLOR 3 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.4 BY .81
     FGCOLOR 3 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_ResetFacultative AS LOGICAL INITIAL no 
     LABEL "Reset &Facultative":L 
     VIEW-AS TOGGLE-BOX
     SIZE 27.2 BY .81 TOOLTIP "Activate to Reset Facultative %"
     FGCOLOR 4 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CESSION-BRW FOR 
      CESSION SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CESSION-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CESSION-BRW MAIN-WIN _STRUCTURED
  QUERY CESSION-BRW NO-LOCK DISPLAY
      (CESSION.Class_Code +  "-"  +  STRING (CESSION.Path_Seq, "999" )) COLUMN-LABEL "R / I Path" FORMAT "X(10)":U
            COLUMN-FGCOLOR 4
      CESSION.CSerNo FORMAT ">>>>>9":U COLUMN-FGCOLOR 4
      CESSION.Sum_at_Risk FORMAT ">>>>,>>>,>>>,>>9":U
      CESSION.Risk_ID COLUMN-LABEL "Risk" FORMAT " 99":U
      CESSION.FacPct COLUMN-LABEL "Fac. %" FORMAT ">>>9.99":U
      CESSION.QsPct COLUMN-LABEL "Q/S %" FORMAT ">>>9.99":U
      (ROUND((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100 / CESSION.Sum_at_Risk,2)) COLUMN-LABEL "Surp%" FORMAT ">>>9.99":U
      (ROUND((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100  / CESSION.Sum_at_Risk,2)) COLUMN-LABEL "Facob%" FORMAT ">>>9.99":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 77.6 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 20.6 NO-LABEL
     POLCOM.Rec_Type AT ROW 1.14 COL 83 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U
          SIZE 12.4 BY 2.62 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     POLCOM.Policy_No AT ROW 1.14 COL 103.4 COLON-ALIGNED AUTO-RETURN  FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 116.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 2.24 COL 9.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 2.24 COL 20.6 NO-LABEL
     POLCOM.Proposal AT ROW 2.24 COL 110.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal No"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 3.33 COL 9.6 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 3.33 COL 25 NO-LABEL
     POLCOM.Inception AT ROW 3.33 COL 110.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Policy Inception date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Src_of_Bus AT ROW 3.86 COL 83 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 16.8 BY 1.57 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 23
     LC_CurCode AT ROW 4.43 COL 9.6 COLON-ALIGNED
     POLCOM.Expiry AT ROW 4.43 COL 110.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Policy Expiry date"
          BGCOLOR 7 FGCOLOR 14 
     LL_Amendment AT ROW 4.62 COL 43.4 HELP
          "You Cannot Change this Setting"
     LL_Renewal AT ROW 4.62 COL 66.8 HELP
          "You Cannot Change this Setting"
     LL_ResetFacultative AT ROW 5.52 COL 11.6 HELP
          "Reset Facultative when Redistributing Risk?"
     POLCOM.Endors_No AT ROW 5.52 COL 110.8 COLON-ALIGNED
          LABEL "Endorsement no" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     B_Add AT ROW 5.91 COL 44.2 HELP
          "Add a Manual Cession"
     B_Edit AT ROW 5.91 COL 49.8 HELP
          "Modify Cession Information"
     B_Delete AT ROW 5.91 COL 55.4 HELP
          "Delete Manual Cession"
     B_Reports AT ROW 5.91 COL 60.8 HELP
          "Generate Reports"
     B_Help AT ROW 5.91 COL 66.4 HELP
          "Get Help on R/I Cessions"
     B_Done AT ROW 5.91 COL 72.2 HELP
          "Done"
     CB_Evaluation AT ROW 6.48 COL 9.6 COLON-ALIGNED HELP
          "U/writer Evaluation"
     POLCOM.EndInception AT ROW 6.62 COL 110.8 COLON-ALIGNED
          LABEL "Endorsement Inception"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     Bn_Reject AT ROW 17.29 COL 46 HELP
          "Press to Reject the Case"
     CESSION-BRW AT ROW 7.57 COL 1.2 HELP
          "Policy Reinsurance Cessions"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126.8 BY 21.81
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_CurShort AT ROW 7.81 COL 78.6 COLON-ALIGNED NO-LABEL
     LD_NetPremium AT ROW 7.81 COL 102.6 COLON-ALIGNED HELP
          "Net Premium" AUTO-RETURN 
     LD_SumInsured AT ROW 8.91 COL 102.6 COLON-ALIGNED HELP
          "Sum Insured" AUTO-RETURN 
     LD_FacPct AT ROW 11.14 COL 93.4 COLON-ALIGNED HELP
          "Facultative Cession % of Sum at Risk" AUTO-RETURN 
     LD_FacSAR AT ROW 11.14 COL 102.6 COLON-ALIGNED HELP
          "Sum Insured Ceded to Facultative" NO-LABEL AUTO-RETURN 
     LL_FacultOK AT ROW 11.14 COL 123
     CESSION.QsPct AT ROW 12.38 COL 93.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Quota Share" FORMAT ">>9.99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     CESSION.QsSAR AT ROW 12.38 COL 102.6 COLON-ALIGNED NO-LABEL AUTO-RETURN  FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LD_S1Pct AT ROW 13.62 COL 93.4 COLON-ALIGNED
     CESSION.SnSAR[1] AT ROW 13.62 COL 102.6 COLON-ALIGNED NO-LABEL AUTO-RETURN  FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_Risk_No AT ROW 13.81 COL 11.8 COLON-ALIGNED HELP
          "Risk No." AUTO-RETURN 
     LC_RiskNo AT ROW 13.81 COL 20.4 COLON-ALIGNED NO-LABEL
     LD_SXPct AT ROW 14.86 COL 78.2 COLON-ALIGNED NO-LABEL
     LD_S2Pct AT ROW 14.86 COL 93.4 COLON-ALIGNED
     CESSION.SnSAR[2] AT ROW 14.86 COL 102.6 COLON-ALIGNED NO-LABEL FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_RI_Ret AT ROW 14.91 COL 11.8 COLON-ALIGNED HELP
          "2nd U/writer Retention of Q/Share Limit" AUTO-RETURN 
     LI_UW_Ret AT ROW 14.91 COL 29.6 COLON-ALIGNED HELP
          "Underwriter Retention of Q/Share Limit"
     CB_SARBasis AT ROW 14.91 COL 52.2 COLON-ALIGNED HELP
          "How is Sum at Risk Based?"
     LD_Sum_at_Risk AT ROW 16.05 COL 52.2 COLON-ALIGNED HELP
          "Enter Sum at Risk" AUTO-RETURN 
     LC_Status AT ROW 16.1 COL 13.8 NO-LABEL
     LD_S3Pct AT ROW 16.1 COL 93.4 COLON-ALIGNED
     CESSION.SnSAR[3] AT ROW 16.1 COL 102.6 COLON-ALIGNED NO-LABEL FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LL_Manual AT ROW 17.24 COL 30.8 HELP
          "You Cannot Change this Setting"
     LD_F1Pct AT ROW 17.33 COL 93.4 COLON-ALIGNED
     CESSION.FoSAR[1] AT ROW 17.33 COL 102.6 COLON-ALIGNED NO-LABEL FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     LL_F1OK AT ROW 17.33 COL 123
     LL_Accumulation AT ROW 18.52 COL 30.8 HELP
          "You Cannot Change this Setting"
     LD_FXPct AT ROW 18.57 COL 78.2 COLON-ALIGNED NO-LABEL
     LD_F2Pct AT ROW 18.57 COL 93.4 COLON-ALIGNED
     CESSION.FoSAR[2] AT ROW 18.57 COL 102.6 COLON-ALIGNED NO-LABEL FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126.8 BY 21.81
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LL_F2OK AT ROW 18.57 COL 123
     LD_FacPlaced AT ROW 18.76 COL 13.2 COLON-ALIGNED
     LD_AccumSAR AT ROW 19.43 COL 37 COLON-ALIGNED HELP
          "Accumulation Sum @ Risk" AUTO-RETURN 
     LD_F3Pct AT ROW 19.81 COL 93.4 COLON-ALIGNED
     CESSION.FoSAR[3] AT ROW 19.81 COL 102.6 COLON-ALIGNED NO-LABEL FORMAT ">>>,>>>,>>>,>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 18 BY 1.05
          BGCOLOR 7 FGCOLOR 15 
     LL_F3OK AT ROW 19.81 COL 123
     LD_FacRemaining AT ROW 19.86 COL 13.2 COLON-ALIGNED
     Btn_Save AT ROW 20.86 COL 31.4 HELP
          "Save Record"
     B_Cancel AT ROW 20.86 COL 45.8 HELP
          "Cancel Modifications"
     Bn_Facultative AT ROW 21.14 COL 95.4 HELP
          "Update Facultative Cessions"
     POLCOM.OldSystem AT ROW 21.29 COL 61.4
          VIEW-AS TOGGLE-BOX
          SIZE 18.8 BY .86
          FGCOLOR 3 FONT 23
     LD_OCFac AT ROW 21.38 COL 13.2 COLON-ALIGNED
     Bn_Facob1 AT ROW 17.29 COL 61.2 HELP
          "Press to Reject the Case"
     Bn_Facob2 AT ROW 18.57 COL 61.2 HELP
          "Press to Reject the Case"
     Bn_Facob3 AT ROW 19.81 COL 61.2 HELP
          "Press to Reject the Case"
     RECT-65 AT ROW 10.67 COL 79.4
     RECT-66 AT ROW 18.05 COL 1.6
     RECT-60 AT ROW 5.71 COL 43.4
     EDIT-RECT AT ROW 20.62 COL 30.6
     "%SAR" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 10.33 COL 95.4
          FONT 4
     "Ceded SAR" VIEW-AS TEXT
          SIZE 13.2 BY .71 AT ROW 10.33 COL 104.6
          FONT 4
     "OK" VIEW-AS TEXT
          SIZE 3 BY .71 AT ROW 10.33 COL 123
          FONT 4
     "Cession" VIEW-AS TEXT
          SIZE 10 BY .71 AT ROW 15.86 COL 1.8
     "Status:" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 16.57 COL 5.6
     "Facultative" VIEW-AS TEXT
          SIZE 15.4 BY .95 AT ROW 17.62 COL 3.2
          FGCOLOR 4 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126.8 BY 21.81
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
         TITLE              = "Creating Manual Reinsurance Cession (Old System)"
         COLUMN             = 22.8
         ROW                = 5.24
         HEIGHT             = 21.81
         WIDTH              = 126.8
         MAX-HEIGHT         = 34.62
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 34.62
         VIRTUAL-WIDTH      = 204.8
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
/* BROWSE-TAB CESSION-BRW Bn_Reject MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Facob1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Facob1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Facob2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Facob2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Facob3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Facob3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Facultative IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLRICES-MAIN".

/* SETTINGS FOR COMBO-BOX CB_Evaluation IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR COMBO-BOX CB_SARBasis IN FRAME MAIN-FRAME
   NO-ENABLE 1 3                                                        */
/* SETTINGS FOR RECTANGLE EDIT-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[3] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurShort IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_RiskNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LD_AccumSAR IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LD_AccumSAR:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_F1Pct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_F2Pct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_F3Pct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FacPct IN FRAME MAIN-FRAME
   NO-ENABLE 1 3                                                        */
/* SETTINGS FOR FILL-IN LD_FacPlaced IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FacRemaining IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_FacSAR IN FRAME MAIN-FRAME
   NO-ENABLE 1 3                                                        */
/* SETTINGS FOR FILL-IN LD_FXPct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_NetPremium IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_OCFac IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_OCFac:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_S1Pct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_S2Pct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_S3Pct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_SumInsured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_Sum_at_Risk IN FRAME MAIN-FRAME
   NO-ENABLE 1 3                                                        */
/* SETTINGS FOR FILL-IN LD_SXPct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Risk_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 3                                                        */
/* SETTINGS FOR FILL-IN LI_RI_Ret IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_UW_Ret IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Accumulation IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Accumulation:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_F1OK IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_F2OK IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_F3OK IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_FacultOK IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Manual IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Manual:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_ResetFacultative IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CESSION.QsPct IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CESSION.QsSAR IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE RECT-60 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-65 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-66 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[3] IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CESSION-BRW
/* Query rebuild information for BROWSE CESSION-BRW
     _TblList          = "ims.CESSION"
     _Options          = "NO-LOCK"
     _Where[1]         = "CESSION.Product = POLCOM.Product
 AND CESSION.Policy_No = POLCOM.Policy_No
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
 AND CESSION.CSerNo = (POLCOM.Policy_Seq * 100)
 AND CESSION.Rec_Sign = ""0"""
     _FldNameList[1]   > "_<CALC>"
"(CESSION.Class_Code +  ""-""  +  STRING (CESSION.Path_Seq, ""999"" ))" "R / I Path" "X(10)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CESSION.CSerNo
"CESSION.CSerNo" ? ">>>>>9" "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CESSION.Sum_at_Risk
"CESSION.Sum_at_Risk" ? ">>>>,>>>,>>>,>>9" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.CESSION.Risk_ID
"CESSION.Risk_ID" "Risk" " 99" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.CESSION.FacPct
"CESSION.FacPct" "Fac. %" ">>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.CESSION.QsPct
"CESSION.QsPct" "Q/S %" ">>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > "_<CALC>"
"(ROUND((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) * 100 / CESSION.Sum_at_Risk,2))" "Surp%" ">>>9.99" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > "_<CALC>"
"(ROUND((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100  / CESSION.Sum_at_Risk,2))" "Facob%" ">>>9.99" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE CESSION-BRW */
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
ON HELP OF FRAME MAIN-FRAME
DO:
   APPLY "CHOOSE" TO B_Help.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facob1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facob1 MAIN-WIN
ON CHOOSE OF Bn_Facob1 IN FRAME MAIN-FRAME /* Facob 1 answer */
DO:
   LL_Work = ?.
   MESSAGE "Did FACOB # 1 ACCEPT the Risk?" SKIP(1)
     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
       TITLE "Getting FACOB # 1 Answer"
    UPDATE LL_WORK.
   IF LL_Work = ? THEN RETURN NO-APPLY.
   IF LL_Work THEN DO:
      ASSIGN LC_FoStatus1 = "4"
             LL_F1OK = yes.
   END.
   ELSE DO:
      ASSIGN LC_FoStatus1 = "5"
             LL_F1OK = no
             CESSION.FoSAR[1]:SCREEN-VALUE = ""
             LD_F1Pct = 0.
   END.
   DISPLAY LL_F1OK LD_F1Pct
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facob2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facob2 MAIN-WIN
ON CHOOSE OF Bn_Facob2 IN FRAME MAIN-FRAME /* Facob 2 answer */
DO:
   LL_Work = ?.
   MESSAGE "Did FACOB # 2 ACCEPT the Risk?" SKIP(1)
     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
       TITLE "Getting FACOB # 2 Answer"
    UPDATE LL_WORK.
   IF LL_Work = ? THEN RETURN NO-APPLY.
   IF LL_Work THEN DO:
      ASSIGN LC_FoStatus2 = "4"
             LL_F2OK = yes.
   END.
   ELSE DO:
      ASSIGN LC_FoStatus2 = "5"
             LL_F2OK = no
             CESSION.FoSAR[2]:SCREEN-VALUE = ""
             LD_F2Pct = 0.
   END.
   DISPLAY LL_F2OK LD_F2Pct
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facob3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facob3 MAIN-WIN
ON CHOOSE OF Bn_Facob3 IN FRAME MAIN-FRAME /* Facob 3 answer */
DO:
   LL_Work = ?.
   MESSAGE "Did FACOB # 3 ACCEPT the Risk?" SKIP(1)
     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
       TITLE "Getting FACOB # 3 Answer"
    UPDATE LL_WORK.
   IF LL_Work = ? THEN RETURN NO-APPLY.
   IF LL_Work THEN DO:
      ASSIGN LC_FoStatus3 = "4"
             LL_F3OK = yes.
   END.
   ELSE DO:
      ASSIGN LC_FoStatus3 = "5"
             LL_F3OK = no
             CESSION.FoSAR[3]:SCREEN-VALUE = ""
             LD_F3Pct = 0.
   END.
   DISPLAY LL_F3OK LD_F3Pct
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facultative
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facultative MAIN-WIN
ON CHOOSE OF Bn_Facultative IN FRAME MAIN-FRAME /* Facultative Cessions */
DO:
   ASSIGN POLCOM.Fac_Share = CESSION.FacPct. 
   RUN insur\ManFaCss.w (BUFFER POLCOM,
                         BUFFER PERSONS,
                         BUFFER PRODUCT,
                         BUFFER PRODSTR,
                         P_Action,
                         WIN-HANDLE).
   FIND CURRENT POLCOM EXCLUSIVE-LOCK NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reject
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reject MAIN-WIN
ON CHOOSE OF Bn_Reject IN FRAME MAIN-FRAME /* Reject Case */
DO:
   /*
   DEF VAR LC_Reason  AS CHAR   NO-UNDO.
   ASSIGN LL_Work   = no
          LC_Reason = "".
   MESSAGE "Sure you want to REJECT the WHOLE Case?" SKIP
     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm Rejecting Proposal"
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   RUN util\InpEdit.w ("Rejection Reason(s)",
                       "Please, Enter a brief description of the Reason(s) why this Case is being Rejected.",
                       INPUT-OUTPUT LC_Reason,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN NO-APPLY.  /* CANCEL was Pressed */
   IF LC_Reason = "" THEN DO:        /* Rejection Reason is Blank */
      MESSAGE "You must State Rejection Cause(s)!" SKIP(1)
              "Case was not Rejected"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.

   CLOSE QUERY CESSION-BRW.
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
      FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                         AND CESSION.Policy_No = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo:
         ASSIGN CESSION.CessStatus = "8"     /* Rejected */
                CESSION.Rec_Type   = "9".    /* Rejected */
      END.
      FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                        AND FACESS.CSign     = 0:
          IF FACESS.FCStatus > "0" AND          /* Contacted, Waiting or */
             FACESS.FCStatus < "4"              /* Confirmed */
             THEN FACESS.RejectAction = "2".       /* Inform Reinsurer */
             ELSE FACESS.RejectAction = "1".       /* Do Nothing */
          ASSIGN FACESS.FCStatus = "4".         /* Set as Rejected */
      END.
      ASSIGN POLCOM.Status_Code = "R"
             POLCOM.Status_Date = TODAY
             POLCOM.User_No     = GI_UserNo.

      CREATE POLSPCL.
      ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
             POLSPCL.RecType     = "6"        /* U/W Note */
             POLSPCL.RecNo       = 1          /* Rejection Reason(s) */
             POLSPCL.Details     = LC_Reason
             POLSPCL.UserDefined = yes.

      {insur\ResetPol.i}              /* Reset Policy Record */
      LC_FacLog = "*** CASE REJECTED " + LC_PolRef + "***".
      RUN SYSLOG IN DQ-LIB1 (LC_FacLog).

      MESSAGE "Case was Successfully Rejected."
         VIEW-AS ALERT-BOX INFORMATION.
   END.  
   RUN OpenQuery.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-WIN
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:  
   DEF VAR LC_RetVal          AS CHAR NO-UNDO.
   IF LD_NetPremium = 0 AND
      NOT PRODUCT.Group_Pol THEN DO:
      MESSAGE "Net Premium is Mandatory!".
      APPLY "ENTRY" TO LD_NetPremium.
      RETURN NO-APPLY.
   END.
   IF LD_SumInsured = 0 THEN DO:
      MESSAGE "Sum Insured is Mandatory!".
      APPLY "ENTRY" TO LD_SumInsured.
      RETURN NO-APPLY.
   END.
   IF LI_Risk_No = 0 THEN DO:
      MESSAGE "Risk Category is Mandatory!".
      APPLY "ENTRY" TO LI_Risk_No.
      RETURN NO-APPLY.
   END.
   ASSIGN CESSION.SAR_Base    = LC_SAR_Base
          CESSION.Risk_No     = LI_Risk_No  
          CESSION.Risk_ID     = LC_Risk_ID
          CESSION.Sum_at_Risk = LD_Sum_at_Risk
          CESSION.FacPct      = LD_FacPct
          CESSION.FacSAR      = LD_FacSAR
          CESSION.FoStatus[1] = LC_FoStatus1
          CESSION.FoStatus[2] = LC_FoStatus2
          CESSION.FoStatus[3] = LC_FoStatus3
          CESSION.RI_Ret      = LI_RI_Ret
          CESSION.UW_Eval     = POLCOM.UW_Eval.

   IF TRUE THEN 
      ASSIGN CESSION.NetPremium  = LD_NetPremium
             CESSION.Sum_Insured = LD_SumInsured.
   RUN DistributePath.
   ASSIGN LC_RetVal = RETURN-VALUE.
   CASE LC_RetVal:
        WHEN "MORE-FAC" THEN DO:
             MESSAGE "You Need to Cede More to Facultative!".
         END.
        WHEN "" THEN LC_WORK = "".
        OTHERWISE DO:
             MESSAGE "ERROR: [" + LC_RetVal + "]".
             APPLY "CHOOSE" TO B_Cancel.
             RETURN NO-APPLY.
        END.
   END CASE.
   
   DISPLAY LD_FacSAR        LD_FacPct
           CESSION.QsSAR    CESSION.QSPct
           CESSION.SnSAR[1] CESSION.SnSAR[2] CESSION.SnSAR[3]
           LD_S1Pct         LD_S2Pct         LD_S3Pct         LD_SXPct
           CESSION.FoSAR[1] CESSION.FoSAR[2] CESSION.FoSAR[3]
           LD_F1Pct         LD_F2Pct         LD_F3Pct         LD_FXPct
      WITH FRAME MAIN-FRAME.

   FIND CESSION WHERE RECID(CESSION) = CESSION-RECID NO-LOCK NO-ERROR.   
   ENABLE  CESSION-BRW B_Done B_Help
      WITH FRAME MAIN-FRAME.
   HIDE Bn_Facob1  Bn_Facob2 Bn_Facob3 
     IN  FRAME MAIN-FRAME.
   DISABLE LI_Risk_No CB_SARBasis LD_NetPremium  LD_SumInsured  
           LD_FacPct  LD_FacSAR   LD_Sum_at_Risk LI_RI_Ret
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
   HIDE Bn_Facob1  Bn_Facob2 Bn_Facob3 
     IN  FRAME MAIN-FRAME.
   ENABLE  CESSION-BRW B_Done B_Help
      WITH FRAME MAIN-FRAME.
   DISABLE LI_Risk_No CB_SARBasis LD_NetPremium  LD_SumInsured  
           LD_FacPct  LD_FacSAR   LD_Sum_at_Risk LI_RI_Ret
     WITH  FRAME MAIN-FRAME.
   RUN SetButtons.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete Selected Cession */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to Delete Selected Cession?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Pleasse Confirm Action"
    UPDATE LL_Work.
   IF LL_Work THEN DO:
      /* IF Facultative Exist, then DELETE THEM Too */
      FIND CESSION WHERE RECID(CESSION) = CESSION-RECID EXCLUSIVE-LOCK NO-ERROR.
      IF AVAILABLE CESSION THEN DO:
         LC_FacLog = "R/I CESS. DELETED Path: " + CESSION.Class_Code + "-" +
                      String(CESSION.Path_Seq,"999") +
                      " - s/n: " + String(CESSION.CSerNo,"9999") +
                      LC_PolRef.
         RUN SYSLOG IN DQ-LIB1 (LC_FacLog).
         DELETE CESSION.
         RUN OpenQuery.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit Process */
DO:
   DEF VAR LL_DifFacPct       AS LOG  NO-UNDO.
   DEF VAR LL_Error           AS LOG  NO-UNDO.
   DEF VAR LI_PIN             AS INT NO-UNDO.
   DEF VAR LI                 AS INT NO-UNDO.
   DEF VAR LC_PIN             AS CHAR NO-UNDO.
   
   IF P_ACTION <> "VIEW" THEN DO:
      IF AVAILABLE CESSION THEN DO:
         CLOSE QUERY CESSION-BRW.
         ASSIGN LC_PIN = ",".
         FOR EACH ALPINS WHERE ALPINS.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
             IF ALPINS.PIN = POLCOM.INSPIN  
                THEN ASSIGN ENTRY(1,LC_PIN) = STRING(ALPINS.PIN).
                ELSE ASSIGN ENTRY(2,LC_PIN) = STRING(ALPINS.PIN).
         END.
         IF LC_PIN = "," THEN ASSIGN LC_PIN = "0".
         ELSE IF ENTRY(2,LC_PIN) = "" THEN ASSIGN LC_PIN = STRING(POLCOM.INSPIN).
       DO LI = 1 TO NUM-ENTRIES(LC_PIN):
         ASSIGN LI_PIN = INTEGER(ENTRY(LI,LC_PIN)).    

         ASSIGN LD_MaxFacPct    = 0
                LL_DifFacPct    = no
                LD_MainSAR      = 0
                LD_MainFac      = 0
                LL_Error        = no
                PL_Done         = yes.
         FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                            AND CESSION.Policy_No = POLCOM.Policy_No
                            AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                            AND CESSION.PIN = LI_PIN 
                            AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100)
                            AND CESSION.Rec_Sign  = "0":
             IF CESSION.CessStatus = "8" THEN DO:
                PL_Done = no.
                LEAVE. /* Rejected */
             END.
             IF CESSION.Sum_at_Risk = 0 AND
                PRODUCT.Group_Pol THEN DO:
                MESSAGE "You Must Define Maximum Sum at Risk!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                LL_Error = yes.
                LEAVE.
             END.
             IF CESSION.Class_Code = LC_MainClass THEN
                ASSIGN LD_MainSAR  = CESSION.Sum_at_Risk
                       LD_MainFac  = CESSION.FacSAR.
                       /*LD_MainFacPct = ROUND(LD_MainFac * 100 / LD_MainSAR, 2). */
             IF CESSION.FacPct <> LD_MaxFacPct THEN
                ASSIGN LL_DifFacPct = (IF LD_MaxFacPct > 0 THEN yes ELSE No)
                       LD_MaxFacPct = (IF CESSION.FacPct > LD_MaxFacPct
                                          THEN CESSION.FacPct
                                          ELSE LD_MaxFacPct).
             ASSIGN LL_F1OK = (CESSION.FoSAR [1] = 0) OR
                              ((CESSION.FoSAR[1] > 0) AND 
                               (INDEX("014",CESSION.FoStatus[1]) > 0))
                    LL_F2OK = (CESSION.FoSAR [2] = 0) OR
                              ((CESSION.FoSAR[2] > 0) AND 
                               (INDEX("014",CESSION.FoStatus[2]) > 0))
                    LL_F3OK = (CESSION.FoSAR [3] = 0) OR
                              ((CESSION.FoSAR[3] > 0) AND 
                               (INDEX("014",CESSION.FoStatus[3]) > 0)).
             RUN GetFacStatus(CESSION.PIN).
             IF LD_FacRemaining > 0 THEN 
                ASSIGN PL_Done = no
                       CESSION.CessStatus = "1".        /* Facultative Incomplete*/
             ELSE
                IF LL_F1OK AND LL_F2OK AND LL_F3OK THEN
                   CESSION.CessStatus = "9".     /* Proceed */
                ELSE
                   ASSIGN CESSION.CessStatus = "2".     /* Waiting for R/I */
         END.
         IF LL_Error THEN DO:
            RUN OpenQuery.
            RETURN NO-APPLY.
         END.
         IF LL_DifFacPct THEN DO:
            LC_FacLog = "R/I CESS. MSG: You must Set Minimum Facultative% to: " +
                    STRING(LD_MaxFacPct, ">>9.99%") + LC_PolRef.
            RUN SYSLOG IN DQ-LIB1 (LC_FacLog).
            MESSAGE "You must Set Minimum Facultative % to: " +
                    STRING(LD_MaxFacPct, ">>9.99%").
            RUN OpenQuery.
            RETURN NO-APPLY.
         END.
         IF LI_PIN = POLCOM.INSPIN   OR LI_PIN = 0  THEN ASSIGN POLCOM.Fac_Share = 0.
         IF LI_PIN <> POLCOM.INSPIN AND LI_PIN <> 0 THEN ASSIGN POLCOM.Fac_Share2 = 0.
         IF LD_MaxFacPct > 0 THEN DO:
            IF LI_PIN = POLCOM.INSPIN   OR LI_PIN = 0  THEN ASSIGN POLCOM.Fac_Share = LD_MaxFacPct.
            IF LI_PIN <> POLCOM.INSPIN AND LI_PIN <> 0 THEN ASSIGN POLCOM.Fac_Share2 = LD_MaxFacPct.
            /*ASSIGN POLCOM.Fac_Share = LD_MaxFacPct.*/
            IF NOT CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo) THEN DO:
               LL_Work = no.
               MESSAGE "You Must Create Facultative Cessions Before Leaving," SKIP(1)
                       "Otherwise, All R/I Cessions will be Deleted." SKIP(1)
                       "        Sure you want to Leave Now?" SKIP(1)
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Please Confirm Action"
                UPDATE LL_WORK.
               IF NOT LL_WORK THEN DO:
                  RUN OpenQuery.
                  RETURN NO-APPLY.
               END.
               PL_Done = no.
            END.
            ELSE DO:
               IF LD_FacRemaining > 0 THEN DO:
                  LL_Work = no.
                  MESSAGE "You Must Place All Facultative Cessions Before Leaving," SKIP(1)
                          "Otherwise, All R/I Cessions will be Deleted." SKIP(1)
                          "        Sure you want to Leave Now?" SKIP(1)
                     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                    TITLE "Please Confirm Action"
                   UPDATE LL_WORK.
                  IF NOT LL_WORK THEN DO:
                     RUN OpenQuery.
                     RETURN NO-APPLY.
                  END.
                  PL_Done = no.
               END.
            END.
         END.
         ELSE DO:
           IF CAN-FIND(FIRST FACESS 
                              WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo) THEN DO:
              FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo:
                  DELETE FACESS.
              END.
           END.
         END.
         /*
         CLOSE QUERY CESSION-BRW.
         IF NOT PL_Done THEN DO:
            FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                               AND CESSION.Policy_No = POLCOM.Policy_No
                               AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                               AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100)
                               AND CESSION.Rec_Sign  = "0":
                /* MESSAGE "Before - Policy:" POLCOM.Pol_SerNo "Cession:" CESSION.Pol_SerNo. */
                DELETE CESSION.
                /* MESSAGE "After - Policy:" POLCOM.Pol_SerNo "Cession:" CESSION.Pol_SerNo. */
            END.
            FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo:
                DELETE FACESS.
            END.
         END.
         */
      END.
      END.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit Selected Cession */
DO:
   FIND CESSION WHERE RECID(CESSION) = CESSION-RECID 
                EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE CESSION THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "Please, Try again Later.".
      RETURN NO-APPLY.
   END.
   FIND RIPATH WHERE RIPATH.Class_Code = CESSION.CLass_Code
                 AND RIPATH.Path_Seq   = CESSION.Path_Seq NO-LOCK NO-ERROR.
   DISABLE CESSION-BRW CB_Evaluation LL_ResetFacultative
           Bn_Reject B_Add B_Delete B_Done B_Edit B_Reports
      WITH FRAME MAIN-FRAME.
   EDIT-RECT:VISIBLE = yes.
   ENABLE LI_Risk_No 
          CB_SARBasis
          LD_FacPct     /* WHEN NOT PRODUCT.Group_Pol */
          LD_FacSAR     /* WHEN NOT PRODUCT.Group_Pol */
          LI_RI_Ret
          B_Cancel   Btn_Save 
     WITH FRAME MAIN-FRAME.
   ASSIGN                        /* 3 = Waiting , Accepted or Rejected */
          Bn_Facob1:VISIBLE   = (CESSION.FoStatus[1] > "1")
          Bn_Facob1:SENSITIVE = Bn_Facob1:VISIBLE
          Bn_Facob2:VISIBLE   = CESSION.FoStatus[2] > "1"
          Bn_Facob2:SENSITIVE = Bn_Facob2:VISIBLE
          Bn_Facob3:VISIBLE   = CESSION.FoStatus[3] > "1"
          Bn_Facob3:SENSITIVE = Bn_Facob3:VISIBLE.

   ENABLE LD_NetPremium WHEN NOT PRODUCT.Group_Pol
          LD_SumInsured
     WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO CB_SARBasis.
   IF LD_FacPct > 0 THEN
      APPLY "ENTRY" TO LD_FacPct.
   ELSE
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


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Print */
DO:
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = no.
  RUN util\Reports.p("CESSION", CESSION-RECID, CURRENT-WINDOW).
  ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
  APPLY "ENTRY" TO CESSION-BRW IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Evaluation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Evaluation MAIN-WIN
ON VALUE-CHANGED OF CB_Evaluation IN FRAME MAIN-FRAME /* Risk is */
DO:
    DEF VAR lipin AS INT NO-UNDO.  
    ASSIGN CB_Evaluation
          LI_UW_Eval = CB_Evaluation:LOOKUP(CB_Evaluation).
   IF LI_UW_Eval <> POLCOM.UW_Eval OR
      LL_FirstTime THEN DO:
      CLOSE QUERY CESSION-BRW.
      ASSIGN POLCOM.UW_Eval = LI_UW_Eval.
      FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                         AND CESSION.Policy_No = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                         AND CESSION.CSerNo     = (POLCOM.Policy_Seq * 100):
          FIND PRODRI WHERE PRODRI.Product    = CESSION.Product
                        AND PRODRI.Class_Code = CESSION.Class_Code NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PRODRI THEN DO:
             MESSAGE "Product Strategy is Missing Class of Business".
          END.
          LC_Risk_ID = CESSION.Risk_ID.

          ASSIGN CESSION.UW_Eval = LI_UW_Eval.
          FIND COBRISK WHERE COBRISK.Class_Code = CESSION.Class_Code
                         AND COBRISK.Risk_No    = CESSION.Risk_No NO-LOCK NO-ERROR.
          IF NOT AVAILABLE COBRISK THEN 
             ASSIGN CESSION.RI_Ret = 0.
          ELSE DO:
             FIND RICOBRSK WHERE RICOBRSK.Class_Code = CESSION.Class_Code
                             AND RICOBRSK.Path_Seq   = CESSION.Path_Seq
                             AND RICOBRSK.Risk_No    = CESSION.Risk_No NO-LOCK NO-ERROR.
             IF NOT AVAILABLE RICOBRSK THEN 
                ASSIGN CESSION.RI_Ret = 0.
             ELSE DO:
                ASSIGN CESSION.Risk_ID = RICOBRSK.Risk_ID.
                FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code
                                AND RIPTHRSK.Path_Seq   = CESSION.Path_Seq
                                AND RIPTHRSK.Risk_ID    = CESSION.Risk_ID NO-LOCK NO-ERROR.
                IF NOT AVAILABLE RIPTHRSK THEN
                   ASSIGN CESSION.RI_Ret = 0.
                ELSE
                   ASSIGN CESSION.RI_Ret = (IF LL_FirstTime
                                               THEN CESSION.RI_Ret
                                               ELSE RIPTHRSK.QS_Ratio[LI_UW_Eval]).
             END.
          END.   
          IF CESSION.RI_Ret = 0 THEN DO:
             ASSIGN CESSION.CessStatus = "0"
                    CESSION.FacPct     = 100
                    CESSION.FacSAR     = CESSION.Sum_at_Risk.
          END.
          ELSE DO:
             IF LL_ResetFacultative THEN DO:
                ASSIGN CESSION.FacPct = 0
                       CESSION.FacSAR = 0.
             END.
          END.
          ASSIGN LD_FacPlaced = 0.

          ASSIGN LD_FacSAR    = CESSION.FacSAR
                 LD_CmpFacSAR = LD_FacSAR.
          ASSIGN LL_AccumPIN  = no
                 LD_AccumSAR  = 0
                 LC_AccumList = (IF CESSION.AccumList <> "" 
                                THEN CESSION.AccumList
                                ELSE "0,0,0,0,0,0,0,0,0")
                 LC_Program   = "insur\prod\PINAccum.p"
                 LC_Program   = GetProgram(LC_Program, GL_Develop).
          IF P_Action <> "View" THEN DO:
             IF PRODUCT.Ins_Person AND 
                PRODUCT.Category <> "H" AND
                AVAILABLE PRODRI THEN DO:
                ASSIGN lipin = (IF CESSION.PIN = 0 THEN POLCOM.InsPIN ELSE CESSION.PIN).
                RUN VALUE(LC_Program) (lipin, PRODRI.Class_Code, POLCOM.Pol_SerNo,
                                       OUTPUT LC_AccumList).
             END.
          END.
          ASSIGN LD_AccumSAR = DECIMAL(ENTRY(1,LC_AccumList))
                 LL_AccumPIN = (LD_AccumSAR > 0)
                 LL_Accumulation = LL_AccumPIN.

          RUN DistributePath.
      END. /* FOR EACH CESSION ... */
      ASSIGN LL_FirstTime = no.
      RUN OpenQuery.
      APPLY "VALUE-CHANGED" TO CESSION-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_SARBasis
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_SARBasis MAIN-WIN
ON VALUE-CHANGED OF CB_SARBasis IN FRAME MAIN-FRAME /* Consider */
DO:
   ASSIGN CB_SARBasis
          LC_SAR_Base = STRING(CB_SARBasis:LOOKUP(CB_SARBasis),"9").
   IF LC_SAR_Base = "1" THEN DO:
      ASSIGN LD_Sum_at_Risk = LD_SumInsured
             LD_Sum_at_Risk:SENSITIVE = no
             LD_Sum_at_Risk:SCREEN-VALUE = STRING(LD_SumInsured, ">>>,>>>,>>>,>>9").
      IF LL_PathExcludeRisk THEN DO:
         ASSIGN  LD_FacSAR = LD_Sum_at_Risk.
         DISPLAY LD_FacSAR
            WITH FRAME MAIN-FRAME. 
      END.
   END.
   ELSE DO:
      IF LC_SAR_Base = "2" AND NOT RIPATH.Use_MPL THEN DO:
         MESSAGE "Maximum Probable Loss Not Allowed under Path Treaties!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LD_Sum_at_Risk:SENSITIVE = yes
             LD_Sum_at_Risk:SCREEN-VALUE = STRING(LD_Sum_at_Risk, ">>>,>>>,>>>,>>9").
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CESSION-BRW
&Scoped-define SELF-NAME CESSION-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION-BRW MAIN-WIN
ON DELETE-CHARACTER OF CESSION-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION-BRW MAIN-WIN
ON ENTRY OF CESSION-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN CB_Evaluation:INNER-LINES = NUM-ENTRIES(CB_Evaluation:LIST-ITEMS)
          CB_SARBasis:INNER-LINES   = NUM-ENTRIES(CB_SARBasis:LIST-ITEMS)
          B_Cancel:VISIBLE  = no
          Btn_Save:VISIBLE  = no
          EDIT-Rect:VISIBLE = no.
   IF P_Action <> "View" AND 
      LL_FirstTime THEN DO:
      ASSIGN CB_Evaluation = CB_Evaluation:ENTRY(LI_UW_Eval).
      DISPLAY CB_Evaluation 
         WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO CB_Evaluation.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION-BRW MAIN-WIN
ON INSERT-MODE OF CESSION-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Add.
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
   IF AVAILABLE CESSION THEN DO:
      ASSIGN LI_UW_Ret      = CESSION.UW_Ret
             LI_Insured     = (IF CESSION.PIN = 0 THEN POLCOM.InsPIN ELSE CESSION.PIN)
             LI_RI_Ret      = CESSION.RI_Ret
             LC_SAR_Base    = CESSION.SAR_Base
             LI_Risk_No     = CESSION.Risk_No
             LC_Risk_ID     = CESSION.Risk_ID
             LD_Sum_at_Risk = CESSION.Sum_at_Risk
             LD_FacPct      = CESSION.FacPct
             LD_FacSAR      = CESSION.FacSAR
             LD_CmpFacSAR   = LD_FacSAR
             LC_FoStatus1   = CESSION.FoStatus[1]
             LC_FoStatus2   = CESSION.FoStatus[2]
             LC_FoStatus3   = CESSION.FoStatus[3]
             LD_NetPremium  = (IF PRODUCT.Group_Pol 
                                  THEN (IF CESSION.CSerNo = 0 THEN 0 ELSE CESSION.NetPremium)
                                  ELSE CESSION.NetPremium)
             LD_SumInsured  = CESSION.Sum_Insured.

      ASSIGN LD_TTYSar      = CESSION.Sum_at_Risk
             LL_TTYLimit    = no.
      RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).

      /* MESSAGE LC_FoStatus1 SKIP
              LC_FoStatus2 SKIP
              LC_FoStatus3. */
      FIND PRODRI WHERE PRODRI.Product    = CESSION.Product
                    AND PRODRI.Class_Code = CESSION.Class_Code NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODRI THEN DO:
         MESSAGE "Product Strategy is Missing Class of Business".
         ASSIGN B_Edit:SENSITIVE = no.
      END.
      ASSIGN LL_AccumPIN  = no
             LD_AccumSAR  = 0
             LC_AccumList = (IF CESSION.AccumList <> "" 
                                THEN CESSION.AccumList
                                ELSE "0,0,0,0,0,0,0,0,0")
             LC_Program   = "insur\prod\PINAccum.p"
             LC_Program   = GetProgram(LC_Program, GL_Develop).
      IF P_Action <> "View" THEN DO:
         IF PRODUCT.Ins_Person AND 
            PRODUCT.Category <> "H" AND
            AVAILABLE PRODRI THEN DO:
            RUN VALUE(LC_Program) (LI_Insured, PRODRI.Class_Code, POLCOM.Pol_SerNo,
                                   OUTPUT LC_AccumList).
         END.
      END.
      ASSIGN LD_AccumSAR = DECIMAL(ENTRY(1,LC_AccumList))
             LL_AccumPIN = (LD_AccumSAR > 0)
             LL_Accumulation = LL_AccumPIN.
      /***adj by e.bitar on 25/06/2002 to run group credit bnk.
      ASSIGN LD_AccumSAR = 0
             LL_AccumPIN = (LD_AccumSAR > 0)
             LL_Accumulation = LL_AccumPIN.*/
      /***/        
      DISPLAY LL_Accumulation LD_AccumSAR LI_Insured LC_InsuredName
              WITH FRAME MAIN-FRAME.
      ENABLE  LL_Accumulation WITH FRAME MAIN-FRAME.

      RUN lib\GetFull.p ("_RI-CESSION-STATUS", CESSION.CessStatus, "0", no, OUTPUT LC_Status).
      ASSIGN CESSION-RECID = RECID(CESSION)
             CB_SARBasis                = ENTRY(INTEGER(CESSION.SAR_Base),CB_SARBasis:LIST-ITEMS)
             CB_SARBasis:SCREEN-VALUE   = ENTRY(INTEGER(CESSION.SAR_Base),CB_SARBasis:LIST-ITEMS)
             LD_S1Pct = ROUND(CESSION.SnSAR[1] * 100 / CESSION.Sum_at_Risk,2)
             LD_S2Pct = ROUND(CESSION.SnSAR[2] * 100 / CESSION.Sum_at_Risk,2)
             LD_S3Pct = ROUND(CESSION.SnSAR[3] * 100 / CESSION.Sum_at_Risk,2)
             LD_SXPct = ROUND((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3]) 
                                               * 100 / CESSION.Sum_at_Risk,2)
             LD_F1Pct = ROUND(CESSION.FoSAR[1] * 100 / CESSION.Sum_at_Risk,2)
             LD_F2Pct = ROUND(CESSION.FoSAR[2] * 100 / CESSION.Sum_at_Risk,2)
             LD_F3Pct = ROUND(CESSION.FoSAR[3] * 100 / CESSION.Sum_at_Risk,2)
             LD_FXPct = ROUND((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) 
                                               * 100 / CESSION.Sum_at_Risk,2).
      IF CESSION.Risk_No = 0 THEN
         ASSIGN LC_RiskNo = "*** MISSING Risk Category ***".
      ELSE DO:
         FIND COBRISK WHERE COBRISK.Class_Code = CESSION.Class_Code
                        AND COBRISK.Risk_No = CESSION.Risk_No NO-LOCK NO-ERROR.
         IF NOT AVAILABLE COBRISK THEN
            ASSIGN LC_RiskNo = "*** INVALID Risk Category ***".
         ELSE
            LC_RiskNo = COBRISK.Risk_Name.
      END.
      IF CESSION.Risk_ID = "0" THEN
         ASSIGN LC_RiskID = "".
      ELSE DO:
         FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code
                         AND RIPTHRSK.Path_Seq   = CESSION.Path_Seq
                         AND RIPTHRSK.Risk_ID    = CESSION.Risk_ID NO-LOCK NO-ERROR.
         IF NOT AVAILABLE RIPTHRSK THEN
            ASSIGN LC_RiskID = "*** INVALID R/I Path Category ***".
         ELSE
            LC_RiskID = RIPTHRSK.Descr.
      END.
      RUN GetFacStatus(CESSION.PIN).
      ASSIGN                                       /* 0 = OK, 1 = Inform, 4 = Accepted */
             LL_F1OK = (CESSION.FoSAR[1] > 0) AND (INDEX("014",CESSION.FoStatus[1]) > 0)
             LL_F2OK = (CESSION.FoSAR[2] > 0) AND (INDEX("014",CESSION.FoStatus[2]) > 0)
             LL_F3OK = (CESSION.FoSAR[3] > 0) AND (INDEX("014",CESSION.FoStatus[3]) > 0).
      RUN SetButtons.
      
      DISPLAY {&LIST-1} 
              /* LL_Manual */
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN B_Delete:SENSITIVE  = no
             B_Edit:SENSITIVE    = no
             B_Reports:SENSITIVE = no
             Bn_Facob1:SENSITIVE = no
             Bn_Facob2:SENSITIVE = no
             Bn_Facob3:SENSITIVE = no
             Bn_Reject:SENSITIVE = no
             Bn_Facultative:SENSITIVE = no
             LL_Work         = (P_Action <> "VIEW")
             B_Add:SENSITIVE = LL_Work AND GL_Develop.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FacPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FacPct MAIN-WIN
ON LEAVE OF LD_FacPct IN FRAME MAIN-FRAME /* Facultative */
DO:
   DEF VAR LD_NewFacPct  AS DEC   NO-UNDO.
   DEF VAR LD_NewFacSAR  AS DEC   NO-UNDO.
   
   ASSIGN LD_NewFacPct = DECIMAL({&SELF-NAME}:SCREEN-VALUE)
          LD_NewFacSAR = ROUND(LD_Sum_at_Risk * LD_NewFacPct / 100, 0).
           
   IF LD_NewFacSAR < LD_FacPlaced THEN DO:    
      LL_Work = no.
      MESSAGE "You have already Placed " + TRIM(STRING(LD_FacPlaced,">>>,>>>,>>>,>>9")) SKIP(1)
              "Would you like to Reconsider Facultative Cessions?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm Action"
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN DO:
         DISPLAY LD_FacPct
            WITH FRAME MAIN-FRAME.
         RETURN NO-APPLY.
      END.
      FOR EACH FACESS WHERE FACESS.Pol_SerNo = CESSION.Pol_SerNo
                        AND FACESS.CSign     = 0:
          ASSIGN FACESS.FCStatus = "0"           /* Suggested */
                 FACESS.RejectAction = "0".      /* Do Nothing */
      END.  
      ASSIGN LD_FacPlaced = 0
             LD_FacRemaining = LD_NewFacSAR.
      DISPLAY LD_FacPlaced
              LD_FacRemaining
         WITH FRAME MAIN-FRAME.
   END.

   ASSIGN  LD_FacSAR = LD_NewFacSAR
           LD_FacPct = LD_NewFacPct.
   DISPLAY LD_FacSAR
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FacSAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FacSAR MAIN-WIN
ON LEAVE OF LD_FacSAR IN FRAME MAIN-FRAME
DO:
   DEF VAR LD_NewFacPct  AS DEC   NO-UNDO.
   DEF VAR LD_NewFacSAR  AS DEC   NO-UNDO.
   
   ASSIGN LD_NewFacSAR = DECIMAL({&SELF-NAME}:SCREEN-VALUE)
          LD_NewFacPct = ROUND(LD_NewFacSAR * 100 / LD_Sum_at_Risk, 2).

   IF LD_NewFacSAR < LD_FacPlaced THEN DO:    
      LL_Work = no.
      MESSAGE "You have already Placed " + TRIM(STRING(LD_FacPlaced,">>>,>>>,>>>,>>9")) SKIP(1)
              "Would you like to Reconsider Facultative Cessions?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm Action"
       UPDATE LL_WORK.
      IF NOT LL_WORK THEN DO:
         DISPLAY LD_FacSAR
            WITH FRAME MAIN-FRAME.
         RETURN NO-APPLY.
      END.
      FOR EACH FACESS WHERE FACESS.Pol_SerNo = CESSION.Pol_SerNo
                        AND FACESS.CSign     = 0:
          ASSIGN FACESS.FCStatus = "0"           /* Suggested */
                 FACESS.RejectAction = "0".      /* Do Nothing */
      END.  
      ASSIGN LD_FacPlaced = 0
             LD_FacRemaining = LD_NewFacSAR.
      DISPLAY LD_FacPlaced
              LD_FacRemaining
         WITH FRAME MAIN-FRAME.
   END.

   ASSIGN  LD_FacSAR = LD_NewFacSAR
           LD_FacPct = LD_NewFacPct.
   DISPLAY LD_FacPct
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO Btn_Save.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_NetPremium
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_NetPremium MAIN-WIN
ON LEAVE OF LD_NetPremium IN FRAME MAIN-FRAME /* Premium */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      MESSAGE "Net Premium is Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_SumInsured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SumInsured MAIN-WIN
ON LEAVE OF LD_SumInsured IN FRAME MAIN-FRAME /* Sum Insured */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      MESSAGE "Sum Insured is Mandatory!".
      RETURN NO-APPLY.
   END.
   IF CB_SARBasis = "Sum Insured" THEN DO:
      ASSIGN LD_Sum_at_Risk = {&SELF-NAME}.
      DISPLAY LD_Sum_at_Risk
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Sum_at_Risk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Sum_at_Risk MAIN-WIN
ON LEAVE OF LD_Sum_at_Risk IN FRAME MAIN-FRAME /* Sum at Risk */
DO:
   IF DECIMAL({&SELF-NAME}:SCREEN-VALUE) = 0      OR
      DECIMAL({&SELF-NAME}:SCREEN-VALUE) >   
              DECIMAL(LD_SumInsured:SCREEN-VALUE) OR
      DECIMAL({&SELF-NAME}:SCREEN-VALUE) <   
              DECIMAL(LD_FacSAR:SCREEN-VALUE) THEN DO:
      MESSAGE "Invalid Sum at Risk!".
      RETURN NO-APPLY.
   END.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Risk_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Risk_No MAIN-WIN
ON HELP OF LI_Risk_No IN FRAME MAIN-FRAME /* Risk Catg */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_RiskNo
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\COBRisk.w(False, CESSION.Class_Code, POLCOM.Und_Yr, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Risk_No MAIN-WIN
ON LEAVE OF LI_Risk_No IN FRAME MAIN-FRAME /* Risk Catg */
DO:
   ASSIGN {&SELF-NAME}.
   RUN GetRiskData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

   IF LL_PathExcludeRisk THEN DO:
      ASSIGN LD_FacPct:SENSITIVE = no
             LD_FacSAR:SENSITIVE = no
             LI_RI_Ret:SENSITIVE = no
             LI_RI_Ret = 0
             LD_FacPct = 100
             LD_FacSAR = LD_Sum_at_Risk.
   END.
   ELSE DO:
      ASSIGN LD_FacPct:SENSITIVE = yes
             LD_FacSAR:SENSITIVE = yes
             LI_RI_Ret:SENSITIVE = yes.
   END.
   DISPLAY LI_UW_Ret LI_RI_Ret LD_FacPct LD_FacSAR
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_RI_Ret
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RI_Ret MAIN-WIN
ON LEAVE OF LI_RI_Ret IN FRAME MAIN-FRAME /* Retain */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} > 100 THEN DO:
      MESSAGE "Invalid % of Q/Share Limit!".
      RETURN NO-APPLY.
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


&Scoped-define SELF-NAME LL_Manual
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Manual MAIN-WIN
ON VALUE-CHANGED OF LL_Manual IN FRAME MAIN-FRAME /* Manual */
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


&Scoped-define SELF-NAME LL_ResetFacultative
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ResetFacultative MAIN-WIN
ON VALUE-CHANGED OF LL_ResetFacultative IN FRAME MAIN-FRAME /* Reset Facultative */
DO:
   ASSIGN {&SELF-NAME}.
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
FIND PRODRI WHERE PRODRI.Product = POLCOM.Product
              AND PRODRI.OrderNo = 1 NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODRI THEN RETURN "ERROR".
ASSIGN LC_Product       = PRODUCT.Prod_Desc
       LC_MainClass     = PRODRI.Class_Code
       LI_PIN           = PERSONS.PIN
       LC_PINName       = {incl\FullName.i}
       LI_Insured       = POLCOM.InsPIN
       LC_InsuredName   = ""
       LL_FirstTime     = yes
       LI_Work          = (POLCOM.Policy_Seq MODULO 100)
       LL_Renewal       = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       LL_Proposal      = (POLCOM.Rec_Type = "0")
       LL_Amendment     = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
       LL_UseOldPct     = no
       PL_Done          = no
       LC_Work          = (IF LL_Proposal 
                              THEN (IF LL_Amendment 
                                       THEN "Policy Amendment" 
                                       ELSE (IF LL_Renewal 
                                                THEN "Policy Renewal"
                                                ELSE "New Business Proposal"))
                              ELSE (IF POLCOM.Rec_Type = "1"
                                       THEN "Most Recent Policy"
                                       ELSE "Policy History"))
       LC_PolRef = " - Proposal# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  + 
                   " Policy# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                   "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                   " s/n " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).

IF PRODUCT.Category = "M" AND 
   PRODUCT.Open_Cover THEN DO:
   ASSIGN LL_Amendment  = no
          LL_Renewal    = no
          POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
   IF POLCOM.Policy_Seq = 0 THEN
      ASSIGN LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "")
             LL_Certificate = no.
   ELSE DO:
      ASSIGN LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9"))
             LL_Certificate = yes
             LD_OCFac = 0.
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type   = "1"
                      AND B-POLCOM.Product    = POLCOM.Product
                      AND B-POLCOM.Policy_No  = POLCOM.Policy_No
                      AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq NO-LOCK NO-ERROR.
      IF AVAILABLE B-POLCOM THEN DO:
         ASSIGN LL_Amendment = yes
                LD_OCFac = B-POLCOM.Fac_Share
                LD_OCFac:TOOLTIP = "Original Certificate Fac. Share".
      END.
      ELSE DO:
         FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = POLCOM.Proposal NO-LOCK NO-ERROR.
         IF NOT AVAILABLE B-POLCOM THEN DO:
            MESSAGE "O/Cover Policy Record was Not Found!" SKIP(1)
                    "Facultative Cessions will be Redistributed." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
         END.
         ELSE DO:
            ASSIGN LD_OCFac = B-POLCOM.Fac_Share
                   LD_OCFac:TOOLTIP = "O/Cover Policy Original Fac. Share".
         END.
      END.
   END.
END.
ASSIGN MAIN-WIN:TITLE = LC_Work + " - Manual Reinsurance Cessions".

IF LI_Insured = LI_PIN THEN
   LC_InsuredName = LC_PINName.
ELSE DO:
   IF LI_Insured > 0 THEN
      RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
END.

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
       LC_CurShort = ENTRY(2,LC_Work)
       LI_CurDec   = INTEGER(ENTRY(3,LC_Work))
       LI_UW_Eval  = POLCOM.UW_Eval
       P_Action    = (IF LI_UWLevel = 0 THEN "View" ELSE PX_Action)
       LD_OldFacPct = 0.


/*
IF P_Action <> "View" THEN DO:
 IF LL_Amendment THEN DO:
    RUN CopyPrevFac.        /* COPY PREVIOUS Facultative Cessions */
 END.
 ELSE DO:
    IF LL_Certificate THEN DO:
       RUN CopyOCFac.       /* COPY O/Cover Facultative Cessions */
    END.
 END.
END.
*/

RUN ManualCession.

IF RETURN-VALUE <> "" THEN DO:
IF GL_DEVELOP THEN MESSAGE RETURN-VALUE POLCOM.POL_SERNO.
   IF PRODUCT.Group_Pol THEN 
      MESSAGE "No R/I Cession Found for Group Policy!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   ELSE
      MESSAGE "Error:" RETURN-VALUE "Occured while Creating Manual R/I Cession(s)!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyOCFac MAIN-WIN 
PROCEDURE CopyOCFac :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_OldFacPct = LD_OCFac.
   IF CAN-FIND (FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Proposal NO-LOCK) AND
      NOT 
      CAN-FIND (FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK) THEN DO:
      FIND FIRST B-CESSION WHERE B-CESSION.Product   = POLCOM.Product
                             AND B-CESSION.Policy_No = POLCOM.Policy_No
                             AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-CESSION THEN RETURN "ERROR".
      LL_UseOldPct = yes.
      FOR EACH B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Proposal NO-LOCK:
          IF B-FACESS.FCStatus < "5" OR
             B-FACESS.CSign > 0 THEN NEXT.
          CREATE FACESS.
          BUFFER-COPY B-FACESS
                   TO   FACESS
               ASSIGN   FACESS.Pol_SerNo    = POLCOM.Pol_SerNo
                        FACESS.CSerNo       = POLCOM.Policy_Seq * 100
                        FACESS.CSign        = 0
                        FACESS.FCStatus     = "0"    /* Suggested */
                        FACESS.StatusDate   = TODAY 
                        FACESS.ContactDate  = TODAY
                        FACESS.CededPrem    = 0
                        FACESS.ClassList    = ""
                        FACESS.SARList      = ""
                        FACESS.PremList     = ""
                        FACESS.RejectAction = "0"
                        FACESS.C_Inception  = B-CESSION.C_Inception
                        FACESS.C_Expiry     = B-CESSION.C_Expiry.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyPrevFac MAIN-WIN 
PROCEDURE CopyPrevFac :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                         AND B-POLCOM.Product   = POLCOM.Product
                         AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN RETURN "ERROR".
   ASSIGN LD_OldFacPct = B-POLCOM.Fac_Share.
   IF CAN-FIND (FIRST FACESS WHERE FACESS.Pol_SerNo = B-POLCOM.Pol_SerNo NO-LOCK) AND
      NOT 
      CAN-FIND (FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK) THEN DO:
      FIND FIRST B-CESSION WHERE B-CESSION.Product   = POLCOM.Product
                             AND B-CESSION.Policy_No = POLCOM.Policy_No
                             AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-CESSION THEN RETURN "ERROR".
      LL_UseOldPct = yes.
      IF product.alproduct THEN LL_UseOldPct = no.
      FOR EACH B-FACESS WHERE B-FACESS.Pol_SerNo = B-POLCOM.Pol_SerNo NO-LOCK:
          IF B-FACESS.FCStatus < "5" OR
             B-FACESS.CSign > 0 THEN NEXT.
          CREATE FACESS.
          BUFFER-COPY B-FACESS
                   TO   FACESS
               ASSIGN   FACESS.Pol_SerNo    = POLCOM.Pol_SerNo
                        FACESS.CSerNo       = B-CESSION.CSerNo
                        FACESS.CSign        = 0
                        FACESS.FCStatus     = "0"    /* Suggested */
                        FACESS.StatusDate   = TODAY 
                        FACESS.FaxRefer     = ""
                        FACESS.ConfirmRef   = ""
                        FACESS.ContactDate  = ?
                        FACESS.ContactName  = ""
                        FACESS.CededPrem    = 0
                        FACESS.ClassList    = ""
                        FACESS.SARList      = ""
                        FACESS.PremList     = ""
                        FACESS.RejectAction = "0"
                        FACESS.C_Inception  = B-CESSION.C_Inception
                        FACESS.C_Expiry     = B-CESSION.C_Expiry.
      END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DistPINAccum MAIN-WIN 
PROCEDURE DistPINAccum :
/* -----------------------------------------------------------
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

DO WITH FRAME MAIN-FRAME:
   IF LL_UseOldPct THEN
      ASSIGN CESSION.FacSAR = CESSION.Sum_at_Risk * LD_OldFacPct / 100.
   ASSIGN LC_FoStatus = CESSION.FoStatus[1] + CESSION.FoStatus[2] + CESSION.FoStatus[3]
          LC_Program  = "lib\RIDistr.p"
          LC_Program  = GetProgram(LC_Program, GL_Develop)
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
          LD_TotFac   = CESSION.FacSAR      + LD_AccFac
          LC_RiskID   = "".
          
   RUN VALUE(LC_Program) (TODAY, POLCOM.Pol_SerNo,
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
   
   ASSIGN CESSION.AccumList = LC_AccumList
          LD_TotalSAR      = CESSION.Sum_at_Risk
          CESSION.UW_Eval  = POLCOM.UW_Eval
          CESSION.FacSAR   = DECIMAL(ENTRY(1,LC_DistList)) - LD_AccFac
          LD_FacSAR        = CESSION.FacSAR
          LD_TotalSAR      = LD_TotalSAR - CESSION.FacSAR
          CESSION.QsSAR    = MAX(DECIMAL(ENTRY(2,LC_DistList)) - LD_AccQS, 0)
          LD_TotalSAR      = LD_TotalSAR - CESSION.QSSAR
          CESSION.SnSAR    = 0
          CESSION.FoSAR    = 0.
   IF LD_TotalSAR > 0 THEN DO:
      ASSIGN CESSION.SnSAR[1] = MIN(DECIMAL(ENTRY(3,LC_DistList)) - LD_AccS1, LD_TotalSAR)
             LD_TotalSAR      = LD_TotalSAR - CESSION.SnSAR[1].
      IF LD_TotalSAR > 0 THEN DO:
         ASSIGN CESSION.SnSAR[2] = MIN(DECIMAL(ENTRY(4,LC_DistList)) - LD_AccS2, LD_TotalSAR)
                LD_TotalSAR      = LD_TotalSAR - CESSION.SnSAR[2].
         IF LD_TotalSAR > 0 THEN DO:
            ASSIGN CESSION.SnSAR[3] = MIN(DECIMAL(ENTRY(5,LC_DistList)) - LD_AccS3, LD_TotalSAR)
                   LD_TotalSAR      = LD_TotalSAR - CESSION.SnSAR[3].
            IF LD_TotalSAR > 0 THEN DO:
               ASSIGN CESSION.FoSAR[1]    = MIN(DECIMAL(ENTRY(6,LC_DistList)) - LD_AccF1, LD_TotalSAR)
                      LD_TotalSAR         = LD_TotalSAR - CESSION.FoSAR[1]
                      CESSION.FoStatus[1] = SUBSTR(LC_FoStatus,1,1).
               IF LD_TotalSAR > 0 THEN DO:
                  ASSIGN CESSION.FoSAR[2]    = MIN(DECIMAL(ENTRY(7,LC_DistList)) - LD_AccF2, LD_TotalSAR)
                         LD_TotalSAR         = LD_TotalSAR - CESSION.FoSAR[2]
                         CESSION.FoStatus[2] = SUBSTR(LC_FoStatus,2,1).
                  IF LD_TotalSAR > 0 THEN DO:
                     ASSIGN CESSION.FoSAR[3]    = MIN(DECIMAL(ENTRY(8,LC_DistList)) - LD_AccF3, LD_TotalSAR)
                            LD_TotalSAR         = LD_TotalSAR - CESSION.FoSAR[3]
                            CESSION.FoStatus[3] = SUBSTR(LC_FoStatus,3,1).
                  END.
               END.
            END.
         END.
      END.
   END.
   ASSIGN CESSION.FacPct   = ROUND(CESSION.FacSAR   * 100 / CESSION.Sum_at_Risk,2)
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
                                    * 100 / CESSION.Sum_at_Risk,2).

   /* LD_FacRemaining = LD_FacSAR - LD_FacPlaced. */
   LD_FacRemaining = CESSION.FacPct - LD_FacPlaced.
   IF LD_FacRemaining = 0 THEN DO:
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
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DistributePath MAIN-WIN 
PROCEDURE DistributePath :
/* -----------------------------------------------------------
   Purpose: Distribute R/I Path Risk
-------------------------------------------------------------*/
DEF VAR LC_FoStatus    AS CHAR NO-UNDO.
DEF VAR LC_RiskID      AS CHAR NO-UNDO.
DEF VAR LC_DistList    AS CHAR NO-UNDO.
DEF VAR LC_RetValue    AS CHAR NO-UNDO.

IF POLCOM.Src_of_Bus = "0" THEN DO:
   LC_SrcOfBus = "0".
END.
ELSE DO:
   LC_SrcOfBus = "1".
   IF NUM-ENTRIES(POLCOM.AB_Ref,"|") > 1 THEN DO:
      IF ENTRY(2,POLCOM.AB_Ref,"|") = "CoIns" THEN
         LC_SrcOfBus = "0".
   END.   
END.

IF LL_AccumPIN THEN DO:
   RUN DistPINAccum.
   RETURN "".   
END.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_FoStatus = CESSION.FoStatus[1] + CESSION.FoStatus[2] + CESSION.FoStatus[3]
          LC_Program  = "lib\RIDistr.p"
          LC_Program  = GetProgram(LC_Program, GL_Develop)
          LC_RiskID   = "".
   IF LL_UseOldPct THEN
      ASSIGN CESSION.FacSAR = CESSION.Sum_at_Risk * LD_OldFacPct / 100.
   RUN VALUE(LC_Program) (TODAY, POLCOM.Pol_SerNo,
                          CESSION.Class_Code,
                          CESSION.Path_Seq,
                          CESSION.Sum_at_Risk,
                          CESSION.Cur_Code,
                          CESSION.Risk_No,
                          LC_SrcOfBus,
                          CESSION.RI_Ret,
                          CESSION.FacSAR,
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
      
   ASSIGN CESSION.AccumList = ""
          CESSION.UW_Eval  = POLCOM.UW_Eval
          CESSION.FacSAR   = DECIMAL(ENTRY(1,LC_DistList))
          LD_FacSAR        = CESSION.FacSAR
          CESSION.QsSAR    = DECIMAL(ENTRY(2,LC_DistList))

          CESSION.SnSAR[1] = DECIMAL(ENTRY(3,LC_DistList))
          CESSION.SnSAR[2] = DECIMAL(ENTRY(4,LC_DistList))
          CESSION.SnSAR[3] = DECIMAL(ENTRY(5,LC_DistList))

          CESSION.FoSAR[1]    = DECIMAL(ENTRY(6,LC_DistList))
          CESSION.FoStatus[1] = SUBSTR(LC_FoStatus,1,1)
          CESSION.FoSAR[2]    = DECIMAL(ENTRY(7,LC_DistList))
          CESSION.FoStatus[2] = SUBSTR(LC_FoStatus,2,1)
          CESSION.FoSAR[3]    = DECIMAL(ENTRY(8,LC_DistList))
          CESSION.FoStatus[3] = SUBSTR(LC_FoStatus,3,1)
          
          CESSION.FacPct   = ROUND(CESSION.FacSAR   * 100 / CESSION.Sum_at_Risk,2)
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
                                    * 100 / CESSION.Sum_at_Risk,2).

   /* LD_FacRemaining = LD_FacSAR - LD_FacPlaced. */
   LD_FacRemaining = CESSION.FacPct - LD_FacPlaced.
   IF LD_FacRemaining = 0 THEN DO:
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
  DISPLAY LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName LC_CurCode 
          LL_Amendment LL_Renewal LL_ResetFacultative CB_Evaluation LC_CurShort 
          LD_NetPremium LD_SumInsured LD_FacPct LD_FacSAR LL_FacultOK LD_S1Pct 
          LI_Risk_No LC_RiskNo LD_SXPct LD_S2Pct LI_RI_Ret LI_UW_Ret CB_SARBasis 
          LD_Sum_at_Risk LC_Status LD_S3Pct LD_F1Pct LL_F1OK LD_FXPct LD_F2Pct 
          LL_F2OK LD_FacPlaced LD_F3Pct LL_F3OK LD_FacRemaining 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE CESSION THEN 
    DISPLAY CESSION.QsPct CESSION.QsSAR CESSION.SnSAR[1] CESSION.SnSAR[2] 
          CESSION.SnSAR[3] CESSION.FoSAR[1] CESSION.FoSAR[2] CESSION.FoSAR[3] 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product 
          POLCOM.Proposal POLCOM.Inception POLCOM.Src_of_Bus POLCOM.Expiry 
          POLCOM.Endors_No POLCOM.EndInception POLCOM.OldSystem 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type POLCOM.Src_of_Bus LL_Amendment LL_Renewal 
         LL_ResetFacultative B_Add B_Edit B_Delete B_Reports B_Help B_Done 
         CB_Evaluation Bn_Reject CESSION-BRW Btn_Save B_Cancel POLCOM.OldSystem 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFacStatus MAIN-WIN 
PROCEDURE GetFacStatus :
/* -----------------------------------------------------------
   Purpose: Get Facultative Cessions Status
-------------------------------------------------------------*/
DEFINE INPUT PARAMETER PI_PIN AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
  ASSIGN LD_FacPlaced = 0.
  /* IF CESSION.FacSAR > 0 THEN DO: */
     FOR EACH FACESS WHERE FACESS.Pol_SerNo  = CESSION.Pol_SerNo
                       AND FACESS.CSign      = 0
                           /* Confirmed, Issued Not Printed, Slip Printed */
                       AND INDEX("359",FACESS.FCStatus) > 0 
                       AND FACESS.INSPIN = PI_PIN 
                        NO-LOCK:
         ASSIGN LD_FacPlaced = LD_FacPlaced + FACESS.CededPct.
     END.
  /* END. */
  ASSIGN LD_FacRemaining = CESSION.FacPct - LD_FacPlaced
         LD_FacRemaining:BGCOLOR = (IF LD_FacRemaining < 0 THEN 12 ELSE 1)
         LL_FacultOK     = (CESSION.FacSAR > 0 ) AND (LD_FacRemaining = 0).  
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getmaxsar MAIN-WIN 
PROCEDURE getmaxsar :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEFINE INPUT  PARAMETER Psma       AS INT  NO-UNDO.
DEFINE INPUT  PARAMETER Pclass     AS CHAR NO-UNDO.
DEFINE INPUT-OUTPUT PARAMETER Psar AS DEC  NO-UNDO.
DEFINE INPUT-OUTPUT PARAMETER Psi  AS DEC  NO-UNDO.
DEFINE INPUT-OUTPUT PARAMETER Prem AS DEC  NO-UNDO.

DEFINE VAR Ld_sar AS DEC NO-UNDO.
DEFINE VAR Ld_si  AS DEC NO-UNDO.

DEFINE BUFFER b-polatm FOR polatm.

ASSIGN Ld_sar = 0
       Ld_si = 0
       Prem = 0.
FOR EACH B-POLATM WHERE B-POLATM.POL_SERNO = POLCOM.POL_SERNO
                  AND B-POLATM.SMA_NO    = Psma NO-LOCK:
    IF B-POLATM.Class_Code = Pclass THEN DO:
       ASSIGN Prem = Prem + B-POLATM.AnnRIPrem.
       IF B-POLATM.SAR_Amt > LD_SAR THEN ASSIGN Ld_sar = B-POLATM.SAR_Amt
                                              Ld_si  = B-POLATM.SI_Amt.
    END.
END.

IF Ld_sar > 0 THEN ASSIGN Psar = Ld_sar
                          Psi  = Ld_si.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetRiskData MAIN-WIN 
PROCEDURE GetRiskData :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_PathExcludeRisk = no.
   FIND COBRISK WHERE COBRISK.Class_Code = CESSION.Class_Code
                  AND COBRISK.Risk_No    = LI_Risk_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE COBRISK THEN DO:
      ASSIGN LC_RiskNo:SCREEN-VALUE = "*** Invalid Risk Category ***".
      MESSAGE "Invalid Risk Category".
      RETURN "ERROR".
   END.
   ASSIGN LC_RiskNo:SCREEN-VALUE = COBRISK.Risk_Name.
   FIND RICOBRSK WHERE RICOBRSK.Class_Code = CESSION.Class_Code
                   AND RICOBRSK.Path_Seq   = CESSION.Path_Seq
                   AND RICOBRSK.Risk_No    = LI_Risk_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RICOBRSK THEN DO:
      ASSIGN LL_PathExcludeRisk = yes
             LC_RiskNo:SCREEN-VALUE = COBRISK.Risk_Name + " (TTY Excluded)".
      MESSAGE "Risk Category is Excluded From Treaty!".
   END.
   ELSE DO:
      ASSIGN LC_Risk_ID = RICOBRSK.Risk_ID.
      FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code
                      AND RIPTHRSK.Path_Seq   = CESSION.Path_Seq
                      AND RIPTHRSK.Risk_ID    = LC_Risk_ID NO-LOCK NO-ERROR.
      IF NOT AVAILABLE RIPTHRSK THEN DO:
         ASSIGN LL_PathExcludeRisk = yes
                LI_RI_Ret = 0.
         MESSAGE "Could not find Treaty data for Risk ID [" + CESSION.Risk_ID + "]" SKIP
                 "Please, Check with Treaty Mng't Unit".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ManualCession MAIN-WIN 
PROCEDURE ManualCession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_RiskNo       AS INT  NO-UNDO.
DEF VAR LC_RiskID       AS CHAR NO-UNDO.
DEF VAR LD_Date         AS DATE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF PRODUCT.ALPRODUCT THEN DO:
       RUN ManualCessionALP.
       RETURN RETURN-VALUE.
    END.
    FIND PRODRI  WHERE PRODRI.Product  = POLCOM.Product 
                   AND PRODRI.OrderNo  = 1 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODRI THEN RETURN "NO-PRODRI".
    ASSIGN LI_UW_Eval = 5.
    IF PRODUCT.Group_Pol THEN DO:
       ASSIGN LD_Date = (IF YEAR(POLCOM.Inception) >= YEAR(TODAY) THEN POLCOM.Inception ELSE TODAY)
              LD_Date = POLCOM.Inception
              P_Action = (IF LL_3UWMember THEN "Edit" ELSE "View").
    END.
    ELSE DO:
        ASSIGN LD_Date = POLCOM.Issued.
    END.
    FIND FIRST RIPATH WHERE RIPATH.Class_Code = PRODRI.Class_Code 
                        AND RIPATH.Path_Date  <= LD_Date NO-LOCK NO-ERROR.
    IF NOT AVAILABLE RIPATH THEN DO:
       FIND LAST RIPATH WHERE RIPATH.Class_Code = PRODRI.Class_Code NO-LOCK NO-ERROR.
       IF NOT AVAILABLE RIPATH THEN RETURN "NO-RIPATH".
    END.
    FIND FIRST POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                        AND POLATM.SMA_No    = 1 NO-ERROR.
    IF NOT AVAILABLE POLATM THEN RETURN "NO-COVER".
    ASSIGN LD_NetPremium:SENSITIVE = NOT PRODUCT.Group_Pol.

    FIND CESSION WHERE CESSION.Product    = POLCOM.Product
                   AND CESSION.Policy_No  = POLCOM.Policy_No
                   AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                   AND CESSION.Rec_Sign   = "0"
                   AND CESSION.Class_Code = PRODRI.Class_Code
                   AND CESSION.Path_Seq   = RIPATH.Path_Seq
                   AND CESSION.CSerNo     = (POLCOM.Policy_Seq * 100)
                   NO-LOCK NO-ERROR.
    IF AVAILABLE CESSION THEN DO:
       IF PRODUCT.Group_Pol AND NOT GL_Develop THEN RETURN "".
       FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                          AND CESSION.Policy_No  = POLCOM.Policy_No
                          AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                          AND CESSION.Rec_Sign   = "0"
                          AND CESSION.Class_Code = PRODRI.Class_Code
                          AND CESSION.Path_Seq   < RIPATH.Path_Seq
                          AND CESSION.CSerNo     = (POLCOM.Policy_Seq * 100):
           DELETE CESSION.
       END.
       RETURN "".
    END.
    IF PRODUCT.Group_Pol AND NOT GL_Develop THEN RETURN "".
    FIND FIRST RICOBRSK WHERE RICOBRSK.Class_Code = RIPATH.Class_Code
                          AND RICOBRSK.Path_Seq   = RIPATH.Path_Seq NO-LOCK NO-ERROR.
    IF AVAILABLE RICOBRSK THEN 
       ASSIGN LI_RiskNo = RICOBRSK.Risk_No
              LC_RiskID = RICOBRSK.Risk_ID.
    ELSE
       ASSIGN LI_RiskNo = 0
              LC_RiskID = "".
          
    CREATE CESSION.
    ASSIGN CESSION.Product     = POLCOM.Product
           CESSION.Policy_No   = POLCOM.Policy_No
           CESSION.Pol_SerNo   = POLCOM.Pol_SerNo
           CESSION.Class_Code  = PRODRI.Class_Code
           CESSION.Path_Seq    = RIPATH.Path_Seq
           CESSION.CSerNo      = POLCOM.Policy_Seq * 100
           CESSION.Rec_Sign    = "0"         /* Premium  */
           CESSION.Rec_Type    = "1"         /* Issued */
           CESSION.Cur_Code    = POLCOM.Cur_Code
           CESSION.C_Inception = POLCOM.Inception
           CESSION.C_Expiry    = POLCOM.Next_Premium
           CESSION.NetPremium  = (IF PRODUCT.Group_Pol THEN 0 ELSE POLCOM.Net_Premium)
           CESSION.SAR_Base    = "1"
           CESSION.Sum_at_Risk = POLATM.SI_Amt
           CESSION.Sum_Insured = POLATM.SI_Amt
           CESSION.CessStatus  = "9"    /* Proceed */
           CESSION.Risk_No     = LI_RiskNo
           CESSION.UW_Eval     = 5
           CESSION.UW_Ret      = 100
           CESSION.RI_Ret      = 100
           CESSION.Created_on  = POLCOM.Issued
           CESSION.ACPolShare  = 100.
           IF POLCOM.Pay_Frq <> "S" AND
              PRODUCT.Long_Term THEN DO:
              LD_Date = CESSION.C_Expiry.
              RUN lib\SubMth.p (INPUT-OUTPUT LD_Date, 12).
              CESSION.C_Inception = MAXIMUM(POLCOM.Inception, LD_Date).
           END.
       /* MESSAGE "Cession Inception:" CESSION.C_Inception
               "   Cession Expiry:" CESSION.C_Expiry.  */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ManualCessionALP MAIN-WIN 
PROCEDURE ManualCessionALP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_pin      AS CHAR NO-UNDO.
DEF VAR LC_Class    AS CHAR NO-UNDO.
DEF VAR li_pin      AS INT  NO-UNDO.
DEF VAR LI_PathSeq  AS INT  NO-UNDO.
DEF VAR LD_TSROC    AS DEC  NO-UNDO.
DEF VAR LD_TSIOC    AS DEC  NO-UNDO.
DEF VAR ld_premium  AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_PIN = ",".
    FOR EACH ALPINS WHERE ALPINS.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
        IF ALPINS.PIN = POLCOM.INSPIN  
           THEN ASSIGN ENTRY(1,LC_PIN) = STRING(ALPINS.PIN).
           ELSE ASSIGN ENTRY(2,LC_PIN) = STRING(ALPINS.PIN).
    END.
    IF LC_PIN = "," OR ENTRY(2,LC_PIN) = "" THEN ASSIGN LC_PIN = STRING(POLCOM.INSPIN).
    FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
        ASSIGN LD_TSROC = 0
               LD_TSIOC = 0
               ld_premium = 0.
        RUN getmaxsar(POLATM.SMA_NO,POLATM.Class_Code,INPUT-OUTPUT LD_TSROC,INPUT-OUTPUT LD_TSIOC,INPUT-OUTPUT ld_premium).
        IF LD_TSROC <= 0 THEN NEXT.
        ASSIGN LC_Class = POLATM.Class_Code
               li_pin   = (IF POLATM.SMA_NO = 1 THEN INT(ENTRY(1,LC_PIN)) ELSE INT(ENTRY(2,LC_PIN)))
               LI_PathSeq = POLATM.Path_Seq.
        FIND CESSION WHERE CESSION.Product    = POLCOM.Product
                       AND CESSION.Policy_No  = POLCOM.Policy_No
                       AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                       AND CESSION.CSerNo     = (POLCOM.Policy_Seq * 100)
                       AND CESSION.Rec_Sign   = "0"
                       AND CESSION.Class_Code = LC_Class
                       AND CESSION.Path_Seq   = LI_PathSeq
                       AND CESSION.PIN        = li_pin EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE CESSION THEN DO:
           IF LOCKED CESSION THEN NEXT.
           CREATE CESSION.
           ASSIGN CESSION.Product     = POLCOM.Product
                  CESSION.Policy_No   = POLCOM.Policy_No
                  CESSION.Pol_SerNo   = POLCOM.Pol_SerNo
                  CESSION.Class_Code  = LC_Class
                  CESSION.Path_Seq    = LI_PathSeq
                  CESSION.CSerNo      = POLCOM.Policy_Seq * 100
                  CESSION.Rec_Sign    = "0"         /* Premium  */
                  CESSION.Rec_Type    = "1"         
                  CESSION.PIN         = li_pin
                  CESSION.Cur_Code    = POLCOM.Cur_Code
                  CESSION.C_Inception = POLATM.Cov_Inception 
                  CESSION.C_Expiry    = POLATM.Cov_Expiry
                  CESSION.NetPremium  = LD_Premium
                  CESSION.SAR_Base    = "3"
                  CESSION.Sum_at_Risk = LD_TSROC
                  CESSION.Sum_Insured = LD_TSIOC
                  CESSION.CessStatus  = "9"
                  CESSION.FoStatus    = "0"
                  CESSION.Risk_No     = INTEGER(ENTRY(1,POLATM.RiskData)) 
                  CESSION.UW_Eval     = 5
                  CESSION.UW_Ret      = 100
                  CESSION.RI_Ret      = 100
                  CESSION.Created_on  = POLCOM.Issued
                  CESSION.ACPolShare  = 100.
             FIND RICOBRSK WHERE RICOBRSK.Class_Code = CESSION.Class_Code
                             AND RICOBRSK.Path_Seq   = CESSION.Path_Seq
                             AND RICOBRSK.Risk_No    = CESSION.Risk_No NO-LOCK NO-ERROR.
             IF AVAILABLE RICOBRSK THEN
                ASSIGN CESSION.Risk_ID = RICOBRSK.Risk_ID.
          END.

   END.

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
                           AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                           AND CESSION.CSerNo = (POLCOM.Policy_Seq * 100)
                           AND CESSION.Rec_Sign = "0" NO-LOCK.
   IF AVAILABLE CESSION THEN DO:
      GET FIRST CESSION-BRW.
      REPOSITION CESSION-BRW TO RECID RECID(CESSION) NO-ERROR.
   END.
   APPLY "ENTRY" TO CESSION-BRW.
   APPLY "VALUE-CHANGED" TO CESSION-BRW.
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
DEF VAR LL_OK    AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN   LL_OK = AVAILABLE CESSION AND 
                    (CESSION.CSerNo = 0 OR GC_CoDir = "SNA" OR GC_CoDir = "Nisr") 
            LL_Work = (P_Action <> "VIEW") OR
                       (LL_OK AND PRODUCT.Group_Pol AND
                                  CESSION.Sum_at_Risk = 0)
             B_Add:SENSITIVE     = no /* (LL_Work AND ((LI_UWLevel = 3) OR POLCOM.OldSystem)) */
             B_Edit:SENSITIVE    = LL_Work AND LL_OK OR (GC_UserID = "Nabil")
             B_Delete:SENSITIVE  = GL_Develop AND (GC_UserID = "Nabil")
             B_Reports:SENSITIVE = CAN-FIND(FIRST REPORTS WHERE REPORTS.Rep_Table = "CESSION")
                                                /* 8 = Rejected */
             Bn_Reject:SENSITIVE = LL_WORK AND (CESSION.CessStatus <> "8") AND 
                                   NOT POLCOM.OldSystem AND
                                   NOT PRODUCT.Group_Pol
             /* LL_Work = (P_Action <> "VIEW") AND (LD_FacPlaced = 0) */
             CB_Evaluation:SENSITIVE = LL_WORK AND (CESSION.CessStatus <> "8")
             LL_ResetFacultative:SENSITIVE = LL_WORK AND (CESSION.CessStatus <> "8")
             Bn_Facultative:SENSITIVE = (CESSION.FacSAR > 0) AND LL_Work
             CB_Evaluation = CB_Evaluation:ENTRY(LI_UW_Eval).
   DISABLE Bn_Facob1 Bn_Facob2 Bn_Facob3 WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO CESSION-BRW.
   APPLY "VALUE-CHANGED" TO CESSION-BRW.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SuggestFacultative MAIN-WIN 
PROCEDURE SuggestFacultative :
/* -----------------------------------------------------------
   Purpose: Suggest Facultative Cessions
-------------------------------------------------------------*/
DEF VAR LD_RemainingPct   AS DEC  NO-UNDO.
DEF VAR LD_RemainingSAR   AS DEC  NO-UNDO.
DEF VAR LD_CededPct       AS DEC  NO-UNDO.
DEF VAR LD_CededSAR       AS DEC  NO-UNDO.
DEF VAR LD_CededPrem      AS DEC  NO-UNDO.
DEF VAR LC_ClassList      AS CHAR NO-UNDO.
DEF VAR LC_SARList        AS CHAR NO-UNDO.
DEF VAR LC_PremList       AS CHAR NO-UNDO.
DEF VAR LD_Expiry         AS DATE NO-UNDO.
DEF VAR LD_Inception      AS DATE NO-UNDO.
DEF VAR LI_CSerNo         AS INT  NO-UNDO.

ASSIGN LD_RemainingPct = LD_MaxFacPct
       LD_RemainingSAR = LD_MainFac.

FACULT-SUGGESTION:
FOR EACH INSURCO WHERE INSURCO.Cede NO-LOCK,
    EACH FACULT  WHERE FACULT.PIN = INSURCO.PIN
                   AND FACULT.Class_Code = LC_MainClass NO-LOCK
    ON ERROR UNDO FACULT-SUGGESTION, RETURN "ERROR":
    /* Just in Case the Policy Holder happens to be a Risk Carrier, either
       in case of a Retro-Cession or even Direct Bisuness, we must disregard
       him from Facultative Placement */
    IF POLCOM.PIN = INSURCO.PIN THEN NEXT.
    IF FACULT.Max_SAR > 0 AND
       FACULT.Max_SAR < LD_RemainingPct THEN
       ASSIGN LD_CededPct = FACULT.Max_SAR
              LD_CededSAR = ROUND(LD_MainSAR * LD_CededPct / 100,0).
    ELSE
       ASSIGN LD_CededPct = LD_RemainingPct
              LD_CededSAR = LD_RemainingSAR.
    
    IF FACULT.Max_Cession > 0 AND
       FACULT.Max_Cession < LD_CededSAR THEN
       ASSIGN LD_CededSAR = FACULT.Max_Cession
              LD_CededPct = ROUND(LD_CededSAR * 100 / LD_MainSAR,0).
    /* Compute Ceded Premium */
    ASSIGN LD_CededPrem = 0
           LC_ClassList = ""
           LC_SARList   = ""
           LC_PremList  = "".
    FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                       AND CESSION.Policy_No = POLCOM.Policy_No
                       AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
        ASSIGN LD_CededPrem = LD_CededPrem + ROUND(CESSION.NetPremium * LD_CededPct / 100, LI_CurDec)
               LC_ClassList = LC_ClassList + "," + CESSION.Class_Code
               LC_SARList   = LC_SARList   + "," + 
                              TRIM(STRING(ROUND(CESSION.Sum_at_Risk * LD_CededPct / 100, 0), ">>>>>>>>>>>9"))
               LC_PremList  = LC_PremList  + "," +
                              TRIM(STRING(ROUND(CESSION.NetPremium * LD_CededPct / 100, LI_CurDec) , ">>>>>>>>>>>9.99<"))
               LD_Inception = CESSION.C_Inception
               LD_Expiry    = CESSION.C_Expiry
               LI_CSerNo    = CESSION.CSerNo.
    END.
    IF LD_CededPrem < FACULT.Min_Premium THEN NEXT.
    ASSIGN LC_ClassList = SUBSTR(LC_ClassList,2)
           LC_SARList   = SUBSTR(LC_SARList,2)
           LC_PremList  = SUBSTR(LC_PremList,2).
    /*
    MESSAGE INSURCO.PIN SKIP
            LD_CededPct SKIP
            LD_CededPrem SKIP
            LC_ClassList SKIP
            LC_SARList   SKIP
            LC_PremList  SKIP. */

    CREATE FACESS.
    ASSIGN FACESS.Pol_SerNo    = POLCOM.Pol_SerNo
           FACESS.CSerNo       = LI_CSerNo
           FACESS.CSign        = 0
           FACESS.PIN          = FACULT.PIN
           FACESS.CededPrem    = LD_CededPrem
           FACESS.CededPct     = LD_CededPct
           FACESS.ClassList    = LC_ClassList
           FACESS.SARList      = LC_SARList
           FACESS.PremList     = LC_PremList
           FACESS.ComRate      = FACULT.ComRate
           FACESS.FCStatus     = "0"        /* Suggested */
           FACESS.RejectAction = "0"
           FACESS.StatusDate   = TODAY
           FACESS.C_Inception  = LD_Inception
           FACESS.C_Expiry     = LD_Expiry.

    ASSIGN LD_RemainingSAR = LD_RemainingSAR - LD_CededSAR
           LD_RemainingPct = LD_RemainingPct - LD_CededPct.
    IF LD_RemainingSAR = 0 THEN LEAVE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

