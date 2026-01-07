&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE Q-TABLES NO-UNDO LIKE TABLES
       FIELD NbrFields  AS INT FORMAT ">>9"
       FIELD FieldsSent AS INT FORMAT ">>>,>>>,>>9"
       FIELD RecordsSent AS INT FORMAT ">>>,>>9"
       FIELD MainTable  AS LOG FORMAT "yes/no"
       FIELD MaxRows    AS INT FORMAT ">>>,>>9"
       FIELD TableFields AS CHAR FORMAT "X(2000)"
       FIELD FieldsPos  AS CHAR FORMAT "X(400)"
       FIELD FieldsUsed AS CHAR FORMAT "X(400)".
DEFINE NEW SHARED TEMP-TABLE T-CODES LIKE CODES
       FIELD User_ID AS CHAR FORMAT "X(12)"
       FIELD User_No AS INT FORMAT ">>>>>9"
       FIELD UserName AS CHAR FORMAT "X(50)"
       FIELD Profiles AS CHAR FORMAT "X(100)"
       FIELD AgencyNo AS INT FORMAT "999"
       FIELD AgencyName AS CHAR FORMAT "X(60)"
       FIELD OutletNo  AS INT FORMAT "999"
       FIELD OutletName AS CHAR FORMAT "X(60)"
       FIELD Stno AS CHAR FORMAT "X(8)"
       FIELD QueryExt AS CHAR FORMAT "X(8)"
       FIELD NbrQueries AS INT FORMAT ">9"
       FIELD QueryLines AS CHAR FORMAT "X(10000)"
       FIELD QueryErrors AS CHAR FORMAT "X(300)"
       FIELD QueryResults AS CHAR FORMAT "X(5000)"
       FIELD QueryWarnings AS CHAR FORMAT "X(300)"
       FIELD QueryPrograms AS CHAR FORMAT "X(300)"
       FIELD QueryIDs AS CHAR FORMAT "X(100)"
       FIELD QueryParams AS CHAR FORMAT "X(500)"
       FIELD QueryTables AS CHAR FORMAT "X(1000)"
       FIELD QueryExcludeFields AS CHAR FORMAT "X(1000)"
       FIELD ResultsFile AS CHAR FORMAT "X(100)".
DEFINE NEW SHARED TEMP-TABLE T-TABLES NO-UNDO LIKE TABLES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\RemoteQuery.w
  Description: Remote Query 
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}
{winapi\file-api.i}

&SCOPED-DEFINE MODULE-NAME      "RemoteQuery"
&SCOPED-DEFINE SAVE-QUERY       "c:\IMS\SavedQueries.txt"
&SCOPED-DEFINE XML-CHRTBL       "util\XML-Char.txt"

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
DEF VAR LC_Program  AS CHAR NO-UNDO.
DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.
DEF VAR LL_CanStop  AS LOG  NO-UNDO.
DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.
DEF VAR LL_Exit     AS LOG  NO-UNDO.
DEF VAR LL_Working  AS LOG  NO-UNDO.
DEF VAR cWork      AS CHAR NO-UNDO.
DEF VAR cSource AS CHAR NO-UNDO.
DEF VAR cRequest AS CHAR NO-UNDO.
DEF VAR cDataString AS CHAR NO-UNDO.
DEF VAR cFieldsList AS CHAR NO-UNDO.

DEF VAR cResultsFile AS CHAR NO-UNDO.
DEF VAR LL_IsRunning AS LOG NO-UNDO.
DEF VAR LL_Editing AS LOG NO-UNDO.
DEF VAR dStarted AS DATE NO-UNDO.
DEF VAR iStarted AS INT NO-UNDO.
DEF VAR dToday AS DATE NO-UNDO.
DEF VAR iTime AS INT NO-UNDO.
DEF VAR LR_RecID AS RECID NO-UNDO.
DEF VAR LL_Saved AS LOG NO-UNDO.
DEF VAR cAgencyNo  AS CHAR NO-UNDO.
DEF VAR iAgencyNo  AS INT  NO-UNDO.
DEF VAR cStation   AS CHAR NO-UNDO.
DEF VAR cQueryExt  AS CHAR NO-UNDO.

DEF NEW SHARED VAR iXMLIndent AS INT  NO-UNDO.
DEF NEW SHARED VAR cXMLChar   AS CHAR NO-UNDO.

DEF STREAM I-STREAM.
DEF NEW SHARED STREAM O-STREAM.

/* DEFINE TEMP-TABLES */
DEF NEW SHARED TEMP-TABLE T-XMLCHR NO-UNDO
    FIELD Char AS CHAR FORMAT "X"
    FIELD Repl AS CHAR FORMAT "X(40)"
    INDEX T-XMLCHR Char.

DEF NEW SHARED BUFFER BT-CODES FOR T-CODES.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-CODES Q-TABLES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-CODES.Code T-CODES.Tbl_Name ~
T-CODES.Eng_Full ~
(IF T-CODES.Protected Then "Failed" ELSE String(T-CODES.Code_Status,"Done/Pending")) ~
T-CODES.Frn_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-CODES.Tbl_Name 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}Tbl_Name ~{&FP2}Tbl_Name ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-CODES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-CODES
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-CODES NO-LOCK ~
    BY T-CODES.Code DESCENDING.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-CODES


/* Definitions for BROWSE QTABLES                                       */
&Scoped-define FIELDS-IN-QUERY-QTABLES Q-TABLES.Tbl_Name Q-TABLES.MainTable Q-TABLES.NbrFields Q-TABLES.FieldsSent Q-TABLES.RecordsSent Q-TABLES.MaxRows Q-TABLES.TableFields Q-TABLES.FieldsPos Q-TABLES.FieldsUsed   
&Scoped-define ENABLED-FIELDS-IN-QUERY-QTABLES   
&Scoped-define FIELD-PAIRS-IN-QUERY-QTABLES
&Scoped-define SELF-NAME QTABLES
&Scoped-define OPEN-QUERY-QTABLES OPEN QUERY {&SELF-NAME} FOR EACH Q-TABLES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-QTABLES Q-TABLES
&Scoped-define FIRST-TABLE-IN-QUERY-QTABLES Q-TABLES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cHeader B_Run B_Edit B_Help B_Done B_Cancel ~
B_Save cQuery CB_Sort MAIN-BRW CB_View QTABLES cResults 
&Scoped-Define DISPLAYED-OBJECTS cHeader nWait cInDir cInExt cOutDir ~
cOutExt cQuery CB_Sort CB_View cStarted iDays cTime iNewQueries iProcessed ~
iFailed cMsg1 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 cResults 
&Scoped-define List-2 nWait cInExt cOutExt iNewQueries 
&Scoped-define List-4 cMsg1 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-cResults 
       MENU-ITEM m_Print        LABEL "Print..."      .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_InBox 
     IMAGE-UP FILE "gui\import":U
     IMAGE-INSENSITIVE FILE "gui\import-i":U
     LABEL "In Box Folder" 
     SIZE 4.4 BY 1 TOOLTIP "In Box Folder".

DEFINE BUTTON Bn_OutBox 
     IMAGE-UP FILE "gui\export":U
     IMAGE-INSENSITIVE FILE "gui\exporti":U
     LABEL "Out Box Folder" 
     SIZE 4.4 BY 1 TOOLTIP "Out Box Folder".

DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "gui\cancel":U
     LABEL "Cancel" 
     SIZE 4.4 BY 1 TOOLTIP "Cancel Changes".

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Change Parameters..."
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "List Queries"
     BGCOLOR 8 .

DEFINE BUTTON B_Run 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U NO-CONVERT-3D-COLORS
     LABEL "Run" 
     SIZE 7.2 BY 1.62 TOOLTIP "Press me to Start the Process".

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "gui\savecolor":U
     IMAGE-INSENSITIVE FILE "gui\saveicolor":U
     LABEL "Save" 
     SIZE 4.4 BY 1 TOOLTIP "Save Changes".

DEFINE BUTTON B_SaveQueries 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save Queries" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Queries..."
     BGCOLOR 8 .

DEFINE BUTTON B_Stop 
     IMAGE-UP FILE "icons\stop-u":U
     IMAGE-DOWN FILE "icons\stop-d":U NO-CONVERT-3D-COLORS
     LABEL "Stop" 
     SIZE 7.2 BY 1.62 TOOLTIP "Press me to STOP the Process".

DEFINE VARIABLE CB_Sort AS CHARACTER FORMAT "X(256)":U INITIAL "Date / Time" 
     LABEL "Sort by" 
     VIEW-AS COMBO-BOX INNER-LINES 4
     LIST-ITEMS "Date / Time","File Name","Source / Query","Query Status" 
     SIZE 22 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_View AS CHARACTER FORMAT "X(256)":U INITIAL "3- Query Errors" 
     LABEL "View" 
     VIEW-AS COMBO-BOX INNER-LINES 9
     LIST-ITEMS "1- Nothing","2- Query Details","3- Query Errors","4- Query Warnings","5- Query Results","6- Query ID(s)","7- Query Parameters","8- Query Tables","9- Query Programs" 
     SIZE 26.6 BY 1
     BGCOLOR 14 FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE cHeader AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 53 BY 1.71 NO-BOX 
     BGCOLOR 0 FGCOLOR 10 FONT 16 NO-UNDO.

DEFINE VARIABLE cResults AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL LARGE
     SIZE 62.8 BY 6.1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cInDir AS CHARACTER FORMAT "X(60)":U INITIAL "w:~\byblos~\transactions~\Q-In" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 34.4 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cInExt AS CHARACTER FORMAT "X(5)":U INITIAL "txt" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 121.4 BY .62
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE cOutDir AS CHARACTER FORMAT "X(60)":U INITIAL "w:~\byblos~\transactions~\Q-Out" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 34.4 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cOutExt AS CHARACTER FORMAT "X(5)":U INITIAL "txt" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cQuery AS CHARACTER FORMAT "X(40)":U 
     LABEL "Find Query" 
     VIEW-AS FILL-IN 
     SIZE 35.2 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cStarted AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 22.8 BY .62
     BGCOLOR 2 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE cTime AS CHARACTER FORMAT " X(30)":U 
      VIEW-AS TEXT 
     SIZE 25.6 BY .67
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iDays AS INTEGER FORMAT " >>9 days":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 11.2 BY .67
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iFailed AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 12 FGCOLOR 15 FONT 8 NO-UNDO.

DEFINE VARIABLE iNewQueries AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 14 BY .67
     BGCOLOR 15 FGCOLOR 9 FONT 8 NO-UNDO.

DEFINE VARIABLE iProcessed AS INTEGER FORMAT " >,>>>,>>9":U INITIAL 0 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     BGCOLOR 1 FGCOLOR 14 FONT 8 NO-UNDO.

DEFINE VARIABLE nWait AS INTEGER FORMAT ">>9 seconds":U INITIAL 5 
     VIEW-AS FILL-IN NATIVE 
     SIZE 16.6 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 116.4 BY 1.95.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 134.6 BY 4.67.

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 134.6 BY 3.71.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 134.6 BY 7.67.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72.6 BY 1.95.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-CODES SCROLLING.

DEFINE QUERY QTABLES FOR 
      Q-TABLES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      T-CODES.Code COLUMN-LABEL " Date - Time" FORMAT "X(23)"
      T-CODES.Tbl_Name COLUMN-LABEL " File Name" FORMAT "X(23)"
      T-CODES.Eng_Full COLUMN-LABEL " Source / Query Request" FORMAT "X(30)"
      (IF T-CODES.Protected Then "Failed" ELSE
String(T-CODES.Code_Status,"Done/Pending")) COLUMN-LABEL " S t a t u s" FORMAT " X(8)"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 COLUMN-FONT 8 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      T-CODES.Frn_Full COLUMN-LABEL " Results File"
  ENABLE
      T-CODES.Tbl_Name
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 134.4 BY 9.81
         BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE BROWSE QTABLES
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS QTABLES MAIN-FRAME _FREEFORM
  QUERY QTABLES DISPLAY
      Q-TABLES.Tbl_Name FORMAT "X(40)"
      Q-TABLES.MainTable COLUMN-LABEL "Main" FORMAT "yes/"
      Q-TABLES.NbrFields COLUMN-LABEL "#Req.Fields" FORMAT ">>>,>>9"
      Q-TABLES.FieldsSent COLUMN-LABEL "#Sent Fields" FORMAT ">>>,>>9"
      Q-TABLES.RecordsSent COLUMN-LABEL "#Records" FORMAT ">>>,>>>,>>9"
      Q-TABLES.MaxRows COLUMN-LABEL "Max.Rows" FORMAT ">>>,>>9"
      Q-TABLES.TableFields COLUMN-LABEL "Fields List" FORMAT "X(100)"
      Q-TABLES.FieldsPos COLUMN-LABEL "Data Types" FORMAT "X(100)"
      Q-TABLES.FieldsUsed COLUMN-LABEL "Data Types" FORMAT "X(100)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 67.6 BY 7.05
         BGCOLOR 8 FGCOLOR 4 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cHeader AT ROW 1.24 COL 21.6 NO-LABEL
     B_Run AT ROW 1.29 COL 3.6
     B_Stop AT ROW 1.29 COL 13.2
     B_Edit AT ROW 1.52 COL 76
     B_SaveQueries AT ROW 1.52 COL 82.2
     B_Print AT ROW 1.52 COL 118.6
     B_Help AT ROW 1.52 COL 124.8
     B_Done AT ROW 1.52 COL 131
     nWait AT ROW 3.91 COL 2.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     cInDir AT ROW 3.91 COL 27.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Bn_InBox AT ROW 3.91 COL 64.2
     cInExt AT ROW 3.91 COL 67.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     cOutDir AT ROW 3.91 COL 77.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     Bn_OutBox AT ROW 3.91 COL 114
     cOutExt AT ROW 3.91 COL 117.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     B_Cancel AT ROW 3.91 COL 127.6
     B_Save AT ROW 3.91 COL 132.4
     cQuery AT ROW 6.91 COL 13 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_Sort AT ROW 7 COL 112.2 COLON-ALIGNED
     MAIN-BRW AT ROW 9.24 COL 2.8
     CB_View AT ROW 19.38 COL 7.6 COLON-ALIGNED
     QTABLES AT ROW 19.38 COL 68.4
     cResults AT ROW 20.52 COL 3.6 NO-LABEL
     cStarted AT ROW 5.71 COL 3 COLON-ALIGNED NO-LABEL
     iDays AT ROW 5.71 COL 27.4 COLON-ALIGNED NO-LABEL
     cTime AT ROW 5.71 COL 38.6 COLON-ALIGNED NO-LABEL
     iNewQueries AT ROW 5.71 COL 88.6 COLON-ALIGNED NO-LABEL
     iProcessed AT ROW 5.71 COL 104.4 COLON-ALIGNED NO-LABEL
     iFailed AT ROW 5.71 COL 120.2 COLON-ALIGNED NO-LABEL
     cMsg1 AT ROW 8.24 COL 13 COLON-ALIGNED
     RECT-146 AT ROW 3.52 COL 2.8
     RECT-145 AT ROW 1.14 COL 21
     " Started on" VIEW-AS TEXT
          SIZE 11.2 BY .62 AT ROW 5 COL 4.8
     RECT-147 AT ROW 5.38 COL 2.8
     RECT-149 AT ROW 1.14 COL 2.8
     " #Pending" VIEW-AS TEXT
          SIZE 11.2 BY .62 AT ROW 5 COL 90
     " Wake-up every" VIEW-AS TEXT
          SIZE 16 BY .62 AT ROW 3.19 COL 4.2
     " Save Query Results to" VIEW-AS TEXT
          SIZE 22.6 BY .62 AT ROW 3.19 COL 79.2
     " Running for" VIEW-AS TEXT
          SIZE 12.4 BY .62 AT ROW 5 COL 28.8
     " Results Ext." VIEW-AS TEXT
          SIZE 12.2 BY .62 AT ROW 3.19 COL 114.6
     " Load Queries from" VIEW-AS TEXT
          SIZE 18.8 BY .62 AT ROW 3.19 COL 29.4
     " #Failed" VIEW-AS TEXT
          SIZE 9.4 BY .62 AT ROW 5 COL 121.2
     " #Processed" VIEW-AS TEXT
          SIZE 13.4 BY .62 AT ROW 5 COL 105.4
     RECT-148 AT ROW 19.19 COL 2.8
     " Query Ext." VIEW-AS TEXT
          SIZE 11.2 BY .62 AT ROW 3.19 COL 65.6
     SPACE(61.79) SKIP(23.09)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE " Remote Query Management".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: Q-TABLES T "NEW SHARED" NO-UNDO ims TABLES
      ADDITIONAL-FIELDS:
          FIELD NbrFields  AS INT FORMAT ">>9"
          FIELD FieldsSent AS INT FORMAT ">>>,>>>,>>9"
          FIELD RecordsSent AS INT FORMAT ">>>,>>9"
          FIELD MainTable  AS LOG FORMAT "yes/no"
          FIELD MaxRows    AS INT FORMAT ">>>,>>9"
          FIELD TableFields AS CHAR FORMAT "X(2000)"
          FIELD FieldsPos  AS CHAR FORMAT "X(400)"
          FIELD FieldsUsed AS CHAR FORMAT "X(400)"
      END-FIELDS.
      TABLE: T-CODES T "NEW SHARED" ? ims CODES
      ADDITIONAL-FIELDS:
          FIELD User_ID AS CHAR FORMAT "X(12)"
          FIELD User_No AS INT FORMAT ">>>>>9"
          FIELD UserName AS CHAR FORMAT "X(50)"
          FIELD Profiles AS CHAR FORMAT "X(100)"
          FIELD AgencyNo AS INT FORMAT "999"
          FIELD AgencyName AS CHAR FORMAT "X(60)"
          FIELD OutletNo  AS INT FORMAT "999"
          FIELD OutletName AS CHAR FORMAT "X(60)"
          FIELD Stno AS CHAR FORMAT "X(8)"
          FIELD QueryExt AS CHAR FORMAT "X(8)"
          FIELD NbrQueries AS INT FORMAT ">9"
          FIELD QueryLines AS CHAR FORMAT "X(10000)"
          FIELD QueryErrors AS CHAR FORMAT "X(300)"
          FIELD QueryResults AS CHAR FORMAT "X(5000)"
          FIELD QueryWarnings AS CHAR FORMAT "X(300)"
          FIELD QueryPrograms AS CHAR FORMAT "X(300)"
          FIELD QueryIDs AS CHAR FORMAT "X(100)"
          FIELD QueryParams AS CHAR FORMAT "X(500)"
          FIELD QueryTables AS CHAR FORMAT "X(1000)"
          FIELD QueryExcludeFields AS CHAR FORMAT "X(1000)"
          FIELD ResultsFile AS CHAR FORMAT "X(100)"
      END-FIELDS.
      TABLE: T-TABLES T "NEW SHARED" NO-UNDO ims TABLES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW CB_Sort MAIN-FRAME */
/* BROWSE-TAB QTABLES CB_View MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_InBox IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_OutBox IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_SaveQueries IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Stop IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Stop:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cInDir IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cInExt IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-ENABLE 4                                                          */
/* SETTINGS FOR FILL-IN cOutDir IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cOutExt IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR EDITOR cResults IN FRAME MAIN-FRAME
   NO-DISPLAY 1                                                         */
ASSIGN 
       cResults:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cResults:POPUP-MENU IN FRAME MAIN-FRAME       = MENU POPUP-MENU-cResults:HANDLE
       cResults:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cStarted IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cTime IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iDays IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iFailed IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iNewQueries IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN iProcessed IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN nWait IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-146 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-147 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-148 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-149 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-CODES"
     _OrdList          = "Temp-Tables.T-CODES.Code|no"
     _FldNameList[1]   > Temp-Tables.T-CODES.Code
"T-CODES.Code" " Date - Time" "X(23)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.T-CODES.Tbl_Name
"T-CODES.Tbl_Name" " File Name" "X(23)" "character" ? ? ? ? ? ? yes ?
     _FldNameList[3]   > Temp-Tables.T-CODES.Eng_Full
"T-CODES.Eng_Full" " Source / Query Request" "X(30)" "character" ? ? ? ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"(IF T-CODES.Protected Then ""Failed"" ELSE
String(T-CODES.Code_Status,""Done/Pending""))" " S t a t u s" " X(8)" ? 15 12 8 15 12 ? no ?
     _FldNameList[5]   > Temp-Tables.T-CODES.Frn_Full
"T-CODES.Frn_Full" " Results File" ? "character" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE QTABLES
/* Query rebuild information for BROWSE QTABLES
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH Q-TABLES NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE QTABLES */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /*  Remote Query Management */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /*  Remote Query Management */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_InBox
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_InBox MAIN-FRAME
ON CHOOSE OF Bn_InBox IN FRAME MAIN-FRAME /* In Box Folder */
DO:
   ASSIGN LC_Work= cInDir
          LL_Work = yes.
   RUN winapi\BrFolder.p ("Select Queries In-Box Folder...", 
                         OUTPUT LC_Work,
                         OUTPUT LL_Work).
   IF NOT LL_Work AND (LC_Work <> "") THEN DO:
      cInDir:SCREEN-VALUE = LC_Work.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_OutBox
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_OutBox MAIN-FRAME
ON CHOOSE OF Bn_OutBox IN FRAME MAIN-FRAME /* Out Box Folder */
DO:
   ASSIGN LC_Work= cOutDir
          LL_Work = yes.
   RUN winapi\BrFolder.p ("Select Queries Out-Box Folder...", 
                         OUTPUT LC_Work,
                         OUTPUT LL_Work).
   IF NOT LL_Work AND (LC_Work <> "") THEN DO:
      cOutDir:SCREEN-VALUE = LC_Work.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-FRAME
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   ASSIGN LL_Editing = no.
   DISABLE {&LIST-2} Bn_InBox Bn_OutBox WITH FRAME MAIN-FRAME.
   DISPLAY {&LIST-2} WITH FRAME MAIN-FRAME.
   HIDE B_Save B_Cancel IN FRAME MAIN-FRAME.
   ENABLE B_Edit B_Help B_Print B_Run B_SaveQueries
           CB_View MAIN-BRW 
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_IsRunning THEN DO:
      MESSAGE "I Cannot Exit without Stopping the Process." SKIP(1)
              "Please Press STOP then Retry" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   IF LL_Editing THEN DO:
      MESSAGE "You are Editing the Remote Query Parameters!" SKIP(1)
              "Sure you want to Exit Now?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Quitting without Saving Queries..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   IF LL_Working THEN DO:
      MESSAGE "I am Working on a Query right Now" SKIP(1)
              "Please Try sometimes later!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   IF NOT LL_Saved THEN DO:
      LL_Work = no.
      MESSAGE "You did Not Save the New Loaded Queries" SKIP
              "     Since the Last Save Operation!" SKIP(1)
              " Sure you want to Quit without Saving?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Quitting without Saving Queries..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   LL_Exit = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   DISABLE B_Edit B_Help B_Print B_Run B_SaveQueries
           CB_View MAIN-BRW 
      WITH FRAME MAIN-FRAME.
   ENABLE {&LIST-2} Bn_InBox Bn_OutBox WITH FRAME MAIN-FRAME.
   LL_Editing = yes.
   VIEW B_Save B_Cancel IN FRAME MAIN-FRAME.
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


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintList.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Run MAIN-FRAME
ON CHOOSE OF B_Run IN FRAME MAIN-FRAME /* Run */
DO:
   VIEW B_Stop IN FRAME MAIN-FRAME.
   DISABLE B_Run B_Edit B_Print B_Help B_SaveQueries 
      WITH FRAME MAIN-FRAME.
   ENABLE B_Stop WITH FRAME MAIN-FRAME.
   ASSIGN LL_IsRunning = yes
          cMsg1:SCREEN-VALUE = "Sleeping for " + TRIM(STRING(nWait,">>>,>>9")) + " seconds...".
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   ASSIGN {&LIST-2}
          LL_Editing = no.
   DISABLE {&LIST-2} Bn_InBox Bn_OutBox WITH FRAME MAIN-FRAME.
   HIDE B_Save B_Cancel IN FRAME MAIN-FRAME.
   ENABLE B_Edit B_Help B_Print B_Run B_SaveQueries
           CB_View MAIN-BRW 
      WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_SaveQueries
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_SaveQueries MAIN-FRAME
ON CHOOSE OF B_SaveQueries IN FRAME MAIN-FRAME /* Save Queries */
DO:
   IF AVAILABLE T-CODES THEN DO:
      RUN SaveQueries.
   END.
   ELSE DO:
      MESSAGE "No Query Exists - There is Nothing to Save!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Stop MAIN-FRAME
ON CHOOSE OF B_Stop IN FRAME MAIN-FRAME /* Stop */
DO:
   
IF NOT LL_CanStop THEN DO:
      MESSAGE "Sorry," GC_UserID "but you are Not Allowed" SKIP(1)
              "    To STOP this Process!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN NO-APPLY.
   END.
   HIDE B_Stop IN FRAME MAIN-FRAME.
   ENABLE B_Run B_Edit B_Print B_Help B_SaveQueries 
     WITH FRAME MAIN-FRAME.
   ASSIGN LL_IsRunning = no
          cMsg1:SCREEN-VALUE = "I am Not Running!".
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Sort
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Sort MAIN-FRAME
ON VALUE-CHANGED OF CB_Sort IN FRAME MAIN-FRAME /* Sort by */
DO:
   ASSIGN CB_Sort.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_View MAIN-FRAME
ON VALUE-CHANGED OF CB_View IN FRAME MAIN-FRAME /* View */
DO:
   ASSIGN CB_View
          LC_Work = SUBSTR(CB_View:SCREEN-VALUE,1,1).
   
IF NOT AVAILABLE T-CODES THEN RETURN.
   CASE LC_Work:
        WHEN "1" THEN DO:
             HIDE cResults IN FRAME MAIN-FRAME.
           RETURN.
         END.
        WHEN "2" THEN cResults = T-CODES.QueryLines.
        WHEN "3" THEN cResults = T-CODES.QueryErrors.
        WHEN "4" THEN cResults = REPLACE(T-CODES.QueryWarnings, "|", chr(10)).
        WHEN "5" THEN cResults = T-CODES.QueryResults.
        WHEN "6" THEN cResults = T-CODES.QueryIDs.
        WHEN "7" THEN cResults = T-CODES.QueryParams.
        WHEN "8" THEN cResults = T-CODES.QueryTables.
        WHEN "9" THEN cResults = T-CODES.QueryPrograms.
   END CASE.
   DISPLAY cResults WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cQuery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cQuery MAIN-FRAME
ON LEAVE OF cQuery IN FRAME MAIN-FRAME /* Find Query */
DO:
   ASSIGN cQuery.
   FIND FIRST BT-CODES WHERE BT-CODES.Tbl_Name BEGINS cQuery NO-LOCK NO-ERROR.
   IF AVAILABLE BT-CODES THEN DO:
      REPOSITION MAIN-BRW TO RECID RECID(BT-CODES) NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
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
   IF AVAILABLE T-CODES THEN DO:
      ENABLE B_Print B_SaveQueries WITH FRAME MAIN-FRAME.
      LR_RecID = RECID(T-CODES).
      IF SUBSTR(CB_View:SCREEN-VALUE,1,1) > "1" THEN DO:
         APPLY "VALUE-CHANGED" TO CB_View.
      END.
      ELSE DO:
         HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      END.
      OPEN QUERY QTABLES FOR EACH Q-TABLES NO-LOCK.
   END.
   ELSE DO:
      HIDE {&LIST-1} IN FRAME MAIN-FRAME.
      DISABLE B_Print B_SaveQueries WITH FRAME MAIN-FRAME.
      LR_RecID = ?.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Print MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_Print /* Print... */
DO:
   RUN PrintNote (cResults:HANDLE IN FRAME {&FRAME-NAME}).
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
   RUN LoadSchema.
   RUN OpenQuery.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO CB_View.
   HIDE B_Save B_Cancel IN FRAME MAIN-FRAME.
   REPEAT:
      IF LL_IsRunning THEN DO:
         IF NOT LL_Working THEN DO:
            RUN LoadQuery.
            cMsg1:SCREEN-VALUE = "Sleeping for " + TRIM(STRING(nWait,">>>,>>9")) + " seconds...".
            WAIT-FOR CHOOSE OF B_Done
               PAUSE nWait.
            IF LL_Exit THEN LEAVE MAIN-BLOCK.
         END.
      END.
      ELSE DO:
         cMsg1:SCREEN-VALUE = "Waiting for you, Press the Run Button above to Start the Process".
         WAIT-FOR CHOOSE OF B_Run 
               OR CHOOSE OF B_Done.
         IF LL_Exit THEN LEAVE MAIN-BLOCK.
      END.
   END.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckQueryDetails MAIN-FRAME 
PROCEDURE CheckQueryDetails :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i AS INT NO-UNDO.
DEF VAR cQueryLine AS CHAR NO-UNDO.
DEF VAR nTokens    AS INT  NO-UNDO.
DEF VAR cQueryID   AS CHAR NO-UNDO.
DEF VAR cParamList AS CHAR NO-UNDO.
DEF VAR cTables    AS CHAR NO-UNDO.
DEF VAR nTables    AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:

   DO i = 1 TO BT-CODES.NbrQueries:
      ASSIGN cQueryLine = ENTRY(i, BT-CODES.QueryLines, chr(10))
             nTokens = NUM-ENTRIES(cQueryLine, ";").
      IF nTokens <> 3 THEN DO:
         BT-CODES.QueryErrors = "D001 - INVALID QUERY TOKENS IN QUERY# " + TRIM(STRING(i, ">>9")).
         RETURN "ERROR".
      END.
      ASSIGN cQueryID   = ENTRY(1, cQueryLine, ";")
             cParamList = ENTRY(2, cQueryLine, ";")
             cTables    = ENTRY(3, cQueryLine, ";")
             nTables    = NUM-ENTRIES(cTables).
      /* FIND Query */
      FIND EQUERY WHERE EQUERY.QueryID = cQueryID NO-LOCK NO-ERROR.
      IF NOT AVAILABLE EQUERY THEN DO:
         BT-CODES.QueryErrors = "D001 - UNKNOWN QUERY " + cQueryID.
         RETURN "ERROR".
      END.
      IF EQUERY.QueryStatus = no THEN DO:
         BT-CODES.QueryErrors = "D002 - QUERY " + cQueryID + " IS SUSPENDED!".
         RETURN "ERROR".
      END.
      IF NOT CAN-DO(EQUERY.CanRunList, SUBSTR(BT-CODES.User_ID,1,1)) THEN DO:
         BT-CODES.QueryErrors = "D003 - USER " + BT-CODES.User_ID + " MAY NOT RUN QUERY " + cQueryID + "(" + EQUERY.CanRunList + ")".
         RETURN "ERROR".
      END.
      IF EQUERY.nParam > 0 THEN DO:
         IF NUM-ENTRIES(cParamList) < EQUERY.nParam THEN DO:
            BT-CODES.QueryErrors = "D004 - QUERY " + cQueryID + " HAS MISSING PARAMETER(S) (" + TRIM(STRING(EQUERY.nParam)) + ")".
            RETURN "ERROR".
         END.
         IF NUM-ENTRIES(cParamList) > EQUERY.nParam THEN DO:
            BT-CODES.QueryErrors = "D005 - QUERY " + cQueryID + " HAS TOO MANY PARAMETER(S) (" + TRIM(STRING(EQUERY.nParam)) + ")".
            RETURN "ERROR".
         END.
      END.
      IF EQUERY.ReqFields AND
         cTables = "" THEN DO:
         BT-CODES.QueryErrors = "D006 - QUERY " + cQueryID + " IS MISSING QUERY FIELD(S).".
         RETURN "ERROR".
      END.
      RUN SetQueryFields (cQueryID, cTables).
      IF RETURN-VALUE <> "" THEN DO:
         BT-CODES.QueryErrors = "D007 - QUERY " + cQueryID + " FIELDS ERROR (" + RETURN-VALUE + ")".
         RETURN "ERROR".
      END.

      LC_Program = GetProgram(EQUERY.RunProgram, GL_Develop).
      IF SEARCH(LC_Program) = ? THEN DO:
         BT-CODES.QueryErrors = "D008 - QUERY " + cQueryID + " ROUTINE CANNOT BE FOUND (" + EQUERY.RunProgram + ")".
         RETURN "ERROR".
      END.
      ASSIGN BT-CODES.QueryIDs = BT-CODES.QueryIDs + "|" + cQueryID
             BT-CODES.QueryParams = BT-CODES.QueryParams + "|" + cParamList
             BT-CODES.QueryTables = BT-CODES.QueryTables + "|" + cTables
             BT-CODES.QueryExcludeFields = BT-CODES.QueryExcludeFields + "|" + EQUERY.ExcludeFields
             BT-CODES.QueryPrograms = BT-CODES.QueryPrograms + "|" + LC_Program.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckQueryHeader MAIN-FRAME 
PROCEDURE CheckQueryHeader :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   IF BT-CODES.NbrQueries = 0 THEN DO:
      BT-CODES.QueryErrors = "H001 - #QUERIES IN HEADER IS NIL.".
      RETURN "ERROR".
   END.
   IF BT-CODES.AgencyNo = 0 THEN DO:
      BT-CODES.QueryErrors = "H002 - UNKNOWN SOURCE (0).".
      RETURN "ERROR".
   END.
   /* Check User ID */
   FIND USERS WHERE USERS.User_ID = BT-CODES.User_ID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE USERS THEN DO:
      BT-CODES.QueryErrors = "H002 - UNKNOWN SOURCE (" + BT-CODES.User_ID + ")".
      RETURN "ERROR".
   END.
   ASSIGN BT-CODES.UserName = USERS.User_Name 
          BT-CODES.User_No  = USERS.User_No 
          BT-CODES.Profiles = USERS.Profiles.
   IF USERS.Level = 0 THEN DO:
      BT-CODES.QueryErrors = "H003 - SOURCE ACCESS DENIED.".
      RETURN "ERROR".
   END.
   FIND STATIONS WHERE STATIONS.Stno = BT-CODES.Stno NO-LOCK NO-ERROR.
   IF NOT AVAILABLE STATIONS THEN DO:
      BT-CODES.QueryErrors = "H004 - INVALID W/S (" + BT-CODES.Stno + ")".
      RETURN "ERROR".
   END.
   IF STATIONS.Stopped THEN DO:
      BT-CODES.QueryErrors = "H005 - W/S STOPPED!".
      RETURN "ERROR".
   END.
   IF STATIONS.IsActive = no AND NOT GL_Develop THEN DO:
      BT-CODES.QueryErrors = "H006 - W/S NOT ACTIVE!".
      RETURN "ERROR".
   END.
   IF STATIONS.AgencyNo <> BT-CODES.AgencyNo THEN DO:
      BT-CODES.QueryErrors = "H007 - W/S AND AGENCY MISMATCH!".
      RETURN "ERROR".
   END.
   IF STATIONS.User_No  <> USERS.User_No AND NOT GL_Develop THEN DO:
      BT-CODES.QueryErrors = "H008 - W/S AND USER MISMATCH!".
      RETURN "ERROR".
   END.    
   FIND AGENCY WHERE AGENCY.AgencyNo = STATIONS.AgencyNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE AGENCY THEN DO:
      BT-CODES.QueryErrors = "H009 - AGENCY " + STRING(STATIONS.AgencyNo,"999") + " NOT FOUND!".
      RETURN "ERROR".
   END.
   ASSIGN BT-CODES.AgencyName = AGENCY.AgencyName
          BT-CODES.OutletNo   = 0
          BT-CODES.OutletName = "".
   IF INTEGER(STATIONS.StNo) > 1001 THEN DO:
      FIND POSOLET WHERE POSOLET.POSType = SUBSTR(STATIONS.PhysAddr,1,1) 
                     AND POSOLET.POSNo   = AGENCY.AgencyNo
                     AND POSOLET.OutletNo = INTEGER(SUBSTR(STATIONS.PhysAddr,2))
                      NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POSOLET THEN DO:
         BT-CODES.QueryErrors = "H010 - POS# " + STATIONS.PhysAddr + " NOT FOUND!".
         RETURN "ERROR".
      END.
      ASSIGN BT-CODES.OutletNo = POSOLET.OutletNo
             BT-CODES.OutletName = POSOLET.OutletName.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckQueryUsage MAIN-FRAME 
PROCEDURE CheckQueryUsage :
/*------------------------------------------------------------------------------
  Purpose: Check if ALL Fields requested by the Query were used in the Process.

              /* OLD CODE Kept for Reference until New Version Running
                Q-TABLES.Code_Len = nFields
                Q-TABLES.Full_Len = 0    /* Total #Fields Sent */
                Q-TABLES.Short_Len = 0   /* Total #Records Sent */
                Q-TABLES.Modifiable = (i = 1)   /* First Main Table */
                Q-TABLES.User_Level = (IF i = 1 AND AVAILABLE EQUERY
                                          THEN EQUERY.MaxRecs 
                                          ELSE 0)
                Q-TABLES.Units    = cTableFields
                Q-TABLES.Users    = SUBSTR(cFieldsPos, 2).
                Q-TABLES.Tbl_Desc = SUBSTR(cFieldsPos, 2).
              */

------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pMaxRows  AS LOG NO-UNDO.

DEF VAR LL_First  AS LOG  INIT yes NO-UNDO.
DEF VAR cTag      AS CHAR NO-UNDO.
DEF VAR cLine     AS CHAR NO-UNDO.

DEF VAR cField    AS CHAR NO-UNDO.
DEF VAR nFields   AS INT  NO-UNDO.
DEF VAR i         AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF pMaxRows THEN DO:
      LL_First = no.
      PUT STREAM O-STREAM UNFORMATTED "  <QUERY-WARNINGS>" SKIP.
      PUT STREAM O-STREAM UNFORMATTED 
          "    <QUERY-LIMIT>EXCEEDED MAXIMUM RECORDS</QUERY-LIMIT>" SKIP.
   END.
   FOR EACH Q-TABLES NO-LOCK:
       IF Q-TABLES.RecordsSent = 0 THEN DO:
          IF Q-TABLES.MainTable THEN DO:
             ASSIGN cLine = "  <QUERY-EMPTY>NO DATA FOUND</QUERY-EMPTY>"
                    BT-CODES.QueryWarnings = BT-CODES.QueryWarnings + "|" +
                                             
"NO DATA FOUND".
             PUT STREAM O-STREAM UNFORMATTED cLine SKIP.
             LEAVE.
          END.
          ELSE DO:
             ASSIGN cLine = "    <QUERY-TABLE>" + CAPS(ENTRY(2,Q-TABLES.Tbl_Name,"-")) + " NOT USED </QUERY-TABLE>".
                            BT-CODES.QueryWarnings = BT-CODES.QueryWarnings + "|" +
                                            CAPS(ENTRY(2,Q-TABLES.Tbl_Name,"-")) + " NOT USED".
          END.
          IF LL_First THEN DO:
             PUT STREAM O-STREAM UNFORMATTED "  <QUERY-WARNINGS>" SKIP.
             LL_First = no.
          END.
          PUT STREAM O-STREAM UNFORMATTED cLine SKIP.
       END.
       ELSE DO:
          ASSIGN nFields = NUM-ENTRIES(Q-TABLES.FieldsUsed)
                 cTag = CAPS(Q-TABLES.Tbl_Name).
          DO i = 1 TO nFields:
             IF ENTRY(i, Q-TABLES.FieldsUsed) <> "X" THEN DO:
                IF LL_First THEN DO:
                   PUT STREAM O-STREAM UNFORMATTED "  <QUERY-WARNINGS>" SKIP.
                   LL_First = no.
                END.
                ASSIGN cField = CAPS(ENTRY(i, Q-TABLES.TableFields))
                       BT-CODES.QueryWarnings = BT-CODES.QueryWarnings + "|" +
                                             cTag + "." + cField + " NOT USED".
                PUT STREAM O-STREAM UNFORMATTED 
                    "    <" + cTag + "." + cField + ">NOT USED</" +
                              cTag + "." + cField + ">" SKIP.
             END.
          END.
       END.
   END.
   IF NOT LL_First THEN DO:
      PUT STREAM O-STREAM UNFORMATTED "  </QUERY-WARNINGS>" SKIP.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateEQuery MAIN-FRAME 
PROCEDURE CreateEQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pQueryID  AS CHAR NO-UNDO.

DEF VAR iLines  AS INT  NO-UNDO.
DEF VAR cLine   AS CHAR NO-UNDO.
DEF VAR cTables AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN iLines = NUM-ENTRIES(T-CODES.WordIndex)
          cTables = "".
   FOR EACH Q-TABLES NO-LOCK:
       cTables = cTables + "," + Q-TABLES.Tbl_Name.
   END.
   IF cTables = "" THEN RETURN "NO-TABLES".
   cTables = SUBSTR(cTables,2).
   CREATE EQUERY.
   ASSIGN EQUERY.QueryID = pQueryID
          EQUERY.QueryDesc = "<< Enter Query Description >>"
          EQUERY.QueryStatus = yes
          EQUERY.ReqFields = yes
          EQUERY.nParam = NUM-ENTRIES(T-CODES.REPL_WITH)
          EQUERY.MaxRecs = 10
          EQUERY.ResultExt = T-CODES.Eng_Short
          EQUERY.RunProgram = "queries\EmptyQuery.p"
          EQUERY.TablesList = cTables
          EQUERY.ExcludeFields = ""
          EQUERY.CanRunList = "*".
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
  DISPLAY cHeader nWait cInDir cInExt cOutDir cOutExt cQuery CB_Sort CB_View 
          cStarted iDays cTime iNewQueries iProcessed iFailed cMsg1 
      WITH FRAME MAIN-FRAME.
  ENABLE cHeader B_Run B_Edit B_Help B_Done B_Cancel B_Save cQuery CB_Sort 
         MAIN-BRW CB_View QTABLES cResults 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetTime MAIN-FRAME 
PROCEDURE GetTime :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER iSeconds AS INT  NO-UNDO.
DEF OUTPUT PARAMETER pTime    AS CHAR NO-UNDO.

DEF VAR iHrs AS INT NO-UNDO.
DEF VAR iMin AS INT NO-UNDO.
DEF VAR iSec AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN iSec = iSeconds MODULO 60
          iMin = INTEGER((iSeconds - iSec)/ 60)
          iHrs = INTEGER(iMin / 60)
          iMin = iMin MODULO 60
          pTime = TRIM(STRING(iHrs, ">>>,>>9")) + " Hrs " +
                  TRIM(STRING(iMin, ">>9")) + " Min " +
                  TRIM(STRING(iSec, ">>9")) + " Sec.".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadQuery MAIN-FRAME 
PROCEDURE LoadQuery :
DEF VAR cFileName  AS CHAR NO-UNDO.
DEF VAR cAbsName   AS CHAR NO-UNDO.
DEF VAR cAttribute AS CHAR NO-UNDO.
DEF VAR cWork      AS CHAR NO-UNDO.
DEF VAR LR_NewRec AS RECID NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1:SCREEN-VALUE = "Looking for New Queries..."
          LL_Working = yes
          iNewQueries = 0
          LR_NewRec = ?.
   DISPLAY iNewQueries WITH FRAME MAIN-FRAME.
   SESSION:SET-WAIT-STATE ("GENERAL").
   INPUT STREAM I-STREAM FROM OS-DIR(cInDir) NO-ECHO.
   REPEAT:
      IMPORT STREAM I-STREAM 
             cFileName
             cAbsName
             cAttribute.
      IF cAttribute <> "F" THEN NEXT.
      IF NUM-ENTRIES(cFileName, ".") <> 2 THEN NEXT.
      IF ENTRY(2, cFileName, ".") <> cInExt THEN NEXT.
      FIND FIRST T-CODES WHERE T-CODES.Tbl_Name = cFileName 
                           AND T-CODES.Code = "" NO-LOCK NO-ERROR.
      IF NOT AVAILABLE T-CODES THEN DO:
         CREATE T-CODES.
         ASSIGN T-CODES.Tbl_Name = cFileName
                T-CODES.Code_Status = no
                iNewQueries = iNewQueries + 1
                LR_NewRec = RECID(T-CODES)
                LL_Saved = no.
         DISPLAY iNewQueries WITH FRAME MAIN-FRAME.
      END.
   END.
   INPUT STREAM I-STREAM CLOSE.
   SESSION:SET-WAIT-STATE ("").
   IF iNewQueries = 0 THEN DO:
      LL_Working = no.
      ASSIGN dToday = TODAY
             iDays  = dToday - dStarted.
      IF iDays = 0 THEN DO:
         ASSIGN iDays:SCREEN-VALUE = "0 Day "
                LI_Work = ETIME(no) / 1000.
         RUN GetTime (LI_Work, OUTPUT cTime).
         DISPLAY cTime WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LI_Work = ETIME(no) / 1000.
         RUN GetTime (LI_Work, OUTPUT cTime).
         DISPLAY iDays cTime WITH FRAME MAIN-FRAME.
      END.
      RETURN "".
   END.
   RUN OpenQuery.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   RUN ProcessQueries.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadSchema MAIN-FRAME 
PROCEDURE LoadSchema :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cConvert   AS CHAR NO-UNDO.
DEF VAR cChar      AS CHAR NO-UNDO.
DEF VAR cXMLString AS CHAR NO-UNDO.
DEF VAR cCharList  AS CHAR NO-UNDO.
DEF VAR cReplList  AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   cMsg1:SCREEN-VALUE = "Loading DB Schema, Please wait...".
   /* Load DB Schema */
   for each _file where _file._file-name < "_" no-lock:
       ASSIGN LC_Work = ""
              cConvert = "".
       for each _field  where _field._file-recid = recid( _file ) no-lock by _order:
           ASSIGN LC_Work = LC_Work + "," + _field._field-name.
                  cConvert = cConvert + "," +
                             (IF _field._data-type = "character" THEN "X" ELSE "").
       end.
       CREATE T-TABLES.
       ASSIGN T-TABLES.Tbl_Name = _file._file-name
              T-TABLES.Units = SUBSTR(LC_Work,2)
              T-TABLES.Users = SUBSTR(cConvert, 2).
   end.
   
   /* Load XML Special Characters Conversion Table */
   ASSIGN cCharList = ""
          cReplList = ""
          cXMLChar  = "|".
   INPUT STREAM I-STREAM FROM {&XML-CHRTBL}.
   REPEAT:
      IMPORT STREAM I-STREAM DELIMITER " "
             cChar 
             cXMLString.
      IF cChar = "" THEN LEAVE.
      ASSIGN cCharList = cCharList + cChar
             cReplList = cReplList + "," + cXMLString.
   END.
   INPUT STREAM I-STREAM CLOSE.
   IF cCharList <> "" THEN
      cXMLChar = cCharList + "|" + SUBSTR(cReplList,2).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE CB_Sort:
        WHEN "Date / Time" THEN DO:
             OPEN QUERY MAIN-BRW FOR EACH T-CODES BY T-CODES.Code DESCENDING.
         END.
        WHEN "File Name" THEN DO:
             OPEN QUERY MAIN-BRW FOR EACH T-CODES BY T-CODES.Tbl_Name.
         END.
        WHEN "Source / Query" THEN DO:
             OPEN QUERY MAIN-BRW FOR EACH T-CODES BY T-CODES.Eng_Full.
         END.
        WHEN "Query Status" THEN DO:
             OPEN QUERY MAIN-BRW FOR EACH T-CODES 
                     BY T-CODES.Protected
                     BY T-CODES.Code_Status.
         END.
   END CASE.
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
   ASSIGN MAIN-BRW:PRIVATE-DATA = "HTML-AUTORUN" + cHeader:SCREEN-VALUE + chr(10) +
                                  cHeader:TOOLTIP + chr(10) + chr(10) +
                                  "Queries Served as at: " +
                                  STRING(TODAY, "99/99/9999") + 
                                  " at: "+ STRING(TIME, "HH:MM:SS") + chr(10).
   RUN util\BrwSend.w (MAIN-BRW:Handle).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintNote MAIN-FRAME 
PROCEDURE PrintNote :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
{incl\PrintNote.i}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProcessQueries MAIN-FRAME 
PROCEDURE ProcessQueries :
DEF VAR cFileName  AS CHAR NO-UNDO.
DEF VAR cnQueries  AS CHAR NO-UNDO.  
DEF VAR nQueries   AS INT  NO-UNDO.
DEF VAR iQueries   AS INT  NO-UNDO.
DEF VAR cQueries   AS CHAR NO-UNDO.
DEF VAR cLine      AS CHAR NO-UNDO.
DEF VAR iLines     AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1:SCREEN-VALUE = "Processing New Queries...".
   PROCESS-QUERY:
   FOR EACH T-CODES WHERE T-CODES.Code_Status = no NO-LOCK:
       FIND BT-CODES WHERE RECID(BT-CODES) = RECID(T-CODES) NO-ERROR.
       IF NOT AVAILABLE BT-CODES THEN NEXT.
       ASSIGN cMsg1:SCREEN-VALUE = "Processing Query File: " + BT-CODES.Tbl_Name + "..."
              cFileName = cInDir + "\" + BT-CODES.Tbl_Name.
              BT-CODES.Code = STRING(YEAR(TODAY), "9999") + "/" +
                              STRING(MONTH(TODAY),  "99") + "/" +
                              STRING(DAY(TODAY),    "99") + "-" +
                              STRING(TIME, "HH:MM:SS").
       IF SEARCH(cFileName) = ? THEN DO:
          ASSIGN BT-CODES.Eng_Full = "Query File Not Found!"
                 BT-CODES.Code_Status = yes.
          NEXT PROCESS-QUERY.
       END.

       FOR EACH Q-TABLES:
           DELETE Q-TABLES.
       END.

       ASSIGN iLines = 0
              cQueryExt = ""
              cSource = ""
              nQueries = 0
              iAgencyNo = 0.
       INPUT STREAM I-STREAM FROM VALUE(cFileName).
       GET-QUERY-FILE:
       REPEAT:
          ASSIGN cLine = ""
                 iLines = iLines + 1.
          IF iLines = 1 THEN DO:
             IMPORT STREAM I-STREAM UNFORMATTED cLine.
             IF NUM-ENTRIES(cLine, ";") <> 5 THEN DO:
                ASSIGN BT-CODES.QueryErrors = "0000 - INVALID QUERY FILE HEADER"
                       BT-CODES.Code_Status = yes
                       BT-CODES.Protected   = yes.
                LEAVE GET-QUERY-FILE.
             END.
             ASSIGN cSource   = ENTRY(1, cLine, ";")
                    cAgencyNo = ENTRY(2, cLine, ";")
                    cStation  = ENTRY(3, cLine, ";")
                    cQueryExt = ENTRY(4, cLine, ";")
                    cnQueries = ENTRY(5, cLine, ";").
             nQueries = INTEGER(cnQueries) NO-ERROR.
               IF ERROR-STATUS:ERROR THEN nQueries = 0.
             iAgencyNo = INTEGER(cAgencyNo) NO-ERROR.
               IF ERROR-STATUS:ERROR THEN iAgencyNo = 0.
             ASSIGN BT-CODES.User_ID = cSource
                    BT-CODES.AgencyNo = iAgencyNo
                    BT-CODES.Stno = cStation
                    BT-CODES.NbrQueries = nQueries
                    BT-CODES.QueryExt = cQueryExt
                    BT-CODES.QueryLines = ""
                    BT-CODES.QueryErrors = ""
                    BT-CODES.QueryResults = ""
                    BT-CODES.QueryWarnings = ""
                    cQueries = ""
                    iQueries = 0.
             RUN CheckQueryHeader.
             IF RETURN-VALUE <> "" THEN DO:
                ASSIGN BT-CODES.Code_Status = yes
                       BT-CODES.Protected   = yes.
                INPUT STREAM I-STREAM CLOSE.
                LEAVE GET-QUERY-FILE.
             END.
          END.
          ELSE DO:
             IMPORT STREAM I-STREAM UNFORMATTED cLine.
             IF cLine = "" OR
                cLine BEGINS "END-QUERY" THEN LEAVE GET-QUERY-FILE.
             ASSIGN iQueries = iQueries + 1
                    cQueries = cQueries + chr(10) + cLine.
          END. 
       END.
       INPUT STREAM I-STREAM CLOSE.
       IF (iQueries > 0 AND iQueries = nQueries) THEN DO:
          ASSIGN BT-CODES.QueryLines = SUBSTR(cQueries,2).
          RUN CheckQueryDetails.
          IF RETURN-VALUE <> "" THEN DO:
             ASSIGN BT-CODES.Code_Status = yes
                    BT-CODES.Protected   = yes.
          END.
          ELSE DO:
             ASSIGN BT-CODES.QueryIDs = SUBSTR(BT-CODES.QueryIDs, 2)
                    BT-CODES.QueryParams = SUBSTR(BT-CODES.QueryParams, 2)
                    BT-CODES.QueryTables = SUBSTR(BT-CODES.QueryTables, 2)
                    BT-CODES.QueryExcludeFields = SUBSTR(BT-CODES.QueryExcludeFields, 2)
                    BT-CODES.QueryPrograms = SUBSTR(BT-CODES.QueryPrograms, 2).
          END.
       END.
       ELSE DO:
          IF BT-CODES.QueryErrors = "" THEN DO:
             ASSIGN BT-CODES.QueryErrors = "0001 - #QUERIES DIFFERENT FROM HEADER"
                    BT-CODES.Code_Status = yes
                    BT-CODES.Protected   = yes.
       
   END.
       END.
       
       RUN RunQuery.
       IF RETURN-VALUE = "" THEN DO:
          ASSIGN BT-CODES.Code_Status = yes
                 BT-CODES.Frn_Full = cResultsFile.
       END.
       ELSE DO:
          ASSIGN BT-CODES.Code_Status = yes
                 BT-CODES.Frn_Full = "(*) " + cResultsFile.
       END.
       MAIN-BRW:REFRESH().
   END.
   ASSIGN LL_Working = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RunQuery MAIN-FRAME 
PROCEDURE RunQuery :
/*------------------------------------------------------------------------------
 - To Get a lpFindData structure used in FILE-API.i:
    RUN FileFind IN hpFileApi ("d:\ims3\ims.r", OUTPUT lpFindData).
 - Then read information from the lpFileInfo structure:
    RUN FileInfo_LongName  IN hpFileApi(lpFindData, OUTPUT longname).
    RUN FileInfo_ShortName IN hpFileApi(lpFindData, OUTPUT shortname).
    RUN FileInfo_Size      IN hpFileApi(lpFindData, OUTPUT iFileSize).
    RUN FileInfo_LastWrite IN hpFileApi(lpFindData, OUTPUT chDate, OUTPUT chTime).
------------------------------------------------------------------------------*/
DEF VAR LL_Error AS LOG  NO-UNDO.
DEF VAR LL_MaxRows AS LOG NO-UNDO.
DEF VAR cError   AS CHAR NO-UNDO.
DEF VAR cInFile  AS CHAR NO-UNDO.
DEF VAR cSource  AS CHAR NO-UNDO.
DEF VAR cUser    AS CHAR NO-UNDO.
DEF VAR cFailMsg AS CHAR NO-UNDO.
DEF VAR cFileExt AS CHAR NO-UNDO.
DEF VAR cFileTag AS CHAR NO-UNDO.
DEF VAR cQueryID AS CHAR NO-UNDO.
DEF VAR Qno AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Error   = no    LL_MaxRows = no
          iXMLIndent = 2
          cFileExt   = (IF T-CODES.QueryExt = "" 
                           THEN cOutExt 
                           ELSE T-CODES.QueryExt)
          cFileTag   = ENTRY(1, T-CODES.Tbl_Name, ".") + "." + cFileExt
          cResultsFile = cOutDir + "\" + cFileTag.
          
   OUTPUT STREAM O-STREAM TO VALUE(cResultsFile).
   /* PUT STREAM O-STREAM UNFORMATTED '<!DOCTYPE doc SYSTEM "docxml.dtd">' SKIP. */
   PUT STREAM O-STREAM UNFORMATTED '<?xml version="1.0"?>' SKIP.
   PUT STREAM O-STREAM UNFORMATTED "<" + cFileTag + ">" SKIP.
   
   ASSIGN BT-CODES.ResultsFile = cResultsFile.
   
   IF BT-CODES.QueryErrors = "" THEN DO:
      PROCESS-REQUEST:
      DO Qno = 1 TO BT-CODES.NbrQueries:
         ASSIGN cQueryID   = ENTRY(Qno, BT-CODES.QueryIDs, "|")
                LC_Program = ENTRY(Qno, BT-CODES.QueryPrograms, "|").
         PUT STREAM O-STREAM UNFORMATTED "<QUERY-" + cQueryID + ">" SKIP.
         /* Run the Query Routine */
         RUN VALUE(LC_Program) (cQueryID,
                                ENTRY(Qno, BT-CODES.QueryParams, "|"),
                                ENTRY(Qno, BT-CODES.QueryTables, "|"),
                                ENTRY(Qno, BT-CODES.QueryExcludeFields, "|")
                               ).
         IF RETURN-VALUE <> "" THEN DO:
            IF RETURN-VALUE = "EXCEEDED-MAX-ROWS" THEN DO:
               LL_MaxRows = yes.
               BT-CODES.QueryWarnings = BT-CODES.QueryWarnings + "|" +
                                        "QUERY " + cQueryID + ":" + RETURN-VALUE.
            END.
            ELSE DO:
               PUT STREAM O-STREAM UNFORMATTED "</QUERY-" + cQueryID + ">" SKIP.
               ASSIGN cError = "E001 - RETURNED VALUE (" + RETURN-VALUE + ")"
               LL_Error = yes.
               LEAVE PROCESS-REQUEST.
            END.
         END.
         PUT STREAM O-STREAM UNFORMATTED "</QUERY-" + cQueryID + ">" SKIP.
      END.  /* PROCESS-REQUEST */
   
END.
   ELSE DO:
      ASSIGN LL_Error = yes
             cError = BT-CODES.QueryErrors.
   END.
   IF LL_Error THEN DO:
      ASSIGN iFailed = iFailed + 1
             BT-CODES.Protected = yes
             BT-CODES.QueryErrors = cError.
      PUT STREAM O-STREAM UNFORMATTED "<FAILED>" + cError + "</FAILED>" SKIP.
   END.
   ELSE DO:
      RUN CheckQueryUsage (LL_MaxRows).
      IF BT-CODES.QueryWarnings <> "" THEN
         BT-CODES.QueryWarnings = SUBSTR(BT-CODES.QueryWarnings, 2).
   END.
   PUT STREAM O-STREAM UNFORMATTED "</" + cFileTag + ">" SKIP.
   OUTPUT STREAM O-STREAM CLOSE.
   
   IF T-CODES.QueryExt = "" THEN DO:
      IF AVAILABLE EQUERY AND
         EQUERY.ResultExt <> "" AND
         EQUERY.ResultExt <> cOutExt THEN DO:
         LC_Work = REPLACE(cResultsFile, ("." + cOutExt) , ("." + EQUERY.ResultExt)).
         OS-RENAME VALUE(cResultsFile) VALUE(LC_Work).
         cResultsFile = LC_Work.
      END.
   END.
   IF no and NOT LL_Error THEN DO:
      RUN FileFind IN hpFileApi (cResultsFile, OUTPUT lpFindData).
      RUN FileInfo_Size IN hpFileApi(lpFindData, OUTPUT iFileSize).
      IF iFileSize < 32000 THEN DO:
         ASSIGN LC_Work = cResults:SCREEN-VALUE
                LL_Work = cResults:READ-FILE(cResultsFile) NO-ERROR.
         IF NOT ERROR-STATUS:ERROR THEN DO:
            ASSIGN BT-CODES.QueryResults = cResults:SCREEN-VALUE
                   cResults:SCREEN-VALUE = LC_Work
                   LC_Work = "".
         END.
      END.
      ELSE DO:
         ASSIGN BT-CODES.QueryResults = "NOTE: QUERY RRESULTS FILE IS TOO LARGE TO LOAD HERE".
      END.
   END.
   ASSIGN iProcessed = iProcessed + 1
          iNewQueries = iNewQueries - 1
          cInFile = cInDir + "\" + BT-CODES.Tbl_Name.
   DISPLAY iNewQueries iProcessed iFailed WITH FRAME MAIN-FRAME.
   OS-DELETE VALUE(cInFile).
   IF LL_Error THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveQueries MAIN-FRAME 
PROCEDURE SaveQueries :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName AS CHAR NO-UNDO.
DEF VAR cDelim AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = {&SAVE-QUERY} 
          LL_Work = no
          cDelim = chr(9).
   MESSAGE "This will APPEND the Already Processed Queries" SKIP
           "to the File:" cFileName SKIP(1)
           "And it will Clean the Queries List." SKIP(1)
           " Sure you want to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Quitting without Saving Queries..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   OUTPUT STREAM O-STREAM TO VALUE(cFileName) APPEND NO-ECHO.
   ASSIGN cMsg1:SCREEN-VALUE = "Exporting Processed Queries, Please wait..."
          LI_Work = 0.

   EXPORT STREAM O-STREAM DELIMITER ";" 
          "Date / Time"
          "Query FileName"
          "Source / Query ID"
          "Results FileName"
          "Done?"
          "Failed?"
          "Reason of Failure".

   FOR EACH T-CODES:
       EXPORT STREAM O-STREAM DELIMITER ";" 
              T-CODES.Code
              T-CODES.Tbl_Name
              T-CODES.Eng_Full
              T-CODES.Frn_Full
              T-CODES.Code_Status
              T-CODES.Protected
              T-CODES.WordIndex WHEN T-CODES.Protected = yes
              .
       LI_Work = LI_Work + 1.
   END.
   OUTPUT STREAM O-STREAM CLOSE.
   cMsg1:SCREEN-VALUE = "Cleaning Queries, Please wait...".
   CLOSE QUERY MAIN-BRW.
   FOR EACH T-CODES:
       DELETE T-CODES.
   END.
   LL_Saved = yes.
   cMsg1:SCREEN-VALUE = TRIM(STRING(LI_Work, ">>>,>>")) + " Queries were Appended to " +
                        {&SAVE-QUERY}.

   RUN OpenQuery.
APPLY "ENTRY" TO MAIN-BRW.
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
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "RUN", OUTPUT LL_Work).
   IF no and NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "CAN-STOP", OUTPUT LL_CanStop).
   
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_CCCur = SYSENV.Budget_Cur.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_CCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LC_CCDesc  = CURRENCY.Cur_Desc
          LC_CCShort = CURRENCY.Cur_Short
          LI_CCDec   = CURRENCY.Nbr_Dec.

   /*** COMPANY SPECIFIC SETTINGS
   CASE GC_CoDir:
        WHEN "SNA"  THEN iCur = 3.
        WHEN "NISR" THEN iCur = 3.
               OTHERWISE iCur = 3.
   END CASE.
   ***/
   ASSIGN T-CODES.Tbl_Name:READ-ONLY IN BROWSE MAIN-BRW = yes
          cStarted = STRING(TODAY,"99/99/9999") + " - " + STRING(TIME, "HH:MM:SS")
          cHeader =  "   RQM - Remote Query Manager  ver. 1.0 " + chr(10) + " " + chr(169) + " 2001, Data Quest sal. All rights reserved."
          cHeader:TOOLTIP = chr(169) + " 2001, Data Quest sal. All rights reserved."
          dStarted = TODAY
          iStarted = TIME
          LL_IsRunning = no
          LL_Saved = yes.
   ETIME(yes).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetQueryFields MAIN-FRAME 
PROCEDURE SetQueryFields :
/*------------------------------------------------------------------------------
  List Structure:
  Table-1:Field-1,Field-2,...,Field-n|...|Table-1:Field-1,Field-2,...,Field-n|
  with LOCALVAR:Field-1,Field-2,...
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pQueryID     AS CHAR NO-UNDO.
DEF INPUT PARAMETER cQueryFields AS CHAR NO-UNDO.

DEF VAR cTableName   AS CHAR NO-UNDO.
DEF VAR cTableFields AS CHAR NO-UNDO.
DEF VAR cFieldName   AS CHAR NO-UNDO.
DEF VAR cLocalFields AS CHAR NO-UNDO.
DEF VAR cFieldsPos   AS CHAR NO-UNDO.

DEF VAR nTables  AS INT NO-UNDO.
DEF VAR nFields  AS INT NO-UNDO.
DEF VAR iPos     AS INT NO-UNDO.
DEF VAR i        AS INT NO-UNDO.
DEF VAR j        AS INT NO-UNDO.
 DO WITH FRAME MAIN-FRAME:
   ASSIGN cLocalFields = ""
          nTables = NUM-ENTRIES(cQueryFields, "|").
   IF nTables = 0 THEN RETURN "NO-QUERY-FIELDS".
   DO i = 1 TO nTables:
      ASSIGN cTableFields = ENTRY(i, cQueryFields, "|")
             cFieldsPos   = "".
      IF NUM-ENTRIES(cTableFields, ":") <> 2 THEN
         RETURN ("BAD-QRY" + TRIM(STRING(i)) + "-LIST").
      ASSIGN cTableName   = ENTRY(1, cTableFields, ":")
             cTableFields = ENTRY(2, cTableFields, ":")
             nFields      = NUM-ENTRIES(cTableFields).
      IF cTableName <> "LOCALVAR" THEN DO:
         FIND T-TABLES WHERE T-TABLES.Tbl_Name = cTableName NO-LOCK NO-ERROR.
           IF NOT AVAILABLE T-TABLES THEN 
              RETURN ("TBL-" + cTableName + "-NOT-IN-SCHEMA").
      END.
      ELSE DO:
         iPos = 0.
      END.
      IF nFields = 0 THEN RETURN ("EMPTY-QRY" + TRIM(STRING(i)) + "-" + cTableName).
      IF cTableName <> "LOCALVAR" AND
         nFields = 1 AND cTableFields = "*" THEN DO:
         ASSIGN cTableFields = T-TABLES.Units
                nFields = NUM-ENTRIES(cTableFields).
      END.
      LC_Work = "".
      DO j = 1 TO nFields:
         cFieldName = ENTRY(j, cTableFields).
         IF NUM-ENTRIES(cFieldName, ".") > 1 THEN DO:
            IF ENTRY(1, cFieldName, ".") = cTableName THEN DO:
               cFieldName = ENTRY(2, cFieldName, ".").
               ENTRY(j, cTableFields) = cFieldName.
            END.
            ELSE DO:
               RETURN ("TBL-" + cTableName + "-BAD-FIELD:" + cFieldName).
            END.
         END.
         IF cTableName <> "LOCALVAR" THEN DO:
            iPos = LOOKUP(cFieldName, T-TABLES.Units).
            IF iPos = 0 THEN RETURN ("TBL-" + cTableName + "-FIELD:" + cFieldName + "-NOT-FOUND").
         END.
         ELSE DO:
            ASSIGN cLocalFields = cLocalFields + "," + cFieldName
                   iPos = iPos + 1.
         END.
         cFieldsPos = cFieldsPos + "," + TRIM(STRING(iPos)).
      END.
      IF cFieldsPos <> "" THEN DO:
         CREATE Q-TABLES.
         ASSIGN Q-TABLES.Tbl_Name    = pQueryID + "-" + cTableName
                Q-TABLES.NbrFields   = nFields
                Q-TABLES.FieldsSent  = 0
                Q-TABLES.RecordsSent = 0
                Q-TABLES.MainTable   = (i = 1)
                Q-TABLES.MaxRows     = (IF i = 1 AND AVAILABLE EQUERY
                                          THEN EQUERY.MaxRecs 
                                          ELSE 0)
                Q-TABLES.TableFields = cTableFields
                Q-TABLES.FieldsPos   = SUBSTR(cFieldsPos, 2)
                Q-TABLES.FieldsUsed  = SUBSTR(cFieldsPos, 2).

              /* OLD CODE Kept for Reference until New Version Running
                Q-TABLES.Code_Len = nFields
                Q-TABLES.Full_Len = 0    /* Total #Fields Sent */
                Q-TABLES.Short_Len = 0   /* Total #Records Sent */
                Q-TABLES.Modifiable = (i = 1)   /* First Main Table */
                Q-TABLES.User_Level = (IF i = 1 AND AVAILABLE EQUERY
                                          THEN EQUERY.MaxRecs 
                                          ELSE 0)
                Q-TABLES.Units    = cTableFields
                Q-TABLES.Users    = SUBSTR(cFieldsPos, 2).
                Q-TABLES.Tbl_Desc = SUBSTR(cFieldsPos, 2).
              */
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


