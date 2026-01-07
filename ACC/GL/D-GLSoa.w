&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

        File: acc\gl\D-GLSoa.w
 Description: G/L Statement of A/c
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

&SCOPED-DEFINE REP_NAME     "GLSOA"
&SCOPED-DEFINE REP_DESC     "G/L Statement of Account"
&SCOPED-DEFINE REP_TABLE    CHART
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   200
&SCOPED-DEFINE PAGE_LENGTH  88
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\gl\"
&SCOPED-DEFINE PROG_NAME    "D-GLSOA.P"
&SCOPED-DEFINE REP_TEMP     "GLSOA.PRN"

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
DEF VAR LI_Printed      AS INT  NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename AS CHAR NO-UNDO.

/* END VARIABLES.           *****************************************/

DEF BUFFER B-GLDOCDET FOR GLDOCDET.
DEF BUFFER B-GLDOCHDR FOR GLDOCHDR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_PrintOption LL_RunBal LL_CVLC LL_Unposted ~
LL_IncludeBalance LD_From LD_To Bn_Print Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_PrintOption LL_RunBal LL_CVLC ~
LL_Unposted LL_IncludeBalance LC_FromGL LC_FromGLD LC_ToGL LC_ToGLD LD_From ~
LD_To LC_UserID LC_Station LD_Today 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LL_RunBal LL_CVLC LL_Unposted LL_IncludeBalance ~
LC_FromGL LC_ToGL LD_From LD_To 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "&Print":L 
     SIZE 14 BY 1.24 TOOLTIP "Press here to Print".

DEFINE BUTTON Btn_Cancel DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_FromGL AS CHARACTER FORMAT "99-999-99.9":U INITIAL "00000000" 
     LABEL "From G/L no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_FromGLD AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 70.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 7 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ToGL AS CHARACTER FORMAT "99-999-99.9":U INITIAL "99999999" 
     LABEL "To G/L no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ToGLD AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 70.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 22 BY .62 TOOLTIP "You are"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_From AS DATE FORMAT "99/99/9999":U 
     LABEL "From Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_To AS DATE FORMAT "99/99/9999":U 
     LABEL "To Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PrintOption AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All G/L Detail Accounts", "1",
"Only 1 G/L Account", "2",
"Range of G/L Accounts", "3"
     SIZE 35.4 BY 3 TOOLTIP "Select Option"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.8 BY 1.48
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.8 BY 11.67.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.2 BY 4.14.

DEFINE VARIABLE LL_CVLC AS LOGICAL INITIAL no 
     LABEL "With Local C/Y Countervalue" 
     VIEW-AS TOGGLE-BOX
     SIZE 31.8 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_IncludeBalance AS LOGICAL INITIAL no 
     LABEL "Add BBF to Totals" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.8 BY .81 TOOLTIP "Add Balance Brought Forward to Totals?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_RunBal AS LOGICAL INITIAL no 
     LABEL "With Running Balance" 
     VIEW-AS TOGGLE-BOX
     SIZE 26.4 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Unposted AS LOGICAL INITIAL no 
     LABEL "Include Unposted Documents" 
     VIEW-AS TOGGLE-BOX
     SIZE 32.4 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_PrintOption AT ROW 3.05 COL 3.8 NO-LABEL
     LL_RunBal AT ROW 3.05 COL 71.2
     LL_CVLC AT ROW 3.91 COL 71.2
     LL_Unposted AT ROW 4.76 COL 71.2
     LL_IncludeBalance AT ROW 5.62 COL 71.2
     LC_FromGL AT ROW 8.95 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_FromGLD AT ROW 8.95 COL 36.2 COLON-ALIGNED NO-LABEL
     LC_ToGL AT ROW 10.19 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_ToGLD AT ROW 10.19 COL 36.2 COLON-ALIGNED NO-LABEL
     LD_From AT ROW 11.43 COL 20.4 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     LD_To AT ROW 11.43 COL 49.6 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     Bn_Print AT ROW 11.43 COL 94.4 HELP
          "Print Report"
     Btn_Cancel AT ROW 12.71 COL 94.4
     LC_UserID AT ROW 1.38 COL 8 COLON-ALIGNED
     LC_Station AT ROW 1.38 COL 66.2 COLON-ALIGNED
     LD_Today AT ROW 1.38 COL 92.4 COLON-ALIGNED
     REP-MSG1 AT ROW 12.62 COL 20.4 COLON-ALIGNED
     REP-MSG2 AT ROW 13.33 COL 20.4 COLON-ALIGNED
     RECT-1 AT ROW 1.14 COL 1.6
     RECT-5 AT ROW 2.52 COL 68.2
     RECT-2 AT ROW 2.52 COL 1.6
     " Print" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 2.24 COL 3.2
          FONT 4
     " Options" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 2.24 COL 69.6
          FONT 4
     SPACE(31.99) SKIP(11.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "General Ledger Statement of Account(s)":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN LC_FromGL IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_FromGLD IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_ToGL IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_ToGLD IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_From IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_To IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_CVLC IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_IncludeBalance IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_RunBal IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Unposted IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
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
ON END-ERROR OF FRAME MAIN-FRAME /* General Ledger Statement of Account(s) */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   IF LC_PrintOption = "2" THEN DO:
      ASSIGN LC_ToGL  = LC_FromGL
             LC_ToGLD = LC_FromGLD.
      DISPLAY LC_ToGL LC_ToGLD
         WITH FRAME MAIN-FRAME.
   END.

   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   DISABLE {&LIST-2} Bn_Print
      WITH FRAME MAIN-FRAME.
   RUN ReportLogic.
   IF LI_Printed > 0 THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (LC_RepName).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   END.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} Bn_Print
     WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO LC_PrintOption.
   APPLY "ENTRY" TO LD_From.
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


&Scoped-define SELF-NAME LC_FromGL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FromGL MAIN-FRAME
ON HELP OF LC_FromGL IN FRAME MAIN-FRAME /* From G/L no */
DO:
   DEF VAR LC_RETURN AS CHAR   NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\Chart-d.w (no, INPUT-OUTPUT LC_Return).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LC_FromGL:SCREEN-VALUE = STRING(ENTRY(1, LC_Return), "99-999-99.9")
             LC_FromGLD:SCREEN-VALUE = ENTRY(2, LC_Return).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_FromGL MAIN-FRAME
ON LEAVE OF LC_FromGL IN FRAME MAIN-FRAME /* From G/L no */
DO:
   ASSIGN LC_FromGL = REPLACE(LC_FromGL:SCREEN-VALUE, "-", "")
          LC_FromGL = REPLACE(LC_FromGL, ".", "").
   IF LC_FromGL = "00000000" THEN DO:
      IF LC_PrintOption = "2" THEN DO:
         MESSAGE "You Must Enter a G/L No"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_FromGLD:SCREEN-VALUE = "".
   END.
   ELSE DO:
      RUN lib\GetChart.p (LC_FromGL, yes, OUTPUT LC_FromGLD).
      DISPLAY LC_FromGLD
         WITH FRAME MAIN-FRAME.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      IF LC_PrintOption = "2" THEN DO:
         ASSIGN LC_ToGL  = LC_FromGL
                LC_ToGLD = LC_FromGLD.
         DISPLAY LC_ToGL LC_ToGLD
            WITH FRAME MAIN-FRAME.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PrintOption
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PrintOption MAIN-FRAME
ON VALUE-CHANGED OF LC_PrintOption IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_PrintOption.
   CASE LC_PrintOption:
        WHEN "1" THEN DO:
            ASSIGN   LC_FromGL:SENSITIVE = no
                     LC_ToGL:SENSITIVE = no
                     LC_FromGL = "00000000"
                     LC_ToGL   = "99999999"
                     LC_FromGLD:SCREEN-VALUE = ""
                     LC_ToGLD:SCREEN-VALUE  = "".
            DISPLAY  LC_FromGL LC_ToGL
               WITH  FRAME MAIN-FRAME.
         END.
        WHEN "2" THEN DO:
            ASSIGN   LC_FromGL:SENSITIVE = yes
                     LC_ToGL:SENSITIVE = no
                     LC_ToGLD:SCREEN-VALUE    = "".
            DISPLAY  LC_FromGL LC_ToGL 
               WITH  FRAME MAIN-FRAME.
         END.
        WHEN "3" THEN DO:
            ASSIGN   LC_FromGL:SENSITIVE = yes
                     LC_ToGL:SENSITIVE = yes.
         END.
   END CASE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ToGL
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ToGL MAIN-FRAME
ON HELP OF LC_ToGL IN FRAME MAIN-FRAME /* To G/L no */
DO:
   DEF VAR LC_RETURN AS CHAR   NO-UNDO.
   ASSIGN LC_RETURN = ?.
   RUN help\Chart-d.w (no, INPUT-OUTPUT LC_Return).
   IF LC_RETURN <> ? THEN DO:
      ASSIGN LC_ToGL:SCREEN-VALUE = STRING(ENTRY(1, LC_Return), "99-999-99.9")
             LC_ToGLD:SCREEN-VALUE = ENTRY(2, LC_Return).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ToGL MAIN-FRAME
ON LEAVE OF LC_ToGL IN FRAME MAIN-FRAME /* To G/L no */
DO:
   ASSIGN LC_ToGL = REPLACE(LC_ToGL:SCREEN-VALUE, "-", "")
          LC_ToGL = REPLACE(LC_ToGL, ".", "").
   IF LC_ToGL = "99999999" THEN DO:
      IF LC_PrintOption = "2" THEN DO:
         MESSAGE "You Must Enter a G/L No"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_ToGLD:SCREEN-VALUE = "".
   END.
   ELSE DO:
      RUN lib\GetChart.p (LC_ToGL, yes, OUTPUT LC_ToGLD).
      DISPLAY LC_ToGLD
         WITH FRAME MAIN-FRAME.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 130)
       LI_Printed  = 0.

/* Report Housekeeping Code **********************************************/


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
   ASSIGN LD_From    = DATE(MONTH(TODAY),01,YEAR(TODAY))
          LD_To      = (IF MONTH(TODAY) = 12 
                           THEN DATE(12,31,YEAR(TODAY))
                           ELSE (DATE(MONTH(TODAY) + 1,01,YEAR(TODAY)) - 1))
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
  DISPLAY LC_PrintOption LL_RunBal LL_CVLC LL_Unposted LL_IncludeBalance 
          LC_FromGL LC_FromGLD LC_ToGL LC_ToGLD LD_From LD_To LC_UserID 
          LC_Station LD_Today 
      WITH FRAME MAIN-FRAME.
  ENABLE LC_PrintOption LL_RunBal LL_CVLC LL_Unposted LL_IncludeBalance LD_From 
         LD_To Bn_Print Btn_Cancel 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/* -----------------------------------------------------------
   Purpose:     
   ----------------------------------------------------------- */
DEF VAR i           AS INT  NO-UNDO.
DEF VAR LC_STATUS   AS CHAR NO-UNDO.

DEF VAR LC_ADR1     AS CHAR NO-UNDO.
DEF VAR LC_ADR2     AS CHAR NO-UNDO.
DEF VAR LC_ADR3     AS CHAR NO-UNDO.
DEF VAR LC_POB      AS CHAR NO-UNDO.

DEF VAR LC_DEBIT    AS CHAR NO-UNDO.
DEF VAR LC_CREDIT   AS CHAR NO-UNDO.
DEF VAR LC_DBAL     AS CHAR NO-UNDO.                       
DEF VAR LC_CBAL     AS CHAR NO-UNDO.    
DEF VAR LD_DBAL     AS DEC  NO-UNDO.                       
DEF VAR LD_CBAL     AS DEC  NO-UNDO.      

DEF VAR LC_DEBITLC  AS CHAR NO-UNDO.
DEF VAR LC_CREDITLC AS CHAR NO-UNDO.
DEF VAR LC_DBALLC   AS CHAR NO-UNDO.                       
DEF VAR LC_CBALLC   AS CHAR NO-UNDO.    
DEF VAR LD_DBALLC   AS DEC  NO-UNDO.                       
DEF VAR LD_CBALLC   AS DEC  NO-UNDO.      

DEF VAR LC_MONTH    AS CHAR NO-UNDO.
DEF VAR J           AS INT  NO-UNDO.
DEF VAR LI_Page     AS INT  NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.

DEF VAR LD_DEBIT    AS DEC NO-UNDO.
DEF VAR LD_CREDIT   AS DEC NO-UNDO.
DEF VAR LD_DEBITLC  AS DEC NO-UNDO.
DEF VAR LD_CREDITLC AS DEC NO-UNDO.

DEF VAR LC_FullName  AS CHAR        NO-UNDO.
DEF VAR LC_Note      AS CHAR        NO-UNDO.
DEF VAR LC_Libelle   AS CHAR        NO-UNDO.
DEF VAR LC_RunBal    AS CHAR        NO-UNDO.
DEF VAR LC_RunBalD   AS CHAR        NO-UNDO.
DEF VAR LC_BalCv     AS CHAR        NO-UNDO.
DEF VAR LC_BalCvD    AS CHAR        NO-UNDO.
DEF VAR LD_FromBOM   AS DATE        NO-UNDO.
DEF VAR LD_OPRate    AS DEC         NO-UNDO.

/* TEMPLATE CODE ***********************/
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started = yes
       LL_Stopped = no
       LC_Note    = (IF LL_Unposted THEN "(INCL.UNPOSTED)" ELSE "")
       LD_FromBOM = DATE(Month(LD_From), 1, Year(LD_From)).

/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/
   FORM HEADER
      GC_CoName                      AT  1    FORMAT "X(40)"
        "GENERAL LEDGER STATEMENT"  AT 35
          LC_Note FORMAT "X(16)"
          "Page:"                      TO 102
          LI_Page                      TO 106 FORMAT ">>9" SKIP (1)
        LC_FullName                    AT 1 FORMAT "X(60)"
          "------- PERIOD -------"     AT 85
        LC_Adr1                        AT 1 FORMAT "X(40)"
          "From:    "                  AT 85
          LD_From                      FORMAT "99/99/9999" SKIP
        LC_Adr2                        AT 1 FORMAT "X(40)"
          "To:    "                    AT 87
          LD_To                        FORMAT "99/99/9999" SKIP
        LC_Adr3                        AT 1 FORMAT "X(40)"
        LC_POB                         AT 1 FORMAT "X(40)"
          "------ CURRENCY ------"     AT 85
          CURRENCY.Cur_Desc            AT 85        SKIP(1)
        " D a t e   Reference    U D  e  s  c  r  i  p  t  i  o  n      Dt    D E B I T  / C/Y   C R E D I T / C/Y" AT 1
        LC_RunBal     FORMAT "X(22)"
        LC_BalCv      FORMAT "X(40)"
        "---------- ------------ - ------------------------------------ -- ------------------- -------------------" AT 1
        LC_RunBalD    FORMAT "X(22)"
        LC_BalCvD     FORMAT "X(40)"
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* REPORT LOGIC STARTS HERE ********************************** */
DO WITH FRAME MAIN-FRAME:
   IF LL_RunBal THEN
      ASSIGN LC_RunBal  = "  RUNNING BALANCE/ C/Y"
             LC_RunBalD = "----------------------".
   ELSE
      ASSIGN LC_RunBal  = ""
             LC_RunBalD = "".
   IF LL_CVLC  THEN
      ASSIGN LC_BalCv   = "    D E B I T  / LBP   C R E D I T / LBP"
             LC_BalCvD  = "--------------------- ------------------".
   ELSE
      ASSIGN LC_BalCv   = ""
             LC_BalCvD  = "".

   FOR EACH CHART    WHERE CHART.GL_Trial = yes
                       AND CHART.GL_NO >= LC_FromGL
                       AND CHART.GL_NO <= LC_ToGL  NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = CHART.Cur_Code NO-LOCK,
       EACH GLDOCDET WHERE GLDOCDET.GL_No = CHART.GL_No 
                       AND GLDOCDET.Doc_Date >= LD_From
                       AND GLDOCDET.Doc_Date <= LD_To  NO-LOCK,
       EACH GLDOCHDR OF GLDOCDET NO-LOCK, 
       EACH LEDGER   WHERE LEDGER.Fiscal_Year = STRING(YEAR(LD_From),"9999")
                       AND LEDGER.GL_No       = CHART.GL_No NO-LOCK 
       BREAK BY CHART.GL_No
             BY GLDOCHDR.Doc_Date 
             BY GLDOCHDR.Fiscal_Year 
             BY GLDOCHDR.Station_No 
             BY GLDOCHDR.Doc_No:
       
       IF FIRST-OF(CHART.GL_No) THEN DO: 
          ASSIGN LC_FullName = "G/L No: " + STRING(CHART.GL_NO, "99-999-99.9")
                 LC_ADR1     = "  Name: " + CHART.GL_Desc
                 LC_ADR3     = "        [" + STRING(CHART.GL_Detail,"X/") + "] Detail"
                 LC_POB      = "        [" + STRING(CHART.GL_3rdParty,"X/") + "] 3rd-Party A/c".
          PAGE STREAM R-STREAM.
          
          /* Initialisation des totaux */          
          ASSIGN LD_DEBIT  = 0
                 LD_CREDIT = 0
                 LD_DBAL   = LEDGER.FC_Debit[13]
                 LD_CBAL   = LEDGER.FC_Credit[13]
                 LD_DEBITLC  = 0
                 LD_CREDITLC = 0
                 LD_DBALLC   = LEDGER.LC_Debit[13]
                 LD_CBALLC   = LEDGER.LC_Credit[13]
                 LI_Page   = 1.
          IF MONTH(LD_From) = 1 THEN DO:
             ASSIGN LC_MONTH = "END 12" + "/" + STRING((YEAR(LD_From) - 1),"9999").          
          END.
          ELSE DO:
             ASSIGN LC_MONTH = "END " +  STRING((MONTH(LD_From) - 1),"99") + "/" + STRING(YEAR(LD_From),"9999")
                    J = 1.
             DO WHILE J <= (MONTH(LD_From) - 1):
                ASSIGN LD_DBAL   = LD_DBAL   + LEDGER.FC_Debit[J]
                       LD_CBAL   = LD_CBAL   + LEDGER.FC_Credit[J]
                       LD_DBALLC = LD_DBALLC + LEDGER.LC_Debit[J]
                       LD_CBALLC = LD_CBALLC + LEDGER.LC_Credit[J].
                J = J + 1.       
             END.
          END. 
          /* Compute Balance until LD_From - 1 */
          IF DAY(LD_From) > 1 THEN DO:
             LC_MONTH = STRING((LD_From - 1),"99/99/9999").
             /* MESSAGE "From:" LD_FromBOM "Totals:" LD_DBal LD_CBal SKIP
                     "  To:" LD_From    "Bal:" (LD_DBAL  - LD_CBAL). */
             FOR EACH B-GLDOCDET WHERE B-GLDOCDET.GL_No     = CHART.GL_No 
                                   AND B-GLDOCDET.Doc_Date >= LD_FromBOM
                                   AND B-GLDOCDET.Doc_Date <  LD_From NO-LOCK,
                 EACH B-GLDOCHDR  OF B-GLDOCDET NO-LOCK:
                 IF NOT B-GLDOCHDR.Balanced OR
                    NOT B-GLDOCHDR.Posted THEN NEXT.
                 IF B-GLDOCDET.FC_Amount < 0 THEN 
                    ASSIGN LD_DBAL   = LD_DBAL   - B-GLDOCDET.FC_Amount.
                 ELSE 
                    ASSIGN LD_CBAL = LD_CBAL + B-GLDOCDET.FC_Amount.      
                 IF B-GLDOCDET.LC_Amount < 0 THEN 
                    ASSIGN LD_DBALLC = LD_DBALLC - B-GLDOCDET.LC_Amount.
                 ELSE
                    ASSIGN LD_CBALLC = LD_CBALLC + B-GLDOCDET.LC_Amount.
             END.
             /* MESSAGE "From:" LD_FromBOM "Totals:" LD_DBal LD_CBal SKIP
                     "  To:" LD_From    "Bal:" (LD_DBAL  - LD_CBAL). */
          END.
          
          IF LD_DBAL > LD_CBAL THEN              
               ASSIGN LC_DBAL  = STRING((LD_DBAL  - LD_CBAL ),">>>,>>>,>>>,>>9.99<")
                      LC_CBAL  = "".
          ELSE ASSIGN LC_DBAL = ""
                      LC_CBAL = STRING((LD_CBAL  - LD_DBAL ),">>>,>>>,>>>,>>9.99<").                  

          IF LD_DBALLC > LD_CBALLC THEN              
               ASSIGN LC_DBALLC = STRING((LD_DBALLC  - LD_CBALLC ),">>>,>>>,>>>,>>9.99<")
                      LC_CBALLC = "".   
          ELSE ASSIGN LC_DBALLC = ""
                      LC_CBALLC = STRING((LD_CBALLC  - LD_DBALLC ),">>>,>>>,>>>,>>9.99<").                  

          DISPLAY STREAM R-STREAM
                  "   BALANCE AT  " + LC_MONTH AT 23 FORMAT "X(43)"
                  LC_DBAL                            FORMAT "X(19)"
                  LC_CBAL                            FORMAT "X(19)"
                  SPACE(25)
                  LC_DBALLC        FORMAT "X(19)" WHEN CHART.Cur_Code <> "01"
                                                   AND LL_CVLC
                  LC_CBALLC        FORMAT "X(19)" WHEN CHART.Cur_Code <> "01" 
                                                   AND LL_CVLC SKIP(1)
             WITH FRAME REP-BALBOP WIDTH {&PAGE_WIDTH} 
                     NO-LABELS NO-BOX STREAM-IO.
       END.  /* IF FITST-OF(CHART.GL_No)... */
       
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.

       PRINT-ONE:
       DO:
           IF NOT GLDOCHDR.Balanced AND
              NOT GLDOCHDR.Posted THEN LEAVE PRINT-ONE.
       
           IF NOT GLDOCHDR.Posted THEN DO:
              IF NOT LL_Unposted THEN LEAVE PRINT-ONE.
           END.
           ASSIGN LI_Printed = LI_Printed + 1
                  LC_Libelle = GLDOCDET.Doc_Libelle.
           ASSIGN REP-MSG1 = "G/L: " + STRING(CHART.GL_No, "99-999-99.9") + " - " +
                                       CHART.GL_Desc
                  REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
           DISPLAY REP-MSG1
                   REP-MSG2
              WITH FRAME MAIN-FRAME.
       
           IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 4) THEN DO:
              ASSIGN LI_Page = LI_Page + 1.
              PAGE STREAM R-STREAM.
           END.

           IF GLDOCDET.FC_Amount < 0 THEN 
              ASSIGN LC_DEBIT  = STRING(ABSOLUTE(GLDOCDET.FC_Amount),">>>,>>>,>>>,>>9.99<")
                     LC_CREDIT = FILL(" ",19)
                     LD_DEBIT  = LD_DEBIT - GLDOCDET.FC_Amount.         
           ELSE 
              ASSIGN LC_DEBIT  = FILL(" ",19)
                     LC_CREDIT = STRING(ABSOLUTE(GLDOCDET.FC_Amount),">>>,>>>,>>>,>>9.99<")
                     LD_CREDIT = LD_CREDIT + GLDOCDET.FC_Amount.      
       
           IF GLDOCDET.LC_Amount < 0 THEN 
              ASSIGN LC_DEBITLC  = STRING(ABSOLUTE(GLDOCDET.LC_Amount),">>>,>>>,>>>,>>9.99<")
                     LC_CREDITLC = FILL(" ",19)
                     LD_DEBITLC  = LD_DEBITLC - GLDOCDET.LC_Amount.
           ELSE 
              ASSIGN LC_DEBITLC  = FILL(" ",19)
                     LC_CREDITLC = STRING(ABSOLUTE(GLDOCDET.LC_Amount),">>>,>>>,>>>,>>9.99<")
                     LD_CREDITLC = LD_CREDITLC + GLDOCDET.LC_Amount.      
           LD_OPRate = ROUND(GLDOCDET.LC_Amount / GLDOCDET.FC_Amount, 6).
           DISPLAY STREAM R-STREAM
               GLDOCDET.Doc_Date        FORMAT "99/99/9999"
               STRING(GLDOCDET.Station_No,">>99") + "/" + STRING(GLDOCDET.Doc_No,"9999999")
                                             FORMAT "X(12)"
               GLDOCHDR.Posted          FORMAT "/*"
               LC_Libelle               FORMAT "X(36)"
               GLDOCHDR.Doc_Source      COLUMN-LABEL "DT" FORMAT "XX"
               LC_DEBIT                 FORMAT "X(19)"  
               LC_CREDIT                FORMAT "X(19)"  
               ((LD_CBAL - LD_DBAL) + (LD_CREDIT - LD_DEBIT))   
                                        COLUMN-LABEL "Running Balance" FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                   WHEN LL_RunBal
               LC_DEBITLC               FORMAT "X(19)" WHEN CHART.Cur_Code <> "01"
                                                        AND LL_CVLC
               LC_CREDITLC              FORMAT "X(19)" WHEN CHART.Cur_Code <> "01"
                                                        AND LL_CVLC
               LD_OPRate                COLUMN-LABEL  "Oper. Rate"
                                        FORMAT "->>>,>>>,>>9.999999" WHEN GL_Develop
              WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH} 
                      NO-LABELS NO-BOX STREAM-IO.

       END. /* PRINT-ONE BLOCK */
       IF LAST-OF(CHART.GL_No) THEN DO:                              
          IF LL_IncludeBalance THEN DO:
             IF (LD_CBAL - LD_DBAL) < 0 THEN 
                LD_DEBIT  = LD_DEBIT  - (LD_CBAL - LD_DBAL).
             ELSE
                LD_CREDIT = LD_CREDIT + (LD_CBAL - LD_DBAL).
             IF (LD_CBALLC - LD_DBALLC) < 0 THEN 
                LD_DEBITLC  = LD_DEBITLC  - (LD_CBALLC - LD_DBALLC).
             ELSE
                LD_CREDITLC = LD_CREDITLC + (LD_CBALLC - LD_DBALLC).
          END.
          DISPLAY STREAM R-STREAM
                  "" SKIP
                  "TOTALS "             AT 23           FORMAT "X(43)"
                  STRING(LD_DEBIT, ">>>,>>>,>>>,>>9.99<")   FORMAT "X(19)" 
                  STRING(LD_CREDIT,">>>,>>>,>>>,>>9.99<")   FORMAT "X(19)"
                  SPACE(25)
                  STRING(LD_DEBITLC, ">>>,>>>,>>>,>>9.99<")   FORMAT "X(19)" WHEN CHART.Cur_Code <> "01"
                                                                              AND LL_CVLC
                  STRING(LD_CREDITLC,">>>,>>>,>>>,>>9.99<")   FORMAT "X(19)" WHEN CHART.Cur_Code <> "01" 
                                                                              AND LL_CVLC   SKIP(1)
             WITH FRAME REP-TOTALS WIDTH {&PAGE_WIDTH} 
                     NO-LABELS NO-BOX STREAM-IO.

          IF NOT LL_IncludeBalance THEN DO:
             ASSIGN LD_DEBIT    = LD_DEBIT    + LD_DBAL
                    LD_CREDIT   = LD_CREDIT   + LD_CBAL
                    LD_DEBITLC  = LD_DEBITLC  + LD_DBALLC
                    LD_CREDITLC = LD_CREDITLC + LD_CBALLC.
          END.
          IF LD_DEBIT > LD_CREDIT THEN 
             ASSIGN LC_DBAL = STRING((LD_DEBIT - LD_CREDIT),">>>,>>>,>>>,>>9.99<")
                    LC_CBAL = FILL(" ",19).
          ELSE 
              ASSIGN LC_DBAL = FILL(" ",19)
                     LC_CBAL = STRING((LD_CREDIT - LD_DEBIT),">>>,>>>,>>>,>>9.99<"). 

          IF LD_DEBITLC > LD_CREDITLC THEN 
             ASSIGN LC_DBALLC = STRING((LD_DEBITLC - LD_CREDITLC),">>>,>>>,>>>,>>9.99<")
                    LC_CBALLC = FILL(" ",19).
          ELSE 
              ASSIGN LC_DBALLC = FILL(" ",19)
                     LC_CBALLC = STRING((LD_CREDITLC - LD_DEBITLC),">>>,>>>,>>>,>>9.99<"). 

          DISPLAY STREAM R-STREAM
                  "BALANCE AT " + STRING(LD_To,"99/99/9999") AT 23    FORMAT "X(43)" 
                  LC_DBAL               FORMAT "X(19)" 
                  LC_CBAL               FORMAT "X(19)"
                  SPACE(25)
                  LC_DBALLC               FORMAT "X(19)" WHEN CHART.Cur_Code <> "01"
                                                          AND LL_CVLC
                  LC_CBALLC               FORMAT "X(19)" WHEN CHART.Cur_Code <> "01" 
                                                          AND LL_CVLC SKIP 
            WITH FRAME BAL-END WIDTH {&PAGE_WIDTH} 
                    NO-LABELS NO-BOX STREAM-IO.
            PAGE STREAM R-STREAM. 
       END. /* IF LAST-OF(CHART.GL_No)... */ 
   END. /* FOR EACH... */
END.
/*** END OF REPORT MAIN-LOGIC ********************************************/

IF LL_Stopped THEN DO:
   DISPLAY STREAM R-STREAM 
           "*** REPORT CANCELLED BY USER ***"
      WITH FRAME REP-STOPPED WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
END.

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

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LD_From = ? THEN DO:
      RUN ErrorMsg ("Missing Starting Date!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END.
   IF LD_From > TODAY THEN DO:
      RUN ErrorMsg ("Invalid Starting Date!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END.
   IF LD_To = ? THEN DO:
      RUN ErrorMsg ("Missing Ending Date!").
      APPLY "ENTRY" TO LD_To.
      RETURN "ERROR".
   END.
   IF LD_To < LD_From THEN DO:
      RUN ErrorMsg ("Invalid Ending Date!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END.
   IF LC_FromGL > LC_ToGL THEN DO:
      RUN ErrorMsg ("Invalid Ending G/L no!").
      APPLY "ENTRY" TO LC_FromGL.
      RETURN "ERROR".
   END.
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

