&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CODES FOR CODES.
DEFINE BUFFER B-PRODTRF FOR PRODTRF.
DEFINE TEMP-TABLE T-PRODTRF NO-UNDO LIKE PRODTRF.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\tech\ProdLimt.w
  Description: Product Benefits Limits
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
DEF INPUT PARAMETER PC_Product   AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_StrNo     AS INT   NO-UNDO.
DEF INPUT PARAMETER PC_TarifType AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_ZCodes    AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_ZList     AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_XCodes    AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PC_XList     AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PL_Used      AS LOG   NO-UNDO.

/* Local Variable Definitions ---                                       */

DEF VAR LC_ZValue                AS CHAR  NO-UNDO.
DEF VAR i                        AS INT   NO-UNDO.
DEF VAR LI_NbrCol                AS INT   NO-UNDO.
DEF VAR LC_LogMsg                AS CHAR  NO-UNDO.
DEF VAR LL_Logged                AS LOG   NO-UNDO.
DEF VAR LL_CanEdit               AS LOG   NO-UNDO.
DEF VAR LC_LimTable              AS CHAR  NO-UNDO.
DEF VAR LL_Work AS LOG NO-UNDO.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODTRF CODES

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CODES.Eng_Full PRODTRF.XValue[1] ~
PRODTRF.XValue[2] PRODTRF.XValue[3] PRODTRF.XValue[4] PRODTRF.XValue[5] ~
PRODTRF.XValue[6] PRODTRF.XValue[7] PRODTRF.XValue[8] PRODTRF.XValue[9] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW PRODTRF.XValue[1] ~
PRODTRF.XValue[2] PRODTRF.XValue[3] PRODTRF.XValue[4] PRODTRF.XValue[5] ~
PRODTRF.XValue[6] PRODTRF.XValue[7] PRODTRF.XValue[8] PRODTRF.XValue[9] 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW PRODTRF
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW PRODTRF
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PRODTRF ~
      WHERE PRODTRF.Product = "L-" + PC_Product ~
 AND PRODTRF.Str_No = PI_StrNo ~
 AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue) NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = LC_LimTable ~
 AND CODES.Code = PRODTRF.YValue NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODTRF ~
      WHERE PRODTRF.Product = "L-" + PC_Product ~
 AND PRODTRF.Str_No = PI_StrNo ~
 AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue) NO-LOCK, ~
      EACH CODES WHERE CODES.Tbl_Name = LC_LimTable ~
 AND CODES.Code = PRODTRF.YValue NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODTRF CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODTRF
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Edit B_Print B_Done CB_ZList LL_Current ~
LL_Used MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS PRODUCT.Product PRODUCT.Prod_Desc ~
PRODSTR.Str_No PRODSTR.Str_Date 
&Scoped-define DISPLAYED-TABLES PRODUCT PRODSTR
&Scoped-define FIRST-DISPLAYED-TABLE PRODUCT
&Scoped-define SECOND-DISPLAYED-TABLE PRODSTR
&Scoped-Define DISPLAYED-OBJECTS CB_ZList LL_Current LL_Used LI_NbrTrf ~
LC_Cur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Copy 
     IMAGE-UP FILE "icons\copy_u":U
     IMAGE-DOWN FILE "icons\copy_d":U
     IMAGE-INSENSITIVE FILE "icons\copy_h":U
     LABEL "Copy" 
     SIZE 5.6 BY 1.24 TOOLTIP "CopyTarif From..."
     BGCOLOR 8 .

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Tarif"
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Tarif"
     BGCOLOR 8 .

DEFINE BUTTON B_Undo 
     IMAGE-UP FILE "icons\del-au":U
     IMAGE-DOWN FILE "icons\del-ad":U
     IMAGE-INSENSITIVE FILE "icons\del-ai":U
     LABEL "Undo Changes" 
     SIZE 5.6 BY 1.24 TOOLTIP "Undo Changes"
     BGCOLOR 8 .

DEFINE VARIABLE CB_ZList AS CHARACTER FORMAT "X(256)":U 
     LABEL "Table" 
     VIEW-AS COMBO-BOX INNER-LINES 10
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 71.6 BY 1 TOOLTIP "Select Tarif Table"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cPolicyName AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy" 
      VIEW-AS TEXT 
     SIZE 71.4 BY .62 TOOLTIP "Tarif Currency"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT " X(256)":U 
     LABEL "Tarif Currency" 
      VIEW-AS TEXT 
     SIZE 44.6 BY .62 TOOLTIP "Tarif Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LI_NbrTrf AS INTEGER FORMAT " >9":U INITIAL 0 
     LABEL "#Tarifs" 
      VIEW-AS TEXT 
     SIZE 9.4 BY .62 TOOLTIP "Nbr of Tarifs"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 32.6 BY 1.57.

DEFINE VARIABLE LL_Current AS LOGICAL INITIAL no 
     LABEL "Current Tarif" 
     VIEW-AS TOGGLE-BOX
     SIZE 21.8 BY .81
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Policy" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Used AS LOGICAL INITIAL no 
     LABEL "Used" 
     VIEW-AS TOGGLE-BOX
     SIZE 10.8 BY .81 TOOLTIP "Product Strategy has been Used"
     FGCOLOR 4 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      PRODTRF, 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CODES.Eng_Full COLUMN-LABEL "Item" FORMAT "X(40)":U COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4
      PRODTRF.XValue[1] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
      PRODTRF.XValue[2] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
      PRODTRF.XValue[3] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
      PRODTRF.XValue[4] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
      PRODTRF.XValue[5] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
      PRODTRF.XValue[6] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
      PRODTRF.XValue[7] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
      PRODTRF.XValue[8] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
      PRODTRF.XValue[9] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>":U
  ENABLE
      PRODTRF.XValue[1]
      PRODTRF.XValue[2]
      PRODTRF.XValue[3]
      PRODTRF.XValue[4]
      PRODTRF.XValue[5]
      PRODTRF.XValue[6]
      PRODTRF.XValue[7]
      PRODTRF.XValue[8]
      PRODTRF.XValue[9]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 131.6 BY 13.05
         BGCOLOR 8 FGCOLOR 1 FONT 8 TOOLTIP "Limits".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Edit AT ROW 1.29 COL 101
     B_Copy AT ROW 1.29 COL 107
     B_Undo AT ROW 1.29 COL 115.6
     B_Print AT ROW 1.29 COL 120.8
     B_Done AT ROW 1.29 COL 126.6
     LL_FleetPolicy AT ROW 1.91 COL 85.4
     CB_ZList AT ROW 3.57 COL 5.2
     LL_Current AT ROW 3.81 COL 95.4
     LL_Used AT ROW 3.81 COL 121
     MAIN-BRW AT ROW 4.81 COL 1.4
     PRODUCT.Product AT ROW 1.14 COL 10.4 COLON-ALIGNED
          LABEL "Product" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 9.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     PRODUCT.Prod_Desc AT ROW 1.14 COL 20.6 COLON-ALIGNED NO-LABEL FORMAT " X(90)"
           VIEW-AS TEXT 
          SIZE 61.4 BY .62 TOOLTIP "Insurance Product"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     PRODSTR.Str_No AT ROW 1.14 COL 89 COLON-ALIGNED FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.8 BY .62 TOOLTIP "Strategy no"
          BGCOLOR 7 FGCOLOR 14 
     cPolicyName AT ROW 1.91 COL 10.4 COLON-ALIGNED
     LI_NbrTrf AT ROW 2.86 COL 10.4 COLON-ALIGNED
     LC_Cur AT ROW 2.86 COL 37.4 COLON-ALIGNED
     PRODSTR.Str_Date AT ROW 2.86 COL 93.2 COLON-ALIGNED
          LABEL "Effective"
           VIEW-AS TEXT 
          SIZE 14 BY .62 TOOLTIP "Tarif Effective date"
          BGCOLOR 7 FGCOLOR 14 
     RECT-68 AT ROW 1.14 COL 100.4
     SPACE(0.59) SKIP(15.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Product Benefit Limits Table".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
   Temp-Tables and Buffers:
      TABLE: B-CODES B "?" ? ims CODES
      TABLE: B-PRODTRF B "?" ? ims PRODTRF
      TABLE: T-PRODTRF T "?" NO-UNDO ims PRODTRF
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_Used MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Copy IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Undo IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR COMBO-BOX CB_ZList IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN cPolicyName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPolicyName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrTrf IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN PRODUCT.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Desc IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR RECTANGLE RECT-68 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODSTR.Str_Date IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN PRODSTR.Str_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODTRF,ims.CODES WHERE ims.PRODTRF ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "PRODTRF.Product = ""L-"" + PC_Product
 AND PRODTRF.Str_No = PI_StrNo
 AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue)"
     _JoinCode[2]      = "CODES.Tbl_Name = LC_LimTable
 AND CODES.Code = PRODTRF.YValue"
     _FldNameList[1]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Item" ? "character" 15 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODTRF.XValue[1]
"PRODTRF.XValue[1]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.PRODTRF.XValue[2]
"PRODTRF.XValue[2]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.PRODTRF.XValue[3]
"PRODTRF.XValue[3]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.PRODTRF.XValue[4]
"PRODTRF.XValue[4]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.PRODTRF.XValue[5]
"PRODTRF.XValue[5]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.PRODTRF.XValue[6]
"PRODTRF.XValue[6]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.PRODTRF.XValue[7]
"PRODTRF.XValue[7]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.PRODTRF.XValue[8]
"PRODTRF.XValue[8]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.PRODTRF.XValue[9]
"PRODTRF.XValue[9]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Product Benefit Limits Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Product Benefit Limits Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Copy MAIN-FRAME
ON CHOOSE OF B_Copy IN FRAME MAIN-FRAME /* Copy */
DO:
   RUN CopyTarif.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   ASSIGN PRODTRF.XValue[1]:READ-ONLY IN BROWSE MAIN-BRW = no
          B_Undo:SENSITIVE = yes.
   IF NOT LL_Logged THEN DO:
      ASSIGN LL_Logged = yes.
      RUN SysLog IN DQ-LIB1 (LC_LogMsg).
   END.
   IF LI_NbrCol > 1 THEN
      ASSIGN PRODTRF.XValue[2]:READ-ONLY IN BROWSE MAIN-BRW = no.
   IF LI_NbrCol > 2 THEN
      ASSIGN PRODTRF.XValue[3]:READ-ONLY IN BROWSE MAIN-BRW = no.
   IF LI_NbrCol > 3 THEN
      ASSIGN PRODTRF.XValue[4]:READ-ONLY IN BROWSE MAIN-BRW = no.
   IF LI_NbrCol > 4 THEN
      ASSIGN PRODTRF.XValue[5]:READ-ONLY IN BROWSE MAIN-BRW = no.
   IF LI_NbrCol > 5 THEN
      ASSIGN PRODTRF.XValue[6]:READ-ONLY IN BROWSE MAIN-BRW = no.
   IF LI_NbrCol > 7 THEN
      ASSIGN PRODTRF.XValue[7]:READ-ONLY IN BROWSE MAIN-BRW = no.
   IF LI_NbrCol > 8 THEN
      ASSIGN PRODTRF.XValue[8]:READ-ONLY IN BROWSE MAIN-BRW = no.
   IF LI_NbrCol > 9 THEN
      ASSIGN PRODTRF.XValue[9]:READ-ONLY IN BROWSE MAIN-BRW = no.  
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintTarif.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Undo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Undo MAIN-FRAME
ON CHOOSE OF B_Undo IN FRAME MAIN-FRAME /* Undo Changes */
DO:
   RUN UndoChanges.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_ZList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_ZList MAIN-FRAME
ON VALUE-CHANGED OF CB_ZList IN FRAME MAIN-FRAME /* Table */
DO:
   ASSIGN CB_ZList
          i = LOOKUP(CB_ZList, PC_ZList, "|")
          LC_ZValue = ENTRY(i, PC_ZCodes, "|").
   OPEN QUERY MAIN-BRW
          FOR EACH PRODTRF WHERE PRODTRF.Product = "L-" + PC_Product
                             AND PRODTRF.Str_No = PI_StrNo
                             AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue) NO-LOCK,
              EACH CODES   WHERE CODES.Tbl_Name = LC_LimTable
                             AND CODES.Code     = PRODTRF.YValue NO-LOCK.
   ASSIGN MAIN-BRW:TOOLTIP = CB_ZList:SCREEN-VALUE + " Tarif".
   RUN DisableBrowse.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Current
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Current MAIN-FRAME
ON VALUE-CHANGED OF LL_Current IN FRAME MAIN-FRAME /* Current Tarif */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Used
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Used MAIN-FRAME
ON VALUE-CHANGED OF LL_Used IN FRAME MAIN-FRAME /* Used */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON END-ERROR OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   RUN DisableBrowse.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF B_Edit:SENSITIVE THEN APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ROW-DISPLAY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    DO WITH FRAME MAIN-FRAME:
        
        IF CODES.repl_with BEGINS "HD," /*OR 
           NOT (CODES.Eng_full BEGINS "-" OR CODES.Eng_full BEGINS "...")*/ THEN DO:
            ASSIGN 
                CODES.Eng_full   :BGCOLOR IN BROWSE MAIN-BRW = 14
                PRODTRF.XValue[1]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 1 THEN 14 ELSE ?)
                PRODTRF.XValue[2]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 2 THEN 14 ELSE ?)
                PRODTRF.XValue[3]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 3 THEN 14 ELSE ?)
                PRODTRF.XValue[4]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 4 THEN 14 ELSE ?)
                PRODTRF.XValue[5]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 5 THEN 14 ELSE ?)
                PRODTRF.XValue[6]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 6 THEN 14 ELSE ?)
                PRODTRF.XValue[7]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 7 THEN 14 ELSE ?)
                PRODTRF.XValue[8]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 8 THEN 14 ELSE ?)
                PRODTRF.XValue[9]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 9 THEN 14 ELSE ?).
        END.
        ELSE DO:
            ASSIGN 
                CODES.Eng_full   :BGCOLOR IN BROWSE MAIN-BRW = 15
                PRODTRF.XValue[1]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 1 THEN 15 ELSE ?)
                PRODTRF.XValue[2]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 2 THEN 15 ELSE ?)
                PRODTRF.XValue[3]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 3 THEN 15 ELSE ?)
                PRODTRF.XValue[4]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 4 THEN 15 ELSE ?)
                PRODTRF.XValue[5]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 5 THEN 15 ELSE ?)
                PRODTRF.XValue[6]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 6 THEN 15 ELSE ?)
                PRODTRF.XValue[7]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 7 THEN 15 ELSE ?)
                PRODTRF.XValue[8]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 8 THEN 15 ELSE ?)
                PRODTRF.XValue[9]:BGCOLOR IN BROWSE MAIN-BRW = (IF NUM-ENTRIES(PC_XCodes,"|") >= 9 THEN 15 ELSE ?).

        END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ROW-ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    IF AVAIL CODES THEN DO:
/*         MESSAGE "tk" codes.REPL_WITH. */
        IF CODES.repl_with BEGINS "HD," THEN DO:
            RUN DisableBrowse.
        END.
        ELSE DO:
            ASSIGN 
                PRODTRF.XValue[1]:READ-ONLY IN BROWSE MAIN-BRW = NO
                PRODTRF.XValue[2]:READ-ONLY IN BROWSE MAIN-BRW = NO
                PRODTRF.XValue[3]:READ-ONLY IN BROWSE MAIN-BRW = NO
                PRODTRF.XValue[4]:READ-ONLY IN BROWSE MAIN-BRW = NO
                PRODTRF.XValue[5]:READ-ONLY IN BROWSE MAIN-BRW = NO
                PRODTRF.XValue[6]:READ-ONLY IN BROWSE MAIN-BRW = NO
                PRODTRF.XValue[7]:READ-ONLY IN BROWSE MAIN-BRW = NO
                PRODTRF.XValue[8]:READ-ONLY IN BROWSE MAIN-BRW = NO
                PRODTRF.XValue[9]:READ-ONLY IN BROWSE MAIN-BRW = NO.

        END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    DO WITH FRAME MAIN-FRAME:
        IF NOT GL_Develop THEN RETURN.
        IF AVAIL CODES THEN DO:
            SELF:TOOLTIP  = CODES.Eng_full + "(" + CODES.CODE + ")".
        END.
        ELSE DO:
            SELF:TOOLTIP  = "".
        END.
        
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CanDoIt.p  ("PRDSTR", "Update Tarif", OUTPUT LL_CanEdit).
   RUN enable_UI.
   RUN SetFrame.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckIfUsed MAIN-FRAME 
PROCEDURE CheckIfUsed :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Used = PL_Used
          LL_CanEdit = (NOT LL_Used) OR GL_Develop.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyTarif MAIN-FRAME 
PROCEDURE CopyTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cList  AS CHAR NO-UNDO.
DEF VAR cTarif AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR nTarifs AS INT NO-UNDO.
DEF VAR cZValue AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cTarif = CB_ZList:SCREEN-VALUE
          nTarifs = NUM-ENTRIES(CB_ZList:LIST-ITEMS)
          cList = "".
   DO i = 1 TO nTarifs:
      IF ENTRY(i,CB_ZList:LIST-ITEMS) <> cTarif THEN
         cList = cList + "," + ENTRY(i,CB_ZList:LIST-ITEMS).
   END.
   cTarif = ?.
   RUN util\InpSel.w ("Tarif", "Select Tarif to Copy From...",
                      cList, 
                      "Please Select the Tarif from which you wish to Copy the Premiums",
                      INPUT-OUTPUT cTarif).
   IF cTarif = ? THEN RETURN "ERROR".
   ASSIGN CB_ZList
          i = LOOKUP(CB_ZList, cTarif, "|")
          cZValue = ENTRY(i, PC_ZCodes, "|")
          LL_Work = no.
   MESSAGE "The" cTarif "Tarif" SKIP(1)
           "     Will be Copied" SKIP(1)
           "to:" CB_ZList:SCREEN-VALUE SKIP(1)
           "     Would you like to Proceed?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Copying Tarif..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   CLOSE QUERY MAIN-BRW.
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH B-PRODTRF WHERE B-PRODTRF.Product = "L-" + PC_Product
                        AND B-PRODTRF.Str_No = PI_StrNo
                        AND B-PRODTRF.ZValue = (PC_TarifType + cZValue) NO-LOCK,
       EACH   PRODTRF WHERE   PRODTRF.Product = "L-" + PC_Product
                        AND   PRODTRF.Str_No = PI_StrNo
                        AND   PRODTRF.ZValue = (PC_TarifType + LC_ZValue)
                        AND   PRODTRF.YValue = B-PRODTRF.YValue:
       DO i = 1 TO 20:
          ASSIGN PRODTRF.XValue[i] = B-PRODTRF.XValue[i].
       END.
   END.
   SESSION:SET-WAIT-STATE("").
   OPEN QUERY MAIN-BRW
          FOR EACH PRODTRF WHERE PRODTRF.Product = "L-" + PC_Product
                             AND PRODTRF.Str_No = PI_StrNo
                             AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue) NO-LOCK,
              EACH CODES WHERE CODES.Tbl_Name = LC_LimTable
                           AND CODES.Code = PRODTRF.YValue NO-LOCK.
   DISPLAY MAIN-BRW.
   RUN DisableBrowse.
   B_Edit:SENSITIVE = LL_CanEdit.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisableBrowse MAIN-FRAME 
PROCEDURE DisableBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN PRODTRF.XValue[1]:READ-ONLY IN BROWSE MAIN-BRW = yes
          PRODTRF.XValue[2]:READ-ONLY IN BROWSE MAIN-BRW = yes
          PRODTRF.XValue[3]:READ-ONLY IN BROWSE MAIN-BRW = yes
          PRODTRF.XValue[4]:READ-ONLY IN BROWSE MAIN-BRW = yes
          PRODTRF.XValue[5]:READ-ONLY IN BROWSE MAIN-BRW = yes
          PRODTRF.XValue[6]:READ-ONLY IN BROWSE MAIN-BRW = yes
          PRODTRF.XValue[7]:READ-ONLY IN BROWSE MAIN-BRW = yes
          PRODTRF.XValue[8]:READ-ONLY IN BROWSE MAIN-BRW = yes
          PRODTRF.XValue[9]:READ-ONLY IN BROWSE MAIN-BRW = yes.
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
  DISPLAY CB_ZList LL_Current LL_Used LI_NbrTrf LC_Cur 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODSTR THEN 
    DISPLAY PRODSTR.Str_No PRODSTR.Str_Date 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.Product PRODUCT.Prod_Desc 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Edit B_Print B_Done CB_ZList LL_Current LL_Used MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintTarif MAIN-FRAME 
PROCEDURE PrintTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFleetHdr  AS CHAR NO-UNDO.
DEF VAR cTarif     AS CHAR NO-UNDO.
DEF VAR cFileName  AS CHAR NO-UNDO.
DEF VAR cHeader    AS CHAR NO-UNDO.
DEF VAR cULines    AS CHAR NO-UNDO.
DEF VAR nCol AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR cItem AS CHAR NO-UNDO.
DEF VAR cCode AS CHAR NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.

FORM HEADER
        CAPS(GC_CoName)                    AT   5  FORMAT "X(70)"
           "Date:"                         TO 89
           TODAY FORMAT "99/99/9999" SKIP(1)
        "PRODUCT TARIF LIMITS" AT 46
          "Page:"                          TO 89
           TRIM(STRING(PAGE-NUMBER(R-STREAM),">>>>9")) FORMAT "X(6)"  SKIP(1)
        "     PRODUCT:" AT 5
           SUBSTR(PC_Product,1,3) FORMAT "X(4)"
           "-" 
           PRODUCT.Prod_Desc FORMAT "X(60)"
        cFleetHdr FORMAT "X(10)" AT 5
           cPolicyName FORMAT "X(80)"
        " STRATEGY NO:" AT 5 
           TRIM(STRING(PRODSTR.Str_No,">>>9"))
           "#Tarifs:" TO 89 
             TRIM(STRING(LI_NbrTrf,">>>,>>9"))
        "   EFFECTIVE:" AT 5 PRODSTR.Str_Date FORMAT "99/99/9999"
        "    CURRENCY:" AT 5
           LC_Cur FORMAT "X(30)"
        "      STATUS:" AT 5
           STRING(LL_Current,"CURRENT/OLD") + " TARIF" FORMAT "X(13)"
           "(" + STRING(LL_Used,"USED/NEW") + ")" 
        "       TARIF:" AT 5
           cTarif FORMAT "X(60)" SKIP(1)
        "Tarif Limit Item" AT 5
           cHeader AT 48 FORMAT "X(120)"
        FILL("-", 40) FORMAT "X(40)" AT 5
           cULines AT 48 FORMAT "X(120)" SKIP
 WITH FRAME REP-HEADER PAGE-TOP WIDTH 240
       NO-LABELS NO-BOX USE-TEXT STREAM-IO .

DO WITH FRAME MAIN-FRAME:
   ASSIGN cFleetHdr = (IF LL_FleetPolicy THEN "FLEET POLICY:" ELSE "")
          cFileName = GC_Dir + TRIM(PRODUCT.Product) + "Tarif.Prn"
          nCol = NUM-ENTRIES(PC_XCodes,"|")
          cHeader = ""
          cULines = "".
   DO i = 1 TO nCol:
      ASSIGN cHeader = cHeader + " " + STRING(ENTRY(i, PC_XList, "|"), "X(12)")
             j = LENGTH(ENTRY(i, PC_XList, "|"))
             cULines = cULines + " " + STRING(FILL("-", j), "X(12)").
   END.
   OUTPUT STREAM R-STREAM TO VALUE(cFileName) PAGED PAGE-SIZE 60.
   FOR EACH B-PRODTRF WHERE B-PRODTRF.Product = "L-" + PC_Product
                        AND B-PRODTRF.Str_No  = PI_StrNo 
                        AND B-PRODTRF.ZValue BEGINS PC_TarifType NO-LOCK,
       EACH B-CODES   WHERE B-CODES.Tbl_Name = LC_LimTable
                        AND B-CODES.Code = B-PRODTRF.YValue NO-LOCK
       BREAK BY B-PRODTRF.ZValue
             BY B-PRODTRF.YValue:
       IF FIRST-OF(B-PRODTRF.ZValue) THEN DO:
          ASSIGN cCode = REPLACE(B-PRODTRF.ZValue, PC_TarifType, "")
                 i = LOOKUP(cCode, PC_ZCodes, "|")
                 cTarif = ENTRY(i, CB_ZList:LIST-ITEMS).
          VIEW STREAM R-STREAM FRAME REP-HEADER.
       END.
    
       IF LINE-COUNTER(R-STREAM) > 50 THEN DO:
          PAGE STREAM R-STREAM.
       END.
       cItem = B-CODES.Eng_Full.
       DISPLAY STREAM R-STREAM
               cItem AT 5 FORMAT "X(40)"
               B-PRODTRF.XVALUE[1] FORMAT ">>>>,>>>,>>9" WHEN B-PRODTRF.XVALUE[1] <> 0
               B-PRODTRF.XVALUE[2] FORMAT ">>>>,>>>,>>9" WHEN B-PRODTRF.XVALUE[2] <> 0
               B-PRODTRF.XVALUE[3] FORMAT ">>>>,>>>,>>9" WHEN B-PRODTRF.XVALUE[3] <> 0
               B-PRODTRF.XVALUE[4] FORMAT ">>>>,>>>,>>9" WHEN B-PRODTRF.XVALUE[4] <> 0
               B-PRODTRF.XVALUE[5] FORMAT ">>>>,>>>,>>9" WHEN B-PRODTRF.XVALUE[5] <> 0
               B-PRODTRF.XVALUE[6] FORMAT ">>>>,>>>,>>9" WHEN B-PRODTRF.XVALUE[6] <> 0
               B-PRODTRF.XVALUE[7] FORMAT ">>>>,>>>,>>9" WHEN B-PRODTRF.XVALUE[7] <> 0
               B-PRODTRF.XVALUE[8] FORMAT ">>>>,>>>,>>9" WHEN B-PRODTRF.XVALUE[8] <> 0
          WITH FRAME TRF-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
       DOWN STREAM R-STREAM  WITH FRAME TRF-FRAME.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (cFileName).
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
   RUN CheckIfUsed.
   ASSIGN i = NUM-ENTRIES(PC_XCodes,"|")
          B_Edit:SENSITIVE = LL_CanEdit
          PRODTRF.XValue[1]:LABEL IN BROWSE MAIN-BRW = ENTRY(1, PC_XList, "|")
          PRODTRF.XValue[1]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
          PRODTRF.XValue[1]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
          PRODTRF.XValue[1]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
          CB_ZList:INNER-LINES = MIN(Max(4,LI_NbrTrf), 15)
          CB_ZList:SENSITIVE   = (LI_NbrTrf > 1)
          MAIN-BRW:TOOLTIP = ENTRY(1, PC_ZList, "|") + " Tarif"
          PRODTRF.XValue[2]:LABEL IN BROWSE MAIN-BRW = ""
          PRODTRF.XValue[3]:LABEL IN BROWSE MAIN-BRW = ""
          PRODTRF.XValue[4]:LABEL IN BROWSE MAIN-BRW = ""
          PRODTRF.XValue[5]:LABEL IN BROWSE MAIN-BRW = ""
          PRODTRF.XValue[6]:LABEL IN BROWSE MAIN-BRW = ""
          PRODTRF.XValue[7]:LABEL IN BROWSE MAIN-BRW = ""
          PRODTRF.XValue[8]:LABEL IN BROWSE MAIN-BRW = ""
          PRODTRF.XValue[9]:LABEL IN BROWSE MAIN-BRW = "".

   IF i > 1 THEN
      ASSIGN PRODTRF.XValue[2]:LABEL IN BROWSE MAIN-BRW = " " + ENTRY(2, PC_XList, "|")
             PRODTRF.XValue[2]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             PRODTRF.XValue[2]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             PRODTRF.XValue[2]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.
   IF i > 2 THEN
      ASSIGN PRODTRF.XValue[3]:LABEL IN BROWSE MAIN-BRW = " " + ENTRY(3, PC_XList, "|")
             PRODTRF.XValue[3]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             PRODTRF.XValue[3]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             PRODTRF.XValue[3]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.
   IF i > 3 THEN
      ASSIGN PRODTRF.XValue[4]:LABEL IN BROWSE MAIN-BRW = " " + ENTRY(4, PC_XList, "|")
             PRODTRF.XValue[4]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             PRODTRF.XValue[4]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             PRODTRF.XValue[4]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.
   IF i > 4 THEN
      ASSIGN PRODTRF.XValue[5]:LABEL IN BROWSE MAIN-BRW = " " + ENTRY(5, PC_XList, "|")
             PRODTRF.XValue[5]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             PRODTRF.XValue[5]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             PRODTRF.XValue[5]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.
   IF i > 5 THEN
      ASSIGN PRODTRF.XValue[6]:LABEL IN BROWSE MAIN-BRW = " " + ENTRY(6, PC_XList, "|")
             PRODTRF.XValue[6]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             PRODTRF.XValue[6]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             PRODTRF.XValue[6]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.
   IF i > 7 THEN
      ASSIGN PRODTRF.XValue[7]:LABEL IN BROWSE MAIN-BRW = " " + ENTRY(7, PC_XList, "|")
             PRODTRF.XValue[7]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             PRODTRF.XValue[7]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             PRODTRF.XValue[7]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.
   IF i > 8 THEN
      ASSIGN PRODTRF.XValue[8]:LABEL IN BROWSE MAIN-BRW = " " + ENTRY(8, PC_XList, "|")
             PRODTRF.XValue[8]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             PRODTRF.XValue[8]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             PRODTRF.XValue[8]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.
   IF i > 9 THEN
      ASSIGN PRODTRF.XValue[9]:LABEL IN BROWSE MAIN-BRW = " " + ENTRY(9, PC_XList, "|")
             PRODTRF.XValue[9]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
             PRODTRF.XValue[9]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
             PRODTRF.XValue[9]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15.
   RUN DisableBrowse.
   DISPLAY LL_Used WITH FRAME MAIN-FRAME.
   IF LL_FleetPolicy THEN DO:
      DISPLAY cPolicyName LL_FleetPolicy WITH FRAME MAIN-FRAME.
      ENABLE LL_FleetPolicy WITH FRAME MAIN-FRAME.
   END.
   IF LL_CanEdit THEN DO:
      FOR EACH PRODTRF WHERE PRODTRF.Product = "L-" + PC_Product
                         AND PRODTRF.Str_No = PI_StrNo 
                         AND PRODTRF.ZValue BEGINS PC_TarifType NO-LOCK:
          CREATE T-PRODTRF.
          BUFFER-COPY   PRODTRF
                   TO T-PRODTRF.
      END.
   END.
   B_Copy:SENSITIVE = LL_CanEdit AND (LI_NbrTrf > 1).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetTables MAIN-FRAME 
PROCEDURE SetTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cProdStr AS CHAR NO-UNDO.
DEF VAR iPolSerNo AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    ASSIGN cProdStr = PC_Product
           iPolSerNo = 0
           LL_FleetPolicy = no.
    IF NUM-ENTRIES(PC_Product, "-") > 1 THEN DO:
       ASSIGN cProdStr = ENTRY(1,PC_Product,"-")
              iPolSerNo = INTEGER(ENTRY(2,PC_Product,"-"))
              LL_FleetPolicy = yes.
       FIND POLCOM WHERE POLCOM.Pol_SerNo = iPolSerNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN RETURN "NO-FLEET-MAIN".
       cPolicyName = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Pol_SerNo)) +
                     " - " + POLCOM.PolicyName.
    END.

    FIND PRODUCT WHERE PRODUCT.Product = cProdStr NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
    RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Cur).
      IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    FIND PRODSTR WHERE PRODSTR.Product = PC_Product
                   AND PRODSTR.Str_No  = PI_StrNo   NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
    ASSIGN LL_Current = (PRODUCT.Prod_Str = PRODSTR.Str_No)
           LC_Cur     = ENTRY(1, LC_Cur)
           CB_ZList:DELIMITER  = "|"
           CB_ZList:LIST-ITEMS = PC_ZList
           CB_ZList  = ENTRY(1,PC_ZList, "|")
           LC_ZValue = ENTRY(1,PC_ZCodes,"|")
           LI_NbrTrf = NUM-ENTRIES(PC_ZList, "|")
           LI_NbrCol = NUM-ENTRIES(PC_XList, "|")
           LL_Logged = no
           LC_LogMsg = "*** TARIF Product Limit: " + PC_Product + "-" + STRING(PI_StrNo,"999") + " MODIFIED ***"
           LC_LimTable = "_MED-" + PC_TarifType + "DATA".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UndoChanges MAIN-FRAME 
PROCEDURE UndoChanges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MESSAGE "Sure you want to Undo your Changes" SKIP(1)
           "   and Restore the OLD Tarifs?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Undo Changes?"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   CLOSE QUERY MAIN-BRW.
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH T-PRODTRF NO-LOCK,
       EACH   PRODTRF WHERE PRODTRF.Product = T-PRODTRF.Product
                        AND PRODTRF.Str_No  = T-PRODTRF.Str_No
                        AND PRODTRF.ZValue  = T-PRODTRF.ZValue
                        AND PRODTRF.YValue  = T-PRODTRF.YValue:
          DO i = 1 TO 20:
          ASSIGN PRODTRF.XValue[i] = T-PRODTRF.XValue[i].
       END.
   END.
   SESSION:SET-WAIT-STATE("").
   RUN SysLog IN DQ-LIB1 (LC_LogMsg + " RESTORED ***").
   OPEN QUERY MAIN-BRW
          FOR EACH PRODTRF WHERE PRODTRF.Product = "L-" + PC_Product
                             AND PRODTRF.Str_No = PI_StrNo
                             AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue) NO-LOCK,
              EACH CODES WHERE CODES.Tbl_Name = LC_LimTable
                           AND CODES.Code = PRODTRF.YValue NO-LOCK.
   DISPLAY MAIN-BRW.
   RUN DisableBrowse.
   B_Edit:SENSITIVE = LL_CanEdit.
   MESSAGE "Old Tarifs were Restored" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   APPLY "ENTRY" TO MAIN-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

