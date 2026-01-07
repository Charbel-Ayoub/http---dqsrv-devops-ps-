&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-COVERED NO-UNDO LIKE POLATM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\FacCover.w
  Description:  Non-Standard Facultative Cession Covered
       Author:  N.Salloum
        Notes:  The Return Value is Structured as:
                List (SMA|CVR|SUM|XOL) where
                 - SMA  is a CSL of SMA_Nos Covered under Cession
                 - CVR  is a List of Reinsured Covers (*=All)
                 - SUM  is a List of // Reinsured Covers Sum Insureds
                 - XOL  is an Excess of Loss Amount
                1) The Multi-SMA will be implemented in IMS.3 but in order to
                   insure upward compatibility, we shall, as from now consider
                   the above structure. Therefore, IMS.2 will Always return the
                   structure as: (*|CVR|SUM|XOL)
                2) if the Received Return Value = "" then this Program will
                   assume the Following List (*|*|*|0)
                
------------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    PRODTMPL
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    insur\Prodtmpl
&SCOPED-DEFINE MAIN-TABLE       PRODTMPL
&SCOPED-DEFINE MAIN-KEY         PRODTMPL.Cover
&SCOPED-DEFINE MAIN-DESC        ""
&SCOPED-DEFINE WHERE-CLAUSE     WHERE PRODTMPL.Product = POLCOM.Product AND PRODTMPL.Str_No = POLCOM.Str_No NO-LOCK, ~
 EACH COVERAGE OF ims.PRODTMPL
&SCOPED-DEFINE MAIN-BY          BY PRODTMPL.Order
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE SELECTION-LIST   No
&SCOPED-DEFINE CHILD-REC        False

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i}.                         /* DNC */
    DEF VAR P_NEW       AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR PI_InsCo    AS INT  INIT 12    NO-UNDO.
    DEF VAR PI_PolSerNo AS INT  INIT 12    NO-UNDO.
    DEF VAR PL_DiffCovers  AS LOG INIT yes NO-UNDO.
    DEF VAR PL_DefCovers   AS CHAR NO-UNDO.
    DEF VAR PD_CededPct    AS DEC  INIT 20 NO-UNDO.
    DEF VAR P_RETURN    AS CHAR            NO-UNDO.            /* DNC */
    FIND POLCOM WHERE POLCOM.Pol_SerNo = 103633 NO-LOCK NO-ERROR.
    FIND FIRST PERSONS WHERE PERSONS.PIN = 2208 NO-LOCK NO-ERROR.
    ASSIGN PI_InsCo = PERSONS.PIN
           PI_PolSerNo = POLCOM.Pol_SerNo
           P_Return = ""
           PL_DefCovers = "".
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW          AS LOG  NO-UNDO.
    DEF INPUT  PARAMETER PI_InsCo       AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PI_PolSerNo    AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PL_DiffCovers  AS LOG  NO-UNDO.
    DEF INPUT  PARAMETER PL_DefCovers   AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PD_CededPct    AS DEC  NO-UNDO.
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS CHAR NO-UNDO.
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR CRLF            AS CHAR  NO-UNDO.
DEF VAR i               AS INT   NO-UNDO.
DEF VAR LD_Work         AS DEC   NO-UNDO.
DEF VAR LD_SumIns       AS DEC   NO-UNDO.
DEF VAR LI_PolSerNo     AS INT   NO-UNDO.
DEF VAR LI_StrNo        AS INT   NO-UNDO.
DEF VAR LC_Product      AS CHAR  NO-UNDO.
DEF VAR LI_NbrSMA       AS INT   NO-UNDO.
DEF VAR LC_SMAList      AS CHAR  NO-UNDO.
DEF VAR LC_CVRList      AS CHAR  NO-UNDO.
DEF VAR LC_SUMList      AS CHAR  NO-UNDO.
DEF VAR LC_PolCVRList   AS CHAR  NO-UNDO.
DEF VAR LC_PolSUMList   AS CHAR  NO-UNDO.
DEF VAR LC_SRETURN      AS CHAR  NO-UNDO.
DEF VAR LD_SumInsured   AS DEC   NO-UNDO.
DEF VAR LD_CoverMaxSAR  AS DEC   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODTMPL COVERAGE T-COVERED

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW PRODTMPL.Order PRODTMPL.Cover ~
COVERAGE.Eng_Desc GetSumIns(PRODTMPL.Cover) 
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY HELP-BRW FOR EACH PRODTMPL ~
      WHERE PRODTMPL.Product = POLCOM.Product ~
 AND PRODTMPL.Str_No = POLCOM.Str_No NO-LOCK, ~
      EACH COVERAGE OF PRODTMPL NO-LOCK ~
    BY PRODTMPL.Order.
&Scoped-define TABLES-IN-QUERY-HELP-BRW PRODTMPL COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW PRODTMPL


/* Definitions for BROWSE KVRD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-KVRD-BRW T-COVERED.Cover T-COVERED.SI_Amt 
&Scoped-define ENABLED-FIELDS-IN-QUERY-KVRD-BRW T-COVERED.SI_Amt 
&Scoped-define FIELD-PAIRS-IN-QUERY-KVRD-BRW~
 ~{&FP1}SI_Amt ~{&FP2}SI_Amt ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-KVRD-BRW T-COVERED
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-KVRD-BRW T-COVERED
&Scoped-define OPEN-QUERY-KVRD-BRW OPEN QUERY KVRD-BRW FOR EACH T-COVERED NO-LOCK.
&Scoped-define TABLES-IN-QUERY-KVRD-BRW T-COVERED
&Scoped-define FIRST-TABLE-IN-QUERY-KVRD-BRW T-COVERED


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_OK B_Cancel B_Help LL_Standard HELP-BRW ~
Bn_SelectAll B_NEW SEL-LIST Bn_Select Bn_RemoveAll Bn_Remove KVRD-BRW ~
cFacCessionType 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Product POLCOM.Policy_No ~
POLCOM.Proposal POLCOM.PolicyName CURRENCY.Cur_Desc CURRENCY.Cur_Short 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LI_Choice LL_Standard SEL-LIST ~
cFacCessionType cNote LD_XoLoss LL_XoLoss LC_Insurance LD_CededPct ~
LD_TotalSAR LD_TotalFacSAR LD_XoFLossSAR 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header LI_Choice LD_XoLoss POLCOM.Product ~
POLCOM.Policy_No POLCOM.Proposal POLCOM.PolicyName CURRENCY.Cur_Desc ~
LC_Insurance LD_TotalSAR LD_TotalFacSAR CURRENCY.Cur_Short LD_XoFLossSAR 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetSumIns HELP-WIN 
FUNCTION GetSumIns RETURNS CHARACTER
  ( INPUT cCover AS CHAR )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Remove 
     LABEL "<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove Selected Coverage"
     FONT 4.

DEFINE BUTTON Bn_RemoveAll 
     LABEL "<<":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Remove All Coverages"
     FONT 4.

DEFINE BUTTON Bn_Select 
     LABEL ">":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include Selected Coverage"
     FONT 4.

DEFINE BUTTON Bn_SelectAll 
     LABEL ">>":L 
     SIZE 6.8 BY 1.24 TOOLTIP "Include All Coverages"
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons\cross":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Help DEFAULT 
     IMAGE-UP FILE "icons\cuehelp":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_NEW 
     LABEL "":L 
     SIZE 5.6 BY 1.38
     FONT 4.

DEFINE BUTTON B_Not 
     LABEL "":L 
     SIZE 2.8 BY .62
     FONT 4.

DEFINE BUTTON B_OK DEFAULT 
     IMAGE-UP FILE "icons\check":U
     IMAGE-INSENSITIVE FILE "icons\check-i":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Covers"
     FONT 4.

DEFINE VARIABLE cNote AS CHARACTER INITIAL "(*) Sum Insured is the Total Cover Sum Insured meaning 100%" 
     VIEW-AS EDITOR
     SIZE 34 BY 1.38 NO-BOX 
     FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "  Select Reinsured Covers" 
     VIEW-AS FILL-IN 
     SIZE 37 BY 1.05
     FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Insurance AS CHARACTER FORMAT " X(256)":U 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 83.6 BY .62 TOOLTIP "Risk Carrier"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_CededPct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Pct" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_TotalFacSAR AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Ceded Sum at Risk" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62 TOOLTIP "Ceded Sum at Risk"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_TotalSAR AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "of Total Sum at Risk" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_XoFLossSAR AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "with Treaty Sum at Risk" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_XoLoss AS DECIMAL FORMAT ">>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Excess of Loss Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 18.8 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cFacCessionType AS CHARACTER INITIAL "P" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Proportional", "P",
"Excess of Loss", "X"
     SIZE 20.6 BY 1.67
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE LI_Choice AS INTEGER INITIAL 3 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Covers", 1,
"Selected Covers", 3
     SIZE 19.2 BY 1.48
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-61
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19 BY 1.71.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 91.6 BY 3.62.

DEFINE RECTANGLE RECT-85
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 75.8 BY 3.38.

DEFINE VARIABLE SEL-LIST AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE NO-DRAG SORT SCROLLBAR-VERTICAL 
     SIZE 18.8 BY 5.81 TOOLTIP "Selected Insured Covers"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_Standard AS LOGICAL INITIAL no 
     LABEL "Standard Cession" 
     VIEW-AS TOGGLE-BOX
     SIZE 27.4 BY .81
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_XoLoss AS LOGICAL INITIAL no 
     LABEL "" 
     VIEW-AS TOGGLE-BOX
     SIZE 3.4 BY 1 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      PRODTMPL, 
      COVERAGE SCROLLING.

DEFINE QUERY KVRD-BRW FOR 
      T-COVERED SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _STRUCTURED
  QUERY HELP-BRW NO-LOCK DISPLAY
      PRODTMPL.Order COLUMN-LABEL "Seq" FORMAT "X(5)" COLUMN-FONT 4
      PRODTMPL.Cover FORMAT "X(10)"
      COVERAGE.Eng_Desc COLUMN-LABEL "Cover Description" FORMAT "X(38)"
            COLUMN-FONT 4
      GetSumIns(PRODTMPL.Cover) COLUMN-LABEL "Sum Insured" FORMAT "X(15)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 75.8 BY 10.43
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Insured Covers".

DEFINE BROWSE KVRD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS KVRD-BRW HELP-WIN _STRUCTURED
  QUERY KVRD-BRW DISPLAY
      T-COVERED.Cover FORMAT "X(10)"
      T-COVERED.SI_Amt COLUMN-LABEL " Sum  Insured (*)" FORMAT ">,>>>,>>>,>>9"
            COLUMN-FGCOLOR 1
  ENABLE
      T-COVERED.SI_Amt
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 34 BY 6.14
         BGCOLOR 15 FGCOLOR 4 FONT 8 TOOLTIP "Reinsured Covers".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     LC_Header AT ROW 1.24 COL 1.8 NO-LABEL
     B_OK AT ROW 4.24 COL 93.6 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 4.24 COL 99.6
     B_Help AT ROW 4.24 COL 105.8 HELP
          "Help"
     LI_Choice AT ROW 5.24 COL 73 HELP
          "Select Coverages" NO-LABEL
     LL_Standard AT ROW 6.67 COL 3
     B_Not AT ROW 7 COL 108.6
     HELP-BRW AT ROW 7.81 COL 1.8
     Bn_SelectAll AT ROW 7.81 COL 78.4
     B_NEW AT ROW 7.81 COL 87 HELP
          "Add a New Lot"
     SEL-LIST AT ROW 7.81 COL 93.2 HELP
          "Selected Coverages" NO-LABEL
     Bn_Select AT ROW 9.14 COL 78.4
     Bn_RemoveAll AT ROW 11.05 COL 85.8
     Bn_Remove AT ROW 12.38 COL 85.8
     KVRD-BRW AT ROW 14.48 COL 78.2
     cFacCessionType AT ROW 19.1 COL 3 HELP
          "Facultative Cession Type?" NO-LABEL
     cNote AT ROW 20.67 COL 78.2 NO-LABEL
     LD_XoLoss AT ROW 20.81 COL 49.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_XoLoss AT ROW 20.86 COL 20
     POLCOM.Product AT ROW 1.48 COL 53 COLON-ALIGNED
          LABEL "for Policy No" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.6 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Policy_No AT ROW 1.48 COL 62 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Proposal AT ROW 1.48 COL 96.6 COLON-ALIGNED FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.PolicyName AT ROW 2.43 COL 10.4 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 100.2 BY .62
          BGCOLOR 1 FGCOLOR 15 FONT 4
     CURRENCY.Cur_Desc AT ROW 3.1 COL 10.4 COLON-ALIGNED
          LABEL "C/Y" FORMAT " X(40)"
           VIEW-AS TEXT 
          SIZE 40.2 BY .62 TOOLTIP "Policy Currency"
          BGCOLOR 15 FGCOLOR 4 FONT 4
     LC_Insurance AT ROW 4.48 COL 7 COLON-ALIGNED
     LD_CededPct AT ROW 5.19 COL 7 COLON-ALIGNED
     LD_TotalSAR AT ROW 5.19 COL 43.8 COLON-ALIGNED
     LD_TotalFacSAR AT ROW 5.91 COL 43.8 COLON-ALIGNED
     CURRENCY.Cur_Short AT ROW 13.76 COL 90
          LABEL "in" FORMAT " X(4)"
           VIEW-AS TEXT 
          SIZE 9.8 BY .62
          BGCOLOR 1 FGCOLOR 14 FONT 4
     LD_XoFLossSAR AT ROW 19.95 COL 49.2 COLON-ALIGNED
     RECT-61 AT ROW 4.05 COL 93
     "of:" VIEW-AS TEXT
          SIZE 2.8 BY .62 AT ROW 5.19 COL 69.8
     "Reinsured" VIEW-AS TEXT
          SIZE 12 BY .71 AT ROW 7 COL 94.4
          FGCOLOR 0 
     " Facultative Cession Type" VIEW-AS TEXT
          SIZE 25.8 BY .67 AT ROW 18.38 COL 3.2
          FONT 4
     RECT-85 AT ROW 18.67 COL 1.8
     " Ceding" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 3.76 COL 3
          FONT 4
     RECT-84 AT ROW 4.05 COL 1.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1 SCROLLABLE 
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: T-COVERED T "?" NO-UNDO ims POLATM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW HELP-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Selecting Reinsured Covers..."
         COLUMN             = 23.2
         ROW                = 3.33
         HEIGHT             = 21.24
         WIDTH              = 113
         MAX-HEIGHT         = 21.24
         MAX-WIDTH          = 113
         VIRTUAL-HEIGHT     = 21.24
         VIRTUAL-WIDTH      = 113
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
/* BROWSE-TAB HELP-BRW B_Not HELP-FRAME */
/* BROWSE-TAB KVRD-BRW Bn_Remove HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR BUTTON B_Not IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR cNote IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cNote:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Desc IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1 EXP-LABEL EXP-FORMAT                             */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Insurance IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CededPct IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotalFacSAR IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TotalSAR IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_XoFLossSAR IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_XoLoss IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET LI_Choice IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX LL_XoLoss IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE RECT-61 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-84 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-85 IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _TblList          = "ims.PRODTMPL,ims.COVERAGE OF ims.PRODTMPL"
     _Options          = "NO-LOCK"
     _OrdList          = "ims.PRODTMPL.Order|yes"
     _Where[1]         = "PRODTMPL.Product = POLCOM.Product
 AND PRODTMPL.Str_No = POLCOM.Str_No"
     _FldNameList[1]   > ims.PRODTMPL.Order
"PRODTMPL.Order" "Seq" "X(5)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[2]   > ims.PRODTMPL.Cover
"PRODTMPL.Cover" ? "X(10)" "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Cover Description" "X(38)" "character" ? ? 4 ? ? ? no ?
     _FldNameList[4]   > "_<CALC>"
"GetSumIns(PRODTMPL.Cover)" "Sum Insured" "X(15)" ? ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME HELP-FRAME
/* Query rebuild information for FRAME HELP-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME HELP-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE KVRD-BRW
/* Query rebuild information for BROWSE KVRD-BRW
     _TblList          = "Temp-Tables.T-COVERED"
     _FldNameList[1]   > Temp-Tables.T-COVERED.Cover
"T-COVERED.Cover" ? "X(10)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > Temp-Tables.T-COVERED.SI_Amt
"T-COVERED.SI_Amt" " Sum  Insured (*)" ">,>>>,>>>,>>9" "decimal" ? 1 ? ? ? ? yes ?
     _Query            is NOT OPENED
*/  /* BROWSE KVRD-BRW */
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


&Scoped-define SELF-NAME Bn_Remove
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Remove HELP-WIN
ON CHOOSE OF Bn_Remove IN FRAME HELP-FRAME /* < */
DO:
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  LC_TEXT = SEL-LIST:LIST-ITEMS.
  n = SEL-LIST:NUM-ITEMS.
  IF n > 0 THEN DO:
     DO i = n TO 1 By -1:
        IF SEL-LIST:IS-SELECTED(i) THEN DO:
           LC_Work = ENTRY(i, SEL-LIST:LIST-ITEMS).
           FIND T-COVERED WHERE T-COVERED.Cover = LC_Work EXCLUSIVE NO-WAIT NO-ERROR.
           IF AVAILABLE T-COVERED THEN DELETE T-COVERED.
           LL_WORK = SEL-LIST:DELETE(i).
           LL_Standard = (IF SEL-LIST:LIST-ITEMS = ? OR
                             SEL-LIST:LIST-ITEMS = "" THEN yes ELSE no).
        END.
     END.
     OPEN QUERY KVRD-BRW FOR EACH T-COVERED NO-LOCK.
     DISPLAY SEL-LIST LL_Standard
        WITH FRAME HELP-FRAME.
     IF SEL-LIST:NUM-ITEMS = 0 THEN
        APPLY "ENTRY" TO HELP-BRW.
     ELSE
        APPLY "ENTRY" TO SEL-LIST.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) in List!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_RemoveAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_RemoveAll HELP-WIN
ON CHOOSE OF Bn_RemoveAll IN FRAME HELP-FRAME /* << */
DO:
   ASSIGN SEL-LIST:LIST-ITEMS = ""
          LL_Standard = yes.
   FOR EACH T-COVERED:
       DELETE T-COVERED.
   END.
   OPEN QUERY KVRD-BRW FOR EACH T-COVERED.
   DISPLAY SEL-LIST LL_Standard 
      WITH FRAME HELP-FRAME.
   APPLY "ENTRY" TO HELP-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Select HELP-WIN
ON CHOOSE OF Bn_Select IN FRAME HELP-FRAME /* > */
DO:
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  ASSIGN LC_TEXT = ""
         n = HELP-BRW:NUM-SELECTED-ROWS.
  IF n > 0 THEN DO:
     DO i = 1 TO n:
        IF HELP-BRW:FETCH-SELECTED-ROW(i)     AND
           (SEL-LIST:LOOKUP({&MAIN-KEY}) = 0  AND
            SEL-LIST:LOOKUP("!" + {&MAIN-KEY}) = 0) THEN DO:
           LC_TEXT = LC_TEXT + "," + {&MAIN-KEY}.
           CREATE T-COVERED.
           ASSIGN T-COVERED.Cover  = PRODTMPL.Cover.
           ASSIGN T-COVERED.SI_Amt = DECIMAL(GetSumIns(PRODTMPL.Cover)).
        END.
     END.
     IF LC_TEXT <> "" THEN
        ASSIGN LL_WORK = SEL-LIST:ADD-LAST(SUBSTR(LC_TEXT,2))
               LL_Standard = no.
     OPEN QUERY KVRD-BRW FOR EACH T-COVERED.
     DISPLAY SEL-LIST LL_Standard
        WITH FRAME HELP-FRAME.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) in Browse!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_SelectAll HELP-WIN
ON CHOOSE OF Bn_SelectAll IN FRAME HELP-FRAME /* >> */
DO:
   ASSIGN LC_WORK = "".
   FOR EACH {&MAIN-TABLE} WHERE POLATM.Pol_SerNo = LI_PolSerNo 
                            AND POLATM.SMA_No = 1 NO-LOCK:
       LD_SumInsured = DECIMAL(GetSumIns(PRODTMPL.Cover)).
       IF LD_SumInsured > 0 THEN DO:
          LC_WORK = LC_WORK + "," + {&MAIN-KEY}.
          CREATE T-COVERED.
          ASSIGN T-COVERED.Cover  = PRODTMPL.Cover
                 T-COVERED.SI_Amt = LD_SumInsured.
       END.
   END.
   ASSIGN SEL-LIST:LIST-ITEMS = SUBSTR(LC_WORK, 2).
   OPEN QUERY KVR-BRW FOR EACH T-COVERED.
   DISPLAY SEL-LIST
      WITH FRAME HELP-FRAME.
   APPLY "ENTRY" TO SEL-LIST.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel HELP-WIN
ON CHOOSE OF B_Cancel IN FRAME HELP-FRAME /* Cancel */
DO:
  P_RETURN = LC_SRETURN. 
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
ON CHOOSE OF B_NEW IN FRAME HELP-FRAME
DO:
  {help\FH-New.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Not
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Not HELP-WIN
ON CHOOSE OF B_Not IN FRAME HELP-FRAME
DO:
  /*
  DEF VAR n       AS INT NO-UNDO.
  DEF VAR i       AS INT NO-UNDO.
  DEF VAR LC_OLD  AS CHAR NO-UNDO.
  DEF VAR LC_TEXT AS CHAR NO-UNDO.
  ASSIGN LC_TEXT = SEL-LIST:LIST-ITEMS
         n = SEL-LIST:NUM-ITEMS.
  IF n > 0 THEN DO:
     LC_TEXT = "".
     DO i = 1 TO n:
        IF SEL-LIST:IS-SELECTED(i) THEN DO:
           ASSIGN LC_WORK = SEL-LIST:ENTRY(i)
                  LC_OLD  = LC_WORK.
           IF SUBSTR(LC_WORK,1,1) = "!" 
           THEN LC_WORK = SUBSTR(LC_WORK,2).
           ELSE LC_WORK = "!" + LC_WORK.
           ASSIGN LC_TEXT = LC_TEXT + "," + LC_WORK.
        END.
        ELSE
           ASSIGN LC_TEXT = LC_TEXT + "," + SEL-LIST:ENTRY(i).
     END.
     ASSIGN SEL-LIST:LIST-ITEMS = SUBSTR(LC_TEXT,2).
     DISPLAY SEL-LIST
        WITH FRAME HELP-FRAME.
     APPLY "ENTRY" TO SEL-LIST.
  END. 
  ELSE DO:
    MESSAGE "No Selected Item(s) to Negate!"
       VIEW-AS ALERT-BOX ERROR 
         IN WINDOW CURRENT-WINDOW. /* ACTIVE-WINDOW.*/
    RETURN NO-APPLY.
  END.
  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK HELP-WIN
ON CHOOSE OF B_OK IN FRAME HELP-FRAME /* Select */
DO:
   DEF VAR i         AS INT   NO-UNDO.
   DEF VAR LC_XoLoss AS CHAR  NO-UNDO.
   DEF VAR LD_MaxSAR AS DEC   NO-UNDO.
   DEF VAR LD_RISAR  AS DEC   NO-UNDO.
   
   RUN ValidateData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LC_XoLoss = (IF LD_XoLoss > 0 
                          THEN ("WITH EXCESS OF LOSS: " + TRIM(STRING(LD_XoLoss,">>>,>>>,>>>,>>9")) + " " + CURRENCY.Cur_Short)
                          ELSE "")
          LD_MaxSAR = 0.
   CASE LI_Choice:
        WHEN 1 THEN DO:
           IF SEL-LIST:NUM-ITEMS > 0 THEN DO:
              LL_Work = no.
              MESSAGE "You Have Selected to Reinsure ALL Covers" SKIP
                      "Although the List of Selected Covers is Not Empty." SKIP(1)
                      "This will Consider Same Covers as Original Policy," SKIP
                      LC_XoLoss SKIP(1)
                      "          Would you still want to Proceed?" SKIP(1)
                 VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                TITLE "Please Confirm..."
               UPDATE LL_Work.
              IF NOT LL_Work THEN RETURN NO-APPLY.
           END.
           P_RETURN = "*|*|*|" + TRIM(STRING(LD_XoLoss,">>>>>>>>>>>9")).
           ASSIGN LD_MaxSAR = LD_CoverMaxSAR.
        END.
        WHEN 2 THEN DO:
             DO i = 1 TO SEL-LIST:NUM-ITEMS:
                P_RETURN = P_RETURN + ",!" + SEL-LIST:ENTRY(i).
             END.
             P_RETURN = SUBSTR(P_RETURN,2) + ",*".
         END.
        WHEN 3 THEN DO:
             IF SEL-LIST:LIST-ITEMS = ? THEN DO:
                LL_Work = no.
                MESSAGE "No Specific Cover was Selected!" SKIP(1)
                        "This will Consider Same Covers as Original Policy," SKIP
                        LC_XoLoss  SKIP(1)
                        "          Would you still want to Proceed?" SKIP(1)
                   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                  TITLE "Please Confirm..."
                 UPDATE LL_Work.
                IF NOT LL_Work THEN RETURN NO-APPLY.
                ASSIGN P_RETURN = "*|*|*|" + TRIM(STRING(LD_XoLoss,">>>>>>>>>>>9"))
                       LD_MaxSAR = LD_CoverMaxSAR.
             END.
             ELSE DO:
                ASSIGN LC_SMAList = "*"
                       LC_CVRList = ""
                       LC_SUMList = ""
                       LC_Work    = "".
                FOR EACH T-COVERED NO-LOCK:
                    IF T-COVERED.SI_Amt = 0 THEN DO:
                       ASSIGN LC_Work = LC_Work + "," + T-COVERED.Cover.
                    END.
                    ELSE DO:
                       ASSIGN LC_CVRList = LC_CVRList + "," + T-COVERED.Cover
                              LC_SUMList = LC_SUMList + "," + 
                                           TRIM(STRING(T-COVERED.SI_Amt,">>>>>>>>>>>9")).
                       IF T-COVERED.SI_Amt > LD_MaxSAR THEN
                          LD_MaxSAR = T-COVERED.SI_Amt.
                    END. 
                END.
                IF LC_CvrList = "" THEN DO:
                   MESSAGE "No Cover is Selected!" SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                   RETURN NO-APPLY.
                END.
                IF LC_Work <> "" THEN DO:
                   LL_Work = no.
                   MESSAGE "The Following Cover(s):" SKIP(1)
                           SUBSTR(LC_Work,2) SKIP(1)
                           "Will Not be Reinsured since their Sum Insured is NIL!" SKIP(1)
                           "          Would you still want to Proceed?" SKIP(1)
                      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                     TITLE "Please Confirm..."
                    UPDATE LL_Work.
                   IF NOT LL_Work THEN RETURN NO-APPLY.
                END.
                ASSIGN P_RETURN = LC_SMAList + "|" +
                                  SUBSTR(LC_CVRList,2) + "|" +
                                  SUBSTR(LC_SUMList,2) + "|" +
                                  TRIM(STRING(LD_XoLoss,">>>>>>>>>>>9")).
             END.
         END.
   END CASE.
   LD_RISAR = ROUND(LD_MaxSAR * LD_CededPct / 100, 0).
   IF cFacCessionType = "P" THEN DO:
      IF LD_XoLoss > 0 AND
         LD_XoLoss >= LD_RISAR THEN DO:
         MESSAGE "You are buying" LD_CededPct:SCREEN-VALUE "Reinsurance Cover for:" SKIP(1)
                 "    a Maximum Sum Insured of:" TRIM(STRING(LD_MaxSAR,">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP
                 "                   = Sum Reinsured:" TRIM(STRING(LD_RISAR,">>>,>>>,>>>,>>9")) SKIP
                 "      with an Excess of Loss of:" TRIM(STRING(LD_XoLoss,">>>,>>>,>>>,>>9")) "!!!!!!" SKIP(1)
                 "Sorry, but I cannot allow this, unless of course," SKIP
                 "your original policy includes the Clause:" SKIP(1)
                 "  SUBJECT TO NO CLAIM PAYMENT! " SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Are you Serious?".
         RETURN NO-APPLY.
      END.
  END.
  ELSE DO:
      IF LD_XoLoss < LD_XofLossSAR THEN DO:
         MESSAGE "You are buying" LD_CededPct:SCREEN-VALUE "Reinsurance Cover" SKIP(1)
                 "with an Excess of Loss of:" TRIM(STRING(LD_XoLoss,">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP(1)
                 "which is LESS than the Total Treaty CESSION of:" TRIM(STRING(LD_XofLossSAR,">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Wrong Excess of Loss?".
         RETURN NO-APPLY.
      END.
      LD_Work = LD_TotalSAR.
      IF LD_XoLoss >= LD_Work THEN DO:
         MESSAGE "You are buying" LD_CededPct:SCREEN-VALUE "R/I Cover:" TRIM(STRING(LD_TotalFacSAR,">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP(1)
                 "    with an Excess of Loss of:" TRIM(STRING(LD_XoLoss,">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short "where," SKIP(1)
                 " (a) Total Sum at Risk=" TRIM(STRING(LD_TotalSAR,">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short "and" SKIP
                 " (b) a Total Treaty Cession of:" TRIM(STRING(LD_XofLossSAR,">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Wrong Excess of Loss?".
         RETURN NO-APPLY.
      END.
  END.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
      MESSAGE "RETURNED VALUE IS:" SKIP(1)
              "[" + P_RETURN + "]"
         VIEW-AS ALERT-BOX INFORMATION.
  &ENDIF
  APPLY "GO" TO FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cFacCessionType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFacCessionType HELP-WIN
ON VALUE-CHANGED OF cFacCessionType IN FRAME HELP-FRAME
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
   /* help\FH-DefSl.i */
   IF Bn_Select:SENSITIVE THEN
      APPLY "CHOOSE" TO Bn_Select.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
  IF NOT AVAILABLE {&MAIN-TABLE} THEN
     ASSIGN Bn_Select:SENSITIVE    = no
            Bn_SelectAll:SENSITIVE = no.
  ELSE DO:
     ASSIGN Bn_Select:SENSITIVE    = (HELP-BRW:NUM-SELECTED-ROWS > 0)
            Bn_SelectAll:SENSITIVE = yes.  
  END.
  ASSIGN Bn_Remove:SENSITIVE    = no
         Bn_RemoveAll:SENSITIVE = no
         B_Not:SENSITIVE        = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON VALUE-CHANGED OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE PRODTMPL THEN DO:
      FIND T-COVERED WHERE T-COVERED.Cover = PRODTMPL.Cover NO-LOCK NO-ERROR.
      IF AVAILABLE T-COVERED THEN DO:
         REPOSITION KVRD-BRW TO RECID RECID(T-COVERED).
         i = KVRD-BRW:GET-REPOSITIONED-ROW().
         KVRD-BRW:SET-REPOSITIONED-ROW(i,"CONDITIONAL").
      END.
      ASSIGN Bn_Select:SENSITIVE = (SEL-LIST:LOOKUP({&MAIN-KEY}) = 0).
   END.
   ELSE DO:
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME KVRD-BRW
&Scoped-define SELF-NAME KVRD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL KVRD-BRW HELP-WIN
ON ENTRY OF KVRD-BRW IN FRAME HELP-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL KVRD-BRW HELP-WIN
ON VALUE-CHANGED OF KVRD-BRW IN FRAME HELP-FRAME
DO:
   IF AVAILABLE T-COVERED THEN DO:
      FIND PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                      AND PRODTMPL.Str_No  = POLCOM.Str_No
                      AND PRODTMPL.Cover = T-COVERED.Cover NO-LOCK NO-ERROR.
      IF AVAILABLE PRODTMPL THEN DO:
         REPOSITION HELP-BRW TO RECID RECID(PRODTMPL).
         i = HELP-BRW:GET-REPOSITIONED-ROW().
         HELP-BRW:SET-REPOSITIONED-ROW(i,"CONDITIONAL").
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME T-COVERED.SI_Amt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL T-COVERED.SI_Amt KVRD-BRW _BROWSE-COLUMN HELP-WIN
ON LEAVE OF T-COVERED.SI_Amt IN BROWSE KVRD-BRW /*  Sum  Insured (*) */
DO:
    ASSIGN LD_Work = T-COVERED.SI_Amt
           T-COVERED.SI_Amt = DECIMAL(T-COVERED.SI_Amt:SCREEN-VALUE IN BROWSE KVRD-BRW).
    IF LD_Work = T-COVERED.SI_Amt THEN RETURN.
    IF T-COVERED.SI_Amt > 0 THEN DO:
       LD_SumIns = DECIMAL(GetSumIns(T-COVERED.Cover)).
       IF LD_SumIns < T-COVERED.SI_Amt THEN DO:
          IF LD_SumIns = 0 THEN DO:
             IF PL_DiffCovers THEN DO:
                IF T-COVERED.SI_Amt > LD_CoverMaxSAR THEN DO:
                   MESSAGE "You're Reinsuring Cover:" T-COVERED.Cover SKIP(1)
                           "with a Sum Insured of:" TRIM(STRING(T-COVERED.SI_Amt, ">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP
                           "which is Greater than:" TRIM(STRING(LD_CoverMaxSAR, ">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP
                           "      (the Highest Sum Insured)!" SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                   T-COVERED.SI_Amt = 0.
                   DISPLAY T-COVERED.SI_Amt WITH BROWSE KVRD-BRW.
                   RETURN NO-APPLY.
                END.
                MESSAGE "ATTENTION!" SKIP(1)
                        "You're Reinsuring Cover:" T-COVERED.Cover SKIP
                        "which is Not Covered under the Original Risk!" SKIP(1)
                   VIEW-AS ALERT-BOX WARNING.
             END.
             ELSE DO:
                MESSAGE "You're Reinsuring Cover:" T-COVERED.Cover SKIP
                        "which is Not Covered under the Original Risk!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                T-COVERED.SI_Amt = 0.
                DISPLAY T-COVERED.SI_Amt WITH BROWSE KVRD-BRW.
             END.
          END.
          ELSE DO:
             MESSAGE "Reinsured Sum Insured:" TRIM(STRING(T-COVERED.SI_Amt, ">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP
                     "is Greater than Original Risk Sum Insured:" TRIM(STRING(LD_SumIns, ">>>,>>>,>>>,>>9")) CURRENCY.Cur_Short SKIP(1)
                     "This is too much to tolerate!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             T-COVERED.SI_Amt = 0.
             DISPLAY T-COVERED.SI_Amt WITH BROWSE KVRD-BRW.
          END.
       END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_XoLoss
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_XoLoss HELP-WIN
ON LEAVE OF LD_XoLoss IN FRAME HELP-FRAME /* Excess of Loss Amount */
DO:
   ASSIGN LD_XoLoss.
   IF cFacCessionType = "P" AND
      LD_XoLoss = 0 THEN DO:
      ASSIGN LL_XoLoss = no.
      DISPLAY LL_XoLoss WITH FRAME HELP-FRAME.
      DISABLE LD_XoLoss WITH FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Choice
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Choice HELP-WIN
ON ENTRY OF LI_Choice IN FRAME HELP-FRAME
DO:
   ASSIGN Bn_Remove:SENSITIVE = no
          Bn_RemoveAll:SENSITIVE = no
          Bn_Select:SENSITIVE = no
          Bn_SelectAll:SENSITIVE = no
          B_Not:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Choice HELP-WIN
ON VALUE-CHANGED OF LI_Choice IN FRAME HELP-FRAME
DO:
   ASSIGN LI_Choice
          B_Not:SENSITIVE = (LI_Choice = 2).
   IF LI_Choice = 1 THEN DO:
      ASSIGN LL_Standard = yes AND NOT LL_XoLoss
             Bn_RemoveAll:SENSITIVE = yes.
      APPLY "CHOOSE" TO Bn_RemoveAll.
      Bn_RemoveAll:SENSITIVE = no.
   END.
   ELSE DO:
      ASSIGN LL_Standard = no.
      IF SEL-LIST:NUM-ITEMS > 0 THEN
         ASSIGN LC_WORK = REPLACE(SEL-LIST:LIST-ITEMS, "!", "")
                SEL-LIST:LIST-ITEMS = LC_WORK.
      DISPLAY LL_Standard SEL-LIST
         WITH FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Standard
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Standard HELP-WIN
ON VALUE-CHANGED OF LL_Standard IN FRAME HELP-FRAME /* Standard Cession */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_XoLoss
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_XoLoss HELP-WIN
ON VALUE-CHANGED OF LL_XoLoss IN FRAME HELP-FRAME
DO:
   IF cFacCessionType = "X" THEN DO:
      {incl\NoChgTB.i}
      RETURN NO-APPLY.
   END.
   ASSIGN LL_XoLoss.
   IF LL_XoLoss THEN DO:
      ENABLE LD_XoLoss WITH FRAME HELP-FRAME.
      APPLY "ENTRY" TO LD_XoLoss.
   END.
   ELSE DO:
      LD_XoLoss = 0.
      DISPLAY LD_XoLoss WITH FRAME HELP-FRAME.
      DISABLE LD_XoLoss WITH FRAME HELP-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-LIST
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-LIST HELP-WIN
ON ENTRY OF SEL-LIST IN FRAME HELP-FRAME
DO:
  ASSIGN Bn_Remove:SENSITIVE    = (SEL-LIST:NUM-ITEMS > 0)
         Bn_RemoveAll:SENSITIVE = (SEL-LIST:NUM-ITEMS > 0)
         Bn_Select:SENSITIVE    = no
         Bn_SelectAll:SENSITIVE = no
         B_Not:SENSITIVE        = False AND (LI_Choice = 3) AND 
                                  (SEL-LIST:NUM-ITEMS > 0).
  IF SEL-LIST:NUM-ITEMS = 0 THEN
     APPLY "BACK-TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-LIST HELP-WIN
ON LEFT-MOUSE-DBLCLICK OF SEL-LIST IN FRAME HELP-FRAME
DO:
   APPLY "CHOOSE" TO Bn_Remove.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK HELP-WIN 


/* ***************************  Main Block  *************************** */
FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".

ASSIGN CRLF = CHR(13) + CHR(10)
       LI_PolSerNo = POLCOM.Pol_SerNo
       LI_StrNo    = POLCOM.Str_No
       LC_Product  = POLCOM.Product.
RUN SetLists.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

RUN lib\GetPName.p (PI_InsCo, no, OUTPUT LC_Insurance).
FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR".

{help\FH-MainS.i}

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
  DISPLAY LC_Header LI_Choice LL_Standard SEL-LIST cFacCessionType cNote 
          LD_XoLoss LL_XoLoss LC_Insurance LD_CededPct LD_TotalSAR 
          LD_TotalFacSAR LD_XoFLossSAR 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Desc CURRENCY.Cur_Short 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Product POLCOM.Policy_No POLCOM.Proposal POLCOM.PolicyName 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_OK B_Cancel B_Help LL_Standard HELP-BRW Bn_SelectAll B_NEW SEL-LIST 
         Bn_Select Bn_RemoveAll Bn_Remove KVRD-BRW cFacCessionType 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLists HELP-WIN 
PROCEDURE SetLists :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   ASSIGN LL_Work = no
          LD_TotalSAR = 0
          LD_TotalFacSAR = 0
          LC_SRETURN = P_RETURN
          LI_NbrSMA = POLCOM.Nbr_Risks
          LC_PolCVRList = ""
          LC_PolSUMList = ""
          LD_CededPct = PD_CededPct.
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                      AND CESSION.CessStatus <> "8" NO-LOCK:
       ASSIGN cFacCessionType = (IF (cFacCessionType = "X" OR CESSION.SpcFac) THEN "X" ELSE "P")
              LD_XofLossSAR   = LD_XofLossSAR + CESSION.SpcFacSAR
              LD_TotalSAR     = LD_TotalSAR + CESSION.Sum_at_Risk
              LD_TotalFacSAR  = LD_TotalFacSAR + ROUND(CESSION.Sum_at_Risk * LD_CededPct / 100, 0).
   END.
   FOR EACH POLATM WHERE POLATM.Pol_SerNo = LI_PolSerNo NO-LOCK:
       IF POLATM.SI_Amt > LD_CoverMaxSAR THEN
          LD_CoverMaxSAR = POLATM.SI_Amt.
       i = LOOKUP(POLATM.Cover, LC_PolCVRList). 
       IF i = 0 THEN DO:
          ASSIGN LC_PolCvrList = LC_PolCvrList + "," + POLATM.Cover
                 LC_PolSumList = LC_PolSumList + "," + TRIM(STRING(POLATM.SI_Amt, ">>>>>>>>>>>9")).
       END.
       ELSE DO:
          IF DECIMAL(ENTRY(i,LC_PolSumList)) < POLATM.SI_Amt THEN
             ASSIGN ENTRY(i,LC_PolSumList) = TRIM(STRING(POLATM.SI_Amt, ">>>>>>>>>>>9")).
       END.
   END.
   IF LC_PolCvrList <> "" THEN DO:
      ASSIGN LC_PolCvrList = SUBSTR(LC_PolCvrList,2)
             LC_PolSumList = SUBSTR(LC_PolSumList,2).
   END.
   IF P_RETURN = "" THEN DO:
      ASSIGN LC_SMAList = "*"
             LD_XoLoss  = 0.
      IF PL_DefCovers = "" THEN DO:
         ASSIGN LC_CVRList = "*"
                LC_SUMList = "*".
      END.
      ELSE DO:
         ASSIGN LC_CVRList = PL_DefCovers
                LC_SUMList = FILL(",0", NUM-ENTRIES(PL_DefCovers))
                LC_SUMList = SUBSTR(LC_SUMList,2).
      END.
   END.
   ELSE DO:
      ASSIGN LC_SMAList = ENTRY(1, P_RETURN, "|")
             LC_CVRList = ENTRY(2, P_RETURN, "|")
             LC_SUMList = ENTRY(3, P_RETURN, "|").
      IF NUM-ENTRIES(P_Return,"|") > 3 THEN
         ASSIGN LD_XoLoss = DECIMAL(ENTRY(4, P_RETURN, "|")).
   END.
   ASSIGN LL_XoLoss = (LD_XoLoss > 0).
   IF LC_CVRList = "*" THEN DO:
      ASSIGN LL_Standard = yes
             P_RETURN = "".
   END.
   ELSE DO:
      ASSIGN LL_Standard = no
             P_RETURN = "".
      DO i = 1 TO NUM-ENTRIES(LC_CVRList):
         CREATE T-COVERED.
         ASSIGN T-COVERED.Cover  = ENTRY(i, LC_CVRList)
                T-COVERED.SI_Amt = DECIMAL(ENTRY(i, LC_SUMList))
                P_RETURN = P_RETURN + "," + T-COVERED.Cover.
      END.
      P_RETURN = SUBSTR(P_RETURN,2).
   END.
   IF cFacCessionType = "X" THEN DO:
      ASSIGN LL_XoLoss = yes
             LL_XoLoss:SCREEN-VALUE = "yes"
             LL_XoLoss:SENSITIVE = no
             LL_Standard = no.
   END.
   ELSE DO:
      ASSIGN LL_XoLoss:SENSITIVE = yes.
   END.
   ASSIGN LD_XoLoss:SENSITIVE = LL_XoLoss.
   OPEN QUERY KVRD-BRW FOR EACH T-COVERED.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData HELP-WIN 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   IF cFacCessionType = "X" THEN DO:
      IF LD_XoLoss <= 0 THEN DO:
         MESSAGE "Invalid Excess of Loss Amount!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   ELSE DO:
      IF LL_XoLoss AND 
         LD_XoLoss <= 0 THEN DO:
         MESSAGE "Invalid Excess of Loss Amount!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetSumIns HELP-WIN 
FUNCTION GetSumIns RETURNS CHARACTER
  ( INPUT cCover AS CHAR ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
DEF VAR cSumIns   AS CHAR  NO-UNDO.
  i = LOOKUP(cCover, LC_PolCvrList).
  IF i > 0 THEN 
     cSumIns = TRIM(STRING(DECIMAL(ENTRY(i, LC_PolSumList)), ">>>,>>>,>>>,>>9")).
  ELSE
     cSumIns = "".
  RETURN cSUmIns.

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


