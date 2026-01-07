&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\tools\CompDir.w
  Description: Compare Directories
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}
{winapi\file-api.i}
{winapi\windows.i}
&SCOPED-DEFINE MODULE-NAME      "CompDir"

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF


 /* File-Api.i Variables */
DEF VAR lpFindData AS MEMPTR NO-UNDO.
DEF VAR longname AS CHAR  NO-UNDO.
DEF VAR shortname AS CHAR  NO-UNDO.
DEF VAR iFileSize AS INTEGER  NO-UNDO.
DEF VAR chDate AS DATE  NO-UNDO.
DEF VAR chTime AS INTEGER  NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.
DEF VAR cVStatus    AS CHAR NO-UNDO.
DEF VAR cView       AS CHAR NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM I-STREAM.

DEF NEW SHARED VAR cIncludeExt AS CHAR NO-UNDO.
/* DEFINE TEMP-TABLES */
DEF NEW SHARED TEMP-TABLE T-DIR NO-UNDO
    FIELD Dir  AS CHAR LABEL "R" FORMAT "X(1)"
    FIELD DirName AS CHAR LABEL " Parent" FORMAT "X(35)"
    FIELD File AS CHAR LABEL " FileName" FORMAT "X(50)"
    FIELD Type AS CHAR LABEL " Type" FORMAT "X(1)"
    FIELD AbsName AS CHAR LABEL " Absolute Name" FORMAT "X(35)"
    FIELD Size AS INT LABEL " Size/Bytes" FORMAT ">>>,>>>,>>9"
    FIELD LUpdate AS CHAR LABEL " Last Update" FORMAT "X(20)"
    FIELD O-Size AS INT LABEL " Size/Bytes" FORMAT ">>>,>>>,>>9"
    FIELD O-LUpdate AS CHAR LABEL " Last Update" FORMAT "X(20)"
    FIELD CStatus AS CHAR LABEL " Status" FORMAT "X(3)"
    INDEX T-DIR Dir DirName Type File.

DEF BUFFER B-DIR FOR T-DIR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-DIR

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-DIR.DirName T-DIR.File T-DIR.Size T-DIR.O-Size T-DIR.LUpdate T-DIR.O-LUpdate T-DIR.CStatus   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-DIR.File   
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}File ~{&FP2}File ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-DIR
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-DIR
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-DIR NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-DIR
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-DIR


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_Done cSource BSFolder cDest ~
BSFolder-2 B_Load CB_View CB_Status MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS cSource cDest CB_View CB_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 cMsg1 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON BSFolder 
     IMAGE-UP FILE "icons\openfolder":U
     LABEL "Source Folder" 
     SIZE 4.2 BY 1 TOOLTIP "Source Folder"
     BGCOLOR 8 .

DEFINE BUTTON BSFolder-2 
     IMAGE-UP FILE "icons\openfolder":U
     LABEL "Source Folder" 
     SIZE 4.2 BY 1 TOOLTIP "Source Folder"
     BGCOLOR 8 .

DEFINE BUTTON B_Compare 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Compare" 
     SIZE 5.6 BY 1.24 TOOLTIP "Compare"
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Load 
     LABEL "Load Structures..." 
     SIZE 24.8 BY 1.14.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE CB_Status AS CHARACTER FORMAT "X(256)":U INITIAL "All" 
     LABEL "Status" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "All","Absent","=S New","=S Old","New-V","Old-V" 
     SIZE 18.4 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_View AS CHARACTER FORMAT "X(256)":U INITIAL "Source" 
     LABEL "View" 
     VIEW-AS COMBO-BOX INNER-LINES 2
     LIST-ITEMS "Source","Destination" 
     SIZE 18.4 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cDest AS CHARACTER FORMAT "X(256)":U INITIAL "d:~\ims3" 
     LABEL "Destination" 
     VIEW-AS FILL-IN 
     SIZE 45 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 54.6 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cSource AS CHARACTER FORMAT "X(256)":U INITIAL "d:~\bas2" 
     LABEL "Source" 
     VIEW-AS FILL-IN 
     SIZE 45 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 93.2 BY 1.71.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.2 BY 3.05.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-DIR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-DIR.DirName COLUMN-LABEL " Source Directory" FORMAT "X(28)"
      T-DIR.File
      T-DIR.Size    FORMAT ">,>>>,>>9"
      T-DIR.O-Size  COLUMN-LABEL " Dest Size" FORMAT ">,>>>,>>>"
      T-DIR.LUpdate FORMAT "X(20)"
      T-DIR.O-LUpdate COLUMN-LABEL " Dest Last Update" FORMAT "X(20)"
      T-DIR.CStatus FORMAT "X(8)"
  ENABLE
      T-DIR.File
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 157 BY 17.19
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Compare AT ROW 1.62 COL 66.6
     B_Print AT ROW 1.62 COL 140.8
     B_Help AT ROW 1.62 COL 146.8
     B_Done AT ROW 1.62 COL 152.4
     cSource AT ROW 1.86 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     BSFolder AT ROW 1.86 COL 60.8
     cDest AT ROW 3 COL 13.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     BSFolder-2 AT ROW 3 COL 60.8
     B_Load AT ROW 3.14 COL 66.6
     CB_View AT ROW 4.57 COL 13.2 COLON-ALIGNED
     CB_Status AT ROW 4.57 COL 39.8 COLON-ALIGNED
     MAIN-BRW AT ROW 5.81 COL 2
     cMsg1 AT ROW 23.1 COL 11.2 COLON-ALIGNED
     RECT-145 AT ROW 1.38 COL 65.8
     RECT-146 AT ROW 1.38 COL 2
     " Compare" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 1.14 COL 3.2
     SPACE(147.19) SKIP(22.14)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "DQ Compare Directories Utility".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW CB_Status MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Compare IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-DIR NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* DQ Compare Directories Utility */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BSFolder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BSFolder MAIN-FRAME
ON CHOOSE OF BSFolder IN FRAME MAIN-FRAME /* Source Folder */
DO:
   ASSIGN LC_Work= cSource
          LL_Work = yes.
   RUN winapi\BrFolder.p ("Select Source Folder...", 
                         OUTPUT LC_Work,
                         OUTPUT LL_Work).
   IF NOT LL_Work AND (LC_Work <> "") THEN DO:
      cSource:SCREEN-VALUE = LC_Work.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BSFolder-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BSFolder-2 MAIN-FRAME
ON CHOOSE OF BSFolder-2 IN FRAME MAIN-FRAME /* Source Folder */
DO:
   ASSIGN LC_Work= cDest
          LL_Work = yes.
   RUN winapi\BrFolder.p ("Select Destination Folder...", 
                         OUTPUT LC_Work,
                         OUTPUT LL_Work).
   IF NOT LL_Work AND (LC_Work <> "") THEN DO:
      cDest:SCREEN-VALUE = LC_Work.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Compare
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Compare MAIN-FRAME
ON CHOOSE OF B_Compare IN FRAME MAIN-FRAME /* Compare */
DO:
   RUN WinCompare.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Load MAIN-FRAME
ON CHOOSE OF B_Load IN FRAME MAIN-FRAME /* Load Structures... */
DO:
   IF CAN-FIND (FIRST T-DIR NO-LOCK) THEN DO:
      LL_Work = no.
      MESSAGE "Sure you want to Reload Structures?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Reload Structures?"
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN "ERROR".
      CLOSE QUERY MAIN-BRW.
      SESSION:SET-WAIT-STATE("GENERAL").
      DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
      ASSIGN cMsg1:SCREEN-VALUE = " Deleting Structure, Please wait...".
      FOR EACH T-DIR:
          DELETE T-DIR.
      END.
      SESSION:SET-WAIT-STATE("").
   END.
   SESSION:SET-WAIT-STATE("GENERAL").
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   ASSIGN cMsg1:SCREEN-VALUE = " Loading Source Directory Structure..."
          cSource
          cDest.
   RUN util\LoadDir.p (cSource, "S").
   LC_Work = cSource + "\".
   FOR EACH T-DIR WHERE T-DIR.Dir = "S":
       RUN FileFind IN hpFileApi (T-DIR.AbsName, OUTPUT lpFindData).
       RUN FileInfo_Size IN hpFileApi(lpFindData, OUTPUT iFileSize).
       RUN FileInfo_LastWrite IN hpFileApi(lpFindData, OUTPUT chDate, OUTPUT chTime).
       ASSIGN T-DIR.DirName = REPLACE(T-DIR.DirName, LC_Work, "")
              T-DIR.DirName = (IF T-DIR.DirName = cSource THEN "" ELSE T-DIR.DirName)
              T-DIR.Size    = iFileSize
              T-DIR.LUpdate = STRING(YEAR(chDate),"9999") + "/" +
                              STRING(MONTH(chDate),"99") + "/" +
                              STRING(DAY(chDate),"99") + "-" 
                              + TRIM(STRING(chTime,"999999")).
   END.
   ASSIGN cMsg1:SCREEN-VALUE = " Loading Destination Directory Structure...".
   RUN util\LoadDir.p (cDest, "D").
   LC_Work = cDest + "\".
   FOR EACH T-DIR WHERE T-DIR.Dir = "D":
       RUN FileFind IN hpFileApi (T-DIR.AbsName, OUTPUT lpFindData).
       RUN FileInfo_Size IN hpFileApi(lpFindData, OUTPUT iFileSize).
       RUN FileInfo_LastWrite IN hpFileApi(lpFindData, OUTPUT chDate, OUTPUT chTime).
       ASSIGN T-DIR.DirName = REPLACE(T-DIR.DirName, LC_Work, "")
              T-DIR.DirName = (IF T-DIR.DirName = cDest THEN "" ELSE T-DIR.DirName)
              T-DIR.Size    = iFileSize
              T-DIR.LUpdate = STRING(YEAR(chDate),"9999") + "/" +
                              STRING(MONTH(chDate),"99") + "/" +
                              STRING(DAY(chDate),"99") + "-" 
                              + TRIM(STRING(chTime,"999999")).
   END.
   SESSION:SET-WAIT-STATE("").
   RUN CheckStructures.
   RUN OpenQuery.
   HIDE cMsg1 IN FRAME MAIN-FRAME.
   ASSIGN B_Load:LABEL = "Re-Load Structures...".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Status MAIN-FRAME
ON VALUE-CHANGED OF CB_Status IN FRAME MAIN-FRAME /* Status */
DO:
   ASSIGN CB_Status
          cVStatus = CB_Status:SCREEN-VALUE. 
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_View MAIN-FRAME
ON VALUE-CHANGED OF CB_View IN FRAME MAIN-FRAME /* View */
DO:
   ASSIGN CB_View
          cView = SUBSTR(CB_View:SCREEN-VALUE,1,1)
          LC_Work = (IF cView = "S" THEN " Dest" ELSE " Src")
          T-DIR.DirName:LABEL IN BROWSE MAIN-BRW = " " + CB_View:SCREEN-VALUE + " Directory"
          T-DIR.O-Size:LABEL IN BROWSE MAIN-BRW = " " + LC_Work + " Size"
          T-DIR.O-LUpdate:LABEL IN BROWSE MAIN-BRW = " " + LC_Work + " Last Update".
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-DIR THEN DO:
      ENABLE B_Print WITH FRAME MAIN-FRAME.
      B_Compare:SENSITIVE = (T-DIR.CStatus <> "Absent").
   END.
   ELSE DO:
      DISABLE B_Print B_Compare WITH FRAME MAIN-FRAME.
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   WAIT-FOR CHOOSE OF B_Done.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
DO WITH FRAME MAIN-FRAME:
   IF SELF:PRIVATE-DATA = "NYD" THEN DO:
      MESSAGE "HELP IS NOT YET DEFINED!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "".
   END.
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckStructures MAIN-FRAME 
PROCEDURE CheckStructures :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1:SCREEN-VALUE = "Comparing Files, Please be Patient...".
   FOR EACH T-DIR WHERE T-DIR.Dir = "S":
       FIND B-DIR WHERE B-DIR.Dir = "D"
                    AND B-DIR.DirName = T-DIR.DirName
                    AND B-DIR.Type = T-DIR.Type
                    AND B-DIR.File = T-DIR.File NO-ERROR.
       IF NOT AVAILABLE B-DIR THEN DO:
          ASSIGN T-DIR.CStatus = "Absent".
       END.
       ELSE DO:
          ASSIGN B-DIR.O-Size = T-DIR.Size
                 B-DIR.O-LUpdate = T-DIR.LUpdate
                 T-DIR.O-Size = B-DIR.Size
                 T-DIR.O-LUpdate = B-DIR.LUpdate.
          IF B-DIR.Size = T-DIR.Size AND
             B-DIR.LUpdate = T-DIR.LUpdate THEN NEXT.
          IF B-DIR.Size = T-DIR.Size THEN DO:
             IF B-DIR.LUpdate > T-DIR.LUpdate THEN DO:
                ASSIGN B-DIR.CStatus = "=S New"
                       T-DIR.CStatus = "=S Old".
             END.
             ELSE DO:
                ASSIGN B-DIR.CStatus = "=S Old"
                       T-DIR.CStatus = "=S New".
             END.
          END.
          ELSE DO:
             IF B-DIR.LUpdate > T-DIR.LUpdate THEN DO:
                ASSIGN B-DIR.CStatus = "New-V"
                       T-DIR.CStatus = "Old-V".
             END.
             ELSE DO:
                ASSIGN B-DIR.CStatus = "Old-V"
                       T-DIR.CStatus = "New-V".
             END.
          END.
       END.
   END.

   FOR EACH T-DIR WHERE T-DIR.Dir = "D"
                    AND T-DIR.CStatus = "":
       FIND B-DIR WHERE B-DIR.Dir = "S"
                    AND B-DIR.DirName = T-DIR.DirName
                    AND B-DIR.Type = T-DIR.Type
                    AND B-DIR.File = T-DIR.File NO-ERROR.
       IF NOT AVAILABLE B-DIR THEN DO:
          ASSIGN T-DIR.CStatus = "Absent".
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY cSource cDest CB_View CB_Status 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Help B_Done cSource BSFolder cDest BSFolder-2 B_Load CB_View 
         CB_Status MAIN-BRW 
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
   IF cVStatus = "All" THEN DO:
      OPEN QUERY MAIN-BRW FOR EACH T-DIR WHERE T-DIR.Dir = cView NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW FOR EACH T-DIR WHERE T-DIR.Dir = cView 
                                           AND T-DIR.CStatus = cVStatus NO-LOCK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintList MAIN-FRAME 
PROCEDURE PrintList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   
IF CB_Status:SCREEN-VALUE = "All" THEN DO:
      RETURN "".
   END.
   ASSIGN MAIN-BRW:PRIVATE-DATA = "HTML-AUTORUN" + "Directory Compare of:" + chr(10) +
                                  "Source Directory: " + cSource + " with Destination Directory: " + cDest + chr(10) +
                                  "Listing: " + CB_View:SCREEN-VALUE + " Directory" + chr(10) +
                                  "Status: " + CB_Status:SCREEN-VALUE + 
                                  (IF CB_Status:SCREEN-VALUE = "Absent"
                                      THEN (IF CB_View:SCREEN-VALUE = "Source"
                                               THEN " in Destination"
                                               ELSE " in Source")
                                      ELSE "ersion") +
                                  chr(10).
   RUN util\BrwSend.w (MAIN-BRW:Handle).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFolder MAIN-FRAME 
PROCEDURE SetFolder :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:

   ASSIGN LC_Work= "d:\bas2"
          LL_Work = yes.
   RUN winapi\BrFolder.p ("Select Folder...", 
                         OUTPUT LC_Work,
                         OUTPUT LL_Work).
   IF NOT LL_Work AND (LC_Work <> "") THEN DO:
      cSource:SCREEN-VALUE = LC_Work.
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
   /*
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   */
   ASSIGN T-DIR.File:READ-ONLY IN BROWSE MAIN-BRW = yes
          cIncludeExt = "w,p,i,msc.csc,vld,oqr,prl,xls,doc,hlp"
          cView = "S"
          cVStatus = "All".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE WinCompare MAIN-FRAME 
PROCEDURE WinCompare :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cSrcFile AS CHAR NO-UNDO.
DEF VAR cDstFile AS CHAR NO-UNDO.
DEF VAR cCmdLine AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_Work = R-INDEX(T-DIR.AbsName, ".")
          LC_Work = SUBSTR(T-DIR.AbsName, (LI_Work + 1)).
   IF LOOKUP(LC_Work, "w,p,i,msc,csc,vld,oqr,txt") = 0 THEN DO:
      MESSAGE "WinCompare Does Not Accept This Kind of Files!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN cSrcFile = T-DIR.AbsName
          cDstFile = REPLACE(cSrcFile, cSource, cDest)
          cCmdLine = "d:\utilities\Wincompare\Wincmp " + cSrcFile + " " + cDstFile.
   /* MESSAGE "Comparing:" cSrcFile "::" cDstFile SKIP(1)
           cCmdLine SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   */
   LI_Work = -1.
   RUN WinExec IN hpApi (cCmdLine, 64, OUTPUT LI_Work).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


