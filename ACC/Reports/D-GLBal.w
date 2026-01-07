&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

        File: acc\reports\D-GLBal.w
 Description: G/L  A/c Balances 
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

&SCOPED-DEFINE REP_NAME     "GL-BAL"
&SCOPED-DEFINE REP_DESC     "G/L Accounts Balances"
&SCOPED-DEFINE REP_TABLE    CHART
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   240
&SCOPED-DEFINE PAGE_LENGTH  66
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "D-GLBAL.P"
&SCOPED-DEFINE REP_TEMP     "GLBAL.PRN"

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
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LI_Printed      AS INT  NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename AS CHAR NO-UNDO.
DEF VAR LD_To       AS DATE NO-UNDO.

/* END VARIABLES.           *****************************************/

DEF BUFFER B-GLDOCDET FOR GLDOCDET.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_PrintOption LC_Scope LD_From Bn_Print ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_UserID LC_Station LD_Today ~
LC_PrintOption LC_Scope LC_FromGL LC_FromGLD LC_ToGL LC_ToGLD LD_From 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_PrintOption LC_Scope LC_FromGL LC_ToGL LD_From 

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

DEFINE VARIABLE LC_FromGL AS CHARACTER FORMAT "99-999-99.9":U INITIAL "00000000" 
     LABEL "From G/L no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_FromGLD AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ToGL AS CHARACTER FORMAT "99-999-99.9":U INITIAL "99999999" 
     LABEL "To G/L no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ToGLD AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN 
     SIZE 26.6 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_From AS DATE FORMAT "99/99/9999":U 
     LABEL "Balances as at" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 1 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 71.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 71.4 BY 1.05
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PrintOption AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All G/L Detail Accounts", "1",
"Only 1 G/L Account", "2",
"Range of G/L Accounts", "3"
     SIZE 36 BY 2.67 TOOLTIP "Select Option"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Scope AS CHARACTER INITIAL "A" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Accounts", "A",
"3rd-Party A/c Only", "3"
     SIZE 28.6 BY 2.1 TOOLTIP "Scope of Query"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 108 BY 1.67
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 108 BY 9.91.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_UserID AT ROW 1.43 COL 8 COLON-ALIGNED
     LC_Station AT ROW 1.43 COL 46.4 COLON-ALIGNED
     LD_Today AT ROW 1.43 COL 92.4 COLON-ALIGNED
     LC_PrintOption AT ROW 3.05 COL 22.4 NO-LABEL
     LC_Scope AT ROW 3.62 COL 75 NO-LABEL
     LC_FromGL AT ROW 6.1 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_FromGLD AT ROW 6.1 COL 36 COLON-ALIGNED NO-LABEL
     LC_ToGL AT ROW 7.29 COL 20.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_ToGLD AT ROW 7.29 COL 36 COLON-ALIGNED NO-LABEL
     LD_From AT ROW 8.57 COL 20.4 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     Bn_Print AT ROW 9.91 COL 94.4 HELP
          "Print Report"
     REP-MSG1 AT ROW 10.1 COL 20.4 COLON-ALIGNED
     REP-MSG2 AT ROW 11.29 COL 20.4 COLON-ALIGNED
     Btn_Cancel AT ROW 11.29 COL 94.4
     RECT-1 AT ROW 1.14 COL 1.6
     RECT-2 AT ROW 2.91 COL 1.6
     "Print:" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 3.05 COL 16
     SPACE(88.79) SKIP(9.27)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "General Ledger Balances Report":L.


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

/* SETTINGS FOR FILL-IN LC_FromGL IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LC_FromGLD IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_PrintOption IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR RADIO-SET LC_Scope IN FRAME MAIN-FRAME
   2                                                                    */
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
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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
ON END-ERROR OF FRAME MAIN-FRAME /* General Ledger Balances Report */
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
   RUN help\Chart.w (no, INPUT-OUTPUT LC_Return).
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
   RUN help\Chart.w (no, INPUT-OUTPUT LC_Return).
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


&Scoped-define SELF-NAME LD_From
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_From MAIN-FRAME
ON LEAVE OF LD_From IN FRAME MAIN-FRAME /* Balances as at */
DO:
   ASSIGN {&SELF-NAME}.
   IF (YEAR(LD_From)  = YEAR(Today) AND
       MONTH(LD_From) = MONTH(TODAY)) THEN
       ASSIGN LD_From = TODAY.
   ELSE DO:
       RUN lib\LastDay.p (LD_From, OUTPUT LI_Work).
       ASSIGN LD_From = DATE(MONTH(LD_From), LI_Work, YEAR(LD_From)).
   END.
   DISPLAY LD_FROM WITH FRAME MAIN-FRAME.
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
   ASSIGN LD_From    = TODAY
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
  DISPLAY LC_UserID LC_Station LD_Today LC_PrintOption LC_Scope LC_FromGL 
          LC_FromGLD LC_ToGL LC_ToGLD LD_From 
      WITH FRAME MAIN-FRAME.
  ENABLE LC_PrintOption LC_Scope LD_From Bn_Print Btn_Cancel 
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
DEF VAR i           AS INT  NO-UNDO.                /* DO NOT CHANGE THIS LINE */
DEF VAR LC_STATUS   AS CHAR NO-UNDO.                /* DO NOT CHANGE THIS LINE */

DEF VAR LC_AName    AS CHAR NO-UNDO.                       
DEF VAR LD_GBALC    AS DEC  NO-UNDO.                       

DEF VAR LD_DBAL     AS DEC  NO-UNDO.                       
DEF VAR LD_CBAL     AS DEC  NO-UNDO.      

DEF VAR LD_BAL      AS DEC  NO-UNDO.      
DEF VAR LD_BALLC    AS DEC  NO-UNDO.
DEF VAR LD_3BAL     AS DEC  NO-UNDO.      
DEF VAR LD_3BALLC   AS DEC  NO-UNDO.

DEF VAR LD_DBALLC   AS DEC  NO-UNDO.                       
DEF VAR LD_CBALLC   AS DEC  NO-UNDO.      
DEF VAR LD_GLTDB    AS DEC  NO-UNDO.
DEF VAR LD_GLTCR    AS DEC  NO-UNDO.
DEF VAR LD_GLTDBLC  AS DEC  NO-UNDO.
DEF VAR LD_GLTCRLC  AS DEC  NO-UNDO.

DEF VAR LC_MONTH    AS CHAR NO-UNDO.
DEF VAR J           AS INT  NO-UNDO.
DEF VAR LI_Page     AS INT  NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LI_Count    AS INT  NO-UNDO.
DEF VAR LL_NewPage  AS LOG  NO-UNDO.
DEF VAR ii          AS INT  NO-UNDO.
DEF VAR LL_Error    AS LOG  NO-UNDO.
DEF VAR LC_Error    AS CHAR NO-UNDO.
DEF VAR LI_Error    AS INT  NO-UNDO.
DEF VAR LD_Dif      AS DEC  NO-UNDO.

DEF VAR LD_TPABAL   AS DEC    NO-UNDO.
DEF VAR LD_TPABALLC AS DEC    NO-UNDO.          

/* TEMPLATE CODE ***********************/
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started = yes
       LL_Stopped = no.

/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/
   FORM HEADER
        CAPS(GC_CoName)                    AT  6    FORMAT "X(40)"
        "GENERAL LEDGER ACCOUNTS STATEMENT AS AT"  AT 50
          LD_From FORMAT "99/99/9999"
          "Page:"                      AT 138
          PAGE-NUMBER(R-STREAM)        TO 157 FORMAT ">>9"
          "Date:    "                  AT 138
          TODAY                        TO 157 FORMAT "99/99/9999" SKIP (1)
   WITH FRAME REP-Header PAGE-TOP WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* REPORT LOGIC STARTS HERE ********************************** */
IF LD_From = TODAY OR
   (YEAR(LD_From)  = YEAR(Today) AND
    MONTH(LD_From) = MONTH(TODAY)) THEN ii = 14.
ELSE 
   ii = MONTH(LD_From).

DO WITH FRAME MAIN-FRAME:

   FOR EACH CHART    WHERE CHART.GL_Trial = yes
                       AND CHART.GL_NO >= LC_FromGL
                       AND CHART.GL_NO <= LC_ToGL  NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.Cur_Code = CHART.Cur_Code NO-LOCK,
       EACH LEDGER   WHERE LEDGER.Fiscal_Year = STRING(YEAR(LD_From),"9999")
                       AND LEDGER.GL_No       = CHART.GL_No NO-LOCK:
       IF ii < 14 THEN DO:
          ASSIGN LD_DBAL   = LEDGER.FC_Debit[13]
                 LD_CBAL   = LEDGER.FC_Credit[13]
                 LD_DBALLC = LEDGER.LC_Debit[13]
                 LD_CBALLC = LEDGER.LC_Credit[13].
          DO j = 1 TO ii:
             ASSIGN LD_DBAL   = LD_DBAL + LEDGER.FC_Debit[j]
                    LD_CBAL   = LD_CBAL + LEDGER.FC_Credit[j]
                    LD_DBALLC = LD_DBALLC + LEDGER.LC_Debit[j]
                    LD_CBALLC = LD_CBALLC + LEDGER.LC_Credit[j].
          END.
       END.
       ELSE DO:
          ASSIGN LD_DBAL   = LEDGER.FC_Debit[ii]
                 LD_CBAL   = LEDGER.FC_Credit[ii]
                 LD_DBALLC = LEDGER.LC_Debit[ii]
                 LD_CBALLC = LEDGER.LC_Credit[ii].
       END.
       ASSIGN LD_BAL    = LD_CBal - LD_DBAL
              LD_BALLC  = LD_CBALLC - LD_DBALLC.
                 
       IF LD_BAL = 0 AND LD_BALLC = 0 THEN DO:
          IF CHART.GL_3rdParty AND
             NOT CAN-FIND(FIRST ACCOUNTS WHERE ACCOUNTS.GL_NO = CHART.GL_NO NO-LOCK)
             THEN NEXT.
          ELSE NEXT.
       END.
       /* TEMPLATE CODE ***********************/
       ASSIGN LI_Printed = LI_Printed + 1.
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       ASSIGN REP-MSG1 = "G/L: " + STRING(CHART.GL_No, "99-999-99.9") + " - " +
                                   CHART.GL_Desc
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.
       /* END OF TEMPLATE CODE ****************/
       
       IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 4) THEN DO:
          ASSIGN LI_Page = LI_Page + 1.
          PAGE STREAM R-STREAM.
       END.
       IF LC_Scope = "3" AND NOT CHART.GL_3rdParty THEN NEXT.
       ASSIGN LL_Error = (CHART.Cur_Code = "01" AND LD_Bal <> LD_BalLC)
              LC_Error = STRING(LL_Error,"#/")
              LI_Error = LI_Error + (IF LL_Error THEN 1 ELSE 0)
              LD_Dif   = LD_Bal - LD_BalLC
              LC_AName = CHART.GL_Desc.
       DISPLAY STREAM R-STREAM
               CHART.GL_No              AT 6
               LC_Error                 NO-LABEL FORMAT "X(1)" WHEN LL_Error
               CHART.GL_Desc            COLUMN-LABEL "Account Name" FORMAT "X(40)"
               CURRENCY.Cur_Short       COLUMN-LABEL "C/Y" FORMAT "X(4)"
               LD_BAL                   COLUMN-LABEL "Balance in C/Y" FORMAT ">>>,>>>,>>>,>>9.99< DR"
               LD_BALLC                 COLUMN-LABEL "Balance in L/C" FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                        WHEN CHART.Cur_Code > "01" OR LL_Error
               CHART.GL_3rdParty        COLUMN-LABEL "TPA" FORMAT "[X]/"
               LD_3BAL                  COLUMN-LABEL "Details in C/Y" FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                        WHEN 1 = 2
               LD_3BALLC                COLUMN-LABEL "Details in L/C" FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                        WHEN 1 = 2
               LD_Dif                   NO-LABEL FORMAT ">>>,>>>,>>>,>>9.99< DR" WHEN LL_Error
          WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH} 
                  NO-BOX STREAM-IO.

       ASSIGN LD_GBALC = LD_GBALC + LD_BALLC.

       IF CHART.GL_3rdParty THEN DO:
          ASSIGN LD_GLTDB   = 0
                 LD_GLTCR   = 0
                 LD_GLTDBLC = 0
                 LD_GLTCRLC = 0
                 LD_TPABAL  = 0
                 LD_TPABALLC = 0
                 LI_Count   = 0.

          FOR EACH ACCOUNTS WHERE ACCOUNTS.GL_No = CHART.GL_No NO-LOCK,
              EACH PERSONS  WHERE PERSONS.PIN    = ACCOUNT.PIN NO-LOCK,
              EACH TPACCTF  WHERE TPACCTF.Fiscal_Year = STRING(YEAR(LD_From),"9999")
                              AND TPACCTF.PIN         = ACCOUNTS.PIN 
                              AND TPACCTF.PIN_Seq     = ACCOUNTS.PIN_Seq NO-LOCK:
              IF ii < 14 THEN DO:
                 ASSIGN LD_DBAL   = TPACCTF.FC_Debit[13]
                        LD_CBAL   = TPACCTF.FC_Credit[13]
                        LD_DBALLC = TPACCTF.LC_Debit[13]
                        LD_CBALLC = TPACCTF.LC_Credit[13].
                 DO j = 1 TO ii:
                    ASSIGN LD_DBAL   = LD_DBAL + TPACCTF.FC_Debit[j]
                           LD_CBAL   = LD_CBAL + TPACCTF.FC_Credit[j]
                           LD_DBALLC = LD_DBALLC + TPACCTF.LC_Debit[j]
                           LD_CBALLC = LD_CBALLC + TPACCTF.LC_Credit[j].
                 END.
              END.
              ELSE DO:
                 ASSIGN LD_DBAL   = TPACCTF.FC_Debit[ii]
                        LD_CBAL   = TPACCTF.FC_Credit[ii]
                        LD_DBALLC = TPACCTF.LC_Debit[ii]
                        LD_CBALLC = TPACCTF.LC_Credit[ii].
              END.         
              ASSIGN LD_3BAL     = LD_CBal   - LD_DBAL
                     LD_3BALLC   = LD_CBALLC - LD_DBALLC
                     LD_TPABAL   = LD_TPABAL   + LD_3BAL
                     LD_TPABALLC = LD_TPABALLC + LD_3BALLC.
              IF LD_3BAL < 0 THEN
                 ASSIGN LD_GLTDB   = LD_GLTDB   + LD_3BAL.
              ELSE
                 ASSIGN LD_GLTCR   = LD_GLTCR   + LD_3BAL.
              IF LD_3BALLC < 0 THEN
                 ASSIGN LD_GLTDBLC = LD_GLTDBLC + LD_3BALLC.
              ELSE
                 ASSIGN LD_GLTCRLC = LD_GLTCRLC + LD_3BALLC.
              
              IF LD_3BAL = 0 AND LD_3BALLC = 0 THEN NEXT.
              ASSIGN LI_Count = LI_Count + 1
                     LL_NewPage = no.
              IF LI_Count = 1 THEN
                 DOWN STREAM R-STREAM 2 WITH FRAME REP-Detail.
              IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 4) THEN DO:
                 ASSIGN LI_Page = LI_Page + 1
                        LL_NewPage = yes.
                 PAGE STREAM R-STREAM.
                 IF LI_Count > 0 THEN DO:
                    DISPLAY STREAM R-STREAM
                            CHART.GL_No   AT 6
                            CHART.GL_Desc            COLUMN-LABEL "Account Name" FORMAT "X(40)"
                            CURRENCY.Cur_Short       COLUMN-LABEL "C/Y" FORMAT "X(4)"
                            "Cont'd"    @ LD_BAL
                       WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH} 
                               NO-BOX STREAM-IO.
                    DOWN STREAM R-STREAM 2 WITH FRAME REP-Detail.
                 END.
              END.
              ASSIGN LC_Work = (IF ACCOUNTS.Acc_Name <> {incl\FullName.i} 
                                   THEN ACCOUNTS.Acc_Name ELSE "")
                     LL_Error = (ACCOUNTS.Cur_Code = "01" AND LD_3Bal <> LD_3BalLC)
                     LC_Error = STRING(LL_Error,"#/")
                     LI_Error = LI_Error + (IF LL_Error THEN 1 ELSE 0)
                     LD_Dif   = LD_Bal - LD_BalLC
                     LC_AName = STRING(ACCOUNT.PIN,">>>>>>>9") + "-" + STRING(ACCOUNTS.PIN_Seq,"99") +
                                  " " + {incl\FullName.i}.

              DISPLAY STREAM R-STREAM
                      LC_Error        WHEN LL_Error
                      LC_AName @ CHART.GL_Desc
                      LC_Work FORMAT "X(22)" @ LD_BAL  
                      LD_3BAL
                      LD_3BALLC       WHEN CHART.Cur_Code > "01" OR LL_Error
                      LD_Dif          WHEN LL_Error
                 WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH} 
                         NO-BOX STREAM-IO.
              DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
          END.
          IF LI_Count > 0 THEN DO:
             DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
             ASSIGN LD_3BAL   = LD_GLTDB
                    LD_3BALLC = LD_GLTDBLC.
             DISPLAY STREAM R-STREAM
                     "Total Debtor a/cs:" @ LD_BALLC
                     LD_3BAL
                     LD_3BALLC       WHEN CHART.Cur_Code > "01"
                WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH} 
                            NO-BOX STREAM-IO.
             DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
             ASSIGN  LD_3BAL   = LD_GLTCR
                     LD_3BALLC = LD_GLTCRLC.
             DISPLAY STREAM R-STREAM
                     "Total Creditor a/cs:" @ LD_BALLC
                     LD_3BAL         
                     LD_3BALLC       WHEN CHART.Cur_Code > "01"
                WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH} 
                            NO-BOX STREAM-IO.
             DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
             ASSIGN  LD_3BAL   = LD_GLTCR   + LD_GLTDB
                     LD_3BALLC = LD_GLTCRLC + LD_GLTDBLC
                     LC_Work   = "".
             IF LD_3BAL <> LD_BAL OR
                LD_3BALLC <> LD_BALLC THEN DO:
                ASSIGN LI_Error = LI_Error + 1
                       LC_Work = "** BALANCE ERROR(s) **".
             END.
             DISPLAY STREAM R-STREAM
                     LD_3BAL
                     LD_3BALLC       WHEN CHART.Cur_Code > "01"
                     LC_Work FORMAT "X(22)" @ LD_BAL
                WITH FRAME REP-Detail DOWN WIDTH {&PAGE_WIDTH} 
                            NO-BOX STREAM-IO.
             DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
          END.
       END.
   END. /* FOR EACH... */
END.
/*** END OF REPORT MAIN-LOGIC ********************************************/

IF LL_Stopped THEN DO:
   DISPLAY STREAM R-STREAM 
           "*** REPORT CANCELLED BY USER ***"
      WITH FRAME REP-STOPPED WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
END.
ELSE DO:
   DISPLAY STREAM R-STREAM 
           "" SKIP
           "Total Balance:" TO 133
           LD_GBALC         AT 137 FORMAT ">>>,>>>,>>>,>>9.99< DR"
      WITH FRAME REP-GENTOT WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   IF LI_Error > 0 THEN DO:
      DISPLAY STREAM R-STREAM 
              "" SKIP
              "(#) Report includes " + TRIM(STRING(LI_Error)) +
              " Erros in Local C/Y a/c Balances - Please inform Data Quest immediately." FORMAT "X(120)" AT 12
         WITH FRAME REP-ERRORS WIDTH {&PAGE_WIDTH}
                 NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   END.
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
IF LI_Error > 0 THEN DO:
   MESSAGE "Generated Report indicates" TRIM(STRING(LI_Error)) "Error(s)!" SKIP(1)
      VIEW-AS ALERT-BOX WARNING.
END.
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
/*
   IF LD_To = ? THEN DO:
      RUN ErrorMsg ("Missing Ending Date!").
      APPLY "ENTRY" TO LD_To.
      RETURN "ERROR".
   END.
   IF LD_To < LD_From THEN DO:
      RUN ErrorMsg ("Invalid Ending Date!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END. */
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


