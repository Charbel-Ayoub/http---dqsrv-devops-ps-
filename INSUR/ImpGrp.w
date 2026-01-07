&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
/*------------------------------------------------------------------------
  File: 
  Description: DataInterchange Between Asia/MedGulf.
  Input Parameters:
      <none>
  Output Parameters:
      <none>
  Author: Elie Bitar

  Created: 01/06/2002
------------------------------------------------------------------------*/
/*{incl\Dialog.i}*/
{incl\VoidWin.i}
{incl\SYSVAR.i}

/* ***************************  Definitions  ************************** */
/*As list must be defined In Groups.Notes contains 3 Items with comma separated:
  - entry 1 = AutoNew --> Allow to this Group to be loaded Automatically.
  - entry 2 = AutoRen --> Allow to the Renewal of this Group to be loaded Automatically.
  - entry 1 = AutoPin --> Allow to Created Automatic Pin for this Group.
*/
&SCOPED-DEFINE MEDIX-PIN     10052
DEF STREAM R-STREAM.
/*****Working Fields for TEMPTABLES********/
DEF VAR LD_STARTDATE  AS DATE NO-UNDO.
DEF VAR T_OLDENTRYDATE  AS DATE NO-UNDO.

DEF VAR LC_OUTPUT     AS CHAR NO-UNDO.
DEF VAR ifilename     AS CHAR NO-UNDO.
DEF VAR ifixName      AS CHAR NO-UNDO.
DEF VAR cIndex       AS CHAR NO-UNDO.
DEF VAR cMsg         AS CHAR NO-UNDO.
DEF VAR LC_DEL       AS CHAR NO-UNDO.
DEF VAR LD_INC       AS DATE NO-UNDO.
DEF VAR LC_SI        AS CHAR NO-UNDO.
DEF VAR LC_FAMILY    AS CHAR NO-UNDO.
DEF VAR ctr          AS INT  NO-UNDO.
DEF VAR IMON         AS INT  NO-UNDO.
DEF VAR IYEAR        AS INT  NO-UNDO.
DEF VAR LI_DEPNO     AS INT  NO-UNDO.
DEF VAR LI_ERR       AS INT  NO-UNDO.
DEF VAR LC_Rel       AS CHAR NO-UNDO.
DEF VAR LC_OP        AS CHAR NO-UNDO.
DEF VAR LC_CATEG     AS CHAR NO-UNDO.
DEF VAR LC_PROD      AS CHAR NO-UNDO.
DEF VAR LC_CLASS     AS CHAR NO-UNDO.
DEF VAR LC_AGT       AS CHAR NO-UNDO.
DEF VAR LC_LIST      AS CHAR NO-UNDO.
DEF VAR LC_MARITAL   AS CHAR NO-UNDO.
DEF VAR LC_OLDCODE   AS CHAR NO-UNDO.
DEF VAR LI_STARTDD   AS INT  NO-UNDO.
DEF VAR LI_STARTMM   AS INT  NO-UNDO.
DEF VAR LI_STARTYY   AS INT  NO-UNDO.
DEF VAR LI_SPOUSE    AS INT  NO-UNDO.
DEF VAR LI_CHILD     AS INT  NO-UNDO.
DEF VAR LI_WORK      AS INT  NO-UNDO.
DEF VAR LI_PARENT    AS INT  NO-UNDO.
DEF VAR LI_OTHER     AS INT  NO-UNDO.
DEF VAR LI_CERT      AS INT  NO-UNDO INIT 0.
DEF VAR LI_PIN       AS INT  NO-UNDO.
DEF VAR LC_CHR1      AS CHAR NO-UNDO.
DEF VAR LC_CoNation  AS CHAR NO-UNDO.
DEF VAR LI_NUM       AS INT  NO-UNDO.
DEF VAR I            AS INT  NO-UNDO.
DEF VAR LC_IPatient         AS CHAR    NO-UNDO.
DEF VAR LC_CNSS             AS CHAR    NO-UNDO.
DEF VAR LC_OPatient         AS CHAR    NO-UNDO.
DEF VAR LC_BNFLIST          AS CHAR    NO-UNDO.
DEF VAR LC_SILIST           AS CHAR    NO-UNDO.
DEF VAR LC_SPACLIST         AS CHAR    NO-UNDO.
DEF VAR LC_PRLIST           AS CHAR    NO-UNDO.
DEF VAR LD_DATE             AS DATE    NO-UNDO.
DEF VAR LD_ENTRYDATE        AS DATE    NO-UNDO.
DEF VAR LL_WORK             AS LOG     NO-UNDO.
DEF TEMP-TABLE T-MSMADEP   LIKE MSMADEP.
DEF TEMP-TABLE T-GRPMBR    LIKE GRPMBR.
DEF TEMP-TABLE T-RELATIONS LIKE RELATIONS.
DEF TEMP-TABLE T-INSURED   LIKE INSURED.
DEF TEMP-TABLE T-PERFORID  LIKE PERFORID.
DEF BUFFER B-GRPMBR FOR GRPMBR.
DEF BUFFER B-TGRPMBR FOR T-GRPMBR.
DEF VAR LC_FILENAME AS CHAR.
/*Imported File Header*/
/*Cert No,Dep No,Dep Name,Insured Name,Co. No,Relation,Date Of Birth,Gender,Class,Salary,Total Salary,Sum Insured,Hospi,
Date Of Entry,Date Of Amend,Status */
DEF TEMP-TABLE T-GRPDEP NO-UNDO
    FIELD T_Cert         AS CHAR
    FIELD T_Depno        AS CHAR
    FIELD T_depName      AS CHAR 
    FIELD T_InsurName    AS CHAR
    FIELD T_SubGrp       AS CHAR
    FIELD T_Rel          AS CHAR
    FIELD T_DOB          AS CHAR
    FIELD T_Sex          AS CHAR
    FIELD T_CATEG        AS CHAR
    FIELD T_Salary       AS CHAR
    FIELD T_TOTSalary    AS CHAR
    FIELD T_SUMI         AS CHAR
    FIELD T_HOSP         AS CHAR
    FIELD T_StartDate    AS CHAR
    FIELD T_EndorsDate   AS CHAR
    FIELD T_DEL          AS CHAR 
/*****************/            
    FIELD T_EMPID        AS CHAR
    FIELD T_FirstName    AS CHAR
    FIELD T_Father       AS CHAR
    FIELD T_Family       AS CHAR
    FIELD T_Age          AS CHAR
    FIELD T_ENTRYdate    AS DATE
    FIELD T_LASTMdate    AS DATE
    FIELD T_MARITAL      AS CHAR
    FIELD T_DOBdd        AS CHAR
    FIELD T_DOBmm        AS CHAR
    FIELD T_DOByy        AS CHAR
    FIELD T_Nssf         AS CHAR
    FIELD T_National     AS CHAR 
    FIELD T_IMSpin       AS INT
    FIELD T_iSerial      AS INT
    FIELD T_Err          AS INT
    FIELD T_ErrList      AS CHAR FORMAT "X(180)"
    FIELD T_ErrPrt       AS CHAR FORMAT "X(180)"
    INDEX Mainkey IS PRIMARY T_iSerial
    INDEX BYPIN  T_IMSPIN
    INDEX BYCERT T_CERT T_DEPNO
    INDEX BYEmpID  T_EmpID T_REL 
    INDEX BYDepEMPID  T_DEPNO T_EMPID.
DEF BUFFER B-GRPDEP FOR T-GRPDEP.     
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT PARAMETER  PI_SER      AS INT           NO-UNDO.
 DEF INPUT PARAMETER  PL_MEDICAL  AS LOG           NO-UNDO.
 DEF INPUT PARAMETER  PL_LIFE     AS LOG           NO-UNDO.
 DEF INPUT PARAMETER  PL_ACCIDENT AS LOG           NO-UNDO.
&ELSE
 DEF VAR PI_SER      AS INT           NO-UNDO INIT 1364.
 DEF VAR PL_MEDICAL  AS LOG           NO-UNDO INIT YES.
 DEF VAR PL_LIFE     AS LOG           NO-UNDO INIT NO.
 DEF VAR PL_ACCIDENT AS LOG           NO-UNDO INIT NO.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame
&Scoped-define BROWSE-NAME BRW-GRP

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-GRPDEP

/* Definitions for BROWSE BRW-GRP                                       */
&Scoped-define FIELDS-IN-QUERY-BRW-GRP T_iSerial T_Err T_Cert T_Depno T_REL T_depName + " " + T_InsurName IF t_sex = "M" THEN "Male" ELSE "Female" t_DOB t_categ   
&Scoped-define ENABLED-FIELDS-IN-QUERY-BRW-GRP   
&Scoped-define FIELD-PAIRS-IN-QUERY-BRW-GRP
&Scoped-define SELF-NAME BRW-GRP
&Scoped-define OPEN-QUERY-BRW-GRP     OPEN QUERY {&SELF-NAME} FOR EACH T-GRPDEP no-lock.
&Scoped-define TABLES-IN-QUERY-BRW-GRP T-GRPDEP
&Scoped-define FIRST-TABLE-IN-QUERY-BRW-GRP T-GRPDEP


/* Definitions for DIALOG-BOX Main-Frame                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-5 RECT-2 RECT-3 B_Cancel B_PINS BRW-GRP ~
LC_ErrDesc LC_GRPID li_ImpNbr 
&Scoped-Define DISPLAYED-OBJECTS LL_Err LL_Life LL_medical LL_Accident ~
LC_ErrDesc LI_SER LC_GRPID cMessage li_ImpNbr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "icons\exit-au":U
     LABEL "Close" 
     SIZE 7.2 BY 1.62.

DEFINE BUTTON B_dbase 
     IMAGE-UP FILE "icons\database":U
     IMAGE-INSENSITIVE FILE "icons\database-i":U
     LABEL "Button 3" 
     SIZE 7.2 BY 1.62.

DEFINE BUTTON B_Del 
     IMAGE-UP FILE "icons\waste":U
     IMAGE-INSENSITIVE FILE "icons\crossb":U
     LABEL "Button 4" 
     SIZE 7.2 BY 1.62.

DEFINE BUTTON b_Errors 
     LABEL "View Errors" 
     SIZE 15 BY 1.14.

DEFINE BUTTON b_import 
     IMAGE-UP FILE "icons\import-u":U
     IMAGE-DOWN FILE "icons\import-d":U
     IMAGE-INSENSITIVE FILE "icons\import-i":U
     LABEL "Button 1" 
     SIZE 7.2 BY 1.62.

DEFINE BUTTON B_PINS 
     LABEL "Assign Pins" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE LC_ErrDesc AS CHARACTER 
     VIEW-AS EDITOR NO-WORD-WRAP SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL
     SIZE 54.4 BY 7.91
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cMessage AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 61.2 BY .81
     BGCOLOR 15 FGCOLOR 9 FONT 6 NO-UNDO.

DEFINE VARIABLE LC_GRPID AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 54.2 BY .81
     BGCOLOR 15 FGCOLOR 1 FONT 9 NO-UNDO.

DEFINE VARIABLE li_ImpNbr AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 9.2 BY .81
     BGCOLOR 9 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LI_SER AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "Group Serial" 
      VIEW-AS TEXT 
     SIZE 10.4 BY .81
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.2 BY 3.67.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.4 BY 2.48.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 80.4 BY 2.48.

DEFINE VARIABLE LL_Accident AS LOGICAL INITIAL no 
     LABEL "Accident" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.4 BY .81 NO-UNDO.

DEFINE VARIABLE LL_Err AS LOGICAL INITIAL no 
     LABEL "View Errors" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.6 BY .81
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LL_Life AS LOGICAL INITIAL no 
     LABEL "Life" 
     VIEW-AS TOGGLE-BOX
     SIZE 9.4 BY .76 NO-UNDO.

DEFINE VARIABLE LL_medical AS LOGICAL INITIAL no 
     LABEL "Medical" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.2 BY .81 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BRW-GRP FOR 
      T-GRPDEP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BRW-GRP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BRW-GRP Main-Frame _FREEFORM
  QUERY BRW-GRP DISPLAY
      T_iSerial FORMAT ">>>>>9" LABEL "Serial#"
      T_Err FORMAT ">>9" LABEL "Err."
      T_Cert FORMAT "99999" LABEL "Cert#"
      T_Depno  FORMAT "99" LABEL "D#"
      T_REL   FORMAT "99" LABEL "Rel."
      T_depName + " " + T_InsurName  LABEL "DepName + InsurName" FORMAT "X(53)"
      IF t_sex = "M" THEN "Male" ELSE "Female"   LABEL "Gender" 
      t_DOB FORMAT "X(10)"
      t_categ FORMAT "XX" LABEL "Class"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH SEPARATORS SIZE 88.6 BY 12.14
         BGCOLOR 8 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     B_Cancel AT ROW 1.29 COL 139.2
     b_import AT ROW 1.62 COL 4.6
     B_dbase AT ROW 1.62 COL 12.4
     B_Del AT ROW 1.62 COL 21.4
     LL_Err AT ROW 3.91 COL 74.2
     B_PINS AT ROW 4.81 COL 93.8
     BRW-GRP AT ROW 4.95 COL 2.2
     LL_Life AT ROW 5.57 COL 130.8
     b_Errors AT ROW 6.1 COL 93.8
     LL_medical AT ROW 6.48 COL 130.8
     LL_Accident AT ROW 7.52 COL 130.8
     LC_ErrDesc AT ROW 9.14 COL 91.6 NO-LABEL
     LI_SER AT ROW 1.67 COL 42.8 COLON-ALIGNED
     LC_GRPID AT ROW 1.67 COL 54 COLON-ALIGNED NO-LABEL
     cMessage AT ROW 2.57 COL 42.8 COLON-ALIGNED
     li_ImpNbr AT ROW 2.57 COL 99 COLON-ALIGNED NO-LABEL
     "Benefits" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 4.76 COL 129.4
          FGCOLOR 1 
     RECT-5 AT ROW 1.29 COL 31
     RECT-2 AT ROW 5 COL 128
     "Error Reasons" VIEW-AS TEXT
          SIZE 20.8 BY .86 AT ROW 8.24 COL 92
          FGCOLOR 12 FONT 23
     RECT-3 AT ROW 1.29 COL 2.6
     SPACE(116.99) SKIP(13.60)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Groups Importing Data".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
                                                                        */
/* BROWSE-TAB BRW-GRP B_PINS Main-Frame */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

ASSIGN 
       BRW-GRP:NUM-LOCKED-COLUMNS IN FRAME Main-Frame = 3.

/* SETTINGS FOR BUTTON B_dbase IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Del IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON b_Errors IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON b_import IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cMessage IN FRAME Main-Frame
   NO-ENABLE                                                            */
ASSIGN 
       LC_ErrDesc:READ-ONLY IN FRAME Main-Frame        = TRUE.

/* SETTINGS FOR FILL-IN LI_SER IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Accident IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Err IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Life IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_medical IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BRW-GRP
/* Query rebuild information for BROWSE BRW-GRP
     _START_FREEFORM
    OPEN QUERY {&SELF-NAME} FOR EACH T-GRPDEP no-lock.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE BRW-GRP */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* Groups Importing Data */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BRW-GRP
&Scoped-define SELF-NAME BRW-GRP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-GRP Main-Frame
ON ENTRY OF BRW-GRP IN FRAME Main-Frame
DO:
  APPLY "VALUE-CHANGED" TO {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BRW-GRP Main-Frame
ON VALUE-CHANGED OF BRW-GRP IN FRAME Main-Frame
DO:
  ASSIGN LC_ERRDESC:SCREEN-VALUE = T-GRPDEP.T_ERRLIST.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_dbase
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_dbase Main-Frame
ON CHOOSE OF B_dbase IN FRAME Main-Frame /* Button 3 */
DO:
  cMessage = "Phase 1 Validating DataBase...".
  DISPLAY cMessage  WITH FRAME MAIN-FRAME.
  SESSION:SET-WAIT-STATE("GENERAL").
  li_err = 0.
  RUN Validate-Data.
  {&OPEN-QUERY-BRW-GRP}
  SESSION:SET-WAIT-STATE("").
  IF RETURN-VALUE = "" THEN DO:
    cMessage = "Phase 1 Validation Successfully Terminated...".
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    DISABLE B_ERRORS LL_ERR B_DBASE B_DEL WITH FRAME MAIN-FRAME.
  END.    
  /* ENABLE TO STOP WHEN FINDING ERROR*/
  ELSE DO:
    RUN CreateErrList.
    cMessage = "Data Contains " + trim(string(li_err,">>>>>9")) + " Errors Out Of ".
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    ENABLE  B_ERRORS LL_ERR B_DEL WITH FRAME MAIN-FRAME.
    DISABLE B_DBASE WITH FRAME MAIN-FRAME.
    RETURN "".
  END. 
  /************TILL HERE***********/
  SESSION:SET-WAIT-STATE("GENERAL").
  li_err = 0.
  cMessage = "Phase 2 Validating DataBase...".
  DISPLAY cMessage  WITH FRAME MAIN-FRAME.
  SESSION:SET-WAIT-STATE("GENERAL").
  RUN CreateTDataBase.
  IF LI_ERR <> 0 THEN DO:
      cMessage = "Error(s) Occured while Creating Data...".
      DISPLAY cMessage  WITH FRAME MAIN-FRAME.
      DISABLE B_DBASE WITH FRAME MAIN-FRAME.
      SESSION:SET-WAIT-STATE("").
      RETURN "".
  END.    
  cMessage = "Phase 2 Validation Successfully Terminated...".
  DISPLAY cMessage  WITH FRAME MAIN-FRAME.
  RUN CreateDataBase.
  {&OPEN-QUERY-BRW-GRP}
  SESSION:SET-WAIT-STATE("").
  DISABLE  B_DBASE  WITH FRAME MAIN-FRAME.
  cMessage = "Creating DataBase Successfully Terminated...".
  DISPLAY cMessage  WITH FRAME MAIN-FRAME.
  DISABLE  B_DEL WITH FRAME MAIN-FRAME.
  ENABLE  B_PINS WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Del Main-Frame
ON CHOOSE OF B_Del IN FRAME Main-Frame /* Button 4 */
DO:
   MESSAGE "This will DELETE ALL Group Records !" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Deleting Group Records..."
     UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   cMessage = "Cleaning Tables, Please wait...".
   DISPLAY cMessage  WITH FRAME MAIN-FRAME.
   RUN DelTables.
   {&OPEN-QUERY-BRW-GRP}
   LC_ERRDESC:SCREEN-VALUE = "".
   cMessage = "Deletion was Normally Terminated!....".
   DISPLAY cMessage  WITH FRAME MAIN-FRAME.
   DISABLE  B_DEL WITH FRAME MAIN-FRAME.
   ENABLE   B_IMPORT WITH FRAME MAIN-FRAME.
   RETURN "".            
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b_Errors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b_Errors Main-Frame
ON CHOOSE OF b_Errors IN FRAME Main-Frame /* View Errors */
DO:
  RUN util\ViewFilD.w (LC_Output).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b_import
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b_import Main-Frame
ON CHOOSE OF b_import IN FRAME Main-Frame /* Button 1 */
DO:
    FIND GROUPS WHERE GROUPS.GRP_SERNO = LI_SER NO-LOCK NO-ERROR.
    FIND FIRST GRPMBR WHERE GRPMBR.GRP_SERNO = LI_SER NO-LOCK NO-ERROR.
    IF AVAILABLE GRPMBR THEN DO:
      cMessage = "Group Already Has Members , Can't Proceed !!!".
      DISPLAY cMessage  WITH FRAME MAIN-FRAME.
      DISABLE  B_IMPORT WITH FRAME MAIN-FRAME.
      IF GL_DEVELOP THEN ENABLE   B_DEL    WITH FRAME MAIN-FRAME.
    RETURN.
    END.

    RUN GetfileName.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    LC_FILENAME = iFilename.
    cMessage = "Importing Data ....".
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    SESSION:SET-WAIT-STATE("GENERAL").
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Abnormally Terminated!" skip
               "Due To Return-Value " RETURN-VALUE SKIP
               "Check With System Administrator" SKIP
               view-as alert-box ERROR. 
       RETURN.        
    END.
    RUN Fill-TempTables.
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Abnormally Terminated!" skip
               "Due To Return-Value " RETURN-VALUE SKIP
               "Check With System Administrator" SKIP
               view-as alert-box ERROR. 
       RETURN.        
    END.
    {&OPEN-QUERY-BRW-GRP}
    cMessage = "Importing Data Successfully Terminated...".
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    SESSION:SET-WAIT-STATE("").
    DISABLE  B_IMPORT WITH FRAME MAIN-FRAME.
    ENABLE   B_DBASE  WITH FRAME MAIN-FRAME.
    APPLY "ENTRY" TO BRW-GRP.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_PINS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_PINS Main-Frame
ON CHOOSE OF B_PINS IN FRAME Main-Frame /* Assign Pins */
DO:
  MESSAGE "This will Assign New Pins for all Group Insureds !" SKIP(1)
          "           Sure you want to Proceed ?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Assigning New Pins..."
     UPDATE LL_Work.
  IF NOT LL_Work THEN RETURN "ERROR".
  cMessage = "Assign New Pins For All...".
  DISPLAY cMessage  WITH FRAME MAIN-FRAME.
  SESSION:SET-WAIT-STATE("GENERAL").
  li_err = 0.
  run AssignPins.
  IF LI_ERR = 0 THEN DO:
     cMessage = "Assign New Pins Successfully Terminated...".
     DISPLAY cMessage  WITH FRAME MAIN-FRAME.
  END.
  ELSE DO:
     cMessage = "Assign New Pins Contains Errors (PRESS View Errors)".
     DISPLAY cMessage  WITH FRAME MAIN-FRAME.
     ENABLE  B_DEL WITH FRAME MAIN-FRAME.
  END.
  SESSION:SET-WAIT-STATE("").
  DISABLE  B_Pins  WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_SER
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_SER Main-Frame
ON LEAVE OF LI_SER IN FRAME Main-Frame /* Group Serial */
DO:
  /*Assign {&self-name}.
  FIND GROUPS WHERE GROUPS.Grp_SerNo = LI_SER NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GROUPS THEN DO:
    cMessage = "Error: No Group was Found !!!".
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    DISABLE  B_IMPORT WITH FRAME MAIN-FRAME.
    RETURN.
  END.
  FIND FIRST GRPMBR WHERE GRPMBR.GRP_SERNO = LI_SER NO-LOCK NO-ERROR.
  IF AVAILABLE GRPMBR THEN DO:
    cMessage = "Group Has Members , Can't Proceed !!!".
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    DISABLE  B_IMPORT WITH FRAME MAIN-FRAME.
    RETURN.
  END.
    cMessage = "Importing Group-ID: " + GROUPS.Group_ID.
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    Enable  B_IMPORT WITH FRAME MAIN-FRAME.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Accident
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Accident Main-Frame
ON VALUE-CHANGED OF LL_Accident IN FRAME Main-Frame /* Accident */
DO:
    ASSIGN {&Self-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Err
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Err Main-Frame
ON VALUE-CHANGED OF LL_Err IN FRAME Main-Frame /* View Errors */
DO:
    ASSIGN {&SELF-NAME}.
    CLOSE QUERY BRW-GRP.
    IF LL_ERR THEN  OPEN QUERY BRW-GRP FOR EACH T-GrpDep WHERE T-GRPDEP.T_err > 0 no-lock.
      ELSE OPEN QUERY BRW-GRP FOR EACH T-GrpDep no-lock.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Life
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Life Main-Frame
ON VALUE-CHANGED OF LL_Life IN FRAME Main-Frame /* Life */
DO:
    ASSIGN {&Self-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_medical
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_medical Main-Frame
ON VALUE-CHANGED OF LL_medical IN FRAME Main-Frame /* Medical */
DO:
  ASSIGN {&Self-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN SETFRAME.
  RUN enable_UI.
  FIND FIRST MSMADEP WHERE MSMADEP.PRODUCT   = "_GR"
                       AND MSMADEP.POLICY_NO = LI_SER
                       AND MSMADEP.Pin       = 0 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE MSMADEP THEN DO:
      DISABLE  B_PINS WITH FRAME MAIN-FRAME.
  END.                     
  WAIT-FOR CHOOSE OF B_Cancel.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AssignPins Main-Frame 
PROCEDURE AssignPins :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

LC_OUTPUT = "C:\IMS\GRPErrLoad.txt".
Output to c:\IMS\GRPErrLoad.txt.
def var lc_idcard as char no-undo.
def var lc_words  as char no-undo.
def var lc_worK   as char no-undo.
DEF VAR I   AS INT NO-UNDO.
DEF VAR LI_NEWPIN AS INT NO-UNDO.
DEF VAR LI_ERR    AS INT NO-UNDO.
FIND FIRST MSMADEP WHERE MSMADEP.PRODUCT   = "_GR"
                     AND MSMADEP.POLICY_NO = LI_SER
                     AND MSMADEP.Pin       = 0 NO-LOCK NO-ERROR.
IF NOT AVAILABLE MSMADEP THEN DO:
   MESSAGE "No Pins To Assign"
            VIEW-AS ALERT-BOX.    
   RETURN.        
END.                     

FOR EACH MSMADEP WHERE MSMADEP.PRODUCT   = "_GR"
                   AND MSMADEP.POLICY_NO = LI_SER
                   AND MSMADEP.Pin       = 0:
   FIND GRPMBR WHERE GRPMBR.GRP_SERNO  = LI_SER 
                AND GRPMBR.Grp_CertNo = MSMADEP.CertNo NO-ERROR.
   IF NOT AVAILABLE GRPMBR THEN DO:
     LI_ERR = LI_ERR + 1.
     DISPLAY  "NO GRPMBR WAS FOUND FOR SERIAL " LI_SER "CERT = " MSMADEP.CertNo  
          WITH FRAME XX1 DOWN STREAM-IO WIDTH 200.
     NEXT.
   END.
   FIND LAST PERSONS NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN DO:
        MESSAGE "Something wrong!" skip
                "Persons File is Empty."
                 VIEW-AS ALERT-BOX.    
        RETURN.        
    END.
/*      ASSIGN LI_NEWPIN = INT(SUBSTR(STRING(PERSONS.PIN,"99999999"),1,7)) + 1.
        RUN lib\CKPIN.p (INPUT-OUTPUT LI_NEWPIN). */      
        ASSIGN LI_NEWPIN = PERSONS.PIN + 1.
        CREATE PERSONS.
        ASSIGN persons.PIN         =  LI_NEWPIN 
               persons.BA_Code     = "0000"
               persons.Blood       =  ""
               persons.Cor_Lang    =  "0"
               persons.DOB_Day     =  MSMADEP.DOB_Day  
               persons.DOB_Month   =  MSMADEP.DOB_Month
               persons.DOB_Year    =  MSMADEP.DOB_Year    
               persons.FirstName   =  ENTRY(1,MSMADEP.DepName,"|")
               persons.Father      =  ENTRY(2,MSMADEP.DepName,"|")
               persons.Family      =  ENTRY(3,MSMADEP.DepName,"|")
               PERSONS.Maiden      =  ENTRY(4,MSMADEP.DepName,"|")
               persons.Gender      =  MSMADEP.GENDER  
               persons.ID_Type     =  "1"
               persons.ID_CARD     =  ""
               persons.Marital     =  "9"
               persons.Nationality =  "422"
               persons.In_Date     =  MSMADEP.EntryDate
               persons.Prof_Code   =  0
               persons.Per_Title   =  "MR."
               persons.Per_Title   =  IF MSMADEP.Gender = "F" AND MSMADEP.DepRelation = "1" 
                                          THEN "MRS." ELSE "MISS.".
       ASSIGN LC_Words = "".
       RUN lib\AdjToken.p (persons.FirstName, INPUT-OUTPUT LC_WORK).
       DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
          ASSIGN LC_Words = LC_Words + " %1" + ENTRY(i, LC_WORK," ").
       END.
       IF TRIM(persons.Father) = "" THEN DO:
          ASSIGN LC_Words = LC_Words + " %2_".
       END.   
       ELSE DO:
          RUN lib\AdjToken.p (persons.Father, INPUT-OUTPUT LC_WORK).
          DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
             ASSIGN LC_Words = LC_Words + " %2" + ENTRY(i, LC_WORK," ").
          END.
       END.
       RUN lib\AdjToken.p (persons.Family, INPUT-OUTPUT LC_WORK).
       DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
          ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
       END.
       IF TRIM(persons.Maiden) <> "" THEN DO:
          RUN lib\AdjToken.p (persons.Maiden, INPUT-OUTPUT LC_WORK).
          DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
             ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
          END.
       END.                                                            
       IF TRIM(persons.ID_Card) <> "" THEN DO:
          RUN lib\AdjIDCrd.p (persons.ID_Card, INPUT-OUTPUT LC_IDCard).
          ASSIGN LC_Words = LC_Words + " %I" + persons.ID_Type + "%" + LC_IDCard.
       END.
       ASSIGN LC_Words = LC_Words +
              " %D" + (IF persons.DOB_Day > 0 THEN string(persons.DOB_Day, "99") ELSE "_") +
              " %M" + (IF persons.DOB_Month > 0 THEN string(persons.DOB_Month, "99") ELSE "_") +
              " %Y" + (IF persons.DOB_Year > 0 THEN string(persons.DOB_Year, "9999") ELSE "_").
    
       IF persons.Prof_Code > 0 THEN
          ASSIGN lc_Words = lc_Words + 
                            " %P" + trim(string(persons.Prof_Code, ">>>>>9")).
               
       ASSIGN LC_Words = LC_Words + " $" + persons.Gender
              persons.Word_index = lc_Words.  
       ASSIGN MSMADEP.Pin     = LI_NEWPIN
              MSMADEP.DepName = "||||".
    IF MSMADEP.DEP_NO = 0 THEN DO:
      ASSIGN GRPMBR.PIN      = LI_NEWPIN
             GRPMBR.MbrName  = "||||".
    END.
    IF LI_NEWPIN <> 0 THEN DO: 
        FIND INSURED WHERE INSURED.Product   = "_GR"
                       AND INSURED.Policy_No = LI_SER
                       AND INSURED.PIN       = LI_NEWPIN 
                     NO-LOCK NO-ERROR.
        IF NOT AVAILABLE INSURED THEN DO:
           CREATE INSURED.
           ASSIGN INSURED.Product   = "_GR"
                  INSURED.Policy_No = LI_SER 
                  INSURED.PIN       = LI_NEWPIN
                  INSURED.CertNo    = MSMADEP.CertNo
                  INSURED.Dep_no    = MSMADEP.Dep_No
                  INSURED.InsStatus = "1".
        END.
    END.
    IF MSMADEP.Dep_No <> 0 THEN
       RUN CreateRelation (MSMADEP.PIN, GRPMBR.PIN, MSMADEP.DepRelation, MSMADEP.CertNo, MSMADEP.Dep_No).
END.
OUTPUT CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeAge Main-Frame 
PROCEDURE ComputeAge :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PI_Day      AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_Month    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_Year     AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_AgeMode  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PD_AtDate   AS DATE NO-UNDO.
DEF OUTPUT PARAMETER PI_Age      AS INT  NO-UNDO.
DEF VAR LD_DATE                  AS DATE NO-UNDO.
DEF VAR LI_Work                  AS INT  NO-UNDO.

DO:
   IF PI_Month > 0 THEN DO:
      IF PI_Day > 0 THEN
         ASSIGN LD_DATE = DATE(PI_Month, PI_Day, PI_Year).
      ELSE
         ASSIGN LD_DATE = DATE(PI_Month, 1, PI_Year).
      RUN lib\Get-Age.p (LD_Date, PD_AtDate, PC_AgeMode, OUTPUT LI_Work).
      ASSIGN PI_Age = LI_Work.
   END.
   ELSE DO:
      ASSIGN PI_Age = YEAR(PD_AtDate) - PI_Year.
   END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDataBase Main-Frame 
PROCEDURE CreateDataBase :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LI_ERR = 0 LI_CERT = 0. 
DO WITH FRAME MAIN-FRAME:
li_ImpNbr:screen-value = "".
FOR EACH T-GRPDEP : 
    li_ImpNbr:screen-value = string(T_ISERIAL).
    ASSIGN T-GRPDEP.t_FIRSTNAME = REPLACE(T-GRPDEP.t_FIRSTNAME,"""","'")
           T-GRPDEP.t_FATHER    = REPLACE(T-GRPDEP.t_FATHER,"""","'")
           T-GRPDEP.t_FAMILY    = REPLACE(T-GRPDEP.t_FAMILY,"""","'").
    ASSIGN LC_BNFLIST = ""
           LC_SILIST  = ""
           LC_SPACLIST = ""
           LC_PRLIST = "".
    FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial =  POLCOM.Proposal  NO-LOCK:
        ASSIGN  LC_BNFLIST   = LC_BNFLIST + "," + GRPCVR.GCV_BnfID + GRPCVR.GCV_OptID
                LC_SPACLIST  = LC_SPACLIST  + ",".
        ASSIGN  LC_SILIST = LC_SILIST  + "," + "0"   
                LC_PRLIST = LC_PRLIST  + "," + "0".
    END.
    ASSIGN LC_BNFLIST   = SUBSTR(LC_BNFLIST,2)
           LC_SILIST    = SUBSTR(LC_SILIST,2)
           LC_SPACLIST  = SUBSTR(LC_SPACLIST,2)
           LC_PRLIST    = SUBSTR(LC_PRLIST,2)
           LC_CLASS     = T-GRPDEP.t_Categ. 
           LD_INC = POLCOM.inception.
    LC_CATEG = T-GRPDEP.T_categ.
    IF  INT(T-GRPDEP.t_DepNo) = 0 THEN DO:
        FIND GRPKTG WHERE GRPKTG.Grp_SerNO =  POLCOM.Proposal  
                      AND GRPKTG.Grp_Ktg   = LC_CATEG NO-LOCK NO-ERROR.
      /*  IF NOT AVAILABLE GRPKTG THEN DO:
           MESSAGE "NO GRPKTG WAS FOUND " + LC_CATEG
           VIEW-AS ALERT-BOX ERROR.
           LI_ERR = LI_ERR + 1.
           RETURN "ERROR".
        END.*/
        ASSIGN LI_SPOUSE = 0
               LI_CHILD  = 0
               LI_PARENT = 0
               LI_OTHER  = 0.
 
        ASSIGN LI_CERT   = LI_CERT + 1.
            CREATE GRPMBR.
            ASSIGN GRPMBR.Grp_SerNo       = POLCOM.Proposal
                   GRPMBR.Grp_CertNo      = LI_CERT /*T-GRPDEP.CERT*/
                   GRPMBR.Sub_Group       = T-GRPDEP.T_SUBGRP
                   GRPMBR.Grp_Ktg         = LC_CATEG
                   GRPMBR.Grp_EmpID       = t_empid
                   GRPMBR.RecType         = "1" /* 1= new , 0 = old*/ 
                   GRPMBR.PIN             = T-GRPDEP.T_IMSpin
                   GRPMBR.Gender          = T-GRPDEP.t_sex
                   GRPMBR.Marital         = "U"
                   GRPMBR.DOB_Day         = INT(T-GRPDEP.T_DOBdd)
                   GRPMBR.DOB_Month       = INT(T-GRPDEP.T_DOBmm)
                   GRPMBR.DOB_YeaR        = INT(T-GRPDEP.T_DOByy)
                   GRPMBR.Entry_Date      = LD_INC.
            RUN ComputeAge (GRPMBR.DOB_Day,
                            GRPMBR.DOB_Month,
                            GRPMBR.DOB_Year,
                            GROUPS.AgeMode,
                            GRPMBR.Entry_Date,
                            OUTPUT LI_Work).
            ASSIGN GRPMBR.Age = (IF LI_Work = 0 THEN 1 ELSE LI_Work)
                   GRPMBR.SCY_Salary      = INT(T-GRPDEP.T_totsalary)
                   GRPMBR.PCY_Salary      = INT(T-GRPDEP.T_totsalary)
                   GRPMBR.BSI             = int(t_salary)
                   GRPMBR.AddDthBSI       = 0 /*DEC(T-GRPDEP.T_AddSI)*/
                   GRPMBR.Major_Bnf[1]    = YES /*IF LL_LIFE THEN YES ELSE NO*/
                   GRPMBR.Major_Bnf[2]    = YES /*IF LL_ACCIDENT THEN YES ELSE NO*/
                   GRPMBR.Major_Bnf[6]    = YES /*IF LL_MEDICAL  THEN YES ELSE NO */
                   GRPMBR.BnfList         = LC_BNFLIST
                   GRPMBR.BnfCurAdjList   = LC_SPACLIST
                   GRPMBR.BnfFxdAdjFlag   = LC_SPACLIST
                   GRPMBR.BnfSIList       = LC_SILIST
                   GRPMBR.BnfFCSIList     = LC_SPACLIST
                   GRPMBR.BnfRatesList    = LC_SPACLIST
                   GRPMBR.BnfFCRatList    = LC_SPACLIST
                   GRPMBR.BnfPrmList      = LC_PRLIST
                 /*  GRPMBR.BnfGrossList    = LC_SPACLIST*/
                   GRPMBR.BnfSubTypes     = LC_SPACLIST
                   GRPMBR.BnfSubValue     = LC_SPACLIST 
                   GRPMBR.ManualBnf       = no
                   GRPMBR.BnfDepPrem      = ""
                   GRPMBR.ID_Printed      = no
                   GRPMBR.Last_Modified   = ?
                   GRPMBR.Cancelled       = if t_del = "yes" then yes else no
                   GRPMBR.Status_Date     = T_LASTMdate
                   GRPMBR.UW_Requir       = ""
                   GRPMBR.UW_Received     = ""
                   GRPMBR.MbrName         = (IF GRPMBR.PIN = 0 THEN 
                                                T-GRPDEP.t_FIRSTNAME + "|" + T-GRPDEP.t_FATHER + "|" +
                                                T-GRPDEP.t_FAMILY + "||" 
                                            ELSE "||||"). 
/*          IF T-GRPDEP.OUTPATIENT = "Y" THEN DO:
             IF T-GRPDEP.CNSS = "Y" THEN LC_OP = "0".
                                    ELSE LC_OP = "1".
          END.
          ELSE DO:
             LC_OP = "2".
          END.*/
          ASSIGN   GRPMBR.Grp_Serial      = POLCOM.Proposal
                   GRPMBR.IP_Class        = T-GRPDEP.T_CATEG /*LC_CLASS*/
                   GRPMBR.IP_CNSS         = IF T-GRPDEP.T_NSSF = "YES" THEN yes ELSE no
                   GRPMBR.OP_Cover        = "2"
                   GRPMBR.OPCode          = ""
                   GRPMBR.ColPrmList      = ""
                   GRPMBR.AnnPremium      = 0
                   GRPMBR.EmpShare        = 0
                   GRPMBR.MbrStatus       = "" 
                   GRPMBR.BnfPrmAdjList   = ""
                   GRPMBR.MbrNotes        = ""
                   GRPMBR.AFCUseAvgRate   = no
                   GRPMBR.RIData          = ""
                   GRPMBR.BnfCurAdjList   = ""
                   GRPMBR.BnfFxdAdjFlag   = ""
                   GRPMBR.PCY_DeclSalary  = 0.
    END.    
/*    IF int(T-GRPDEP.DepNo) > 0 THEN DO:
       FIND B-TGRPMBR WHERE B-TGRPMBR.grp_serno = LI_SER
                       AND B-TGRPMBR.GRP_CERTNO = LI_CERT  NO-ERROR.
        IF NOT AVAILABLE B-TGRPMBR THEN DO:
          MESSAGE "NO B-TGRPMBR WAS FOUND FOR SERIAL " LI_SER "CERT = " /*T-GRPDEP.CERT*/ LI_CERT  
              VIEW-AS ALERT-BOX ERROR.
          li_err = li_err + 1.        
          RETURN "ERROR".
        END.
       B-TGRPMBR.Marital  = "M".
    END.  */ 
/*    IF T-GRPDEP.OUTPATIENT = "Y" THEN DO:
       IF T-GRPDEP.CNSS = "Y" THEN LC_OP = "0".
                              ELSE LC_OP = "1".
    END.
    ELSE DO:
       LC_OP = "2".
    END.*/
    CREATE  MSMADEP.
    ASSIGN  MSMADEP.Product           = "_GR"
            MSMADEP.Policy_no         = POLCOM.Proposal 
            MSMADEP.CertNo            = LI_CERT /*T-GRPDEP.CERT*/
            MSMADEP.Dep_No            = INT(T-GRPDEP.T_DepNo)
            MSMADEP.RecType           = "1"
            MSMADEP.Pin               = T-GRPDEP.T_IMSpin
            MSMADEP.Gender            = T-GRPDEP.T_SEX
            MSMADEP.DOB_Day           = INT(T-GRPDEP.T_DOBdd)
            MSMADEP.DOB_Month         = INT(T-GRPDEP.T_DOBmm)
            MSMADEP.DOB_YeaR          = INT(T-GRPDEP.T_DOByy)
            MSMADEP.EntryDate         = LD_INC.
    RUN ComputeAge (MSMADEP.DOB_Day,
                            MSMADEP.DOB_Month,
                            MSMADEP.DOB_Year,
                            GROUPS.AgeMode,
                            MSMADEP.EntryDate,
                            OUTPUT LI_Work).
    ASSIGN  MSMADEP.Age = (IF LI_Work = 0 THEN 1 ELSE LI_Work)
            MSMADEP.DepRelation       = T-GRPDEP.T_Rel
           /* MSMADEP.JoinDate          = MSMADEP.EntryDate*/
            MSMADEP.Last_Modified     = ?
            MSMADEP.IP_Class          = T-GRPDEP.T_CATEG /*LC_CLASS*/
            MSMADEP.IP_CNSS           = IF T-GRPDEP.T_NSSF = "Y" THEN yes ELSE no
            MSMADEP.OP_Cover          = "2" /* NOT COVERD */
            MSMADEP.Exclusions        = ""
            MSMADEP.ID_Printed        = no
           /* MSMADEP.ExtDepRel         = STRING(T-GRPDEP.Rel)*/
            MSMADEP.Cancelled         = IF T-GRPDEP.T_DEL = "YES" THEN YES ELSE NO
            MSMADEP.StatusDate        = LD_INC
            MSMADEP.NetPremium        = 0
            MSMADEP.OPCode            = ""
            MSMADEP.OPPremium         = 0
            MSMADEP.OCClass           = "1"
            MSMADEP.NetPremDec        = 0
           /* MSMADEP.IPPremDec         = 0*/
            MSMADEP.OPPremDec         = 0
          /*  MSMADEP.IP-RIPrem         = 0*/
            MSMADEP.IsCovered         = YES
          /*  MSMADEP.GuarRenew         = NO
            MSMADEP.OPCList           = ""
            MSMADEP.OPDList           = "" 
            MSMADEP.OPPList           = ""
            MSMADEP.OPSList           = ""
            MSMADEP.OPRList           = ""*/
            MSMADEP.InsNotes          = ""
          /*  MSMADEP.Continuity        = NO
            MSMADEP.IPSumINSURED      = 0 */
            MSMADEP.DepName           = IF MSMADEP.Pin = 0 THEN 
                                           T-GRPDEP.T_FIRSTNAME + "|" + T-GRPDEP.T_FATHER + "|" +
                                                T-GRPDEP.T_FAMILY + "||" 
                                           ELSE "||||".
    T-GRPDEP.T_CERT = STRING(LI_CERT).                                    
    FIND INSURED WHERE INSURED.Product   = "_GR"
                     AND INSURED.Policy_No = LI_SER
                     AND INSURED.PIN       = MSMADEP.PIN
                 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE INSURED THEN DO:
       CREATE INSURED.
       ASSIGN INSURED.Product   = "_GR"
              INSURED.Policy_No = LI_SER 
              INSURED.PIN       = MSMADEP.PIN
              INSURED.CertNo    = MSMADEP.CertNo
              INSURED.Dep_no    = MSMADEP.Dep_No
              INSURED.InsStatus = "1".
    END.
    IF RETURN-VALUE <> ""  THEN LI_ERR = LI_ERR + 1.
END. /*for each*/
END.
RUN SetCateg.
OUTPUT CLOSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateErrList Main-Frame 
PROCEDURE CreateErrList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
LC_OUTPUT = "C:\IMS\GRPErrLoad.txt".
Output to c:\IMS\GRPErrLoad.txt.
FOR EACH T-GRPDEP WHERE T-GRPDEP.T_ERR > 0 NO-LOCK:
    DISPLAY  T-GRPDEP.T_iSERIAL  LABEL "Serial#" 
             T-GRPDEP.T_ErrPrt   LABEL "Error Description"
         WITH FRAME XX1 DOWN STREAM-IO WIDTH 200.
END.
OUTPUT CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRelation Main-Frame 
PROCEDURE CreateRelation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_PIN      AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_Parent   AS INT   NO-UNDO.
DEF INPUT PARAMETER PC_Relation AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_CertNo   AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_DepNo    AS INT   NO-UNDO.

DEF VAR LC_Notes                AS CHAR  NO-UNDO.

DO TRANSACTION
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   ASSIGN LI_Work = INTEGER(PC_Relation).
   /* MSMADED       DESCRIPTION     RELATIONS   DESCRIPTION
      -------       -----------     ---------   -----------
         1          Spouse              S       Spouse
         2          Child               C       Child
         3          Parent              P       Parent
         4          Other               F       Family Member
   */
   
   FIND RELATIONS WHERE RELATIONS.PIN    = PI_PIN
                    AND RELATIONS.To_PIN = PI_Parent NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RELATIONS THEN DO:
      CREATE RELATIONS.
      ASSIGN RELATIONS.PIN      = PI_PIN
             RELATIONS.To_PIN   = PI_Parent
             RELATIONS.Relation = ENTRY(LI_Work, "S,C,P,F")
          /*   LC_Notes           = "Cert# " + TRIM(STRING(PI_CertNo,">>>>>9")) + 
                                  "Dep# "  + TRIM(STRING(PI_DepNo,">9")) */
             RELATIONS.Notes    = "".
   END. 
   FIND RELATIONS WHERE RELATIONS.PIN    = PI_Parent
                    AND RELATIONS.To_PIN = PI_PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RELATIONS THEN DO:
      CREATE RELATIONS.
      ASSIGN RELATIONS.PIN      = PI_Parent
             RELATIONS.To_PIN   = PI_PIN
             RELATIONS.Relation = ENTRY(LI_Work, "S,P,C,F")
           /*  LC_Notes           = "Cert# " + TRIM(STRING(PI_CertNo,">>>>>9")) + 
                                  "Dep# "  + TRIM(STRING(PI_DepNo,">9"))*/
             RELATIONS.Notes    = "".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTDatabase Main-Frame 
PROCEDURE CreateTDatabase :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LI_ERR = 0 LI_CERT = 0. 
DO WITH FRAME MAIN-FRAME:
li_ImpNbr:screen-value = "".
FOR EACH T-GRPDEP : 
    li_ImpNbr:screen-value = string(T_ISERIAL).
    ASSIGN T-GRPDEP.t_FIRSTNAME = REPLACE(T-GRPDEP.t_FIRSTNAME,"""","'")
           T-GRPDEP.t_FATHER    = REPLACE(T-GRPDEP.t_FATHER,"""","'")
           T-GRPDEP.t_FAMILY    = REPLACE(T-GRPDEP.t_FAMILY,"""","'").
    ASSIGN LC_BNFLIST = ""
           LC_SILIST  = ""
           LC_SPACLIST = ""
           LC_PRLIST = "".
    FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial =  POLCOM.Proposal  NO-LOCK:
        ASSIGN  LC_BNFLIST   = LC_BNFLIST + "," + GRPCVR.GCV_BnfID + GRPCVR.GCV_OptID
                LC_SPACLIST  = LC_SPACLIST  + ",".
        ASSIGN  LC_SILIST = LC_SILIST  + "," + "0"   
                LC_PRLIST = LC_PRLIST  + "," + "0".
    END.
    ASSIGN LC_BNFLIST   = SUBSTR(LC_BNFLIST,2)
           LC_SILIST    = SUBSTR(LC_SILIST,2)
           LC_SPACLIST  = SUBSTR(LC_SPACLIST,2)
           LC_PRLIST    = SUBSTR(LC_PRLIST,2)
           LC_CLASS     = T-GRPDEP.t_Categ. 
/*    LD_INC    = DATE(INT(ENTRY(1,T-GRPDEP.inception,"/")),
                     INT(ENTRY(2,T-GRPDEP.inception,"/")),
                     INT(ENTRY(3,T-GRPDEP.inception,"/")) + 2000).*/
    LC_CATEG = T-GRPDEP.T_categ.
    IF  INT(T-GRPDEP.t_DepNo) = 0 THEN DO:
      /*  FIND GRPKTG WHERE GRPKTG.Grp_SerNO =  POLCOM.Proposal  
                      AND GRPKTG.Grp_Ktg   = LC_CATEG NO-LOCK NO-ERROR.
        IF NOT AVAILABLE GRPKTG THEN DO:
           MESSAGE "NO GRPKTG WAS FOUND " + LC_CATEG
           VIEW-AS ALERT-BOX ERROR.
           LI_ERR = LI_ERR + 1.
           RETURN "ERROR".
        END.*/
        ASSIGN LI_SPOUSE = 0
               LI_CHILD  = 0
               LI_PARENT = 0
               LI_OTHER  = 0.
 
        ASSIGN LI_CERT   = LI_CERT + 1.
            CREATE T-GRPMBR.
            ASSIGN T-GRPMBR.Grp_SerNo       = POLCOM.Proposal
                   T-GRPMBR.Grp_CertNo      = LI_CERT /*T-GRPDEP.CERT*/
                   T-GRPMBR.Sub_Group       = T-GRPDEP.T_SUBGRP
                   T-GRPMBR.Grp_Ktg         = LC_CATEG
                   T-GRPMBR.Grp_EmpID       = t_empid
                   T-GRPMBR.RecType         = "0" /*OLD*/  /*"1" new*/ 
                   T-GRPMBR.PIN             = T-GRPDEP.T_IMSpin
                   T-GRPMBR.Gender          = T-GRPDEP.t_sex
                   T-GRPMBR.Marital         = "U"
                   T-GRPMBR.DOB_Day         = INT(T-GRPDEP.T_DOBdd)
                   T-GRPMBR.DOB_Month       = INT(T-GRPDEP.T_DOBmm)
                   T-GRPMBR.DOB_YeaR        = INT(T-GRPDEP.T_DOByy)
                   T-GRPMBR.Entry_Date      = T_ENTRYdate.
            RUN ComputeAge (T-GRPMBR.DOB_Day,
                            T-GRPMBR.DOB_Month,
                            T-GRPMBR.DOB_Year,
                            GROUPS.AgeMode,
                            T-GRPMBR.Entry_Date,
                            OUTPUT LI_Work).
            ASSIGN T-GRPMBR.Age = (IF LI_Work = 0 THEN 1 ELSE LI_Work)
                   T-GRPMBR.SCY_Salary      = 0
                   T-GRPMBR.PCY_Salary      = 0
                   T-GRPMBR.BSI             = 0
                   T-GRPMBR.AddDthBSI       = 0 /*DEC(T-GRPDEP.T_AddSI)*/
                   T-GRPMBR.Major_Bnf[1]    = YES /*IF LL_LIFE THEN YES ELSE NO*/
                   T-GRPMBR.Major_Bnf[2]    = YES /*IF LL_ACCIDENT THEN YES ELSE NO*/
                   T-GRPMBR.Major_Bnf[6]    = YES /*IF LL_MEDICAL  THEN YES ELSE NO */
                   T-GRPMBR.BnfList         = LC_BNFLIST
                   T-GRPMBR.BnfCurAdjList   = LC_SPACLIST
                   T-GRPMBR.BnfFxdAdjFlag   = LC_SPACLIST
                   T-GRPMBR.BnfSIList       = LC_SILIST
                   T-GRPMBR.BnfFCSIList     = LC_SPACLIST
                   T-GRPMBR.BnfRatesList    = LC_SPACLIST
                   T-GRPMBR.BnfFCRatList    = LC_SPACLIST
                   T-GRPMBR.BnfPrmList      = LC_PRLIST
                 /*  T-GRPMBR.BnfGrossList    = LC_SPACLIST*/
                   T-GRPMBR.BnfSubTypes     = LC_SPACLIST
                   T-GRPMBR.BnfSubValue     = LC_SPACLIST 
                   T-GRPMBR.ManualBnf       = no
                   T-GRPMBR.BnfDepPrem      = ""
                   T-GRPMBR.ID_Printed      = no
                   T-GRPMBR.Last_Modified   = ?
                   T-GRPMBR.Cancelled       = if t_del = "yes" then yes else no
                   T-GRPMBR.Status_Date     = T_LASTMdate
                   T-GRPMBR.UW_Requir       = ""
                   T-GRPMBR.UW_Received     = ""
                   T-GRPMBR.MbrName         = (IF T-GRPMBR.PIN = 0 THEN 
                                                T-GRPDEP.t_FIRSTNAME + "|" + T-GRPDEP.t_FATHER + "|" +
                                                T-GRPDEP.t_FAMILY + "||" 
                                            ELSE "||||"). 
/*          IF T-GRPDEP.OUTPATIENT = "Y" THEN DO:
             IF T-GRPDEP.CNSS = "Y" THEN LC_OP = "0".
                                    ELSE LC_OP = "1".
          END.
          ELSE DO:
             LC_OP = "2".
          END.*/
          ASSIGN   T-GRPMBR.Grp_Serial      = POLCOM.Proposal
                   T-GRPMBR.IP_Class        = T-GRPDEP.T_CATEG /*LC_CLASS*/
                   T-GRPMBR.IP_CNSS         = IF T-GRPDEP.T_NSSF = "YES" THEN yes ELSE no
                   T-GRPMBR.OP_Cover        = "2"
                   T-GRPMBR.OPCode          = ""
                   T-GRPMBR.ColPrmList      = ""
                   T-GRPMBR.AnnPremium      = 0
                   T-GRPMBR.EmpShare        = 0
                   T-GRPMBR.MbrStatus       = "" 
                   T-GRPMBR.BnfPrmAdjList   = ""
                   T-GRPMBR.MbrNotes        = ""
                   T-GRPMBR.AFCUseAvgRate   = no
                   T-GRPMBR.RIData          = ""
                   T-GRPMBR.BnfCurAdjList   = ""
                   T-GRPMBR.BnfFxdAdjFlag   = ""
                   T-GRPMBR.PCY_DeclSalary  = 0.
    END.    
           /*IF int(T-GRPDEP.T_DepNo) > 0 THEN DO:
                FIND B-TT-GRPMBR WHERE B-TT-GRPMBR.grp_serno = LI_SER
                                AND B-TT-GRPMBR.GRP_CERTNO = LI_CERT  NO-ERROR.
                 IF NOT AVAILABLE B-TT-GRPMBR THEN DO:
                   MESSAGE "NO B-TT-GRPMBR WAS FOUND FOR SERIAL " LI_SER "CERT = " /*T-GRPDEP.CERT*/ LI_CERT  
                       VIEW-AS ALERT-BOX ERROR.
                   li_err = li_err + 1.        
                   RETURN "ERROR".
                 END.
                B-TT-GRPMBR.Marital  = "M".
             END.  */ 
         /*    IF T-GRPDEP.OUTPATIENT = "Y" THEN DO:
                IF T-GRPDEP.CNSS = "Y" THEN LC_OP = "0".
                                       ELSE LC_OP = "1".
             END.
             ELSE DO:
                LC_OP = "2".
             END.*/
        CREATE  T-MSMADEP.
        ASSIGN  T-MSMADEP.Product           = "_GR"
                T-MSMADEP.Policy_no         = POLCOM.Proposal 
                T-MSMADEP.CertNo            = LI_CERT /*T-GRPDEP.CERT*/
                T-MSMADEP.Dep_No            = INT(T-GRPDEP.T_DepNo)
                T-MSMADEP.RecType           = "0"
                T-MSMADEP.Pin               = T-GRPDEP.T_IMSpin
                T-MSMADEP.Gender            = T-GRPDEP.T_SEX
                T-MSMADEP.DOB_Day           = INT(T-GRPDEP.T_DOBdd)
                T-MSMADEP.DOB_Month         = INT(T-GRPDEP.T_DOBmm)
                T-MSMADEP.DOB_YeaR          = INT(T-GRPDEP.T_DOByy)
                T-MSMADEP.EntryDate         = T_ENTRYdate.
        RUN ComputeAge (T-MSMADEP.DOB_Day,
                                T-MSMADEP.DOB_Month,
                                T-MSMADEP.DOB_Year,
                                GROUPS.AgeMode,
                                T-MSMADEP.EntryDate,
                                OUTPUT LI_Work).
        ASSIGN  T-MSMADEP.Age = (IF LI_Work = 0 THEN 1 ELSE LI_Work)
                T-MSMADEP.DepRelation       = T-GRPDEP.T_Rel
               /* T-MSMADEP.JoinDate          = T-MSMADEP.EntryDate*/
                T-MSMADEP.Last_Modified     = ?
                T-MSMADEP.IP_Class          = T-GRPDEP.T_CATEG /*LC_CLASS*/
                T-MSMADEP.IP_CNSS           = IF T-GRPDEP.T_NSSF = "Y" THEN yes ELSE no
                T-MSMADEP.OP_Cover          = "2" /* NOT COVERD */
                T-MSMADEP.Exclusions        = ""
                T-MSMADEP.ID_Printed        = no
               /* T-MSMADEP.ExtDepRel         = STRING(T-GRPDEP.Rel)*/
                T-MSMADEP.Cancelled         = IF T-GRPDEP.T_DEL = "YES" THEN YES ELSE NO
                T-MSMADEP.StatusDate        = LD_INC
                T-MSMADEP.NetPremium        = 0
                T-MSMADEP.OPCode            = ""
                T-MSMADEP.OPPremium         = 0
                T-MSMADEP.OCClass           = "1"
                T-MSMADEP.NetPremDec        = 0
               /* T-MSMADEP.IPPremDec         = 0*/
                T-MSMADEP.OPPremDec         = 0
              /*  T-MSMADEP.IP-RIPrem         = 0*/
                T-MSMADEP.IsCovered         = YES
              /*  T-MSMADEP.GuarRenew         = NO
                T-MSMADEP.OPCList           = ""
                T-MSMADEP.OPDList           = "" 
                T-MSMADEP.OPPList           = ""
                T-MSMADEP.OPSList           = ""
                T-MSMADEP.OPRList           = ""*/
                T-MSMADEP.InsNotes          = ""
              /*  T-MSMADEP.Continuity        = NO
                T-MSMADEP.IPSumT-INSURED      = 0 */
                T-MSMADEP.DepName           = IF T-MSMADEP.Pin = 0 THEN 
                                               T-GRPDEP.T_FIRSTNAME + "|" + T-GRPDEP.T_FATHER + "|" +
                                                    T-GRPDEP.T_FAMILY + "||" 
                                               ELSE "||||".
        T-GRPDEP.T_CERT = STRING(LI_CERT).                                    
        FIND T-INSURED WHERE T-INSURED.Product   = "_GR"
                         AND T-INSURED.Policy_No = LI_SER
                         AND T-INSURED.PIN       = T-MSMADEP.PIN
                     NO-LOCK NO-ERROR.
        IF NOT AVAILABLE T-INSURED THEN DO:
           CREATE T-INSURED.
           ASSIGN T-INSURED.Product   = "_GR"
                  T-INSURED.Policy_No = LI_SER 
                  T-INSURED.PIN       = T-MSMADEP.PIN
                  T-INSURED.CertNo    = T-MSMADEP.CertNo
                  T-INSURED.Dep_no    = T-MSMADEP.Dep_No
                  T-INSURED.InsStatus = "1".
        END.
END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTDataBaseXX Main-Frame 
PROCEDURE CreateTDataBaseXX :
/*/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
LI_ERR = 0. 
DO WITH FRAME MAIN-FRAME:
li_ImpNbr:screen-value = "".
FOR EACH T-GRPDEP : 
    li_ImpNbr:screen-value = string(T_ISERIAL).
    ASSIGN T-GRPDEP.FIRSTNAME = REPLACE(T-GRPDEP.FIRSTNAME,"""","'")
           T-GRPDEP.FATHER    = REPLACE(T-GRPDEP.FATHER,"""","'")
           T-GRPDEP.FAMILY    = REPLACE(T-GRPDEP.FAMILY,"""","'").
    ASSIGN LC_BNFLIST = ""
           LC_SILIST  = ""
           LC_SPACLIST = ""
           LC_PRLIST = "".
    FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial =  POLCOM.Proposal  NO-LOCK:
        ASSIGN  LC_BNFLIST   = LC_BNFLIST + "," + GRPCVR.GCV_BnfID + GRPCVR.GCV_OptID
                LC_SPACLIST  = LC_SPACLIST  + ",".
        ASSIGN  LC_SILIST = LC_SILIST  + "," + "0"   
                LC_PRLIST = LC_PRLIST  + "," + "0".
    END.
    ASSIGN LC_BNFLIST   = SUBSTR(LC_BNFLIST,2)
           LC_SILIST    = SUBSTR(LC_SILIST,2)
           LC_SPACLIST  = SUBSTR(LC_SPACLIST,2)
           LC_PRLIST    = SUBSTR(LC_PRLIST,2)
           LC_CLASS     = T-GRPDEP.CLASS. 
    LD_INC    = DATE(INT(ENTRY(1,T-GRPDEP.inception,"/")),
                     INT(ENTRY(2,T-GRPDEP.inception,"/")),
                     INT(ENTRY(3,T-GRPDEP.inception,"/")) + 2000).
    IF  INT(T-GRPDEP.DepNo) = 1 THEN DO:
        LC_categ = T-GRPDEP.T_categ.
        FIND GRPKTG WHERE GRPKTG.Grp_SerNO =  POLCOM.Proposal  
                      AND GRPKTG.Grp_Ktg   = LC_CATEG NO-LOCK NO-ERROR.
        IF NOT AVAILABLE GRPKTG THEN DO:
           MESSAGE "NO GRPKTG WAS FOUND " + LC_CATEG
           VIEW-AS ALERT-BOX ERROR.
           LI_ERR = LI_ERR + 1.
           RETURN "ERROR".
        END.
        ASSIGN LI_SPOUSE = 0
               LI_CHILD  = 0
               LI_PARENT = 0
               LI_OTHER  = 0.
            ASSIGN LI_CERT   = LI_CERT + 1.
            CREATE T-GRPMBR.
            ASSIGN T-GRPMBR.Grp_SerNo       = POLCOM.Proposal
                   T-GRPMBR.Grp_CertNo      = LI_CERT /*T-GRPDEP.CERT*/
                   T-GRPMBR.Sub_Group       = T-GRPDEP.T_SUBGRP
                   T-GRPMBR.Grp_Ktg         = LC_CATEG
                   T-GRPMBR.Grp_EmpID       = ""
                   T-GRPMBR.RecType         = "0" /*OLD*/  /*"1" new*/ 
                   T-GRPMBR.PIN             = T-GRPDEP.T_IMSpin
                   T-GRPMBR.Gender          = T-GRPDEP.gender
                   T-GRPMBR.Marital         = "U"
                   T-GRPMBR.DOB_Day         = INT(T-GRPDEP.T_DOBdd)
                   T-GRPMBR.DOB_Month       = INT(T-GRPDEP.T_DOBmm)
                   T-GRPMBR.DOB_YeaR        = INT(T-GRPDEP.T_DOByy)
                   T-GRPMBR.Entry_Date      = LD_INC.
            RUN ComputeAge (T-GRPMBR.DOB_Day,
                            T-GRPMBR.DOB_Month,
                            T-GRPMBR.DOB_Year,
                            GROUPS.AgeMode,
                            T-GRPMBR.Entry_Date,
                            OUTPUT LI_Work).
            ASSIGN T-GRPMBR.Age = (IF LI_Work = 0 THEN 1 ELSE LI_Work)
                   T-GRPMBR.SCY_Salary      = 0
                   T-GRPMBR.PCY_Salary      = 0
                   T-GRPMBR.BSI             = 0
                   T-GRPMBR.AddDthBSI       = 0 /*DEC(T-GRPDEP.T_AddSI)*/
                   T-GRPMBR.Major_Bnf[1]    = IF LL_LIFE THEN YES ELSE NO
                   T-GRPMBR.Major_Bnf[2]    = IF LL_ACCIDENT THEN YES ELSE NO
                   T-GRPMBR.Major_Bnf[6]    = IF LL_MEDICAL  THEN YES ELSE NO 
                   T-GRPMBR.BnfList         = LC_BNFLIST
                   T-GRPMBR.BnfCurAdjList   = LC_SPACLIST
                   T-GRPMBR.BnfFxdAdjFlag   = LC_SPACLIST
                   T-GRPMBR.BnfSIList       = LC_SILIST
                   T-GRPMBR.BnfFCSIList     = LC_SPACLIST
                   T-GRPMBR.BnfRatesList    = LC_SPACLIST
                   T-GRPMBR.BnfFCRatList    = LC_SPACLIST
                   T-GRPMBR.BnfPrmList      = LC_PRLIST
                  /* T-GRPMBR.BnfGrossList    = LC_SPACLIST*/
                   T-GRPMBR.BnfSubTypes     = LC_SPACLIST
                   T-GRPMBR.BnfSubValue     = LC_SPACLIST 
                   T-GRPMBR.ManualBnf       = no
                   T-GRPMBR.BnfDepPrem      = ""
                   T-GRPMBR.ID_Printed      = no
                   T-GRPMBR.Last_Modified   = ?
                   T-GRPMBR.Cancelled       = NO
                   T-GRPMBR.Status_Date     = LD_INC
                   T-GRPMBR.UW_Requir       = ""
                   T-GRPMBR.UW_Received     = ""
                   T-GRPMBR.MbrName         = (IF T-GRPMBR.PIN = 0 THEN 
                                                T-GRPDEP.FIRSTNAME + "|" + T-GRPDEP.FATHER + "|" +
                                                T-GRPDEP.FAMILY + "||" 
                                            ELSE "||||"). 
          ASSIGN   T-GRPMBR.Grp_Serial      = POLCOM.Proposal
                   T-GRPMBR.IP_Class        = T-GRPDEP.T_CATEG /*LC_CLASS*/
                   T-GRPMBR.IP_CNSS         = NO /*IF T-GRPDEP.T_NSSF = "Y" THEN yes ELSE no*/
                   T-GRPMBR.OP_Cover        = "1" /*OP W/O SS*/
                   T-GRPMBR.OPCode          = ""
                   T-GRPMBR.ColPrmList      = ""
                   T-GRPMBR.AnnPremium      = 0
                   T-GRPMBR.EmpShare        = 0
                   T-GRPMBR.MbrStatus       = "" 
                   T-GRPMBR.BnfPrmAdjList   = ""
                   T-GRPMBR.MbrNotes        = ""
                   T-GRPMBR.AFCUseAvgRate   = no
                   T-GRPMBR.RIData          = ""
                   T-GRPMBR.BnfCurAdjList   = ""
                   T-GRPMBR.BnfFxdAdjFlag   = ""
                   T-GRPMBR.PCY_DeclSalary  = 0.
                /*   T-GRPMBR.PayerPIN        = T-GRPMBR.PIN
                   T-GRPMBR.EShareList      = ""
                   T-GRPMBR.RecSeq          = 0.*/ 
    END.    
  /*  IF int(T-GRPDEP.DepNo) > 0 THEN DO:
       FIND B-TGRPMBR WHERE B-TGRPMBR.grp_serno = LI_SER
                       AND B-TGRPMBR.GRP_CERTNO = /*T-GRPDEP.CERT*/ LI_CERT  NO-ERROR.
        IF NOT AVAILABLE B-TGRPMBR THEN DO:
          MESSAGE "NO B-TGRPMBR WAS FOUND FOR SERIAL " LI_SER "CERT = " /*T-GRPDEP.CERT*/ LI_CERT  
              VIEW-AS ALERT-BOX ERROR.
          li_err = li_err + 1.        
          RETURN "ERROR".
        END.
       B-TGRPMBR.Marital  = "M".
    END. */  
    CREATE  T-MSMADEP.
    ASSIGN  T-MSMADEP.Product           = "_GR"
            T-MSMADEP.Policy_no         = POLCOM.Proposal 
            T-MSMADEP.CertNo            = LI_CERT /*T-GRPDEP.CERT*/
            T-MSMADEP.Dep_No            = T-GRPDEP.DepNo - 1  
            T-MSMADEP.RecType           = "0"
            T-MSMADEP.Pin               = T-GRPDEP.T_IMSpin
            T-MSMADEP.Gender            = T-GRPDEP.gender
            T-MSMADEP.DOB_Day           = INT(T-GRPDEP.T_DOBdd)
            T-MSMADEP.DOB_Month         = INT(T-GRPDEP.T_DOBmm)
            T-MSMADEP.DOB_YeaR          = INT(T-GRPDEP.T_DOByy)
            T-MSMADEP.EntryDate         = LD_INC. 
    RUN ComputeAge (T-MSMADEP.DOB_Day,
                            T-MSMADEP.DOB_Month,
                            T-MSMADEP.DOB_Year,
                            GROUPS.AgeMode,
                            T-MSMADEP.EntryDate,
                            OUTPUT LI_Work).
    ASSIGN  T-MSMADEP.Age = (IF LI_Work = 0 THEN 1 ELSE LI_Work)
            T-MSMADEP.DepRelation       = T-GRPDEP.T_Rel
/*            T-MSMADEP.JoinDate          = LD_INC*/
            T-MSMADEP.Last_Modified     = ?
            T-MSMADEP.IP_Class          = T-GRPDEP.T_CATEG /*LC_CLASS*/
            T-MSMADEP.IP_CNSS           = NO /*IF T-GRPDEP.T_NSSF = "Y" THEN yes ELSE no*/
            T-MSMADEP.OP_Cover          = "1" /*OP W/O SS*/
            T-MSMADEP.Exclusions        = ""
            T-MSMADEP.ID_Printed        = no
/*            T-MSMADEP.ExtDepRel         = STRING(T-GRPDEP.Rel)*/
            T-MSMADEP.Cancelled         = IF T-GRPDEP.oper-code = "CAN" THEN YES ELSE NO
            T-MSMADEP.StatusDate        = LD_INC
            T-MSMADEP.NetPremium        = 0
            T-MSMADEP.OPCode            = ""
            T-MSMADEP.OPPremium         = 0
            T-MSMADEP.OCClass           = "1"
            T-MSMADEP.NetPremDec        = 0
          /*  T-MSMADEP.IPPremDec         = 0*/
            T-MSMADEP.OPPremDec         = 0
          /*  T-MSMADEP.IP-RIPrem         = 0*/
            T-MSMADEP.IsCovered         = YES
          /*  T-MSMADEP.GuarRenew         = NO
            T-MSMADEP.OPCList           = "" 
            T-MSMADEP.OPDList           = ""
            T-MSMADEP.OPPList           = ""
            T-MSMADEP.OPSList           = ""
            T-MSMADEP.OPRList           = ""
            T-MSMADEP.InsNotes          = ""
            T-MSMADEP.Continuity        = NO
            T-MSMADEP.IPSumINSURED      = 0*/
            T-MSMADEP.DepName           = IF T-MSMADEP.Pin = 0 THEN 
                                           T-GRPDEP.FIRSTNAME + "|" + T-GRPDEP.FATHER + "|" +
                                                T-GRPDEP.FAMILY + "||" 
                                           ELSE "||||".
    FIND T-INSURED WHERE T-INSURED.Product   = "_GR"
                     AND T-INSURED.Policy_No = LI_SER
                     AND T-INSURED.PIN       = T-MSMADEP.PIN
                 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-INSURED THEN DO:
       CREATE T-INSURED.
       ASSIGN T-INSURED.Product   = "_GR"
              T-INSURED.Policy_No = LI_SER 
              T-INSURED.PIN       = T-MSMADEP.PIN
              T-INSURED.CertNo    = T-MSMADEP.CertNo
              T-INSURED.Dep_no    = T-MSMADEP.Dep_No
              T-INSURED.InsStatus = "1".
    END.

/*    IF T-MSMADEP.Dep_No <> 0 THEN
       RUN CreateTRelations (T-MSMADEP.PIN, T-GRPMBR.PIN, T-MSMADEP.DepRelation, T-MSMADEP.CertNo, T-MSMADEP.Dep_No).*/
    IF RETURN-VALUE <> ""  THEN LI_ERR = LI_ERR + 1.
END. /*for each*/
END.
RUN SetCateg.
OUTPUT CLOSE.
RETURN "".*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTRelations Main-Frame 
PROCEDURE CreateTRelations :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_PIN      AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_Parent   AS INT   NO-UNDO.
DEF INPUT PARAMETER PC_Relation AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_CertNo   AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_DepNo    AS INT   NO-UNDO.

DEF VAR LC_Notes                AS CHAR  NO-UNDO.

DO TRANSACTION
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   ASSIGN LI_Work = INTEGER(PC_Relation).
   /* MSMADED       DESCRIPTION     T-RELATIONS   DESCRIPTION
      -------       -----------     ---------   -----------
         1          Spouse              S       Spouse
         2          Child               C       Child
         3          Parent              P       Parent
         4          Other               F       Family Member
   */
   
   FIND T-RELATIONS WHERE T-RELATIONS.PIN    = PI_PIN
                    AND T-RELATIONS.To_PIN = PI_Parent NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-RELATIONS THEN DO:
      CREATE T-RELATIONS.
      ASSIGN T-RELATIONS.PIN      = PI_PIN
             T-RELATIONS.To_PIN   = PI_Parent
             T-RELATIONS.Relation = ENTRY(LI_Work, "S,C,P,F")
          /*   LC_Notes           = "Cert# " + TRIM(STRING(PI_CertNo,">>>>>9")) + 
                                  "Dep# "  + TRIM(STRING(PI_DepNo,">9")) */
             T-RELATIONS.Notes    = "".
   END. 
   FIND T-RELATIONS WHERE T-RELATIONS.PIN    = PI_Parent
                    AND T-RELATIONS.To_PIN = PI_PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-RELATIONS THEN DO:
      CREATE T-RELATIONS.
      ASSIGN T-RELATIONS.PIN      = PI_Parent
             T-RELATIONS.To_PIN   = PI_PIN
             T-RELATIONS.Relation = ENTRY(LI_Work, "S,P,C,F")
           /*  LC_Notes           = "Cert# " + TRIM(STRING(PI_CertNo,">>>>>9")) + 
                                  "Dep# "  + TRIM(STRING(PI_DepNo,">9"))*/
             T-RELATIONS.Notes    = "".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelTables Main-Frame 
PROCEDURE DelTables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH GRPMBR WHERE GRPMBR.GRP_SERNO = LI_SER :
    DELETE GRPMBR.
END.
FOR EACH MSMADEP WHERE MSMADEP.PRODUCT = "_GR"
                   AND MSMADEP.POLICY_NO = LI_SER:
    DELETE MSMADEP.
END.
FOR EACH INSURED WHERE INSURED.Product   = "_GR"
                   AND INSURED.Policy_No = LI_SER:
    DELETE INSURED.
END.                   
FOR EACH PERFORID WHERE PERFORID.SourcePIN = GROUPS.PIN:
    FIND PERSONS WHERE PERSONS.PIN = PERFORID.PIN NO-ERROR.
    IF AVAILABLE PERSONS THEN DELETE PERSONS.
    FOR EACH RELATIONS WHERE RELATIONS.PIN = PERFORID.PIN:
        DELETE RELATIONS.
    END.
    FOR EACH RELATIONS WHERE RELATIONS.TO_PIN = PERFORID.PIN:
        DELETE RELATIONS.
    END.
    DELETE PERFORID.
END.
FOR EACH T-GRPDEP:
    DELETE T-GRPDEP.
END. 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Main-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Frame _DEFAULT-ENABLE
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
  DISPLAY LL_Err LL_Life LL_medical LL_Accident LC_ErrDesc LI_SER LC_GRPID 
          cMessage li_ImpNbr 
      WITH FRAME Main-Frame.
  ENABLE RECT-5 RECT-2 RECT-3 B_Cancel B_PINS BRW-GRP LC_ErrDesc LC_GRPID 
         li_ImpNbr 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill-TempTables Main-Frame 
PROCEDURE Fill-TempTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
LC_OUTPUT = "C:\IMS\GRPErrLoad.txt".
Output to c:\IMS\GRPErrLoad.txt.
DO WITH FRAME MAIN-FRAME:
    IF LL_ACCIDENT THEN LC_PROD = "GRA". 
    IF LL_LIFE     THEN LC_PROD = "GRL". 
    IF LL_MEDICAL  THEN LC_PROD = "GRH". 
    INPUT FROM VALUE(LC_FILENAME). 
    MESSAGE LC_FILENAME.
    REPEAT:
        CREATE T-GRPDEP.
        IMPORT DELIMITER "," T-GRPDEP.                    
        ASSIGN ctr = ctr + 1
               T-GRPDEP.T_iSERIAL = ctr
               T-GRPDEP.T_National = "422"
               T-GRPDEP.T_DOBdd   = SUBSTR(T_DOB,1,2)
               T-GRPDEP.T_DOBmm   = SUBSTR(T_DOB,3,2)
               T-GRPDEP.T_DOByy   = SUBSTR(T_DOB,5,2)
               T-GRPDEP.T_DOByy = STRING(INT(T-GRPDEP.T_DOByy) + 1900).
        if int(t-grpdEP.T_DOByy) < 1904 then do:  
               T-GRPDEP.T_DOByy = STRING(INT(SUBSTR(T_DOB,5,2)) + 2000).
        end.       
        IF T-GRPDEP.T_Depno <> "00" THEN DO:

           T-GRPDEP.T_EntryDate = T_OLDENTRYDATE. 
        END.
        ELSE DO:
              IMON = INT(SUBSTR(T-GRPDEP.T_StartDate,1,2)).
              IYEAR = INT(SUBSTR(T-GRPDEP.T_StartDate,3,2)) + 1900.
              if IYEAR < 1904 then do:  
                     IYEAR = INT(SUBSTR(T-GRPDEP.T_StartDate,3,2)) + 2000.
              end.       
              T-GRPDEP.T_EntryDate  = DATE(IMON,01,IYEAR).
              T_OLDENTRYDATE = T-GRPDEP.T_EntryDate. 
              MESSAGE "ENTRY DATE FOR EMPID" T_EMPID T_ENTRYDATE. 
        END.      
        IMON = INT(SUBSTR(T-GRPDEP.T_EndorsDate,1,2)).
        IF IMON > 0 THEN DO:        
           IYEAR = INT(SUBSTR(T-GRPDEP.T_EndorsDate,3,2)) + 1900.
           if IYEAR < 1904 then do:  
               IYEAR = INT(SUBSTR(T-GRPDEP.T_ENDORSDate,3,2)) + 2000.
           end.       
           T-GRPDEP.T_LastMDate = DATE(IMON,01,IYEAR).
        END.
        ELSE DO:
           T-GRPDEP.T_LastMDate = ?.
        END.   
        MESSAGE "LAST DATE FOR EMPID" T_EMPID T_LASTMDATE.
      
        IF T_Categ <= "C" THEN T-GRPDEP.T_Nssf    = "YES".
                          ELSE T-GRPDEP.T_Nssf    = "NO".
        IF T-GRPDEP.T_Depno = "00" THEN DO:            I = NUM-ENTRIES(T_InsurName,",").
           IF I > 1 THEN DO:
           ASSIGN T-GRPDEP.T_FirstName = TRIM(ENTRY(2,T_InsurName,","))
                  T-GRPDEP.T_Family    = TRIM(ENTRY(1,T_InsurName,","))
                  LC_FAMILY            = T-GRPDEP.T_Family.
           END.
           ELSE DO:
           ASSIGN T-GRPDEP.T_FirstName = TRIM(ENTRY(2,T_InsurName," "))
                  T-GRPDEP.T_Family    = TRIM(ENTRY(1,T_InsurName," "))
                  LC_FAMILY            = T-GRPDEP.T_Family.
           END.       
           ASSIGN LC_CLASS = T-GRPDEP.T_CATEG
                  LC_DEL   = T-GRPDEP.T_Del. 
        END.
        ELSE DO:
           ASSIGN T-GRPDEP.T_Family    = LC_FAMILY
                  T-GRPDEP.T_CATEG     = LC_CLASS
                  T-GRPDEP.T_FirstName = TRIM(T-GRPDEP.T_DEPNAME).
           IF LC_DEL <> "" /* Either out or dead MAIN INSURED */ THEN DO:
              T-GRPDEP.T_Del = LC_DEL. /* ALL DEPENDENTS MUST BE OUT */
           END. 
        END.
        T-GRPDEP.T_Del = (IF T-GRPDEP.T_Del <> "" THEN "YES" ELSE "NO").                
        ASSIGN T-GRPDEP.T_EmpId  = T-GRPDEP.T_Cert
               T-GRPDEP.T_IMSPIN = 0
               li_ImpNbr:screen-value = string(int(li_ImpNbr:screen-value) + 1).
        CASE TRIM(T-GRPDEP.T_Rel):
           WHEN ""   THEN T-GRPDEP.T_Rel = "0". /*SELF */
           WHEN "W"  THEN T-GRPDEP.T_Rel = "1". /*SPOUSE*/
           WHEN "C"  THEN T-GRPDEP.T_Rel = "2". /*CHILD*/
           WHEN "F"  THEN T-GRPDEP.T_Rel = "3". 
           WHEN "M"  THEN T-GRPDEP.T_Rel = "3". /*PARENTS*/
            OTHERWISE T-GRPDEP.T_REL = "4". /*OTHER*/
        END CASE.
    END.
    INPUT CLOSE.
    
    FIND Polcom WHERE Polcom.REC_TYPE  = "1"
                      AND Polcom.PRODUCT   = LC_PROD
                      AND Polcom.Proposal  = li_ser
                    NO-LOCK NO-ERROR.
    IF NOT AVAILABLE Polcom THEN DO:
        FIND Polcom WHERE Polcom.REC_TYPE  = "0"
                          AND Polcom.PRODUCT   = LC_PROD
                          AND Polcom.Proposal = li_ser
                        NO-LOCK NO-ERROR.
        IF NOT AVAILABLE Polcom THEN DO:
           MESSAGE "Scheme Is not Related To Any Policy!" SKIP
                   "Make the Neccessary, then Repeat." 
                  VIEW-AS ALERT-BOX ERROR.
           RETURN "ERROR".
        END.  
    END. 
    FOR EACH T-GRPDEP WHERE T-GRPDEP.T_iSERIAL = 0
                         OR T-GRPDEP.T_Del = "YES":
        DELETE T-GRPDEP.
    END.
 /*   FOR EACH T-GRPDEP BREAK BY T-GRPDEP.T_EmpId
                            BY T-GRPDEP.T_Rel:
        IF FIRST-OF(T-GRPDEP.T_EmpId) THEN DO:
            ASSIGN LI_DEPNO = 0.
        END.
        ELSE DO:
            LI_DEPNO = LI_DEPNO + 1. 
        END.
        T-GRPDEP.T_DEPNO = STRING(LI_DEPNO).
    END.*/  
OUTPUT CLOSE.
    OUTPUT TO  "C:\IMS\GroupData.TXT".
    FOR EACH T-GRPDEP  NO-LOCK:
        EXPORT T-GRPDEP.
    END.    
    OUTPUT CLOSE.
    RETURN "".
END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCode Main-Frame 
PROCEDURE GetCode :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER P_Table    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER P_CODE     AS CHAR NO-UNDO.
FIND CODES WHERE CODES.Tbl_Name = P_Table
             AND CODES.Code  = P_CODE NO-LOCK NO-ERROR.

IF NOT AVAILABLE CODES THEN DO:
   RETURN "ERROR".
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetfileName Main-Frame 
PROCEDURE GetfileName :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR DirName    AS CHAR       NO-UNDO. 
DEF VAR OK_Pressed AS LOG        NO-UNDO.
def var lc_file as char.   
   ASSIGN DirName  = "d:\groups"
          iFileName = GROUPS.Group_ID + "-IMS2".
   
   DO WHILE True:
      SYSTEM-DIALOG GET-FILE iFileName
                    TITLE   "Select File to Import..."
                    FILTERS "TXT" "*.CSV" 
                    DEFAULT-EXTENSION "*.CSV"
                     INITIAL-DIR DirName
                       RETURN-TO-START-DIR 
                   /* ASK-OVERWRITE*/
                    /*SAVE-AS*/
                    UPDATE OK_Pressed
                 IN WINDOW ACTIVE-WINDOW.
      IF OK_Pressed THEN DO:
         OS-COPY VALUE(LC_File) Value(iFileName).
         LEAVE.
      END.
      ELSE RETURN "ERROR".
   END.
   RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetCateg Main-Frame 
PROCEDURE SetCateg :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_Salary        AS DEC  NO-UNDO.
DEF VAR LI_Multiples     AS INT  NO-UNDO.
DEF VAR LC_IPlan         AS CHAR NO-UNDO.
DEF VAR LC_work          AS CHAR NO-UNDO.
DEF VAR LC_OPlan         AS CHAR NO-UNDO.
DEF VAR i                AS INT  NO-UNDO.
DEF VAR LL_OK AS LOG NO-UNDO.
DEF VAR cRecType AS CHAR NO-UNDO.
cRecType = "1".
FOR EACH GRPKTG WHERE ims.GRPKTG.Grp_SerNO =  ims.POLCOM.Proposal NO-LOCK:  
 FOR EACH GRPMBR WHERE GRPMBR.Grp_SerNo = GRPKTG.Grp_SerNo 
                   AND GRPMBR.Grp_Ktg   = GRPKTG.Grp_Ktg
                   AND GRPMBR.RecType   = cRecType:
   ASSIGN LD_Salary = 0.
   IF INDEX("SM", GRPKTG.BSI_Formula) > 0 THEN DO:
      CASE GROUPS.Sal_Data:
           WHEN "01" THEN            /* Annual Salary */
             ASSIGN LD_Salary = ROUND(GRPMBR.PCY_Salary / GROUPS.Nbr_AnnSal + .49, 0).
           WHEN "12" THEN            /* Monthly Salary */
             ASSIGN LD_Salary = GRPMBR.PCY_Salary.
      END CASE. 
   END.

   CASE GRPKTG.BSI_Formula:
      WHEN "S" THEN DO:
           ASSIGN GRPMBR.BSI = MAX(MIN(LD_Salary * GRPKTG.Max_Multiple,
                                       GRPKTG.Max_BSI),
                                   GRPKTG.Min_BSI).
       END.
      WHEN "M" THEN DO:
           ASSIGN LI_Multiples = MIN(GRPKTG.Multiple_Sal[1] + 
                                     (GRPKTG.Multiple_Sal[2] * GRPMBR.Nbr_Spouse) +
                                     (GRPKTG.Multiple_Sal[3] * GRPMBR.Nbr_Child),
                                     GRPKTG.Max_Multiple)
                  GRPMBR.BSI = MAX(MIN(LD_Salary * LI_Multiples,
                                       GRPKTG.Max_BSI),
                                   GRPKTG.Min_BSI).
       END.
      WHEN "C" THEN DO:
           ASSIGN GRPMBR.BSI = GRPKTG.Min_BSI.
       END.
   END CASE.

   ASSIGN LC_Work  = STRING(GRPKTG.MTrfSerNo, "99")
          LC_IPlan = SUBSTR(LC_Work,1,1)
          LC_OPlan = SUBSTR(LC_Work,2,1).
   IF GRPKTG.Med_Cover <> "N" AND GRPMBR.Major_Bnf[6] THEN DO:
      ASSIGN GRPMBR.IP_Class = (IF INDEX("BI", GRPKTG.Med_Cover) > 0
                                   THEN GRPKTG.IP_Class[1]
                                   ELSE "")
             GRPMBR.IP_CNSS  = GRPKTG.IP_CNSS[1]
             GRPMBR.OP_Cover = (IF INDEX("BO", GRPKTG.Med_Cover) > 0
                                   THEN (IF GRPKTG.OP_CNSS[1] THEN "0" ELSE "1")
                                   ELSE "2")
             GRPMBR.OPCode   = (IF GRPMBR.OP_Cover = "2" THEN "" ELSE LC_OPlan).
   END.
   ELSE DO:
      ASSIGN GRPMBR.IP_Class = ""
             GRPMBR.IP_CNSS  = no
             GRPMBR.OP_Cover = "2"
             GRPMBR.OPCode   = "".
   END.

   FOR EACH MSMADEP WHERE MSMADEP.Product   = "_GR"
                      AND MSMADEP.Policy_No = GRPMBR.Grp_SerNo
                      AND MSMADEP.CertNo    = GRPMBR.Grp_CertNo
                      AND MSMADEP.RecType   = cRecType:
       ASSIGN i = MINIMUM(INTEGER(MSMADEP.DepRelation) + 1, 4)
              MSMADEP.IP_Class    = (IF INDEX("BI", GRPKTG.Med_Cover) > 0
                                        THEN GRPKTG.IP_Class[i]
                                        ELSE "")
           /* MSMADEP.IP_CNSS     = GRPMBR.IP_CNSS */
              .
       IF MSMADEP.DepRelation = "0" THEN DO:
          ASSIGN MSMADEP.OP_Cover = GRPMBR.OP_Cover
                 MSMADEP.OPCode   = GRPMBR.OPCode.
       END.
       ELSE DO:
          
          IF GRPKTG.OP_CNSS[2] THEN     /* Dependants with O/P */
             ASSIGN /* MSMADEP.OP_Cover = (IF GRPKTG.OP_CNSS[3] /* with SS? */
                                           THEN "0" ELSE "1") */
                    MSMADEP.OPCode   = GRPMBR.OPCode.
          ELSE
             ASSIGN MSMADEP.OP_Cover = "2"
                    MSMADEP.OPCode   = "".
       END.
   END.
   DO i = 1 TO 8:
      IF i = 6 THEN NEXT.
      IF GRPKTG.Bnf_Class[i] = "" THEN
         ASSIGN GRPMBR.Major_Bnf[i] = no.
      ELSE DO:
         ASSIGN GRPMBR.Major_Bnf[i] = yes.
      END.
   END.
 END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetErrors Main-Frame 
PROCEDURE SetErrors :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  ASSIGN  LI_ERR = LI_ERR + 1
          T-GRPDEP.T_Err = T-GRPDEP.T_ERR + 1
          T-GRPDEP.T_ErrList = T-GRPDEP.T_ErrList + CHR(13) + "-" + cMsg.
          T-GRPDEP.T_ErrPrt  = T-GRPDEP.T_ErrPrt + " | " + cMsg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Setframe Main-Frame 
PROCEDURE Setframe :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
Assign LI_SER = PI_SER
       LL_MEDICAL = PL_MEDICAL       
       LL_ACCIDENT = PL_ACCIDENT
       LL_LIFE = PL_LIFE.       
  FIND LAST SYSENV NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN DO:
     MESSAGE "Error No SysEnv was found!"
            view-as alert-box error.
    RETURN.
  END.
  FIND PERSONS WHERE PERSONS.PIN = SYSENV.Co_PIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN DO:
     MESSAGE "Error No CoPin was found On persons!"
            view-as alert-box error.
    RETURN.
  END.
  LC_CONation = PERSONS.Nationality.
  FIND GROUPS WHERE GROUPS.Grp_SerNo = LI_SER NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GROUPS THEN DO:
    cMessage = "Error: No Group was Found !!!".
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    DISABLE  B_IMPORT WITH FRAME MAIN-FRAME.
    RETURN.
  END.
    cMessage = "Importing Group-ID: " + GROUPS.Group_ID.
    LC_GRPID = "  " + GROUPS.Group_ID.
    DISPLAY cMessage  WITH FRAME MAIN-FRAME.
    Enable  B_IMPORT WITH FRAME MAIN-FRAME.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate-Data Main-Frame 
PROCEDURE Validate-Data :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF LL_ACCIDENT THEN LC_PROD = "GRA". 
    IF LL_LIFE     THEN LC_PROD = "GRL". 
    IF LL_MEDICAL  THEN LC_PROD = "GRH". 
    LI_ERR = 0.
    FIND Polcom WHERE Polcom.REC_TYPE  = "0"
                      AND Polcom.PRODUCT   = LC_PROD
                      AND Polcom.Proposal  = li_ser
                    NO-LOCK NO-ERROR.
    IF NOT AVAILABLE Polcom THEN DO:
        FIND Polcom WHERE Polcom.REC_TYPE  = "1"
                          AND Polcom.PRODUCT   = LC_PROD
                          AND Polcom.Proposal = li_ser
                        NO-LOCK NO-ERROR.
        IF NOT AVAILABLE Polcom THEN DO:
           MESSAGE "Scheme Is not Related To Any Policy!" SKIP
                   "Make the Neccessary, then Repeat." 
                  VIEW-AS ALERT-BOX ERROR.
           RETURN "ERROR".
        END.  
    END.
    li_ImpNbr:screen-value = "0".
    FOR EACH T-GRPDEP:
        li_ImpNbr:screen-value = string(int(li_ImpNbr:screen-value) + 1).
        IF INT(T-GRPDEP.T_dobDD) = 1 AND INT(T-GRPDEP.T_dobMM) = 1 THEN DO:
           ASSIGN T-GRPDEP.T_dobDD = "0"
                  T-GRPDEP.T_dobMM = "0".
        END.
        IF INT(T-GRPDEP.T_dobYY) = 0 THEN DO:
           cMsg = "Insured's HAS NO DOB ! PIN " + string(T-GRPDEP.T_IMSPIN). 
           RUN SetErrors.  
        END.
    /*    FIND PERSONS WHERE PERSONS.PIN = T-GRPDEP.T_IMSPIN NO-ERROR.
        IF NOT AVAILABLE PERSONS THEN DO:
        /*  cMsg = "IMS Pin Not Exist! " + STRING(T-GRPDEP.T_IMSPIN).
          RUN SetErrors.*/
          NEXT.
        END. 
        IF INT(T-GRPDEP.T_dobDD) <> PERSONS.DOB_Day 
            OR  INT(T-GRPDEP.T_dobMM) <> PERSONS.DOB_Month 
            OR  INT(T-GRPDEP.T_dobYY) <> PERSONS.DOB_Year THEN DO:
            ASSIGN  PERSONS.DOB_DAY   = INT(T-GRPDEP.T_dobDD)
                    PERSONS.DOB_MONTH = INT(T-GRPDEP.T_dobMM)
                    PERSONS.DOB_YEAR  = INT(T-GRPDEP.T_dobYY).
         /*   cMsg = "Insured's DOB <> PERSON'S DOB! PIN " + string(T-GRPDEP.T_IMSPIN) + " DOB: " +
                  ENTRY(1,T-GRPDEP.T_DOB," ") + " " + STRING(PERSONS.DOB_DAY) + "/" + 
                  STRING(PERSONS.DOB_MONTH) + "/" + 
                  STRING(PERSONS.DOB_YEAR) + " ".
           RUN SetErrors.  */
        END.
        
        IF T-GRPDEP.gender <> PERSONS.GENDER THEN DO:
           ASSIGN PERSONS.GENDER = T-GRPDEP.gender.
           /*cMsg = "Insured's Gender <> PERSON'S Gender! " + string(T-GRPDEP.T_IMSPIN) .
           RUN SetErrors. */
        END. 
        FIND B-GRPDEP WHERE B-GRPDEP.T_IMSPIN = T-GRPDEP.T_IMSPIN NO-LOCK NO-ERROR.
        IF NOT AVAILABLE B-GRPDEP THEN DO:
          cMsg = "PERSON Exists More Than Once! " + string(T-GRPDEP.T_IMSPIN).
          RUN SetErrors.
        END. */
        IF INT(T-GRPDEP.T_Depno) = 0 THEN DO:
            FIND GRPKTG WHERE GRPKTG.Grp_SerNo = li_ser
                          AND GRPKTG.Grp_Ktg = T-GRPDEP.T_Categ NO-ERROR.
             IF NOT AVAILABLE GRPKTG THEN DO:
                cMsg = "Invalid Category Code! " + T-GRPDEP.T_Categ.
                RUN SetErrors.
             END.
            FIND GRPSUB WHERE GRPSUB.Grp_SerNo = li_ser
                          AND GRPSUB.Sub_Group = T-GRPDEP.T_SubGrp NO-ERROR.
             IF NOT AVAILABLE GRPSUB THEN DO:
                cMsg = "Invalid SubGrp Code! " + T-GRPDEP.T_SubGrp.
                RUN SetErrors.
             END.
        END.
   /*     IF INT(T-GRPDEP.T_Depno) = 0 AND INT(T-GRPDEP.T_Cert) > 0 THEN DO:
           FIND B-GRPDEP WHERE B-GRPDEP.T_Depno = "00" 
                           AND B-GRPDEP.T_Cert  = T-GRPDEP.T_Cert
                         NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-GRPDEP THEN DO:
              cMsg = "Certificate Nbr.Related to More Than One Member!".
              RUN SetErrors.
           END. 
        END.
        IF INT(T-GRPDEP.T_Depno) = 0 THEN DO:
           FIND B-GRPDEP WHERE B-GRPDEP.T_Depno = T-GRPDEP.T_Depno 
                         NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-GRPDEP THEN DO:
              cMsg = "Employee ID.Related to More Than One Member!".
              RUN SetErrors.
           END. 
        END. */
    END.    
    IF LI_ERR > 0 THEN DO:
       MESSAGE "Imported Data Contains Error(s)" skip(1)
               "Check & Correct, then Repeat the Operation."
               VIEW-AS ALERT-BOX ERROR.
       RETURN "Error".           
    END.
OUTPUT CLOSE.
RETURN "".
END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


