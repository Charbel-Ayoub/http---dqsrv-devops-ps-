&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-LIMITS NO-UNDO LIKE UNPSOA.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\group\AgeLimits.w
  Description: Group Medical Age Limits
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER GROUPS  FOR GROUPS.
DEF INPUT PARAMETER  PC_TarifBase AS CHAR NO-UNDO.
&ELSE
FIND GROUPS WHERE GROUPS.Grp_SerNo = 108 NO-LOCK NO-ERROR.
DEF VAR PC_TarifBase AS CHAR  INIT "A" NO-UNDO.
&ENDIF
/* Local Variable Definitions ---                                       */

DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LD_Work         AS DEC   NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR i               AS INT   NO-UNDO.
DEF VAR LC_BnfLimits    AS CHAR  NO-UNDO.
DEF VAR LC_AllLimits    AS CHAR  NO-UNDO.
DEF VAR LC_SelfLimits   AS CHAR  NO-UNDO.
DEF VAR LC_DepnLimits   AS CHAR  NO-UNDO.
DEF VAR LL_Changed      AS LOG   NO-UNDO.
DEF VAR LL_SameLimit    AS LOG   NO-UNDO.
DEF VAR LC_Limits       AS CHAR  NO-UNDO.

DEF BUFFER B-LIMITS FOR T-LIMITS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME LIM-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-LIMITS

/* Definitions for BROWSE LIM-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-LIM-BRW T-LIMITS.TotalFC 
&Scoped-define ENABLED-FIELDS-IN-QUERY-LIM-BRW 
&Scoped-define QUERY-STRING-LIM-BRW FOR EACH T-LIMITS ~
      WHERE T-LIMITS.ReferCode = LC_LimitFor NO-LOCK
&Scoped-define OPEN-QUERY-LIM-BRW OPEN QUERY LIM-BRW FOR EACH T-LIMITS ~
      WHERE T-LIMITS.ReferCode = LC_LimitFor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-LIM-BRW T-LIMITS
&Scoped-define FIRST-TABLE-IN-QUERY-LIM-BRW T-LIMITS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Save Btn_Close Btn_Copy LIM-BRW ~
LC_LimitFor RECT-3 
&Scoped-Define DISPLAYED-FIELDS GROUPS.Group_ID 
&Scoped-define DISPLAYED-TABLES GROUPS
&Scoped-define FIRST-DISPLAYED-TABLE GROUPS
&Scoped-Define DISPLAYED-OBJECTS LC_GrpName LC_LimitFor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Copy 
     LABEL "Copy to Dependant" 
     SIZE 28.8 BY 1.14.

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

DEFINE VARIABLE LC_GrpName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 84.6 BY 1 TOOLTIP "PolicyHolder"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_LimitFor AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Benefits", "0",
"Member", "1",
"Dependant", "2"
     SIZE 16.4 BY 3.05
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 55 BY 1.57.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 99.8 BY 12.05.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30 BY 3.81.

DEFINE RECTANGLE RECT-92
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 30 BY 2.29.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY LIM-BRW FOR 
      T-LIMITS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE LIM-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS LIM-BRW MAIN-FRAME _STRUCTURED
  QUERY LIM-BRW DISPLAY
      T-LIMITS.TotalFC COLUMN-LABEL "Less!than!or = to" FORMAT "99":U
            LABEL-FGCOLOR 9
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 11.4 BY 10.05
         BGCOLOR 8 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Add AT ROW 1.62 COL 78.2
     B_Delete AT ROW 1.62 COL 83.8
     Btn_Save AT ROW 1.62 COL 89.2
     Btn_Close AT ROW 1.62 COL 94.8
     Btn_Copy AT ROW 1.67 COL 47.6
     GROUPS.Group_ID AT ROW 1.81 COL 4.2 COLON-ALIGNED
          LABEL "ID"
          VIEW-AS FILL-IN 
          SIZE 27.6 BY 1
          BGCOLOR 1 FGCOLOR 15 
     LC_GrpName AT ROW 3.1 COL 2.8 NO-LABEL
     LIM-BRW AT ROW 3.1 COL 88.6
     LC_LimitFor AT ROW 5.05 COL 52 NO-LABEL
     RECT-92 AT ROW 6 COL 46.4
     RECT-1 AT ROW 1.43 COL 46.4
     RECT-2 AT ROW 1.43 COL 1.6
     RECT-3 AT ROW 4.48 COL 46.4
     " Group" VIEW-AS TEXT
          SIZE 7.8 BY .62 AT ROW 1.1 COL 2.8
     " Set Age Brackets For" VIEW-AS TEXT
          SIZE 22 BY .62 AT ROW 4.19 COL 48.2
     SPACE(31.39) SKIP(8.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Group Medical Tarif Age Limits".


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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB LIM-BRW LC_GrpName MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GROUPS.Group_ID IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_GrpName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-92 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE LIM-BRW
/* Query rebuild information for BROWSE LIM-BRW
     _TblList          = "Temp-Tables.T-LIMITS"
     _Where[1]         = "Temp-Tables.T-LIMITS.ReferCode = LC_LimitFor"
     _FldNameList[1]   > Temp-Tables.T-LIMITS.TotalFC
"T-LIMITS.TotalFC" "Less!than!or = to" "99" "decimal" ? ? ? ? 9 ? no "" no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE LIM-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Group Medical Tarif Age Limits */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Group Medical Tarif Age Limits */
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


&Scoped-define SELF-NAME Btn_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Copy MAIN-FRAME
ON CHOOSE OF Btn_Copy IN FRAME MAIN-FRAME /* Copy to Dependant */
DO:
   RUN CopyLimits.
   IF RETURN-VALUE = "" THEN DO:
      IF LC_LimitFor = "1" THEN
         LC_Work = "Member's Age Brackets were Copied to Dependant's Brackets.".
      ELSE
         LC_Work = "Dependant's Age Brackets were Copied to Member's Brackets.".
   END.
   LL_Changed = yes.
   MESSAGE LC_Work SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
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
          LC_Work = ENTRY(INTEGER(LC_LimitFor) + 1, "Benefits,Group Member,Dependant") +
                    " Age Bracket Upper Limit".
   RUN util\InpDec.w (LC_Work, "Group Medical Tarif Age Limit...", "99",
                      "Please Enter Age Bracket Upper Limit", INPUT-OUTPUT LD_Work).
   IF LD_Work <= 0 THEN RETURN NO-APPLY.

   FIND T-LIMITS WHERE T-LIMITS.ReferCode = LC_LimitFor
                   AND T-LIMITS.TotalFC   = LD_Work NO-LOCK NO-ERROR.
   IF AVAILABLE T-LIMITS THEN DO:
      MESSAGE "Age Limit:" TRIM(STRING(LD_Work,"99")) "Already Exists!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ELSE DO TRANSACTION
           ON ERROR  UNDO, RETURN NO-APPLY
           ON ENDKEY UNDO, RETURN NO-APPLY
           ON QUIT   UNDO, RETURN NO-APPLY
           ON STOP   UNDO, RETURN NO-APPLY:
      LI_Work = 1.
      FIND LAST T-LIMITS WHERE T-LIMITS.ReferCode = LC_LimitFor NO-LOCK NO-ERROR.
      IF AVAILABLE T-LIMITS THEN LI_Work = T-LIMITS.SerialNo + 1.
      LL_Changed = yes.
      CREATE T-LIMITS.
      ASSIGN T-LIMITS.ReferCode = LC_LimitFor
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
   LI_Work = LD_Work.
   FIND T-LIMITS WHERE T-LIMITS.ReferCode = LC_LimitFor
                   AND T-LIMITS.TotalFC   = LD_Work EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE T-LIMITS THEN DO:
      MESSAGE "Age Limit:" TRIM(STRING(LD_Work,"99")) "is Locked by another User" SKIP
              "Please Try Sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   DELETE T-LIMITS.
   LL_Changed = yes.
   RUN OpenLimQuery.
   LD_Work = LI_Work.
   FIND FIRST T-LIMITS WHERE T-LIMITS.ReferCode = LC_LimitFor
                         AND T-LIMITS.TotalFC   > LD_Work NO-LOCK NO-ERROR.
   IF AVAILABLE T-LIMITS THEN DO:
      REPOSITION LIM-BRW TO RECID RECID(T-LIMITS) NO-ERROR.
      APPLY "ENTRY" TO LIM-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_LimitFor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_LimitFor MAIN-FRAME
ON VALUE-CHANGED OF LC_LimitFor IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_LimitFor.
   CASE LC_LimitFor:
        WHEN "0" THEN DISABLE Btn_Copy WITH FRAME MAIN-FRAME.
        WHEN "1" THEN ASSIGN Btn_Copy:LABEL = "Copy to Dependant".
        WHEN "2" THEN ASSIGN Btn_Copy:LABEL = "Copy to Member".
   END CASE.
   IF LC_LimitFor > "0" THEN
      ENABLE Btn_Copy WITH FRAME MAIN-FRAME.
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
      IF LD_Work >= 99 THEN
         DISABLE B_Delete WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE B_Delete WITH FRAME MAIN-FRAME.
      ENABLE  B_Add    WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN enable_UI.
   IF PC_TarifBase <> "A" THEN DO:
      LC_LimitFor:DISABLE("Member").
      LC_LimitFor:DISABLE("Dependant").
   END.
   APPLY "VALUE-CHANGED" TO LC_LimitFor.
   WAIT-FOR CHOOSE OF Btn_Close
         OR CHOOSE OF Btn_Save.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyLimits MAIN-FRAME 
PROCEDURE CopyLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_WORK = (IF LC_LimitFor = "1" THEN "2" ELSE "1").
   FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = LC_Work:
       DELETE T-LIMITS.
   END.
   FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = LC_LimitFor NO-LOCK:
       CREATE B-LIMITS.
       BUFFER-COPY T-LIMITS
                TO B-LIMITS
            ASSIGN B-LIMITS.ReferCode = LC_Work.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LC_GrpName LC_LimitFor 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE GROUPS THEN 
    DISPLAY GROUPS.Group_ID 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Save Btn_Close Btn_Copy LIM-BRW LC_LimitFor RECT-3 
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
          FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = LC_LimitFor
                            NO-LOCK
                BY T-LIMITS.TotalFC.
   APPLY "ENTRY" TO LIM-BRW.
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
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Save New Limits & Exit?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   CLOSE QUERY LIM-BRW.
   ASSIGN LC_Limits = "".
   FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = "0" NO-LOCK
          BY T-LIMITS.TotalFC:
       LC_Limits = LC_Limits + "," + TRIM(STRING(T-LIMITS.TotalFC,"99")).
   END.
   ASSIGN LC_BnfLimits  = (IF LC_Limits <> "" THEN SUBSTR(LC_Limits,2) ELSE LC_Limits)
          LC_Limits = "".
   FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = "1" NO-LOCK
          BY T-LIMITS.TotalFC:
       LC_Limits = LC_Limits + "," + TRIM(STRING(T-LIMITS.TotalFC,"99")).
   END.
   ASSIGN LC_SelfLimits = (IF LC_Limits <> "" THEN SUBSTR(LC_Limits,2) ELSE LC_Limits)
          LC_Limits = "".
   FOR EACH T-LIMITS WHERE T-LIMITS.ReferCode = "2" NO-LOCK
          BY T-LIMITS.TotalFC:
       LC_Limits = LC_Limits + "," + TRIM(STRING(T-LIMITS.TotalFC,"99")).
   END.
   ASSIGN LC_DepnLimits = (IF LC_Limits <> "" THEN SUBSTR(LC_Limits,2) ELSE LC_Limits)
          LC_AllLimits  = LC_BnfLimits + "/" + LC_SelfLimits + "/" + LC_DepnLimits.
   DO TRANSACTION
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
      FIND CURRENT GROUPS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE GROUPS THEN DO:
         MESSAGE "Group Record is Currently Locked by another user!" SKIP(1)
                 "Please try sometimes later," SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      IF NUM-ENTRIES(GROUPS.OtherData,"|") < 2 THEN DO:
         ASSIGN GROUPS.OtherData = GROUPS.OtherData + "||||".
      END.
      ASSIGN ENTRY(2,GROUPS.OtherData,"|") = LC_AllLimits.
      FIND CURRENT GROUPS NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN lib\GetPName.p (GROUPS.PIN, no, OUTPUT LC_GrpName).
   IF NUM-ENTRIES(GROUPS.OtherData,"|") < 2 THEN DO:
         ASSIGN LC_BnfLimits  = "99"
                LC_SelfLimits = (IF PC_TarifBase = "A" THEN "99" ELSE "")
                LC_DepnLimits = LC_SelfLimits.
   END.
   ELSE DO:
      LC_AllLimits = ENTRY(2,GROUPS.OtherData,"|").
      IF LC_AllLimits = "" THEN DO:
         ASSIGN LC_BnfLimits  = "99"
                LC_SelfLimits = (IF PC_TarifBase = "A" THEN "99" ELSE "")
                LC_DepnLimits = LC_SelfLimits.
      END.
      ELSE DO:
         ASSIGN LC_BnfLimits  = ENTRY(1,LC_AllLimits,"/")
                LC_SelfLimits = (IF PC_TarifBase = "A" THEN ENTRY(2,LC_AllLimits,"/") ELSE "")
                LC_DepnLimits = (IF PC_TarifBase = "A" THEN ENTRY(3,LC_AllLimits,"/") ELSE "").
      END.
   END.
   ASSIGN LL_Changed = no
          LI_Work = NUM-ENTRIES(LC_BnfLimits)
          LC_LimitFor = "0".
   DO i = 1 TO LI_Work:
      CREATE T-LIMITS.
      ASSIGN T-LIMITS.ReferCode = "0"
             T-LIMITS.SerialNo  = i
             T-LIMITS.TotalFC   = INTEGER(ENTRY(i,LC_BnfLimits)).
   END.
   IF PC_TarifBase <> "A" THEN RETURN "".
   
   LI_Work = NUM-ENTRIES(LC_SelfLimits).
   DO i = 1 TO LI_Work:
      CREATE T-LIMITS.
      ASSIGN T-LIMITS.ReferCode = "1"
             T-LIMITS.SerialNo  = i
             T-LIMITS.TotalFC   = INTEGER(ENTRY(i,LC_SelfLimits)).
   END.
   LI_Work = NUM-ENTRIES(LC_DepnLimits).
   DO i = 1 TO LI_Work:
      CREATE T-LIMITS.
      ASSIGN T-LIMITS.ReferCode = "2"
             T-LIMITS.SerialNo  = i
             T-LIMITS.TotalFC   = INTEGER(ENTRY(i,LC_DepnLimits)).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

