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
{INCL\DQ-LOOKUP.I}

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
DEF VAR LI_PRE_SAGE     AS INT      NO-UNDO.
DEF VAR LD_PRE_SCHL     AS DEC      NO-UNDO.
DEF VAR LI_PRE_UAGE     AS INT      NO-UNDO.
DEF VAR LD_PRE_UNIV     AS DEC      NO-UNDO.
DEF VAR LD_TUITION      AS DEC      NO-UNDO.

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
T-ALPDPND.Dp_DoBirth T-ALPDPND.Dp_Age max(F_strt_Age - T-ALPDPND.Dp_Age,0) ~
T-ALPDPND.Dp_Schooling T-ALPDPND.Dp_unv_yr T-ALPDPND.Dp_university 
&Scoped-define ENABLED-FIELDS-IN-QUERY-dpnd-BRW 
&Scoped-define QUERY-STRING-dpnd-BRW FOR EACH T-ALPDPND NO-LOCK
&Scoped-define OPEN-QUERY-dpnd-BRW OPEN QUERY dpnd-BRW FOR EACH T-ALPDPND NO-LOCK.
&Scoped-define TABLES-IN-QUERY-dpnd-BRW T-ALPDPND
&Scoped-define FIRST-TABLE-IN-QUERY-dpnd-BRW T-ALPDPND


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS F_strt_Age tg-uni_VAR dpnd-BRW B_SeqAdd ~
B_Edit B_SeqDel RECT-150 RECT-151 RECT-152 
&Scoped-Define DISPLAYED-FIELDS T-ALPDPND.Dp_Name T-ALPDPND.Dp_DoBirth ~
T-ALPDPND.Dp_Schooling T-ALPDPND.Dp_unv_yr T-ALPDPND.Dp_university 
&Scoped-define DISPLAYED-TABLES T-ALPDPND
&Scoped-define FIRST-DISPLAYED-TABLE T-ALPDPND
&Scoped-Define DISPLAYED-OBJECTS F_strt_Age tg-uni_VAR F_schl F_uni 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RECT-153 RECT-154 RECT-155 F_schl T-ALPDPND.Dp_Name ~
T-ALPDPND.Dp_DoBirth T-ALPDPND.Dp_Schooling T-ALPDPND.Dp_unv_yr ~
T-ALPDPND.Dp_university B_Save B_Cancel F_uni RECT-150 
&Scoped-define List-2 tg-uni_VAR 
&Scoped-define List-3 tg-uni_VAR 
&Scoped-define List-4 tg-uni_VAR 
&Scoped-define List-5 RECT-153 RECT-154 RECT-155 F_schl dpnd-BRW B_SeqAdd ~
B_Edit B_SeqDel T-ALPDPND.Dp_Name T-ALPDPND.Dp_DoBirth ~
T-ALPDPND.Dp_Schooling T-ALPDPND.Dp_unv_yr T-ALPDPND.Dp_university F_uni 
&Scoped-define List-6 tg-uni_VAR 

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

DEFINE VARIABLE F_schl AS CHARACTER FORMAT "X(256)":U INITIAL "Schooling" 
      VIEW-AS TEXT 
     SIZE 13.2 BY .86
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_strt_Age AS INTEGER FORMAT ">>9" INITIAL 0 
     LABEL "Starting Age" 
     VIEW-AS FILL-IN 
     SIZE 10.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_uni AS CHARACTER FORMAT "X(256)":U INITIAL "University" 
      VIEW-AS TEXT 
     SIZE 13.2 BY .86
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-150
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 8.4 BY 2.71.

DEFINE RECTANGLE RECT-151
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 27.2 BY 1.71.

DEFINE RECTANGLE RECT-152
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.8 BY 1.71.

DEFINE RECTANGLE RECT-153
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32.8 BY 2.62.

DEFINE RECTANGLE RECT-154
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32 BY 2.62.

DEFINE RECTANGLE RECT-155
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.4 BY 1.57.

DEFINE VARIABLE tg-uni_VAR AS LOGICAL INITIAL no 
     LABEL "Variable" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY .71
     FGCOLOR 0  NO-UNDO.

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
      max(F_strt_Age - T-ALPDPND.Dp_Age,0) COLUMN-LABEL " #Years" FORMAT ">9":U
            WIDTH 8
      T-ALPDPND.Dp_Schooling COLUMN-LABEL "Tuition" FORMAT ">,>>>,>>>,>>9.99":U
      T-ALPDPND.Dp_unv_yr COLUMN-LABEL "#Years" FORMAT ">9":U WIDTH 8
      T-ALPDPND.Dp_university COLUMN-LABEL "Tuition" FORMAT ">,>>>,>>>,>>9.99":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 104.8 BY 6.67
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .62.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     F_strt_Age AT ROW 1.71 COL 25 COLON-ALIGNED HELP
          "Starts At Age"
     tg-uni_VAR AT ROW 1.91 COL 39.8
     F_schl AT ROW 10.14 COL 36.4 COLON-ALIGNED NO-LABEL
     dpnd-BRW AT ROW 3.1 COL 9.6 HELP
          "Select Reord"
     B_SeqAdd AT ROW 3.14 COL 2.2 HELP
          "Add a New Dependent"
     B_Edit AT ROW 4.57 COL 2.2 HELP
          "Edit Record"
     B_SeqDel AT ROW 5.95 COL 2.2 HELP
          "Delete Selected Dependent Record"
     T-ALPDPND.Dp_Name AT ROW 10.14 COL 7 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 26.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPDPND.Dp_DoBirth AT ROW 11.33 COL 15 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPDPND.Dp_Schooling AT ROW 11.33 COL 45.8 COLON-ALIGNED
          LABEL "Tuition"
          VIEW-AS FILL-IN 
          SIZE 21.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPDPND.Dp_unv_yr AT ROW 10.14 COL 92.6 COLON-ALIGNED
          LABEL "#Years"
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     T-ALPDPND.Dp_university AT ROW 11.33 COL 78.8 COLON-ALIGNED
          LABEL "Tuition"
          VIEW-AS FILL-IN 
          SIZE 21.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     B_Save AT ROW 10.05 COL 107.4 HELP
          "Save Record"
     B_Cancel AT ROW 11.33 COL 107.6 HELP
          "Cancel Changes"
     F_uni AT ROW 10.14 COL 70 COLON-ALIGNED NO-LABEL
     RECT-153 AT ROW 9.95 COL 37.4
     RECT-154 AT ROW 9.95 COL 71.2
     RECT-155 AT ROW 1.43 COL 9.8
     RECT-150 AT ROW 9.95 COL 106.2
     RECT-151 AT ROW 1.48 COL 57
     RECT-152 AT ROW 1.48 COL 83.8
     "Schooling" VIEW-AS TEXT
          SIZE 11.6 BY .91 AT ROW 1.95 COL 63
          FGCOLOR 1 
     "University" VIEW-AS TEXT
          SIZE 12.2 BY .67 AT ROW 1.1 COL 11
          FGCOLOR 1 
     "University" VIEW-AS TEXT
          SIZE 13.8 BY .91 AT ROW 1.95 COL 88.6
          FGCOLOR 1 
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
         COLUMN             = 61
         ROW                = 12.24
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
/* BROWSE-TAB dpnd-BRW F_schl MAIN-FRAME */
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
/* SETTINGS FOR FILL-IN T-ALPDPND.Dp_DoBirth IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR FILL-IN T-ALPDPND.Dp_Name IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR FILL-IN T-ALPDPND.Dp_Schooling IN FRAME MAIN-FRAME
   NO-ENABLE 1 5 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN T-ALPDPND.Dp_university IN FRAME MAIN-FRAME
   NO-ENABLE 1 5 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN T-ALPDPND.Dp_unv_yr IN FRAME MAIN-FRAME
   NO-ENABLE 1 5 EXP-LABEL                                              */
/* SETTINGS FOR FILL-IN F_schl IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR FILL-IN F_uni IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR RECTANGLE RECT-150 IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-153 IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR RECTANGLE RECT-154 IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR RECTANGLE RECT-155 IN FRAME MAIN-FRAME
   NO-ENABLE 1 5                                                        */
/* SETTINGS FOR TOGGLE-BOX tg-uni_VAR IN FRAME MAIN-FRAME
   2 3 4 6                                                              */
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
     _FldNameList[4]   > "_<CALC>"
"max(F_strt_Age - T-ALPDPND.Dp_Age,0)" " #Years" ">9" ? ? ? ? ? ? ? no ? no no "8" yes no no "U" "" ""
     _FldNameList[5]   > Temp-Tables.T-ALPDPND.Dp_Schooling
"T-ALPDPND.Dp_Schooling" "Tuition" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > Temp-Tables.T-ALPDPND.Dp_unv_yr
"T-ALPDPND.Dp_unv_yr" "#Years" ? "integer" ? ? ? ? ? ? no ? no no "8" yes no no "U" "" ""
     _FldNameList[7]   > Temp-Tables.T-ALPDPND.Dp_university
"T-ALPDPND.Dp_university" "Tuition" ? "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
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
   ENABLE ALL EXCEPT {&list-1} WITH FRAME MAIN-FRAME.
   F_strt_Age:SENSITIVE = YES.
   dpnd-BRW:REFRESH().
   APPLY "ENTRY" TO dpnd-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
  ASSIGN LL_RECMODIFIED = TRUE
         F_strt_Age:SENSITIVE = NO.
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
  ASSIGN T-ALPDPND.Dp_Schl_Term_Age = F_strt_Age + T-ALPDPND.Dp_Age.
  ENABLE ALL EXCEPT {&list-1} WITH FRAME MAIN-FRAME.
  F_strt_Age:SENSITIVE = YES.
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
          LD_PERCA       = 0
          F_strt_Age:SENSITIVE = NO.
   FOR EACH BT-ALPDPND:
       ASSIGN LI_COUNT = LI_COUNT + 1.
/*               LD_PERCA = LD_PERCA + BT-ALPDPND.Dp_CvrC_pct. */
   END.
   IF LI_COUNT >=  T-STRALP.MaxNbChild THEN DO:
      MESSAGE ("Maximum Number Of Dependant Is " + TRIM(STRING(T-STRALP.MaxNbChild,">>9"))). 
      RETURN NO-APPLY.
   END.
/*    IF LD_PERCA >= T-SMAALP.Cvrc_pct THEN DO:                                           */
/*       MESSAGE "You Have Reached The Limit of: " trim(string(T-SMAALP.Cvrc_pct,">>9")). */
/*       RETURN NO-APPLY.                                                                 */
/*    END.                                                                                */
   FIND LAST BT-ALPDPND NO-LOCK NO-ERROR.
   DO TRANSACTION:
        CREATE T-ALPDPND.
        ASSIGN T-ALPDPND.Pol_SerNo  = T-POLCOM.POL_SERNO
               T-ALPDPND.Dp_seq     = ((IF AVAILABLE BT-ALPDPND THEN BT-ALPDPND.Dp_seq ELSE 0) + 1).
/*                T-ALPDPND.Dp_Schl_Term_Age = LI_MAXAGE. */
        lr_work = recid(t-alpdpnd).
        RELEASE T-ALPDPND.
   end.
   {&OPEN-QUERY-dpnd-BRW}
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
   APPLY "VALUE-CHANGED" TO DPND-BRW.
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
    /*IF T-ALPDPND.Dp_age >= t-ALPDPND.Dp_Schl_Term_Age THEN DO:                                        */
       /*MESSAGE ("Dependand age should not exceed: " + TRIM(STRING(t-ALPDPND.Dp_Schl_Term_Age,">9"))). */
       /*RETURN NO-APPLY.                                                                               */
    /*END.                                                                                              */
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


&Scoped-define SELF-NAME T-ALPDPND.Dp_Schooling
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPDPND.Dp_Schooling MAIN-WIN
ON LEAVE OF T-ALPDPND.Dp_Schooling IN FRAME MAIN-FRAME /* Tuition */
DO:
   ASSIGN LL_RECMODIFIED = TRUE
          {&SELF-NAME}.
   dpnd-BRW:REFRESH().  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPDPND.Dp_university
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPDPND.Dp_university MAIN-WIN
ON LEAVE OF T-ALPDPND.Dp_university IN FRAME MAIN-FRAME /* Tuition */
DO:
   ASSIGN LL_RECMODIFIED = TRUE
          {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
       MESSAGE "University Tuition Cannot Be Zero".
       RETURN NO-APPLY.
   END.
   dpnd-BRW:REFRESH().  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-ALPDPND.Dp_unv_yr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-ALPDPND.Dp_unv_yr MAIN-WIN
ON LEAVE OF T-ALPDPND.Dp_unv_yr IN FRAME MAIN-FRAME /* #Years */
DO:
   ASSIGN LL_RECMODIFIED = TRUE
          {&SELF-NAME}.
   dpnd-BRW:REFRESH().  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_strt_Age
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_strt_Age MAIN-WIN
ON LEAVE OF F_strt_Age IN FRAME MAIN-FRAME /* Starting Age */
DO:
  ASSIGN LC_SELF = SELF:TABLE + "." + SELF:NAME.
  IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&self-name}
         T-SMAALP.MAX_CHILD = F_strt_Age.
  RUN UPDATE_DEPND.
  IF AVAILABLE t-alpdpnd THEN dpnd-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME tg-uni_VAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL tg-uni_VAR MAIN-WIN
ON VALUE-CHANGED OF tg-uni_VAR IN FRAME MAIN-FRAME /* Variable */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    IF T-SMAALP.VARRATE = 0 THEN ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING(NO)
                                        {&SELF-NAME}.
    ASSIGN {&SELF-NAME}
           T-SMAALP.CvrC_var = (IF {&SELF-NAME} THEN T-SMAALP.VarRate ELSE 0).
    RUN UPDATE_DEPND.
    APPLY "ENTRY" TO DPND-BRW.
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
IF AVAILABLE T-ALPDPND THEN 
    ASSIGN T-ALPDPND.Dp_Name          = LC_PRE_NAME  
           T-ALPDPND.Dp_DoBirth       = LD_PRE_DATE
           T-ALPDPND.Dp_Age           = LI_PRE_AGE
           T-ALPDPND.Dp_CvrC_pct      = LD_PRE_SHARES
           T-ALPDPND.Dp_Schl_Term_Age = LI_PRE_SAGE
           T-ALPDPND.Dp_Schooling     = LD_PRE_SCHL
           T-ALPDPND.Dp_unv_yr        = LI_PRE_UAGE
           T-ALPDPND.Dp_university    = LD_PRE_UNIV.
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
DEF VAR LD_TUITIONS     AS DEC      NO-UNDO.
DEF VAR LI_ACC_AMT AS DEC NO-UNDO.

IF P_ACTION = "VIEW" THEN RETURN "".
RUN UPDATE_DEPND.
ASSIGN T-SMAALP.CvrC_var  = (IF tg-uni_VAR THEN T-SMAALP.VarRate ELSE 0)
       T-SMAALP.MAX_CHILD = F_strt_Age
       T-SMAALP.Acc_amt   = (IF T-SMAALP.CVR_DTHACC THEN min(LD_TUITION,T-STRALP.AccdMaxAmt) ELSE 0).

ASSIGN LD_TUITIONS = 0.
    FOR EACH t-alpdpnd:
            ASSIGN LD_TUITIONS = LD_TUITIONS + T-ALPDPND.Dp_university.
    END.
    LI_ACC_AMT  = DEC(DQ-LOOKUP("ORG_ACC_AMT", T-SMAALP.AMND_DATA, STRING(T-STRALP.AccdMaxAmt), "=|")).
    T-STRALP.AccdMaxAmt = MAX(LI_ACC_AMT,T-STRALP.AccdMaxAmt).

ASSIGN T-SMAALP.Acc_amt = (IF T-SMAALP.CVR_DTHACC THEN min(LD_TUITIONS,T-STRALP.AccdMaxAmt) ELSE 0).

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
        FIND FIRST B-T-ALPDPND WHERE B-T-ALPDPND.POL_SERNO = T-POLCOM.POL_SERNO 
                                 NO-LOCK NO-ERROR.
        IF AVAILABLE B-T-ALPDPND THEN do:
           /*HIDE {&list-6} IN FRAME MAIN-FRAME.*/
            {&OPEN-QUERY-dpnd-BRW}
        END.
    END.
    ELSE DO:
        DISABLE {&list-5} WITH FRAME main-frame.
        /*VIEW {&list-6} IN FRAME main-frame.*/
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
  DISPLAY F_strt_Age tg-uni_VAR F_schl F_uni 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-ALPDPND THEN 
    DISPLAY T-ALPDPND.Dp_Name T-ALPDPND.Dp_DoBirth T-ALPDPND.Dp_Schooling 
          T-ALPDPND.Dp_unv_yr T-ALPDPND.Dp_university 
      WITH FRAME MAIN-FRAME.
  ENABLE F_strt_Age tg-uni_VAR dpnd-BRW B_SeqAdd B_Edit B_SeqDel RECT-150 
         RECT-151 RECT-152 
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
DEF VAR LI_MIN      AS INT      NO-UNDO.
DEF VAR LL_ONE      AS LOG      NO-UNDO.
    FIND FIRST T-POLCOM SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    ASSIGN tg-uni_VAR = (IF T-SMAALP.VarRate = 0 THEN NO ELSE T-SMAALP.CvrC_var <> 0)
           F_strt_Age = T-SMAALP.MAX_CHILD.

     /*IF p_action <> "view"  THEN DO:  */
       FOR EACH t-alpdpnd:
           IF p_action <> "view"  THEN
                RUN lib\CMP-Age.p (T-ALPDPND.Dp_DoBirth, T-POLCOM.Inception, T-SMAALP.AgeCompMthod,
                                   OUTPUT T-ALPDPND.Dp_age).
           /*ASSIGN F_strt_Age = T-ALPDPND.Dp_unv_st_Age.*/
       END.
     /*END.*/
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
    /*RUN Dsply_Dpnd.*/
    {&OPEN-QUERY-dpnd-BRW}
    DISABLE {&list-1} WITH FRAME MAIN-FRAME.
    APPLY "ENTRY" TO dpnd-BRW.
    ASSIGN tg-uni_VAR:SENSITIVE = (T-SMAALP.VarRate <> 0).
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
IF AVAILABLE T-ALPDPND THEN 
    ASSIGN LC_PRE_NAME   = T-ALPDPND.Dp_Name
           LD_PRE_DATE   = T-ALPDPND.Dp_DoBirth
           LI_PRE_AGE    = T-ALPDPND.Dp_Age
           LI_PRE_SAGE   = T-ALPDPND.Dp_Schl_Term_Age 
           LD_PRE_SCHL   = T-ALPDPND.Dp_Schooling 
           LI_PRE_UAGE   = T-ALPDPND.Dp_unv_yr 
           LD_PRE_UNIV   = T-ALPDPND.Dp_university.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UPDATE_DEPND MAIN-WIN 
PROCEDURE UPDATE_DEPND :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER B-T-ALPDPND FOR T-ALPDPND.
    ASSIGN LD_TUITION  = 0.
FOR EACH B-T-ALPDPND:
    ASSIGN B-T-ALPDPND.Dp_Schl_Term_Age = F_strt_Age
           /*B-T-ALPDPND.Dp_Schl_Term_Age = F_strt_Age - B-T-ALPDPND.Dp_Age*/
           B-T-ALPDPND.Dp_unv_st_Age    = F_strt_Age
           B-T-ALPDPND.Dp_unv_var       = T-SMAALP.CvrC_var /*T-SMAALP.CvrE_var*/
           LD_TUITION                   = LD_TUITION + T-ALPDPND.Dp_university.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

