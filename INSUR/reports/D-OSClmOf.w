&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\reports\D-OSClaim.w
  Description: O/S Claims Bordereaux by Product
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ENDIF
/* Local Variable Definitions ---                                       */
DEF VAR LC_Program      AS CHAR  NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LL_2UWMember    AS LOG   NO-UNDO.
DEF VAR LL_3UWMember    AS LOG   NO-UNDO.
DEF VAR LL_CanDoIt      AS LOG   NO-UNDO.
DEF VAR LC_FromProduct  AS CHAR  NO-UNDO.
DEF VAR LC_ToProduct    AS CHAR  NO-UNDO.
DEF VAR LC_FileName     AS CHAR  NO-UNDO.

DEF VAR LI_FromPH       AS INT   NO-UNDO.
DEF VAR LI_ToPH         AS INT   NO-UNDO.
DEF VAR LI_FromPayer    AS INT   NO-UNDO.
DEF VAR LI_ToPayer      AS INT   NO-UNDO.

DEF VAR LD_CYRate      AS DEC   EXTENT 99 NO-UNDO.
DEF VAR LD_CCRate      AS DEC   EXTENT 99 NO-UNDO.
DEF VAR LC_CYCode      AS CHAR  EXTENT 99 NO-UNDO.
DEF VAR i              AS INT             NO-UNDO.
DEF VAR LD_Work        AS DEC             NO-UNDO.
DEF VAR iCCur          AS INT             NO-UNDO.
DEF VAR cCCur          AS CHAR            NO-UNDO.
DEF VAR iCCRound       AS INT             NO-UNDO.
DEF VAR iLCRound       AS INT             NO-UNDO.
DEF VAR LI_Page        AS INT             NO-UNDO.
DEF VAR LC_Work        AS CHAR            NO-UNDO.

DEF VAR LC_ProdDesc    AS CHAR            NO-UNDO.
DEF VAR LC_Ceding      AS CHAR            NO-UNDO.
DEF VAR LC_Insured     AS CHAR            NO-UNDO.
DEF VAR LI_InsPIN      AS INT             NO-UNDO.

DEF VAR LD_ClmEval     AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_FeeEval     AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_RcvEval     AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_ClmPaid     AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_FeePaid     AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_RcvPaid     AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_ClmOS       AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_FeeOS       AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_RcvOS       AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_OSAmount    AS DEC   EXTENT  3 NO-UNDO.

DEF VAR iDirect        AS INT             NO-UNDO.
DEF VAR LD_DClmEval    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DFeeEval    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DRcvEval    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DClmPaid    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DFeePaid    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DRcvPaid    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DClmOS      AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DFeeOS      AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DRcvOS      AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_DOSAmount   AS DEC   EXTENT  3 NO-UNDO.

DEF VAR iAccepted      AS INT             NO-UNDO.
DEF VAR LD_AClmEval    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_AFeeEval    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_ARcvEval    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_AClmPaid    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_AFeePaid    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_ARcvPaid    AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_AClmOS      AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_AFeeOS      AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_ARcvOS      AS DEC   EXTENT  3 NO-UNDO.
DEF VAR LD_AOSAmount   AS DEC   EXTENT  3 NO-UNDO.

DEF VAR LC_TrnList      AS CHAR NO-UNDO.
DEF VAR LC_TrnHdr       AS CHAR NO-UNDO.
DEF VAR LC_UnpStatus    AS CHAR NO-UNDO.
DEF VAR LL_UnpaidTrn    AS LOG  NO-UNDO.
DEF VAR LC_UnpaidKey    AS CHAR NO-UNDO.
DEF VAR LI_ClaimSerial  AS INT  NO-UNDO.
DEF VAR LI_UnpaidSerial AS INT  NO-UNDO.
DEF VAR LD_AsAtDate     AS DATE NO-UNDO.

DEF VAR LL_NoRI         AS LOG  NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.
DEF VAR LC_ExcelFile    AS CHAR NO-UNDO.

DEF TEMP-TABLE T-OSCLAIM NO-UNDO
    FIELD Acc_Dest    LIKE ACCDEST.Acc_Dest
    FIELD Product     LIKE PRODUCT.Product
    FIELD Src_of_Bus  LIKE POLCOM.Src_of_Bus
    FIELD NbrClaims AS INT FORMAT ">>>,>>>" LABEL "#Claims"
    FIELD ClmEval  AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Claim Evaluation"
    FIELD FeeEval  AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Fees Evaluation"
    FIELD RcvEval  AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Recovery Evaluation"
    FIELD ClmPaid  AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Claim Payments"
    FIELD FeePaid  AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Fees Payments"
    FIELD RcvPaid  AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Recovered Amounts"
    FIELD ClmOS    AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "O/S Claim Amount"
    FIELD FeeOS    AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "O/S Fees Amount"
    FIELD RcvOS    AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "O/S Recovery"
    FIELD TotalOS  AS DEC FORMAT "->>>,>>>,>>>,>>9.99<" EXTENT 2 LABEL "Total O/S Amount"
    INDEX T-OSCLAIM   Acc_Dest Product Src_of_Bus.

FORM HEADER
     CAPS(GC_CoName)                AT   1   FORMAT "X(40)"
       "Date:"                      AT 151
     STRING(TODAY,"99/99/9999")     TO 166   FORMAT "X(10)"     SKIP(1)
     "OUTSTANDING CLAIMS BORDERAUX AS AT" AT 71 
        STRING(LD_AsAtDate,"99/99/9999") FORMAT "X(10)"
      "Page:"                       AT 151
      STRING(LI_Page,">>,>>9")      TO 166 FORMAT "X(6)" SKIP
     "Journal:" AT 71 
        CAPS(LC_ProdDesc) FORMAT "X(70)" SKIP(1)
   WITH FRAME Hdr-Frame PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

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
&Scoped-define INTERNAL-TABLES JOURNAL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW JOURNAL.Sub_Journal JOURNAL.Descr 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH JOURNAL NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH JOURNAL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW JOURNAL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW JOURNAL


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_OK MAIN-BRW LL_PrintAll LC_Print ~
LD_ToDate LL_PrintDetails LC_PINType LI_PageSize 
&Scoped-Define DISPLAYED-OBJECTS LL_PrintAll LC_Print LD_ToDate ~
LL_PrintDetails LC_PINType LI_PageSize 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 LI_PageSize 
&Scoped-define List-3 LI_PageSize 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "OK" 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.38 TOOLTIP "Generate Report"
     BGCOLOR 8 .

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "as at" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LI_PHolder AS INTEGER FORMAT ">>>>>>>9":U INITIAL 0 
     LABEL "P/H PIN" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 12.4 BY 1.05 TOOLTIP "Enter P/H PIN (if not ALL)"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Printing" 
     VIEW-AS FILL-IN 
     SIZE 63 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN 
     SIZE 63 BY 1
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_PINType AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "P/Holder", "1",
"Payer PIN", "2"
     SIZE 14 BY 1.62
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Print AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&O/S Claims", "1",
"O/S Recover&ies", "4",
"&Declared", "3",
"&Transactions", "2"
     SIZE 25 BY 4.91 TOOLTIP "Select what to Print"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_TrnCode AS CHARACTER INITIAL "X" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "All Tra&nsactions", "A",
"&Evaluations", "1",
"All w/o E&valuations", "X",
"All &Payments", "P",
"All &Fees", "F",
"E&xpert Fees", "2",
"&Legal Fees", "3",
"&Settlements", "4",
"&Recoveries", "5"
     SIZE 29.2 BY 9.29 TOOLTIP "Select Transactions"
     FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE LI_PageSize AS INTEGER INITIAL 88 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "La&zer Page", 66,
"Lineflow Pa&ge", 88
     SIZE 18 BY 1.91 TOOLTIP "Print on?"
     FGCOLOR 3 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 61.2 BY 15.29.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.6 BY 2.57.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.6 BY 2.81.

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 22.6 BY 5.48.

DEFINE RECTANGLE RECT-TRN
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.6 BY 10.62.

DEFINE VARIABLE LL_ExportExcel AS LOGICAL INITIAL no 
     LABEL "Send to Excel" 
     VIEW-AS TOGGLE-BOX
     SIZE 18 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintAll AS LOGICAL INITIAL no 
     LABEL "Print &All Journals" 
     VIEW-AS TOGGLE-BOX
     SIZE 27.4 BY .91 TOOLTIP "Activate to Print All Claims Journals"
     FGCOLOR 0 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_PrintDetails AS LOGICAL INITIAL yes 
     LABEL "&with Details" 
     VIEW-AS TOGGLE-BOX
     SIZE 19.6 BY .81 TOOLTIP "Print with Details?"
     FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE LL_UnpaidOnly AS LOGICAL INITIAL no 
     LABEL "&Unpaid Only" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.4 BY .81
     FGCOLOR 1 FONT 23 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      JOURNAL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      JOURNAL.Sub_Journal FORMAT "  XX":U
      JOURNAL.Descr COLUMN-LABEL "Claim Journal Description" FORMAT "X(61)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 71.8 BY 13.86
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Print AT ROW 1 COL 124.2
     Btn_OK AT ROW 1 COL 129.8
     MAIN-BRW AT ROW 1.05 COL 1.4
     LL_PrintAll AT ROW 1.19 COL 74.4
     LC_Print AT ROW 2.81 COL 76 NO-LABEL
     LD_FromDate AT ROW 3.52 COL 117.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 4.62 COL 117.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LL_PrintDetails AT ROW 7.62 COL 113.2
     LC_TrnCode AT ROW 8 COL 79.6 NO-LABEL
     LL_UnpaidOnly AT ROW 8.62 COL 113.2
     LL_ExportExcel AT ROW 9.67 COL 113.2
     LC_PINType AT ROW 10.57 COL 117.2 NO-LABEL
     LI_PHolder AT ROW 12.81 COL 119.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LI_PageSize AT ROW 15.43 COL 113.2 NO-LABEL
     REP-MSG1 AT ROW 15.67 COL 8.2 COLON-ALIGNED
     REP-MSG2 AT ROW 16.86 COL 8.2 COLON-ALIGNED
     RECT-TRN AT ROW 7 COL 75
     RECT-18 AT ROW 15.05 COL 111.8
     RECT-20 AT ROW 7 COL 111.8
     RECT-16 AT ROW 2.57 COL 74.2
     RECT-19 AT ROW 3 COL 111.8
     " Print" VIEW-AS TEXT
          SIZE 5.6 BY .62 AT ROW 2.19 COL 75.4
          FGCOLOR 0 
     " Period" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 2.76 COL 112.6
     " Options" VIEW-AS TEXT
          SIZE 8.8 BY .62 AT ROW 6.71 COL 112.6
     " Paper" VIEW-AS TEXT
          SIZE 7.2 BY .62 AT ROW 14.71 COL 112.6
     SPACE(16.19) SKIP(2.71)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Printing Claims Bordereaux by Claim Journal".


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
/* BROWSE-TAB MAIN-BRW Btn_OK MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET LC_TrnCode IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_TrnCode:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LD_FromDate IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LD_FromDate:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RADIO-SET LI_PageSize IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN LI_PHolder IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LI_PHolder:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_ExportExcel IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_ExportExcel:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_UnpaidOnly IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_UnpaidOnly:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-16 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-TRN IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       RECT-TRN:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.JOURNAL"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.JOURNAL.Sub_Journal
"JOURNAL.Sub_Journal" ? "  XX" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.JOURNAL.Descr
"JOURNAL.Descr" "Claim Journal Description" "X(61)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Printing Claims Bordereaux by Claim Journal */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Printing Claims Bordereaux by Claim Journal */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN Validate.
   IF RETURN-VALUE = "" AND
      NOT LL_ExportExcel THEN DO:
      RUN util\ViewFilD.w (LC_FileName).
      APPLY "ENTRY" TO MAIN-BRW.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PINType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PINType MAIN-FRAME
ON VALUE-CHANGED OF LC_PINType IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_PINType.
   IF LC_PINType = "1" THEN DO:
      ASSIGN LI_PHolder:LABEL = "P/H PIN".
   END.
   ELSE DO:
      ASSIGN LI_PHolder:LABEL = "Payer".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Print MAIN-FRAME
ON VALUE-CHANGED OF LC_Print IN FRAME MAIN-FRAME
DO:
   ASSIGN LC_Print.
   IF LC_Print = "1" OR
      LC_Print = "4" THEN DO:
      HIDE LC_TrnCode LI_PHolder LC_PINType RECT-TRN LD_FromDate LL_ExportExcel LL_UnpaidOnly IN FRAME MAIN-FRAME.
      IF LC_Print = "4" THEN DO:
         HIDE LD_ToDate IN FRAME MAIN-FRAME.
      END.
      ELSE DO:
         ASSIGN LD_ToDate:LABEL = "as at".
         ASSIGN LI_FromPayer = 0 LI_ToPayer = 99999999.
         DISPLAY LD_ToDate WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      ASSIGN LI_FromPayer = 0 LI_ToPayer = 99999999.
      IF LC_Print = "2" THEN DO:
         ASSIGN LL_PrintDetails = yes.
         DISPLAY LL_PrintDetails LL_ExportExcel LC_TrnCode RECT-TRN WITH FRAME MAIN-FRAME.
         ENABLE  LL_ExportExcel LC_TrnCode WITH FRAME MAIN-FRAME.
         APPLY "VALUE-CHANGED" TO LC_TrnCode.
         IF LL_ExportExcel THEN DO:
            DISPLAY LI_PHolder LC_PINType WITH FRAME MAIN-FRAME.
            ENABLE  LI_PHolder LC_PINType WITH FRAME MAIN-FRAME.
         END.
      END.
      ELSE DO:
         HIDE LC_TrnCode LI_PHolder LC_PINType RECT-TRN LL_ExportExcel LL_UnpaidOnly IN FRAME MAIN-FRAME.
      END.
      ASSIGN LD_ToDate:LABEL = "To".
      DISPLAY LD_FromDate LD_ToDate WITH FRAME MAIN-FRAME.
      ENABLE  LD_FromDate LD_ToDate WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_TrnCode
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_TrnCode MAIN-FRAME
ON VALUE-CHANGED OF LC_TrnCode IN FRAME MAIN-FRAME
DO:
  ASSIGN LC_TrnCode.
  IF LC_TrnCode < "6" THEN DO:
     ASSIGN LC_TrnList = LC_TrnCode
            LC_TrnHdr  = ENTRY(INTEGER(LC_TrnCode), "Evaluations,Expert Fees,Legal Fees,Settlements,Recoveries").
  END.
  ELSE DO:
     CASE LC_TrnCode:
          WHEN "A" THEN ASSIGN LC_TrnList = "1,2,3,4,5"
                               LC_TrnHdr  = "All Transactions".
          WHEN "F" THEN ASSIGN LC_TrnList = "2,3"
                               LC_TrnHdr  = "Expert & Legal Fees".
          WHEN "P" THEN ASSIGN LC_TrnList = "2,3,4"
                               LC_TrnHdr  = "All Payments".
          WHEN "X" THEN ASSIGN LC_TrnList = "2,3,4,5"
                               LC_TrnHdr  = "All Except Evaluations".
     END CASE.
  END.
  IF INDEX("1A",LC_TrnCode) = 0 THEN DO:
     DISPLAY LL_UnpaidOnly WITH FRAME MAIN-FRAME.
     ENABLE  LL_UnpaidOnly WITH FRAME MAIN-FRAME.
  END.
  ELSE DO:
     LL_UnpaidOnly = no.
     HIDE LL_UnpaidOnly IN FRAME MAIN-FRAME.
  END.
  LC_TrnHdr = CAPS(LC_TrnHdr).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate MAIN-FRAME
ON LEAVE OF LD_FromDate IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   {incl\DateErr.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate MAIN-FRAME
ON LEAVE OF LD_ToDate IN FRAME MAIN-FRAME /* as at */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   {incl\DateErr.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PageSize
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PageSize MAIN-FRAME
ON VALUE-CHANGED OF LI_PageSize IN FRAME MAIN-FRAME
DO:
   ASSIGN LI_PageSize.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_PHolder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PHolder MAIN-FRAME
ON HELP OF LI_PHolder IN FRAME MAIN-FRAME /* P/H PIN */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\PINHelp.i}
  &UNDEFINE      DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_PHolder MAIN-FRAME
ON LEAVE OF LI_PHolder IN FRAME MAIN-FRAME /* P/H PIN */
DO:
   ASSIGN LI_PHolder.
   IF LI_PHolder = 0 THEN DO:
      ASSIGN LI_FromPH = 0         LI_FromPayer = 0
             LI_ToPH   = 999999999 LI_ToPayer = 999999999.
   END.
   ELSE DO:
      FIND PERSONS WHERE PERSONS.PIN = LI_PHolder NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         MESSAGE "P/Holder PIN:" LI_PHolder "Was Not Found!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      IF LC_PINType = "1" THEN DO:
         ASSIGN LI_FromPH = LI_PHolder
                LI_ToPH   = LI_PHolder
                LI_FromPayer = 0
                LI_ToPayer = 999999999.
      END.
      ELSE DO:
         ASSIGN LI_FromPH = 0
                LI_ToPH   = 999999999
                LI_FromPayer = LI_PHolder
                LI_ToPayer = LI_PHolder.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ExportExcel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ExportExcel MAIN-FRAME
ON VALUE-CHANGED OF LL_ExportExcel IN FRAME MAIN-FRAME /* Send to Excel */
DO:
   ASSIGN LL_ExportExcel.
   IF LL_ExportExcel THEN DO:
      LL_PrintDetails = yes.
      DISPLAY LL_PrintDetails LI_PHolder LC_PINType WITH FRAME MAIN-FRAME.
      ENABLE  LI_PHolder LC_PINType WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE LI_PHolder LC_PINType IN FRAME MAIN-FRAME.
      ASSIGN LI_FromPH = 0  LI_ToPH = 999999999
             LI_FromPayer = 0 LI_ToPayer = 999999999.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_PrintDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_PrintDetails MAIN-FRAME
ON VALUE-CHANGED OF LL_PrintDetails IN FRAME MAIN-FRAME /* with Details */
DO:
   IF LL_ExportExcel THEN DO:
      {incl\NoChgTB.i}
   END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_UnpaidOnly
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_UnpaidOnly MAIN-FRAME
ON VALUE-CHANGED OF LL_UnpaidOnly IN FRAME MAIN-FRAME /* Unpaid Only */
DO:
   ASSIGN LL_UnpaidOnly.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE JOURNAL THEN DO:
      ENABLE Btn_Print 
        WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      DISABLE Btn_Print
         WITH FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = VOID-WIN.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\CheckTrn.p.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   ASSIGN LD_FromDate = DATE(MONTH(TODAY), 1, YEAR(TODAY))
          LD_ToDate   = TODAY
          LC_TrnList  = "2,3,4,5"
          LC_TrnHdr   = "All Except Evaluations"
          LI_FromPH   = 0       LI_ToPH = 999999999
          LI_FromPayer = 0   LI_ToPayer = 999999999.
   RUN LoadCYRates.
   RUN enable_UI.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   WAIT-FOR "CHOOSE" OF Btn_OK.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPayment MAIN-FRAME 
PROCEDURE CheckPayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE CLAIMDET.RecType:
        WHEN "2" OR WHEN "3" THEN LC_UnpaidKey = "PCF#".
        WHEN "4" THEN LC_UnpaidKey = (IF POLCOM.Src_of_Bus = "0" THEN "CPD#" ELSE "CPA#").
        WHEN "5" THEN LC_UnpaidKey = (IF POLCOM.Src_of_Bus = "0" THEN "CRD#" ELSE "CRA#").
   END CASE.
        
   IF CLAIMDET.CancelSerial = 0 THEN
      ASSIGN LI_UnpaidSerial = CLAIMDET.ClaimSerial.
   ELSE
      ASSIGN LI_UnpaidSerial = (IF CLAIMDET.Cancelled  
                                   THEN CLAIMDET.ClaimSerial
                                   ELSE CLAIMDET.CancelSerial).
   LI_ClaimSerial = LI_UnpaidSerial.
   FIND UNPAID WHERE UNPAID.ReferCode = LC_UnpaidKey
                 AND UNPAID.SerialNo  = LI_UnpaidSerial NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN DO:
      ASSIGN LC_UnpStatus = "*Err*"
             LL_UnpaidTrn = no.
   END.
   ELSE DO:
      CASE UNPAID.Prm_Status: 
           WHEN "P" THEN ASSIGN LC_UnpStatus = "Paid"
                                LL_UnpaidTrn = no.
           WHEN "W" THEN ASSIGN LC_UnpStatus = "Waiting"
                                LL_UnpaidTrn = no.
           WHEN "C" THEN ASSIGN LC_UnpStatus = "Kanceld"
                                LL_UnpaidTrn = no.
           WHEN "U" THEN ASSIGN LC_UnpStatus = "*Unpaid"
                                LL_UnpaidTrn = yes.
      END CASE.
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
  DISPLAY LL_PrintAll LC_Print LD_ToDate LL_PrintDetails LC_PINType LI_PageSize 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_OK MAIN-BRW LL_PrintAll LC_Print LD_ToDate LL_PrintDetails 
         LC_PINType LI_PageSize 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GeneralTotals MAIN-FRAME 
PROCEDURE GeneralTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iTDirect   AS INT  NO-UNDO.
DEF VAR iTAccepted AS INT  NO-UNDO.
DEF VAR LL_NewPage AS LOG  NO-UNDO.

   ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
          LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
          LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
          LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
          LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
          LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
          LI_Page     = 1  iDirect     = 0  iAccepted   = 0
          LC_ProdDesc = "ALL CLAIM JOURNALS".
   PAGE STREAM R-STREAM.
   FOR EACH T-OSCLAIM NO-LOCK,
       EACH JOURNAL WHERE JOURNAL.Sub_Journal = T-OSCLAIM.Product NO-LOCK
       BREAK BY T-OSCLAIM.Acc_Dest
             BY T-OSCLAIM.Product:
       IF FIRST-OF(T-OSCLAIM.Acc_Dest) THEN DO:
          ASSIGN LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
                 LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
                 LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  
                 LD_AOSAmount = 0 iDirect     = 0  iAccepted   = 0.
          
       END.
       IF T-OSCLAIM.Src_of_Bus = "1" THEN
          ASSIGN iDirect  = iDirect  + T-OSCLAIM.NbrClaims
                 iTDirect = iTDirect + T-OSCLAIM.NbrClaims.
       ELSE IF T-OSCLAIM.Src_of_Bus = "2" THEN
               ASSIGN iAccepted  = iAccepted  + T-OSCLAIM.NbrClaims
                      iTAccepted = iTAccepted + T-OSCLAIM.NbrClaims.
       DO i = 1 TO 2:
          ASSIGN LD_DClmEval[i] = LD_DClmEval[i] + T-OSCLAIM.ClmEval[i]
                 LD_DClmPaid[i] = LD_DClmPaid[i] + T-OSCLAIM.ClmPaid[i]
                 LD_DClmOS  [i] = LD_DClmOS  [i] + T-OSCLAIM.ClmOS  [i]
                 LD_DFeeEval[i] = LD_DFeeEval[i] + T-OSCLAIM.FeeEval[i]
                 LD_DFeePaid[i] = LD_DFeePaid[i] + T-OSCLAIM.FeePaid[i]
                 LD_DFeeOS  [i] = LD_DFeeOS  [i] + T-OSCLAIM.FeeOS  [i]
                 LD_DRcvEval[i] = LD_DRcvEval[i] + T-OSCLAIM.RcvEval[i]
                 LD_DRcvPaid[i] = LD_DRcvPaid[i] + T-OSCLAIM.RcvPaid[i]
                 LD_DRcvOS  [i] = LD_DRcvOS  [i] + T-OSCLAIM.RcvOS  [i]
                 
                 LD_AClmEval[i] = LD_AClmEval[i] + T-OSCLAIM.ClmEval[i]
                 LD_AClmPaid[i] = LD_AClmPaid[i] + T-OSCLAIM.ClmPaid[i]
                 LD_AClmOS  [i] = LD_AClmOS  [i] + T-OSCLAIM.ClmOS  [i]
                 LD_AFeeEval[i] = LD_AFeeEval[i] + T-OSCLAIM.FeeEval[i]
                 LD_AFeePaid[i] = LD_AFeePaid[i] + T-OSCLAIM.FeePaid[i]
                 LD_AFeeOS  [i] = LD_AFeeOS  [i] + T-OSCLAIM.FeeOS  [i]
                 LD_ARcvEval[i] = LD_ARcvEval[i] + T-OSCLAIM.RcvEval[i]
                 LD_ARcvPaid[i] = LD_ARcvPaid[i] + T-OSCLAIM.RcvPaid[i]
                 LD_ARcvOS  [i] = LD_ARcvOS  [i] + T-OSCLAIM.RcvOS  [i].
       END.
       IF LINE-COUNTER(R-STREAM) > (66 - 9) THEN DO:
          ASSIGN LI_Page = LI_Page + 1
                 LL_NewPage = yes.
          PAGE STREAM R-STREAM.
       END.
       ASSIGN LC_Work = ENTRY(INTEGER(T-OSCLAIM.Src_of_Bus),"Direct,Accepted,Total").
       DO i = 1 TO 2:
          DISPLAY STREAM R-STREAM
               JOURNAL.Sub_Journal     COLUMN-LABEL "J O"        FORMAT "X(3)"  
                                         WHEN (FIRST-OF(T-OSCLAIM.Product) OR LL_NewPage) AND (i = 1)
               JOURNAL.Descr           COLUMN-LABEL "U R N A L"  FORMAT "X(18)"
                                         WHEN (FIRST-OF(T-OSCLAIM.Product) OR LL_NewPage) AND (i = 1)
               LC_Work                 COLUMN-LABEL "Src(Bus)"   FORMAT "X(8)"  WHEN i = 1
               T-OSCLAIM.NbrClaims     COLUMN-LABEL "#Claims"    FORMAT ">>>,>>>" WHEN i = 1
               (IF i = 1 THEN LC_CYCode[1] ELSE LC_CYCode[INTEGER(cCCur)]) 
                                       COLUMN-LABEL "C/Y"      FORMAT "X(4)"
               T-OSCLAIM.ClmEval[i]    COLUMN-LABEL "Total Claim Amt" FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.ClmOS  [i]    COLUMN-LABEL "O/S Claim Amt"   FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.FeeEval[i]    COLUMN-LABEL "Total Fees Amt"  FORMAT "->>>,>>>,>>9.99<"
               T-OSCLAIM.FeeOS  [i]    COLUMN-LABEL "O/S Fees Amt"    FORMAT "->>>,>>>,>>9.99<"
               (T-OSCLAIM.ClmOS[i] +
                T-OSCLAIM.FeeOS[i])    COLUMN-LABEL "O/S Claim+Fees" FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.RcvEval[i]    COLUMN-LABEL "Recovery Eval"   FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.RcvOS  [i]    COLUMN-LABEL "O/S Recovery"    FORMAT "->,>>>,>>>,>>9.99<"
             WITH FRAME PROD-TOTALS DOWN NO-BOX STREAM-IO WIDTH 220.
          DOWN STREAM R-STREAM 1 WITH FRAME PROD-TOTALS.
       END.
       LL_NewPage = no.
       IF LAST-OF(T-OSCLAIM.Acc_Dest) THEN DO:
       
       END.
   END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetClaimAmounts MAIN-FRAME 
PROCEDURE GetClaimAmounts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PD_Date AS DATE  NO-UNDO.
DEF VAR LD_PolCYRate        AS DEC   NO-UNDO.
DEF VAR LD_CCCYRate         AS DEC   NO-UNDO.
DEF VAR LI_NbrSettl         AS INT   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_ClmEval = 0  LD_FeeEval = 0  LD_RcvEval = 0
          LD_ClmPaid = 0  LD_FeePaid = 0  LD_RcvPaid = 0
          LD_ClmOS   = 0  LD_FeeOS   = 0  LD_RcvOS   = 0  LI_NbrSettl = 0.

   FIND FIRST CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                         AND CLAIMDET.RecType    = "1"
                         AND CLAIMDET.RecDate   <= PD_Date NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CLAIMDET THEN RETURN "ERROR".
   ASSIGN LD_ClmEval  [1] = CLAIMDET.FC_Amount  
          LD_FeeEval  [1] = CLAIMDET.FeesEval 
          LD_RcvEval  [1] = CLAIMDET.RecoveryEval.
   IF CLAIMS.Cur_Code = "01" THEN DO:
      ASSIGN LD_ClmEval  [2] = LD_ClmEval  [1]
             LD_FeeEval  [2] = LD_FeeEval  [1]
             LD_RcvEval  [2] = LD_RcvEval  [1].
   END.
   ELSE DO:
      RUN lib\GetCYRat.p (PD_Date, CLAIMS.Cur_Code, OUTPUT LD_PolCYRate).
      ASSIGN LD_ClmEval  [2] = ROUND(LD_ClmEval  [1] * LD_PolCYRate, iLCRound)
             LD_FeeEval  [2] = ROUND(LD_FeeEval  [1] * LD_PolCYRate, iLCRound)
             LD_RcvEval  [2] = ROUND(LD_RcvEval  [1] * LD_PolCYRate, iLCRound).
   END.
   IF cCCur = CLAIMS.Cur_Code THEN DO:
      ASSIGN LD_ClmEval  [3] = LD_ClmEval  [1]
             LD_FeeEval  [3] = LD_FeeEval  [1]
             LD_RcvEval  [3] = LD_RcvEval  [1].
   END.
   ELSE DO:
      RUN lib\GetCYRat.p (PD_Date, cCCur,           OUTPUT LD_CCCYRate).
      ASSIGN LD_ClmEval  [3] = ROUND(LD_ClmEval  [2] / LD_CCCYRate, iCCRound)
             LD_FeeEval  [3] = ROUND(LD_FeeEval  [2] / LD_CCCYRate, iCCRound)
             LD_RcvEval  [3] = ROUND(LD_RcvEval  [2] / LD_CCCYRate, iCCRound).
   END.
   FOR EACH CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo
                       AND CLAIMDET.RecDate   <= PD_Date 
                       AND CLAIMDET.RecType    > "1" NO-LOCK:
       LI_NbrSettl = LI_NbrSettl + 1.
       CASE CLAIMDET.RecType:
            WHEN "2" THEN DO:           /* Expert Fees */
                 ASSIGN LD_FeePaid[1] = LD_FeePaid[1] + CLAIMDET.FC_Amount
                        LD_FeePaid[2] = LD_FeePaid[2] + CLAIMDET.LC_Amount 
                        LD_FeePaid[3] = LD_FeePaid[3] + CLAIMDET.CC_Amount.
             END.
            WHEN "3" THEN DO:           /* Legal  Fees */
                 ASSIGN LD_FeePaid[1] = LD_FeePaid[1] + CLAIMDET.FC_Amount
                        LD_FeePaid[2] = LD_FeePaid[2] + CLAIMDET.LC_Amount 
                        LD_FeePaid[3] = LD_FeePaid[3] + CLAIMDET.CC_Amount.
             END.
            WHEN "4" THEN DO:           /* Settlements */
                 ASSIGN LD_ClmPaid[1] = LD_ClmPaid[1] + CLAIMDET.FC_Amount
                        LD_ClmPaid[2] = LD_ClmPaid[2] + CLAIMDET.LC_Amount 
                        LD_ClmPaid[3] = LD_ClmPaid[3] + CLAIMDET.CC_Amount.
             END.
            WHEN "5" THEN DO:           /* Recoveries  */
                 ASSIGN LD_RcvPaid[1] = LD_RcvPaid[1] + CLAIMDET.FC_Amount
                        LD_RcvPaid[2] = LD_RcvPaid[2] + CLAIMDET.LC_Amount 
                        LD_RcvPaid[3] = LD_RcvPaid[3] + CLAIMDET.CC_Amount.
             END.
       END CASE.
   END.
   DO i = 1 TO 3:
      ASSIGN LD_ClmOS [i] = LD_ClmEval [i] - LD_ClmPaid [i]
             LD_FeeOS [i] = LD_FeeEval [i] - LD_FeePaid [i]
             LD_RcvOS [i] = LD_RcvEval [i] - LD_RcvPaid [i].
   END.
   /* Following test is done to depict those claims that were imported
        with Evaluation > 0 and were flagged later on as Closed w/o having
        any Payment on Record as Settlement. These were showing in the Report
        due to the back-dated computation feature.
        By N.S.  date 17/10/2000 */
   /*
   IF GC_CoDir = "SNA" AND
      LI_NbrSettl = 0  AND
      CLAIMS.Sub_Journal = "02" AND
      CLAIMS.ClaimStatus = "3" THEN DO:
      ASSIGN LD_ClmOS   = 0
             LD_FeeOS   = 0
             LD_RcvOS   = 0
             LD_ClmEval = 0
             LD_FeeEval = 0
             LD_RcvEval = 0
             LD_ClmPaid = 0
             LD_FeePaid = 0
             LD_RcvPaid = 0.
   END.
   */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadCYRates MAIN-FRAME 
PROCEDURE LoadCYRates :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LD_CYRate = 0
       LC_CYCode = "".
FOR EACH CURRENCY NO-LOCK:
    ASSIGN i = INTEGER(CURRENCY.Cur_Code)
           LC_CYCode[i] = CURRENCY.Cur_Short.
    IF i > 1 THEN 
       RUN lib\GetCYRat.p (TODAY, CURRENCY.Cur_Code, OUTPUT LD_Work).
    ELSE
       ASSIGN iLCRound = CURRENCY.Nbr_Dec
              LD_Work  = 1.
    ASSIGN LD_CYRate[i] = LD_Work.
END.
FIND FIRST SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR".
ASSIGN cCCur    = SYSENV.Budget_Cur
       iCCur    = INTEGER(SYSENV.Budget_Cur)
       iCCRound = CURRENCY.Nbr_Dec.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintDeclaredClaims MAIN-FRAME 
PROCEDURE PrintDeclaredClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/

FORM HEADER
     CAPS(GC_CoName)                AT   1   FORMAT "X(40)"
       "Date:"                      AT 151
     STRING(TODAY,"99/99/9999")     TO 166   FORMAT "X(10)"     SKIP(1)
     "CLAIMS DECLARED BETWEEN:" AT 71 
        STRING(LD_FromDate,"99/99/9999") FORMAT "X(10)" "-"
        STRING(LD_ToDate,"99/99/9999") FORMAT "X(10)"
      "Page:"                       AT 151
      STRING(LI_Page,">>,>>9")      TO 166 FORMAT "X(6)" SKIP
     "Journal:" AT 71 
        CAPS(LC_ProdDesc) FORMAT "X(70)" SKIP(1)
   WITH FRAME Hdr3-Frame PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no.
   DISPLAY LD_FromDate.
   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromProduct = ""
             LC_ToProduct   = "___".
      MESSAGE "Printing ALL Journals DECLARED Claims Bordereaux" SKIP
              "From:" STRING(LD_FromDate,"99/99/9999") " to:" STRING(LD_ToDate,"99/99/9999") SKIP(1)
              "         Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   ELSE DO:
      ASSIGN LC_FromProduct = JOURNAL.Sub_Journal
             LC_ToProduct   = JOURNAL.Sub_Journal.
      MESSAGE "Print" JOURNAL.Descr "DECLARED Claims" SKIP
              "From:" STRING(LD_FromDate,"99/99/9999") " to:" STRING(LD_ToDate,"99/99/9999") SKIP(1)
              "          Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   IF NOT LL_Work THEN RETURN "ERROR".
ASSIGN REP-MSG1 = "Extracting & Sorting Claims, Please wait...".
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.

FOR EACH T-OSCLAIM:
    DELETE T-OSCLAIM.
END.
DISABLE LC_Print LD_FromDate LD_ToDate LL_PrintAll LL_PrintDetails 
        MAIN-BRW Btn_Print Btn_OK LI_PageSize
   WITH FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
VIEW STREAM R-STREAM FRAME Hdr3-FRAME.
FOR EACH JOURNAL  WHERE JOURNAL.Sub_Journal >= LC_FromProduct 
                    AND JOURNAL.Sub_Journal <= LC_ToProduct NO-LOCK,
    EACH CLAIMS   WHERE CLAIMS.Sub_Journal = JOURNAL.Sub_Journal 
                    AND CLAIMS.DateDeclared >= LD_FromDate
                    AND CLAIMS.DateDeclared <= LD_ToDate NO-LOCK,
    EACH POLCOM   WHERE POLCOM.Pol_SerNo  = CLAIMS.Pol_SerNo NO-LOCK,
    EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK
    BREAK BY CLAIMS.Sub_Journal 
          BY CLAIMS.ClaimYear 
          BY CLAIMS.ClaimNo:

    IF FIRST-OF(CLAIMS.Sub_Journal) THEN DO:
       ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
              LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
              LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
              LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
              LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
              LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
              LI_Page     = 1  iDirect     = 0  iAccepted   = 0
              LC_ProdDesc = CLAIMS.Sub_Journal + " - " + JOURNAL.Descr
              REP-MSG1 = JOURNAL.Descr.
       DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
       PAGE STREAM R-STREAM.
       DO i = 1 TO 3:
          CREATE T-OSCLAIM.
          ASSIGN T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                 T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                 T-OSCLAIM.Src_of_Bus = STRING(i, "9").
       END.
    END.
    ASSIGN LD_ClmEval  [1] = CLAIMS.ClaimEval[1]
           LD_FeeEval  [1] = CLAIMS.FeesEval [1] 
           LD_RcvEval  [1] = CLAIMS.RecoveryEval[1]
           LD_ClmPaid  [1] = CLAIMS.ClaimPaid[1]
           LD_FeePaid  [1] = CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]
           LD_RcvPaid  [1] = CLAIMS.RecoveryAmt[1]
           LD_ClmOS    [1] = CLAIMS.ClaimEval[1] - CLAIMS.ClaimPaid[1]
           LD_FeeOS    [1] = CLAIMS.FeesEval[1]  - LD_FeePaid  [1]
           LD_RcvOS    [1] = CLAIMS.RecoveryEval[1] - CLAIMS.RecoveryAmt[1].
    
    /* Compute Amount in Local C/Y */
    CASE CLAIMS.Cur_Code:
         WHEN "01" THEN DO:
            ASSIGN LD_ClmEval  [2] = LD_ClmEval  [1]
                   LD_FeeEval  [2] = LD_FeeEval  [1]
                   LD_RcvEval  [2] = LD_RcvEval  [1]
                   LD_ClmPaid  [2] = LD_ClmPaid  [1]
                   LD_FeePaid  [2] = LD_FeePaid  [1]
                   LD_RcvPaid  [2] = LD_RcvPaid  [1]
                   LD_ClmOS    [2] = LD_ClmOS    [1]
                   LD_FeeOS    [2] = LD_FeeOS    [1]
                   LD_RcvOS    [2] = LD_RcvOS    [1].
          END.
         WHEN "02" THEN DO:
            ASSIGN /* Local C/Y */
                   LD_ClmEval  [2] = ROUND(LD_ClmEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeeEval  [2] = ROUND(LD_FeeEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvEval  [2] = ROUND(LD_RcvEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_ClmPaid  [2] = ROUND(LD_ClmPaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeePaid  [2] = ROUND(LD_FeePaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvPaid  [2] = ROUND(LD_RcvPaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_ClmOS    [2] = ROUND(LD_ClmOS    [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeeOS    [2] = ROUND(LD_FeeOS    [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvOS    [2] = ROUND(LD_RcvOS    [1] * LD_CYRate[iCCur], iLCRound)
                   /* Control C/Y same as Claim C/Y */
                   LD_ClmEval  [3] = LD_ClmEval  [1]
                   LD_FeeEval  [3] = LD_FeeEval  [1]
                   LD_RcvEval  [3] = LD_RcvEval  [1]
                   LD_ClmPaid  [3] = LD_ClmPaid  [1]
                   LD_FeePaid  [3] = LD_FeePaid  [1]
                   LD_RcvPaid  [3] = LD_RcvPaid  [1]
                   LD_ClmOS    [3] = LD_ClmOS    [1]
                   LD_FeeOS    [3] = LD_FeeOS    [1]
                   LD_RcvOS    [3] = LD_RcvOS    [1].
          END.
         OTHERWISE DO:
            ASSIGN /* Local C/Y */
                   i = INTEGER(CLAIMS.Cur_Code)
                   LD_ClmEval  [2] = ROUND(LD_ClmEval  [1] * LD_CYRate[i], iLCRound)
                   LD_FeeEval  [2] = ROUND(LD_FeeEval  [1] * LD_CYRate[i], iLCRound)
                   LD_RcvEval  [2] = ROUND(LD_RcvEval  [1] * LD_CYRate[i], iLCRound)
                   LD_ClmPaid  [2] = ROUND(LD_ClmPaid  [1] * LD_CYRate[i], iLCRound)
                   LD_FeePaid  [2] = ROUND(LD_FeePaid  [1] * LD_CYRate[i], iLCRound)
                   LD_RcvPaid  [2] = ROUND(LD_RcvPaid  [1] * LD_CYRate[i], iLCRound)
                   LD_ClmOS    [2] = ROUND(LD_ClmOS    [1] * LD_CYRate[i], iLCRound)
                   LD_FeeOS    [2] = ROUND(LD_FeeOS    [1] * LD_CYRate[i], iLCRound)
                   LD_RcvOS    [2] = ROUND(LD_RcvOS    [1] * LD_CYRate[i], iLCRound).
          END.
    END CASE.
    IF CLAIMS.Cur_Code <> cCCur THEN DO: /* Compute Amount in Control C/Y */
       ASSIGN LD_ClmEval  [3] = ROUND(LD_ClmEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeeEval  [3] = ROUND(LD_FeeEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvEval  [3] = ROUND(LD_RcvEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_ClmPaid  [3] = ROUND(LD_ClmPaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeePaid  [3] = ROUND(LD_FeePaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvPaid  [3] = ROUND(LD_RcvPaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_ClmOS    [3] = ROUND(LD_ClmOS    [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeeOS    [3] = ROUND(LD_FeeOS    [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvOS    [3] = ROUND(LD_RcvOS    [2] / LD_CYRate[iCCur], iCCRound).
    END.
    DO i = 1 TO 3:
       ASSIGN LD_OSAmount[i] = LD_ClmOS[i] + LD_FeeOS[i]. /* - LD_RcvOS[i]. */
    END.
    
    IF CLAIMS.Src_of_Bus = "0" THEN DO:
       ASSIGN iDirect   = iDirect + 1
              LC_Ceding = ""
              LI_InsPIN = (IF CLAIMS.PIN > 0 THEN CLAIMS.PIN ELSE POLCOM.PIN).
       FIND PERSONS WHERE PERSONS.PIN = LI_InsPIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN LC_Insured = "** Error **".
       ELSE DO:
          IF PERSONS.Gender = "M" OR
             PERSONS.Gender = "F" THEN
             LC_Insured = PERSONS.Family + "," + PERSONS.FirstName.
          ELSE
             LC_Insured = PERSONS.FirstName.
       END.
       DO i = 1 TO 3:
          ASSIGN LD_DClmEval [i] = LD_DClmEval [i] + LD_ClmEval [i]
                 LD_DFeeEval [i] = LD_DFeeEval [i] + LD_FeeEval [i]
                 LD_DRcvEval [i] = LD_DRcvEval [i] + LD_RcvEval [i]
                 LD_DClmPaid [i] = LD_DClmPaid [i] + LD_ClmPaid [i]
                 LD_DFeePaid [i] = LD_DFeePaid [i] + LD_FeePaid [i]
                 LD_DRcvPaid [i] = LD_DRcvPaid [i] + LD_RcvPaid [i]
                 LD_DClmOS   [i] = LD_DClmOS   [i] + LD_ClmOS   [i]
                 LD_DFeeOS   [i] = LD_DFeeOS   [i] + LD_FeeOS   [i]
                 LD_DRcvOS   [i] = LD_DRcvOS   [i] + LD_RcvOS   [i].
       END.
    END.
    ELSE DO:
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
       ASSIGN iAccepted = iAccepted + 1
              LC_Ceding = (IF AVAILABLE PERSONS THEN PERSONS.Maiden ELSE "*Error*").
       RUN lib\GetPName.p(POLCOM.InsPIN, no, OUTPUT LC_Insured).
       DO i = 1 TO 3:
          ASSIGN LD_AClmEval [i] = LD_AClmEval [i] + LD_ClmEval [i]
                 LD_AFeeEval [i] = LD_AFeeEval [i] + LD_FeeEval [i]
                 LD_ARcvEval [i] = LD_ARcvEval [i] + LD_RcvEval [i]
                 LD_AClmPaid [i] = LD_AClmPaid [i] + LD_ClmPaid [i]
                 LD_AFeePaid [i] = LD_AFeePaid [i] + LD_FeePaid [i]
                 LD_ARcvPaid [i] = LD_ARcvPaid [i] + LD_RcvPaid [i]
                 LD_AClmOS   [i] = LD_AClmOS   [i] + LD_ClmOS   [i]
                 LD_AFeeOS   [i] = LD_AFeeOS   [i] + LD_FeeOS   [i]
                 LD_ARcvOS   [i] = LD_ARcvOS   [i] + LD_RcvOS   [i].
       END.
    END.

    LC_Insured = (IF LC_Ceding <> "" THEN ("<" + LC_Ceding + ">") ELSE "") +
                 LC_Insured.
    IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
       ASSIGN LI_Page = LI_Page + 1.
       PAGE STREAM R-STREAM.
    END.
    IF LENGTH(REP-MSG2) >= 60 THEN REP-MSG2 = "".
    REP-MSG2 = REP-MSG2 + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    IF LL_PrintDetails THEN DO:
       DISPLAY STREAM R-STREAM
            CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + 
              TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9"))
                                    COLUMN-LABEL "Claim Off. No" FORMAT "X(16)"
            STRING(POLCOM.OldSystem,"*/") NO-LABEL FORMAT "X"
            CLAIMS.Product + "/" + TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                                    COLUMN-LABEL "Policy No"    FORMAT "X(12)"
            CLAIMS.DateDeclared     COLUMN-LABEL "Declared /"   FORMAT "99/99/9999"
            CURRENCY.Cur_Short      COLUMN-LABEL "C/Y"          FORMAT "X(4)"
            (LD_ClmEval[1] +
             LD_FeeEval[1])         COLUMN-LABEL "Total Claim Amt" FORMAT "->,>>>,>>>,>>9.99<"
            (LD_ClmPaid[1] +
             LD_FeePaid[1])         COLUMN-LABEL "Paid Amount"     FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN (LD_ClmPaid[1] + LD_FeePaid[1]) <> 0
            LD_OSAmount[1]          COLUMN-LABEL "O/S Claim Amt"   FORMAT "->,>>>,>>>,>>9.99<"
         /* LD_RcvEval[1]           COLUMN-LABEL "Recovery Eval"   FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvEval[1] <> 0 */
            LD_RcvPaid[1]           COLUMN-LABEL "Recovered Amt"   FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvPaid[1] <> 0
            LD_RcvOS[1]             COLUMN-LABEL "O/S Recovery"    FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvOS[1] <> 0
            LC_Insured              COLUMN-LABEL "Insured"      FORMAT "X(28)"
            CLAIMS.Claimants        COLUMN-LABEL "Claimant"        FORMAT "X(28)"
       WITH FRAME OS-DETAIL DOWN NO-BOX STREAM-IO WIDTH 220.
    END.
    IF LAST-OF(CLAIMS.Sub_Journal) THEN DO:
       RUN ProductTotals.
    END.
END.
IF LL_PrintAll THEN 
   RUN GeneralTotals.

OUTPUT STREAM R-STREAM CLOSE.
REP-MSG1 = "Printing Done.".
HIDE REP-MSG2 IN FRAME MAIN-FRAME.
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
ENABLE LC_Print LD_FromDate LD_ToDate LL_PrintAll LL_PrintDetails 
       MAIN-BRW Btn_Print Btn_OK LI_PageSize
  WITH FRAME MAIN-FRAME.

END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintOSClaims MAIN-FRAME 
PROCEDURE PrintOSClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no.
   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromProduct = ""
             LC_ToProduct   = "___".
      MESSAGE "Print ALL Claim Journals O/S Claims Bordereaux?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   ELSE DO:
      ASSIGN LC_FromProduct = JOURNAL.Sub_Journal
             LC_ToProduct   = JOURNAL.Sub_Journal.
      MESSAGE "Print" JOURNAL.Descr "Claim Journal O/S Claims Bordereau?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   IF NOT LL_Work THEN RETURN "ERROR".
ASSIGN LD_AsAtDate = LD_ToDate
       REP-MSG1 = "Extracting & Sorting Claims, Please wait...".
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.

FOR EACH T-OSCLAIM:
    DELETE T-OSCLAIM.
END.
DISABLE LC_Print LL_PrintAll LL_PrintDetails MAIN-BRW Btn_Print Btn_OK 
        LI_PageSize LD_ToDate
   WITH FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
VIEW STREAM R-STREAM FRAME Hdr-FRAME.
FOR EACH JOURNAL  WHERE JOURNAL.Sub_Journal >= LC_FromProduct 
                    AND JOURNAL.Sub_Journal <= LC_ToProduct NO-LOCK,
    EACH CLAIMS   WHERE /* CLAIMS.ClaimStatus = "1"
                    AND */ CLAIMS.Sub_Journal = JOURNAL.Sub_Journal NO-LOCK,
    EACH POLCOM   WHERE POLCOM.Pol_SerNo  = CLAIMS.Pol_SerNo NO-LOCK,
    EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK
    BREAK BY CLAIMS.Sub_Journal 
          BY CLAIMS.ClaimYear 
          BY CLAIMS.ClaimNo:

    IF FIRST-OF(CLAIMS.Sub_Journal) THEN DO:
       ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
              LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
              LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
              LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
              LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
              LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
              LI_Page     = 1  iDirect     = 0  iAccepted   = 0
              LC_ProdDesc = CLAIMS.Sub_Journal + " - " + CAPS(JOURNAL.Descr)
              REP-MSG1 = JOURNAL.Descr.
       DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
       PAGE STREAM R-STREAM.
       DO i = 1 TO 3:
          CREATE T-OSCLAIM.
          ASSIGN T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                 T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                 T-OSCLAIM.Src_of_Bus = STRING(i, "9").
       END.
    END.

    /* ******************** DISABLED CODE **************************
    ASSIGN LD_ClmEval  [1] = CLAIMS.ClaimEval[1]
           LD_FeeEval  [1] = CLAIMS.FeesEval [1] 
           LD_RcvEval  [1] = CLAIMS.RecoveryEval[1]
           LD_ClmPaid  [1] = CLAIMS.ClaimPaid[1]
           LD_FeePaid  [1] = CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]
           LD_RcvPaid  [1] = CLAIMS.RecoveryAmt[1]
           LD_ClmOS    [1] = CLAIMS.ClaimEval[1] - CLAIMS.ClaimPaid[1]
           LD_FeeOS    [1] = CLAIMS.FeesEval[1]  - LD_FeePaid  [1]
           LD_RcvOS    [1] = CLAIMS.RecoveryEval[1] - CLAIMS.RecoveryAmt[1].
    
    /* Compute Amount in Local C/Y */
    CASE CLAIMS.Cur_Code:
         WHEN "01" THEN DO:
            ASSIGN LD_ClmEval  [2] = LD_ClmEval  [1]
                   LD_FeeEval  [2] = LD_FeeEval  [1]
                   LD_RcvEval  [2] = LD_RcvEval  [1]
                   LD_ClmPaid  [2] = LD_ClmPaid  [1]
                   LD_FeePaid  [2] = LD_FeePaid  [1]
                   LD_RcvPaid  [2] = LD_RcvPaid  [1]
                   LD_ClmOS    [2] = LD_ClmOS    [1]
                   LD_FeeOS    [2] = LD_FeeOS    [1]
                   LD_RcvOS    [2] = LD_RcvOS    [1].
          END.
         WHEN "02" THEN DO:
            ASSIGN /* Local C/Y */
                   LD_ClmEval  [2] = ROUND(LD_ClmEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeeEval  [2] = ROUND(LD_FeeEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvEval  [2] = ROUND(LD_RcvEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_ClmPaid  [2] = ROUND(LD_ClmPaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeePaid  [2] = ROUND(LD_FeePaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvPaid  [2] = ROUND(LD_RcvPaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_ClmOS    [2] = ROUND(LD_ClmOS    [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeeOS    [2] = ROUND(LD_FeeOS    [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvOS    [2] = ROUND(LD_RcvOS    [1] * LD_CYRate[iCCur], iLCRound)
                   /* Control C/Y same as Claim C/Y */
                   LD_ClmEval  [3] = LD_ClmEval  [1]
                   LD_FeeEval  [3] = LD_FeeEval  [1]
                   LD_RcvEval  [3] = LD_RcvEval  [1]
                   LD_ClmPaid  [3] = LD_ClmPaid  [1]
                   LD_FeePaid  [3] = LD_FeePaid  [1]
                   LD_RcvPaid  [3] = LD_RcvPaid  [1]
                   LD_ClmOS    [3] = LD_ClmOS    [1]
                   LD_FeeOS    [3] = LD_FeeOS    [1]
                   LD_RcvOS    [3] = LD_RcvOS    [1].
          END.
         OTHERWISE DO:
            ASSIGN /* Local C/Y */
                   i = INTEGER(CLAIMS.Cur_Code)
                   LD_ClmEval  [2] = ROUND(LD_ClmEval  [1] * LD_CYRate[i], iLCRound)
                   LD_FeeEval  [2] = ROUND(LD_FeeEval  [1] * LD_CYRate[i], iLCRound)
                   LD_RcvEval  [2] = ROUND(LD_RcvEval  [1] * LD_CYRate[i], iLCRound)
                   LD_ClmPaid  [2] = ROUND(LD_ClmPaid  [1] * LD_CYRate[i], iLCRound)
                   LD_FeePaid  [2] = ROUND(LD_FeePaid  [1] * LD_CYRate[i], iLCRound)
                   LD_RcvPaid  [2] = ROUND(LD_RcvPaid  [1] * LD_CYRate[i], iLCRound)
                   LD_ClmOS    [2] = ROUND(LD_ClmOS    [1] * LD_CYRate[i], iLCRound)
                   LD_FeeOS    [2] = ROUND(LD_FeeOS    [1] * LD_CYRate[i], iLCRound)
                   LD_RcvOS    [2] = ROUND(LD_RcvOS    [1] * LD_CYRate[i], iLCRound).
          END.
    END CASE.
    IF CLAIMS.Cur_Code <> cCCur THEN DO: /* Compute Amount in Control C/Y */
       ASSIGN LD_ClmEval  [3] = ROUND(LD_ClmEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeeEval  [3] = ROUND(LD_FeeEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvEval  [3] = ROUND(LD_RcvEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_ClmPaid  [3] = ROUND(LD_ClmPaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeePaid  [3] = ROUND(LD_FeePaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvPaid  [3] = ROUND(LD_RcvPaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_ClmOS    [3] = ROUND(LD_ClmOS    [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeeOS    [3] = ROUND(LD_FeeOS    [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvOS    [3] = ROUND(LD_RcvOS    [2] / LD_CYRate[iCCur], iCCRound).
    END.
    ******************** DISABLED CODE ************************** */
   RUN GetClaimAmounts (LD_ToDate).   
   IF RETURN-VALUE = "" THEN DO:
    DO i = 1 TO 3:
       ASSIGN LD_OSAmount[i] = LD_ClmOS[i] + LD_FeeOS[i]. /* - LD_RcvOS[i]. */
    END.
    
    IF CLAIMS.Src_of_Bus = "0" THEN DO:
       ASSIGN iDirect   = iDirect + 1
              LC_Ceding = ""
              LI_InsPIN = (IF CLAIMS.PIN > 0 THEN CLAIMS.PIN ELSE POLCOM.PIN).
       FIND PERSONS WHERE PERSONS.PIN = LI_InsPIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN LC_Insured = "** Error **".
       ELSE DO:
          IF PERSONS.Gender = "M" OR
             PERSONS.Gender = "F" THEN
             LC_Insured = PERSONS.Family + "," + PERSONS.FirstName.
          ELSE
             LC_Insured = PERSONS.FirstName.
       END.
       DO i = 1 TO 3:
          ASSIGN LD_DClmEval [i] = LD_DClmEval [i] + LD_ClmEval [i]
                 LD_DFeeEval [i] = LD_DFeeEval [i] + LD_FeeEval [i]
                 LD_DRcvEval [i] = LD_DRcvEval [i] + LD_RcvEval [i]
                 LD_DClmPaid [i] = LD_DClmPaid [i] + LD_ClmPaid [i]
                 LD_DFeePaid [i] = LD_DFeePaid [i] + LD_FeePaid [i]
                 LD_DRcvPaid [i] = LD_DRcvPaid [i] + LD_RcvPaid [i]
                 LD_DClmOS   [i] = LD_DClmOS   [i] + LD_ClmOS   [i]
                 LD_DFeeOS   [i] = LD_DFeeOS   [i] + LD_FeeOS   [i]
                 LD_DRcvOS   [i] = LD_DRcvOS   [i] + LD_RcvOS   [i].
       END.
    END.
    ELSE DO:
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
       ASSIGN iAccepted = iAccepted + 1
              LC_Ceding = (IF AVAILABLE PERSONS THEN PERSONS.Maiden ELSE "*Error*").
       RUN lib\GetPName.p(POLCOM.InsPIN, no, OUTPUT LC_Insured).
       DO i = 1 TO 3:
          ASSIGN LD_AClmEval [i] = LD_AClmEval [i] + LD_ClmEval [i]
                 LD_AFeeEval [i] = LD_AFeeEval [i] + LD_FeeEval [i]
                 LD_ARcvEval [i] = LD_ARcvEval [i] + LD_RcvEval [i]
                 LD_AClmPaid [i] = LD_AClmPaid [i] + LD_ClmPaid [i]
                 LD_AFeePaid [i] = LD_AFeePaid [i] + LD_FeePaid [i]
                 LD_ARcvPaid [i] = LD_ARcvPaid [i] + LD_RcvPaid [i]
                 LD_AClmOS   [i] = LD_AClmOS   [i] + LD_ClmOS   [i]
                 LD_AFeeOS   [i] = LD_AFeeOS   [i] + LD_FeeOS   [i]
                 LD_ARcvOS   [i] = LD_ARcvOS   [i] + LD_RcvOS   [i].
       END.
    END.

    LC_Insured = (IF LC_Ceding <> "" THEN ("<" + LC_Ceding + ">") ELSE "") +
                 LC_Insured.
    IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
       ASSIGN LI_Page = LI_Page + 1.
       PAGE STREAM R-STREAM.
    END.
    IF LENGTH(REP-MSG2) >= 60 THEN REP-MSG2 = "".
    REP-MSG2 = REP-MSG2 + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    IF LL_PrintDetails AND
       (LD_OSAmount[1] <> 0 OR
        LD_RcvOS[1] <> 0) THEN DO:
        DISPLAY STREAM R-STREAM
            CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + 
              TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9"))
                                    COLUMN-LABEL "Claim Off. No" FORMAT "X(16)"
            STRING(POLCOM.OldSystem,"*/") NO-LABEL FORMAT "X"
            CLAIMS.Product + "/" + TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                                    COLUMN-LABEL "Policy No"    FORMAT "X(12)"
            CLAIMS.DateOccured      COLUMN-LABEL "Occured on"   FORMAT "99/99/9999"
            CURRENCY.Cur_Short      COLUMN-LABEL "C/Y"          FORMAT "X(4)"
            (LD_ClmEval[1] +
             LD_FeeEval[1])         COLUMN-LABEL "Total Claim Amt" FORMAT "->,>>>,>>>,>>9.99<"
            (LD_ClmPaid[1] +
             LD_FeePaid[1])         COLUMN-LABEL "Paid Amount"     FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN (LD_ClmPaid[1] + LD_FeePaid[1]) <> 0
            LD_OSAmount[1]          COLUMN-LABEL "O/S Claim Amt"   FORMAT "->,>>>,>>>,>>9.99<"
         /* LD_RcvEval[1]           COLUMN-LABEL "Recovery Eval"   FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvEval[1] <> 0 */
            LD_RcvPaid[1]           COLUMN-LABEL "Recovered Amt"   FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvPaid[1] <> 0
            LD_RcvOS[1]             COLUMN-LABEL "O/S Recovery"    FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvOS[1] <> 0
            LC_Insured              COLUMN-LABEL "Insured"      FORMAT "X(28)"
            CLAIMS.Claimants        COLUMN-LABEL "Claimant"    FORMAT "X(28)"
       WITH FRAME OS-DETAIL DOWN NO-BOX STREAM-IO WIDTH 220.
    END.
   END.
   /* ELSE DO:
      MESSAGE "Claim#:" CLAIMS.ClaimNo "Date:" CLAIMDET.RecDate.
   END. */
   IF LAST-OF(CLAIMS.Sub_Journal) THEN DO:
      RUN ProductTotals.
   END.
END.
IF LL_PrintAll THEN 
   RUN GeneralTotals.

OUTPUT STREAM R-STREAM CLOSE.
REP-MSG1 = "Printing Done.".
HIDE REP-MSG2 IN FRAME MAIN-FRAME.
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
ENABLE LC_Print LL_PrintAll LL_PrintDetails MAIN-BRW Btn_Print Btn_OK 
       LI_PageSize LD_ToDate
  WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintOSRecoveries MAIN-FRAME 
PROCEDURE PrintOSRecoveries :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FORM HEADER
     CAPS(GC_CoName)                AT   1   FORMAT "X(40)"
       "Date:"                      AT 151
     STRING(TODAY,"99/99/9999")     TO 166   FORMAT "X(10)"     SKIP(1)
     "OUTSTANDING CLAIMS RECOVERIES BORDERAUX AS AT" AT 66 
        STRING(TODAY,"99/99/9999") FORMAT "X(10)"
      "Page:"                       AT 151
      STRING(LI_Page,">>,>>9")      TO 166 FORMAT "X(6)" SKIP
     "Journal:" AT 66 
        CAPS(LC_ProdDesc) FORMAT "X(70)" SKIP(1)
   WITH FRAME RcvHdr-Frame PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no.
   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromProduct = ""
             LC_ToProduct   = "___".
      MESSAGE "Print ALL Claim Journals O/S Recoveries Bordereaux?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   ELSE DO:
      ASSIGN LC_FromProduct = JOURNAL.Sub_Journal
             LC_ToProduct   = JOURNAL.Sub_Journal.
      MESSAGE "Print" JOURNAL.Descr "Claim Journal O/S Recoveries Bordereau?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   IF NOT LL_Work THEN RETURN "ERROR".
ASSIGN REP-MSG1 = "Extracting & Sorting Claims, Please wait...".
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.

FOR EACH T-OSCLAIM:
    DELETE T-OSCLAIM.
END.
DISABLE LC_Print LL_PrintAll LL_PrintDetails MAIN-BRW Btn_Print Btn_OK LI_PageSize
   WITH FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
VIEW STREAM R-STREAM FRAME RcvHdr-FRAME.
FOR EACH JOURNAL  WHERE JOURNAL.Sub_Journal >= LC_FromProduct 
                    AND JOURNAL.Sub_Journal <= LC_ToProduct NO-LOCK,
    EACH CLAIMS   WHERE CLAIMS.ClaimStatus = "1"
                    AND CLAIMS.Sub_Journal = JOURNAL.Sub_Journal 
                    AND (CLAIMS.RecoveryEval[1] - CLAIMS.RecoveryAmt[1] > 0) NO-LOCK,
    EACH POLCOM   WHERE POLCOM.Pol_SerNo  = CLAIMS.Pol_SerNo NO-LOCK,
    EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK
    BREAK BY CLAIMS.Sub_Journal 
          BY CLAIMS.ClaimYear 
          BY CLAIMS.ClaimNo:

    IF FIRST-OF(CLAIMS.Sub_Journal) THEN DO:
       ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
              LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
              LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
              LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
              LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
              LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
              LI_Page     = 1  iDirect     = 0  iAccepted   = 0
              LC_ProdDesc = CLAIMS.Sub_Journal + " - " + JOURNAL.Descr
              REP-MSG1 = JOURNAL.Descr.
       DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
       PAGE STREAM R-STREAM.
       DO i = 1 TO 3:
          CREATE T-OSCLAIM.
          ASSIGN T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                 T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                 T-OSCLAIM.Src_of_Bus = STRING(i, "9").
       END.
    END.
    /************* DISABLED CODE **************************
    ASSIGN LD_ClmEval  [1] = CLAIMS.ClaimEval[1]
           LD_FeeEval  [1] = CLAIMS.FeesEval [1] 
           LD_RcvEval  [1] = CLAIMS.RecoveryEval[1]
           LD_ClmPaid  [1] = CLAIMS.ClaimPaid[1]
           LD_FeePaid  [1] = CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]
           LD_RcvPaid  [1] = CLAIMS.RecoveryAmt[1]
           LD_ClmOS    [1] = CLAIMS.ClaimEval[1] - CLAIMS.ClaimPaid[1]
           LD_FeeOS    [1] = CLAIMS.FeesEval[1]  - LD_FeePaid  [1]
           LD_RcvOS    [1] = CLAIMS.RecoveryEval[1] - CLAIMS.RecoveryAmt[1].
    
    /* Compute Amount in Local C/Y */
    CASE CLAIMS.Cur_Code:
         WHEN "01" THEN DO:
            ASSIGN LD_ClmEval  [2] = LD_ClmEval  [1]
                   LD_FeeEval  [2] = LD_FeeEval  [1]
                   LD_RcvEval  [2] = LD_RcvEval  [1]
                   LD_ClmPaid  [2] = LD_ClmPaid  [1]
                   LD_FeePaid  [2] = LD_FeePaid  [1]
                   LD_RcvPaid  [2] = LD_RcvPaid  [1]
                   LD_ClmOS    [2] = LD_ClmOS    [1]
                   LD_FeeOS    [2] = LD_FeeOS    [1]
                   LD_RcvOS    [2] = LD_RcvOS    [1].
          END.
         WHEN "02" THEN DO:
            ASSIGN /* Local C/Y */
                   LD_ClmEval  [2] = ROUND(LD_ClmEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeeEval  [2] = ROUND(LD_FeeEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvEval  [2] = ROUND(LD_RcvEval  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_ClmPaid  [2] = ROUND(LD_ClmPaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeePaid  [2] = ROUND(LD_FeePaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvPaid  [2] = ROUND(LD_RcvPaid  [1] * LD_CYRate[iCCur], iLCRound)
                   LD_ClmOS    [2] = ROUND(LD_ClmOS    [1] * LD_CYRate[iCCur], iLCRound)
                   LD_FeeOS    [2] = ROUND(LD_FeeOS    [1] * LD_CYRate[iCCur], iLCRound)
                   LD_RcvOS    [2] = ROUND(LD_RcvOS    [1] * LD_CYRate[iCCur], iLCRound)
                   /* Control C/Y same as Claim C/Y */
                   LD_ClmEval  [3] = LD_ClmEval  [1]
                   LD_FeeEval  [3] = LD_FeeEval  [1]
                   LD_RcvEval  [3] = LD_RcvEval  [1]
                   LD_ClmPaid  [3] = LD_ClmPaid  [1]
                   LD_FeePaid  [3] = LD_FeePaid  [1]
                   LD_RcvPaid  [3] = LD_RcvPaid  [1]
                   LD_ClmOS    [3] = LD_ClmOS    [1]
                   LD_FeeOS    [3] = LD_FeeOS    [1]
                   LD_RcvOS    [3] = LD_RcvOS    [1].
          END.
         OTHERWISE DO:
            ASSIGN /* Local C/Y */
                   i = INTEGER(CLAIMS.Cur_Code)
                   LD_ClmEval  [2] = ROUND(LD_ClmEval  [1] * LD_CYRate[i], iLCRound)
                   LD_FeeEval  [2] = ROUND(LD_FeeEval  [1] * LD_CYRate[i], iLCRound)
                   LD_RcvEval  [2] = ROUND(LD_RcvEval  [1] * LD_CYRate[i], iLCRound)
                   LD_ClmPaid  [2] = ROUND(LD_ClmPaid  [1] * LD_CYRate[i], iLCRound)
                   LD_FeePaid  [2] = ROUND(LD_FeePaid  [1] * LD_CYRate[i], iLCRound)
                   LD_RcvPaid  [2] = ROUND(LD_RcvPaid  [1] * LD_CYRate[i], iLCRound)
                   LD_ClmOS    [2] = ROUND(LD_ClmOS    [1] * LD_CYRate[i], iLCRound)
                   LD_FeeOS    [2] = ROUND(LD_FeeOS    [1] * LD_CYRate[i], iLCRound)
                   LD_RcvOS    [2] = ROUND(LD_RcvOS    [1] * LD_CYRate[i], iLCRound).
          END.
    END CASE.
    IF CLAIMS.Cur_Code <> cCCur THEN DO: /* Compute Amount in Control C/Y */
       ASSIGN LD_ClmEval  [3] = ROUND(LD_ClmEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeeEval  [3] = ROUND(LD_FeeEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvEval  [3] = ROUND(LD_RcvEval  [2] / LD_CYRate[iCCur], iCCRound)
              LD_ClmPaid  [3] = ROUND(LD_ClmPaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeePaid  [3] = ROUND(LD_FeePaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvPaid  [3] = ROUND(LD_RcvPaid  [2] / LD_CYRate[iCCur], iCCRound)
              LD_ClmOS    [3] = ROUND(LD_ClmOS    [2] / LD_CYRate[iCCur], iCCRound)
              LD_FeeOS    [3] = ROUND(LD_FeeOS    [2] / LD_CYRate[iCCur], iCCRound)
              LD_RcvOS    [3] = ROUND(LD_RcvOS    [2] / LD_CYRate[iCCur], iCCRound).
    END.
    ******************* DISABLED CODE ************* */
    RUN GetClaimAmounts (LD_ToDate).   
    DO i = 1 TO 3:
       ASSIGN LD_OSAmount[i] = LD_ClmOS[i] + LD_FeeOS[i]. /* - LD_RcvOS[i]. */
    END.
    
    IF CLAIMS.Src_of_Bus = "0" THEN DO:
       ASSIGN iDirect   = iDirect + 1
              LC_Ceding = ""
              LI_InsPIN = (IF CLAIMS.PIN > 0 THEN CLAIMS.PIN ELSE POLCOM.PIN).
       FIND PERSONS WHERE PERSONS.PIN = LI_InsPIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN LC_Insured = "** Error **".
       ELSE DO:
          IF PERSONS.Gender = "M" OR
             PERSONS.Gender = "F" THEN
             LC_Insured = PERSONS.Family + "," + PERSONS.FirstName.
          ELSE
             LC_Insured = PERSONS.FirstName.
       END.
       DO i = 1 TO 3:
          ASSIGN LD_DClmEval [i] = LD_DClmEval [i] + LD_ClmEval [i]
                 LD_DFeeEval [i] = LD_DFeeEval [i] + LD_FeeEval [i]
                 LD_DRcvEval [i] = LD_DRcvEval [i] + LD_RcvEval [i]
                 LD_DClmPaid [i] = LD_DClmPaid [i] + LD_ClmPaid [i]
                 LD_DFeePaid [i] = LD_DFeePaid [i] + LD_FeePaid [i]
                 LD_DRcvPaid [i] = LD_DRcvPaid [i] + LD_RcvPaid [i]
                 LD_DClmOS   [i] = LD_DClmOS   [i] + LD_ClmOS   [i]
                 LD_DFeeOS   [i] = LD_DFeeOS   [i] + LD_FeeOS   [i]
                 LD_DRcvOS   [i] = LD_DRcvOS   [i] + LD_RcvOS   [i].
       END.
    END.
    ELSE DO:
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
       ASSIGN iAccepted = iAccepted + 1
              LC_Ceding = (IF AVAILABLE PERSONS THEN PERSONS.Maiden ELSE "*Error*").
       RUN lib\GetPName.p(POLCOM.InsPIN, no, OUTPUT LC_Insured).
       DO i = 1 TO 3:
          ASSIGN LD_AClmEval [i] = LD_AClmEval [i] + LD_ClmEval [i]
                 LD_AFeeEval [i] = LD_AFeeEval [i] + LD_FeeEval [i]
                 LD_ARcvEval [i] = LD_ARcvEval [i] + LD_RcvEval [i]
                 LD_AClmPaid [i] = LD_AClmPaid [i] + LD_ClmPaid [i]
                 LD_AFeePaid [i] = LD_AFeePaid [i] + LD_FeePaid [i]
                 LD_ARcvPaid [i] = LD_ARcvPaid [i] + LD_RcvPaid [i]
                 LD_AClmOS   [i] = LD_AClmOS   [i] + LD_ClmOS   [i]
                 LD_AFeeOS   [i] = LD_AFeeOS   [i] + LD_FeeOS   [i]
                 LD_ARcvOS   [i] = LD_ARcvOS   [i] + LD_RcvOS   [i].
       END.
    END.

    LC_Insured = (IF LC_Ceding <> "" THEN ("<" + LC_Ceding + ">") ELSE "") +
                 LC_Insured.
    IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
       ASSIGN LI_Page = LI_Page + 1.
       PAGE STREAM R-STREAM.
    END.
    IF LENGTH(REP-MSG2) >= 60 THEN REP-MSG2 = "".
    REP-MSG2 = REP-MSG2 + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
    IF LL_PrintDetails THEN DO:
       DISPLAY STREAM R-STREAM
            CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + 
              TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9"))
                                    COLUMN-LABEL "Claim Off. No" FORMAT "X(16)"
            STRING(POLCOM.OldSystem,"*/") NO-LABEL FORMAT "X"
            CLAIMS.Product + "/" + TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                                    COLUMN-LABEL "Policy No"    FORMAT "X(12)"
            CLAIMS.DateOccured      COLUMN-LABEL "Occured on"   FORMAT "99/99/9999"
            CURRENCY.Cur_Short      COLUMN-LABEL "C/Y"          FORMAT "X(4)"
            (LD_ClmEval[1] +
             LD_FeeEval[1])         COLUMN-LABEL "Total Claim Amt" FORMAT "->,>>>,>>>,>>9.99<"
         /* (LD_ClmPaid[1] +
             LD_FeePaid[1])         COLUMN-LABEL "Paid Amount"     FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN (LD_ClmPaid[1] + LD_FeePaid[1]) <> 0 */
            LD_OSAmount[1]          COLUMN-LABEL "O/S Claim Amt"   FORMAT "->,>>>,>>>,>>9.99<"
            LD_RcvEval[1]           COLUMN-LABEL "Recovery Eval"   FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvEval[1] <> 0
            LD_RcvPaid[1]           COLUMN-LABEL "Recovered Amt"   FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvPaid[1] <> 0
            LD_RcvOS[1]             COLUMN-LABEL "O/S Recovery"    FORMAT "->,>>>,>>>,>>9.99<"
                                      WHEN LD_RcvOS[1] <> 0
            LC_Insured              COLUMN-LABEL "Insured"         FORMAT "X(28)"
            CLAIMS.Claimants        COLUMN-LABEL "Claimant"        FORMAT "X(28)"
       WITH FRAME OS-DETAIL DOWN NO-BOX STREAM-IO WIDTH 220.
    END.
    IF LAST-OF(CLAIMS.Sub_Journal) THEN DO:
       RUN ProductRcvTotals.
    END.
END.
IF LL_PrintAll THEN 
   RUN GeneralTotals.

OUTPUT STREAM R-STREAM CLOSE.
REP-MSG1 = "Printing Done.".
HIDE REP-MSG2 IN FRAME MAIN-FRAME.
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
ENABLE LC_Print LL_PrintAll LL_PrintDetails MAIN-BRW Btn_Print Btn_OK LI_PageSize
  WITH FRAME MAIN-FRAME.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPaidClaims MAIN-FRAME 
PROCEDURE PrintPaidClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_JrnList    AS CHAR  NO-UNDO.
DEF VAR LC_TrnType    AS CHAR  NO-UNDO.
DEF VAR LC_Claimant   AS CHAR  NO-UNDO.
DEF VAR LI_NbrPrinted AS INT   NO-UNDO.
DEF VAR LD_PolCYRate  AS DEC   NO-UNDO.
DEF VAR LD_CCCYRate   AS DEC   NO-UNDO.
DEF VAR LL_NewPage    AS LOG   NO-UNDO.
DEF VAR LC_InsClaim   AS CHAR  NO-UNDO.
DEF VAR LC_Holder     AS CHAR  NO-UNDO.
DEF VAR LC_HCPName    AS CHAR  NO-UNDO.
DEF VAR LI_HCPName    AS INT   NO-UNDO.

FORM HEADER
     CAPS(GC_CoName)                AT   1   FORMAT "X(40)"
       "Date:"                      AT 151
     STRING(TODAY,"99/99/9999")     TO 166   FORMAT "X(10)"     SKIP(1)
     "CLAIM TRANSACTIONS BETWEEN:" AT 71 
        STRING(LD_FromDate,"99/99/9999") FORMAT "X(10)" "-"
        STRING(LD_ToDate,"99/99/9999") FORMAT "X(10)"
     " Option:" AT 71 LC_TrnHdr    FORMAT "X(50)"
      "Page:"                       AT 151
      STRING(LI_Page,">>,>>9")      TO 166 FORMAT "X(6)" SKIP
     "Journal:" AT 71 
        CAPS(LC_ProdDesc) FORMAT "X(70)" SKIP(1)
   WITH FRAME Hdr2-Frame PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LC_JrnList = "".
   DISPLAY LD_FromDate.
   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromProduct = ""
             LC_ToProduct   = "___".
      MESSAGE "Printing ALL Journals Claim" LC_TrnHdr "Bordereaux" SKIP
              "From:" STRING(LD_FromDate,"99/99/9999") " to:" STRING(LD_ToDate,"99/99/9999") SKIP(1)
              "         Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   ELSE DO:
      ASSIGN LC_FromProduct = JOURNAL.Sub_Journal
             LC_ToProduct   = JOURNAL.Sub_Journal.
      MESSAGE "Print" JOURNAL.Descr "Claim" LC_TrnHdr SKIP
              "From:" STRING(LD_FromDate,"99/99/9999") " to:" STRING(LD_ToDate,"99/99/9999") SKIP(1)
              "Would you like to Proceed?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   IF NOT LL_Work THEN RETURN "ERROR".
ASSIGN REP-MSG1 = "Extracting & Sorting Claims, Please wait..."
       LL_NewPage = no.
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.

FOR EACH T-OSCLAIM:
    DELETE T-OSCLAIM.
END.
FOR EACH JOURNAL  WHERE JOURNAL.Sub_Journal >= LC_FromProduct 
                    AND JOURNAL.Sub_Journal <= LC_ToProduct NO-LOCK:
    LC_JrnList = LC_JrnList + "," + JOURNAL.Sub_Journal.
END.
LC_JrnList = SUBSTR(LC_JrnList,2).

DISABLE LC_TrnCode LC_Print LD_FromDate LD_ToDate LL_PrintAll LL_PrintDetails 
        MAIN-BRW Btn_Print Btn_OK LL_UnpaidOnly LI_PageSize LL_ExportExcel
   WITH FRAME MAIN-FRAME.
IF LI_PHolder:VISIBLE THEN
   DISABLE LI_PHolder WITH FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
VIEW STREAM R-STREAM FRAME Hdr2-FRAME.
FOR EACH CLAIMDET WHERE CLAIMDET.RecDate >= LD_FromDate
                    AND CLAIMDET.RecDate <= LD_ToDate
                    AND LOOKUP(CLAIMDET.RecType,LC_TrnList) > 0 
                    AND CLAIMDET.PIN >= LI_FromPayer
                    AND CLAIMDET.PIN <= LI_ToPayer NO-LOCK,
    EACH CLAIMS   WHERE CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo
                    AND LOOKUP(CLAIMS.Sub_Journal, LC_JrnList) > 0 NO-LOCK,
    EACH POLCOM   WHERE POLCOM.Pol_SerNo  = CLAIMS.Pol_SerNo 
                    AND POLCOM.PIN >= LI_FromPH
                    AND POLCOM.PIN <= LI_ToPH NO-LOCK,
    EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK
    BREAK BY CLAIMS.Sub_Journal 
          BY CLAIMDET.RecDate: 

    IF FIRST-OF(CLAIMS.Sub_Journal) THEN DO:
       ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
              LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
              LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
              LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
              LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
              LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
              LI_Page     = 1  iDirect     = 0  iAccepted   = 0  LI_NbrPrinted = 0.
       FIND JOURNAL WHERE JOURNAL.Sub_Journal = CLAIMS.Sub_Journal NO-LOCK NO-ERROR.
       IF AVAILABLE JOURNAL THEN 
          ASSIGN LC_ProdDesc = CLAIMS.Sub_Journal + " - " + JOURNAL.Descr
                 REP-MSG1 = JOURNAL.Descr.
       ELSE
          ASSIGN LC_ProdDesc = CLAIMS.Sub_Journal + " - *** NOT FOUND ***"
                 REP-MSG1 = LC_ProdDesc.
       DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
       PAGE STREAM R-STREAM.
       DO i = 1 TO 3:
          CREATE T-OSCLAIM.
          ASSIGN T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                 T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                 T-OSCLAIM.Src_of_Bus = STRING(i, "9").
       END.
       IF LL_ExportExcel THEN DO:
          LC_ExcelFile = GC_Dir + "OJClaims" + CLAIMS.Sub_Journal + ".txt".
          OUTPUT STREAM X-STREAM TO VALUE(LC_ExcelFile).
          EXPORT STREAM X-STREAM DELIMITER ","
                 "CLAIM TRANSACTIONS BETWEEN: " +
                 STRING(LD_FromDate,"99/99/9999") + " and " +
                 STRING(LD_ToDate,"99/99/9999") +  " User: " + GC_UserID.
          EXPORT STREAM X-STREAM DELIMITER ","
                 "Option: " + LC_TrnHdr.
          EXPORT STREAM X-STREAM DELIMITER ","
                 "Journal: " + CAPS(LC_ProdDesc).
          EXPORT STREAM X-STREAM DELIMITER ","
                 "Occured on" "Trn. Date" "Trn. Type" "Claim Off#" "Old" 
                 "Policy no" "Policy Holder" "Trn. Status" "Trn. Amount" "C/Y" "Cert#" "PIN" "Insured"
                 "Claimant" "U/Yr" "Expert" "X/Gracia" "HCP Name".
       END.
    END.
    ASSIGN LL_NoRI = (INDEX(CLAIMS.WordIdx, "NR#") > 0)
           LC_TrnType = ENTRY(INTEGER(CLAIMDET.RecType), "E/,X/,L/,S/,R/") +
                        (IF CLAIMDET.RecType = "1" THEN ""
                            ELSE TRIM(STRING(CLAIMDET.ClaimSerial,">>>>>>>>9")) + "-") +
                                 "S" + TRIM(STRING(CLAIMDET.ClaimSeq, ">>>9")) +
                                 (IF CLAIMDET.Cancelled 
                                     THEN ("/" + STRING(CLAIMDET.Cancelled,"K#") + TRIM(STRING(CLAIMDET.CancelSerial, ">>>>>>>>>")))
                                     ELSE "").
    IF CLAIMDET.RecType = "1" THEN
       ASSIGN LC_UnpStatus = ""
              LC_Claimant  = REPLACE(CLAIMDET.DetailDesc, CHR(13) + CHR(10), ":")
              LC_Claimant  = REPLACE(LC_Claimant, CHR(13) , ":")
              LC_Claimant  = REPLACE(LC_Claimant, CHR(10) , ":").
    ELSE DO:
       RUN CheckPayment.
       LC_Claimant = CLAIMDET.ClaimantName.
    END.
   IF LL_UnpaidOnly AND 
      LC_UnpStatus <> "*Unpaid" THEN DO:
      IF LAST-OF(CLAIMS.Sub_Journal) THEN DO:
         IF LI_NbrPrinted > 0 THEN DO:
            RUN PrintPaidSummary.
            RUN ProductTrnTotals.
         END.
      END.
      NEXT.
   END.
   ELSE DO:
    CASE CLAIMDET.RecType:
         WHEN "1" THEN DO:      /* Evaluation */
              ASSIGN LD_ClmEval  [1] = CLAIMDET.FC_Amount
                     LD_ClmEval  [2] = CLAIMDET.LC_Amount
                     LD_ClmEval  [3] = CLAIMDET.CC_Amount
                     LD_FeeEval  [1] = CLAIMDET.FeesEval
                     LD_RcvEval  [1] = CLAIMDET.RecoveryEval
                     LD_FeePaid = 0
                     LD_ClmPaid = 0
                     LD_RcvPaid = 0.
              IF CLAIMS.Cur_Code = "01" THEN DO:
                 ASSIGN LD_FeeEval [2] = LD_FeeEval [1]
                        LD_RcvEval [3] = LD_RcvEval [1].
              END.
              ELSE DO:
                 RUN lib\GetCYRat.p (CLAIMDET.RecDate, CLAIMS.Cur_Code, OUTPUT LD_PolCYRate).
                 ASSIGN LD_FeeEval [2] = ROUND(LD_FeeEval [1] * LD_PolCYRate, iLCRound)
                        LD_RcvEval [2] = ROUND(LD_RcvEval [1] * LD_PolCYRate, iLCRound).
              END.
              IF cCCur = CLAIMS.Cur_Code THEN DO:
                 ASSIGN LD_FeeEval [3] = LD_FeeEval [1]
                        LD_RcvEval [3] = LD_RcvEval [1].
              END.
              ELSE DO:
                 RUN lib\GetCYRat.p (CLAIMDET.RecDate, cCCur,           OUTPUT LD_CCCYRate).
                 ASSIGN LD_FeeEval [3] = ROUND(LD_FeeEval [2] / LD_CCCYRate, iCCRound)
                        LD_RcvEval [3] = ROUND(LD_RcvEval [2] / LD_CCCYRate, iCCRound).
              END.
          END.
         WHEN "2" THEN DO:      /* "Expert Fees */
              ASSIGN LD_ClmEval = 0
                     LD_FeeEval = 0
                     LD_RcvEval = 0
                     LD_FeePaid  [1] = CLAIMDET.FC_Amount
                     LD_FeePaid  [2] = CLAIMDET.LC_Amount
                     LD_FeePaid  [3] = CLAIMDET.CC_Amount
                     LD_ClmPaid = 0
                     LD_RcvPaid = 0.
          END.
         WHEN "3" THEN DO:      /* Legal Fees */
              ASSIGN LD_ClmEval = 0
                     LD_FeeEval = 0
                     LD_RcvEval = 0
                     LD_FeePaid  [1] = CLAIMDET.FC_Amount
                     LD_FeePaid  [2] = CLAIMDET.LC_Amount
                     LD_FeePaid  [3] = CLAIMDET.CC_Amount
                     LD_ClmPaid = 0
                     LD_RcvPaid = 0.
          END.
         WHEN "4" THEN DO:      /* Settlement */
              ASSIGN LD_ClmEval = 0
                     LD_FeeEval = 0
                     LD_RcvEval = 0
                     LD_FeePaid = 0
                     LD_ClmPaid  [1] = CLAIMDET.FC_Amount
                     LD_ClmPaid  [2] = CLAIMDET.LC_Amount
                     LD_ClmPaid  [3] = CLAIMDET.CC_Amount
                     LD_RcvPaid = 0.
          END.
         WHEN "5" THEN DO:      /* Recovery */
              ASSIGN LD_ClmEval = 0
                     LD_FeeEval = 0
                     LD_RcvEval = 0
                     LD_FeePaid = 0
                     LD_ClmPaid = 0
                     LD_RcvPaid  [1] = CLAIMDET.FC_Amount
                     LD_RcvPaid  [2] = CLAIMDET.LC_Amount
                     LD_RcvPaid  [3] = CLAIMDET.CC_Amount.
          END.
    END CASE.
   
    DO i = 1 TO 3:
       ASSIGN LD_OSAmount[i] = LD_ClmOS[i] + LD_FeeOS[i]. /* - LD_RcvOS[i]. */
    END.
    
    IF CLAIMS.Src_of_Bus = "0" THEN DO:
       ASSIGN iDirect   = iDirect + 1
              LC_Ceding = ""
              LI_InsPIN = (IF CLAIMS.PIN > 0 THEN CLAIMS.PIN ELSE POLCOM.PIN).
       FIND PERSONS WHERE PERSONS.PIN = LI_InsPIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN LC_Insured = "** Error **".
       ELSE DO:
          IF PERSONS.Gender = "M" OR
             PERSONS.Gender = "F" THEN
             LC_Insured = PERSONS.Family + "," + PERSONS.FirstName.
          ELSE
             LC_Insured = PERSONS.FirstName.
       END.
       DO i = 1 TO 3:
          ASSIGN LD_DClmEval [i] = LD_DClmEval [i] + LD_ClmEval [i]
                 LD_DFeeEval [i] = LD_DFeeEval [i] + LD_FeeEval [i]
                 LD_DRcvEval [i] = LD_DRcvEval [i] + LD_RcvEval [i]
                 LD_DClmPaid [i] = LD_DClmPaid [i] + LD_ClmPaid [i]
                 LD_DFeePaid [i] = LD_DFeePaid [i] + LD_FeePaid [i]
                 LD_DRcvPaid [i] = LD_DRcvPaid [i] + LD_RcvPaid [i]
                 LD_DClmOS   [i] = LD_DClmOS   [i] + LD_ClmOS   [i]
                 LD_DFeeOS   [i] = LD_DFeeOS   [i] + LD_FeeOS   [i]
                 LD_DRcvOS   [i] = LD_DRcvOS   [i] + LD_RcvOS   [i].
       END.
    END.
    ELSE DO:
       FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
       ASSIGN iAccepted = iAccepted + 1
              LC_Ceding = (IF AVAILABLE PERSONS THEN PERSONS.Maiden ELSE "*Error*").
       RUN lib\GetPName.p(POLCOM.InsPIN, no, OUTPUT LC_Insured).
       DO i = 1 TO 3:
          ASSIGN LD_AClmEval [i] = LD_AClmEval [i] + LD_ClmEval [i]
                 LD_AFeeEval [i] = LD_AFeeEval [i] + LD_FeeEval [i]
                 LD_ARcvEval [i] = LD_ARcvEval [i] + LD_RcvEval [i]
                 LD_AClmPaid [i] = LD_AClmPaid [i] + LD_ClmPaid [i]
                 LD_AFeePaid [i] = LD_AFeePaid [i] + LD_FeePaid [i]
                 LD_ARcvPaid [i] = LD_ARcvPaid [i] + LD_RcvPaid [i]
                 LD_AClmOS   [i] = LD_AClmOS   [i] + LD_ClmOS   [i]
                 LD_AFeeOS   [i] = LD_AFeeOS   [i] + LD_FeeOS   [i]
                 LD_ARcvOS   [i] = LD_ARcvOS   [i] + LD_RcvOS   [i].
       END.
    END.
    
    LC_Insured = (IF LC_Ceding <> "" THEN ("<" + LC_Ceding + ">") ELSE "") +
                 LC_Insured.
    IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
       ASSIGN LI_Page = LI_Page + 1
              LL_NewPage = yes.
       PAGE STREAM R-STREAM.
    END.
    IF LENGTH(REP-MSG2) >= 60 THEN REP-MSG2 = "".
    REP-MSG2 = REP-MSG2 + ">".
    DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.

    IF LL_PrintDetails THEN DO:
       ASSIGN LI_NbrPrinted = LI_NbrPrinted + 1
              LC_InsClaim = "I/" + LC_Insured + (IF LC_Claimant = "" THEN "" ELSE " C/" + LC_Claimant).
       IF NOT LL_ExportExcel THEN DO:
          DISPLAY STREAM R-STREAM
            CLAIMDET.RecDate        COLUMN-LABEL "Tran. Date"   FORMAT "99/99/9999"
                                    WHEN FIRST-OF(CLAIMDET.RecDate) OR LL_NewPage
            LC_TrnType              COLUMN-LABEL "Transaction (*)"   FORMAT "X(24)"
            CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + 
              TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9"))
                                    COLUMN-LABEL "Claim Off. No" FORMAT "X(16)"
                STRING(POLCOM.OldSystem,"*/") NO-LABEL FORMAT "X"
            CLAIMS.Product + "/" + TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                                    COLUMN-LABEL "Policy No"    FORMAT "X(12)"
            LC_UnpStatus            COLUMN-LABEL "Status"       FORMAT "X(7)"
            CLAIMDET.FC_Amount      COLUMN-LABEL "Tran.Amount"  FORMAT "->,>>>,>>>,>>9.99<"
            CURRENCY.Cur_Short      COLUMN-LABEL "C/Y"          FORMAT "X(4)"
            /* CLAIMDET.FacDocNo       COLUMN-LABEL "Fac.Doc#"     FORMAT "X(10)"
            LC_Claimant             COLUMN-LABEL "Claimant"     FORMAT "X(37)"
            LC_Insured              COLUMN-LABEL "Insured"      FORMAT "X(28)" */
            LC_InsClaim             COLUMN-LABEL "Insured / Claimant"  FORMAT "X(66)"
            CLAIMS.Claimants        COLUMN-LABEL "Claimant"     FORMAT "X(28)"
          WITH FRAME Trn-DETAIL DOWN NO-BOX STREAM-IO WIDTH 220.
       END.
       LL_NewPage = no.
       IF LL_ExportExcel THEN DO:
          RUN lib\GetPName.p(POLCOM.PIN, no, OUTPUT LC_Holder).
          LI_HCPName = 0.
          LI_HCPName = INTEGER(SUBSTR(ENTRY(1, CLAIMS.MedIndex, " "),4)) NO-ERROR.
          IF LI_HCPName = 0 THEN DO:
             LI_HCPName = INTEGER(SUBSTR(ENTRY(2, CLAIMS.MedIndex, " "),4)) NO-ERROR.
          END.
          IF LI_HCPName > 0 THEN DO:
             RUN lib\GetPName.p(LI_HCPName, no, OUTPUT LC_HCPName).
          LC_HCPName = TRIM(STRING(LI_HCPName,"99999999")) + " - " +
                       REPLACE(LC_HCPName, ",", "").
          END.
          ELSE LC_HCPName = "".
          EXPORT STREAM X-STREAM DELIMITER ","
                 STRING(CLAIMS.DateOccured, "99/99/9999")
                 STRING(CLAIMDET.RecDate, "99/99/9999")
                 LC_TrnType
                 CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                       TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9"))
                 STRING(POLCOM.OldSystem,"yes/")
                 TRIM(CLAIMS.Product) + "/" + TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                 LC_Holder
                 LC_UnpStatus
                 CLAIMDET.FC_Amount
                 CURRENCY.Cur_Short
                 CLAIMS.SMA_No 
                 CLAIMS.PIN 
                 LC_Insured
                 LC_Claimant
                 POLCOM.Und_Yr
                 CLAIMS.ExpertPIN
                 (IF CLAIMS.XGracia 
                     THEN STRING(LL_NoRI,"Treaty/CoOnly")
                     ELSE "")
                 LC_HCPName
                 .
       END.
    END.
   END.
   IF LAST-OF(CLAIMS.Sub_Journal) THEN DO:
      IF LL_ExportExcel THEN DO:
         OUTPUT STREAM X-STREAM CLOSE.
      END.
      ELSE DO:
         IF LI_NbrPrinted > 0 THEN DO:
            RUN PrintPaidSummary.
            RUN ProductTrnTotals.
         END.
      END.
   END.
END.

/* IF LL_PrintAll THEN 
      RUN GeneralTotals. */

OUTPUT STREAM R-STREAM CLOSE.
REP-MSG1 = "Printing Done.".
HIDE REP-MSG2 IN FRAME MAIN-FRAME.
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
ENABLE LC_TrnCode LC_Print LD_FromDate LD_ToDate LL_PrintAll LL_PrintDetails 
       MAIN-BRW Btn_Print Btn_OK LL_UnpaidOnly LI_PageSize LL_ExportExcel
  WITH FRAME MAIN-FRAME.
IF LI_PHolder:VISIBLE THEN
   ENABLE LI_PHolder WITH FRAME MAIN-FRAME.

IF LL_ExportExcel THEN DO:
   IF LL_PrintAll THEN
      MESSAGE "Claim Reports were sent to files under c:\ims" SKIP(1)
              "Use Excel to Import these files." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   ELSE
      MESSAGE "Claim Report was sent to file:" LC_ExcelFile SKIP(1)
              "Use Excel to Import this file." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintPaidSummary MAIN-FRAME 
PROCEDURE PrintPaidSummary :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISPLAY STREAM R-STREAM
           "" SKIP
           "LEGEND: E= Evaluation, S=Settlement, X=Expert fees, L=Legal fees, R=Recovery" SKIP
           "        K#nnnn = Cancelled by Transaction Reference nnnn." 
      WITH FRAME Lgnd-DETAIL DOWN NO-BOX STREAM-IO WIDTH 220.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProductRcvTotals MAIN-FRAME 
PROCEDURE ProductRcvTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Print   AS LOG   NO-UNDO.
ASSIGN LL_Print = NOT LL_PrintAll OR LL_PrintDetails.

    IF iDirect > 0 THEN DO:
       FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Src_of_Bus = "1".
       DO i = 1 TO 2:
          ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1]
                 T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1]
                 T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1]
                 T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1]
                 T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1]
                 T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1]
                 T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1]
                 T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1]
                 T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1]
                 T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1]. /* - LD_DRcvOS[i + 1]. */
       END.
       ASSIGN T-OSCLAIM.NbrClaims = iDirect.
    END.
    IF iAccepted > 0 THEN DO:
       FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Src_of_Bus = "2".
       DO i = 1 TO 2:
          ASSIGN T-OSCLAIM.ClmEval[i] = LD_AClmEval[i + 1]
                 T-OSCLAIM.FeeEval[i] = LD_AFeeEval[i + 1]
                 T-OSCLAIM.RcvEval[i] = LD_ARcvEval[i + 1]
                 T-OSCLAIM.ClmPaid[i] = LD_AClmPaid[i + 1]
                 T-OSCLAIM.FeePaid[i] = LD_AFeePaid[i + 1]
                 T-OSCLAIM.RcvPaid[i] = LD_ARcvPaid[i + 1]
                 T-OSCLAIM.ClmOS  [i] = LD_AClmOS  [i + 1]
                 T-OSCLAIM.FeeOS  [i] = LD_AFeeOS  [i + 1]
                 T-OSCLAIM.RcvOS  [i] = LD_ARcvOS  [i + 1]
                 T-OSCLAIM.TotalOS[i] = LD_AClmOS[i + 1] + LD_AFeeOS[i + 1]. /* - LD_ARcvOS[i + 1]. */
       END.
       ASSIGN T-OSCLAIM.NbrClaims = iAccepted.
    END.
    FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                     AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                     AND T-OSCLAIM.Src_of_Bus = "3".
    DO i = 1 TO 2:
       ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1] + LD_AClmEval[i + 1]
              T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1] + LD_AFeeEval[i + 1]
              T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1] + LD_ARcvEval[i + 1]
              T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1] + LD_AClmPaid[i + 1]
              T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1] + LD_AFeePaid[i + 1]
              T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1] + LD_ARcvPaid[i + 1]
              T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1] + LD_AClmOS  [i + 1]
              T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1] + LD_AFeeOS  [i + 1]
              T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1] + LD_ARcvOS  [i + 1]
              T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1] + /* - LD_DRcvOS[i + 1] + */
                                     LD_AClmOS[i + 1] + LD_AFeeOS[i + 1].  /* - LD_ARcvOS[i + 1]. */
    END.
    ASSIGN T-OSCLAIM.NbrClaims = iDirect + iAccepted.
    IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
       ASSIGN LI_Page = LI_Page + 1.
       IF LL_Print THEN PAGE STREAM R-STREAM.
    END.
    IF LL_Print THEN
       DISPLAY STREAM R-STREAM
            "" SKIP
            "O/S RECOVERIES  J O U R N A L   S U M M A R Y" SKIP(1)
          WITH FRAME PROD-HDR NO-BOX NO-LABELS STREAM-IO WIDTH 220.
    FOR EACH T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                         AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal  NO-LOCK:
        IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
           ASSIGN LI_Page = LI_Page + 1.
           IF LL_Print THEN PAGE STREAM R-STREAM.
        END.

        ASSIGN LC_Work = ENTRY(INTEGER(T-OSCLAIM.Src_of_Bus),"Direct,Accepted,Total").
        
        DO i = 1 TO 2:
           IF LL_Print THEN DO:
             DISPLAY STREAM R-STREAM
               LC_Work                 COLUMN-LABEL "Src(Bus)"   FORMAT "X(8)" WHEN i = 1
               T-OSCLAIM.NbrClaims     COLUMN-LABEL "#Claims"    FORMAT ">>>,>>>" WHEN i = 1
               (IF i = 1 THEN LC_CYCode[1] ELSE LC_CYCode[INTEGER(cCCur)]) 
                                       COLUMN-LABEL "C/Y"      FORMAT "X(4)"
               T-OSCLAIM.ClmEval[i]    COLUMN-LABEL "Total Claim Amt" FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.ClmPaid[i]    COLUMN-LABEL "Claim Paid Amt"  FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.ClmOS  [i]    COLUMN-LABEL "O/S Claim Amt"   FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.FeeEval[i]    COLUMN-LABEL "Total Fees Amt"  FORMAT "->>>,>>>,>>9.99<"
            /* T-OSCLAIM.FeePaid[i]    COLUMN-LABEL "Fees Paid Amt"   FORMAT "->>>,>>>,>>9.99<" */
               T-OSCLAIM.FeeOS  [i]    COLUMN-LABEL "O/S Fees Amt"    FORMAT "->>>,>>>,>>9.99<"
               T-OSCLAIM.RcvEval[i]    COLUMN-LABEL "Recovery Eval"   FORMAT "->,>>>,>>>,>>9.99<" 
               T-OSCLAIM.RcvPaid[i]    COLUMN-LABEL "Recovered Amt"   FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.RcvOS  [i]    COLUMN-LABEL "O/S Recovery"    FORMAT "->,>>>,>>>,>>9.99<"
              WITH FRAME PROD-TOTALS DOWN NO-BOX STREAM-IO WIDTH 220.
              DOWN STREAM R-STREAM 1 WITH FRAME PROD-TOTALS.
           END.
        END.
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProductTotals MAIN-FRAME 
PROCEDURE ProductTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Print   AS LOG   NO-UNDO.
ASSIGN LL_Print = NOT LL_PrintAll OR LL_PrintDetails.

    IF iDirect > 0 THEN DO:
       FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Src_of_Bus = "1".
       DO i = 1 TO 2:
          ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1]
                 T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1]
                 T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1]
                 T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1]
                 T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1]
                 T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1]
                 T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1]
                 T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1]
                 T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1]
                 T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1]. /* - LD_DRcvOS[i + 1]. */
       END.
       ASSIGN T-OSCLAIM.NbrClaims = iDirect.
    END.
    IF iAccepted > 0 THEN DO:
       FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Src_of_Bus = "2".
       DO i = 1 TO 2:
          ASSIGN T-OSCLAIM.ClmEval[i] = LD_AClmEval[i + 1]
                 T-OSCLAIM.FeeEval[i] = LD_AFeeEval[i + 1]
                 T-OSCLAIM.RcvEval[i] = LD_ARcvEval[i + 1]
                 T-OSCLAIM.ClmPaid[i] = LD_AClmPaid[i + 1]
                 T-OSCLAIM.FeePaid[i] = LD_AFeePaid[i + 1]
                 T-OSCLAIM.RcvPaid[i] = LD_ARcvPaid[i + 1]
                 T-OSCLAIM.ClmOS  [i] = LD_AClmOS  [i + 1]
                 T-OSCLAIM.FeeOS  [i] = LD_AFeeOS  [i + 1]
                 T-OSCLAIM.RcvOS  [i] = LD_ARcvOS  [i + 1]
                 T-OSCLAIM.TotalOS[i] = LD_AClmOS[i + 1] + LD_AFeeOS[i + 1]. /* - LD_ARcvOS[i + 1]. */
       END.
       ASSIGN T-OSCLAIM.NbrClaims = iAccepted.
    END.
    FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                     AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                     AND T-OSCLAIM.Src_of_Bus = "3".
    DO i = 1 TO 2:
       ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1] + LD_AClmEval[i + 1]
              T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1] + LD_AFeeEval[i + 1]
              T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1] + LD_ARcvEval[i + 1]
              T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1] + LD_AClmPaid[i + 1]
              T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1] + LD_AFeePaid[i + 1]
              T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1] + LD_ARcvPaid[i + 1]
              T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1] + LD_AClmOS  [i + 1]
              T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1] + LD_AFeeOS  [i + 1]
              T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1] + LD_ARcvOS  [i + 1]
              T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1] + /* - LD_DRcvOS[i + 1] + */
                                     LD_AClmOS[i + 1] + LD_AFeeOS[i + 1].  /* - LD_ARcvOS[i + 1]. */
    END.
    ASSIGN T-OSCLAIM.NbrClaims = iDirect + iAccepted.
    IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
       ASSIGN LI_Page = LI_Page + 1.
       IF LL_Print THEN PAGE STREAM R-STREAM.
    END.
    IF LL_Print THEN
       DISPLAY STREAM R-STREAM
            "" SKIP
            "C L A I M   J O U R N A L   S U M M A R Y" SKIP(1)
          WITH FRAME PROD-HDR NO-BOX NO-LABELS STREAM-IO WIDTH 220.
    FOR EACH T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                         AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal  NO-LOCK:
        IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
           ASSIGN LI_Page = LI_Page + 1.
           IF LL_Print THEN PAGE STREAM R-STREAM.
        END.

        ASSIGN LC_Work = ENTRY(INTEGER(T-OSCLAIM.Src_of_Bus),"Direct,Accepted,Total").
        
        DO i = 1 TO 2:
           IF LL_Print THEN DO:
             DISPLAY STREAM R-STREAM
               LC_Work                 COLUMN-LABEL "Src(Bus)"   FORMAT "X(8)" WHEN i = 1
               T-OSCLAIM.NbrClaims     COLUMN-LABEL "#Claims"    FORMAT ">>>,>>>" WHEN i = 1
               (IF i = 1 THEN LC_CYCode[1] ELSE LC_CYCode[INTEGER(cCCur)]) 
                                       COLUMN-LABEL "C/Y"      FORMAT "X(4)"
               T-OSCLAIM.ClmEval[i]    COLUMN-LABEL "Total Claim Amt" FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.ClmPaid[i]    COLUMN-LABEL "Claim Paid Amt"  FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.ClmOS  [i]    COLUMN-LABEL "O/S Claim Amt"   FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.FeeEval[i]    COLUMN-LABEL "Total Fees Amt"  FORMAT "->>>,>>>,>>9.99<"
               T-OSCLAIM.FeePaid[i]    COLUMN-LABEL "Fees Paid Amt"   FORMAT "->>>,>>>,>>9.99<"
               T-OSCLAIM.FeeOS  [i]    COLUMN-LABEL "O/S Fees Amt"    FORMAT "->>>,>>>,>>9.99<"
            /* T-OSCLAIM.RcvEval[i]    COLUMN-LABEL "Recovery Eval"   FORMAT "->,>>>,>>>,>>9.99<" */
               T-OSCLAIM.RcvPaid[i]    COLUMN-LABEL "Recovered Amt"   FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.RcvOS  [i]    COLUMN-LABEL "O/S Recovery"    FORMAT "->,>>>,>>>,>>9.99<"
              WITH FRAME PROD-TOTALS DOWN NO-BOX STREAM-IO WIDTH 220.
              DOWN STREAM R-STREAM 1 WITH FRAME PROD-TOTALS.
           END.
        END.
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ProductTrnTotals MAIN-FRAME 
PROCEDURE ProductTrnTotals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Print   AS LOG   NO-UNDO.
ASSIGN LL_Print = NOT LL_PrintAll OR LL_PrintDetails.

    IF iDirect > 0 THEN DO:
       FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Src_of_Bus = "1".
       DO i = 1 TO 2:
          ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1]
                 T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1]
                 T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1]
                 T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1]
                 T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1]
                 T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1]
                 T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1]
                 T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1]
                 T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1]
                 T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1]. /* - LD_DRcvOS[i + 1]. */
       END.
       ASSIGN T-OSCLAIM.NbrClaims = iDirect.
    END.
    IF iAccepted > 0 THEN DO:
       FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                        AND T-OSCLAIM.Src_of_Bus = "2".
       DO i = 1 TO 2:
          ASSIGN T-OSCLAIM.ClmEval[i] = LD_AClmEval[i + 1]
                 T-OSCLAIM.FeeEval[i] = LD_AFeeEval[i + 1]
                 T-OSCLAIM.RcvEval[i] = LD_ARcvEval[i + 1]
                 T-OSCLAIM.ClmPaid[i] = LD_AClmPaid[i + 1]
                 T-OSCLAIM.FeePaid[i] = LD_AFeePaid[i + 1]
                 T-OSCLAIM.RcvPaid[i] = LD_ARcvPaid[i + 1]
                 T-OSCLAIM.ClmOS  [i] = LD_AClmOS  [i + 1]
                 T-OSCLAIM.FeeOS  [i] = LD_AFeeOS  [i + 1]
                 T-OSCLAIM.RcvOS  [i] = LD_ARcvOS  [i + 1]
                 T-OSCLAIM.TotalOS[i] = LD_AClmOS[i + 1] + LD_AFeeOS[i + 1]. /* - LD_ARcvOS[i + 1]. */
       END.
       ASSIGN T-OSCLAIM.NbrClaims = iAccepted.
    END.
    FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                     AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal
                     AND T-OSCLAIM.Src_of_Bus = "3".
    DO i = 1 TO 2:
       ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1] + LD_AClmEval[i + 1]
              T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1] + LD_AFeeEval[i + 1]
              T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1] + LD_ARcvEval[i + 1]
              T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1] + LD_AClmPaid[i + 1]
              T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1] + LD_AFeePaid[i + 1]
              T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1] + LD_ARcvPaid[i + 1]
              T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1] + LD_AClmOS  [i + 1]
              T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1] + LD_AFeeOS  [i + 1]
              T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1] + LD_ARcvOS  [i + 1]
              T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1] + /* - LD_DRcvOS[i + 1] + */
                                     LD_AClmOS[i + 1] + LD_AFeeOS[i + 1].  /* - LD_ARcvOS[i + 1]. */
    END.
    ASSIGN T-OSCLAIM.NbrClaims = iDirect + iAccepted.
    IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
       ASSIGN LI_Page = LI_Page + 1.
       IF LL_Print THEN PAGE STREAM R-STREAM.
    END.
    IF LL_Print THEN
       DISPLAY STREAM R-STREAM
            "" SKIP
            "C L A I M   J O U R N A L   S U M M A R Y" SKIP(1)
          WITH FRAME PROD-HDR NO-BOX NO-LABELS STREAM-IO WIDTH 220.
    FOR EACH T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = CLAIMS.Sub_Journal
                         AND T-OSCLAIM.Product    = CLAIMS.Sub_Journal  NO-LOCK:
        IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
           ASSIGN LI_Page = LI_Page + 1.
           IF LL_Print THEN PAGE STREAM R-STREAM.
        END.

        ASSIGN LC_Work = ENTRY(INTEGER(T-OSCLAIM.Src_of_Bus),"Direct,Accepted,Total").
        
        DO i = 1 TO 2:
           IF LL_Print THEN DO:
             DISPLAY STREAM R-STREAM
               LC_Work                 COLUMN-LABEL "Src(Bus)"   FORMAT "X(8)" WHEN i = 1
               T-OSCLAIM.NbrClaims     COLUMN-LABEL "#Trans"    FORMAT ">>>,>>>" WHEN i = 1
               (IF i = 1 THEN LC_CYCode[1] ELSE LC_CYCode[INTEGER(cCCur)]) 
                                       COLUMN-LABEL "C/Y"      FORMAT "X(4)"
               T-OSCLAIM.ClmEval[i]    COLUMN-LABEL "Claim Evaluations" FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.ClmPaid[i]    COLUMN-LABEL "Claim Settlements"  FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.FeeEval[i]    COLUMN-LABEL "Fees Evaluations"  FORMAT "->>>,>>>,>>9.99<"
               T-OSCLAIM.FeePaid[i]    COLUMN-LABEL "Fees Settlements"   FORMAT "->>>,>>>,>>9.99<"
               T-OSCLAIM.RcvEval[i]    COLUMN-LABEL "Recovery Evaluations"   FORMAT "->,>>>,>>>,>>9.99<"
               T-OSCLAIM.RcvPaid[i]    COLUMN-LABEL "Recovered Amounts"   FORMAT "->,>>>,>>>,>>9.99<"
              WITH FRAME PROD-TOTALS DOWN NO-BOX STREAM-IO WIDTH 220.
              DOWN STREAM R-STREAM 1 WITH FRAME PROD-TOTALS.
           END.
        END.
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate MAIN-FRAME 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_PrintAll LL_PrintDetails LC_Print LI_PageSize.
   IF LC_Print = "1" THEN DO:
      ASSIGN LD_ToDate
             LC_FileName = GC_Dir + "OSClaimOJ.prn".
      IF LD_ToDate > TODAY THEN DO:
         MESSAGE "Invalid Date - How do you expect me to know?" SKIP(1)
                 "Anyway,  your license  does  not  include the" SKIP
                 "         Claims Predictions Module." SKIP(1)
            VIEW-AS ALERT-BOX ERROR
           TITLE "Correct & Retry Please".
         APPLY "ENTRY" TO LD_ToDate.
         RETURN "ERROR".
      END.
      RUN PrintOSClaims.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      RETURN "".
   END.
   IF LC_Print = "4" THEN DO:
      ASSIGN LC_FileName = GC_Dir + "OSRcvrOJ.prn".
      RUN PrintOSRecoveries.
      IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      RETURN "".
   END.

   ASSIGN LD_FromDate 
          LD_ToDate.   
   IF LD_FromDate = ? OR
      LD_ToDate = ? OR 
      (LD_FromDate > LD_ToDate) THEN DO:
      MESSAGE "Invalid Dates Range!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Correct and Retry".
      APPLY "ENTRY" TO LD_FromDate.
      RETURN "ERROR".
   END.
   IF LD_ToDate > TODAY THEN DO:
      MESSAGE "Invalid Date - How do you expect me to know?" SKIP(1)
              "Anyway,  your license  does  not  include the" SKIP
              "         Claims Predictions Module." SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Correct and Retry".
      APPLY "ENTRY" TO LD_ToDate.      
      RETURN "ERROR".
   END.
   IF LC_Print = "2" THEN DO:
      ASSIGN LC_TrnCode
             LL_PrintDetails = yes
             LC_FileName = GC_Dir + "ClmTrn.prn".
      DISPLAY LL_PrintDetails WITH FRAME MAIN-FRAME.
      RUN PrintPaidClaims.
   END.
   ELSE DO:
      ASSIGN LC_FileName = GC_Dir + "DeclClm.prn".
      RUN PrintDeclaredClaims.
   END.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

