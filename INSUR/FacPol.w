&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B_POLCOM FOR ims.POLCOM.
DEFINE NEW SHARED TEMP-TABLE T_POLATM NO-UNDO LIKE ims.POLATM.
DEFINE TEMP-TABLE T_POLCOM NO-UNDO LIKE ims.POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
     File: insur\FacPol.w
  Purpose: Policy Facultative Records
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER PI_PolSerNo AS INT NO-UNDO.
&ELSE
{incl\UIBisRun.i}
DEF VAR PI_PolSerNo AS INT NO-UNDO.
FIND LAST FACESS NO-LOCK.
ASSIGN PI_PolSerNo = 107933.
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LL_Cancel       AS LOG   NO-UNDO.
DEF VAR LC_CYCode       AS CHAR  NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LD_Date         AS DATE  NO-UNDO.
DEF VAR CRLF            AS CHAR  NO-UNDO.
DEF VAR MAIN-REC        AS RECID NO-UNDO.
DEF VAR LI_FromSign     AS INT   NO-UNDO.

DEF VAR LI_ToSign       AS INT   NO-UNDO.
DEF VAR LC_CoNat        AS CHAR  NO-UNDO.
DEF VAR LD_XoLoss       AS DEC   NO-UNDO.
DEF VAR LI_RIPIN        AS INT   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FACESS PERSONS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PERSONS.FirstName ~
IF (PERSONS.Nationality = LC_CoNat) THEN ("") ELSE ("yes") FACESS.CSerNo ~
FACESS.CoversList = "" OR FACESS.CoversList = "*" ~
Entry(FACESS.CSign + 1, "Premium,Amendment,Reimbursement,Cancellation,,,,Claim,Recovery") ~
FACESS.CededPct FACESS.CededPrem 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FACESS ~
      WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND FACESS.CSign >= LI_FromSign ~
 AND FACESS.CSign <= LI_ToSign NO-LOCK, ~
      EACH PERSONS OF FACESS NO-LOCK ~
    BY FACESS.PIN ~
       BY FACESS.StatusDate DESCENDING ~
        BY FACESS.CSerNo DESCENDING.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FACESS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FACESS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.OldSystem POLCOM.Src_of_Bus ~
FACESS.AckReceived POLCOM.PolicyName 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}PolicyName ~{&FP2}PolicyName ~{&FP3}
&Scoped-define ENABLED-TABLES POLCOM FACESS
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-define SECOND-ENABLED-TABLE FACESS
&Scoped-Define ENABLED-OBJECTS LI_Choice LL_ThisRIOnly Btn_Print Btn_Cancel ~
MAIN-BRW LC_Notes 
&Scoped-Define DISPLAYED-FIELDS POLCOM.OldSystem POLCOM.Src_of_Bus ~
POLCOM.Fac_Share FACESS.AckReceived POLCOM.Product POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.Pol_SerNo POLCOM.PIN POLCOM.PolicyName ~
POLCOM.Nbr_Risks POLCOM.Inception POLCOM.Endors_No POLCOM.EndInception ~
POLCOM.Agt_Code POLCOM.Expiry POLCOM.Status_Date POLCOM.AB_Ref ~
POLCOM.Issued FACESS.ContactName FACESS.AckDate FACESS.ContactDate ~
FACESS.ConfirmRef FACESS.C_Inception FACESS.C_Expiry FACESS.FaxRefer ~
FACESS.DocNo FACESS.ComRate FACESS.StatusDate FACESS.FxdStp 
&Scoped-Define DISPLAYED-OBJECTS LI_Choice LL_ThisRIOnly LC_Currency ~
LC_Notes LC_ProdName LC_Status cRIPINOnly 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Notes cRIPINOnly FACESS.ContactName ~
FACESS.FaxRefer FACESS.DocNo FACESS.ComRate FACESS.StatusDate 
&Scoped-define List-5 FACESS.AckReceived FACESS.AckDate FACESS.ContactDate ~
FACESS.ConfirmRef FACESS.C_Inception FACESS.C_Expiry FACESS.FxdStp 
&Scoped-define List-6 FACESS.OrgCededPrem LD_PremDif LD_DifPct 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Receive 
     LABEL "Acknowledge Reception..." 
     SIZE 39.8 BY 1.14 TOOLTIP "Set Reception date"
     FONT 23.

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 106.8 BY 6.71 TOOLTIP "Cession Notes"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cRIPINOnly AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 24.2 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Currency AS CHARACTER FORMAT "X(256)":U INITIAL "US Dollars" 
     VIEW-AS FILL-IN 
     SIZE 28.4 BY 1.14 TOOLTIP "Policy Currency"
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_ProdName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 60.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 33.4 BY .62 TOOLTIP "Current Policy Status"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_DifPct AS DECIMAL FORMAT " ->>>,>>>,>>9.99%":U INITIAL 0 
     LABEL "Dev" 
      VIEW-AS TEXT 
     SIZE 27 BY .62 TOOLTIP "Deviation"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_PremDif AS DECIMAL FORMAT " ->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Dif" 
      VIEW-AS TEXT 
     SIZE 27 BY .62 TOOLTIP "Difference"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_Choice AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All", 3,
"Premiums", 1,
"Claims", 2
     SIZE 13.6 BY 2 TOOLTIP "Select what to View"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-83
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.2 BY 2.62.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.6 BY 1.19.

DEFINE VARIABLE LL_ThisRIOnly AS LOGICAL INITIAL no 
     LABEL "Show Records of" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.8 BY .67
     FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      FACESS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PERSONS.FirstName COLUMN-LABEL " R/I Carriers ALL Cessions" FORMAT "X(66)"
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      IF (PERSONS.Nationality = LC_CoNat) THEN ("") ELSE ("yes") COLUMN-LABEL " Int'l" FORMAT "X(3)"
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
      FACESS.CSerNo COLUMN-LABEL "Sequence" FORMAT ">>>>>>>>>"
      FACESS.CoversList = "" OR FACESS.CoversList = "*" COLUMN-LABEL "Spc?" FORMAT "/ yes"
            COLUMN-FGCOLOR 12
      Entry(FACESS.CSign + 1, "Premium,Amendment,Reimbursement,Cancellation,,,,Claim,Recovery") COLUMN-LABEL "Transaction type" FORMAT "X(17)"
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
      FACESS.CededPct
      FACESS.CededPrem COLUMN-LABEL "Amount in C/Y" FORMAT "->>>,>>>,>>>,>>9.99<"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 144.2 BY 7.91
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.OldSystem AT ROW 1.76 COL 131.8
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .76
          FGCOLOR 3 FONT 4
     POLCOM.Src_of_Bus AT ROW 2.52 COL 96.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted Ref:", "1":U
          SIZE 17.8 BY 1.67
          FGCOLOR 4 FONT 4
     LI_Choice AT ROW 4.67 COL 3 NO-LABEL
     LL_ThisRIOnly AT ROW 5.33 COL 18.8
     Btn_Print AT ROW 5.57 COL 134.2
     Btn_Cancel AT ROW 5.57 COL 140.6
     LC_Currency AT ROW 5.62 COL 102.6 COLON-ALIGNED NO-LABEL
     POLCOM.Fac_Share AT ROW 5.67 COL 90.6 COLON-ALIGNED
          LABEL "Total Facultative"
          VIEW-AS FILL-IN 
          SIZE 11.4 BY 1.05
          BGCOLOR 15 FGCOLOR 12 
     MAIN-BRW AT ROW 6.95 COL 1.6
     Btn_Receive AT ROW 15 COL 106
     FACESS.AckReceived AT ROW 15.14 COL 73.6
          LABEL "Received on"
          VIEW-AS TOGGLE-BOX
          SIZE 16.6 BY .62 TOOLTIP "Acknowledgment Received?"
          FGCOLOR 1 FONT 4
     LC_Notes AT ROW 16.38 COL 39 NO-LABEL
     POLCOM.Product AT ROW 1.1 COL 11.6 COLON-ALIGNED
          LABEL "Policy no" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.6 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Policy_No AT ROW 1.1 COL 20.6 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_ProdName AT ROW 1.1 COL 34.2 COLON-ALIGNED NO-LABEL
     POLCOM.Policy_Seq AT ROW 1.1 COL 105.8 COLON-ALIGNED
          LABEL "Age/End" FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 7 BY .62 TOOLTIP "Policy Age / Endorsement Seq#"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Pol_SerNo AT ROW 1.1 COL 129.8 COLON-ALIGNED
          LABEL "Policy s/n" FORMAT " >>>,>>>,>>9"
           VIEW-AS TEXT 
          SIZE 14.2 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.PIN AT ROW 1.81 COL 11.6 COLON-ALIGNED
          LABEL "P/H PIN" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Holder"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.PolicyName AT ROW 1.81 COL 26.2 COLON-ALIGNED NO-LABEL FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 68.2 BY .62 TOOLTIP "Policy Holder"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     POLCOM.Nbr_Risks AT ROW 1.81 COL 105.8 COLON-ALIGNED FORMAT " >>>,>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Inception AT ROW 2.52 COL 11.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Endors_No AT ROW 2.52 COL 39.2 COLON-ALIGNED
          LABEL "Endors. No" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.EndInception AT ROW 2.52 COL 58.6 COLON-ALIGNED
          LABEL "at"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Enforsement Inception"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Agt_Code AT ROW 2.52 COL 82.8 COLON-ALIGNED
          LABEL "Agent" FORMAT " x(4)"
           VIEW-AS TEXT 
          SIZE 11.6 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.AB_Share AT ROW 2.52 COL 129.8 COLON-ALIGNED
          LABEL "O/Share" FORMAT " >>9.999%"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 12 FGCOLOR 15 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.Expiry AT ROW 3.24 COL 11.6 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 1 
     LC_Status AT ROW 3.24 COL 39.2 COLON-ALIGNED
     POLCOM.Status_Date AT ROW 3.24 COL 80.4 COLON-ALIGNED
          LABEL "as at"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.AB_Ref AT ROW 3.48 COL 113 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 31.8 BY .62
          FGCOLOR 4 
     POLCOM.Issued AT ROW 4 COL 80.4 COLON-ALIGNED
          LABEL "Issued on"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 15 FGCOLOR 4 
     cRIPINOnly AT ROW 6.05 COL 16.8 COLON-ALIGNED NO-LABEL
     FACESS.ContactName AT ROW 15.05 COL 9.2 COLON-ALIGNED FORMAT " X(50)"
           VIEW-AS TEXT 
          SIZE 61.6 BY .62
          BGCOLOR 1 FGCOLOR 15 FONT 4
     FACESS.AckDate AT ROW 15.05 COL 89.2 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Date Acknowledgment was Received"
          BGCOLOR 1 FGCOLOR 15 
     FACESS.ContactDate AT ROW 15.71 COL 9.2 COLON-ALIGNED
          LABEL "on"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 1 FGCOLOR 15 
     FACESS.ConfirmRef AT ROW 16.38 COL 9.2 COLON-ALIGNED
          LABEL "Refer" FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 27 BY .62 TOOLTIP "Confirmation Reference"
          BGCOLOR 1 FGCOLOR 15 FONT 4
     FACESS.C_Inception AT ROW 17.05 COL 9.2 COLON-ALIGNED
          LABEL "Period"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     FACESS.C_Expiry AT ROW 17.05 COL 23.2 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 15 FGCOLOR 1 
     FACESS.FaxRefer AT ROW 17.76 COL 9.2 COLON-ALIGNED
          LABEL "O/Fax" FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 27 BY .62 TOOLTIP "Our Fax Reference"
          BGCOLOR 3 FGCOLOR 15 FONT 4
     FACESS.DocNo AT ROW 18.43 COL 9.2 COLON-ALIGNED
          LABEL "A/c doc" FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 27 BY .62
          BGCOLOR 3 FGCOLOR 15 FONT 4
     FACESS.ComRate AT ROW 19.14 COL 9.2 COLON-ALIGNED
          LABEL "Com" FORMAT " >9.99 %"
           VIEW-AS TEXT 
          SIZE 16 BY .62
          BGCOLOR 15 FGCOLOR 1 
     FACESS.StatusDate AT ROW 19.81 COL 9.2 COLON-ALIGNED
          LABEL "Created"
           VIEW-AS TEXT 
          SIZE 16 BY .62
          BGCOLOR 15 FGCOLOR 1 
     FACESS.FxdStp AT ROW 20.52 COL 9.2 COLON-ALIGNED
          LABEL "F/S" FORMAT " ->>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 16 BY .62 TOOLTIP "Fixed Stamps"
          BGCOLOR 15 FGCOLOR 1 
     FACESS.OrgCededPrem AT ROW 21.24 COL 9.2 COLON-ALIGNED
          LABEL "O/Amt" FORMAT " ->>>,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 27 BY .62 TOOLTIP "Orginal Cession Amount"
          BGCOLOR 12 FGCOLOR 15 
     LD_PremDif AT ROW 21.86 COL 9.2 COLON-ALIGNED
     LD_DifPct AT ROW 22.48 COL 9.2 COLON-ALIGNED
     " View" VIEW-AS TEXT
          SIZE 6.2 BY .62 AT ROW 3.95 COL 2.6
          FONT 4
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-83 AT ROW 4.24 COL 1.6
     RECT-84 AT ROW 5.67 COL 17.4
     SPACE(102.99) SKIP(16.42)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Policy Facultative Records".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B_POLCOM B "?" ? ims POLCOM
      TABLE: T_POLATM T "NEW SHARED" NO-UNDO ims POLATM
      TABLE: T_POLCOM T "?" NO-UNDO ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Fac_Share MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.AB_Ref IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.AB_Share IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       POLCOM.AB_Share:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN FACESS.AckDate IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR TOGGLE-BOX FACESS.AckReceived IN FRAME MAIN-FRAME
   5 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR BUTTON Btn_Receive IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.ComRate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN FACESS.ConfirmRef IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN FACESS.ContactDate IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN FACESS.ContactName IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN cRIPINOnly IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN FACESS.C_Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR FILL-IN FACESS.C_Inception IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN FACESS.DocNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN FACESS.FaxRefer IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN FACESS.FxdStp IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Issued IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_Currency IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_Notes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_ProdName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_DifPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_DifPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_PremDif IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_PremDif:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Nbr_Risks IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN FACESS.OrgCededPrem IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       FACESS.OrgCededPrem:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   EXP-FORMAT                                                           */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RECTANGLE RECT-83 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-84 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.StatusDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Status_Date IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FACESS,ims.PERSONS OF ims.FACESS"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.FACESS.PIN|yes,ims.FACESS.StatusDate|no,ims.FACESS.CSerNo|no"
     _Where[1]         = "ims.FACESS.Pol_SerNo = POLCOM.Pol_SerNo
 AND FACESS.CSign >= LI_FromSign
 AND FACESS.CSign <= LI_ToSign"
     _FldNameList[1]   > ims.PERSONS.FirstName
"PERSONS.FirstName" " R/I Carriers ALL Cessions" "X(66)" "character" ? ? ? 15 4 ? no ?
     _FldNameList[2]   > "_<CALC>"
"IF (PERSONS.Nationality = LC_CoNat) THEN ("""") ELSE (""yes"")" " Int'l" "X(3)" ? ? 12 4 ? ? ? no ?
     _FldNameList[3]   > ims.FACESS.CSerNo
"FACESS.CSerNo" "Sequence" ">>>>>>>>>" "integer" ? ? ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"FACESS.CoversList = """" OR FACESS.CoversList = ""*""" "Spc?" "/ yes" ? ? 12 ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"Entry(FACESS.CSign + 1, ""Premium,Amendment,Reimbursement,Cancellation,,,,Claim,Recovery"")" "Transaction type" "X(17)" ? ? 4 4 ? ? ? no ?
     _FldNameList[6]   = ims.FACESS.CededPct
     _FldNameList[7]   > ims.FACESS.CededPrem
"FACESS.CededPrem" "Amount in C/Y" "->>>,>>>,>>>,>>9.99<" "decimal" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Policy Facultative Records */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Policy Facultative Records */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME FACESS.AckReceived
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS.AckReceived MAIN-FRAME
ON VALUE-CHANGED OF FACESS.AckReceived IN FRAME MAIN-FRAME /* Received on */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintFacCession.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Receive
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Receive MAIN-FRAME
ON CHOOSE OF Btn_Receive IN FRAME MAIN-FRAME /* Acknowledge Reception... */
DO:
   RUN SetAckDate.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Choice MAIN-FRAME
ON VALUE-CHANGED OF LI_Choice IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Choice.
   CASE LI_Choice:
        WHEN 1 THEN ASSIGN LI_FromSign = 0
                           LI_ToSign   = 3.
        WHEN 2 THEN ASSIGN LI_FromSign = 4
                           LI_ToSign   = 9.
        WHEN 3 THEN ASSIGN LI_FromSign = 0
                           LI_ToSign   = 9.
   END CASE.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ThisRIOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ThisRIOnly MAIN-FRAME
ON VALUE-CHANGED OF LL_ThisRIOnly IN FRAME MAIN-FRAME /* Show Records of */
DO:
   ASSIGN {&SELF-NAME}.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE FACESS THEN DO:
      ASSIGN MAIN-REC = RECID(FACESS)
             LI_RIPIN = FACESS.PIN
             cRIPINOnly = "R/I PIN: " + TRIM(STRING(LI_RIPIN)) + " only".
      RUN SetNotes.
      DISPLAY {&LIST-1} WITH FRAME MAIN-FRAME.
      IF FACESS.CSign < 4 THEN DO:
         DISPLAY {&LIST-5} WITH FRAME MAIN-FRAME.
         ENABLE  Btn_Receive WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE {&LIST-5} IN FRAME MAIN-FRAME.
         DISABLE Btn_Receive WITH FRAME MAIN-FRAME.
      END.
      ENABLE FACESS.AckReceived LC_Notes WITH FRAME MAIN-FRAME.
      IF FACESS.CededPrem <> FACESS.OrgCededPrem THEN DO:
         ASSIGN LD_PremDif = FACESS.OrgCededPrem - FACESS.CededPrem
                LD_DifPct  = ROUND(LD_PremDif * 100 / FACESS.OrgCededPrem,2).
         DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE {&LIST-6} IN FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      MAIN-REC = ?.
      HIDE {&LIST-1} {&LIST-5} {&LIST-6} Btn_Receive IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME MAIN-FRAME /* Old System */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus MAIN-FRAME
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE POLCOM  THEN RETURN "ERROR".
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".

RUN lib\GetFull.p  ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT LC_Status).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN CRLF = chr(13) + chr(10)
          LI_FromSign = 0
          LI_ToSign   = 9
          LI_Choice   = 3.

   RUN SetFrame.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.

RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY LI_Choice LL_ThisRIOnly LC_Currency LC_Notes LC_ProdName LC_Status 
          cRIPINOnly 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE FACESS THEN 
    DISPLAY FACESS.AckReceived FACESS.ContactName FACESS.AckDate 
          FACESS.ContactDate FACESS.ConfirmRef FACESS.C_Inception 
          FACESS.C_Expiry FACESS.FaxRefer FACESS.DocNo FACESS.ComRate 
          FACESS.StatusDate FACESS.FxdStp 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.OldSystem POLCOM.Src_of_Bus POLCOM.Fac_Share POLCOM.Product 
          POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Pol_SerNo POLCOM.PIN 
          POLCOM.PolicyName POLCOM.Nbr_Risks POLCOM.Inception POLCOM.Endors_No 
          POLCOM.EndInception POLCOM.Agt_Code POLCOM.Expiry POLCOM.Status_Date 
          POLCOM.AB_Ref POLCOM.Issued 
      WITH FRAME MAIN-FRAME.
  ENABLE POLCOM.OldSystem POLCOM.Src_of_Bus LI_Choice LL_ThisRIOnly Btn_Print 
         Btn_Cancel MAIN-BRW FACESS.AckReceived LC_Notes POLCOM.PolicyName 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT LL_ThisRIOnly THEN DO:
      ASSIGN PERSONS.FirstName:LABEL IN BROWSE MAIN-BRW = " R/I Carriers " +
                     ENTRY(LI_Choice, "Premium,Claim,ALL") + " Cessions".
      OPEN QUERY MAIN-BRW
             FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                               AND FACESS.CSign >= LI_FromSign
                               AND FACESS.CSign <= LI_ToSign NO-LOCK,
                 EACH PERSONS OF FACESS NO-LOCK
                   BY FACESS.PIN
                   BY FACESS.StatusDate DESCENDING
                   BY FACESS.CSerNo DESCENDING.
   END.
   ELSE DO:
      ASSIGN PERSONS.FirstName:LABEL IN BROWSE MAIN-BRW = " R/I Carrier: " +
                     TRIM(STRING(LI_RIPIN)) + " only - " +
                     ENTRY(LI_Choice, "Premium,Claim,ALL") + " Cessions".
      OPEN QUERY MAIN-BRW
             FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                               AND FACESS.PIN       = LI_RIPIN
                               AND FACESS.CSign >= LI_FromSign
                               AND FACESS.CSign <= LI_ToSign NO-LOCK,
                 EACH PERSONS OF FACESS NO-LOCK
                   BY FACESS.PIN
                   BY FACESS.StatusDate DESCENDING
                   BY FACESS.CSerNo DESCENDING.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintFacCession MAIN-FRAME 
PROCEDURE PrintFacCession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAckDate MAIN-FRAME 
PROCEDURE SetAckDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_Date      AS DATE NO-UNDO.
DEF VAR LD_Date1     AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_Date  = FACESS.AckDate
          LD_Date1 = LD_Date.
   RUN util\InpDate.w ("Acknowledgement was Received on:",
                       "Set Placement Acknowledgement Date...",
                       "99/99/9999",
                       "Enter the Date you've received the Placement Acknowledgement from: " + chr(10) +
                       CAPS(PERSONS.FirstName) + chr(10) + "Delete Date or Enter a (?) to State Non Reception.",
                       INPUT-OUTPUT LD_Date).
   IF LD_Date = LD_Date1 THEN RETURN.
   IF LD_Date < FACESS.ContactDate OR
      LD_Date > TODAY THEN DO:
      RUN SetError ("Invalid Date - Discrepancy with Contact Date or Today's date").
      RETURN "ERROR".
   END.
   FIND FACESS WHERE RECID(FACESS) = MAIN-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE FACESS THEN DO:
      RUN SetError ("Record Currently Locked by Another User, Please Try sometimes later").
      RETURN "ERROR".
   END.
   IF LD_Date1 <> FACESS.AckDate THEN DO:
      RUN SetError ("Another user was Faster than you, he Changed the Date, Please Check New Date and Retry if Required!").
      RETURN "ERROR".
   END.
   ASSIGN FACESS.AckDate = LD_Date
          FACESS.AckReceived = (FACESS.AckDate <> ?).
   FIND FACESS WHERE RECID(FACESS) = MAIN-REC NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetError MAIN-FRAME 
PROCEDURE SetError :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Message AS CHAR NO-UNDO.
MESSAGE PC_Message
   VIEW-AS ALERT-BOX ERROR.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME
   ON ERROR UNDO, RETURN "ERROR":
   FIND SYSENV  WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
     IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   FIND PERSONS WHERE PERSONS.PIN = SYSENV.Co_PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
   ASSIGN LC_CoNat = PERSONS.Nationality.
   RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Currency).
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   ASSIGN LC_CYCode   = ENTRY(2, LC_Currency)
          LC_Currency = ENTRY(1, LC_Currency)
          LC_ProdName = PRODUCT.Prod_Desc.
   IF POLCOM.Src_of_Bus = "2" THEN
      DISPLAY POLCOM.AB_Share
         WITH FRAME MAIN-FRAME.
   OPEN QUERY MAIN-BRW
          FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK,
              EACH PERSONS OF FACESS NO-LOCK.
   DISPLAY MAIN-BRW WITH FRAME MAIN-FRAME.      
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetNotes MAIN-FRAME 
PROCEDURE SetNotes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i           AS INT   NO-UNDO.
DEF VAR LC_CVRList  AS CHAR  NO-UNDO.
DEF VAR LC_SMAList  AS CHAR  NO-UNDO.
DEF VAR LC_SUMList  AS CHAR  NO-UNDO.
DEF VAR LC_CvrCode  AS CHAR  NO-UNDO.
DEF VAR LD_CvrSI    AS DEC   NO-UNDO.
DEF VAR nEntries    AS INT   NO-UNDO.
DEF VAR LL_XofLoss  AS LOG   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Notes = ""
          nEntries = NUM-ENTRIES(FACESS.CoversList,"|")
          LL_XofLoss = (nEntries > 4).
   IF FACESS.CoversList <> "" AND
      FACESS.CoversList <> "*" THEN DO:
      ASSIGN LC_SMAList = ENTRY(1, FACESS.CoversList, "|")
             LC_CVRList = ENTRY(2, FACESS.CoversList, "|")
             LC_SUMList = ENTRY(3, FACESS.CoversList, "|")
             LC_Notes ="___________________C O V E R S___________________".
      IF nEntries > 3 THEN DO:
         LD_XoLoss = DECIMAL(ENTRY(4, FACESS.CoversList, "|")).
      END.
      IF LL_XofLoss THEN DO:
         ASSIGN LC_Notes = "____________ EXCESS OF LOSS CESSION ____________" + CRLF +
                           "Order:" + ENTRY(5, FACESS.CoversList, "|") + "   Currency: " + LC_CYCode
                LI_Work = NUM-ENTRIES(FACESS.CoversList, "|").
         DO i = 6 TO LI_Work:
            ASSIGN LC_Work = ENTRY(i,FACESS.CoversList, "|")
                   LC_Notes = LC_Notes + CRLF + 
                                " - Class: " + ENTRY(1,LC_Work) + 
                                    " Net: " + TRIM(STRING(DECIMAL(ENTRY(2,LC_Work)),"->>>,>>>,>>9.99<")) + 
                                "   in Excess of: " + TRIM(STRING(DECIMAL(ENTRY(3,LC_Work)),">>>,>>>,>>>,>>9")) + 
                                "   with Max.Liability: " + TRIM(STRING(DECIMAL(ENTRY(4,LC_Work)),">>>,>>>,>>>,>>9")).
         END.
      END.
      ELSE DO:
         IF LC_CvrList = "*" THEN DO:
            LC_Notes = LC_Notes + CRLF +
                                "Covers and Sums at Risk: Same as Original Policy.".
         END.
         ELSE DO:
            DO i = 1 TO NUM-ENTRIES(LC_CVRList):
               ASSIGN LC_CvrCode = ENTRY(i, LC_CVRList)
                      LD_CvrSI   = ROUND(DECIMAL(ENTRY(i, LC_SUMList)) * FACESS.CededPct / 100, 0).
               FIND COVERAGE WHERE COVERAGE.Cover = LC_CvrCode NO-LOCK NO-ERROR.
               LC_Work = "- " + (IF AVAILABLE COVERAGE THEN COVERAGE.Eng_Desc ELSE "***Cover Not Found ***").
               LC_Notes = LC_Notes + CRLF + 
                          (IF LENGTH(LC_Work) > 40 
                              THEN (SUBSTR(LC_Work, 1, 37) + "...")
                              ELSE TRIM(STRING(LC_Work, "X(40)"))) + ": " +
                          TRIM(STRING(LD_CvrSI,">>>,>>>,>>>,>>9")) + " " + LC_CYCode +
                          " (" + TRIM(LC_CvrCode) + ")".
            END.
         END.
         IF LD_XoLoss > 0 THEN DO:
            LC_Notes = LC_Notes + CRLF + 
                       "IN EXCESS OF: " +
                       TRIM(STRING(LD_XoLoss,">>>,>>>,>>>,>>9")) + " " + LC_CYCode.
         END.
      END.
   END.
   IF FACESS.CessNotes <> "" THEN
      ASSIGN LC_Notes = LC_Notes + CRLF + 
                        (IF LC_Notes <> "" 
                            THEN ("____________________N O T E S____________________" + CRLF)
                            ELSE "") +
                        FACESS.CessNotes.
   IF LC_Notes BEGINS CRLF THEN
      LC_Notes = SUBSTR(LC_Notes,3).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


