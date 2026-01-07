&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-SYSLOG NO-UNDO LIKE SYSLOG.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
  File: util\DBSysLog.w
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LI_FStno        AS INT   NO-UNDO.
DEF VAR LI_TStno        AS INT   NO-UNDO.
DEF VAR LI_FUser        AS INT   NO-UNDO.
DEF VAR LI_TUser        AS INT   NO-UNDO.
DEF VAR LC_User         AS CHAR  NO-UNDO.
DEF VAR LL_View         AS LOG   NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LL_Audit        AS LOG   NO-UNDO.
DEF VAR LL_Print        AS LOG   NO-UNDO.
DEF VAR LL_Clean        AS LOG   NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LI_ShowAll      AS INT   NO-UNDO.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SYSLOG

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW SYSLOG.LogDate SYSLOG.LogTime ~
SYSLOG.Stno GetUserID(SYSLOG.User_No) SYSLOG.AlertLevel SYSLOG.Module ~
IF (SYSLOG.CheckDate = ?) THEN ("") ELSE ("Viewed by: " + trim(string(SYSLOG.CheckBy,">>>>>9")) + " on: " + string(SYSLOG.CheckDate,"99/99/9999")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH SYSLOG ~
      WHERE SYSLOG.LogDate >= LD_FromDate ~
 AND SYSLOG.LogDate <= LD_ToDate NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW SYSLOG
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW SYSLOG


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SYSLOG.LogMsg 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES SYSLOG
&Scoped-define FIRST-ENABLED-TABLE SYSLOG
&Scoped-Define ENABLED-OBJECTS RECT-1 MAIN-BRW LD_FromDate LD_ToDate ~
LI_Station LI_Alert LC_Subject CB_Users Bn_Today B_Reports Btn_OK Bn_Month ~
LL_Viewed 
&Scoped-Define DISPLAYED-FIELDS SYSLOG.LogMsg 
&Scoped-Define DISPLAYED-OBJECTS LD_FromDate LD_ToDate LI_Station LI_Alert ~
LC_Subject CB_Users LL_Viewed 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LD_FromDate LD_ToDate LI_Station LI_Alert LC_Subject 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetUserID MAIN-FRAME 
FUNCTION GetUserID RETURNS CHARACTER
  ( PI_UserNo AS INT )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Clean 
     LABEL "Clean Displayed Records" 
     SIZE 27.6 BY 1.14.

DEFINE BUTTON Bn_DeleteReloaded 
     LABEL "Delete Reloaded" 
     SIZE 19.8 BY 1.14 TOOLTIP "Delete Reloaded Log Records".

DEFINE BUTTON Bn_Load 
     LABEL "Load System Log Records" 
     SIZE 28 BY 1.14.

DEFINE BUTTON Bn_Month 
     LABEL "&Month" 
     SIZE 11 BY 1 TOOLTIP "Show Month's Events only".

DEFINE BUTTON Bn_Today 
     LABEL "To&day" 
     SIZE 11 BY 1 TOOLTIP "Show Today's Events only".

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Reports":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Selected Events".

DEFINE BUTTON B_View 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "View Events":L 
     SIZE 5.6 BY 1.24 TOOLTIP "View Selected Events".

DEFINE VARIABLE CB_Users AS CHARACTER FORMAT "X(256)":U 
     LABEL "&User" 
     VIEW-AS COMBO-BOX INNER-LINES 20
     LIST-ITEMS "Item 1" 
     SIZE 49.4 BY 1 TOOLTIP "Select User"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Subject AS CHARACTER FORMAT "X(26)":U 
     LABEL "Subject" 
     VIEW-AS FILL-IN 
     SIZE 19.8 BY 1 TOOLTIP "Subject Beginning with..."
     BGCOLOR 15 FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "Show &From" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "&To" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Alert AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "&Alert >" 
     VIEW-AS FILL-IN 
     SIZE 5.8 BY 1 TOOLTIP "Alert Level Greater than..."
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_Station AS INTEGER FORMAT "99":U INITIAL 0 
     LABEL "&Stno" 
     VIEW-AS FILL-IN 
     SIZE 6 BY 1 TOOLTIP "Restrict to Station no..."
     BGCOLOR 15 FGCOLOR 4 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 1.62.

DEFINE VARIABLE LL_Viewed AS LOGICAL INITIAL no 
     LABEL "Viewed" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.4 BY .81
     FGCOLOR 4  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      SYSLOG SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      SYSLOG.LogDate COLUMN-LABEL "Date Occured"
      SYSLOG.LogTime COLUMN-LABEL "T i m e"
      SYSLOG.Stno COLUMN-LABEL " Stno"
      GetUserID(SYSLOG.User_No) COLUMN-LABEL "U s e r  ID." FORMAT "X(12)"
      SYSLOG.AlertLevel COLUMN-LABEL " (*)" FORMAT ">>" COLUMN-FGCOLOR 12
      SYSLOG.Module COLUMN-LABEL "Subject" FORMAT "X(25)"
      IF (SYSLOG.CheckDate = ?) THEN ("") ELSE ("Viewed by: " + trim(string(SYSLOG.CheckBy,">>>>>9")) + " on: " + string(SYSLOG.CheckDate,"99/99/9999")) COLUMN-LABEL "Notes" FORMAT "X(33)"
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 111.6 BY 11.43
         BGCOLOR 15 FGCOLOR 1  TOOLTIP "System Log Events".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     MAIN-BRW AT ROW 3.38 COL 1.4
     LD_FromDate AT ROW 1.1 COL 11.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 2.19 COL 11.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Station AT ROW 1.1 COL 43.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_Alert AT ROW 1.1 COL 57 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Subject AT ROW 1.1 COL 72.8 COLON-ALIGNED
     CB_Users AT ROW 2.24 COL 43.4 COLON-ALIGNED
     B_View AT ROW 1.76 COL 95.8 HELP
          "View Events"
     Bn_Today AT ROW 1.1 COL 27.6
     B_Reports AT ROW 1.76 COL 101.4 HELP
          "Reports"
     Btn_OK AT ROW 1.76 COL 106.8
     Bn_Month AT ROW 2.19 COL 27.6
     Bn_Clean AT ROW 14.91 COL 1.4
     Bn_Load AT ROW 14.91 COL 30.2
     Bn_DeleteReloaded AT ROW 14.91 COL 73.6
     SYSLOG.Reloaded AT ROW 15.1 COL 59
          VIEW-AS TOGGLE-BOX
          SIZE 13.6 BY .81
          FGCOLOR 3 
     LL_Viewed AT ROW 15.1 COL 101.6
     SYSLOG.LogMsg AT ROW 16.14 COL 1.4 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 111.6 BY 6.67
          BGCOLOR 15 FGCOLOR 9 
     RECT-1 AT ROW 1.57 COL 95.4
     SPACE(1.19) SKIP(19.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "System Log Events Viewer".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-SYSLOG T "?" NO-UNDO ims SYSLOG
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
/* BROWSE-TAB MAIN-BRW 1 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Clean IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_DeleteReloaded IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_DeleteReloaded:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_Load IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Load:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_View IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Subject IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Alert IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_Station IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       SYSLOG.LogMsg:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR TOGGLE-BOX SYSLOG.Reloaded IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       SYSLOG.Reloaded:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.SYSLOG"
     _Options          = "NO-LOCK"
     _Where[1]         = "SYSLOG.LogDate >= LD_FromDate
 AND SYSLOG.LogDate <= LD_ToDate"
     _FldNameList[1]   > ims.SYSLOG.LogDate
"LogDate" "Date Occured" ? "date" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.SYSLOG.LogTime
"LogTime" "T i m e" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.SYSLOG.Stno
"Stno" " Stno" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"GetUserID(SYSLOG.User_No)" "U s e r  ID." "X(12)" ? ? ? ? ? ? ? no ?
     _FldNameList[5]   > ims.SYSLOG.AlertLevel
"AlertLevel" " (*)" ">>" "integer" ? 12 ? ? ? ? no ?
     _FldNameList[6]   > ims.SYSLOG.Module
"Module" "Subject" "X(25)" "character" ? ? ? ? ? ? no ?
     _FldNameList[7]   > "_<CALC>"
"IF (SYSLOG.CheckDate = ?) THEN ("""") ELSE (""Viewed by: "" + trim(string(SYSLOG.CheckBy,"">>>>>9"")) + "" on: "" + string(SYSLOG.CheckDate,""99/99/9999""))" "Notes" "X(33)" ? ? 12 ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* System Log Events Viewer */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* System Log Events Viewer */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Clean
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Clean MAIN-FRAME
ON CHOOSE OF Bn_Clean IN FRAME MAIN-FRAME /* Clean Displayed Records */
DO:
   DEF VAR LC_LogDir    AS CHAR NO-UNDO.
   DEF VAR LC_LogFile   AS CHAR NO-UNDO.
   DEF VAR LI_FileSize  AS INT  NO-UNDO.
   DEF VAR CRLF         AS CHAR NO-UNDO.
   DEF VAR LI_Deleted   AS INT  NO-UNDO.

   ASSIGN LL_Work = no
          CRLF    = Chr(13) + Chr(10).
   MESSAGE "Sure you want to Delete Displayed Records?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Cleaning System Events..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN lib\GetParam.p ("_SYSTEM.INI", "_LOG-FILES-DIR", OUTPUT LC_LOGDir).
   IF RETURN-VALUE = "ERROR" THEN LC_LOGDIR = "".
   ASSIGN LI_Work    = GI_UserNo
          GI_UserNo  = 0
          LC_LogFile = LC_LOGDir + "\LOG\IMS2SYS.LOG".
   OUTPUT STREAM R-STREAM TO VALUE(LC_LogFile) APPEND NO-ECHO NO-MAP.
   FOR EACH SYSLOG WHERE SYSLOG.LogDate >= LD_FromDate
                     AND SYSLOG.LogDate <= LD_ToDate 
                     AND SYSLOG.User_No >= LI_ShowAll:
       IF SYSLOG.AlertLevel > 4 AND 
          SYSLOG.CheckBy = 0 THEN NEXT.
       IF SYSLOG.Reloaded = no THEN DO:
          LI_Deleted = LI_Deleted + 1.
          EXPORT STREAM R-STREAM
                 SYSLOG.
       END.
       DELETE SYSLOG.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   MESSAGE LI_Deleted "Records were Deleted!"
      VIEW-AS ALERT-BOX INFORMATION.
   IF LI_Deleted > 0 THEN DO:
      INPUT FROM VALUE(LC_LogFile) NO-ECHO.
      SEEK INPUT TO END.
      ASSIGN LI_FileSize = SEEK(INPUT).
      INPUT CLOSE.
      RUN DBSYSLOG IN DQ-LIB1 ("System","CleanLog",99,"User: " + GC_UserID + "  Deleted " +
                               TRIM(STRING(LI_Deleted,">>>>>>>>9")) + " Log Records From: " +
                               STRING(LD_FromDate,"99/99/9999") + " To: " +
                               STRING(LD_ToDate,"99/99/9999") + CRLF + "Appended to: " +
                               LC_LogFile + CRLF + "Size in Bytes: " +
                               TRIM(STRING(LI_FileSize, ">>>>>>>>>>>9"))).
   END.
   GI_UserNo = LI_Work.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_DeleteReloaded
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_DeleteReloaded MAIN-FRAME
ON CHOOSE OF Bn_DeleteReloaded IN FRAME MAIN-FRAME /* Delete Reloaded */
DO:
   DEF VAR LC_LogDir    AS CHAR NO-UNDO.
   DEF VAR LC_LogFile   AS CHAR NO-UNDO.
   DEF VAR LI_FileSize  AS INT  NO-UNDO.
   DEF VAR CRLF         AS CHAR NO-UNDO.

   ASSIGN LL_Work = no
          CRLF    = Chr(13) + Chr(10).
   MESSAGE "Sure you want to Delete Reloaded Records?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Cleaning Reloaded Events..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   FOR EACH SYSLOG WHERE SYSLOG.Reloaded = yes:
       DELETE SYSLOG.
   END.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Load MAIN-FRAME
ON CHOOSE OF Bn_Load IN FRAME MAIN-FRAME /* Load System Log Records */
DO:
   DEF VAR LC_LogDir    AS CHAR NO-UNDO.
   DEF VAR LC_LogFile   AS CHAR NO-UNDO.
   DEF VAR LI_Loaded    AS INT  NO-UNDO.
   DEF VAR CRLF         AS CHAR NO-UNDO.

   ASSIGN LL_Work = no
          CRLF    = Chr(13) + Chr(10).
   MESSAGE "Sure you want to Reload Records of Displayed Dates?" 
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Cleaning System Events..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN lib\GetParam.p ("_SYSTEM.INI", "_LOG-FILES-DIR", OUTPUT LC_LOGDir).
   IF RETURN-VALUE = "ERROR" THEN LC_LOGDIR = "".
   ASSIGN LC_LogFile = LC_LOGDir + "\LOG\IMS2SYS.LOG".
   FOR EACH T-SYSLOG:
       DELETE T-SYSLOG.
   END.
   INPUT FROM VALUE(LC_LogFile) NO-ECHO.
   REPEAT:
      CREATE T-SYSLOG.
      IMPORT T-SYSLOG.
   END.
   INPUT CLOSE.
   LI_Loaded = 0.
   FOR EACH T-SYSLOG WHERE T-SYSLOG.LogDate >= LD_FromDate
                       AND T-SYSLOG.LogDate <= LD_ToDate NO-LOCK:
       IF LI_Station > 0 AND
          T-SYSLOG.Stno <> STRING(LI_Station,"99") THEN NEXT.
       IF LI_Alert > 0 AND
          T-SYSLOG.AlertLevel <= LI_Alert THEN NEXT.
       IF LC_Subject <> "" AND
          NOT T-SYSLOG.Module BEGINS LC_Subject THEN NEXT.
       IF LC_User <> " All Users" AND
          T-SYSLOG.User_No <> LI_FUser THEN NEXT.
       LI_Loaded = LI_Loaded + 1.
       CREATE SYSLOG.
       BUFFER-COPY T-SYSLOG
                TO   SYSLOG
            ASSIGN SYSLOG.Reloaded = yes.
   END.
   MESSAGE LI_Loaded "Records were Loaded."
      VIEW-AS ALERT-BOX INFORMATION.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Month MAIN-FRAME
ON CHOOSE OF Bn_Month IN FRAME MAIN-FRAME /* Month */
DO:
   ASSIGN LD_FromDate = DATE(MONTH(LD_FromDate),1,YEAR(LD_FromDate)).
   IF MONTH(LD_FromDate) = 12 THEN
      ASSIGN LD_ToDate   = DATE(MONTH(LD_FromDate),31,YEAR(LD_FromDate)).
   ELSE
      ASSIGN LD_ToDate   = DATE(MONTH(LD_FromDate) + 1,1,YEAR(LD_FromDate)) - 1.
   IF LD_Todate > TODAY THEN
      LD_Todate = TODAY.
   DISPLAY LD_FromDate LD_ToDate
      WITH FRAME MAIN-FRAME.
   APPLY "CHOOSE" TO B_View.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Today
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Today MAIN-FRAME
ON CHOOSE OF Bn_Today IN FRAME MAIN-FRAME /* Today */
DO:
   ASSIGN LD_FromDate = TODAY
          LD_ToDate   = TODAY.
   DISPLAY LD_FromDate LD_ToDate
      WITH FRAME MAIN-FRAME.
   APPLY "CHOOSE" TO B_View.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_View MAIN-FRAME
ON CHOOSE OF B_View IN FRAME MAIN-FRAME /* View Events */
DO:
  ASSIGN {&LIST-2}
         LI_FStno = 0
         LI_TStno = 9999
         LI_FUser = 1
         LI_TUser = 9999999
         SELF:SENSITIVE = no
         LC_User  = CB_Users:SCREEN-VALUE.
         
  IF LI_Station > 0 THEN
     ASSIGN LI_FStno = LI_Station
            LI_TStno = LI_Station.

  IF LC_User <> " All Users" AND
     LC_User <> " System" THEN DO:
     FIND USERS WHERE USERS.User_Id = LC_User NO-LOCK NO-ERROR.
     IF NOT AVAILABLE USERS THEN DO:
        MESSAGE "User ID" LC_User "Not Found!" SKIP(1)
                "Parameter will not be Used." SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
     END.
     ELSE DO:
        ASSIGN LI_FUser = USERS.User_No
               LI_TUser = USERS.User_No.
     END.
  END.
  RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Users MAIN-FRAME
ON VALUE-CHANGED OF CB_Users IN FRAME MAIN-FRAME /* User */
DO:
   ASSIGN {&SELF-NAME}
          LC_User = {&SELF-NAME}:SCREEN-VALUE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate MAIN-FRAME
ON LEAVE OF LD_FromDate IN FRAME MAIN-FRAME /* Show From */
DO:
   ASSIGN {&SLEF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Viewed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Viewed MAIN-FRAME
ON VALUE-CHANGED OF LL_Viewed IN FRAME MAIN-FRAME /* Viewed */
DO:
   FIND CURRENT SYSLOG EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SYSLOG THEN DO:
      MESSAGE "Cannot Update Record!"
         VIEW-AS ALERT-BOX ERROR.
      DISPLAY LL_Viewed WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   ASSIGN LL_Viewed.
   ASSIGN SYSLOG.CheckBy   = (IF LL_Viewed THEN GI_UserNo ELSE 0)
          SYSLOG.CheckDate = (IF LL_Viewed THEN TODAY     ELSE ?).
   FIND CURRENT SYSLOG EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   MAIN-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_Viewed:SENSITIVE THEN DO:
      LL_Viewed = NOT LL_Viewed.
      DISPLAY LL_Viewed WITH FRAME MAIN-FRAME.
      APPLY "VALUE-CHANGED" TO LL_Viewed.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON OFF-END OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON OFF-HOME OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE SYSLOG THEN DO:
     IF LL_Audit THEN DO:
        ASSIGN LL_Viewed = (SYSLOG.CheckBy > 0)
               LL_Viewed:SCREEN-VALUE = string(LL_Viewed,"yes/no")
               LL_Viewed:SENSITIVE = (SYSLOG.CheckBy = 0) OR 
                                     (GI_UserNo = SYSLOG.CheckBy) OR
                                     GL_Develop.
        DISPLAY LL_Viewed
           WITH FRAME MAIN-FRAME.
        
     END.
     ASSIGN B_Reports:SENSITIVE = LL_Print.
     IF SYSLOG.AlertLevel < 5 THEN
        ASSIGN SYSLOG.LogMsg:FGCOLOR = 9
               SYSLOG.LogMsg:FONT = 4.
     ELSE DO:
        ASSIGN SYSLOG.LogMsg:FONT = (IF SYSLOG.AlertLevel < 90 THEN 8 ELSE 23).
        IF SYSLOG.CheckBy > 0 THEN
           ASSIGN SYSLOG.LogMsg:FGCOLOR = 3
                  SYSLOG.LogMsg:FONT    = (IF SYSLOG.AlertLevel < 90 THEN 4 ELSE 23).
        ELSE
           ASSIGN SYSLOG.LogMsg:FGCOLOR = 12.
     END.
     DISPLAY SYSLOG.LogMsg
             SYSLOG.Reloaded WHEN GL_Develop
        WITH FRAME MAIN-FRAME.
  END.
  ELSE DO:
     ASSIGN B_Reports:SENSITIVE = no.
     HIDE SYSLOG.LogMsg LL_Viewed
       IN FRAME MAIN-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSLOG.Reloaded
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSLOG.Reloaded MAIN-FRAME
ON VALUE-CHANGED OF SYSLOG.Reloaded IN FRAME MAIN-FRAME /* Reloaded */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.
ON ENTRY OF Bn_Month, Bn_Today, CB_Users, LC_Subject, LD_FromDate, LD_ToDate, LI_Alert, LI_Station DO:
   CLOSE QUERY MAIN-BRW.
   ASSIGN B_View:SENSITIVE = yes.
END.
/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CanDoIt.p  ("EViewer", "View",  OUTPUT LL_View).
   IF NOT LL_View THEN DO:
      MESSAGE "Sorry, you're not Allowed to Run this Process!"
         VIEW-AS ALERT-BOX INFORMATION.
      LEAVE MAIN-BLOCK.
   END.
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN lib\CanDoIt.p  ("EViewer", "Audit", OUTPUT LL_Audit).
   RUN lib\CanDoIt.p  ("EViewer", "Print", OUTPUT LL_Print).
   RUN lib\CanDoIt.p  ("EViewer", "Clean", OUTPUT LL_Clean).
   ASSIGN LI_ShowAll = (IF GL_Develop THEN 0 ELSE 1)
          Bn_Load:SENSITIVE = GL_Develop
          Bn_Load:VISIBLE   = GL_Develop
          Bn_DeleteReloaded:SENSITIVE = GL_Develop
          Bn_DeleteReloaded:VISIBLE   = GL_Develop
          SYSLOG.Reloaded:SENSITIVE   = GL_Develop
          CB_Users:LIST-ITEMS = " All Users" +
                                (IF GL_Develop THEN ", System" ELSE "").
          
   FOR EACH USERS NO-LOCK:
       CB_Users:LIST-ITEMS = CB_Users:LIST-ITEMS + "," + USERS.User_ID.
   END.
   ASSIGN CB_Users    = " All Users"
          LD_FromDate = DATE(MONTH(TODAY),1,YEAR(TODAY))
          LD_ToDate   = TODAY
          LI_FStno    = 0
          LI_TStno    = 9999
          LI_FUser    = 1
          LI_TUser    = 9999999.
   RUN OpenQuery.

   RUN enable_UI.
   ASSIGN B_Reports:SENSITIVE = LL_Print
          Bn_Clean:SENSITIVE  = LL_Clean
          LL_Viewed:VISIBLE   = LL_Audit.
   APPLY "CHOOSE" TO B_View.
   WAIT-FOR "CHOOSE" OF Btn_OK.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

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
  DISPLAY LD_FromDate LD_ToDate LI_Station LI_Alert LC_Subject CB_Users 
          LL_Viewed 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE SYSLOG THEN 
    DISPLAY SYSLOG.LogMsg 
      WITH FRAME MAIN-FRAME.
  ENABLE RECT-1 MAIN-BRW LD_FromDate LD_ToDate LI_Station LI_Alert LC_Subject 
         CB_Users Bn_Today B_Reports Btn_OK Bn_Month LL_Viewed SYSLOG.LogMsg 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LI_Station = 0 AND
      LC_User    = " All Users" AND
      LC_Subject = "" AND
      LI_Alert   = 0 THEN DO:
      ASSIGN Bn_Clean:SENSITIVE = LL_Clean.
      OPEN QUERY MAIN-BRW
             FOR EACH SYSLOG WHERE SYSLOG.LogDate >= LD_FromDate
                               AND SYSLOG.LogDate <= LD_ToDate 
                               AND SYSLOG.User_No >= 1 NO-LOCK.
   END.
   ELSE DO:
      ASSIGN Bn_Clean:SENSITIVE = GL_Develop.
      IF LC_User = " System" THEN DO:
         OPEN QUERY MAIN-BRW
                FOR EACH SYSLOG WHERE SYSLOG.LogDate >= LD_FromDate
                                  AND SYSLOG.LogDate <= LD_ToDate 
                                  AND SYSLOG.Module BEGINS LC_Subject
                                  AND SYSLOG.SubSystem = "System" NO-LOCK.
      END.
      ELSE DO:
         OPEN QUERY MAIN-BRW
                FOR EACH SYSLOG WHERE SYSLOG.LogDate >= LD_FromDate
                                  AND SYSLOG.LogDate <= LD_ToDate 
                                  AND SYSLOG.Stno    >= STRING(LI_FStno,"99")
                                  AND SYSLOG.Stno    <= STRING(LI_TStno,"99")
                                  AND SYSLOG.User_No >= LI_FUser
                                  AND SYSLOG.User_No <= LI_TUser
                                  AND SYSLOG.Module BEGINS LC_Subject
                                  AND SYSLOG.AlertLevel >= LI_Alert NO-LOCK.
      END.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetUserID MAIN-FRAME 
FUNCTION GetUserID RETURNS CHARACTER
  ( PI_UserNo AS INT ) :
  DEF VAR LC_UserID AS CHAR NO-UNDO.
  IF PI_UserNo = 0 THEN
     LC_UserID =  "System".
  ELSE DO:
     FIND USERS WHERE USERS.User_No = PI_UserNo NO-LOCK NO-ERROR.
     IF AVAILABLE USERS THEN LC_UserID = USERS.User_Id.
     ELSE LC_UserID = "NotFound".
  END.
RETURN LC_UserID.
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


