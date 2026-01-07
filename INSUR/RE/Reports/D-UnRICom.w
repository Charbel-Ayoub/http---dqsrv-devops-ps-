&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME C-Win

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER T-PRODUCT FOR PRODUCT.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
CREATE WIDGET-POOL.
/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\process.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {\dqprog\incl\UIBisRUN.i}.
    RUN util\SesSetup.p.
&ENDIF
{incl\GetProg.i}
{incl\ExcelDef.i}

/* Local Variable Definitions ---                                       */
DEF VAR LC_Files         AS CHAR NO-UNDO.
DEF VAR iXNRec           AS INT  NO-UNDO.
DEF VAR cFileName        AS CHAR NO-UNDO.
DEF VAR iXLSNRec         AS INT  NO-UNDO.
DEF VAR LL_Work          AS LOG  NO-UNDO.
DEF VAR LC_Work          AS CHAR NO-UNDO.
DEF VAR LL_Stopped       AS LOG  NO-UNDO.
DEF VAR LL_Started       AS LOG  NO-UNDO.
DEF VAR LL_VIEWED        AS LOG  NO-UNDO.
DEF VAR LI_WORK          AS INT  NO-UNDO.
DEF VAR LL_Found         AS LOG  NO-UNDO.
DEF VAR iNbrClasses      AS INT  NO-UNDO.
DEF VAR cClasses         AS CHAR NO-UNDO.
DEF VAR LD_IssuedPrm     AS DEC  NO-UNDO.
DEF VAR LD_EarnedPrm     AS DEC  NO-UNDO.
DEF VAR LD_PrmReserv     AS DEC  NO-UNDO.
DEF VAR dNetBasicAmt     AS DEC  NO-UNDO.
DEF VAR dEarnedRatio     AS DEC  NO-UNDO.
DEF VAR dEarnedPrm       AS DEC  NO-UNDO.
DEF VAR dPrmReserv       AS DEC  NO-UNDO.
DEF VAR iRound           AS INT  NO-UNDO.
DEF VAR LD_BegYear       AS DATE NO-UNDO.
DEF VAR LD_MainBegYear   AS DATE NO-UNDO.
DEF VAR LD_MarineBegYear AS DATE NO-UNDO.
DEF VAR LC_StatusList    AS CHAR NO-UNDO.
DEF VAR LD_Inception     AS DATE NO-UNDO.

&SCOPED-DEFINE REP_NAME             ""
&SCOPED-DEFINE REP_DESC             "Unearned R/I Commissions"
&SCOPED-DEFINE PATH_NAME            "Insur\reports\"
&SCOPED-DEFINE PROG_NAME            "D-UnRICom.W"
&SCOPED-DEFINE REP_TEMP             "UnRICom.XLS"
&SCOPED-DEFINE MARINE-PRODUCT       (PRODUCT.Category = "M")
&SCOPED-DEFINE OPEN-COVER           PRODUCT.Open_Cover
&SCOPED-DEFINE MARINE-PCT           .25

DEFINE BUFFER B-POLCOM FOR POLCOM.
DEF STREAM X-STREAM.

DEFINE TEMP-TABLE T-Temp NO-UNDO
    FIELD Product           LIKE POLCOM.Product
    FIELD Policy_No         LIKE POLCOM.Policy_no
    FIELD Class_Code        LIKE CESSION.Class_Code
    FIELD Path_Seq          LIKE CESSION.Path_Seq 
    FIELD Inception         LIKE POLCOM.Inception
    FIELD Expiry            LIKE POLCOM.Expiry
    FIELD EarnedRatio       AS DEC 
    FIELD IssuedNet         AS DEC
    FIELD IssuedPrm         LIKE SUBFYL.LC_Net
    FIELD Reserve           LIKE SUBFYL.LC_Net
    FIELD QsPct             AS DEC DECIMALS 2 
    FIELD SnPct             AS DEC DECIMALS 2 EXTENT 3 
    FIELD FnPct             AS DEC DECIMALS 2 EXTENT 3
    FIELD ORPct             AS DEC DECIMALS 2 
    FIELD TreatyShare       AS DEC 
    FIELD TreatyCom         AS DEC.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME BROWSE-2

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PRODUCT

/* Definitions for BROWSE BROWSE-2                                      */
&Scoped-define FIELDS-IN-QUERY-BROWSE-2 T-PRODUCT.Product ~
T-PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BROWSE-2 
&Scoped-define QUERY-STRING-BROWSE-2 FOR EACH T-PRODUCT ~
      WHERE T-PRODUCT.Category <> "L" NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-BROWSE-2 OPEN QUERY BROWSE-2 FOR EACH T-PRODUCT ~
      WHERE T-PRODUCT.Category <> "L" NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-BROWSE-2 T-PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-BROWSE-2 T-PRODUCT


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-BROWSE-2}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS BROWSE-2 B_Print LD_AsAtDate LL_AllProducts ~
B_Cancel RECT-147 RECT-148 
&Scoped-Define DISPLAYED-OBJECTS LD_AsAtDate LL_AllProducts REP-MSG1 ~
REP-MSG2 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-6 REP-MSG1 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel 
     LABEL "Cancel" 
     SIZE 12.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Print 
     LABEL "Print" 
     SIZE 12.6 BY 1.14
     FONT 4.

DEFINE VARIABLE LD_AsAtDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Unearned RI Commissions As At" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 56.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 69.2 BY 9.67.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18.8 BY 4.81.

DEFINE VARIABLE LL_AllProducts AS LOGICAL INITIAL yes 
     LABEL "All Non-Life Products" 
     VIEW-AS TOGGLE-BOX
     SIZE 25.4 BY 1.05
     FGCOLOR 12  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BROWSE-2 FOR 
      T-PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BROWSE-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BROWSE-2 C-Win _STRUCTURED
  QUERY BROWSE-2 NO-LOCK DISPLAY
      T-PRODUCT.Product FORMAT "X(3)":U
      T-PRODUCT.Prod_Desc FORMAT "X(80)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 61.8 BY 5.57
         BGCOLOR 15 FGCOLOR 1  EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     BROWSE-2 AT ROW 5.19 COL 5.4
     B_Print AT ROW 2.24 COL 75
     LD_AsAtDate AT ROW 2.24 COL 41.2 COLON-ALIGNED
     LL_AllProducts AT ROW 3.71 COL 5.2
     B_Cancel AT ROW 3.86 COL 74.8
     REP-MSG1 AT ROW 11.38 COL 12.8 COLON-ALIGNED
     REP-MSG2 AT ROW 12.67 COL 12.8 COLON-ALIGNED
     RECT-147 AT ROW 1.52 COL 2.6
     RECT-148 AT ROW 1.52 COL 72.4
     "Choice" VIEW-AS TEXT
          SIZE 7 BY .76 AT ROW 1.24 COL 75.2
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 92 BY 12.95.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
   Temp-Tables and Buffers:
      TABLE: T-PRODUCT B "?" ? ims PRODUCT
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Unearned R/I Commissions"
         COLUMN             = 29.4
         ROW                = 12
         HEIGHT             = 13
         WIDTH              = 91.4
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
         MAX-BUTTON         = no
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 4
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB BROWSE-2 1 MAIN-FRAME */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BROWSE-2
/* Query rebuild information for BROWSE BROWSE-2
     _TblList          = "T-PRODUCT"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "T-PRODUCT.Category <> ""L"""
     _FldNameList[1]   = Temp-Tables.T-PRODUCT.Product
     _FldNameList[2]   = Temp-Tables.T-PRODUCT.Prod_Desc
     _Query            is OPENED
*/  /* BROWSE BROWSE-2 */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Unearned R/I Commissions */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Unearned R/I Commissions */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel C-Win
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
    IF SELF:LABEL = "Stop" THEN DO:
        IF NOT LL_Started THEN RETURN.
        LL_Work = NO.
        MESSAGE "Report is being Generated" SKIP(1)
                "You wish to Stop Printing?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        UPDATE LL_Work.
        IF LL_WORK THEN DO:
            LL_Stopped = YES.
        END.
    END.
    ELSE
        APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print C-Win
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
    ASSIGN REP-MSG1 = "Generating Report..."
           REP-MSG2 = ""
           B_Cancel:LABEL = "Stop"
           LL_Found       = FALSE.
    DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
    DISABLE B_Print LD_AsAtDate WITH FRAME MAIN-FRAME.
    RUN SetBegYear.
    RUN Generate.
    B_Cancel:LABEL = "Cancel".
    ENABLE B_Print LD_AsAtDate WITH FRAME MAIN-FRAME.
    IF NOT LL_Stopped THEN DO:
        RUN ExportToExcel.
    END.
    ELSE DO:
        ASSIGN REP-MSG1 = "Printing was stopped by the user."
               REP-MSG2 = "".
        DISPLAY REP-MSG1 REP-MSG2
            WITH FRAME MAIN-FRAME.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_AsAtDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_AsAtDate C-Win
ON LEAVE OF LD_AsAtDate IN FRAME MAIN-FRAME /* Unearned RI Commissions As At */
DO:
    ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AllProducts
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AllProducts C-Win
ON VALUE-CHANGED OF LL_AllProducts IN FRAME MAIN-FRAME /* All Non-Life Products */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BROWSE-2
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */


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
/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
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
     IF FRAME MAIN-FRAME:VISIBLE   = YES AND
        FRAME MAIN-FRAME:SENSITIVE = YES THEN
        APPLY "CLOSE":U TO THIS-PROCEDURE.
     RETURN NO-APPLY.
   END.
   ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
     IF FRAME MAIN-FRAME:VISIBLE   = YES AND
        FRAME MAIN-FRAME:SENSITIVE = YES THEN DO:
        APPLY "CLOSE":U TO THIS-PROCEDURE.
        RETURN NO-APPLY.
     END.
   END.
/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
    RUN BtnSecur IN DQ-LIB1 (FRAME MAIN-FRAME:HANDLE, "{&MODULE}").

    FIND CURRENCY WHERE CURRENCY.Cur_Code = "01" NO-LOCK NO-ERROR.
    IF AVAIL CURRENCY  THEN DO:
        ASSIGN iRound = CURRENCY.Nbr_Dec.
    END.

    ASSIGN GC_STACK       = GC_STACK + (IF GC_STACK = "" THEN "" ELSE ",") + THIS-PROCEDURE:PRIVATE-DATA
           LD_AsAtDate    = DATE(12, 31, YEAR(TODAY))
           LL_AllProducts = YES
           LC_StatusList  = "AICS".
  RUN enable_UI.
  LL_VIEWED = TRUE.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.
{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel C-Win 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
    ASSIGN cOrgXLS         = GetProgram ("Insur\Re\Reports\UnRICom.xls", GL_Develop)
           cXLSFile        = GC_Dir + "UnRICom.xls"
           cXLSCaption     = "Unearned R/I Commissions : " + STRING(TODAY,"99/99/9999")
           iXLSSetupSheet  = 3
           iHideSheetsFrom = 2
           lXLSDelFiles    = NO.
    RUN CreateExcel.
    ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.

    ASSIGN REP-MSG1 = "Report was successfully generated."
           REP-MSG2 = "".
     DISPLAY REP-MSG1 REP-MSG2
         WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRICom C-Win 
PROCEDURE ComputeRICom :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
DEF VAR dQsComRate AS DEC NO-UNDO.
DEF VAR dComSnRate AS DEC NO-UNDO EXTENT 3.
DEF VAR dComFnRate AS DEC NO-UNDO EXTENT 3.
DEF VAR dQSPct     AS DEC NO-UNDO.  
DEF VAR iCount     AS INT NO-UNDO.
    
IF T-Temp.QsPct <> 0  THEN DO:
    RUN FindTreaty("QS",OUTPUT dQSComRate).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
END.
DO iCount = 1 TO 3 :
    IF T-Temp.SnPct[iCount] <> 0 THEN DO:
        RUN FindTreaty("S" + TRIM(STRING(iCount)),OUTPUT dComSnRate[iCount]).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.
END.
DO iCount = 1 TO 3 :
    IF T-Temp.FnPct[iCount] <> 0 THEN DO:
        RUN FindTreaty("F" + TRIM(STRING(iCount)),OUTPUT dComFnRate[iCount]).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.
END.
ASSIGN dQSPct           = T-Temp.QsPct - (T-Temp.QsPct * T-Temp.ORPct / 100) 
       T-Temp.TreatyCom = T-Temp.IssuedNet *
                          (
                          (dQSPct * dQSComRate / 10000) + 
                          (T-Temp.SnPct[1] * dComSnRate[1] / 10000) + 
                          (T-Temp.SnPct[2] * dComSnRate[2] / 10000) + 
                          (T-Temp.SnPct[3] * dComSnRate[3] / 10000) +
                          (T-Temp.FnPct[1] * dComFnRate[1] / 10000) + 
                          (T-Temp.FnPct[2] * dComFnRate[2] / 10000) +
                          (T-Temp.FnPct[3] * dComFnRate[3] / 10000) 
                          ).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteTempTable C-Win 
PROCEDURE DeleteTempTable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-Temp:
    DELETE T-Temp.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Distribute C-Win 
PROCEDURE Distribute :
DEF VAR i            AS INT  NO-UNDO.
DEF VAR tCessPrem    AS DEC  NO-UNDO.
DEF VAR dClassRatio  AS DEC  NO-UNDO.
DEF VAR nCessions    AS INT  NO-UNDO.
DEF VAR dNetPremium  AS DEC  NO-UNDO.
DEF VAR LD_Pct       AS DEC  NO-UNDO.
DEF VAR cSecClass    AS CHAR NO-UNDO.
DEF VAR iSecPSeq     AS INT  NO-UNDO.
DEF VAR iPathSeq     AS INT  EXTENT 10 NO-UNDO.
DEF VAR dPremium     AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dFacPct      AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dQsPct       AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dORPct       AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dS1Pct       AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dS2Pct       AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dS3Pct       AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dF1Pct       AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dF2Pct       AS DEC  EXTENT 10 NO-UNDO.
DEF VAR dF3Pct       AS DEC  EXTENT 10 NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN dPremium = 0  tCessPrem = 0  nCessions = 0 iPathSeq = 0
          dFacPct  = 0  dQsPct = 0  dORPct = 0
          dS1Pct   = 0  dS2Pct = 0  dS3Pct = 0
          dF1Pct   = 0  dF2Pct = 0  dF3Pct = 0.
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                      AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100)
                      AND CESSION.Rec_Sign  = "0" NO-LOCK:
       ASSIGN nCessions = nCessions + 1
              i = LOOKUP(CESSION.Class_Code, cClasses)
              dNetPremium = (IF PRODUCT.Group_Pol 
                                THEN LD_IssuedPrm
                                ELSE CESSION.NetPremium)
              tCessPrem   = tCessPrem   + dNetPremium
              iPathSeq[i] = CESSION.Path_Seq
              dPremium[i] = dPremium[i] + dNetPremium
              dFacPct [i] = CESSION.FacPct 
              dQsPct  [i] = CESSION.QsPct
              dS1Pct  [i] = CESSION.SnSAR[1] * 100 / CESSION.Sum_at_Risk
              dS2Pct  [i] = CESSION.SnSAR[2] * 100 / CESSION.Sum_at_Risk
              dS3Pct  [i] = CESSION.SnSAR[3] * 100 / CESSION.Sum_at_Risk
              dF1Pct  [i] = CESSION.FoSAR[1] * 100 / CESSION.Sum_at_Risk
              dF2Pct  [i] = CESSION.FoSAR[2] * 100 / CESSION.Sum_at_Risk
              dF3Pct  [i] = CESSION.FoSAR[3] * 100 / CESSION.Sum_at_Risk.
   END.
   IF tcessPrem = 0 THEN DO:
       FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                          AND CESSION.Policy_No = POLCOM.Policy_No
                          AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                          AND CESSION.Rec_Sign  = "0" NO-LOCK:
           ASSIGN nCessions = nCessions + 1
                  i = LOOKUP(CESSION.Class_Code, cClasses)
                  dNetPremium = CESSION.NetPremium
                  tCessPrem   = tCessPrem   + dNetPremium
                  iPathSeq[i] = CESSION.Path_Seq
                  dPremium[i] = dPremium[i] + dNetPremium.
           IF dFacPct[i] + dQsPct[i] + dS1Pct[i] + dS2PcT[i] + dS3Pct[i] + dF1Pct[i] + dF2Pct[i] + dF3Pct[i] = 0 THEN
              ASSIGN dFacPct [i] = CESSION.FacPct 
                  dQsPct  [i] = CESSION.QsPct
                  dS1Pct  [i] = CESSION.SnSAR[1] * 100 / CESSION.Sum_at_Risk
                  dS2Pct  [i] = CESSION.SnSAR[2] * 100 / CESSION.Sum_at_Risk
                  dS3Pct  [i] = CESSION.SnSAR[3] * 100 / CESSION.Sum_at_Risk
                  dF1Pct  [i] = CESSION.FoSAR[1] * 100 / CESSION.Sum_at_Risk
                  dF2Pct  [i] = CESSION.FoSAR[2] * 100 / CESSION.Sum_at_Risk
                  dF3Pct  [i] = CESSION.FoSAR[3] * 100 / CESSION.Sum_at_Risk.
       END.                                      
   END.
   IF tcessPrem = 0 THEN DO:
       FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                          AND CESSION.Policy_No = POLCOM.Policy_No
                          AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                          AND CESSION.Rec_Sign  <= "3" NO-LOCK:
           ASSIGN nCessions = nCessions + 1
                  i = LOOKUP(CESSION.Class_Code, cClasses)
                  dNetPremium = CESSION.NetPremium
                  tCessPrem   = tCessPrem   + dNetPremium
                  iPathSeq[i] = CESSION.Path_Seq
                  dPremium[i] = dPremium[i] + dNetPremium.
           IF dFacPct[i] + dQsPct[i] + dS1Pct[i] + dS2PcT[i] + dS3Pct[i] + dF1Pct[i] + dF2Pct[i] + dF3Pct[i] = 0 THEN
              ASSIGN dFacPct [i] = CESSION.FacPct 
                  dQsPct  [i] = CESSION.QsPct
                  dS1Pct  [i] = CESSION.SnSAR[1] * 100 / CESSION.Sum_at_Risk
                  dS2Pct  [i] = CESSION.SnSAR[2] * 100 / CESSION.Sum_at_Risk
                  dS3Pct  [i] = CESSION.SnSAR[3] * 100 / CESSION.Sum_at_Risk
                  dF1Pct  [i] = CESSION.FoSAR[1] * 100 / CESSION.Sum_at_Risk
                  dF2Pct  [i] = CESSION.FoSAR[2] * 100 / CESSION.Sum_at_Risk
                  dF3Pct  [i] = CESSION.FoSAR[3] * 100 / CESSION.Sum_at_Risk.
      END.
   END.

   /* APPROXIMATION FOR EXCESS CASES */
   IF i > 0 AND (dFacPct[i] + dQsPct[i] + dS1Pct[i] + dS2PcT[i] + dS3Pct[i] + 
                               dF1Pct[i] + dF2Pct[i] + dF3Pct[i] > 100) THEN DO: 
      ASSIGN 
          LD_Pct = dFacPct[i] + dQsPct[i] + dS1Pct[i] + dS2PcT[i] + dS3Pct[i] + 
                                            dF1Pct[i] + dF2Pct[i] + dF3Pct[i]
          dFacPct [i] = dFacPct [i] / LD_Pct * 100 
          dQsPct  [i] = dQsPct  [i] / LD_Pct * 100
          dS1Pct  [i] = dS1Pct  [i] / LD_Pct * 100
          dS2Pct  [i] = dS2Pct  [i] / LD_Pct * 100
          dS3Pct  [i] = dS3Pct  [i] / LD_Pct * 100
          dF1Pct  [i] = dF1Pct  [i] / LD_Pct * 100
          dF2Pct  [i] = dF2Pct  [i] / LD_Pct * 100
          dF3Pct  [i] = dF3Pct  [i] / LD_Pct * 100.
   END.
   
   DO i = 1 TO iNbrClasses:
       ASSIGN dClassRatio = dPremium[i] / tCessPrem.
       IF dPremium[i] = 0 AND
          tCessPrem > 0 THEN NEXT.
       IF nCessions = 0 THEN NEXT.
       IF dClassRatio = ? THEN DO:
           ASSIGN dClassRatio = 1
                  dS1Pct[i] = 0  dS2Pct[i] = 0  dS3Pct[i] = 0
                  dF1Pct[i] = 0  dF2Pct[i] = 0  dF3Pct[i] = 0
                  dQSPct[i] = 100.
       END.
      
       CREATE T-Temp.
       ASSIGN T-Temp.Product     = POLCOM.Product
              T-Temp.Policy_No   = POLCOM.Policy_No
              T-Temp.Class_Code  = ENTRY(i, cClasses)
              T-Temp.Path_Seq    = iPathSeq[i]
              T-Temp.Inception   = POLCOM.Inception
              T-Temp.Expiry      = POLCOM.Expiry
              T-Temp.EarnedRatio = dEarnedRatio
              T-Temp.IssuedNet   = ROUND(dNetBasicAmt * dClassRatio, iRound) 
              T-Temp.IssuedPrm   = ROUND(LD_IssuedPrm * dClassRatio, iRound)
              T-Temp.Reserve     = ROUND(LD_PrmReserv * dClassRatio, iRound)
              T-Temp.QsPct       = dQsPct[i]
              T-Temp.ORPct       = 0
              T-Temp.SnPct[1]    = dS1Pct[i]
              T-Temp.SnPct[2]    = dS2Pct[i]
              T-Temp.SnPct[3]    = dS3Pct[i]
              T-Temp.FnPct[1]    = dF1Pct[i]
              T-Temp.FnPct[2]    = dF2Pct[i]
              T-Temp.FnPct[3]    = dF3Pct[i].
              

       /*IF nCessions = 0 THEN DO:
           ASSIGN T-Temp.ORPct = 100.
           RETURN "".
       END.*/              
       FIND RIPATH WHERE RIPATH.Class_Code = T-Temp.Class_Code
                     AND RIPATH.Path_Seq   = T-Temp.Path_Seq NO-LOCK NO-ERROR.
       IF AVAIL RIPATH THEN DO:
           IF RIPATH.LinkClass <> RIPATH.Class_Code THEN
               ASSIGN cSecClass = RIPATH.LinkClass
                      iSecPSeq  = RIPATH.LinkSeq.
           ELSE 
               ASSIGN cSecClass = RIPATH.Class_Code
                      iSecPSeq  = RIPATH.Path_Seq.         
           FIND TTYSECUR WHERE TTYSECUR.Class_Code = cSecClass
                           AND TTYSECUR.Path_Seq   = iSecPSeq
                           AND TTYSECUR.Type = "QS"
                           AND TTYSECUR.PIN = GI_CoPIN NO-LOCK NO-ERROR.
           IF AVAIL TTYSECUR THEN
               T-Temp.ORPct = TTYSECUR.Sec_Share.
       END.

       ASSIGN T-Temp.TreatyShare = T-Temp.IssuedNet * 
                                  (T-Temp.SnPct[1]  + T-Temp.SnPct[2]  + T-Temp.SnPct[3]  + 
                                   T-Temp.FnPct[1]  + T-Temp.FnPct[2]  + T-Temp.FnPct[3]  + 
                                  (T-Temp.QsPct - (T-Temp.QsPct * T-Temp.ORPct / 100 ))) / 100.
       RUN ComputeRICom.
   END.
END.
RETURN "".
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
  DISPLAY LD_AsAtDate LL_AllProducts REP-MSG1 REP-MSG2 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  ENABLE BROWSE-2 B_Print LD_AsAtDate LL_AllProducts B_Cancel RECT-147 RECT-148 
      WITH FRAME MAIN-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel C-Win 
PROCEDURE ExportToExcel :
DEF VAR LD_ComEarned AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName   = GC_Dir + "UnRICom.txt"
          LC_Files    = cFileName
          cSheetsList = cFileName
          iXNRec      = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH T-Temp NO-LOCK:
       IF T-Temp.TreatyCom = 0 THEN NEXT.
       LD_ComEarned = T-Temp.TreatyCom * T-Temp.EarnedRatio.
       LL_Found = TRUE.
       EXPORT STREAM X-STREAM DELIMITER ","
             T-Temp.Product         
             T-Temp.Policy_No               
             "d" + STRING(T-Temp.Inception, "99/99/9999")
             (IF T-Temp.Expiry <> ? THEN "d" + STRING(T-Temp.Expiry, "99/99/9999") ELSE "")
             T-Temp.Class_Code + "/" + STRING(T-Temp.Path_Seq, "999")
             STRING(T-Temp.EarnedRatio, "->>9.9999") 
             STRING(T-Temp.TreatyShare, "->>>,>>>,>>9.99")
             STRING(T-Temp.TreatyCom, "->>>,>>>,>>9.99")
             STRING(LD_ComEarned, "->>>,>>>,>>9.99")
             STRING(T-Temp.TreatyCom - LD_ComEarned, "->>>,>>>,>>9.99").
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   cFileName = GC_Dir + "UnRIComHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
         CAPS(GC_CoName)
         GC_UserID
         "Date: " + STRING(TODAY,"99/99/9999")
         "Time: " + STRING(TIME, "HH:MM")
         STRING(LD_AsAtDate, "99/99/9999").
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "UnRIComHdr.txt" + "," + cSheetsList
          cDestSheetCol  = ","
          cXLSNRec       = "1," + TRIM(String(iXnRec,">>>>>9"))
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.
   SESSION:SET-WAIT-STATE ("").
END.
IF NOT LL_Found THEN DO:
    ASSIGN REP-MSG1 = "No Data to Print."
           REP-MSG2 = "".
    DISPLAY REP-MSG1 REP-MSG2
        WITH FRAME MAIN-FRAME.
    RETURN NO-APPLY.
END.
ELSE DO:
    RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindTreaty C-Win 
PROCEDURE FindTreaty :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
DEF INPUT PARAM  pType AS CHAR NO-UNDO.
DEF OUTPUT PARAM pCom  AS DEC  NO-UNDO.

FIND TREATY WHERE TREATY.Class_Code = T-Temp.Class_Code 
              AND TREATY.Path_Seq   = T-Temp.Path_Seq 
              AND TREATY.TYPE       = pType
              AND TREATY.Acc_Seq    = 1  NO-LOCK NO-ERROR.
IF NOT AVAIL TREATY THEN RETURN "No-treaty".
ASSIGN pCom = TREATY.ComRate.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate C-Win 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Policy       AS CHAR NO-UNDO.
DEF VAR LC_Status       AS CHAR NO-UNDO.
DEF VAR cStatus         AS CHAR NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:

   RUN DeleteTempTable.
   ASSIGN LL_Started = YES
          LL_Stopped = NO.
   INSURANCE-PRODUCT:
   FOR EACH PRODUCT WHERE (LL_ALLProducts OR PRODUCT.Product = T-PRODUCT.Product)
                      AND PRODUCT.Category <> "L" NO-LOCK:

       ASSIGN iNbrClasses = 0
              cClasses = "".
       FOR EACH PRODRI WHERE PRODRI.Product = PRODUCT.Product NO-LOCK:
           ASSIGN cClasses = cClasses + MIN(cClasses, ",") + PRODRI.Class_Code
                  iNbrClasses = iNbrClasses + 1.
       END.
       IF iNbrClasses = 0 THEN NEXT INSURANCE-PRODUCT.

       IF {&MARINE-PRODUCT} THEN 
           LC_Status = (IF LC_StatusList = "AICS" THEN "AISCX" ELSE "AICS").
       ELSE
           LC_Status = LC_StatusList.


       DO i = 1 TO LENGTH(LC_Status):
           ASSIGN cStatus = SUBSTR(LC_Status,i,1).
           POLICY-RECORD:
           FOR EACH POLCOM WHERE POLCOM.Product     = PRODUCT.Product
                             AND POLCOM.Rec_Type    = "1"
                             AND POLCOM.Status_Code = cStatus NO-LOCK:
    
               /* TEMPLATE CODE ***********************/
               PROCESS EVENTS.
               IF LL_Stopped THEN LEAVE INSURANCE-PRODUCT.
               ASSIGN LC_Policy = POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) 
                      REP-MSG1  = LC_Policy
                      REP-MSG2  = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
               DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-FRAME.
               /* END OF TEMPLATE CODE ****************/
    
               ASSIGN LD_BegYear = LD_MainBegYear.

               IF INDEX("AI", cStatus) = 0 THEN DO:
                  IF POLCOM.Status_Date <= LD_AsAtDate THEN NEXT POLICY-RECORD.
               END.
               ELSE DO:
                   IF {&MARINE-PRODUCT} THEN DO:
                       ASSIGN LD_BegYear = LD_MarineBegYear. 
                       IF POLCOM.Inception < LD_BegYear THEN DO:
                           IF NOT CAN-FIND(FIRST SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                                                          AND SUBFYL.Policy_No = POLCOM.Policy_No
                                                          AND SUBFYL.FC_Net > 0
                                                          AND SUBFYL.Issued >= LD_BegYear NO-LOCK)
                            THEN NEXT POLICY-RECORD.
                       END.
                   END.
                   ELSE DO:
                       IF POLCOM.Expiry <= LD_AsAtDate THEN NEXT POLICY-RECORD.
                   END.
               END.
               ASSIGN LD_IssuedPrm   = 0
                      LD_EarnedPrm   = 0
                      LD_PrmReserv   = 0
                      dNetBasicAmt   = 0
                      LD_Inception = (IF PRODUCT.WholePeriod 
                                         THEN DATE(01,01,1900) 
                                         ELSE POLCOM.Inception).
    
               IF NOT PRODUCT.WholePeriod AND POLCOM.Inception >= LD_AsAtDate THEN DO:
                   FIND LAST B-POLCOM WHERE B-POLCOM.Rec_Type  = "2"
                                        AND B-POLCOM.Product   = POLCOM.Product
                                        AND B-POLCOM.Policy_No = POLCOM.Policy_No
                                        AND B-POLCOM.Expiry   >= LD_AsAtDate NO-LOCK NO-ERROR.
                   IF AVAIL B-POLCOM THEN DO:
                       ASSIGN LD_Inception = B-POLCOM.Inception.
                   END.                      
               END.
               SUBSCRIPTION-RECORD:
               FOR EACH SUBFYL WHERE SUBFYL.Product    = POlCOM.Product
                                 AND SUBFYL.Policy_No  = POLCOM.Policy_No
                                 AND SUBFYL.LC_Net <> 0  
                                 AND SUBFYL.Inception >= LD_Inception
                                 AND SUBFYL.Issued    <= LD_AsAtDate NO-LOCK:
                   IF {&OPEN-COVER} AND
                      SUBFYL.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT SUBSCRIPTION-RECORD.
    
                   IF SUBFYL.Issued < LD_BegYear AND
                      SUBFYL.Expiry < LD_BegYear THEN NEXT SUBSCRIPTION-RECORD.
                   IF {&MARINE-PRODUCT} THEN DO:
                      IF SUBFYL.Issued < LD_BegYear THEN NEXT SUBSCRIPTION-RECORD.
                      IF SUBFYL.Inception > LD_AsAtDate THEN DO:
                         ASSIGN dEarnedRatio = 0.
                      END.
                      ELSE DO:
                         ASSIGN dEarnedRatio = 1 - {&MARINE-PCT}.
                      END.
                   END. 
                   ELSE DO:
                      IF SUBFYL.Expiry <= LD_AsAtDate THEN DO:
                         ASSIGN dEarnedRatio = 1.
                      END.
                      ELSE DO:
                         IF SUBFYL.Inception > LD_AsAtDate THEN DO:
                            ASSIGN dEarnedRatio = 0.
                         END.
                         ELSE DO:
                            ASSIGN dEarnedRatio = (LD_AsAtDate - SUBFYL.Inception) /
                                                  (SUBFYL.Expiry - SUBFYL.Inception).
                         END.
                      END.
                   END.

                   ASSIGN LD_IssuedPrm = LD_IssuedPrm + SUBFYL.LC_Net
                          dEarnedPrm   = ROUND(SUBFYL.LC_Net * dEarnedRatio, iRound)
                          dPrmReserv   = (SUBFYL.LC_Net - dEarnedPrm)
                          LD_EarnedPrm = LD_EarnedPrm + dEarnedPrm
                          LD_PrmReserv = LD_PrmReserv + dPrmReserv
                          dNetBasicAmt = dNetBasicAmt +  SUBFYL.LC_Net.
               END. /* SUBSCRIPTION-RECORD */

               ASSIGN dEarnedRatio = LD_EarnedPrm / LD_IssuedPrm.
    
               IF LD_IssuedPrm <= 0 THEN NEXT POLICY-RECORD. 
               
               IF LD_PrmReserv < 0 THEN
                   ASSIGN LD_EarnedPrm = LD_IssuedPrm
                          LD_PrmReserv = 0.
    
               RUN Distribute.

           END. /* POLICY-RECORD */
       END.  /* Do Status */
   END. /* FOR EACH PRODUCT... */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetBegYear C-Win 
PROCEDURE SetBegYear :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_MainBegYear = LD_AsAtDate.
   RUN lib\SubMth.p (INPUT-OUTPUT LD_MainBegYear, 12).
   LD_MainBegYear = LD_MainBegYear + 1.

   ASSIGN LD_MarineBegYear = LD_AsAtDate.
   RUN lib\SubMth.p (INPUT-OUTPUT LD_MarineBegYear, 3).
   LD_MarineBegYear = LD_MarineBegYear + 1.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

