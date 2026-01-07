&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\funds\FundIntr.w
  Description: General Fund Interest Rates
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "FUNDINTR"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER FUNDS FOR FUNDS.
&ELSE
FIND FUNDS WHERE FUNDS.FundCode = "G1-USD" NO-LOCK NO-ERROR.
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.

DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.


DEF VAR LD_PrvValue AS DEC  NO-UNDO.

DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.

DEF BUFFER b-fundintr FOR fundintr.
/* DEFINE TEMP-TABLES HERE 
DEF TEMP-TABLE T-TableName NO-UNDO
    FIELD 
    INDEX T-TableName .
*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FUNDINTR

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW FUNDINTR.RateYear ~
FUNDINTR.PreAnnRate FUNDINTR.FinalRateDate FUNDINTR.FinalRate ~
FUNDINTR.FinalAnnouncedDate FUNDINTR.Adjusted FUNDINTR.AdjustedOn 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW FUNDINTR.PreAnnRate ~
FUNDINTR.FinalRate 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW FUNDINTR
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW FUNDINTR
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH FUNDINTR ~
      WHERE FUNDINTR.FundCode = FUNDS.FundCode NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH FUNDINTR ~
      WHERE FUNDINTR.FundCode = FUNDS.FundCode NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW FUNDINTR
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW FUNDINTR


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_Done MAIN-BRW Bn_CreateRate 
&Scoped-Define DISPLAYED-FIELDS FUNDS.FundCode FUNDS.FundDesc 
&Scoped-define DISPLAYED-TABLES FUNDS
&Scoped-define FIRST-DISPLAYED-TABLE FUNDS


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Compute 
     LABEL "Compute..." 
     SIZE 18.8 BY 1.14.

DEFINE BUTTON Bn_CreateRate 
     LABEL "Create Rate..." 
     SIZE 18.8 BY 1.14.

DEFINE BUTTON Bn_FinalRate 
     LABEL "Final Rate..." 
     SIZE 18.8 BY 1.14.

DEFINE BUTTON Bn_NoDecl 
     LABEL "No Declaration..." 
     SIZE 18.8 BY 1.14.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 108.6 BY 1.57.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      FUNDINTR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      FUNDINTR.RateYear COLUMN-LABEL " Y e a r" FORMAT "9999":U
            COLUMN-FONT 8
      FUNDINTR.PreAnnRate COLUMN-LABEL " Pre-Announced!Rate" FORMAT ">9.99 %":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      FUNDINTR.FinalRateDate COLUMN-LABEL " Final Rate ! Application" FORMAT "99/99/9999":U
            COLUMN-FONT 8 LABEL-FGCOLOR 15 LABEL-BGCOLOR 2
      FUNDINTR.FinalRate COLUMN-LABEL " Final Rate" FORMAT ">9.99 %":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4 LABEL-FGCOLOR 14 LABEL-BGCOLOR 1
      FUNDINTR.FinalAnnouncedDate COLUMN-LABEL " Final  Rate!Announcement" FORMAT "99/99/9999":U
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 2
      FUNDINTR.Adjusted COLUMN-LABEL "Portfolio!Adjsuted" FORMAT "yes/no":U
            WIDTH 8.8 COLUMN-FGCOLOR 12 COLUMN-FONT 8 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      FUNDINTR.AdjustedOn COLUMN-LABEL " Adjusted  on" FORMAT "99/99/9999":U
            WIDTH 12.6 COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
  ENABLE
      FUNDINTR.PreAnnRate
      FUNDINTR.FinalRate
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 89 BY 8.91
         BGCOLOR 15 FGCOLOR 1 FONT 4 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Print AT ROW 1.57 COL 92
     B_Help AT ROW 1.57 COL 98
     B_Done AT ROW 1.57 COL 104
     MAIN-BRW AT ROW 3.05 COL 1.6
     Bn_CreateRate AT ROW 3.1 COL 91.4
     Bn_Compute AT ROW 4.43 COL 91.4
     Bn_FinalRate AT ROW 5.71 COL 91.4
     Bn_NoDecl AT ROW 7.05 COL 91.6
     FUNDS.FundCode AT ROW 1.76 COL 2.6 NO-LABEL FORMAT " X(10)"
           VIEW-AS TEXT 
          SIZE 20.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 23
     FUNDS.FundDesc AT ROW 1.76 COL 22 COLON-ALIGNED NO-LABEL FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 63.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 23
     " General Fund" VIEW-AS TEXT
          SIZE 14.2 BY .62 AT ROW 1.05 COL 3
     RECT-145 AT ROW 1.38 COL 1.6
     SPACE(0.99) SKIP(9.14)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "General Fund Interest Rates Maintenance".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   FRAME-NAME                                                           */
/* BROWSE-TAB MAIN-BRW B_Done MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Compute IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_FinalRate IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_NoDecl IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FUNDS.FundCode IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L EXP-FORMAT                                         */
/* SETTINGS FOR FILL-IN FUNDS.FundDesc IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.FUNDINTR"
     _Where[1]         = "FUNDINTR.FundCode = FUNDS.FundCode"
     _FldNameList[1]   > ims.FUNDINTR.RateYear
"FUNDINTR.RateYear" " Y e a r" ? "character" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > ims.FUNDINTR.PreAnnRate
"FUNDINTR.PreAnnRate" " Pre-Announced!Rate" ? "decimal" ? 9 8 9 15 ? yes ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[3]   > ims.FUNDINTR.FinalRateDate
"FUNDINTR.FinalRateDate" " Final Rate ! Application" ? "date" ? ? 8 2 15 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[4]   > ims.FUNDINTR.FinalRate
"FUNDINTR.FinalRate" " Final Rate" ? "decimal" ? 1 4 1 14 ? yes ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[5]   > ims.FUNDINTR.FinalAnnouncedDate
"FUNDINTR.FinalAnnouncedDate" " Final  Rate!Announcement" ? "date" ? ? ? 2 15 ? no ? no no ? yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[6]   > ims.FUNDINTR.Adjusted
"FUNDINTR.Adjusted" "Portfolio!Adjsuted" ? "logical" ? 12 8 15 12 ? no ? no no "8.8" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[7]   > ims.FUNDINTR.AdjustedOn
"FUNDINTR.AdjustedOn" " Adjusted  on" ? "date" ? 12 ? 15 12 ? no ? no no "12.6" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* General Fund Interest Rates Maintenance */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Compute MAIN-FRAME
ON CHOOSE OF Bn_Compute IN FRAME MAIN-FRAME /* Compute... */
DO:                      /* REPLACE BY NEW FLAG ON FUND CMP_COMPOUND */
  IF AVAILABLE funds THEN RUN ComputeRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CreateRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CreateRate MAIN-FRAME
ON CHOOSE OF Bn_CreateRate IN FRAME MAIN-FRAME /* Create Rate... */
DO:
   RUN CreateRate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FinalRate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FinalRate MAIN-FRAME
ON CHOOSE OF Bn_FinalRate IN FRAME MAIN-FRAME /* Final Rate... */
DO:
   RUN FinalRate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_NoDecl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_NoDecl MAIN-FRAME
ON CHOOSE OF Bn_NoDecl IN FRAME MAIN-FRAME /* No Declaration... */
DO:
   RUN NoDeclaration.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN ExportToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE FUNDINTR THEN DO:
      Bn_Compute:SENSITIVE = (NOT FUNDINTR.adjusted).
      Bn_FinalRate:SENSITIVE = no.
      Bn_NoDecl:SENSITIVE = no.
         FIND FIRST B-FUNDINTR WHERE B-FUNDINTR.FUNDCODE = FUNDINTR.FUNDCODE
                                 AND B-FUNDINTR.RATEYEAR = STRING(INT(FUNDINTR.rateyear) - 1,"9999") NO-LOCK NO-ERROR.
         IF NOT AVAILABLE B-FUNDINTR OR B-FUNDINTR.adjusted THEN DO: 
             ASSIGN Bn_FinalRate:SENSITIVE = YES
                    Bn_NoDecl:SENSITIVE    = YES.
         END.
   END.
   ELSE DO:
      ASSIGN Bn_Compute:SENSITIVE = no
             Bn_FinalRate:SENSITIVE = no
             Bn_NoDecl:SENSITIVE = NO.
   END.
   ASSIGN Bn_CreateRate:SENSITIVE = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
/*
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Waiting for Excel, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\claims\BurnCost.xls", GL_Develop)
          cXLSFile    = SESSION:TEMP-DIRECTORY + "BurnCost.xls"
          cXLSCaption = "Medical Burning Cost Analysis as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 6
          iHideSheetsFrom = 5
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
   HIDE cMsg1 IN FRAME MAIN-FRAME.
END.
*/
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
DO WITH FRAME MAIN-FRAME:
   IF SELF:PRIVATE-DATA = "NYD" THEN DO:
      MESSAGE "HELP IS NOT YET DEFINED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRates MAIN-FRAME 
PROCEDURE ComputeRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iDay  AS INT NO-UNDO.
DEF VAR nDays AS INT NO-UNDO.
DEF VAR xDays AS INT NO-UNDO.
DEF VAR dValue AS DEC DECIMALS 7 NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:

   ASSIGN LD_PrvValue = 1.
   FIND FUNDRATE WHERE FUNDRATE.RateYear = STRING( INTEGER(FUNDINTR.RateYear) - 1, "9999")
                   AND FUNDRATE.FundCode = FUNDINTR.FundCode
                   AND FUNDRATE.FundMonth = 12 NO-LOCK NO-ERROR.
   IF AVAILABLE FUNDRATE THEN DO:
      ASSIGN LD_PrvValue = FUNDRATE.SBIDValue[31].
   END.
   IF LD_PrvValue < 1 THEN ASSIGN LD_PrvValue = 1.

   ASSIGN nDays = DATE(12, 31, INTEGER(FUNDINTR.RateYear)) - DATE(1, 1, INTEGER(FUNDINTR.RateYear)) + 1
          xDays = 1.
   FOR EACH FUNDRATE WHERE FUNDRATE.RateYear = FUNDINTR.RateYear
                       AND FUNDRATE.FundCode = FUNDINTR.FundCode:
       DO iDay = 1 TO 31:
          IF iDay > 28 THEN DO:
             dDate = DATE(FUNDRATE.FundMonth, iDay, INTEGER(FUNDRATE.RateYear)) NO-ERROR.
             IF ERROR-STATUS:ERROR THEN LEAVE.
          END.
          
          dValue = ROUND(LD_PrvValue * EXP((1 + (FUNDINTR.PreAnnRate / 100)), (xDays / nDays)), 7).
          xDays = xDays + 1.

          IF FUNDS.BaseOnDividend  THEN ASSIGN dValue = 1.

          ASSIGN FUNDRATE.SNMLValue[iDay] = dValue
                 FUNDRATE.SASKValue[iDay] = dValue
                 FUNDRATE.SBIDValue[iDay] = dValue.
       END.
   
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRatesDsc MAIN-FRAME 
PROCEDURE ComputeRatesDsc :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iDay  AS INT NO-UNDO.
DEF VAR nDays AS INT NO-UNDO.
DEF VAR xDays AS INT NO-UNDO.
DEF VAR dValue AS DEC DECIMALS 7 NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   
   ASSIGN LD_PrvValue = 1.
   FIND FUNDRATE WHERE FUNDRATE.RateYear = STRING( INTEGER(FUNDINTR.RateYear) - 1, "9999")
                   AND FUNDRATE.FundCode = FUNDINTR.FundCode
                   AND FUNDRATE.FundMonth = 12 NO-LOCK NO-ERROR.
   IF AVAILABLE FUNDRATE THEN DO:
      ASSIGN LD_PrvValue = FUNDRATE.SBIDValue[31].
   END.

   ASSIGN LD_PrvValue = LD_PrvValue * (1 + (FUNDINTR.PreAnnRate / 100))
          nDays = DATE(12, 31, INTEGER(FUNDINTR.RateYear)) - DATE(1, 1, INTEGER(FUNDINTR.RateYear)) + 1
          xDays = nDays - 1.
   FOR EACH FUNDRATE WHERE FUNDRATE.RateYear = FUNDINTR.RateYear
                       AND FUNDRATE.FundCode = FUNDINTR.FundCode:
       DO iDay = 1 TO 31:
          IF iDay > 28 THEN DO:
             dDate = DATE(FUNDRATE.FundMonth, iDay, INTEGER(FUNDRATE.RateYear)) NO-ERROR.
             IF ERROR-STATUS:ERROR THEN LEAVE.
          END.
          
          dValue = ROUND(LD_PrvValue / (1 + ((FUNDINTR.PreAnnRate / 100) * (xDays / nDays))), 7).
          xDays = xDays - 1.
          ASSIGN FUNDRATE.SNMLValue[iDay] = dValue
                 FUNDRATE.SASKValue[iDay] = dValue
                 FUNDRATE.SBIDValue[iDay] = dValue.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRatesExp MAIN-FRAME 
PROCEDURE ComputeRatesExp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iDay  AS INT NO-UNDO.
DEF VAR nDays AS INT NO-UNDO.
DEF VAR xDays AS INT NO-UNDO.
DEF VAR dValue AS DEC DECIMALS 7 NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   
   ASSIGN LD_PrvValue = 1.
   FIND FUNDRATE WHERE FUNDRATE.RateYear = STRING( INTEGER(FUNDINTR.RateYear) - 1, "9999")
                   AND FUNDRATE.FundCode = FUNDINTR.FundCode
                   AND FUNDRATE.FundMonth = 12 NO-LOCK NO-ERROR.
   IF AVAILABLE FUNDRATE THEN DO:
      ASSIGN LD_PrvValue = FUNDRATE.SBIDValue[31].
   END.

   ASSIGN nDays = DATE(12, 31, INTEGER(FUNDINTR.RateYear)) - DATE(1, 1, INTEGER(FUNDINTR.RateYear)) + 1
          xDays = 1.
   FOR EACH FUNDRATE WHERE FUNDRATE.RateYear = FUNDINTR.RateYear
                       AND FUNDRATE.FundCode = FUNDINTR.FundCode:
       DO iDay = 1 TO 31:
          IF iDay > 28 THEN DO:
             dDate = DATE(FUNDRATE.FundMonth, iDay, INTEGER(FUNDRATE.RateYear)) NO-ERROR.
             IF ERROR-STATUS:ERROR THEN LEAVE.
          END.
          
          dValue = ROUND(LD_PrvValue * EXP((1 + (FUNDINTR.PreAnnRate / 100)), (xDays / nDays)), 7).
          xDays = xDays + 1.
          ASSIGN FUNDRATE.SNMLValue[iDay] = dValue
                 FUNDRATE.SASKValue[iDay] = dValue
                 FUNDRATE.SBIDValue[iDay] = dValue.
       END.
   
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeRatesMlt MAIN-FRAME 
PROCEDURE ComputeRatesMlt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iDay  AS INT NO-UNDO.
DEF VAR nDays AS INT NO-UNDO.
DEF VAR xDays AS INT NO-UNDO.
DEF VAR dValue AS DEC DECIMALS 7 NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   
   ASSIGN LD_PrvValue = 1.
   FIND FUNDRATE WHERE FUNDRATE.RateYear = STRING( INTEGER(FUNDINTR.RateYear) - 1, "9999")
                   AND FUNDRATE.FundCode = FUNDINTR.FundCode
                   AND FUNDRATE.FundMonth = 12 NO-LOCK NO-ERROR.
   IF AVAILABLE FUNDRATE THEN DO:
      ASSIGN LD_PrvValue = FUNDRATE.SBIDValue[31].
   END.

   ASSIGN LD_PrvValue = LD_PrvValue /* * (1 + (FUNDINTR.PreAnnRate / 100))*/
          nDays = DATE(12, 31, INTEGER(FUNDINTR.RateYear)) - DATE(1, 1, INTEGER(FUNDINTR.RateYear)) + 1
          xDays = nDays - 1.
   FOR EACH FUNDRATE WHERE FUNDRATE.RateYear = FUNDINTR.RateYear
                       AND FUNDRATE.FundCode = FUNDINTR.FundCode:
       DO iDay = 1 TO 31:
          IF iDay > 28 THEN DO:
             dDate = DATE(FUNDRATE.FundMonth, iDay, INTEGER(FUNDRATE.RateYear)) NO-ERROR.
             IF ERROR-STATUS:ERROR THEN LEAVE.
          END.
          
          dValue = ROUND(LD_PrvValue * (1 + ((FUNDINTR.PreAnnRate / 100) * ((nDays - xDays) / nDays))), 7).
          xDays = xDays - 1.
          ASSIGN FUNDRATE.SNMLValue[iDay] = dValue
                 FUNDRATE.SASKValue[iDay] = dValue
                 FUNDRATE.SBIDValue[iDay] = dValue.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRate MAIN-FRAME 
PROCEDURE CreateRate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LYEAR AS INT NO-UNDO.
DEF VAR LM    AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LD_PrvValue = ?.
   FIND FIRST FUNDINTR WHERE FUNDINTR.FundCode = FUNDS.FundCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE FUNDINTR THEN ASSIGN LYEAR = YEAR(FUNDS.FirstOffering).
                             ELSE ASSIGN LYEAR = INTEGER(FUNDINTR.RateYear) + 1.
   LL_WORK = YES.
   IF LYEAR = YEAR(TODAY) + 1 THEN DO:
      LL_Work = no.
      MESSAGE "Are you Creating Pre-Announced Rate for the Year:" YEAR(TODAY) + 1 
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              UPDATE LL_Work.
   END.
   IF LL_WORK THEN DO:
      CREATE FUNDINTR.
      ASSIGN FUNDINTR.FundCode = FUNDS.FundCode
             FUNDINTR.RateYear = STRING(LYEAR,"9999")
             FUNDINTR.PreAnnRate = 0.
      DO LM = 1 TO 12:
         FIND FUNDRATE WHERE FUNDRATE.RateYear = FUNDINTR.RateYear
                         AND FUNDRATE.FundCode = FUNDINTR.FundCode
                         AND FUNDRATE.FundMonth = LM NO-LOCK NO-ERROR.
         IF NOT AVAILABLE FUNDRATE THEN DO:
            CREATE FUNDRATE.
            ASSIGN FUNDRATE.RATEYear  = FUNDINTR.RateYear
                   FUNDRATE.FUNDCode  = FUNDINTR.FundCode
                   FUNDRATE.FUNDMonth = LM.
         END.
      END.
   END.
   /*
   FIND FIRST FUNDINTR WHERE FUNDINTR.FundCode = FUNDS.FundCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE FUNDINTR THEN DO:
      CREATE FUNDINTR.
      ASSIGN FUNDINTR.FundCode = FUNDS.FundCode
             FUNDINTR.RateYear = STRING(YEAR(FUNDS.FirstOffering),"9999")
             FUNDINTR.PreAnnRate = 0
             LD_PrvValue = 1.
   END.
   ELSE DO:
      FIND FIRST FUNDINTR WHERE FUNDINTR.FundCode = FUNDS.FundCode
                            AND FUNDINTR.RateYear = STRING(YEAR(TODAY),"9999") NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FUNDINTR THEN DO:
          CREATE FUNDINTR.
          ASSIGN FUNDINTR.FundCode = FUNDS.FundCode
                 FUNDINTR.RateYear = STRING(YEAR(TODAY),"9999")
                 FUNDINTR.PreAnnRate = 0
                 LD_PrvValue = 1.
      END.
      ELSE DO:
          LL_Work = no.
          MESSAGE "Are you Creating Pre-Announced Rate for the Year:" YEAR(TODAY) + 1 
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            UPDATE LL_Work.
          IF NOT LL_Work THEN RETURN "ERROR".
          CREATE FUNDINTR.
          ASSIGN FUNDINTR.FundCode = FUNDS.FundCode
                 FUNDINTR.RateYear = STRING(YEAR(TODAY) + 1 ,"9999")
                 FUNDINTR.PreAnnRate = 0.
      END.
   END.
   */
   OPEN QUERY MAIN-BRW
          FOR EACH FUNDINTR WHERE FUNDINTR.FundCode = FUNDS.FundCode NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  IF AVAILABLE FUNDS THEN 
    DISPLAY FUNDS.FundCode FUNDS.FundDesc 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Help B_Done MAIN-BRW Bn_CreateRate 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/* DISABLED - ENABLE IF REQUIRED
DEF VAR cFileName   AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = SESSION:TEMP-DIRECTORY + "BCost.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH ... NO-LOCK:
       EXPORT STREAM X-STREAM DELIMITER ","
              .
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = SESSION:TEMP-DIRECTORY + "...Hdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = SESSION:TEMP-DIRECTORY + "...Hdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "W,M" /* Destination Sheet Column */
          cXLSNRec       = "1," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
END.
RETURN "".
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FinalRate MAIN-FRAME 
PROCEDURE FinalRate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR dFinalRate AS DEC NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF FUNDS.BaseOnDividend THEN DO:
       FIND CURRENT FUNDINTR EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE FUNDINTR THEN DO:
          ASSIGN FUNDINTR.FinalRate = dFinalRate
                 FUNDINTR.FinalRateDate = ?
                 FUNDINTR.FinalAnnouncedDate = TODAY.
          FIND CURRENT FUNDINTR  NO-LOCK NO-ERROR.
       END.
   END.
   ELSE DO:
       ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
       RUN VALUE(Getprogram("insur\funds\Regularization.w",GL_Develop)) (BUFFER FUNDINTR).
       ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW
              FRAME MAIN-FRAME:VISIBLE = yes.
   END.
   
MAIN-BRW:REFRESH().
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE NoDeclaration MAIN-FRAME 
PROCEDURE NoDeclaration :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-FUNDINTR FOR FUNDINTR.
MESSAGE "Are you Sure 'No rate declaration' for year" FUNDINTR.rateyear "?"  SKIP(1)
        "Att.: No rate can be defined if Approved."
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              UPDATE LL_Work.
   
IF LL_WORK THEN DO:    
    FIND B-FUNDINTR WHERE RECID(B-FUNDINTR) = RECID(FUNDINTR) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF AVAILABLE B-FUNDINTR THEN DO:
        ASSIGN B-FUNDINTR.FinalRateDate = TODAY 
               B-FUNDINTR.AdjustedOn    = TODAY
               B-FUNDINTR.Adjusted      = YES 
               B-FUNDINTR.FinalRate     = 0.0
               /*B-FUNDINTR.FinalFeesRate = 0.0*/
               B-FUNDINTR.FinalAnnouncedDate = TODAY.
        
        FIND B-FUNDINTR WHERE RECID(B-FUNDINTR) = RECID(FUNDINTR) NO-LOCK NO-ERROR.
            LC_Work = "No Regularization Process for Fund " + B-FUNDINTR.FUNDCODE + 
                                                " year " + B-FUNDINTR.rateyear +
                                                " Rate " + string(B-FUNDINTR.FinalRate) + "%".
        RUN DBSysLog IN DQ-LIB1 ("ALP","Dividend",20,LC_Work).
         
        DO WITH FRAME MAIN-FRAME:
           MAIN-BRW:REFRESH().
        END.
    END.
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_CCCur = SYSENV.Budget_Cur.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_CCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_CCDesc  = CURRENCY.Cur_Desc
          LC_CCShort = CURRENCY.Cur_Short
          LI_CCDec   = CURRENCY.Nbr_Dec.

   /*** COMPANY SPECIFIC SETTINGS
   CASE GC_CoDir:
        WHEN "SNA"  THEN iCur = 3.
        WHEN "NISR" THEN iCur = 3.
               OTHERWISE iCur = 3.
   END CASE.
   ***/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

