&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.      */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

{incl\sysvar.i}
{incl\VoidWin.i}
{incl\GetProg.i}

DEF VAR LL_Halted           AS LOG          NO-UNDO.
    {incl\ExcelDef.i}
        &SCOPED-DEFINE REP_DESC     "XML Errors"
&SCOPED-DEFINE PATH_NAME    "Insur\Prod\Pos\" 
&SCOPED-DEFINE REP_TEMP     "ErrorFile.xls"
/* Parameters Definitions ---                                           */
&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF



DEF VAR LC_Work             AS CHAR     NO-UNDO.
/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEFINE SHARED TEMP-TABLE T-ERRORS 
    FIELD T-PROD   AS CHAR 
    FIELD T-POLNO  AS CHAR 
    FIELD T-ERROR  AS CHAR.


DEFINE TEMP-TABLE T-ERR 
    FIELD T-Product AS CHAR 
    FIELD T-Policy  AS CHAR 
    FIELD T-Err     AS CHAR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DEFAULT-FRAME
&Scoped-define BROWSE-NAME Br-Errors

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ERR

/* Definitions for BROWSE Br-Errors                                     */
&Scoped-define FIELDS-IN-QUERY-Br-Errors T-Err.T-Product " Product " T-Err.T-Policy " Policy # " T-Err.T-Err " Error "   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Br-Errors   
&Scoped-define SELF-NAME Br-Errors
&Scoped-define QUERY-STRING-Br-Errors FOR EACH T-ERR
&Scoped-define OPEN-QUERY-Br-Errors OPEN QUERY {&SELF-NAME} FOR EACH T-ERR.
&Scoped-define TABLES-IN-QUERY-Br-Errors T-ERR
&Scoped-define FIRST-TABLE-IN-QUERY-Br-Errors T-ERR


/* Definitions for FRAME DEFAULT-FRAME                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME ~
    ~{&OPEN-QUERY-Br-Errors}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Br-Errors btnCancel btnPrint 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON btnCancel 
     LABEL "Cancel" 
     SIZE 14 BY 1.14.

DEFINE BUTTON btnPrint 
     LABEL "Print" 
     SIZE 15 BY 1.14.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Br-Errors FOR 
      T-ERR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Br-Errors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Br-Errors C-Win _FREEFORM
  QUERY Br-Errors DISPLAY
      T-Err.T-Product LABEL   " Product "                                          FORMAT "X(3)"
 T-Err.T-Policy  LABEL   " Policy #    "                                      FORMAT "x(8)"
 T-Err.T-Err      LABEL   " Error                                         "   FORMAT "X(56)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 81.8 BY 5.33 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DEFAULT-FRAME
     Br-Errors AT ROW 1.71 COL 4.6
     btnCancel AT ROW 7.52 COL 44.2
     btnPrint AT ROW 7.57 COL 26.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 90.2 BY 8.33.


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
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "POSImportErrors"
         COLUMN             = 38.2
         ROW                = 12.24
         HEIGHT             = 8.71
         WIDTH              = 90.6
         MAX-HEIGHT         = 26.33
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.33
         VIRTUAL-WIDTH      = 160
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
/* SETTINGS FOR FRAME DEFAULT-FRAME
                                                                        */
/* BROWSE-TAB Br-Errors 1 DEFAULT-FRAME */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Br-Errors
/* Query rebuild information for BROWSE Br-Errors
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-ERR.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Br-Errors */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* POSImportErrors */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* POSImportErrors */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btnCancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btnCancel C-Win
ON CHOOSE OF btnCancel IN FRAME DEFAULT-FRAME /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME btnPrint
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL btnPrint C-Win
ON CHOOSE OF btnPrint IN FRAME DEFAULT-FRAME /* Print */
DO:
  FIND FIRST T-Err NO-LOCK NO-ERROR. /*Claudia*/
  IF AVAILABLE T-Err THEN
    RUN SendToExcel.
  ELSE MESSAGE "There is nothing to print!!!".
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Br-Errors
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  RUN SetFrame.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  ENABLE Br-Errors btnCancel btnPrint 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SendToExcel C-Win 
PROCEDURE SendToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME main-dlg:
   DEF VAR LI_NBR      AS INT  NO-UNDO.
  DEF VAR LC_FileName AS CHAR NO-UNDO.
  DEF VAR LC_Quarter  AS CHAR NO-UNDO.

   ASSIGN LC_FileName = GC_DIR + "ErrorFile2.TXT".
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM")
       LC_Quarter.
        
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "2".
OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = GC_DIR + "ErrorFile1.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",D".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).


   
   FOR EACH T-Err NO-LOCK:
        EXPORT STREAM DataStream DELIMITER ","
             T-Err.T-Product 
             T-Err.T-Policy
             T-Err.T-ERR  .
        ASSIGN LI_Nbr   = LI_NBR + 1.
    END.
END.

OUTPUT STREAM DataStream CLOSE.
IF LL_Halted THEN RETURN "".

ASSIGN li_NBR = (IF LI_NBR = 0 then 1 else LI_NBR)
       cXLSNRec = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cOrgXLS  = {&path_name} + "ErrorFile.xls" 
       cXLSFile = GC_DIR + "ErrorFile1.xls"
       cXLSCaption = "Errors File"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
        hXLSParentHndl = FRAME Main-Dlg:HANDLE.
       
RUN CreateExcel.

END.

/*THis is to notepad
/* TEST TEST */
       OUTPUT TO value(LC_InputFrom).
       FOR EACH T-Target :
           EXPORT T-Target.
       END.        
       OUTPUT CLOSE.
       OUTPUT TO value(LC_InputFromDet).
       FOR EACH T-Policy :
           EXPORT T-Policy.
       END.        
       OUTPUT CLOSE.
  /* END.*/

   OUTPUT TO VALUE(LC_OUTPUTTO).
   FOR EACH T-DETAIL :
       EXPORT T-DETAIL.
   END.        
   OUTPUT CLOSE.
   OUTPUT TO VALUE(LC_NewOutput).
   EXPORT "Product " "PolicyNo"  "Agent"  "AgtLevel"  "Pin" "PolicyHolder" "Currency" "Issued" "Amount in USD".
   FOR EACH T-Policy NO-LOCK ,
       EACH polcom WHERE polcom.pol_serno = T-Policy.T-PolSerno NO-LOCK ,
       EACH persons WHERE persons.pin = polcom.pin NO-LOCK :
       EXPORT T-Policy.T-Product T-Policy.T-Polno T-Policy.T-AgtCode T-Policy.T-Level
              Persons.Pin  Persons.FirstName + " " + Persons.Father + " " + Persons.Family
              T-Policy.T-CUR T-Policy.T-ISSUED T-Policy.T-TOTALCC .
   END.
   OUTPUT CLOSE.
END PROCEDURE.
*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame C-Win 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-Errors NO-LOCK :
    CREATE T-Err .
    ASSIGN T-Err.T-Product = Entry(1,SUBSTR(T-Errors.T-PROD,10),"<")
           T-Err.T-Policy  = Entry(1,SUBSTR(T-Errors.T-POLNO,11),"<")
           T-Err.T-Err     = Entry(1,SUBSTR(T-Errors.T-ERROR,8),"<").
END.
{&OPEN-QUERY-BR-Errors}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

