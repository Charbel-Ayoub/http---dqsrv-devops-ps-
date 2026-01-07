&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-LIMITS NO-UNDO LIKE ims.UNPSOA.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\re\ProfLim.w
  Description: Cessions / Claims Limits 
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER PC_Class    AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_Class    AS CHAR INIT "" NO-UNDO.
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR LC_Work     AS CHAR  NO-UNDO.
DEF VAR LD_Work     AS DEC   NO-UNDO.
DEF VAR LL_Work     AS LOG   NO-UNDO.
DEF VAR i           AS INT   NO-UNDO.
DEF VAR LL_Changed  AS LOG   NO-UNDO.
DEF VAR LC_Buffer   AS CHAR  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME LIM-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-LIMITS CLOFBUS

/* Definitions for BROWSE LIM-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-LIM-BRW T-LIMITS.TotalFC 
&Scoped-define ENABLED-FIELDS-IN-QUERY-LIM-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-LIM-BRW
&Scoped-define OPEN-QUERY-LIM-BRW OPEN QUERY LIM-BRW FOR EACH T-LIMITS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-LIM-BRW T-LIMITS
&Scoped-define FIRST-TABLE-IN-QUERY-LIM-BRW T-LIMITS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CLOFBUS.Class_Code ~
CLOFBUS.Class_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CLOFBUS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CLOFBUS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CLOFBUS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Choice Btn_Save Btn_Close LIM-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Choice 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-MAIN-BRW 
       MENU-ITEM m_Copy         LABEL "Copy to Clipboard"
       MENU-ITEM m_Paste        LABEL "Paste from Clipboard".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save New Limits"
     BGCOLOR 8 .

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "New" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add a new limit"
     BGCOLOR 8 .

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete limit"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Choice AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Cessions Profile", "P",
"Claims Profile", "C"
     SIZE 19.4 BY 2.38 TOOLTIP "Select Profile"
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.4 BY 1.57.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.4 BY 3.1.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY LIM-BRW FOR 
      T-LIMITS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CLOFBUS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE LIM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS LIM-BRW MAIN-FRAME _STRUCTURED
  QUERY LIM-BRW DISPLAY
      T-LIMITS.TotalFC COLUMN-LABEL "Less than or = to" FORMAT ">>>,>>>,>>>,>>9"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 23.2 BY 10.33
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      CLOFBUS.Class_Code COLUMN-LABEL "Class"
      CLOFBUS.Class_Desc
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 51 BY 15.43
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 1.19 COL 1.6
     LC_Choice AT ROW 2 COL 54.8 NO-LABEL
     B_Add AT ROW 4.71 COL 54
     B_Delete AT ROW 4.71 COL 59.6
     Btn_Save AT ROW 4.71 COL 65
     Btn_Close AT ROW 4.71 COL 70.6
     CLOFBUS.Class_Code AT ROW 6.29 COL 6.2 COLON-ALIGNED
          LABEL "Class"
          VIEW-AS FILL-IN 
          SIZE 10.6 BY 1
          FGCOLOR 1 FONT 8
     LIM-BRW AT ROW 6.29 COL 53.6
     CLOFBUS.Class_Desc AT ROW 7.38 COL 1.6 NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 51 BY 1
          FGCOLOR 1 FONT 4
     " Profile" VIEW-AS TEXT
          SIZE 7.8 BY .62 AT ROW 1.19 COL 54.8
     RECT-2 AT ROW 1.57 COL 53.6
     RECT-1 AT ROW 4.57 COL 53.6
     SPACE(1.39) SKIP(10.76)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Profile Limits".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-LIMITS T "?" NO-UNDO ims UNPSOA
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
/* BROWSE-TAB LIM-BRW Class_Code MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CLOFBUS.Class_Code IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       CLOFBUS.Class_Code:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN CLOFBUS.Class_Desc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L EXP-LABEL                               */
ASSIGN 
       CLOFBUS.Class_Desc:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE
       MAIN-BRW:POPUP-MENU IN FRAME MAIN-FRAME         = MENU POPUP-MENU-MAIN-BRW:HANDLE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE LIM-BRW
/* Query rebuild information for BROWSE LIM-BRW
     _TblList          = "Temp-Tables.T-LIMITS"
     _FldNameList[1]   > Temp-Tables.T-LIMITS.TotalFC
"T-LIMITS.TotalFC" "Less than or = to" ">>>,>>>,>>>,>>9" "decimal" ? ? ? ? ? ? no ""
     _Query            is NOT OPENED
*/  /* BROWSE LIM-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CLOFBUS"
     _FldNameList[1]   > ims.CLOFBUS.Class_Code
"CLOFBUS.Class_Code" "Class" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   = ims.CLOFBUS.Class_Desc
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Profile Limits */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Close MAIN-FRAME
ON CHOOSE OF Btn_Close IN FRAME MAIN-FRAME /* Close */
DO:
   IF LL_Changed THEN DO:
      LL_Work = no.
      MESSAGE "Leaving without Saving then New Limits!" SKIP(1)
              "Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-FRAME
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   IF LL_Changed THEN DO:
      RUN SaveLimits.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add MAIN-FRAME
ON CHOOSE OF B_Add IN FRAME MAIN-FRAME /* New */
DO:
   ASSIGN LD_Work = 0
          LC_Work = (IF LC_Choice = "P" 
                        THEN "Premium Cession Limit"
                        ELSE "Claim Limit").
   RUN util\InpDec.w (LC_Work, "R/I Profile Limit...", ">>>,>>>,>>>,>>9",
                      "Please Enter Limit", INPUT-OUTPUT LD_Work).
   IF LD_Work <= 0 THEN RETURN NO-APPLY.

   FIND T-LIMITS WHERE T-LIMITS.ReferCode = LC_Choice + CLOFBUS.Class_Code
                   AND T-LIMITS.TotalFC   = LD_Work NO-LOCK NO-ERROR.
   IF AVAILABLE T-LIMITS THEN DO:
      MESSAGE "Limit:" TRIM(STRING(LD_Work,">>>,>>>,>>>,>>9")) "Already Exists!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ELSE DO TRANSACTION
           ON ERROR  UNDO, RETURN NO-APPLY
           ON ENDKEY  UNDO, RETURN NO-APPLY
           ON QUIT   UNDO, RETURN NO-APPLY
           ON STOP   UNDO, RETURN NO-APPLY:
      LI_Work = 1.
      FIND LAST T-LIMITS WHERE T-LIMITS.ReferCode = CLOFBUS.Class_Code + LC_Choice NO-LOCK NO-ERROR.
      IF AVAILABLE T-LIMITS THEN LI_Work = T-LIMITS.SerialNo + 1.
      LL_Changed = yes.
      CREATE T-LIMITS.
      ASSIGN T-LIMITS.ReferCode = CLOFBUS.Class_Code + LC_Choice
             T-LIMITS.SerialNo  = LI_Work
             T-LIMITS.TotalFC   = LD_Work.
      RUN OpenLimQuery.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   FIND T-LIMITS WHERE T-LIMITS.ReferCode = CLOFBUS.Class_Code + LC_Choice
                   AND T-LIMITS.TotalFC   = LD_Work EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-LIMITS THEN DO:
      MESSAGE "Limit:" TRIM(STRING(LD_Work,">>>,>>>,>>>,>>9")) "is Locked by another User" SKIP
              "Please Try Sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   DELETE T-LIMITS.
   LL_Changed = yes.
   RUN OpenLimQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Choice MAIN-FRAME
ON VALUE-CHANGED OF LC_Choice IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Choice
          LIM-BRW:TOOLTIP = CLOFBUS.Class_Desc + 
                            (IF LC_Choice = "C" THEN " Claim" ELSE " Premium Cessions") +
                            " Profile Limits".
   RUN OpenLimQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME LIM-BRW
&Scoped-define SELF-NAME LIM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LIM-BRW MAIN-FRAME
ON DELETE-CHARACTER OF LIM-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LIM-BRW MAIN-FRAME
ON ENTRY OF LIM-BRW IN FRAME MAIN-FRAME
DO:
  /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LIM-BRW MAIN-FRAME
ON INSERT-MODE OF LIM-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Add:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LIM-BRW MAIN-FRAME
ON VALUE-CHANGED OF LIM-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-LIMITS THEN DO:
      ASSIGN LD_Work = T-LIMITS.TotalFC.
      ENABLE B_Add B_Delete WITH FRAME MAIN-FRAME.
      IF LD_Work >= 999999999999 THEN
         DISABLE B_Delete WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE B_Delete WITH FRAME MAIN-FRAME.
      ENABLE  B_Add    WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_Add B_Delete WITH FRAME MAIN-FRAME.
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO SELF.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CLOFBUS THEN DO:
      ASSIGN LIM-BRW:TOOLTIP = CLOFBUS.Class_Desc + 
                               (IF LC_Choice = "C" THEN " Claim" ELSE " Premium Cessions") +
                               " Profile Limits".
      RUN OpenLimQuery.
   END.
   ELSE DO:
      OPEN QUERY LIM-BRW 
             FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = ? NO-LOCK.
      DISABLE B_Add B_Delete WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Copy MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_Copy /* Copy to Clipboard */
DO:
   LC_Buffer = "".
   FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = CLOFBUS.Class_Code + LC_Choice NO-LOCK:
       LC_Buffer = LC_Buffer + "," + TRIM(STRING(T-LIMITS.TotalFC,">>>>>>>>>>>9")).
   END.
   ASSIGN LC_Buffer = (IF LC_Buffer <> "" THEN SUBSTR(LC_Buffer,2) ELSE LC_Buffer)
          LC_Work   = (IF LC_Choice = "P" THEN "Premium Cession" ELSE "Claim").
   MESSAGE LC_Work "Limits of:" CLOFBUS.Class_Desc "were Copied to Clipboard" SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Paste
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Paste MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_Paste /* Paste from Clipboard */
DO:
   IF LC_Buffer = "" THEN DO WITH FRAME MAIN-FRAME:
      MESSAGE "Clipboard Buffer is Empty - Nothing to Paste!" SKIP(1)
              "Copy Limits to Clipboard then use Paste." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   LI_Work = NUM-ENTRIES(LC_Buffer).
   FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = CLOFBUS.Class_Code + LC_Choice:
       DELETE T-LIMITS.
   END.
   DO i = 1 TO LI_Work:
      CREATE T-LIMITS.
      ASSIGN T-LIMITS.ReferCode = CLOFBUS.Class_Code + LC_Choice
             T-LIMITS.SerialNo  = i
             T-LIMITS.TotalFC   = DECIMAL(ENTRY(i,LC_Buffer)).
   END.
   LL_Changed = yes.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME LIM-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN lib\CheckTrn.p.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetClass.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   IF PC_Class = "" THEN DO:
      DISPLAY MAIN-BRW WITH FRAME MAIN-FRAME.
      ENABLE  MAIN-BRW WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
   ELSE DO:
      DISPLAY CLOFBUS.Class_Code CLOFBUS.Class_Desc WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LC_Choice.
   END.
   WAIT-FOR CHOOSE OF Btn_Close
         OR CHOOSE OF Btn_Save.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY LC_Choice 
      WITH FRAME MAIN-FRAME.
  ENABLE LC_Choice Btn_Save Btn_Close LIM-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenLimQuery MAIN-FRAME 
PROCEDURE OpenLimQuery :
/*------------------------------------------------------------------------------
  Purpose:
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY LIM-BRW 
          FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = CLOFBUS.Class_Code + LC_Choice
                            NO-LOCK
                BY T-LIMITS.TotalFC.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveLimits MAIN-FRAME 
PROCEDURE SaveLimits :
/*------------------------------------------------------------------------------
  Purpose: 
  ------------------------------------------------------------------------------*/
DEF VAR LC_Limits AS CHAR EXTENT 2 NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Save New Limits & Exit?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   FOR EACH CLOFBUS NO-LOCK:
       ASSIGN LC_Limits = "".
       DO i = 1 TO 2:
          ASSIGN LC_Work = ENTRY(i, "P,C").
          FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = CLOFBUS.Class_Code + LC_Work NO-LOCK:
              LC_Limits[i] = LC_Limits[i] + "," + TRIM(STRING(T-LIMITS.TotalFC,">>>>>>>>>>>9")).
          END.
          LC_Limits[i] = (IF LC_Limits[i] <> "" THEN SUBSTR(LC_Limits[i],2) ELSE LC_Limits[i]).
       END.
       FIND CODES WHERE CODES.Tbl_Name = "_CPROFILE-LIMITS"
                    AND CODES.Code     = CLOFBUS.Class_Code EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF LOCKED CODES THEN DO:
          MESSAGE "Class:" CLOFBUS.Class_Code "Limits are Locked by Another User" SKIP
                  "Class Limits were Not Updated!" SKIP(1)
             VIEW-AS ALERT-BOX WARNING.
          NEXT.
       END.
       IF LC_Limits[1] = "" AND
          LC_Limits[2] = "" THEN DO:
          IF AVAILABLE CODES THEN 
             DELETE CODES.
          NEXT.
       END.
       IF NOT AVAILABLE CODES THEN DO:
          IF NUM-ENTRIES(LC_Limits[1]) = 1 AND
             NUM-ENTRIES(LC_Limits[2]) = 1 THEN NEXT.
          CREATE CODES.
          ASSIGN CODES.Tbl_Name = "_CPROFILE-LIMITS"
                 CODES.Code     = CLOFBUS.Class_Code.
       END.
       ASSIGN CODES.Frn_Full = LC_Limits[1]
              CODES.Arb_Full = LC_Limits[2].
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetClass MAIN-FRAME 
PROCEDURE SetClass :
/*------------------------------------------------------------------------------
  Purpose: 
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH CLOFBUS NO-LOCK:
       IF NOT CAN-FIND(CODES WHERE CODES.Tbl_Name = "_CPROFILE-LIMITS"
                               AND CODES.Code     = CLOFBUS.Class_Code NO-LOCK)
          THEN DO:
          CREATE T-LIMITS.
          ASSIGN T-LIMITS.ReferCode = CLOFBUS.Class_Code + "C"
                 T-LIMITS.TotalFC   = 999999999999.
          CREATE T-LIMITS.
          ASSIGN T-LIMITS.ReferCode = CLOFBUS.Class_Code + "P"
                 T-LIMITS.TotalFC   = 999999999999.
          NEXT.
       END.
       FOR EACH CODES WHERE CODES.Tbl_Name = "_CPROFILE-LIMITS"
                        AND CODES.Code     = CLOFBUS.Class_Code NO-LOCK:
           /* Cession Limits */
           IF CODES.Frn_Full = "" THEN DO:
              CREATE T-LIMITS.
              ASSIGN T-LIMITS.ReferCode = CLOFBUS.Class_Code + "P"
                     T-LIMITS.SerialNo  = 1
                     T-LIMITS.TotalFC   = 999999999999.
           END.
           ELSE DO:
              LI_Work = NUM-ENTRIES(CODES.Frn_Full).
              DO i = 1 TO LI_Work:
                 CREATE T-LIMITS.
                 ASSIGN T-LIMITS.ReferCode = CLOFBUS.Class_Code + "P"
                        T-LIMITS.SerialNo  = i
                        T-LIMITS.TotalFC   = DECIMAL(ENTRY(i,CODES.Frn_Full)).
              END.
           END.
           /* Claim Limits */
           IF CODES.Arb_Full = "" THEN DO:
              CREATE T-LIMITS.
              ASSIGN T-LIMITS.ReferCode = CLOFBUS.Class_Code + "C"
                     T-LIMITS.SerialNo  = 1
                     T-LIMITS.TotalFC   = 999999999999.
           END.
           ELSE DO:
              LI_Work = NUM-ENTRIES(CODES.Arb_Full).
              DO i = 1 TO LI_Work:
                 CREATE T-LIMITS.
                 ASSIGN T-LIMITS.ReferCode = CLOFBUS.Class_Code + "C"
                        T-LIMITS.SerialNo  = i
                        T-LIMITS.TotalFC   = DECIMAL(ENTRY(i,CODES.Arb_Full)).
              END.
           END.
       END.
   END.
   LL_Changed = no.
   IF PC_Class = "" THEN DO:
      OPEN QUERY MAIN-BRW
             FOR EACH CLOFBUS NO-LOCK.
   END.
   ELSE DO:
      FIND CLOFBUS WHERE CLOFBUS.Class_Code = PC_Class NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CLOFBUS THEN DO:
         MESSAGE "Could Not Find Class of Business:" PC_Class SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


