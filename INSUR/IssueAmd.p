/*   File: insur\IssueAmd.p
  Purpose: Issue Amendment
    Notes: POLCOM Record is Passed with a SHARE-LOCK Status (we can update),
*/

DEF PARAMETER BUFFER POLCOM      FOR  POLCOM.
DEF PARAMETER BUFFER PRODUCT     FOR  PRODUCT.
DEF PARAMETER BUFFER PRODSTR     FOR  PRODSTR.
DEF PARAMETER BUFFER SYSENV      FOR  SYSENV.
DEF INPUT PARAMETER PD_WHAmtFC AS DEC  NO-UNDO.
DEF INPUT PARAMETER PD_WHAmtLC AS DEC  NO-UNDO.
DEF INPUT PARAMETER PC_Refund  AS CHAR NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

DEF SHARED VAR LI_UWLevel AS INT NO-UNDO.
DEF SHARED VAR lMainFleet AS LOG NO-UNDO.
DEF SHARED VAR lFleetMbr AS LOG NO-UNDO.
DEF SHARED VAR cFleetMain AS CHAR NO-UNDO.

DEF BUFFER B-POLCOM   FOR        POLCOM.
DEF BUFFER B-CESSION  FOR        CESSION.
DEF BUFFER B-UNPAID   FOR        UNPAID.
DEF BUFFER B-SUBFYL   FOR        SUBFYL.

DEF VAR LI_ArrhesSerial AS INT   NO-UNDO.
DEF VAR LR_DocRecID     AS RECID NO-UNDO.

DEF VAR i             AS INT     NO-UNDO.
DEF VAR j             AS INT     NO-UNDO.
DEF VAR k             AS INT     NO-UNDO.
DEF VAR CRLF          AS CHAR    NO-UNDO.
DEF VAR LR_RECID      AS RECID   NO-UNDO.
DEF VAR LD_WDate      AS DATE    NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LL_Work       AS LOG     NO-UNDO.
DEF VAR LD_CYDate     AS DATE    NO-UNDO.
DEF VAR LC_PolCurCode AS CHAR    NO-UNDO.
DEF VAR LD_PolCurRate AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DECIMAL NO-UNDO.

DEF VAR LL_NewPolicy  AS LOG     NO-UNDO.
DEF VAR LL_Amendment  AS LOG     NO-UNDO.
DEF VAR LL_Renewal    AS LOG     NO-UNDO.
DEF VAR LL_Proposal   AS LOG     NO-UNDO.
DEF VAR LL_TaxExempt  AS LOG     NO-UNDO.
DEF VAR LL_StpExempt  AS LOG     NO-UNDO.
DEF VAR LL_FxdStpExempt AS LOG   NO-UNDO.

DEF VAR LI_PolicyNo   AS INT     NO-UNDO.
DEF VAR LI_EndorsNo   AS INT     NO-UNDO.
DEF VAR LC_SubType    AS CHAR    NO-UNDO.
DEF VAR LI_SubSerNo   AS INT     NO-UNDO.
DEF VAR LI_UnpSerNo   AS INT     NO-UNDO.
DEF VAR LI_DocNo      AS INT     NO-UNDO.

DEF VAR LD_Inception  AS DATE    NO-UNDO.
DEF VAR LD_Expiry     AS DATE    NO-UNDO.
DEF VAR LD_Expiry1    AS DATE    NO-UNDO.
DEF VAR LD_Issued     AS DATE    NO-UNDO.
DEF VAR LD_FPremFrom  AS DATE    NO-UNDO.
DEF VAR LD_FPremTo    AS DATE    NO-UNDO.

DEF VAR LC_SubJournal AS CHAR    NO-UNDO.
DEF VAR LC_SubStatus  AS CHAR    NO-UNDO.
DEF VAR LC_PaidIn     AS CHAR    NO-UNDO.
DEF VAR LI_PolYear    AS INT     NO-UNDO.
DEF VAR LD_ComRate    AS DEC     NO-UNDO.
DEF VAR LD_IntComRate AS DEC     NO-UNDO.

DEF VAR LD_StampsRate AS DEC     NO-UNDO.
DEF VAR LD_MunTaxRate AS DEC     NO-UNDO.
DEF VAR LD_StpRate    AS DEC     NO-UNDO.
DEF VAR LD_TaxRate    AS DEC     NO-UNDO.
DEF VAR LI_RoundUp    AS INT     NO-UNDO.
DEF VAR LI_RoundLC    AS INT     NO-UNDO.
DEF VAR LI_NbrDays    AS INT     NO-UNDO.
DEF VAR LL_Fraction   AS LOG     NO-UNDO.
DEF VAR LC_PayFrq     AS CHAR    NO-UNDO.
DEF VAR LD_Ratio      AS DEC     NO-UNDO.
DEF VAR LD_1CopyLC    AS DEC     NO-UNDO.
DEF VAR LD_Multiplier AS DEC     NO-UNDO.
DEF VAR LI_NbrPaym    AS INT     NO-UNDO.

DEF VAR LD_NetFrq       AS DEC   NO-UNDO.
DEF VAR LD_FrqChg       AS DEC   NO-UNDO.
DEF VAR LD_Total        AS DEC   NO-UNDO.
DEF VAR LD_NetFirst     AS DEC   NO-UNDO.
DEF VAR LD_ChargesFirst AS DEC   NO-UNDO.
DEF VAR LD_CostFirst    AS DEC   NO-UNDO.
DEF VAR LD_FixedFirst   AS DEC   NO-UNDO.
DEF VAR LD_StampsFirst  AS DEC   NO-UNDO.
DEF VAR LD_TaxFirst     AS DEC   NO-UNDO.
DEF VAR LD_TotalFirst   AS DEC   NO-UNDO.
DEF VAR LD_NetLC        AS DEC   NO-UNDO.
DEF VAR LD_ChargesLC    AS DEC   NO-UNDO.
DEF VAR LD_CostLC       AS DEC   NO-UNDO.
DEF VAR LD_FixedLC      AS DEC   NO-UNDO.
DEF VAR LD_StampsLC     AS DEC   NO-UNDO.
DEF VAR LD_TaxLC        AS DEC   NO-UNDO.
DEF VAR LD_TotalLC      AS DEC   NO-UNDO.
DEF VAR LD_DiscountFC   AS DEC   NO-UNDO.
DEF VAR LD_DiscountLC   AS DEC   NO-UNDO.
DEF VAR LC_Collector    AS CHAR  NO-UNDO.
DEF VAR LD_DownPaymFC   AS DEC   NO-UNDO.
DEF VAR LD_DownPaymLC   AS DEC   NO-UNDO.
DEF VAR LD_UnclearedFC  AS DEC   NO-UNDO.
DEF VAR LD_UnclearedLC  AS DEC   NO-UNDO.
DEF VAR LD_StpCost      AS DEC   NO-UNDO.
DEF VAR LD_TaxCost      AS DEC   NO-UNDO.
DEF VAR LI_StpFrq       AS INT   NO-UNDO.
DEF VAR LI_TaxFrq       AS INT   NO-UNDO.
DEF VAR LD_CnclDate     AS DATE  NO-UNDO.

DEF VAR LL_Floating     AS LOG   NO-UNDO.
DEF VAR LD_OldSAR       AS DEC   NO-UNDO.
DEF VAR LL_Facultative  AS LOG   NO-UNDO.
DEF VAR LC_AcDocNo      AS CHAR  NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LD_RoundUp      AS DEC   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LL_WHOnAgent    AS LOG   NO-UNDO.
DEF VAR LC_Program      AS CHAR  NO-UNDO.
DEF VAR LL_RIAmendment  AS LOG   NO-UNDO.

IF LOOKUP(GC_CoDir, "Nisr") > 0 THEN
   ASSIGN LD_RoundUp = 0 
          LI_LCDec   = 3.
ELSE
   ASSIGN LD_RoundUp = 0.49
          LI_LCDec   = 0.

ASSIGN LD_DownPaymFC = 0
       LD_DownPaymLC = 0
       LL_RIAmendment = no.
IF NUM-ENTRIES(POLCOM.OtherData) > 5 THEN
   LL_RIAmendment = (ENTRY(5,POLCOM.OtherData) = "RI").
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-C/Y".
  ASSIGN LC_PolCurCode = ENTRY(2,LC_Work)
         LI_CurDec     = INTEGER(ENTRY(3,LC_Work))
         LI_WORK       = (POLCOM.Policy_Seq MODULO 100)
         LL_NewPolicy  = no
         LL_Amendment  = (LI_Work > 0)
         LL_Renewal    = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
         LL_Proposal   = (POLCOM.Rec_Type = "0")
         LD_CYDate     = (IF LL_Proposal  THEN TODAY ELSE POLCOM.Issued)
         LL_Facultative = no.
  RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

  IF PRODUCT.Category = "M" THEN
     ASSIGN LL_Renewal = no.
              
  /* Get Rounding Data */
  IF POLCOM.Src_of_Bus = "1" THEN
     ASSIGN LI_RoundUp = 0
            LI_RoundLC = 0.
  ELSE DO:
    /* LC_Work = "01".
     insur\GetRound.i LC_WORK         LI_RoundLC
     insur\GetRound.i POLCOM.Cur_Code LI_RoundUp */
    ASSIGN LI_RoundUP = POLCOM.RoundTo
           LI_RoundLC = POLCOM.RoundTo.
    IF POLCOM.Cur_Code <> "01" THEN LI_RoundLC = 1.
  END.

/* SYSENV */
  RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-SYSENV-C/Y".
  ASSIGN LC_CCurCode = ENTRY(2,LC_Work).
  RUN lib\GetCYRat.p (LD_CYDate, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
  ASSIGN LD_1CopyLC   = SYSENV.LC_Fxd_Stp
         LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
         LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
         LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
         LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1")).

/* PRODUCT */
  RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-PRODUCT-C/Y".
  FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE BRANCH THEN RETURN "NO-BRANCH".
  LC_SubJournal = BRANCH.Sub_Journal.
  
/* PRODSTR */
  FIND FRQCHG WHERE FRQCHG.Frq_Strategy = PRODSTR.Frq_Strategy 
                AND FRQCHG.Cur_Code     = POLCOM.Cur_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE FRQCHG THEN RETURN "NO-FRQCHG".
  {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
  {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}  

/************ Issue Policy/Amendment *********************************/

ISSUE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON ENDKEY UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON STOP   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON QUIT   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK:

   FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE POLGEN THEN DO:
      IF LOCKED POLGEN THEN
         UNDO ISSUE-BLOCK, RETURN "GEN-LOCKED".
      UNDO ISSUE-BLOCK, RETURN "GEN-MISSING".
   END.
   IF POLCOM.Src_of_Bus = "0" AND
      PRODUCT.Open_Cover THEN DO:
      FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLSMA THEN UNDO ISSUE-BLOCK, RETURN "NO-POLSMA".
      ASSIGN LL_Floating = (POLSMA.OpenCover = "2").
   END.

   IF PRODUCT.Open_Cover THEN DO:
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type   = "1"
                      AND B-POLCOM.Product    = POLCOM.Product
                      AND B-POLCOM.Policy_No  = POLCOM.Policy_No
                      AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq
                    EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   END.
   ELSE DO:
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type   = "1"
                      AND B-POLCOM.Product    = POLCOM.Product
                      AND B-POLCOM.Policy_No  = POLCOM.Policy_No
                    EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   END.
   IF NOT AVAILABLE B-POLCOM THEN
      UNDO ISSUE-BLOCK, RETURN "POLREC-MISSING".
         
   ASSIGN B-POLCOM.Rec_Type = "2"                 /* History Record */
          LI_EndorsNo       = POLGEN.End_SeqGen + 1
          POLGEN.End_SeqGen = LI_EndorsNo
          LI_PolYear        = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
          LI_PolYear        = (IF PRODUCT.Category = "M" THEN 1 ELSE LI_PolYear)
          LC_SubType        = "1"                /* Amendment  */
          LD_Inception      = POLCOM.EndInception
          LD_Expiry         = (IF PRODUCT.Category = "M" THEN POLCOM.Expiry ELSE POLCOM.Next_Premium)
          LD_Issued         = TODAY.
   IF POLCOM.Src_of_Bus = "0" AND
      LI_PolYear > 1 THEN DO:
      ASSIGN LD_ComRate = 
                (IF LI_PolYear <= (POLCOM.Com2_Period + 1)
                    THEN POLCOM.Com2_Rate
                    ELSE (IF LI_PolYear <= (POLCOM.Com2_Period + POLCOM.Com3_Period + 1)
                             THEN POLCOM.Com3_Rate
                             ELSE 0))
             LD_IntComRate = (IF LI_PolYear = 1
                                 THEN POLCOM.IntrodCom[1] 
                                 ELSE POLCOM.IntrodCom[2]).
   END.
   ELSE DO:
      ASSIGN LD_ComRate    = POLCOM.Com1_Rate
             LD_IntComRate = POLCOM.IntrodCom[1].
   END.

   IF LL_Renewal THEN
      ASSIGN B-POLCOM.Status_Code = "X"              /* Expired */
             B-POLCOM.Status_Date = B-POLCOM.Expiry
             /* Issue Date calculated by Renewal Process */
             LD_Issued            = POLCOM.Issued
             LD_Issued            = TODAY.

   /******* Update R/I Cessions ****************************/
   FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                      AND CESSION.Policy_No = POLCOM.Policy_No
                      AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                      AND CESSION.Rec_Type  < "2" NO-LOCK:
       ASSIGN LR_RECID = RECID(CESSION).
       FIND B-CESSION WHERE RECID(B-CESSION) = LR_RECID
                      EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
       IF NOT AVAILABLE B-CESSION THEN DO:
          IF LOCKED B-CESSION THEN
             UNDO ISSUE-BLOCK, RETURN "CESSION-LOCKED".
          UNDO ISSUE-BLOCK, RETURN "CESSION-MISSING".
       END.
       ASSIGN B-CESSION.Rec_Type   = "1"                /* Policy */
              B-CESSION.Created_On = TODAY
              B-CESSION.EndorsNo   = LI_EndorsNo.
       IF NOT product.alproduct THEN DO:
           RUN CheckCession.
           IF RETURN-VALUE <> "" THEN DO:
              UNDO ISSUE-BLOCK, RETURN "CESSION-PRM-UNKNOWN".
           END.
       END.
       IF LL_Floating THEN DO:
          /* Update Floating O/C Total Utilization */
          ASSIGN POLSMA.SumAtRisk = B-CESSION.Sum_at_Risk.
          RELEASE POLSMA.
          FIND POLSMA WHERE POLSMA.Pol_SerNo = B-POLCOM.Pol_SerNo
                      NO-LOCK NO-ERROR.
          IF NOT AVAILABLE POLSMA THEN UNDO ISSUE-BLOCK, RETURN "NO-AMD-POLSMA".
          ASSIGN LD_OldSAR = POLSMA.SumAtRisk.
          FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Proposal 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE POLSMA THEN UNDO ISSUE-BLOCK, RETURN "NO-ORG-POLSMA".
          ASSIGN POLSMA.TotalUsed = POLSMA.TotalUsed + B-CESSION.Sum_at_Risk
                                                     - LD_OldSAR
                 B-CESSION.NetPremium = 0.
       END.
       FIND B-CESSION WHERE RECID(B-CESSION) = LR_RECID NO-LOCK NO-ERROR.
          
   END.

   /******* Update POLCOM Record ****************************/
   ASSIGN POLCOM.Endors_No   = LI_EndorsNo
          POLCOM.Rec_Type    = "1"               /* Policy */
          POLCOM.Issued      = LD_Issued
          POLCOM.Status_Code = "I"               /* Issued */
          POLCOM.Status_Date = TODAY
          POLCOM.UWLevel     = LI_UWLevel
          POLCOM.User_No     = GI_UserNo
          POLCOM.Proposal    = (IF POLCOM.Proposal > 90000000
                                   THEN 0 ELSE POLCOM.Proposal)
          LI_PolicyNo        = POLCOM.Policy_No.


    IF product.alproduct THEN ASSIGN polcom.inception = b-polcom.inception.
   /* Alp Product   */
   {insur\alpAmend.i}

   IF lFleetMbr THEN DO:
      FOR EACH FLEETDET WHERE FLEETDET.Rec_Type = "1"
                          AND FLEETDET.Product = POLCOM.Product
                          AND FLEETDET.Policy_No = POLCOM.Policy_No:
          ASSIGN FLEETDET.Rec_Type = "2".
      END.
      FOR EACH FLEETDET WHERE FLEETDET.Rec_Type = "0"
                          AND FLEETDET.Product = POLCOM.Product
                          AND FLEETDET.Policy_No = POLCOM.Policy_No:
          ASSIGN FLEETDET.Rec_Type = "1".
      END.
   END.

   /******* UPDATE INSUREDS (if applicable) **********************/
   IF POLCOM.InsPIN > 0 AND
      NOT lMainFleet THEN DO:
      /* Is it a Medical Individual Plan?
         - If so, then Create Insureds from MSMADEP,
         - Else Create 1 Record from POLCOM.InsPIN */
      IF CAN-FIND (FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                                   AND MSMADEP.Policy_No = POLCOM.Pol_SerNo) THEN DO:
         FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                            AND MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK:
             FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                            AND INSURED.Policy_No = POLCOM.Policy_No
                            AND INSURED.PIN       = MSMADEP.PIN NO-ERROR.
             IF AVAILABLE INSURED THEN DO:
                IF MSMADEP.Cancelled THEN 
                   INSURED.InsStatus = "2".                 /* Not Covered */
                NEXT.
             END.
             CREATE INSURED.
             ASSIGN INSURED.Product   = POLCOM.Product
                    INSURED.Policy_No = POLCOM.Policy_No
                    INSURED.PIN       = MSMADEP.PIN
                    INSURED.CertNo    = 0
                    INSURED.Dep_no    = MSMADEP.Dep_no
                    INSURED.InsStatus = "1".                /* Covered */
         END.
      END.
      ELSE DO:
         IF LOOKUP(Product.TemplateCode,"TRV,PAG")> 0 THEN DO:
             ASSIGN LC_Program = "Insur\CreateInsured.p"
                    LC_Program = GetProgram(LC_Program,Gl_Develop).
             RUN VALUE(LC_Program)(BUFFER Product, BUFFER Polcom).
             IF RETURN-VALUE <> "" THEN UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
         END.
         ELSE DO :
             IF B-POLCOM.InsPIN <> POLCOM.InsPIN THEN DO:
                FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                               AND INSURED.Policy_No = POLCOM.Policy_No
                               AND INSURED.PIN       = B-POLCOM.InsPIN NO-ERROR.
                IF AVAILABLE INSURED THEN
                   INSURED.InsStatus = "2".                 /* Not Covered */
                FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                               AND INSURED.Policy_No = POLCOM.Policy_No
                               AND INSURED.PIN       = POLCOM.InsPIN 
                               NO-WAIT NO-ERROR.
                IF NOT AVAILABLE INSURED THEN DO:
                    CREATE INSURED.
                    ASSIGN INSURED.Product   = POLCOM.Product
                           INSURED.Policy_No = POLCOM.Policy_No
                           INSURED.PIN       = POLCOM.InsPIN
                           INSURED.CertNo    = 0
                           INSURED.Dep_no    = 0.
                END.
                ASSIGN INSURED.InsStatus = "1".                /* Covered */
             END.
    
             IF PRODUCT.ALPRODUCT THEN DO:
                FOR EACH ALPINS WHERE POL_SERNO = B-POLCOM.POL_SERNO NO-LOCK,
                    EACH INSURED WHERE INSURED.Product   = B-POLCOM.Product
                                   AND INSURED.Policy_No = B-POLCOM.Policy_No
                                   AND INSURED.PIN       = alpins.pin /*B-POLCOM.InsPIN*/:
                    ASSIGN INSURED.InsStatus = "2".    /* Not Covered */
                END.
                FOR EACH ALPINS WHERE POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
                    FIND INSURED WHERE INSURED.Product = POLCOM.Product
                                   AND INSURED.Policy_No = POLCOM.Policy_No
                                   AND INSURED.PIN       = alpins.pin /*B-POLCOM.InsPIN*/
                                   NO-WAIT NO-ERROR.
                    IF NOT AVAILABLE INSURED THEN DO:
                        CREATE INSURED.
                        ASSIGN INSURED.Product   = POLCOM.Product
                               INSURED.Policy_No = POLCOM.Policy_No
                               INSURED.PIN       = alpins.pin
                               INSURED.CertNo    = 0
                               INSURED.Dep_no    = 0.
                    END.
                    ASSIGN INSURED.InsStatus = "1".                /* Covered */
                END.
             END. /*if ALP*/
         END.
      END. /*last end */
   END.
   IF NOT lMainFleet THEN DO:
      RUN insur\prod\UPolSMA.p (BUFFER POLCOM, BUFFER PRODUCT).
   END.
   
   /******* UPDATE FACULTATIVE Cessions if Any *******************/
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                     AND FACESS.FCStatus  = "3":    /* Confirmed */
       ASSIGN LL_Facultative    = yes
              FACESS.FCStatus   = "5"                  /* Issued */
              FACESS.StatusDate = TODAY.
       IF LL_Floating THEN       /* Nabil - Could be NOT LL_Floating!!! */
          ASSIGN FACESS.CededPrem = 0.
   END.

   /******* Created SUBFYL Record ********************/
   ASSIGN LC_Collector = (IF POLCOM.Col_Code = ""
                             THEN "%" + POLCOM.Agt_Code
                             ELSE POLCOM.Col_Code).
   CASE POLCOM.Pay_Mode:
        WHEN "A" THEN DO:                /* in Account  */
             ASSIGN LC_SubStatus = "P"          /* Paid     */
                    LC_PaidIn    = "A".         /* In A/c   */
         END.
        WHEN "K" THEN DO:                /* Credit Card */
             FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.ACC_PIN
                            AND CRCARDS.CC_Seq = POLCOM.CC_Seq NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CRCARDS THEN DO:
                UNDO ISSUE-BLOCK, RETURN "C/CARD-MISSING".
             END.
             ASSIGN LC_SubStatus = "U"          /* Unpaid  */
                    LC_PaidIn    = "K"          /* Crd/Card */
                    LC_Collector = "_" + CRCARDS.CC_ID.
         END.
        WHEN "B" THEN DO:                /* Bank Order  */
             FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
             IF NOT AVAILABLE BANKS THEN DO:
                UNDO ISSUE-BLOCK, RETURN "BANK-ORDER-BDL".
             END.
             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                    LC_PaidIn    = "0"          /* n/a      */
                    LC_Collector = "$" + STRING(BANKS.BankNo,"999") +
                                         STRING(POLCOM.Acc_PIN_Seq,"999").
         END.
        OTHERWISE DO:
             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                    LC_PaidIn    = "0".         /* n/a      */
         END.
   END CASE. 

   CREATE SUBFYL.
   ASSIGN SUBFYL.Sub_Type    = ""
          SUBFYL.Product     = GC_UserID
          SUBFYL.Policy_No   = - GI_USerNo
          SUBFYL.Endors_No   = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
          SUBFYL.Sub_SerNo   = SUBFYL.Endors_No.
   
   GET-SUBSERNO:
   REPEAT:
      FIND LAST B-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
      LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
      ASSIGN SUBFYL.Sub_SerNo = LI_SubSerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND
         LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
   END.
   ASSIGN SUBFYL.Sub_Type    = LC_SubType
          SUBFYL.Product     = POLCOM.Product
          SUBFYL.Policy_No   = LI_PolicyNo
          SUBFYL.Endors_No   = LI_EndorsNo
          SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
          SUBFYL.Cur_Code    = POLCOM.Cur_Code
          SUBFYL.Src_of_Bus  = POLCOM.Src_of_Bus
          SUBFYL.PIN         = POLCOM.PIN
          SUBFYL.Inception   = LD_Inception
          SUBFYL.Expiry      = LD_Expiry
          SUBFYL.Issued      = LD_Issued
          SUBFYL.Is_Issued   = (IF LD_Issued > TODAY THEN no ELSE yes)
          SUBFYL.Sub_Journal = LC_SubJournal
          SUBFYL.Sub_Status  = LC_SubStatus
          SUBFYL.Acc_Dest    = PRODUCT.Acc_Dest
          SUBFYL.Agt_Code    = POLCOM.Agt_Code
          SUBFYL.IntrodAgt   = POLCOM.IntrodAgt
          SUBFYL.Com_Rate    = LD_ComRate
          SUBFYL.IntrodComRate = LD_IntComRate
          SUBFYL.Paid_in     = LC_PaidIn
          SUBFYL.Pay_Frq     = POLCOM.Pay_Frq
          SUBFYL.Pay_Mode    = POLCOM.Pay_Mode
          SUBFYL.Who_Pays    = POLCOM.Who_Pays
          SUBFYL.Acc_PIN     = POLCOM.Acc_PIN 
          SUBFYL.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
          SUBFYL.CC_Seq      = POLCOM.CC_Seq
          SUBFYL.AgencyNo    = POLCOM.AgencyNo.

   ASSIGN LL_TaxExempt = POLCOM.Computation
          LL_StpExempt = POLCOM.StpExempt
          LL_FxdStpExempt = (GC_CoDir <> "ADIR")
          LD_StpRate   = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
          LD_TaxRate   = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
          LC_PayFrq    = SUBFYL.Pay_Frq
          LD_FPremFrom = SUBFYL.Inception.

   ASSIGN LD_NetFirst = DECIMAL(ENTRY(1,POLCOM.EndPrem))
          LD_CnclDate = POLCOM.EndInception
          LD_NetLC    = ROUND((LD_NetFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
          LD_DiscountFC = 0
          LD_FixedFirst = (IF LL_StpExempt AND LL_FxdStpExempt THEN 0 ELSE POLCOM.Fixed_Stamps)
          LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt
                              THEN 0 
                              ELSE (POLCOM.Nbr_Copies * LD_1CopyLC)).
   IF NUM-ENTRIES(POLCOM.EndPrem) > 1 THEN
      ASSIGN LD_CnclDate = DATE(ENTRY(2,POLCOM.EndPrem)).
      
   /* MESSAGE POLCOM.EndPrem. */
   
   IF POLCOM.Src_of_Bus = "0" THEN          /* Direct Business */
      ASSIGN LD_ChargesFirst = ROUND(LD_NetFirst * POLCOM.ChargesPct / 100, LI_CurDec)
             LD_CostFirst    = POLCOM.Policy_Cost
             LD_ChargesLC    = ROUND((LD_ChargesFirst    * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
             LD_CostLC       = ROUND((POLCOM.Policy_Cost * LD_PolCurRate) + LD_RoundUp, LI_LCDec).
   ELSE
      ASSIGN LD_ChargesFirst = 0
             LD_CostFirst    = 0
             LD_ChargesLC    = 0
             LD_CostLC       = 0.


      /* Added by toufic to set GRPMBSI as Issued for the Premium / Cover Request */
   IF PRODUCT.Category = "H" AND NOT PRODUCT.Group_Pol THEN DO:
       FOR EACH GRPMBSI WHERE GRPMBSI.Grp_SerNo = POLCOM.Pol_SerNo EXCLUSIVE-LOCK:
           IF LOCKED GRPMBSI THEN DO:
               UNDO ISSUE-BLOCK, RETURN "Cover Record is Locked".
           END.
           ASSIGN
               GRPMBSI.BordNo     = POLCOM.Endors_No
               GRPMBSI.Issued = SUBFYL.Issued.
       END.
   END.
      /***************************************************************************/

   IF LL_RIAmendment THEN DO:
      ASSIGN LD_NetFirst = 0
             LD_NetLC = 0
             LD_ChargesFirst = 0
             LD_CostFirst    = 0
             LD_ChargesLC    = 0
             LD_CostLC       = 0
             LD_FixedFirst = (IF LL_StpExempt AND LL_FxdStpExempt 
                                 THEN 0 
                                 ELSE ROUND(POLCOM.Fixed_Stamps / POLCOM.Nbr_Copies, LI_CurDec))
             LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt
                                 THEN 0 
                                 ELSE (1 * LD_1CopyLC))
             SUBFYL.Pay_Mode    = "C"   /* Cash */
             SUBFYL.Who_Pays    = "3"   /* 3rd Party */
             SUBFYL.Acc_PIN     = GI_CoPIN
             SUBFYL.Acc_PIN_Seq = 0
             SUBFYL.CC_Seq      = 0
             LC_SubStatus       = "U"
             SUBFYL.Sub_Status  = LC_SubStatus
             LI_RoundUp = 0.
      END.

   IF LD_NetFirst < 0 THEN DO:

      RUN lib\NegPrem.p (POLCOM.Src_of_Bus, 
                         POLCOM.Cur_Code, 
                         LD_NetFirst, 
                         INPUT-OUTPUT LD_ChargesFirst, 
                         LD_CostFirst,
                         INPUT-OUTPUT LD_FixedFirst,
                         LD_StpRate,
                         LD_TaxRate,
                         LI_RoundUp,
                         TODAY,
                         LD_CnclDate,           /* Date of Cancelled Premium */
                         LI_StpFrq,                /* Stamps Declaration Frq */
                         LI_TaxFrq,                /* Tax    Declaration Frq */
                         OUTPUT  LD_StampsFirst,
                         OUTPUT  LD_TaxFirst,
                         OUTPUT  LD_StpCost,
                         OUTPUT  LD_TaxCost,
                         OUTPUT  LD_TotalFirst).
      IF GC_CoDir = "Nisr" THEN
         ASSIGN LD_TotalFirst  = LD_TotalFirst - LD_StampsFirst
                LD_StampsFirst = 0.
      ASSIGN SUBFYL.Sub_Type   = "7"              /* Cancellation */
             LC_SubType        = "7"
             LD_StampsFirst    = LD_StampsFirst + LD_StpCost
             LD_TaxFirst       = LD_TaxFirst    + LD_TaxCost
             SUBFYL.FC_StpCost = LD_StpCost
             SUBFYL.FC_TaxCost = LD_TaxCost
             LD_ChargesLC = ROUND((LD_ChargesFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec).
      IF POLCOM.Cur_Code = "01" THEN DO:
         ASSIGN LD_NetLC      = LD_NetFirst
                LD_ChargesLC  = LD_ChargesFirst
                LD_CostLC     = LD_CostFirst
                LD_FixedLC    = LD_FixedFirst
                LD_StampsLC   = LD_StampsFirst
                LD_TaxLC      = LD_TaxFirst
                LD_TotalLC    = LD_TotalFirst
                SUBFYL.LC_StpCost = LD_StpCost
                SUBFYL.LC_TaxCost = LD_TaxCost.
      END.
      ELSE DO:
         RUN lib\NegPrem.p (POLCOM.Src_of_Bus,
                         "01",
                         LD_NetLC, 
                         INPUT-OUTPUT LD_ChargesLC, 
                         LD_CostLC,
                         INPUT-OUTPUT LD_FixedLC,
                         LD_StpRate,
                         LD_TaxRate,
                         LI_RoundLC,
                         TODAY,
                         LD_CnclDate,           /* Date of Cancelled Premium */
                         LI_StpFrq,                /* Stamps Declaration Frq */
                         LI_TaxFrq,                /* Tax    Declaration Frq */
                         OUTPUT  LD_StampsLC,
                         OUTPUT  LD_TaxLC,
                         OUTPUT  LD_StpCost,
                         OUTPUT  LD_TaxCost,
                         OUTPUT  LD_TotalLC).
         IF GC_CoDir = "Nisr" THEN
            ASSIGN LD_TotalLC  = LD_TotalLC - LD_StampsLC
                   LD_StampsLC = 0.
         ASSIGN SUBFYL.LC_StpCost = LD_StpCost
                SUBFYL.LC_TaxCost = LD_TaxCost
                LD_StampsLC       = LD_StampsLC + LD_StpCost
                LD_TaxLC          = LD_TaxLC    + LD_TaxCost.
      END.
   END.
   ELSE DO:
      ASSIGN LD_TaxCost = 0
             LD_StpCost = 0.
      IF LL_RIAmendment THEN DO:
         ASSIGN LD_ChargesFirst = 0
                LD_CostFirst    = 0
                LD_ChargesLC    = 0
                LD_CostLC       = 0
                LD_FixedFirst = (IF LL_StpExempt AND LL_FxdStpExempt 
                                    THEN 0 
                                    ELSE ROUND(POLCOM.Fixed_Stamps / POLCOM.Nbr_Copies, LI_CurDec))
                LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt
                                    THEN 0 
                                    ELSE (1 * LD_1CopyLC))

                SUBFYL.Pay_Mode    = "C"   /* Cash */
                SUBFYL.Who_Pays    = "3"   /* 3rd Party */
                SUBFYL.Acc_PIN     = GI_CoPIN
                SUBFYL.Acc_PIN_Seq = 0
                SUBFYL.CC_Seq      = 0
                LC_SubStatus       = "U"
                SUBFYL.Sub_Status  = LC_SubStatus
                LI_RoundUp = 0.
      END.
      RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                         POLCOM.Cur_Code, 
                         LD_NetFirst, 
                         INPUT-OUTPUT LD_ChargesFirst, 
                         LD_CostFirst,
                         LD_FixedFirst,
                         LD_StpRate,
                         LD_TaxRate,
                         LI_RoundUp,
                         OUTPUT  LD_StampsFirst,
                         OUTPUT  LD_TaxFirst,
                         OUTPUT  LD_TotalFirst).
      IF POLCOM.Cur_Code = "01" THEN 
         ASSIGN LD_NetLC      = LD_NetFirst
                LD_ChargesLC  = LD_ChargesFirst
                LD_CostLC     = LD_CostFirst
                LD_FixedLC    = LD_FixedFirst
                LD_StampsLC   = LD_StampsFirst
                LD_TaxLC      = LD_TaxFirst
                LD_TotalLC    = LD_TotalFirst.
      ELSE DO:
         ASSIGN LD_ChargesLC = ROUND((LD_ChargesFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec).
         RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                         "01",
                         LD_NetLC, 
                         INPUT-OUTPUT LD_ChargesLC, 
                         LD_CostLC,
                         LD_FixedLC,
                         LD_StpRate,
                         LD_TaxRate,
                         LI_RoundLC,
                         OUTPUT  LD_StampsLC,
                         OUTPUT  LD_TaxLC,
                         OUTPUT  LD_TotalLC).
        END.
      END.

   IF POLCOM.Disc_Type > "1" THEN DO:     /* Compute Discount */
      ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1).
      IF POLCOM.Disc_Type = "3" OR    /* Renewable Discount */
         (POLCOM.Disc_Type = "2" AND LI_Work = 1) THEN DO:
         ASSIGN LD_DiscountFC = ROUND(LD_NetFirst * POLCOM.Disc_Pct / 100, 0).
         IF LD_DiscountFC > 0 THEN
            LD_DiscountFC = MINIMUM(LD_DiscountFC, LD_NetFirst).
         ELSE
            LD_DiscountFC = MAXIMUM(LD_DiscountFC, LD_NetFirst).
      END.
   END.  
   
   ASSIGN SUBFYL.Discount    = LD_DiscountFC
          SUBFYL.AddDiscount = 0
          SUBFYL.FC_Net      = LD_NetFirst
          SUBFYL.FC_Charges  = LD_ChargesFirst - PD_WHAmtFC
          SUBFYL.FC_Cost     = LD_CostFirst
          SUBFYL.FC_Fixed    = LD_FixedFirst
          SUBFYL.FC_Stamps   = LD_StampsFirst
          SUBFYL.FC_Tax      = LD_TaxFirst
          SUBFYL.FC_Total    = LD_TotalFirst   - PD_WHAmtFC
          SUBFYL.LC_Net      = LD_NetLC
          SUBFYL.LC_Charges  = LD_ChargesLC    - PD_WHAmtLC
          SUBFYL.LC_Cost     = LD_CostLC
          SUBFYL.LC_Fixed    = LD_FixedLC
          SUBFYL.LC_Stamps   = LD_StampsLC
          SUBFYL.LC_Tax      = LD_TaxLC
          SUBFYL.LC_Total    = LD_TotalLC      - PD_WHAmtLC
          SUBFYL.PrmRefDate  = LD_CnclDate.

   {insur\AddStamps.i}

   IF GC_Codir = "SNA" AND
      (SUBFYL.FC_Total > 0 AND
       (POLCOM.Pay_Mode = "K" OR
        POLCOM.Pay_Mode = "B")) THEN DO:
       ASSIGN LC_SubStatus = "W"
              SUBFYL.Sub_Status = "W".
   END.
   
   CREATE UNPAID.
   ASSIGN UNPAID.ReferCode     = (IF LC_SubType = "7" THEN "REF#" ELSE "POL#")
          UNPAID.SerialNo      = LI_SubSerNo
          UNPAID.Product       = POLCOM.Product
          UNPAID.Policy_No     = POLCOM.Policy_No
          UNPAID.ReferNo       = POLCOM.Pol_SerNo
          UNPAID.PIN           = SUBFYL.Acc_PIN 
          UNPAID.PINSeq        = SUBFYL.Acc_PIN_Seq
          UNPAID.Agt_Code      = POLCOM.Agt_Code
          UNPAID.DueDate       = SUBFYL.Issued
          UNPAID.Discount      = SUBFYL.Discount
          LD_DiscountLC        = ROUND((SUBFYL.Discount * LD_PolCurRate), LI_LCDec)
          /* Collector Based on Mode of Payment */
          UNPAID.CollectorCode = LC_Collector
          UNPAID.Col_Code      = POLCOM.Col_Code
          UNPAID.Cur_Code      = POLCOM.Cur_Code
          UNPAID.TotalFC       = SUBFYL.FC_Total
          UNPAID.TotalLC       = SUBFYL.LC_Total
          UNPAID.DiffXchng     = 0.


   RUN SetIssueTime.
    
   CASE SUBFYL.Sub_Status:
        WHEN "P" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = UNPAID.TotalFC - SUBFYL.Discount
                    UNPAID.PaidLC      = UNPAID.TotalLC - LD_DiscountLC
                    UNPAID.UnclearedFC = 0 
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = "P".
         END.
        WHEN "W" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = SUBFYL.FC_Total - SUBFYL.Discount
                    UNPAID.PaidLC      = SUBFYL.LC_Total - LD_DiscountLC
                    UNPAID.UnclearedFC = SUBFYL.FC_Total - SUBFYL.Discount
                    UNPAID.UnclearedLC = SUBFYL.LC_Total - LD_DiscountLC
                    UNPAID.Prm_Status  = (IF UNPAID.TotalFC = 0 
                                             THEN "P" 
                                             ELSE (IF UNPAID.TotalFC <> 0 
                                                      THEN "W" ELSE "U")).

         END.
        OTHERWISE DO:
             ASSIGN UNPAID.PaidDate    = ?
                    UNPAID.PaidFC      = 0
                    UNPAID.PaidLC      = 0
                    UNPAID.UnclearedFC = 0
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = (IF UNPAID.TotalFC = 0 THEN "P" ELSE "U").
         END.
   END CASE.      
   /************ Comput allocation amt ***************/
   IF PRODUCT.ALPRODUCT THEN DO:
      {INSUR\ALPPRMAMD.I}
      IF NOT LRTRN THEN UNDO ISSUE-BLOCK, RETURN "ALP AMENDMENT PREMIUM ERROR - " + RETURN-VALUE.
   END.

   /****** IF PAID CREATE COMFYL Record ***********************/
   IF UNPAID.Prm_Status = "P" AND 
      SUBFYL.Is_Issued        AND
      SUBFYL.Com_Rate <> 0    AND
      SUBFYL.FC_Net   <> 0    THEN DO:
      ASSIGN SUBFYL.Sub_Status = "P".
      RUN insur\CrSubCom.p (BUFFER POLCOM, 
                            BUFFER SUBFYL,
                            BUFFER PRODUCT,
                            BUFFER PRODSTR).
      IF RETURN-VALUE <> "" THEN DO:
         LC_WORK = RETURN-VALUE.
         UNDO ISSUE-BLOCK, RETURN LC_WORK.
      END.
   END.

   /****** Create Accounting Document *************************/        
   IF SUBFYL.Is_Issued THEN DO:
      RUN insur\GSubAcc.p (BUFFER POLCOM, 
                           BUFFER SUBFYL,
                           BUFFER PRODUCT,
                           LD_DownPaymFC,
                           LD_DownPaymLC,
                           OUTPUT LR_DocRecID).
      IF RETURN-VALUE <> "" THEN DO:
         ASSIGN LC_WORK = RETURN-VALUE.
         UNDO ISSUE-BLOCK, RETURN LC_WORK.
      END.
      /* SNA: NO ACCOUNTING FOR FACULTATIVE IF ALP */
      IF LL_Facultative AND NOT (GC_CODIR = "SNA" AND PRODUCT.ALPRODUCT) THEN DO:
         FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_DocRecID NO-LOCK NO-ERROR.
         IF NOT AVAILABLE GLDOCHDR THEN DO:
            UNDO ISSUE-BLOCK, RETURN "NEW-DOC-NOT-FOUND".
         END.
         LC_AcDocNo = GLDOCHDR.Fiscal_Year + "/" + STRING(GLDOCHDR.Station_No,"99") + "/" + 
                      TRIM(STRING(GLDOCHDR.Doc_No,">>>>>>>9")).
         FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                           AND FACESS.FCStatus  = "5":    /* Issued */
             ASSIGN FACESS.DocNo = LC_AcDocNo.
         END.
      END.
      LL_WHOnAgent = no.
      IF PD_WHAmtFC <> 0 THEN DO:   /* Generate Stamps & Taxes Document */
         ASSIGN LL_WHOnAgent = (PC_Refund = "1")
                LC_Program = GetProgram("insur\GStpTax.p", GL_Develop).
         RUN VALUE(LC_Program) (BUFFER SUBFYL, 
                                BUFFER PRODUCT,
                                BUFFER SYSENV,
                                PD_WHAmtFC, 
                                PD_WHAmtLC,
                                LL_WHOnAgent,
                                "A",            /* Amendment */
                                OUTPUT LR_RecID).
         IF RETURN-VALUE <> "" THEN DO:
            ASSIGN LC_WORK = RETURN-VALUE.
            UNDO ISSUE-BLOCK, RETURN LC_WORK.
         END.
         /* Viviane 09/12/2005 Request # 2489 */
         IF PC_Refund = "1" OR PC_Refund = "2" THEN DO: /* On Company's or Agent's account */
            FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_RECID NO-LOCK NO-ERROR.
            IF NOT AVAIL GLDOCHDR THEN DO:
                ASSIGN LC_WORK = "GLDOCHDR Not Found".
                UNDO ISSUE-BLOCK, RETURN LC_WORK.
            END.
            CREATE POLSPCL.
            ASSIGN POLSPCL.Pol_Serno   = SUBFYL.Pol_SerNo
                   POLSPCL.RecType     = "RF"
                   POLSPCL.RecNo       = 1
                   POLSPCL.UserDefined = YES
                   POLSPCL.Details     = TRIM(PC_Refund) + "," + TRIM(GLDOCHDR.Fiscal_Year) 
                                                         + "," + TRIM(STRING(GLDOCHDR.Station_No, "9999"))
                                                         + "," + TRIM(STRING(GLDOCHDR.Doc_No, ">>>>>>9")).
         END.
         /* Viviane 09/12/2005 Request # 2489 (end) */
      END.

      IF LL_WHOnAgent THEN DO:
         LC_Program = GetProgram("insur\CrStpTax.p", GL_Develop).
         RUN VALUE(LC_Program) (BUFFER SUBFYL, 
                                PD_WHAmtFC, 
                                PD_WHAmtLC).
         IF RETURN-VALUE <> "" THEN DO:
            ASSIGN LC_WORK = RETURN-VALUE.
            UNDO ISSUE-BLOCK, RETURN LC_WORK.
         END.
         RUN DumpRefund.
      END.

      /****** Create DOCPRINT Record *************************/        
      RUN insur\CrPrnDoc.p (BUFFER POLCOM,
                            "01",         /* Policy/Amendment */
                            SUBFYL.Sub_SerNo,
                            "").
   END.
      
END. /* ISSUE-BLOCK */
RETURN "".
PROCEDURE SetIssueTime:
    FIND CODES WHERE CODES.Tbl_Name = "_TPAProducts"
                 AND CODES.CODE     = POLCOM.Product NO-LOCK NO-ERROR.
    IF NOT AVAIL CODES THEN RETURN "".

    CREATE POLSPCL.
    ASSIGN
        POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
        POLSPCL.RecType     = "EDI"
        POLSPCL.RecNo       = 0
        POLSPCL.UserDefined = FALSE
        POLSPCL.Details     = STRING(TODAY,"99/99/9999") + "|" + STRING(TIME).

    RETURN "".

END.


PROCEDURE DumpRefund:
OUTPUT TO VALUE(GC_Dir + "StpTax.prn") PAGED PAGE-SIZE 60.
   FIND COMFILE WHERE COMFILE.Agt_Code = SUBFYL.Agt_Code
                  AND COMFILE.ComValue = (YEAR(TODAY) * 100) + MONTH(TODAY)
                  AND COMFILE.Cur_Code = SUBFYL.Cur_Code
                  AND COMFILE.RecType  = "4"
                  AND COMFILE.ComSerNo = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
   DISPLAY "COMFILE RECORD:" SKIP(1)
      WITH FRAME COM-01 DOWN NO-BOX STREAM-IO WIDTH 240.
   IF AVAILABLE COMFILE THEN
      DISPLAY COMFILE
         WITH FRAME COM-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
   ELSE
      DISPLAY "RECORD NOT FOUND!"
         WITH FRAME COM-03 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.
OUTPUT CLOSE.
RETURN "".
END PROCEDURE.

{insur\ChkRICss.i}

/* eof insur\IssueAmd.p */
