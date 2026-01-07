&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\claims\LifeStats01.w
  Description: Sum at Risk Statistics
------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&ELSE
{incl\UIBisRUN.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Work     AS INT  NO-UNDO.
DEF VAR LL_Work     AS LOG  NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LD_Date     AS DATE NO-UNDO.
DEF VAR LC_CCDesc   AS CHAR NO-UNDO.
DEF VAR LC_CCShort  AS CHAR NO-UNDO.
DEF VAR LL_CanSaveAges AS LOG NO-UNDO.
DEF VAR LL_Error    AS LOG  NO-UNDO.
DEF VAR LL_Running  AS LOG  NO-UNDO.
DEF VAR LL_Stopped  AS LOG  NO-UNDO.

DEF VAR LC_CCCur    AS CHAR NO-UNDO.
DEF VAR LD_CYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CCRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LD_CurRate  AS DEC DECIMALS 6 NO-UNDO.
DEF VAR LI_CCDec    AS INT  NO-UNDO.

DEF VAR i           AS INT  NO-UNDO.
DEF VAR iCur        AS INT  NO-UNDO.

DEF VAR cProdList   AS CHAR NO-UNDO.
DEF VAR cProductsList AS CHAR NO-UNDO.

DEF VAR dCYRates    AS DEC  DECIMALS 6 NO-UNDO   EXTENT 99.

DEF VAR iXLSNRec    AS INT  NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files    AS CHAR NO-UNDO.
DEF VAR iXNRec      AS INT  NO-UNDO.
DEF VAR iPnRec      AS INT  NO-UNDO.

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.
DEF STREAM E-STREAM.

DEF TEMP-TABLE T-SAR  NO-UNDO
    FIELD Product      LIKE POLCOM.Product
    FIELD Gender       AS CHAR  FORMAT "X(1)"
    FIELD Profession   AS CHAR  FORMAT "X(10)"
    FIELD Source       AS CHAR  FORMAT "X"
    FIELD NbrPolicies  AS INT   FORMAT ">>>,>>>,>>9"
    FIELD SumAtRisk    AS DEC   FORMAT ">>>,>>>,>>>,>>9"
    FIELD AnnPrm       AS DEC   FORMAT ">>>,>>>,>>>,>>9.99<" 
    INDEX T-SAR Product Gender Profession Source.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Help B_Done B_Run RB_Scope dFromSAR dToSAR ~
SEL-Products RB_Option LL_Details 
&Scoped-Define DISPLAYED-OBJECTS RB_Scope dFromSAR dToSAR SEL-Products ~
RB_Option LL_Details 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 B_Run RB_Scope B_Stop cProduct RB_Option cCover 
&Scoped-define List-3 cProduct cCover 
&Scoped-define List-4 cPolicyName cMsg1 cMsg2 
&Scoped-define List-6 B_Run RB_Scope dFromSAR dToSAR RB_Option LL_Details 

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
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Errors 
     LABEL "View Errors" 
     SIZE 14.8 BY 1.1.

DEFINE BUTTON B_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Reset 
     LABEL "Reset" 
     SIZE 12 BY 1.1 TOOLTIP "Run another Query".

DEFINE BUTTON B_Run 
     IMAGE-UP FILE "icons\run-u":U
     IMAGE-DOWN FILE "icons\run-d":U
     IMAGE-INSENSITIVE FILE "icons\run-i":U
     LABEL "Run" 
     SIZE 7.2 BY 1.62 TOOLTIP "Start Processing".

DEFINE BUTTON B_Stop 
     IMAGE-UP FILE "icons\stop-u":U
     IMAGE-DOWN FILE "icons\stop-d":U
     LABEL "Stop" 
     SIZE 7.2 BY 1.62 TOOLTIP "Stop Processing".

DEFINE VARIABLE cCoverDesc AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 23 BY 4.67
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cCover AS CHARACTER FORMAT "X(5)":U 
     LABEL "Cover" 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1.05
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE cMsg1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
      VIEW-AS TEXT 
     SIZE 73 BY .62
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cMsg2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
      VIEW-AS TEXT 
     SIZE 73 BY .62
     BGCOLOR 15 FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE cPolicyName AS CHARACTER FORMAT " X(256)":U 
     LABEL "P/Holder" 
      VIEW-AS TEXT 
     SIZE 73 BY .62
     BGCOLOR 1 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE cProduct AS CHARACTER FORMAT "XXX":U 
     VIEW-AS FILL-IN 
     SIZE 11 BY 1
     FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dFromSAR AS DECIMAL FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE dToSAR AS DECIMAL FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE iCreated AS INTEGER FORMAT ">>>,>>9":U INITIAL 0 
     LABEL "#Created" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     FGCOLOR 0  NO-UNDO.

DEFINE VARIABLE iError AS INTEGER FORMAT ">>>,>>>":U INITIAL 0 
     LABEL "#Errors" 
      VIEW-AS TEXT 
     SIZE 14 BY .62
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE RB_Option AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Total Sum at Risk", "1",
"Specific Cover", "2"
     SIZE 21.2 BY 2
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_Scope AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&All Products", "1",
"&Select Products", "2"
     SIZE 19.4 BY 2.38 TOOLTIP "Select Scope of Analysis"
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.8 BY 3.33.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 61.4 BY 11.76.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 85.8 BY 3.19.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.8 BY 1.43.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 24.8 BY 8.52.

DEFINE VARIABLE SEL-Products AS CHARACTER 
     VIEW-AS SELECTION-LIST SINGLE SORT SCROLLBAR-VERTICAL 
     SIZE 41.2 BY 6.91 TOOLTIP "Selected Life Products"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LL_Details AS LOGICAL INITIAL no 
     LABEL "Export Details" 
     VIEW-AS TOGGLE-BOX
     SIZE 17.2 BY .6
     FGCOLOR 1  NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     B_Print AT ROW 1.19 COL 69.8
     B_Help AT ROW 1.19 COL 75.8
     B_Done AT ROW 1.19 COL 81.4
     B_Errors AT ROW 1.24 COL 41.6
     B_Reset AT ROW 1.24 COL 56.8
     B_Run AT ROW 2.91 COL 79.6
     RB_Scope AT ROW 3.33 COL 28 NO-LABEL
     dFromSAR AT ROW 3.38 COL 8.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     dToSAR AT ROW 4.52 COL 8.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     B_Stop AT ROW 4.57 COL 79.6
     cProduct AT ROW 4.62 COL 45.8 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     SEL-Products AT ROW 6 COL 31.6 NO-LABEL
     RB_Option AT ROW 6.43 COL 3.8 NO-LABEL
     cCover AT ROW 8.48 COL 12.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cCoverDesc AT ROW 9.67 COL 2.6 NO-LABEL
     LL_Details AT ROW 13 COL 31.6
     cPolicyName AT ROW 14.62 COL 11.8 COLON-ALIGNED
     cMsg1 AT ROW 15.33 COL 11.8 COLON-ALIGNED
     cMsg2 AT ROW 16.05 COL 11.8 COLON-ALIGNED
     iCreated AT ROW 16.76 COL 11.8 COLON-ALIGNED
     iError AT ROW 16.76 COL 70.8 COLON-ALIGNED
     RECT-6 AT ROW 1.1 COL 40.8
     " Sum at Risk Statistics" VIEW-AS TEXT
          SIZE 31 BY .81 AT ROW 1.33 COL 1.8
          FONT 23
     " Sum at Risk /USD" VIEW-AS TEXT
          SIZE 19 BY .62 AT ROW 2.52 COL 3
     " Scope" VIEW-AS TEXT
          SIZE 7.4 BY .62 AT ROW 2.52 COL 27.2
     RECT-1 AT ROW 2.76 COL 1.8
     RECT-2 AT ROW 2.76 COL 26.2
     " Consider" VIEW-AS TEXT
          SIZE 10 BY .62 AT ROW 5.71 COL 3
     RECT-7 AT ROW 6 COL 1.8
     RECT-3 AT ROW 14.43 COL 1.8
     SPACE(0.59) SKIP(0.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Sum at Risk Statistics".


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
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON B_Errors IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       B_Errors:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

ASSIGN 
       B_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "LIFESTATS01-MAIN".

/* SETTINGS FOR BUTTON B_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Reset IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON B_Run IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR BUTTON B_Stop IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       B_Stop:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cCover IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 3                                             */
ASSIGN 
       cCover:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR EDITOR cCoverDesc IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       cCoverDesc:HIDDEN IN FRAME MAIN-FRAME           = TRUE
       cCoverDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cMsg1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cMsg2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cMsg2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cPolicyName IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       cPolicyName:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN cProduct IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE 2 3                                             */
ASSIGN 
       cProduct:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN dFromSAR IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN dToSAR IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR FILL-IN iCreated IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iCreated:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN iError IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       iError:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR TOGGLE-BOX LL_Details IN FRAME MAIN-FRAME
   6                                                                    */
/* SETTINGS FOR RADIO-SET RB_Option IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR RADIO-SET RB_Scope IN FRAME MAIN-FRAME
   2 6                                                                  */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Sum at Risk Statistics */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Sum at Risk Statistics */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-FRAME
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   IF LL_Running THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Errors
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Errors MAIN-FRAME
ON CHOOSE OF B_Errors IN FRAME MAIN-FRAME /* View Errors */
DO:
   RUN util\ViewFilD.w (GC_Dir + "SARErr.txt").
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Help MAIN-FRAME
ON CHOOSE OF B_Help IN FRAME MAIN-FRAME /* Help */
DO:
   RUN CallHelp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN ExportToExcel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reset MAIN-FRAME
ON CHOOSE OF B_Reset IN FRAME MAIN-FRAME /* Reset */
DO:
   ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   IF RB_Option = "2" THEN 
      ENABLE cCover cCoverDesc WITH FRAME MAIN-FRAME.
   IF RB_SCOPE = "2" THEN 
      ENABLE cProduct SEL-Products WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Run
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Run MAIN-FRAME
ON CHOOSE OF B_Run IN FRAME MAIN-FRAME /* Run */
DO:
   RUN ValidateData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   DISABLE {&LIST-6} WITH FRAME MAIN-FRAME.
   IF RB_Option = "2" THEN 
      DISABLE cCover cCoverDesc WITH FRAME MAIN-FRAME.
   IF RB_SCOPE = "2" THEN 
      DISABLE cProduct SEL-Products WITH FRAME MAIN-FRAME.
   ENABLE  B_Stop WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO B_Stop.
   LL_Stopped = no.
   RUN ExtractData.
   IF RETURN-VALUE <> "" THEN DO:
      ENABLE {&LIST-6} WITH FRAME MAIN-FRAME.
      RETURN NO-APPLY.
   END.
   RUN DumpTSAR.
   ASSIGN B_Print:SENSITIVE = (CAN-FIND(FIRST T-SAR NO-LOCK)).
   IF iError > 0 THEN DO:
      DISPLAY B_Errors WITH FRAME MAIN-FRAME.
      ENABLE B_Errors  WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      HIDE B_Errors IN FRAME MAIN-FRAME.
   END.
   HIDE cPolicyName cMsg1 cMsg2 IN FRAME MAIN-FRAME.
   ENABLE B_Reset WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Stop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Stop MAIN-FRAME
ON CHOOSE OF B_Stop IN FRAME MAIN-FRAME /* Stop */
DO:
   RUN StopProcess.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ENABLE B_Reset B_Print WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cCover
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cCover MAIN-FRAME
ON HELP OF cCover IN FRAME MAIN-FRAME /* Cover */
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\Coverag.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cCover MAIN-FRAME
ON LEAVE OF cCover IN FRAME MAIN-FRAME /* Cover */
DO:
   ASSIGN cCover = CAPS(cCover:SCREEN-VALUE)
          LL_Error = no.
   DISPLAY cCover WITH FRAME MAIN-FRAME.
   IF cCover = "" THEN RETURN.
   FIND COVERAGE WHERE COVERAGE.Cover = cCover NO-LOCK NO-ERROR.
   IF NOT AVAILABLE COVERAGE THEN DO:
      MESSAGE "Product" cProduct "is Not Defined!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   ASSIGN cCoverDesc = COVERAGE.Eng_Desc.
   DISPLAY cCoverDesc WITH FRAME MAIN-FRAME.
   RUN GetProducts.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cProduct MAIN-FRAME
ON HELP OF cProduct IN FRAME MAIN-FRAME
DO:
  &SCOPED-DEFINE DISPLAY-MSG   no
  {incl\FldHelp.i "help\PRODUCT.w(False, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DISPLAY-MSG   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cProduct MAIN-FRAME
ON LEAVE OF cProduct IN FRAME MAIN-FRAME
DO:
   ASSIGN cProduct = CAPS(cProduct:SCREEN-VALUE)
          LL_Error = no.
   DISPLAY cProduct WITH FRAME MAIN-FRAME.
   IF cProduct = "" THEN RETURN.
   FIND PRODUCT WHERE PRODUCT.Product = cProduct NO-LOCK NO-ERROR.
   IF AVAILABLE PRODUCT THEN DO:
      IF PRODUCT.Prod_Scod = "X" THEN DO:
         MESSAGE "Product" cProduct "is External!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
   END.
   ELSE DO:
      MESSAGE "Product" cProduct "is Not Defined!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN.
   END.
   LI_Work = NUM-ENTRIES(SEL-Products:LIST-ITEMS).
   IF LI_Work > 0 THEN DO:
      DO i = 1 TO LI_Work:
         IF cProduct = ENTRY(1,ENTRY(i,SEL-Products:LIST-ITEMS),"-") THEN DO:
            MESSAGE "Product" cProduct "-" PRODUCT.Prod_Desc "Already Selected!" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN NO-APPLY.
         END.
      END.
   END.
   SEL-Products:ADD-FIRST(cProduct + "-" + PRODUCT.Prod_Desc).
   cProductsList = cProductsList + "," + cProduct.
   DISPLAY SEL-Products WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dFromSAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dFromSAR MAIN-FRAME
ON LEAVE OF dFromSAR IN FRAME MAIN-FRAME /* From */
DO:
   ASSIGN dFromSAR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME dToSAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL dToSAR MAIN-FRAME
ON LEAVE OF dToSAR IN FRAME MAIN-FRAME /* To */
DO:
   ASSIGN dToSAR.
   IF dToSAR < dFromSAR THEN DO:
      MESSAGE "Invalid Sum at Risk Range!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Details MAIN-FRAME
ON VALUE-CHANGED OF LL_Details IN FRAME MAIN-FRAME /* Export Details */
DO:
   ASSIGN LL_Details.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Option
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Option MAIN-FRAME
ON VALUE-CHANGED OF RB_Option IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Option.
   IF RB_Option = "2" THEN DO:
      DISPLAY cCover cCoverDesc WITH FRAME MAIN-FRAME.
      ENABLE  cCover cCoverDesc WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO cCover.
   END.
   ELSE DO:
      ASSIGN cCover = "" cCoverDesc = "".
      HIDE cCover cCoverDesc IN FRAME MAIN-FRAME.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_Scope
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_Scope MAIN-FRAME
ON VALUE-CHANGED OF RB_Scope IN FRAME MAIN-FRAME
DO:
   ASSIGN RB_Scope.
   IF RB_Scope = "2" THEN DO:
      ASSIGN SEL-Products:LIST-ITEMS = ""
             cProductsList = "".
      DISPLAY cProduct SEL-Products WITH FRAME MAIN-FRAME.
      ENABLE  cProduct WITH FRAME MAIN-FRAME.
      APPLY "ENTRY" TO cProduct.
   END.
   ELSE DO:
      ASSIGN cProduct = "" SEL-Products:LIST-ITEMS = "".
      HIDE cProduct IN FRAME MAIN-FRAME.
      RUN GetProducts.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SEL-Products
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SEL-Products MAIN-FRAME
ON DELETE-CHARACTER OF SEL-Products IN FRAME MAIN-FRAME
DO:
   DEF VAR cDelete AS CHAR NO-UNDO.
   DEF VAR cEntry  AS CHAR NO-UNDO.
   
   IF NUM-ENTRIES(SEL-Products:LIST-ITEMS) > 0 THEN DO:
      ASSIGN cDelete = ENTRY(1,SEL-Products:SCREEN-VALUE, "-")
             LI_Work = NUM-ENTRIES(cProductsList)
             LC_Work = "".
      SEL-Products:DELETE(SEL-Products:SCREEN-VALUE).
      DISPLAY SEL-Products WITH FRAME MAIN-FRAME.
      DO i = 1 TO LI_Work:
         cEntry = ENTRY(i, cProductsList).
         IF cEntry <> cDelete THEN
            LC_Work = LC_Work + "," + cEntry.
      END.
      IF LC_Work <> "" THEN
         LC_Work = SUBSTR(LC_Work,2).
      cProductsList = LC_Work.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   RUN GetProducts.
   WAIT-FOR CHOOSE OF B_Done.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-FRAME 
PROCEDURE CallExcel :
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Waiting for Excel, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.
   /* Right Before Calling CreateExcel */
   ASSIGN cOrgXLS     = GetProgram ("insur\reports\SARStats.xls", GL_Develop)
          cXLSFile    = GC_Dir + "SARStats.xls"
          cXLSCaption = "Sum at Risk Statistics as at: " + STRING(TODAY,"99/99/9999")
          iXLSSetupSheet  = 5
          iHideSheetsFrom = 4
          lXLSDelFiles    = no.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME MAIN-FRAME:PARENT.
   HIDE cMsg1 IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallHelp MAIN-FRAME 
PROCEDURE CallHelp :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   RUN help\AppHelp.p (SELF:PRIVATE-DATA).
   APPLY "ENTRY" TO SELF.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CleanTempTables MAIN-FRAME 
PROCEDURE CleanTempTables :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Cleaning Data, Please Wait..."
          iCreated = 0 iError = 0.
   DISPLAY iCreated iError cMsg1 WITH FRAME MAIN-FRAME.
   SESSION:SET-WAIT-STATE("GENERAL").
   FOR EACH T-SAR:
       DELETE T-SAR.
   END.
   SESSION:SET-WAIT-STATE("").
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpTSAR MAIN-FRAME 
PROCEDURE DumpTSAR :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
OUTPUT TO VALUE(GC_Dir + "TSAR.d").
FOR EACH T-SAR:
    EXPORT T-SAR.
END.
OUTPUT CLOSE.
RETURN "".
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
  DISPLAY RB_Scope dFromSAR dToSAR SEL-Products RB_Option LL_Details 
      WITH FRAME MAIN-FRAME.
  ENABLE B_Help B_Done B_Run RB_Scope dFromSAR dToSAR SEL-Products RB_Option 
         LL_Details 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel MAIN-FRAME 
PROCEDURE ExportToExcel :
DEF VAR cFileName   AS CHAR NO-UNDO.
DEF VAR cGender     AS CHAR NO-UNDO.
DEF VAR dAvgRate    AS DEC  DECIMALS 3 NO-UNDO.
DEF VAR cProfess    AS CHAR NO-UNDO.
DEF VAR cHdr        AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN cMsg1 = "Exporting Files to Excel, Please Wait...".
   DISPLAY cMsg1 WITH FRAME MAIN-FRAME.   
   ASSIGN cFileName = GC_Dir + "SARStats.txt"
          LC_Files = cFileName
          cSheetsList = cFileName
          iXNRec = 0.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   SESSION:SET-WAIT-STATE ("GENERAL").
   FOR EACH T-SAR NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product = T-SAR.Product NO-LOCK:
       IF SUBSTR(T-SAR.Profession,1,1) = "P" THEN DO:
          RUN lib\GetProf.p (INTEGER(SUBSTR(T-SAR.Profession,2)), no, OUTPUT cProfess).
          cProfess = ENTRY(1,cProfess).
       END.
       ELSE DO:
          RUN lib\GetFull.p ("Activity", SUBSTR(T-SAR.Profession,2), "0", no, OUTPUT cProfess).
       END.
       CASE T-SAR.Gender:
            WHEN "M" THEN cGender = "Male".
            WHEN "F" THEN cGender = "Female".
            WHEN "J" THEN cGender = "Joint".
            WHEN "B" THEN cGender = "Bank".
            WHEN "I" THEN cGender = "Insurance".
            WHEN "O" THEN cGender = "Other".
            WHEN "H" THEN cGender = "Holding".
       END CASE.
       ASSIGN dAvgRate = ROUND(T-SAR.AnnPrm * 1000 / T-SAR.SumAtRisk, 3).
       EXPORT STREAM X-STREAM DELIMITER ","
              T-SAR.Product + " - " + REPLACE(PRODUCT.Prod_Desc,",", " ")
              cGender
              T-SAR.Profession + " - " + REPLACE(cProfess,","," ")
              (IF T-SAR.Source = "0" THEN "Direct" ELSE "Accepted")
              T-SAR.NbrPolicies
              T-SAR.SumAtRisk
              dAvgRate
              T-SAR.AnnPrm
              .
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   ASSIGN cFileName = GC_Dir + "SARHdr.txt".
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   EXPORT STREAM X-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM").
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_CCDesc 
          LC_CCShort
          dFromSAR
          dToSAR.
   CASE RB_Scope:
        WHEN "1" THEN ASSIGN LC_Work = "ALL PRODUCTS".
        WHEN "2" THEN ASSIGN LC_Work = "Products List...".
   END CASE.
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work.
   CASE RB_Option:
        WHEN "1" THEN ASSIGN LC_Work = "Policy Total Sum at Risk"
                             cHdr = "".
        WHEN "2" THEN ASSIGN LC_Work = "SAR of Cover: " + cCover + "-" + 
                                       REPLACE(cCoverDesc,",", " ")
                             cHdr = "".
   END CASE.
   IF LL_Stopped THEN
      cHdr = cHdr + " (STOPPED BY USER)".
   EXPORT STREAM X-STREAM DELIMITER ","
          LC_Work
          cHdr.
   OUTPUT STREAM X-STREAM CLOSE.
   
   HIDE cMsg1 IN FRAME MAIN-FRAME.
   ASSIGN cSheetsList    = GC_Dir + "SARHdr.txt" + "," + 
                           cSheetsList + "," +
                           GC_Dir + "SARList.Txt"
          cDestSheetCol  = "D,I,I" /* Destination Sheet Column */
          cXLSNRec       = "4," + 
                           TRIM(String(iXnRec,">>>>>9")) + "," +
                           TRIM(String(iPnRec,">>>>>9")).
          hXLSParentHndl = FRAME MAIN-FRAME:Handle.   
   SESSION:SET-WAIT-STATE ("").
   RUN CallExcel.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExtractData MAIN-FRAME 
PROCEDURE ExtractData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cFileName    AS CHAR NO-UNDO.
DEF VAR cListName    AS CHAR NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.
DEF VAR j            AS INT  NO-UNDO.
DEF VAR nProducts    AS INT  NO-UNDO.
DEF VAR cProfess     AS CHAR NO-UNDO.
DEF VAR cLocation    AS CHAR NO-UNDO.
DEF VAR cProdCode    AS CHAR NO-UNDO.
DEF VAR cGender      AS CHAR NO-UNDO.
DEF VAR dSAR         AS DEC  NO-UNDO.
DEF VAR dPrm         AS DEC  NO-UNDO.
DEF VAR dAvgRate     AS DEC DECIMALS 4 NO-UNDO.
DEF VAR iStrNo       AS INT  NO-UNDO.
DEF VAR iPIN         AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Stopped = no
          nProducts  = NUM-ENTRIES(cProdList)
          cMsg1 = ""
          cMsg2 = ""
          iPnRec = 0
          cFileName = GC_Dir + "SARErr.txt"
          cListName = GC_Dir + "SARList.txt".
   RUN CleanTempTables.
   OUTPUT STREAM X-STREAM TO VALUE(cFileName).
   OUTPUT STREAM R-STREAM TO VALUE(cListName).
   LL_Running = yes.
   DO i = 1 TO nProducts:
      ASSIGN cProdCode = ENTRY(i, cProdList)
             iStrNo = 0.
      IF cProdCode = "" THEN NEXT.
      POLICY-LOOP:
      FOR EACH POLCOM WHERE POLCOM.Rec_Type = "1"
                        AND POLCOM.Product  = cProdCode
                        AND INDEX("IA",POLCOM.Status_Code) > 0 
                        AND POLCOM.Expiry > TODAY NO-LOCK:
          PROCESS EVENTS.
          IF LL_Stopped THEN LEAVE POLICY-LOOP.
          RUN GetSumAtRisk (OUTPUT dSAR, OUTPUT dPrm).
          ASSIGN cPolicyName = POLCOM.PolicyName
                 cMsg1 = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) +
                         " SAR: " + TRIM(STRING(dSAR,">>>,>>>,>>9"))
                 cMsg2 = (IF LENGTH(cMsg2)< 60 THEN cMsg2 ELSE "") + ">".
          DISPLAY cPolicyName cMsg1 cMsg2
             WITH FRAME MAIN-FRAME.
          IF dSAR < dFromSAR OR
             dSAR > dToSAR THEN NEXT POLICY-LOOP.
          IF RB_Option = "1" AND
             dSAR = 0 THEN DO:
             RUN SetError ("Policy: " + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) +
                           " - SAR = Nil").
             NEXT POLICY-LOOP.
          END.
          iPIN = (IF POLCOM.InsPIN > 0 THEN POLCOM.InsPIN ELSE POLCOM.PIN).
          FIND PERSONS WHERE PERSONS.PIN = iPIN NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PERSONS THEN DO:
             RUN SetError ("Policy: " + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) +
                           " - Insured/PH: " + TRIM(STRING(iPIN)) + " was Not Found").
             NEXT POLICY-LOOP.
          END.
          IF INDEX("MF", PERSONS.Gender) > 0 THEN DO:
             cProfess = "P" + STRING(PERSONS.Prof_Code,"999999").
          END.
          ELSE DO:
             cProfess = "A" + PERSONS.BA_Code.
          END.
          cGender = PERSONS.Gender.
          IF LL_Details THEN DO:
             EXPORT STREAM R-STREAM DELIMITER ","
                    POLCOM.Product
                    POLCOM.Policy_No
                    POLCOM.PolicyName
                    STRING(POLCOM.Inception,"99/99/9999") + " - " +
                       STRING(POLCOM.Expiry, "99/99/9999")
                    (IF POLCOM.Src_of_Bus = "0" THEN "D" ELSE "A")
                    dSAR
                    dPrm
                    .
             iPnRec = iPnRec + 1.
          END.
          FIND T-SAR WHERE T-SAR.Product  = POLCOM.Product
                       AND T-SAR.Gender = cGender
                       AND T-SAR.Profession  = cProfess 
                       AND T-SAR.Source      = POLCOM.Src_of_Bus NO-ERROR.
          IF NOT AVAILABLE T-SAR THEN DO:
             CREATE T-SAR.
             ASSIGN T-SAR.Product  = POLCOM.Product
                    T-SAR.Gender = cGender
                    T-SAR.Profession  = cProfess
                    T-SAR.Source      = POLCOM.Src_of_Bus
                    iCreated = iCreated + 1.
             DISPLAY iCreated WITH FRAME MAIN-FRAME.
          END.
          ASSIGN T-SAR.NbrPolicies = T-SAR.NbrPolicies + 1
                 T-SAR.SumAtRisk   = T-SAR.SumAtRisk  + dSAR
                 T-SAR.AnnPrm      = T-SAR.AnnPrm     + dPrm.
          IF iCreated >= 100 THEN LEAVE.
      END.
   END.
   IF NOT LL_Details THEN DO:
      EXPORT STREAM R-STREAM DELIMITER ","
             ""
             0
             "No Details were Required"
             ""
             ""
             0
             0
             .
      iPnRec = iPnRec + 1.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   OUTPUT STREAM R-STREAM CLOSE.
   LL_Running = no.
   HIDE cMsg1 cMsg2 B_Stop IN FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetProducts MAIN-FRAME 
PROCEDURE GetProducts :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN SEL-Products:LIST-ITEMS = ""
          cProductsList = "".
   IF RB_Option = "1" THEN DO:
      FOR EACH PRODUCT NO-LOCK:
          IF PRODUCT.Group_Pol THEN NEXT.
          SEL-Products:ADD-FIRST(PRODUCT.Product + "-" + PRODUCT.Prod_Desc).
          cProductsList = cProductsList + "," + PRODUCT.Product.
      END.
   END. 
   ELSE DO:
      FOR EACH PRODTMPL WHERE PRODTMPL.Cover  = cCover NO-LOCK,
          EACH PRODUCT  WHERE PRODUCT.Product = PRODTMPL.Product NO-LOCK:
          IF LOOKUP(PRODUCT.Product, cProductsList) = 0 THEN DO:
             SEL-Products:ADD-FIRST(PRODUCT.Product + "-" + PRODUCT.Prod_Desc).
             cProductsList = cProductsList + "," + PRODUCT.Product.
          END.
      END.
   END.
   IF cProductsList <> "" THEN
      cProductsList = SUBSTR(cProductsList,2).
   DISPLAY SEL-Products WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetSumAtRisk MAIN-FRAME 
PROCEDURE GetSumAtRisk :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF OUTPUT PARAMETER dSAR       LIKE POLATM.SI_Amt NO-UNDO.
DEF OUTPUT PARAMETER dPrm       LIKE POLATM.AnnCvrPrem NO-UNDO.

DEF VAR dConvRate    AS DEC  DECIMALS 6  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN dSAR = 0  dPrm = 0
          dConvRate = dCYRates[INTEGER(POLCOM.Cur_Code)].
   IF RB_Option = "1" THEN DO:
      FOR EACH POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK,
          EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                          AND PRODTMPL.Str_No  = POLCOM.Str_No
                          AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK.
          dPrm = dPrm + POLATM.AnnCvrPrem.
          IF PRODTMPL.SAR_Formula = "0" THEN
             dSAR = dSAR + POLATM.SI_Amt.
      END.
       
   END.
   ELSE DO:
      FOR EACH POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo 
                          AND POLATM.Cover     = cCover NO-LOCK,
          EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                          AND PRODTMPL.Str_No  = POLCOM.Str_No
                          AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK.
          ASSIGN dPrm = POLATM.AnnCvrPrem
                 dSAR = POLATM.SI_Amt.
      END.
   END.
   ASSIGN dSAR  = ROUND(dSAR / dConvRate, 0)
          dPrm  = ROUND(dPrm / dConvRate, 0).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetError MAIN-FRAME 
PROCEDURE SetError :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER pMsg   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   iError = iError + 1.
   DISPLAY STREAM X-STREAM
           "*** ERROR ***"
           pMsg FORMAT "X(100)"
      WITH FRAME ERR-FRAME DOWN NO-LABEL STREAM-IO WIDTH 240.
   DISPLAY iError WITH FRAME MAIN-FRAME.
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
DEF VAR LD_LCRate  AS DEC DECIMALS 6 NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\CanDoIt.p ("SaRStats", "RUN", OUTPUT LL_Work).
   IF NOT LL_Work THEN DO:
      MESSAGE "You're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND FIRST SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "Could Not Find Company:" GC_CoNo "System Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   LC_CCCur = SYSENV.Budget_Cur.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = LC_CCCur NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Could Not Find Control C/Y:" LC_CCCur SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   
   ASSIGN LC_CCDesc  = CURRENCY.Cur_Desc
          LC_CCShort = CURRENCY.Cur_Short
          LI_CCDec   = CURRENCY.Nbr_Dec
          dCYRates   = 0
          LL_Work    = GL_Develop
          GL_Develop = yes.
   RUN lib\GetCYRat.p(TODAY, LC_CCCur, OUTPUT LD_CCRate).
   FOR EACH CURRENCY NO-LOCK:
       RUN lib\GetCYRat.p(TODAY, CURRENCY.Cur_Code, OUTPUT LD_LCRate).
       ASSIGN dCYRates[INTEGER(CURRENCY.Cur_Code)] = ROUND(LD_CCRate / LD_LCRate, 6).
   END.
   ASSIGN GL_Develop = LL_Work.
   CASE GC_CoDir:
        WHEN "SNA"  THEN iCur = 3.
        WHEN "NISR" THEN iCur = 3.
               OTHERWISE iCur = 3.
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE StopProcess MAIN-FRAME 
PROCEDURE StopProcess :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_Stopped = no.
   MESSAGE "ATTENTION" GC_UserID + "," SKIP(1)
           "This will STOP the Process and" SKIP
           "  Delete All Extracted Data." SKIP(1)
           "Sure you want to Stop this Process?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Stopped.
    IF LL_Stopped THEN RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData MAIN-FRAME 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR iNbr   AS INT NO-UNDO.
DEF VAR i      AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN RB_Option dFromSAR dToSAR RB_Scope.
   IF dToSAR < dFromSAR OR
      dToSAR = 0 THEN DO:
      MESSAGE "Invalid Sum at Risk Range - Please Retry!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO dFromSAR.
      RETURN "ERROR".
   END.
   ASSIGN cProdList = cProductsList.
   IF cProdList = "" THEN DO:
      MESSAGE "No Product was Selected!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO RB_Scope.
      RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


