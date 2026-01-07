&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE S-FACESS NO-UNDO LIKE FACESS
       FIELD Updated AS LOG FORMAT "yes/no"
       FIELD Covered AS LOG FORMAT "yes/no"
       FIELD Shares  AS CHAR FORMAT "X(100)"
       FIELD UserNotes AS CHAR FORMAT "X(100)"
       FIELD ManualCess AS LOG FORMAT "yes/no"
       FIELD XLossApplied AS LOG FORMAT "yes/"
       FIELD XLossFac     AS LOG FORMAT "yes/"
       FIELD XLossShare   AS DEC FORMAT ">>9.99%"
       FIELD XLossAmount  AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossSAR     AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossPaid    AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD RIShare  LIKE FACESS.CededPrem
       FIELD RIOrder  AS INT FORMAT ">9".
DEFINE TEMP-TABLE T-CLAIMTRN NO-UNDO LIKE CLAIMTRN
       FIELD PIN LIKE FACESS.PIN
       FIELD RISAR AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD CoverSAR AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD RIAmt AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
       FIELD RecDesc  AS CHAR FORMAT "X(60)"
       FIELD ManualCess AS LOG FORMAT "yes/no"
       FIELD OrgShare AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossPaid    AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
       FIELD XLossRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
       FIELD ClaimEval AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD RecovEval AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD Recovered AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
       FIELD NetClaim AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
       FIELD NetPaid AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
       FIELD OSClaim AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
       FIELD OSRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
       INDEX PINDEX PIN Class_Code Cover.
DEFINE SHARED TEMP-TABLE T-FACESS NO-UNDO LIKE FACESS
       FIELD Updated AS LOG FORMAT "yes/no"
       FIELD Covered AS LOG FORMAT "yes/no"
       FIELD Shares  AS CHAR FORMAT "X(100)"
       FIELD UserNotes AS CHAR FORMAT "X(100)"
       FIELD ManualCess AS LOG FORMAT "yes/no"
       FIELD XLossApplied AS LOG FORMAT "yes/"
       FIELD XLossFac     AS LOG FORMAT "yes/"
       FIELD XLossShare   AS DEC FORMAT ">>9.99%"
       FIELD XLossAmount  AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossSAR     AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossPaid    AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD RIShare  LIKE FACESS.CededPrem
       FIELD RIOrder  AS INT FORMAT ">9"
       FIELD XLNotes AS CHAR FORMAT "X(800)".


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\claims\SetClmFac.w
  Description: Set Facultative Claim Cession
  Input Param: PC_Transaction 
               PD_Amount 
               PC_PolCur
               TEMP-TABLE T-FACESS
------------------------------------------------------------------------*/
/* Parameters Definitions ---                                           */

DEF PARAMETER BUFFER CLAIMS FOR CLAIMS.
DEF INPUT PARAMETER PI_PolSerNo    AS INT  NO-UNDO.
DEF INPUT PARAMETER PI_SMANo       AS INT  NO-UNDO.
DEF INPUT PARAMETER PC_Transaction AS CHAR NO-UNDO.
DEF INPUT PARAMETER PD_Amount      AS DEC  NO-UNDO.
DEF INPUT PARAMETER PC_Currency    AS CHAR NO-UNDO.
DEF INPUT PARAMETER PL_XoLossFac   AS LOG  NO-UNDO.
DEF INPUT PARAMETER PD_TTYSAR      AS DEC  NO-UNDO.
DEF INPUT PARAMETER PD_SumAtRisk   AS DEC  NO-UNDO.
DEF INPUT PARAMETER PD_OldClaim    AS DEC  NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LD_Total     AS DEC  NO-UNDO.
DEF VAR LL_Work      AS LOG  NO-UNDO.
DEF VAR LC_Covers    AS CHAR NO-UNDO.
DEF VAR LC_SAR       AS CHAR NO-UNDO.
DEF VAR LD_SAR       AS DEC  NO-UNDO.
DEF VAR LC_CoverCode AS CHAR NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.
DEF VAR LD_OrgAmount AS DEC    NO-UNDO.
DEF VAR LL_CanSetManual AS LOG NO-UNDO.
DEF VAR LD_TotRISAR  AS DEC    NO-UNDO.
DEF VAR LD_XLossClaim AS DEC   NO-UNDO.
DEF VAR LD_TotalClaim AS DEC   NO-UNDO.
DEF VAR cTrnType      AS CHAR  NO-UNDO.
DEF VAR cLabel AS CHAR NO-UNDO.

DEF SHARED TEMP-TABLE ST-CLAIMTRN LIKE CLAIMTRN.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-FACESS PERSONS T-CLAIMTRN

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW TRIM(STRING(T-FACESS.RIOrder)) + "-" + (IF PERSONS.Maiden <> "" THEN PERSONS.Maiden ELSE (IF Length(PERSONS.FirstName) <= 27 THEN PERSONS.FirstName ELSE substr(PERSONS.FirstName,1,22) + "...")) /* T-FACESS.CededPct */ T-FACESS.XLossShare T-FACESS.XLossAmount /* (IF NUM-ENTRIES(T-FACESS.CoversList,"|") > 3 THEN (Decimal(Entry(4,T-FACESS.CoversList,"|"))) ELSE 0) */ T-FACESS.XLossApplied T-FACESS.CededPrem /* T-FACESS.XLossSAR */   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-FACESS.CededPrem   
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-FACESS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-FACESS
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH T-FACESS SHARE-LOCK, ~
             EACH PERSONS OF T-FACESS NO-LOCK         BY T-FACESS.RIOrder
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-FACESS SHARE-LOCK, ~
             EACH PERSONS OF T-FACESS NO-LOCK         BY T-FACESS.RIOrder.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-FACESS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-FACESS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW PERSONS


/* Definitions for BROWSE RI-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-RI-BRW T-CLAIMTRN.RecDesc T-CLAIMTRN.CoverSAR T-CLAIMTRN.RISAR T-CLAIMTRN.ClaimAmt T-CLAIMTRN.RIAmt T-CLAIMTRN.XLossPaid T-CLAIMTRN.XLossRecovery T-CLAIMTRN.ClaimEval T-CLAIMTRN.Recovered T-CLAIMTRN.NetClaim T-CLAIMTRN.OSClaim T-CLAIMTRN.OSRecovery   
&Scoped-define ENABLED-FIELDS-IN-QUERY-RI-BRW T-CLAIMTRN.RIAmt   
&Scoped-define ENABLED-TABLES-IN-QUERY-RI-BRW T-CLAIMTRN
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-RI-BRW T-CLAIMTRN
&Scoped-define SELF-NAME RI-BRW
&Scoped-define QUERY-STRING-RI-BRW FOR EACH T-CLAIMTRN NO-LOCK
&Scoped-define OPEN-QUERY-RI-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-CLAIMTRN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RI-BRW T-CLAIMTRN
&Scoped-define FIRST-TABLE-IN-QUERY-RI-BRW T-CLAIMTRN


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Transaction MAIN-BRW LL_XoLoss LL_Covered ~
RB_FacType RI-BRW LC_UserNotes Btn_Done Btn_Cancel cUserNotes 
&Scoped-Define DISPLAYED-OBJECTS LC_Transaction LL_XoLoss LL_Covered ~
LD_XoLoss LI_ApplyXoLoss RB_FacType LC_UserNotes cUserNotes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 LD_XoLoss LI_ApplyXoLoss LD_XoLossPaid ~
LD_XoLossRecovery 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Distribute 
     LABEL "Distribute" 
     SIZE 13 BY 1.14 TOOLTIP "Cede Amount to Selected Carrier".

DEFINE BUTTON Bn_Edit 
     LABEL "Manual Cessions" 
     SIZE 19.4 BY 1.14 TOOLTIP "Manual Cessions Definition".

DEFINE BUTTON Bn_RemoveRI 
     LABEL "Remove" 
     SIZE 13 BY 1.14 TOOLTIP "DO NOT Cede Amount to Selected Carrier".

DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 13 BY 1.14 TOOLTIP "Exit without Saving Cessions"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Done 
     LABEL "Done" 
     SIZE 13 BY 1.14 TOOLTIP "Save Facultative Cessions and Proceed"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 46.8 BY 2.86 TOOLTIP "Underwriter's Cession Notes"
     BGCOLOR 8 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RINotes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 33.4 BY 2.86 TOOLTIP "Warnings..."
     BGCOLOR 0 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Transaction AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 83.4 BY 1.95
     BGCOLOR 12 FGCOLOR 15 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_UserNotes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 76.8 BY 2.86 TOOLTIP "Enter Notes about this Claim Cession"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cRectHdr AS CHARACTER FORMAT " X(256)":U INITIAL "Transactions so far" 
      VIEW-AS TEXT 
     SIZE 19.2 BY .62 NO-UNDO.

DEFINE VARIABLE cUserNotes AS CHARACTER FORMAT "X(256)":U INITIAL "Notes:" 
      VIEW-AS TEXT 
     SIZE 6.2 BY .62 NO-UNDO.

DEFINE VARIABLE LC_Carrier AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 83.4 BY .62 TOOLTIP "Risk Carrier full name"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_XLMaxLiability AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     LABEL "Maximum Liability" 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1
     FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_XoLoss AS DECIMAL FORMAT ">>>,>>>,>>>,>>>":U INITIAL 0 
     LABEL "in Excess of" 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_XoLossPaid AS DECIMAL FORMAT " >>>,>>>,>>>,>>>":U INITIAL 0 
     LABEL "Claim Payments" 
      VIEW-AS TEXT 
     SIZE 23 BY .67
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_XoLossRecovery AS DECIMAL FORMAT " >>>,>>>,>>>,>>>":U INITIAL 0 
     LABEL "Claim Recoveries" 
      VIEW-AS TEXT 
     SIZE 23 BY .67
     BGCOLOR 15 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_ApplyXoLoss AS INTEGER INITIAL 2 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Apply Excess of Loss", 1,
"Do Not Apply Excess of Loss", 2
     SIZE 32 BY 2
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE RB_FacType AS LOGICAL 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Proportional", no,
"Excess of Loss", yes
     SIZE 24.8 BY 1.76 TOOLTIP "Facultative Cession Type"
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE RECTANGLE cRectangle
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43.4 BY 2.38.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.8 BY 5.05.

DEFINE RECTANGLE RECT-85
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41 BY 2.38.

DEFINE VARIABLE LL_Covered AS LOGICAL INITIAL no 
     LABEL "Covered" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .62
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LL_XoLoss AS LOGICAL INITIAL no 
     LABEL "Excess of Loss" 
     VIEW-AS TOGGLE-BOX
     SIZE 19 BY .62 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-FACESS, 
      PERSONS SCROLLING.

DEFINE QUERY RI-BRW FOR 
      T-CLAIMTRN SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Dialog-Frame _FREEFORM
  QUERY MAIN-BRW SHARE-LOCK NO-WAIT DISPLAY
      TRIM(STRING(T-FACESS.RIOrder)) + "-" +
       (IF PERSONS.Maiden <> "" THEN PERSONS.Maiden ELSE (IF Length(PERSONS.FirstName) <= 27 THEN PERSONS.FirstName  ELSE substr(PERSONS.FirstName,1,22) + "...")) 
             COLUMN-LABEL "Insurance Carrier" FORMAT "X(26)"
      /* T-FACESS.CededPct COLUMN-LABEL " Ceded%" COLUMN-FONT 8 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14 */
      T-FACESS.XLossShare COLUMN-LABEL " Ceded%" FORMAT ">>9.99" COLUMN-FONT 8 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      T-FACESS.XLossAmount COLUMN-LABEL "Excess of Loss" FORMAT ">>>,>>>,>>>,>>>" COLUMN-FGCOLOR 12 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      /* (IF NUM-ENTRIES(T-FACESS.CoversList,"|") > 3 THEN (Decimal(Entry(4,T-FACESS.CoversList,"|"))) ELSE 0) COLUMN-LABEL "Excess of Loss" FORMAT ">>>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 12 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 */
      T-FACESS.XLossApplied COLUMN-LABEL " X/Loss" FORMAT "Applied/"
      T-FACESS.CededPrem COLUMN-LABEL " Share Amount" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FONT 8 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14
      /* T-FACESS.XLossSAR  COLUMN-LABEL " S/L SAR" FORMAT ">>>,>>>,>>>,>>9"
            COLUMN-FONT 8 LABEL-FGCOLOR 1 LABEL-BGCOLOR 14 */
  ENABLE
      T-FACESS.CededPrem
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 83.4 BY 5.86
         BGCOLOR 15 FGCOLOR 1  EXPANDABLE.

DEFINE BROWSE RI-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RI-BRW Dialog-Frame _FREEFORM
  QUERY RI-BRW NO-LOCK DISPLAY
      T-CLAIMTRN.RecDesc COLUMN-LABEL " Description" FORMAT "X(52)"
      T-CLAIMTRN.CoverSAR
            COLUMN-LABEL "Sum Insured" FORMAT ">>>,>>>,>>>,>>9"
            COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-CLAIMTRN.RISAR COLUMN-LABEL "Sum Reinsured" FORMAT ">>>,>>>,>>>,>>>,>>9" 
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      T-CLAIMTRN.ClaimAmt COLUMN-LABEL "Claim Trn. Amount" COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15 COLUMN-FONT 8
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      T-CLAIMTRN.RIAmt COLUMN-LABEL "Share Amount" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      T-CLAIMTRN.XLossPaid COLUMN-LABEL "Amount Paid" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      T-CLAIMTRN.XLossRecovery COLUMN-LABEL "Recovered" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      T-CLAIMTRN.ClaimEval COLUMN-LABEL "Total Claim" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-CLAIMTRN.Recovered COLUMN-LABEL "Total Recovered" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
      T-CLAIMTRN.NetClaim COLUMN-LABEL "Net Claim" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-CLAIMTRN.OSClaim COLUMN-LABEL "O/S Claim" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      T-CLAIMTRN.OSRecovery COLUMN-LABEL "O/S Recovery" FORMAT ">>>,>>>,>>>,>>9.99<"
            COLUMN-FGCOLOR 1 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
ENABLE
      T-CLAIMTRN.RIAmt
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 130.6 BY 6.67
         BGCOLOR 15 FGCOLOR 4  EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Bn_Distribute AT ROW 1.14 COL 85.4
     Bn_Edit AT ROW 1.14 COL 99.2
     Bn_RemoveRI AT ROW 1.14 COL 119.2
     LC_Transaction AT ROW 1.24 COL 1.4 NO-LABEL
     LC_Notes AT ROW 2.52 COL 85.4 NO-LABEL
     MAIN-BRW AT ROW 3.29 COL 1.4
     LL_XoLoss AT ROW 5.52 COL 86.6
     LL_Covered AT ROW 5.52 COL 117.8
     LD_XLMaxLiability AT ROW 6.33 COL 105.4 COLON-ALIGNED
     LD_XoLoss AT ROW 7.38 COL 105.4 COLON-ALIGNED
     LI_ApplyXoLoss AT ROW 8.67 COL 90.4 NO-LABEL
     RB_FacType AT ROW 11.19 COL 47 NO-LABEL
     RI-BRW AT ROW 13.24 COL 1.8
     LC_UserNotes AT ROW 20.05 COL 8.4 NO-LABEL
     LC_RINotes AT ROW 20.05 COL 85.8 NO-LABEL
     Btn_Done AT ROW 20.05 COL 119.6
     Btn_Cancel AT ROW 21.76 COL 119.6
     LC_Carrier AT ROW 9.48 COL 1.6 NO-LABEL
     cRectHdr AT ROW 10.43 COL 1 COLON-ALIGNED NO-LABEL
     LD_XoLossPaid AT ROW 11.43 COL 19.4 COLON-ALIGNED
     LD_XoLossRecovery AT ROW 12.19 COL 19.4 COLON-ALIGNED
     cUserNotes AT ROW 20.1 COL 1.8 NO-LABEL
     cRectangle AT ROW 10.76 COL 1.8
     RECT-85 AT ROW 10.76 COL 44.8
     RECT-83 AT ROW 5.81 COL 85.4
     " Cession Type" VIEW-AS TEXT
          SIZE 14.6 BY .62 AT ROW 10.43 COL 46
     SPACE(72.19) SKIP(12.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Claim Transaction Facultative Cession...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: S-FACESS T "?" NO-UNDO ims FACESS
      ADDITIONAL-FIELDS:
          FIELD Updated AS LOG FORMAT "yes/no"
          FIELD Covered AS LOG FORMAT "yes/no"
          FIELD Shares  AS CHAR FORMAT "X(100)"
          FIELD UserNotes AS CHAR FORMAT "X(100)"
          FIELD ManualCess AS LOG FORMAT "yes/no"
          FIELD XLossApplied AS LOG FORMAT "yes/"
          FIELD XLossFac     AS LOG FORMAT "yes/"
          FIELD XLossShare   AS DEC FORMAT ">>9.99%"
          FIELD XLossAmount  AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossSAR     AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossPaid    AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD RIShare  LIKE FACESS.CededPrem
          FIELD RIOrder  AS INT FORMAT ">9"
      END-FIELDS.
      TABLE: T-CLAIMTRN T "?" NO-UNDO ims CLAIMTRN
      ADDITIONAL-FIELDS:
          FIELD PIN LIKE FACESS.PIN
          FIELD RISAR AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD CoverSAR AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD RIAmt AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
          FIELD RecDesc  AS CHAR FORMAT "X(60)"
          FIELD ManualCess AS LOG FORMAT "yes/no"
          FIELD OrgShare AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossPaid    AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
          FIELD XLossRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
          FIELD ClaimEval AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD RecovEval AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD Recovered AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
          FIELD NetClaim AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
          FIELD NetPaid AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
          FIELD OSClaim AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
          FIELD OSRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
          INDEX PINDEX PIN Class_Code Cover
      END-FIELDS.
      TABLE: T-FACESS T "SHARED" NO-UNDO ims FACESS
      ADDITIONAL-FIELDS:
          FIELD Updated AS LOG FORMAT "yes/no"
          FIELD Covered AS LOG FORMAT "yes/no"
          FIELD Shares  AS CHAR FORMAT "X(100)"
          FIELD UserNotes AS CHAR FORMAT "X(100)"
          FIELD ManualCess AS LOG FORMAT "yes/no"
          FIELD XLossApplied AS LOG FORMAT "yes/"
          FIELD XLossFac     AS LOG FORMAT "yes/"
          FIELD XLossShare   AS DEC FORMAT ">>9.99%"
          FIELD XLossAmount  AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossSAR     AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossPaid    AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD RIShare  LIKE FACESS.CededPrem
          FIELD RIOrder  AS INT FORMAT ">9"
          FIELD XLNotes AS CHAR FORMAT "X(800)"
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Notes Dialog-Frame */
/* BROWSE-TAB RI-BRW RB_FacType Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Distribute IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Edit IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_RemoveRI IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE cRectangle IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       cRectangle:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN cRectHdr IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cRectHdr:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN cUserNotes IN FRAME Dialog-Frame
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN LC_Carrier IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LC_Carrier:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR EDITOR LC_Notes IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR EDITOR LC_RINotes IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_RINotes:HIDDEN IN FRAME Dialog-Frame           = TRUE
       LC_RINotes:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

ASSIGN 
       LC_Transaction:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR FILL-IN LD_XLMaxLiability IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_XLMaxLiability:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_XoLoss IN FRAME Dialog-Frame
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LD_XoLossPaid IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LD_XoLossPaid:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_XoLossRecovery IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       LD_XoLossRecovery:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR RADIO-SET LI_ApplyXoLoss IN FRAME Dialog-Frame
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RECTANGLE RECT-83 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-85 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       RI-BRW:NUM-LOCKED-COLUMNS IN FRAME Dialog-Frame     = 2.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-FACESS SHARE-LOCK,
      EACH PERSONS OF T-FACESS NO-LOCK
        BY T-FACESS.RIOrder.
     _END_FREEFORM
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RI-BRW
/* Query rebuild information for BROWSE RI-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-CLAIMTRN NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Query            is NOT OPENED
*/  /* BROWSE RI-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Claim Transaction Facultative Cession... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Claim Transaction Facultative Cession... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Distribute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Distribute Dialog-Frame
ON CHOOSE OF Bn_Distribute IN FRAME Dialog-Frame /* Distribute */
DO:
   IF NOT LL_Covered THEN DO:
      LL_Work = NO.
      MESSAGE "Attention! Risk IS NOT Covered" SKIP(1)
              "Sure you want to Proceed?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   ASSIGN T-FACESS.RIShare = ROUND(PD_Amount * T-FACESS.CededPct / 100,2)
          T-FACESS.CededPrem = T-FACESS.RIShare.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit Dialog-Frame
ON CHOOSE OF Bn_Edit IN FRAME Dialog-Frame /* Manual Cessions */
DO:
   IF NOT PL_XoLossFac /* OR
      cTrnType < "4" */ THEN DO:    /* Claim Fees */
      ASSIGN Bn_Edit:SENSITIVE = no
             T-FACESS.CededPrem:READ-ONLY IN BROWSE MAIN-BRW = no
             T-FACESS.ManualCess = yes.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      ASSIGN Bn_Edit:SENSITIVE = no
             T-CLAIMTRN.RIAmt:READ-ONLY IN BROWSE RI-BRW = no
             T-FACESS.ManualCess = yes
             T-CLAIMTRN.ManualCess = yes
             T-CLAIMTRN.OrgShare = (IF T-CLAIMTRN.OrgShare = 0 THEN T-CLAIMTRN.RIAmt ELSE T-CLAIMTRN.OrgShare).
      APPLY "ENTRY" TO RI-BRW.   
   END.
   MAIN-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_RemoveRI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RemoveRI Dialog-Frame
ON CHOOSE OF Bn_RemoveRI IN FRAME Dialog-Frame /* Remove */
DO:
   ASSIGN T-FACESS.RIShare = 0
          T-FACESS.CededPrem = 0
          T-FACESS.UserNotes = "".
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   /* RESTORE T-FACESS FROM S-FACESS */
   CLOSE QUERY MAIN-BRW.
   CLOSE QUERY RI-BRW.
   FOR EACH T-FACESS:
       DELETE T-FACESS.
   END.
   FOR EACH S-FACESS:
       CREATE T-FACESS.
       BUFFER-COPY S-FACESS
                TO T-FACESS.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Done Dialog-Frame
ON CHOOSE OF Btn_Done IN FRAME Dialog-Frame /* Done */
DO:
   DEF VAR LD_TotFac AS DEC NO-UNDO.
   DEF VAR LL_Error  AS LOG NO-UNDO.
   DEF VAR cClaimList AS CHAR NO-UNDO.
   DEF VAR nClasses AS INT NO-UNDO.
   DEF VAR i AS INT NO-UNDO.
   DEF VAR cClassData AS CHAR NO-UNDO.
   DEF VAR cClass AS CHAR NO-UNDO.
   
   ASSIGN LD_Total = 0
          LD_TotFac = 0
          LL_Error  = no.
   FOR EACH T-FACESS:
       IF PL_XoLossFac /* AND
          cTrnType > "3" */ THEN DO:
          ASSIGN T-FACESS.CededPrem = 0
                 cClaimList = "".
          FOR EACH T-CLAIMTRN WHERE T-CLAIMTRN.PIN = T-FACESS.PIN NO-LOCK:
              ASSIGN T-FACESS.CededPrem = T-FACESS.CededPrem + T-CLAIMTRN.RIAmt
                     T-CLAIMTRN.OrgShare = (IF T-CLAIMTRN.RIAmt = T-CLAIMTRN.OrgShare THEN 0 ELSE T-CLAIMTRN.OrgShare)
                     T-CLAIMTRN.ManualCess = (cTrnType < "4") OR (cTrnType > "3" AND T-CLAIMTRN.OrgShare <> 0)
                     cClaimList = cClaimList + "|" + 
                                  T-CLAIMTRN.Class_Code + "," + 
                                  STRING(T-CLAIMTRN.ManualCess,"yes/no") + "," +
                                  TRIM(STRING(T-CLAIMTRN.RIAmt,"->>>>>>>>>>>9.99<")) + "," +
                                  TRIM(STRING(T-CLAIMTRN.OrgShare,">>>>>>>>>>>9")) + "," +
                                  TRIM(STRING(T-CLAIMTRN.XLossPaid,"->>>>>>>>>>>9.99<")) + "," +
                                  TRIM(STRING(T-CLAIMTRN.XLossRecovery,"->>>>>>>>>>>9.99<")).
          END.
          ASSIGN cClaimList = (IF cClaimList <> "" THEN SUBSTR(cClaimList,2) ELSE "")
                 T-FACESS.XLNotes = cClaimList.
       END.
       IF T-FACESS.CededPrem <> 0 THEN DO:
          ASSIGN LD_Total  = LD_Total + T-FACESS.CededPrem
                 LD_TotFac = LD_TotFac + ROUND(PD_Amount * T-FACESS.CededPct / 100, 2).
          IF PL_XoLossFac AND
             cTrnType = "5" AND
             (T-FACESS.CededPrem + T-FACESS.XLossRecovery) > T-FACESS.XLossPaid THEN DO:
             MESSAGE "ATTENTION!" SKIP(1)
                     "Recovery Granted to R/I PIN:" T-FACESS.PIN SKIP
                     "    is Greater than what was Paid!" SKIP(1)
                     " - Claim Paid:" TRIM(STRING(T-FACESS.XLossPaid, ">>>,>>>,>>>,>>9")) SKIP
                     " - Recovering:" TRIM(STRING((T-FACESS.CededPrem + T-FACESS.XLossRecovery), ">>>,>>>,>>>,>>9")) SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             LL_Error = yes.
          END.
       END.
   END.
   IF LL_Error THEN RETURN NO-APPLY.
   IF LD_Total > PD_Amount THEN DO:
      MESSAGE "Total Facultative Amount is > Claim Transaction Amount!" SKIP(1) 
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF NOT PL_XoLossFac AND
      LD_Total > LD_TotFac THEN DO:
      MESSAGE "Facultative Total Amount > Total Share" TRIM(STRING(LD_TotFac,">>>,>>>,>>>,>>9.99<")) SKIP(1) 
         VIEW-AS ALERT-BOX WARNING.
   END.
   IF LD_Total = 0 THEN DO:
      LL_Work = no.
      MESSAGE "ATTENTION!" SKIP(1)
              "Total Facultative Share Entered is NIL!" SKIP(1)
              "This means that Facultative R/I Carriers will not" SKIP
              "have any Share in this Transaction." SKIP(1)
              "Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Facultative Share is NIL!"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   DISABLE Bn_Distribute Bn_RemoveRI WITH FRAME Dialog-Frame.
   FOR EACH T-FACESS:
       ASSIGN T-FACESS.Updated = yes.
       IF NOT PL_XoLossFac THEN DO:
          T-FACESS.Shares  = LC_Transaction + 
                             " x " + TRIM(STRING(T-FACESS.CededPct,">>9.99%")) +
                             " = " +
                             TRIM(STRING(T-FACESS.CededPrem,"->>>,>>>,>>>,>>9.99<")) + 
                             " " + PC_Currency +
                             (IF T-FACESS.XLossApplied THEN " X/Loss applied." ELSE "").
       END.
       ELSE DO:
          T-FACESS.Shares  = LC_Transaction + 
                             " - " + TRIM(STRING(T-FACESS.CededPrem,"->>>,>>>,>>>,>>9.99<")) + " " + PC_Currency +
                             " Based on a Maximum Liability of:" + 
                             TRIM(STRING(T-FACESS.XLossSAR,">>>,>>>,>>>,>>9")) + " " + PC_Currency +
                             " in Excess of: " +
                             TRIM(STRING(T-FACESS.XLossAmount,">>>,>>>,>>>,>>9")) + " " + PC_Currency +
                             ". " +
                             (IF cTrnType = "5" 
                                 THEN ("X/L Claim Payments: " +
                                       TRIM(STRING(T-FACESS.XLossPaid,">>>,>>>,>>>,>>9")) + " " + PC_Currency)
                                 ELSE "")
                             .
          ASSIGN nClasses = NUM-ENTRIES(T-FACESS.XLNotes,"|").
          DO i = 1 TO nClasses:
             ASSIGN cClassData = ENTRY(i,T-FACESS.XLNotes,"|")
                    cClass = ENTRY(1,cClassData).
             FIND CLOFBUS WHERE CLOFBUS.Class_Code = cClass NO-LOCK NO-ERROR.
             ASSIGN cClass = (IF AVAILABLE CLOFBUS THEN CLOFBUS.Class_Desc ELSE ("Class: " + cClass))
                    T-FACESS.Shares = T-FACESS.Shares + chr(10) +
                                      " - " + cClass + " Amount: " +
                                        TRIM(STRING(DECIMAL(ENTRY(3,cClassData)),"->>>,>>>,>>>,>>9.99<")) + " " + PC_Currency.
             IF ENTRY(2,cClassData) = "yes" THEN DO:
                T-FACESS.Shares = T-FACESS.Shares + " (as Manual Cession, with Original Share: " +
                                                    TRIM(STRING(DECIMAL(ENTRY(4,cClassData)),"->>>,>>>,>>>,>>9.99<")) + " " + PC_Currency + ")".
             END.
          END.
          MESSAGE "Order:" T-FACESS.RIOrder "PIN:" T-FACESS.PIN SKIP(1)
                  "Share:" T-FACESS.Shares SKIP(2)
                  "X/L Notes:" T-FACESS.XLNotes.
       END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_UserNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_UserNotes Dialog-Frame
ON LEAVE OF LC_UserNotes IN FRAME Dialog-Frame
DO:
   ASSIGN LC_UserNotes
          T-FACESS.UserNotes = LC_UserNotes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_ApplyXoLoss
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ApplyXoLoss Dialog-Frame
ON VALUE-CHANGED OF LI_ApplyXoLoss IN FRAME Dialog-Frame
DO:
   ASSIGN LI_ApplyXoLoss
          T-FACESS.XLossApplied = (IF LI_ApplyXoLoss = 1 THEN yes ELSE no)
          T-FACESS.CededPrem = 0
          T-FACESS.ManualCess = no.
   RUN SetRIAmounts (yes).
   MAIN-BRW:REFRESH().
   RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Covered
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Covered Dialog-Frame
ON VALUE-CHANGED OF LL_Covered IN FRAME Dialog-Frame /* Covered */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_XoLoss
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_XoLoss Dialog-Frame
ON VALUE-CHANGED OF LL_XoLoss IN FRAME Dialog-Frame /* Excess of Loss */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON ENTRY OF MAIN-BRW IN FRAME Dialog-Frame
DO:
    {incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Dialog-Frame
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Dialog-Frame
DO:
    RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_FacType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_FacType Dialog-Frame
ON VALUE-CHANGED OF RB_FacType IN FRAME Dialog-Frame
DO:
   DISPLAY RB_FacType WITH FRAME {&FRAME-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RI-BRW
&Scoped-define SELF-NAME RI-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RI-BRW Dialog-Frame
ON ENTRY OF RI-BRW IN FRAME Dialog-Frame
DO:
    {incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RI-BRW Dialog-Frame
ON VALUE-CHANGED OF RI-BRW IN FRAME Dialog-Frame
DO:
    RUN OVC-RI-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   RUN SetFrame.
   RUN enable_UI.
   RUN ComputeCessions.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Btn_Cancel 
         OR CHOOSE OF Btn_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ApplyXoLoss Dialog-Frame 
PROCEDURE ApplyXoLoss :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   IF NOT T-FACESS.XLossApplied THEN DO:
      ASSIGN T-FACESS.CededPrem = T-FACESS.RIShare.
      RETURN "".
   END.
   IF PL_XoLossFac THEN DO:
      IF cTrnType = "5" THEN RETURN "".
      IF LD_XLossClaim > 0 THEN DO:
         /* MESSAGE "Before:" LD_XLossClaim SKIP T-FACESS.XLossSAR. */
         ASSIGN T-FACESS.CededPrem = MINIMUM(LD_XLossClaim, T-FACESS.XLossSAR)
                LD_XLossClaim      = LD_XLossClaim - T-FACESS.CededPrem
                T-FACESS.CededPrem = T-FACESS.CededPrem - T-FACESS.XLossPaid.
         /* MESSAGE "After:" T-FACESS.CededPrem SKIP LD_XLossClaim. */
      END.
      ELSE DO:
         /* MESSAGE "Zero:" T-FACESS.CededPrem SKIP LD_XLossClaim. */
         ASSIGN T-FACESS.CededPrem = 0.
      END.
   END.
   ELSE DO:
      IF PC_Transaction BEGINS "Claim" THEN DO:
         IF LD_XoLoss >= T-FACESS.RIShare THEN DO:
            ASSIGN T-FACESS.CededPrem = 0.
         END.
         ELSE DO:
            ASSIGN T-FACESS.CededPrem = T-FACESS.RIShare - LD_XoLoss.
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeCessions Dialog-Frame 
PROCEDURE ComputeCessions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   GET FIRST MAIN-BRW.
   DO WHILE AVAILABLE T-FACESS:
      ASSIGN LC_Covers = ENTRY(2, T-FACESS.CoversList, "|")
             LC_SAR    = ENTRY(3, T-FACESS.CoversList, "|")
             LD_OrgAmount = T-FACESS.CededPrem.
      RUN SetRIAmounts (no).
      GET NEXT MAIN-BRW.
   END.
   GET FIRST MAIN-BRW.
   IF AVAILABLE T-FACESS THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(T-FACESS) NO-ERROR.
   END.
   MAIN-BRW:REFRESH().
   APPLY "ENTRY" TO MAIN-BRW.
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
  DISPLAY LC_Transaction LL_XoLoss LL_Covered LD_XoLoss LI_ApplyXoLoss 
          RB_FacType LC_UserNotes cUserNotes 
      WITH FRAME Dialog-Frame.
  ENABLE LC_Transaction MAIN-BRW LL_XoLoss LL_Covered RB_FacType RI-BRW 
         LC_UserNotes Btn_Done Btn_Cancel cUserNotes 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetPayments Dialog-Frame 
PROCEDURE GetPayments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cType  AS CHAR NO-UNDO.
DEF VAR iSign  AS INT NO-UNDO.
DEF VAR nEntries AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cClassData AS CHAR NO-UNDO.
DEF VAR cClass AS CHAR NO-UNDO.

DO WITH FRAME Dialog-Frame:
   iSign = (IF cType < "5" THEN 7 ELSE 8).
   FOR EACH CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                       AND CLAIMDET.RecType = cType
                       AND CLAIMDET.Cancelled = no
                       AND CLAIMDET.CancelSerial = 0 NO-LOCK,
       EACH FACESS WHERE FACESS.Pol_SerNo = CLAIMS.Pol_SerNo
                     AND FACESS.CSerNo = CLAIMDET.ClaimSerial
                     AND FACESS.CSign  = iSign NO-LOCK:
       FIND T-FACESS WHERE T-FACESS.PIN = FACESS.PIN NO-ERROR.
       
       IF AVAILABLE T-FACESS THEN DO:
          nEntries = NUM-ENTRIES(FACESS.ClassList,"|").
          IF cType < "5" THEN DO:
             T-FACESS.XLossPaid = T-FACESS.XLossPaid + ABSOLUTE(FACESS.CededPrem).
          END.
          ELSE DO:
             T-FACESS.XLossRecovery = T-FACESS.XLossRecovery + ABSOLUTE(FACESS.CededPrem).
          END.
          DO i = 1 TO nEntries:
             ASSIGN cClassData = ENTRY(i,FACESS.ClassList,"|")
                    cClass = ENTRY(1, cClassData).
             FIND T-CLAIMTRN WHERE T-CLAIMTRN.PIN = T-FACESS.PIN
                               AND T-CLAIMTRN.Class_Code = cClass NO-ERROR.
             IF AVAILABLE T-CLAIMTRN THEN DO:
                IF cType < "5" THEN
                   T-CLAIMTRN.XLossPaid = T-CLAIMTRN.XLossPaid + ABSOLUTE(DECIMAL(ENTRY(3,cClassData))).
                ELSE
                   T-CLAIMTRN.XLossRecovery = T-CLAIMTRN.XLossRecovery + ABSOLUTE(DECIMAL(ENTRY(3,cClassData))).
             END.
          END.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW Dialog-Frame 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    IF AVAILABLE T-FACESS THEN DO:
       ASSIGN LC_Covers = ENTRY(2, T-FACESS.CoversList, "|")
              LC_SAR    = ENTRY(3, T-FACESS.CoversList, "|")
              LC_Notes  = T-FACESS.CessNotes
              LD_OrgAmount = T-FACESS.CededPrem
              LL_Covered = T-FACESS.Covered
              LD_XoLoss = 0
              T-FACESS.CededPrem:READ-ONLY IN BROWSE MAIN-BRW = NOT T-FACESS.ManualCess.
       IF NUM-ENTRIES(T-FACESS.CoversList, "|") > 3 THEN DO:
          LD_XoLoss = DECIMAL(ENTRY(4, T-FACESS.CoversList, "|")).
       END.
       ASSIGN LL_XoLoss = (LD_XoLoss > 0)
              LI_ApplyXoLoss = (IF T-FACESS.XLossApplied OR 
                                   PL_XoLossFac THEN 1 ELSE 2).
       IF LL_XoLoss THEN DO:
          DISPLAY {&LIST-3} WITH FRAME Dialog-Frame.
          ENABLE  LI_ApplyXoLoss WHEN NOT PL_XoLossFac
            WITH FRAME Dialog-Frame.
       END.
       ELSE DO:
          DISPLAY {&LIST-3} WITH FRAME Dialog-Frame.
          DISABLE LI_ApplyXoLoss WITH FRAME Dialog-Frame.
       END.
       IF PL_XoLossFac THEN DO:
          ASSIGN T-FACESS.CededPrem:READ-ONLY IN BROWSE MAIN-BRW = yes
                 T-FACESS.CededPrem = 0
                 T-FACESS.XLossSAR = 0
                 T-FACESS.ManualCess = no.
          FOR EACH T-CLAIMTRN WHERE T-CLAIMTRN.PIN = T-FACESS.PIN:
              ASSIGN T-FACESS.CededPrem = T-FACESS.CededPrem + T-CLAIMTRN.RIAmt
                     T-CLAIMTRN.OrgShare = (IF T-CLAIMTRN.RIAmt = T-CLAIMTRN.OrgShare THEN 0 ELSE T-CLAIMTRN.OrgShare)
                     T-CLAIMTRN.ManualCess = (cTrnType < "4") OR (cTrnType > "3" AND T-CLAIMTRN.OrgShare <> 0)
                     T-FACESS.ManualCess = T-FACESS.ManualCess OR T-CLAIMTRN.ManualCess
                     T-FACESS.XLossSAR = T-FACESS.XLossSAR + T-CLAIMTRN.RISAR.
          END.
          ASSIGN LD_XLMaxLiability = T-FACESS.XLossSAR
                 LD_XoLossPaid     = T-FACESS.XLossPaid
                 LD_XoLossRecovery = T-FACESS.XLossRecovery.
          DISPLAY cRectHdr cRectangle
                  LD_XLMaxLiability
                  LD_XoLossPaid 
                  LD_XoLossRecovery
             WITH FRAME Dialog-Frame.
          DISPLAY T-FACESS.CededPrem WITH BROWSE MAIN-BRW.
       END.
       RUN SetRIAmounts (yes).
       DISPLAY T-FACESS.CededPrem WITH BROWSE MAIN-BRW.
       ASSIGN Bn_Distribute:SENSITIVE = NOT PL_XoLossFac AND NOT T-FACESS.Covered AND (T-FACESS.CededPrem = 0)
              Bn_Edit:SENSITIVE = LL_CanSetManual AND NOT PL_XoLossFac
              Bn_RemoveRI:SENSITIVE = NOT T-FACESS.Covered AND (T-FACESS.CededPrem <> 0)
              LC_Carrier = TRIM(STRING(T-FACESS.PIN,">>>>>>>9")) + " - " + PERSONS.FirstName
              RI-BRW:TOOLTIP = PERSONS.FirstName + " Share"
              LC_UserNotes = T-FACESS.UserNotes
              /* LD_XoLoss = 0 */
              .
       IF LC_Notes <> "" THEN
          LC_Notes:TOOLTIP = (IF PERSONS.Maiden = "" 
                                 THEN PERSONS.FirstName 
                                 ELSE PERSONS.Maiden) +
                             " Cession Notes".
       ELSE
          LC_Notes:TOOLTIP = "".
       DISPLAY LC_Notes LC_Carrier cUserNotes LC_UserNotes LL_XoLoss LD_XoLoss
               LL_Covered
          WITH FRAME Dialog-Frame.
       ENABLE LC_Notes
          WITH FRAME Dialog-Frame.
       IF T-FACESS.CededPrem > 0 THEN DO:
          ENABLE LC_UserNotes WITH FRAME Dialog-Frame.
       END.
       ELSE DO:
          DISABLE LC_UserNotes WITH FRAME Dialog-Frame.
       END.
       IF LL_Covered AND NOT T-FACESS.ManualCess THEN DO:
          LC_RINotes = "".
       END.
       ELSE DO:
          LC_RINotes = "".
          IF NOT LL_Covered THEN
             LC_RINotes = "- Claim is NOT COVERED." + chr(10).
          IF T-FACESS.ManualCess THEN
             LC_RINotes = LC_RINotes + "- Manual Cession is APPLIED.".
       END.
       IF LC_RINotes <> "" THEN DO:
          DISPLAY LC_RINotes WITH FRAME Dialog-Frame.
          ENABLE  LC_RINotes WITH FRAME Dialog-Frame.
       END.
       ELSE DO:
          HIDE LC_RINotes IN FRAME Dialog-Frame.
       END.
    END.
    ELSE DO:
       HIDE LC_Notes RI-BRW Btn_Done Bn_Distribute Bn_Edit Bn_RemoveRI LC_Carrier
            LC_UserNotes cUserNotes LL_XoLoss LD_XoLoss {&LIST-3} LL_Covered
            LC_RINotes IN FRAME Dialog-Frame.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-RI-BRW Dialog-Frame 
PROCEDURE OVC-RI-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    IF AVAILABLE T-CLAIMTRN THEN DO:
       ASSIGN Bn_Edit:SENSITIVE = LL_CanSetManual AND PL_XoLossFac
              T-CLAIMTRN.RIAMT:READ-ONLY IN BROWSE RI-BRW = NOT T-CLAIMTRN.ManualCess
              T-CLAIMTRN.ManualCess = (cTrnType < "4") OR (cTrnType > "3" AND T-CLAIMTRN.OrgShare <> 0)
              LC_RINotes = (IF T-CLAIMTRN.ManualCess
                               THEN ("- Manual Cession is APPLIED. Original Amt: " + 
                                     TRIM(STRING(T-CLAIMTRN.OrgShare,">>>,>>>,>>>,>>9")))
                               ELSE "").
       DISPLAY LC_RINotes WITH FRAME Dialog-Frame.
    END.
    ELSE DO:
       Bn_Edit:SENSITIVE = no.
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
DEF VAR dSumAtRisk    AS DEC  NO-UNDO.
DEF VAR nEntries AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cClassData AS CHAR NO-UNDO.
DEF VAR cClass AS CHAR NO-UNDO.
DEF VAR dExcess AS DEC  NO-UNDO.
DEF VAR dMaxLiab AS DEC  NO-UNDO.
DEF VAR dClaimAmt AS DEC  NO-UNDO.
DEF VAR dRIClaimAmt AS DEC  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   RUN lib\CanDoIt.p  ("CLAIMS", "FAC-MANUAL-CESS", OUTPUT LL_CanSetManual).
   CASE PC_Transaction:
        WHEN "Expert Fees"    THEN cTrnType = "2".
        WHEN "Legal Fees"     THEN cTrnType = "3".
        WHEN "Claim Payment"  THEN cTrnType = "4".
        WHEN "Claim Recovery" THEN cTrnType = "5".
   END CASE.
   ASSIGN LD_TotalClaim = PD_Amount + PD_OldClaim
          LC_Transaction = " " + PC_Transaction + ": " + TRIM(STRING(PD_Amount,"->>>,>>>,>>>,>>9.99<")) + " " + PC_Currency + chr(10) +
             " out of a Total: " + TRIM(STRING(LD_TotalClaim,"->>>,>>>,>>>,>>9.99<")) + " " + PC_Currency
          LL_Work = no
          T-FACESS.CededPrem:READ-ONLY IN BROWSE MAIN-BRW = yes
          RB_FacType = PL_XoLossFac.
   
   IF NOT PL_XoLossFac THEN DO:
      T-CLAIMTRN.RIAmt:READ-ONLY IN BROWSE RI-BRW = yes.
      FOR EACH ST-CLAIMTRN NO-LOCK,
          EACH COVERAGE WHERE COVERAGE.Cover = ST-CLAIMTRN.Cover NO-LOCK:
          CREATE T-CLAIMTRN.
          BUFFER-COPY ST-CLAIMTRN
                   TO T-CLAIMTRN
               ASSIGN T-CLAIMTRN.RISAR = 0
                      T-CLAIMTRN.CoverSAR = 0
                      T-CLAIMTRN.RIAmt = 0
                      T-CLAIMTRN.ClaimAmt = 0
                      T-CLAIMTRN.RecoveryEval = 0
                      T-CLAIMTRN.PIN = 0
                      T-CLAIMTRN.Class_Code = "XXX"
                      T-CLAIMTRN.RecDesc = ST-CLAIMTRN.Cover + " - " + COVERAGE.Eng_Desc.
          IF PC_Transaction BEGINS "Claim" THEN DO:
             IF ST-CLAIMTRN.ClaimAmt <> 0 THEN
                T-CLAIMTRN.ClaimAmt = ST-CLAIMTRN.ClaimAmt.
             ELSE
                IF ST-CLAIMTRN.RecoveryEval <> 0 THEN
                   T-CLAIMTRN.ClaimAmt = ST-CLAIMTRN.RecoveryEval.
          END.
      END.
   END.
   ELSE DO:  /* Excess of Loss Cession */
      ASSIGN T-CLAIMTRN.RIAmt:READ-ONLY IN BROWSE RI-BRW = yes
             T-CLAIMTRN.CoverSAR:LABEL IN BROWSE RI-BRW = "in Excess of"
             T-CLAIMTRN.RIAmt:LABEL IN BROWSE RI-BRW = "on X/L basis".
      FOR EACH T-FACESS:
          ASSIGN nEntries = NUM-ENTRIES(T-FACESS.CoversList, "|")
                 T-FACESS.Covered = yes
                 T-FACESS.CededPrem = 0.
          DO i = 6 TO nEntries:
             ASSIGN cClassData = ENTRY(i,T-FACESS.CoversList, "|")
                    cClass   = ENTRY(1,cClassData)
                    dExcess  = DECIMAL(ENTRY(3,cClassData))
                    dMaxLiab = DECIMAL(ENTRY(4,cClassData)).
             IF cTrnType > "3" THEN DO:
                FOR EACH ST-CLAIMTRN WHERE ST-CLAIMTRN.Class_Code = cClass NO-LOCK,
                    EACH CLOFBUS WHERE CLOFBUS.Class_Code = ST-CLAIMTRN.Class_Code NO-LOCK:
                    FIND T-CLAIMTRN WHERE T-CLAIMTRN.PIN = T-FACESS.PIN
                                      AND T-CLAIMTRN.Class_Code = cClass
                                      AND T-CLAIMTRN.Cover = "" NO-ERROR.
                    IF NOT AVAILABLE T-CLAIMTRN THEN DO:
                       CREATE T-CLAIMTRN.
                       BUFFER-COPY ST-CLAIMTRN
                                TO T-CLAIMTRN
                            ASSIGN T-CLAIMTRN.RISAR = dMaxLiab
                                   T-CLAIMTRN.CoverSAR = dExcess
                                   T-CLAIMTRN.RIAmt = 0
                                   T-CLAIMTRN.ClaimAmt = 0
                                   T-CLAIMTRN.RecoveryEval = 0
                                   T-CLAIMTRN.RecDesc = CLOFBUS.Class_Desc
                                   T-CLAIMTRN.Cover = ""
                                   T-CLAIMTRN.ManualCess = no
                                   T-CLAIMTRN.PIN = T-FACESS.PIN.
                   END.
                   CASE cTrnType:
                        WHEN "4" THEN T-CLAIMTRN.ClaimAmt = T-CLAIMTRN.ClaimAmt + ST-CLAIMTRN.ClaimAmt.
                        WHEN "5" THEN T-CLAIMTRN.ClaimAmt = T-CLAIMTRN.ClaimAmt + ST-CLAIMTRN.RecoveryEval.
                        OTHERWISE     T-CLAIMTRN.ClaimAmt = 0.
                   END.
                END.
             END.
             ELSE DO:  /* No ST-CLAIMTRN When Fees */
                FIND CLOFBUS WHERE CLOFBUS.Class_Code = cClass NO-LOCK NO-ERROR.
                IF AVAILABLE CLOFBUS THEN DO:
                    FIND T-CLAIMTRN WHERE T-CLAIMTRN.PIN = T-FACESS.PIN
                                      AND T-CLAIMTRN.Class_Code = cClass
                                      AND T-CLAIMTRN.Cover = "" NO-ERROR.
                    IF NOT AVAILABLE T-CLAIMTRN THEN DO:
                       CREATE T-CLAIMTRN.
                       ASSIGN T-CLAIMTRN.PIN = T-FACESS.PIN
                              T-CLAIMTRN.Class_Code = cClass
                              T-CLAIMTRN.Cover = ""
                              T-CLAIMTRN.RISAR = dMaxLiab
                              T-CLAIMTRN.CoverSAR = dExcess
                              T-CLAIMTRN.RIAmt = 0
                              T-CLAIMTRN.ClaimAmt = 0
                              T-CLAIMTRN.RecoveryEval = 0
                              T-CLAIMTRN.RecDesc = CLOFBUS.Class_Desc
                              T-CLAIMTRN.ManualCess = no.
                   END.
                END.
             END.
          END.
      END.
      IF cTrnType > "3" THEN DO:
         RUN GetPayments(cTrnType).
         /* Distribute */
         FOR EACH ST-CLAIMTRN NO-LOCK,
             EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                            AND CLAIMRI.RecType = "2" 
                            AND CLAIMRI.CoverClass = ST-CLAIMTRN.Class_Code NO-LOCK
             BREAK BY ST-CLAIMTRN.Class_Code:
             IF FIRST-OF(ST-CLAIMTRN.Class_Code) THEN DO:
                IF cTrnType = "4" THEN DO: /* Claim Payment */
                   ASSIGN dClaimAmt = CLAIMRI.ClaimEval.
                   FOR EACH T-FACESS BY RIORDER:
                       T-FACESS.CededPrem = 0.
                       FOR EACH T-CLAIMTRN WHERE T-CLAIMTRN.PIN = T-FACESS.PIN
                                             AND T-CLAIMTRN.Class_Code = ST-CLAIMTRN.Class_Code
                                             AND T-CLAIMTRN.Cover = "":
                           ASSIGN dRIClaimAmt = MAXIMUM(0, dClaimAmt - T-CLAIMTRN.CoverSAR)
                                  T-CLAIMTRN.RIAmt = MINIMUM(dRIClaimAmt, T-CLAIMTRN.RISAR)
                                  T-CLAIMTRN.ClaimEval = CLAIMRI.ClaimEval
                                  T-CLAIMTRN.Recovered = CLAIMRI.Recovered
                                  T-CLAIMTRN.NetClaim = T-CLAIMTRN.ClaimEval - CLAIMRI.Recovered
                                  T-CLAIMTRN.NetPaid   = CLAIMRI.ClaimPaid - CLAIMRI.Recovered
                                  T-CLAIMTRN.RecovEval = CLAIMRI.RecovEval
                                  T-CLAIMTRN.OSClaim   = CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid
                                  T-CLAIMTRN.OSRecovery = CLAIMRI.RecovEval - CLAIMRI.Recovered.
                       END.
                   END.
                END.
                ELSE DO:   /* Recovery */
                     dClaimAmt = CLAIMRI.RecovEval.
                     FOR EACH T-FACESS BY RIORDER DESCENDING:
                         T-FACESS.CededPrem = 0.
                         FOR EACH T-CLAIMTRN WHERE T-CLAIMTRN.PIN = T-FACESS.PIN
                                               AND T-CLAIMTRN.Class_Code = ST-CLAIMTRN.Class_Code
                                               AND T-CLAIMTRN.Cover = "":
                             ASSIGN T-CLAIMTRN.RIAmt = MINIMUM(dClaimAmt, (T-CLAIMTRN.XLossPaid - T-CLAIMTRN.XLossRecovery))
                                    dClaimAmt = dClaimAmt - T-CLAIMTRN.RIAmt.
                         END.
                     END.
                END.
             END.
         END.
         IF cTrnType = "4" THEN DO: /* Claim Payment */
            RUN GetPayments("5").  /* Compute Recoveries */
            FOR EACH ST-CLAIMTRN NO-LOCK
                BREAK BY ST-CLAIMTRN.Class_Code:
                IF FIRST-OF(ST-CLAIMTRN.Class_Code) THEN DO:
                   dClaimAmt = 0.
                END.
                dClaimAmt = dClaimAmt + ST-CLAIMTRN.ClaimAmt.
                IF LAST-OF(ST-CLAIMTRN.Class_Code) THEN DO:
                   FOR EACH T-CLAIMTRN WHERE T-CLAIMTRN.Class_Code = ST-CLAIMTRN.Class_Code,
                       EACH T-FACESS   WHERE T-FACESS.PIN = T-CLAIMTRN.PIN
                         BREAK BY T-FACESS.RIORDER:
                       IF FIRST(T-FACESS.RIORDER) THEN DO:
                          IF T-CLAIMTRN.XLossPaid = 0 THEN
                             dClaimAmt = Maximum(0, dClaimAmt - T-CLAIMTRN.CoverSAR). /* Deduce TTY Share */
                       END.
                       ASSIGN T-CLAIMTRN.RIAmt = MAXIMUM(0, T-CLAIMTRN.RIAmt - T-CLAIMTRN.XLossPaid + T-CLAIMTRN.XLossRecovery)
                              T-CLAIMTRN.RIAmt = MINIMUM(T-CLAIMTRN.RIAmt, dClaimAmt)
                              dClaimAmt = dClaimAmt - T-CLAIMTRN.RIAmt
                              T-FACESS.CededPrem = T-FACESS.CededPrem + T-CLAIMTRN.RIAmt.
                   END.
                END.
            END.
         END.
         ELSE DO:   /* Recovery */
            RUN GetPayments("4").  /* Compute Paid Claims */
            FOR EACH ST-CLAIMTRN NO-LOCK
                BREAK BY ST-CLAIMTRN.Class_Code:
                IF FIRST-OF(ST-CLAIMTRN.Class_Code) THEN DO:
                   dClaimAmt = 0.
                END.
                dClaimAmt = dClaimAmt + ST-CLAIMTRN.RecoveryEval.
                IF LAST-OF(ST-CLAIMTRN.Class_Code) THEN DO:
                   FOR EACH T-CLAIMTRN WHERE T-CLAIMTRN.Class_Code = ST-CLAIMTRN.Class_Code,
                       EACH T-FACESS   WHERE T-FACESS.PIN = T-CLAIMTRN.PIN
                         BREAK BY T-FACESS.RIORDER DESCENDING:
                       ASSIGN T-CLAIMTRN.RIAmt = MINIMUM(T-CLAIMTRN.XLossPaid - T-CLAIMTRN.XLossRecovery, dClaimAmt)
                              dClaimAmt = dClaimAmt - T-CLAIMTRN.RIAmt
                              T-FACESS.CededPrem = T-FACESS.CededPrem + T-CLAIMTRN.RIAmt.
                   END.
                END.
            END.
         END.
      END.
   END.
   FOR EACH T-FACESS:
       IF T-FACESS.CoversList = "" OR
          T-FACESS.CoversList = "*" THEN
          ASSIGN T-FACESS.CoversList = "*|*|*|0"
                 T-FACESS.XLossAmount = 0
                 nEntries = NUM-ENTRIES(T-FACESS.CoversList, "|").
       IF T-FACESS.Updated THEN DO:
          LL_Work = yes.
       END.
       ELSE DO:
          ASSIGN T-FACESS.XLossApplied = PL_XoLossFac
                 T-FACESS.XLossAmount  = (IF NUM-ENTRIES(T-FACESS.CoversList,"|") > 3 THEN (Decimal(Entry(4,T-FACESS.CoversList,"|"))) ELSE 0).
       END.
       CREATE S-FACESS.
       BUFFER-COPY T-FACESS
                TO S-FACESS.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRIAmounts Dialog-Frame 
PROCEDURE SetRIAmounts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LL_OpenQuery AS LOG NO-UNDO.

DEF VAR LL_ComputeCededPrem AS LOG NO-UNDO.
DEF VAR cCoverName AS CHAR NO-UNDO.

DO WITH FRAME Dialog-Frame:
   IF PL_XoLossFac THEN DO:
      IF LL_OpenQuery THEN DO:
         OPEN QUERY RI-BRW 
                FOR EACH T-CLAIMTRN WHERE T-CLAIMTRN.PIN = T-FACESS.PIN NO-LOCK.
      END.
      RETURN "".   
   END.
   FOR EACH T-CLAIMTRN:
       IF T-CLAIMTRN.Class_Code = "" THEN
          DELETE T-CLAIMTRN.
       ELSE
          ASSIGN T-CLAIMTRN.RISAR = 0
                 T-CLAIMTRN.RIAmt = 0
                 T-CLAIMTRN.CoverSAR = 0.
   END.
   ASSIGN T-FACESS.Covered = no
          LL_ComputeCededPrem = no.
   IF T-FACESS.RIShare = 0 AND
      NOT T-FACESS.ManualCess THEN 
      LL_ComputeCededPrem = yes.
   IF LC_Covers = "*" THEN DO:
      T-FACESS.Covered = yes.
      FOR EACH T-CLAIMTRN,
          EACH POLATM WHERE POLATM.Pol_SerNo = PI_PolSerNo
                        AND POLATM.SMA_No = PI_SMANo
                        AND POLATM.Cover  = T-CLAIMTRN.Cover NO-LOCK:
          ASSIGN T-CLAIMTRN.RIAmt = ROUND(T-CLAIMTRN.ClaimAmt * T-FACESS.CededPct / 100, 2)
                 T-CLAIMTRN.CoverSAR = POLATM.SI_Amt
                 T-CLAIMTRN.RISAR = ROUND(POLATM.SI_Amt * T-FACESS.CededPct / 100, 0).
          IF PL_XoLossFac THEN DO:
             ASSIGN T-CLAIMTRN.RIAmt = 0.
          END.
          ELSE DO:
             IF LL_ComputeCededPrem THEN
                T-FACESS.RIShare = T-FACESS.RIShare + T-CLAIMTRN.RIAmt.
          END.
      END.
   END.
   ELSE DO:
      DO i = 1 TO NUM-ENTRIES(LC_Covers):
         ASSIGN LC_CoverCode = ENTRY(i, LC_Covers)
                LD_SAR = ROUND(DECIMAL(ENTRY(i, LC_SAR)) * T-FACESS.CededPct / 100, 0).
         FIND T-CLAIMTRN WHERE T-CLAIMTRN.Cover = LC_CoverCode NO-LOCK NO-ERROR.
         IF NOT AVAILABLE T-CLAIMTRN THEN DO:
            CREATE T-CLAIMTRN.
            ASSIGN T-CLAIMTRN.Cover = LC_CoverCode
                   T-CLAIMTRN.Class_Code = ""
                   T-CLAIMTRN.ClaimAmt = 0
                   T-CLAIMTRN.RIAmt = 0
                   T-CLAIMTRN.CoverSAR = DECIMAL(ENTRY(i, LC_SAR)).
         END.
         /* ELSE DO: */
         FIND COVERAGE WHERE COVERAGE.Cover = LC_CoverCode NO-LOCK NO-ERROR.
         cCoverName = LC_CoverCode + " - " + 
                      (IF AVAILABLE COVERAGE THEN COVERAGE.Eng_Desc ELSE "").
            ASSIGN T-CLAIMTRN.RIAmt = MINIMUM(LD_SAR, ROUND(T-CLAIMTRN.ClaimAmt * T-FACESS.CededPct / 100, 2))
                   T-CLAIMTRN.CoverSAR = DECIMAL(ENTRY(i, LC_SAR))
                   T-CLAIMTRN.RecDesc = cCoverName.
            IF PL_XoLossFac THEN DO:
               ASSIGN T-CLAIMTRN.RIAmt = 0.
            END.
            ELSE DO:
               IF LL_ComputeCededPrem THEN
                  T-FACESS.RIShare = T-FACESS.RIShare + T-CLAIMTRN.RIAmt.
            END.
         /* END. */
         ASSIGN T-CLAIMTRN.RISAR = LD_SAR.
         IF T-CLAIMTRN.ClaimAmt > 0 THEN
            T-FACESS.Covered = yes.
      END.
   END.
   IF (PL_XoLossFac AND LD_XLossClaim > 0) OR
      NOT PL_XoLossFac THEN
      RUN ApplyXoLoss.
   IF LL_OpenQuery THEN DO:
      OPEN QUERY RI-BRW 
             FOR EACH T-CLAIMTRN NO-LOCK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

