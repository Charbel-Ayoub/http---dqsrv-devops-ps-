&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolCAgt.w
 Description: Agent, Introducer, Collector date of POLCOM
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLCAGT
&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE CAPS-LIST        POLCOM.Agt_Code, POLCOM.IntrodAgt, POLCOM.Col_Code
&SCOPED-DEFINE RETURN-LIST      LC_ColAdr, LC_Address
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes
&SCOPED-DEFINE GovernmentAgency 888
&SCOPED-DEFINE DIRECT-BUSINESS  (POLCOM.Src_of_Bus = "0")

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR LL_CanEdit    AS LOG  NO-UNDO.
 DEF SHARED VAR LL_1UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_2UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_3UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LI_UWLevel    AS INT  NO-UNDO.
 DEF SHARED VAR lMainFleet AS LOG NO-UNDO.
 DEF SHARED VAR lFleetMbr AS LOG NO-UNDO.
 DEF SHARED VAR cFleetMain AS CHAR NO-UNDO.
 DEF SHARED VAR cFleetStr AS CHAR NO-UNDO.
 DEF SHARED VAR iFleetStrNo AS INT NO-UNDO.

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
 DEF VAR lMainFleet AS LOG NO-UNDO.
 DEF VAR lFleetMbr AS LOG NO-UNDO.
 DEF VAR cFleetMain AS CHAR NO-UNDO.
 DEF VAR cFleetStr AS CHAR NO-UNDO.
 DEF VAR iFleetStrNo AS INT NO-UNDO.
 
 DEF VAR ENTITY-RECID AS RECID NO-UNDO.
 DEF VAR P_Action     AS CHAR  INIT "View" NO-UNDO.
 FIND LAST POLCOM  NO-ERROR.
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

DEF VAR LI_AgtPIN     AS INT  NO-UNDO.
DEF VAR LC_Pyramid    AS CHAR NO-UNDO.
DEF VAR LD_Com1Rate   AS DEC  NO-UNDO.
DEF VAR LD_Com2Rate   AS DEC  NO-UNDO.
DEF VAR LD_Com3Rate   AS DEC  NO-UNDO.
DEF VAR LI_Com2Period AS INT  NO-UNDO.
DEF VAR LI_Com3Period AS INT  NO-UNDO.
DEF VAR LL_Proposal   AS LOG  NO-UNDO.
DEF VAR LC_OldAgent   AS CHAR NO-UNDO.
DEF VAR LC_OldIntrod  AS CHAR NO-UNDO.

DEF VAR cSavedComType AS CHAR NO-UNDO.
DEF VAR LC_ComType    AS CHAR NO-UNDO.
DEF VAR LL_CanSetComType AS LOG NO-UNDO.
DEF VAR LL_SpcCom     AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.OldSystem 
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS LL_Amendment B_Done LL_Renewal LC_Address ~
LC_ColAdr RECT-68 RECT-69 RECT-70 RECT-71 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.Agt_Code POLCOM.OldSystem POLCOM.Agt_Area POLCOM.Spc_Com ~
POLCOM.Com1_Rate POLCOM.Agt_Type POLCOM.Com_Type POLCOM.Com2_Rate ~
POLCOM.Com2_Period POLCOM.Com3_Rate POLCOM.Com3_Period POLCOM.IntrodAgt ~
POLCOM.IntrodCom[1] POLCOM.IntrodCom[2] POLCOM.Adr_Seq POLCOM.Col_Code ~
POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal ~
POLCOM.Inception POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception 
&Scoped-define DISPLAYED-TABLES POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS LL_Amendment LC_AgtCode LL_Renewal ~
LC_AgentLevel LC_IntrodAgt LC_Address LC_ColAdr LC_ColCode LI_PIN ~
LC_PINName LC_Product LI_Insured LC_InsuredName LC_CurCode cComHdr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.Rec_Type POLCOM.Src_of_Bus LC_AgtCode ~
POLCOM.Agt_Area POLCOM.Spc_Com POLCOM.Com1_Rate POLCOM.Agt_Type ~
POLCOM.Com2_Rate POLCOM.Com2_Period POLCOM.Com3_Rate POLCOM.Com3_Period ~
LC_IntrodAgt POLCOM.IntrodCom[1] POLCOM.IntrodCom[2] LC_Address LC_ColAdr ~
LC_ColCode LI_PIN LC_PINName POLCOM.Policy_No POLCOM.Policy_Seq ~
POLCOM.Product LC_Product POLCOM.Proposal LI_Insured LC_InsuredName ~
POLCOM.Inception LC_CurCode POLCOM.Expiry 
&Scoped-define List-2 POLCOM.Agt_Code POLCOM.IntrodAgt POLCOM.Adr_Seq ~
POLCOM.Col_Code 
&Scoped-define List-3 POLCOM.Spc_Com POLCOM.Com1_Rate POLCOM.Com2_Rate ~
POLCOM.Com2_Period POLCOM.Com3_Rate POLCOM.Com3_Period POLCOM.IntrodCom[1] ~
POLCOM.IntrodCom[2] 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Exit Process":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Address AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 50 BY 4.38 TOOLTIP "Policy Legal Address"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ColAdr AS CHARACTER INITIAL ? 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 50.2 BY 4.38 TOOLTIP "Policy Collection Address"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE cComHdr AS CHARACTER FORMAT " X(256)":U INITIAL "   %" 
      VIEW-AS TEXT 
     SIZE 8 BY .71
     BGCOLOR 0 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_AgtCode AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.4 BY 1.05 TOOLTIP "Agent / Broker Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ColCode AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68.8 BY 1.05 TOOLTIP "Collector Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 32.2 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_InsuredName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 54.4 BY .62 TOOLTIP "Insured Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_IntrodAgt AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.4 BY 1.05 TOOLTIP "Introducer Name"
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

DEFINE VARIABLE LC_AgentLevel AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Unit Head", "1":U,
"Consultant", "2":U,
"Salesman", "3":U,
"Trainee", "4":U
     SIZE 15.2 BY 3.62 TOOLTIP "Agent Level at Business Acceptance"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.4 BY 3.43.

DEFINE RECTANGLE RECT-63
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122 BY 5.95.

DEFINE RECTANGLE RECT-64
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122 BY 6.29.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.4 BY 1.95.

DEFINE RECTANGLE RECT-69
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 3.95.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.4 BY 2.1.

DEFINE RECTANGLE RECT-71
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 3.43.

DEFINE VARIABLE LL_Amendment AS LOGICAL INITIAL no 
     LABEL "Amendement" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.8 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Member (MAR/99999999)" 
     VIEW-AS TOGGLE-BOX
     SIZE 57.4 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Renewal AS LOGICAL INITIAL no 
     LABEL "Renewal" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .62
     FGCOLOR 4 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Rec_Type AT ROW 1.38 COL 81.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U,
"Deleted", "3":U
          SIZE 12.6 BY 2.71 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     LL_FleetPolicy AT ROW 4.05 COL 12
     POLCOM.Src_of_Bus AT ROW 4.95 COL 81.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13 BY 1.91 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     LL_Amendment AT ROW 6.67 COL 97.4 HELP
          "Amendement?"
     B_Done AT ROW 6.76 COL 117.2 HELP
          "Close Form"
     POLCOM.Agt_Code AT ROW 7.14 COL 6.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Agent"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_AgtCode AT ROW 7.14 COL 18.2 NO-LABEL
     POLCOM.OldSystem AT ROW 7.57 COL 81.4
          VIEW-AS TOGGLE-BOX
          SIZE 14.6 BY .62
          FGCOLOR 3 FONT 4
     LL_Renewal AT ROW 7.57 COL 97.4 HELP
          "Renewal?"
     LC_AgentLevel AT ROW 8.52 COL 87.8 NO-LABEL
     POLCOM.Agt_Area AT ROW 8.52 COL 115 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6 BY 1.05 TOOLTIP "Agent Region"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Spc_Com AT ROW 8.67 COL 29.2
          VIEW-AS TOGGLE-BOX
          SIZE 30.6 BY .91
          FGCOLOR 1 FONT 23
     POLCOM.Com1_Rate AT ROW 9.38 COL 58.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "1st year Com"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Agt_Type AT ROW 9.62 COL 115 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6 BY 1.05 TOOLTIP "Agent Type"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Com_Type AT ROW 9.71 COL 3.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Net Premium", "",
"Net+Charges", "1":U,
"Net+Charges+Cost", "2":U,
"Gross Premium", "3":U
          SIZE 21.6 BY 2.95
          FGCOLOR 1 FONT 4 NO-TAB-STOP 
     POLCOM.Com2_Rate AT ROW 10.48 COL 58.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Com %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Com2_Period AT ROW 10.62 COL 79.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "for"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Com3_Rate AT ROW 11.57 COL 58.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Com %"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Com3_Period AT ROW 11.71 COL 79.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "for"
          VIEW-AS FILL-IN NATIVE 
          SIZE 6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.IntrodAgt AT ROW 13 COL 13.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Introducer"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_IntrodAgt AT ROW 13 COL 25.8 NO-LABEL
     POLCOM.IntrodCom[1] AT ROW 13 COL 100 COLON-ALIGNED AUTO-RETURN 
          LABEL "% of Com"
          VIEW-AS FILL-IN NATIVE 
          SIZE 8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.61 BY 20.38
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     POLCOM.IntrodCom[2] AT ROW 13 COL 111.2 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     POLCOM.Adr_Seq AT ROW 15.43 COL 13.6 COLON-ALIGNED AUTO-RETURN 
          LABEL "Address"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Address AT ROW 15.43 COL 21.8 HELP
          "Policy Legal Address" NO-LABEL
     LC_ColAdr AT ROW 15.43 COL 72.6 HELP
          "Collection Address" NO-LABEL
     POLCOM.Col_Code AT ROW 19.95 COL 13.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Collector"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_ColCode AT ROW 19.95 COL 29.8 NO-LABEL
     LI_PIN AT ROW 1.14 COL 5.4 COLON-ALIGNED
     LC_PINName AT ROW 1.14 COL 21 NO-LABEL
     POLCOM.Policy_No AT ROW 1.14 COL 102.6 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.14 COL 115.8 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 1.86 COL 10 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 1.86 COL 21 NO-LABEL
     POLCOM.Proposal AT ROW 1.86 COL 107.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LI_Insured AT ROW 2.57 COL 10 COLON-ALIGNED HELP
          "Insured PIN" AUTO-RETURN 
     LC_InsuredName AT ROW 2.57 COL 25.6 NO-LABEL
     POLCOM.Inception AT ROW 2.57 COL 107.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Inception date"
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 3.29 COL 10 COLON-ALIGNED
     POLCOM.Expiry AT ROW 3.29 COL 107.8 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Policy Expiry date"
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Endors_No AT ROW 5.05 COL 107 COLON-ALIGNED
          LABEL "No" FORMAT " >>>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Latest Endorsement no."
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.EndInception AT ROW 5.76 COL 107 COLON-ALIGNED
          LABEL "Inception"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Latest Endorsement Inception"
          BGCOLOR 7 FGCOLOR 14 
     cComHdr AT ROW 8.71 COL 58.6 COLON-ALIGNED NO-LABEL
     RECT-63 AT ROW 8.33 COL 1.8
     RECT-145 AT ROW 9.52 COL 3.2
     RECT-64 AT ROW 14.91 COL 1.8
     RECT-68 AT ROW 6.48 COL 96.4
     RECT-69 AT ROW 4.48 COL 80.2
     RECT-70 AT ROW 4.48 COL 96.4
     RECT-71 AT ROW 1.14 COL 80.2
     " Source" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 4.19 COL 81.2
          FONT 4
     " Commission Basis" VIEW-AS TEXT
          SIZE 18 BY .76 AT ROW 8.76 COL 3.2
          BGCOLOR 0 FGCOLOR 15 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.61 BY 20.38
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     " Endorsement" VIEW-AS TEXT
          SIZE 14 BY .62 AT ROW 4.19 COL 97.6
          FONT 4
     "Years" VIEW-AS TEXT
          SIZE 6.8 BY .71 AT ROW 9.86 COL 80.4
     "1st year" VIEW-AS TEXT
          SIZE 8.6 BY .71 AT ROW 12.19 COL 102
     "Sub. yrs" VIEW-AS TEXT
          SIZE 9.8 BY .71 AT ROW 12.19 COL 113.2
     " L e g a l    A d d r e s s" VIEW-AS TEXT
          SIZE 24.2 BY .71 AT ROW 14.57 COL 22.4
          FONT 4
     " C o l l e c t i o n   A d d r e s s" VIEW-AS TEXT
          SIZE 29.8 BY .71 AT ROW 14.57 COL 73
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 123.61 BY 20.38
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
         TITLE              = "Agent, Introducer, Collector"
         COLUMN             = 48.8
         ROW                = 8.05
         HEIGHT             = 20.43
         WIDTH              = 123.8
         MAX-HEIGHT         = 20.43
         MAX-WIDTH          = 123.8
         VIRTUAL-HEIGHT     = 20.43
         VIRTUAL-WIDTH      = 123.8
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
/* SETTINGS FOR FILL-IN POLCOM.Adr_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       POLCOM.Adr_Seq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Agt_Area IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Agt_Code IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       POLCOM.Agt_Code:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Agt_Type IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN cComHdr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Col_Code IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       POLCOM.Col_Code:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Com1_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN POLCOM.Com2_Period IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN POLCOM.Com2_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN POLCOM.Com3_Period IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN POLCOM.Com3_Rate IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-LABEL                                              */
/* SETTINGS FOR RADIO-SET POLCOM.Com_Type IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.EndInception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN POLCOM.IntrodAgt IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       POLCOM.IntrodAgt:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.IntrodCom[1] IN FRAME MAIN-FRAME
   NO-ENABLE 1 3 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN POLCOM.IntrodCom[2] IN FRAME MAIN-FRAME
   NO-ENABLE 1 3                                                        */
/* SETTINGS FOR EDITOR LC_Address IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Address:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RADIO-SET LC_AgentLevel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_AgtCode IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR EDITOR LC_ColAdr IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_ColAdr:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_ColCode IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_InsuredName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_IntrodAgt IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LI_Insured IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LI_Insured:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-63 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-64 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET POLCOM.Rec_Type IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX POLCOM.Spc_Com IN FRAME MAIN-FRAME
   NO-ENABLE 1 3                                                        */
/* SETTINGS FOR RADIO-SET POLCOM.Src_of_Bus IN FRAME MAIN-FRAME
   1                                                                    */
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

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME POLCOM.Adr_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Adr_Seq MAIN-WIN
ON HELP OF POLCOM.Adr_Seq IN FRAME MAIN-FRAME /* Address */
DO:
   {incl\FldHelp.i "help\adr_no.w(LI_PIN,True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Adr_Seq MAIN-WIN
ON LEAVE OF POLCOM.Adr_Seq IN FRAME MAIN-FRAME /* Address */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\IFHelpGo.i}
   IF {&SELF-NAME} = 0 THEN DO:
      LC_Address = CRLF + CRLF + " NOT RELATED TO AN ADDRESS! ".
   END.
   ELSE DO:
      FIND ADDRESS WHERE ADDRESS.PIN     = LI_PIN
                     AND ADDRESS.Adr_Seq = {&SELF-NAME} NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ADDRESS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      RUN Fill_Address.
   END.
   LC_Address:SCREEN-VALUE = LC_Address.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Agt_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Agt_Code MAIN-WIN
ON HELP OF POLCOM.Agt_Code IN FRAME MAIN-FRAME /* Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AgtCode
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\Agents.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Agt_Code MAIN-WIN
ON LEAVE OF POLCOM.Agt_Code IN FRAME MAIN-FRAME /* Agent */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_AgtCode
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME}.
  
  IF {&SELF-NAME} = ""  THEN DO:
    ASSIGN {&DESC-FIELD}:SCREEN-VALUE = "*** Error ***"
            POLCOM.Spc_Com = NO
            POLCOM.Spc_Com:SCREEN-VALUE = "NO".
     APPLY "VALUE-CHANGED" TO POLCOM.Spc_Com.
     ASSIGN POLCOM.Spc_Com:SENSITIVE = NO
            POLCOM.IntrodAgt:SENSITIVE = NO.
     RETURN.
  END.
  
  FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
  IF AVAILABLE AGENTS THEN DO:
     RUN lib\GetPName.p (AGENTS.PIN, no, OUTPUT {&DESC-FIELD}).
     ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
     IF AVAILABLE AGENTS THEN DO:
        IF AGENTS.Agt_Status THEN DO:
           IF NOT LL_Amendment OR 
              (LC_OldAgent <> "" AND
               LC_OldAgent <> POLCOM.Agt_Code) THEN DO:
              MESSAGE "Agent is Stopped!" SKIP
                      "Cannot Accept Business for Agent"
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
           END.
        END.
        /*IF POLCOM.Policy_Seq = 0 OR NOT PRODUCT.Long_Term THEN*/
           ASSIGN POLCOM.Agt_Area = AGENTS.Agt_Area 
                  POLCOM.Agt_Type = AGENTS.Agt_Type.
        ASSIGN LI_AgtPIN       = AGENTS.PIN.
        IF POLCOM.Who_Pays = "A" THEN POLCOM.Acc_PIN = LI_AgtPIN.
        RUN SetCommission.
        ASSIGN cSavedComType = POLCOM.Com_Type.

        IF POLCOM.Agt_Type = "M" THEN DO:
           FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = {&SELF-NAME}
                               AND AGTPYR.Pyr_ID   = LC_Pyramid
                               AND AGTPYR.Is_Active NO-LOCK NO-ERROR.
           IF NOT AVAILABLE AGTPYR THEN DO:
              MESSAGE "Agent Pyramid Record was Not Found!" SKIP(1)
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
           END.
              
           /*IF POLCOM.Policy_Seq = 0 OR NOT PRODUCT.Long_Term THEN DO:*/
              ASSIGN POLCOM.Level       = AGTPYR.Level
                     LC_AgentLevel      = POLCOM.Level.              
              IF NOT POLCOM.Spc_Com THEN DO:
                 ASSIGN POLCOM.Com1_Rate   = LD_Com1Rate
                        POLCOM.Com2_Rate   = LD_Com2Rate
                        POLCOM.Com2_Period = LI_Com2Period
                        POLCOM.Com3_Rate   = LD_Com3Rate
                        POLCOM.Com3_Period = LI_Com3Period
                        POLCOM.Com_Type    = LC_ComType.
              END.
           /*END.
           ELSE
              ASSIGN LC_AgentLevel      = POLCOM.Level.*/
        END.
        ELSE DO:
           POLCOM.Level = "1".
           FIND PYRCATEG WHERE PYRCATEG.Pyr_ID = LC_Pyramid
                           AND PYRCATEG.Agt_Type = POLCOM.Agt_Type NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PYRCATEG THEN DO:
              MESSAGE "Agent type: " + POLCOM.Agt_Type SKIP
                      "For Pyramid" + LC_Pyramid + " was Not Found!" SKIP(1)
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
           END.
           
           IF NOT POLCOM.Spc_Com THEN DO:
              IF LL_SpcCom THEN
                 ASSIGN POLCOM.Com1_Rate   = ROUND(LD_Com1Rate,2)
                        POLCOM.Com2_Rate   = ROUND(LD_Com2Rate,2)
                        POLCOM.Com2_Period = LI_Com2Period
                        POLCOM.Com3_Rate   = ROUND(LD_Com3Rate,2)
                        POLCOM.Com3_Period = LI_Com3Period
                        POLCOM.Com_Type    = LC_ComType.
              ELSE
                  ASSIGN POLCOM.Com1_Rate   = ROUND(LD_Com1Rate * PYRCATEG.Com_Pct / 100,2)
                         POLCOM.Com2_Rate   = ROUND(LD_Com2Rate * PYRCATEG.Com_Pct / 100,2)
                         POLCOM.Com2_Period = LI_Com2Period
                         POLCOM.Com3_Rate   = ROUND(LD_Com3Rate * PYRCATEG.Com_Pct / 100,2)
                         POLCOM.Com3_Period = LI_Com3Period
                         POLCOM.Com_Type    = LC_ComType.
           END.
        END.

        DISPLAY POLCOM.Agt_Area  LC_AgentLevel  POLCOM.Agt_Type
                POLCOM.Com1_Rate POLCOM.Com2_Rate POLCOM.Com2_Period
                POLCOM.Com3_Rate POLCOM.Com3_Period 
           WITH FRAME MAIN-FRAME.
     END.
     ASSIGN POLCOM.Spc_Com:SENSITIVE = ((NOT PRODUCT.Mass_Product AND
                                         POLCOM.Agt_Code:SENSITIVE) OR
                                        LL_CanEdit) OR POLCOM.OldSystem.


     RUN lib\CheckBList.p (Agents.Pin, "A", OUTPUT LL_Work).
     IF LL_Work THEN DO:
        MESSAGE "Agent : " Agents.Agt_Code +  "-" LC_AgtCode:SCREEN-VALUE SKIP(1)
                "               IS BLACKLISTED" SKIP(1)
        VIEW-AS ALERT-BOX WARNING.
     END.
  END.
  ELSE DO:
     APPLY "HELP" TO {&SELF-NAME}.
     RETURN NO-APPLY.
  END.

  

  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit Process */
DO:
  IF P_ACTION <> "VIEW" THEN DO:
     ASSIGN {&LIST-2} 
            {&LIST-3}.
     RUN FIXALPCOM.
  END.
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Col_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Col_Code MAIN-WIN
ON HELP OF POLCOM.Col_Code IN FRAME MAIN-FRAME /* Collector */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_ColCode
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help/col_code.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Col_Code MAIN-WIN
ON LEAVE OF POLCOM.Col_Code IN FRAME MAIN-FRAME /* Collector */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_ColCode
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME}.
  {incl\IfHelpGo.i}
  IF {&SELF-NAME} = "" THEN DO:
     ASSIGN {&DESC-FIELD}:SCREEN-VALUE = "** Collection Done by Agent **".
     RETURN.
  END.
  RUN lib\GetColct.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  IF RETURN-VALUE = "" THEN DO:
     {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  END.
  ELSE DO:
     APPLY "HELP" TO {&SELF-NAME}.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Com_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Com_Type MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Com_Type IN FRAME MAIN-FRAME /* Commission Type */
DO:
   IF LOOKUP(GC_CoDir, "MDGSA,MDGBH") > 0 THEN DO:
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = "3".
   END.
   ASSIGN {&SELF-NAME}.
   RUN SetComFields.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.IntrodAgt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.IntrodAgt MAIN-WIN
ON HELP OF POLCOM.IntrodAgt IN FRAME MAIN-FRAME /* Introducer */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_IntrodAgt
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help\Agents.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.IntrodAgt MAIN-WIN
ON LEAVE OF POLCOM.IntrodAgt IN FRAME MAIN-FRAME /* Introducer */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_IntrodAgt
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME}.
  {incl\IfHelpGo.i}
  IF {&SELF-NAME} = POLCOM.Agt_Code THEN DO:
     MESSAGE "Introducer, if any, must be different from Agent/Broker!".
     RETURN NO-APPLY.
  END.
  IF {&SELF-NAME} = "" THEN DO:
     ASSIGN {&DESC-FIELD} = ""
            POLCOM.IntrodCom[1] = 0
            POLCOM.IntrodCom[2] = 0
            POLCOM.IntrodCom[1]:SENSITIVE = no
            POLCOM.IntrodCom[2]:SENSITIVE = no.
     DISPLAY {&DESC-FIELD}
             POLCOM.IntrodCom[1] POLCOM.IntrodCom[2]
        WITH FRAME {&FRAME-NAME}.
  END.
  ELSE DO:
     FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.IntrodAgt NO-LOCK NO-ERROR.
     IF AVAILABLE AGENTS THEN DO:
        RUN lib\GetPName.p (AGENTS.PIN, no, OUTPUT {&DESC-FIELD}).
        ASSIGN {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}
               POLCOM.IntrodCom[1]:SENSITIVE = yes
               POLCOM.IntrodCom[2]:SENSITIVE = yes.
        IF AGENTS.Agt_Status THEN DO:
           IF NOT LL_Amendment OR
              (LC_OldIntrod <> "" AND
               LC_OldIntrod <> POLCOM.IntrodAgt) THEN DO:
              MESSAGE "Agent is Stopped!" SKIP
                      "Cannot Accept Business for Agent"
                 VIEW-AS ALERT-BOX ERROR.
              RETURN NO-APPLY.
           END.
        END.
        
     END.
     ELSE DO:
        APPLY "HELP" TO {&SELF-NAME}.
        RETURN NO-APPLY.
     END.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.IntrodCom[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.IntrodCom[1] MAIN-WIN
ON LEAVE OF POLCOM.IntrodCom[1] IN FRAME MAIN-FRAME /* % of Com */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.IntrodCom[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.IntrodCom[2] MAIN-WIN
ON LEAVE OF POLCOM.IntrodCom[2] IN FRAME MAIN-FRAME /* % of Com[2] */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_AgentLevel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_AgentLevel MAIN-WIN
ON VALUE-CHANGED OF LC_AgentLevel IN FRAME MAIN-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Amendment
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Amendment MAIN-WIN
ON VALUE-CHANGED OF LL_Amendment IN FRAME MAIN-FRAME /* Amendement */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FleetPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FleetPolicy MAIN-WIN
ON VALUE-CHANGED OF LL_FleetPolicy IN FRAME MAIN-FRAME /* Fleet Member (MAR/99999999) */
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


&Scoped-define SELF-NAME POLCOM.Spc_Com
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Spc_Com MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Spc_Com IN FRAME MAIN-FRAME /* Special Commission */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO:
      ASSIGN POLCOM.Com1_Rate:SENSITIVE   = yes
             POLCOM.Com2_Period:SENSITIVE = {&DIRECT-BUSINESS}
             POLCOM.Com2_Rate:SENSITIVE   = POLCOM.Com2_Period:SENSITIVE
             POLCOM.Com3_Period:SENSITIVE = POLCOM.Com2_Period:SENSITIVE
             POLCOM.Com3_Rate:SENSITIVE   = POLCOM.Com2_Period:SENSITIVE
             POLCOM.Com_Type:SENSITIVE = {&DIRECT-BUSINESS} AND NOT LL_Amendment AND LL_CanSetComType
             POLCOM.Com_Type = cSavedComType
             POLCOM.Com_Type:SCREEN-VALUE = cSavedComType.
       RUN SetComFields.
   END.
   ELSE DO:
       RUN SetCommission.
      ASSIGN POLCOM.Com1_Rate:SENSITIVE   = no
             POLCOM.Com2_Period:SENSITIVE = no
             POLCOM.Com2_Rate:SENSITIVE   = no
             POLCOM.Com3_Period:SENSITIVE = no
             POLCOM.Com3_Rate:SENSITIVE   = NO
              POLCOM.Com_Type:SENSITIVE = NO
              POLCOM.Com_Type = LC_ComType
              POLCOM.Com_Type:SCREEN-VALUE = LC_ComType.
       RUN SetComFields.
       IF Polcom.Agt_Code = "" THEN RETURN.
      IF POLCOM.Agt_Type = "M" THEN DO:
         FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = POLCOM.Agt_Code
                             AND AGTPYR.Pyr_ID   = LC_Pyramid  NO-LOCK NO-ERROR.
         ASSIGN POLCOM.Level = AGTPYR.Level
                POLCOM.Com1_Rate   = LD_Com1Rate
                POLCOM.Com2_Rate   = LD_Com2Rate
                POLCOM.Com2_Period = LI_Com2Period
                POLCOM.Com3_Rate   = LD_Com3Rate
                POLCOM.Com3_Period = LI_Com3Period.
      END.
      ELSE DO:
         POLCOM.Level = "1".
         FIND PYRCATEG WHERE PYRCATEG.Pyr_ID = LC_Pyramid
                         AND PYRCATEG.Agt_Type = POLCOM.Agt_Type NO-LOCK NO-ERROR.
         ASSIGN POLCOM.Com1_Rate   = ROUND(LD_Com1Rate * PYRCATEG.Com_Pct / 100,2)
                POLCOM.Com2_Rate   = ROUND(LD_Com2Rate * PYRCATEG.Com_Pct / 100,2)
                POLCOM.Com2_Period = LI_Com2Period
                POLCOM.Com3_Rate   = ROUND(LD_Com3Rate * PYRCATEG.Com_Pct / 100,2)
                POLCOM.Com3_Period = LI_Com3Period.
      END.

      DISPLAY POLCOM.Com1_Rate
              POLCOM.Com2_Period
              POLCOM.Com2_Rate
              POLCOM.Com3_Period
              POLCOM.Com3_Rate
         WITH FRAME {&FRAME-NAME}.
   END.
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
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

{incl\TM-MainX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckFlatCommission MAIN-WIN 
PROCEDURE CheckFlatCommission :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_CYDate AS DATE NO-UNDO.
DEF VAR LD_CYRate AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF POLCOM.Com_Type = "9" THEN DO:
        IF POLCOM.Cur_Code <> PRODUCT.Cur_Code THEN DO:
            ASSIGN LD_CYDate   = (IF LL_Proposal THEN TODAY 
                                     ELSE (IF POLCOM.Issued <> ? 
                                              THEN POLCOM.Issued
                                              ELSE POLCOM.Status_Date)).
            RUN lib/GetCYRat.p (LD_CYDate, POLCOM.Cur_Code, OUTPUT LD_CYRate).
            ASSIGN LD_Com1Rate = ROUND((LD_Com1Rate / LD_CYRate), 0)
                   LD_Com2Rate = ROUND((LD_Com2Rate / LD_CYRate), 0)
                   LD_Com3Rate = ROUND((LD_Com3Rate / LD_CYRate), 0).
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
  DISPLAY LL_Amendment LC_AgtCode LL_Renewal LC_AgentLevel LC_IntrodAgt 
          LC_Address LC_ColAdr LC_ColCode LI_PIN LC_PINName LC_Product 
          LI_Insured LC_InsuredName LC_CurCode cComHdr 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.Agt_Code POLCOM.OldSystem 
          POLCOM.Agt_Area POLCOM.Spc_Com POLCOM.Com1_Rate POLCOM.Agt_Type 
          POLCOM.Com_Type POLCOM.Com2_Rate POLCOM.Com2_Period POLCOM.Com3_Rate 
          POLCOM.Com3_Period POLCOM.IntrodAgt POLCOM.IntrodCom[1] 
          POLCOM.IntrodCom[2] POLCOM.Adr_Seq POLCOM.Col_Code POLCOM.Policy_No 
          POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal POLCOM.Inception 
          POLCOM.Expiry POLCOM.Endors_No POLCOM.EndInception 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type POLCOM.Src_of_Bus LL_Amendment B_Done POLCOM.OldSystem 
         LL_Renewal LC_Address LC_ColAdr RECT-68 RECT-69 RECT-70 RECT-71 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_Address MAIN-WIN 
PROCEDURE Fill_Address :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
   DEF VAR CRLF AS CHAR NO-UNDO.
   CRLF = chr(13) + chr(10).
   IF AVAILABLE ADDRESS THEN
      Assign lc_Address = (IF ADDRESS.CoName <> "" 
                              THEN ADDRESS.CoName + CRLF ELSE "") +
                          ADDRESS.Adr_Line1 + CRLF + 
                          ADDRESS.Adr_Line2 + CRLF + 
                          ADDRESS.Adr_Line3 + CRLF + 
                          "Postal Code: " + ADDRESS.Adr_Key + CRLF + 
                          (IF ADDRESS.Adr_POBOX <> ""
                              THEN "POBox: " + ADDRESS.Adr_Pobox + CRLF 
                              ELSE "") + 
                          (IF ADDRESS.Adr_Telex <> ""
                              THEN "Telex: " + ADDRESS.Adr_Telex + CRLF 
                              ELSE "") + 
                          "Phones: " + ADDRESS.Adr_Phone[1] +
                                 " " + ADDRESS.Adr_Phone[2] +
                                 " " + ADDRESS.Adr_Phone[3] + CRLF + 
                          "Faxes: " + ADDRESS.Adr_Fax[1] +
                                " " + ADDRESS.Adr_Fax[2] + 
                                " " + ADDRESS.Adr_Fax[3].
   ELSE
      IF INTEGER(POLCOM.Adr_Seq) = 0
         THEN Assign lc_Address = CRLF + CRLF + " NOT RELATED TO AN ADDRESS! ".
         ELSE Assign lc_Address = CRLF + CRLF + " ERROR - ADDRESS NOT FOUND ON FILE! ".
  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FIXALPCOM MAIN-WIN 
PROCEDURE FIXALPCOM :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LI_ComEntry AS INT NO-UNDO.
DEF VAR LJ          AS INT NO-UNDO.
DEF VAR LD_WORK     AS DEC NO-UNDO.
DEF VAR LC_ComRates AS CHAR NO-UNDO.

IF NOT PRODUCT.ALPRODUCT THEN RETURN "1".

FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
IF NOT AVAILABLE SMAALP THEN RETURN "2".

ASSIGN LI_ComEntry = SMAALP.ComEntry
       LC_ComRates = SMAALP.ComRates
       lj = LI_ComEntry.
IF SMAALP.POL_YEAR = 1 THEN do: 
   run insur\computeAcr.p(LI_ComEntry,100,100,LC_ComRates,2, output ld_work).
   If Return-value <> "" then RETURN "3".
   ASSIGN POLCOM.Com1_Rate = ld_work
          lj               = LI_ComEntry + 1.
END.
IF SMAALP.POL_YEAR <= 2 THEN do: 
   run insur\computeAcr.p(Lj,100,100,LC_ComRates,2, output ld_work).
   If Return-value <> "" then RETURN "4".
   ASSIGN POLCOM.Com2_Period   = 1
          POLCOM.Com2_Rate     = ld_work
          lj                   = lj + 1.
END.
run insur\computeAcr.p(Lj,100,100,LC_ComRates,2, output ld_work).
If Return-value <> "" then RETURN "5".
ASSIGN POLCOM.Com3_Period   = 99
       POLCOM.Com3_Rate     = ld_work.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetComFields MAIN-WIN 
PROCEDURE SetComFields :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF POLCOM.Com_Type = "9" THEN DO:
       ASSIGN cComHdr:WIDTH = 14.80
           cComHdr:SCREEN-VALUE = "Com. Amount"
           POLCOM.Com1_Rate:WIDTH = 21.40
           POLCOM.Com2_Rate:WIDTH = 21.40
           POLCOM.Com3_Rate:WIDTH = 21.40
           POLCOM.Com1_Rate:FORMAT = ">>>,>>>,>>>,>>9.99"
           POLCOM.Com2_Rate:FORMAT = ">>>,>>>,>>>,>>9.99"
           POLCOM.Com3_Rate:FORMAT = ">>>,>>>,>>>,>>9.99".
   END.
   ELSE DO:
       ASSIGN cComHdr:WIDTH = 9
           cComHdr:SCREEN-VALUE = "Com. %"
           POLCOM.Com1_Rate:WIDTH = 9.00
           POLCOM.Com2_Rate:WIDTH = 9.00
           POLCOM.Com3_Rate:WIDTH = 9.000
           POLCOM.Com1_Rate:FORMAT = ">>9.99"
           POLCOM.Com2_Rate:FORMAT = ">>9.99"
           POLCOM.Com3_Rate:FORMAT = ">>9.99".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCommission MAIN-WIN 
PROCEDURE SetCommission :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LL_SpcCom = FALSE.
     
    IF POLCOM.Spc_Com THEN DO:
       ASSIGN LC_ComType = POLCOM.Com_Type.
       RETURN "".
    END.
    ASSIGN LI_Com2Period  = PRODSTR.Com2_Period
           LI_Com3Period  = PRODSTR.Com3_Period.
    IF POLCOM.Agt_Code = "" THEN DO:
       ASSIGN LC_ComType = PRODSTR.Com_Type.
       IF LC_ComType = "" THEN DO:
          ASSIGN LD_Com1Rate    = PRODSTR.Com1_Rate 
                 LD_Com2Rate    = PRODSTR.Com2_Rate 
                 LD_Com3Rate    = PRODSTR.Com3_Rate.
       END.
       ELSE DO:
          ASSIGN LD_Com1Rate    = PRODSTR.FCom1_Rate 
                 LD_Com2Rate    = PRODSTR.FCom2_Rate 
                 LD_Com3Rate    = PRODSTR.fCom3_Rate.
          RUN CheckFlatCommission.
       END.
    END.
    ELSE DO:
        RUN insur\GetComType.p (BUFFER POLCOM, BUFFER PRODUCT, BUFFER PRODSTR,
                                OUTPUT LL_SpcCom,
                                OUTPUT LC_ComType, 
                                OUTPUT LD_Com1Rate,
                                OUTPUT LD_Com2Rate,
                                OUTPUT LD_Com3Rate).
        IF RETURN-VALUE <> "" THEN DO:
           MESSAGE "Getting Commission Data RETURNED ERROR [" RETURN-VALUE "]" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
           RETURN "ERROR".
        END.
        RUN CheckFlatCommission.
    END.
    IF P_Action <> "View" THEN DO:
       ASSIGN POLCOM.Com_Type = LC_ComType.
    END.
    DISPLAY POLCOM.Com_Type  WITH FRAME MAIN-FRAME.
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
   IF P_Action = "View" THEN DO: 
       RUN SetComFields.
       RETURN.
   END.
   IF NOT {&DIRECT-BUSINESS} THEN DO:      /* Accepted Business */
      ASSIGN POLCOM.Agt_Code:SENSITIVE     = no
             POLCOM.Com_Type = ""
             POLCOM.Com_Type:SENSITIVE     = no
             POLCOM.Spc_Com:SENSITIVE      = no
             POLCOM.IntrodAgt:SENSITIVE    = no
             POLCOM.IntrodCom[1]:SENSITIVE = no
             POLCOM.IntrodCom[2]:SENSITIVE = no
             POLCOM.Col_Code:SENSITIVE     = no
             POLCOM.Com1_Rate:SENSITIVE    = yes
             POLCOM.Com2_Period:SENSITIVE  = no
             POLCOM.Com2_Rate:SENSITIVE    = no
             POLCOM.Com3_Period:SENSITIVE  = no
             POLCOM.Com3_Rate:SENSITIVE    = no
             POLCOM.Adr_Seq:SENSITIVE      = no.
      RUN SetComFields.
   END.
   ELSE DO:
      ASSIGN POLCOM.Agt_Code:SENSITIVE  = POLCOM.OldSystem OR 
                                          (NOT LL_Amendment OR LL_CanEdit)
             POLCOM.IntrodAgt:SENSITIVE = POLCOM.Agt_Code:SENSITIVE
             POLCOM.Spc_Com:SENSITIVE   = POLCOM.Agt_Code:SENSITIVE.
      IF POLCOM.IntrodAgt = "" OR
         NOT POLCOM.IntrodAgt:SENSITIVE THEN
         ASSIGN POLCOM.IntrodCom[1]:SENSITIVE = no
                POLCOM.IntrodCom[2]:SENSITIVE = no.
      ELSE 
         ASSIGN POLCOM.IntrodCom[1]:SENSITIVE = yes
                POLCOM.IntrodCom[2]:SENSITIVE = yes.
      ASSIGN POLCOM.Spc_Com:SENSITIVE = (NOT PRODUCT.Mass_Product AND
                                         POLCOM.Agt_Code:SENSITIVE) OR
                                        LL_CanEdit OR POLCOM.OldSystem
             POLCOM.Com_Type:SENSITIVE = POLCOM.Spc_Com:SENSITIVE AND {&DIRECT-BUSINESS} AND NOT LL_Amendment AND
                                         POLCOM.Spc_Com AND LL_CanSetComType.
   END.
   IF lFleetMbr THEN DO:
      ASSIGN LL_FleetPolicy:LABEL = "Fleet Member (" + cFleetMain + ")"
             LL_FleetPolicy = yes.
      DISPLAY LL_FleetPolicy.
      ENABLE LL_FleetPolicy.
      FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                      AND FLEETDET.Product  = POLCOM.Product
                      AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETDET THEN DO:
         MESSAGE "Could Not Find Fleet Policy Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = INTEGER(cFleetStr)
                      AND FLEETPOL.FleetSeq = FLEETDET.FleetSeq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN DO:
         MESSAGE "Could Not Find Main Fleet Policy Record:" cFleetStr "/" STRING(FLEETDET.FleetSeq,"9999") SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF FLEETPOL.SameAgent THEN DO:
         DISABLE POLCOM.Agt_Code.
         IF FLEETPOL.SameCommission THEN 
            DISABLE POLCOM.Spc_Com POLCOM.Com1_Rate POLCOM.Com2_Period POLCOM.Com2_Rate 
                    POLCOM.Com3_Period POLCOM.Com3_Rate.
      END.
      IF FLEETPOL.SameIntroducer THEN DO:
         DISABLE POLCOM.IntrodAgt.
         IF FLEETPOL.SameIntCom THEN
            DISABLE POLCOM.IntrodCom[1] POLCOM.IntrodCom[2].
      END.
      IF FLEETPOL.SameCollector THEN 
         DISABLE POLCOM.Col_Code.
   END.
   ELSE DO:
      IF lMainFleet THEN DO:
         ASSIGN LL_FleetPolicy:LABEL = "Main Fleet Policy"
                LL_FleetPolicy = yes.
         DISPLAY LL_FleetPolicy.
         ENABLE LL_FleetPolicy.
      END.
   END.
   IF {&DIRECT-BUSINESS} THEN DO:      /* Direct Business Only */
      RUN SetCommission.
   END.
   IF P_Action <> "View" THEN DO: 
      APPLY "ENTRY" TO POLCOM.Agt_Code.
   END.
   RUN SetComFields.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-WIN 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    FIND ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN
                   AND ADDRESS.Adr_Seq = PERSONS.Col_Adr NO-LOCK NO-ERROR.
    RUN Fill_Address.
    
    ASSIGN LC_OldAgent    = POLCOM.Agt_Code
           LC_OldIntrod   = POLCOM.IntrodAgt
           LC_Pyramid     = PRODSTR.Pyr_ID
           LC_Product     = PRODUCT.Prod_Desc
           LC_AgentLevel  = POLCOM.Level
           LC_ColAdr      = LC_Address
           LI_PIN         = PERSONS.PIN
           LC_PINName     = {incl\FullName.i}
           LI_Insured     = POLCOM.InsPIN
           cSavedComType  = POLCOM.Com_Type
           LC_InsuredName = ""
           LC_AgtCode     = ""
           LC_IntrodAgt   = "".
    
    FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN
                   AND ADDRESS.Adr_Seq = POLCOM.Adr_Seq NO-LOCK NO-ERROR.
    RUN Fill_Address.
    
    IF LI_Insured = LI_PIN THEN
       LC_InsuredName = LC_PINName.
    ELSE DO:
       IF LI_Insured > 0 THEN 
          RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
    END.
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_CurCode).
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    ASSIGN LC_CurCode = ENTRY(1,LC_CurCode).
    
    IF POLCOM.Agt_Code <> "" THEN
       RUN lib\GetAName.p (POLCOM.Agt_Code,  no, OUTPUT LC_AgtCode).
    
    IF POLCOM.IntrodAgt <> "" THEN
       RUN lib\GetAName.p (POLCOM.IntrodAgt, no, OUTPUT LC_IntrodAgt).
    
    IF POLCOM.Col_Code <> "" THEN DO:
       RUN lib\GetColct.p (POLCOM.Col_Code,  no, OUTPUT LC_ColCode).
    END.
    ELSE DO:
       ASSIGN LC_ColCode = "** Collection Done by Agent **".
    END.
    
    ASSIGN LI_Work       = (POLCOM.Policy_Seq MODULO 100)
           LL_Renewal    = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
           LL_Proposal   = (POLCOM.Rec_Type = "0")
           LL_Amendment  = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
           LC_Work       = (IF LL_Proposal 
                               THEN (IF LL_Amendment 
                                        THEN "Policy Amendment" 
                                        ELSE (IF LL_Renewal 
                                                 THEN "Policy Renewal"
                                                 ELSE "New Business Proposal"))
                               ELSE (IF POLCOM.Rec_Type = "1"
                                        THEN "Most Recent Policy"
                                        ELSE "Policy History")).
    
    IF PRODUCT.Category = "M" AND 
       PRODUCT.Open_Cover THEN DO:
       ASSIGN LL_Amendment  = no
              LL_Renewal    = no
              POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
       IF POLCOM.Policy_Seq = 0 THEN
          LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "").
       ELSE
          LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9")).
    END.
    IF P_Action <> "View" THEN DO:
       RUN lib\CanDoIt.p ("POLCOM", "SET-COM-TYPE", OUTPUT LL_CanSetComType).
    END.
    ASSIGN MAIN-WIN:TITLE = LC_Work + " - Agent, Introducer and Collector".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

