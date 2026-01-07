&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-AGENCY FOR AGENCY.
DEFINE BUFFER B-PERSONS FOR PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: 
  Description: Dialog Box Template
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      "DOUBLES"
&SCOPED-DEFINE UpToPIN   20000
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.
DEF VAR iRecID AS RECID NO-UNDO.

DEF VAR iNbrAgencies AS INT NO-UNDO.
DEF VAR iFirstAgencyNo AS INT NO-UNDO.
DEF VAR iUpToPIN AS INT INIT 0 NO-UNDO.
DEF VAR iAgencyNo AS INT NO-UNDO.
DEF VAR cFilter AS CHAR NO-UNDO.
DEF VAR iXLSNRec     AS INT  NO-UNDO.
DEF VAR LL_EOF AS LOG NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.

DEF VAR cFileName           AS CHAR  NO-UNDO.
DEF VAR cPrintDump AS CHAR NO-UNDO.
DEF VAR iXNRec              AS INT   NO-UNDO.
DEF VAR iPersons            AS INT   NO-UNDO.
DEF VAR nMaxLetters AS INT INIT 100 NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.

/* DEFINE TEMP-TABLES HERE */

DEF NEW SHARED TEMP-TABLE T-PRINT NO-UNDO
    FIELD PIN LIKE PERSONS.PIN
    FIELD AgencyNo LIKE POLCOM.AgencyNo
    INDEX T-PRAGC AS UNIQUE AgencyNo PIN
    INDEX T-PRPIN PIN AgencyNo.

DEF BUFFER BT-PRINT FOR T-PRINT.

DEF TEMP-TABLE T-FILES NO-UNDO
    FIELD AgencyNo LIKE POLCOM.AgencyNo
    FIELD Extension AS CHAR
    FIELD xlsFileName AS CHAR
    FIELD nRecords AS INT
    FIELD UpToPIN AS INT
    INDEX T-FILES AS PRIMARY AgencyNo Extension xlsFileName
    INDEX T-AGC UpToPIN AgencyNo.

DEF NEW SHARED TEMP-TABLE T-PIN NO-UNDO
    FIELD Pin AS INT 
    FIELD Printed AS LOG
    FIELD DatePrinted AS DATE FORMAT "99/99/9999"
    FIELD GivenTo AS CHAR
    INDEX T-PRINTED Printed PIN.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME AGC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PRINT PERSONS BT-PRINT T-FILES B-AGENCY ~
AGENCY

/* Definitions for BROWSE AGC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-AGC-BRW T-PRINT.PIN PERSONS.Gender (IF INDEX("MF", PERSONS.Gender) > 0 THEN (PERSONS.FirstName + " " + MAX(PERSONS.Father + " ", "") + PERSONS.Family) ELSE PERSONS.FirstName)   
&Scoped-define ENABLED-FIELDS-IN-QUERY-AGC-BRW   
&Scoped-define SELF-NAME AGC-BRW
&Scoped-define QUERY-STRING-AGC-BRW FOR EACH T-PRINT WHERE T-PRINT.AgencyNo = AGENCY.AgencyNo NO-LOCK          EACH PERSONS WHERE PERSONS.PIN = T-PRINT.PIN NO-LOCK
&Scoped-define OPEN-QUERY-AGC-BRW OPEN QUERY {&SELF-NAME}      FOR EACH T-PRINT WHERE T-PRINT.AgencyNo = AGENCY.AgencyNo NO-LOCK          EACH PERSONS WHERE PERSONS.PIN = T-PRINT.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-AGC-BRW T-PRINT PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-AGC-BRW T-PRINT
&Scoped-define SECOND-TABLE-IN-QUERY-AGC-BRW PERSONS


/* Definitions for BROWSE AGC1-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-AGC1-BRW BT-PRINT.AgencyNo   
&Scoped-define ENABLED-FIELDS-IN-QUERY-AGC1-BRW   
&Scoped-define SELF-NAME AGC1-BRW
&Scoped-define QUERY-STRING-AGC1-BRW FOR EACH BT-PRINT WHERE BT-PRINT.PIN = T-PRINT.PIN NO-LOCK
&Scoped-define OPEN-QUERY-AGC1-BRW OPEN QUERY {&SELF-NAME}      FOR EACH BT-PRINT WHERE BT-PRINT.PIN = T-PRINT.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-AGC1-BRW BT-PRINT
&Scoped-define FIRST-TABLE-IN-QUERY-AGC1-BRW BT-PRINT


/* Definitions for BROWSE FILE-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-FILE-BRW T-FILES.AgencyNo B-AGENCY.AgencyName T-FILES.xlsFileName T-FILES.nRecords (IF T-FILES.UpToPIN = 0 THEN "End of File" ELSE STRING(T-FILES.UpToPIN,"99999999"))   
&Scoped-define ENABLED-FIELDS-IN-QUERY-FILE-BRW   
&Scoped-define SELF-NAME FILE-BRW
&Scoped-define QUERY-STRING-FILE-BRW FOR EACH T-FILES NO-LOCK, ~
                EACH B-AGENCY WHERE B-AGENCY.AgencyNo = T-FILES.AgencyNo NO-LOCK
&Scoped-define OPEN-QUERY-FILE-BRW OPEN QUERY {&SELF-NAME}      FOR EACH T-FILES NO-LOCK, ~
                EACH B-AGENCY WHERE B-AGENCY.AgencyNo = T-FILES.AgencyNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-FILE-BRW T-FILES B-AGENCY
&Scoped-define FIRST-TABLE-IN-QUERY-FILE-BRW T-FILES
&Scoped-define SECOND-TABLE-IN-QUERY-FILE-BRW B-AGENCY


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW AGENCY.AgencyNo AGENCY.AgencyName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH AGENCY ~
      WHERE AGENCY.AgencyNo < 101 NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH AGENCY ~
      WHERE AGENCY.AgencyNo < 101 NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW AGENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW AGENCY


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Letters LL_All B_Help B_Done Bn_Prepare ~
MAIN-BRW AGC-BRW AGC1-BRW cNotes FILE-BRW 
&Scoped-Define DISPLAYED-OBJECTS LL_All cNotes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 cMsg1 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-AGC-BRW 
       MENU-ITEM m_Count        LABEL "Count"         
       RULE
       MENU-ITEM m_SetMaxLetters LABEL "Set Maximum #Letters per File".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Prepare 
     LABEL "Prepare for Printing..." 
     SIZE 23.4 BY 1.14
     FONT 4.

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

DEFINE BUTTON B_Letters 
     IMAGE-UP FILE "icons/ipms.ico":U NO-FOCUS FLAT-BUTTON
     LABEL "Letters" 
     SIZE 3.8 BY 1 TOOLTIP "Print 100 Letters"
     BGCOLOR 8 .

DEFINE BUTTON B_Open 
     IMAGE-UP FILE "icons/view_u.bmp":U
     IMAGE-DOWN FILE "icons/view_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/view_h.bmp":U
     LABEL "Open" 
     SIZE 5.6 BY 1.24 TOOLTIP "Open Selected File"
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Send to Excel"
     BGCOLOR 8 .

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 69.6 BY 3.57 TOOLTIP "Note"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 30 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 78.6 BY 1.43.

DEFINE RECTANGLE RECT-146
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 5.2 BY .81
     BGCOLOR 14 FGCOLOR 0 .

DEFINE RECTANGLE RECT-147
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 5.2 BY .81
     BGCOLOR 11 FGCOLOR 0 .

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  
     SIZE 5.2 BY .81
     BGCOLOR 15 FGCOLOR 0 .

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.8 BY 3.95.

DEFINE VARIABLE LL_All AS LOGICAL INITIAL no 
     LABEL "All Agencies" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.2 BY .81 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY AGC-BRW FOR 
      T-PRINT, 
      PERSONS SCROLLING.

DEFINE QUERY AGC1-BRW FOR 
      BT-PRINT SCROLLING.

DEFINE QUERY FILE-BRW FOR 
      T-FILES, 
      B-AGENCY SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      AGENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE AGC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS AGC-BRW MAIN-FRAME _FREEFORM
  QUERY AGC-BRW NO-LOCK DISPLAY
      T-PRINT.PIN FORMAT ">>>>>>>9"
      PERSONS.Gender FORMAT "X(1)" COLUMN-LABEL "G"
      (IF INDEX("MF", PERSONS.Gender) > 0
          THEN (PERSONS.FirstName + " " + MAX(PERSONS.Father + " ", "") + PERSONS.Family)
          ELSE PERSONS.FirstName) FORMAT "X(50)" COLUMN-LABEL "Person's Full Name"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 69.2 BY 9.91
         FGCOLOR 9 FONT 4 EXPANDABLE.

DEFINE BROWSE AGC1-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS AGC1-BRW MAIN-FRAME _FREEFORM
  QUERY AGC1-BRW NO-LOCK DISPLAY
      BT-PRINT.AgencyNo FORMAT "999" COLUMN-LABEL "Agc"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 9.2 BY 9.91
         FGCOLOR 12 FONT 4 EXPANDABLE.

DEFINE BROWSE FILE-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FILE-BRW MAIN-FRAME _FREEFORM
  QUERY FILE-BRW NO-LOCK DISPLAY
      T-FILES.AgencyNo FORMAT "999" COLUMN-LABEL "Agc"
      B-AGENCY.AgencyName FORMAT "X(23)" COLUMN-LABEL "Agency Name" 
      T-FILES.xlsFileName FORMAT "X(50)" COLUMN-LABEL "File Name"
      T-FILES.nRecords FORMAT ">,>>>,>>9" COLUMN-LABEL "#Cases"
      (IF T-FILES.UpToPIN = 0
          THEN "End of File"
          ELSE STRING(T-FILES.UpToPIN,"99999999"))  FORMAT "X(11)" COLUMN-LABEL "Up To PIN"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 107.6 BY 7.48
         BGCOLOR 8 FGCOLOR 1 FONT 4
         TITLE BGCOLOR 8 FGCOLOR 1 "Generated Files" EXPANDABLE.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      AGENCY.AgencyNo COLUMN-LABEL "No" FORMAT "999":U WIDTH 4
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 2
      AGENCY.AgencyName COLUMN-LABEL "Agency Name (*)" FORMAT "X(50)":U
            WIDTH 19.4 LABEL-FGCOLOR 15 LABEL-BGCOLOR 2
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 28.6 BY 10.71
         FGCOLOR 1  EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Letters AT ROW 1.33 COL 67.8 NO-TAB-STOP 
     LL_All AT ROW 1.1 COL 2.6
     B_Print AT ROW 1.24 COL 92
     B_Help AT ROW 1.24 COL 98
     B_Done AT ROW 1.24 COL 104
     Bn_Prepare AT ROW 1.29 COL 32.4
     MAIN-BRW AT ROW 2 COL 2.4
     AGC-BRW AT ROW 2.81 COL 31.4
     AGC1-BRW AT ROW 2.81 COL 101
     B_Open AT ROW 12.95 COL 104
     cNotes AT ROW 13.05 COL 34 NO-LABEL NO-TAB-STOP 
     FILE-BRW AT ROW 16.95 COL 2.4
     cMsg1 AT ROW 16 COL 1.4 COLON-ALIGNED NO-LABEL
     RECT-146 AT ROW 13.95 COL 6
     RECT-149 AT ROW 12.86 COL 2.4
     RECT-145 AT ROW 1.14 COL 31.6
     RECT-147 AT ROW 14.86 COL 6
     RECT-148 AT ROW 13.05 COL 6
     "Not Completely Printed" VIEW-AS TEXT
          SIZE 22 BY .62 AT ROW 14.1 COL 11.8
     "Completely Printed" VIEW-AS TEXT
          SIZE 18.2 BY .62 AT ROW 14.95 COL 11.8
     "Not Yet Printed" VIEW-AS TEXT
          SIZE 15.4 BY .62 AT ROW 13.14 COL 11.8
     "(*)" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 12.95 COL 3
     SPACE(105.99) SKIP(11.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Printing Doubles List by Agency".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-AGENCY B "?" ? ims AGENCY
      TABLE: B-PERSONS B "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Bn_Prepare MAIN-FRAME */
/* BROWSE-TAB AGC-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB AGC1-BRW AGC-BRW MAIN-FRAME */
/* BROWSE-TAB FILE-BRW cNotes MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       AGC-BRW:POPUP-MENU IN FRAME MAIN-FRAME             = MENU POPUP-MENU-AGC-BRW:HANDLE.

/* SETTINGS FOR BUTTON B_Open IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       cNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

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

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE AGC-BRW
/* Query rebuild information for BROWSE AGC-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
     FOR EACH T-PRINT WHERE T-PRINT.AgencyNo = AGENCY.AgencyNo NO-LOCK
         EACH PERSONS WHERE PERSONS.PIN = T-PRINT.PIN NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Query            is NOT OPENED
*/  /* BROWSE AGC-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE AGC1-BRW
/* Query rebuild information for BROWSE AGC1-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
     FOR EACH BT-PRINT WHERE BT-PRINT.PIN = T-PRINT.PIN NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Query            is NOT OPENED
*/  /* BROWSE AGC1-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FILE-BRW
/* Query rebuild information for BROWSE FILE-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
     FOR EACH T-FILES NO-LOCK,
         EACH B-AGENCY WHERE B-AGENCY.AgencyNo = T-FILES.AgencyNo NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Query            is NOT OPENED
*/  /* BROWSE FILE-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.AGENCY"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "AGENCY.AgencyNo < 101"
     _FldNameList[1]   > ims.AGENCY.AgencyNo
"AGENCY.AgencyNo" "No" ? "integer" ? ? ? 2 15 ? no ? no no "4" yes no no "U" "" ""
     _FldNameList[2]   > ims.AGENCY.AgencyName
"AGENCY.AgencyName" "Agency Name (*)" ? "character" ? ? ? 2 15 ? no ? no no "19.4" yes no no "U" "" ""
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Printing Doubles List by Agency */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AGC-BRW
&Scoped-define SELF-NAME AGC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGC-BRW MAIN-FRAME
ON ENTRY OF AGC-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGC-BRW MAIN-FRAME
ON VALUE-CHANGED OF AGC-BRW IN FRAME MAIN-FRAME
DO:
  B_Open:SENSITIVE = NO.
  IF AVAILABLE T-PRINT THEN DO:
     OPEN QUERY AGC1-BRW
          FOR EACH BT-PRINT WHERE BT-PRINT.PIN = T-PRINT.PIN NO-LOCK.
  END.
  ELSE DO:
     CLOSE QUERY AGC1-BRW.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AGC1-BRW
&Scoped-define SELF-NAME AGC1-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGC1-BRW MAIN-FRAME
ON ENTRY OF AGC1-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGC1-BRW MAIN-FRAME
ON ROW-DISPLAY OF AGC1-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE BT-PRINT THEN DO:
     IF BT-PRINT.AgencyNo <> AGENCY.AgencyNo THEN DO:
        ASSIGN BT-PRINT.AgencyNo:BGCOLOR IN BROWSE AGC1-BRW = 12
               BT-PRINT.AgencyNo:FGCOLOR IN BROWSE AGC1-BRW = 15.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AGC1-BRW MAIN-FRAME
ON VALUE-CHANGED OF AGC1-BRW IN FRAME MAIN-FRAME
DO:
  B_Open:SENSITIVE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Prepare
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Prepare MAIN-FRAME
ON CHOOSE OF Bn_Prepare IN FRAME MAIN-FRAME /* Prepare for Printing... */
DO:
   RUN GeneratePrintFile.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF CAN-FIND(FIRST T-FILES NO-LOCK) THEN DO:
      OUTPUT TO "c:\ims\Doubles-PrintFiles.txt".
      FOR EACH T-FILES NO-LOCK:
          EXPORT T-FILES.
      END.
      OUTPUT CLOSE.
   END.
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


&Scoped-define SELF-NAME B_Letters
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Letters MAIN-FRAME
ON CHOOSE OF B_Letters IN FRAME MAIN-FRAME /* Letters */
DO:
   RUN PrintLetters.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Open MAIN-FRAME
ON CHOOSE OF B_Open IN FRAME MAIN-FRAME /* Open */
DO:
   RUN winapi\OpenDocument.p (T-FILES.xlsFileName).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   LL_All:SENSITIVE = NO.
   IF LL_All THEN DO:
      RUN ExportToExcel.
   END.
   ELSE DO:
      RUN AgencyToExcel.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FILE-BRW
&Scoped-define SELF-NAME FILE-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FILE-BRW MAIN-FRAME
ON ENTRY OF FILE-BRW IN FRAME MAIN-FRAME /* Generated Files */
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FILE-BRW MAIN-FRAME
ON ROW-DISPLAY OF FILE-BRW IN FRAME MAIN-FRAME /* Generated Files */
DO:
   IF AVAILABLE T-FILES THEN DO:
      IF T-FILES.AgencyNo = AGENCY.AgencyNo THEN DO:
         ASSIGN T-FILES.AgencyNo:BGCOLOR IN BROWSE FILE-BRW = 14
                B-AGENCY.AgencyName:BGCOLOR IN BROWSE FILE-BRW = 14
                T-FILES.xlsFileName:BGCOLOR IN BROWSE FILE-BRW = 14.
      END.
      IF T-FILES.UpToPIN = 0 THEN DO:
         T-FILES.nRecords:BGCOLOR IN BROWSE FILE-BRW = 11.
      END.
      ELSE DO:
         T-FILES.nRecords:BGCOLOR IN BROWSE FILE-BRW = 15.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FILE-BRW MAIN-FRAME
ON VALUE-CHANGED OF FILE-BRW IN FRAME MAIN-FRAME /* Generated Files */
DO:
  IF AVAILABLE T-FILES THEN DO:
     B_Open:SENSITIVE = YES.
  END.
  ELSE DO:
     B_Open:SENSITIVE = NO.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_All
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_All MAIN-FRAME
ON VALUE-CHANGED OF LL_All IN FRAME MAIN-FRAME /* All Agencies */
DO:
   ASSIGN LL_All.
   RUN SetNotes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ROW-DISPLAY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  IF AVAILABLE AGENCY THEN DO:
     IF CAN-FIND (T-FILES WHERE T-FILES.UpToPIN = 0
                            AND T-FILES.AgencyNo = AGENCY.AgencyNo NO-LOCK) THEN DO:
        ASSIGN AGENCY.AgencyNo:BGCOLOR IN BROWSE MAIN-BRW = 11
               AGENCY.AgencyName:BGCOLOR IN BROWSE MAIN-BRW = 11.
     END.
     ELSE DO:
         IF CAN-FIND (FIRST T-FILES WHERE T-FILES.AgencyNo = AGENCY.AgencyNo NO-LOCK) THEN DO:
            ASSIGN AGENCY.AgencyNo:BGCOLOR IN BROWSE MAIN-BRW = 14
                   AGENCY.AgencyName:BGCOLOR IN BROWSE MAIN-BRW = 14.
         END.
     END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   B_Open:SENSITIVE = NO.
   IF AVAILABLE AGENCY THEN DO:
      ASSIGN B_Print:SENSITIVE = LL_All OR 
              CAN-FIND(FIRST T-PRINT WHERE T-PRINT.AgencyNo = AGENCY.AgencyNo NO-LOCK)
             iAgencyNo = AGENCY.AgencyNo.
      OPEN QUERY AGC-BRW
           FOR EACH T-PRINT WHERE T-PRINT.AgencyNo = AGENCY.AgencyNo NO-LOCK,
               EACH PERSONS WHERE PERSONS.PIN = T-PRINT.PIN NO-LOCK.
      IF CAN-FIND (FIRST T-FILES NO-LOCK) THEN DO:
         FILE-BRW:REFRESH().
      END.
      APPLY "VALUE-CHANGED" TO AGC-BRW.
   END.
   ELSE DO:
      ASSIGN B_Print:SENSITIVE = NO
          iAgencyNo = -1.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Count
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Count MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_Count /* Count */
DO:
   DEF VAR iNbr AS INT INIT 0 NO-UNDO.
   FOR EACH BT-PRINT WHERE BT-PRINT.AgencyNo = AGENCY.AgencyNo NO-LOCK:
       iNbr = iNbr + 1.
   END.
   MESSAGE iNbr "Cases found in Agency:" AGENCY.AgencyName SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_SetMaxLetters
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_SetMaxLetters MAIN-FRAME
ON CHOOSE OF MENU-ITEM m_SetMaxLetters /* Set Maximum #Letters per File */
DO:
  RUN SetMaxLetters.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AGC-BRW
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
   IF iNbrAgencies = 1 THEN DO:
      ASSIGN LL_All = YES
             LL_All:SENSITIVE = NO.
      HIDE LL_All B_Letters Bn_Prepare AGC-BRW AGC1-BRW IN FRAME MAIN-FRAME.
   END.
   APPLY "ENTRY" TO MAIN-BRW.
   RUN SetNotes.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AgencyToExcel MAIN-FRAME 
PROCEDURE AgencyToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_DOB    AS CHAR NO-UNDO.
DEF VAR nEntries AS INT NO-UNDO.
DEF VAR iDouble AS INT NO-UNDO.
DEF VAR cProf AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.

ASSIGN cFileName   = GC_Dir + "DoublesList.txt"
       cSheetsList = cFileName
       iXNRec      = 0
       iPersons = 0
       iUpToPIN = 0
       LL_EOF = YES.
OUTPUT STREAM X-STREAM TO VALUE(cFileName).

FIND LAST T-FILES WHERE T-FILES.AgencyNo = iAgencyNo 
                    AND T-FILES.Extension = "xls" NO-LOCK NO-ERROR.
IF AVAILABLE T-FILES THEN DO:
   iUpToPIN = T-FILES.UpToPIN.
END.
FOR EACH T-PRINT WHERE T-PRINT.AgencyNo = iAgencyNo
                   AND T-PRINT.PIN > iUpToPIN NO-LOCK,
    EACH PERSONS WHERE PERSONS.PIN = T-PRINT.PIN NO-LOCK:
    ASSIGN LC_DOB = (IF PERSONS.DOB_Day > 0 THEN STRING(PERSONS.DOB_Day, "99") + "/" ELSE "") +
                    (IF PERSONS.DOB_Month > 0 THEN STRING(PERSONS.DOB_Month, "99") + "/" ELSE "") +
                    (IF PERSONS.DOB_Year > 0 THEN STRING(PERSONS.DOB_Year, "9999") ELSE "").
    IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
       RUN lib\GetProf.p (PERSONS.Prof_Code, NO, OUTPUT cProf).
    END.
    ELSE DO:
       RUN lib\GetFull.p ("Activity", PERSONS.BA_Code, "0", NO, OUTPUT cProf).
    END.
    cProf = ENTRY(1, cProf).
    EXPORT STREAM X-STREAM DELIMITER ","
        PERSONS.PIN
        ""
        PERSONS.Gender
        PERSONS.Per_Title
        PERSONS.FirstName
        PERSONS.Father
        PERSONS.Family
        PERSONS.Maiden
        " " + LC_DOB
        cProf.
    ASSIGN iXnRec = iXnRec + 1
           iPersons = iPersons + 1
           iUpToPIN = PERSONS.PIN.
    FIND DOUBLES WHERE DOUBLES.PIN = T-PRINT.PIN NO-LOCK NO-ERROR.
    IF AVAILABLE DOUBLES THEN DO:
       nEntries = NUM-ENTRIES(DOUBLES.DuplicateList).
       IF nEntries > 0 THEN DO:
          DO i = 1 TO nEntries:
              iDouble = INTEGER(ENTRY(i, DOUBLES.DuplicateList)).
              IF NOT CAN-FIND (BT-PRINT WHERE BT-PRINT.AgencyNo = iAgencyNo
                                          AND BT-PRINT.PIN = iDouble NO-LOCK) THEN NEXT.
              FIND B-PERSONS WHERE B-PERSONS.PIN = iDouble NO-LOCK NO-ERROR.
              IF AVAILABLE B-PERSONS THEN DO:
                  ASSIGN LC_DOB = (IF B-PERSONS.DOB_Day > 0 THEN STRING(B-PERSONS.DOB_Day, "99") + "/" ELSE "") +
                                  (IF B-PERSONS.DOB_Month > 0 THEN STRING(B-PERSONS.DOB_Month, "99") + "/" ELSE "") +
                                  (IF B-PERSONS.DOB_Year > 0 THEN STRING(B-PERSONS.DOB_Year, "9999") ELSE "").
                  IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
                     RUN lib\GetProf.p (PERSONS.Prof_Code, NO, OUTPUT cProf).
                  END.
                  ELSE DO:
                     RUN lib\GetFull.p ("Activity", PERSONS.BA_Code, "0", NO, OUTPUT cProf).
                  END.
                  cProf = ENTRY(1, cProf).
                  EXPORT STREAM X-STREAM DELIMITER ","
                      "" /* DOUBLES.PIN */
                      iDouble
                      B-PERSONS.Gender
                      B-PERSONS.Per_Title
                      B-PERSONS.FirstName
                      B-PERSONS.Father
                      B-PERSONS.Family
                      B-PERSONS.Maiden
                      " " + LC_DOB
                      cProf.
                  ASSIGN iXnRec = iXnRec + 1.           
              END.
          END.
       END.
    END.
         
    EXPORT STREAM X-STREAM DELIMITER ","
        "".
    ASSIGN iXnRec = iXnRec + 1.
    IF iXnRec > {&UpToPIN} THEN DO:
        LL_EOF = NO.
        MESSAGE "Only" STRING(iPersons, ">>>,>>9") "Cases were Exported!" SKIP(1)
            VIEW-AS ALERT-BOX.
       LEAVE.
    END.
END.
OUTPUT STREAM X-STREAM CLOSE.
IF LL_EOF THEN DO:
   iUpToPIN = 0.
END.
ASSIGN cFilter = "Agency: " + STRING(iAgencyNo,"999") + " - " +
                 REPLACE(AGENCY.AgencyName, ",", " ") + 
                 " Up to: " + (IF iUpToPIN = 0 THEN "End of File" ELSE ("PIN: " + TRIM(STRING(iUpToPIN))))
    cFileName = GC_Dir + "DoublesListHdr.txt".
OUTPUT STREAM X-STREAM TO VALUE(cFileName).
EXPORT STREAM X-STREAM DELIMITER ","
     CAPS(GC_CoName)
     GC_UserID
     "Date: " + STRING(TODAY,"99/99/9999")
     "Time: " + STRING(TIME, "HH:MM")
     iXnRec.
EXPORT STREAM X-STREAM DELIMITER ","
     cFilter.
OUTPUT STREAM X-STREAM CLOSE.
ASSIGN cSheetsList    = GC_Dir + "DoublesListHdr.txt" + "," + cSheetsList
       cDestSheetCol  = ","
       cXLSNRec       = "2," + TRIM(STRING(iXnRec, ">>>>>9"))
       hXLSParentHndl = FRAME MAIN-Frame:HANDLE.
SESSION:SET-WAIT-STATE ("").

IF iXnRec > 0 THEN DO:
    RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
    ASSIGN cOrgXLS         = GetProgram ("UTIL\Excel\DoublesList.xls", GL_Develop)
           cXLSFile        = GC_Dir + "DoublesList-" +
                             (IF LL_All THEN "ALL-" ELSE STRING(iAgencyNo,"999") + "-") +
                             (IF iUpToPIN > 0 
                                 THEN (STRING(iUpToPIN,"99999999"))
                                 ELSE "EOF") + ".xls"
           cXLSCaption     = "Doubles List : " + STRING(TODAY, "99/99/9999")
           iXLSSetupSheet  = 3
           iHideSheetsFrom = 2
           lXLSDelFiles    = NO.
    CREATE T-FILES.
    ASSIGN T-FILES.AgencyNo = (IF LL_All THEN iFirstAgencyNo ELSE iAgencyNo)
        T-FILES.Extension = "xls"
        T-FILES.xlsFileName = cXLSFile
        T-FILES.nRecords    = iPersons
        T-FILES.UpToPIN = iUpToPIN
        iRecID = RECID(T-FILES).
    RUN CreateExcel.
    ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-Frame:PARENT.
    IF iUpToPIN > 0 THEN DO:
       MESSAGE "File was Partially Extracted due to Excel Limitations!" SKIP(1)
               "You must Print Again Until the Whole File is Exported." SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
    END.
    OPEN QUERY FILE-BRW
           FOR EACH T-FILES NO-LOCK,
               EACH B-AGENCY WHERE B-AGENCY.AgencyNo = T-FILES.AgencyNo NO-LOCK.
    REPOSITION FILE-BRW TO RECID iRecID.
    MAIN-BRW:REFRESH().
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePrintRecords MAIN-FRAME 
PROCEDURE CreatePrintRecords :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iPIN AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH POLCOM WHERE POLCOM.PIN = iPIN NO-LOCK:
       IF NOT CAN-FIND(T-PRINT WHERE T-PRINT.PIN = iPIN
                                 AND T-PRINT.AgencyNo = POLCOM.AgencyNo NO-LOCK) THEN DO: 
          CREATE T-PRINT.
          ASSIGN T-PRINT.PIN = iPIN
                 T-PRINT.AgencyNo = POLCOM.AgencyNo.
       END.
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
  DISPLAY LL_All cNotes 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Letters LL_All B_Help B_Done Bn_Prepare MAIN-BRW AGC-BRW AGC1-BRW 
         cNotes FILE-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_DOB    AS CHAR NO-UNDO.
DEF VAR nEntries AS INT NO-UNDO.
DEF VAR iDouble AS INT NO-UNDO.
DEF VAR cProf AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.

ASSIGN cFileName   = GC_Dir + "DoublesList.txt"
       cSheetsList = cFileName
       iXNRec      = 0
       iPersons = 0
       iUpToPIN = 0
       LL_EOF = YES
       iAgencyNo = iFirstAgencyNo.
OUTPUT STREAM X-STREAM TO VALUE(cFileName).
FIND LAST T-FILES WHERE T-FILES.AgencyNo = iFirstAgencyNo NO-LOCK NO-ERROR.
IF AVAILABLE T-FILES THEN DO:
   iUpToPIN = T-FILES.UpToPIN.
END.
FOR EACH DOUBLES WHERE DOUBLES.PIN > iUpToPIN NO-LOCK,
    EACH PERSONS OF DOUBLES NO-LOCK:
    ASSIGN LC_DOB = (IF PERSONS.DOB_Day > 0 THEN STRING(PERSONS.DOB_Day, "99") + "/" ELSE "") +
                    (IF PERSONS.DOB_Month > 0 THEN STRING(PERSONS.DOB_Month, "99") + "/" ELSE "") +
                    (IF PERSONS.DOB_Year > 0 THEN STRING(PERSONS.DOB_Year, "9999") ELSE "").
    IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
       RUN lib\GetProf.p (PERSONS.Prof_Code, NO, OUTPUT cProf).
    END.
    ELSE DO:
       RUN lib\GetFull.p ("Activity", PERSONS.BA_Code, "0", NO, OUTPUT cProf).
    END.
    cProf = ENTRY(1, cProf).
    EXPORT STREAM X-STREAM DELIMITER ","
        DOUBLES.PIN
        ""
        PERSONS.Gender
        PERSONS.Per_Title
        PERSONS.FirstName
        PERSONS.Father
        PERSONS.Family
        PERSONS.Maiden
        " " + LC_DOB
        cProf.
    ASSIGN iXnRec = iXnRec + 1
           iPersons = iPersons + 1
           iUpToPIN = DOUBLES.PIN
        nEntries = NUM-ENTRIES(DOUBLES.DuplicateList). 
    IF nEntries > 0 THEN DO:
       DO i = 1 TO nEntries:
           iDouble = INTEGER(ENTRY(i, DOUBLES.DuplicateList)).
           FIND B-PERSONS WHERE B-PERSONS.PIN = iDouble NO-LOCK NO-ERROR.
           IF AVAILABLE B-PERSONS THEN DO:
               ASSIGN LC_DOB = (IF B-PERSONS.DOB_Day > 0 THEN STRING(B-PERSONS.DOB_Day, "99") + "/" ELSE "") +
                               (IF B-PERSONS.DOB_Month > 0 THEN STRING(B-PERSONS.DOB_Month, "99") + "/" ELSE "") +
                               (IF B-PERSONS.DOB_Year > 0 THEN STRING(B-PERSONS.DOB_Year, "9999") ELSE "").
               IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
                  RUN lib\GetProf.p (PERSONS.Prof_Code, NO, OUTPUT cProf).
               END.
               ELSE DO:
                  RUN lib\GetFull.p ("Activity", PERSONS.BA_Code, "0", NO, OUTPUT cProf).
               END.
               cProf = ENTRY(1, cProf).
               EXPORT STREAM X-STREAM DELIMITER ","
                   "" /* DOUBLES.PIN */
                   iDouble
                   B-PERSONS.Gender
                   B-PERSONS.Per_Title
                   B-PERSONS.FirstName
                   B-PERSONS.Father
                   B-PERSONS.Family
                   B-PERSONS.Maiden
                   " " + LC_DOB
                   cProf.
               ASSIGN iXnRec = iXnRec + 1.
           END.
       END.
       EXPORT STREAM X-STREAM DELIMITER ","
           "".
       ASSIGN iXnRec = iXnRec + 1.
    END.
    IF iXnRec > {&UpToPIN} THEN DO:
        LL_EOF = NO.
        MESSAGE "Only" STRING(iPersons, ">>>,>>9") "Cases were Exported!" SKIP(1)
            VIEW-AS ALERT-BOX.
       LEAVE.
    END.
END.
OUTPUT STREAM X-STREAM CLOSE.
IF LL_EOF THEN DO:
   iUpToPIN = 0.
END.
ASSIGN cFilter = "ALL AGENCIES - " +
                 "Up to: " + (IF iUpToPIN = 0 THEN "End of File" ELSE ("PIN: " + TRIM(STRING(iUpToPIN))))
    cFileName = GC_Dir + "DoublesListHdr.txt".
OUTPUT STREAM X-STREAM TO VALUE(cFileName).
EXPORT STREAM X-STREAM DELIMITER ","
     CAPS(GC_CoName)
     GC_UserID
     "Date: " + STRING(TODAY,"99/99/9999")
     "Time: " + STRING(TIME, "HH:MM")
     iXnRec.
EXPORT STREAM X-STREAM DELIMITER ","
     cFilter.
OUTPUT STREAM X-STREAM CLOSE.
ASSIGN cSheetsList    = GC_Dir + "DoublesListHdr.txt" + "," + cSheetsList
       cDestSheetCol  = ","
       cXLSNRec       = "2," + TRIM(STRING(iXnRec, ">>>>>9"))
       hXLSParentHndl = FRAME MAIN-Frame:HANDLE.
SESSION:SET-WAIT-STATE ("").

IF iXnRec > 0 THEN DO:
    RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GeneratePrintFile MAIN-FRAME 
PROCEDURE GeneratePrintFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cList AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR iPIN AS INT NO-UNDO.
DEF VAR nEntries AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LL_Work = NO.
   IF SEARCH(cPrintDump) <> ? THEN DO:
      LL_Work = ?.
      MESSAGE "File" cPrintDump "is Found," SKIP(1)
              "Would you like to Load it?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
         TITLE "Please Confirm..."
        UPDATE LL_Work.
      IF LL_Work = ? THEN RETURN "ERROR".
   END.
   ASSIGN Bn_Prepare:SENSITIVE = NO
       cMsg1:HIDDEN = NO
       cMsg1:SCREEN-VALUE = "Preparing data for Printing...".
   IF LL_Work = NO THEN DO:
       FOR EACH DOUBLES NO-LOCK:
           RUN CreatePrintRecords (DOUBLES.PIN).
           nEntries = NUM-ENTRIES(DOUBLES.DuplicateList).
           IF nEntries > 0 THEN DO:
              DO i = 1 TO nEntries:
                 iPIN = INTEGER(ENTRY(i, DOUBLES.DuplicateList)).
                 RUN CreatePrintRecords (iPIN).
              END.
           END.
       END.
       OUTPUT TO VALUE(cPrintDump).
       FOR EACH T-PRINT:
           EXPORT T-PRINT.
       END.
       OUTPUT CLOSE.
       MESSAGE "Printing File was Generated and Saved!" SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
       RUN LoadPrintRecords.
       MESSAGE "Printing File was Loaded from Saved File!" SKIP(1)
           VIEW-AS ALERT-BOX INFORMATION.
   END.
   ASSIGN cMsg1:SCREEN-VALUE = ""
       cMsg1:HIDDEN = YES.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadPrintRecords MAIN-FRAME 
PROCEDURE LoadPrintRecords :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF CAN-FIND(FIRST T-PRINT NO-LOCK) THEN DO:
      FOR EACH T-PRINT:
          DELETE T-PRINT.
      END.
   END.
   INPUT FROM VALUE(cPrintDump).
   REPEAT:
       CREATE T-PRINT.
       IMPORT T-PRINT.
   END.
   INPUT CLOSE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintLetters MAIN-FRAME 
PROCEDURE PrintLetters :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iLastPIN AS INT NO-UNDO.
DEF VAR iPINStart AS INT NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
DEF VAR cFileName AS CHAR NO-UNDO.
DEF VAR iFiles AS INT NO-UNDO.
DEF VAR lEOF AS LOG NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-PIN:
       DELETE T-PIN.
   END.
   ASSIGN iFiles = 0   iNbr = 0   iPINStart = 0 iLastPIN = 0
       lEOF = NO.
   MAIN-LOOP:
   REPEAT:
       FOR-LOOP:
       FOR EACH T-PRINT WHERE T-PRINT.AgencyNo = iAgencyNo 
                          AND T-PRINT.PIN > iPINStart NO-LOCK:
           CREATE T-PIN.
           ASSIGN T-PIN.PIN = T-PRINT.PIN
                  iNbr = iNbr + 1
                  iLastPIN = T-PRINT.PIN.
           IF iNbr = nMaxLetters THEN LEAVE FOR-LOOP.
       END.
       IF iNbr > 0 THEN DO:
           ASSIGN iFiles = iFiles + 1
               cFileName = GC_CoDir + "-" + STRING(iAgencyNo,"999") + "-" +
                           STRING(iLastPIN,"99999999") + ".doc".
/*            OUTPUT TO "c:\ims\TPIN.txt".  */
/*            FOR EACH T-PIN:               */
/*                EXPORT T-PIN.             */
/*            END.                          */
/*            OUTPUT CLOSE.  */
           FIND LAST T-PIN NO-LOCK NO-ERROR.
           RUN util\UpdatePINForm.p ("0", cFileName).
           CREATE T-FILES.
           ASSIGN T-FILES.AgencyNo = iAgencyNo
               T-FILES.Extension = "_doc"
               T-FILES.xlsFileName = "c:\ims\" + cFileName
               T-FILES.nRecords    = iNbr
               T-FILES.UpToPIN = iLastPIN
               iRecID = RECID(T-FILES)
               LL_Work = ?.
           IF CAN-FIND (FIRST BT-PRINT WHERE BT-PRINT.AgencyNo = iAgencyNo 
                                         AND BT-PRINT.PIN > iLastPIN NO-LOCK) THEN DO:
               MESSAGE STRING(iNbr,">>>,>>9") "Persons were Printed on file:" cFileName " was Saved, Please" SKIP(1)
                   "Press Yes to Proceed with Printing the" SKIP 
                   "      Remaining Letters   or" SKIP(1)
                   "Press No or Cancel to Stop Printing." SKIP(1)
                   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO-CANCEL
                  TITLE "Please Select..."
                 UPDATE LL_Work.
               IF LL_Work = ? OR LL_Work = NO THEN LEAVE MAIN-LOOP.
               FOR EACH T-PIN:
                   DELETE T-PIN.
               END.
               ASSIGN iNbr = 0
                   iPINStart = iLastPIN.
           END.
           ELSE DO:
               LEAVE MAIN-LOOP.
           END.
       END.
       ELSE DO:
           LEAVE MAIN-LOOP.
       END.
   END.
   OPEN QUERY FILE-BRW
          FOR EACH T-FILES NO-LOCK,
              EACH B-AGENCY WHERE B-AGENCY.AgencyNo = T-FILES.AgencyNo NO-LOCK.
   REPOSITION FILE-BRW TO RECID iRecID.
   MAIN-BRW:REFRESH().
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
   RUN lib\CanDoIt.p ({&MODULE-NAME}, "PRINT", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST B-AGENCY NO-LOCK NO-ERROR.
   ASSIGN iFirstAgencyNo = B-AGENCY.AgencyNo
       cPrintDump = "c:\ims\" + GC_CoDir + "-DblByAgency.txt".
       iNbrAgencies = 0.
   FOR EACH B-AGENCY WHERE B-AGENCY.AgencyNo < 101 NO-LOCK:
       iNbrAgencies = iNbrAgencies + 1.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMaxLetters MAIN-FRAME 
PROCEDURE SetMaxLetters :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LI_Work = nMaxLetters.
   RUN util\InpInt.w ("#Letters/file",
                      "Maximum #Letters to Print /file",
                      ">,>>9",
                      "Please enter the Maximum nbr of Letters you wish to Print in One " +
                      "Mailmerge Word Document. The system will Loop until All Letters are " +
                      "Generated, giving you the change every time to Stop Printing.",
                      INPUT-OUTPUT LI_Work).
   IF RETURN-VALUE <> "" THEN RETURN "".
   IF LI_Work < 100 THEN DO:
      MESSAGE "It is not practical to Print Less than a 100 Letters!" SKIP(1)
              "Maximum #Letters will be Set to 100 per File." SKIP(1)
          VIEW-AS ALERT-BOX WARNING.
      nMaxLetters = 100.
   END.
   ELSE DO:
      nMaxLetters = LI_Work.
   END.
   B_Letters:TOOLTIP = "Print " + TRIM(STRING(nMaxLetters, ">,>>9")) + " Letters".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetNotes MAIN-FRAME 
PROCEDURE SetNotes :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF LL_All THEN DO:
       cNotes = "This will Generate One or More Excel Sheets for ALL Double Cases on File.".
    END.
    ELSE DO:
       cNotes = "This allows the Generation of One or More Excel Sheets for Each Agency. " + CHR(10) +
           "It is important to note that the Logic in Generating Double Cases of an Agency relies on " +
           "the Person having at least one Policy written by this Agency. " + 
           "The related Ambiguous records listed for each Case are again those belonging to the same Agency.".
    END.
    cNotes = cNotes + CHR(10) + CHR(10) + 
        "Several Excel Sheets would be required depending on the #Cases due to a Microsoft Excel Limitation on the " +
        "Number of Records that can Loaded in a Single Sheet.".
    DISPLAY cNotes WITH FRAME MAIN-FRAME.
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

