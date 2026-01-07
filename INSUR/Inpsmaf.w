&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: Insur\InpSMAF.w
Description: Input Subject Matter Assured Field
 Parameters: Input PC_Label
             Input PC_Help
             Input PC_Format
             I/O   PC_Value
     Author: Nabil J. Salloum
    Created: 01/03/98 -  1:22 pm
*/
/****************************  Definitions  ************************** */

&SCOPED-DEFINE TO-LIMITS-RATE   (XLD_PolCurRate / XLD_LimCurRate)
&SCOPED-DEFINE TO-POLICY-RATE   (XLD_LimCurRate / XLD_PolCurRate)

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER    BUFFER SMAFIELD FOR SMAFIELD.
DEF PARAMETER    BUFFER POLCOM   FOR POLCOM.
DEF INPUT        PARAMETER PC_CurCode AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Lang    AS CHAR NO-UNDO.
DEF OUTPUT       PARAMETER PL_Cancel  AS LOG  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_Value   AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_SumIns  AS DEC  NO-UNDO.
&ELSE
FIND SMAFIELD WHERE SMAFIELD.FieldID = "FIR001A" NO-LOCK NO-ERROR.
DEF VAR PC_CurCode  AS CHAR NO-UNDO.
DEF VAR PL_Cancel AS LOG  NO-UNDO.
DEF VAR PC_Value  AS CHAR NO-UNDO.
DEF VAR PD_SumIns AS DEC  NO-UNDO.
DEF VAR PC_Lang   AS CHAR NO-UNDO.
ASSIGN PC_Lang   = "0"
       PL_Cancel = no
       PL_Edit   = yes
       PC_Value  = ""
       PD_SumIns = 150000.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work  AS CHAR NO-UNDO.
DEF VAR LI_Work  AS INT  NO-UNDO.
DEF VAR LL_Work  AS LOG  NO-UNDO.
DEF VAR LC_List  AS CHAR NO-UNDO.
DEF VAR LC_Codes AS CHAR NO-UNDO.
DEF VAR LC_OldValue AS CHAR NO-UNDO.
DEF VAR LD_OldSI    AS DEC  NO-UNDO.
DEF VAR LL_Combo    AS LOG  NO-UNDO.
DEF VAR LC_Program  AS CHAR NO-UNDO.
DEF VAR LD_Premium  AS DEC  NO-UNDO.
DEF VAR SMARATES-REC AS RECID NO-UNDO.
DEF VAR LL_AllowEdit AS LOG   NO-UNDO.
DEF VAR LL_EditCover AS LOG   NO-UNDO.
DEF VAR LC_HelpDesc  AS CHAR  NO-UNDO.
DEF VAR LI_CurDec    AS INT   NO-UNDO.

DEF SHARED VAR GC_Language          AS CHAR  NO-UNDO.

DEF SHARED VAR LL_CanEdit           AS LOG   NO-UNDO.
DEF SHARED VAR LL_1UWMember         AS LOG   NO-UNDO.
DEF SHARED VAR LL_2UWMember         AS LOG   NO-UNDO.
DEF SHARED VAR LL_3UWMember         AS LOG   NO-UNDO.
DEF SHARED VAR LI_UWLevel           AS INT   NO-UNDO.
DEF SHARED VAR XLD_PolCurRate       AS DEC   NO-UNDO.
DEF SHARED VAR XLD_LimCurRate       AS DEC   NO-UNDO.
DEF SHARED VAR XLC_LimCurDesc       AS CHAR  NO-UNDO.

DEF SHARED VAR LL_EditSubject       AS LOG   NO-UNDO.

DEF SHARED TEMP-TABLE SMATMP   LIKE SMATMP.
DEF SHARED TEMP-TABLE SMARATES LIKE SMARATES.
DEF SHARED TEMP-TABLE CVRRATES LIKE SMARATES.

DEF TEMP-TABLE ORGRATES LIKE SMARATES.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME RATES-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SMARATES PRODTMPL

/* Definitions for BROWSE RATES-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-RATES-BRW SMARATES.CvrName SMARATES.SumIns ~
(IF (SMARATES.SumIns > 0) THEN ("x") ELSE ("")) SMARATES.Rate ~
(IF (SMARATES.Premium = 0) THEN "" ELSE Trim(String(SMARATES.Premium, ">>>,>>>,>>9.99<"))) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RATES-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-RATES-BRW
&Scoped-define OPEN-QUERY-RATES-BRW OPEN QUERY RATES-BRW FOR EACH SMARATES ~
      WHERE SMARATES.FieldID = SMAFIELD.FieldID NO-LOCK, ~
      EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product ~
  AND PRODTMPL.Str_No = POLCOM.Str_No ~
  AND PRODTMPL.Cover = SMARATES.Cover NO-LOCK ~
    BY PRODTMPL.Order.
&Scoped-define TABLES-IN-QUERY-RATES-BRW SMARATES PRODTMPL
&Scoped-define FIRST-TABLE-IN-QUERY-RATES-BRW SMARATES


/* Definitions for DIALOG-BOX Main-Dlg                                  */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LI_UwLvl LC_Assist 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_SumIns 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_SpellCheck 
     IMAGE-UP FILE "icons\spellcku":U
     IMAGE-INSENSITIVE FILE "icons\spellcki":U
     LABEL "Spell Check" 
     SIZE 5.6 BY 1.24 TOOLTIP "Spell Check"
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK DEFAULT 
     LABEL "Done":L 
     SIZE 14 BY 1.14 TOOLTIP "Save Changes and Exit"
     BGCOLOR 8 .

DEFINE VARIABLE LC_COMBO AS CHARACTER FORMAT "X(256)":U 
     LABEL "Combo 1" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     SIZE 49.2 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_Assist AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 65 BY 2.81 TOOLTIP "Field assitance"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CoverNotes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 65 BY 2.81 TOOLTIP "Coverage Notes"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Editor AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 78 BY 6.43
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_HelpBrowse AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 94.6 BY 2.48 TOOLTIP "Help on Coverage data entry"
     BGCOLOR 15 FGCOLOR 7 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.4 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_CurCode1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 11.4 BY 1.05 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Text AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 94.4 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "Fill 3" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Numeric AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Fill 4" 
     VIEW-AS FILL-IN 
     SIZE 23.4 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Prem AS DECIMAL FORMAT ">>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Premium" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_Rate AS DECIMAL FORMAT ">>9.999":U INITIAL 0 
     LABEL "Rate/mil" 
     VIEW-AS FILL-IN 
     SIZE 11.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_SumIns AS DECIMAL FORMAT ">>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Sum Insured" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_DedPct AS INTEGER FORMAT ">9 %":U INITIAL 0 
     LABEL "%Sum Insurd" 
     VIEW-AS FILL-IN 
     SIZE 9.2 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_MinDed AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Min./Claim" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_UwLvl AS INTEGER FORMAT "9":U INITIAL 0 
     LABEL "u/w" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6.2 BY 1.05 TOOLTIP "u/writer Level"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_DedType AS CHARACTER INITIAL "0" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&No Deductible", "0",
"%Claim", "1",
"%Sum Insured", "2"
     SIZE 17.8 BY 2.81 TOOLTIP "Select type of Deductible"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Value AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Yes", "yes",
"No", "no",
"Unknown", ""
     SIZE 16.4 BY 2.29
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE SI-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 36.4 BY 9.71.

DEFINE VARIABLE LL_UnknownDate AS LOGICAL INITIAL no 
     LABEL "Unkown":L 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY 1
     FGCOLOR 1 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY RATES-BRW FOR 
      SMARATES, 
      PRODTMPL
    FIELDS() SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RATES-BRW Main-Dlg _STRUCTURED
  QUERY RATES-BRW NO-LOCK DISPLAY
      SMARATES.CvrName COLUMN-LABEL "Cover Name" FORMAT "X(47)"
            COLUMN-FGCOLOR 4 COLUMN-BGCOLOR 15 COLUMN-FONT 4 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      SMARATES.SumIns FORMAT ">>>,>>>,>>>,>>>"
      (IF (SMARATES.SumIns > 0) THEN ("x") ELSE ("")) COLUMN-LABEL "x" FORMAT "X(1)"
      SMARATES.Rate COLUMN-LABEL "Rate/mil"
      (IF (SMARATES.Premium = 0) THEN "" ELSE Trim(String(SMARATES.Premium, ">>>,>>>,>>9.99<"))) COLUMN-LABEL "Premium" FORMAT "X(14)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 94.6 BY 6.14
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Bn_SpellCheck AT ROW 4.1 COL 80.4
     LC_CurCode1 AT ROW 6.62 COL 111.4 COLON-ALIGNED NO-LABEL
     LC_Text AT ROW 8.33 COL 1.6 NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Editor AT ROW 4.1 COL 1.6 NO-LABEL
     LL_Value AT ROW 4.57 COL 96.8 NO-LABEL
     LL_UnknownDate AT ROW 4.1 COL 113.4 HELP
          "Select if Date is Unkown"
     LC_COMBO AT ROW 8.33 COL 45 COLON-ALIGNED
     LD_Numeric AT ROW 5.33 COL 94.8 COLON-ALIGNED AUTO-RETURN 
     LD_Date AT ROW 5.33 COL 111.4 COLON-ALIGNED AUTO-RETURN 
     LC_CurCode AT ROW 9.48 COL 83 COLON-ALIGNED
     LI_UwLvl AT ROW 18.38 COL 100.2 COLON-ALIGNED
     LD_SumIns AT ROW 7.76 COL 111.4 COLON-ALIGNED AUTO-RETURN 
     RATES-BRW AT ROW 10.67 COL 1.8 HELP
          "Selected Coverages"
     LD_Rate AT ROW 8.95 COL 111.4 COLON-ALIGNED HELP
          "Enter Rate/mil"
     LD_Prem AT ROW 10.14 COL 111.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_DedType AT ROW 11.43 COL 113.4 NO-LABEL
     LI_DedPct AT ROW 14.38 COL 111.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_MinDed AT ROW 15.57 COL 111.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_OK AT ROW 17 COL 119.2
     Btn_Cancel AT ROW 18.24 COL 119.2
     LC_Assist AT ROW 1.14 COL 1.6 NO-LABEL
     LC_CoverNotes AT ROW 1.14 COL 68 NO-LABEL
     LC_HelpBrowse AT ROW 16.95 COL 1.8 NO-LABEL
     SI-RECT AT ROW 7.1 COL 96.8
     "Alt+Enter = Done" VIEW-AS TEXT
          SIZE 17.4 BY .81 AT ROW 16.95 COL 96.8
          FGCOLOR 3 FONT 4
     SPACE(19.79) SKIP(1.85)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Dialog Box 1":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
   Custom                                                               */
/* BROWSE-TAB RATES-BRW LD_SumIns Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_SpellCheck IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       Bn_SpellCheck:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR EDITOR LC_Assist IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       LC_Assist:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Assist:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR COMBO-BOX LC_COMBO IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_COMBO:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR EDITOR LC_CoverNotes IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CoverNotes:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_CoverNotes:HIDDEN IN FRAME Main-Dlg           = TRUE
       LC_CoverNotes:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CurCode:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LC_CurCode1 IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_CurCode1:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RADIO-SET LC_DedType IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_DedType:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR EDITOR LC_Editor IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Editor:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Editor:HIDDEN IN FRAME Main-Dlg           = TRUE
       LC_Editor:RETURN-INSERTED IN FRAME Main-Dlg  = TRUE.

/* SETTINGS FOR EDITOR LC_HelpBrowse IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_HelpBrowse:HIDDEN IN FRAME Main-Dlg           = TRUE
       LC_HelpBrowse:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LC_Text IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LC_Text:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Date IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Date:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Numeric IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Numeric:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Prem IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Prem:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_Rate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_Rate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LD_SumIns IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       LD_SumIns:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LI_DedPct IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_DedPct:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LI_MinDed IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_MinDed:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN LI_UwLvl IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_UnknownDate IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_UnknownDate:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR RADIO-SET LL_Value IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Value:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR BROWSE RATES-BRW IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       RATES-BRW:HIDDEN  IN FRAME Main-Dlg            = TRUE.

/* SETTINGS FOR RECTANGLE SI-RECT IN FRAME Main-Dlg
   NO-ENABLE                                                            */
ASSIGN 
       SI-RECT:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RATES-BRW
/* Query rebuild information for BROWSE RATES-BRW
     _TblList          = "ims.SMARATES,ims.PRODTMPL WHERE ims.SMARATES ..."
     _Options          = "NO-LOCK"
     _TblOptList       = ", USED"
     _OrdList          = "ims.PRODTMPL.Order|yes"
     _Where[1]         = "SMARATES.FieldID = SMAFIELD.FieldID"
     _JoinCode[2]      = "PRODTMPL.Product = POLCOM.Product
  AND PRODTMPL.Str_No = POLCOM.Str_No
  AND PRODTMPL.Cover = SMARATES.Cover"
     _FldNameList[1]   > ims.SMARATES.CvrName
"SMARATES.CvrName" "Cover Name" "X(47)" "character" 15 4 4 15 1 ? no ?
     _FldNameList[2]   > ims.SMARATES.SumIns
"SMARATES.SumIns" ? ">>>,>>>,>>>,>>>" "decimal" ? ? ? ? ? ? no ?
     _FldNameList[3]   > "_<CALC>"
"(IF (SMARATES.SumIns > 0) THEN (""x"") ELSE (""""))" "x" "X(1)" ? ? ? ? ? ? ? no ?
     _FldNameList[4]   > ims.SMARATES.Rate
"SMARATES.Rate" "Rate/mil" ? "decimal" ? ? ? ? ? ? no ?
     _FldNameList[5]   > "_<CALC>"
"(IF (SMARATES.Premium = 0) THEN """" ELSE Trim(String(SMARATES.Premium, "">>>,>>>,>>9.99<"")))" "Premium" "X(14)" ? ? ? ? ? ? ? no ?
     _Query            is NOT OPENED
*/  /* BROWSE RATES-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   LL_Work = no.
   MESSAGE "Sure you want to Cancel All Changes and Exit?"
      VIEW-AS ALERT-BOX QUESTION BUTTON YES-NO
     TITLE "You've Press [ Esc ], Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   IF LL_EditCover THEN DO:
      RUN EnableBrowse.
      RETURN NO-APPLY.
   END.
  
   ASSIGN PL_Cancel = yes.
   APPLY "U1" TO FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Dialog Box 1 */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SpellCheck
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SpellCheck Main-Dlg
ON CHOOSE OF Bn_SpellCheck IN FRAME Main-Dlg /* Spell Check */
DO:
   IF LC_Editor = "" THEN DO:
      MESSAGE "No Error is Found since there's Nothing to Check!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
   END.
   RUN lib\SpellChk.p (LC_Editor:Handle).
   ASSIGN LC_Editor.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
   IF LL_EditCover THEN DO:
      RUN EnableBrowse.
      RETURN NO-APPLY.
   END.
  
   ASSIGN PL_Cancel = yes.
   APPLY "U1" TO FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Main-Dlg
ON CHOOSE OF Btn_OK IN FRAME Main-Dlg /* Done */
DO:
   IF LL_EditCover THEN DO:
      RUN ValidateCover.
      IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      RUN EnableBrowse.
      RETURN NO-APPLY.
   END.
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN PL_Cancel = no
          PD_SumIns = LD_SumIns.
   APPLY "U1" TO FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_COMBO
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_COMBO Main-Dlg
ON ENTRY OF LC_COMBO IN FRAME Main-Dlg /* Combo 1 */
DO:
   ASSIGN LC_HelpBrowse:VISIBLE = no
          LC_CoverNotes:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_COMBO Main-Dlg
ON RETURN OF LC_COMBO IN FRAME Main-Dlg /* Combo 1 */
DO:
   ASSIGN {&SELF-NAME}
          LI_Work = LOOKUP({&SELF-NAME},LC_List)
          PC_Value = ENTRY(LI_Work, LC_Codes) + " - " + {&SELF-NAME}.
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_COMBO Main-Dlg
ON VALUE-CHANGED OF LC_COMBO IN FRAME Main-Dlg /* Combo 1 */
DO:
   ASSIGN {&SELF-NAME}
          LI_Work = LOOKUP({&SELF-NAME},LC_List)
          PC_Value = ENTRY(LI_Work, LC_Codes) + " - " + {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DedType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType Main-Dlg
ON END-ERROR OF LC_DedType IN FRAME Main-Dlg
DO:
   RUN EnableBrowse.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType Main-Dlg
ON ENTRY OF LC_DedType IN FRAME Main-Dlg
DO:
   ASSIGN LC_HelpBrowse = "Select Deductible mode".
   DISPLAY LC_HelpBrowse
      WITH FRAME Main-Dlg.
   APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType Main-Dlg
ON RETURN OF LC_DedType IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DedType Main-Dlg
ON VALUE-CHANGED OF LC_DedType IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
   CASE {&SELF-NAME}:
      WHEN "0" THEN DO:
         ASSIGN LI_DedPct = 0
                LI_MinDed = 0
                LI_DedPct:SENSITIVE = no
                LI_MinDed:SENSITIVE = no
                LI_DedPct:LABEL = "%Claim".
       END.
      OTHERWISE DO:
         ASSIGN LI_DedPct:SENSITIVE = yes
                LI_MinDed:SENSITIVE = yes
                LI_DedPct:LABEL = (IF {&SELF-NAME} = "1" 
                                      THEN "%Claim" ELSE "%Sum Insurd").
       END.
   END CASE.
   DISPLAY LI_DedPct
           LI_MinDed
      WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Editor
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Editor Main-Dlg
ON ENTRY OF LC_Editor IN FRAME Main-Dlg
DO:
   ASSIGN LC_HelpBrowse:VISIBLE = no
          LC_CoverNotes:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Editor Main-Dlg
ON LEAVE OF LC_Editor IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
   IF SMAFIELD.FieldLength > 0 AND 
      LENGTH({&SELF-NAME}) > SMAFIELD.FieldLength THEN DO:
      MESSAGE "You've exceeded the max. length of " + 
              STRING(SMAFIELD.FieldLength,">>9") + " Chars.".
      RETURN NO-APPLY.
   END.
   PC_Value = LEFT-TRIM(RIGHT-TRIM({&SELF-NAME})).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Text
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Text Main-Dlg
ON ENTRY OF LC_Text IN FRAME Main-Dlg
DO:
   ASSIGN LC_HelpBrowse:VISIBLE = no.
          LC_CoverNotes:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Text Main-Dlg
ON HELP OF LC_Text IN FRAME Main-Dlg
DO:
   IF LL_Combo THEN RETURN NO-APPLY.
   ASSIGN LC_Text.
   RUN FieldHelp(LC_Program, LC_Text, OUTPUT LC_HelpDesc).
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   ASSIGN LC_Text:SCREEN-VALUE = LEFT-TRIM(LC_HelpDesc).
   APPLY "ENTRY" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Text Main-Dlg
ON LEAVE OF LC_Text IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}.
   IF NOT LL_Combo THEN DO:
      LC_Work = LEFT-TRIM(ENTRY(1, LC_Text, " ")).
      IF {&SELF-NAME} <> "" THEN DO:
         RUN ValidateField(LC_Program, LC_Work, OUTPUT LC_HelpDesc).
         IF RETURN-VALUE = "ERROR" THEN DO:
            APPLY "HELP" TO SELF.
            RETURN NO-APPLY.
         END.
         ASSIGN PC_Value = LC_Work + " - " + LC_HelpDesc
                {&SELF-NAME}:SCREEN-VALUE = PC_Value.
      END.
      ELSE
         ASSIGN PC_Value = "".
   END.
   ELSE DO:
      IF SMAFIELD.FieldLength > 0 AND 
         LENGTH({&SELF-NAME}) > SMAFIELD.FieldLength THEN DO:
         MESSAGE "You've exceeded max. length of " + 
                 STRING(SMAFIELD.FieldLength,">>9") + " Chars.".
         RETURN NO-APPLY.
      END.
      PC_Value = {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Text Main-Dlg
ON RETURN OF LC_Text IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date Main-Dlg
ON DELETE-CHARACTER OF LD_Date IN FRAME Main-Dlg /* Fill 3 */
DO:
   ASSIGN LD_Date = ?
          LD_Date:SCREEN-VALUE = ""
          LL_UnknownDate = yes
          LL_UnknownDate:SCREEN-VALUE = "yes".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date Main-Dlg
ON ENTRY OF LD_Date IN FRAME Main-Dlg /* Fill 3 */
DO:
   ASSIGN LC_HelpBrowse:VISIBLE = no
          LC_CoverNotes:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date Main-Dlg
ON LEAVE OF LD_Date IN FRAME Main-Dlg /* Fill 3 */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = ? OR
      {&SELF-NAME}:SCREEN-VALUE = "" OR
      {&SELF-NAME}:SCREEN-VALUE = "  /  /" THEN
      ASSIGN PC_Value = ""
             LL_UnknownDate = yes
             LL_UnknownDate:SCREEN-VALUE = "yes".
   ELSE
      ASSIGN PC_Value = STRING({&SELF-NAME},"99/99/9999")
             LL_UnknownDate = no
             LL_UnknownDate:SCREEN-VALUE = "no".      
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Date Main-Dlg
ON RETURN OF LD_Date IN FRAME Main-Dlg /* Fill 3 */
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Numeric
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Numeric Main-Dlg
ON ENTRY OF LD_Numeric IN FRAME Main-Dlg /* Fill 4 */
DO:
   ASSIGN LC_HelpBrowse:VISIBLE = no
          LC_CoverNotes:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Numeric Main-Dlg
ON LEAVE OF LD_Numeric IN FRAME Main-Dlg /* Fill 4 */
DO:
   ASSIGN {&SELF-NAME}.
   IF SMAFIELD.FieldFormat = "" THEN
      PC_Value = TRIM(RIGHT-TRIM(STRING({&SELF-NAME},"->>>,>>>,>>>,>>9.<<<<"))).
   ELSE
      PC_Value = TRIM(RIGHT-TRIM(STRING({&SELF-NAME},SMAFIELD.FieldFormat))).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Numeric Main-Dlg
ON RETURN OF LD_Numeric IN FRAME Main-Dlg /* Fill 4 */
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Prem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Prem Main-Dlg
ON END-ERROR OF LD_Prem IN FRAME Main-Dlg /* Premium */
DO:
   RUN EnableBrowse.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Prem Main-Dlg
ON ENTRY OF LD_Prem IN FRAME Main-Dlg /* Premium */
DO:
   ASSIGN LC_HelpBrowse = "Enter Flat Premium and press [Enter].".
   DISPLAY LC_HelpBrowse
      WITH FRAME Main-Dlg.
   IF LC_DedType:SENSITIVE THEN
      APPLY "VALUE-CHANGED" TO LC_DedType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Prem Main-Dlg
ON LEAVE OF LD_Prem IN FRAME Main-Dlg /* Premium */
DO:
   ASSIGN {&SELF-NAME}.
          LD_Rate = ROUND(LD_Prem * 1000 / LD_SumIns, 3).
   DISPLAY LD_Rate
      WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Prem Main-Dlg
ON RETURN OF LD_Prem IN FRAME Main-Dlg /* Premium */
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Rate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Rate Main-Dlg
ON END-ERROR OF LD_Rate IN FRAME Main-Dlg /* Rate/mil */
DO:
   RUN EnableBrowse.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Rate Main-Dlg
ON ENTRY OF LD_Rate IN FRAME Main-Dlg /* Rate/mil */
DO:
   ASSIGN LC_HelpBrowse = "Enter Rate /mil and press [Enter]".
   DISPLAY LC_HelpBrowse
      WITH FRAME Main-Dlg.
   IF LC_DedType:SENSITIVE THEN
      APPLY "VALUE-CHANGED" TO LC_DedType.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Rate Main-Dlg
ON LEAVE OF LD_Rate IN FRAME Main-Dlg /* Rate/mil */
DO:
   ASSIGN {&SELF-NAME}
          LD_Prem = ROUND(LD_SumIns * LD_Rate / 1000, LI_CurDec).
   DISPLAY LD_Prem
      WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Rate Main-Dlg
ON RETURN OF LD_Rate IN FRAME Main-Dlg /* Rate/mil */
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_SumIns
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SumIns Main-Dlg
ON ENTRY OF LD_SumIns IN FRAME Main-Dlg /* Sum Insured */
DO:
   ASSIGN LC_HelpBrowse = "Enter Sum Insured related to Subject in Question"
          LC_CoverNotes:VISIBLE = no.
   DISPLAY LC_HelpBrowse
      WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SumIns Main-Dlg
ON LEAVE OF LD_SumIns IN FRAME Main-Dlg /* Sum Insured */
DO:
   ASSIGN {&SELF-NAME}
          LL_Work = no.
   IF {&SELF-NAME} >= 0 THEN DO:
      FOR EACH SMARATES WHERE SMARATES.FieldID = SMAFIELD.FieldID,
          EACH CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                          AND CVRRATES.Cover   = SMARATES.Cover
                          AND CVRRATES.SumIns  = 0 
                          AND CVRRATES.Premium = 0 NO-LOCK:
          IF SMARATES.SumIns > 0 AND
             SMARATES.SumIns <> {&SELF-NAME} THEN DO:
             ASSIGN SMARATES.SumIns = {&SELF-NAME}
                    SMARATES.Premium = ROUND({&SELF-NAME} * SMARATES.Rate / 1000, LI_CurDec)
                    LL_Work = yes.
          END.
      END.
      IF LL_Work THEN DO:
         ASSIGN LL_Work = RATES-BRW:REFRESH().
      END.
      REPOSITION RATES-BRW TO RECID SMARATES-REC NO-ERROR.
      APPLY "ENTRY" TO RATES-BRW.
      APPLY "VALUE-CHANGED" TO RATES-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SumIns Main-Dlg
ON RETURN OF LD_SumIns IN FRAME Main-Dlg /* Sum Insured */
DO:
   APPLY "LEAVE" TO SELF.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_DedPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DedPct Main-Dlg
ON END-ERROR OF LI_DedPct IN FRAME Main-Dlg /* %Sum Insurd */
DO:
   RUN EnableBrowse.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DedPct Main-Dlg
ON ENTRY OF LI_DedPct IN FRAME Main-Dlg /* %Sum Insurd */
DO:
   ASSIGN LC_HelpBrowse = "Enter Deductible as a % of Claim".
   DISPLAY LC_HelpBrowse
      WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_DedPct Main-Dlg
ON LEAVE OF LI_DedPct IN FRAME Main-Dlg /* %Sum Insurd */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_MinDed
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MinDed Main-Dlg
ON END-ERROR OF LI_MinDed IN FRAME Main-Dlg /* Min./Claim */
DO:
   RUN EnableBrowse.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MinDed Main-Dlg
ON ENTRY OF LI_MinDed IN FRAME Main-Dlg /* Min./Claim */
DO:
   ASSIGN LC_HelpBrowse = "Enter Minimum Deductible Amount".
   DISPLAY LC_HelpBrowse
      WITH FRAME Main-Dlg.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MinDed Main-Dlg
ON LEAVE OF LI_MinDed IN FRAME Main-Dlg /* Min./Claim */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MinDed Main-Dlg
ON RETURN OF LI_MinDed IN FRAME Main-Dlg /* Min./Claim */
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UnknownDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UnknownDate Main-Dlg
ON RETURN OF LL_UnknownDate IN FRAME Main-Dlg /* Unkown */
DO:
   APPLY "VALUE-CHANGED" TO SELF.
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UnknownDate Main-Dlg
ON VALUE-CHANGED OF LL_UnknownDate IN FRAME Main-Dlg /* Unkown */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN
      ASSIGN LD_Date = ?
             LD_Date:SCREEN-VALUE = ""
             PC_Value = "".
   ELSE DO:
      IF LC_OldValue = "" OR
         LC_OldValue = ? THEN
         ASSIGN LD_Date = ?.
      ELSE   
         ASSIGN LD_Date = DATE(LC_OldValue) NO-ERROR.
         IF ERROR-STATUS:ERROR THEN LD_Date = ?.
      APPLY "ENTRY" TO LD_Date.
      RETURN NO-APPLY.
   END.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Value Main-Dlg
ON ENTRY OF LL_Value IN FRAME Main-Dlg
DO:
   ASSIGN LC_HelpBrowse:VISIBLE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Value Main-Dlg
ON RETURN OF LL_Value IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}
          PC_Value = {&SELF-NAME}.
   IF SMAFIELD.GetSI THEN DO:
      APPLY "ENTRY" TO LD_SumIns.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      APPLY "CHOOSE" TO Btn_OK.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Value Main-Dlg
ON VALUE-CHANGED OF LL_Value IN FRAME Main-Dlg
DO:
   ASSIGN {&SELF-NAME}
          PC_Value = {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RATES-BRW
&Scoped-define SELF-NAME RATES-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW Main-Dlg
ON ALT-ENTER OF RATES-BRW IN FRAME Main-Dlg
DO:
   APPLY "CHOOSE" TO Btn_OK.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW Main-Dlg
ON DELETE-CHARACTER OF RATES-BRW IN FRAME Main-Dlg
DO:
   IF NOT LL_AllowEdit THEN RETURN NO-APPLY.
   FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC EXCLUSIVE-LOCK NO-ERROR.
   IF AVAILABLE SMARATES THEN DO:
      ASSIGN SMARATES.Rate    = (IF SMARATES.DefRate THEN SMARATES.Rate ELSE 0)
             SMARATES.SumIns  = 0
             SMARATES.Premium = 0
             SMARATES.DedType = "0"
             SMARATES.DedPct  = 0
             SMARATES.DedMin  = 0
             LL_WORK = RATES-BRW:REFRESH().
      FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
   END.
   APPLY "ENTRY" TO RATES-BRW.
   APPLY "VALUE-CHANGED" TO RATES-BRW.
   RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW Main-Dlg
ON ENTRY OF RATES-BRW IN FRAME Main-Dlg
DO:
   ASSIGN LC_HelpBrowse:VISIBLE = yes
          LL_EditCover = no
          Btn_OK:LABEL = "Done"
          Btn_OK:TOOLTIP = "Save Data and Exit"
          Btn_Cancel:LABEL   = "Cancel"
          Btn_Cancel:TOOLTIP = "Cancel All Changes and Exit".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW Main-Dlg
ON LEFT-MOUSE-DBLCLICK OF RATES-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE SMARATES THEN DO:
      APPLY "RETURN" TO SELF.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW Main-Dlg
ON RETURN OF RATES-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE SMARATES THEN DO:
      ASSIGN LL_EditCover = yes
             Btn_OK:LABEL = "Save"
             Btn_OK:TOOLTIP = "Save Cover Data"
             Btn_Cancel:LABEL = "Undo"
             Btn_Cancel:TOOLTIP = "Undo Changes".

      IF SMATMP.IsMandatory AND LD_SumIns <= 0 THEN DO:
         MESSAGE "Sum Insured is Mandatory!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      
      FIND PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                      AND PRODTMPL.Str_No  = POLCOM.Str_No
                      AND PRODTMPL.Cover   = SMARATES.Cover NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODTMPL THEN DO:
         MESSAGE "Could not find Cover in Template!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      RUN DisableBrowse.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RATES-BRW Main-Dlg
ON VALUE-CHANGED OF RATES-BRW IN FRAME Main-Dlg
DO:
   IF AVAILABLE SMARATES THEN DO:
      ASSIGN LC_DedType   = SMARATES.DedType
             LI_DedPct    = SMARATES.DedPct 
             LI_MinDed    = SMARATES.DedMin.
      DISPLAY LC_DedType 
              LI_DedPct
              LI_MinDed
         WITH FRAME Main-Dlg.

      FIND PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                      AND PRODTMPL.Str_No  = POLCOM.Str_No
                      AND PRODTMPL.Cover   = SMARATES.Cover NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODTMPL THEN DO:
         ASSIGN LC_CoverNotes = "*** Error: Cover not in Template! ***".
      END.
      ELSE DO:
         ASSIGN LC_CoverNotes = IF GC_Language = "0"
                                   THEN PRODTMPL.NotesEng
                                   ELSE IF GC_Language = "1" THEN
                                           (IF PRODTMPL.NotesFrn <> "" 
                                               THEN PRODTMPL.NotesFrn
                                               ELSE PRODTMPL.NotesEng)
                                        ELSE
                                           (IF PRODTMPL.NotesArb <> "" 
                                               THEN PRODTMPL.NotesArb
                                               ELSE PRODTMPL.NotesEng).
      END.
      IF LC_CoverNotes <> "" THEN
         DISPLAY LC_CoverNotes
            WITH FRAME Main-Dlg.
      ELSE
         ASSIGN LC_CoverNotes:VISIBLE = no.

      ASSIGN SMARATES-REC = RECID(SMARATES)
             LD_Rate      = SMARATES.Rate
             LD_Prem      = SMARATES.Premium.
      DISPLAY LD_Rate
              LD_Prem
         WITH FRAME Main-Dlg.

      FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                      AND CVRRATES.Cover   = SMARATES.Cover NO-LOCK.
      IF CVRRATES.SumIns > 0 THEN DO:
         ASSIGN LL_AllowEdit = no
                LC_HelpBrowse:SCREEN-VALUE = 
                   "NOTE: a Total Sum Insured of " + TRIM(STRING(CVRRATES.SumIns,">>>,>>>,>>>,>>9")) +
                           " is GLOBALLY Defined - You may neither Edit Coverage nor Delete it from here".
      END.
      ELSE DO:
         ASSIGN LL_AllowEdit = yes AND (LD_SumIns > 0)
                LC_HelpBrowse:SCREEN-VALUE = 
                   "Press [Enter] or Double-Click to Select Cover," +
                           chr(13) + chr(10) +
                           "Press [Delete] to Delete Cover.".
      END.
   END.
   ELSE DO:
      ASSIGN LL_AllowEdit = no
             LC_HelpBrowse:SCREEN-VALUE = "".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} RETURN NO-APPLY.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "NO-C/Y".
   ASSIGN LI_CurDec = INTEGER(ENTRY(3,LC_Work)).
   ASSIGN PL_Cancel    = no
          LI_UwLvl     = LI_UWLevel
          LC_OldValue  = PC_Value
          LD_OldSI     = PD_SumIns
          LC_CurCode   = PC_CurCode
          LC_CurCode1  = PC_CurCode
          LL_EditCover = no 
          LC_WORK = (IF PC_Lang = "0" THEN SMAFIELD.EngLabel
                        ELSE (IF PC_Lang = "1" THEN SMAFIELD.FrnLabel
                                 ELSE               SMAFIELD.ArbLabel))
          LC_Work = (IF LC_Work = "" THEN SMAFIELD.EngLabel ELSE LC_Work)
          FRAME Main-Dlg:TITLE = LC_Work
          SMARATES.CvrName:LABEL IN BROWSE RATES-BRW = LC_Work + " Coverages"
          RATES-BRW:TOOLTIP = LC_Work + " Coverages"
          LC_Assist            = (IF SMAFIELD.FieldAssist = ""
                                     THEN "Enter " + LC_Work + " data."
                                     ELSE SMAFIELD.FieldAssist).
   RUN enable_UI.
     
   CASE SMAFIELD.FieldType:
      WHEN "T" THEN DO:
           ASSIGN LI_WORK = MIN(SMAFIELD.FieldLength, 80)
                  LC_Text:FORMAT    = (IF SMAFIELD.FieldFormat = "" 
                                          THEN "X(" + TRIM(STRING(LI_Work,">>>9")) + ")"
                                          ELSE SMAFIELD.FieldFormat)
                  LC_Text           = PC_Value
                  LL_Combo          = yes
                  LC_Text:HIDDEN    = no
                  LC_Text:SENSITIVE = yes
                  LC_Text:SCREEN-VALUE = LC_Text.
       END.
      WHEN "N" THEN DO:
           ASSIGN LD_Numeric:FORMAT = (IF SMAFIELD.FieldFormat = "" 
                                          THEN ">>>,>>>,>>>,>>9.999"
                                          ELSE SMAFIELD.FieldFormat)
                  LD_Numeric:LABEL  = LC_Work
                  LD_Numeric        = DECIMAL(PC_Value)
                  LD_Numeric:HIDDEN = no
                  LD_Numeric:SENSITIVE = yes.
           DISPLAY LD_Numeric
              WITH FRAME Main-Dlg.
       END.
      WHEN "E" THEN DO:
           ASSIGN LC_Editor           = PC_Value
                  LC_Editor:HIDDEN    = no
                  LC_Editor:SENSITIVE = yes
                  LC_Editor:SCREEN-VALUE = LC_Editor
                  Bn_SpellCheck:VISIBLE = yes
                  Bn_SpellCheck:SENSITIVE = yes.
       END.
      WHEN "D" THEN DO:
           ASSIGN LD_Date = (IF PC_Value = "" OR
                                PC_Value = ?  THEN ?
                                ELSE DATE(PC_Value)) NO-ERROR.
           IF ERROR-STATUS:ERROR THEN LD_Date = ?.
           ASSIGN LD_Date:Format      = (IF SMAFIELD.FieldFormat = ""
                                            THEN "99/99/9999" 
                                            ELSE SMAFIELD.FieldFormat)
                  LD_Date:LABEL       = LC_Work
                  LD_Date:HIDDEN      = no
                  LD_Date:SENSITIVE = yes
                  LL_UnknownDate:HIDDEN = no
                  LL_UnknownDate:SENSITIVE = yes
                  LL_UnknownDate = (LD_Date = ?).
           DISPLAY LD_Date
                   LL_UnknownDate
              WITH FRAME Main-Dlg.
       END.
      WHEN "L" THEN DO:
           ASSIGN LL_Value            = PC_Value
                  /* LL_Value:LABEL      = LC_Work */
                  LL_Value:HIDDEN     = no
                  LL_Value:SENSITIVE  = yes.
           DISPLAY LL_Value
              WITH FRAME Main-Dlg.
       END.
      WHEN "C" THEN DO:
          ASSIGN LC_Combo:LABEL       = LC_Work
                 LC_List = ""
                 LC_Codes = "".
          IF SUBSTR(SMAFIELD.Tbl_Name,1,1) = "[" THEN DO:
             ASSIGN LL_Combo = no
                    LC_Program        = SMAFIELD.Tbl_Name
                    LC_Text:FORMAT    = "X(200)"
                    LC_Text           = PC_Value
                    LC_Text:HIDDEN    = no
                    LC_Text:SENSITIVE = yes
                    LC_Text:SCREEN-VALUE = LC_Text.
          END.
          ELSE DO:
             ASSIGN LL_Combo = yes
                    LC_List  = ""
                    LC_Codes = "".
             FOR EACH CODES WHERE CODES.Tbl_Name = SMAFIELD.Tbl_Name AND
                                  CODES.Code_Status NO-LOCK:
                 ASSIGN LC_Work = CODES.Eng_Full.
                 IF PC_Lang = "1" THEN
                    ASSIGN LC_Work = (IF CODES.Frn_Full <> "" THEN CODES.Frn_Full ELSE LC_Work).
                 ELSE
                    IF PC_Lang = "2" THEN
                       ASSIGN LC_Work = (IF CODES.Arb_Full <> "" THEN CODES.Arb_Full ELSE LC_Work).
                 ASSIGN LC_List  = LC_List  + "," + LC_Work
                        LC_Codes = LC_Codes + "," + CODES.Code.
             END.
             ASSIGN LC_Combo:LIST-ITEMS  = LC_List
                    LC_Combo:INNER-LINES = MIN(NUM-ENTRIES(LC_List),8)
                    LI_Work = LOOKUP(ENTRY(1,PC_Value," "),LC_Codes)
                    LC_Combo:HIDDEN = no
                    LC_Combo:SENSITIVE = yes.
             IF LI_Work > 0 THEN DO:
                ASSIGN LC_Combo  = ENTRY(LI_Work, LC_List).
                DISPLAY LC_Combo
                   WITH FRAME Main-Dlg.
             END.
          END.
       END.
   END CASE.
   IF SMAFIELD.GetSI THEN DO:
      FOR EACH SMARATES WHERE SMARATES.FieldID = SMAFIELD.FieldID NO-LOCK:
          CREATE ORGRATES.
          BUFFER-COPY SMARATES
                   TO ORGRATES.
      END.

      ASSIGN LD_SumIns           = PD_SumIns
             LD_SumIns:Hidden    = no
             LD_SumIns:SENSITIVE = NOT LL_EditSubject
             RATES-BRW:SENSITIVE = NOT LL_EditSubject.
      OPEN QUERY RATES-BRW
             FOR EACH SMARATES WHERE SMARATES.FieldID = SMAFIELD.FieldID 
                                 AND INDEX(SMARATES.CvrName, "(*)") = 0 NO-LOCK,
                 EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                                 AND PRODTMPL.Str_No  = POLCOM.Str_No 
                                 AND PRODTMPL.Cover   = SMARATES.Cover NO-LOCK
                   BY PRODTMPL.Order.
      DISPLAY LD_SumIns
              LC_CurCode
              LC_CurCode1
              RATES-BRW
              SI-RECT
         WITH FRAME Main-Dlg.
      IF AVAILABLE SMARATES THEN DO:
         SMARATES-REC = RECID(SMARATES).
         REPOSITION RATES-BRW TO RECID SMARATES-REC NO-ERROR.
         LI_Work = RATES-BRW:GET-REPOSITIONED-ROW().
         RATES-BRW:SET-REPOSITIONED-ROW(LI_Work, "CONDITIONAL").
         APPLY "VALUE-CHANGED" TO RATES-BRW.
      END.
   END.
   FIND SMATMP WHERE SMATMP.FieldID = SMAFIELD.FieldID NO-LOCK.

   WAIT-FOR U1 OF FRAME {&FRAME-NAME}.

   IF PL_Cancel THEN DO:
      FOR EACH ORGRATES NO-LOCK:
          FIND SMARATES OF ORGRATES.
          BUFFER-COPY ORGRATES
                   TO SMARATES.
      END.
      ASSIGN PD_SumIns = LD_OldSI
             PC_Value  = LC_OldValue.
   END.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DisableBrowse Main-Dlg 
PROCEDURE DisableBrowse :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LL_EditRate AS LOG NO-UNDO.

DO WITH FRAME Main-Dlg:
   IF NOT LL_AllowEdit THEN DO:
      FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                      AND CVRRATES.Cover   = SMARATES.Cover NO-LOCK.
      FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC EXCLUSIVE-LOCK NO-ERROR.
      IF AVAILABLE SMARATES THEN DO:
         ASSIGN SMARATES.SumIns  = CVRRATES.SumIns
                SMARATES.Rate    = CVRRATES.Rate
                SMARATES.Premium = CVRRATES.Premium
                SMARATES.DedType = CVRRATES.DedType
                SMARATES.DedPct  = CVRRATES.DedPct
                SMARATES.DedMin  = CVRRATES.DedMin.
         FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
      END.
      RATES-BRW:REFRESH().
      APPLY "ENTRY" TO RATES-BRW.
      APPLY "VALUE-CHANGED" TO RATES-BRW.
      RETURN.
   END.

   FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC EXCLUSIVE-LOCK NO-ERROR.
   LL_EditRate = yes.
   IF PRODTMPL.Prem_Type = "2" THEN DO:   /* Flat Premium */
      ASSIGN SMARATES.SumIns = LD_SumIns
             LD_Prem = SMARATES.Premium.
      IF SMARATES.DefRate THEN DO:
         ASSIGN LD_Prem     = (IF LD_Prem = 0 THEN SMARATES.DefaultRate ELSE LD_Prem)
                LD_Premium  = LD_Prem
                LD_Rate     = 0
                LL_EditRate = LL_3UWMember.
 /*        IF NOT LL_3UWMember THEN DO:*/
         ASSIGN SMARATES.SumIns  = 0
                SMARATES.Rate    = 0
                SMARATES.Premium = SMARATES.DefaultRate
                SMARATES.DedType = SMARATES.DefDedType
                SMARATES.DedPct  = SMARATES.DefDedPct
                SMARATES.DedMin  = SMARATES.DefDedMin.
         FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
         RATES-BRW:REFRESH().
      ASSIGN LC_DedType   = SMARATES.DedType
             LI_DedPct    = SMARATES.DedPct 
             LI_MinDed    = SMARATES.DedMin.
      DISPLAY LC_DedType 
              LI_DedPct
              LI_MinDed
         WITH FRAME Main-Dlg.
         IF NOT LL_3UWMember THEN DO:
            APPLY "ENTRY" TO RATES-BRW.
            APPLY "VALUE-CHANGED" TO RATES-BRW.
            RETURN.
         END.
      END.
   END.
   ELSE DO:          /* Rate based */
      ASSIGN SMARATES.SumIns = LD_SumIns.
      IF SMARATES.DefRate THEN DO:
         ASSIGN LD_Rate     = (IF LD_Rate = 0 THEN SMARATES.DefaultRate ELSE LD_Rate)
                LD_Prem     = ROUND(LD_SumIns * LD_Rate / 1000, LI_CurDec)
                LL_EditRate = LL_3UWMember.
/*         IF NOT LL_3UWMember THEN DO:*/
         ASSIGN SMARATES.SumIns  = LD_SumIns
                SMARATES.Rate    = LD_Rate
                SMARATES.Premium = LD_Prem
                SMARATES.DedType = SMARATES.DefDedType
                SMARATES.DedPct  = SMARATES.DefDedPct
                SMARATES.DedMin  = SMARATES.DefDedMin.
         FIND   SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
         RATES-BRW:REFRESH().
      ASSIGN LC_DedType   = SMARATES.DedType
             LI_DedPct    = SMARATES.DedPct 
             LI_MinDed    = SMARATES.DedMin.
      DISPLAY LC_DedType 
              LI_DedPct
              LI_MinDed
         WITH FRAME Main-Dlg.
         IF NOT LL_3UWMember THEN DO:
            APPLY "ENTRY" TO RATES-BRW.
            APPLY "VALUE-CHANGED" TO RATES-BRW.
            RETURN.
         END.
      END.
      ELSE DO:
         FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                         AND CVRRATES.Cover   = SMARATES.Cover NO-LOCK.
         IF CVRRATES.Rate > 0 THEN DO:
            ASSIGN LL_EditRate = LL_3UWMember
                   LD_Rate     = CVRRATES.Rate
                   LD_Prem     = ROUND(LD_SumIns * LD_Rate / 1000, LI_CurDec)
                   LC_DedType  = CVRRATES.DedType
                   LI_DedPct   = CVRRATES.DedPct
                   LI_MinDed   = CVRRATES.DedMin.
            IF NOT LL_3UWMember THEN DO:
               ASSIGN SMARATES.SumIns  = LD_SumIns
                      SMARATES.Rate    = LD_Rate
                      SMARATES.Premium = LD_Prem
                      SMARATES.DedType = SMARATES.DefDedType
                      SMARATES.DedPct  = SMARATES.DefDedPct
                      SMARATES.DedMin  = SMARATES.DefDedMin.
               FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
               RATES-BRW:REFRESH().
               APPLY "ENTRY" TO RATES-BRW.
               APPLY "VALUE-CHANGED" TO RATES-BRW.
               RETURN.
            END.
         END.
      END.
   END.
   FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
   
   IF NOT LL_3UWMember THEN DO:
      ASSIGN LC_DedType = SMARATES.DefDedType
             LI_DedPct  = SMARATES.DefDedPct
             LI_MinDed  = SMARATES.DefDedMin.
   END.

   DISPLAY LD_Rate LD_Prem LC_DedType LI_DedPct LI_MinDed
           WITH FRAME Main-Dlg.

   
   ASSIGN LD_SumIns:SENSITIVE  = no
          /* LC_DedType:SENSITIVE = yes or LL_3UWMember
          LI_DedPct:SENSITIVE  = yes or LL_3UWMember
          LI_MinDed:SENSITIVE  = yes or LL_3UWMember */
          LD_Rate:SENSITIVE    = (PRODTMPL.Prem_Type <> "2") AND LL_AllowEdit AND LL_EditRate
          LD_Prem:SENSITIVE    = (PRODTMPL.Prem_Type =  "2") AND LL_AllowEdit AND LL_EditRate
          LC_DedType:SENSITIVE = (LD_Rate:SENSITIVE OR LD_Prem:SENSITIVE)
          LI_DedPct:SENSITIVE  = LC_DedType:SENSITIVE AND LC_DedType <> "0"
          LI_MinDed:SENSITIVE  = LC_DedType:SENSITIVE AND LC_DedType <> "0"
          RATES-BRW:SENSITIVE  = no
          Btn_Cancel:SENSITIVE = yes.
   
   IF     LD_Rate:SENSITIVE    THEN APPLY "ENTRY" TO LD_Rate.
   ELSE 
     IF   LD_Prem:SENSITIVE    THEN APPLY "ENTRY" TO LD_Prem.
     ELSE
       IF LC_DedType:SENSITIVE THEN APPLY "ENTRY" TO LC_DedType.
       ELSE 
          RUN EnableBrowse.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditPremium Main-Dlg 
PROCEDURE EditPremium :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DEF VAR LL_EditRate AS LOG NO-UNDO.
DO WITH FRAME Main-Dlg:
   ASSIGN LD_Prem = SMARATES.Premium
          LD_SumIns:SENSITIVE = no
          LD_Rate:VISIBLE     = no
          RATES-BRW:SENSITIVE = no.

  IF SMARATES.DefRate THEN DO:
     ASSIGN LD_Premium  = SMARATES.DefaultRate
            LD_Prem     = SMARATES.DefaultRate
            LL_EditRate = LL_3UWMember.
  END.
  DISPLAY LD_Prem WITH FRAME Main-Dlg.
  IF NOT LL_EditRate THEN DO:
     FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC EXCLUSIVE-LOCK NO-ERROR.
     IF AVAILABLE SMARATES THEN DO:
        ASSIGN SMARATES.SumIns  = 0
               SMARATES.Premium = LD_Prem
               SMARATES.Rate    = 0
               LL_WORK = RATES-BRW:REFRESH().
      FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
     END.
     ASSIGN LD_SumIns:SENSITIVE  = yes
            RATES-BRW:SENSITIVE  = yes
            LD_Prem:VISIBLE      = no
            LD_Rate:SENSITIVE    = no.
     APPLY "ENTRY" TO RATES-BRW.
     APPLY "VALUE-CHANGED" TO RATES-BRW.
     RETURN "".
  END.
  ENABLE  LD_Prem.
  APPLY "ENTRY" TO LD_Prem.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EditRate Main-Dlg 
PROCEDURE EditRate :
/* -----------------------------------------------------------
   Purpose: 
-------------------------------------------------------------*/
DEF VAR LL_EditRate AS LOG NO-UNDO.
DO WITH FRAME Main-Dlg:
  FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC EXCLUSIVE-LOCK NO-ERROR.
  ASSIGN SMARATES.SumIns = LD_SumIns
         LD_Prem:VISIBLE = no
         LL_EditRate = yes.
  IF SMARATES.DefRate THEN DO:
     ASSIGN LD_Rate     = SMARATES.DefaultRate
            LL_EditRate = LL_3UWMember.
  END.
  ELSE DO:
     FIND CVRRATES WHERE CVRRATES.FieldID = "$CVR"
                     AND CVRRATES.Cover   = SMARATES.Cover NO-LOCK.
     IF CVRRATES.Rate > 0 THEN DO:
        ASSIGN LL_EditRate = LL_3UWMember
               LD_Rate     = CVRRATES.Rate.
     END.
  END.

  IF NOT LL_EditRate THEN DO:
     ASSIGN SMARATES.Rate    = LD_Rate
            SMARATES.SumIns  = LD_SumIns
            SMARATES.Premium = ROUND(LD_SumIns * LD_Rate / 1000, LI_CurDec)
            LD_Premium = SMARATES.Premium
            LL_WORK = RATES-BRW:REFRESH().
     DISPLAY LD_Rate.
     APPLY "ENTRY" TO RATES-BRW.
     RETURN "".
  END.
  ASSIGN LD_SumIns:SENSITIVE = no
         RATES-BRW:SENSITIVE = no.
  DISPLAY LD_Rate.
  ENABLE  LD_Rate.
  FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
  APPLY "ENTRY" TO LD_Rate.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE EnableBrowse Main-Dlg 
PROCEDURE EnableBrowse :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   ASSIGN LD_SumIns:SENSITIVE  = yes
          LC_DedType:SENSITIVE = no
          LI_DedPct:SENSITIVE  = no
          LI_MinDed:SENSITIVE  = no
          LD_Rate:SENSITIVE    = no
          LD_Prem:SENSITIVE    = no
          RATES-BRW:SENSITIVE  = yes.
   RATES-BRW:REFRESH().
   APPLY "ENTRY" TO RATES-BRW.
   APPLY "VALUE-CHANGED" TO RATES-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  DISPLAY LI_UwLvl LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FieldHelp Main-Dlg 
PROCEDURE FieldHelp :
/*------------------------------------------------------------------------------
  Purpose: RUN Help Programs based on Passed Argument
    Notes: - PC_HelpType Argument Values are:
               [TABLE:<TableName>]
               [PIN:<FilterString>]
               [EXPERT:<BranchCode>]
               [C/Y]
               [LOCATION]
               [PROFESSION]
           - PC_Field       is the Code Value (Field)
           - PC_HelpDesc    is the <CodeValue> + " - " + <CodeDescription>
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_HelpType     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field        AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_HelpDesc     AS CHAR NO-UNDO.
DEF VAR LC_Type      AS CHAR NO-UNDO.
DEF VAR LC_Argument  AS CHAR NO-UNDO.
DEF VAR LC_RETURN    AS CHAR NO-UNDO.

DO WITH FRAME Main-Dlg:
   IF NUM-ENTRIES(PC_HelpType, ":") = 1 THEN
      ASSIGN LC_Type     = PC_HelpType
             LC_Argument = "".
   ELSE
      ASSIGN LC_Type     = ENTRY(1, PC_HelpType, ":") + "]"
             LC_Argument = REPLACE(ENTRY(2, PC_HelpType, ":"), "]", "").
   ASSIGN LC_RETURN = PC_Field.
   CASE LC_Type:
        WHEN "[TABLE]" THEN DO:
             RUN help\Codes.w (LC_Argument, yes, INPUT-OUTPUT LC_RETURN).
         END.
        WHEN "[PIN]" THEN DO:
             RUN help\Persons.w(no, LC_Argument, INPUT-OUTPUT LC_RETURN).
         END.
        WHEN "[EXPERT]" THEN DO:
             RUN help\Expert.w(no, LC_Argument, INPUT-OUTPUT LC_RETURN).
         END.
        WHEN "[C/Y]" THEN DO:
             RUN help\Cur_Code.w(no, INPUT-OUTPUT LC_RETURN).
         END.
        WHEN "[LOCATION]" THEN DO:
             RUN help\Location.w(no, "", INPUT-OUTPUT LC_RETURN).
         END.
        WHEN "[PROFESSION]" THEN DO:
             RUN help\Profess.w(no, INPUT-OUTPUT LC_RETURN).
         END.
   END CASE.
   IF LC_RETURN <> "" THEN DO:
      IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN PC_HelpDesc = ENTRY(1, LC_RETURN) + " - " +
                              ENTRY(2, LC_RETURN).
      ELSE
         ASSIGN PC_HelpDesc = ENTRY(1, LC_RETURN).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateCover Main-Dlg 
PROCEDURE ValidateCover :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   IF LC_DedType > "0" AND
      (LI_DedPct = 0 AND LI_MinDed = 0) THEN DO:
      MESSAGE "Missing Deductible Data!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LD_Rate
          LD_Prem
          LC_DedType
          LI_DedPct
          LI_MinDed.
   FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC EXCLUSIVE-LOCK NO-ERROR.
   IF AVAILABLE SMARATES THEN DO:
      ASSIGN SMARATES.Rate    = LD_Rate
             SMARATES.SumIns  = LD_SumIns
             SMARATES.Premium = LD_Prem
             SMARATES.DedType = LC_DedType
             SMARATES.DedPct  = LI_DedPct
             SMARATES.DedMin  = LI_MinDed.
      FIND SMARATES WHERE RECID(SMARATES) = SMARATES-REC NO-LOCK NO-ERROR.
      RATES-BRW:REFRESH().
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateField Main-Dlg 
PROCEDURE ValidateField :
/* Validates Code Based Fields */
  {insur\SMACode.i}

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_OK AS LOG NO-UNDO.
DO WITH FRAME Main-Dlg:
   /*
   ASSIGN LL_OK = no.
   FOR EACH SMARATES WHERE SMARATES.FieldID = SMAFIELD.FieldID NO-LOCK:
       IF SMARATES.Premium > 0 THEN DO:
          LL_OK = yes.
          LEAVE.
       END.
   END.
   IF SMATMP.IsMandatory THEN DO:
      IF SMAFIELD.GetSI AND 
         NOT LL_OK THEN DO:
         MESSAGE "No Rate/Premium was Defined!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         APPLY "ENTRY" TO RATES-BRW.
         RETURN "ERROR".
      END.
   END.
   
   DO:
      IF LD_SumIns > 0 AND NOT LL_OK THEN DO:
         MESSAGE "Sum Insured > 0 with No Defined Rate/Premium" SKIP
                 "Sum Insured will be Set to 0"
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LD_SumIns = 0
                PD_SumIns = 0.
         FOR EACH SMARATES WHERE SMARATES.FieldID = SMAFIELD.FieldID:
             ASSIGN SMARATES.SumIns = 0
                    SMARATES.Premium = 0.
         END.
      END.
   END.
   */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


