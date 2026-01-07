&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\group\CrMmbrs.w
  Description: Create Members w/o Names
  Input Param: GROUPS BUFFER
 Output Param: <none>
       Author: Nabil Salloum
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER GROUP-RECID AS RECID NO-UNDO.
&ELSE
DEF VAR GROUP-RECID AS RECID NO-UNDO.
FIND GROUPS WHERE GROUPS.Grp_Serno = 4 NO-LOCK NO-ERROR.
IF AVAILABLE GROUPS THEN GROUP-RECID = RECID(GROUPS).
                    ELSE GROUP-RECID = ?.
{incl\UIBisRUN.i}
&ENDIF
&SCOPED-DEFINE MARRIAGE-AT   12

/* Local Variable Definitions ---                                       */
DEF VAR GRPPOL-REC  AS RECID NO-UNDO.
DEF VAR LC_Program  AS CHAR  NO-UNDO.
DEF VAR CRLF        AS CHAR  NO-UNDO.
DEF VAR LI_Work     AS INT   NO-UNDO.
DEF VAR LC_Work     AS CHAR  NO-UNDO.
DEF VAR LL_Work     AS LOG   NO-UNDO.
DEF VAR LD_Work     AS DEC   NO-UNDO.
DEF VAR LD_Date     AS DATE  NO-UNDO.
DEF VAR LI_GrpSerNo AS INT   NO-UNDO.
DEF VAR LL_Life     AS LOG   NO-UNDO.
DEF VAR LL_Accident AS LOG   NO-UNDO.
DEF VAR LL_InPatient   AS LOG   NO-UNDO.
DEF VAR LL_OutPatient  AS LOG   NO-UNDO.
DEF VAR LC_PolCur   AS CHAR  NO-UNDO.
DEF VAR LC_SalCur   AS CHAR  NO-UNDO.
DEF VAR LC_Cur1     AS CHAR  NO-UNDO.
DEF VAR LD_Salary   AS DEC   NO-UNDO.
DEF VAR LI_Multiples AS INT  NO-UNDO.
DEF VAR MEMBER-REC  AS RECID NO-UNDO.
DEF VAR LC_SubGroup AS CHAR  NO-UNDO.
DEF VAR i           AS INT   NO-UNDO.
DEF VAR j           AS INT   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME KTG-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GRPKTG

/* Definitions for BROWSE KTG-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-KTG-BRW GRPKTG.Grp_Ktg GRPKTG.Ktg_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-KTG-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-KTG-BRW
&Scoped-define OPEN-QUERY-KTG-BRW OPEN QUERY KTG-BRW FOR EACH GRPKTG ~
      WHERE GRPKTG.Grp_SerNo = LI_GrpSerNo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-KTG-BRW GRPKTG
&Scoped-define FIRST-TABLE-IN-QUERY-KTG-BRW GRPKTG


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-KTG-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS GROUPS.Age_Data GROUPS.Sal_Data ~
GRPKTG.BSI_Formula GRPKTG.Med_Cover 
&Scoped-define FIELD-PAIRS
&Scoped-define ENABLED-TABLES GROUPS GRPKTG
&Scoped-define FIRST-ENABLED-TABLE GROUPS
&Scoped-define SECOND-ENABLED-TABLE GRPKTG
&Scoped-Define ENABLED-OBJECTS KTG-BRW SEL-SUBGRP LI_Members LC_Marital ~
LC_MGender Btn_Create LC_BSI LL_LifeBenefit LL_AccBenefit LL_MedBenefit ~
LLL_Spouse LLL_Child LLL_Parent Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS GROUPS.Group_ID GROUPS.R_Inception ~
GROUPS.Age_Data GROUPS.Sal_Data GROUPS.R_Expiry GRPKTG.BSI_Formula ~
GRPKTG.Med_Cover 
&Scoped-Define DISPLAYED-OBJECTS SEL-SUBGRP LI_Members LC_KtgDesc LC_SubGrp ~
LC_Marital LC_MGender LI_MDOB_Day LI_MDOB_Month LI_MDOB_Year LI_MAge ~
LD_SCY_Salary LD_PCY_Salary LD_BSI LI_Spouses LI_SAge LI_Children LI_CAge ~
LI_Parents LI_PAge LC_GroupName LC_BSI LL_LifeBenefit LL_AccBenefit ~
LL_MedBenefit LLL_Spouse LLL_Child LLL_Parent 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_BSI GRPKTG.BSI_Formula GRPKTG.Med_Cover LLL_Spouse ~
LLL_Child LLL_Parent 
&Scoped-define List-2 LI_Members LC_Marital LC_MGender LI_MDOB_Day ~
LI_MDOB_Month LI_MDOB_Year LI_MAge LD_SCY_Salary LD_BSI LI_Spouses LI_SAge ~
LI_Children LI_CAge LI_Parents LI_PAge 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Create 
     LABEL "Create Members" 
     SIZE 37.4 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_Load 
     LABEL "Load file..." 
     SIZE 13.4 BY 1.14 TOOLTIP "Load Members data from..."
     FONT 4.

DEFINE VARIABLE LC_BSI AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 66 BY 4.29 TOOLTIP "Basic Sum Insured Calculation Formula"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_GroupName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 73.2 BY 1.05 TOOLTIP "Policy Holder"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_KtgDesc AS CHARACTER FORMAT "X(256)":U 
     LABEL "in Category" 
     VIEW-AS FILL-IN 
     SIZE 48.2 BY 1.05 TOOLTIP "Selected Category"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Msg1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Creating" 
     VIEW-AS FILL-IN 
     SIZE 51.4 BY 1.05
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Msg2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 51.4 BY 1.05
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_Salary AS CHARACTER FORMAT "X(256)":U INITIAL " Monthly" 
      VIEW-AS TEXT 
     SIZE 9.4 BY .67
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SubGrp AS CHARACTER FORMAT "X(256)":U 
     LABEL "SubGroup" 
     VIEW-AS FILL-IN 
     SIZE 48.2 BY 1.05 TOOLTIP "Selected Sub-Group"
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_BSI AS DECIMAL FORMAT ">,>>>,>>>,>>9" INITIAL 0 
     LABEL "Basic SI" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_PCY_Salary AS DECIMAL FORMAT ">,>>>,>>>,>>>" INITIAL 0 
     LABEL "in XXXX" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LD_SCY_Salary AS DECIMAL FORMAT ">,>>>,>>>,>>>" INITIAL 0 
     LABEL "Salary /WWWW" 
     VIEW-AS FILL-IN 
     SIZE 18.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_CAge AS INTEGER FORMAT ">>" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Children AS INTEGER FORMAT ">>":U INITIAL 0 
     LABEL "Children" 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_MAge AS INTEGER FORMAT ">9" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_MDOB_Day AS INTEGER FORMAT "99" INITIAL 0 
     LABEL "D.O.B" 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_MDOB_Month AS INTEGER FORMAT "99" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_MDOB_Year AS INTEGER FORMAT "9999" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Members AS INTEGER FORMAT ">>,>>9":U INITIAL 0 
     LABEL "#Members" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_PAge AS INTEGER FORMAT ">>" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Parents AS INTEGER FORMAT ">":U INITIAL 0 
     LABEL "Parents" 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Pct AS INTEGER FORMAT ">>9 %":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 8 BY 1.05
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE LI_SAge AS INTEGER FORMAT ">>" INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1 .

DEFINE VARIABLE LI_Spouses AS INTEGER FORMAT ">":U INITIAL 0 
     LABEL "Spouses" 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Marital AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Single", "S":U,
"Married", "M":U
     SIZE 11.4 BY 2.29 TOOLTIP "Member's Marital Status"
     FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_MGender AS CHARACTER INITIAL "M" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Male", "M":U,
"Female", "F":U
     SIZE 11 BY 2.14 TOOLTIP "Member's Gender"
     FGCOLOR 1 FONT 4.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 18 BY 3.

DEFINE RECTANGLE RECT-71
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20.8 BY 3.

DEFINE RECTANGLE RECT-72
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.8 BY 13.81.

DEFINE RECTANGLE RECT-73
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.8 BY 3.24.

DEFINE RECTANGLE RECT-86
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 72 BY 9.57.

DEFINE RECTANGLE RECT-87
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 14.2 BY 3.24.

DEFINE RECTANGLE RECT-88
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 34.4 BY 3.24.

DEFINE RECTANGLE SAL-RECT
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 64.8 BY 3.86.

DEFINE VARIABLE SEL-SUBGRP AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SCROLLBAR-VERTICAL 
     SIZE 13.6 BY 6.19 TOOLTIP "Select Sub-Group"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LLL_Child AS LOGICAL INITIAL no 
     LABEL "Children":L 
     VIEW-AS TOGGLE-BOX
     SIZE 11.6 BY .71 TOOLTIP "Children Covered?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LLL_Parent AS LOGICAL INITIAL no 
     LABEL "Parent":L 
     VIEW-AS TOGGLE-BOX
     SIZE 10.6 BY .71 TOOLTIP "Parents Covered?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LLL_Spouse AS LOGICAL INITIAL no 
     LABEL "Spouse":L 
     VIEW-AS TOGGLE-BOX
     SIZE 11.4 BY .71 TOOLTIP "Spouse(s) Covered?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_AccBenefit AS LOGICAL INITIAL no 
     LABEL "Accident" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.8 BY .62 TOOLTIP "Accident Benefit"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_LifeBenefit AS LOGICAL INITIAL no 
     LABEL "Life" 
     VIEW-AS TOGGLE-BOX
     SIZE 7.6 BY .62 TOOLTIP "Life Benefit?"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_MedBenefit AS LOGICAL INITIAL no 
     LABEL "Medical" 
     VIEW-AS TOGGLE-BOX
     SIZE 12.2 BY .62 TOOLTIP "Medical Benefit"
     FGCOLOR 3 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY KTG-BRW FOR 
      GRPKTG SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE KTG-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS KTG-BRW Dialog-Frame _STRUCTURED
  QUERY KTG-BRW DISPLAY
      GRPKTG.Grp_Ktg COLUMN-LABEL "Categ"
      GRPKTG.Ktg_Desc COLUMN-LABEL "Category Description" FORMAT "X(45)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 56.8 BY 7.05
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Group Insurance Category".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     KTG-BRW AT ROW 2.29 COL 67.2
     SEL-SUBGRP AT ROW 3.14 COL 124.4 NO-LABEL
     LI_Members AT ROW 5.86 COL 15.2 COLON-ALIGNED
     LC_KtgDesc AT ROW 7.1 COL 15.2 COLON-ALIGNED
     LC_SubGrp AT ROW 8.19 COL 5
     LC_Marital AT ROW 10.29 COL 3.8 HELP
          "Marital Status" NO-LABEL
     LC_MGender AT ROW 10.29 COL 17.2 HELP
          "Insured Gender?" NO-LABEL
     LI_MDOB_Day AT ROW 10.29 COL 38.6 COLON-ALIGNED HELP
          "Day of Birth" DEBLANK  AUTO-RETURN 
     LI_MDOB_Month AT ROW 10.29 COL 44.4 COLON-ALIGNED HELP
          "Month of Birth" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_MDOB_Year AT ROW 10.29 COL 50 COLON-ALIGNED HELP
          "Year of Birth" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_MAge AT ROW 10.29 COL 58.4 COLON-ALIGNED HELP
          "Insured's Age" NO-LABEL DEBLANK  AUTO-RETURN 
     LD_SCY_Salary AT ROW 13.29 COL 18.6 COLON-ALIGNED HELP
          "Salary in Original Salaries Currency" DEBLANK  AUTO-RETURN 
     LD_PCY_Salary AT ROW 14.38 COL 18.6 COLON-ALIGNED HELP
          "Salary in Original Salaries Currency" DEBLANK  AUTO-RETURN 
     LD_BSI AT ROW 15.48 COL 18.6 COLON-ALIGNED HELP
          "Salary in Original Salaries Currency" DEBLANK  AUTO-RETURN 
     LI_Spouses AT ROW 13.29 COL 50 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_SAge AT ROW 13.29 COL 58.4 COLON-ALIGNED HELP
          "Insured's Age" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Children AT ROW 14.38 COL 50 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_CAge AT ROW 14.38 COL 58.4 COLON-ALIGNED HELP
          "Insured's Age" NO-LABEL DEBLANK  AUTO-RETURN 
     LI_Parents AT ROW 15.48 COL 50 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_PAge AT ROW 15.48 COL 58.4 COLON-ALIGNED HELP
          "Insured's Age" NO-LABEL DEBLANK  AUTO-RETURN 
     Btn_Create AT ROW 5.86 COL 28
     LC_Msg1 AT ROW 16.91 COL 12 COLON-ALIGNED
     LC_Msg2 AT ROW 18.1 COL 12 COLON-ALIGNED
     LI_Pct AT ROW 18.1 COL 33 COLON-ALIGNED NO-LABEL
     GROUPS.Group_ID AT ROW 1.1 COL 11 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 23 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     LC_GroupName AT ROW 1.1 COL 34.8 COLON-ALIGNED NO-LABEL
     GROUPS.R_Inception AT ROW 2.29 COL 11 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     GROUPS.Age_Data AT ROW 3 COL 29 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Age", "A":U,
"Birth Year", "Y":U,
"Birthdate", "D":U
          SIZE 14 BY 2.38
          FGCOLOR 1 FONT 4
     GROUPS.Sal_Data AT ROW 3 COL 47.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Not Applicable", "00":U,
"Yearly", "01":U,
"Monthly", "12":U
          SIZE 18 BY 2.38
          FGCOLOR 1 FONT 4
     GROUPS.R_Expiry AT ROW 3.48 COL 11 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_BSI AT ROW 14.81 COL 71 HELP
          "Basic Sum Insured Computation" NO-LABEL
     GRPKTG.BSI_Formula AT ROW 10.19 COL 67.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "F(Salary)", "S":U,
"F(Salary+M/Status)", "M":U,
"F(Category)", "C":U,
"Individually defined", "I":U
          SIZE 22.8 BY 4.43 TOOLTIP "Category Basic SI Formula"
          FGCOLOR 1 FONT 4
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     LL_LifeBenefit AT ROW 10.29 COL 91
     LL_AccBenefit AT ROW 11 COL 91
     LL_MedBenefit AT ROW 11.76 COL 91
     GRPKTG.Med_Cover AT ROW 10.29 COL 105.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "IN-Patient", "I":U,
"IN and OUT", "B":U,
"None", "N":U
          SIZE 15.8 BY 2.76 TOOLTIP "Category Medical Benefit"
          FGCOLOR 4 FONT 4
     LLL_Spouse AT ROW 10.29 COL 123
     LLL_Child AT ROW 11.24 COL 123
     LLL_Parent AT ROW 12.29 COL 123
     Btn_Cancel AT ROW 1.05 COL 132.4
     LC_Salary AT ROW 12.57 COL 20.6 NO-LABEL
     Btn_Load AT ROW 1.05 COL 110.6
     RECT-70 AT ROW 2.62 COL 28
     RECT-71 AT ROW 2.62 COL 45.6
     RECT-72 AT ROW 5.52 COL 1.6
     RECT-73 AT ROW 9.76 COL 1.6
     RECT-86 AT ROW 9.76 COL 66
     RECT-87 AT ROW 9.76 COL 1.6
     RECT-88 AT ROW 9.76 COL 32
     SAL-RECT AT ROW 12.91 COL 1.6
     " Age Data" VIEW-AS TEXT
          SIZE 10.4 BY .67 AT ROW 2.29 COL 29
          FONT 4
     " Basic Sum Insured" VIEW-AS TEXT
          SIZE 18.8 BY .67 AT ROW 9.48 COL 67.2
          FGCOLOR 0 FONT 4
     " Benefits" VIEW-AS TEXT
          SIZE 9.2 BY .67 AT ROW 9.48 COL 90.2
          FONT 4
     " Medical" VIEW-AS TEXT
          SIZE 8.8 BY .67 AT ROW 9.48 COL 105.4
          FGCOLOR 0 FONT 4
     " Dependants" VIEW-AS TEXT
          SIZE 13.2 BY .67 AT ROW 9.48 COL 123
          FGCOLOR 0 FONT 4
     " Nbr" VIEW-AS TEXT
          SIZE 5.2 BY .67 AT ROW 12.57 COL 51.8
          FONT 4
     "Age" VIEW-AS TEXT
          SIZE 4.4 BY .67 AT ROW 12.57 COL 60.8
          FONT 4
     " Salary Data" VIEW-AS TEXT
          SIZE 12.6 BY .67 AT ROW 2.29 COL 46.8
          FONT 4
     "Sub-Groups" VIEW-AS TEXT
          SIZE 13.2 BY .67 AT ROW 2.43 COL 124.4
     " Create" VIEW-AS TEXT
          SIZE 8.6 BY .81 AT ROW 5.14 COL 3.2
          FONT 4
     " Marital" VIEW-AS TEXT
          SIZE 8 BY .67 AT ROW 9.48 COL 3.8
          FONT 4
     " Gender" VIEW-AS TEXT
          SIZE 9 BY .67 AT ROW 9.48 COL 17.2
          FONT 4
     "Day" VIEW-AS TEXT
          SIZE 4.4 BY .67 AT ROW 9.48 COL 40.6
          FONT 4
     " Mth" VIEW-AS TEXT
          SIZE 4.6 BY .67 AT ROW 9.48 COL 46.4
          FONT 4
     " Year" VIEW-AS TEXT
          SIZE 6.4 BY .67 AT ROW 9.48 COL 52
          FONT 4
     "Age" VIEW-AS TEXT
          SIZE 4.4 BY .67 AT ROW 9.48 COL 60.8
          FONT 4
     SPACE(73.59) SKIP(9.27)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Creating Bulk Members w/o Names".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
   Custom                                                               */
/* BROWSE-TAB KTG-BRW 1 Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR RADIO-SET GRPKTG.BSI_Formula IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR BUTTON Btn_Load IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Load:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN GROUPS.Group_ID IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_BSI IN FRAME Dialog-Frame
   1                                                                    */
ASSIGN 
       LC_BSI:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR FILL-IN LC_GroupName IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_KtgDesc IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_Marital IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET LC_MGender IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Msg1 IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Msg1:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Msg2 IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Msg2:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Salary IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE ALIGN-L                                         */
ASSIGN 
       LC_Salary:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_SubGrp IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN LD_BSI IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LD_PCY_Salary IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_SCY_Salary IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_CAge IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_Children IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_MAge IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_MDOB_Day IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_MDOB_Month IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_MDOB_Year IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_Members IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LI_PAge IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_Parents IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_Pct IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_Pct:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LI_SAge IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN LI_Spouses IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR TOGGLE-BOX LLL_Child IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LLL_Parent IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR TOGGLE-BOX LLL_Spouse IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR RADIO-SET GRPKTG.Med_Cover IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-71 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-72 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-73 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-86 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-87 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-88 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GROUPS.R_Expiry IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN GROUPS.R_Inception IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE SAL-RECT IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE KTG-BRW
/* Query rebuild information for BROWSE KTG-BRW
     _TblList          = "ims.GRPKTG"
     _Where[1]         = "GRPKTG.Grp_SerNo = LI_GrpSerNo"
     _FldNameList[1]   > ims.GRPKTG.Grp_Ktg
"GRPKTG.Grp_Ktg" "Categ" ? "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.GRPKTG.Ktg_Desc
"GRPKTG.Ktg_Desc" "Category Description" "X(45)" "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE KTG-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Creating Bulk Members w/o Names */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Creating Bulk Members w/o Names */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GROUPS.Age_Data
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GROUPS.Age_Data Dialog-Frame
ON VALUE-CHANGED OF GROUPS.Age_Data IN FRAME Dialog-Frame /* Age Data */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GRPKTG.BSI_Formula
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPKTG.BSI_Formula Dialog-Frame
ON VALUE-CHANGED OF GRPKTG.BSI_Formula IN FRAME Dialog-Frame /* BSI Formula */
DO:
  {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Create
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Create Dialog-Frame
ON CHOOSE OF Btn_Create IN FRAME Dialog-Frame /* Create Members */
DO:
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN CreateMembers.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Load
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Load Dialog-Frame
ON CHOOSE OF Btn_Load IN FRAME Dialog-Frame /* Load file... */
DO:
   RUN LoadFile.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME KTG-BRW
&Scoped-define SELF-NAME KTG-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL KTG-BRW Dialog-Frame
ON VALUE-CHANGED OF KTG-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE GRPKTG THEN DO WITH FRAME Dialog-Frame:
      ASSIGN LC_KtgDesc = GRPKTG.Grp_Ktg + " - " + GRPKTG.Ktg_Desc
             LL_InPatient  = (GRPKTG.Med_Cover = "I" OR GRPKTG.Med_Cover = "B")
             LL_OutPatient = (GRPKTG.Med_Cover = "B")
             LLL_Spouse    = (LL_InPatient AND GRPKTG.Med_MaxNbr[1] > 0)
             LLL_Child     = (LL_InPatient AND GRPKTG.Med_MaxNbr[2] > 0)
             LLL_Parent    = (LL_InPatient AND GRPKTG.Med_MaxNbr[3] > 0)
             LL_LifeBenefit = LL_Life AND GRPKTG.Bnf_Class[1] <> ""
             LL_AccBenefit  = LL_Accident AND GRPKTG.Bnf_Class[2] <> ""
             LL_MedBenefit  = GRPKTG.Med_Cover <> "N".
             
      IF GRPKTG.BSI_Formula <> "I" THEN DO:
         IF GRPKTG.BSI_Formula = "C" THEN DO:
            LD_BSI = GRPKTG.Min_BSI.
            DISPLAY LD_BSI WITH FRAME Dialog-Frame.
         END.
         ELSE DO:
            RUN ComputeBSI.
         END.
         DISABLE LD_BSI WITH FRAME Dialog-Frame.
      END.
      ELSE DO:
         ENABLE  LD_BSI WITH FRAME Dialog-Frame.
      END.
      RUN BSI-CALCULATION.
      IF LLL_Spouse AND LC_Marital = "M" THEN DO:
         ENABLE  LI_Spouses  LI_SAge.
      END.
      ELSE DO:
         ASSIGN LI_Spouses = 0
                LI_SAge = 0.
         DISABLE LI_Spouses LI_SAge.
         DISPLAY LI_Spouses LI_SAge.
      END.
      IF LLL_Child THEN DO:
         ENABLE  LI_Children LI_CAge.
      END.
      ELSE DO:
         ASSIGN  LI_Children = 0
                 LI_CAge = 0.
         DISPLAY LI_Children LI_CAge.
         DISABLE LI_Children LI_CAge.
      END.
      IF LLL_Parent THEN DO:
         ENABLE  LI_Parents  LI_PAge.
      END.
      ELSE DO:
         ASSIGN LI_Parents = 0
                LI_PAge = 0.
         DISPLAY LI_Parents  LI_PAge.
         DISABLE LI_Parents  LI_PAge.
      END.
      DISPLAY GRPKTG.BSI_Formula GRPKTG.Med_Cover 
              LLL_Spouse LLL_Child LLL_Parent LC_BSI
              LL_LifeBenefit LL_AccBenefit LL_MedBenefit
         WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      ASSIGN LC_KtgDesc = "Error - Please define Categories first.".
      DISABLE Btn_Create WITH FRAME Dialog-Frame.
      HIDE LC_BSI LLL_Spouse LLL_Child LLL_Parent LL_LifeBenefit LL_AccBenefit
        IN FRAME Dialog-Frame.
   END.
   DISPLAY LC_KtgDesc WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Marital
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Marital Dialog-Frame
ON VALUE-CHANGED OF LC_Marital IN FRAME Dialog-Frame
DO:
   ASSIGN LC_Marital.
   IF LLL_Spouse AND LC_Marital = "M" THEN DO:
      ENABLE  LI_Spouses  LI_SAge WITH FRAME Dialog-Frame.
   END.
   ELSE DO WITH FRAME Dialog-Frame:
      ASSIGN LI_Spouses = 0
             LI_SAge = 0.
      DISABLE LI_Spouses LI_SAge.
      DISPLAY LI_Spouses LI_SAge.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_MGender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_MGender Dialog-Frame
ON VALUE-CHANGED OF LC_MGender IN FRAME Dialog-Frame
DO:
   ASSIGN LC_MGender.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_BSI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_BSI Dialog-Frame
ON LEAVE OF LD_BSI IN FRAME Dialog-Frame /* Basic SI */
DO:
   ASSIGN LD_BSI.
   IF GRPKTG.Min_BSI > 0 AND
      LD_BSI < GRPKTG.Min_BSI THEN DO:
      MESSAGE "Category Min. Sun Insured:" TRIM(STRING(GRPKTG.Min_BSI,">>>,>>>,>>9")) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   IF GRPKTG.Max_BSI > 0 AND
      LD_BSI > GRPKTG.Max_BSI THEN DO:
      MESSAGE "Category Max. Sun Insured:" TRIM(STRING(GRPKTG.Max_BSI,">>>,>>>,>>9")) SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_SCY_Salary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_SCY_Salary Dialog-Frame
ON LEAVE OF LD_SCY_Salary IN FRAME Dialog-Frame /* Salary /WWWW */
DO:
   ASSIGN LD_SCY_Salary
          LD_PCY_Salary = ROUND(LD_SCY_Salary / GROUPS.CY_Rate + .49, 0).
   DISPLAY LD_PCY_Salary WITH FRAME Dialog-Frame.
   IF LD_SCY_Salary <= 0 THEN DO:
      MESSAGE "Invalid " + LC_Salary " Salary!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_MAge
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MAge Dialog-Frame
ON LEAVE OF LI_MAge IN FRAME Dialog-Frame
DO:
   ASSIGN LI_Mage
          LI_MDOB_Year = YEAR(TODAY) - LI_Mage.
   DISPLAY LI_MDOB_Year WITH FRAME Dialog-Frame.
   IF LI_Mage < 1 OR LI_Mage > 99 THEN DO:
      MESSAGE "Invalid Age!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_MDOB_Day
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MDOB_Day Dialog-Frame
ON LEAVE OF LI_MDOB_Day IN FRAME Dialog-Frame /* D.O.B */
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_MDOB_Day < 1 OR LI_MDOB_Day > 31 THEN DO:
      MESSAGE "Invalid Day of Birth!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_MDOB_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MDOB_Month Dialog-Frame
ON LEAVE OF LI_MDOB_Month IN FRAME Dialog-Frame
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_MDOB_Month < 1 OR LI_MDOB_Month > 12 THEN DO:
      MESSAGE "Invalid Month of Birth!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_MDOB_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_MDOB_Year Dialog-Frame
ON LEAVE OF LI_MDOB_Year IN FRAME Dialog-Frame
DO:
   ASSIGN {&SELF-NAME}.
   IF LI_MDOB_Year = 0 OR LI_MDOB_Year > YEAR(GROUPS.R_Inception) THEN DO:
      MESSAGE "Invalid Year of Birth!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   IF LI_MDOB_Year < 100 THEN DO:
      LI_MDOB_Year = LI_MDOB_Year + 1900.
      DISPLAY LI_MDOB_Year WITH FRAME Dialog-Frame.
   END.
   IF GROUPS.Age_Data = "Y" THEN DO:
      ASSIGN LI_MAge = YEAR(GROUPS.R_Inception) - LI_MDOB_Year.
      DISPLAY LI_MAge WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      ASSIGN LD_Date = DATE(LI_MDOB_Month, LI_MDOB_DAY, LI_MDOB_Year) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         LI_MAge = 0.
         DISPLAY LI_MAge WITH FRAME Dialog-Frame.
         MESSAGE "Invalid Date of Birth!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN.
      END.
      RUN lib\Get-Age.p (LD_Date, GROUPS.R_Inception, GROUPS.AgeMode, OUTPUT LI_MAge).
      DISPLAY LI_MAge WITH FRAME Dialog-Frame.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LLL_Child
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LLL_Child Dialog-Frame
ON VALUE-CHANGED OF LLL_Child IN FRAME Dialog-Frame /* Children */
DO:
  {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LLL_Parent
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LLL_Parent Dialog-Frame
ON VALUE-CHANGED OF LLL_Parent IN FRAME Dialog-Frame /* Parent */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LLL_Spouse
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LLL_Spouse Dialog-Frame
ON VALUE-CHANGED OF LLL_Spouse IN FRAME Dialog-Frame /* Spouse */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_AccBenefit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_AccBenefit Dialog-Frame
ON VALUE-CHANGED OF LL_AccBenefit IN FRAME Dialog-Frame /* Accident */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_LifeBenefit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_LifeBenefit Dialog-Frame
ON VALUE-CHANGED OF LL_LifeBenefit IN FRAME Dialog-Frame /* Life */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_MedBenefit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_MedBenefit Dialog-Frame
ON VALUE-CHANGED OF LL_MedBenefit IN FRAME Dialog-Frame /* Medical */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GRPKTG.Med_Cover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GRPKTG.Med_Cover Dialog-Frame
ON VALUE-CHANGED OF GRPKTG.Med_Cover IN FRAME Dialog-Frame /* Medical */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME GROUPS.Sal_Data
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL GROUPS.Sal_Data Dialog-Frame
ON VALUE-CHANGED OF GROUPS.Sal_Data IN FRAME Dialog-Frame /* Salary Data */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-SUBGRP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-SUBGRP Dialog-Frame
ON VALUE-CHANGED OF SEL-SUBGRP IN FRAME Dialog-Frame
DO:
   ASSIGN SEL-SUBGRP
          LC_SubGroup  = SEL-SUBGRP
          i = SEL-SUBGRP:LOOKUP(LC_SubGroup)
          LC_SubGrp = LC_SubGroup + " - " +
                      (IF i = 0 
                          THEN "Error" 
                          ELSE ENTRY(i, SEL-SUBGRP:PRIVATE-DATA,"|")).
   DISPLAY LC_SubGrp WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
FIND GROUPS WHERE RECID(GROUPS) = GROUP-RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GROUPS THEN RETURN "ERROR".
RUN lib\GetCYDes.p (GROUPS.Cur_Code, no, OUTPUT LC_WORK).
 IF RETURN-VALUE = "ERROR" THEN RETURN "".
ASSIGN LC_PolCur  = ENTRY(2, LC_WORK)
       LC_Cur1    = LC_PolCur
       CRLF       = chr(13) + chr(10)
       LC_Program = GetProgram("insur\group\AddGMbr.p", GL_Develop).
IF GROUPS.Sal_Data <> "00" THEN DO:
   RUN lib\GetCYDes.p (GROUPS.Sal_Cur, no, OUTPUT LC_WORK).
    IF RETURN-VALUE = "ERROR" THEN RETURN "".
   ASSIGN LC_SalCur = ENTRY(2, LC_WORK).
END.
ELSE
   ASSIGN LC_SalCur = LC_PolCur.
FIND FIRST GRPPOL WHERE GRPPOL.Grp_SerNo = GROUPS.Grp_SerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPPOL THEN DO:
     MESSAGE "No Group Policy Record is Yet Defined!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
ASSIGN GRPPOL-REC = RECID(GRPPOL).
FIND FIRST GRPSUB WHERE GRPSUB.Grp_SerNo = GROUPS.Grp_SerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPPOL THEN DO:
     MESSAGE "No Sub-Group is Yet Defined!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
ASSIGN LC_SubGrp = LC_SubGroup + " - " + GRPSUB.SG_Desc.
FIND PERSONS WHERE PERSONS.PIN = GROUPS.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
ASSIGN LC_GROUPName = {incl\FullName.i}
       LC_SubGroup  = GRPSUB.Sub_Group
       LI_GrpSerNo  = GROUPS.Grp_SerNo
       LL_Life = CAN-FIND (FIRST GRPBNF WHERE GRPBNF.Grp_Serial =GRPPOL.Grp_Serial
                                          AND GRPBNF.Major_Benefit BEGINS "1")
       LL_Accident   = CAN-FIND (FIRST GRPBNF WHERE GRPBNF.Grp_Serial =GRPPOL.Grp_Serial
                                          AND GRPBNF.Major_Benefit BEGINS "2").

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
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BSI-Calculation Dialog-Frame 
PROCEDURE BSI-Calculation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  DEF VAR LC_CRLF AS CHAR NO-UNDO.
  ASSIGN LC_BSI = ""
         LC_CRLF = CHR(13) + CHR(10).
  IF NOT LL_Life AND
     NOT LL_Accident THEN RETURN "".

  CASE GRPKTG.BSI_Formula:
       WHEN "S" THEN
           LC_BSI = "BSI = " + STRING(GRPKTG.Max_Multiple, ">>9") + " x Annual Salary".
       WHEN "M" THEN
           LC_BSI = "BSI = Monthly Salary  x" + LC_CRLF +
                    "   Max(" + STRING(GRPKTG.Max_Multiple, ">>9") + ", (" +
                                STRING(GRPKTG.Multiple_Sal[1], ">>9")                +   " + " + 
                    (IF GRPKTG.Multiple_Sal[2] > 0
                        THEN ("(#Spouses x "  + STRING(GRPKTG.Multiple_Sal[2], ">>9")  + " ) + " + LC_CRLF)
                        ELSE ("" + LC_CRLF)) +
                    (IF GRPKTG.Multiple_Sal[3] > 0
                        THEN ("                   (#Children  x " + STRING(GRPKTG.Multiple_Sal[3], ">>9")  + " ) ) ")
                        ELSE " )" ) +
                    " )".
       WHEN "C" THEN
           LC_BSI = "BSI = " + TRIM(STRING(GRPKTG.Min_BSI, ">>>,>>>,>>>,>>9")) + 
                                   " " + LC_Cur1.
       WHEN "I" THEN
           LC_BSI = "BSI is individually defined by Insured".
  END.
  IF GRPKTG.BSI_Formula <> "C" AND
     (GRPKTG.Min_BSI > 0 OR GRPKTG.Max_BSI > 0) THEN DO:
     LC_BSI = LC_BSI + LC_CRLF + " with a ".
     IF GRPKTG.Min_BSI > 0 
        THEN LC_BSI = LC_BSI + "Minimum of " + TRIM(STRING(GRPKTG.Min_BSI, ">>>,>>>,>>>,>>9")) +
                                               "  " + LC_Cur1 +
                      (IF GRPKTG.Max_BSI > 0 THEN (LC_CRLF + "  and a ") ELSE "").
     IF GRPKTG.Max_BSI > 0 
        THEN LC_BSI = LC_BSI + "Maximum of " + TRIM(STRING(GRPKTG.Max_BSI, ">>>,>>>,>>>,>>9")) +
                                               "  " + LC_Cur1.
  END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeBSI Dialog-Frame 
PROCEDURE ComputeBSI :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   IF GROUPS.Sal_Data = "01" THEN
      ASSIGN LD_Salary = ROUND(LD_PCY_Salary / GROUPS.Nbr_AnnSal + .49, 0).
   ELSE
      ASSIGN LD_Salary = LD_PCY_Salary.

   IF GRPKTG.BSI_Formula = "S" THEN DO:
      ASSIGN LD_BSI = LD_Salary * GRPKTG.Max_Multiple.
   END.
   ELSE DO:
      ASSIGN LI_Multiples = MIN(GRPKTG.Multiple_Sal[1] + 
                                (GRPKTG.Multiple_Sal[2] * LI_Spouses) +
                                 (GRPKTG.Multiple_Sal[3] * LI_Children),
                                GRPKTG.Max_Multiple)
             LD_BSI = LD_Salary * LI_Multiples.
   END.
   IF GRPKTG.Max_BSI > 0 THEN    /* Apply Maximum if any */
      ASSIGN LD_BSI = MIN(LD_BSI, GRPKTG.Max_BSI).
   IF GRPKTG.Min_BSI > 0 THEN    /* Apply Minimum if any */
      ASSIGN LD_BSI = MAX(LD_BSI, GRPKTG.Min_BSI).
   DISPLAY LD_BSI.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateDependant Dialog-Frame 
PROCEDURE CreateDependant :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iDepNo   AS INT   NO-UNDO.
DEF INPUT PARAMETER cDepRel  AS CHAR  NO-UNDO.
DEF INPUT PARAMETER iDepAge  AS INT   NO-UNDO.
DEF VAR LD_DepDOB            AS DATE  NO-UNDO.
DEF VAR LI_DepDay            AS INT   NO-UNDO.
DEF VAR LI_DepMonth          AS INT   NO-UNDO.
DEF VAR LI_DepYear           AS INT   NO-UNDO.
DEF VAR LI_DepRel            AS INT   NO-UNDO.

DO WITH FRAME Dialog-Frame:
   CASE GROUPS.Age_Data:
        WHEN "A" THEN ASSIGN LI_DepDay = 0 LI_DepMonth = 0 LI_DepYear = 0
                             LI_DepYear = YEAR(TODAY) - iDepAge.
        WHEN "Y" THEN ASSIGN LI_DepDay = 0 LI_DepMonth = 0 
                             LI_DepYear = YEAR(TODAY) - iDepAge.
        WHEN "D" THEN ASSIGN LI_DepDay = DAY(GRPPOL.Inception)
                             LI_DepMonth = MONTH(GRPPOL.Inception)
                             LI_DepYear = YEAR(TODAY) - iDepAge.
   END CASE.
   CREATE MSMADEP.
   ASSIGN MSMADEP.Product = "_GR"
          MSMADEP.Policy_No   = GROUPS.Grp_SerNo
          MSMADEP.CertNo      = GRPMBR.Grp_CertNo
          MSMADEP.Dep_No      = iDepNo
          MSMADEP.RecType     = GRPMBR.RecType
          MSMADEP.DepName     = "||||"
          MSMADEP.DepRelation = cDepRel
          MSMADEP.Age         = iDepAge
          MSMADEP.DOB_Day     = LI_DepDay
          MSMADEP.DOB_Month   = LI_DepMonth
          MSMADEP.DOB_Year    = LI_DepYear
          MSMADEP.EntryDate   = GRPMBR.Entry_Date
          MSMADEP.StatusDate  = GRPMBR.Status_Date
          MSMADEP.Gender      = (IF cDepRel = "1" 
                                    THEN (IF LC_MGender = "M" THEN "F" ELSE "M")
                                    ELSE "M")
          LI_DepRel           = INTEGER(cDepRel) + 1
          MSMADEP.IP_Class    = GRPKTG.IP_Class[LI_DepRel]
          MSMADEP.IP_CNSS     = GRPMBR.IP_CNSS
          MSMADEP.OPCode      = (IF cDepRel = "0" THEN GRPMBR.OPCode
                                    ELSE (IF GRPKTG.Med_Cover = "B"
                                             THEN (IF GRPKTG.OP_CNSS[2] 
                                                      THEN GRPMBR.OPCode
                                                      ELSE "")
                                             ELSE ""))

          MSMADEP.OP_Cover    = (IF cDepRel = "0" THEN GRPMBR.OP_Cover
                                    ELSE (IF GRPKTG.Med_Cover = "B"
                                             THEN (IF GRPKTG.OP_CNSS[2] 
                                                      THEN (IF GRPKTG.OP_CNSS[3] THEN "0" ELSE "1")
                                                      ELSE "2")
                                             ELSE "2"))
          MSMADEP.Last_Modified = TODAY.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateMembers Dialog-Frame 
PROCEDURE CreateMembers :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_DepNo      AS INT   NO-UNDO.
DEF VAR LI_ChAge      AS INT   NO-UNDO.
DEF VAR LC_IPPlan     AS CHAR  NO-UNDO.
DEF VAR LC_OPPlan     AS CHAR  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   DO i = 1 TO LI_Members:
      ASSIGN LC_Msg1 = "Creating Member no: " + TRIM(STRING(i,">>>,>>9")) + 
                                      " of: " + TRIM(STRING(LI_Members,">>>,>>9"))
             LC_Msg2 = (IF LENGTH(LC_Msg2) < 40 THEN (LC_Msg2 + ">") ELSE ">")
             LI_Pct  = Round((i * 100 / LI_Members),0).
      RUN VALUE(LC_Program) (BUFFER GROUPS, BUFFER GRPPOL, OUTPUT MEMBER-REC).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE "An Error Occured while Creating Member:" i SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      UPDATE-MEMBER:
      DO TRANSACTION
         ON ENDKEY UNDO UPDATE-MEMBER, RETURN "ERROR"
         ON ERROR  UNDO UPDATE-MEMBER, RETURN "ERROR"
         ON STOP   UNDO UPDATE-MEMBER, RETURN "ERROR"
         ON QUIT   UNDO UPDATE-MEMBER, RETURN "ERROR":
         FIND GRPMBR WHERE RECID(GRPMBR) = MEMBER-REC EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE GRPMBR THEN DO:
            MESSAGE "Could Not Find New Member:" i "Record!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            UNDO UPDATE-MEMBER, RETURN "ERROR".
         END.
         ASSIGN LC_Msg1 = LC_Msg1 + " Cert# " + TRIM(STRING(GRPMBR.Grp_CertNo,">>>,>>9")).
         DISPLAY LC_Msg1 LC_Msg2 LI_Pct WITH FRAME Dialog-Frame.
         ASSIGN GRPMBR.Age = LI_MAge
                GRPMBR.BSI = LD_BSI
                GRPMBR.DOB_Day = LI_MDOB_Day
                GRPMBR.DOB_Month = LI_MDOB_Month 
                GRPMBR.DOB_Year = LI_MDOB_Year
                GRPMBR.Gender = LC_MGender
                GRPMBR.Grp_Ktg = GRPKTG.Grp_Ktg
                GRPMBR.Last_Modified = TODAY
                GRPMBR.Major_Bnf[1] = (GRPKTG.Bnf_Class[1] <> "")
                GRPMBR.Major_Bnf[2] = (GRPKTG.Bnf_Class[2] <> "")
                GRPMBR.Major_Bnf[3] = (GRPKTG.Bnf_Class[3] <> "")
                GRPMBR.Major_Bnf[4] = (GRPKTG.Bnf_Class[4] <> "")
                GRPMBR.Major_Bnf[5] = (GRPKTG.Bnf_Class[5] <> "")
                GRPMBR.Major_Bnf[6] = LL_MedBenefit
                GRPMBR.Major_Bnf[7] = (GRPKTG.Bnf_Class[7] <> "")
                GRPMBR.Major_Bnf[8] = (GRPKTG.Bnf_Class[8] <> "")
                GRPMBR.Major_Bnf[9] = (GRPKTG.Bnf_Class[9] <> "")
                GRPMBR.Marital = LC_Marital
                GRPMBR.Nbr_Child = LI_Children
                GRPMBR.Nbr_Other = 0
                GRPMBR.Nbr_Parent = LI_Parents
                GRPMBR.Nbr_Spouse = LI_Spouses
                GRPMBR.PCY_Salary = LD_PCY_Salary 
                GRPMBR.SCY_Salary = LD_SCY_Salary
                GRPMBR.Sub_Group  = LC_SubGroup
                GRPMBR.IP_Class = ""
                GRPMBR.IP_CNSS  = no
                GRPMBR.OPCode   = ""
                GRPMBR.OP_Cover = "2"
                LI_Work = LI_Spouses + LI_Children + LI_Parents.
         IF GRPKTG.Med_Cover <> "N" THEN DO:
            ASSIGN LC_Work   = STRING(GRPKTG.MTrfSerNo, "99")
                   LC_IPPlan = SUBSTR(LC_Work,1,1)
                   LC_OPPlan = SUBSTR(LC_Work,2,1)
                   GRPMBR.IP_Class = GRPKTG.IP_Class[1]
                   GRPMBR.IP_CNSS  = GRPKTG.IP_CNSS[1]
                   GRPMBR.OPCode   = LC_OPPlan
                   GRPMBR.OP_Cover = (IF GRPKTG.Med_Cover = "B" 
                                         THEN (IF GRPKTG.OP_CNSS[1] THEN "0" ELSE "1")
                                         ELSE "2")
                   LI_DepNo = 0.
            RUN CreateDependant (0, "0", LI_MAge).               /* Self */
            IF LI_Spouses > 0 THEN DO:
               DO j = 1 TO LI_Spouses:
                  LI_DepNo = LI_DepNo + 1.
                  RUN CreateDependant (LI_DepNo, "1", LI_SAge).  /* Spouse */
               END.
            END.
            IF LI_Children > 0 THEN DO:
               LI_ChAge = LI_CAge - 1.
               DO j = 1 TO LI_Children:
                  ASSIGN LI_DepNo = LI_DepNo + 1
                         LI_ChAge = LI_ChAge + 1.
                  RUN CreateDependant (LI_DepNo, "2", LI_ChAge).  /* Child */
               END.
            END.
            IF LI_Parents > 0 THEN DO:
               DO j = 1 TO LI_Parents:
                  LI_DepNo = LI_DepNo + 1.
                  RUN CreateDependant (LI_DepNo, "3", LI_PAge).  /* Parent */
               END.
            END.
         END.
      END.
   END.
   MESSAGE TRIM(STRING(LI_Members,">>>,>>9")) "Members were Created." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   HIDE LC_Msg1 LC_Msg2 LI_Pct IN FRAME Dialog-Frame.   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY SEL-SUBGRP LI_Members LC_KtgDesc LC_SubGrp LC_Marital LC_MGender 
          LI_MDOB_Day LI_MDOB_Month LI_MDOB_Year LI_MAge LD_SCY_Salary 
          LD_PCY_Salary LD_BSI LI_Spouses LI_SAge LI_Children LI_CAge LI_Parents 
          LI_PAge LC_GroupName LC_BSI LL_LifeBenefit LL_AccBenefit LL_MedBenefit 
          LLL_Spouse LLL_Child LLL_Parent 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE GROUPS THEN 
    DISPLAY GROUPS.Group_ID GROUPS.R_Inception GROUPS.Age_Data GROUPS.Sal_Data 
          GROUPS.R_Expiry 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE GRPKTG THEN 
    DISPLAY GRPKTG.BSI_Formula GRPKTG.Med_Cover 
      WITH FRAME Dialog-Frame.
  ENABLE KTG-BRW SEL-SUBGRP LI_Members LC_Marital LC_MGender Btn_Create 
         GROUPS.Age_Data GROUPS.Sal_Data LC_BSI GRPKTG.BSI_Formula 
         LL_LifeBenefit LL_AccBenefit LL_MedBenefit GRPKTG.Med_Cover LLL_Spouse 
         LLL_Child LLL_Parent Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadFile Dialog-Frame 
PROCEDURE LoadFile :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   MESSAGE "Feature is Not Yet Available!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Dialog-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   ASSIGN LD_SCY_Salary:LABEL = "Salary/ " + LC_SalCur
          LD_PCY_Salary:LABEL = "in/ " + LC_PolCur
          LC_Work = ""
          SEL-SUBGRP:PRIVATE-DATA = "".
   FOR EACH GRPSUB WHERE GRPSUB.Grp_SerNo = GROUPS.Grp_SerNo NO-LOCK:
       ASSIGN LC_Work = LC_Work + "," + GRPSUB.Sub_Group
              SEL-SUBGRP:PRIVATE-DATA = SEL-SUBGRP:PRIVATE-DATA + "|" + GRPSUB.SG_Desc.
   END.
   ASSIGN SEL-SUBGRP:LIST-ITEMS   = SUBSTR(LC_Work,2)
          SEL-SUBGRP:PRIVATE-DATA = SUBSTR(SEL-SUBGRP:PRIVATE-DATA,2)
          SEL-SUBGRP = ENTRY(2,LC_Work)
          LC_SubGrp = LC_SubGroup + " - " + ENTRY(1,SEL-SUBGRP:PRIVATE-DATA).

   DISPLAY SEL-SUBGRP LC_SubGrp.
   IF GROUPS.Sal_Data = "00" THEN DO:
      ASSIGN LC_Salary = ""
             LD_SCY_Salary = 0
             LD_PCY_Salary  = 0.
      DISPLAY LD_SCY_Salary LD_PCY_Salary.
      DISABLE LD_SCY_Salary LD_PCY_Salary.
   END.
   ELSE DO:
      ASSIGN LC_Salary = (IF GROUPS.Sal_Data = "01" THEN "Yearly" ELSE "Monthly").
      DISPLAY LC_Salary.
      ENABLE  LD_SCY_Salary.
   END.
   CASE GROUPS.Age_Data:
        WHEN "A" THEN DO:
             ASSIGN LI_MDOB_Day:SCREEN-VALUE = ""
                    LI_MDOB_Month:SCREEN-VALUE = ""
                    LI_MDOB_Year:SCREEN-VALUE = "".
             DISABLE LI_MDOB_Day LI_MDOB_Month LI_MDOB_Year.
             ENABLE  LI_MAge.
         END.
        WHEN "Y" THEN DO:
             ASSIGN LI_MDOB_Day:SCREEN-VALUE = ""
                    LI_MDOB_Month:SCREEN-VALUE = "".
             DISABLE LI_MDOB_Day LI_MDOB_Month LI_MAge.
             ENABLE  LI_MDOB_Year.
         END.
        WHEN "D" THEN DO:
             DISABLE LI_MAge.
             ENABLE  LI_MDOB_Day LI_MDOB_Month LI_MDOB_Year.
         END.
   END CASE.
   APPLY "VALUE-CHANGED" TO KTG-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate Dialog-Frame 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Warn   AS CHAR  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN {&LIST-2}
          LC_Work = ""
          LC_Warn = "".
   IF LI_Members <= 0 THEN 
      LC_Work = LC_Work + CRLF + "- Invalid #Members!".
   IF GROUPS.Age_Data = "Y" THEN DO:
      ASSIGN LI_MAge = YEAR(GROUPS.R_Inception) - LI_MDOB_Year
             LI_MAge = MINIMUM(LI_Mage, 99).
      DISPLAY LI_MAge 
              WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      IF GROUPS.Age_Data = "D" THEN DO:
         ASSIGN LD_Date = DATE(LI_MDOB_Month, LI_MDOB_DAY, LI_MDOB_Year) NO-ERROR.
         IF ERROR-STATUS:ERROR THEN DO:
            ASSIGN LC_Work = LC_Work + CRLF + "- Invalid Date of Birth!"
                   LI_MAge = 0.
         END.
         ELSE DO:
            RUN lib\Get-Age.p (LD_Date, GROUPS.R_Inception, GROUPS.AgeMode, OUTPUT LI_MAge).
            LI_MAge = MINIMUM(LI_Mage, 99).
         END.
         DISPLAY LI_MAge WITH FRAME Dialog-Frame.
      END.
   END.
   IF LI_Mage < 1 OR LI_Mage >= 99 THEN 
      LC_Work = LC_Work + CRLF + "- Invalid Age!".
   IF GROUPS.Sal_Data <> "00" THEN DO:
      ASSIGN LD_PCY_Salary = ROUND(LD_SCY_Salary / GROUPS.CY_Rate + .49, 0).
      DISPLAY LD_PCY_Salary WITH FRAME Dialog-Frame.
      IF LD_SCY_Salary <= 0 THEN DO:
         LC_Work = LC_Work + CRLF + "Invalid " + LC_Salary + " Salary!".
      END.
   END.
   IF LI_Spouses > 0 THEN DO:
      IF LI_SAge = 0 THEN
         LC_Work = LC_Work + CRLF + "- Invalid Spouses Age!".
      ELSE
         IF LI_SAge < {&MARRIAGE-AT} THEN
            LC_Warn = LC_Warn + CRLF + "- Spouses Age could be Wrong!".
   END.
   IF LI_Children > 0 THEN DO:
      IF LI_CAge = 0 THEN
         LC_Work = LC_Work + CRLF + "- Invalid Children Age!".
      ELSE
         IF LI_CAge > (LI_MAge - {&MARRIAGE-AT}) THEN
            LC_Warn = LC_Warn + CRLF + "- Children Age could be Wrong!".
   END.
   IF LI_Parents > 0 THEN DO:
      IF LI_PAge = 0 THEN
         LC_Work = LC_Work + CRLF + "- Invalid Parent Age!".
      ELSE
         IF LI_PAge < (LI_MAge + {&MARRIAGE-AT}) THEN
            LC_Warn = LC_Warn + CRLF + "- Parent Age could be Wrong!".
   END.

   IF (LL_Life OR LL_Accident) THEN DO:
      IF LD_BSI <= 0 THEN
         LC_Work = LC_Work + CRLF + "- Invalid Basic Sum Insured!".
      IF GRPKTG.Min_BSI > 0 AND
         LD_BSI < GRPKTG.Min_BSI THEN
         LC_Work = LC_Work + CRLF + "- Basic Sum Insured < Minimum SI!".
      IF GRPKTG.Max_BSI > 0 AND
         LD_BSI > GRPKTG.Max_BSI THEN
         LC_Work = LC_Work + CRLF + "- Basic Sum Insured > Maximum SI!".
   END.
   IF LC_Work <> "" THEN DO:
      MESSAGE "Errors were found, Please Correct then Retry:" SKIP
              LC_Work SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LC_Warn <> "" THEN DO:
      MESSAGE "Warning!" SKIP
              LC_Warn SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
   
   ASSIGN LL_Work = no
          LC_Work = "".
   IF LI_Children > 1 THEN DO:
      LC_Work = "Note: Children Ages will be distanced by 1 year." + CRLF.
   END.
   MESSAGE "Sure you want to Create" TRIM(STRING(LI_Members,">>>,>>9")) "Members" SKIP
           "with the Defined Data?" SKIP(1)
           LC_Work
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


