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

&SCOPED-DEFINE MODULE           Ext-rnw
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

DEF BUFFER SEMA-CODE FOR CODES.

DEF VAR FD_TOT      AS DEC EXTENT 10        NO-UNDO.
DEF VAR LL_ACCSS    AS LOG                  NO-UNDO.
DEF VAR LC_EXT      AS CHAR                 NO-UNDO.
DEF VAR LC_FILE     AS CHAR                 NO-UNDO.
DEF VAR DirName     AS CHAR                 NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR                 NO-UNDO.
def var ll_started  as log                  no-undo.
DEF VAR LD_STARTD   AS DATE                 NO-UNDO.
DEF VAR LD_CurrentMonth AS DATE NO-UNDO.
DEF VAR LD_NextMonth AS DATE NO-UNDO.

def stream e-stream.
def stream t-stream.

DEF TEMP-TABLE T-POLSTATUS NO-UNDO
    FIELD T-STATUS AS CHAR.

DEF SHARED TEMP-TABLE T-RNWMSG  LIKE RNWMSG.
DEF SHARED TEMP-TABLE T-POLCOM  LIKE POLCOM
    FIELD PolStatus    AS CHAR
    INDEX I-DATE AS PRIMARY STATUS_DATE.
DEF SHARED TEMP-TABLE T-SMAALP    LIKE SMAALP.
DEF SHARED TEMP-TABLE T-ALPDPND   LIKE ALPDPND.
DEF SHARED TEMP-TABLE T-ALPINS    LIKE ALPINS.
DEF SHARED TEMP-TABLE T-ALPINSCVR LIKE ALPINSCVR.
DEF SHARED TEMP-TABLE T-ALPTRM    LIKE ALPTRM.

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
&Scoped-Define DISPLAYED-OBJECTS FC_HDR LD_FDATE LD_TDATE LI_Procss LI_Prm ~
LI_Anv LI_Amd LI_LateR LI_Expired LI_clm LC_STIME LC_eTIME F_displ 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 FC_HDR LD_FDATE LD_TDATE 
&Scoped-define List-5 LI_clm 
&Scoped-define List-6 LI_Procss LI_Prm LI_Anv LI_Amd LI_LateR LI_Expired 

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

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Tentative Extraction of Renewals" 
     VIEW-AS FILL-IN 
     SIZE 45.6 BY 1.05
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

DEFINE VARIABLE LI_Amd AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Anv AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_clm AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Expired AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_LateR AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Prm AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Procss AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.8 BY 1.86.

DEFINE RECTANGLE RECT-158
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 100.8 BY 1.76.

DEFINE RECTANGLE RECT-159
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 100.8 BY 2.71.

DEFINE RECTANGLE RECT-160
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.2 BY 2.71.

DEFINE RECTANGLE RECT-161
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30.2 BY 2.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     FC_HDR AT ROW 1.67 COL 27.6 COLON-ALIGNED NO-LABEL
     LD_FDATE AT ROW 3.76 COL 22.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_TDATE AT ROW 3.76 COL 60.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Procss AT ROW 7.19 COL 2.8 NO-LABEL
     LI_Prm AT ROW 7.19 COL 18.4 COLON-ALIGNED NO-LABEL
     LI_Anv AT ROW 7.19 COL 35.2 COLON-ALIGNED NO-LABEL
     LI_Amd AT ROW 7.19 COL 52.6 COLON-ALIGNED NO-LABEL
     LI_LateR AT ROW 7.19 COL 69.2 COLON-ALIGNED NO-LABEL
     LI_Expired AT ROW 7.19 COL 85.8 COLON-ALIGNED NO-LABEL
     LI_clm AT ROW 10.43 COL 2.6 NO-LABEL
     LC_STIME AT ROW 13.57 COL 1.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_eTIME AT ROW 13.57 COL 16.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     F_displ AT ROW 15.57 COL 13.4 COLON-ALIGNED NO-LABEL
     B_HELP AT ROW 17.24 COL 79.2 HELP
          "Help"
     B_Done AT ROW 17.29 COL 30.4 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 17.29 COL 46.4 HELP
          "Abort Update & Exit"
     RECT-159 AT ROW 5.81 COL 1.6
     RECT-1 AT ROW 17.05 COL 15.2
     RECT-158 AT ROW 3.43 COL 1.6
     RECT-160 AT ROW 9.05 COL 1.4
     RECT-161 AT ROW 12.19 COL 1.8
     "Expired" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 6.29 COL 89.4
          FGCOLOR 1 FONT 4
     "Amendement" VIEW-AS TEXT
          SIZE 13 BY .67 AT ROW 6.29 COL 54.6
          FGCOLOR 1 FONT 4
     "Processed" VIEW-AS TEXT
          SIZE 11 BY .67 AT ROW 9.52 COL 2.8
          FGCOLOR 1 FONT 4
     "Contracts" VIEW-AS TEXT
          SIZE 11 BY .67 AT ROW 5.52 COL 4
          FGCOLOR 4 FONT 4
     "Processed" VIEW-AS TEXT
          SIZE 11 BY .67 AT ROW 6.29 COL 3
          FGCOLOR 1 FONT 4
     "Started" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 12.67 COL 4.4
          FGCOLOR 1 FONT 4
     "Ended" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 12.67 COL 20.8
          FGCOLOR 1 FONT 4
     "Anniversary" VIEW-AS TEXT
          SIZE 12.2 BY .67 AT ROW 6.29 COL 37.4
          FGCOLOR 1 FONT 4
     "Time" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 11.91 COL 4.2
          FGCOLOR 4 FONT 4
     "Receipt" VIEW-AS TEXT
          SIZE 9 BY .67 AT ROW 6.29 COL 21.4
          FGCOLOR 1 FONT 4
     "Late Renewal" VIEW-AS TEXT
          SIZE 14.2 BY .67 AT ROW 6.29 COL 69.8
          FGCOLOR 1 FONT 4
     "Claims" VIEW-AS TEXT
          SIZE 7.6 BY .67 AT ROW 8.76 COL 3.8
          FGCOLOR 4 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 102.2 BY 18.19
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Other Settings: COMPILE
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
         TITLE              = "Tentative Extraction of Renewal"
         COLUMN             = 51.4
         ROW                = 6.1
         HEIGHT             = 18.19
         WIDTH              = 102.2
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
/* SETTINGS FOR FILL-IN LC_eTIME IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_STIME IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_FDATE IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LD_TDATE IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LI_Amd IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LI_Anv IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LI_clm IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 5                                                  */
/* SETTINGS FOR FILL-IN LI_Expired IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LI_LateR IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LI_Prm IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR FILL-IN LI_Procss IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 6                                                  */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-158 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-159 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-160 IN FRAME MAIN-FRAME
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
       if ll_started then do:
          LL_Work = no.
          MESSAGE "Sure you want to Stop the Process of Extracting Data "
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                  TITLE "Please Confirm..."
                  UPDATE LL_Work.
          IF NOT LL_Work THEN RETURN NO-APPLY.
          ASSIGN PL_Cancel = yes. /*terry*/
          
          ll_started = no.
          enable b_done B_Cancel B_HELP.
          RETURN NO-APPLY.
       end.
       else do:
            LL_Work = no.
            MESSAGE "Sure you want to leave without Extracting Data "
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Please Confirm..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN RETURN NO-APPLY.
            ASSIGN PL_Cancel = yes. /*terry*/
            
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
        LC_WORK = "Sure you want to  Extract data".
        MESSAGE LC_WORK
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
        UPDATE LL_Work.
        IF NOT LL_Work THEN RETURN NO-APPLY.

        /* delete temp tables */  
        FOR EACH T-POLCOM:
            DELETE T-POLCOM.
        END.
        FOR EACH T-SMAALP:
            DELETE T-SMAALP.
        END.
        FOR EACH T-ALPDPND:
            DELETE T-ALPDPND.
        END.
        FOR EACH T-ALPINS:
            DELETE T-ALPINS.
        END.
        FOR EACH T-ALPINSCVR:
            DELETE T-ALPINSCVR.
        END.
             
       RUN REPL-DATA.
       assign GD_ISSUDATE = TODAY.
       IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanMsg MAIN-WIN 
PROCEDURE CleanMsg :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*IF SEMA-CODE.ENG_SHORT = "" THEN DO:*/
    FIND FIRST T-RNWMSG WHERE T-RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDATE) - 1,"9999")
                        AND T-RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDATE),"99") NO-LOCK NO-ERROR.
    IF AVAILABLE T-RNWMSG THEN DO:
        ASSIGN LC_IMP_D = DirName + "\RM" + T-RNWMSG.RM_FISCAL + T-RNWMSG.RM_MONTH + ".D".
        OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
        FOR EACH T-RNWMSG WHERE T-RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDATE) - 1,"9999")
                          AND T-RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDATE),"99"):
            EXPORT STREAM e-stream T-RNWMSG.
            DELETE T-RNWMSG.
        END.
        OUTPUT STREAM e-stream CLOSE.
    END.
    FOR EACH T-RNWMSG WHERE T-RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDATE),"9999")
                      AND T-RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDATE),"99"):
        DELETE T-RNWMSG.
    END.
/*END.*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CREAT_MSG MAIN-WIN 
PROCEDURE CREAT_MSG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_SERNO AS INT  NO-UNDO.
DEF INPUT PARAMETER PC_STAT  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_MSG   AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_LREF  AS CHAR NO-UNDO.

    /*RUN insur\prod\ALP\ErrorData.p (Pi_Serno,"UR",INPUT-OUTPUT PC_MSG).*/ /*CREATE POLSPCL*/
    /*IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".*/
    DO TRANSACTION ON ERROR  UNDO, RETURN "ERROR"
                   ON STOP   UNDO, RETURN "ERROR"
                   ON QUIT   UNDO, RETURN "ERROR"
                   ON ENDKEY UNDO, RETURN "ERROR":

        CREATE T-RNWMSG.
        ASSIGN  T-RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDATE),"9999")
                T-RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDATE),"99")
                T-RNWMSG.POL_SERNO    = PI_SERNO
                T-RNWMSG.RM_STATUS    = PC_STAT
                T-RNWMSG.RM_MSG       = PC_MSG
                T-RNWMSG.RM_LtrRef    = PC_LREF
                .
        RELEASE T-RNWMSG.
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpAll MAIN-WIN 
PROCEDURE DumpAll :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LC_IMP_D = DirName + "\TentDump" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".

OUTPUT STREAM t-stream TO VALUE(LC_IMP_D).

EXPORT STREAM t-STREAM DELIMITER " "
                   "Product"       
                   "Policy"     
                   "Inception"     
                   "Expiry"        
                   "PIN"           
                   "End. Inc."  
                   "End. No"     
                   "Next Premium"  
                   "Cur Code"      
                   "Pay Frq"       
                   "Net Frq"       
                   "Ann. Prem."   
                   "Total Prem." 
                   "Status"   
                   "Type".  

FOR EACH T-POLCOM:
    EXPORT STREAM T-stream 
        T-POLCOM.Product 
        T-POLCOM.Policy_No 
        string(T-POLCOM.Inception,"99/99/9999")
        string(T-POLCOM.Expiry,"99/99/9999") 
        T-POLCOM.PIN 
        string(T-POLCOM.EndInception,"99/99/9999") 
        T-POLCOM.Endors_No 
        string(T-POLCOM.Next_Premium,"99/99/9999") 
        T-POLCOM.Cur_Code 
        T-POLCOM.Pay_Frq 
        T-POLCOM.Net_Frq 
        T-POLCOM.Anl_Premium 
        T-POLCOM.Total_Premium
        T-POLCOM.Status_Code 
        T-POLCOM.PolStatus.
       
END.
OUTPUT STREAM T-stream CLOSE.

RETURN "".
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
  DISPLAY FC_HDR LD_FDATE LD_TDATE LI_Procss LI_Prm LI_Anv LI_Amd LI_LateR 
          LI_Expired LI_clm LC_STIME LC_eTIME F_displ 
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
    
    ASSIGN LD_fDATE = PD_Date.
    run lib\Lastday.p (LD_FDATE, output li_work).
    ASSIGN LD_tDATE = date(month(LD_FDATE),li_work,year(LD_FDATE))
           /*LD_NextMonth = date(month(TODAY) + 1,1,year(TODAY))*/ .
    /*IF LD_fDate = LD_NextMonth THEN ASSIGN LD_fDate = 1/1/1900.*/


    ASSIGN LD_NextMonth = TODAY.
    run lib\Lastday.p (LD_NextMonth, output li_work).  /*last day of this month*/
    ASSIGN LD_NextMonth = date(month(LD_NextMonth),li_work,year(LD_NextMonth)) + 1.  /*begining of next month*/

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
DEF VAR LI_retry        AS INT INIT 0 NO-UNDO.
DEF VAR LD_NextPremium  AS DATE NO-UNDO.
DEF VAR LD_NextAnniv    AS DATE NO-UNDO.


DEF VAR i AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    disable {&list-2} B_Done b_help.
    ll_started = yes.
    F_displ:screen-value = "Clean Messages".
    RUN CleanMsg.
    assign LC_STIME:screen-value = string(time,"hh:mm:ss")
           LC_STIME
           LC_ETIME:screen-value = ""
           LC_ETIME
           li_procss = 0
           li_prm    = 0
           li_anv    = 0
           li_amd    = 0
           li_later  = 0
           li_expired = 0
           li_clm    = 0.
    F_displ:screen-value = "Start Extraction".
    assign GD_ISSUDATE = LD_FDATE /*MAX(TODAY,LD_FDATE)*/.
    IF LD_fDate = LD_NextMonth THEN ASSIGN LD_fDate = 1/1/1900.
    FOR EACH PRODUCT WHERE /* product.product = "kex" AND */ product.alproduct NO-LOCK,
        EACH T-POLSTATUS NO-LOCK,
        EACH POLCOM WHERE POLCOM.PRODUCT       = PRODUCT.PRODUCT
                      AND polcom.rec_type      = "1"
                      AND POLCOM.STATUS_CODE   = T-POLSTATUS.T-STATUS
                      /* AND POLCOM.Next_Premium >= Ld_Fdate  */
                      AND POLCOM.Next_Premium <= Ld_Tdate
                   USE-INDEX renewal NO-LOCK,
        EACH CURRENCY OF polcom NO-LOCK,
        EACH SMAALP OF POLCOM NO-LOCK:
        
        /********************************
        LD_NextAnniv = POLCOM.Expiry.
        REPEAT WHILE LD_NextAnniv >= POLCOM.NEXT_PREMIUM:
            RUN lib\SubMth.p (INPUT-OUTPUT LD_NextAnniv, 12).
        END.
        RUN lib\AddMth.p (INPUT-OUTPUT LD_NextAnniv, 12).

        IF NOT(LD_NextAnniv >= Ld_Fdate AND LD_NextAnniv <= Ld_Tdate) THEN DO: 
            ASSIGN LD_NextPremium = POLCOM.Next_Premium
                   LI_Work        = INT(ENTRY(LOOKUP(POLCOM.Pay_Frq,"Y,H,Q,M"),"12,6,3,1")).
            
            REPEAT WHILE LD_NextPremium < Ld_Tdate:
                RUN lib\AddMth.p (INPUT-OUTPUT LD_NextPremium, LI_Work).
            END.
            IF NOT(LD_NextPremium >= Ld_Fdate AND LD_NextPremium <= Ld_Tdate) THEN NEXT.
        END.
       ***************************************/
        
        i = i + 1.
        /*MESSAGE i.*/
        IF MONTH(POLCOM.EXPIRY) <> MONTH(Ld_Tdate) THEN NEXT.

        CREATE T-POLCOM.
        BUFFER-COPY POLCOM TO T-POLCOM
            ASSIGN T-POLCOM.STATUS_DATE = Ld_Tdate.
        
        CREATE T-SMAALP.
        BUFFER-COPY SMAALP TO T-SMAALP.

        FOR EACH ALPDPND WHERE ALPDPND.Pol_SerNo = POLCOM.POL_SERNO NO-LOCK:
            CREATE T-ALPDPND.
            BUFFER-COPY ALPDPND TO T-ALPDPND.
        END.
        FOR EACH ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.POL_SERNO NO-LOCK:
            CREATE T-ALPINS.
            BUFFER-COPY ALPINS TO T-ALPINS.
        END.
        FOR EACH ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.POL_SERNO NO-LOCK:
            CREATE T-ALPINSCVR.
            BUFFER-COPY ALPINSCVR TO T-ALPINSCVR.
        END.
    
        FOR EACH AlpTrm WHERE AlpTrm.pol_serno = Polcom.pol_serno NO-LOCK:
            CREATE T-alpTrm.
            BUFFER-COPY AlpTrm TO T-AlpTrm.
        END.

        PROCESS EVENTS.
        IF NOT ll_started THEN DO:
           F_displ:screen-value = "Process Ended By User request".
           assign LC_ETIME:screen-value = string(time,"hh:mm:ss")
                  LC_ETIME.
           RETURN "ERROR".
        END.
        LC_WORK = T-polcom.product + "/" + string(T-polcom.policy_no).
        F_displ:screen-value = "Extraction of Contract " + LC_WORK.
        
        RUN RNW_DATA (T-POLCOM.POL_SERNO).
        ASSIGN T-POLCOM.next_Premium = POLCOM.next_Premium.
        DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
        /*IF gl_develop AND i = 50 THEN LEAVE.*/  /*for testing*/
    
    END.
    
    RUN SaveFiles.
    
    assign LC_ETIME:screen-value = string(time,"hh:mm:ss")
           LC_ETIME.
    F_displ:screen-value = "Normal end of Process".

    MESSAGE "Normal end of Process".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE rnw_data MAIN-WIN 
PROCEDURE rnw_data :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_SERNO    AS INT NO-UNDO.

DEF BUFFER B-POLCOM FOR T-POLCOM.
DEF BUFFER B-SMAALP FOR T-SMAALP.
/*DEF BUFFER U-POLCOM FOR T-POLCOM.*/
DEF BUFFER U-POLCOM FOR POLCOM.

DEF VAR LC_TYPE AS CHAR NO-UNDO.
DEF VAR LI_AMD_NO AS INT NO-UNDO INIT 0.
DEF VAR LI_NEW_NO AS INT NO-UNDO INIT 0.
DEF VAR LI_pno AS INT NO-UNDO.
DEF VAR LD_IDATE AS DATE NO-UNDO.
DEF VAR LC_MSG AS CHAR NO-UNDO.
    
    RNW_ONE:
    REPEAT TRANSACTION ON ERROR  UNDO RNW_ONE, RETURN "ERROR 1"
           ON STOP   UNDO RNW_ONE, RETURN "ERROR 2"
           ON QUIT   UNDO RNW_ONE, RETURN "ERROR 3"
           ON ENDKEY UNDO RNW_ONE, RETURN "ERROR 4":
          /***/

          FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
          IF NOT AVAILABLE B-POLCOM THEN LEAVE.

          IF B-POLCOM.next_Premium > Ld_TDate THEN LEAVE.

          FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = B-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
          IF NOT AVAILABLE B-SMAALP THEN LEAVE.

          LI_AMD_NO = 0.
          IF T-POLCOM.STATUS_CODE = "A" THEN do:
             FIND U-POLCOM WHERE U-POLCOM.REC_TYPE       = "0"
                             AND U-POLCOM.PRODUCT        = T-POLCOM.PRODUCT
                             AND U-POLCOM.POLICY_NO      = T-POLCOM.POLICY_NO /*(90000000 + T-POLCOM.POLICY_NO) */
                             NO-LOCK NO-ERROR.
             IF NOT AVAILABLE U-POLCOM THEN DO:
                RUN CREAT_MSG(T-POLCOM.POL_SERNO,"E","Proposal not found-1","").
                LEAVE.
             END.
             
             IF U-POLCOM.ENDINCEPTION < T-POLCOM.next_Premium THEN DO:
                RUN CREAT_MSG(T-POLCOM.POL_SERNO,"T",string(U-POLCOM.ENDINCEPTION,"99/99/9999"),"").
                LEAVE.
             END.
             ELSE DO:
                  IF U-POLCOM.ENDINCEPTION = T-POLCOM.next_Premium THEN DO:
                     IF U-POLCOM.STATUS_CODE <> "F" THEN DO:      /*pending Amd*/
                        RUN CREAT_MSG(T-POLCOM.POL_SERNO,"T",string(U-POLCOM.ENDINCEPTION,"99/99/9999"),"").
                        LEAVE.
                     END.
                     ELSE LI_AMD_NO = U-POLCOM.POL_SERNO.
                  END.
             END.
          END.

          IF T-POLCOM.next_Premium = T-POLCOM.EXPIRY THEN DO:
             LI_Expired = LI_Expired + 1.
             LI_Procss = LI_Procss + 1.
             RUN set_expired(BUFFER T-POLCOM).
             RUN CREAT_MSG(T-POLCOM.POL_SERNO,"X",string(T-POLCOM.EXPIRY,"99/99/9999"),"").
             LEAVE.
          END.
          
          IF T-POLCOM.next_Premium < Ld_Fdate THEN DO:
             RUN CREAT_MSG(T-POLCOM.POL_SERNO,"L",string(T-POLCOM.next_Premium,"99/99/9999"),"").
             LI_LateR = LI_LateR + 1.
             LI_Procss = LI_Procss + 1.
          END.

          ASSIGN Li_pno  = -1
                 LC_TYPE = "3".
            
          /*  Case Amendment and anniversary  */.
          IF LI_AMD_NO <> 0 THEN DO:
              FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = LI_AMD_NO NO-LOCK NO-ERROR.
              IF NOT AVAILABLE B-POLCOM THEN DO:
                  RUN CREAT_MSG(B-POLCOM.POL_SERNO,"E","Proposal not found-2","").
                  LEAVE.
              END.
           
              ASSIGN B-POLCOM.POLSTATUS = "Amendment".
              
              ASSIGN LD_IDATE = B-POLCOM.ENDINCEPTION
                     LC_TYPE  = "1".
              run set_pol_next (buffer b-polcom,"END").
           
              RUN INSUR\prod\ALP\Renewal\TentALPRPLPOL.P(LI_AMD_NO).
              IF RETURN-VALUE <> "" THEN do:
                  RUN CREAT_MSG(LI_AMD_NO,"E","Amendment Issuance","").
                  RETURN RETURN-VALUE.
              END.

              RUN CREAT_MSG(LI_AMD_NO,"A",STRING(LD_IDATE,"99/99/9999"),"").
              PI_SERNO = LI_AMD_NO.
              LI_Amd = LI_Amd + 1.
              LI_Procss = LI_Procss + 1.
              li_pno = 0.
          END.
    
          IF b-POLCOM.next_Premium = b-POLCOM.EXPIRY THEN DO:
             ASSIGN B-POLCOM.POLSTATUS = "Expired".
             RUN CREAT_MSG(b-POLCOM.POL_SERNO,"Z", string(b-POLCOM.next_Premium,"99/99/9999"),"").
          END.
        
          ASSIGN LC_TYPE = (IF LI_AMD_NO = 0 THEN "3" ELSE LC_type).

          /*  Case NO Amendment and NO anniversary  */
          IF LI_AMD_NO = 0 THEN do:
             ASSIGN B-POLCOM.POLSTATUS = "Receipt"
             LI_Prm = LI_Prm + 1.
             LI_Procss = LI_Procss + 1.
             /*run set_pol_next (buffer b-polcom,"RNW").*/
          END.

          /*  Case NO Amendment and anniversary  */
          IF LI_AMD_NO = 0 AND MONTH(B-POLCOM.NEXT_Premium) = MONTH(B-POLCOM.FIRSTINCEPTION) THEN DO:
             /*IF LI_AMD_NO = 0 AND MONTH(B-POLCOM.NEXT_Premium) = MONTH(B-POLCOM.INCEPTION) THEN DO:*/
              ASSIGN B-POLCOM.POLSTATUS = "Anniversary".
              RUN INSUR\PROD\ALP\Renewal\TentImage.p(B-polcom.pol_serno,"R").
              IF RETURN-VALUE <> "" THEN do:
                 RUN CREAT_MSG(LI_AMD_NO,"E","Anniversary Issuance","").
                 RETURN RETURN-VALUE.
              end.
          
              ASSIGN LC_TYPE = "3" /*"2"*/
                     PI_SERNO = B-polcom.pol_serno 
                     li_pno = 0
                     LI_Anv = LI_Anv + 1.
                     LI_Procss = LI_Procss + 1.
          END.

          /*  Case NO Amendment and NO anniversary  */
          IF LI_AMD_NO = 0 THEN do:
             /*ASSIGN B-POLCOM.POLSTATUS = "Receipt"
             LI_Prm = LI_Prm + 1.
             LI_Procss = LI_Procss + 1.*/
             run set_pol_next (buffer b-polcom,"RNW").
          END.
          

          IF LI_PNO < 0 THEN DO:
              FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = B-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
              LI_PNO = (IF AVAILABLE B-SMAALP THEN B-SMAALP.Prem_no + 1 ELSE 0).
          END.
          
          /*RUN INSUR\prod\ALP\Renewal\Dev\TentReceipt.p (PI_SERNO,li_pno,lc_type,LD_Tdate, OUTPUT LC_MSG). 
          IF RETURN-VALUE <> "" THEN do:
            RUN CREAT_MSG(PI_AMD_NO,"E","Premium Issuance - " + RETURN-VALUE,"").
            RETURN RETURN-VALUE.
          end.*/
          
          IF LC_msg <> "" THEN do:
              RUN CREAT_MSG(LI_AMD_NO,"W",LC_MSG,"").
          END.
          assign li_pno = -1
                 LI_AMD_NO = 0.
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFiles MAIN-WIN 
PROCEDURE SaveFiles :
DO WITH FRAME MAIN-FRAME:

    RUN DumpAll.
    IF RETURN-VALUE = "" THEN MESSAGE "Dump file was created under" SKIP
                                       DirName.
    
    
    /* POLCOM */
    ASSIGN LC_IMP_D = DirName + "\POL" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
       FOR EACH T-POLCOM NO-LOCK,
           EACH T-SMAALP OF T-POLCOM NO-LOCK:
        EXPORT STREAM e-stream T-POLCOM.
    END.
    OUTPUT STREAM e-stream CLOSE.

    /* SMAALP */
    ASSIGN LC_IMP_D = DirName + "\SMA" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
       FOR EACH T-POLCOM NO-LOCK,
           EACH T-SMAALP OF T-POLCOM NO-LOCK:
        EXPORT STREAM e-stream T-SMAALP.
    END.
    OUTPUT STREAM e-stream CLOSE.

    /* ALPDPND */
    ASSIGN LC_IMP_D = DirName + "\DPND" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
       FOR EACH T-POLCOM NO-LOCK,
           EACH T-ALPDPND WHERE T-ALPDPND.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK:
                        IF t-ALPDPND.Pol_SerNo = 44517 THEN MESSAGE t-ALPDPND.Dp_Age t-ALPDPND.Dp_Schooling.
        EXPORT STREAM e-stream T-ALPDPND.
    END.
    OUTPUT STREAM e-stream CLOSE.

     /* ALPINS */
    ASSIGN LC_IMP_D = DirName + "\INS" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
       FOR EACH T-POLCOM NO-LOCK,
           EACH T-ALPINS WHERE T-ALPINS.POL_SERNO = T-POLCOM.POL_SERNO NO-LOCK:
        EXPORT STREAM e-stream T-ALPINS.
    END.
    OUTPUT STREAM e-stream CLOSE.

     /* ALPINSCVR */
    ASSIGN LC_IMP_D = DirName + "\INSCVR" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
       FOR EACH T-POLCOM NO-LOCK,
           EACH T-ALPINSCVR WHERE T-ALPINSCVR.POL_SERNO = T-POLCOM.POL_SERNO  NO-LOCK:
        EXPORT STREAM e-stream T-ALPINSCVR.
    END.
    OUTPUT STREAM e-stream CLOSE.
   
    /* rnwmsg */
    ASSIGN LC_IMP_D = DirName + "\RM" + STRING(YEAR(LD_tDATE),"9999") + STRING(MONTH(LD_tDATE),"99") + ".D".
    OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
    FOR EACH T-RNWMSG WHERE T-RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDATE) /* - 1*/ ,"9999") /*??? */
                        AND T-RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDATE),"99") NO-LOCK:
        EXPORT STREAM e-stream T-RNWMSG.
    END.
    OUTPUT STREAM e-stream CLOSE.



  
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

    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
    IF RETURN-VALUE <> "" THEN DO :
        PL_Cancel = YES.
        return "error".
    END.
    ASSIGN DirName  = LC_IMP_D + "\renewal\ALP".
     
    run get_dates.
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE RETURN-VALUE.
       return "error".
    END.

    DISPLAY {&LIST-2} {&LIST-3}.
        
    CREATE T-POLSTATUS.
    ASSIGN T-STATUS = "I".
    CREATE T-POLSTATUS.
    ASSIGN T-STATUS = "A".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE set_expired MAIN-WIN 
PROCEDURE set_expired :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF     PARAMETER BUFFER B-POLCOM FOR T-POLCOM.

DEF BUFFER U-POLCOM FOR T-POLCOM.
DEF BUFFER B-SMAALP FOR T-SMAALP.
DEF VAR LI_retry    AS INT INIT 0 NO-UNDO.

    EXPIRY-POL:
    DO TRANSACTION
           ON ERROR  UNDO, RETURN "ERROR"
           ON ENDKEY UNDO, RETURN "ERROR"
           ON STOP   UNDO, RETURN "ERROR"
           ON QUIT   UNDO, RETURN "ERROR":
        IF RETRY THEN DO:
           li_retry = li_retry + 1.
           if li_retry > 100 then do:
              UNDO EXPIRY-POL, return "Could not Update Records, at least one record locked".
           end.
        END.
       FIND U-POLCOM WHERE U-POLCOM.POL_SERNO = B-POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE U-POLCOM THEN DO:
          IF LOCKED U-POLCOM THEN UNDO, RETRY.
                             ELSE UNDO, RETURN "ERROR".
       END.
       FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = B-POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-SMAALP THEN DO:
          IF LOCKED B-SMAALP THEN UNDO, RETRY.
                             ELSE UNDO, RETURN "ERROR".
          END.
       ASSIGN B-SMAALP.Lstupd         = TODAY.

       ASSIGN U-POLCOM.STATUS_CODE = "X".
              /*U-POLCOM.STATUS_DATE = B-POLCOM.EXPIRY.*/
    END.
RETURN "".    

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE set_pol_next MAIN-WIN 
PROCEDURE set_pol_next :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF       PARAMETER BUFFER B-POLCOM FOR T-POLCOM.
DEF INPUT PARAMETER        PC_MODE  AS  CHAR    NO-UNDO.
DEF BUFFER U-POLCOM FOR T-POLCOM.
DEF BUFFER b-smaalp FOR T-smaalp.
def var ld_date as date no-undo.
DEF VAR LI_I AS INT NO-UNDO.
DEF VAR LI_retry    AS INT INIT 0 NO-UNDO.

    NEXT-POL:
    DO TRANSACTION
           ON ERROR  UNDO, RETURN "ERROR"
           ON ENDKEY UNDO, RETURN "ERROR"
           ON STOP   UNDO, RETURN "ERROR"
           ON QUIT   UNDO, RETURN "ERROR":
        IF RETRY THEN DO:
           li_retry = li_retry + 1.
           if li_retry > 100 then do:
              UNDO NEXT-POL, return "Could not Update Records, at least one record locked".
           end.
        END.
       FIND U-POLCOM WHERE U-POLCOM.POL_SERNO = B-POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE U-POLCOM THEN DO:
          IF LOCKED U-POLCOM THEN UNDO, RETRY.
                             ELSE UNDO, RETURN "ERROR".
       END.
       FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = B-POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-SMAALP THEN DO:
          IF LOCKED B-SMAALP THEN UNDO, RETRY.
                             ELSE UNDO, RETURN "ERROR".
       END.
       B-SMAALP.Lstupd         = TODAY.
       /*run INSUR\prod\ALP\getnewendno.P (PRODUCT.PolGenerator, PC_MODE, output U-POLCOM.endors_no).*/
       
       IF PC_MODE = "RNW" THEN DO:
            ASSIGN U-POLCOM.endInception = B-POLCOM.Next_Premium.
            IF B-SMAALP.Pol_year = 1 then ld_date = B-POLCOM.FirstINCEPTION.
            ELSE 
              ld_date = GetNewDate (B-POLCOM.Cur_Code,B-POLCOM.FirstINCEPTION, STRING(B-SMAALP.Pol_year - 1) + "Y",NO,NO,NO).
    
            LI_I = 1.
            repeat:
                   U-POLCOM.Next_Premium = GetNewDate (B-POLCOM.Cur_Code,ld_date,STRING(LI_I) + B-POLCOM.Pay_Frq ,NO,NO,NO).
                   IF U-POLCOM.Next_Premium > U-POLCOM.endInception THEN LEAVE.
                   LI_I = LI_I + 1.
           END.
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

