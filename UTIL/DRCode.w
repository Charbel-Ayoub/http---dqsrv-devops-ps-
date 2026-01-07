&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: \dqprog\tools\DRCode.w
  Description: R-Code Information
       Author: N.Salloum
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEFINE VARIABLE chrRCodeFile AS CHARACTER FORMAT "x(60)" LABEL "File".

&SCOPED-DEFINE MagicNumber 1456395017
&SCOPED-DEFINE ListSeparator ","

&IF "{&WINDOW-SYSTEM}" <> "TTY"
&THEN &SCOPED-DEFINE EditorHeight 1.5
&ELSE &SCOPED-DEFINE EditorHeight 3
&ENDIF

&SCOPED-DEFINE ScrollableFields cIProcSegment cFrameSegment chrLanguage cTextSegment

&SCOPED-DEFINE Editor VIEW-AS EDITOR SIZE 37 BY {&EditorHeight} SCROLLBAR-VERTICAL 

DEFINE TEMP-TABLE RCodeInfo
 FIELD FileName      AS CHARACTER LABEL "Program Name"      FORMAT "x(50)"
 FIELD Reliability   AS LOGICAL   LABEL ""          FORMAT "/?"
 FIELD CompVersion   AS INTEGER   LABEL "Version"   FORMAT ">>>>9"
 FIELD RCodeSize     AS INTEGER   LABEL "Size"    FORMAT ">>>>>>9"
 FIELD RCodeLength   AS INTEGER   LABEL "Length"    FORMAT ">>>>>>9"
 FIELD RCodeCRC      AS INTEGER   LABEL "CRC"       FORMAT ">>>>9"
 FIELD InitSegment   AS INTEGER   LABEL "Initial"   FORMAT ">>>>9"
 FIELD ActionSegment AS INTEGER   LABEL "Action"    FORMAT ">>>>9"
 FIELD ECodeSegment  AS CHARACTER LABEL "E-Code"    FORMAT "x(23)"
 FIELD DebugSegment  AS INTEGER   LABEL "Debug"     FORMAT ">>>>9"
 FIELD IProcNumber   AS INTEGER   LABEL "IP#"       FORMAT ">>9"
 FIELD IProcSegment  AS CHARACTER LABEL "Int-Proc"  FORMAT "x(50)" {&Editor}
 FIELD FrameNumber   AS INTEGER   LABEL "Fr#"       FORMAT ">>9"
 FIELD FrameSegment  AS CHARACTER LABEL "Frame"     FORMAT "x(50)" {&Editor}
 FIELD Languages     AS CHARACTER LABEL "Languages" FORMAT "x(50)"
 FIELD TextSegment   AS CHARACTER LABEL "Text"      FORMAT "x(50)" {&Editor}
 FIELD CodePage      AS CHARACTER LABEL "Code Page" FORMAT "x(9)"
 INDEX FileName IS UNIQUE PRIMARY
         FileName.


DEFINE VARIABLE chrSaveFile AS CHARACTER NO-UNDO.
DEFINE VARIABLE logResult    AS LOGICAL   NO-UNDO.
DEFINE VARIABLE i AS INTEGER NO-UNDO.

DEFINE STREAM strRCodeFile.
DEFINE STREAM strTemp.
DEFINE STREAM R-STREAM.

DEFINE VARIABLE chrTitle    AS CHARACTER     NO-UNDO.
DEFINE VARIABLE chrFileName AS CHARACTER     NO-UNDO.
DEFINE VARIABLE chrFileAttr AS CHARACTER     NO-UNDO.

&IF PROVERSION BEGINS "7"
&THEN &SCOPED-DEFINE ROWID RECID
&ELSE &SCOPED-DEFINE ROWID ROWID
&ENDIF

DEFINE VARIABLE rowRCodeInfo AS {&ROWID} NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME brwRCodeInfo

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES RCodeInfo

/* Definitions for BROWSE brwRCodeInfo                                  */
&Scoped-define FIELDS-IN-QUERY-brwRCodeInfo RCodeInfo.FileName RCodeInfo.RCodeSize RCodeInfo.Reliability   
&Scoped-define ENABLED-FIELDS-IN-QUERY-brwRCodeInfo   
&Scoped-define FIELD-PAIRS-IN-QUERY-brwRCodeInfo
&Scoped-define SELF-NAME brwRCodeInfo
&Scoped-define OPEN-QUERY-brwRCodeInfo OPEN QUERY brwRCodeInfo FOR EACH RCodeInfo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-brwRCodeInfo RCodeInfo
&Scoped-define FIRST-TABLE-IN-QUERY-brwRCodeInfo RCodeInfo


/* Definitions for DIALOG-BOX Dialog-Frame                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS brwRCodeInfo Btn_Add Btn_Print Btn_Exit ~
LL_Append cIProcSegment cFrameSegment chrLanguage cTextSegment 
&Scoped-Define DISPLAYED-OBJECTS LL_Append LI_CompVersion LI_InitSegment ~
iRCodeLength iActionSegment cCodePage iDebugSegment iRCodeCRC cECodeSegment ~
iIProcNumber cIProcSegment iFrameNumber cFrameSegment chrLanguage ~
cTextSegment cCopyright 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "&Add" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add new file(s)".

DEFINE BUTTON Btn_Clear 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "&Clear" 
     SIZE 5.6 BY 1.24 TOOLTIP "Remove selected file".

DEFINE BUTTON Btn_Exit 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Exit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit".

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print report".

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "&Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save to file".

DEFINE VARIABLE chrLanguage AS CHARACTER FORMAT "X(256)":U 
     LABEL "Languages" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS " "
     SIZE 15.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cFrameSegment AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 28 BY 1.62 TOOLTIP "Frame Segment"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cIProcSegment AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 28 BY 1.62 TOOLTIP "I/P Segment"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cTextSegment AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 28 BY 1.62 TOOLTIP "Text Segment"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cCodePage AS CHARACTER FORMAT "X(9)":U 
     LABEL "Code Page" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cCopyright AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 64.6 BY .62
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE cECodeSegment AS CHARACTER FORMAT "X(23)":U 
     LABEL "E-Code" 
     VIEW-AS FILL-IN 
     SIZE 28 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iActionSegment AS INTEGER FORMAT ">>>>9":U INITIAL 0 
     LABEL "Action" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iDebugSegment AS INTEGER FORMAT ">>>>9":U INITIAL 0 
     LABEL "Debug" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iFrameNumber AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Frame#" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iIProcNumber AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Int-Proc#" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iRCodeCRC AS INTEGER FORMAT ">>>>9":U INITIAL 0 
     LABEL "CRC" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iRCodeLength AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "Length" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_CompVersion AS INTEGER FORMAT ">>>>9":U INITIAL 0 
     LABEL "Version" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_InitSegment AS INTEGER FORMAT ">>>>9":U INITIAL 0 
     LABEL "Initial" 
     VIEW-AS FILL-IN 
     SIZE 12 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.2 BY 10.1
     BGCOLOR 15 .

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 41.4 BY 5.52.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.2 BY 1.52.

DEFINE VARIABLE LL_Append AS LOGICAL INITIAL yes 
     LABEL "w/Append" 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .81 TOOLTIP "Append to file when saving" NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY brwRCodeInfo FOR 
      RCodeInfo SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE brwRCodeInfo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS brwRCodeInfo Dialog-Frame _FREEFORM
  QUERY brwRCodeInfo DISPLAY
      RCodeInfo.FileName 
      RCodeInfo.RCodeSize
      RCodeInfo.Reliability
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 64.6 BY 11.43
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     brwRCodeInfo AT ROW 1.19 COL 1.6
     Btn_Add AT ROW 1.29 COL 92.2
     Btn_Clear AT ROW 1.29 COL 97.8
     Btn_Save AT ROW 1.29 COL 103
     Btn_Print AT ROW 1.29 COL 126.2
     Btn_Exit AT ROW 1.29 COL 132
     LL_Append AT ROW 1.48 COL 109
     LI_CompVersion AT ROW 2.86 COL 77.8 COLON-ALIGNED
     LI_InitSegment AT ROW 2.86 COL 107 COLON-ALIGNED
     iRCodeLength AT ROW 3.86 COL 77.8 COLON-ALIGNED
     iActionSegment AT ROW 3.86 COL 107 COLON-ALIGNED
     cCodePage AT ROW 4.86 COL 77.8 COLON-ALIGNED
     iDebugSegment AT ROW 4.86 COL 107 COLON-ALIGNED
     iRCodeCRC AT ROW 5.86 COL 77.8 COLON-ALIGNED
     cECodeSegment AT ROW 5.86 COL 107 COLON-ALIGNED
     iIProcNumber AT ROW 7.48 COL 77.8 COLON-ALIGNED
     cIProcSegment AT ROW 7.48 COL 109 NO-LABEL
     iFrameNumber AT ROW 9.14 COL 77.8 COLON-ALIGNED
     cFrameSegment AT ROW 9.14 COL 109 NO-LABEL
     chrLanguage AT ROW 10.81 COL 77.8 COLON-ALIGNED
     cTextSegment AT ROW 10.81 COL 109 NO-LABEL
     cCopyright AT ROW 12.86 COL 1.6 NO-LABEL
     RECT-7 AT ROW 1.14 COL 67
     " R-Code Information" VIEW-AS TEXT
          SIZE 19.8 BY .62 AT ROW 2.24 COL 68.4
     RECT-5 AT ROW 2.57 COL 67
     " Segments" VIEW-AS TEXT
          SIZE 11 BY .62 AT ROW 6.86 COL 97.8
     RECT-6 AT ROW 7.14 COL 96.8
     "I/P:" VIEW-AS TEXT
          SIZE 3.4 BY .62 AT ROW 7.52 COL 105
     "Frame:" VIEW-AS TEXT
          SIZE 6.4 BY .62 AT ROW 9.38 COL 102
     "Text:" VIEW-AS TEXT
          SIZE 4.8 BY .62 AT ROW 10.95 COL 103.6
     SPACE(30.59) SKIP(2.33)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 4
         TITLE "Progress Application r-code information".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB brwRCodeInfo RECT-7 Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Clear IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Save IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cCodePage IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cCopyright IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN cECodeSegment IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       cFrameSegment:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

ASSIGN 
       cIProcSegment:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

ASSIGN 
       cTextSegment:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR FILL-IN iActionSegment IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iDebugSegment IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iFrameNumber IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iIProcNumber IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iRCodeCRC IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iRCodeLength IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_CompVersion IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_InitSegment IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE brwRCodeInfo
/* Query rebuild information for BROWSE brwRCodeInfo
     _START_FREEFORM
OPEN QUERY brwRCodeInfo FOR EACH RCodeInfo NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE brwRCodeInfo */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Progress Application r-code information */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME brwRCodeInfo
&Scoped-define SELF-NAME brwRCodeInfo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL brwRCodeInfo Dialog-Frame
ON DELETE-CHARACTER OF brwRCodeInfo IN FRAME Dialog-Frame
DO:
   IF Btn_Clear:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_Clear.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL brwRCodeInfo Dialog-Frame
ON INSERT-MODE OF brwRCodeInfo IN FRAME Dialog-Frame
DO:
   IF Btn_Add:SENSITIVE THEN
      APPLY "CHOOSE" TO Btn_Add.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL brwRCodeInfo Dialog-Frame
ON VALUE-CHANGED OF brwRCodeInfo IN FRAME Dialog-Frame
DO:
  IF NOT AVAILABLE RCodeInfo THEN DO:
     DISABLE Btn_Clear Btn_Print Btn_Save {&ScrollableFields}
        WITH FRAME Dialog-Frame.
     RETURN.
  END.
  ASSIGN chrLanguage = ENTRY(1,RCodeInfo.Languages)
         chrLanguage:LIST-ITEMS IN FRAME Dialog-Frame = RCodeInfo.Languages
         cCodePage         = RCodeInfo.CodePage
         cECodeSegment     = RCodeInfo.ECodeSegment
         cFrameSegment     = RCodeInfo.FrameSegment
         cIProcSegment     = RCodeInfo.IProcSegment
         cTextSegment      = RCodeInfo.TextSegment
         iActionSegment    = RCodeInfo.ActionSegment
         iDebugSegment     = RCodeInfo.DebugSegment
         iFrameNumber      = RCodeInfo.FrameNumber
         iIProcNumber      = RCodeInfo.IProcNumber
         iRCodeCRC         = RCodeInfo.RCodeCRC
         iRCodeLength      = RCodeInfo.RCodeLength
         LI_CompVersion    = RCodeInfo.CompVersion
         LI_InitSegment    = RCodeInfo.InitSegment.
         
  DISPLAY chrLanguage 
          cCodePage         cECodeSegment 
          cFrameSegment     chrLanguage 
          cIProcSegment     cTextSegment
          iActionSegment    iDebugSegment 
          iFrameNumber      iIProcNumber 
          iRCodeCRC         iRCodeLength 
          LI_CompVersion    LI_InitSegment
     WITH FRAME Dialog-Frame.
  ENABLE  Btn_Clear Btn_Print Btn_Save {&ScrollableFields} 
    WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Add Dialog-Frame
ON CHOOSE OF Btn_Add IN FRAME Dialog-Frame /* Add */
DO:
  ASSIGN chrRCodeFile="ALL":U
         chrTitle="Please Select a R-Code File or Type " + "ALL.":U.
  SYSTEM-DIALOG GET-FILE chrRCodeFile
         TITLE chrTitle
          FILTERS "R-code (*.r)" "*.r"
          USE-FILENAME
          UPDATE logResult.

  IF logResult THEN DO:
     ASSIGN i = MAX(R-INDEX(chrRCodeFile,"/"),
                    R-INDEX(chrRCodeFile,"~\")).
     IF chrRCodeFile = "" THEN RETURN.
     ASSIGN chrFileName = SUBSTRING(chrRCodeFile,i + 1).

/*  Get information about all r-code in the specified directory. */
    IF chrFileName = "ALL" THEN DO:
      ASSIGN logResult = SESSION:SET-WAIT-STATE("GENERAL").
      INPUT STREAM strTemp FROM OS-DIR(SUBSTRING(chrRCodeFile, 1, i - 1)).
      REPEAT:
        IMPORT STREAM strTemp chrFileName chrRCodeFile chrFileAttr.
        IF CAN-DO(chrFileAttr,"F") AND
           SUBSTRING(chrFileName,MAXIMUM(1,(LENGTH(chrFileName) - 1))) = ".r" THEN DO:
           ASSIGN chrRCodeFile=LC(chrRCodeFile).
           RUN RCodeInfo(chrRCodeFile, BUFFER RCodeInfo).
        END.
      END.
      INPUT STREAM strTemp CLOSE.
      ASSIGN logResult = SESSION:SET-WAIT-STATE("")
             rowRCodeInfo=?.
    END.
    ELSE
    /* Get information about the specified r-code. */
    IF SEARCH(chrRCodeFile) <> ? THEN DO:
       RUN RCodeInfo(chrRCodeFile, BUFFER RCodeInfo).
       ASSIGN rowRCodeInfo={&ROWID}(RCodeInfo).
    END.
  END. /* IF logResult  */
  
  OPEN QUERY brwRCodeInfo FOR EACH RCodeInfo NO-LOCK.
  IF NUM-RESULTS("brwRCodeInfo":U) > 0 THEN
     ASSIGN logResult = brwRCodeInfo:SCROLL-TO-CURRENT-ROW().
  RUN OnOpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Clear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Clear Dialog-Frame
ON CHOOSE OF Btn_Clear IN FRAME Dialog-Frame /* Clear */
DO:
  IF AVAILABLE RCodeInfo THEN 
  DO TRANSACTION:
    DELETE RCodeInfo.
    ASSIGN logResult = brwRCodeInfo:DELETE-CURRENT-ROW().
  END.
  APPLY "VALUE-CHANGED" TO brwRCodeInfo.
  /*
  OPEN QUERY qryRCodeInfo FOR EACH RCodeInfo NO-LOCK.
  RUN OnOpenQuery.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Dialog-Frame
ON CHOOSE OF Btn_Print IN FRAME Dialog-Frame /* Print */
DO:
   RUN PrintReport. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save Dialog-Frame
ON CHOOSE OF Btn_Save IN FRAME Dialog-Frame /* Save */
DO:
  ASSIGN chrTitle="Save to File."
         chrSaveFile=OS-GETENV("CLIENTMON").
  IF chrSaveFile = ? THEN chrSaveFile="client.mon".
  
  SYSTEM-DIALOG GET-FILE chrSaveFile
         TITLE chrTitle
         FILTERS "Monitor File (*.mon)" "*.mon"
         SAVE-AS
         USE-FILENAME
         UPDATE logResult.
  IF logResult THEN
  DO:
    ASSIGN chrFileAttr=FILL("-":U,100).
    IF LL_Append THEN
       OUTPUT STREAM strTemp TO VALUE(chrSaveFile) APPEND.
    ELSE
       OUTPUT STREAM strTemp TO VALUE(chrSaveFile).

    FOR EACH RCodeInfo NO-LOCK:

&SCOPED-DEFINE Label LABEL IN FRAME Dialog-Frame TO 12 ": "

      PUT STREAM strTemp UNFORMATTED                  SKIP
        chrFileAttr   SKIP   
        " Program File: "     RCodeInfo.FileName      SKIP
        "      Version: "     RCodeInfo.CompVersion   SKIP
        "         Size: "     RCodeInfo.RCodeSize     SKIP
        "       Length: "     RCodeInfo.RCodeLength   SKIP
        "    Code Page: "     RCodeInfo.CodePage      SKIP
        "          CRC: "     RCodeInfo.RCodeCRC      SKIP
        "      Initial: "     RCodeInfo.InitSegment   SKIP
        "       Action: "     RCodeInfo.ActionSegment SKIP
        "       E-Code: "     RCodeInfo.ECodeSegment  SKIP
        "        Debug: "     RCodeInfo.DebugSegment  SKIP
        "   I/P Number: "     RCodeInfo.IProcNumber   SKIP.
         
      IF RCodeInfo.IProcNumber > 0 THEN
      PUT STREAM strTemp UNFORMATTED
        "  I/P Segment: " RCodeInfo.IProcSegment  SKIP.

      PUT STREAM strTemp UNFORMATTED
        "       Frame#: " RCodeInfo.FrameNumber   SKIP.
      IF RCodeInfo.FrameNumber > 0 THEN
      PUT STREAM strTemp UNFORMATTED
        "Frame Segment: " RCodeInfo.FrameSegment  SKIP.

      PUT STREAM strTemp UNFORMATTED
        " Text Segment: " RCodeInfo.TextSegment   SKIP
        "    Languages: " RCodeInfo.Languages     SKIP.

      IF RCodeInfo.Reliability <> TRUE THEN
      PUT STREAM strTemp UNFORMATTED
        "      Warning: Information is unreliable." SKIP.

    END. /* FOR EACH RCodeInfo */
    PUT STREAM strTemp UNFORMATTED                  SKIP
        "End of Report.".
    OUTPUT STREAM strTemp CLOSE.
    RUN util\ViewFilD.w (chrSaveFile).
  END.   /* IF logResult */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Append
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Append Dialog-Frame
ON VALUE-CHANGED OF LL_Append IN FRAME Dialog-Frame /* w/Append */
DO:
   ASSIGN LL_Append.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
&SCOPED-DEFINE Left  COLON 12
&SCOPED-DEFINE Right COLON 40

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   cCopyright = chr(169) + " Data Quest sal.  All rights reserved.".
   FIND FIRST SYSENV NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   IF GL_Develop THEN DO:
      ENABLE Btn_Print WITH FRAME Dialog-Frame.
   END.
   WAIT-FOR CHOOSE OF Btn_Exit.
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
  DISPLAY LL_Append LI_CompVersion LI_InitSegment iRCodeLength iActionSegment 
          cCodePage iDebugSegment iRCodeCRC cECodeSegment iIProcNumber 
          cIProcSegment iFrameNumber cFrameSegment chrLanguage cTextSegment 
          cCopyright 
      WITH FRAME Dialog-Frame.
  ENABLE brwRCodeInfo Btn_Add Btn_Print Btn_Exit LL_Append cIProcSegment 
         cFrameSegment chrLanguage cTextSegment 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetLong Dialog-Frame 
PROCEDURE GetLong :
/* Desc: Reads 4-bytes integer value from the file. */
  DEFINE  INPUT PARAMETER intPosition AS INTEGER NO-UNDO.
  DEFINE OUTPUT PARAMETER intResult   AS INTEGER NO-UNDO.

  DEFINE VARIABLE rawRecord AS RAW NO-UNDO.
  DEFINE VARIABLE intByte AS INTEGER NO-UNDO.
  DEFINE VARIABLE i AS INTEGER NO-UNDO.
 
  ASSIGN LENGTH(rawRecord) = 4.
  SEEK   STREAM strRCodeFile TO intPosition.
  IMPORT STREAM strRCodeFile UNFORMATTED rawRecord.

  ASSIGN intResult = 0.
  DO i=4 TO 1 BY -1:
    ASSIGN intByte=GET-BYTE(rawRecord,i).
    IF intByte < 0 THEN ASSIGN intByte = 256 + intByte.
    ASSIGN intResult = intResult * 256 + intByte.
  END.
/*
  ASSIGN intResult=GET-LONG(rawRecord,1).
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetShort Dialog-Frame 
PROCEDURE GetShort :
/* Desc: Reads 2-bytes integer value from the file. */
  DEFINE  INPUT PARAMETER intPosition AS INTEGER NO-UNDO.
  DEFINE OUTPUT PARAMETER intResult   AS INTEGER NO-UNDO.

  DEFINE VARIABLE rawRecord AS RAW NO-UNDO.
  DEFINE VARIABLE intByte AS INTEGER NO-UNDO.
  DEFINE VARIABLE i AS INTEGER NO-UNDO.
 
  ASSIGN LENGTH(rawRecord) = 2.
  SEEK   STREAM strRCodeFile TO intPosition.
  IMPORT STREAM strRCodeFile UNFORMATTED rawRecord.

  ASSIGN intResult = 0.
  DO i=2 TO 1 BY -1:
    ASSIGN intByte=GET-BYTE(rawRecord,i).
    IF intByte < 0 THEN ASSIGN intByte = 256 + intByte.
    ASSIGN intResult = intResult * 256 + intByte.
  END.
/*  
  ASSIGN intResult=GET-SHORT(rawRecord,1).
  IF intResult < 0 THEN  ASSIGN intResult=65536 + intResult.
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OnOpenQuery Dialog-Frame 
PROCEDURE OnOpenQuery :
/* Desc: Refresh frame frmRCodeInfo. */
  DISPLAY brwRCodeInfo WITH FRAME Dialog-Frame.
  IF NUM-RESULTS("brwRCodeInfo")=0
  THEN DO:
    DISABLE Btn_Clear WITH FRAME Dialog-Frame.
    DISABLE {&ScrollableFields} WITH FRAME Dialog-Frame.
  END.
  ELSE DO:
    APPLY "VALUE-CHANGED":U TO brwRCodeInfo IN FRAME Dialog-Frame.
    ENABLE Btn_Clear WITH FRAME Dialog-Frame.
    ENABLE {&ScrollableFields} WITH FRAME Dialog-Frame.
  END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport Dialog-Frame 
PROCEDURE PrintReport :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cRepName    AS CHAR NO-UNDO.
   FORM HEADER
        "DATA QUEST SAL"               AT  3
          "Date:"                      TO 155
          TODAY                        TO 166   FORMAT "99/99/9999" SKIP
          "PROGRESS APPLICATION SOFTWARE R-CODE REPORT" AT 62
          "Page:"                      TO 155
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))  FORMAT "X(3)"  SKIP
           "LICENSED TO: " AT 62 CAPS(GC_CoName) FORMAT "X(45)"
           "LICENSE  NO: " AT 62 SYSENV.Liscence_No FORMAT "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX" SKIP
   WITH FRAME REP-Header PAGE-TOP WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME Dialog-Frame:
   cRepName = GC_Dir + "RCodeLst.prn".
   OUTPUT STREAM R-STREAM TO VALUE(cRepName) PAGED PAGE-SIZE 80.
   VIEW STREAM R-STREAM FRAME REP-Header.
   FOR EACH RCodeInfo NO-LOCK:
       DISPLAY STREAM R-STREAM
               RCodeInfo.FileName
               RCodeInfo.CompVersion
               RCodeInfo.RCodeSize
               RCodeInfo.RCodeLength
               RCodeInfo.CodePage
               RCodeInfo.RCodeCRC
               RCodeInfo.InitSegment
               RCodeInfo.ActionSegment
               RCodeInfo.ECodeSegment
               RCodeInfo.DebugSegment
               RCodeInfo.IProcNumber
               RCodeInfo.FrameNumber
               RCodeInfo.Languages   FORMAT "X(20)"
          WITH FRAME Rep-Frame DOWN COL 3 STREAM-IO WIDTH 240.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (cRepName).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RCodeInfo Dialog-Frame 
PROCEDURE RCodeInfo :
/* Desc: Provides extended information about a specific PROGRESS r-code file.
  Input: R-code filename.
 Output: Temporal table - RCodeInfo.
 Callee: GetShort, GetLong
*/
  DEFINE  INPUT PARAMETER chrFileName AS CHARACTER NO-UNDO.
  DEFINE PARAMETER BUFFER RCodeInfo FOR RCodeInfo.

  DEFINE VARIABLE rawRecord AS RAW NO-UNDO.
  DEFINE VARIABLE intFileOffset AS INTEGER   NO-UNDO.
  DEFINE VARIABLE intValue      AS INTEGER   NO-UNDO.
  DEFINE VARIABLE chrValue      AS CHARACTER NO-UNDO.

  INPUT  STREAM strRCodeFile FROM VALUE(chrFileName).

/* Is it real r-code? Check first four bytes. */
  RUN GetLong(0,OUTPUT intValue).
  IF intValue <> {&MagicNumber} THEN
  DO:
    MESSAGE chrRCodeFile "has wrong format." SKIP
           "This procedure can analyze the r-code of V7 and above."
    VIEW-AS ALERT-BOX ERROR.
    INPUT STREAM strRCodeFile CLOSE.
/*    RETURN NO-APPLY. */
  END.
  ELSE
  DO TRANSACTION:
  
    FIND FIRST RCodeInfo WHERE RCodeInfo.FileName=chrFileName NO-LOCK NO-ERROR.
    IF NOT AVAILABLE RCodeInfo THEN
    DO:
      CREATE RCodeInfo.
      ASSIGN RCodeInfo.FileName=chrFileName. 
    END.

    RUN GetShort(14, OUTPUT RCodeInfo.CompVersion).
    RUN GetLong (64, OUTPUT RCodeInfo.RCodeLength).
    RUN GetShort(72, OUTPUT RCodeInfo.InitSegment).
    RUN GetShort(98, OUTPUT RCodeInfo.ActionSegment).

    ASSIGN chrValue="".
    DO i=100 TO 106 BY 2:
      RUN GetShort(i,OUTPUT intValue).  
      ASSIGN chrValue = chrValue + MIN(chrValue,{&ListSeparator})
                      + (IF intValue=? THEN "?" ELSE STRING(intValue)).
    END.
    ASSIGN RCodeInfo.ECodeSegment=chrValue.

    RUN GetShort(108,OUTPUT RCodeInfo.DebugSegment).
    RUN GetShort(110,OUTPUT RCodeInfo.IProcNumber).
    RUN GetShort(112,OUTPUT RCodeInfo.FrameNumber).

    ASSIGN intFileOffset = 112
           chrValue="".

    DO i=1 TO IProcNumber:
      ASSIGN intFileOffset = intFileOffset + 8.
      RUN GetShort(intFileOffset,OUTPUT intValue). 
      ASSIGN chrValue = chrValue + MIN(chrValue,{&ListSeparator})
                      + (IF intValue=? THEN "?" ELSE STRING(intValue)).
    END.
    ASSIGN RCodeInfo.IProcSegment=chrValue.

/* Skip some kind of default frame.
   Thanks to Grant Maizels <grant.maizels@cogita.com.au> 
*/
    IF FrameNumber > 0 THEN
    ASSIGN intFileOffset = intFileOffset + 8
           FrameNumber = FrameNumber - 1.
    ASSIGN chrValue = "".

    DO i=1 TO FrameNumber:
      ASSIGN intFileOffset = intFileOffset + 8.
      RUN GetShort(intFileOffset,OUTPUT intValue). 
      ASSIGN chrValue = chrValue + MIN(chrValue,{&ListSeparator})
                      + (IF intValue=? THEN "?" ELSE STRING(intValue)).
    END.
    ASSIGN RCodeInfo.FrameSegment=chrValue
           intFileOffset = intFileOffset + 2
           chrValue = "".

    DO i=1 TO 1:
      ASSIGN intFileOffset = intFileOffset + 8.
      RUN GetShort(intFileOffset,OUTPUT intValue). 
      ASSIGN chrValue = chrValue + MIN(chrValue,{&ListSeparator})
                      + (IF intValue=? THEN "?" ELSE STRING(intValue)).
    END.

    ASSIGN RCodeInfo.TextSegment=chrValue
           LENGTH(rawRecord) = 16
           intFileOffset = intFileOffset + 2.

    SEEK STREAM strRCodeFile TO intFileOffset.
    IMPORT STREAM strRCodeFile UNFORMATTED rawRecord.
    ASSIGN RCodeInfo.CodePage=GET-STRING(rawRecord,1)
           intFileOffset=intFileOffset + 103.

    RUN GetShort(intFileOffset,OUTPUT RCodeInfo.RCodeCRC).

    SEEK STREAM strRCodeFile TO END.
    ASSIGN RCodeInfo.RCodeSize=SEEK(strRCodeFile)
    
/* Information is "reliable" if last two fields are equaled
   to the official values (RCODE-INFO)
*/
    RCODE-INFO:FILE-NAME = chrFileName NO-ERROR.
    ASSIGN RCodeInfo.Reliability=(RCodeInfo.RCodeCRC=RCODE-INFO:CRC-VALUE)
                             AND (RCodeInfo.CodePage=RCODE-INFO:CODEPAGE)
           RCodeInfo.Languages = RCODE-INFO:LANGUAGES
           LENGTH(rawRecord) = 0.
  END. /* TRANSACTION */

  INPUT STREAM strRCodeFile CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


