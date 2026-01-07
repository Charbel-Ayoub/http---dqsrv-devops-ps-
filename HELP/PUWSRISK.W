&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\PUwSRisk.w
  Description:  Help on Path Risks
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    COBRISK
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\COBRISK.w
&SCOPED-DEFINE MAIN-TABLE       RICOBRSK
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(COBRISK.Risk_No,">>>9"))
&SCOPED-DEFINE MAIN-DESC        REPLACE(COBRISK.Risk_Name, ",", " ")
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE RICOBRSK.Class_Code = P_Class AND RICOBRSK.Path_Seq = P_Seq  NO-LOCK, ~
        EACH COBRISK OF RICOBRSK 
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        True

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW     AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_Class   AS CHAR            NO-UNDO.            /* DNC */
    DEF VAR P_Seq     AS INT  INIT 1     NO-UNDO.            /* DNC */
    DEF VAR P_Product AS CHAR INIT "FAP" NO-UNDO.        /* DNC */
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.            /* DNC */
    ASSIGN P_Class = "FAP".
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT  PARAMETER P_Class   AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_Seq     AS INT  NO-UNDO.
    DEF INPUT  PARAMETER P_Product AS CHAR  NO-UNDO.      /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_LookFor AS CHAR INIT "C$" NO-UNDO.
DEF VAR P_RiskList AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES RICOBRSK COBRISK

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW COBRISK.Risk_Name ~
(IF CAN-DO (P_RiskList, TRIM ( STRING (RICOBRSK.Risk_No, ">>>9")))  THEN "yes" ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH RICOBRSK ~
      WHERE RICOBRSK.Class_Code = P_Class ~
 AND RICOBRSK.Path_Seq = P_Seq  NO-LOCK, ~
      EACH COBRISK OF RICOBRSK NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW RICOBRSK COBRISK
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW RICOBRSK


/* Definitions for BROWSE HELP-BRW1                                     */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW1 COBRISK.Risk_Name COBRISK.Risk_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW1 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW1
&Scoped-define OPEN-QUERY-HELP-BRW1 OPEN QUERY HELP-BRW1 FOR EACH COBRISK ~
      WHERE COBRISK.Risk_Word CONTAINS LC_LookFor NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW1 COBRISK
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW1 COBRISK


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW1}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS COBRISK.Risk_Notes 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES COBRISK
&Scoped-define FIRST-ENABLED-TABLE COBRISK
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_Search ~
Bn_Search HELP-BRW HELP-BRW1 LL_Acceptable LC_Editor 
&Scoped-Define DISPLAYED-FIELDS COBRISK.Risk_Notes 
&Scoped-Define DISPLAYED-OBJECTS LC_Scope Lc_ScopeName LC_Product LC_Search ~
LL_Acceptable LC_Editor 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Scope Lc_ScopeName LC_Product 
&Scoped-define List-2 LC_Search Bn_Search 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Search 
     LABEL "&Search":L 
     SIZE 11 BY 1.14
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
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Risk"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 61.8 BY 4.52 TOOLTIP "Risk Notes"
     BGCOLOR 8 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 65.8 BY 1.05 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Scope AS CHARACTER FORMAT "XXX":U 
     LABEL "Class" 
     VIEW-AS FILL-IN 
     SIZE 10.4 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE Lc_ScopeName AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN 
     SIZE 55 BY 1.05 TOOLTIP "Class of Business"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Search AS CHARACTER FORMAT "X(256)":U 
     LABEL "Search &For" 
     VIEW-AS FILL-IN 
     SIZE 65.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Acceptable AS LOGICAL INITIAL no 
     LABEL "Acceptable under Product Strategy":L 
     VIEW-AS TOGGLE-BOX
     SIZE 49.8 BY .91
     FGCOLOR 4 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      RICOBRSK, 
      COBRISK SCROLLING.

DEFINE QUERY HELP-BRW1 FOR 
      COBRISK SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      COBRISK.Risk_Name COLUMN-LABEL "Treaty Acceptable Risk" COLUMN-FONT 4
      (IF CAN-DO (P_RiskList, TRIM ( STRING (RICOBRSK.Risk_No, ">>>9")))  THEN "yes" ELSE "") COLUMN-LABEL "Ok?" FORMAT "X(5)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 60.6 BY 9.57
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Risk".

DEFINE BROWSE HELP-BRW1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW1 HELP-WIN _STRUCTURED
  QUERY HELP-BRW1 NO-LOCK DISPLAY
      COBRISK.Risk_Name COLUMN-LABEL "Class of Business Risk" COLUMN-FONT 4
      COBRISK.Risk_No COLUMN-LABEL "Risk#" COLUMN-FGCOLOR 9 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 61.8 BY 9.57
         BGCOLOR 8 FGCOLOR 4 FONT 8 TOOLTIP "All Class of Business Risks".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.19 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.19 COL 7.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.19 COL 12.8
     LC_Scope AT ROW 1.19 COL 26.2 COLON-ALIGNED
     Lc_ScopeName AT ROW 1.19 COL 37 COLON-ALIGNED NO-LABEL
     B_Help AT ROW 1.19 COL 119.6 HELP
          "Help"
     LC_Product AT ROW 2.29 COL 26.2 COLON-ALIGNED
     LC_Search AT ROW 3.38 COL 26.2 COLON-ALIGNED HELP
          "Enter Tokens of Risk Desc. to search for and press <Enter>" DEBLANK 
     Bn_Search AT ROW 3.38 COL 114.2 HELP
          "Start Search Process"
     HELP-BRW AT ROW 4.67 COL 2.2
     HELP-BRW1 AT ROW 4.67 COL 63.4
     LL_Acceptable AT ROW 14.33 COL 75.4 HELP
          "You cannot Change this Setting."
     COBRISK.Risk_Notes AT ROW 15.33 COL 2.2 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 60.6 BY 4.52 TOOLTIP "Risk Notes"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     LC_Editor AT ROW 15.33 COL 63.4 HELP
          "Risk Notes" NO-LABEL
     "Note: OK ? Column indicates Acceptable Risks under the Selected Product." VIEW-AS TEXT
          SIZE 72 BY .71 AT ROW 14.52 COL 2.4
          FGCOLOR 3 FONT 4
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
         COLUMN             = 29.6
         ROW                = 2.29
         HEIGHT             = 19.1
         WIDTH              = 127.4
         MAX-HEIGHT         = 19.1
         MAX-WIDTH          = 127.4
         VIRTUAL-HEIGHT     = 19.1
         VIRTUAL-WIDTH      = 127.4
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
/* BROWSE-TAB HELP-BRW Bn_Search HELP-FRAME */
/* BROWSE-TAB HELP-BRW1 HELP-BRW HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Search IN FRAME HELP-FRAME
   2                                                                    */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

ASSIGN 
       LC_Editor:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Product IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Scope IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Lc_ScopeName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Search IN FRAME HELP-FRAME
   2                                                                    */
ASSIGN 
       COBRISK.Risk_Notes:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.RICOBRSK,ims.COBRISK OF ims.RICOBRSK"
     _Options          = "NO-LOCK"
     _Where[1]         = "RICOBRSK.Class_Code = P_Class
 AND RICOBRSK.Path_Seq = P_Seq "
     _FldNameList[1]   > ims.COBRISK.Risk_Name
"COBRISK.Risk_Name" "Treaty Acceptable Risk" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > "_<CALC>"
"(IF CAN-DO (P_RiskList, TRIM ( STRING (RICOBRSK.Risk_No, "">>>9"")))  THEN ""yes"" ELSE """")" "Ok?" "X(5)" ? ? ? 4 ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW1
/* Query rebuild information for BROWSE HELP-BRW1
     _TblList          = "ims.COBRISK"
     _Options          = "NO-LOCK"
     _Where[1]         = "COBRISK.Risk_Word CONTAINS LC_LookFor"
     _FldNameList[1]   > ims.COBRISK.Risk_Name
"COBRISK.Risk_Name" "Class of Business Risk" ? "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.COBRISK.Risk_No
"COBRISK.Risk_No" "Risk#" ? "integer" ? 9 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW1 */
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
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
   ASSIGN LC_Editor :VISIBLE = no.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE COBRISK THEN DO:
      LL_Acceptable = CAN-DO(P_RiskList,TRIM(STRING(RICOBRSK.Risk_No,">>>9"))). 
      DISPLAY COBRISK.Risk_Notes
              LL_Acceptable
         WITH FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW1
&Scoped-define SELF-NAME HELP-BRW1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW1 HELP-WIN
ON DEFAULT-ACTION OF HELP-BRW1 IN FRAME HELP-FRAME
OR ENTER OF HELP-BRW1 IN FRAME HELP-FRAME
DO:
   DEF VAR LR_COBRecid AS RECID NO-UNDO.
   FIND RICOBRSK WHERE RICOBRSK.Class_Code = P_Class
                   AND RICOBRSK.Path_Seq   = P_Seq
                   AND RICOBRSK.Risk_No    = COBRISK.Risk_No NO-LOCK NO-ERROR.

   IF NOT AVAILABLE RICOBRSK THEN DO:
      MESSAGE "Risk: " + COBRISK.Risk_Name SKIP
              "is Excluded from R/I Path.".
      RETURN NO-APPLY.
   END.
   LR_COBRecid = RECID(RICOBRSK).
   REPOSITION HELP-BRW TO RECID LR_COBRecid.
   APPLY "ENTRY" TO HELP-BRW.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW1 HELP-WIN
ON ENTRY OF HELP-BRW1 IN FRAME HELP-FRAME
DO:
   LL_Acceptable:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW1 HELP-WIN
ON VALUE-CHANGED OF HELP-BRW1 IN FRAME HELP-FRAME
DO:
   IF AVAILABLE COBRISK THEN DO:
      ASSIGN LC_Editor = COBRISK.Risk_Notes.
      DISPLAY LC_Editor
         WITH FRAME HELP-FRAME.
   END.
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


&Scoped-define SELF-NAME LL_Acceptable
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Acceptable HELP-WIN
ON VALUE-CHANGED OF LL_Acceptable IN FRAME HELP-FRAME /* Acceptable under Product Strategy */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
Assign HELP-WIN:STATUS-AREA-FONT = 4
       LC_LookFor = "C$" + P_Class
       LC_Scope   = P_Class
       LC_Search  = "".
FIND PRODUCT WHERE PRODUCT.Product  = P_Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN DO:
   MESSAGE "Product: [" P_Product + "] Not Found!".
   RETURN "ERROR".
END.
FIND PRODRI  WHERE PRODRI.Product    = P_Product 
               AND PRODRI.Class_Code = P_Class  NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODRI THEN DO:
   MESSAGE "Product Strategy: [" P_Product + "-" + P_Class + "] Not Found!".
   RETURN "ERROR".
END.
FIND CLOFBUS WHERE CLOFBUS.Class_Code = P_Class NO-LOCK NO-ERROR.
IF NOT AVAILABLE CLOFBUS THEN DO:
   MESSAGE "Erong Class of Business".
   RETURN "ERROR".
END.
ASSIGN LC_Product   = PRODUCT.Prod_Desc
       LC_ScopeName = CLOFBUS.Class_Desc
       P_RiskList   = PRODRI.RiskList.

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
  DISPLAY LC_Scope Lc_ScopeName LC_Product LC_Search LL_Acceptable LC_Editor 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE COBRISK THEN 
    DISPLAY COBRISK.Risk_Notes 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_Search Bn_Search HELP-BRW HELP-BRW1 
         LL_Acceptable COBRISK.Risk_Notes LC_Editor 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EXE_QUERY HELP-WIN 
PROCEDURE EXE_QUERY :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
   DEF VAR LC_INDEX AS CHAR NO-UNDO.
   DEF VAR LC_LIST  AS CHAR NO-UNDO.
   DEF VAR I AS INT NO-UNDO.
   DEF VAR J AS INT NO-UNDO.
   DEF VAR LL_Wild  AS LOG NO-UNDO. 
   DEF VAR LC_SOUND AS CHAR NO-UNDO.
   ASSIGN LC_LookFor = LC_SEARCH
          LC_LookFor = REPLACE(LC_LookFor, " or ", " ^ ")
          LC_LookFor = REPLACE(LC_LookFor, " and ", " & ")
          LC_INDEX = LC_LookFor
          LC_LIST  = "".
   {insur\AdjSrch.i LC_INDEX}
   ASSIGN J = NUM-ENTRIES(LC_INDEX, " ").
   DO I = 1 TO J:
       LC_WORK = ENTRY(I, LC_INDEX, " ").
       IF LC_WORK = "&" OR
          LC_WORK = "^" THEN DO:
          LC_LIST = LC_LIST + " " + LC_WORK.
       END.
       ELSE DO:   
          IF LENGTH(LC_WORK) > 2 THEN DO:
             /* IF INDEX(LC_Work, "*")  > 0 THEN
                ASSIGN LC_WORK = REPLACE(LC_WORK, "*", "")
                       LL_Wild = yes.
             ELSE LL_Wild = no.
             RUN LIB\SOUNDEX.P(LC_WORK, OUTPUT LC_SOUND).
             ASSIGN LC_Sound = LC_Sound + (IF LL_Wild THEN "*" ELSE "")
                    LC_LIST = LC_LIST + " " + LC_SOUND.*/
             ASSIGN LC_LIST = LC_LIST + " " + LC_WORK.
          END.
       END.
   END.
   LC_LookFor = "C$" + P_Class + " " + LC_List.        

   OPEN  QUERY HELP-BRW1 FOR EACH COBRISK
         WHERE COBRISK.Risk_Word CONTAINS LC_LookFor 
         NO-LOCK. /*  BY COBRISK.Risk_No. */
   LC_LookFor = LC_SEARCH.
   IF AVAILABLE COBRISK THEN DO WITH FRAME HELP-FRAME:
      GET FIRST HELP-BRW1.
      ASSIGN LR_RECID = RECID(COBRISK).
      REPOSITION HELP-BRW1 TO RECID LR_RECID.
      APPLY "ENTRY" TO HELP-BRW1.
      APPLY "VALUE-CHANGED" TO HELP-BRW1.
   END.
   ELSE
      RETURN "ERROR".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


