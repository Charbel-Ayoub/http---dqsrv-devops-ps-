&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE D-UWQSTION NO-UNDO LIKE UWQSTION.
DEFINE SHARED TEMP-TABLE T-UWQSTION NO-UNDO LIKE UWQSTION.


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

&SCOPED-DEFINE DOCUMENTS-DIR    "_DOCUMENTS-DIR"

&SCOPED-DEFINE MODULE           UWQ-ANS
/*&SCOPED-DEFINE SUB-MODULE       */

&SCOPED-DEFINE MAIN-TABLE       T-UWQSTION
&SCOPED-DEFINE MAIN-KEY         T-UWQSTION.UR_CODE
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE ARABIC_YES              "äÜÚÜã"
&SCOPED-DEFINE ARABIC_NO               "ßÜáÇ"

/*&SCOPED-DEFINE MAIN-VALIDATE  */
/*&SCOPED-DEFINE CAPS-LIST        */
/*&SCOPED-DEFINE RETURN-LIST      */
&SCOPED-DEFINE MAIN-DISPLAY     

{incl\TM-InitX.i}                /* Define/Initialize Template Variables */

/* PARAMETERS DEFINITIONS:                                              */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF INPUT  PARAMETER P_Action   AS CHAR NO-UNDO.
 DEF INPUT  PARAMETER PI_SerNo   AS INT  NO-UNDO.
 DEF INPUT  PARAMETER PI_PIN     AS INT  NO-UNDO.
 DEF INPUT  PARAMETER PC_UCODE   AS CHAR NO-UNDO.
 DEF INPUT  PARAMETER PC_USCD    AS CHAR NO-UNDO.
 DEF INPUT  PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_Cancel  AS LOG  NO-UNDO.
&ELSE
 DEF VAR P_Action     AS CHAR INIT "Edit" NO-UNDO.
 DEF var PI_SerNo     AS INT  INIT  14698 NO-UNDO.
 DEF var PI_PIN       AS INT  INIT 10004  NO-UNDO.
 DEF VAR PC_UCODE     AS CHAR INIT "*"    NO-UNDO.
 DEF VAR PC_USCD      AS CHAR INIT "14"   NO-UNDO.  
 DEF VAR WIN-HANDLE   AS WIDGET-HANDLE    NO-UNDO.
 DEF VAR PL_Cancel    AS LOG              NO-UNDO.
 
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

{INCL\DQ-LOOKUP.i}
/***********/
DEF NEW SHARED TEMP-TABLE T-QSTANS LIKE UWQANSWER.

/***********/
def stream r-stream.
FORM WITH FRAME qst-ans DOWN WIDTH 150 NO-LABEL NO-BOX USE-TEXT STREAM-IO.

DEF VAR LC_FOCUS    AS CHAR NO-UNDO.
DEF VAR LC_LANG     AS CHAR INIT "0" NO-UNDO.
DEF VAR LC_outfile  AS CHAR NO-UNDO.
def var lc_datA     AS CHAR NO-UNDO.
DEF VAR LI_COUNT    AS INT INIT 0 NO-UNDO.
DEF VAR LC_FIELD    AS CHAR NO-UNDO.
DEF VAR LC_ANS      AS CHAR NO-UNDO.
DEF VAR LC_ANSWER   AS CHAR NO-UNDO.
def var lc_work1    as char no-undo.
DEF VAR LC_TYPE     AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cQuestion B_HELP B_Done B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS cQuestion 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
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

DEFINE VARIABLE cAnswer1 AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
     SIZE 91.8 BY 2.57
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cAnswer2 AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
     SIZE 91.8 BY 2.57
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cAnswer3 AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
     SIZE 91.8 BY 2.57
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cQuestion AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 91.8 BY 2.86
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cQuestion1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 91.8 BY .86
     BGCOLOR 8 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cQuestion2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 91.8 BY .86
     BGCOLOR 8 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cQuestion3 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 91.8 BY .86
     BGCOLOR 8 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cQuestionA1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 91.8 BY .86
     BGCOLOR 8 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Value AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN 
     SIZE 19.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 19.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_DEC1 AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.1
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_DEC2 AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.1
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_DEC3 AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.1
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Value AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 20.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_int1 AS INTEGER FORMAT ">>>,>>>,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.1
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_int2 AS INTEGER FORMAT ">>>,>>>,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.1
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_int3 AS INTEGER FORMAT ">>>,>>>,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.8 BY 1.1
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Value AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 20 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 92.4 BY 1.62.

DEFINE VARIABLE LL_Value AS LOGICAL INITIAL no 
     LABEL "yes/no":L 
     VIEW-AS TOGGLE-BOX
     SIZE 11.2 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cQuestion AT ROW 1.43 COL 2.4 NO-LABEL
     LD_Date AT ROW 4.57 COL 73 COLON-ALIGNED HELP
          "Enter Date Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Value AT ROW 4.57 COL 73.2 COLON-ALIGNED HELP
          "Enter Character Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_Value AT ROW 4.62 COL 72.6 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Value AT ROW 4.62 COL 72.8 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LL_Value AT ROW 4.71 COL 83.2 HELP
          "Set to Indicate Yes."
     cQuestionA1 AT ROW 6 COL 2.8 NO-LABEL
     cQuestion1 AT ROW 6 COL 93.6 RIGHT-ALIGNED NO-LABEL
     cAnswer1 AT ROW 7 COL 3 NO-LABEL
     LI_int1 AT ROW 7.05 COL 3.4 NO-LABEL
     LD_DEC1 AT ROW 7.1 COL 3.6 NO-LABEL
     cQuestion2 AT ROW 9.71 COL 1 COLON-ALIGNED NO-LABEL
     cAnswer2 AT ROW 10.81 COL 3 NO-LABEL
     Li_int2 AT ROW 10.86 COL 3.4 NO-LABEL
     LD_DEC2 AT ROW 10.91 COL 3.4 NO-LABEL
     cQuestion3 AT ROW 13.81 COL 2.8 NO-LABEL
     cAnswer3 AT ROW 14.91 COL 2.6 NO-LABEL
     LI_int3 AT ROW 14.95 COL 2.6 NO-LABEL
     LD_DEC3 AT ROW 15.05 COL 2.8 NO-LABEL
     B_HELP AT ROW 18.05 COL 88.2 HELP
          "Help"
     B_Done AT ROW 18.14 COL 5.2 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 18.14 COL 21.6 HELP
          "Abort Update & Exit"
     RECT-1 AT ROW 17.91 COL 2.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 95.6 BY 19.19
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: D-UWQSTION T "SHARED" NO-UNDO ims UWQSTION
      TABLE: T-UWQSTION T "SHARED" NO-UNDO ims UWQSTION
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Questionnaire"
         COLUMN             = 23.6
         ROW                = 4.91
         HEIGHT             = 19.24
         WIDTH              = 97.4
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
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MAIN-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Done:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PERSONS-FORM".

/* SETTINGS FOR EDITOR cAnswer1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cAnswer1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cAnswer2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cAnswer2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cAnswer3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cAnswer3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       cQuestion:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cQuestion1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-R                                         */
ASSIGN 
       cQuestion1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cQuestion2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cQuestion2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cQuestion3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       cQuestion3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cQuestionA1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       cQuestionA1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Value IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_DEC1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LD_DEC1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_DEC2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LD_DEC2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_DEC3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LD_DEC3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_Value IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_int1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LI_int1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN Li_int2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       Li_int2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_int3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LI_int3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_Value IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR TOGGLE-BOX LL_Value IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Value:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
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
   LL_Work = no.
   MESSAGE "Sure you want to leave without Answering the Questionnaire?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
   ASSIGN PL_Cancel = yes.
   APPLY "CLOSE" TO THIS-PROCEDURE.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* OK */
DO:
    IF P_ACTION <> "VIEW" THEN DO:
       ASSIGN {&LIST-2}.
       RUN VALIDATE.
       IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.

       /* LL_Work = no.
 *         MESSAGE "Sure you want to Save your Answers?"
 *            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
 *           TITLE "Please Confirm..."
 *          UPDATE LL_Work.
 *          IF NOT LL_Work THEN RETURN NO-APPLY.*/
       RUN REPL-DATA.
       IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
       ASSIGN PL_Cancel = FALSE.
    END.
    ELSE ASSIGN PL_Cancel = yes.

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


&Scoped-define SELF-NAME cAnswer1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAnswer1 MAIN-WIN
ON LEAVE OF cAnswer1 IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME}. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cAnswer2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAnswer2 MAIN-WIN
ON LEAVE OF cAnswer2 IN FRAME MAIN-FRAME
DO:
   ASSIGN {&self-name}.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cAnswer3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAnswer3 MAIN-WIN
ON LEAVE OF cAnswer3 IN FRAME MAIN-FRAME
DO:
   ASSIGN {&self-name}.
          
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Value MAIN-WIN
ON LEAVE OF LC_Value IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date MAIN-WIN
ON LEAVE OF LD_Date IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_DEC1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DEC1 MAIN-WIN
ON LEAVE OF LD_DEC1 IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_DEC2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DEC2 MAIN-WIN
ON LEAVE OF LD_DEC2 IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_DEC3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_DEC3 MAIN-WIN
ON LEAVE OF LD_DEC3 IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value MAIN-WIN
ON LEAVE OF LD_Value IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_int1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_int1 MAIN-WIN
ON LEAVE OF LI_int1 IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME}.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_int2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_int2 MAIN-WIN
ON LEAVE OF Li_int2 IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_int3
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_int3 MAIN-WIN
ON LEAVE OF LI_int3 IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Value MAIN-WIN
ON LEAVE OF LI_Value IN FRAME MAIN-FRAME
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Value MAIN-WIN
ON VALUE-CHANGED OF LL_Value IN FRAME MAIN-FRAME /* yes/no */
DO:
   ASSIGN {&SELF-NAME}
         CANSWER1:SENSITIVE = LL_VALUE
         CANSWER2:SENSITIVE = LL_VALUE
         CANSWER3:SENSITIVE = (IF LC_Type = "GRP" AND CANSWER3:VISIBLE THEN YES ELSE LL_VALUE)
         LI_INT1:SENSITIVE = (IF LC_Type = "GRP" THEN YES ELSE LL_VALUE)
         LI_INT2:SENSITIVE = (IF LC_TYPE = "GRP" THEN YES ELSE LL_VALUE)
         LI_INT3:SENSITIVE = LL_VALUE
         LD_DEC1:SENSITIVE = LL_VALUE
         LD_DEC2:SENSITIVE = LL_VALUE
         LD_DEC3:SENSITIVE = LL_VALUE.

   IF NOT LL_VALUE THEN RUN RESET_FIELDS.
   IF LL_VALUE THEN RUN GET_DATA.
   /*IF RETURN-VALUE <> "" THEN RETURN "ERROR".*/
   if canswer1:sensitive then APPLY "ENTRY" TO canswer1.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */

{incl\TM-MainX.i}

{incl\TM-IPLbX.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
 MESSAGE (IF PL_Cancel THEN "Cancelled" ELSE "Done").
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustFrame MAIN-WIN 
PROCEDURE AdjustFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  /* LC_WORK1 = STRING(UWQANSWER.UW_ANSWER). /*T-UWQSTION.QS_ANSWER.*/*/



  ASSIGN CANSWER1:SENSITIVE = LL_VALUE
         CANSWER2:SENSITIVE = LL_VALUE
         CANSWER3:SENSITIVE = (IF LC_Type = "GRP" AND CANSWER3:VISIBLE THEN YES ELSE LL_VALUE)
         LI_INT1:SENSITIVE = (IF LC_Type = "GRP" THEN YES ELSE LL_VALUE)
         LI_INT2:SENSITIVE = (IF LC_Type = "GRP" THEN YES ELSE LL_VALUE)
         LI_INT3:SENSITIVE = LL_VALUE
         LD_DEC1:SENSITIVE = LL_VALUE
         LD_DEC2:SENSITIVE = LL_VALUE
         LD_DEC3:SENSITIVE = LL_VALUE.
 
   CASE LC_Type:
        WHEN "Grp" THEN DO:
             DISABLE LC_Value LI_Value LD_Value LL_Value LD_Date.
             HIDE    LC_Value LI_Value LD_Value LL_Value LD_Date.
        END.
        WHEN "Chr" THEN DO:
             DISABLE LI_Value LD_Value LL_Value LD_Date.
             HIDE    LI_Value LD_Value LL_Value LD_Date.
             LC_Value:format = T-UWQSTION.QS_Format.
             ASSIGN LC_Value:VISIBLE       = yes
                    LC_Value               = LC_answer
                    LC_Value:SENSITIVE     = NO
                    LC_Value:SCREEN-VALUE  = LC_Value  no-error.
         END.
        WHEN "Int" THEN DO:
             DISABLE LD_Value LC_Value LL_Value LD_Date.
             HIDE   LD_Value LC_Value LL_Value LD_Date.

             LI_Value:format = T-UWQSTION.QS_Format.
             ASSIGN LI_Value:VISIBLE   = yes
                    LI_Value           = INTEGER(LC_answer)
                    LI_Value:SENSITIVE = NO
                    LI_Value:SCREEN-VALUE  = LC_answer no-error.
         END.
        WHEN "Dec" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Date.
             HIDE    LI_Value LC_Value LL_Value LD_Date.
             LD_Value:format = T-UWQSTION.QS_Format.
             ASSIGN LD_Value:VISIBLE   = yes
                    LD_Value           = DECIMAL(LC_answer)
                    LD_Value:SENSITIVE = NO
                    LD_Value:SCREEN-VALUE  = LC_answer  no-error.
         END.
        WHEN "Dat" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Value.
             HIDE    LI_Value LC_Value LL_Value LD_Value.
             LD_Date:format = T-UWQSTION.QS_Format.
             ASSIGN LD_Date:VISIBLE   = yes
                    LD_Date           = DATE(LC_answer)
                    LD_Date:SENSITIVE = NO
                    LD_Date:SCREEN-VALUE  = STRING(LD_Date)  no-error.
         END.
        WHEN "Log" THEN DO:
             DISABLE LI_Value LC_Value LD_Value LD_Date.
             HIDE    LI_Value LC_Value LD_Value LD_Date.
             LL_Value:format = T-UWQSTION.QS_Format.
             ASSIGN LL_Value:VISIBLE   = yes
                    LL_Value           = (IF LC_answer = "yes" THEN yes ELSE no)
                    LL_Value:SENSITIVE = YES
                    LL_Value:SCREEN-VALUE  = STRING(LL_Value)  no-error.
         END.
   END CASE.
END.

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
  DISPLAY cQuestion 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE cQuestion B_HELP B_Done B_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  FRAME MAIN-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GET_DATA MAIN-WIN 
PROCEDURE GET_DATA :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_RANGE AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN LI_COUNT = 0.
    FOR EACH D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                              D-UWQSTION.QS_CODE  = PC_USCD  NO-LOCK:
        LC_RANGE = DQ-LOOKUP("RANGE",D-UWQSTION.QS_COND,"","=;").

        LC_DATA =  D-UWQSTION.QS_ANSWER.
        ASSIGN LI_COUNT = LI_COUNT + 1.
        CASE LI_COUNT:
            WHEN 1 THEN DO: 
                ASSIGN  cQuestion1:SCREEN-VALUE = (IF LC_LANG = "2" THEN  D-UWQSTION.QS_ADESC ELSE D-UWQSTION.QS_DESC)
                        cQuestion1
                        cQuestion1:visible = cQuestion1 <> "".
       
                IF D-UWQSTION.QS_Type = "Chr" THEN DO:
                    ASSIGN cAnswer1:screen-value = lc_data
                           canswer1
                           cAnswer1:visible = cquestion1 <> "" and D-UWQSTION.QS_Type = "Chr"
                           cAnswer1:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.    
                IF D-UWQSTION.QS_Type = "INT" THEN DO:
                    ASSIGN LI_INT1:screen-value = lc_data
                           LI_INT1
                           LI_INT1:visible = cquestion1 <> "" and D-UWQSTION.QS_Type = "INT"
                           LI_INT1:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.    
                IF D-UWQSTION.QS_Type = "Dec" THEN DO:
                    ASSIGN LD_DEC1:screen-value = lc_data
                           LD_DEC1
                           LD_DEC1:visible = cquestion1 <> "" and D-UWQSTION.QS_Type = "Dec"
                           LD_DEC1:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.    
            END. /*WHEN 1*/
            when 2 then do:
                ASSIGN cQuestion2:SCREEN-VALUE = (IF LC_LANG = "2" THEN  D-UWQSTION.QS_ADESC ELSE D-UWQSTION.QS_DESC)
                       cQuestion2
                       cQuestion2:visible = cQuestion2 <> "".

                IF D-UWQSTION.QS_Type = "Chr" THEN DO:
                    ASSIGN cAnswer2:screen-value = lc_data
                           cAnswer2
                           cAnswer2:visible = cquestion2 <> ""
                           cAnswer2:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.    
                IF D-UWQSTION.QS_Type = "INT" THEN DO:
                    ASSIGN LI_INT2:screen-value = lc_data
                           LI_INT2
                           LI_INT2:visible = cquestion2 <> "" and D-UWQSTION.QS_Type = "INT"
                           LI_INT2:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.    
                IF D-UWQSTION.QS_Type = "Dec" THEN DO:
                    ASSIGN LD_DEC2:screen-value = lc_data
                           LD_DEC2
                           LD_DEC2:visible = cquestion2 <> "" and D-UWQSTION.QS_Type = "Dec"
                           LD_DEC2:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.    
            end.  /* WHEN 2*/
            when 3 then do:
                ASSIGN cQuestion3:SCREEN-VALUE = (IF LC_LANG = "2" THEN  D-UWQSTION.QS_ADESC ELSE D-UWQSTION.QS_DESC)
                       cQuestion3
                       cQuestion3:visible = cQuestion3 <> "".
                IF D-UWQSTION.QS_Type = "Chr" THEN DO:
                    ASSIGN cAnswer3:screen-value = lc_data
                           cAnswer3
                           cAnswer3:visible = cquestion3 <> ""
                           cAnswer3:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.
                IF D-UWQSTION.QS_Type = "INT" THEN DO:
                    ASSIGN LI_INT3:screen-value = lc_data
                           LI_INT3
                           LI_INT3:visible = cquestion3 <> "" and D-UWQSTION.QS_Type = "INT"
                           LI_INT3:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.    
                IF D-UWQSTION.QS_Type = "Dec" THEN DO:
                    ASSIGN LD_DEC3:screen-value = lc_data
                           LD_DEC3
                           LD_DEC3:visible = cquestion3 <> "" and D-UWQSTION.QS_Type = "Dec"
                           LD_DEC3:private-data = D-UWQSTION.QS_SCODE + "|" + LC_RANGE.
                END.    
            END. /*WHEN 3*/
        end case.
    END.   /*FOR EACH*/                      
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
DO WITH FRAME MAIN-FRAME:
    RUN REPL_M_UW(STRING(LL_VALUE)).
    
    IF CANSWER1:PRIVATE-DATA <> ? AND CANSWER1:PRIVATE-DATA <> "" THEN  DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,CANSWER1:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(CANSWER1).
    END.
    IF CANSWER2:PRIVATE-DATA <> ? AND CANSWER2:PRIVATE-DATA <> "" THEN  DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,CANSWER2:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(CANSWER2).
    END.
    IF CANSWER3:PRIVATE-DATA <> ? AND CANSWER3:PRIVATE-DATA <> "" THEN  DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,CANSWER3:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(CANSWER3).
    END.
    IF LD_DEC1:PRIVATE-DATA <> ? AND LD_DEC1:PRIVATE-DATA <> "" THEN DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,LD_DEC1:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(STRING(LD_DEC1)).
    END.
    IF LD_DEC2:PRIVATE-DATA <> ? AND LD_DEC2:PRIVATE-DATA <> "" THEN DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,LD_DEC2:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(STRING(LD_DEC2)).
    END.
    IF LD_DEC3:PRIVATE-DATA <> ? AND LD_DEC3:PRIVATE-DATA <> "" THEN DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,LD_DEC3:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(STRING(LD_DEC3)).
    END.
    IF LI_INT1:PRIVATE-DATA <> ? AND LI_INT1:PRIVATE-DATA <> "" THEN DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,LI_INT1:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(STRING(LI_INT1)).
    END.
    IF LI_INT2:PRIVATE-DATA <> ? AND LI_INT2:PRIVATE-DATA <> "" THEN DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,LI_INT2:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(STRING(LI_INT2)).
    END.
    IF LI_INT3:PRIVATE-DATA <> ? AND LI_INT3:PRIVATE-DATA <> "" THEN DO:
       FIND D-UWQSTION WHERE D-UWQSTION.UR_Code  = PC_UCODE AND
                             D-UWQSTION.QS_CODE  = PC_USCD  AND
                             D-UWQSTION.QS_SCODE = ENTRY(1,LI_INT3:private-data,"|") NO-LOCK NO-ERROR.
       RUN REPL_C_UW(STRING(LI_INT3)).

    END.
END.    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPL_C_UW MAIN-WIN 
PROCEDURE REPL_C_UW :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_VALUE AS CHAR NO-UNDO.
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT D-UWQSTION EXCLUSIVE NO-WAIT NO-ERROR.
         ASSIGN D-UWQSTION.QS_ANSWER = PC_VALUE.
         FIND CURRENT D-UWQSTION NO-LOCK NO-ERROR.
    END.
return "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE REPL_M_UW MAIN-WIN 
PROCEDURE REPL_M_UW :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_VALUE AS CHAR NO-UNDO.
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT T-UWQSTION EXCLUSIVE NO-WAIT NO-ERROR.
         ASSIGN T-UWQSTION.QS_ANSWER = (IF T-UWQSTION.QS_Type = "GRP" THEN "" ELSE PC_VALUE).
         FIND CURRENT T-UWQSTION NO-LOCK NO-ERROR.
    END.
return "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RESET_FIELDS MAIN-WIN 
PROCEDURE RESET_FIELDS :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
  
  ASSIGN CANSWER1:SCREEN-VALUE = ""
         CANSWER2:SCREEN-VALUE = ""
         CANSWER3:SCREEN-VALUE = ""
         LI_INT1:SCREEN-VALUE = ""
         LI_INT2:SCREEN-VALUE = ""
         LI_INT3:SCREEN-VALUE = ""
         LD_DEC1:SCREEN-VALUE = ""
         LD_DEC2:SCREEN-VALUE = ""
         LD_DEC3:SCREEN-VALUE = ""
         CANSWER1
         CANSWER2
         CANSWER3
         LD_DEC1
         LD_DEC2
         LD_DEC3
         LI_INT1
         LI_INT2
         LI_INT3.
         
       
END.          
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR hCOL AS WIDGET-HANDLE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN PL_Cancel = TRUE.
    
    IF PI_SERNO = 0 THEN RETURN "ERROR".
    
    FIND POLCOM WHERE POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".

    FIND PRODUCT OF POLCOM NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
    
    FIND CURRENCY OF POLCOM NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR".

    FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
    ASSIGN LC_LANG = PERSONS.Cor_Lang.
    
    FIND T-UWQSTION WHERE T-UWQSTION.UR_Code   = PC_UCODE AND 
                              T-UWQSTION.QS_CODE   = PC_USCD AND
                              T-UWQSTION.QS_Scode = "00" 
                           NO-LOCK NO-ERROR.
        IF NOT AVAILABLE T-UWQSTION THEN DO:
            RETURN "ERROR".
        END.    
        ELSE DO:
            ASSIGN LC_ANSWER = STRING(T-UWQSTION.QS_ANSWER).
            ASSIGN cQuestion:SCREEN-VALUE = (IF LC_LANG = "2" THEN  T-UWQSTION.QS_ADESC ELSE T-UWQSTION.QS_DESC)
                   cQuestion.            
    
        END.
        ASSIGN LC_TYPE = T-UWQSTION.QS_Type.
        CASE T-UWQSTION.QS_Type:
            WHEN "Grp" THEN DO:
                DISABLE LC_Value LI_Value LD_Value LL_Value LD_Date.
                HIDE    LC_Value LI_Value LD_Value LL_Value LD_Date.
                ASSIGN LI_INT1:SENSITIVE = YES
                       LI_INT2:SENSITIVE = YES.
             END.
             WHEN "Chr" THEN ASSIGN LC_Value:VISIBLE = YES
                                    LC_Value:SCREEN-VALUE = LC_ANSWER
                                    LC_VALUE.
             WHEN "Int" THEN ASSIGN LI_VALUE:VISIBLE = YES
                                    LI_Value:SCREEN-VALUE = LC_ANSWER
                                    LI_Value. 
             WHEN "Dec" THEN ASSIGN LD_VALUE:VISIBLE = YES
                                    LD_Value:SCREEN-VALUE = LC_ANSWER
                                    LD_Value.
             WHEN "Dat" THEN ASSIGN LD_DATE:VISIBLE = YES
                                    LD_Date:SCREEN-VALUE  = LC_ANSWER
                                    LD_Date.
             WHEN "Log" THEN ASSIGN LL_VALUE:VISIBLE = YES
                                    LL_Value:SCREEN-VALUE = LC_ANSWER 
                                    LL_Value no-error.
        END CASE.

    RUN GET_DATA.
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    run adjustframe.
    APPLY "ENTRY" TO LL_VALUE.
    DISPLAY {&LIST-2} {&LIST-3}.
    RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_outfile).
    IF RETURN-VALUE <> "" THEN return "error".
    ASSIGN LC_outfile = LC_outfile + "\doc\".
    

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
DEF VAR LC_RANGE AS CHAR NO-UNDO.
DEF VAR LD_DECML AS DEC  NO-UNDO.
DEF VAR LI_INTGR AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN CANSWER1 = REPLACE (CANSWER1,"@"," ")
           CANSWER1 = REPLACE (CANSWER1,"|"," ")
           CANSWER2 = REPLACE (CANSWER2,"@"," ") 
           CANSWER2 = REPLACE (CANSWER2,"|"," ")  
           CANSWER3 = REPLACE (CANSWER3,"@"," ")
           CANSWER3 = REPLACE (CANSWER3,"|"," ") .
    IF LD_DEC1:PRIVATE-DATA <> ? AND LD_DEC1:PRIVATE-DATA <> "" THEN DO:
       ASSIGN LD_DECML = LD_DEC1
              LC_RANGE = ENTRY(2,LD_DEC1:PRIVATE-DATA,"|").
       IF LC_RANGE <> "" AND 
          (LD_DECML < DEC(ENTRY(1,LC_RANGE,"-")) OR
           (NUM-ENTRIES(LC_RANGE,"-") > 1 AND LD_DECML > DEC(ENTRY(2,LC_RANGE,"-"))
           )
          ) THEN RETURN "ERROR".
    END.
    IF LD_DEC2:PRIVATE-DATA <> ? AND LD_DEC2:PRIVATE-DATA <> "" THEN DO:
       ASSIGN LD_DECML = LD_DEC2
              LC_RANGE = ENTRY(2,LD_DEC2:PRIVATE-DATA,"|").
       IF LC_RANGE <> "" AND 
          (LD_DECML < DEC(ENTRY(1,LC_RANGE,"-")) OR
           (NUM-ENTRIES(LC_RANGE,"-") > 1 AND LD_DECML > DEC(ENTRY(2,LC_RANGE,"-"))
           )
          ) THEN RETURN "ERROR".
    END.
    IF LD_DEC3:PRIVATE-DATA <> ? AND LD_DEC3:PRIVATE-DATA <> "" THEN DO:
       ASSIGN LD_DECML = LD_DEC3
              LC_RANGE = ENTRY(2,LD_DEC3:PRIVATE-DATA,"|").
       IF LC_RANGE <> "" AND 
          (LD_DECML < DEC(ENTRY(1,LC_RANGE,"-")) OR
           (NUM-ENTRIES(LC_RANGE,"-") > 1 AND LD_DECML > DEC(ENTRY(2,LC_RANGE,"-"))
           )
          ) THEN RETURN "ERROR".
    END.
    IF LI_INT1:PRIVATE-DATA <> ? AND LI_INT1:PRIVATE-DATA <> "" THEN DO:
       ASSIGN LI_INTGR = LI_INT1
              LC_RANGE = ENTRY(2,LI_INT1:PRIVATE-DATA,"|").
       IF LC_RANGE <> "" AND 
          (LI_INTGR < INT(ENTRY(1,LC_RANGE,"-")) OR
           (NUM-ENTRIES(LC_RANGE,"-") > 1 AND LI_INTGR > INT(ENTRY(2,LC_RANGE,"-"))
           )
          ) THEN RETURN "ERROR".
    END.
    IF LI_INT2:PRIVATE-DATA <> ? AND LI_INT2:PRIVATE-DATA <> "" THEN DO:
       ASSIGN LI_INTGR = LI_INT2
              LC_RANGE = ENTRY(2,LI_INT2:PRIVATE-DATA,"|").
       IF LC_RANGE <> "" AND 
          (LI_INTGR < INT(ENTRY(1,LC_RANGE,"-")) OR
           (NUM-ENTRIES(LC_RANGE,"-") > 1 AND LI_INTGR > INT(ENTRY(2,LC_RANGE,"-"))
           )
          ) THEN RETURN "ERROR".
    END.
    IF LI_INT3:PRIVATE-DATA <> ? AND LI_INT3:PRIVATE-DATA <> "" THEN DO:
       ASSIGN LI_INTGR = LI_INT3
              LC_RANGE = ENTRY(2,LI_INT3:PRIVATE-DATA,"|").
       IF LC_RANGE <> "" AND 
          (LI_INTGR < INT(ENTRY(1,LC_RANGE,"-")) OR
           (NUM-ENTRIES(LC_RANGE,"-") > 1 AND LI_INTGR > INT(ENTRY(2,LC_RANGE,"-"))
           )
          ) THEN RETURN "ERROR".
    END.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

