&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Arrhes.w
  Description:  Help on Arrhes Table
   Parameters:  P_FILTER/INPUT    
       Author:  Nabil J. Salloum
      Created:  09/15/95 -  7:39 pm

------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    ARRHES
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    acc\arrhes.w
&SCOPED-DEFINE MAIN-TABLE       ARRHES
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(ARRHES.Pol_SerNo,">>>>>>>>9"))
&SCOPED-DEFINE MAIN-DESC        ARRHES.FromName
&SCOPED-DEFINE NO-FIND-KEY      yes
&SCOPED-DEFINE WHERE-CLAUSE     WHERE ARRHES.Status_Code = LC_Status NO-LOCK, EACH CURRENCY OF ARRHES NO-LOCK, ~
EACH UNPAID WHERE UNPAID.ReferCode = "PAR#" AND UNPAID.Serial = ARRHES.Pol_SerNo AND UNPAID.Prm_Status = LC_Status
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS CHAR            NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR LC_Status AS CHAR INIT "U" NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ARRHES CURRENCY UNPAID

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW ~
ARRHES.Product +  "/"  +  Trim(String(ARRHES.Proposal,">>>>>>>9") ) ~
ARRHES.ArrSeq ENTRY(1,ARRHES.FromName,"|") ~
CURRENCY.Cur_Short +  " "  +  Trim(String(ARRHES.FC_Amount, "->>>,>>>,>>9.99<" )) ~
(IF ARRHES.CFYear > 0 THEN (STRING (ARRHES.CFYear,"9999")  +  "/" +  substr(String (ARRHES.CFDocNo,"99999999999"),1,4) + "-" + substr(String (ARRHES.CFDocNo,"99999999999"),5)) ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH ARRHES ~
      WHERE ARRHES.Status_Code = LC_Status NO-LOCK, ~
      EACH CURRENCY OF ARRHES NO-LOCK, ~
      EACH UNPAID WHERE UNPAID.ReferCode = ARRHES.FromName ~
  AND UNPAID.SerialNo = ARRHES.Pol_SerNo ~
  AND UNPAID.Prm_Status = ARRHES.Product NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW ARRHES CURRENCY UNPAID
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW ARRHES


/* Definitions for FRAME HELP-FRAME                                     */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help CB_Status ~
HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS ARRHES.Product ARRHES.Policy_No ~
ARRHES.Agt_Code ARRHES.Pol_SerNo ARRHES.PIN 
&Scoped-Define DISPLAYED-OBJECTS CB_Status LC_ProdName LC_AgtName ~
LC_PINName LC_ArrNotes LC_UnpStatus 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 ARRHES.Product LC_ProdName ARRHES.Policy_No ~
ARRHES.Agt_Code LC_AgtName ARRHES.Pol_SerNo ARRHES.PIN LC_PINName ~
LC_ArrNotes LC_UnpStatus 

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
     SIZE 5.6 BY 1.38 TOOLTIP "Add New G/L Detail A/c".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected G/L Detail A/c"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Status AS CHARACTER FORMAT "X(256)":U INITIAL "Unpaid" 
     LABEL "Status" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Unpaid","Paid","Waiting","Cancelled" 
     SIZE 24.8 BY 1.05 TOOLTIP "Select Status"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_AgtName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ArrNotes AS CHARACTER FORMAT "X(256)":U 
     LABEL "Notes" 
     VIEW-AS FILL-IN 
     SIZE 74.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ProdName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 61.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UnpStatus AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 20.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      ARRHES, 
      CURRENCY, 
      UNPAID SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      ARRHES.Product +  "/"  +  Trim(String(ARRHES.Proposal,">>>>>>>9") ) COLUMN-LABEL "Proposal no." FORMAT "X(19)"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15
      ARRHES.ArrSeq
      ENTRY(1,ARRHES.FromName,"|") COLUMN-LABEL "Paid by" FORMAT "X(35)"
            COLUMN-FONT 4
      CURRENCY.Cur_Short +  " "  +  Trim(String(ARRHES.FC_Amount, "->>>,>>>,>>9.99<" )) COLUMN-LABEL "Down Payment" FORMAT "X(22)"
      (IF ARRHES.CFYear > 0 THEN (STRING (ARRHES.CFYear,"9999")  +  "/" +  substr(String (ARRHES.CFDocNo,"99999999999"),1,4) + "-" + substr(String (ARRHES.CFDocNo,"99999999999"),5)) ELSE "") COLUMN-LABEL "A/c Document no" FORMAT "X(20)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 110 BY 8.71
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Down Payment on Proposals".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.8 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 13
     B_Help AT ROW 1.14 COL 106.4 HELP
          "Help"
     CB_Status AT ROW 1.29 COL 45.2 COLON-ALIGNED HELP
          "Select Status of your Query"
     HELP-BRW AT ROW 2.67 COL 2
     ARRHES.Product AT ROW 11.57 COL 11.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 9 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_ProdName AT ROW 11.57 COL 25.2 COLON-ALIGNED NO-LABEL
     ARRHES.Policy_No AT ROW 11.57 COL 94.8 COLON-ALIGNED FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.1
          BGCOLOR 7 FGCOLOR 14 
     ARRHES.Agt_Code AT ROW 12.67 COL 11.8 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_AgtName AT ROW 12.67 COL 25.2 COLON-ALIGNED NO-LABEL
     ARRHES.Pol_SerNo AT ROW 12.71 COL 94.8 COLON-ALIGNED
          LABEL "s/n"
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          FGCOLOR 0 
     ARRHES.PIN AT ROW 13.76 COL 11.8 COLON-ALIGNED
          LABEL "Payer PIN" FORMAT ">>>>>>>>"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_PINName AT ROW 13.76 COL 25.2 COLON-ALIGNED NO-LABEL
     LC_ArrNotes AT ROW 14.86 COL 11.8 COLON-ALIGNED
     LC_UnpStatus AT ROW 14.86 COL 88.4 COLON-ALIGNED NO-LABEL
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
         TITLE              = "Help on Down Payment on Proposals"
         COLUMN             = 34.6
         ROW                = 3.81
         HEIGHT             = 15.24
         WIDTH              = 113
         MAX-HEIGHT         = 30.95
         MAX-WIDTH          = 159.8
         VIRTUAL-HEIGHT     = 30.95
         VIRTUAL-WIDTH      = 159.8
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
/* BROWSE-TAB HELP-BRW CB_Status HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR FILL-IN ARRHES.Agt_Code IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN LC_AgtName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_ArrNotes IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_ProdName IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_UnpStatus IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN ARRHES.PIN IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN ARRHES.Policy_No IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN ARRHES.Pol_SerNo IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN ARRHES.Product IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.ARRHES,ims.CURRENCY OF ims.ARRHES,ims.UNPAID WHERE ims.ARRHES ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "ARRHES.Status_Code = LC_Status"
     _JoinCode[3]      = "UNPAID.ReferCode = ARRHES.FromName
  AND UNPAID.SerialNo = ARRHES.Pol_SerNo
  AND UNPAID.Prm_Status = ARRHES.Product"
     _FldNameList[1]   > "_<CALC>"
"ARRHES.Product +  ""/""  +  Trim(String(ARRHES.Proposal,"">>>>>>>9"") )" "Proposal no." "X(19)" ? 15 4 ? ? ? ? no ?
     _FldNameList[2]   = ims.ARRHES.ArrSeq
     _FldNameList[3]   > "_<CALC>"
"ENTRY(1,ARRHES.FromName,""|"")" "Paid by" "X(35)" ? ? ? 4 ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"CURRENCY.Cur_Short +  "" ""  +  Trim(String(ARRHES.FC_Amount, ""->>>,>>>,>>9.99<"" ))" "Down Payment" "X(22)" ? ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"(IF ARRHES.CFYear > 0 THEN (STRING (ARRHES.CFYear,""9999"")  +  ""/"" +  substr(String (ARRHES.CFDocNo,""99999999999""),1,4) + ""-"" + substr(String (ARRHES.CFDocNo,""99999999999""),5)) ELSE """")" "A/c Document no" "X(20)" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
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


&Scoped-define SELF-NAME CB_Status
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Status HELP-WIN
ON VALUE-CHANGED OF CB_Status IN FRAME HELP-FRAME /* Status */
DO:
   ASSIGN {&SELF-NAME}
          LC_Status = SUBSTR(CB_Status,1,1).
   OPEN QUERY HELP-BRW
          FOR EACH ARRHES NO-LOCK,
              EACH CURRENCY OF ARRHES NO-LOCK,
              EACH UNPAID WHERE UNPAID.ReferCode = "PAR#" 
                            AND UNPAID.Serial = ARRHES.Pol_SerNo 
                            AND UNPAID.Prm_Status = LC_Status NO-LOCK.
   DISPLAY HELP-BRW 
      WITH FRAME HELP-FRAME.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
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
  IF AVAILABLE ARRHES THEN DO:
     IF ARRHES.PIN > 0 THEN
        RUN lib\GetPName.p (ARRHES.PIN, no, OUTPUT LC_PINName).
     ELSE
        LC_PINName = "".
     IF ARRHES.Agt_Code <> "" THEN
        RUN lib\GetAName.p (ARRHES.Agt_Code, no, OUTPUT LC_AgtName).
     ELSE
        LC_AgtName = "".
     IF ARRHES.Product = "" THEN
        LC_ProdName = "Down Payment on Person".
     ELSE 
        RUN lib\GetProd.p(ARRHES.Product, no, OUTPUT LC_ProdName).
     IF NUM-ENTRIES(ARRHES.FromName, "|") > 1 THEN
        LC_ArrNotes = ENTRY(2,ARRHES.FromName, "|").
     LC_UnpStatus = ENTRY(INDEX("CPUW", UNPAID.Prm_Status) + 1, "Unknown,Cancelled,Paid,Unpaid,Waiting").
     DISPLAY {&LIST-1}
        WITH FRAME HELP-FRAME.
  END.
  ELSE DO:
     ASSIGN LC_PINName = ""
            LC_AgtName = ""
            LC_ProdName = ""
            LC_ArrNotes = ""
            LC_UnpStatus = "".
  END.
  DISPLAY LC_PINName
          LC_AgtName
          LC_ProdName
     WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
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
  DISPLAY CB_Status LC_ProdName LC_AgtName LC_PINName LC_ArrNotes LC_UnpStatus 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE ARRHES THEN 
    DISPLAY ARRHES.Product ARRHES.Policy_No ARRHES.Agt_Code ARRHES.Pol_SerNo 
          ARRHES.PIN 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help CB_Status HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


