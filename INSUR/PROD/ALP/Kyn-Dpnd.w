&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-ALPDPND NO-UNDO LIKE ALPDPND.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
  The Name of the .w must be the same  saved on the TABTREE table
         File: Period.w
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER hParent  AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION AS CHAR  NO-UNDO.

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           ALPDPND    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       T-ALPDPND     /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
/* &SCOPED-DEFINE RETURN-LIST */
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */

/* PARAMETERS DEFINITIONS:                                                    */

/*DEFINE SHARED TEMP-TABLE T-ALPDPND      NO-UNDO LIKE ALPDPND.*/
{INSUR\PROD\ALP\kyn-smaalp.i}
DEFINE SHARED TEMP-TABLE T-POLCOM   NO-UNDO LIKE POLCOM.
DEFINE SHARED TEMP-TABLE T-POLSPCL  NO-UNDO LIKE POLSPCL.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF

{INSUR\PROD\ALPSTR.I "SHARED"}

DEF SHARED VAR LL_RECMODIFIED AS LOG  NO-UNDO.
DEF VAR LH_LASTENTRY    AS HANDLE   NO-UNDO.

DEF VAR LI_MAXAGE       AS INT      NO-UNDO.
DEF VAR LL_ENTRY        AS LOG      NO-UNDO.
DEF VAR LC_SELF         AS CHAR     NO-UNDO.
DEF VAR PC_MSG          AS CHAR     NO-UNDO.
DEF VAR LC_PRE_NAME     AS CHAR     NO-UNDO.
DEF VAR LD_PRE_DATE     AS DATE     NO-UNDO.
DEF VAR LD_PRE_SHARES   AS DEC      NO-UNDO.
DEF VAR LI_PRE_AGE      AS INT      NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME dpnd-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ALPDPND

/* Definitions for BROWSE dpnd-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-dpnd-BRW T-ALPDPND.Dp_Name ~
T-ALPDPND.Dp_DoBirth T-ALPDPND.Dp_Age T-ALPDPND.Dp_CvrC_pct 
&Scoped-define ENABLED-FIELDS-IN-QUERY-dpnd-BRW 
&Scoped-define QUERY-STRING-dpnd-BRW FOR EACH T-ALPDPND NO-LOCK
&Scoped-define OPEN-QUERY-dpnd-BRW OPEN QUERY dpnd-BRW FOR EACH T-ALPDPND NO-LOCK.
&Scoped-define TABLES-IN-QUERY-dpnd-BRW T-ALPDPND
&Scoped-define FIRST-TABLE-IN-QUERY-dpnd-BRW T-ALPDPND


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS dpnd-BRW B_SeqAdd B_SeqDel B_Edit RECT-150 ~
RECT-151 RECT-152 
&Scoped-Define DISPLAYED-FIELDS T-ALPDPND.Dp_Name T-ALPDPND.Dp_DoBirth ~
T-ALPDPND.Dp_CvrC_pct 
&Scoped-define DISPLAYED-TABLES T-ALPDPND
&Scoped-define FIRST-DISPLAYED-TABLE T-ALPDPND
&Scoped-Define DISPLAYED-OBJECTS F_can 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 T-ALPDPND.Dp_Name T-ALPDPND.Dp_DoBirth ~
T-ALPDPND.Dp_CvrC_pct B_Save B_Cancel RECT-150 RECT-152 
&Scoped-define List-5 dpnd-BRW T-ALPDPND.Dp_Name T-ALPDPND.Dp_DoBirth ~
T-ALPDPND.Dp_CvrC_pct B_SeqAdd B_SeqDel B_Edit RECT-151 
&Scoped-define List-6 F_can 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Undo Changes"
     FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "&Save":L 
     SIZE 5.6 BY 1.24
     FONT 4.

DEFINE BUTTON B_SeqAdd 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Dependent Add":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_SeqDel 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Dependent Delete":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE F_can AS CHARACTER FORMAT "X(256)":U INITIAL "  Not   Applicable" 
      VIEW-AS TEXT 
     SIZE 27 BY 1.1
     BGCOLOR 14 FGCOLOR 12 FONT 29 NO-UNDO.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.8 BY 1.81.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.2 BY 1.71.

DEFINE RECTANGLE RECT-152
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 43 BY 7.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY dpnd-BRW FOR 
      T-ALPDPND SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE dpnd-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS dpnd-BRW MAIN-WIN _STRUCTURED
  QUERY dpnd-BRW NO-LOCK DISPLAY
      T-ALPDPND.Dp_Name FORMAT "X(25)":U
      T-ALPDPND.Dp_DoBirth FORMAT "99/99/9999":U WIDTH 13.6
      T-ALPDPND.Dp_Age FORMAT ">>9":U WIDTH 6.2
      T-ALPDPND.Dp_CvrC_pct COLUMN-LABEL " Share %" FORMAT ">>9.99":U
            WIDTH 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 63.6 BY 9.43
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     dpnd-BRW AT ROW 2.91 COL 11.4 HELP
          "Select Reord"
     F_can AT ROW 1.48 COL 28 COLON-ALIGNED NO-LABEL
     T-ALPDPND.Dp_Name AT ROW 5.1 COL 93.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 26.4 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPDPND.Dp_DoBirth AT ROW 6.62 COL 93.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18.2 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPDPND.Dp_CvrC_pct AT ROW 8.14 COL 93.4 COLON-ALIGNED
          LABEL "% of Income" FORMAT ">>9"
          VIEW-AS FILL-IN 
          SIZE 8 BY 1.1
          BGCOLOR 15 FGCOLOR 1 
     B_SeqAdd AT ROW 3.1 COL 81.8 HELP
          "Add a New Dependent"
     B_SeqDel AT ROW 3.1 COL 96.2 HELP
          "Delete Selected Dependent Record"
     B_Edit AT ROW 3.1 COL 89 HELP
          "Edit Record"
     B_Save AT ROW 9.71 COL 95.8 HELP
          "Save Record"
     B_Cancel AT ROW 9.71 COL 104 HELP
          "Cancel Changes"
     RECT-150 AT ROW 9.48 COL 92.4
     RECT-151 AT ROW 2.91 COL 79.4
     RECT-152 AT ROW 4.76 COL 79.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.1 ROW 10
         SIZE 128.2 BY 11.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Temp-Tables and Buffers:
      TABLE: T-ALPDPND T "SHARED" NO-UNDO ims ALPDPND
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Dependant Informations"
         COLUMN             = 16.4
         ROW                = 3.67
         HEIGHT             = 20.76
         WIDTH              = 128.4
         MAX-HEIGHT         = 27.67
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 27.67
         VIRTUAL-WIDTH      = 160
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         FONT               = 0
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
                                                                        */
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME
ASSIGN MAIN-WIN = CURRENT-WINDOW.




/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB dpnd-BRW 1 MAIN-FRAME */
/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_SeqAdd IN FRAME MAIN-FRAME
   5                                                                    */
ASSIGN 
       B_SeqAdd:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_SeqDel IN FRAME MAIN-FRAME
   5                                                                    */
ASSIGN 
       B_SeqDel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE dpnd-BRW IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR FILL-IN T-ALPDPND.Dp_CvrC_pct IN FRAME MAIN-FRAME
   NO-ENABLE 1 5 EXP-LABEL EXP-FORMAT                                   */
/* SETTINGS FOR FILL-IN T-ALPDPND.Dp_DoBirth IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR FILL-IN T-ALPDPND.Dp_Name IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR FILL-IN F_can IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
/* SETTINGS FOR RECTANGLE RECT-150 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-151 IN FRAME MAIN-FRAME
   5                                                                    */
/* SETTINGS FOR RECTANGLE RECT-152 IN FRAME MAIN-FRAME
   1                                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE dpnd-BRW
/* Query rebuild information for BROWSE dpnd-BRW
     _TblList          = "Temp-Tables.T-ALPDPND"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.T-ALPDPND.Dp_Name
"T-ALPDPND.Dp_Name" ? "X(25)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ALPDPND.Dp_DoBirth
"T-ALPDPND.Dp_DoBirth" ? ? "date" ? ? ? ? ? ? no ? no no "13.6" yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T-ALPDPND.Dp_Age
"T-ALPDPND.Dp_Age" ? ? "integer" ? ? ? ? ? ? no ? no no "6.2" yes no no "U" "" ""
     _FldNameList[4]   > Temp-Tables.T-ALPDPND.Dp_CvrC_pct
"T-ALPDPND.Dp_CvrC_pct" " Share %" ? "decimal" ? ? ? ? ? ? no ? no no "12" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE dpnd-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Dependant Informations */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Dependant Informations */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   RUN CANCEL_EDIT.
   ENABLE ALL EXCEPT {&list-1} F_can WITH FRAME MAIN-FRAME.
   dpnd-BRW:REFRESH().
   APPLY "ENTRY" TO dpnd-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
  ASSIGN LL_RECMODIFIED = TRUE.
  IF AVAILABLE T-ALPDPND THEN DO:
      dpnd-BRW:REFRESH().
      RUN PRE_EDIT.
      DISABLE ALL EXCEPT {&list-1} WITH FRAME MAIN-FRAME.
      ENABLE  {&list-1} WITH FRAME MAIN-FRAME.
  END.
  ELSE ENABLE ALL EXCEPT {&list-1} WITH FRAME MAIN-FRAME.
  APPLY "ENTRY" TO T-ALPDPND.Dp_Name.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
  ENABLE ALL EXCEPT {&list-1} F_can WITH FRAME MAIN-FRAME.
  dpnd-BRW:REFRESH().
  APPLY "ENTRY" TO dpnd-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SeqAdd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SeqAdd MAIN-WIN
ON CHOOSE OF B_SeqAdd IN FRAME MAIN-FRAME /* Dependent Add */
DO:
   DEF BUFFER BT-ALPDPND FOR T-ALPDPND.
   DEF VAR li_count AS INT NO-UNDO.
   DEF VAR ld_perca AS DEC NO-UNDO.

   ASSIGN LL_RECMODIFIED = TRUE
          LI_COUNT       = 0
          LD_PERCA       = 0.
   FOR EACH BT-ALPDPND:
       ASSIGN LI_COUNT = LI_COUNT + 1
              LD_PERCA = LD_PERCA + BT-ALPDPND.Dp_CvrC_pct.
   END.
   IF LI_COUNT >=  T-STRALP.MaxNbChild THEN DO:
      MESSAGE ("Maximum Number Of Dependant Is " + TRIM(STRING(T-STRALP.MaxNbChild,">>9"))). 
      RETURN NO-APPLY.
   END.
   IF LD_PERCA >= T-SMAALP.Cvrc_pct THEN DO:
      MESSAGE "You Have Reached The Limit of: " trim(string(T-SMAALP.Cvrc_pct,">>9")).
      RETURN NO-APPLY.
   END.
   FIND LAST BT-ALPDPND NO-LOCK NO-ERROR.
   DO TRANSACTION:
        CREATE T-ALPDPND.
        ASSIGN T-ALPDPND.Pol_SerNo  = T-POLCOM.POL_SERNO
               T-ALPDPND.Dp_seq     = ((IF AVAILABLE BT-ALPDPND THEN BT-ALPDPND.Dp_seq ELSE 0) + 1)
               T-ALPDPND.Dp_Schl_Term_Age = LI_MAXAGE.
        lr_work = recid(t-alpdpnd).
        RELEASE T-ALPDPND.
   end.
   {&OPEN-QUERY-dpnd-BRW}
   /*dpnd-BRW:REFRESH().*/
   reposition dpnd-BRW to recid lr_work.
   apply "entry" to dpnd-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SeqDel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SeqDel MAIN-WIN
ON CHOOSE OF B_SeqDel IN FRAME MAIN-FRAME /* Dependent Delete */
DO:
    ASSIGN LL_RECMODIFIED = TRUE.
    IF AVAILABLE T-ALPDPND THEN DO:
      LL_Work = no.
      MESSAGE "Sure you want to Delete this Dependent...?" 
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
      DO TRANSACTION:
         DELETE T-ALPDPND.
         li_work = 1.
         for each T-ALPDPND break by T-ALPDPND.dp_seq:
             assign T-ALPDPND.dp_seq = li_work.
             li_work = li_work + 1.
         end.
      END.
   END.
   {&OPEN-QUERY-dpnd-BRW}
   APPLY "ENTRY" TO dpnd-BRW.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME dpnd-BRW
&Scoped-define SELF-NAME dpnd-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dpnd-BRW MAIN-WIN
ON ENTRY OF dpnd-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dpnd-BRW MAIN-WIN
ON VALUE-CHANGED OF dpnd-BRW IN FRAME MAIN-FRAME
DO:
    IF AVAILABLE T-ALPDPND THEN DO:
        DISABLE {&list-1} WITH FRAME MAIN-FRAME.
        DISPLAY {&LIST-1} WITH FRAME MAIN-FRAME.
    END.
    ELSE DO:
        HIDE {&LIST-1} IN FRAME MAIN-FRAME.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPDPND.Dp_CvrC_pct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPDPND.Dp_CvrC_pct MAIN-WIN
ON LEAVE OF T-ALPDPND.Dp_CvrC_pct IN FRAME MAIN-FRAME /* % of Income */
DO:
   ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
   IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   RUN INSUR\PROD\alp\KYN-VAL.P(LC_SELF,OUTPUT PC_MSG).
   IF PC_MSG <> "" THEN DO:
       MESSAGE PC_MSG.
       RETURN NO-APPLY.
   END.
   dpnd-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPDPND.Dp_DoBirth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPDPND.Dp_DoBirth MAIN-WIN
ON LEAVE OF T-ALPDPND.Dp_DoBirth IN FRAME MAIN-FRAME /* Date of Birth */
DO:
   DEF VAR LD_DATE     AS DATE     NO-UNDO.
   ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN ld_date        = date(T-ALPDPND.Dp_DoBirth:screen-value) no-error.
   if ld_date <> ? then do:
      RUN lib\CMP-Age.p (ld_date, T-POLCOM.Inception, T-SMAALP.AgeCompMthod,
                        OUTPUT T-ALPDPND.Dp_age).
      assign T-ALPDPND.Dp_age:screen-value in browse DPND-BRW = STRING(T-ALPDPND.Dp_age).
   END.
   ELSE ASSIGN T-ALPDPND.Dp_DoBirth:screen-value in browse DPND-BRW = ""
               T-ALPDPND.Dp_age:screen-value in browse DPND-BRW = "".
   ASSIGN T-ALPDPND.Dp_DoBirth
          T-ALPDPND.Dp_age.
   IF T-ALPDPND.Dp_DoBirth > TODAY OR T-ALPDPND.Dp_DoBirth < 01/01/1900 THEN DO:
      MESSAGE ("Invalid Date of Birth"). 
      RETURN NO-APPLY.
   END.
   
   IF T-ALPDPND.Dp_age >= t-ALPDPND.Dp_Schl_Term_Age THEN DO:
      MESSAGE ("Dependand age should not exceed: " + TRIM(STRING(t-ALPDPND.Dp_Schl_Term_Age,">9"))). 
      RETURN NO-APPLY.
   END.
   
   dpnd-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPDPND.Dp_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPDPND.Dp_Name MAIN-WIN
ON LEAVE OF T-ALPDPND.Dp_Name IN FRAME MAIN-FRAME /* Name */
DO:
   IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
   ASSIGN {&SELF-NAME}.
   IF TRIM({&SELF-NAME}) = "" THEN DO:
      MESSAGE "Dependand name is required".
      RETURN NO-APPLY.
   END.
   dpnd-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE DO:
    IF P_ACTION <> "VIEW" THEN DO:
       LH_LASTENTRY = FOCUS:HANDLE.
       IF VALID-HANDLE(LH_LASTENTRY) AND LH_LASTENTRY:TYPE <> "FRAME" THEN DO:
          APPLY "LEAVE" TO LH_LASTENTRY.
       END.
    END.
    RUN CLOSE_PROG.
    RUN disable_UI.
END.
/*
ON ENTRY ANYWHERE DO:
   LH_LASTENTRY = SELF.
END.
*/
/**** to apply leave on the radio buttons, combo boxes, check boxes**********/
&IF DEFINED(RETURN-LIST) > 0 &THEN
ON RETURN OF {&RETURN-LIST} DO:
   Assign {&SELF}.
   APPLY "TAB" TO SELF.
END.
&ENDIF

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   
   RUN InitializeVariables.
   RUN enable_UI.
   RUN InitializeWindow.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN WAIT-FOR CLOSE OF THIS-PROCEDURE.
   ELSE DO:
       APPLY "ENTRY" TO FRAME MAIN-FRAME.
       RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CANCEL_EDIT MAIN-WIN 
PROCEDURE CANCEL_EDIT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF AVAILABLE T-ALPDPND THEN ASSIGN T-ALPDPND.Dp_Name     = LC_PRE_NAME  
                                   T-ALPDPND.Dp_DoBirth  = LD_PRE_DATE
                                   T-ALPDPND.Dp_Age      = LI_PRE_AGE
                                   T-ALPDPND.Dp_CvrC_pct = LD_PRE_SHARES.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CLOSE_PROG MAIN-WIN 
PROCEDURE CLOSE_PROG :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF P_ACTION = "VIEW" THEN RETURN "".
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
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Dsply_Dpnd MAIN-WIN 
PROCEDURE Dsply_Dpnd :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-T-ALPDPND FOR T-ALPDPND.
    IF T-SMAALP.CvrC_pct <> 0 THEN DO:
        ASSIGN LI_MAXAGE = T-SMAALP.MAX_CHILD.
        HIDE {&list-6} IN FRAME MAIN-FRAME.
        FIND FIRST B-T-ALPDPND WHERE B-T-ALPDPND.POL_SERNO = T-POLCOM.POL_SERNO 
                                 NO-LOCK NO-ERROR.
        IF AVAILABLE B-T-ALPDPND THEN do:
           /*HIDE {&list-6} IN FRAME MAIN-FRAME.*/
            {&OPEN-QUERY-dpnd-BRW}
        END.
    END.
    ELSE DO:
        DISABLE {&list-5} WITH FRAME main-frame.
        VIEW {&list-6} IN FRAME main-frame.
    END.
   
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
  DISPLAY F_can 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ALPDPND THEN 
    DISPLAY T-ALPDPND.Dp_Name T-ALPDPND.Dp_DoBirth T-ALPDPND.Dp_CvrC_pct 
      WITH FRAME MAIN-FRAME.
  ENABLE dpnd-BRW B_SeqAdd B_SeqDel B_Edit RECT-150 RECT-151 RECT-152 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeVariables MAIN-WIN 
PROCEDURE InitializeVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    FIND FIRST T-POLCOM SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    IF p_action <> "view"  THEN DO:
       FOR EACH t-alpdpnd:
           RUN lib\CMP-Age.p (T-ALPDPND.Dp_DoBirth, T-POLCOM.Inception, T-SMAALP.AgeCompMthod,
                              OUTPUT T-ALPDPND.Dp_age).
           ASSIGN T-ALPDPND.Dp_Schl_Term_Age =  T-SMAALP.MAX_CHILD.
       END.
    END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeWindow MAIN-WIN 
PROCEDURE InitializeWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    RUN Dsply_Dpnd.
    DISABLE {&list-1} WITH FRAME MAIN-FRAME.
    APPLY "ENTRY" TO dpnd-BRW.
    IF P_ACTION = "VIEW" THEN DISABLE ALL EXCEPT dpnd-BRW WITH FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PRE_EDIT MAIN-WIN 
PROCEDURE PRE_EDIT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF AVAILABLE T-ALPDPND THEN ASSIGN LC_PRE_NAME   = T-ALPDPND.Dp_Name
                                   LD_PRE_DATE   = T-ALPDPND.Dp_DoBirth
                                   LI_PRE_AGE    = T-ALPDPND.Dp_Age
                                   LD_PRE_SHARES = T-ALPDPND.Dp_CvrC_pct.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

