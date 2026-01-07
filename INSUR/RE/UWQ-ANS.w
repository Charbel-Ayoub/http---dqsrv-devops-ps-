&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE D-UWQSTION NO-UNDO LIKE UWQSTION.
DEFINE NEW SHARED TEMP-TABLE T-UWQSTION NO-UNDO LIKE UWQSTION.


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
&SCOPED-DEFINE ARABIC_YES              "‰‹⁄‹„"
&SCOPED-DEFINE ARABIC_NO               "ﬂ‹·«"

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
 DEF INPUT  PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_Cancel  AS LOG  NO-UNDO.
&ELSE
 DEF VAR P_Action     AS CHAR INIT "View" NO-UNDO.
 DEF var PI_SerNo     AS INT              NO-UNDO.
 DEF var PI_PIN       AS INT              NO-UNDO.
 DEF VAR PC_UCODE     AS CHAR             NO-UNDO.
 DEF VAR WIN-HANDLE   AS WIDGET-HANDLE    NO-UNDO.
 DEF VAR PL_Cancel    AS LOG              NO-UNDO.
 FIND LAST uwqanswer NO-LOCK NO-ERROR.
 ASSIGN PI_SERNO = UWQANSWER.POL_SERNO
        PI_PIN   = UWQANSWER.pin
        PC_UCODE = UWQANSWER.UR_Code.
&ENDIF

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */

{INCL\DQ-LOOKUP.i}
/***********/
DEF NEW SHARED TEMP-TABLE T-QSTANS LIKE UWQANSWER.
/***********/
def stream r-stream.
FORM WITH FRAME qst-ans DOWN WIDTH 150 NO-LABEL NO-BOX USE-TEXT STREAM-IO.
DEF VAR LC_QSTABLE  AS CHAR NO-UNDO.
DEF VAR LC_QSType   AS CHAR NO-UNDO.
DEF VAR LC_FOCUS    AS CHAR NO-UNDO.
DEF VAR LC_LANG     AS CHAR INIT "0" NO-UNDO.
DEF VAR LC_outfile  AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME DTL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES D-UWQSTION T-UWQSTION UWQSTION

/* Definitions for BROWSE DTL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-DTL-BRW ~
IF (LC_LANG = "2" AND D-UWQSTION.QS_ADESC <> "") THEN (D-UWQSTION.QS_ADESC) ELSE (IF (LC_LANG = "1" AND D-UWQSTION.QS_fDESC <> "") THEN (D-UWQSTION.QS_fDESC) ELSE (D-UWQSTION.QS_DESC)) ~
D-UWQSTION.QS_ANSWER 
&Scoped-define ENABLED-FIELDS-IN-QUERY-DTL-BRW 
&Scoped-define QUERY-STRING-DTL-BRW FOR EACH D-UWQSTION ~
      WHERE D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE NO-LOCK
&Scoped-define OPEN-QUERY-DTL-BRW OPEN QUERY DTL-BRW FOR EACH D-UWQSTION ~
      WHERE D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DTL-BRW D-UWQSTION
&Scoped-define FIRST-TABLE-IN-QUERY-DTL-BRW D-UWQSTION


/* Definitions for BROWSE QS-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-QS-BRW ~
IF ((T-UWQSTION.QS_ANSWER <> UWQSTION.QS_ANSWER OR T-UWQSTION.QS_TYPE = "Grp") AND CAN-FIND(FIRST D-UWQSTION  WHERE D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE AND D-UWQSTION.QS_ANSWER = "" NO-LOCK)) THEN ("") ELSE (">") ~
T-UWQSTION.QS_ORDER T-UWQSTION.QS_ANSWER 
&Scoped-define ENABLED-FIELDS-IN-QUERY-QS-BRW 
&Scoped-define QUERY-STRING-QS-BRW FOR EACH T-UWQSTION NO-LOCK, ~
      EACH UWQSTION OF T-UWQSTION NO-LOCK ~
    BY T-UWQSTION.QS_ORDER
&Scoped-define OPEN-QUERY-QS-BRW OPEN QUERY QS-BRW FOR EACH T-UWQSTION NO-LOCK, ~
      EACH UWQSTION OF T-UWQSTION NO-LOCK ~
    BY T-UWQSTION.QS_ORDER.
&Scoped-define TABLES-IN-QUERY-QS-BRW T-UWQSTION UWQSTION
&Scoped-define FIRST-TABLE-IN-QUERY-QS-BRW T-UWQSTION
&Scoped-define SECOND-TABLE-IN-QUERY-QS-BRW UWQSTION


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-QS-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cQuestion B_D_doc B_N_doc B_Reports ~
Bn_Restore QS-BRW DTL-BRW B_Done B_Cancel B_HELP 
&Scoped-Define DISPLAYED-OBJECTS LC_INSURED LC_prod LC_cur LC_Ref cQuestion ~
LL_Value cAnswer 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 cAnswer 
&Scoped-define List-3 LC_INSURED LC_prod LC_cur LC_Ref 
&Scoped-define List-6 B_U_doc 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Restore 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "&Restore Data":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Restore Last Saved Data"
     FONT 4.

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

DEFINE BUTTON B_D_doc 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Clean":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Clean Current Question".

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_N_doc 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Clean":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Clean Answers".

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_U_doc 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Update Required Document":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Answer".

DEFINE VARIABLE cAnswer AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 103.8 BY 3.48
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE cQuestion AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 82.2 BY 3.48
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_cur AS CHARACTER FORMAT "X(30)":U 
     LABEL "C/y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 31.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_INSURED AS CHARACTER FORMAT "X(70)":U 
     LABEL "Insured" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 116 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_prod AS CHARACTER FORMAT "X(40)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 34 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Ref AS CHARACTER FORMAT "X(256)":U 
     LABEL "Refer." 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Value AS CHARACTER FORMAT "X(30)":U 
     VIEW-AS FILL-IN 
     SIZE 21.6 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Value AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 22 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Value AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 128.4 BY 1.86.

DEFINE RECTANGLE RECT-156
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127.4 BY 2.67.

DEFINE VARIABLE LL_Value AS LOGICAL INITIAL no 
     LABEL "yes/no":L 
     VIEW-AS TOGGLE-BOX
     SIZE 13 BY 1
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY DTL-BRW FOR 
      D-UWQSTION SCROLLING.

DEFINE QUERY QS-BRW FOR 
      T-UWQSTION, 
      UWQSTION SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE DTL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DTL-BRW MAIN-WIN _STRUCTURED
  QUERY DTL-BRW DISPLAY
      IF (LC_LANG = "2" AND D-UWQSTION.QS_ADESC <> "") THEN (D-UWQSTION.QS_ADESC) ELSE (IF (LC_LANG = "1" AND D-UWQSTION.QS_fDESC <> "") THEN (D-UWQSTION.QS_fDESC) ELSE (D-UWQSTION.QS_DESC)) COLUMN-LABEL "Question" FORMAT "x(38)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
      D-UWQSTION.QS_ANSWER COLUMN-LABEL "Answer" FORMAT "X(60)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 103.6 BY 6.33
         FONT 8.

DEFINE BROWSE QS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS QS-BRW MAIN-WIN _STRUCTURED
  QUERY QS-BRW NO-LOCK DISPLAY
      IF ((T-UWQSTION.QS_ANSWER <> UWQSTION.QS_ANSWER OR T-UWQSTION.QS_TYPE = "Grp") AND CAN-FIND(FIRST D-UWQSTION  WHERE D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE AND D-UWQSTION.QS_ANSWER = "" NO-LOCK)) THEN ("") ELSE (">") FORMAT "X":U
            WIDTH 1.2 COLUMN-FGCOLOR 4
      T-UWQSTION.QS_ORDER COLUMN-LABEL "Code" FORMAT "99":U WIDTH 5.8
      T-UWQSTION.QS_ANSWER COLUMN-LABEL "Answer" FORMAT "X(7)":U
            COLUMN-FGCOLOR 1 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 22.8 BY 15.91
         FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LC_INSURED AT ROW 1.52 COL 2.8
     LC_prod AT ROW 2.71 COL 10.6 COLON-ALIGNED
     LC_cur AT ROW 2.71 COL 51.6 COLON-ALIGNED
     LC_Ref AT ROW 2.71 COL 99.8 COLON-ALIGNED
     cQuestion AT ROW 4.48 COL 26.4 NO-LABEL
     LC_Value AT ROW 6.91 COL 106.8 COLON-ALIGNED HELP
          "Enter Character Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_Value AT ROW 6.91 COL 106.8 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_Date AT ROW 6.91 COL 106.8 COLON-ALIGNED HELP
          "Enter Date Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Value AT ROW 6.91 COL 106.8 COLON-ALIGNED HELP
          "Enter Parameter Value" NO-LABEL DEBLANK  AUTO-RETURN 
     LL_Value AT ROW 6.95 COL 108.8 HELP
          "Set to Indicate Yes."
     B_U_doc AT ROW 8.43 COL 26.8 HELP
          "Update Required Document"
     B_D_doc AT ROW 8.43 COL 33.6 HELP
          "Clean Selected Record"
     B_N_doc AT ROW 8.48 COL 68 HELP
          "Clean Answers"
     B_Reports AT ROW 8.48 COL 124.2 HELP
          "Generate Reports"
     Bn_Restore AT ROW 8.52 COL 78.4 HELP
          "Restore Data"
     QS-BRW AT ROW 4.05 COL 2.6
     DTL-BRW AT ROW 10 COL 26.6
     cAnswer AT ROW 16.57 COL 26.4 NO-LABEL
     B_Done AT ROW 20.38 COL 44.4 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 20.38 COL 60.4 HELP
          "Abort Update & Exit"
     B_HELP AT ROW 20.38 COL 119.6 HELP
          "Help"
     RECT-1 AT ROW 20.14 COL 2.2
     RECT-156 AT ROW 1.24 COL 2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 131 BY 21.1
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: D-UWQSTION T "NEW SHARED" NO-UNDO ims UWQSTION
      TABLE: T-UWQSTION T "NEW SHARED" NO-UNDO ims UWQSTION
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Questionnaire"
         COLUMN             = 12.4
         ROW                = 2.14
         HEIGHT             = 21.19
         WIDTH              = 131.4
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
   Custom                                                               */
/* BROWSE-TAB QS-BRW Bn_Restore MAIN-FRAME */
/* BROWSE-TAB DTL-BRW QS-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SENSITIVE        = FALSE.

ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Done:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PERSONS-FORM".

/* SETTINGS FOR BUTTON B_U_doc IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR EDITOR cAnswer IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       cAnswer:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       cQuestion:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_cur IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LC_INSURED IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 3                                                  */
/* SETTINGS FOR FILL-IN LC_prod IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LC_Ref IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LC_Value IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Date IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LD_Value IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR FILL-IN LI_Value IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR TOGGLE-BOX LL_Value IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-156 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DTL-BRW
/* Query rebuild information for BROWSE DTL-BRW
     _TblList          = "Temp-Tables.D-UWQSTION"
     _Where[1]         = "D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE"
     _FldNameList[1]   > "_<CALC>"
"IF (LC_LANG = ""2"" AND D-UWQSTION.QS_ADESC <> """") THEN (D-UWQSTION.QS_ADESC) ELSE (IF (LC_LANG = ""1"" AND D-UWQSTION.QS_fDESC <> """") THEN (D-UWQSTION.QS_fDESC) ELSE (D-UWQSTION.QS_DESC))" "Question" "x(38)" ? ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.D-UWQSTION.QS_ANSWER
"D-UWQSTION.QS_ANSWER" "Answer" "X(60)" "character" ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE DTL-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE QS-BRW
/* Query rebuild information for BROWSE QS-BRW
     _TblList          = "Temp-Tables.T-UWQSTION,ims.UWQSTION OF Temp-Tables.T-UWQSTION"
     _Options          = "NO-LOCK"
     _OrdList          = "Temp-Tables.T-UWQSTION.QS_ORDER|yes"
     _FldNameList[1]   > "_<CALC>"
"IF ((T-UWQSTION.QS_ANSWER <> UWQSTION.QS_ANSWER OR T-UWQSTION.QS_TYPE = ""Grp"") AND CAN-FIND(FIRST D-UWQSTION  WHERE D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE AND D-UWQSTION.QS_ANSWER = """" NO-LOCK)) THEN ("""") ELSE ("">"")" ? "X" ? ? 4 ? ? ? ? no ? no no "1.2" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-UWQSTION.QS_ORDER
"Temp-Tables.T-UWQSTION.QS_ORDER" "Code" "99" "character" ? ? ? ? ? ? no ? no no "5.8" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-UWQSTION.QS_ANSWER
"Temp-Tables.T-UWQSTION.QS_ANSWER" "Answer" "X(7)" "character" ? 1 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE QS-BRW */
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


&Scoped-define SELF-NAME Bn_Restore
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Restore MAIN-WIN
ON CHOOSE OF Bn_Restore IN FRAME MAIN-FRAME /* Restore Data */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to UNDO ALL your Changes," SKIP(1)
           "and RESTORE Original Data?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN FILL-TEMP.
   /*LL_CHANGES = false.*/
   APPLY "ENTRY" TO QS-BRW.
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

        LL_Work = no.
        MESSAGE "Sure you want to Save your Answers?"
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work.
         IF NOT LL_Work THEN RETURN NO-APPLY.

       RUN REPL-DATA.
       IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
       ASSIGN PL_Cancel = FALSE.
    END.
    ELSE ASSIGN PL_Cancel = yes.

    APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_D_doc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_D_doc MAIN-WIN
ON CHOOSE OF B_D_doc IN FRAME MAIN-FRAME /* Clean */
DO:
   run cleanqst.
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


&Scoped-define SELF-NAME B_N_doc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_N_doc MAIN-WIN
ON CHOOSE OF B_N_doc IN FRAME MAIN-FRAME /* Clean */
DO:
   run cleanAllqst.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-WIN
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Reports */
DO:
   RUN PQstAns.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_U_doc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_U_doc MAIN-WIN
ON CHOOSE OF B_U_doc IN FRAME MAIN-FRAME /* Update Required Document */
DO:
   IF LC_FOCUS = "M" THEN
      APPLY "RETURN" TO QS-BRW.
   ELSE
      APPLY "RETURN" TO DTL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cAnswer
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cAnswer MAIN-WIN
ON LEAVE OF cAnswer IN FRAME MAIN-FRAME
DO:
   ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DTL-BRW
&Scoped-define SELF-NAME DTL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DTL-BRW MAIN-WIN
ON DELETE-CHARACTER OF DTL-BRW IN FRAME MAIN-FRAME
DO:
   if B_D_doc:sensitive then 
      apply "choose" to B_D_doc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DTL-BRW MAIN-WIN
ON ENTRY OF DTL-BRW IN FRAME MAIN-FRAME
DO:
    LC_FOCUS = "C".  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DTL-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF DTL-BRW IN FRAME MAIN-FRAME
DO:
  DEF VAR LI_ROW AS INT   NO-UNDO.
  DEF VAR LL_ROW AS LOG   NO-UNDO.
  DEF VAR LR_ROW AS RECID NO-UNDO.
  DEF VAR LC_OLD AS CHAR  NO-UNDO.
  DEF VAR LC_ANS AS CHAR  NO-UNDO.
  
  IF P_Action = "View" THEN RETURN NO-APPLY.
  IF AVAILABLE T-UWQSTION AND T-UWQSTION.QS_Prog <> "" THEN RETURN NO-APPLY.
  IF NOT AVAILABLE T-UWQSTION OR (T-UWQSTION.QS_ANSWER = "" AND T-UWQSTION.QS_TYPE <> "Grp") THEN RETURN NO-APPLY.
  IF (T-UWQSTION.QS_TYPE <> "Grp" AND T-UWQSTION.QS_COND <> "") THEN DO:
     LC_ANS = DQ-LOOKUP("qValue",T-UWQSTION.QS_COND,"","=;").
     IF LC_ANS <> "" AND LC_ANS <> T-UWQSTION.QS_ANSWER THEN RETURN NO-APPLY.
  END.
  LI_ROW = DTL-BRW:FOCUSED-ROW.
  LC_OLD = D-UWQSTION.QS_ANSWER.
  LR_ROW = RECID (D-UWQSTION).
  RUN LUNCHINP ("C").
  IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
  IF LC_OLD <> D-UWQSTION.QS_ANSWER THEN DO:
     GET NEXT DTL-BRW .
     IF NOT AVAILABLE D-UWQSTION THEN GET LAST DTL-BRW.
     ELSE LI_ROW = LI_ROW + 1.
     LL_WORK = DTL-BRW:SET-REPOSITIONED-ROW(LI_ROW,"ALWAYS").
     REPOSITION DTL-BRW TO RECID RECID (D-UWQSTION) NO-ERROR.
     APPLY "VALUE-CHANGED" TO DTL-BRW.
     IF D-UWQSTION.QS_ANSWER = ""  AND LR_ROW <> RECID (D-UWQSTION) THEN DO:
        APPLY "ENTRY" TO DTL-BRW.
        /*APPLY "MOUSE-SELECT-DBLCLICK" TO DTL-BRW.*/
        RETURN NO-APPLY.
     END.
     ELSE DO:
        LI_ROW = QS-BRW:FOCUSED-ROW.
        LC_OLD = T-UWQSTION.QS_ANSWER.
        LR_ROW = RECID (T-UWQSTION).
        GET NEXT QS-BRW .
        IF NOT AVAILABLE T-UWQSTION THEN GET LAST QS-BRW.
        ELSE LI_ROW = LI_ROW + 1.
        LL_WORK = QS-BRW:SET-REPOSITIONED-ROW(LI_ROW,"ALWAYS").
        REPOSITION QS-BRW TO RECID RECID (T-UWQSTION) NO-ERROR.
        APPLY "VALUE-CHANGED" TO QS-BRW.
        IF T-UWQSTION.QS_ANSWER = ""  AND LR_ROW <> RECID (T-UWQSTION) THEN DO:
           APPLY "ENTRY" TO QS-BRW.
           /*APPLY "MOUSE-SELECT-DBLCLICK" TO B_U_doc.*/
           RETURN NO-APPLY.
        END.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DTL-BRW MAIN-WIN
ON RETURN OF DTL-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "MOUSE-SELECT-DBLCLICK" TO DTL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DTL-BRW MAIN-WIN
ON VALUE-CHANGED OF DTL-BRW IN FRAME MAIN-FRAME
DO:
  DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE D-UWQSTION AND D-UWQSTION.QS_ANSWER <> "" AND 
      (INDEX(D-UWQSTION.QS_LIST,"EDITOR-VIEW") > 0 OR LENGTH(D-UWQSTION.QS_ANSWER) > 55) THEN DO:
       ASSIGN cAnswer = D-UWQSTION.QS_ANSWER.
       DISPLAY cAnswer.
    END.
    ELSE DO:
       HIDE cAnswer.
    END.
  END.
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


&Scoped-define SELF-NAME LD_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value MAIN-WIN
ON LEAVE OF LD_Value IN FRAME MAIN-FRAME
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
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME QS-BRW
&Scoped-define SELF-NAME QS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QS-BRW MAIN-WIN
ON DELETE-CHARACTER OF QS-BRW IN FRAME MAIN-FRAME
DO:
   if B_D_doc:sensitive then 
      apply "choose" to B_D_doc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QS-BRW MAIN-WIN
ON ENTRY OF QS-BRW IN FRAME MAIN-FRAME
DO:
    LC_FOCUS = "M".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QS-BRW MAIN-WIN
ON MOUSE-SELECT-DBLCLICK OF QS-BRW IN FRAME MAIN-FRAME
DO:
  DEF VAR LI_ROW AS INT   NO-UNDO.
  DEF VAR LL_ROW AS LOG   NO-UNDO.
  DEF VAR LR_ROW AS RECID NO-UNDO.
  DEF VAR LC_OLD AS CHAR  NO-UNDO.
  DEF VAR LC_ANS AS CHAR  NO-UNDO.
  DEF VAR LL_DTL AS LOG   NO-UNDO.
  DEF VAR LL_Cancel AS LOG   NO-UNDO.
  IF P_Action = "View" THEN RETURN NO-APPLY.
  LI_ROW = QS-BRW:FOCUSED-ROW.
  LC_OLD = T-UWQSTION.QS_ANSWER.
  LR_ROW = RECID (T-UWQSTION).
  IF T-UWQSTION.QS_Prog = "" THEN DO:
        RUN LUNCHINP ("M").
        IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
        IF LC_OLD <> T-UWQSTION.QS_ANSWER OR T-UWQSTION.QS_Type = "Grp" THEN DO:
           IF AVAILABLE T-UWQSTION AND (T-UWQSTION.QS_ANSWER <> "" OR T-UWQSTION.QS_Type = "Grp") THEN DO:
              ASSIGN LL_DTL = FALSE.
              IF (T-UWQSTION.QS_TYPE <> "Grp" AND T-UWQSTION.QS_COND <> "") THEN DO:
                 LC_ANS = DQ-LOOKUP("qValue",T-UWQSTION.QS_COND,"","=;").
                 IF LC_ANS <> "" AND LC_ANS = T-UWQSTION.QS_ANSWER THEN DO:
                    ASSIGN LL_DTL = TRUE.
                 END.
              END.
              IF LL_DTL OR T-UWQSTION.QS_TYPE = "Grp" THEN DO:
                 APPLY "ENTRY" TO DTL-BRW.
                 /*APPLY "MOUSE-SELECT-DBLCLICK" TO DTL-BRW.*/
                 RETURN NO-APPLY.
              END.
              IF NOT LL_DTL AND T-UWQSTION.QS_TYPE <> "Grp" THEN DO:
                 FOR EACH D-UWQSTION  WHERE D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE NO-LOCK:
                     RUN REPL_C_UW("").
                 END.
              END.
           END.
           GET NEXT QS-BRW .
           IF NOT AVAILABLE T-UWQSTION THEN GET LAST QS-BRW.
           ELSE LI_ROW = LI_ROW + 1.
           LL_WORK = QS-BRW:SET-REPOSITIONED-ROW(LI_ROW,"ALWAYS").
           REPOSITION QS-BRW TO RECID RECID (T-UWQSTION) NO-ERROR.
           APPLY "VALUE-CHANGED" TO QS-BRW.
           IF T-UWQSTION.QS_ANSWER = ""  AND LR_ROW <> RECID (T-UWQSTION) THEN DO:
              /*APPLY "MOUSE-SELECT-DBLCLICK" TO QS-BRW.*/
              RETURN NO-APPLY.
           END.
        END.
  END.
  ELSE DO:
     LC_WORK = "INSUR\RE\" + T-UWQSTION.QS_Prog.
     RUN VALUE(LC_WORK) (P_Action,PI_SerNo,PI_PIN,LC_QSType,T-UWQSTION.QS_CODE,WIN-HANDLE, OUTPUT LL_Cancel).
     IF NOT LL_CANCEL THEN DO:
        qs-brw:refresh().
        GET NEXT QS-BRW .
        IF NOT AVAILABLE T-UWQSTION THEN GET LAST QS-BRW.
        ELSE LI_ROW = LI_ROW + 1.
        LL_WORK = QS-BRW:SET-REPOSITIONED-ROW(LI_ROW,"ALWAYS").
        REPOSITION QS-BRW TO RECID RECID (T-UWQSTION) NO-ERROR.
        APPLY "VALUE-CHANGED" TO QS-BRW.
        IF T-UWQSTION.QS_ANSWER = ""  AND LR_ROW <> RECID (T-UWQSTION) THEN DO:
           /*APPLY "MOUSE-SELECT-DBLCLICK" TO QS-BRW.*/
           RETURN NO-APPLY.
        END.
     END.
  END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QS-BRW MAIN-WIN
ON RETURN OF QS-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "MOUSE-SELECT-DBLCLICK" TO QS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QS-BRW MAIN-WIN
ON VALUE-CHANGED OF QS-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE T-UWQSTION THEN DO:
     ASSIGN cQuestion:SCREEN-VALUE = (IF LC_LANG = "2" AND T-UWQSTION.QS_ADESC <> "" THEN T-UWQSTION.QS_ADESC ELSE 
                                      (IF LC_LANG = "1" AND T-UWQSTION.QS_FDESC <> "" THEN T-UWQSTION.QS_FDESC ELSE T-UWQSTION.QS_DESC))
            cQuestion.
     RUN AdjustFrame.
     {&OPEN-QUERY-DTL-BRW}
     APPLY "VALUE-CHANGED" TO DTL-BRW.
  END.
  ELSE DO:
     ASSIGN cQuestion:SCREEN-VALUE = ""
            cQuestion.
     HIDE DTL-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DTL-BRW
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
   LC_WORK = T-UWQSTION.QS_ANSWER.
   CASE T-UWQSTION.QS_Type:
        WHEN "Grp" THEN DO:
             DISABLE LC_Value LI_Value LD_Value LL_Value LD_Date.
             HIDE    LC_Value LI_Value LD_Value LL_Value LD_Date.
        END.
        WHEN "Chr" THEN DO:
             DISABLE LI_Value LD_Value LL_Value LD_Date.
             HIDE    LI_Value LD_Value LL_Value LD_Date.
             LC_Value:format = T-UWQSTION.QS_Format.
             ASSIGN LC_Value:VISIBLE       = yes
                    LC_Value               = LC_WORK
                    LC_Value:SENSITIVE     = NO
                    LC_Value:SCREEN-VALUE  = LC_Value  no-error.
         END.
        WHEN "Int" THEN DO:
             DISABLE LD_Value LC_Value LL_Value LD_Date.
             HIDE   LD_Value LC_Value LL_Value LD_Date.

             LI_Value:format = T-UWQSTION.QS_Format.
             ASSIGN LI_Value:VISIBLE   = yes
                    LI_Value           = INTEGER(LC_WORK)
                    LI_Value:SENSITIVE = NO
                    LI_Value:SCREEN-VALUE  = LC_WORK no-error.
         END.
        WHEN "Dec" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Date.
             HIDE    LI_Value LC_Value LL_Value LD_Date.
             LD_Value:format = T-UWQSTION.QS_Format.
             ASSIGN LD_Value:VISIBLE   = yes
                    LD_Value           = DECIMAL(LC_WORK)
                    LD_Value:SENSITIVE = NO
                    LD_Value:SCREEN-VALUE  = LC_Work  no-error.
         END.
        WHEN "Dat" THEN DO:
             DISABLE LI_Value LC_Value LL_Value LD_Value.
             HIDE    LI_Value LC_Value LL_Value LD_Value.
             LD_Date:format = T-UWQSTION.QS_Format.
             ASSIGN LD_Date:VISIBLE   = yes
                    LD_Date           = DATE(LC_WORK)
                    LD_Date:SENSITIVE = NO
                    LD_Date:SCREEN-VALUE  = STRING(LD_Date)  no-error.
         END.
        WHEN "Log" THEN DO:
             DISABLE LI_Value LC_Value LD_Value LD_Date.
             HIDE    LI_Value LC_Value LD_Value LD_Date.
             LL_Value:format = T-UWQSTION.QS_Format.
             ASSIGN LL_Value:VISIBLE   = yes
                    LL_Value           = (IF LC_WORK = "yes" THEN yes ELSE no)
                    LL_Value:SENSITIVE = NO
                    LL_Value:SCREEN-VALUE  = STRING(LL_Value)  no-error.
         END.
   END CASE.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE cleanAllqst MAIN-WIN 
PROCEDURE cleanAllqst :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you want to clean all the Answers" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.

       FOR EACH T-UWQSTION NO-LOCK:
           RUN REPL_M_UW("").
       END.
       FOR EACH D-UWQSTION NO-LOCK:
           RUN REPL_C_UW("").
       END.
       QS-BRW:REFRESH().
       DTL-BRW:REFRESH().
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE cleanqst MAIN-WIN 
PROCEDURE cleanqst :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you want to clean the Answer of Question " + T-UWQSTION.QS_CODE SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN NO-APPLY.

   IF LC_FOCUS = "M" THEN DO:
       RUN REPL_M_UW("").
       FOR EACH D-UWQSTION WHERE D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE NO-LOCK:
           RUN REPL_C_UW("").
       END.
       QS-BRW:REFRESH().
       DTL-BRW:REFRESH().
   END.   
   ELSE DO:
      RUN REPL_C_UW("").
      DTL-BRW:REFRESH().
   END.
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
  DISPLAY LC_INSURED LC_prod LC_cur LC_Ref cQuestion LL_Value cAnswer 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE cQuestion B_D_doc B_N_doc B_Reports Bn_Restore QS-BRW DTL-BRW B_Done 
         B_Cancel B_HELP 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  FRAME MAIN-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FILL-TEMP MAIN-WIN 
PROCEDURE FILL-TEMP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    FOR EACH T-UWQSTION:
        DELETE T-UWQSTION.
    END.
    FOR EACH D-UWQSTION:
        DELETE D-UWQSTION.
    END.
    FOR EACH CODES WHERE CODES.Tbl_Name = "_UWQST-" + LC_QSTABLE NO-LOCK,
        EACH UWQSTION WHERE UWQSTION.UR_CODE = LC_QSTYPE
                        AND UWQSTION.QS_CODE = CODES.CODE NO-LOCK:
        IF UWQSTION.QS_SCODE = "00" THEN DO:
           CREATE T-UWQSTION.
           BUFFER-COPY UWQSTION TO T-UWQSTION ASSIGN T-UWQSTION.QS_ANSWER = ""
                                                     T-UWQSTION.QS_ORDER  = CODES.ENG_SHORT.
        END.
        ELSE DO:
           CREATE D-UWQSTION.
           BUFFER-COPY UWQSTION TO D-UWQSTION ASSIGN D-UWQSTION.QS_ANSWER = "".
        END.
        
        FIND UWQANSWER WHERE UWQANSWER.POL_SERNO = PI_SERNO
                         AND UWQANSWER.PIN       = PI_PIN
                         AND UWQANSWER.UR_Code   = PC_UCODE
                         AND UWQANSWER.QS_CODE   = UWQSTION.QS_CODE NO-LOCK NO-ERROR.

        IF AVAILABLE UWQANSWER THEN DO:
           IF UWQSTION.QS_SCODE = "00" THEN ASSIGN T-UWQSTION.QS_ANSWER = UWQANSWER.UW_ANSWER.
           ELSE DO:
              D-UWQSTION.QS_ANSWER = DQ-LOOKUP (UWQSTION.QS_SCODE,UWQANSWER.UW_detail, "", "@|").
           END.
        END.
    END.
    {&OPEN-QUERY-QS-BRW}
    APPLY "VALUE-CHANGED" TO QS-BRW.
    APPLY "ENTRY" TO QS-BRW.

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LUNCHINP MAIN-WIN 
PROCEDURE LUNCHINP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_BRW AS CHAR NO-UNDO.
DEF VAR LC_RET      AS CHAR NO-UNDO.
DEF VAR LL_CANCEL   AS LOG  NO-UNDO.
DEF VAR LC_cbLABEL    AS CHAR NO-UNDO.
DEF VAR LC_cbVALUE    AS CHAR NO-UNDO.

DEF VAR LC_CVALUE AS CHAR NO-UNDO.
DEF VAR LI_CVALUE AS INT  NO-UNDO.
DEF VAR LD_CVALUE AS DEC  NO-UNDO.
DEF VAR LD_CDATE  AS DATE NO-UNDO.
DEF VAR LL_CVALUE AS LOG  NO-UNDO.

DEF VAR LC_TYPE   AS CHAR NO-UNDO.
DEF VAR LC_ANSWER AS CHAR NO-UNDO.
DEF VAR LC_CODE   AS CHAR NO-UNDO.
DEF VAR LC_FORMAT AS CHAR NO-UNDO.
DEF VAR LC_DESC   AS CHAR NO-UNDO.
DEF VAR LC_PARA1  AS CHAR NO-UNDO.
DEF VAR LC_PARA2  AS CHAR NO-UNDO.
DEF VAR LC_PARA3  AS CHAR NO-UNDO.
DEF VAR LC_RANGE  AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
        IF PC_BRW = "M" THEN DO:
            assign LC_TYPE   = T-UWQSTION.QS_Type
                   LC_ANSWER = T-UWQSTION.QS_ANSWER
                   LC_CODE   = T-UWQSTION.QS_CODE
                   LC_FORMAT = T-UWQSTION.QS_Format
                   LC_DESC   = (IF LC_LANG = "2" AND T-UWQSTION.QS_ADESC <> "" THEN T-UWQSTION.QS_ADESC ELSE 
                                (IF LC_LANG = "1" AND T-UWQSTION.QS_fDESC <> "" THEN T-UWQSTION.QS_fDESC ELSE T-UWQSTION.QS_DESC))
                   LC_PARA1  = "Answer of Question " + LC_CODE
                   LC_PARA2  = LC_DESC
                   LC_PARA3  = "Select "
                   LC_RANGE = DQ-LOOKUP("RANGE",T-UWQSTION.QS_COND,"","=;")
                   .
        END.
        ELSE DO:
            LC_PARA2 = T-UWQSTION.QS_ANSWER.
            IF T-UWQSTION.QS_Type = "Log" THEN DO:
               LL_WORK = (LC_PARA2 = "yes" OR LC_PARA2 = "TRUE").
               LC_PARA2 = (IF LC_LANG = "2" THEN (IF LL_WORK THEN {&ARABIC_YES} ELSE {&ARABIC_NO})
                                     ELSE LC_PARA2).
            END.
            assign LC_TYPE   = D-UWQSTION.QS_Type
                   LC_ANSWER = D-UWQSTION.QS_ANSWER
                   LC_CODE   = D-UWQSTION.QS_CODE
                   LC_FORMAT = D-UWQSTION.QS_Format
                   LC_DESC   = (IF LC_LANG = "2" AND D-UWQSTION.QS_ADESC <> "" THEN D-UWQSTION.QS_ADESC ELSE 
                                (IF LC_LANG = "1" AND D-UWQSTION.QS_fDESC <> "" THEN D-UWQSTION.QS_fDESC ELSE D-UWQSTION.QS_DESC))
                   LC_PARA1  = LC_DESC
                   LC_PARA2  = (IF LC_LANG = "2" AND T-UWQSTION.QS_ADESC <> "" THEN T-UWQSTION.QS_ADESC ELSE 
                                (IF LC_LANG = "1" AND T-UWQSTION.QS_fDESC <> "" THEN T-UWQSTION.QS_fDESC ELSE T-UWQSTION.QS_DESC)) + 
                               (IF T-UWQSTION.QS_ANSWER <> "" THEN " =  " + LC_PARA2 ELSE "")
                   LC_PARA3  = "Answer of Question " + LC_CODE
                   LC_RANGE = DQ-LOOKUP("RANGE",D-UWQSTION.QS_COND,"","=;")
                   .
        END.
        CASE LC_TYPE:
             WHEN "Chr" THEN DO:
                  ASSIGN LC_cValue  = LC_ANSWER.
                  IF INDEX(D-UWQSTION.QS_LIST,"EDITOR-VIEW") > 0 THEN DO:
                     RUN UTIL\InpEdit.w (LC_PARA1,LC_PARA2,
                                          INPUT-OUTPUT LC_cVALUE, INPUT-OUTPUT LL_CANCEL).
                  END.
                  ELSE DO:
                        RUN UTIL\InpChar.w(LC_PARA1,LC_PARA3,
                                            LC_FORMAT ,
                                            LC_PARA2, INPUT-OUTPUT LC_cVALUE, INPUT-OUTPUT LL_CANCEL).
                  END.
                  LC_RET = LC_cVALUE.
              END.
             WHEN "Int" THEN DO:
                  ASSIGN LI_cValue  = INTEGER(LC_ANSWER).
                  RUN UTIL\InpInt.w(LC_PARA1,LC_PARA3,
                                      LC_FORMAT ,
                                      LC_PARA2, INPUT-OUTPUT Li_cVALUE).
                  LL_CANCEL = no.
                  LC_RET = string(Li_cVALUE).
                  IF LC_RANGE <> "" AND 
                     (Li_cVALUE < DEC(ENTRY(1,LC_RANGE,"-")) OR
                      (NUM-ENTRIES(LC_RANGE,"-") > 1 AND Li_cVALUE > DEC(ENTRY(2,LC_RANGE,"-"))
                      )
                     ) THEN LC_RET = LC_ANSWER.

              END.
             WHEN "Dec" THEN DO:
                  ASSIGN LD_cValue  = DECIMAL(LC_ANSWER).
                  RUN UTIL\Inpdec.w(LC_PARA1,LC_PARA3,
                                      LC_FORMAT ,
                                      LC_PARA2, INPUT-OUTPUT LD_cVALUE).
                  LL_CANCEL = no.
                  LC_RET = string(Ld_cVALUE).
                  IF LC_RANGE <> "" AND 
                     (Ld_cVALUE < DEC(ENTRY(1,LC_RANGE,"-")) OR
                      (NUM-ENTRIES(LC_RANGE,"-") > 1 AND Ld_cVALUE > DEC(ENTRY(2,LC_RANGE,"-"))
                      )
                     ) THEN LC_RET = LC_ANSWER.
              END.
             WHEN "Dat" THEN DO:
                  ASSIGN LD_cDate   = DATE(LC_ANSWER).
                  RUN UTIL\Inpdate.w(LC_PARA1,LC_PARA3,
                                      LC_FORMAT ,
                                      LC_PARA2, INPUT-OUTPUT LD_cDate).
                  LL_CANCEL = (LD_cDate = ?).
                  LC_RET = string(Ld_cdate,LC_FORMAT).
              END.
             WHEN "Log" THEN DO:
                  ASSIGN LL_cValue  = (LC_ANSWER = "yes").
                  RUN UTIL\Inplog.w("yes/no",LC_PARA1,
                                      LC_FORMAT ,
                                      LC_PARA2, INPUT-OUTPUT LL_cValue).
                  LL_CANCEL = (LL_cValue = ?).
                  LC_RET = string(Ll_cVALUE).
              END.
        END CASE.
        IF RETURN-VALUE = "ERROR" OR LL_CANCEL THEN RETURN "ERROR".
        IF RETURN-VALUE <> "ERROR" AND NOT LL_CANCEL AND lc_ret <> LC_ANSWER THEN DO:
           IF PC_BRW = "M" THEN DO:
              RUN REPL_M_UW(lc_ret).
           END.   
           ELSE DO:
              RUN REPL_C_UW(lc_ret).
           END.
        END.
        ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
        IF PC_BRW = "M" THEN DO:
           APPLY "ENTRY" TO QS-BRW IN FRAME MAIN-FRAME.
           QS-BRW:REFRESH().
        END.
        ELSE DO:
           APPLY "ENTRY" TO DTL-BRW IN FRAME MAIN-FRAME.
           DTL-BRW:REFRESH().
        END.
END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PQstAns MAIN-WIN 
PROCEDURE PQstAns :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEF VAR LC_FILE AS CHAR NO-UNDO.
    DEF VAR LC_NO   AS CHAR NO-UNDO.
    DEF VAR LC_QS   AS CHAR NO-UNDO.
    DEF VAR LI_QS   AS INT  NO-UNDO.
    
    RUN INSUR\re\Get_QstAns.p (PI_SERNO,PI_PIN,PC_UCODE,"",90).
    assign LC_file = LC_outfile + "QstAns" + gc_station + ".txt".
    OUTPUT stream r-stream TO VALUE(LC_file).
    LC_WORK = (IF LC_LANG = "2" THEN "ÿ«·» «·⁄ﬁœ: " + ENTRY(2,LC_INSURED,")") ELSE "PIN: " + LC_INSURED).
    display stream r-stream
            LC_WORK format "x(100)" with frame qst-ans.
    DOWN STREAM R-STREAM with frame qst-ans.
    IF LC_LANG = "2" THEN
       LC_WORK = "«·»—‰«„Ã: " + ENTRY(1,LC_PROD,"(") + "     " + "«·⁄„·…: " + LC_CUR.
    ELSE
       LC_WORK = "Product: " + ENTRY(1,LC_PROD,"(") + "     " + "C/y: " + LC_CUR.
    display stream r-stream
            LC_WORK format "X(100)" with frame qst-ans.
    DOWN STREAM R-STREAM with frame qst-ans.
    LC_WORK = "   ".
    display stream r-stream
            LC_WORK FORMAT "X(100)" with frame qst-ans.
    DOWN STREAM R-STREAM with frame qst-ans.
            
    FOR EACH T-QSTANS:
        ASSIGN LC_NO = T-QSTANS.UW_ANSWER
               LC_NO = (IF LC_NO = "" THEN "     " ELSE LC_NO)
               LC_QS = T-QSTANS.UW_DETAIL
               LC_WORK = LC_NO + LC_QS.
        display stream r-stream
                LC_WORK  format "x(100)" with frame qst-ans.
        DOWN STREAM R-STREAM with frame qst-ans.
    END.
    OUTPUT stream r-stream CLOSE.
    IF LC_file <> "" THEN DO:
       RUN util\ViewFilD.w (LC_file).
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
DEF BUFFER B-POLCOM     FOR POLCOM.

DEF VAR LC_STATUS AS CHAR NO-UNDO.
DEF VAR LI_retry    AS INT INIT 0 NO-UNDO.
FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
IF NOT AVAILABLE B-POLCOM THEN RETURN "ERROR".


DO TRANSACTION
        ON ERROR  UNDO, RETURN "ERROR"
        ON ENDKEY UNDO, RETURN "ERROR"
        ON STOP   UNDO, RETURN "ERROR"
        ON QUIT   UNDO, RETURN "ERROR":
    IF RETRY THEN DO:
       li_retry = li_retry + 1.
       if li_retry > 100 then do:
          UNDO, return "Could not Update Records, at least one record locked".
       end.
    END.
   FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = PI_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      IF LOCKED B-POLCOM THEN UNDO, RETRY.
                         ELSE UNDO, RETURN "ERROR".
   END.
   For EACH UWQANSWER WHERE UWQANSWER.POL_SERNO = PI_SERNO
                        AND UWQANSWER.PIN       = PI_PIN
                        AND UWQANSWER.UR_Code   = PC_UCODE:
       DELETE UWQANSWER.
   END.
   FOR EACH T-UWQSTION NO-LOCK:
       CREATE UWQANSWER.
       ASSIGN UWQANSWER.POL_SERNO = PI_SERNO
              UWQANSWER.PIN       = PI_PIN
              UWQANSWER.UR_CODE   = PC_UCODE
              UWQANSWER.QS_CODE   = T-UWQSTION.QS_CODE
              UWQANSWER.UW_ANSWER = T-UWQSTION.QS_ANSWER
              UWQANSWER.UW_detail = "".
       FOR EACH D-UWQSTION WHERE D-UWQSTION.QS_CODE = T-UWQSTION.QS_CODE NO-LOCK:
           ASSIGN UWQANSWER.UW_detail = UWQANSWER.UW_detail + "|" + 
                                        D-UWQSTION.QS_SCODE + "@" + D-UWQSTION.QS_ANSWER.
       END.
       ASSIGN UWQANSWER.UW_detail = SUBSTR(UWQANSWER.UW_detail,2).
       RELEASE UWQANSWER.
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
    /*
    DO WITH FRAME MAIN-FRAME:
        CASE T-UWQSTION.QS_Type:
             WHEN "Chr" THEN ASSIGN LC_Value:SCREEN-VALUE = PC_VALUE
                                    LC_VALUE.
             WHEN "Int" THEN ASSIGN LI_Value:SCREEN-VALUE = PC_VALUE
                                    LI_Value. 
             WHEN "Dec" THEN ASSIGN LD_Value:SCREEN-VALUE = PC_VALUE
                                    LD_Value.
             WHEN "Dat" THEN ASSIGN LD_Date:SCREEN-VALUE  = PC_VALUE
                                    LD_Date.
             WHEN "Log" THEN ASSIGN LL_Value:SCREEN-VALUE = PC_VALUE
                                    LL_Value no-error.
        END CASE.
    END.
    */
    /*
    &IF DEFINED(CHILD-VALIDATE) &THEN
     {{&CHILD-VALIDATE}}
    &ENDIF
    */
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
    DO WITH FRAME MAIN-FRAME:
        CASE T-UWQSTION.QS_Type:
             WHEN "Chr" THEN ASSIGN LC_Value:SCREEN-VALUE = PC_VALUE
                                    LC_VALUE.
             WHEN "Int" THEN ASSIGN LI_Value:SCREEN-VALUE = PC_VALUE
                                    LI_Value. 
             WHEN "Dec" THEN ASSIGN LD_Value:SCREEN-VALUE = PC_VALUE
                                    LD_Value.
             WHEN "Dat" THEN ASSIGN LD_Date:SCREEN-VALUE  = PC_VALUE
                                    LD_Date.
             WHEN "Log" THEN ASSIGN LL_Value:SCREEN-VALUE = PC_VALUE
                                    LL_Value no-error.
        END CASE.
    END.
    /*
    &IF DEFINED(CHILD-VALIDATE) &THEN
     {{&CHILD-VALIDATE}}
    &ENDIF
    */
    DO TRANSACTION
       ON ERROR UNDO, RETURN "ERROR"
       ON QUIT  UNDO, RETURN "ERROR"
       ON STOP  UNDO, RETURN "ERROR":
         FIND CURRENT T-UWQSTION EXCLUSIVE NO-WAIT NO-ERROR.
         ASSIGN T-UWQSTION.QS_ANSWER = PC_VALUE.
         FIND CURRENT T-UWQSTION NO-LOCK NO-ERROR.
    END.
return "".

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
    
    FIND CODES WHERE CODES.TBL_NAME = "_UWREQ-LINK"
                 AND CODES.CODE = PC_UCODE + "-" + POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN RETURN "ERROR".

    ASSIGN LC_QSTABLE = TRIM(CODES.ENG_SHORT).
    FIND CODES WHERE CODES.TBL_NAME = "_UWREQ-QSTION"
                  AND CODES.CODE = LC_QSTABLE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN RETURN "ERROR".
    ASSIGN LC_QSType  = TRIM(CODES.ENG_SHORT).
    
    FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
    
    ASSIGN LC_LANG = PERSONS.Cor_Lang.
    IF LC_LANG = "2" THEN DO:
       RUN LIB\GETFULL.P ("TITLE",PERSONS.PER_TITLE,LC_LANG,FALSE,OUTPUT LC_WORK).
       ASSIGN LC_INSURED = "(" + STRING(PERSONS.PIN) + ")" + LC_WORK + " " + PERSONS.Arab_Name
              LC_Prod    = PRODUCT.Arab_Desc + " (" + POLCOM.PRODUCT + "-" + STRING(POLCOM.STR_NO) + ")"
              LC_Cur     = CURRENCY.CUR_ADESC.
       DTL-BRW:MOVE-COLUMN(2,1).
    END.
    ELSE DO:
        ASSIGN LC_INSURED = PERSONS.PER_TITLE + " " + {INCL\FULLNAME.I} + " (" + STRING(PERSONS.PIN) + ")"
               LC_Prod    = PRODUCT.PROD_DESC + " (" + POLCOM.PRODUCT + "-" + STRING(POLCOM.STR_NO) + ")"
               LC_Cur     = CURRENCY.CUR_DESC.
    
    END.
    ASSIGN LC_REF = trim(POLCOM.PRODUCT) + "/" + trim(string(polcom.policy_no))
           LC_Ref:label = (if polcom.rec_type = "0" THEN "Proposal" ELSE "Contract").
    RUN FILL-TEMP.
    
    DISPLAY {&LIST-2} {&LIST-3}.
    assign B_Cancel:VISIBLE  = (P_Action <> "View")
           B_U_doc:SENSITIVE = (P_Action <> "View")
           B_D_doc:SENSITIVE = (P_Action <> "View")
           B_N_doc:SENSITIVE = (P_Action <> "View")
           Bn_Restore:SENSITIVE = (P_Action <> "View").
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
DO WITH FRAME MAIN-FRAME:

END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

