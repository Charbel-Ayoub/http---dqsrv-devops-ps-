&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\Motor.w
  Description:  Help on Motor Vehicle (Single Selection)
       Author:  Nabil J. Salloum
------------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    POLSMA
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    lib\NotYet.p
&SCOPED-DEFINE MAIN-TABLE       POLSMA
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(POLSMA.Pol_SerNo,">>>>>>>>9"))
&SCOPED-DEFINE MAIN-DESC        (POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No)))
&SCOPED-DEFINE NO-FIND-KEY      no
&SCOPED-DEFINE WHERE-CLAUSE     WHERE POLSMA.WordIndex CONTAINS cIndex NO-LOCK, ~
EACH SMAMVI WHERE SMAMVI.Pol_SerNo = POLSMA.Pol_SerNo ~
              AND SMAMVI.SMA_No = POLSMA.SMA_No NO-LOCK, ~
              EACH POLCOM OF POLSMA
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        True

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

DEF VAR cIndex   AS CHAR  INIT "" NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES POLSMA SMAMVI POLCOM

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW SMAMVI.BrandName SMAMVI.PlateNo ~
SMAMVI.YearMade ~
TRIM(POLCOM.Product) +  "/"  + TRIM(STRING(POLCOM.Policy_No)) SMAMVI.PIN ~
POLCOM.PolicyName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define QUERY-STRING-HELP-BRW FOR EACH POLSMA ~
      WHERE POLSMA.WordIndex CONTAINS cIndex NO-LOCK, ~
      EACH SMAMVI WHERE SMAMVI.Pol_SerNo = POLSMA.Pol_SerNo ~
  AND SMAMVI.SMA_No = POLSMA.SMA_No NO-LOCK, ~
      EACH POLCOM OF POLSMA NO-LOCK
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH POLSMA ~
      WHERE POLSMA.WordIndex CONTAINS cIndex NO-LOCK, ~
      EACH SMAMVI WHERE SMAMVI.Pol_SerNo = POLSMA.Pol_SerNo ~
  AND SMAMVI.SMA_No = POLSMA.SMA_No NO-LOCK, ~
      EACH POLCOM OF POLSMA NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW POLSMA SMAMVI POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW POLSMA
&Scoped-define SECOND-TABLE-IN-QUERY-HELP-BRW SMAMVI
&Scoped-define THIRD-TABLE-IN-QUERY-HELP-BRW POLCOM


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_NEW B_OK B_Cancel B_Help LC_Brand LC_Plate ~
LI_Year LI_PIN Bn_Find HELP-BRW 
&Scoped-Define DISPLAYED-OBJECTS LC_Brand LC_Plate LI_Year LI_PIN ~
LC_PINName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LC_Brand LC_Plate 
&Scoped-define List-4 POLCOM.Src_of_Bus POLCOM.Rec_Type SMAMVI.Gender ~
SMAMVI.CoverType SMAMVI.Marital POLCOM.OldSystem SMAMVI.SingleDriver 
&Scoped-define List-5 RECT-138 RECT-139 POLCOM.Src_of_Bus POLCOM.Rec_Type ~
SMAMVI.Gender SMAMVI.CoverType SMAMVI.Marital POLCOM.OldSystem LC_Status ~
POLCOM.Status_Date SMAMVI.SingleDriver SMAMVI.ChassisNo POLCOM.Inception ~
POLCOM.Expiry SMAMVI.MotorNo LC_Insured POLCOM.PIN POLCOM.Pol_SerNo ~
POLCOM.InsPIN SMAMVI.PIN 
&Scoped-define List-6 LC_Brand LC_Plate LI_Year LI_PIN 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Find 
     LABEL "Find Vehicle" 
     SIZE 20.4 BY 1.14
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
     SIZE 5.6 BY 1.24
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
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Profession"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Brand AS CHARACTER FORMAT "X(40)":U 
     LABEL "Brand" 
     VIEW-AS FILL-IN 
     SIZE 48.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Insured AS CHARACTER FORMAT " X(256)":U 
     LABEL "Insured" 
      VIEW-AS TEXT 
     SIZE 66.4 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 93.4 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Plate AS CHARACTER FORMAT "X(40)":U 
     LABEL "Plate no" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT " X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN 
     SIZE 44.2 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 13 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT ">>>>":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 7 BY 1.05 TOOLTIP "Year made"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-138
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 78 BY 6.19.

DEFINE RECTANGLE RECT-139
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56 BY 6.19.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      POLSMA, 
      SMAMVI, 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      SMAMVI.BrandName COLUMN-LABEL "Brand Name" FORMAT "X(30)":U
            COLUMN-FGCOLOR 4
      SMAMVI.PlateNo FORMAT "X(15)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      SMAMVI.YearMade COLUMN-LABEL "Year" FORMAT ">>>9":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      TRIM(POLCOM.Product) +  "/"  + TRIM(STRING(POLCOM.Policy_No)) COLUMN-LABEL "Policy no" FORMAT "X(16)":U
            COLUMN-FONT 8
      SMAMVI.PIN COLUMN-LABEL "Driver PIN" FORMAT ">>>>>>>9":U
      POLCOM.PolicyName COLUMN-LABEL "Policy Holder" FORMAT "X(49)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 133.8 BY 9.91
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "Select Profession".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     B_NEW AT ROW 1.14 COL 1.6 HELP
          "Add a New User"
     B_OK AT ROW 1.14 COL 7.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 1.14 COL 12.8
     B_Help AT ROW 1.14 COL 130 HELP
          "Help"
     LC_Brand AT ROW 1.24 COL 25.4 COLON-ALIGNED HELP
          "Enter Brand Name tokens to search for" DEBLANK 
     LC_Plate AT ROW 1.24 COL 84.6 COLON-ALIGNED HELP
          "Enter Plate no" DEBLANK 
     LI_Year AT ROW 1.24 COL 113.2 COLON-ALIGNED HELP
          "Enter Year made" DEBLANK  AUTO-RETURN 
     LI_PIN AT ROW 2.57 COL 5 COLON-ALIGNED HELP
          "Enter PIN" DEBLANK  AUTO-RETURN 
     LC_PINName AT ROW 2.62 COL 18.6 COLON-ALIGNED NO-LABEL
     Bn_Find AT ROW 2.62 COL 115.2
     HELP-BRW AT ROW 3.91 COL 1.8
     POLCOM.Src_of_Bus AT ROW 14.19 COL 65.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.4 BY 1.71 TOOLTIP "Source of Business"
          FGCOLOR 9 FONT 4
     POLCOM.Rec_Type AT ROW 14.24 COL 2.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Policy", "1":U,
"History", "2":U
          SIZE 11.2 BY 1.67
          FGCOLOR 9 FONT 4
     SMAMVI.Gender AT ROW 16 COL 121 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Male", "M":U,
"Female", "F":U
          SIZE 11.2 BY 1.57
          FGCOLOR 3 FONT 4
     SMAMVI.CoverType AT ROW 16.05 COL 80.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Third-Party Liability", "T":U,
"Body Injury", "B":U,
"Comprehensive", "C":U
          SIZE 31 BY 3.14
          FGCOLOR 4 FONT 23
     SMAMVI.Marital AT ROW 18.05 COL 121 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Single", "S":U,
"Married", "M":U,
"Unknown", "U":U
          SIZE 13.6 BY 2
          FGCOLOR 3 FONT 4
     POLCOM.OldSystem AT ROW 18.24 COL 64.4
          VIEW-AS TOGGLE-BOX
          SIZE 14.8 BY .62
          FGCOLOR 9 FONT 4
     LC_Status AT ROW 19 COL 10.8 COLON-ALIGNED
     POLCOM.Status_Date AT ROW 19 COL 62.4 COLON-ALIGNED
          LABEL "as at" FORMAT "99/99/9999"
          VIEW-AS FILL-IN 
          SIZE 14.8 BY 1
          BGCOLOR 15 FGCOLOR 12 
     SMAMVI.SingleDriver AT ROW 19.38 COL 84.6
          VIEW-AS TOGGLE-BOX
          SIZE 16.2 BY .62
          FGCOLOR 4 FONT 4
     SMAMVI.ChassisNo AT ROW 14.24 COL 92.6 COLON-ALIGNED FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 40 BY .81
          BGCOLOR 1 FGCOLOR 14 
     POLCOM.Inception AT ROW 14.33 COL 30.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     POLCOM.Policy_Seq AT ROW 14.33 COL 55.8 COLON-ALIGNED
          LABEL "Yr/Amd"
           VIEW-AS TEXT 
          SIZE 6 BY .62
          FGCOLOR 1 
     POLCOM.Expiry AT ROW 15.05 COL 30.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 1 
     SMAMVI.MotorNo AT ROW 15.1 COL 92.6 COLON-ALIGNED
          LABEL "Motor s/n" FORMAT " X(60)"
           VIEW-AS TEXT 
          SIZE 40 BY .81
          BGCOLOR 1 FGCOLOR 15 
     LC_Insured AT ROW 16.05 COL 10.8 COLON-ALIGNED
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME HELP-FRAME
     POLCOM.PIN AT ROW 16.76 COL 10.8 COLON-ALIGNED
          LABEL "P/H PIN"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          FGCOLOR 1 
     POLCOM.Pol_SerNo AT ROW 16.76 COL 62.4 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 15 BY .62
          FGCOLOR 0 FONT 4
     POLCOM.InsPIN AT ROW 17.48 COL 10.8 COLON-ALIGNED
          LABEL "Ins.PIN"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          FGCOLOR 1 
     POLCOM.Fac_Share AT ROW 17.48 COL 62.4 COLON-ALIGNED
          LABEL "Fac.Share" FORMAT " >>9.99 %"
           VIEW-AS TEXT 
          SIZE 14.4 BY .62
          BGCOLOR 12 FGCOLOR 15 
     SMAMVI.PIN AT ROW 18.1 COL 10.8 COLON-ALIGNED
          LABEL "Driver"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          FGCOLOR 1 
     RECT-138 AT ROW 14.05 COL 2
     RECT-139 AT ROW 14.05 COL 79.6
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
         TITLE              = "Searching for a Motor Vehicule..."
         COLUMN             = 11.2
         ROW                = 2.81
         HEIGHT             = 19.57
         WIDTH              = 136
         MAX-HEIGHT         = 19.57
         MAX-WIDTH          = 136
         VIRTUAL-HEIGHT     = 19.57
         VIRTUAL-WIDTH      = 136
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



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW HELP-WIN
  NOT-VISIBLE,,RUN-PERSISTENT                                           */
/* SETTINGS FOR FRAME HELP-FRAME
   Size-to-Fit                                                          */
/* BROWSE-TAB HELP-BRW Bn_Find HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "HLP-PERSONS".

/* SETTINGS FOR FILL-IN SMAMVI.ChassisNo IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-FORMAT                                    */
ASSIGN 
       SMAMVI.ChassisNo:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET SMAMVI.CoverType IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       SMAMVI.CoverType:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Expiry IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       POLCOM.Expiry:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Fac_Share IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL EXP-FORMAT                            */
ASSIGN 
       POLCOM.Fac_Share:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET SMAMVI.Gender IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       SMAMVI.Gender:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Inception IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       POLCOM.Inception:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.InsPIN IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       POLCOM.InsPIN:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_Brand IN FRAME HELP-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LC_Insured IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LC_Insured:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_PINName IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Plate IN FRAME HELP-FRAME
   2 6                                                                  */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       LC_Status:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_PIN IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN LI_Year IN FRAME HELP-FRAME
   6                                                                    */
/* SETTINGS FOR RADIO-SET SMAMVI.Marital IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       SMAMVI.Marital:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN SMAMVI.MotorNo IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       SMAMVI.MotorNo:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX POLCOM.OldSystem IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       POLCOM.OldSystem:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN SMAMVI.PIN IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       SMAMVI.PIN:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.PIN IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL                                     */
ASSIGN 
       POLCOM.PIN:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE EXP-LABEL                                       */
ASSIGN 
       POLCOM.Policy_Seq:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Pol_SerNo IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5                                               */
ASSIGN 
       POLCOM.Pol_SerNo:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-138 IN FRAME HELP-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR RECTANGLE RECT-139 IN FRAME HELP-FRAME
   NO-ENABLE 5                                                          */
/* SETTINGS FOR RADIO-SET POLCOM.Rec_Type IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       POLCOM.Rec_Type:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX SMAMVI.SingleDriver IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       SMAMVI.SingleDriver:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET POLCOM.Src_of_Bus IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 4 5                                             */
ASSIGN 
       POLCOM.Src_of_Bus:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN POLCOM.Status_Date IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE 5 EXP-LABEL EXP-FORMAT                          */
ASSIGN 
       POLCOM.Status_Date:HIDDEN IN FRAME HELP-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.POLSMA,ims.SMAMVI WHERE ims.POLSMA ...,ims.POLCOM OF ims.POLSMA"
     _Options          = "NO-LOCK"
     _Where[1]         = "POLSMA.WordIndex CONTAINS cIndex"
     _JoinCode[2]      = "SMAMVI.Pol_SerNo = POLSMA.Pol_SerNo
  AND SMAMVI.SMA_No = POLSMA.SMA_No"
     _FldNameList[1]   > ims.SMAMVI.BrandName
"SMAMVI.BrandName" "Brand Name" "X(30)" "character" ? 4 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.SMAMVI.PlateNo
"SMAMVI.PlateNo" ? ? "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.SMAMVI.YearMade
"SMAMVI.YearMade" "Year" ? "integer" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > "_<CALC>"
"TRIM(POLCOM.Product) +  ""/""  + TRIM(STRING(POLCOM.Policy_No))" "Policy no" "X(16)" ? ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.SMAMVI.PIN
"SMAMVI.PIN" "Driver PIN" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.POLCOM.PolicyName
"POLCOM.PolicyName" "Policy Holder" "X(49)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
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


&Scoped-define SELF-NAME Bn_Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Find HELP-WIN
ON CHOOSE OF Bn_Find IN FRAME HELP-FRAME /* Find Vehicle */
DO:
   RUN IndexMotor.
   RUN OpenQuery.
   APPLY "ENTRY" TO HELP-BRW.
   APPLY "VALUE-CHANGED" TO HELP-BRW.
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


&Scoped-define SELF-NAME SMAMVI.CoverType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.CoverType HELP-WIN
ON VALUE-CHANGED OF SMAMVI.CoverType IN FRAME HELP-FRAME /* Cover */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.Gender
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.Gender HELP-WIN
ON VALUE-CHANGED OF SMAMVI.Gender IN FRAME HELP-FRAME /* Gender */
DO:
   {incl\NoChgRB.i}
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
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE POLSMA THEN DO:
      IF POLCOM.Expiry < TODAY AND
         POLCOM.Status_Code = "I" THEN DO:
         LC_Status = "E x p i r e d".
      END.
      ELSE DO:
         RUN lib\GetFull.p ("_POL-STATUS", POLCOM.Status_Code, "0", no, OUTPUT LC_Status).
      END.
      RUN lib\GetPName.p (POLCOM.InsPIN, no , OUTPUT LC_Insured).
      DISPLAY {&LIST-5}
         WITH FRAME HELP-FRAME.
      ENABLE  {&LIST-4} B_OK WITH FRAME HELP-FRAME.
   END.
   ELSE DO:
      HIDE {&LIST-5} IN FRAME HELP-FRAME.
      DISABLE B_OK WITH FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Brand
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Brand HELP-WIN
ON END-ERROR OF LC_Brand IN FRAME HELP-FRAME /* Brand */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Brand HELP-WIN
ON LEAVE OF LC_Brand IN FRAME HELP-FRAME /* Brand */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Brand HELP-WIN
ON RETURN OF LC_Brand IN FRAME HELP-FRAME /* Brand */
DO:
  APPLY "LEAVE" TO SELF.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Plate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Plate HELP-WIN
ON END-ERROR OF LC_Plate IN FRAME HELP-FRAME /* Plate no */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Plate HELP-WIN
ON LEAVE OF LC_Plate IN FRAME HELP-FRAME /* Plate no */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Plate HELP-WIN
ON RETURN OF LC_Plate IN FRAME HELP-FRAME /* Plate no */
DO:
  APPLY "LEAVE" TO SELF.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PIN HELP-WIN
ON LEAVE OF LI_PIN IN FRAME HELP-FRAME /* PIN */
DO:
   ASSIGN LI_PIN.
   IF LI_PIN = 0 THEN DO:
      ASSIGN LC_PINName = ""
             LC_PINName:SCREEN-VALUE = "".
      RETURN.
   END.
   RUN lib\GetPName.p (LI_PIN, yes, OUTPUT LC_PINName).
   DISPLAY LC_PINName WITH FRAME HELP-FRAME.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year HELP-WIN
ON LEAVE OF LI_Year IN FRAME HELP-FRAME /* Year */
DO:
   ASSIGN LI_Year.
   IF LI_Year > 0 THEN DO:
      IF LI_Year < 100 THEN DO:
         LI_Year = LI_Year + 1900.
         DISPLAY LI_Year WITH FRAME HELP-FRAME.
      END.
      ELSE DO:
         IF LI_Year > YEAR(TODAY) + 1 THEN DO:
            MESSAGE "Invalid Year Made!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.Marital
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.Marital HELP-WIN
ON VALUE-CHANGED OF SMAMVI.Marital IN FRAME HELP-FRAME /* Marital */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.OldSystem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.OldSystem HELP-WIN
ON VALUE-CHANGED OF POLCOM.OldSystem IN FRAME HELP-FRAME /* Old System */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type HELP-WIN
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME HELP-FRAME /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SMAMVI.SingleDriver
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SMAMVI.SingleDriver HELP-WIN
ON VALUE-CHANGED OF SMAMVI.SingleDriver IN FRAME HELP-FRAME /* Single Driver */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus HELP-WIN
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME HELP-FRAME /* Source */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
IF P_RETURN <> "" THEN DO:
   ASSIGN LC_Plate = ENTRY(1, P_Return)
          LI_PIN = INTEGER(ENTRY(2, P_Return)) WHEN NUM-ENTRIES(P_Return) > 1
          LC_Brand = ENTRY(3, P_Return) WHEN NUM-ENTRIES(P_Return) > 2.
END.
{help\DFHMainB.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI HELP-WIN  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI HELP-WIN  _DEFAULT-ENABLE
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
  DISPLAY LC_Brand LC_Plate LI_Year LI_PIN LC_PINName 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_NEW B_OK B_Cancel B_Help LC_Brand LC_Plate LI_Year LI_PIN Bn_Find 
         HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE IndexMotor HELP-WIN 
PROCEDURE IndexMotor :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i       AS INT  NO-UNDO.
DEF VAR n       AS INT  NO-UNDO.
DEF VAR cBrand  AS CHAR NO-UNDO.
DEF VAR cWork   AS CHAR NO-UNDO.

DO WITH FRAME HELP-FRAME:
   ASSIGN cIndex =   "$AMI".
   IF LC_Plate <> "" THEN
      cIndex = cIndex + " %P" + REPLACE(TRIM(LC_Plate), " ", "").
   IF LI_Year > 0 THEN
      cIndex = cIndex + " %Y" + STRING(LI_Year,"9999").
   IF LI_PIN > 0 THEN 
      cIndex = cIndex + " %D" + STRING(LI_PIN,"99999999").
   IF LC_Brand <> "" THEN DO:
      ASSIGN cIndex = cIndex + " (" 
             cBrand = REPLACE(TRIM(LC_Brand), ".", "").
      n = NUM-ENTRIES(cBrand, " ").
      DO i = 1 TO n:
         cWork = ENTRY(i, cBrand, " ").
         IF cWork = "or" THEN DO:
            cIndex = cIndex + " ^ ". 
            NEXT.
         END.
         IF cWork = "and" THEN NEXT.
         IF LENGTH(cWork) < 3 THEN NEXT.
         cIndex = cIndex + " %B" + cWork.
      END.
      cIndex = cIndex + ")".
      END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery HELP-WIN 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   OPEN QUERY HELP-BRW
          FOR EACH POLSMA WHERE POLSMA.WordIndex CONTAINS cIndex NO-LOCK,
              EACH SMAMVI WHERE SMAMVI.Pol_SerNo = POLSMA.Pol_SerNo
                            AND SMAMVI.SMA_No = POLSMA.SMA_No NO-LOCK,
              EACH POLCOM OF POLSMA NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

