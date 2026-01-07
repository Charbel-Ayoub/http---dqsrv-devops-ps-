&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\ManFaCss.w
 Description: Policy R/I Manual Facultative Cessions
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           ManFaCss
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE MAIN-BROWSE      FACESS-BRW
&SCOPED-DEFINE CHILD-TABLE      FACESS
&SCOPED-DEFINE B-CANCEL         yes
/* &SCOPED-DEFINE CAPS-LIST        */
&SCOPED-DEFINE RETURN-LIST      LC_CessionDetails
/* &SCOPED-DEFINE PRE-RUN          */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
 DEF INPUT PARAMETER  PX_Action   AS CHAR          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEF VAR PX_Action     AS CHAR INIT "View" NO-UNDO.
 FIND POLCOM WHERE POLCOM.Product = "MAR"
               AND POLCOM.Rec_Type = "1"
               AND POLCOM.Policy_No = 402099
               /* POLCOM.Pol_SerNo = 28321 */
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

 DEF VAR LL_CanEdit    AS LOG  INIT no  NO-UNDO.
 DEF VAR LL_1UWMember  AS LOG  INIT no  NO-UNDO.
 DEF VAR LL_2UWMember  AS LOG  INIT no  NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 3   NO-UNDO.

DEF VAR P_Action      AS CHAR  NO-UNDO.
DEF VAR LL_Proposal   AS LOG   NO-UNDO.
DEF VAR FACESS-RECID  AS RECID NO-UNDO.
DEF VAR LC_MainClass  AS CHAR  NO-UNDO.
DEF VAR LC_ClassList  AS CHAR  NO-UNDO.
DEF VAR LC_SARList    AS CHAR  NO-UNDO.
DEF VAR LC_PremList   AS CHAR  NO-UNDO.
DEF VAR i             AS INT   NO-UNDO.
DEF VAR LD_MaxCession AS DEC   NO-UNDO.
DEF VAR LD_MaxSAR     AS DEC   NO-UNDO.
DEF VAR LD_MinPrem    AS DEC   NO-UNDO.
DEF VAR LC_FacDetails AS CHAR  NO-UNDO.
DEF VAR LL_Warnings   AS LOG   NO-UNDO.
DEF VAR LD_PolCurRate AS DEC   NO-UNDO.
DEF VAR LD_USDCurRate AS DEC   NO-UNDO.
DEF VAR LD_CYConvRate AS DEC   NO-UNDO.
DEF VAR LD_CYDate           AS DATE  NO-UNDO.
DEF VAR LC_PolRef           AS CHAR  NO-UNDO.
DEF VAR LC_FacLog           AS CHAR  NO-UNDO.
DEF VAR LC_FacOvrride       AS CHAR  NO-UNDO.
DEF VAR LD_MaxSelfCession   AS DEC   NO-UNDO.

DEF VAR LL_FacOverride      AS LOG   NO-UNDO.

DEF VAR LL_EditPrem         AS LOG   NO-UNDO.
DEF VAR LD_MaxPrmDev        AS DEC   NO-UNDO.
DEF VAR LD_OrgCededPrem     AS DEC   NO-UNDO.
DEF VAR LD_CededPremDif     AS DEC   NO-UNDO.
DEF VAR LD_CededPremDev     AS DEC   NO-UNDO.
DEF VAR LC_Notes            AS CHAR  NO-UNDO.
DEF VAR LC_CoversList       AS CHAR  NO-UNDO.
DEF VAR LC_Action           AS CHAR  NO-UNDO.
DEF VAR LI_CurDec           AS INT   NO-UNDO.


DEF VAR LL_Excess     AS LOG   NO-UNDO.
DEF VAR LL_DiffCovers AS LOG   NO-UNDO.
DEF VAR LC_DefCovers  AS CHAR  NO-UNDO.
DEF VAR LC_ProdCovers AS CHAR  NO-UNDO.   /* All Product Covers */
DEF VAR LC_SMAList    AS CHAR  NO-UNDO.
DEF VAR LC_CVRList    AS CHAR  NO-UNDO.
DEF VAR LC_SUMList    AS CHAR  NO-UNDO.
DEF VAR MAIN-REC      AS RECID NO-UNDO.
DEF VAR LC_CvrCode    AS CHAR  NO-UNDO.
DEF VAR LD_CvrSI      AS DEC   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME CESSIONS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CESSION PRODRI FACESS PERSONS

/* Definitions for BROWSE CESSIONS-BRW                                  */
&Scoped-define FIELDS-IN-QUERY-CESSIONS-BRW PRODRI.OrderNo ~
CESSION.Class_Code CESSION.Sum_at_Risk CESSION.FacSAR 
&Scoped-define ENABLED-FIELDS-IN-QUERY-CESSIONS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-CESSIONS-BRW
&Scoped-define OPEN-QUERY-CESSIONS-BRW OPEN QUERY CESSIONS-BRW FOR EACH CESSION ~
      WHERE CESSION.Product = POLCOM.Product ~
 AND CESSION.Policy_No = POLCOM.Policy_No ~
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK, ~
      EACH PRODRI OF CESSION NO-LOCK ~
    BY PRODRI.OrderNo.
&Scoped-define TABLES-IN-QUERY-CESSIONS-BRW CESSION PRODRI
&Scoped-define FIRST-TABLE-IN-QUERY-CESSIONS-BRW CESSION


/* Definitions for BROWSE FACESS-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-FACESS-BRW FACESS.PIN PERSONS.FirstName ~
FACESS.CededPct 
&Scoped-define ENABLED-FIELDS-IN-QUERY-FACESS-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-FACESS-BRW
&Scoped-define OPEN-QUERY-FACESS-BRW OPEN QUERY FACESS-BRW FOR EACH FACESS ~
      WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo ~
 NO-LOCK, ~
      EACH PERSONS OF FACESS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FACESS-BRW FACESS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-FACESS-BRW FACESS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-CESSIONS-BRW}~
    ~{&OPEN-QUERY-FACESS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.OldSystem 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LL_Amendment LL_Renewal LL_Standard B_Add ~
B_Edit B_Delete B_Reports B_Help B_Done Bn_Contacted Bn_Confirm Bn_Reject ~
FACESS-BRW CESSIONS-BRW LL_Notes LL_ShowDetails LL_DifCededPrem Btn_Save ~
B_Cancel LL_AckReceived 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal POLCOM.Inception ~
POLCOM.Src_of_Bus POLCOM.Expiry POLCOM.OldSystem POLCOM.Fac_Share ~
FACESS.OrgCededPrem FACESS.C_Inception FACESS.C_Expiry FACESS.StatusDate 
&Scoped-Define DISPLAYED-OBJECTS LI_PIN LC_PINName LC_Product LI_Insured ~
LC_InsuredName LC_CurCode LL_Amendment LL_Renewal LL_Standard LC_FacHeader ~
LD_TotCededPct LD_RemainingPct LI_RIPIN LC_RIName LL_Notes LL_ShowDetails ~
LD_CededPct LD_ContactDate LD_CededPrem LL_DifCededPrem LD_ContactName ~
LD_ComRate LD_ComAmt LC_FaxRefer LD_ConfirmRef LC_Status LC_CaseStatus ~
LC_USD LD_SumAtRisk LD_ConfDate LL_AckReceived 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_TotCededPct LD_RemainingPct LI_RIPIN LC_RIName ~
LD_CededPct LD_ContactDate LD_CededPrem LL_DifCededPrem LD_ContactName ~
LD_ComRate LD_ComAmt LD_ConfirmRef LC_Status LD_ConfDate LL_AckReceived 
&Scoped-define List-4 FACESS.C_Inception FACESS.C_Expiry 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Confirm  NO-FOCUS
     LABEL "Con&firmed":L 
     SIZE 12.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Contacted  NO-FOCUS
     LABEL "&Contacted":L 
     SIZE 12 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Covers 
     LABEL "Reinsured Covers" 
     SIZE 20.4 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Notes 
     LABEL "Notes..." 
     SIZE 10.6 BY 1.14 TOOLTIP "Cession Notes"
     FONT 4.

DEFINE BUTTON Bn_Received 
     LABEL "Confirmation Received" 
     SIZE 24.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Reject  NO-FOCUS
     LABEL "&Declined":L 
     SIZE 11 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_Save 
     LABEL "Save":L 
     SIZE 11.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U NO-FOCUS
     LABEL "Cede a New Company":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Cancel 
     LABEL "Cancel":L 
     SIZE 11.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete Cession":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit Cession":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U NO-FOCUS
     LABEL "Print":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE LC_CessionDetails AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 64.2 BY 6.62 TOOLTIP "Cession Details"
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_CaseStatus AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 44.4 BY 1.14 TOOLTIP "Case Status"
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 38.8 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FacHeader AS CHARACTER FORMAT "X(256)":U INITIAL "Facultative" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.6 BY 1.19
     BGCOLOR 7 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_FaxRefer AS CHARACTER FORMAT "X(20)" 
     LABEL "Our Fax" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 42 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 55.4 BY 1.05 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60 BY 1.05 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 60 BY 1.05 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 63 BY 1.05 TOOLTIP "Reinsurer Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN 
     SIZE 25.8 BY 1.05 TOOLTIP "Selected Cession Status"
     BGCOLOR 15 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_USD AS CHARACTER FORMAT "X(4)":U INITIAL "USD" 
     LABEL "SAR/" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_CededPct AS DECIMAL FORMAT ">>9.99 %" INITIAL 0 
     LABEL "Ceded" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_CededPrem AS DECIMAL FORMAT "->,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Ceded Premium" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.8 BY 1.05 TOOLTIP "Ceded Premium"
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_ComAmt AS DECIMAL FORMAT "->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Com.Amt." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.8 BY 1.05 TOOLTIP "Commission on Ceded Premium"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT ">9.99 %" INITIAL 0 
     LABEL "Com" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_ConfDate AS DATE FORMAT "99/99/9999" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     FGCOLOR 4 .

DEFINE VARIABLE LD_ConfirmRef AS CHARACTER FORMAT "X(20)" 
     LABEL "Reference" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 42 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_ContactDate AS DATE FORMAT "99/99/9999" 
     LABEL "Contact Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_ContactName AS CHARACTER FORMAT "X(20)" 
     LABEL "Contact Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 42 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LD_RemainingPct AS DECIMAL FORMAT "->>9.99%" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1.05 TOOLTIP "Facultative Cessions Balance"
     BGCOLOR 7 FGCOLOR 15 .

DEFINE VARIABLE LD_SumAtRisk AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 21 BY 1.05 TOOLTIP "Aum @ Risk"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LD_TotCededPct AS DECIMAL FORMAT ">>9.99%" INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10.4 BY 1.05 TOOLTIP "Already Ceded"
     BGCOLOR 7 FGCOLOR 14 .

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

DEFINE VARIABLE LI_RIPIN AS INTEGER FORMAT ">>>>>>9" INITIAL 0 
     LABEL "Reinsurer" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE RECTANGLE EDIT-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 27.8 BY 1.71.

DEFINE RECTANGLE RECT-60
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.8 BY 1.76.

DEFINE VARIABLE LL_AckReceived AS LOGICAL INITIAL no 
     LABEL "Received on:" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.8 BY .91 TOOLTIP "Confirmation Status"
     FGCOLOR 0 .

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 20 BY .81
     FGCOLOR 3 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_DifCededPrem AS LOGICAL INITIAL no 
     LABEL "Different" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .95 NO-UNDO.

DEFINE VARIABLE LL_Different AS LOGICAL INITIAL no 
     LABEL "Diffrerent" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.2 BY .81 TOOLTIP "Different Reinsured Covers?"
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Notes AS LOGICAL INITIAL no 
     LABEL "Notes" 
     VIEW-AS TOGGLE-BOX
     SIZE 10 BY 1.05 TOOLTIP "has Notes?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .81
     FGCOLOR 3 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_ShowDetails AS LOGICAL INITIAL no 
     LABEL "Cession Details":L 
     VIEW-AS TOGGLE-BOX
     SIZE 18.4 BY 1.05 TOOLTIP "Activate to Show Cession Details"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Standard AS LOGICAL INITIAL no 
     LABEL "Standard" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .62
     FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY CESSIONS-BRW FOR 
      CESSION, 
      PRODRI SCROLLING.

DEFINE QUERY FACESS-BRW FOR 
      FACESS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE CESSIONS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CESSIONS-BRW MAIN-WIN _STRUCTURED
  QUERY CESSIONS-BRW NO-LOCK DISPLAY
      PRODRI.OrderNo COLUMN-LABEL "No" COLUMN-FGCOLOR 4
      CESSION.Class_Code
      CESSION.Sum_at_Risk
      CESSION.FacSAR COLUMN-LABEL "Facultative"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 46.4 BY 4.43
         BGCOLOR 15 FGCOLOR 9 FONT 8.

DEFINE BROWSE FACESS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FACESS-BRW MAIN-WIN _STRUCTURED
  QUERY FACESS-BRW NO-LOCK DISPLAY
      FACESS.PIN COLUMN-LABEL "R/I PIN" COLUMN-FGCOLOR 4
      PERSONS.FirstName COLUMN-LABEL "Reinsurer Name" FORMAT "X(50)"
            COLUMN-FONT 4
      FACESS.CededPct
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 73.6 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 20.8 NO-LABEL
     POLCOM.Rec_Type AT ROW 1.14 COL 81.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U
          SIZE 13 BY 2.38 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     POLCOM.Policy_No AT ROW 1.14 COL 101.8 COLON-ALIGNED AUTO-RETURN  FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 115.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 2.24 COL 9.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8.8 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 2.24 COL 20.8 NO-LABEL
     POLCOM.Proposal AT ROW 2.24 COL 108.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 3.33 COL 10 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 3.33 COL 25.4 NO-LABEL
     POLCOM.Inception AT ROW 3.33 COL 108.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Policy Inception date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Src_of_Bus AT ROW 3.52 COL 81.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 16.6 BY 1.67 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 23
     LC_CurCode AT ROW 4.43 COL 10 COLON-ALIGNED
     POLCOM.Expiry AT ROW 4.43 COL 108.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05 TOOLTIP "Policy Exipry date"
          BGCOLOR 7 FGCOLOR 14 
     LL_Amendment AT ROW 4.48 COL 52.2 HELP
          "Amendment?"
     POLCOM.OldSystem AT ROW 5.24 COL 82.2
          VIEW-AS TOGGLE-BOX
          SIZE 19.2 BY .86
          FGCOLOR 3 FONT 23
     LL_Renewal AT ROW 5.29 COL 52.2 HELP
          "Renewal?"
     LL_Standard AT ROW 5.95 COL 1.8 HELP
          "User-Defined Facultative Cession"
     B_Add AT ROW 6.38 COL 52.8 HELP
          "Add a Facultative Cession"
     B_Edit AT ROW 6.38 COL 58.4 HELP
          "Modify Cession Information"
     B_Delete AT ROW 6.38 COL 64 HELP
          "Delete Facultative Cession"
     B_Reports AT ROW 6.38 COL 107.2 HELP
          "Generate Reports"
     B_Help AT ROW 6.38 COL 112.6 HELP
          "Get Help on R/I Cessions"
     B_Done AT ROW 6.38 COL 118.2 HELP
          "Done"
     Bn_Contacted AT ROW 6.48 COL 70.2 HELP
          "Press if you have Contacted Reinsurer"
     Bn_Confirm AT ROW 6.48 COL 82.8 HELP
          "Press if Reinsurer Comfirmed Accepting the Business"
     Bn_Reject AT ROW 6.48 COL 95.6 HELP
          "Press if Reinsurer Declined the Business"
     LC_FacHeader AT ROW 6.62 COL 1.8 NO-LABEL
     POLCOM.Fac_Share AT ROW 6.81 COL 17 COLON-ALIGNED NO-LABEL FORMAT ">>9.99%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.4 BY 1.05 TOOLTIP "Total Facultative % to Cede"
          BGCOLOR 7 FGCOLOR 14 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LD_TotCededPct AT ROW 6.81 COL 27.6 COLON-ALIGNED NO-LABEL AUTO-RETURN 
     LD_RemainingPct AT ROW 6.81 COL 38.6 COLON-ALIGNED NO-LABEL AUTO-RETURN 
     FACESS-BRW AT ROW 8.05 COL 1.8 HELP
          "Policy Reinsurance Cessions"
     CESSIONS-BRW AT ROW 8.05 COL 76.4 HELP
          "Facultative needs / Class of Business"
     Bn_Covers AT ROW 12.76 COL 90.4 HELP
          "Select Reinsured Covers"
     Bn_Notes AT ROW 12.76 COL 112.6 HELP
          "Edit Cession Notes"
     LL_Different AT ROW 12.91 COL 76.4
     LI_RIPIN AT ROW 14.33 COL 11.8 COLON-ALIGNED HELP
          "Reinsurer Personal Identification No." AUTO-RETURN 
     LC_RIName AT ROW 14.33 COL 25.6 COLON-ALIGNED NO-LABEL
     LL_Notes AT ROW 14.33 COL 91.4
     LL_ShowDetails AT ROW 14.33 COL 104.8 HELP
          "Check to see Cession Details per Class of Business"
     LD_CededPct AT ROW 15.43 COL 11.8 COLON-ALIGNED HELP
          "Ceded % of Sum at Risk" AUTO-RETURN 
     FACESS.OrgCededPrem AT ROW 15.43 COL 35.6 COLON-ALIGNED
          LABEL "Premium"
          VIEW-AS FILL-IN NATIVE 
          SIZE 20.8 BY 1.05 TOOLTIP "Computed Ceded Premium"
          BGCOLOR 7 FGCOLOR 14 
     LC_CessionDetails AT ROW 15.43 COL 59 HELP
          "Cession Details" NO-LABEL
     LD_ContactDate AT ROW 15.67 COL 74.8 COLON-ALIGNED HELP
          "Contact date"
     LD_CededPrem AT ROW 16.52 COL 35.6 COLON-ALIGNED HELP
          "Ceded Net Premium" DEBLANK  AUTO-RETURN 
     LL_DifCededPrem AT ROW 16.62 COL 4.4
     LD_ContactName AT ROW 16.91 COL 74.8 COLON-ALIGNED HELP
          "Reinsurer Contact Person"
     LD_ComRate AT ROW 17.86 COL 11.6 COLON-ALIGNED HELP
          "Commission Rate" AUTO-RETURN 
     LD_ComAmt AT ROW 17.86 COL 35.4 COLON-ALIGNED
     LC_FaxRefer AT ROW 18.14 COL 74.8 COLON-ALIGNED
     FACESS.C_Inception AT ROW 19.24 COL 11.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     FACESS.C_Expiry AT ROW 19.24 COL 35.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LD_ConfirmRef AT ROW 19.38 COL 74.8 COLON-ALIGNED HELP
          "Confirmation Reference"
     LC_Status AT ROW 20.33 COL 5.4
     FACESS.StatusDate AT ROW 20.33 COL 42.2 COLON-ALIGNED
          LABEL "at"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05 TOOLTIP "Cession Status date"
          BGCOLOR 15 FGCOLOR 1 
     LC_CaseStatus AT ROW 21.57 COL 13.8 NO-LABEL
     Btn_Save AT ROW 22.62 COL 60.6 HELP
          "Save Record"
     B_Cancel AT ROW 22.62 COL 73.6 HELP
          "Cancel Modifications"
     Bn_Received AT ROW 22.86 COL 1.4 HELP
          "Receive Confirmation"
     LC_USD AT ROW 22.86 COL 91.4 COLON-ALIGNED
     LD_SumAtRisk AT ROW 22.86 COL 100 COLON-ALIGNED NO-LABEL
     LD_ConfDate AT ROW 22.91 COL 42.2 COLON-ALIGNED HELP
          "Acknowledgement Received on" NO-LABEL
     LL_AckReceived AT ROW 23 COL 26.2 HELP
          "Acknowledgement Received?"
     "To Cede" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 6.1 COL 18.4
     "Ceded" VIEW-AS TEXT
          SIZE 8.2 BY .62 AT ROW 6.1 COL 29.6
     "Balance" VIEW-AS TEXT
          SIZE 9.6 BY .62 AT ROW 6.1 COL 40.6
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-60 AT ROW 6.19 COL 52
     "Cession" VIEW-AS TEXT
          SIZE 9.6 BY .71 AT ROW 21.1 COL 2.4
     "Status:" VIEW-AS TEXT
          SIZE 7.8 BY .71 AT ROW 21.76 COL 5.4
     EDIT-RECT AT ROW 22.33 COL 59
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124.6 BY 23.33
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
         COLUMN             = 10.4
         ROW                = 2.19
         HEIGHT             = 23.33
         WIDTH              = 124.6
         MAX-HEIGHT         = 24.76
         MAX-WIDTH          = 124.6
         VIRTUAL-HEIGHT     = 24.76
         VIRTUAL-WIDTH      = 124.6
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB FACESS-BRW LD_RemainingPct MAIN-FRAME */
/* BROWSE-TAB CESSIONS-BRW FACESS-BRW MAIN-FRAME */
/* SETTINGS FOR BUTTON Bn_Covers IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Covers:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Notes IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Notes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Received IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLFACLT-MAIN".

/* SETTINGS FOR FILL-IN FACESS.C_Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN FACESS.C_Inception IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR RECTANGLE EDIT-RECT IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CaseStatus IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR EDITOR LC_CessionDetails IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CessionDetails:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_CessionDetails:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FacHeader IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_FaxRefer IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_RIName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LC_RIName:MANUAL-HIGHLIGHT IN FRAME MAIN-FRAME = TRUE.

/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_USD IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CededPct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CededPrem IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ComAmt IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ConfDate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ConfirmRef IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ContactDate IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ContactName IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_RemainingPct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_SumAtRisk IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotCededPct IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_RIPIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_AckReceived IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_DifCededPrem IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Different IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Different:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN FACESS.OrgCededPrem IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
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
/* SETTINGS FOR RECTANGLE RECT-60 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.StatusDate IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CESSIONS-BRW
/* Query rebuild information for BROWSE CESSIONS-BRW
     _TblList          = "ims.CESSION,ims.PRODRI OF ims.CESSION"
     _Options          = "NO-LOCK"
     _OrdList          = "sna.PRODRI.OrderNo|yes"
     _Where[1]         = "CESSION.Product = POLCOM.Product
 AND CESSION.Policy_No = POLCOM.Policy_No
 AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo"
     _FldNameList[1]   > ims.PRODRI.OrderNo
"PRODRI.OrderNo" "No" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   = ims.CESSION.Class_Code
     _FldNameList[3]   = ims.CESSION.Sum_at_Risk
     _FldNameList[4]   > ims.CESSION.FacSAR
"CESSION.FacSAR" "Facultative" ? "decimal" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE CESSIONS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FACESS-BRW
/* Query rebuild information for BROWSE FACESS-BRW
     _TblList          = "ims.FACESS,ims.PERSONS OF ims.FACESS"
     _Options          = "NO-LOCK"
     _Where[1]         = "FACESS.Pol_SerNo = POLCOM.Pol_SerNo
"
     _FldNameList[1]   > ims.FACESS.PIN
"FACESS.PIN" "R/I PIN" ? "integer" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "Reinsurer Name" "X(50)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[3]   = ims.FACESS.CededPct
     _Query            is OPENED
*/  /* BROWSE FACESS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_Confirm
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Confirm MAIN-WIN
ON CHOOSE OF Bn_Confirm IN FRAME MAIN-FRAME /* Confirmed */
DO:
   P_Action = "Confirm".
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE FACESS THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "Please, Try again Later.".
      RETURN NO-APPLY.
   END.

   DISABLE FACESS-BRW CESSIONS-BRW Bn_Reject Bn_Confirm Bn_Contacted
           B_Done B_Edit B_Help B_Reports
           LL_ShowDetails
      WITH FRAME MAIN-FRAME.

   ASSIGN EDIT-RECT:VISIBLE = yes
          LC_CaseStatus:VISIBLE = no
          LC_CessionDetails:VISIBLE = no.

   DISPLAY LD_ContactDate
           LD_ContactName
      WITH FRAME MAIN-FRAME.

   ENABLE LD_ConfirmRef
          B_Cancel   Btn_Save 
     WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LD_ConfirmRef.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Contacted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Contacted MAIN-WIN
ON CHOOSE OF Bn_Contacted IN FRAME MAIN-FRAME /* Contacted */
DO:
   P_Action = "Contact".
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE FACESS THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "Please, Try again Later.".
      RETURN NO-APPLY.
   END.
   IF FACESS.ContactName = "" THEN
      ASSIGN LD_ContactDate = POLCOM.Issued.

   DISABLE FACESS-BRW CESSIONS-BRW Bn_Reject Bn_Confirm Bn_Contacted
           B_Done B_Edit B_Help B_Reports
           LL_ShowDetails
      WITH FRAME MAIN-FRAME.

   ASSIGN EDIT-RECT:VISIBLE = yes
          LC_CaseStatus:VISIBLE = no
          LC_CessionDetails:VISIBLE = no.

   DISPLAY LD_ContactDate
           LD_ContactName LC_FaxRefer
      WITH FRAME MAIN-FRAME.

   ENABLE LD_ContactDate LD_ContactName
          B_Cancel   Btn_Save 
     WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LD_ContactDate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Covers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Covers MAIN-WIN
ON CHOOSE OF Bn_Covers IN FRAME MAIN-FRAME /* Reinsured Covers */
DO:
   LC_Work = LC_CoversList.
   RUN help\FacCover.w (no, LI_RIPIN, POLCOM.Pol_SerNo , 
                        LL_DiffCovers, LC_DefCovers,
                        INPUT-OUTPUT LC_Work).
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   IF PX_Action <> "View" THEN DO:
      /* MESSAGE LC_Work. */
      IF NUM-ENTRIES(LC_Work,"|") <> 3 THEN RETURN NO-APPLY.
      IF LC_Work = "" THEN DO:
         MESSAGE "No Cover, No Reinsurance!" SKIP(1)
                 "ALL Covers will be Selected." SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
         LC_CoversList = "*|*|*".
      END.
      ELSE DO:
         LC_CoversList = LC_Work.
      END.
      FIND FACESS WHERE RECID(FACESS) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE FACESS THEN DO:
         FACESS.CoversList = (IF LC_CoversList = "*|*|*" THEN "*" ELSE LC_CoversList).
         FIND FACESS WHERE RECID(FACESS) = MAIN-REC NO-LOCK NO-ERROR.
         APPLY "ENTRY" TO FACESS-BRW.
      END.
      ELSE DO:
         MESSAGE "Facultative Cession is Locked by Another User" SKIP
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Notes MAIN-WIN
ON CHOOSE OF Bn_Notes IN FRAME MAIN-FRAME /* Notes... */
DO:
   ASSIGN LC_Notes = FACESS.CessNotes.
   RUN util\InpEdit.w ("Facultative Cession Notes",
                       "Enter Notes about this particular Cession",
                       INPUT-OUTPUT LC_Notes,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN 
      LC_Notes = FACESS.CessNotes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Received
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Received MAIN-WIN
ON CHOOSE OF Bn_Received IN FRAME MAIN-FRAME /* Confirmation Received */
DO:
   RUN ConfReceived.
   IF RETURN-VALUE = "" THEN 
      APPLY "VALUE-CHANGED" TO FACESS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Reject
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Reject MAIN-WIN
ON CHOOSE OF Bn_Reject IN FRAME MAIN-FRAME /* Declined */
DO:
   LL_Work = no.
   MESSAGE "Reinsurer Declined the Business?" SKIP
     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm Action"
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE FACESS THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "Please, Try again Later.".
      RETURN NO-APPLY.
   END.   
   ASSIGN FACESS.FCStatus   = "4"            /* Rejected */
          FACESS.StatusDate = TODAY
          FACESS.ConfirmRef = "Declined " + TRIM(STRING(FACESS.CededPct,">>9.99%"))
          FACESS.CededPct   = 0
          FACESS.CededPrem  = 0
          LD_TotCededPct    = LD_TotCededPct - LD_CededPct
          LD_RemainingPct   = POLCOM.Fac_Share - LD_TotCededPct.
          LC_FacLog = "FAC/CESS. DECLINED by PIN" + Trim(String(FACESS.PIN,">>>>>>9")) +
                      " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) +
                      LC_PolRef.
   RUN SYSLOG IN DQ-LIB1 (LC_FacLog).
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID NO-LOCK NO-ERROR.
   ASSIGN LL_Work = FACESS-BRW:REFRESH().
   RUN ComputeRemaining.
   APPLY "VALUE-CHANGED" TO FACESS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-WIN
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:  
   CASE P_Action:
        WHEN  "Contact" THEN DO:
              ASSIGN FACESS.ContactDate = LD_ContactDate
                     FACESS.ContactName = LD_ContactName
                     FACESS.FCStatus    = "2"            /* Waiting */
                     FACESS.StatusDate  = POLCOM.Issued
                     LC_FacLog = "FAC/CESS. CONTACTED PIN" + Trim(String(FACESS.PIN,">>>>>>9")) +
                                 " Name: " + LD_ContactName + 
                                 " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) + 
                                 " o/Com: "  + TRIM(STRING(FACESS.ComRate,  ">>9.99%")).
         END.
        WHEN  "Confirm" THEN DO:
              ASSIGN FACESS.ConfirmRef  = LD_ConfirmRef
                     FACESS.FCStatus    = "3"            /* Confirmed */
                     FACESS.StatusDate  = POLCOM.Issued
                     LC_FacLog = "FAC/CESS.CONFIRMED w/PIN" + Trim(String(FACESS.PIN,">>>>>>9")) +
                                 " Name: " + LD_ContactName + " w/Ref: " + LD_ConfirmRef +
                                 " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) + 
                                 " o/Com: "  + TRIM(STRING(FACESS.ComRate,  ">>9.99%")).
         END.
        WHEN  "Add" OR WHEN "Edit" THEN DO:   
              FIND FIRST B-CESSION WHERE B-CESSION.Product   = POLCOM.Product
                                     AND B-CESSION.Policy_No = POLCOM.Policy_No
                                     AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
              IF NOT AVAILABLE B-CESSION THEN DO:
                 MESSAGE "Could Not Find R/I Cession(s)!".
                 APPLY "ENTRY" TO LI_RIPIN.
                 RETURN NO-APPLY.
              END.
              IF LI_RIPIN = 0 THEN DO:
                 MESSAGE "Reinsurer PIN is Mandatory".
                 APPLY "ENTRY" TO LI_RIPIN.
                 RETURN NO-APPLY.
              END.
              IF LD_CededPct > POLCOM.Fac_Share OR
                 LD_CededPct = 0 OR
                 (LD_CededPrem = 0 AND NOT PRODUCT.Group_Pol) THEN DO:
                 MESSAGE "Invalid Cession % /Premium" SKIP(1)
                    VIEW-AS ALERT-BOX ERROR.
                 APPLY "ENTRY" TO LD_CededPct.
                 RETURN NO-APPLY.
              END.
              
              IF P_Action = "Add" THEN DO:
                 CREATE FACESS.
                 ASSIGN FACESS.Pol_SerNo    = POLCOM.Pol_SerNo
                        FACESS.CSign        = 0
                        FACESS.Class_Code   = LC_MainClass.
              END.
              ASSIGN FACESS.PIN         = LI_RIPIN
                     FACESS.C_Inception = B-CESSION.C_Inception
                     FACESS.C_Expiry    = B-CESSION.C_Expiry
                     FACESS.CededPct    = LD_CededPct
                     FACESS.CededPrem   = LD_CededPrem
                     FACESS.OrgCededPrem = LD_CededPrem
                     FACESS.ComRate     = LD_ComRate
                     FACESS.ClassList   = LC_ClassList
                     FACESS.PremList    = LC_PremList
                     FACESS.SARList     = LC_SARList
                     FACESS.FCStatus    = (IF FACESS.ContactName = ""
                                              THEN "0"   /* Suggested */
                                              ELSE "2")  /* Waiting */
                     FACESS.ConfirmRef   = ""
                     FACESS.StatusDate   = POLCOM.Issued
                     FACESS.RejectAction = "0".
         END.
   END CASE.
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID NO-LOCK NO-ERROR.   
   RUN SYSLOG IN DQ-LIB1 (LC_FacLog + LC_PolRef).
   IF LC_FacOvrride <> "" THEN 
      RUN SYSLOG IN DQ-LIB1 (LC_FacOvrride + LC_PolRef).
   ENABLE  FACESS-BRW CESSIONS-BRW B_Done B_Help
      WITH FRAME MAIN-FRAME.
   DISABLE LI_RIPIN       LD_CededPct    LD_ComRate 
           LD_ContactDate LD_ContactName 
           LD_ConfirmRef
           B_Cancel       Btn_Save 
     WITH FRAME MAIN-FRAME.
   IF P_Action = "Add" THEN DO:
      RUN OpenQuery.
   END.
   ELSE DO:
      LL_Work = FACESS-BRW:REFRESH().
   END.
   RUN ComputeRemaining.
   RUN SetButtons.
   APPLY "ENTRY" TO FACESS-BRW.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Cede a New Company */
DO:
   ASSIGN P_Action = "Add"
          LL_Warnings = no.
   DISABLE FACESS-BRW CESSIONS-BRW Bn_Reject Bn_Confirm Bn_Contacted
           B_Done B_Add B_Edit B_Help B_Reports
           LL_ShowDetails
      WITH FRAME MAIN-FRAME.

   ASSIGN EDIT-RECT:VISIBLE = yes
          LC_CaseStatus:VISIBLE = no
          LI_RIPIN = 0
          LD_CededPct = 0
          LD_ComRate = 0
          LD_ComAmt = 0
          LD_CededPrem = 0
          LC_CessionDetails = ""
          LC_RIName = ""
          LC_Status = ""
          LC_CessionDetails:VISIBLE = yes
          LC_CessionDetails:SENSITIVE = yes
          LC_CessionDetails:SCREEN-VALUE = LC_CessionDetails.
   DISPLAY LI_RIPIN  LD_CededPct  LD_ComRate
           LC_RIName LD_CededPrem LD_ComAmt  LC_Status
      WITH FRAME MAIN-FRAME.
   ENABLE LI_RIPIN LD_CededPct LD_ComRate
          B_Cancel   Btn_Save 
     WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LI_RIPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID NO-LOCK NO-ERROR.   
   DISABLE LI_RIPIN       LD_CededPct    LD_ComRate 
           LD_ContactDate LD_ContactName 
           LD_ConfirmRef
           B_Cancel       Btn_Save 
     WITH FRAME MAIN-FRAME.
   ENABLE  FACESS-BRW CESSIONS-BRW B_Done B_Help 
      WITH FRAME MAIN-FRAME.
   RUN ComputeRemaining.
   RUN SetButtons.
   APPLY "ENTRY" TO FACESS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-WIN
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete Cession */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to Delete Cession?" SKIP
     VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm Action"
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE FACESS THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "Please, Try again Later.".
      RETURN NO-APPLY.
   END.   
   LC_FacLog = "FAC/CESS. DELETED CESSION - PIN" + Trim(String(FACESS.PIN,">>>>>>9")) +
               " Share: "  + TRIM(STRING(FACESS.CededPct, ">>9.99%")) + 
               LC_PolRef.
   DELETE FACESS.
   RUN SYSLOG IN DQ-LIB1 (LC_FacLog).

   RUN ComputeRemaining.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:                
   DEF VAR i            AS INT  NO-UNDO.
   DEF VAR LL_FacobOK   AS LOG  NO-UNDO.

   IF P_ACTION <> "VIEW" THEN DO:
      IF LC_CaseStatus = "Totally Placed" AND
         AVAILABLE FACESS THEN DO:
         FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                            AND CESSION.Policy_No = POLCOM.Policy_No
                            AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo:
             ASSIGN CESSION.CessStatus = "9".    /* Proceed */
         END.
         CLOSE QUERY FACESS-BRW.
         FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                           AND FACESS.FCStatus  = "3":
             FACESS.FCStatus = "9".
         END.
         LC_FacLog = "MANUAL FAC/CESSIONS COMPLETED.".
         RUN SYSLOG IN DQ-LIB1 (LC_FacLog + LC_PolRef).
      END.
   END.
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit Cession */
DO:
   ASSIGN P_Action = "Edit"
          LC_Action = P_Action
          LL_Warnings = no.
   FIND FACESS WHERE RECID(FACESS) = FACESS-RECID 
                EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE FACESS THEN DO:
      MESSAGE "Record Locked by another User" SKIP
              "Please, Try again Later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   DISABLE FACESS-BRW CESSIONS-BRW Bn_Reject Bn_Confirm Bn_Contacted
           B_Done B_Edit B_Help B_Reports
           LL_ShowDetails
      WITH FRAME MAIN-FRAME.
   ASSIGN EDIT-RECT:VISIBLE = yes
          LC_CaseStatus:VISIBLE = no
          LD_RemainingPct = LD_RemainingPct + LD_CededPct
          LD_TotCededPct  = LD_TotCededPct  - LD_CededPct
          LC_CessionDetails:VISIBLE = yes
          LC_CessionDetails:SENSITIVE = yes
          LC_CessionDetails:SCREEN-VALUE = LC_CessionDetails.
   DISPLAY LD_TotCededPct
           LD_RemainingPct
           LC_CessionDetails
      WITH FRAME MAIN-FRAME.
   ENABLE LI_RIPIN LD_CededPct 
          LD_CededPrem  WHEN LL_EditPrem AND LL_Different
          LD_ComRate 
          B_Cancel Btn_Save
     WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LI_RIPIN.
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


&Scoped-define BROWSE-NAME CESSIONS-BRW
&Scoped-define SELF-NAME CESSIONS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSIONS-BRW MAIN-WIN
ON ENTRY OF CESSIONS-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Add:SENSITIVE        = no
          B_Edit:SENSITIVE       = no
          Bn_Confirm:SENSITIVE   = no
          Bn_Contacted:SENSITIVE = no
          Bn_Reject:SENSITIVE    = no
          B_Delete:SENSITIVE     = no
          B_Reports:SENSITIVE    = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSIONS-BRW MAIN-WIN
ON VALUE-CHANGED OF CESSIONS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CESSION THEN
     ASSIGN LD_SumAtRisk = ROUND((CESSION.Sum_at_Risk * LD_CYConvRate) + .49, 0).
   ELSE
     ASSIGN LD_SumAtRisk = 0.
   IF POLCOM.Cur_Code <> "02" THEN        /* USD */
      DISPLAY LC_USD LD_SumAtRisk
         WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FACESS-BRW
&Scoped-define SELF-NAME FACESS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON DELETE-CHARACTER OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON ENTRY OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Cancel:VISIBLE     = no
          Btn_Save:VISIBLE     = no
          EDIT-Rect:VISIBLE    = no
          LC_USD:VISIBLE       = no
          LD_SumAtRisk:VISIBLE = no.
   APPLY "VALUE-CHANGED" TO FACESS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON INSERT-MODE OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON RETURN OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS-BRW MAIN-WIN
ON VALUE-CHANGED OF FACESS-BRW IN FRAME MAIN-FRAME
DO:
   DEF VAR i           AS INT  NO-UNDO.

   RUN SetButtons.
   IF AVAILABLE FACESS THEN DO:
      ASSIGN LI_RIPIN        = FACESS.PIN
             LD_CededPct     = FACESS.CededPct 
             LD_CededPrem    = FACESS.CededPrem 
             LD_ComRate      = FACESS.ComRate
             MAIN-REC        = RECID(FACESS)
             LD_ContactDate  = FACESS.ContactDate
             LC_FaxRefer     = FACESS.FaxRefer
             LD_ConfDate     = FACESS.AckDate 
             LL_AckReceived  = FACESS.AckReceived
             LD_ContactName  = FACESS.ContactName
             Bn_Received:SENSITIVE = (FACESS.FCStatus = "9")
             LD_ConfirmRef   = FACESS.ConfirmRef
             LL_DifCededPrem = (FACESS.CededPrem <> FACESS.OrgCededPrem)
             LD_OrgCededPrem = FACESS.OrgCededPrem
             LC_Notes        = FACESS.CessNotes
             LL_Notes        = (FACESS.CessNotes <> "")
             LL_ShowDetails:SENSITIVE = yes
             LL_ShowDetails:TOOLTIP = "Show Cession Details" +
                                      (IF LL_Notes THEN " & Notes" ELSE "")
             LC_CoversList = (IF FACESS.CoversList = "*" THEN "" ELSE FACESS.CoversList)
             .
      IF NOT LL_Standard THEN DO:
         ASSIGN LL_Different = (LC_CoversList <> "")
                LL_ShowDetails = (IF LL_Different THEN yes ELSE LL_ShowDetails).
         DISPLAY LL_Different LL_ShowDetails Bn_Covers WITH FRAME MAIN-FRAME.
         ENABLE  LL_Different WITH FRAME MAIN-FRAME.
         IF PX_Action <> "View" AND 
            Bn_Contacted:SENSITIVE THEN
            ENABLE Bn_Covers WITH FRAME MAIN-FRAME.
         ELSE
            DISABLE Bn_Covers WITH FRAME MAIN-FRAME.
      END.
      RUN lib\GetFull.p ("_FACULT-CESS-STATUS", FACESS.FCStatus, "0", no, OUTPUT LC_Status).
      RUN lib\GetPName.p (FACESS.PIN, no, OUTPUT LC_RIName).
      ASSIGN FACESS-RECID      = RECID(FACESS)
             LC_CessionDetails = "".

      DO i = 1 TO NUM-ENTRIES(FACESS.ClassList):
         ASSIGN LC_CessionDetails = LC_CessionDetails + CRLF +
                             ENTRY(i, FACESS.ClassList) + " - SAR: " +
                             TRIM(STRING(DECIMAL(ENTRY(i, FACESS.SARList)),"zzz,zz,zzz,zzz")) + 
                             " P: " + TRIM(STRING(ABSOLUTE(DECIMAL(ENTRY(i, FACESS.PremList))),">>>,>>>,>>>,>>9.99<")) +
                             (IF FACESS.CededPrem < 0 THEN " REFUND." ELSE "").
      END.
      ASSIGN LC_CessionDetails = SUBSTR(LC_CessionDetails,3)
             LD_ComAmt         = ROUND(FACESS.CededPrem * FACESS.ComRate / 100, LI_CurDec).
      IF LD_CededPct = 0 THEN 
         ASSIGN LC_CessionDetails = "- Ceding % to define by Reinsurer".
      IF FACESS.FCStatus > "4" THEN
         ASSIGN LC_CessionDetails = LC_CessionDetails + CRLF +
                   "A/c Doc: " + FACESS.DocNo + 
                   " - Fixed Stp: " + TRIM(STRING(FACESS.FxdStp,"->>>,>>>,>>9.99<")).
      IF FACESS.CoversList <> "" AND
         FACESS.CoversList <> "*" THEN DO:
         ASSIGN LC_SMAList = ENTRY(1, FACESS.CoversList, "|")
                LC_CVRList = ENTRY(2, FACESS.CoversList, "|")
                LC_SUMList = ENTRY(3, FACESS.CoversList, "|")
                LC_CessionDetails = LC_CessionDetails + CRLF + 
                                    "___________________C O V E R S___________________".
         DO i = 1 TO NUM-ENTRIES(LC_CVRList):
            ASSIGN LC_CvrCode = ENTRY(i, LC_CVRList)
                   LD_CvrSI   = ROUND(DECIMAL(ENTRY(i, LC_SUMList)) * FACESS.CededPct / 100, 0).
            FIND COVERAGE WHERE COVERAGE.Cover = LC_CvrCode NO-LOCK NO-ERROR.
            LC_Work = "- " + (IF AVAILABLE COVERAGE THEN COVERAGE.Eng_Desc ELSE "***Cover Not Found ***").
            LC_CessionDetails = LC_CessionDetails + CRLF + 
                                (IF LENGTH(LC_Work) > 40 
                                    THEN (SUBSTR(LC_Work, 1, 37) + "...")
                                    ELSE TRIM(STRING(LC_Work, "X(40)"))) + ": " +
                                TRIM(STRING(LD_CvrSI,">>>,>>>,>>>,>>9")) +
                                " (" + TRIM(LC_CvrCode) + ")".
         END.
      END.
      IF FACESS.CessNotes <> "" THEN
         ASSIGN LC_CessionDetails = LC_CessionDetails + CRLF + 
                                    "____________________N O T E S____________________" + CRLF +
                                    FACESS.CessNotes.
      
      DISPLAY {&LIST-1}
              {&LIST-4}
              FACESS.OrgCededPrem FACESS.StatusDate LL_Notes
         WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LL_ShowDetails.
   END.
   ELSE DO:
      HIDE LL_Different Bn_Covers IN FRAME MAIN-FRAME.
      ASSIGN B_Edit:SENSITIVE          = no
             B_Delete:SENSITIVE        = no
             B_Reports:SENSITIVE       = no
             Bn_Contacted:SENSITIVE    = no
             Bn_Received:SENSITIVE     = no
             Bn_Received:VISIBLE       = no             
             Bn_Confirm:SENSITIVE      = no
             Bn_Reject:SENSITIVE       = no
             LL_ShowDetails:SENSITIVE  = no
             LC_CessionDetails         = ""
             LC_CessionDetails:VISIBLE = no
             LD_ComAmt                 = 0
             LI_RIPIN     = 0
             LD_CededPct  = 0
             LD_ComRate   = 0
             LC_RIName    = ""
             LD_CededPrem = 0
             LC_Status    = ""
             MAIN-REC     = ?.
      DISPLAY LI_RIPIN     LD_CededPct LD_ComRate LC_RIName
              LD_CededPrem LC_Status
         WITH FRAME MAIN-FRAME.
   END.
   DISPLAY LD_RemainingPct
           LD_TotCededPct
           LC_CaseStatus
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_FaxRefer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FaxRefer MAIN-WIN
ON LEAVE OF LC_FaxRefer IN FRAME MAIN-FRAME /* Our Fax */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CededPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CededPct MAIN-WIN
ON LEAVE OF LD_CededPct IN FRAME MAIN-FRAME /* Ceded */
DO:
   DEF VAR LD_MainSARAmt  AS DEC  NO-UNDO.
   DEF VAR LD_MainSARUSD  AS DEC  NO-UNDO.
   DEF VAR LD_CededPrmUSD AS DEC  NO-UNDO.
   
   ASSIGN {&SELF-NAME}.
   
   IF LD_CededPct < 0 OR
      LD_CededPct > POLCOM.Fac_Share /* OR 
      LD_CededPct > LD_RemainingPct  */ THEN DO:
      MESSAGE "Invalid Cession %".
      RETURN NO-APPLY.
   END.

   ASSIGN LD_CededPrem = 0
          LC_ClassList = ""
          LC_SARList   = ""
          LC_PremList  = ""
          LD_MainSARAmt = 0.

   FOR EACH B-CESSION WHERE B-CESSION.Product   = POLCOM.Product
                        AND B-CESSION.Policy_No = POLCOM.Policy_No
                        AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       ASSIGN LD_CededPrem = LD_CededPrem + ROUND(B-CESSION.NetPremium * LD_CededPct / 100, LI_CurDec)
              LC_ClassList = LC_ClassList + "," + B-CESSION.Class_Code
              LC_SARList   = LC_SARList   + "," + 
                             TRIM(STRING(ROUND(B-CESSION.Sum_at_Risk * LD_CededPct / 100, 0), ">>>>>>>>>>>9"))
              LC_PremList  = LC_PremList  + "," +
                             TRIM(STRING(ROUND(B-CESSION.NetPremium * LD_CededPct / 100, LI_CurDec) , ">>>>>>>>>>>9.99<")).
       IF LC_MainClass = B-CESSION.Class_Code THEN
          ASSIGN LD_MainSARAmt = ROUND(B-CESSION.Sum_at_Risk * LD_CededPct / 100, 0)
                 LD_MainSARUSD = ROUND((LD_MainSARAmt * LD_CYConvRate) + .049, 0).
   END.
   IF LI_RIPIN = GI_CoPIN AND
      LD_MainSARUSD > LD_MaxSelfCession THEN DO:
      MESSAGE "You're not Allowed to Self Cede this much!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_ClassList      = SUBSTR(LC_ClassList,2)
          LC_SARList        = SUBSTR(LC_SARList,2)
          LC_PremList       = SUBSTR(LC_PremList,2)
          LD_CededPrmUSD    = ROUND((LD_CededPrem * LD_CYConvRate) + .049, 0)
          LC_CessionDetails = "".

   DO i = 1 TO NUM-ENTRIES(LC_ClassList):
      LC_CessionDetails = LC_CessionDetails + CRLF +
                          ENTRY(i, LC_ClassList) + ": " +
                          TRIM(STRING(DECIMAL(ENTRY(i, LC_SARList)),">>>,>>>,>>>,>>9")) + 
                          " (P: " + TRIM(STRING(DECIMAL(ENTRY(i, LC_PremList)),">>>,>>>,>>>,>>9.99")) + ")".
   END.
   IF LD_CededPct = 0 THEN DO:
      ASSIGN LC_CessionDetails:SCREEN-VALUE = LC_FacDetails + CRLF +
                                              "- Ceding % to define by Reinsurer" + CRLF +
                                              LC_CessionDetails.
   END.
   ELSE DO:
      ASSIGN LC_CessionDetails:SCREEN-VALUE = LC_FacDetails + LC_CessionDetails.
   END.

   ASSIGN LD_ComAmt = ROUND(LD_CededPrem * LD_ComRate / 100, LI_CurDec).
   DISPLAY LD_CededPrem
           LD_ComAmt
      WITH FRAME MAIN-FRAME.

   ASSIGN LC_WORK = "".
          
   IF LD_MaxSAR > 0 AND
      LD_MaxSAR < LD_CededPct THEN
      LC_Work = "- You are Exceeding Maximum % of SAR".

   IF LD_MaxCession > 0 AND
      LD_MaxCession < LD_MainSARUSD THEN
      LC_Work = LC_Work + CRLF + 
                (IF POLCOM.Cur_Code <> "02" 
                    THEN "- Ceded USD " + TRIM(STRING(LD_MainSARUSD,">>>,>>>,>>>,>>9")) + " is in "
                    ELSE "- In ") +
                "Excess of Max.Cession.".

   IF LD_MinPrem  > 0 AND
      LD_CededPct > 0 AND
      LD_MinPrem > LD_CededPrmUSD THEN
      LC_Work = LC_Work + CRLF +
                (IF POLCOM.Cur_Code <> "02" 
                    THEN "- Ceded Prem. USD " + TRIM(STRING(LD_CededPrmUSD,">>>,>>>,>>>,>>9"))
                    ELSE "- Ceded Premium") +
                " is < Minimum Premium.".

   IF LC_Work <> "" AND 
      NOT LL_Warnings THEN DO:
      ASSIGN LC_Work = "ATTENTION!" + CRLF + LC_Work
             LL_Warnings = yes.
      MESSAGE LC_Work
         VIEW-AS ALERT-BOX WARNING
        TITLE "Facultative Strategy Violation".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_CededPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_CededPrem MAIN-WIN
ON LEAVE OF LD_CededPrem IN FRAME MAIN-FRAME /* Ceded Premium */
DO:
   ASSIGN LD_CededPrem
          LD_CededPremDif = LD_OrgCededPrem - LD_CededPrem
          LD_CededPremDev = Round(LD_CededPremDif * 100 / LD_OrgCededPrem,2).
   IF LD_CededPremDif = 0 THEN DO:
      HIDE Bn_Covers IN FRAME MAIN-FRAME. 
      LC_CoversList = "*".
      RETURN.
   END.
   IF (LD_OrgCededPrem > 0 AND LD_CededPrem <= 0) OR
      (LD_OrgCededPrem < 0 AND LD_CededPrem >= 0) THEN DO:
      MESSAGE "Invalid Ceded Premium!" SKIP(1)
              "Must have same Sign as Issued Net Premium." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF NOT LL_Different THEN DO:
      IF ABSOLUTE(LD_CededPremDev) > LD_MaxPrmDev  THEN DO:
         MESSAGE "Ceded Premium Exceeded Maximum Deviation Threshold!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      LL_Work = no.
      MESSAGE "ATTENTION!   You're Ceeding at a Different Premium" SKIP(1)
              "Computed Cession:"    TRIM(STRING(LD_OrgCededPrem,"->>>,>>>,>>>,>>9.99<")) SKIP
              "      Your Cession:"  TRIM(STRING(LD_CededPrem,"->>>,>>>,>>>,>>9.99<")) SKIP
              "         Difference:" TRIM(STRING(LD_CededPremDif,"->>>,>>>,>>>,>>9.99<")) 
                    "(" + TRIM(STRING(LD_CededPremDev,"->>>>9.99%")) "of Cession)" SKIP(1)
              "           Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         ASSIGN LD_CededPrem = LD_OrgCededPrem
                LL_DifCededPrem = no.
         DISPLAY LD_CededPrem LL_DifCededPrem WITH FRAME MAIN-FRAME.
         RETURN NO-APPLY.
      END.
   END.
   LL_DifCededPrem = (LD_CededPrem <> LD_OrgCededPrem).
   DISPLAY LL_DifCededPrem Bn_Covers 
      WITH FRAME MAIN-FRAME. 
   ENABLE  Bn_Covers WITH FRAME MAIN-FRAME. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ComRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ComRate MAIN-WIN
ON LEAVE OF LD_ComRate IN FRAME MAIN-FRAME /* Com */
DO:
   ASSIGN {&SELF-NAME}
          LD_ComAmt = ROUND(LD_CededPrem * LD_ComRate / 100, LI_CurDec).
   DISPLAY LD_ComAmt
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ConfirmRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ConfirmRef MAIN-WIN
ON LEAVE OF LD_ConfirmRef IN FRAME MAIN-FRAME /* Reference */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ContactDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ContactDate MAIN-WIN
ON LEAVE OF LD_ContactDate IN FRAME MAIN-FRAME /* Contact Date */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ContactName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ContactName MAIN-WIN
ON LEAVE OF LD_ContactName IN FRAME MAIN-FRAME /* Contact Name */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_RIPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RIPIN MAIN-WIN
ON ENTRY OF LI_RIPIN IN FRAME MAIN-FRAME /* Reinsurer */
DO:
   ASSIGN LC_CessionDetails:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RIPIN MAIN-WIN
ON HELP OF LI_RIPIN IN FRAME MAIN-FRAME /* Reinsurer */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_RIName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\InsurCo.w (False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RIPIN MAIN-WIN
ON LEAVE OF LI_RIPIN IN FRAME MAIN-FRAME /* Reinsurer */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_RIName
   {incl\IfHelpGo.i}
   ASSIGN {&SELF-NAME}.
   FIND PERSONS WHERE PERSONS.PIN = LI_RIPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      ASSIGN LC_RIName:SCREEN-VALUE = "*** ERROR - PIN Not Found! ***".
      MESSAGE "PIN Not Found!".
      RETURN NO-APPLY.
   END.
   IF PERSONS.Gender <> "I" THEN DO:
      ASSIGN LC_RIName:SCREEN-VALUE = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family.
      MESSAGE "Selected PIN is Not an Insurance Company!".
      RETURN NO-APPLY.
   END.
   ASSIGN LC_RIName:SCREEN-VALUE = PERSONS.FirstName
          LC_FacOvrride = "".
   FIND INSURCO WHERE INSURCO.PIN = LI_RIPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE INSURCO THEN DO:
      LL_Work = no.
      MESSAGE "Ceding this Carrier, on Facultative Basis" SKIP
              "    is Against Your Company's Strategy!"   SKIP(1)
              " Would you like to Override the Company"   SKIP
              "and Cede this Carrier? (I'll Report it)"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      ASSIGN LC_FacOvrride = "FAC/CESS. **** Strategy OVERRULED by Ceding to Carrier: " +
                             TRIM(STRING(LI_RIPIN,">>>>>>>9")) + "****".
   END.
   /* Just in Case the Policy Holder happens to be a Risk Carrier, either
      in case of a Retro-Cession or even Direct Bisuness, we must disregard
      him from Facultative Placement */
   IF POLCOM.PIN = LI_RIPIN THEN DO:
      LC_Work = (IF POLCOM.Src_of_Bus = "1" THEN "Original Risk Carrier?"
                    ELSE "Policy Holder?").
      MESSAGE "Well, I am Confused!   Are you Suggesting" SKIP 
              "to Cede Back the" LC_Work SKIP(1)
              "I'm Sorry, but I'll have to Disagree with" SKIP
              "you on this one - I cannot Allow it."
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   FIND B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                   AND B-FACESS.CSign     = 0
                   AND B-FACESS.PIN       = LI_RIPIN NO-LOCK NO-ERROR.
   IF AVAILABLE B-FACESS AND
      FACESS-RECID <> RECID(B-FACESS) THEN DO:
      MESSAGE "Reinsurer has already been Ceded!".
      RETURN NO-APPLY.
   END.

   FIND FACULT WHERE FACULT.PIN        = LI_RIPIN 
                 AND FACULT.Class_Code = LC_MainClass NO-LOCK NO-ERROR.
   IF NOT AVAILABLE FACULT THEN DO:
      ASSIGN LD_MaxSAR     = 0
             LD_MaxCession = 0
             LD_MinPrem    = 0
             LC_WORK       = "No Facultative Strategy Found" + CRLF.
   END.
   ELSE DO:
      ASSIGN LD_ComRate    = (IF P_Action = "Add" 
                                 THEN FACULT.ComRate ELSE LD_ComRate)
             LD_MaxSAR     = FACULT.Max_SAR
             LD_MaxCession = FACULT.Max_Cession
             LD_MinPrem    = FACULT.Min_Premium
             LC_WORK       = "".
      IF LD_MaxSAR > 0
         THEN LC_WORK = LC_WORK + "Max. %SAR: " + TRIM(STRING(LD_MaxSAR,">>9")) + CRLF.
         ELSE LC_WORK = LC_WORK + "NO Maximum % of SAR" + CRLF.
      IF LD_MaxCession > 0
         THEN LC_WORK = LC_WORK + "Max. Cession/USD " + TRIM(STRING(LD_MaxCession,">>>,>>>,>>>,>>9")) + CRLF.
         ELSE LC_WORK = LC_WORK + "NO Maximum Cession." + CRLF.
      IF LD_MinPrem > 0
         THEN LC_WORK = LC_WORK + "Min. Premium/USD " + TRIM(STRING(LD_MinPrem,">>>,>>>,>>>,>>9")) + CRLF.
         ELSE LC_WORK = LC_WORK + "NO Minimum Premium" + CRLF.
   END.
   ASSIGN LC_FacDetails = LC_WORK
          LC_CessionDetails:SCREEN-VALUE = LC_WORK + CRLF + LC_CessionDetails.
   FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN = LI_RIPIN 
                         AND ACCOUNTS.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ACCOUNTS THEN DO:
      MESSAGE "Reinsurer has no Account in Policy C/Y!".
      RETURN NO-APPLY.
   END.
   IF ACCOUNTS.Acc_Status THEN DO:
      MESSAGE "Reinsurer's Account in Policy C/Y is Stopped!".
      RETURN NO-APPLY.
   END.
   DISPLAY LD_ComRate
      WITH FRAME MAIN-FRAME.
  &UNDEFINE      DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AckReceived
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AckReceived MAIN-WIN
ON VALUE-CHANGED OF LL_AckReceived IN FRAME MAIN-FRAME /* Received on: */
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


&Scoped-define SELF-NAME LL_DifCededPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_DifCededPrem MAIN-WIN
ON VALUE-CHANGED OF LL_DifCededPrem IN FRAME MAIN-FRAME /* Different */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Different
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Different MAIN-WIN
ON VALUE-CHANGED OF LL_Different IN FRAME MAIN-FRAME /* Diffrerent */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Notes MAIN-WIN
ON VALUE-CHANGED OF LL_Notes IN FRAME MAIN-FRAME /* Notes */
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


&Scoped-define SELF-NAME LL_ShowDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ShowDetails MAIN-WIN
ON VALUE-CHANGED OF LL_ShowDetails IN FRAME MAIN-FRAME /* Cession Details */
DO:
   ASSIGN LL_ShowDetails.
   IF LL_ShowDetails THEN
      ASSIGN LC_CessionDetails:VISIBLE = yes
             LC_CessionDetails:SENSITIVE = yes
             LC_CessionDetails:SCREEN-VALUE = LC_CessionDetails.
   ELSE
      ASSIGN LC_CessionDetails:VISIBLE = no
             LC_CessionDetails:SENSITIVE  = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Standard
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Standard MAIN-WIN
ON VALUE-CHANGED OF LL_Standard IN FRAME MAIN-FRAME /* Standard */
DO:
   {incl\NoChgTB.i}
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


&Scoped-define BROWSE-NAME CESSIONS-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
FIND PRODRI  WHERE PRODRI.Product  = POLCOM.Product
               AND PRODRI.OrderNo  = 1 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODRI  THEN RETURN "ERROR".
RUN GetCessionParam.
ASSIGN LC_Product       = PRODUCT.Prod_Desc
       LC_MainClass     = PRODRI.Class_Code
       LI_PIN           = PERSONS.PIN
       LC_PINName       = {incl\FullName.i}
       LI_Insured       = POLCOM.InsPIN
       LC_InsuredName   = ""
       P_Action         = PX_Action
       LI_Work          = (POLCOM.Policy_Seq MODULO 100)
       LL_Renewal       = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       LL_Proposal      = (POLCOM.Rec_Type = "0")
       LL_Amendment     = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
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
       LC_PolRef = " - Proposal# " + TRIM(STRING(POLCOM.Proposal, ">>>>>>>9"))  + 
                   " Policy# " + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                   "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                   " s/n " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).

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
ASSIGN MAIN-WIN:TITLE = LC_Work + " - Facultative Cessions".

RUN lib\GetParam.p ("_SYSTEM.INI", "_FAC-OVERRIDE", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN LC_Work = "yes".
 ASSIGN LL_FacOverride = (LC_Work = "yes").

RUN lib\GetParam.p ("_SYSTEM.INI", "_FAC-PLAC-DIF-RATES", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN LC_Work = "no".
 ASSIGN LL_EditPrem  = (LC_Work = "yes")
        LD_MaxPrmDev = 0.
 IF LL_EditPrem THEN DO:
    RUN lib\GetParam.p ("_SYSTEM.INI", "RI-FAC-MAX-DEV", OUTPUT LC_Work).
     IF RETURN-VALUE = "" THEN LD_MaxPrmDev = DECIMAL(LC_Work).
 END.
 /* Limit above Option to Products having records under _DIF-FACULT */
 /* DISABLED for Now
 IF LL_EditPrem THEN DO:  /* Only if System Wide Parameter is True */
    FIND CODES WHERE CODES.Tbl_Name = "DIF-FACULT"
                 AND CODES.Code     = PRODUCT.Product NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN DO:
       ASSIGN LL_EditPrem  = no
              LD_MaxPrmDev = 0.
    END.
    ELSE DO:
       ASSIGN LD_MaxPrmDev = (IF CODES.Eng_Short <> ""
                                 THEN DECIMAL(CODES.Eng_Short)
                                 ELSE LD_MaxPrmDev).
    END.
 END.
 End of Disabled Code */

/* MESSAGE "Edit Premium?" LL_EditPrem SKIP
        "Max. Dev. %"   LD_MaxPrmDev. */

{insur\OldSysD.i PX_Action}
       
RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,  OUTPUT LD_PolCurRate).
RUN lib\GetCYRat.p (LD_CYDate, "02",             OUTPUT LD_USDCurRate).   

IF POLCOM.Cur_Code = "02" THEN        /* USD */
   ASSIGN LD_CYConvRate = 1.
ELSE
   ASSIGN LD_CYConvRate = LD_PolCurRate / LD_USDCurRate.

IF LI_Insured = LI_PIN THEN
   LC_InsuredName = LC_PINName.
ELSE DO:
   IF LI_Insured > 0 THEN
      RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
END.

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
       LI_CurDec   = INTEGER(ENTRY(3,LC_Work))
       LD_MaxSelfCession = 0.

RUN lib\GetParam.p ("_SYSTEM.INI", "RI-FAC-MBR-MAX", OUTPUT LC_Work).
IF RETURN-VALUE = "" THEN 
   LD_MaxSelfCession = DECIMAL(LC_Work).

RUN ComputeRemaining.

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRemaining MAIN-WIN 
PROCEDURE ComputeRemaining :
/* -----------------------------------------------------------
  Purpose: Compute Remaining Cession.
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_TotCededPct = 0
          LL_WORK = yes.
   FOR EACH B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                       AND B-FACESS.CSign     = 0 
                       AND B-FACESS.FCStatus  <> "4" NO-LOCK:  /* Not Rejected */
       LD_TotCededPct = LD_TotCededPct + B-FACESS.CededPct.
       IF B-FACESS.FCStatus < "3" THEN LL_WORK = no.
   END.
   ASSIGN LD_RemainingPct = POLCOM.Fac_Share - LD_TotCededPct.
   IF (NOT LL_WORK) OR 
      LD_RemainingPct <> 0 THEN
      ASSIGN LC_CaseStatus = "Pending".
   ELSE
      ASSIGN LC_CaseStatus = "Totally Placed".
   IF LD_RemainingPct >= 0 THEN 
      ASSIGN LD_RemainingPct:BGCOLOR = 1.
   ELSE
      ASSIGN LD_RemainingPct:BGCOLOR = 12.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
          LL_Amendment LL_Renewal LL_Standard LC_FacHeader LD_TotCededPct 
          LD_RemainingPct LI_RIPIN LC_RIName LL_Notes LL_ShowDetails LD_CededPct 
          LD_ContactDate LD_CededPrem LL_DifCededPrem LD_ContactName LD_ComRate 
          LD_ComAmt LC_FaxRefer LD_ConfirmRef LC_Status LC_CaseStatus LC_USD 
          LD_SumAtRisk LD_ConfDate LL_AckReceived 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FACESS THEN 
    DISPLAY FACESS.OrgCededPrem FACESS.C_Inception FACESS.C_Expiry 
          FACESS.StatusDate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product 
          POLCOM.Proposal POLCOM.Inception POLCOM.Src_of_Bus POLCOM.Expiry 
          POLCOM.OldSystem POLCOM.Fac_Share 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type POLCOM.Src_of_Bus LL_Amendment POLCOM.OldSystem 
         LL_Renewal LL_Standard B_Add B_Edit B_Delete B_Reports B_Help B_Done 
         Bn_Contacted Bn_Confirm Bn_Reject FACESS-BRW CESSIONS-BRW LL_Notes 
         LL_ShowDetails LL_DifCededPrem Btn_Save B_Cancel LL_AckReceived 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCessionParam MAIN-WIN 
PROCEDURE GetCessionParam :
/*------------------------------------------------------------------------------
  Purpose: LL_Standard   - Non-Standard Cession means the user may Select Covers
           LC_DefCovers  - List of Default Covers that are used in Non-Standard
                           Cessions
           LL_Excess     - Whether Cession allows for Facultative Excess of Loss
------------------------------------------------------------------------------*/
DO:
   LC_ProdCovers = "".
   FOR EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_No  = POLCOM.Str_No NO-LOCK:
       LC_ProdCovers = LC_ProdCovers + "," + PRODTMPL.Cover.
   END.
   LC_ProdCovers = SUBSTR(LC_ProdCovers,2).
   FIND CODES WHERE CODES.Tbl_Name = "_SPECIAL-FACULT"
                AND CODES.Code = POLCOM.Product NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      ASSIGN LL_Standard  = yes 
             LC_DefCovers = ""
             LL_Excess    = no.
   END.
   ELSE DO:
      ASSIGN LL_Standard   = (ENTRY(1,CODES.Eng_Short) = "N") 
             LL_DiffCovers = (ENTRY(2,CODES.Eng_Short) = "Y")
             LL_Excess     = (ENTRY(3,CODES.Eng_Short) = "Y")
             LC_DefCovers  = CODES.Frn_Full.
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
   OPEN QUERY FACESS-BRW
        FOR EACH FACESS WHERE FACESS.Pol_SerNo  = POLCOM.Pol_SerNo NO-LOCK,
            EACH PERSONS OF FACESS NO-LOCK.
   IF AVAILABLE FACESS THEN DO:
      GET FIRST FACESS-BRW.
      REPOSITION FACESS-BRW TO RECID RECID(FACESS) NO-ERROR.
   END.
   APPLY "ENTRY" TO FACESS-BRW.
   APPLY "VALUE-CHANGED" TO FACESS-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetButtons MAIN-WIN 
PROCEDURE SetButtons :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   /* MESSAGE "Action:" P_Action SKIP
           "Status:" POLCOM.Status_Code SKIP
           "Fac%" POLCOM.Fac_Share SKIP
           "Old?" POLCOM.OldSystem SKIP
           "Group?" PRODUCT.Group_Pol SKIP. */
   ASSIGN LL_Work             = (P_Action <> "VIEW") AND
                                (INDEX("45", POLCOM.Status_Code) > 0 OR
                                 POLCOM.Fac_Share > 0 OR
                                 POLCOM.OldSystem OR
                                 (PRODUCT.Group_Pol))
          B_Add:SENSITIVE     = LL_WORK.
   IF AVAILABLE FACESS THEN 
      ASSIGN B_Edit:SENSITIVE       = LL_WORK AND (FACESS.FCStatus < "4") 
             B_Delete:SENSITIVE     = LL_WORK AND (INDEX("014",FACESS.FCStatus) > 0)
             B_Reports:SENSITIVE    = CAN-FIND(FIRST REPORTS WHERE REPORTS.Rep_Table = "FACESS")
             Bn_Contacted:SENSITIVE = LL_WORK AND (FACESS.FCStatus < "3")
             Bn_Confirm:SENSITIVE   = LL_WORK AND (FACESS.FCStatus = "2")  /* Waiting */
                                              AND (FACESS.CededPct > 0) AND (FACESS.CededPrem  > 0 OR PRODUCT.Group_Pol)
             Bn_Reject:SENSITIVE    = LL_WORK AND (FACESS.FCStatus = "2"). /* Waiting */
   ELSE
      ASSIGN B_Edit:SENSITIVE       = no
             B_Delete:SENSITIVE     = no
             B_Reports:SENSITIVE    = no
             Bn_Contacted:SENSITIVE = no
             Bn_Confirm:SENSITIVE   = no
             Bn_Reject:SENSITIVE    = no.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


