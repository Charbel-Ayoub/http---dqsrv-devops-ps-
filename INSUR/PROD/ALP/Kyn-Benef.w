&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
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
DEFINE INPUT PARAMETER hParent AS HANDLE.
DEFINE INPUT PARAMETER P_ACTION AS CHAR.

/* Local Variable Definitions ---                                       */
&SCOPED-DEFINE MODULE           BENEF    /* Change to desired module name*/
&SCOPED-DEFINE MAIN-TABLE       POLSPCL      /* Change to desired main table */
/* &SCOPED-DEFINE MANDATORY-LIST */
&SCOPED-DEFINE RETURN-LIST      rs-opt, TG-Irrecv
&SCOPED-DEFINE CAPS-LIST        
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE B-CANCEL         yes
&SCOPED-DEFINE MAX-CHAR-SIZE    240
&SCOPED-DEFINE MAX-NBR-LINES    4
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14
&SCOPED-DEFINE RELAT-LBL        " Relation: "
&SCOPED-DEFINE DOB-LBL          (IF PERSONS.COR_LANG = "1" THEN " NEE LE: " ELSE " Born on: ")
&SCOPED-DEFINE SHARE-LBL        (IF PERSONS.COR_LANG = "1" THEN " Pct: " ELSE " With Share: ")
{incl\TM-InitX.i}
{incl\GetProg.i}            /* Forward Declaration */

/* PARAMETERS DEFINITIONS:                                                    */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

&ELSE
    {incl\UIBisRUN.i}
&ENDIF

{INCL\DQ-LOOKUP.I}

{INSUR\PROD\ALP\kyn-smaalp.i}
DEF SHARED TEMP-TABLE t-polcom NO-UNDO LIKE polcom.
DEFINE SHARED TEMP-TABLE T-POLSPCL  NO-UNDO LIKE POLSPCL.
/*DEFINE SHARED TEMP-TABLE TT-POLSPCL NO-UNDO LIKE POLSPCL.*/

DEF SHARED VAR LL_RECMODIFIED AS LOG      NO-UNDO.
DEF VAR LH_LASTENTRY          AS HANDLE   NO-UNDO.

/* DEF VAR P_EDUCT               AS LOG      NO-UNDO. */
DEF VAR LR_RecID              AS RECID    NO-UNDO.
DEF VAR LC_relation           AS CHAR     NO-UNDO.

DEFINE SHARED TEMP-TABLE T-ALPDPND  NO-UNDO LIKE ALPDPND.
DEFINE TEMP-TABLE T-benef NO-UNDO
       FIELD bf-key    as int  LABEL "Seq."      FORMAT ">9"
       FIELD bf-Name  AS CHAR LABEL "Name"       FORMAT "X(57)"
       FIELD bf-relat  AS CHAR LABEL "Relation"  FORMAT "X(25)"
       FIELD bf-dob    AS DATE LABEL "  Date of Birth" FORMAT "99/99/9999"
       FIELD bf-Share AS DEC LABEL "  Share %" FORMAT ">>9.99"
       .

DEF BUFFER BT-BENEF     FOR T-BENEF.
DEF VAR LD_TOTSHARE     AS DEC      NO-UNDO.
DEF VAR LC_BENEFICIARY  AS CHAR     NO-UNDO.
DEF VAR LC_PRE_NAME     AS CHAR     NO-UNDO.
DEF VAR LD_PRE_DATE     AS DATE     NO-UNDO.
DEF VAR LD_PRE_SHARES   AS DEC      NO-UNDO.
DEF VAR LC_PRE_RELATION AS CHAR     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME benf-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-benef

/* Definitions for BROWSE benf-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-benf-BRW T-benef.bf-key T-benef.bf-Name T-benef.bf-relat T-benef.bf-dob T-benef.bf-Share /*   
&Scoped-define ENABLED-FIELDS-IN-QUERY-benf-BRW */ /* ~
T-benef.bf-Name  */ /* ~
T-benef.bf-relat */ /* ~
T-benef.bf-dob  */ /* ~
T-benef.bf-Share */   
&Scoped-define ENABLED-TABLES-IN-QUERY-benf-BRW T-benef
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-benf-BRW T-benef
&Scoped-define SELF-NAME benf-BRW
&Scoped-define QUERY-STRING-benf-BRW FOR EACH T-benef
&Scoped-define OPEN-QUERY-benf-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-benef.
&Scoped-define TABLES-IN-QUERY-benf-BRW T-benef
&Scoped-define FIRST-TABLE-IN-QUERY-benf-BRW T-benef


/* Definitions for FRAME MAIN-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add B_Edit B_Sort B_Del rs-opt ~
Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText LC_Irrevocable TG-Irrecv ~
benf-BRW LC_Str_Beneficiary LC_Free_Beneficiary 
&Scoped-Define DISPLAYED-OBJECTS rs-opt LC_Irrevocable TG-Irrecv ~
LC_Str_Beneficiary LC_Free_Beneficiary F_name F_relation F_dob F_share 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 F_name F_relation F_dob F_share B_Save B_Cancel 
&Scoped-define List-2 rs-opt 
&Scoped-define List-3 B_Add B_Edit B_Sort B_Del rs-opt LC_Irrevocable ~
TG-Irrecv benf-BRW 
&Scoped-define List-5 rs-opt TG-Irrecv LC_Str_Beneficiary ~
LC_Free_Beneficiary 
&Scoped-define List-6 benf-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AppendUserText 
     LABEL "Append File..." 
     SIZE 15 BY 1.14 TOOLTIP "Append User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_LoadUserText 
     LABEL "Load File..." 
     SIZE 15 BY 1.14 TOOLTIP "Load User-Defined Text file"
     FONT 4.

DEFINE BUTTON Bn_SaveUserText 
     LABEL "Save File..." 
     SIZE 15 BY 1.14 TOOLTIP "Load User-Defined Text file"
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a New Limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Undo Changes"
     FONT 4.

DEFINE BUTTON B_Del 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete Limit"
     BGCOLOR 8 .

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

DEFINE BUTTON B_Sort 
     IMAGE-UP FILE "icons\sort_u":U
     IMAGE-DOWN FILE "icons\sort_d":U
     IMAGE-INSENSITIVE FILE "icons\sort_h":U
     LABEL "Sort":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Sort Limits"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Free_Beneficiary AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 117.4 BY 6.81 TOOLTIP "Beneficiary Clause"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Str_Beneficiary AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 117.4 BY 6.81 TOOLTIP "Beneficiary Clause"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE F_dob AS DATE FORMAT "99/99/9999":U 
     LABEL "DOB" 
     VIEW-AS FILL-IN 
     SIZE 14.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_name AS CHARACTER FORMAT "X(20)":U 
     LABEL "Name" 
     VIEW-AS FILL-IN 
     SIZE 24.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_relation AS CHARACTER FORMAT "X(25)":U 
     LABEL "Relation" 
     VIEW-AS FILL-IN 
     SIZE 30.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE F_share AS DECIMAL FORMAT ">>9":U INITIAL 0 
     LABEL "Share" 
     VIEW-AS FILL-IN 
     SIZE 7.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Irrevocable AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 26.6 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE rs-opt AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Free Text", "F",
"Standard Options", "S",
"Nominated Benefiary", "N"
     SIZE 25.8 BY 2.24 TOOLTIP "Select Option"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE TG-Irrecv AS LOGICAL INITIAL no 
     LABEL "Irrevocable" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .81 TOOLTIP "Is Beneficiary Irrevocable?"
     FGCOLOR 12 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY benf-BRW FOR 
      T-benef SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE benf-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS benf-BRW MAIN-WIN _FREEFORM
  QUERY benf-BRW DISPLAY
      T-benef.bf-key   COLUMN-FONT 4
      T-benef.bf-Name   COLUMN-FONT 4 
      T-benef.bf-relat  COLUMN-FONT 4 
      T-benef.bf-dob    COLUMN-FONT 4
      T-benef.bf-Share  COLUMN-FONT 4
/*   ENABLE                */
/*       T-benef.bf-Name   */
/*       T-benef.bf-relat  */
/*       T-benef.bf-dob    */
/*       T-benef.bf-Share  */
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 117.4 BY 6.81
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Add AT ROW 1.05 COL 89.2 HELP
          "New Limit"
     B_Edit AT ROW 1.05 COL 95.8 HELP
          "Edit Record"
     B_Sort AT ROW 1.05 COL 101.8 HELP
          "Sort Limits"
     B_Del AT ROW 1.05 COL 108.4 HELP
          "Delete Limit"
     rs-opt AT ROW 1.14 COL 6.6 NO-LABEL
     Bn_LoadUserText AT ROW 2.33 COL 77.6 HELP
          "Load User-Defined Text File"
     Bn_AppendUserText AT ROW 2.33 COL 93.2 HELP
          "Append User-Defined Text File"
     Bn_SaveUserText AT ROW 2.33 COL 108.6 HELP
          "Save User-Defined Text File"
     LC_Irrevocable AT ROW 2.38 COL 47.2 COLON-ALIGNED NO-LABEL
     TG-Irrecv AT ROW 2.52 COL 33.4
     benf-BRW AT ROW 3.57 COL 6.4
     LC_Str_Beneficiary AT ROW 3.57 COL 6.8 HELP
          "Enter Beneficiary clause" NO-LABEL
     LC_Free_Beneficiary AT ROW 3.57 COL 6.8 HELP
          "Enter Beneficiary clause" NO-LABEL
     F_name AT ROW 10.52 COL 12.4 COLON-ALIGNED
     F_relation AT ROW 10.52 COL 49.8 COLON-ALIGNED
     F_dob AT ROW 10.52 COL 89.4 COLON-ALIGNED
     F_share AT ROW 10.52 COL 114.4 COLON-ALIGNED
     B_Save AT ROW 11.67 COL 109.6 HELP
          "Save Record"
     B_Cancel AT ROW 11.67 COL 117.8 HELP
          "Cancel Changes"
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1.2 ROW 10
         SIZE 128.2 BY 12.05
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* SUPPRESS Window definition (used by the UIB) 
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Beneficiary Informations"
         COLUMN             = 35
         ROW                = 6.62
         HEIGHT             = 21.1
         WIDTH              = 128.6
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
                                                                        */
/* BROWSE-TAB benf-BRW TG-Irrecv MAIN-FRAME */
/* SETTINGS FOR BROWSE benf-BRW IN FRAME MAIN-FRAME
   3 6                                                                  */
ASSIGN 
       Bn_AppendUserText:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       Bn_LoadUserText:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       Bn_SaveUserText:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Del IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Sort IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN F_dob IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_name IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN F_relation IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       F_relation:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-TBL:Relations-PP".

/* SETTINGS FOR FILL-IN F_share IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR EDITOR LC_Free_Beneficiary IN FRAME MAIN-FRAME
   5                                                                    */
ASSIGN 
       LC_Free_Beneficiary:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN LC_Irrevocable IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR EDITOR LC_Str_Beneficiary IN FRAME MAIN-FRAME
   5                                                                    */
ASSIGN 
       LC_Str_Beneficiary:AUTO-INDENT IN FRAME MAIN-FRAME      = TRUE.

/* SETTINGS FOR RADIO-SET rs-opt IN FRAME MAIN-FRAME
   2 3 5                                                                */
/* SETTINGS FOR TOGGLE-BOX TG-Irrecv IN FRAME MAIN-FRAME
   3 5                                                                  */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE benf-BRW
/* Query rebuild information for BROWSE benf-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-benef.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE benf-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON END-ERROR OF MAIN-WIN /* Beneficiary Informations */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-WIN MAIN-WIN
ON WINDOW-CLOSE OF MAIN-WIN /* Beneficiary Informations */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  
  RUN CloseWindow IN hParent.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME benf-BRW
&Scoped-define SELF-NAME benf-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW MAIN-WIN
ON DELETE-CHARACTER OF benf-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Del:SENSITIVE /*AND NOT P_EDUCT*/ THEN APPLY "CHOOSE" TO B_Del.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW MAIN-WIN
ON ENTRY OF benf-BRW IN FRAME MAIN-FRAME
DO:
    APPLY "VALUE-CHANGED" TO BENF-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW MAIN-WIN
ON INSERT-MODE OF benf-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE /*AND NOT P_EDUCT*/ THEN APPLY "CHOOSE" TO B_ADD.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW MAIN-WIN
ON ROW-LEAVE OF benf-BRW IN FRAME MAIN-FRAME
DO:
 MESSAGE "ROW-LEAVE".
 /*
 def var lh as handle no-undo.
 lh = benf-brw:current-column.
 message lh:name skip lh:screen-value.
 */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL benf-BRW MAIN-WIN
ON VALUE-CHANGED OF benf-BRW IN FRAME MAIN-FRAME
DO:
    IF AVAILABLE T-BENEF THEN DO:
        ASSIGN F_NAME     = T-benef.bf-Name
               F_RELATION = T-benef.bf-relat
               F_DOB      = T-benef.bf-dob
               F_SHARE    = T-benef.bf-Share.
        /*VIEW {&list-1} IN FRAME main-frame.*/
        DISPLAY {&LIST-1} WITH FRAME MAIN-FRAME.
        DISABLE {&LIST-1} WITH FRAME MAIN-FRAME.
    END.
    ELSE HIDE {&list-1} IN FRAME main-frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_AppendUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AppendUserText MAIN-WIN
ON CHOOSE OF Bn_AppendUserText IN FRAME MAIN-FRAME /* Append File... */
DO:
   RUN LoadFile("A").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_LoadUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_LoadUserText MAIN-WIN
ON CHOOSE OF Bn_LoadUserText IN FRAME MAIN-FRAME /* Load File... */
DO:
   RUN LoadFile("L").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SaveUserText
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SaveUserText MAIN-WIN
ON CHOOSE OF Bn_SaveUserText IN FRAME MAIN-FRAME /* Save File... */
DO:
   IF TRIM(LC_FREE_Beneficiary:SCREEN-VALUE) = "" THEN DO:
      MESSAGE "There is Nothing to Save!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN SaveFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-WIN
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* Add */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   ASSIGN LL_RECMODIFIED = TRUE.
   RUN AddBenef.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   RUN CANCEL_EDIT.
   DISABLE {&list-1} WITH FRAME MAIN-FRAME.
   ENABLE  {&list-3} WITH FRAME MAIN-FRAME.
   benf-BRW:REFRESH().
   APPLY "ENTRY" TO benf-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Del MAIN-WIN
ON CHOOSE OF B_Del IN FRAME MAIN-FRAME /* Delete */
DO:
   IF P_Action = "View" THEN RETURN NO-APPLY.
   ASSIGN LL_RECMODIFIED = TRUE.
   RUN DelBenef.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-WIN
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
  IF P_Action = "View" THEN RETURN NO-APPLY.
  ASSIGN LL_RECMODIFIED = TRUE.
  IF AVAILABLE T-BENEF THEN DO:
      RUN PRE_EDIT.
      DISABLE {&list-3} WITH FRAME MAIN-FRAME.
      ENABLE  {&list-1} WITH FRAME MAIN-FRAME.
  END.
  ELSE DO:
      DISABLE {&list-1} WITH FRAME MAIN-FRAME.
      ENABLE  {&list-3} WITH FRAME MAIN-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-WIN
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
  DISABLE {&list-1} WITH FRAME MAIN-FRAME.
  ENABLE  {&list-3} WITH FRAME MAIN-FRAME.
  benf-BRW:REFRESH().
  APPLY "ENTRY" TO benf-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Sort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Sort MAIN-WIN
ON CHOOSE OF B_Sort IN FRAME MAIN-FRAME /* Sort */
DO:
   LR_RecID = RECID(T-benef).
   li_work = 1.
   for each t-benef break by t-benef.bf-key:
       assign t-benef.bf-key = li_work.
       li_work = li_work + 1.
   end.
   OPEN QUERY benf-BRW FOR EACH T-benef.
   REPOSITION benf-BRW TO RECID LR_RecID NO-ERROR.
   APPLY "ENTRY" TO benf-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_dob
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_dob MAIN-WIN
ON LEAVE OF F_dob IN FRAME MAIN-FRAME /* DOB */
DO:
    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
    IF F_DoB > TODAY OR F_DOB < 01/01/1900 THEN DO:
       MESSAGE ("Invalid Date of Birth"). 
       RETURN NO-APPLY.
    END.
     T-benef.bf-dob = {&SELF-NAME}.
     benf-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_name MAIN-WIN
ON LEAVE OF F_name IN FRAME MAIN-FRAME /* Name */
DO:
    IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}.
    IF TRIM({&SELF-NAME}) = "" THEN DO:
      MESSAGE "Beneficiary name is required".
      RETURN NO-APPLY.
    END.
    T-benef.bf-Name = {&SELF-NAME}.
    benf-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_relation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_relation MAIN-WIN
ON HELP OF F_relation IN FRAME MAIN-FRAME /* Relation */
DO:
  RUN help\Codes.w("relations-pp",no, INPUT-OUTPUT LC_relation).
  IF LC_relation <> "" THEN ASSIGN f_relation:SCREEN-VALUE = ENTRY(2,LC_relation)
                                   T-benef.bf-relat        = ENTRY(2,LC_relation).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_relation MAIN-WIN
ON LEAVE OF F_relation IN FRAME MAIN-FRAME /* Relation */
DO:
  IF {&SELF-NAME} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  ASSIGN {&SELF-NAME}.
  FIND codes WHERE CODES.TBL_NAME  = "RELATIONS-PP"
               AND CODES.Eng_Full  = {&SELF-NAME}
             NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CODES THEN DO:
     APPLY "HELP" TO {&SELF-NAME}.
     RETURN NO-APPLY.
  END.
  T-benef.bf-relat = CODES.Eng_Full.
  benf-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_share
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_share MAIN-WIN
ON LEAVE OF F_share IN FRAME MAIN-FRAME /* Share */
DO:
DEF BUFFER BT-BENEF     FOR T-BENEF.
    DEF VAR LD_TOTSHARE     AS DEC      NO-UNDO.

    IF STRING({&SELF-NAME}) <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
    ASSIGN {&SELF-NAME}
           T-benef.bf-Share = {&SELF-NAME}.
    IF F_SHARE > 100 THEN DO:
         MESSAGE ("Beneficiary Share should not exceed 100%").
         RETURN NO-APPLY.
    END.
    IF F_SHARE = 0 THEN DO:
        MESSAGE "Share Can Not Be Zero".
        RETURN NO-APPLY.
    END.
    FOR EACH BT-BENEF:
        ASSIGN LD_TOTSHARE = LD_TOTSHARE + T-benef.bf-Share.
    END.
    IF LD_TOTSHARE > 100 THEN DO:
        MESSAGE ("Beneficiary Total Shares should not exceed 100%").
        RETURN NO-APPLY.
    END.
     benf-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Free_Beneficiary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Free_Beneficiary MAIN-WIN
ON LEAVE OF LC_Free_Beneficiary IN FRAME MAIN-FRAME
DO:
  IF {&self-name} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE. 
  assign {&self-name}.
  IF LC_FREE_BENEFICIARY = "" THEN DO:
      MESSAGE "Beneficiary Inofrmation Is required".
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Irrevocable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Irrevocable MAIN-WIN
ON LEAVE OF LC_Irrevocable IN FRAME MAIN-FRAME
DO:
    ASSIGN {&SELF-NAME}.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Str_Beneficiary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Str_Beneficiary MAIN-WIN
ON LEAVE OF LC_Str_Beneficiary IN FRAME MAIN-FRAME
DO:
  IF {&self-name} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE. 
  assign {&self-name}.
  IF LC_STR_BENEFICIARY = "" THEN DO:
      MESSAGE "Beneficiary Inofrmation Is required".
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME rs-opt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL rs-opt MAIN-WIN
ON VALUE-CHANGED OF rs-opt IN FRAME MAIN-FRAME
DO:
DO WITH FRAME MAIN-FRAME:
  IF {&self-name} <> {&SELF-NAME}:SCREEN-VALUE THEN ASSIGN LL_RECMODIFIED = TRUE.
  assign {&self-name}.
  CASE {&self-name}:
    WHEN "F" THEN DO:
         HIDE B_Add B_Sort B_Del B_Edit benf-BRW LC_STR_Beneficiary {&LIST-1}.
         VIEW LC_FREE_Beneficiary Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText.
         IF P_Action <> "View" then ASSIGN TG-Irrecv:SCREEN-VALUE = STRING(T-smaalp.benfcvbl)
                                           TG-Irrecv
                                           /*TG-Irrecv:SENSITIVE = NO*/
                                           LC_FREE_Beneficiary:SENSITIVE = YES.
    END.
    WHEN "S" THEN DO:
         HIDE B_Add B_Sort B_Del B_Edit benf-BRW  Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText LC_FREE_Beneficiary {&LIST-1}.
         VIEW LC_STR_Beneficiary.
         IF P_Action <> "View" then ASSIGN TG-Irrecv:SCREEN-VALUE = STRING(T-smaalp.benfcvbl)
                                           TG-Irrecv
                                           /*TG-Irrecv:SENSITIVE = NO*/
                                           LC_STR_Beneficiary:SENSITIVE = NO.
         FIND codes WHERE codes.tbl_name = "web-defaults" AND codes.CODE = "def-benef" NO-LOCK NO-ERROR.
         IF AVAIL codes THEN LC_STR_Beneficiary:SCREEN-VALUE = codes.frn_full.

    END.
    WHEN "N" THEN DO:
         HIDE LC_FREE_Beneficiary LC_STR_Beneficiary Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText.
         VIEW {&LIST-1}.
/*          IF NOT P_EDUCT THEN DO: */
            VIEW B_Add B_Sort B_Del B_Edit.
            assign TG-Irrecv:SENSITIVE = (P_Action <> "View").
/*          END.     */
/*          ELSE do: */
                ENABLE F_RELATION WITH FRAME MAIN-FRAME.
                DISABLE F_NAME F_DOB F_SHARE WITH FRAME MAIN-FRAME.
/*             END.                     */
/*             hide B_Add B_Sort B_Del. */
/*          end.  */
         IF P_ACTION = "VIEW" THEN DISABLE {&LIST-1} WITH FRAME MAIN-FRAME.
         ELSE ENABLE {&LIST-1} WITH FRAME MAIN-FRAME.
         VIEW benf-BRW.
         {&OPEN-QUERY-benf-BRW}
         APPLY "ENTRY" TO benf-BRW.
    END.
  END.
  /*SIMULATION*/
  IF T-POLCOM.POL_SERNO < 0 THEN HIDE Bn_LoadUserText Bn_AppendUserText Bn_SaveUserText.
END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TG-Irrecv
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TG-Irrecv MAIN-WIN
ON VALUE-CHANGED OF TG-Irrecv IN FRAME MAIN-FRAME /* Irrevocable */
DO:
  ASSIGN {&self-name}
         T-smaalp.benfcvbl = TG-Irrecv.
  /*SH*/
  IF TG-Irrecv THEN DO:
      ASSIGN LC_Irrevocable:SENSITIVE = YES.
  END.
  ELSE DO:
      ASSIGN LC_Irrevocable:SCREEN-VALUE = ""
             LC_Irrevocable
             LC_Irrevocable:SENSITIVE    = NO.
  END.
  /*SH*/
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddBenef MAIN-WIN 
PROCEDURE AddBenef :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LH AS HANDLE NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   find last t-benef NO-ERROR.
   LI_Work = (IF NOT AVAILABLE T-Benef THEN 0 ELSE T-BENEF.BF-KEY) + 1.
   CREATE T-benef.
   ASSIGN T-benef.BF-KEY = LI_Work.
          LR_RecID = RECID(T-benef).
   OPEN QUERY benf-BRW FOR EACH T-benef.
   REPOSITION benf-BRW TO RECID LR_RecID NO-ERROR.
   benf-BRW:CURRENT-COLUMN = benf-BRW:FIRST-COLUMN.
   APPLY "ENTRY" TO benf-BRW.
END.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CANCEL_EDIT MAIN-WIN 
PROCEDURE CANCEL_EDIT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
IF AVAILABLE T-BENEF THEN ASSIGN T-benef.bf-Name   = LC_PRE_NAME    
                                 T-benef.bf-relat  = LC_PRE_RELATION
                                 T-benef.bf-dob    = LD_PRE_DATE    
                                 T-benef.bf-Share  = LD_PRE_SHARES.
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
DEF VAR Lc_temp    AS char     NO-UNDO.
DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   /******************/
    ASSIGN LC_Beneficiary = (IF RS-OPT = "F" THEN LC_FREE_Beneficiary:SCREEN-VALUE ELSE LC_STR_BENEFICIARY:SCREEN-VALUE).
    /*FIND FIRST T-POLSPCL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.*/
    FIND FIRST T-POLSPCL WHERE T-POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                           AND T-POLSPCL.RecType   = "8"   /* Beneficiary */
                           AND T-POLSPCL.RecNo     = 1 
                         EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE T-POLSPCL THEN DO:
       CREATE T-POLSPCL.
       ASSIGN T-POLSPCL.Pol_SerNo   = T-POLCOM.Pol_SerNo
              T-POLSPCL.RecType     = "8"
              T-POLSPCL.RecNo       = 1
              .
    END.
    if rs-opt = "F" OR rs-opt = "S" THEN ASSIGN T-POLSPCL.UserDefined = yes
                                                lc_work = LC_Beneficiary
                                                Lc_temp = "".
    ELSE DO:
       T-POLSPCL.UserDefined = no.
       assign LC_WORK = ""
              lc_temp = "".
       FOR EACH T-BENEF BREAK BY T-BENEF.BF-KEY:
           lc_temp = lc_temp + T-benef.bf-Name + "|" + 
                               T-benef.bf-relat + "|" + 
                               (IF T-benef.bf-dob   <> ?  THEN string(T-benef.bf-dob) else "") + "|" +
                               string(T-benef.bf-Share) + chr(13).
            /********????????????????*****************/
           LC_WORK = LC_WORK + T-benef.bf-Name + 
                               (IF T-benef.bf-relat <> "" THEN " (" + T-benef.bf-relat + ") " ELSE "") +
                               (IF T-benef.bf-dob   <> ?  THEN {&DOB-LBL} + string(T-benef.bf-dob,"99/99/9999") else "") +
                               (IF T-benef.bf-Share  > 0  THEN {&SHARE-LBL} + string(T-benef.bf-Share,">>9.99 %")  else "") + chr(13).
       END.
    END.
    ASSIGN T-POLSPCL.Details = LC_work.
    /*******/

    /*FIND FIRST TT-POLSPCL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.*/
    FIND FIRST T-POLSPCL WHERE T-POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                           AND T-POLSPCL.RecType   = "T"   /* Beneficiary */
                           AND T-POLSPCL.RecNo     = 1 
                         EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE T-POLSPCL THEN DO:
       if lc_temp <> "" then do:
          CREATE T-POLSPCL.
          ASSIGN T-POLSPCL.Pol_SerNo   = T-POLCOM.Pol_SerNo
                 T-POLSPCL.RecType     = "T"
                 T-POLSPCL.RecNo       = 1
                 T-POLSPCL.UserDefined = no.
       end.
    end.
    if lc_temp <> "" then do:
       ASSIGN T-POLSPCL.Details = LC_temp.
    END.
    ELSE DO:
       IF AVAILABLE T-POLSPCL THEN DELETE T-POLSPCL.
    END.    
    /******************/
    ASSIGN T-smaalp.BenfType = (IF rs-opt = "F" THEN "" ELSE rs-opt)
           T-smaalp.benfcvbl = TG-Irrecv.
    /*SH*/
    IF INDEX(T-SMAALP.Amnd_Data,"BenfIrv") > 0 THEN DO:
        ASSIGN T-SMAALP.Amnd_Data = DQ-SETENTRY("BenfIrv",T-SMAALP.Amnd_Data,LC_Irrevocable,"=|").
    END.
    ELSE DO:
        ASSIGN T-SMAALP.Amnd_Data = T-SMAALP.Amnd_Data + "|BenfIrv=" + LC_Irrevocable + "|".
    END.
    /*SH*/

    RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DelBenef MAIN-WIN 
PROCEDURE DelBenef :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CURRENT T-benef EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE T-benef THEN DO:
      DELETE T-benef.
   END.
   OPEN QUERY benf-BRW FOR EACH T-benef.
   APPLY "ENTRY" TO benf-BRW.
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
  /* Hide all frames. */
  HIDE FRAME MAIN-FRAME.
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
  DISPLAY rs-opt LC_Irrevocable TG-Irrecv LC_Str_Beneficiary LC_Free_Beneficiary 
          F_name F_relation F_dob F_share 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Add B_Edit B_Sort B_Del rs-opt Bn_LoadUserText Bn_AppendUserText 
         Bn_SaveUserText LC_Irrevocable TG-Irrecv benf-BRW LC_Str_Beneficiary 
         LC_Free_Beneficiary 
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
DO WITH FRAME MAIN-FRAME:
    FIND FIRST T-POLCOM SHARE-LOCK NO-WAIT NO-ERROR.
    FIND FIRST T-SMAALP SHARE-LOCK NO-WAIT NO-ERROR.
    FOR EACH T-BENEF:
        DELETE T-BENEF.
    END.
    /*** Special Code Starts Here *****/
        FIND PRODUCT WHERE PRODUCT.PRODUCT = T-POLCOM.PRODUCT NO-LOCK NO-ERROR.
        FIND PERSONS WHERE PERSONS.PIN     = T-POLCOM.PIN NO-LOCK NO-ERROR.
        ASSIGN LC_Beneficiary      = ""
               LC_FREE_Beneficiary = ""
               LC_STR_Beneficiary  = "".
        ASSIGN rs-opt         = (IF T-smaalp.BenfType = "" THEN "F" ELSE T-smaalp.BenfType)
               TG-Irrecv      = T-smaalp.benfcvbl.
    
           FIND FIRST T-POLSPCL WHERE T-POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                                  AND T-POLSPCL.RecType   = "8"   /* Beneficiary */
                                  AND T-POLSPCL.RecNo     = 1 
                                NO-LOCK NO-ERROR.
           IF AVAILABLE T-POLSPCL THEN LC_Beneficiary = T-POLSPCL.Details.
                                  ELSE LC_Beneficiary = "".

           FIND FIRST T-POLSPCL WHERE T-POLSPCL.Pol_SerNo = T-POLCOM.Pol_SerNo
                                  AND T-POLSPCL.RecType   = "T"   /* Beneficiary */
                                  AND T-POLSPCL.RecNo     = 1 
                                NO-LOCK NO-ERROR.
           IF AVAILABLE T-POLSPCL THEN DO:
               DO LI_WORK = 1 TO NUM-ENTRIES(T-POLSPCL.Details,CHR(13)):
                  LC_WORK = ENTRY(LI_WORK,T-POLSPCL.Details,CHR(13)).
                  LC_WORK = REPLACE(LC_WORK,"  "," ").
                  IF LC_WORK <> "" THEN DO:
                     CREATE T-BENEF.
                     ASSIGN T-BENEF.bf-key   = LI_WORK
                            T-BENEF.bf-Name  =       ENTRY(1,LC_WORK,"|")
                            T-BENEF.BF-RELAT =       ENTRY(2,LC_WORK,"|")
                            T-BENEF.BF-DOB   = DATE (ENTRY(3,LC_WORK,"|"))
                            T-BENEF.BF-SHARE = DEC  (ENTRY(4,LC_WORK,"|"))
                            .
                  END.
               END.
               {&OPEN-QUERY-benf-BRW}
           END.
               IF RS-OPT = "F" THEN ASSIGN LC_Free_Beneficiary = LC_beneficiary.
               IF rs-opt = "S" THEN ASSIGN LC_Str_Beneficiary  = LC_BENEFICIARY.

        /*SH*/
        ASSIGN LC_Irrevocable  = DQ-LOOKUP("BenfIrv",T-SMAALP.Amnd_Data,"","=|").
        DISPLAY LC_Irrevocable WITH FRAME MAIN-FRAME.
        /*SH*/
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
DO WITH FRAME MAIN-FRAME:
    DISPLAY {&LIST-5} WITH FRAME MAIN-FRAME.
    APPLY "VALUE-CHANGED" TO rs-opt.
    IF P_ACTION = "VIEW" THEN DISABLE ALL WITH FRAME MAIN-FRAME.
    IF benf-BRW:VISIBLE THEN ASSIGN benf-BRW:SENSITIVE = YES.
    /*SH*/
    IF TG-Irrecv AND P_Action <> "View" THEN DO:
        ASSIGN LC_Irrevocable:SENSITIVE = YES.
    END.
    ELSE DO:
        ASSIGN LC_Irrevocable:SENSITIVE = NO.
    END.
    /*SH*/
    RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile MAIN-WIN 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PL_Action AS CHAR NO-UNDO.
DEF VAR LC_Contents AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   LC_Work = "".
   RUN help\UtfFile.w (no, INPUT-OUTPUT LC_Work).
   IF LC_Work <> "" THEN DO:
      IF PL_Action = "A" THEN
         LC_Contents = LC_FREE_Beneficiary:SCREEN-VALUE + chr(10).
      ELSE 
         LC_Contents = "".
      ASSIGN LC_Work = ENTRY(1,LC_Work)
             LL_Work = LC_FREE_Beneficiary:READ-FILE(LC_Work)
             LC_FREE_Beneficiary
             LC_FREE_Beneficiary = LC_Contents + LC_FREE_Beneficiary.
      DISPLAY LC_FREE_Beneficiary WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO LC_FREE_Beneficiary.
   END.
END.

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
IF AVAILABLE T-BENEF THEN ASSIGN LC_PRE_NAME     = T-benef.bf-Name
                                 LC_PRE_RELATION = T-benef.bf-relat
                                 LD_PRE_DATE     = T-benef.bf-dob  
                                 LD_PRE_SHARES   = T-benef.bf-Share.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveFile MAIN-WIN 
PROCEDURE SaveFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DEF VAR FileName   AS CHAR       NO-UNDO.
DEF VAR LC_FilesLoc AS CHAR       NO-UNDO.
DEF VAR DirName    AS CHAR       NO-UNDO.
DEF VAR OK_Pressed AS LOG        NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_FilesLoc).
      ASSIGN LC_FilesLoc = LC_FilesLoc + "\Insur\UserText\".

   ASSIGN DirName  = LC_FilesLoc
          FileName = "".
   
   DO WHILE True:
      SYSTEM-DIALOG GET-FILE FileName
                    TITLE   "Save Note as User Text File"
                    FILTERS "User Text Files"  "*.UTF"
                    DEFAULT-EXTENSION "prn"
                    INITIAL-DIR DirName
                    RETURN-TO-START-DIR
                    ASK-OVERWRITE
                    SAVE-AS
                    UPDATE OK_Pressed /*
 *                  IN WINDOW MAIN-frame*/.
      IF OK_Pressed THEN DO:
         lc_work = (if num-entries(LC_FilesLoc,":") > 1 then LC_FilesLoc else entry(1,FileName,":") + ":" + LC_FilesLoc).
         IF FileName BEGINS LC_work THEN DO:
            LL_Work = LC_FREE_Beneficiary:SAVE-FILE(FileName).
            IF NOT LL_Work THEN DO:
               MESSAGE "File Could Not be Saved Due to an Error" SKIP
                       "Returned from the Operating System!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               RETURN "ERROR".
            END.
            MESSAGE "Text was Saved on File:" FileName SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
             LEAVE.
         END.
         MESSAGE "User-Defined Text must be Saved under the" SKIP
                 LC_FilesLoc "Directory Structure Only!" SKIP(1)
                 "Text was Not Saved - Please Retry." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         NEXT.
      END.
      MESSAGE "File was NOT SAVED - Operation Aborted!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

