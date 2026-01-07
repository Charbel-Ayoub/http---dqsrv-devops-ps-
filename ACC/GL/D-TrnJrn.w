&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------

        File: acc\gl\D-TrnJrn.w
 Description: Accounting Transactions Journal
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}


&SCOPED-DEFINE REP_NAME     "ACTRNJRN"
&SCOPED-DEFINE REP_DESC     "Accounting Transactions Journal"
&SCOPED-DEFINE REP_TABLE    GLDOCHDR
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   220
&SCOPED-DEFINE PAGE_LENGTH  66
&SCOPED-DEFINE HEADER_SIZE  11
&SCOPED-DEFINE PATH_NAME    "acc\gl\"
&SCOPED-DEFINE PROG_NAME    "D-TRNJRN.P"
&SCOPED-DEFINE REP_TEMP     "ACTRNJRN.PRN"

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
DEF VAR LI_FROM         AS INT  NO-UNDO.
DEF VAR LI_TO           AS INT  NO-UNDO.
DEF VAR LC_Year         AS CHAR NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename AS CHAR NO-UNDO.
DEF VAR LC_HdrDate  AS CHAR NO-UNDO.

/* END VARIABLES.           *****************************************/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LD_From LD_To LI_Station Bn_Print Bn_Print-2 ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_UserID LC_Station LD_Today LD_From ~
LD_To LI_Station 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_From LD_To LI_Station 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Print 
     LABEL "&Print":L 
     SIZE 14 BY 1.24.

DEFINE BUTTON Bn_Print-2 
     LABEL "Print &Documents":L 
     SIZE 25 BY 1.24.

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
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Station AS INTEGER FORMAT "9999":U INITIAL 0 
     LABEL "Only Station no" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7.6 BY 1.05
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

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.4 BY 1.67
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 103.4 BY 4.24.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_UserID AT ROW 1.43 COL 8 COLON-ALIGNED
     LC_Station AT ROW 1.43 COL 46.4 COLON-ALIGNED
     LD_Today AT ROW 1.43 COL 87.8 COLON-ALIGNED
     LD_From AT ROW 4.38 COL 20.6 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     LD_To AT ROW 4.38 COL 46.4 COLON-ALIGNED HELP
          "Enter End of Month Date or Today's date" DEBLANK  AUTO-RETURN 
     LI_Station AT ROW 4.43 COL 86.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     REP-MSG1 AT ROW 5.62 COL 20.6 COLON-ALIGNED
     REP-MSG2 AT ROW 6.91 COL 20.6 COLON-ALIGNED
     Bn_Print AT ROW 8.62 COL 45 HELP
          "Print Report"
     Bn_Print-2 AT ROW 8.62 COL 60 HELP
          "Print Report"
     Btn_Cancel AT ROW 8.62 COL 91
     RECT-2 AT ROW 4.05 COL 1.6
     RECT-1 AT ROW 1.14 COL 1.6
     SPACE(0.59) SKIP(7.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Accounting Transactions Journal":L.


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

/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_From IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_To IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Station IN FRAME MAIN-FRAME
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
ON END-ERROR OF FRAME MAIN-FRAME /* Accounting Transactions Journal */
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
   DISABLE {&LIST-2} Bn_Print Bn_Print-2
      WITH FRAME MAIN-FRAME.
   RUN ReportLogic.
   IF LI_Printed > 0 THEN DO:
      ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
      RUN util\ViewFilD.w (LC_RepName).
      ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   END.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} Bn_Print Bn_Print-2
     WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LD_From.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print-2 MAIN-FRAME
ON CHOOSE OF Bn_Print-2 IN FRAME MAIN-FRAME /* Print Documents */
DO:
   ASSIGN {&LIST-2}.
   RUN ValidateData.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   IF LI_Station = 0 THEN DO:
      RUN ErrorMsg ("Invalid Station No!").
      RETURN NO-APPLY.
   END.    
   
   FIND FIRST GLDOCHDR WHERE GLDOCHDR.DOC_DATE >= LD_From AND
                             GLDOCHDR.STATION_NO = LI_Station AND
                             GLDOCHDR.DOC_DATE <= LD_TO NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN DO:                             
      RUN ErrorMsg ("No Documents to be printed!").
      RETURN NO-APPLY.
   END.   
   LI_FROM = GLDOCHDR.DOC_NO.
   FIND LAST GLDOCHDR WHERE GLDOCHDR.DOC_DATE >= LD_From AND
                            GLDOCHDR.STATION_NO = LI_Station AND
                            GLDOCHDR.DOC_DATE <= LD_TO NO-LOCK NO-ERROR.
   LI_TO = GLDOCHDR.DOC_NO.
   LC_YEAR = GLDOCHDR.FISCAL_YEAR.   
   
   DISABLE {&LIST-2} Bn_Print Bn_Print-2
      WITH FRAME MAIN-FRAME.                          
   RUN Details.
   ASSIGN LL_Started = no.
   ENABLE {&LIST-2} Bn_Print Bn_Print-2
     WITH FRAME MAIN-FRAME.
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


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

{incl\GetProg.i} 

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
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   /* Report Code ***********************************************/
   ASSIGN LD_From    = TODAY
          LD_To      = TODAY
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

{incl\TM-IPLbX.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Details MAIN-FRAME 
PROCEDURE Details :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
&SCOPED-DEFINE REP_NAME     "documents"
&SCOPED-DEFINE REP_DESC     "Document details"
&SCOPED-DEFINE REP_TABLE    GLDOCDET
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   220
&SCOPED-DEFINE PAGE_LENGTH  66
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "acc\reports\accrep.prl"

DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.

DO WITH FRAME MAIN-DLG:   
   
    ASSIGN
        LC_RepLib          = GETPROGRAM({&REP_LIB}, GL_DEVELOP)
        LC_RepName         = {&REP_NAME}
        LC_Title           = {&Rep_Desc}
        LI_Copies = 0. /* Set to 0 to enable the user to choose */
       
    ASSIGN
        LC_FilterType = "O"     
        LC_Filter = 'GLDOCHDR.Fiscal_Year = "' + LC_YEAR + '"' +
                    ' AND GLDOCHDR.Station_No = ' + STRING(LI_STATION,">>>9") +
                    ' AND GLDOCHDR.Doc_No >= ' +  STRING(LI_FROM,">>>>>>>>9") +
                    ' AND GLDOCHDR.Doc_No <= ' +  STRING(LI_TO,">>>>>>>>9").
                            
     /* Call the report engine routine: */
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_RepLib SKIP
               " - Report:"  LC_RepName SKIP
               " - Filter:"  LC_Filter. 
    END.
       
    RUN util\r-print.w (LC_RepLib, LC_RepName, LC_Title, 
                        LC_FilterType, LC_Filter, 
                        LC_OtherParameters, LI_Copies).
    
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
  DISPLAY LC_UserID LC_Station LD_Today LD_From LD_To LI_Station 
      WITH FRAME MAIN-FRAME.
  ENABLE LD_From LD_To LI_Station Bn_Print Bn_Print-2 Btn_Cancel 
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

DEF VAR LC_DESC     AS CHAR FORMAT "X(45)"     NO-UNDO. 
DEF VAR LC_Stno     AS CHAR FORMAT "X(45)"     NO-UNDO.          
DEF VAR LC_CODE     AS CHAR FORMAT "X(13)"     NO-UNDO. 
DEF VAR LC_DOCNO    AS CHAR FORMAT "X(15)"     NO-UNDO. 
DEF VAR LC_CURR     AS CHAR FORMAT "X(5)"      NO-UNDO. 
DEF VAR LC_DB       AS CHAR FORMAT "X(20)"     NO-UNDO.
DEF VAR LC_CDT      AS CHAR FORMAT "X(20)"     NO-UNDO.
DEF VAR LC_RATE     AS CHAR                    NO-UNDO.  
DEF VAR LD_DailyDB  AS DEC                     NO-UNDO.
DEF VAR LD_DailyCR  AS DEC                     NO-UNDO.
DEF VAR LD_MonthDB  AS DEC                     NO-UNDO.
DEF VAR LD_MonthCR  AS DEC                     NO-UNDO.
DEF VAR LI_OLD_NO   AS INT                     NO-UNDO.
DEF VAR LI_FromStno AS INT                     NO-UNDO.
DEF VAR LI_ToStno   AS INT                     NO-UNDO.
DEF VAR LL_NewPage  AS LOG                     NO-UNDO.

IF LI_Station = 0 THEN 
   ASSIGN LI_FromStno = 1
          LI_ToStno   = 9999
          LC_Stno     = " (All Stations)".
ELSE
   ASSIGN LI_FromStno = LI_Station
          LI_ToStno   = LI_Station
          LC_Stno     = " (Station" + STRING(LI_Station, "9999") + ")".
   
/* TEMPLATE CODE ***********************/
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
VIEW STREAM R-STREAM FRAME REP-Header.
ASSIGN LL_Started = yes
       LL_Stopped = no
       LL_NewPage = yes.
/* END OF TEMPLATE CODE ***********************/

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        GC_CoName                      AT  1    FORMAT "X(80)"
          "Date:"                      TO 201
          LC_RepDate                   TO 213   FORMAT "X(10)"     SKIP(1)
        "ACCOUNTING TRANSACTIONS LIST FROM:" AT 75
          LD_From                      FORMAT "99/99/9999"
          "TO:"
          LD_To                        FORMAT "99/99/9999"
          LC_Stno                      FORMAT "X(20)"
          "Page:"                      TO 201
          STRING(PAGE-NUMBER(R-STREAM),">>,>>9") TO 213 FORMAT "X(6)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "" SKIP(1)
        "Day Totals:"    TO 160
        LD_DailyDB       AT 164 FORMAT ">>>,>>>,>>>,>>9.99<"
        LD_DailyCR       AT 185 FORMAT ">>>,>>>,>>>,>>9.99<"
   WITH FRAME REP-DAILY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "" SKIP
        "Bordereau Period Totals:" TO 160
        LD_MonthDB       AT 164 FORMAT ">>>,>>>,>>>,>>9.99<"
        LD_MonthCR       AT 185 FORMAT ">>>,>>>,>>>,>>9.99<"
   WITH FRAME REP-TOTALS DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* REPORT LOGIC STARTS HERE ********************************** */
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_OLD_NO  = 0
          LD_DailyDB = 0
          LD_DailyCR = 0
          LD_MonthDB = 0
          LD_MonthCR = 0.
          
   FOR EACH GLDOCHDR WHERE GLDOCHDR.Doc_Date >= LD_From 
                       AND GLDOCHDR.Doc_Date <= LD_To  
                       AND GLDOCHDR.Station_No >= LI_FromStno
                       AND GLDOCHDR.Station_No <= LI_ToStno NO-LOCK,
       EACH GLDOCDET OF GLDOCHDR NO-LOCK
       BREAK BY GLDOCHDR.Doc_Date:
       
       IF FIRST-OF(GLDOCHDR.Doc_Date) THEN DO:
          ASSIGN LD_DailyDB = 0
                 LD_DailyCR = 0
                 LL_NewPage = yes.
          PAGE STREAM R-STREAM.
       END.
       
       /* TEMPLATE CODE ***********************/
       ASSIGN LI_Printed = LI_Printed + 1.
       PROCESS EVENTS.
       IF LL_Stopped THEN LEAVE.
       ASSIGN REP-MSG1 = "Date: " + STRING(GLDOCHDR.Doc_Date, "99/99/9999") + "  - Document: " +
                         GLDOCHDR.Fiscal_Year + "/" + STRING(GLDOCHDR.Station_No,"9999") + 
                         "-" + TRIM(STRING(GLDOCHDR.Doc_No,">>>>>>>>9"))
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) +
                         ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.
       /* END OF TEMPLATE CODE ****************/
 
       ASSIGN LC_DOCNO = STRING(GLDOCHDR.Station_No,"9999") + "-" + STRING(GLDOCHDR.Doc_No,"999999999")
              LC_RATE = STRING(ABSOLUTE(GLDOCDET.LC_Amount / GLDOCDET.FC_Amount), ">>>,>>9.9999") NO-ERROR.
       IF INTEGER(LC_RATE) = 1 OR
          INTEGER(LC_RATE) = ? THEN LC_RATE = "".
       
       FIND FIRST CURRENCY WHERE CURRENCY.Cur_Code = GLDOCDET.Cur_Code NO-LOCK NO-ERROR.
       IF AVAILABLE CURRENCY THEN 
          LC_CURR = CURRENCY.Cur_Short.
       
       IF NOT GLDOCDET.Third_Party THEN DO:    
          LC_CODE = FILL(" ", 4) + STRING(GLDOCDET.GL_No,"99.999.99.9").   
          FIND FIRST CHART WHERE CHART.GL_No = GLDOCDET.GL_No NO-LOCK NO-ERROR.
          IF AVAILABLE CHART THEN                     
             LC_DESC = CHART.GL_Desc.
       END.
       ELSE DO:
          ASSIGN LC_CODE = "  C " + STRING(GLDOCDET.PIN,"99999999") + "-" + STRING(GLDOCDET.PIN_Seq,"99").
          FIND FIRST ACCOUNTS WHERE ACCOUNTS.PIN     = GLDOCDET.PIN AND 
                                    ACCOUNTS.PIN_Seq = GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
          IF AVAILABLE ACCOUNTS THEN 
          LC_DESC = ACCOUNTS.Acc_Name.  
       END.                              
       IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 8) THEN DO:
          PAGE STREAM R-STREAM.
          LL_NewPage = yes.
       END.
       ELSE DO:
          LL_NewPage = (LD_DailyDB = 0 AND LD_DailyCR = 0).
          IF LI_OLD_NO <> GLDOCHDR.Doc_No THEN DO:
             DOWN STREAM R-STREAM 1 WITH FRAME REPORT-1.
          END.
       END.

       IF GLDOCDET.LC_Amount < 0 THEN DO:
          ASSIGN LC_DB = STRING(ABSOLUTE(GLDOCDET.LC_Amount),">>>,>>>,>>>,>>9.99<")
                 LC_CDT = FILL(" ",20)
                 LD_DailyDB = LD_DailyDB - GLDOCDET.LC_Amount.
       END.   
       ELSE DO:    
          ASSIGN LC_CDT = STRING(ABSOLUTE(GLDOCDET.LC_Amount),">>>,>>>,>>>,>>9.99<")
                 LC_DB  = FILL(" ",20)
                 LD_DailyCR = LD_DailyCR + GLDOCDET.LC_Amount.
          IF GLDOCDET.LC_Amount = 0 THEN LC_CDT = FILL(" ",20).
       END.          

       DISPLAY STREAM R-STREAM
               GLDOCDET.Doc_Date     FORMAT "99/99/9999" LABEL "Date"
                                       WHEN LL_NewPage
               LC_DOCNO              FORMAT "X(15)" COLUMN-LABEL "Document no"
                                       WHEN (LI_OLD_NO <> GLDOCHDR.Doc_No OR
                                            LL_NewPage)
               LC_CODE               FORMAT "X(15)" COLUMN-LABEL "    Accounts "
               LC_DESC               FORMAT "X(45)" COLUMN-LABEL "Account  Description"
               GLDOCDET.Doc_Libelle  FORMAT "X(45)" COLUMN-LABEL "L  i  b  e  l  l  e"
               LC_CURR               FORMAT "X(5)"  COLUMN-LABEL "C/Y"
               GLDOCDET.FC_Amount    FORMAT ">>>,>>>,>>>,>>9.99< DR" 
                                                    COLUMN-LABEL "Foreign C/Y Amount"
               LC_DB                 FORMAT "X(20)" COLUMN-LABEL "       D  E  B  I  T"
               LC_CDT                FORMAT "X(20)" COLUMN-LABEL "    C  R  E  D  I  T"
               LC_RATE               FORMAT "X(12)" COLUMN-LABEL "Exchng.Rate"
          WITH FRAME REPORT-1 DOWN 
                     WIDTH {&PAGE_WIDTH} NO-BOX STREAM-IO.    /* DO NOT CHANGE */
       ASSIGN LI_OLD_NO = GLDOCHDR.Doc_No.

       IF LAST-OF(GLDOCHDR.Doc_Date) THEN DO:
          ASSIGN LD_MonthDB = LD_MonthDB + LD_DailyDB
                 LD_MonthCR = LD_MonthCR + LD_DailyCR.
          DISPLAY STREAM R-STREAM 
                  LD_DailyDB
                  LD_DailyCR SKIP(1)
             WITH FRAME REP-DAILY.
          /* DOWN STREAM R-STREAM 1 WITH FRAME REP-DAILY. */
       END.

   END. /* FOR EACH... */

END.
/*** END OF REPORT MAIN-LOGIC ********************************************/
IF NOT LL_Stopped THEN DO:
   DISPLAY STREAM R-STREAM 
           LD_MonthDB
           LD_MonthCR SKIP(1)
      WITH FRAME REP-TOTALS.
   /* DOWN STREAM R-STREAM 1 WITH FRAME REP-TOTALS. */
END.
ELSE DO:
   DISPLAY STREAM R-STREAM 
           "*** REPORT CANCELLED BY USER ***"
      WITH FRAME REP-STOPPED WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   DOWN STREAM R-STREAM 1 WITH FRAME REP-STOPPED.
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
   IF YEAR(LD_From) <> YEAR(LD_To) THEN DO:
      RUN ErrorMsg ("Starting and Ending Dates should have same year!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END.
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

