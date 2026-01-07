&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
         File: insur\re\requery.w
  Description: R/I Engine
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* TEMPLATE VARIABLES:                                                */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\sysvar.i "NEW" "GLOBAL"}.
&ELSE
    {\dqprog\incl\sysvar.i}
&ENDIF

{\dqprog\incl\Process.i}        /* Variables used to Disbale/Enable Menu Item */

DEF VAR CRLF                AS CHAR                  NO-UNDO.
DEF VAR LC_ACTION           AS CHAR                  NO-UNDO.
DEF VAR LC_MOVE             AS CHAR                  NO-UNDO.
DEF VAR LL_VIEWED           AS LOG                   NO-UNDO.
DEF VAR LL_LOOP             AS LOG                   NO-UNDO.
DEF VAR MAIN-REC            AS RECID                 NO-UNDO.
DEF VAR ADDED-REC           AS RECID                 NO-UNDO.
DEF VAR LC_FOCUS            AS CHAR INIT "M"         NO-UNDO.
DEF VAR LL_CHOICE           AS LOG                   NO-UNDO.
DEF VAR LC_ORD_MAIN         AS CHAR INIT "1"         NO-UNDO.
DEF VAR LC_ORDLST_MAIN      AS CHAR                  NO-UNDO.
DEF VAR LI_ORD_MAIN         AS INT                   NO-UNDO.
DEF VAR LR_WORK             AS RECID                 NO-UNDO.
DEF VAR LD_WORK             AS DECIMAL               NO-UNDO.
DEF VAR LC_WORK             AS CHAR                  NO-UNDO.
DEF VAR WH_WORK             AS WIDGET-HANDLE         NO-UNDO.
DEF VAR WH_FIELD-WIDGET     AS WIDGET-HANDLE         NO-UNDO.
DEF VAR H_WORK              AS HANDLE                NO-UNDO.
DEF VAR LL_WORK             AS LOG                   NO-UNDO.
DEF VAR LI_WORK             AS INT                   NO-UNDO.
DEF VAR LC_LOGMSG           AS CHAR                  NO-UNDO.
DEF VAR LL_HELP             AS LOG INIT False        NO-UNDO.
DEF VAR LL_MODIFIED         AS LOG                   NO-UNDO.
DEF VAR LL_TRANSWARN        AS LOG INIT False        NO-UNDO.

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF

DEF VAR LC_Called_Modules   AS CHAR                  NO-UNDO.
DEF VAR LH_WORK             AS WIDGET-HANDLE         NO-UNDO.
DEF VAR LL_ValidPIN         AS LOG                   NO-UNDO.
DEF VAR LL_InsurCo          AS LOG                   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES INSURCO

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME INSURCO.Cede INSURCO.Accept ~
INSURCO.Morality INSURCO.Technicality 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME INSURCO.Cede ~
INSURCO.Accept INSURCO.Morality INSURCO.Technicality 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME INSURCO
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME INSURCO

&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-FRAME
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH INSURCO SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME INSURCO
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME INSURCO


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS INSURCO.Cede INSURCO.Accept INSURCO.Morality ~
INSURCO.Technicality 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES INSURCO
&Scoped-define FIRST-ENABLED-TABLE INSURCO
&Scoped-Define ENABLED-OBJECTS RECT-4 B_Help B_Done Bn_RIClass LC_Class ~
LI_RIPIN Bn_Addresses Bn_Account Bn_Securities Bn_FacuStrategy ~
Bn_Facultative 
&Scoped-Define DISPLAYED-FIELDS INSURCO.Cede INSURCO.Accept ~
INSURCO.Morality INSURCO.Technicality 
&Scoped-Define DISPLAYED-OBJECTS LD_Today LI_User LC_UserName LC_Class ~
LC_ClassDesc LI_RIPIN LC_RIName LC_Morality LC_Tech 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 INSURCO.Cede INSURCO.Accept LC_Morality ~
INSURCO.Morality LC_Tech INSURCO.Technicality 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Account 
     LABEL "&Accounts":L 
     SIZE 15.4 BY 1.14 TOOLTIP "Insurance / Reinsurance Co. Accounts"
     FONT 4.

DEFINE BUTTON Bn_Addresses 
     LABEL "A&ddresses":L 
     SIZE 14.8 BY 1.14 TOOLTIP "Insurance / Reinsurance Co. Addresses"
     FONT 4.

DEFINE BUTTON Bn_Facultative 
     LABEL "Facultative &Cessions":L 
     SIZE 23.2 BY 1.14 TOOLTIP "Facultative Cessions Management"
     FONT 4.

DEFINE BUTTON Bn_FacuStrategy 
     LABEL "&Facultative Strategies":L 
     SIZE 24.6 BY 1.14 TOOLTIP "Facultative Strategies Management"
     FONT 4.

DEFINE BUTTON Bn_RIClass 
     LABEL "&R/I Cessions":L 
     SIZE 17.4 BY 1.14 TOOLTIP "R/I Cessions by Class of Business"
     FONT 4.

DEFINE BUTTON Bn_Securities 
     LABEL "&Securities":L 
     SIZE 15.4 BY 1.14 TOOLTIP "Reinsurer Securities"
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U NO-FOCUS
     LABEL "Exit":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Done"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U NO-FOCUS
     LABEL "Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Help"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Class AS CHARACTER FORMAT "X(3)":U 
     LABEL "Class of &Business" 
     VIEW-AS FILL-IN 
     SIZE 10 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ClassDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Morality AS CHARACTER FORMAT "X(256)":U INITIAL "Morality:" 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_RIName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 76.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Tech AS CHARACTER FORMAT "X(256)":U INITIAL "Technicality:" 
     VIEW-AS FILL-IN 
     SIZE 15.2 BY 1.05 NO-UNDO.

DEFINE VARIABLE LC_UserName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 52.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_RIPIN AS INTEGER FORMAT ">>>>>>9":U INITIAL 0 
     LABEL "&Insurance Co." 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_User AS INTEGER FORMAT ">>>>>9":U INITIAL 0 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 10 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.4 BY 1.81.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.2 BY 2.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 113.2 BY 10.24.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      INSURCO SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Help AT ROW 1.52 COL 104 HELP
          "Get Help about running Process"
     B_Done AT ROW 1.52 COL 110 HELP
          "Exit Process"
     LD_Today AT ROW 1.67 COL 11.2 COLON-ALIGNED
     LI_User AT ROW 1.67 COL 32.4 COLON-ALIGNED
     LC_UserName AT ROW 1.67 COL 43 COLON-ALIGNED NO-LABEL
     Bn_RIClass AT ROW 3.67 COL 97.8 HELP
          "Launch R/I Cessions by Class of Business"
     LC_Class AT ROW 3.76 COL 23.4 COLON-ALIGNED HELP
          "Enter Class of Business" DEBLANK  AUTO-RETURN 
     LC_ClassDesc AT ROW 3.76 COL 34.2 COLON-ALIGNED NO-LABEL
     LI_RIPIN AT ROW 5.95 COL 23.4 COLON-ALIGNED HELP
          "Enter Insurance / Reinsurance Co. PIN" DEBLANK  AUTO-RETURN 
     LC_RIName AT ROW 5.95 COL 37.2 COLON-ALIGNED NO-LABEL
     INSURCO.Cede AT ROW 7.24 COL 25.4
          VIEW-AS TOGGLE-BOX
          SIZE 11 BY .95
          FGCOLOR 4 FONT 4
     INSURCO.Accept AT ROW 8.43 COL 25.4
          VIEW-AS TOGGLE-BOX
          SIZE 23.8 BY .95
          FGCOLOR 4 FONT 4
     LC_Morality AT ROW 9.57 COL 11.8 COLON-ALIGNED NO-LABEL
     INSURCO.Morality AT ROW 9.57 COL 25.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Excellent", "0":U,
"Good", "1":U,
"Fair", "3":U,
"Bad", "4":U
          SIZE 15.2 BY 3.71
          FGCOLOR 4 FONT 4
     LC_Tech AT ROW 9.57 COL 48.2 COLON-ALIGNED NO-LABEL
     INSURCO.Technicality AT ROW 9.57 COL 66.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Excellent", "0":U,
"Good", "1":U,
"Fair", "3":U,
"Bad", "4":U
          SIZE 15.2 BY 3.71
          FGCOLOR 4 FONT 4
     Bn_Addresses AT ROW 14.38 COL 4.6 HELP
          "Insurance / Reinsurance Co. Addresses"
     Bn_Account AT ROW 14.38 COL 20.4 HELP
          "Insurance / Reinsurance Co. Accounts"
     Bn_Securities AT ROW 14.38 COL 36.2 HELP
          "Reinsurer Securities"
     Bn_FacuStrategy AT ROW 14.38 COL 52.2 HELP
          "Facultative Strategies Management"
     Bn_Facultative AT ROW 14.38 COL 77.4 HELP
          "Facultative Cessions Management"
     RECT-4 AT ROW 1.29 COL 3.6
     RECT-5 AT ROW 3.29 COL 3.6
     RECT-6 AT ROW 5.52 COL 3.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 117.8 BY 21.33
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
         TITLE              = "Reinsurance Engine"
         COLUMN             = 19
         ROW                = 3.52
         HEIGHT             = 21.33
         WIDTH              = 117.8
         MAX-HEIGHT         = 21.33
         MAX-WIDTH          = 117.8
         VIRTUAL-HEIGHT     = 21.33
         VIRTUAL-WIDTH      = 117.8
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
/* SETTINGS FOR TOGGLE-BOX INSURCO.Accept IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "RE-ENGINE".

/* SETTINGS FOR TOGGLE-BOX INSURCO.Cede IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_ClassDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Morality IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_RIName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Tech IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_UserName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_User IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET INSURCO.Morality IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET INSURCO.Technicality IN FRAME MAIN-FRAME
   1                                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "ims.INSURCO"
     _Query            is OPENED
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON END-ERROR OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INSURCO.Accept
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.Accept MAIN-WIN
ON VALUE-CHANGED OF INSURCO.Accept IN FRAME MAIN-FRAME /* Accept Business */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Account
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Account MAIN-WIN
ON CHOOSE OF Bn_Account IN FRAME MAIN-FRAME /* Accounts */
DO:
   DEF VAR PERSONS-RECID AS RECID NO-UNDO.
   IF NOT LL_ValidPIN THEN RETURN.
   FIND PERSONS WHERE PERSONS.PIN = LI_RIPIN NO-LOCK NO-ERROR.
   IF AVAILABLE PERSONS THEN DO:
      ASSIGN PERSONS-RECID = RECID(PERSONS).
             FRAME MAIN-FRAME:VISIBLE = no.
      RUN acc\gl\Accounts.w (PERSONS-RECID, MAIN-WIN).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
      APPLY "ENTRY" TO LI_RIPIN.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Addresses
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Addresses MAIN-WIN
ON CHOOSE OF Bn_Addresses IN FRAME MAIN-FRAME /* Addresses */
DO:
   DEF VAR PERSONS-RECID AS RECID NO-UNDO.
   IF NOT LL_ValidPIN THEN RETURN.
   FIND PERSONS WHERE PERSONS.PIN = LI_RIPIN NO-LOCK NO-ERROR.
   IF AVAILABLE PERSONS THEN DO:
      ASSIGN PERSONS-RECID = RECID(PERSONS).
             FRAME MAIN-FRAME:VISIBLE = no.
      RUN root\Address.w (PERSONS-RECID, MAIN-WIN, yes).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
      APPLY "ENTRY" TO LI_RIPIN.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Facultative
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Facultative MAIN-WIN
ON CHOOSE OF Bn_Facultative IN FRAME MAIN-FRAME /* Facultative Cessions */
DO:
   IF NOT LL_InsurCo THEN RETURN.
   RUN insur\Facess.w (LI_RIPIN, MAIN-WIN).
   APPLY "ENTRY" TO LI_RIPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FacuStrategy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FacuStrategy MAIN-WIN
ON CHOOSE OF Bn_FacuStrategy IN FRAME MAIN-FRAME /* Facultative Strategies */
DO:
   IF NOT LL_InsurCo THEN RETURN.
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN insur\re\Facult-I.w (LI_RIPIN, MAIN-WIN).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO LI_RIPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_RIClass
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RIClass MAIN-WIN
ON CHOOSE OF Bn_RIClass IN FRAME MAIN-FRAME /* R/I Cessions */
DO:
   RUN insur\RICess.w (LC_Class, 0, MAIN-WIN).
   APPLY "ENTRY" TO LC_Class.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Securities
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Securities MAIN-WIN
ON CHOOSE OF Bn_Securities IN FRAME MAIN-FRAME /* Securities */
DO:
   IF NOT LL_InsurCo THEN RETURN.
   RUN insur\re\InsSecur.w (LI_RIPIN, MAIN-WIN).
   APPLY "ENTRY" TO LI_RIPIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Exit */
DO:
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


&Scoped-define SELF-NAME INSURCO.Cede
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.Cede MAIN-WIN
ON VALUE-CHANGED OF INSURCO.Cede IN FRAME MAIN-FRAME /* Cede */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Class
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Class MAIN-WIN
ON HELP OF LC_Class IN FRAME MAIN-FRAME /* Class of Business */
DO:
   &SCOPED-DEFINE DESC-FIELD    LC_ClassDesc
   {incl\FldHelp.i "help\Clofbus.w (no, INPUT-OUTPUT LC_RETURN)"}
   &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Class MAIN-WIN
ON LEAVE OF LC_Class IN FRAME MAIN-FRAME /* Class of Business */
DO:
   ASSIGN LC_Class = CAPS(LC_Class:SCREEN-VALUE)
          LC_Class:SCREEN-VALUE = LC_Class.
   IF LC_Class = "" THEN 
      ASSIGN LC_ClassDesc = "- Define Class in Process...".
   ELSE DO:
      FIND CLOFBUS WHERE CLOFBUS.Class_Code = LC_Class NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CLOFBUS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_ClassDesc = CLOFBUS.Class_Desc.
   END.
   DISPLAY LC_ClassDesc
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_RIPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RIPIN MAIN-WIN
ON ENTRY OF LI_RIPIN IN FRAME MAIN-FRAME /* Insurance Co. */
DO:
   HIDE {&LIST-1} IN FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_RIPIN MAIN-WIN
ON HELP OF LI_RIPIN IN FRAME MAIN-FRAME /* Insurance Co. */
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
ON LEAVE OF LI_RIPIN IN FRAME MAIN-FRAME /* Insurance Co. */
DO:
   ASSIGN LH_Work     = LAST-EVENT:WIDGET-ENTER
          LL_InsurCo  = no
          LL_ValidPIN = no.
   IF LH_Work:Name = "B_Done" THEN RETURN.
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN 
      ASSIGN LC_RIName = ""
             LL_ValidPIN = no.
   ELSE DO:
      FIND PERSONS WHERE PERSONS.PIN = LI_RIPIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         ASSIGN LL_ValidPIN = no
                LL_InsurCo  = no.
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_RIName   = {incl\FullName.i}
             LL_ValidPIN = yes.
      DISPLAY LC_RIName
         WITH FRAME MAIN-FRAME.

      IF PERSONS.Gender <> "I" THEN DO:
         ASSIGN LL_ValidPIN = no
                LL_InsurCo  = no.
         MESSAGE "Entity is Not an Insurance / Reinsurer!" SKIP
                 "Press F1 to get Help"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.

      FIND INSURCO WHERE INSURCO.PIN = LI_RIPIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE INSURCO THEN DO:
         ASSIGN LL_InsurCo  = no.
         HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LL_InsurCo = yes.
         DISPLAY {&LIST-1}
            WITH FRAME MAIN-FRAME.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INSURCO.Morality
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.Morality MAIN-WIN
ON VALUE-CHANGED OF INSURCO.Morality IN FRAME MAIN-FRAME /* Morality */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME INSURCO.Technicality
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL INSURCO.Technicality MAIN-WIN
ON VALUE-CHANGED OF INSURCO.Technicality IN FRAME MAIN-FRAME /* Technicality */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

ASSIGN MAIN-WIN:STATUS-AREA-FONT = 4
       LI_User     = GI_UserNo
       LC_UserName = GC_UserID
       LD_Today    = TODAY.
       
                            
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */

ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}
       LC_WORK = (IF GC_STACK = "" THEN string(0)
                  ELSE (substr(ENTRY(2,ENTRY(NUM-ENTRIES(GC_STACK), GC_STACK),":"),4))
                 )
       THIS-PROCEDURE:PRIVATE-DATA   = "{&MODULE}" + 
                                       ":TP-" + string(THIS-PROCEDURE) +
                                       ":CW-" + string(CURRENT-WINDOW) +
                                       ":PP-" + LC_WORK
       LL_VIEWED                     = FALSE.
   
/* The CLOSE event can be used from inside or outside the procedure to
   terminate it.                                                        */

ON CLOSE OF THIS-PROCEDURE
DO:
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
   Assign LI_WORK = LOOKUP(THIS-PROCEDURE:PRIVATE-DATA, GC_STACK).
   IF LI_WORK > 0 THEN 
      ASSIGN ENTRY(LI_WORK, GC_STACK) = "*"
             GC_STACK = REPLACE(GC_STACK, ",*,", ",")
             GC_STACK = REPLACE(GC_STACK, ",*", "")
             GC_STACK = REPLACE(GC_STACK, "*,", "")
             GC_STACK = REPLACE(GC_STACK, "*", "").
  &ENDIF

   IF LL_VIEWED THEN DO:
      RUN disable_UI.
   END.
   ELSE IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                                     ELSE RETURN.
END.

/* These events will close the window and terminate the procedure.
   NOTE: a) Yhis will override any user-defined triggers previously
            defined on the window.
         b) The IF FRAME... statement was added to prevent WINDOW-CLOSE 
            if any CHILD FRAME is ACTIVE                                */

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN
     APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  IF FRAME MAIN-FRAME:VISIBLE   = yes AND
     FRAME MAIN-FRAME:SENSITIVE = yes THEN DO:
     RETURN NO-APPLY.
  END.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.
   NOTE: handle ERROR and END-KEY so cleanup code will always fire.     */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   Assign GC_STACK   = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") +
                       THIS-PROCEDURE:PRIVATE-DATA.
   RUN enable_UI.
   HIDE {&LIST-1} IN FRAME MAIN-FRAME.
   ASSIGN LL_VIEWED = TRUE
          LL_Work   = LI_RIPIN:MOVE-AFTER-TAB(LC_Class:Handle)
          LL_Work   = Bn_Addresses:MOVE-AFTER-TAB(LI_RIPIN:Handle).
          
   APPLY "ENTRY" TO LC_Class.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY LD_Today LI_User LC_UserName LC_Class LC_ClassDesc LI_RIPIN LC_RIName 
          LC_Morality LC_Tech 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE INSURCO THEN 
    DISPLAY INSURCO.Cede INSURCO.Accept INSURCO.Morality INSURCO.Technicality 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE RECT-4 B_Help B_Done Bn_RIClass LC_Class LI_RIPIN INSURCO.Cede 
         INSURCO.Accept INSURCO.Morality INSURCO.Technicality Bn_Addresses 
         Bn_Account Bn_Securities Bn_FacuStrategy Bn_Facultative 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


