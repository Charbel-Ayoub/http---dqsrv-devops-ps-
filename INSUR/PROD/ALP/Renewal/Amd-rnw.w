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
 DEF INPUT  PARAMETER PD_Date    AS DATE NO-UNDO.
 DEF OUTPUT PARAMETER PL_Cancel  AS LOG  NO-UNDO.
&ELSE
 DEF VAR WIN-HANDLE   AS WIDGET-HANDLE    NO-UNDO.
 DEF VAR PD_Date      AS DATE             NO-UNDO.
 DEF VAR PL_Cancel    AS LOG              NO-UNDO.
&ENDIF
DEF VAR P_Action     AS CHAR INIT "Edit" NO-UNDO.

DEF VAR LC_Program  AS CHAR NO-UNDO.
DEF VAR PB_NRecords AS INT  NO-UNDO.

DEF TEMP-TABLE T-DOCDET LIKE DOCDET
    FIELD T-SAR    AS CHAR
    FIELD T-FILTER AS CHAR
    FIELD T-ENTRY  AS INT 
    FIELD T-LANG   AS CHAR.

{incl\GetNewDate.i}
{incl\GetProg.i}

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
F_displ Lc_Status 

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

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Amendments First Schedule Printing" 
     VIEW-AS FILL-IN 
     SIZE 50 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE F_displ AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 73 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_eTIME AS CHARACTER FORMAT "X(10)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_Status AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 73 BY 1.24
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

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
     FC_HDR AT ROW 1.67 COL 22.4 COLON-ALIGNED NO-LABEL
     LD_FDATE AT ROW 3.76 COL 22.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_TDATE AT ROW 3.76 COL 60.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_STIME AT ROW 9.1 COL 1.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_eTIME AT ROW 9.1 COL 16.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     F_displ AT ROW 11.52 COL 14 COLON-ALIGNED NO-LABEL
     Lc_Status AT ROW 12.81 COL 16 NO-LABEL
     B_HELP AT ROW 14.57 COL 79.6 HELP
          "Help"
     B_Done AT ROW 14.62 COL 30.8 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 14.62 COL 46.8 HELP
          "Abort Update & Exit"
     RECT-1 AT ROW 14.38 COL 15.6
     RECT-158 AT ROW 3.43 COL 1.6
     RECT-161 AT ROW 7.71 COL 2.2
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
         SIZE 102.2 BY 15.62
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
         TITLE              = "Amendments"
         COLUMN             = 33
         ROW                = 7.67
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
/* SETTINGS FOR FILL-IN Lc_Status IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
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
        MESSAGE "Sure you want to leave without Printing Amendments First Schedule? "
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
    LC_WORK = "Sure you want to Print Amendments First Schedule?".
    MESSAGE LC_WORK
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm..."
       UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
    
    RUN SetProgressBar(0).

    FOR EACH T-DOCDET:
       DELETE T-DOCDET.
    END.

    RUN REPL-DATA.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
    ASSIGN PL_Cancel = FALSE. 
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
  DISPLAY FC_HDR LD_FDATE LD_TDATE LC_STIME LC_eTIME F_displ Lc_Status 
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
    /*PD_DATE = 10/01/2003.*/
    ASSIGN LD_FDATE = PD_DATE.
    run lib\Lastday.p (LD_FDATE, output li_work).
    ASSIGN LD_tDATE = date(month(LD_FDATE),li_work,year(LD_FDATE)).

RETURN "".    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDocDet MAIN-WIN 
PROCEDURE PrintDocDet :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR LC_Report AS CHAR NO-UNDO.
DEF VAR LI_Report AS INT  NO-UNDO.

FOR EACH T-DOCDET NO-LOCK BREAK BY T-DOCDET.DocType:
   
    CREATE DOCDET.
    BUFFER-COPY T-DOCDET TO DOCDET.
   
    IF LAST-OF(T-DOCDET.DocType) THEN DO:
        LI_Report = LI_Report + 1.
        MESSAGE "Printing Report Number " LI_Report "..."
            VIEW-AS ALERT-BOX INFORMATION .
        ASSIGN LC_Program = GetProgram("insur\reports\" + ENTRY(1,T-DOCDET.T-SAR,"|") + T-DOCDET.T-LANG + ".prl", GL_Develop).
        ASSIGN LC_Report  = ENTRY(T-DOCDET.T-ENTRY,T-DOCDET.T-SAR,"|").
        RUN util\R-Print.w (LC_Program,               /* Library Name */
                            LC_Report,                /* Report Name */
                            "Endorsement Printing...",
                            "O",                      /* Override Filter */
                            T-DOCDET.T-FILTER,        /* Filter */
                            "",                       /* Parameters */
                            0).                       /* #Copies */

        FOR EACH DOCDET WHERE DOCDET.DocType = T-DOCDET.DocType:
            DELETE DOCDET.
        END.
    END.
END.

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

DEF VAR LC_Report      AS CHAR NO-UNDO.
DEF VAR LC_Filter      AS CHAR NO-UNDO.
DEF VAR LC_WordHdr     AS CHAR NO-UNDO.
DEF VAR LC_WordDoc     AS CHAR NO-UNDO.
DEF VAR LC_Lang        AS CHAR NO-UNDO.
DEF VAR LL_Exists      AS LOG  NO-UNDO.
DEF VAR LC_Sar_Code    AS CHAR NO-UNDO.
DEF VAR cOption        AS CHAR NO-UNDO.
DEF VAR LL_Work        AS LOG  NO-UNDO.
DEF VAR cHeaderProgram AS CHAR NO-UNDO.
DEF VAR li_entry       AS INT  NO-UNDO.
DEF VAR cFILTER        AS CHAR NO-UNDO.

DEF VAR i AS INT NO-UNDO INIT 0.

DO WITH FRAME MAIN-FRAME:
    DISABLE {&list-2} B_Done b_help.
    ASSIGN LC_STIME:SCREEN-VALUE = STRING(TIME,"hh:mm:ss")
           LC_STIME
           LC_ETIME:SCREEN-VALUE = ""
           LC_ETIME.
          
    F_displ:SCREEN-VALUE = "Generating Printing, please wait...".
    
    FOR EACH ALPSUBS WHERE ALPSUBS.Issued   = ld_fdate 
                       AND ALPSUBS.AgencyNo = 0
                       AND ALPSUBS.PRODUCT  >= "" 
                       AND ALPSUBS.PRODUCT  <= "ZZZ" 
                       AND ALPSUBS.REFERCODE = "POL#" USE-INDEX ALPISSU NO-LOCK,
        EACH SUBFYL WHERE SUBFYL.Sub_Serno   = ALPSUBS.SerialNo 
                      AND SUBFYL.Sub_Type    = "1" NO-LOCK, /* "1" = ENDORSEMENTS*/
        EACH POLCOM   OF ALPSUBS NO-LOCK,
        EACH PRODUCT  OF ALPSUBS NO-LOCK,
        EACH CURRENCY OF ALPSUBS NO-LOCK,
        EACH SMAALP   OF ALPSUBS NO-LOCK:

        IF TRIM(PRODUCT.Print_Program) = "" THEN NEXT.
        
        i = i + 1.
        ASSIGN LC_Program = "insur\" + PRODUCT.Print_Program
               LC_Program = GetProgram(LC_Program, GL_Develop).
        RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER PRODUCT,SUBFYL.Endors_No,SUBFYL.Issued,OUTPUT LC_filter,OUTPUT li_entry).
        
        ASSIGN cFILTER = REPLACE(TRIM(ENTRY(2,LC_Filter,"=")),'"',"").
        IF RETURN-VALUE = "" THEN DO:
            FOR EACH DOCDET WHERE DOCDET.DocType = cFILTER NO-LOCK:
                CREATE T-DOCDET.
                BUFFER-COPY DOCDET TO T-DOCDET
                    ASSIGN T-DOCDET.T-SAR    = PRODUCT.SAR_Code
                           T-DOCDET.T-FILTER = LC_FILTER
                           T-DOCDET.T-ENTRY  = LI_ENTRY
                           T-DOCDET.T-LANG   = POLCOM.Lang.
            END.
        END.
        RUN SetProgressBar(1).
        
        /*IF i = 4 THEN LEAVE.*/
        
    END.

    RUN PrintDocDet.

    ASSIGN LC_ETIME:SCREEN-VALUE = STRING(TIME,"hh:mm:ss")
           LC_ETIME
           F_displ:SCREEN-VALUE = "Printing Completed".
    
    IF i > 0 THEN MESSAGE "Printing Completed" VIEW-AS ALERT-BOX INFORMATION .
             ELSE MESSAGE "No Amendments to Print" VIEW-AS ALERT-BOX INFORMATION .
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar MAIN-WIN 
PROCEDURE SetProgressBar :
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Frame:
   IF iIncrementValue = 0 THEN
      ASSIGN LC_STATUS   = "Wait..."
             PB_NRecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue.
      
   /*IF PB_NRecords MODULO 5 = 0 THEN DO:*/
      LC_STATUS = LC_STATUS + ">".
      DISPLAY LC_STATUS.
      IF LENGTH(LC_STATUS) > 55 THEN 
         LC_STATUS = "".
   /*END.*/
      
END.

END PROCEDURE.

.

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

