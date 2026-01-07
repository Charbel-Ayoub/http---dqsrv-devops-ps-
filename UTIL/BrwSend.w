&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-COLUMNS NO-UNDO LIKE CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\BrwSend.w
  Description: Send Browse Contents to either Excel or HTML Document
       Author: Nabil J. Salloum
------------------------------------------------------------------------*/
{incl\sysvar.i}

DEF INPUT PARAMETER hBrwHndl    AS WIDGET-HANDLE NO-UNDO.

&SCOPED-DEFINE BRW-NAME       hBrwHndl

/* Local Variable Definitions ---                                       */

DEF VAR cColumns    AS CHAR   NO-UNDO.
DEF VAR cLabels     AS CHAR   NO-UNDO.
DEF VAR LC_Work     AS CHAR   NO-UNDO. 
DEF VAR LL_Work     AS LOG    NO-UNDO.
DEF VAR lh_widg     AS HANDLE NO-UNDO.
DEF VAR iColumn     AS INT    NO-UNDO.
DEF VAR iNbr        AS INT    NO-UNDO.

DEF VAR cBrowsePrivateData AS CHAR  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-COLUMNS

/* Definitions for BROWSE COL-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-COL-BRW T-COLUMNS.Tbl_Name T-COLUMNS.Code ~
T-COLUMNS.Protected 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COL-BRW T-COLUMNS.Code 
&Scoped-define FIELD-PAIRS-IN-QUERY-COL-BRW~
 ~{&FP1}Code ~{&FP2}Code ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-COL-BRW T-COLUMNS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-COL-BRW T-COLUMNS
&Scoped-define OPEN-QUERY-COL-BRW OPEN QUERY COL-BRW FOR EACH T-COLUMNS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COL-BRW T-COLUMNS
&Scoped-define FIRST-TABLE-IN-QUERY-COL-BRW T-COLUMNS


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cTitle lHTML Btn_Excel Btn_Help Btn_Close ~
B_IncludeAll B_ExcludeAll iMaxRows lCurrent COL-BRW cNote cHTMLTitle 
&Scoped-Define DISPLAYED-OBJECTS cTitle lHTML iMaxRows lCurrent cNote ~
cHTMLTitle 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-5 cField1 cValue1 cField2 cValue2 cField3 cValue3 ~
cHTMLFile LL_Copyright cNotes LL_Disclaimer LL_MailDQ cHTMLHdr cLabelHdr ~
cContents 
&Scoped-define List-6 RECT-1 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close2":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Excel 
     IMAGE-UP FILE "icons\xls":U
     LABEL "Excel" 
     SIZE 7.4 BY 2 TOOLTIP "Send to Excel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Help 
     IMAGE-UP FILE "icons\cuehelp":U
     LABEL "&Help" 
     SIZE 5.6 BY 1.24 TOOLTIP "Help"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Html 
     IMAGE-UP FILE "icons\html":U
     LABEL "Html" 
     SIZE 7.4 BY 2 TOOLTIP "Send to Html"
     BGCOLOR 8 .

DEFINE BUTTON B_ExcludeAll 
     LABEL "Exclude All" 
     SIZE 15 BY 1.14 TOOLTIP "Exclude All Columns".

DEFINE BUTTON B_IncludeAll 
     LABEL "Include All" 
     SIZE 15 BY 1.14 TOOLTIP "Include All Columns".

DEFINE VARIABLE cHTMLTitle AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 8000 SCROLLBAR-VERTICAL
     SIZE 107.4 BY 2.48
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cNote AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 109.8 BY 1.1 NO-BOX 
     FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 2000 SCROLLBAR-VERTICAL
     SIZE 83 BY 2.38 TOOLTIP "Notes to be printed"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cTitle AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 8000 SCROLLBAR-VERTICAL
     SIZE 81.2 BY 3.1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cContents AS CHARACTER FORMAT "X(256)":U INITIAL " Value" 
      VIEW-AS TEXT 
     SIZE 6.8 BY .62 NO-UNDO.

DEFINE VARIABLE cField1 AS CHARACTER FORMAT "X(25)":U 
     LABEL "Field 1" 
     VIEW-AS FILL-IN 
     SIZE 26.8 BY 1 NO-UNDO.

DEFINE VARIABLE cField2 AS CHARACTER FORMAT "X(25)":U 
     LABEL "Field 2" 
     VIEW-AS FILL-IN 
     SIZE 26.8 BY 1 NO-UNDO.

DEFINE VARIABLE cField3 AS CHARACTER FORMAT "X(25)":U 
     LABEL "Field 3" 
     VIEW-AS FILL-IN 
     SIZE 26.8 BY 1 NO-UNDO.

DEFINE VARIABLE cHTMLFile AS CHARACTER FORMAT "X(60)":U 
     LABEL "HTML File name" 
     VIEW-AS FILL-IN 
     SIZE 72.6 BY 1 NO-UNDO.

DEFINE VARIABLE cHTMLHdr AS CHARACTER FORMAT "X(256)":U INITIAL " HTML Settings" 
      VIEW-AS TEXT 
     SIZE 16 BY .62
     FONT 4 NO-UNDO.

DEFINE VARIABLE cLabelHdr AS CHARACTER FORMAT "X(256)":U INITIAL " Label" 
      VIEW-AS TEXT 
     SIZE 6.8 BY .62 NO-UNDO.

DEFINE VARIABLE cValue1 AS CHARACTER FORMAT "X(60)":U 
     VIEW-AS FILL-IN 
     SIZE 72.6 BY 1 NO-UNDO.

DEFINE VARIABLE cValue2 AS CHARACTER FORMAT "X(60)":U 
     VIEW-AS FILL-IN 
     SIZE 72.6 BY 1 NO-UNDO.

DEFINE VARIABLE cValue3 AS CHARACTER FORMAT "X(60)":U 
     VIEW-AS FILL-IN 
     SIZE 72.6 BY 1 NO-UNDO.

DEFINE VARIABLE iMaxRows AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "#Records" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 TOOLTIP "#Records to Send"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 109.8 BY 10.48.

DEFINE VARIABLE lCurrent AS LOGICAL INITIAL no 
     LABEL "Starting from Selected Record" 
     VIEW-AS TOGGLE-BOX
     SIZE 33 BY .81
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE lHTML AS LOGICAL INITIAL no 
     LABEL "HTML Document" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.8 BY .81 TOOLTIP "Send to HTML Document"
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_Copyright AS LOGICAL INITIAL yes 
     LABEL "Copyright Notice" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.8 BY .71 TOOLTIP "Print?"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_Disclaimer AS LOGICAL INITIAL yes 
     LABEL "Disclaimer" 
     VIEW-AS TOGGLE-BOX
     SIZE 14 BY .71 TOOLTIP "Print?"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LL_MailDQ AS LOGICAL INITIAL yes 
     LABEL "Mail Link" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.6 BY .71 TOOLTIP "Print?"
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COL-BRW FOR 
      T-COLUMNS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COL-BRW MAIN-FRAME _STRUCTURED
  QUERY COL-BRW DISPLAY
      T-COLUMNS.Tbl_Name COLUMN-LABEL "Col#" FORMAT "X(5)"
      T-COLUMNS.Code COLUMN-LABEL "Column Header" FORMAT "X(90)"
      T-COLUMNS.Protected COLUMN-LABEL "Include?" FORMAT "yes/"
            COLUMN-FGCOLOR 12
  ENABLE
      T-COLUMNS.Code
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 109.8 BY 7.48
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cTitle AT ROW 1.14 COL 1.6 NO-LABEL
     lHTML AT ROW 1.14 COL 84.6
     Btn_Excel AT ROW 2.05 COL 84.6
     Btn_Html AT ROW 2.05 COL 92.4
     Btn_Help AT ROW 2.81 COL 100.2
     Btn_Close AT ROW 2.81 COL 106
     B_IncludeAll AT ROW 4.33 COL 6.6
     B_ExcludeAll AT ROW 4.33 COL 23.2
     iMaxRows AT ROW 4.48 COL 95.6 COLON-ALIGNED
     lCurrent AT ROW 4.67 COL 53.6
     COL-BRW AT ROW 5.62 COL 1.6
     cNote AT ROW 13.29 COL 1.6 NO-LABEL
     cHTMLTitle AT ROW 15.14 COL 2.8 NO-LABEL
     cField1 AT ROW 18.33 COL 8 COLON-ALIGNED
     cValue1 AT ROW 18.33 COL 35.8 COLON-ALIGNED NO-LABEL
     cField2 AT ROW 19.38 COL 8 COLON-ALIGNED
     cValue2 AT ROW 19.38 COL 35.8 COLON-ALIGNED NO-LABEL
     cField3 AT ROW 20.43 COL 8 COLON-ALIGNED
     cValue3 AT ROW 20.43 COL 35.8 COLON-ALIGNED NO-LABEL
     cHTMLFile AT ROW 21.48 COL 35.8 COLON-ALIGNED
     LL_Copyright AT ROW 22.57 COL 2.6
     cNotes AT ROW 22.57 COL 27.8 NO-LABEL
     LL_Disclaimer AT ROW 23.38 COL 2.6
     LL_MailDQ AT ROW 24.19 COL 2.6
     cHTMLHdr AT ROW 14.43 COL 2.8 NO-LABEL
     cLabelHdr AT ROW 17.62 COL 8 COLON-ALIGNED NO-LABEL
     cContents AT ROW 17.62 COL 35.8 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 14.76 COL 1.6
     SPACE(0.39) SKIP(0.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Send Browse Content to...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-COLUMNS T "?" NO-UNDO ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB COL-BRW lCurrent MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Html IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Html:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cContents IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cContents:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cField1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cField1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cField2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cField2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cField3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cField3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cHTMLFile IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cHTMLFile:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cHTMLHdr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L 5                                       */
ASSIGN 
       cHTMLHdr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cLabelHdr IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cLabelHdr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       cNote:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR EDITOR cNotes IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cNotes:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       cTitle:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cValue1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cValue1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cValue2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cValue2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cValue3 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       cValue3:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Copyright IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LL_Copyright:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Disclaimer IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LL_Disclaimer:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_MailDQ IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LL_MailDQ:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE 6                                                          */
ASSIGN 
       RECT-1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COL-BRW
/* Query rebuild information for BROWSE COL-BRW
     _TblList          = "Temp-Tables.T-COLUMNS"
     _FldNameList[1]   > Temp-Tables.T-COLUMNS.Tbl_Name
"T-COLUMNS.Tbl_Name" "Col#" "X(5)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.T-COLUMNS.Code
"T-COLUMNS.Code" "Column Header" "X(90)" "character" ? ? ? ? ? ? yes ?
     _FldNameList[3]   > Temp-Tables.T-COLUMNS.Protected
"T-COLUMNS.Protected" "Include?" "yes/" "logical" ? 12 ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE COL-BRW */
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Send Browse Content to... */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Excel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Excel MAIN-FRAME
ON CHOOSE OF Btn_Excel IN FRAME MAIN-FRAME /* Excel */
DO:
   RUN UpdateBrwData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN util\BrwToXLS.p (hBrwHndl).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Html
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Html MAIN-FRAME
ON CHOOSE OF Btn_Html IN FRAME MAIN-FRAME /* Html */
DO:
   RUN UpdateBrwData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN util\BrwToHTM.p (hBrwHndl,                          /* Browse Handle */
                        cHTMLTitle,                        /* Title */
                        (cField1 + "|" + cValue1),
                        (cField2 + "|" + cValue2),
                        (cField3 + "|" + cValue3),
                        "",
                        cNotes,
                        LL_Copyright,
                        LL_Disclaimer,
                        LL_MailDQ,
                        cHTMLFile).
   RUN winapi\OpenDocument.p (cHTMLFile).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_ExcludeAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_ExcludeAll MAIN-FRAME
ON CHOOSE OF B_ExcludeAll IN FRAME MAIN-FRAME /* Exclude All */
DO:
   RUN SelectColumns(no).
   RUN SetNote.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_IncludeAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_IncludeAll MAIN-FRAME
ON CHOOSE OF B_IncludeAll IN FRAME MAIN-FRAME /* Include All */
DO:
   RUN SelectColumns(yes).
   RUN SetNote.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cHTMLTitle
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cHTMLTitle MAIN-FRAME
ON LEAVE OF cHTMLTitle IN FRAME MAIN-FRAME
DO:
   ASSIGN cHTMLTitle.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COL-BRW
&Scoped-define SELF-NAME COL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COL-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF COL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-COLUMNS THEN DO:
      RUN SelectColumns(?).
      RUN SetNote.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COL-BRW MAIN-FRAME
ON RETURN OF COL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-COLUMNS THEN DO:
      RUN SelectColumns(?).
      RUN SetNote.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COL-BRW MAIN-FRAME
ON VALUE-CHANGED OF COL-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-COLUMNS THEN DO:
   END.
   ELSE DO:
      DISABLE B_ExcludeAll B_IncludeAll Btn_Excel Btn_Html iMaxRows lCurrent
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iMaxRows
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iMaxRows MAIN-FRAME
ON LEAVE OF iMaxRows IN FRAME MAIN-FRAME /* #Records */
DO:
   ASSIGN iMaxRows.
   RUN SetNote.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME lCurrent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lCurrent MAIN-FRAME
ON VALUE-CHANGED OF lCurrent IN FRAME MAIN-FRAME /* Starting from Selected Record */
DO:
   ASSIGN lCurrent.
   RUN SetNote.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME lHTML
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL lHTML MAIN-FRAME
ON VALUE-CHANGED OF lHTML IN FRAME MAIN-FRAME /* HTML Document */
DO:
   ASSIGN lHTML.
   IF iNbr = 0 THEN DO:
      HIDE Btn_Excel Btn_Html IN FRAME MAIN-FRAME.
   END.
   ELSE DO:
      IF lHTML THEN DO:
         HIDE    Btn_Excel  IN FRAME MAIN-FRAME.
         DISPLAY Btn_Html {&LIST-5} {&LIST-6}
            WITH FRAME MAIN-FRAME.
         ENABLE Btn_Html {&LIST-5}
            WITH FRAME MAIN-FRAME.
      END.
      ELSE DO:
         HIDE    Btn_Html  {&LIST-5} {&LIST-6} IN  FRAME MAIN-FRAME.
         DISPLAY Btn_Excel WITH FRAME MAIN-FRAME.         
      END.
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
   RUN SetNote.
   WAIT-FOR CHOOSE OF Btn_Close
         OR CHOOSE OF Btn_Excel
         OR CHOOSE OF Btn_Html.
END.
{&BRW-NAME}:PRIVATE-DATA = cBrowsePrivateData.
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
  DISPLAY cTitle lHTML iMaxRows lCurrent cNote cHTMLTitle 
      WITH FRAME MAIN-FRAME.
  ENABLE cTitle lHTML Btn_Excel Btn_Help Btn_Close B_IncludeAll B_ExcludeAll 
         iMaxRows lCurrent COL-BRW cNote cHTMLTitle 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetBrwColumns MAIN-FRAME 
PROCEDURE GetBrwColumns :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-RAME:
   ASSIGN lh_widg = hBrwHndl:FIRST-COLUMN
          iColumn = 1. 
   FOR EACH T-COLUMNS:
       DELETE T-COLUMNS.
   END.
   REPEAT : 
      IF NOT VALID-HANDLE( lh_widg ) THEN LEAVE. 
      CREATE T-COLUMNS.
      ASSIGN T-COLUMNS.Tbl_Name  = STRING(iColumn,">>>9")
             T-COLUMNS.Code      = REPLACE(lh_widg:LABEL,"!", " ")
             T-COLUMNS.Protected = (cColumns = "") OR
                                   (LOOKUP(TRIM(STRING(iColumn)), cColumns) > 0)
             iColumn = iColumn + 1
             lh_widg  = lh_widg :NEXT-COLUMN.
   END.
   iColumn = iColumn - 1.
   OPEN QUERY COL-BRW FOR EACH T-COLUMNS.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectColumns MAIN-FRAME 
PROCEDURE SelectColumns :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER lOption   AS LOG NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF lOption = ? THEN DO:
      FIND CURRENT T-COLUMNS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE T-COLUMNS THEN DO:
         T-COLUMNS.Protected = NOT T-COLUMNS.Protected.
         FIND CURRENT T-COLUMNS NO-LOCK NO-ERROR.
      END.
   END.
   ELSE DO:
      FOR EACH T-COLUMNS WHERE T-COLUMNS.Protected <> lOption:
          T-COLUMNS.Protected = lOption.
      END.
   END.
   COL-BRW:REFRESH().
   APPLY "ENTRY" TO COL-BRW.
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
   ASSIGN cHTMLTitle = "" /* {BRW-NAME}:PRIVATE-DATA */
          cBrowsePrivateData = "".
   IF cBrowsePrivateData <> "" AND
      cBrowsePrivateData <> ? THEN DO:
      ASSIGN cColumns  = ENTRY(1,cBrowsePrivateData,"|")
             iMaxRows  = INTEGER(ENTRY(2,cBrowsePrivateData,"|"))
             lCurrent  = (ENTRY(3,cBrowsePrivateData,"|") = "yes")
             cTitle = ENTRY(4,cBrowsePrivateData,"|").
   END.
   ELSE DO:
      ASSIGN cColumns  = ""
             iMaxRows  = 0
             lCurrent  = no
             cTitle = {&BRW-NAME}:PRIVATE-DATA.
   END.
   IF cTitle = "" THEN DO:
      ASSIGN cTitle = "Browse Contents"
             cTitle:SENSITIVE = yes.
   END.
   ASSIGN cField1 = "Source"
          cValue1 = GC_CoDIR + " Database"
          cField2 = "Published by"
          cValue2 = GC_UserID
          cField3 = "Note"
          cValue3 = ""
          cHTMLFile = GC_Dir + "Browse.html".

   RUN GetBrwColumns.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetNote MAIN-FRAME 
PROCEDURE SetNote :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN iNbr = 0
          cColumns = "".
   FOR EACH T-COLUMNS WHERE T-COLUMNS.Protected = yes NO-LOCK:
       ASSIGN cColumns = cColumns + "," + TRIM(T-COLUMNS.Tbl_Name)
              iNbr = iNbr + 1.
   END.
   IF iNbr = 0 THEN DO:
      HIDE Btn_Excel Btn_Html IN FRAME MAIN-FRAME.
      cNote = "No Column is Selected! Please Select at least 1 Column.".
      DISPLAY cNote WITH FRAME MAIN-FRAME.
      RETURN "ERROR".
   END.
   ELSE DO:
      DISPLAY Btn_Excel WHEN lHTML = no
              Btn_Html  WHEN lHTML = yes
         WITH FRAME MAIN-FRAME.
      ASSIGN cColumns = (IF iNbr = iColumn THEN "" ELSE SUBSTR(cColumns,2))
             cNote = "NOTE: " +
                  (IF iMaxRows = 0 THEN "ALL" ELSE TRIM(STRING(iMaxRows,">>>,>>9"))) +
                  " Records will be Sent, Starting the " +
                  (IF lCurrent THEN "Currently Selected" ELSE "FIRST") + " Record" +
                  (IF cTitle = "" THEN ", Without Title.  " ELSE ".  ") +
                  (IF cColumns = "" THEN "ALL" ELSE TRIM(STRING(NUM-ENTRIES(cColumns)))) +
                  " Column" + 
                  (IF cColumns = "" OR NUM-ENTRIES(cColumns) > 1
                      THEN "s are" ELSE " is") +
                  " Considered.".
      DISPLAY cNote WITH FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateBrwData MAIN-FRAME 
PROCEDURE UpdateBrwData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF lHTML THEN DO:
      RUN ValidateHTML.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   END.
   cLabels = "".
   FOR EACH T-COLUMNS WHERE T-COLUMNS.Protected = yes NO-LOCK:
       ASSIGN LC_Work = REPLACE(T-COLUMNS.Code,"!", " ")
              cLabels = cLabels + "," + REPLACE(LC_Work,",", " ").
   END.
   IF cLabels <> "" THEN
      cLabels = SUBSTR(cLabels,2).
   ASSIGN {&BRW-NAME}:PRIVATE-DATA = cColumns + "|" +
                                     TRIM(STRING(iMaxRows)) + "|" +
                                     STRING(lCurrent,"yes/no") + "|" +
                                     cTitle + "|" + cLabels.
   IF NOT lCurrent THEN DO:
      LL_Work = {&BRW-NAME}:SELECT-ROW(1).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateHTML MAIN-FRAME 
PROCEDURE ValidateHTML :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-5}.
   /* IF cHTMLTitle = "" THEN DO:
      MESSAGE "Missing HTML Title!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END. */
   IF cHTMLFile = "" THEN DO:
      MESSAGE "Missing HTML File Name!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF NUM-ENTRIES(cHTMLFile,".") > 1 THEN DO:
      IF ENTRY(2,cHTMLFile,".") <> "html" THEN DO:
         MESSAGE "Invalid HTML File Name Extension!" SKIP
                 "Extension must be *.html" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   IF cValue1 = "" THEN cField1 = "".
   IF cValue2 = "" THEN cField2 = "".
   IF cValue3 = "" THEN cField3 = "".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


