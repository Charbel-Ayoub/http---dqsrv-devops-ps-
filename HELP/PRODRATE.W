&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\ProdRate.w
  Description:  Help on Product Template Rates
   Parameters:  
       Author:  Nabil J. Salloum
      Created:  August 8, 1996
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    PRODRATE
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\PRODRATE.w
&SCOPED-DEFINE MAIN-TABLE       PRODRATE
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(PRODRATE.SeqNo,">>>>>>>>9"))
&SCOPED-DEFINE MAIN-DESC        PRODRATE.RatesDesc
&SCOPED-DEFINE WHERE-CLAUSE     WHERE PRODRATE.WIndexField CONTAINS LC_Search
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_Product AS CHAR INIT "FAP" NO-UNDO.
    DEF VAR P_RiskID  AS INT  INIT 2     NO-UNDO.
    DEF VAR P_3rdUW   AS LOG  INIT yes   NO-UNDO.
    DEF VAR P_NEW     AS LOG  INIT no    NO-UNDO.           /* DNC */
    DEF VAR P_RETURN  AS CHAR            NO-UNDO.           /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_Product AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER P_RiskID  AS INT  NO-UNDO.
    DEF INPUT  PARAMETER P_3rdUW   AS LOG  NO-UNDO.
    DEF INPUT  PARAMETER P_NEW     AS LOG  NO-UNDO.         /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.    /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF WORK-TABLE SMARATES NO-UNDO LIKE SMARATES.
DEF VAR LC_Search       AS CHAR     NO-UNDO.
DEF VAR LC_MainCoB      AS CHAR     NO-UNDO.
DEF VAR LC_CurCode      AS CHAR     NO-UNDO.
DEF VAR PRODRATE-REC    AS RECID    NO-UNDO.
DEF VAR LC_Message      AS CHAR     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODRATE SMARATES

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW PRODRATE.RatesDesc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH PRODRATE ~
      WHERE PRODRATE.WIndexField CONTAINS LC_Search NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW PRODRATE
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW PRODRATE


/* Definitions for BROWSE RATES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RATES-BRW SMARATES.CvrName SMARATES.SumIns ~
IF (SMARATES.Rate > 0) THEN (trim(string(SMARATES.Rate,">>9.999"))) ELSE ("") ~
SMARATES.Premium 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RATES-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-RATES-BRW
&Scoped-define OPEN-QUERY-RATES-BRW OPEN QUERY RATES-BRW FOR EACH SMARATES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RATES-BRW SMARATES
&Scoped-define FIRST-TABLE-IN-QUERY-RATES-BRW SMARATES


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_Delete B_OK B_Cancel B_Help LC_Token ~
HELP-BRW LC_Notes RATES-BRW SEL-RISKS LC_DedType LL_Excluded 
&Scoped-Define DISPLAYED-OBJECTS LC_Product LC_RiskatHand LC_Token LC_Notes ~
SEL-RISKS LC_DedType LI_DedPct LI_DedMin LL_Excluded LC_CYNotes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Product 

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

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U NO-FOCUS
     LABEL "Delete":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Delete Selected Rates Table".

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "&Help":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_NEW 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U NO-FOCUS
     LABEL "Edit Table Data":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Edit Table Name, Notes and Risks".

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Table"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Notes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 56.4 BY 7 TOOLTIP "Selected Table Underwriting Notes"
     BGCOLOR 15 FGCOLOR 7 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CYNotes AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 49.8 BY 1.05 TOOLTIP "Attention!"
     BGCOLOR 8 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 42.8 BY 1.24 TOOLTIP "Insurance Product"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_RiskatHand AS CHARACTER FORMAT "X(256)":U 
     LABEL "Risk" 
     VIEW-AS FILL-IN 
     SIZE 44.4 BY 1.05 TOOLTIP "Risk at Hand"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Token AS CHARACTER FORMAT "X(50)":U 
     LABEL "&Search for" 
     VIEW-AS FILL-IN 
     SIZE 96.8 BY 1.05 TOOLTIP "Enter one or mor Token(s) to Search for"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_DedMin AS INTEGER FORMAT ">>>,>>>,>>>":U INITIAL 0 
     LABEL "Minimum Deductible" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13.8 BY 1.05 TOOLTIP "Minimum Deductible Amount"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_DedPct AS INTEGER FORMAT ">9 %":U INITIAL 0 
     LABEL "%Claim" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 8.4 BY 1.05 TOOLTIP "Deductible as a % of Claim Amount"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_DedType AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "No Deductible", "0",
"Any One Claim", "1",
"%Sum Insured", "2"
     SIZE 24.6 BY 2.62 TOOLTIP "Selected Coverage Deductible"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 33.2 BY 1.57.

DEFINE VARIABLE SEL-RISKS AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG 
     SCROLLBAR-HORIZONTAL SCROLLBAR-VERTICAL 
     SIZE 33.2 BY 9 TOOLTIP "Selected Table Acceptable Risks"
     BGCOLOR 14 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Excluded AS LOGICAL INITIAL no 
     LABEL "Excluded Risk" 
     VIEW-AS TOGGLE-BOX
     SIZE 24 BY 1.05 TOOLTIP "If Checked, then Risk @ Hand is Not Covered"
     FGCOLOR 12 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      PRODRATE SCROLLING.

DEFINE QUERY RATES-BRW FOR 
      SMARATES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      PRODRATE.RatesDesc COLUMN-LABEL "Rates Table Description"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 59.6 BY 7
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Rates Table".

DEFINE BROWSE RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RATES-BRW HELP-WIN _STRUCTURED
  QUERY RATES-BRW NO-LOCK DISPLAY
      SMARATES.CvrName COLUMN-LABEL "Coverage Description" FORMAT "X(37)"
            COLUMN-FONT 4
      SMARATES.SumIns FORMAT ">>>,>>>,>>>,>>>"
      IF (SMARATES.Rate > 0) THEN (trim(string(SMARATES.Rate,">>9.999"))) ELSE ("") COLUMN-LABEL "Rate/mil"
      SMARATES.Premium
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 82.4 BY 7.86
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Selected Table Defined Rates".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New User"
     B_Delete AT ROW 1.14 COL 7.2 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 12.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 18
     LC_Product AT ROW 1.19 COL 22 COLON-ALIGNED NO-LABEL
     LC_RiskatHand AT ROW 1.29 COL 71.6 COLON-ALIGNED
     B_Help AT ROW 2.43 COL 112.4 HELP
          "Help"
     LC_Token AT ROW 2.52 COL 13.4 COLON-ALIGNED HELP
          "Enter Token(s) to Search for" DEBLANK  AUTO-RETURN 
     HELP-BRW AT ROW 3.76 COL 1.4
     LC_Notes AT ROW 3.76 COL 61.6 NO-LABEL
     RATES-BRW AT ROW 10.86 COL 1.4 HELP
          "Coverage Sum Insured, Rate, Premium and Deductible"
     SEL-RISKS AT ROW 10.86 COL 84.6 NO-LABEL
     LC_DedType AT ROW 18.91 COL 1.6 NO-LABEL
     LI_DedPct AT ROW 18.91 COL 34.6 COLON-ALIGNED
     LI_DedMin AT ROW 18.91 COL 68 COLON-ALIGNED
     LL_Excluded AT ROW 20.24 COL 89.6
     LC_CYNotes AT ROW 20.52 COL 32 COLON-ALIGNED NO-LABEL
     RECT-1 AT ROW 20 COL 84.6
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
         TITLE              = "Selecting Product Rates Table"
         COLUMN             = 30
         ROW                = 2.29
         HEIGHT             = 20.76
         WIDTH              = 117.4
         MAX-HEIGHT         = 26
         MAX-WIDTH          = 117.4
         VIRTUAL-HEIGHT     = 26
         VIRTUAL-WIDTH      = 117.4
         RESIZE             = no
         SCROLL-BARS        = no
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
/* BROWSE-TAB HELP-BRW LC_Token HELP-FRAME */
/* BROWSE-TAB RATES-BRW LC_Notes HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR FILL-IN LC_CYNotes IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Notes:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Product IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_RiskatHand IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_DedMin IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_DedPct IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.PRODRATE"
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODRATE.WIndexField CONTAINS LC_Search"
     _FldNameList[1]   > ims.PRODRATE.RatesDesc
"PRODRATE.RatesDesc" "Rates Table Description" ? "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RATES-BRW
/* Query rebuild information for BROWSE RATES-BRW
     _TblList          = "ims.SMARATES"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.SMARATES.CvrName
"CvrName" "Coverage Description" "X(37)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.SMARATES.SumIns
"SumIns" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"IF (SMARATES.Rate > 0) THEN (trim(string(SMARATES.Rate,"">>9.999""))) ELSE ("""")" "Rate/mil" ? ? ? ? ? ? ? ? no ?
     _FldNameList[4]   = ims.SMARATES.Premium
     _Query            is NOT OPENED
*/  /* BROWSE RATES-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME HELP-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-FRAME HELP-WIN
ON END-ERROR OF FRAME HELP-FRAME
DO:
  {help\FH-Cancl.i}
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


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete HELP-WIN
ON CHOOSE OF B_Delete IN FRAME HELP-FRAME /* Delete */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to Delete The Rates Table" SKIP(1)
           "Named:" PRODRATE.RatesDesc + "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   FIND PRODRATE WHERE RECID(PRODRATE) = PRODRATE-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE PRODRATE THEN DO:
      MESSAGE "Rates Table is Locked by Another User" SKIP
              "Please try Sometimes later."
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_Message = "*** DELETE U/W Rates Table: " + 
                        PRODRATE.Product + "/" + TRIM(STRING(PRODRATE.SeqNo, ">>>>>>>>9")) +
                        REPLACE(PRODRATE.RatesDesc, ",", " ") + " ***".
   DELETE PRODRATE.
   RUN SysLog IN DQ-LIB1 (LC_Message).
   OPEN QUERY HELP-BRW
          FOR EACH PRODRATE {&WHERE-CLAUSE} NO-LOCK.
   APPLY "ENTRY" TO HELP-BRW.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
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
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME /* Edit Table Data */
DO:
   RUN EditTable.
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
  IF LL_Excluded THEN DO:
     IF P_3rdUW THEN 
        LC_Work = "This is Just a WARNING, Table will be Loaded".
     ELSE
        LC_Work = "".
     MESSAGE "You May Not Select this Table Since" SKIP
             "it Does Not Cover the Risk at Hand!" SKIP(1)
             LC_Work SKIP
        VIEW-AS ALERT-BOX WARNING.
     IF NOT P_3rdUW THEN
        RETURN NO-APPLY.
  END.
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
   DEF VAR LI_Nbr   AS INT    NO-UNDO.
   DEF VAR i        AS INT    NO-UNDO.
   DEF VAR LC_Cover AS CHAR   NO-UNDO.
   DEF VAR LC_SeqNo AS CHAR   NO-UNDO.
   DEF VAR LC_Risks AS CHAR   NO-UNDO.

   IF AVAILABLE PRODRATE THEN DO:
      ASSIGN B_NEW:SENSITIVE    = P_3rdUW
             B_Delete:SENSITIVE = P_3rdUW
             LC_SeqNo     = TRIM(STRING(PRODRATE.SeqNo,">>>>>>>>9"))
             LC_Cover     = TRIM(STRING(P_RiskID,">>>9"))
             LL_Excluded  = NOT CAN-DO(PRODRATE.RisksList, LC_Cover)
             PRODRATE-REC = RECID(PRODRATE).
      FIND FIRST SMARATES WHERE SMARATES.FieldID = LC_SeqNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SMARATES THEN DO:
         LI_Nbr = NUM-ENTRIES(PRODRATE.CvrList).
         DO i = 1 TO LI_Nbr:
            ASSIGN LC_Cover = ENTRY(i, PRODRATE.CvrList).
            FIND COVERAGE WHERE COVERAGE.Cover = LC_Cover NO-LOCK NO-ERROR.
              IF NOT AVAILABLE COVERAGE THEN NEXT.
            FIND PRODTMPL WHERE PRODTMPL.Product = P_Product
                            AND PRODTMPL.Str_No  = PRODSTR.Str_No
                            AND PRODTMPL.Cover   = LC_Cover NO-LOCK NO-ERROR.
              IF NOT AVAILABLE PRODTMPL THEN NEXT.
            CREATE SMARATES.
            ASSIGN SMARATES.FieldID = LC_SeqNo
                   SMARATES.Cover   = LC_Cover
                   SMARATES.CvrName = COVERAGE.Eng_Desc
                   SMARATES.SumIns  = DECIMAL(ENTRY(i, PRODRATE.SIList))
                   SMARATES.DedType =         ENTRY(i, PRODRATE.DedTypeList)
                   SMARATES.DedPct  = INTEGER(ENTRY(i, PRODRATE.DedPctList))
                   SMARATES.DedMin  = INTEGER(ENTRY(i, PRODRATE.DedMinList)).
           IF PRODTMPL.Prem_Type = "2" THEN DO:
              ASSIGN SMARATES.Premium = DECIMAL(ENTRY(i, PRODRATE.RateList)).
              IF SMARATES.SumIns > 0 THEN
                 ASSIGN SMARATES.Rate = ROUND(SMARATES.Premium * 1000 / SMARATES.SumIns, 3).
              ELSE
                 ASSIGN SMARATES.Rate = 0.
           END.
           ELSE DO:
              ASSIGN SMARATES.Rate    = DECIMAL(ENTRY(i, PRODRATE.RateList)).
              IF SMARATES.SumIns > 0 THEN
                 ASSIGN SMARATES.Premium = ROUND(SMARATES.SumIns * SMARATES.Rate / 1000, 2).
              ELSE
                 ASSIGN SMARATES.Premium = 0.
           END.
         END.
      END.
      ASSIGN LC_Risks = ""
             LI_Nbr = NUM-ENTRIES(PRODRATE.RisksList).
      DO i = 1 TO LI_Nbr:
         LC_Cover = ENTRY(i, PRODRATE.RisksList).
         IF LC_Cover = "*" THEN
            LC_Risks = LC_Risks + "," + "**** - All Risk Categories".
         ELSE DO:
            FIND COBRISK WHERE COBRISK.Class_Code = LC_MainCob
                           AND COBRISK.Risk_No    = INTEGER(LC_Cover) NO-LOCK NO-ERROR.
            IF NOT AVAILABLE COBRISK THEN
               ASSIGN LC_Risks = LC_Risks + "," + 
                                 STRING(INTEGER(LC_Cover),"9999") +
                                 " - *** Risk Not Found! ***".
            ELSE
               ASSIGN LC_Risks = LC_Risks + "," + 
                                 STRING(INTEGER(LC_Cover),"9999") + " - " +
                                 COBRISK.Risk_Name.
         END.
      END.
      ASSIGN SEL-RISKS:LIST-ITEMS = SUBSTR(LC_Risks,2)
             SEL-RISKS = ENTRY(1,SEL-RISKS:LIST-ITEMS).
      OPEN QUERY RATES-BRW
             FOR EACH SMARATES WHERE SMARATES.FieldID = LC_SeqNo NO-LOCK.
      ASSIGN LC_Notes = PRODRATE.RatesNotes.
      APPLY "VALUE-CHANGED" TO RATES-BRW.
   END.
   ELSE DO:
      ASSIGN B_NEW:SENSITIVE    = no
             B_Delete:SENSITIVE = no.
      OPEN QUERY RATES-BRW
             FOR EACH SMARATES WHERE SMARATES.FieldID = ? NO-LOCK.
      ASSIGN LC_Notes = ""
             SEL-RISKS:LIST-ITEMS = ""
             SEL-RISKS = "".
   END.
   DISPLAY LC_Notes 
           LL_Excluded
      WITH FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DedType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType HELP-WIN
ON VALUE-CHANGED OF LC_DedType IN FRAME HELP-FRAME
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Token
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Token HELP-WIN
ON LEAVE OF LC_Token IN FRAME HELP-FRAME /* Search for */
DO:
   ASSIGN {&SELF-NAME}
          LC_Search = "($" + P_Product + ") " + {&SELF-NAME}.
   OPEN QUERY HELP-BRW
          FOR EACH PRODRATE WHERE PRODRATE.WIndexField CONTAINS LC_Search NO-LOCK.
   IF AVAILABLE PRODRATE THEN DO:
      GET FIRST HELP-BRW NO-LOCK.
      REPOSITION HELP-BRW TO RECID RECID(PRODRATE) NO-ERROR.
      APPLY "VALUE-CHANGED" TO HELP-BRW.
      APPLY "ENTRY" TO HELP-BRW.
   END.
   ELSE DO:
      OPEN QUERY RATES-BRW
             FOR EACH SMARATES WHERE SMARATES.SumIns = ? NO-LOCK.
      MESSAGE "No Rates Table was Found with Entered Token(s)!"
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Token HELP-WIN
ON RETURN OF LC_Token IN FRAME HELP-FRAME /* Search for */
DO:
   APPLY "LEAVE" TO SELF.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Excluded
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Excluded HELP-WIN
ON VALUE-CHANGED OF LL_Excluded IN FRAME HELP-FRAME /* Excluded Risk */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RATES-BRW
&Scoped-define SELF-NAME RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW HELP-WIN
ON VALUE-CHANGED OF RATES-BRW IN FRAME HELP-FRAME
DO:
  IF AVAILABLE SMARATES THEN DO:
     ASSIGN LC_DedType = SMARATES.DedType
            LI_DedPct  = SMARATES.DedPct
            LI_DedMin  = SMARATES.DedMin.
     DISPLAY LC_DedType LI_DedPct LI_DedMin
        WITH FRAME HELP-FRAME.
  END.
  ELSE DO:
     HIDE LC_DedType LI_DedPct LI_DedMin
       IN FRAME HELP-FRAME.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
FIND PRODUCT WHERE PRODUCT.Product = P_Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
ASSIGN LC_Product = PRODUCT.Prod_Desc
       LC_Search  = "$" + P_Product.
FIND FIRST PRODSTR WHERE PRODSTR.Product = P_Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
RUN lib\GetCYDes.p (PRODUCT.CUr_Code, no, OUTPUT LC_CurCode).
ASSIGN LC_CurCode = ENTRY(2,LC_CurCode).

FIND FIRST PRODRI WHERE PRODRI.Product = P_Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODRI THEN RETURN "ERROR".
ASSIGN LC_MainCoB = PRODRI.Class_Code.
FIND COBRISK WHERE COBRISK.Class_Code = LC_MainCob
               AND COBRISK.Risk_No    = P_RiskID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE COBRISK THEN DO:
     MESSAGE "You Must Define Risk Category First!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
ASSIGN LC_RiskatHand = COBRISK.Risk_Name
       LL_Excluded = no
       LC_CYNotes  = "Note: All Sum Insureds and Premium are in " + LC_CurCode.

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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditTable HELP-WIN 
PROCEDURE EditTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_TableName    AS CHAR NO-UNDO.
DEF VAR LC_TableNotes   AS CHAR NO-UNDO.
DEF VAR LC_RisksList    AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.

DO WITH FRAME HELP-FRAME:
   ASSIGN LC_TableName  = PRODRATE.RatesDesc
          LC_TableNotes = PRODRATE.RatesNotes 
          LC_RisksList  = PRODRATE.RisksList.
   /* Get Rates Table Name */
   RUN util\InpChar.w ("Rates Table Description","Enter Tables Description", "X(50)",
                       "Enter Description (Token(s)) that will help you later" +
                       chr(13) + chr(10) + "to identify this Rates Table.",
                       INPUT-OUTPUT LC_TableName,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
   IF LC_TableName = "" THEN DO:
      MESSAGE "Rates Table Description cannot be Empty!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

    /* Get u/w Notes */
    RUN util\InpEdit.w ("Rates Table Underwriting Notes (Optional)",
                        "Enter any Underwriting Notes that may be Helpful when Using this Rates Table.",
                        INPUT-OUTPUT LC_TableNotes,
                        INPUT-OUTPUT LL_Work).
    IF LL_Work THEN RETURN "".
    IF LENGTH(LC_TableNotes) > 1000 THEN DO:
       MESSAGE "Notes are too long (more than 1K), Only" SKIP
               "the first 1,000 Characters will be Saved." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       ASSIGN LC_TableNotes = SUBSTR(LC_TableNotes,1,1000).
    END.
     
    /* Get Risks List */
    REPEAT:
       RUN help\CoBRiskM.w (no, LC_MainCOB, INPUT-OUTPUT LC_RisksList).
       IF NUM-ENTRIES(LC_RisksList) > 0 THEN LEAVE.
       LL_Work = no.
       MESSAGE "You should Specify the Risk Categories" SKIP
               "to which the Rates you're Saving apply" SKIP(1)
               "Would you like to Retry Selecting Risks?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work IN WINDOW ACTIVE-WINDOW.
       IF NOT LL_Work THEN DO:
          MESSAGE "Your Changes were Not Saved."
             VIEW-AS ALERT-BOX INFORMATION.
          RETURN "ERROR".
       END.
    END.
    FIND PRODRATE WHERE RECID(PRODRATE) = PRODRATE-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE PRODRATE THEN DO:
       MESSAGE "Rates Table is Locked by Another User" SKIP
               "Please try Sometimes later."
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.
    
    ASSIGN PRODRATE.RatesDesc   = LC_TableName
           PRODRATE.RatesNotes  = LC_TableNotes
           PRODRATE.RisksList   = LC_RisksList
           LC_Work              = LC_TableName + " " + LC_TableNotes.           
    {insur\AdjStr.i LC_Work}
   
    ASSIGN PRODRATE.WIndexField = "$" + P_Product + " " + LC_Work
           LC_Message = "*** MODIFIED U/W Rates Table: " + 
                        PRODRATE.Product + "/" + TRIM(STRING(PRODRATE.SeqNo, ">>>>>>>>9")) + " - " +
                        REPLACE(PRODRATE.RatesDesc, ",", " ") + " ***".
    RUN SysLog IN DQ-LIB1 (LC_Message).

    FIND PRODRATE WHERE RECID(PRODRATE) = PRODRATE-REC NO-LOCK NO-ERROR.
    HELP-BRW:REFRESH().
    APPLY "VALUE-CHANGED" TO HELP-BRW.
    APPLY "ENTRY" TO HELP-BRW.
END.
RETURN "".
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
  DISPLAY LC_Product LC_RiskatHand LC_Token LC_Notes SEL-RISKS LC_DedType 
          LI_DedPct LI_DedMin LL_Excluded LC_CYNotes 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_Delete B_OK B_Cancel B_Help LC_Token HELP-BRW LC_Notes 
         RATES-BRW SEL-RISKS LC_DedType LL_Excluded 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


