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

&SCOPED-DEFINE MODULE           MsgRnw
/*&SCOPED-DEFINE SUB-MODULE       */

&SCOPED-DEFINE MAIN-TABLE       rnwmsg
&SCOPED-DEFINE MAIN-KEY         RNWMSG.RM_FISCAL
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

/*&SCOPED-DEFINE MAIN-VALIDATE  */
/*&SCOPED-DEFINE CAPS-LIST        */
/*&SCOPED-DEFINE RETURN-LIST    */
&SCOPED-DEFINE MAIN-DISPLAY     

{incl\TM-InitX.i}                /* Define/Initialize Template Variables */

/* PARAMETERS DEFINITIONS:                                              */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT  PARAMETER P_Year     AS CHAR NO-UNDO.
 DEF INPUT  PARAMETER P_mnth     AS CHAR NO-UNDO.
 DEF INPUT  PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_Cancel  AS LOG  NO-UNDO.
&ELSE
 DEF VAR P_Year       AS CHAR INIT "03"   NO-UNDO.
 DEF VAR P_Mnth       AS CHAR INIT "2002" NO-UNDO.
 DEF VAR WIN-HANDLE   AS WIDGET-HANDLE    NO-UNDO.
 DEF VAR PL_Cancel    AS LOG              NO-UNDO.
&ENDIF
DEF VAR P_Action     AS CHAR INIT "Edit" NO-UNDO.

DEF VAR FD_TOT      AS DEC EXTENT 10        NO-UNDO.
DEF VAR LL_ACCSS    AS LOG                  NO-UNDO.
DEF VAR LC_EXT      AS CHAR                 NO-UNDO.
DEF VAR LC_FILE     AS CHAR                 NO-UNDO.
DEF VAR DirName     AS CHAR                 NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR                 NO-UNDO.
def var ll_started  as log                  no-undo.
def stream e-stream.

DEF VAR   LC_NAME               AS CHAR          NO-UNDO.
DEF VAR   LC_Delm               AS CHAR init "^" NO-UNDO.
DEF TEMP-TABLE T-RNWMSG LIKE RNWMSG.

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
&Scoped-Define DISPLAYED-OBJECTS FC_HDR F_year F_Month F_displ 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 FC_HDR 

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

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Renewal Letters" 
     VIEW-AS FILL-IN 
     SIZE 26 BY 1.05
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE F_displ AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 64.4 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_Month AS CHARACTER FORMAT "X(10)":U 
     LABEL "Month" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 15.2 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE F_year AS CHARACTER FORMAT "9999":U 
     LABEL "Year" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.8 BY 1.86.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 68.8 BY 5.76.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     FC_HDR AT ROW 1.62 COL 22.4 COLON-ALIGNED NO-LABEL
     F_year AT ROW 3.76 COL 22.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_Month AT ROW 4.91 COL 22.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     F_displ AT ROW 10.76 COL 4.4 COLON-ALIGNED NO-LABEL
     B_HELP AT ROW 12.71 COL 65.6 HELP
          "Help"
     B_Done AT ROW 12.76 COL 16.8 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 12.76 COL 32.8 HELP
          "Abort Update & Exit"
     RECT-158 AT ROW 3.43 COL 3
     RECT-1 AT ROW 12.52 COL 1.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 78.2 BY 14.43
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
         TITLE              = "Renewal Letters"
         COLUMN             = 47.4
         ROW                = 5.95
         HEIGHT             = 14.52
         WIDTH              = 79.2
         MAX-HEIGHT         = 26.62
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 26.62
         VIRTUAL-WIDTH      = 160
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
/* SETTINGS FOR FILL-IN F_Month IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN F_year IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-158 IN FRAME MAIN-FRAME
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
   if ll_started then do:
      LL_Work = no.
      MESSAGE "Sure you want to Stop the Process of Renewal Letters Printing ?"
              VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please Confirm..."
              UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      ll_started = no.
      Enable {&LIST-2}.
      enable b_done B_Cancel.
      RETURN NO-APPLY.
   end.
   else do:
        LL_Work = no.
        MESSAGE "Sure you want to leave without Renewal Letters Printing ?"
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN NO-APPLY.
        APPLY "CLOSE" TO THIS-PROCEDURE.
   end.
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
       IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

        LL_Work = no.
        LC_WORK = "Sure you want to  Print Renewal Letters".
        MESSAGE LC_WORK
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN NO-APPLY.

       RUN REPL-DATA.
       IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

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
  DISPLAY FC_HDR F_year F_Month F_displ 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_HELP B_Done B_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrntBData MAIN-WIN 
PROCEDURE PrntBData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER REP-CODES  FOR CODES.

DEF VAR   LC_Type               AS CHAR          NO-UNDO.
DEF VAR   LC_Program            AS CHAR          NO-UNDO.
DEF VAR   LC_RepName            AS CHAR          NO-UNDO.
DEF VAR   LC_Title              AS CHAR          NO-UNDO.
DEF VAR   LC_Filter             AS CHAR          NO-UNDO.
DEF VAR   lcReport              AS CHAR          NO-UNDO.
def var   LC_TYPELIST           AS CHAR          NO-UNDO.
DEF VAR   LC_DESC               AS CHAR          NO-UNDO.
DEF VAR   LC_REPLST             AS CHAR          NO-UNDO.
def var lc_rplist               as char no-undo.
DEF VAR LI_i                    AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    F_displ:screen-value ="Cleaning Report Data: ".
    
    /*run insur\prod\ALP\printing\CLEANDOCDET.p("ALP-L" + GC_STATION).*/ /*{&REPORT-LETTER}*/
    FOR EACH DOCDET WHERE docdet.DocType BEGINS "ALP-L" + GC_STATION:
        DELETE docdet.
    END.

    FOR EACH T-RNWMSG:
        DELETE T-RNWMSG.
    END.
    for each RNWMSG WHERE RNWMSG.RM_FISCAL = P_YEAR 
                      AND RNWMSG.RM_Month  = P_MNTH
                      and RNWMSG.RM_LtrRef <> "" USE-INDEX RNWLTR  NO-LOCK,
        EACH POLCOM OF rnwmsg NO-LOCK,
        EACH CODES WHERE CODES.TBL_NAME = "_RNW_MSG"
                     AND CODES.CODE     = RNWMSG.RM_STATUS NO-LOCK:
        F_displ:screen-value ="Create Report Data: " + POLCOM.Product + "/" + string(POLCOM.POLICY_NO).
        PROCESS EVENTS.
        IF NOT ll_started THEN RETURN "ERROR".
        lcReport = "INSUR\LETTERS\Ltr-Rep.P". /*"INSUR\prod\ALP\PRINTING\Ltr-Rep.P".*/
        run value (lcReport) (RNWMSG.RM_LtrRef).
        
        IF RETURN-VALUE <> "" THEN NEXT.
        CREATE T-RNWMSG.
        BUFFER-COPY RNWMSG TO T-RNWMSG.
        
    END.
    
    /*RUN INSUR\prod\ALP\PRINTING\TYPExDOCDET.P("ALP-L" + GC_STATION , OUTPUT lc_rplist).*/ /*{&REPORT-LETTER}*/
    FOR EACH DOCDET WHERE DOCDET.DocType BEGINS "ALP-L" + GC_STATION NO-LOCK
    BREAK BY DOCDET.DocType:
        IF FIRST-OF(DOCDET.DocType) THEN DO:
            lc_rplist = lc_rplist + "," + DOCDET.DocType.
        END.
    END.
    lc_rplist = SUBSTR(lc_rplist,2).
    
    do LI_i = 1 to NUM-ENTRIES(lc_rplist):
            LC_WORK = ENTRY(LI_I,lc_rplist).
            ASSIGN LC_Program = getprogram("INSUR\LETTERS\Letters.prl",GL_Develop)
                   LC_RepName = ENTRY(2, LC_WORK, ":")
                   LC_Title   = "Renewal Letters" + 
                                " (" + ENTRY(1, LC_RepName, "-") + ")"
                   LC_Filter  = "DOCDET.DocType = '" + LC_WORK + "'". 
                                                          
            IF GL_DEVELOP THEN
                MESSAGE  LC_Program SKIP
                         LC_RepName SKIP
                         LC_Title  SKIP
                         LC_Filter .

            IF GL_NetWork THEN DO: 
               RUN util\R-Print.w (LC_Program,         /* Library Name */
                                   LC_RepName,         /* Report Name */
                                   LC_Title,
                                   "O",                /* Override Filter */
                                   LC_Filter,          /* Filter */
                                   "",                 /* Parameters */
                                   0).                 /* #Copies */
            END.
    END.
    LL_Work = no.
    MESSAGE "Sure your Printing Ended Normaly?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
            UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "ERROR".
    disable B_CANCEL.
    for each T-RNWMSG USE-INDEX RNWLTR  NO-LOCK,
        EACH POLCOM OF T-rnwmsg NO-LOCK:
        F_displ:screen-value = "Clean Contract Memo Data: " + POLCOM.Product + "/" + string(POLCOM.POLICY_NO).
        PROCESS EVENTS.

        RUN LIB\GETFULL.P("_LETTERS_TYPE",entry(1,T-RNWMSG.RM_LtrRef,"/"),"0",NO, OUTPUT LC_DESC).
        IF RETURN-VALUE = "ERROR" OR LC_DESC = "" THEN LC_DESC = "<<" + RNWMSG.RM_LtrRef + ">>".
        LC_WORK = LC_DESC + " Letter" + ": " + T-RNWMSG.RM_LtrRef + CHR(13).
        LC_REPLST = "".
        RUN Insur\prod\ALP\ErrorData.p (POLCOM.Pol_SerNo,"VL",INPUT-OUTPUT LC_REPLST).
        IF LC_REPLST <> "" AND INDEX(LC_REPLST, LC_WORK) > 0 THEN DO:
            LC_REPLST = REPLACE(LC_REPLST, LC_WORK ,"").
            RUN Insur\prod\ALP\ErrorData.p (POLCOM.Pol_SerNo,"UL",INPUT-OUTPUT LC_REPLST).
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
DEF VAR LI_retry  AS INT INIT 0 NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    disable {&list-2} B_Done.
    ll_started = yes.
    F_displ:screen-value = "Clean Temporary Files".
    RUN PrntBData.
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
    ASSIGN F_Year  = P_Year.
    ASSIGN LI_WORK = int(p_mnth) NO-ERROR.
    IF LI_WORK > 0 AND LI_WORK < 13 THEN 
       ASSIGN F_Month = ENTRY(int(p_mnth),{incl\Months.i}).

    DISPLAY F_Year F_Month {&LIST-2}.
    FIND FIRST RNWMSG WHERE RNWMSG.RM_FISCAL = P_YEAR 
                        AND RNWMSG.RM_Month  = P_MNTH 
                        and RNWMSG.RM_LtrRef <> "" USE-INDEX RNWLTR NO-LOCK NO-ERROR.
    IF NOT AVAILABLE RNWMSG THEN DO:
       MESSAGE "No renewal messages for :" P_MNTH "/" P_YEAR.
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

