&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------
  File:
  Description:
  Author:
  Created:
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\VoidWin.i}
{incl\GetProg.i}
{TheCompanyName.i}
{incl\dq-lookup.i}

/* Parameters Definitions ---                                           */
&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

DEF VAR LH_DOC          AS HANDLE   NO-UNDO.
DEF VAR LH_ROOT         AS HANDLE   NO-UNDO.
DEF VAR LC_Root         AS CHAR     NO-UNDO.
DEF VAR LI_NBRFiles     AS INT      NO-UNDO.
DEF VAR LI_SERP         AS INT      NO-UNDO.
DEF VAR LC_VALUE        AS CHAR     NO-UNDO.
DEF VAR LI_SRCPIN       AS INT      NO-UNDO.
DEF VAR PC_RETURN       AS CHAR     NO-UNDO.
DEF VAR LC_TYPE         AS CHAR     NO-UNDO.
DEF VAR LC_PRODUCT      AS CHAR     NO-UNDO.
DEF VAR LI_POLNO        AS INT      NO-UNDO.
DEF VAR LI_SERNO        AS INT      NO-UNDO.
DEF VAR LC_PERSONID     AS CHAR     NO-UNDO.
DEF VAR LL_UPDATEPOL    AS LOG      NO-UNDO.
DEF VAR LC_PROGRAM      AS CHAR     NO-UNDO.
DEF VAR LC_COVER        AS CHAR     NO-UNDO.
DEF VAR LI_FIELDNO      AS INT      NO-UNDO.
DEF VAR TEMP_STRNO      AS INT      NO-UNDO.
DEF VAR LC_TblDiffQuery AS CHAR     NO-UNDO. /*tables with different query each */
DEF VAR Li_OldPIN       AS INT      NO-UNDO.
DEF VAR LI_FileSeq      AS INT      NO-UNDO.
DEF VAR Li_LastSeq      AS INT      NO-UNDO.

DEF NEW  SHARED  VAR LC_OriginalStatus AS CHAR NO-UNDO.

DEF VAR PB_NRecords     AS INT      NO-UNDO.
DEF VAR LL_UPDATEATM    AS LOG      NO-UNDO.
DEF VAR LI_DEPNO        AS INT      NO-UNDO. 
DEF VAR LC_PolSpclType  AS CHAR     NO-UNDO.
DEF VAR LI_PolSpclRecno AS INT      NO-UNDO.
DEF VAR Lc_DocDirectory AS CHAR     NO-UNDO.
DEF VAR LI_InsPin       AS INT      NO-UNDO. 
DEF VAR li_PolSernoTemp AS INT      NO-UNDO.

DEF VAR LC_Values       AS CHAR NO-UNDO.
DEF VAR LC_VarFields    AS CHAR NO-UNDO.
DEF VAR LC_Query        AS CHAR NO-UNDO.
DEF VAR lc_Filepath     AS CHAR       NO-UNDO.
DEF VAR li_TrvInsPin    AS INT        NO-UNDO.
DEF VAR LL_PolSpclUserDefined AS LOG  NO-UNDO.
DEF VAR LC_CheckPinTbl  AS CHAR  NO-UNDO.

DEF NEW SHARED VAR lMainFleet  AS LOG  NO-UNDO.
DEF NEW SHARED VAR lFleetMbr   AS LOG  NO-UNDO.
DEF NEW SHARED VAR cFleetMain  AS CHAR NO-UNDO.
DEF NEW SHARED VAR cFleetStr   AS CHAR NO-UNDO.
DEF NEW SHARED VAR iFleetStrNo AS INT  NO-UNDO.

DEFINE NEW SHARED TEMP-TABLE T-PERSONS NO-UNDO LIKE PERSONS
    FIELD PINLIST  AS CHAR
    FIELD NoCreate AS LOGICAL
    FIELD NEWPIN AS CHAR INIT "XX"
    FIELD Dupl   AS LOG
    INDEX NEWPINS NEWPIN
    INDEX WordIdx IS WORD-INDEX Word_Index.

DEFINE NEW SHARED TEMP-TABLE T-ADDRESS      NO-UNDO LIKE ADDRESS .
DEFINE NEW SHARED TEMP-TABLE Temp-RELATIONS NO-UNDO LIKE RELATIONS .

DEFINE  TEMP-TABLE T-ASSOCIATE NO-UNDO
    FIELD T-TYPE    AS CHAR
    FIELD T-SRCpin  AS CHAR
    FIELD T-FROM    AS CHAR
    FIELD T-TO      AS CHAR.
     
DEF TEMP-TABLE T-CrCards LIKE CrCards
      FIELD ToPin   AS INT 
      FIELD ToSeq   AS INT.

DEFINE NEW SHARED TEMP-TABLE T-ERRORS
    FIELD T-PROD   AS CHAR
    FIELD T-POLNO  AS CHAR
    FIELD T-ERROR  AS CHAR.

DEFINE TEMP-TABLE T-TRANS NO-UNDO
    FIELD TR-POLNO AS INT
    FIELD TR-PROD  AS CHAR
    FIELD TR-DESC  AS CHAR
    FIELD TR-STAT  AS CHAR. 

DEF TEMP-TABLE T-File       
    FIELD Type AS CHAR 
    FIELD Name AS CHAR
    FIELD Size AS INT
    INDEX TFile TYPE.

DEF TEMP-TABLE T-Polcom
    FIELD Pol_SerNo     LIKE Polcom.Pol_Serno
    FIELD Product       LIKE Polcom.Product
    FIELD Policy_No     LIKE Polcom.Policy_No
    FIELD PIN           LIKE Polcom.PIN
    FIELD InsPIN        LIKE Polcom.InsPIN
    FIELD Agt_Code      LIKE Polcom.Agt_Code
    FIELD Inception     LIKE Polcom.Inception
    FIELD Expiry        LIKE Polcom.Expiry
    FIELD Net_Premium   LIKE Polcom.Net_Premium
    FIELD Tax           LIKE Polcom.Tax
    FIELD Charges       LIKE Polcom.Charges
    FIELD Fixed_Stamps  LIKE Polcom.Fixed_Stamps
    FIELD Stamps        LIKE Polcom.Stamps
    FIELD Policy_Cost   LIKE Polcom.Policy_Cost
    FIELD Net_Frq       LIKE Polcom.Net_Frq
    FIELD NetFirst      LIKE Polcom.NetFirst
    FIELD TOTAL_Premium LIKE Polcom.TOTAL_Premium
    FIELD Cur_Code      LIKE Polcom.Cur_Code
    INDEX TPolcom Pol_SerNo.

DEF BUFFER S-POLCOM  FOR POLCOM.
DEF BUFFER BFleetPol FOR FleetPol.
     
{incl\IsCompany.i "AROPE"}
    {INSUR\PROD\POS\{&TheCompanyName}\d-function.i}
&else

    {INSUR\PROD\POS\d-function.i}
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Main-Frame
&Scoped-define BROWSE-NAME BR-TRANS

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-TRANS

/* Definitions for BROWSE BR-TRANS                                      */
&Scoped-define FIELDS-IN-QUERY-BR-TRANS T-TRANS.TR-PROD " Prod. Code " T-TRANS.TR-POLNO " Policy # " T-TRANS.TR-DESC " Description " T-TRANS.TR-STAT " Status "   
&Scoped-define ENABLED-FIELDS-IN-QUERY-BR-TRANS   
&Scoped-define SELF-NAME BR-TRANS
&Scoped-define QUERY-STRING-BR-TRANS FOR EACH T-TRANS
&Scoped-define OPEN-QUERY-BR-TRANS OPEN QUERY {&SELF-NAME} FOR EACH T-TRANS.
&Scoped-define TABLES-IN-QUERY-BR-TRANS T-TRANS
&Scoped-define FIRST-TABLE-IN-QUERY-BR-TRANS T-TRANS


/* Definitions for FRAME Main-Frame                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Frame ~
    ~{&OPEN-QUERY-BR-TRANS}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS BR-TRANS btn_cancel 
&Scoped-Define DISPLAYED-OBJECTS xmlfile LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD Custom_Date C-Win 
FUNCTION Custom_Date RETURNS CHARACTER
  ( INPUT pDate AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON btnErrors 
     LABEL "Show Errors" 
     SIZE 14 BY 1.14.

DEFINE BUTTON btn_cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     FGCOLOR 1 .

DEFINE BUTTON btn_Choose 
     LABEL "Choose File" 
     SIZE 14 BY 1.14
     FGCOLOR 1 .

DEFINE BUTTON btn_Load 
     LABEL "Load File" 
     SIZE 14 BY 1.14
     FGCOLOR 1 .

DEFINE BUTTON Btn_Persons 
     LABEL "Persons" 
     SIZE 14 BY 1.14
     FGCOLOR 1 .

DEFINE BUTTON Btn_Proceed 
     LABEL "Proceed" 
     SIZE 14 BY 1.14
     FGCOLOR 1 .

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 98.8 BY 1.14
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE xmlfile AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 67 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-152
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.6 BY 1.91.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BR-TRANS FOR 
      T-TRANS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BR-TRANS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BR-TRANS C-Win _FREEFORM
  QUERY BR-TRANS DISPLAY
      T-TRANS.TR-PROD    LABEL   " Prod. Code  "                             
               FORMAT "X(3)"
T-TRANS.TR-POLNO   LABEL   " Policy #    "                                   
         FORMAT ">>>>>>>9"
T-TRANS.TR-DESC    LABEL   " Description                                     
     "   FORMAT "X(56)"
T-TRANS.TR-STAT    LABEL   " Status    "                                     
         FORMAT "X(10)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 98.2 BY 12.1
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     BR-TRANS AT ROW 5.76 COL 2
     Btn_Persons AT ROW 19.62 COL 21.4
     xmlfile AT ROW 4.05 COL 15.6 COLON-ALIGNED NO-LABEL
     btn_Choose AT ROW 3.95 COL 2.8
     btn_cancel AT ROW 19.62 COL 67.2
     btn_Load AT ROW 3.95 COL 86
     Btn_Proceed AT ROW 19.62 COL 37
     btnErrors AT ROW 19.62 COL 52.2
     LC_Status AT ROW 18.29 COL 1.8 NO-LABEL
     RECT-152 AT ROW 3.62 COL 1.6
     "                                               Point of Sale Import" VIEW-AS TEXT
          SIZE 100.2 BY 2.52 AT ROW 1 COL 1
          FGCOLOR 1 FONT 10
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 100.6 BY 19.95
         FGCOLOR 0 
         DEFAULT-BUTTON btn_cancel CANCEL-BUTTON btn_cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "POSImport"
         HEIGHT             = 20.1
         WIDTH              = 100.4
         MAX-HEIGHT         = 38.48
         MAX-WIDTH          = 230.4
         VIRTUAL-HEIGHT     = 38.48
         VIRTUAL-WIDTH      = 230.4
         MAX-BUTTON         = no
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME Main-Frame
   FRAME-NAME Custom                                                    */
/* BROWSE-TAB BR-TRANS 1 Main-Frame */
/* SETTINGS FOR BUTTON btnErrors IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON btn_Choose IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON btn_Load IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Persons IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Proceed IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME Main-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-152 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN xmlfile IN FRAME Main-Frame
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BR-TRANS
/* Query rebuild information for BROWSE BR-TRANS
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-TRANS.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE BR-TRANS */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* POSImport */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* POSImport */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btnErrors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btnErrors C-Win
ON CHOOSE OF btnErrors IN FRAME Main-Frame /* Show Errors */
DO :
    FIND FIRST T-Errors NO-LOCK NO-ERROR.
    IF AVAIL T-Errors  THEN DO :
        ASSIGN C-Win:VISIBLE = NO.
        RUN insur\Prod\Pos\XMLErrors.w.
        ASSIGN C-Win:VISIBLE = YES.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn_cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn_cancel C-Win
ON CHOOSE OF btn_cancel IN FRAME Main-Frame /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn_Choose
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn_Choose C-Win
ON CHOOSE OF btn_Choose IN FRAME Main-Frame /* Choose File */
DO:
RUN CHOOSE_File.
IF xmlfile <> "" THEN
ASSIGN Btn_Choose:SENSITIVE = FALSE
        Btn_Load:SENSITIVE   = TRUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btn_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btn_Load C-Win
ON CHOOSE OF btn_Load IN FRAME Main-Frame /* Load File */
DO:
  
  IF Xmlfile <> ""  THEN DO:
  RUN LOAD_File.
    IF RETURN-VALUE <> "" THEN  RETURN "Error".  
    ASSIGN Btn_Load:SENSITIVE    = NO
           Btn_Persons:SENSITIVE = TRUE.
  END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Persons
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Persons C-Win
ON CHOOSE OF Btn_Persons IN FRAME Main-Frame /* Persons */
DO:
  LC_Root = "ROOT". 
  
    FOR EACH T-File WHERE T-File.Type = "Clients" NO-LOCK :
        CREATE X-DOCUMENT LH_DOC.
        CREATE X-NODEREF  LH_ROOT.
        
        LH_DOC:LOAD("FILE",T-File.Name,FALSE).
        LH_DOC:GET-DOCUMENT-ELEMENT(LH_ROOT).
        FILE-INFO:FILE-NAME = T-File.NAME.
        IF FILE-INFO:FILE-SIZE <> T-File.SIZE THEN DO:
            MESSAGE "Error in File Size ".
            RETURN "Error".
        END.
        
        IF Li_SrcPin = 0 THEN DO:
            RUN Persons_Trn("SOURCE").
            IF RETURN-VALUE <> "" THEN RETURN "ERROR-PERSONS-TRN".
        END.
        RUN Persons_Trn("clients").
        IF RETURN-VALUE <> ""  THEN 
            RETURN RETURN-VALUE.
        
        DELETE OBJECT Lh_Doc.
        DELETE OBJECT Lh_Root.
    END.
    RUN CHOOSE_Persons.
    ASSIGN Btn_Persons:SENSITIVE = NO
           BTN_PROCEED:SENSITIVE = TRUE.


END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Proceed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Proceed C-Win
ON CHOOSE OF Btn_Proceed IN FRAME Main-Frame /* Proceed */
DO:
    DEF VAR LC_to AS CHAR NO-UNDO.
    DEF VAR LC_Path AS CHAR NO-UNDO.
    ASSIGN btn_proceed:SENSITIVE = FALSE
           Btn_Cancel:SENSITIVE  = FALSE.
    RUN SetProgressBar(0).
    ASSIGN LC_Status:SCREEN-VALUE = "Processing..."
           LC_Path = LC_DocDirectory + "\POS\".
    /***/
    FIND Codes WHERE Codes.Tbl_Name = "_Xml_Sequence" 
                 AND Codes.CODE     = STRING(Li_SrcPin) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAIL Codes  THEN DO:
        IF LOCKED Codes  THEN
            MESSAGE "Codes Record is Locked by another User !" SKIP(1)
                    "Please Try Later" 
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.

    ASSIGN Codes.Eng_full = STRING(Li_FileSeq) .
    FIND CURRENT Codes NO-LOCK NO-ERROR. 
    /***/

    FOR EACH Codes WHERE Codes.Tbl_Name = "_POS-TBLINDEX" NO-LOCK:
        IF Codes.Eng_Short <> "Pin" THEN NEXT.
        ASSIGN LC_CheckPinTbl = LC_CheckPinTbl + "," + Codes.CODE.
    END.
    IF LC_CheckPinTbl = "" THEN DO:
        MESSAGE "Setup Error Check Pin List Table is Empty "  SKIP
                "Please Contact your Administrator. "
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    ASSIGN LC_CheckPinTbl = SUBSTRING(LC_CheckPinTbl,2).

    CREATE X-DOCUMENT LH_DOC.
    CREATE X-NODEREF  LH_ROOT.
    FOR EACH T-File WHERE T-File.TYPE  = "Transactions" NO-LOCK :
        LH_DOC:LOAD("FILE",T-File.NAME,FALSE).
        LH_DOC:GET-DOCUMENT-ELEMENT(LH_ROOT).
        FILE-INFO:FILE-NAME = T-File.NAME.
        IF  FILE-INFO:FILE-SIZE <> T-File.SIZE THEN do:
            MESSAGE "Error in File Size ".
            RETURN "Error".
        END.
        RUN PERSONS_TRN("TRANSACTIONS").
    END.
    DELETE OBJECT Lh_Doc.
    DELETE OBJECT Lh_Root.
    FIND FIRST T-ERRORS NO-ERROR.
    IF AVAIL T-ERRORS THEN
        MESSAGE "Errors occured while Proceeding , please check the error file !".

    IF SEARCH(GC_DIR + "EXPORTERRORS.XML") <> ? THEN
       OS-DELETE VALUE(GC_DIR + "EXPORTERRORS.XML").

    OUTPUT TO VALUE(GC_DIR + "EXPORTERRORS.XML").
        MESSAGE "<ERRORS>".
        FOR EACH T-ERRORS:
            MESSAGE "<TRN>".
            MESSAGE T-ERRORS.T-PROD SKIP T-ERRORS.T-POLNO SKIP  T-ERRORS.T-ERROR SKIP .
            MESSAGE "</TRN>".
        END.
        MESSAGE "</ERRORS>".
    OUTPUT CLOSE.

    LC_Status:SCREEN-VALUE = " ".
    ASSIGN Btn_Cancel:SENSITIVE  = TRUE.
    FIND FIRST t-errors NO-LOCK NO-ERROR.
    IF AVAIL T-Errors THEN DO :
        ASSIGN BTNERRORS:SENSITIVE = TRUE
               LC_Status:SCREEN-VALUE = "Please check the Error File".
    END.
    ELSE DO :
        LC_Status:SCREEN-VALUE = "Policies were Successfully issued!".
    END.

    OS-CREATE-DIR VALUE(LC_DocDirectory + "\POS\POS-" + STRING(DAY(TODAY),"99") + "-" + STRING(MONTH(TODAY),"99") + "-" + STRING(YEAR(TODAY),"9999")).
    FOR EACH T-File :
        ASSIGN LC_to = LC_DocDirectory + "\POS\POS-" + STRING(DAY(TODAY),"99") + "-" + STRING(MONTH(TODAY),"99") + "-" + STRING(YEAR(TODAY),"9999") + "\" + entry(NUM-ENTRIES(T-File.Name,"\"),T-File.Name,"\").
        OS-COPY VALUE(T-file.name) /*value(lc_Filepath  + entry(4,T-File.T-Name,"\"))*/ /*VALUE( Lc_DocDirectory + "\pos\" + entry(4,T-File.T-Name,"\"))*/ VALUE(LC_to) .
        IF (LC_Path + ENTRY(4,T-File.Name,"\")) = T-File.Name THEN DO: /*Delete files if under Q:\IMS2DOC\POS\*/
            OS-DELETE VALUE(T-File.Name).
        END.
    END.
    
    ASSIGN LC_to = LC_DocDirectory + "\POS\POS-" + STRING(DAY(TODAY),"99") + "-" + STRING(MONTH(TODAY),"99") + "-" + STRING(YEAR(TODAY),"9999") + "\" + entry(NUM-ENTRIES(xmlFile,"\"),xmlfile,"\").
    OS-COPY VALUE(xmlfile) VALUE(LC_To) .
    /*IF (LC_Path + ENTRY(4,XmlFile,"\")) = XmlFile THEN DO:*/
    IF (LC_Path + entry(NUM-ENTRIES(xmlFile,"\"),xmlfile,"\")) = XMlFile THEN DO:
        OS-DELETE VALUE(XmlFile).
    END.



END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BR-TRANS
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME}
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
/*ON CLOSE OF THIS-PROCEDURE
   RUN disable_UI.*/
ON CLOSE OF THIS-PROCEDURE DO:
    RUN disable_UI.
    &IF DEFINED(UIB_is_Running) EQ 0 &THEN
        RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
        IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
        ELSE RETURN.
    &ENDIF
END.


/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */


MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  RUN SetFrame .
  IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
  FIND SYSENV WHERE SYSENV.Co_No    = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAIL SYSENV  THEN RETURN "ERROR".
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BulkTrans C-Win 
PROCEDURE BulkTrans :
/*------------------------------------------------------------------------------
  Purpose:  READING ALL THE POLICIES AND FILLING THEM IN THE T-TRANS IN ORDER TO DISPLAY IN BROWSE .   
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF VAR LH_CHILD    AS HANDLE NO-UNDO.
DEF VAR LH_GRDCHILD AS HANDLE NO-UNDO.
DEF VAR LH_POLCOM   AS HANDLE NO-UNDO.
DEF VAR LH_POLCHILD AS HANDLE NO-UNDO.
DEF VAR LH_POLVAL   AS HANDLE NO-UNDO.

DEF VAR I           AS INT  NO-UNDO.
DEF VAR J           AS INT  NO-UNDO.
DEF VAR K           AS INT  NO-UNDO.
DEF VAR X           AS INT  NO-UNDO.
DEF VAR LI_TMPNO    AS INT  NO-UNDO.
DEF VAR LC_TMPPROD  AS CHAR NO-UNDO.
DEF VAR LC_TMPDESC  AS CHAR NO-UNDO.
DEF VAR LC_TMPSTAT  AS CHAR NO-UNDO.


CREATE X-NODEREF  LH_CHILD.
CREATE X-NODEREF  LH_GRDCHILD.
CREATE X-NODEREF  LH_POLCOM.
CREATE X-NODEREF  LH_POLCHILD.
CREATE X-NODEREF  LH_POLVAL.

IF LH_ROOT:NAME = "ROOT" THEN DO:
   DO I = 1 TO LH_ROOT:NUM-CHILDREN:
      LH_ROOT:GET-CHILD(LH_CHILD,I).
      IF (LH_ROOT:SUBTYPE = "ELEMENT") AND (LH_CHILD:NAME <> "#text") AND (UPPER(LH_CHILD:NAME) = "TRANSACTIONS") THEN DO:
          DO J = 1 TO LH_CHILD:NUM-CHILDREN:
            LH_CHILD:GET-CHILD(LH_GRDCHILD,J).
            IF (LH_CHILD:SUBTYPE = "ELEMENT") AND (LH_GRDCHILD:NAME <> "#text") AND (UPPER(LH_GRDCHILD:NAME) = "TRANSACTION") THEN DO:
                DO X = 1 TO    LH_GRDCHILD:NUM-CHILDREN:
                    LH_GRDCHILD:GET-CHILD(LH_POLCOM,X).
                   /*LH_GRDCHILD:GET-CHILD(LH_POLCOM,2).*/
                    IF (LH_GRDCHILD:SUBTYPE = "ELEMENT") AND (LH_POLCOM:NAME <> "#text") AND (UPPER(LH_POLCOM:NAME) = "POLCOM") THEN DO:
                        ASSIGN LI_TMPNO   = 0
                               LC_TMPPROD = ""
                               LC_TMPDESC = ""
                               LC_TMPSTAT = "".
                        DO K = 1 TO LH_POLCOM:NUM-CHILDREN:
                           LH_POLCOM:GET-CHILD(LH_POLCHILD,K).
                           IF (LH_POLCOM:SUBTYPE = "ELEMENT") AND (LH_POLCHILD:NAME <> "#text") THEN DO:
                               IF (UPPER(LH_POLCHILD:NAME) = "POLICY_NO") AND (LH_POLCHILD:NUM-CHILDREN > 0) THEN DO:
                                   LH_POLCHILD:GET-CHILD(LH_POLVAL,1).
                                   LI_TMPNO = INT(TRIM(LH_POLVAL:NODE-VALUE)).
                               END.
                               IF (UPPER(LH_POLCHILD:NAME) = "PRODUCT") AND (LH_POLCHILD:NUM-CHILDREN > 0) THEN DO:
                                   LH_POLCHILD:GET-CHILD(LH_POLVAL,1).
                                   LC_TMPPROD = STRING(TRIM(LH_POLVAL:NODE-VALUE)).
                               END.
                               IF (UPPER(LH_POLCHILD:NAME) = "INCEPTION") AND (LH_POLCHILD:NUM-CHILDREN > 0) THEN DO:
                                   LH_POLCHILD:GET-CHILD(LH_POLVAL,1).
                                   LC_TMPDESC = "  INCEPTION : " + /*STRING(TRIM(LH_POLVAL:NODE-VALUE))*/ STRING(DATE(Custom_Date(TRIM(LH_POLVAL:NODE-VALUE)))).
                               END.
                               IF (UPPER(LH_POLCHILD:NAME) = "EXPIRY") AND  (LH_POLCHILD:NUM-CHILDREN > 0) THEN DO:
                                   LH_POLCHILD:GET-CHILD(LH_POLVAL,1).
                                   LC_TMPDESC = LC_TMPDESC + " - EXPIRY : " + /*STRING(TRIM(LH_POLVAL:NODE-VALUE)).*/ STRING(DATE(Custom_Date(TRIM(LH_POLVAL:NODE-VALUE)))).
                               END.
                           END.
                        END.
                        IF (LI_TMPNO > 0) AND (LC_TMPPROD <> "") THEN DO:
                            CREATE T-TRANS.
                            ASSIGN T-TRANS.TR-POLNO = LI_TMPNO
                                   T-TRANS.TR-PROD  = LC_TMPPROD
                                   T-TRANS.TR-DESC  = LC_TMPDESC.
                        END.
                    END.
                END.
            END.
         END.
      END.
  END.
END.
ELSE DO:
  MESSAGE "BAD XML FILE" VIEW-AS ALERT-BOX.
END.

IF VALID-HANDLE(LH_POLVAL)    THEN DELETE OBJECT LH_POLVAL.              
IF VALID-HANDLE(LH_POLCHILD)  THEN DELETE OBJECT LH_POLCHILD.          
IF VALID-HANDLE(LH_POLCOM)    THEN DELETE OBJECT LH_POLCOM.            
IF VALID-HANDLE(LH_GRDCHILD)  THEN DELETE OBJECT LH_GRDCHILD.          
IF VALID-HANDLE(LH_CHILD)     THEN DELETE OBJECT LH_CHILD.             

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPolatm C-Win 
PROCEDURE CheckPolatm :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
/*DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LH_ROOTPOL   AS HANDLE NO-UNDO.
DEF VAR LH_POL       AS HANDLE NO-UNDO.
DEF VAR LH_POLVAL    AS HANDLE NO-UNDO.

DEF VAR LI_NUMPOL    AS INT    NO-UNDO.
DEF VAR LC_ATMCover  AS CHAR   NO-UNDO.
DEF VAR Li_ATMSerno  AS INT    NO-UNDO.
DEF VAR Li_ATMSma    AS INT    NO-UNDO.

DEF VAR hBuffer AS WIDGET-HANDLE NO-UNDO.
DEF VAR hField  AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_POL.
CREATE X-NODEREF LH_POLVAL.
CREATE X-NODEREF LH_ROOTPOL.

LL_UPDATEATM = FALSE.

CREATE T-Polatm.
LH_PARENT:GET-CHILD(LH_ROOTPOL,LI_LEVEL).
DO LI_NUMPOL = 1 TO LH_ROOTPOL:NUM-CHILDREN:
  LH_ROOTPOL:GET-CHILD(LH_POL,LI_NUMPOL).
  IF (LH_POL:SUBTYPE = "ELEMENT") AND (LH_POL:NAME <> "#text") THEN DO:
      IF (LH_POL:NUM-CHILDREN > 0) THEN DO:
            LH_POL:GET-CHILD(LH_POLVAL,1).
            LC_VALUE = LH_POLVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".

      ASSIGN hBuffer  = BUFFER T-Polatm:HANDLE 
             hField   = hBuffer:BUFFER-FIELD(UPPER(TRIM(LH_POL:NAME))) NO-ERROR . /*Field Name in T-Polatm*/
      IF ERROR-STATUS:ERROR THEN DO:
          RETURN "CheckPolatm:ERROR:Polatm Field Name is wrong" .
      END.
      IF TRIM(STRING(LC_VALUE)) = "" THEN DO:
          RETURN "CheckPolatm:ERROR:Polatm"  + STRING(hField) + " is empty " .
      END.
      ASSIGN hField:BUFFER-VALUE = TRIM(STRING(LC_VALUE)) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
          RETURN "CheckPolatm:ERROR:Polatm Incompatible Data Types" .
      END.
  END.
END.
IF NOT AVAIL T-Polatm THEN RETURN "Error".
FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                   AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                   AND T-ASSOCIATE.T-FROM   = STRING((-1) * INT(TRIM(STRING(T-Polatm.Pol_Serno))))  NO-ERROR.
IF NOT AVAIL T-ASSOCIATE THEN RETURN "T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER " + STRING(polatm.POL_SERNO)  .
ASSIGN T-Polatm.Pol_Serno = INT(T-ASSOCIATE.T-TO).

FIND PolAtm WHERE Polatm.pol_serno = T-Polatm.Pol_SerNo
              AND Polatm.Sma_No    = T-Polatm.Sma_No
              AND PolAtm.Cover     = T-Polatm.Cover NO-LOCK NO-ERROR.
IF AVAIL Polatm THEN DO:
     ASSIGN LL_UPDATEATM = TRUE .
END.

IF VALID-HANDLE(LH_ROOTPOL) THEN DELETE OBJECT LH_ROOTPOL.
IF VALID-HANDLE(LH_POL)     THEN DELETE OBJECT LH_POL.    
IF VALID-HANDLE(LH_POLVAL)  THEN DELETE OBJECT LH_POLVAL. 
IF VALID-HANDLE(hField)     THEN DELETE OBJECT hField.
IF VALID-HANDLE(hBuffer)    THEN DELETE OBJECT hBuffer. */

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPolicy C-Win 
PROCEDURE CheckPolicy :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR Temp_pin       AS INT    NO-UNDO.
DEF VAR LI_NUMPOL      AS INT    NO-UNDO.
DEF VAR lNoFixedStamps AS LOG    NO-UNDO.
DEF VAR I              AS INT    NO-UNDO.

DEF VAR LH_ROOTPOL     AS HANDLE NO-UNDO.
DEF VAR LH_POL         AS HANDLE NO-UNDO.
DEF VAR LH_POLVAL      AS HANDLE NO-UNDO.
DEF VAR hBuffer        AS WIDGET-HANDLE NO-UNDO.
DEF VAR hField         AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_POL.
CREATE X-NODEREF LH_POLVAL.
CREATE X-NODEREF LH_ROOTPOL.

LL_UPDATEPOL = FALSE.

LH_PARENT:GET-CHILD(LH_ROOTPOL,LI_LEVEL).

CREATE T-Polcom.
DO LI_NUMPOL = 1 TO LH_ROOTPOL:NUM-CHILDREN:
    LH_ROOTPOL:GET-CHILD(LH_POL,LI_NUMPOL).
    IF (LH_POL:SUBTYPE = "ELEMENT") AND (LH_POL:NAME <> "#text") THEN DO:
        IF (LH_POL:NUM-CHILDREN > 0) THEN DO:
            LH_POL:GET-CHILD(LH_POLVAL,1).
            LC_VALUE = LH_POLVAL:NODE-VALUE.
        END.
        ELSE LC_VALUE = "".

        ASSIGN hBuffer  = BUFFER T-Polcom:HANDLE 
               hField   = hBuffer:BUFFER-FIELD(UPPER(TRIM(LH_POL:NAME))) NO-ERROR . /*Field Name in T-Polcom*/
        IF hField = ? THEN NEXT.
        IF ERROR-STATUS:ERROR THEN DO:
            RETURN "CheckPolicy:ERROR:Polcom Field Name is wrong" .
        END.
        IF TRIM(STRING(LC_VALUE)) = "" THEN DO:
            IF hField:NAME <> "Policy_Cost" THEN
                RETURN "CheckPolicy:ERROR:Polcom "  + STRING(hField:NAME) + " is empty " .
        END.
        IF hField:DATA-TYPE = "DATE" THEN DO:
            ASSIGN LC_Value = Custom_Date(TRIM(STRING(LC_Value))) NO-ERROR.
            IF ERROR-STATUS:ERROR THEN DO:
               RETURN "Check Policy :ERROR:Date" .
            END.
        END.
        ASSIGN hField:BUFFER-VALUE = TRIM(STRING(LC_VALUE)) NO-ERROR. /*Field Value*/
        IF ERROR-STATUS:ERROR THEN DO:
            RETURN "CheckPolicy:ERROR:Polcom Incompatible Data Types" + hField:NAME  + " " + LC_VAlue .
        END.
    END.
END.

IF NOT AVAIL T-Polcom THEN RETURN "Error".

/*Pol_Serno*/
ASSIGN T-Polcom.Pol_Serno = (-1) * T-Polcom.Pol_Serno NO-ERROR.
IF ERROR-STATUS:ERROR OR T-Polcom.Pol_Serno = 0 THEN RETURN "Check Policy Error : Syntax Error Policy Serial Number".

/*Product*/
FIND Product WHERE Product.Product = T-Polcom.Product NO-LOCK NO-ERROR.
IF NOT AVAIL Product THEN
    RETURN "Check Policy Error : Product not available " + T-Polcom.Product .
ASSIGN LC_Product = T-Polcom.Product
       Li_PolNo   = T-Polcom.Policy_No .
IF LOOKUP("Pos-Only",Product.ProductScope) = 0 THEN
    RETURN "Product Scope is Wrong " .
IF PRODUCT.Prod_Scod = "S" THEN
    RETURN "Check Policy Error : Product Status is Not Normal".
FIND Prodstr WHERE PRODSTR.PRODUCT = PRODUCT.PRODUCT
               AND PRODSTR.STR_NO  = PRODUCT.PROD_STR NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODSTR THEN
    RETURN "Check Policy Error : No Prodstr for Product  "    + PRODUCT.PRODUCT.
FIND FIRST PRODRI WHERE PRODRI.PRODUCT = PRODUCT.PRODUCT NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODRI  THEN
    RETURN "Check Policy Error : No ProdRi for Product  "     + PRODUCT.PRODUCT.
FIND FIRST PRODTMPL WHERE PRODTMPL.PRODUCT  = PRODUCT.PRODUCT NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODTMPL  THEN
    RETURN "Check Policy Error : No ProdTmpl for Product  " + PRODUCT.PRODUCT.

/*PIN and InsPIN*/
DO I = 1 TO 2 :
    ASSIGN Temp_PIN = (IF I = 1 THEN T-Polcom.PIN ELSE T-Polcom.InsPIN) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN RETURN "Check Policy Error : Syntax Error Pin".
    FIND PERFORID WHERE PERFORID.SOURCEPIN = LI_SRCPIN
                    AND PERFORID.PERSONID  = TRIM(STRING(Temp_PIN)) NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERFORID  THEN
        RETURN " Check Policy Error : Pin could not be found in Persons foreign ID Table ".
    IF LOOKUP(GC_CODIR,"AROPE") > 0 THEN DO:
        ASSIGN Li_OldPIN = T-Polcom.PIN NO-ERROR. 
        IF ERROR-STATUS:ERROR THEN RETURN "Check Policy Error : Syntax Error Pin".
    END.
    FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                       AND T-ASSOCIATE.T-TYPE   = "PIN"
                       AND T-ASSOCIATE.T-FROM   = PERFORID.PERSONID NO-ERROR.
    IF NOT AVAIL T-ASSOCIATE THEN DO:
        CREATE T-ASSOCIATE.
        ASSIGN T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
               T-ASSOCIATE.T-TYPE   = "PIN"
               T-ASSOCIATE.T-FROM   = PERFORID.PERSONID
               T-ASSOCIATE.T-TO     = STRING(PERFORID.PIN).
    END.
END.

/*Agt_Code*/
FIND Agents WHERE Agents.Agt_Code = T-Polcom.Agt_Code NO-LOCK NO-ERROR.
IF NOT AVAIL Agents THEN RETURN "Check Policy Error : Agent Code does not exist" .
IF AGENTS.AGT_STATUS  THEN RETURN "Check Policy Error : Agent Stopped". /*STOPPED AGENT*/

/*Inception
ASSIGN T-Polcom.Inception = DATE(Custom_Date(TRIM(STRING(T-Polcom.Inception)))) NO-ERROR.
IF ERROR-STATUS:ERROR THEN RETURN "Check Policy Error : Syntax Error Inception Date".

/*Expiry*/
ASSIGN T-Polcom.Expiry = DATE(Custom_Date(TRIM(STRING(T-Polcom.Expiry)))) NO-ERROR.
IF ERROR-STATUS:ERROR THEN RETURN "Check Policy Error : Syntax Error Expiry Date".
           */
/*Currency*/
FIND CURRENCY WHERE CURRENCY.Cur_Code = T-Polcom.Cur_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN RETURN "Check Policy Error : Invalid Currency Code!".
  
RUN lib\ProdExt.p ("_NO-FIXED-STAMPS", T-Polcom.Product, OUTPUT lNoFixedStamps).
IF NOT lNoFixedStamps AND T-Polcom.Fixed_Stamps = 0  THEN RETURN "Check Policy Error : Fixed Stamps error" .

IF T-Polcom.Product = "" OR T-Polcom.Policy_No = 0 OR T-Polcom.Net_Premium = 0 OR T-Polcom.Charges = 0 OR T-Polcom.TOTAL_Premium  = 0 OR T-Polcom.Inception = ? OR T-Polcom.Expiry = ? THEN
    RETURN "Some fields might be missing ".

IF LOOKUP("KPNO",Product.ProductScope) = 0 THEN DO:
    FIND FIRST PolPortf WHERE PolPortf.PolicySource   = STRING(LI_SRCPIN)
                          AND PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CODIR,"AROPE") > 0 THEN STRING(T-Polcom.Policy_No) + "-" + STRING(Li_OldPin) ELSE STRING(T-Polcom.Policy_No)) 
                          AND PolPortf.Product        = T-Polcom.Product  NO-LOCK NO-ERROR.
    IF AVAIL PolPortf THEN  DO :
        RETURN "Policy already issued  With policy number " + STRING(Polportf.Policy_No).
    END.
END.
FIND POLCOM WHERE POLCOM.POL_SERNO = T-Polcom.Pol_SerNo NO-LOCK NO-ERROR.              /*NEGATIVE :ERROR*/
IF AVAILABLE POLCOM  THEN RETURN "Proposal of Serial Number " + STRING(T-Polcom.Pol_Serno) + " Already exists ".

ASSIGN TEMP_STRNO = PRODUCT.PROD_STR.
FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
              AND POLCOM.PRODUCT   = T-Polcom.Product
              AND POLCOM.POLICY_NO = T-Polcom.Policy_No NO-LOCK NO-ERROR.
IF NOT AVAIL polcom  THEN DO:
    IF LOCKED polcom  THEN MESSAGE "locked ".
END.
IF AVAILABLE POLCOM  THEN DO:
    IF LC_TYPE = "PROP" THEN RETURN "Proposal already exists".
    ELSE IF LC_TYPE = "NEW" THEN ASSIGN LL_UPDATEPOL = TRUE
                                        LI_sERNO     = POLCOM.POL_sERNO .
    ASSIGN TEMP_STRNO = POLCOM.STR_NO.
        /* RETURN "PROPOSAL " + LC_PRODUCT + "\" + STRING(LI_POLNO) + "  ALREADY EXISTS".*/
END.
FIND POLCOM WHERE POLCOM.REC_TYPE  = "1"
              AND POLCOM.PRODUCT   = T-Polcom.Product
              AND POLCOM.POLICY_NO = T-Polcom.Policy_No NO-LOCK NO-ERROR.
IF AVAILABLE POLCOM AND LOOKUP("KPNO",PRODUCT.PRODUCTSCOPE) > 0  THEN RETURN "Policy "  + T-Polcom.Product + "\" + STRING(T-Polcom.Policy_No) + " already exists".

IF PRODUCT.Category <> "M" AND (T-Polcom.Expiry = ? OR T-Polcom.Expiry <= T-Polcom.Inception) THEN RETURN "Invalid expiry for the product category: " + PRODUCT.Category.
IF PRODUCT.Open_Cover AND  (T-Polcom.Expiry = ? OR T-Polcom.Expiry <= T-Polcom.Inception)     THEN RETURN "Invalid expiry for Open Cover".
IF T-Polcom.Net_Premium + T-Polcom.Charges + T-Polcom.Policy_Cost + T-Polcom.Fixed_Stamps + T-Polcom.Stamps + T-Polcom.Tax <> T-Polcom.TOTAL_Premium     THEN RETURN "Error in Premium Computation,Proposal was not created !".

IF VALID-HANDLE(LH_ROOTPOL) THEN DELETE OBJECT LH_ROOTPOL.
IF VALID-HANDLE(LH_POL)     THEN DELETE OBJECT LH_POL.    
IF VALID-HANDLE(LH_POLVAL)  THEN DELETE OBJECT LH_POLVAL. 
IF VALID-HANDLE(hBuffer)    THEN DELETE OBJECT hBuffer.
IF VALID-HANDLE(hField)     THEN DELETE OBJECT hField .
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Choose_File C-Win 
PROCEDURE Choose_File :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF VAR sourcefilename AS CHAR  NO-UNDO.           
DEF VAR Li_i           AS INT   NO-UNDO INIT 1.    
DEF VAR OKpressed      AS LOG   NO-UNDO INIT TRUE. 

DO WITH FRAME MAIN-FRAME:
    SYSTEM-DIALOG GET-FILE sourcefilename
        TITLE  "Choose Word Document to send information to"
        FILTERS "XML Files"  "*.xml"
        initial-filter li_i
        INITIAL-DIR Lc_DocDirectory + "\POS"
        MUST-EXIST
        USE-FILENAME
        UPDATE OKpressed.

     IF OKpressed = FALSE THEN   .
     ELSE ASSIGN xmlfile              = sourcefilename
                 xmlfile:SCREEN-VALUE = sourcefilename .

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Choose_persons C-Win 
PROCEDURE Choose_persons :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF VAR LL_Next AS LOG NO-UNDO.
    
DO WITH FRAME MAIN-FRAME:     /*talar*/
    RUN VALUE(getprogram("INSUR\PROD\POS\PER_HELPXML.W",gl_Develop))(INPUT-OUTPUT PC_RETURN,INPUT LI_SRCPIN).
    IF (PC_RETURN = "") THEN DO:
        MESSAGE "SOME PERSONS HAVE NOT BEEN CHECKED YET !" VIEW-AS ALERT-BOX ERROR.
    END.
    ELSE DO :
       /* ASSIGN BTN_PROCEED:SENSITIVE = TRUE
               BTN_PERSONS:SENSITIVE = FALSE. */
       
        FOR EACH T-CrCards :
            ASSIGN LL_Next = FALSE.
            FIND Perforid WHERE Perforid.SourcePin = Li_SrcPin 
                            AND Perforid.PersonId  = STRING(T-CrCards.Pin) NO-LOCK NO-ERROR.
            IF NOT AVAIL Perforid THEN DO:
                MESSAGE "An Error occured while proceeding !"
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
            ASSIGN T-CrCards.ToPin = Perforid.Pin.
            
            FIND FIRST CCARDSP WHERE CCardSP.Pin = Li_SrcPin NO-LOCK NO-ERROR.
            IF NOT AVAIL CCARDSP THEN DO:
                RETURN "Error".
            END.
            
            ASSIGN T-CrCards.cc_BDLNO = INT(ENTRY(1,ccardsp.OtherData)) /*Banks.bankNo.*/ . 
            ASSIGN T-CrCards.CC_ID = CCARDSP.CC_ID   .
            FIND CrCards WHERE CrCards.Pin    = Perforid.Pin
                           AND CrCards.CC_Seq = T-CrCards.CC_Seq NO-LOCK NO-ERROR.
            IF AVAIL CrCards THEN DO:
                IF CrCards.CC_NO = T-CrCards.CC_No THEN DO :
                    ASSIGN T-CrCards.ToSeq = T-CrCards.CC_Seq.
                    NEXT.
                END.
            END.
            FOR EACH CrCards WHERE CrCards.Pin = Perforid.Pin NO-LOCK :
                IF CrCards.CC_No = T-CrCards.CC_NO THEN  DO:
                    ASSIGN T-CrCards.ToSeq = CrCards.CC_Seq
                           ll_Next         = TRUE.
                    LEAVE.
                END.
            END.
            IF ll_Next  THEN NEXT.
            FIND LAST CrCards WHERE CrCards.Pin = Perforid.Pin NO-LOCK NO-ERROR.
            IF NOT AVAIL CrCards THEN DO:
                ASSIGN  T-CrCards.ToSeq = 1 .
            END.
            ELSE 
                ASSIGN T-CrCards.ToSeq = CrCards.CC_Seq + 1.
            CREATE CrCards.
            ASSIGN CrCards.PIN         = Perforid.Pin
                   CrCards.Cur_List    = T-CrCards.Cur_List        
                   CrCards.CC_Seq      = T-CrCards.ToSeq 
                   CrCards.CC_NO       = T-CrCards.CC_No
                   CrCards.CC_ID       = T-CrCards.CC_ID                 
                   CrCards.CC_BranchNo = T-CrCards.CC_BranchNo                    
                   CrCards.CC_BDLNo    = T-CrCards.CC_BDLNo    .                  
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanAddress C-Win 
PROCEDURE CleanAddress :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
/*ASSIGN LI_ADRPIN   = 0
        LI_ADRSEQ   = 0
        LC_ADRTYPE  = ""
        LI_COPIN    = 0
        LC_CONAME   = ""
        LC_ADRLINE1 = ""
        LC_AdrLine2 = ""
        LC_AdrLine3 = ""
        LC_Phone1   = ""
        LC_Phone2   = ""
        LC_Phone3   = ""
        LC_PoBox    = ""
        LC_LocCode  = "".*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanPersons C-Win 
PROCEDURE CleanPersons :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
/*ASSIGN  LI_PIN         = 0
        LC_FATHER      = ""
        LC_FIRST       = ""
        LC_FAMILY      = ""
        LC_GENDER      = ""
        LC_TITLE       = ""
        LI_DOBDAY      = 0
        LI_DOBMONTH    = 0
        LI_DOBYEAR     = 0
        LC_MARITAL     = ""
        LC_IDCARD      = ""
        LC_IDTYPE      = ""
        LC_EDUCLEVEL   = ""
        LI_PROFCODE    = 0
        LC_MOBILE      = ""
        LC_EMAIL       = ""
        LC_LANGUAGE    = ""
        LC_NATIONALITY = ""
        LD_STATUSDATE  = ?
        LD_INDATE      = ?
        LI_ColAdr      = 0
        /*Li_BaCode      = 0 .*/ /*celine*/
        LC_BaCode = "". /**/*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanRelations C-Win 
PROCEDURE CleanRelations :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
/*ASSIGN LI_RELPIN   = 0
       LI_TOPIN    = 0
       LC_RELATION = "". */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create-DynTbl C-Win 
PROCEDURE Create-DynTbl :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LC_TblName     AS CHAR   NO-UNDO.
DEF INPUT PARAM LH_PARENT      AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL       AS INT    NO-UNDO.

DEF VAR LC_Fields              AS CHAR   NO-UNDO.
DEF VAR LC_Final               AS CHAR   NO-UNDO.
DEF VAR LC_FldType             AS CHAR   NO-UNDO.
DEF VAR LC_FuncReturn          AS CHAR   NO-UNDO.
DEF VAR I                      AS INT    NO-UNDO.
DEF VAR j                      AS INT    NO-UNDO.
DEF VAR k                      AS INT    NO-UNDO.
DEF VAR X                      AS INT   NO-UNDO.
DEF VAR LI_NUMPOL              AS INT    NO-UNDO.

DEF VAR cRowID                 AS CHAR   NO-UNDO.               
DEF VAR hBuffer                AS HANDLE NO-UNDO.               
DEF VAR hField                 AS HANDLE NO-UNDO.               
DEF VAR LH_ROOTPOL             AS HANDLE NO-UNDO.               
DEF VAR LH_POL                 AS HANDLE NO-UNDO.               
DEF VAR LH_POLVAL              AS HANDLE NO-UNDO.               
DEF VAR q1                     AS WIDGET-HANDLE NO-UNDO.        
DEF VAR hb                     AS HANDLE NO-UNDO.




CREATE X-NODEREF LH_POL.
CREATE X-NODEREF LH_POLVAL.
CREATE X-NODEREF LH_ROOTPOL.

CREATE-TRN:
DO TRANSACTION
    ON ERROR  UNDO CREATE-TRN, RETURN "ERROR TRANSACTION"
    ON ENDKEY UNDO CREATE-TRN, RETURN "ERROR TRANSACTION"
    ON STOP   UNDO CREATE-TRN, RETURN "ERROR TRANSACTION"
    ON QUIT   UNDO CREATE-TRN, RETURN "ERROR TRANSACTION":
    

    CREATE BUFFER hBuffer FOR TABLE LC_TBLNAME.
    /*********USED TO EITHER CREATE A NEW RECORD OR UPDATE AN EXISTING ONE*************/
    IF UPPER(LC_TBLNAME) = "POLSPCL" THEN DO:
       /*RUN GetSpclType(LH_PARENT,LI_LEVEL).*/
       RUN GetValues(LH_PARENT,LI_LEVEL).
       IF RETURN-VALUE <> "" THEN UNDO CREATE-TRN, RETURN "Get-Values-Error" .
    END.
    IF ll_updatePOL  THEN DO:
        CREATE BUFFER hb FOR TABLE LC_TBLNAME.
        CREATE QUERY q1.
        q1:SET-BUFFERS(HB).
        RUN GetValues(LH_PARENT,LI_LEVEL). 
        IF RETURN-VALUE <> "" THEN UNDO CREATE-TRN, RETURN "Get-Values-Error" .
        RUN GetQuery(LC_TblName). 
        IF RETURN-VALUE <> "" THEN UNDO CREATE-TRN, RETURN "Get-Query-Error" .
        q1:QUERY-PREPARE(LC_Query).  
        q1:QUERY-OPEN().
        q1:GET-NEXT.
        cRowid = STRING(HB:ROWID) .
        IF cRowid = ? THEN DO: /*Polcom was created and other data were not*/
            hBuffer:BUFFER-CREATE().
            ASSIGN cRowID = STRING(hBuffer:ROWID).
        END.
        ELSE 
            hBuffer:FIND-BY-ROWID(TO-ROWID(cRowid)).
    END.
    ELSE DO:
       hBuffer:BUFFER-CREATE().
       ASSIGN cRowID = STRING(hBuffer:ROWID).
    END.
    /*********USED TO EITHER CREATE A NEW RECORD OR UPDATE AN EXISTING ONE*************/
    LH_PARENT:GET-CHILD(LH_ROOTPOL,LI_LEVEL).
    DO LI_NUMPOL = 1 TO LH_ROOTPOL:NUM-CHILDREN:
      LH_ROOTPOL:GET-CHILD(LH_POL,LI_NUMPOL).
      IF (LH_POL:SUBTYPE = "ELEMENT") AND (LH_POL:NAME <> "#text") THEN DO:
          IF (LH_POL:NUM-CHILDREN > 0) THEN DO:
                LH_POL:GET-CHILD(LH_POLVAL,1).
                LC_VALUE = LH_POLVAL:NODE-VALUE.
          END.
          ELSE LC_VALUE = "".
          ASSIGN hField = hBuffer:BUFFER-FIELD(LH_POL:NAME) NO-ERROR.
          /*mirna*/
          IF LOOKUP(LC_TblName,LC_CheckPinTbl) > 0  AND hField:NAME = "PIN"  THEN DO:
               ASSIGN li_TrvInsPin = INT(TRIM(LC_Value)).
               FIND PERFORID WHERE PERFORID.SOURCEPIN = LI_SRCPIN
                               AND PERFORID.PERSONID  = TRIM(STRING(li_TrvInsPin)) NO-LOCK NO-ERROR.
               IF NOT AVAILABLE PERFORID  THEN RETURN "Error Transaction: Pin " + STRING(li_TrvInsPin) + " could not be found in Persons foreign ID Table , Proposal was not created ! ".
               FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                                  AND T-ASSOCIATE.T-TYPE     = "PIN"
                                  AND T-ASSOCIATE.T-FROM     = PERFORID.PERSONID NO-ERROR.
               IF NOT AVAIL T-ASSOCIATE THEN DO:
                   CREATE T-ASSOCIATE.
                   ASSIGN T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                          T-ASSOCIATE.T-TYPE   = "PIN"
                          T-ASSOCIATE.T-FROM   = PERFORID.PERSONID
                          T-ASSOCIATE.T-TO     = STRING(PERFORID.PIN).
               END.
          END.
          /**/
          IF NOT (hField = ? ) THEN DO:
            IF hField:DATA-TYPE = "LOGICAL" THEN
                LC_VALUE = STRING(LOGICAL(INT(TRIM(LC_Value)),"yes/no")).
            IF hField:DATA-TYPE = "DATE" THEN DO:
                LC_VALUE = STRING(DATE(Custom_Date(TRIM(LC_Value)))).
            END.
            IF hField:NAME = "REC_TYPE" THEN
                ASSIGN LC_VALUE = "0".
            IF hField:NAME = "POL_SERNO" THEN 
                ASSIGN li_PolSernoTemp = INT(LC_VALUE) * (-1)
                       LC_VALUE = (IF NOT ll_updatepol THEN STRING(INT(LC_VALUE) * (-1)) ELSE STRING(li_Serno))
                       LI_SERNO = INT(LC_VALUE) .
                       
            hField:BUFFER-VALUE = LC_VALUE NO-ERROR. /*Celine 08-12-2006*/
            IF ERROR-STATUS:ERROR THEN RETURN "CREATE-ERROR".
            IF hField:NAME = "STR_NO" THEN hField:BUFFER-VALUE = STRING(TEMP_STRNO).  /**/

          END.
          ELSE DO: /*EXTENT FIELD*/
            X = 0 .
            ASSIGN X = INT(SUBSTRING(LH_POL:NAME,LENGTH(LH_POL:NAME) - 1,2)) NO-ERROR. /*LAST 2*/
            /*Claudia*/
            IF ERROR-STATUS:ERROR THEN DO:
                ASSIGN X = INT(SUBSTRING(LH_POL:NAME,LENGTH(LH_POL:NAME),1)) NO-ERROR. /*LAST 1*/
                IF ERROR-STATUS:ERROR THEN DO :
                    ASSIGN X = 0.
                END.
            END.

            IF X > 0 AND X <= 99 THEN DO:
                ASSIGN hField = hBuffer:BUFFER-FIELD(SUBSTRING(LH_POL:NAME,1,LENGTH(LH_POL:NAME) - 2))  NO-ERROR.
                IF NOT (hField = ?) THEN  DO:
                    IF hField:DATA-TYPE = "LOGICAL" THEN
                        LC_VALUE = STRING(LOGICAL(INT(TRIM(LC_Value)),"yes/no")).
                    hField:BUFFER-VALUE[X] = LC_VALUE.
                END.
                ELSE DO:
                    ASSIGN X = INT(SUBSTRING(LH_POL:NAME,LENGTH(LH_POL:NAME),1)) NO-ERROR. /*LAST 1*/
                    IF X > 0 AND X <= 9 THEN DO:
                        ASSIGN hField = hBuffer:BUFFER-FIELD(SUBSTRING(LH_POL:NAME,1,LENGTH(LH_POL:NAME) - 1)) NO-ERROR.
                        IF hfield:EXTENT = 0 THEN NEXT.
                        IF NOT (hField = ?) THEN  DO:
                            IF hField:DATA-TYPE = "LOGICAL" THEN
                                LC_VALUE = STRING(LOGICAL(INT(TRIM(LC_Value)),"yes/no")).
                            hField:BUFFER-VALUE[X] = LC_VALUE.
                        END.

                    END.
                END.
            END.
            ELSE hField = hBuffer:BUFFER-FIELD(1).
          END.
      END.
    END.

    IF VALID-HANDLE(hField)      THEN DELETE OBJECT hField.
    IF VALID-HANDLE(hBuffer)     THEN DELETE OBJECT hBuffer.
    IF VALID-HANDLE(LH_ROOTPOL)  THEN DELETE OBJECT LH_ROOTPOL.
    IF VALID-HANDLE(LH_POL)      THEN DELETE OBJECT LH_POL.    
    IF VALID-HANDLE(LH_POLVAL)   THEN DELETE OBJECT LH_POLVAL. 
    IF VALID-HANDLE(q1)          THEN DELETE OBJECT q1.        
    IF VALID-HANDLE(hb)          THEN DELETE OBJECT hb.        
                  
    RUN SetProgressBar(1).

    LC_FuncReturn = DYNAMIC-FUNCTION("Pre_" + LC_TblName) NO-ERROR.
    IF LC_FuncReturn <> "" AND LC_FuncReturn <> ? THEN RETURN LC_FuncReturn.
    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Disable_UI C-Win 
PROCEDURE Disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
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
  DISPLAY xmlfile LC_Status 
      WITH FRAME Main-Frame IN WINDOW C-Win.
  ENABLE BR-TRANS btn_cancel 
      WITH FRAME Main-Frame IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindPrimaryIndex C-Win 
PROCEDURE FindPrimaryIndex :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*
DEFINE VARIABLES.
FIND _File WHERE _File._File-Name = PC_TblName NO-LOCK NO-ERROR.
IF NOT AVAIL _File  THEN DO :
    MESSAGE "Table " PC_TblName " not available ! "
        VIEW-AS ALERT-BOX ERROR.
    RETURN "NO-FILE".
END.

FOR EACH _Index WHERE _Index._File-RECID = RECID(_File) NO-LOCK :
    IF _Index._Unique AND RECID(_index ) = _File._Prime-Index   THEN DO:
        ASSIGN LC_UniqueIndex  = _Index._Index-Name.
        LEAVE.
    END.
END.

IF LC_UniqueIndex = "" THEN DO: /*The Primary index is not Unique so I want the unique*/
    FIND FIRST _Index WHERE _Index._File-Recid = RECID(_File)
                        AND _Index._Unique NO-LOCK NO-ERROR.
    IF AVAIL _Index THEN ASSIGN LC_UniqueIndex  = _Index._Index-Name.
END.

IF LC_UniqueIndex = "" THEN DO: /*There is no unique index so I take the primary index like in Alpins*/
    FIND FIRST _Index WHERE _Index._File-RECID = RECID(_File)
                        AND RECID(_index )     = _File._Prime-Index NO-LOCK NO-ERROR.
    IF AVAIL _Index THEN ASSIGN LC_UniqueIndex  = _Index._Index-Name.
END.

IF LC_UniqueIndex = "" THEN DO :
    MESSAGE "No Index was found for table " PC_TblName 
        VIEW-AS ALERT-BOX ERROR.
    RETURN "NO-INDEX".
END.

FIND _Index WHERE _Index._File-Recid = RECID(_File)
              AND _Index._Index-Name = LC_UniqueIndex NO-LOCK NO-ERROR.
IF NOT AVAIL _Index THEN DO:
    MESSAGE "Wrong Index for table " PC_TblName 
        VIEW-AS ALERT-BOX ERROR.
    RETURN "NO-INDEX".
END.*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetAddress C-Win 
PROCEDURE GetAddress :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUMADR  AS INT    NO-UNDO.
DEF VAR LH_ROOTADR AS HANDLE NO-UNDO.
DEF VAR LH_ADR     AS HANDLE NO-UNDO.
DEF VAR LH_ADRVAL  AS HANDLE NO-UNDO.
DEF VAR hBuffer    AS WIDGET-HANDLE NO-UNDO.
DEF VAR hField     AS HANDLE NO-UNDO.

DEF BUFFER BT-Address FOR T-Address.

CREATE X-NODEREF LH_ADR.
CREATE X-NODEREF LH_ADRVAL.
CREATE X-NODEREF LH_ROOTADR.

/*RUN CleanAddress.*/
  
CREATE T-Address.
LH_PARENT:GET-CHILD(LH_ROOTADR,LI_LEVEL).
DO LI_NUMADR = 1 TO LH_ROOTADR:NUM-CHILDREN:
  LH_ROOTADR:GET-CHILD(LH_ADR,LI_NUMADR).
  IF (LH_ADR:SUBTYPE = "ELEMENT") AND (LH_ADR:NAME <> "#text") THEN DO:
      IF (LH_ADR:NUM-CHILDREN > 0) THEN DO:
            LH_ADR:GET-CHILD(LH_ADRVAL,1).
            LC_VALUE = LH_ADRVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".

      ASSIGN hBuffer  = BUFFER T-Address:HANDLE 
             hField   = hBuffer:BUFFER-FIELD(UPPER(TRIM(LH_Adr:NAME))) NO-ERROR . /*Field Name in T-Address*/
      IF hField = ? THEN NEXT.
      IF ERROR-STATUS:ERROR THEN DO:
          RETURN "GetAddress:ERROR:Address Field Name is wrong" .
      END.
     /* IF TRIM(STRING(LC_VALUE)) = "" THEN DO: /*Not all fields are mandatory*/
          RETURN "GetAddress:ERROR:Address"  + STRING(hField) + " is empty " .
      END. */
      IF TRIM(LH_Adr:NAME) = "ADR_SEQ" THEN DO:
          FIND BT-ADDRESS WHERE BT-ADDRESS.PIN     = T-ADDRESS.PIN
                            AND BT-ADDRESS.ADR_SEQ = INT(TRIM(STRING(LC_VALUE))) NO-LOCK NO-ERROR.
          IF AVAIL BT-ADDRESS THEN DO:
              DELETE T-ADDRESS.
              RETURN "".
          END.
      END.

      ASSIGN hField:BUFFER-VALUE = TRIM(STRING(LC_VALUE)) NO-ERROR. /*Field Value*/
      IF ERROR-STATUS:ERROR THEN DO:
          RETURN "GetAddress:ERROR:Address Incompatible Data Types" .
      END.
  END.
END.
IF NOT AVAIL T-Address THEN RETURN "Error-Address".
IF T-Address.PIN = 0 OR T-Address.Adr_Seq = 0 OR T-Address.Adr_Line1 = "" THEN DO:
    RETURN "GetAddress:Error:A mandatory field is empty! " + STRING(T-Address.PIN) .
END.

IF VALID-HANDLE(LH_ADR)     THEN DELETE OBJECT LH_ADR.
IF VALID-HANDLE(LH_ADRVAL)  THEN DELETE OBJECT LH_ADRVAL.
IF VALID-HANDLE(LH_ROOTADR) THEN DELETE OBJECT LH_ROOTADR.
IF VALID-HANDLE(hField)     THEN DELETE OBJECT hField.
IF VALID-HANDLE(hBuffer)    THEN DELETE OBJECT hBuffer.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetClients C-Win 
PROCEDURE GetClients :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LH_ROOTCLIENT     AS HANDLE NO-UNDO.
DEF VAR LH_VALCLIENT      AS HANDLE NO-UNDO.

DEF VAR LI_NUMCLIENT      AS INT    NO-UNDO.

CREATE X-NODEREF LH_ROOTCLIENT.
CREATE X-NODEREF LH_VALCLIENT.

LH_PARENT:GET-CHILD(LH_ROOTCLIENT,LI_LEVEL).

IF (LH_ROOTCLIENT:SUBTYPE = "ELEMENT") AND (UPPER(LH_ROOTCLIENT:NAME) = "CLIENTS") THEN DO:
    DO LI_NUMCLIENT = 1 TO LH_ROOTCLIENT:NUM-CHILDREN:
       LH_ROOTCLIENT:GET-CHILD(LH_VALCLIENT,LI_NUMCLIENT).
       IF (LH_VALCLIENT:SUBTYPE = "ELEMENT") AND (LH_VALCLIENT:NAME <> "#text") THEN DO:
           IF (UPPER(TRIM(LH_VALCLIENT:NAME)) = "ENTITY") THEN DO:
               RUN GETEntity(LH_ROOTCLIENT,LI_NUMCLIENT).
               IF RETURN-VALUE <> ""  THEN  DO: /*RETURN RETURN-VALUE*/
                   CREATE T-ERRORS.
                   ASSIGN T-ERRORS.T-PROD  = "<PRODUCT>" + "DQ" + "</PRODUCT>"
                          T-ERRORS.T-POLNO = "<POLICYNO>" + "0" + "</POLICYNO>"
                          T-ERRORS.T-ERROR = "<ERROR>" + RETURN-VALUE + "</ERROR>".
               END.
           END.
       END.
    END.
END.

IF VALID-HANDLE(LH_ROOTCLIENT) THEN DELETE OBJECT LH_ROOTCLIENT.
IF VALID-HANDLE(LH_VALCLIENT)  THEN DELETE OBJECT LH_VALCLIENT.

{&OPEN-QUERY-BR-TRANS}

FIND FIRST T-ERRORS NO-LOCK NO-ERROR.
IF AVAIL T-ERRORS THEN DO:
    MESSAGE "Some Errors have occured , please check the error file  !".
    IF SEARCH(GC_DIR + "EXPORTERRORS.XML") <> ? THEN OS-DELETE VALUE(GC_DIR + "EXPORTERRORS.XML").
    OUTPUT TO VALUE(GC_DIR + "EXPORTERRORS.XML").
        MESSAGE "<ERRORS>".
        FOR EACH T-ERRORS:
            MESSAGE "<TRN>".
            MESSAGE T-ERRORS.T-PROD SKIP T-ERRORS.T-POLNO SKIP  T-ERRORS.T-ERROR SKIP .
            MESSAGE "</TRN>".
        END.
        MESSAGE "</ERRORS>".
    OUTPUT CLOSE.
    BtnErrors:SENSITIVE IN FRAME Main-Frame = TRUE. 
    RETURN "Error".
END.
ELSE
    btnErrors:SENSITIVE IN FRAME Main-Frame = FALSE. 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCover C-Win 
PROCEDURE GetCover :
/*Replaced by GetValues*/
/*DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUM          AS INT    NO-UNDO.
DEF VAR LH_ROOTPOLATM   AS HANDLE NO-UNDO.
DEF VAR LH_POLATM       AS HANDLE NO-UNDO.
DEF VAR LH_POLATMVAL    AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_POLATM.
CREATE X-NODEREF LH_POLATMVAL.
CREATE X-NODEREF LH_ROOTPOLATM.

LC_COVER = "".
LH_PARENT:GET-CHILD(LH_ROOTPOLATM,LI_LEVEL).
DO LI_NUM = 1 TO LH_ROOTPOLATM:NUM-CHILDREN:
  LH_ROOTPOLATM:GET-CHILD(LH_POLATM,LI_NUM).
  IF (LH_POLATM:SUBTYPE = "ELEMENT") AND (LH_POLATM:NAME <> "#text") THEN DO:
      IF (LH_POLATM:NUM-CHILDREN > 0) THEN DO:
            LH_POLATM:GET-CHILD(LH_POLATMVAL,1).
            LC_VALUE = LH_POLATMVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".
      CASE UPPER(TRIM(LH_POLATM:NAME)):
          WHEN "COVER" THEN DO:
              ASSIGN LC_COVER = TRIM(STRING(LC_VALUE)).
          END.
      END CASE.
  END.
END.

DELETE OBJECT LH_POLATM.
DELETE OBJECT LH_POLATMVAL.
DELETE OBJECT LH_ROOTPOLATM.
  */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetCrCards C-Win 
PROCEDURE GetCrCards :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUMADR  AS INT    NO-UNDO.
DEF VAR LH_ROOTADR AS HANDLE NO-UNDO.
DEF VAR LH_ADR     AS HANDLE NO-UNDO.
DEF VAR LH_ADRVAL  AS HANDLE NO-UNDO.

DEF VAR hBuffer    AS WIDGET-HANDLE NO-UNDO.
DEF VAR hField     AS HANDLE NO-UNDO.

DEF BUFFER BT-CrCards FOR T-CrCards.

CREATE X-NODEREF LH_ADR.
CREATE X-NODEREF LH_ADRVAL.
CREATE X-NODEREF LH_ROOTADR.

CREATE T-CrCards.
LH_PARENT:GET-CHILD(LH_ROOTADR,LI_LEVEL).
DO LI_NUMADR = 1 TO LH_ROOTADR:NUM-CHILDREN:
    LH_ROOTADR:GET-CHILD(LH_ADR,LI_NUMADR).
    IF (LH_ADR:SUBTYPE = "ELEMENT") AND (LH_ADR:NAME <> "#text") THEN DO:
        IF (LH_ADR:NUM-CHILDREN > 0) THEN DO:
            LH_ADR:GET-CHILD(LH_ADRVAL,1).
            LC_VALUE = LH_ADRVAL:NODE-VALUE.
        END.
        ELSE LC_VALUE = "".

        ASSIGN hBuffer  = BUFFER T-CrCards:HANDLE 
               hField   = hBuffer:BUFFER-FIELD(UPPER(TRIM(LH_Adr:NAME))) NO-ERROR . /*Field Name in T-CrCards*/

        IF hField = ? THEN NEXT.
        IF ERROR-STATUS:ERROR THEN DO:
            RETURN "GetCrCards:ERROR:CrCards Field Name is wrong" .
        END.
        IF TRIM(STRING(LC_VALUE)) = "" THEN DO: 
            RETURN "GetCrCards:ERROR:CrCards"  + STRING(hField) + " is empty " .
        END.
        IF TRIM(LH_Adr:NAME) = "CC_SEQ" THEN DO:
            FIND BT-CrCards WHERE BT-CrCards.PIN     = T-CrCards.PIN
                              AND BT-CrCards.CC_SEQ = INT(TRIM(STRING(LC_VALUE))) NO-LOCK NO-ERROR.
            IF AVAIL BT-CrCards THEN DO:
                DELETE T-CrCards.
                RETURN "".
            END.
        END.
        IF hField:DATA-TYPE = "DATE" THEN DO:
            ASSIGN LC_Value = Custom_Date(TRIM(STRING(LC_Value))) NO-ERROR.
            IF ERROR-STATUS:ERROR THEN DO:
               RETURN "GetCrCards :ERROR:Date" .
            END.
        END.
        ASSIGN hField:BUFFER-VALUE = TRIM(STRING(LC_VALUE)) NO-ERROR. /*Field Value*/
        IF ERROR-STATUS:ERROR THEN DO:
            RETURN "GetCrCards:ERROR:CrCards Incompatible Data Types"  + hField:NAME  + " " + LC_VAlue .
        END.

      
    END.
END.
IF NOT AVAIL T-CrCards THEN RETURN "Error-CrCards".

IF VALID-HANDLE(LH_ADR)     THEN DELETE OBJECT LH_ADR.
IF VALID-HANDLE(LH_ADRVAL)  THEN DELETE OBJECT LH_ADRVAL.
IF VALID-HANDLE(LH_ROOTADR) THEN DELETE OBJECT LH_ROOTADR.
IF VALID-HANDLE(hField)     THEN DELETE OBJECT hField.
IF VALID-HANDLE(hBuffer)    THEN DELETE OBJECT hBuffer.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDepNo C-Win 
PROCEDURE GetDepNo :
/*Replaced by GetValues*/
/*DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUM          AS INT    NO-UNDO.
DEF VAR LH_ROOTMSMADEP AS HANDLE NO-UNDO.
DEF VAR LH_MSMADEP     AS HANDLE NO-UNDO.
DEF VAR LH_MSMADEPVAL  AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_MSMADEP.
CREATE X-NODEREF LH_MSMADEPVAL.
CREATE X-NODEREF LH_ROOTMSMADEP.

LI_DEPNO = 0 .
LH_PARENT:GET-CHILD(LH_ROOTMSMADEP,LI_LEVEL).
DO LI_NUM = 1 TO LH_ROOTMSMADEP:NUM-CHILDREN:
  LH_ROOTMSMADEP:GET-CHILD(LH_MSMADEP,LI_NUM).
  IF (LH_MSMADEP:SUBTYPE = "ELEMENT") AND (LH_MSMADEP:NAME <> "#text") THEN DO:
      IF (LH_MSMADEP:NUM-CHILDREN > 0) THEN DO:
            LH_MSMADEP:GET-CHILD(LH_MSMADEPVAL,1).
            LC_VALUE = LH_MSMADEPVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".
      CASE UPPER(TRIM(LH_MSMADEP:NAME)):
          WHEN "DEP_NO" THEN DO:
              ASSIGN LI_DEPNO = INT(TRIM(STRING(LC_VALUE))).
          END.
      END CASE.
  END.
END.

DELETE OBJECT LH_MSMADEP.
DELETE OBJECT LH_MSMADEPVAL.
DELETE OBJECT LH_ROOTMSMADEP.*/
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetEntity C-Win 
PROCEDURE GetEntity :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO .

DEF VAR LH_ROOTPER AS HANDLE NO-UNDO.
DEF VAR LH_VALPER  AS HANDLE NO-UNDO.
DEF VAR LI_NUMREL  AS INT    NO-UNDO.
DEF VAR LI_NUMPER  AS INT    NO-UNDO.

CREATE X-NODEREF LH_ROOTPER.
CREATE X-NODEREF LH_VALPER.

/*RUN CLEANPERSONS.*/

LH_PARENT:GET-CHILD(LH_ROOTPER,LI_LEVEL).
IF (LH_ROOTPER:SUBTYPE = "ELEMENT") AND (UPPER(LH_ROOTPER:NAME) = "ENTITY") THEN DO:
    DO LI_NUMPER = 1 TO LH_ROOTPER:NUM-CHILDREN:
       LH_ROOTPER:GET-CHILD(LH_VALPER,LI_NUMPER).
       IF (LH_VALPER:SUBTYPE = "ELEMENT") AND (LH_VALPER:NAME <> "#text") THEN DO:
           CASE UPPER(LH_VALPER:NAME):
               WHEN "ADDRESS" THEN DO:
                   RUN GetAddress(LH_ROOTPER,LI_NUMPER).
               END.
               WHEN  "RELATION" THEN DO:
                   RUN GetRelation(LH_ROOTPER,LI_NUMPER).
               END.
               WHEN "PERSONS" THEN DO:
                   RUN GetPersons(LH_ROOTPER,LI_NUMPER).
                   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
               END.
               WHEN "CRCARDS" THEN DO:
                   RUN GetCrCards(LH_ROOTPER,LI_NUMPER).
                   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
               END.
           END CASE.
       END. /*ELEMENT AND <> #TEXT*/
    END. /*DO NUM-ENTRIES*/
END.   /*IF entity*/

IF VALID-HANDLE(LH_ROOTPER) THEN DELETE OBJECT LH_ROOTPER.
IF VALID-HANDLE(LH_VALPER)  THEN DELETE OBJECT LH_VALPER.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFieldNo C-Win 
PROCEDURE GetFieldNo :
/*Replaced by GetValues*/
/*DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUM          AS INT    NO-UNDO.
DEF VAR LH_ROOTPOLSDATA AS HANDLE NO-UNDO.
DEF VAR LH_POLSDATA     AS HANDLE NO-UNDO.
DEF VAR LH_POLSDATAVAL  AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_POLSDATA.
CREATE X-NODEREF LH_POLSDATAVAL.
CREATE X-NODEREF LH_ROOTPOLSDATA.

LI_FIELDNO = 0 .
LH_PARENT:GET-CHILD(LH_ROOTPOLSDATA,LI_LEVEL).
DO LI_NUM = 1 TO LH_ROOTPOLSDATA:NUM-CHILDREN:
  LH_ROOTPOLSDATA:GET-CHILD(LH_POLSDATA,LI_NUM).
  IF (LH_POLSDATA:SUBTYPE = "ELEMENT") AND (LH_POLSDATA:NAME <> "#text") THEN DO:
      IF (LH_POLSDATA:NUM-CHILDREN > 0) THEN DO:
            LH_POLSDATA:GET-CHILD(LH_POLSDATAVAL,1).
            LC_VALUE = LH_POLSDATAVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".
      CASE UPPER(TRIM(LH_POLSDATA:NAME)):
          WHEN "FIELDNO" THEN DO:
              ASSIGN LI_FIELDNO = INT(TRIM(STRING(LC_VALUE))).
          END.
      END CASE.
  END.
END.

DELETE OBJECT LH_POLSDATA.
DELETE OBJECT LH_POLSDATAVAL.
DELETE OBJECT LH_ROOTPOLSDATA.*/

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFile C-Win 
PROCEDURE GetFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE  NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT     NO-UNDO.

DEF VAR LI_NUMPER  AS INT    NO-UNDO.
DEF VAR LH_ROOTPER AS HANDLE NO-UNDO.
DEF VAR LH_PER     AS HANDLE NO-UNDO.
DEF VAR LH_PERVAL  AS HANDLE NO-UNDO.
DEF VAR hField     AS HANDLE NO-UNDO.
DEF VAR hBuffer    AS WIDGET-HANDLE NO-UNDO.

DEF BUFFER BT-File FOR T-File.
CREATE X-NODEREF LH_PER.
CREATE X-NODEREF LH_PERVAL.
CREATE X-NODEREF LH_ROOTPER.

LH_PARENT:GET-CHILD(LH_ROOTPER,LI_LEVEL).
CREATE T-File. 
DO LI_NUMPER = 1 TO LH_ROOTPER:NUM-CHILDREN:
  LH_ROOTPER:GET-CHILD(LH_PER,LI_NUMPER).
  IF (LH_PER:SUBTYPE = "ELEMENT") AND (LH_PER:NAME <> "#text") THEN DO:
      IF (LH_PER:NUM-CHILDREN > 0) THEN DO:
            LH_PER:GET-CHILD(LH_PERVAL,1). 
            LC_VALUE = LH_PERVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".

      ASSIGN hBuffer  = BUFFER T-File:HANDLE 
             hField   = hBuffer:BUFFER-FIELD(UPPER(TRIM(LH_PER:NAME))) NO-ERROR . /*Field Name in T-File*/
      IF hField = ? THEN NEXT.
      IF ERROR-STATUS:ERROR THEN DO:
          RETURN "GetFile:ERROR:File Field Name is wrong" .
      END.
      IF TRIM(STRING(LC_VALUE)) = "" THEN DO:
          RETURN "GetFile:ERROR:File"  + STRING(hField) + " is empty " .
      END.
      ASSIGN hField:BUFFER-VALUE = TRIM(STRING(LC_VALUE)) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
          RETURN "GetFile:ERROR:File Incompatible Data Types" .
      END.
  END. /*ELSE DO IF PERSONS*/
END.
IF NOT AVAIL T-File THEN RETURN "Error". /*Created at the beginning*/
ASSIGN LC_FilePath = SUBSTR(xmlfile,1,INDEX(xmlfile,ENTRY(NUM-ENTRIES(xmlfile,"\"),xmlfile,"\")) - 1 ).
ASSIGN T-File.NAME = LC_FilePath  + T-File.NAME . 

FIND BT-File WHERE BT-File.Type  = T-File.Type
               AND BT-File.Name  = T-File.Name
               AND BT-File.SIZE  = T-File.SIZE NO-LOCK NO-ERROR.
IF NOT AVAIL BT-File THEN /*Created more than once*/
        RETURN "Error in Header File!" .


IF VALID-HANDLE(LH_Per)     THEN DELETE OBJECT LH_PER.
IF VALID-HANDLE(LH_PERVAL)  THEN DELETE OBJECT LH_PERVAL.
IF VALID-HANDLE(LH_ROOTPER) THEN DELETE OBJECT LH_ROOTPER.
IF VALID-HANDLE(hField)     THEN DELETE OBJECT hField.
IF VALID-HANDLE(hBuffer)    THEN DELETE OBJECT hBuffer.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetFiles C-Win 
PROCEDURE GetFiles :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO .

DEF VAR LH_ROOTPER AS HANDLE NO-UNDO.
DEF VAR LH_VALPER  AS HANDLE NO-UNDO.
DEF VAR LI_NUMREL  AS INT    NO-UNDO.
DEF VAR LI_NUMPER  AS INT    NO-UNDO.

CREATE X-NODEREF LH_ROOTPER.
CREATE X-NODEREF LH_VALPER.

LH_PARENT:GET-CHILD(LH_ROOTPER,LI_LEVEL).
IF (LH_ROOTPER:SUBTYPE = "ELEMENT") AND (UPPER(LH_ROOTPER:NAME) = "FILES") THEN DO:
    DO LI_NUMPER = 1 TO LH_ROOTPER:NUM-CHILDREN:
       LH_ROOTPER:GET-CHILD(LH_VALPER,LI_NUMPER).
       IF (LH_VALPER:SUBTYPE = "ELEMENT") AND (LH_VALPER:NAME <> "#text") THEN DO:
           CASE UPPER(LH_VALPER:NAME):
               WHEN "FILE" THEN DO:
                   RUN GetFile(LH_ROOTPER,LI_NUMPER).
                   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
               END.
           END CASE.
       END. /*ELEMENT AND <> #TEXT*/
    END. /*DO NUM-ENTRIES*/
END.   /*IF entity*/

IF VALID-HANDLE(LH_ROOTPER) THEN DELETE OBJECT LH_ROOTPER.
IF VALID-HANDLE (LH_VALPER) THEN DELETE OBJECT LH_VALPER.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetInsPIN C-Win 
PROCEDURE GetInsPIN :
/*Replaced by GetValues*/
/*DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUM          AS INT    NO-UNDO.
DEF VAR LH_ROOTMSMADEP AS HANDLE NO-UNDO.
DEF VAR LH_MSMADEP     AS HANDLE NO-UNDO.
DEF VAR LH_MSMADEPVAL  AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_MSMADEP.
CREATE X-NODEREF LH_MSMADEPVAL.
CREATE X-NODEREF LH_ROOTMSMADEP.

LI_DEPNO = 0 .
LH_PARENT:GET-CHILD(LH_ROOTMSMADEP,LI_LEVEL).
DO LI_NUM = 1 TO LH_ROOTMSMADEP:NUM-CHILDREN:
  LH_ROOTMSMADEP:GET-CHILD(LH_MSMADEP,LI_NUM).
  IF (LH_MSMADEP:SUBTYPE = "ELEMENT") AND (LH_MSMADEP:NAME <> "#text") THEN DO:
      IF (LH_MSMADEP:NUM-CHILDREN > 0) THEN DO:
            LH_MSMADEP:GET-CHILD(LH_MSMADEPVAL,1).
            LC_VALUE = LH_MSMADEPVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".
      CASE UPPER(TRIM(LH_MSMADEP:NAME)):
          WHEN "PIN" THEN DO:
              ASSIGN LI_InsPin = INT(TRIM(STRING(LC_VALUE))).
              FIND PERFORID WHERE PERFORID.SOURCEPIN = LI_SRCPIN
                                AND PERFORID.PERSONID  = TRIM(STRING(LI_InsPin)) NO-LOCK NO-ERROR.
                IF NOT AVAILABLE PERFORID  THEN RETURN "Pin could not be found in Persons foreign ID Table ".
              ASSIGN LI_InsPin = Perforid.Pin.
              /*MESSAGE "Clo GetInsPin Pin " Perforid.Pin "Person ID "  PERFORID.PERSONID.*/
          END.
      END CASE.
  END.
END.

DELETE OBJECT LH_MSMADEP.
DELETE OBJECT LH_MSMADEPVAL.
DELETE OBJECT LH_ROOTMSMADEP.*/
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetPersons C-Win 
PROCEDURE GetPersons :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE  NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT     NO-UNDO.

DEF VAR LI_NUMPER  AS INT    NO-UNDO.
DEF VAR LH_ROOTPER AS HANDLE NO-UNDO.
DEF VAR LH_PER     AS HANDLE NO-UNDO.
DEF VAR LH_PERVAL  AS HANDLE NO-UNDO.

DEF VAR hBuffer    AS WIDGET-HANDLE NO-UNDO.
DEF VAR hField     AS HANDLE NO-UNDO.

DEF BUFFER BT-Persons FOR T-Persons.

CREATE X-NODEREF LH_PER.
CREATE X-NODEREF LH_PERVAL.
CREATE X-NODEREF LH_ROOTPER.

/*RUN CleanPersons.*/
CREATE T-Persons.
LH_PARENT:GET-CHILD(LH_ROOTPER,LI_LEVEL).
DO LI_NUMPER = 1 TO LH_ROOTPER:NUM-CHILDREN:
    LH_ROOTPER:GET-CHILD(LH_PER,LI_NUMPER).
    IF (LH_PER:SUBTYPE = "ELEMENT") AND (LH_PER:NAME <> "#text") THEN DO:
        IF (LH_PER:NUM-CHILDREN > 0) THEN DO:
            LH_PER:GET-CHILD(LH_PERVAL,1).
            LC_VALUE = LH_PERVAL:NODE-VALUE.
        END.
        ELSE LC_VALUE = "".

        ASSIGN hBuffer  = BUFFER T-Persons:HANDLE 
               hField   = hBuffer:BUFFER-FIELD(UPPER(TRIM(LH_Per:NAME))) NO-ERROR . /*Field Name in T-Address*/  
    
        IF hField = ? THEN NEXT.
        IF ERROR-STATUS:ERROR THEN DO:
            RETURN "GetPersons:ERROR:Persons Field Name is wrong" .
        END.
        /* IF TRIM(STRING(LC_VALUE)) = "" THEN DO: /*Not all fields are mandatory*/
              RETURN "GetAddress:ERROR:Address"  + STRING(hField) + " is empty " .
        END. */
        IF TRIM(LH_Per:NAME) = "PIN" THEN DO:
            FIND BT-PERSONS WHERE BT-PERSONS.PIN = INT(TRIM(STRING(LC_VALUE))) NO-LOCK NO-ERROR.
            IF AVAIL BT-PERSONS THEN DO:
                DELETE T-PERSONS.
                RETURN "".
            END.
        END.
        IF hField:DATA-TYPE = "DATE" THEN DO:
            ASSIGN LC_Value = Custom_Date(TRIM(STRING(LC_Value))) NO-ERROR.
            IF ERROR-STATUS:ERROR THEN DO:
               RETURN "GetPersons:ERROR:Date" + STRING(T-Persons.Pin).
            END.
        END.
        ASSIGN hField:BUFFER-VALUE = TRIM(STRING(LC_VALUE)) NO-ERROR. /*Field Value*/
        IF ERROR-STATUS:ERROR THEN DO:
            RETURN "GetPersons:ERROR:Persons Incompatible Data Types" + hField:NAME  + " " + LC_VAlue .
        END.
    END. 
END.

IF NOT AVAIL T-Persons THEN RETURN "NO-PERSONS".

IF T-Persons.PIN = 0 THEN
    RETURN "GetPersons:ERROR:Pin: " + STRING(T-Persons.PIN).

IF LOOKUP(T-Persons.Gender,"M,F,B,I,O,G,J") = 0 THEN
    RETURN "GetPersons:ERROR:Gender " + STRING(T-Persons.PIN).

IF T-Persons.FirstName = "" THEN
    RETURN "GetPersons:ERROR:First Name is empty " + STRING(T-Persons.PIN).

IF LOOKUP(T-Persons.MARITAL,"1,2,3,4,5,9") = 0 AND T-Persons.MARITAL <> "" THEN
    RETURN "GetPersons:ERROR:Marital " + STRING(T-Persons.PIN).

IF T-Persons.ID_TYPE <> "" AND INDEX("1239",T-Persons.ID_TYPE) = 0 THEN
    RETURN "GetPersons:ERROR:IDTYPE " + STRING(T-Persons.PIN). 

IF LOOKUP(T-Persons.EDUCLEVEL,"P,C,S,A,H") = 0 AND T-Persons.EDUCLEVEL <> "" THEN
    RETURN "GetPersons:ERROR:Education " + STRING(T-Persons.PIN).

IF LOOKUP(T-Persons.Cor_Lang,"0,1,2") = 0  THEN
    RETURN "GetPersons:ERROR Language " + STRING(T-Persons.PIN).

FIND CODES WHERE CODES.TBL_NAME = "_COUNTRIES"
             AND CODES.CODE     = T-Persons.NATIONALITY NO-LOCK NO-ERROR.
IF T-Persons.Nationality  <> "" AND NOT AVAIL CODES  THEN
    RETURN "GetPersons:ERROR:NATIONALITY  " + STRING(T-Persons.PIN).
    
/*ASSIGN T-Persons.STATUS_DATE = DATE(Custom_Date(TRIM(STRING(T-Persons.STATUS_DATE)))) NO-ERROR.
IF ERROR-STATUS:ERROR THEN
    RETURN "GetPersons:ERROR:Status Date" + STRING(T-Persons.Pin).
    
ASSIGN T-Persons.IN_DATE     = DATE(Custom_Date(TRIM(STRING(T-Persons.IN_DATE)))) NO-ERROR.
IF ERROR-STATUS:ERROR  THEN
    RETURN "GetPersons:ERROR:In Date" + STRING(T-Persons.Pin).
  */
IF T-Persons.COL_Adr = 0 THEN
    RETURN "GetPersons:ERROR: Collection Address " + STRING(T-Persons.Pin).
    
IF VALID-HANDLE(LH_Per)     THEN DELETE OBJECT LH_PER.
IF VALID-HANDLE(LH_PERVAL)  THEN DELETE OBJECT LH_PERVAL.
IF VALID-HANDLE(LH_ROOTPER) THEN DELETE OBJECT LH_ROOTPER.
IF VALID-HANDLE(hField)     THEN DELETE OBJECT hField.
IF VALID-HANDLE(hBuffer)    THEN DELETE OBJECT hBuffer.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetPolicies C-Win 
PROCEDURE GetPolicies :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUMTRANS       AS INT    NO-UNDO.
DEF VAR LC_RECNAME        AS CHAR   NO-UNDO.
DEF VAR LC_DYNReturn      AS CHAR   NO-UNDO.

DEF VAR LH_TYPE           AS HANDLE NO-UNDO.
DEF VAR LH_ROOTPOLICY     AS HANDLE NO-UNDO.
DEF VAR LH_POLICYVAL      AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_TYPE  .
CREATE X-NODEREF LH_ROOTPOLICY.
CREATE X-NODEREF LH_POLICYVAL.

LC_TYPE = "".
LH_PARENT:GET-CHILD(LH_ROOTPOLICY,LI_LEVEL).

MAIN-TRANS:
DO TRANSACTION
   ON ERROR  UNDO MAIN-TRANS, RETURN "ERROR"
   ON ENDKEY UNDO MAIN-TRANS, RETURN "ERROR"
   ON QUIT   UNDO MAIN-TRANS, RETURN "ERROR"
   ON STOP   UNDO MAIN-TRANS, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

IF (LH_ROOTPOLICY:SUBTYPE = "ELEMENT") AND (UPPER(LH_ROOTPOLICY:NAME) = "TRANSACTION") THEN DO:
    DO LI_NUMTRANS = 1 TO LH_ROOTPOLICY:NUM-CHILDREN:
       LH_ROOTPOLICY:GET-CHILD(LH_POLICYVAL,LI_NUMTRANS).
       IF (LH_POLICYVAL:SUBTYPE = "ELEMENT") AND (LH_POLICYVAL:NAME <> "#text") THEN DO:
           CASE UPPER(LH_POLICYVAL:NAME):
               WHEN "TYPE" THEN DO:
                   IF (LH_POLICYVAL:NUM-CHILDREN > 0) THEN DO:
                       LH_POLICYVAL:GET-CHILD(LH_TYPE,1).
                       LC_TYPE = LH_TYPE:NODE-VALUE.
                   END.
                   ELSE DO:
                       MESSAGE "THE TYPE IS MISSING, FILE CORRUPTED".
                       UNDO MAIN-TRANS, RETURN "TYPE MISSING".
                   END.
               END.

               WHEN "POLICY" OR WHEN "EXTRADATA" OR WHEN "UWQANSWER" THEN DO:
               END.
               OTHERWISE DO:
                   LC_RECNAME = LH_POLICYVAL:NAME.
                   IF LC_TYPE <> "" THEN  DO:
                      RUN READ_File(INPUT LH_POLICYVAL:NAME,LH_ROOTPOLICY,LI_NUMTRANS).
                      IF RETURN-VALUE <> "" THEN DO:
                         /*IF RETURN-VALUE = "Error Transaction" THEN UNDO MAIN-TRANS,RETURN RETURN-VALUE .*/
                         IF INDEX(RETURN-VALUE,"Error Transaction") > 0 THEN UNDO MAIN-TRANS,RETURN RETURN-VALUE .
                         RETURN RETURN-VALUE  .
                      END.
                   END.
                   ELSE DO:
                        RUN CheckPolicy(LH_ROOTPOLICY,LI_NUMTRANS). /*FOR FILLING THE ERRORS?*/
                        UNDO MAIN-TRANS , RETURN "PROPOSAL NOT IMPORTED,TRANSACTION TYPE IS MISSING".
                  END.
               END.
           END CASE.
       END.
    END.
    LC_DYNReturn = DYNAMIC-FUNCTION("CRCVR_" + LC_RECNAME) NO-ERROR. /*if not found then the function returns ? */ 
    IF LC_DYNReturn <> "" AND LC_DYNReturn <> ? THEN RETURN LC_DYNReturn.
END.
END.  /* TRANSACTION */
IF VALID-HANDLE(LH_ROOTPOLICY) THEN DELETE OBJECT LH_ROOTPOLICY.
IF VALID-HANDLE(LH_POLICYVAL)  THEN DELETE OBJECT LH_POLICYVAL.
IF VALID-HANDLE(lh_type)       THEN DELETE OBJECT lh_type.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetQuery C-Win 
PROCEDURE GetQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*CELINE*/
DEF INPUT PARAM PC_TblName AS CHAR NO-UNDO.

DEF VAR LC_Index  AS CHAR NO-UNDO.
DEF VAR LC_IndexFields  AS CHAR NO-UNDO.
DEF VAR I               AS INT  NO-UNDO.
DEF VAR LC_Field        AS CHAR NO-UNDO.
DEF VAR li_Lookup       AS INT  NO-UNDO.
DEF VAR LC_FieldValue   AS CHAR NO-UNDO.

ASSIGN LC_Values    = ""
       LC_VarFields = "" 
       LC_Query     = "".

ASSIGN LC_Values = STRING(Li_SerNo) + ",1," + STRING(Li_FieldNo) + ", '" + LC_Cover + "' ," + STRING(Li_DepNo) + "," + STRING(Li_DepNo)
                 + ", '" + LC_Product + "' , '" +  LC_PolSpclType + "' ," +  STRING(LI_PolSpclRecNo) + "," + STRING(ll_PolspclUserDefined) 
                 + "," + STRING(Li_InsPIN) + "," + STRING(Li_Serno) + ",1, " + "'0'" 
       LC_VarFields = "Pol_SerNo,Sma_No,FieldNo,Cover,CertNo,Dep_No,Product,RecType,RecNo,USERDEFINED,PIN,Policy_No,RiskSeq,Rec_Type".


FIND CODES WHERE CODES.TBL_NAME = "_POS-TBLINDEX"
             AND CODES.CODE     = PC_TBLNAME NO-LOCK NO-ERROR.
IF NOT AVAIL CODES THEN DO:
    
    MESSAGE "Codes Table is not available ! " SKIP PC_TblName
            "Please contact your administrator . "
        VIEW-AS ALERT-BOX ERROR.
    RETURN "Error".
END.
ASSIGN LC_Index = Codes.Eng_Full.
/*RUN FindPrimaryIndex.*/

FIND _File WHERE _File._File-Name = PC_TblName NO-LOCK NO-ERROR.
IF NOT AVAIL _File  THEN DO :
    MESSAGE "Table " PC_TblName " not available ! "
        VIEW-AS ALERT-BOX ERROR.
    RETURN "NO-FILE".
END.
FIND _Index WHERE _Index._File-Recid = RECID(_File)
              AND _Index._Index-Name = LC_Index NO-LOCK NO-ERROR.
IF NOT AVAIL _Index THEN DO:
    MESSAGE "Wrong Index for table " PC_TblName 
        VIEW-AS ALERT-BOX ERROR.
    RETURN "NO-INDEX".
END.


FOR EACH _Index-Field WHERE _Index-Field._Index-RecId = RECID(_Index) NO-LOCK,
    EACH _Field       WHERE RECID(_Field)             = _Index-Field._Field-RecId NO-LOCK :
    
    ASSIGN LC_IndexFields = LC_IndexFields + "," + _Field._Field-Name .
END.
ASSIGN LC_IndexFields = SUBSTR(LC_IndexFields,2).

DO I = 1 TO NUM-ENTRIES(LC_IndexFields) :
    ASSIGN LC_Field      = ENTRY(I,LC_IndexFields)
           Li_Lookup     = LOOKUP(LC_Field,LC_VarFields) 
           LC_FieldValue = ENTRY(Li_Lookup,LC_Values) .
    IF LC_Query = "" THEN DO:
        ASSIGN LC_Query = ' WHERE ' + LC_Field  + ' = ' + LC_FieldValue.
    END.
    ELSE DO:
        ASSIGN LC_Query = LC_Query + ' AND ' + LC_Field + ' = ' + LC_FieldValue. 
    END.
END.
ASSIGN LC_Query = 'FOR EACH ' + PC_TblName + LC_Query.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetRelation C-Win 
PROCEDURE GetRelation :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUMREL  AS INT    NO-UNDO.
DEF VAR LH_ROOTREL AS HANDLE NO-UNDO.
DEF VAR LH_REL     AS HANDLE NO-UNDO.
DEF VAR LH_RELVAL  AS HANDLE NO-UNDO.
DEF VAR hBuffer    AS WIDGET-HANDLE NO-UNDO.
DEF VAR hField     AS HANDLE NO-UNDO.

DEF BUFFER BT-Relations FOR Temp-Relations.

CREATE X-NODEREF LH_REL.
CREATE X-NODEREF LH_RELVAL.
CREATE X-NODEREF LH_ROOTREL.

/*RUN CLEANRELATIONS.*/
CREATE Temp-Relations.
LH_PARENT:GET-CHILD(LH_ROOTREL,LI_LEVEL).
DO LI_NUMREL = 1 TO LH_ROOTREL:NUM-CHILDREN:
  LH_ROOTREL:GET-CHILD(LH_REL,LI_NUMREL).
  IF (LH_REL:SUBTYPE = "ELEMENT") AND (LH_REL:NAME <> "#text") THEN DO:
      IF (LH_REL:NUM-CHILDREN > 0) THEN DO:
            LH_REL:GET-CHILD(LH_RELVAL,1).
            LC_VALUE = LH_RELVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".

      ASSIGN hBuffer  = BUFFER Temp-Relations:HANDLE 
             hField   = hBuffer:BUFFER-FIELD(UPPER(TRIM(LH_Rel:NAME))) NO-ERROR . /*Field Name in T-Address*/
      IF hField = ? THEN NEXT.

      IF ERROR-STATUS:ERROR THEN DO:
          RETURN "GetRelation:ERROR:Relation Field Name is wrong" .
      END.
      IF TRIM(STRING(LC_VALUE)) = "" THEN DO: 
          RETURN "GetRelation:ERROR:Relation"  + STRING(hField) + " is empty " .
      END. 
      IF TRIM(LH_Rel:NAME) = "To_PIN" THEN DO:
          FIND BT-Relations WHERE BT-Relations.PIN     = Temp-Relations.PIN
                              AND BT-Relations.TO_PIN  = INT(TRIM(STRING(LC_VALUE))) NO-LOCK NO-ERROR.
          IF AVAIL BT-Relations THEN DO:
              DELETE Temp-Relations.
              RETURN "".
          END.
      END.

      ASSIGN hField:BUFFER-VALUE = TRIM(STRING(LC_VALUE)) NO-ERROR. /*Field Value*/
      IF ERROR-STATUS:ERROR THEN DO:
          RETURN "GetRelations:ERROR:Relation Incompatible Data Types" .
      END.
  END.
END.
IF NOT AVAIL Temp-Relations THEN RETURN "Temp-Relations".

IF VALID-HANDLE(LH_Rel)      THEN DELETE OBJECT LH_REL.
IF VALID-HANDLE(LH_RELVAL)   THEN DELETE OBJECT LH_RELVAL.
IF VALID-HANDLE(LH_ROOTREL)  THEN DELETE OBJECT LH_ROOTREL.
IF VALID-HANDLE(hField)      THEN DELETE OBJECT hField.
IF VALID-HANDLE(hBuffer)     THEN DELETE OBJECT hBuffer.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetSpclType C-Win 
PROCEDURE GetSpclType :
/*Replaced by GetValues*/
/*DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUM          AS INT    NO-UNDO.
DEF VAR LH_ROOTPOLSPCL AS HANDLE NO-UNDO.
DEF VAR LH_POLSPCL     AS HANDLE NO-UNDO.
DEF VAR LH_POLSPCLVAL  AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_POLSPCL.
CREATE X-NODEREF LH_POLSPCLVAL.
CREATE X-NODEREF LH_ROOTPOLSPCL.

LI_DEPNO = 0 .
LH_PARENT:GET-CHILD(LH_ROOTPOLSPCL,LI_LEVEL).
DO LI_NUM = 1 TO LH_ROOTPOLSPCL:NUM-CHILDREN:
  LH_ROOTPOLSPCL:GET-CHILD(LH_POLSPCL,LI_NUM).
  IF (LH_POLSPCL:SUBTYPE = "ELEMENT") AND (LH_POLSPCL:NAME <> "#text") THEN DO:
      IF (LH_POLSPCL:NUM-CHILDREN > 0) THEN DO:
            LH_POLSPCL:GET-CHILD(LH_POLSPCLVAL,1).
            LC_VALUE = LH_POLSPCLVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".
      CASE UPPER(TRIM(LH_POLSPCL:NAME)):
          WHEN "RECTYPE" THEN DO:
              ASSIGN LC_PolSpclType = TRIM(STRING(LC_VALUE)).
          END.
          WHEN "RECNO" THEN DO:
              ASSIGN LI_PolSpclRecno = INT(TRIM(STRING(LC_VALUE))).
          END.
          WHEN "USERDEFINED" THEN DO:
              ASSIGN LL_PolSpclUserDefined = LOGICAL(INT(TRIM(LC_Value)),"yes/no").
          END.
          WHEN "RECTYPE" THEN DO:
             ASSIGN LC_PolSpclType = TRIM(STRING(LC_VALUE)).
          END.
      END CASE.
  END.
END.

DELETE OBJECT LH_POLSPCL.
DELETE OBJECT LH_POLSPCLVAL.
DELETE OBJECT LH_ROOTPOLSPCL.*/

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetTransactions C-Win 
PROCEDURE GetTransactions :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUMTRN         AS INT     NO-UNDO.
DEF VAR LH_ROOTTRN        AS HANDLE  NO-UNDO.
DEF VAR LH_TRNVAL         AS HANDLE  NO-UNDO.

CREATE X-NODEREF LH_ROOTTRN.
CREATE X-NODEREF LH_TRNVAL.

LH_PARENT:GET-CHILD(LH_ROOTTRN,LI_LEVEL).
IF (LH_ROOTTRN:SUBTYPE = "ELEMENT") AND (UPPER(LH_ROOTTRN:NAME) =   "TRANSACTIONS") THEN DO:
    DO LI_NUMTRN = 1 TO LH_ROOTTRN:NUM-CHILDREN:
       LH_ROOTTRN:GET-CHILD(LH_TRNVAL,LI_NUMTRN).
       IF (LH_TRNVAL:SUBTYPE = "ELEMENT") AND (LH_TRNVAL:NAME <> "#text") THEN DO:
           IF (UPPER(TRIM(LH_TRNVAL:NAME)) = "TRANSACTION") THEN DO:
               RUN GETPOLICIES(LH_ROOTTRN,LI_NUMTRN).
               IF RETURN-VALUE <> "" THEN DO:
                  CREATE T-ERRORS.
                  ASSIGN T-ERRORS.T-PROD  = "<PRODUCT>" + (IF LC_PRODUCT <> "" THEN LC_PRODUCT ELSE "DQ") + "</PRODUCT>"
                         T-ERRORS.T-POLNO = "<POLICYNO>" + STRING(LI_POLNO) + "</POLICYNO>"
                         T-ERRORS.T-ERROR = "<ERROR>" + RETURN-VALUE +      "</ERROR>".
                  FIND T-TRANS WHERE T-TRANS.TR-PROD  = LC_PRODUCT
                                 AND T-TRANS.TR-POLNO = LI_POLNO NO-ERROR.
                  IF AVAIL T-TRANS  THEN ASSIGN T-TRANS.TR-STAT = "ERROR".
               END.
               ELSE DO:
                   FIND T-TRANS WHERE T-TRANS.TR-PROD  = LC_PRODUCT
                                  AND T-TRANS.TR-POLNO = LI_POLNO NO-ERROR.
                   IF AVAIL T-TRANS  THEN DO:
                       CASE LC_TYPE :
                           WHEN  "NEW" THEN ASSIGN T-TRANS.TR-STAT = (IF LC_OriginalStatus = "B" THEN "Born Dead " ELSE  "ISSUED").
                           WHEN "PROP" THEN ASSIGN T-TRANS.TR-STAT = "PROP.CREATED".
                       END CASE.
                   END.
               END.
           END.
       END.
    END.
END.

IF VALID-HANDLE(LH_ROOTTRN) THEN DELETE OBJECT LH_ROOTTRN.
IF VALID-HANDLE(LH_TRNVAL)  THEN DELETE OBJECT LH_TRNVAL.

{&OPEN-QUERY-BR-TRANS}

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetValues C-Win 
PROCEDURE GetValues :
/*CELINE*/
DEF INPUT PARAM LH_PARENT AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL  AS INT    NO-UNDO.

DEF VAR LI_NUM       AS INT    NO-UNDO.
DEF VAR LH_ROOTTABLE AS HANDLE NO-UNDO.
DEF VAR LH_TABLE     AS HANDLE NO-UNDO.
DEF VAR LH_TABLEVAL  AS HANDLE NO-UNDO.

CREATE X-NODEREF LH_TABLE.
CREATE X-NODEREF LH_TABLEVAL.
CREATE X-NODEREF LH_ROOTTABLE.

ASSIGN LI_FIELDNO       = 0 
       LC_COVER         = ""
       LI_DEPNO         = 0 
       LI_InsPin        = 0
       LC_PolSpclType   = ""
       LI_PolSpclRecno  = 0 
       LC_PolSpclType   = ""
       LL_PolSpclUserDefined = NO .

LH_PARENT:GET-CHILD(LH_ROOTTABLE,LI_LEVEL).
DO LI_NUM = 1 TO LH_ROOTTABLE:NUM-CHILDREN:
  LH_ROOTTABLE:GET-CHILD(LH_TABLE,LI_NUM).
  IF (LH_TABLE:SUBTYPE = "ELEMENT") AND (LH_TABLE:NAME <> "#text") THEN DO:
      IF (LH_TABLE:NUM-CHILDREN > 0) THEN DO:
            LH_TABLE:GET-CHILD(LH_TABLEVAL,1).
            LC_VALUE = LH_TABLEVAL:NODE-VALUE.
      END.
      ELSE LC_VALUE = "".
      CASE UPPER(TRIM(LH_TABLE:NAME)):
          WHEN "FIELDNO" THEN DO:
              ASSIGN LI_FIELDNO = INT(TRIM(STRING(LC_VALUE))).
          END.
          WHEN "COVER" THEN DO:
              ASSIGN LC_COVER   = TRIM(STRING(LC_VALUE)).
          END.
          WHEN "DEP_NO" THEN DO:
              ASSIGN LI_DEPNO   = INT(TRIM(STRING(LC_VALUE))).
          END.
          WHEN "PIN" THEN DO:
              ASSIGN LI_InsPin  = INT(TRIM(STRING(LC_VALUE))).
              FIND PERFORID WHERE PERFORID.SOURCEPIN = LI_SRCPIN
                              AND PERFORID.PERSONID  = TRIM(STRING(LI_InsPin)) NO-LOCK NO-ERROR.
              IF NOT AVAILABLE PERFORID  THEN RETURN "Pin could not be found in Persons foreign ID Table ".
              ASSIGN LI_InsPin = Perforid.Pin.
          END.
          WHEN "RECTYPE" THEN DO:
              ASSIGN LC_PolSpclType  = TRIM(STRING(LC_VALUE)).
          END.
          WHEN "RECNO" THEN DO:
              ASSIGN LI_PolSpclRecno = INT(TRIM(STRING(LC_VALUE))).
          END.
          WHEN "USERDEFINED" THEN DO:
              ASSIGN LL_PolSpclUserDefined = LOGICAL(INT(TRIM(LC_Value)),"yes/no").
          END.
      END CASE.
  END.
END.

IF VALID-HANDLE (LH_Table)     THEN DELETE OBJECT LH_TABLE.
IF VALID-HANDLE (LH_TABLEVAL)  THEN DELETE OBJECT LH_TABLEVAL.
IF VALID-HANDLE (LH_ROOTTABLE) THEN DELETE OBJECT LH_ROOTTABLE.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Load_File C-Win 
PROCEDURE Load_File :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAM Main-Frame:

    CREATE X-DOCUMENT LH_DOC.
    CREATE X-NODEREF  LH_ROOT.
    ASSIGN xmlfile
           LC_Root = "XML".
    LH_DOC:LOAD("FILE",xmlfile,FALSE).
    LH_DOC:GET-DOCUMENT-ELEMENT(LH_ROOT).
    
    IF LH_ROOT:NAME <> "XML" THEN  RETURN "Error". 
    RUN Persons_Trn("NUMBEROFFILES").    
    
    IF RETURN-VALUE <> "" THEN DO:
        APPLY "CLOSE" TO THIS-PROCEDURE.
    END.
    RUN Persons_Trn("FILES") .
    IF RETURN-VALUE <> "" THEN DO :
        MESSAGE "An Error Occured while Reading the Header File " SKIP(1)
               RETURN-VALUE.
        RETURN "Error".
    END.
    LC_Root = "ROOT".
    FOR EACH T-File NO-LOCK :
        IF T-File.Type = "" THEN DO:
            MESSAGE "Error in Header File" SKIP(1)
                    "Missing File Type " 
                VIEW-AS ALERT-BOX ERROR.
            RETURN "error".

        END.
    END.
    FOR EACH T-File WHERE T-File.Type = "Transactions" NO-LOCK :
        LH_DOC:LOAD("FILE",T-File.Name,FALSE).
        LH_DOC:GET-DOCUMENT-ELEMENT(LH_ROOT).
        FILE-INFO:FILE-NAME = T-File.Name.
        IF  FILE-INFO:FILE-SIZE <> T-File.SIZE THEN do:
            MESSAGE "Error in File Size , File: " T-File.NAME + " Size : " T-File.SIZE " Should be: " FILE-INFO:FILE-SIZE .
            RETURN "Error".
        END.
        IF Li_SrcPin = 0 THEN DO:
            RUN Persons_Trn("SOURCE").
            IF RETURN-VALUE <> "" THEN Return "Error".
        END.
        RUN Persons_Trn("SEQ").
        IF RETURN-VALUE <> "" THEN 
                Return "Error".
        RUN BulkTrans.

    END.
    {&OPEN-QUERY-BR-TRANS}
   
     DELETE OBJECT Lh_Doc.
     DELETE OBJECT Lh_Root.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Persons_Trn C-Win 
PROCEDURE Persons_Trn :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER LC_ChildName AS CHAR NO-UNDO.

DEF VAR LI_NUMCHILD AS INT    NO-UNDO.
DEF VAR LH_CHILD    AS HANDLE NO-UNDO.
DEF VAR LH_SOURCE   AS HANDLE NO-UNDO.

CREATE X-NODEREF  LH_CHILD.
CREATE X-NODEREF  LH_SOURCE.

IF LH_ROOT:NAME = LC_Root THEN DO:
  DO LI_NUMCHILD = 1 TO LH_ROOT:NUM-CHILDREN:
      LH_ROOT:GET-CHILD(LH_CHILD,LI_NUMCHILD).
      IF (LH_ROOT:SUBTYPE = "ELEMENT") AND (LH_CHILD:NAME <> "#text") THEN DO:
         CASE UPPER(LH_CHILD:NAME):
             WHEN UPPER(LC_ChildName)  THEN DO:
                 IF UPPER(LC_ChildName) = "NUMBEROFFILES" THEN DO : 
                     IF (LH_CHILD:NUM-CHILDREN > 0) THEN DO:
                         LH_CHILD:GET-CHILD(LH_SOURCE,1).    
                         LI_NBRFiles = INT(LH_SOURCE:NODE-VALUE).
                     END.
                     ELSE DO:
                         MESSAGE "THE NUMBER OF FILES IS MISSING, FILE CORRUPTED".
                         RETURN "THE NUMBER OF FILES IS MISSING, FILE CORRUPTED".
                     END.
                 END.  
                 IF UPPER(LC_ChildName) = "FILES" THEN DO:
                     RUN GetFiles(LH_ROOT,LI_NUMCHILD).
                     IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                 END.   
                   
                 IF  UPPER(LC_ChildName) = "SOURCE" THEN DO:
                      IF (LH_CHILD:NUM-CHILDREN > 0) THEN DO:
                          LH_CHILD:GET-CHILD(LH_SOURCE,1).
                          LI_SRCPIN = INT(LH_SOURCE:NODE-VALUE).
                      END.
                      ELSE DO:
                          MESSAGE "THE SOURCE PIN IS MISSING, FILE CORRUPTED".
                          RETURN "THE SOURCE PIN IS MISSING, FILE  CORRUPTED".
                      END.
                  END.  
                  IF  UPPER(LC_ChildName) = "SEQ" THEN DO:
                      IF (LH_CHILD:NUM-CHILDREN > 0) THEN DO:
                          LH_CHILD:GET-CHILD(LH_SOURCE,1).
                          IF Li_FileSeq <> 0 THEN DO:
                              IF LI_FileSeq <> INT(LH_SOURCE:NODE-VALUE) THEN DO :
                                  MESSAGE "Error in File Sequence " SKIP 
                                          "Multiple Sequences are Available !" 
                                      VIEW-AS ALERT-BOX ERROR.
                                  RETURN "Error".
                              END.
                          END.
                          ELSE DO :
                              ASSIGN LI_FileSeq = INT(LH_SOURCE:NODE-VALUE).
                              FIND Codes WHERE Codes.Tbl_Name = "_XML_Sequence"
                                           AND Codes.CODE     = STRING(Li_SrcPin) NO-LOCK NO-ERROR.
                              IF NOT AVAIL Codes  THEN DO:
                                  CREATE Codes.
                                  ASSIGN Codes.Tbl_Name = "_XML_Sequence"
                                         Codes.CODE     = STRING(Li_SrcPIN) 
                                         Codes.Eng_Full = "1".
                              END.

                              ASSIGN Li_LastSeq = INT(Codes.Eng_full) NO-ERROR.
                              IF ERROR-STATUS:ERROR THEN DO:
                                  MESSAGE "Incompatible Data Types in Codes Table " SKIP
                                          "Please contact your system administrator ! "
                                      VIEW-AS ALERT-BOX ERROR.
                                  RETURN "Error".
                              END.
                              IF Li_FileSeq <> Li_LastSeq AND Li_FileSeq <> Li_LastSeq + 1  THEN DO:
                                  MESSAGE "Error in File Sequence ! "
                                      VIEW-AS ALERT-BOX ERROR.
                                  RETURN "Error".
                              END.
                          END.
                      END.
                      ELSE DO:
                          MESSAGE "The File Sequence is Missing, File Corrupted".
                          RETURN "THE File Sequence is Missing , File Corrupted ".
                      END.
                  END.
                  IF UPPER(LC_ChildName) = "CLIENTS" THEN DO:
                      RUN GetClients(LH_ROOT,LI_NUMCHILD).
                      IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
                 END.
                 IF UPPER(LC_ChildName) = "TRANSACTIONS" THEN DO:
                      RUN GetTransactions(LH_ROOT,LI_NUMCHILD).
                 END.
             END.
         END CASE.
      END.
  END.
END.
ELSE DO:
  MESSAGE "BAD XML FILE" VIEW-AS ALERT-BOX.
END.

IF VALID-HANDLE(LH_CHILD)  THEN DELETE OBJECT LH_CHILD.
IF VALID-HANDLE(LH_SOURCE) THEN DELETE OBJECT LH_SOURCE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Read_File C-Win 
PROCEDURE Read_File :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAM LC_TblName     AS CHAR   NO-UNDO.
DEF INPUT PARAM LH_PARENT      AS HANDLE NO-UNDO.
DEF INPUT PARAM LI_LEVEL       AS INT    NO-UNDO.
DEF VAR LC_FuncReturn          AS CHAR   NO-UNDO.

IF LC_tblname = "POLCOM" THEN DO:
    RUN CheckPolicy(LH_PARENT,LI_LEVEL).
    IF RETURN-VALUE <> "" THEN DO:
       RETURN RETURN-VALUE.
    END.
END.
ELSE DO:
    FIND Codes WHERE Codes.Tbl_Name = "_POS-TBLINDEX"
                 AND Codes.CODE     = LC_TblName NO-LOCK NO-ERROR.
    IF NOT AVAIL Codes THEN DO:
        MESSAGE "Codes for Table " LC_TblName "not available" SKIP
                "Please contact your administrator . "
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Codes-error".
    END.
END.

/*IF NOT LL_UPDATEPOL  THEN DO:*/
   RUN Create-DynTbl(LC_TblName,LH_Parent,LI_Level).
   IF RETURN-VALUE <> "" /*= "ERROR TRANSACTION"*/ THEN RETURN RETURN-VALUE.
   /*IF (RETURN-VALUE = "ERROR TRANSACTION") AND (UPPER(LC_TblName) <> 
"POLCOM") THEN DO:
      DELETE-BLOCK:
      DO ON ERROR UNDO DELETE-BLOCK, LEAVE DELETE-BLOCK:
          FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                        AND POLCOM.PRODUCT   = Lc_Product
                        AND POLCOM.POLICY_NO = Li_Polno NO-ERROR.
          IF AVAIL POLCOM  THEN DO:
              ASSIGN LC_Program = GetProgram("insur\PolDel.p", GL_Develop).
              RUN VALUE(LC_Program) (BUFFER POLCOM).        /* DELETE POLICY 
TREE */
              IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
          END.
          RETURN "ERROR PROPOSAL WAS DELETED".
      END.
   END. */
/*END. /*IF NOT LL_UPDATEPOL*/
ELSE IF LC_TBLNAME = "POLCOM" THEN
        LC_FuncReturn = DYNAMIC-FUNCTION("Pre_POLCOM") NO-ERROR.*/


/*LC_FuncReturn = DYNAMIC-FUNCTION("Pre_" + LC_TblName,INPUT 
li_srcpin,INPUT-OUTPUT LC_PERSONID ,INPUT-OUTPUT LI_SERNO,INPUT 
LC_Fields,INPUT-OUTPUT LC_DefVal) NO-ERROR.*/
LC_FuncReturn = DYNAMIC-FUNCTION("Post_" + LC_TblName) NO-ERROR.

IF LC_FuncReturn <> "" AND LC_FuncReturn <> ? THEN RETURN LC_FuncReturn.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame C-Win 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF VAR LC_ErrCYRates AS CHAR NO-UNDO.
DEF VAR LL_CanRun     AS LOG  NO-UNDO.
DO WITH FRAME Main-Frame:
    
    RUN lib\CanDoIt.p  ("POSIMPORTXML", "RUN", OUTPUT LL_CanRun).
    IF NOT ll_CanRun AND NOT Gl_Develop THEN DO:
        MESSAGE "Sorry, but you're not Authorized to run this Process." SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
        RETURN "ERROR".
    END.
      
    ASSIGN LC_TblDiffQuery = "POLSDATA,POLATM,MSMADEP,POLSPCL,PSMADEP,TRVINSURED". /*TRVINSURED */
    FOR EACH CURRENCY NO-LOCK:
        IF CURRENCY.Cur_Code <> "01" THEN DO:
           IF CURRENCY.Last_Update < TODAY THEN
              LC_ErrCYRates = LC_ErrCYRates + " " + CURRENCY.Cur_Short.
        END.
    END.

   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".

   IF LC_ErrCYRates <> "" THEN DO:
      MESSAGE "The following Currencies Rates are Not Up to date!" SKIP(1)
              LC_ErrCYRates SKIP(1)
              "Please Update Rates and Retry." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN  RETURN "ERROR".
   END.
   RUN lib\SysParam.p ("_SYSTEM.INI", "_Documents-Dir", OUTPUT Lc_DocDirectory). 
   ASSIGN btn_Choose:SENSITIVE = TRUE .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar C-Win 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Purpose:
  Parameters:  <none>
  Notes:
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.

DO WITH FRAME Main-Frame:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.

   /*IF PB_NRecords MODULO 5 = 0 THEN DO: */
      LC_STATUS = LC_STATUS + ">>>>>>>>>".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 100 THEN
         LC_STATUS = "".
   /*END.*/

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION Custom_Date C-Win 
FUNCTION Custom_Date RETURNS CHARACTER
  ( INPUT pDate AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:   Change Date from 2003-11-07T00:00:00 to 07/11/2003
    Notes:  
------------------------------------------------------------------------------*/
/* IF LOOKUP(GC_CODIR,"SNA") > 0 THEN RETURN pDate.  */
IF pDate = "" THEN RETURN "". 
IF INDEX(pDate,"T") > 0  THEN DO :
ASSIGN pDate = ENTRY(1,pDate,"T")
       pDate = ENTRY(3,pDate,"-") + "/" + ENTRY(2,pDate,"-") + "/" + ENTRY(1,pDate,"-") .
END.
ELSE DO :

    pDate = ENTRY(2,pDate,"/") + "/" + ENTRY(1,pDate,"/") + "/" + ENTRY(3,pDate,"/") .
END.
RETURN pDate. 

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

