&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\cobrisk.w
  Description:  Help on Class of Business Risks
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    CLOFBUS
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\clofbus.w
&SCOPED-DEFINE MAIN-TABLE       COBRISK
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(COBRISK.Risk_No,">>>9"))
&SCOPED-DEFINE MAIN-DESC        REPLACE(COBRISK.Risk_Name, ",", " ")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE COBRISK.Risk_Word CONTAINS LC_LookFor
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        True

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_Class   AS CHAR            NO-UNDO.            /* DNC */
    DEF VAR P_UYear   AS INT             NO-UNDO.
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.            /* DNC */
    ASSIGN P_Class = "FAP"
           P_UYear = YEAR(TODAY).
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT  PARAMETER P_Class   AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_UYear   AS INT  NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_LookFor AS CHAR INIT "C$" NO-UNDO.
DEF VAR LI_PathSeq AS INT  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COBRISK

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW COBRISK.Risk_Name COBRISK.Risk_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH COBRISK ~
      WHERE COBRISK.Risk_Word CONTAINS LC_LookFor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW COBRISK
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW COBRISK


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help Bn_Search ~
LC_Search HELP-BRW LC_Editor LC_RIPDetails LC_RIPExclusions 
&Scoped-Define DISPLAYED-OBJECTS LC_Scope Lc_ScopeName LC_Search FILL-IN-4 ~
LC_Editor LC_RIPDetails LC_RIPExclusions 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Scope Lc_ScopeName FILL-IN-4 
&Scoped-define List-2 Bn_Search LC_Search 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-LC_Editor 
       MENU-ITEM m_Copy         LABEL "&Copy"         
       MENU-ITEM m_Search       LABEL "&Search"       
       MENU-ITEM m_And          LABEL "&And"          
       MENU-ITEM m_or           LABEL "&or"           .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Search 
     LABEL "&Search":L 
     SIZE 11 BY 1.14 TOOLTIP "Start Searching"
     FONT 4.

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
     SIZE 5.6 BY 1.38 TOOLTIP "Add New Risk".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 39.4 BY 9.62 TOOLTIP "Right-Mouse click for options"
     BGCOLOR 15 FGCOLOR 4 FONT 4.

DEFINE VARIABLE LC_RIPDetails AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 49 BY 5.86 TOOLTIP "Treaty Risk Details"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_RIPExclusions AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 48.2 BY 5.86 TOOLTIP "Treaty Exclusions"
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE FILL-IN-4 AS CHARACTER FORMAT "X(256)":U INITIAL " Risks" 
     VIEW-AS FILL-IN 
     SIZE 11.2 BY 1
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Scope AS CHARACTER FORMAT " XXX":U 
     LABEL "Class" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE Lc_ScopeName AS CHARACTER FORMAT " X(60)":U 
     VIEW-AS FILL-IN 
     SIZE 51.8 BY 1.05
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Search AS CHARACTER FORMAT "X(256)":U 
     LABEL "Search &For" 
     VIEW-AS FILL-IN 
     SIZE 60 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      COBRISK SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      COBRISK.Risk_Name COLUMN-LABEL "Risk Name" FORMAT "X(45)"
            COLUMN-FONT 4
      COBRISK.Risk_No COLUMN-LABEL " Risk#" FORMAT ">>>>9" COLUMN-FGCOLOR 4 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 57.6 BY 10.43
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Risk".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.19 COL 1.8 HELP
          "Add a New User"
     B_OK AT ROW 1.19 COL 7.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 13
     B_Help AT ROW 1.19 COL 94.4 HELP
          "Help"
     LC_Scope AT ROW 1.43 COL 26.4 COLON-ALIGNED
     Lc_ScopeName AT ROW 1.43 COL 34.6 COLON-ALIGNED NO-LABEL
     Bn_Search AT ROW 2.71 COL 88.8
     LC_Search AT ROW 2.76 COL 26.4 COLON-ALIGNED HELP
          "Enter Tokens of Risk Desc. to search for and press <Enter>" DEBLANK  AUTO-RETURN 
     FILL-IN-4 AT ROW 2.91 COL 2 NO-LABEL
     HELP-BRW AT ROW 4 COL 2
     LC_Editor AT ROW 4.81 COL 60.4 HELP
          "Notes about Risk (Press Right-Mouse Button for Options)" NO-LABEL
     LC_RIPDetails AT ROW 14.62 COL 2 NO-LABEL
     LC_RIPExclusions AT ROW 14.62 COL 51.6 NO-LABEL
     "Underwriter Notes" VIEW-AS TEXT
          SIZE 22 BY .67 AT ROW 4.05 COL 60.8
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
         TITLE              = "Help on Class of Business Risks"
         COLUMN             = 25.8
         ROW                = 2.52
         HEIGHT             = 19.67
         WIDTH              = 100.2
         MAX-HEIGHT         = 19.67
         MAX-WIDTH          = 112.2
         VIRTUAL-HEIGHT     = 19.67
         VIRTUAL-WIDTH      = 112.2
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


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW FILL-IN-4 HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Search IN FRAME HELP-FRAME
   2                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR FILL-IN FILL-IN-4 IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
ASSIGN 
       LC_Editor:POPUP-MENU IN FRAME HELP-FRAME       = MENU POPUP-MENU-LC_Editor:HANDLE
       LC_Editor:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

ASSIGN 
       LC_RIPDetails:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

ASSIGN 
       LC_RIPExclusions:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Scope IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Lc_ScopeName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Search IN FRAME HELP-FRAME
   2                                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.COBRISK"
     _Options          = "NO-LOCK"
     _Where[1]         = "COBRISK.Risk_Word CONTAINS LC_LookFor"
     _FldNameList[1]   > ims.COBRISK.Risk_Name
"Risk_Name" "Risk Name" "X(45)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.COBRISK.Risk_No
"Risk_No" " Risk#" ">>>>9" "integer" ? 4 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON ALT-S OF FRAME HELP-FRAME
DO:
   RUN EXE_QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  HIDE FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Search HELP-WIN
ON CHOOSE OF Bn_Search IN FRAME HELP-FRAME /* Search */
DO:
   RUN EXE_QUERY.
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
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE COBRISK THEN DO:
      ASSIGN LC_Editor = COBRISK.Risk_Name + chr(13) + chr(10) + 
                         chr(13) + chr(10) +
                         COBRISK.Risk_Notes
             LC_RIPDetails = ""
             LC_RIPExclusions = "".
      IF LI_PathSeq > 0 THEN DO:
         FIND RICOBRSK WHERE RICOBRSK.Class_Code = P_Class
                         AND RICOBRSK.Path_Seq   = LI_PathSeq
                         AND RICOBRSK.Risk_No    = COBRISK.Risk_No NO-LOCK NO-ERROR.
         IF NOT AVAILABLE RICOBRSK THEN DO:
            ASSIGN LC_RIPExclusions = "Selected Risk is EXCLUDED From Current R/I Path: " +
                                        P_Class + "-" + STRING(LI_PathSeq, "999").
         END.
         ELSE DO:
            FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = P_Class
                            AND RIPTHRSK.Path_Seq   = LI_PathSeq
                            AND RIPTHRSK.Risk_ID = RICOBRSK.Risk_ID NO-LOCK NO-ERROR.
            IF NOT AVAILABLE RIPTHRSK THEN DO:
               ASSIGN LC_RIPExclusions = "ERROR - Could Not Find R/I Path Risk: " + STRING(RICOBRSK.Risk_ID,">>>>9") +
                                           " For R/I Path: " + P_Class + "-" + STRING(LI_PathSeq, "999").
            END.
            ELSE DO:
               ASSIGN LC_RIPDetails    = RIPTHRSK.Details
                      LC_RIPExclusions = RIPTHRSK.Exclusions.
            END.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN LC_Editor = ""
             LC_RIPDetails = ""
             LC_RIPExclusions = "".
   END.
   DISPLAY LC_Editor LC_RIPDetails LC_RIPExclusions
      WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Search HELP-WIN
ON END-ERROR OF LC_Search IN FRAME HELP-FRAME /* Search For */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Search HELP-WIN
ON LEAVE OF LC_Search IN FRAME HELP-FRAME /* Search For */
DO:
  Assign {&SELF-NAME}.
  IF {&SELF-NAME} = ? THEN {&SELF-NAME} = "".
  LC_LookFor = TRIM(LC_Search).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_And
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_And HELP-WIN
ON CHOOSE OF MENU-ITEM m_And /* And */
DO:
  DO WITH FRAME HELP-FRAME:
     ASSIGN LC_SEARCH = LC_SEARCH + " and " + LC_EDITOR:SELECTION-TEXT
            LC_SEARCH:SCREEN-VALUE = LC_SEARCH.
     APPLY "LEAVE" TO LC_SEARCH.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Copy HELP-WIN
ON CHOOSE OF MENU-ITEM m_Copy /* Copy */
DO:
 DO WITH FRAME HELP-FRAME:
   ASSIGN LC_SEARCH = LC_EDITOR:SELECTION-TEXT
          LC_SEARCH:SCREEN-VALUE = LC_EDITOR:SELECTION-TEXT.
   APPLY "LEAVE" TO LC_SEARCH.
 END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_or
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_or HELP-WIN
ON CHOOSE OF MENU-ITEM m_or /* or */
DO:
  DO WITH FRAME HELP-FRAME:
   ASSIGN LC_SEARCH = LC_SEARCH + " or " + LC_EDITOR:SELECTION-TEXT
          LC_SEARCH:SCREEN-VALUE = LC_SEARCH.
   APPLY "LEAVE" TO LC_SEARCH.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Search HELP-WIN
ON CHOOSE OF MENU-ITEM m_Search /* Search */
DO:
   RUN EXE_QUERY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
Assign LC_LookFor = "C$" + P_Class
       LC_Scope   = P_Class
       LC_Search  = "".

FIND CLOFBUS WHERE CLOFBUS.Class_Code = P_Class NO-LOCK NO-ERROR.
IF NOT AVAILABLE CLOFBUS THEN DO:
   MESSAGE "Wrong Class of Business:" P_Class.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.
ASSIGN LC_ScopeName = CLOFBUS.Class_Desc
       LI_PathSeq   = 0.
RUN insur\GetRISeq.p (P_Class, TODAY, P_UYear, OUTPUT LI_PathSeq).
IF RETURN-VALUE <> "" THEN LI_PathSeq = 0.

{help\FH-MainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN _DEFAULT-ENABLE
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
  DISPLAY LC_Scope Lc_ScopeName LC_Search FILL-IN-4 LC_Editor LC_RIPDetails 
          LC_RIPExclusions 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help Bn_Search LC_Search HELP-BRW LC_Editor 
         LC_RIPDetails LC_RIPExclusions 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EXE_QUERY HELP-WIN 
PROCEDURE EXE_QUERY :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
   DEF VAR LC_INDEX AS CHAR NO-UNDO.
   DEF VAR LC_LIST  AS CHAR NO-UNDO.
   DEF VAR I AS INT NO-UNDO.
   DEF VAR J AS INT NO-UNDO.
   DEF VAR LC_SOUND AS CHAR NO-UNDO.
   ASSIGN LC_LookFor = LC_SEARCH
          LC_LookFor = REPLACE(LC_LookFor, " or ", " ^ ")
          LC_LookFor = REPLACE(LC_LookFor, " ou ", " ^ ")
          LC_LookFor = REPLACE(LC_LookFor, " and ", " & ")
          LC_LookFor = REPLACE(LC_LookFor, " et ", " & ")
          LC_INDEX   = LC_LookFor
          LC_LIST    = "".
   {insur\AdjSrch.i LC_Index}
   ASSIGN J = NUM-ENTRIES(LC_INDEX, " ").
   DO I = 1 TO J:
       LC_WORK = ENTRY(I, LC_INDEX, " ").
       IF LC_WORK = "&" OR
          LC_WORK = "^" THEN DO:
          LC_LIST = LC_LIST + " " + LC_WORK.
       END.
       ELSE DO:   
          IF LENGTH(LC_WORK) > 2 THEN DO:
             /* RUN LIB\SOUNDEX.P(LC_WORK, OUTPUT LC_SOUND).
             LC_LIST = LC_LIST + " " + LC_SOUND. */
             LC_LIST = LC_LIST + " " + LC_WORK.
          END.
       END.
   END.
   LC_LookFor = "C$" + P_Class + " " + LC_List.        

   OPEN  QUERY HELP-BRW FOR EACH COBRISK
         WHERE COBRISK.Risk_Word CONTAINS LC_LookFor 
         NO-LOCK. /*  BY COBRISK.Risk_No. */
   LC_LookFor = LC_SEARCH.
   IF AVAILABLE COBRISK THEN DO WITH FRAME HELP-FRAME:
      GET FIRST HELP-BRW.
      ASSIGN LR_RECID = RECID({&MAIN-TABLE}).
      REPOSITION HELP-BRW TO RECID LR_RECID.
      APPLY "ENTRY" TO HELP-BRW.
      APPLY "VALUE-CHANGED" TO HELP-BRW.
   END.
   ELSE
      RETURN "ERROR".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


