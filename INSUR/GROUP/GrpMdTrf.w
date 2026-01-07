&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\tech\ProdTrf.w
  Description: Product Tarif
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER PC_Product   AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_GrpSerial AS INT   NO-UNDO.
DEF INPUT PARAMETER PC_Tarif     AS CHAR  NO-UNDO.
&ELSE
DEF VAR PC_Product   AS CHAR  INIT "GRH" NO-UNDO.
DEF VAR PI_GrpSerial AS INT   INIT 1     NO-UNDO.
DEF VAR PC_Tarif     AS CHAR  INIT "O"   NO-UNDO.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_ZValue                AS CHAR  NO-UNDO.
DEF VAR LC_Work                  AS CHAR  NO-UNDO.
DEF VAR i                        AS INT   NO-UNDO.
DEF VAR LI_NbrCol                AS INT   NO-UNDO.
DEF VAR LI_Work                  AS INT   NO-UNDO.
DEF VAR LC_LogMsg                AS CHAR  NO-UNDO.
DEF VAR LL_Logged                AS LOG   NO-UNDO.
DEF VAR LC_ZYXValues          AS CHAR   NO-UNDO.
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

DEF VAR PC_ZCodes    AS CHAR  NO-UNDO.
DEF VAR PC_ZList     AS CHAR  NO-UNDO.
DEF VAR PC_YCodes    AS CHAR  NO-UNDO.
DEF VAR PC_YList     AS CHAR  NO-UNDO.
DEF VAR PC_XCodes    AS CHAR  NO-UNDO.
DEF VAR PC_XList     AS CHAR  NO-UNDO.
DEF VAR PC_ZTable       AS CHAR NO-UNDO.
DEF VAR PC_YTable       AS CHAR NO-UNDO.
DEF VAR PC_XTable       AS CHAR NO-UNDO.
DEF VAR PC_TarifType    AS CHAR NO-UNDO.
DEF VAR PC_ProdKey      AS CHAR NO-UNDO.

DEF BUFFER ZCODES FOR CODES.
DEF BUFFER YCODES FOR CODES.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODTRF GRPPOL GROUPS

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
ENTRY (LOOKUP(PRODTRF.YValue,PC_YCodes,"|"),  PC_YList, "|") ~
PRODTRF.XValue[1] PRODTRF.XValue[2] PRODTRF.XValue[3] PRODTRF.XValue[4] ~
PRODTRF.XValue[5] PRODTRF.XValue[6] PRODTRF.XValue[7] PRODTRF.XValue[8] ~
PRODTRF.XValue[9] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW PRODTRF.XValue[1] ~
PRODTRF.XValue[2] PRODTRF.XValue[3] PRODTRF.XValue[4] PRODTRF.XValue[5] ~
PRODTRF.XValue[6] PRODTRF.XValue[7] PRODTRF.XValue[8] PRODTRF.XValue[9] 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}XValue[1] ~{&FP2}XValue[1] ~{&FP3}~
 ~{&FP1}XValue[2] ~{&FP2}XValue[2] ~{&FP3}~
 ~{&FP1}XValue[3] ~{&FP2}XValue[3] ~{&FP3}~
 ~{&FP1}XValue[4] ~{&FP2}XValue[4] ~{&FP3}~
 ~{&FP1}XValue[5] ~{&FP2}XValue[5] ~{&FP3}~
 ~{&FP1}XValue[6] ~{&FP2}XValue[6] ~{&FP3}~
 ~{&FP1}XValue[7] ~{&FP2}XValue[7] ~{&FP3}~
 ~{&FP1}XValue[8] ~{&FP2}XValue[8] ~{&FP3}~
 ~{&FP1}XValue[9] ~{&FP2}XValue[9] ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW PRODTRF
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW PRODTRF
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODTRF ~
      WHERE PRODTRF.Product = PC_Product ~
 AND PRODTRF.Str_No = PI_GrpSerial ~
 AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODTRF
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODTRF


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME GRPPOL.Grp_Serial GROUPS.Group_ID ~
GROUPS.PIN GROUPS.Grp_SerNo GRPPOL.Inception GROUPS.Bord_Frq 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME GROUPS.Bord_Frq 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME GROUPS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME GROUPS
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH GRPPOL SHARE-LOCK, ~
      EACH GROUPS OF GRPPOL SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME GRPPOL GROUPS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME GRPPOL


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GROUPS.Bord_Frq 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES GROUPS
&Scoped-define FIRST-ENABLED-TABLE GROUPS
&Scoped-Define ENABLED-OBJECTS B_Edit B_Print B_Done CB_ZList MAIN-BRW 
&Scoped-Define DISPLAYED-FIELDS PRODUCT.Product PRODUCT.Prod_Desc ~
GRPPOL.Grp_Serial GROUPS.Group_ID GROUPS.PIN GROUPS.Grp_SerNo ~
GRPPOL.Inception GROUPS.Bord_Frq 
&Scoped-Define DISPLAYED-OBJECTS LC_GrpName LI_NbrTrf LC_Cur CB_ZList 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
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

DEFINE VARIABLE CB_ZList AS CHARACTER FORMAT "X(256)":U 
     LABEL "Table" 
     VIEW-AS COMBO-BOX INNER-LINES 10
     LIST-ITEMS "Item 1" 
     SIZE 71.6 BY 1 TOOLTIP "Select Tarif Table"
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "X(256)":U 
     LABEL "Tarif Currency" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 44.6 BY 1.05 TOOLTIP "Tarif Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_GrpName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Name" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 71.6 BY 1.1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_NbrTrf AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "#Tarifs" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.4 BY 1.05 TOOLTIP "Nbr of Tarifs"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-68
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.4 BY 1.57.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      PRODTRF SCROLLING.

DEFINE QUERY MAIN-FRAME FOR 
      GRPPOL, 
      GROUPS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      ENTRY (LOOKUP(PRODTRF.YValue,PC_YCodes,"|"),  PC_YList, "|") COLUMN-LABEL " Age Bracket" FORMAT "X(40)"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4
      PRODTRF.XValue[1] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
      PRODTRF.XValue[2] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
      PRODTRF.XValue[3] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
      PRODTRF.XValue[4] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
      PRODTRF.XValue[5] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
      PRODTRF.XValue[6] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
      PRODTRF.XValue[7] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
      PRODTRF.XValue[8] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
      PRODTRF.XValue[9] COLUMN-LABEL "U n u s e d" FORMAT ">>>,>>>,>>>"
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
    WITH NO-ROW-MARKERS SEPARATORS SIZE 131 BY 13.05
         BGCOLOR 8 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     PRODUCT.Product AT ROW 1.14 COL 10.4 COLON-ALIGNED
          LABEL "Product"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9.4 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     PRODUCT.Prod_Desc AT ROW 1.14 COL 20.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN NATIVE 
          SIZE 61.4 BY 1.05 TOOLTIP "Insurance Product"
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GRPPOL.Grp_Serial AT ROW 1.14 COL 93.2 COLON-ALIGNED
          LABEL "s/n"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.8 BY 1.05 TOOLTIP "Group Policy s/n"
          BGCOLOR 7 FGCOLOR 14 
     B_Edit AT ROW 1.29 COL 110.8
     B_Print AT ROW 1.29 COL 120.2
     B_Done AT ROW 1.29 COL 126
     GROUPS.Group_ID AT ROW 2.29 COL 10.6 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 15 BY 1.05
          BGCOLOR 7 FGCOLOR 14 FONT 4
     GROUPS.PIN AT ROW 2.29 COL 40.2 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     GROUPS.Grp_SerNo AT ROW 2.29 COL 68.2 COLON-ALIGNED
          LABEL "Group s/n"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13.8 BY 1.05
          BGCOLOR 7 FGCOLOR 11 
     GRPPOL.Inception AT ROW 2.29 COL 93.2 COLON-ALIGNED
          LABEL "Effective"
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     GROUPS.Bord_Frq AT ROW 3.38 COL 95.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Monthly", "12":U,
"Quarterly", "04":U,
"Half-Yearly", "02":U,
"Yearly", "01":U
          SIZE 19.6 BY 3.43 TOOLTIP "Premium Mode"
          FGCOLOR 4 FONT 23
     LC_GrpName AT ROW 3.48 COL 10.6 COLON-ALIGNED
     LI_NbrTrf AT ROW 4.76 COL 10.6 COLON-ALIGNED
     LC_Cur AT ROW 4.76 COL 37.6 COLON-ALIGNED
     CB_ZList AT ROW 5.91 COL 5.4
     MAIN-BRW AT ROW 7.1 COL 1.2
     RECT-68 AT ROW 1.14 COL 110
     SPACE(0.39) SKIP(17.52)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Product Tarif Table".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW CB_ZList MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR COMBO-BOX CB_ZList IN FRAME MAIN-FRAME
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN GROUPS.Group_ID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GRPPOL.Grp_Serial IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN GROUPS.Grp_SerNo IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN GRPPOL.Inception IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_GrpName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_NbrTrf IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 1.

/* SETTINGS FOR FILL-IN GROUPS.PIN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PRODUCT.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN PRODUCT.Prod_Desc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-68 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODTRF"
     _Where[1]         = "PRODTRF.Product = PC_Product
 AND PRODTRF.Str_No = PI_GrpSerial
 AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue)"
     _FldNameList[1]   > "_<CALC>"
"ENTRY (LOOKUP(PRODTRF.YValue,PC_YCodes,""|""),  PC_YList, ""|"")" " Age Bracket" "X(40)" ? 15 4 4 ? ? ? no ?
     _FldNameList[2]   > ims.PRODTRF.XValue[1]
"PRODTRF.XValue[1]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[3]   > ims.PRODTRF.XValue[2]
"PRODTRF.XValue[2]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[4]   > ims.PRODTRF.XValue[3]
"PRODTRF.XValue[3]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[5]   > ims.PRODTRF.XValue[4]
"PRODTRF.XValue[4]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[6]   > ims.PRODTRF.XValue[5]
"PRODTRF.XValue[5]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[7]   > ims.PRODTRF.XValue[6]
"PRODTRF.XValue[6]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[8]   > ims.PRODTRF.XValue[7]
"PRODTRF.XValue[7]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[9]   > ims.PRODTRF.XValue[8]
"PRODTRF.XValue[8]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[10]   > ims.PRODTRF.XValue[9]
"PRODTRF.XValue[9]" "U n u s e d" ">>>,>>>,>>>" "decimal" ? ? ? ? ? ? yes ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _TblList          = "ims.GRPPOL,ims.GROUPS OF ims.GRPPOL"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Product Tarif Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Product Tarif Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GROUPS.Bord_Frq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GROUPS.Bord_Frq MAIN-FRAME
ON VALUE-CHANGED OF GROUPS.Bord_Frq IN FRAME MAIN-FRAME /* Bord.Frq */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Edit MAIN-FRAME
ON CHOOSE OF B_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
   ASSIGN PRODTRF.XValue[1]:READ-ONLY IN BROWSE MAIN-BRW = no.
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
   RUN DisableBrowse.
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
          FOR EACH PRODTRF WHERE PRODTRF.Product = PC_Product
                             AND PRODTRF.Str_No = PI_GrpSerial
                             AND PRODTRF.ZValue = (PC_TarifType + LC_ZValue) NO-LOCK.
   ASSIGN MAIN-BRW:TOOLTIP = CB_ZList:SCREEN-VALUE + " Tarif".
   RUN DisableBrowse.
   APPLY "ENTRY" TO MAIN-BRW.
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
   APPLY "CHOOSE" TO B_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
FIND PRODUCT WHERE PRODUCT.Product = PC_Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Cur).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
FIND GRPPOL WHERE GRPPOL.Grp_Serial = PI_GrpSerial NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPPOL THEN RETURN "ERROR".
FIND GROUPS WHERE GROUPS.Grp_SerNo = GRPPOL.Grp_SerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GROUPS THEN RETURN "ERROR".
RUN lib\GetPName.p (GROUPS.PIN, no, OUTPUT LC_GrpName).
  IF RETURN-VALUE <> "" THEN RETURN "ERROR".
RUN lib\GetCYDes.p (GROUPS.Cur_Code, no, OUTPUT LC_Cur).
ASSIGN LC_Cur = ENTRY(1, LC_Cur).

FIND FIRST PRODSTR WHERE PRODSTR.Product = PC_Product 
                    AND PRODSTR.Str_Date <= GRPPOL.Inception  NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".

RUN LoadTarif.
ASSIGN PC_ZCodes = LC_ZCodes
       PC_ZList  = LC_ZList
       PC_YCodes = LC_YCodes
       PC_YList  = LC_YList
       PC_XCodes = LC_XCodes
       PC_XList  = LC_XList
       CB_ZList:DELIMITER  = "|"
       CB_ZList:LIST-ITEMS = PC_ZList
       CB_ZList  = ENTRY(1,PC_ZList, "|")
       LC_ZValue = ENTRY(1,PC_ZCodes,"|")
       LI_NbrTrf = NUM-ENTRIES(PC_ZList, "|")
       LI_NbrCol = NUM-ENTRIES(PC_XList, "|")
       LL_Logged = no
       LC_LogMsg = "*** Group Tarif: " + PRODUCT.Product + "-" + TRIM(STRING(PI_GrpSerial,">>>>>>>>9")) + " MODIFIED ***".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   RUN SetFrame.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY LC_GrpName LI_NbrTrf LC_Cur CB_ZList 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE GROUPS THEN 
    DISPLAY GROUPS.Group_ID GROUPS.PIN GROUPS.Grp_SerNo GROUPS.Bord_Frq 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE GRPPOL THEN 
    DISPLAY GRPPOL.Grp_Serial GRPPOL.Inception 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE PRODUCT THEN 
    DISPLAY PRODUCT.Product PRODUCT.Prod_Desc 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Edit B_Print B_Done GROUPS.Bord_Frq CB_ZList MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadTarif MAIN-FRAME 
PROCEDURE LoadTarif :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LC_Work = "_(_$" + PRODUCT.TemplateCode + ")" + PRODUCT.Product +
                                  "-" + STRING(PRODSTR.Str_No,"9999")
       PC_ProdKey = "_$" + PRODUCT.TemplateCode.

FIND CODES WHERE CODES.Tbl_Name = LC_Work
             AND CODES.Code = "A01" NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CODES THEN RETURN "ERROR".
ASSIGN LI_Work  = LOOKUP("\A" + PC_Tarif + "PT", CODES.Eng_Full)
       LC_ZYXValues = SUBSTR(ENTRY(LI_Work + 1, CODES.Eng_Full),5)
       PC_ZTable    = ENTRY(1, LC_ZYXValues, "-")
       PC_YTable    = ENTRY(2, LC_ZYXValues, "-")
       PC_XTable    = ENTRY(3, LC_ZYXValues, "-")
       PC_TarifType = "".

IF NUM-ENTRIES(LC_ZYXValues,"-") = 4 THEN 
   ASSIGN PC_TarifType = ENTRY(4, LC_ZYXValues, "-").

ASSIGN LC_ZList  = ""
       LC_YList  = ""
       LC_XList  = ""
       LC_ZCodes = ""
       LC_YCodes = ""
       LC_XCodes = "".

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

        FIND PRODTRF WHERE PRODTRF.Product = PC_Product
                       AND PRODTRF.Str_No  = PI_GrpSerial
                       AND PRODTRF.ZValue  = (PC_TarifType + LC_ZValue)
                       AND PRODTRF.YValue  = LC_YValue NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODTRF THEN DO:
           CREATE PRODTRF.
           ASSIGN PRODTRF.Product = PC_Product
                  PRODTRF.Str_No  = PI_GrpSerial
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
FOR EACH PRODTRF WHERE PRODTRF.Product = PC_Product
                   AND PRODTRF.Str_No  = PI_GrpSerial:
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
   ASSIGN i = NUM-ENTRIES(PC_XCodes,"|")
          PRODTRF.XValue[1]:LABEL IN BROWSE MAIN-BRW = ENTRY(1, PC_XList, "|")
          PRODTRF.XValue[1]:COLUMN-BGCOLOR IN BROWSE MAIN-BRW = 15
          PRODTRF.XValue[1]:LABEL-FGCOLOR IN BROWSE MAIN-BRW = 4
          PRODTRF.XValue[1]:LABEL-BGCOLOR IN BROWSE MAIN-BRW = 15
          CB_ZList:INNER-LINES = MIN(Max(4,LI_NbrTrf), 15)
          CB_ZList:SENSITIVE   = (LI_NbrTrf > 1)
          MAIN-BRW:TOOLTIP = ENTRY(1, PC_ZList, "|") + " Tarif".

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
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


