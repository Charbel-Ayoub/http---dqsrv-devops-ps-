&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\re\reports\CProfile.w
  Description: Cession / Claim Profile
       Author: Nabil Salloum
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

/* ***************************  Definitions  ************************** */
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRun.i}
&ENDIF
/* Local Variable Definitions ---                                       */
DEF VAR LC_Program      AS CHAR  NO-UNDO.
DEF VAR LC_ErrorFile    AS CHAR  NO-UNDO.
DEF VAR LC_FileName     AS CHAR  NO-UNDO.

DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LD_Work         AS DEC   NO-UNDO.
DEF VAR LD_Date         AS DATE  NO-UNDO.
DEF VAR LC_SelClass     AS CHAR  NO-UNDO.
DEF VAR LC_CoBList      AS CHAR  NO-UNDO.
DEF VAR LC_CoBDesc      AS CHAR  NO-UNDO.
DEF VAR LC_RIPRisk      AS CHAR  NO-UNDO.
DEF VAR LI_RIPSeq       AS INT   NO-UNDO.

DEF VAR PC_Class        AS CHAR NO-UNDO.
DEF VAR PI_PathSeq      AS INT  NO-UNDO.

DEF VAR LD_CYRates      AS DEC  EXTENT 99 NO-UNDO.

DEF VAR i               AS INT  NO-UNDO.
DEF VAR iCur            AS INT  NO-UNDO.
DEF VAR iPol            AS INT  NO-UNDO.
DEF VAR LD_Rate         AS DEC  NO-UNDO.
DEF VAR LI_Page         AS INT  NO-UNDO.

DEF VAR LD_PolSAR       AS DEC  NO-UNDO.
DEF VAR LD_PolPrem      AS DEC  NO-UNDO.

DEF VAR LD_SAR          AS DEC  NO-UNDO.
DEF VAR LD_Premium      AS DEC  NO-UNDO.
DEF VAR LC_Class        AS CHAR NO-UNDO.
DEF VAR LC_LinkedTo     AS CHAR NO-UNDO.
DEF VAR LI_PathSeq      AS INT  NO-UNDO.
DEF VAR LI_FromSeq      AS INT  NO-UNDO.
DEF VAR LI_ToSeq        AS INT  NO-UNDO.
DEF VAR LC_FromClass    AS CHAR NO-UNDO.
DEF VAR LC_ToClass      AS CHAR NO-UNDO.
DEF VAR LC_RiskDesc     AS CHAR NO-UNDO.
DEF VAR LC_DelRisks     AS CHAR NO-UNDO.
DEF VAR LC_PathCur      AS CHAR NO-UNDO.
DEF VAR LC_CurCode      AS CHAR NO-UNDO.
DEF VAR LI_RoundTo      AS INT  NO-UNDO.
DEF VAR LC_RiskID       AS CHAR NO-UNDO.

DEF VAR LC_ProdDesc     AS CHAR NO-UNDO.
DEF VAR LL_NewPage      AS LOG  NO-UNDO.

DEF VAR iNbrPol         AS INT  NO-UNDO INIT 0.
DEF VAR dPrmPol         AS DEC  NO-UNDO INIT 0.
DEF VAR dSARPol         AS DEC  NO-UNDO INIT 0.

DEF VAR Nbr             AS INT  NO-UNDO.
DEF VAR Err             AS INT  NO-UNDO.
DEF VAR LD_AvgSAR       AS DEC  NO-UNDO.
DEF VAR LD_AvgPrm       AS DEC  NO-UNDO.
DEF VAR LD_AvgRate      AS DEC  NO-UNDO.
DEF VAR LD_PathNbr      AS DEC  NO-UNDO.
DEF VAR LD_PathPrm      AS DEC  NO-UNDO.
DEF VAR LD_PathSAR      AS DEC  NO-UNDO.
DEF VAR LD_NbrPct       AS DEC  NO-UNDO.
DEF VAR LD_PrmPct       AS DEC  NO-UNDO.
DEF VAR LD_SARPct       AS DEC  NO-UNDO.
DEF VAR LL_Cancelled    AS LOG  NO-UNDO.
DEF VAR LL_RICess       AS LOG  NO-UNDO.

DEF VAR LD_FAC   AS DEC EXTENT 5 NO-UNDO.
DEF VAR LD_QS    AS DEC EXTENT 5 NO-UNDO.
DEF VAR LD_SRP   AS DEC EXTENT 5 NO-UNDO.
DEF VAR LD_SRP2  AS DEC EXTENT 5 NO-UNDO.
DEF VAR LD_FCB   AS DEC EXTENT 5 NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM E-STREAM.

DEF BUFFER B-PRODUCT    FOR PRODUCT LABEL "Product Buffer".
DEF BUFFER B-PRODTMPL   FOR PRODTMPL.

DEF TEMP-TABLE T-limits NO-UNDO
    FIELD Class_Code    LIKE RIPATH.Class_Code
    FIELD SARList       AS CHAR
    INDEX BYCLASS   Class_Code.

DEF TEMP-TABLE T-PROFILE   NO-UNDO
    FIELD Class_Code    LIKE RIPATH.Class_Code
    FIELD Path_Seq      LIKE RIPATH.Path_Seq
    FIELD Risk_ID       LIKE RIPTHRSK.Risk_ID
    FIELD Sum_at_Risk   AS DEC  LABEL "SAR <="             FORMAT ">>>,>>>,>>>,>>9"
    FIELD NbrPol        AS INT  LABEL "#Policies"          FORMAT ">>>,>>9"
    FIELD TotCessions   AS DEC  LABEL "Total Net Premiums" FORMAT ">>>>,>>>,>>>,>>9"
    FIELD TotSAR        AS DEC  LABEL "Total Sums @ Risk"  FORMAT ">>>,>>>,>>>,>>>,>>9"
    FIELD NbrClaims     AS INT  LABEL "#Claims"            FORMAT ">>>,>>9"
    FIELD TotClaims     AS DEC  LABEL "Total Claims"       FORMAT ">>>>,>>>,>>>,>>9"
    /* Following Fields are for Totals EXTENT 5 where: 
       where 1 = #Cessions 
             2 = SAR 
             3 = Premiums 
             4 = #Claims
             5 = Claim Amounts  */
    FIELD TotFacult     AS DEC  EXTENT 5 LABEL "Facultative"    FORMAT ">>>>,>>>,>>>,>>9"
    FIELD TotQShare     AS DEC  EXTENT 5 LABEL "Quota-Share"    FORMAT ">>>>,>>>,>>>,>>9"
    FIELD TotSurplus    AS DEC  EXTENT 5 LABEL "Surplus"        FORMAT ">>>>,>>>,>>>,>>9"
    FIELD TotSurplus2   AS DEC  EXTENT 5 LABEL "Surplus2"        FORMAT ">>>>,>>>,>>>,>>9"
    FIELD TotFacOb      AS DEC  EXTENT 5 LABEL "FacOb"         FORMAT ">>>>,>>>,>>>,>>9"
    INDEX RICPROF   Class_Code Path_Seq Risk_ID Sum_at_Risk.

DEF TEMP-TABLE T-BYPROD NO-UNDO
    FIELD Product       LIKE POLCOM.Product
    FIELD Risk_ID       LIKE RIPTHRSK.Risk_ID
    FIELD Sum_at_Risk   AS DEC  LABEL "SAR <="           FORMAT ">>>,>>>,>>>,>>9"
    FIELD NbrPol        AS INT  LABEL "#Policies"        FORMAT ">>>,>>9"
    FIELD TotCessions   AS DEC  LABEL "Total Net Premiums" FORMAT ">>>>,>>>,>>>,>>9"
    FIELD TotSAR        AS DEC  LABEL "Total Sums @ Risk"  FORMAT ">>>,>>>,>>>,>>>,>>9"
    FIELD NbrClaims     AS INT  LABEL "#Claims"            FORMAT ">>>,>>9"
    FIELD TotClaims     AS DEC  LABEL "Total Claims"       FORMAT ">>>>,>>>,>>>,>>9"
    INDEX PRODPROF  Product Risk_ID Sum_at_Risk.

DEF TEMP-TABLE T-BYCOVR NO-UNDO
    FIELD Product       LIKE POLCOM.Product
    FIELD Cover         LIKE POLATM.Cover
    FIELD Sum_at_Risk   AS DEC  LABEL "SAR <="             FORMAT ">>>,>>>,>>>,>>9"
    FIELD NbrPol        AS INT  LABEL "#Policies"          FORMAT ">>>,>>9"
    FIELD TotCessions   AS DEC  LABEL "Total Net Premiums" FORMAT ">>>>,>>>,>>>,>>9"
    FIELD TotSAR        AS DEC  LABEL "Total Sums @ Risk"  FORMAT ">>>,>>>,>>>,>>>,>>9"
    FIELD NbrClaims     AS INT  LABEL "#Claims"            FORMAT ">>>,>>9"
    FIELD TotClaims     AS DEC  LABEL "Total Claims"       FORMAT ">>>>,>>>,>>>,>>9"
    INDEX COVRPROF  Product Cover Sum_at_Risk
    INDEX COVRPROD  Cover Sum_at_Risk Product.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME COBR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES RICOBRSK COBRISK RIPATH RIPTHRSK

/* Definitions for BROWSE COBR-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-COBR-BRW RICOBRSK.Risk_No COBRISK.Risk_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-COBR-BRW 
&Scoped-define QUERY-STRING-COBR-BRW FOR EACH RICOBRSK ~
      WHERE RICOBRSK.Class_Code = LC_Class ~
 AND RICOBRSK.Path_Seq = LI_RIPSeq ~
 AND RICOBRSK.Risk_ID = LC_RIPRisk ~
 NO-LOCK, ~
      EACH COBRISK WHERE COBRISK.Class_Code = RICOBRSK.Class_Code ~
  AND COBRISK.Risk_No = RICOBRSK.Risk_No NO-LOCK
&Scoped-define OPEN-QUERY-COBR-BRW OPEN QUERY COBR-BRW FOR EACH RICOBRSK ~
      WHERE RICOBRSK.Class_Code = LC_Class ~
 AND RICOBRSK.Path_Seq = LI_RIPSeq ~
 AND RICOBRSK.Risk_ID = LC_RIPRisk ~
 NO-LOCK, ~
      EACH COBRISK WHERE COBRISK.Class_Code = RICOBRSK.Class_Code ~
  AND COBRISK.Risk_No = RICOBRSK.Risk_No NO-LOCK.
&Scoped-define TABLES-IN-QUERY-COBR-BRW RICOBRSK COBRISK
&Scoped-define FIRST-TABLE-IN-QUERY-COBR-BRW RICOBRSK
&Scoped-define SECOND-TABLE-IN-QUERY-COBR-BRW COBRISK


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ~
RIPATH.Class_Code +  "-"  +  STRING (RIPATH.Path_Seq,"999") ~
RIPATH.RIPathName ~
(IF RIPATH.LinkClass <> RIPATH.Class_Code THEN RIPATH.LinkClass +  "-"  +  STRING (RIPATH.LinkSeq,"999") ELSE "") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH RIPATH ~
      WHERE RIPATH.Class_Code >= LC_FromClass ~
 AND RIPATH.Class_Code <= LC_ToClass NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH RIPATH ~
      WHERE RIPATH.Class_Code >= LC_FromClass ~
 AND RIPATH.Class_Code <= LC_ToClass NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW RIPATH
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW RIPATH


/* Definitions for BROWSE RIPR-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-RIPR-BRW RIPTHRSK.Risk_ID RIPTHRSK.Descr 
&Scoped-define ENABLED-FIELDS-IN-QUERY-RIPR-BRW 
&Scoped-define QUERY-STRING-RIPR-BRW FOR EACH RIPTHRSK ~
      WHERE RIPTHRSK.Class_Code = LC_Class ~
 AND RIPTHRSK.Path_Seq = LI_RIPSeq NO-LOCK
&Scoped-define OPEN-QUERY-RIPR-BRW OPEN QUERY RIPR-BRW FOR EACH RIPTHRSK ~
      WHERE RIPTHRSK.Class_Code = LC_Class ~
 AND RIPTHRSK.Path_Seq = LI_RIPSeq NO-LOCK.
&Scoped-define TABLES-IN-QUERY-RIPR-BRW RIPTHRSK
&Scoped-define FIRST-TABLE-IN-QUERY-RIPR-BRW RIPTHRSK


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LL_ConsiderNoDist RIPR-BRW PL_PathSummary ~
COBR-BRW CB_Class PL_AllRisksOnly PL_PrintProduct PL_ProdAllRisks ~
PL_PrintCovers PL_AllRIPaths PD_RunDate LI_PageSize MAIN-BRW Btn_Limits ~
Btn_Start Btn_Close 
&Scoped-Define DISPLAYED-OBJECTS LL_ConsiderNoDist PL_PathSummary CB_Class ~
PL_AllRisksOnly PL_PrintProduct PL_ProdAllRisks PL_PrintCovers ~
PL_AllRIPaths PD_RunDate LI_PageSize 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 RIPATH.Facob_Mode[1] RIPATH.Surplus[1] ~
RIPATH.Surplus[2] RIPATH.Facob_Mode[2] RIPATH.Surplus[3] ~
RIPATH.Facob_Mode[3] RIPATH.Facob_Lines[1] RIPATH.Facob_Lines[2] ~
RIPATH.Facob_Lines[3] RIPATH.Path_Date RIPATH.Quota_Share RIPATH.Und_Year ~
RIPATH.UY_Based RIPATH.ActivePath 
&Scoped-define List-2 RIPATH.Facob_Mode[1] RIPATH.Facob_Mode[2] ~
RIPATH.Facob_Mode[3] MAIN-BRW RIPATH.Quota_Share RIPATH.UY_Based ~
RIPATH.ActivePath 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close Process"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Export 
     IMAGE-UP FILE "adeicon\export-u":U
     IMAGE-DOWN FILE "adeicon\export-d":U
     IMAGE-INSENSITIVE FILE "adeicon\export-i":U
     LABEL "Export" 
     SIZE 7.2 BY 1.62 TOOLTIP "Export files"
     FONT 4.

DEFINE BUTTON Btn_Limits 
     IMAGE-UP FILE "adeicon\form-u":U
     IMAGE-DOWN FILE "adeicon\form-d":U
     IMAGE-INSENSITIVE FILE "adeicon\form-i":U
     LABEL "Limits" 
     SIZE 7.2 BY 1.62 TOOLTIP "Update Class Limits"
     FONT 4.

DEFINE BUTTON Btn_Start 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Start" 
     SIZE 7.2 BY 1.62 TOOLTIP "Start Processing"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Stop 
     LABEL "Stop" 
     SIZE 9 BY 1.43 TOOLTIP "Stop Processing"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE CB_Class AS CHARACTER FORMAT "X(256)":U 
     LABEL "Class of Business" 
     VIEW-AS COMBO-BOX INNER-LINES 8
     LIST-ITEMS "All Classes" 
     DROP-DOWN-LIST
     SIZE 41.6 BY 1 TOOLTIP "Select Class"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_NErrors AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     LABEL "#Errors" 
     VIEW-AS FILL-IN 
     SIZE 12.2 BY 1.05
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE PD_RunDate AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 51.6 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 51.6 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_PageSize AS INTEGER INITIAL 66 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Laser", 66,
"LineFlow", 88
     SIZE 12.8 BY 2.14 TOOLTIP "Select Paper"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 31.4 BY 5.05.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 67.2 BY 4.67.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 1.81.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17.6 BY 2.95.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 39.2 BY 2.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 56.6 BY 5.19.

DEFINE VARIABLE LL_ConsiderNoDist AS LOGICAL INITIAL no 
     LABEL "Consider Policies w/o Distribution" 
     VIEW-AS TOGGLE-BOX
     SIZE 35.6 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE PL_AllRIPaths AS LOGICAL INITIAL yes 
     LABEL "Consider ALL R/I Paths" 
     VIEW-AS TOGGLE-BOX
     SIZE 26.6 BY .71
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE PL_AllRisksOnly AS LOGICAL INITIAL yes 
     LABEL "Risk Categ. Summary Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 29 BY .71 TOOLTIP "Print Risk Category Summary Only?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE PL_PathSummary AS LOGICAL INITIAL yes 
     LABEL "Print R/I Path Summary" 
     VIEW-AS TOGGLE-BOX
     SIZE 26.6 BY .71 TOOLTIP "Print R/I Path Summary?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE PL_PrintCovers AS LOGICAL INITIAL yes 
     LABEL "Risk Covers Profile" 
     VIEW-AS TOGGLE-BOX
     SIZE 22 BY .71
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE PL_PrintProduct AS LOGICAL INITIAL yes 
     LABEL "Print Product Profile" 
     VIEW-AS TOGGLE-BOX
     SIZE 22.8 BY .71
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE PL_ProdAllRisks AS LOGICAL INITIAL yes 
     LABEL "Product Summary Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 25.4 BY .71
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY COBR-BRW FOR 
      RICOBRSK, 
      COBRISK SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      RIPATH SCROLLING.

DEFINE QUERY RIPR-BRW FOR 
      RIPTHRSK SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE COBR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS COBR-BRW MAIN-FRAME _STRUCTURED
  QUERY COBR-BRW NO-LOCK DISPLAY
      RICOBRSK.Risk_No COLUMN-LABEL "Risk#" FORMAT ">>>9":U
      COBRISK.Risk_Name COLUMN-LABEL "Class of Business Risk" FORMAT "X(46)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 57.2 BY 9.76
         BGCOLOR 15 FGCOLOR 4 FONT 4 TOOLTIP "Related Class of Business Risks".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      RIPATH.Class_Code +  "-"  +  STRING (RIPATH.Path_Seq,"999") COLUMN-LABEL " R/I Path" FORMAT "X(10)":U
            COLUMN-FONT 4
      RIPATH.RIPathName COLUMN-LABEL "R/I Path Name" FORMAT "X(30)":U
            COLUMN-FONT 4
      (IF RIPATH.LinkClass <> RIPATH.Class_Code THEN RIPATH.LinkClass +  "-"  +  STRING (RIPATH.LinkSeq,"999") ELSE "") COLUMN-LABEL "Child of" FORMAT "X(10)":U
            COLUMN-FGCOLOR 4 COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 56.6 BY 8.67
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "All Classes R/I Paths".

DEFINE BROWSE RIPR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS RIPR-BRW MAIN-FRAME _STRUCTURED
  QUERY RIPR-BRW DISPLAY
      RIPTHRSK.Risk_ID COLUMN-LABEL "Risk" FORMAT "99":U
      RIPTHRSK.Descr FORMAT "X(47)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS NO-COLUMN-SCROLLING SEPARATORS SIZE 57.2 BY 4.14
         BGCOLOR 15 FGCOLOR 1 FONT 4 TOOLTIP "R/I Path Risk Categories".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LL_ConsiderNoDist AT ROW 1.81 COL 66.6
     RIPATH.Facob_Mode[1] AT ROW 18 COL 46
          LABEL ""
          VIEW-AS TOGGLE-BOX
          SIZE 3.2 BY .86 TOOLTIP "FacOB 1 Exists?"
          FGCOLOR 1 FONT 4
     RIPR-BRW AT ROW 7.52 COL 60.6
     RIPATH.Surplus[1] AT ROW 17.86 COL 34.6 COLON-ALIGNED
          LABEL "1st"
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     RIPATH.Surplus[2] AT ROW 18.95 COL 34.6 COLON-ALIGNED
          LABEL "2nd"
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     RIPATH.Facob_Mode[2] AT ROW 19.14 COL 46
          LABEL ""
          VIEW-AS TOGGLE-BOX
          SIZE 3.2 BY .86 TOOLTIP "FacOB 2 Exists?"
     PL_PathSummary AT ROW 3.57 COL 3.6
     RIPATH.Surplus[3] AT ROW 20.05 COL 34.6 COLON-ALIGNED
          LABEL "3rd"
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     RIPATH.Facob_Mode[3] AT ROW 20.19 COL 46
          LABEL ""
          VIEW-AS TOGGLE-BOX
          SIZE 3.4 BY .86 TOOLTIP "FacOB 3 Exists?"
     Btn_Export AT ROW 5.52 COL 95
     RIPATH.Facob_Lines[1] AT ROW 17.86 COL 47.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     COBR-BRW AT ROW 12.05 COL 60.6
     CB_Class AT ROW 1.1 COL 22 COLON-ALIGNED
     RIPATH.Facob_Lines[2] AT ROW 18.95 COL 47.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     RIPATH.Facob_Lines[3] AT ROW 20.05 COL 47.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1.05
          BGCOLOR 1 FGCOLOR 15 
     PL_AllRisksOnly AT ROW 2.81 COL 3.6
     PL_PrintProduct AT ROW 4.29 COL 3.6
     PL_ProdAllRisks AT ROW 5 COL 7.2
     PL_PrintCovers AT ROW 5.76 COL 3.6
     PL_AllRIPaths AT ROW 6.52 COL 3.6
     PD_RunDate AT ROW 3.1 COL 33.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LI_PageSize AT ROW 5 COL 35.2 NO-LABEL
     MAIN-BRW AT ROW 7.52 COL 2.4
     Btn_Limits AT ROW 5.52 COL 79.4
     Btn_Start AT ROW 5.52 COL 87.2
     Btn_Close AT ROW 5.71 COL 111.4
     RIPATH.Path_Date AT ROW 18.76 COL 12.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          FGCOLOR 1 
     RIPATH.Quota_Share AT ROW 17.1 COL 19.2
          VIEW-AS TOGGLE-BOX
          SIZE 16.4 BY .71
          FGCOLOR 9 FONT 4
     RIPATH.Und_Year AT ROW 19.86 COL 12.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 7 BY 1.05
          FGCOLOR 1 
     RIPATH.UY_Based AT ROW 17.95 COL 4.2
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .71
          FGCOLOR 1 FONT 4
     RIPATH.ActivePath AT ROW 17.1 COL 4.2
          VIEW-AS TOGGLE-BOX
          SIZE 10.2 BY .71
          FGCOLOR 4 FONT 4
     Btn_Stop AT ROW 5.62 COL 102.4
     REP-MSG1 AT ROW 2.91 COL 63.4 COLON-ALIGNED
     REP-MSG2 AT ROW 3.95 COL 63.4 COLON-ALIGNED
     LI_NErrors AT ROW 5.1 COL 63.4 COLON-ALIGNED
     RECT-1 AT ROW 2.33 COL 2.4
     RECT-2 AT ROW 2.71 COL 50.6
     RECT-3 AT ROW 2.71 COL 33.4
     RECT-4 AT ROW 4.43 COL 33.4
     RECT-5 AT ROW 5.33 COL 78.6
     RECT-6 AT ROW 16.62 COL 2.4
     " Options" VIEW-AS TEXT
          SIZE 9 BY .62 AT ROW 2.1 COL 3.6
          FONT 4
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     " as at" VIEW-AS TEXT
          SIZE 6.4 BY .67 AT ROW 2.43 COL 34.8
          FONT 4
     " Paper" VIEW-AS TEXT
          SIZE 7.2 BY .67 AT ROW 4.14 COL 34.8
          FONT 4
     " R/I Path Data" VIEW-AS TEXT
          SIZE 15.4 BY .67 AT ROW 16.33 COL 3.6
          FONT 4
     " Surplus" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 17.1 COL 35.8
          FGCOLOR 9 FONT 4
     "FacOB" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 17.1 COL 46
          FGCOLOR 9 FONT 4
     SPACE(64.19) SKIP(4.46)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Reinsurance Cessions Profile".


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
   Custom                                                               */
/* BROWSE-TAB RIPR-BRW Facob_Mode[1] MAIN-FRAME */
/* BROWSE-TAB COBR-BRW Facob_Lines[1] MAIN-FRAME */
/* BROWSE-TAB MAIN-BRW LI_PageSize MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR TOGGLE-BOX RIPATH.ActivePath IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
ASSIGN 
       RIPATH.ActivePath:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Btn_Export IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_Stop IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[1] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[2] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       RIPATH.Facob_Lines[2]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN RIPATH.Facob_Lines[3] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       RIPATH.Facob_Lines[3]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[1] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2 EXP-LABEL                                   */
ASSIGN 
       RIPATH.Facob_Mode[1]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[2] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2 EXP-LABEL                                   */
ASSIGN 
       RIPATH.Facob_Mode[2]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX RIPATH.Facob_Mode[3] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2 EXP-LABEL                                   */
ASSIGN 
       RIPATH.Facob_Mode[3]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LI_NErrors IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_NErrors:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR BROWSE MAIN-BRW IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 1.

/* SETTINGS FOR FILL-IN RIPATH.Path_Date IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       RIPATH.Path_Date:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX RIPATH.Quota_Share IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
ASSIGN 
       RIPATH.Quota_Share:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN RIPATH.Surplus[1] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       RIPATH.Surplus[1]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN RIPATH.Surplus[2] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       RIPATH.Surplus[2]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN RIPATH.Surplus[3] IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 EXP-LABEL                                     */
ASSIGN 
       RIPATH.Surplus[3]:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN RIPATH.Und_Year IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1                                               */
ASSIGN 
       RIPATH.Und_Year:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX RIPATH.UY_Based IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 1 2                                             */
ASSIGN 
       RIPATH.UY_Based:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE COBR-BRW
/* Query rebuild information for BROWSE COBR-BRW
     _TblList          = "ims.RICOBRSK,ims.COBRISK WHERE ims.RICOBRSK ..."
     _Options          = "NO-LOCK"
     _Where[1]         = "RICOBRSK.Class_Code = LC_Class
 AND RICOBRSK.Path_Seq = LI_RIPSeq
 AND RICOBRSK.Risk_ID = LC_RIPRisk
"
     _JoinCode[2]      = "COBRISK.Class_Code = RICOBRSK.Class_Code
  AND COBRISK.Risk_No = RICOBRSK.Risk_No"
     _FldNameList[1]   > ims.RICOBRSK.Risk_No
"RICOBRSK.Risk_No" "Risk#" ? "integer" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.COBRISK.Risk_Name
"COBRISK.Risk_Name" "Class of Business Risk" "X(46)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE COBR-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.RIPATH"
     _Options          = "NO-LOCK"
     _Where[1]         = "RIPATH.Class_Code >= LC_FromClass
 AND RIPATH.Class_Code <= LC_ToClass"
     _FldNameList[1]   > "_<CALC>"
"RIPATH.Class_Code +  ""-""  +  STRING (RIPATH.Path_Seq,""999"")" " R/I Path" "X(10)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.RIPATH.RIPathName
"RIPATH.RIPathName" "R/I Path Name" "X(30)" "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"(IF RIPATH.LinkClass <> RIPATH.Class_Code THEN RIPATH.LinkClass +  ""-""  +  STRING (RIPATH.LinkSeq,""999"") ELSE """")" "Child of" "X(10)" ? ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE RIPR-BRW
/* Query rebuild information for BROWSE RIPR-BRW
     _TblList          = "ims.RIPTHRSK"
     _Where[1]         = "RIPTHRSK.Class_Code = LC_Class
 AND RIPTHRSK.Path_Seq = LI_RIPSeq"
     _FldNameList[1]   > ims.RIPTHRSK.Risk_ID
"RIPTHRSK.Risk_ID" "Risk" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.RIPTHRSK.Descr
"RIPTHRSK.Descr" ? "X(47)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE RIPR-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Reinsurance Cessions Profile */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.ActivePath
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.ActivePath MAIN-FRAME
ON VALUE-CHANGED OF RIPATH.ActivePath IN FRAME MAIN-FRAME /* Active */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Export
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Export MAIN-FRAME
ON CHOOSE OF Btn_Export IN FRAME MAIN-FRAME /* Export */
DO:
   RUN ExportFiles.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Limits
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Limits MAIN-FRAME
ON CHOOSE OF Btn_Limits IN FRAME MAIN-FRAME /* Limits */
DO:
   RUN SetLimits.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Start
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Start MAIN-FRAME
ON CHOOSE OF Btn_Start IN FRAME MAIN-FRAME /* Start */
DO:
   ASSIGN LL_Work = no
          LC_Work = (IF LC_FromClass = "" 
                        THEN "ALL Classes" 
                        ELSE (CB_Class:SCREEN-VALUE) + 
                             (IF LI_FromSeq <> LI_ToSeq 
                                 THEN " - ALL Paths"
                                 ELSE (" - " + LC_FromClass + "-" + STRING(LI_FromSeq,"999")))).
   MESSAGE "Generating Profiles for:" LC_Work SKIP(1)
           "Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTON YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN ReportLogic.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Stop MAIN-FRAME
ON CHOOSE OF Btn_Stop IN FRAME MAIN-FRAME /* Stop */
DO:
   LL_Cancelled = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Class
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Class MAIN-FRAME
ON VALUE-CHANGED OF CB_Class IN FRAME MAIN-FRAME /* Class of Business */
DO:
   ASSIGN CB_Class
          LI_Work  = CB_Class:LOOKUP(CB_Class)
          LC_SelClass = ENTRY(LI_Work, LC_CoBList)
          LC_FromClass    = ""
          LC_ToClass      = "___"
          MAIN-BRW:TOOLTIP = CB_Class + " R/I Paths".
   IF LC_SelClass <> "" THEN DO:
      ASSIGN LC_FromClass = LC_SelClass
             LC_ToClass   = LC_SelClass.
   END.
   RUN OpenRIPQuery.
   RUN SetScope.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Mode[1]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[1] MAIN-FRAME
ON VALUE-CHANGED OF RIPATH.Facob_Mode[1] IN FRAME MAIN-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Mode[2]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[2] MAIN-FRAME
ON VALUE-CHANGED OF RIPATH.Facob_Mode[2] IN FRAME MAIN-FRAME
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Facob_Mode[3]
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Facob_Mode[3] MAIN-FRAME
ON VALUE-CHANGED OF RIPATH.Facob_Mode[3] IN FRAME MAIN-FRAME
DO:
   {incl\NoChgTB.i} 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ConsiderNoDist
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ConsiderNoDist MAIN-FRAME
ON VALUE-CHANGED OF LL_ConsiderNoDist IN FRAME MAIN-FRAME /* Consider Policies w/o Distribution */
DO:
   ASSIGN LL_ConsiderNoDist.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF. */
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE RIPATH THEN DO:
      ASSIGN LC_Class   = RIPATH.Class_Code
             LI_RIPSeq  = RIPATH.Path_Seq
             RIPR-BRW:TOOLTIP = RIPATH.RIPathName + " Risk Categories".
      RUN SetScope.
      DISPLAY {&LIST-1} WITH FRAME MAIN-FRAME.
      ENABLE  {&LIST-2} WITH FRAME MAIN-FRAME.
      RUN OpenRIPRisks.
      IF AVAILABLE RIPTHRSK THEN DO:
         LC_RIPRisk = RIPTHRSK.Risk_ID.
         RUN OpenCOBRisks.
      END.
      ELSE DO:
         HIDE COBR-BRW IN FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      HIDE COBR-BRW RIPR-BRW {&LIST1} IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PD_RunDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PD_RunDate MAIN-FRAME
ON LEAVE OF PD_RunDate IN FRAME MAIN-FRAME
DO:
   ASSIGN PD_RunDate NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      PD_RunDate = ? OR
      PD_RunDate > TODAY THEN DO:
      MESSAGE "Invalid Date!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN OpenRIPQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PL_AllRIPaths
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PL_AllRIPaths MAIN-FRAME
ON VALUE-CHANGED OF PL_AllRIPaths IN FRAME MAIN-FRAME /* Consider ALL R/I Paths */
DO:
   ASSIGN {&SELF-NAME}.
   RUN SetScope.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PL_AllRisksOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PL_AllRisksOnly MAIN-FRAME
ON VALUE-CHANGED OF PL_AllRisksOnly IN FRAME MAIN-FRAME /* Risk Categ. Summary Only */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PL_PathSummary
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PL_PathSummary MAIN-FRAME
ON VALUE-CHANGED OF PL_PathSummary IN FRAME MAIN-FRAME /* Print R/I Path Summary */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PL_PrintCovers
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PL_PrintCovers MAIN-FRAME
ON VALUE-CHANGED OF PL_PrintCovers IN FRAME MAIN-FRAME /* Risk Covers Profile */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PL_PrintProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PL_PrintProduct MAIN-FRAME
ON VALUE-CHANGED OF PL_PrintProduct IN FRAME MAIN-FRAME /* Print Product Profile */
DO:
   ASSIGN {&SELF-NAME}
          PL_ProdAllRisks:SENSITIVE = {&SELF-NAME}.
   IF NOT {&SELF-NAME} THEN
      ASSIGN PL_ProdAllRisks = no.
   DISPLAY PL_ProdAllRisks WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PL_ProdAllRisks
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PL_ProdAllRisks MAIN-FRAME
ON VALUE-CHANGED OF PL_ProdAllRisks IN FRAME MAIN-FRAME /* Product Summary Only */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.Quota_Share
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.Quota_Share MAIN-FRAME
ON VALUE-CHANGED OF RIPATH.Quota_Share IN FRAME MAIN-FRAME /* Quota-Share */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME RIPR-BRW
&Scoped-define SELF-NAME RIPR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPR-BRW MAIN-FRAME
ON ENTRY OF RIPR-BRW IN FRAME MAIN-FRAME
DO:
   /*APPLY "VALUE-CHANGED" TO SELF.*/
    {\dqprog\incl\TM-fixavc.i}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPR-BRW MAIN-FRAME
ON VALUE-CHANGED OF RIPR-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE RIPTHRSK THEN DO:
      ASSIGN LC_RIPRisk = RIPTHRSK.Risk_ID
             COBR-BRW:TOOLTIP = RIPTHRSK.Descr + " Related CoB Risks".
      RUN OpenCOBRisks.
   END.
   ELSE DO:
      HIDE COBR-BRW IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RIPATH.UY_Based
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RIPATH.UY_Based MAIN-FRAME
ON VALUE-CHANGED OF RIPATH.UY_Based IN FRAME MAIN-FRAME /* U/year based */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME COBR-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
ASSIGN LD_CYRates = 0
       Nbr        = 0.
FOR EACH CURRENCY NO-LOCK:
    RUN lib\GetCYRat.p (TODAY, CURRENCY.Cur_Code, OUTPUT LD_Rate).
    ASSIGN i = INTEGER(CURRENCY.Cur_Code)
           LD_CYRates[i] = LD_Rate.
END.
ASSIGN LD_CYRates[1] = 1
       LC_CoBList   = ""
       LC_CoBDesc   = "All Classes"
       PD_RunDate   = TODAY
       LC_ErrorFile = GC_Dir + "CProfErr.prn"
       LC_FileName  = GC_Dir + "CProfile.prn".
FOR EACH CLOFBUS NO-LOCK:
    ASSIGN LC_CoBList = LC_CoBList + "," + CLOFBUS.Class_Code
           LC_CoBDesc = LC_CoBDesc + "," + REPLACE(CLOFBUS.Class_Desc, "," ," ").
END.
ASSIGN CB_Class:LIST-ITEMS = LC_CoBDesc
       CB_Class = ENTRY(1, LC_CoBDesc).

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN SetFrame.
   RUN enable_UI.
   APPLY "VALUE-CHANGED" TO CB_Class.
   WAIT-FOR CHOOSE OF Btn_Close.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AssertCancel MAIN-FRAME 
PROCEDURE AssertCancel :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you want to STOP the Running Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTON YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF LL_Work THEN DO:
      DISPLAY STREAM R-STREAM
              "" SKIP(1)
              "*** REPORT WAS CANCELLED BY USER ***"
         WITH FRAME STOP-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 200.
      DISPLAY STREAM E-STREAM
              "" SKIP(1)
              "*** REPORT WAS CANCELLED BY USER ***"
         WITH FRAME STOP-FRAME DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 200.
      RETURN "CANCEL".
   END.
   LL_Cancelled = no.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeSAR MAIN-FRAME 
PROCEDURE ComputeSAR :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_PolSAR  = 0
          LD_PolPrem = 0.
   FOR EACH POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK,
       EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                           AND PRODTMPL.Str_No = POLCOM.Str_No
                           AND PRODTMPL.Class_Code = RIPATH.Class_Code
                           AND PRODTMPL.Cover      = POLATM.Cover NO-LOCK:
       ASSIGN LD_PolPrem = LD_PolPrem + POLATM.AnnCvrPrem.
       IF PRODTMPL.SAR_Formula = "0" THEN 
          ASSIGN LD_PolSAR  = LD_PolSAR + POLATM.SI_Amt.
       RUN UpdateCover.
   END.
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
  DISPLAY LL_ConsiderNoDist PL_PathSummary CB_Class PL_AllRisksOnly 
          PL_PrintProduct PL_ProdAllRisks PL_PrintCovers PL_AllRIPaths 
          PD_RunDate LI_PageSize 
      WITH FRAME MAIN-FRAME.
  ENABLE LL_ConsiderNoDist RIPR-BRW PL_PathSummary COBR-BRW CB_Class 
         PL_AllRisksOnly PL_PrintProduct PL_ProdAllRisks PL_PrintCovers 
         PL_AllRIPaths PD_RunDate LI_PageSize MAIN-BRW Btn_Limits Btn_Start 
         Btn_Close 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportFiles MAIN-FRAME 
PROCEDURE ExportFiles :
/*------------------------------------------------------------------------------
  Purpose: 
  ------------------------------------------------------------------------------*/
DEF VAR LC_ExportDir        AS CHAR  NO-UNDO.
DEF VAR LC_ExportFile       AS CHAR  NO-UNDO.
DEF VAR LC_Msg              AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you want to Export Data Files?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTON YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   ASSIGN LI_NErrors = 0
          REP-MSG1   = ""
          REP-MSG2   = ""
          LL_Cancelled = no.
   ENABLE  Btn_Stop WITH FRAME MAIN-FRAME.
   DISABLE Btn_Limits Btn_Close Btn_Start CB_Class COBR-BRW MAIN-BRW Btn_Export
           PD_RunDate PL_AllRIPaths PL_AllRisksOnly PL_PrintCovers 
           PL_PrintProduct PL_ProdAllRisks RIPR-BRW LI_PageSize
      WITH FRAME MAIN-FRAME.
   EXPORT-BLOCK:
   DO:
       RUN SetMessage("Exporting Profile Data, Please wait...").
       ASSIGN LC_ExportDir  = GC_Dir
              LC_ExportFile = LC_ExportDir + "CProfile.d".
       OUTPUT STREAM R-STREAM TO VALUE(LC_ExportFile).
       FOR EACH T-PROFILE NO-LOCK:
           EXPORT STREAM R-STREAM T-PROFILE.
           PROCESS EVENTS.
           IF LL_Cancelled THEN DO:
              RUN AssertCancel.
              IF RETURN-VALUE = "CANCEL" THEN LEAVE EXPORT-BLOCK.
           END.
       END.
       OUTPUT STREAM R-STREAM CLOSE.

       RUN SetMessage("Exporting Products Data, Please wait...").
       ASSIGN LC_ExportFile = LC_ExportDir + "CPByProd.d".
       OUTPUT STREAM R-STREAM TO VALUE(LC_ExportFile).
       FOR EACH T-BYPROD NO-LOCK:
           EXPORT STREAM R-STREAM T-BYPROD.
           PROCESS EVENTS.
           IF LL_Cancelled THEN DO:
              RUN AssertCancel.
              IF RETURN-VALUE = "CANCEL" THEN LEAVE EXPORT-BLOCK.
           END.
       END.
       OUTPUT STREAM R-STREAM CLOSE.

       RUN SetMessage("Exporting Covers Data, Please wait...").
       ASSIGN LC_ExportFile = LC_ExportDir + "CPByCovr.d".
       OUTPUT STREAM R-STREAM TO VALUE(LC_ExportFile).
       FOR EACH T-BYCOVR NO-LOCK:
           EXPORT STREAM R-STREAM T-BYCOVR.
           PROCESS EVENTS.
           IF LL_Cancelled THEN DO:
              RUN AssertCancel.
              IF RETURN-VALUE = "CANCEL" THEN LEAVE EXPORT-BLOCK.
           END.
       END.
   END. /* EXPORT-BLOCK: */
   OUTPUT STREAM R-STREAM CLOSE.
   ENABLE Btn_Limits Btn_Close Btn_Start CB_Class COBR-BRW MAIN-BRW Btn_Export
          PD_RunDate 
          PL_AllRIPaths PL_AllRisksOnly PL_PrintCovers PL_PrintProduct 
          PL_ProdAllRisks WHEN PL_PrintProduct
          LI_PageSize   RIPR-BRW
     WITH FRAME MAIN-FRAME.
   HIDE REP-MSG2 IN FRAME MAIN-FRAME.
   IF LL_Cancelled THEN
      RUN SetMessage ("Process was Cancelled!").
   ELSE
      RUN SetMessage ("Data Files Export Done.").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LogError MAIN-FRAME 
PROCEDURE LogError :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_NErrors = LI_NErrors + 1.
   DISPLAY LI_NErrors WITH FRAME MAIN-FRAME.
   DISPLAY STREAM E-STREAM
           RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999")
                            COLUMN-LABEL "R/I Path" FORMAT "X(7)"
           POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9"))
                          + "-" + TRIM(STRING(POLCOM.Policy_Seq,"9999"))
                            COLUMN-LABEL "Policy No" FORMAT "X(18)"
           CESSION.Risk_ID  COLUMN-LABEL "Risk" WHEN AVAILABLE CESSION
           LD_PolSAR        COLUMN-LABEL "Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
           POLCOM.Cur_Code  COLUMN-LABEL "C/Y"
           LD_PolPrem       COLUMN-LABEL "Premium" FORMAT ">>>,>>>,>>>,>>9"
           POLCOM.Pol_SerNo COLUMN-LABEL "Policy s/n"
           POLCOM.OldSystem COLUMN-LABEL "Old" FORMAT "yes/"
           POLCOM.Inception
           POLCOM.Expiry
           POLCOM.Status_Code COLUMN-LABEL "S" 
           POLCOM.Status_Date COLUMN-LABEL "Sts. Date"
      WITH FRAME ERR-FRAME DOWN NO-LABELS STREAM-IO NO-BOX WIDTH 230.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenCOBRisks MAIN-FRAME 
PROCEDURE OpenCOBRisks :
/*------------------------------------------------------------------------------
  Purpose:
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY COBR-BRW 
          FOR EACH RICOBRSK WHERE RICOBRSK.Class_Code = LC_Class
                              AND RICOBRSK.Path_Seq   = LI_RIPSeq
                              AND RICOBRSK.Risk_ID    = LC_RIPRisk NO-LOCK,
              EACH COBRISK WHERE COBRISK.Class_Code = RICOBRSK.Class_Code
                             AND COBRISK.Risk_No = RICOBRSK.Risk_No NO-LOCK.
   DISPLAY COBR-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenRIPQuery MAIN-FRAME 
PROCEDURE OpenRIPQuery :
/*------------------------------------------------------------------------------
  Purpose: 
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF YEAR(PD_RunDate) = YEAR(TODAY) THEN DO:
      OPEN QUERY MAIN-BRW 
             FOR EACH RIPATH WHERE RIPATH.Class_Code >= LC_FromClass
                               AND RIPATH.Class_Code <= LC_ToClass 
                               AND (RIPATH.ActivePath = yes OR
                                    RIPATH.UY_Based   = yes) NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW 
             FOR EACH RIPATH WHERE RIPATH.Class_Code >= LC_FromClass
                               AND RIPATH.Class_Code <= LC_ToClass 
                               AND (RIPATH.ActivePath = yes OR 
                                    RIPATH.Und_Year = YEAR(PD_RunDate) OR
                                    RIPATH.UY_Based   = yes) NO-LOCK.
   END.
   GET FIRST MAIN-BRW.
   IF AVAILABLE RIPATH THEN DO:
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenRIPRisks MAIN-FRAME 
PROCEDURE OpenRIPRisks :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   OPEN QUERY RIPR-BRW 
          FOR EACH RIPTHRSK WHERE RIPTHRSK.Class_Code = LC_Class 
                               AND RIPTHRSK.Path_Seq  = LI_RIPSeq NO-LOCK.
   HIDE COBR-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintCoverHeader MAIN-FRAME 
PROCEDURE PrintCoverHeader :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_ProdDesc = "        BY: INSURANCE COVERAGE"
           LC_RiskDesc = "     COVER: " + T-BYCOVR.Cover + "  - " + COVERAGE.Eng_Desc.
    PAGE STREAM R-STREAM.
    LI_Page = LI_Page + 1.
    DISPLAY STREAM R-STREAM
            CAPS(GC_CoName) AT 5 FORMAT "X(50)"
            "Date:" TO 102 PD_RunDate FORMAT "99/99/9999"
            "CESSION PROFILE OF R/I PATH:" AT 30
               LC_Class + "-" + STRING(LI_PathSeq,"999") FORMAT "X(7)"
               " - " RIPATH.RIPathName FORMAT "X(50)"
               "Page:" TO 102 
               TRIM(STRING(LI_Page,">>>,>>9")) FORMAT "X(7)" SKIP
            LC_ProdDesc AT 38 FORMAT "X(60)" SKIP
            LC_RiskDesc AT 38 FORMAT "X(60)" SKIP
               "FIGURES IN:" AT 38 LC_PathCur FORMAT "X(30)" SKIP(1)
            LC_LinkedTo AT  5 FORMAT "X(60)" 
            RIPATH.ActivePath FORMAT "[X]/[ ]" AT 15 "Active"
                "     #Acc:" RIPATH.Nbr_Acc FORMAT "9"
                "           Effective:" RIPATH.Path_Date FORMAT "99/99/9999"
            SPACE(15) RIPATH.UY_Based   FORMAT "[X]/[ ]" "U/Based" 
                "    U/Year:"  RIPATH.Und_Year FORMAT "9999" SKIP(1)
        WITH FRAME FRAME-PRODHDR DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintCovers MAIN-FRAME 
PROCEDURE PrintCovers :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF VAR iaNbr     AS INT  NO-UNDO INIT 0.
DEF VAR daPremium AS DEC  NO-UNDO INIT 0.
DEF VAR daSAR     AS DEC  NO-UNDO INIT 0.
DEF VAR itNbr     AS INT  NO-UNDO INIT 0.
DEF VAR dtPremium AS DEC  NO-UNDO INIT 0.
DEF VAR dtSAR     AS DEC  NO-UNDO INIT 0.
DEF VAR iNbr      AS INT  NO-UNDO.
DEF VAR dPremium  AS DEC  NO-UNDO.
DEF VAR dSAR      AS DEC  NO-UNDO.
DEF VAR LI_Print  AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-BYCOVR WHERE T-BYCOVR.NbrPol > 0 NO-LOCK:
       ASSIGN iaNbr     = iaNbr     + T-BYCOVR.NbrPol
              daPremium = daPremium + T-BYCOVR.TotCessions
              daSAR     = daSAR     + T-BYCOVR.TotSAR.
   END.

   FOR EACH T-BYCOVR WHERE T-BYCOVR.NbrPol > 0 NO-LOCK,
       EACH PRODUCT  WHERE PRODUCT.Product = T-BYCOVR.Product NO-LOCK,
       EACH COVERAGE WHERE COVERAGE.Cover  = T-BYCOVR.Cover NO-LOCK
       BREAK BY T-BYCOVR.Cover
             BY T-BYCOVR.Sum_at_Risk
             BY T-BYCOVR.Product:
       IF FIRST-OF(T-BYCOVR.Cover) THEN DO:
          RUN PrintCoverHeader.
          ASSIGN itNbr = 0
                 dtPremium = 0
                 dtSAR = 0.
                 LI_Print = 0.
       END.
       IF FIRST-OF(T-BYCOVR.Sum_at_Risk) THEN DO:
          ASSIGN iNbr = 0
                 dPremium = 0
                 dSAR = 0.
       END.
       ASSIGN  iNbr       = iNbr     + T-BYCOVR.NbrPol
               dPremium   = dPremium + T-BYCOVR.TotCessions
               dSAR       = dSAR     + T-BYCOVR.TotSAR.

       IF LAST-OF(T-BYCOVR.Sum_at_Risk) THEN DO:
          ASSIGN LI_Print   = LI_Print + 1
                 LD_AvgSAR  = ROUND((dSAR / iNbr) + .49, 0)
                 LD_AvgPrm  = ROUND((dPremium / iNbr) + .49, 0)
                 LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4)
                 LD_NbrPct  = ROUND(iNbr     * 100 / iaNbr, 2)
                 LD_PrmPct  = ROUND(dPremium * 100 / daPremium, 2)
                 LD_SARPct  = ROUND(dSAR     * 100 / daSAR, 2)
                 itNbr      = itNbr     + iNbr
                 dtPremium  = dtPremium + dPremium
                 dtSAR      = dtSAR     + dSAR.
          IF LINE-COUNTER(R-STREAM) > LI_PageSize - 5 THEN
             RUN PrintCoverHeader.
          DISPLAY STREAM R-STREAM
                  T-BYCOVR.Sum_at_Risk  AT 3 COLUMN-LABEL "Sum @ Risk!Less than or =" 
                  iNbr         COLUMN-LABEL "#Policies"          FORMAT ">>>,>>9"
                  dPremium     COLUMN-LABEL "Total Net Premiums" FORMAT ">>,>>>,>>>,>>>,>>9"
                  dSAR         COLUMN-LABEL "Total Sum Insured"  FORMAT ">>>,>>>,>>>,>>>,>>9"
                  LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
                  LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
                  LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"
                  LD_NbrPct     COLUMN-LABEL "#Pol!as %"  FORMAT ">>9.99"
                  LD_PrmPct     COLUMN-LABEL "Prem!as %"  FORMAT ">>9.99"
                  LD_SARPct     COLUMN-LABEL "SAR!as %"   FORMAT ">>9.99"
            WITH FRAME FRAME-COVERDET DOWN STREAM-IO NO-BOX WIDTH 230.
       END.

       IF LAST-OF(T-BYCOVR.Cover) AND LI_Print > 1 THEN DO:
          ASSIGN LD_AvgSAR  = ROUND((dtSAR / itNbr) + .49, 0)
                 LD_AvgPrm  = ROUND((dtPremium / itNbr) + .49, 0)
                 LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4)
                 LD_NbrPct  = ROUND(itNbr     * 100 / iaNbr, 2)
                 LD_PrmPct  = ROUND(dtPremium * 100 / daPremium, 2)
                 LD_SARPct  = ROUND(dtSAR     * 100 / daSAR, 2).
          IF LINE-COUNTER(R-STREAM) > LI_PageSize - 3 THEN
             RUN PrintCoverHeader.
          DISPLAY STREAM R-STREAM
                  "--------- ------------------ -------------------" AT 19
                  "--------------- --------------- ------------ ------ ------ ------"
                  itNbr       AT 21 FORMAT ">>>,>>9"
                  dtPremium         FORMAT ">>,>>>,>>>,>>>,>>9"
                  dtSAR             FORMAT ">>>,>>>,>>>,>>>,>>9"
                  LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
                  LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
                  LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"
                  LD_NbrPct     COLUMN-LABEL "#Pol!as %"  FORMAT ">>9.99"
                  LD_PrmPct     COLUMN-LABEL "Prem!as %"  FORMAT ">>9.99"
                  LD_SARPct     COLUMN-LABEL "SAR!as %"   FORMAT ">>9.99"
             WITH FRAME FRAME-COVERAGESX DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230. 
       
       END.
   END.
   ASSIGN LD_AvgSAR  = ROUND((dSARPol / iNbrPol) + .49, 0)
          LD_AvgPrm  = ROUND((dPrmPol / iNbrPol) + .49, 0)
          LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4).
          IF LINE-COUNTER(R-STREAM) > LI_PageSize - 4 THEN
             RUN PrintCoverHeader.
   DISPLAY STREAM R-STREAM
           "" SKIP
           "--------- ------------------ -------------------" AT 19
           "--------------- --------------- ------------"
           "ALL COVERS" TO 17
           iaNbr       AT 21 FORMAT ">>>,>>9"
           daPremium         FORMAT ">>,>>>,>>>,>>>,>>9"
           daSAR             FORMAT ">>>,>>>,>>>,>>>,>>9" SKIP
           iNbrPol     AT 21 FORMAT ">>>,>>9"
           dPrmPol           FORMAT ">>,>>>,>>>,>>>,>>9"
           dSARPol           FORMAT ">>>,>>>,>>>,>>>,>>9"
           LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
           LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
           LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"
      WITH FRAME FRAME-ALLCOVERAGES DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintFooter MAIN-FRAME 
PROCEDURE PrintFooter :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF VAR LC_Work   AS CHAR NO-UNDO.
DEF VAR ipNbr     AS INT  NO-UNDO.
DEF VAR dpPremium AS DEC  NO-UNDO.
DEF VAR dpSAR     AS DEC  NO-UNDO.
DEF VAR LC_SAR    AS CHAR NO-UNDO.
DEF VAR icNbr     AS INT  NO-UNDO.
DEF VAR dcPremium AS DEC  NO-UNDO.
DEF VAR dcSAR     AS DEC  NO-UNDO.
DEF VAR itNbr     AS INT  NO-UNDO.
DEF VAR dtPremium AS DEC  NO-UNDO.
DEF VAR dtSAR     AS DEC  NO-UNDO.
DEF VAR dtSI      AS DEC  NO-UNDO.
DEF VAR LL_Print  AS LOG  NO-UNDO.
DEF VAR LI_Print  AS INT  NO-UNDO.

DEF VAR LD_FacNbr    AS DEC             NO-UNDO.
DEF VAR LD_FacSAR    AS DEC             NO-UNDO.
DEF VAR LD_FacPrm    AS DEC             NO-UNDO.
DEF VAR LD_QshNbr    AS DEC             NO-UNDO.
DEF VAR LD_QshSAR    AS DEC             NO-UNDO.
DEF VAR LD_QshPrm    AS DEC             NO-UNDO.
DEF VAR LD_SrpNbr    AS DEC             NO-UNDO.
DEF VAR LD_SrpSAR    AS DEC             NO-UNDO.
DEF VAR LD_SrpPrm    AS DEC             NO-UNDO.
DEF VAR LD_SrpNbr2   AS DEC             NO-UNDO.
DEF VAR LD_SrpSAR2   AS DEC             NO-UNDO.
DEF VAR LD_SrpPrm2   AS DEC             NO-UNDO.
DEF VAR LD_FcbNbr    AS DEC             NO-UNDO.
DEF VAR LD_FcbSAR    AS DEC             NO-UNDO.
DEF VAR LD_FcbPrm    AS DEC             NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    IF T-PROFILE.Risk_ID = "" THEN DO:
       ASSIGN LD_PathNbr = Nbr
              LD_PathPrm = LD_Premium
              LD_PathSAR = LD_SAR
              LC_Work    = ""
              iNbrPol    = Nbr
              dPrmPol    = LD_Premium
              dSARPol    = LD_SAR.
    END.
    ELSE DO:
       ASSIGN LD_NbrPct = ROUND(Nbr        * 100 / LD_PathNbr, 2)
              LD_PrmPct = ROUND(LD_Premium * 100 / LD_PathPrm, 2)
              LD_SARPct = ROUND(LD_SAR     * 100 / LD_PathSAR, 2)
              LC_Work   = "% ALL".
    END.
    ASSIGN LD_AvgSAR  = ROUND((LD_SAR / Nbr) + .49, 0)
           LD_AvgPrm  = ROUND((LD_Premium / Nbr) + .49, 0)
           LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4)
           LD_FacNbr  = ROUND(LD_FAC[1] * 100 / Nbr,2)
           LD_FacSAR  = ROUND(LD_FAC[2] * 100 / LD_SAR,2)
           LD_FacPrm  = ROUND(LD_FAC[3] * 100 / LD_Premium,2)
           LD_QshNbr  = ROUND(LD_QS [1] * 100 / Nbr,2)
           LD_QshSAR  = ROUND(LD_QS [2] * 100 / LD_SAR,2)
           LD_QshPrm  = ROUND(LD_QS [3] * 100 / LD_Premium,2)
           LD_SrpNbr  = ROUND(LD_SRP[1] * 100 / Nbr,2)
           LD_SrpSAR  = ROUND(LD_SRP[2] * 100 / LD_SAR,2)
           LD_SrpPrm  = ROUND(LD_SRP[3] * 100 / LD_Premium,2)
           LD_SrpNbr2  = ROUND(LD_SRP2[1] * 100 / Nbr,2)
           LD_SrpSAR2  = ROUND(LD_SRP2[2] * 100 / LD_SAR,2)
           LD_SrpPrm2  = ROUND(LD_SRP2[3] * 100 / LD_Premium,2)
           LD_FcbNbr  = ROUND(LD_FCB[1] * 100 / Nbr,2)
           LD_FcbSAR  = ROUND(LD_FCB[2] * 100 / LD_SAR,2)
           LD_FcbPrm  = ROUND(LD_FCB[3] * 100 / LD_Premium,2).
    DISPLAY STREAM R-STREAM
            "--------- ------------------ -------------------" AT 19
            "--------------- --------------- ------------ ------ ------ ------ ------ ------ ------ ------ ------  ------- ------- ------- ------ ------ ------"
            Nbr     AT 21 FORMAT ">>>,>>9"
            LD_Premium    FORMAT ">>,>>>,>>>,>>>,>>9"
            LD_SAR        FORMAT ">>>,>>>,>>>,>>>,>>9"
            LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
            LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
            LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"
            LD_FacNbr        FORMAT ">>9.99"   WHEN LD_FacNbr > 0
            LD_FacSAR        FORMAT ">>9.99"   WHEN LD_FacNbr > 0
            LD_FacPrm        FORMAT ">>9.99"   WHEN LD_FacNbr > 0
            LD_QshSAR        FORMAT ">>9.99"   WHEN LD_QshNbr > 0
            LD_QshPrm        FORMAT ">>9.99"   WHEN LD_QshNbr > 0
            LD_SrpNbr        FORMAT ">>9.99"   WHEN LD_SrpNbr > 0
            LD_SrpSAR        FORMAT ">>9.99"   WHEN LD_SrpNbr > 0
            LD_SrpPrm        FORMAT ">>9.99"   WHEN LD_SrpNbr > 0
            LD_SrpNbr2       FORMAT ">>>9.99"   WHEN LD_SrpNbr2 > 0
            LD_SrpSAR2       FORMAT ">>>9.99"   WHEN LD_SrpNbr2 > 0
            LD_SrpPrm2       FORMAT ">>>9.99"   WHEN LD_SrpNbr2 > 0
            LD_FcbNbr        FORMAT ">>9.99"   WHEN LD_FcbNbr > 0
            LD_FcbSAR        FORMAT ">>9.99"   WHEN LD_FcbNbr > 0
            LD_FcbPrm        FORMAT ">>9.99"   WHEN LD_FcbNbr > 0 SKIP
            LC_Work    TO 17 FORMAT "X(5)"
            LD_NbrPct  TO 27 FORMAT ">>>9.99%" WHEN T-PROFILE.Risk_ID <> ""
            LD_PrmPct  TO 46 FORMAT ">>>9.99%" WHEN T-PROFILE.Risk_ID <> ""
            LD_SARPct  TO 66 FORMAT ">>>9.99%" WHEN T-PROFILE.Risk_ID <> ""
          WITH FRAME FRAME-TOT DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 250.

    IF LINE-COUNTER(R-STREAM) > LI_PageSize - 5 THEN
       RUN PrintHeader.
    
    DISPLAY STREAM R-STREAM 
            "" SKIP
            "A- CONTRIBUTING INSURANCE PRODUCTS:" AT 3 SKIP
       WITH FRAME FRAME-TOT01 DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230.

    FOR EACH T-BYPROD  WHERE T-BYPROD.Risk_ID  = T-PROFILE.Risk_ID NO-LOCK,
        EACH B-PRODUCT WHERE B-PRODUCT.Product = T-BYPROD.Product NO-LOCK,
        FIRST PRODRI   WHERE PRODRI.Class_Code = T-PROFILE.Class_Code
                         AND PRODRI.Product    = T-BYPROD.Product NO-LOCK
        BREAK BY T-BYPROD.Product:
        IF FIRST-OF(T-BYPROD.Product) THEN DO:
           ASSIGN ipNbr = 0
                  dpPremium = 0
                  dpSAR = 0.
        END.
        ASSIGN ipNbr     = ipNbr     + T-BYPROD.NbrPol
               dpPremium = dpPremium + T-BYPROD.TotCessions
               dpSAR     = dpSAR     + T-BYPROD.TotSAR.
        IF LAST-OF(T-BYPROD.Product) THEN DO:
           ASSIGN LD_NbrPct  = ROUND(ipNbr     * 100 / Nbr, 2)
                  LD_PrmPct  = ROUND(dpPremium * 100 / LD_Premium, 2)
                  LD_SARPct  = ROUND(dpSAR     * 100 / LD_SAR, 2)
                  LD_AvgSAR  = ROUND((dpSAR / ipNbr) + .49, 0)
                  LD_AvgPrm  = ROUND((dpPremium / ipNbr) + .49, 0)
                  LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4).
           IF LINE-COUNTER(R-STREAM) > LI_PageSize THEN
              RUN PrintHeader.
           DISPLAY STREAM R-STREAM
                   T-BYPROD.Product TO 17 COLUMN-LABEL "Product"
                   ipNbr   TO 27 COLUMN-LABEL "#Policies" FORMAT ">>>,>>9"
                   dpPremium     COLUMN-LABEL "Total Net Premiums" FORMAT ">>,>>>,>>>,>>>,>>9"
                   dpSAR         COLUMN-LABEL "Total Sums @ Risk"  FORMAT ">>>,>>>,>>>,>>>,>>9"
                   LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9" WHEN ipNbr > 0
                   LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9" WHEN ipNbr > 0
                   LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999" WHEN ipNbr > 0 AND LD_AvgSAR > 0
                   LD_NbrPct  COLUMN-LABEL "#Pol!as %"  FORMAT ">>9.99" WHEN ipNbr > 0
                   LD_PrmPct  COLUMN-LABEL "Prem!as %"  FORMAT ">>9.99" WHEN ipNbr > 0
                   LD_SARPct  COLUMN-LABEL "SAR!as %"   FORMAT ">>9.99" WHEN ipNbr > 0 AND LD_SAR > 0
                   B-PRODUCT.Prod_Str  COLUMN-LABEL "Str#" FORMAT ">>>9"
                   B-PRODUCT.Prod_Desc COLUMN-LABEL "Insurance Product" FORMAT "X(29)"
              WITH FRAME FRAME-TOT02 DOWN STREAM-IO NO-BOX WIDTH 230.
        END.
    END.
    /* Print Contibuting Coverages ONLY if ALL Risk Categories */
    IF T-PROFILE.Risk_ID = "" THEN DO:
       IF LINE-COUNTER(R-STREAM) > LI_PageSize - 5 THEN
          RUN PrintHeader.
       DISPLAY STREAM R-STREAM 
               "" SKIP
               "B- CONTRIBUTING INSURANCE PRODUCT TEMPLATES:" AT 3 SKIP(1)
          WITH FRAME FRAME-TOT03 DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230.
       ASSIGN itNbr     = 0
              dtPremium = 0
              dtSAR     = 0         dtSI = 0.
       
       FOR EACH PRODTMPL  WHERE PRODTMPL.Class_Code = RIPATH.Class_Code NO-LOCK,
           EACH B-PRODUCT WHERE B-PRODUCT.Product   = PRODTMPL.Product NO-LOCK,
           EACH COVERAGE  WHERE COVERAGE.Cover      = PRODTMPL.Cover NO-LOCK
           BREAK BY PRODTMPL.Product
                 BY PRODTMPL.Order:
                 
           IF FIRST-OF(PRODTMPL.Product) THEN DO:
              LI_Print = 0.
           END.
           ASSIGN LL_NewPage = no
                  LC_SAR  = (IF PRODTMPL.SAR_Formula = "0"
                                THEN " +SI"
                                ELSE "" ).
           ASSIGN icNbr     = 0
                  dcPremium = 0
                  dcSAR     = 0    LL_Print = yes.
           FOR EACH T-BYCOVR WHERE T-BYCOVR.Product = PRODTMPL.Product
                               AND T-BYCOVR.Cover   = PRODTMPL.Cover NO-LOCK:
               ASSIGN icNbr     = icNbr     + T-BYCOVR.NbrPol
                      dcPremium = dcPremium + T-BYCOVR.TotCessions
                      dcSAR     = dcSAR     + T-BYCOVR.TotSAR.
           END.
           IF PRODTMPL.Str_No <> B-PRODUCT.Prod_Str THEN DO:
              FIND B-PRODTMPL WHERE B-PRODTMPL.Product = PRODTMPL.Product
                                AND B-PRODTMPL.Str_No  = B-PRODUCT.Prod_Str
                                AND B-PRODTMPL.Cover   = PRODTMPL.Cover NO-LOCK NO-ERROR.
              ASSIGN LL_Print = NOT AVAILABLE B-PRODTMPL AND (icNbr > 0).
           END.
           IF LL_Print THEN DO:
               ASSIGN LI_Print   = LI_Print + 1
                      LD_NbrPct  = ROUND(icNbr     * 100 / Nbr, 2)
                      LD_PrmPct  = ROUND(dcPremium * 100 / LD_Premium, 2)
                      LD_SARPct  = ROUND(dcSAR     * 100 / LD_SAR, 2)
                      LD_AvgSAR  = ROUND((dcSAR / icNbr) + .49, 0)
                      LD_AvgPrm  = ROUND((dcPremium / icNbr) + .49, 0)
                      LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4)
                      itNbr      = itNbr     + icNbr
                      dtPremium  = dtPremium + dcPremium
                      dtSI       = dtSI      + dcSAR
                      dtSAR      = dtSAR     + (IF PRODTMPL.SAR_Formula = "0" THEN dcSAR ELSE 0).
               IF LINE-COUNTER(R-STREAM) > LI_PageSize - 3 THEN DO:
                  LL_NewPage = yes.
                  RUN PrintHeader.
               END.
               DISPLAY STREAM R-STREAM
                       PRODTMPL.Product AT 6  COLUMN-LABEL "Prodct"     WHEN FIRST-OF(PRODTMPL.Product) OR LL_NewPage OR LI_Print = 1
                       PRODTMPL.Cover         COLUMN-LABEL "Cover" 
                       icNbr         COLUMN-LABEL "#Policies"          FORMAT ">>>,>>9" WHEN icNbr > 0
                       dcPremium     COLUMN-LABEL "Total Net Premiums" FORMAT ">>,>>>,>>>,>>>,>>9" WHEN icNbr > 0
                       dcSAR         COLUMN-LABEL "Total Sum Insured"  FORMAT ">>>,>>>,>>>,>>>,>>9" WHEN icNbr > 0
                       LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9" WHEN icNbr > 0
                       LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9" WHEN icNbr > 0
                       LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"    WHEN icNbr > 0
                       LD_NbrPct     COLUMN-LABEL "#Pol!as %"  FORMAT ">>9.99" WHEN icNbr > 0 
                       LD_PrmPct     COLUMN-LABEL "Prem!as %"  FORMAT ">>9.99" WHEN icNbr > 0
                       LD_SARPct     COLUMN-LABEL "SAR!as %"   FORMAT ">>9.99" WHEN LC_SAR <> "" AND icNbr > 0 
                       LC_SAR        COLUMN-LABEL "SAR=" FORMAT "X(4)"
                       COVERAGE.Eng_Desc      COLUMN-LABEL "Insurance Coverage" FORMAT "X(21)"
                       PRODTMPL.Str_No COLUMN-LABEL "Str#" FORMAT ">>>9" WHEN PRODTMPL.Str_No <> B-PRODUCT.Prod_Str
                       PRODTMPL.Path_Acc COLUMN-LABEL "Ac" FORMAT ">9"  WHEN PRODTMPL.Path_Acc > 1
                  WITH FRAME FRAME-CVRTEMPLATE DOWN STREAM-IO NO-BOX WIDTH 230. 
           END.
           IF LAST-OF(PRODTMPL.Product) THEN DO:
              DOWN STREAM R-STREAM 1 WITH FRAME FRAME-CVRTEMPLATE.
           END.
       END.
       ASSIGN LD_AvgSAR  = ROUND((dtSAR / Nbr) + .49, 0)
              LD_AvgPrm  = ROUND((dtPremium / Nbr) + .49, 0)
              LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4).
       DISPLAY STREAM R-STREAM
               "--------- ------------------ -------------------" AT 19
               "--------------- --------------- ------------"
               ipNbr       AT 21 FORMAT ">>>,>>9" WHEN FALSE
               dtPremium         FORMAT ">>,>>>,>>>,>>>,>>9"
               dtSI              FORMAT ">>>,>>>,>>>,>>>,>>9" SKIP
               Nbr         AT 21 FORMAT ">>>,>>9"
               "Total Sums @ Risk:" TO 46
               dtSAR       AT 48 FORMAT ">>>,>>>,>>>,>>>,>>9"
               LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
               LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
               LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"
          WITH FRAME FRAME-CVRTEMPTOT DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230. 
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintHeader MAIN-FRAME 
PROCEDURE PrintHeader :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF T-PROFILE.Risk_ID = "" THEN DO:
       LC_RiskDesc = "      RISK: ( ALL CATEGORIES )".
    END.
    ELSE DO:
       IF T-PROFILE.Risk_ID = "__" THEN DO:
          LC_RiskDesc = "      RISK: ( POLICIES w/o R/I DISTRIBUTION )".
       END.
       ELSE DO:
          LC_RiskDesc = "      RISK: " + T-PROFILE.Risk_ID + " - ".
          FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = RIPATH.Class_Code
                          AND RIPTHRSK.Path_Seq   = RIPATH.Path_Seq
                          AND RIPTHRSK.Risk_ID    = T-PROFILE.Risk_ID NO-LOCK NO-ERROR.
          IF AVAILABLE RIPTHRSK THEN
             LC_RiskDesc = LC_RiskDesc + CAPS(RIPTHRSK.Descr).
          ELSE 
             LC_RiskDesc = LC_RiskDesc + "*** NOT FOUND ***".
       END.
    END.
    PAGE STREAM R-STREAM.
    LI_Page = LI_Page + 1.
    DISPLAY STREAM R-STREAM
            CAPS(GC_CoName) AT 5 FORMAT "X(50)"
            "Date:" TO 102 PD_RunDate FORMAT "99/99/9999"
            "CESSION PROFILE OF R/I PATH:" AT 30
               LC_Class + "-" + STRING(LI_PathSeq,"999") FORMAT "X(7)"
               " - " RIPATH.RIPathName FORMAT "X(50)" 
               "Page:" TO 102
               TRIM(STRING(LI_Page,">>>,>>9")) FORMAT "X(7)" SKIP
            LC_ProdDesc AT 38 FORMAT "X(60)" SKIP
            LC_RiskDesc AT 38 FORMAT "X(60)" SKIP
               "FIGURES IN:" AT 38 LC_PathCur FORMAT "X(30)" SKIP(1)
            LC_LinkedTo AT  5 FORMAT "X(60)" 
            RIPATH.ActivePath FORMAT "[X]/[ ]" AT 15 "Active"
                "     #Acc:" RIPATH.Nbr_Acc FORMAT "9"
                "           Effective:" RIPATH.Path_Date FORMAT "99/99/9999"
            SPACE(15) RIPATH.UY_Based   FORMAT "[X]/[ ]" "U/Based" 
                "    U/Year:"  RIPATH.Und_Year FORMAT "9999" SKIP(1)
        WITH FRAME FRAME-HDR DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPathSummary MAIN-FRAME 
PROCEDURE PrintPathSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_Facult    AS DEC  EXTENT 5   NO-UNDO.
DEF VAR LD_Qshare    AS DEC  EXTENT 5   NO-UNDO.
DEF VAR LD_Surplus   AS DEC  EXTENT 5   NO-UNDO.
DEF VAR LD_Surplus2  AS DEC  EXTENT 5   NO-UNDO.
DEF VAR LD_FacOb     AS DEC  EXTENT 5   NO-UNDO.
DEF VAR LI_TotNbr    AS INT             NO-UNDO.
DEF VAR LD_TotSAR    AS DEC             NO-UNDO.
DEF VAR LD_TotPrm    AS DEC             NO-UNDO.
DEF VAR k            AS INT             NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-PROFILE NO-LOCK,
       EACH RIPATH    WHERE RIPATH.Class_Code = T-PROFILE.Class_Code
                        AND RIPATH.Path_Seq   = T-PROFILE.Path_Seq NO-LOCK
         BREAK BY T-PROFILE.Class_Code
               BY T-PROFILE.Path_Seq
               BY T-PROFILE.Risk_ID:
       IF FIRST-OF(T-PROFILE.Path_Seq) THEN DO:
          RUN PrintSummaryHeader.
       END.
       IF FIRST-OF(T-PROFILE.Risk_ID) THEN DO:
          ASSIGN LD_Facult  = 0
                 LD_QShare  = 0
                 LD_Surplus = 0
                 LD_Surplus2 = 0
                 LD_FacOb   = 0
                 LI_TotNbr  = 0
                 LD_TotSAR  = 0
                 LD_TotPrm  = 0.
       END.
       ASSIGN LI_TotNbr = LI_TotNbr + T-PROFILE.NbrPol
              LD_TotSAR = LD_TotSAR + T-PROFILE.TotSAR
              LD_TotPrm = LD_TotPrm + T-PROFILE.TotCessions.
       DO k = 1 TO 5:
          ASSIGN LD_Facult  [k] = LD_Facult [k] + T-PROFILE.TotFacult [k]
                 LD_QShare  [k] = LD_QShare [k] + T-PROFILE.TotQShare [k]
                 LD_Surplus [k] = LD_Surplus[k] + T-PROFILE.TotSurplus[k]
                 LD_Surplus2 [k] = LD_Surplus2[k] + T-PROFILE.TotSurplus2[k]
                 LD_FacOb   [k] = LD_FacOb  [k] + T-PROFILE.TotFacOb  [k].
       END.
       IF LAST-OF(T-PROFILE.Risk_ID) THEN DO:
          CASE T-PROFILE.Risk_ID:
               WHEN ""   THEN LC_Work = "***  ALL RISK CATEGORIES ***".
               WHEN "__" THEN LC_Work = "?? - *** Unknown Risks ***".
               OTHERWISE DO:
                    FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = RIPATH.Class_Code
                                    AND RIPTHRSK.Path_Seq   = RIPATH.Path_Seq
                                    AND RIPTHRSK.Risk_ID    = T-PROFILE.Risk_ID NO-LOCK NO-ERROR.
                    IF AVAILABLE RIPTHRSK THEN LC_Work = RIPTHRSK.Descr.
                                          ELSE LC_Work = "*** Risk ID NOT FOUND ***".
                    LC_Work = T-PROFILE.Risk_ID + " - " + LC_Work.
               END.
          END CASE.
          IF LINE-COUNTER(R-STREAM) > LI_PageSize - 5 THEN
             RUN PrintSummaryHeader.
          DISPLAY STREAM R-STREAM
                  LC_Work         AT  8  COLUMN-LABEL "Risk Description" FORMAT "X(40)"
                  "- Totals....." AT 50
                     LI_TotNbr           COLUMN-LABEL "#Risks" FORMAT ">>>,>>>"
                     LD_TotSAR    TO 96  COLUMN-LABEL "Total!Sum at Risk" FORMAT ">>>>>>,>>>,>>>,>>>" 
                     LD_TotPrm    TO 122 COLUMN-LABEL "Total!Premiums" FORMAT ">>>>>>,>>>,>>>,>>>" 
                  "- Facultative" AT 50
                    LD_Facult[1]         COLUMN-LABEL "#Faclt" FORMAT ">>>,>>>"
                    ROUND(LD_Facult[1] * 100 / LI_TotNbr,2)    FORMAT ">>9.99"  WHEN LD_Facult[1] > 0
                    LD_Facult[2]         COLUMN-LABEL "Facultative!Sum at Risk" FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_Facult[2] * 100 / LD_TotSAR,2)    FORMAT ">>9.99"  WHEN LD_Facult[1] > 0
                    LD_Facult[3]         COLUMN-LABEL "Facultative!Premiums"    FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_Facult[3] * 100 / LD_TotPrm,2)    FORMAT ">>9.99"  WHEN LD_Facult[1] > 0
                  "- Q/Share...." AT 50
                    LD_QShare[1]         COLUMN-LABEL "#Q/Shr" FORMAT ">>>,>>>"
                    ROUND(LD_QShare[1] * 100 / LI_TotNbr,2)    FORMAT ">>9.99"  WHEN LD_QShare[1] > 0
                    LD_Qshare[2]         COLUMN-LABEL "Quota-Share!Sum at Risk" FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_QShare[2] * 100 / LD_TotSAR,2)    FORMAT ">>9.99"  WHEN LD_QShare[1] > 0
                    LD_Qshare[3]         COLUMN-LABEL "Quota-Share!Premiums"    FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_QShare[3] * 100 / LD_TotPrm,2)    FORMAT ">>9.99"  WHEN LD_QShare[1] > 0
                  "- Surplus...." AT 50
                    LD_Surplus[1]        COLUMN-LABEL "#Srpls" FORMAT ">>>,>>>"
                    ROUND(LD_Surplus[1] * 100 / LI_TotNbr,2)    FORMAT ">>9.99"  WHEN LD_Surplus[1] > 0
                    LD_Surplus[2]        COLUMN-LABEL "Surplus!Sum at Risk" FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_Surplus[2] * 100 / LD_TotSAR,2)    FORMAT ">>9.99"  WHEN LD_Surplus[1] > 0
                    LD_Surplus[3]        COLUMN-LABEL "Surplus!Premiums"    FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_Surplus[3] * 100 / LD_TotPrm,2)    FORMAT ">>9.99"  WHEN LD_Surplus[1] > 0
                  "- Surplus2..." AT 50
                    LD_Surplus2[1]        COLUMN-LABEL "#Srpls2" FORMAT ">>>,>>>"
                    ROUND(LD_Surplus2[1] * 100 / LI_TotNbr,2)    FORMAT ">>9.99"  WHEN LD_Surplus2[1] > 0
                    LD_Surplus2[2]        COLUMN-LABEL "Surplus2!Sum at Risk" FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_Surplus2[2] * 100 / LD_TotSAR,2)    FORMAT ">>9.99"  WHEN LD_Surplus2[1] > 0
                    LD_Surplus2[3]        COLUMN-LABEL "Surplus2!Premiums"    FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_Surplus2[3] * 100 / LD_TotPrm,2)    FORMAT ">>9.99"  WHEN LD_Surplus2[1] > 0
                  "- FACOB......" AT 50
                    LD_FacOb[1]          COLUMN-LABEL "#FACOB" FORMAT ">>>,>>>"
                    ROUND(LD_FacOb[1] * 100 / LI_TotNbr,2)    FORMAT ">>9.99"  WHEN LD_FacOb[1] > 0
                    LD_FacOb[2]          COLUMN-LABEL "FACOB!Sum at Risk" FORMAT ">>>>>>,>>>,>>>,>>>"
                    ROUND(LD_FacOb[2] * 100 / LD_TotSAR,2)    FORMAT ">>9.99"  WHEN LD_FacOb[1] > 0
                    LD_FacOb[3]          COLUMN-LABEL "FACOB!Premiums"    FORMAT ">>>>>>,>>>,>>>,>>>" 
                    ROUND(LD_FacOb[3] * 100 / LD_TotPrm,2)    FORMAT ">>9.99"  WHEN LD_FacOb[1] > 0 SKIP(1)
             WITH FRAME CPSUM-FRAME DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230. 
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintProduct MAIN-FRAME 
PROCEDURE PrintProduct :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF VAR iNbr      AS INT  NO-UNDO.
DEF VAR i         AS INT  NO-UNDO.
DEF VAR dPremium  AS DEC  NO-UNDO.
DEF VAR dSAR      AS DEC  NO-UNDO.
DEF VAR LC_Work   AS CHAR NO-UNDO.
DEF VAR LL_Cede   AS LOG  NO-UNDO.
DEF VAR LC_SAR    AS CHAR NO-UNDO.
DEF VAR ipNbr     AS INT  NO-UNDO.
DEF VAR dpPremium AS DEC  NO-UNDO.
DEF VAR dpSAR     AS DEC  NO-UNDO.
DEF VAR icNbr     AS INT  NO-UNDO.
DEF VAR dcPremium AS DEC  NO-UNDO.
DEF VAR dcSAR     AS DEC  NO-UNDO.
DEF VAR itNbr     AS INT  NO-UNDO.
DEF VAR dtPremium AS DEC  NO-UNDO.
DEF VAR dtSAR     AS DEC  NO-UNDO.
DEF VAR dtSI      AS DEC  NO-UNDO.
DEF VAR LL_Print  AS LOG  NO-UNDO.
DEF VAR LI_Print  AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    /* Clean Records Where Risk_ID has 0 Policies */
    LC_DelRisks = "".
    FOR EACH T-BYPROD WHERE T-BYPROD.Product = PRODUCT.Product NO-LOCK
        BREAK BY T-BYPROD.Product
              BY T-BYPROD.Risk_ID:
        IF FIRST-OF(T-BYPROD.Risk_ID) THEN DO:
           iNbr = 0.
        END.
        iNbr = iNbr + T-BYPROD.NbrPol.
        IF LAST-OF(T-BYPROD.Risk_ID) THEN DO:
           IF iNbr = 0 THEN LC_DelRisks = LC_DelRisks + "," + T-BYPROD.Risk_ID.
        END.
    END.
    IF LC_DelRisks <> "" THEN DO:
       ASSIGN LC_DelRisks = SUBSTR(LC_DelRisks,2).
       DO i = 1 TO NUM-ENTRIES(LC_DelRisks):
          FOR EACH T-BYPROD WHERE T-BYPROD.Product = PRODUCT.Product
                              AND T-BYPROD.Risk_ID = ENTRY(i,LC_DelRisks):
              DELETE T-BYPROD.
          END.
       END.
    END.
    
    FOR EACH T-BYPROD WHERE T-BYPROD.Product = PRODUCT.Product NO-LOCK
        BREAK BY T-BYPROD.Product
              BY T-BYPROD.Risk_ID
              BY T-BYPROD.Sum_at_Risk:
        IF FIRST-OF(T-BYPROD.Risk_ID) THEN DO:
           IF NOT PL_ProdAllRisks OR
              T-BYPROD.Risk_ID = "" THEN RUN PrintProductHeader.
           ASSIGN iNbr = 0
                  dPremium = 0
                  dSAR = 0.
        END.

        ASSIGN  iNbr     = iNbr     + T-BYPROD.NbrPol
                dPremium = dPremium + T-BYPROD.TotCessions
                dSAR     = dSAR     + T-BYPROD.TotSAR
                LD_AvgSAR  = ROUND((T-BYPROD.TotSAR / T-BYPROD.NbrPol) + .49, 0)
                LD_AvgPrm  = ROUND((T-BYPROD.TotCessions / T-BYPROD.NbrPol) + .49, 0)
                LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4).

       IF NOT PL_ProdAllRisks OR
          T-BYPROD.Risk_ID = "" THEN DO:
          IF LINE-COUNTER(R-STREAM) > LI_PageSize - 6 THEN
             RUN PrintProductHeader.
           DISPLAY STREAM R-STREAM
                   T-BYPROD.Sum_at_Risk  AT 3 COLUMN-LABEL "Sum @ Risk!Less than or =" 
                   T-BYPROD.NbrPol        WHEN T-BYPROD.NbrPol > 0
                   T-BYPROD.TotCessions   WHEN T-BYPROD.NbrPol > 0
                   T-BYPROD.TotSAR        WHEN T-BYPROD.NbrPol > 0
                   LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
                                           WHEN T-BYPROD.NbrPol > 0
                   LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
                                           WHEN T-BYPROD.NbrPol > 0
                   LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"
                                           WHEN T-BYPROD.NbrPol > 0
             WITH FRAME FRAME-PRODDET DOWN STREAM-IO NO-BOX WIDTH 230.
        END.
        
        IF LAST-OF(T-BYPROD.Risk_ID) THEN DO:
           IF T-BYPROD.Risk_ID = "" THEN DO:
              ASSIGN LD_PathNbr = iNbr
                     LD_PathPrm = dPremium
                     LD_PathSAR = dSAR
                     LC_Work    = "".
           END.
           ELSE DO:
              ASSIGN LD_NbrPct = ROUND(iNbr     * 100 / LD_PathNbr, 2)
                     LD_PrmPct = ROUND(dPremium * 100 / LD_PathPrm, 2)
                     LD_SARPct = ROUND(dSAR     * 100 / LD_PathSAR, 2)
                     LC_Work   = "% ALL".
           END.
           IF NOT PL_ProdAllRisks OR
              T-BYPROD.Risk_ID = "" THEN DO:
              ASSIGN LD_AvgSAR  = ROUND((dSAR / iNbr) + .49, 0)
                     LD_AvgPrm  = ROUND((dPremium / iNbr) + .49, 0)
                     LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4).
              DISPLAY STREAM R-STREAM
                      "--------- ------------------ -------------------" AT 19
                      "--------------- --------------- ------------"
                      iNbr       AT 19 FORMAT ">>>,>>9"
                      dPremium         FORMAT ">>,>>>,>>>,>>>,>>9"
                      dSAR             FORMAT ">>>,>>>,>>>,>>>,>>9"
                      LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
                      LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
                      LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999" SKIP(1)
                      LC_Work    TO 17 FORMAT "X(5)"
                      LD_NbrPct  TO 27 FORMAT ">>9.99 %" WHEN T-BYPROD.Risk_ID <> ""
                      LD_PrmPct  TO 46 FORMAT ">>9.99 %" WHEN T-BYPROD.Risk_ID <> ""
                      LD_SARPct  TO 66 FORMAT ">>9.99 %" WHEN T-BYPROD.Risk_ID <> ""
                 WITH FRAME FRAME-PRODTOT DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230.
           END.
           /* Print Product Template */
           IF T-BYPROD.Risk_ID = "" THEN DO:
              IF LINE-COUNTER(R-STREAM) > LI_PageSize - 6 THEN
                 RUN PrintProductHeader.
              DISPLAY STREAM R-STREAM
                      "" SKIP
                      "A- PRODUCT TEMPLATE - CURRENT STRATEGY#" AT 3
                      TRIM(STRING(PRODUCT.Prod_Str,">>>9")) FORMAT "X(4)" SKIP
                 WITH FRAME FRAME-TEMPLHDR DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230. 

              ASSIGN itNbr     = 0
                     dtPremium = 0
                     dtSAR     = 0         dtSI = 0.
       
              FOR EACH PRODTMPL  WHERE PRODTMPL.Product = PRODUCT.Product NO-LOCK,
                  EACH COVERAGE  WHERE COVERAGE.Cover   = PRODTMPL.Cover NO-LOCK
                  BREAK BY PRODTMPL.Order:
                 
                  ASSIGN LL_NewPage = no
                         LC_SAR  = (IF PRODTMPL.SAR_Formula = "0"
                                       THEN " +SI"
                                       ELSE "" ).
                  ASSIGN icNbr     = 0
                         dcPremium = 0
                         dcSAR     = 0    LL_Print = yes.
                  FOR EACH T-BYCOVR WHERE T-BYCOVR.Product = PRODTMPL.Product
                                      AND T-BYCOVR.Cover   = PRODTMPL.Cover NO-LOCK:
                      ASSIGN icNbr     = icNbr     + T-BYCOVR.NbrPol
                             dcPremium = dcPremium + T-BYCOVR.TotCessions
                             dcSAR     = dcSAR     + T-BYCOVR.TotSAR.
                  END.
                  IF PRODTMPL.Str_No <> PRODUCT.Prod_Str THEN DO:
                     FIND B-PRODTMPL WHERE B-PRODTMPL.Product = PRODTMPL.Product
                                       AND B-PRODTMPL.Str_No  = PRODUCT.Prod_Str
                                       AND B-PRODTMPL.Cover   = PRODTMPL.Cover NO-LOCK NO-ERROR.
                     ASSIGN LL_Print = NOT AVAILABLE B-PRODTMPL AND (icNbr > 0).
                  END.
                  IF LL_Print THEN DO:
                     ASSIGN LI_Print   = LI_Print + 1
                            LD_NbrPct  = ROUND(icNbr     * 100 / iNbr, 2)
                            LD_PrmPct  = ROUND(dcPremium * 100 / dPremium, 2)
                            LD_SARPct  = ROUND(dcSAR     * 100 / dSAR, 2)
                            LD_AvgSAR  = ROUND((dcSAR / icNbr) + .49, 0)
                            LD_AvgPrm  = ROUND((dcPremium / icNbr) + .49, 0)
                            LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4)
                            itNbr      = itNbr     + icNbr
                            dtPremium  = dtPremium + dcPremium
                            dtSI       = dtSI      + dcSAR
                            dtSAR      = dtSAR     + (IF PRODTMPL.SAR_Formula = "0" THEN dcSAR ELSE 0).
                     IF LINE-COUNTER(R-STREAM) > LI_PageSize - 3 THEN DO:
                        LL_NewPage = yes.
                        RUN PrintProductHeader.
                     END.
                     DISPLAY STREAM R-STREAM
                             PRODTMPL.Product AT 6  COLUMN-LABEL "Prodct"    WHEN LL_NewPage OR LI_Print = 1
                             PRODTMPL.Cover         COLUMN-LABEL "Cover" 
                             icNbr         COLUMN-LABEL "#Policies"          FORMAT ">>>,>>9" WHEN icNbr > 0
                             dcPremium     COLUMN-LABEL "Total Net Premiums" FORMAT ">>,>>>,>>>,>>>,>>9" WHEN icNbr > 0
                             dcSAR         COLUMN-LABEL "Total Sum Insured"  FORMAT ">>>,>>>,>>>,>>>,>>9" WHEN icNbr > 0
                             LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9" WHEN icNbr > 0
                             LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9" WHEN icNbr > 0
                             LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"    WHEN icNbr > 0
                             LD_NbrPct     COLUMN-LABEL "#Pol!as %"  FORMAT ">>9.99" WHEN icNbr > 0 
                             LD_PrmPct     COLUMN-LABEL "Prem!as %"  FORMAT ">>9.99" WHEN icNbr > 0
                             LD_SARPct     COLUMN-LABEL "SAR!as %"   FORMAT ">>9.99" WHEN LC_SAR <> "" AND icNbr > 0
                             LC_SAR        COLUMN-LABEL "SAR=" FORMAT "X(4)"
                             COVERAGE.Eng_Desc      COLUMN-LABEL "Insurance Cover" FORMAT "X(25)"
                             PRODTMPL.Str_No COLUMN-LABEL "Str#" FORMAT ">>>9" WHEN PRODTMPL.Str_No <> PRODUCT.Prod_Str
                             PRODTMPL.Path_Acc COLUMN-LABEL "A/c" FORMAT ">9"  WHEN PRODTMPL.Path_Acc > 1
                        WITH FRAME FRAME-CVRTEMPLATEX DOWN STREAM-IO NO-BOX WIDTH 230. 
                  END.
              END.
              ASSIGN LD_AvgSAR  = ROUND((dtSAR / iNbr) + .49, 0)
                     LD_AvgPrm  = ROUND((dtPremium / iNbr) + .49, 0)
                     LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4).
              DISPLAY STREAM R-STREAM
                      "--------- ------------------ -------------------" AT 19
                      "--------------- --------------- ------------"
                      itNbr        AT 21 FORMAT ">>>,>>9"
                      dtPremium         FORMAT ">>,>>>,>>>,>>>,>>9"
                      dtSI              FORMAT ">>>,>>>,>>>,>>>,>>9" SKIP
                      iNbr         AT 21 FORMAT ">>>,>>9"
                      "Total Sums @ Risk:" TO 46
                      dtSAR       AT 48 FORMAT ">>>,>>>,>>>,>>>,>>9"
                      LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
                      LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
                      LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"
                 WITH FRAME FRAME-CVRTEMPTOTX DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230. 
           END.
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintProductHeader MAIN-FRAME 
PROCEDURE PrintProductHeader :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF T-BYPROD.Risk_ID = "" THEN DO:
       LC_RiskDesc = "      RISK: ( ALL CATEGORIES )".
    END.
    ELSE DO:
       IF T-BYPROD.Risk_ID = "__" THEN DO:
          LC_RiskDesc = "      RISK: ( POLICIES w/o R/I DISTRIBUTION )".
       END.
       ELSE DO:
          LC_RiskDesc = "      RISK: " + T-BYPROD.Risk_ID + "  - ".
          FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = RIPATH.Class_Code
                          AND RIPTHRSK.Path_Seq   = RIPATH.Path_Seq
                          AND RIPTHRSK.Risk_ID    = T-BYPROD.Risk_ID NO-LOCK NO-ERROR.
          IF AVAILABLE RIPTHRSK THEN
             LC_RiskDesc = LC_RiskDesc + CAPS(RIPTHRSK.Descr).
          ELSE 
             LC_RiskDesc = LC_RiskDesc + "*** NOT FOUND ***".
       END.
    END.
    PAGE STREAM R-STREAM.
    LI_Page = LI_Page + 1.
    DISPLAY STREAM R-STREAM
            CAPS(GC_CoName) AT 3 FORMAT "X(50)"
            "Date:" TO 102 PD_RunDate FORMAT "99/99/9999"
            "CESSION PROFILE OF R/I PATH:" AT 30
               LC_Class + "-" + STRING(LI_PathSeq,"999") FORMAT "X(7)"
               " - " RIPATH.RIPathName FORMAT "X(50)"
               "Page:" TO 102 
               TRIM(STRING(LI_Page,">>>,>>9")) FORMAT "X(7)" SKIP
            LC_ProdDesc AT 38 FORMAT "X(60)" SKIP
            LC_RiskDesc AT 38 FORMAT "X(60)" SKIP
               "FIGURES IN:" AT 38 LC_PathCur FORMAT "X(30)" SKIP(1)
            LC_LinkedTo AT  5 FORMAT "X(60)" 
            RIPATH.ActivePath FORMAT "[X]/[ ]" AT 15 "Active"
                "     #Acc:" RIPATH.Nbr_Acc FORMAT "9"
                "           Effective:" RIPATH.Path_Date FORMAT "99/99/9999"
            SPACE(15) RIPATH.UY_Based   FORMAT "[X]/[ ]" "U/Based" 
                "    U/Year:"  RIPATH.Und_Year FORMAT "9999" SKIP(1)
        WITH FRAME FRAME-PRODHDR DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintSummaryHeader MAIN-FRAME 
PROCEDURE PrintSummaryHeader :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    PAGE STREAM R-STREAM.
    LI_Page = LI_Page + 1.
    DISPLAY STREAM R-STREAM
            CAPS(GC_CoName) AT 3 FORMAT "X(50)"
            "Date:" TO 102 PD_RunDate FORMAT "99/99/9999"
            "CESSION PROFILE OF R/I PATH:" AT 30
               LC_Class + "-" + STRING(LI_PathSeq,"999") FORMAT "X(7)"
               " - " RIPATH.RIPathName FORMAT "X(50)" 
            "S U M M A R Y   BY   R I S K   C A T E G O R Y" AT 30
               "Page:" TO 102
               TRIM(STRING(LI_Page,">>>,>>9")) FORMAT "X(7)" SKIP
            "FIGURES IN:" AT 38 LC_PathCur FORMAT "X(30)" SKIP(1)
            LC_LinkedTo AT  5 FORMAT "X(60)" 
            RIPATH.ActivePath FORMAT "[X]/[ ]" AT 15 "Active"
                "     #Acc:" RIPATH.Nbr_Acc FORMAT "9"
                "           Effective:" RIPATH.Path_Date FORMAT "99/99/9999"
            SPACE(15) RIPATH.UY_Based   FORMAT "[X]/[ ]" "U/Based" 
                "    U/Year:"  RIPATH.Und_Year FORMAT "9999" SKIP(1)
            "R/I PATH  RISK  C A T E G O R Y" AT 8
               "# Risks" AT 64
               "%(Nbr)"
               "   Total Sum @Risk"
               "%(SAR)"
               "   Total  Premiums"
               "%(Prm)"
            "-------------------------------" AT 8
               "-------" AT 64
               "------"
               "   ---------------"
               "------"
               "   ---------------"
               "------"
        WITH FRAME FRAME-SUMHDR DOWN STREAM-IO NO-LABELS NO-BOX WIDTH 230.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ReportLogic MAIN-FRAME 
PROCEDURE ReportLogic :
/*------------------------------------------------------------------------------
  Purpose:
  ------------------------------------------------------------------------------*/
DEF VAR LC_Msg       AS CHAR            NO-UNDO.
DEF VAR LC_SCodes    AS CHAR INIT "IAS" NO-UNDO.
DEF VAR s            AS INT             NO-UNDO.
DEF VAR LC_Status    AS CHAR            NO-UNDO.
DEF VAR LD_FacNbr    AS DEC             NO-UNDO.
DEF VAR LD_FacSAR    AS DEC             NO-UNDO.
DEF VAR LD_FacPrm    AS DEC             NO-UNDO.
DEF VAR LD_QshNbr    AS DEC             NO-UNDO.
DEF VAR LD_QshSAR    AS DEC             NO-UNDO.
DEF VAR LD_QshPrm    AS DEC             NO-UNDO.
DEF VAR LD_SrpNbr    AS DEC             NO-UNDO.
DEF VAR LD_SrpSAR    AS DEC             NO-UNDO.
DEF VAR LD_SrpPrm    AS DEC             NO-UNDO.
DEF VAR LD_SrpNbr2   AS DEC             NO-UNDO.
DEF VAR LD_SrpSAR2   AS DEC             NO-UNDO.
DEF VAR LD_SrpPrm2   AS DEC             NO-UNDO.
DEF VAR LD_FcbNbr    AS DEC             NO-UNDO.
DEF VAR LD_FcbSAR    AS DEC             NO-UNDO.
DEF VAR LD_FcbPrm    AS DEC             NO-UNDO.

OUTPUT STREAM E-STREAM TO VALUE(LC_ErrorFile) PAGED PAGE-SIZE VALUE(LI_PageSize).
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName)  PAGED PAGE-SIZE VALUE(LI_PageSize).

DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_NErrors = 0
          REP-MSG1   = ""
          REP-MSG2   = ""
          LL_Cancelled = no
          Btn_Stop:SENSITIVE = yes.
   RUN ResetProfile.
   RUN SetMessage ("Cleaning Product Files, Please wait...").
   FOR EACH T-BYPROD:
       RUN SetMessage ("Deleting Product: " + T-BYPROD.Product + " Risk: " + T-BYPROD.Risk_ID).
       DELETE T-BYPROD.
   END.
   FOR EACH T-BYCOVR:
       RUN SetMessage ("Deleting Cover: " + T-BYCOVR.Product + " Cover: " + T-BYCOVR.Cover).
       DELETE T-BYCOVR.
   END.
   
   DISPLAY LI_NErrors WITH FRAME MAIN-FRAME.
   DISABLE Btn_Limits Btn_Close Btn_Start CB_Class COBR-BRW MAIN-BRW Btn_Export
           PD_RunDate PL_AllRIPaths PL_AllRisksOnly PL_PrintCovers PL_PathSummary
           PL_PrintProduct PL_ProdAllRisks RIPR-BRW LI_PageSize
      WITH FRAME MAIN-FRAME.

RIPATH-LOOP:
FOR EACH RIPATH WHERE RIPATH.Class_Code >= LC_FromClass
                  AND RIPATH.Class_Code <= LC_ToClass
                  AND RIPATH.Path_Seq   >= LI_FromSeq
                  AND RIPATH.Path_Seq   <= LI_ToSeq NO-LOCK:
    PROCESS EVENTS.
    IF LL_Cancelled THEN DO:
       RUN AssertCancel.
       IF RETURN-VALUE = "CANCEL" THEN LEAVE RIPATH-LOOP.
    END.
    IF NOT RIPATH.UY_Based THEN DO:
       IF YEAR(PD_RunDate) = YEAR(TODAY) THEN DO:
          IF NOT RIPATH.ActivePath THEN NEXT RIPATH-LOOP.
       END.
    END.
    IF PL_AllRIPaths AND
       NOT RIPATH.ActivePath THEN NEXT.

    ASSIGN LC_Class    = RIPATH.Class_Code
           LI_PathSeq  = RIPATH.Path_Seq
           LC_LinkedTo = (IF RIPATH.PathType = "3"
                             THEN ("Child of: " + RIPATH.LinkClass + "-" + STRING(RIPATH.LinkSeq,"999") +
                                   " - " + RIPATH.HeaderName)
                             ELSE (IF RIPATH.PathType = "1" 
                                      THEN "    Type: Standalone"
                                      ELSE "    Type: Header Path"))
           iCur        = INTEGER(RIPATH.Path_Cur)
           Nbr         = 0.
    FIND CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN DO:
       MESSAGE "Could Find R/I Path C/Y:" RIPATH.Path_Cur SKIP(1)
               "R/I Path will Not be Processed!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       NEXT RIPATH-LOOP.
    END.
    ASSIGN LC_PathCur = CURRENCY.Cur_Desc 
           LC_CurCode = CURRENCY.Cur_Short 
           LI_RoundTo = CURRENCY.Nbr_Dec.
    RUN SetMessage ("Selecting Class: " + LC_Class + " Policies, Please wait...").

    MAIN-LOOP:
    FOR EACH PRODRI   FIELDS (Product)
                      WHERE PRODRI.Class_Code = LC_Class NO-LOCK,
        EACH PRODUCT  WHERE PRODUCT.Product = PRODRI.Product NO-LOCK:
        ASSIGN LC_Msg      = RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999") +
                             " " + PRODUCT.Product
               LC_ProdDesc = "   PRODUCT: " + PRODUCT.Product + " - " + CAPS(PRODUCT.Prod_Desc)
               LC_SCodes   = "IAS" + (IF PRODUCT.Category = "M" OR PD_RunDate < TODAY
                                         THEN "X" ELSE "") +
                                     (IF PD_RunDate < TODAY THEN "C" ELSE "").
        RUN SetMessage (LC_Msg).

        DO s = 1 TO LENGTH(LC_SCodes):
           LC_Status = SUBSTR(LC_SCodes,s,1).
           POLCOM-LOOP:
           FOR EACH POLCOM FIELDS (Rec_Type Product Policy_No Pol_SerNo Str_No Policy_Seq Cur_Code 
                                   Und_Yr Expiry Net_Premium Status_Code Status_Date
                                   Next_Premium OldSystem Inception)
                     WHERE POLCOM.Product     = PRODRI.Product
                       AND POLCOM.Rec_Type    = "1"
                       AND POLCOM.Status_Code = LC_Status NO-LOCK:
               PROCESS EVENTS.
               IF LL_Cancelled THEN DO:
                  RUN AssertCancel.
                  IF RETURN-VALUE = "CANCEL" THEN LEAVE RIPATH-LOOP.
               END.
               RUN SetMessage (LC_Msg + "/" + TRIM(STRING(POLCOM.Policy_No)) + 
                               " S[" + LC_Status + "]" +
                               (IF PRODUCT.Category <> "M" 
                                   THEN " R:" + STRING(POLCOM.Next_Premium,"99/99/9999")
                                   ELSE "" ) ).
               IF RIPATH.UY_Based THEN DO:
                  IF POLCOM.Und_Yr <> RIPATH.Und_Year THEN NEXT POLCOM-LOOP.
               END.
               ELSE DO:
                  IF PRODUCT.Category <> "M" AND
                     POLCOM.Expiry <= PD_RunDate      THEN NEXT POLCOM-LOOP.
               END.
               IF PD_RunDate < TODAY THEN DO:
                  IF POLCOM.Status_Code = "X" AND
                     POLCOM.Expiry <= PD_RunDate      THEN NEXT POLCOM-LOOP.
                  IF POLCOM.Status_Code = "C" AND
                     POLCOM.Status_Date <= PD_RunDate THEN NEXT POLCOM-LOOP.
               END.
               ASSIGN iPol = INTEGER(POLCOM.Cur_Code).
               RUN ComputeSAR.
               IF LD_PolSAR = 0 THEN RUN LogError.
               IF POLCOM.Cur_Code <> RIPATH.Path_Cur THEN DO:
                  ASSIGN LD_PolSAR  = ROUND((LD_PolSAR * LD_CYRates[iPol] / LD_CYRates[iCur]) + .49, 0)
                         LD_PolPrem = ROUND(LD_PolPrem * LD_CYRates[iPol] / LD_CYRates[iCur], LI_RoundTo).
               END.
               FIND FIRST CESSION WHERE CESSION.Product    = POLCOM.Product
                                    AND CESSION.Policy_No  = POLCOM.Policy_No
                                    AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                                    AND CESSION.CSerNo     = (POLCOM.Policy_Seq * 100)
                                    AND CESSION.Rec_Sign   = "0"
                                    AND CESSION.Class_Code = RIPATH.Class_Code
                                 /* AND CESSION.Path_Seq   = RIPATH.Path_Seq */
                                    NO-LOCK NO-ERROR.
               IF AVAILABLE CESSION THEN DO:
                  ASSIGN LC_RiskID = CESSION.Risk_ID
                         LD_PolSAR = CESSION.Sum_at_Risk
                         LL_RICess = yes.
                  IF POLCOM.Cur_Code <> RIPATH.Path_Cur THEN
                     ASSIGN LD_PolSAR  = ROUND((LD_PolSAR * LD_CYRates[iPol] / LD_CYRates[iCur]) + .49, 0).
               END.
               ELSE DO:
                  IF NOT LL_ConsiderNoDist THEN NEXT.
                  ASSIGN LC_RiskID = "__"
                         LL_RICess = no.
               END.

               ASSIGN Nbr = Nbr + 1
                      REP-MSG2 = (IF LENGTH(REP-MSG2) > 55 THEN ">" ELSE (REP-MSG2 + ">")).
               DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.

               RUN UpdateProfile.
        
               LC_RiskID = "".
               RUN UpdateProfile.
           END. /* FOR EACH POLCOM... */
        END. /* DO s = 1 ... */
        IF PL_PrintProduct THEN DO:
           RUN SetMessage ("Printing Product: " + PRODUCT.Product).
           RUN PrintProduct.
        END.
    END.

    IF Nbr = 0 THEN NEXT RIPATH-LOOP.

    /* Clean Records Where Risk_ID has 0 Policies */
    RUN SetMessage ("Cleaning Risk ID w/o Policies...").
    LC_DelRisks = "".
    FOR EACH T-PROFILE WHERE T-PROFILE.Class_Code = RIPATH.Class_Code
                         AND T-PROFILE.Path_Seq   = RIPATH.Path_Seq NO-LOCK
        BREAK BY T-PROFILE.Class_Code
              BY T-PROFILE.Path_Seq
              BY T-PROFILE.Risk_ID:
        IF FIRST-OF(T-PROFILE.Risk_ID) THEN DO:
           Nbr = 0.
        END.
        Nbr = Nbr + T-PROFILE.NbrPol.
        IF LAST-OF(T-PROFILE.Risk_ID) THEN DO:
           IF Nbr = 0 THEN LC_DelRisks = LC_DelRisks + "," + T-PROFILE.Risk_ID.
        END.
    END.
    IF LC_DelRisks <> "" THEN DO:
       ASSIGN LC_DelRisks = SUBSTR(LC_DelRisks,2).
       DO i = 1 TO NUM-ENTRIES(LC_DelRisks):
          FOR EACH T-PROFILE WHERE T-PROFILE.Class_Code = RIPATH.Class_Code
                               AND T-PROFILE.Path_Seq   = RIPATH.Path_Seq
                               AND T-PROFILE.Risk_ID    = ENTRY(i,LC_DelRisks):
              DELETE T-PROFILE.
          END.
       END.
    END.
    
    ASSIGN LC_ProdDesc = "   PRODUCT: ( ALL INSURANCE PRODUCTS )".
    RUN SetMessage (LC_Msg + " - Printing ALL Insurance Products...").
    FOR EACH T-PROFILE WHERE T-PROFILE.Class_Code = RIPATH.Class_Code
                         AND T-PROFILE.Path_Seq   = RIPATH.Path_Seq NO-LOCK
        BREAK BY T-PROFILE.Class_Code
              BY T-PROFILE.Path_Seq
              BY T-PROFILE.Risk_ID
              BY T-PROFILE.Sum_at_Risk:
        IF FIRST-OF(T-PROFILE.Risk_ID) THEN DO:
           IF NOT PL_AllRisksOnly OR
              T-PROFILE.Risk_ID = "" THEN
              RUN PrintHeader.
           ASSIGN Nbr = 0
                  LD_Premium = 0
                  LD_SAR = 0
                  LD_FAC = 0
                  LD_QS  = 0
                  LD_SRP = 0
                  LD_SRP2 = 0
                  LD_FCB = 0.
        END.

        ASSIGN  Nbr = Nbr + T-PROFILE.NbrPol
                LD_Premium = LD_Premium + T-PROFILE.TotCessions
                LD_SAR     = LD_SAR     + T-PROFILE.TotSAR
                LD_FAC[1]  = LD_FAC[1]  + T-PROFILE.TotFacult[1]
                LD_FAC[2]  = LD_FAC[2]  + T-PROFILE.TotFacult[2]
                LD_FAC[3]  = LD_FAC[3]  + T-PROFILE.TotFacult[3]
                LD_QS [1]  = LD_QS [1]  + T-PROFILE.TotQShare[1]
                LD_QS [2]  = LD_QS [2]  + T-PROFILE.TotQShare[2]
                LD_QS [3]  = LD_QS [3]  + T-PROFILE.TotQShare[3]
                LD_SRP[1]  = LD_SRP[1]  + (T-PROFILE.TotSurplus[1])
                LD_SRP[2]  = LD_SRP[2]  + (T-PROFILE.TotSurplus[2])
                LD_SRP[3]  = LD_SRP[3]  + (T-PROFILE.TotSurplus[3])
                LD_SRP2[1]  = LD_SRP2[1]  + (T-PROFILE.TotSurplus2[1])
                LD_SRP2[2]  = LD_SRP2[2]  + (T-PROFILE.TotSurplus2[2])
                LD_SRP2[3]  = LD_SRP2[3]  + (T-PROFILE.TotSurplus2[3])
                LD_FCB[1]  = LD_FCB[1]  + (T-PROFILE.TotFacOb[1])
                LD_FCB[2]  = LD_FCB[2]  + (T-PROFILE.TotFacOb[2])
                LD_FCB[3]  = LD_FCB[3]  + (T-PROFILE.TotFacOb[3])
                LD_AvgSAR  = ROUND((T-PROFILE.TotSAR / T-PROFILE.NbrPol) + .49, 0)
                LD_AvgPrm  = ROUND((T-PROFILE.TotCessions / T-PROFILE.NbrPol) + .49, 0)
                LD_AvgRate = ROUND(LD_AvgPrm * 1000 / LD_AvgSAR, 4)
                LD_FacNbr  = ROUND(T-PROFILE.TotFacult[1]   * 100 / T-PROFILE.NbrPol, 2)
                LD_FacSAR  = ROUND(T-PROFILE.TotFacult[2]   * 100 / T-PROFILE.TotSAR, 2)
                LD_FacPrm  = ROUND(T-PROFILE.TotFacult[3]   * 100 / T-PROFILE.TotCessions, 2)
                LD_QshNbr  = ROUND(T-PROFILE.TotQShare[1]   * 100 / T-PROFILE.NbrPol, 2)
                LD_QshSAR  = ROUND(T-PROFILE.TotQShare[2]   * 100 / T-PROFILE.TotSAR, 2)
                LD_QshPrm  = ROUND(T-PROFILE.TotQShare[3]   * 100 / T-PROFILE.TotCessions, 2)
                LD_SrpNbr  = ROUND((T-PROFILE.TotSurplus[1])  * 100 / T-PROFILE.NbrPol, 2)
                LD_SrpSAR  = ROUND((T-PROFILE.TotSurplus[2])  * 100 / T-PROFILE.TotSAR, 2)
                LD_SrpPrm  = ROUND((T-PROFILE.TotSurplus[3])  * 100 / T-PROFILE.TotCessions, 2)
                LD_SrpNbr2 = ROUND((T-PROFILE.TotSurplus2[1])  * 100 / T-PROFILE.NbrPol, 2)
                LD_SrpSAR2 = ROUND((T-PROFILE.TotSurplus2[2])  * 100 / T-PROFILE.TotSAR, 2)
                LD_SrpPrm2 = ROUND((T-PROFILE.TotSurplus2[3])  * 100 / T-PROFILE.TotCessions, 2)
                LD_FcbNbr  = ROUND((T-PROFILE.TotFacOb[1])  * 100 / T-PROFILE.NbrPol, 2)
                LD_FcbSAR  = ROUND((T-PROFILE.TotFacOb[2])  * 100 / T-PROFILE.TotSAR, 2)
                LD_FcbPrm  = ROUND((T-PROFILE.TotFacOb[3])  * 100 / T-PROFILE.TotCessions, 2).
        IF NOT PL_AllRisksOnly OR
           T-PROFILE.Risk_ID = "" THEN DO:
           IF LINE-COUNTER(R-STREAM) > LI_PageSize - 5 THEN
              RUN PrintHeader.
           DISPLAY STREAM R-STREAM
                   T-PROFILE.Sum_at_Risk  AT 3 COLUMN-LABEL "Sum @ Risk!Less than or =" 
                   T-PROFILE.NbrPol        WHEN T-PROFILE.NbrPol > 0
                   T-PROFILE.TotCessions   WHEN T-PROFILE.NbrPol > 0
                   T-PROFILE.TotSAR        WHEN T-PROFILE.NbrPol > 0
                   LD_AvgSAR  COLUMN-LABEL "Average!Sum @ Risk" FORMAT ">>>,>>>,>>>,>>9"
                                           WHEN T-PROFILE.NbrPol > 0
                   LD_AvgPrm  COLUMN-LABEL "Average!Premium"    FORMAT ">>>,>>>,>>>,>>9"
                                           WHEN T-PROFILE.NbrPol > 0
                   LD_AvgRate COLUMN-LABEL "Average!Rate/mil"   FORMAT ">>>>,>>9.999"
                                           WHEN T-PROFILE.NbrPol > 0
                   LD_FacNbr   COLUMN-LABEL "Facult!%(Nbr)"  FORMAT ">>9.99" WHEN LD_FacNbr > 0
                   LD_FacSAR   COLUMN-LABEL "Facult!%(SAR)"  FORMAT ">>9.99" WHEN LD_FacNbr > 0
                   LD_FacPrm   COLUMN-LABEL "Facult!%(Prm)"  FORMAT ">>9.99" WHEN LD_FacNbr > 0
                   LD_QshSAR   COLUMN-LABEL "Q/Shar!%(SAR)"  FORMAT ">>9.99" WHEN LD_QshNbr > 0
                   LD_QshPrm   COLUMN-LABEL "Q/Shar!%(Prm)"  FORMAT ">>9.99" WHEN LD_QshNbr > 0
                   LD_SrpNbr   COLUMN-LABEL "Srplus!%(Nbr)"  FORMAT ">>9.99" WHEN LD_SrpNbr > 0
                   LD_SrpSAR   COLUMN-LABEL "Srplus!%(SAR)"  FORMAT ">>9.99" WHEN LD_SrpNbr > 0
                   LD_SrpPrm   COLUMN-LABEL "Srplus!%(Prm)"  FORMAT ">>9.99" WHEN LD_SrpNbr > 0
                   LD_SrpNbr2  COLUMN-LABEL "Srplus2!%(Nbr)"  FORMAT ">>9.99" WHEN LD_SrpNbr2 > 0
                   LD_SrpSAR2  COLUMN-LABEL "Srplus2!%(SAR)"  FORMAT ">>9.99" WHEN LD_SrpNbr2 > 0
                   LD_SrpPrm2  COLUMN-LABEL "Srplus2!%(Prm)"  FORMAT ">>9.99" WHEN LD_SrpNbr2 > 0
                   LD_FcbNbr   COLUMN-LABEL "FacOb!%(Nbr)"  FORMAT ">>9.99" WHEN LD_FcbNbr > 0
                   LD_FcbSAR   COLUMN-LABEL "FacOb!%(SAR)"  FORMAT ">>9.99" WHEN LD_FcbNbr > 0
                   LD_FcbPrm   COLUMN-LABEL "FacOb!%(Prm)"  FORMAT ">>9.99" WHEN LD_FcbNbr > 0
             WITH FRAME FRAME-DET DOWN STREAM-IO NO-BOX WIDTH 250.
        END.
        IF LAST-OF(T-PROFILE.Risk_ID) THEN DO:
           IF NOT PL_AllRisksOnly OR
              T-PROFILE.Risk_ID = "" THEN DO:
              RUN PrintFooter.
           END.
        END.
    END.
    
    IF PL_PrintCovers THEN DO:
       RUN SetMessage (LC_Msg + " - Printing Insurance Covers...").
       RUN PrintCovers.
    END.
    IF PL_PathSummary THEN DO:
       RUN PrintPathSummary.
    END.
END.

OUTPUT STREAM R-STREAM CLOSE.
OUTPUT STREAM E-STREAM CLOSE.
ENABLE Btn_Limits Btn_Close Btn_Start CB_Class 
       COBR-BRW MAIN-BRW RIPR-BRW
       Btn_Export      WHEN NOT LL_Cancelled
       PD_RunDate 
       PL_AllRIPaths 
       PL_PathSummary
       PL_AllRisksOnly 
       PL_PrintCovers 
       PL_PrintProduct 
       PL_ProdAllRisks WHEN PL_PrintProduct
       LI_PageSize
  WITH FRAME MAIN-FRAME.
HIDE REP-MSG2 IN FRAME MAIN-FRAME.
IF LL_Cancelled THEN
   RUN SetMessage ("Process was Cancelled!").
ELSE DO:
   RUN SetMessage ("Reading Report File, Please wait...").
   RUN util\ViewFilD.w (LC_FileName).
   RUN SetMessage ("Done.").
END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetProfile MAIN-FRAME 
PROCEDURE ResetProfile :
/*------------------------------------------------------------------------------
  Purpose: 
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN SetMessage ("Deleting Profiles, Please Wait...").
   FOR EACH T-PROFILE:
       DELETE T-PROFILE.
   END.
   RUN SetMessage ("Creating Profiles, Please Wait...").
   FOR EACH RIPATH WHERE RIPATH.Class_Code >= LC_FromClass
                     AND RIPATH.Class_Code <= LC_ToClass
                     AND RIPATH.Path_Seq   >= LI_FromSeq
                     AND RIPATH.Path_Seq   <= LI_ToSeq 
                     AND (RIPATH.ActivePath = yes OR
                          RIPATH.UY_Based   = yes) NO-LOCK,
       EACH T-LIMITS WHERE T-LIMITS.Class_Code = RIPATH.Class_Code NO-LOCK:
       DO i = 1 TO NUM-ENTRIES(T-LIMITS.SARList):
          CREATE T-PROFILE.
          ASSIGN T-PROFILE.Class_Code  = RIPATH.Class_Code
                 T-PROFILE.Path_Seq    = RIPATH.Path_Seq
                 T-PROFILE.Risk_ID     = ""
                 T-PROFILE.Sum_at_Risk = DECIMAL(ENTRY(i,T-LIMITS.SARList)).
       END.
       FOR EACH RIPTHRSK OF RIPATH NO-LOCK:
           RUN SetMessage ("Creating Profile: " + 
                            RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999") +
                            " Risk: " + RIPTHRSK.Risk_ID).
           DO i = 1 TO NUM-ENTRIES(T-LIMITS.SARList):
              CREATE T-PROFILE.
              ASSIGN T-PROFILE.Class_Code  = RIPATH.Class_Code
                     T-PROFILE.Path_Seq    = RIPATH.Path_Seq
                     T-PROFILE.Risk_ID     = RIPTHRSK.Risk_ID
                     T-PROFILE.Sum_at_Risk = DECIMAL(ENTRY(i,T-LIMITS.SARList)).
           END.
       END.
       DO i = 1 TO NUM-ENTRIES(T-LIMITS.SARList):
          CREATE T-PROFILE.
          ASSIGN T-PROFILE.Class_Code  = RIPATH.Class_Code
                 T-PROFILE.Path_Seq    = RIPATH.Path_Seq
                 T-PROFILE.Risk_ID     = "__"
                 T-PROFILE.Sum_at_Risk = DECIMAL(ENTRY(i,T-LIMITS.SARList)).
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
   FIND FIRST CODES WHERE CODES.Tbl_Name = "_CPROFILE-LIMITS" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      IF SEARCH("CPROFILE.d") <> ? THEN DO:
            INPUT FROM VALUE("CPROFILE.d").
            REPEAT:
                CREATE T-LIMITS.
                IMPORT T-LIMITS.
                ASSIGN T-LIMITS.SARList = T-LIMITS.SARList + ",999999999999".
            END.
            INPUT CLOSE.
            FIND FIRST T-LIMITS NO-ERROR.
            DELETE T-LIMITS.
            FOR EACH T-LIMITS:
                CREATE CODES.
                ASSIGN CODES.Tbl_Name = "_CPROFILE-LIMITS"
                       CODES.Code     = T-LIMITS.Class_Code
                       CODES.Eng_Full = T-LIMITS.Class_Code
                       CODES.Frn_Full = T-LIMITS.SARList.
            END.
      END.
   END.
   ELSE DO:
      FOR EACH CODES WHERE CODES.Tbl_Name = "_CPROFILE-LIMITS" NO-LOCK:
          CREATE T-LIMITS.
          ASSIGN T-LIMITS.Class_Code = CODES.Code
                 T-LIMITS.SARList    = CODES.Frn_Full.
      END.
   END.

   /* If No Brackets are defined for a Class then Create a Default one */
   FOR EACH RIPATH WHERE RIPATH.ActivePath = yes 
                      OR RIPATH.UY_Based   = yes NO-LOCK:
       FIND T-LIMITS WHERE T-LIMITS.Class_Code = RIPATH.Class_Code NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-LIMITS THEN DO:
          CREATE T-LIMITS.
          ASSIGN T-LIMITS.Class_Code = RIPATH.Class_Code
                 T-LIMITS.SARList    = 
                   "10000,20000,30000,40000,50000,75000,100000,150000,200000,300000,400000,500000,1000000,999999999999".
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetLimits MAIN-FRAME 
PROCEDURE SetLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Work = no.
   MESSAGE "Sure you want to Update the Limits?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTON YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   LC_Program = GetProgram("insur\re\ProfLim.w", GL_Develop).
   RUN VALUE(LC_Program) (LC_SelClass).
   RUN SetMessage ("Updating Profile Limits, Please Wait...").
   FOR EACH T-LIMITS:
       DELETE T-LIMITS.
   END.
   RUN SetFrame.
   RUN ResetProfile.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMessage MAIN-FRAME 
PROCEDURE SetMessage :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cMsg    AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN REP-MSG1 = cMsg.
   DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetQuery MAIN-FRAME 
PROCEDURE SetQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetScope MAIN-FRAME 
PROCEDURE SetScope :
/*------------------------------------------------------------------------------
  Purpose: 
  ------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LI_FromSeq      = 0
          LI_ToSeq        = 999
          LC_FromClass    = ""
          LC_ToClass      = "___".
   IF LC_SelClass <> "" THEN DO:
      ASSIGN LC_FromClass = LC_SelClass
             LC_ToClass   = LC_SelClass.
      IF NOT PL_AllRIPaths THEN
         ASSIGN LI_FromSeq = LI_RIPSeq
                LI_ToSeq   = LI_RIPSeq.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateCover MAIN-FRAME 
PROCEDURE UpdateCover :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF VAR k        AS INT   NO-UNDO.
DEF VAR cPrem    AS DEC   NO-UNDO.
DEF VAR cSAR     AS DEC   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND FIRST T-BYCOVR WHERE T-BYCOVR.Product = POLCOM.Product
                         AND T-BYCOVR.Cover   = POLATM.Cover NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-BYCOVR THEN DO:
      RUN SetMessage ("Creating Cover: " + POLATM.Cover + "/" + POLCOM.Product + " Limits...").
      FIND T-LIMITS WHERE T-LIMITS.Class_Code = RIPATH.Class_Code NO-LOCK NO-ERROR.
      DO k = 1 TO NUM-ENTRIES(T-LIMITS.SARList):
         CREATE T-BYCOVR.
         ASSIGN T-BYCOVR.Product     = POLCOM.Product
                T-BYCOVR.Cover       = POLATM.Cover
                T-BYCOVR.Sum_at_Risk = DECIMAL(ENTRY(k,T-LIMITS.SARList)).
      END.
   END.
   ASSIGN cPrem = POLATM.AnnCvrPrem
          cSAR  = POLATM.SI_Amt.
   IF iPol <> iCur THEN
      ASSIGN cSAR  = ROUND((cSAR * LD_CYRates[iPol] / LD_CYRates[iCur]) + .49, 0).
             cPrem = ROUND(cPrem * LD_CYRates[iPol] / LD_CYRates[iCur], LI_RoundTo).
   FIND FIRST T-BYCOVR WHERE T-BYCOVR.Product     = POLCOM.Product
                         AND T-BYCOVR.Cover       = POLATM.Cover
                         AND T-BYCOVR.Sum_at_Risk > cSAR NO-ERROR.
   IF AVAILABLE T-BYCOVR THEN DO:
      ASSIGN T-BYCOVR.NbrPol      = T-BYCOVR.NbrPol      + 1
             T-BYCOVR.TotCessions = T-BYCOVR.TotCessions + cPrem
             T-BYCOVR.TotSAR      = T-BYCOVR.TotSAR      + cSAR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateProduct MAIN-FRAME 
PROCEDURE UpdateProduct :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF VAR k   AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND FIRST T-BYPROD WHERE T-BYPROD.Product = POLCOM.Product
                         AND T-BYPROD.Risk_ID = "" NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-BYPROD THEN DO:
      RUN SetMessage ("Creating Product: " + POLCOM.Product + " Limits...").
      FIND T-LIMITS WHERE T-LIMITS.Class_Code = RIPATH.Class_Code NO-LOCK NO-ERROR.
      DO k = 1 TO NUM-ENTRIES(T-LIMITS.SARList):
         CREATE T-BYPROD.
         ASSIGN T-BYPROD.Product     = POLCOM.Product
                T-BYPROD.Risk_ID     = ""
                T-BYPROD.Sum_at_Risk = DECIMAL(ENTRY(k,T-LIMITS.SARList)).
      END.
      FOR EACH RIPTHRSK OF RIPATH NO-LOCK:
          DO k = 1 TO NUM-ENTRIES(T-LIMITS.SARList):
             CREATE T-BYPROD.
             ASSIGN T-BYPROD.Product     = POLCOM.Product
                    T-BYPROD.Risk_ID     = RIPTHRSK.Risk_ID
                    T-BYPROD.Sum_at_Risk = DECIMAL(ENTRY(k,T-LIMITS.SARList)).
          END.
      END.
      DO k = 1 TO NUM-ENTRIES(T-LIMITS.SARList):
         CREATE T-BYPROD.
         ASSIGN T-BYPROD.Product     = POLCOM.Product
                T-BYPROD.Risk_ID     = "__"
                T-BYPROD.Sum_at_Risk = DECIMAL(ENTRY(k,T-LIMITS.SARList)).
      END.
   END.
   FIND FIRST T-BYPROD WHERE T-BYPROD.Product     = POLCOM.Product
                         AND T-BYPROD.Risk_ID     = LC_RiskID
                         AND T-BYPROD.Sum_at_Risk > LD_PolSAR NO-ERROR.
   IF AVAILABLE T-BYPROD THEN DO:
      ASSIGN T-BYPROD.NbrPol      = T-BYPROD.NbrPol      + 1
             T-BYPROD.TotCessions = T-BYPROD.TotCessions + LD_PolPrem
             T-BYPROD.TotSAR      = T-BYPROD.TotSAR      + LD_PolSAR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateProfile MAIN-FRAME 
PROCEDURE UpdateProfile :
/*------------------------------------------------------------------------------
  Purpose:     
  ------------------------------------------------------------------------------*/
DEF VAR LD_TotPct       AS DEC   NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND FIRST T-PROFILE WHERE T-PROFILE.Class_Code = RIPATH.Class_Code
                          AND T-PROFILE.Path_Seq   = RIPATH.Path_Seq
                          AND T-PROFILE.Risk_ID    = LC_RiskID
                          AND T-PROFILE.Sum_at_Risk > LD_PolSAR NO-ERROR.
   IF AVAILABLE T-PROFILE THEN DO:
      ASSIGN T-PROFILE.NbrPol      = T-PROFILE.NbrPol      + 1
             T-PROFILE.TotCessions = T-PROFILE.TotCessions + LD_PolPrem
             T-PROFILE.TotSAR      = T-PROFILE.TotSAR      + LD_PolSAR.
      IF LL_RICess THEN DO:
         IF CESSION.FacPct > 0 THEN 
            ASSIGN T-PROFILE.TotFacult[1] = T-PROFILE.TotFacult[1] + 1
                   T-PROFILE.TotFacult[2] = T-PROFILE.TotFacult[2] + 
                                            ROUND(LD_PolSAR  * CESSION.FacPct / 100, 0)
                   T-PROFILE.TotFacult[3] = T-PROFILE.TotFacult[3] + 
                                            ROUND(LD_PolPrem * CESSION.FacPct / 100, 2).

         IF CESSION.QsPct > 0 THEN 
            ASSIGN T-PROFILE.TotQShare[1] = T-PROFILE.TotQShare[1] + 1
                   T-PROFILE.TotQShare[2] = T-PROFILE.TotQShare[2] + 
                                            ROUND(LD_PolSAR  * CESSION.QsPct / 100, 0)
                   T-PROFILE.TotQShare[3] = T-PROFILE.TotQShare[3] + 
                                            ROUND(LD_PolPrem * CESSION.QsPct / 100, 2).

         ASSIGN LD_TotPct = (CESSION.SnSAR[1] ) * 100 / CESSION.Sum_at_Risk.
         IF LD_TotPct > 0 THEN 
            ASSIGN T-PROFILE.TotSurplus[1] = T-PROFILE.TotSurplus[1] + 1
                   T-PROFILE.TotSurplus[2] = T-PROFILE.TotSurplus[2] + 
                                             ROUND(LD_PolSAR  * LD_TotPct / 100, 0)
                   T-PROFILE.TotSurplus[3] = T-PROFILE.TotSurplus[3] + 
                                              ROUND(LD_PolPrem * LD_TotPct / 100, 2).
         ASSIGN LD_TotPct = (CESSION.SnSAR[2] ) * 100 / CESSION.Sum_at_Risk.
         IF LD_TotPct > 0 THEN 
            ASSIGN T-PROFILE.TotSurplus2[1] = T-PROFILE.TotSurplus2[1] + 1
                   T-PROFILE.TotSurplus2[2] = T-PROFILE.TotSurplus2[2] + 
                                             ROUND(LD_PolSAR  * LD_TotPct / 100, 0)
                   T-PROFILE.TotSurplus2[3] = T-PROFILE.TotSurplus2[3] + 
                                              ROUND(LD_PolPrem * LD_TotPct / 100, 2).

         ASSIGN LD_TotPct = (CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]) * 100 / CESSION.Sum_at_Risk.
         IF LD_TotPct > 0 THEN 
            ASSIGN T-PROFILE.TotFacOb[1]  = T-PROFILE.TotFacOb[1] + 1
                   T-PROFILE.TotFacOb[2]  = T-PROFILE.TotFacOb[2] + 
                                            ROUND(LD_PolSAR  * LD_TotPct / 100, 0)
                   T-PROFILE.TotFacOb[3]  = T-PROFILE.TotFacOb[3] + 
                                            ROUND(LD_PolPrem * LD_TotPct / 100, 2).
      END.
   END.
   ELSE DO:
      RUN LogError.
      Err = Err + 1.
   END.
   RUN UpdateProduct.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

