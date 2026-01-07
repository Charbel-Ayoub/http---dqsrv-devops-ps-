&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\re\QX1Temp.w
  Description: Update Yearly QX Rates 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
&SCOPED-DEFINE COL-BGCOLOR     14

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT PARAMETER PC_Action AS CHAR NO-UNDO.
DEF PARAMETER BUFFER QXTABLE FOR QXTABLE.
&ELSE
DEF VAR PC_Action AS CHAR INIT "View" NO-UNDO.
FIND FIRST QXTABLE /* WHERE QXTABLE.QXCode = "1"
               AND QXTABLE.QXTable = "T01" */ NO-LOCK NO-ERROR.
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR i            AS INT    NO-UNDO.
DEF VAR j            AS INT    NO-UNDO.
DEF VAR LI_Work      AS INT    NO-UNDO.
DEF VAR LL_Work      AS LOG    NO-UNDO.
DEF VAR LC_Rates     AS CHAR   NO-UNDO.
DEF VAR LC_Errors    AS CHAR   NO-UNDO.
DEF VAR PC_Rates     AS CHAR   NO-UNDO.
DEF VAR LL_Update    AS LOG    NO-UNDO.
DEF VAR LC_Family    AS CHAR   NO-UNDO.

DEF NEW SHARED TEMP-TABLE   QXTEMP  NO-UNDO 
    FIELD QxAge AS INT LABEL "Age" FORMAT ">>9"
    FIELD R     AS DEC LABEL "yr"  FORMAT ">>>>>9.999" EXTENT 80
    INDEX QXTEMP IS UNIQUE PRIMARY QxAge.

DEF TEMP-TABLE T-QXRATES NO-UNDO LIKE QXRATES.

DEF STREAM D-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME QX-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES QXTEMP

/* Definitions for BROWSE QX-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-QX-BRW QXTEMP.QxAge QXTEMP.R[1] QXTEMP.R[2] QXTEMP.R[3] QXTEMP.R[4] QXTEMP.R[5] QXTEMP.R[6] QXTEMP.R[7] QXTEMP.R[8] QXTEMP.R[9] QXTEMP.R[10] QXTEMP.R[11] QXTEMP.R[12] QXTEMP.R[13] QXTEMP.R[14] QXTEMP.R[15] QXTEMP.R[16] QXTEMP.R[17] QXTEMP.R[18] QXTEMP.R[19] QXTEMP.R[20] QXTEMP.R[21] QXTEMP.R[22] QXTEMP.R[23] QXTEMP.R[24] QXTEMP.R[25] QXTEMP.R[26] QXTEMP.R[27] QXTEMP.R[28] QXTEMP.R[29] QXTEMP.R[30] QXTEMP.R[31] QXTEMP.R[32] QXTEMP.R[33] QXTEMP.R[34] QXTEMP.R[35] QXTEMP.R[36] QXTEMP.R[37] QXTEMP.R[38] QXTEMP.R[39] QXTEMP.R[40] QXTEMP.R[41] QXTEMP.R[42] QXTEMP.R[43] QXTEMP.R[44] QXTEMP.R[45] QXTEMP.R[46] QXTEMP.R[47] QXTEMP.R[48] QXTEMP.R[49] QXTEMP.R[50] QXTEMP.R[51] QXTEMP.R[52] QXTEMP.R[53] QXTEMP.R[54] QXTEMP.R[55] QXTEMP.R[56] QXTEMP.R[57] QXTEMP.R[58] QXTEMP.R[59] QXTEMP.R[60] QXTEMP.R[61] QXTEMP.R[62] QXTEMP.R[63] QXTEMP.R[64] QXTEMP.R[65] QXTEMP.R[66] QXTEMP.R[67] QXTEMP.R[68] QXTEMP.R[69] QXTEMP.R[70] QXTEMP.R[71] QXTEMP.R[72] QXTEMP.R[73] QXTEMP.R[74] QXTEMP.R[75] QXTEMP.R[76] QXTEMP.R[77] QXTEMP.R[78] QXTEMP.R[79] QXTEMP.R[80]   
&Scoped-define ENABLED-FIELDS-IN-QUERY-QX-BRW QXTEMP.R[1] ~
QXTEMP.R[2] ~
QXTEMP.R[3] ~
QXTEMP.R[4] ~
QXTEMP.R[5] ~
QXTEMP.R[6] ~
QXTEMP.R[7] ~
QXTEMP.R[8] ~
QXTEMP.R[9] ~
QXTEMP.R[10] ~
QXTEMP.R[11] ~
QXTEMP.R[12] ~
QXTEMP.R[13] ~
QXTEMP.R[14] ~
QXTEMP.R[15] ~
QXTEMP.R[16] ~
QXTEMP.R[17] ~
QXTEMP.R[18] ~
QXTEMP.R[19] ~
QXTEMP.R[20] ~
QXTEMP.R[21] ~
QXTEMP.R[22] ~
QXTEMP.R[23] ~
QXTEMP.R[24] ~
QXTEMP.R[25] ~
QXTEMP.R[26] ~
QXTEMP.R[27] ~
QXTEMP.R[28] ~
QXTEMP.R[29] ~
QXTEMP.R[30] ~
QXTEMP.R[31] ~
QXTEMP.R[32] ~
QXTEMP.R[33] ~
QXTEMP.R[34] ~
QXTEMP.R[35] ~
QXTEMP.R[36] ~
QXTEMP.R[37] ~
QXTEMP.R[38] ~
QXTEMP.R[39] ~
QXTEMP.R[40] ~
QXTEMP.R[41] ~
QXTEMP.R[42] ~
QXTEMP.R[43] ~
QXTEMP.R[44] ~
QXTEMP.R[45] ~
QXTEMP.R[46] ~
QXTEMP.R[47] ~
QXTEMP.R[48] ~
QXTEMP.R[49] ~
QXTEMP.R[50] ~
QXTEMP.R[51] ~
QXTEMP.R[52] ~
QXTEMP.R[53] ~
QXTEMP.R[54] ~
QXTEMP.R[55] ~
QXTEMP.R[56] ~
QXTEMP.R[57] ~
QXTEMP.R[58] ~
QXTEMP.R[59] ~
QXTEMP.R[60] ~
QXTEMP.R[61] ~
QXTEMP.R[62] ~
QXTEMP.R[63] ~
QXTEMP.R[64] ~
QXTEMP.R[65] ~
QXTEMP.R[66] ~
QXTEMP.R[67] ~
QXTEMP.R[68] ~
QXTEMP.R[69] ~
QXTEMP.R[70] ~
QXTEMP.R[71] ~
QXTEMP.R[72] ~
QXTEMP.R[73] ~
QXTEMP.R[74] ~
QXTEMP.R[75] ~
QXTEMP.R[76] ~
QXTEMP.R[77] ~
QXTEMP.R[78] ~
QXTEMP.R[79] ~
QXTEMP.R[80]   
&Scoped-define ENABLED-TABLES-IN-QUERY-QX-BRW QXTEMP
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-QX-BRW QXTEMP
&Scoped-define SELF-NAME QX-BRW
&Scoped-define QUERY-STRING-QX-BRW FOR EACH QXTEMP NO-LOCK
&Scoped-define OPEN-QUERY-QX-BRW OPEN QUERY {&SELF-NAME} FOR EACH QXTEMP NO-LOCK.
&Scoped-define TABLES-IN-QUERY-QX-BRW QXTEMP
&Scoped-define FIRST-TABLE-IN-QUERY-QX-BRW QXTEMP


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS QXTABLE.QXGender 
&Scoped-define ENABLED-TABLES QXTABLE
&Scoped-define FIRST-ENABLED-TABLE QXTABLE
&Scoped-Define ENABLED-OBJECTS QX-BRW Btn_Cancel LC_Gender RB_Delimiter ~
Btn_SumpRates Btn_LoadRates Btn_Print Btn_Compute Btn_Undo Btn_Save 
&Scoped-Define DISPLAYED-FIELDS QXTABLE.QXTable QXTABLE.QXGender ~
QXTABLE.QXFemaleAge QXTABLE.QXTblDesc QXTABLE.QXFemaleLoading ~
QXTABLE.QXMinAge QXTABLE.QXPeriod 
&Scoped-define DISPLAYED-TABLES QXTABLE
&Scoped-define FIRST-DISPLAYED-TABLE QXTABLE
&Scoped-Define DISPLAYED-OBJECTS LC_Gender RB_Delimiter 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done" 
     SIZE 5.6 BY 1.24 TOOLTIP "Exit Process"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Compute 
     IMAGE-UP FILE "icons\calc-u":U
     IMAGE-DOWN FILE "icons\calc-d":U
     IMAGE-INSENSITIVE FILE "icons\calc-i":U
     LABEL "Compute Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Compute Rates of a Term Age Column".

DEFINE BUTTON Btn_LoadRates 
     IMAGE-UP FILE "icons\import-u":U
     IMAGE-DOWN FILE "icons\import-d":U
     IMAGE-INSENSITIVE FILE "icons\import-i":U
     LABEL "Load Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Load Rates from a Text File".

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print-u":U
     IMAGE-DOWN FILE "icons\print-d":U
     IMAGE-INSENSITIVE FILE "icons\print-i":U
     LABEL "Print Rates" 
     SIZE 7.2 BY 1.62 TOOLTIP "Print Rates".

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "icons\save-u95":U
     LABEL "Save" 
     SIZE 7.2 BY 1.62 TOOLTIP "Save Rates"
     BGCOLOR 8 .

DEFINE BUTTON Btn_SumpRates 
     IMAGE-UP FILE "icons\export-u":U
     IMAGE-DOWN FILE "icons\export-d":U
     IMAGE-INSENSITIVE FILE "icons\export-i":U
     LABEL "Dump Rates..." 
     SIZE 7.2 BY 1.62 TOOLTIP "Dump Rates to a Text File".

DEFINE BUTTON Btn_Undo 
     IMAGE-UP FILE "icons\cross":U
     LABEL "Undo Changes" 
     SIZE 7 BY 1.62 TOOLTIP "Undo Changes and Reset Table".

DEFINE VARIABLE LC_Gender AS CHARACTER INITIAL "M" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Male", "M",
"Female", "F"
     SIZE 11.8 BY 1.91 TOOLTIP "Select Table to Update"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_Delimiter AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "TAB Seperated", 1,
"Comma Seperated", 2,
"Blank Separated", 3
     SIZE 21.2 BY 2.95 NO-UNDO.

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 143.2 BY 2.71.

DEFINE RECTANGLE RECT-21
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.4 BY 2.48.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.6 BY 3.71.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 23.6 BY 3.71.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY QX-BRW FOR 
      QXTEMP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE QX-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS QX-BRW MAIN-FRAME _FREEFORM
  QUERY QX-BRW DISPLAY
      QXTEMP.QxAge FORMAT ">9":U
      QXTEMP.R[1] 
      QXTEMP.R[2] 
      QXTEMP.R[3] 
      QXTEMP.R[4] 
      QXTEMP.R[5] 
      QXTEMP.R[6] 
      QXTEMP.R[7] 
      QXTEMP.R[8] 
      QXTEMP.R[9] 
      QXTEMP.R[10] 
      QXTEMP.R[11] 
      QXTEMP.R[12] 
      QXTEMP.R[13] 
      QXTEMP.R[14] 
      QXTEMP.R[15] 
      QXTEMP.R[16] 
      QXTEMP.R[17] 
      QXTEMP.R[18] 
      QXTEMP.R[19] 
      QXTEMP.R[20] 
      QXTEMP.R[21] 
      QXTEMP.R[22] 
      QXTEMP.R[23] 
      QXTEMP.R[24] 
      QXTEMP.R[25] 
      QXTEMP.R[26] 
      QXTEMP.R[27] 
      QXTEMP.R[28] 
      QXTEMP.R[29] 
      QXTEMP.R[30] 
      QXTEMP.R[31] 
      QXTEMP.R[32] 
      QXTEMP.R[33] 
      QXTEMP.R[34] 
      QXTEMP.R[35] 
      QXTEMP.R[36] 
      QXTEMP.R[37] 
      QXTEMP.R[38] 
      QXTEMP.R[39] 
      QXTEMP.R[40] 
      QXTEMP.R[41] 
      QXTEMP.R[42] 
      QXTEMP.R[43] 
      QXTEMP.R[44] 
      QXTEMP.R[45] 
      QXTEMP.R[46] 
      QXTEMP.R[47] 
      QXTEMP.R[48] 
      QXTEMP.R[49] 
      QXTEMP.R[50] 
      QXTEMP.R[51] 
      QXTEMP.R[52] 
      QXTEMP.R[53] 
      QXTEMP.R[54] 
      QXTEMP.R[55] 
      QXTEMP.R[56] 
      QXTEMP.R[57] 
      QXTEMP.R[58] 
      QXTEMP.R[59] 
      QXTEMP.R[60] 
      QXTEMP.R[61] 
      QXTEMP.R[62] 
      QXTEMP.R[63] 
      QXTEMP.R[64] 
      QXTEMP.R[65] 
      QXTEMP.R[66] 
      QXTEMP.R[67] 
      QXTEMP.R[68] 
      QXTEMP.R[69] 
      QXTEMP.R[70] 
      QXTEMP.R[71] 
      QXTEMP.R[72] 
      QXTEMP.R[73] 
      QXTEMP.R[74] 
      QXTEMP.R[75] 
      QXTEMP.R[76] 
      QXTEMP.R[77] 
      QXTEMP.R[78] 
      QXTEMP.R[79] 
      QXTEMP.R[80] 
  ENABLE
      QXTEMP.R[1]
      QXTEMP.R[2]
      QXTEMP.R[3]
      QXTEMP.R[4]
      QXTEMP.R[5]
      QXTEMP.R[6]
      QXTEMP.R[7]
      QXTEMP.R[8]
      QXTEMP.R[9]
      QXTEMP.R[10]
      QXTEMP.R[11]
      QXTEMP.R[12]
      QXTEMP.R[13]
      QXTEMP.R[14]
      QXTEMP.R[15]
      QXTEMP.R[16]
      QXTEMP.R[17]
      QXTEMP.R[18]
      QXTEMP.R[19]
      QXTEMP.R[20]
      QXTEMP.R[21]
      QXTEMP.R[22]
      QXTEMP.R[23]
      QXTEMP.R[24]
      QXTEMP.R[25]
      QXTEMP.R[26]
      QXTEMP.R[27]
      QXTEMP.R[28]
      QXTEMP.R[29]
      QXTEMP.R[30]
      QXTEMP.R[31]
      QXTEMP.R[32]
      QXTEMP.R[33]
      QXTEMP.R[34]
      QXTEMP.R[35]
      QXTEMP.R[36]
      QXTEMP.R[37]
      QXTEMP.R[38]
      QXTEMP.R[39]
      QXTEMP.R[40]
      QXTEMP.R[41]
      QXTEMP.R[42]
      QXTEMP.R[43]
      QXTEMP.R[44]
      QXTEMP.R[45]
      QXTEMP.R[46]
      QXTEMP.R[47]
      QXTEMP.R[48]
      QXTEMP.R[49]
      QXTEMP.R[50]
      QXTEMP.R[51]
      QXTEMP.R[52]
      QXTEMP.R[53]
      QXTEMP.R[54]
      QXTEMP.R[55]
      QXTEMP.R[56]
      QXTEMP.R[57]
      QXTEMP.R[58]
      QXTEMP.R[59]
      QXTEMP.R[60]
      QXTEMP.R[61]
      QXTEMP.R[62]
      QXTEMP.R[63]
      QXTEMP.R[64]
      QXTEMP.R[65]
      QXTEMP.R[66]
      QXTEMP.R[67]
      QXTEMP.R[68]
      QXTEMP.R[69]
      QXTEMP.R[70]
      QXTEMP.R[71]
      QXTEMP.R[72]
      QXTEMP.R[73]
      QXTEMP.R[74]
      QXTEMP.R[75]
      QXTEMP.R[76]
      QXTEMP.R[77]
      QXTEMP.R[78]
      QXTEMP.R[79]
      QXTEMP.R[80]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 119.2 BY 18.91
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     QXTABLE.QXTable AT ROW 1.43 COL 7.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 18.8 BY 1.05
          BGCOLOR 14 FGCOLOR 1 FONT 8
     QXTABLE.QXGender AT ROW 1.43 COL 98 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Same for Both", "1":U,
"Seperate Tables", "2":U
          SIZE 20 BY 2.19 TOOLTIP "Gender Option"
          FGCOLOR 4 
     QXTABLE.QXFemaleAge AT ROW 1.43 COL 129 COLON-ALIGNED
          LABEL "Female Age" FORMAT "->9 years"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05 TOOLTIP "Female Age Adjustment"
          BGCOLOR 1 FGCOLOR 15 FONT 8
     QXTABLE.QXTblDesc AT ROW 1.48 COL 27 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 67 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     QXTABLE.QXFemaleLoading AT ROW 2.52 COL 129 COLON-ALIGNED
          LABEL "x Loading"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05 TOOLTIP "Female Rate Loading"
          BGCOLOR 1 FGCOLOR 15 FONT 8
     QXTABLE.QXMinAge AT ROW 2.62 COL 58.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 1 FGCOLOR 15 FONT 8
     QXTABLE.QXPeriod AT ROW 2.62 COL 81 COLON-ALIGNED
          LABEL "Maximum Age" FORMAT ">9 years"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 1 FGCOLOR 15 FONT 8
     QX-BRW AT ROW 4.24 COL 1.6
     Btn_Cancel AT ROW 4.24 COL 139.4
     LC_Gender AT ROW 4.62 COL 122.8 NO-LABEL
     QXTABLE.QXTPD AT ROW 6.95 COL 122.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Own Occupation", "O":U,
"Any Occupation", "A":U,
"Own or Similar", "S":U
          SIZE 20.2 BY 3.24 TOOLTIP "TPD Cover"
          FGCOLOR 4 FONT 4
     RB_Delimiter AT ROW 16.33 COL 123 NO-LABEL
     Btn_SumpRates AT ROW 19.52 COL 122.4
     Btn_LoadRates AT ROW 19.52 COL 129.8
     Btn_Print AT ROW 19.52 COL 137
     Btn_Compute AT ROW 21.29 COL 122.4
     Btn_Undo AT ROW 21.29 COL 129.8
     Btn_Save AT ROW 21.29 COL 137
     RECT-20 AT ROW 1.14 COL 1.8
     RECT-21 AT ROW 4.24 COL 121.4
     RECT-23 AT ROW 15.76 COL 121.6
     RECT-22 AT ROW 19.38 COL 121.6
     " Import Using" VIEW-AS TEXT
          SIZE 13.2 BY .62 AT ROW 15.48 COL 122.6
          FONT 4
     " Select Table" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 3.95 COL 122.2
     SPACE(9.40) SKIP(18.94)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Age Related Table".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB QX-BRW QXPeriod MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       QX-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN QXTABLE.QXFemaleAge IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN QXTABLE.QXFemaleLoading IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN QXTABLE.QXMinAge IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN QXTABLE.QXPeriod IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN QXTABLE.QXTable IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN QXTABLE.QXTblDesc IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET QXTABLE.QXTPD IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       QXTABLE.QXTPD:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-21 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE QX-BRW
/* Query rebuild information for BROWSE QX-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH QXTEMP NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE QX-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Age Related Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON ENDKEY OF FRAME MAIN-FRAME /* Age Related Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Age Related Table */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Update THEN DO:
      LL_Work = yes.
      MESSAGE "Would you like to Commit Changes before Leaving?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm"
       UPDATE LL_Work.
      IF LL_Work THEN DO:
         RUN SaveRates.
         IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      END.
   END.
   APPLY "GO" TO FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Compute
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Compute MAIN-FRAME
ON CHOOSE OF Btn_Compute IN FRAME MAIN-FRAME /* Compute Rates... */
DO:
   RUN insur\re\QxCalc2.w (QXTABLE.QXCode, QXTABLE.QXTable, QXTABLE.QXMinAge).
   QX-BRW:REFRESH().
   LL_Update = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_LoadRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_LoadRates MAIN-FRAME
ON CHOOSE OF Btn_LoadRates IN FRAME MAIN-FRAME /* Load Rates... */
DO:
   RUN LoadRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print Rates */
DO:
   RUN PrintRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save MAIN-FRAME
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveRates.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   MESSAGE "Rates were Saved."
         VIEW-AS ALERT-BOX INFORMATION.
   QX-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_SumpRates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SumpRates MAIN-FRAME
ON CHOOSE OF Btn_SumpRates IN FRAME MAIN-FRAME /* Dump Rates... */
DO:
   RUN DumpRates.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Undo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Undo MAIN-FRAME
ON CHOOSE OF Btn_Undo IN FRAME MAIN-FRAME /* Undo Changes */
DO:
   ASSIGN LL_Work = no.
   MESSAGE "All Changes made so far will be Lost" SKIP(1)
           "Sure you want to Undo All Changes?"
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH T-QXRATES:
       DELETE T-QXRATES.
   END.
   FOR EACH QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QxCode
                      AND QXRATES.QX_Table  = QXTABLE.QxTable
                      AND QXRATES.QX_Gender = LC_Gender NO-LOCK:
       CREATE T-QXRATES.
       BUFFER-COPY QXRATES
                TO T-QXRATES.
   END.
   SESSION:SET-WAIT-STATE("").
   ASSIGN LL_Update = no.
   RUN CreateTable ("Undo").
   QX-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Gender MAIN-FRAME
ON VALUE-CHANGED OF LC_Gender IN FRAME MAIN-FRAME
DO:
   IF LL_Update THEN DO:
      LL_Work = yes.
      MESSAGE "Would you like to Commit Changes to" 
              (IF LC_Gender = "F" THEN "Female" ELSE "Male") "Table?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm"
       UPDATE LL_Work.
      IF LL_Work THEN DO:
         RUN SaveRates.
         IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
      END.
   END.

   ASSIGN {&SELF-NAME}.
   RUN CreateTable ("Update").

   /*
   FIND QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QxCode
                  AND QXRATES.QX_Table  = QXTABLE.QxTable
                  AND QXRATES.QX_Gender = LC_Gender 
                  AND QXRATES.QX_Age    = 0 NO-LOCK NO-ERROR.
   IF NOT AVAILABLE QXRATES THEN DO:
      MESSAGE "Could not Find Table:" 
              QXTABLE.QxCode + "/" + QXTABLE.QxTable + ":" + LC_Gender
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN PC_Rates = QXRATES.QX_Rates
          LC_Rates = QXRATES.QX_Rates.
   RUN CreateTable ("Update").
   */
   QX-BRW:REFRESH().
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXGender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXGender MAIN-FRAME
ON VALUE-CHANGED OF QXTABLE.QXGender IN FRAME MAIN-FRAME /* Gender */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME QXTABLE.QXTPD
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL QXTABLE.QXTPD MAIN-FRAME
ON VALUE-CHANGED OF QXTABLE.QXTPD IN FRAME MAIN-FRAME /* TPD Options */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME QX-BRW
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
   RUN enable_UI.
   RUN SetFrame.
   IF RETURN-VALUE = "ERROR" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTable MAIN-FRAME 
PROCEDURE CreateTable :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER P_Mode AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   IF P_Mode = "New" THEN DO:
      FOR EACH QXTEMP:
          DELETE QXTEMP.
      END.
   END.

   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH T-QXRATES WHERE T-QXRATES.QX_Code   = QXTABLE.QxCode
                        AND T-QXRATES.QX_Table  = QXTABLE.QxTable
                        AND T-QXRATES.QX_Gender = LC_Gender NO-LOCK:

       IF P_Mode = "New" THEN DO:
          CREATE QXTEMP.
          ASSIGN QXTEMP.QxAge = T-QXRATES.QX_Age.
       END.
       ELSE DO:
          FIND QXTEMP WHERE QXTEMP.QxAge = T-QXRATES.QX_Age NO-ERROR.
       END.
       DO j = 1 TO QXTABLE.QXPeriod:
          ASSIGN QXTEMP.R[j]  = DECIMAL(ENTRY(j, T-QXRATES.QX_Rates)).
       END.
   END.
   SESSION:SET-WAIT-STATE("").
   LL_Update = no.
END.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpRates MAIN-FRAME 
PROCEDURE DumpRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_File      AS CHAR   NO-UNDO.
DEF VAR LD_Rate      AS DEC    NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_File = CAPS("QX" + QXTABLE.QxCode + "-" + QXTABLE.QxTable + LC_Gender +
                    ".TXT").
   SYSTEM-DIALOG GET-FILE LC_File
             ASK-OVERWRITE SAVE-AS
           TITLE "Choose File where to Dump Rates ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   RUN SaveRates.
   SESSION:SET-WAIT-STATE("GENERAL").
   OUTPUT STREAM D-STREAM TO VALUE(LC_File) NO-ECHO NO-CONVERT NO-MAP.
   FOR EACH QXTEMP NO-LOCK:
       EXPORT STREAM D-STREAM QXTEMP.
       /*
       PUT STREAM D-STREAM UNFORMATTED QXTEMP.QxAge FORMAT ">>9".
       DO i = 1 TO 80:
          PUT STREAM D-STREAM UNFORMATTED QXTEMP.r[i] FORMAT ">>9.999".
       END.
       PUT STREAM D-STREAM UNFORMATTED SKIP. */
   END.
   OUTPUT STREAM D-STREAM CLOSE.   
   SESSION:SET-WAIT-STATE("").

   MESSAGE "Rates were Dumped to File:" LC_File
         VIEW-AS ALERT-BOX INFORMATION.
END.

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
  DISPLAY LC_Gender RB_Delimiter 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE QXTABLE THEN 
    DISPLAY QXTABLE.QXTable QXTABLE.QXGender QXTABLE.QXFemaleAge QXTABLE.QXTblDesc 
          QXTABLE.QXFemaleLoading QXTABLE.QXMinAge QXTABLE.QXPeriod 
      WITH FRAME MAIN-FRAME.
  ENABLE QXTABLE.QXGender QX-BRW Btn_Cancel LC_Gender RB_Delimiter 
         Btn_SumpRates Btn_LoadRates Btn_Print Btn_Compute Btn_Undo Btn_Save 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadRates MAIN-FRAME 
PROCEDURE LoadRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_File      AS CHAR   NO-UNDO.
DEF VAR LI_Age       AS INT    NO-UNDO.
DEF VAR LD_Rate      AS DEC    NO-UNDO.
DEF VAR LC_Line      AS CHAR   NO-UNDO.
DEF VAR j            AS INT    NO-UNDO.
DEF VAR cDelim       AS CHAR   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN RB_Delimiter
          LC_File = CAPS("QX" + QXTABLE.QxCode + "-" + QXTABLE.QxTable + LC_Gender +
                    ".TXT")
          cDelim = (IF RB_Delimiter = 1 THEN chr(9)
                       ELSE (IF RB_Delimiter = 2 THEN "," ELSE " ")).
   SYSTEM-DIALOG GET-FILE LC_File
           TITLE "Choose Rates File to load ..."
             USE-FILENAME
         FILTERS "Text Files (*.TXT)"   "*.TXT"
      MUST-EXIST
          UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   INPUT STREAM D-STREAM FROM VALUE(LC_File).
   SESSION:SET-WAIT-STATE("GENERAL").
   REPEAT
      ON ERROR  UNDO, LEAVE
      ON ENDKEY UNDO, LEAVE 
     WITH FRAME MAIN-FRAME:
      IMPORT STREAM D-STREAM UNFORMATTED LC_Line.
      ASSIGN LC_Line = TRIM(LC_Line)
             LI_Work = INTEGER(ENTRY(1, LC_Line, cDelim)).
      IF LI_Work < 1 OR LI_Work > QXTABLE.QXPeriod THEN NEXT.
      FIND QXTEMP WHERE QXTEMP.QxAge = LI_Work NO-ERROR.
      IF NOT AVAILABLE QXTEMP THEN DO:
         CREATE QXTEMP.
         ASSIGN QXTEMP.QxAge = LI_Work
                QXTEMP.R     = 0.
      END.
      j = NUM-ENTRIES(LC_Line, cDelim).
      DO i = 2 TO j:
         ASSIGN QXTEMP.R[i - 1] = DECIMAL(ENTRY(i,LC_LINE, cDelim)).
      END.
   END.
   INPUT STREAM D-STREAM CLOSE.
   SESSION:SET-WAIT-STATE("").
   QX-BRW:REFRESH().
   LL_Update = yes.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRates MAIN-FRAME 
PROCEDURE PrintRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
&SCOPED-DEFINE PAGE_WIDTH  240
&SCOPED-DEFINE PAGE_LENGTH  74
&SCOPED-DEFINE HEADER_SIZE   9

/* DEFINITIONS: *****************************************************/

DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
/* REPORT VARIABLES:    *********************************************/

DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Hdr          AS CHAR   EXTENT 10 NO-UNDO.
DEF VAR LD_Rate         AS DEC    EXTENT 10 NO-UNDO.
DEF VAR k               AS INT                      NO-UNDO.
DEF VAR m               AS INT                      NO-UNDO.
DEF VAR LC_Female       AS CHAR                     NO-UNDO.
DEF VAR LI_Age          AS INT                      NO-UNDO.
DEF VAR LC_EMPTY        AS CHAR                     NO-UNDO.
DEF VAR LL_NewPage      AS LOG                      NO-UNDO.

/* END VARIABLES.           *****************************************/

/* REPORT LOGIC STARTS HERE *****************************************/

ASSIGN LC_RepName  = SESSION:TEMP-DIR + 
                     CAPS("QX" + QXTABLE.QxCode + "-" + QXTABLE.QxTable + LC_Gender +
                     ".PRN")
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LD_Date    = TODAY.

OUTPUT STREAM D-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        "Age Related Rates Table"      AT  35
           "Date:"                     AT  72
            LC_RepDate                 FORMAT "X(10)"          SKIP(1)
        "Family:"                      AT 5
          LC_Family                    FORMAT "X(40)"          SKIP
        " Table:"                      AT   5
            QXTABLE.QXTable 
            " - " 
            QXTABLE.QXTblDesc
           "Page:"                     AT  72
            TRIM(STRING(PAGE-NUMBER(D-STREAM),">>9")) FORMAT "X(4)" SKIP (1)
        "Gender:"                      AT 5
           (IF QXTABLE.QXGender = "1" THEN "Both" ELSE 
               (IF LC_Gender = "M" THEN "Male" ELSE "Female"))
                                       FORMAT "X(8)"
           "Max.Age:"                     AT  69
           QXTABLE.QXPeriod            FORMAT ">>9" SKIP
        LC_Female                      AT 5 FORMAT "X(60)" SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM "Age"                          AT 5
        LC_Hdr [ 1]                    FORMAT "X(7)"
        LC_Hdr [ 2]                    FORMAT "X(7)"
        LC_Hdr [ 3]                    FORMAT "X(7)"
        LC_Hdr [ 4]                    FORMAT "X(7)"
        LC_Hdr [ 5]                    FORMAT "X(7)"
        LC_Hdr [ 6]                    FORMAT "X(7)"
        LC_Hdr [ 7]                    FORMAT "X(7)"
        LC_Hdr [ 8]                    FORMAT "X(7)"
        LC_Hdr [ 9]                    FORMAT "X(7)"
        LC_Hdr [10]                    FORMAT "X(7)" 
        " Age"                         SKIP(1)
   WITH FRAME REP-Header-1 COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        QXTEMP.QxAge             FORMAT ">>9"   AT 5
        LD_Rate[ 1]              FORMAT ">>9.999"
        LD_Rate[ 2]              FORMAT ">>9.999"
        LD_Rate[ 3]              FORMAT ">>9.999"
        LD_Rate[ 4]              FORMAT ">>9.999"
        LD_Rate[ 5]              FORMAT ">>9.999"
        LD_Rate[ 6]              FORMAT ">>9.999"
        LD_Rate[ 7]              FORMAT ">>9.999"
        LD_Rate[ 8]              FORMAT ">>9.999"
        LD_Rate[ 9]              FORMAT ">>9.999"
        LD_Rate[10]              FORMAT ">>9.999"
        LI_Age                   Format ">>>9"
   WITH FRAME REP-Detail-1 DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_Empty 
   WITH FRAME REP-EMPTY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/

IF QXTABLE.QXGender = "1" AND
   (QXTABLE.QXFemaleAge <> 0 OR
    QXTABLE.QXFemaleLoading <> 1) THEN DO:
   ASSIGN LC_Female = "  Note: For Females, " +
          (IF QXTABLE.QXFemaleAge <> 0 
              THEN ("Adjust Age by " + STRING(QXTABLE.QXFemaleAge,"->9 years"))
              ELSE "") +
          (IF QXTABLE.QXFemaleLoading <> 1 
              THEN (" x Rate by: " + STRING(QXTABLE.QXFemaleLoading,"9.999"))
              ELSE "").
END.
ELSE LC_Female = "".
SESSION:SET-WAIT-STATE("GENERAL").
DO i = 1 TO QXTABLE.QXPeriod BY 10:
   PAGE STREAM D-STREAM.
   VIEW STREAM D-STREAM FRAME REP-Header.    
   ASSIGN m = i + 9
          k = 0.
   DO j = i TO m:
      k = k + 1.
      ASSIGN LC_Hdr[k] = String(j,">>9") + " yrs".
   END.
   DISPLAY STREAM D-STREAM 
        LC_Hdr [ 1]
        LC_Hdr [ 2]
        LC_Hdr [ 3]
        LC_Hdr [ 4]
        LC_Hdr [ 5]
        LC_Hdr [ 6]
        LC_Hdr [ 7]
        LC_Hdr [ 8]
        LC_Hdr [ 9]
        LC_Hdr [10]
      WITH FRAME REP-Header-1.
   DOWN STREAM D-STREAM  WITH FRAME REP-Header-1.
   FOR EACH QXTEMP NO-LOCK:
       ASSIGN m = i + 9
              k = 0.
       DO j = i TO m:
          ASSIGN k = k + 1
                 LD_Rate[k] = QXTEMP.R[j].
       END.

       ASSIGN LI_Age     = QXTEMP.QxAge
              LL_NewPage = ((({&PAGE_LENGTH} - {&HEADER_SIZE}) - LINE-COUNTER(D-STREAM)) < 6).

       IF LL_NewPage /* LINE-COUNTER(D-STREAM) > ({&PAGE_LENGTH} - {&HEADER_SIZE}) */ THEN DO:
          PAGE STREAM D-STREAM.
          VIEW STREAM D-STREAM FRAME REP-Header.    
          DISPLAY STREAM D-STREAM 
                  LC_Hdr [ 1] LC_Hdr [ 2] LC_Hdr [ 3] LC_Hdr [ 4] LC_Hdr [ 5]
                  LC_Hdr [ 6] LC_Hdr [ 7] LC_Hdr [ 8] LC_Hdr [ 9] LC_Hdr [10]
            WITH FRAME REP-Header-1.
          DOWN STREAM D-STREAM  WITH FRAME REP-Header-1.
       END.

       DISPLAY STREAM D-STREAM
               QXTEMP.QxAge
               LD_Rate[1]           WHEN LD_Rate[1]  > 0
               LD_Rate[2]           WHEN LD_Rate[2]  > 0
               LD_Rate[3]           WHEN LD_Rate[3]  > 0
               LD_Rate[4]           WHEN LD_Rate[4]  > 0
               LD_Rate[5]           WHEN LD_Rate[5]  > 0
               LD_Rate[6]           WHEN LD_Rate[6]  > 0
               LD_Rate[7]           WHEN LD_Rate[7]  > 0
               LD_Rate[8]           WHEN LD_Rate[8]  > 0
               LD_Rate[9]           WHEN LD_Rate[9]  > 0
               LD_Rate[10]          WHEN LD_Rate[10] > 0
               LI_Age
          WITH FRAME REP-Detail-1.
       DOWN STREAM D-STREAM  WITH FRAME REP-Detail-1.
       IF (LI_Age MODULO 5) = 0 THEN DO:
          DISPLAY STREAM D-STREAM
                  LC_Empty
             WITH FRAME REP-Empty.
          DOWN STREAM D-STREAM WITH FRAME REP-Empty.
       END.
   END.
END.

/* Close Stream */
OUTPUT STREAM D-STREAM CLOSE.
SESSION:SET-WAIT-STATE("").

RUN util\ViewFilD.w (LC_RepName).

RETURN "".
END PROCEDURE.
/* REPORT DESIGN:
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....+..
                                  Age Related Rates Table              Date: dd/mm/yyyy

     Family: XXXXXXXXXXXXXXXXXXXX
      Table: XXX - XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX                   Max.Age: >>9

    Age  1 year   2 yrs   3 yrs   4 yrs   5 yrs   6 yrs   7 yrs   8 yrs   9 yrs  10 yrs  Age
    
      1 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 
      2 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 
      3 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999
      4 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999
      5 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999

      6 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999 >>9.999
*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRates MAIN-FRAME 
PROCEDURE SaveRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN ValidateRates.
   RUN SetRates.
   IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH T-QXRATES NO-LOCK:
       FIND QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QxCode
                      AND QXRATES.QX_Table  = QXTABLE.QxTable
                      AND QXRATES.QX_Gender = T-QXRATES.QX_Gender /*LC_Gender*/
                      AND QXRATES.QX_Age    = T-QXRATES.QX_Age NO-ERROR.
       ASSIGN QXRATES.QX_Rates = T-QXRATES.QX_Rates.
   END.
   SESSION:SET-WAIT-STATE("").
   ASSIGN LL_Update = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetBrowse MAIN-FRAME 
PROCEDURE SetBrowse :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN QXTEMP.R[1]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[3]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[5]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[7]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[9]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[11]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[13]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[15]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[17]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[19]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[21]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[23]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[25]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[27]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[29]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[31]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[33]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[35]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[37]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[39]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[41]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[43]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[45]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[47]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[49]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[51]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[53]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[55]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[57]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[59]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[61]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[63]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[65]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[67]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[69]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[71]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[73]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[75]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[77]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[79]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}.

   ASSIGN QXTEMP.R[1]:LABEL           IN BROWSE QX-BRW = "  1   year "
          QXTEMP.R[2]:LABEL           IN BROWSE QX-BRW = "  2  years"
          QXTEMP.R[3]:LABEL           IN BROWSE QX-BRW = "  3  years"
          QXTEMP.R[4]:LABEL           IN BROWSE QX-BRW = "  4  years"
          QXTEMP.R[5]:LABEL           IN BROWSE QX-BRW = "  5  years"
          QXTEMP.R[6]:LABEL           IN BROWSE QX-BRW = "  6  years"
          QXTEMP.R[7]:LABEL           IN BROWSE QX-BRW = "  7  years"
          QXTEMP.R[8]:LABEL           IN BROWSE QX-BRW = "  8  years"
          QXTEMP.R[9]:LABEL           IN BROWSE QX-BRW = "  9  years"
          QXTEMP.R[10]:LABEL          IN BROWSE QX-BRW = " 10 years"
          QXTEMP.R[11]:LABEL          IN BROWSE QX-BRW = " 11 years"
          QXTEMP.R[12]:LABEL          IN BROWSE QX-BRW = " 12 years"
          QXTEMP.R[13]:LABEL          IN BROWSE QX-BRW = " 13 years"
          QXTEMP.R[14]:LABEL          IN BROWSE QX-BRW = " 14 years"
          QXTEMP.R[15]:LABEL          IN BROWSE QX-BRW = " 15 years"
          QXTEMP.R[16]:LABEL          IN BROWSE QX-BRW = " 16 years"
          QXTEMP.R[17]:LABEL          IN BROWSE QX-BRW = " 17 years"
          QXTEMP.R[18]:LABEL          IN BROWSE QX-BRW = " 18 years"
          QXTEMP.R[19]:LABEL          IN BROWSE QX-BRW = " 19 years"
          QXTEMP.R[20]:LABEL          IN BROWSE QX-BRW = " 20 years".

   ASSIGN QXTEMP.R[21]:LABEL          IN BROWSE QX-BRW = " 21 years"
          QXTEMP.R[22]:LABEL          IN BROWSE QX-BRW = " 22 years"
          QXTEMP.R[23]:LABEL          IN BROWSE QX-BRW = " 23 years"
          QXTEMP.R[24]:LABEL          IN BROWSE QX-BRW = " 24 years"
          QXTEMP.R[25]:LABEL          IN BROWSE QX-BRW = " 25 years"
          QXTEMP.R[26]:LABEL          IN BROWSE QX-BRW = " 26 years"
          QXTEMP.R[27]:LABEL          IN BROWSE QX-BRW = " 27 years"
          QXTEMP.R[28]:LABEL          IN BROWSE QX-BRW = " 28 years"
          QXTEMP.R[29]:LABEL          IN BROWSE QX-BRW = " 29 years"
          QXTEMP.R[30]:LABEL          IN BROWSE QX-BRW = " 30 years"
          QXTEMP.R[31]:LABEL          IN BROWSE QX-BRW = " 31 years"
          QXTEMP.R[32]:LABEL          IN BROWSE QX-BRW = " 32 years"
          QXTEMP.R[33]:LABEL          IN BROWSE QX-BRW = " 33 years"
          QXTEMP.R[34]:LABEL          IN BROWSE QX-BRW = " 34 years"
          QXTEMP.R[35]:LABEL          IN BROWSE QX-BRW = " 35 years"
          QXTEMP.R[36]:LABEL          IN BROWSE QX-BRW = " 36 years"
          QXTEMP.R[37]:LABEL          IN BROWSE QX-BRW = " 37 years"
          QXTEMP.R[38]:LABEL          IN BROWSE QX-BRW = " 38 years"
          QXTEMP.R[39]:LABEL          IN BROWSE QX-BRW = " 39 years".

   ASSIGN QXTEMP.R[40]:LABEL          IN BROWSE QX-BRW = " 40 years"
          QXTEMP.R[41]:LABEL          IN BROWSE QX-BRW = " 41 years"
          QXTEMP.R[42]:LABEL          IN BROWSE QX-BRW = " 42 years"
          QXTEMP.R[43]:LABEL          IN BROWSE QX-BRW = " 43 years"
          QXTEMP.R[44]:LABEL          IN BROWSE QX-BRW = " 44 years"
          QXTEMP.R[45]:LABEL          IN BROWSE QX-BRW = " 45 years"
          QXTEMP.R[46]:LABEL          IN BROWSE QX-BRW = " 46 years"
          QXTEMP.R[47]:LABEL          IN BROWSE QX-BRW = " 47 years"
          QXTEMP.R[48]:LABEL          IN BROWSE QX-BRW = " 48 years"
          QXTEMP.R[49]:LABEL          IN BROWSE QX-BRW = " 49 years"
          QXTEMP.R[50]:LABEL          IN BROWSE QX-BRW = " 50 years"
          QXTEMP.R[51]:LABEL          IN BROWSE QX-BRW = " 51 years"
          QXTEMP.R[52]:LABEL          IN BROWSE QX-BRW = " 52 years"
          QXTEMP.R[53]:LABEL          IN BROWSE QX-BRW = " 53 years"
          QXTEMP.R[54]:LABEL          IN BROWSE QX-BRW = " 54 years"
          QXTEMP.R[55]:LABEL          IN BROWSE QX-BRW = " 55 years"
          QXTEMP.R[56]:LABEL          IN BROWSE QX-BRW = " 56 years"
          QXTEMP.R[57]:LABEL          IN BROWSE QX-BRW = " 57 years"
          QXTEMP.R[58]:LABEL          IN BROWSE QX-BRW = " 58 years"
          QXTEMP.R[59]:LABEL          IN BROWSE QX-BRW = " 59 years".

   ASSIGN QXTEMP.R[60]:LABEL          IN BROWSE QX-BRW = " 60 years"
          QXTEMP.R[61]:LABEL          IN BROWSE QX-BRW = " 61 years"
          QXTEMP.R[62]:LABEL          IN BROWSE QX-BRW = " 62 years"
          QXTEMP.R[63]:LABEL          IN BROWSE QX-BRW = " 63 years"
          QXTEMP.R[64]:LABEL          IN BROWSE QX-BRW = " 64 years"
          QXTEMP.R[65]:LABEL          IN BROWSE QX-BRW = " 65 years"
          QXTEMP.R[66]:LABEL          IN BROWSE QX-BRW = " 66 years"
          QXTEMP.R[67]:LABEL          IN BROWSE QX-BRW = " 67 years"
          QXTEMP.R[68]:LABEL          IN BROWSE QX-BRW = " 68 years"
          QXTEMP.R[69]:LABEL          IN BROWSE QX-BRW = " 69 years"
          QXTEMP.R[70]:LABEL          IN BROWSE QX-BRW = " 70 years"
          QXTEMP.R[71]:LABEL          IN BROWSE QX-BRW = " 71 years"
          QXTEMP.R[72]:LABEL          IN BROWSE QX-BRW = " 72 years"
          QXTEMP.R[73]:LABEL          IN BROWSE QX-BRW = " 73 years"
          QXTEMP.R[74]:LABEL          IN BROWSE QX-BRW = " 74 years"
          QXTEMP.R[75]:LABEL          IN BROWSE QX-BRW = " 75 years"
          QXTEMP.R[76]:LABEL          IN BROWSE QX-BRW = " 76 years"
          QXTEMP.R[77]:LABEL          IN BROWSE QX-BRW = " 77 years"
          QXTEMP.R[78]:LABEL          IN BROWSE QX-BRW = " 78 years"
          QXTEMP.R[79]:LABEL          IN BROWSE QX-BRW = " 79 years"
          QXTEMP.R[80]:LABEL          IN BROWSE QX-BRW = " 80 years".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND CODES WHERE CODES.Tbl_Name = "_QX-TABLES"
                AND CODES.Code     = QXTABLE.QXCode NO-LOCK NO-ERROR.
   IF AVAILABLE CODES 
      THEN LC_Family = CODES.Eng_Full.
      ELSE LC_Family = "*** Error ***".
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH QXRATES WHERE QXRATES.QX_Code   = QXTABLE.QxCode
                      AND QXRATES.QX_Table  = QXTABLE.QxTable
                      /*AND QXRATES.QX_Gender = LC_Gender*/  NO-LOCK:
       CREATE T-QXRATES.
       BUFFER-COPY QXRATES
                TO T-QXRATES.
   END.
   SESSION:SET-WAIT-STATE("").
   ASSIGN LL_Update = no.
   RUN CreateTable ("New").
   IF QXTABLE.QXGender = "1" THEN
      LC_Gender:DISABLE("Female").

   RUN SetBrowse.
    IF QXTABLE.QXCode = "2" THEN DO:
      DISPLAY QXTABLE.QXTPD WITH FRAME MAIN-FRAME.
      ENABLE  QXTABLE.QXTPD WITH FRAME MAIN-FRAME.
   END.

   IF PC_Action = "View" THEN DO:
      ASSIGN Btn_Save:VISIBLE      = no
             Btn_Undo:VISIBLE      = no
             Btn_LoadRates:VISIBLE = no
             Btn_Compute:VISIBLE   = no
             RB_Delimiter:SENSITIVE = no.

      ASSIGN QXTEMP.R[ 1]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[ 2]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[ 3]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[ 4]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[ 5]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[ 6]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[ 7]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[ 8]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[ 9]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[10]:READ-ONLY IN BROWSE QX-BRW = yes.
      ASSIGN QXTEMP.R[11]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[12]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[13]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[14]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[15]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[16]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[17]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[18]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[19]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[20]:READ-ONLY IN BROWSE QX-BRW = yes.
      ASSIGN QXTEMP.R[21]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[22]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[23]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[24]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[25]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[26]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[27]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[28]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[29]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[30]:READ-ONLY IN BROWSE QX-BRW = yes.
      ASSIGN QXTEMP.R[31]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[32]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[33]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[34]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[35]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[36]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[37]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[38]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[39]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[40]:READ-ONLY IN BROWSE QX-BRW = yes.
      ASSIGN QXTEMP.R[51]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[52]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[53]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[54]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[55]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[56]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[57]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[58]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[59]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[60]:READ-ONLY IN BROWSE QX-BRW = yes.
      ASSIGN QXTEMP.R[71]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[72]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[73]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[74]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[75]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[76]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[77]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[78]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[79]:READ-ONLY IN BROWSE QX-BRW = yes
             QXTEMP.R[80]:READ-ONLY IN BROWSE QX-BRW = yes.
   END.
   OPEN QUERY QX-BRW
          FOR EACH QXTEMP NO-LOCK.
   DISPLAY QX-BRW.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetRates MAIN-FRAME 
PROCEDURE SetRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Rate1   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate2   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate3   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate4   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate5   AS CHAR INIT ""  NO-UNDO.
DEF VAR LC_Rate6   AS CHAR INIT ""  NO-UNDO.

SESSION:SET-WAIT-STATE("GENERAL").
DO WITH FRAME MAIN-FRAME:
   FOR EACH QXTEMP NO-LOCK:
       ASSIGN LC_Rates = "".
       DO j = 1 TO QXTABLE.QXPeriod:
          ASSIGN LC_Rates = LC_Rates + "," + Trim(String(QXTEMP.R[j],">>9.999")).
       END.
       ASSIGN LC_Rates = SUBSTR(LC_Rates,2).
       FIND T-QXRATES WHERE T-QXRATES.QX_Code   = QXTABLE.QxCode
                        AND T-QXRATES.QX_Table  = QXTABLE.QxTable
                        AND T-QXRATES.QX_Gender = LC_Gender
                        AND T-QXRATES.QX_Age    = QXTEMP.QxAge NO-ERROR.
       IF NOT AVAILABLE T-QXRATES THEN DO:
           MESSAGE QXTABLE.QxCode SKIP QXTABLE.QxTable SKIP LC_Gender SKIP  QXTEMP.QxAge.
       END.
       ELSE ASSIGN T-QXRATES.QX_Rates = LC_Rates.

   END.
END.
SESSION:SET-WAIT-STATE("").
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateRates MAIN-FRAME 
PROCEDURE ValidateRates :
/*------------------------------------------------------------------------------
  Purpose:     

------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH QXTEMP NO-LOCK:
       ASSIGN LI_Work = QXTABLE.QXPeriod - QXTEMP.QxAge + 2.
       IF LI_Work > 0 THEN DO:
          LI_Work = (IF LI_Work = 1 THEN 2 ELSE LI_Work).
          DO i = LI_Work TO 80:
             ASSIGN QXTEMP.R[i] = 0.
          END.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

