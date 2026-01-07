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
{INCL\DQ-LOOKUP.I}
{TheCompanyName.I}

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

&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"


DEF VAR LC_lang     AS CHAR NO-UNDO.
DEF VAR FD_TOT      AS DEC EXTENT 10        NO-UNDO.
DEF VAR LL_ACCSS    AS LOG                  NO-UNDO.
DEF VAR LC_EXT      AS CHAR                 NO-UNDO.
DEF VAR LC_FILE     AS CHAR                 NO-UNDO.
DEF VAR DirName     AS CHAR                 NO-UNDO.
DEF VAR LC_IMP_D    AS CHAR                 NO-UNDO.
def var ll_started  as log                  no-undo.
DEF VAR LD_STARTD   AS DATE                 NO-UNDO.
DEF VAR LD_CyDate   AS DATE                 NO-UNDO.
DEF VAR LD_CurRate  AS DEC                  NO-UNDO.
DEF VAR LI_EndNo    AS INT                  NO-UNDO.
DEF VAR LC_PAIDUP   AS CHAR                 NO-UNDO.

DEF VAR LD_CurrentMonth AS DATE NO-UNDO.
DEF VAR LD_AnnDate              AS DATE NO-UNDO.
DEF VAR LDG_TODAY AS DATE NO-UNDO.
def stream e-stream.

DEF TEMP-TABLE T-POLSTATUS NO-UNDO
    FIELD T-STATUS AS CHAR.

DEF TEMP-TABLE TT-PROD NO-UNDO
    FIELD prod  AS CHAR
    FIELD str   AS INT
    FIELD edu   AS LOG 
    INDEX prod prod str.

{INSUR\prod\alp\transactions\ALPTRN.I "NEW"}
{incl\GetNewDate.i}
{INCL\GETPROG.I}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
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

DEFINE VARIABLE FC_HDR AS CHARACTER FORMAT "X(256)":U INITIAL "Extraction of Renewal" 
     VIEW-AS FILL-IN 
     SIZE 32.6 BY 1.05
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
     FC_HDR AT ROW 1.67 COL 34.2 COLON-ALIGNED NO-LABEL
     LD_FDATE AT ROW 3.76 COL 22.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_TDATE AT ROW 3.76 COL 60.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Procss AT ROW 7.19 COL 2.8 NO-LABEL
     LI_Prm AT ROW 7.19 COL 17.4 COLON-ALIGNED NO-LABEL
     LI_Anv AT ROW 7.19 COL 34.4 COLON-ALIGNED NO-LABEL
     LI_Amd AT ROW 7.19 COL 51.8 COLON-ALIGNED NO-LABEL
     LI_LateR AT ROW 7.19 COL 68.4 COLON-ALIGNED NO-LABEL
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
     "Late Renewal" VIEW-AS TEXT
          SIZE 14.2 BY .67 AT ROW 6.38 COL 69.8
          FGCOLOR 1 FONT 4
     "Claims" VIEW-AS TEXT
          SIZE 7.6 BY .67 AT ROW 8.76 COL 3.8
          FGCOLOR 4 FONT 4
     "Amendement" VIEW-AS TEXT
          SIZE 13 BY .67 AT ROW 6.29 COL 53.8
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
     "Time" VIEW-AS TEXT
          SIZE 5.8 BY .67 AT ROW 11.91 COL 4.2
          FGCOLOR 4 FONT 4
     "Ended" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 12.67 COL 20.8
          FGCOLOR 1 FONT 4
     "Started" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 12.67 COL 4.4
          FGCOLOR 1 FONT 4
     "Expired" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 6.29 COL 89.4
          FGCOLOR 1 FONT 4
     "Receipt" VIEW-AS TEXT
          SIZE 9 BY .67 AT ROW 6.29 COL 20.4
          FGCOLOR 1 FONT 4
     "Anniversary" VIEW-AS TEXT
          SIZE 12.2 BY .67 AT ROW 6.29 COL 36.6
          FGCOLOR 1 FONT 4
     RECT-160 AT ROW 9.05 COL 1.4
     RECT-159 AT ROW 5.81 COL 1.6
     RECT-161 AT ROW 12.19 COL 1.8
     RECT-158 AT ROW 3.43 COL 1.6
     RECT-1 AT ROW 17.05 COL 15.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 102.2 BY 18.14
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
         TITLE              = "Extraction of Renewal"
         COLUMN             = 97.6
         ROW                = 7.86
         HEIGHT             = 18.14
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
   FRAME-NAME                                                           */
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
IF SEMA-CODE.ENG_SHORT = "" THEN DO:
    FIND FIRST RNWMSG WHERE RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDATE) - 1,"9999")
                        AND RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDATE),"99") NO-LOCK NO-ERROR.
    IF AVAILABLE RNWMSG THEN DO:
        ASSIGN LC_IMP_D = DirName + "\RM" + RNWMSG.RM_FISCAL + RNWMSG.RM_MONTH + ".D".
        OUTPUT STREAM e-stream TO VALUE(LC_IMP_D).
        FOR EACH RNWMSG WHERE RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDATE) - 1,"9999")
                          AND RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDATE),"99"):
            EXPORT STREAM e-stream RNWMSG.
            DELETE RNWMSG.
        END.
        OUTPUT STREAM e-stream CLOSE.
    END.
    FOR EACH RNWMSG WHERE RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDATE),"9999")
                      AND RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDATE),"99"):
        DELETE RNWMSG.
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateLetter MAIN-WIN 
PROCEDURE CreateLetter :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF        PARAMETER BUFFER B-POLCOM FOR POLCOM.
DEF INPUT  PARAMETER PC_TYPE   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_LtrRef AS CHAR NO-UNDO.
DEF VAR LC_ACCKEY              AS CHAR NO-UNDO. 
DEF VAR LD_DATE                AS DATE NO-UNDO.
DEF VAR LC_type                AS CHAR NO-UNDO.
DEF VAR LC_Prd                 AS CHAR NO-UNDO.
DEF VAR LI_SEQ                 AS INT  NO-UNDO. 
DEF VAR LC_SPType              AS CHAR NO-UNDO. 
DEF VAR LD_SOP                 AS DEC  NO-UNDO.
DEF VAR LD_CASHVALUE           AS DEC  NO-UNDO.
DEF VAR LD_AVAILABLE           AS DEC  NO-UNDO. 
DEF VAR LC_detail              AS CHAR NO-UNDO.

CASE PC_TYPE:
    /* Ammendment Letter */
    WHEN "AL" THEN ASSIGN LC_WORK = ("PC_REFCODE" + {&LETTER-EQUAL-DLM} + STRING(B-POLCOM.Endors_No) + {&LETTER-SEPAR-DLM} +
                                    "PC_SERNO"   + {&LETTER-EQUAL-DLM} + STRING(B-POLCOM.EndInception)).
    /* case of Anniversary: Statement of Account letter */
    WHEN "SP" THEN DO: 
        ASSIGN LC_ACCKEY = TRIM(B-POLCOM.PRODUCT) + "/" + TRIM(STRING(B-POLCOM.POLICY_NO)) + "/"
               LD_DATE   = LD_AnnDate /*B-POLCOM.NEXT_Premium*/
               LC_type   = "4" /*"0"*/.

        /* get unitlink plan */
        RUN INSUR\PROD\GETFLEETPRD.P (BUFFER b-POLCOM, OUTPUT LC_PRD, OUTPUT LI_SEQ).
        IF RETURN-VALUE <> "" THEN UNDO ,RETURN "Could not find U/W Strategy".
    
        RUN INSUR\PROD\ALPGETSTR.P (LC_PRD,LI_SEQ,"UnitLnkPlan",b-POLCOM.cur_code,output LC_work).
        ASSIGN LC_SPType = (IF LC_WORK = "yes" OR LC_WORK = "TRUE" THEN "Linked" ELSE "NotLinked" ).

        /* get SOP */

        RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (B-POLCOM.POL_SERNO,LC_ACCKEY, LC_type, ld_date, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).
        IF RETURN-VALUE <> "" THEN MESSAGE RETURN-VALUE.

        IF LD_CASHVALUE > 0 THEN DO:
            ASSIGN LC_detail = "SP-TYPE="  + LC_SPType + 
                               "|SP-DATE=" + STRING(Ld_date,"99/99/9999") + 
                               "|SP-SOP="  + STRING(LD_SOP,"->>>,>>>,>>>,>>9.99") + 
                               "|SP-Cash=" + STRING(LD_CASHVALUE,"->>>,>>>,>>>,>>9.99").
    
            RUN insur\prod\alp\transactions\Pre-Genltr.p(B-POLCOM.POL_SERNO,"SP",Ld_date,INPUT-OUTPUT LC_detail).
            IF RETURN-VALUE <> "" THEN RETURN "error".
        END.
    END.
    OTHERWISE RETURN "".
END CASE.

ASSIGN LC_lang = "2".  /* B-POLCOM.Lang*/
IF PC_TYPE = "SP" AND LD_CASHVALUE <= 0  THEN RETURN "".

RUN INSUR\LETTERS\CREATELETTER.P(PC_TYPE + "," + LC_Lang, BUFFER B-POLCOM, LC_detail, YES, OUTPUT PC_LtrRef).
IF RETURN-VALUE <> "" THEN RETURN "ERROR-LETTER".

RETURN "".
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

    /*RUN insur\prod\ALP\ErrorData.p (Pi_Serno,"UR",INPUT-OUTPUT PC_MSG).
    IF RETURN-VALUE <> "" THEN do:
       IF gl_develop THEN MESSAGE RETURN-VALUE.
       RETURN "ERROR".
    END.*/

    DO TRANSACTION ON ERROR  UNDO, RETURN "ERROR"
                   ON STOP   UNDO, RETURN "ERROR"
                   ON QUIT   UNDO, RETURN "ERROR"
                   ON ENDKEY UNDO, RETURN "ERROR":

        CREATE RNWMSG.
        ASSIGN  RNWMSG.RM_FISCAL    = STRING(YEAR(GD_ISSUDATE),"9999") /*STRING(YEAR(LD_TDATE),"9999")*/
                RNWMSG.RM_MONTH     = STRING(MONTH(GD_ISSUDATE),"99") /*STRING(MONTH(LD_TDATE),"99")*/
                RNWMSG.POL_SERNO    = PI_SERNO
                RNWMSG.RM_STATUS    = PC_STAT
                RNWMSG.RM_MSG       = PC_MSG
                RNWMSG.RM_LtrRef    = PC_LREF
                .
        RELEASE RNWMSG.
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
    RUN SEMA-FYL ("0","").
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    /*
    ASSIGN LD_FDATE = date(INT(ENTRY(1,SEMA-CODE.ENG_FULL,"/")), 1, INT(ENTRY(2,SEMA-CODE.ENG_FULL,"/"))).
    run lib\Lastday.p (LD_FDATE, output li_work).
    ASSIGN LD_fDATE = date(month(LD_FDATE),li_work,year(LD_FDATE)) + 1.
    */
    ASSIGN LD_FDATE = PD_DATE.
    run lib\Lastday.p (LD_FDATE, output li_work).
    ASSIGN LD_tDATE = date(month(LD_FDATE),li_work,year(LD_FDATE)).
    /*
    ASSIGN LD_CurrentMonth  = DATE(MONTH(TODAY),1,YEAR(TODAY)).
    RUN lib\Lastday.p (LD_CurrentMonth, output li_work).
    ASSIGN LD_CurrentMonth  = DATE(MONTH(LD_CurrentMonth),li_work,YEAR(LD_CurrentMonth)) + 1.
    RUN lib\Lastday.p (LD_CurrentMonth, output li_work).
    ASSIGN LD_CurrentMonth  = DATE(MONTH(LD_CurrentMonth),li_work,YEAR(LD_CurrentMonth)).

    IF Ld_Tdate < LD_CurrentMonth  THEN ASSIGN Ld_Tdate = LD_CurrentMonth.
    */
    LI_WORK = INT(SEMA-CODE.ARB_SHORT).
    REPEAT:
        ASSIGN LD_STARTD = date(INT(ENTRY(1,SEMA-CODE.ENG_FULL,"/")), LI_WORK, INT(ENTRY(2,SEMA-CODE.ENG_FULL,"/"))) NO-ERROR.
        IF LD_STARTD <> ? THEN LEAVE.
        LI_WORK = LI_WORK - 1.
        IF LI_WORK <= 0 THEN LEAVE.
    END.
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
DEF VAR LD_DATE AS DATE NO-UNDO.
DEF VAR Lc_FleetMain  AS CHAR NO-UNDO.
DEF VAR Li_FleetStrNo AS INT NO-UNDO.
DEF VAR LC_edu        AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR Li_CtrlMonth    AS INT      NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    disable {&list-2} B_Done b_help.
    ll_started = yes.
    F_displ:screen-value = "Clean Messages".
    RUN CleanMsg.
    assign LC_STIME:screen-value = string(time,"hh:mm:ss")
           LC_STIME
           LC_ETIME:screen-value = ""
           LC_ETIME.
    F_displ:screen-value = "Start Extraction".
    /* RUN fill_ProdList.*/
    assign GD_ISSUDATE = LD_FDATE /*MAX(TODAY,LD_FDATE)*/.
    FOR EACH PRODUCT WHERE product.alproduct /*AND product.product = "KMP"*/  NO-LOCK,
        EACH T-POLSTATUS NO-LOCK,
        EACH POLCOM WHERE POLCOM.PRODUCT       = PRODUCT.PRODUCT
                      AND polcom.rec_type      = "1"
                      AND POLCOM.STATUS_CODE   = T-POLSTATUS.T-STATUS
                      /*AND POLCOM.POLICY_NO     = 72704*/
                      AND POLCOM.Next_Premium <= Ld_Tdate
                      USE-INDEX renewal NO-LOCK,
        EACH CURRENCY OF polcom NO-LOCK,
        EACH SMAALP OF POLCOM NO-LOCK:
        /*IF DQ-lookup("Paid-Up",SMAALP.Wrn_Detail ,"N", "=|") = "Y" THEN NEXT.*/
        
        /*R.S*/
        FIND TT-Prod WHERE TT-prod.prod = product.product
                       AND TT-prod.str =  polcom.str_no NO-LOCK NO-ERROR.
        IF NOT AVAIL TT-Prod  THEN DO:
             RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT Lc_FleetMain,OUTPUT Li_FleetStrNo).                
             IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.                                                        
             RUN INSUR\PROD\ALPGETSTR.P (Lc_FleetMain,Li_FleetStrNo,"EducationPlan",POLCOM.CUR_CODE,output LC_edu). 
             IF RETURN-VALUE <> "" THEN LC_edu = "NO".                                                              
             CREATE TT-Prod.
             ASSIGN TT-prod.prod = product.product 
                    TT-prod.str  = polcom.str_no
                    TT-prod.edu  = LOGICAL(LC_edu).
        END.

        i = i + 1.
        PROCESS EVENTS.
        IF NOT ll_started THEN DO:
           F_displ:screen-value = "Process Ended By User request".
           assign LC_ETIME:screen-value = string(time,"hh:mm:ss")
                  LC_ETIME.
           RETURN "ERROR".
        END.
        LC_WORK = polcom.product + "/" + string(polcom.policy_no).
        F_displ:screen-value = "Extraction of Contract " + LC_WORK.
        RUN SEMA-FYL("2",LC_WORK).
        ASSIGN LI_Procss = LI_Procss + 1.
        
        FIND TT-Prod WHERE TT-prod.prod = product.product                
                       AND TT-prod.str =  polcom.str_no NO-LOCK NO-ERROR.
        IF T-POLSTATUS.T-STATUS = "X"  THEN DO:
          IF MONTH(Ld_Tdate) = MONTH(POLCOM.INCEPTION) THEN DO:
             IF AVAIL (TT-prod) AND TT-prod.edu THEN RUN RNW_EDU(BUFFER polcom).  /*R.S*/
          END.
          ELSE NEXT.
        END.
        ELSE RUN RNW_DATA (POLCOM.POL_SERNO).

        DISPLAY {&LIST-6} WITH FRAME MAIN-FRAME.
    /*IF i = 10 THEN LEAVE.*/
    END.
    ASSIGN GD_ISSUDATE = TODAY
           ll_started = FALSE.
    LC_WORK = SUBSTR(STRING(Ld_Tdate,"99/99/9999"),4).
    RUN SEMA-FYL("1",LC_WORK).
    
    assign LC_ETIME:screen-value = string(time,"hh:mm:ss")
           LC_ETIME.
    F_displ:screen-value = "Normal end of Process".
    message "Normal end of Process".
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

DEF BUFFER B-POLCOM FOR POLCOM.
DEF BUFFER B-SMAALP FOR SMAALP.
DEF BUFFER U-POLCOM FOR POLCOM.
DEF VAR LC_TYPE                 AS CHAR NO-UNDO.
DEF VAR LI_NEW_NO               AS INT INIT 0 NO-UNDO.
DEF VAR LI_AMD_NO               AS INT INIT 0 NO-UNDO.
DEF VAR LI_pno                  AS INT NO-UNDO.
DEF VAR LD_IDATE                AS DATE NO-UNDO.
DEF VAR LC_MSG                  AS CHAR NO-UNDO.
DEF VAR LC_RET                  AS CHAR NO-UNDO.
DEF VAR LL_Anniv                AS LOG  NO-UNDO.
DEF VAR LI_MSG_SERNO            AS INT  NO-UNDO.
DEF VAR LC_MSG_TYPE             AS CHAR NO-UNDO.
DEF VAR LC_MSG_DESC             AS CHAR NO-UNDO.
DEF VAR LC_nxt_prm              AS CHAR NO-UNDO.

    RNW_ONE:
    REPEAT TRANSACTION ON ERROR  UNDO RNW_ONE, RETURN "ERROR 1"
           ON STOP   UNDO RNW_ONE, RETURN "ERROR 2"
           ON QUIT   UNDO RNW_ONE, RETURN "ERROR 3"
           ON ENDKEY UNDO RNW_ONE, RETURN "ERROR 4":

        ASSIGN LI_MSG_SERNO = 0
               LC_MSG_TYPE  = ""
               LC_MSG_DESC  = ""
               LL_Anniv     = NO
               LD_AnnDate   = ?.

        FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
        IF NOT AVAILABLE B-POLCOM THEN LEAVE.

        IF B-POLCOM.next_Premium > Ld_TDate THEN LEAVE.

        FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = B-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
        IF NOT AVAILABLE B-SMAALP THEN LEAVE.
        
        ASSIGN LC_PAIDUP = DQ-LOOKUP("Paid-Up",B-SMAALP.Wrn_Detail ,"", "=|").

        /*IF B-POLCOM.STATUS_Code = "P" THEN DO:

        END.*/

        ASSIGN LI_AMD_NO = 0
               LI_NEW_NO = 0
               LC_nxt_prm = STRING (B-POLCOM.next_Premium, "99/99/9999").
        IF B-POLCOM.STATUS_CODE = "A" /*OR B-SMAALP.PLAMD*/ THEN DO:
           FIND U-POLCOM WHERE U-POLCOM.REC_TYPE       = "0"
                           AND U-POLCOM.PRODUCT        = B-POLCOM.PRODUCT
                           AND U-POLCOM.POLICY_NO      = B-POLCOM.POLICY_NO
                           NO-LOCK NO-ERROR.
           IF NOT AVAILABLE U-POLCOM THEN DO:
              RUN CREAT_MSG(B-POLCOM.POL_SERNO,"E","Proposal not found","").
              LEAVE.
           END.
           IF U-POLCOM.ENDINCEPTION < B-POLCOM.next_Premium THEN DO:
              RUN CREAT_MSG(B-POLCOM.POL_SERNO,"T",string(U-POLCOM.ENDINCEPTION,"99/99/9999"),"").
              LEAVE.
           END.
           ELSE DO:
                IF U-POLCOM.ENDINCEPTION = B-POLCOM.next_Premium THEN DO:
                   IF U-POLCOM.STATUS_CODE <> "F" THEN DO:      /*pending Amd*/
                      RUN CREAT_MSG(B-POLCOM.POL_SERNO,"T",string(U-POLCOM.ENDINCEPTION,"99/99/9999"),"").
                      LEAVE.
                   END.
                   ELSE LI_AMD_NO = U-POLCOM.POL_SERNO.
                END.
           END.
        END.

/*         IF B-POLCOM.next_Premium = B-POLCOM.EXPIRY THEN DO:                                */
/*            LI_Expired = LI_Expired + 1.                                                    */
/*            RUN set_expired(BUFFER B-POLCOM).                                               */
/*            RUN CREAT_MSG(B-POLCOM.POL_SERNO,"X",string(B-POLCOM.EXPIRY,"99/99/9999"),"").  */
/*            LEAVE.                                                                          */
/*         END.                                                                               */

        IF B-POLCOM.next_Premium < Ld_Fdate THEN DO:
           RUN CREAT_MSG(B-POLCOM.POL_SERNO,"L",string(B-POLCOM.next_Premium,"99/99/9999"),"").
           LI_LateR = LI_LateR + 1.
        END.

        ASSIGN Li_pno  = -1
               LC_TYPE = "3".
        
        /*  Case Amendment and anniversary  */
        IF LI_AMD_NO <> 0 THEN DO:
           FIND U-POLCOM WHERE U-POLCOM.POL_SERNO = LI_AMD_NO NO-LOCK NO-ERROR.
           IF NOT AVAILABLE U-POLCOM THEN DO:
               RUN CREAT_MSG(B-POLCOM.POL_SERNO,"E","Proposal not found","").
               LEAVE.
           END.
           ASSIGN LD_IDATE = U-POLCOM.ENDINCEPTION
                  LC_TYPE  = "1"
                  LL_Anniv = YES
                  LD_AnnDate = U-POLCOM.ENDINCEPTION /* U-POLCOM.NEXT_Premium*/.
           
           RUN set_pol_next (BUFFER U-polcom,"END").
           IF RETURN-VALUE <> "" THEN DO:
              ASSIGN LI_MSG_SERNO = U-POLCOM.POL_SERNO
                     LC_MSG_TYPE  = "E"
                     LC_MSG_DESC = "Endorsement Number - " + RETURN-VALUE.
              UNDO RNW_ONE, LEAVE RNW_ONE.
           END.
           
           RUN INSUR\prod\ALP\Renewal\ALPRPLPOL.P(LI_AMD_NO).
           IF RETURN-VALUE <> "" THEN do:
              LC_RET = RETURN-VALUE.
              ASSIGN LI_MSG_SERNO = LI_AMD_NO
                     LC_MSG_TYPE  = "E"
                     LC_MSG_DESC = "Amendment Issuance - " + LC_RET.
              UNDO RNW_ONE, LEAVE RNW_ONE.
              /*RUN CREAT_MSG(LI_AMD_NO,"E","Amendment Issuance","").
              RETURN LC_RET.*/
           END.

           /* new */
           RUN CreateLetter (BUFFER U-polcom,"AL",OUTPUT LC_Work).
           IF RETURN-VALUE = "" THEN DO:
              RUN CREAT_MSG(LI_AMD_NO,"A",STRING(LD_IDATE,"99/99/9999"), LC_Work).
           END.
           PI_SERNO = LI_AMD_NO.
           LI_Amd = LI_Amd + 1.
           li_pno = 0.
           FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-POLCOM THEN LEAVE.
           FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = B-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-SMAALP THEN LEAVE.

        END.

        IF LI_AMD_NO = 0 AND B-POLCOM.next_Premium = B-POLCOM.EXPIRY THEN DO:
           LI_Expired = LI_Expired + 1.
           RUN set_expired(BUFFER B-POLCOM).
           RUN CREAT_MSG(B-POLCOM.POL_SERNO,"X",string(B-POLCOM.EXPIRY,"99/99/9999"),"").
           LEAVE.
        END.

        /*  Case NO Amendment and anniversary  */
        IF LI_AMD_NO = 0 AND MONTH(B-POLCOM.NEXT_Premium) = MONTH(B-POLCOM.INCEPTION) THEN DO:
           RUN INSUR\PROD\ALP\Renewal\ALPPOLCOPY.p(B-polcom.pol_serno, OUTPUT LI_NEW_NO).
           IF RETURN-VALUE <> "" OR LI_NEW_NO = 0 THEN do:
              LC_RET = RETURN-VALUE.
              ASSIGN LI_MSG_SERNO = B-polcom.pol_serno
                     LC_MSG_TYPE  = "E"
                     LC_MSG_DESC = "Aniversary Issuance - " + LC_RET.
              UNDO RNW_ONE, LEAVE RNW_ONE.
              /*RUN CREAT_MSG(B-polcom.pol_serno,"E","Aniversary Issuance","").
              RETURN LC_RET.*/
           end.
           ASSIGN LL_Anniv = YES
                  LD_AnnDate = B-POLCOM.NEXT_Premium    .

           /*****************/
          
          assign LC_TYPE = "3" /*2*/
                  PI_SERNO = LI_NEW_NO
                  li_pno = 0
                  LI_Anv = LI_Anv + 1.
          FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
          IF NOT AVAILABLE B-POLCOM THEN LEAVE.
          FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = B-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
          IF NOT AVAILABLE B-SMAALP THEN LEAVE.

        END.
        /*  Case NO Amendment and NO anniversary  */
        IF LI_AMD_NO = 0 AND LI_NEW_NO = 0 THEN DO:
           LI_Prm = LI_Prm + 1.
           run set_pol_next (buffer b-polcom,"RNW").
           IF RETURN-VALUE <> "" THEN DO:
              ASSIGN LI_MSG_SERNO = b-POLCOM.POL_SERNO
                     LC_MSG_TYPE  = "E"
                     LC_MSG_DESC = "Endorsment Number - " + RETURN-VALUE.
              UNDO RNW_ONE, LEAVE RNW_ONE.
           END.
        END.

        /* Reposition on the correct B-POLCOM and B-SMAALP and Issue receipt */
        FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
        IF NOT AVAILABLE B-POLCOM THEN LEAVE.
        FIND B-SMAALP WHERE B-SMAALP.POL_SERNO = B-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
        IF NOT AVAILABLE B-SMAALP THEN LEAVE.

        IF LI_PNO < 0 THEN DO:
           LI_PNO = (IF AVAILABLE B-SMAALP THEN B-SMAALP.Prem_no + 1 ELSE 0).
        END.
        IF B-SMAALP.PayPrd > 0 AND LC_PAIDUP = "" THEN DO:
            RUN INSUR\prod\ALP\Renewal\Receipt.p (PI_SERNO,li_pno,lc_type, OUTPUT LC_MSG).
            IF RETURN-VALUE <> "" THEN do:
               LC_RET = RETURN-VALUE.
               ASSIGN LI_MSG_SERNO = PI_SERNO
                      LC_MSG_TYPE  = "E"
                      LC_MSG_DESC = "Premium Issuance - " + LC_RET.
               UNDO RNW_ONE, LEAVE RNW_ONE.
               /*RUN CREAT_MSG(PI_SERNO,"E","Premium Issuance - " + RETURN-VALUE,"").
               RETURN LC_RET.*/
            end.
        end.
        IF LC_msg <> "" THEN do:
           RUN CREAT_MSG(PI_SERNO,"W",LC_MSG,"").
        END.
/* as requested by Caroline
        IF LL_Anniv THEN DO:
           /* case of creating anniversary letter */
           IF (LOOKUP("ANV-LTR",PRODUCT.productscope) > 0) THEN DO:
               DISPLAY polcom.product polcom.policy_no SKIP.  
               /*/* create anniv letter*/
               RUN CreateLetter (BUFFER B-polcom,"SP",OUTPUT LC_Work).
               IF RETURN-VALUE = "" THEN
               RUN CREAT_MSG(B-polcom.pol_serno,"N",STRING(LD_AnnDate,"99/99/9999"), LC_Work).*/
           END.
           
        END.  
        */  

        /* R.K 27 02 06 */
        FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = B-POLCOM.Pol_SerNo
                          AND POLSPCL.RecType    = '4'  
                          AND POLSPCL.RecNo > 0 NO-LOCK:
            /*R.S*/
            IF DQ-LOOKUP("Extract-Date",POLSPCL.Details,"","=|") = LC_nxt_prm THEN DO:
               RUN CREAT_MSG(B-polcom.pol_serno,"U",LC_nxt_prm, "").
               LEAVE.
            END.
        END.
 
        ASSIGN li_pno = -1
               LI_AMD_NO = 0
               LI_NEW_NO = 0.
    END.
    IF LI_MSG_SERNO <> 0 THEN DO:
       RUN CREAT_MSG(LI_MSG_SERNO,LC_MSG_TYPE,LC_MSG_DESC,"").
       RETURN "ERROR".
    END.
    RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RNW_EDU MAIN-WIN 
PROCEDURE RNW_EDU :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE PARAMETER BUFFER B-polcom FOR polcom.

DEF VAR LC_notes    AS CHAR NO-UNDO.
DEF VAR LC_nxt_prm  AS CHAR NO-UNDO.
DEF VAR LI_RecNo    AS INT  NO-UNDO.

FOR EACH ALPDPND WHERE ALPDPND.pol_serno = B-polcom.pol_serno:
    IF  ALPDPND.Dp_Age >= ALPDPND.Dp_unv_st_age AND ALPDPND.Dp_UNIVERSITY > 0 THEN DO:
        LC_Notes = LC_Notes + ALPDPND.Dp_NAME + "  " + STRING(ALPDPND.Dp_Age) + CHR(13).
    END.
END.

ASSIGN LC_nxt_prm = STRING (B-POLCOM.next_Premium, "99/99/9999").

IF LC_Notes <> "" THEN  DO:
   FIND LAST POLSPCL WHERE POLSPCL.Pol_SerNo = B-POLCOM.Pol_SerNo                                                            
                       AND POLSPCL.RecType   = "4" NO-LOCK NO-ERROR.                                                                   
   
   IF NOT AVAILABLE POLSPCL   THEN ASSIGN  LI_RecNo = 1.                                         
   ELSE LI_RecNo = INTEGER(POLSPCL.RecNo) + 1.         
                                                                                                                                                                         
   CREATE POLSPCL.                                                                                                       
   ASSIGN POLSPCL.Pol_SerNo   = B-POLCOM.Pol_SerNo                                                                         
          POLSPCL.RecType     = '4'                                                                                      
          POLSPCL.RecNo       = LI_RecNo                                                                                 
          POLSPCL.UserDefined = YES                                                                                      
          POLSPCL.Details     = "Extract-Date=" + STRING(B-POLCOM.Next_Premium,"99/99/9999") + "|" + CHR(13) +   /*R.S*/ 
                                "University tuition fee should be paid for child(ren)" + CHR(13) + LC_Notes.             
END.
FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = B-POLCOM.Pol_SerNo                  
                   AND POLSPCL.RecType   = '4'                          
                   AND POLSPCL.RecNo > 0 NO-LOCK:                                             
   /*R.S*/                                                                    
   IF DQ-LOOKUP("Extract-Date",POLSPCL.Details,"","=|") = LC_nxt_prm THEN DO:                                 
      RUN CREAT_MSG(B-polcom.pol_serno,"U",LC_nxt_prm, "").                                                   
      LEAVE.                                                                                                  
   END.                                                                                                       
END.     

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SEMA-FYL MAIN-WIN 
PROCEDURE SEMA-FYL :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF INPUT PARAMETER LC_TYPE     AS CHAR NO-UNDO.
    DEF INPUT PARAMETER LC_VALUE    AS CHAR NO-UNDO.
    
    DO TRANSACTION ON ERROR  UNDO, RETURN "ERROR"
                   ON STOP   UNDO, RETURN "ERROR"
                   ON QUIT   UNDO, RETURN "ERROR"
                   ON ENDKEY UNDO, RETURN "ERROR":
       FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                        AND SEMA-CODE.CODE     = "ALP-RNW" EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SEMA-CODE THEN DO:
          IF LOCKED SEMA-CODE THEN RETURN "Locked by Another User".
                              ELSE RETURN "Record Not Found".
       end.
       CASE LC_TYPE:
          WHEN "O" THEN .
          WHEN "1" THEN ASSIGN SEMA-CODE.ENG_FULL  = LC_VALUE
                               SEMA-CODE.ENG_SHORT = ""
                               SEMA-CODE.FRN_SHORT = "".
          WHEN "2" THEN ASSIGN SEMA-CODE.ENG_SHORT = LC_VALUE.
          WHEN "3" THEN ASSIGN SEMA-CODE.FRN_SHORT = LC_VALUE.
       END.
    END.
    FIND SEMA-CODE WHERE SEMA-CODE.TBL_NAME = "_SEMAPHORES"
                     AND SEMA-CODE.CODE     = "ALP-RNW" share-lock no-wait NO-ERROR.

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
        

    RUN LIB\GETPARAM.P("_SYSTEM.INI","_SYSTEM-ACCESS", OUTPUT LC_WORK).
    IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    assign LL_ACCSS = (LC_WORK = "YES" OR LC_WORK = "TRUE").
    IF LL_ACCSS and not gl_develop THEN DO:
       PL_Cancel = YES.
       MESSAGE "You must Disable Access to the System before Process".
       RETURN "ERROR".
    END.
    IF NOT LL_ACCSS THEN DO:
       RUN lib\CountUser.p (OUTPUT LI_Work).
       IF LI_WORK > 0 THEN DO:
          PL_Cancel = YES.
          MESSAGE "there is " li_work "user(s) connected to the system".
          RETURN "ERROR".
       END.
    END.

    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_IMP_D).
    IF RETURN-VALUE <> "" THEN DO :
        PL_Cancel = YES.
        return "error".
    END.
    ASSIGN DirName  = LC_IMP_D + "\renewal".
    
    run get_dates.
    IF RETURN-VALUE <> "" THEN DO:
       PL_Cancel = YES.
       MESSAGE RETURN-VALUE.
       return "error".
    END.

    IF LD_STARTD = ? THEN DO:
       PL_Cancel = YES.
       MESSAGE "starting date not defined".
       RETURN "ERROR".
    END.
    DISPLAY {&LIST-2} {&LIST-3}.
    IF TODAY < LD_STARTD THEN DO:
       PL_Cancel = YES.
       MESSAGE "Renewal Process after " + string(LD_STARTD,"99/99/9999").
       RETURN "ERROR".
    END.
    CREATE T-POLSTATUS.
    ASSIGN T-STATUS = "I".
    CREATE T-POLSTATUS.
    ASSIGN T-STATUS = "A".
    CREATE T-POLSTATUS.
    ASSIGN T-STATUS = "X".
    /*CREATE T-POLSTATUS.
    ASSIGN T-STATUS = "P".*/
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
DEF     PARAMETER BUFFER B-POLCOM FOR POLCOM.

DEF BUFFER U-POLCOM FOR POLCOM.
DEF BUFFER B-SMAALP FOR SMAALP.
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

       ASSIGN U-POLCOM.STATUS_CODE = "X"
              U-POLCOM.STATUS_DATE = B-POLCOM.EXPIRY.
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
DEF       PARAMETER BUFFER  B-POLCOM FOR POLCOM.
DEF INPUT PARAMETER         PC_MODE  AS  CHAR    NO-UNDO.
DEF BUFFER      U-POLCOM    FOR POLCOM.
DEF BUFFER      b-smaalp    FOR smaalp.
def var ld_date             as date no-undo.
DEF VAR LI_I                AS INT NO-UNDO.
DEF VAR LI_DD               AS INT NO-UNDO.
DEF VAR LI_PRD              AS INT NO-UNDO.
DEF VAR LI_retry            AS INT INIT 0 NO-UNDO.
DEF VAR ld_firstdate        AS DATE NO-UNDO.
DEF VAR LD_NxtPrm           AS DATE NO-UNDO.  
DEF VAR li_FRQ              AS INT  NO-UNDO.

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
              LI_EndNo = 0.
       IF B-SMAALP.PayPrd > 0 THEN DO:
          run INSUR\prod\ALP\getnewendno.P (PRODUCT.PolGenerator, PC_MODE, output LI_EndNo).
          IF RETURN-VALUE <> "" THEN UNDO NEXT-POL, RETURN RETURN-VALUE.
       END.
       
       IF PC_MODE = "RNW" THEN DO:

           IF U-POLCOM.OtherData = ? THEN ASSIGN U-POLCOM.OtherData = "".
           
           IF INDEX(U-POLCOM.OtherData,"RNW-NEXTPRM=") > 0 THEN 
           ASSIGN U-POLCOM.OtherData = DQ-SETENTRY("RNW-NEXTPRM",U-POLCOM.OtherData,STRING(U-POLCOM.Next_Premium,"99/99/9999"),"=|").
           ELSE ASSIGN U-POLCOM.OtherData = U-POLCOM.OtherData + ",|" + "RNW-NEXTPRM=" + STRING(U-POLCOM.Next_Premium,"99/99/9999") + "|".
           
           IF INDEX(U-POLCOM.OtherData,"RNW-ENDNO=") > 0 THEN 
           ASSIGN U-POLCOM.OtherData = DQ-SETENTRY("RNW-ENDNO",U-POLCOM.OtherData,STRING(LI_EndNo),"=|").
           ELSE ASSIGN U-POLCOM.OtherData = U-POLCOM.OtherData + "|" + "RNW-ENDNO=" + STRING(LI_EndNo) + "|".
     
           ASSIGN LD_NxtPrm     = B-POLCOM.Next_Premium
                  LI_PRD        = (IF gc_codir = "adir" THEN B-SMAALP.payPRD ELSE B-SMAALP.CNTRPRD)
                  LI_DD         = DAY(B-POLCOM.EXPIRY).
           ASSIGN ld_FirstDate = DATE(MONTH(B-POLCOM.EXPIRY),LI_DD,(YEAR(B-POLCOM.EXPIRY) - LI_PRD)) NO-ERROR.
           IF ERROR-STATUS:ERROR THEN DO:
              ASSIGN ld_FirstDate = DATE(MONTH(B-POLCOM.EXPIRY),LI_DD - 1,(YEAR(B-POLCOM.EXPIRY) - LI_PRD)) NO-ERROR.
              IF ERROR-STATUS:ERROR THEN UNDO NEXT-POL, RETURN "Could not compute Date".
           END.
           ASSIGN ld_date = ld_FirstDate.
           /*
           RUN LIB\SUBMTH.P(INPUT-OUTPUT ld_FirstDate, (B-SMAALP.CNTRPRD + B-SMAALP.Pol_year - 1) * 12  ). 

           IF gc_codir = "adir" THEN DO:
               RUN LIB\SUBMTH.P(INPUT-OUTPUT ld_FirstDate, (B-SMAALP.payPRD + B-SMAALP.Pol_year ) * 12  ). 
           END.

           IF B-SMAALP.Pol_year = 1 then ld_date = LD_FirstDate.  /* B-POLCOM.FirstINCEPTION*/
           ELSE 
              ld_date = GetNewDate (B-POLCOM.Cur_Code,LD_FirstDate, STRING(B-SMAALP.Pol_year - 1) + "Y",NO,NO,NO).
           */                 
           ASSIGN li_FRQ = MAX(INDEX("M Q  H     Y",U-POLCOM.PAY_FRQ),1)
                  LI_I   = 1.
           repeat:
                  /*U-POLCOM.Next_Premium = GetNewDate (B-POLCOM.Cur_Code,ld_date,STRING(LI_I) + B-POLCOM.Pay_Frq ,NO,NO,NO).*/
                  ASSIGN U-POLCOM.Next_Premium = ld_date.
                  RUN LIB\ADDMTH.P(INPUT-OUTPUT U-POLCOM.Next_Premium,(LI_I * li_FRQ)).
                  IF U-POLCOM.Next_Premium >  LD_NxtPrm THEN LEAVE.
                  /*MESSAGE U-POLCOM.PRODUCT SKIP U-POLCOM.POLICY_NO SKIP U-POLCOM.Next_Premium SKIP LD_NxtPrm SKIP LI_I.*/
                  ASSIGN LI_I = LI_I + 1.
            END.
       END.
       ELSE ASSIGN U-POLCOM.endors_no = (IF LI_EndNo > 0 THEN LI_EndNo ELSE U-POLCOM.endors_no).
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

