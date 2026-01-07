&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\DocDesc.w
  Description:  Help on GLDOCDET Doc_Libelle
   Parameters:  P_FILTER/INPUT    
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    GLDOCDET
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    acc\gl\gldocdet.w
&SCOPED-DEFINE MAIN-TABLE       GLDOCDET
&SCOPED-DEFINE MAIN-KEY         (IF GLDOCDET.Doc_ALibelle = "" THEN GLDOCDET.Doc_Libelle ELSE GLDOCDET.Doc_ALibelle)
&SCOPED-DEFINE NO-FIND-KEY      Yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE GLDOCDET.Fiscal_Year = PC_Fiscal AND ~
    GLDOCDET.Station_No = PI_STNO AND GLDOCDET.Doc_No = PI_DocNo
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR PC_Fiscal  AS CHAR INIT "1999"   NO-UNDO.
    DEF VAR PI_STNO    AS INT  INIT "01" NO-UNDO.
    DEF VAR PI_DOCNO   AS INT  INIT "101" NO-UNDO.
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
    FIND FIRST GLDOCHDR NO-LOCK NO-ERROR.
    ASSIGN PC_Fiscal = GLDOCHDR.Fiscal_Year 
           PI_STNO   = GLDOCHDR.Station_No 
           PI_DOCNO  = GLDOCHDR.Doc_No.
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG.                   /* DNC */
    DEF INPUT  PARAMETER PC_Fiscal AS CHAR.
    DEF INPUT  PARAMETER PI_STNO   AS INT.
    DEF INPUT  PARAMETER PI_DocNo  AS INT.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GLDOCDET

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW GLDOCDET.Doc_Seq ~
GLDOCDET.Doc_ALibelle ~
(IF GLDOCDET.LC_Amount < 0 THEN trim(string( - LC_Amount,">>>,>>>,>>>,>>9.99<")) ELSE "") ~
(IF GLDOCDET.LC_Amount > 0 THEN trim(string(LC_Amount,">>>,>>>,>>>,>>9.99<")) ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.Fiscal_Year = PC_Fiscal ~
 AND GLDOCDET.Station_No = PI_STNO ~
 AND GLDOCDET.Doc_No = PI_DOCNO NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH GLDOCDET ~
      WHERE GLDOCDET.Fiscal_Year = PC_Fiscal ~
 AND GLDOCDET.Station_No = PI_STNO ~
 AND GLDOCDET.Doc_No = PI_DOCNO NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW GLDOCDET
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW GLDOCDET


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help HELP-BRW ~
LC_Libelle cLatin 
&Scoped-Define DISPLAYED-OBJECTS LC_DOCNO LC_Libelle cLatin 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_DOCNO 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "New Unit":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Libelle"
     BGCOLOR 8 .

DEFINE VARIABLE cLatin AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 101.4 BY 2.38 TOOLTIP "Latin Libelle"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Libelle AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 101.4 BY 2.38 TOOLTIP "Arabic Libelle"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DOCNO AS CHARACTER FORMAT " X(256)":U 
     LABEL "Libelle(s) of Document No" 
     VIEW-AS FILL-IN 
     SIZE 25.2 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      GLDOCDET SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      GLDOCDET.Doc_Seq COLUMN-LABEL "No." FORMAT ">>9":U COLUMN-FONT 4
      GLDOCDET.Doc_ALibelle COLUMN-LABEL "Arabic Description" FORMAT "X(60)":U
            WIDTH 60.6
      (IF GLDOCDET.LC_Amount < 0 THEN trim(string( - LC_Amount,">>>,>>>,>>>,>>9.99<")) ELSE "") COLUMN-LABEL "Debit in Local C/y" FORMAT "X(19)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4 LABEL-FONT 4
      (IF GLDOCDET.LC_Amount > 0 THEN trim(string(LC_Amount,">>>,>>>,>>>,>>9.99<")) ELSE "") COLUMN-LABEL "Credit in Local C/y" FORMAT "X(19)":U
            COLUMN-FGCOLOR 9 COLUMN-FONT 4 LABEL-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 110 BY 6.95
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Document Available Libelle(s)".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.1 COL 1.4 HELP
          "Add a New User"
     B_OK AT ROW 1.1 COL 7.2 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.1 COL 12.6
     B_Help AT ROW 1.1 COL 105.8 HELP
          "Help"
     LC_DOCNO AT ROW 1.24 COL 56.6 COLON-ALIGNED
     HELP-BRW AT ROW 2.52 COL 1.4
     LC_Libelle AT ROW 9.67 COL 9.8 NO-LABEL
     cLatin AT ROW 12.24 COL 9.8 NO-LABEL
     "Libelle:" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 9.76 COL 1.6
     "Latin:" VIEW-AS TEXT
          SIZE 6.6 BY .67 AT ROW 12.24 COL 2.6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Help on Document Libelle"
         COLUMN             = 10.2
         ROW                = 2.48
         HEIGHT             = 14.57
         WIDTH              = 111.4
         MAX-HEIGHT         = 18.33
         MAX-WIDTH          = 117.6
         VIRTUAL-HEIGHT     = 18.33
         VIRTUAL-WIDTH      = 117.6
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = no.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW LC_DOCNO HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

ASSIGN 
       cLatin:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_DOCNO IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LC_Libelle:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.GLDOCDET"
     _Options          = "NO-LOCK"
     _Where[1]         = "GLDOCDET.Fiscal_Year = PC_Fiscal
 AND GLDOCDET.Station_No = PI_STNO
 AND GLDOCDET.Doc_No = PI_DOCNO"
     _FldNameList[1]   > ims.GLDOCDET.Doc_Seq
"GLDOCDET.Doc_Seq" "No." ? "integer" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.GLDOCDET.Doc_ALibelle
"GLDOCDET.Doc_ALibelle" "Arabic Description" "X(60)" "character" ? ? ? ? ? ? no ? no no "60.6" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF GLDOCDET.LC_Amount < 0 THEN trim(string( - LC_Amount,"">>>,>>>,>>>,>>9.99<"")) ELSE """")" "Debit in Local C/y" "X(19)" ? ? 4 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"(IF GLDOCDET.LC_Amount > 0 THEN trim(string(LC_Amount,"">>>,>>>,>>>,>>9.99<"")) ELSE """")" "Credit in Local C/y" "X(19)" ? ? 9 4 ? ? 4 no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  {help\FH-Cancl.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help HELP-WIN
ON CHOOSE OF B_Help IN FRAME HELP-FRAME /* Help */
DO:
  RUN help\AppHelp.p(SELF:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_NEW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_NEW HELP-WIN
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* New Unit */
DO:
  {help\FH-New.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
  APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Deflt.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  {help\FH-Entry.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
  IF AVAILABLE GLDOCDET THEN
     ASSIGN LC_Libelle = GLDOCDET.Doc_ALibelle
            cLatin = GLDOCDET.Doc_Libelle.
  ELSE 
     ASSIGN LC_Libelle = "" cLatin = "".
  DISPLAY LC_Libelle cLatin WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
Assign LC_DOCNO = PC_Fiscal + "/" + TRIM(string(PI_STNO, ">>99")) + "-" +
                  string(PI_DOCNO, "9999999").
{help\FH-MainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
  THEN DELETE WIDGET HELP-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN  _DEFAULT-ENABLE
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
  DISPLAY LC_DOCNO LC_Libelle cLatin 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help HELP-BRW LC_Libelle cLatin 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

