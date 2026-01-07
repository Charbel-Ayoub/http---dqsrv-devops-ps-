&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PRODRATE FOR ims.PRODRATE.
DEFINE TEMP-TABLE T-PRODUCT NO-UNDO LIKE ims.PRODUCT
       FIELD Class_Code LIKE COBRISK.Class_Code
       FIELD Currency   AS CHAR FORMAT "X(40)".
DEFINE TEMP-TABLE T-SMARATES NO-UNDO LIKE ims.SMARATES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: 
  Description: Dialog Box Template
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&SCOPED-DEFINE MODULE-NAME      PRODRATE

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

DEF VAR i           AS INT  NO-UNDO.

DEF VAR LL_Stopped  AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.

DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.

DEF VAR cProduct      AS CHAR NO-UNDO.
DEF VAR LC_Risks      AS CHAR NO-UNDO.

DEF VAR cCvrList      AS CHAR NO-UNDO.
DEF VAR cSIList       AS CHAR NO-UNDO.
DEF VAR cRateList     AS CHAR NO-UNDO.
DEF VAR cDedTypeList  AS CHAR NO-UNDO.
DEF VAR cDedPctList   AS CHAR NO-UNDO.
DEF VAR cDedMinList   AS CHAR NO-UNDO.
DEF VAR cRisksList    AS CHAR NO-UNDO.
DEF VAR LC_MainCob    AS CHAR NO-UNDO.
DEF VAR LC_RisksList  AS CHAR NO-UNDO.

DEF VAR iXLSNRec     AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-PRODUCT T-SMARATES PRODRATE

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-PRODUCT.Product ~
T-PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-PRODUCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-PRODUCT


/* Definitions for BROWSE RATES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RATES-BRW ~
T-SMARATES.CvrName +  " ("  + TRIM(T-SMARATES.Cover) + ")" ~
T-SMARATES.SumIns T-SMARATES.Rate T-SMARATES.Premium T-SMARATES.DedType ~
(IF INDEX("012", T-SMARATES.DedType) = 0 THEN "* Error *" ELSE ENTRY(INTEGER(T-SMARATES.DedType) + 1, ",%Claim,%Sum Ins.")) ~
T-SMARATES.DedPct T-SMARATES.DedMin 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RATES-BRW T-SMARATES.SumIns ~
T-SMARATES.Rate T-SMARATES.Premium T-SMARATES.DedType T-SMARATES.DedPct ~
T-SMARATES.DedMin 
&Scoped-define FIELD-PAIRS-IN-QUERY-RATES-BRW~
 ~{&FP1}SumIns ~{&FP2}SumIns ~{&FP3}~
 ~{&FP1}Rate ~{&FP2}Rate ~{&FP3}~
 ~{&FP1}Premium ~{&FP2}Premium ~{&FP3}~
 ~{&FP1}DedType ~{&FP2}DedType ~{&FP3}~
 ~{&FP1}DedPct ~{&FP2}DedPct ~{&FP3}~
 ~{&FP1}DedMin ~{&FP2}DedMin ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-RATES-BRW T-SMARATES
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-RATES-BRW T-SMARATES
&Scoped-define OPEN-QUERY-RATES-BRW OPEN QUERY RATES-BRW FOR EACH T-SMARATES NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RATES-BRW T-SMARATES
&Scoped-define FIRST-TABLE-IN-QUERY-RATES-BRW T-SMARATES


/* Definitions for BROWSE TARIF-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-TARIF-BRW PRODRATE.SeqNo PRODRATE.RatesDesc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-TARIF-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-TARIF-BRW
&Scoped-define OPEN-QUERY-TARIF-BRW OPEN QUERY TARIF-BRW FOR EACH PRODRATE ~
      WHERE PRODRATE.Product = T-PRODUCT.Product SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-TARIF-BRW PRODRATE
&Scoped-define FIRST-TABLE-IN-QUERY-TARIF-BRW PRODRATE


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_Done MAIN-BRW cRatesNotes cNotes 
&Scoped-Define DISPLAYED-OBJECTS cDesc cRatesNotes cCurrency cNotes 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 TARIF-BRW 
&Scoped-define List-3 cRatesNotes RATES-BRW SEL-RISKS 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel 
     LABEL "Cancel" 
     SIZE 13.2 BY 1.14.

DEFINE BUTTON B_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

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
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_New 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "New" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Risks 
     LABEL "Risks" 
     SIZE 13.2 BY 1.14 TOOLTIP "Update Risks".

DEFINE BUTTON B_Save 
     LABEL "Save" 
     SIZE 13.2 BY 1.14.

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 51.2 BY 5.62 NO-BOX 
     FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE cRatesNotes AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 86 BY 3.86
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cCurrency AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 51.2 BY 1
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE cDesc AS CHARACTER FORMAT "X(65)":U 
     LABEL "Description" 
     VIEW-AS FILL-IN 
     SIZE 74.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 37.4 BY 1.43.

DEFINE VARIABLE SEL-RISKS AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 72.2 BY 5.62 TOOLTIP "Selected Table Acceptable Risks"
     BGCOLOR 14 FGCOLOR 9 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-PRODUCT SCROLLING.

DEFINE QUERY RATES-BRW FOR 
      T-SMARATES SCROLLING.

DEFINE QUERY TARIF-BRW FOR 
      PRODRATE SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      T-PRODUCT.Product COLUMN-LABEL "Product" COLUMN-FONT 8
      T-PRODUCT.Prod_Desc COLUMN-LABEL "Insurance Product" FORMAT "X(38)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 51.2 BY 9.05
         BGCOLOR 15 FGCOLOR 1 .

DEFINE BROWSE RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RATES-BRW MAIN-FRAME _STRUCTURED
  QUERY RATES-BRW DISPLAY
      T-SMARATES.CvrName +  " ("  + TRIM(T-SMARATES.Cover) + ")" COLUMN-LABEL "Insurance Cover" FORMAT "X(42)"
            COLUMN-FONT 4
      T-SMARATES.SumIns FORMAT ">>>,>>>,>>>,>>>"
      T-SMARATES.Rate COLUMN-LABEL "Rate/mil"
      T-SMARATES.Premium COLUMN-LABEL "Net Premium"
      T-SMARATES.DedType COLUMN-LABEL "Ded. Code"
      (IF INDEX("012", T-SMARATES.DedType) = 0 THEN "* Error *" ELSE ENTRY(INTEGER(T-SMARATES.DedType) + 1, ",%Claim,%Sum Ins.")) COLUMN-LABEL "Deductible" FORMAT "X(8)"
      T-SMARATES.DedPct COLUMN-LABEL "Ded %"
      T-SMARATES.DedMin
  ENABLE
      T-SMARATES.SumIns
      T-SMARATES.Rate
      T-SMARATES.Premium
      T-SMARATES.DedType
      T-SMARATES.DedPct
      T-SMARATES.DedMin
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 137.8 BY 7.86
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE TARIF-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS TARIF-BRW MAIN-FRAME _STRUCTURED
  QUERY TARIF-BRW SHARE-LOCK NO-WAIT DISPLAY
      PRODRATE.SeqNo COLUMN-LABEL "Rates Table#" FORMAT ">>>>>>>>9"
      PRODRATE.RatesDesc COLUMN-LABEL "Table Description" FORMAT "X(67)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 86 BY 5.05
         BGCOLOR 15 FGCOLOR 4 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_New AT ROW 1.14 COL 102.6
     B_Edit AT ROW 1.14 COL 108.4
     B_Delete AT ROW 1.14 COL 114
     B_Print AT ROW 1.14 COL 122
     B_Help AT ROW 1.14 COL 127.6
     B_Done AT ROW 1.14 COL 133
     MAIN-BRW AT ROW 2.62 COL 1.6
     TARIF-BRW AT ROW 2.62 COL 53.2
     cDesc AT ROW 7.81 COL 63 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cRatesNotes AT ROW 8.95 COL 53.2 HELP
          "Underwriting Notes" NO-LABEL
     cCurrency AT ROW 11.81 COL 1.6 NO-LABEL
     RATES-BRW AT ROW 12.91 COL 1.6
     cNotes AT ROW 20.95 COL 1.6 NO-LABEL
     SEL-RISKS AT ROW 20.95 COL 53.2 NO-LABEL
     B_Risks AT ROW 20.95 COL 126
     B_Save AT ROW 24.1 COL 126
     B_Cancel AT ROW 25.43 COL 126
     RECT-145 AT ROW 1.05 COL 101.8
     SPACE(0.79) SKIP(24.22)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Insurance Products Tarifs".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-PRODRATE B "?" ? ims PRODRATE
      TABLE: T-PRODUCT T "?" NO-UNDO ims PRODUCT
      ADDITIONAL-FIELDS:
          FIELD Class_Code LIKE COBRISK.Class_Code
          FIELD Currency   AS CHAR FORMAT "X(40)"
      END-FIELDS.
      TABLE: T-SMARATES T "?" NO-UNDO ims SMARATES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   NOT-VISIBLE                                                          */
/* BROWSE-TAB MAIN-BRW B_Done MAIN-FRAME */
/* BROWSE-TAB TARIF-BRW MAIN-BRW MAIN-FRAME */
/* BROWSE-TAB RATES-BRW cCurrency MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON B_Cancel IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Delete IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Edit IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_New IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Risks IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Risks:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON B_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Save:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cCurrency IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN cDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cNotes:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR EDITOR cRatesNotes IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BROWSE RATES-BRW IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
ASSIGN 
       RATES-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR SELECTION-LIST SEL-RISKS IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 3                                               */
ASSIGN 
       SEL-RISKS:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE TARIF-BRW IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       TARIF-BRW:HIDDEN  IN FRAME MAIN-FRAME            = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "Temp-Tables.T-PRODUCT"
     _FldNameList[1]   > Temp-Tables.T-PRODUCT.Product
"Product" "Product" ? "character" ? ? 8 ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.T-PRODUCT.Prod_Desc
"Prod_Desc" "Insurance Product" "X(38)" "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RATES-BRW
/* Query rebuild information for BROWSE RATES-BRW
     _TblList          = "Temp-Tables.T-SMARATES"
     _FldNameList[1]   > "_<CALC>"
"T-SMARATES.CvrName +  "" (""  + TRIM(T-SMARATES.Cover) + "")""" "Insurance Cover" "X(42)" ? ? ? 4 ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.T-SMARATES.SumIns
"SumIns" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[3]   > Temp-Tables.T-SMARATES.Rate
"Rate" "Rate/mil" ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[4]   > Temp-Tables.T-SMARATES.Premium
"Premium" "Net Premium" ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[5]   > Temp-Tables.T-SMARATES.DedType
"DedType" "Ded. Code" ? "character" ? ? ? ? ? ? yes ?
     _FldNameList[6]   > "_<CALC>"
"(IF INDEX(""012"", T-SMARATES.DedType) = 0 THEN ""* Error *"" ELSE ENTRY(INTEGER(T-SMARATES.DedType) + 1, "",%Claim,%Sum Ins.""))" "Deductible" "X(8)" ? ? ? ? ? ? ? no ?
     _FldNameList[7]   > Temp-Tables.T-SMARATES.DedPct
"DedPct" "Ded %" ? "integer" ? ? ? ? ? ? yes ?
     _FldNameList[8]   > Temp-Tables.T-SMARATES.DedMin
"DedMin" ? ? "integer" ? ? ? ? ? ? yes ?
     _Query            is NOT OPENED
*/  /* BROWSE RATES-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE TARIF-BRW
/* Query rebuild information for BROWSE TARIF-BRW
     _TblList          = "ims.PRODRATE"
     _Options          = "SHARE-LOCK"
     _Where[1]         = "ims.PRODRATE.Product = T-PRODUCT.Product"
     _FldNameList[1]   > ims.PRODRATE.SeqNo
"SeqNo" "Rates Table#" ">>>>>>>>9" "integer" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.PRODRATE.RatesDesc
"RatesDesc" "Table Description" "X(67)" "character" ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE TARIF-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Insurance Products Tarifs */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Insurance Products Tarifs */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-FRAME
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   RUN SetEdit (yes).
   APPLY "VALUE-CHANGED" TO TARIF-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Delete MAIN-FRAME
ON CHOOSE OF B_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
   RUN DeleteTarif.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   RUN EditTarif.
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


&Scoped-define SELF-NAME B_New
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_New MAIN-FRAME
ON CHOOSE OF B_New IN FRAME MAIN-FRAME /* New */
DO:
   RUN AddNewTarif.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   /* RUN ExportToExcel. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Risks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Risks MAIN-FRAME
ON CHOOSE OF B_Risks IN FRAME MAIN-FRAME /* Risks */
DO:
   RUN SelectRisks.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save MAIN-FRAME
ON CHOOSE OF B_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveTarif.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN SetEdit (yes).
   TARIF-BRW:REFRESH().
   APPLY "VALUE-CHANGED" TO TARIF-BRW.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cDesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cDesc MAIN-FRAME
ON ENTRY OF cDesc IN FRAME MAIN-FRAME /* Description */
DO:
   cNotes:SCREEN-VALUE = "How do call this Tarif Table?".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cDesc MAIN-FRAME
ON LEAVE OF cDesc IN FRAME MAIN-FRAME /* Description */
DO:
   IF TRIM(cDesc:SCREEN-VALUE) = "" THEN DO:
      MESSAGE "Description is Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      DISPLAY cDesc WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   ASSIGN cDesc.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cRatesNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cRatesNotes MAIN-FRAME
ON ENTRY OF cRatesNotes IN FRAME MAIN-FRAME /* Notes */
DO:
   IF TARIF-BRW:SENSITIVE THEN
      cNotes:SCREEN-VALUE = "These are Notes about this Tarif Table. The user will be able to Locate " +
                            "this Tarif using any word you type in here.".
   ELSE
      cNotes:SCREEN-VALUE = "Enter Notes about this Tarif Table. The user will be able to Locate " +
                            "this Tarif using any word you type in here.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cRatesNotes MAIN-FRAME
ON LEAVE OF cRatesNotes IN FRAME MAIN-FRAME /* Notes */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   DISABLE B_New B_Edit B_Delete WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-PRODUCT THEN DO:
      ASSIGN cProduct = T-PRODUCT.Product
             cNotes:SCREEN-VALUE = ""
             LC_MainCob = T-PRODUCT.Class_Code
             cCurrency = " All Amounts are in " + T-PRODUCT.Currency.
      RUN OpenTarifs.
      DISABLE B_New B_Edit B_Delete WITH FRAME MAIN-FRAME.
      DISPLAY cCurrency WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE {&LIST-2} cDesc cCurrency IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RATES-BRW
&Scoped-define SELF-NAME RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-FRAME
ON ENTRY OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   cNotes:SCREEN-VALUE = "These are the Tarif Applicable Rates and Conditions".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW MAIN-FRAME
ON VALUE-CHANGED OF RATES-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-SMARATES THEN DO:
      RATES-BRW:REFRESH().
      IF TARIF-BRW:SENSITIVE = no THEN DO:
         IF T-SMARATES.Class_Code = "1" THEN
            ASSIGN T-SMARATES.Premium:READ-ONLY IN BROWSE RATES-BRW = yes
                   T-SMARATES.Rate:READ-ONLY IN BROWSE RATES-BRW = no.
         ELSE
            ASSIGN T-SMARATES.Premium:READ-ONLY IN BROWSE RATES-BRW = no
                   T-SMARATES.Rate:READ-ONLY IN BROWSE RATES-BRW = yes. 
         IF T-SMARATES.DedType = "0" OR
            INDEX("012", T-SMARATES.DedType) = 0 THEN
            ASSIGN T-SMARATES.DedPct:READ-ONLY IN BROWSE RATES-BRW = yes
                   T-SMARATES.DedMin:READ-ONLY IN BROWSE RATES-BRW = yes.
         ELSE
            ASSIGN T-SMARATES.DedPct:READ-ONLY IN BROWSE RATES-BRW = no
                   T-SMARATES.DedMin:READ-ONLY IN BROWSE RATES-BRW = no.
      END.
   END.
   ELSE DO:
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMARATES.SumIns
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMARATES.SumIns RATES-BRW _BROWSE-COLUMN MAIN-FRAME
ON ENTRY OF T-SMARATES.SumIns IN BROWSE RATES-BRW /* Sum Insured */
DO:
   cNotes:SCREEN-VALUE IN FRAME MAIN-FRAME = "Enter Sum Insured that will be used as CONSTANT for his Cover." + chr(10) +
                         " Enter 0 to Allow Underwriter to Define Sum Insured.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMARATES.Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMARATES.Rate RATES-BRW _BROWSE-COLUMN MAIN-FRAME
ON ENTRY OF T-SMARATES.Rate IN BROWSE RATES-BRW /* Rate/mil */
DO:
   cNotes:SCREEN-VALUE IN FRAME MAIN-FRAME = "Enter Rate 0 = NO Deductible" + chr(10) +
                         "1 = Deductible as % of Claim Amount" + chr(10) +
                         "2 = Deductible as % of Sum Insured.".  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMARATES.Premium
&Scoped-define SELF-NAME T-SMARATES.DedType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMARATES.DedType RATES-BRW _BROWSE-COLUMN MAIN-FRAME
ON ENTRY OF T-SMARATES.DedType IN BROWSE RATES-BRW /* Ded. Code */
DO:
   cNotes:SCREEN-VALUE IN FRAME MAIN-FRAME = "Enter Deductible Code as:" + chr(10) +
                         " 0 = NO Deductible" + chr(10) +
                         " 1 = Deductible as % of Claim Amount" + chr(10) +
                         " 2 = Deductible as % of Sum Insured.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMARATES.DedPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMARATES.DedPct RATES-BRW _BROWSE-COLUMN MAIN-FRAME
ON ENTRY OF T-SMARATES.DedPct IN BROWSE RATES-BRW /* Ded % */
DO:
   cNotes:SCREEN-VALUE IN FRAME MAIN-FRAME = "Enter Deductible %" + (IF T-SMARATES.DedType = "1" THEN "Claim" ELSE "Sum Insured") + 
                         " to Apply for this Cover.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-SMARATES.DedMin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-SMARATES.DedMin RATES-BRW _BROWSE-COLUMN MAIN-FRAME
ON ENTRY OF T-SMARATES.DedMin IN BROWSE RATES-BRW /* Min. Deductible */
DO:
   cNotes:SCREEN-VALUE IN FRAME MAIN-FRAME = "Enter Minimum Deductible Amount to be Applied on Every an Each Claim.".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-RISKS
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-RISKS MAIN-FRAME
ON ENTRY OF SEL-RISKS IN FRAME MAIN-FRAME
DO:
   cNotes:SCREEN-VALUE = "These are the Class of Business Risks where this Tarif is Applicable.".
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME TARIF-BRW
&Scoped-define SELF-NAME TARIF-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TARIF-BRW MAIN-FRAME
ON DELETE-CHARACTER OF TARIF-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Delete:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TARIF-BRW MAIN-FRAME
ON ENTRY OF TARIF-BRW IN FRAME MAIN-FRAME
DO:
   ENABLE B_New WITH FRAME MAIN-FRAME.
   cNotes:SCREEN-VALUE = "".
   {\dqprog\incl\TM-fixavc.i}.
   /*APPLY "VALUE-CHANGED" TO SELF.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TARIF-BRW MAIN-FRAME
ON INSERT-MODE OF TARIF-BRW IN FRAME MAIN-FRAME
DO:
   IF B_New:SENSITIVE THEN
      APPLY "CHOOSE" TO B_New.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TARIF-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF TARIF-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TARIF-BRW MAIN-FRAME
ON RETURN OF TARIF-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN
      APPLY "CHOOSE" TO B_Edit.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TARIF-BRW MAIN-FRAME
ON VALUE-CHANGED OF TARIF-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PRODRATE THEN DO:
      ASSIGN cRatesNotes = PRODRATE.RatesNote
             cDesc = PRODRATE.RatesDesc
             LC_RisksList = PRODRATE.RisksList.
      ENABLE B_Delete B_Edit WITH FRAME MAIN-FRAME.
      DISPLAY cDesc WITH FRAME MAIN-FRAME.
      RUN SetRisks.
      RUN SetRates.
   END.
   ELSE DO:
      DISABLE B_Delete B_Edit WITH FRAME MAIN-FRAME.
      HIDE {&LIST-3} cDesc IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   RUN SetEdit(yes).
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   APPLY "ENTRY" TO MAIN-BRW.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddNewTarif MAIN-FRAME 
PROCEDURE AddNewTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND LAST B-PRODRATE WHERE B-PRODRATE.Product = cProduct NO-LOCK NO-ERROR.
   IF AVAILABLE B-PRODRATE THEN
      LI_Work = B-PRODRATE.SeqNo + 1.
   ELSE 
      LI_Work = 1.
   REPEAT:
      CREATE PRODRATE.
      ASSIGN PRODRATE.Product = cProduct
             PRODRATE.SeqNo   = LI_Work NO-ERROR.
      IF NOT ERROR-STATUS:ERROR THEN LEAVE.
      LI_Work = LI_Work + 1.
   END.
   ASSIGN PRODRATE.RatesDesc  = "< Enter Tarif Description >" 
          PRODRATE.RatesNotes = "< Enter Notes & Keywords about this Tarif >" 
          PRODRATE.CvrList    = ""
          PRODRATE.DedMinList = ""
          PRODRATE.DedPctList = ""
          PRODRATE.DedTypeList = ""
          PRODRATE.RateList = ""
          PRODRATE.RisksList = ""
          PRODRATE.SIList = ""
          PRODRATE.WIndexField = "".
   RUN OpenTarifs.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\claims\BurnCost.xls", GL_Develop)
          cXLSFile    = GC_Dir + "BurnCost.xls"
          cXLSCaption = "Medical Burning Cost Analysis as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 6
          iHideSheetsFrom = 5
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteTarif MAIN-FRAME 
PROCEDURE DeleteTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DELETE PRODRATE.
   RUN OpenTarifs.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditTarif MAIN-FRAME 
PROCEDURE EditTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetEdit (no).
   APPLY "ENTRY" TO RATES-BRW.
END.
RETURN "".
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
  DISPLAY cDesc cRatesNotes cCurrency cNotes 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Help B_Done MAIN-BRW cRatesNotes cNotes 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/* DISABLED - ENABLE IF REQUIRED
DEF VAR cFileName   AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFileName = GC_Dir + "BCost.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH ... NO-LOCK:
       EXPORT STREAM X-STREAM DELIMITER ","
              .
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "...Hdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "...Hdr.txt" + "," + 
                           cSheetsList
          cDestSheetCol  = "W,M" /* Destination Sheet Column */
          cXLSNRec       = "1," +
                           TRIM(String(iXnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
END.
RETURN "".
*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenTarifs MAIN-FRAME 
PROCEDURE OpenTarifs :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY TARIF-BRW
          FOR EACH PRODRATE WHERE PRODRATE.Product = cProduct NO-LOCK.
   DISPLAY TARIF-BRW WITH FRAME MAIN-FRAME.
   ENABLE  TARIF-BRW WITH FRAME MAIN-FRAME.
   APPLY "VALUE-CHANGED" TO TARIF-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveTarif MAIN-FRAME 
PROCEDURE SaveTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN ValidateTarif.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   ASSIGN cDesc
          cRatesNotes
          LC_Work = cDesc + " " + cRatesNotes.           
    {insur\AdjStr.i LC_Work}
      
   ASSIGN PRODRATE.RatesDesc   = cDesc
          PRODRATE.RatesNotes  = cRatesNotes
          PRODRATE.CvrList     = cCvrList
          PRODRATE.DedMinList  = cDedMinList
          PRODRATE.DedPctList  = cDedPctList
          PRODRATE.DedTypeList = cDedTypeList
          PRODRATE.SIList      = cSIList
          PRODRATE.RateList    = cRateList
          PRODRATE.RisksList   = LC_RisksList
          PRODRATE.WIndexField = "$" + cProduct + " " + LC_Work.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SelectRisks MAIN-FRAME 
PROCEDURE SelectRisks :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LC_RisksList = PRODRATE.RisksList.
   RUN help\CoBRiskM.w (no, LC_MainCOB, INPUT-OUTPUT LC_RisksList).
   IF NUM-ENTRIES(LC_RisksList) > 0 THEN DO:
      RUN SetRisks.
   END.
   ELSE DO:
      MESSAGE "Class of Business Risk Categories are Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEdit MAIN-FRAME 
PROCEDURE SetEdit :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER lDisable   AS LOG NO-UNDO.
 
DO WITH FRAME MAIN-FRAME:
   ASSIGN cRatesNotes:READ-ONLY = lDisable
          cDesc:SENSITIVE = NOT lDisable
          T-SMARATES.SumIns:READ-ONLY IN BROWSE RATES-BRW = lDisable
          T-SMARATES.Rate:READ-ONLY IN BROWSE RATES-BRW = lDisable
          T-SMARATES.Premium:READ-ONLY IN BROWSE RATES-BRW = lDisable
          T-SMARATES.DedType:READ-ONLY IN BROWSE RATES-BRW = lDisable
          T-SMARATES.DedPct:READ-ONLY IN BROWSE RATES-BRW = lDisable
          T-SMARATES.DedMin:READ-ONLY IN BROWSE RATES-BRW = lDisable.
   IF lDisable THEN DO:
      HIDE B_Save B_Cancel B_Risks IN FRAME MAIN-FRAME.
      ENABLE MAIN-BRW TARIF-BRW B_New B_Edit B_Delete B_Print
        WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      ENABLE B_Risks B_Save B_Cancel WITH FRAME MAIN-FRAME.
      DISABLE MAIN-BRW TARIF-BRW B_New B_Edit B_Delete B_Print
         WITH FRAME MAIN-FRAME.
   END.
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
   RUN lib\CanDoIt.p ("{&MODULE-NAME}", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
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

   FOR EACH PRODUCT WHERE PRODUCT.TemplateCode = ""
                      AND PRODUCT.Prod_Scod = "N"
                      AND PRODUCT.ALProduct = NO
                      AND PRODUCT.Package = NO
                      AND PRODUCT.ULProduct = NO
                      AND PRODUCT.Group_Pol = no NO-LOCK:
       IF CAN-FIND (FIRST PRODSMA WHERE PRODSMA.Product = PRODUCT.Product NO-LOCK) THEN DO:
          FIND FIRST PRODRI WHERE PRODRI.Product = PRODUCT.Product NO-LOCK NO-ERROR.
          IF AVAILABLE PRODRI THEN DO:
             RUN lib\GetCYDes.p (PRODUCT.CUr_Code, no, OUTPUT LC_Work).
             ASSIGN LC_Work = ENTRY(2,LC_Work).
             CREATE T-PRODUCT.
             BUFFER-COPY   PRODUCT 
                      TO T-PRODUCT
                  ASSIGN T-PRODUCT.Class_Code = PRODRI.Class_Code
                         T-PRODUCT.Currency  = LC_Work.
          END.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRates MAIN-FRAME 
PROCEDURE SetRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_Nbr      AS INT  NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR LC_Cover    AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-SMARATES:
       DELETE T-SMARATES.
   END.
   FOR EACH PRODTMPL WHERE PRODTMPL.Product = cProduct 
                       AND PRODTMPL.Str_No  = T-PRODUCT.Prod_Str NO-LOCK,
       EACH COVERAGE WHERE COVERAGE.Cover = PRODTMPL.Cover NO-LOCK:
       CREATE T-SMARATES.
       ASSIGN T-SMARATES.FieldID = ""
              T-SMARATES.Cover   = COVERAGE.Cover
              T-SMARATES.CvrName = COVERAGE.Eng_Desc
              T-SMARATES.Class_Code = PRODTMPL.Prem_Type
              T-SMARATES.DedType = "0".
   END.
   LI_Nbr = NUM-ENTRIES(PRODRATE.CvrList).
   IF LI_Nbr > 0 THEN DO:
      DO i = 1 TO LI_Nbr:
         ASSIGN LC_Cover = ENTRY(i, PRODRATE.CvrList).
         FIND T-SMARATES WHERE T-SMARATES.FieldID = ""
                           AND T-SMARATES.Cover   = LC_Cover NO-ERROR.
           IF NOT AVAILABLE T-SMARATES THEN NEXT.
         ASSIGN T-SMARATES.SumIns  = DECIMAL(ENTRY(i, PRODRATE.SIList))
                T-SMARATES.DedType =         ENTRY(i, PRODRATE.DedTypeList)
                T-SMARATES.DedPct  = INTEGER(ENTRY(i, PRODRATE.DedPctList))
                T-SMARATES.DedMin  = INTEGER(ENTRY(i, PRODRATE.DedMinList)).
         IF T-SMARATES.Class_Code = "2" THEN DO:
            ASSIGN T-SMARATES.Premium = DECIMAL(ENTRY(i, PRODRATE.RateList)).
            IF T-SMARATES.SumIns > 0 THEN
               ASSIGN T-SMARATES.Rate = ROUND(T-SMARATES.Premium * 1000 / T-SMARATES.SumIns, 3).
            ELSE
               ASSIGN T-SMARATES.Rate = 0.
         END.
         ELSE DO:
            ASSIGN T-SMARATES.Rate = DECIMAL(ENTRY(i, PRODRATE.RateList)).
            IF T-SMARATES.SumIns > 0 THEN
               ASSIGN T-SMARATES.Premium = ROUND(T-SMARATES.SumIns * T-SMARATES.Rate / 1000, 0).
            ELSE
               ASSIGN T-SMARATES.Premium = 0.
         END.
      END.
   END.
   OPEN QUERY RATES-BRW
          FOR EACH T-SMARATES.
   DISPLAY {&LIST-3} WITH FRAME MAIN-FRAME.
   ENABLE  {&LIST-3} WITH FRAME MAIN-FRAME.
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRisks MAIN-FRAME 
PROCEDURE SetRisks :
DEF VAR LI_Nbr      AS INT  NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR LC_Cover    AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Risks = ""
          LI_Nbr = NUM-ENTRIES(LC_RisksList).
   DO i = 1 TO LI_Nbr:
      LC_Cover = ENTRY(i, LC_RisksList).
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
                              REPLACE(COBRISK.Risk_Name, ",", ";").
      END.
   END.
   ASSIGN SEL-RISKS:LIST-ITEMS = SUBSTR(LC_Risks,2)
          SEL-RISKS = ENTRY(1,SEL-RISKS:LIST-ITEMS).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopeProcess MAIN-FRAME 
PROCEDURE StopeProcess :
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateTarif MAIN-FRAME 
PROCEDURE ValidateTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NUM-ENTRIES(SEL-RISKS:LIST-ITEMS) = 0 THEN DO:
      MESSAGE "Class of Business Risk Categories are Mandatory!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN cCvrList = ""
          cSIList  = ""
          cRateList = ""
          cDedTypeList = ""
          cDedPctList = ""
          cDedMinList = "".
   FOR EACH T-SMARATES:
       IF T-SMARATES.DedType = "0" THEN DO:
          ASSIGN T-SMARATES.DedPct = 0
                 T-SMARATES.DedMin = 0.
       END.
       ELSE DO:
          IF INDEX("012", T-SMARATES.DedType) = 0 OR
             (T-SMARATES.DedPct = 0 AND
              T-SMARATES.DedMin = 0) THEN 
             ASSIGN T-SMARATES.DedType = "0".
       END.
       IF T-SMARATES.SumIns > 0  OR
          T-SMARATES.Rate > 0    OR
          T-SMARATES.Premium > 0 OR
          T-SMARATES.DedPct  > 0 OR
          T-SMARATES.DedMin  > 0 THEN DO:
          ASSIGN cCvrList  = cCvrList + "," + T-SMARATES.Cover
                 cSIList   = cSIList  + "," + TRIM(STRING(T-SMARATES.SumIns))
                 cRateList = cRateList  + "," + 
                             (IF T-SMARATES.Class_Code = "1"
                                 THEN TRIM(STRING(T-SMARATES.Rate))
                                 ELSE TRIM(STRING(T-SMARATES.Premium)))
                 cDedTypeList = cDedTypeList + "," + T-SMARATES.DedType
                 cDedPctList  = cDedPctList  + "," + TRIM(STRING(T-SMARATES.DedPct))
                 cDedMinList  = cDedMinList  + "," + TRIM(STRING(T-SMARATES.DedMin)).
       END.
   END.
   IF cCvrList <> "" THEN DO:
      ASSIGN cCvrList  = SUBSTR(cCvrList,2)
             cSIList   = SUBSTR(cSIList,2)
             cRateList = SUBSTR(cRateList,2)
             cDedTypeList = SUBSTR(cDedTypeList,2)
             cDedPctList  = SUBSTR(cDedPctList,2)
             cDedMinList  = SUBSTR(cDedMinList,2).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


