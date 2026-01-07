&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\Facess.w
 Description: Facultative Cessions by Reinsurer
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           FACBYPIN
&SCOPED-DEFINE MAIN-TABLE       FACESS
&SCOPED-DEFINE WHERE-CLAUSE     WHERE FACESS.PIN = LI_PIN AND FACESS.FCStatus >= LC_Status ~
  AND FACESS.FCStatus <= LC_StatusEnd NO-LOCK, ~
  EACH POLCOM OF FACESS NO-LOCK, EACH CURRENCY OF POLCOM NO-LOCK
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          SetFrame 
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes

{incl\TM-InitX.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PI_PIN      AS INT          NO-UNDO.
 DEF INPUT PARAMETER  WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR PI_PIN       AS INT  INIT 2208 NO-UNDO.
 FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
&ENDIF

DEF VAR P_Action     AS CHAR INIT "View" NO-UNDO.
DEF VAR LC_Status    AS CHAR INIT "0"    NO-UNDO.
DEF VAR LC_StatusEnd AS CHAR INIT "Z"    NO-UNDO.
DEF VAR LH_WORK      AS WIDGET-HANDLE    NO-UNDO.
DEF VAR MAIN-REC     AS RECID            NO-UNDO.
DEF VAR LD_XoLoss    AS DEC              NO-UNDO.


DEF VAR cFileName   AS CHAR  NO-UNDO.
DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM X-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COVER-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLATM COVERAGE FACESS POLCOM CURRENCY

/* Definitions for BROWSE COVER-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-COVER-BRW COVERAGE.Eng_Desc POLATM.SI_Amt ~
POLATM.Prm_Rate POLATM.AnnCvrPrem 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COVER-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-COVER-BRW
&Scoped-define OPEN-QUERY-COVER-BRW OPEN QUERY COVER-BRW FOR EACH POLATM ~
      WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo ~
 AND POLATM.Class_Code = FACESS.Class_Code NO-LOCK, ~
      EACH COVERAGE OF POLATM NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COVER-BRW POLATM COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-COVER-BRW POLATM


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
(POLCOM.Product +  "/"  + trim(string(POLCOM.Policy_No,">>>>>>>9"))) ~
POLCOM.Endors_No (IF (POLCOM.Src_of_Bus =  "1" ) THEN ("yes") ELSE ("")) ~
FACESS.Class_Code CURRENCY.Cur_Short FACESS.CededPct FACESS.CededPrem ~
FACESS.ComRate 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FACESS ~
      WHERE FACESS.PIN = PI_PIN ~
 AND FACESS.FCStatus >= LC_Status ~
 AND FACESS.FCStatus <= LC_StatusEnd NO-LOCK, ~
      EACH POLCOM OF FACESS NO-LOCK, ~
      EACH CURRENCY OF POLCOM NO-LOCK ~
    BY POLCOM.Product ~
       BY POLCOM.Policy_No ~
        BY POLCOM.Endors_No ~
         BY FACESS.StatusDate.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FACESS POLCOM CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FACESS


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS FACESS.AckReceived 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES FACESS
&Scoped-define FIRST-ENABLED-TABLE FACESS
&Scoped-Define ENABLED-OBJECTS LI_PIN Bn_Print B_Done LC_StatusCode ~
MAIN-BRW LL_Period COVER-BRW LC_Notes 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Fac_Share FACESS.AckReceived ~
FACESS.StatusDate FACESS.ContactName FACESS.ContactDate POLCOM.Inception ~
POLCOM.Expiry POLCOM.EndInception FACESS.FaxRefer FACESS.DocNo ~
FACESS.ConfirmRef FACESS.AckDate 
&Scoped-Define DISPLAYED-OBJECTS LI_PIN LC_PINName LC_StatusCode LL_Period ~
dFromDate dToDate LC_StatusDesc LC_Transaction LC_Rejection LC_Notes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_StatusDesc LC_Transaction COVER-BRW LC_Rejection ~
POLCOM.Fac_Share LC_Notes FACESS.StatusDate LI_Holder LC_Holder LI_InsPIN ~
LC_Insured FACESS.ContactName POLCOM.Inception POLCOM.Expiry ~
POLCOM.EndInception FACESS.FaxRefer FACESS.DocNo cNotes 
&Scoped-define List-5 FACESS.AckReceived FACESS.ContactDate ~
FACESS.ConfirmRef FACESS.AckDate 
&Scoped-define List-6 FACESS.OrgCededPrem LD_PremDif LD_DifPct 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print Slip" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Facultative R/I Slip"
     FONT 4.

DEFINE BUTTON Btn_Receive 
     LABEL "Acknowledge Reception..." 
     SIZE 38 BY 1.14 TOOLTIP "Set Reception date"
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_List 
     LABEL "Print" 
     SIZE 9.4 BY 1.14 TOOLTIP "Send Cessions To Excel"
     FONT 4.

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 80.8 BY 3.86
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cMsg AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 38.8 BY .62
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE cNotes AS CHARACTER FORMAT "X(256)":U INITIAL "Notes:" 
      VIEW-AS TEXT 
     SIZE 7.4 BY .62 NO-UNDO.

DEFINE VARIABLE dFromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE dToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Holder AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 63.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 63.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 66.8 BY 1.05 TOOLTIP "Reinsurer Name"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Rejection AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 38 BY 1.05
     BGCOLOR 8 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_StatusDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 38 BY 1.05 TOOLTIP "Action to do"
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Transaction AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 38 BY 1.05 TOOLTIP "Transaction Type"
     BGCOLOR 15 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LD_DifPct AS DECIMAL FORMAT " ->>9.99 %":U INITIAL 0 
     LABEL "Deviation" 
      VIEW-AS TEXT 
     SIZE 20.6 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_PremDif AS DECIMAL FORMAT " ->>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Difference" 
      VIEW-AS TEXT 
     SIZE 20.6 BY .62 TOOLTIP "Cession Difference"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_Holder AS INTEGER FORMAT " >>>>>>>9" INITIAL 0 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_InsPIN AS INTEGER FORMAT " >>>>>>>>" INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "R/I PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_StatusCode AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Pending", "X",
"Con&firmed", "3",
"&Rejected", "4",
"&To Print", "5",
"&Issued", "6",
"&All", "A"
     SIZE 13.6 BY 4.57 TOOLTIP "Select Status to Display"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.4 BY 1.52.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17 BY 5.24.

DEFINE RECTANGLE RECT-74
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.4 BY 2.81.

DEFINE VARIABLE LL_Period AS LOGICAL INITIAL no 
     LABEL "Set Period" 
     VIEW-AS TOGGLE-BOX
     SIZE 14.2 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COVER-BRW FOR 
      POLATM, 
      COVERAGE SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      FACESS, 
      POLCOM, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COVER-BRW MAIN-WIN _STRUCTURED
  QUERY COVER-BRW NO-LOCK DISPLAY
      COVERAGE.Eng_Desc COLUMN-LABEL "Insured Cover" FORMAT "X(40)"
            COLUMN-FONT 4
      POLATM.SI_Amt COLUMN-LABEL "  Sum Insured"
      POLATM.Prm_Rate COLUMN-LABEL "Rate/mil"
      POLATM.AnnCvrPrem COLUMN-LABEL "N e t  Premium"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 88.2 BY 5.24
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Reinsured Risks".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-WIN _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      (POLCOM.Product +  "/"  + trim(string(POLCOM.Policy_No,">>>>>>>9"))) COLUMN-LABEL "Policy No." FORMAT "X(15)"
            COLUMN-FGCOLOR 4
      POLCOM.Endors_No COLUMN-LABEL "Endors.No" FORMAT ">>>>>>>>"
            COLUMN-FGCOLOR 4
      (IF (POLCOM.Src_of_Bus =  "1" ) THEN ("yes") ELSE ("")) COLUMN-LABEL "A/B" FORMAT "X(3)"
      FACESS.Class_Code
      CURRENCY.Cur_Short COLUMN-LABEL " C/y" FORMAT "X(6)"
      FACESS.CededPct
      FACESS.CededPrem COLUMN-LABEL "Ceded Premium"
      FACESS.ComRate COLUMN-LABEL "Com %" FORMAT ">9.99%"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 88.2 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LI_PIN AT ROW 1.14 COL 8.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_PINName AT ROW 1.14 COL 24 NO-LABEL
     Bn_Print AT ROW 1.48 COL 118.6 HELP
          "Print"
     B_Done AT ROW 1.48 COL 124.2 HELP
          "Done"
     B_List AT ROW 1.52 COL 108.8 HELP
          "Print Cessions List"
     LC_StatusCode AT ROW 1.76 COL 94 HELP
          "Select Status" NO-LABEL
     MAIN-BRW AT ROW 3.43 COL 2.6 HELP
          "Facultative Cessions"
     LL_Period AT ROW 3.48 COL 109
     dFromDate AT ROW 4.19 COL 113.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     dToDate AT ROW 5.29 COL 113.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_StatusDesc AT ROW 11.05 COL 89.8 COLON-ALIGNED NO-LABEL
     LC_Transaction AT ROW 12.14 COL 89.8 COLON-ALIGNED NO-LABEL
     COVER-BRW AT ROW 13.62 COL 2.6 HELP
          "Risks"
     LC_Rejection AT ROW 14.76 COL 89.8 COLON-ALIGNED NO-LABEL
     POLCOM.Fac_Share AT ROW 15.91 COL 112 COLON-ALIGNED
          LABEL "Total Facultative" FORMAT " >>9.99%"
          VIEW-AS FILL-IN 
          SIZE 15.8 BY 1.1
          BGCOLOR 15 FGCOLOR 12 FONT 23
     LC_Notes AT ROW 19.05 COL 10 NO-LABEL
     Btn_Receive AT ROW 19.33 COL 91.8 HELP
          "Acknowledge Placement Reception"
     FACESS.AckReceived AT ROW 20.57 COL 113.2
          LABEL "Received on:"
          VIEW-AS TOGGLE-BOX
          SIZE 16.6 BY .62 TOOLTIP "Acknowledgment Received?"
          FGCOLOR 1 FONT 4
     FACESS.StatusDate AT ROW 6.62 COL 113.6 COLON-ALIGNED
          LABEL "Created on" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 1 FGCOLOR 14 
     cMsg AT ROW 10.38 COL 89 COLON-ALIGNED NO-LABEL
     LI_Holder AT ROW 11.43 COL 11 COLON-ALIGNED HELP
          "Policy Holder PIN"
     LC_Holder AT ROW 11.43 COL 24.8 COLON-ALIGNED NO-LABEL
     LI_InsPIN AT ROW 12.14 COL 11 COLON-ALIGNED
     LC_Insured AT ROW 12.14 COL 24.8 COLON-ALIGNED NO-LABEL
     FACESS.ContactName AT ROW 12.86 COL 11 COLON-ALIGNED FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 59 BY .62
          BGCOLOR 1 FGCOLOR 15 FONT 4
     FACESS.ContactDate AT ROW 12.86 COL 74.6 COLON-ALIGNED
          LABEL "on" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 1 FGCOLOR 15 
     POLCOM.Inception AT ROW 13.29 COL 98.6 COLON-ALIGNED
          LABEL "Period" FORMAT "99/99/9999"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Inception"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Expiry AT ROW 13.29 COL 113.8 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Expiry"
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.EndInception AT ROW 14 COL 113.8 COLON-ALIGNED
          LABEL "Endorsement date"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Endorsement Inception"
          BGCOLOR 15 FGCOLOR 1 
     FACESS.FaxRefer AT ROW 17.14 COL 98.2 COLON-ALIGNED
          LABEL "O/Fax" FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 29.6 BY .62 TOOLTIP "Our Fax Reference"
          BGCOLOR 3 FGCOLOR 15 FONT 4
     FACESS.DocNo AT ROW 17.86 COL 98.2 COLON-ALIGNED
          LABEL "A/c doc" FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 29.6 BY .62
          BGCOLOR 3 FGCOLOR 15 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     FACESS.ConfirmRef AT ROW 18.57 COL 98.2 COLON-ALIGNED
          LABEL "Refer" FORMAT " X(20)"
           VIEW-AS TEXT 
          SIZE 29.6 BY .62 TOOLTIP "Confirmation Reference"
          BGCOLOR 1 FGCOLOR 15 FONT 4
     cNotes AT ROW 19.05 COL 2.6 NO-LABEL
     FACESS.AckDate AT ROW 20.57 COL 113.8 COLON-ALIGNED NO-LABEL
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Date Acknowledgment was Received"
          BGCOLOR 1 FGCOLOR 15 
     FACESS.OrgCededPrem AT ROW 21.33 COL 107.2 COLON-ALIGNED
          LABEL "Orig. Cession" FORMAT " ->,>>>,>>>,>>9.99<"
           VIEW-AS TEXT 
          SIZE 20.6 BY .62 TOOLTIP "Original Computed Cession Amount"
          BGCOLOR 12 FGCOLOR 15 
     LD_PremDif AT ROW 22 COL 107.2 COLON-ALIGNED
     LD_DifPct AT ROW 22.67 COL 107.2 COLON-ALIGNED
     " Status" VIEW-AS TEXT
          SIZE 7.6 BY .62 AT ROW 1.05 COL 92.4
          FONT 4
     RECT-73 AT ROW 1.33 COL 91.4
     RECT-1 AT ROW 1.33 COL 108
     RECT-74 AT ROW 3.76 COL 108
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 130 BY 22.48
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
         TITLE              = "Facultative Cessions by Reinsurer"
         COLUMN             = 5.6
         ROW                = 3.14
         HEIGHT             = 22.48
         WIDTH              = 130
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_StatusCode MAIN-FRAME */
/* BROWSE-TAB COVER-BRW LC_Transaction MAIN-FRAME */
/* SETTINGS FOR FILL-IN FACESS.AckDate IN FRAME MAIN-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR TOGGLE-BOX FACESS.AckReceived IN FRAME MAIN-FRAME
   5 EXP-LABEL                                                          */
/* SETTINGS FOR BUTTON Btn_Receive IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_List IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cMsg IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cMsg:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cNotes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 1                                       */
/* SETTINGS FOR FILL-IN FACESS.ConfirmRef IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN FACESS.ContactDate IN FRAME MAIN-FRAME
   NO-ENABLE 5 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN FACESS.ContactName IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR BROWSE COVER-BRW IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN dFromDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.DocNo IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN dToDate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN FACESS.FaxRefer IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN LC_Holder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR EDITOR LC_Notes IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Rejection IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_StatusDesc IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Transaction IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_DifPct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_DifPct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_PremDif IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6                                               */
ASSIGN 
       LD_PremDif:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Holder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN LI_InsPIN IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
/* SETTINGS FOR FILL-IN FACESS.OrgCededPrem IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 6 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       FACESS.OrgCededPrem:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-74 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FACESS.StatusDate IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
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
"COVERAGE.Eng_Desc" "Insured Cover" "X(40)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.POLATM.SI_Amt
"POLATM.SI_Amt" "  Sum Insured" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.POLATM.Prm_Rate
"POLATM.Prm_Rate" "Rate/mil" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.POLATM.AnnCvrPrem
"POLATM.AnnCvrPrem" "N e t  Premium" ? "decimal" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE COVER-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FACESS,ims.POLCOM OF ims.FACESS,ims.CURRENCY OF ims.POLCOM"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.POLCOM.Product|yes,ims.POLCOM.Policy_No|yes,ims.POLCOM.Endors_No|yes,ims.FACESS.StatusDate|yes"
     _Where[1]         = "FACESS.PIN = PI_PIN
 AND FACESS.FCStatus >= LC_Status
 AND FACESS.FCStatus <= LC_StatusEnd"
     _FldNameList[1]   > "_<CALC>"
"(POLCOM.Product +  ""/""  + trim(string(POLCOM.Policy_No,"">>>>>>>9"")))" "Policy No." "X(15)" ? ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.POLCOM.Endors_No
"POLCOM.Endors_No" "Endors.No" ">>>>>>>>" "integer" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"(IF (POLCOM.Src_of_Bus =  ""1"" ) THEN (""yes"") ELSE (""""))" "A/B" "X(3)" ? ? ? ? ? ? ? no ?
     _FldNameList[4]   = ims.FACESS.Class_Code
     _FldNameList[5]   > ims.CURRENCY.Cur_Short
"CURRENCY.Cur_Short" " C/y" "X(6)" "character" ? ? ? ? ? ? no ?
     _FldNameList[6]   = ims.FACESS.CededPct
     _FldNameList[7]   > ims.FACESS.CededPrem
"FACESS.CededPrem" "Ceded Premium" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[8]   > ims.FACESS.ComRate
"FACESS.ComRate" "Com %" ">9.99%" "decimal" ? ? ? ? ? ? no ?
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


&Scoped-define SELF-NAME FACESS.AckReceived
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FACESS.AckReceived MAIN-WIN
ON VALUE-CHANGED OF FACESS.AckReceived IN FRAME MAIN-FRAME /* Received on: */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Receive
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Receive MAIN-WIN
ON CHOOSE OF Btn_Receive IN FRAME MAIN-FRAME /* Acknowledge Reception... */
DO:
   RUN SetAckDate.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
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


&Scoped-define SELF-NAME B_List
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_List MAIN-WIN
ON CHOOSE OF B_List IN FRAME MAIN-FRAME /* Print */
DO:
   RUN SendToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&Scoped-define SELF-NAME COVER-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COVER-BRW MAIN-WIN
ON ENTRY OF COVER-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE Btn_Receive Bn_Print WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dFromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFromDate MAIN-WIN
ON LEAVE OF dFromDate IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN dFromDate NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      dFromDate = ? OR
      dFromDate > TODAY THEN DO:
      MESSAGE "Invalid Date, Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dToDate MAIN-WIN
ON LEAVE OF dToDate IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN dToDate NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      dToDate = ? OR
      dToDate < dFromDate OR
      dToDate > TODAY THEN DO:
      MESSAGE "Invalid Date, Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   APPLY "VALUE-CHANGED" TO LC_StatusCode.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_StatusCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_StatusCode MAIN-WIN
ON VALUE-CHANGED OF LC_StatusCode IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
   CASE {&SELF-NAME}:
        WHEN "X" THEN ASSIGN LC_Status    = "0"
                             LC_StatusEnd = "2".
        WHEN "A" THEN ASSIGN LC_Status    = "0"
                             LC_StatusEnd = "Z".
        OTHERWISE     ASSIGN LC_Status    = {&SELF-NAME}
                             LC_StatusEnd = {&SELF-NAME}.
   END CASE.
      
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON ENTRY OF LI_PIN IN FRAME MAIN-FRAME /* R/I PIN */
DO:
   OPEN QUERY MAIN-BRW 
              FOR EACH FACESS WHERE FACESS.PIN = ? AND FACESS.FCStatus = LC_Status NO-LOCK, 
                  EACH POLCOM OF FACESS NO-LOCK, 
                  EACH CURRENCY OF POLCOM NO-LOCK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON HELP OF LI_PIN IN FRAME MAIN-FRAME /* R/I PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD    LC_PINName
  &SCOPED-DEFINE DISPLAY-MSG   yes
  {incl\FldHelp.i "help\InsurCo.w (False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE      DESC-FIELD
  &UNDEFINE      DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN MAIN-WIN
ON LEAVE OF LI_PIN IN FRAME MAIN-FRAME /* R/I PIN */
DO:
   ASSIGN LH_Work = LAST-EVENT:WIDGET-ENTER.
   IF LH_Work:Name = "B_Done" THEN RETURN.

   ASSIGN LI_PIN.
   FIND PERSONS WHERE PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      ASSIGN LC_PINName:SCREEN-VALUE = "*** PIN NOT FOUND ***".
      APPLY "HELP" TO SELF.
      RETURN NO-APPLY.
   END.
   ASSIGN LI_PIN       = PERSONS.PIN
          LC_PINName   = {incl\FullName.i}.
   DISPLAY LC_PINName
      WITH FRAME MAIN-FRAME.
   RUN OpenQuery.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Period
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Period MAIN-WIN
ON VALUE-CHANGED OF LL_Period IN FRAME MAIN-FRAME /* Set Period */
DO:
   ASSIGN LL_Period.
   IF LL_Period THEN DO:
      ASSIGN dFromDate:SENSITIVE = yes
             dToDate:SENSITIVE = yes.
      DISPLAY dFromDate dToDate WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO dFromDate.
   END.
   ELSE DO:
      ASSIGN dFromDate:SCREEN-VALUE = ""
             dToDate:SCREEN-VALUE = ""
             dFromDate:SENSITIVE = no
             dToDate:SENSITIVE = no.
      APPLY "VALUE-CHANGED" TO LC_StatusCode.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-WIN
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE FACESS THEN DO WITH FRAME MAIN-FRAME:
      ASSIGN LI_Holder = POLCOM.PIN
             MAIN-REC  = RECID(FACESS)
             LI_InsPIN = POLCOM.InsPIN
             LC_Rejection  = ENTRY(INTEGER(FACESS.RejectAction) + 1,
                             ",,,Inform Reinsurer")
             LC_StatusDesc = ENTRY(INDEX("01234569",FACESS.FCStatus),
             "Suggested,Contacted,Waiting,Confirmed,Rejected,To Print,A/c Done,Printed")
             LC_Transaction = ENTRY(FACESS.CSign + 1,
                             "Premium,Amendment,Amendment,Cancellation,,,,Claim,Recovery")
             Bn_Print:SENSITIVE = (INDEX("012345",FACESS.FCStatus) > 0)
             B_List:SENSITIVE = (ENTRY(1, B_List:PRIVATE-DATA) = "1")
             Bn_Print:SENSITIVE = (IF (FACESS.FCStatus = "4" AND
                                   FACESS.RejectAction <> "3") 
                                   THEN no 
                                   ELSE Bn_Print:SENSITIVE)
             Bn_Print:LABEL = (IF (FACESS.FCStatus = "4" AND
                                   FACESS.RejectAction = "3")
                                  THEN "&Print Rejection"
                                  ELSE "&Print R/I Slip")
             LC_Insured = "".
      IF POLCOM.InsPIN > 0 THEN DO:
         RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_Insured).
      END.
      RUN lib\GetPName.p (POLCOM.PIN,    no, OUTPUT LC_Holder).
      IF FACESS.CededPrem <> FACESS.OrgCededPrem THEN DO:
         ASSIGN LD_PremDif = FACESS.OrgCededPrem - FACESS.CededPrem
                LD_DifPct  = ROUND(LD_PremDif * 100 / FACESS.OrgCededPrem,2).
         DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE {&LIST-6} IN FRAME MAIN-FRAME.
      END.
      RUN SetNotes (no).
      OPEN QUERY COVER-BRW 
             FOR EACH POLATM WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo NO-LOCK,
                               /* AND POLATM.Class_Code = FACESS.Class_Code NO-LOCK, */
                 EACH COVERAGE OF POLATM NO-LOCK.
      DISPLAY {&LIST-1}.

      IF FACESS.CSign < 4 THEN DO:
         DISPLAY {&LIST-5}.
         ENABLE Btn_Receive WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE {&LIST-5}.
         DISABLE Btn_Receive WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN Bn_Print:SENSITIVE = no
             B_List:SENSITIVE = no
             MAIN-REC = ?.
      OPEN QUERY COVER-BRW 
             FOR EACH POLATM WHERE POLATM.Pol_SerNo = ? NO-LOCK,
                               /* AND POLATM.Class_Code = FACESS.Class_Code NO-LOCK, */
                 EACH COVERAGE OF POLATM NO-LOCK.
      HIDE {&LIST-1} {&LIST-5} {&LIST-6} Btn_Receive.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COVER-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* HOUSEKEEPING Code */
FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".

ASSIGN MAIN-WIN:TITLE = "Facultative Cessions by Reinsurer"
       LI_PIN         = PERSONS.PIN
       LC_PINName     = {incl\FullName.i}.

{incl\TM-MainX.i}

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-WIN 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\re\reports\FaCess.xls", GL_Develop)
          cXLSFile    = GC_Dir + "FaCess.xls"
          cXLSCaption = LC_PINName + " Facultative Cessions at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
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
  DISPLAY LI_PIN LC_PINName LC_StatusCode LL_Period dFromDate dToDate 
          LC_StatusDesc LC_Transaction LC_Rejection LC_Notes 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE FACESS THEN 
    DISPLAY FACESS.AckReceived FACESS.StatusDate FACESS.ContactName 
          FACESS.ContactDate FACESS.FaxRefer FACESS.DocNo FACESS.ConfirmRef 
          FACESS.AckDate 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Fac_Share POLCOM.Inception POLCOM.Expiry POLCOM.EndInception 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE LI_PIN Bn_Print B_Done LC_StatusCode MAIN-BRW LL_Period COVER-BRW 
         LC_Notes FACESS.AckReceived 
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
   IF NOT LL_Period THEN DO:
      OPEN QUERY MAIN-BRW
           FOR EACH {&MAIN-TABLE}
                    {&WHERE-CLAUSE}
            BY POLCOM.Product
            BY POLCOM.Policy_No
            BY POLCOM.Endors_No
            BY FACESS.StatusDate.
      IF AVAILABLE {&MAIN-TABLE} THEN DO:
         GET FIRST MAIN-BRW.
         REPOSITION MAIN-BRW TO RECID RECID({&MAIN-TABLE}) NO-ERROR.
      END.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW
           FOR EACH FACESS WHERE FACESS.PIN = PI_PIN
                             AND FACESS.FCStatus >= LC_Status
                             AND FACESS.FCStatus <= LC_StatusEnd 
                             AND FACESS.StatusDate >= dFromDate
                             AND FACESS.StatusDate >= dToDate NO-LOCK,
               EACH POLCOM OF FACESS NO-LOCK,
               EACH CURRENCY OF POLCOM NO-LOCK
            BY POLCOM.Product
            BY POLCOM.Policy_No
            BY POLCOM.Endors_No
            BY FACESS.StatusDate.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SendToExcel MAIN-WIN 
PROCEDURE SendToExcel :
DEF VAR cContact   AS CHAR NO-UNDO.
DEF VAR cConfirm   AS CHAR NO-UNDO.
DEF VAR cNotes     AS CHAR NO-UNDO.
DEF VAR cSAR       AS CHAR NO-UNDO.
DEF VAR dCommis    AS DEC  DECIMALS 3 NO-UNDO.
DEF VAR dNet       AS DEC  DECIMALS 3 NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = GC_Dir + "FaCess.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   GET FIRST MAIN-BRW NO-LOCK.
   DO WHILE AVAILABLE FACESS:
      ASSIGN LI_Holder = POLCOM.PIN
             LI_InsPIN = POLCOM.InsPIN
             LC_Rejection  = ENTRY(INTEGER(FACESS.RejectAction) + 1,
                             ",,,Inform Reinsurer")
             LC_StatusDesc = ENTRY(INDEX("01234569",FACESS.FCStatus),
                 "Suggested,Contacted,Waiting,Confirmed,Rejected,To Print,Done,Printed")
             LC_Transaction = ENTRY(FACESS.CSign + 1,
                             "Premium,Amendment,Amendment,Cancellation,,,,Claim,Recovery")
             LC_Insured = "".
      RUN lib\GetPName.p (POLCOM.PIN,    no, OUTPUT LC_Holder).
      IF POLCOM.InsPIN > 0 AND
         POLCOM.PIN <> POLCOM.InsPIN THEN DO:
         RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_Insured).
         LC_Holder = LC_Holder + " / " + LC_Insured.
      END.
      RUN SetNotes (yes).
      
      ASSIGN cContact = "Contacted: " + REPLACE(FACESS.ContactName, ",", " ") +
                        " on: " + STRING(FACESS.ContactDate, "99/99/9999") + 
                        " o/Ref: " + FACESS.FaxRef
             cConfirm = REPLACE(FACESS.ConfirmRef, ",", " ")
             cNotes   = LC_Notes
              cNotes  = REPLACE(cNotes, chr(13), " ")
              cNotes  = REPLACE(cNotes, chr(10), " ")
             cSAR  = REPLACE(FACESS.SARList, ",", " + ")
              cSAR  = REPLACE(cSAR, chr(13), " ")
              cSAR  = REPLACE(cSAR, chr(10), " ")
             dCommis = ROUND(FACESS.CededPrem * FACESS.ComRate / 100, CURRENCY.Nbr_Dec)
             dNet    = FACESS.CededPrem - dCommis
             .
      EXPORT STREAM X-STREAM DELIMITER ","
             TRIM(POLCOM.Product)
             trim(string(POLCOM.Policy_No,">>>>>>>9")) +
                   (IF POLCOM.Endors_No > 0 THEN " /E#" + TRIM(STRING(POLCOM.Endors_No)) ELSE "")
             LC_Holder
             LC_Transaction
             LC_StatusDesc
             " " + STRING(FACESS.C_Inception,"99/99/9999")
             (IF FACESS.C_Expiry <> ? THEN " " + STRING(FACESS.C_Expiry,"99/99/9999") ELSE "")
             " " + STRING(FACESS.StatusDate,"99/99/9999")
             FACESS.DocNo 
             FACESS.CededPct 
             FACESS.CededPrem 
             CURRENCY.Cur_Short
             FACESS.ComRate 
             dCommis
             dNet
             FACESS.FxdStp
             cContact
             cConfirm 
             cNotes
             cSAR 
             POLCOM.Fac_Share
             (IF FACESS.AckReceived THEN " " + STRING(FACESS.AckDate,"99/99/9999") ELSE "")
             FACESS.CSerNo 
              .
       iXnRec = iXnRec + 1.
      GET NEXT MAIN-BRW NO-LOCK.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "FaCessHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   EXPORT STREAM X-STREAM DELIMITER ","
          "Risk Carrier: " + TRIM(STRING(LI_PIN)) + " - " + LC_PINName.
   EXPORT STREAM X-STREAM DELIMITER ","
          "".
   CASE LC_StatusCode:SCREEN-VALUE:
        WHEN "X" THEN LC_Work = "PENDING".
        WHEN "3" THEN LC_Work = "CONFIRMED".
        WHEN "4" THEN LC_Work = "REJECTED".
        WHEN "5" THEN LC_Work = "TO PRINT".
        WHEN "6" THEN LC_Work = "ISSUED".
        WHEN "A" THEN LC_Work = "ALL".
   END CASE.
   LC_Work = LC_Work + " FACULTATIVE CESSIONS".
   IF LL_Period THEN DO:
      LC_Work = LC_Work + " From: " + STRING(dFromDate,"99/99/9999") +
                          " To: "   + STRING(dToDate,"99/99/9999").
   END.
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "FaCessHdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "D,X" /* Destination Sheet Column */
          cXLSNRec       = "4," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetAckDate MAIN-WIN 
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
                       "Enter the Date you've received the Placement Acknowledgement from the Facultative" +
                       " Risk Carrier.  Delete Data or Enter a (?) to State Non Reception.",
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetError MAIN-WIN 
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF PI_PIN > 0 THEN 
      ASSIGN LI_PIN:SENSITIVE = no
             LI_PIN:FGCOLOR   = 14
             LI_PIN:BGCOLOR   = 7.
   RUN OpenQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetNotes MAIN-WIN 
PROCEDURE SetNotes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER lToPrint  AS LOG  NO-UNDO.

DEF VAR i           AS INT   NO-UNDO.
DEF VAR LC_CVRList  AS CHAR  NO-UNDO.
DEF VAR LC_SMAList  AS CHAR  NO-UNDO.
DEF VAR LC_SUMList  AS CHAR  NO-UNDO.
DEF VAR LC_CvrCode  AS CHAR  NO-UNDO.
DEF VAR LD_CvrSI    AS DEC   NO-UNDO.
DEF VAR nEntries    AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Notes = "".

   IF FACESS.CoversList <> "" AND
      FACESS.CoversList <> "*" THEN DO:
      nEntries = NUM-ENTRIES(FACESS.CoversList,"|").
      
      ASSIGN LC_SMAList = ENTRY(1, FACESS.CoversList, "|")
             LC_CVRList = ENTRY(2, FACESS.CoversList, "|")
             LC_SUMList = ENTRY(3, FACESS.CoversList, "|")
             LC_Notes = (IF lToPrint THEN "Covers: " ELSE "___________________C O V E R S___________________").
      
      IF nEntries > 3 THEN DO:
         LD_XoLoss = DECIMAL(ENTRY(4, FACESS.CoversList, "|")).
      END.
      IF nEntries > 4 THEN DO:
         ASSIGN LC_Notes = (IF lToPrint THEN "X/Loss " ELSE "____________ EXCESS OF LOSS CESSION ____________" + CRLF) +
                                    " Order:" + ENTRY(5, FACESS.CoversList, "|") + " C/Y: " + CURRENCY.Cur_Short
                LI_Work = NUM-ENTRIES(FACESS.CoversList, "|").
         DO i = 6 TO LI_Work:
            ASSIGN LC_Work = ENTRY(i,FACESS.CoversList, "|")
                   LC_Notes = LC_Notes + CRLF + 
                                "Class: " + ENTRY(1,LC_Work) + 
                                    " Net: " + TRIM(STRING(DECIMAL(ENTRY(2,LC_Work)),"->>>,>>>,>>9.99<")) + 
                                " X/L: " + TRIM(STRING(DECIMAL(ENTRY(3,LC_Work)),">>>,>>>,>>>,>>9")) + 
                                " Max.Liability: " + TRIM(STRING(DECIMAL(ENTRY(4,LC_Work)),">>>,>>>,>>>,>>9")).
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
                         TRIM(STRING(LD_CvrSI,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short +
                         " (" + TRIM(LC_CvrCode) + ")".
           END.
        END.
        IF LD_XoLoss > 0 THEN DO:
           LC_Notes = LC_Notes + CRLF + 
                      "IN EXCESS OF: " +
                      TRIM(STRING(LD_XoLoss,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short.
        END.
     END.
   END.
   IF FACESS.CessNotes <> "" THEN
      ASSIGN LC_Notes = LC_Notes + CRLF + 
                        (IF LC_Notes <> "" 
                            THEN (IF lToPrint 
                                     THEN "Notes: " 
                                     ELSE ("____________________N O T E S____________________" + CRLF))
                            ELSE "") +
                        FACESS.CessNotes.
   IF LC_Notes BEGINS CRLF THEN
      LC_Notes = SUBSTR(LC_Notes,3).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


