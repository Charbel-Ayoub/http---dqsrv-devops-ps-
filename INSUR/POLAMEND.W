&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolAmend.w
 Description: Create Technical Amendment of an In Force Policy.
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLAMEND
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE MAIN-BROWSE      SUBFYL-BRW
&SCOPED-DEFINE CHILD-TABLE      SUBFYL
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
/* &SCOPED-DEFINE CAPS-LIST        */
/* &SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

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
 DEF INPUT  PARAMETER WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER AMEND-REC   AS RECID         NO-UNDO.
&ELSE
 DEF VAR LL_CanEdit    AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_1UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_2UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 2   NO-UNDO.
 DEF VAR ENTITY-RECID  AS RECID         NO-UNDO.
 DEF VAR AMEND-REC     AS RECID         NO-UNDO.
 
 FIND  POLCOM WHERE POLCOM.Pol_SerNo = 512086 NO-ERROR.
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

{incl\TM-InitX.i}
{incl\GetProg.i}

DEF VAR LL_Amendment    AS LOG   NO-UNDO.
DEF VAR LL_Proposal     AS LOG   NO-UNDO.
DEF VAR LH_Widget       AS WIDGET-HANDLE NO-UNDO.
DEF VAR LI_Year         AS INT   NO-UNDO.
DEF VAR P_Action        AS CHAR  NO-UNDO.
DEF VAR LI_DefProposal  AS INT   NO-UNDO.
DEF VAR LD_MinInception AS DATE  NO-UNDO.
DEF VAR LD_MaxInception AS DATE  NO-UNDO.
DEF VAR LD_MinExpiry    AS DATE  NO-UNDO.
DEF VAR LD_MaxExpiry    AS DATE  NO-UNDO.
DEF VAR LL_Done         AS LOG   NO-UNDO.
DEF VAR LL_OpenCover    AS LOG   NO-UNDO.
DEF VAR LC_BackDatedMsg AS CHAR  NO-UNDO.
DEF VAR LL_Renewal      AS LOG   NO-UNDO.
DEF VAR LD_Cost         AS DEC   NO-UNDO.
DEF VAR LD_PolCurRate   AS DEC   NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LL_NextRICession AS LOG  NO-UNDO.
DEF VAR LL_TPPROD       AS LOG   NO-UNDO.
DEF VAR LC_Program AS CHAR NO-UNDO.
DEF VAR ld_prvprm     AS  DATE         NO-UNDO.
DEF VAR ld_nextprm    AS  DATE         NO-UNDO.
DEF VAR li_policyno   AS INT NO-UNDO.
DEF VAR li_policyseq   AS INT NO-UNDO.
DEF VAR ll_unitlnk     AS LOG NO-UNDO.
DEF VAR LC_error        AS CHAR NO-UNDO.
DEF BUFFER bb-polcom FOR polcom.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME SUBFYL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SUBFYL

/* Definitions for BROWSE SUBFYL-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-SUBFYL-BRW SUBFYL.Endors_No ~
(Entry(Integer(SUBFYL.Sub_Type) + 1, "New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation")) ~
SUBFYL.Is_Issued SUBFYL.Issued SUBFYL.Inception SUBFYL.Expiry 
&Scoped-define ENABLED-FIELDS-IN-QUERY-SUBFYL-BRW 
&Scoped-define QUERY-STRING-SUBFYL-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No NO-LOCK ~
    BY SUBFYL.Issued DESCENDING
&Scoped-define OPEN-QUERY-SUBFYL-BRW OPEN QUERY SUBFYL-BRW FOR EACH SUBFYL ~
      WHERE SUBFYL.Product = POLCOM.Product ~
 AND SUBFYL.Policy_No = POLCOM.Policy_No NO-LOCK ~
    BY SUBFYL.Issued DESCENDING.
&Scoped-define TABLES-IN-QUERY-SUBFYL-BRW SUBFYL
&Scoped-define FIRST-TABLE-IN-QUERY-SUBFYL-BRW SUBFYL


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-SUBFYL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS Bn_Create B_Reports B_Help LI_Proposal ~
SUBFYL-BRW LD_Inception LD_Expiry B_Done 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.OldSystem ~
POLCOM.Src_of_Bus SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.FC_Charges ~
SUBFYL.LC_Charges SUBFYL.FC_Cost SUBFYL.LC_Cost SUBFYL.FC_Fixed ~
SUBFYL.LC_Fixed SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax ~
SUBFYL.LC_Tax SUBFYL.FC_Total SUBFYL.LC_Total POLCOM.Policy_No ~
POLCOM.Policy_Seq POLCOM.Product POLCOM.Inception POLCOM.Expiry ~
POLCOM.Endors_No POLCOM.EndInception 
&Scoped-define DISPLAYED-TABLES POLCOM SUBFYL
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-define SECOND-DISPLAYED-TABLE SUBFYL
&Scoped-Define DISPLAYED-OBJECTS LI_Proposal LD_Inception LD_Expiry LI_PIN ~
LC_PINName LC_Product LI_Insured LC_InsuredName LC_CurCode FILL-IN-8 ~
LC_CurShort LC_LocalCY LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.FC_Charges ~
SUBFYL.LC_Charges SUBFYL.FC_Cost SUBFYL.LC_Cost SUBFYL.FC_Fixed ~
SUBFYL.LC_Fixed SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax ~
SUBFYL.LC_Tax SUBFYL.FC_Total SUBFYL.LC_Total LC_Status 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Create  NO-FOCUS
     LABEL "Create &Amendment":L 
     SIZE 23.2 BY 1.14
     FONT 4.

DEFINE BUTTON Btn_export 
     LABEL "Upload Kynetic History" 
     SIZE 26.2 BY 1.

DEFINE BUTTON B_Done  NO-FOCUS
     LABEL "Cancel":L 
     SIZE 10.6 BY 1.14
     BGCOLOR 8 FONT 4.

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
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE LC_SglPremMsg AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 86 BY 4.19 TOOLTIP "Important Notice"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE FILL-IN-8 AS CHARACTER FORMAT "X(256)":U INITIAL "Subscriptions" 
      VIEW-AS TEXT 
     SIZE 18.6 BY .86
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 38.4 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurShort AS CHARACTER FORMAT " X(4)":U 
      VIEW-AS TEXT 
     SIZE 11 BY 1 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 63.2 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LocalCY AS CHARACTER FORMAT " X(4)":U 
      VIEW-AS TEXT 
     SIZE 11 BY 1 TOOLTIP "Local Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 67.2 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 67.2 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 38.6 BY .81 TOOLTIP "Selected Subscription Record Status"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Expiry AS DATE FORMAT "99/99/9999":U 
     LABEL "Expiry date" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Inception AS DATE FORMAT "99/99/9999":U 
     LABEL "Effective date" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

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

DEFINE VARIABLE LI_Proposal AS INTEGER FORMAT ">>>>>>>9" INITIAL 0 
     LABEL "Proposal No" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 .

DEFINE RECTANGLE RECT-105
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.8 BY 2.1.

DEFINE RECTANGLE RECT-106
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.8 BY 4.38.

DEFINE RECTANGLE RECT-60
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.8 BY 1.62.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 47.8 BY 3.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY SUBFYL-BRW FOR 
      SUBFYL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE SUBFYL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SUBFYL-BRW MAIN-WIN _STRUCTURED
  QUERY SUBFYL-BRW NO-LOCK DISPLAY
      SUBFYL.Endors_No COLUMN-LABEL "End/Recpt" FORMAT ">>>>>>>>":U
            COLUMN-FGCOLOR 4
      (Entry(Integer(SUBFYL.Sub_Type) + 1, "New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation")) COLUMN-LABEL "Record Type" FORMAT "X(15)":U
            WIDTH 16 COLUMN-FGCOLOR 4
      SUBFYL.Is_Issued FORMAT "yes/no":U
      SUBFYL.Issued FORMAT "99/99/9999":U
      SUBFYL.Inception COLUMN-LABEL "  Inception" FORMAT "99/99/9999":U
      SUBFYL.Expiry COLUMN-LABEL "Expiry date" FORMAT "99/99/9999":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 78.2 BY 10.48
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .68 EXPANDABLE TOOLTIP "Policy Subscriptions Record".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Create AT ROW 6.57 COL 89.4 HELP
          "Create Amendment"
     POLCOM.Rec_Type AT ROW 1.29 COL 89.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U
          SIZE 13 BY 2.05 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     POLCOM.OldSystem AT ROW 3.19 COL 73.2
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .62 TOOLTIP "Active if Record is from Old System"
          FGCOLOR 3 FONT 4
     POLCOM.Src_of_Bus AT ROW 3.57 COL 89.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.4 BY 1.71 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     LC_SglPremMsg AT ROW 3.86 COL 2 NO-LABEL
     B_Reports AT ROW 6.52 COL 113 HELP
          "Generate Reports"
     B_Help AT ROW 6.52 COL 118.6 HELP
          "Get Help on R/I Cessions"
     Btn_export AT ROW 8.14 COL 53.6 HELP
          "Upload"
     LI_Proposal AT ROW 8.19 COL 113 COLON-ALIGNED HELP
          "Proposal No" DEBLANK  AUTO-RETURN 
     SUBFYL-BRW AT ROW 9.1 COL 1.6 HELP
          "Policy Subscription Records"
     LD_Inception AT ROW 9.24 COL 113 COLON-ALIGNED HELP
          "Enter Amendment Effective date" AUTO-RETURN 
     LD_Expiry AT ROW 10.29 COL 113 COLON-ALIGNED HELP
          "Enter Amendment Expiry date" AUTO-RETURN 
     SUBFYL.FC_Net AT ROW 12.71 COL 89.4 COLON-ALIGNED
          LABEL "Net" FORMAT "->>>,>>>,>>>,>>9.99<"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1 TOOLTIP "Net Premium in Policy C/Y"
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.LC_Net AT ROW 12.71 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1 TOOLTIP "Net Premium in Policy C/Y"
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Charges AT ROW 13.71 COL 89.4 COLON-ALIGNED FORMAT "->>>,>>>,>>>,>>9.99<"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.LC_Charges AT ROW 13.71 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Cost AT ROW 14.71 COL 89.4 COLON-ALIGNED
          LABEL "Cost"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.LC_Cost AT ROW 14.71 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Fixed AT ROW 15.71 COL 89.4 COLON-ALIGNED
          LABEL "Fixed"
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.LC_Fixed AT ROW 15.71 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Stamps AT ROW 16.71 COL 89.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.LC_Stamps AT ROW 16.71 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Tax AT ROW 17.71 COL 89.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 137.4 BY 19.81
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     SUBFYL.LC_Tax AT ROW 17.71 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.FC_Total AT ROW 18.76 COL 89.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1 TOOLTIP "Total Premium in Policy C/Y"
          BGCOLOR 7 FGCOLOR 14 
     SUBFYL.LC_Total AT ROW 18.76 COL 113 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 21.8 BY 1 TOOLTIP "Total Premium in Local C/Y"
          BGCOLOR 7 FGCOLOR 14 
     B_Done AT ROW 6.57 COL 125 HELP
          "Cancel Amendment Creation"
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 20.8 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 113 COLON-ALIGNED AUTO-RETURN 
          LABEL "Policy" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 127.4 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.2 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.81 COL 9.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.81 COL 20.8 NO-LABEL
     POLCOM.Inception AT ROW 1.81 COL 119.6 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.48 COL 9.4 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.48 COL 24.8 NO-LABEL
     POLCOM.Expiry AT ROW 2.48 COL 119.6 COLON-ALIGNED
          LABEL "Expiry"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 3.14 COL 9.4 COLON-ALIGNED
     POLCOM.Endors_No AT ROW 4 COL 119.6 COLON-ALIGNED
          LABEL "No" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Latest Endorsement no"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 4.67 COL 119.6 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.NextRIPrem AT ROW 5.62 COL 119.6 COLON-ALIGNED
          LABEL "Next R/I Premium Cession"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 12 FGCOLOR 15 
     FILL-IN-8 AT ROW 8.14 COL 1.6 NO-LABEL
     LC_CurShort AT ROW 11.62 COL 89.4 COLON-ALIGNED NO-LABEL
     LC_LocalCY AT ROW 11.62 COL 113 COLON-ALIGNED NO-LABEL
     LC_Status AT ROW 19.67 COL 1.6
     RECT-105 AT ROW 3.43 COL 88.6
     RECT-106 AT ROW 1.14 COL 88.6
     RECT-60 AT ROW 6.38 COL 88.6
     RECT-67 AT ROW 7.91 COL 88.6
     " Endorsement" VIEW-AS TEXT
          SIZE 13.8 BY .62 AT ROW 3.14 COL 104.4
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 137.4 BY 19.81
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
         TITLE              = "Technical Amendment"
         COLUMN             = 45.4
         ROW                = 7.67
         HEIGHT             = 19.91
         WIDTH              = 137.4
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
/* BROWSE-TAB SUBFYL-BRW LI_Proposal MAIN-FRAME */
/* SETTINGS FOR BUTTON Btn_export IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_export:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "POLAMEND-MAIN".

/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Charges IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Cost IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Fixed IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Net IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Tax IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Total IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN FILL-IN-8 IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Charges IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Cost IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CurShort IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Fixed IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_LocalCY IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Net IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR EDITOR LC_SglPremMsg IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_SglPremMsg:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       LC_SglPremMsg:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN SUBFYL.LC_Stamps IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Tax IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Total IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.NextRIPrem IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       POLCOM.NextRIPrem:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-105 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-106 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-60 IN FRAME MAIN-FRAME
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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SUBFYL-BRW
/* Query rebuild information for BROWSE SUBFYL-BRW
     _TblList          = "ims.SUBFYL"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.SUBFYL.Issued|no"
     _Where[1]         = "SUBFYL.Product = POLCOM.Product
 AND SUBFYL.Policy_No = POLCOM.Policy_No"
     _FldNameList[1]   > ims.SUBFYL.Endors_No
"SUBFYL.Endors_No" "End/Recpt" ">>>>>>>>" "integer" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"(Entry(Integer(SUBFYL.Sub_Type) + 1, ""New,Endorsement,,Renewal,,,-New,Cancellation,-Cancellation""))" "Record Type" "X(15)" ? ? 4 ? ? ? ? no ? no no "16" yes no no "U" "" ""
     _FldNameList[3]   = ims.SUBFYL.Is_Issued
     _FldNameList[4]   = ims.SUBFYL.Issued
     _FldNameList[5]   > ims.SUBFYL.Inception
"SUBFYL.Inception" "  Inception" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.SUBFYL.Expiry
"SUBFYL.Expiry" "Expiry date" ? "date" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE SUBFYL-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Bn_Create
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Create MAIN-WIN
ON CHOOSE OF Bn_Create IN FRAME MAIN-FRAME /* Create Amendment */
DO:
 DEF VAR LI_NewSerNo    AS INT   NO-UNDO.
 DEF VAR LR_SourceRec   AS RECID NO-UNDO.
 DEF VAR LI_PolSeq      AS INT   NO-UNDO.
 DEF VAR LD_Date        AS DATE  NO-UNDO.  
 DEF VAR LD_NextRICession AS DATE NO-UNDO.
 DEF VAR LL_RIAmendment AS LOG  NO-UNDO.
 DEF VAR LD_SAVENDINCP  AS DATE NO-UNDO.
 DEF VAR LC_polstat     AS CHAR NO-UNDO.
 DEF VAR LI_SHARE       AS int  NO-UNDO.
 DEF VAR cOldSrcOfBus   AS CHAR NO-UNDO.
 DEF VAR li_seq         AS int  NO-UNDO.
 DEF VAR LC_polseq      AS CHAR NO-UNDO.
 DEF VAR LC_seq         AS CHAR NO-UNDO.
 DEF VAR LC_yr          AS CHAR NO-UNDO.
 DEF VAR Lc_currentseq  AS CHAR NO-UNDO.
 DEF VAR li_polno       AS INT  NO-UNDO.
 DEF VAR li_count       AS INT  NO-UNDO.
 DEF VAR Ld_oldSOP      AS DEC  NO-UNDO.
 DEF VAR Ld_oldSOPI     AS DEC  NO-UNDO.
 DEF VAR LSOP           AS DEC  NO-UNDO.
 DEF VAR LSOPI          AS DEC  NO-UNDO.
 DEF VAR LC_Msg         AS CHAR NO-UNDO.
 DEF VAR LI_StrNo       AS INT  NO-UNDO.
 DEF VAR LI_NewStrNo    AS INT  NO-UNDO.

 DEF BUFFER B-POLCOM FOR POLCOM.
 ASSIGN LI_Proposal
        LD_Inception
        LD_Expiry
        LI_NewSerNo  = 0
        LI_SHARE = 0
        LL_NextRICession = no
        LL_RIAmendment = no
        LD_NextRICession = POLCOM.NextRIPrem
        LR_SourceRec = RECID(POLCOM)
        LI_Work = (LD_Inception - TODAY).
 IF LD_Inception > TODAY AND
    LI_Work > 30 THEN DO:
    LL_Work = no.
    MESSAGE "ATTENTION" GC_UserID SKIP(1)
            "This Amendment have an Inception Date that is" SKIP 
            "is" TRIM(STRING(LI_Work)) "Days Ahead of Today." SKIP(1)
            "Sure you want to Proceed?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm Inception Date"
     UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
 END.

 IF PRODUCT.Category <> "M" THEN DO:
    IF LD_Inception < POLCOM.Inception OR
       LD_Inception > LD_MaxInception THEN DO:
       MESSAGE "Invalid Inception Date!" SKIP(1)
               "Acceptable Range: " + STRING(POLCOM.Inception, "99/99/9999") +
                  " - " + STRING(LD_MaxInception, "99/99/9999") SKIP(1)
               LC_SglPremMsg
          VIEW-AS ALERT-BOX ERROR.
       APPLY "ENTRY" TO LD_Inception.
       RETURN NO-APPLY.
    END.

    IF LD_Expiry < LD_MinExpiry OR
       LD_Expiry > LD_MaxExpiry THEN DO:
       MESSAGE "Invalid Expiry Date!" SKIP(1)
               "Acceptable Range: " + STRING(LD_MinExpiry, "99/99/9999") +
                  " - " + STRING(LD_MaxExpiry, "99/99/9999")
          VIEW-AS ALERT-BOX ERROR.
       APPLY "ENTRY" TO LD_Expiry.
       RETURN NO-APPLY.
    END.
    /*
    IF PRODUCT.Long_Term AND
       DAY(LD_Inception) <> DAY(POLCOM.Next_Premium) THEN DO:
       MESSAGE "        Invalid Inception Date!" SKIP(1)
               "Must have the Same Original Inception Day!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       APPLY "ENTRY" TO LD_Expiry.
       RETURN NO-APPLY.
    END.
    */
    IF LD_Inception < LD_MinInception THEN DO:
       LL_Work = no.
       MESSAGE "                  ATTENTION!" SKIP(1)
               "Amendment Effective Date is Retroactive." SKIP
               "Last Amendment Date is: " + STRING(LD_MinInception, "99/99/9999") SKIP(1)
               "           Do you wish to Proceed?"
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
       IF NOT LL_Work THEN DO:
          APPLY "ENTRY" TO LD_Inception.
          RETURN NO-APPLY.
       END.
    END.
    ELSE DO:
       IF LD_Inception = POLCOM.NextRIPrem AND
          POLCOM.NextRIPrem < POLCOM.Expiry THEN DO:
          ASSIGN LL_NextRICession = yes.
          RUN lib\AddMth.p (INPUT-OUTPUT LD_NextRICession, 12).
          IF LD_NextRICession > LD_Expiry THEN
             LD_NextRICession = LD_Expiry.
          IF PRODUCT.Long_Term THEN DO:
             LL_RIAmendment = NO.
          END.
          ELSE DO:
              LL_RIAmendment = ?.
              MESSAGE "ATTENTION" GC_UserID SKIP(1)
                      "This Amendment Inception Date Coincides with the" SKIP 
                      "Policy Next R/I Cession." SKIP(1)
                      "Is this an INTERNAL STANDALONE AMENDMENT" SKIP
                      "Just to RENEW the REINSURANCE CESSION?" SKIP(1)
                      "(YES means you CANNOT Change the Risk," SKIP
                      "  NO means you MAY Change the Risk)." SKIP(1)
                 VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
                TITLE "Internal Reinsurance Cession Amendment?"
               UPDATE LL_RIAmendment.
              IF LL_RIAmendment = ? THEN RETURN NO-APPLY.
          END.
       END.
    END.
    IF  NOT LL_RIAmendment THEN DO: /*joe req# 11771*/
        RUN CheckClaims.
        IF RETURN-VALUE = "ERROR" THEN 
            RETURN NO-APPLY.  
        RUN CheckSuspension.
        IF RETURN-VALUE = "ERROR" THEN 
            RETURN NO-APPLY. 
    END.
    
 END.
 ELSE DO:
    IF LD_Inception < POLCOM.Inception OR
       LD_Inception > LD_MaxInception THEN DO:
       MESSAGE "Invalid Inception Date!" SKIP(1)
               "Acceptable Range: " + STRING(POLCOM.Inception, "99/99/9999") +
                  " - " + STRING(LD_MaxInception, "99/99/9999") SKIP(1)
               LC_SglPremMsg
          VIEW-AS ALERT-BOX ERROR.
       APPLY "ENTRY" TO LD_Inception.
       RETURN NO-APPLY.
    END.
    RUN CheckClaims.
    IF RETURN-VALUE = "ERROR" THEN 
       RETURN NO-APPLY. 
 END.
 
 DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":   
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no.
   {incl\wait.i}
   RUN lib\Message.p (MAIN-WIN, "Creating Amendment Record - Please wait...",
                     {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   cOldSrcOfBus = POLCOM.Src_of_Bus.
   IF LL_TPPROD THEN DO:
      FIND CURRENT POLCOM NO-ERROR.
      IF AVAILABLE POLCOM THEN DO:
         ASSIGN POLCOM.SRC_OF_BUS = "0".
      END.
   END.
   ASSIGN LC_polstat = POLCOM.Status_Code
          POLCOM.Status_Code = "A".
   /***********
   _KYN2KEX WAS HERE
   **********/
   IF product.alproduct AND product.ulproduct AND LD_Inception < POLCOM.Next_Premium THEN DO:
       ASSIGN LC_WORK = STRING(POLCOM.Policy_Seq,"9999")
              Lc_Yr   = SUBSTR(LC_WORK,1,2)
              Lc_Seq  = "00"
              Lc_currentseq = STRING(lc_Yr,"99") + STRING(lc_seq,"99")
              li_seq = INT(LC_currentseq)
              li_polno  = polcom.policy_no
              li_count  = 0.
          FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type   = "2"
                                AND B-POLCOM.Product    = product.product
                                AND B-POLCOM.Policy_No  = li_polno
                                AND B-POLCOM.policy_seq  < Li_seq EXCLUSIVE-LOCK NO-ERROR. 
          IF NOT AVAILABLE B-POLCOM THEN DO:
             RUN lib\Message.p (MAIN-WIN, "",
                   {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
             MESSAGE "Could not create Retro-active Amendment" SKIP "You must Upload Policy History!"
             VIEW-AS ALERT-BOX INFORMATION BUTTONS OK.
             AMEND-REC = ?.
             UNDO,LEAVE.
          END. 
          ASSIGN LC_polstat = B-POLCOM.Status_Code.
          FIND POLCOM WHERE RECID(POLCOM) = RECID(B-POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   END.

   IF product.alproduct THEN DO:
       LL_WORK = NO.
       FIND CODES WHERE CODES.TBL_NAME = "_KYN2KEX"
                    AND CODES.CODE     = PRODUCT.PRODUCT NO-LOCK NO-ERROR.
       IF AVAIL CODES THEN DO:
           IF POLCOM.STR_NO = INT(CODES.ENG_SHORT) THEN DO:
               ASSIGN LC_Msg   = CODES.FRN_FULL
                      LI_StrNo = PRODUCT.Prod_Str.
           END.
           ELSE DO:
               ASSIGN LC_Msg   = CODES.ENG_FULL
                      LI_StrNo = INT(CODES.ENG_SHORT).
           END.
           MESSAGE "Would you Like to " + LC_Msg + "?"
                   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                   TITLE "Please Confirm Strategy Switching"
           UPDATE LL_Work.

           IF LL_Work THEN DO: /* CHECK IF STRATEGY EXISTS*/
               FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                              AND PRODSTR.Str_No  = LI_StrNo NO-LOCK NO-ERROR.
               IF NOT AVAILABLE PRODSTR THEN UNDO, LEAVE.
               ASSIGN LI_NewStrNo = PRODSTR.Str_No.
           END.
       END.
   END.

   ASSIGN POLCOM.Status_Code = "A"
          LD_SAVENDINCP = POLCOM.EndInception
          POLCOM.EndInception = LD_Inception.
   RUN insur\PolCopy.p (BUFFER POLCOM, BUFFER PRODUCT, BUFFER PRODSTR, OUTPUT LI_NewSerNo).
   ASSIGN POLCOM.EndInception = LD_SAVENDINCP
          LC_WORK = RETURN-VALUE
          CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
          FRAME MAIN-FRAME:SENSITIVE = yes.
   RUN lib\Message.p (MAIN-WIN, "",
                     {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT WH_WORK).
   IF LC_WORK <> "" THEN DO:
      IF NOT product.alproduct THEN DO:
          MESSAGE "ATTENTION" GC_UserID SKIP(1)
                  "An Error Occured while Creating Amendment!" SKIP
                  "  Error Code:" LC_Work SKIP(1)
                  "  Amendment was Not Created!" SKIP(1)
             VIEW-AS ALERT-BOX INFORMATION.
          AMEND-REC = ?.
          UNDO,LEAVE.
      END.
      ELSE DO:
          MESSAGE "ATTENTION" GC_UserID SKIP(1)
                  "An Error Occured while Creating Amendment!" SKIP
                  "  Error Code:" LC_Work SKIP(1)
                  "  However, the Amendment was Created!" SKIP(1)
             VIEW-AS ALERT-BOX INFORMATION.
          FIND bb-polcom WHERE bb-polcom.pol_serno = LI_NewSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE bb-polcom THEN DO:
              MESSAGE "The new policy created was lost!" SKIP
                      "Amendment was Not Created!" SKIP(1)
                 VIEW-AS ALERT-BOX INFORMATION.
              AMEND-REC = ?.
              UNDO,LEAVE.
          END.
          ASSIGN bb-polcom.Status_Code = "0".
      END.
      /*ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
      APPLY "CLOSE" TO THIS-PROCEDURE.
      UNDO, RETURN "ERROR".*/
   END.
   ASSIGN POLCOM.Status_Code = "A"    
          POLCOM.SRC_OF_BUS  = (IF LL_TPPROD THEN "1" ELSE cOldSrcOfBus) /* Amendment in Process */
          LC_WORK   = STRING(POLCOM.Policy_Seq,"9999")
          LI_Year   = INTEGER(SUBSTR(LC_WORK,1,2))
          LI_PolSeq = INTEGER(SUBSTR(LC_WORK,3,2)) + 1.
   IF NOT LL_OpenCover THEN DO:
      /* Check if an Amendment was Cancelled in between */
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type   = "2"
                         AND MAIN-BUFFER.Product    = POLCOM.Product
                         AND MAIN-BUFFER.Policy_No  = POLCOM.Policy_No 
                         AND MAIN-BUFFER.Policy_Seq = (LI_Year * 100) + LI_PolSeq NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER THEN DO:
         LI_PolSeq = LI_PolSeq + 1.
      END.
   END.
   ELSE DO:         /* Open Cover Certificate */
      ASSIGN LI_PolSeq = LI_PolSeq - 1. /* User same Policy_Seq */
   END.
   FIND MAIN-BUFFER WHERE MAIN-BUFFER.Pol_SerNo = LI_NewSerNo 
                       EXCLUSIVE-LOCK NO-ERROR.
   IF NOT AVAILABLE MAIN-BUFFER THEN DO:
      MESSAGE "Policy Serial# " + Trim(String(LI_NewSerNo,">>>>>>>9")) +
                 "was just Created and could not be Found!" SKIP(1)
               "Please, Inform System Admin." SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "System Error".
      /*ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
      APPLY "CLOSE" TO THIS-PROCEDURE.*/
      UNDO, LEAVE. /*RETURN "ERROR".*/
   END.

   RUN CreateAmendmentNote.
   IF RETURN-VALUE <> "" THEN DO:
      APPLY "CLOSE" TO THIS-PROCEDURE.
      /*UNDO, RETURN "ERROR".*/
      UNDO, LEAVE.
   END.
   ASSIGN AMEND-REC = RECID(MAIN-BUFFER)    /* Returned */
          MAIN-BUFFER.SRC_OF_BUS = (IF LL_TPPROD THEN "1" ELSE MAIN-BUFFER.SRC_OF_BUS)
          MAIN-BUFFER.NbrAmend   = MAIN-BUFFER.NbrAmend + 1
          MAIN-BUFFER.Proposal   = LI_Proposal
          MAIN-BUFFER.Issued     = ?
          MAIN-BUFFER.Endors_No = 0
          MAIN-BUFFER.Status_Date = TODAY
          MAIN-BUFFER.PropSigned = LL_RIAmendment
          MAIN-BUFFER.PropSigned = (IF LL_TPPROD THEN yes ELSE MAIN-BUFFER.PropSigned)          
          MAIN-BUFFER.PolicySigned = no
          MAIN-BUFFER.User_No = GI_UserNo
          MAIN-BUFFER.UWLevel = 0
          MAIN-BUFFER.OldSystem = no
          MAIN-BUFFER.OtherData = STRING(TODAY,"99/99/9999") + "," +
                                  STRING(TIME,"HH:MM") + "," +
                                  GC_Agency + "," +
                                  TRIM(STRING(GI_UserNo)) + "," +
                                  (IF LL_RIAmendment THEN "RI" ELSE "") + ",,,," + 
                                  POLCOM.Pay_Frq + "," + LC_polstat + "," + STRING(LI_SHARE) + ",0,".
   
   IF PRODUCT.ALPRODUCT AND LI_NewStrNo > 0 THEN ASSIGN MAIN-BUFFER.STR_NO = LI_NewStrNo.
   IF NOT PRODUCT.ALPRODUCT THEN DO:
       ASSIGN MAIN-BUFFER.Rec_Type = "0"        /* Proposal */
              MAIN-BUFFER.Policy_Seq = (LI_Year * 100) + LI_PolSeq
              MAIN-BUFFER.Status_Code = (IF LL_RIAmendment THEN "5" ELSE "0")
              MAIN-BUFFER.Expiry     = LD_Expiry
              MAIN-BUFFER.EndInception = LD_Inception
              MAIN-BUFFER.Policy_Cost = LD_Cost 
              MAIN-BUFFER.NextRIPrem = LD_NextRICession.
   END.
   ASSIGN LC_Work = "Amendment Proposal# " + TRIM(STRING(MAIN-BUFFER.Proposal, ">>>>>>>9"))  + 
                      " Policy# " + TRIM(STRING(MAIN-BUFFER.Policy_No, ">>>>>>>9")) + 
                              "-" + STRING(MAIN-BUFFER.Policy_Seq, "9999") + 
                      " Serial# " + TRIM(STRING(MAIN-BUFFER.Pol_SerNo, ">>>>>>>9")) +
                      (IF LL_RIAmendment
                          THEN "- Technical Amendment for Next R/I Cession"
                          ELSE "")
                          .
   IF PRODUCT.Long_Term AND NOT PRODUCT.ALProduct AND
      MAIN-BUFFER.EndInception = MAIN-BUFFER.Next_Premium AND 
      (DAY(MAIN-BUFFER.EndInception) = DAY(MAIN-BUFFER.Expiry) AND 
       MONTH(MAIN-BUFFER.EndInception) = MONTH(MAIN-BUFFER.Expiry)) THEN DO:
      ASSIGN LD_Date = MAIN-BUFFER.Next_Premium
             LL_Renewal = yes.
      RUN lib\AddMth.p (INPUT-OUTPUT LD_Date, ENTRY(INDEX("YHQM",MAIN-BUFFER.Pay_Frq) + 1,"0,12,6,3,1")).
      ASSIGN LD_Date = MINIMUM(LD_Date, MAIN-BUFFER.Expiry).
             /*MAIN-BUFFER.Next_Premium = LD_Date.            */
     /* IF (DAY(MAIN-BUFFER.Next_Premium) = DAY(MAIN-BUFFER.Expiry) AND 
          MONTH(MAIN-BUFFER.Next_Premium) = MONTH(MAIN-BUFFER.Expiry)) THEN DO:
          ASSIGN MAIN-BUFFER.NbrAmend     = 0
                 MAIN-BUFFER.Policy_Seq   = (LI_Year + 1) * 100.
      END.*/
      IF (DAY(LD_Date) = DAY(MAIN-BUFFER.Expiry) AND 
          MONTH(LD_Date) = MONTH(MAIN-BUFFER.Expiry)) THEN DO:
          ASSIGN MAIN-BUFFER.NbrAmend     = 0
                 MAIN-BUFFER.Policy_Seq   = (LI_Year + 1) * 100.
      END.
   END.
   RUN SYSLOG IN DQ-LIB1 (LC_Work).
   IF LL_RIAmendment THEN DO:
      RUN DBSysLog IN DQ-LIB1 ("U/W", "NextRICess", 31, LC_Work).
   END.
   IF LC_BackDatedMsg <> "" THEN DO:
      RUN SysLog   IN DQ-LIB1 (LC_BackDatedMsg).
      RUN DBSysLog IN DQ-LIB1 ("U/W", "Amendment", 31, LC_BackDatedMsg).
   END.
   LL_Done = yes.
   MESSAGE "Amendment was Created,  Please Make" SKIP
           "Changes as Required and Proceed the" SKIP
           "Same way as for any NEW BUSINESS." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
 END.
 
 /*FIND FIRST B-POLCOM WHERE B-POLCOM.REC_TYPE = "2" AND 
                           B-POLCOM.PRODUCT = product.PRODUCT AND 
                           B-POLCOM.POLICY_NO = li_POLICYNO AND
                           B-POLCOM.POLICY_SEQ  > li_POLICYSEQ NO-ERROR.
 IF AVAILABLE B-POLCOM THEN DO:
    ASSIGN AMEND-REC = RECID(B-POLCOM).
 END.*/

 ASSIGN FRAME MAIN-FRAME:SENSITIVE = yes.
 APPLY "CLOSE" TO THIS-PROCEDURE.
 IF NOT LL_Done THEN DO:
    AMEND-REC = ?.
    MESSAGE "ATTENTION" GC_UserID SKIP(1)
            "Amendment was Not Created!" SKIP(1)
       VIEW-AS ALERT-BOX INFORMATION.
 END.
RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_export
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_export MAIN-WIN
ON CHOOSE OF Btn_export IN FRAME MAIN-FRAME /* Upload Kynetic History */
DO:
    DEF BUFFER B-POLCOM FOR POLCOM.
    MESSAGE " You are Uploading Policy History !" SKIP 
            "Do you want to Proceed ? " VIEW-AS ALERT-BOX BUTTON YES-NO UPDATE ll_work.
    IF NOT ll_work THEN UNDO, RETURN NO-APPLY.
    RUN uploadsna\programs\hst_imp.p(BUFFER polcom).
    IF RETURN-VALUE <> "" THEN DO: 
        MESSAGE RETURN-VALUE.
        RETURN RETURN-VALUE.
    END.
    /*MESSAGE product.product SKIP li_policyseq SKIP li_policyno . */
    /*
    FIND FIRST B-POLCOM WHERE B-POLCOM.REC_TYPE = "2" AND 
                        B-POLCOM.PRODUCT = PRODUCT.PRODUCT AND 
                        B-POLCOM.POLICY_NO =  li_policyno AND
                        B-POLCOM.POLICY_SEQ  <  li_policyseq NO-ERROR.
    IF AVAILABLE B-POLCOM THEN DO:
        ASSIGN AMEND-REC = RECID(B-POLCOM).
    END.
    */
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Cancel */
DO:          
  APPLY "CLOSE" TO THIS-PROCEDURE.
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


&Scoped-define SELF-NAME LD_Expiry
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Expiry MAIN-WIN
ON LEAVE OF LD_Expiry IN FRAME MAIN-FRAME /* Expiry date */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR  THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Inception
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Inception MAIN-WIN
ON LEAVE OF LD_Inception IN FRAME MAIN-FRAME /* Effective date */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   IF ERROR-STATUS:ERROR  THEN RETURN NO-APPLY.
   ASSIGN LC_error = "".
   IF GC_CoDir = "ADIR" AND POLCOM.Change_Date <> ? AND
      LD_Inception > POLCOM.Change_Date THEN DO:
      MESSAGE "ATTENTION" GC_UserID SKIP(1)
              "Amendment Inception Cannot be Greater than" SKIP
              "Policy Change Date:" STRING(POLCOM.Change_Date,"99/99/9999") SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   IF product.alproduct THEN DO:
       IF NOT product.ULProduct THEN DO:
          IF ld_inception < ld_prvprm OR ld_inception > ld_nextprm THEN DO:
              MESSAGE "ATTENTION" GC_UserID SKIP(1)
                      "Amendment Inception must be Between" SKIP
                        STRING(ld_prvprm,"99/99/9999") " And " STRING(ld_nextprm,"99/99/9999") SKIP (1)
                   VIEW-AS ALERT-BOX ERROR.
              ASSIGN ld_inception = ld_nextprm
                     ld_inception:SCREEN-VALUE = STRING(ld_nextprm).
              RETURN NO-APPLY.

          END.
       END.
       ELSE IF ld_inception <> ld_prvprm AND ld_inception <> ld_nextprm THEN DO:
            MESSAGE "ATTENTION" GC_UserID SKIP(1)
                    "Amendment Inception must be " SKIP
                        STRING(ld_prvprm,"99/99/9999") " OR " STRING(ld_nextprm,"99/99/9999") SKIP (1)
                   VIEW-AS ALERT-BOX ERROR.
            ASSIGN ld_inception = ld_nextprm
                   ld_inception:SCREEN-VALUE = STRING(ld_nextprm).
            RETURN NO-APPLY.
       END.
   END.
   IF LD_Inception >= Polcom.Expiry THEN DO:
       MESSAGE "ATTENTION" GC_UserID SKIP(1)
               "Amendment Inception (" STRING(LD_Inception,"99/99/9999") ") cannot be" SKIP(1)
           "Greater or eaqual to Expiry (" STRING(Polcom.Expiry,"99/99/9999") ")"
           VIEW-AS ALERT-BOX ERROR.
       RETURN NO-APPLY.

   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Proposal
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Proposal MAIN-WIN
ON LEAVE OF LI_Proposal IN FRAME MAIN-FRAME /* Proposal No */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      ASSIGN {&SELF-NAME} = LI_DefProposal.
      DISPLAY {&SELF-NAME}
         WITH FRAME MAIN-FRAME.
   END.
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


&Scoped-define BROWSE-NAME SUBFYL-BRW
&Scoped-define SELF-NAME SUBFYL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBFYL-BRW MAIN-WIN
ON ENTRY OF SUBFYL-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SUBFYL-BRW MAIN-WIN
ON VALUE-CHANGED OF SUBFYL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE SUBFYL THEN DO:
      RUN lib\GetFull.p ("_SUB-STATUS", SUBFYL.Sub_Status, "0", no, OUTPUT LC_Status).
      DISPLAY {&LIST-1}
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ASSIGN B_Reports:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
{insur\IfMFPReturn.i}
ASSIGN MAIN-WIN:TITLE   = "Creating Technical Amendment"
       LC_Product       = PRODUCT.Prod_Desc
       LI_PIN           = PERSONS.PIN
       LC_PINName       = {incl\FullName.i}
       LI_Insured       = POLCOM.InsPIN
       LC_InsuredName   = ""
       li_policyno      = polcom.policy_no
       LC_WORK          = STRING(POLCOM.Policy_Seq,"9999")
       LI_Year          = INTEGER(SUBSTR(LC_WORK,1,2))
       LI_Work          = INTEGER(SUBSTR(LC_WORK,3,2))
       LL_Proposal      = (POLCOM.Rec_Type = "0")
       LL_Amendment     = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
       LL_Renewal       = no
       P_Action         = "View"
       LL_Done          = no
       LC_Work          = ""
       LL_OpenCover     = no
       LC_SglPremMsg    = ""
       LI_POLICYSEQ     = POLCOM.Policy_Seq.

{INCL\SRC_OF_BUS.I POLCOM.PRODUCT}

IF PRODUCT.Category = "M" AND 
   PRODUCT.Open_Cover THEN DO:
   ASSIGN LL_Amendment  = no
          POLCOM.Policy_Seq:TOOLTIP = "Certificate No"
          LL_OpenCover  = yes.
   IF POLCOM.Policy_Seq = 0 THEN
      LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System) - " ELSE " - ").
   ELSE
      LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9")) + " - ".
END.
ASSIGN MAIN-WIN:TITLE = LC_Work + "Technical Amendment".

IF LI_Insured = LI_PIN THEN
   LC_InsuredName = LC_PINName.
ELSE DO:
   IF LI_Insured > 0 THEN
      RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
END.

RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_LocalCY  = ENTRY(2,LC_Work)
       LI_LCDec    = INTEGER(ENTRY(3,LC_Work)).
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
       LC_CurShort = ENTRY(2,LC_Work)
       LI_CurDec   = INTEGER(ENTRY(3,LC_Work)).

RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LD_Cost = ROUND(PRODSTR.LC_Cost_End / LD_PolCurRate, LI_CurDec).

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckClaims MAIN-WIN 
PROCEDURE CheckClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NClaims   AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = yes
          LI_NClaims = 0
          LC_LogMsg  = "".
   FOR EACH CLAIMS WHERE CLAIMS.Product   = POLCOM.Product
                     AND CLAIMS.Policy_No = POLCOM.Policy_No 
                     AND CLAIMS.VoidClaim = NO NO-LOCK:
       /* MESSAGE LD_Inception SKIP
               CLAIMS.DateOccured. */
       IF CLAIMS.DateOccured >= LD_Inception THEN DO:
          IF PRODUCT.Category = "H" THEN 
             LI_NClaims = LI_NClaims + 1.
          ELSE DO:
             LL_Work = no.
             MESSAGE "Claim no:" CLAIMS.Sub_Journal "/" CLAIMS.ClaimYear "/" CLAIMS.ClaimNo 
                     " Occured on:" STRING(CLAIMS.DateOccured,"99/99/9999") SKIP(1)
                     "Amendment Inception:" STRING(LD_Inception,"99/99/9999") "is Invalid!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             LEAVE.
          END.
       END.
   END.
   IF INDEX("HM",PRODUCT.Category) > 0 THEN DO:
      IF LI_NClaims = 0 THEN RETURN "".
      ELSE DO:
         LL_Work = no.
         MESSAGE "           W  A  R  N  I  N  G!" SKIP(1)
                 "Policy has at least One Claim that Occured" SKIP
                 "ON  or  AFTER the Amendment Effective date!" SKIP(1)
                 "       Would you like to Proceed?" SKIP(1)
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           TITLE "Please Confirm..." 
          UPDATE LL_Work.
         IF LL_Work THEN DO:
            LC_BackDatedMsg = "AMENDMENT/Policy " + POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_no,">>>>>>>9")) +
                        " Seq# "  + STRING(POLCOM.Policy_Seq, "9999") + 
                        " s/n:"   + TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>>9")) +
                        " Effective: " + STRING(LD_Inception,"99/99/9999") + 
                        " Prior/On to at least One Claim Occurence!".
         END.
      END.
   END.
   IF NOT LL_Work THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckSuspension MAIN-WIN 
PROCEDURE CheckSuspension :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_Program = GetProgram("insur\Suspended.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, LD_Inception, yes, OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateAmendmentNote MAIN-WIN 
PROCEDURE CreateAmendmentNote :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = MAIN-BUFFER.Pol_SerNo 
                  AND POLSPCL.RecType = "E"
                  AND POLSPCL.RecNo = 0
                  AND POLSPCL.UserDefined = yes EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLSPCL THEN DO:
      IF LOCKED POLSPCL THEN DO:
         MESSAGE "Amendment Description Record Locked by another user" SKIP(1)
                 VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      CREATE POLSPCL.
      ASSIGN POLSPCL.Pol_SerNo = MAIN-BUFFER.Pol_SerNo 
             POLSPCL.RecType = "E"
             POLSPCL.RecNo = 0
             POLSPCL.UserDefined = yes.
   END.
   ASSIGN POLSPCL.Details = "".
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
  DISPLAY LI_Proposal LD_Inception LD_Expiry LI_PIN LC_PINName LC_Product 
          LI_Insured LC_InsuredName LC_CurCode FILL-IN-8 LC_CurShort LC_LocalCY 
          LC_Status 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Src_of_Bus POLCOM.Policy_No 
          POLCOM.Policy_Seq POLCOM.Product POLCOM.Inception POLCOM.Expiry 
          POLCOM.Endors_No POLCOM.EndInception 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SUBFYL THEN 
    DISPLAY SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.FC_Charges SUBFYL.LC_Charges 
          SUBFYL.FC_Cost SUBFYL.LC_Cost SUBFYL.FC_Fixed SUBFYL.LC_Fixed 
          SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax SUBFYL.LC_Tax 
          SUBFYL.FC_Total SUBFYL.LC_Total 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE Bn_Create POLCOM.Rec_Type POLCOM.OldSystem POLCOM.Src_of_Bus B_Reports 
         B_Help LI_Proposal SUBFYL-BRW LD_Inception LD_Expiry B_Done 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MinALPInception MAIN-WIN 
PROCEDURE MinALPInception :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.
DEF VAR lculp AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF NOT PRODUCT.ALProduct THEN RETURN "".
   ASSIGN LD_MinInception = POLCOM.NEXT_Premium.
   IF LOOKUP("AMD-FRZD",PRODUCT.PRODUCTSCOPE) > 0 THEN DO:
      FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO
                        NO-LOCK NO-ERROR.
      IF AVAILABLE SMAALP THEN DO:
         RUN INSUR\PROD\ALPGETSTR.P (POLCOM.PRODUCT,POLCOM.STR_NO,"UnitLnkPlan","",output lculp).
         IF RETURN-VALUE <> "" THEN lculp = "no".
         ASSIGN ll_unitlnk = (lculp = "yes") /*(SMAALP.PRMFND <> "")*/
                LD_MinInception = polcom.Expiry.
         REPEAT WHILE LD_MinInception >= polcom.Next_Premium: 
                RUN lib\SubMth.p (INPUT-OUTPUT LD_MinInception, 12).
         END.
         ASSIGN ld_prvprm = ld_MinInception.
         RUN lib\AddMth.p (INPUT-OUTPUT LD_MinInception, 12).
         ASSIGN ld_nextprm = ld_MinInception.
         IF ll_unitlnk THEN ASSIGN ld_prvprm = ld_nextprm.
         IF PRODUCT.ALProduct AND NOT PRODUCT.ULProduct THEN DO: 
            ASSIGN  ld_prvprm =  POLCOM.EndInception.         
         END.
	 /*
         IF ll_unitlnk THEN DO:
             FIND FIRST SUBFYL WHERE SUBFYL.PRODUCT     = POLCOM.PRODUCT
                                 AND SUBFYL.POLICY_NO   = POLCOM.POLICY_NO
                                 AND SUBFYL.POL_SERNO   = POLCOM.POL_SERNO
                                 AND SUBFYL.Sub_Status  = "P"
                        NO-LOCK NO-ERROR.
             IF AVAIL SUBFYL THEN ASSIGN ld_prvprm = ld_nextprm.

         END.*/
	 
      END.
   END.
/*    DO i = 1 TO 2:                                                        */
/*        FOR-LOOP:                                                         */
/*        FOR EACH UNPAID WHERE UNPAID.Prm_Status = ENTRY(i,"U,W")          */
/*                          AND UNPAID.Product = POLCOM.Product             */
/*                          AND UNPAID.Policy_no = POLCOM.Policy_No NO-LOCK */
/*              BY UNPAID.DueDate:                                          */
/*              IF LD_MinInception > UNPAID.DueDate THEN DO:                */
/*                 LD_MinInception = UNPAID.DueDate.                        */
/*                 LEAVE FOR-LOOP.                                          */
/*              END.                                                        */
/*        END.                                                              */
/*    END.                                                                  */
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
   OPEN QUERY SUBFYL-BRW
        FOR EACH SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                          AND SUBFYL.Policy_No = POLCOM.Policy_No NO-LOCK.
   IF AVAILABLE SUBFYL THEN DO:
      GET FIRST SUBFYL-BRW.
      REPOSITION SUBFYL-BRW TO RECID RECID(SUBFYL) NO-ERROR.
   END.
   APPLY "ENTRY" TO SUBFYL-BRW.
   APPLY "VALUE-CHANGED" TO SUBFYL-BRW.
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
   ASSIGN B_Reports:SENSITIVE = CAN-FIND(FIRST REPORTS WHERE REPORTS.Rep_Table = "POLAMEND")
          LI_DefProposal  = 90000000 + 
                            INTEGER(SUBSTR(STRING(POLCOM.Policy_No,"99999999"),1,7))
          LD_MinInception = POLCOM.Inception.
   RUN MinALPInception.
   ASSIGN LD_MaxInception = POLCOM.Next_Premium - 
                            (IF POLCOM.Next_Premium = POLCOM.Expiry AND
                                NOT PRODUCT.WholePeriod THEN 1 ELSE 0)
          LD_MinExpiry    = POLCOM.Expiry
          LD_MaxExpiry    = POLCOM.Expiry
          LI_Proposal     = (IF PRODUCT.Open_Cover THEN POLCOM.Pol_SerNo ELSE LI_DefProposal)
          LD_Inception    = LD_MinInception
          LD_Expiry       = POLCOM.Expiry
          LI_Proposal:SENSITIVE  = NOT PRODUCT.Open_Cover
          LD_Inception:SENSITIVE = yes or (PRODUCT.Category <> "M")
          LD_Expiry:SENSITIVE    = (PRODUCT.Category <> "M") AND NOT PRODUCT.Long_Term.
   IF PRODUCT.WholePeriod OR GL_Develop THEN DO:
      IF PRODUCT.Category = "M" THEN DO:
         LD_MaxInception = TODAY.
      END.
      ELSE DO:
         RUN lib\DateMDif.p(POLCOM.Inception, POLCOM.Expiry, OUTPUT LI_Work).
         RUN lib\AddMth.p (INPUT-OUTPUT LD_MaxExpiry, LI_Work).
      END.
   END.
   IF PRODUCT.Long_Term AND 
      NOT PRODUCT.ALProduct THEN DO:
       LD_MinInception = (IF POLCOM.EndInception = ?
                              THEN POLCOM.Inception
                              ELSE POLCOM.EndInception).
   END.
   IF NOT PRODUCT.WholePeriod AND
      POLCOM.Pay_Frq = "S" AND
      ((GC_CoDir <> "ADIR") OR (GC_Codir = "ADIR" AND PRODUCT.Category <> "L")) THEN
      ASSIGN LD_MaxInception = POLCOM.NextRIPrem - (1 * 0)
             LC_SglPremMsg = "The Next R/I Premium Cession is due on " + STRING(POLCOM.NextRIPrem,"99/99/9999") + "." + chr(10) +
                             "- If you are Creating a Standard Technical Amendment with an Effective Date that is beyond the Above Date," + 
                             " then an INTERNAL STANDALONE R/I Cession Amendment must be Executed First." + chr(10) +
                             "- If otherwise, you are creating a STANDARD Technical Amendment which Effective Date Coincides with the Above Date, then BOTH May be done at the Same time, " +
                             "in which case Answer NO when the System Asks you the Question." + chr(10) + 
                             "- Note that an INTERNAL STANDALONE R/I Cession Amendment is done by Creating a Technical Amendment with an Effective Date " +
                             "EQUAL to the NEXT R/I Cession Date, and ASSERTING the EVENT when the System Asks the Question.".
   DISPLAY LI_Proposal
           LD_Inception
           LD_Expiry
           POLCOM.NextRIPrem WHEN POLCOM.Pay_Frq = "S".
   
   IF LC_SglPremMsg <> "" THEN DO:
      DISPLAY LC_SglPremMsg.
      ENABLE  LC_SglPremMsg.
   END.
   
   IF PRODUCT.ALProduct THEN DO:
      ASSIGN LD_Inception:SENSITIVE = YES
             LD_MaxInception = ld_nextprm /*LD_Inception*/
             LD_MinInception = ld_prvprm  /*LD_Inception*/ .
      IF GL_DEVELOP OR LL_3UWMember THEN ASSIGN Btn_export:VISIBLE = YES
                                                Btn_export:SENSITIVE = YES.
   END.

   APPLY "ENTRY" TO SUBFYL-BRW.
   APPLY "VALUE-CHANGED" TO SUBFYL-BRW.
   APPLY "ENTRY" TO LI_Proposal.

END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

