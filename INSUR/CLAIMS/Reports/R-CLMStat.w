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
    FIELD T-PolicyHolder        AS CHAR 
    FIELD T-Insured             AS CHAR
    FIELD T-Rel                 AS CHAR 
    FIELD T-Age                 AS INT 
    FIELD T-Gender              AS CHAR
    FIELD T-Status              AS CHAR
    FIELD T-Cur                 AS CHAR
    FIELD T-ClaimedAmt          AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-ClaimAmt            AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-OSClaim             AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-Item                AS CHAR
    FIELD T-ItClaimedAmt        AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-ItClaimAmt          AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-ItSSAmt             AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-ItNCAmt             AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-ItDiscount          AS DEC FORMAT  "->>>,>>>,>>>,>>9.99<"
    FIELD T-NbrDays             AS INT 
    INDEX T-CLAIM T-ClaimNo T-Item.

DEF VAR LC_Reason           AS CHAR NO-UNDO.
DEF VAR LC_Gender           AS CHAR NO-UNDO.
DEF VAR LI_AGe              AS INT NO-UNDO.
DEF VAR LI_Work             AS INT NO-UNDO.
DEF VAR LC_Disease          AS CHAR NO-UNDO.

DEF VAR LI_Hospital         AS INT NO-UNDO.
DEF VAR LI_Doctor           AS INT NO-UNDO.
DEF VAR LC_ClaimCode        AS CHAR NO-UNDO.
DEF VAR LD_Admission        AS DATE NO-UNDO.
DEF VAR LD_Discharge        AS DATE NO-UNDO.
DEF VAR LC_Network          AS CHAR NO-UNDO.
DEF VAR LC_Incurred         AS CHAR NO-UNDO.
DEF VAR LC_ClaimType        AS CHAR NO-UNDO.
DEF VAR LC_Reference        AS CHAR NO-UNDO.
DEF VAR LC_InsSex           AS CHAR NO-UNDO.
DEF VAR LI_InsAge           AS INT NO-UNDO.
DEF VAR LC_ClaimedIPClass   AS CHAR NO-UNDO.
DEF VAR LL_ClaimedWithSS    AS LOG NO-UNDO.
DEF VAR LL_PeakClaim        AS LOG NO-UNDO.
DEF VAR LD_Received         AS DATE NO-UNDO.
DEF VAR LC_InvCur           AS CHAR NO-UNDO.
DEF VAR LD_InvToPolRate     AS DEC NO-UNDO.
DEF VAR LL_Contract         AS LOG NO-UNDO.
DEF VAR LC_DiscType         AS CHAR NO-UNDO.
DEF VAR LL_EPApplied        AS LOG NO-UNDO.
DEF VAR LD_EPDiscRate       AS DEC NO-UNDO.
DEF VAR LL_PaidByClient     AS LOG NO-UNDO.
DEF VAR LL_UpdateDeductible AS LOG NO-UNDO.
DEF VAR LL_SetRecovery      AS LOG NO-UNDO.
DEF VAR LD_RecoveryPct      AS DEC NO-UNDO.
DEF VAR LI_SExpertPIN       AS INT NO-UNDO.
DEF VAR LD_SExpertFee       AS DEC NO-UNDO.
DEF VAR LI_NbrDays          AS INT NO-UNDO.
DEF VAR IBNRDays            AS INT NO-UNDO.
DEF VAR IBNRDayCost         AS INT NO-UNDO.
DEF VAR IBNRSSPct           AS DEC NO-UNDO.
DEF VAR IBNRItemsList       AS CHAR NO-UNDO.
DEF VAR IBNRItemsPctList    AS CHAR NO-UNDO.
DEF VAR IBNRAmount          AS DEC NO-UNDO.
DEF VAR LC_ClaimDist        AS CHAR NO-UNDO.
DEF VAR LL_WasExcluded      AS LOG NO-UNDO.
DEF VAR LI_NbrClaims        AS INT NO-UNDO.
DEF VAR LC_Show             AS CHAR NO-UNDO.
DEF VAR LL_ReadyToSettle    AS LOG NO-UNDO.

{incl\ExcelDef.i}

DEF VAR LC_Files            AS CHAR NO-UNDO.
DEF VAR iXNRec              AS INT  NO-UNDO.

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
&Scoped-define FIELDS-IN-QUERY-brTemp T-ClaimNo T-HCP T-Class T-Reason T-Admission T-Discharge T-PolicyHolder T-Rel T-Age T-Gender T-Status T-ClaimAmt T-OSClaim T-Item T-ItClaimedAmt T-ItSSAmt T-ItNCAmt T-ItDiscount   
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
     LIST-ITEMS "In-Patient Claim","Out-Patient Claim" 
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

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U INITIAL "Extracting Medical Claim Items. Please Wait..." 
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
      T-ClaimNo       FORMAT "X(15)"                  WIDTH 15    LABEL "Claim #"
    T-HCP           FORMAT "X(100)"                 WIDTH 30    LABEL "Health Care Provider"  
    T-Class         FORMAT "X(10)"                  WIDTH 7     LABEL "Class"   
    T-Reason        FORMAT "X(50)"                  WIDTH 50    LABEL "Medical Act Code"  
    T-Admission     FORMAT "99/99/9999"             WIDTH 12    LABEL "Admission"  
    T-Discharge     FORMAT "99/99/9999"             WIDTH 12    LABEL "Discharge"  
    T-PolicyHolder  FORMAT "X(100)"                 WIDTH 40    LABEL "Policy#/Policy Holder"        
    T-Rel           FORMAT "X(10)"                  WIDTH 10    LABEL "Relation"        
    T-Age           FORMAT ">>"                     WIDTH 5     LABEL "Age"       
    T-Gender        FORMAT "X(10)"                  WIDTH 10    LABEL "Gender"              
    T-Status        FORMAT "X(10)"                  WIDTH 10    LABEL "Status"              
    T-ClaimAmt      FORMAT ">>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "Claim Amt"              
    T-OSClaim       FORMAT ">>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "O/S Claim"  
    T-Item          FORMAT "X(20)"                  WIDTH 20    LABEL "Claim Item"  
    T-ItClaimedAmt  FORMAT ">>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "Claimed Amt"  
    T-ItSSAmt       FORMAT ">>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "SS Share"  
    T-ItNCAmt       FORMAT ">>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "Not Covered Amt"  
    T-ItDiscount    FORMAT ">>>,>>>,>>>,>>9.99"     WIDTH 15    LABEL "Discount Amt"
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
     RECT-7 AT ROW 1.14 COL 4.8
     "Occured Date" VIEW-AS TEXT
          SIZE 16.2 BY .91 AT ROW 1.48 COL 63.2
     SPACE(69.59) SKIP(18.79)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Printing Medical Claims Statistics".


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
ON END-ERROR OF FRAME MAIN-DLG /* Printing Medical Claims Statistics */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-DLG MAIN-DLG
ON WINDOW-CLOSE OF FRAME MAIN-DLG /* Printing Medical Claims Statistics */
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
          cbCurrency:SCREEN-VALUE = "USD".     
   RUN enable_UI.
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
   ASSIGN cOrgXLS         = GetProgram ("Insur\Claims\Reports\CLMEDSTAT.xls", GL_Develop)
          cXLSFile        = GC_Dir + "CLMEDSTAT.xls"
          cXLSCaption     = CAPS(cbType:SCREEN-VALUE) + " STAT REPORT FROM " + STRING(LD_FromDate,"99/99/9999") + 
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
DEF VAR iCur                    AS INT  NO-UNDO.
DEF VAR iCSN                    AS INT  NO-UNDO.
DEF VAR lgCL                    AS LOG  NO-UNDO.
DEF VAR cCoverType              AS CHAR NO-UNDO.    
DEF VAR iRel                    AS INT  NO-UNDO.
DEF VAR cRel                    AS CHAR NO-UNDO.
DEF VAR cReason                 AS CHAR NO-UNDO.
DEF VAR cStatusList             AS CHAR NO-UNDO.
DEF VAR cStatus                 AS CHAR NO-UNDO.
DEF VAR cItem                   AS CHAR NO-UNDO.
DEF VAR cProdKey                AS CHAR NO-UNDO.
DEF VAR cProdStr                AS CHAR NO-UNDO.
DEF VAR cKey                    AS CHAR NO-UNDO.
DEF VAR iCount                  AS INT  NO-UNDO.
DEF VAR cQuery1                 AS CHAR NO-UNDO.
DEF VAR cQuery2                 AS CHAR NO-UNDO.
DEF VAR lMSMA                   AS LOG  NO-UNDO.
DEF VAR dRate                   AS DEC  NO-UNDO.
DEF VAR cCurrency               AS CHAR NO-UNDO.
DEF VAR cInsured                AS CHAR NO-UNDO.

cCoverType = SUBSTR(cbType:SCREEN-VALUE IN FRAME MAIN-DLG,1,1).
iCur = IF cbCurrency:SCREEN-VALUE = "USD" THEN 3 ELSE 2.
cCurrency = IF iCur = 3 THEN "02" ELSE "01".

REP-MSG2:SCREEN-VALUE = ">".
cQuery1 = "CT$1" + cCoverType.
cQuery2 = "CT$2" + cCoverType.

DISPLAY REP-MSG1 WITH FRAME MAIN-DLG.

FOR EACH CLAIMS WHERE  (CLAIMS.MedIndex CONTAINS cQuery1) 
                  AND  CLAIMS.Sub_Journal = '02'
                  AND CLAIMS.DateOccured >= LD_FromDate
                  AND CLAIMS.DateOccured <= LD_ToDate 
/*    USE-INDEX CLMOFFICIAL */NO-LOCK
        /*USE-INDEX CLMBYPIN NO-LOCK*/ ,
    EACH Currency OF CLAIMS NO-LOCK
    BY CLAIMS.DateOccured
    BY CLAIMS.ClaimNo
    BY CLAIMS.Pol_SerNo:

    RUN lib\GetCYRat.p (TODAY, Currency.Cur_Code, OUTPUT dRate).

    ASSIGN cClaimNo = ""  cHCP = "" LC_ClaimedIPClass = "" cReason = "" LD_Admission = ? cVersionBalsam = ""
                LD_Discharge = ? cPolicyHolder = "" cInsured = "" cRel = "" LI_Age = 0 LC_Gender = "" cStatus = ""
                cItem = "" dClaimedAmt = 0 dSSecurity = 0 dNotCovered = 0 dDiscount = 0 cStatusList = "" cProdKey = "" cProdStr = "" 
                cKey = "".
        
    FIND POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "POLCOM".

    RUN SetMedVars (CLAIMS.MedIndex).
            
    ASSIGN LC_Gender = LC_InsSex
           LI_Age = LI_InsAge.

    RUN lib\GetPSName.p (CLAIMS.PIN, no, OUTPUT cInsured).

    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN  RETURN "PRODUCT".                       

    lMSMA = TRUE.
    IF PRODUCT.GROUP_POL THEN DO:
        FIND LAST MSMADEP WHERE MSMADEP.PIN = CLAIMS.PIN
                            AND MSMADEP.PRODUCT = "_GR"
                            AND MSMADEP.POLICY_NO = POLCOM.Proposal NO-LOCK NO-ERROR.
        IF AVAIL MSMADEP THEN
            ASSIGN LI_AGE = MSMADEP.Age
                   iRel = INT(MSMADEP.DepRelation) + 1 
                cRel = ENTRY(iRel,"Self,Spouse,Child,Parent,Other")
                LC_Gender = MSMADEP.Gender.
        ELSE lMSMA = FALSE.
    END.                
     
    IF lMSMA = TRUE THEN DO:
        cVersionBalsam = "".
        IF POLCOM.PRODUCT = "MDI" THEN DO:
            ASSIGN cProdKey = "_$" + PRODUCT.TemplateCode
                   cProdStr = "_(" + cProdKey + ")" + PRODUCT.PRODUCT + "-" + STRING(POLCOM.Str_No,"9999").
            FIND CODES WHERE CODES.Tbl_Name = cProdStr 
                         AND CODES.Code     = "A01"
                         AND CODES.Code_Status NO-LOCK NO-ERROR.
            IF AVAIL CODES THEN DO:  
                ASSIGN cKey         = "\" + "TRV"
                       iCount       = LOOKUP(cKey, CODES.Eng_Full).
                IF ENTRY(iCount + 1, CODES.Eng_Full) = "Y" THEN cVersionBalsam = "BALSAM +"  .
                ELSE cVersionBalsam = "".
            END.

            FIND FIRST MSMADEP WHERE MSMADEP.PRODUCT = POLCOM.PRODUCT 
                                 AND MSMADEP.POLICY_NO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
            IF AVAIL MSMADEP THEN DO:
                FIND CODES WHERE CODES.Tbl_Name = cProdStr 
                             AND CODES.Code     = "B10-" + SUBSTRING(MSMADEP.IP_Class,1,1) NO-ERROR.
                IF AVAIL CODES THEN cVersionBalsam = cVersionBalsam + "(" + TRIM(CODES.ENG_FULL) + ")".             
            END.
        END.

        cClaimNo = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)).
        cPolicyHolder = TRIM(CLAIMS.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) + "-" + STRING(POLCOM.Policy_Seq,"9999") + cVersionBalsam + 
                      " - " + REPLACE(POLCOM.PolicyName,",", " ").                                                                                        

        PROCESS EVENTS.
        REP-MSG1:SCREEN-VALUE IN FRAME MAIN-DLG = STRING(cClaimNo) + " " + cPolicyHolder .
        REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 40 THEN "" ELSE REP-MSG2) + ">".
        DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-DLG.

        IF LI_Hospital = 0 THEN DO:
            IF LI_Doctor > 0 THEN 
                RUN lib\GetPSName.p (LI_Doctor, NO, OUTPUT cHCP).
        END.
        ELSE DO:
            RUN lib\GetPSName.p (LI_Hospital, NO, OUTPUT cHCP).
            cHCP = REPLACE(cHCP, ",", ";") + " (" + TRIM(STRING(LI_Hospital)) + ")".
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

        CREATE T-CLAIM.
        ASSIGN 
            T-CLAIMNo      = cClaimNo 
            T-HCP          = cHCP
            T-CLASS        = LC_ClaimedIPClass + " " + TRIM(STRING(LL_ClaimedWithSS,"+SS/-SS"))
            T-Reason       = cReason
            T-Admission    = LD_Admission 
            T-Discharge    = (IF LC_ClaimType = "I" THEN LD_Discharge ELSE ? )
            T-PolicyHolder = cPolicyHolder
            T-Insured      = cInsured
            T-Rel          = cRel
            T-Age          = LI_Age
            T-Gender       = IF LC_Gender = 'M' THEN 'Male' ELSE 'Female'
            T-Status       = cStatus
            T-Cur          = Currency.Cur_Short
            T-ClaimAmt     = CLAIMS.ClaimEval[iCur]
            T-OSClaim      = (CLAIMS.ClaimEval[iCur] - CLAIMS.ClaimPaid[iCur])
            T-NbrDays      = MAXIMUM(LD_Discharge - LD_Admission,1)
/*            T-Item         = cItem
            T-ClaimedAmt   = dClaimedAmt
            T-SSAmt        = dSSecurity
            T-NCAmt        = dNotCovered
            T-Discount     = dDiscount*/
            lgCL = FALSE.

        FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                           AND CLAIMRI.RecType = "3" AND CLAIMRI.ClaimedAmt > 0 USE-INDEX CLAIMRI,
            EACH CODES WHERE CODES.Tbl_Name = "_MED-CLAIM"
                         AND CODES.Code = CLAIMRI.CoverClass  NO-LOCK 
            BY CLAIMRI.ClaimSerNo: 

            IF lgCL = FALSE THEN DO:
                ASSIGN 
                    T-CLAIM.T-ITEM         = CODES.Eng_Full
                    T-CLAIM.T-ItClaimedAmt = DECIMAL(ENTRY(1,CLAIMRI.CashLoss))
                    T-ItClaimAmt           = DECIMAL(CLAIMRI.CLAIMEVAL)
                    T-CLAIM.T-ItSSAmt      = DECIMAL(ENTRY(2,CLAIMRI.CashLoss))
                    T-CLAIM.T-ItNCAmt      = DECIMAL(ENTRY(3,CLAIMRI.CashLoss))
                    T-CLAIM.T-ItDiscount   = DECIMAL(ENTRY(5,CLAIMRI.CashLoss)) 
                    dClaimedAmt            = dClaimedAmt + DECIMAL(ENTRY(1,CLAIMRI.CashLoss)).
                    lgCL = TRUE .
            END.
            ELSE DO:
                CREATE T-CLAIM.
                ASSIGN 
                    T-CLAIMNo            = cClaimNo 
                    T-HCP                = cHCP
                    T-CLASS              = LC_ClaimedIPClass + " " + TRIM(STRING(LL_ClaimedWithSS,"+SS/-SS"))
                    T-Reason             = cReason
                    T-Admission          = LD_Admission 
                    T-Discharge          = (IF LC_ClaimType = "I" THEN LD_Discharge ELSE ? )
                    T-PolicyHolder       = cPolicyHolder
                    T-Insured            = cInsured
                    T-Rel                = cRel
                    T-Age                = LI_Age
                    T-Gender             = IF LC_Gender = 'M' THEN 'Male' ELSE 'Female'
                    T-Status             = cStatus
                    T-Cur                = Currency.Cur_Short
                    T-ClaimAmt           = CLAIMS.ClaimEval[iCur]
                    T-OSClaim            = (CLAIMS.ClaimEval[iCur] - CLAIMS.ClaimPaid[iCur])
                    T-NbrDays            = MAXIMUM(LD_Discharge - LD_Admission,1)
                    T-ITEM               = CODES.Eng_Full
                    T-ItClaimedAmt       = DECIMAL(ENTRY(1,CLAIMRI.CashLoss))
                    T-ItClaimAmt         = DECIMAL(CLAIMRI.CLAIMEVAL)
                    T-ItSSAmt            = DECIMAL(ENTRY(2,CLAIMRI.CashLoss))
                    T-ItNCAmt            = DECIMAL(ENTRY(3,CLAIMRI.CashLoss))
                    T-ItDiscount         = DECIMAL(ENTRY(5,CLAIMRI.CashLoss)) 
                    dClaimedAmt          = dClaimedAmt + DECIMAL(ENTRY(1,CLAIMRI.CashLoss)).
                lgCL = TRUE.
            END.
        END. /*end CLAIMRI*/ 
        
        dClaimedAmt = IF Currency.Cur_Code <> cCurrency THEN  dClaimedAmt * dRate ELSE dClaimedAmt.                    
        FOR EACH T-CLAIM WHERE T-CLAIMNO = cClaimNo:
            T-CLAIM.T-ClaimedAmt = dClaimedAmt.
        END.          
    END. /*end MSMSA*/
END. /*end CLAIMS*/
{&open-query-brTemp}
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
   ASSIGN cFileName = GC_Dir + "CLMedStat.txt"
          LC_Files    = cFileName
          cSheetsList = cFileName
          iXNRec      = 0
          REP-MSG1:VISIBLE = FALSE
          REP-MSG2:VISIBLE = FALSE.

   OUTPUT STREAM R-STREAM TO VALUE(cFileName).
   FOR EACH T-CLAIM  USE-INDEX T-CLAIM NO-LOCK:

       PROCESS EVENTS.
       REP-MSG1:SCREEN-VALUE IN FRAME MAIN-DLG = T-ClaimNo + " " + T-HCP.
       REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 40 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-DLG.
        
       EXPORT STREAM R-STREAM DELIMITER "," 
           T-ClaimNo             
           T-HCP                 
           T-Class               
           T-PolicyHolder        
           T-Insured
           T-Status              
           IF T-Admission <> ? THEN STRING(T-Admission,"99/99/9999")  ELSE ""          
           IF T-Discharge <> ? THEN STRING(T-Discharge,"99/99/9999")  ELSE ""
           T-Age                 
           T-Rel                 
           T-Gender              
           T-Reason              
           T-Cur 
           T-ClaimedAmt
           T-ClaimAmt            
           T-OSClaim             
           T-NbrDays
           T-Item      
           T-ItClaimAmt
           T-ItClaimedAmt          
           T-ItSSAmt               
           T-ItNCAmt               
           T-ItDiscount  
           .
       iXnRec = iXnRec + 1.
   END.
   OUTPUT STREAM R-STREAM CLOSE.

   ASSIGN cFileName = GC_Dir + "CLMEDSTATHdr.txt".
   OUTPUT STREAM R-STREAM TO VALUE(cFileName).
   EXPORT STREAM R-STREAM DELIMITER ","
          CAPS(GC_CoName)
          GC_UserID
          "d" + STRING(TODAY,"99/99/9999")
          "t" + STRING(TIME, "HH:MM")
          "".
    
   EXPORT STREAM R-STREAM DELIMITER ","
          "CLAIMS STAT REPORT FROM " + STRING(LD_FromDate,"99/99/9999") +
                                     " TO " + STRING(LD_ToDate,"99/99/9999").
   OUTPUT STREAM R-STREAM CLOSE.
   ASSIGN cSheetsList    = GC_Dir + "CLMedStatHdr.txt" + "," + cSheetsList
          cDestSheetCol  = "W,W" /* Destination Sheet Column */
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

