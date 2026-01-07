&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Win

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-ClmDetails NO-UNDO LIKE ClmDetails
       FIELD T-STATUS AS CHAR
       FIELD T-Save   AS LOG.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Win 
/*------------------------------------------------------------------------
 File       : MotorClm.w
 Description:                                                           */

/* ***************************  Definitions  ************************** */

{incl\sysvar.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:   */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAM PI_NbrTP        AS INT  NO-UNDO.
    DEF INPUT PARAM PC_Action       AS CHAR NO-UNDO.
    DEF INPUT PARAM PI_ClmSerNo     AS INT NO-UNDO.
&ELSE
    DEF VAR PI_NbrTP    AS INT NO-UNDO.
    DEF VAR PC_Action   AS CHAR NO-UNDO.
    DEF VAR PI_ClmSerNo AS INT NO-UNDO.
    ASSIGN PI_NbrTP = 3
           PI_ClmSerNo = 0 
           PC_Action = "View" . 
&ENDIF

/**/

/* VARIABLES DEFINITIONS    */

DEF VAR LC_Action    AS CHAR NO-UNDO. /*Internally action when chosing button add, delete...*/
DEF VAR Li_Nbr       AS INT  NO-UNDO. /*Nbr of records in TPDetails incremented when adding*/
DEF VAR Li_SerNo     AS INT  NO-UNDO. /*ClaimSerNo of record selected in the browse*/
DEF VAR Li_ClmNo     AS INT  NO-UNDO. /*Sequence of last TP introduced*/ 
DEF VAR LL_Work      AS LOG  NO-UNDO .
DEF VAR LC_ATBI      AS CHAR NO-UNDO INIT "N".
DEF BUFFER BT-ClmDetails FOR T-ClmDetails.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Win
&Scoped-define BROWSE-NAME TP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-ClmDetails PERSONS

/* Definitions for BROWSE TP-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-TP-BRW T-ClmDetails.ClaimantNo ~
T-ClmDetails.Pin ~
IF (T-ClmDetails.Pin <> 0) THEN (PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family) ELSE ("") ~
T-ClmDetails.Liability 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TP-BRW 
&Scoped-define QUERY-STRING-TP-BRW FOR EACH T-ClmDetails ~
      WHERE T-ClmDetails.ClaimantType = "T" ~
and T-ClmDetails.T-Status <> "C" NO-LOCK, ~
      EACH PERSONS OF T-ClmDetails ~
      WHERE Persons.Pin = T-ClmDetails.Pin NO-LOCK ~
    BY T-ClmDetails.ClaimantNo INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-TP-BRW OPEN QUERY TP-BRW FOR EACH T-ClmDetails ~
      WHERE T-ClmDetails.ClaimantType = "T" ~
and T-ClmDetails.T-Status <> "C" NO-LOCK, ~
      EACH PERSONS OF T-ClmDetails ~
      WHERE Persons.Pin = T-ClmDetails.Pin NO-LOCK ~
    BY T-ClmDetails.ClaimantNo INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-TP-BRW T-ClmDetails PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-TP-BRW T-ClmDetails
&Scoped-define SECOND-TABLE-IN-QUERY-TP-BRW PERSONS


/* Definitions for DIALOG-BOX Main-Win                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Win ~
    ~{&OPEN-QUERY-TP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS TP-BRW B_Add B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS RS-Psgr Li_ClaimantNo Li_Pin LC_Name ~
Li_Liability 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RS-Psgr Li_Pin Li_Liability 
&Scoped-define List-3 B_Save 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Add Third Party".

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Exit"
     FONT 4.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons/del_u":U
     IMAGE-DOWN FILE "icons/del_d":U
     IMAGE-INSENSITIVE FILE "icons/del_h":U
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Delete Third Party".

DEFINE BUTTON B_DONE DEFAULT 
     IMAGE-UP FILE "icons/save_u.bmp":U
     IMAGE-DOWN FILE "icons/save_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/save_h.bmp":U
     LABEL "Savefff":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Edit Third Party".

DEFINE BUTTON B_Reset 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Reset":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Reset"
     FONT 4.

DEFINE BUTTON B_Save 
     LABEL "Save":L 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 46.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_ClaimantNo AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Third Party No" 
     VIEW-AS FILL-IN 
     SIZE 6.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Li_Liability AS INTEGER FORMAT ">>9%":U INITIAL 0 
     LABEL "Liability" 
     VIEW-AS FILL-IN 
     SIZE 6.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Li_Pin AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RS-Psgr AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Passenger", 1,
"Third Party", 2
     SIZE 34.8 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-166
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.6 BY 1.57.

DEFINE RECTANGLE RECT-167
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.6 BY 8.1.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY TP-BRW FOR 
      T-ClmDetails, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE TP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TP-BRW Main-Win _STRUCTURED
  QUERY TP-BRW NO-LOCK DISPLAY
      T-ClmDetails.ClaimantNo COLUMN-LABEL "No" FORMAT ">>9":U
      T-ClmDetails.Pin FORMAT ">>>>>>>9":U WIDTH 11
      IF (T-ClmDetails.Pin <> 0) THEN (PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family) ELSE ("") COLUMN-LABEL "Name" FORMAT "X(60)":U
            WIDTH 49.4
      T-ClmDetails.Liability FORMAT ">>9%":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 78.4 BY 3.57
         BGCOLOR 15 FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Win
     TP-BRW AT ROW 6.76 COL 4.8
     RS-Psgr AT ROW 3.1 COL 33 NO-LABEL
     Li_ClaimantNo AT ROW 3.14 COL 20.6 COLON-ALIGNED
     B_Add AT ROW 1.14 COL 4 HELP
          "Insert / Add a New Record"
     B_Edit AT ROW 1.14 COL 9.6 HELP
          "Edit Selected Record"
     B_Delete AT ROW 1.14 COL 15.2 HELP
          "Delete Selected Record"
     Li_Pin AT ROW 4.24 COL 20.6 COLON-ALIGNED
     LC_Name AT ROW 4.24 COL 35 COLON-ALIGNED NO-LABEL
     Li_Liability AT ROW 5.29 COL 20.6 COLON-ALIGNED
     B_Save AT ROW 5.43 COL 37 HELP
          "Save"
     B_DONE AT ROW 1.14 COL 71.8 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 1.14 COL 77.8 HELP
          "Abort Update & Exit"
     B_Reset AT ROW 5.33 COL 77.8 HELP
          "Reset Original Data"
     RECT-166 AT ROW 1.05 COL 2.8
     RECT-167 AT ROW 2.52 COL 2.8
     "THIRD PARTY DETAILS" VIEW-AS TEXT
          SIZE 36.8 BY 1.19 AT ROW 1.24 COL 26.2
          FGCOLOR 1 FONT 23
     SPACE(24.39) SKIP(8.51)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Third Party Details".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-ClmDetails T "SHARED" NO-UNDO ims ClmDetails
      ADDITIONAL-FIELDS:
          FIELD T-STATUS AS CHAR
          FIELD T-Save   AS LOG
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Win
   Custom                                                               */
/* BROWSE-TAB TP-BRW 1 Main-Win */
ASSIGN 
       FRAME Main-Win:SCROLLABLE       = FALSE
       FRAME Main-Win:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_DONE IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Edit IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Reset IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Save IN FRAME Main-Win
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN LC_Name IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Li_ClaimantNo IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Li_Liability IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Li_Pin IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-166 IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-167 IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET RS-Psgr IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TP-BRW
/* Query rebuild information for BROWSE TP-BRW
     _TblList          = "Temp-Tables.T-ClmDetails,ims.PERSONS OF Temp-Tables.T-ClmDetails"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _OrdList          = "Temp-Tables.T-ClmDetails.ClaimantNo|yes"
     _Where[1]         = "T-ClmDetails.ClaimantType = ""T""
and T-ClmDetails.T-Status <> ""C"""
     _Where[2]         = "Persons.Pin = T-ClmDetails.Pin"
     _FldNameList[1]   > Temp-Tables.T-ClmDetails.ClaimantNo
"T-ClmDetails.ClaimantNo" "No" ">>9" "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.T-ClmDetails.Pin
"T-ClmDetails.Pin" ? ? "integer" ? ? ? ? ? ? no ? no no "11" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"IF (T-ClmDetails.Pin <> 0) THEN (PERSONS.FirstName + "" "" + PERSONS.Father + "" "" + PERSONS.Family) ELSE ("""")" "Name" "X(60)" ? ? ? ? ? ? ? no ? no no "49.4" yes no no "U" "" ""
     _FldNameList[4]   = Temp-Tables.T-ClmDetails.Liability
     _Query            is OPENED
*/  /* BROWSE TP-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON END-ERROR OF FRAME Main-Win /* Third Party Details */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON GO OF FRAME Main-Win /* Third Party Details */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON WINDOW-CLOSE OF FRAME Main-Win /* Third Party Details */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add Main-Win
ON CHOOSE OF B_Add IN FRAME Main-Win /* Add */
DO:
  ASSIGN LC_Action = "Add"
         B_Add:SENSITIVE    = FALSE
         B_Edit:SENSITIVE   = FALSE
         B_Delete:SENSITIVE = FALSE
         B_Save:SENSITIVE   = TRUE
         B_Reset:SENSITIVE  = TRUE.
  RUN SetFrame.
  IF RETURN-VALUE <> "" THEN RETURN "Error".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Main-Win
ON CHOOSE OF B_Cancel IN FRAME Main-Win /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
  /*  FOR EACH T-ClmDetails WHERE T-ClmDetails.ClaimSerNo   = PI_ClmSerNo
                            AND T-ClmDetails.ClaimantType = "T"
                            /*AND T-CLmDetails.T-Exist      = FALSE*/ :
        FIND ClmDetails WHERE ClmDetails.ClaimSerNo         = T-ClmDetails.ClaimSerNo
                          AND ClmDetails.ClaimantType       = T-ClmDetails.ClaimantType
                          AND ClmDetails.ClaimantNo         = T-ClmDetails.ClaimantNo NO-LOCK NO-ERROR.
        IF AVAIL ClmDetails THEN DO:
            BUFFER-COPY ClmDetails TO T-ClmDetails
                ASSIGN T-ClmDetails.T-Status = "I"      .
                     /*  T-ClmDetails.T-Exist  = TRUE.*/
        END.
        ELSE DO:
            DELETE T-ClmDetails.
        END.
    END. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete Main-Win
ON CHOOSE OF B_Delete IN FRAME Main-Win /* Delete */
DO:
  ASSIGN LC_Action = "Delete"
         B_Save:SENSITIVE   = FALSE
         B_Edit:SENSITIVE   = FALSE
         B_Add:SENSITIVE    = FALSE
         B_Delete:SENSITIVE = FALSE 
         B_DONE:SENSITIVE   = TRUE.
    
  MESSAGE "Are You Sure You Want to delete the selected Third Party ?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm Action"
      UPDATE LL_WORK.
  IF NOT LL_WORK THEN DO:
      ASSIGN B_Add:SENSITIVE = TRUE.
      RETURN "".
  END.

  RUN SetFrame.
  IF RETURN-VALUE <> "" THEN RETURN "Error".

  RUN ResetWindow.
  IF RETURN-VALUE <> "" THEN RETURN "Error".

  ASSIGN B_Add:SENSITIVE = TRUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DONE Main-Win
ON CHOOSE OF B_DONE IN FRAME Main-Win /* Savefff */
DO:
    RUN ValidateTP.
    IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.

    RUN SaveTP.
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE "An Error occured while processing! " SKIP(1)
                "Record was not saved !" 
            VIEW-AS ALERT-BOX ERROR.
        RETURN "".
    END.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit Main-Win
ON CHOOSE OF B_Edit IN FRAME Main-Win /* Edit */
DO:
  ASSIGN LC_Action = "Edit"
         B_Add:SENSITIVE    = FALSE
         B_Edit:SENSITIVE   = FALSE
         B_Delete:SENSITIVE = FALSE
         B_Save:SENSITIVE   = TRUE
         B_Reset:SENSITIVE  = TRUE
         TP-BRW:SENSITIVE   = FALSE.
  RUN SetFrame.
  IF RETURN-VALUE <> "" THEN RETURN "Error".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reset Main-Win
ON CHOOSE OF B_Reset IN FRAME Main-Win /* Reset */
DO:
    ASSIGN LL_Work = NO.
    MESSAGE "Are you sure you want to Undo All your Changes?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
        UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "".
    RUN ResetWindow.
    ASSIGN B_Reset:SENSITIVE = FALSE
           LC_Action         = ""
           B_Add:SENSITIVE   = TRUE
           TP-BRW:SENSITIVE = TRUE  .
    DISABLE {&List-1} WITH FRAME Main-Win.
    APPLY "VALUE-CHANGED" TO TP-Brw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save Main-Win
ON CHOOSE OF B_Save IN FRAME Main-Win /* Save */
DO:
  RUN SaveRecord.
  LC_Action = "".
  IF RETURN-VALUE <> "" THEN RETURN "Error".

  {&OPEN-QUERY-TP-BRW}

  RUN ResetWindow.
  IF RETURN-VALUE <> "" THEN RETURN "Error".

  ASSIGN B_Add:SENSITIVE  = TRUE
         B_Save:SENSITIVE = FALSE
         TP-BRW:SENSITIVE = TRUE
         B_Done:SENSITIVE = TRUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_ClaimantNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_ClaimantNo Main-Win
ON LEAVE OF Li_ClaimantNo IN FRAME Main-Win /* Third Party No */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Liability
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Liability Main-Win
ON LEAVE OF Li_Liability IN FRAME Main-Win /* Liability */
DO:
  ASSIGN {&Self-Name}.
  
  IF Li_Liability > 100 THEN DO:
      MESSAGE "Liability cannot exceed 100% !"
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_Pin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Pin Main-Win
ON HELP OF Li_Pin IN FRAME Main-Win /* PIN */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Persons.w(TRUE, "", INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
                LC_Name:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_Pin Main-Win
ON LEAVE OF Li_Pin IN FRAME Main-Win /* PIN */
DO:
  ASSIGN {&Self-Name}.
  
  FIND FIRST BT-ClmDetails WHERE BT-ClmDetails.ClaimSerNo    = PI_ClmSerNo
                             AND BT-ClmDetails.ClaimantType = "T"
                             AND BT-ClmDetails.ClaimantNo   <> Li_ClaimantNo 
                             AND BT-ClmDetails.Pin          = Li_Pin NO-LOCK NO-ERROR.
  IF AVAIL BT-CLmDetails THEN DO:
      MESSAGE "You cannot add the same PIN twice!"
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  
  FIND Persons WHERE Persons.Pin = Li_Pin NO-LOCK NO-ERROR.

  IF AVAIL Persons THEN DO:
      ASSIGN LC_Name:SCREEN-VALUE = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RS-Psgr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RS-Psgr Main-Win
ON VALUE-CHANGED OF RS-Psgr IN FRAME Main-Win
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TP-BRW
&Scoped-define SELF-NAME TP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TP-BRW Main-Win
ON ENTRY OF TP-BRW IN FRAME Main-Win
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TP-BRW Main-Win
ON MOUSE-SELECT-CLICK OF TP-BRW IN FRAME Main-Win
DO:
  APPLY "VALUE-CHANGED" TO TP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TP-BRW Main-Win
ON VALUE-CHANGED OF TP-BRW IN FRAME Main-Win
DO:
    DO WITH FRAME Main-Win:
        IF LC_Action = "Add" THEN RETURN "".
        IF NOT AVAIL T-ClmDetails THEN RETURN "".

        FIND Persons WHERE Persons.Pin = T-ClmDetails.Pin NO-LOCK NO-ERROR.
        IF NOT AVAIL Persons THEN RETURN "Error".

        ASSIGN LI_ClaimantNo = T-ClmDetails.ClaimantNo
               Li_Pin        = T-ClmDetails.Pin
               Li_Liability  = T-ClmDetails.Liability
               RS-PSGR       = (IF T-ClmDetails.IsPassenger = FALSE THEN 2 ELSE 1) 
               Li_SerNo      = T-ClmDetails.ClaimSerNo
               LC_Name       = Persons.FirstName + " " + Persons.Father + " " + Persons.Family. 
        DISP Li_ClaimantNo Li_Pin Li_Liability LC_Name RS-PSGR .
        
        IF PC_Action <> "View" THEN
            ASSIGN B_Edit:SENSITIVE    = TRUE
                   B_Delete:SENSITIVE  = TRUE.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Win 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  RUN InitialiseWindow.
  WAIT-FOR CHOOSE OF B_Done OR CHOOSE OF B_Cancel.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Win  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Win  _DEFAULT-ENABLE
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
  DISPLAY RS-Psgr Li_ClaimantNo Li_Pin LC_Name Li_Liability 
      WITH FRAME Main-Win.
  ENABLE TP-BRW B_Add B_Cancel 
      WITH FRAME Main-Win.
  VIEW FRAME Main-Win.
  {&OPEN-BROWSERS-IN-QUERY-Main-Win}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialiseWindow Main-Win 
PROCEDURE InitialiseWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Win:
    
    {&OPEN-QUERY-TP-BRW} /*Shows all the records with status <> "C"*/
    APPLY "VALUE-CHANGED" TO TP-BRW.
    IF PC_Action = "VIEW" THEN DO:
        DISABLE {&List-1}.
        ASSIGN B_Add:SENSITIVE    = FALSE.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetWindow Main-Win 
PROCEDURE ResetWindow :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Win:
    ASSIGN Li_Pin         = 0
           LC_Name        = ""
           Li_Liability   = 0
           Li_ClaimantNo  = 0
           Rs-Psgr        = (IF LC_ATBI = "y" THEN 2 ELSE 1)  .
           LC_Action = (IF LC_Action <> "Add" THEN "" ELSE LC_Action).

    DISP {&List-1} Li_ClaimantNo LC_Name.
    IF LC_Action <> "Add" THEN
        ASSIGN B_Add:SENSITIVE   = FALSE
               B_Save:SENSITIVE  = FALSE
               B_Reset:SENSITIVE = FALSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord Main-Win 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Win:
    ASSIGN {&List-1} Li_CLaimantNo. 
    DISABLE {&List-1}.
    
    IF Li_Pin = 0 AND Li_Liability = 0 THEN DO:
        MESSAGE "Nothing to save!"
            VIEW-AS ALERT-BOX INFORMATION.
        RETURN "".
    END.

    CASE LC_Action:
        WHEN "Add" THEN DO:
            CREATE T-ClmDetails.
            ASSIGN T-ClmDetails.ClaimSerNo   = PI_ClmSerNo 
                   T-ClmDetails.ClaimantType = "T" 
                   T-ClmDetails.ClaimantNo   = LI_ClaimantNo   
                   T-ClmDetails.Pin          = Li_Pin
                   T-ClmDetails.Liability    = Li_Liability 
                   T-ClmDetails.IsPassenger  = (IF RS-PSGR = 1 THEN TRUE ELSE FALSE) 
                   /*T-ClmDetails.T-Exist      = FALSE*/
                   T-ClmDetails.T-Status     = "I"  .
        END.
        WHEN "Edit" THEN DO:
            FIND T-ClmDetails WHERE T-ClmDetails.ClaimSerNo   = Li_SerNo
                                AND T-ClmDetails.ClaimantType = "T"
                                AND T-ClmDetails.ClaimantNo   = LI_ClaimantNo NO-ERROR.
            IF NOT AVAIL T-ClmDetails THEN RETURN "Error".
            IF Li_Pin  = T-ClmDetails.Pin AND Li_Liability = T-ClmDetails.Liability AND RS-PSGR = (IF T-ClmDetails.IsPassenger = FALSE THEN 2 ELSE 1)THEN DO:
                MESSAGE "Nothing has changed!"
                    VIEW-AS ALERT-BOX INFORMATION.
                RETURN "".
            END.
            ASSIGN  T-ClmDetails.Pin        = Li_Pin
                    T-ClmDetails.Liability  = Li_Liability
                    T-ClmDetails.IsPassenger = (IF RS-PSGR = 1 THEN TRUE ELSE FALSE) .
                    /*T-ClmDetails.T-Exist    = FALSE.*/
        END.
    END CASE.  
    ASSIGN B_Save:SENSITIVE = FALSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveTP Main-Win 
PROCEDURE SaveTP :
/*------------------------------------------------------------------------------
      Purpose:     
      Parameters:  <none>
      Notes:       
    ------------------------------------------------------------------------------*/
Save-TP:
DO TRANSACTION
    ON ERROR  UNDO Save-TP, RETURN "ERROR"
    ON ENDKEY UNDO Save-TP, RETURN "ERROR"
    ON QUIT   UNDO Save-TP, RETURN "ERROR"
    ON STOP   UNDO Save-TP, RETURN "ERROR" 
    WITH FRAME Main-Win :

        FOR EACH T-ClmDetails WHERE T-ClmDetails.ClaimSerNo    = PI_ClmSerNo
                                AND T-ClmDetails.ClaimantType = "T" NO-LOCK:
            FIND ClmDetails  WHERE ClmDetails.ClaimSerNo      = T-ClmDetails.ClaimSerNo
                               AND ClmDetails.ClaimantType    = T-ClmDetails.ClaimantType 
                               AND ClmDetails.ClaimantNo      = T-ClmDetails.ClaimantNo EXCLUSIVE-LOCK NO-ERROR.
            IF NOT AVAIL ClmDetails THEN DO:
                IF LOCKED ClmDetails THEN DO:
                    MESSAGE "Third Party Details Record is locked by another user !" SKIP(1)
                            "Please try sometime later ."
                        VIEW-AS ALERT-BOX ERROR.
                    UNDO Save-TP,RETURN "Error".

                END.
                CREATE ClmDetails.         /*Add*/
                BUFFER-COPY T-ClmDetails TO ClmDetails.
            END.
            ELSE DO:
                IF T-ClmDetails.T-Status = "C" THEN DO: /*Delete*/
                    DELETE ClmDetails.
                END.
                ELSE DO: 
                    BUFFER-COPY T-ClmDetails TO ClmDetails. /*Edit */
                END.
            END.
        END.
END. /*end transaction */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Win 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Win:
   IF PC_Action <> "Edit" THEN RETURN "".
   ASSIGN LI_Nbr = 0.
    
   FIND Claims WHERE Claims.ClaimSerNo = PI_ClmSerNo NO-LOCK NO-ERROR.
   IF NOT AVAIL Claims THEN RETURN "Error".
   FIND Product WHERE Product.Product = Claims.Product NO-LOCK NO-ERROR.
   IF NOT AVAIL Product THEN RETURN "Error".
   RUN TEMPLATEVALUE(Product.Product, "A01", "ATBI", OUTPUT LC_ATBI) .
   
   CASE LC_Action:
        WHEN "Add" THEN DO:
            ENABLE {&List-1}.
            RUN ResetWindow.
            IF RETURN-VALUE <> "" THEN RETURN "Error".

            IF LC_ATBI = "Y" THEN DO:
                ASSIGN RS-Psgr = 2
                       RS-PSGR:SCREEN-VALUE = "2"
                       RS-Psgr:SENSITIVE    = FALSE .
            END.
            
            FIND FIRST T-ClmDetails WHERE T-ClmDetails.ClaimSerNo   = PI_ClmSerNo
                                      AND T-ClmDetails.ClaimantType = "T" NO-LOCK NO-ERROR. 
            IF NOT AVAIL T-ClmDetails THEN DO:
                ASSIGN Li_Nbr   = 1
                       Li_ClmNo = 0 .
            END.
            ELSE DO:
                ASSIGN Li_ClmNo  = T-ClmDetails.ClaimantNo. /* Of last TP*/
                FOR EACH T-ClmDetails WHERE T-ClmDetails.ClaimSerNo   = PI_ClmSerNo 
                                        AND T-ClmDetails.ClaimantType = "T" 
                                        AND T-ClmDetails.T-Status     = "I" NO-LOCK:
                    ASSIGN Li_Nbr = Li_Nbr + 1.
                END.
                ASSIGN Li_Nbr = Li_Nbr + 1.
            END.
                 
            IF Li_Nbr > Pi_NbrTP THEN DO:
                MESSAGE "You cannot add more than " STRING(Pi_NbrTP) " Third Parties !"
                        VIEW-AS ALERT-BOX ERROR.
                ASSIGN LC_Action = "".
                RUN ResetWindow.
                DISABLE {&List-1}.
                APPLY "VALUE-CHANGED" TO TP-BRW.
                RETURN "Error".
            END.
                                        
            ASSIGN LI_ClaimantNo:SCREEN-VALUE = STRING(Li_ClmNo + 1)
                   LI_ClaimantNo = Li_ClmNo + 1.
        END. /*End of action add"*/
        WHEN "Edit" THEN DO:
            IF NOT AVAIL T-ClmDetails THEN RETURN "Error".
            ASSIGN Li_Liability:SENSITIVE = TRUE
                   RS-PSGR:SENSITIVE      = TRUE .
            IF LC_ATBI = "Y" THEN DO:
                ASSIGN RS-Psgr = 2
                       RS-PSGR:SCREEN-VALUE = "2"
                       RS-Psgr:SENSITIVE    = FALSE .
            END.

            FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo 
                              AND ClmDetails.ClaimantType = "T" 
                              AND ClmDetails.ClaimantNo   = LI_ClaimantNo NO-LOCK NO-ERROR.
            IF NOT AVAIL ClmDetails THEN
                ASSIGN Li_Pin:SENSITIVE = TRUE. /*Can edit pin coz still in temp table*/
            ELSE DO:
                FIND FIRST ClaimItem WHERE ClaimItem.ClaimSerNo   = PI_ClmSerNo  
                                       AND ClaimItem.ClaimantType =  ClmDetails.ClaimantType
                                       AND ClaimItem.ClaimantNo   = ClmDetails.ClaimantNo  NO-LOCK NO-ERROR.
                IF NOT AVAIL ClaimItem THEN
                    ASSIGN Li_Pin:SENSITIVE = TRUE.  /*Can edit Pin coz no evaluation found*/
                ELSE ASSIGN Li_Pin:SENSITIVE = FALSE. /*can't edit pin coz evaluation found*/
            END.
            LI_CLaimantNo = T-ClmDetails.ClaimantNo.
        END.
        WHEN "Delete" THEN DO:
            IF NOT AVAIL T-ClmDetails THEN RETURN "Error".
            ASSIGN Li_Pin:SENSITIVE       = FALSE
                   Li_Liability:SENSITIVE = FALSE
                   RS-PSGR:SENSITIVE      = FALSE .
            FIND ClmDetails WHERE ClmDetails.ClaimSerNo        = PI_ClmSerNo
                                   AND ClmDetails.ClaimantType = "T"
                                   AND ClmDetails.ClaimantNo   = LI_ClaimantNo NO-LOCK NO-ERROR.
            IF NOT AVAIL ClmDetails THEN DELETE T-ClmDetails. /*Can delete record coz still in temp table*/
            ELSE DO:
                FIND FIRST ClaimItem WHERE ClaimItem.ClaimSerNo   = PI_ClmSerNo
                                       AND ClaimItem.ClaimantType = ClmDetails.ClaimantType  
                                       AND ClaimItem.ClaimantNo   = ClmDetails.ClaimantNo NO-LOCK NO-ERROR.
                IF NOT AVAIL ClaimItem THEN
                    ASSIGN T-ClmDetails.T-Status = "C"                                                        .
                          /* T-ClmDetails.T-Exist  = FALSE. /*Will be deleted from table coz no evaluation*/*/
                ELSE DO: /*can't delete record coz evaluation found*/
                    MESSAGE "You are not allowed to delete the selected third party!" SKIP
                            "It is already evaluated"
                        VIEW-AS ALERT-BOX ERROR.
                    RETURN "Error".
                END.
            END.
            RUN ResetWindow.
            IF RETURN-VALUE <> "" THEN RETURN "Error".
            {&OPEN-QUERY-TP-BRW}
        END.
    END CASE.
IF LC_Action <> "Delete" THEN B_Save:SENSITIVE = TRUE. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE TemplateValue Main-Win 
PROCEDURE TemplateValue :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAM PC_Prod  AS CHAR NO-UNDO.
DEF INPUT  PARAM PC_Sec   AS CHAR NO-UNDO.
DEF INPUT  PARAM PC_Val   AS CHAR NO-UNDO.
DEF OUTPUT PARAM PC_Param AS CHAR NO-UNDO.

DEF VAR Li_Count          AS INT  NO-UNDO.
DEF VAR LC_ProdKey        AS CHAR NO-UNDO.
DEF VAR LC_ProdStr        AS CHAR NO-UNDO.
DEF VAR LC_Key            AS CHAR NO-UNDO.

ASSIGN LC_ProdKey = "_$" + Product.TemplateCode
       LC_ProdStr = "_(" + LC_ProdKey + ")" + Product.Product + "-" + STRING(Product.Prod_Str,"9999").
               
FIND Codes WHERE Codes.Tbl_Name = LC_ProdStr
             AND Codes.CODE     = PC_Sec
             AND Codes.CODE_Status NO-LOCK NO-ERROR.
IF NOT AVAIL Codes THEN RETURN "CODES-ERROR".
    
ASSIGN LC_Key   = "\" + PC_Val
       Li_Count = LOOKUP(LC_Key,Codes.Eng_Full)
       PC_Param = (IF Li_Count  = 0 THEN "" ELSE ENTRY(Li_Count  + 1,Codes.Eng_Full)).

RETURN PC_PARAM.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateTP Main-Win 
PROCEDURE ValidateTP :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR Li_TotalLiab AS INT NO-UNDO.
DO WITH FRAME Main-Win:
    FOR EACH T-ClmDetails WHERE T-ClmDetails.ClaimSerno   = PI_ClmSerNo
                            AND T-ClmDetails.ClaimantType = "T"
                            AND T-ClmDetails.Status_Code  <> "C" NO-LOCK:
        ASSIGN Li_TotalLiab = Li_TotalLiab + T-ClmDetails.Liability.
    END.
    
    IF Li_TotalLiab > 100 THEN DO:
        MESSAGE "Sum of Liabilities cannot exceed 100%!"
                "You cannot save the records."
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

