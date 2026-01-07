/*   File: insur\IssueCrt.p
  Purpose: Issue Open Cover Certificate 
    Notes: POLCOM Record is Passed with a SHARE-LOCK Status (we can update),
           Record in POLSPCL with RecType = "9"
           Pol_Seq      Meaning
           -------      -------
           0000         1st Subscription 
           00nn         Amendment #nn in year 00 of Policy
           0100         1st year Renewal
           01nn         Amendment #nn in year 01 of Policy
           yy00         yyth Renewal
           yynn         Amendment #nn in year yy of Policy
           yy99         Year yy Current Amendment
*/

DEF PARAMETER BUFFER POLCOM      FOR  POLCOM.
DEF PARAMETER BUFFER PRODUCT     FOR  PRODUCT.
DEF PARAMETER BUFFER PRODSTR     FOR  PRODSTR.
DEF PARAMETER BUFFER SYSENV      FOR  SYSENV.

{\dqprog\incl\sysvar.i}

DEF SHARED VAR LI_UWLevel AS INT NO-UNDO.
DEF SHARED VAR lMainFleet AS LOG NO-UNDO.
DEF SHARED VAR lFleetMbr AS LOG NO-UNDO.
DEF SHARED VAR cFleetMain AS CHAR NO-UNDO.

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
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LL_Work       AS LOG     NO-UNDO.
DEF VAR LD_CYDate     AS DATE    NO-UNDO.
DEF VAR LC_PolCurCode AS CHAR    NO-UNDO.
DEF VAR LD_PolCurRate AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DECIMAL NO-UNDO.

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
DEF VAR LD_Issued     AS DATE    NO-UNDO.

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
DEF VAR LC_PayFrq     AS CHAR    NO-UNDO.
DEF VAR LD_1CopyLC    AS DEC     NO-UNDO.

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
DEF VAR LC_Collector    AS CHAR  NO-UNDO.
DEF VAR LD_DownPaymFC   AS DEC   NO-UNDO.
DEF VAR LD_DownPaymLC   AS DEC   NO-UNDO.
DEF VAR LD_UnclearedFC  AS DEC   NO-UNDO.
DEF VAR LD_UnclearedLC  AS DEC   NO-UNDO.
DEF VAR LD_DiscountLC   AS DEC   NO-UNDO.
DEF VAR LL_Floating     AS LOG   NO-UNDO.
DEF VAR LL_Facultative  AS LOG   NO-UNDO.
DEF VAR LC_AcDocNo      AS CHAR  NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LD_RoundUp      AS DEC   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.

IF LOOKUP(GC_CoDir, "Nisr") > 0 THEN
   ASSIGN LD_RoundUp = 0 
          LI_LCDec   = 3.
ELSE
   ASSIGN LD_RoundUp = 0.49
          LI_LCDec   = 0.

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-C/Y".
  ASSIGN LC_PolCurCode = ENTRY(2,LC_Work)
         LI_CurDec     = INTEGER(ENTRY(3,LC_Work))
         LD_CYDate     = TODAY
         LL_Facultative = no.
  RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
  IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  
  /* Get Rounding Data */
  IF POLCOM.Src_of_Bus = "1" THEN
     ASSIGN LI_RoundUp = 0
            LI_RoundLC = 0.
  ELSE DO:
    ASSIGN LI_RoundUP = POLCOM.RoundTo
           LI_RoundLC = POLCOM.RoundTo.
    IF POLCOM.Cur_Code <> "01" THEN LI_RoundLC = 1.
  END.

/* SYSENV */
   RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN RETURN "NO-SYSENV-C/Y".
   ASSIGN LC_CCurCode = ENTRY(2,LC_Work).
   RUN lib\GetCYRat.p (LD_CYDate, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
   ASSIGN LD_1CopyLC   = SYSENV.LC_Fxd_Stp.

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
ASSIGN LL_Floating = no.

ISSUE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON ENDKEY UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON STOP   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON QUIT   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK:

   IF POLCOM.Src_of_Bus = "0" THEN DO:
      FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo 
                    AND POLSMA.SMA_No    = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLSMA THEN UNDO ISSUE-BLOCK, RETURN "NO-POLSMA".
      ASSIGN LL_Floating = (POLSMA.OpenCover = "2").
   END.

   FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE POLGEN THEN DO:
      IF LOCKED POLGEN THEN
         UNDO ISSUE-BLOCK, RETURN "GEN-LOCKED".
      UNDO ISSUE-BLOCK, RETURN "GEN-MISSING".
   END.
   ASSIGN LI_EndorsNo       = POLGEN.End_SeqGen   + 1
          POLGEN.End_SeqGen = LI_EndorsNo
          LC_SubType        = "1"                /* Amendment  */
          LD_Issued         = TODAY
          LD_Inception      = POLCOM.Inception
          LD_Expiry         = POLCOM.Expiry
          LI_PolYear        = 0
          LD_ComRate        = POLCOM.Com1_Rate
          LD_IntComRate     = POLCOM.IntrodCom[1].
          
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
       RUN CheckCession.
       IF RETURN-VALUE <> "" THEN DO:
          UNDO ISSUE-BLOCK, RETURN "CESSION-PRM-UNKNOWN".
       END.
       ASSIGN B-CESSION.Rec_Type   = "1"           /* Policy */
              B-CESSION.Created_On = TODAY
              B-CESSION.EndorsNo   = LI_EndorsNo.
       IF LL_Floating THEN DO:
          /* Update Floating O/C Total Utilization */
          ASSIGN POLSMA.SumAtRisk = B-CESSION.Sum_at_Risk.
          RELEASE POLSMA.
          FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Proposal 
                        AND POLSMA.SMA_No    = 1
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE POLSMA THEN UNDO ISSUE-BLOCK, RETURN "NO-ORG-POLSMA".
          ASSIGN POLSMA.TotalUsed = POLSMA.TotalUsed + B-CESSION.Sum_at_Risk
                 B-CESSION.NetPremium = 0.
       END.
       FIND B-CESSION WHERE RECID(B-CESSION) = LR_RECID NO-LOCK NO-ERROR.
   END.

   /******* Update POLCOM Record ****************************/
   ASSIGN POLCOM.Rec_Type    = "1"               /* Policy */
          POLCOM.Issued      = TODAY
          POLCOM.Status_Code = "I"               /* Issued */
          POLCOM.Status_Date = TODAY
          POLCOM.UWLevel     = LI_UWLevel
          POLCOM.User_No     = GI_UserNo
          LI_PolicyNo        = POLCOM.Policy_No
          POLCOM.Endors_No   = LI_EndorsNo
          POLCOM.EndInception = POLCOM.Inception.

   
   /******* UPDATE FACULTATIVE Cessions if Any *******************/
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                     AND FACESS.FCStatus  = "3":    /* Confirmed */
       ASSIGN LL_Facultative    = yes
              FACESS.FCStatus   = "5"                  /* Issued */
              FACESS.StatusDate = TODAY.
       IF LL_Floating THEN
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
             ASSIGN LC_SubStatus = "W"          /* Waiting  */
                    LC_PaidIn    = "K"          /* Crd/Card */
                    LC_Collector = "_" + CRCARDS.CC_ID.
         END.
        WHEN "B" THEN DO:                /* Bank Order  */
             FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
             IF NOT AVAILABLE BANKS THEN DO:
                UNDO ISSUE-BLOCK, RETURN "BANK-ORDER-BDL".
             END.
             ASSIGN LC_SubStatus = "W"          /* Unpaid   */
                    LC_PaidIn    = "0"          /* n/a      */
                    LC_Collector = "$" + STRING(BANKS.BankNo,"999") +
                                         STRING(POLCOM.Acc_PIN_Seq,"999").
         END.
        OTHERWISE DO:
             ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                    LC_PaidIn    = "0".         /* n/a      */
         END.
   END CASE. 

   /*** OLD CODE ***
   REPEAT:
      FIND LAST B-SUBFYL USE-INDEX SUBSER EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE B-SUBFYL THEN DO:
         IF LOCKED B-SUBFYL THEN DO:
            LL_Work = yes.
            MESSAGE "Another User is Currently Issuing a Subscription," SKIP
                    "and is Locking Resources Required to Issue Policy." SKIP(1)
                    "             Would you like to Retry?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Resources Locked by another User..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN 
               UNDO ISSUE-BLOCK, RETURN "SUBFYL-LOCKED".
            NEXT.
         END.
         LI_SubSerNo = 1.
         LEAVE.
      END.
      ELSE DO:
         LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
         LEAVE.
      END.
   END.
   *** END OF OLD CODE ***/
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
          SUBFYL.Is_Issued   = yes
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
          SUBFYL.CC_Seq      = POLCOM.CC_Seq.
   FIND LAST B-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
   RELEASE B-SUBFYL.
   ASSIGN LL_TaxExempt  = POLCOM.Computation
          LL_StpExempt  = POLCOM.StpExempt
          LD_StpRate    = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
          LD_TaxRate    = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
          LC_PayFrq     = SUBFYL.Pay_Frq
          LD_NetFrq     = POLCOM.Net_Premium
          LD_NetFirst   = LD_NetFrq
          LD_NetLC      = ROUND((LD_NetFirst * LD_PolCurRate), LI_LCDec)
          POLCOM.Net_Frq = LD_NetFrq
          LD_FixedFirst  = (IF LL_StpExempt AND LL_FxdStpExempt THEN 0 ELSE POLCOM.Fixed_Stamps)
          LD_FixedLC     = (IF LL_StpExempt AND LL_FxdStpExempt
                               THEN 0 
                               ELSE (POLCOM.Nbr_Copies * LD_1CopyLC)).

   IF POLCOM.Disc_Pct = 0 THEN
      ASSIGN LD_DiscountFC = POLCOM.DiscAmt.
   ELSE
      ASSIGN LD_DiscountFC = ROUND(LD_NetFrq * POLCOM.Disc_Pct / 100, 0).
      
   IF POLCOM.Src_of_Bus = "0" THEN DO:          /* Direct Business */
      IF LL_Floating THEN 
         ASSIGN LD_ChargesFirst = 0
                LD_CostFirst    = POLCOM.Policy_Cost
                LD_ChargesLC    = 0
                LD_CostLC       = ROUND((POLCOM.Policy_Cost * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
                LD_NetFirst     = 0
                LD_NetLC        = 0
                LD_NetFrq       = 0
                LD_DiscountFC   = 0.
      ELSE
         ASSIGN LD_ChargesFirst = ROUND(LD_NetFirst * POLCOM.ChargesPct / 100, LI_CurDec)
                LD_CostFirst    = POLCOM.Policy_Cost
                LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
                LD_CostLC       = ROUND((POLCOM.Policy_Cost * LD_PolCurRate) + LD_RoundUp, LI_LCDec).
   END.
   ELSE DO:
      ASSIGN LD_ChargesFirst = 0
             LD_CostFirst    = 0
             LD_ChargesLC    = 0
             LD_CostLC       = 0.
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
   ASSIGN SUBFYL.Discount    = MINIMUM(LD_DiscountFC, LD_NetFirst)
          SUBFYL.AddDiscount = 0
          SUBFYL.FC_Net      = LD_NetFirst
          SUBFYL.FC_Charges  = LD_ChargesFirst
          SUBFYL.FC_Cost     = LD_CostFirst
          SUBFYL.FC_Fixed    = LD_FixedFirst
          SUBFYL.FC_Stamps   = LD_StampsFirst
          SUBFYL.FC_Tax      = LD_TaxFirst
          SUBFYL.FC_Total    = LD_TotalFirst
          SUBFYL.LC_Net      = LD_NetLC
          SUBFYL.LC_Charges  = LD_ChargesLC
          SUBFYL.LC_Cost     = LD_CostLC
          SUBFYL.LC_Fixed    = LD_FixedLC
          SUBFYL.LC_Stamps   = LD_StampsLC
          SUBFYL.LC_Tax      = LD_TaxLC
          SUBFYL.LC_Total    = LD_TotalLC.

   {insur\AddStamps.i}

   CREATE UNPAID.
   ASSIGN UNPAID.ReferCode     = "POL#"
          UNPAID.SerialNo      = LI_SubSerNo
          UNPAID.Product       = POLCOM.Product
          UNPAID.Policy_No     = POLCOM.Policy_No
          UNPAID.ReferNo       = POLCOM.Pol_SerNo
          UNPAID.PIN           = POLCOM.Acc_PIN 
          UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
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
          UNPAID.DiffXchng     = 0
          UNPAID.Prm_Status    = SUBFYL.Sub_Status.

   /****** IF DOWN-PAYMENT Exists Update Unpaid Record ********/
   ASSIGN LD_DownPaymFC   = 0
          LD_DownPaymLC   = 0
          LD_UnclearedFC  = 0
          LD_UnclearedLC  = 0
          LI_ArrhesSerial = 0.
   FIND B-UNPAID WHERE B-UNPAID.ReferCode = "PAR#"
                   AND B-UNPAID.SerialNo  = POLCOM.Pol_SerNo 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-UNPAID THEN DO:
      IF LOCKED B-UNPAID THEN DO:
         UNDO ISSUE-BLOCK, RETURN "ARRHES-LOCKED".
      END.
   END.
   ELSE DO:     /* ARRHES EXISTS - Compute Payment */
      IF UNPAID.Prm_Status   = "U" AND
         B-UNPAID.Prm_Status = "U" THEN DO:
         ASSIGN LI_ArrhesSerial = B-UNPAID.SerialNo
                LD_DownPaymFC   = -(B-UNPAID.TotalFC - B-UNPAID.PaidFC)
                LD_DownPaymLC   = -(B-UNPAID.TotalLC - B-UNPAID.PaidLC).
         /* Issued Premium might be < Down Payment, so limit Payment to Premium */
         IF LD_DownPaymFC > (UNPAID.TotalFC - UNPAID.Discount) THEN DO:
            ASSIGN LD_DownPaymFC = (UNPAID.TotalFC - UNPAID.Discount).
            IF LD_DownPaymFC > 0 THEN
               LD_DownPaymLC = ROUND(B-UNPAID.TotalLC * LD_DownPaymFC / B-UNPAID.TotalFC, LI_LCDec).
            ELSE
               LD_DownPaymLC = 0.
         END.
         ASSIGN B-UNPAID.PaidFC = B-UNPAID.PaidFC  - LD_DownPaymFC
                B-UNPAID.PaidLC = B-UNPAID.PaidLC  - LD_DownPaymLC
                B-UNPAID.PIN           = UNPAID.PIN
                B-UNPAID.Policy_No     = POLCOM.Policy_No
                B-UNPAID.ReferNo       = POLCOM.Pol_SerNo
                B-UNPAID.Agt_Code      = UNPAID.Agt_Code
                B-UNPAID.Col_Code      = UNPAID.Col_Code
                B-UNPAID.CollectorCode = UNPAID.CollectorCode.
         IF (B-UNPAID.TotalFC - B-UNPAID.PaidFC) = 0 AND
            B-UNPAID.UnclearedFC = 0 THEN
            ASSIGN B-UNPAID.Prm_Status = "P"
                   B-UNPAID.PaidDate   = TODAY.

         FOR EACH ARRHES   WHERE ARRHES.Pol_SerNo   = POLCOM.Pol_SerNo
                             AND ARRHES.Status_Code = "U",
             EACH CFLOWTRN WHERE CFLOWTRN.CFYear  = ARRHES.CFYear 
                             AND CFLOWTRN.CFDocNo = ARRHES.CFDocNo NO-LOCK:
             ASSIGN ARRHES.Policy_No = POLCOM.Policy_No
                    ARRHES.PIN       = POLCOM.PIN.
             IF CFLOWTRN.CFMode <> "2" THEN             /* Not a Check */
                ASSIGN ARRHES.Status_Code = "P".
             ELSE DO:
                FIND CFLOWDET WHERE CFLOWDET.CFYear  = ARRHES.CFYear
                                AND CFLOWDET.CFDocNo = ARRHES.CFDocNo NO-LOCK NO-ERROR.
                IF AVAILABLE CFLOWDET AND
                   CFLOWDET.CFStatus = "4" THEN   /* Check but CLEARED */
                   ASSIGN ARRHES.Status_Code = "P".
             END.
         END.
      END.
   END.

   CASE SUBFYL.Sub_Status:
        WHEN "P" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = SUBFYL.FC_Total - SUBFYL.Discount
                    UNPAID.PaidLC      = SUBFYL.LC_Total - LD_DiscountLC
                    UNPAID.UnclearedFC = 0 
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = "P".
         END.
        WHEN "W" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = SUBFYL.FC_Total - SUBFYL.Discount
                    UNPAID.PaidLC      = SUBFYL.LC_Total - LD_DiscountLC
                    UNPAID.UnclearedFC = SUBFYL.FC_Total - SUBFYL.Discount - LD_DownPaymFC
                    UNPAID.UnclearedLC = SUBFYL.FC_Total - LD_DiscountLC   - LD_DownPaymLC
                    UNPAID.Prm_Status  = "W".
         END.
        OTHERWISE DO:
             ASSIGN UNPAID.PaidDate    = (IF LD_DownPaymFC <> 0 THEN TODAY ELSE ?)
                    UNPAID.PaidFC      = LD_DownPaymFC
                    UNPAID.PaidLC      = LD_DownPaymLC
                    UNPAID.UnclearedFC = 0
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = "U".
             IF LD_DownPaymFC = (UNPAID.TotalFC - UNPAID.Discount) THEN
                ASSIGN UNPAID.Prm_Status = "P"
                       UNPAID.PaidDate   = TODAY
                       SUBFYL.Sub_Status = "P". 

         END.
   END CASE.      
   
   /****** IF PAID CREATE COMFYL Record ***********************/
   IF UNPAID.Prm_Status = "P" AND 
      SUBFYL.Is_Issued        AND
      SUBFYL.Com_Rate <> 0    AND
      SUBFYL.FC_Net   <> 0    THEN DO:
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

      IF LL_Facultative THEN DO:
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

      /* IF Down Payment was Used then Create a Clearing Cash Flow Transaction */
      IF LD_DownPaymFC <> 0 THEN DO:
         FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_DocRecID NO-LOCK NO-ERROR.
         IF NOT AVAILABLE GLDOCHDR THEN DO:
            UNDO ISSUE-BLOCK, RETURN "NEW-DOC-NOT-FOUND".
         END.
         /* MESSAGE "Creating CFLOWTRN" SKIP
                 GLDOCHDR.Fiscal_Year "/" GLDOCHDR.Station_No "-" GLDOCHDR.Doc_No. */
         CREATE CFLOWTRN.
         ASSIGN CFLOWTRN.CFYear     = INTEGER(GLDOCHDR.Fiscal_Year)
                CFLOWTRN.CFDocNo    = (GLDOCHDR.Station_No * 10000000) + GLDOCHDR.Doc_No
                CFLOWTRN.CFDate     = GLDOCHDR.Doc_Date
                CFLOWTRN.CFMode     = "L"
                CFLOWTRN.CFType     = "L"
                CFLOWTRN.Cur_Code   = POLCOM.Cur_Code
                CFLOWTRN.OCAmount   = 0
                CFLOWTRN.BankPIN    = 0
                CFLOWTRN.BankPINSeq = 0
                CFLOWTRN.PIN        = 0
                CFLOWTRN.PIN_Seq    = 0.
         CREATE CFLOWDET.
         ASSIGN CFLOWDET.CFYear     = CFLOWTRN.CFYear
                CFLOWDET.CFDocNo    = CFLOWTRN.CFDocNo
                CFLOWDET.CFSeq      = 1
                CFLOWDET.Cur_Code   = POLCOM.Cur_Code
                CFLOWDET.CC_Amt     = 0
                CFLOWDET.LC_Amt     = 0
                CFLOWDET.OC_Amt     = 0
                CFLOWDET.CFMode     = "L".
         CREATE CFLOWSTL.
         ASSIGN CFLOWSTL.CFYear     = CFLOWTRN.CFYear
                CFLOWSTL.CFDocNo    = CFLOWTRN.CFDocNo
                CFLOWSTL.Cur_Code   = POLCOM.Cur_Code
                CFLOWSTL.FCPaid     = - LD_DownPaymFC
                CFLOWSTL.LCPaid     = - LD_DownPaymLC
                CFLOWSTL.OCPaid     = - LD_DownPaymFC
                CFLOWSTL.ReferCode  = "PAR#"
                CFLOWSTL.SerialNo   = LI_ArrhesSerial.
         CREATE CFLOWSTL.
         ASSIGN CFLOWSTL.CFYear     = CFLOWTRN.CFYear
                CFLOWSTL.CFDocNo    = CFLOWTRN.CFDocNo
                CFLOWSTL.Cur_Code   = POLCOM.Cur_Code
                CFLOWSTL.FCPaid     = LD_DownPaymFC
                CFLOWSTL.LCPaid     = LD_DownPaymLC
                CFLOWSTL.OCPaid     = LD_DownPaymFC
                CFLOWSTL.ReferCode  = "POL#"
                CFLOWSTL.SerialNo   = SUBFYL.Sub_SerNo.
      END.
   END.
   /****** Create DOCPRINT Record *************************/        
   IF SUBFYL.Is_Issued THEN DO:
      RUN insur\CrPrnDoc.p (BUFFER POLCOM,
                            "01",         /* Policy/Amendment */
                            SUBFYL.Sub_SerNo,
                            "").
   END.
END. /* ISSUE-BLOCK */

RETURN "".

{insur\ChkRICss.i}

/* eof insur\IssueCrt.p */
