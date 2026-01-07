&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-FACESS FOR FACESS.
DEFINE BUFFER C-POLCOM FOR POLCOM.
DEFINE NEW SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\reports\D-PrintPol.w
  Description: Print Policy Components
  Input Param: RECID
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
DEF VAR LR_RECID   AS RECID  NO-UNDO.
FIND POLCOM WHERE POLCOM.Pol_Serno = 70795 NO-LOCK.
LR_RECID = RECID(POLCOM).
DEF VAR LL_MainFleet    AS LOG INIT YES NO-UNDO.
DEF VAR LL_FleetPolicy  AS LOG NO-UNDO.
&ELSE
DEF INPUT PARAMETER LR_RECID        AS RECID  NO-UNDO.
DEF INPUT PARAMETER LL_MainFleet    AS LOG NO-UNDO.
DEF INPUT PARAMETER LL_FleetPolicy  AS LOG NO-UNDO.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LL_Cancel       AS LOG   NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LD_Date         AS DATE  NO-UNDO.
DEF VAR CRLF            AS CHAR  NO-UNDO.
DEF VAR LL_NoPrint      AS LOG   NO-UNDO.
DEF VAR LC_RiskCarrier  AS CHAR  NO-UNDO.
DEF VAR LI_RIPIN        AS INT   NO-UNDO.

DEF VAR LI_CancSubSerNo AS INT   NO-UNDO.
DEF VAR LR_SubFyl       AS RECID NO-UNDO.
DEF VAR LR_CancSubFyl   AS RECID NO-UNDO.
DEF VAR LD_IssuedOn     AS DATE  NO-UNDO.

DEF NEW SHARED VAR LL_CanEdit       AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_1UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_2UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_3UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LI_UWLevel       AS INT  NO-UNDO.
DEF NEW SHARED TEMP-TABLE T-DOCDET NO-UNDO LIKE DOCDET.

DEF VAR LL_CanPrint     AS LOG   NO-UNDO.
DEF VAR LL_Marine     AS LOG   NO-UNDO.
DEF VAR LL_OpenCover  AS LOG   NO-UNDO.
DEF VAR LL_Certificate AS LOG   NO-UNDO.
DEF VAR LC_Program         AS CHAR          NO-UNDO.
DEF VAR LC_FileName        AS CHAR          NO-UNDO.
DEF VAR LD_AmendPrem       AS DEC           NO-UNDO.
DEF VAR LL_OCAmendment     AS LOG           NO-UNDO.
DEF VAR LI_SubSerNo        AS INT           NO-UNDO.
DEF VAR LC_DocType         AS CHAR          NO-UNDO.
DEF VAR LL_ReadyToIssue    AS LOG           NO-UNDO.
DEF VAR LL_IssueEdited     AS LOG           NO-UNDO.
DEF VAR LL_RICessionOK     AS LOG  NO-UNDO.
DEF VAR LL_AmendPremOK     AS LOG  NO-UNDO.
DEF VAR LC_Entity          AS CHAR NO-UNDO.
DEF VAR LL_Allowed         AS LOG  NO-UNDO.
DEF VAR LI_RecSubSerNo     AS INT  NO-UNDO.
DEF VAR LD_FacDate         AS DATE NO-UNDO.
DEF VAR LC_IDCardName      AS CHAR NO-UNDO.
DEF VAR LL_IDCardAmnd      AS LOG  NO-UNDO.
DEF VAR LI_PolSerNo        AS INT NO-UNDO.

DEF VAR LL_TPPROD          AS LOG  NO-UNDO.
DEF VAR LL_ExportCard      AS LOG  NO-UNDO.

DEF BUFFER B-POLCOM        FOR POLCOM.
DEF BUFFER B-DOCDET        FOR DOCDET.

DEF STREAM X-STREAM.
DEFINE STREAM MV-STREAM.

{incl\OfferPIN.i}

{insur\reports\PolSerNo.i "NEW"}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME FAC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FACESS PERSONS SUBFYL

/* Definitions for BROWSE FAC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-FAC-BRW FACESS.PIN PERSONS.Maiden ~
FACESS.CededPct FACESS.C_Inception FACESS.C_Expiry FACESS.CededPrem ~
FACESS.StatusDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-FAC-BRW 
&Scoped-define QUERY-STRING-FAC-BRW FOR EACH FACESS ~
      WHERE FACESS.Pol_SerNo = POLCOM.Pol_Serno  ~
 AND FACESS.CSign <= 3 ~
 AND FACESS.StatusDate = LD_IssuedOn NO-LOCK, ~
      EACH PERSONS OF FACESS NO-LOCK ~
    BY FACESS.StatusDate DESCENDING ~
       BY FACESS.PIN
&Scoped-define OPEN-QUERY-FAC-BRW OPEN QUERY FAC-BRW FOR EACH FACESS ~
      WHERE FACESS.Pol_SerNo = POLCOM.Pol_Serno  ~
 AND FACESS.CSign <= 3 ~
 AND FACESS.StatusDate = LD_IssuedOn NO-LOCK, ~
      EACH PERSONS OF FACESS NO-LOCK ~
    BY FACESS.StatusDate DESCENDING ~
       BY FACESS.PIN.
&Scoped-define TABLES-IN-QUERY-FAC-BRW FACESS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-FAC-BRW FACESS
&Scoped-define SECOND-TABLE-IN-QUERY-FAC-BRW PERSONS


/* Definitions for BROWSE SUB-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-SUB-BRW SUBFYL.Endors_No SUBFYL.Issued ~
SUBFYL.Inception SUBFYL.Expiry SUBFYL.FC_Net SUBFYL.FC_Total ~
(IF (SUBFYL.AddDiscount +  SUBFYL.Discount) = 0 THEN "" ELSE TRIM(STRING(SUBFYL.AddDiscount + SUBFYL.Discount,"->>>,>>>,>>>,>>9.99"))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUB-BRW 
&Scoped-define QUERY-STRING-SUB-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No NO-LOCK ~
    BY SUBFYL.Issued DESCENDING
&Scoped-define OPEN-QUERY-SUB-BRW OPEN QUERY SUB-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No NO-LOCK ~
    BY SUBFYL.Issued DESCENDING.
&Scoped-define TABLES-IN-QUERY-SUB-BRW SUBFYL
&Scoped-define FIRST-TABLE-IN-QUERY-SUB-BRW SUBFYL


/* Definitions for DIALOG-BOX Dialog-Frame                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.Lang POLCOM.PremFormat ~
POLCOM.OldSystem 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LL_Accepted B_Close LL_Amendment LL_Renewal ~
LL_Proposal LC_Show B_TechSheet B_FLEETBORD 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Product ~
POLCOM.Policy_No POLCOM.PolicyName POLCOM.Pol_SerNo POLCOM.InsPIN ~
POLCOM.Policy_Seq POLCOM.Agt_Code POLCOM.IntrodAgt POLCOM.Und_Yr ~
POLCOM.Cur_Code CURRENCY.Cur_Short POLCOM.Inception POLCOM.Endors_No ~
POLCOM.Expiry POLCOM.EndInception POLCOM.Lang POLCOM.PremFormat ~
POLCOM.Issued POLCOM.Status_Date POLCOM.OldSystem CURRENCY.Cur_Desc 
&Scoped-define DISPLAYED-TABLES POLCOM CURRENCY
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE CURRENCY
&Scoped-Define DISPLAYED-OBJECTS LC_Insured LC_Agent LC_GCondRef ~
LL_Accepted LC_User LC_Status LL_Amendment LL_Renewal LL_Proposal LC_Show ~
LD_FCNet LD_FCTotal 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_GCondRef 
&Scoped-define List-3 POLCOM.Product POLCOM.Policy_No POLCOM.Pol_SerNo 
&Scoped-define List-4 POLCOM.Fac_Share LL_ALLRISlips 
&Scoped-define List-5 RECT-65 POLCOM.AB_Ref POLCOM.AB_Share 
&Scoped-define List-6 RECT-29 LC_CancHdr LD_CancFCNet LD_CancFCTotal 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancellation 
     LABEL "Cancellation Letter" 
     SIZE 19.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_DueFrom 
     LABEL "Print Due From" 
     SIZE 17.4 BY 1.14
     FONT 4.

DEFINE BUTTON B_FLEETBORD 
     LABEL "Fleet Bordereau" 
     SIZE 17.6 BY 1.14
     FONT 1.

DEFINE BUTTON B_IDCard 
     LABEL "Print ID Card(s)" 
     SIZE 17.2 BY 1.14
     FONT 4.

DEFINE BUTTON B_PrintPolicy 
     LABEL "Print Policy" 
     SIZE 18 BY 1.14
     FONT 4.

DEFINE BUTTON B_Receipt 
     LABEL "Print Receipt" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_RISlip 
     LABEL "Print ALL R/I Slips" 
     SIZE 19.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_TechSheet 
     LABEL "Technical Sheet" 
     SIZE 18 BY 1.14
     FONT 4.

DEFINE VARIABLE LC_Agent AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 53 BY 1
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CancHdr AS CHARACTER FORMAT "X(256)":U INITIAL " Cancellation" 
     VIEW-AS FILL-IN 
     SIZE 19.8 BY 1
     FONT 23 NO-UNDO.

DEFINE VARIABLE LC_GCondRef AS CHARACTER FORMAT "X(20)":U 
     LABEL "G/C.Ref" 
     VIEW-AS FILL-IN 
     SIZE 30.2 BY 1 TOOLTIP "General Conditions Reference"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 79.6 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN 
     SIZE 28.6 BY 1 TOOLTIP "Record Status"
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_User AS CHARACTER FORMAT "X(256)":U 
     LABEL "by" 
     VIEW-AS FILL-IN 
     SIZE 31 BY 1 TOOLTIP "Underwritten by"
     BGCOLOR 15 FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_CancFCNet AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Net" 
     VIEW-AS FILL-IN 
     SIZE 24 BY 1
     BGCOLOR 15 FGCOLOR 12 .

DEFINE VARIABLE LD_CancFCTotal AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Total" 
     VIEW-AS FILL-IN 
     SIZE 24 BY 1
     BGCOLOR 15 FGCOLOR 12 .

DEFINE VARIABLE LD_FCNet AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Net" 
     VIEW-AS FILL-IN 
     SIZE 24 BY 1
     BGCOLOR 15 FGCOLOR 9 .

DEFINE VARIABLE LD_FCTotal AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99" INITIAL 0 
     LABEL "Total" 
     VIEW-AS FILL-IN 
     SIZE 24 BY 1
     BGCOLOR 15 FGCOLOR 9 .

DEFINE VARIABLE LC_Show AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Subscriptions", "1",
"Facultative Cessions", "2"
     SIZE 100 BY 1 TOOLTIP "Viewing"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 146.6 BY 1.57.

DEFINE RECTANGLE RECT-29
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35 BY 2.91.

DEFINE RECTANGLE RECT-65
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 50.2 BY 3.1.

DEFINE RECTANGLE RECT-66
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 146.6 BY 1.62.

DEFINE RECTANGLE RECT-82
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.8 BY 3.1.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18 BY 3.1.

DEFINE VARIABLE LL_Accepted AS LOGICAL INITIAL no 
     LABEL "Accepted Business" 
     VIEW-AS TOGGLE-BOX
     SIZE 29.6 BY .81
     FGCOLOR 5 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_ALLRISlips AS LOGICAL INITIAL no 
     LABEL "Print ALL R/I Slips" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.6 BY .81 TOOLTIP "Activate to Prin ALL R/I Slips"
     FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.2 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Proposal AS LOGICAL INITIAL no 
     LABEL "Proposal" 
     VIEW-AS TOGGLE-BOX
     SIZE 16 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY FAC-BRW FOR 
      FACESS, 
      PERSONS SCROLLING.

DEFINE QUERY SUB-BRW FOR 
      SUBFYL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE FAC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FAC-BRW Dialog-Frame _STRUCTURED
  QUERY FAC-BRW NO-LOCK DISPLAY
      FACESS.PIN COLUMN-LABEL "R/Carrier" FORMAT ">>>>>>>9":U WIDTH 10.8
            COLUMN-FGCOLOR 1 COLUMN-FONT 8
      PERSONS.Maiden COLUMN-LABEL "Insurance Co." FORMAT "X(25)":U
            COLUMN-FONT 4
      FACESS.CededPct COLUMN-LABEL "Ceded %" FORMAT ">>9.99":U
      FACESS.C_Inception COLUMN-LABEL "  Inception" FORMAT "99/99/9999":U
      FACESS.C_Expiry COLUMN-LABEL " Expiry date" FORMAT "99/99/9999":U
      FACESS.CededPrem COLUMN-LABEL "Cession Premium" FORMAT "->,>>>,>>>,>>9.99<":U
      FACESS.StatusDate COLUMN-LABEL "Issue date" FORMAT "99/99/9999":U
            WIDTH 12.2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 111 BY 7.05
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE TOOLTIP "Facultative Cessions".

DEFINE BROWSE SUB-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUB-BRW Dialog-Frame _STRUCTURED
  QUERY SUB-BRW DISPLAY
      SUBFYL.Endors_No COLUMN-LABEL "Endors.no" FORMAT ">>>>>>>>":U
      SUBFYL.Issued FORMAT "99/99/9999":U
      SUBFYL.Inception COLUMN-LABEL " Inception" FORMAT "99/99/9999":U
      SUBFYL.Expiry COLUMN-LABEL "Expiry date" FORMAT "99/99/9999":U
      SUBFYL.FC_Net FORMAT "->>>,>>>,>>>,>>9.99<":U
      SUBFYL.FC_Total FORMAT "->>>,>>>,>>>,>>9.99<":U
      (IF (SUBFYL.AddDiscount +  SUBFYL.Discount) = 0 THEN "" ELSE TRIM(STRING(SUBFYL.AddDiscount + SUBFYL.Discount,"->>>,>>>,>>>,>>9.99"))) COLUMN-LABEL "Discount Amt." FORMAT "X(16)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 110.4 BY 7.05
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Subscriptions".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     POLCOM.Rec_Type AT ROW 1.05 COL 113.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U
          SIZE 13.2 BY 2.43 TOOLTIP "Record type"
          FGCOLOR 9 FONT 4
     POLCOM.Product AT ROW 1.14 COL 9.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Product"
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1
          BGCOLOR 1 FGCOLOR 14 
     POLCOM.Policy_No AT ROW 1.14 COL 18.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          BGCOLOR 1 FGCOLOR 14 
     POLCOM.PolicyName AT ROW 1.14 COL 31 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 79.6 BY 1 TOOLTIP "Policy Holder"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     POLCOM.Pol_SerNo AT ROW 1.14 COL 132 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "s/n"
          VIEW-AS FILL-IN 
          SIZE 14.2 BY 1
          BGCOLOR 1 FGCOLOR 14 
     POLCOM.InsPIN AT ROW 2.19 COL 18.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          BGCOLOR 15 FGCOLOR 4 
     LC_Insured AT ROW 2.19 COL 31 COLON-ALIGNED NO-LABEL
     POLCOM.Policy_Seq AT ROW 2.19 COL 138.4 COLON-ALIGNED
          LABEL "Seq"
          VIEW-AS FILL-IN 
          SIZE 7.8 BY 1
          BGCOLOR 1 FGCOLOR 15 
     POLCOM.Agt_Code AT ROW 3.24 COL 22.2 COLON-ALIGNED
          LABEL "Agent"
          VIEW-AS FILL-IN 
          SIZE 8.4 BY 1
          BGCOLOR 3 FGCOLOR 15 
     LC_Agent AT ROW 3.24 COL 31 COLON-ALIGNED NO-LABEL
     POLCOM.IntrodAgt AT ROW 3.24 COL 102.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 8.4 BY 1
          BGCOLOR 3 FGCOLOR 15 
     POLCOM.Und_Yr AT ROW 3.24 COL 138.6 COLON-ALIGNED
          LABEL "u/yr"
          VIEW-AS FILL-IN 
          SIZE 7.6 BY 1
          BGCOLOR 1 FGCOLOR 15 
     POLCOM.Cur_Code AT ROW 4.29 COL 25.8 COLON-ALIGNED
          LABEL "Currency"
          VIEW-AS FILL-IN 
          SIZE 4.8 BY 1 TOOLTIP "Policy Currency"
          BGCOLOR 15 FGCOLOR 1 
     CURRENCY.Cur_Short AT ROW 4.29 COL 31 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 12.6 BY 1
          BGCOLOR 14 FGCOLOR 1 FONT 4
     LC_GCondRef AT ROW 4.29 COL 53.8 COLON-ALIGNED
     POLCOM.Inception AT ROW 4.29 COL 96.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Endors_No AT ROW 4.29 COL 132.2 COLON-ALIGNED
          LABEL "Endorsement no" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1 TOOLTIP "Endorsement no"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Expiry AT ROW 5.29 COL 96.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 5.29 COL 132.2 COLON-ALIGNED
          LABEL "End. Inception"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1 TOOLTIP "Endorsement Effective date"
          BGCOLOR 7 FGCOLOR 14 
     LL_Accepted AT ROW 5.43 COL 2.6
     POLCOM.Lang AT ROW 6.24 COL 52.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "English", "0":U,
"French", "1":U,
"Arabic", "2":U
          SIZE 13.6 BY 2.43 TOOLTIP "Policy Language"
          FGCOLOR 4 FONT 4
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     POLCOM.PremFormat AT ROW 6.24 COL 69 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Details", "1":U,
"Total Only", "2":U,
"As Agreed", "3":U
          SIZE 15.8 BY 2.43 TOOLTIP "Premium Printing Format"
          FGCOLOR 1 FONT 4
     POLCOM.Issued AT ROW 6.33 COL 96.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 0 
     LC_User AT ROW 6.33 COL 115.2 COLON-ALIGNED
     POLCOM.AB_Ref AT ROW 6.43 COL 10.4 COLON-ALIGNED
          LABEL "Ref"
          VIEW-AS FILL-IN 
          SIZE 38.4 BY 1 TOOLTIP "Ceding co. Reference"
          BGCOLOR 5 FGCOLOR 15 FONT 4
     LC_Status AT ROW 7.38 COL 96.6 COLON-ALIGNED
     POLCOM.Status_Date AT ROW 7.38 COL 132.2 COLON-ALIGNED
          LABEL "as at"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 12 FGCOLOR 15 
     POLCOM.AB_Share AT ROW 7.52 COL 10.4 COLON-ALIGNED
          LABEL "O/share" FORMAT ">>9.999%"
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1 TOOLTIP "Our Share"
          BGCOLOR 5 FGCOLOR 15 
     B_Close AT ROW 8.91 COL 141.8
     LL_Amendment AT ROW 9.1 COL 2.6
     LL_Renewal AT ROW 9.1 COL 27.8
     LL_Proposal AT ROW 9.1 COL 55.8
     POLCOM.Fac_Share AT ROW 9.1 COL 96.6 COLON-ALIGNED
          LABEL "Facultative" FORMAT ">>9.99%"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 12 
     POLCOM.OldSystem AT ROW 9.1 COL 122.2
          VIEW-AS TOGGLE-BOX
          SIZE 18.8 BY .81
          FGCOLOR 3 FONT 23
     CURRENCY.Cur_Desc AT ROW 10.38 COL 120.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 24 BY 1
          BGCOLOR 14 FGCOLOR 1 
     LC_Show AT ROW 10.43 COL 10 NO-LABEL
     LD_FCNet AT ROW 11.43 COL 120.2 COLON-ALIGNED HELP
          "Net Premium in Currency"
     SUB-BRW AT ROW 11.48 COL 1.6
     FAC-BRW AT ROW 11.48 COL 1.6
     LD_FCTotal AT ROW 12.48 COL 120.2 COLON-ALIGNED HELP
          "Total Premium in Currency"
     LC_CancHdr AT ROW 13.86 COL 113.8 COLON-ALIGNED NO-LABEL
     LD_CancFCNet AT ROW 14.95 COL 120.2 COLON-ALIGNED HELP
          "Net Premium in Currency"
     LD_CancFCTotal AT ROW 16.1 COL 120.2 COLON-ALIGNED HELP
          "Total Premium in Currency"
     LL_ALLRISlips AT ROW 17.71 COL 113.2
     B_TechSheet AT ROW 18.86 COL 2.8
     B_PrintPolicy AT ROW 18.86 COL 21.2
     B_DueFrom AT ROW 18.86 COL 39.6
     B_Receipt AT ROW 18.86 COL 57.4
     B_IDCard AT ROW 18.86 COL 72.8
     B_FLEETBORD AT ROW 18.86 COL 90.4
     B_RISlip AT ROW 18.86 COL 108.4
     B_Cancellation AT ROW 18.86 COL 128.4
     RECT-66 AT ROW 18.62 COL 2
     RECT-28 AT ROW 8.76 COL 1.6
     RECT-83 AT ROW 5.76 COL 67.8
     RECT-65 AT ROW 5.76 COL 1.6
     RECT-82 AT ROW 5.76 COL 51.4
     RECT-29 AT ROW 14.43 COL 113.2
     "Show:" VIEW-AS TEXT
          SIZE 7 BY 1 AT ROW 10.43 COL 2
     " Print as" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 5.38 COL 69
          FONT 4
     " Language" VIEW-AS TEXT
          SIZE 11.2 BY .67 AT ROW 5.38 COL 52.8
          FONT 4
     SPACE(84.99) SKIP(14.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Print Policy Components...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-FACESS B "?" ? ims FACESS
      TABLE: C-POLCOM B "?" ? ims POLCOM
      TABLE: T-SUBFYL T "NEW SHARED" NO-UNDO ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB SUB-BRW LD_FCNet Dialog-Frame */
/* BROWSE-TAB FAC-BRW SUB-BRW Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Ref IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       POLCOM.AB_Ref:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Share IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       POLCOM.AB_Share:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR BUTTON B_Cancellation IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DueFrom IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_IDCard IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_PrintPolicy IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Receipt IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_RISlip IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Cur_Code IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Desc IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BROWSE FAC-BRW IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       FAC-BRW:HIDDEN  IN FRAME Dialog-Frame                = TRUE
       FAC-BRW:NUM-LOCKED-COLUMNS IN FRAME Dialog-Frame     = 1.

/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 4 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       POLCOM.Fac_Share:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.IntrodAgt IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Issued IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Agent IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CancHdr IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LC_CancHdr:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_GCondRef IN FRAME Dialog-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_User IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CancFCNet IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_CancFCNet:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_CancFCTotal IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_CancFCTotal:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_FCNet IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FCTotal IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_ALLRISlips IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LL_ALLRISlips:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME Dialog-Frame
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME Dialog-Frame
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME Dialog-Frame
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-29 IN FRAME Dialog-Frame
   NO-ENABLE 6                                                          */
ASSIGN 
       RECT-29:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-65 IN FRAME Dialog-Frame
   NO-ENABLE 5                                                          */
ASSIGN 
       RECT-65:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-66 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-82 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-83 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Status_Date IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR BROWSE SUB-BRW IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       SUB-BRW:HIDDEN  IN FRAME Dialog-Frame                = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Und_Yr IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FAC-BRW
/* Query rebuild information for BROWSE FAC-BRW
     _TblList          = "ims.FACESS,ims.PERSONS OF ims.FACESS"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.FACESS.StatusDate|no,ims.FACESS.PIN|yes"
     _Where[1]         = "FACESS.Pol_SerNo = POLCOM.Pol_Serno 
 AND FACESS.CSign <= 3
 AND FACESS.StatusDate = LD_IssuedOn"
     _FldNameList[1]   > ims.FACESS.PIN
"FACESS.PIN" "R/Carrier" ? "integer" ? 1 8 ? ? ? no ? no no "10.8" yes no no "U" "" ""
     _FldNameList[2]   > ims.PERSONS.Maiden
"PERSONS.Maiden" "Insurance Co." "X(25)" "character" ? ? 4 ? ? ? no "" no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.FACESS.CededPct
"FACESS.CededPct" "Ceded %" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.FACESS.C_Inception
"FACESS.C_Inception" "  Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.FACESS.C_Expiry
"FACESS.C_Expiry" " Expiry date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.FACESS.CededPrem
"FACESS.CededPrem" "Cession Premium" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.FACESS.StatusDate
"FACESS.StatusDate" "Issue date" ? "date" ? ? ? ? ? ? no ? no no "12.2" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE FAC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUB-BRW
/* Query rebuild information for BROWSE SUB-BRW
     _TblList          = "ims.SUBFYL"
     _OrdList          = "ims.SUBFYL.Issued|no"
     _Where[1]         = "SUBFYL.Product = POLCOM.Product
 AND SUBFYL.Policy_No = POLCOM.Policy_No"
     _FldNameList[1]   > ims.SUBFYL.Endors_No
"SUBFYL.Endors_No" "Endors.no" ">>>>>>>>" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   = ims.SUBFYL.Issued
     _FldNameList[3]   > ims.SUBFYL.Inception
"SUBFYL.Inception" " Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.SUBFYL.Expiry
"SUBFYL.Expiry" "Expiry date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   = ims.SUBFYL.FC_Net
     _FldNameList[6]   = ims.SUBFYL.FC_Total
     _FldNameList[7]   > "_<CALC>"
"(IF (SUBFYL.AddDiscount +  SUBFYL.Discount) = 0 THEN """" ELSE TRIM(STRING(SUBFYL.AddDiscount + SUBFYL.Discount,""->>>,>>>,>>>,>>9.99"")))" "Discount Amt." "X(16)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE SUB-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Print Policy Components... */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Print Policy Components... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancellation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancellation Dialog-Frame
ON CHOOSE OF B_Cancellation IN FRAME Dialog-Frame /* Cancellation Letter */
DO:
   RUN CancellationLetter.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DueFrom
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DueFrom Dialog-Frame
ON CHOOSE OF B_DueFrom IN FRAME Dialog-Frame /* Print Due From */
DO:
   CASE GC_CoDir:
        WHEN "AROPE" THEN DO:
             RUN PrintRBDueFrom.     /* REPORT-BUILDER Version */
        END.
        WHEN "ami" THEN DO:
             RUN PrintRBDueFrom.     /* MARIE :REPORT-BUILDER Version */
        END.
        WHEN "MEDGULF" THEN DO:
             RUN PrintRBDueFrom.     /* REPORT-BUILDER Version */
        END.
        WHEN "MDGSA" THEN DO:
             RUN PrintRBDueFrom.     /* REPORT-BUILDER Version */
        END.
        WHEN "NISR"  THEN DO:
             RUN PrintRBDueFrom.     /* REPORT-BUILDER Version */
        END.
        OTHERWISE DO:
             RUN Print4GLDueFrom.    /* 4GL Version */
        END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_FLEETBORD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_FLEETBORD Dialog-Frame
ON CHOOSE OF B_FLEETBORD IN FRAME Dialog-Frame /* Fleet Bordereau */
DO:
    IF LOOKUP(GC_CoDir,"MEDGULF,MDGSA") > 0 THEN DO:
       LC_Program = GetProgram("reports\R-FleetBrd-" + TRIM(POLCOM.Product) + ".w", GL_Develop).
       IF SEARCH(LC_Program) = ? THEN DO:
          LC_Program = GetProgram("reports\R-FleetBrd.w", GL_Develop).
       END.
       RUN VALUE(LC_Program) (polcom.pol_serno).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_IDCard
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_IDCard Dialog-Frame
ON CHOOSE OF B_IDCard IN FRAME Dialog-Frame /* Print ID Card(s) */
DO:
   RUN PrintIDCard.
   FIND PRODUCT OF POLCOM NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_PrintPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PrintPolicy Dialog-Frame
ON CHOOSE OF B_PrintPolicy IN FRAME Dialog-Frame /* Print Policy */
DO:
  RUN PrintPolicy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Receipt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Receipt Dialog-Frame
ON CHOOSE OF B_Receipt IN FRAME Dialog-Frame /* Print Receipt */
DO:
/*   RUN PrintReceipt.*/
   CASE GC_CoDir:
        WHEN "AROPE" THEN DO:
             RUN PrintReceipt.     /* REPORT-BUILDER Version */
        END.
        WHEN "MEDGULF" THEN DO:
             RUN PrintRInvoice.     /* REPORT-BUILDER Version */
        END.
        WHEN "NISR"  THEN DO:
             RUN PrintReceipt.     /* REPORT-BUILDER Version */
        END.
        OTHERWISE DO:
             RUN PrintReceipt.    /* 4GL Version */
        END.
   END CASE.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_RISlip
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_RISlip Dialog-Frame
ON CHOOSE OF B_RISlip IN FRAME Dialog-Frame /* Print ALL R/I Slips */
DO:
   RUN PrintRISlip.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_TechSheet
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_TechSheet Dialog-Frame
ON CHOOSE OF B_TechSheet IN FRAME Dialog-Frame /* Technical Sheet */
DO:
   ASSIGN LC_Program  = GetProgram("insur\reports\TechShet.w", GL_Develop)
          LC_FileName = GC_Dir + "TchSheet.Prn".
   RUN VALUE(LC_Program) (LC_FileName, POLCOM.Pol_SerNo).
   IF RETURN-VALUE = "" THEN DO:
      RUN util\ViewFilD.w (LC_FileName).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FAC-BRW
&Scoped-define SELF-NAME FAC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FAC-BRW Dialog-Frame
ON ENTRY OF FAC-BRW IN FRAME Dialog-Frame
DO:
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FAC-BRW Dialog-Frame
ON VALUE-CHANGED OF FAC-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE FACESS THEN DO:
      ASSIGN LI_RIPIN       = FACESS.PIN
             LD_FacDate     = FACESS.StatusDate
             LC_RiskCarrier = PERSONS.FirstName
             B_RISlip:TOOLTIP = (IF LL_ALLRISlips 
                                    THEN "Print ALL R/I Slips"
                                    ELSE "Print " + LC_RiskCarrier + " R/I Slip").
      ENABLE  LL_ALLRISlips B_RISlip WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      ASSIGN LI_RIPIN       = 0
             LC_RiskCarrier = ""
             LD_FacDate     = ?
             B_RISlip:TOOLTIP = "".
      DISABLE B_RISlip WITH FRAME Dialog-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Lang
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Lang Dialog-Frame
ON VALUE-CHANGED OF POLCOM.Lang IN FRAME Dialog-Frame /* Language */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Show Dialog-Frame
ON VALUE-CHANGED OF LC_Show IN FRAME Dialog-Frame
DO:
   ASSIGN LC_Show.
   IF LC_Show = "1" THEN DO:
      HIDE FAC-BRW IN FRAME Dialog-Frame.
      DISABLE LL_ALLRISlips B_RISlip WITH FRAME Dialog-Frame.
      RUN OpenSubQuery.
   END.
   ELSE DO:
      HIDE SUB-BRW IN FRAME Dialog-Frame.
      DISABLE B_DueFrom B_Receipt WITH FRAME Dialog-Frame.
      DISPLAY FAC-BRW WITH FRAME Dialog-Frame.
      ENABLE  FAC-BRW WITH FRAME Dialog-Frame.
      APPLY "ENTRY" TO FAC-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Accepted
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Accepted Dialog-Frame
ON VALUE-CHANGED OF LL_Accepted IN FRAME Dialog-Frame /* Accepted Business */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ALLRISlips
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ALLRISlips Dialog-Frame
ON VALUE-CHANGED OF LL_ALLRISlips IN FRAME Dialog-Frame /* Print ALL R/I Slips */
DO:
   ASSIGN LL_AllRISlips
          B_RISlip:TOOLTIP = (IF LL_AllRISlips 
                               THEN "Print ALL R/I Slips"
                               ELSE "Print" + LC_RiskCarrier + " R/I Slip").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Amendment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Amendment Dialog-Frame
ON VALUE-CHANGED OF LL_Amendment IN FRAME Dialog-Frame /* Amendment */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Proposal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Proposal Dialog-Frame
ON VALUE-CHANGED OF LL_Proposal IN FRAME Dialog-Frame /* Proposal */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Renewal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Renewal Dialog-Frame
ON VALUE-CHANGED OF LL_Renewal IN FRAME Dialog-Frame /* Renewal */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem Dialog-Frame
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME Dialog-Frame /* Old System */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.PremFormat
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.PremFormat Dialog-Frame
ON VALUE-CHANGED OF POLCOM.PremFormat IN FRAME Dialog-Frame /* Premium Format */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type Dialog-Frame
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME Dialog-Frame /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SUB-BRW
&Scoped-define SELF-NAME SUB-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUB-BRW Dialog-Frame
ON ENTRY OF SUB-BRW IN FRAME Dialog-Frame
DO:
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUB-BRW Dialog-Frame
ON VALUE-CHANGED OF SUB-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE SUBFYL THEN DO:
      LI_PolSerNo = SUBFYL.Pol_SerNo.
      IF SUBFYL.FC_Total <= 0 THEN DO:
         B_DueFrom:LABEL = (IF GC_CoDir <> "MDGSA" 
                               THEN "Print Due To"
                               ELSE "Credit Note").
   /*      DISABLE B_DueFrom WHEN (GC_CoDir <> "MDGSA")*/
           DISABLE B_DueFrom WHEN (LOOKUP(GC_CoDir,"MDGSA,AMI") = 0 ) /*MARIE*/
                 B_Receipt WITH FRAME Dialog-Frame.
      END.
      ELSE DO:
         ASSIGN B_DueFrom:LABEL = (IF GC_CoDir <> "MDGSA" 
                                      THEN "Print Due From"
                                      ELSE "Debit Note").
                LI_RecSubSerNo = SUBFYL.Sub_SerNo.
         ENABLE B_DueFrom B_Receipt WITH FRAME Dialog-Frame.
      END.
   END.
   ELSE DO:
      DISABLE B_DueFrom B_Receipt WITH FRAME Dialog-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FAC-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   FIND POLCOM WHERE RECID(POLCOM) = LR_RECID NO-LOCK NO-ERROR.
     IF NOT AVAILABLE POLCOM THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   
   {INCL\SRC_OF_BUS.I POLCOM.PRODUCT}
     
   FIND CURRENCY OF POLCOM NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CURRENCY THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN lib\GetPName.p (POLCOM.InsPin,   no, OUTPUT LC_Insured).
   RUN lib\GetAName.p (POLCOM.Agt_Code, no, OUTPUT LC_Agent).
   RUN lib\GetUser.p  (POLCOM.User_No,  no, OUTPUT LC_User).
   RUN lib\GetFull.p  ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT LC_Status).
   ASSIGN CRLF = chr(13) + chr(10)
          LL_NoPrint = no.
   RUN CheckPolicy.
   IF RETURN-VALUE <> "" THEN LL_NoPrint = yes.

   RUN enable_UI.
   RUN SetFrame.
   WAIT-FOR CHOOSE OF B_Close.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CancellationLetter Dialog-Frame 
PROCEDURE CancellationLetter :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Report        AS CHAR NO-UNDO.
DEF VAR LC_Filter        AS CHAR NO-UNDO.
DEF VAR LC_WordHdr       AS CHAR NO-UNDO.
DEF VAR LC_WordDoc       AS CHAR NO-UNDO.
DEF VAR LC_Lang          AS CHAR NO-UNDO.
DEF VAR LL_Exists        AS LOG  NO-UNDO.
DEF VAR LC_MainPol       AS CHAR NO-UNDO.
DEF VAR LC_RECTYPE       AS CHAR NO-UNDO.
DEF VAR LI_SEQ           AS INT  NO-UNDO.
DEF VAR LI_POLSERNO      AS INT  NO-UNDO.
DEF VAR cPortfolioPolicy AS CHAR NO-UNDO.

DEF BUFFER B-POLCOM  FOR POLCOM.
DEF BUFFER B-PRODUCT FOR PRODUCT.
DEF BUFFER B-PRODSTR FOR PRODSTR.

DO WITH FRAME Dialog-Frame:
   LL_Work = no.
   MESSAGE "Sure you want to Print the Cancellation Letter?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   IF POLCOM.Src_of_Bus = "0" OR LL_TPPROD THEN
      LC_Program = GetProgram("insur\reports\Reports" + POLCOM.Lang + ".prl", GL_Develop).
   ELSE
      LC_Program = GetProgram("insur\reports\AccBus" + POLCOM.Lang + ".prl", GL_Develop).
   ASSIGN LC_Report  = "CancellationForm"
          LL_Exists  = yes
          LC_Lang    = (IF POLCOM.Lang = "0" THEN "E" 
                           ELSE (IF POLCOM.Lang = "1" THEN "F" ELSE "A")).
   FIND DOCPRINT WHERE DOCPRINT.DocType   = "11"
                   AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                   AND DOCPRINT.Sub_SerNo = LI_CancSubSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE DOCPRINT THEN DO:
      CREATE DOCPRINT.
      ASSIGN DOCPRINT.DocType   = "11"
             DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
             DOCPRINT.Sub_SerNo = LI_CancSubSerNo
             DOCPRINT.Product   = POLCOM.Product
             DOCPRINT.CreatedOn = TODAY
             DOCPRINT.DocLang   = POLCOM.Lang
             DOCPRINT.IsPrinted = no
             DOCPRINT.PrintedBy = GI_UserNo
             DOCPRINT.PrintedOn = TODAY
             DOCPRINT.ReprintBy = 0
             DOCPRINT.ReprintOn = ?
             DOCPRINT.Reprints  = 0
             DOCPRINT.WordDoc   = "POLCANC" + LC_Lang
             DOCPRINT.WordHdr   = DOCPRINT.WordDoc
             LL_Exists = no.
   END.
   
   FIND POLPORTF WHERE POLPORTF.Product   = POLCOM.Product
                   AND POLPORTF.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
 
   IF AVAILABLE POLPORTF THEN DO:
      ASSIGN cPortfolioPolicy = POLPORTF.SourcePolicyNo.
   END.
   
/*   LC_WORK        = (IF POLCOM.REC_TYPE > "1" THEN "1" ELSE POLCOM.REC_TYPE).
   LC_MainPol     = TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO,">>>>>>>>9")).
   LC_RECTYPE     = POLCOM.REC_TYPE.
   LI_SEQ         = POLCOM.Policy_Seq.

   FOR EACH PACKAGES WHERE PACKAGES.MAINPOLICY = LC_MAINPOL NO-LOCK,
       EACH B-POLCOM WHERE B-POLCOM.REC_TYPE  = LC_RECTYPE AND B-POLCOM.PRODUCT = PACKAGES.PRODUCT 
                       AND B-POLCOM.POLICY_NO = PACKAGES.POLICY_NO AND B-POLCOM.POLICY_SEQ = Li_Seq NO-LOCK,
       EACH B-PRODUCT OF B-POLCOM WHERE B-PRODUCT.Category = "H" NO-LOCK:
       Li_Polserno = B-POLCOM.POL_SERNO.
   END.    
   
   IF Li_Polserno <> 0 THEN DO:
      FIND B-POLCOM   WHERE B-POLCOM.POL_SERNO = Li_Polserno NO-LOCK NO-ERROR.
      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "11"
             DOCDET.Pol_SerNo   = POLCOM.POL_SERNO
             DOCDET.Sub_SerNo   = LI_CancSubSerNo
             DOCDET.Det_Section = "A000"
             DOCDET.Det_Seq     = 1
             DOCDET.Det_Fld1    =   POLCOM.PRODUCT + "/" + TRIM(STRING(  POLCOM.POLICY_NO,">>>>>>>>9")) + " " + 
                                  B-POLCOM.PRODUCT + "/" + TRIM(STRING(B-POLCOM.POLICY_NO,">>>>>>>>9"))
             DOCDET.Det_Fld2    = PC_Field2
             DOCDET.Det_Fld3    = PC_Field3
             DOCDET.Det_Fld4    = PC_Field4
             DOCDET.Det_Fld5    = PC_Field5
             DOCDET.Det_Fld6    = PC_Field6.
   END.  */
   
   ASSIGN LC_Filter  = "DOCPRINT.DocType = " + '"11"' +
                       " AND DOCPRINT.Pol_SerNo = " + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>9")) +
                       " AND DOCPRINT.Sub_SerNo = " + TRIM(STRING(LI_CancSubSerNo,">>>>>>>9")).
   IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
      MESSAGE "Library:" LC_Program SKIP
              "Report:"  LC_Report  SKIP
              "Filter:"  LC_Filter. 
   END.
   /* Call Report Engine Here */
   IF GL_NetWork THEN DO: 
      RUN util\R-Print.w (LC_Program,    /* Library Name */
                          LC_Report,     /* Report Name */
                          "Printing Cancellation Letter...",
                          "O",           /* Override Filter */
                          LC_Filter,     /* Filter */
                          "",            /* Parameters */
                          0).            /* #Copies */
   END.
   IF LI_CancSubSerNo = 0 OR 
      LL_Exists = no THEN DO:  /* DELETE OFFER */
      LL_Work = no.
      IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
         MESSAGE "Would you like to Keep Records on Files" SKIP(1)
                 "    for Testing from Report Builder?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Developer Option..."
          UPDATE LL_WORK.
      END.
      IF NOT LL_WORK THEN DO:
         FIND DOCPRINT WHERE DOCPRINT.DocType   = "11"
                         AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                         AND DOCPRINT.Sub_SerNo = LI_CancSubSerNo
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE DOCPRINT THEN
            DELETE DOCPRINT.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPolicy Dialog-Frame 
PROCEDURE CheckPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
   ASSIGN LL_Marine    = (PRODUCT.Category = "M")
          LL_OpenCover = PRODUCT.Open_Cover.
   
   RUN lib\CanDoIt.p  ("PolCom",         "CanPrint",      OUTPUT LL_CanPrint).
   RUN lib\CanDoIt.p  ("UWREQ-1ST-GROUP", POLCOM.Product, OUTPUT LL_1UWMember).
   RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_2UWMember).
   RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).

   IF LL_3UWMember      THEN LI_UWLevel = 3.
   ELSE IF LL_2UWMember THEN LI_UWLevel = 2.
   ELSE IF LL_1UWMember THEN LI_UWLevel = 1.
   ELSE               ASSIGN LI_UWLevel = 0.
   LC_GCondRef = POLCOM.GCondRef.
   IF LC_GCondRef = "" THEN
      RUN lib\GetGCond.p (POLCOM.Product, POLCOM.FirstInception, POLCOM.Inception, OUTPUT LC_GCondRef).

   ASSIGN LL_Accepted      = (POLCOM.Src_of_Bus = "1")
          LI_Work          = (POLCOM.Policy_Seq MODULO 100)
          LL_Renewal       = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0) AND NOT POLCOM.OldSystem
          LL_Proposal      = (POLCOM.Rec_Type = "0")
          LL_Amendment     = (LI_Work > 0) OR (LL_Renewal AND PRODUCT.Long_Term)
          LL_OCAmendment   = no
          LC_Work          = (IF LL_Proposal 
                                 THEN (IF LL_Amendment 
                                          THEN "Policy Amendment" 
                                          ELSE (IF LL_Renewal 
                                                   THEN "Policy Renewal"
                                                   ELSE "New Business Proposal"))
                                 ELSE (IF POLCOM.Rec_Type = "1"
                                          THEN "Most Recent Policy"
                                          ELSE "Policy History"))
          FRAME Dialog-Frame:TITLE = "Print " + LC_Work + " " + (IF POLCOM.OldSystem THEN "(Old System)" ELSE "")
          LL_Work   = no
          LC_Entity = (IF LL_Amendment OR LL_OCAmendment
                        THEN "Endorsement" 
                        ELSE (IF LL_Certificate THEN "Certificate" ELSE "Policy"))
          LL_RICessionOK = yes
          LI_Work = 0
          LL_AmendPremOK = yes.
   IF LL_Amendment AND POLCOM.EndPrem = "" THEN
      LL_AmendPremOK = no.
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product 
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       ASSIGN LI_Work = LI_Work + 1.
       IF CESSION.CessStatus <> "9" THEN
          LL_RICessionOK = no.
   END.
   IF LI_Work = 0 THEN
      LL_RICessionOK = no.

   ASSIGN LL_Allowed = LI_UWLevel >  0 AND
                       (GC_UserDept = PRODUCT.Issue_Unit OR
                        CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit)).

   IF LL_Proposal THEN DO:
      ASSIGN LL_Work = LL_RICessionOK AND
                       LL_AmendPremOK AND
                       (POLCOM.Status_Code = "9" AND
                        LI_UWLevel > 0 AND
                        CAN-FIND(POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                                          AND POLSPCL.RecType   = "P" NO-LOCK) AND
                        (GC_UserDept = PRODUCT.Issue_Unit OR
                         CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit))).
   END.
   IF NOT LL_Allowed THEN DO:
      MESSAGE "You are Not Allowed to Print!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanDocDet Dialog-Frame 
PROCEDURE CleanDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
CLEAN-DOCDET:
DO TRANSACTION
   ON ERROR  UNDO CLEAN-DOCDET, RETURN "ERROR"
   ON ENDKEY UNDO CLEAN-DOCDET, RETURN "ERROR"
   ON STOP   UNDO CLEAN-DOCDET, RETURN "ERROR"
   ON QUIT   UNDO CLEAN-DOCDET, RETURN "ERROR"
   WITH FRAME Dialog-Frame:
   FOR EACH DOCDET WHERE DOCDET.DocType   = DOCPRINT.DocType
                     AND DOCDET.Pol_SerNo = DOCPRINT.Pol_SerNo
                     AND DOCDET.Sub_SerNo = DOCPRINT.Sub_SerNo NO-LOCK:
       FIND B-DOCDET WHERE RECID(B-DOCDET) = RECID(DOCDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-DOCDET THEN DO:
          MESSAGE "Someone else is Printing the Same Policy!" SKIP(1)
                  "Please, Wait then Retry Later." SKIP(1)
             VIEW-AS ALERT-BOX WARNING.
          UNDO CLEAN-DOCDET, RETURN "ERROR".
       END.
       DELETE B-DOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ConfirmPrinting Dialog-Frame 
PROCEDURE ConfirmPrinting :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cMessage  AS CHAR   NO-UNDO.
DEF INPUT PARAMETER cDocType  AS CHAR   NO-UNDO.

DO WITH FRAME Dialog-Frame:
   LL_Work = no.
   MESSAGE "Did you Physically and Successfully" cMessage "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Document was Successfully Printed?"
    UPDATE LL_Work.
   IF LL_Work THEN DO:
      FIND DOCPRINT WHERE DOCPRINT.DocType   = cDocType
                      AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                      AND DOCPRINT.Sub_SerNo = LI_SubSerNo
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE DOCPRINT THEN DO:
         IF DOCPRINT.IsPrinted THEN
            ASSIGN DOCPRINT.ReprintBy = GI_UserNo
                   DOCPRINT.ReprintOn = TODAY
                   DOCPRINT.Reprints  = DOCPRINT.Reprints + 1.
         ELSE
            ASSIGN DOCPRINT.IsPrinted = yes
                   DOCPRINT.PrintedBy = GI_UserNo
                   DOCPRINT.PrintedOn = TODAY.
      END.
      FIND DOCPRINT WHERE DOCPRINT.DocType   = cDocType
                      AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                      AND DOCPRINT.Sub_SerNo = LI_SubSerNo NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDocDet Dialog-Frame 
PROCEDURE CreateDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   FOR EACH T-DOCDET:
       CREATE DOCDET.
       BUFFER-COPY T-DOCDET
                TO   DOCDET.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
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
  DISPLAY LC_Insured LC_Agent LC_GCondRef LL_Accepted LC_User LC_Status 
          LL_Amendment LL_Renewal LL_Proposal LC_Show LD_FCNet LD_FCTotal 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short CURRENCY.Cur_Desc 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Product POLCOM.Policy_No POLCOM.PolicyName 
          POLCOM.Pol_SerNo POLCOM.InsPIN POLCOM.Policy_Seq POLCOM.Agt_Code 
          POLCOM.IntrodAgt POLCOM.Und_Yr POLCOM.Cur_Code POLCOM.Inception 
          POLCOM.Endors_No POLCOM.Expiry POLCOM.EndInception POLCOM.Lang 
          POLCOM.PremFormat POLCOM.Issued POLCOM.Status_Date POLCOM.OldSystem 
      WITH FRAME Dialog-Frame.
  ENABLE POLCOM.Rec_Type LL_Accepted POLCOM.Lang POLCOM.PremFormat B_Close 
         LL_Amendment LL_Renewal LL_Proposal POLCOM.OldSystem LC_Show 
         B_TechSheet B_FLEETBORD 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MotorCards Dialog-Frame 
PROCEDURE MotorCards :
/*------------------------------------------------------------------------------
     Author : Ahmad Mahdi
     Purpose: Prepare A CSV File To Print Motor Vehicle card
------------------------------------------------------------------------------*/
DEF VAR cFilePath   AS CHAR NO-UNDO.
Def VAR cPolicy     AS CHAR NO-UNDO.
Def VAR cInsured    AS CHAR NO-UNDO.
Def VAR lBuff       AS LOG  NO-UNDO.
DEF VAR cBuff       AS CHAR NO-UNDO.
DEF VAR iBuff       AS INT  NO-UNDO.
DEF VAR ii          AS INT  NO-UNDO.

ASSIGN cFilePath  = GC_Dir + GC_UserID + ".CSV".
       cPolicy    = TRIM(Polcom.Product) + "/" + TRIM(STRING(Polcom.Policy_No)) + IF Polcom.Product = "MVA" THEN " (All Risks)" ELSE " (TPL)".
OUTPUT STREAM MV-STREAM TO VALUE(cFilePath).
Find SMAMVI WHERE SMAMVI.Pol_Serno = POLCOM.Pol_Serno NO-LOCK NO-ERROR.
IF NOT AVAILABLE SMAMVI THEN DO:
   MESSAGE "Could Not Find Subject Matter Assured [SMAMVI]" cPolicy SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
Find Persons Where Persons.Pin = POLCOM.PIN No-Lock No-Error.
IF NOT AVAILABLE Persons THEN DO:
   MESSAGE "Could Not Find Persons File [Persons] Pin " POLCOM.PIN SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
Assign cInsured = REPLACE(POLCOM.PolicyName,",","-").
          
EXPORT STREAM MV-STREAM DELIMITER "," 
       cPolicy
       POLCOM.PIN
       cInsured
       BrandName
       PlateNo 
       YearMade
       ChassisNo FORMAT "X(30)" 
       STRING(POLCOM.Inception,"99/99/9999") 
       STRING(POLCOM.Expiry,"99/99/9999").

OUTPUT STREAM MV-STREAM CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenSubQuery Dialog-Frame 
PROCEDURE OpenSubQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   OPEN QUERY SUB-BRW
          FOR EACH SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                            AND SUBFYL.Policy_No = POLCOM.Policy_No NO-LOCK
           BY SUBFYL.Issued DESCENDING.
   DISPLAY SUB-BRW WITH FRAME Dialog-Frame.
   ENABLE  SUB-BRW WITH FRAME Dialog-Frame.
   APPLY "ENTRY" TO SUB-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRINT2FILE Dialog-Frame 
PROCEDURE PRINT2FILE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM LI_POL_SERNO AS INT NO-UNDO.
DEF VAR LL_DOCTOR  AS LOG  NO-UNDO INIT FALSE.
DEF VAR LL_DRUGS   AS LOG  NO-UNDO INIT FALSE.
DEF VAR LL_LAB     AS LOG  NO-UNDO INIT FALSE.
DEF VAR LC_HOLDER  AS CHAR NO-UNDO.
DEF VAR LC_INSURED AS CHAR NO-UNDO.
DEF VAR LC_POLICY  AS CHAR NO-UNDO.
DEF VAR LC_CERT    AS CHAR NO-UNDO.
DEF VAR LC_IPPlan  AS CHAR NO-UNDO.
DEF VAR LC_IPClass AS CHAR NO-UNDO.
DEF VAR LC_OPPlan  AS CHAR NO-UNDO.
DEF VAR LC_OPClass AS CHAR NO-UNDO.
DEF VAR LC_IPlan   AS CHAR NO-UNDO.
DEF VAR LC_IClass  AS CHAR NO-UNDO.
DEF VAR LC_OPlan   AS CHAR NO-UNDO.
DEF VAR LC_OClass  AS CHAR NO-UNDO.
DEF VAR LL_OPCover AS LOG  NO-UNDO.
DEF VAR LC_FILE    AS CHAR NO-UNDO.
DEF VAR LC_EXCL    AS CHAR NO-UNDO.
DEF VAR LD_OPDED   AS DEC  NO-UNDO.
DEF VAR LD_IPDED   AS DEC  NO-UNDO.
DEF VAR LD_EXPIRY  AS DATE NO-UNDO.
DEF VAR LL_OP      AS LOG  NO-UNDO.
DEF VAR LC_OPLIST  AS CHAR NO-UNDO.

DEF BUFFER INSURED FOR PERSONS.

OUTPUT STREAM X-STREAM TO VALUE(GC_DIR + GC_UserID + ".CSV").

FIND POLCOM WHERE POLCOM.POL_SERNO   = LI_POL_SERNO NO-LOCK NO-ERROR.
ASSIGN LC_POLICY = TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO,">>>>>>>>>>9")) /*+ (IF POLCOM.POLICY_SEQ >= 100 THEN "/R" ELSE "")*/.
IF POLCOM.Endors_No <> 0 THEN 
   ASSIGN LC_POLICY = LC_POLICY + " E" + TRIM(STRING(POLCOM.ENDORS_NO,">>>>>>>>>>9")).      

FIND FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product 
                     AND MSMADEP.Policy_No = POLCOM.Pol_SerNo
                     AND MSMADEP.Dep_No    = 0 NO-LOCK NO-ERROR.

IF NOT AVAILABLE MSMADEP THEN RETURN "ERROR".

ASSIGN LC_IPlan    = SUBSTR(MSMADEP.IP_Class,1,1)
       LC_IClass   = SUBSTR(MSMADEP.IP_Class,2,1)
       LC_OPlan    = SUBSTR(MSMADEP.OPCode,1,1)
       LC_OClass   = SUBSTR(MSMADEP.OPCode,2,1)
       LL_OPCover   = (MSMADEP.OP_Cover = "1").

IF MSMADEP.DepName <> "" THEN DO:
   ASSIGN LC_IPPlan    =         ENTRY( 2, MSMADEP.DepName, "|")
          LC_IPClass   =         ENTRY( 3, MSMADEP.DepName, "|")
          LC_OPPlan    =         ENTRY( 8, MSMADEP.DepName, "|")
          LC_OPClass   =         ENTRY( 9, MSMADEP.DepName, "|").
END.

FOR EACH POLATM WHERE POLATM.POL_SERNO   = LI_POL_SERNO NO-LOCK:
    CASE POLATM.Cover:
       WHEN "H-IP"  THEN ASSIGN LD_IPDED = POLATM.Deduct_Pct.
       WHEN "H-OP"  THEN ASSIGN LL_OP = TRUE LL_LAB   = TRUE LD_OPDED = POLATM.Deduct_Pct.
       WHEN "H-DRG" THEN ASSIGN LL_DRUGS = TRUE.
    END.
END.

FOR EACH POLCOM  WHERE POLCOM.POL_SERNO  = LI_POL_SERNO NO-LOCK,
    EACH PRODUCT OF POLCOM                              NO-LOCK,
    EACH MSMADEP WHERE MSMADEP.PRODUCT   = POLCOM.PRODUCT
                   AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO
                   AND MSMADEP.ISCOVERED                NO-LOCK,
    EACH INSURED OF MSMADEP                             NO-LOCK:
    
    IF LL_TPPROD THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.INSPIN NO-LOCK NO-ERROR.
    END. ELSE DO:
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    END. 
    IF NOT AVAILABLE PERSONS THEN NEXT.
       
    IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
       ASSIGN LC_HOLDER = /*PERSONS.PER_TITLE + " " +*/ PERSONS.FirstName.
       IF TRIM(PERSONS.Father) <> "" THEN DO:
          LC_HOLDER = LC_HOLDER + " " + SUBSTR(TRIM(PERSONS.Father),1,1) + ". ". 
       END.
       ELSE LC_HOLDER = LC_HOLDER + " ".
       ASSIGN LC_HOLDER = LC_HOLDER + PERSONS.Family /*+ "(" + TRIM(STRING(PERSONS.PIN,">>>>>>>>>>9")) + ")"*/.
    END.
    ELSE DO:
       ASSIGN LC_HOLDER = /*PERSONS.PER_TITLE + " " + */ PERSONS.FirstName /*+ "(" + TRIM(STRING(PERSONS.PIN,">>>>>>>>>>9")) + ")"*/.
    END.   

    IF INDEX("MF",INSURED.Gender) > 0 THEN DO:
       ASSIGN LC_INSURED = /*INSURED.PER_TITLE + " " +*/ INSURED.FirstName + 
                (IF TRIM(INSURED.Father) <> "" THEN (" " + SUBSTR(TRIM(INSURED.Father),1,1) + ". ") ELSE " ") +
                INSURED.Family.
    END.
    ELSE DO:
       ASSIGN LC_INSURED = /*INSURED.PER_TITLE + " " +*/ INSURED.FirstName.
    END.   

    /*IF LL_TPPROD THEN ASSIGN LC_HOLDER = LC_INSURED.*/
    
    ASSIGN LC_CERT = TRIM(STRING(MSMADEP.CertNo,">>9")).
   
    ASSIGN LC_EXCL = "".
    IF TRIM(MSMADEP.InsNotes) <> "" THEN DO:
       IF INDEX(MSMADEP.InsNotes,CHR(10)) > 0 THEN 
          ASSIGN LC_EXCL = ENTRY(1,MSMADEP.INSNOTES,CHR(10)).
       ELSE LC_EXCL = MSMADEP.InsNotes.
       LC_EXCL = SUBSTRING(LC_EXCL,1,40).
    END.   
    ELSE IF MSMADEP.Exclusions <> "" THEN DO:
       ASSIGN LC_EXCL = REPLACE(SUBSTRING(MSMADEP.Exclusions,1,40),",","-").    
    END.
    LC_OPLIST = (IF LL_LAB THEN "/L" ELSE "") +
                (IF LOOKUP("DRV", MSMADEP.OPCList) > 0 THEN "/DV" ELSE "")   + 
                (IF LOOKUP("DRG", MSMADEP.OPCList) > 0 THEN "/M"  ELSE "")   + 
                (IF LOOKUP("PHS", MSMADEP.OPCList) > 0 THEN "/PHY"  ELSE "") + 
                (IF LOOKUP("DNT", MSMADEP.OPCList) > 0 THEN "/DNT"  ELSE "").
    LD_EXPIRY = POLCOM.EXPIRY.
    IF PRODUCT.TimeOfDay = "2" THEN LD_EXPIRY = LD_EXPIRY - 1.
    
    PUT STREAM X-STREAM  UNFORMATTED 
        REPLACE(LC_HOLDER,",","-") + "," + 
        REPLACE(LC_INSURED,",","-") + "," +
        STRING(MSMADEP.DOB_Year,"9999") + "," +
        LC_POLICY + (IF POLCOM.POLICY_SEQ >= 100 THEN "/R," ELSE ",") +
        TRIM(STRING(INSURED.PIN,">>>>>>>>>9")) + "-" + LC_CERT + (IF MSMADEP.Continuity then "/C" else "") + "," +
        ENTRY(INTEGER(MSMADEP.DepRelation) + 1,"Self,Spouse,Child,Parent,Relative") + "," +
        LC_IPlan + "," +
        "IP-" + REPLACE(TRIM(ENTRY(2,LC_IPPlan,"-")),",","-") + "(" + TRIM(STRING(100 - LD_IPDED,">>9")) + "%)," +
        LC_IClass + "," +
        LC_IPClass + "," +
        STRING(100 - LD_IPDED,">>9") + "%," +
        String(MSMADEP.IP_CNSS,"NSSF/No-NSSF") + "," +
        STRING(POLCOM.Und_Yr,"9999") + "," +
        STRING(PRODUCT.Group_Pol,"GRP/IND") + "," +
        STRING(LD_EXPIRY,"99/99/9999") + "," +
        (IF LL_OP THEN LC_OPlan ELSE "") + "," +
        (IF LL_OP THEN "OP-" + REPLACE(TRIM(ENTRY(2,LC_OPPlan,"-")),",","-") + "(" + TRIM(STRING(100 - LD_OPDED,">>9")) + "%)," ELSE ",") +
        (IF LL_OP THEN STRING(100 - LD_OPDED,">>9") + "%," ELSE ",") + 
        (IF MSMADEP.Continuity then "/C" else "") + "," +
        PRODUCT.Prod_Desc + "," +
        (IF LL_OP THEN LC_OPLIST ELSE "") + "," +
        (IF POLCOM.POLICY_SEQ >= 100 THEN "/R" ELSE "") + "," +
        (IF MSMADEP.JoinDate > (TODAY - 365)  THEN "J" + STRING(MSMADEP.JoinDate,"99/99/9999") ELSE "") + "," + 
        REPLACE(LC_EXCL,",","-") + "," + INSURED.Gender SKIP.
END.

OUTPUT STREAM X-STREAM CLOSE.

FIND POLCOM WHERE POLCOM.POL_SERNO   = LI_POL_SERNO NO-LOCK NO-ERROR.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Print4GLDueFrom Dialog-Frame 
PROCEDURE Print4GLDueFrom :
/*------------------------------------------------------------------------------
  Purpose: 4GL Due From
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   FIND SUBFYL WHERE SUBFYL.Sub_SerNo = LI_RecSubSerno NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SUBFYL THEN RETURN "ERROR".
   FOR EACH T-SUBFYL:
       DELETE T-SUBFYL.
   END.
   CREATE T-SUBFYL.
   BUFFER-COPY   SUBFYL
            TO T-SUBFYL.
   ASSIGN LR_SubFyl = RECID(T-SUBFYL)
          LC_Program  = GetProgram("insur\reports\D-DueFrm.w", GL_Develop)
          LC_FileName = GC_Dir + "DueFrom.Prn".
   RUN VALUE(LC_Program) (LC_FileName, LR_SubFyl).
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintIDCard Dialog-Frame 
PROCEDURE PrintIDCard :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   LL_Work = no.
   MESSAGE "Sure you want to print ID Card(s)?" SKIP(1)
           "         ATTENTION!"  SKIP(1)
           "You MUST Select an ID CARDS PRINTER." SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   IF LL_ExportCard THEN DO:
      ASSIGN LC_Program = GetProgram("insur\reports\IDCard-" + TRIM(POLCOM.Product) + ".p", GL_Develop).
      RUN VALUE(LC_Program) (POLCOM.Pol_SerNo).
      MESSAGE POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No)) "ID Cards were Exported" SKIP(1)
        "to:" GC_Dir + "MDL-Cards.Txt" SKIP(1)
        VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.

   ASSIGN LL_Exists  = yes.
   FIND DOCPRINT WHERE DOCPRINT.DocType  = "ID"
                  AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                  AND DOCPRINT.Sub_SerNo = LI_SubSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE DOCPRINT THEN DO:
      CREATE DOCPRINT.
      ASSIGN DOCPRINT.DocType   = "ID"
             DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
             DOCPRINT.Sub_SerNo = LI_SubSerNo
             DOCPRINT.Product   = POLCOM.Product
             DOCPRINT.CreatedOn = TODAY
             DOCPRINT.DocLang   = POLCOM.Lang
             DOCPRINT.IsPrinted = no
             DOCPRINT.PrintedBy = GI_UserNo
             DOCPRINT.PrintedOn = TODAY
             DOCPRINT.ReprintBy = 0
             DOCPRINT.ReprintOn = ?
             DOCPRINT.Reprints  = 0
             DOCPRINT.WordDoc   = LC_IDCardName
             DOCPRINT.WordHdr   = LC_IDCardName
             LL_Exists = no.
   END.
   ASSIGN LC_Program = GetProgram("insur\reports\Reports" + POLCOM.Lang + ".prl", GL_Develop)
          LC_Report  = LC_IDCardName
          LC_Filter  = "DOCPRINT.DocType = " + '"ID"' +
                       " AND DOCPRINT.Pol_SerNo = " + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>9")) +
                       " AND DOCPRINT.Sub_SerNo = " + TRIM(STRING(LI_SubSerNo,">>>>>>>9")).
   IF (GL_Develop OR GC_UserID = "Nabil" )
      and GC_CODIR <> "MEDGULF" THEN DO:  
      MESSAGE "Library:" LC_Program SKIP
              "Report:"  LC_Report  SKIP
              "Filter:"  LC_Filter. 
   END.
   /* Call Report Engine Here */
   IF GL_NetWork THEN DO: 
      IF GC_CODIR <> "MEDGULF" THEN DO:  
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "ID Card(s)... (You Must Select an ID Card Printer)",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */
      END.
      ELSE DO:
        IF PRODUCT.TemplateCode = "AMI" THEN DO:
       /*  RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "ID Card(s)... (You Must Select an ID Card Printer)",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */  halted by e.bitar on 26/12/2002*/
           RUN MotorCards.
        END.                      
        ELSE DO:
             RUN PRINT2FILE(POLCOM.POL_SERNO).
        END.
      END.                      
   END.
   IF LL_Exists THEN DO:
      IF GL_Network THEN DO:
         RUN ConfirmPrinting ("Print ID Card(s)", "ID").
      END.
   END.
   ELSE DO:
      LL_Work = no.
      IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
         MESSAGE "Would you like to Keep Records on Files" SKIP(1)
                 "    for Testing from Report Builder?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Developer Option..."
          UPDATE LL_WORK.
      END.
      IF NOT LL_WORK THEN DO:
         FIND DOCPRINT WHERE DOCPRINT.DocType   = "ID"
                         AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                         AND DOCPRINT.Sub_SerNo = LI_SubSerNo 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE DOCPRINT THEN DO:
            DELETE DOCPRINT.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPolicy Dialog-Frame 
PROCEDURE PrintPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.
DEF VAR LC_Sar_Code  AS CHAR NO-UNDO.
DEF VAR cOption AS CHAR NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR cHeaderProgram AS CHAR NO-UNDO.

DO WITH FRAME Dialog-Frame:
   MESSAGE "In PrintPolicy...".
   LL_Work = no.
   MESSAGE "Sure you want to" B_PrintPolicy:LABEL "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   ASSIGN LC_Program = GetProgram("insur\SmaPrint.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER PRODUCT, LC_GCondRef,
                          LC_DocType, LI_SubSerNo, 85).
   IF RETURN-VALUE = "" THEN DO:
      ASSIGN LL_Exists = yes
             LC_Lang = (IF POLCOM.Lang = "0" THEN "E" 
                           ELSE (IF POLCOM.Lang = "1" THEN "F" ELSE "A")).
      IF POLCOM.Src_of_Bus = "0" OR LL_TPPROD THEN DO:   /* Direct Business */
         ASSIGN LC_WordHdr = POLCOM.Product + STRING(POLCOM.Str_No,"9999")
                LC_WordDoc = POLCOM.Product + STRING(POLCOM.Str_No,"9999") + LC_Lang.
      END.
      ELSE DO:                              /* Accepted Business */
         ASSIGN LC_WordHdr = "ACCBUS"
                LC_WordDoc = "ACCBUS".
      END.
      FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                      AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                      AND DOCPRINT.Sub_SerNo = LI_SubSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE DOCPRINT THEN DO:
         CREATE DOCPRINT.
         ASSIGN DOCPRINT.DocType   = LC_DocType
                DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                DOCPRINT.Sub_SerNo = LI_SubSerNo
                DOCPRINT.Product   = POLCOM.Product
                DOCPRINT.CreatedOn = TODAY
                DOCPRINT.DocLang   = POLCOM.Lang
                DOCPRINT.IsPrinted = no
                DOCPRINT.PrintedBy = GI_UserNo
                DOCPRINT.PrintedOn = TODAY
                DOCPRINT.ReprintBy = 0
                DOCPRINT.ReprintOn = ?
                DOCPRINT.Reprints  = 0
                DOCPRINT.WordDoc   = LC_WordDoc
                DOCPRINT.WordHdr   = LC_WordHdr
                LL_Exists = no.
      END.
      RUN CleanDocDet.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      RUN CreateDocDet.
      
      /* Construct Library and Report Names */
      IF LC_WordHdr = "ACCBUS" THEN DO:
         ASSIGN LC_Program = GetProgram("insur\reports\AccBus" + POLCOM.Lang + ".prl", GL_Develop)
                LC_Report  = "AccPol".
      END.
      ELSE DO:
         IF PRODUCT.SAR_Code = "" OR
            NUM-ENTRIES(PRODUCT.SAR_Code,"|") <> 2 THEN DO:
            ASSIGN LC_Program = GetProgram("insur\reports\Reports" + POLCOM.Lang + ".prl", GL_Develop)
                   LC_Report  = "GenPolicy".
         END.
         ELSE DO:
            ASSIGN LC_Report  = ENTRY(2,PRODUCT.SAR_Code,"|").
            IF PRODUCT.Br_Code = "M" AND LL_FleetPolicy then
               ASSIGN LC_Report = "FleetMemberPolicy".
            IF PRODUCT.Br_Code = "M" AND LL_MainFleet then 
               ASSIGN LC_Report = "FleetMainPolicy".
            ASSIGN LC_Work    = "insur\reports\" + ENTRY(1,PRODUCT.SAR_Code,"|") + POLCOM.Lang + ".prl"
                   LC_Program = GetProgram(LC_Work, GL_Develop).
/*                   LC_Report  = ENTRY(2,PRODUCT.SAR_Code,"|"). */
         END.    
      END.
      ASSIGN LC_Filter  = "DOCPRINT.DocType = " + '"' + LC_DocType + '"' +
                          " AND DOCPRINT.Pol_SerNo = " + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>9")) +
                          " AND DOCPRINT.Sub_SerNo = " + TRIM(STRING(LI_SubSerNo,">>>>>>>9")).
      IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
         MESSAGE "Library:" LC_Program SKIP
                 "Report:"  LC_Report  SKIP
                 "Filter:"  LC_Filter. 
      END.
      /* Call Report Engine Here */
      IF GL_NetWork THEN DO: 
         cOption = "2".
         IF GC_CoDir = "ADIR" THEN DO:
            cOption = "1".
         END.
         IF GC_CoDir = "MDGSA" THEN DO:
            cOption = "1".
            RUN util\InpRadio.w ("23",
                                 "Select Printing Option...",
                                 "Exclude Header Page,Include Header Page,Print Header Only,Cancel|1,2,3,4",
                                 "a) Exclude Header Page when yo're Printing a DRAFT Copy," + CHR(10) +
                                 "b) Include Header Page when you're Printing the FINAL Copy," + CHR(10) +
                                 "c) Print Header Page Only in case you've missed printing it with the FINAL Copy." + CHR(10) + CHR(10) +
                                 "Make sure to Select the Proper Printer depending on your Printing Option.",
                                 INPUT-OUTPUT cOption,
                                 INPUT-OUTPUT LL_Work).
            IF LL_Work OR
               cOption = "4" THEN RETURN "ERROR".
         END.
         CASE cOption:
              WHEN "1" THEN DO:
                  RUN util\R-Print.w (LC_Program,    /* Library Name */
                                      LC_Report,     /* Report Name */
                                      "Policy/Endorsement Printing...",
                                      "O",           /* Override Filter */
                                      LC_Filter,     /* Filter */
                                      "",            /* Parameters */
                                      0).            /* #Copies */
              END.
              WHEN "2" THEN DO:
                  cHeaderProgram = GetProgram("insur\reports\FirstPages.prl", GL_Develop).
                  RUN util\R-Print.w (cHeaderProgram,    /* Library Name */
                                      LC_Report,     /* Report Name */
                                      "Policy/Endorsement HEADER PAGE Printing...",
                                      "O",           /* Override Filter */
                                      LC_Filter,     /* Filter */
                                      "",            /* Parameters */
                                      0).            /* #Copies */
                  RUN util\R-Print.w (LC_Program,    /* Library Name */
                                      LC_Report,     /* Report Name */
                                      "Policy/Endorsement Printing...",
                                      "O",           /* Override Filter */
                                      LC_Filter,     /* Filter */
                                      "",            /* Parameters */
                                      0).            /* #Copies */
              END.
              WHEN "3" THEN DO:
                  cHeaderProgram = GetProgram("insur\reports\FirstPages.prl", GL_Develop).
                  RUN util\R-Print.w (cHeaderProgram,    /* Library Name */
                                      LC_Report,     /* Report Name */
                                      "Policy/Endorsement HEADER PAGE Printing...",
                                      "O",           /* Override Filter */
                                      LC_Filter,     /* Filter */
                                      "",            /* Parameters */
                                      0).            /* #Copies */
              END.
         END CASE.
      END.
      IF LC_DocType = "00" OR 
         LL_Exists = no THEN DO:  /* DELETE OFFER */
         LL_Work = no.
         IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
            MESSAGE "Would you like to Keep Records on Files" SKIP(1)
                    "    for Testing from Report Builder?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Developer Option..."
             UPDATE LL_WORK.
         END.
         IF NOT LL_WORK THEN DO:
            FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                            AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                            AND DOCPRINT.Sub_SerNo = LI_SubSerNo 
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF AVAILABLE DOCPRINT THEN DO:
               RUN CleanDocDet.
               DELETE DOCPRINT.
            END.
         END.
      END.
      ELSE DO:
         IF LL_Exists AND 
            GL_Network THEN DO:
            RUN ConfirmPrinting (B_PrintPolicy:LABEL, LC_DocType).
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRBDueFrom Dialog-Frame 
PROCEDURE PrintRBDueFrom :
/*------------------------------------------------------------------------------
  Purpose: REPORT-BUILDER Due From
------------------------------------------------------------------------------*/
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.
DEF VAR cScheduleLst AS CHAR NO-UNDO.
DEF VAR cScheduleDesc AS CHAR NO-UNDO.

DO WITH FRAME Dialog-Frame:
   IF NOT AVAILABLE SUBFYL THEN RETURN "ERROR".
   FIND C-POLCOM WHERE C-POLCOM.Pol_SerNo = LI_PolSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE C-POLCOM THEN RETURN "ERROR".
   ASSIGN LL_Exists = yes
          LC_Lang = (IF C-POLCOM.Lang = "0" THEN "E" 
                        ELSE (IF C-POLCOM.Lang = "1" THEN "F" ELSE "A")).
   IF POLCOM.Src_of_Bus = "0" OR LL_TPPROD THEN DO:   /* Direct Business */
      ASSIGN LC_WordHdr = C-POLCOM.Product + STRING(C-POLCOM.Str_No,"9999")
             LC_WordDoc = C-POLCOM.Product + STRING(C-POLCOM.Str_No,"9999") + LC_Lang.
   END.
   ELSE DO:                              /* Accepted Business */
      ASSIGN LC_WordHdr = "ACCBUS"
             LC_WordDoc = "ACCBUS".
   END.
   ASSIGN cScheduleLst = C-POLCOM.PaymentSchedule.
   IF AVAILABLE PRODUCT AND PRODUCT.Group_Pol THEN DO:
      FIND groups WHERE GROUPS.Grp_SerNo = C-POLCOM.Proposal NO-LOCK NO-ERROR.
      IF AVAILABLE groups  THEN ASSIGN cScheduleLst = GROUPS.PaymentSchedule.
   END.
   {insur\GetPolicyIssued.i}
   RUN insur\GetPaySchDesc.p (cScheduleLst, dPolIssueDate, SUBFYL.Issued, 
                              OUTPUT cScheduleDesc).
   FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                   AND DOCPRINT.Pol_SerNo = C-POLCOM.Pol_SerNo
                   AND DOCPRINT.Sub_SerNo = SUBFYL.Sub_SerNo /* NO-LOCK */ NO-ERROR.
   IF NOT AVAILABLE DOCPRINT THEN DO:
      CREATE DOCPRINT.
      ASSIGN DOCPRINT.DocType   = LC_DocType
             DOCPRINT.Pol_SerNo = C-POLCOM.Pol_SerNo
             DOCPRINT.Sub_SerNo = SUBFYL.Sub_SerNo
             DOCPRINT.Product   = C-POLCOM.Product
             DOCPRINT.CreatedOn = TODAY
             DOCPRINT.DocLang   = C-POLCOM.Lang
             DOCPRINT.IsPrinted = no
             DOCPRINT.PrintedBy = GI_UserNo
             DOCPRINT.PrintedOn = TODAY
             DOCPRINT.ReprintBy = 0
             DOCPRINT.ReprintOn = ?
             DOCPRINT.Reprints  = 0
             DOCPRINT.WordDoc   = LC_WordDoc
             DOCPRINT.WordHdr   = LC_WordHdr
             DOCPRINT.Data1     = cScheduleDesc
             LL_Exists = no.
   END.
   DOCPRINT.Data1 = cScheduleDesc.
   /* MESSAGE cScheduleLst SKIP cScheduleDesc. */
   /* Construct Library and Report Names */
   ASSIGN LC_Program = GetProgram("insur\reports\Reports0.prl", GL_Develop)
          LC_Report  = "DueFrom".
          LC_Filter  = "DOCPRINT.DocType = " + '"' + LC_DocType + '"' +
                       " AND DOCPRINT.Pol_SerNo = " + TRIM(STRING(C-POLCOM.Pol_SerNo,">>>>>>>9")) +
                       " AND DOCPRINT.Sub_SerNo = " + TRIM(STRING(SUBFYL.Sub_SerNo,">>>>>>>9")).
   IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
      MESSAGE "Library:" LC_Program SKIP
              "Report:"  LC_Report  SKIP
              "Filter:"  LC_Filter. 
   END.
   /* Call Report Engine Here */
   IF GL_NetWork THEN DO: 
      RUN util\R-Print.w (LC_Program,    /* Library Name */
                          LC_Report,     /* Report Name */
                          "Due From/To Printing...",
                          "O",           /* Override Filter */
                          LC_Filter,     /* Filter */
                          "",            /* Parameters */
                          0).            /* #Copies */

      FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                      AND DOCPRINT.Pol_SerNo = C-POLCOM.Pol_SerNo
                      AND DOCPRINT.Sub_SerNo = SUBFYL.Sub_SerNo NO-ERROR.
      IF AVAILABLE DOCPRINT THEN DO:
         DELETE DOCPRINT.
      END. 
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReceipt Dialog-Frame 
PROCEDURE PrintReceipt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   FIND SUBFYL WHERE SUBFYL.Sub_SerNo = LI_RecSubSerno NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SUBFYL THEN RETURN "ERROR".
   FOR EACH T-SUBFYL:
       DELETE T-SUBFYL.
   END.
   CREATE T-SUBFYL.
   BUFFER-COPY   SUBFYL
            TO T-SUBFYL.
   ASSIGN LR_SubFyl = RECID(T-SUBFYL)
          LC_Program  = GetProgram("insur\reports\D-Rceipt.w", GL_Develop)
          LC_FileName = GC_Dir + "PrmRecpt.Prn".
   RUN VALUE(LC_Program) (LC_FileName, LR_SubFyl).
   RUN util\ViewFilD.w (LC_FileName).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRInvoice Dialog-Frame 
PROCEDURE PrintRInvoice :
/*------------------------------------------------------------------------------
  Purpose: REPORT-BUILDER Invoice (MEDGULF)
------------------------------------------------------------------------------*/
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LL_Exists = yes
          LC_Lang = (IF POLCOM.Lang = "0" THEN "E" 
                        ELSE (IF POLCOM.Lang = "1" THEN "F" ELSE "A")).
   IF POLCOM.Src_of_Bus = "0" OR LL_TPPROD THEN DO:   /* Direct Business */
      ASSIGN LC_WordHdr = POLCOM.Product + STRING(POLCOM.Str_No,"9999")
             LC_WordDoc = POLCOM.Product + STRING(POLCOM.Str_No,"9999") + LC_Lang.
   END.
   ELSE DO:                              /* Accepted Business */
      ASSIGN LC_WordHdr = "ACCBUS"
             LC_WordDoc = "ACCBUS".
   END.
   FIND DOCPRINT WHERE DOCPRINT.DocType   = LC_DocType
                   AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                   AND DOCPRINT.Sub_SerNo = LI_SubSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE DOCPRINT THEN DO:
      CREATE DOCPRINT.
      ASSIGN DOCPRINT.DocType   = LC_DocType
             DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
             DOCPRINT.Sub_SerNo = LI_SubSerNo
             DOCPRINT.Product   = POLCOM.Product
             DOCPRINT.CreatedOn = TODAY
             DOCPRINT.DocLang   = POLCOM.Lang
             DOCPRINT.IsPrinted = no
             DOCPRINT.PrintedBy = GI_UserNo
             DOCPRINT.PrintedOn = TODAY
             DOCPRINT.ReprintBy = 0
             DOCPRINT.ReprintOn = ?
             DOCPRINT.Reprints  = 0
             DOCPRINT.WordDoc   = LC_WordDoc
             DOCPRINT.WordHdr   = LC_WordHdr
             LL_Exists = no.
   END.

   /* Construct Library and Report Names */
   ASSIGN LC_Program = GetProgram("insur\reports\Reports0.prl", GL_Develop)
          LC_Report  = "InvoiceNew".
          LC_Filter  = "DOCPRINT.DocType = " + '"' + LC_DocType + '"' +
                       " AND DOCPRINT.Pol_SerNo = " + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>9")) +
                       " AND DOCPRINT.Sub_SerNo = " + TRIM(STRING(LI_SubSerNo,">>>>>>>9")).
   IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
      MESSAGE "Library:" LC_Program SKIP
              "Report:"  LC_Report  SKIP
              "Filter:"  LC_Filter. 
   END.
   /* Call Report Engine Here */
   IF GL_NetWork THEN DO: 
      RUN util\R-Print.w (LC_Program,    /* Library Name */
                          LC_Report,     /* Report Name */
                          "Policy/Endorsement Printing...",
                          "O",           /* Override Filter */
                          LC_Filter,     /* Filter */
                          "",            /* Parameters */
                          0).            /* #Copies */
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRISlip Dialog-Frame 
PROCEDURE PrintRISlip :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.
DEF VAR LC_Param     AS CHAR NO-UNDO.
DEF VAR LC_Covers    AS CHAR NO-UNDO.
DEF VAR LC_CvrList   AS CHAR NO-UNDO.
DEF VAR LD_SAR       AS DEC  NO-UNDO.
DEF VAR LD_Prm       AS DEC  NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.
DEF VAR LI_RISubSerNo AS INT NO-UNDO.
DEF VAR LI_PolYear   AS INT  NO-UNDO.
DEF VAR LI_AmdNo     AS INT  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   LL_Work = no.
   MESSAGE "Sure you want to" B_RISlip:TOOLTIP "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   ASSIGN LC_Program = GetProgram("insur\reports\Reports" + POLCOM.Lang + ".prl", GL_Develop)
          LC_Report  = "Facultative_Reinsurance"
          LL_Exists  = yes
          LC_Param   = ""
          LC_Covers  = ""
          LC_CvrList = "".
   IF POLCOM.Status_Code = "C" THEN DO:
      LI_RISubSerNo = LI_CancSubSerNo.
   END.
   ELSE DO:
      FIND LAST SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                         AND SUBFYL.Policy_No = POLCOM.Policy_No
                         AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo
                         AND SUBFYL.FC_Net   <> 0 
                         AND SUBFYL.Issued    = LD_FacDate NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SUBFYL THEN DO:
         FIND LAST SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                            AND SUBFYL.Policy_No = POLCOM.Policy_No
                            AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo
                            AND SUBFYL.Sub_Type <= "3"
                            AND SUBFYL.Issued    = LD_FacDate USE-INDEX SUBFYL NO-LOCK NO-ERROR.
         IF NOT AVAILABLE SUBFYL THEN
            LI_RISubSerNo = ?.
         ELSE
            LI_RISubSerNo = SUBFYL.Sub_SerNo.
      END.
      ELSE DO:
         LI_RISubSerNo = SUBFYL.Sub_SerNo.
      END.
   END.
   FIND SUBFYL WHERE SUBFYL.Sub_SerNo = LI_RISubSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SUBFYL THEN DO:
      MESSAGE "Could Not Find Subscription Record!" SKIP(1)
              "Opeartion is Aborted!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   RUN insur\GetRISar.p (BUFFER POLCOM, BUFFER SUBFYL,
                         OUTPUT LD_Prm,
                         OUTPUT LD_SAR).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".

   /* OLD Version ****
   ASSIGN LD_Prem = SUBFYL.FC_Net.
   FOR EACH POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK,
       EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                       AND PRODTMPL.Str_No  = POLCOM.Str_No
                       AND PRODTMPL.Cover   = POLATM.Cover 
                       AND PRODTMPL.SAR_Formula = "0" NO-LOCK:
       LD_SAR = LD_SAR + POLATM.SI_Amt.
   END.
   ****** */
   DO:
      FIND DOCPRINT WHERE DOCPRINT.DocType   = "02"
                      AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                      AND DOCPRINT.Sub_SerNo = LI_RISubSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE DOCPRINT THEN DO:
         CREATE DOCPRINT.
         ASSIGN DOCPRINT.DocType   = "02"
                DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                DOCPRINT.Sub_SerNo = LI_RISubSerNo
                DOCPRINT.Product   = POLCOM.Product
                DOCPRINT.CreatedOn = TODAY
                DOCPRINT.DocLang   = "0"
                DOCPRINT.IsPrinted = no
                DOCPRINT.PrintedBy = GI_UserNo
                DOCPRINT.PrintedOn = TODAY
                DOCPRINT.ReprintBy = 0
                DOCPRINT.ReprintOn = ?
                DOCPRINT.Reprints  = 0
                DOCPRINT.WordDoc   = "FACPLAC"
                DOCPRINT.WordHdr   = "FACPLAC;" + TRIM(STRING(LD_SAR,">>>>>>>>>>>9.99")) + ";" +
                                                  TRIM(STRING(LD_Prm,"->>>>>>>>>>>9.99")).
                LL_Exists = no.
      END.
      ELSE DO:
         FIND DOCPRINT WHERE DOCPRINT.DocType   = "02"
                         AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                         AND DOCPRINT.Sub_SerNo = LI_RISubSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE DOCPRINT THEN UNDO, RETURN "ERROR".
         ASSIGN DOCPRINT.WordHdr   = "FACPLAC;" + TRIM(STRING(LD_SAR,">>>>>>>>>>>9.99")) + ";" +
                                                  TRIM(STRING(LD_Prm,"->>>>>>>>>>>9.99")).
         FIND DOCPRINT WHERE DOCPRINT.DocType   = "02"
                         AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                         AND DOCPRINT.Sub_SerNo = LI_RISubSerNo NO-LOCK NO-ERROR.
      END.
      ASSIGN LC_Filter  = "DOCPRINT.DocType = " + '"02"' +
                          " AND DOCPRINT.Pol_SerNo = " + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>9")) +
                          " AND DOCPRINT.Sub_SerNo = " + TRIM(STRING(LI_RISubSerNo,">>>>>>>9")) +
                          (IF POLCOM.STATUS_CODE = "C" THEN " AND FACESS.Csign = 3 " else "") +
                          (IF NOT LL_ALLRISlips
                             THEN " AND FACESS.PIN = " + TRIM(STRING(FACESS.PIN,">>>>>>>9"))
                             ELSE "").
                          
      IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
         MESSAGE "Library:" LC_Program SKIP
                 "Report:"  LC_Report  SKIP
                 "Filter:"  LC_Filter  SKIP
                 "Param.:"  LC_Param.
      END.
      /* Call Report Engine Here */
      IF GL_NetWork THEN DO: 
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "ALL Facultative R/I Slips...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             LC_Param,      /* Parameters */
                             0).            /* #Copies */
      END.
      IF LI_RISubSerNo = 0 OR
         LL_Exists = no THEN DO:  /* DELETE OFFER */
         IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
            LL_Work = no.
            MESSAGE "Would you like to Keep Records on Files" SKIP(1)
                    "    for Testing from Report Builder?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Developer Option..."
             UPDATE LL_WORK.
            IF NOT LL_WORK THEN DO:
               FIND DOCPRINT WHERE DOCPRINT.DocType  = "02"
                               AND DOCPRINT.Pol_SerNo = POLCOM.Pol_SerNo
                               AND DOCPRINT.Sub_SerNo = LI_RISubSerNo
                             EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
               IF AVAILABLE DOCPRINT THEN 
                  DELETE DOCPRINT.
            END.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Dialog-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LD_FCNet = 0 
          LD_FCTotal = 0
          LI_SubSerNo = 0
          LI_CancSubSerNo = 0
          LR_CancSubFyl   = ?.
   IF LL_Proposal THEN DO:
      ASSIGN LI_SubSerNo = 0
             B_PrintPolicy:LABEL = (IF LL_TPPROD OR POLCOM.Src_of_Bus = "0"
                                       THEN "Print Offer"
                                       ELSE "Print Cover Note Offer")
             LL_NoPrint  = yes
             LD_IssuedOn = POLCOM.Status_Date
             LC_DocType  = "00". /* Offer */
      DISABLE LC_Show WITH FRAME Dialog-Frame.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "P" NO-LOCK NO-ERROR.
      IF AVAILABLE POLSPCL THEN DO:
         ASSIGN LL_NoPrint = no
                LD_FCNet   = DECIMAL(ENTRY( 1, POLSPCL.Details, "|"))
                LD_FCTotal = DECIMAL(ENTRY( 9, POLSPCL.Details, "|")).
      END.
   END.
   ELSE DO:
      ASSIGN LI_SubSerNo  = 0
             LC_DocType   = "01". /* Policy/Amendment */
      FIND FIRST SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                          AND SUBFYL.Policy_No = POLCOM.Policy_No
                          AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo
                          AND SUBFYL.Endors_No = POLCOM.Endors_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SUBFYL THEN DO:
         MESSAGE "Could Not Find Subscription Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      ELSE DO:
         CREATE T-SUBFYL.
         BUFFER-COPY   SUBFYL
                  TO T-SUBFYL.
         ASSIGN LD_FCNet    = SUBFYL.FC_Net 
                LD_FCTotal  = SUBFYL.FC_Total
                LD_IssuedOn = SUBFYL.Issued
                B_PrintPolicy:LABEL = (IF LL_Amendment 
                                          THEN "Print Amendment"
                                          ELSE (IF LL_Renewal 
                                                   THEN "Print Renewal"
                                                   ELSE "Print Policy"))
                LI_SubSerNo = SUBFYL.Sub_SerNo.
      END.
   END.
   IF POLCOM.Status_Code = "C" THEN DO:
      ASSIGN LD_CancFCNet = 0 
             LD_CancFCTotal = 0.
      FIND LAST SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                         AND SUBFYL.Policy_No = POLCOM.Policy_No
                         AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo
                         AND (SUBFYL.Sub_Type  = "6" OR
                              SUBFYL.Sub_Type  = "7") 
                         AND SUBFYL.Inception = POLCOM.Status_Date
                          NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SUBFYL THEN DO:
         FIND LAST SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                            AND SUBFYL.Policy_No = POLCOM.Policy_No
                            AND SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo
                            AND SUBFYL.Inception = POLCOM.Status_Date
                            AND SUBFYL.FC_Net   <= 0 NO-LOCK NO-ERROR.
         IF AVAILABLE SUBFYL THEN DO:
            ASSIGN LD_CancFCNet    = SUBFYL.FC_Net 
                   LD_CancFCTotal  = SUBFYL.FC_Total
                   LC_DocType      = "11"
                   LI_CancSubSerNo = SUBFYL.Sub_SerNo
                   LR_CancSubFyl   = RECID(SUBFYL)
                   LD_IssuedOn     = SUBFYL.Issued.
         END.
         ELSE DO:
            ASSIGN LD_CancFCNet    = 0
                   LD_CancFCTotal  = 0
                   LC_DocType      = "11"
                   LI_CancSubSerNo = 0
                   LR_CancSubFyl   = ?.
         END.
         ENABLE B_Cancellation WHEN LL_CanPrint.
      END.
      ELSE DO:
         ASSIGN LD_CancFCNet    = SUBFYL.FC_Net 
                LD_CancFCTotal  = SUBFYL.FC_Total
                LC_DocType      = "11"
                LI_CancSubSerNo = SUBFYL.Sub_SerNo
                LR_CancSubFyl   = RECID(SUBFYL)
                LD_IssuedOn     = SUBFYL.Issued.
         ENABLE B_Cancellation WHEN LL_CanPrint.
      END.
      DISPLAY {&LIST-6}.
   END.
   IF CAN-FIND (FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                               AND FACESS.CSign < 4 NO-LOCK) THEN DO:
      OPEN QUERY FAC-BRW
             FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_Serno 
                               AND FACESS.CSign <= 3 /*
                               AND FACESS.StatusDate = LD_IssuedOn */ NO-LOCK,
                 EACH PERSONS OF FACESS NO-LOCK
                   BY FACESS.StatusDate DESCENDING
                   BY FACESS.PIN.
      LC_Show = "2".
      DISPLAY {&LIST-4} LC_Show.
      ENABLE FAC-BRW LC_Show WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      LC_Show = "1".
      DISPLAY LC_Show.
      DISABLE LC_Show WITH FRAME Dialog-Frame.
      RUN OpenSubQuery.
   END.
   IF NOT LL_TPPROD AND POLCOM.Src_of_Bus = "1" THEN DO:
      ASSIGN B_PrintPolicy:LABEL = (IF LL_Proposal 
                                       THEN "Print Cover Note Offer"
                                       ELSE "Print Cover Note").
      DISPLAY {&LIST-5}.
   END.
   ELSE DO:
      FIND CODES WHERE CODES.Tbl_Name = "_ID-CARDS"
                   AND CODES.Code     = POLCOM.Product NO-LOCK NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         ENABLE B_IDCard.
         ASSIGN LC_IDCardName = ENTRY(1, CODES.Eng_Short)
                LL_IDCardAmnd = (ENTRY(2, CODES.Eng_Short) = "A")
                LL_ExportCard = (ENTRY(1,CODES.Frn_Short) = "Export").
      END.
   END.

   ENABLE  B_PrintPolicy .
   DISABLE B_DueFrom B_Receipt B_FleetBord.
    
   DISPLAY LD_FCNet LD_FCTotal.
   ENABLE B_TechSheet WHEN LL_Allowed.
   IF LL_NoPrint OR NOT LL_CanPrint THEN
      DISABLE B_PrintPolicy  B_DueFrom  B_Receipt  B_IDCard
              B_RISlip    B_Cancellation.
   IF LL_MainFleet THEN
      ENABLE B_FleetBord.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

