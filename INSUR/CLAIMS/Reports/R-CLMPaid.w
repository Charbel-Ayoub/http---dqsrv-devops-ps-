&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-DLG
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-DLG 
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
DEF VAR LC_WORK         AS CHAR NO-UNDO.
DEF VAR LL_WORK         AS LOG NO-UNDO.
DEF STREAM R-STREAM.

DEF TEMP-TABLE T-CLAIM NO-UNDO
    FIELD T-ClaimNo             AS CHAR     
    FIELD T-HCP                 AS CHAR     
    FIELD T-Class               AS CHAR     
    FIELD T-Reason              AS CHAR     
    FIELD T-Admission           AS DATE FORMAT "99/99/9999"
    FIELD T-Discharge           AS DATE FORMAT "99/99/9999"
    FIELD T-PaidDate            AS DATE FORMAT "99/99/9999"
    FIELD T-Received            AS DATE FORMAT "99/99/9999"
    FIELD T-PolicyHolder        AS CHAR 
    FIELD T-ThirdParty          AS CHAR 
    FIELD T-Status              AS CHAR
    FIELD T-Cur                 AS CHAR
    FIELD T-TotalAmt            AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-PaidAmtFC           AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-PaidAmtLC           AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-ClaimAmt            AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-OSClaim             AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-FeesAmt             AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-OSFees              AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-RecoveryAmt         AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-OSRecovery          AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-ClaimedAmt          AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-SSAmt               AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-NCAmt               AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-Discount            AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-Deductible          AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-ItRecoveryAmt       AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-Physician           AS CHAR 
    INDEX T-CLAIM T-ClaimNo .

DEF VAR LC_Reason           AS CHAR NO-UNDO.
DEF VAR LC_Gender           AS CHAR NO-UNDO.
DEF VAR LI_AGe              AS INT  NO-UNDO.
DEF VAR LI_Work             AS INT  NO-UNDO.
DEF VAR LC_Disease          AS CHAR NO-UNDO.

DEF VAR LI_Hospital         AS INT  NO-UNDO.
DEF VAR LI_Doctor           AS INT  NO-UNDO.
DEF VAR LC_ClaimCode        AS CHAR NO-UNDO.
DEF VAR LD_Admission        AS DATE NO-UNDO.
DEF VAR LD_Discharge        AS DATE NO-UNDO.
DEF VAR LC_Network          AS CHAR NO-UNDO.
DEF VAR LC_Incurred         AS CHAR NO-UNDO.
DEF VAR LC_ClaimType        AS CHAR NO-UNDO.
DEF VAR LC_Reference        AS CHAR NO-UNDO.
DEF VAR LC_InsSex           AS CHAR NO-UNDO.
DEF VAR LI_InsAge           AS INT  NO-UNDO.
DEF VAR LC_ClaimedIPClass   AS CHAR NO-UNDO.
DEF VAR LL_ClaimedWithSS    AS LOG  NO-UNDO.
DEF VAR LL_PeakClaim        AS LOG  NO-UNDO.
DEF VAR LD_Received         AS DATE NO-UNDO.
DEF VAR LC_InvCur           AS CHAR NO-UNDO.
DEF VAR LD_InvToPolRate     AS DEC  NO-UNDO.
DEF VAR LL_Contract         AS LOG  NO-UNDO.
DEF VAR LC_DiscType         AS CHAR NO-UNDO.
DEF VAR LL_EPApplied        AS LOG  NO-UNDO.
DEF VAR LD_EPDiscRate       AS DEC  NO-UNDO.
DEF VAR LL_PaidByClient     AS LOG  NO-UNDO.
DEF VAR LL_UpdateDeductible AS LOG  NO-UNDO.
DEF VAR LL_SetRecovery      AS LOG  NO-UNDO.
DEF VAR LD_RecoveryPct      AS DEC  NO-UNDO.
DEF VAR LI_SExpertPIN       AS INT  NO-UNDO.
DEF VAR LD_SExpertFee       AS DEC  NO-UNDO.
DEF VAR LI_NbrDays          AS INT  NO-UNDO.
DEF VAR IBNRDays            AS INT  NO-UNDO.
DEF VAR IBNRDayCost         AS INT  NO-UNDO.
DEF VAR IBNRSSPct           AS DEC  NO-UNDO.
DEF VAR IBNRItemsList       AS CHAR NO-UNDO.
DEF VAR IBNRItemsPctList    AS CHAR NO-UNDO.
DEF VAR IBNRAmount          AS DEC  NO-UNDO.
DEF VAR LC_ClaimDist        AS CHAR NO-UNDO.
DEF VAR LL_WasExcluded      AS LOG  NO-UNDO.
DEF VAR LI_NbrClaims        AS INT  NO-UNDO.
DEF VAR LC_Show             AS CHAR NO-UNDO.
DEF VAR LL_ReadyToSettle    AS LOG  NO-UNDO.


{incl\ExcelDef.i}

DEF VAR LC_Files            AS CHAR NO-UNDO.
DEF VAR iXNRec              AS INT  NO-UNDO.


DEF VAR LD_CYRate           AS DEC   EXTENT 99 NO-UNDO.
DEF VAR LD_CCRate           AS DEC   EXTENT 99 NO-UNDO.
DEF VAR LC_CYCode           AS CHAR  EXTENT 99 NO-UNDO.
DEF VAR i                   AS INT             NO-UNDO.
DEF VAR LD_Work             AS DEC             NO-UNDO.
DEF VAR iCCur               AS INT             NO-UNDO.
DEF VAR cCCur               AS CHAR            NO-UNDO.
DEF VAR iCCRound            AS INT             NO-UNDO.
DEF VAR iLCRound            AS INT             NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-DLG
&Scoped-define BROWSE-NAME brTemp

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-CLAIM

/* Definitions for BROWSE brTemp                                        */
&Scoped-define FIELDS-IN-QUERY-brTemp T-ClaimNo T-HCP T-Class T-Reason T-PaidDate T-Admission T-Discharge T-PolicyHolder T-Status T-TotalAmt T-ThirdParty T-PaidAmtFC T-PaidAmtLC T-ClaimAmt T-OSClaim T-ClaimedAmt T-SSAmt T-NCAmt T-Discount   
&Scoped-define ENABLED-FIELDS-IN-QUERY-brTemp   
&Scoped-define SELF-NAME brTemp
&Scoped-define QUERY-STRING-brTemp FOR EACH T-CLAIM NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-brTemp OPEN QUERY {&SELF-NAME} FOR EACH T-CLAIM NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-brTemp T-CLAIM
&Scoped-define FIRST-TABLE-IN-QUERY-brTemp T-CLAIM


/* Definitions for DIALOG-BOX MAIN-DLG                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-DLG ~
    ~{&OPEN-QUERY-brTemp}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cbType cbCurrency LD_FromDate LD_ToDate ~
bProcess bSendToExcel Btn_OK brTemp RECT-6 RECT-7 
&Scoped-Define DISPLAYED-OBJECTS cbType cbCurrency LD_FromDate LD_ToDate 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetName MAIN-DLG 
FUNCTION GetName RETURNS CHARACTER
  ( PI_PIN AS INT, PC_Name AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON bProcess 
     LABEL "Process" 
     SIZE 18.2 BY 1.14.

DEFINE BUTTON bSendToExcel 
     LABEL "Send to Excel" 
     SIZE 18.2 BY 1.14.

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "OK" 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE cbCurrency AS CHARACTER FORMAT "X(256)":U 
     LABEL "Currency" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "USD","LBP" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE cbType AS CHARACTER FORMAT "X(256)":U INITIAL "IN-PATIENT Claim" 
     LABEL "Show" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "N/A","In-Patient Claim","Out-Patient Claim" 
     DROP-DOWN-LIST
     SIZE 25.8 BY 1 TOOLTIP "Select what to View"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LD_FromDate AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LD_ToDate AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 14 BY 1.05
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U INITIAL "Extracting Medical Claims. Please Wait..." 
     LABEL "Printing" 
      VIEW-AS TEXT 
     SIZE 134.6 BY 1.1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U INITIAL "Processing..." 
     LABEL "Status" 
      VIEW-AS TEXT 
     SIZE 134.6 BY 1.1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 44 BY 2.43.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 131.2 BY 3.71.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY brTemp FOR 
      T-CLAIM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE brTemp
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS brTemp MAIN-DLG _FREEFORM
  QUERY brTemp NO-LOCK DISPLAY
      T-ClaimNo       FORMAT "X(15)"                   WIDTH 15    LABEL "Claim #"
    T-HCP           FORMAT "X(100)"                  WIDTH 30    LABEL "Health Care Provider"  
    T-Class         FORMAT "X(10)"                   WIDTH 7     LABEL "Class"   
    T-Reason        FORMAT "X(50)"                   WIDTH 50    LABEL "Medical Act Code"  
    T-PaidDate      FORMAT "99/99/9999"              WIDTH 12    LABEL "Paid Date "  
    T-Admission     FORMAT "99/99/9999"              WIDTH 12    LABEL "Admission"  
    T-Discharge     FORMAT "99/99/9999"              WIDTH 12    LABEL "Discharge"  
    T-PolicyHolder  FORMAT "X(100)"                  WIDTH 40    LABEL "Policy#/Policy Holder"        
    T-Status        FORMAT "X(10)"                   WIDTH 10    LABEL "Status"              
    T-TotalAmt      FORMAT ">>>,>>>,>>>,>>9.99"      WIDTH 15    LABEL "Claim Amt"              
    T-ThirdParty    FORMAT "X(100)"                  WIDTH 40    LABEL "Third Party"
    T-PaidAmtFC     FORMAT "->>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "PaidFC Amt"              
    T-PaidAmtLC     FORMAT "->>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "PaidLC Amt"              
    T-ClaimAmt      FORMAT "->>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "Claim Amt"              
    T-OSClaim       FORMAT "->>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "O/S Claim"  
    T-ClaimedAmt    FORMAT "->>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "Claimed Amt"  
    T-SSAmt         FORMAT "->>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "SS Share"  
    T-NCAmt         FORMAT "->>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "Not Covered Amt"  
    T-Discount      FORMAT "->>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "Discount Amt"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142.6 BY 13.29 ROW-HEIGHT-CHARS .71 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-DLG
     cbType AT ROW 1.95 COL 15.4 COLON-ALIGNED HELP
          "Select Claim type"
     cbCurrency AT ROW 3.24 COL 15.4 COLON-ALIGNED
     LD_FromDate AT ROW 2.67 COL 67.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_ToDate AT ROW 2.62 COL 87 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     bProcess AT ROW 1.76 COL 115
     bSendToExcel AT ROW 3.33 COL 115
     Btn_OK AT ROW 1.29 COL 139.4
     brTemp AT ROW 5.1 COL 4.4
     REP-MSG2 AT ROW 19.91 COL 10.6 COLON-ALIGNED
     REP-MSG1 AT ROW 18.62 COL 10.4 COLON-ALIGNED
     RECT-6 AT ROW 1.95 COL 61.6
     RECT-7 AT ROW 1.14 COL 4.2
     "Paid Date" VIEW-AS TEXT
          SIZE 16.2 BY .91 AT ROW 1.48 COL 63.2
     SPACE(69.59) SKIP(18.79)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Printing Paid Medical Claims".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-DLG
   Custom                                                               */
/* BROWSE-TAB brTemp Btn_OK MAIN-DLG */
ASSIGN 
       FRAME MAIN-DLG:SCROLLABLE       = FALSE
       FRAME MAIN-DLG:HIDDEN           = TRUE.

ASSIGN 
       brTemp:COLUMN-RESIZABLE IN FRAME MAIN-DLG       = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-DLG
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-DLG           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-DLG
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-DLG           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE brTemp
/* Query rebuild information for BROWSE brTemp
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-CLAIM NO-LOCK INDEXED-REPOSITION.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Query            is OPENED
*/  /* BROWSE brTemp */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-DLG
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-DLG MAIN-DLG
ON END-ERROR OF FRAME MAIN-DLG /* Printing Paid Medical Claims */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-DLG MAIN-DLG
ON WINDOW-CLOSE OF FRAME MAIN-DLG /* Printing Paid Medical Claims */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bProcess
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bProcess MAIN-DLG
ON CHOOSE OF bProcess IN FRAME MAIN-DLG /* Process */
DO:
    IF LD_FromDate = ? OR LD_ToDate = ? OR  (LD_FromDate > LD_ToDate) THEN DO:
        MESSAGE "Invalid Dates Range!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR
             TITLE "Correct and Retry".
        APPLY "ENTRY" TO LD_FromDate.
        RETURN "ERROR".
    END.
    IF LD_ToDate > TODAY THEN DO:
        MESSAGE "Invalid Occurred Date!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR
             TITLE "Correct and Retry".
        APPLY "ENTRY" TO LD_ToDate.      
        RETURN "ERROR".
    END.

    ASSIGN LL_Work = no.
    MESSAGE "Report is being Generated" SKIP(1)
          "Do you wish to Process?" SKIP(1)
    VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Generating Report.."
    UPDATE LL_Work.
    IF NOT LL_WORK THEN RETURN NO-APPLY. 
    
    ASSIGN bProcess:SENSITIVE IN FRAME MAIN-DLG = NO
         BSendToExcel:SENSITIVE IN FRAME MAIN-DLG = NO
         cbType:SENSITIVE IN FRAME MAIN-DLG = NO
         LD_FromDate:SENSITIVE IN FRAME MAIN-DLG = NO
         LD_ToDate:SENSITIVE IN FRAME MAIN-DLG = NO
         REP-MSG1:VISIBLE = TRUE
         REP-MSG2:VISIBLE = TRUE.

    RUN DeleteTemp.
    {&open-query-brTemp}
    RUN CreateTemp.  
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE 'ERROR WHILE EXPORTING DATA IN ' RETURN-VALUE SKIP
            'PLEASE REFER TO DATAQUEST!' VIEW-AS ALERT-BOX WARNING TITLE 'Error Exporting Data'.

    END.
    
    ASSIGN bProcess:SENSITIVE IN FRAME MAIN-DLG = YES
         BSendToExcel:SENSITIVE IN FRAME MAIN-DLG = YES
         cbType:SENSITIVE IN FRAME MAIN-DLG = YES
         LD_FromDate:SENSITIVE IN FRAME MAIN-DLG = YES
         LD_ToDate:SENSITIVE IN FRAME MAIN-DLG = YES
         REP-MSG1:VISIBLE = FALSE
         REP-MSG2:VISIBLE = FALSE.
    
    IF NUM-RESULTS("brTemp") = 0  THEN DO:
        REP-MSG1:VISIBLE = TRUE.
        REP-MSG1:SCREEN-VALUE = "Nothing to Print!".
        bSendToExcel:SENSITIVE = FALSE.
    END.
    ELSE bSendToExcel:SENSITIVE = TRUE.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME bSendToExcel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL bSendToExcel MAIN-DLG
ON CHOOSE OF bSendToExcel IN FRAME MAIN-DLG /* Send to Excel */
DO:
  RUN ExportReport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cbType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cbType MAIN-DLG
ON VALUE-CHANGED OF cbType IN FRAME MAIN-DLG /* Show */
DO:
   ASSIGN cbType.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FromDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FromDate MAIN-DLG
ON LEAVE OF LD_FromDate IN FRAME MAIN-DLG /* From */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   {incl\DateErr.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_ToDate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_ToDate MAIN-DLG
ON LEAVE OF LD_ToDate IN FRAME MAIN-DLG /* To */
DO:
   ASSIGN {&SELF-NAME} NO-ERROR.
   {incl\DateErr.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME brTemp
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-DLG 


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
   ASSIGN LD_FromDate = TODAY
          LD_ToDate   = TODAY
          cbCurrency:SCREEN-VALUE = "USD"
          cbType:SCREEN-VALUE = "N/A".     
   RUN enable_UI.
   RUN LoadCYRates.
   WAIT-FOR "CHOOSE" OF Btn_OK.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CallExcel MAIN-DLG 
PROCEDURE CallExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-dlg:
   ASSIGN cOrgXLS         = GetProgram ("Insur\Claims\Reports\CLMEDPAID.xls", GL_Develop)
          cXLSFile        = GC_Dir + "CLMEDPAID.xls"
          cXLSCaption     = "PAID " + CAPS(cbType:SCREEN-VALUE) + " LIST REPORT FROM " + STRING(LD_FromDate,"99/99/9999") + 
                                                       " TO "   + STRING(LD_ToDate,"99/99/9999")
          iXLSSetupSheet  = 4
          iHideSheetsFrom = 3
          lXLSDelFiles    = NO.
   RUN CreateExcel.
   ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = FRAME Main-Dlg:PARENT. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTemp MAIN-DLG 
PROCEDURE CreateTemp :
DEF VAR cClaimNo                AS CHAR NO-UNDO.
DEF VAR cHCP                    AS CHAR NO-UNDO.
DEF VAR cVersionBalsam          AS CHAR NO-UNDO.
DEF VAR cPolicyHolder           AS CHAR NO-UNDO.
DEF VAR dClaimedAmt             AS DEC  NO-UNDO.
DEF VAR dSSecurity              AS DEC  NO-UNDO.
DEF VAR dNotCovered             AS DEC  NO-UNDO.
DEF VAR dDiscount               AS DEC  NO-UNDO.
DEF VAR dDeductible             AS DEC  NO-UNDO.
DEF VAR dRecovery               AS DEC  NO-UNDO.
DEF VAR iCur                    AS INT  NO-UNDO.
DEF VAR iCSN                    AS INT  NO-UNDO.
DEF VAR lgCL                    AS LOG  NO-UNDO.
DEF VAR cCoverType              AS CHAR NO-UNDO.    
DEF VAR cReason                 AS CHAR NO-UNDO.
DEF VAR cStatusList             AS CHAR NO-UNDO.
DEF VAR cStatus                 AS CHAR NO-UNDO.
DEF VAR lMSMA                   AS LOG  NO-UNDO.
DEF VAR cExpertName             AS CHAR NO-UNDO.
DEF VAR cQuery                  AS CHAR NO-UNDO.
DEF VAR cName                   AS CHAR NO-UNDO.

cCoverType = SUBSTR(cbType:SCREEN-VALUE IN FRAME MAIN-DLG,1,1).
IF cCoverType = "N" THEN cQuery = "". 
ELSE cQuery = "CT$1" + cCoverType.
iCur = IF cbCurrency:SCREEN-VALUE = "USD" THEN 3 ELSE 2.
REP-MSG2:SCREEN-VALUE = ">".

DISPLAY REP-MSG1 WITH FRAME MAIN-DLG.
FOR EACH CLAIMDET WHERE CLAIMDET.RecType = "4" AND CLAIMDET.RecDate >= LD_FromDate AND CLAIMDET.RecDate <= LD_ToDate /*USE-INDEX CLMTRNDATE*/ NO-LOCK, 
    EACH CLAIMS OF CLAIMDET WHERE CLAIMDET.ClaimSerNo = CLAIMS.ClaimSerNo  AND CLAIMS.Sub_Journal = '02' 
                              AND (cQuery <> "" AND CLAIMS.MedIndex CONTAINS cQuery) OR (cQuery = "" AND (CLAIMS.MedIndex = "CT$1I" OR CLAIMS.MedIndex = "CT$1O"))  NO-LOCK,
    EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK,
    EACH Currency OF CLAIMS WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK
    BY CLAIMDET.ClaimSerNo:

    ASSIGN cClaimNo = ""  cHCP = "" LC_ClaimedIPClass = "" cReason = "" LD_Admission = ? dDeductible = 0 dRecovery = 0 cVersionBalsam = ""
            LD_Discharge = ? cPolicyHolder = "" cStatus = "" cExpertName = "" cStatusList = ""
            dClaimedAmt = 0 dSSecurity = 0 dNotCovered = 0 dDiscount = 0.

    RUN SetMedVars (CLAIMS.MedIndex).

    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN  RETURN "PRODUCT".                       
    i = i + 1.
    lMSMA = TRUE.
    IF PRODUCT.GROUP_POL THEN DO:
        FIND LAST MSMADEP WHERE MSMADEP.PIN = CLAIMS.PIN
                            AND MSMADEP.PRODUCT = "_GR"
                            AND MSMADEP.POLICY_NO = POLCOM.Proposal NO-LOCK NO-ERROR.
        IF NOT AVAIL MSMADEP THEN lMSMA = FALSE.
    END.                

    IF lMSMA = TRUE THEN DO:
        cClaimNo = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)).
        cPolicyHolder = TRIM(CLAIMS.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) + "-" + STRING(POLCOM.Policy_Seq,"9999") + cVersionBalsam + 
                      " - " + REPLACE(POLCOM.PolicyName,",", " ").                                                                                        

        PROCESS EVENTS.
        REP-MSG1:SCREEN-VALUE IN FRAME MAIN-DLG = STRING(cClaimNo) + " " + cPolicyHolder .
        REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 120 THEN "" ELSE REP-MSG2) + ">".
        DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-DLG.

        IF LI_Hospital = 0 THEN DO:
            IF LI_Doctor > 0 THEN 
                RUN lib\GetPSName.p (LI_Doctor, NO, OUTPUT cHCP).
        END.
        ELSE DO:
            RUN lib\GetPSName.p (LI_Hospital, NO, OUTPUT cHCP).
            cHCP = REPLACE(cHCP, ",", ";") + " (" + TRIM(STRING(LI_Hospital)) + ")".
        END.

        IF LI_SExpertPIN > 0 THEN DO:
            RUN lib\GetPSName.p (LI_SExpertPIN, no, OUTPUT cExpertName).
            cExpertName = REPLACE(cExpertName, ",", " ") + " (" + TRIM(STRING(LI_SExpertPIN)) + ")".
        END.

        RUN lib\GetFFull.p ("MED-NSP", LC_ClaimCode, "0", NO, OUTPUT cReason).
        ASSIGN cReason = REPLACE(ENTRY(2,cReason), ",", " ")
               cReason = REPLACE(cReason, chr(10), " ")
               cReason = REPLACE(cReason, chr(13), " ")
               cReason = CAPS(LC_ClaimCode) + " - " + cReason
               cStatusList = (IF LL_ReadyToSettle THEN "Ready,Settld,Closed" ELSE "Pendng,Settld,Closed")
               cStatus = (IF LC_Incurred  = "1" THEN "" ELSE "*") + 
                         (ENTRY(INTEGER(CLAIMS.ClaimStatus), cStatusList)) NO-ERROR.

        IF LOOKUP("CS$3$VOID", CLAIMS.MedIndex, " ") > 0 THEN  cStatus = "Void".
        ELSE DO:
           IF LOOKUP("CS$3$RJCT", CLAIMS.MedIndex, " ") > 0 THEN cStatus = "Rejected".
        END.

        /*RUN GetClaimAmounts (LD_ToDate).   */

        FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                           AND CLAIMRI.RecType = "3" NO-LOCK:  
            ASSIGN dClaimedAmt = dClaimedAmt + DECIMAL(ENTRY(1,CLAIMRI.CashLoss))
                   dSSecurity  = dSSecurity  + DECIMAL(ENTRY(2,CLAIMRI.CashLoss))
                   dNotCovered = dNotCovered + DECIMAL(ENTRY(3,CLAIMRI.CashLoss))
                   dDeductible = dDeductible + DECIMAL(ENTRY(4,CLAIMRI.CashLoss))
                   dDiscount   = dDiscount   + DECIMAL(ENTRY(5,CLAIMRI.CashLoss))
                   dRecovery   = dRecovery   + DECIMAL(ENTRY(6,CLAIMRI.CashLoss))
                NO-ERROR.
        END.
        cName = GetName(CLAIMDET.PIN, CLAIMDET.ClaimantName).

        CREATE T-CLAIM.
        ASSIGN 
            T-CLAIMNo      = cClaimNo 
            T-HCP          = cHCP
            T-CLASS        = LC_ClaimedIPClass + " " + TRIM(STRING(LL_ClaimedWithSS,"+SS/-SS"))
            T-Reason       = cReason
            T-Admission    = LD_Admission 
            T-Discharge    = (IF LC_ClaimType = "I" THEN LD_Discharge ELSE ? )
            T-PolicyHolder = cPolicyHolder
            T-ThirdParty   = cName
            T-Status       = cStatus
            T-PaidDate     = CLAIMDET.RecDate
            T-PaidAmtLC    = CLAIMDET.LC_Amount
            T-PaidAmtFC    = CLAIMDET.FC_Amount
            T-Cur          = Currency.Cur_Short
            T-TotalAmt     = CLAIMS.ClaimEval[iCur] + CLAIMS.FeesEval[iCur]
            T-ClaimAmt     = CLAIMS.ClaimEval[iCur]
            T-OSClaim      = (CLAIMS.ClaimEval[iCur] - CLAIMS.ClaimPaid[iCur])
            T-ClaimedAmt   = dClaimedAmt
            T-SSAmt        = dSSecurity
            T-NCAmt        = dNotCovered
            T-Discount     = dDiscount
            T-Received     = LD_Received        
            T-RecoveryAmt  = CLAIMS.RecoveryEval[iCur]
            T-OSRecovery   = CLAIMS.RecoveryEval[iCur] - CLAIMS.RecoveryAmt[iCur]
            T-Deductible   = dDeductible
            T-ItRecoveryAmt= dRecovery
            T-Physician    = cExpertName
            lgCL = FALSE.
    END. /*end MSMSA*/
 {&open-query-brTemp}
END. /*end CLAIMS*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteTemp MAIN-DLG 
PROCEDURE DeleteTemp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-CLAIM:
    DELETE T-CLAIM.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-DLG  _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-DLG.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-DLG  _DEFAULT-ENABLE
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
  DISPLAY cbType cbCurrency LD_FromDate LD_ToDate 
      WITH FRAME MAIN-DLG.
  ENABLE cbType cbCurrency LD_FromDate LD_ToDate bProcess bSendToExcel Btn_OK 
         brTemp RECT-6 RECT-7 
      WITH FRAME MAIN-DLG.
  VIEW FRAME MAIN-DLG.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-DLG}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportReport MAIN-DLG 
PROCEDURE ExportReport :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR cFileName      AS CHAR  NO-UNDO.

DO WITH FRAME MAIN-DLG:
   SESSION:SET-WAIT-STATE("GENERAL").
   ASSIGN cFileName = GC_Dir + "CLMEDPAID.txt"
          LC_Files    = cFileName
          cSheetsList = cFileName
          iXNRec      = 0
          REP-MSG1:VISIBLE = FALSE
          REP-MSG2:VISIBLE = FALSE.

   OUTPUT STREAM R-STREAM TO VALUE(cFileName).
   FOR EACH T-CLAIM  USE-INDEX T-CLAIM NO-LOCK:

       PROCESS EVENTS.
       REP-MSG1:SCREEN-VALUE IN FRAME MAIN-DLG = T-ClaimNo + " " + T-HCP.
       REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 120 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-DLG.
        
       EXPORT STREAM R-STREAM DELIMITER "," 
           T-ClaimNo             
           T-HCP                 
           T-Class               
           T-PolicyHolder        
           T-Status   
           T-PaidDate
           IF T-Admission <> ? THEN STRING(T-Admission,"99/99/9999")  ELSE ""          
           IF T-Discharge <> ? THEN STRING(T-Discharge,"99/99/9999")  ELSE ""
           IF T-Received <> ? THEN STRING(T-Received,"99/99/9999")  ELSE ""
           T-Reason  
           T-Cur     
           T-ThirdParty
           T-TotalAmt
           T-PaidAmtLC
           T-PaidAmtFC
           T-ClaimAmt            
           T-OSClaim             
           T-RecoveryAmt
           T-OSRecovery
           T-ClaimedAmt          
           T-SSAmt               
           T-NCAmt               
           T-Deductible
           T-Discount 
           T-ItRecoveryAmt
           T-Physician. 
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM R-STREAM CLOSE.

   ASSIGN cFileName = GC_Dir + "CLMEDPAIDHdr.txt".
   OUTPUT STREAM R-STREAM TO VALUE(cFileName).
   EXPORT STREAM R-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM")
          "".
    
   EXPORT STREAM R-STREAM DELIMITER ","
          "PAID MEDICAL CLAIMS REPORT FROM " + STRING(LD_FromDate,"99/99/9999") +
                                     " TO " + STRING(LD_ToDate,"99/99/9999").
   OUTPUT STREAM R-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "CLMEDPAIDHdr.txt" + "," + cSheetsList
          cDestSheetCol  = "W,AA" /* Destination Sheet Column */
          cXLSNRec       = "2," + TRIM(String(iXnRec,">>>>>9"))
          hXLSParentHndl = FRAME MAIN-DLG:Handle.   
   SESSION:SET-WAIT-STATE("").
   IF iXnRec = 0 THEN DO:
      MESSAGE "No Claims Found!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   
   RUN CallExcel.
END.
ASSIGN 
    REP-MSG1:VISIBLE = FALSE
    REP-MSG2:VISIBLE = FALSE.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetDate MAIN-DLG 
PROCEDURE GetDate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER cDate   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER dDate   AS DATE NO-UNDO.

DEF VAR  iMonth     AS INT NO-UNDO.
DEF VAR cMonths     AS CHAR NO-UNDO.

cMonths = "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec".
IF cDate = "_" THEN ASSIGN dDate = ?.
ELSE DO:
    iMonth = LOOKUP(SUBSTR(cDate,5,3), cMonths).
    IF iMonth = 0 THEN ASSIGN dDate = ?.
    ELSE DO:                            
        ASSIGN dDate = DATE(SUBSTR(cDate,8,2) + "/" + 
                            STRING(iMonth,"99") + "/" + 
                            SUBSTR(cDate,1,4)) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN dDate = ?.
    END.
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadCYRates MAIN-DLG 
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetMedVars MAIN-DLG 
PROCEDURE SetMedVars :
/*------------------------------------------------------------------------------
   cMedString Medical Variables Structure: 
        1  HC$     Health Care Provider PIN
        2  DR$     Doctor PIN
        3  DC$     Disease Code
        4  AD$     Admission Date
        5  DS$     Discharge Date
        6  #D$     #Days Stay
        7  NT$     Network Code
        8  CT$     Incurred(1/2)+Claim Type(I/O)
        9  RF$     Claim Document Reference
       10  #S$     Insured'Gender Code 
       11  AG$     Insured's Age
       12  IC$     Claimed I/P Class
       13  IS$     Claimed S.S. (Y/N)
       14  XC$     Exclude Claim from Stats (Y/N)
       15  IR$     Invoice Reception Date$InvCur$ToPolRate$Contract$DiscType$EPApplied$EPDisc%
       16  DS$     Deductible Paid by Client? (Y/N) + Deductible Mode (Y/N/_)
       17  RP$     Set Recovery? (Y/N) + Recovery% of Net Claimed Amounts
       18  CS$     Claim Status (1/2/3) + $XL- + String(LL_ExcludedClaim,"Y/N")
       19  CP$     Controlling Physician$CPFees (in Pol.C/y)
       20  IB$     IBNRdata(#Days$DayCost$SSPct$IBNRItemsList$IBNRItemsPctList)
       21  CD$     DC$Code %Pct DC$Code %Pct DC$Code %Pct etc...
      /22  ST$     Ready to Settle
  Note: Dates are stored as yyyy/mm/dd
  ------------------------------------------------------------------------------*/
DEF INPUT PARAMETER cMedString   AS CHAR NO-UNDO.

DEF VAR cReceived       AS CHAR NO-UNDO.
DEF VAR i               AS INT NO-UNDO.
DEF VAR LC_Pct          AS CHAR NO-UNDO.

DO: 
      ASSIGN LI_Hospital  = INTEGER(SUBSTR(ENTRY(1,cMedString, " "),4))
             LI_Doctor    = INTEGER(SUBSTR(ENTRY(2,cMedString, " "),4))
             LC_ClaimCode =         SUBSTR(ENTRY(3,cMedString, " "),4)
             LC_Work      =         SUBSTR(ENTRY(4,cMedString, " "),4).
             RUN GetDate (LC_Work, OUTPUT LD_Admission).

      ASSIGN LC_Work = SUBSTR(ENTRY(5,cMedString, " "),4).
             RUN GetDate (LC_Work, OUTPUT LD_Discharge).

ASSIGN             LC_Work      =         SUBSTR(ENTRY(8,cMedString, " "),4)
               LC_Incurred  = SUBSTR(LC_Work,1,1)
               LC_ClaimType = SUBSTR(LC_Work,2,1)
               LC_ClaimType = (IF INDEX("IO",LC_ClaimType) = 0 THEN "I" ELSE LC_ClaimType).
      ASSIGN LC_Reference =                SUBSTR(ENTRY(9,cMedString, " "),4) 
             LC_InsSex =  SUBSTR(ENTRY(10,cMedString, " "),4)
             LC_Work = SUBSTR(ENTRY(11,cMedString, " "),4)
                /*LI_InsAge =  (IF IsNumber(LC_Work) THEN INTEGER(LC_Work) ELSE 0)*/
             LC_ClaimedIPClass =  SUBSTR(ENTRY(12,cMedString, " "),4)
             LL_ClaimedWithSS  = (SUBSTR(ENTRY(13,cMedString, " "),4) = "Y")
             LL_PeakClaim      = (SUBSTR(ENTRY(14,cMedString, " "),4) = "Y")
             LC_Work           =  SUBSTR(ENTRY(15,cMedString, " "),4)
             cReceived = ENTRY(1,LC_Work,"$").
             RUN GetDate (cReceived, OUTPUT LD_Received).
             ASSIGN LC_InvCur       =         ENTRY(2,LC_Work,"$")
                /* LD_InvToPolRate = (IF LD_Received = ? THEN 1 ELSE DECIMAL(ENTRY(3,LC_Work,"$"))) */
                LD_InvToPolRate = DECIMAL(ENTRY(3,LC_Work,"$"))
                LL_Contract     =        (ENTRY(4,LC_Work,"$") = "Y")
                LC_DiscType     =         ENTRY(5,LC_Work,"$")
                LL_EPApplied    =        (ENTRY(6,LC_Work,"$") = "Y")
                LD_EPDiscRate   = DECIMAL(ENTRY(7,LC_Work,"$"))
             LC_Work           =  SUBSTR(ENTRY(16,cMedString, " "),4)
                LL_PaidByClient     = (SUBSTR(LC_Work,1,1) = "Y")
                LL_UpdateDeductible = (IF SUBSTR(LC_Work,2,1) = "Y"
                                          THEN yes
                                          ELSE (IF SUBSTR(LC_Work,2,1) = "N"
                                                   THEN no ELSE ?))
             LC_Work           = SUBSTR(ENTRY(17,cMedString, " "),4)
                LL_SetRecovery = (SUBSTR(LC_Work,1,1) = "Y")
                LD_RecoveryPct = DECIMAL(SUBSTR(LC_Work,2))
             LC_Work           = SUBSTR(ENTRY(19,cMedString, " "),4)
                LI_SExpertPIN  =   INTEGER(ENTRY(1, LC_Work, "$"))
                LD_SExpertFee  =   DECIMAL(ENTRY(2, LC_Work, "$"))
             LC_Work           = SUBSTR(ENTRY(20,cMedString, " "),4)
                IBNRDays         = INTEGER(ENTRY(1, LC_Work, "$"))
                IBNRDayCost      = INTEGER(ENTRY(2, LC_Work, "$"))
                IBNRSSPct        = DECIMAL(ENTRY(3, LC_Work, "$"))
                IBNRItemsList    =         ENTRY(4, LC_Work, "$")
                IBNRItemsPctList =         ENTRY(5, LC_Work, "$")
          NO-ERROR.
   IF LC_ClaimType <> "I" THEN DO:
      ASSIGN IBNRDays    = 0
             IBNRDayCost = 0
             IBNRSSPct   = 0
             IBNRItemsList = ""
             IBNRItemsPctList = ""
             LC_ClaimDist = ""
             LC_Incurred  = "1"
             LL_PeakClaim = no
             LD_Discharge = ?
             LI_NbrDays   = 0.
   END.
   IF INDEX(cMedString, "$XL-") > 0 THEN
      LL_WasExcluded = (INDEX(cMedString, "$XL-Y") > 0).
   
   ASSIGN LL_ReadyToSettle = (INDEX(cMedString, "ST$") > 0)
          IBNRAmount = IBNRDays * IBNRDayCost
          LI_Work = INDEX(cMedString, "CD$")
          LC_ClaimDist = ""
          LI_NbrClaims = 1
          LC_Show = "MED" + LC_ClaimType + "P".

   IF LI_Work > 0 THEN DO:
      ASSIGN LC_ClaimDist = TRIM(SUBSTR(cMedString, (LI_Work + 3)))
             LC_ClaimDist = SUBSTR(REPLACE(LC_ClaimDist, "DC$", "|"),2)
             LI_NbrClaims = NUM-ENTRIES(LC_ClaimDist,"|") + 1.
   END.
   ASSIGN LC_Reason = CAPS(LC_ClaimCode)
          LC_Gender = LC_InsSex
          LI_Age = LI_InsAge.
   FIND CODES WHERE CODES.Tbl_Name = "MED-NSP"
                AND CODES.Code     = LC_ClaimCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN
      ASSIGN LC_Disease = "*** Invalid Claim Code ***".
   ELSE
      ASSIGN LC_Disease = CODES.Eng_Full.
   IF LI_NbrClaims > 1 THEN DO:
      DO i = 1 TO (LI_NbrClaims - 1):
         ASSIGN LC_Work = TRIM(ENTRY(1, ENTRY(i, LC_ClaimDist, "|"), "%"))
                LC_Pct  = TRIM(ENTRY(2, ENTRY(i, LC_ClaimDist, "|"), "%")) + "%".
         FIND CODES WHERE CODES.Tbl_Name = "MED-NSP"
                      AND CODES.Code     = LC_Work NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CODES THEN
            ASSIGN LC_Disease = LC_Disease + chr(10) + 
                                " - " + LC_Work + " (" + LC_Pct +
                                                    ") - *** Invalid Claim Code ***".
         ELSE
            ASSIGN LC_Disease = LC_Disease + chr(10) + 
                                " - " + LC_Work + " (" + LC_Pct + 
                                                    ") - " + CODES.Eng_Full.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetName MAIN-DLG 
FUNCTION GetName RETURNS CHARACTER
  ( PI_PIN AS INT, PC_Name AS CHAR) :

    DEF VAR LC_Name AS CHAR NO-UNDO.

    IF PI_PIN > 0 THEN DO:
        FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PERSONS THEN
            ASSIGN LC_Name = "*** PIN Not Found ***".
        ELSE
            ASSIGN LC_Name = {incl\FullName.i}.

        ASSIGN LC_Name = LC_Name + " (" + Trim(String(PI_PIN, ">>>>>>>9")) + ")".
    END.
    ELSE DO:
        ASSIGN LC_Name = PC_Name.
    END.
    RETURN LC_Name.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

