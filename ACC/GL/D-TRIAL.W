&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CHART FOR CHART.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

        File: acc\gl\q-trial.w
 Description: Trial Balance Report
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

&SCOPED-DEFINE REP_NAME     "GLTRIAL"
&SCOPED-DEFINE REP_DESC     "Trial Balance"
&SCOPED-DEFINE REP_TABLE    CHART
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   200
&SCOPED-DEFINE PAGE_LENGTH  66
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\gl\"
&SCOPED-DEFINE PROG_NAME    "D-TRIAL.P"
&SCOPED-DEFINE REP_TEMP     "TRIAL.PRN"

/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(UIB_is_Running) NE 0 &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  DEF VAR P_Filename     AS CHAR  NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID     AS RECID NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Empty        AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

DEF VAR LC_Cur     AS CHAR NO-UNDO.
DEF VAR LD_Balance AS DEC  NO-UNDO.
DEF VAR LD_DBTotal AS DEC  NO-UNDO.
DEF VAR LD_CRTotal AS DEC  NO-UNDO.
DEF VAR LC_First   AS CHAR NO-UNDO.
DEF VAR LC_Classes AS CHAR NO-UNDO.
DEF VAR LC_Name    AS CHAR NO-UNDO.
DEF VAR LC_Data    AS CHAR NO-UNDO.
DEF VAR LI_Index   AS INT  NO-UNDO.
DEF VAR LD_DBTotLC AS DEC  NO-UNDO.
DEF VAR LD_CRTotLC AS DEC  NO-UNDO.
DEF VAR LD_DBTotFC AS DEC  NO-UNDO.
DEF VAR LD_CRTotFC AS DEC  NO-UNDO.
DEF VAR LD_DBTotCC AS DEC  NO-UNDO.
DEF VAR LD_CRTotCC AS DEC  NO-UNDO.
DEF VAR LC_DBBal   AS CHAR NO-UNDO.
DEF VAR LC_CRBal   AS CHAR NO-UNDO.
DEF VAR LC_TotDBBal AS CHAR NO-UNDO.
DEF VAR LC_TotCRBal AS CHAR NO-UNDO.
DEF VAR LD_BalFC   AS DEC  NO-UNDO.
DEF VAR LC_BalFC   AS CHAR NO-UNDO.
DEF VAR LC_LCYF    AS CHAR NO-UNDO.
DEF VAR LC_LCY     AS CHAR NO-UNDO.
DEF VAR LC_HLCY    AS CHAR NO-UNDO.
DEF VAR LC_HLCY1   AS CHAR NO-UNDO.
DEF VAR LC_CCYF    AS CHAR NO-UNDO.
DEF VAR LC_CCY     AS CHAR NO-UNDO.
DEF VAR LC_Error   AS CHAR NO-UNDO.
DEF VAR i          AS INT  NO-UNDO.

DEF VAR PI_Month    AS INT  NO-UNDO.
DEF VAR PC_Fiscal   AS CHAR NO-UNDO.
DEF VAR PC_CY       AS CHAR NO-UNDO.
DEF VAR PI_Level    AS INT  NO-UNDO.
DEF VAR PL_PrntAll  AS LOG  NO-UNDO.
DEF VAR P_Filename  AS CHAR NO-UNDO.
DEF VAR LI_Printed  AS INT  NO-UNDO.
                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Fiscal   AS CHAR NO-UNDO.
DEF VAR LI_Month    AS INT  NO-UNDO.
DEF VAR LD_MinDate  AS DATE NO-UNDO.
DEF VAR LC_Filename AS CHAR NO-UNDO.
DEF VAR LC_HdrDate  AS CHAR NO-UNDO.
DEF VAR LI_PageLength  AS INT NO-UNDO.
DEF VAR LC_GL2      AS CHAR NO-UNDO.
DEF VAR LC_GLParent AS CHAR NO-UNDO.
DEF VAR LD_PTotDB   AS DEC  NO-UNDO.
DEF VAR LD_PTotCR   AS DEC  NO-UNDO.
DEF VAR LC_BookRate AS CHAR NO-UNDO.
DEF VAR cTotalsHdr  AS CHAR NO-UNDO.
DEF VAR cTotalLine  AS CHAR NO-UNDO.

/* END VARIABLES.           *****************************************/

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT  11    FORMAT "X(40)"
          "Date:"                      TO 129
          LC_RepDate                   TO 140   FORMAT "X(10)"     SKIP(1)
        "LEVEL"                        AT 45
          PI_Level                              FORMAT "9"
          "TRIAL BALANCE IN"
          LC_HLCY                               FORMAT "X(4)"
          "AT"
          LC_HdrDate                            FORMAT "X(20)"
          "Page:"                      TO 129
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))  FORMAT "X(3)"  SKIP
        "Print Zero Balance A/c?"      AT 11
          PL_PrntAll                       
        LC_Fill                      AT 11 FORMAT "X(130)"

          "-------- B A L A N C E in"  AT 73
            LC_HLCY1                      FORMAT "X(4)"
            "--------" 
          "G/Ledger no Description                                   D3L      D  E  B  I  T    C  R  E  D  I  T " 
                                       AT 11
           "C/Y          Balance in C/Y" 
           "  Book Rate   "
            cTotalsHdr FORMAT "X(39)"
          "----------- --------------------------------------------- --- ------------------- -------------------"
                                       AT 11
           "---- -----------------------" 
           "--------------"
            cTotalLine FORMAT "X(39)"
   WITH FRAME REP-Header PAGE-TOP WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        CHART.GL_No       AT 11 FORMAT "99-999-99.9"
        LC_Name           FORMAT "X(45)"
        LC_Data           FORMAT "XXX"
        LC_DBBal          FORMAT "X(19)"
        LC_CRBal          FORMAT "X(19)"
        LC_Cur            FORMAT "X(4)"
        LC_BalFC          FORMAT "X(22)"
        LC_BookRate       FORMAT "X(14)"
        LC_TotDBBal       FORMAT "X(19)"
        LC_TotCRBal       FORMAT "X(19)"
   WITH FRAME REP-Detail     DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_FILL    AT 11 FORMAT "X(130)" SKIP
        LC_Error   AT 15 FORMAT "X(55)"
        LC_DBBal   AT 73 FORMAT "X(19)"
        LC_CRBal         FORMAT "X(19)"        
        "Printed by:"            TO 133
        LI_User                  TO 140 FORMAT ">>>>>9"
   WITH FRAME REP-TOTALS DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM 
        LC_FILL                  AT  11  FORMAT "X(130)" SKIP
   WITH FRAME REP-Footer WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_Date LC_CY LI_Level LI_Paper LL_PrntAll ~
LL_PrntStructure LL_PrintTotals LL_PrintParentTotals LL_Print3rdParty ~
Bn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LD_Date LC_CY LI_Level LI_Paper LL_PrntAll ~
LL_PrntStructure LL_PrintTotals LL_PrintParentTotals LL_Print3rdParty ~
LL_3rdZeroBal LC_UserID LC_Station LD_Today 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_Date LC_CY LI_Level LI_Paper LL_PrntAll ~
LL_PrntStructure LL_PrintTotals LL_PrintParentTotals LL_Print3rdParty ~
LL_3rdZeroBal 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "&Print":L 
     SIZE 14 BY 1.24.

DEFINE BUTTON Btn_Cancel DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT " X(256)":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 7 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT " X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 26.6 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Trial Balance at" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Level AS INTEGER FORMAT "9":U INITIAL 5 
     LABEL "Level" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 9 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT " X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CY AS CHARACTER INITIAL "LC" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Local C/y", "LC",
"Control C/y", "CC"
     SIZE 55.4 BY 2.29
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_Paper AS INTEGER INITIAL 66 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Lazer Landscape", 66,
"Lineflow Paper", 92
     SIZE 21 BY 2.1 TOOLTIP "Paper Size"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_ParTotals AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Always", 0,
"Only when #Children a/c > 1", 1
     SIZE 32.4 BY 1.62 TOOLTIP "Select when to Print Parent Totals"
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.4 BY 1.19
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.4 BY 12.76.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.4 BY 5.29.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77.2 BY 5.29.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77.2 BY 2.48.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 57.2 BY 2.91.

DEFINE VARIABLE LL_3rdZeroBal AS LOGICAL INITIAL no 
     LABEL "Print 3rd-Party Zero Balance Accounts":L 
     VIEW-AS TOGGLE-BOX
     SIZE 55.2 BY .81
     FGCOLOR 3 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_Print3rdParty AS LOGICAL INITIAL no 
     LABEL "Print Third-Party Accounts":L 
     VIEW-AS TOGGLE-BOX
     SIZE 39.4 BY .81
     FGCOLOR 3 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PrintParentTotals AS LOGICAL INITIAL no 
     LABEL "Print Parent Totals":L 
     VIEW-AS TOGGLE-BOX
     SIZE 29.4 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PrintTotals AS LOGICAL INITIAL no 
     LABEL "Print Accounts Totals" 
     VIEW-AS TOGGLE-BOX
     SIZE 33.4 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PrntAll AS LOGICAL INITIAL no 
     LABEL "Print Zero Balance Accounts":L 
     VIEW-AS TOGGLE-BOX
     SIZE 42 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PrntStructure AS LOGICAL INITIAL no 
     LABEL "Print Structure":L 
     VIEW-AS TOGGLE-BOX
     SIZE 23.8 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LD_Date AT ROW 2.43 COL 20.6 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     LC_CY AT ROW 3.14 COL 47.6 HELP
          "Select Currency of Trial" NO-LABEL
     LI_Level AT ROW 3.62 COL 20.6 COLON-ALIGNED HELP
          "Select Level (0 to 5)" DEBLANK  AUTO-RETURN 
     LI_Paper AT ROW 6.05 COL 82 NO-LABEL
     LL_PrntAll AT ROW 6.1 COL 3.6 HELP
          "Do you want to print Zero Balance Ledgers"
     LL_PrntStructure AT ROW 7.05 COL 3.6 HELP
          "Do you want to print Chart Structure"
     LL_PrintTotals AT ROW 8 COL 3.6
     LL_PrintParentTotals AT ROW 8.95 COL 3.6 HELP
          "Do you want to print Parent a/c Totals?"
     LI_ParTotals AT ROW 9.05 COL 35.6 NO-LABEL
     LL_Print3rdParty AT ROW 11.24 COL 3.6 HELP
          "Do you want to print 3rd-Party Accounts?"
     Bn_Print AT ROW 12 COL 90 HELP
          "Print Report"
     LL_3rdZeroBal AT ROW 12.14 COL 7.4 HELP
          "Do you want to print Zero Balance Ledgers"
     Btn_Cancel AT ROW 13.33 COL 90
     LC_UserID AT ROW 1.43 COL 8 COLON-ALIGNED
     LC_Station AT ROW 1.43 COL 44.8 COLON-ALIGNED
     LD_Today AT ROW 1.43 COL 87.8 COLON-ALIGNED
     REP-MSG1 AT ROW 13.29 COL 14.6 COLON-ALIGNED
     REP-MSG2 AT ROW 13.95 COL 14.6 COLON-ALIGNED
     RECT-2 AT ROW 2.24 COL 1.6
     " Currency" VIEW-AS TEXT
          SIZE 10.2 BY .67 AT ROW 2.43 COL 48
          FONT 4
     RECT-6 AT ROW 2.76 COL 46.8
     " Options" VIEW-AS TEXT
          SIZE 8.6 BY .67 AT ROW 5.29 COL 3.8
          FONT 4
     " Paper" VIEW-AS TEXT
          SIZE 7 BY .67 AT ROW 5.29 COL 82
          FONT 4
     RECT-4 AT ROW 5.57 COL 2.8
     RECT-3 AT ROW 5.57 COL 79.6
     " 3rd-Party" VIEW-AS TEXT
          SIZE 10 BY .67 AT ROW 10.48 COL 4
          FONT 4
     RECT-5 AT ROW 10.76 COL 2.8
     RECT-1 AT ROW 1.14 COL 1.6
     SPACE(0.59) SKIP(12.95)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Trial Balance":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-CHART B "?" ? ims CHART
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR RADIO-SET LC_CY IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Level IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET LI_Paper IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET LI_ParTotals IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_ParTotals:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_3rdZeroBal IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_Print3rdParty IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrintParentTotals IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrintTotals IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrntAll IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrntStructure IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Trial Balance */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   ASSIGN {&LIST-2}
          LI_PageLength = LI_Paper.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} Bn_Print LI_ParTotals
      WITH FRAME MAIN-FRAME.
   RUN ReportLogic.
   IF LI_Printed > 0 THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (P_FileName).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   END.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} Bn_Print
     WITH FRAME MAIN-FRAME.
   IF NOT LL_Print3rdParty THEN
      DISABLE LL_3rdZeroBal WITH FRAME MAIN-FRAME.

   IF LL_PrintParentTotals THEN 
      ENABLE LI_ParTotals WITH FRAME MAIN-FRAME.
   ELSE
      HIDE LI_ParTotals IN FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LI_Level.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Level
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Level MAIN-FRAME
ON LEAVE OF LI_Level IN FRAME MAIN-FRAME /* Level */
DO:
   ASSIGN LI_Level.
   IF LI_Level < 5 THEN DO:
      ASSIGN LL_Print3rdParty = no
             LL_3rdZeroBal    = no
             LL_PrintParentTotals = no.
      DISPLAY LL_Print3rdParty LL_3rdZeroBal LL_PrintParentTotals WITH FRAME MAIN-FRAME.
      DISABLE LL_Print3rdParty LL_3rdZeroBal LL_PrintParentTotals WITH FRAME MAIN-FRAME.
      HIDE LI_ParTotals IN FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ENABLE LL_Print3rdParty LL_3rdZeroBal LL_PrintParentTotals WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Paper
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Paper MAIN-FRAME
ON VALUE-CHANGED OF LI_Paper IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_Paper.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_ParTotals
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ParTotals MAIN-FRAME
ON VALUE-CHANGED OF LI_ParTotals IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_ParTotals.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Print3rdParty
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Print3rdParty MAIN-FRAME
ON VALUE-CHANGED OF LL_Print3rdParty IN FRAME MAIN-FRAME /* Print Third-Party Accounts */
DO:
   ASSIGN LL_Print3rdParty.
   IF NOT LL_Print3rdParty THEN DO:
      ASSIGN LL_3rdZeroBal = no.
      DISPLAY LL_3rdZeroBal WITH FRAME MAIN-FRAME.
      DISABLE LL_3rdZeroBal WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ENABLE LL_3rdZeroBal WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintParentTotals
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintParentTotals MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintParentTotals IN FRAME MAIN-FRAME /* Print Parent Totals */
DO:
   ASSIGN LL_PrintParentTotals.
   IF LL_PrintParentTotals THEN DO:
      LL_PrntStructure = no.
      DISPLAY LL_PrntStructure LI_ParTotals WITH FRAME MAIN-FRAME.
      ENABLE  LI_ParTotals WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE LI_ParTotals IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintTotals
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintTotals MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintTotals IN FRAME MAIN-FRAME /* Print Accounts Totals */
DO:
   ASSIGN LL_PrintTotals.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrntStructure
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrntStructure MAIN-FRAME
ON VALUE-CHANGED OF LL_PrntStructure IN FRAME MAIN-FRAME /* Print Structure */
DO:
   ASSIGN LL_PrntStructure.
   IF LL_PrntStructure THEN DO:
      LL_PrintParentTotals = no.
      DISPLAY LL_PrintParentTotals WITH FRAME MAIN-FRAME.
      HIDE LI_ParTotals IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* DO NOT CHANGE THIS CODE ************************/
ASSIGN LI_User     = GI_UserNo
       LC_UserID   = GC_UserID
       LD_Today    = TODAY
       LC_Station  = GC_Station
       LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 130)
       LI_Printed  = 0
       LL_Print3rdParty = no
       LI_PageLength = 66.

/* Report Housekeeping Code **********************************************/

FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
RUN lib\GetCYDes.p (Budget_Cur, no, OUTPUT LC_Work).
    ASSIGN LC_CCYF = ENTRY(1,LC_Work)
           LC_CCY  = ENTRY(2,LC_Work).
RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    ASSIGN LC_LCYF = ENTRY(1,LC_Work)
           LC_LCY  = ENTRY(2,LC_Work).

/* End of Report Housekeeping Code **************************************/

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = VOID-WIN.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   /* Report Code ***********************************************/
   ASSIGN LD_Date    = TODAY
          LL_Work    = LC_CY:REPLACE(LC_LCYF, "LC", "Local C/y")
          LL_Work    = LC_CY:REPLACE(LC_CCYF, "CC", "Control C/y")
          LD_Date    = TODAY
          LL_Started = no.
   /* End of Report Code ****************************************/

   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckEOP MAIN-FRAME 
PROCEDURE CheckEOP :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_SDBBal   AS CHAR NO-UNDO.
DEF VAR LC_SCRBal   AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
       IF LINE-COUNTER(R-STREAM) > LI_PageLength - {&HEADER_SIZE} THEN DO:

          ASSIGN LC_SDBBal = LC_DBBal
                 LC_SCRBal = LC_CRBal
                 LC_DBBal  = STRING(LD_DBTotal,">>>,>>>,>>>,>>9.99<")
                 LC_CRBal  = STRING(LD_CRTotal,">>>,>>>,>>>,>>9.99<")
                 LC_Error  = "                        *** Running Totals / " + LC_HLCY1 + " ***".
          DISPLAY STREAM R-STREAM 
                  LC_Fill
                  LC_Error
                  LC_DBBal
                  LC_CRBal
                  LI_User
             WITH FRAME REP-TOTALS.
          ASSIGN LC_DBBal = LC_SDBBal
                 LC_CRBal = LC_SCRBal.
          DOWN STREAM R-STREAM 1 WITH FRAME REP-TOTALS.
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.
       END.    
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LD_Date LC_CY LI_Level LI_Paper LL_PrntAll LL_PrntStructure 
          LL_PrintTotals LL_PrintParentTotals LL_Print3rdParty LL_3rdZeroBal 
          LC_UserID LC_Station LD_Today 
      WITH FRAME MAIN-FRAME.
  ENABLE LD_Date LC_CY LI_Level LI_Paper LL_PrntAll LL_PrntStructure 
         LL_PrintTotals LL_PrintParentTotals LL_Print3rdParty Bn_Print 
         Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Print3rdParty MAIN-FRAME 
PROCEDURE Print3rdParty :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Nbr   AS INT NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Nbr  = 0.
   FOR EACH ACCOUNTS WHERE ACCOUNTS.GL_No = CHART.GL_No NO-LOCK,
       EACH TPACCTF WHERE TPACCTF.Fiscal_Year = PC_Fiscal
                      AND TPACCTF.PIN         = ACCOUNTS.PIN
                      AND TPACCTF.PIN_Seq     = ACCOUNTS.PIN_Seq 
                      AND ACCOUNTS.Acc_Status = no NO-LOCK:
       ASSIGN LC_Name = STRING(ACCOUNTS.PIN,">>>>>>>9") + "-" + STRING(ACCOUNTS.PIN_Seq,"99") + " " +
                        ACCOUNTS.Acc_Name 
              LC_Data = STRING(ACCOUNTS.Acc_Status, "S/")
              LD_Balance = 0 LD_DBTotLC = 0 LD_CRTotLC = 0
              LD_DBTotFC = 0 LD_CRTotFC = 0 LD_DBTotCC = 0 LD_CRTotCC = 0.
       IF PI_Month = 0 OR
          PI_Month = 12 THEN
          ASSIGN LD_DBTotLC = TPACCTF.LC_Debit[14]
                 LD_CRTotLC = TPACCTF.LC_Credit[14]
                 LD_DBTotFC = TPACCTF.FC_Debit[14]
                 LD_CRTotFC = TPACCTF.FC_Credit[14]
                 LD_DBTotCC = TPACCTF.CC_Debit[14]
                 LD_CRTotCC = TPACCTF.CC_Credit[14]
                 LD_BalFC   = LD_CRTotFC - LD_DBTotFC.
       ELSE DO:
          ASSIGN LD_DBTotLC = TPACCTF.LC_Debit[13]
                 LD_CRTotLC = TPACCTF.LC_Credit[13]
                 LD_DBTotFC = TPACCTF.FC_Debit[13]
                 LD_CRTotFC = TPACCTF.FC_Credit[13]
                 LD_DBTotCC = TPACCTF.CC_Debit[13]
                 LD_CRTotCC = TPACCTF.CC_Credit[13].
          IF LD_Date <> LD_MinDate THEN DO:
             DO i = 1 TO PI_Month:
                ASSIGN LD_DBTotLC = LD_DBTotLC + TPACCTF.LC_Debit[i]
                       LD_CRTotLC = LD_CRTotLC + TPACCTF.LC_Credit[i]
                       LD_DBTotFC = LD_DBTotFC + TPACCTF.FC_Debit[i]
                       LD_CRTotFC = LD_CRTotFC + TPACCTF.FC_Credit[i]
                       LD_DBTotCC = LD_DBTotCC + TPACCTF.CC_Debit[i]
                       LD_CRTotCC = LD_CRTotCC + TPACCTF.CC_Credit[i].
             END.
          END.
          ASSIGN LD_BalFC = LD_CRTotFC - LD_DBTotFC.
       END.
       IF PC_CY = "LC" THEN
          ASSIGN LD_Balance = LD_CRTotLC - LD_DBTotLC.
       ELSE
          ASSIGN LD_Balance = LD_CRTotCC - LD_DBTotCC.
       ASSIGN LC_DBBal = ""
              LC_CRBal = "".
       IF LD_Balance < 0 THEN
          ASSIGN LC_DBBal = STRING (- LD_Balance,">>>,>>>,>>>,>>9.99<").
       ELSE IF LD_Balance > 0 THEN
          ASSIGN LC_CRBal = STRING (  LD_Balance,">>>,>>>,>>>,>>9.99<").
       IF CHART.Cur_Code = "01" OR
          LD_BalFC = 0 THEN
          ASSIGN LC_Cur   = ""
                 LC_BalFC = ""
                 LC_BookRate = "".
       ELSE
          ASSIGN LC_Cur   = CURRENCY.Cur_Short
                 LC_BalFC = STRING(LD_BalFC,">>>,>>>,>>>,>>9.99< DR")
                 LC_BookRate = STRING(ABSOLUTE(LD_Balance / LD_BalFC), ">>>,>>9.999999").
       IF LD_Balance <> 0 OR LL_3rdZeroBal THEN DO:
          ASSIGN LI_Nbr  = LI_Nbr + 1.
          RUN CheckEOP.       
          DISPLAY STREAM R-Stream
                  LC_Name
                  LC_Data
                  LC_DBBal
                  LC_CRBal
                  LC_Cur
                  LC_BalFC
                  LC_BookRate
             WITH FRAME REP-Detail.
          DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
       END.
   END.   
   IF LI_Nbr > 0 THEN DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintParent MAIN-FRAME 
PROCEDURE PrintParent :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
          RUN CheckEOP.
          ASSIGN LC_Work = FILL("-", (CHART.GL_Level - 1)) + " "
                 LC_Name = (IF CHART.GL_Level = 1 
                               THEN ""
                               ELSE LC_Work) + 
                               CHART.GL_Desc
                 LC_Data = (IF CHART.GL_Detail   THEN "X" ELSE " ") +
                           (IF CHART.GL_3rdParty THEN "X" ELSE " ") +
                           STRING(CHART.GL_Level,"9")
                 LC_DBBal = ""
                 LC_CRBal = "".          
          IF CHART.GL_Level = 1 THEN DO:
             DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
             LC_GL2 = SUBSTR(CHART.GL_NO,2).
          END.
          DISPLAY STREAM R-Stream
                  CHART.GL_NO
                  LC_Name
                  LC_Data
             WITH FRAME REP-Detail.
          DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
DEF VAR LI_NDetails AS INT  NO-UNDO.
DEF VAR dCRTotal AS DEC  NO-UNDO.
DEF VAR dDBTotal AS DEC  NO-UNDO.
DO WITH FRAME MAIN-FRAME:

ASSIGN PI_Month   = LI_Month
       PC_Fiscal  = LC_Fiscal
       PC_CY      = LC_CY
       PL_PrntAll = LL_PrntAll
       PI_Level   = LI_Level
       LC_HLCY    = (IF PC_CY = "CC" THEN LC_CCY ELSE LC_LCY)
       LC_HLCY1   = LC_HLCY  LC_GL2     = ""  LC_GLParent = ""       
       REP-MSG1   = ""       REP-MSG2   = ""
       LD_DBTotal = 0        LD_CRTotal = 0   LC_Classes = ""
       LD_PTotDB  = 0        LD_PTotCR  = 0   LI_NDetails = 0
       REP-MSG1:HIDDEN  = no REP-MSG2:HIDDEN  = no.
IF PI_Month = 0 THEN
   ASSIGN LC_HdrDate = "TODAY (" + STRING(TODAY, "99/99/9999") + ")".
ELSE DO:
   IF LD_Date = LD_MinDate THEN
      ASSIGN LC_HdrDate = "END DECEMBER " + STRING(INTEGER(PC_Fiscal) - 1, "9999").
   ELSE
      ASSIGN LC_HdrDate = "END " + CAPS(ENTRY(PI_Month, {incl\Months.i})) + " " + PC_Fiscal.
END.
/* TEMPLATE CODE ***********************/
IF LL_PrintTotals THEN DO:
   ASSIGN cTotalsHdr = "  Total DEBIT /LC     Total CREDIT /LC "
          cTotalLine = "------------------- -------------------".
END.
ELSE DO:
   ASSIGN cTotalsHdr = ""
          cTotalLine = "".
END.
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE VALUE(LI_PageLength).
VIEW STREAM R-STREAM FRAME REP-Header.       
ASSIGN LL_Started = yes
       LL_Stopped = no.
/* END OF TEMPLATE CODE ***********************/

FOR EACH CHART WHERE CHART.GL_Level <= PI_Level OR PI_Level = 0 NO-LOCK,
    EACH CURRENCY OF CHART NO-LOCK:

    /* TEMPLATE CODE ***********************/
    ASSIGN LI_Printed = LI_Printed + 1.
    PROCESS EVENTS.
    IF LL_Stopped THEN LEAVE.
    /* END OF TEMPLATE CODE ****************/
    IF PI_Level = 0 THEN DO:
       ASSIGN LC_First = SUBSTR(CHART.GL_NO,1,1)
              LI_Index = INDEX(LC_Classes,LC_First).
       IF LI_Index > 0 THEN NEXT.
       ASSIGN LC_Classes = LC_Classes + LC_First.
    END.
    ASSIGN LD_Balance = 0
           LD_DBTotLC = 0
           LD_CRTotLC = 0
           LD_DBTotFC = 0
           LD_CRTotFC = 0
           LD_DBTotCC = 0
           LD_CRTotCC = 0.
    IF CHART.GL_Detail OR
       CHART.GL_3rdParty THEN DO:
       IF LL_PrintParentTotals AND
          LC_GLParent > "" AND 
          LC_GLParent <> CHART.GL_Parent AND
          (LD_PTotDB > 0 OR 
           LD_PTotCR > 0) THEN DO:
          IF LI_NDetails > LI_ParTotals THEN DO:
             FIND B-CHART WHERE B-CHART.GL_NO = LC_GLParent NO-LOCK NO-ERROR.
             IF AVAILABLE B-CHART THEN LC_Name = B-CHART.GL_Desc.
                ELSE LC_Name = "".
             ASSIGN LC_DBBal = "-------------------"
                    LC_CRBal = "-------------------".
             DISPLAY STREAM R-Stream
                     LC_DBBal
                     LC_CRBal
                WITH FRAME REP-Detail.
             DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
             ASSIGN LC_DBBal = (IF LD_PTotDB = 0 THEN "" ELSE STRING(LD_PTotDB,">>>,>>>,>>>,>>9.99<"))
                    LC_CRBal = (IF LD_PTotCR = 0 THEN "" ELSE STRING(LD_PTotCR,">>>,>>>,>>>,>>9.99<"))
                    LC_Data  = "***".
             DISPLAY STREAM R-Stream
                     LC_GLParent @ CHART.GL_NO
                     LC_Name
                     LC_Data
                     LC_DBBal
                     LC_CRBal
                WITH FRAME REP-Detail.
             DOWN STREAM R-STREAM 2 WITH FRAME REP-Detail.
          END.
          ASSIGN LD_PTotDB = 0
                 LD_PTotCR = 0
                 LI_NDetails = 0.
       END.
       LC_GLParent = CHART.GL_Parent.
       FIND LEDGER WHERE LEDGER.Fiscal_Year = PC_Fiscal
                     AND LEDGER.GL_NO       = CHART.GL_NO NO-LOCK NO-ERROR.
       IF NOT AVAILABLE LEDGER THEN NEXT.
       IF PI_Month = 0 OR
          PI_Month = 12 THEN
          ASSIGN LD_DBTotLC = LEDGER.LC_Debit[14]
                 LD_CRTotLC = LEDGER.LC_Credit[14]
                 LD_DBTotFC = LEDGER.FC_Debit[14]
                 LD_CRTotFC = LEDGER.FC_Credit[14]
                 LD_DBTotCC = LEDGER.CC_Debit[14]
                 LD_CRTotCC = LEDGER.CC_Credit[14]
                 LD_BalFC   = LD_CRTotFC - LD_DBTotFC.
       ELSE DO:
          ASSIGN LD_DBTotLC = LEDGER.LC_Debit[13]
                 LD_CRTotLC = LEDGER.LC_Credit[13]
                 LD_DBTotFC = LEDGER.FC_Debit[13]
                 LD_CRTotFC = LEDGER.FC_Credit[13]
                 LD_DBTotCC = LEDGER.CC_Debit[13]
                 LD_CRTotCC = LEDGER.CC_Credit[13].
          IF LD_Date <> LD_MinDate THEN DO:
             DO i = 1 TO PI_Month:
                ASSIGN LD_DBTotLC = LD_DBTotLC + LEDGER.LC_Debit[i]
                       LD_CRTotLC = LD_CRTotLC + LEDGER.LC_Credit[i]
                       LD_DBTotFC = LD_DBTotFC + LEDGER.FC_Debit[i]
                       LD_CRTotFC = LD_CRTotFC + LEDGER.FC_Credit[i]
                       LD_DBTotCC = LD_DBTotCC + LEDGER.CC_Debit[i]
                       LD_CRTotCC = LD_CRTotCC + LEDGER.CC_Credit[i].
             END.
          END.
          ASSIGN LD_BalFC = LD_CRTotFC - LD_DBTotFC.
       END.
       IF PC_CY = "LC" THEN
          ASSIGN LD_Balance = LD_CRTotLC - LD_DBTotLC
                 dCRTotal = LD_CRTotLC
                 dDBTotal = LD_DBTotLC.
       ELSE
          ASSIGN LD_Balance = LD_CRTotCC - LD_DBTotCC
                 dCRTotal = LD_CRTotCC
                 dDBTotal = LD_DBTotCC.
    END.
    ELSE DO:
       IF PI_Level = 5 THEN DO:
          IF LL_PrntStructure THEN
             RUN PrintParent.
          NEXT.
       END.
       ASSIGN LC_First = SUBSTR(CHART.GL_NO,1,(PI_Level + 1)).
              /* LC_First = SUBSTR(CHART.GL_NO,1,(CHART.GL_Level + 1)). */
       FOR EACH LEDGER WHERE LEDGER.Fiscal_Year = PC_Fiscal
                         AND LEDGER.GL_NO BEGINS LC_First NO-LOCK:
           IF PI_Month = 0 OR 
              PI_Month = 12 THEN
              ASSIGN LD_DBTotLC = LD_DBTotLC + LEDGER.LC_Debit[14]
                     LD_CRTotLC = LD_CRTotLC + LEDGER.LC_Credit[14]
                     LD_DBTotFC = LD_DBTotFC + LEDGER.FC_Debit[14]
                     LD_CRTotFC = LD_CRTotFC + LEDGER.FC_Credit[14]
                     LD_DBTotCC = LD_DBTotCC + LEDGER.CC_Debit[14]
                     LD_CRTotCC = LD_CRTotCC + LEDGER.CC_Credit[14].
           ELSE DO:
              ASSIGN LD_DBTotLC = LD_DBTotLC + LEDGER.LC_Debit[13]
                     LD_CRTotLC = LD_CRTotLC + LEDGER.LC_Credit[13]
                     LD_DBTotFC = LD_DBTotFC + LEDGER.FC_Debit[13]
                     LD_CRTotFC = LD_CRTotFC + LEDGER.FC_Credit[13]
                     LD_DBTotCC = LD_DBTotCC + LEDGER.CC_Debit[13]
                     LD_CRTotCC = LD_CRTotCC + LEDGER.CC_Credit[13].
              IF LD_Date <> LD_MinDate THEN DO:
                 DO i = 1 TO PI_Month:
                    ASSIGN LD_DBTotLC = LD_DBTotLC + LEDGER.LC_Debit[i]
                           LD_CRTotLC = LD_CRTotLC + LEDGER.LC_Credit[i]
                           LD_DBTotFC = LD_DBTotFC + LEDGER.FC_Debit[i]
                           LD_CRTotFC = LD_CRTotFC + LEDGER.FC_Credit[i]
                           LD_DBTotCC = LD_DBTotCC + LEDGER.CC_Debit[i]
                           LD_CRTotCC = LD_CRTotCC + LEDGER.CC_Credit[i].
                 END.
              END.
           END.
       END.
       ASSIGN LD_BalFC = LD_CRTotFC - LD_DBTotFC.
       IF PC_CY = "LC" THEN
          ASSIGN LD_Balance = LD_CRTotLC - LD_DBTotLC
                 dCRTotal = LD_CRTotLC
                 dDBTotal = LD_DBTotLC.
       ELSE
          ASSIGN LD_Balance = LD_CRTotCC - LD_DBTotCC
                 dCRTotal = LD_CRTotCC
                 dDBTotal = LD_DBTotCC.
    END.

    /* TEMPLATE CODE ***********************/
    ASSIGN REP-MSG1 = STRING(CHART.GL_NO, "99-999-99.9") + " - " + CHART.GL_Desc
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) +
                      ">".
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME MAIN-FRAME.
    /* END OF TEMPLATE CODE ****************/
    
    IF LD_Balance <> 0 OR
       (PL_PrntAll AND CHART.GL_Level = PI_Level) OR
       (PL_PrntAll AND PI_Level < 2) OR
       (CHART.GL_3rdParty AND LL_Print3rdParty) THEN DO:
       RUN CheckEOP.
       IF LL_PrntStructure THEN
          ASSIGN LC_Work = FILL("-", (CHART.GL_Level - 1)) + " "
                 LC_Name = (IF CHART.GL_Level = 1 
                               THEN ""
                               ELSE LC_Work) + CHART.GL_Desc.
       ELSE
          ASSIGN LC_Name = CHART.GL_Desc.
       ASSIGN LC_Data = (IF CHART.GL_Detail   THEN "X" ELSE " ") +
                        (IF CHART.GL_3rdParty THEN "X" ELSE " ") +
                        STRING(CHART.GL_Level,"9")
              LC_DBBal = ""
              LC_CRBal = "".
       IF LD_Balance < 0 THEN
          ASSIGN LC_DBBal = STRING (- LD_Balance,">>>,>>>,>>>,>>9.99<")
                 LD_PTotDB = LD_PTotDB - LD_Balance.
       ELSE IF LD_Balance > 0 THEN
          ASSIGN LC_CRBal = STRING (  LD_Balance,">>>,>>>,>>>,>>9.99<")
                 LD_PTotCR = LD_PTotCR + LD_Balance.
       IF CHART.Cur_Code = "01" OR
          LD_BalFC = 0 THEN
          ASSIGN LC_Cur   = ""
                 LC_BalFC = ""
                 LC_BookRate = "".
       ELSE
          ASSIGN LC_Cur   = CURRENCY.Cur_Short
                 LC_BalFC = STRING(LD_BalFC,">>>,>>>,>>>,>>9.99< DR")
                 LC_BookRate = STRING(ABSOLUTE(LD_Balance / LD_BalFC), ">>>,>>9.999999").

       /* PRINTING 1 LINE */
       IF LC_GL2 > "" AND
          LC_GL2 <> SUBSTR(CHART.GL_No,1,2) THEN DO:
          DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
       END.
       IF LL_PrintTotals THEN DO:
          ASSIGN LC_TotDBBal = (IF dDBTotal = 0 THEN "" ELSE STRING(dDBTotal,">>>,>>>,>>>,>>9.99<"))
                 LC_TotCRBal = (IF dCRTotal = 0 THEN "" ELSE STRING(dCRTotal,">>>,>>>,>>>,>>9.99<")).
       END.
          
       DISPLAY STREAM R-Stream
               CHART.GL_NO
               LC_Name
               LC_Data
               LC_DBBal 
               LC_CRBal                
               LC_Cur
               LC_BalFC
               LC_BookRate
               LC_TotDBBal WHEN LL_PrintTotals
               LC_TotCRBal WHEN LL_PrintTotals
          WITH FRAME REP-Detail.
       DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
       ASSIGN LC_GL2 = SUBSTR(CHART.GL_NO,1,2)
              LI_NDetails = LI_NDetails + 1.
       /* END OF PRINTING 1 LINE */
    END.
    ELSE DO:
       IF PI_Level > 1 AND 
          PI_Level < 5 AND
          CHART.GL_Level <> PI_Level THEN DO:
          IF LL_PrntStructure THEN 
             RUN PrintParent.
          NEXT.
       END.
    END.
    IF LD_Balance < 0 THEN
       ASSIGN LD_DBTotal = LD_DBTotal - LD_Balance.
    ELSE
       ASSIGN LD_CRTotal = LD_CRTotal + LD_Balance.

    /* Print 3rd-Party Details */
    IF CHART.GL_3rdParty AND
       LL_Print3rdParty THEN DO:
       RUN Print3rdParty.
    END.
END.

ASSIGN LC_DBBal = STRING(LD_DBTotal,">>>,>>>,>>>,>>9.99<")
       LC_CRBal = STRING(LD_CRTotal,">>>,>>>,>>>,>>9.99<")
       LC_Error = (IF LL_Stopped THEN "*** Printing STOPPED by User ***"
                   ELSE
                   (IF LD_DBTotal = LD_CRTotal
                       THEN "*** B A L A N C E   V E R I F I E D ***"
                       ELSE "*** ERROR - Difference: " + LC_HLCY1 + " " +
                             TRIM(STRING((LD_CRTotal - LD_DBTotal),">>>,>>>,>>>,>>9.99< DR")) + " ***")
                  ).
DISPLAY STREAM R-STREAM 
        LC_Fill
        LC_Error
        LC_DBBal
        LC_CRBal
        LI_User
   WITH FRAME REP-TOTALS.
DOWN STREAM R-STREAM 1 WITH FRAME REP-TOTALS.
/* PRINT FOOTER */
DISPLAY STREAM R-STREAM 
        LC_Fill
   WITH FRAME REP-Footer.
/* CLOSE PRINTER FILE */
OUTPUT STREAM R-STREAM CLOSE.
ASSIGN LL_Started = no
       REP-MSG1 = (IF LL_Stopped 
                      THEN "Printing was Stopped by User."
                      ELSE (IF LI_Printed > 0 
                               THEN "Printing Normally Terminated."
                               ELSE "Nothing to Print!"))
       REP-MSG2:VISIBLE = no.
DISPLAY REP-MSG1
   WITH FRAME MAIN-FRAME.

IF NOT LL_Stopped AND
   (LD_DBTotal <> LD_CRTotal) THEN DO:
   MESSAGE "Trial Balance is NOT BALANCED!" SKIP(1)
           "Difference:" LC_HLCY1 TRIM(STRING((LD_CRTotal - LD_DBTotal),">>>,>>>,>>>,>>9.99< DR")) SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
END.

END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND FIRST LEDGER NO-LOCK NO-ERROR.
/*   ASSIGN LD_MinDate = DATE(1,1, INTEGER(LEDGER.Fiscal_Year)).*/
   IF LL_Print3rdParty AND
      LI_Level < 5 THEN DO:
      RUN ErrorMsg ("3rd-Party Details requires Level 5!").
      APPLY "ENTRY" TO LI_Level.
      RETURN "ERROR".
   END.
   IF LD_Date = ? THEN DO:
      RUN ErrorMsg ("Trial Balance Date is Missing!").
      APPLY "ENTRY" TO LD_Date.
      RETURN "ERROR".
   END.
   /*
   IF LD_Date > TODAY OR
      LD_Date < LD_MinDate THEN DO:
      RUN ErrorMsg ("Invalid Date - Range: " + STRING(LD_MinDate,"99/99/9999") +
                      " - Today.").
      APPLY "ENTRY" TO LD_Date.
      RETURN "ERROR".
   END. */
   ASSIGN LD_MinDate = DATE(1,1, YEAR(LD_Date)).
   IF LD_Date > TODAY THEN DO:
      RUN ErrorMsg ("Invalid Date - Must be <= Today!").
      APPLY "ENTRY" TO LD_Date.
      RETURN "ERROR".
   END.
   IF LI_Level > 5 THEN DO:
      RUN ErrorMsg ("Invalid Level - Range: 0 to 5.").
      APPLY "ENTRY" TO LI_Level.
      RETURN "ERROR".
   END.
   ASSIGN LC_Fiscal = STRING(YEAR(LD_DATE),"9999")
          LI_Month  = MONTH(LD_Date)
          LI_Month  = (IF LI_Month = MONTH(TODAY) AND
                          YEAR(LD_Date) = YEAR(TODAY) THEN 0 ELSE LI_Month).
   IF LI_Month = 0 THEN
      ASSIGN LD_Date = TODAY.
   ELSE DO:
      IF LI_Month = 12 THEN
         ASSIGN LD_Date = DATE(12,31,YEAR(LD_Date)).
      ELSE DO:
         IF LD_Date <> LD_MinDate THEN
            ASSIGN LD_Date = DATE(MONTH(LD_Date) + 1,1,YEAR(LD_Date)) - 1.
      END.
   END.
   DISPLAY LD_Date.
   FIND FIRST LEDGER WHERE LEDGER.Fiscal_Year = LC_Fiscal NO-LOCK NO-ERROR.
   IF NOT AVAILABLE LEDGER THEN DO:
      RUN ErrorMsg ("No Data on Year: " + LC_Fiscal).
      APPLY "ENTRY" TO LD_Date.
      RETURN "ERROR".
   END.
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


