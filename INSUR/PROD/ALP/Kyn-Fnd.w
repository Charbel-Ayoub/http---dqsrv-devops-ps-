&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  The Name of the .w must be the same  saved on the TABTREE table
         File: Period.w
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent AS HANDLE.
DEFINE INPUT PARAMETER p_action AS CHAR.
{INSUR\PROD\ALP\kyn-prfnd.i}

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           KYN-FUNDS        /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       T-PRODFUND     /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      RS-fund-list,  CB_Profiles
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE PRE-RUN          InitializeWindow
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF

DEFINE SHARED TEMP-TABLE T-POLCOM       NO-UNDO LIKE POLCOM.
{INSUR\PROD\ALPSTR.I "SHARED"}
{INSUR\PROD\ALP\kyn-smaalp.i}

DEF SHARED VAR LL_RECMODIFIED AS LOG    NO-UNDO.
DEF SHARED VAR Lc_FleetMain     AS CHAR   NO-UNDO.
DEF SHARED VAR Li_FleetStrNo    AS INT    NO-UNDO.

DEF VAR LH_LASTENTRY        AS HANDLE   NO-UNDO.
DEF VAR PC_MSG              AS CHAR     NO-UNDO.

DEF VAR cProfiles           AS CHAR     NO-UNDO.
DEF VAR cProfileSeq         AS CHAR     NO-UNDO.
DEF VAR cProfileNo          AS char     NO-UNDO.
DEF VAR ciProfileNo         AS char     NO-UNDO.

DEF VAR iProfileNo          AS INT      NO-UNDO.
DEF VAR LL_iProfileChg      as log      no-undo.
DEF VAR cLoadedProfileList  AS CHAR     NO-UNDO.
DEF VAR cLoadedProfilePct   AS CHAR     NO-UNDO.
DEF VAR cFundsList          AS CHAR     NO-UNDO.
DEF VAR cFundsPct           AS CHAR     NO-UNDO. 
DEF VAR iiProfileNo         AS INT      NO-UNDO.
DEF VAR LL_iiProfileChg     as log      no-undo.
DEF VAR ciLoadedProfileList AS CHAR     NO-UNDO.
DEF VAR ciLoadedProfilePct  AS CHAR     NO-UNDO.
DEF VAR ciFundsList         AS CHAR     NO-UNDO.
DEF VAR ciFundsPct          AS CHAR     NO-UNDO.
DEF VAR LL_DeducePolicyCost AS LOG      NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME fund-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PRODFUND

/* Definitions for BROWSE fund-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-fund-BRW T-PRODFUND.FundCode T-PRODFUND.FundDesc T-PRODFUND.LocalFund T-PRODFUND.Cur_Short T-PRODFUND.FundShare   
&Scoped-define ENABLED-FIELDS-IN-QUERY-fund-BRW   
&Scoped-define SELF-NAME fund-BRW
&Scoped-define QUERY-STRING-fund-BRW FOR EACH T-PRODFUND WHERE T-PRODFUND.FUNDOPT = RS-fund-list SHARE-LOCK
&Scoped-define OPEN-QUERY-fund-BRW OPEN QUERY fund-brw FOR EACH T-PRODFUND WHERE T-PRODFUND.FUNDOPT = RS-fund-list SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-fund-BRW T-PRODFUND
&Scoped-define FIRST-TABLE-IN-QUERY-fund-BRW T-PRODFUND


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-fund-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RS-fund-list CB_Profiles Reset F_SHARE ~
fund-BRW RECT-151 
&Scoped-Define DISPLAYED-OBJECTS RS-fund-list CB_Profiles F_SHARE 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 fund-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Reset 
     LABEL "Reset To Original Values" 
     SIZE 30.6 BY 1.14.

DEFINE VARIABLE CB_Profiles AS CHARACTER FORMAT "X(256)":U INITIAL "Manually Defined" 
     LABEL "Profile" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Manually Defined" 
     DROP-DOWN-LIST
     SIZE 33.2 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_SHARE AS DECIMAL FORMAT ">>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RS-fund-list AS CHARACTER INITIAL "R" 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Regular", "R",
"Irregular", "I"
     SIZE 32.6 BY .67
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 30.2 BY 2.95.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY fund-BRW FOR 
      T-PRODFUND SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE fund-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS fund-BRW MAIN-WIN _FREEFORM
  QUERY fund-BRW DISPLAY
      T-PRODFUND.FundCode COLUMN-LABEL " Fin. Inst. Code" FORMAT "X(15)"
      T-PRODFUND.FundDesc COLUMN-LABEL " Financial Instrument (F/I) Name" FORMAT "X(38)"
      T-PRODFUND.LocalFund COLUMN-LABEL " Local" FORMAT "yes/" COLUMN-FGCOLOR 9
      T-PRODFUND.Cur_Short COLUMN-LABEL " C/Y" FORMAT "X(7)" COLUMN-FGCOLOR 9
      T-PRODFUND.FundShare COLUMN-LABEL " Share  %" FORMAT ">>9.99 %" COLUMN-FGCOLOR 9 COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 82.6 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     RS-fund-list AT ROW 2.29 COL 7.4 NO-LABEL
     CB_Profiles AT ROW 2.05 COL 53.6 COLON-ALIGNED HELP
          "Investment Profiles"
     Reset AT ROW 2.05 COL 91
     F_SHARE AT ROW 4.81 COL 95.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     fund-BRW AT ROW 3.71 COL 7.8
     "Update Share %" VIEW-AS TEXT
          SIZE 18.6 BY .67 AT ROW 3.57 COL 96.4
          FGCOLOR 4 FONT 6
     RECT-151 AT ROW 3.91 COL 91
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.1 ROW 10
         SIZE 128.2 BY 11.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Funds Informations"
         COLUMN             = 38.4
         ROW                = 7.62
         HEIGHT             = 20.86
         WIDTH              = 128.4
         MAX-HEIGHT         = 27.67
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 27.67
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 0
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB fund-BRW F_SHARE MAIN-FRAME */
/* SETTINGS FOR BROWSE fund-BRW IN FRAME MAIN-FRAME
   6                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE fund-BRW
/* Query rebuild information for BROWSE fund-BRW
     _START_FREEFORM
OPEN QUERY fund-brw FOR EACH T-PRODFUND WHERE T-PRODFUND.FUNDOPT = RS-fund-list SHARE-LOCK
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE fund-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Funds Informations */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Funds Informations */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Profiles
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Profiles MAIN-WIN
ON VALUE-CHANGED OF CB_Profiles IN FRAME MAIN-FRAME /* Profile */
DO:
    IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN CB_Profiles.
   {incl\GETCOMBO.I LC_Work CB_Profiles}.
   IF RS-fund-list = "R" THEN cProfileNo  = lc_work.
                         ELSE ciProfileNo = lc_work.
   RUN LoadProfile(RS-fund-list,lc_work).
   RUN open-query.
   APPLY "ENTRY" TO FUND-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME fund-BRW
&Scoped-define SELF-NAME fund-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fund-BRW MAIN-WIN
ON ENTRY OF fund-BRW IN FRAME MAIN-FRAME
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL fund-BRW MAIN-WIN
ON VALUE-CHANGED OF fund-BRW IN FRAME MAIN-FRAME
DO:
  ASSIGN F_SHARE = (IF AVAILABLE T-PRODFUND THEN T-PRODFUND.FundShare ELSE 0).
  DISPLAY F_SHARE WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_SHARE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_SHARE MAIN-WIN
ON LEAVE OF F_SHARE IN FRAME MAIN-FRAME
DO:
    DEF VAR LI AS INT NO-UNDO.
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}
            T-PRODFUND.FundShare = f_share.
    IF f_share > 100 THEN DO:
        MESSAGE "Invalid Share %".
        RETURN NO-APPLY.
    END.
    IF f_share > 0 AND f_share < t-prodfund.minpct THEN DO:
        MESSAGE "Invalid Share % Min: " + STRING(t-prodfund.minpct,">>9.99").
        RETURN NO-APPLY.
    END.
    IF f_share > 0 AND f_share > t-prodfund.maxpct AND t-prodfund.maxpct > 0 THEN DO:
        MESSAGE "Invalid Share % Max: " + STRING(t-prodfund.maxpct,">>9.99").
        RETURN NO-APPLY.
    END.

    IF RS-fund-list = "R" THEN
        ASSIGN li = LOOKUP(T-PRODFUND.FundCode,cFundsList)
               ENTRY(Li,cFundsPct) = STRING(F_SHARE,">>9.99").
    ELSE  
        ASSIGN li = LOOKUP(T-PRODFUND.FundCode,ciFundsList)
               ENTRY(Li,ciFundsPct) = STRING(F_SHARE,">>9.99").

    fund-brw:REFRESH().
    APPLY "ENTRY" TO FUND-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Reset MAIN-WIN
ON CHOOSE OF Reset IN FRAME MAIN-FRAME /* Reset To Original Values */
DO:
    IF NUM-ENTRIES(T-SMAALP.PRMFND, "|") > 1 THEN DO:
       ASSIGN cProfileNo          =  ENTRY(1,T-SMAALP.PRMFND, "|")
              cFundsList          =  ENTRY(3,T-SMAALP.PRMFND, "|")
              cFundsPct           =  ENTRY(4,T-SMAALP.PRMFND, "|").
       RUN LoadProfile ("R",cProfileNo).
    END.
   IF NUM-ENTRIES(T-SMAALP.BstFnd, "|") > 1 THEN DO:
      ASSIGN ciProfileNo     =  ENTRY(1,T-SMAALP.BstFnd, "|")
             ciFundsList     =  ENTRY(3,T-SMAALP.BstFnd, "|")
             ciFundsPct      =  ENTRY(4,T-SMAALP.BstFnd, "|").
      RUN LoadProfile ("I",ciProfileNo).
   END.
   {INCL\SETCOMBO.I cProfileNo CB_Profiles}.
   ASSIGN RS-fund-list = "R".
   DISPLAY RS-fund-list CB_Profiles WITH FRAME MAIN-FRAME.
   RUN OPEN-QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-fund-list
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-fund-list MAIN-WIN
ON VALUE-CHANGED OF RS-fund-list IN FRAME MAIN-FRAME
DO:
   DEF VAR lcprof AS CHAR NO-UNDO.
   IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   lcprof = (if RS-fund-list = "R" THEN cProfileNo ELSE ciProfileNo).
   {INCL\SETCOMBO.I lcprof CB_Profiles}.
   DISPLAY CB_Profiles  WITH FRAME MAIN-FRAME.
   RUN open-query.
   APPLY "ENTRY" TO FUND-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
    IF P_ACTION <> "VIEW" THEN DO:
       LH_LASTENTRY = FOCUS:HANDLE.
       IF VALID-HANDLE(LH_LASTENTRY) AND LH_LASTENTRY:TYPE <> "FRAME" THEN DO:
          APPLY "LEAVE" TO LH_LASTENTRY.
       END.
    END.
    RUN CLOSE_PROG.
    RUN disable_UI.
END.
/*
ON ENTRY ANYWHERE DO:
   LH_LASTENTRY = SELF.
END.
*/
/**** to apply leave on the radio buttons, combo boxes, check boxes**********/
&IF DEFINED(RETURN-LIST) > 0 &THEN
ON RETURN OF {&RETURN-LIST} DO:
   Assign {&SELF}.
   APPLY "TAB" TO SELF.
END.
&ENDIF

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   
   RUN InitializeVariables.
   RUN enable_UI.
   RUN InitializeWindow.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN WAIT-FOR CLOSE OF THIS-PROCEDURE.
   ELSE DO:
       APPLY "ENTRY" TO FRAME MAIN-FRAME.
       RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_PROG MAIN-WIN 
PROCEDURE CLOSE_PROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR I AS INT NO-UNDO.
DEF VAR LC_FUNDLIST AS CHAR NO-UNDO.
DEF VAR LC_FUNDPCT AS CHAR NO-UNDO.
IF P_ACTION = "VIEW" THEN RETURN "".
ASSIGN LC_FUNDLIST = ""
       LC_FUNDPCT  = "".
DO I = 1 TO NUM-ENTRIES(cFundsList,","):
   IF DEC(ENTRY(I,cFundsPct,",")) > 0 THEN
      ASSIGN LC_FUNDLIST = LC_FUNDLIST + "," + ENTRY(I,cFundsList,",")
             LC_fundpct = LC_fundpct + "," + ENTRY(I,cFundsPct,",").
END.
IF SUBSTR(LC_fundlist,1,1) = "," THEN
   ASSIGN LC_fundlist = substr(LC_fundlist,2)
          LC_fundpct  = SUBSTR(LC_fundpct,2).

ASSIGN T-smaalp.PrmFnd = cProfileNo + "|" + "=" + "|" +
                         LC_fundlist + "|" +
                         LC_fundpct  + "|" +
                         "NO|" + "|" + "|" + "|".

IF t-smaalp.bst_amt > 0 THEN DO:
    ASSIGN LC_FUNDLIST = ""
           LC_FUNDPCT  = "".
    DO I = 1 TO NUM-ENTRIES(ciFundsList,","):
       IF DEC(ENTRY(I,ciFundsPct,",")) > 0 THEN
          ASSIGN LC_FUNDLIST = LC_FUNDLIST + "," + ENTRY(I,ciFundsList,",")
                 LC_fundpct = LC_fundpct + "," + ENTRY(I,ciFundsPct,",").
    END.
    IF SUBSTR(LC_fundlist,1,1) = "," THEN
       ASSIGN LC_fundlist = substr(LC_fundlist,2)
              LC_fundpct  = SUBSTR(LC_fundpct,2).

   ASSIGN T-smaalp.BstFnd = ciProfileNo + "|" + "=" + "|" +
                            LC_fundlist + "|" +
                            LC_fundpct  + "|" +
                            "NO|" + "|" + "|" + "|".
   
END.
RUN INSUR\PROD\ALP\KYN-VAL.P("T-SMAALP.PRMFND",OUTPUT PC_MSG).
IF PC_MSG <> "" THEN DO:
    MESSAGE PC_MSG.
    RETURN NO-APPLY.
END.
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
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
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
  DISPLAY RS-fund-list CB_Profiles F_SHARE 
      WITH FRAME MAIN-FRAME.
  ENABLE RS-fund-list CB_Profiles Reset F_SHARE fund-BRW RECT-151 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Fill_combo MAIN-WIN 
PROCEDURE Fill_combo :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cProfiles    = (IF  t-stralp.unitlnkplan THEN "Manually Defined" ELSE "")
          cProfileSeq  = (IF  t-stralp.unitlnkplan THEN "0" ELSE "").
   FOR EACH PRFIPROF WHERE PRFIPROF.Product = Lc_FleetMain
                       AND PRFIPROF.Str_No  = Li_FleetStrNo
                       AND PRFIPROF.ProfileStatus = "" NO-LOCK:
       FIND funds WHERE funds.fundcode = entry(1,PRFIPROF.FundsList,",") NO-LOCK NO-ERROR.
       IF NOT t-stralp.unitlnkplan AND PRFIPROF.ProfileNo <> INTEGER(cProfileNo) 
          THEN NEXT.
       IF AVAILABLE funds AND FUNDS.Cur_Code = t-polcom.cur_code THEN DO:
          ASSIGN cProfiles   = cProfiles   + "," + REPLACE(PRFIPROF.ProfileDesc, "," , " ")
                 cProfileSeq = cProfileSeq + "," + TRIM(STRING(PRFIPROF.ProfileNo)).
          IF NOT t-stralp.unitlnkplan THEN LEAVE.
       END.
   END.
   ASSIGN cProfiles   = (IF SUBSTR(cProfiles,1,1) = "," THEN SUBSTR(cProfiles,2) ELSE cProfiles)
          cProfileSeq = (IF SUBSTR(cProfileSeq,1,1) = "," THEN SUBSTR(cProfileSeq,2) ELSE cProfileSeq).
   ASSIGN CB_Profiles:PRIVATE-DATA = cProfiles + "|" + cProfileSeq.
   {INCL\INICOMBO.I CB_Profiles}.
   {INCL\SETCOMBO.I cProfileNo CB_Profiles}.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeVariables MAIN-WIN 
PROCEDURE InitializeVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FIND FIRST T-POLCOM SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.
FIND FIRST T-STRALP NO-LOCK NO-ERROR.
DO WITH FRAME MAIN-FRAME:
   ASSIGN  cProfileNo           = "0"
           ciProfileNo          = "0"
           cFundsList           = ""
           cFundsPct            = ""
           ciFundsList          = ""
           ciFundsPct           = "".
   
   IF NUM-ENTRIES(T-SMAALP.PRMFND, "|") > 1 THEN DO:
      ASSIGN  cProfileNo          =  ENTRY(1,T-SMAALP.PRMFND, "|")
              cFundsList          =  ENTRY(3,T-SMAALP.PRMFND, "|")
              cFundsPct           =  ENTRY(4,T-SMAALP.PRMFND, "|").
   END.
   RUN LoadProfile ("R",cProfileNo).
   IF t-smaalp.bst_amt > 0 THEN DO:

       IF T-SMAALP.BstFnd = "" THEN ASSIGN T-SMAALP.BstFnd = T-SMAALP.PRMFND.
       IF NUM-ENTRIES(T-SMAALP.BstFnd, "|") > 1 THEN DO:
           ASSIGN ciProfileNo     =  ENTRY(1,T-SMAALP.BstFnd, "|")
                  ciFundsList     =  ENTRY(3,T-SMAALP.BstFnd, "|")
                  ciFundsPct      =  ENTRY(4,T-SMAALP.BstFnd, "|").
       END.
       RUN LoadProfile ("I",ciProfileNo).
   END.
   RS-fund-list = "R".
   RUN Fill_combo.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-POLCOM     FOR POLCOM.

DO WITH FRAME MAIN-FRAME:
   IF T-SMAALP.Bst_amt = 0 THEN LL_WORK = RS-fund-list:DISABLE("Irregular").
   RUN OPEN-QUERY.
   APPLY "ENTRY" TO FUND-BRW.
   IF P_ACTION = "VIEW" THEN DISABLE ALL EXCEPT RS-fund-list fund-BRW WITH FRAME MAIN-FRAME.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadProfile MAIN-WIN 
PROCEDURE LoadProfile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER Lc_fundtype AS CHAR NO-UNDO.
DEF INPUT PARAMETER Lc_profno   AS CHAR NO-UNDO.
DEF VAR             LW_FUNDLIST AS CHAR NO-UNDO.
DEF VAR             LW_FUNDPCT  AS CHAR NO-UNDO.
DEF VAR             LM_FUNDLIST AS CHAR NO-UNDO.
DEF VAR             LM_FUNDPCT  AS CHAR NO-UNDO.
DEF VAR             liprof      AS INT NO-UNDO.
DEF VAR             li          AS INT NO-UNDO.
DEF VAR             ld          AS dec NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF Lc_fundtype = "R" THEN ASSIGN LW_FUNDLIST = cFundsList
                                    LW_FUNDPCT  = cFundsPct.
                        ELSE ASSIGN LW_FUNDLIST = ciFundsList
                                    LW_FUNDPCT  = ciFundsPct.
   ASSIGN liprof = INTEGER(LC_profno).
   IF liprof > 0 AND P_action <> "VIEW" THEN do: 
      FIND PRFIPROF WHERE PRFIPROF.Product = Lc_FleetMain
                      AND PRFIPROF.Str_No  = Li_FleetStrNo 
                      AND PRFIPROF.ProfileNo = liprof NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRFIPROF THEN DO:
         MESSAGE "Someone has Recently Removed this Profile!" SKIP(1)
                 VIEW-AS ALERT-BOX WARNING.
         RETURN "ERROR".
      END.
      ASSIGN LW_FUNDLIST = PRFIPROF.FundsList
             LW_FUNDPCT  = PRFIPROF.FundsPct.
   END.
   FOR EACH T-PRODFUND WHERE T-PRODFUND.Product = Lc_FleetMain
                         AND T-PRODFUND.Str_No  = Li_FleetStrNo
                         AND T-PRODFUND.FUNDOPT = Lc_fundtype: 
       DELETE t-prodfund.
   END.
   ASSIGN LM_FUNDLIST = ""
          LM_FUNDPCT  = "".
   FOR EACH PRODFUND WHERE PRODFUND.Product = Lc_FleetMain
                       AND PRODFUND.Str_No  = Li_FleetStrNo NO-LOCK,
       EACH FUNDS WHERE FUNDS.FundCode      = PRODFUND.FundCode 
                    AND funds.cur_code      = T-POLCOM.CUR_CODE
                    AND FUNDS.FundType      <> "3" NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = T-POLCOM.CUR_CODE NO-LOCK:

       ASSIGN li = LOOKUP(PRODFUND.FundCode,LW_FUNDLIST)
              ld = 0.
       IF li = 0 AND liprof > 0 THEN NEXT.
       IF li > 0 THEN ASSIGN ld = DECIMAL(ENTRY(li, LW_FUNDPCT)).
       IF P_action <> "VIEW" AND  PRODFUND.ProdFund_Status = "S" THEN NEXT. /*stopped at 08/05/2006 when adding IF-007*/
       CREATE T-PRODFUND.
       BUFFER-COPY   PRODFUND TO T-PRODFUND
       ASSIGN T-PRODFUND.FUNDOPT   = Lc_fundtype
              T-PRODFUND.Cur_Code  = FUNDS.Cur_Code
              T-PRODFUND.Cur_Short = CURRENCY.Cur_Short
              T-PRODFUND.Cur_Desc  = CURRENCY.Cur_Desc
              T-PRODFUND.Nbr_Dec   = CURRENCY.Nbr_Dec
              T-PRODFUND.CalCode   = FUNDS.CalCode
              T-PRODFUND.LocalFund = FUNDS.LocalFund
              T-PRODFUND.FundDesc  = FUNDS.FundDesc + (IF PRODFUND.ProdFund_Status = "S" THEN "(STOPPED)" ELSE "")
              T-PRODFUND.FundType  = FUNDS.FundType
              T-PRODFUND.FundSHare = Ld.
       ASSIGN LM_FUNDLIST = LM_FUNDLIST + "," + PRODFUND.FundCode
              LM_FUNDPCT  = LM_FUNDPCT  + "," + STRING(T-PRODFUND.FundSHare,">>9.99").
   END.
   IF SUBSTR(LM_FUNDLIST,1,1) = "," THEN ASSIGN LM_FUNDLIST = SUBSTR(LM_FUNDLIST,2).
   IF SUBSTR(LM_FUNDPCT,1,1) = "," THEN ASSIGN LM_FUNDPCT = SUBSTR(LM_FUNDPCT,2).
   IF Lc_fundtype = "R" THEN ASSIGN cFundsList  = LM_FUNDLIST
                                    cFundsPct   = LM_FUNDPCT.
                        ELSE ASSIGN ciFundsList = LM_FUNDLIST
                                    ciFundsPct  = LM_FUNDPCT.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE open-query MAIN-WIN 
PROCEDURE open-query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    OPEN QUERY fund-brw 
         FOR EACH T-PRODFUND WHERE T-PRODFUND.FUNDOPT = RS-fund-list SHARE-LOCK.
    IF  P_ACTION <> "VIEW" AND 
        ((RS-fund-list = "R" AND cProfileNo = "0") OR
        (RS-fund-list = "I" AND ciProfileNo = "0")) THEN 
        ENABLE  F_SHARE WITH FRAME MAIN-FRAME.
    ELSE DISABLE F_SHARE WITH FRAME MAIN-FRAME.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

