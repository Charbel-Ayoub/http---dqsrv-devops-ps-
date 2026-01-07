&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolPaym.w
 Description: Payment Frequency and Mode of POLCOM
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLUWREQ
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE MAIN-BROWSE      REQ-BRW
&SCOPED-DEFINE CHILD-TABLE      UWREQ
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
/* &SCOPED-DEFINE PRE-RUN          */
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR LL_CanEdit    AS LOG  NO-UNDO.
 DEF SHARED VAR LL_1UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_2UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_3UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LI_UWLevel    AS INT  NO-UNDO.

 DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
 DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
 DEF INPUT PARAMETER P_Action   AS CHAR NO-UNDO.
 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
 DEF VAR LL_CanEdit    AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_1UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_2UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 0   NO-UNDO.
 DEF VAR ENTITY-RECID AS RECID NO-UNDO.
 DEF VAR P_Action     AS CHAR  INIT "Edit" NO-UNDO.
 FIND LAST POLCOM WHERE polcom.pol_serno = 213496 NO-ERROR.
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

DEF VAR LL_Proposal   AS LOG  NO-UNDO.
DEF VAR LC_Required   AS CHAR NO-UNDO.
DEF VAR LC_Received   AS CHAR NO-UNDO.
DEF VAR LI_ReqOrder   AS INT  NO-UNDO.
DEF VAR LC_UWREQ      AS CHAR NO-UNDO.
DEF VAR lc_QAction    AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME REQ-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES UWREQ

/* Definitions for BROWSE REQ-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-REQ-BRW UWREQ.UR_Code UWREQ.UR_Desc ~
(IF substr(LC_Received,INDEX(LC_Required, UWREQ.UR_Code),1) = "Y" THEN "Yes" ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-REQ-BRW 
&Scoped-define QUERY-STRING-REQ-BRW FOR EACH UWREQ ~
      WHERE INDEX(LC_Required, UWREQ.UR_Code) > 0 NO-LOCK
&Scoped-define OPEN-QUERY-REQ-BRW OPEN QUERY REQ-BRW FOR EACH UWREQ ~
      WHERE INDEX(LC_Required, UWREQ.UR_Code) > 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-REQ-BRW UWREQ
&Scoped-define FIRST-TABLE-IN-QUERY-REQ-BRW UWREQ


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-REQ-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS Bn_Next LL_Amendment B_Help B_Done ~
Bn_Previous LL_Renewal REQ-BRW Btn_Qst 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus POLCOM.Nbr_Risks POLCOM.Policy_No POLCOM.Policy_Seq ~
POLCOM.Product POLCOM.Proposal POLCOM.Inception POLCOM.Expiry ~
POLCOM.Endors_No POLCOM.EndInception 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LI_RiskNo LL_Amendment LL_Renewal ~
LC_ReqStatus LI_PIN LC_PINName LC_Product LI_Insured LC_InsuredName ~
LC_CurCode LC_Hdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.Nbr_Risks LI_PIN LC_PINName POLCOM.Policy_No ~
POLCOM.Product LC_Product POLCOM.Proposal LI_Insured LC_InsuredName ~
POLCOM.Inception LC_CurCode POLCOM.Expiry 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Next 
     IMAGE-UP FILE "icons\nextsmlu":U
     IMAGE-DOWN FILE "icons\nextsmld":U
     IMAGE-INSENSITIVE FILE "icons\nextsmlh":U NO-FOCUS
     LABEL "Next Subject Matter Assured" 
     SIZE 4.2 BY .67.

DEFINE BUTTON Bn_Previous 
     IMAGE-UP FILE "icons\prevsmlu":U
     IMAGE-DOWN FILE "icons\prevsmld":U
     IMAGE-INSENSITIVE FILE "icons\prevsmlh":U NO-FOCUS
     LABEL "Previous Subject Matter Assured" 
     SIZE 4.2 BY .67.

DEFINE BUTTON Btn_Qst 
     LABEL "Questionnaire" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 39.8 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Hdr AS CHARACTER FORMAT " X(256)":U INITIAL " Underwriting Requirements" 
      VIEW-AS TEXT 
     SIZE 41 BY .76
     BGCOLOR 0 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 54.4 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 59 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 59 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Insured AS INTEGER FORMAT " >>>>>>>>":U INITIAL 0 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Insured PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_RiskNo AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Risk#" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6.6 BY 1 TOOLTIP "Currently Displayed Risk#"
     BGCOLOR 7 FGCOLOR 11  NO-UNDO.

DEFINE VARIABLE LC_ReqStatus AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Yes", "Y",
"No", "N"
     SIZE 9.8 BY 1.91 TOOLTIP "Received?"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-63
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 2.71.

DEFINE RECTANGLE RECT-64
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31 BY 1.76.

DEFINE RECTANGLE RECT-65
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.2 BY 1.91.

DEFINE RECTANGLE RECT-66
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16 BY 2.1.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.6 BY 3.38.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendment":L 
     VIEW-AS TOGGLE-BOX
     SIZE 16.4 BY .62 TOOLTIP "Amendment"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .62 TOOLTIP "Renewal"
     FGCOLOR 3 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY REQ-BRW FOR 
      UWREQ SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE REQ-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS REQ-BRW MAIN-WIN _STRUCTURED
  QUERY REQ-BRW NO-LOCK DISPLAY
      UWREQ.UR_Code FORMAT "X(1)":U COLUMN-FGCOLOR 4
      UWREQ.UR_Desc COLUMN-LABEL "Requirement Description" FORMAT "X(50)":U
            WIDTH 50.4 COLUMN-FONT 4
      (IF substr(LC_Received,INDEX(LC_Required, UWREQ.UR_Code),1) = "Y" THEN "Yes" ELSE "") COLUMN-LABEL "Received" FORMAT "    X(3)":U
            WIDTH 10.4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 72.6 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 EXPANDABLE TOOLTIP "Required Documents".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Next AT ROW 5.48 COL 45 HELP
          "Display Next Risk"
     POLCOM.Rec_Type AT ROW 1.38 COL 81.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.2 BY 3 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     POLCOM.OldSystem AT ROW 3.29 COL 65
          VIEW-AS TOGGLE-BOX
          SIZE 15 BY .62
          FGCOLOR 3 FONT 4
     POLCOM.Src_of_Bus AT ROW 4.67 COL 3.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.6 BY 1.48 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     LI_RiskNo AT ROW 5.05 COL 55 COLON-ALIGNED
     POLCOM.Nbr_Risks AT ROW 5.05 COL 65.6 COLON-ALIGNED
          LABEL "of" FORMAT ">>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6.6 BY 1 TOOLTIP "Total # of Risks"
          BGCOLOR 7 FGCOLOR 14 
     LL_Amendment AT ROW 6.43 COL 44.2 HELP
          "Amendment?"
     B_Help AT ROW 6.52 COL 62.4 HELP
          "Get Help"
     B_Done AT ROW 6.52 COL 68 HELP
          "Done"
     Bn_Previous AT ROW 4.91 COL 45 HELP
          "Display Previous Risk"
     LL_Renewal AT ROW 7.14 COL 44.2 HELP
          "Renewal?"
     REQ-BRW AT ROW 8.14 COL 1.8 HELP
          "Select U/w Requirement"
     LC_ReqStatus AT ROW 8.81 COL 77 HELP
          "Select whether Requirement is Received or Not" NO-LABEL
     Btn_Qst AT ROW 11.38 COL 75.6 HELP
          "Questionnaire"
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 21 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 101 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 114.4 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.8 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.81 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.81 COL 21 NO-LABEL
     POLCOM.Proposal AT ROW 1.81 COL 107.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.48 COL 10 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 25.6 NO-LABEL
     POLCOM.Inception AT ROW 2.62 COL 107.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception date"
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 3.14 COL 10 COLON-ALIGNED
     POLCOM.Expiry AT ROW 3.29 COL 107.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Endors_No AT ROW 4.81 COL 107.2 COLON-ALIGNED
          LABEL "No" FORMAT ">>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Endorsement/Receipt no"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 5.48 COL 107.2 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Endorsement Inception date"
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124 BY 17.14
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     LC_Hdr AT ROW 7.38 COL 2 NO-LABEL
     RECT-67 AT ROW 1.14 COL 80.6
     RECT-63 AT ROW 8.24 COL 75
     RECT-64 AT ROW 6.24 COL 43.4
     RECT-65 AT ROW 4.43 COL 93.8
     RECT-66 AT ROW 4.29 COL 2.2
     " Received?" VIEW-AS TEXT
          SIZE 12.2 BY .71 AT ROW 7.86 COL 76
          FONT 4
     " Endorsement" VIEW-AS TEXT
          SIZE 13.6 BY .67 AT ROW 4.14 COL 95.4
          FONT 4
     " Source" VIEW-AS TEXT
          SIZE 8.2 BY .67 AT ROW 3.95 COL 3.2
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 124 BY 17.14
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
         TITLE              = "Required Underwriting Documents"
         COLUMN             = 14
         ROW                = 3.86
         HEIGHT             = 17.14
         WIDTH              = 124
         MAX-HEIGHT         = 17.24
         MAX-WIDTH          = 124
         VIRTUAL-HEIGHT     = 17.24
         VIRTUAL-WIDTH      = 124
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
/* BROWSE-TAB REQ-BRW LL_Renewal MAIN-FRAME */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLUWREQ-MAIN".

/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Hdr IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR RADIO-SET LC_ReqStatus IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_RiskNo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Nbr_Risks IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-63 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-64 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-65 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-66 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE REQ-BRW
/* Query rebuild information for BROWSE REQ-BRW
     _TblList          = "ims.UWREQ"
     _Options          = "NO-LOCK"
     _Where[1]         = "INDEX(LC_Required, UWREQ.UR_Code) > 0"
     _FldNameList[1]   > ims.UWREQ.UR_Code
"UWREQ.UR_Code" ? ? "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.UWREQ.UR_Desc
"UWREQ.UR_Desc" "Requirement Description" ? "character" ? ? 4 ? ? ? no ? no no "50.4" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF substr(LC_Received,INDEX(LC_Required, UWREQ.UR_Code),1) = ""Y"" THEN ""Yes"" ELSE """")" "Received" "    X(3)" ? ? ? ? ? ? ? no ? no no "10.4" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE REQ-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_Next
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Next MAIN-WIN
ON CHOOSE OF Bn_Next IN FRAME MAIN-FRAME /* Next Subject Matter Assured */
DO:
   IF LI_RiskNo = POLCOM.Nbr_Risks OR NUM-ENTRIES(LC_UWReq) <> 4 THEN RETURN NO-APPLY.
   ASSIGN LI_RiskNo  = LI_RiskNo + 1
          LI_Insured = ALPINS.PIN
          ENTRY(2,LC_UWReq) = LC_Received.
   RUN SETVARS.
   DISPLAY LI_Insured LI_RiskNo LC_Hdr LC_InsuredName WITH FRAME MAIN-FRAME.
   {&OPEN-QUERY-REQ-BRW}
   RUN OVC-REQ-BRW.
   /*ASSIGN P_SMANo = LI_RiskNo.*/
   /*RUN OpenQuery.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Previous
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Previous MAIN-WIN
ON CHOOSE OF Bn_Previous IN FRAME MAIN-FRAME /* Previous Subject Matter Assured */
DO:
   IF LI_RiskNo = 1 THEN RETURN NO-APPLY.
   ASSIGN LI_RiskNo  = LI_RiskNo - 1
          LI_Insured = POLCOM.INSPIN
          ENTRY(4,LC_UWReq) = LC_Received.
   RUN SETVARS.
   DISPLAY LI_Insured LI_RiskNo LC_Hdr LC_InsuredName WITH FRAME MAIN-FRAME.
   {&OPEN-QUERY-REQ-BRW}
   RUN OVC-REQ-BRW.
   /*ASSIGN P_SMANo = LI_RiskNo.*/
   /*RUN OpenQuery.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Qst
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Qst MAIN-WIN
ON CHOOSE OF Btn_Qst IN FRAME MAIN-FRAME /* Questionnaire */
DO:
    RUN QstData.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF P_ACTION <> "VIEW" THEN DO:
      IF LI_RiskNo  = 1 THEN ASSIGN ENTRY(2,LC_UWReq) = LC_Received.
                        ELSE ASSIGN ENTRY(4,LC_UWReq) = LC_Received.
      IF POLCOM.UWReq = "" 
         THEN POLCOM.UWReq = (IF NUM-ENTRIES(LC_UWREQ) = 2 THEN "," ELSE ",,,").
         ELSE DO:
             ASSIGN ENTRY(2,POLCOM.UWReq) = ENTRY(2,LC_UWREQ).
             IF NUM-ENTRIES(LC_UWREQ) = 4 THEN 
                ASSIGN ENTRY(4,POLCOM.UWReq) = ENTRY(4,LC_UWREQ).
         END.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-WIN
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ReqStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ReqStatus MAIN-WIN
ON VALUE-CHANGED OF LC_ReqStatus IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_ReqStatus
          SUBSTR(LC_Received,LI_ReqOrder,1) = LC_ReqStatus
          LL_WORK = REQ-BRW:REFRESH().
   RUN OVC-REQ-BRW.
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


&Scoped-define SELF-NAME LL_Renewal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Renewal MAIN-WIN
ON VALUE-CHANGED OF LL_Renewal IN FRAME MAIN-FRAME /* Renewal */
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


&Scoped-define BROWSE-NAME REQ-BRW
&Scoped-define SELF-NAME REQ-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REQ-BRW MAIN-WIN
ON ENTRY OF REQ-BRW IN FRAME MAIN-FRAME
DO:
   RUN OVC-REQ-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REQ-BRW MAIN-WIN
ON LEFT-MOUSE-DBLCLICK OF REQ-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE UWREQ THEN DO:
      IF P_Action <> "View" THEN DO:
         ASSIGN LC_ReqStatus = (IF LC_ReqStatus = "Y" THEN "N" ELSE "Y")
                LC_ReqStatus:SCREEN-VALUE = LC_ReqStatus.
         APPLY "VALUE-CHANGED" TO LC_ReqStatus.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL REQ-BRW MAIN-WIN
ON VALUE-CHANGED OF REQ-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-REQ-BRW.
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
IF P_Action = "Subs" THEN 
   ASSIGN lc_QAction = "VIEW"
          P_Action   = "Edit".
ELSE ASSIGN lc_QAction = P_Action.

ASSIGN LC_Product     = PRODUCT.Prod_Desc
       LI_PIN         = PERSONS.PIN
       LC_PINName     = {incl\FullName.i}
       LI_Insured     = POLCOM.InsPIN
       LI_RiskNo      = 1
       LC_InsuredName = ""
       LI_Work        = (POLCOM.Policy_Seq MODULO 100)
       LL_Renewal     = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       LL_Proposal    = (POLCOM.Rec_Type = "0")
       LL_Amendment   = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
       LC_Work        = (IF LL_Proposal 
                            THEN (IF LL_Amendment 
                                     THEN "Policy Amendment" 
                                     ELSE (IF LL_Renewal 
                                              THEN "Policy Renewal"
                                              ELSE "New Business Proposal"))
                            ELSE (IF POLCOM.Rec_Type = "1"
                                     THEN "Most Recent Policy"
                                     ELSE "Policy History"))
       MAIN-WIN:TITLE = LC_Work + " - Required Underwriting Document(s)"
       POLCOM.Endors_No:LABEL = (IF LL_Renewal 
                                    THEN "Receipt"
                                    ELSE POLCOM.Endors_No:LABEL).

ASSIGN LC_UWReq = " , ".
IF NUM-ENTRIES(POLCOM.UWReq) > 1 THEN 
   ASSIGN ENTRY(1,LC_UWReq) = ENTRY(1,POLCOM.UWReq)
          ENTRY(2,LC_UWReq) = ENTRY(2,POLCOM.UWReq).

IF POLCOM.Nbr_Risks = 2 AND PRODUCT.ALProduct THEN DO:
   FIND ALPINS WHERE ALPINS.POL_SERNO = POLCOM.POL_SERNO 
                 AND ALPINS.PIN <> POLCOM.INSPIN NO-LOCK NO-ERROR.
   IF  AVAILABLE ALPINS THEN DO:
       ASSIGN LC_UWReq = LC_UWReq + ", , ".
       IF NUM-ENTRIES(POLCOM.UWReq) > 2 THEN 
          ASSIGN ENTRY(3,LC_UWReq) = ENTRY(3,POLCOM.UWReq)
                 ENTRY(4,LC_UWReq) = ENTRY(4,POLCOM.UWReq).
   END.
END.

RUN SETVARS.
/*
IF POLCOM.UWReq <> "" THEN
   ASSIGN LC_Required  = ENTRY(1,POLCOM.UWReq)
          LC_Received  = ENTRY(2,POLCOM.UWReq).
ELSE
   ASSIGN LC_Required  = ""
          LC_Received  = "".

IF LC_Required <> "" THEN
   LC_Hdr = STRING(LENGTH(LC_Required),">>9") + 
            " Underwriting Requirement" + (IF LENGTH(LC_Required) > 1 THEN "s" ELSE "").
ELSE
   LC_Hdr = " Underwriting Requirements: None".

IF LI_Insured = LI_PIN THEN
   LC_InsuredName = LC_PINName.
ELSE DO:
   IF LI_Insured > 0 THEN
      RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
END.
*/
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CurCode  = ENTRY(1,LC_Work).

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Disable_ui MAIN-WIN  _DEFAULT-DISABLE
PROCEDURE Disable_ui :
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
  DISPLAY LI_RiskNo LL_Amendment LL_Renewal LC_ReqStatus LI_PIN LC_PINName 
          LC_Product LI_Insured LC_InsuredName LC_CurCode LC_Hdr 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Src_of_Bus POLCOM.Nbr_Risks 
          POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal 
          POLCOM.Inception POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE Bn_Next POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Src_of_Bus 
         LL_Amendment B_Help B_Done Bn_Previous LL_Renewal REQ-BRW Btn_Qst 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-REQ-BRW MAIN-WIN 
PROCEDURE OVC-REQ-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF NUM-ENTRIES(LC_UWReq) < 4 THEN 
       HIDE Bn_Next Bn_Previous ims.POLCOM.Nbr_Risks LI_RiskNo.
    IF AVAILABLE UWREQ THEN DO:
       DISPLAY LC_ReqStatus
          WITH FRAME MAIN-FRAME.
       ASSIGN ll_work = CAN-FIND(FIRST CODES WHERE codes.Tbl_Name = "_UWREQ-LINK"
                                                                   AND Codes.Code     = UWREQ.UR_Code + "-" + POLCOM.PRODUCT NO-LOCK).
       ASSIGN LI_ReqOrder  = INDEX(LC_Required,UWREQ.UR_Code)
              LC_ReqStatus = SUBSTR(LC_Received,LI_ReqOrder,1)
              LC_ReqStatus:SCREEN-VALUE = LC_ReqStatus
              Btn_Qst:VISIBLE = ll_work
              Btn_Qst:SENSITIVE = ll_work
              LC_ReqStatus:SENSITIVE = (P_Action <> "VIEW" AND NOT ll_work ).
    END.
    ELSE DO: 
       ASSIGN LC_ReqStatus:VISIBLE = no
              Btn_Qst:VISIBLE = NO.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE QstData MAIN-WIN 
PROCEDURE QstData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    DEF VAR LL_QST      AS LOG  NO-UNDO.
    RUN INSUR\re\UWQ-ANS.w(lc_QAction,POLCOM.POL_SERNO,LI_Insured, UWREQ.UR_Code, MAIN-WIN, OUTPUT LL_QST).
    ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
           MAIN-WIN:VISIBLE = TRUE.
    IF lc_QAction = "Edit" and NOT LL_QST THEN DO:
       RUN INSUR\re\Ck_QstAnswer.p (POLCOM.POL_SERNO,LI_Insured, UWREQ.UR_Code, YES, output ll_qst).
       LC_ReqStatus:SCREEN-VALUE = STRING(LL_QST,"Y/N").
       APPLY "VALUE-CHANGED" TO LC_ReqStatus.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SETVARS MAIN-WIN 
PROCEDURE SETVARS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO:
    IF LI_RiskNo = 1 THEN ASSIGN LC_Required  = ENTRY(1,LC_UWReq)
                                 LC_Received  = ENTRY(2,LC_UWReq).
                     ELSE ASSIGN LC_Required  = ENTRY(3,LC_UWReq)
                                 LC_Received  = ENTRY(4,LC_UWReq).
    
    IF LC_Required <> "" THEN
       LC_Hdr = STRING(LENGTH(LC_Required),">>9") + 
                " Underwriting Requirement" + (IF LENGTH(LC_Required) > 1 THEN "s" ELSE "").
    ELSE
       LC_Hdr = " Underwriting Requirements: None".
    
    IF LI_Insured = LI_PIN THEN
       LC_InsuredName = LC_PINName.
    ELSE DO:
       IF LI_Insured > 0 THEN
          RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

