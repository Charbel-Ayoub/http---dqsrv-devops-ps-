&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME HELP-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS HELP-WIN 
/*----------------------------------------------------------------------------
         File:  help\XLFacCover.w
  Description:  Excess of Loss Facultative Cession Covered
       Author:  N.Salloum
        Notes:  The Return Value is Structured as:
                List (iOrder|Class,Prem,inExcessOf,MaxLiability|...)
------------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    XLCESSION
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    lib\NotYet.p
&SCOPED-DEFINE MAIN-TABLE       XLCESSION
&SCOPED-DEFINE MAIN-KEY         XLCESSION.Class_Code
&SCOPED-DEFINE MAIN-DESC        ""
&SCOPED-DEFINE WHERE-CLAUSE     , EACH CLOFBUS WHERE CLOFBUS.Class_Code = XLCESSION.Class_Code
&SCOPED-DEFINE MAIN-BY          
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE SELECTION-LIST   No
&SCOPED-DEFINE CHILD-REC        False
&SCOPED-DEFINE SET-FOCUS        1

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i}.                         /* DNC */
    DEF VAR P_NEW       AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR PI_InsCo    AS INT  INIT 12    NO-UNDO.
    DEF VAR PI_PolSerNo AS INT  INIT 12    NO-UNDO.
    DEF VAR PD_CededPrem   AS DEC  INIT 20 NO-UNDO.
    DEF VAR PD_CededPct    AS DEC  INIT 20 NO-UNDO.
    DEF VAR PD_ComRate     AS DEC  INIT 10 NO-UNDO.
    DEF VAR PD_RemainingPct AS DEC INIT 10 NO-UNDO.
    DEF VAR P_RETURN    AS CHAR            NO-UNDO.            /* DNC */
    FIND POLCOM WHERE POLCOM.Pol_SerNo = 103633 NO-LOCK NO-ERROR.
    FIND FIRST PERSONS WHERE PERSONS.PIN = 2208 NO-LOCK NO-ERROR.
    ASSIGN PI_InsCo = PERSONS.PIN
           PI_PolSerNo = POLCOM.Pol_SerNo
           P_Return = "".
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW          AS LOG  NO-UNDO.
    DEF INPUT  PARAMETER PI_InsCo       AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PI_PolSerNo    AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PD_CededPrem   AS DEC  NO-UNDO.
    DEF INPUT  PARAMETER PD_CededPct    AS DEC  NO-UNDO.
    DEF INPUT  PARAMETER PD_ComRate     AS DEC  NO-UNDO.
    DEF INPUT  PARAMETER PD_RemainingPct AS DEC  NO-UNDO.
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
DEF VAR cList           AS CHAR  NO-UNDO.
DEF VAR LL_Adjust       AS LOG   NO-UNDO.
DEF TEMP-TABLE XLCESSION NO-UNDO
    FIELD Class_Code   LIKE CESSION.Class_Code 
    FIELD NetPremium   LIKE CESSION.NetPremium 
    FIELD InExcessOf   LIKE CESSION.FacSAR
    FIELD MaxLiability LIKE CESSION.FacSAR
    FIELD TTYSAR       LIKE CESSION.FacSAR
    FIELD TotalSAR     LIKE CESSION.FacSAR
    INDEX XLCESSION Class_Code.

DEF BUFFER B-XLCESSION FOR XLCESSION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME HELP-FRAME
&Scoped-define BROWSE-NAME HELP-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES XLCESSION CLOFBUS

/* Definitions for BROWSE HELP-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-HELP-BRW XLCESSION.Class_Code CLOFBUS.Class_Desc XLCESSION.TotalSAR XLCESSION.TTYSAR XLCESSION.InExcessOf XLCESSION.MaxLiability XLCESSION.NetPremium   
&Scoped-define ENABLED-FIELDS-IN-QUERY-HELP-BRW XLCESSION.NetPremium   
&Scoped-define FIELD-PAIRS-IN-QUERY-HELP-BRW~
 ~{&FP1}NetPremium ~{&FP2}NetPremium ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-HELP-BRW XLCESSION
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-HELP-BRW XLCESSION
&Scoped-define SELF-NAME HELP-BRW
&Scoped-define OPEN-QUERY-HELP-BRW OPEN QUERY {&SELF-NAME} FOR EACH XLCESSION, ~
             EACH CLOFBUS WHERE CLOFBUS.Class_Code = XLCESSION.Class_Code NO-LOCK.
&Scoped-define TABLES-IN-QUERY-HELP-BRW XLCESSION CLOFBUS
&Scoped-define FIRST-TABLE-IN-QUERY-HELP-BRW XLCESSION


/* Definitions for FRAME HELP-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-HELP-FRAME ~
    ~{&OPEN-QUERY-HELP-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_OK B_Cancel B_Help HELP-BRW 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Product POLCOM.Policy_No ~
POLCOM.Proposal POLCOM.PolicyName CURRENCY.Cur_Desc 
&Scoped-Define DISPLAYED-OBJECTS LC_Header LI_Order LC_Insurance ~
LD_CededPct LD_TotalSAR LD_RemainingPct LD_TotalFacSAR LD_CededPrem ~
LD_ComRate LD_XoFLossSAR LD_XoLoss 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Header POLCOM.Product POLCOM.Policy_No ~
POLCOM.Proposal POLCOM.PolicyName LC_Insurance LD_TotalSAR LD_TotalFacSAR ~
LD_CededPrem LD_XoFLossSAR CURRENCY.Cur_Desc LD_XoLoss 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR HELP-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_AdjustMaxLiability 
     LABEL "Adjust Max. Liability" 
     SIZE 23.4 BY 1.14 TOOLTIP "Adjust Maximum Liability"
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

DEFINE BUTTON B_OK 
     IMAGE-UP FILE "icons\check":U
     IMAGE-INSENSITIVE FILE "icons\check-i":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Return Selected Covers"
     FONT 4.

DEFINE VARIABLE cError AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 101.8 BY 3.05
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE cPctErr AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 28.6 BY 2.05 NO-BOX 
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Header AS CHARACTER FORMAT "X(256)":U INITIAL "  Excess of Loss Cession" 
     VIEW-AS FILL-IN 
     SIZE 37 BY 1.05
     FONT 23 NO-UNDO.

DEFINE VARIABLE LC_Insurance AS CHARACTER FORMAT " X(256)":U 
     LABEL "Risk Carrier" 
      VIEW-AS TEXT 
     SIZE 89.8 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_CededPct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Ceded Pct" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .62
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_CededPrem AS DECIMAL FORMAT " >>>,>>>,>>9.99<":U INITIAL 0 
     LABEL "Ceded Premium" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62 TOOLTIP "Ceded Premium"
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_ComRate AS DECIMAL FORMAT " >>9.99":U INITIAL 0 
     LABEL "Com %" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_RemainingPct AS DECIMAL FORMAT " >>9.99 %":U INITIAL 0 
     LABEL "Remaining Pct" 
      VIEW-AS TEXT 
     SIZE 12.4 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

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
     LABEL "Treaty Sum at Risk" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LD_XoLoss AS DECIMAL FORMAT " >>>,>>>,>>>,>>9":U INITIAL 0 
     LABEL "Total Excess of Loss Amount" 
      VIEW-AS TEXT 
     SIZE 18.8 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_Order AS INTEGER FORMAT ">9":U INITIAL 0 
     LABEL "R/I Carrier Layer" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 5.2 BY 1.1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-61
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 19 BY 1.71.

DEFINE RECTANGLE RECT-84
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107.4 BY 4.05.

DEFINE VARIABLE LL_Standard AS LOGICAL INITIAL no 
     LABEL "Standard Cession" 
     VIEW-AS TOGGLE-BOX
     SIZE 21 BY .81
     FGCOLOR 0 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY HELP-BRW FOR 
      XLCESSION, 
      CLOFBUS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS HELP-BRW HELP-WIN _FREEFORM
  QUERY HELP-BRW NO-LOCK DISPLAY
      XLCESSION.Class_Code COLUMN-LABEL "R/I!Class" FORMAT "X(5)" COLUMN-FONT 4
      CLOFBUS.Class_Desc COLUMN-LABEL "Cover!Description" FORMAT "X(31)" COLUMN-FONT 4
      XLCESSION.TotalSAR COLUMN-LABEL "Total Class!Sum at Risk" FORMAT ">>>,>>>,>>>,>>9" COLUMN-FONT 8
      XLCESSION.TTYSAR COLUMN-LABEL "R/I Treaty!Sum at Risk" FORMAT ">>>,>>>,>>>,>>9" COLUMN-FONT 8
      XLCESSION.InExcessOf COLUMN-LABEL "In Excess!of" FORMAT ">>>,>>>,>>>,>>9" COLUMN-FONT 8
      XLCESSION.MaxLiability COLUMN-LABEL "Maximum!Liability" FORMAT ">>>,>>>,>>>,>>9" COLUMN-FONT 8
      XLCESSION.NetPremium COLUMN-LABEL "!Net Premium" FORMAT ">>>,>>>,>>>,>>9.99<" COLUMN-FONT 8
ENABLE
      XLCESSION.NetPremium
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 126 BY 10.24
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Select Insured Covers".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME HELP-FRAME
     LC_Header AT ROW 1.24 COL 1.8 NO-LABEL
     B_OK AT ROW 4.24 COL 109.4 HELP
          "Return Selected Item(s)"
     B_Cancel AT ROW 4.24 COL 115.4
     B_Help AT ROW 4.24 COL 121.2 HELP
          "Help"
     B_NEW AT ROW 5.86 COL 109.4 HELP
          "Add a New Lot"
     cPctErr AT ROW 5.91 COL 2.4 NO-LABEL
     LI_Order AT ROW 8.24 COL 23.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     HELP-BRW AT ROW 9.43 COL 1.8
     cError AT ROW 20.62 COL 1.8 NO-LABEL
     Bn_AdjustMaxLiability AT ROW 20.62 COL 104.4
     LL_Standard AT ROW 22.52 COL 105.6
     POLCOM.Product AT ROW 1.48 COL 53 COLON-ALIGNED
          LABEL "for Policy No" FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.6 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Policy_No AT ROW 1.48 COL 62 COLON-ALIGNED NO-LABEL FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Proposal AT ROW 1.48 COL 92.4 COLON-ALIGNED FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.PolicyName AT ROW 2.67 COL 16.6 COLON-ALIGNED
          LABEL "P/Holder" FORMAT " X(80)"
           VIEW-AS TEXT 
          SIZE 89.8 BY .62
          BGCOLOR 1 FGCOLOR 15 FONT 4
     LC_Insurance AT ROW 4.48 COL 16.6 COLON-ALIGNED
     LD_CededPct AT ROW 5.19 COL 16.6 COLON-ALIGNED
     LD_TotalSAR AT ROW 5.19 COL 53.8 COLON-ALIGNED
     LD_RemainingPct AT ROW 5.19 COL 94 COLON-ALIGNED
     LD_TotalFacSAR AT ROW 5.91 COL 53.8 COLON-ALIGNED
     LD_CededPrem AT ROW 6.62 COL 53.8 COLON-ALIGNED
     LD_ComRate AT ROW 6.62 COL 94 COLON-ALIGNED
     LD_XoFLossSAR AT ROW 7.29 COL 53.8 COLON-ALIGNED
     CURRENCY.Cur_Desc AT ROW 8.38 COL 53.8 COLON-ALIGNED
          LABEL "Currency" FORMAT " X(40)"
           VIEW-AS TEXT 
          SIZE 68.4 BY .81 TOOLTIP "Policy Currency"
          BGCOLOR 15 FGCOLOR 4 FONT 23
     LD_XoLoss AT ROW 19.86 COL 68.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     " Ceding" VIEW-AS TEXT
          SIZE 8.4 BY .67 AT ROW 3.76 COL 3
          FONT 4
     RECT-84 AT ROW 4.05 COL 1.8
     RECT-61 AT ROW 4.05 COL 108.8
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
         TITLE              = "Setting Excess of Loss Reinsurance..."
         COLUMN             = 34.8
         ROW                = 4.24
         HEIGHT             = 22.91
         WIDTH              = 128
         MAX-HEIGHT         = 22.91
         MAX-WIDTH          = 132.2
         VIRTUAL-HEIGHT     = 22.91
         VIRTUAL-WIDTH      = 132.2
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
/* BROWSE-TAB HELP-BRW LI_Order HELP-FRAME */
ASSIGN 
       FRAME HELP-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_AdjustMaxLiability IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn_AdjustMaxLiability:HIDDEN IN FRAME HELP-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME HELP-FRAME     = 
                "FLD-HLP-S".

/* SETTINGS FOR BUTTON B_NEW IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_NEW:HIDDEN IN FRAME HELP-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cError IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cError:HIDDEN IN FRAME HELP-FRAME           = TRUE
       cError:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR EDITOR cPctErr IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cPctErr:HIDDEN IN FRAME HELP-FRAME           = TRUE
       cPctErr:READ-ONLY IN FRAME HELP-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN CURRENCY.Cur_Desc IN FRAME HELP-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN LC_Header IN FRAME HELP-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Insurance IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_CededPct IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_CededPrem IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_ComRate IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_RemainingPct IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_TotalFacSAR IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_TotalSAR IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_XoFLossSAR IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LD_XoLoss IN FRAME HELP-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_Order IN FRAME HELP-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Standard IN FRAME HELP-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Standard:HIDDEN IN FRAME HELP-FRAME           = TRUE.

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
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(HELP-WIN)
THEN HELP-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE HELP-BRW
/* Query rebuild information for BROWSE HELP-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH XLCESSION,
      EACH CLOFBUS WHERE CLOFBUS.Class_Code = XLCESSION.Class_Code NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _OrdList          = "ims.PRODTMPL.Order|yes"
     _Where[1]         = "PRODTMPL.Product = POLCOM.Product
 AND PRODTMPL.Str_No = POLCOM.Str_No"
     _Query            is OPENED
*/  /* BROWSE HELP-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME HELP-FRAME
/* Query rebuild information for FRAME HELP-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME HELP-FRAME */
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


&Scoped-define SELF-NAME Bn_AdjustMaxLiability
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_AdjustMaxLiability HELP-WIN
ON CHOOSE OF Bn_AdjustMaxLiability IN FRAME HELP-FRAME /* Adjust Max. Liability */
DO:
   RUN AdjustMaxLiability.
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
   P_RETURN = cList.
  &IF DEFINED(UIB_is_Running) NE 0 &THEN
      MESSAGE "RETURNED VALUE IS:" SKIP(1)
              "[" + P_RETURN + "]"
         VIEW-AS ALERT-BOX INFORMATION.
  &ENDIF
  APPLY "GO" TO FRAME HELP-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME HELP-BRW
&Scoped-define SELF-NAME HELP-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL HELP-BRW HELP-WIN
ON ENTRY OF HELP-BRW IN FRAME HELP-FRAME
DO:
   IF cError <> "" AND
      NOT cError:VISIBLE THEN DO:
      DISPLAY cError Bn_AdjustMaxLiability WITH FRAME HELP-FRAME.
      ENABLE  cError 
              Bn_AdjustMaxLiability WHEN LL_Adjust AND (PD_CededPct = PD_RemainingPct)
              WITH FRAME HELP-FRAME.
   END.
   IF NOT LL_Adjust THEN RETURN "".
   IF PD_CededPct > PD_RemainingPct AND
      NOT cPctErr:VISIBLE THEN DO:
      cPctErr = "You are Ceeding More than the Remaining Pct!".
      DISPLAY cPctErr WITH FRAME HELP-FRAME.
      ENABLE  cPctErr WITH FRAME HELP-FRAME.
   END.
   ELSE DO:
      IF PD_CededPct = PD_RemainingPct AND
         NOT cPctErr:VISIBLE THEN DO:
         ASSIGN cPctErr = chr(10) + "This is the Last R/I Carrier."
                cPctErr:BGCOLOR = 1.
         DISPLAY cPctErr WITH FRAME HELP-FRAME.
         ENABLE  cPctErr WITH FRAME HELP-FRAME.
      END.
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

{help\FH-MainD.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustMaxLiability HELP-WIN 
PROCEDURE AdjustMaxLiability :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME HELP-FRAME:
   FOR EACH B-XLCESSION:
       B-XLCESSION.MaxLiability = B-XLCESSION.TotalSAR - B-XLCESSION.InExcessOf.
   END.
   ASSIGN cError = "OK, Maximimum Liabilities were Adjusted to Total Sum at Risks."
          cError:BGCOLOR = 1
          cError:SCREEN-VALUE = cError
          Bn_AdjustMaxLiability:SENSITIVE = no.
   OPEN QUERY HELP-BRW
          FOR EACH XLCESSION,
              EACH CLOFBUS WHERE CLOFBUS.Class_Code = XLCESSION.Class_Code NO-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
  DISPLAY LC_Header LI_Order LC_Insurance LD_CededPct LD_TotalSAR 
          LD_RemainingPct LD_TotalFacSAR LD_CededPrem LD_ComRate LD_XoFLossSAR 
          LD_XoLoss 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Desc 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Product POLCOM.Policy_No POLCOM.Proposal POLCOM.PolicyName 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  ENABLE B_OK B_Cancel B_Help HELP-BRW 
      WITH FRAME HELP-FRAME IN WINDOW HELP-WIN.
  {&OPEN-BROWSERS-IN-QUERY-HELP-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetRIOrder HELP-WIN 
PROCEDURE GetRIOrder :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iOrder AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR nClasses AS INT NO-UNDO.
DEF VAR cClassData AS CHAR NO-UNDO.
DEF VAR cClassCode AS CHAR NO-UNDO.
DEF VAR dMaxLiability AS DEC NO-UNDO.
DEF VAR dTotalSAR AS DEC NO-UNDO.

DO WITH FRAME HELP-FRAME:
   ASSIGN LD_XoLoss = 0
          LI_Order = 0
          LL_Adjust = yes.
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                     AND FACESS.CSerNo = (POLCOM.Policy_Seq * 100)
                     AND FACESS.CSign = 0 
                     AND FACESS.PIN <> PI_InsCo NO-LOCK:
       IF FACESS.CoversList <> "" AND
          NUM-ENTRIES(FACESS.CoversList,"|") > 4 THEN DO:
          iOrder =  INTEGER(ENTRY(5,FACESS.CoversList,"|")).
          IF iOrder > LI_Order THEN
             LI_Order = iOrder.
       END.
   END.
   LI_Order = LI_Order + 1.
   FOR EACH B-XLCESSION:
       ASSIGN B-XLCESSION.InExcessOf = B-XLCESSION.TTYSaR
              LD_XoLoss = LD_XoLoss + B-XLCESSION.InExcessOf.
   END.
   IF LI_Order = 1 THEN RETURN "".
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                     AND FACESS.CSerNo = (POLCOM.Policy_Seq * 100)
                     AND FACESS.CSign = 0 
                     AND FACESS.PIN <> PI_InsCo NO-LOCK:
       nClasses = NUM-ENTRIES(FACESS.CoversList,"|").
       IF FACESS.CoversList <> "" AND
          nClasses > 4 THEN DO:
          iOrder =  INTEGER(ENTRY(5,FACESS.CoversList,"|")).
          IF iOrder > LI_Order THEN NEXT.
          DO i = 6 TO nClasses:
             ASSIGN cClassData = ENTRY(i, FACESS.CoversList, "|")
                    cClassCode = ENTRY(1, cClassData)
                    dMaxLiability = DECIMAL(ENTRY(4, cClassData)).
             FIND B-XLCESSION WHERE B-XLCESSION.Class = cClassCode NO-ERROR.
             IF AVAILABLE B-XLCESSION THEN 
                B-XLCESSION.InExcessOf = B-XLCESSION.InExcessOf + dMaxLiability.
          END.
       END.
   END.
   ASSIGN cError = ""
          LD_XoLoss = 0.
   FOR EACH B-XLCESSION NO-LOCK:
       ASSIGN LD_XoLoss = LD_XoLoss + B-XLCESSION.InExcessOf
              dTotalSAR = B-XLCESSION.InExcessOf + B-XLCESSION.MaxLiability.
       IF B-XLCESSION.TotalSAR < dTotalSAR THEN DO:
          cError = cError + MINIMUM(chr(10),cError) +
                   " - " + B-XLCESSION.Class + 
                   " X/Loss Limit + Max. Liability: " + TRIM(STRING(dTotalSAR,">>>,>>>,>>>,>>9")) + " is Greater than" + 
                   " Total Sum at Risk: " + TRIM(STRING(B-XLCESSION.TotalSAR,">>>,>>>,>>>,>>9")).
       END.
   END.
   IF cError <> "" THEN DO:
      cError = "ATTENTION! You are Exceeding the Total Sum at Risk(s) in:" + chr(10) +
               cError.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLists HELP-WIN 
PROCEDURE SetLists :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR nClasses AS INT  NO-UNDO.
DEF VAR i AS INT  NO-UNDO.
DEF VAR cClassData AS CHAR NO-UNDO.
DEF VAR cClass AS CHAR NO-UNDO.

DO WITH FRAME HELP-FRAME:
   ASSIGN LL_Work = no
          LD_TotalSAR = 0
          LD_TotalFacSAR = 0
          LC_SRETURN = P_RETURN
          nClasses   = NUM-ENTRIES(LC_SReturn,"|")
          LI_NbrSMA = POLCOM.Nbr_Risks
          LC_PolCVRList = ""
          LC_PolSUMList = ""
          LD_CededPct = PD_CededPct
          LD_ComRate  = PD_ComRate
          LD_CededPrem = PD_CededPrem
          LD_RemainingPct = PD_RemainingPct.
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                      AND CESSION.CessStatus <> "8" NO-LOCK:
       CREATE XLCESSION.
       ASSIGN XLCESSION.Class_Code = CESSION.Class_Code
              XLCESSION.NetPremium = 0
              XLCESSION.InExcessOf = 0
              XLCESSION.MaxLiability = ROUND(CESSION.Sum_at_Risk * LD_CededPct / 100, 0)
              XLCESSION.TTYSAR = CESSION.SpcFacSAR
              XLCESSION.TotalSAR = CESSION.Sum_at_Risk
              LD_TotalSAR = LD_TotalSAR + CESSION.Sum_at_Risk
              LD_TotalFacSAR = LD_TotalFacSAR + XLCESSION.MaxLiability
              LD_XoFLossSAR  = LD_XoFLossSAR  + CESSION.SpcFacSAR.
   END.
   ASSIGN LL_Adjust = no 
          LD_XoLoss = 0.
   IF nClasses > 4 THEN DO:
      LI_Order = INTEGER(ENTRY(5, LC_SReturn, "|")).
      DO i = 6 TO nClasses:
         ASSIGN cClassData = ENTRY(i, LC_SReturn, "|")
                cClass = ENTRY(1, cClassData).
         FIND XLCESSION WHERE XLCESSION.Class_Code = cClass NO-ERROR.
         IF AVAILABLE XLCESSION THEN DO:
            ASSIGN XLCESSION.NetPremium = DECIMAL(ENTRY(2, cClassData))
                   XLCESSION.InExcessOf = DECIMAL(ENTRY(3, cClassData))
                   LD_XoLoss = LD_XoLoss + XLCESSION.InExcessOf.
         END.
      END.
   END.
   ELSE DO:
      RUN GetRIOrder.
   END.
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
DEF VAR dNetPrem AS DEC NO-UNDO.
DO WITH FRAME HELP-FRAME:
   ASSIGN LI_Order
          dNetPrem = 0.
   IF cError <> "" AND
      SUBSTR(cError,1,3) <> "OK," THEN DO:
      MESSAGE "X/Loss Limits + Max. Liability exceed Total Sum at Risks!" SKIP(1)
              "If this is due to Rounding, you may use the Adjust Max." SKIP
              "Liability to Change the Maximum Liability." SKIP(1)
              "Note that this must be the Last Carrier you are Ceeding to," SKIP
              "otherwise there is an Error in your Facultative Cessions." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   ASSIGN LD_XoLoss = 0
          cList = STRING(LI_Order,"99").
   FOR EACH B-XLCESSION:
      IF B-XLCESSION.NetPremium <=0 THEN DO:
         MESSAGE "Invalid Net Premium for Class:" B-XLCESSION.Class_Code SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF B-XLCESSION.InExcessOf <=0 THEN DO:
         MESSAGE "Invalid Excess Amount for Class:" B-XLCESSION.Class_Code SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF B-XLCESSION.MaxLiability <=0 THEN DO:
         MESSAGE "Invalid Maximum Liability Amount for Class:" B-XLCESSION.Class_Code SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      ASSIGN LD_XoLoss = LD_XoLoss + B-XLCESSION.InExcessOf
             dNetPrem = dNetPrem + B-XLCESSION.NetPremium.
             cList = cList + "|" +
                     B-XLCESSION.Class_Code + "," +
                     TRIM(STRING(B-XLCESSION.NetPremium, "->>>>>>>>>>>>9.99<")) + "," +
                     TRIM(STRING(B-XLCESSION.InExcessOf, ">>>>>>>>>>>>>>>9"))  + "," +
                     TRIM(STRING(B-XLCESSION.MaxLiability, ">>>>>>>>>>>>>>>9")).
   END.
   DISPLAY LD_XoLoss WITH FRAME HELP-FRAME.
   IF dNetPrem <> PD_CededPrem THEN DO:
      MESSAGE "Total Ceded Premiums is Wrong!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   cList = "*|*|*|" + TRIM(STRING(LD_XoLoss,">>>>>>>>>>>9")) + "|" + cList.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


