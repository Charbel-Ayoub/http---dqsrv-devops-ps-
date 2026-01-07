&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: insur\tech\PRDSTR.w
 Description: Insurance Product Technical Strategy
------------------------------------------------------------------------*/
&SCOPED-DEFINE MODULE           PRDSTR
&SCOPED-DEFINE MAIN-TABLE       CODES
&SCOPED-DEFINE PRE-RUN          InitialiseWindow
&SCOPED-DEFINE RUN-CLOSE-CODE   MAIN-CLOSE-CODE
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAMETER ENTITY-RECID AS RECID NO-UNDO.
    DEF INPUT PARAMETER PC_ProdKey   AS CHAR  NO-UNDO.
    DEF INPUT PARAMETER WIN-HANDLE   AS WIDGET-HANDLE NO-UNDO.
&ELSE
   DO:
      DEF VAR ENTITY-RECID AS RECID  NO-UNDO.
      DEF VAR PC_ProdKey   AS CHAR   INIT "_$MEDIC" NO-UNDO.
      FIND PRODSTR WHERE PRODSTR.Product = "MDI"
                     AND PRODSTR.Str_No  = 2 NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".
      ASSIGN ENTITY-RECID = RECID(PRODSTR).
   END.
&ENDIF

DEF VAR LC_ShowAll     AS CHAR  INIT "Z" NO-UNDO.
DEF VAR MAIN-REC       AS RECID NO-UNDO.
DEF VAR B-MVISTR-REC   AS RECID NO-UNDO.
DEF VAR LC_StrKey      AS CHAR  NO-UNDO.
DEF VAR P_Action       AS CHAR  INIT "VIEW" NO-UNDO.
DEF VAR LC_Section     AS CHAR  NO-UNDO.
DEF VAR LC_List        AS CHAR  NO-UNDO.
DEF VAR LC_Format      AS CHAR  NO-UNDO.
DEF VAR LL_Decimal     AS LOG   NO-UNDO.
DEF VAR LL_Combo       AS LOG   NO-UNDO.
DEF VAR LC_Label       AS CHAR  NO-UNDO.
DEF VAR LC_Title       AS CHAR  NO-UNDO.
DEF VAR LC_Assist      AS CHAR  NO-UNDO.
DEF VAR LD_Value       AS DEC   NO-UNDO.
DEF VAR LC_Item        AS CHAR  NO-UNDO.
DEF VAR LC_Value       AS CHAR  NO-UNDO.
DEF VAR LI_ItemPos     AS INT   NO-UNDO.
DEF VAR LC_CBList      AS CHAR  NO-UNDO.
DEF VAR LC_CBValues    AS CHAR  NO-UNDO.
DEF VAR LC_CondParam   AS CHAR  NO-UNDO.
DEF VAR LC_CondValue   AS CHAR  NO-UNDO.
DEF VAR LC_Param       AS CHAR  NO-UNDO.
DEF VAR LC_PValue      AS CHAR  NO-UNDO.
DEF VAR LC_CoversList  AS CHAR  NO-UNDO.
DEF VAR LC_CoversCodes AS CHAR  NO-UNDO.
DEF VAR LR_CODES-REC   AS RECID NO-UNDO.
DEF VAR LL_Logged      AS LOG   NO-UNDO.
DEF VAR LC_MsgLog      AS CHAR  NO-UNDO.
DEF VAR LL_CanDelete   AS LOG   NO-UNDO.

DEF VAR cProdStr AS CHAR NO-UNDO.
DEF VAR iPolSerNo AS INT NO-UNDO.
DEF VAR cTarifName AS CHAR NO-UNDO.

DEF BUFFER B-MVISTR FOR CODES LABEL "Product Strategy".

DEF BUFFER ZCODES    FOR CODES.
DEF BUFFER YCODES    FOR CODES.
DEF BUFFER B-PRODTRF FOR PRODTRF.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME ITEMS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES

/* Definitions for BROWSE ITEMS-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-ITEMS-BRW (SUBSTRING (CODES.Code,5,5)) ~
CODES.Eng_Full ~
(TRIM((IF CODES.Repl_With = "" THEN (STRING(DECIMAL(ENTRY(LOOKUP ("\" + SUBSTR(CODES.Code,5),LC_List) + 1, LC_List)), LC_Format)) ELSE IF CODES.Repl_With = "D" THEN (STRING(DECIMAL(ENTRY(LOOKUP ("\" + SUBSTR(CODES.Code,5,5),LC_List) + 1, LC_List)), CODES.Eng_Short)) ELSE (ENTRY(LOOKUP ("\" + SUBSTR(CODES.Code,5,5),LC_List) + 1, LC_List))))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ITEMS-BRW 
&Scoped-define QUERY-STRING-ITEMS-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = PC_ProdKey ~
 AND CODES.Code BEGINS LC_Section ~
 AND NOT CODES.Code_Status NO-LOCK
&Scoped-define OPEN-QUERY-ITEMS-BRW OPEN QUERY ITEMS-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = PC_ProdKey ~
 AND CODES.Code BEGINS LC_Section ~
 AND NOT CODES.Code_Status NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ITEMS-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-ITEMS-BRW CODES


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW CODES.Frn_Short CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = PC_ProdKey ~
 AND CODES.Code_Status NO-LOCK ~
    BY CODES.Frn_Short
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH CODES ~
      WHERE CODES.Tbl_Name = PC_ProdKey ~
 AND CODES.Code_Status NO-LOCK ~
    BY CODES.Frn_Short.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW CODES


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Edit B_Reports B_Help B_Done MAIN-BRW ~
Bn_Copy LL_Advance LL_Used ITEMS-BRW LL_CanEdit 
&Scoped-Define DISPLAYED-OBJECTS LC_Type LL_Advance LL_Used CB_Cover ~
LC_Condition LL_CanEdit LC_Product LC_ProductDesc LI_StrNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Product LC_ProductDesc LI_StrNo 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Copy 
     LABEL "Copy &From":L 
     SIZE 15.2 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_Tarif 
     LABEL "Update &Tarif":L 
     SIZE 76.8 BY 1.57 TOOLTIP "Update Product Tarif"
     FONT 23.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "&Done":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON B_Edit 
     IMAGE-UP FILE "icons/edit_u":U
     IMAGE-DOWN FILE "icons/edit_d":U
     IMAGE-INSENSITIVE FILE "icons/edit_h":U
     LABEL "Edit":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Reports 
     IMAGE-UP FILE "icons/print_u":U
     IMAGE-DOWN FILE "icons/print_d":U
     IMAGE-INSENSITIVE FILE "icons/print_h":U
     LABEL "Report":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE VARIABLE CB_Cover AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cover" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 64.6 BY 1 TOOLTIP "Select Coverage"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cPolicyName AS CHARACTER FORMAT " X(256)":U 
     LABEL "Policy" 
      VIEW-AS TEXT 
     SIZE 92 BY .81 TOOLTIP "Fleet Policy no"
     BGCOLOR 14 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Condition AS CHARACTER FORMAT "X(256)":U 
     LABEL "Condition" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 42 BY 1.05
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(3)" 
     LABEL "Product" 
      VIEW-AS TEXT 
     SIZE 9.2 BY .62
     BGCOLOR 7 FGCOLOR 14 .

DEFINE VARIABLE LC_ProductDesc AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 62.4 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER FORMAT "X(18)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 19.8 BY 1.29
     BGCOLOR 7 FGCOLOR 14 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_StrNo AS INTEGER FORMAT " 9999":U INITIAL 0 
     LABEL "Strategy#" 
      VIEW-AS TEXT 
     SIZE 6.8 BY .62
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-67
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.8 BY 1.67.

DEFINE VARIABLE LL_Advance AS LOGICAL INITIAL no 
     LABEL "&Advance after Edit":L 
     VIEW-AS TOGGLE-BOX
     SIZE 22.2 BY .86 TOOLTIP "Activate to auto-advance after Editing"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_CanEdit AS LOGICAL INITIAL no 
     LABEL "Can Edit":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.8 BY .86
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_FleetPolicy AS LOGICAL INITIAL no 
     LABEL "Fleet Policy" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.2 BY .62
     BGCOLOR 14 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Used AS LOGICAL INITIAL no 
     LABEL "Used" 
     VIEW-AS TOGGLE-BOX
     SIZE 10.8 BY .81 TOOLTIP "Product Strategy has been Used"
     FGCOLOR 4 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ITEMS-BRW FOR 
      CODES SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ITEMS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ITEMS-BRW MAIN-FRAME _STRUCTURED
  QUERY ITEMS-BRW NO-LOCK DISPLAY
      (SUBSTRING (CODES.Code,5,5)) COLUMN-LABEL "Code" FORMAT "X(10)":U
            COLUMN-FGCOLOR 4
      CODES.Eng_Full COLUMN-LABEL "Item" FORMAT "X(48)":U COLUMN-FONT 4
            LABEL-FGCOLOR 4 LABEL-BGCOLOR 15
      (TRIM((IF CODES.Repl_With = "" THEN (STRING(DECIMAL(ENTRY(LOOKUP ("\" + SUBSTR(CODES.Code,5),LC_List) + 1, LC_List)), LC_Format)) ELSE IF CODES.Repl_With = "D" THEN (STRING(DECIMAL(ENTRY(LOOKUP ("\" + SUBSTR(CODES.Code,5,5),LC_List) + 1, LC_List)), CODES.Eng_Short)) ELSE (ENTRY(LOOKUP ("\" + SUBSTR(CODES.Code,5,5),LC_List) + 1, LC_List)))))
            WIDTH 12.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 76.8 BY 12.95
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      CODES.Frn_Short COLUMN-LABEL "Code" FORMAT "X(3)":U COLUMN-FGCOLOR 4
      CODES.Eng_Full COLUMN-LABEL "Section" FORMAT "X(40)":U COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 51.6 BY 16.43
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Edit AT ROW 1.33 COL 106.8 HELP
          "Modify Selected Cover"
     B_Reports AT ROW 1.33 COL 113 HELP
          "Print Components"
     B_Help AT ROW 1.33 COL 118.6 HELP
          "Get Help"
     B_Done AT ROW 1.33 COL 124.4 HELP
          "Done"
     LL_FleetPolicy AT ROW 2.1 COL 89
     MAIN-BRW AT ROW 3.05 COL 2.4 HELP
          "Select Section"
     LC_Type AT ROW 3.33 COL 52.4 COLON-ALIGNED NO-LABEL
     Bn_Copy AT ROW 3.48 COL 115.8 HELP
          "Copy Strategy From"
     LL_Advance AT ROW 3.67 COL 76.6 HELP
          "Select to Advance to Next Item After Editing."
     LL_Used AT ROW 3.71 COL 103.4
     ITEMS-BRW AT ROW 4.76 COL 54.4 HELP
          "Select Item and press [Enter] to Edit"
     Bn_Tarif AT ROW 17.91 COL 54.4 HELP
          "Copy Strategy From"
     CB_Cover AT ROW 19.67 COL 8.2 COLON-ALIGNED HELP
          "Select Cover where Sum Insured and Premium would go"
     LC_Condition AT ROW 19.67 COL 72.2 COLON-ALIGNED
     LL_CanEdit AT ROW 19.86 COL 118.6
     LC_Product AT ROW 1.19 COL 10.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_ProductDesc AT ROW 1.19 COL 22 NO-LABEL
     LI_StrNo AT ROW 1.19 COL 95.2 COLON-ALIGNED
     cPolicyName AT ROW 2 COL 4.6
     RECT-67 AT ROW 1.19 COL 106
     SPACE(2.39) SKIP(18.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Product Underwriting Strategy".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_FleetPolicy MAIN-FRAME */
/* BROWSE-TAB ITEMS-BRW LL_Used MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_Tarif IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_Tarif:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PRDSTR-MAIN".

/* SETTINGS FOR COMBO-BOX CB_Cover IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       CB_Cover:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPolicyName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       cPolicyName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Condition IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
ASSIGN 
       LC_Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN LC_ProductDesc IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Type IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_StrNo IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_FleetPolicy IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_FleetPolicy:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-67 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ITEMS-BRW
/* Query rebuild information for BROWSE ITEMS-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _Where[1]         = "CODES.Tbl_Name = PC_ProdKey
 AND CODES.Code BEGINS LC_Section
 AND NOT CODES.Code_Status"
     _FldNameList[1]   > "_<CALC>"
"(SUBSTRING (CODES.Code,5,5))" "Code" "X(10)" ? ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Item" "X(48)" "character" ? ? 4 15 4 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(TRIM((IF CODES.Repl_With = """" THEN (STRING(DECIMAL(ENTRY(LOOKUP (""\"" + SUBSTR(CODES.Code,5),LC_List) + 1, LC_List)), LC_Format)) ELSE IF CODES.Repl_With = ""D"" THEN (STRING(DECIMAL(ENTRY(LOOKUP (""\"" + SUBSTR(CODES.Code,5,5),LC_List) + 1, LC_List)), CODES.Eng_Short)) ELSE (ENTRY(LOOKUP (""\"" + SUBSTR(CODES.Code,5,5),LC_List) + 1, LC_List)))))" ? ? ? ? ? ? ? ? ? no ? no no "12.6" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE ITEMS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.CODES"
     _Options          = "NO-LOCK"
     _OrdList          = "sna.CODES.Frn_Short|yes"
     _Where[1]         = "CODES.Tbl_Name = PC_ProdKey
 AND CODES.Code_Status"
     _FldNameList[1]   > ims.CODES.Frn_Short
"CODES.Frn_Short" "Code" "X(3)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Section" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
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
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Product Underwriting Strategy */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Copy MAIN-FRAME
ON CHOOSE OF Bn_Copy IN FRAME MAIN-FRAME /* Copy From */
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   DEF VAR LC_FProd  AS CHAR          NO-UNDO.
   DEF VAR LI_FStrNo AS INT           NO-UNDO.
   DEF VAR LC_TProd  AS CHAR          NO-UNDO.
   DEF VAR LI_TStrNo AS INT           NO-UNDO.
   DEF VAR LC_From   AS CHAR          NO-UNDO.
   DEF VAR LC_To     AS CHAR          NO-UNDO.
   DEF VAR LI_From   AS INT           NO-UNDO.
   DEF VAR LI_ToPos  AS INT           NO-UNDO.

   ASSIGN LC_RETURN = "".
   RUN help\PrdTStr.w(PC_ProdKey, False, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? AND
      LC_RETURN <> "" THEN DO:
      ASSIGN LC_WORK = ENTRY(1,LC_RETURN)
             LL_Work = no.
      IF LC_Work = LC_StrKey THEN DO:
         MESSAGE "Cannot Copy a Strategy on itself!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_From = REPLACE(LC_Work,   "_", "")
             LC_From = REPLACE(LC_From,   "$", "")
             LC_From = REPLACE(LC_From,   "(", "")
             LC_From = REPLACE(LC_From,   ")", ":")
             LC_To   = REPLACE(LC_StrKey, "_", "")
             LC_To   = REPLACE(LC_To,     "$", "")
             LC_To   = REPLACE(LC_To,     "(", "")
             LC_To   = REPLACE(LC_To,     ")", ":").
      MESSAGE "Copying Strategy [" + LC_From + "] to Replace" SKIP
              "Replace Strategy [" + LC_To   + "]" SKIP(1)
              "Would you like to Proceed?" 
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
       TITLE "Please Confirm Action"
       UPDATE LL_WORK.

      IF NOT LL_WORK THEN RETURN NO-APPLY.
      
      FOR EACH CODES WHERE CODES.Tbl_Name = LC_Work NO-LOCK:
          FIND B-MVISTR WHERE B-MVISTR.Tbl_Name = LC_StrKey
                          AND B-MVISTR.Code     = CODES.Code 
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-MVISTR THEN DO:
             CREATE B-MVISTR.
             ASSIGN B-MVISTR.Tbl_Name = LC_StrKey
                    B-MVISTR.Code     = CODES.Code
                    B-MVISTR.Code_Status  = no.
          END.
          ASSIGN B-MVISTR.Eng_Full  = CODES.Eng_Full
                 B-MVISTR.Repl_With = CODES.Repl_With.
          FIND B-MVISTR WHERE B-MVISTR.Tbl_Name = LC_StrKey
                          AND B-MVISTR.Code     = CODES.Code NO-LOCK NO-ERROR.
      END.
      RUN SysLog IN DQ-LIB1 ("*** U/W STRATEGY - " + LC_From + " Copied to " +
                             LC_To + " ***").
      ASSIGN LI_From   = INDEX(LC_Work, ")") + 1
             LI_ToPos  = INDEX(LC_Work, "-").
      IF LI_From = 0 OR LI_ToPos = 0 THEN DO:
         MESSAGE "Invalid Strategy Name [" + LC_Work + "]." SKIP
           VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_FProd  = SUBSTR(LC_Work,LI_From,(LI_ToPos - LI_From))
             LI_FStrNo = INTEGER(SUBSTR(LC_Work,(LI_ToPos + 1),4))

             LI_From   = INDEX(LC_StrKey, ")") + 1
             LI_ToPos  = INDEX(LC_StrKey, "-").
      IF LI_From = 0 OR LI_ToPos = 0 THEN DO:
         MESSAGE "Invalid Strategy Name [" + LC_StrKey + "]." SKIP
           VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_TProd  = SUBSTR(LC_StrKey,LI_From,(LI_ToPos - LI_From))
             LI_TStrNo = INTEGER(SUBSTR(LC_StrKey,(LI_ToPos + 1),4))
             LL_Work   = no.
      FOR EACH PRODTRF WHERE PRODTRF.Product = LC_TProd
                         AND PRODTRF.Str_No  = LI_TStrNo:
          DELETE PRODTRF.
      END.
      
      FOR EACH PRODTRF WHERE PRODTRF.Product = LC_FProd
                         AND PRODTRF.Str_No  = LI_FStrNo NO-LOCK:
          ASSIGN LL_Work = yes.
          CREATE B-PRODTRF.
          BUFFER-COPY   PRODTRF
                   TO B-PRODTRF
               ASSIGN B-PRODTRF.Product = LC_TProd
                      B-PRODTRF.Str_No  = LI_TStrNo.
      END.
      IF LL_Work THEN
         RUN SysLog IN DQ-LIB1 ("*** U/W STRATEGY Tarif was Copied too ***").
      
      MESSAGE "Strategy [" + LC_From + "] has been Copied to" SKIP
              "Strategy [" + LC_To + "]"
         VIEW-AS ALERT-BOX INFORMATION.
      MAIN-BRW:REFRESH().
      GET FIRST MAIN-BRW NO-LOCK.
      REPOSITION MAIN-BRW TO RECID RECID(CODES) NO-ERROR.
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Tarif
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Tarif MAIN-FRAME
ON CHOOSE OF Bn_Tarif IN FRAME MAIN-FRAME /* Update Tarif */
DO:
   DEF VAR LC_ZYXValues AS CHAR NO-UNDO.
   DEF VAR LC_ZTable    AS CHAR NO-UNDO.        /* Plans */
   DEF VAR LC_YTable    AS CHAR NO-UNDO.        /* Rows */
   DEF VAR LC_XTable    AS CHAR NO-UNDO.        /* Columns */
   DEF VAR LC_TarifType AS CHAR NO-UNDO.        /* Trarif Type */
   
   /* String Structure:   TBL:PLAN-ROWS-COLS-TYPE 
      TYPE is a ONE Character CODE used to differentiate between several types
           of Tarifs in the same Strategy (ie. Medical I/P and O/P 
           If Only ONE TARIF exists then TYPE is not Entered (ie. Motor)  */

   IF SUBSTR(LC_Value,1,4) = "TBL:" THEN DO:
      ASSIGN LC_ZYXValues = SUBSTR(LC_Value,5)
             LC_ZTable    = ENTRY(1, LC_ZYXValues, "-")
             LC_YTable    = ENTRY(2, LC_ZYXValues, "-")
             LC_XTable    = ENTRY(3, LC_ZYXValues, "-")
             LC_TarifType = "".
      IF NUM-ENTRIES(LC_ZYXValues,"-") = 4 THEN 
         ASSIGN LC_TarifType = ENTRY(4, LC_ZYXValues, "-").

      IF LC_YTable = "$LM" THEN
         RUN EditLimitsTable (LC_ZTable, LC_XTable, LC_TarifType).
      ELSE
         RUN EditTarifTable  (LC_ZTable, LC_YTable, LC_XTable, LC_TarifType).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   DEF VAR LC_ComboData AS CHAR NO-UNDO.
   IF SUBSTR(LC_Value,1,4) = "TBL:" AND
      (NUM-ENTRIES(SUBSTR(LC_Value,5),"-") = 3) AND
      NOT GL_Develop THEN RETURN NO-APPLY.
   
   IF NOT LL_Logged THEN DO:
      ASSIGN LL_Logged = yes.
      RUN SysLog IN DQ-LIB1 (LC_MsgLog).
   END.
   IF LL_Decimal THEN DO:
      LD_Value = DECIMAL(LC_Value).
      RUN util\InpDec.w (LC_Label, LC_Title, LC_Format, LC_Assist,
                         INPUT-OUTPUT LD_Value).
      ENTRY(LI_ItemPos + 1, LC_List) = TRIM(STRING(LD_Value,"->>>>>>>>>.<<<")).
      RUN PutItem.
   END.
   ELSE DO:
      IF LL_Combo THEN DO:
         ASSIGN /* LI_Work      = LOOKUP(LC_Value,LC_CBValues) */
                LC_ComboData = LC_CBList + "|" + LC_CBValues
                LC_Work      = LC_Value.
         /* IF LI_Work = 0 
            THEN LC_Work = ENTRY(1,LC_CBList).
            ELSE LC_Work = ENTRY(LI_Work, LC_CBList). */
         RUN util\InpCombo.w (LC_Label, LC_Title, LC_ComboData, LC_Assist,
                              INPUT-OUTPUT LC_Work,
                              INPUT-OUTPUT LL_Work).
         IF NOT LL_Work THEN DO:
            ASSIGN ENTRY(LI_ItemPos + 1, LC_List) = LC_Work.
            RUN PutItem.
         END.
      END.
      ELSE DO:
         RUN util\InpChar.w (LC_Label, LC_Title, LC_Format, LC_Assist,
                             INPUT-OUTPUT LC_Value,
                             INPUT-OUTPUT LL_WORK).
         ASSIGN ENTRY(LI_ItemPos + 1, LC_List) = LC_Value.
         RUN PutItem.
      END.
   END.
   ASSIGN LL_WORK = ITEMS-BRW:REFRESH().  
   IF LL_Advance THEN DO:
      LR_Work = RECID(CODES).
      GET NEXT ITEMS-BRW NO-LOCK.
      IF AVAILABLE CODES THEN
         LR_Work = RECID(CODES).
      REPOSITION ITEMS-BRW TO RECID LR_Work NO-ERROR.
   END.
   APPLY "VALUE-CHANGED" TO ITEMS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN help\AppHelp.p ({&SELF-NAME}:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reports
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reports MAIN-FRAME
ON CHOOSE OF B_Reports IN FRAME MAIN-FRAME /* Report */
DO:
  RUN insur\tech\R-PrdStr.p (PC_ProdKey, LC_StrKey, OUTPUT LC_Work).
  RUN util\ViewFilD.w (LC_Work).
  APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Cover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Cover MAIN-FRAME
ON VALUE-CHANGED OF CB_Cover IN FRAME MAIN-FRAME /* Cover */
DO:
   ASSIGN {&SELF-NAME}
          LI_WORK = {&SELF-NAME}:LOOKUP({&SELF-NAME})
          LC_WORK = ENTRY(LI_WORK, LC_CoversCodes).
   FIND B-MVISTR WHERE RECID(B-MVISTR) = B-MVISTR-REC EXCLUSIVE NO-ERROR.
   IF NOT AVAILABLE B-MVISTR THEN DO:
      MESSAGE "Wrong Logic - It must Exist!".
      RETURN NO-APPLY.
   END.
   ASSIGN B-MVISTR.Repl_With = LC_WORK.
   FIND B-MVISTR WHERE RECID(B-MVISTR) = B-MVISTR-REC NO-LOCK NO-ERROR.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ITEMS-BRW
&Scoped-define SELF-NAME ITEMS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-FRAME
ON ENTRY OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN CB_Cover:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-FRAME
ON RETURN OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES AND B_Edit:SENSITIVE THEN 
      APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ITEMS-BRW MAIN-FRAME
ON VALUE-CHANGED OF ITEMS-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES THEN DO:
      ASSIGN B_Edit:SENSITIVE = (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") AND LL_CanDelete
             Bn_Copy:SENSITIVE = (ENTRY(1,Bn_Copy:PRIVATE-DATA) = "1") AND LL_CanDelete
             LC_Item  = "\" + SUBSTR(CODES.Code,5)
             LC_Label = CODES.Eng_Full
             LI_ItemPos = LOOKUP(LC_Item, LC_List).
      IF LC_Type = "Parameters" THEN DO:
         ASSIGN LC_Assist = "Enter Value for: " + LC_Label
                LC_Format  = CODES.Eng_Short
                LL_Decimal = (CODES.Repl_With = "D")
                LL_Combo   = (CODES.Repl_With = "CB")
                LC_CondParam = CODES.Arb_Full
                LL_CanEdit = LL_CanDelete.
         IF LC_CondParam <> "" THEN DO:
            ASSIGN LC_Param     = ENTRY(1,LC_CondParam,"=")
                   LC_PValue    = ENTRY(2,LC_CondParam,"=")
                   LI_Work      = LOOKUP("\" + LC_Param, LC_List)
                   LC_CondValue = ENTRY(LI_Work + 1, LC_List)
                   LL_CanEdit   = (LOOKUP(LC_CondValue,LC_PValue) > 0) AND LL_CanDelete
                   LC_Condition:SCREEN-VALUE = LC_CondParam
                   LC_Condition:VISIBLE = yes.
         END.
         ELSE DO:
            ASSIGN LC_Condition:VISIBLE = no.
         END.
      END.
      ELSE DO:
         ASSIGN LC_Assist  = "Enter " + LC_Type + " for " + LC_Title + " Value of: " + LC_Label
                LL_Combo   = no
                LL_CanEdit = yes
                LC_Condition:VISIBLE = no.
      END.
      
      ASSIGN LL_CanEdit:SCREEN-VALUE = STRING(LL_CanEdit,"yes/no")
             LL_CanEdit:VISIBLE = yes
             B_Edit:SENSITIVE = B_Edit:SENSITIVE AND LL_CanEdit.
         
      IF LI_ItemPos = 0 THEN DO:
         ASSIGN LC_List = LC_List + "," + LC_Item + "," +
                          (IF LL_Decimal THEN "0" ELSE "")
                LI_ItemPos = LOOKUP(LC_Item, LC_List).
      END.
      ASSIGN LC_Value  = ENTRY(LI_ItemPos + 1, LC_List).
      IF LL_Combo THEN
         ASSIGN LC_CBList   = CODES.Frn_Short
                LC_CBValues = CODES.Arb_Short.
      ELSE
         ASSIGN LC_CBList   = ""
                LC_CBValues = "".
      IF SUBSTR(LC_Value,1,4) = "TBL:" AND
         (NUM-ENTRIES(SUBSTR(LC_Value,5),"-") >= 3) THEN
         ASSIGN Bn_Tarif:LABEL   = (IF LL_CanDelete THEN "Update " ELSE "View ") + CODES.Eng_Full
                Bn_Tarif:VISIBLE = yes
                Bn_Tarif:SENSITIVE = yes
                LL_CanEdit   = GL_Develop
                LL_CanEdit:SCREEN-VALUE = STRING(LL_CanEdit,"yes/no").
      ELSE 
         ASSIGN Bn_Tarif:VISIBLE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Advance
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Advance MAIN-FRAME
ON VALUE-CHANGED OF LL_Advance IN FRAME MAIN-FRAME /* Advance after Edit */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_CanEdit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_CanEdit MAIN-FRAME
ON VALUE-CHANGED OF LL_CanEdit IN FRAME MAIN-FRAME /* Can Edit */
DO:
   ASSIGN {&SELF-NAME}:SCREEN-VALUE = STRING({&SELF-NAME},"yes/no").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_FleetPolicy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_FleetPolicy MAIN-FRAME
ON VALUE-CHANGED OF LL_FleetPolicy IN FRAME MAIN-FRAME /* Fleet Policy */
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
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN B_Edit:SENSITIVE     = no
          LC_Condition:VISIBLE = no
          LL_CanEdit:VISIBLE   = no
          Bn_Tarif:VISIBLE     = no
          LL_WORK = MAIN-BRW:SELECT-FOCUSED-ROW().      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON LEFT-MOUSE-DBLCLICK OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   APPLY "RETURN" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON RETURN OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   GET FIRST ITEMS-BRW NO-LOCK.
   IF AVAILABLE CODES THEN DO:
      REPOSITION ITEMS-BRW TO RECID RECID(CODES).
      APPLY "VALUE-CHANGED" TO ITEMS-BRW.
   END.
   APPLY "ENTRY" TO ITEMS-BRW.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE CODES THEN DO:
      ASSIGN LL_WORK = MAIN-BRW:SELECT-FOCUSED-ROW()
             LC_Type      = CODES.Repl_With
             LC_Section   = SUBSTR(CODES.Code,1,3)
             LC_Type:SCREEN-VALUE = LC_Type
             LC_Title   = CODES.Eng_Full
             LL_Decimal = (IF LC_Type = "Loading"    OR
                              LC_Type = "Rate %"     OR
                              LC_Type = "Rate/mil"   OR
                              LC_Type = "Amount/Nbr" OR
                              LC_Type = "Premium" 
                              THEN yes ELSE no).
          /* LC_Format = (IF LC_Type = "Loading" 
                             THEN "->>9.99 %"
                             ELSE (IF LC_Type = "Premium" 
                                      THEN ">>>,>>9"
                                      ELSE CODES.Eng_Short)). */
      CASE LC_Type:
           WHEN "Loading"    THEN ASSIGN LC_Format = "->>9.99 %"
                                         CB_Cover:VISIBLE = no.
           WHEN "Rate %"     THEN ASSIGN LC_Format = ">>9.99 %"
                                         CB_Cover:VISIBLE = yes.
           WHEN "Rate/mil"   THEN ASSIGN LC_Format = ">>9.999/mil"
                                         CB_Cover:VISIBLE = yes.
           WHEN "Premium"    THEN ASSIGN LC_Format = ">>>,>>9"
                                         CB_Cover:VISIBLE = yes.
           WHEN "Amount/Nbr" THEN ASSIGN LC_Format = ">>>,>>>,>>9"
                                         CB_Cover:VISIBLE = no.
           OTHERWISE              ASSIGN LC_Format = CODES.Eng_Short
                                         CB_Cover:VISIBLE = no.
      END CASE.
      
      FIND B-MVISTR WHERE B-MVISTR.Tbl_Name = LC_StrKey 
                      AND B-MVISTR.Code     = LC_Section NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-MVISTR THEN DO:
         MESSAGE "Section: " + LC_Section + " Not Found for " + LC_StrKey
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LC_List = "".
         IF SUBSTR(B_Edit:PRIVATE-DATA,1,1) = "1" THEN DO:
            CREATE B-MVISTR.
            ASSIGN B-MVISTR.Tbl_Name     = LC_StrKey
                   B-MVISTR.Code         = LC_Section
                   B-MVISTR.Code_Status  = no
                   B-MVISTR.Eng_Full     = LC_List
                   B-MVISTR.Eng_Short    = PC_ProdKey.
            FIND B-MVISTR WHERE B-MVISTR.Tbl_Name = LC_StrKey 
                            AND B-MVISTR.Code     = LC_Section NO-LOCK NO-ERROR.
         END.
      END.
      ASSIGN B-MVISTR-REC = RECID(B-MVISTR)
             LC_List = B-MVISTR.Eng_Full.
      IF CB_Cover:VISIBLE AND 
         (ENTRY(1,B_Edit:PRIVATE-DATA) = "1") THEN DO:
         ASSIGN CB_Cover:SENSITIVE = yes
                LI_Work = LOOKUP(B-MVISTR.Repl_with, LC_CoversCodes).
         IF LI_Work = 0 THEN LI_Work = 1.
         ASSIGN CB_Cover = ENTRY(LI_Work,CB_Cover:LIST-ITEMS).
         DISPLAY CB_Cover
            WITH FRAME MAIN-FRAME.
      END.
      OPEN QUERY ITEMS-BRW
             FOR EACH CODES WHERE CODES.Tbl_Name = PC_ProdKey
                              AND CODES.Code BEGINS LC_Section
                              AND NOT CODES.Code_Status NO-LOCK.

      ASSIGN ITEMS-BRW:TOOLTIP = LC_Title + ": " + LC_Type
             CODES.Eng_Full:LABEL IN BROWSE ITEMS-BRW = LC_Title +
                   (IF LC_Type = "Parameters" THEN "" ELSE (" " + LC_Type)).

      GET FIRST ITEMS-BRW NO-LOCK.

   END.
   ELSE DO:
      OPEN QUERY ITEMS-BRW
             FOR EACH CODES WHERE CODES.Tbl_Name = ?
                              AND CODES.Code BEGINS LC_Section
                              AND NOT CODES.Code_Status NO-LOCK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ITEMS-BRW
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
   RUN BtnSecur IN DQ-LIB1 (FRAME MAIN-FRAME:HANDLE, "{&MODULE}").
   RUN enable_UI.
   RUN InitializeFrame.
   IF RETURN-VALUE <> "" THEN
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   IF LL_FleetPolicy THEN DO:
      DISPLAY cPolicyName LL_FleetPolicy WITH FRAME MAIN-FRAME.
      ENABLE LL_FleetPolicy WITH FRAME MAIN-FRAME.
      LL_FleetPolicy:MOVE-TO-TOP().
   END.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.
FIND PRODSTR WHERE RECID(PRODSTR) = ENTITY-RECID NO-LOCK NO-ERROR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckIfUsed MAIN-FRAME 
PROCEDURE CheckIfUsed :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF iPolSerNo > 0 THEN DO:
      FIND LAST FLEETDET WHERE FLEETDET.Pol_SerNo = iPolSerNo 
                           AND FLEETDET.Rec_Type  = "1" NO-LOCK NO-ERROR.
      IF AVAILABLE FLEETDET THEN DO:
         LL_Used = (FLEETDET.FleetSeq = PRODSTR.Str_No).
         IF NOT LL_Used THEN DO:
            FOR EACH FLEETDET WHERE FLEETDET.Pol_SerNo = iPolSerNo 
                           AND FLEETDET.Rec_Type  = "1" NO-LOCK:
                IF FLEETDET.FleetSeq = PRODSTR.Str_No THEN DO:
                   LL_Used = yes.
                   LEAVE.
                END.
            END.
         END.
      END.
      FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = iPolSerNo
                      AND FLEETPOL.FleetSeq  = PRODSTR.Str_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN DO:
         MESSAGE "Could Not Find Fleet Mother Policy Strategy:" iPolSerNo "-" PRODSTR.Str_No SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      cTarifName = FLEETPOL.FleetDesc.
   END.
   ELSE DO:
      cTarifName = LC_ProductDesc.
      FIND LAST B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                           AND B-POLCOM.Product  = LC_Product NO-LOCK NO-ERROR.
      IF AVAILABLE B-POLCOM THEN DO:
         LL_Used = (B-POLCOM.Str_No = PRODSTR.Str_No).
         IF NOT LL_Used THEN DO:
            FOR EACH B-POLCOM WHERE B-POLCOM.Rec_Type = "0"
                                AND B-POLCOM.Product  = LC_Product 
                                AND B-POLCOM.PIN <> 1 NO-LOCK:
                IF B-POLCOM.Str_No = PRODSTR.Str_No THEN DO:
                   ASSIGN LL_Used = yes.
                   LEAVE.
                END.
            END.
         END.
      END.
   END.
   ASSIGN LL_CanDelete = (NOT LL_Used) OR GL_Develop.
   DISPLAY LL_Used WITH FRAME MAIN-FRAME.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditLimitsTable MAIN-FRAME 
PROCEDURE EditLimitsTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_ZTable       AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_XTable       AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_TarifType    AS CHAR NO-UNDO.

DEF VAR LC_ZValue             AS CHAR   NO-UNDO.
DEF VAR LC_YValue             AS CHAR   NO-UNDO.
DEF VAR LC_XValue             AS CHAR   NO-UNDO.
DEF VAR LC_ZList              AS CHAR   NO-UNDO.
DEF VAR LC_XList              AS CHAR   NO-UNDO.
DEF VAR LC_ZCodes             AS CHAR   NO-UNDO.
DEF VAR LC_XCodes             AS CHAR   NO-UNDO.
DEF VAR LC_CodeKey            AS CHAR   NO-UNDO.
DEF VAR LI_NCols              AS INT    NO-UNDO.
DEF VAR i                     AS INT    NO-UNDO.
DEF VAR cProdKey AS CHAR NO-UNDO.

ASSIGN LC_ZList  = ""
       LC_XList  = ""
       LC_ZCodes = ""
       LC_XCodes = ""
       cProdKey  = cProdStr + (IF LL_FleetPolicy
                                  THEN ("-" + TRIM(STRING(iPolSerNo)))
                                  ELSE "").

/* Get Columns */
FOR EACH ZCODES WHERE ZCODES.Tbl_Name  = PC_ProdKey
                  AND ZCODES.Code BEGINS PC_XTable + "-" NO-LOCK:
    ASSIGN LC_ZValue = REPLACE(ZCODES.Code, PC_XTable + "-", "")
           LC_XCodes = LC_XCodes + "|" + LC_ZValue
           LC_XList  = LC_XList  + "|" + ZCODES.Eng_Full.
END.
ASSIGN LC_XCodes = SUBSTR(LC_XCodes,2)
       LC_XList  = SUBSTR(LC_XList ,2)
       LI_NCols  = NUM-ENTRIES(LC_XCodes, "|").

FOR EACH ZCODES WHERE ZCODES.Tbl_Name  = PC_ProdKey
                  AND ZCODES.Code BEGINS PC_ZTable + "-" NO-LOCK:
    ASSIGN LC_ZValue = REPLACE(ZCODES.Code, PC_ZTable + "-", "")
           LC_ZCodes = LC_ZCodes + "|" + LC_ZValue
           LC_ZList  = LC_ZList  + "|" + ZCODES.Eng_Full.
    FOR EACH YCODES WHERE YCODES.Tbl_Name  = "_MED-" + PC_TarifType + "DATA" NO-LOCK:
        ASSIGN LC_YValue = YCODES.Code.
        FIND PRODTRF WHERE PRODTRF.Product = "L-" + cProdKey
                       AND PRODTRF.Str_No  = LI_StrNo
                       AND PRODTRF.ZValue  = (PC_TarifType + LC_ZValue)
                       AND PRODTRF.YValue  = LC_YValue NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODTRF THEN DO:
           CREATE PRODTRF.
           ASSIGN PRODTRF.Product = "L-" + cProdKey
                  PRODTRF.Str_No  = LI_StrNo
                  PRODTRF.ZValue  = PC_TarifType + LC_ZValue
                  PRODTRF.YValue  = LC_YValue
                  PRODTRF.XValue  = 0.
        END.
    END.
END.
ASSIGN LC_ZCodes = SUBSTR(LC_ZCodes,2)
       LC_ZList  = SUBSTR(LC_ZList, 2).
FOR EACH PRODTRF WHERE PRODTRF.Product = "L-" + cProdKey
                   AND PRODTRF.Str_No  = LI_StrNo:
    IF PC_TarifType <> "" THEN DO:
       IF SUBSTR(PRODTRF.ZValue,1,1) <> PC_TarifType THEN NEXT.
       LC_CodeKey = SUBSTR(PRODTRF.ZValue,2).
    END.
    ELSE
       LC_CodeKey = PRODTRF.ZValue.
    FIND ZCODES WHERE ZCODES.Tbl_Name = PC_ProdKey
                  AND ZCODES.Code     = PC_ZTable + "-" + LC_CodeKey
                   NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ZCODES THEN
       DELETE PRODTRF.
    ELSE DO:
       FIND ZCODES WHERE ZCODES.Tbl_Name = "_MED-" + PC_TarifType + "DATA"
                     AND ZCODES.Code     = PRODTRF.YValue
                      NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ZCODES THEN
          DELETE PRODTRF.
       ELSE DO:
          IF LI_NCols < 20 THEN DO:
             DO i = (LI_NCols + 1) TO 20:
                ASSIGN PRODTRF.XValue[i] = 0.
             END.
          END.
       END.
    END.
END.

RUN insur\tech\ProdLimt.w (cProdKey, LI_StrNo, PC_TarifType,
                           LC_ZCodes,  LC_ZList,
                           LC_XCodes,  LC_XList,
                           LL_Used).

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditTarifTable MAIN-FRAME 
PROCEDURE EditTarifTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_ZTable       AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_YTable       AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_XTable       AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_TarifType    AS CHAR NO-UNDO.

DEF VAR LC_ZValue             AS CHAR   NO-UNDO.
DEF VAR LC_YValue             AS CHAR   NO-UNDO.
DEF VAR LC_XValue             AS CHAR   NO-UNDO.
DEF VAR LC_ZList              AS CHAR   NO-UNDO.
DEF VAR LC_YList              AS CHAR   NO-UNDO.
DEF VAR LC_XList              AS CHAR   NO-UNDO.
DEF VAR LC_ZCodes             AS CHAR   NO-UNDO.
DEF VAR LC_YCodes             AS CHAR   NO-UNDO.
DEF VAR LC_XCodes             AS CHAR   NO-UNDO.
DEF VAR LC_CodeKey            AS CHAR   NO-UNDO.
DEF VAR LI_NCols              AS INT    NO-UNDO.
DEF VAR i                     AS INT    NO-UNDO.
DEF VAR cProdKey AS CHAR NO-UNDO.

ASSIGN LC_ZList  = ""
       LC_YList  = ""
       LC_XList  = ""
       LC_ZCodes = ""
       LC_YCodes = ""
       LC_XCodes = ""
       cProdKey  = PRODSTR.Product.

/* Get Columns */
FOR EACH ZCODES WHERE ZCODES.Tbl_Name  = PC_ProdKey
                  AND ZCODES.Code BEGINS PC_XTable + "-" NO-LOCK:
    ASSIGN LC_ZValue = REPLACE(ZCODES.Code, PC_XTable + "-", "")
           LC_XCodes = LC_XCodes + "|" + LC_ZValue
           LC_XList  = LC_XList  + "|" + ZCODES.Eng_Full.
END.
ASSIGN LC_XCodes = SUBSTR(LC_XCodes,2)
       LC_XList  = SUBSTR(LC_XList ,2)
       LI_NCols  = NUM-ENTRIES(LC_XCodes, "|").

FOR EACH ZCODES WHERE ZCODES.Tbl_Name  = PC_ProdKey
                  AND ZCODES.Code BEGINS PC_ZTable + "-" NO-LOCK:
    ASSIGN LC_ZValue = REPLACE(ZCODES.Code, PC_ZTable + "-", "")
           LC_ZCodes = LC_ZCodes + "|" + LC_ZValue
           LC_ZList  = LC_ZList  + "|" + ZCODES.Eng_Full.
    FOR EACH YCODES WHERE YCODES.Tbl_Name  = PC_ProdKey
                      AND YCODES.Code BEGINS PC_YTable + "-" NO-LOCK:
        ASSIGN LC_YValue = REPLACE(YCODES.Code, PC_YTable + "-", "")
               LC_YCodes = LC_YCodes + "|" + LC_YValue
               LC_YList  = LC_YList  + "|" + YCODES.Eng_Full.
        FIND PRODTRF WHERE PRODTRF.Product = cProdKey
                       AND PRODTRF.Str_No  = LI_StrNo
                       AND PRODTRF.ZValue  = (PC_TarifType + LC_ZValue)
                       AND PRODTRF.YValue  = LC_YValue NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODTRF THEN DO:
           CREATE PRODTRF.
           ASSIGN PRODTRF.Product = cProdKey
                  PRODTRF.Str_No  = LI_StrNo
                  PRODTRF.ZValue  = PC_TarifType + LC_ZValue
                  PRODTRF.YValue  = LC_YValue
                  PRODTRF.XValue  = 0.
        END.
    END.
END.
ASSIGN LC_ZCodes = SUBSTR(LC_ZCodes,2)
       LC_ZList  = SUBSTR(LC_ZList, 2)
       LC_YCodes = SUBSTR(LC_YCodes,2)
       LC_YList  = SUBSTR(LC_YList, 2).
FOR EACH PRODTRF WHERE PRODTRF.Product = cProdKey
                   AND PRODTRF.Str_No  = LI_StrNo:
    IF PC_TarifType <> "" THEN DO:
       IF SUBSTR(PRODTRF.ZValue,1,1) <> PC_TarifType THEN NEXT.
       LC_CodeKey = SUBSTR(PRODTRF.ZValue,2).
    END.
    ELSE
       LC_CodeKey = PRODTRF.ZValue.
    FIND ZCODES WHERE ZCODES.Tbl_Name = PC_ProdKey
                  AND ZCODES.Code     = PC_ZTable + "-" + LC_CodeKey
                   NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ZCODES THEN
       DELETE PRODTRF.
    ELSE DO:
       FIND ZCODES WHERE ZCODES.Tbl_Name = PC_ProdKey
                     AND ZCODES.Code     = PC_YTable + "-" + PRODTRF.YValue
                      NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ZCODES THEN
          DELETE PRODTRF.
       ELSE DO:
          IF LI_NCols < 20 THEN DO:
             DO i = (LI_NCols + 1) TO 20:
                ASSIGN PRODTRF.XValue[i] = 0.
             END.
          END.
       END.
    END.
END.

RUN insur\tech\ProdTrf.w (cProdKey, LI_StrNo, PC_TarifType,
                          LC_ZCodes,  LC_ZList,
                          LC_YCodes,  LC_YList,
                          LC_XCodes,  LC_XList,
                          LL_Used).

RETURN "".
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
  DISPLAY LC_Type LL_Advance LL_Used CB_Cover LC_Condition LL_CanEdit LC_Product 
          LC_ProductDesc LI_StrNo 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Edit B_Reports B_Help B_Done MAIN-BRW Bn_Copy LL_Advance LL_Used 
         ITEMS-BRW LL_CanEdit 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeFrame MAIN-FRAME 
PROCEDURE InitializeFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Mode AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    RUN CheckIfUsed.
    IF RETURN-VALUE <> "" THEN RETURN "NO-FLEET-STR".
    IF GL_Develop OR NOT LL_Used THEN DO:
       FIND PRODSTR WHERE RECID(PRODSTR) = ENTITY-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE PRODSTR THEN DO:
          IF LOCKED PRODSTR THEN DO:
             MESSAGE "Strategy is Currently Locked by Another User!" SKIP(1)
                     "         Please try sometimes later." SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
          END.
          RETURN "ERROR".
       END.    
    END.
    
    ASSIGN B_REPORTS:SENSITIVE = (SUBSTR(B_Reports:PRIVATE-DATA,1,1) = "1")
           Bn_Copy:SENSITIVE = (ENTRY(1,Bn_Copy:PRIVATE-DATA) = "1") AND LL_CanDelete
           CB_Cover:LIST-ITEMS = LC_CoversList
           FRAME MAIN-FRAME:TITLE = LC_ProductDesc + " Underwriting Strategy"
           LC_Mode = (IF SUBSTR(B_Edit:PRIVATE-DATA,1,1) = "0"
                         THEN "C" ELSE "U").

    /* Check if Product Strategy Record exists in TABLES */
    FIND TABLES WHERE TABLES.Tbl_Name = LC_StrKey NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TABLES THEN DO:
       IF LC_Mode = "C" THEN DO:
          MESSAGE "Strategy Record: [" + LC_StrKey + "] for" SKIP
                  "Product: " + LC_Product + " - " + LC_ProductDesc SKIP
                  "Was Not Found - Call Technical Dept.!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
       IF NOT LL_FleetPolicy THEN DO:
          ASSIGN LL_Work = no.
          MESSAGE "Strategy Record: [" + LC_StrKey + "] for" SKIP
                  "Product: " + LC_Product + " - " + LC_ProductDesc SKIP
                  "Was Not Found - Create it Now?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
           UPDATE LL_WORK.
          IF NOT LL_WORK THEN DO:
             RETURN "ERROR".
          END.
      
          RUN insur\tech\EmptyStr.p (PC_ProdKey, LC_StrKey).
          CREATE TABLES.
          ASSIGN TABLES.Tbl_Name    = LC_StrKey
                 TABLES.Tbl_Desc    = cTarifName + " Strategy#" + STRING(LI_StrNo,"9999")
                 TABLES.Code_Len    = 20
                 TABLES.Full_Len    = 80
                 TABLES.Modifiable  = no
                 TABLES.Picture     = "X(20)"
                 TABLES.Short_Len   = 20        
                 TABLES.Units       = "*"
                 TABLES.Users       = "*"
                 TABLES.User_Level  = 99.
       END.
    END.
    ELSE DO:
       /* Product Strategy was Found - Check its Integrity */
       RUN insur\tech\CheckStr.p (LC_Mode, PC_ProdKey, LC_StrKey).
       IF RETURN-VALUE = "ERROR" THEN DO:
          MESSAGE "Product Strategy is Not in Sync. with Template " SKIP
                  "Strategy - Please Call Technical Dept.!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          RETURN "ERROR".
       END.
    END.

    GET FIRST MAIN-BRW NO-LOCK.
    IF AVAILABLE CODES THEN DO:
       REPOSITION MAIN-BRW TO RECID RECID(CODES).
       APPLY "VALUE-CHANGED" TO MAIN-BRW.
       APPLY "ENTRY" TO MAIN-BRW.
    END.
 END.
 RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PutItem MAIN-FRAME 
PROCEDURE PutItem :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND B-MVISTR WHERE RECID(B-MVISTR) = B-MVISTR-REC EXCLUSIVE NO-WAIT NO-ERROR.
   IF AVAILABLE B-MVISTR THEN DO:
      ASSIGN B-MVISTR.Eng_Full = LC_List.
      FIND B-MVISTR WHERE RECID(B-MVISTR) = B-MVISTR-REC NO-LOCK NO-ERROR.
   END.  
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
DO WITH FRAME MAIN-FRAME:
   FIND PRODSTR WHERE RECID(PRODSTR) = ENTITY-RECID NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODSTR THEN DO:
        MESSAGE "Strategy Not Found!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
     END.

   ASSIGN cProdStr = PRODSTR.Product
          iPolSerNo = 0
          LL_FleetPolicy = no.
   IF NUM-ENTRIES(PRODSTR.Product, "-") > 1 THEN DO:
      ASSIGN cProdStr = ENTRY(1,PRODSTR.Product, "-")
             iPolSerNo = INTEGER(ENTRY(2,PRODSTR.Product, "-")).
      FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = iPolSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-POLCOM THEN RETURN "NO-FLEET-POL".
      ASSIGN LL_FleetPolicy = yes
             cPolicyName = TRIM(B-POLCOM.Product) + "/" +
                           TRIM(STRING(B-POLCOM.Policy_No)) + " - " +
                           B-POLCOM.PolicyName.
   END. 
   FIND PRODUCT WHERE PRODUCT.Product = cProdStr NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
   ASSIGN LC_Product     = cProdStr
          LI_StrNo       = PRODSTR.Str_No
          LC_StrKey      = "_(" + PC_ProdKey + ")" + LC_Product + 
                           (IF LL_FleetPolicy
                               THEN ("-" + TRIM(STRING(iPolSerNo))) 
                               ELSE "") +
                           "-" + STRING(LI_StrNo,"9999")
          LC_ProductDesc = PRODUCT.Prod_Desc
          LC_CoversList  = "Not Applicable"
          LC_CoversCodes = ""
          LL_Logged      = no
          LC_MsgLog      = "*** STRATEGY PARAMETERS - Product: " + PRODUCT.Product +
                           "-" + STRING(PRODSTR.Str_No,"999") + " MODIFIED ***".
    
   FOR EACH PRODTMPL WHERE PRODTMPL.Product = cProdStr 
                       AND PRODTMPL.Str_No  = PRODSTR.Str_No NO-LOCK,
       EACH COVERAGE OF PRODTMPL NO-LOCK:
       ASSIGN LC_CoversCodes = LC_CoversCodes + "," + PRODTMPL.Cover
              LC_CoversList  = LC_CoversList  + "," + COVERAGE.Eng_Desc.
   END.
    
   FIND TABLES WHERE TABLES.Tbl_Name = PC_ProdKey NO-LOCK NO-ERROR.
   IF NOT AVAILABLE TABLES THEN DO:
      FIND PRODSTR WHERE RECID(PRODSTR) = ENTITY-RECID NO-LOCK NO-ERROR.
      MESSAGE "Strategy Structure: [" + PC_ProdKey + "] for" SKIP
              "Product: " + LC_Product + " - " + LC_ProductDesc SKIP
              "Was Not Found - Check with System Admin." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

