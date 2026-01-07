&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-FLEETPOL FOR FLEETPOL.
DEFINE BUFFER B-PRODSTR FOR PRODSTR.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\FleetPol.w
  Description: Fleet Policy Definition
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}


/* Parameters Definitions ---                                           */
&SCOPED-DEFINE MODULE           FLEETPOL

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF INPUT PARAMETER PC_Action AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_Action AS CHAR INIT "EDIT" NO-UNDO.
FIND FIRST POLCOM WHERE POLCOM.Rec_Type = "1" 
                    AND POLCOM.Product = "MFA" NO-LOCK.
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
{incl\UIBisRun.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR LI_Work AS INT NO-UNDO.
DEF VAR LL_Add AS LOG NO-UNDO.
DEF VAR LL_Edit AS LOG NO-UNDO.
DEF VAR LL_Editing AS LOG NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.
DEF VAR cProdStr AS CHAR NO-UNDO.
DEF VAR cProdKey AS CHAR NO-UNDO.
DEF VAR LR_PolRecID AS RECID NO-UNDO.
DEF VAR LL_ShortPerDays AS LOG NO-UNDO.

DEFINE TEMP-TABLE T-SHORT
  FIELD IRec AS INT FORMAT ">9"
  FIELD LessThan AS INT COLUMN-LABEL " if #days! less than" FORMAT ">>>9"
  FIELD ApplyNbr AS INT COLUMN-LABEL " Apply!#days" FORMAT ">>9"
  FIELD ApplyPct AS DEC COLUMN-LABEL " Apply! %(Prem)" FORMAT ">>9 %"
  FIELD NegNbr AS INT COLUMN-LABEL " Apply!#days" FORMAT ">>9"
  FIELD NegPct AS DEC COLUMN-LABEL " Apply! %(Prem)" FORMAT ">>9 %"
  INDEX T-SHORT iRec.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FLEETPOL T-SHORT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW FLEETPOL.FleetSeq ~
FLEETPOL.EffectiveDate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FLEETPOL ~
      WHERE FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FLEETPOL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FLEETPOL


/* Definitions for BROWSE PER-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-PER-BRW T-SHORT.LessThan T-SHORT.ApplyNbr T-SHORT.ApplyPct T-SHORT.NegNbr T-SHORT.NegPct   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PER-BRW T-SHORT.ApplyNbr  T-SHORT.ApplyPct  T-SHORT.NegNbr  T-SHORT.NegPct   
&Scoped-define FIELD-PAIRS-IN-QUERY-PER-BRW~
 ~{&FP1}ApplyNbr ~{&FP2}ApplyNbr ~{&FP3}~
 ~{&FP1}ApplyPct ~{&FP2}ApplyPct ~{&FP3}~
 ~{&FP1}NegNbr ~{&FP2}NegNbr ~{&FP3}~
 ~{&FP1}NegPct ~{&FP2}NegPct ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-PER-BRW T-SHORT
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-PER-BRW T-SHORT
&Scoped-define SELF-NAME PER-BRW
&Scoped-define OPEN-QUERY-PER-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-SHORT.
&Scoped-define TABLES-IN-QUERY-PER-BRW T-SHORT
&Scoped-define FIRST-TABLE-IN-QUERY-PER-BRW T-SHORT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-PER-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS MAIN-BRW Bn_Close cHelp 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type FLEETPOL.ForceNbrCopies ~
PRODUCT.Prod_Desc POLCOM.Pol_SerNo POLCOM.Product POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.PolicyName POLCOM.Inception POLCOM.Expiry 
&Scoped-Define DISPLAYED-OBJECTS cHelp 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 FLEETPOL.EffectiveDate FLEETPOL.ForceNbrCopies ~
FLEETPOL.SameExpiry FLEETPOL.SameUndYear FLEETPOL.SameRIDist ~
FLEETPOL.SamePolicyHolder FLEETPOL.CopyUDFSCond FLEETPOL.ShortPeriod ~
FLEETPOL.PremFormat FLEETPOL.CopyUDFSClauses FLEETPOL.SameCurrency ~
FLEETPOL.CopyUDFExclusions FLEETPOL.SameAgent FLEETPOL.SameCommission ~
FLEETPOL.CopyPaymentNotes FLEETPOL.SameIntroducer FLEETPOL.PrintingMode ~
FLEETPOL.CopyMedicalNotes FLEETPOL.SameIntCom FLEETPOL.CopyUWNotes ~
FLEETPOL.SameCollector FLEETPOL.CopySpcNotes FLEETPOL.SamePayFrq ~
FLEETPOL.CopyBeneficiary FLEETPOL.SamePayMode FLEETPOL.Bordereau ~
FLEETPOL.WhoPays FLEETPOL.SamePolicyCost FLEETPOL.SameCharges ~
FLEETPOL.SameRounding 
&Scoped-define List-4 Bn_IssueStrategy Bn_UWStrategy 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Cancel 
     LABEL "Cancel" 
     SIZE 12 BY 1.14.

DEFINE BUTTON Bn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "OK" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_IssueStrategy 
     LABEL "Issuing Strategy ..." 
     SIZE 28.8 BY 1.14.

DEFINE BUTTON Bn_Save 
     LABEL "Save" 
     SIZE 12 BY 1.14.

DEFINE BUTTON Bn_UWStrategy 
     LABEL "Underwriting Strategy ..." 
     SIZE 28.8 BY 1.14.

DEFINE VARIABLE cHelp AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 44.8 BY 6.48
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cNotesHdr AS CHARACTER FORMAT " X(256)":U INITIAL " Notes" 
      VIEW-AS TEXT 
     SIZE 7.2 BY .62 NO-UNDO.

DEFINE VARIABLE cPrmHdr AS CHARACTER FORMAT " X(256)":U INITIAL " Premium" 
      VIEW-AS TEXT 
     SIZE 9 BY .62 NO-UNDO.

DEFINE VARIABLE cPrmHdr1 AS CHARACTER FORMAT " X(256)":U INITIAL " Policy" 
      VIEW-AS TEXT 
     SIZE 7.2 BY .62 NO-UNDO.

DEFINE VARIABLE cPrmHdr2 AS CHARACTER FORMAT " X(256)":U INITIAL " Bordereau" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62 NO-UNDO.

DEFINE VARIABLE cWhoPays AS CHARACTER FORMAT " X(256)":U INITIAL "Who Pays" 
      VIEW-AS TEXT 
     SIZE 11.6 BY .62 NO-UNDO.

DEFINE VARIABLE Per-Header AS CHARACTER FORMAT " X(256)":U INITIAL " Positive Premiums" 
     LABEL "For" 
      VIEW-AS TEXT 
     SIZE 19 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE Per-Header1 AS CHARACTER FORMAT "X(256)":U INITIAL " Negative Premiums" 
      VIEW-AS TEXT 
     SIZE 19.4 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE RECTANGLE RECT-79
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 45.8 BY 1.57.

DEFINE RECTANGLE RECT-80
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.4 BY 16.48.

DEFINE RECTANGLE RECT-81
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.4 BY 9.91.

DEFINE RECTANGLE RECT-82
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 53.4 BY 5.86.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.4 BY 4.38.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.8 BY 13.43.

DEFINE RECTANGLE RECT-85
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.8 BY 4.38.

DEFINE RECTANGLE RECT-86
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.6 BY 2.24.

DEFINE RECTANGLE RECT-87
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 92.8 BY 2.24.

DEFINE RECTANGLE RECT-88
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.2 BY 4.81.

DEFINE RECTANGLE RECT-89
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 29.4 BY 6.62.

DEFINE RECTANGLE RECT-90
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.2 BY 9.91.

DEFINE RECTANGLE RECT-95
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.2 BY 9.91.

DEFINE RECTANGLE RECT-96
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.2 BY 3.76.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      FLEETPOL SCROLLING.

DEFINE QUERY PER-BRW FOR 
      T-SHORT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      FLEETPOL.FleetSeq COLUMN-LABEL "Seq#"
      FLEETPOL.EffectiveDate COLUMN-LABEL "Effective date"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 24 BY 4.95
         BGCOLOR 15 FGCOLOR 1 .

DEFINE BROWSE PER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PER-BRW MAIN-FRAME _FREEFORM
  QUERY PER-BRW DISPLAY
      T-SHORT.LessThan
      T-SHORT.ApplyNbr COLUMN-FGCOLOR 9
      T-SHORT.ApplyPct COLUMN-FGCOLOR 9
      T-SHORT.NegNbr   COLUMN-FGCOLOR 12
      T-SHORT.NegPct   COLUMN-FGCOLOR 12
ENABLE
   T-SHORT.ApplyNbr
   T-SHORT.ApplyPct
   T-SHORT.NegNbr
   T-SHORT.NegPct
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 53.4 BY 12.05
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 3.86 COL 2
     POLCOM.Rec_Type AT ROW 3.91 COL 81.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.8 BY 3.57
          FGCOLOR 4 
     FLEETPOL.EffectiveDate AT ROW 4.05 COL 41.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Effective date"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          FGCOLOR 1 FONT 8
     FLEETPOL.Nbr_Copies AT ROW 5.24 COL 48.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.6 BY 1
          FGCOLOR 1 FONT 8
     Bn_IssueStrategy AT ROW 5.29 COL 96.2
     FLEETPOL.ForceNbrCopies AT ROW 5.38 COL 29.4
          LABEL "Force #Copies to:"
          VIEW-AS TOGGLE-BOX
          SIZE 21.2 BY .62
          FGCOLOR 1 
     FLEETPOL.SameExpiry AT ROW 6.33 COL 29.4
          LABEL "Certificates Must Expire with Mother Policy"
          VIEW-AS TOGGLE-BOX
          SIZE 44.2 BY .62
          FGCOLOR 1 
     Bn_UWStrategy AT ROW 6.57 COL 96.2
     FLEETPOL.SameUndYear AT ROW 7.14 COL 29.4
          LABEL "Certificates follow Fleet Policy Underwriting Year"
          VIEW-AS TOGGLE-BOX
          SIZE 49.4 BY .62
          FGCOLOR 1 
     FLEETPOL.SameRIDist AT ROW 7.95 COL 33.2
          LABEL "with Same Reinsurance Distribution"
          VIEW-AS TOGGLE-BOX
          SIZE 37.6 BY .62
          FGCOLOR 1 
     Bn_Add AT ROW 7.95 COL 81.2
     Bn_Edit AT ROW 7.95 COL 87.2
     Bn_Close AT ROW 7.95 COL 119.6
     FLEETPOL.SamePolicyHolder AT ROW 9.76 COL 4.6
          LABEL "Same Policy Holder"
          VIEW-AS TOGGLE-BOX
          SIZE 23 BY .71
          FGCOLOR 1 
     FLEETPOL.CopyUDFSCond AT ROW 9.76 COL 39.8
          LABEL "UserSpecial Conditions"
          VIEW-AS TOGGLE-BOX
          SIZE 26 BY .62 TOOLTIP "User-Defined Special Conditions"
          FGCOLOR 1 
     FLEETPOL.ShortPeriod AT ROW 9.76 COL 84
          VIEW-AS TOGGLE-BOX
          SIZE 22 BY .62
          FGCOLOR 1 
     FLEETPOL.PremFormat AT ROW 10.43 COL 68.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Details", "1":U,
"Total Only", "2":U,
"As Agreed", "3":U
          SIZE 14.2 BY 2.1 TOOLTIP "Default Premium Printing Format"
          FGCOLOR 1 
     FLEETPOL.CopyUDFSClauses AT ROW 10.52 COL 39.8
          LABEL "User Special Clauses"
          VIEW-AS TOGGLE-BOX
          SIZE 24.2 BY .62 TOOLTIP "User-Defined Special Clauses"
          FGCOLOR 1 
     FLEETPOL.SameCurrency AT ROW 10.57 COL 4.6
          LABEL "Same Currency"
          VIEW-AS TOGGLE-BOX
          SIZE 19 BY .71
          FGCOLOR 1 
     PER-BRW AT ROW 11.19 COL 84
     FLEETPOL.CopyUDFExclusions AT ROW 11.29 COL 39.8
          LABEL "User Exclusions"
          VIEW-AS TOGGLE-BOX
          SIZE 19.2 BY .62 TOOLTIP "User-Defined Exclusions"
          FGCOLOR 1 
     FLEETPOL.SameAgent AT ROW 11.38 COL 4.6
          LABEL "Same Agent"
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .71
          FGCOLOR 1 
     FLEETPOL.SameCommission AT ROW 12.24 COL 8.2
          LABEL "and Agent's Commission"
          VIEW-AS TOGGLE-BOX
          SIZE 27.2 BY .71
          FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     FLEETPOL.CopyPaymentNotes AT ROW 13 COL 42.4
          VIEW-AS TOGGLE-BOX
          SIZE 19.4 BY .62
          FGCOLOR 1 FONT 4
     FLEETPOL.SameIntroducer AT ROW 13.19 COL 4.6
          LABEL "Same Introducer"
          VIEW-AS TOGGLE-BOX
          SIZE 20 BY .71
          FGCOLOR 1 
     FLEETPOL.PrintingMode AT ROW 13.33 COL 68.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Seperate", "1":U,
"Certificate", "2":U,
"Card Only", "3":U,
"Nothing", "4":U
          SIZE 14.2 BY 2.81
          FGCOLOR 1 
     FLEETPOL.CopyMedicalNotes AT ROW 13.81 COL 42.4
          VIEW-AS TOGGLE-BOX
          SIZE 18.6 BY .62
          FGCOLOR 1 FONT 4
     FLEETPOL.SameIntCom AT ROW 13.95 COL 8.2
          LABEL "and Introducer's  % (Com)"
          VIEW-AS TOGGLE-BOX
          SIZE 28.2 BY .71
          FGCOLOR 1 
     FLEETPOL.CopyUWNotes AT ROW 14.62 COL 42.4
          VIEW-AS TOGGLE-BOX
          SIZE 21 BY .62
          FGCOLOR 1 FONT 4
     FLEETPOL.SameCollector AT ROW 14.86 COL 4.6
          LABEL "Same Collector"
          VIEW-AS TOGGLE-BOX
          SIZE 18.6 BY .81
          FGCOLOR 1 
     FLEETPOL.CopySpcNotes AT ROW 15.43 COL 42.4
          VIEW-AS TOGGLE-BOX
          SIZE 18.2 BY .62
          FGCOLOR 1 FONT 4
     FLEETPOL.SamePayFrq AT ROW 15.71 COL 4.6
          LABEL "Same Payment Frequency"
          VIEW-AS TOGGLE-BOX
          SIZE 29.2 BY .81
          FGCOLOR 1 
     FLEETPOL.CopyBeneficiary AT ROW 16.24 COL 42.4
          VIEW-AS TOGGLE-BOX
          SIZE 15.4 BY .62
          FGCOLOR 1 FONT 4
     FLEETPOL.SamePayMode AT ROW 16.52 COL 4.6
          LABEL "Same Payment Mode"
          VIEW-AS TOGGLE-BOX
          SIZE 24.6 BY .81
          FGCOLOR 1 
     FLEETPOL.Bordereau AT ROW 17 COL 68.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "None", "1":U,
"Monthly", "2":U
          SIZE 11.8 BY 2
          FGCOLOR 1 
     FLEETPOL.WhoPays AT ROW 18.29 COL 8.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Same as Original", "S":U,
"Policy Holder", "P":U,
"Insured", "I":U,
"Agent", "A":U,
"Defined /Certificate", "D":U
          SIZE 22.8 BY 4.1
          FGCOLOR 1 
     cHelp AT ROW 19.29 COL 37.8 NO-LABEL
     FLEETPOL.SamePolicyCost AT ROW 22.86 COL 4.6
          LABEL "Same Policy Cost"
          VIEW-AS TOGGLE-BOX
          SIZE 20.6 BY .81
          FGCOLOR 1 
     FLEETPOL.SameCharges AT ROW 23.76 COL 4.6
          LABEL "Same Charges Pct"
          VIEW-AS TOGGLE-BOX
          SIZE 22.4 BY .81
          FGCOLOR 1 
     Bn_Save AT ROW 24.62 COL 112.6
     Bn_Cancel AT ROW 24.62 COL 126.2
     FLEETPOL.SameRounding AT ROW 24.67 COL 4.6
          LABEL "Same Rounding"
          VIEW-AS TOGGLE-BOX
          SIZE 19.6 BY .81
          FGCOLOR 1 
     PRODUCT.Prod_Desc AT ROW 1.67 COL 41.8 COLON-ALIGNED
          LABEL "Product" FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 59 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Pol_SerNo AT ROW 1.67 COL 106.6 COLON-ALIGNED
          LABEL "s/n" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 16.4 BY .62
          FGCOLOR 7 FONT 8
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Product AT ROW 2.1 COL 2.8 NO-LABEL FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9.2 BY .81
          BGCOLOR 14 FGCOLOR 1 FONT 8
     POLCOM.Policy_No AT ROW 2.1 COL 10.4 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13.2 BY .81
          BGCOLOR 14 FGCOLOR 1 FONT 8
     POLCOM.Policy_Seq AT ROW 2.1 COL 24.2 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.4 BY .81
          BGCOLOR 14 FGCOLOR 1 FONT 8
     POLCOM.PolicyName AT ROW 2.48 COL 41.8 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " X(100)"
           VIEW-AS TEXT 
          SIZE 81.2 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Inception AT ROW 3.86 COL 109.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 14 FGCOLOR 1 FONT 8
     POLCOM.Expiry AT ROW 4.52 COL 109.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 14 FGCOLOR 1 FONT 8
     cPrmHdr AT ROW 9.71 COL 66 COLON-ALIGNED NO-LABEL
     Per-Header AT ROW 10.48 COL 93.6 COLON-ALIGNED
     Per-Header1 AT ROW 10.48 COL 113 COLON-ALIGNED NO-LABEL
     cNotesHdr AT ROW 12.19 COL 39.6 COLON-ALIGNED NO-LABEL
     cPrmHdr1 AT ROW 12.67 COL 66 COLON-ALIGNED NO-LABEL
     cPrmHdr2 AT ROW 16.33 COL 66 COLON-ALIGNED NO-LABEL
     cWhoPays AT ROW 17.52 COL 5.2 COLON-ALIGNED NO-LABEL
     " Policy Period" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 3.24 COL 96
     RECT-85 AT ROW 3.52 COL 95.2
     RECT-84 AT ROW 10.05 COL 82.8
     RECT-87 AT ROW 1.38 COL 33.2
     RECT-86 AT ROW 1.38 COL 2
     " Printing" VIEW-AS TEXT
          SIZE 8.6 BY .62 AT ROW 9 COL 67.4
     RECT-96 AT ROW 12.95 COL 66
     " Fleet Policy No" VIEW-AS TEXT
          SIZE 15.6 BY .62 AT ROW 1.05 COL 3
     RECT-88 AT ROW 17.81 COL 5.8
     RECT-89 AT ROW 12.57 COL 37
     RECT-90 AT ROW 9.29 COL 66
     RECT-79 AT ROW 7.81 COL 80.2
     RECT-80 AT ROW 9.29 COL 2
     RECT-81 AT ROW 9.29 COL 37
     RECT-82 AT ROW 3.52 COL 27.2
     RECT-83 AT ROW 3.52 COL 80.2
     RECT-95 AT ROW 9.29 COL 66
     " Status" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 3.24 COL 81.8
     " Certificates inherit" VIEW-AS TEXT
          SIZE 18.2 BY .62 AT ROW 9 COL 38.6
     " Certificates inherit" VIEW-AS TEXT
          SIZE 18.2 BY .62 AT ROW 9 COL 3
     SPACE(118.99) SKIP(16.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Fleet Policy Details".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-FLEETPOL B "?" ? ims FLEETPOL
      TABLE: B-PRODSTR B "?" ? ims PRODSTR
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW TEXT-3 MAIN-FRAME */
/* BROWSE-TAB PER-BRW SameCurrency MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_IssueStrategy IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR BUTTON Bn_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_UWStrategy IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR RADIO-SET FLEETPOL.Bordereau IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.Bordereau:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       cHelp:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cNotesHdr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cNotesHdr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.CopyBeneficiary IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.CopyBeneficiary:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.CopyMedicalNotes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.CopyMedicalNotes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.CopyPaymentNotes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.CopyPaymentNotes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.CopySpcNotes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.CopySpcNotes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.CopyUDFExclusions IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.CopyUDFExclusions:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.CopyUDFSClauses IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.CopyUDFSClauses:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.CopyUDFSCond IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.CopyUDFSCond:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.CopyUWNotes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.CopyUWNotes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPrmHdr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPrmHdr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPrmHdr1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPrmHdr1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPrmHdr2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPrmHdr2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cWhoPays IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cWhoPays:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN FLEETPOL.EffectiveDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.EffectiveDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX FLEETPOL.ForceNbrCopies IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FLEETPOL.Nbr_Copies IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       FLEETPOL.Nbr_Copies:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE PER-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       PER-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR FILL-IN Per-Header IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Per-Header:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN Per-Header1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       Per-Header1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RADIO-SET FLEETPOL.PremFormat IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.PremFormat:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET FLEETPOL.PrintingMode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.PrintingMode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L EXP-LABEL EXP-FORMAT                               */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Desc IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-79 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-80 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-81 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-82 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-83 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-84 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-85 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-86 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-87 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-88 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-89 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-90 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-95 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-96 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameAgent IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameAgent:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameCharges IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameCharges:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameCollector IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameCollector:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameCommission IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameCommission:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameCurrency IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameCurrency:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameExpiry IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameExpiry:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameIntCom IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameIntCom:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameIntroducer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameIntroducer:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SamePayFrq IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SamePayFrq:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SamePayMode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SamePayMode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SamePolicyCost IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SamePolicyCost:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SamePolicyHolder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SamePolicyHolder:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameRIDist IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameRIDist:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameRounding IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameRounding:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.SameUndYear IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 EXP-LABEL                                     */
ASSIGN 
       FLEETPOL.SameUndYear:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX FLEETPOL.ShortPeriod IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.ShortPeriod:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET FLEETPOL.WhoPays IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       FLEETPOL.WhoPays:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FLEETPOL"
     _Where[1]         = "FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo"
     _FldNameList[1]   > ims.FLEETPOL.FleetSeq
"FLEETPOL.FleetSeq" "Seq#" ? "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.FLEETPOL.EffectiveDate
"FLEETPOL.EffectiveDate" "Effective date" ? "date" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PER-BRW
/* Query rebuild information for BROWSE PER-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-SHORT.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE PER-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Fleet Policy Details */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Fleet Policy Details */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Add MAIN-FRAME
ON CHOOSE OF Bn_Add IN FRAME MAIN-FRAME /* Add */
DO:
   RUN AddRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Cancel MAIN-FRAME
ON CHOOSE OF Bn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   DISABLE {&LIST-2} FLEETPOL.Nbr_Copies WITH FRAME MAIN-FRAME.
   ASSIGN T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.ApplyNbr:LABEL-BGCOLOR IN BROWSE PER-BRW = ?
          T-SHORT.ApplyPct:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.ApplyPct:LABEL-BGCOLOR IN BROWSE PER-BRW = ?
          T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.NegNbr:LABEL-BGCOLOR IN BROWSE PER-BRW = ?
          T-SHORT.NegPct:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.NegPct:LABEL-BGCOLOR IN BROWSE PER-BRW = ?.
   FIND CURRENT FLEETPOL NO-LOCK NO-ERROR.
   ENABLE MAIN-BRW POLCOM.Rec_Type WITH FRAME MAIN-FRAME.
   HIDE Bn_Cancel Bn_Save IN FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Close MAIN-FRAME
ON CHOOSE OF Bn_Close IN FRAME MAIN-FRAME /* OK */
DO:
   IF LL_Editing THEN DO:
      MESSAGE "You're Editing a Record," SKIP(1)
              "Either Save of Cancel Changes," SKIP
              "Exit this Process if required!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit MAIN-FRAME
ON CHOOSE OF Bn_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN EditRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_IssueStrategy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_IssueStrategy MAIN-FRAME
ON CHOOSE OF Bn_IssueStrategy IN FRAME MAIN-FRAME /* Issuing Strategy ... */
DO:
   RUN IssuingStrategy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-FRAME
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_UWStrategy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_UWStrategy MAIN-FRAME
ON CHOOSE OF Bn_UWStrategy IN FRAME MAIN-FRAME /* Underwriting Strategy ... */
DO:
   RUN UWStrategy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FLEETPOL.ForceNbrCopies
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FLEETPOL.ForceNbrCopies MAIN-FRAME
ON VALUE-CHANGED OF FLEETPOL.ForceNbrCopies IN FRAME MAIN-FRAME /* Force #Copies to: */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "no" THEN DO:
      ASSIGN FLEETPOL.Nbr_Copies:SCREEN-VALUE = ""
             FLEETPOL.Nbr_Copies:SENSITIVE = no
             FLEETPOL.Nbr_Copies:VISIBLE = no.
   END.
   ELSE DO:
      ASSIGN FLEETPOL.Nbr_Copies:VISIBLE = yes
             FLEETPOL.Nbr_Copies:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN LL_Editing = no
          Bn_Add:SENSITIVE = LL_Add.
   /*APPLY "VALUE-CHANGED" TO SELF.*/
   {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON INSERT-MODE OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Add:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF Bn_Edit:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE FLEETPOL THEN DO WITH FRAME MAIN-FRAME:
      DISPLAY cWhoPays cNotesHdr cPrmHdr cPrmHdr1 cPrmHdr2 {&LIST-2} {&LIST-4}.
      ENABLE Bn_Edit WHEN LL_Edit
             Bn_IssueStrategy WHEN LL_Edit
             Bn_UWStrategy WHEN LL_Edit
             Bn_IssueStrategy WHEN LL_Edit
             Bn_UWStrategy WHEN LL_Edit.
      IF FLEETPOL.ShortPeriod THEN DO:
         RUN SetPERQuery.
      END.
      ELSE DO:
         HIDE PER-BRW Per-Header Per-Header1 IN FRAME MAIN-FRAME.
      END.
      IF FLEETPOL.ForceNbrCopies THEN
         DISPLAY FLEETPOL.Nbr_Copies.
      ELSE
         HIDE FLEETPOL.Nbr_Copies.
   END.
   ELSE DO:
      HIDE {&LIST-2} FLEETPOL.Nbr_Copies {&LIST-4} cPrmHdr cPrmHdr1 cPrmHdr2
           cNotesHdr cWhoPays PER-BRW IN FRAME MAIN-FRAME.
      DISABLE Bn_Edit Bn_IssueStrategy Bn_UWStrategy WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME MAIN-FRAME /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FLEETPOL.SameAgent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FLEETPOL.SameAgent MAIN-FRAME
ON VALUE-CHANGED OF FLEETPOL.SameAgent IN FRAME MAIN-FRAME /* Same Agent */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "no" THEN DO:
      ASSIGN FLEETPOL.SameCommission:SCREEN-VALUE = "no"
             FLEETPOL.SameCommission:SENSITIVE = no.
   END.
   ELSE DO:
      FLEETPOL.SameCommission:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FLEETPOL.SameIntroducer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FLEETPOL.SameIntroducer MAIN-FRAME
ON VALUE-CHANGED OF FLEETPOL.SameIntroducer IN FRAME MAIN-FRAME /* Same Introducer */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "no" THEN DO:
      ASSIGN FLEETPOL.SameIntCom:SCREEN-VALUE = "no"
             FLEETPOL.SameIntCom:SENSITIVE = no.
   END.
   ELSE DO:
      FLEETPOL.SameIntCom:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FLEETPOL.SamePayMode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FLEETPOL.SamePayMode MAIN-FRAME
ON VALUE-CHANGED OF FLEETPOL.SamePayMode IN FRAME MAIN-FRAME /* Same Payment Mode */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "no" THEN DO:
      ASSIGN FLEETPOL.WhoPays:SCREEN-VALUE = "D"
             FLEETPOL.WhoPays:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN FLEETPOL.WhoPays:SCREEN-VALUE = FLEETPOL.WhoPays
             FLEETPOL.WhoPays:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FLEETPOL.SameUndYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FLEETPOL.SameUndYear MAIN-FRAME
ON VALUE-CHANGED OF FLEETPOL.SameUndYear IN FRAME MAIN-FRAME /* Certificates follow Fleet Policy Underwriting Year */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "no" THEN DO:
      ASSIGN FLEETPOL.SameRIDist:SCREEN-VALUE = "no"
             FLEETPOL.SameRIDist:SENSITIVE = no.
   END.
   ELSE DO:
      FLEETPOL.SameRIDist:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FLEETPOL.ShortPeriod
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FLEETPOL.ShortPeriod MAIN-FRAME
ON VALUE-CHANGED OF FLEETPOL.ShortPeriod IN FRAME MAIN-FRAME /* Apply Short Period */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = "no" THEN DO:
      HIDE PER-BRW PER-Header IN FRAME MAIN-FRAME.
   END.
   ELSE DO:
      RUN SetPERQuery.
      IF LL_ShortPerDays THEN DO:
         ASSIGN T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW = no
                T-SHORT.ApplyNbr:LABEL-BGCOLOR IN BROWSE PER-BRW = 14
                T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW = no
                T-SHORT.NegNbr:LABEL-BGCOLOR IN BROWSE PER-BRW = 14
                T-SHORT.ApplyPct:READ-ONLY IN BROWSE PER-BRW = yes
                T-SHORT.NegPct:READ-ONLY IN BROWSE PER-BRW = yes.
      END.
      ELSE DO:
         ASSIGN T-SHORT.ApplyPct:READ-ONLY IN BROWSE PER-BRW = no
                T-SHORT.ApplyPct:LABEL-BGCOLOR IN BROWSE PER-BRW = 14
                T-SHORT.NegPct:READ-ONLY IN BROWSE PER-BRW = no
                T-SHORT.NegPct:LABEL-BGCOLOR IN BROWSE PER-BRW = 14
                T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW = yes
                T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW = yes.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN SetFrame.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Bn_Close.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddRecord MAIN-FRAME 
PROCEDURE AddRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you want to Add a New Strategy?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Adding a New Fleet Policy Strategy..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   FIND FIRST B-FLEETPOL WHERE B-FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
   LI_Work = (IF NOT AVAILABLE B-FLEETPOL THEN 1 ELSE (FLEETPOL.FleetSeq + 1)).
   CLOSE QUERY MAIN-BRW.
   FIND FIRST FLEETPOL NO-LOCK NO-ERROR.
   IF NOT AVAILABLE FLEETPOL THEN DO:
      CREATE FLEETPOL.
      ASSIGN FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo
             FLEETPOL.FleetSeq  = LI_Work
             FLEETPOL.EffectiveDate = TODAY
             FLEETPOL.Str_No = LI_Work
             FLEETPOL.ShortPeriod = no
             FLEETPOL.ShortPeriodList = "".
      FIND CODES WHERE CODES.Tbl_Name = "_SHORT-PERIODS"
                   AND CODES.Code = POLCOM.Product NO-LOCK NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         ASSIGN FLEETPOL.ShortPeriod = yes
                FLEETPOL.ShortPeriodList = CODES.Eng_Full.
      END.
   END.
   ELSE DO:
      CREATE B-FLEETPOL.
      BUFFER-COPY   FLEETPOL
               TO B-FLEETPOL
           ASSIGN B-FLEETPOL.FleetSeq = LI_Work
                  B-FLEETPOL.Str_No = LI_Work
                  B-FLEETPOL.EffectiveDate = TODAY.
   END.
   ASSIGN cProdStr = POLCOM.Product + "-" + TRIM(STRING(FLEETPOL.Pol_SerNo)).
   FIND FIRST PRODSTR WHERE PRODSTR.Product = cProdStr
                       AND PRODSTR.Str_No = LI_Work NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODSTR THEN DO:
      CREATE B-PRODSTR.
      BUFFER-COPY   PRODSTR
               TO B-PRODSTR
           ASSIGN B-PRODSTR.Product = cProdStr
                  B-PRODSTR.Str_No = LI_Work
                  B-PRODSTR.Str_Date = TODAY.
   END.
   OPEN QUERY MAIN-FRW 
          FOR EACH FLEETPOL WHERE FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditRecord MAIN-FRAME 
PROCEDURE EditRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISABLE Bn_Add Bn_Edit {&LIST-4} POLCOM.Rec_Type MAIN-BRW.
   LL_Editing = yes.
   ENABLE {&LIST-2}.
   DISABLE FLEETPOL.Str_No.
   IF FLEETPOL.ShortPeriod THEN DO:
      IF LL_ShortPerDays THEN DO:
         ASSIGN T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW = no
                T-SHORT.ApplyNbr:LABEL-BGCOLOR IN BROWSE PER-BRW = 14
                T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW = no
                T-SHORT.NegNbr:LABEL-BGCOLOR IN BROWSE PER-BRW = 14
                T-SHORT.ApplyPct:READ-ONLY IN BROWSE PER-BRW = yes
                T-SHORT.NegPct:READ-ONLY IN BROWSE PER-BRW = yes.
      END.
      ELSE DO:
         ASSIGN T-SHORT.ApplyPct:READ-ONLY IN BROWSE PER-BRW = no
                T-SHORT.ApplyPct:LABEL-BGCOLOR IN BROWSE PER-BRW = 14
                T-SHORT.NegPct:READ-ONLY IN BROWSE PER-BRW = no
                T-SHORT.NegPct:LABEL-BGCOLOR IN BROWSE PER-BRW = 14
                T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW = yes
                T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW = yes.
      END.
   END.
   DISPLAY Bn_Cancel Bn_Save.
   ENABLE Bn_Save Bn_Cancel.
   APPLY "VALUE-CHANGED" TO FLEETPOL.SameAgent.
   APPLY "VALUE-CHANGED" TO FLEETPOL.SameIntroducer.
   APPLY "VALUE-CHANGED" TO FLEETPOL.SameUndYear.
   APPLY "ENTRY" TO FLEETPOL.Str_No.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY cHelp 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE FLEETPOL THEN 
    DISPLAY FLEETPOL.ForceNbrCopies 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Pol_SerNo POLCOM.Product POLCOM.Policy_No 
          POLCOM.Policy_Seq POLCOM.PolicyName POLCOM.Inception POLCOM.Expiry 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.Prod_Desc 
      WITH FRAME MAIN-FRAME.
  ENABLE MAIN-BRW POLCOM.Rec_Type Bn_Close cHelp 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IssuingStrategy MAIN-FRAME 
PROCEDURE IssuingStrategy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN cProdStr = POLCOM.Product + "-" + TRIM(STRING(FLEETPOL.Pol_SerNo)).
    FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                   AND PRODSTR.Str_No = FLEETPOL.Str_No NO-LOCK NO-ERROR.
    IF AVAILABLE PRODSTR THEN DO:
       RUN insur\FleetStr.w (BUFFER POLCOM, BUFFER PRODUCT, BUFFER PRODSTR, PC_Action).
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT PRODUCT.FleetPol THEN DO:
      MESSAGE "Product:" PRODUCT.Product "-" PRODUCT.Prod_Desc SKIP
              "is NOT a Fleet Policy Product!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   RUN lib\candoit.p ("FLEETPOL", "View", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Enter this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RUN lib\candoit.p ("FLEETPOL", "Add", OUTPUT LL_Add).
   RUN lib\candoit.p ("FLEETPOL", "Edit", OUTPUT LL_Edit).
   RUN lib\SysParam.p ("_SYSTEM.INI", "_SHORT-PERIOD-DAYS", OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN 
      LL_ShortPerDays = no.
   ELSE 
      LL_ShortPerDays = (LC_Work = "yes").
   ASSIGN LR_PolRecID = RECID(POLCOM)
          T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.ApplyPct:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.NegPct:READ-ONLY IN BROWSE PER-BRW = yes.
   DO i = 1 TO 12:
      CREATE T-SHORT.
      ASSIGN T-SHORT.iRec = i
             T-SHORT.LessThan = (i * 30)
             T-SHORT.ApplyNbr = T-SHORT.LessThan
             T-SHORT.ApplyPct = ROUND((T-SHORT.LessThan * 100 / 365),2)
             T-SHORT.NegNbr = T-SHORT.LessThan
             T-SHORT.NegPct = ROUND((T-SHORT.LessThan * 100 / 365),2).
   END.
   cHelp = "Use this process to set the rules that will govern the Issuing of Certificates " +
           "under this Fleet Policy." + chr(10) + 
           "You may create many Strategies for the Same Fleet Policy, and using the Effective Date " +
           "the system will link Certificates to a specific Strategy." + chr(10) + 
           "Note that Certificates Inception must Fall within the Master Fleet Policy Period.".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPERQuery MAIN-FRAME 
PROCEDURE SetPERQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   CLOSE QUERY PER-BRW.
   IF FLEETPOL.ShortPeriodList = "" THEN DO:
      FOR EACH T-SHORT:
          ASSIGN T-SHORT.ApplyNbr = T-SHORT.LessThan
                 T-SHORT.ApplyPct = ROUND((T-SHORT.ApplyNbr * 100 / 365), 0)
                 T-SHORT.NegNbr = T-SHORT.ApplyNbr
                 T-SHORT.NegPct = T-SHORT.ApplyPct.
      END.
   END.
   ELSE DO:
      ASSIGN LI_Work = NUM-ENTRIES(FLEETPOL.ShortPeriodList)
             cWork   = (IF FLEETPOL.ShortPeriodNList = "" 
                           THEN FLEETPOL.ShortPeriodList
                           ELSE FLEETPOL.ShortPeriodNList).
      DO i = 1 TO LI_Work:
         FIND T-SHORT WHERE T-SHORT.iRec = i NO-ERROR.
         IF AVAILABLE T-SHORT THEN DO:
            ASSIGN T-SHORT.ApplyNbr = INTEGER(ENTRY(i, FLEETPOL.ShortPeriodList))
                   T-SHORT.ApplyPct = ROUND((T-SHORT.ApplyNbr * 100 / 365), 0)
                   T-SHORT.NegNbr = INTEGER(ENTRY(i, cWork))
                   T-SHORT.NegPct = ROUND((T-SHORT.NegNbr * 100 / 365), 0).
         END.
      END.
   END.
   OPEN QUERY PER-BRW 
        FOR EACH T-SHORT SHARE-LOCK.
   DISPLAY PER-BRW Per-Header Per-Header1.
   ENABLE PER-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UWStrategy MAIN-FRAME 
PROCEDURE UWStrategy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN cProdStr = POLCOM.Product + "-" + TRIM(STRING(FLEETPOL.Pol_SerNo))
           cProdKey = "_$" + PRODUCT.TemplateCode.
    FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                   AND PRODSTR.Str_No = FLEETPOL.Str_No NO-LOCK NO-ERROR.
    IF AVAILABLE PRODSTR THEN DO:
       LR_RecID = RECID(PRODSTR).
       RUN insur\tech\PrdStr.w (LR_RecID, cProdKey, FRAME MAIN-FRAME:Handle).
       FIND POLCOM WHERE RECID(POLCOM) = LR_PolRecID NO-LOCK NO-ERROR.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR iWork AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF FLEETPOL.ForceNbrCopies:SCREEN-VALUE = "yes" AND
      INTEGER(FLEETPOL.Nbr_Copies:SCREEN-VALUE) = 0 THEN DO:
      MESSAGE "Invalid Nbr. of Copies!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO FLEETPOL.Nbr_Copies.
      RETURN "ERROR".
   END.
   IF NOT LL_ShortPerDays THEN DO:
      FOR EACH T-SHORT:
          ASSIGN T-SHORT.ApplyNbr = ROUND((365 * T-SHORT.ApplyPct / 100), 0)
                 T-SHORT.NegNbr   = ROUND((365 * T-SHORT.NegPct / 100), 0).
      END.
   END.
   ELSE DO:
      FOR EACH T-SHORT:
          ASSIGN T-SHORT.ApplyPct = ROUND((T-SHORT.ApplyNbr * 100 / 365), 2)
                 T-SHORT.NegPct   = ROUND((T-SHORT.NegNbr * 100 / 365), 2).
      END.
   END.
   PER-BRW:REFRESH().
   ASSIGN LC_Work = ""  cWork = ""  LI_Work = 0  iWork = 0.
   IF FLEETPOL.ShortPeriod:SCREEN-VALUE = "yes" THEN DO:
      FOR EACH T-SHORT NO-LOCK:
          IF T-SHORT.ApplyNbr < LI_Work THEN DO:
             MESSAGE "Positive Premiums Entry for:" T-SHORT.LessThan SKIP(1)
                     "Invalid Short Period Entry: < than" T-SHORT.LessThan  SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             APPLY "ENTRY" TO PER-BRW.
             RETURN "ERROR".
          END.
          IF T-SHORT.NegNbr < iWork THEN DO:
             MESSAGE "Negative Premiums Entry for:" T-SHORT.LessThan SKIP(1)
                     "Invalid Short Period Entry: < than" T-SHORT.LessThan  SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             APPLY "ENTRY" TO PER-BRW.
             RETURN "ERROR".
          END.
          IF T-SHORT.NegNbr < T-SHORT.ApplyNbr THEN DO:
             MESSAGE "Entry for:" T-SHORT.LessThan "days" SKIP(1)
                     "have a Negative #Days Less than the Positive #Days!"  SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             APPLY "ENTRY" TO PER-BRW.
             RETURN "ERROR".
          END.
          ASSIGN LC_Work = LC_Work + "," + TRIM(STRING(T-SHORT.ApplyNbr))
                 cWork   = cWork   + "," + TRIM(STRING(T-SHORT.NegNbr))
                 LI_Work = T-SHORT.ApplyNbr
                 iWork   = T-SHORT.NegNbr.
      END.
      ASSIGN LC_Work = SUBSTR(LC_Work,2)
             cWork   = SUBSTR(cWork,2).
   END.

   FIND CURRENT FLEETPOL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE FLEETPOL THEN DO:
      MESSAGE "Record is Locked by Another User!" SKIP(1)
              "Please try sometimes later" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   
   ASSIGN {&LIST-2} FLEETPOL.Nbr_Copies
          FLEETPOL.ShortPeriodList = LC_Work
          FLEETPOL.ShortPeriodNList = cWork.
   FIND CURRENT FLEETPOL NO-LOCK NO-ERROR.
   DISABLE {&LIST-2} FLEETPOL.Nbr_Copies.
   ASSIGN T-SHORT.ApplyNbr:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.ApplyNbr:LABEL-BGCOLOR IN BROWSE PER-BRW = ?
          T-SHORT.ApplyPct:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.ApplyPct:LABEL-BGCOLOR IN BROWSE PER-BRW = ?
          T-SHORT.NegNbr:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.NegNbr:LABEL-BGCOLOR IN BROWSE PER-BRW = ?
          T-SHORT.NegPct:READ-ONLY IN BROWSE PER-BRW = yes
          T-SHORT.NegPct:LABEL-BGCOLOR IN BROWSE PER-BRW = ?.
   ENABLE MAIN-BRW POLCOM.Rec_Type WITH FRAME MAIN-FRAME.
   HIDE Bn_Cancel Bn_Save IN FRAME MAIN-FRAME.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


