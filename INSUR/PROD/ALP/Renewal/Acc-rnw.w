&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-PERSONS LIKE PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  root\PersonDE.w
      PURPOSE:  Person Data Entry
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

/*{INSUR\prod\ALP\CONSTANT_ON.I}*/
&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"

&SCOPED-DEFINE MODULE           acc-rnw
/*&SCOPED-DEFINE SUB-MODULE       */

&SCOPED-DEFINE MAIN-TABLE       POLCOM
&SCOPED-DEFINE MAIN-KEY         POLCOM.POL_SERNO
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

/*&SCOPED-DEFINE MAIN-VALIDATE  */
/*&SCOPED-DEFINE CAPS-LIST        */
/*&SCOPED-DEFINE RETURN-LIST    */
&SCOPED-DEFINE MAIN-DISPLAY     

{incl\TM-InitX.i}                /* Define/Initialize Template Variables */

/* PARAMETERS DEFINITIONS:                                              */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT  PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_Cancel  AS LOG  NO-UNDO.
&ELSE
 DEF VAR WIN-HANDLE   AS WIDGET-HANDLE    NO-UNDO.
 DEF VAR PL_Cancel    AS LOG              NO-UNDO.
&ENDIF
DEF VAR P_Action     AS CHAR INIT "Edit" NO-UNDO.

DEF BUFFER SEMA-CODE FOR CODES.

DEF VAR FD_TOT      AS DEC EXTENT 10        NO-UNDO.
DEF VAR LL_ACCSS    AS LOG                  NO-UNDO.
DEF VAR LC_EXT      AS CHAR                 NO-UNDO.
DEF VAR LC_FILE     AS CHAR                 NO-UNDO.
DEF VAR DirName     AS CHAR                 NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR                 NO-UNDO.
DEF VAR LD_CyDate   AS DATE                 NO-UNDO.
DEF VAR LD_CurRate  AS DEC                  NO-UNDO.
DEF VAR LD_CurrentMonth AS DATE NO-UNDO.
DEF VAR LDG_TODAY AS DATE NO-UNDO.

DEF VAR LI_Error AS INT NO-UNDO.
DEF VAR LL_One   AS LOG NO-UNDO.
DEF VAR LC_Msg   AS CHAR NO-UNDO.
def stream e-stream.

DEF TEMP-TABLE T-POLSTATUS NO-UNDO
    FIELD T-STATUS AS CHAR.
{incl\GetProg.i}
{incl\GetNewDate.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_HELP B_Done B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FC_HDR LD_FDATE LD_TDATE LC_STIME LC_eTIME ~
F_displ 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 FC_HDR LD_FDATE LD_TDATE 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD DTOS MAIN-WIN 
FUNCTION DTOS RETURNS CHARACTER
  ( P_DATE AS DATE )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD PAD MAIN-WIN 
FUNCTION PAD RETURNS CHARACTER
  ( P_STRING AS CHAR, P_LENGTH AS INT )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD STOD MAIN-WIN 
FUNCTION STOD RETURNS DATE
  ( P_STR AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Done AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Renewals Accounting" 
     VIEW-AS FILL-IN 
     SIZE 30.6 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE F_displ AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 73 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_eTIME AS CHARACTER FORMAT "X(10)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_STIME AS CHARACTER FORMAT "X(10)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_FDATE AS DATE FORMAT "99/99/9999":U 
     LABEL "From Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_TDATE AS DATE FORMAT "99/99/9999":U 
     LABEL "To Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.8 BY 1.86.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 100.8 BY 1.76.

DEFINE RECTANGLE RECT-161
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.2 BY 2.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     FC_HDR AT ROW 1.67 COL 34.2 COLON-ALIGNED NO-LABEL
     LD_FDATE AT ROW 3.76 COL 22.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_TDATE AT ROW 3.76 COL 60.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_STIME AT ROW 9.1 COL 1.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_eTIME AT ROW 9.1 COL 16.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     F_displ AT ROW 12.91 COL 13.8 COLON-ALIGNED NO-LABEL
     B_HELP AT ROW 14.57 COL 79.6 HELP
          "Help"
     B_Done AT ROW 14.62 COL 30.8 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 14.62 COL 46.8 HELP
          "Abort Update & Exit"
     RECT-161 AT ROW 7.71 COL 2.2
     RECT-1 AT ROW 14.38 COL 15.6
     RECT-158 AT ROW 3.43 COL 1.6
     "Started" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 8.19 COL 4.8
          FGCOLOR 1 FONT 4
     "Ended" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 8.19 COL 21.2
          FGCOLOR 1 FONT 4
     "Time" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 7.43 COL 4.6
          FGCOLOR 4 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 102.2 BY 15.71
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-PERSONS T "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Accounting"
         COLUMN             = 15
         ROW                = 3.38
         HEIGHT             = 15.76
         WIDTH              = 102.2
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Done:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PERSONS-FORM".

/* SETTINGS FOR FILL-IN FC_HDR IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN F_displ IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_eTIME IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_STIME IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FDATE IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LD_TDATE IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-158 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-161 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
    RUN help\AppHelp.p (B_Help:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
    DO WITH FRAME MAIN-FRAME:
        LL_Work = no.
        MESSAGE "Sure you want to leave without Generating Accounting Movements? "
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
               TITLE "Please Confirm..."
               UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN NO-APPLY.
        
        ASSIGN PL_Cancel = yes. 
        APPLY "CLOSE" TO THIS-PROCEDURE.
END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* OK */
DO:
    ASSIGN {&LIST-2}.
    RUN VALIDATE.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

     LL_Work = no.
     LC_WORK = "Sure you want to Generate Accounting Movements?".
     MESSAGE LC_WORK
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
        UPDATE LL_Work.
     IF NOT LL_Work THEN RETURN NO-APPLY.

    RUN REPL-DATA.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    ASSIGN PL_Cancel = FALSE. /*terry*/
    APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

{incl\TM-MainX.i}

{incl\TM-IPLbX.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
/* MESSAGE (IF PL_Cancel THEN "Cancelled" ELSE "Done").*/
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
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
  DISPLAY FC_HDR LD_FDATE LD_TDATE LC_STIME LC_eTIME F_displ 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_HELP B_Done B_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET_DATES MAIN-WIN 
PROCEDURE GET_DATES :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "ALP-RNW" NO-LOCK NO-ERROR.
    IF NOT AVAIL SEMA-CODE THEN DO:
        MESSAGE "Semaphore record not found!".
        RETURN "Semaphore record not found".
    END.
    ASSIGN LD_FDATE = date(INT(ENTRY(1,SEMA-CODE.ENG_FULL,"/")), 1, INT(ENTRY(2,SEMA-CODE.ENG_FULL,"/"))).
    run lib\Lastday.p (LD_FDATE, output li_work).
    ASSIGN LD_tDATE = date(month(LD_FDATE),li_work,year(LD_FDATE)).

RETURN "".    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE repl-data MAIN-WIN 
PROCEDURE repl-data :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/


DO WITH FRAME MAIN-FRAME:
    DISABLE {&list-2} B_Done b_help.
    ASSIGN LC_STIME:SCREEN-VALUE = STRING(TIME,"hh:mm:ss")
           LC_STIME
           LC_ETIME:SCREEN-VALUE = ""
           LC_ETIME.
          
    F_displ:SCREEN-VALUE = "Starting Generation, please wait...".
    
    RUN VALUE(GETPROGRAM("insur\prod\ALP\Renewal\IssueSubfyl.p",GL_DEVELOP)).
    
    ASSIGN LC_ETIME:SCREEN-VALUE = STRING(TIME,"hh:mm:ss")
           LC_ETIME
           F_displ:SCREEN-VALUE = RETURN-VALUE.
    
    IF RETURN-VALUE <> "" THEN do:
        ASSIGN PL_Cancel = YES.
        MESSAGE "Error [" + RETURN-VALUE + "] Occured!".
        RETURN RETURN-VALUE.
    END.

    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
    
    LD_CyDate      = DATE(MONTH(TODAY),1,YEAR(TODAY)).
    RUN lib\GetCYRat.p (LD_CyDate , "02", OUTPUT LD_CurRate).
    IF RETURN-VALUE <> "" THEN do:
        MESSAGE "Could not find Currency rate!".
        RETURN "Could not find Currency rate!".
    END.
        
    run get_dates.
    IF RETURN-VALUE <> "" THEN DO:
       PL_Cancel = YES.
       MESSAGE RETURN-VALUE.
       RETURN "error".
    END.
    DISPLAY {&LIST-2} {&LIST-3}.

    IF TODAY < LD_fDate THEN DO:
       PL_Cancel = YES.
       MESSAGE "Accounting to be done after " + string(LD_fDate,"99/99/9999").
       RETURN "ERROR".
    END.
    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE VALIDATE MAIN-WIN 
PROCEDURE VALIDATE :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION DTOS MAIN-WIN 
FUNCTION DTOS RETURNS CHARACTER
  ( P_DATE AS DATE ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  LC_WORK = STRING(YEAR(P_DATE),"9999") + STRING(MONTH(P_DATE),"99") + STRING(DAY(P_DATE),"99").
  RETURN LC_WORK.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION PAD MAIN-WIN 
FUNCTION PAD RETURNS CHARACTER
  ( P_STRING AS CHAR, P_LENGTH AS INT ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  LC_WORK = SUBSTR(P_STRING,1,P_LENGTH).
  IF LENGTH(LC_WORK) < P_LENGTH THEN 
     LC_WORK = LC_WORK + FILL(" ",P_LENGTH - LENGTH(LC_WORK)).
  RETURN LC_WORK.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION STOD MAIN-WIN 
FUNCTION STOD RETURNS DATE
  ( P_STR AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  DEF VAR LD_DATE AS DATE NO-UNDO.
  LD_DATE = DATE(INT(SUBSTR(P_STR,5,2)),INT(SUBSTR(P_STR,7,2)),INT(SUBSTR(P_STR,1,4))) NO-ERROR.
  RETURN LD_DATE.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

