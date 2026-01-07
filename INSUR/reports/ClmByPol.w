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

DEF VAR LD_CYRate      AS DEC   EXTENT 99 NO-UNDO.
DEF VAR LD_CCRate      AS DEC   EXTENT 99 NO-UNDO.
DEF VAR LC_CYCode      AS CHAR  EXTENT 99 NO-UNDO.
DEF VAR LI_RoundTo     AS INT   EXTENT 99 NO-UNDO.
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
DEF VAR LL_Flag        AS LOG INIT ?      NO-UNDO.
DEF VAR LI_Value       AS INT             NO-UNDO.
DEF VAR LD_Date        AS DATE            NO-UNDO.
DEF VAR LD_Date-2      AS DATE            NO-UNDO.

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

DEF STREAM R-STREAM.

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
        STRING(TODAY,"99/99/9999") FORMAT "X(10)"
      "Page:"                       AT 151
      STRING(LI_Page,">>,>>9")      TO 166 FORMAT "X(6)" SKIP
     "Product:" AT 71 
        LC_ProdDesc FORMAT "X(70)" SKIP(1)
   WITH FRAME Hdr-Frame PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODUCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODUCT.Product PRODUCT.Prod_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODUCT NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODUCT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_OK LL_PrintAll LL_PrintDetails MAIN-BRW ~
LI_PageSize 
&Scoped-Define DISPLAYED-OBJECTS LL_PrintAll LL_PrintDetails LI_PageSize 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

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
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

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

DEFINE VARIABLE LI_PageSize AS INTEGER INITIAL 88 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Lazer Page", 66,
"Lineflow Page", 88
     SIZE 18 BY 2.14 TOOLTIP "Print on?"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LL_PrintAll AS LOGICAL INITIAL no 
     LABEL "&Print All Products Bordereaux" 
     VIEW-AS TOGGLE-BOX
     SIZE 31.8 BY .81
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LL_PrintDetails AS LOGICAL INITIAL yes 
     LABEL "Print &Details" 
     VIEW-AS TOGGLE-BOX
     SIZE 15.6 BY .81
     FGCOLOR 1  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      PRODUCT.Product FORMAT "X(6)"
      PRODUCT.Prod_Desc COLUMN-LABEL "Insurance Product" FORMAT "X(60)"
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 71.8 BY 11.52
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Print AT ROW 1 COL 81
     Btn_OK AT ROW 1 COL 86.6
     LL_PrintAll AT ROW 1.38 COL 1.8
     LL_PrintDetails AT ROW 1.48 COL 58
     MAIN-BRW AT ROW 2.57 COL 1.4
     LI_PageSize AT ROW 2.67 COL 74 NO-LABEL
     REP-MSG1 AT ROW 14.29 COL 8.2 COLON-ALIGNED
     REP-MSG2 AT ROW 15.38 COL 8.2 COLON-ALIGNED
     SPACE(19.79) SKIP(0.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Statistics Claims Bordereaux by Insurance Product".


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
/* BROWSE-TAB MAIN-BRW LL_PrintDetails MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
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
     _TblList          = "ims.PRODUCT"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.PRODUCT.Product
"PRODUCT.Product" ? "X(6)" "character" ? ? ? ? ? ? no ?
     _FldNameList[2]   > ims.PRODUCT.Prod_Desc
"PRODUCT.Prod_Desc" "Insurance Product" "X(60)" "character" ? ? 4 ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Statistics Claims Bordereaux by Insurance Product */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Statistics Claims Bordereaux by Insurance Product */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print MAIN-FRAME
ON CHOOSE OF Btn_Print IN FRAME MAIN-FRAME /* Print */
DO:
   RUN PrintList.
   IF RETURN-VALUE = "" THEN DO:
      RUN util\ViewFilD.w (LC_FileName).
   END.
   APPLY "ENTRY" TO MAIN-BRW.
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


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE PRODUCT THEN DO:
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
   ASSIGN LC_FileName = GC_Dir + "OSClaims.prn".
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
  DISPLAY LL_PrintAll LL_PrintDetails LI_PageSize 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_OK LL_PrintAll LL_PrintDetails MAIN-BRW LI_PageSize 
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
          LC_ProdDesc = "ALL PRODUCTS".
   PAGE STREAM R-STREAM.
   FOR EACH T-OSCLAIM NO-LOCK,
       EACH ACCDEST OF T-OSCLAIM NO-LOCK,
       EACH PRODUCT OF T-OSCLAIM NO-LOCK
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
               PRODUCT.Product         COLUMN-LABEL "P R"        FORMAT "X(3)"  
                                         WHEN (FIRST-OF(T-OSCLAIM.Product) OR LL_NewPage) AND (i = 1)
               PRODUCT.Prod_Desc       COLUMN-LABEL "O D U C T"  FORMAT "X(19)"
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
    ASSIGN LD_CYRate [i] = LD_Work
           LI_RoundTo[i] = CURRENCY.Nbr_Dec.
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintList MAIN-FRAME 
PROCEDURE PrintList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_PrintAll LL_PrintDetails LI_PageSize
          LL_Work = no.
   IF LL_PrintAll THEN DO:
      ASSIGN LC_FromProduct = ""
             LC_ToProduct   = "___"
             LL_FLAG        = TRUE.
      MESSAGE "Print ALL Products Statistics Claims Bordereaux?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
   END.
   ELSE DO:
      run insur\REPORTS\ClmInpInt.w(input "Policy No: ", input "Statistics Claims for Policy... " , input ">>>>>>>>9", input "You may enter the Policy No desired, or 0 to Print all Policies concerning this Product. ",INPUT PRODUCT.Product,INPUT-OUTPUT LL_FLAG,input-output LI_Value,INPUT-OUTPUT LD_DATE,INPUT-OUTPUT LD_DATE-2 ) .
      ASSIGN LC_FromProduct = PRODUCT.Product
             LC_ToProduct   =  PRODUCT.Product.
      IF LL_FLAG <> ? and LI_VALUE <> 0 THEN
        MESSAGE "Print Statistics Claims Bordereau for " PRODUCT.Product "/" LI_VALUE "?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work.
      ELSE 
        IF LL_FLAG <> ? and LI_VALUE = 0 THEN   
        MESSAGE "Print Statistics Claims Bordereau for all " PRODUCT.Prod_Desc "?" SKIP(1)
           VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm..."
         UPDATE LL_Work.      
   END.

   IF NOT LL_Work THEN RETURN "ERROR".
FOR EACH T-OSCLAIM:
    DELETE T-OSCLAIM.
END.
DISABLE LL_PrintAll LL_PrintDetails LI_PageSize MAIN-BRW Btn_Print Btn_OK
   WITH FRAME MAIN-FRAME.
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) PAGED PAGE-SIZE VALUE(LI_PageSize).
VIEW STREAM R-STREAM FRAME Hdr-FRAME.

FOR EACH PRODUCT  WHERE PRODUCT.Product >= LC_FromProduct
                    AND PRODUCT.Product <= LC_ToProduct NO-LOCK,
    EACH CLAIMS   WHERE CLAIMS.Product = PRODUCT.Product
                    AND ( (CLAIMS.Policy_No = LI_VALUE AND NOT LL_FLAG ) OR LL_FLAG ) 
                    AND ( LD_DATE = ? OR (CLAIMS.DateOccured >= LD_DATE AND CLAIMS.DateOccured <= LD_DATE-2 ) ) 
                        USE-INDEX CLMBYPOL NO-LOCK,
    EACH POLCOM   WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo  NO-LOCK,
    EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK
    BREAK BY PRODUCT.Product
          BY CLAIMS.Policy_No:

    IF FIRST-OF(PRODUCT.Product) THEN DO:
       ASSIGN LD_DClmEval = 0  LD_DFeeEval = 0  LD_DRcvEval = 0
              LD_DClmPaid = 0  LD_DFeePaid = 0  LD_DRcvPaid = 0
              LD_DClmOS   = 0  LD_DFeeOS   = 0  LD_DRcvOS   = 0  LD_DOSAmount = 0
              LD_AClmEval = 0  LD_AFeeEval = 0  LD_ARcvEval = 0
              LD_AClmPaid = 0  LD_AFeePaid = 0  LD_ARcvPaid = 0
              LD_AClmOS   = 0  LD_AFeeOS   = 0  LD_ARcvOS   = 0  LD_AOSAmount = 0
              LI_Page     = 1  iDirect     = 0  iAccepted   = 0
              LC_ProdDesc = PRODUCT.Product + " - " + PRODUCT.Prod_Desc
              REP-MSG1 = PRODUCT.Prod_Desc.
       DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
       PAGE STREAM R-STREAM.
       DO i = 1 TO 3:
          CREATE T-OSCLAIM.
          ASSIGN T-OSCLAIM.Acc_Dest   = PRODUCT.Acc_Dest
                 T-OSCLAIM.Product    = PRODUCT.Product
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
    IF LL_PrintDetails THEN
       DISPLAY STREAM R-STREAM
            CLAIMS.Product + "/" + TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                                    COLUMN-LABEL "Policy No"    FORMAT "X(12)"
            STRING(POLCOM.OldSystem,"*/") NO-LABEL FORMAT "X"
            CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + 
              TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9"))
                                    COLUMN-LABEL "Claim Off. No" FORMAT "X(16)"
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
       WITH FRAME OS-DETAIL DOWN NO-BOX STREAM-IO WIDTH 220.
    IF LAST-OF(PRODUCT.Product) THEN DO:
       RUN ProductTotals.
    END.
END.
IF LL_PrintAll THEN 
   RUN GeneralTotals.

OUTPUT STREAM R-STREAM CLOSE.
REP-MSG1 = "Printing Done.".
HIDE REP-MSG2 IN FRAME MAIN-FRAME.
DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
ENABLE LL_PrintAll LL_PrintDetails LI_PageSize MAIN-BRW Btn_Print Btn_OK
  WITH FRAME MAIN-FRAME.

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

/*    IF iDirect > 0 THEN DO:
 *        FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = PRODUCT.Acc_Dest
 *                         AND T-OSCLAIM.Product    = PRODUCT.Product
 *                         AND T-OSCLAIM.Src_of_Bus = "1".
 *        DO i = 1 TO 2:
 *           ASSIGN T-OSCLAIM.ClmEval[i] = LD_DClmEval[i + 1]
 *                  T-OSCLAIM.FeeEval[i] = LD_DFeeEval[i + 1]
 *                  T-OSCLAIM.RcvEval[i] = LD_DRcvEval[i + 1]
 *                  T-OSCLAIM.ClmPaid[i] = LD_DClmPaid[i + 1]
 *                  T-OSCLAIM.FeePaid[i] = LD_DFeePaid[i + 1]
 *                  T-OSCLAIM.RcvPaid[i] = LD_DRcvPaid[i + 1]
 *                  T-OSCLAIM.ClmOS  [i] = LD_DClmOS  [i + 1]
 *                  T-OSCLAIM.FeeOS  [i] = LD_DFeeOS  [i + 1]
 *                  T-OSCLAIM.RcvOS  [i] = LD_DRcvOS  [i + 1]
 *                  T-OSCLAIM.TotalOS[i] = LD_DClmOS[i + 1] + LD_DFeeOS[i + 1]. /* - LD_DRcvOS[i + 1]. */
 *        END.
 *        ASSIGN T-OSCLAIM.NbrClaims = iDirect.
 *     END.
 *     IF iAccepted > 0 THEN DO:
 *        FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = PRODUCT.Acc_Dest
 *                         AND T-OSCLAIM.Product    = PRODUCT.Product
 *                         AND T-OSCLAIM.Src_of_Bus = "2".
 *        DO i = 1 TO 2:
 *           ASSIGN T-OSCLAIM.ClmEval[i] = LD_AClmEval[i + 1]
 *                  T-OSCLAIM.FeeEval[i] = LD_AFeeEval[i + 1]
 *                  T-OSCLAIM.RcvEval[i] = LD_ARcvEval[i + 1]
 *                  T-OSCLAIM.ClmPaid[i] = LD_AClmPaid[i + 1]
 *                  T-OSCLAIM.FeePaid[i] = LD_AFeePaid[i + 1]
 *                  T-OSCLAIM.RcvPaid[i] = LD_ARcvPaid[i + 1]
 *                  T-OSCLAIM.ClmOS  [i] = LD_AClmOS  [i + 1]
 *                  T-OSCLAIM.FeeOS  [i] = LD_AFeeOS  [i + 1]
 *                  T-OSCLAIM.RcvOS  [i] = LD_ARcvOS  [i + 1]
 *                  T-OSCLAIM.TotalOS[i] = LD_AClmOS[i + 1] + LD_AFeeOS[i + 1]. /* - LD_ARcvOS[i + 1]. */
 *        END.
 *        ASSIGN T-OSCLAIM.NbrClaims = iAccepted.
 *     END.*/
    FIND T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = PRODUCT.Acc_Dest
                     AND T-OSCLAIM.Product    = PRODUCT.Product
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
            "P R O D U C T   S U M M A R Y" SKIP(1)
          WITH FRAME PROD-HDR NO-BOX NO-LABELS STREAM-IO WIDTH 220.
    FOR EACH T-OSCLAIM WHERE T-OSCLAIM.Acc_Dest   = PRODUCT.Acc_Dest
                         AND T-OSCLAIM.Product    = PRODUCT.Product 
                         AND T-OSCLAIM.Src_of_Bus = "3" NO-LOCK:
        IF LINE-COUNTER(R-STREAM) > (LI_PageSize - 9) THEN DO:
           ASSIGN LI_Page = LI_Page + 1.
           IF LL_Print THEN PAGE STREAM R-STREAM.
        END.

        ASSIGN LC_Work = ENTRY(INTEGER(T-OSCLAIM.Src_of_Bus),"Direct,Accepted,Total").
        
        DO i = 1 TO 2:
           IF LL_Print THEN 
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
           IF LL_Print THEN 
              DOWN STREAM R-STREAM 1 WITH FRAME PROD-TOTALS.
        END.
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


