&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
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
&SCOPED-DEFINE PAGE_WIDTH   132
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

/* END VARIABLES.           *****************************************/

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        GC_CoName                      AT  1    FORMAT "X(40)"
          "Date:"                      TO 119
          LC_RepDate                   TO 130   FORMAT "X(10)"     SKIP(1)
        "LEVEL"                        AT 35
          PI_Level                              FORMAT "9"
          "TRIAL BALANCE IN"
          LC_HLCY                               FORMAT "X(4)"
          "AT"
          LC_HdrDate                            FORMAT "X(20)"
          "Page:"                      TO 119
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))  FORMAT "X(3)"  SKIP
        "Print Zero Balance A/c?"      AT 1
          PL_PrntAll                       
        LC_Fill                      AT 1 FORMAT "X(130)"

          "-------- B A L A N C E in"  AT 63
            LC_HLCY1                      FORMAT "X(4)"
            "--------" 
          "G/Ledger no Description                                   D3L      D  E  B  I  T    C  R  E  D  I  T " 
                                       AT 1
           "C/Y          Balance in C/Y" 
          "----------- --------------------------------------------- --- ------------------- -------------------"
                                       AT 1
           "---- -----------------------" 
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        CHART.GL_No       FORMAT "99-999-99.9"
        LC_Name           FORMAT "X(45)"
        LC_Data           FORMAT "XXX"
        LC_DBBal          FORMAT "X(19)"
        LC_CRBal          FORMAT "X(19)"
        LC_Cur            FORMAT "X(4)"
        LC_BalFC          FORMAT "X(22)"
   WITH FRAME REP-Detail     DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_FILL                  AT  1  FORMAT "X(130)" SKIP
        LC_Error   AT  5 FORMAT "X(55)"
        LC_DBBal   AT 63 FORMAT "X(19)"
        LC_CRBal         FORMAT "X(19)"        
        "Printed by:"            TO 123
        LI_User                  TO 130 FORMAT ">>>>>9"
   WITH FRAME REP-TOTALS DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM 
        LC_FILL                  AT  1  FORMAT "X(130)" SKIP
   WITH FRAME REP-Footer COLUMN 1 WIDTH {&PAGE_WIDTH}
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
&Scoped-Define ENABLED-OBJECTS LD_Date LC_CY LI_Level LL_PrntAll ~
LL_PrntStructure Bn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_UserID LC_Station LD_Today LD_Date ~
LC_CY LI_Level LL_PrntAll LL_PrntStructure 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_Date LC_CY LI_Level LL_PrntAll LL_PrntStructure 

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

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.6 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Trial Balance at" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Level AS INTEGER FORMAT "9":U INITIAL 5 
     LABEL "Level" 
     VIEW-AS FILL-IN 
     SIZE 5.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.4 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CY AS CHARACTER INITIAL "LC" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Local C/y", "LC",
"Control C/y", "CC"
     SIZE 27.8 BY 1.81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.4 BY 1.67
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.4 BY 7.76.

DEFINE VARIABLE LL_PrntAll AS LOGICAL INITIAL no 
     LABEL "Print Zero Balance Accounts":L 
     VIEW-AS TOGGLE-BOX
     SIZE 32.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrntStructure AS LOGICAL INITIAL no 
     LABEL "Print Structure":L 
     VIEW-AS TOGGLE-BOX
     SIZE 19 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_UserID AT ROW 1.43 COL 8 COLON-ALIGNED
     LC_Station AT ROW 1.43 COL 46.4 COLON-ALIGNED
     LD_Today AT ROW 1.43 COL 87.8 COLON-ALIGNED
     LD_Date AT ROW 4.38 COL 20.6 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     LC_CY AT ROW 4.38 COL 63.4 HELP
          "Select Currency of Trial" NO-LABEL
     LI_Level AT ROW 5.57 COL 20.6 COLON-ALIGNED HELP
          "Select Level (0 to 5)" DEBLANK  AUTO-RETURN 
     LL_PrntAll AT ROW 6.81 COL 22.6 HELP
          "Do you want to print Zero Balance Ledgers"
     LL_PrntStructure AT ROW 7.81 COL 22.6 HELP
          "Do you want to print Chart Structure"
     REP-MSG1 AT ROW 9.14 COL 20.6 COLON-ALIGNED
     REP-MSG2 AT ROW 10.43 COL 20.6 COLON-ALIGNED
     Bn_Print AT ROW 12.05 COL 38.6 HELP
          "Print Report"
     Btn_Cancel AT ROW 12.05 COL 53.2
     RECT-1 AT ROW 1.14 COL 1.6
     "Official Trial Balance" VIEW-AS TEXT
          SIZE 28 BY .95 AT ROW 2.91 COL 41
          FGCOLOR 4 FONT 23
     RECT-2 AT ROW 4.05 COL 1.6
     "Currency:" VIEW-AS TEXT
          SIZE 11 BY .71 AT ROW 4.38 COL 52
     SPACE(42.59) SKIP(8.38)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Official Trial Balance":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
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
/* SETTINGS FOR TOGGLE-BOX LL_PrntAll IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_PrntStructure IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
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
ON END-ERROR OF FRAME MAIN-FRAME /* Official Trial Balance */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} Bn_Print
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
   APPLY "ENTRY" TO LD_Date.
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
       LI_Printed  = 0.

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
DO WITH FRAME MAIN-FRAME:
       IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:

          ASSIGN LC_DBBal = STRING(LD_DBTotal,">>>,>>>,>>>,>>9.99<")
                 LC_CRBal = STRING(LD_CRTotal,">>>,>>>,>>>,>>9.99<")
                 LC_Error = "                        *** Running Totals / " + LC_HLCY1 + " ***".
          DISPLAY STREAM R-STREAM 
                  LC_Fill
                  LC_Error
                  LC_DBBal
                  LC_CRBal
                  LI_User
             WITH FRAME REP-TOTALS.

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
  DISPLAY LC_UserID LC_Station LD_Today LD_Date LC_CY LI_Level LL_PrntAll 
          LL_PrntStructure 
      WITH FRAME MAIN-FRAME.
  ENABLE LD_Date LC_CY LI_Level LL_PrntAll LL_PrntStructure Bn_Print Btn_Cancel 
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
/* REPORT LOGIC STARTS HERE ********************************** */
DO WITH FRAME MAIN-FRAME:

ASSIGN PI_Month   = LI_Month
       PC_Fiscal  = LC_Fiscal
       PC_CY      = LC_CY
       PL_PrntAll = LL_PrntAll
       PI_Level   = LI_Level
       LC_HLCY    = (IF PC_CY = "CC" THEN LC_CCY ELSE LC_LCY)
       LC_HLCY1   = LC_HLCY
       REP-MSG1   = ""
       REP-MSG2   = ""
       LD_DBTotal = 0
       LD_CRTotal = 0
       LC_Classes = ""
       REP-MSG1:HIDDEN  = no
       REP-MSG2:HIDDEN  = no.
IF PI_Month = 0 THEN
   ASSIGN LC_HdrDate = "TODAY (" + STRING(TODAY, "99/99/9999") + ")".
ELSE
   ASSIGN LC_HdrDate = "END " + CAPS(ENTRY(PI_Month, {incl\Months.i})) + " " + PC_Fiscal.

/* TEMPLATE CODE ***********************/
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.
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
       FIND LEDGER WHERE LEDGER.Fiscal_Year = PC_Fiscal
                     AND LEDGER.GL_NO       = CHART.GL_NO NO-LOCK NO-ERROR.
       IF NOT AVAILABLE LEDGER THEN NEXT.
       IF PI_Month = 0 OR
          PI_Month = 12 THEN
          ASSIGN LD_DBTotLC = LC_Debit[14]
                 LD_CRTotLC = LC_Credit[14]
                 LD_DBTotFC = FC_Debit[14]
                 LD_CRTotFC = FC_Credit[14]
                 LD_DBTotCC = CC_Debit[14]
                 LD_CRTotCC = CC_Credit[14]
                 LD_BalFC   = LD_CRTotFC - LD_DBTotFC.
       ELSE DO:
          ASSIGN LD_DBTotLC = LC_Debit[13]
                 LD_CRTotLC = LC_Credit[13]
                 LD_DBTotFC = FC_Debit[13]
                 LD_CRTotFC = FC_Credit[13]
                 LD_DBTotCC = CC_Debit[13]
                 LD_CRTotCC = CC_Credit[13].
          DO i = 1 TO PI_Month:
             ASSIGN LD_DBTotLC = LD_DBTotLC + LC_Debit[i]
                    LD_CRTotLC = LD_CRTotLC + LC_Credit[i]
                    LD_DBTotFC = LD_DBTotFC + FC_Debit[i]
                    LD_CRTotFC = LD_CRTotFC + FC_Credit[i]
                    LD_DBTotCC = LD_DBTotCC + CC_Debit[i]
                    LD_CRTotCC = LD_CRTotCC + CC_Credit[i].
          END.
          ASSIGN LD_BalFC = LD_CRTotFC - LD_DBTotFC.
       END.
       IF PC_CY = "LC" THEN
          ASSIGN LD_Balance = LD_CRTotLC - LD_DBTotLC.
       ELSE
          ASSIGN LD_Balance = LD_CRTotCC - LD_DBTotCC.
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
              ASSIGN LD_DBTotLC = LD_DBTotLC + LC_Debit[14]
                     LD_CRTotLC = LD_CRTotLC + LC_Credit[14]
                     LD_DBTotFC = LD_DBTotFC + FC_Debit[14]
                     LD_CRTotFC = LD_CRTotFC + FC_Credit[14]
                     LD_DBTotCC = LD_DBTotCC + CC_Debit[14]
                     LD_CRTotCC = LD_CRTotCC + CC_Credit[14].
           ELSE DO:
              ASSIGN LD_DBTotLC = LD_DBTotLC + LC_Debit[13]
                     LD_CRTotLC = LD_CRTotLC + LC_Credit[13]
                     LD_DBTotFC = LD_DBTotFC + FC_Debit[13]
                     LD_CRTotFC = LD_CRTotFC + FC_Credit[13]
                     LD_DBTotCC = LD_DBTotCC + CC_Debit[13]
                     LD_CRTotCC = LD_CRTotCC + CC_Credit[13].
              DO i = 1 TO PI_Month:
                 ASSIGN LD_DBTotLC = LD_DBTotLC + LC_Debit[i]
                        LD_CRTotLC = LD_CRTotLC + LC_Credit[i]
                        LD_DBTotFC = LD_DBTotFC + FC_Debit[i]
                        LD_CRTotFC = LD_CRTotFC + FC_Credit[i]
                        LD_DBTotCC = LD_DBTotCC + CC_Debit[i]
                        LD_CRTotCC = LD_CRTotCC + CC_Credit[i].
              END.
           END.
       END.
       ASSIGN LD_BalFC = LD_CRTotFC - LD_DBTotFC.
       IF PC_CY = "LC" THEN
          ASSIGN LD_Balance = LD_CRTotLC - LD_DBTotLC.
       ELSE
          ASSIGN LD_Balance = LD_CRTotCC - LD_DBTotCC.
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
       (PL_PrntAll AND PI_Level < 2) THEN DO:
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
          ASSIGN LC_DBBal = STRING (- LD_Balance,">>>,>>>,>>>,>>9.99<").
       ELSE IF LD_Balance > 0 THEN
          ASSIGN LC_CRBal = STRING (  LD_Balance,">>>,>>>,>>>,>>9.99<").
       IF CHART.Cur_Code = "01" OR
          LD_BalFC = 0 THEN
          ASSIGN LC_Cur   = ""
                 LC_BalFC = "".
       ELSE
          ASSIGN LC_Cur   = CURRENCY.Cur_Short
                 LC_BalFC = STRING(LD_BalFC,">>>,>>>,>>>,>>9.99< DR").

       /* PRINTING 1 LINE */
       DISPLAY STREAM R-Stream
               CHART.GL_NO
               LC_Name
               LC_Data
               LC_DBBal
               LC_CRBal
               LC_Cur
               LC_BalFC
          WITH FRAME REP-Detail.
       DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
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
   MESSAGE "Trial Balance is NOT BALANCED!"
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
   ASSIGN LD_MinDate = DATE(1,1, INTEGER(LEDGER.Fiscal_Year)).
   IF LD_Date = ? THEN DO:
      RUN ErrorMsg ("Trial Balance Date is Missing!").
      APPLY "ENTRY" TO LD_Date.
      RETURN "ERROR".
   END.
   IF LD_Date > TODAY OR
      LD_Date < LD_MinDate THEN DO:
      RUN ErrorMsg ("Invalid Date - Range: " + STRING(LD_MinDate,"99/99/9999") +
                      " - Today.").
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
      ELSE
         ASSIGN LD_Date = DATE(MONTH(LD_Date) + 1,1,YEAR(LD_Date)) - 1.
   END.
   DISPLAY LD_Date.
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


