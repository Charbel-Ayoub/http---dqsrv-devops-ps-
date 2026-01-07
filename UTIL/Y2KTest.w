&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE Y2KTEST LIKE ims.GLDOCDET.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: util\Y2kTest.w
  Description: Testing Y2K ProgressCompatibility
       Author: Nabil Salloum
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

/* Local Variable Definitions ---                                       */
DEF VAR LD_Date         AS DATE  NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LR_Work         AS RECID NO-UNDO.
DEF VAR LC_Birth        AS CHAR  NO-UNDO.
DEF VAR LC_Notes        AS CHAR  NO-UNDO.
DEF VAR LC_Report       AS CHAR  NO-UNDO.
DEF VAR LD_SetDate      AS DATE  NO-UNDO.
DEF VAR LI_MaxRange     AS INT   NO-UNDO.

DEFINE STREAM I-STREAM.
DEFINE STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME Y2K-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES Y2KTEST

/* Definitions for BROWSE Y2K-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-Y2K-BRW Y2KTEST.Doc_Date Y2KTEST.GL_No ~
Y2KTEST.Doc_Libelle ~
IF (Y2KTEST.Third_Party = ?) THEN ("") ELSE (String(Y2KTEST.Third_Party,"Passed/Failed")) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Y2K-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-Y2K-BRW
&Scoped-define OPEN-QUERY-Y2K-BRW OPEN QUERY Y2K-BRW FOR EACH Y2KTEST NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Y2K-BRW Y2KTEST
&Scoped-define FIRST-TABLE-IN-QUERY-Y2K-BRW Y2KTEST


/* Definitions for DIALOG-BOX Dialog-Frame                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Option Btn_Start LD_FromDate LD_ToDate ~
Y2K-BRW Bn_Edit Btn_Done LL_Notes LC_Auditor 
&Scoped-Define DISPLAYED-OBJECTS LC_Option LD_FromDate LD_ToDate LL_Notes ~
LC_Auditor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_Option LD_FromDate LD_ToDate 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-Y2K-BRW 
       MENU-ITEM m_Passed       LABEL "Passed (Enter or Double-Click)"
       MENU-ITEM m_Failed       LABEL "Failed"        
       MENU-ITEM m_NA           LABEL "N/A"           
       RULE
       MENU-ITEM m_Delete       LABEL "Delete (Del)"  
       RULE
       MENU-ITEM m_DeleteAll    LABEL "Clean Dates"   
       RULE
       MENU-ITEM m_PrintReport  LABEL "Print Report"  .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Clean 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Delete Dates" 
     SIZE 5.6 BY 1.38 TOOLTIP "Clean Dates".

DEFINE BUTTON Bn_Del 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete Date" 
     SIZE 5.6 BY 1.38 TOOLTIP "Delete Selected Date".

DEFINE BUTTON Bn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit Report" 
     SIZE 5.6 BY 1.38 TOOLTIP "Enter Notes".

DEFINE BUTTON Bn_Failed 
     IMAGE-UP FILE "icons\cancl1_u":U
     IMAGE-DOWN FILE "icons\cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons\cancl1_h":U
     LABEL "Failed" 
     SIZE 5.6 BY 1.38 TOOLTIP "Failed".

DEFINE BUTTON Bn_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.38 TOOLTIP "Help".

DEFINE BUTTON Bn_Passed 
     IMAGE-UP FILE "icons\ok1_u":U
     IMAGE-DOWN FILE "icons\ok1_d":U
     IMAGE-INSENSITIVE FILE "icons\ok1_h":U
     LABEL "Passed" 
     SIZE 5.6 BY 1.38 TOOLTIP "Passed".

DEFINE BUTTON Bn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print Report" 
     SIZE 5.6 BY 1.38 TOOLTIP "Enter Auditor Name to Print Report".

DEFINE BUTTON Btn_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.38 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Start 
     IMAGE-UP FILE "icons\run":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Generate Dates" 
     SIZE 7.2 BY 1.62 TOOLTIP "Generate Dates"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Auditor AS CHARACTER FORMAT "X(256)":U 
     LABEL "Y2K Auditor" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 95.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DatesFile AS CHARACTER FORMAT "X(256)":U 
     LABEL "Filename" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 49.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Msg AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 59 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U INITIAL 12/29/99 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_GoTo AS DATE FORMAT "99/99/9999":U 
     LABEL "Go to Date" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U INITIAL 03/31/01 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "gui\dqlogo":U
     SIZE 21.8 BY 7.24 TOOLTIP "Tel: 01-335.435 / 01-329.140    email: dqteam@dq.com.lb".

DEFINE IMAGE IMAGE-2
     FILENAME "gui\imslogos":U
     SIZE 25.8 BY 6.95.

DEFINE VARIABLE LC_Option AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Dates Range", "1",
"Load Dates File", "2"
     SIZE 25.8 BY 2.29
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 61 BY 7.33.

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 109.2 BY 3.05.

DEFINE VARIABLE LL_Notes AS LOGICAL INITIAL no 
     LABEL "Auditor Notes" 
     VIEW-AS TOGGLE-BOX
     SIZE 17 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Y2K-BRW FOR 
      Y2KTEST SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Y2K-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Y2K-BRW Dialog-Frame _STRUCTURED
  QUERY Y2K-BRW DISPLAY
      Y2KTEST.Doc_Date COLUMN-LABEL " D    a    t    e" COLUMN-FGCOLOR 1
      Y2KTEST.GL_No COLUMN-LABEL "Day of Week" FORMAT "X(16)" COLUMN-FGCOLOR 1
      Y2KTEST.Doc_Libelle COLUMN-LABEL "Remarks" FORMAT "X(65)"
            COLUMN-FGCOLOR 4
      IF (Y2KTEST.Third_Party = ?) THEN ("") ELSE (String(Y2KTEST.Third_Party,"Passed/Failed")) COLUMN-LABEL " Result?" FORMAT "X(7)"
            COLUMN-FGCOLOR 12
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 108.8 BY 9.81
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     LC_Option AT ROW 2.57 COL 25 NO-LABEL
     Btn_Start AT ROW 3.14 COL 53.8
     LD_FromDate AT ROW 3.81 COL 67.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 5.05 COL 67.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_DatesFile AT ROW 5.05 COL 32.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_GoTo AT ROW 9.91 COL 13.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Y2K-BRW AT ROW 11.48 COL 2.2
     LC_Msg AT ROW 7.19 COL 23 COLON-ALIGNED NO-LABEL
     Bn_Edit AT ROW 9.71 COL 47.6
     Bn_Passed AT ROW 9.71 COL 71.4
     Bn_Failed AT ROW 9.71 COL 76.8
     Bn_Del AT ROW 9.71 COL 82.2
     Bn_Clean AT ROW 9.71 COL 87.6
     Bn_Print AT ROW 9.71 COL 93.2
     Bn_Help AT ROW 9.71 COL 99.2
     Btn_Done AT ROW 9.71 COL 105
     LL_Notes AT ROW 10 COL 54.2
     LC_Auditor AT ROW 8.48 COL 13.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     IMAGE-1 AT ROW 1.1 COL 1.8
     IMAGE-2 AT ROW 1.19 COL 85.4
     RECT-19 AT ROW 1.1 COL 24
     RECT-20 AT ROW 8.33 COL 2.2
     "Y2K Compatibility Test" VIEW-AS TEXT
          SIZE 31.8 BY .86 AT ROW 1.38 COL 39
          FGCOLOR 0 FONT 23
     "is Y2K Compatible" VIEW-AS TEXT
          SIZE 17.8 BY .62 AT ROW 6.71 COL 88.8
          FGCOLOR 0 
     SPACE(5.59) SKIP(14.18)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Year 2000 (Y2K) Progress Compatibility Test".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: Y2KTEST T "?" ? ims GLDOCDET
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
   Custom                                                               */
/* BROWSE-TAB Y2K-BRW LD_GoTo Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Clean IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Del IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Failed IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Help IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Help:PRIVATE-DATA IN FRAME Dialog-Frame     = 
                "Y2K-TEST".

/* SETTINGS FOR BUTTON Bn_Passed IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Print IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR IMAGE IMAGE-1 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR IMAGE IMAGE-2 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DatesFile IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_DatesFile:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Msg IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Msg:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR RADIO-SET LC_Option IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LD_GoTo IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_GoTo:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_ToDate IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Y2K-BRW:POPUP-MENU IN FRAME Dialog-Frame         = MENU POPUP-MENU-Y2K-BRW:HANDLE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Y2K-BRW
/* Query rebuild information for BROWSE Y2K-BRW
     _TblList          = "Temp-Tables.Y2KTEST"
     _FldNameList[1]   > Temp-Tables.Y2KTEST.Doc_Date
"Y2KTEST.Doc_Date" " D    a    t    e" ? "date" ? 1 ? ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.Y2KTEST.GL_No
"Y2KTEST.GL_No" "Day of Week" "X(16)" "character" ? 1 ? ? ? ? no ""
     _FldNameList[3]   > Temp-Tables.Y2KTEST.Doc_Libelle
"Y2KTEST.Doc_Libelle" "Remarks" "X(65)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"IF (Y2KTEST.Third_Party = ?) THEN ("""") ELSE (String(Y2KTEST.Third_Party,""Passed/Failed""))" " Result?" "X(7)" ? ? 12 ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE Y2K-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON HELP OF FRAME Dialog-Frame /* Year 2000 (Y2K) Progress Compatibility Test */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Year 2000 (Y2K) Progress Compatibility Test */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Clean
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Clean Dialog-Frame
ON CHOOSE OF Bn_Clean IN FRAME Dialog-Frame /* Delete Dates */
DO:
   LL_Work = ?.
   MESSAGE "Would you like to Delete Dates with NO-REMARKS ONLY?" SKIP(1)
           "     Note: a (NO) Answer will Delete ALL Dates." SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF LL_Work = ? THEN RETURN NO-APPLY.
   RUN CleanTable (LL_Work).
   RUN OpenQuery.
   APPLY "ENTRY" TO Y2K-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Del Dialog-Frame
ON CHOOSE OF Bn_Del IN FRAME Dialog-Frame /* Delete Date */
DO:
   ASSIGN LD_Date = Y2KTEST.Doc_Date
          LR_Work = ?.
   FIND FIRST Y2KTEST WHERE Y2KTEST.PIN = 0
                        AND Y2KTEST.PIN_SEQ = 0
                        AND Y2KTEST.DOC_Date > LD_Date NO-LOCK NO-ERROR.
   IF AVAILABLE Y2KTEST THEN DO:
      LR_Work = RECID(Y2KTEST).
   END.
   ELSE DO:
      FIND LAST Y2KTEST WHERE Y2KTEST.PIN = 0
                        AND Y2KTEST.PIN_SEQ = 0
                        AND Y2KTEST.DOC_Date < LD_Date NO-LOCK NO-ERROR.
      IF AVAILABLE Y2KTEST THEN LR_Work = RECID(Y2KTEST).
   END.
   FIND Y2KTEST WHERE Y2KTEST.PIN = 0
                  AND Y2KTEST.PIN_SEQ = 0
                  AND Y2KTEST.DOC_Date = LD_Date EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE Y2KTEST THEN DO:
      DELETE Y2KTEST.
      RUN OpenQuery.
      IF LR_Work <> ? THEN
         REPOSITION Y2K-BRW TO RECID LR_Work NO-ERROR.
   END.
   APPLY "ENTRY" TO Y2K-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit Dialog-Frame
ON CHOOSE OF Bn_Edit IN FRAME Dialog-Frame /* Edit Report */
DO:
   RUN util\InpEdit.w ("Y2K Auditor Notes...",
                       "Enter your Notes about the Y2K Compatibility Test." + CHR(13) + CHR(10) +
                       "These Notes will be Printed at the End of the Generated Report.",
                       INPUT-OUTPUT LC_Notes,
                       INPUT-OUTPUT LL_Work).
   LL_Notes = (LC_Notes <> "").
   DISPLAY LL_Notes WITH FRAME Dialog-Frame.
   APPLY "ENTRY" TO Y2K-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Failed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Failed Dialog-Frame
ON CHOOSE OF Bn_Failed IN FRAME Dialog-Frame /* Failed */
DO:
   FIND CURRENT Y2KTEST EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE Y2KTEST THEN DO:
      Y2KTEST.Third_Party = no.
      FIND CURRENT Y2KTEST NO-LOCK NO-ERROR.
      Y2K-BRW:REFRESH().
      APPLY "ENTRY" TO Y2K-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Help Dialog-Frame
ON CHOOSE OF Bn_Help IN FRAME Dialog-Frame /* Help */
DO:
   Run ShowHelp. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Passed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Passed Dialog-Frame
ON CHOOSE OF Bn_Passed IN FRAME Dialog-Frame /* Passed */
DO:
   FIND CURRENT Y2KTEST EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE Y2KTEST THEN DO:
      Y2KTEST.Third_Party = yes.
      FIND CURRENT Y2KTEST NO-LOCK NO-ERROR.
      Y2K-BRW:REFRESH().
      APPLY "ENTRY" TO Y2K-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print Dialog-Frame
ON CHOOSE OF Bn_Print IN FRAME Dialog-Frame /* Print Report */
DO:
   RUN PrintReport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Start
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Start Dialog-Frame
ON CHOOSE OF Btn_Start IN FRAME Dialog-Frame /* Generate Dates */
DO:
   ASSIGN {&LIST-2}.
   IF LC_Option = "1" THEN DO:
      IF LD_FromDate >= LD_ToDate THEN DO:
         MESSAGE "Invalid Dates Range!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LD_FromDate.
         RETURN.
      END.
      IF (LD_ToDate - LD_FromDate) > LI_MaxRange THEN DO:
         MESSAGE "Maximum Range is" LI_MaxRange "Days!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO LD_FromDate.
         RETURN.
      END.
      ASSIGN LC_Msg = "Computing Dates, Please Wait...".
      DISPLAY LC_Msg WITH FRAME Dialog-Frame.
      APPLY "ENTRY" TO Y2K-BRW.
      RUN ComputeDates.
   END.
   ELSE DO:
      IF SEARCH(LC_DatesFile) = ? THEN DO:
         MESSAGE "File:" LC_DatesFile "was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      APPLY "ENTRY" TO Y2K-BRW.
      RUN LoadFile.
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "File:" LC_DatesFile "Contains Error(s)!" SKIP(1)
                 "Operation is Aborted." SKIP(1) 
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
   END.
   HIDE LC_Msg IN FRAME Dialog-Frame.
   RUN OpenQuery.
   APPLY "ENTRY" TO Y2K-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Auditor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Auditor Dialog-Frame
ON LEAVE OF LC_Auditor IN FRAME Dialog-Frame /* Y2K Auditor */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} <> "" THEN DO:
      ASSIGN Bn_Print:TOOLTIP = "Print Report".
      ENABLE Bn_Print WHEN AVAILABLE Y2KTEST
             WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      ASSIGN  Bn_Print:TOOLTIP = "Enter Auditor Name to Print Report".
      DISABLE Bn_Print WITH FRAME Dialog-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DatesFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DatesFile Dialog-Frame
ON HELP OF LC_DatesFile IN FRAME Dialog-Frame /* Filename */
DO:
   MESSAGE "The file format is as following:" SKIP(1)
           '"29/12/1999-30/04/2000"' SKIP
           '"01/06/2000-30/04/2001"' SKIP
           "etc..." SKIP(1)
           "Notes: - above quotes must be included" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Y2K Dates File Format".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DatesFile Dialog-Frame
ON LEAVE OF LC_DatesFile IN FRAME Dialog-Frame /* Filename */
DO:
   ASSIGN LC_DatesFile.
   IF LC_DatesFile = "" THEN RETURN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Option Dialog-Frame
ON VALUE-CHANGED OF LC_Option IN FRAME Dialog-Frame
DO:
   ASSIGN LC_Option.
   IF LC_Option = "1" THEN DO:
      Btn_Start:TOOLTIP = "Generate Dates".
      HIDE LC_DatesFile IN FRAME Dialog-Frame.
      DISPLAY LD_FromDate LD_ToDate WITH FRAME Dialog-Frame.
      ENABLE  LD_FromDate LD_ToDate WITH FRAME Dialog-Frame.
      APPLY "ENTRY" TO LD_FromDate.
   END.
   ELSE DO:
      Btn_Start:TOOLTIP = "Load File and Generate Dates".
      HIDE LD_FromDate LD_ToDate IN FRAME Dialog-Frame.
      DISPLAY LC_DatesFile WITH FRAME Dialog-Frame.
      ENABLE  LC_DatesFile WITH FRAME Dialog-Frame.
      APPLY "ENTRY" TO LC_DatesFile.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate Dialog-Frame
ON LEAVE OF LD_FromDate IN FRAME Dialog-Frame /* From */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   {incl\DateErr.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_GoTo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_GoTo Dialog-Frame
ON HELP OF LD_GoTo IN FRAME Dialog-Frame /* Go to Date */
DO:
   /*
   ASSIGN FRAME Dialog-Frame:SENSITIVE = no.
   IF LD_GoTo = ? THEN LD_GoTo = TODAY.
   RUN util\Calendar.w(INPUT-OUTPUT LD_GoTo).
   ASSIGN FRAME Dialog-Frame:SENSITIVE = yes.
   DISPLAY LD_GoTo WITH FRAME Dialog-Frame.
   APPLY "ENTRY" TO SELF.
   */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_GoTo Dialog-Frame
ON LEAVE OF LD_GoTo IN FRAME Dialog-Frame /* Go to Date */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   {incl\DateErr.i}
   FIND Y2KTEST WHERE Y2KTEST.Fiscal_Year = STRING(YEAR(LD_GoTo),"9999")
                  AND Y2KTEST.Station_No  = MONTH(LD_GoTo)
                  AND Y2KTEST.Doc_No      = DAY(LD_GoTo)
                  AND Y2KTEST.Doc_Seq     = 0 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE Y2KTEST THEN DO:
      MESSAGE "Date:" STRING(LD_GoTo,"99/99/9999") "is NOT on File!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN.
   END.
   REPOSITION Y2K-BRW TO RECID RECID(Y2KTEST) NO-ERROR.
   APPLY "ENTRY" TO Y2K-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate Dialog-Frame
ON LEAVE OF LD_ToDate IN FRAME Dialog-Frame /* To */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   /* {incl\DateErr.i} */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Notes Dialog-Frame
ON VALUE-CHANGED OF LL_Notes IN FRAME Dialog-Frame /* Auditor Notes */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Delete Dialog-Frame
ON CHOOSE OF MENU-ITEM m_Delete /* Delete (Del) */
DO:
   DO WITH FRAME Dialog-Frame:
      IF Bn_Del:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Del.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_DeleteAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_DeleteAll Dialog-Frame
ON CHOOSE OF MENU-ITEM m_DeleteAll /* Clean Dates */
DO:
  DO WITH FRAME Dialog-Frame:
     IF Bn_Clean:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Clean.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Failed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Failed Dialog-Frame
ON CHOOSE OF MENU-ITEM m_Failed /* Failed */
DO:
  DO WITH FRAME Dialog-Frame:
     IF Bn_Failed:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Failed.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_NA
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_NA Dialog-Frame
ON CHOOSE OF MENU-ITEM m_NA /* N/A */
DO:
   FIND CURRENT Y2KTEST EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE Y2KTEST THEN DO WITH FRAME Dialog-Frame:
      Y2KTEST.Third_Party = ?.
      FIND CURRENT Y2KTEST NO-LOCK NO-ERROR.
      Y2K-BRW:REFRESH().
      APPLY "ENTRY" TO Y2K-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Passed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Passed Dialog-Frame
ON CHOOSE OF MENU-ITEM m_Passed /* Passed (Enter or Double-Click) */
DO:
  DO WITH FRAME Dialog-Frame:
     IF Bn_Passed:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Passed.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_PrintReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_PrintReport Dialog-Frame
ON CHOOSE OF MENU-ITEM m_PrintReport /* Print Report */
DO:
  DO WITH FRAME Dialog-Frame:
     IF Bn_Print:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Print.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Y2K-BRW
&Scoped-define SELF-NAME Y2K-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Y2K-BRW Dialog-Frame
ON DELETE-CHARACTER OF Y2K-BRW IN FRAME Dialog-Frame
DO:
   IF Bn_Del:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Del.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Y2K-BRW Dialog-Frame
ON LEFT-MOUSE-DBLCLICK OF Y2K-BRW IN FRAME Dialog-Frame
DO:
   IF Bn_Passed:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Passed.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Y2K-BRW Dialog-Frame
ON RETURN OF Y2K-BRW IN FRAME Dialog-Frame
DO:
  IF Bn_Passed:SENSITIVE THEN APPLY "CHOOSE" TO Bn_Passed.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Y2K-BRW Dialog-Frame
ON VALUE-CHANGED OF Y2K-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE Y2KTEST THEN DO:
      LD_SetDate = Y2KTEST.Doc_Date.
   END.
   ELSE DO:
      LD_SetDate = TODAY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

FIND PERSONS WHERE PERSONS.PIN = GI_CoPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LC_Birth    = ""
       LC_Report   = GC_Dir + "Y2KRep.Prn"
       LD_SetDate  = TODAY
       LI_MaxRange = 5 * 365.
IF PERSONS.DOB_Day <> 0 AND 
   PERSONS.DOB_Month <> 0 THEN
   ASSIGN LC_Birth = STRING(PERSONS.DOB_Day,"99") + "/" + 
                     STRING(PERSONS.DOB_Month,"99").
/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   IMAGE-2:TOOLTIP = "Insurance Management System " + chr(169) + " 1997, Data Quest sal. All rights reserved.".
   WAIT-FOR CHOOSE OF Btn_Done. 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckDate Dialog-Frame 
PROCEDURE CheckDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PD_Date    AS DATE NO-UNDO.
DEF OUTPUT PARAMETER PL_OK      AS LOG  NO-UNDO.
DEF VAR    LC_Date              AS CHAR NO-UNDO.
DEF VAR    LC_DD                AS CHAR NO-UNDO.
DEF VAR    LC_MM                AS CHAR NO-UNDO.
DEF VAR    LC_DDMM              AS CHAR NO-UNDO.
DEF VAR    LC_Year              AS CHAR NO-UNDO.
DEF VAR    LD_WDate             AS DATE NO-UNDO.
DEF VAR    LC_Month             AS CHAR NO-UNDO.

ASSIGN PL_OK = yes
       LC_Date = STRING(PD_Date,"99/99/9999")
       LC_DD   = SUBSTRING(LC_Date,1,2)
       LC_MM   = SUBSTRING(LC_Date,4,2)
       LC_DDMM = SUBSTRING(LC_Date,1,5)
       LC_Year = SUBSTRING(LC_Date,7).
CASE LC_DDMM:
     WHEN "01/01" THEN ASSIGN Y2KTEST.Doc_Libelle = "First day of Year " + LC_Year.
     WHEN "28/02" THEN DO:
          ASSIGN LD_WDate = PD_Date + 1.
          IF MONTH(LD_WDate) = 2 THEN
             ASSIGN Y2KTEST.Doc_Libelle = "Year " + LC_Year + " is a Leap Year.".
          ELSE
             ASSIGN Y2KTEST.Doc_Libelle = "Year " + LC_Year + " is NOT a Leap Year.".
      END.
     WHEN "29/02" THEN ASSIGN Y2KTEST.Doc_Libelle = "Year " + LC_Year + " is a Leap Year.".
     WHEN "31/12" THEN ASSIGN Y2KTEST.Doc_Libelle = "Last day of Year " + LC_Year.
     OTHERWISE DO:
          LC_Month = ENTRY(INTEGER(LC_MM),"January,February,March,April,May,June,July,August,September,October,November,December").
          CASE LC_DD:
               WHEN "01" THEN DO:
                    ASSIGN Y2KTEST.Doc_Libelle = "First day of " + LC_Month + ", " + LC_Year.
                END.
               WHEN "30" THEN DO:
                    IF LOOKUP(LC_MM, "04,06,09,11") > 0 THEN
                       ASSIGN Y2KTEST.Doc_Libelle = "Last day of " + LC_Month + ", " + LC_Year.
                END.
               WHEN "31" THEN DO:
                    IF LOOKUP(LC_MM, "01,03,05,07,08,10,12") > 0 THEN
                       ASSIGN Y2KTEST.Doc_Libelle = "Last day of " + LC_Month + ", " + LC_Year.
                END.
          END CASE.
      END.
END CASE.
IF LC_DDMM = LC_Birth THEN 
   ASSIGN Y2KTEST.Doc_Libelle = (IF Y2KTEST.Doc_Libelle <> "" 
                                    THEN " - " ELSE "") + "Happy Birthday " + GC_CoDir.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTable Dialog-Frame 
PROCEDURE CleanTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PL_EmptyOnly AS LOG NO-UNDO.
DO WITH FRAME Dialog-Frame:
   IF PL_EmptyOnly THEN DO:
      FOR EACH Y2KTEST WHERE Y2KTEST.Doc_Libelle = "":
          DELETE Y2KTEST.
      END.
   END.
   ELSE DO:
      FOR EACH Y2KTEST:
          DELETE Y2KTEST.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeDates Dialog-Frame 
PROCEDURE ComputeDates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LD_Date = LD_FromDate
          LI_Work = 0.
   REPEAT WHILE LD_Date <= LD_ToDate:
      FIND Y2KTEST WHERE Y2KTEST.Fiscal_Year = STRING(YEAR(LD_Date),"9999")
                     AND Y2KTEST.Station_No  = MONTH(LD_Date)
                     AND Y2KTEST.Doc_No      = DAY(LD_Date)
                     AND Y2KTEST.Doc_Seq     = 0 NO-LOCK NO-ERROR.
      IF NOT AVAILABLE Y2KTEST THEN DO:
         CREATE Y2KTEST.
         ASSIGN Y2KTEST.Fiscal_Year = STRING(YEAR(LD_Date),"9999")
                Y2KTEST.Station_No  = MONTH(LD_Date)
                Y2KTEST.Doc_No      = DAY(LD_Date)
                Y2KTEST.Doc_Date    = LD_Date
                Y2KTEST.GL_No       = STRING(WeekDay(LD_Date), "9") + "-" + ENTRY(WeekDay(LD_Date),"Sunday,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday")
                Y2KTEST.Doc_Libelle = ""
                Y2KTEST.Third_Party = ?.
      END.
      RUN CheckDate(LD_Date, OUTPUT LL_Work).
      ASSIGN LD_Date = LD_Date + 1.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY LC_Option LD_FromDate LD_ToDate LL_Notes LC_Auditor 
      WITH FRAME Dialog-Frame.
  ENABLE LC_Option Btn_Start LD_FromDate LD_ToDate Y2K-BRW Bn_Edit Btn_Done 
         LL_Notes LC_Auditor 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile Dialog-Frame 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Error   AS CHAR NO-UNDO.
DEF VAR LC_Line    AS CHAR NO-UNDO.
DEF VAR LI_Line    AS INT  NO-UNDO.
DEF VAR CRLF       AS CHAR NO-UNDO.

DO WITH FRAME Dialog-Frame:
   RUN CleanTable(no).
   ASSIGN LC_Msg = "Loading Dates File, Please Wait..."
          CRLF   = CHR(13) + CHR(10).
   DISPLAY LC_Msg WITH FRAME Dialog-Frame.
   INPUT STREAM I-STREAM FROM VALUE(LC_DatesFile) NO-ECHO.
   REPEAT:
      LI_Line = LI_Line + 1.
      IMPORT STREAM I-STREAM LC_Line.
      /* MESSAGE LC_Line NUM-ENTRIES(LC_Line, "-"). */
      IF NUM-ENTRIES(LC_Line, "-") <> 2 THEN DO:
         LC_Error = LC_Error + CRLF + STRING(LI_Line,">>>9") + " " + LC_Line +
                               " *** Syntax Error ***".
         NEXT.
      END.
      ASSIGN LD_FromDate = DATE(ENTRY(1, LC_Line, "-"))
             LD_ToDate   = DATE(ENTRY(2, LC_Line, "-")) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         LC_Error = LC_Error + CRLF + STRING(LI_Line,">>>9") + " " + LC_Line +
                                      " *** Wrong Dates ***".
         NEXT.
      END.
      IF LD_FromDate > LD_ToDate THEN DO:
         LC_Error = LC_Error + CRLF + STRING(LI_Line,">>>9") + " " + LC_Line +
                                      " *** Date 1 > Date 2 ***".
         NEXT.
      END.
      IF (LD_ToDate - LD_FromDate) > LI_MaxRange THEN DO:
         LC_Error = LC_Error + CRLF + STRING(LI_Line,">>>9") + " " + LC_Line +
                    "has a Range > " + TRIM(STRING(LI_MaxRange,">>>>9")) + " Days and was Ignored!".
         NEXT.
      END.
      RUN ComputeDates.
   END.
   INPUT STREAM I-STREAM CLOSE.
   IF LC_Error <> "" THEN DO:
      MESSAGE "The following Errors were in File:" LC_DatesFile SKIP(1)
              LC_Error
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Dialog-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   OPEN QUERY Y2K-BRW 
        FOR EACH Y2KTEST NO-LOCK.
   DISPLAY Y2K-BRW LD_GoTo WITH FRAME Dialog-Frame.
   ENABLE LD_GoTo Bn_Clean WITH FRAME Dialog-Frame.
   IF AVAILABLE Y2KTEST THEN DO:
      ENABLE LD_GoTo Bn_Clean Bn_Del Bn_Failed Bn_Passed 
             Bn_Print WHEN LC_Auditor <> ""
        WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      DISABLE LD_GoTo Bn_Clean Bn_Del Bn_Failed Bn_Passed Bn_Print WITH FRAME Dialog-Frame.
      HIDE LD_GoTo IN FRAME Dialog-Frame.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport Dialog-Frame 
PROCEDURE PrintReport :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/* OUTPUT STREAM R-STREAM TO VALUE(LC_Report) PAGED PAGE-SIZE 80. */
DO WITH FRAME Dialog-Frame:
   MESSAGE "Not Yet Implemented!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.
/* OUTPUT STREAM R-STREAM CLOSE. */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowHelp Dialog-Frame 
PROCEDURE ShowHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


