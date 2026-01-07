&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-ClmDetails FOR ClmDetails.
DEFINE BUFFER B-FACESS FOR FACESS.
DEFINE BUFFER B-PERSONS FOR PERSONS.
DEFINE SHARED TEMP-TABLE ST-CLAIMTRN LIKE CLAIMTRN.
DEFINE NEW SHARED TEMP-TABLE T-CLAIMITEM NO-UNDO LIKE CLAIMITEM
       Field ItemDesc as char
       Field Name     as char
       field Order    as int
       Field Sequence as int
       Field T-Os  as dec
       Field CanDupl as log
       field Deduct  as dec
       Index I-Index ClaimSerno
       CoverClass ClaimantType ClaimantNo
       Index B-Index Claimserno coverclass
       Item ClaimantType ClaimantNo
       index Seq Sequence
       .
DEFINE SHARED TEMP-TABLE T-FACESS NO-UNDO LIKE FACESS
       FIELD Updated AS LOG FORMAT "yes/no"
       FIELD Covered AS LOG FORMAT "yes/no"
       FIELD Shares  AS CHAR FORMAT "X(100)"
       FIELD UserNotes AS CHAR FORMAT "X(100)"
       FIELD ManualCess AS LOG FORMAT "yes/no"
       FIELD XLossApplied AS LOG FORMAT "yes/"
       FIELD XLossFac     AS LOG FORMAT "yes/"
       FIELD XLossShare   AS DEC FORMAT ">>9.99%"
       FIELD XLossAmount  AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossSAR     AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossPaid    AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD XLossRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9"
       FIELD RIShare  LIKE FACESS.CededPrem
       FIELD RIOrder  AS INT FORMAT ">9"
       FIELD XLNotes AS CHAR FORMAT "X(800)".
DEFINE NEW SHARED TEMP-TABLE T-QUOTATION NO-UNDO LIKE QUOTATION
       FIELD T-Desc AS CHAR.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
/*------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.      */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

{incl\sysvar.i}
{incl\GetProg.i}
{TheCompanyName.i}
{insur\Claims\MotorClaims\MotorClm-Var.i NEW}     

&IF DEFINED(UIB_is_Running) EQ 0 &THEN

DEF INPUT        PARAMETER PI_ClaimSerNo   AS INT  NO-UNDO.
DEF INPUT        PARAMETER Pi_RecType      AS INT  NO-UNDO. /*new*/
DEF INPUT        PARAMETER Pi_ClaimSeq     AS INT  NO-UNDO. /*only for view mode */
DEF INPUT        PARAMETER PC_Action       AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_Action       AS CHAR NO-UNDO.
DEF VAR PI_ClaimSerNo   AS INT  NO-UNDO.
FIND CLAIMS WHERE CLAIMS.Sub_Journal = "02"
              AND CLAIMS.ClaimYear = 2002
              AND CLAIMS.ClaimNo = 110080 NO-ERROR.

ASSIGN PC_Action = "Edit"
       PI_ClaimSerNo = CLAIMS.ClaimSerNo.
{incl\UIBisRun.i}
&ENDIF
/* Local Variable Definitions ---                                       */


DEF VAR LC_Cover                 AS CHAR NO-UNDO.
DEF VAR LC_ItemCodes             AS CHAR NO-UNDO.
DEF VAR LC_ItemDesc              AS CHAR NO-UNDO.
DEF VAR LC_CoverClass            AS CHAR NO-UNDO.
DEF VAR I                        AS INT  NO-UNDO.
DEF VAR LC_ClaimantType          AS CHAR NO-UNDO.
DEF VAR Li_ClaimantNo            AS INT  NO-UNDO.
DEF VAR LC_Error                 AS CHAR NO-UNDO.
DEF VAR li_Error                 AS INT  NO-UNDO.
DEF VAR LC_CvrList               AS CHAR NO-UNDO.
DEF VAR LC_AmtList               AS CHAR NO-UNDO.
DEF VAR LC_RecList               AS CHAR NO-UNDO.
DEF VAR LC_ItemList              AS CHAR NO-UNDO.
DEF VAR LC_IAmtList              AS CHAR NO-UNDO.
DEF VAR LC_IRecList              AS CHAR NO-UNDO.
DEF VAR LD_ToLCRate              AS DEC  NO-UNDO.
DEF VAR LD_ToCCRate              AS DEC  NO-UNDO.
DEF VAR LD_CYRate                AS DEC  NO-UNDO.
DEF VAR LD_CCRate                AS DEC  NO-UNDO.
DEF VAR LC_Ccur                  AS CHAR NO-UNDO.
DEF VAR LC_Work                  AS CHAR NO-UNDO.
DEF VAR LC_PolCur                AS CHAR NO-UNDO.
DEF VAR LC_PolCy                 AS CHAR NO-UNDO.
DEF VAR LI_CurDec                AS INT  NO-UNDO.
DEF VAR LL_DirectBus             AS LOG  NO-UNDO.
DEF VAR LC_CYList                AS CHAR NO-UNDO.
DEF VAR LI_LCDec                 AS INT  NO-UNDO.
DEF VAR LI_CCDec                 AS INT  NO-UNDO.
DEF VAR LD_FeesEval              AS DEC  NO-UNDO.
DEF VAR LD_RecoveryEval          AS DEC  NO-UNDO.
DEF VAR LC_Words                 AS CHAR NO-UNDO.
DEF VAR LD_OSClaim               AS DEC  NO-UNDO.
DEF VAR LD_PaidFees              AS DEC  NO-UNDO.
DEF VAR LD_OSFees                AS DEC  NO-UNDO.
DEF VAR LD_OSRecovery            AS DEC  NO-UNDO.
DEF VAR LD_AuthCheck             AS DEC  NO-UNDO.
DEF VAR LL_Settled               AS LOG  NO-UNDO.
DEF VAR LL_ChkClmOS              AS LOG  NO-UNDO.
DEF VAR LL_CanSetClaimFac        AS LOG  NO-UNDO.
DEF VAR LL_ClaimReq              AS LOG  NO-UNDO.
DEF VAR LL_CanSettleFees         AS LOG  NO-UNDO.
DEF VAR LL_CanRecover            AS LOG  NO-UNDO.
DEF VAR LL_CanSettleClaim        AS LOG  NO-UNDO.
DEF VAR LD_ClaimMaxSettle        AS DEC  NO-UNDO.
DEF VAR LD_USDRate               AS DEC  NO-UNDO.
DEF VAR LL_MissingReq            AS LOG  NO-UNDO.
DEF VAR LL_SpcFacultative        AS LOG  NO-UNDO.
DEF VAR LL_NoRI                  AS LOG  NO-UNDO.
DEF VAR LC_RIStatus              AS CHAR NO-UNDO.
DEF VAR LC_Deceased              AS CHAR NO-UNDO.
DEF VAR LL_Deceased              AS LOG  NO-UNDO.
DEF VAR LC_InsName               AS CHAR NO-UNDO.
DEF VAR LD_AmountLC              AS DEC  NO-UNDO.
DEF VAR LD_AmountCC              AS DEC  NO-UNDO.
DEF VAR LD_OPCYRate              AS DEC  NO-UNDO.
DEF VAR LI_OCDec                 AS INT  NO-UNDO.
DEF VAR LC_MsgLog                AS CHAR NO-UNDO.
DEF VAR LD_RITrnAmt              AS DEC  NO-UNDO.
DEF VAR LD_FacRIAmt              AS DEC  NO-UNDO.
DEF VAR LC_FacNewDoc             AS CHAR NO-UNDO.
DEF VAR Li_LastEval              AS INT  NO-UNDO.
DEF VAR LL_FilledRecov           AS LOG  NO-UNDO.
DEF VAR ll_UpdateRecovery        AS LOG  NO-UNDO.
DEF VAR ll_Work                  AS LOG  NO-UNDO.
DEF VAR ll_Deductible            AS LOG  NO-UNDO.
/*DEF VAR ll_DedIsRecovery         AS LOG  NO-UNDO.*/
DEF VAR LC_DedRec                AS CHAR NO-UNDO. 
DEF VAR Li_Order                 AS INT  NO-UNDO.
DEF VAR Li_count                 AS INT  NO-UNDO.
DEF VAR J                        AS INT  NO-UNDO.
DEF VAR k                        AS INT  NO-UNDO.
DEF VAR LC_NewDedRecovery        AS CHAR NO-UNDO.
DEF VAR LI_SMANo                 AS INT  NO-UNDO.
DEF VAR LC_TFT                   AS CHAR NO-UNDO. 
DEF VAR LC_HLD                   AS CHAR NO-UNDO. 
DEF VAR LC_Program               AS CHAR NO-UNDO.
DEF VAR ll_CanRun                AS LOG  NO-UNDO.
DEF VAR LC_DedCvr                AS CHAR NO-UNDO. /*validate stl*/
DEF VAR Ld_TotFcAmt              AS DEC  NO-UNDO.
DEF VAR Ld_TotOcAmt              AS DEC  NO-UNDO.
DEF VAR Ld_TotLcAmt              AS DEC  NO-UNDO.
DEF VAR Ld_TotCCAmt              AS DEC  NO-UNDO.
DEF VAR ld_FcDiff                AS DEC  NO-UNDO.
DEF VAR ld_OcDiff                AS DEC  NO-UNDO.
DEF VAR LC_Xpert                 AS CHAR NO-UNDO.
DEF VAR LL_DistFeesToFac         AS LOG  NO-UNDO.
DEF VAR Li_PayToPin              AS INT  NO-UNDO.
DEF VAR LL_CanAddSpDeduct        AS LOG  NO-UNDO.
DEF VAR LC_Deductible            AS CHAR NO-UNDO.
DEF VAR Ld_TotalDed              AS DEC  NO-UNDO.
DEF VAR Ld_MainLiability         AS DEC  NO-UNDO.
DEF VAR Ld_MinDriverAgeDeductPct AS DEC  NO-UNDO.
DEF VAR Li_DrvAge                AS INT  NO-UNDO.
DEF VAR LL_Commit                AS LOG  NO-UNDO.
DEF VAR ll_Reset                 AS LOG  NO-UNDO.
DEF VAR lc_TotalLoss             AS CHAR  NO-UNDO.
DEF VAR LC_AllCovers  AS CHAR NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-ItemDesc
    FIELD T-ItmCode  AS CHAR 
    FIELD T-ItmDesc  AS CHAR
    FIELD T-Order    AS INT 
    FIELD T-CanDupl  AS LOG 
    INDEX I-index T-ItmCode.

DEF TEMP-TABLE T-CoverEval 
    FIELD Cover AS CHAR 
    FIELD TYPE  AS CHAR 
    FIELD Eval  AS DEC 
    FIELD Recov AS DEC
    FIELD Paid  AS DEC . 

DEF BUFFER Bt-ClaimItem FOR T-ClaimItem.
DEF BUFFER B-ClaimItem  FOR T-ClaimItem.

DEF NEW SHARED  TEMP-TABLE T-RecoveryDet LIKE RecoveryDet
        FIELD T-Name     AS CHAR 
        FIELD T-Seq      AS INT             
        FIELD T-OS       AS DEC 
       /* FIELD T-ItemDesc AS CHAR /*add*/
        FIELD T-ClmType  AS CHAR 
        FIELD T-ClmNo    AS CHAR  */
        INDEX I-Seq ClaimSerNo CoverClass ClaimSeq T-Seq DESCENDING.


DEF TEMP-TABLE T-Settlement 
    FIELD T-Pin      AS INT 
    FIELD Cur_Code   AS CHAR
    FIELD Fc_Amt     AS DEC 
    FIELD Oc_Amt     AS DEC 
    FIELD T-Type     AS CHAR 
    FIELD T-Item     AS CHAR
    FIELD T-AmtFc    AS DEC
    FIELD T-AmtOc    AS DEC 
    FIELD T-AmtLc    AS DEC 
    FIELD T-AmtCC    AS DEC 
    FIELD T-CvrList  AS CHAR 
    FIELD T-AmtList  AS CHAR 
    FIELD T-RecList  AS CHAR  
    FIELD T-Sequence AS INT 
    FIELD T-DEDUCT   AS DEC 
    INDEX By-pin T-Pin 
    INDEX By-Seq T-Sequence DESC .

DEF TEMP-TABLE T-PayTo 
    FIELD Pin        AS INT 
    FIELD Name       AS CHAR 
    FIELD ClaimEval  AS DEC
    FIELD T-Os       AS DEC
    FIELD ClaimPaid  AS DEC
    FIELD RecovEval  AS DEC
    FIELD Cur_Code   AS CHAR
    FIELD FC_Amt     AS DEC
    FIELD OC_Amt     AS DEC .
DEF TEMP-TABLE T-Settl 
    FIELD cover  AS CHAR
    FIELD Fc_Amt AS DEC .

DEF BUFFER B-CLAIMDET     FOR Claimdet.
DEF BUFFER B-Cession      FOR Cession.
DEF BUFFER Bt-RecoveryDet FOR T-RecoveryDet.
DEF BUFFER bSt-ClaimTrn   FOR St-ClaimTrn.
DEF BUFFER BCoverage      FOR COVERAGE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame
&Scoped-define BROWSE-NAME Cvr-Brw

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ST-CLAIMTRN CLAIMRI bT-ClaimItem COVERAGE ~
bT-RecoveryDet T-ClaimItem BCOVERAGE T-PayTo T-RecoveryDet B-ClmDetails ~
B-PERSONS ClmDetails

/* Definitions for BROWSE Cvr-Brw                                       */
&Scoped-define FIELDS-IN-QUERY-Cvr-Brw COVERAGE.Eng_Desc /* CLAIMRI.ClaimedAmt - CLAIMRI.Deductible */ CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid ST-CLAIMTRN.ClaimAmt CLAIMRI.RecovEval - CLAIMRI.Recovered ST-CLAIMTRN.RecoveryEval   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Cvr-Brw   
&Scoped-define SELF-NAME Cvr-Brw
&Scoped-define QUERY-STRING-Cvr-Brw FOR EACH ST-CLAIMTRN NO-LOCK, ~
               EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo                        AND CLAIMRI.RecType    = "1"                        AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK, ~
                FIRST  bT-ClaimItem WHERE bT-ClaimItem.ClaimSerno   = Pi_ClaimSerno                             AND bT-ClaimItem.CoverClass   = St-ClaimTrn.Cover                             AND bT-ClaimItem.ClaimantType = LC_ClaimantType                             AND bT-ClaimItem.ClaimantNo   = Li_ClaimantNo   , ~
                 EACH COVERAGE OF ST-CLAIMTRN NO-LOCK
&Scoped-define OPEN-QUERY-Cvr-Brw OPEN QUERY {&SELF-NAME}     FOR EACH ST-CLAIMTRN NO-LOCK, ~
               EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo                        AND CLAIMRI.RecType    = "1"                        AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK, ~
                FIRST  bT-ClaimItem WHERE bT-ClaimItem.ClaimSerno   = Pi_ClaimSerno                             AND bT-ClaimItem.CoverClass   = St-ClaimTrn.Cover                             AND bT-ClaimItem.ClaimantType = LC_ClaimantType                             AND bT-ClaimItem.ClaimantNo   = Li_ClaimantNo   , ~
                 EACH COVERAGE OF ST-CLAIMTRN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Cvr-Brw ST-CLAIMTRN CLAIMRI bT-ClaimItem ~
COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-Cvr-Brw ST-CLAIMTRN
&Scoped-define SECOND-TABLE-IN-QUERY-Cvr-Brw CLAIMRI
&Scoped-define THIRD-TABLE-IN-QUERY-Cvr-Brw bT-ClaimItem
&Scoped-define FOURTH-TABLE-IN-QUERY-Cvr-Brw COVERAGE


/* Definitions for BROWSE CvrRec-Brw                                    */
&Scoped-define FIELDS-IN-QUERY-CvrRec-Brw COVERAGE.Eng_Desc /* CLAIMRI.ClaimedAmt - CLAIMRI.Deductible */ CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid ST-CLAIMTRN.ClaimAmt CLAIMRI.RecovEval - CLAIMRI.Recovered ST-CLAIMTRN.RecoveryEval   
&Scoped-define ENABLED-FIELDS-IN-QUERY-CvrRec-Brw   
&Scoped-define SELF-NAME CvrRec-Brw
&Scoped-define QUERY-STRING-CvrRec-Brw FOR EACH ST-CLAIMTRN NO-LOCK, ~
                   EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo                            AND CLAIMRI.RecType    = "1"                            AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK, ~
                  FIRST  bT-RecoveryDet WHERE bT-RecoveryDet.ClaimSerno   = Pi_ClaimSerno                                    AND bT-RecoveryDet.CoverClass   = St-ClaimTrn.Cover, ~
                 EACH COVERAGE OF ST-CLAIMTRN NO-LOCK
&Scoped-define OPEN-QUERY-CvrRec-Brw OPEN QUERY {&SELF-NAME}         FOR EACH ST-CLAIMTRN NO-LOCK, ~
                   EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo                            AND CLAIMRI.RecType    = "1"                            AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK, ~
                  FIRST  bT-RecoveryDet WHERE bT-RecoveryDet.ClaimSerno   = Pi_ClaimSerno                                    AND bT-RecoveryDet.CoverClass   = St-ClaimTrn.Cover, ~
                 EACH COVERAGE OF ST-CLAIMTRN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-CvrRec-Brw ST-CLAIMTRN CLAIMRI ~
bT-RecoveryDet COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-CvrRec-Brw ST-CLAIMTRN
&Scoped-define SECOND-TABLE-IN-QUERY-CvrRec-Brw CLAIMRI
&Scoped-define THIRD-TABLE-IN-QUERY-CvrRec-Brw bT-RecoveryDet
&Scoped-define FOURTH-TABLE-IN-QUERY-CvrRec-Brw COVERAGE


/* Definitions for BROWSE DetItem-Brw                                   */
&Scoped-define FIELDS-IN-QUERY-DetItem-Brw bCOVERAGE.Eng_Desc (IF T-ClaimItem.ClaimantType = "V" THEN "Veh." ELSE "TP." ) + STRING(T-ClaimItem.ClaimantNo) T-ClaimItem.ItemDesc T-ClaimItem.ClaimEval T-ClaimItem.T-Os T-ClaimItem.ClaimPaid T-ClaimItem.RecovEval   
&Scoped-define ENABLED-FIELDS-IN-QUERY-DetItem-Brw T-ClaimItem.ClaimPaid T-ClaimItem.RecovEval   
&Scoped-define ENABLED-TABLES-IN-QUERY-DetItem-Brw T-ClaimItem
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-DetItem-Brw T-ClaimItem
&Scoped-define SELF-NAME DetItem-Brw
&Scoped-define QUERY-STRING-DetItem-Brw FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno                            AND T-ClaimItem.Pin          = Li_PayToPin , ~
               EACH BCOVERAGE WHERE BCoverage.Cover            = T-ClaimItem.CoverClass NO-LOCK
&Scoped-define OPEN-QUERY-DetItem-Brw OPEN QUERY {&SELF-NAME}     FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno                            AND T-ClaimItem.Pin          = Li_PayToPin , ~
               EACH BCOVERAGE WHERE BCoverage.Cover            = T-ClaimItem.CoverClass NO-LOCK.
&Scoped-define TABLES-IN-QUERY-DetItem-Brw T-ClaimItem BCOVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-DetItem-Brw T-ClaimItem
&Scoped-define SECOND-TABLE-IN-QUERY-DetItem-Brw BCOVERAGE


/* Definitions for BROWSE Item-Brw                                      */
&Scoped-define FIELDS-IN-QUERY-Item-Brw T-ClaimItem.ItemDesc T-ClaimItem.Pin T-ClaimItem.NAME T-ClaimItem.ClaimEval T-ClaimItem.T-Os T-ClaimItem.ClaimPaid T-ClaimItem.RecovEval   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Item-Brw T-ClaimItem.Pin T-ClaimItem.ClaimEval T-ClaimItem.ClaimPaid T-ClaimItem.RecovEval   
&Scoped-define ENABLED-TABLES-IN-QUERY-Item-Brw T-ClaimItem
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Item-Brw T-ClaimItem
&Scoped-define SELF-NAME Item-Brw
&Scoped-define QUERY-STRING-Item-Brw FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno                            AND T-ClaimItem.CoverClass   = LC_CoverClass                            AND T-ClaimItem.ClaimantType = LC_ClaimantType                            AND T-ClaimItem.ClaimantNo   = Li_claimantNo BY  T-ClaimItem.Order .         /*EACH Persons WHERE Persons.Pin = T-ClaimItem.Pin  NO-LOCK OUTER-JOIN .*/
&Scoped-define OPEN-QUERY-Item-Brw OPEN QUERY {&SELF-NAME}     FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno                            AND T-ClaimItem.CoverClass   = LC_CoverClass                            AND T-ClaimItem.ClaimantType = LC_ClaimantType                            AND T-ClaimItem.ClaimantNo   = Li_claimantNo BY  T-ClaimItem.Order .         /*EACH Persons WHERE Persons.Pin = T-ClaimItem.Pin  NO-LOCK OUTER-JOIN .*/.
&Scoped-define TABLES-IN-QUERY-Item-Brw T-ClaimItem
&Scoped-define FIRST-TABLE-IN-QUERY-Item-Brw T-ClaimItem


/* Definitions for BROWSE Pay-Brw                                       */
&Scoped-define FIELDS-IN-QUERY-Pay-Brw T-PayTo.Pin T-PayTo.NAME T-PayTo.ClaimEval T-PayTo.T-Os T-PayTo.ClaimPaid T-PayTo.RecovEval   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Pay-Brw   
&Scoped-define SELF-NAME Pay-Brw
&Scoped-define QUERY-STRING-Pay-Brw FOR EACH T-PayTo NO-LOCK
&Scoped-define OPEN-QUERY-Pay-Brw OPEN QUERY {&SELF-NAME}         FOR EACH T-PayTo NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Pay-Brw T-PayTo
&Scoped-define FIRST-TABLE-IN-QUERY-Pay-Brw T-PayTo


/* Definitions for BROWSE Recov-Brw                                     */
&Scoped-define FIELDS-IN-QUERY-Recov-Brw bCOVERAGE.Eng_Desc /*(IF T-RecoveryDet.ClaimantType = "V" THEN "Veh." ELSE "TP." ) + STRING(T-RecoveryDet.ClaimantNo) T-RecoveryDet.ItemDesc */ T-RecoveryDet.RecovAmt T-RecoveryDet.T-OS T-RecoveryDet.RecovPaid T-RecoveryDet.REcoveryNotes   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Recov-Brw T-RecoveryDet.RecovPaid T-RecoveryDet.REcoveryNotes   
&Scoped-define ENABLED-TABLES-IN-QUERY-Recov-Brw T-RecoveryDet
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-Recov-Brw T-RecoveryDet
&Scoped-define SELF-NAME Recov-Brw
&Scoped-define QUERY-STRING-Recov-Brw FOR EACH T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno   = Pi_ClaimSerno                              AND T-RecoveryDet.Pin          = Li_PayToPin, ~
               EACH bCoverage WHERE bCoverage.Cover = T-RecoveryDet.CoverClass NO-LOCK
&Scoped-define OPEN-QUERY-Recov-Brw OPEN QUERY {&SELF-NAME}     FOR EACH T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno   = Pi_ClaimSerno                              AND T-RecoveryDet.Pin          = Li_PayToPin, ~
               EACH bCoverage WHERE bCoverage.Cover = T-RecoveryDet.CoverClass NO-LOCK .
&Scoped-define TABLES-IN-QUERY-Recov-Brw T-RecoveryDet bCoverage
&Scoped-define FIRST-TABLE-IN-QUERY-Recov-Brw T-RecoveryDet
&Scoped-define SECOND-TABLE-IN-QUERY-Recov-Brw bCoverage


/* Definitions for BROWSE sTp-Brw                                       */
&Scoped-define FIELDS-IN-QUERY-sTp-Brw B-ClmDetails.ClaimantNo ~
B-ClmDetails.Pin ~
string(B-Persons.FirstName +  " " + B-Persons.Father + " "+ B-Persons.Family,"x(50)") 
&Scoped-define ENABLED-FIELDS-IN-QUERY-sTp-Brw 
&Scoped-define QUERY-STRING-sTp-Brw FOR EACH B-ClmDetails ~
      WHERE B-ClmDetails.ClaimSerNo = Pi_claimSerno ~
 and B-ClmDetails.ClaimantType = "T" NO-LOCK, ~
      EACH B-PERSONS OF B-ClmDetails NO-LOCK ~
    BY B-ClmDetails.ClaimantNo INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-sTp-Brw OPEN QUERY sTp-Brw FOR EACH B-ClmDetails ~
      WHERE B-ClmDetails.ClaimSerNo = Pi_claimSerno ~
 and B-ClmDetails.ClaimantType = "T" NO-LOCK, ~
      EACH B-PERSONS OF B-ClmDetails NO-LOCK ~
    BY B-ClmDetails.ClaimantNo INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-sTp-Brw B-ClmDetails B-PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-sTp-Brw B-ClmDetails
&Scoped-define SECOND-TABLE-IN-QUERY-sTp-Brw B-PERSONS


/* Definitions for BROWSE Veh-Brw                                       */
&Scoped-define FIELDS-IN-QUERY-Veh-Brw ClmDetails.ClaimantNo ~
ClmDetails.Brand ClmDetails.PlateNo ClmDetails.Year ClmDetails.Liability 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Veh-Brw 
&Scoped-define QUERY-STRING-Veh-Brw FOR EACH ClmDetails ~
      WHERE ClmDetails.ClaimSerNo = Pi_ClaimSerno ~
 and ClmDetails.ClaimantType = "V" NO-LOCK ~
    BY ClmDetails.ClaimantNo INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-Veh-Brw OPEN QUERY Veh-Brw FOR EACH ClmDetails ~
      WHERE ClmDetails.ClaimSerNo = Pi_ClaimSerno ~
 and ClmDetails.ClaimantType = "V" NO-LOCK ~
    BY ClmDetails.ClaimantNo INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-Veh-Brw ClmDetails
&Scoped-define FIRST-TABLE-IN-QUERY-Veh-Brw ClmDetails


/* Definitions for DIALOG-BOX Main-Frame                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Frame ~
    ~{&OPEN-QUERY-CvrRec-Brw}~
    ~{&OPEN-QUERY-DetItem-Brw}~
    ~{&OPEN-QUERY-Item-Brw}~
    ~{&OPEN-QUERY-Pay-Brw}~
    ~{&OPEN-QUERY-Recov-Brw}~
    ~{&OPEN-QUERY-sTp-Brw}~
    ~{&OPEN-QUERY-Veh-Brw}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Veh-Brw sTp-Brw Cvr-Brw CvrRec-Brw ~
ll_ApplyLoading Recov-Brw Item-Brw B_DONE B_Cancel B_Reset 
&Scoped-Define DISPLAYED-OBJECTS Lc_Claimant Lc_Cur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-4 LD_OCAmount LD_FcAmount 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-Item-Brw 
       MENU-ITEM m_Add_Item     LABEL "Add Item"      
       MENU-ITEM m_Delete_Item  LABEL "Delete Item"   
       MENU-ITEM m_Details      LABEL "Details"       .

DEFINE MENU POPUP-MENU-Item-Brw-2 
       MENU-ITEM m_Add_Item-2   LABEL "Add Item"      
       MENU-ITEM m_Delete_Item-2 LABEL "Delete Item"   
       MENU-ITEM m_Details-2    LABEL "Details"       .

DEFINE MENU POPUP-MENU-Veh-Brw 
       MENU-ITEM m_View_Details LABEL "View Details"  .


/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn-Repair 
     LABEL "Repair Order" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Btn-Quotation 
     LABEL "Quotation" 
     SIZE 10.8 BY 1.14
     FONT 4.

DEFINE BUTTON Btn-Recovery 
     LABEL "Recovery" 
     SIZE 10.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_DONE DEFAULT 
     LABEL "OK":L 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Reset 
     LABEL "Reset" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE VARIABLE Lc_Claimant AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 13 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Lc_Cur AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 26.2 BY .62
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_OPCur AS CHARACTER FORMAT "99":U 
     LABEL "Settlement C/Y" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 6 BY 1 TOOLTIP "Operation Currency"
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE LC_OPCYDesc AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 9.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_FcAmount AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.4 BY 1 TOOLTIP "Transaction Amount"
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE LD_OCAmount AS DECIMAL FORMAT "->>>,>>>,>>>,>>9.99<" INITIAL 0 
     LABEL "Amount" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 25.4 BY 1 TOOLTIP "Transaction Amount"
     BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE VARIABLE Ld_TotStlAmt AS DECIMAL FORMAT ">>>,>>>,>>9.99":U INITIAL 0 
     LABEL "Total Stl. Amount" 
      VIEW-AS TEXT 
     SIZE 16.8 BY .67
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-164
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 124 BY 1.62.

DEFINE RECTANGLE RECT-166
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 124 BY 1.62.

DEFINE VARIABLE ll_ApplyLoading AS LOGICAL INITIAL no 
     LABEL "Drv. Age Excess?" 
     VIEW-AS TOGGLE-BOX
     SIZE 25 BY .81
     FONT 8 NO-UNDO.

DEFINE VARIABLE ll_DedIsRecovery AS LOGICAL INITIAL no 
     LABEL "Consider Deductible as Recovery" 
     VIEW-AS TOGGLE-BOX
     SIZE 41.2 BY .81
     FONT 8 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Cvr-Brw FOR 
      ST-CLAIMTRN, 
      CLAIMRI, 
      bT-ClaimItem, 
      COVERAGE SCROLLING.

DEFINE QUERY CvrRec-Brw FOR 
      ST-CLAIMTRN, 
      CLAIMRI, 
      bT-RecoveryDet, 
      COVERAGE SCROLLING.

DEFINE QUERY DetItem-Brw FOR 
      T-ClaimItem, 
      BCOVERAGE SCROLLING.

DEFINE QUERY Item-Brw FOR 
      T-ClaimItem SCROLLING.

DEFINE QUERY Pay-Brw FOR 
      T-PayTo SCROLLING.

DEFINE QUERY Recov-Brw FOR 
      T-RecoveryDet, 
      bCoverage SCROLLING.

DEFINE QUERY sTp-Brw FOR 
      B-ClmDetails, 
      B-PERSONS SCROLLING.

DEFINE QUERY Veh-Brw FOR 
      ClmDetails SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Cvr-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Cvr-Brw Main-Frame _FREEFORM
  QUERY Cvr-Brw NO-LOCK DISPLAY
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" FORMAT "X(34)":U
            WIDTH 34.6 COLUMN-FONT 4
     /* CLAIMRI.ClaimedAmt - CLAIMRI.Deductible COLUMN-LABEL " Claimed - Deductible" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 */
      CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid COLUMN-LABEL " O/S Claim Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 COLUMN-FONT 8
      ST-CLAIMTRN.ClaimAmt COLUMN-LABEL " Claim    Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15 COLUMN-FONT 8
      CLAIMRI.RecovEval - CLAIMRI.Recovered COLUMN-LABEL " O/S Recovery Amt." FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 COLUMN-FONT 8
      ST-CLAIMTRN.RecoveryEval COLUMN-LABEL " Recov  Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 21 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15 COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 123.8 BY 4.95
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE TOOLTIP "Product Template".

DEFINE BROWSE CvrRec-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS CvrRec-Brw Main-Frame _FREEFORM
  QUERY CvrRec-Brw NO-LOCK DISPLAY
      COVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" FORMAT "X(34)":U
            WIDTH 34.6 COLUMN-FONT 4
     /* CLAIMRI.ClaimedAmt - CLAIMRI.Deductible COLUMN-LABEL " Claimed - Deductible" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 */
      CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid COLUMN-LABEL " O/S Claim Amount" FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12 COLUMN-FONT 8
      ST-CLAIMTRN.ClaimAmt COLUMN-LABEL " Claim    Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15 COLUMN-FONT 8
      CLAIMRI.RecovEval - CLAIMRI.Recovered COLUMN-LABEL " O/S Recovery Amt." FORMAT ">>>,>>>,>>>,>>9.99<":U
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9 COLUMN-FONT 8
      ST-CLAIMTRN.RecoveryEval COLUMN-LABEL " Recov  Evaluation" FORMAT "->>>,>>>,>>>,>>9.99<":U
            WIDTH 21 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 9 LABEL-BGCOLOR 15 COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 123.8 BY 4.95
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE TOOLTIP "Product Template".

DEFINE BROWSE DetItem-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS DetItem-Brw Main-Frame _FREEFORM
  QUERY DetItem-Brw DISPLAY
      bCOVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" FORMAT "X(34)":U
            WIDTH 34.6 COLUMN-FONT 4    
(IF T-ClaimItem.ClaimantType = "V" THEN "Veh." ELSE "TP." ) + STRING(T-ClaimItem.ClaimantNo)
     COLUMN-LABEL "Claimant " COLUMN-FONT 4 FORMAT "x(5)"
T-ClaimItem.ItemDesc  COLUMN-LABEL "Item "       FORMAT "x(15)"      COLUMN-FONT 4 
T-ClaimItem.ClaimEval COLUMN-LABEL "Claim!Evaluation " FORMAT "->>>,>>>,>>9.99<"  COLUMN-FONT 8 
T-ClaimItem.T-Os      COLUMN-LABEL "O/S Claim!Amount " FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 8 
T-ClaimItem.ClaimPaid COLUMN-LABEL "Claim!Settlment " FORMAT "->>>,>>>,>>9.99<"   COLUMN-FONT 8 
T-ClaimItem.RecovEval COLUMN-LABEL "Recovery!Evaluation "   FORMAT ">>>,>>>,>>9.99<" COLUMN-FONT 8 
ENABLE T-ClaimItem.ClaimPaid T-ClaimItem.RecovEval
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 123.8 BY 6.71
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE Item-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Item-Brw Main-Frame _FREEFORM
  QUERY Item-Brw DISPLAY
      T-ClaimItem.ItemDesc  COLUMN-LABEL "Item "       FORMAT "x(15)"      COLUMN-FONT 4 
T-ClaimItem.Pin       COLUMN-LABEL "Pin   "      FORMAT ">>>>>>>>" COLUMN-FONT 8 
T-ClaimItem.NAME      COLUMN-LABEL "Name  "      FORMAT "x(30)"    COLUMN-FONT 4 
T-ClaimItem.ClaimEval COLUMN-LABEL "Claim!Evaluation " FORMAT "->>>,>>>,>>9.99<"  COLUMN-FONT 8 
T-ClaimItem.T-Os      COLUMN-LABEL "O/S Claim!Amount " FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 8 
T-ClaimItem.ClaimPaid COLUMN-LABEL "Claim!Settlment " FORMAT "->>>,>>>,>>9.99<"   COLUMN-FONT 8 
T-ClaimItem.RecovEval COLUMN-LABEL "Recovery!Evaluation "   FORMAT ">>>,>>>,>>9.99<" COLUMN-FONT 8 
ENABLE T-ClaimItem.Pin T-ClaimItem.ClaimEval T-ClaimItem.ClaimPaid T-ClaimItem.RecovEval
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 123.8 BY 6.71
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE Pay-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Pay-Brw Main-Frame _FREEFORM
  QUERY Pay-Brw NO-LOCK DISPLAY
      T-PayTo.Pin       COLUMN-LABEL "Pin   "      FORMAT ">>>>>>>>" COLUMN-FONT 8 
T-PayTo.NAME      COLUMN-LABEL "Name  "      FORMAT "x(45)"    COLUMN-FONT 4 
T-PayTo.ClaimEval COLUMN-LABEL "Claim!Evaluation " FORMAT "->>>,>>>,>>9.99<"  COLUMN-FONT 8 
T-PayTo.T-Os      COLUMN-LABEL "O/S Claim!Amount " FORMAT "->>>,>>>,>>9.99<" COLUMN-FONT 8 
T-PayTo.ClaimPaid COLUMN-LABEL "Claim!Settlment " FORMAT "->>>,>>>,>>9.99<"   COLUMN-FONT 8 
T-PayTo.RecovEval COLUMN-LABEL "Recovery!Evaluation "   FORMAT ">>>,>>>,>>9.99<" COLUMN-FONT 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 123.8 BY 9.52
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE TOOLTIP "Product Template".

DEFINE BROWSE Recov-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Recov-Brw Main-Frame _FREEFORM
  QUERY Recov-Brw DISPLAY
      bCOVERAGE.Eng_Desc COLUMN-LABEL "Coverage Description" FORMAT "X(50)":U
          WIDTH 40 COLUMN-FONT 4    
/*(IF T-RecoveryDet.ClaimantType = "V" THEN "Veh." ELSE "TP." ) + STRING(T-RecoveryDet.ClaimantNo)
   COLUMN-LABEL "Claimant " COLUMN-FONT 4 FORMAT "x(5)"
T-RecoveryDet.ItemDesc  COLUMN-LABEL "Item "       FORMAT "x(15)"      COLUMN-FONT 4  */
T-RecoveryDet.RecovAmt   COLUMN-LABEL "Recovery!Evaluation"     FORMAT ">>>,>>>,>>>,>>9.99" WIDTH 20
T-RecoveryDet.T-OS       COLUMN-LABEL "O/S Recovery!Amount"     FORMAT ">>>,>>>,>>>,>>9.99" WIDTH 20
T-RecoveryDet.RecovPaid  COLUMN-LABEL "Recovery!Paid"     FORMAT "->>>,>>>,>>>,>>9.99" WIDTH 20
          T-RecoveryDet.REcoveryNotes COLUMN-LABEL "Credit Note!Reference" FORMAT "x(10)" WIDTH 20
ENABLE  T-RecoveryDet.RecovPaid T-RecoveryDet.REcoveryNotes
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 123.8 BY 6.71
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE.

DEFINE BROWSE sTp-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS sTp-Brw Main-Frame _STRUCTURED
  QUERY sTp-Brw NO-LOCK DISPLAY
      B-ClmDetails.ClaimantNo COLUMN-LABEL "No" FORMAT ">9":U WIDTH 4.4
            COLUMN-FONT 8
      B-ClmDetails.Pin FORMAT ">>>>>>>>":U COLUMN-FONT 8
      string(B-Persons.FirstName +  " " + B-Persons.Father + " "+ B-Persons.Family,"x(50)") COLUMN-LABEL "Name" FORMAT "x(40)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 62.6 BY 4.52
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE TOOLTIP "Third Parties Involved in Accident".

DEFINE BROWSE Veh-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Veh-Brw Main-Frame _STRUCTURED
  QUERY Veh-Brw NO-LOCK DISPLAY
      ClmDetails.ClaimantNo COLUMN-LABEL "No" FORMAT ">9":U WIDTH 4.4
            COLUMN-FONT 8
      ClmDetails.Brand FORMAT "X(25)":U WIDTH 19.8 COLUMN-FONT 4
      ClmDetails.PlateNo COLUMN-LABEL "Plate No" FORMAT "X(15)":U
            COLUMN-FONT 4
      ClmDetails.Year FORMAT "9999":U WIDTH 7.4 COLUMN-FONT 8
      ClmDetails.Liability FORMAT ">>9%":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 61.2 BY 4.52
         BGCOLOR 15 FGCOLOR 1 FONT 4 EXPANDABLE TOOLTIP "Vehicules Involved in Accident".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     Veh-Brw AT ROW 3.48 COL 3.2
     sTp-Brw AT ROW 3.48 COL 64.4
     Pay-Brw AT ROW 3.57 COL 3.2
     Cvr-Brw AT ROW 8.14 COL 3.2
     CvrRec-Brw AT ROW 8.14 COL 3.2
     Btn-Recovery AT ROW 13.19 COL 104.2
     Btn-Quotation AT ROW 13.19 COL 116.2
     LC_OPCur AT ROW 13.29 COL 19 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_OPCYDesc AT ROW 13.29 COL 25.2 COLON-ALIGNED NO-LABEL
     LD_OCAmount AT ROW 13.29 COL 54.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LD_FcAmount AT ROW 13.29 COL 99.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     ll_ApplyLoading AT ROW 13.43 COL 32.8
     ll_DedIsRecovery AT ROW 13.43 COL 61.8
     Recov-Brw AT ROW 14.38 COL 3.2
     Item-Brw AT ROW 14.43 COL 3.2
     DetItem-Brw AT ROW 14.43 COL 3.2
     B_DONE AT ROW 22.14 COL 42.8 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 22.14 COL 60.2 HELP
          "Abort Update & Exit"
     B_Reset AT ROW 22.14 COL 76.8
     Bn-Repair AT ROW 22.14 COL 111
     Lc_Claimant AT ROW 2.71 COL 1.2 COLON-ALIGNED NO-LABEL
     Ld_TotStlAmt AT ROW 2.76 COL 90.2 COLON-ALIGNED
     Lc_Cur AT ROW 21.19 COL 1.2 COLON-ALIGNED NO-LABEL
     RECT-164 AT ROW 1.05 COL 3.2
     RECT-166 AT ROW 21.91 COL 3.2
     "Claim Items" VIEW-AS TEXT
          SIZE 18.6 BY .95 AT ROW 1.38 COL 56
          FGCOLOR 1 FONT 23
     SPACE(53.99) SKIP(21.33)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Claim Items".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-ClmDetails B "?" ? ims ClmDetails
      TABLE: B-FACESS B "?" ? ims FACESS
      TABLE: B-PERSONS B "?" ? ims PERSONS
      TABLE: ST-CLAIMTRN T "SHARED" ? ims CLAIMTRN
      TABLE: T-CLAIMITEM T "NEW SHARED" NO-UNDO ims CLAIMITEM
      ADDITIONAL-FIELDS:
          Field ItemDesc as char
          Field Name     as char
          field Order    as int
          Field Sequence as int
          Field T-Os  as dec
          Field CanDupl as log
          field Deduct  as dec
          Index I-Index ClaimSerno
          CoverClass ClaimantType ClaimantNo
          Index B-Index Claimserno coverclass
          Item ClaimantType ClaimantNo
          index Seq Sequence
          
      END-FIELDS.
      TABLE: T-FACESS T "SHARED" NO-UNDO ims FACESS
      ADDITIONAL-FIELDS:
          FIELD Updated AS LOG FORMAT "yes/no"
          FIELD Covered AS LOG FORMAT "yes/no"
          FIELD Shares  AS CHAR FORMAT "X(100)"
          FIELD UserNotes AS CHAR FORMAT "X(100)"
          FIELD ManualCess AS LOG FORMAT "yes/no"
          FIELD XLossApplied AS LOG FORMAT "yes/"
          FIELD XLossFac     AS LOG FORMAT "yes/"
          FIELD XLossShare   AS DEC FORMAT ">>9.99%"
          FIELD XLossAmount  AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossSAR     AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossPaid    AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD XLossRecovery AS DEC FORMAT ">>>,>>>,>>>,>>9"
          FIELD RIShare  LIKE FACESS.CededPrem
          FIELD RIOrder  AS INT FORMAT ">9"
          FIELD XLNotes AS CHAR FORMAT "X(800)"
      END-FIELDS.
      TABLE: T-QUOTATION T "NEW SHARED" NO-UNDO ims QUOTATION
      ADDITIONAL-FIELDS:
          FIELD T-Desc AS CHAR
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
                                                                        */
/* BROWSE-TAB Veh-Brw RECT-166 Main-Frame */
/* BROWSE-TAB sTp-Brw Veh-Brw Main-Frame */
/* BROWSE-TAB Pay-Brw sTp-Brw Main-Frame */
/* BROWSE-TAB Cvr-Brw Pay-Brw Main-Frame */
/* BROWSE-TAB CvrRec-Brw Cvr-Brw Main-Frame */
/* BROWSE-TAB Recov-Brw ll_DedIsRecovery Main-Frame */
/* BROWSE-TAB Item-Brw Recov-Brw Main-Frame */
/* BROWSE-TAB DetItem-Brw Item-Brw Main-Frame */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn-Repair IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn-Quotation IN FRAME Main-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn-Quotation:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR BUTTON Btn-Recovery IN FRAME Main-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn-Recovery:HIDDEN IN FRAME Main-Frame           = TRUE.

ASSIGN 
       Cvr-Brw:NUM-LOCKED-COLUMNS IN FRAME Main-Frame     = 3.

ASSIGN 
       CvrRec-Brw:NUM-LOCKED-COLUMNS IN FRAME Main-Frame     = 3.

/* SETTINGS FOR BROWSE DetItem-Brw IN FRAME Main-Frame
   NO-ENABLE                                                            */
ASSIGN 
       DetItem-Brw:HIDDEN  IN FRAME Main-Frame                = TRUE
       DetItem-Brw:POPUP-MENU IN FRAME Main-Frame             = MENU POPUP-MENU-Item-Brw-2:HANDLE.

ASSIGN 
       Item-Brw:HIDDEN  IN FRAME Main-Frame                = TRUE
       Item-Brw:POPUP-MENU IN FRAME Main-Frame             = MENU POPUP-MENU-Item-Brw:HANDLE.

/* SETTINGS FOR FILL-IN Lc_Claimant IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Lc_Cur IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_OPCur IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_OPCur:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_OPCYDesc IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_OPCYDesc:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_FcAmount IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LD_FcAmount:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LD_OCAmount IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE 4                                               */
ASSIGN 
       LD_OCAmount:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR FILL-IN Ld_TotStlAmt IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE                                                 */
/* SETTINGS FOR TOGGLE-BOX ll_ApplyLoading IN FRAME Main-Frame
   NO-DISPLAY                                                           */
/* SETTINGS FOR TOGGLE-BOX ll_DedIsRecovery IN FRAME Main-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       ll_DedIsRecovery:HIDDEN IN FRAME Main-Frame           = TRUE.

/* SETTINGS FOR BROWSE Pay-Brw IN FRAME Main-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Pay-Brw:HIDDEN  IN FRAME Main-Frame                = TRUE
       Pay-Brw:NUM-LOCKED-COLUMNS IN FRAME Main-Frame     = 3.

ASSIGN 
       Recov-Brw:HIDDEN  IN FRAME Main-Frame                = TRUE.

/* SETTINGS FOR RECTANGLE RECT-164 IN FRAME Main-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-166 IN FRAME Main-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Veh-Brw:POPUP-MENU IN FRAME Main-Frame             = MENU POPUP-MENU-Veh-Brw:HANDLE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Cvr-Brw
/* Query rebuild information for BROWSE Cvr-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
    FOR EACH ST-CLAIMTRN NO-LOCK,
        EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                       AND CLAIMRI.RecType    = "1"
                       AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK,
         FIRST  bT-ClaimItem WHERE bT-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                            AND bT-ClaimItem.CoverClass   = St-ClaimTrn.Cover
                            AND bT-ClaimItem.ClaimantType = LC_ClaimantType
                            AND bT-ClaimItem.ClaimantNo   = Li_ClaimantNo   ,
          EACH COVERAGE OF ST-CLAIMTRN NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "ims.CLAIMRI.ClaimSerNo = PI_ClaimSerNo
  AND ims.CLAIMRI.RecType = ""1"" 
  AND ims.CLAIMRI.CoverClass = ims.CLAIMTRN.Cover"
     _Query            is NOT OPENED
*/  /* BROWSE Cvr-Brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE CvrRec-Brw
/* Query rebuild information for BROWSE CvrRec-Brw
     _START_FREEFORM


OPEN QUERY {&SELF-NAME}
        FOR EACH ST-CLAIMTRN NO-LOCK,
            EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                           AND CLAIMRI.RecType    = "1"
                           AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK,
           FIRST  bT-RecoveryDet WHERE bT-RecoveryDet.ClaimSerno   = Pi_ClaimSerno
                                   AND bT-RecoveryDet.CoverClass   = St-ClaimTrn.Cover,
          EACH COVERAGE OF ST-CLAIMTRN NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "ims.CLAIMRI.ClaimSerNo = PI_ClaimSerNo
  AND ims.CLAIMRI.RecType = ""1"" 
  AND ims.CLAIMRI.CoverClass = ims.CLAIMTRN.Cover"
     _Query            is OPENED
*/  /* BROWSE CvrRec-Brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE DetItem-Brw
/* Query rebuild information for BROWSE DetItem-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
    FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                           AND T-ClaimItem.Pin          = Li_PayToPin ,
        EACH BCOVERAGE WHERE BCoverage.Cover            = T-ClaimItem.CoverClass NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE DetItem-Brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Item-Brw
/* Query rebuild information for BROWSE Item-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
    FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                           AND T-ClaimItem.CoverClass   = LC_CoverClass
                           AND T-ClaimItem.ClaimantType = LC_ClaimantType
                           AND T-ClaimItem.ClaimantNo   = Li_claimantNo BY  T-ClaimItem.Order .
        /*EACH Persons WHERE Persons.Pin = T-ClaimItem.Pin  NO-LOCK OUTER-JOIN .*/
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Item-Brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Frame
/* Query rebuild information for DIALOG-BOX Main-Frame
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Pay-Brw
/* Query rebuild information for BROWSE Pay-Brw
     _START_FREEFORM

OPEN QUERY {&SELF-NAME}
        FOR EACH T-PayTo NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Query            is OPENED
*/  /* BROWSE Pay-Brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Recov-Brw
/* Query rebuild information for BROWSE Recov-Brw
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
    FOR EACH T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno   = Pi_ClaimSerno
                             AND T-RecoveryDet.Pin          = Li_PayToPin,
        EACH bCoverage WHERE bCoverage.Cover = T-RecoveryDet.CoverClass NO-LOCK .
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Recov-Brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE sTp-Brw
/* Query rebuild information for BROWSE sTp-Brw
     _TblList          = "B-ClmDetails,B-PERSONS OF B-ClmDetails"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _OrdList          = "ims.B-ClmDetails.ClaimantNo|yes"
     _Where[1]         = "B-ClmDetails.ClaimSerNo = Pi_claimSerno
 and B-ClmDetails.ClaimantType = ""T"""
     _FldNameList[1]   > Temp-Tables.B-ClmDetails.ClaimantNo
"B-ClmDetails.ClaimantNo" "No" ? "integer" ? ? 8 ? ? ? no ? no no "4.4" yes no no "U" "" ""
     _FldNameList[2]   > Temp-Tables.B-ClmDetails.Pin
"B-ClmDetails.Pin" ? ">>>>>>>>" "integer" ? ? 8 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"string(B-Persons.FirstName +  "" "" + B-Persons.Father + "" ""+ B-Persons.Family,""x(50)"")" "Name" "x(40)" ? ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE sTp-Brw */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Veh-Brw
/* Query rebuild information for BROWSE Veh-Brw
     _TblList          = "ims.ClmDetails"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _OrdList          = "ims.ClmDetails.ClaimantNo|yes"
     _Where[1]         = "ClmDetails.ClaimSerNo = Pi_ClaimSerno
 and ClmDetails.ClaimantType = ""V"""
     _FldNameList[1]   > ims.ClmDetails.ClaimantNo
"ClmDetails.ClaimantNo" "No" ? "integer" ? ? 8 ? ? ? no ? no no "4.4" yes no no "U" "" ""
     _FldNameList[2]   > ims.ClmDetails.Brand
"ClmDetails.Brand" ? "X(25)" "character" ? ? 4 ? ? ? no ? no no "19.8" yes no no "U" "" ""
     _FldNameList[3]   > ims.ClmDetails.PlateNo
"ClmDetails.PlateNo" "Plate No" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.ClmDetails.Year
"ClmDetails.Year" ? ? "integer" ? ? 8 ? ? ? no ? no no "7.4" yes no no "U" "" ""
     _FldNameList[5]   = ims.ClmDetails.Liability
     _Query            is OPENED
*/  /* BROWSE Veh-Brw */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON END-ERROR OF FRAME Main-Frame /* Claim Items */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON GO OF FRAME Main-Frame /* Claim Items */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* Claim Items */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Repair
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Repair Main-Frame
ON CHOOSE OF Bn-Repair IN FRAME Main-Frame /* Repair Order */
DO:
  IF LC_ClaimantType <> "V" THEN DO:
      MESSAGE "Please Select a Vehicle to print the Repair Order"
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClaimSerNo
                    AND ClmDetails.ClaimantType = LC_ClaimantType 
                    AND ClmDetails.ClaimantNo   = Li_ClaimantNo NO-LOCK NO-ERROR.
  IF NOT AVAIL ClmDetails THEN DO:
      MESSAGE "Please Select a Vehicle to print the Repair Order"
          VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  RUN PrintRepairOrder("ROD",STRING(Li_ClaimantNo)).
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Quotation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Quotation Main-Frame
ON CHOOSE OF Btn-Quotation IN FRAME Main-Frame /* Quotation */
DO:
  DEF VAR lc_Cancel       AS CHAR NO-UNDO.
  DEF VAR Ld_SpDed        AS DEC  NO-UNDO.
  ASSIGN LC_Program = GetProgram("Insur\Claims\MotorClaims\QuotationHelp.w", GL_Develop).
  RUN VALUE(LC_Program)(PI_ClaimSerno, ClmDetails.ClaimantNo,"V",(IF Pi_rectype = 4 THEN "View" ELSE Pc_Action),OUTPUT LC_cancel).
  IF LC_Cancel <> "CreateEval" THEN RETURN "".
  IF Pc_Action = "View" OR Pi_Rectype > 1  THEN RETURN "".
  FOR EACH T-Quotation WHERE T-Quotation.ClaimSerno  = Pi_ClaimSerno
                         AND T-Quotation.Vehno       = ClmDetails.ClaimantNo 
                         AND T-Quotation.Status_Code = "A" :
      RUN CreateQuotEval.
  END.
  /*new*/
  IF LOOKUP(GC_Codir,"NGI") > 0 AND ClmDetails.ClaimantNo = 1 AND ClmDetails.Liability <>  0 AND 
    ClmDetails.DriverAge <> 0 AND ClmDetails.DriverAge < Li_DrvAge THEN DO:
    FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                           AND T-ClaimItem.ClaimantType = "V"
                           AND T-ClaimItem.ClaimantNo   = 1
                           AND lookup(T-ClaimItem.ITEM, LC_Xpert + "," + LC_Deductible) =  0 NO-LOCK :
        ASSIGN  Ld_SpDed = Ld_SpDed + T-ClaimItem.ClaimEval.
    END.
      
    FIND T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                       AND T-ClaimItem.ClaimantType = "V"
                       AND T-ClaimItem.ClaimantNo   = 1
                       AND T-ClaimItem.ITEM = {&Item-SpDed} NO-LOCK NO-ERROR.
    IF NOT AVAIL T-ClaimItem  THEN DO:
        /*nothing*/
    END.
    ELSE DO :
        ASSIGN T-ClaimItem.Pin       = Polcom.Pin 
               T-ClaimItem.ClaimEval = /*T-ClaimItem.ClaimEval*/ - round(Ld_SpDed * Ld_MinDriverAgeDeductPct / 100,0).
    END.    /*new*/
  END.
  RUN OpenCvrQuery.
  IF NOT AVAIL ST-CLAIMTRN THEN RETURN "Error".
  ASSIGN St-ClaimTrn.ClaimAmt     = 0      .
  FOR EACH B-ClaimItem WHERE B-ClaimItem.CoverClass = ST-ClaimTrn.Cover NO-LOCK :
      ASSIGN St-ClaimTrn.ClaimAmt     = St-ClaimTrn.ClaimAmt     + B-ClaimItem.ClaimEval.
  END.
  
  {&OPEN-QUERY-ITEM-BRW}

  RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn-Recovery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn-Recovery Main-Frame
ON CHOOSE OF Btn-Recovery IN FRAME Main-Frame /* Recovery */
DO:
  DEF VAR Li_ShowRecovery AS INT  NO-UNDO.
  
  ASSIGN li_ShowREcovery = (IF (Pc_Action = "View" OR Pi_Rectype = 4) THEN Li_LastEval ELSE Li_LastEval + 1).
  ASSIGN LC_Program = GetProgram("Insur\Claims\MotorClaims\RecoveryDetails.w", GL_Develop).
  RUN VALUE(LC_Program)(INPUT Pi_claimSerno,(IF Pi_Rectype = 4 THEN "View" ELSE Pc_Action),Li_ShowRecovery).
  RUN OpenCvrQuery.
  /*Cvr-Brw:REFRESH().*/
  ll_UpdateRecovery = TRUE.
  /*
  IF CAN-FIND (FIRST T-ClaimItem WHERE T-ClaimItem.ClaimSerno = Pi_ClaimSerno
                                   AND T-ClaimITem.RecovEval <> 0 NO-LOCK )
      THEN ASSIGN ll_filledRecov = TRUE.
  ELSE IF CAN-FIND (FIRST St-ClaimTrn WHERE St-ClaimTrn.RecoveryEval <> 0 ) THEN
                LL_FilledRecov = FALSE.
  ELSE LL_FilledRecov = TRUE. */
  RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Main-Frame
ON CHOOSE OF B_Cancel IN FRAME Main-Frame /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.  
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DONE Main-Frame
ON CHOOSE OF B_DONE IN FRAME Main-Frame /* OK */
DO:
  RUN CommitChanges.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  IF LL_Commit AND PC_Action <> "VIEW" AND Pi_RecType = 1 AND LOOKUP(GC_Codir,"NGI") > 0 THEN DO:
      MESSAGE "Do you want to print repair order report?"
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Please Confirm Action" UPDATE LL_Work.
      IF LL_Work THEN DO:
          RUN PrepareRepairOrder  . 
          IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
      END.
  END.
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Reset
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Reset Main-Frame
ON CHOOSE OF B_Reset IN FRAME Main-Frame /* Reset */
DO:
  IF Pc_Action <> "Add" THEN RETURN "".
  RUN ResetEvaluation.
/*
  FOR EACH ClmDetails WHERE ClmDetails.ClaimSerno = Pi_claimSErno :
     IF INDEX(ClmDetails.WordIdx, "TL#") > 0 THEN DO: 
         MESSAGE "Total Loss Case , Re-Evaluation cannot be done ".
         RETURN "error".
     END.
  END.*/

  FOR EACH ClmDetails WHERE ClmDetails.ClaimSerno = Pi_claimSErno :
     IF INDEX(ClmDetails.WordIdx, "TL#") > 0 THEN DO: 
        DO i = 1 TO NUM-ENTRIES(ClmDetails.WordIdx," "):
            IF ENTRY(i,ClmDetails.WordIdx," ") BEGINS "TL#" THEN DO:
                ASSIGN ClmDetails.WordIdx = REPLACE(ClmDetails.WordIdx,ENTRY(i,ClmDetails.WordIdx," "),"")
                       ClmDetails.WordIdx = REPLACE(ClmDetails.WordIdx,"  "," ") .
            END.
        END.
     END.
  END.



END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Cvr-Brw
&Scoped-define SELF-NAME Cvr-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cvr-Brw Main-Frame
ON END-ERROR OF Cvr-Brw IN FRAME Main-Frame
DO:
   IF PC_Action = "Add" THEN DO:
      APPLY "CHOOSE" TO B_Cancel.
   END.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cvr-Brw Main-Frame
ON ENTRY OF Cvr-Brw IN FRAME Main-Frame
DO:
   {incl\TM-FixAVC.i}
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cvr-Brw Main-Frame
ON VALUE-CHANGED OF Cvr-Brw IN FRAME Main-Frame
DO:
  IF AVAIL ST-ClaimTrn THEN DO :
      LC_CoverClass = St-Claimtrn.cover.
      Cvr-Brw:TOOLTIP = COVERAGE.Eng_Desc.
  END.
  ELSE 
      LC_CoverClass = "" .
  RUN OpenItemQuery.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME CvrRec-Brw
&Scoped-define SELF-NAME CvrRec-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CvrRec-Brw Main-Frame
ON END-ERROR OF CvrRec-Brw IN FRAME Main-Frame
DO:
   IF PC_Action = "Add" THEN DO:
      APPLY "CHOOSE" TO B_Cancel.
   END.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CvrRec-Brw Main-Frame
ON ENTRY OF CvrRec-Brw IN FRAME Main-Frame
DO:
   {incl\TM-FixAVC.i}
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CvrRec-Brw Main-Frame
ON VALUE-CHANGED OF CvrRec-Brw IN FRAME Main-Frame
DO:
  IF AVAIL ST-ClaimTrn THEN DO :
      LC_CoverClass = St-Claimtrn.cover.
  END.
  ELSE 
      LC_CoverClass = "" .
  RUN OpenRecovQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME DetItem-Brw
&Scoped-define SELF-NAME DetItem-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DetItem-Brw Main-Frame
ON ENTRY OF DetItem-Brw IN FRAME Main-Frame
DO:
  {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DetItem-Brw Main-Frame
ON ROW-LEAVE OF DetItem-Brw IN FRAME Main-Frame
DO:
  /*RUN PinLeave.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL DetItem-Brw Main-Frame
ON VALUE-CHANGED OF DetItem-Brw IN FRAME Main-Frame
DO:
  ASSIGN Item-Brw:TOOLTIP = T-ClaimItem.NAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Item-Brw
&Scoped-define SELF-NAME Item-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Item-Brw Main-Frame
ON ENTRY OF Item-Brw IN FRAME Main-Frame
DO:
  {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Item-Brw Main-Frame
ON ROW-LEAVE OF Item-Brw IN FRAME Main-Frame
DO:
  /*RUN PinLeave.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Item-Brw Main-Frame
ON VALUE-CHANGED OF Item-Brw IN FRAME Main-Frame
DO:
  ASSIGN Item-Brw:TOOLTIP = T-ClaimItem.NAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_OPCur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_OPCur Main-Frame
ON END-ERROR OF LC_OPCur IN FRAME Main-Frame /* Settlement C/Y */
DO:
   ASSIGN LC_OPCur = POLCOM.Cur_Code
          LC_OPCur:SCREEN-VALUE = POLCOM.Cur_Code.
   APPLY "CHOOSE" TO B_Cancel.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_OPCur Main-Frame
ON ENTRY OF LC_OPCur IN FRAME Main-Frame /* Settlement C/Y */
DO:
  ASSIGN LD_OCAmount       = 0   
         LD_FcAmount         = 0  .
  DISP LD_OCAmount  WITH FRAME Main-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_OPCur Main-Frame
ON LEAVE OF LC_OPCur IN FRAME Main-Frame /* Settlement C/Y */
DO:
   ASSIGN LC_OPCur.
   RUN lib\GetCYDes.p (LC_OPCur, no, OUTPUT LC_Work).
   IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Invalid Currency Code!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_OPCYDesc = ENTRY(2,LC_Work).
          /*LI_OCDec    = INTEGER(ENTRY(3,LC_Work))*/
         LD_OCAmount:LABEL = "Amt/ " + LC_OPCYDesc.
         LI_OCDec  = INTEGER(ENTRY(3, LC_Work)). 
   DISPLAY LC_OPCYDesc WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_FcAmount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_FcAmount Main-Frame
ON END-ERROR OF LD_FcAmount IN FRAME Main-Frame /* Amount */
DO:
   APPLY "CHOOSE" TO B_Cancel.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_OCAmount
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_OCAmount Main-Frame
ON END-ERROR OF LD_OCAmount IN FRAME Main-Frame /* Amount */
DO:
   APPLY "CHOOSE" TO B_Cancel.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_OCAmount Main-Frame
ON LEAVE OF LD_OCAmount IN FRAME Main-Frame /* Amount */
DO:
   DEF VAR LD_CVAmount AS DEC    NO-UNDO.
   
   /*IF DECIMAL({&SELF-NAME}:SCREEN-VALUE) < 0 THEN RETURN NO-APPLY. */
   ASSIGN LD_OCAmount.
   /*IF LD_OCAmount < 0 THEN DO:
      MESSAGE "Invalid Operation Amount in" LC_OPCYDesc SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END. */
   ASSIGN LD_CVAmount = LD_OCAmount.
   IF LC_OPCur <> POLCOM.Cur_Code THEN DO:
      CASE LC_OPCur: 
           WHEN "01" THEN DO:
                ASSIGN LD_CVAmount = ROUND(LD_OCAmount / LD_CYRate, LI_CurDec)
                       LD_AmountLC = LD_OCAmount
                       LD_AmountCC = (IF LC_OPCur = LC_CCur 
                                         THEN LD_OCAmount
                                         ELSE ROUND(LD_AmountLC / LD_CCRate, LI_CCDec)).
            END.
           OTHERWISE DO:
                RUN lib\GetCYRat.p (TODAY, LC_OPCur,  OUTPUT LD_OPCYRate).
                ASSIGN LD_AmountLC = ROUND(LD_OCAmount * LD_OPCYRate, LI_LCDec)
                       LD_AmountCC = (IF LC_OPCur = LC_CCur 
                                         THEN LD_OCAmount
                                         ELSE ROUND(LD_AmountLC / LD_CCRate, LI_CCDec))
                       LD_CVAmount = ROUND(LD_OCAmount * LD_OPCYRate / LD_CYRate, LI_CurDec).
            END.
      END CASE.
   END.
   ELSE DO:
      ASSIGN LD_AmountLC = ROUND(LD_OCAmount * LD_ToLCRate, LI_LCDec)
             LD_AmountCC = ROUND(LD_OCAmount * LD_ToCCRate, LI_CCDec).
   END.
/*   IF PI_RecType = 5 THEN DO:
      ASSIGN LD_RecoveryEval = LD_CVAmount.
   END.
   ELSE DO:*/
      ASSIGN LD_FcAmount = LD_CVAmount.
      DISPLAY LD_FcAmount WITH FRAME MAIN-FRAME.
   /*END.      */
   /*RUN ResetSpcFacult. later */
      RUN UpdatePayTo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ll_ApplyLoading
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ll_ApplyLoading Main-Frame
ON VALUE-CHANGED OF ll_ApplyLoading IN FRAME Main-Frame /* Drv. Age Excess? */
DO:
    DEF VAR Ld_SpDed AS DEC NO-UNDO.
  ASSIGN {&self-name}.
  /*new*/
  IF LOOKUP(GC_Codir,"NGI") > 0 AND ClmDetails.ClaimantNo = 1 AND ClmDetails.Liability <>  0 AND 
    ClmDetails.DriverAge <> 0 AND ClmDetails.DriverAge < Li_DrvAge THEN DO:
    FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                           AND T-ClaimItem.ClaimantType = "V"
                           AND T-ClaimItem.ClaimantNo   = 1
                           AND lookup(T-ClaimItem.ITEM, LC_Xpert + "," + LC_Deductible) =  0 NO-LOCK :
        ASSIGN  Ld_SpDed = Ld_SpDed + T-ClaimItem.ClaimEval.
    END.
  END.
  FIND T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                     AND T-ClaimItem.ClaimantType = "V"
                     AND T-ClaimItem.ClaimantNo   = 1
                     AND T-ClaimItem.ITEM = {&Item-SpDed} NO-LOCK NO-ERROR.
  IF NOT AVAIL T-ClaimItem  THEN DO:
        RETURN "".
  END.
  ELSE DO :
    ASSIGN T-ClaimItem.Pin       = Polcom.Pin 
           T-ClaimItem.ClaimEval = /*T-ClaimItem.ClaimEval*/ - ROUND(Ld_SpDed * Ld_MinDriverAgeDeductPct / 100,0).
  END.    /*new*/
  RUN OpenCvrQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ll_DedIsRecovery
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ll_DedIsRecovery Main-Frame
ON VALUE-CHANGED OF ll_DedIsRecovery IN FRAME Main-Frame /* Consider Deductible as Recovery */
DO:
  ASSIGN {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Add_Item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Add_Item Main-Frame
ON CHOOSE OF MENU-ITEM m_Add_Item /* Add Item */
DO:
  RUN AddItem.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Add_Item-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Add_Item-2 Main-Frame
ON CHOOSE OF MENU-ITEM m_Add_Item-2 /* Add Item */
DO:
  RUN AddItem.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Delete_Item
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Delete_Item Main-Frame
ON CHOOSE OF MENU-ITEM m_Delete_Item /* Delete Item */
DO:
  RUN DeleteItem.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Delete_Item-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Delete_Item-2 Main-Frame
ON CHOOSE OF MENU-ITEM m_Delete_Item-2 /* Delete Item */
DO:
  RUN DeleteItem.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Details Main-Frame
ON CHOOSE OF MENU-ITEM m_Details /* Details */
DO:
  RUN ShowItemDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Details-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Details-2 Main-Frame
ON CHOOSE OF MENU-ITEM m_Details-2 /* Details */
DO:
  RUN ShowItemDetails.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_View_Details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_View_Details Main-Frame
ON CHOOSE OF MENU-ITEM m_View_Details /* View Details */
DO:
    ASSIGN LC_Program = GetProgram("Insur\Claims\MotorClaims\DetailsOfVehicle.w", GL_Develop).
    RUN VALUE(LC_Program)(PI_ClaimSerNo,ClmDetails.ClaimantNo,"V").

  RETURN "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Pay-Brw
&Scoped-define SELF-NAME Pay-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pay-Brw Main-Frame
ON END-ERROR OF Pay-Brw IN FRAME Main-Frame
DO:
   IF PC_Action = "Add" THEN DO:
      APPLY "CHOOSE" TO B_Cancel.
   END.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pay-Brw Main-Frame
ON ENTRY OF Pay-Brw IN FRAME Main-Frame
DO:
   {incl\TM-FixAVC.i}
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Pay-Brw Main-Frame
ON VALUE-CHANGED OF Pay-Brw IN FRAME Main-Frame
DO:
   IF AVAIL T-PayTo  THEN  DO:
       ASSIGN Li_PayToPin = T-PayTo.Pin .
       IF Pc_Action <> "View" THEN DO:
           ASSIGN LC_OpCur    = T-PayTo.Cur_Code
                  Ld_OcAmount = T-PayTo.OC_Amt
                  Ld_FcAmount = T-PayTo.Fc_Amt.
           DISP LC_OpCur ld_OcAmount ld_FcAmount WITH FRAME Main-Frame. 
       END.
   END.
   IF Pi_RecType = 5 THEN RUN OpenRecovQuery.
   ELSE 
    RUN OpenDetItemQuery.
   
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Recov-Brw
&Scoped-define SELF-NAME Recov-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Recov-Brw Main-Frame
ON ENTRY OF Recov-Brw IN FRAME Main-Frame
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME sTp-Brw
&Scoped-define SELF-NAME sTp-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL sTp-Brw Main-Frame
ON ENTRY OF sTp-Brw IN FRAME Main-Frame
DO:
    {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL sTp-Brw Main-Frame
ON VALUE-CHANGED OF sTp-Brw IN FRAME Main-Frame
DO:
    IF AVAIL B-ClmDetails THEN 
       ASSIGN LC_ClaimantType = B-ClmDetails.ClaimantType
              Li_ClaimantNo   = B-ClmDetails.ClaimantNo
              LC_Claimant:SCREEN-VALUE = " Third Party " + STRING(Li_claimantNo) .
    ASSIGN Btn-Quotation:SENSITIVE = FALSE. 
    RUN OpenCvrQuery.
    APPLY "Value-changed" TO Cvr-Brw.
    

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Veh-Brw
&Scoped-define SELF-NAME Veh-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Veh-Brw Main-Frame
ON ENTRY OF Veh-Brw IN FRAME Main-Frame
DO:
   {incl\TM-FixAVC.i}
       
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Veh-Brw Main-Frame
ON VALUE-CHANGED OF Veh-Brw IN FRAME Main-Frame
DO:
    IF AVAIL ClmDetails THEN 
       ASSIGN LC_ClaimantType = ClmDetails.ClaimantType
              Li_ClaimantNo   = ClmDetails.ClaimantNo 
              LC_Claimant:SCREEN-VALUE = " Vehicule " + STRING(Li_claimantNo)
              LC_Claimant:FGCOLOR = 12 .
    IF Pi_RecType = 1 AND 
        CAN-FIND (FIRST T-Quotation WHERE  T-Quotation.ClaimSerno = Pi_ClaimSerno
                                      AND T-Quotation.VehNo       = Li_ClaimantNo NO-LOCK )
        THEN    DO:
            ASSIGN Btn-Quotation:SENSITIVE = TRUE. 
    END.
    ELSE 
         ASSIGN Btn-Quotation:SENSITIVE = FALSE. 
        
   

    RUN OpenCvrQuery.
    APPLY "Value-changed" TO Cvr-Brw.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Cvr-Brw
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
ON "Help" OF T-ClaimItem.Pin  IN BROWSE Item-Brw 
DO:
    RUN PinHelp.
END.
ON "Leave" OF T-ClaimItem.Pin IN BROWSE Item-Brw
DO:
    RUN PinLeave.
END.
ON "Leave" OF T-ClaimItem.ClaimEval IN BROWSE Item-Brw
DO:
    RUN UpdateTotals.
END.
ON "Leave" OF T-ClaimItem.RecovEval IN BROWSE Item-Brw
DO:
    RUN UpdateTotals.
END.
ON "Leave" OF T-ClaimItem.ClaimPaid IN BROWSE DetItem-Brw
DO:
    RUN UpdateStlTotal.
END.
ON "Leave" OF T-RecoveryDet.RecovPaid IN BROWSE Recov-Brw
DO:
    RUN UpdateRecovTotal.
END.
ON "Leave" OF T-ClaimItem.RecovEval IN BROWSE DetItem-Brw
DO:
    RUN UpdateDeductTotal.
END.
ON "Leave" OF T-RecoveryDet.RecoveryNotes IN BROWSE Recov-Brw
DO:
    RUN SaveRecoveryNotes.
END.


MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN BeforeEnable.
  IF RETURN-VALUE <> "" THEN UNDO ,RETURN "Error".
  RUN enable_UI.
  RUN SetFrame.
  IF RETURN-VALUE <> "" THEN UNDO , RETURN "Error".
  WAIT-FOR /*GO OF FRAME {&FRAME-NAME}. */
      CHOOSE OF b_cANCEL OR CHOOSE OF B_dONE OR CHOOSE OF B_Reset.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AddItem Main-Frame 
PROCEDURE AddItem :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :

FIND CURRENT T-Claimitem NO-LOCK NO-ERROR.
IF NOT AVAIL T-ClaimItem THEN RETURN "".
IF NOT T-ClaimItem.CanDupl  THEN RETURN "".

IF LOOKUP(T-ClaimItem.ITEM,LC_Deductible) > 0  THEN DO:
    MESSAGE "You cannot duplicate Deductible Record!"
        VIEW-AS ALERT-BOX INFORMATION.
    RETURN "".
END.

CREATE BT-ClaimItem.
ASSIGN Bt-ClaimItem.ClaimSerno    = T-ClaimItem.ClaimSerno
       Bt-ClaimItem.CoverClass    = T-ClaimItem.CoverClass   
       Bt-ClaimItem.ITEM          = T-ClaimItem.ITEM        
       Bt-ClaimItem.ClaimantType  = T-ClaimItem.ClaimantType
       Bt-ClaimItem.ClaimantNo    = T-ClaimItem.ClaimantNo  
       Bt-ClaimItem.Pin           = 0 
       BT-ClaimItem.Order         = T-ClaimItem.Order
       BT-ClaimItem.ItemDesc      = T-ClaimItem.ItemDesc  
       Bt-Claimitem.CanDupl       = T-ClaimItem.CanDupl .    

FIND LAST T-ClaimItem USE-INDEX Seq NO-LOCK NO-ERROR.
ASSIGN Bt-ClaimItem.Sequence       = T-claimItem.Sequence + 1 .
RUN OpenItemQuery.       

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BeforeEnable Main-Frame 
PROCEDURE BeforeEnable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

    FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
    FIND Claims WHERE Claims.ClaimSerno = Pi_ClaimSerno NO-LOCK  NO-ERROR.
    IF NOT AVAIL Claims THEN RETURN "Error".
    FIND Polcom WHERE Polcom.Pol_Serno = Claims.Pol_Serno NO-LOCK NO-ERROR.
    IF NOT AVAIL Polcom  THEN RETURN "Error".
    FIND Product WHERE Product.Product = Polcom.Product NO-LOCK NO-ERROR.
    IF NOT AVAIL Product THEN RETURN "Error".
    FIND Persons WHERE Persons.Pin = Polcom.Pin NO-LOCK NO-ERROR.
    IF NOT AVAIL Persons THEN RETURN "Error".
    FIND Smamvi WHERE Smamvi.Pol_Serno = Claims.Pol_Serno 
                  AND SMAMVI.SMA_No = CLAIMS.SMA_No NO-LOCK NO-ERROR.
    IF NOT AVAIL Smamvi  THEN DO :
        MESSAGE "Motor Record was not found!"
            VIEW-AS ALERT-BOX ERROR.
        /*RETURN "Error".*/
    END.
    FIND MotorClaim WHERE MotorClaim.ClaimSerno = Claims.ClaimSerno  NO-LOCK  NO-ERROR.
    IF NOT AVAIL MotorClaim THEN do:
        MESSAGE "Please enter motor claims Details first!"
        VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF MotorClaim.MotorErrors <> "" THEN DO:
        MESSAGE "Incorrect Motor Data!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.  
    IF Pc_Action <> "View" THEN DO:
        FIND Claims WHERE Claims.ClaimSerno = Pi_ClaimSerno SHARE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAIL Claims THEN DO:
            RUN LockedMsg.
            RETURN "Error".
        END.
        FIND MotorClaim WHERE MotorClaim.ClaimSerno = Claims.ClaimSerno  SHARE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAIL MotorClaim THEN do:
            IF LOCKED MotorClaim THEN 
                   MESSAGE "Motor Claim Record is Currently Locked by Another User" SKIP
                           "Please, Try Sometimes Later" SKIP(1)
                        VIEW-AS ALERT-BOX INFORMATION.  
                    FIND MotorClaim WHERE MotorClaim.ClaimSerno = Pi_ClaimSerno NO-LOCK NO-ERROR.
            RETURN "Error".
        END.

    END.
    RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE bkp Main-Frame 
PROCEDURE bkp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
                        /*FIND T-RecoveryDet WHERE T-RecoveryDet.CoverClass = ENTRY(1,LC_DedRec)
                                             AND T-RecoveryDet.Pin        = Polcom.Pin NO-ERROR.
                        IF NOT AVAIL T-RecoveryDet  THEN DO:
                            MESSAGE ""
                                VIEW-AS ALERT-BOX ERROR.
                            RETURN "Error".
                        END.
                        ASSIGN T-RecoveryDet.RecovAmt = T-RecoveryDet.RecovAmt - DEC(ENTRY(3,LC_DedRec)).
                        IF T-RecoveryDet.RecovAmt = 0 THEN DO: 
                            IF T-RecoveryDet.RecovPaid = 0  THEN 
                                DELETE T-RecoveryDet.
                            ELSE DO :
                                MESSAGE "You have already recovered " + STRING(T-RecoveryDet.RecovPaid) " FROM Insured !"
                                    VIEW-AS ALERT-BOX ERROR.
                                RETURN "Error".
                            END.
                        END. 
                        IF ENTRY(2,LC_DedRec) <> "" THEN DO:
                            FIND T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                                               AND T-ClaimItem.CoverClass   = ENTRY(1,LC_DedRec)
                                               AND T-ClaimItem.ITEM         = ENTRY(2,LC_DedRec) 
                                               AND T-ClaimItem.ClaimantType = ENTRY(3,LC_DedRec) 
                                               AND T-ClaimItem.ClaimantNo   = INT(ENTRY(4,LC_DedRec))
                                               AND T-ClaimItem.Pin          = INT(ENTRY(5,LC_DedRec))  NO-ERROR.
                            IF  AVAIL T-ClaimItem  THEN DO:
                                MESSAGE ""
                                    VIEW-AS ALERT-BOX ERROR.
                                RETURN "Error".
                            END.
                            ASSIGN T-ClaimItem.RecovEval = T-ClaimItem.RecovEval - DEC(ENTRY(6,LC_DedRec)).
                        END. /*if item <> "" */ already done in set frame */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckCompatibleCovers Main-Frame 
PROCEDURE CheckCompatibleCovers :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
            /*
            FOR EACH ST-CLAIMTRN WHERE ST-CLAIMTRN.ClaimAmt <> 0 NO-LOCK,
                EACH B-COVERAGE WHERE B-COVERAGE.Cover = ST-CLAIMTRN.Cover NO-LOCK,
                EACH CODES WHERE CODES.Tbl_Name = "_CLAIM-CONTROL"
                             AND CODES.CODE = TRIM(Claims.Product) + "." +  TRIM(ST-CLAIMTRN.Cover) NO-LOCK:
                cCoversList = "".
                FOR EACH BST-CLAIMTRN WHERE BST-CLAIMTRN.ClaimAmt <> 0
                                        AND BST-CLAIMTRN.Cover <> ST-CLAIMTRN.Cover NO-LOCK,
                    EACH C-COVERAGE WHERE C-COVERAGE.Cover = BST-CLAIMTRN.Cover NO-LOCK:
                    IF LOOKUP(BST-CLAIMTRN.Cover, CODES.Frn_Full) = 0 THEN DO:
                       cCoversList = cCoversList + "|" + BST-CLAIMTRN.Cover + " - " + C-COVERAGE.Eng_Desc. 
                    END.
                END.
                IF cCoversList <> "" THEN DO:
                   cCoversList = TRIM(cCoversList).
                    MESSAGE "Claiming on Cover:" ST-CLAIMTRN.Cover "-" B-COVERAGE.Eng_Desc SKIP(1)
                            "Cannot Co-Exist with a Claim on" 
                            (IF NUM-ENTRIES(cCoversList, "|") > 2
                                THEN "any of the following Covers:" 
                                ELSE ":") SKIP
                            REPLACE(cCoversList, "|", CHR(10)) SKIP(1)
                        VIEW-AS ALERT-BOX ERROR.
                    RETURN "ERROR".
                END.
            END. already done in claimamt */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckEvalAmount Main-Frame 
PROCEDURE CheckEvalAmount :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                   AND CLAIMRI.RecType    = "1" NO-LOCK:

    FIND POLATM WHERE POLATM.Pol_SerNo = CLAIMS.Pol_SerNo
                  AND POLATM.SMA_No    = LI_SMANo
                  AND POLATM.Cover     = CLAIMRI.CoverClass NO-LOCK NO-ERROR.
    IF NOT AVAIL POLATM THEN DO:
        MESSAGE "Cover: " + CLAIMRI.CoverClass + " is NOT Covered!".
        RETURN "ERROR".
    END.

    FIND FIRST ST-CLAIMTRN WHERE ST-CLAIMTRN.Cover = CLAIMRI.CoverClass NO-LOCK NO-ERROR.
    IF ST-CLAIMTRN.ClaimAmt > POLATM.SI_Amt AND 
        (GC_CoDir <> "SNA" OR (GC_CoDir = "SNA" AND NOT PRODUCT.Group_Pol)) THEN DO:
        MESSAGE "Cover: " + POLATM.Cover + " Exceeding Sum Insured!".
        RETURN "ERROR".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckRequirements Main-Frame 
PROCEDURE CheckRequirements :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   LL_MissingReq = CAN-FIND(FIRST CLAIMSRQ WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.CLaimSerNo 
                                             AND CLAIMSRQ.ReqStatus = "1" NO-LOCK).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckSalvageRecov Main-Frame 
PROCEDURE CheckSalvageRecov :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :


DEF BUFFER B-RecoveryDet FOR RecoveryDet.
FIND B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno = Pi_ClaimSerno 
                     AND B-RecoveryDet.CoverClass = T-RecoveryDet.CoverClass
                     AND B-RecoveryDet.Pin        = T-RecoveryDet.Pin
                     AND B-RecoveryDet.ClaimSeq   = Li_LastEval NO-LOCK NO-ERROR.
IF AVAIL B-RecoveryDet AND B-RecoveryDet.REcoveryNotes = "Salvage" AND B-RecoveryDet.RecovAmt <> T-RecoveryDet.RecovAmt THEN DO:
    MESSAGE "Recovery Due to Salvage Operation cannot be changed!"
            VIEW-AS ALERT-BOX ERROR.
    RETURN "Error".
END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckTotalLoss Main-Frame 
PROCEDURE CheckTotalLoss :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    DEF VAR Li_Veh AS INT NO-UNDO.
    
    IF LC_TotalLoss = "" THEN RETURN "".
    ASSIGN LC_TOTALLOSS = SUBSTR(LC_tOTALLOSS,1).
    DO i =  1 TO NUM-ENTRIES(LC_TotalLoss) :
        ASSIGN li_veh = INT(ENTRY(i,LC_totalLoss)).
        IF  li_veh = 0  THEN NEXT.
        FIND  T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno 
                            AND T-ClaimItem.ITEM         = "TL"
                            AND T-ClaimItem.ClaimantType = "V"
                            AND T-ClaimItem.ClaimantNo   = Li_Veh   
                            AND T-ClaimItem.Pin  <> 0 NO-LOCK  NO-ERROR.
        IF NOT AVAIL T-ClaimItem  THEN DO:
            MESSAGE "Total Loss Item has been deleted !" SKIP(1)
                    "Cannot Proceed with Evaluation" 
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
            
        

        /*
        FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno 
                               AND T-ClaimItem.ClaimantType = "V"
                               AND T-ClaimItem.ClaimantNo   = Li_Veh   
                               AND T-ClaimItem.Pin  <> 0 NO-LOCK :
            
            FIND ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno   =  T-ClaimItem.ClaimSerno
                                AND ClaimItemTrn.CoverClass   =  T-ClaimItem.CoverClass  
                                AND ClaimItemTrn.ITEM         =  T-ClaimItem.ITEM 
                                AND ClaimItemTrn.ClaimantType =  T-ClaimItem.ClaimantType 
                                AND ClaimItemTrn.ClaimantNo   =  T-Claimitem.ClaimantNo 
                                AND ClaimItemTrn.Pin          =  T-ClaimItem.Pin 
                                AND ClaimItemTrn.ClaimSeq     =  Li_LastEval NO-LOCK NO-ERROR.
            IF NOT AVAIL ClaimItemTrn THEN DO:
                
                    MESSAGE "An Evaluation Item has been Added !"   SKIP(1)
                            "Cannot Proceed with New Evaluation."
                        VIEW-AS ALERT-BOX ERROR.
                    RETURN "Error".
                
            END.
            IF ClaimItemTrn.ClaimEval <> T-ClaimItem.ClaimEval THEN DO:
                MESSAGE "Vehicle" STRING(Li_Veh) "has Total Loss Status !" SKIP(1)
                         "Evaluation cannot be changed !"
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
        END.

        FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno   =  Pi_ClaimSerno
                                AND ClaimItemTrn.ClaimantType =  "V"
                                AND ClaimItemTrn.ClaimantNo   =  Li_Veh
                                AND ClaimItemTrn.ClaimSeq     =  Li_LastEval NO-LOCK :
            
            FIND T-ClaimItem WHERE T-ClaimItem.ClaimSerno   =  ClaimItemTrn.ClaimSerno
                                AND T-ClaimItem.CoverClass   =  ClaimItemTrn.CoverClass  
                                AND T-ClaimItem.ITEM         =  ClaimItemTrn.ITEM 
                                AND T-ClaimItem.ClaimantType =  ClaimItemTrn.ClaimantType 
                                AND T-ClaimItem.ClaimantNo   =  ClaimItemTrn.ClaimantNo 
                                AND T-ClaimItem.Pin          =  ClaimItemTrn.Pin NO-LOCK NO-ERROR.
            IF NOT AVAIL T-ClaimItem  THEN DO:
                MESSAGE "An Evaluation Item has been deleted  !" cLAIMiTEMtRN.ITEM SKIP(1)
                        "Cannot Proceed with New Evaluation."
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
        END.*/
        FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_claimserno 
                               AND RecoveryDet.ClaimSeq   = Li_LastEval
                               AND RecoveryDet.Pin        = Gi_copin NO-LOCK :
            FIND T-recoveryDet WHERE T-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                                 AND T-RecoveryDet.ClaimSeq   = RecoveryDet.ClaimSeq   
                                 AND T-RecoveryDet.Pin        = RecoveryDet.Pin        NO-LOCK NO-ERROR.
            IF AVAIL T-RecoveryDet AND T-RecoveryDet.RecovAmt <> RecoveryDet.RecovAmt THEN DO:
                MESSAGE "Error in Recovery Amounts"
                     VIEW-AS ALERT-BOX ERROR.
                RETURN "error".
            END.
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CommitChanges Main-Frame 
PROCEDURE CommitChanges :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    DEF VAR LC_Transaction AS CHAR NO-UNDO.
    ASSIGN LL_Commit = FALSE.

    IF PC_Action <> "Add" THEN RETURN "".
    CASE Pi_Rectype :
        WHEN 1 THEN DO:
            RUN ValidateItemRecords .
            ASSIGN LC_Transaction = "An Evaluation" .
        END.
        WHEN 2 OR WHEN 3 THEN DO:
            RUN ValidateFees.
            ASSIGN LC_Transaction = (IF Pi_RecType = 2 THEN "An Expert Fees " ELSE "A Legal Fees ").
        END.
        WHEN 4 THEN DO:
            RUN ValidateSettlement.
            IF RETURN-VALUE <> "" THEN DO:
                MESSAGE "Error [" + RETURN-VALUE  + "] occured when Saving Transaction " skip(1)
                         "Please Correct Error then Retry "
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "error".
            END.
            ASSIGN LC_Transaction = "A Settlement".
        END.
        WHEN 5 THEN DO:
            RUN ValidateRecovery.
            ASSIGN LC_Transaction = "A Recovery".
        END.
    END CASE.
    IF RETURN-VALUE <> "" THEN DO:
        IF li_Error = 0 THEN MESSAGE LC_Error
             VIEW-AS ALERT-BOX ERROR TITLE "Error- Operation will be aborted!".
        RETURN "Error".
    END.
    MESSAGE "Are you sure you want to proceed?" SKIP 
            LC_Transaction + " will be Created!"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO TITLE "Please Confirm Action"
        UPDATE LL_WORK.
    IF NOT LL_WORK THEN RETURN "".
    CASE Pi_RecType :
        WHEN 1 THEN DO:
            RUN CreateEvaluation.
            IF RETURN-VALUE <> "" THEN RETURN "Error".
        END.
        WHEN 2 OR WHEN 3 THEN DO:
            RUN CreateFees(Pi_RecType) .
            IF RETURN-VALUE <> "" THEN RETURN "Error".
        END.
        WHEN 4 THEN DO:
            RUN CreatePayment.
            IF RETURN-VALUE <> "" THEN RETURN "Error".
        END.
        WHEN 5 THEN DO:
            RUN CreateRecovery .
            IF RETURN-VALUE <> "" THEN RETURN "Error".
        END.
        
    END CASE.
    ASSIGN LL_Commit = TRUE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComputeOSAmt Main-Frame 
PROCEDURE ComputeOSAmt :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
ASSIGN LD_OSClaim    = CLAIMS.ClaimEval[1]    - CLAIMS.ClaimPaid[1]
       LD_PaidFees   = CLAIMS.XFeesPaid[1]    + CLAIMS.LFeesPaid[1]
       LD_OSFees     = CLAIMS.FeesEval[1]     - LD_PaidFees
       LD_OSRecovery = CLAIMS.RecoveryEval[1] - CLAIMS.RecoveryAmt[1]
       LD_AuthCheck  = (IF LL_ChkClmOS THEN LD_OSClaim ELSE CLAIMS.ClaimEval[1])
       LL_Settled    = no.
IF LD_OSClaim    = 0 AND
   LD_OSFees     = 0 AND
   LD_OSRecovery = 0 THEN
   LL_Settled = yes.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateEvaluation Main-Frame 
PROCEDURE CreateEvaluation :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_ClaimSeq     AS INT      NO-UNDO.

EVALUATE-CLAIM:
DO TRANSACTION
   ON ERROR  UNDO EVALUATE-CLAIM, RETURN "ERROR"
   ON ENDKEY UNDO EVALUATE-CLAIM, RETURN "ERROR"
   ON QUIT   UNDO EVALUATE-CLAIM, RETURN "ERROR"
   ON STOP   UNDO EVALUATE-CLAIM, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClaimSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-CLAIMDET THEN DO:
      LI_ClaimSeq = 1.
   END.
   ELSE DO:
      ASSIGN LI_ClaimSeq = B-CLAIMDET.ClaimSeq + 1.
   END.
   ASSIGN MotorClaim.DedRecovery = LC_NewDedRecovery  .
   FOR EACH T-ClaimItem WHERE T-ClaimItem.Pin <> 0 NO-LOCK :
       FIND ClaimItem WHERE ClaimItem.ClaimSerno   = T-ClaimItem.ClaimSerno
                        AND ClaimItem.CoverClass   = T-claimItem.CoverClass
                        AND ClaimItem.ITEM         = T-ClaimItem.ITEM
                        AND ClaimItem.ClaimantType = T-ClaimItem.ClaimantType
                        AND ClaimItem.ClaimantNo   = T-ClaimItem.ClaimantNo 
                        AND ClaimItem.Pin          = T-ClaimItem.Pin NO-ERROR.
       IF NOT AVAIL ClaimItem  THEN DO:
           CREATE ClaimItem.
           ASSIGN ClaimItem.ClaimSerno   = T-ClaimItem.ClaimSerno    
                  ClaimItem.CoverClass   = T-claimItem.CoverClass    
                  ClaimItem.ITEM         = T-ClaimItem.ITEM          
                  ClaimItem.ClaimantType = T-ClaimItem.ClaimantType  
                  ClaimItem.ClaimantNo   = T-ClaimItem.ClaimantNo    
                  ClaimItem.Pin          = T-ClaimItem.Pin           .
       END.    /*here update if record already exist or is now created */
       ASSIGN ClaimItem.Status_Code      = T-ClaimItem.Status_Code  /*????????????????*/
              ClaimItem.ClaimEval        = T-ClaimItem.ClaimEval   
              ClaimItem.RecovEval        = T-ClaimItem.RecovEval   
              ClaimItem.Details          = T-ClaimItem.Details     
              ClaimItem.Address          = T-ClaimItem.Address     
              ClaimItem.Date-In          = T-ClaimItem.Date-In     
              ClaimItem.Date-Out         = T-ClaimItem.Date-Out    
              ClaimItem.Medical_Act      = T-ClaimItem.Medical_Act 
              ClaimItem.PhysicianPin     = T-ClaimItem.PhysicianPin
              ClaimItem.QPin             = T-ClaimItem.Qpin.
              /*         T-ClaimItem.ClaimPaid 
              T-ClaimItem.RecovPaid */ .
       CREATE ClaimItemTrn.
       ASSIGN ClaimItemTrn.ClaimSerNo     = T-ClaimItem.ClaimSerno
              ClaimItemTrn.CoverClass     = T-ClaimItem.CoverClass
              ClaimItemTrn.Item           = T-ClaimItem.ITEM
              ClaimItemTrn.ClaimantType   = T-ClaimItem.ClaimantType
              ClaimItemTrn.ClaimantNo     = T-ClaimItem.ClaimantNo
              ClaimItemTrn.Pin            = T-ClaimItem.Pin
              ClaimItemTrn.ClaimSeq       = LI_ClaimSeq 
              ClaimItemTrn.Status_Code    = 0 /*???????????????*/
              ClaimItemTrn.RecovEval      = T-ClaimItem.RecovEval
              ClaimItemTrn.ClaimEval      = T-ClaimItem.ClaimEval
              ClaimItemTrn.QPin           = T-ClaimItem.Qpin.
           /*ClaimItemTrn.RecovPaid 
              ClaimItemTrn.ClaimPaid */
              
   END.
   FOR EACH ClaimItem WHERE ClaimItem.ClaimSerno      = Pi_ClaimSerno  :
      FIND T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = ClaimItem.ClaimSerno          
                         AND T-ClaimItem.CoverClass   = claimItem.CoverClass          
                         AND T-ClaimItem.ITEM         = ClaimItem.ITEM                
                         AND T-ClaimItem.ClaimantType = ClaimItem.ClaimantType        
                         AND T-ClaimItem.ClaimantNo   = ClaimItem.ClaimantNo          
                         AND T-ClaimItem.Pin          = ClaimItem.Pin NO-LOCK NO-ERROR.       
      IF NOT AVAIL T-ClaimItem THEN do:
          DELETE ClaimItem. /*these records will only remain in claimitemtrn*/
      END.
   END.

   CREATE CLAIMDET.
   ASSIGN CLAIMDET.ClaimSerNo   = PI_ClaimSerNo
          CLAIMDET.ClaimSeq     = LI_ClaimSeq
          CLAIMDET.RecDate      = TODAY
          CLAIMDET.RecType      = "1"               /* Claim Evaluation */
          CLAIMDET.CoverList    = LC_CvrList
          CLAIMDET.CoverAmt     = LC_AmtList
          CLAIMDET.CoverRecEval = LC_RecList
          CLAIMDET.ItemList     = ""  /* these fields are used only for medical claims but ask mr salloum *//*LC_ItemList*/
          CLAIMDET.ItemAmt      = "" /*LC_IAmtList*/
          CLAIMDET.ItemRecEval  = "" /*LC_IRecList*/
          CLAIMDET.Cur_Code     = POLCOM.Cur_Code
          CLAIMDET.DetailDesc   = "" /* LC_DetailDesc*/ 
          CLAIMDET.FC_Amount    = LD_FCAmount
          CLAIMDET.LC_Amount    = ROUND(LD_FCAmount * LD_ToLCRate, LI_LCDec)
          CLAIMDET.CC_Amount    = ROUND(LD_FCAmount * LD_ToCCRate, LI_CCDec)
          CLAIMDET.FeesEval     = LD_FeesEval
          CLAIMDET.RecoveryEval = LD_RecoveryEval
          CLAIMDET.PIN          = 0
          CLAIMDET.ClaimantName = ""
          CLAIMDET.ClaimSerial  = 0
          CLAIMDET.User_No      = GI_UserNo
          LL_Deceased           = NO   .
   /*MESSAGE "sERNO " claimdet.claimserno claimdet.claimseq.*/
  /* MESSAGE claimdet.fc_amount SKIP 
       claimdet.LC_amount SKIP  
       claimdet.cc_amount SKIP claimdet.feeseval SKIP claimdet.recoveryeval. */
   FOR EACH ST-CLAIMTRN,
       EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "1"
                      AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover:
       ASSIGN CLAIMRI.ClaimEval = ST-CLAIMTRN.ClaimAmt
              CLAIMRI.RecovEval = ST-CLAIMTRN.RecoveryEval.
       LL_Deceased = LL_Deceased OR (LOOKUP(ST-CLAIMTRN.Cover, LC_Deceased) > 0).
       FIND T-CoverEval WHERE T-CoverEval.Cover = St-ClaimTrn.Cover
                          AND T-CoverEval.TYPE  = "XP" NO-LOCK NO-ERROR.
       IF AVAIL T-CoverEval THEN
          ASSIGN CLAIMRI.FeesEval  =  T-CoverEval.Eval.
       
   END.
   
   /* UPDATE CLAIM RECORD */
   RUN LockClaimRecord.
   IF RETURN-VALUE <> "" THEN UNDO EVALUATE-CLAIM, RETURN "ERROR".
   ASSIGN CLAIMS.ClaimEval[1]    = CLAIMDET.FC_Amount
          CLAIMS.ClaimEval[2]    = CLAIMDET.LC_Amount
          CLAIMS.ClaimEval[3]    = CLAIMDET.CC_Amount
          CLAIMS.FeesEval[1]     = CLAIMDET.FeesEval
          CLAIMS.FeesEval[2]     = ROUND(CLAIMDET.FeesEval * LD_ToLCRate,LI_LCDec)
          CLAIMS.FeesEval[3]     = ROUND(CLAIMDET.FeesEval * LD_ToCCRate,LI_CCDec)
          CLAIMS.RecoveryEval[1] = CLAIMDET.RecoveryEval
          CLAIMS.RecoveryEval[2] = ROUND(CLAIMDET.RecoveryEval * LD_ToLCRate,LI_LCDec)
          CLAIMS.RecoveryEval[3] = ROUND(CLAIMDET.RecoveryEval * LD_ToCCRate,LI_CCDec).
                    
                    
   RUN ComputeOSAmt.
   ASSIGN CLAIMS.ClaimStatus = (IF LL_Settled THEN "2" ELSE "1"). 
   RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
   ASSIGN CLAIMS.WordIdx = LC_Words.
   /* UPDATE R/I CLAIMRI RECORDS */
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "2":
       ASSIGN CLAIMRI.ClaimEval = 0
              CLAIMRI.RecovEval = 0
              CLAIMRI.FeesEval  = 0.
       FOR EACH ST-CLAIMTRN WHERE ST-CLAIMTRN.Class_Code = CLAIMRI.CoverClass: /*class of business */
           ASSIGN CLAIMRI.ClaimEval = CLAIMRI.ClaimEval + ST-CLAIMTRN.ClaimAmt
                  CLAIMRI.RecovEval = CLAIMRI.RecovEval + ST-CLAIMTRN.RecoveryEval.
           FOR EACH T-CoverEval WHERE T-CoverEval.Cover = St-ClaimTrn.Cover
                                  AND T-CoverEval.TYPE  = "XP" :
               ASSIGN ClaimRi.FeesEval = ClaimRi.FeesEval + T-CoverEval.Eval.
           END.
       END.
   END.
   RUN CreateRecovEval(INPUT LI_ClaimSeq).
   IF RETURN-VALUE <> "" THEN UNDO EVALUATE-CLAIM, RETURN "ERROR".
   IF LL_Deceased THEN DO:
      RUN FlagDeceased.
      IF RETURN-VALUE <> "" THEN UNDO EVALUATE-CLAIM, RETURN "ERROR".
   END.


   RUN UpdateRIData.
   IF LL_ClaimReq THEN DO:
      RUN SetClaimRequirements.
      RUN CheckRequirements.
   END.

   RUN UnLockClaimRecord.
   RUN SaveQuotation.
   IF RETURN-VALUE <> "" THEN  UNDO EVALUATE-CLAIM,RETURN "Error".
   

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateFacRecords Main-Frame 
PROCEDURE CreateFacRecords :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Type     AS CHAR NO-UNDO.

DEF VAR LI_Sign     AS INT  NO-UNDO.
DEF VAR LC_Type     AS CHAR NO-UNDO.
DEF VAR LL_GenAcDoc AS LOG  NO-UNDO.
DEF VAR LD_ClaimAmt AS DEC  NO-UNDO.
DEF VAR LI_NbrFac   AS INT  NO-UNDO.
DEF VAR LC_CssNotes AS CHAR NO-UNDO.
DEF VAR LC_UsrNotes AS CHAR NO-UNDO.
DEF VAR LC_LogNotes AS CHAR NO-UNDO.
DEF VAR LC_WorkLog  AS CHAR NO-UNDO.
DEF VAR LC_RIName   AS CHAR NO-UNDO.
DEF VAR LC_NotCeded AS CHAR NO-UNDO.

DEF VAR cNotes  AS CHAR NO-UNDO.

ASSIGN LC_LogNotes = "CLAIM# " + STRING(CLAIMS.Sub_Journal,"99/") +
                     STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                     TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) +
                     " - Policy: " + CLAIMS.Product + "/" +
                     TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) + 
                     " Trn.s/n: " + TRIM(STRING(CLAIMDET.ClaimSerial)) + ".".
IF LL_NoRI THEN DO:
   IF POLCOM.Fac_Share > 0 THEN DO:
      LC_MsgLog = LC_LogNotes + chr(10) +
                  " - Facultative (" + TRIM(STRING(POLCOM.Fac_Share,">>9.99%")) + ") Cession was NOT Ceded due to " +
                  "X/Gracia Status on our Account.".
      RUN DBSysLog IN DQ-LIB1 ("CLM","SpecialFacult",60,LC_MsgLog).
   END.
   RETURN "".
END.

IF LENGTH(TRIM(PC_Type)) = 1 THEN
   ASSIGN LC_Type     = PC_Type
          LL_GenAcDoc = yes.
ELSE
   ASSIGN LC_Type     = SUBSTR(PC_Type,1,1)
          LL_GenAcDoc = no.

CREATE-FAC:
DO TRANSACTION
   ON ERROR  UNDO CREATE-FAC, RETURN "ERROR"
   ON ENDKEY UNDO CREATE-FAC, RETURN "ERROR"
   ON QUIT   UNDO CREATE-FAC, RETURN "ERROR"
   ON STOP   UNDO CREATE-FAC, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   ASSIGN LI_Sign = (IF LC_Type = "7" THEN -1 ELSE 1)
          LI_NbrFac = 0
          LC_MsgLog = "Carrier#   Notes"
          cNotes = "".
   IF POLCOM.Fac_Share > 0 THEN DO: /* Create Facultative Records */
      FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                        AND FACESS.CSerNo    = POLCOM.Policy_Seq * 100
                        AND FACESS.CSign     = 0 NO-LOCK:
          ASSIGN LD_ClaimAmt = ROUND((LD_FacRIAmt * LI_Sign) * FACESS.CededPct / 100, LI_CurDec)
                 LC_CssNotes = ""
                 LC_UsrNotes = "".
          /*LL_SpcFacultative = NO . /*marie */
          IF LL_SpcFacultative THEN DO:
             RUN lib\GetPName.p (FACESS.PIN, no, OUTPUT LC_RIName).
             LC_RIName = SUBSTR(REPLACE(LC_RIName, ",", " "),1,20).
             FIND T-FACESS WHERE T-FACESS.Pol_SerNo = FACESS.Pol_SerNo
                             AND T-FACESS.CSerNo    = FACESS.CSerNo
                             AND T-FACESS.CSign     = FACESS.CSign
                             AND T-FACESS.PIN       = FACESS.PIN NO-LOCK NO-ERROR.
             IF NOT AVAILABLE T-FACESS THEN NEXT.
             cNotes = T-FACESS.XLNotes.
             IF T-FACESS.CededPrem = 0 THEN DO:
                LC_WorkLog = LC_WorkLog + chr(10) +
                             " - R/I Carrier: " + TRIM(STRING(T-FACESS.PIN)) + " - " +
                             LC_RIName +
                             ". Share: " + TRIM(STRING(T-FACESS.CededPct,">>9.99%")) +
                             " NOT CEDED" +
                             (IF T-FACESS.XLossApplied THEN ", X/Loss was Applied" ELSE ".").
                NEXT.
             END.
             ASSIGN LD_ClaimAmt = T-FACESS.CededPrem * LI_Sign
                    LC_CssNotes = T-FACESS.Shares + 
                                  (IF T-FACESS.ManualCess THEN " (Manual)" ELSE "")
                    LC_UsrNotes = T-FACESS.UserNotes
                    LC_MsgLog   = LC_MsgLog + chr(10) +
                                  STRING(T-FACESS.PIN,"99999999") + "  " +
                                  REPLACE(T-FACESS.Shares,",","") + "  " + 
                                  LC_RIName.
          END. */
          LI_NbrFac = LI_NbrFac + 1.
          CREATE B-FACESS.
          BUFFER-COPY   FACESS
                   TO B-FACESS
               ASSIGN B-FACESS.CSerNo = CLAIMDET.ClaimSerial
                      B-FACESS.CSign  = INTEGER(LC_Type)
                      B-FACESS.StatusDate = TODAY
                      B-FACESS.FCStatus   = "5"    /* Issued Not Printed */
                      B-FACESS.ComRate    = 0
                      B-FACESS.CededPrem  = LD_ClaimAmt
                      B-FACESS.CessNotes  = (IF LL_GenAcDoc 
                                                THEN B-FACESS.CessNotes 
                                                ELSE "") + 
                                            (IF B-FACESS.CessNotes <> "" AND LL_GenAcDoc
                                                THEN chr(10)
                                                ELSE "") + LC_CssNotes +
                                            (IF LC_UsrNotes <> "" 
                                                THEN (chr(10) + "Notes: " + LC_UsrNotes)
                                                ELSE "")
                      B-FACESS.OrgCededPrem = ROUND((LD_FacRIAmt * LI_Sign) * FACESS.CededPct / 100, LI_CurDec)
                      B-FACESS.ConfirmRef = TRIM(STRING(CLAIMDET.ClaimSerial,">>>>>>>>9"))
                      B-FACESS.DocNo = (IF LL_GenAcDoc THEN "---" ELSE LC_FacNewDoc) /*is empty unless we are cancelling*/
                      B-FACESS.ClassList = cNotes.
      END.
      IF LC_WorkLog <> "" THEN DO:
         LC_NotCeded = LC_LogNotes + LC_WorkLog.
         RUN DBSysLog IN DQ-LIB1 ("CLM","SpecialFacult",60,LC_NotCeded).
      END.
      IF LL_GenAcDoc THEN DO:
         IF LI_NbrFac > 0 THEN DO:
            RUN insur\claims\GClmFac.p (BUFFER POLCOM, BUFFER CLAIMS, BUFFER PRODUCT,
                                        CLAIMDET.ClaimSerial,
                                        OUTPUT LC_Work).
            IF RETURN-VALUE <> "" THEN UNDO CREATE-FAC, RETURN RETURN-VALUE.
            ASSIGN CLAIMDET.FacDocNo = LC_Work.
            FOR EACH B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                                AND B-FACESS.CSerNo    = CLAIMDET.ClaimSerial
                                AND B-FACESS.CSign     = INTEGER(LC_Type) 
                                AND B-FACESS.DocNo     = "---":
                ASSIGN B-FACESS.DocNo = LC_Work.
            END.
         /*   IF LL_SpcFacultative THEN DO:
               ASSIGN LC_MsgLog = LC_LogNotes + chr(10) + 
                                  TRIM(STRING(LI_NbrFac)) +
                                  " Special Facultative Cession" +
                                  (IF LI_NbrFac = 1 THEN " was" ELSE "s were") +
                                  " Ceded:" + chr(10) +
                                  LC_MsgLog.
               RUN DBSysLog IN DQ-LIB1 ("CLM","SpecialFacult",40,LC_MsgLog).
            END.  */
         END.
         ELSE DO:
            /*IF LL_SpcFacultative THEN DO:
               LC_MsgLog = LC_LogNotes + chr(10) +
                           " - NO Facultative Cession was Ceded.".
               RUN DBSysLog IN DQ-LIB1 ("CLM","SpecialFacult",60,LC_MsgLog).
            END.  */
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateFees Main-Frame 
PROCEDURE CreateFees :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_Type AS INT  NO-UNDO.   /* 2 = Expert 3 = Legal */
DEF VAR LI_ClaimSeq     AS INT      NO-UNDO.
DEF VAR LI_ClaimSerial  AS INT      NO-UNDO.
DEF VAR LD_Diff         AS DEC      NO-UNDO.

ASSIGN Ld_TotFcAmt    = 0
       Ld_TotOcAmt    = 0
       Ld_TotLcAmt    = 0 
       Ld_TotCCAmt    = 0
       ld_FcDiff      = 0
       ld_OcDiff      = 0.

FEES-CLAIM:
DO TRANSACTION
   ON ERROR  UNDO FEES-CLAIM, RETURN "ERROR"
   ON ENDKEY UNDO FEES-CLAIM, RETURN "ERROR"
   ON QUIT   UNDO FEES-CLAIM, RETURN "ERROR"
   ON STOP   UNDO FEES-CLAIM, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FOR EACH T-Settlement WHERE T-Settlement.T-AmtFc > 0 NO-LOCK :

       IF T-Settlement.T-AmtFc <> T-Settlement.Fc_Amt  THEN DO:
           MESSAGE T-Settlement.T-AmtFc SKIP T-Settlement.Fc_Amt
               VIEW-AS ALERT-BOX ERROR.
           UNDO Fees-Claim , RETURN "Error".
       END.

       FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClaimSerNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-CLAIMDET THEN DO:
          LI_ClaimSeq = 1.
       END.
       ELSE DO:
          ASSIGN LI_ClaimSeq = B-CLAIMDET.ClaimSeq + 1.
       END.
       
       FIND LAST B-CLAIMDET USE-INDEX CLMSERIAL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-CLAIMDET THEN DO:
          IF LOCKED B-CLAIMDET THEN DO:
             MESSAGE "Claim Detail Locked by Another User" SKIP
                     "     Please Try Sometimes Later."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO FEES-CLAIM, RETURN "ERROR".
          END.
          LI_ClaimSerial = 1.
       END.
       ELSE DO:
          ASSIGN LI_ClaimSerial = B-CLAIMDET.ClaimSerial + 1.
       END.
       FOR EACH T-ClaimItem WHERE T-ClaimItem.Pin = T-Settlement.T-Pin 
                              AND T-ClaimItem.ClaimPaid > 0      NO-LOCK :
           FIND ClaimItem WHERE ClaimItem.ClaimSerno   = T-ClaimItem.ClaimSerno
                            AND ClaimItem.CoverClass   = T-claimItem.CoverClass
                            AND ClaimItem.ITEM         = T-ClaimItem.ITEM
                            AND ClaimItem.ClaimantType = T-ClaimItem.ClaimantType
                            AND ClaimItem.ClaimantNo   = T-ClaimItem.ClaimantNo 
                            AND ClaimItem.Pin          = T-ClaimItem.Pin NO-ERROR.
           IF NOT AVAIL ClaimItem  THEN DO:
               UNDO Fees-Claim,RETURN "Error".
           END.    
           ASSIGN ClaimItem.Status_Code      = T-ClaimItem.Status_Code  /*????????????????*/
                  ClaimItem.ClaimPaid        = ClaimItem.ClaimPaid + T-ClaimItem.ClaimPaid  . /*there is no feespaid it is saved in claimpaid*/
           
                  
           CREATE ClaimItemTrn.
           ASSIGN ClaimItemTrn.ClaimSerNo     = T-ClaimItem.ClaimSerno
                  ClaimItemTrn.CoverClass     = T-ClaimItem.CoverClass
                  ClaimItemTrn.Item           = T-ClaimItem.ITEM
                  ClaimItemTrn.ClaimantType   = T-ClaimItem.ClaimantType
                  ClaimItemTrn.ClaimantNo     = T-ClaimItem.ClaimantNo
                  ClaimItemTrn.Pin            = T-ClaimItem.Pin
                  ClaimItemTrn.ClaimSeq       = LI_ClaimSeq 
                  ClaimItemTrn.Status_Code    = 0 /*???????????????*/
                  ClaimItemTrn.RecovEval      = 0
                  ClaimItemTrn.ClaimEval      = ClaimItem.ClaimEval
                  ClaimItemTrn.RecovPaid      = 0
                  ClaimItemTrn.ClaimPaid      = T-ClaimItem.ClaimPaid .
                  

       END.
       
       CREATE CLAIMDET.
       ASSIGN CLAIMDET.ClaimSerNo       = PI_ClaimSerNo
              CLAIMDET.ClaimSeq         = LI_ClaimSeq
              CLAIMDET.RecDate          = TODAY
              CLAIMDET.RecType          = STRING(PI_Type,"9")       /* Fees */
              CLAIMDET.CoverList        = ""
              CLAIMDET.CoverAmt         = ""
              CLAIMDET.CoverRecEval     = ""
              CLAIMDET.Cur_Code         = POLCOM.Cur_Code
              CLAIMDET.DetailDesc       = ""
              CLAIMDET.FC_Amount        = T-Settlement.T-AmtFc 
              CLAIMDET.LC_Amount        = ROUND( T-Settlement.T-AmtFc * LD_ToLCRate, LI_LCDec)       
              CLAIMDET.CC_Amount        = ROUND( T-Settlement.T-AmtFc * LD_ToCCRate, LI_CCDec)       
              CLAIMDET.FeesEval         = 0
              CLAIMDET.RecoveryEval     = 0
              CLAIMDET.PIN              = T-Settlement.T-Pin 
              CLAIMDET.ClaimantName     = ""
              CLAIMDET.ClaimSerial      = LI_ClaimSerial
              CLAIMDET.Cancelled        = no
              CLAIMDET.CancelSerial     = 0
              CLAIMDET.FacDocNo         = ""
              CLAIMDET.OPCurCode        = T-Settlement.Cur_Code
              CLAIMDET.OC_Amount        = T-Settlement.Oc_Amt
              CLAIMDET.User_No          = GI_UserNo
              Ld_TotFcAmt               = Ld_TotFcAmt  + Claimdet.Fc_Amount
              Ld_TotOcAmt               = Ld_TotOcAmt  + Claimdet.Oc_Amount
              Ld_TotLcAmt               = Ld_TotLcAmt  + Claimdet.LC_Amount
              Ld_TotCCAmt               = Ld_TotCCAmt  + Claimdet.CC_Amount
              T-Settlement.T-AmtOc      = CLAIMDET.OC_Amount
              T-Settlement.T-AmtCC      = CLAIMDET.CC_Amount 
              T-Settlement.T-AmtLC      = CLAIMDET.LC_Amount
              T-Settlement.T-Sequence   = Claimdet.ClaimSeq.

       RUN CreateUNPAID ("PCF#", -1).
       IF RETURN-VALUE <> "" THEN UNDO Fees-CLAIM, RETURN RETURN-VALUE.
   END. 
   /* UPDATE CLAIM RECORD */
   RUN LockClaimRecord.
   IF RETURN-VALUE <> "" THEN UNDO FEES-CLAIM, RETURN "ERROR".

   IF PI_Type = 2 THEN
      ASSIGN CLAIMS.XFeesPaid[1] = CLAIMS.XFeesPaid[1] + Ld_TotFcAmt
             CLAIMS.XFeesPaid[2] = CLAIMS.XFeesPaid[2] + Ld_TotLcAmt 
             CLAIMS.XFeesPaid[3] = CLAIMS.XFeesPaid[3] + Ld_TotCCAmt .
   ELSE
      ASSIGN CLAIMS.LFeesPaid[1] = CLAIMS.LFeesPaid[1] + Ld_TotFcAmt      
             CLAIMS.LFeesPaid[2] = CLAIMS.LFeesPaid[2] + Ld_TotLcAmt      
             CLAIMS.LFeesPaid[3] = CLAIMS.LFeesPaid[3] + Ld_TotCCAmt .    

   RUN ComputeOSAmt.
   ASSIGN CLAIMS.ClaimStatus = (IF LL_Settled THEN "2" ELSE "1").
   RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
   ASSIGN CLAIMS.WordIdx = LC_Words.

   FOR EACH T-PayTo NO-LOCK ,
       EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                          AND T-ClaimItem.Pin          = T-PayTo.Pin 
                          AND T-ClaimItem.ClaimPaid   <> 0 NO-LOCK :
           FIND T-Settl WHERE T-Settl.cover = T-claimitem.coverclass NO-ERROR.
           IF NOT AVAIL T-Settl THEN DO :
               CREATE T-Settl.
               ASSIGN T-Settl.Cover = t-claimitem.cover.
           END.
           ASSIGN T-Settl.Fc_amt = T-Settl.Fc_amt + T-ClaimItem.ClaimPaid. /* fc*/
   END. 
   FOR EACH T-Settl,
       EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "1"
                      AND CLAIMRI.CoverClass = T-Settl.Cover:

       ASSIGN CLAIMRI.FeesPaid = CLAIMRI.FeesPaid + T-Settl.Fc_Amt .
       
   END.
   ASSIGN LD_FacRIAmt = 0.
   /* UPDATE R/I CLAIMRI RECORDS */
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "2":
       LD_RITrnAmt = 0.
       FOR EACH T-Settlement NO-LOCK ,
           EACH Claimdet WHERE Claimdet.Claimserno = Pi_ClaimSerno 
                           AND Claimdet.ClaimSeq   = T-Settlement.T-Sequence NO-LOCK,
           EACH ST-CLAIMTRN WHERE ST-CLAIMTRN.Class_Code = CLAIMRI.CoverClass
                              AND LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList) > 0 
                              BREAK BY Claimdet.ClaimSeq 
                                    BY St-ClaimTrn.Cover  :
           ASSIGN LD_RITrnAmt       = LD_RITrnAmt       + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-AmtList))
                  CLAIMRI.FeesPaid  = CLAIMRI.FeesPaid  + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-AmtList))
                  LD_FacRIAmt       = LD_FacRIAmt       + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-AmtList)).
    
            IF LAST-OF (Claimdet.ClaimSeq) THEN DO:
                IF LD_RITrnAmt <> 0  THEN DO:
                   RUN CreateRIRecord (CLAIMRI.CoverClass, "7").    /* Claim from R/I */
                   IF RETURN-VALUE <> "" THEN UNDO fees-CLAIM, RETURN RETURN-VALUE.
                END.
                IF LL_DistFeesToFac AND LD_FacRIAmt <> 0 THEN DO:
                   RUN CreateFacRecords ("7").    /* Claim from Facultative R/I */
                   IF RETURN-VALUE <> "" THEN UNDO FEES-CLAIM, RETURN "ERROR".
                END.
                ASSIGN LD_RITrnAmt  = 0
                       LD_FacRIAmt  = 0 .
            END.
       END.                                                        
   END.                                                          
   RUN UpdateItemStatus.
   IF RETURN-VALUE <> ""  THEN UNDO Fees-Claim , RETURN "Error".

   RUN UpdateRIData.
   RUN UnLockClaimRecord.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateInitRecov Main-Frame 
PROCEDURE CreateInitRecov :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:

    DEF VAR Ld_DedRec    AS DEC  NO-UNDO.
    DEF VAR Ld_PaidRecov AS DEC  NO-UNDO.
    DEF BUFFER B-RecoveryDet FOR RecoveryDet.

    ASSIGN Li_count   = 0 
           LC_DedRec  = "".
    FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClaimSerno  
                           AND RecoveryDet.ClaimSeq   = Li_LastEval  NO-LOCK ,
        EACH Persons     WHERE Persons.Pin            = RecoveryDet.Pin NO-LOCK:
        Ld_DedRec = 0.
        
        IF MotorClaim.DedRecovery <> "" AND Pi_RecType <> 5 /*recov */ THEN DO:
            DO K = 1 TO NUM-ENTRIES(MotorClaim.DedRecovery,"|") :
                ASSIGN LC_DedRec = ENTRY(K,MotorClaim.DedRecovery,"|").
                IF LOOKUP(RecoveryDet.CoverClass,LC_DedRec) = 0 THEN NEXT.
                IF RecoveryDet.Pin <> Polcom.Pin  THEN NEXT.
                Ld_DedRec = DEC(INT(ENTRY(6,LC_DedRec))) .
            END.
        END.
        CREATE T-RecoveryDet.
        BUFFER-COPY RecoveryDet TO T-RecoveryDet .
        ASSIGN T-RecoveryDet.T-Name    = Persons.FirstName + " "  + Persons.Father + " " + Persons.Family
               Li_Count                = Li_count + 1 
               T-RecoveryDet.T-Seq     = Li_Count
               T-RecoveryDet.ClaimSeq  = Li_LastEval  + 1 
               T-RecoveryDet.RecovAmt  = (IF (T-RecoveryDet.RecovAmt - Ld_DedRec < 0) THEN T-RecoveryDet.RecovAmt ELSE T-RecoveryDet.RecovAmt - Ld_DedRec)
               T-RecoveryDet.T-OS      = T-RecoveryDet.RecovAmt - T-RecoveryDet.RecovPaid     
               Ld_PaidRecov            = 0 .
 
        IF Pi_Rectype = 5 THEN DO:
            FOR EACH B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno  = RecoveryDet.ClaimSerno
                                     AND B-RecoveryDet.CoverClass = RecoveryDet.CoverClass 
                                     AND B-RecoveryDet.Pin        = RecoveryDet.Pin NO-LOCK :
                ASSIGN Ld_PaidRecov = Ld_PaidRecov + B-RecoveryDet.RecovPaid.
            END.
            ASSIGN T-RecoveryDet.T-Os      = T-RecoveryDet.RecovAmt - Ld_PaidRecov
                   T-RecoveryDet.RecovPaid = (IF Pc_Action = "View" THEN T-RecoveryDet.RecovPaid  ELSE  0 ).
        END.
        FIND ST-ClaimTrn WHERE St-ClaimTrn.Cover = T-RecoveryDet.CoverClass NO-ERROR.
        IF NOT AVAIL St-ClaimTrn  THEN DO:
            MESSAGE "Claim Transaction Record was not found!"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
        IF Pi_Rectype = 1 THEN DO :
            IF RecoveryDet.RecovAmt = Ld_DedRec THEN DO :
                DELETE T-RecoveryDet.
            END.
            ASSIGN St-ClaimTrn.RecoveryEval = St-ClaimTrn.RecoveryEval - Ld_DedRec.

        END.
        IF  Pi_RecType <> 1 AND (T-RecoveryDet.RecovAmt = 0 OR (Pc_Action <> "View" AND T-RecoveryDet.T-Os = 0 )) THEN DO :
            DELETE T-RecoveryDet.
        END.
    END.   


                      /*
    FIND FIRST T-ClaimItem WHERE T-ClaimItem.ClaimSerNo = PI_ClaimSerNo    /*To differenciate if the amount was filled or  I updated it*/
                             AND T-ClaimItem.RecovEval  <> 0 NO-LOCK NO-ERROR.
    IF AVAIL T-ClaimItem THEN
        ASSIGN LL_FilledRecov = TRUE.
    ELSE DO :
        IF CAN-FIND (FIRST ST-ClaimTrn WHERE ST-ClaimTrn.RecoveryEval <> 0 NO-LOCK ) THEN 
            ASSIGN LL_FilledRecov = FALSE.
        ELSE
            ASSIGN LL_FilledRecov = TRUE.
    END.                       */

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePayment Main-Frame 
PROCEDURE CreatePayment :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_ClaimSeq     AS INT      NO-UNDO.
DEF VAR LI_ClaimSerial  AS INT      NO-UNDO.
DEF VAR DedRecid        AS RECID    NO-UNDO.

ASSIGN Ld_TotFcAmt    = 0
       Ld_TotOcAmt    = 0
       Ld_TotLcAmt    = 0 
       Ld_TotCCAmt    = 0
       ld_FcDiff      = 0
       ld_OcDiff      = 0.

PAY-CLAIM:
DO TRANSACTION
   ON ERROR  UNDO PAY-CLAIM, RETURN "ERROR"
   ON ENDKEY UNDO PAY-CLAIM, RETURN "ERROR"
   ON QUIT   UNDO PAY-CLAIM, RETURN "ERROR"
   ON STOP   UNDO PAY-CLAIM, RETURN "ERROR" WITH FRAME MAIN-FRAME: 

   FOR EACH T-Settlement:
       IF T-Settlement.T-Type <> "D" AND T-Settlement.T-AmtFc <> T-Settlement.Fc_Amt  THEN DO:
           MESSAGE T-Settlement.T-AmtFc SKIP T-Settlement.Fc_Amt
               VIEW-AS ALERT-BOX ERROR.
           UNDO Pay-Claim , RETURN "Error".
       END.
       IF T-Settlement.T-Type = "D" THEN DO:
           FIND ClaimItem WHERE ClaimItem.ClaimSerno   = Pi_ClaimSerno
                            AND ClaimItem.CoverClass   = LC_DedCvr 
                            AND ClaimItem.ITEM         = T-Settlement.T-Item
                            AND ClaimItem.ClaimantType = "V"
                            AND ClaimItem.ClaimantNo   = 1
                            AND ClaimItem.Pin          = Polcom.Pin  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAIL ClaimItem  THEN DO:
               UNDO Pay-Claim,RETURN "Error".
           END.
           ASSIGN ClaimItem.ClaimPaid = ClaimItem.ClaimPaid + T-Settlement.T-AmtFc.
           CREATE ClaimItemTrn.
           ASSIGN ClaimItemTrn.ClaimSerNo     = ClaimItem.ClaimSerno
                  ClaimItemTrn.CoverClass     = ClaimItem.CoverClass
                  ClaimItemTrn.Item           = ClaimItem.ITEM
                  ClaimItemTrn.ClaimantType   = ClaimItem.ClaimantType
                  ClaimItemTrn.ClaimantNo     = ClaimItem.ClaimantNo
                  ClaimItemTrn.Pin            = ClaimItem.Pin
                  ClaimItemTrn.ClaimSeq       = LI_ClaimSeq /*= 0  here*/
                  ClaimItemTrn.RecovEval      = 0
                  ClaimItemTrn.ClaimEval      = ClaimItem.ClaimEval
                  ClaimItemTrn.RecovPaid      = 0
                  ClaimItemTrn.Deductible     = 0
                  ClaimItemTrn.ClaimPaid      = T-Settlement.T-AmtFc
                  DedRecid                    = RECID(ClaimItemTrn). /*ALSO IN FC */
           NEXT.
       END.  
       /*ASSIGN LC_CvrList = SUBSTR(T-Settlement.T-CvrList,2)
              LC_AmtList = SUBSTR(T-Settlement.T-AmtList,2)
              LC_RecList = SUBSTR(T-Settlement.T-RecList,2).
         */
       FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClaimSerNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-CLAIMDET THEN DO:
          LI_ClaimSeq = 1.
       END.
       ELSE DO:
          ASSIGN LI_ClaimSeq = B-CLAIMDET.ClaimSeq + 1.
       END.
       FIND LAST B-CLAIMDET USE-INDEX CLMSERIAL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-CLAIMDET THEN DO:
          IF LOCKED B-CLAIMDET THEN DO:
             MESSAGE "Claim Detail Locked by Another User" SKIP
                     "     Please Try Sometimes Later."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO PAY-CLAIM, RETURN "NO-CLAIMDET".
          END.
          LI_ClaimSerial = 1.
       END.
       ELSE DO:
          ASSIGN LI_ClaimSerial = B-CLAIMDET.ClaimSerial + 1.
       END.
       FOR EACH T-ClaimItem WHERE T-ClaimItem.Pin       = T-Settlement.T-Pin 
                              AND T-ClaimItem.ClaimPaid > 0 NO-LOCK :
           FIND ClaimItem WHERE ClaimItem.ClaimSerno   = T-ClaimItem.ClaimSerno
                            AND ClaimItem.CoverClass   = T-claimItem.CoverClass
                            AND ClaimItem.ITEM         = T-ClaimItem.ITEM
                            AND ClaimItem.ClaimantType = T-ClaimItem.ClaimantType
                            AND ClaimItem.ClaimantNo   = T-ClaimItem.ClaimantNo 
                            AND ClaimItem.Pin          = T-ClaimItem.Pin NO-ERROR.
           IF NOT AVAIL ClaimItem  THEN DO:
               UNDO Pay-Claim,RETURN "Error".
           END.    
           ASSIGN ClaimItem.Status_Code      = T-ClaimItem.Status_Code  
                  ClaimItem.Details          = T-ClaimItem.Details     
                  ClaimItem.Address          = T-ClaimItem.Address     
                  ClaimItem.Date-In          = T-ClaimItem.Date-In     
                  ClaimItem.Date-Out         = T-ClaimItem.Date-Out    
                  ClaimItem.Medical_Act      = T-ClaimItem.Medical_Act 
                  ClaimItem.PhysicianPin     = T-ClaimItem.PhysicianPin
                  ClaimItem.Deductible       = ClaimItem.Deductible + T-ClaimItem.Deduct
                  ClaimItem.ClaimPaid        = ClaimItem.ClaimPaid  + T-ClaimItem.ClaimPaid  . /*ALWAYS IN FC */
           CREATE ClaimItemTrn.
           ASSIGN ClaimItemTrn.ClaimSerNo     = T-ClaimItem.ClaimSerno
                  ClaimItemTrn.CoverClass     = T-ClaimItem.CoverClass
                  ClaimItemTrn.Item           = T-ClaimItem.ITEM
                  ClaimItemTrn.ClaimantType   = T-ClaimItem.ClaimantType
                  ClaimItemTrn.ClaimantNo     = T-ClaimItem.ClaimantNo
                  ClaimItemTrn.Pin            = T-ClaimItem.Pin
                  ClaimItemTrn.ClaimSeq       = LI_ClaimSeq 
                  ClaimItemTrn.RecovEval      = 0
                  ClaimItemTrn.ClaimEval      = ClaimItem.ClaimEval
                  ClaimItemTrn.RecovPaid      = 0
                  ClaimItemTrn.Deductible     = T-ClaimItem.Deduct /*T-ClaimItem.RecovEval*/
                  ClaimItemTrn.ClaimPaid      = T-ClaimItem.ClaimPaid . /*ALSO IN FC */
           
       END.

   FOR EACH T-CoverEval :
       DELETE T-CoverEval.
   END.

    FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno = Pi_ClaimSerno
                           AND T-ClaimItem.Pin        = T-Settlement.T-Pin  NO-LOCK :
        FIND T-CoverEval WHERE T-CoverEval.Cover = T-ClaimItem.CoverClass 
                           AND T-CoverEval.TYPE  = "" NO-LOCK NO-ERROR.
        IF NOT AVAIL T-CoverEval THEN DO:
            CREATE T-CoverEval.
            ASSIGN T-CoverEval.Cover = T-ClaimItem.CoverClass
                   T-CoverEval.TYPE  = "".
        END.
        IF  ll_DedIsRecovery  AND lookup(T-ClaimItem.Item,LC_Deductible) > 0  THEN DO : /*deductible */ 
            NEXT.
        END.
        ELSE DO :
            ASSIGN T-CoverEval.Paid  = T-CoverEval.Paid  + T-ClaimItem.ClaimPaid .
                   
        END.
    END. 
    ASSIGN LC_CvrList = ""
           LC_AmtList = ""
           LC_RecList = "".
    FOR EACH T-CoverEval NO-LOCK :
        ASSIGN LC_CvrList  = LC_CvrList  + "," + T-CoverEval.Cover
               LC_AmtList  = LC_AmtList  + "," + TRIM(STRING(T-CoverEval.Paid,">>>>>>>>>>>9.99<"))
               LC_RecList  = LC_RecList + ","  + "0.00".
    END.

    DO I  = 1 TO NUM-ENTRIES(LC_AllCovers) :
       IF LOOKUP(ENTRY(I,LC_AllCovers),LC_CvrList) = 0 THEN
           ASSIGN LC_CvrList = LC_CvrList + "," + TRIM(ENTRY(I,LC_AllCovers))
                  LC_AmtList = LC_AmtList  + "," + "0.00"
                  LC_RecList = LC_RecList +  "," + "0.00".
                  
    END.


    ASSIGN LC_CvrList = SUBSTR(LC_CvrList,2)
           LC_AmtList = SUBSTR(LC_AmtList,2) 
           LC_RecList = SUBSTR(LC_RecList,2).
       CREATE CLAIMDET.
       ASSIGN CLAIMDET.ClaimSerNo       = PI_ClaimSerNo
              CLAIMDET.ClaimSeq         = LI_ClaimSeq
              CLAIMDET.RecDate          = TODAY
              CLAIMDET.RecType          = "4" /* Claim Settlement */
              CLAIMDET.CoverList        = LC_CvrList
              CLAIMDET.CoverAmt         = LC_AmtList /*FC CUR*/
              CLAIMDET.CoverRecEval     = LC_RecList
              CLAIMDET.ItemList         = "" 
              CLAIMDET.ItemAmt          = "" 
              CLAIMDET.ItemRecEval      = "" 
              CLAIMDET.Cur_Code         = POLCOM.Cur_Code
              CLAIMDET.DetailDesc       = "" 
              CLAIMDET.FC_Amount        = T-Settlement.T-AmtFc 
              CLAIMDET.LC_Amount        = ROUND( T-Settlement.T-AmtFc * LD_ToLCRate, LI_LCDec)         /*LD_AmountLC*/
              CLAIMDET.CC_Amount        = ROUND( T-Settlement.T-AmtFc * LD_ToCCRate, LI_CCDec)         /*LD_AmountCC*/
              CLAIMDET.FeesEval         = 0
              CLAIMDET.RecoveryEval     = 0
              CLAIMDET.PIN              = T-Settlement.T-Pin
              CLAIMDET.ClaimantName     = "" 
              CLAIMDET.ClaimSerial      = LI_ClaimSerial
              CLAIMDET.Cancelled        = no
              CLAIMDET.CancelSerial     = 0
              CLAIMDET.FacDocNo         = ""
              CLAIMDET.OPCurCode        = T-Settlement.Cur_Code 
              CLAIMDET.OC_Amount        = T-Settlement.Oc_Amt 
              CLAIMDET.User_No          = GI_UserNo
              Ld_TotFcAmt               = Ld_TotFcAmt  + Claimdet.Fc_Amount
              Ld_TotOcAmt               = Ld_TotOcAmt  + Claimdet.Oc_Amount
              Ld_TotLcAmt               = Ld_TotLcAmt  + Claimdet.LC_Amount
              Ld_TotCCAmt               = Ld_TotCCAmt  + Claimdet.CC_Amount
              T-Settlement.T-AmtOc      = CLAIMDET.OC_Amount
              T-Settlement.T-AmtCC      = CLAIMDET.CC_Amount 
              T-Settlement.T-AmtLC      = CLAIMDET.LC_Amount
              T-Settlement.T-Sequence   = Claimdet.ClaimSeq.

                LC_Work = (IF LL_DirectBus THEN "CPD#" ELSE "CPA#").
                RUN CreateUNPAID (LC_Work, -1).
                IF RETURN-VALUE <> "" THEN UNDO PAY-CLAIM, RETURN RETURN-VALUE.
              
   END. /*for each t-settlement */
   
   IF DedRecId <> ?  THEN DO:
       FIND ClaimItemTrn WHERE RECID(ClaimItemTrn) = DedRecid EXCLUSIVE-LOCK NO-ERROR.
       IF NOT AVAIL ClaimItem THEN UNDO Pay-Claim,RETURN "Error".
       ASSIGN ClaimItemTrn.ClaimSeq = Li_ClaimSeq .
   END.
   FOR EACH T-PayTo NO-LOCK ,
        EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                           AND T-ClaimItem.Pin          = T-PayTo.Pin 
                           AND T-ClaimItem.ClaimPaid   <> 0 NO-LOCK :
            FIND T-Settl WHERE T-Settl.cover = T-claimitem.coverclass NO-ERROR.
            IF NOT AVAIL T-Settl THEN DO :
                CREATE T-Settl.
                ASSIGN T-Settl.Cover = t-claimitem.cover.
            END.
            ASSIGN T-Settl.Fc_amt = T-Settl.Fc_amt + T-ClaimItem.ClaimPaid. /* fc*/
        
            
   END. 
   /*
   FOR EACH t-settl NO-LOCK :
      MESSAGE T-settl.cover t-settl.fc_amt.
   END.
   FOR EACH ST-CLAIMTRN,
       EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "1"
                      AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover:
       MESSAGE "Before " Claimri.Cover SKIP claimri.claimPaid SKIP St-ClaimTrn.ClaimAmt .
       ASSIGN CLAIMRI.ClaimPaid = CLAIMRI.ClaimPaid + ST-CLAIMTRN.ClaimAmt .
       
   END.*/

   FOR EACH T-Settl,
       EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "1"
                      AND CLAIMRI.CoverClass = T-Settl.Cover:
       ASSIGN CLAIMRI.ClaimPaid = CLAIMRI.ClaimPaid + T-Settl.Fc_Amt .
       
   END.

   /* UPDATE CLAIM RECORD */
   RUN LockClaimRecord.
   IF RETURN-VALUE <> "" THEN UNDO PAY-CLAIM, RETURN RETURN-VALUE.

   ASSIGN CLAIMS.ClaimPaid[1]    = CLAIMS.ClaimPaid[1] + LD_TotFCAmt
          CLAIMS.ClaimPaid[2]    = CLAIMS.ClaimPaid[2] + Ld_TotLcAmt
          CLAIMS.ClaimPaid[3]    = CLAIMS.ClaimPaid[3] + Ld_TotCCAmt .

   IF ENTRY(1,CLAIMS.AuthorityData) = "GRANTED" THEN DO:
      IF ENTRY(2,CLAIMS.AuthorityData) = GC_UserID THEN
         ASSIGN LC_MsgLog = "AUTHORITY GRANTED BY: " + ENTRY(3,CLAIMS.AuthorityData) +
                            " WAS USED TO SETTLE CLAIM# " + STRING(CLAIMS.Sub_Journal,"99/") +
                            STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                            TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) +
                            " - Policy: " + CLAIMS.Product + "/" +
                            TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) + 
                            " FOR: " + LC_PolCy + " " +
                            TRIM(STRING(Ld_FCAmount,">>>>>>>>>>>9.99<")).
      ELSE
         ASSIGN LC_MsgLog = "AUTHORITY GRANTED TO: " + ENTRY(2,CLAIMS.AuthorityData) +
                            " BY: " + ENTRY(3,CLAIMS.AuthorityData) +
                            " FOR: " + LC_PolCy + " " + ENTRY(4,CLAIMS.AuthorityData) +
                            " TO SETTLE CLAIM# " + STRING(CLAIMS.Sub_Journal,"99/") +
                            STRING(CLAIMS.ClaimYear,"9999") + "/" + 
                            TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9")) +
                            " - Policy: " + CLAIMS.Product + "/" +
                            TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) + 
                            " WAS NOT USED.".

      RUN SysLog IN DQ-LIB1 (LC_MsgLog).
      RUN DBSysLog IN DQ-LIB1 ("CLM","AuthorityUsed",6,LC_MsgLog).
   END.
   ASSIGN CLAIMS.AuthorityData   = "".
   
   RUN ComputeOSAmt.
   ASSIGN CLAIMS.ClaimStatus = (IF LL_Settled THEN "2" ELSE "1").
   RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
   ASSIGN CLAIMS.WordIdx = LC_Words
          LD_FacRIAmt    = 0.
   /* UPDATE R/I CLAIMRI RECORDS */
   
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "2":
       LD_RITrnAmt = 0.
       FOR EACH T-Settlement  WHERE T-Settlement.T-AmtFc <> 0 NO-LOCK ,
           EACH Claimdet WHERE Claimdet.Claimserno = Pi_ClaimSerno 
                           AND Claimdet.ClaimSeq   = T-Settlement.T-Sequence NO-LOCK,
           EACH ST-CLAIMTRN WHERE ST-CLAIMTRN.Class_Code = CLAIMRI.CoverClass
                              AND LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList) > 0 
                              BREAK BY Claimdet.ClaimSeq 
                                    BY St-ClaimTrn.Cover  :
           ASSIGN LD_RITrnAmt       = LD_RITrnAmt       + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-AmtList))
                  CLAIMRI.ClaimPaid = CLAIMRI.ClaimPaid + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-AmtList))
                  LD_FacRIAmt       = LD_FacRIAmt       + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-AmtList)).

            IF LAST-OF (Claimdet.ClaimSeq) THEN DO:
                IF LD_RITrnAmt <> 0  THEN DO:
                    RUN CreateRIRecord (CLAIMRI.CoverClass, "7").    /* Claim from R/I */
                    IF RETURN-VALUE <> "" THEN UNDO PAY-CLAIM, RETURN RETURN-VALUE.
                END.
                IF LD_FacRIAmt <> 0  THEN DO:
                    RUN CreateFacRecords ("7").    /* Claim from Facultative R/I */
                    IF RETURN-VALUE <> "" THEN UNDO PAY-CLAIM, RETURN RETURN-VALUE.
                END.
                ASSIGN LD_RITrnAmt  = 0
                       LD_FacRIAmt  = 0 .
            END.
       END.   
   END.            
   
   RUN UpdateItemStatus.
   IF RETURN-VALUE <> ""  THEN UNDO PAy-Claim , RETURN "Error".
   RUN UpdateRIData.
   RUN UnLockClaimRecord.
   /*FOR EACH claimri WHERE claimri.claimserno  = Pi_claimserno :
       MESSAGE claimri.cover "claimri.claimpaid " claimri.claimpaid skip
           "claimri.claimeval" claimri.claimeval.
   END.
   UNDO , RETURN "error".*/
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreatePayTo Main-Frame 
PROCEDURE CreatePayTo :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    IF Pi_RecType = 5 THEN DO:
        FOR EACH T-RecoveryDet NO-LOCK :
            FIND T-PayTo WHERE T-PayTo.Pin = T-RecoveryDet.Pin NO-ERROR.
            IF NOT AVAIL T-PayTo  THEN DO:
                CREATE T-PayTO.
                ASSIGN T-PayTo.Pin     = T-RecoveryDet.Pin 
                       T-PayTo.Name    = T-RecoveryDet.T-NAME.
            END.    
            ASSIGN T-PayTo.ClaimEval     = T-PayTo.ClaimEval + T-RecoveryDet.RecovAmt
                   T-PayTo.T-Os          = T-PayTo.T-Os + T-RecoveryDet.T-Os
                   T-PayTo.ClaimPaid     = T-PayTo.ClaimPaid + T-RecoveryDet.RecovPaid.
                   

        END.
    END.
    ELSE DO :
        FOR EACH T-ClaimItem NO-LOCK :
            IF Pc_Action ="View" AND LOOKUP(T-claimItem.ITEM,LC_Deductible) > 0 THEN NEXT.
            FIND T-PayTo WHERE T-PayTo.Pin = T-ClaimItem.Pin NO-ERROR.
            IF NOT AVAIL T-PayTo  THEN DO:
                CREATE T-PayTO.
                ASSIGN T-PayTo.Pin     = T-ClaimItem.Pin 
                       T-PayTo.Name    = T-ClaimItem.NAME.
            END.    
            ASSIGN T-PayTo.ClaimEval     = T-PayTo.ClaimEval + T-ClaimItem.ClaimEval
                   T-PayTo.T-Os          = T-PayTo.T-Os + T-ClaimItem.T-Os
                   T-PayTo.ClaimPaid     = T-PayTo.ClaimPaid + T-ClaimItem.ClaimPaid
                   T-PayTo.RecovEval     = T-PayTo.RecovEval + T-ClaimItem.RecovEval.
                   
        END.
    END.
    IF Pc_Action = "View" THEN RETURN "".
    
    FOR EACH T-Payto :
        IF T-Payto.T-Os = 0 THEN DO:
            FOR EACH T-ClaimItem WHERE T-ClaimItem.Pin = T-Payto.Pin :
                DELETE T-ClaimItem.
            END.
            DELETE T-Payto.
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateQuotEval Main-Frame 
PROCEDURE CreateQuotEval :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:

DEF VAR LC_Item      AS CHAR NO-UNDO.
DEF VAR Ld_Liability AS DEC  NO-UNDO.

DEF BUFFER Bt-Quotation FOR T-Quotation.

ASSIGN Ld_Liability = (IF Li_claimantNo = 1 THEN 100 ELSE Ld_MainLiability).

CASE T-Quotation.QType:
    WHEN "1" THEN ASSIGN LC_Item = {&Item-SP}  + "," + {&iTEM-Mis}. 
    WHEN "2" THEN ASSIGN LC_Item = {&Item-LAB} + "," + {&iTEM-Mis}. 
    WHEN "3" THEN ASSIGN LC_Item = {&Item-SP}  + "," + {&Item-LAB} + "," + {&iTEM-Mis}. 
    WHEN "4" THEN ASSIGN LC_Item = {&Item-LabSp} + "," + {&iTEM-Mis}. 
END CASE.

DO I = 1 TO NUM-ENTRIES(LC_Item) :
    IF NOT CAN-FIND (FIRST T-ClaimItem WHERE T-ClaimItem.ClaimSerno   =  Pi_ClaimSerno     
                                         AND T-ClaimItem.CoverClass   = LC_CoverClass
                                         AND T-ClaimItem.ITEM         = ENTRY(I,LC_Item)        
                                         AND T-ClaimItem.ClaimantType = LC_ClaimantType         
                                         AND T-ClaimItem.ClaimantNo   = Li_claimantNo NO-LOCK ) THEN NEXT.

    FOR EACH T-ClaimItem  WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno     
                            AND T-ClaimItem.CoverClass   = LC_CoverClass           
                            AND T-ClaimItem.ITEM         = ENTRY(I,LC_Item)        
                            AND T-ClaimItem.ClaimantType = LC_ClaimantType         
                            AND T-ClaimItem.ClaimantNo   = Li_claimantNo 
                            AND T-ClaimItem.Pin <> T-Quotation.Pin :
        IF T-ClaimItem.ClaimPaid = 0  THEN
            DELETE T-ClaimItem.
    END.

    FIND FIRST T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                             AND T-ClaimItem.CoverClass   = LC_CoverClass
                             AND T-ClaimItem.ITEM         = ENTRY(I,LC_Item)
                             AND T-ClaimItem.ClaimantType = LC_ClaimantType
                             AND T-ClaimItem.ClaimantNo   = Li_claimantNo
                             AND T-ClaimItem.Pin          = T-Quotation.Pin  NO-ERROR. 
    IF NOT AVAIL T-ClaimItem THEN DO:
            CREATE T-ClaimItem.
            ASSIGN T-ClaimItem.ClaimSerno   = Pi_ClaimSerno    
                   T-ClaimItem.CoverClass   = LC_CoverClass    
                   T-ClaimItem.ITEM         = ENTRY(I,LC_Item)            
                   T-ClaimItem.ClaimantType = LC_ClaimantType  
                   T-ClaimItem.ClaimantNo   = Li_claimantNo    
                   T-ClaimItem.Pin          = T-Quotation.Pin.
                   

            FIND T-ItemDesc    WHERE T-ItemDesc.T-ItmCode      = T-ClaimItem.ITEM   NO-LOCK NO-ERROR.
            IF AVAIL T-ItemDesc  THEN
                 ASSIGN T-ClaimItem.ItemDesc = T-ItemDesc.T-ItmDesc
                        T-ClaimItem.Order    = T-itemDesc.T-Order  
                        T-ClaimItem.CanDupl  = T-ItemDesc.T-CanDupl .
    
    END.
    ELSE DO :
        IF T-ClaimItem.QPin <> 0 AND  T-ClaimItem.QPin <> T-Quotation.Pin THEN do:
            FIND Bt-Quotation WHERE Bt-Quotation.Pin = T-ClaimItem.Qpin NO-LOCK NO-ERROR.
            IF AVAIL Bt-Quotation AND Bt-Quotation.STATUS_Code = "A" THEN
                    NEXT . /*already used other quotation*/
        END.
    END.
    IF T-ClaimItem.ClaimPaid = 0 THEN DO:
        ASSIGN T-ClaimItem.QPin = T-Quotation.Pin.
        CASE T-ClaimItem.ITEM :
            WHEN  {&Item-SP}  THEN DO:
                ASSIGN T-ClaimItem.ClaimEval = (T-Quotation.PartsCost - T-Quotation.PartsDiscount) * Ld_Liability / 100.
            END.
            WHEN {&Item-Mis} THEN DO:
                ASSIGN T-ClaimItem.ClaimEval = T-Quotation.Miscellaneous * Ld_Liability / 100.
                IF T-ClaimItem.ClaimEval = 0  THEN DELETE T-ClaimItem.
            END.
            WHEN {&Item-LabSP} THEN DO:
                ASSIGN T-ClaimItem.ClaimEval = (T-Quotation.LaborAndParts - T-Quotation.LaborPartsDiscount) * Ld_Liability / 100.
            END.
            WHEN  {&Item-Lab} THEN DO:
                ASSIGN T-ClaimItem.ClaimEval = (T-Quotation.LaborCost - T-Quotation.LaborDiscount) * Ld_Liability / 100 .
            END.
        END CASE.
               /*T-ClaimItem.ClaimPaid = 0 nooooooooooooooooo maybe there is a payment on this item */
        IF AVAIL T-ClaimItem  THEN DO:
            ASSIGN T-ClaimItem.T-Os      = T-ClaimItem.ClaimEval - T-ClaimItem.ClaimPaid 
                   T-ClaimItem.RecovEval = 0 .
        
            FIND Persons WHERE Persons.Pin = T-Quotation.Pin NO-LOCK NO-ERROR.
            IF AVAIL Persons  THEN
                ASSIGN T-ClaimItem.NAME = {incl\fullname.i}.
        END.
    END.
   
END. /*do i */
END. /*do with frame */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRecovery Main-Frame 
PROCEDURE CreateRecovery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_ClaimSeq     AS INT      NO-UNDO.
DEF VAR LI_ClaimSerial  AS INT      NO-UNDO.
DEF BUFFER B-RecoveryDet FOR RecoveryDet    .
DEF VAR ld_paid AS DEC NO-UNDO.
ASSIGN Ld_TotFcAmt    = 0
       Ld_TotOcAmt    = 0
       Ld_TotLcAmt    = 0 
       Ld_TotCCAmt    = 0
       ld_FcDiff      = 0
       ld_OcDiff      = 0.

RECOVER-CLAIM:
DO TRANSACTION
   ON ERROR  UNDO RECOVER-CLAIM, RETURN "ERROR"
   ON ENDKEY UNDO RECOVER-CLAIM, RETURN "ERROR"
   ON QUIT   UNDO RECOVER-CLAIM, RETURN "ERROR"
   ON STOP   UNDO RECOVER-CLAIM, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:                     
   FOR EACH T-Settlement WHERE T-Settlement.T-AmtFc > 0 NO-LOCK :
       IF T-Settlement.Cur_Code = "" THEN DO :
           RETURN "Error".
       END.
       IF T-Settlement.T-AmtFc <> T-Settlement.Fc_Amt  THEN DO:
          MESSAGE T-Settlement.T-AmtFc SKIP T-Settlement.Fc_Amt
              VIEW-AS ALERT-BOX ERROR.
          UNDO Recover-Claim , RETURN "Error".
       END.
       FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClaimSerNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-CLAIMDET THEN DO:
          LI_ClaimSeq = 1.
       END.
       ELSE DO:
          ASSIGN LI_ClaimSeq = B-CLAIMDET.ClaimSeq + 1.
       END.
    
       FIND LAST B-CLAIMDET USE-INDEX CLMSERIAL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-CLAIMDET THEN DO:
          IF LOCKED B-CLAIMDET THEN DO:
             MESSAGE "Claim Detail Locked by Another User" SKIP
                     "     Please Try Sometimes Later."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO RECOVER-CLAIM, RETURN "ERROR".
          END.
          LI_ClaimSerial = 1.
       END.
       ELSE DO:
          ASSIGN LI_ClaimSerial = B-CLAIMDET.ClaimSerial + 1.
       END.
       FOR EACH T-RecoveryDet WHERE T-RecoveryDet.Pin = T-Settlement.T-Pin 
                                AND T-RecoveryDet.RecovPaid > 0 NO-LOCK :
           /*FIND ClaimItem WHERE ClaimItem.ClaimSerno   = T-RecoveryDet.ClaimSerno
                            AND ClaimItem.CoverClass   = T-RecoveryDet.CoverClass
                            AND ClaimItem.ITEM         = T-RecoveryDet.ITEM
                            AND ClaimItem.ClaimantType = T-RecoveryDet.ClaimantType
                            AND ClaimItem.ClaimantNo   = T-RecoveryDet.ClaimantNo 
                            /*AND ClaimItem.Pin          = T-RecoveryDet.Pin  no this pin */ NO-ERROR.
           IF AVAIL ClaimItem  THEN DO:
               ASSIGN ClaimItem.Status_Code      = /*dont know*/
                      ClaimItem.RecovPaid        = ClaimItem.RecovPaid + T-RecoveryDet.RecovPaid  .
           END.    
             */
           ld_paid = 0 .
           FOR EACH B-RecoveryDet WHERE B-RecoveryDet.ClaimSerno = T-RecoveryDet.ClaimSerno
                                    AND B-RecoveryDet.CoverClass = T-RecoveryDet.CoverClass 
                                    AND B-RecoveryDet.Pin        = T-RecoveryDet.Pin NO-LOCK :
               ASSIGN Ld_Paid = Ld_Paid + B-RecoveryDet.RecovPaid.
           END.
           ld_paid = Ld_Paid + T-RecoveryDet.RecovPaid.
           CREATE RecoveryDet.
           ASSIGN RecoveryDet.ClaimSerNo     = T-RecoveryDet.ClaimSerno
                  RecoveryDet.CoverClass     = T-RecoveryDet.CoverClass
                  /*RecoveryDet.Item           = T-ClaimItem.ITEM
                  RecoveryDet.ClaimantType   = T-ClaimItem.ClaimantType
                  RecoveryDet.ClaimantNo     = T-ClaimItem.ClaimantNo */
                  RecoveryDet.Pin            = T-RecoveryDet.Pin
                  RecoveryDet.ClaimSeq       = LI_ClaimSeq 
                  RecoveryDet.Status_Code    = (IF T-RecoveryDet.RecovAmt - ld_Paid /*T-RecoveryDet.RecovPaid*/ = 0 THEN "P" ELSE "U")
                  RecoveryDet.RecovAmt       = T-RecoveryDet.RecovAmt
                  RecoveryDet.RecovPaid      = T-RecoveryDet.RecovPaid 
                  RecoveryDet.RecovPct       = T-RecoveryDet.RecovPct
                  RecoveryDet.RecoveryNotes  = T-RecoveryDet.RecoveryNotes.

       END.
                      
       CREATE CLAIMDET.
       ASSIGN CLAIMDET.ClaimSerNo   = PI_ClaimSerNo
              CLAIMDET.ClaimSeq     = LI_ClaimSeq
              CLAIMDET.RecDate      = TODAY
              CLAIMDET.RecType      = "5" 
              CLAIMDET.CoverList    = T-Settlement.T-CvrList
              CLAIMDET.CoverAmt     = T-Settlement.T-AmtList
              CLAIMDET.CoverRecEval = T-Settlement.T-RecList
              CLAIMDET.ItemList     = "" 
              CLAIMDET.ItemAmt      = "" 
              CLAIMDET.ItemRecEval  = "" 
              CLAIMDET.Cur_Code     = POLCOM.Cur_Code
              CLAIMDET.DetailDesc   = ""
              CLAIMDET.FC_Amount    = T-Settlement.T-AmtFc 
              CLAIMDET.LC_Amount    = ROUND( T-Settlement.T-AmtFc * LD_ToLCRate, LI_LCDec)       
              CLAIMDET.CC_Amount    = ROUND( T-Settlement.T-AmtFc * LD_ToCCRate, LI_CCDec)       
              CLAIMDET.FeesEval     = 0
              CLAIMDET.RecoveryEval = 0
              CLAIMDET.PIN          = T-Settlement.T-Pin 
              CLAIMDET.ClaimantName = ""
              CLAIMDET.ClaimSerial  = LI_ClaimSerial
              CLAIMDET.Cancelled    = no
              CLAIMDET.CancelSerial = 0
              CLAIMDET.FacDocNo     = ""
              CLAIMDET.OPCurCode    = T-Settlement.Cur_Code /*LC_OPCur*/
              CLAIMDET.OC_Amount    = T-Settlement.Oc_Amt /*ROUND(T-Settlement.T-AmtFc * LD_OCAmount / Ld_FcAmount,LI_OCDec)*/
              CLAIMDET.User_No      = GI_UserNo
              Ld_TotFcAmt               = Ld_TotFcAmt  + Claimdet.Fc_Amount
              Ld_TotOcAmt               = Ld_TotOcAmt  + Claimdet.Oc_Amount
              Ld_TotLcAmt               = Ld_TotLcAmt  + Claimdet.LC_Amount
              Ld_TotCCAmt               = Ld_TotCCAmt  + Claimdet.CC_Amount
              T-Settlement.T-AmtOc      = CLAIMDET.OC_Amount
              T-Settlement.T-AmtCC      = CLAIMDET.CC_Amount 
              T-Settlement.T-AmtLC      = CLAIMDET.LC_Amount
              T-Settlement.T-Sequence   = Claimdet.ClaimSeq.
       LC_Work = (IF LL_DirectBus THEN "CRD#" ELSE "CRA#").
       RUN CreateUNPAID (LC_Work, 1).
       IF RETURN-VALUE <> "" THEN UNDO Recover-Claim, RETURN RETURN-VALUE.
   END. /*for each settl*/

   FOR EACH T-PayTo NO-LOCK ,
       EACH T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno   = Pi_ClaimSerno
                            AND T-RecoveryDet.Pin          = T-PayTo.Pin 
                            AND T-RecoveryDet.RecovPaid <> 0 NO-LOCK:
           FIND T-Settl WHERE T-Settl.cover = T-RecoveryDet.CoverClass NO-ERROR.
           IF NOT AVAIL T-Settl THEN DO :
               CREATE T-Settl.
               ASSIGN T-Settl.Cover = t-RecoveryDet.CoverClass.
           END.
           ASSIGN T-Settl.Fc_amt = T-Settl.Fc_amt + T-PayTo.Fc_Amt.
   END. 
   FOR EACH T-Settl,
          EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                         AND CLAIMRI.RecType    = "1"
                         AND CLAIMRI.CoverClass = T-Settl.Cover:
          ASSIGN CLAIMRI.Recovered = CLAIMRI.Recovered + T-Settl.Fc_Amt.
          
   END.
      
    /*
   FOR EACH ST-CLAIMTRN,
       EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "1"
                      AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover:
       ASSIGN CLAIMRI.Recovered = CLAIMRI.Recovered + ST-CLAIMTRN.RecoveryEval.
   END.
   */
   
   RUN LockClaimRecord.
   IF RETURN-VALUE <> "" THEN UNDO RECOVER-CLAIM, RETURN "ERROR".

   ASSIGN CLAIMS.RecoveryAmt[1]  = CLAIMS.RecoveryAmt[1] + LD_TotFCAmt
          CLAIMS.RecoveryAmt[2]  = CLAIMS.RecoveryAmt[2] + LD_TotLcAmt 
          CLAIMS.RecoveryAmt[3]  = CLAIMS.RecoveryAmt[3] + LD_TotCCAmt  .

   RUN ComputeOSAmt.
   ASSIGN CLAIMS.ClaimStatus = (IF LL_Settled THEN "2" ELSE "1").
   RUN insur\claims\UClmWord.p (BUFFER CLAIMS, OUTPUT LC_Words).
   ASSIGN CLAIMS.WordIdx = LC_Words
          LD_FacRIAmt    = 0.
   /* UPDATE R/I CLAIMRI RECORDS */
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "2":
       LD_RITrnAmt = 0.
       FOR EACH T-Settlement NO-LOCK ,
           EACH Claimdet WHERE Claimdet.Claimserno = Pi_ClaimSerno 
                           AND Claimdet.ClaimSeq   = T-Settlement.T-Sequence NO-LOCK,
           EACH ST-CLAIMTRN WHERE ST-CLAIMTRN.Class_Code = CLAIMRI.CoverClass
                              AND LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList) > 0 
                              BREAK BY Claimdet.ClaimSeq 
                                    BY St-ClaimTrn.Cover  :
               ASSIGN LD_RITrnAmt       = LD_RITrnAmt       + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-RecList))
                      CLAIMRI.Recovered = CLAIMRI.Recovered + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-RecList))
                      LD_FacRIAmt       = LD_FacRIAmt       + dec(ENTRY(LOOKUP(ST-CLAIMTRN.Cover,T-Settlement.T-CvrList),T-Settlement.T-RecList)).

               IF LAST-OF (Claimdet.ClaimSeq) THEN DO:
                   IF Ld_RiTrnAmt <> 0  THEN DO:
                       RUN CreateRIRecord (CLAIMRI.CoverClass, "8").   /* Pay Recovery to R/I */
                       IF RETURN-VALUE <> "" THEN UNDO Recover-CLAIM, RETURN RETURN-VALUE.
                   END.
                   IF Ld_FacRiAmt <> 0  THEN DO:
                       RUN CreateFacRecords ("8").    /* Pay Recovery to Facultative R/I */
                       IF RETURN-VALUE <> "" THEN UNDO RECOVER-CLAIM, RETURN "ERROR".
                   END.
                   ASSIGN LD_RITrnAmt  = 0
                          LD_FacRIAmt  = 0 .
               END.
       END.
   END.

   RUN UpdateItemStatus.
   IF RETURN-VALUE <> ""  THEN UNDO Recover-Claim , RETURN "Error".
   RUN UpdateRIData.
   RUN UnLockClaimRecord. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRecovEval Main-Frame 
PROCEDURE CreateRecovEval :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM Pi_ClaimSeq AS INT NO-UNDO.
DEF VAR ld_Recov            AS DEC NO-UNDO.

DO WITH FRAME Main-Frame :
    IF NOT ll_Reset  THEN DO:
    
        FIND FIRST St-ClaimTrn WHERE St-ClaimTrn.RecoveryEval <> 0 NO-LOCK NO-ERROR.
        IF AVAIL St-ClaimTrn THEN DO :
            FIND  FIRST T-RecoveryDet NO-LOCK NO-ERROR.
            IF NOT AVAIL T-RecoveryDet  THEN DO:
                MESSAGE "No Recovery Record is Available!"
                VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
        END. 
        FOR EACH St-ClaimTrn NO-LOCK :
            ld_Recov  = 0 .
            FOR EACH T-RecoveryDet WHERE T-RecoveryDet.Cover = St-ClaimTrn.Cover NO-LOCK  :
                ASSIGN ld_Recov  = Ld_Recov + T-RecoveryDet.RecovAmt .
            END.
            
            IF ld_Recov <> St-ClaimTrn.RecoveryEval THEN DO:
                    MESSAGE "Recovery Error!"  ld_Recov  St-ClaimTrn.RecoveryEval 
                        VIEW-AS ALERT-BOX ERROR.
                    RETURN "Error".
            END.
            IF St-ClaimTrn.RecoveryEval <> 0 AND St-ClaimTrn.ClaimAmt = 0 THEN DO:
                MESSAGE "Recovery Error .There is no claimed amount on cover " + St-ClaimTrn.Cover  + " !" 
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
    
            END.
        END.
    END.


    Create-Rec:
    DO TRANSACTION
       ON ERROR  UNDO Create-Rec, RETURN "ERROR"
       ON ENDKEY UNDO Create-Rec, RETURN "ERROR"
       ON QUIT   UNDO Create-Rec, RETURN "ERROR"
       ON STOP   UNDO Create-Rec, RETURN "ERROR"
       WITH FRAME MAIN-FRAME: 
        FOR EACH T-RecoveryDet WHERE T-Recoverydet.pin > 0 NO-LOCK :
            FIND RecoveryDet WHERE RecoveryDet.ClaimSerno = T-RecoveryDet.ClaimSerno
                               AND RecoveryDet.CoverClass = T-RecoveryDet.CoverClass
                               AND RecoveryDet.Pin        = T-RecoveryDet.Pin 
                               AND RecoveryDet.ClaimSeq   = Pi_ClaimSeq NO-LOCK NO-ERROR.
            IF AVAIL RecoveryDet  THEN DO:
                MESSAGE "Error in Recovery Validation!" SKIP
                        T-RecoveryDet.CoverClass T-RecoveryDet.Pin T-RecoveryDet.ClaimSeq.
                UNDO Create-Rec,RETURN "Error".
            END.
            CREATE RecoveryDet.
            BUFFER-COPY T-RecoveryDet TO RecoveryDet ASSIGN RecoveryDet.ClaimSeq  = Pi_ClaimSeq.
            IF ll_Reset  THEN ASSIGN RecoveryDet.RecovPaid = 0 .
        END.
    END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateRIRecord Main-Frame 
PROCEDURE CreateRIRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Class    AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_Type     AS CHAR NO-UNDO.
DEF VAR LI_Sign     AS INT NO-UNDO.
CREATE-RI:
DO TRANSACTION
   ON ERROR  UNDO CREATE-RI, RETURN "ERROR"
   ON ENDKEY UNDO CREATE-RI, RETURN "ERROR"
   ON QUIT   UNDO CREATE-RI, RETURN "ERROR"
   ON STOP   UNDO CREATE-RI, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   ASSIGN LI_Sign = (IF PC_Type = "7" THEN -1 ELSE 1).
   FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                      AND CESSION.Policy_No  = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                      AND CESSION.CSerNo     = POLCOM.Policy_Seq * 100
                      AND CESSION.Rec_Sign   = "0" 
                      AND CESSION.Class_Code = PC_Class NO-LOCK:
       CREATE B-CESSION.
       BUFFER-COPY   CESSION
                TO B-CESSION
            ASSIGN B-CESSION.CSerNo     = CLAIMDET.ClaimSerial
                   B-CESSION.NetPremium = LD_RITrnAmt * LI_Sign
                   B-CESSION.CessStatus = "9"     /* Proceed */
                   B-CESSION.Created_on = TODAY
                   B-CESSION.Rec_Sign   = PC_Type
                   B-CESSION.Rec_Type   = "1".    /* Issued */
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateUNPAID Main-Frame 
PROCEDURE CreateUNPAID :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_ReferCode    AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_Sign         AS INT  NO-UNDO.
DEF VAR   LI_UnpaidPIN              AS INT  NO-UNDO.

CREATE-UNPAID:
DO TRANSACTION
   ON ERROR  UNDO CREATE-UNPAID, RETURN "ERROR"
   ON ENDKEY UNDO CREATE-UNPAID, RETURN "ERROR"
   ON QUIT   UNDO CREATE-UNPAID, RETURN "ERROR"
   ON STOP   UNDO CREATE-UNPAID, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   CREATE UNPAID.
   ASSIGN UNPAID.ReferCode      = PC_ReferCode
          UNPAID.SerialNo       = CLAIMDET.ClaimSerial
          UNPAID.ReferNo        = POLCOM.Pol_SerNo
          UNPAID.Cur_Code       = T-Settlement.Cur_Code /*LC_OPCur */
          UNPAID.TotalFC        = T-Settlement.T-AmtOc * PI_Sign
          UNPAID.TotalLC        = T-Settlement.T-AmtLc * PI_Sign
          UNPAID.Product        = POLCOM.Product
          UNPAID.Policy_No      = POLCOM.Policy_No
          UNPAID.PIN            = T-Settlement.T-Pin
          UNPAID.PINSeq         = 0 
          UNPAID.Prm_Status     = "U"
          UNPAID.DueDate        = TODAY
          UNPAID.Col_Code       = ""
          UNPAID.CollectorCode  = ""
          UNPAID.Agt_Code       = ""
          UNPAID.PaidDate       = ?.
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteItem Main-Frame 
PROCEDURE DeleteItem :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :

IF NOT AVAIL T-ClaimItem THEN RETURN "Error".
IF NOT CAN-FIND (FIRST Bt-ClaimItem WHERE Bt-ClaimItem.ClaimSerno    = T-ClaimItem.ClaimSerno
                                      AND Bt-ClaimItem.CoverClass    = T-ClaimItem.CoverClass   
                                      AND Bt-ClaimItem.ITEM          = T-ClaimItem.ITEM        
                                      AND Bt-ClaimItem.ClaimantType  = T-ClaimItem.ClaimantType
                                      AND Bt-ClaimItem.ClaimantNo    = T-ClaimItem.ClaimantNo
                                      AND Bt-ClaimItem.Sequence   <>   T-ClaimItem.Sequence) THEN 
    RETURN "Error".
FIND ClaimItem WHERE ClaimItem.ClaimSerno = Pi_claimSerno
                 AND ClaimItem.CoverClass = T-ClaimItem.CoverClass
                 AND ClaimItem.ITEM       = T-ClaimItem.ITEM
                 AND ClaimItem.ClaimantType = T-ClaimItem.ClaimantType 
                 AND ClaimItem.ClaimantNo   = T-ClaimItem.ClaimantNo 
                 AND ClaimItem.Pin          = T-ClaimItem.Pin NO-LOCK NO-ERROR.
IF AVAIL ClaimItem AND ClaimItem.ClaimPaid <> 0 THEN RETURN "Error".
DELETE T-ClaimItem.         
RUN OpenItemQuery.       

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DispBrw Main-Frame 
PROCEDURE DispBrw :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
DEF VAR LC_Currency AS CHAR  NO-UNDO.

ASSIGN      Recov-Brw:HIDDEN                                   = (IF Pi_RecType = 5 THEN FALSE ELSE TRUE )
            CvrRec-Brw:HIDDEN                                  = (IF Pi_RecType = 5 THEN FALSE ELSE TRUE )
            Pay-Brw:HIDDEN                                     = (IF Pi_RecType = 1 THEN TRUE  ELSE FALSE)
            Item-Brw:HIDDEN                                    = (IF Pi_RecType = 1 THEN FALSE ELSE TRUE)
            DetItem-Brw:HIDDEN                                 = (IF Pi_RecType = 5 OR Pi_RecType = 1 THEN TRUE ELSE FALSE)
            CvrRec-Brw:HIDDEN                                  = (IF Pi_RecType = 5 THEN FALSE ELSE TRUE)
            Cvr-Brw:HIDDEN                                     = (IF Pi_RecType = 1 THEN FALSE ELSE TRUE)
            Veh-Brw:HIDDEN                                     = (IF Pi_RecType = 1 THEN FALSE ELSE TRUE)
            Stp-Brw:HIDDEN                                     = (IF Pi_RecType = 1 THEN FALSE ELSE TRUE)
            Btn-Recovery:HIDDEN                                = (IF Pi_RecType = 1 THEN FALSE ELSE TRUE)
            Lc_Claimant:HIDDEN                                 = (IF Pi_RecType = 1 THEN FALSE ELSE TRUE)
            Btn-Quotation:VISIBLE                              = (IF Pi_RecType = 1 THEN TRUE  ELSE FALSE)
            Btn-Recovery:SENSITIVE                             = (IF Pi_RecType = 1 THEN TRUE ELSE FALSE)
            Ld_TotStlAmt:VISIBLE                               = (IF Pi_RecType = 1 THEN FALSE ELSE TRUE)
            /*ll_DedIsRecovery:VISIBLE                           = (IF pi_rectype = 1 THEN TRUE ELSE FALSE)*/
            B_Reset:VISIBLE                                    = (IF pi_rectype = 1 THEN TRUE ELSE FALSE)
            ll_ApplyLoading:VISIBLE                            = (IF pi_rectype = 1 THEN TRUE ELSE FALSE) 
            ll_ApplyLoading:SENSITIVE                          = (Pc_Action <> "View") 
            /*ll_DedIsRecovery:SENSITIVE                         = (Pc_Action <> "View") .*/ .

ASSIGN Lc_Cur:HIDDEN                                           = (IF Pi_RecType = 1 THEN FALSE ELSE TRUE)
       LC_OPCur:HIDDEN                                         = (IF Pi_RecType = 1 THEN TRUE ELSE FALSE)
       LC_OPCur:SENSITIVE                                      = (IF Pi_RecType <> 1 AND Pc_Action <> "View" THEN TRUE ELSE FALSE)
       LC_OPCYDesc:HIDDEN                                      = (IF Pi_RecType = 1 THEN TRUE ELSE FALSE)
       LD_OCAmount:HIDDEN                                      = (IF Pi_RecType = 1 THEN TRUE ELSE FALSE)
       LD_OCAmount:SENSITIVE                                   = (IF Pi_RecType <> 1 AND Pc_Action <> "View" THEN TRUE ELSE FALSE)
       LD_FcAmount:HIDDEN                                      = (IF Pi_RecType = 1 THEN TRUE ELSE FALSE)
       LD_OCAmount:LABEL                                       = (IF Pi_RecType <> 1 THEN "Amt/ " + LC_OPCYDesc ELSE "").
                   
CASE Pi_RecType :
    WHEN 1 THEN DO:
        FIND FIRST St-ClaimTrn NO-LOCK NO-ERROR.
        ASSIGN LC_CoverClass = St-ClaimTrn.Cover.
        APPLY "Value-Changed" TO Veh-Brw .
        RUN OpenItemQuery.
        {&open-query-Cvr-Brw}
            
    END.
    WHEN 2 OR WHEN 3 THEN DO:
        ASSIGN Ld_TotStlAmt:LABEL                                    = "Total Fees Amount"
               T-ClaimItem.RecovEval:LABEL IN BROWSE DetItem-Brw     = ""         
               T-ClaimItem.ClaimPaid:READ-ONLY IN BROWSE DetItem-Brw = FALSE
               T-ClaimItem.RecovEval:READ-ONLY IN BROWSE DetItem-Brw = TRUE  
               LD_OCAmount:LABEL                                     = "Amt/ " + LC_OPCYDesc
               LD_FcAmount:LABEL                                     = "Fees/ " + LC_PolCy
               LC_OPCur:LABEL                                        = "Fees Cur"
               T-PayTo.ClaimEval:LABEL IN BROWSE Pay-Brw             = (IF Pi_RecType = 2 THEN "Expert Fees" ELSE "Legal Fees")
               T-PayTo.T-Os:LABEL IN BROWSE Pay-Brw                  = "O/S Fees!Amount"    
               T-PayTo.ClaimPaid:LABEL IN BROWSE Pay-Brw             = "Fees Paid"
               T-PayTo.RecovEval:LABEL IN BROWSE PAy-Brw             = ""         
               T-ClaimItem.ClaimPaid:LABEL IN BROWSE DetItem-Brw    = "Fees Paid!Amount"
               T-ClaimItem.ClaimEval:LABEL IN BROWSE DetItem-Brw    = "Fees!Evaluation"
               T-ClaimItem.T-OS:LABEL IN BROWSE DetItem-Brw         = "O/s Fees! Amount".
               

        ENABLE Pay-Brw DetItem-Brw.
        {&Open-Query-Pay-Brw}
        APPLY "Value-Changed" TO Pay-Brw.
        IF Pc_Action = "View" THEN DO:
            ASSIGN T-ClaimItem.ClaimPaid:READ-ONLY IN BROWSE DetItem-Brw = TRUE
                   T-ClaimItem.RecovEval:READ-ONLY IN BROWSE DetItem-Brw = TRUE.
            FIND ClaimDet WHERE Claimdet.claimSerno = Pi_ClaimSerno
                            AND Claimdet.ClaimSeq   = Pi_ClaimSeq NO-LOCK NO-ERROR.
            IF NOT AVAIL Claimdet  THEN RETURN "Error".
            FIND Unpaid WHERE Unpaid.ReferCode = "PCF#"
                          AND Unpaid.Serialno  = CLAIMDET.ClaimSerial     NO-LOCK NO-ERROR.
            IF NOT AVAIL Unpaid  THEN RETURN "Error".
            RUN lib\GetCYDes.p (Unpaid.Cur_Code, no, OUTPUT LC_Currency).
            ASSIGN LC_OpCur:SCREEN-VALUE     = Unpaid.Cur_Code
                   LC_OpCyDesc:SCREEN-VALUE  = ENTRY(2,LC_Currency)
                   Ld_OcAmount:SCREEN-VALUE = STRING(ABS(UNPAID.TotalFC))
                   Ld_FcAmount:SCREEN-VALUE = STRING(Claimdet.Fc_Amount)
                   Ld_TotStlAmt:HIDDEN      = TRUE
                   LC_Claimant:HIDDEN       = TRUE.

        END.
    END.
    WHEN 4 THEN DO:
        ASSIGN LD_OCAmount:LABEL                                 = "Amt/ " + LC_OPCYDesc
               T-ClaimITem.RecovEval:LABEL IN BROWSE DetItem-Brw = "Deduct.!Amount"
               T-PayTo.RecovEval:LABEL IN BROWSE Pay-Brw         = "Claim!Deductible" 
               LD_FcAmount:LABEL                                 = "Settlement/ " + LC_PolCy.
        ENABLE Pay-Brw DetItem-Brw .
        {&Open-Query-Pay-Brw}
        APPLY "Value-Changed" TO Pay-Brw.
        IF Pc_Action = "View" THEN DO:
            ASSIGN T-ClaimItem.ClaimPaid:READ-ONLY IN BROWSE DetItem-Brw = TRUE
                   T-ClaimItem.RecovEval:READ-ONLY IN BROWSE DetItem-Brw = TRUE.
            FIND ClaimDet WHERE Claimdet.claimSerno = Pi_ClaimSerno
                            AND Claimdet.ClaimSeq   = Pi_ClaimSeq NO-LOCK NO-ERROR.
            IF NOT AVAIL Claimdet  THEN RETURN "Error".
            FIND Unpaid WHERE Unpaid.ReferCode = (IF LL_DirectBus THEN "CPD#" ELSE "CPA#")
                          AND Unpaid.Serialno  = CLAIMDET.ClaimSerial     NO-LOCK NO-ERROR.
            IF NOT AVAIL Unpaid  THEN RETURN "Error".
            RUN lib\GetCYDes.p (Unpaid.Cur_Code, no, OUTPUT LC_Currency).
            ASSIGN LC_OpCur:SCREEN-VALUE     = Unpaid.Cur_Code
                   LC_OpCyDesc:SCREEN-VALUE  = ENTRY(2,LC_Currency)
                   Ld_OcAmount:SCREEN-VALUE = STRING(abs(UNPAID.TotalFC))
                   Ld_FcAmount:SCREEN-VALUE = STRING(Claimdet.Fc_Amount)
                   Ld_TotStlAmt:HIDDEN      = TRUE
                   LC_Claimant:HIDDEN       = TRUE.

        END.
    END.
    WHEN 5 THEN DO :
        ENABLE Pay-Brw Recov-Brw.
        {&Open-Query-Pay-Brw}
            
        APPLY "Value-Changed" TO Pay-Brw.
        ASSIGN LD_OCAmount:LABEL                                    = "Amt/ " + LC_OPCYDesc
               LD_FcAmount:LABEL                                    = "Recovery/ " + LC_PolCy
               LC_OPCur:LABEL                                       = "Recovery C/Y "
               Ld_TotStlAmt:LABEL                                   = "Total Recovery Amt"
               T-PayTo.ClaimEval:LABEL IN BROWSE Pay-Brw            = "Recovery!Evaluation"
               T-PayTo.T-Os:LABEL IN BROWSE Pay-Brw                 = "O/S Recovery!Amount"
               T-PayTo.ClaimPaid:LABEL IN BROWSE PAy-Brw            = "Paid Recovery!Amount"
               T-PayTo.RecovEval:LABEL IN BROWSE PAy-Brw            = "".



            
        IF Pc_Action = "View" THEN DO:
            ASSIGN T-RecoveryDet.RecovPaid:READ-ONLY IN BROWSE Recov-Brw = TRUE
                   T-RecoveryDet.RecoveryNotes:READ-ONLY IN BROWSE Recov-Brw = TRUE.
            FIND ClaimDet WHERE Claimdet.claimSerno = Pi_ClaimSerno
                            AND Claimdet.ClaimSeq   = Pi_ClaimSeq NO-LOCK NO-ERROR.
            IF NOT AVAIL Claimdet  THEN RETURN "Error".
            FIND Unpaid WHERE Unpaid.ReferCode = (IF LL_DirectBus THEN "CRD#" ELSE "CRA#")
                          AND Unpaid.Serialno  = CLAIMDET.ClaimSerial     NO-LOCK NO-ERROR.
            IF NOT AVAIL Unpaid  THEN RETURN "Error".
            RUN lib\GetCYDes.p (Unpaid.Cur_Code, no, OUTPUT LC_Currency).
            ASSIGN LC_OpCur:SCREEN-VALUE     = Unpaid.Cur_Code
                   LC_OpCyDesc:SCREEN-VALUE  = ENTRY(2,LC_Currency)
                   Ld_OcAmount:SCREEN-VALUE = STRING(abs(UNPAID.TotalFC))
                   Ld_FcAmount:SCREEN-VALUE = STRING(Claimdet.Fc_Amount)
                   Ld_TotStlAmt:HIDDEN      = TRUE
                   LC_Claimant:HIDDEN       = TRUE.

            
        END.
        {&Open-Query-Recov-Brw}
    END.
END CASE.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Frame  _DEFAULT-ENABLE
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
  DISPLAY Lc_Claimant Lc_Cur 
      WITH FRAME Main-Frame.
  ENABLE Veh-Brw sTp-Brw Cvr-Brw CvrRec-Brw ll_ApplyLoading Recov-Brw Item-Brw 
         B_DONE B_Cancel B_Reset 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlagDeceased Main-Frame 
PROCEDURE FlagDeceased :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_FlagPolicy   AS LOG NO-UNDO.
DEF BUFFER B-Polcom FOR Polcom.

DO WITH FRAME MAIN-FRAME:
   LL_FlagPolicy = no.
   FIND PERSONS WHERE PERSONS.PIN = CLAIMS.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE PERSONS THEN DO:
      IF INDEX("MF",PERSONS.Gender) > 0 THEN DO: 
         ASSIGN PERSONS.Status_Code = "9"
                PERSONS.Status_Date = CLAIMS.DateOccured
                LL_FlagPolicy = yes.
      END.
      FIND PERSONS WHERE PERSONS.PIN = CLAIMS.PIN NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      MESSAGE "Person's Record is Locked by another User and," SKIP
              "I need to Flag him as DECEASED, therefore the" SKIP
              "Transaction will not be Carried Forward now." SKIP(1)
              "Please try sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.

   IF NOT LL_FlagPolicy THEN RETURN "".
   
   IF NOT PRODUCT.Group_Pol THEN DO:
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                      AND B-POLCOM.Product = CLAIMS.Product
                      AND B-POLCOM.Policy_No = CLAIMS.Policy_No
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE B-POLCOM THEN DO:
         MESSAGE "Policy Record is Locked by another User and," SKIP
                 "I need to Flag it as CANCELLED/DECEASED, therefore" SKIP
                 "the Transaction will not be Carried Forward now." SKIP(1)
                 "Please try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      IF B-POLCOM.Status_Code = "A" THEN DO:
         MESSAGE "Policy is Currently being Amended, and" SKIP(1)
                 "I need to Flag it as CANCELLED/DECEASED, therefore" SKIP
                 "the Transaction will not be Carried Forward now." SKIP(1)
                 "Please Cancel or Issue Amendment and Retry." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      IF B-POLCOM.Status_Code = "I" THEN DO:
         ASSIGN B-POLCOM.Status_Code = "D"
                B-POLCOM.Status_Date = CLAIMS.DateOccured.
      END.
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                      AND B-POLCOM.Product = CLAIMS.Product
                      AND B-POLCOM.Policy_No = CLAIMS.Policy_No NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      FIND FIRST GRPMBR WHERE GRPMBR.Grp_SerNo = POLCOM.Proposal
                          AND GRPMBR.Grp_CertNo = CLAIMS.SMA_No
                          AND GRPMBR.RecType = "0" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE GRPMBR THEN DO:
         MESSAGE "ATTENTION!" SKIP(1)
                 "Could Not Locate Group Member Record." SKIP(1)
                 "It must be Cancelled Mannually!" SKIP(1)
                 "Transaction WILL BE COMMITTED." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
      ELSE DO:
         ASSIGN GRPMBR.Cancelled = yes
                GRPMBR.Last_Modified = CLAIMS.DateOccured.
         FIND FIRST GRPMBR WHERE GRPMBR.Grp_SerNo = POLCOM.Proposal
                             AND GRPMBR.Grp_CertNo = CLAIMS.SMA_No
                             AND GRPMBR.RecType = "0" NO-LOCK NO-ERROR.
      END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitializeParam Main-Frame 
PROCEDURE InitializeParam :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
ASSIGN LC_SecOD           =     "OD"                                         
       Lc_SecFir          =     "FIR"                                        
       Lc_SecTft          =     "THF"                                        
       Lc_SecHLD          =     "HLD"                                        
       Lc_SecPSG          =     "PSG"                                        
       Lc_SecTPL          =     "TPL"                                        
       Lc_SecBI           =     "BI" 
       Lc_SecMVH          =     "MVH"
       Lc_ItemDed         =     "Ded"                                        
       Lc_ItemSpDed       =     "SpDed"                                      
       Lc_ItemCRT         =     "CRT"                                        
       Lc_ItemDEATH       =     "DEATH"                                      
       Lc_ItemEVAL        =     "EVAL"                                       
       Lc_ItemIND         =     "IND"                                        
       Lc_ItemLAB         =     "LAB"                                        
       Lc_ItemMEDIN       =     "MEDIN"                                      
       Lc_ItemMEDOUT      =     "MEDOUT"                                     
       Lc_ItemMIS         =     "MIS"                                        
       Lc_ItemSP          =     "SP"                                         
       Lc_ItemTOW         =     "TOW"                                        
       Lc_ItemXP          =     "XP"                                         
       Lc_ItemLeg         =     "LEG"  /*legal fees */          .            
RETURN "". 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE InitialVariables Main-Frame 
PROCEDURE InitialVariables :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    DEF VAR LC_MinDriverAgeDeductPct AS CHAR NO-UNDO.
    /*RUN InitializeParam. */
    ASSIGN LC_InsName     = {Incl\FullName.i}
           Li_Order       = 0  
           Li_Count       = 0
           LC_Deceased    = ""
           LI_SMANo       = (IF PRODUCT.Group_Pol OR PRODUCT.TemplateCode = "MFP"
                           THEN 1 ELSE CLAIMS.SMA_No)
           LC_Hld         = ""
           LC_TFT         = ""
           LC_Xpert       = {&Item-XP} + "," + {&Item-LEG}
           LC_Deductible  = {&Item-Ded} + "," + {&Item-SpDed}
           LL_DistFeesToFac = YES /*for now */ .

    /*IF MotorClaim.Nbr_Vehicle = 0 THEN DO : 
        ASSIGN sTp-Brw:COL   = Veh-Brw:COL
               sTp-Brw:WIDTH = 2 * Veh-Brw:WIDTH.
          HIDE veh-brw. 
    END.
    ELSE IF MOTORCLAIM.Nbr_TP  = 0 THEN DO:
        ASSIGN veh-Brw:WIDTH = 2 * stp-Brw:WIDTH.
              HIDE stp-brw.
    END.*/
    
    RUN Lib\Sysparam.p("_SYSTEM.INI","MINAGEDED", OUTPUT Ld_MinDriverAgeDeductPct). 
    RUN Lib\Sysparam.p("_SYSTEM.INI","MINDRVAGE",     OUTPUT Li_DrvAge).
    FIND ClmDetails WHERE ClmDetails.ClaimSerno   = Pi_ClaimSerno 
                      AND ClmDetails.ClaimantType = "V" 
                      AND ClmDetails.ClaimantNo   = 1 NO-LOCK NO-ERROR.
    IF AVAIL ClmDetails THEN Ld_MainLiability =  ClmDetails.Liability .
    
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LC_PolCur             = ENTRY(1, LC_Work)
           LC_PolCy              = ENTRY(2, LC_Work)
           LI_CurDec             = INTEGER(ENTRY(3, LC_Work))
           LL_DirectBus          = (POLCOM.Src_of_Bus = "0")
           LC_CYList             = LC_PolCur
           LC_Cur:SCREEN-VALUE   = " All Amounts are in " + entry(2,LC_Work).         

    RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    ASSIGN LC_CYList = LC_CYList + "," + ENTRY(1,LC_Work) 
           LI_LCDec  = INTEGER(ENTRY(3, LC_Work)). 
    RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
    ASSIGN LC_CCur   = SYSENV.Budget_Cur
           LI_CCDec  = INTEGER(ENTRY(3, LC_Work))
           LC_CYList = LC_CYList + "," + ENTRY(1,LC_Work).
    RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCRate).
    RUN lib\GetCYRat.p (TODAY, CLAIMS.Cur_Code,   OUTPUT LD_CYRate).

    ASSIGN LD_ToLCRate = (IF POLCOM.Cur_Code = "01"    THEN 1 ELSE LD_CYRate)
           LD_ToCCRate = (IF POLCOM.Cur_Code = LC_CCur THEN 1 ELSE (LD_CYRate / LD_CCRate)).

    ASSIGN LL_ChkClmOS = yes. /* Default = Check w/ O/S */
    IF CAN-FIND(CODES WHERE CODES.Tbl_Name = "_SYSTEM.INI" 
                        AND CODES.Code     = "_CLMAUTH-W/OS" NO-LOCK) THEN DO:
       RUN lib\GetParam.p ("_SYSTEM.INI", "_CLMAUTH-W/OS",   OUTPUT LC_Work).
       IF RETURN-VALUE = "" THEN LL_ChkClmOS = (LC_Work = "yes").
    END.
    LL_ClaimReq = CAN-FIND(FIRST CODES WHERE CODES.Tbl_Name = "_CLAIM-REQ" NO-LOCK).
    /**/
    IF PC_Action <> "View" THEN DO:
       RUN lib\CanDoIt.p  ("AdvMotorClm", "RUN", OUTPUT LL_CanRun).
       IF NOT ll_CanRun AND NOT Gl_Develop THEN DO:
            MESSAGE "Sorry, but you're not Authorized to run this Process." SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION.
            RETURN "ERROR".
       END. 
       RUN lib\CanDoIt.p ("CLAIMS", "AddSpDeduct", OUTPUT LL_CanAddSpDeduct).
       RUN lib\CanDoIt.p ("CLAIMS", "SET-CLAIM-FACULT", OUTPUT LL_CanSetClaimFac).
       RUN lib\CanDoIt.p ("CLAIMS", "SETTLE-FEES", OUTPUT LL_CanSettleFees).
       RUN lib\CanDoIt.p ("CLAIMS", "RECOVER",     OUTPUT LL_CanRecover).
       ASSIGN LL_CanSettleClaim = (GC_UserDept = PRODUCT.Claim_Unit OR
                                   CAN-DO(GC_UserUnits, PRODUCT.Claim_Unit))
              LD_ClaimMaxSettle = 0.
       IF LL_CanSettleClaim THEN
          RUN lib\CanDoIt.p ("CLAIMS", "SETTLE-CLAIM", OUTPUT LL_CanSettleClaim).

       IF LL_CanSettleClaim THEN DO:
          RUN insur\claims\ClaimLim.p (GC_UserID, CLAIMS.Product, OUTPUT LD_ClaimMaxSettle).
          IF CLAIMS.Cur_Code <> SYSENV.USD_Cur THEN DO:
             RUN lib\GetCYRat.p (TODAY, SYSENV.USD_Cur, OUTPUT LD_USDRate).
             ASSIGN LD_ClaimMaxSettle = ROUND(LD_ClaimMaxSettle * LD_USDRate / LD_CYRate, 0).
          END.
          IF Claims.AuthorityData <> "" AND entry(1,Claims.AuthorityData) = "Granted" THEN
              ASSIGN LD_ClaimMaxSettle = DECIMAL(ENTRY(4,CLAIMS.AuthorityData)).
       END.
       IF GL_Develop THEN
          ASSIGN LL_CanSettleClaim = yes
                 LD_ClaimMaxSettle = 999999999.
       
    END.

    FOR EACH Quotation WHERE Quotation.ClaimSerNo = PI_ClaimSerNo NO-LOCK:
        FIND T-Quotation WHERE T-Quotation.ClaimSerNo = PI_ClaimSeRno
                           AND T-Quotation.Pin        = Quotation.Pin
                           AND T-Quotation.VehNo      = Quotation.VehNo NO-LOCK NO-ERROR.
        IF NOT AVAIL T-Quotation THEN DO:
            CREATE T-Quotation.
            BUFFER-COPY Quotation TO T-Quotation.
        END.
    END.   

    LL_MissingReq = CAN-FIND(FIRST CLAIMSRQ WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.CLaimSerNo 
                                              AND CLAIMSRQ.ReqStatus = "1" NO-LOCK).
    /*FIND CODES WHERE CODES.Tbl_Name = "_CLAIMS"
             AND CODES.Code = "DEATH" NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN LC_Deceased = CODES.Eng_Full.*/

    FOR EACH Codes WHERE Codes.Tbl_Name = "_ClmItems"  NO-LOCK :
        CREATE T-ItemDesc.
        ASSIGN T-ItemDesc.T-ItmCode  = Codes.CODE
               T-ItemDesc.T-ItmDesc  = TRIM(Codes.Eng_full)
               T-itemDesc.T-Order    = INT(Codes.Eng_Short)
               T-ItemDesc.T-CanDupl  = (IF LOOKUP(Codes.Frn_Short,"Can-Duplicate") > 0 THEN YES ELSE NO).
    END.

    /*RUN lib\CheckTrn.p.
    IF RETURN-VALUE <> "" THEN RETURN "ERROR". nooooooooo*/


END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockClaimRecord Main-Frame 
PROCEDURE LockClaimRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  FIND CURRENT CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
  IF NOT AVAILABLE CLAIMS THEN DO:
     MESSAGE "Claim Record Locked by Another User" SKIP
             "      Please try sometimes later."
        VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
  END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LockedMsg Main-Frame 
PROCEDURE LockedMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO:
  MESSAGE "Claim Record is Currently Locked by Another User" SKIP
          "Please, Try Sometimes Later" SKIP(1)
     VIEW-AS ALERT-BOX INFORMATION.  
  FIND Claims WHERE Claims.ClaimSerno = Pi_ClaimSerno NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenCvrQuery Main-Frame 
PROCEDURE OpenCvrQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
   IF Pi_RecType <> 5  THEN
        OPEN QUERY Cvr-Brw
            FOR EACH ST-CLAIMTRN NO-LOCK,
                EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                               AND CLAIMRI.RecType    = "1"
                               AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK,
               FIRST  bT-ClaimItem WHERE bT-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                                     AND bT-ClaimItem.CoverClass   = St-ClaimTrn.Cover
                                     AND bT-ClaimItem.ClaimantType = LC_ClaimantType
                                     AND bT-ClaimItem.ClaimantNo   = Li_ClaimantNo ,
              EACH COVERAGE OF ST-CLAIMTRN NO-LOCK.
    ELSE 
        OPEN QUERY CvrRec-Brw
            FOR EACH ST-CLAIMTRN NO-LOCK,
                EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                               AND CLAIMRI.RecType    = "1"
                               AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK,
               FIRST  bT-RecoveryDet WHERE bT-RecoveryDet.ClaimSerno   = Pi_ClaimSerno
                                       AND bT-RecoveryDet.CoverClass   = St-ClaimTrn.Cover,
              EACH COVERAGE OF ST-CLAIMTRN NO-LOCK.



 END. 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenDetItemQuery Main-Frame 
PROCEDURE OpenDetItemQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
 
     OPEN QUERY DetItem-Brw 
     FOR EACH T-claimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                            AND T-ClaimItem.Pin          = Li_PayToPin ,
         EACH BCOVERAGE WHERE BCoverage.Cover            = T-ClaimItem.CoverClass NO-LOCK.
         
         
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenItemQuery Main-Frame 
PROCEDURE OpenItemQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    IF NOT CAN-FIND (FIRST  T-claimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                           AND T-ClaimItem.CoverClass   = LC_CoverClass
                           AND T-ClaimItem.ClaimantType = LC_ClaimantType
                           AND T-ClaimItem.ClaimantNo   = Li_claimantNo NO-LOCK )
        OR lc_ClaimantType <> "V" THEN 
        ASSIGN Btn-Quotation:SENSITIVE = FALSE.
    ELSE 
        ASSIGN Btn-Quotation:SENSITIVE = TRUE.

    IF Pi_RecType = 4 AND 
        NOT CAN-FIND  (FIRST  T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                           AND T-ClaimItem.CoverClass   = LC_CoverClass
                           AND T-ClaimItem.ITEM         = {&Item-Ded}
                           AND T-ClaimItem.ClaimantType = LC_ClaimantType
                           AND T-ClaimItem.ClaimantNo   = Li_claimantNo NO-LOCK )
        THEN T-ClaimItem.RecovEval:READ-ONLY IN BROWSE Item-BRW = YES.

    OPEN QUERY Item-Brw 
    FOR EACH T-claimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                           AND T-ClaimItem.CoverClass   = LC_CoverClass
                           AND T-ClaimItem.ClaimantType = LC_ClaimantType
                           AND T-ClaimItem.ClaimantNo   = Li_claimantNo  BY T-claimItem.Order  .
        
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenRecovQuery Main-Frame 
PROCEDURE OpenRecovQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :

    OPEN QUERY Recov-Brw 
    FOR EACH T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno   = Pi_ClaimSerno
                             AND T-RecoveryDet.Pin          = Li_PayToPin,
        EACH bCoverage WHERE bCoverage.Cover = T-Recoverydet.CoverClass NO-LOCK .
        
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PinHelp Main-Frame 
PROCEDURE PinHelp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
DEF VAR LC_RETURN AS CHAR NO-UNDO.
IF LOOKUP(T-ClaimItem.ITEM,LC_Xpert) = 0  THEN DO:
    DO WHILE LC_return = "" : 
      RUN HELP\Persons.w(TRUE, "", INPUT-OUTPUT LC_RETURN).
      IF LC_RETURN <> "" THEN DO:
         IF NUM-ENTRIES(LC_RETURN) > 1 THEN DO:
         
             ASSIGN T-ClaimItem.Pin:SCREEN-VALUE  IN BROWSE Item-Brw = ENTRY(1,LC_RETURN)
                    T-ClaimItem.NAME:SCREEN-VALUE IN BROWSE Item-Brw  = ENTRY(2,LC_RETURN)
                    T-ClaimItem.Pin = INT(T-ClaimItem.Pin:SCREEN-VALUE)
                    T-ClaimItem.NAME = T-ClaimItem.NAME:SCREEN-VALUE .
             LEAVE.
         END.
      END.          
    END.
  
END.
ELSE DO :
  RUN help\Expert.w (no, PRODUCT.Br_Code, INPUT-OUTPUT LC_RETURN).
  IF LC_RETURN <> "" THEN DO:

     ASSIGN T-ClaimItem.Pin:SCREEN-VALUE  IN BROWSE Item-Brw = ENTRY(1,LC_RETURN)
            T-ClaimItem.NAME:SCREEN-VALUE IN BROWSE Item-Brw  = ENTRY(2,LC_RETURN)
            T-ClaimItem.Pin = INT(T-ClaimItem.Pin:SCREEN-VALUE)
            T-ClaimItem.NAME = T-ClaimItem.NAME:SCREEN-VALUE .
  END.
  
END.
  RUN PinLeave.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PinLeave Main-Frame 
PROCEDURE PinLeave :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
IF NOT AVAIL T-ClaimItem THEN RETURN "Error".
IF LC_CoverClass    = "" OR LC_ClaimantType  = "" OR Li_claimantNo  = 0  THEN RETURN "Error".

IF T-ClaimItem.Pin:SCREEN-VALUE IN BROWSE Item-Brw  <> "0" AND T-ClaimItem.Pin:SCREEN-VALUE IN BROWSE Item-Brw  <> "" THEN DO:
      FIND BT-ClaimItem WHERE BT-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                          AND BT-ClaimItem.CoverClass   = T-ClaimItem.CoverClass
                          AND Bt-ClaimItem.ITEM         = T-ClaimItem.ITEM
                          AND BT-ClaimItem.ClaimantType = T-ClaimItem.ClaimantType
                          AND Bt-ClaimItem.ClaimantNo   = T-ClaimItem.ClaimantNo
                          AND Bt-ClaimItem.Pin          = INT(T-ClaimItem.Pin:SCREEN-VALUE IN BROWSE Item-Brw)
                          AND Bt-ClaimItem.Sequence     <> T-ClaimItem.Sequence  NO-LOCK NO-ERROR.
      IF AVAIL Bt-ClaimItem THEN DO:
          MESSAGE "Record already exists!" 
              VIEW-AS ALERT-BOX ERROR.
          ASSIGN T-ClaimItem.Pin  = 0
                 T-ClaimItem.Pin:SCREEN-VALUE IN BROWSE Item-Brw  = "0".
          RETURN "Error".
      END.
      FIND Persons WHERE Persons.Pin = int(T-ClaimItem.Pin:SCREEN-VALUE IN BROWSE Item-Brw) NO-LOCK NO-ERROR.
      IF NOT AVAIL Persons THEN  DO:
          APPLY "Help" TO T-ClaimItem.Pin IN BROWSE Item-Brw.
          RETURN "" . /*NO-APPLY. */
      END.
      ELSE DO:
        IF LOOKUP(GC_Codir,"NGI") > 0 THEN DO:
            FIND Supplier WHERE Supplier.PIN = INT(T-ClaimItem.PIN:SCREEN-VALUE IN BROWSE Item-Brw) NO-LOCK NO-ERROR.
            IF AVAIL Supplier THEN DO:
                IF Supplier.TYPE = "G" AND LC_ClaimantType = "V" AND Li_ClaimantNo = 1 AND Supplier.Agency THEN DO:
                    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClaimSerNo
                                      AND ClmDetails.ClaimantType = LC_ClaimantType 
                                      AND ClmDetails.ClaimantNo   = Li_ClaimantNo NO-LOCK NO-ERROR.
                    IF AVAIL ClmDetails AND ClmDetails.DriverAge < Li_DrvAge THEN DO:
                        MESSAGE "Driver is less than 25 years old!" SKIP
                                "You are recommended to cancel agency repair condition"
                            VIEW-AS ALERT-BOX WARNING.
                    END.
                END.
        END.
        END.

        IF LOOKUP(T-ClaimItem.ITEM,LC_Xpert) > 0  THEN DO:
            FIND Expert WHERE Expert.Pin = int(T-ClaimItem.Pin:SCREEN-VALUE IN BROWSE Item-Brw) NO-LOCK NO-ERROR.
            IF NOT AVAIL Expert  THEN DO:
                MESSAGE "You didnt choose an Expert Pin  !" 
                    VIEW-AS ALERT-BOX INFORMATION.
            END.
        END.
        ASSIGN T-ClaimItem.Pin  = INT(T-ClaimItem.Pin:SCREEN-VALUE IN BROWSE Item-Brw)
               T-ClaimItem.NAME = Persons.FirstName + " "+ Persons.Father  + " " + Persons.Family
               T-ClaimItem.NAME:SCREEN-VALUE IN BROWSE Item-Brw = T-ClaimItem.NAME.
        IF LOOKUP(T-ClaimItem.ITEM,"Ded,SpDed") > 0  AND T-ClaimItem.Pin <> Polcom.Pin THEN DO:
            MESSAGE "Deductible Pin can only be the Main Insured of the policy!"
                VIEW-AS ALERT-BOX ERROR.
            ASSIGN T-ClaimItem.Pin = Polcom.Pin
                   T-ClaimItem.Pin:SCREEN-VALUE IN BROWSE Item-Brw   = STRING(Polcom.Pin)
                   T-ClaimItem.NAME:SCREEN-VALUE IN BROWSE Item-Brw  = LC_InsName.
        END.
      END.
      
END.
ELSE DO :
    ASSIGN  T-ClaimItem.pin  =  0
            T-ClaimItem.NAME:SCREEN-VALUE IN BROWSE Item-Brw  = ""  
            T-ClaimItem.NAME                                  = "".

END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrepareRepairOrder Main-Frame 
PROCEDURE PrepareRepairOrder :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER BClaimDet     FOR ClaimDet.
DEF BUFFER PClaimDet     FOR ClaimDet.
DEF BUFFER BClaimItemTrn FOR ClaimItemTrn.

DEF VAR LC_List   AS CHAR NO-UNDO.
DEF VAR Li_TrnSeq AS INT  NO-UNDO.
DEF VAR Li_Seq    AS INT  NO-UNDO.

DO WITH FRAME Main-Frame:

    FIND FIRST BClaimDet WHERE BClaimDet.ClaimSerNo = PI_ClaimSerNo
                           AND BClaimDet.RecType    = "1" NO-LOCK NO-ERROR.
    IF NOT AVAIL BClaimDet THEN RETURN "Error".
    IF BClaimDet.ClaimSeq = 1 THEN DO:
        FOR EACH ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClaimSerNo
                              AND ClmDetails.ClaimantType = "V" NO-LOCK:
            FIND FIRST ClaimItemTrn WHERE ClaimItemTrn.ClaimSerNo   = ClmDetails.ClaimSerNo
                                      AND ClaimItemTrn.ClaimantType = ClmDetails.ClaimantType 
                                      AND ClaimItemTrn.ClaimantNo   = ClmDetails.ClaimantNo NO-LOCK NO-ERROR.
            IF AVAIL ClaimItemTrn THEN
                ASSIGN LC_List = LC_List + "," + STRING(ClmDetails.ClaimantNo).
        END.
        ASSIGN LC_List = SUBSTR(LC_List,2).
    END.
    ELSE DO: /*Seq <> 1*/
        FIND FIRST PClaimDet   WHERE PClaimDet.ClaimSerNo     = PI_ClaimSerNo
                                 AND PClaimDet.RecType        = "1" 
                                 AND PClaimDet.ClaimSeq       < BClaimDet.ClaimSeq NO-LOCK NO-ERROR.
        IF NOT AVAIL PClaimDet THEN RETURN "Error".

        DO i = 1 TO 2 :
            IF i = 1 THEN
                ASSIGN Li_TrnSeq = BClaimDet.ClaimSeq
                       Li_Seq    = PClaimDet.ClaimSeq.
            ELSE
                ASSIGN Li_TrnSeq = PClaimDet.ClaimSeq    
                       Li_Seq    = BClaimDet.ClaimSeq. 

            FOR EACH ClmDetails   WHERE ClmDetails.ClaimSerNo     = PI_ClaimSerNo
                                    AND ClmDetails.ClaimantType   = "V" NO-LOCK,
                EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerNo   = ClmDetails.ClaimSerNo
                                    AND ClaimItemTrn.ClaimantType = ClmDetails.ClaimantType
                                    AND ClaimItemTrn.ClaimantNo   = ClmDetails.ClaimantNo
                                    AND ClaimItemTrn.ClaimSeq     = Li_TrnSeq NO-LOCK:
                    FIND BClaimItemTrn WHERE BClaimItemTrn.ClaimSerNo   = ClmDetails.ClaimSerNo
                                         AND BClaimItemTrn.ClaimantType = ClmDetails.ClaimantType
                                         AND BClaimItemTrn.ClaimantNo   = ClmDetails.ClaimantNo
                                         AND BClaimItemTrn.ClaimSeq     = Li_Seq NO-LOCK NO-ERROR.
                    IF NOT AVAIL BClaimItemTrn THEN
                        ASSIGN LC_List = (IF LOOKUP(STRING(ClmDetails.ClaimantNo),LC_List) = 0 THEN LC_List + "," + STRING(ClmDetails.ClaimantNo) ELSE LC_List).
                    ELSE DO:
                        IF BClaimItemTrn.ClaimEval <> ClaimItemTrn.ClaimEval THEN
                            ASSIGN LC_List = (IF LOOKUP(STRING(ClmDetails.ClaimantNo),LC_List) = 0 THEN LC_List + "," + STRING(ClmDetails.ClaimantNo) ELSE LC_List).
                    END.
            END.
        END.
        ASSIGN LC_List = SUBSTR(LC_List,2).
    END.
END.
RUN PrintRepairOrder("ROD",LC_List).
IF RETURN-VALUE <> "" THEN RETURN "Error".
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintRepairOrder Main-Frame 
PROCEDURE PrintRepairOrder :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAM PC_Section AS CHAR NO-UNDO.
DEF INPUT PARAM PC_List    AS CHAR NO-UNDO.
        
DEF VAR LC_TblName     AS CHAR NO-UNDO.
DEF VAR Li_Entry       AS INT  NO-UNDO.
DEF VAR LD_Amount      AS DEC  NO-UNDO EXTENT 50.
DEF VAR LC_Descr       AS CHAR NO-UNDO.
DEF VAR LC_Print       AS CHAR NO-UNDO.
DEF VAR LC_DocType     AS CHAR NO-UNDO.
DEF VAR LC_Address     AS CHAR NO-UNDO.
DEF VAR LC_Text        AS CHAR NO-UNDO.
DEF VAR LC_Report      AS CHAR NO-UNDO. 
DEF VAR LC_Filter      AS CHAR NO-UNDO.
DEF VAR LC_Name        AS CHAR NO-UNDO.

DEF VAR Li_Seq         AS INT  NO-UNDO.
DEF VAR Li_OrigPin     AS INT  NO-UNDO.
DEF VAR LD_Deduct      AS DEC  NO-UNDO.
DEF VAR Li_ClmNo       AS INT  NO-UNDO.
DEF VAR Li_OrigNo      AS INT  NO-UNDO.
DEF VAR LC_WordDoc     AS CHAR NO-UNDO.
DEF VAR LC_WordHdr     AS CHAR NO-UNDO.
DEF VAR i              AS INT  NO-UNDO.
DEF VAR LC_Type        AS CHAR NO-UNDO.
DEF VAR j              AS INT  NO-UNDO.

DEF BUFFER BClmDetails    FOR ClmDetails.
DEF BUFFER BClaimItemTrn  FOR ClaimItemTrn.
DEF BUFFER BDocDet        FOR DocDet.

ASSIGN LC_TblName = "_MCL-FRMDET"
       LC_DocType  = "REP-O".

FOR EACH DocDet WHERE DocDet.DocType = LC_DocType NO-LOCK  :
    FIND BDocdet WHERE recid(BDocdet) = RECID(Docdet) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAIL BDocdet  THEN DO:
        MESSAGE "Docdet Record is locked by another user!" SKIP(1)
                "Please try sometime later!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    DELETE DocDet.
END.

FIND FIRST ClaimDet WHERE ClaimDet.ClaimSerno = PI_ClaimSerNo
                      AND ClaimDet.RecType    = "1" NO-LOCK NO-ERROR.
IF NOT AVAIL ClaimDet THEN DO:
    MESSAGE "No Evaluation was Found!" SKIP
            "You cannot print Repair Order Report."
        VIEW-AS ALERT-BOX ERROR.
    RETURN "Error".
END.
ASSIGN Li_Seq = ClaimDet.ClaimSeq.

FIND Currency WHERE Currency.Cur_Code = Polcom.Cur_Code NO-LOCK NO-ERROR.
IF NOT AVAIL  Currency THEN RETURN "Error".

FOR EACH Codes WHERE Codes.Tbl_Name = LC_TblName
                 AND Codes.CODE BEGINS PC_Section NO-LOCK:
    
    ASSIGN LC_Descr  = Codes.Eng_Full
           Li_Entry  = Li_Entry + 1   
           LC_Print  = Codes.Frn_Short 
           LD_Amount = 0. /*cel*/
    CASE Codes.Repl_With:
        WHEN "Items" THEN DO:
            DO i = 1 TO NUM-ENTRIES(PC_List):
                ASSIGN LD_Amount = 0  .
                FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClaimSerNo
                                  AND ClmDetails.ClaimantType = "V"
                                  AND ClmDetails.ClaimantNo   = INT(ENTRY(i,PC_List)) NO-LOCK NO-ERROR.
                IF NOT AVAIL ClmDetails THEN RETURN "Error".
                IF ClmDetails.ClaimantNo = 1 THEN
                    ASSIGN LC_Type = "/OD".
                ELSE
                    ASSIGN j = j + 1
                           LC_Type = "/TP" + STRING(j,"9"). 
                                
                FIND ClaimItemTrn WHERE ClaimItemTrn.ClaimSerNo   = PI_ClaimSerNo               
                                    AND ClaimItemTrn.ClaimantType = "V"                         
                                    AND ClaimItemTrn.ClaimantNo   = ClmDetails.ClaimantNo       
                                    AND ClaimItemTrn.ClaimSeq     = Li_Seq                      
                                    AND LOOKUP(ClaimItemTrn.Item,Codes.Eng_Short) > 0 NO-LOCK NO-ERROR.
                                
                FIND DOCPRINT WHERE DOCPRINT.DocType       = LC_DocType
                                AND DOCPRINT.Pol_SerNo = PI_ClaimSerNo
                                AND DOCPRINT.Sub_SerNo = ClmDetails.ClaimantNo NO-ERROR.
                IF NOT AVAIL DOCPRINT THEN DO:
                    CREATE DOCPRINT.
                    ASSIGN DOCPRINT.DocType   = LC_DocType
                           DOCPRINT.Pol_SerNo = PI_ClaimSerNo
                           DOCPRINT.Sub_SerNo = ClmDetails.ClaimantNo
                           DOCPRINT.Product   = POLCOM.Product
                           DOCPRINT.CreatedOn = TODAY
                           DOCPRINT.DocLang   = POLCOM.Lang
                           DOCPRINT.IsPrinted = NO
                           DOCPRINT.PrintedBy = GI_UserNo
                           DOCPRINT.PrintedOn = TODAY
                           DOCPRINT.ReprintBy = 0
                           DOCPRINT.ReprintOn = ?
                           DOCPRINT.Reprints  = 0
                           DOCPRINT.WordDoc   = LC_WordDoc
                           DOCPRINT.WordHdr   = LC_WordHdr.
                END.
                 
                IF AVAIL ClaimItemTrn THEN DO:
                    
                    IF Li_OrigNo = 0 THEN ASSIGN Li_OrigNo = ClmDetails.ClaimantNo .
                    IF Li_OrigNo = ClmDetails.ClaimantNo THEN DO:
                        IF Li_OrigPin = 0 THEN ASSIGN Li_OrigPin = ClaimItemTrn.Pin. 
                        IF Li_OrigPin <> ClaimItemTrn.Pin THEN DO:
                            MESSAGE "Different PIN was found!"
                                    "You are not allowed to print Repair Order for different PIN."
                                VIEW-AS ALERT-BOX ERROR.
                            RETURN "Error".
                        END.
                    END.
                    ELSE DO:
                        ASSIGN Li_OrigNo  = ClmDetails.ClaimantNo
                               Li_OrigPin = ClaimItemTrn.Pin .
                    END.
                
                    IF Li_ClmNo <> ClmDetails.ClaimantNo THEN ASSIGN Li_ClmNo = ClmDetails.ClaimantNo.
                
                    IF ClmDetails.ClaimantNo = 1 THEN DO:
                        ASSIGN LD_Deduct = 0.
                        FOR EACH BClaimItemTrn WHERE BClaimItemTrn.ClaimSerNo   =  PI_ClaimSerNo
                                                 AND BClaimItemTrn.ClaimantType = "V"
                                                 AND BClaimItemTrn.ClaimantNo   = ClmDetails.ClaimantNo
                                                 AND BClaimItemTrn.ClaimSeq     = Li_Seq
                                                 AND LOOKUP(BClaimItemTrn.Item,LC_Deductible) > 0 NO-LOCK:
                            ASSIGN LD_Deduct = LD_Deduct + BClaimItemTrn.ClaimEval.
                        END.
                        ASSIGN LC_Text = "[  ] Please release the vehicle after collecting  " + Currency.Cur_Short + STRING(ABS(LD_Deduct),">>>,>>9.99") +
                                    " as an excess and obtaining signature of the owner or his representative on the under mentioned Satisfation Note and Letter of Subrogation." .
                    END.
                    ELSE DO:
                        ASSIGN LC_Text = "".
                    END.
                    ASSIGN LD_Amount[Li_Entry] = LD_Amount[Li_Entry] + ClaimItemTrn.ClaimEval.
                    
                    FIND Persons WHERE Persons.PIN = Li_OrigPin NO-LOCK NO-ERROR.
                    IF NOT AVAIL Persons THEN RETURN "Error".
                    ASSIGN LC_Name = {incl\fullname.i}.
                
                    FIND Address WHERE Address.Pin     = Li_OrigPin
                                   AND Address.Adr_Seq = Polcom.Adr_Seq NO-LOCK NO-ERROR.
                    IF NOT AVAIL Address THEN DO:
                        FIND LAST Address WHERE Address.Pin = Li_OrigPin NO-LOCK NO-ERROR.
                        IF AVAIL Address THEN
                            ASSIGN LC_Address = Address.Adr_Line1 + "|" + Address.Adr_Line2 + "|" + Address.Adr_Line3.
                        ELSE DO:
                            ASSIGN LC_Address = "".
                        END.
                    END.
                    ELSE
                        ASSIGN LC_Address = Address.Adr_Line1 + "|" + Address.Adr_Line2 + "|" + Address.Adr_Line3.
                END.
                ELSE DO:
                    ASSIGN LD_Amount[Li_Entry] = 0 .
                END.
                
                CREATE DOCDET.
                ASSIGN  DOCDET.DocType        = LC_DocType    
                        DOCDET.Pol_SerNo      = PI_ClaimSerNo 
                        DOCDET.Sub_SerNo      = ClmDetails.ClaimantNo
                        DOCDET.Det_Section    = "A000"
                        DOCDET.Det_Seq        = Li_Entry
                        DOCDET.Det_Type       = STRING(ClmDetails.ClaimantNo)
                        DOCDET.Det_Fld1       = STRING(Li_OrigPin) + "|" + LC_Name  
                        DocDet.Det_Fld2       = LC_Address
                        DocDet.Det_Fld3       = STRING(PI_ClaimSerNo) + "|" + Polcom.Product + "|" + Claims.Sub_Journal + TRIM(STRING(Claims.ClaimYear,"9999")) + TRIM(STRING(Claims.ClaimNo)) + "|" + STRING(Polcom.Policy_NO)
                        DocDet.Det_Fld4       = ClmDetails.Brand + "|" + ClmDetails.PlateNo + "|" + STRING(Claims.DateOccured,"99/99/9999") 
                        DocDet.Det_Fld5       = LC_Print /*Allow printing or no*/  + "|" + LC_Type
                        DocDet.Det_Fld6       = LC_Descr 
                        DocDet.Det_Fld7       = STRING(ABS(LD_Amount[Li_Entry]),">>>,>>>,>>9.99") 
                        DocDet.Det_Fld8       = Currency.Cur_Short + "|" + GC_CoName  + "|" + LC_Text.
                /*END.*/
            END.
        END.
    END CASE.
END.
DO i = 1 TO NUM-ENTRIES(PC_List) :
        FIND FIRST BDocDet WHERE BDocDet.DocType   = LC_DocType
                             AND BDocDet.Pol_SerNo = PI_ClaimSerNo
                             AND BDocDet.Sub_SerNo = INT(ENTRY(i,PC_List))
                             AND ENTRY(1,BDocDet.Det_Fld1,"|") <> "" 
                             AND ENTRY(1,BDocDet.Det_Fld1,"|") <> "0"  NO-LOCK NO-ERROR.
        IF NOT AVAIL BDocDet THEN RETURN "Error".
        
        FOR EACH DocDet WHERE DocDet.DocType   = BDocDet.DocType
                          AND DocDet.Pol_SerNo = BDocDet.Pol_SerNo
                          AND DocDet.Sub_SerNo = BDocDet.Sub_SerNo
                          AND (ENTRY(1,DocDet.Det_Fld1,"|") = "" OR ENTRY(1,DocDet.Det_Fld1,"|") = "0") :
            ASSIGN DocDet.Det_Fld1 = BDocDet.Det_Fld1 
                   DocDet.Det_Fld2 = BDocDet.Det_Fld2 .
        END.
END.
    
ASSIGN LC_Program = GetProgram("Insur\Reports\MotorClaims.prl", GL_Develop)
       LC_Report  = "RepairOrder2"
       LC_Filter  = "DocPrint.DocType = " + '"' + LC_DocType + '"' +
                    " AND DOCPrint.Pol_SerNo = " + TRIM(STRING(PI_ClaimSerNo,">>>>>>>9")) 
                 /*   " AND DOCPrint.Sub_SerNo = " + TRIM(STRING(LI_ClmNo,">>>>>>>9")) */  .

IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
    MESSAGE "Library:" LC_Program SKIP
            "Report:"  LC_Report  SKIP
            "Filter:"  LC_Filter. 
END.
   
/* Call Report Engine Here */
IF GL_NetWork THEN DO: 
    RUN util\R-Print.w (LC_Program,    /* Library Name */
                        LC_Report,     /* Report Name */
                        "Repair Order Printing...",
                        "O",           /* Override Filter */
                        LC_Filter,     /* Filter */
                          "",            /* Parameters */
                          0).            /* #Copies */
END.
RETURN "".           
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RepositionBrw Main-Frame 
PROCEDURE RepositionBrw :
/*------------------------------------------------------------------------------
  Purpose:     not needed anymore - should be deleted later.
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
 DEF VAR Rec-Id AS RECID NO-UNDO.
 FIND FIRST ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno  = Pi_ClaimSerno
                           AND ClaimItemTrn.ClaimSeq    = Li_LastEval NO-LOCK NO-ERROR.
 IF AVAIL ClaimItemTrn THEN DO:
     ASSIGN LC_Claimanttype = ClaimItemTrn.ClaimantType 
            Li_ClaimantNo   = ClaimItemTrn.ClaimantNo 
            LC_CoverClass   = ClaimItemTrn.CoverClass.
     FIND ClmDetails WHERE ClmDetails.ClaimSerno    = Pi_ClaimSerno 
                       AND ClmDetails.ClaimantType  = LC_ClaimantType 
                       AND ClmDetails.Claimantno    = Li_ClaimantNo NO-LOCK NO-ERROR.
     IF AVAIL ClmDetails THEN DO:
         
         ASSIGN Rec-Id = RECID(ClmDetails).
         IF LC_claimantType = "V" THEN
            REPOSITION veh-BRW TO RECID(Rec-Id) NO-ERROR.
         ELSE 
            REPOSITION Stp-Brw TO RECID(Rec-Id) NO-ERROR.
     END.
 END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ResetEvaluation Main-Frame 
PROCEDURE ResetEvaluation :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :

DEF BUFFER BClaimDet FOR ClaimDet.
DEF VAR LI_ClaimSeq AS INT NO-UNDO.
FIND FIRST BClaimDet WHERE BClaimDet.ClaimSerNo = PI_ClaimSerNo 
                       AND BClaimDet.RecType    = "1" NO-LOCK NO-ERROR.
IF NOT AVAIL BClaimDet THEN RETURN "Error".

MESSAGE  "Are you sure you want to reset the Evaluation?"
     VIEW-AS ALERT-BOX QUESTION BUTTON YES-NO-CANCEL
     UPDATE ll_Reset.
IF ll_Reset = ? OR NOT ll_Reset  THEN RETURN "".

ASSIGN LC_NewDedRecovery = MotorClaim.DedRecovery
       Ld_FcAmount       = 0 
       Ld_FeesEval       = 0
       Ld_RecoveryEval   = 0 
       LC_RecList        = ""
       LC_CvrList        = ""
       LC_AmtList        = "".

FOR EACH T-CoverEval :
    DELETE T-CoverEval.
END.
FOR EACH T-ClaimItem :
    DELETE T-ClaimItem.
END.
FOR EACH T-RecoveryDet :
    DELETE T-RecoveryDet.
END.
FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClaimSerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE B-CLAIMDET THEN DO:
  LI_ClaimSeq = 1.
END.
ELSE DO:
  ASSIGN LI_ClaimSeq = B-CLAIMDET.ClaimSeq + 1.
END.

Reset-Eval:
DO TRANSACTION
   ON ERROR  UNDO Reset-Eval, RETURN "ERROR"
   ON ENDKEY UNDO Reset-Eval, RETURN "ERROR"
   ON QUIT   UNDO Reset-Eval, RETURN "ERROR"
   ON STOP   UNDO Reset-Eval, RETURN "ERROR" :
    RUN SetEvalFrame.
    IF RETURN-VALUE <> "" THEN UNDO Reset-Eval , RETURN "Error".
    FOR EACH T-RecoveryDet :
        DELETE T-RecoveryDet.
    END.
    FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClaimSerno NO-LOCK BY RecoveryDet.ClaimSeq DESC:
        FIND T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno = RecoveryDet.ClaimSerno 
                             AND T-RecoveryDet.CoverClass = RecoveryDet.CoverClass 
                             AND T-RecoveryDet.Pin        = RecoveryDet.Pin NO-ERROR.
        IF NOT AVAIL T-RecoveryDet  THEN DO:
            CREATE T-RecoveryDet.
            ASSIGN T-RecoveryDet.ClaimSerno     = RecoveryDet.ClaimSerno 
                   T-RecoveryDet.CoverClass     = RecoveryDet.CoverClass
                   T-RecoveryDet.Pin            = RecoveryDet.Pin
                   T-RecoveryDet.ClaimSeq       = LI_ClaimSeq
                   T-RecoveryDet.RecovAmt       = RecoveryDet.RecovAmt
                   T-RecoveryDet.RecoveryNotes  = RecoveryDet.RecoveryNotes .
        END.
        ASSIGN T-RecoveryDet.RecovPaid = T-RecoveryDet.RecovPaid + RecoveryDet.RecovPaid.
            
    END.
    FOR EACH ST-CLAIMTRN :
        ASSIGN ST-CLAIMTRN.RecoveryEval = 0 .
       FOR EACH T-RecoveryDet WHERE T-RecoveryDet.ClaimSerno = Pi_ClaimSerno 
                                AND T-RecoveryDet.CoverClass = St-ClaimTrn.Cover NO-LOCK :
              ASSIGN ST-CLAIMTRN.RecoveryEval = ST-CLAIMTRN.RecoveryEval + T-RecoveryDet.RecovPaid.
       END.
       

    END.
    FOR EACH T-ClaimItem WHERE T-ClaimItem.Pin <> 0  : 
        FIND ClaimItem WHERE ClaimItem.ClaimSerNo     = T-ClaimItem.ClaimSerNo
                         AND ClaimItem.CoverClass     = T-ClaimItem.CoverClass
                         AND ClaimItem.ITEM           = T-ClaimItem.ITEM
                         AND ClaimItem.ClaimantType   = T-ClaimItem.ClaimantType  
                         AND ClaimItem.ClaimantNo     = T-ClaimItem.Claimantno
                         AND ClaimItem.PIN            = T-ClaimItem.PIN NO-LOCK NO-ERROR.
        IF NOT AVAIL ClaimItem THEN UNDO Reset-Eval,RETURN "Error".
        IF ClaimItem.ClaimPaid = 0 THEN ASSIGN T-ClaimItem.ClaimPaid = 0
                                               T-ClaimItem.ClaimEval = 0 .
        ELSE DO:
            ASSIGN T-ClaimItem.ClaimPaid = ClaimItem.ClaimPaid
                   T-ClaimItem.ClaimEval = ClaimItem.ClaimPaid .

            IF LOOKUP(ClaimITem.ITEM,LC_Xpert) <> 0  THEN DO:
                ASSIGN Ld_FeesEval = Ld_FeesEval + ClaimItem.ClaimPaid.
            END.
            ELSE 
                ASSIGN Ld_FcAmount = Ld_FcAmount + ClaimItem.ClaimPaid.
        END.
    END.
    FOR EACH T-RecoveryDet NO-LOCK :
        FIND LAST RecoveryDet WHERE RecoveryDet.ClaimSerno = T-RecoveryDet.ClaimSerno 
                           AND RecoveryDet.CoverClass = T-RecoveryDet.CoverClass
                           AND RecoveryDet.Pin        = T-RecoveryDet.Pin NO-LOCK NO-ERROR.
        IF NOT AVAIL RecoveryDet  THEN UNDO Reset-Eval, RETURN "error".
        IF T-RecoveryDet.RecovPaid  <> 0 THEN  DO :
            ASSIGN T-RecoveryDet.RecovAmt = T-RecoveryDet.RecovPaid
                   Ld_RecoveryEval        = Ld_RecoveryEval + T-RecoveryDet.RecovPaid.
            

        END.
        ELSE ASSIGN T-RecoveryDet.RecovAmt = 0 . 
    END.
    OUTPUT TO c:\ims\marie.txt.
    FOR EACH T-ClaimItem WHERE T-ClaimItem.Pin <> 0 :
        EXPORT DELIMITER "," T-ClaimItem.coverClass T-ClaimItem.ITEM T-ClaimItem.ClaimantType T-claimItem.ClaimantNo T-ClaimItem.ClaimEval T-ClaimItem.ClaimPaid .
    END.
    FOR EACH T-RecoveryDet NO-LOCK :
        EXPORT DELIMITER "," T-Recoverydet.RecovAmt T-RecoveryDet.RecovPaid.
    END.
    OUTPUT CLOSE.
    FOR EACH T-ClaimItem WHERE T-ClaimItem.Pin <> 0  NO-LOCK :
        IF LOOKUP(T-ClaimItem.ITEM,LC_Xpert) > 0  THEN NEXT.
        
        FIND T-CoverEval WHERE T-CoverEval.Cover = T-ClaimItem.CoverClass 
                            NO-LOCK NO-ERROR.
        IF NOT AVAIL T-CoverEval THEN DO:
            CREATE T-CoverEval.
            ASSIGN T-CoverEval.Cover = T-ClaimItem.CoverClass.
                  
        END.
        /*IF  ll_DedIsRecovery  AND lookup(T-ClaimItem.Item,LC_Deductible) > 0  THEN DO : /*deductible */ 
            ASSIGN Ld_DedRecovery = Ld_DedRecovery + T-ClaimItem.ClaimEval /*- T-ClaimItem.ClaimPaid */ .
        END.
        ELSE DO :
            ASSIGN T-CoverEval.Eval  = T-CoverEval.Eval  + T-ClaimItem.ClaimEval /*M 1*/
                   T-CoverEval.Recov = T-CoverEval.Recov + T-ClaimItem.RecovEval.
        END.*/
        ASSIGN T-CoverEval.Eval  = T-CoverEval.Eval  + T-ClaimItem.ClaimEval .
    END.

    FOR EACH St-Claimtrn NO-LOCK ,
        EACH T-CoverEval WHERE T-CoverEval.Cover = ST-ClaimTrn.Cover NO-LOCK:
        ASSIGN T-CoverEval.Recov = T-CoverEval.Recov + St-ClaimTrn.RecoveryEval.
    END.
    FOR EACH T-CoverEval  NO-LOCK ,
        EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                       AND CLAIMRI.RecType    = "1"
                       AND CLAIMRI.CoverClass = T-CoverEval.Cover NO-LOCK:
        IF T-CoverEval.Eval <  0  THEN DO:
           LI_Error = LI_Error + 1.
           MESSAGE "Your Claim Evaluation of " +  string(T-CoverEval.Eval,"->>>,>>>.99<")+  " on cover " + T-CoverEval.Cover + " is Wrong!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           UNDO reset-Eval, RETURN "Error".
        END.
        ELSE 
        IF T-CoverEval.Eval < CLAIMRI.ClaimPaid THEN DO:
           LI_Error = LI_Error + 1.
           MESSAGE "You've already Paid" CLAIMRI.ClaimPaid "on Cover" T-CoverEval.Cover SKIP
                   "Your Claim Evaluation of" T-CoverEval.Eval "is Wrong!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           UNDO Reset-Eval, RETURN "Error".
        END.
/*        IF T-CoverEval.Recov - Ld_DedRecovery  < CLAIMRI.Recovered THEN DO:
           LI_Error = LI_Error + 1.
           MESSAGE "You've already Recovered" CLAIMRI.Recovered "on Cover" T-CoverEval.Cover SKIP
                   "Your Recovery Evaluation of" T-CoverEval.Recov "is Wrong!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
        END.*/

        ASSIGN LC_CvrList  = LC_CvrList  + "," + T-CoverEval.Cover
               LC_AmtList  = LC_AmtList  + "," + TRIM(STRING(T-CoverEval.Eval,">>>>>>>>>>>9.99<"))
               LC_RecList  = LC_RecList  + "," + TRIM(STRING(T-CoverEval.Recov,">>>>>>>>>>>9.99<")) .
        
    END.
    ASSIGN LC_CvrList = SUBSTR(LC_CvrList,2)
           LC_AmtList = SUBSTR(LC_AmtList,2)
           LC_Reclist = SUBSTR(LC_RecList,2).
    RUN CreateEvaluation. 
    IF RETURN-VALUE <> "" THEN UNDO reset-eval, RETURN "Error".
END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveQuotation Main-Frame 
PROCEDURE SaveQuotation :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :

    FOR EACH T-Quotation WHERE T-Quotation.ClaimSerNo = PI_ClaimSerNo  NO-LOCK:
        FIND Quotation       WHERE Quotation.ClaimSerNo       = T-Quotation.ClaimSerno
                               AND Quotation.Pin              = T-Quotation.Pin
                               AND Quotation.VehNo            = T-Quotation.VehNo NO-ERROR.
        IF NOT AVAIL Quotation THEN DO:
            IF LOCKED Quotation THEN DO:
                MESSAGE "Quotation Record is locked by another user !" SKIP(1)
                        "Please try sometime later ."
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
        END.
        BUFFER-COPY T-Quotation TO Quotation.
    END. 

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecoveryNotes Main-Frame 
PROCEDURE SaveRecoveryNotes :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
ASSIGN T-RecoveryDet.RecoveryNotes = T-RecoveryDet.RecoveryNotes:SCREEN-VALUE IN BROWSE Recov-Brw.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetClaimRequirements Main-Frame 
PROCEDURE SetClaimRequirements :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Create AS LOG NO-UNDO.
DEF VAR LD_Claim  AS DEC NO-UNDO.
DEF VAR nCovers AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cCover AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH PRODCLMRQ WHERE PRODCLMRQ.Product = CLAIMS.Product 
                        AND PRODCLMRQ.ReqSCode = yes 
                     /* AND PRODCLMRQ.EffectiveDate <= CLAIMS.DateOccured */
                         NO-LOCK:
       LL_Create = no.
       CASE PRODCLMRQ.IncludeRef:
            WHEN "0" THEN DO:
                 IF PRODCLMRQ.ClaimLimit > 0 AND
                    CLAIMS.ClaimEval[3] >= PRODCLMRQ.ClaimLimit THEN LL_Create = yes.
             END.
            WHEN "1" THEN LL_Create = yes.
            WHEN "2" THEN DO:
                 ASSIGN LD_Claim = 0
                        nCovers = NUM-ENTRIES(PRODCLMRQ.CoversList).
                 DO i = 1 TO nCovers:
                    cCover = ENTRY(i, PRODCLMRQ.CoversList).
                    FIND CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.CLaimSerNo
                                   AND CLAIMRI.RecType = "1"
                                   AND CLAIMRI.CoverClass = cCover NO-LOCK NO-ERROR.
                    IF AVAILABLE CLAIMRI THEN DO:
                       LD_Claim = LD_Claim + CLAIMRI.ClaimEval.
                    END.
                 END.
                 IF LD_Claim > 0 THEN DO:
                    LL_Create = yes.
                    IF PRODCLMRQ.ClaimLimit > 0 THEN DO:
                       LD_Claim = ROUND(LD_Claim * LD_ToCCRate, LI_CCDec).
                       IF LD_Claim < PRODCLMRQ.ClaimLimit THEN
                          LL_Create = no.
                    END.
                 END.
             END.
       END CASE.
       IF LL_Create THEN DO:
          IF NOT CAN-FIND (CLAIMSRQ WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo
                                   AND CLAIMSRQ.ClmReqCode = PRODCLMRQ.ClmReqCode
                                   AND CLAIMSRQ.ClmReqSeq = 0 NO-LOCK) THEN DO:
             CREATE-BLOCK:
             DO TRANSACTION 
                ON ERROR  UNDO CREATE-BLOCK, LEAVE CREATE-BLOCK
                ON ENDKEY UNDO CREATE-BLOCK, LEAVE CREATE-BLOCK
                ON QUIT   UNDO CREATE-BLOCK, LEAVE CREATE-BLOCK
                ON STOP   UNDO CREATE-BLOCK, LEAVE CREATE-BLOCK:
                CREATE CLAIMSRQ.
                ASSIGN CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo
                       CLAIMSRQ.ClmReqCode = PRODCLMRQ.ClmReqCode
                       CLAIMSRQ.ClmReqSeq = 0
                       CLAIMSRQ.CreatedOn = TODAY
                       CLAIMSRQ.DateReceived = ?
                       CLAIMSRQ.FileName = ""
                       CLAIMSRQ.ReqStatus = "1"
                       CLAIMSRQ.UserNotes = ""
                       CLAIMSRQ.User_No = GI_UserNo.
             END.
          END.
       END.
       ELSE DO:
          WAIVE-BLOCK:
          DO TRANSACTION 
             ON ERROR  UNDO WAIVE-BLOCK, LEAVE WAIVE-BLOCK
             ON ENDKEY UNDO WAIVE-BLOCK, LEAVE WAIVE-BLOCK
             ON QUIT   UNDO WAIVE-BLOCK, LEAVE WAIVE-BLOCK
             ON STOP   UNDO WAIVE-BLOCK, LEAVE WAIVE-BLOCK:
             FIND CLAIMSRQ WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo
                             AND CLAIMSRQ.ClmReqCode = PRODCLMRQ.ClmReqCode
                             AND CLAIMSRQ.ClmReqSeq = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF AVAILABLE CLAIMSRQ THEN DO:
                IF CLAIMSRQ.ReqStatus = "1" THEN DO:
                   ASSIGN CLAIMSRQ.ReqStatus = "3"
                          CLAIMSRQ.UserNotes = "Waived by System on: " + STRING(TODAY,"99/99/9999") +
                                               (IF CLAIMSRQ.UserNotes = "" THEN ""
                                                   ELSE (chr(10) + CLAIMSRQ.UserNotes))
                          CLAIMSRQ.User_No = GI_UserNo.
                FIND CLAIMSRQ WHERE CLAIMSRQ.ClaimSerNo = CLAIMS.ClaimSerNo
                                AND CLAIMSRQ.ClmReqCode = PRODCLMRQ.ClmReqCode
                                AND CLAIMSRQ.ClmReqSeq = 0 NO-LOCK NO-ERROR.
                END.
             END.
          END.
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetEvalFrame Main-Frame 
PROCEDURE SetEvalFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    DEF VAR LC_Coverlist AS CHAR NO-UNDO.
    IF MotorClaim.DedRecovery <> "" THEN DO:
       ASSIGN ll_DedIsRecovery              = TRUE 
              ll_DedIsRecovery:SCREEN-VALUE = "yes" .
       IF CAN-FIND (FIRST Claimdet WHERE Claimdet.ClaimSerno = Pi_ClaimSerno 
                                     AND Claimdet.RecType    = "5" 
                                     AND Claimdet.Pin        = Polcom.Pin NO-LOCK)  THEN DO:
           ASSIGN LL_DedIsRecovery:SENSITIVE = FALSE.
       END.
    END.
    FOR EACH Codes WHERE Codes.Tbl_Name    = "_MOTORCLAIMS" NO-LOCK ,
        EACH ClmDetails WHERE ClmDetails.ClaimSerno = Pi_claimSerno NO-LOCK :
        IF LOOKUP(ClmDetails.ClaimantType,Codes.Eng_Short)= 0 THEN NEXT.
        IF Codes.CODE = {&Sec-Hld} THEN Lc_Hld = Codes.REPL_With.
        IF Codes.CODE = {&Sec-TFT} THEN Lc_TFT = Codes.REPL_With.
        ASSIGN LC_ItemCodes = Codes.Eng_Full
               LC_Coverlist = Codes.REPL_With .
        DO I = 1 TO NUM-ENTRIES(LC_CoverList):
            DO J = 1 TO NUM-ENTRIES(LC_ItemCodes) :
                FIND T-ItemDesc  WHERE T-ItemDesc.T-ItmCode = ENTRY(J,LC_ItemCodes) NO-LOCK NO-ERROR.
                IF LOOKUP( ENTRY(J,LC_ItemCodes),LC_Deductible) > 0 THEN DO:
                    IF ClmDetails.ClaimantType   <> "V" OR ClmDetails.ClaimantNo <> 1 THEN NEXT.
                    IF LOOKUP(GC_Codir,"NGI") > 0 AND ClmDetails.ClaimantType = "V" AND ClmDetails.ClaimantNo = 1 THEN DO: /*cel*/
                        IF ClmDetails.Liability = 0 THEN do:
                            ASSIGN LL_DedIsRecovery:SENSITIVE = FALSE.
                            NEXT.
                        END.
                    END. /*end cel*/
                    
                END.


                IF ClmDetails.ClaimantType = "V" AND ClmDetails.ClaimantNo <> 1 
                    AND ClmDetails.WhereInsured  = Gi_CoPin THEN NEXT. /*no eval will be created if vehicule is
                    insured in same company as policy holder */
                IF AVAIL Smamvi  THEN DO:
                    CASE Smamvi.CoverType:
                        WHEN "C" OR WHEN "A" THEN DO:
                            LC_Work = {&Sec-OD} + "," + {&Sec-FIR} + "," + {&Sec-TFT} + "," + {&Sec-Hld} + "," +  {&Sec-MVH} .
                            IF (ClmDetails.ClaimantType   <> "V" OR ClmDetails.ClaimantNo <> 1) AND lookup(Codes.Code,LC_Work) > 0 
                                THEN NEXT.
                            IF ClmDetails.ClaimantType   = "V" AND ClmDetails.ClaimantNo = 1 AND Codes.CODE = {&Sec-TPl}
                                THEN NEXT.
                        END.
                        WHEN "T" THEN DO:
                            IF ClmDetails.ClaimantType = "V" AND ClmDetails.ClaimantNo  = 1 THEN NEXT.
                        END.
                        WHEN "B" THEN DO:
                            IF ClmDetails.ClaimantType = "V" THEN NEXT.
                        END.
                    END CASE.
                END.
                IF ClmDetails.ClaimantType = "T" THEN DO :
                    IF ClmDetails.IsPassenger AND Codes.CODE = {&Sec-BI} THEN NEXT.
                    IF NOT ClmDetails.IsPassenger AND Codes.CODE = {&Sec-PSG} THEN NEXT.
                END.     
                IF Codes.CODE = {&Item-SpDed} AND NOT ll_CanAddSpDeduct THEN NEXT.

                FIND ClaimRi WHERE ClaimRi.ClaimSerno = Pi_ClaimSerno 
                               AND ClaimRi.RecType    = "1"
                               AND ClaimRi.CoverClass = TRIM( ENTRY(i,LC_CoverList) ) NO-LOCK NO-ERROR.
                IF NOT AVAIL ClaimRi  THEN NEXT.
                IF  ENTRY(J,LC_ItemCodes) = "TL" THEN DO :
                    FIND FIRST ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno = Pi_claimSerno 
                                              AND ClaimItemTrn.ClaimantType = ClmDetails.ClaimantType                             
                                              AND ClaimItemTrn.ClaimantNo   = ClmDetails.ClaimantNo 
                                              AND ClaimItemTrn.ITEM         = "TL" NO-LOCK NO-ERROR.
                    IF NOT AVAIL ClaimItemTrn THEN NEXT.

                END.
                Li_count = Li_Count + 1 .
                CREATE T-ClaimItem.
                ASSIGN T-ClaimItem.ClaimSerno   = Pi_claimSerno                                        
                       T-ClaimItem.CoverClass   = ENTRY(i,LC_CoverList)                                       
                       T-ClaimItem.ITEM         = ENTRY(J,LC_ItemCodes)
                       T-ClaimItem.ClaimantType = ClmDetails.ClaimantType                             
                       T-ClaimItem.ClaimantNo   = ClmDetails.ClaimantNo     
                       T-ClaimItem.Pin          = 0
                       T-ClaimItem.Status_Code  = 0 
                       T-ClaimItem.ItemDesc     = (IF AVAIL T-ItemDesc  THEN  T-ItemDesc.T-ItmDesc ELSE "")  
                       T-ClaimItem.Order        = T-ItemDesc.T-Order 
                       T-ClaimItem.Sequence     = Li_Count
                       Li_Order                 = T-ClaimItem.Order 
                       T-ClaimItem.CanDupl      = T-ItemDesc.T-CanDupl.   
                IF AVAIL B-Claimdet THEN DO :
                    FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno   = Pi_ClaimSerno
                                            AND ClaimItemTrn.CoverClass   = T-ClaimItem.CoverClass
                                            AND ClaimItemTrn.ITEM         = T-ClaimItem.ITEM 
                                            AND ClaimItemTrn.ClaimantType = T-ClaimItem.ClaimantType 
                                            AND ClaimItemTrn.ClaimantNo   = T-ClaimItem.ClaimantNo   
                                            AND ClaimItemTrn.ClaimSeq     = Li_LastEval  :
                        FIND Persons WHERE Persons.Pin = ClaimItemTrn.Pin NO-LOCK NO-ERROR.     
                        IF NOT AVAIL Persons THEN RETURN "Error".                         
                        FIND ClaimItem WHERE ClaimItem.ClaimSerno   = Pi_ClaimSerno            
                                         AND ClaimItem.CoverClass   = T-ClaimItem.CoverClass     
                                         AND ClaimItem.ITEM         = T-ClaimItem.ITEM           
                                         AND ClaimItem.ClaimantType = T-ClaimItem.ClaimantType   
                                         AND ClaimItem.ClaimantNo   = T-ClaimItem.ClaimantNo 
                                         AND ClaimItem.Pin          = ClaimItemTrn.Pin NO-LOCK NO-ERROR.
                        IF NOT AVAIL ClaimItem  THEN do:
                            RETURN "Error".
                        END. 
                        IF T-ClaimItem.Pin = 0 THEN DO :
                            BUFFER-COPY ClaimItemTrn TO T-ClaimItem.
                            ASSIGN T-ClaimItem.NAME         = Persons.FirstName + " "  + Persons.Father + " " + Persons.Family.
                        END.
                        ELSE DO :
                            CREATE T-ClaimItem.
                            BUFFER-COPY ClaimItemTrn TO T-ClaimItem .
                            ASSIGN T-ClaimItem.Order      = Li_Order 
                                   T-ClaimItem.ItemDesc   = (IF AVAIL T-ItemDesc  THEN  T-ItemDesc.T-ItmDesc ELSE "")
                                   Li_count               = Li_Count + 1 
                                   T-ClaimItem.Sequence   = li_count
                                   T-ClaimItem.NAME       = Persons.FirstName + " "  + Persons.Father + " " + Persons.Family
                                   T-ClaimItem.CanDupl      = T-ItemDesc.T-CanDupl.   

                        END.
                        ASSIGN T-ClaimItem.QPin         = ClaimItem.QPin
                               T-ClaimItem.Date-In      = ClaimItem.DATE-IN
                               T-ClaimItem.Date-Out     = ClaimItem.DATE-OUT
                               T-ClaimItem.Details      = ClaimItem.Details
                               T-ClaimItem.Address      = ClaimItem.Address
                               T-ClaimItem.Medical_Act  = ClaimItem.Medical_Act
                               T-ClaimItem.PhysicianPin = ClaimItem.PhysicianPin
                               T-ClaimItem.ClaimPaid    = ClaimItem.ClaimPaid
                               T-ClaimItem.T-Os         = T-ClaimItem.ClaimEval - T-ClaimItem.ClaimPaid .
                        /*IF MotorClaim.DedRecovery <> "" AND INDEX(MotorClaim.DedRecovery,T-ClaimItem.CoverClass) > 0 THEN DO:
                            DO K = 1 TO NUM-ENTRIES(MotorClaim.DedRecovery,"|") :
                                ASSIGN LC_DedRec = ENTRY(K,MotorClaim.DedRecovery,"|").
                                IF LOOKUP(T-ClaimItem.CoverClass,LC_DedRec) = 0 THEN NEXT.
                                IF T-ClaimItem.ITEM <> Entry(2,LC_DedRec) 
                                     OR T-ClaimItem.ClaimantType <> ENTRY(3,LC_DedRec)
                                     OR T-ClaimItem.Claimantno <> INT(ENTRY(4,LC_DedRec))
                                     OR T-ClaimItem.Pin <> int(Entry(5,Lc_DedRec)) THEN NEXT.
                                ASSIGN T-ClaimItem.RecovEval = T-ClaimItem.RecovEval - DEC(ENTRY(6,LC_DedRec)).
                            END.
                        END. not anymore , recovery is no longer allowed on item level*/
                    END.
                END. /*if avail B-ClaimDet*/
                ELSE DO :
                    
                    IF AVAIL Smamvi THEN DO:
                        IF LOOKUP(Smamvi.CoverType,"C,A") > 0  AND T-ClaimItem.ITEM = {&Item-Ded}  /*vehicule 1 */ THEN DO: 
                            CASE Codes.CODE :
                                WHEN {&Sec-FIR} THEN DO:
                                    ASSIGN T-ClaimItem.ClaimEval =  -1 * Smamvi.FireDed * Smamvi.MarketValue / 100 .
                                END.
                                WHEN {&Sec-MVH} THEN DO:
                                    ASSIGN T-ClaimItem.ClaimEval =  -1 * Smamvi.NHDeduct .
                                END. 
                                WHEN {&Sec-TFT} THEN DO:
                                  IF NOT CAN-FIND (FIRST BT-Claimitem WHERE Bt-ClaimItem.ClaimSerno = Pi_ClaimSerno
                                                             AND lookup(Bt-ClaimItem.coverclass,Lc_Hld) > 0 AND Bt-ClaimItem.ITEM = {&ITem-Ded} ) THEN
                                        ASSIGN T-ClaimItem.ClaimEval = -1 * Smamvi.THFDed * Smamvi.MarketValue / 100 .
                                END.
                                WHEN {&Sec-OD} THEN DO:
                                    ASSIGN T-ClaimItem.ClaimEval = (IF Smamvi.CoverType = "C" THEN (-1 * Smamvi.DeductAmt) ELSE (-1 * Smamvi.OdDeduct)).
                                END.
                                WHEN {&Sec-HLD} THEN DO:
                                    IF NOT CAN-FIND (FIRST BT-Claimitem WHERE Bt-ClaimItem.ClaimSerno = Pi_ClaimSerno
                                                              AND lookup(Bt-ClaimItem.coverclass,Lc_TFT) > 0 AND Bt-ClaimItem.ITEM = {&Item-Ded}) THEN
                                    ASSIGN T-ClaimItem.ClaimEval = -1 * Smamvi.THFDed * Smamvi.MarketValue / 100 .
    
                                END.
                            END CASE.
                            IF T-ClaimItem.ClaimEval < 0 THEN 
                                ASSIGN T-ClaimItem.Pin  = Polcom.Pin 
                                       T-ClaimItem.NAME = Polcom.PolicyName.
                        END.
                    END. /*if avail smamvi*/
                END.
            END.
        END.
    END. 
   /* IF LI_LASTEVAL <> 0  THEN DO:
        FOR EACH CLAIMITEMTRN WHERE CLAIMITEMTRN.CLAIMSERNO = PI_CLAIMSERNO 
                                AND CLAIMITEMTRN.CLAIMANTTYPE = "V" NO-LOCK :
            IF CLAIMITEMTRN.ITEM <> "TL" THEN NEXT.
            CREATE T-ClaimItem.
            BUFFER-COPY ClaimItemTrn TO T-ClaimItem .
            ASSIGN T-ClaimItem.Order      = Li_Order 
                   T-ClaimItem.ItemDesc   = (IF AVAIL T-ItemDesc  THEN  T-ItemDesc.T-ItmDesc ELSE "")
                   Li_count               = Li_Count + 1 
                   T-ClaimItem.Sequence   = li_count
                   T-ClaimItem.NAME       = Persons.FirstName + " "  + Persons.Father + " " + Persons.Family
                   T-ClaimItem.CanDupl      = T-ItemDesc.T-CanDupl.   

                                
    END.        */
    ASSIGN T-ClaimItem.Pin:READ-ONLY IN BROWSE Item-BRW       = NO
           T-ClaimItem.ClaimEval:READ-ONLY IN BROWSE Item-BRW = NO 
           T-ClaimItem.ClaimPaid:READ-ONLY IN BROWSE Item-Brw = YES
           T-ClaimItem.RecovEval:READ-ONLY IN BROWSE Item-BRW = YES
           T-ClaimItem.RecovEval:LABEL IN BROWSE Item-Brw = "".
    
    RUN CreateInitRecov.
    IF RETURN-VALUE <> "" THEN RETURN "Error".


END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
     
    RUN InitialVariables.
    /*RUN SetSpcFacult. not needed here , maybe after settlement */ .
    LC_RIStatus = (IF LL_NoRI THEN "2" ELSE "1"). /*LL_NoRI  is from the above procedure check if needed */
    IF Pc_Action = "View" THEN DO:
        ASSIGN Bn-Repair:SENSITIVE = (LOOKUP(GC_CoDir,"NGI") > 0 AND PI_RecType = 1 ).
        RUN ViewMode.
        RUN DispBrw.
        RETURN "".
    END.
    ELSE DO : /*add*/
        FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClaimSerNo 
                                AND B-Claimdet.RecType    = "1" NO-LOCK NO-ERROR. /*last evaluation*/
        IF AVAIL B-Claimdet  THEN Li_LastEval = B-ClaimDet.ClaimSeq .
        ELSE li_LastEval = 0 .
        CASE Pi_Rectype :
            WHEN 1 THEN DO:
                RUN SetEvalFrame .
                IF RETURN-VALUE <> "" THEN RETURN "Error".
            END.
            WHEN 2 OR WHEN 3 THEN DO:
                RUN SetXpFrame.
                IF RETURN-VALUE <> "" THEN RETURN "Error".
            END.
            WHEN 4 THEN DO:
                RUN SetStlFrame .
                IF RETURN-VALUE <> "" THEN RETURN "Error".
            END.
            WHEN 5 THEN DO:
                RUN SetFrRecovery.
                IF RETURN-VALUE <> "" THEN RETURN "Error".
            END.
        END CASE.
        
        RUN DispBrw.
        IF RETURN-VALUE <> "" THEN RETURN "Error".
        IF Pi_RecType <> 1  THEN DO:
            FIND FIRST T-PayTo NO-ERROR.
            IF NOT AVAIL T-PayTo THEN DO:
                /*MESSAGE "Nothing to change!"
                    VIEW-AS ALERT-BOX ERROR.*/
                RETURN "Error".
            END.
        END.
    END.
    OUTPUT TO c:\ims\X.txt.  FOR EACH t-claimitem: EXPORT t-claimitem. END. OUTPUT CLOSE.
END. 
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrRecovery Main-Frame 
PROCEDURE SetFrRecovery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    RUN CreateInitRecov.
    IF RETURN-VALUE <> "" THEN RETURN "Error".
    FIND FIRST bSt-ClaimTrn  NO-LOCK NO-ERROR.
    IF AVAIL bSt-ClaimTrn THEN 
        ASSIGN LC_CoverClass = bSt-ClaimTrn.Cover.
    RUN CreatePayTo.
    IF RETURN-VALUE <> "" THEN RETURN "Error".


END.
RETURN "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetSpcFacult Main-Frame 
PROCEDURE SetSpcFacult :
/*------------------------------------------------------------------------------
  Purpose:     Not needed here because it is a shared temp-table and it will be created 
           in ClaimTrn .
------------------------------------------------------------------------------*/
DEF VAR nEntries AS INT NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR cClassData AS CHAR NO-UNDO.
DEF VAR cClass AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH T-FACESS:
       DELETE T-FACESS.
   END.
   ASSIGN LL_SpcFacultative = no
          LL_NoRI = (INDEX(CLAIMS.WordIdx, "NR#") > 0).
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                     AND FACESS.CSerNo    = POLCOM.Policy_Seq * 100
                     AND FACESS.CSign     = 0 NO-LOCK:
       CREATE T-FACESS.
       BUFFER-COPY   FACESS
                TO T-FACESS
            ASSIGN T-FACESS.CededPrem = 0
                   T-FACESS.OrgCededPrem = 0
                   T-FACESS.Updated = no
                   T-FACESS.Covered = no
                   T-FACESS.XLossApplied = no
                   T-FACESS.XLossFac = no
                   T-FACESS.XLossShare = FACESS.CededPct
                   T-FACESS.RIOrder = 0.
       IF T-FACESS.CoversList <> "" AND
          T-FACESS.CoversList <> "*" THEN DO:
          ASSIGN LL_SpcFacultative = yes
                 nEntries = NUM-ENTRIES(T-FACESS.CoversList, "|").
          IF nEntries > 4 THEN DO:
             ASSIGN T-FACESS.RIOrder = INTEGER(ENTRY(5,T-FACESS.CoversList, "|")).
             /*
             DO i = 6 TO nEntries:
                ASSIGN cClassData = ENTRY(i, T-FACESS.CoversList, "|")
                       cClass = ENTRY(1, cClassData).
             END.
             */
          END.
       END.
   END.
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetStlFrame Main-Frame 
PROCEDURE SetStlFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    
    DEF VAR ld_DedVal   AS DEC NO-UNDO.
    DEF VAR ld_SpDedVal AS DEC NO-UNDO.
    DEF VAR ld_All      AS DEC NO-UNDO.

    IF NOT AVAIL B-Claimdet THEN RETURN "Error".
    FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno   = Pi_claimSerno
                            AND ClaimItemTrn.ClaimSeq     = Li_LastEval  NO-LOCK ,
        EACH T-ItemDesc    WHERE T-ItemDesc.T-ItmCode      = ClaimItemTrn.ITEM NO-LOCK :

        FIND ClaimItem WHERE ClaimItem.ClaimSerno   = Pi_ClaimSerno            
                         AND ClaimItem.CoverClass   = ClaimItemTrn.CoverClass     
                         AND ClaimItem.ITEM         = ClaimItemTrn.ITEM           
                         AND ClaimItem.ClaimantType = ClaimItemTrn.ClaimantType   
                         AND ClaimItem.ClaimantNo   = ClaimItemTrn.ClaimantNo 
                         AND ClaimItem.Pin          = ClaimItemTrn.Pin NO-LOCK NO-ERROR.
        IF NOT AVAIL ClaimItem  THEN RETURN "Error".
        IF LOOKUP(ClaimItemTrn.ITEM,LC_Xpert) > 0 THEN NEXT.
        LC_Work = {&Item-Ded} + "," + {&Item-SpDed}.
        IF MotorClaim.DedRecovery <> "" THEN    
            IF LOOKUP(ClaimItemTrn.ITEM,LC_Work) > 0 THEN NEXT.
        FIND Persons WHERE Persons.Pin = ClaimItemTrn.Pin NO-LOCK NO-ERROR.
        IF NOT AVAIL Persons  THEN RETURN "Error" . 
        CREATE T-ClaimItem.
        ASSIGN T-ClaimItem.ClaimSerno   = Pi_claimSerno                                        
               T-ClaimItem.CoverClass   = ClaimItemTrn.CoverClass                                       
               T-ClaimItem.ITEM         = ClaimItemTrn.ITEM
               T-ClaimItem.ClaimantType = ClaimItemTrn.ClaimantType                             
               T-ClaimItem.ClaimantNo   = ClaimItemTrn.ClaimantNo                                           
               T-ClaimItem.Pin          = ClaimItemTrn.Pin                            
               T-ClaimItem.ClaimEval    = ClaimItemTrn.ClaimEval   
               T-ClaimItem.RecovEval    = 0 /*ALWAYS 0 : THIS FIELD IS USED AS DEDUCTIBLE IN CASE OF SETTLEMENT*/
               T-ClaimItem.RecovPaid    = ClaimItem.RecovPaid
               T-ClaimItem.ItemDesc     = T-ItemDesc.T-ItmDesc 
               T-ClaimItem.NAME         = Persons.FirstName + " "  + Persons.Father + " " + Persons.Family
               T-ClaimItem.T-Os         = T-ClaimItem.ClaimEval - ClaimItem.ClaimPaid
               T-ClaimItem.ClaimPaid    = 0 /*T-ClaimItem.ClaimEval - ClaimItem.ClaimPaid   */
               T-ClaimItem.Date-In      = ClaimItem.DATE-IN
               T-ClaimItem.Date-Out     = ClaimItem.DATE-OUT
               T-ClaimItem.Details      = ClaimItem.Details
               T-ClaimItem.Address      = ClaimItem.Address
               T-ClaimItem.Medical_Act  = ClaimItem.Medical_Act
               T-ClaimItem.PhysicianPin = ClaimItem.PhysicianPin
               T-ClaimItem.Order        = T-ItemDesc.T-Order  
               T-ClaimItem.CanDupl      = NO.
        
        IF T-ClaimItem.Pin = Polcom.Pin  THEN DO:
            IF T-ClaimItem.ITEM = {&Item-Ded} THEN 
                Ld_DedVal = Ld_DedVal + T-ClaimItem.ClaimEval.
            IF T-ClaimItem.ITEM = {&Item-SpDed} THEN
                Ld_SpDedVal = Ld_SpDedVal + T-ClaimItem.ClaimEval.
        END.
        IF T-ClaimItem.T-Os = 0  THEN DELETE T-ClaimItem.
    END.
    IF ld_DedVal + Ld_SpDedVal = 0   THEN DO:
        FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno = Pi_ClaimSerno 
                               AND lookup(T-ClaimItem.ITEM,LC_Deductible) > 0 :
            DELETE T-ClaimItem.
        END.
    END.
    ASSIGN Ld_TotalDed = ld_DedVal + Ld_SpDedVal. /*
    IF ld_DedVal + Ld_SpDedVal < 0 THEN DO:
        FIND T-ClaimItem WHERE T-ClaimItem.ClaimSerno = Pi_ClaimSerno 
                           AND T-ClaimItem.ITEM       = {&Item-SpDed}  NO-ERROR.
        IF AVAIL T-ClaimItem  THEN DO:
            FIND Bt-ClaimItem WHERE Bt-ClaimItem.ClaimSerno = Pi_ClaimSerno 
                                AND Bt-ClaimItem.ITEM  = {&Item-Ded} NO-LOCK NO-ERROR.
            IF AVAIL Bt-ClaimItem  THEN DO:
                ASSIGN Bt-ClaimItem.ClaimEval = Bt-ClaimITem.ClaimEval + T-ClaimItem.ClaimEval
                       Bt-ClaimItem.T-Os      = Bt-ClaimItem.T-Os + T-ClaimItem.T-OS 
                       Ld_TotalDed            = Bt-ClaimItem.T-OS.
                DELETE T-ClaimItem.
            END.
        END.

    END. dont remember y this code */
    
    IF CAN-FIND (FIRST T-ClaimItem WHERE T-ClaimItem.ITEM = {&Item-Ded} NO-LOCK)  THEN
        ASSIGN T-ClaimItem.RecovEval:READ-ONLY IN BROWSE DetItem-BRW = FALSE.
    ELSE 
        ASSIGN T-ClaimItem.RecovEval:READ-ONLY IN BROWSE DetItem-BRW = TRUE.

    RUN CreateInitRecov.
    IF RETURN-VALUE <> "" THEN RETURN "Error".
    RUN CreatePayTo. 
    IF RETURN-VALUE <> "" THEN RETURN "Error".
    FOR EACH T-PayTo WHERE T-PayTo.ClaimEval = 0 :
        DELETE T-PayTo.
    END.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetXpFrame Main-Frame 
PROCEDURE SetXpFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Item AS CHAR NO-UNDO.
LC_Item = (IF Pi_Rectype = 2 THEN {&Item-XP} ELSE {&Item-Leg}).
FOR EACH  St-ClaimTrn:
    ASSIGN St-ClaimTrn.RecoveryEval = 0 . /*used as xpert fees*/
END. 
   
DO WITH FRAME Main-Frame :
    FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno   = Pi_claimSerno
                            AND ClaimItemTrn.ITEM         = LC_Item
                            AND ClaimItemTrn.ClaimSeq     = Li_LastEval NO-LOCK ,
        EACH T-ItemDesc    WHERE T-ItemDesc.T-ItmCode     = ClaimItemTrn.ITEM NO-LOCK :

        FIND ClaimItem WHERE ClaimItem.ClaimSerno   = Pi_ClaimSerno            
                         AND ClaimItem.CoverClass   = ClaimItemTrn.CoverClass     
                         AND ClaimItem.ITEM         = ClaimItemTrn.ITEM           
                         AND ClaimItem.ClaimantType = ClaimItemTrn.ClaimantType   
                         AND ClaimItem.ClaimantNo   = ClaimItemTrn.ClaimantNo 
                         AND ClaimItem.Pin          = ClaimItemTrn.Pin NO-LOCK NO-ERROR.
        IF NOT AVAIL ClaimItem  THEN RETURN "Error".
        FIND Persons WHERE Persons.Pin = ClaimItemTrn.Pin NO-LOCK NO-ERROR.
        IF NOT AVAIL Persons  THEN RETURN "Error" . 
        CREATE T-ClaimItem.
        ASSIGN T-ClaimItem.ClaimSerno   = Pi_claimSerno                                        
               T-ClaimItem.CoverClass   = ClaimItemTrn.CoverClass                                       
               T-ClaimItem.ITEM         = ClaimItemTrn.ITEM
               T-ClaimItem.ClaimantType = ClaimItemTrn.ClaimantType                             
               T-ClaimItem.ClaimantNo   = ClaimItemTrn.ClaimantNo                                           
               T-ClaimItem.Pin          = ClaimItemTrn.Pin                            
               T-ClaimItem.ClaimEval    = ClaimItemTrn.ClaimEval  /*used for xp eval */
               T-ClaimItem.ItemDesc     = T-ItemDesc.T-ItmDesc 
               T-ClaimItem.NAME         = Persons.FirstName + " "  + Persons.Father + " " + Persons.Family
               T-ClaimItem.T-Os         = T-ClaimItem.ClaimEval - ClaimItem.ClaimPaid
               T-ClaimItem.ClaimPaid    = 0 /*T-ClaimItem.ClaimEval - ClaimItem.ClaimPaid    /*used for xp paid*/ */
               T-ClaimItem.Date-In      = ClaimItem.DATE-IN
               T-ClaimItem.Date-Out     = ClaimItem.DATE-OUT
               T-ClaimItem.Details      = ClaimItem.Details
               T-ClaimItem.Address      = ClaimItem.Address
               T-ClaimItem.Medical_Act  = ClaimItem.Medical_Act
               T-ClaimItem.PhysicianPin = ClaimItem.PhysicianPin
               T-ClaimItem.Order        = T-ItemDesc.T-Order  
               T-ClaimItem.CanDupl      = NO.

        IF T-ClaimItem.T-Os = 0  THEN DELETE T-ClaimItem.
    END.
    RUN CreatePayTo.
    IF RETURN-VALUE <> "" THEN RETURN "Error".


END.
RETURN "" .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ShowItemDetails Main-Frame 
PROCEDURE ShowItemDetails :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    IF AVAIL T-ClaimItem   THEN DO:
        ASSIGN LC_Program = GetProgram("Insur\Claims\MotorClaims\ItemDetails.w", GL_Develop).
        RUN VALUE(LC_Program)(T-ClaimItem.Sequence,T-ClaimItem.Item,Pc_Action).
    END.
    ELSE
        MESSAGE "Please select a Record !"
            VIEW-AS ALERT-BOX ERROR.


END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UnlockClaimRecord Main-Frame 
PROCEDURE UnlockClaimRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
  FIND CURRENT CLAIMS NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CLAIMS THEN DO:
     MESSAGE "Could Not FInd Claim Record!" SKIP
        VIEW-AS ALERT-BOX INFORMATION.
     RETURN "ERROR".
  END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateDeductTotal Main-Frame 
PROCEDURE UpdateDeductTotal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    DEF VAR ld_Deduct    AS DEC NO-UNDO.
    DEF VAR Ld_StlPinAmt   AS DEC NO-UNDO.
    DEF VAR Ld_ClaimTrnAmt AS DEC NO-UNDO.
    DEF VAR Ld_StlAmt      AS DEC NO-UNDO.
CASE Pi_RecType :
    WHEN 4 THEN DO:
        ASSIGN T-ClaimItem.RecovEval     = DEC(T-ClaimItem.RecovEval:SCREEN-VALUE IN BROWSE DetItem-Brw).
        IF LOOKUP(T-ClaimItem.ITEM,LC_Deductible) > 0 AND T-ClaimItem.RecovEval <> 0 THEN DO:
                    ASSIGN T-ClaimItem.RecovEval = 0 
                           T-ClaimItem.RecovEval:SCREEN-VALUE IN BROWSE DetItem-Brw = "".
                    RETURN "".
        END.       
        ASSIGN LC_CoverClass = T-ClaimItem.CoverClass.
        FIND St-ClaimTrn WHERE St-ClaimTrn.Cover = LC_CoverClass NO-LOCK NO-ERROR.
        IF NOT AVAIL ST-ClaimTrn  THEN RETURN "Claim Transaction not available".

        FOR EACH B-ClaimItem NO-LOCK :
            ASSIGN Ld_Deduct = ld_Deduct + B-ClaimItem.RecovEval.
        END.
        IF  ABS(ld_TotalDed) < Ld_Deduct THEN DO:                
            MESSAGE "Error :Deductible Amount exceeded " Ld_TotalDed
                VIEW-AS ALERT-BOX ERROR.
            ASSIGN T-ClaimItem.RecovEval = 0 
                   T-ClaimItem.RecovEval:SCREEN-VALUE IN BROWSE DetItem-Brw = "".
            RETURN "Error".
        END.
        FOR EACH B-ClaimItem WHERE B-ClaimItem.Pin = Li_PayToPin NO-LOCK :
            IF LOOKUP(B-CLAIMITEM.ITEM,LC_DEDUCTIBLE) > 0 THEN NEXT.
            ASSIGN Ld_StlPinAmt    = Ld_StlPinAmt + B-ClaimItem.ClaimPaid - B-ClaimItem.RecovEval.
                   
        END.

        FOR EACH B-ClaimItem WHERE B-ClaimItem.CoverClass = LC_CoverClass NO-LOCK:
            IF LOOKUP(B-ClaimItem.ITEM,LC_Work) > 0  THEN NEXT.
                ASSIGN Ld_StlAmt = Ld_StlAmt + B-ClaimItem.ClaimPaid - B-ClaimItem.RecovEval .
        END.
        ASSIGN St-ClaimTrn.ClaimAmt = lD_STLAMT 
               T-PayTo.ClaimPaid    = Ld_StlPinAmt 
               Ld_TotStlAmt         = 0 
               T-ClaimItem.Deduct   = T-ClaimItem.RecovEval .
        FOR EACH BT-ClaimItem  NO-LOCK :
            IF LOOKUP(Bt-ClaimItem.ITEM,LC_Deductible) > 0 THEN NEXT.
            Ld_TotStlAmt = Ld_TotStlAmt + Bt-ClaimItem.ClaimPaid - bT-ClaimItem.RecovEval.
        END.
        DISP Ld_TotStlAmt.
        Pay-Brw:REFRESH().


    END.
END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateItemStatus Main-Frame 
PROCEDURE UpdateItemStatus :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    DEF VAR LI_ClmOs   AS INT NO-UNDO.
    DEF VAR li_RecovOs AS INT NO-UNDO.
    DEF VAR Li_FeesOs  AS INT NO-UNDO.
    DEF VAR Ld_FEval AS DEC NO-UNDO.
    DEF VAR ld_FeesPaid AS DEC NO-UNDO.
    DEF BUFFER BClaimItem FOR ClaimItem.
    FOR EACH ClaimItem WHERE ClaimItem.ClaimSerno = Pi_ClaimSerno NO-LOCK  :
        ASSIGN LI_ClmOs    = 0 
               LI_RecovOs  = 0  
               Li_FeesOS   = 0 .
        FOR EACH ClaimRi WHERE ClaimRi.ClaimSerno = Pi_ClaimSerno
                           AND ClaimRi.CoverClass = ClaimItem.CoverClass NO-LOCK :
            ASSIGN Li_ClmOs    = (IF (ClaimRi.ClaimEval  <> ClaimRi.ClaimPaid)  THEN 0 ELSE 1 )
                   Li_FeesOS   = (IF (ClaimRi.FeesEval   <> ClaimRi.FeesPaid )  THEN 0 ELSE 2 )
                   Li_RecovOs  = (IF (ClaimRi.RecovEval  <> ClaimRi.Recovered)  THEN 0 ELSE 4 ).
                   
        END.
        FIND BClaimItem WHERE RECID(BClaimItem) = RECID(ClaimItem) EXCLUSIVE-LOCK NO-ERROR.
        IF NOT AVAIL BClaimItem  THEN RETURN "Error".
        ASSIGN BClaimItem.STATUS_Code = Li_ClmOs  +  Li_RecovOs +  Li_FeesOS .
    END.
    /*
    0 ALL O/S
    1 Only Claim Paid
    2 Only Fees Paid
    4 Only Recovery Paid 
    3 Claim AND Fees Paid  (1 +2 )
    5 Claim AND Recovery Paid  (1 + 4 )
    6 Fees AND Recovery Paid   (2 + 4 )
    7 ALL Paid  (1 + 2 + 4 ) */
/*
    FOR EACH ClaimItem WHERE ClaimItem.ClaimSerno = Pi_ClaimSerno :
        ASSIGN Li_RecovOs  = 0 
               Ld_FEval = 0 
               Ld_FeesPaid = 0 
               Li_ClmOs  = 0 
               Li_FeesOs   = 0 .
        IF LOOKUP(claimItem.ITEM,LC_Xpert) > 0  THEN DO:
            ASSIGN ClaimItem.STATUS_Code = (IF ClaimITem.ClaimEval <> ClaimItem.ClaimPaid THEN 0 ELSE 2).
            NEXT.
        END.
        IF LOOKUP(ClaimItem.ITEM,LC_Deductible) > 0  THEN DO:
            NEXT.
        END.
        FIND FIRST RecoveryDet WHERE RecoveryDet.ClaimSerno = ClaimItem.ClaimSerno
                                 AND RecoveryDet.CoverClass = ClaimItem.CoverClass
                                 AND RecoveryDet.Pin        = ClaimItem.Pin NO-LOCK NO-ERROR.
        IF AVAIL RecoveryDet  THEN
            Li_RecovOs = (IF RecoveryDet.RecovPaid <> RecoveryDet.RecovAmt THEN 0 ELSE 4).

        Li_ClmOs = (IF (ClaimItem.ClaimEval  <> ClaimItem.ClaimPaid)  THEN 0 ELSE 1 ) .
        FOR EACH B-ClaimItem WHERE B-ClaimItem.ClaimSerno = ClaimItem.ClaimSerno 
                              AND lookup(B-ClaimItem.ITEM,LC_Xpert) > 0
                              AND B-ClaimItem.Pin = ClaimItem.Pin NO-LOCK :
            ASSIGN Ld_FeesPaid =  Ld_FeesPaid +  B-ClaimItem.ClaimPaid 
                   Ld_FEval =  Ld_FEval + B-ClaimItem.ClaimEval.
        END.
        ASSIGN Li_FeesOs = (IF Ld_FeesPaid <> Ld_FEval THEN 0 ELSE 2).
        ASSIGN ClaimItem.STATUS_Code = Li_ClmOs + Li_RecovOs + Li_FeesOS.

    END.
  maybe we will use this i am not sure */

END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdatePayTo Main-Frame 
PROCEDURE UpdatePayTo :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    IF AVAIL T-PayTO THEN DO:
        ASSIGN T-PayTo.Cur_Code = LC_OpCur 
               T-PayTo.Oc_Amt   = Ld_OcAmount 
               T-PayTo.Fc_Amt   = Ld_FcAmount.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateRecovTotal Main-Frame 
PROCEDURE UpdateRecovTotal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    DEF VAR Ld_RecovAmt AS DEC NO-UNDO.
    DEF VAR Ld_RecovPinAmt AS DEC NO-UNDO.

    ASSIGN LC_CoverClass = T-RecoveryDet.CoverClass.
    FIND St-ClaimTrn WHERE St-ClaimTrn.Cover = LC_CoverClass NO-LOCK NO-ERROR.
    IF NOT AVAIL ST-ClaimTrn  THEN RETURN "Claim Transaction not available".
    ASSIGN T-RecoveryDet.RecovPaid     = DEC(T-RecoveryDet.RecovPaid:SCREEN-VALUE IN BROWSE Recov-Brw)
           T-PayTo.ClaimPaid           = 0.

    IF T-RecoveryDet.RecovPaid < 0 THEN DO:
        MESSAGE " Recovery Amount cannot be negative "
             VIEW-AS ALERT-BOX ERROR.
        ASSIGN T-RecoveryDet.RecovPaid = 0 
               T-RecoveryDet.RecovPaid:SCREEN-VALUE IN BROWSE Recov-Brw = "".
        RETURN "Error".
    END.
                              
    IF T-RecoveryDet.RecovPaid > T-RecoveryDet.T-Os   THEN DO:
        MESSAGE "You cannot pay more than "  + string(T-RecoveryDet.T-Os) + " on the Selected Recovery Record!" 
            VIEW-AS ALERT-BOX ERROR.
        ASSIGN T-RecoveryDet.RecovPaid = 0 
               T-RecoveryDet.RecovPaid:SCREEN-VALUE IN BROWSE Recov-Brw = "".
        RETURN "Error".
    END.
                       
    FOR EACH BT-RecoveryDet WHERE BT-RecoveryDet.CoverClass = LC_CoverClass NO-LOCK:
            Ld_RecovAmt = Ld_RecovAmt + BT-RecoveryDet.RecovPaid .
    END.

    FOR EACH Bt-RecoveryDet WHERE Bt-RecoveryDet.Pin = Li_PayToPin NO-LOCK :
        Ld_RecovPinAmt = Ld_RecovPinAmt + Bt-RecoveryDet.RecovPaid.
    END.
    IF Ld_RecovAmt  < 0 THEN DO:
        MESSAGE "Total Recovery Amount cannot be negative!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    ASSIGN ST-CLAIMTRN.RecoveryEval = Ld_RecovAmt
           T-PayTo.ClaimPaid        = Ld_RecovPinAmt 
           Ld_TotStlAmt             = 0 .

    FOR EACH T-PayTo NO-LOCK :
        Ld_TotStlAmt = Ld_TotStlAmt + T-PayTo.ClaimPaid.
    END.
    DISP Ld_TotStlAmt.
    Pay-Brw:REFRESH().

END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateRiData Main-Frame 
PROCEDURE UpdateRiData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LD_LossAdvice      AS DEC   NO-UNDO.
DEF VAR LD_CashLoss        AS DEC   NO-UNDO.
DEF VAR LD_WxoLimit        AS DEC   NO-UNDO.
DEF VAR LD_PathCurRate     AS DEC   NO-UNDO.
DEF VAR LD_RIToPolRate     AS DEC   NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "2",
       EACH RIPATH WHERE RIPATH.Class_Code   = CLAIMRI.CoverClass 
                     AND RIPATH.Path_Seq     = CLAIMRI.Path_Seq NO-LOCK:
       IF CLAIMS.Cur_Code = RIPATH.Path_Cur THEN DO:
          LD_RIToPolRate = 1.
       END.
       ELSE DO:
          RUN lib\GetCYRat.p (TODAY, RIPATH.Path_Cur,   OUTPUT LD_PathCurRate).
          LD_RIToPolRate = LD_PathCurRate / LD_CYRate.
       END. 
       ASSIGN LD_LossAdvice = ROUND(RIPATH.Loss_Advice  * LD_RIToPolRate, 0)
              LD_CashLoss   = ROUND(RIPATH.CashLoss     * LD_RIToPolRate, 0)
              LD_WxoLimit   = ROUND(RIPATH.WXoLPriority * LD_RIToPolRate, 0).

       /* LOSS ADVICE */
       IF CLAIMRI.LossAdvDate = ? THEN DO:
          IF (NOT LL_NoRI) AND
             CLAIMRI.ClaimEval >= LD_LossAdvice AND 
             LD_LossAdvice > 0 THEN DO:
             ASSIGN CLAIMRI.LossAdvice = yes.
          END.
          ELSE DO:
             ASSIGN CLAIMRI.LossAdvice = no.
          END.
       END.

       /* CASH LOSS */
       IF CLAIMRI.CashLossDate = ? THEN DO:
          IF (NOT LL_NoRI) AND
             CLAIMRI.ClaimEval >= LD_CashLoss AND
             LD_CashLoss > 0 THEN DO:
             ASSIGN CLAIMRI.CashLoss = "2"      /* Pending */
                    CLAIMRI.CashLossAmt = LD_CashLoss.
          END.
          ELSE DO:
             ASSIGN CLAIMRI.CashLoss = "1"      /* N/A */
                    CLAIMRI.CashLossAmt = 0.
          END.
       END.

       /* WORKING EXCESS OF LOSS */
       IF ((NOT LL_NoRI) AND 
           CLAIMRI.WxoLossDate = ?) OR
          (((CLAIMRI.ClaimEval - CLAIMRI.WxoLRecovery) > LD_WxoLimit) AND
           LD_WxoLimit > 0) THEN DO:
          IF (CLAIMRI.ClaimEval - CLAIMRI.WxoLRecovery) > LD_WxoLimit AND
             LD_WxoLimit > 0 THEN DO:
             ASSIGN CLAIMRI.WxoLoss = "2"      /* Pending */
                    CLAIMRI.WxoLossDate = ?
                    CLAIMRI.WxoLossAmt = (CLAIMRI.ClaimEval - CLAIMRI.WxoLRecovery) - LD_WxoLimit.
          END.
          ELSE DO:
             ASSIGN CLAIMRI.WxoLoss = "1"      /* N/A */
                    CLAIMRI.WxoLossAmt = 0.
          END.
       END.

       /* Update Action Status */
       IF (NOT LL_NoRI) AND
          (CLAIMRI.LossAdvice AND
           CLAIMRI.LossAdvDate = ?)  OR
          (CLAIMRI.CashLoss = "2" AND
           CLAIMRI.CashLossDate = ?) OR
          (CLAIMRI.WxoLoss = "2" AND
           CLAIMRI.WxoLossDate = ?) OR
          (POLCOM.Fac_Share > 0 AND 
           CLAIMRI.FacStatus = "1" AND
           CLAIMRI.FacStatusDate = ?) THEN DO:
          ASSIGN CLAIMRI.RIAction = "2".               /* Action Required */
       END.
       ELSE DO:
          IF CLAIMRI.RIAction = "2"       /* Action was Required */
             THEN ASSIGN CLAIMRI.RIAction = "3".       /* Action Done */
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateStlTotal Main-Frame 
PROCEDURE UpdateStlTotal :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    DEF BUFFER B-ClaimItem FOR T-ClaimItem.
    DEF VAR Ld_StlAmt      AS DEC NO-UNDO.
    DEF VAR Ld_ClaimTrnAmt AS DEC NO-UNDO.
    DEF VAR Ld_StlPinAmt   AS DEC NO-UNDO.

    IF NOT AVAIL T-ClaimItem  THEN RETURN "Error".
    IF Pi_RecType = 2 OR Pi_RecType = 3     THEN do:
        RUN UpdateXpTotals.
        IF RETURN-VALUE <> "" THEN RETURN "Error".
        RETURN "".
    END.
    ASSIGN LC_CoverClass = T-ClaimItem.CoverClass.
    FIND St-ClaimTrn WHERE St-ClaimTrn.Cover = LC_CoverClass NO-LOCK NO-ERROR.
    IF NOT AVAIL ST-ClaimTrn  THEN RETURN "Claim Transaction not available".
    /*else settlement*/
    ASSIGN T-ClaimItem.ClaimPaid     = DEC(T-ClaimItem.ClaimPaid:SCREEN-VALUE IN BROWSE DetItem-Brw)
           St-ClaimTrn.ClaimAmt      = 0 
           T-PayTo.ClaimPaid         = 0 
           LC_Work                   = {&Item-Ded}  + "," + {&Item-SpDed} .
    
    IF LOOKUP(T-ClaimItem.ITEM,LC_Work) = 0 THEN DO : 
        IF T-ClaimItem.ClaimPaid < 0 THEN DO:
            MESSAGE " Amount cannot be negative "
                 VIEW-AS ALERT-BOX ERROR.
            ASSIGN T-ClaimItem.ClaimPaid = 0 
                   T-ClaimItem.ClaimPaid:SCREEN-VALUE IN BROWSE DetItem-Brw = "".
            RETURN "Error".
        END.
    END.
    ELSE DO :
        IF T-ClaimItem.ClaimPaid > 0 THEN DO:
            MESSAGE " Amount should be negative "
                 VIEW-AS ALERT-BOX ERROR.
            ASSIGN T-ClaimItem.ClaimPaid = 0 
                   T-ClaimItem.ClaimPaid:SCREEN-VALUE IN BROWSE DetItem-Brw = "".
            RETURN "Error".
        END.
    END.
    
    
    IF (T-ClaimItem.ClaimPaid < 0 AND ABS(T-ClaimItem.ClaimPaid) > ABS(T-ClaimItem.T-Os))
        OR (T-ClaimItem.ClaimPaid > 0 AND T-ClaimItem.ClaimPaid > T-ClaimItem.T-Os + T-ClaimItem.RecovEval)  THEN DO:
        MESSAGE "You cannot pay more than "  + string(T-ClaimItem.T-Os) + " on the Selected Item!" 
            VIEW-AS ALERT-BOX ERROR.
        ASSIGN T-ClaimItem.ClaimPaid = 0 
               T-ClaimItem.ClaimPaid:SCREEN-VALUE IN BROWSE DetItem-Brw = "".
        RETURN "Error".
    END.
    FOR EACH B-ClaimItem WHERE B-ClaimItem.CoverClass = LC_CoverClass NO-LOCK:
        IF MotorClaim.DedRecovery = ""  THEN DO:
            IF LOOKUP(B-ClaimItem.ITEM,LC_Work) > 0  THEN NEXT.
            ASSIGN Ld_StlAmt      = Ld_StlAmt + B-ClaimItem.ClaimPaid - B-ClaimItem.RecovEval.
        END.
        ELSE DO :
            ASSIGN Ld_StlAmt      = Ld_StlAmt + B-ClaimItem.ClaimPaid .
        END.
    END.
    FOR EACH B-ClaimItem WHERE B-ClaimItem.Pin = Li_PayToPin NO-LOCK :
        IF MotorClaim.DedRecovery = ""  THEN DO:
            IF LOOKUP(B-ClaimItem.ITEM,LC_Work) > 0  THEN NEXT.
            ASSIGN Ld_StlPinAmt = Ld_StlPinAmt + B-ClaimItem.ClaimPaid - B-ClaimItem.RecovEval.
            /*MESSAGE "Ld_StlPinAmt  " Ld_StlPinAmt  SKIP   "B-ClaimItem.ClaimPaid" B-ClaimItem.ClaimPaid SKIP "B-ClaimItem.RecovEval" B-ClaimItem.RecovEval .*/
        END.
        ELSE DO :
            Ld_StlPinAmt = Ld_StlPinAmt + B-ClaimItem.ClaimPaid .
        END.
        
    END.
    IF Ld_StlAmt  < 0 THEN DO:
        MESSAGE "Total Settlement Amount cannot be negative!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    ASSIGN St-ClaimTrn.ClaimAmt     = Ld_StlAmt /* Ld_ClaimTrnAmt */
           T-PayTo.ClaimPaid        = Ld_StlPinAmt .
           Ld_TotStlAmt             = 0 .
    
    FOR EACH BT-ClaimItem  NO-LOCK :
        IF LOOKUP(Bt-ClaimItem.ITEM,LC_Deductible) > 0 THEN NEXT.
        Ld_TotStlAmt = Ld_TotStlAmt + Bt-ClaimItem.ClaimPaid - bT-ClaimItem.RecovEval.
    END.

    DISP Ld_TotStlAmt.
    Pay-Brw:REFRESH().
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateTotals Main-Frame 
PROCEDURE UpdateTotals :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR Ld_ClaimEval AS DEC NO-UNDO.
DEF VAR ld_RecovEval AS DEC NO-UNDO.
DEF VAR ld_TempRecov AS DEC NO-UNDO.
DEF VAR LC_Message   AS CHAR NO-UNDO.

DO WITH FRAME Main-Frame:
    IF NOT AVAIL T-ClaimItem  THEN RETURN "Error".
    CASE Pi_RecType:
        WHEN 1 THEN DO:
            ASSIGN T-ClaimItem.ClaimEval     = DEC(T-ClaimItem.ClaimEval:SCREEN-VALUE IN BROWSE Item-Brw)
                   T-ClaimItem.RecovEval     = DEC(T-ClaimItem.RecovEval:SCREEN-VALUE IN BROWSE Item-Brw)
                   Ld_ClaimEval              = St-ClaimTrn.ClaimAmt           
                   Ld_RecovEval              = St-ClaimTrn.RecoveryEval 
                   St-ClaimTrn.ClaimAmt      = 0     .
            IF LOOKUP(T-ClaimItem.ITEM,LC_Deductible) > 0  THEN DO:
                IF T-ClaimItem.ClaimEval > 0 AND T-ClaimItem.ITEM = {&Item-Ded} THEN DO:
                    MESSAGE "Deductible Amount cannot be positive "
                        VIEW-AS ALERT-BOX ERROR.
                    ASSIGN T-ClaimItem.ClaimEval = 0 
                           T-ClaimItem.ClaimEval:SCREEN-VALUE IN BROWSE Item-Brw = "".
                    RETURN "Error".
                END.
                IF T-ClaimItem.ITEM = {&Item-SpDed} AND T-ClaimItem.ClaimEval <> 0  THEN DO:
                    FIND B-ClaimItem WHERE B-ClaimItem.ClaimSerno   = T-ClaimItem.ClaimSerno
                                       AND B-ClaimItem.CoverClass   = T-ClaimItem.CoverClass
                                       AND B-ClaimItem.ITEM         = {&Item-Ded}
                                       AND B-ClaimItem.ClaimantType = T-ClaimItem.ClaimantType
                                       AND B-ClaimItem.ClaimantNo   = T-ClaimItem.ClaimantNo NO-LOCK NO-ERROR.
                    IF NOT AVAIL B-ClaimItem THEN DO:
                        MESSAGE "Fill Deductible Item first  !"
                            VIEW-AS ALERT-BOX ERROR.
                        ASSIGN T-ClaimItem.ClaimEval                                 = 0 
                               T-ClaimItem.ClaimEval:SCREEN-VALUE IN BROWSE Item-Brw = "".
                    END.
                    ELSE DO :
                        IF ABS(B-ClaimItem.ClaimEval) < T-ClaimItem.ClaimEval THEN DO: /*deductible < sp deduct */
                            MESSAGE " Special Deductible max. value is" + string((B-ClaimItem.ClaimEval * -1),">>>,>>9") + " !"
                                VIEW-AS ALERT-BOX ERROR.
                            ASSIGN T-ClaimItem.ClaimEval                                 = 0    
                                   T-ClaimItem.ClaimEval:SCREEN-VALUE IN BROWSE Item-Brw = "".  
                        END.
                    END.
                END.
                ASSIGN T-ClaimItem.T-Os = T-ClaimItem.ClaimEval - T-ClaimItem.ClaimPaid. /*???*/
            END.
            ELSE DO :
                IF T-ClaimItem.ClaimEval < 0 OR T-ClaimItem.ClaimEval < T-ClaimItem.ClaimPaid THEN DO:
                    LC_Message =  (IF T-ClaimItem.ClaimEval < 0 THEN " Amount cannot be negative " ELSE "Evaluation cannot be less than Paid amount !") .
                    MESSAGE LC_Message 
                        VIEW-AS ALERT-BOX ERROR.
                    ASSIGN T-ClaimItem.ClaimEval = 0 
                           T-ClaimItem.ClaimEval:SCREEN-VALUE IN BROWSE Item-Brw = ""   .
                    RETURN "Error".
                END.
                ASSIGN T-ClaimItem.T-Os = T-ClaimItem.ClaimEval - T-ClaimItem.ClaimPaid
                       T-ClaimItem.T-Os:SCREEN-VALUE IN BROWSE Item-Brw = STRING(T-ClaimItem.T-Os).
            END.
            LC_Work = {&Item-XP} + "," + {&Item-LEG} + "," +  {&Item-Ded} + "," + {&Item-SpDed}.
            IF lookup(T-ClaimItem.ITEM,LC_Work) > 0 THEN
                ASSIGN T-ClaimItem.RecovEval = 0 
                       T-ClaimItem.RecovEval:SCREEN-VALUE IN BROWSE Item-Brw = "". /*with no message to tell the user */

            FOR EACH B-ClaimItem WHERE B-ClaimItem.CoverClass = LC_CoverClass:
                IF LOOKUP(B-ClaimItem.ITEM,LC_Xpert) > 0 THEN NEXT.
                ASSIGN St-ClaimTrn.ClaimAmt     = (IF Lookup(B-ClaimItem.Item,LC_Deductible) >  0 AND MotorClaim.DedRecovery <> "" 
                                                   THEN St-ClaimTrn.ClaimAmt ELSE St-ClaimTrn.ClaimAmt     + B-ClaimItem.ClaimEval)
                       ld_TempRecov             = ld_TempRecov    + B-ClaimItem.RecovEval    .
            END.
            /*
            IF NOT LL_FilledRecov  AND St-ClaimTrn.RecoveryEval <>  ld_TempRecov   THEN DO:
                MESSAGE "Recovery Cannot be filled on Item level!" St-ClaimTrn.RecoveryEval SKIP  ld_TempRecov  
                    VIEW-AS ALERT-BOX ERROR.
                ASSIGN T-ClaimItem.RecovEval = 0 
                       T-ClaimItem.RecovEval:SCREEN-VALUE IN BROWSE Item-Brw= "". 

            END.
            ELSE ll_UpdateRecovery = FALSE.
              */
            IF  St-ClaimTrn.RecoveryEval < 0 THEN DO:
                ASSIGN LC_Message  =  "Total Recovery Evaluation of Cover " + St-ClaimTrn.Cover  + "is negative!" .
                MESSAGE LC_Message  SKIP 
                        "Incorrect Amounts!"
                    VIEW-AS ALERT-BOX ERROR.

                ASSIGN St-ClaimTrn.RecoveryEval                              = Ld_RecovEval 
                       T-ClaimItem.RecovEval                                 = 0 
                       T-ClaimItem.RecovEval:SCREEN-VALUE IN BROWSE Item-Brw = "" .
            END.

            
            Cvr-Brw:REFRESH().
            Item-Brw:REFRESH() . 
        END.
    END CASE.
    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateXpTotals Main-Frame 
PROCEDURE UpdateXpTotals :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    DEF VAR ld_XpAmt    AS DEC NO-UNDO.
    DEF VAR ld_XpPinAmt AS DEC NO-UNDO.
    
    IF NOT AVAIL T-ClaimItem  THEN RETURN "Error".
    ASSIGN LC_CoverClass = T-ClaimItem.CoverClass.
    FIND St-ClaimTrn WHERE St-ClaimTrn.Cover = LC_CoverClass NO-LOCK NO-ERROR.
    IF NOT AVAIL ST-ClaimTrn  THEN RETURN "Claim Transaction not available".

    ASSIGN T-ClaimItem.ClaimPaid     = DEC(T-ClaimItem.ClaimPaid:SCREEN-VALUE IN BROWSE DetItem-Brw)
           St-ClaimTrn.RecoveryEval  = 0 
           T-PayTo.ClaimPaid         = 0 . /*used to display the  fees  */
           
    

    IF T-ClaimItem.ClaimPaid < 0 THEN DO:
        MESSAGE " Amount cannot be negative "
             VIEW-AS ALERT-BOX ERROR.
        ASSIGN T-ClaimItem.ClaimPaid = 0 
               T-ClaimItem.ClaimPaid:SCREEN-VALUE IN BROWSE DetItem-Brw = "".
        RETURN "Error".
    END.
    
    
    IF  T-ClaimItem.ClaimPaid > T-ClaimItem.T-Os   THEN DO:
        MESSAGE "You cannot pay more than "  + string(T-ClaimItem.T-Os) + " on the Selected Item!" 
            VIEW-AS ALERT-BOX ERROR.
        ASSIGN T-ClaimItem.ClaimPaid = 0 
               T-ClaimItem.ClaimPaid:SCREEN-VALUE IN BROWSE DetItem-Brw = "".
        RETURN "Error".
    END.

    FOR EACH B-ClaimItem WHERE B-ClaimItem.CoverClass = LC_CoverClass NO-LOCK :
            Ld_XPAmt = Ld_XPAmt + B-ClaimItem.ClaimPaid .             
    END.
    FOR EACH B-ClaimItem WHERE B-ClaimItem.Pin = Li_PayToPin NO-LOCK :
        ld_XpPinAmt = ld_XpPinAmt + B-ClaimItem.ClaimPaid .
    END.
    
    IF Ld_XPAmt  < 0 THEN DO:
        MESSAGE "Total Fees Amount cannot be negative!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    ASSIGN St-ClaimTrn.RecoveryEval     = Ld_XPAmt. 
    ASSIGN T-PayTo.ClaimPaid            = Ld_XPPinAmt 
           Ld_TotStlAmt                 = 0 .
    FOR EACH T-PayTo NO-LOCK :
        Ld_TotStlAmt = Ld_TotStlAmt + T-PayTo.ClaimPaid.
    END.
    DISP Ld_TotStlAmt.
    Pay-Brw:REFRESH().
    

    
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateFees Main-Frame 
PROCEDURE ValidateFees :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   DEF VAR Ld_TotalFees     AS DEC  NO-UNDO.
   DEF VAR Ld_Amt           AS DEC  NO-UNDO.

   FOR EACH T-PayTo NO-LOCK :
       IF T-PayTo.Cur_Code  = "" AND  T-PayTo.Fc_Amt = 0  AND T-PayTo.ClaimPaid = 0  
           AND CAN-FIND (FIRST Bt-Claimitem WHERE Bt-ClaimItem.ClaimSerno = Pi_ClaimSerno 
                                              AND Bt-ClaimItem.Pin        = T-PayTo.Pin NO-LOCK) THEN DO:
           MESSAGE "Missing Information !"
               VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       IF T-PayTo.Cur_Code = "" AND T-PayTo.ClaimPaid <>  0 THEN DO :
           MESSAGE "No Currency Code was found!"
             VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       IF T-PayTo.Cur_Code <> "" AND T-PayTo.Fc_Amt = 0 AND T-PayTo.ClaimPaid <>  0 THEN DO:
           LI_Error = LI_Error + 1.
           MESSAGE "Payment Amount Cannot be NIL!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       IF T-PayTo.ClaimPaid <> T-PayTo.Fc_Amt  THEN DO:
           MESSAGE "Claim Paid is different than declared settlement Amount!"
               VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
   END.

   FOR EACH Bt-ClaimItem NO-LOCK :
       IF bT-ClaimItem.ClaimPaid > bT-ClaimItem.T-OS THEN DO :
           MESSAGE "Paid Amount  is greater than  O/S Amount "
               VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       ASSIGN Ld_TotalFees = Ld_TotalFees + Bt-ClaimItem.ClaimPaid.
   END.

   IF Ld_TotalFees <> Ld_TotStlAmt THEN DO :
       MESSAGE "Totals do not match detail Amount!"
           VIEW-AS ALERT-BOX ERROR.
       RETURN "TOTAL-MISMATCH".
   END.

   IF LI_Error > 0 THEN  RETURN "ERROR".
          
   FOR EACH ST-CLAIMTRN,
       EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "1"
                      AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK:
       IF  NOT CAN-FIND (FIRST B-ClaimItem WHERE B-ClaimItem.ClaimSerno = Pi_claimSerno
                                             AND B-ClaimItem.CoverClass = ClaimRi.CoverClass
                                             AND  B-ClaimItem.claimPaid <> 0 NO-LOCK) THEN NEXT.

       IF ST-CLAIMTRN.RecoveryEval /*= Fees paid */ > (CLAIMRI.FeesEval - CLAIMRI.FeesPaid) THEN DO:

          LI_Error = LI_Error + 1.
          MESSAGE "You've already Paid" CLAIMRI.FeesPaid "on Cover" ST-CLAIMTRN.Cover SKIP
                  "and the O/S Fees Evaluation is:" (CLAIMRI.FeesEval - CLAIMRI.FeesPaid) SKIP
                  "Your Payment of:" ST-CLAIMTRN.RecoveryEval "Exceeds the O/S Amount!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
       END.

   END.

   FOR EACH Bt-ClaimItem NO-LOCK BREAK BY Bt-ClaimItem.Cover BY Bt-ClaimItem.Pin:
       IF Bt-ClaimItem.ClaimPaid = 0 THEN NEXT.
       FIND T-Settlement WHERE T-Settlement.T-Pin =  Bt-ClaimItem.Pin NO-ERROR.
       IF NOT AVAIL T-Settlement  THEN DO:
           FIND T-PayTo WHERE T-PayTo.Pin  = Bt-ClaimItem.Pin NO-LOCK NO-ERROR.
           IF NOT AVAIL T-PayTO THEN DO:
               MESSAGE "An Error occured while saving Settlement!"
                   VIEW-AS ALERT-BOX ERROR.
               RETURN "Error".
           END.
           CREATE T-Settlement.
           ASSIGN T-Settlement.T-Pin =  Bt-ClaimItem.Pin
                  T-Settlement.Cur_Code = T-PayTo.Cur_Code
                  T-Settlement.Fc_Amt   = T-PayTo.Fc_Amt
                  T-Settlement.Oc_Amt   = T-PayTo.Oc_Amt.
       END.
       ASSIGN T-Settlement.T-AmtFc       = T-Settlement.T-AmtFc + Bt-ClaimItem.ClaimPaid
              Ld_Amt                     = Ld_Amt + Bt-ClaimItem.ClaimPaid .
        
       IF LAST-OF (Bt-ClaimItem.Pin ) THEN DO:
          ASSIGN T-Settlement.T-CvrList   = T-Settlement.T-CvrList  + "," + Bt-ClaimItem.Cover
                 T-Settlement.T-AmtList   = T-Settlement.T-AmtList  + "," + TRIM(STRING(Ld_Amt,"->>>>>>>>>>>9.99<"))
                 T-Settlement.T-RecList   = T-Settlement.T-RecList  + "," + "0.00"
                 Ld_Amt                   = 0 .
       END.
   END.     
   /*RUN CheckSpcFacult.
   IF RETURN-VALUE <> "" THEN UNDO UPDATE-LOOP, RETURN RETURN-VALUE. */
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateItemRecords Main-Frame 
PROCEDURE ValidateItemRecords :
DO WITH FRAME Main-Frame :

    DEF VAR LC_Type         AS CHAR NO-UNDO.
    DEF VAR Ld_DedRecovery  AS DEC  NO-UNDO.
    DEF VAR LC_DedCover     AS CHAR NO-UNDO.
    DEF VAR LC_ClmType      AS CHAR NO-UNDO.
    DEF VAR Li_ClmNo        AS INT  NO-UNDO.
    DEF VAR LC_MotorClmDed  AS CHAR NO-UNDO.
    DEF VAR cCoversList     AS CHAR NO-UNDO.
    DEF VAR ll_AskDed       AS LOG  NO-UNDO INIT YES.
    DEF VAR li_LastClaimdet AS INT  NO-UNDO.
    DEF BUFFER B-Coverage FOR COVERAGE .
    DEF BUFFER C-Coverage FOR COVERAGE  .
    DEF BUFFER BST-CLAIMTRN FOR ST-ClaimTrn.

    ASSIGN LC_Error                 = "" 
           Li_Error                 = 0 
           LC_ItemList              = ""
           LC_IAmtList              = ""
           LC_IRecList              = ""
           LD_FeesEval              = 0 
           LD_FCAmount              = 0 
           Ld_RecoveryEval          = 0 
           ll_Deductible            = NO
           ll_DedIsRecovery         = YES
           LC_NewDedRecovery        = "" 
           lc_TotalLoss             = "".
    FIND FIRST B-CLAIMDET WHERE B-CLAIMDET.ClaimSerNo = PI_ClaimSerNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-CLAIMDET THEN DO:
       li_LastClaimdet = 1.
    END.
    ELSE DO:
       ASSIGN li_LastClaimdet = B-CLAIMDET.ClaimSeq + 1.
    END.
    FOR EACH T-CoverEval :
        DELETE T-CoverEval.
    END.
    FOR EACH ST-CLAIMTRN :
        ASSIGN ST-CLAIMTRN.ClaimAmt     = 0            .
    END.
    CASE Pi_RecType :
        WHEN 1 THEN DO: /*evaluation*/
            ASSIGN LC_CvrList  = ""
                   LC_AmtList  = ""
                   LC_RecList  = "".
                   
            IF CAN-FIND (FIRST T-ClaimItem WHERE T-ClaimItem.ClaimSerno = Pi_ClaimSerno
                                             AND LOOKUP(T-ClaimItem.ITEM,LC_Deductible) > 0
                                             AND T-ClaimItem.ClaimPaid <> 0 NO-LOCK ) THEN ASSIGN ll_AskDed = NO.
            
            FOR EACH T-ClaimItem NO-LOCK :
                Find ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno   = Pi_ClaimSerno
                                    AND ClaimItemTrn.ITEM         = "TL"
                                    AND ClaimItemTrn.ClaimSeq     = Li_LastEval
                                    AND ClaimItemtrn.ClaimantType = T-ClaimItem.ClaimantType
                                    AND ClaimItemtrn.ClaimantNo   = T-ClaimItem.ClaimantNo 
                                    AND CLAIMITEMTRN.CLAIMEVAL <> 0 no-lock no-error.
                IF AVAIL ClaimItemTrn AND ClaimItem.ClaimantType = "V" THEN DO:
                    IF LOOKUP(STRING(ClaimItemTrn.ClaimantNo),LC_TotalLoss)= 0  THEN
                    ASSIGN lc_TotalLoss = lc_TotalLoss + "," + STRING(ClaimItemTrn.ClaimantNo).
                END.
               
               

                
                IF LOOKUP(T-ClaimItem.ITEM,LC_Deductible) > 0 AND T-ClaimItem.ClaimEval <> 0  AND ll_AskDed THEN ASSIGN ll_Deductible = TRUE.
                IF T-ClaimItem.Pin <> 0 THEN DO:
                    FIND Persons WHERE Persons.Pin = T-ClaimItem.Pin NO-LOCK NO-ERROR.
                    IF NOT AVAIL Persons THEN DO :
                        ASSIGN LC_Error = LC_Error + CHR(10) + 
                               T-ClaimItem.ClaimantType + String(T-ClaimItem.ClaimantNo) + "Item : " + T-ClaimItem.ItemDESC +  " Pin = " +  
                               STRING(T-ClaimItem.Pin) +  " is not valid !" .
                        
                    END.
                END. 
                IF (T-ClaimItem.Pin <> 0 AND T-ClaimItem.ClaimEval = 0 )
                 OR (T-ClaimItem.Pin = 0 AND T-ClaimItem.ClaimEval <> 0 ) THEN DO:
                    ASSIGN LC_Error = LC_Error + CHR(10) + 
                                     (IF T-ClaimItem.ClaimantType  = "V" THEN "Vehicule " ELSE "Claimant ") + String(T-ClaimItem.ClaimantNo) + chr(10) + "Item : " + T-ClaimItem.ItemDESC +  chr(10) + "Pin = " +  
                                     STRING(T-ClaimItem.Pin) + CHR(10) +  "Evaluation =  " + STRING(T-ClaimItem.ClaimEval) .
                    
                END.
            END.
            IF LC_Error  <> "" THEN DO :
                ASSIGN LC_Error = SUBSTR(LC_Error,2).
                RETURN "Error" . 
            END.
            /*IF ll_Deductible AND ll_DedIsRecovery AND ll_DedisRecovery:SENSITIVE THEN DO:
                  MESSAGE "Are you sure you want to Consider Deductible Amount as Recovery from Policy Holder? "
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO TITLE "Please Confirm Action"
                 UPDATE LL_WORK.
                 IF NOT LL_WORK THEN ASSIGN ll_DedISRecovery  = FALSE.

            END.*/
            IF ll_Deductible AND ll_DedIsRecovery AND ll_DedisRecovery:SENSITIVE THEN DO:
                  MESSAGE "Attention ! Deductible will be considered as Recovery from Policy Holder. " SKIP(1)
                          "Are you sure you want to proceed ?"
                  VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO TITLE "Please Confirm Action"
                 UPDATE LL_WORK.
                 IF NOT LL_WORK THEN RETURN "Error". /*ASSIGN ll_DedISRecovery  = FALSE.*/

            END.
            
            FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno = Pi_ClaimSerno NO-LOCK :
                CASE T-ClaimItem.ITEM :
                    WHEN {&Item-XP} OR WHEN {&Item-Leg} THEN 
                        LC_Type = "XP".
                    OTHERWISE 
                        LC_Type = "".
                END CASE .
                FIND T-CoverEval WHERE T-CoverEval.Cover = T-ClaimItem.CoverClass 
                                   AND T-CoverEval.TYPE  = LC_Type NO-LOCK NO-ERROR.
                IF NOT AVAIL T-CoverEval THEN DO:
                    CREATE T-CoverEval.
                    ASSIGN T-CoverEval.Cover = T-ClaimItem.CoverClass
                           T-CoverEval.TYPE  = LC_Type.
                END.
                IF  ll_DedIsRecovery  AND lookup(T-ClaimItem.Item,LC_Deductible) > 0  THEN DO : /*deductible */ 
                    ASSIGN Ld_DedRecovery = Ld_DedRecovery + T-ClaimItem.ClaimEval /*- T-ClaimItem.ClaimPaid */ .
                END.
                ELSE DO :
                    ASSIGN T-CoverEval.Eval  = T-CoverEval.Eval  + T-ClaimItem.ClaimEval /*M 1*/
                           T-CoverEval.Recov = T-CoverEval.Recov + T-ClaimItem.RecovEval.
                END.
                IF LC_Type = "XP" THEN  
                       LD_FeesEval  = LD_FeesEval + T-ClaimItem.ClaimEval.
            END.
            /*new - recovery is no more filled on item level */
            FOR EACH St-Claimtrn NO-LOCK ,
                EACH T-CoverEval WHERE T-CoverEval.Cover = ST-ClaimTrn.Cover NO-LOCK:
                ASSIGN T-CoverEval.Recov = T-CoverEval.Recov + St-ClaimTrn.RecoveryEval.
                
            END.
            FOR EACH bT-ClaimItem NO-LOCK :
                IF LOOKUP(bt-ClaimItem.Item,LC_Deductible) > 0  THEN NEXT.
                 IF bt-ClaimItem.ClaimEval < Bt-ClaimItem.ClaimPaid THEN DO:
                     MESSAGE "You have already paid " + STRING(Bt-ClaimItem.ClaimPaid) +  " on Item " + bt-ClaimItem.ITEM  + " !" 
                         VIEW-AS ALERT-BOX ERROR.
                     RETURN "Error".
                 END.
            END.
                
            FOR EACH T-CoverEval WHERE T-CoverEval.TYPE = "" NO-LOCK ,
                EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                               AND CLAIMRI.RecType    = "1"
                               AND CLAIMRI.CoverClass = T-CoverEval.Cover NO-LOCK:
                IF T-CoverEval.Eval <  0  THEN DO:
                   LI_Error = LI_Error + 1.
                   MESSAGE "Your Claim Evaluation of " +  string(T-CoverEval.Eval,"->>>,>>>.99<")+  " on cover " + T-CoverEval.Cover + " is Wrong!" SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                END.
                ELSE 
                IF T-CoverEval.Eval < CLAIMRI.ClaimPaid THEN DO:
                   LI_Error = LI_Error + 1.
                   MESSAGE "You've already Paid" CLAIMRI.ClaimPaid "on Cover" T-CoverEval.Cover SKIP
                           "Your Claim Evaluation of" T-CoverEval.Eval "is Wrong!" SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                END.
                IF T-CoverEval.Recov - Ld_DedRecovery  < CLAIMRI.Recovered THEN DO:
                   LI_Error = LI_Error + 1.
                   MESSAGE "You've already Recovered" CLAIMRI.Recovered "on Cover" T-CoverEval.Cover SKIP
                           "Your Recovery Evaluation of" T-CoverEval.Recov "is Wrong!" SKIP(1)
                      VIEW-AS ALERT-BOX ERROR.
                END.
                IF li_Error = 0 THEN
                ASSIGN LC_CvrList  = LC_CvrList  + "," + T-CoverEval.Cover
                       LC_AmtList  = LC_AmtList  + "," + TRIM(STRING(T-CoverEval.Eval,">>>>>>>>>>>9.99<"))
                       LC_RecList  = LC_RecList  + "," + TRIM(STRING(T-CoverEval.Recov,">>>>>>>>>>>9.99<")) 
                       LD_FCAmount = LD_FCAmount + T-CoverEval.Eval /*check the currency of the eval */
                       LD_RecoveryEval = LD_RecoveryEval + T-CoverEval.Recov .
            END.
            IF li_Error = 0  THEN
            ASSIGN LC_CvrList = SUBSTR(LC_CvrList,2)     
                   LC_AmtList = SUBSTR(LC_AmtList,2)     
                   LC_RecList = SUBSTR(LC_RecList,2).    
            FIND FIRST T-CoverEval WHERE  T-CoverEval.Recov <> 0 NO-LOCK NO-ERROR. /*recovery not per item */
            IF NOT AVAIL T-CoverEval  THEN DO:
                 FOR EACH St-ClaimTrn  NO-LOCK ,
                     EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                                    AND CLAIMRI.RecType    = "1"
                                    AND CLAIMRI.CoverClass = ST-ClaimTrn.Cover NO-LOCK:

                    IF ST-ClaimTrn.RecoveryEval  < CLAIMRI.Recovered THEN DO:
                       LI_Error = LI_Error + 1.
                       MESSAGE "You've already Recovered" CLAIMRI.Recovered "on Cover" ST-ClaimTrn.Cover SKIP
                               "Your Recovery Evaluation of" ST-CLaimTrn.RecoveryEval "is Wrong!" SKIP(1)
                          VIEW-AS ALERT-BOX ERROR.
                    END.
                    ASSIGN LD_RecoveryEval  = LD_RecoveryEval  + St-CLaimTrn.RecoveryEval.
                    IF  ST-ClaimTrn.RecoveryEval <> 0 AND LOOKUP(St-ClaimTrn.Cover,LC_CvrList) > 0 THEN DO :
                        ASSIGN entry(LOOKUP(St-ClaimTrn.Cover,LC_CvrList),LC_RecList) = TRIM(STRING(ST-ClaimTrn.RecoveryEval,">>>>>>>>>>>9.99<")).
                    END.
                 END.
            END.
            IF Li_Error > 0 THEN RETURN "Error".
            
            IF LD_FeesEval < (CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]) THEN DO:
               LI_Error = LI_Error + 1.
               MESSAGE "You've already Paid" (CLAIMS.XFeesPaid[1] + CLAIMS.LFeesPaid[1]) "as Claim Fees" SKIP
                       "Your Total Fees Evaluation of" LD_FeesEval "is Wrong!" SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
            END.
       
            FOR EACH T-CoverEval WHERE  T-CoverEval.TYPE  = "" NO-LOCK ,
                EACH ST-CLAIMTRN WHERE St-ClaimTrn.Cover = T-CoverEval.Cover :
                ASSIGN ST-CLAIMTRN.ClaimAmt       = T-CoverEval.Eval.
                IF St-ClaimTrn.ClaimAmt     < 0 THEN DO: /*new but not needed anymore validated already*/ 
                    MESSAGE "Total Evaluation Amount of cover " + St-ClaimTrn.Cover  + "is negative!" SKIP 
                            "Incorrect Amounts!"
                    VIEW-AS ALERT-BOX ERROR.
                    RETURN "Error".
                END.
                IF LL_FilledRecov   THEN DO:
                    ASSIGN ST-CLAIMTRN.RecoveryEval   = T-CoverEval.Recov.
                END.
            END.
            /*MESSAGE ld_Dedrecovery "REcovery = ".*/
            IF Ld_DedRecovery > 0   THEN DO :
                MESSAGE "Error Deductible Amount considered as Recovery is positive!"
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
            /*consider that this deductible is only on one cover */
            IF  Ld_DedRecovery <> 0 THEN DO: /*is negative */
                Ld_DedRecovery = ABS(Ld_DedRecovery) .
                FIND FIRST T-ClaimItem WHERE T-ClaimItem.ClaimSerno = Pi_claimSerno 
                                         AND T-ClaimItem.ITEM = {&Item-Ded} 
                                         AND T-ClaimItem.ClaimEval < 0 
                                           NO-LOCK NO-ERROR.
                IF NOT AVAIL T-ClaimItem  THEN DO:
                    MESSAGE "Error"
                        VIEW-AS ALERT-BOX ERROR.
                    RETURN "Error".
                END.
                
                ASSIGN LC_DedCover = T-ClaimItem.CoverClass
                       LC_ClmType  = T-ClaimItem.ClaimantType
                       Li_ClmNo    = T-ClaimItem.ClaimantNo.
                IF LL_FilledRecov THEN DO : /*on item level */
                    FIND FIRST T-ClaimItem WHERE T-ClaimItem.ClaimSerno   = Pi_ClaimSerno
                                             AND T-ClaimItem.CoverClass   = LC_DedCover 
                                             AND T-ClaimItem.ITEM         = {&Item-LAB}
                                             AND T-ClaimItem.ClaimantType = LC_ClmType
                                             AND T-ClaimItem.ClaimantNo   = Li_ClaimantNo NO-ERROR.
                    IF NOT AVAIL T-ClaimItem  THEN DO:
                        FIND FIRST T-ClaimItem WHERE T-ClaimItem.ClaimSerno               = Pi_ClaimSerno
                                                 AND T-ClaimItem.CoverClass               = LC_DedCover 
                                                 AND LOOKUP(T-ClaimItem.ITEM,LC_Deductible)     = 0
                                                 AND T-ClaimItem.ClaimantType             = LC_ClmType
                                                 AND T-ClaimItem.ClaimantNo               = Li_ClaimantNo NO-ERROR.
                        IF NOT AVAIL T-ClaimItem THEN
                        RETURN "Error" . /*case not possible */
                    END.
                    ELSE DO :
                        ASSIGN T-ClaimItem.RecovEval   = T-ClaimItem.RecovEval + Ld_DedRecovery.
                    END.
                END. 
                ASSIGN LC_MotorClmDed = LC_DedCover + "," + 
                                       (IF ll_FilledRecov THEN
                                            (T-ClaimItem.ITEM + "," + T-ClaimItem.ClaimantType + "," + 
                                              STRING(T-ClaimItem.ClaimantNo) + "," + STRING(T-ClaimItem.Pin))  ELSE ",,,")
                                                + "," + STRING(Ld_DedRecovery) .

                IF LOOKUP(LC_NewDedRecovery,LC_MotorClmDed,"|") = 0 THEN 
                    ASSIGN LC_NewDedRecovery = LC_NewDedRecovery + "|" + LC_MotorClmDed  .
                IF SUBSTR(LC_NewDedRecovery,1,1) = "|" THEN ASSIGN LC_NewDedRecovery = SUBSTR(LC_NewDedRecovery,2) .


                FIND T-RecoveryDet WHERE T-RecoveryDet.ClaimSerNo = PI_ClaimSerNo
                                     AND T-RecoveryDet.CoverClass = LC_DedCover 
                                     AND T-RecoveryDet.Pin        = Polcom.Pin  NO-ERROR.
                IF NOT AVAIL T-RecoveryDet  THEN DO:
                    CREATE T-RecoveryDet.
                    ASSIGN T-RecoveryDet.ClaimSerNo = PI_ClaimSerNo
                           T-RecoveryDet.CoverClass = LC_DedCover 
                           T-RecoveryDet.Pin        = Polcom.Pin
                           T-RecoveryDet.ClaimSeq   = li_LastClaimdet.
                END.
                ASSIGN  T-RecoveryDet.RecovAmt      = T-RecoveryDet.RecovAmt + Ld_DedRecovery 
                        T-RecoveryDet.RecovPct      = 0
                        T-RecoveryDet.Status_Code   = "U" 
                        LD_RecoveryEval             = Ld_RecoveryEval + Ld_DedRecovery.
                
                FIND St-ClaimTrn WHERE St-ClaimTrn.Cover = LC_DedCover NO-ERROR.
                IF NOT AVAIL ST-ClaimTrn THEN DO :
                    RETURN "ERROR".
                END.
                
                ASSIGN St-ClaimTrn.RecoveryEval = St-ClaimTrn.RecoveryEval + Ld_DedRecovery.
                ASSIGN LC_CvrList      = ""     LC_AmtList      = "" LC_RecList      = "" LD_FCAmount     = 0  LD_RecoveryEval = 0.                                                                    
                FOR EACH T-CoverEval WHERE T-CoverEval.TYPE = "" NO-LOCK ,
                    EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                                   AND CLAIMRI.RecType    = "1"
                                   AND CLAIMRI.CoverClass = T-CoverEval.Cover NO-LOCK:
                    IF T-CoverEval.Cover = LC_DedCover  THEN DO:
                        ASSIGN T-CoverEval.Recov = T-CoverEval.Recov + Ld_DedRecovery      .
                    END.
                    ASSIGN LC_CvrList  = LC_CvrList  + "," + T-CoverEval.Cover
                           LC_AmtList  = LC_AmtList  + "," + TRIM(STRING(T-CoverEval.Eval,">>>>>>>>>>>9.99<"))
                           LC_RecList  = LC_RecList  + "," + TRIM(STRING(T-CoverEval.Recov,">>>>>>>>>>>9.99<")) 
                           LD_FCAmount = LD_FCAmount + T-CoverEval.Eval 
                           LD_RecoveryEval = LD_RecoveryEval + T-CoverEval.Recov .

                END.
                ASSIGN LC_CvrList = SUBSTR(LC_CvrList,2)     
                       LC_AmtList = SUBSTR(LC_AmtList,2)     
                       LC_RecList = SUBSTR(LC_RecList,2).    
                
                Cvr-Brw:REFRESH().
                Item-Brw:REFRESH().
            END.
            ELSE DO : /*Ld_DedRecovery = 0 => do not consider deduct as recovery */
                ASSIGN LC_NewDedRecovery = "" .
                IF MotorClaim.DedRecovery <> "" THEN DO: /*deduct was considered as recovery in previous eval */
                    DO I = 1 TO NUM-ENTRIES(MotorClaim.DedRecovery,"|") :
                        ASSIGN LC_DedRec = ENTRY(I,MotorClaim.DedRecovery,"|").
                        /*run Bkp*/
                    END. /*do i */
                END.
            END.
            IF Ld_FCAmount   = 0 THEN DO:
                MESSAGE "No Evaluation Amount was found" SKIP
                        "There is nothing to save!"
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
            FOR EACH T-Recoverydet NO-LOCK :
                RUN CheckSalvageRecov.
                IF RETURN-VALUE <> "" THEN RETURN "errro".
            END.

            FOR EACH ST-CLAIMTRN  NO-LOCK,
                EACH B-COVERAGE WHERE B-COVERAGE.Cover = ST-CLAIMTRN.Cover NO-LOCK:
                IF ST-ClaimTrn.ClaimAmt = 0 AND St-ClaimTrn.RecoveryEval <> 0 THEN DO:
                    MESSAGE "Recovery on " B-Coverage.Eng_Desc "is" St-ClaimTrn.RecoveryEval SKIP
                            "While Claimed Amount is nil!"
                        VIEW-AS ALERT-BOX ERROR.
                    RETURN "Error".
                END.
            END.
            /*RUN CheckCompatibleCovers.*/
            RUN CheckTotalLoss.
            IF RETURN-VALUE <> "" THEN RETURN "Error".
        END. /*when 1 */
    END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateRecovery Main-Frame 
PROCEDURE ValidateRecovery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
   DEF VAR Ld_TotalRecovery AS DEC  NO-UNDO.
   DEF VAR LD_TotRecov      AS DEC  NO-UNDO.
   DEF VAR Ld_Amt           AS DEC  NO-UNDO.
   ASSIGN ld_FcAmount Ld_TotStlAmt
             LC_AllCovers = "".
   FOR EACH T-PayTo NO-LOCK :
       IF T-PayTo.Pin = Gi_coPin AND T-PayTo.Cur_Code <> "" THEN DO:
           MESSAGE "Recovery from Company can only be settled by Salvage Operation!"
               VIEW-AS ALERT-BOX ERROR.
           RETURN "error".
       END.
       IF T-PayTo.Cur_Code  = "" AND  T-PayTo.Fc_Amt = 0  AND T-PayTo.ClaimPaid = 0  
           AND CAN-FIND (FIRST Bt-Claimitem WHERE Bt-ClaimItem.ClaimSerno = Pi_ClaimSerno 
                                              AND Bt-ClaimItem.Pin        = T-PayTo.Pin NO-LOCK) THEN DO:
           MESSAGE "Missing Information !"
               VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       IF   T-PayTo.Cur_Code = "" AND T-PayTo.ClaimPaid <>  0 THEN DO :
           MESSAGE "No Currency Code was found!"
             VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       IF T-PayTo.Cur_Code <> "" AND T-PayTo.Fc_Amt = 0 AND T-PayTo.ClaimPaid <>  0 THEN DO:
           LI_Error = LI_Error + 1.
           MESSAGE "Payment Amount Cannot be NIL!" SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
       IF T-PayTo.ClaimPaid <> T-PayTo.Fc_Amt  THEN DO:
           MESSAGE "Claim Paid is different than declared settlement Amount!"
               VIEW-AS ALERT-BOX ERROR.
           RETURN "Error".
       END.
   END.

   IF LI_Error > 0 THEN  RETURN "ERROR".
          
   ASSIGN LD_TotRecov = 0
          LC_CvrList = ""
          LC_AmtList = ""
          LC_RecList = "".
   FOR EACH ST-CLAIMTRN,
       EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                      AND CLAIMRI.RecType    = "1"
                      AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK:

       ASSIGN LC_AllCovers = LC_AllCovers + "," + St-ClaimTrn.Cover.
       /*MESSAGE LD_TotRecov "LD_TotRecov " SKIP ST-CLAIMTRN.RecoveryEval SKIP st-claimtrn.cover.*/
       IF NOT CAN-FIND (FIRST BT-RecoveryDet WHERE BT-RecoveryDet.ClaimSerno   = Pi_ClaimSerno
                                               AND BT-RecoveryDet.CoverClass   = ClaimRi.CoverClass 
                                               AND BT-RecoveryDet.RecovPaid    <> 0 NO-LOCK) THEN NEXT.
       ASSIGN LD_TotRecov  = LD_TotRecov + ST-CLAIMTRN.RecoveryEval.
       IF ST-CLAIMTRN.RecoveryEval /*= paid */ > (CLAIMRI.RecovEval - CLAIMRI.Recovered) THEN DO:
          LI_Error = LI_Error + 1.
          MESSAGE "You've already Recovered" CLAIMRI.Recovered "on Cover" ST-CLAIMTRN.Cover SKIP
                  "and the O/S Recovery Evaluation is:" (CLAIMRI.RecovEval - CLAIMRI.Recovered) SKIP
                  "Your Claim Recovery of:" ST-CLAIMTRN.RecoveryEval "Exceeds the O/S Amount!" SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
       END.
       /*ASSIGN LC_CvrList  = LC_CvrList  + "," + ST-CLAIMTRN.Cover
              LC_AmtList  = LC_AmtList  + "," + TRIM(STRING(ST-CLAIMTRN.ClaimAmt,">>>>>>>>>>>9.99<"))
              LC_RecList  = LC_RecList  + "," + TRIM(STRING(ST-CLAIMTRN.RecoveryEval,">>>>>>>>>>>9.99<"))
         */
   END.
   IF LD_TotRecov <> Ld_TotStlAmt  /*LD_FcAmount*/ THEN DO:
      LI_Error = LI_Error + 1.
      MESSAGE "Totals Do Not Match Detail Amounts!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   IF LI_Error > 0 THEN  RETURN "ERROR". 


   FOR EACH Bt-RecoveryDet NO-LOCK BREAK BY Bt-RecoveryDet.CoverClass BY Bt-RecoveryDet.Pin:
        FIND T-Settlement WHERE T-Settlement.T-Pin =  Bt-RecoveryDet.Pin NO-ERROR.
        IF NOT AVAIL T-Settlement  THEN DO:
            FIND T-PayTo WHERE T-PayTo.Pin  = Bt-RecoveryDet.Pin NO-LOCK NO-ERROR.
            IF NOT AVAIL T-PayTO THEN DO:
                MESSAGE "An Error occured while saving Recovery !" Bt-RecoveryDet.Pin
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
            CREATE T-Settlement.
            ASSIGN T-Settlement.T-Pin    =  Bt-RecoveryDet.Pin
                   T-Settlement.Cur_Code = T-PayTo.Cur_Code
                   T-Settlement.Fc_Amt   = T-PayTo.Fc_Amt
                   T-Settlement.Oc_Amt   = T-PayTo.Oc_Amt.

        END.
        ASSIGN T-Settlement.T-AmtFc       = T-Settlement.T-AmtFc + Bt-RecoveryDet.RecovPaid.
               Ld_Amt                     = Ld_Amt + Bt-RecoveryDet.RecovPaid.
        IF LAST-OF (Bt-RecoveryDet.Pin ) THEN
           ASSIGN T-Settlement.T-CvrList   = T-Settlement.T-CvrList  + "," + Bt-RecoveryDet.CoverClass
                  T-Settlement.T-AmtList   = T-Settlement.T-AmtList  + "," + "0.00"
                  T-Settlement.T-RecList   = T-Settlement.T-RecList  + "," + TRIM(STRING(Ld_Amt,"->>>>>>>>>>>9.99<"))
                  Ld_Amt                   = 0 .
    END.     
    FOR EACH T-Settlement :
        DO I  = 1 TO NUM-ENTRIES(LC_AllCovers) :
           IF LOOKUP(ENTRY(I,LC_AllCovers),T-Settlement.T-CvrList) = 0 THEN
               ASSIGN T-Settlement.T-CvrList = T-Settlement.T-CvrList + "," + TRIM(ENTRY(I,LC_AllCovers))
                      T-Settlement.T-AmtList = T-Settlement.T-AmtList  + "," + "0.00"
                      T-Settlement.T-RecList = T-Settlement.T-RecList  + "," + "0.00".
        END.
        ASSIGN T-Settlement.T-CvrList = SUBSTR(T-Settlement.T-CvrList,2)
               T-Settlement.T-AmtList = SUBSTR(T-Settlement.T-AmtList,2) 
               T-Settlement.T-RecList = SUBSTR(T-Settlement.T-RecList,2) .

    END.
   /*RUN CheckSpcFacult.
   IF RETURN-VALUE <> "" THEN UNDO UPDATE-LOOP, RETURN RETURN-VALUE. */
   
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateSettlement Main-Frame 
PROCEDURE ValidateSettlement :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME Main-Frame : 
    DEF VAR Ld_TotalStl   AS DEC  NO-UNDO.
    DEF VAR ld_Amt        AS DEC  NO-UNDO.
    DEF VAR ld_Deductible AS DEC  NO-UNDO.
    DEF VAR Ld_ItmDed     AS DEC  NO-UNDO.
    DEF VAR Ld_AmtTemp    AS DEC  NO-UNDO.
    DEF VAR Ld_Deduct     AS DEC  NO-UNDO.
    DEF VAR Ld_TotalDeduct AS DEC NO-UNDO.


    DEF BUFFER Bt-ClaimItem FOR T-ClaimItem.

    ASSIGN LD_FCAmount 
           LC_DedCvr  = ""
           LC_AllCovers = "" .

    FIND FIRST B-ClaimItem WHERE lookup(B-ClaimItem.ITEM,LC_Deductible ) > 0 NO-LOCK NO-ERROR.
    IF AVAIL B-ClaimItem  THEN LC_DedCvr = B-ClaimItem.CoverClass.
    FOR EACH T-Settlement :
        DELETE T-Settlement.
    END.

    IF Ld_TotStlAmt > LD_ClaimMaxSettle THEN DO:
        LI_Error = LI_Error + 1.
        MESSAGE "Payment Amount Exceeds Your Claim Settlement Limit!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    FOR EACH B-ClaimItem NO-LOCK :
        ASSIGN Ld_Deduct = ld_Deduct + B-ClaimItem.RecovEval.
    END.
    IF  ABS(ld_TotalDed) < Ld_Deduct THEN DO:                
        MESSAGE "Error :Deductible Amount exceeded " Ld_TotalDed
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    FOR EACH B-claimItem WHERE LOOKUP(B-ClaimItem.ITEM,LC_deductible) > 0 NO-LOCK :
        ASSIGN ld_totalDeduct = Ld_TotalDeduct +   B-ClaimItem.ClaimPaid.
    END.
   /* FIND B-ClaimItem WHERE B-ClaimItem.ITEM = {&Item-Ded} NO-LOCK NO-ERROR.
    IF AVAIL B-claimItem  THEN DO:*/
        IF ld_totalDeduct <> 0 AND  abs(/*B-ClaimItem.ClaimPaid*/ ld_totalDeduct) <> Ld_Deduct THEN DO:
            MESSAGE "Deductible Amount is Different than Paid Deductible " ld_totalDeduct  /*B-ClaimItem.ClaimPaid*/ ld_deduct
                VIEW-AS ALERT-BOX ERROR.
            RETURN "error".
        END.
    /*END.*/
    FOR EACH T-PayTo NO-LOCK :

       /* IF T-PayTo.Cur_Code  = "" AND  T-PayTo.Fc_Amt = 0  AND T-PayTo.ClaimPaid = 0  
            AND CAN-FIND (FIRST Bt-Claimitem WHERE Bt-ClaimItem.ClaimSerno = Pi_ClaimSerno 
                                               AND Bt-ClaimItem.Pin        = T-PayTo.Pin NO-LOCK) THEN DO:
            MESSAGE "Missing Information !"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END. */
        IF   T-PayTo.Cur_Code = "" AND T-PayTo.ClaimPaid <>  0 THEN DO :
            MESSAGE "No Currency Code was found!"
              VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
        IF T-PayTo.Cur_Code <> "" AND T-PayTo.Fc_Amt = 0 AND T-PayTo.ClaimPaid <>  0 THEN DO:
            LI_Error = LI_Error + 1.
            MESSAGE "Payment Amount Cannot be NIL!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
        IF T-PayTo.ClaimPaid <> T-PayTo.Fc_Amt  THEN DO:
            MESSAGE "Claim Paid is different than declared settlement Amount!"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
    END.

    FOR EACH Bt-ClaimItem NO-LOCK :
        IF (bT-ClaimItem.ClaimPaid > 0  AND bT-ClaimItem.ClaimPaid > bT-ClaimItem.T-OS + bt-claimItem.RecovEval)
            OR (bT-ClaimItem.ClaimPaid < 0  AND abs(bT-ClaimItem.ClaimPaid) > ABS(bT-ClaimItem.T-OS)) THEN DO :
            MESSAGE "Paid Amount on item " + Bt-ClaimItem.ITEM + " is greater than  O/S Amount "
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
        IF MotorClaim.DedRecovery = "" THEN DO:
               IF LOOKUP(Bt-ClaimItem.ITEM,LC_Deductible) > 0  THEN NEXT.
               ELSE Ld_TotalStl = Ld_TotalStl + Bt-ClaimItem.ClaimPaid - Bt-ClaimItem.RecovEval.
        END.
        ELSE 
            ASSIGN Ld_TotalStl = Ld_TotalStl + Bt-ClaimItem.ClaimPaid.
    END.

    IF Ld_TotalStl <> Ld_TotStlAmt THEN DO :
        MESSAGE "Totals do not match detail Amount!" Ld_TotalStl Ld_TotStlAmt
            VIEW-AS ALERT-BOX ERROR.
        RETURN "TOTAL-MISMATCH".
    END.
    /**/
    ASSIGN LD_RecoveryEval = 0
           LC_CvrList = ""
           LC_AmtList = ""
           LC_RecList = "".

    FOR EACH ST-CLAIMTRN,
         EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = PI_ClaimSerNo
                        AND CLAIMRI.RecType    = "1"
                        AND CLAIMRI.CoverClass = ST-CLAIMTRN.Cover NO-LOCK:
         ASSIGN LC_AllCovers = LC_AllCovers + "," + ST-CLAIMTRN.Cover.
         IF  NOT CAN-FIND (FIRST B-ClaimItem WHERE B-ClaimItem.ClaimSerno = Pi_claimSerno
                                               AND B-ClaimItem.CoverClass = ClaimRi.CoverClass
                                               AND  B-ClaimItem.claimPaid <> 0 NO-LOCK) THEN NEXT.
         IF ST-CLAIMTRN.ClaimAmt > (CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid) THEN DO:
            LI_Error = LI_Error + 1.

            MESSAGE "You've already Paid" CLAIMRI.ClaimPaid "on Cover" ST-CLAIMTRN.Cover SKIP
                    "and the O/S Claim Evaluation is:" (CLAIMRI.ClaimEval - CLAIMRI.ClaimPaid) SKIP
                    "Your Claim Settlement of:" ST-CLAIMTRN.ClaimAmt "Exceeds the O/S Amount!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
         END.
    END. 
    FOR EACH Bt-ClaimItem NO-LOCK BREAK BY Bt-ClaimItem.Cover BY Bt-ClaimItem.Pin:
        IF Bt-ClaimItem.ClaimPaid = 0 THEN DO :
            /*IF MotorClaim.DedRecovery = "" AND LOOKUP(Bt-ClaimItem.Item,Lc_Deductible) > 0 THEN 
                /*if all deductible paid = 0 deductible*/
                ASSIGN LC_DedCvr = Bt-ClaimItem.CoverClass.*/
            NEXT.
        END.
        
        FIND T-Settlement WHERE T-Settlement.T-Pin =  Bt-ClaimItem.Pin 
                            AND T-Settlement.T-Type = (IF LOOKUP(Bt-ClaimItem.ITEM,LC_Deductible) > 0 THEN "D" ELSE "") 
                            AND T-Settlement.T-Item = (IF LOOKUP(Bt-ClaimItem.ITEM,LC_Deductible) > 0 THEN Bt-ClaimItem.ITEM ELSE "")  NO-ERROR.
        IF NOT AVAIL T-Settlement  THEN DO:
            FIND T-PayTo WHERE T-PayTo.Pin  = Bt-ClaimItem.Pin NO-LOCK NO-ERROR.
            IF NOT AVAIL T-PayTO THEN DO:
                MESSAGE "An Error occured while saving Settlement!"
                    VIEW-AS ALERT-BOX ERROR.
                RETURN "Error".
            END.
            CREATE T-Settlement.
            ASSIGN T-Settlement.T-Pin    = Bt-ClaimItem.Pin
                   T-Settlement.Fc_Amt   = T-PayTo.Fc_Amt
                   T-Settlement.Cur_Code = T-PayTo.Cur_Code
                   T-Settlement.Oc_Amt   = T-PayTo.Oc_Amt
                   T-Settlement.T-Type   = (IF LOOKUP(Bt-ClaimItem.ITEM,LC_Deductible) > 0 THEN "D" ELSE "") /*D is deductible do not create unpaid*/
                   T-Settlement.T-Item   = (IF LOOKUP(Bt-ClaimItem.ITEM,LC_Deductible) > 0 THEN Bt-ClaimItem.ITEM ELSE "") .
        END.
        
        IF MotorClaim.DedRecovery = "" THEN DO:
            IF LOOKUP(Bt-ClaimItem.Item,Lc_Deductible) > 0 THEN  do: /*deductible*/
                 ASSIGN T-Settlement.T-AmtFc       = T-Settlement.T-AmtFc + Bt-ClaimItem.ClaimPaid
                        Ld_AmtTemp                 = Bt-ClaimItem.ClaimPaid
                        Ld_ItmDed                  = Ld_ItmDed  + T-Settlement.T-AmtFc.
                        /*LC_DedCvr                  = Bt-ClaimItem.CoverClass.*/
            END.
            ELSE DO:
                 ASSIGN T-Settlement.T-AmtFc       = T-Settlement.T-AmtFc + Bt-ClaimItem.ClaimPaid - Bt-ClaimItem.RecovEval 
                        Ld_AmtTemp                 = Bt-ClaimItem.ClaimPaid - Bt-ClaimItem.RecovEval  
                        T-Settlement.T-Deduct      = T-Settlement.T-Deduct + Bt-ClaimItem.RecovEval. /*je ne sais pas*/

            END.
           
        END.
        ELSE 
            ASSIGN T-Settlement.T-AmtFc       = T-Settlement.T-AmtFc + Bt-ClaimItem.ClaimPaid
                   Ld_AmtTemp                 =  Bt-ClaimItem.ClaimPaid .
            
        ASSIGN Ld_Amt                     = Ld_Amt + Ld_AmtTemp.
        
        IF LAST-OF (Bt-ClaimItem.Pin ) THEN DO:
        
           ASSIGN T-Settlement.T-CvrList   = T-Settlement.T-CvrList  + "," + Bt-ClaimItem.Cover
                  T-Settlement.T-AmtList   = T-Settlement.T-AmtList  + "," + TRIM(STRING(Ld_Amt,"->>>>>>>>>>>9.99<"))
                  T-Settlement.T-RecList   = T-Settlement.T-RecList  + "," + "0.00"
                  Ld_Amt                   = 0 .
        END.
    END.     
  
    FOR EACH T-ClaimItem WHERE T-ClaimItem.ClaimSerno = Pi_ClaimSerno
                           /*AND T-ClaimItem.CoverClass = LC_DedCvr*/ NO-LOCK :
        ASSIGN Ld_Deductible = ld_Deductible + T-ClaimItem.RecovEval .
    END.
    IF ABS(ld_ItmDed) <> Ld_Deductible THEN DO:
        MESSAGE "Error" ld_ItmDed ld_Deductible
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    FOR EACH T-Settlement :
        DO I  = 1 TO NUM-ENTRIES(LC_AllCovers) :
           IF LOOKUP(ENTRY(I,LC_AllCovers),T-Settlement.T-CvrList) = 0 THEN
               ASSIGN T-Settlement.T-CvrList = T-Settlement.T-CvrList + "," + TRIM(ENTRY(I,LC_AllCovers))
                      T-Settlement.T-AmtList = T-Settlement.T-AmtList  + "," + "0.00"
                      T-Settlement.T-RecList = T-Settlement.T-RecList  + "," + "0.00".
        END.
    END. 
    OUTPUT TO C:\IMS\X.TXT.
    FOR EACH T-SETTLEMENT:
        EXPORT T-SETTLEMENT.
    END.
    OUTPUT CLOSE.
    /*RUN CheckSpcFacult.
    IF RETURN-VALUE <> "" THEN  RETURN RETURN-VALUE. */
       

END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewMode Main-Frame 
PROCEDURE ViewMode :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame :
    DEF VAR Rec-Id      AS RECID NO-UNDO.
    ASSIGN i = 0 .
    FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno   = Pi_claimSerno
                            AND ClaimItemTrn.ClaimSeq     = Pi_ClaimSeq NO-LOCK ,
        EACH ClaimDet     WHERE ClaimDet.ClaimSerno       = Pi_ClaimSerno
                            AND Claimdet.ClaimSeq   = Pi_ClaimSeq NO-LOCK ,
        EACH T-ItemDesc    WHERE T-ItemDesc.T-ItmCode     = ClaimItemTrn.ITEM  NO-LOCK :

        FIND Persons WHERE Persons.Pin = ClaimItemTrn.Pin NO-LOCK NO-ERROR.
        IF NOT AVAIL Persons  THEN RETURN "Error" . /*?????????*/
    
        FIND ClaimItem WHERE ClaimItem.ClaimSerno   = Pi_ClaimSerno            
                         AND ClaimItem.CoverClass   = ClaimItemTrn.CoverClass     
                         AND ClaimItem.ITEM         = ClaimItemTrn.ITEM           
                         AND ClaimItem.ClaimantType = ClaimItemTrn.ClaimantType   
                         AND ClaimItem.ClaimantNo   = ClaimItemTrn.ClaimantNo 
                         AND ClaimItem.Pin          = ClaimItemTrn.Pin NO-LOCK NO-ERROR.
        ASSIGN i = i  + 1 . 
        CREATE T-ClaimItem.
        ASSIGN T-ClaimItem.ClaimSerno   = Pi_claimSerno                                        
               T-ClaimItem.CoverClass   = ClaimItemTrn.CoverClass                                       
               T-ClaimItem.ITEM         = ClaimItemTrn.ITEM
               T-ClaimItem.ClaimantType = ClaimItemTrn.ClaimantType                             
               T-ClaimItem.ClaimantNo   = ClaimItemTrn.ClaimantNo                                           
               T-ClaimItem.Pin          = ClaimItemTrn.Pin    
               T-ClaimItem.Sequence     = i 
               T-ClaimItem.ClaimEval    = ClaimItemTrn.ClaimEval   
               T-ClaimItem.RecovEval    = ClaimItemTrn.RecovEval   
               T-ClaimItem.ClaimPaid    = ClaimItemTrn.ClaimPaid  
               T-ClaimItem.T-Os         = T-ClaimItem.ClaimEval - T-ClaimItem.ClaimPaid
               T-ClaimItem.ItemDesc     = T-ItemDesc.T-ItmDesc 
               T-ClaimItem.NAME         = Persons.FirstName + " "  + Persons.Father + " " + Persons.Family
               T-ClaimItem.Order        = T-ItemDesc.T-Order 
               T-ClaimItem.CanDupl      = NO.
        IF AVAIL ClaimItem  THEN ASSIGN 
               T-ClaimItem.Date-In      = ClaimItem.DATE-IN
               T-ClaimItem.Date-Out     = ClaimItem.DATE-OUT
               T-ClaimItem.Details      = ClaimItem.Details
               T-ClaimItem.Address      = ClaimItem.Address
               T-ClaimItem.Medical_Act  = ClaimItem.Medical_Act
               T-ClaimItem.PhysicianPin = ClaimItem.PhysicianPin
               /*T-ClaimItem.ClaimPaid    = ClaimItem.ClaimPaid   */
               T-ClaimItem.T-Os         = T-ClaimItem.ClaimEval - ClaimItem.ClaimPaid.
        IF Pi_rectype = 4 THEN DO:
            T-ClaimItem.RecovEval = ClaimItemTrn.Deductible. /*abs(ClaimItemTrn.ClaimPaid - ClaimDet.FC_Amount). */
            /*IF LOOKUP(T-ClaimItem.ITEM,lC_Deductible) > 0 THEN T-ClaimItem.RecovEval  = 0.*/
        END.
    END.
    ASSIGN T-ClaimItem.Pin:READ-ONLY IN BROWSE Item-BRW       = YES 
           T-ClaimItem.ClaimEval:READ-ONLY IN BROWSE Item-BRW = YES 
           T-ClaimItem.ClaimPAid:READ-ONLY IN BROWSE Item-Brw = YES
           T-ClaimItem.RecovEval:READ-ONLY IN BROWSE Item-BRW = YES 
           li_LastEval                                        = Pi_ClaimSeq
           ST-CLAIMTRN.ClaimAmt:LABEL IN BROWSE Cvr-Brw     = (IF Pi_RecType = 4 THEN "Settlement" ELSE "Claim Evaluation")
           ST-CLAIMTRN.RecoveryEval:LABEL IN BROWSE Cvr-Brw = (IF Pi_RecType = 4 THEN "" ELSE "Recov Evaluation")
           Cvr-BRW:TOOLTIP = (IF Pi_RecType = 4 THEN "Claim Settlement" ELSE "Claim Evaluation").
     CASE Pi_RecType :
         WHEN 2  OR WHEN 3 THEN DO:
             RUN CreatePayTo.
             IF RETURN-VALUE <> "" THEN RETURN "Error".
         END.
         WHEN 4 THEN DO:
             RUN CreatePayTo.
             IF RETURN-VALUE <> "" THEN RETURN "Error".
             ASSIGN T-ClaimItem.RecovEval:LABEL IN BROWSE DetItem-Brw   = "" . 

         END.
         WHEN 5 THEN DO:
            RUN CreateInitRecov.
            IF RETURN-VALUE <> "" THEN RETURN "Error".
            RUN CreatePayTo.
            IF RETURN-VALUE <> "" THEN RETURN "Error".
         END.
     END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

