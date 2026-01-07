DEF INPUT  PARAM Pi_PolSerno   AS INT   NO-UNDO.
DEF INPUT  PARAM PD_Inception  AS DATE  NO-UNDO.
DEF OUTPUT PARAM PL_Done       AS LOG   NO-UNDO.

DEF BUFFER B-Polcom  FOR Polcom.
DEF BUFFER B-Subfyl  FOR Subfyl.
DEF BUFFER S-SUBFYL  FOR Subfyl .
DEF BUFFER B-PRODUCT FOR Product.


&SCOPED-DEFINE APPLY-REFUND   (YES OR (GC_CoDir <> "Nisr"))  

DEF VAR LC_Program       AS CHAR  NO-UNDO.
DEF VAR LD_PolCurRate    AS DEC   NO-UNDO.
DEF VAR LD_CostFC        AS DEC   NO-UNDO.
DEF VAR LD_Cost          AS DEC   NO-UNDO.
DEF VAR LD_MinInception  AS DATE  NO-UNDO.
DEF VAR LD_MaxInception  AS DATE  NO-UNDO.
DEF VAR LL_Package       AS LOG   NO-UNDO.
DEF VAR LL_MinRefPrem    AS LOG   NO-UNDO.
DEF VAR LL_Floating      AS LOG   NO-UNDO.
DEF VAR LD_RefPrem       AS DEC   NO-UNDO.
DEF VAR LD_TotalIssued   AS DEC   NO-UNDO.
DEF VAR LD_TotalCharges  AS DEC   NO-UNDO.
DEF VAR LD_PosIssued     AS DATE  NO-UNDO.
DEF VAR LD_CVRate        AS DEC   NO-UNDO.
DEF VAR LD_FloatingRatio AS DEC   NO-UNDO.
DEF VAR LC_Work          AS CHAR  NO-UNDO.
DEF VAR LC_CurCode       AS CHAR  NO-UNDO.
DEF VAR LC_CurShort      AS CHAR  NO-UNDO.
DEF VAR LI_CurRound      AS INT   NO-UNDO.
DEF VAR LI_NDays         AS INT   NO-UNDO.
DEF VAR Li_Work          AS INT   NO-UNDO.
DEF VAR LL_ShortPerDays  AS LOG   NO-UNDO.
DEF VAR LD_NewDate       AS DATE  NO-UNDO.
DEF VAR LD_MinRefPrem    AS DEC   NO-UNDO.
DEF VAR LD_TotalDisc     AS DEC   NO-UNDO.
DEF VAR LD_RefCharges    AS DEC   NO-UNDO.
DEF VAR LD_RefDiscount   AS DEC   NO-UNDO.
DEF VAR LD_CRefPrem      AS DEC   NO-UNDO.
DEF VAR LL_StpExempt     AS LOG   NO-UNDO.
DEF VAR LI_NCopy         AS INT   NO-UNDO.
DEF VAR LD_1CopyLC       AS DEC   NO-UNDO.
DEF VAR LC_LocalCY       AS CHAR  NO-UNDO.
DEF VAR LI_LCDec         AS INT   NO-UNDO.
DEF VAR LD_StampsRate    AS DEC   NO-UNDO.
DEF VAR LD_MunTaxRate    AS DEC   NO-UNDO.
DEF VAR LL_TaxExempt     AS LOG   NO-UNDO.
DEF VAR LD_StpRate       AS DEC   NO-UNDO.
DEF VAR LD_TaxRate       AS DEC   NO-UNDO.
DEF VAR LI_RoundUp       AS INT   NO-UNDO.
DEF VAR LI_RoundLC       AS INT   NO-UNDO.
DEF VAR LC_CCurCode      AS CHAR  NO-UNDO.
DEF VAR LD_CCurRate      AS DEC   NO-UNDO.
DEF VAR LI_StpFrq        AS INT   NO-UNDO.
DEF VAR LI_TaxFrq        AS INT   NO-UNDO.
DEF VAR LD_NetFirst      AS DEC   NO-UNDO.  /**/
DEF VAR LD_ChargesFirst  AS DEC   NO-UNDO.
DEF VAR LD_CostFirst     AS DEC   NO-UNDO.
DEF VAR LD_StampsFirst   AS DEC   NO-UNDO.
DEF VAR LD_TaxFirst      AS DEC   NO-UNDO.
DEF VAR LD_NetLC         AS DEC   NO-UNDO.
DEF VAR LD_ChargesLC     AS DEC   NO-UNDO.
DEF VAR LD_CostLC        AS DEC   NO-UNDO.
DEF VAR LD_StampsLC      AS DEC   NO-UNDO.
DEF VAR LD_TaxLC         AS DEC   NO-UNDO.
DEF VAR LD_FixedLC       AS DEC   NO-UNDO.
DEF VAR LD_TotalLC       AS DEC   NO-UNDO.
DEF VAR LD_FixedFirst    AS DEC   NO-UNDO.
DEF VAR LD_TotalFirst    AS DEC   NO-UNDO.
DEF VAR LC_Refund        AS CHAR  NO-UNDO.
DEF VAR LD_CanRefund     AS DEC   NO-UNDO.
DEF VAR LD_CanRefundLC   AS DEC   NO-UNDO.
DEF VAR LD_StpTaxRef     AS DEC   NO-UNDO.
DEF VAR LD_StpTaxRefLC   AS DEC   NO-UNDO.
DEF VAR LD_AgtShare      AS DEC   NO-UNDO.
DEF VAR LD_AgtShareLC    AS DEC   NO-UNDO.
DEF VAR LD_OurShare      AS DEC   NO-UNDO.
DEF VAR LD_StpCost       AS DEC   NO-UNDO.
DEF VAR LD_TaxCost       AS DEC   NO-UNDO.
DEF VAR LL_RefundTaxes   AS LOG   NO-UNDO INIT NO.
DEF VAR LD_TotalAgtCom   AS DEC   NO-UNDO.
DEF VAR LD_AvgComRate    AS DEC   NO-UNDO.
DEF VAR LD_StpCostLC     AS DEC   NO-UNDO.
DEF VAR LD_TaxCostLC     AS DEC   NO-UNDO.
DEF VAR cMainPolicy      AS CHAR  NO-UNDO.
DEF VAR LL_Work          AS LOG   NO-UNDO.
DEF VAR LD_Expiry        AS DATE  NO-UNDO.
DEF VAR LD_AvgIntRate    AS DEC   NO-UNDO.
DEF VAR cPackageLog      AS CHAR  NO-UNDO.
DEF VAR LD_RefTotal      AS DEC   NO-UNDO.


{incl\Sysvar.i}
{incl\GetProg.i}
{incl\RollBack.i}

FIND Polcom WHERE Polcom.Pol_Serno = Pi_PolSerno NO-LOCK NO-ERROR.
IF NOT AVAIL Polcom THEN RETURN "NO-POLCOM".  

FIND Product WHERE Product.Product = Polcom.Product NO-LOCK NO-ERROR.
IF NOT AVAIL Product THEN RETURN "NO-PRODUCT".

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN RETURN "NO-SYSENV-C/Y".
ASSIGN LC_CCurCode = ENTRY(2,LC_Work).
RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
ASSIGN LD_1CopyLC   = SYSENV.LC_Fxd_Stp
       LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
       LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
       LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
       LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1")).



{insur\SeekProdStr.i}
{insur\PackageMbr.i LL_Package}

RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
IF RETURN-VALUE = "ERROR" THEN RETURN "NO-CYRATE".
/*ASSIGN LD_CostFC = ROUND(PRODSTR.LC_Cost_End / LD_PolCurRate, 2)
        LD_Cost = (IF POLCOM.Src_of_Bus = "0" THEN LD_CostFC ELSE 0).  */
ASSIGN LD_Cost = 0 .  /* Policy Cost = 0  d'apres le request */

RUN Lib\GetCYDes.p (POLCOM.Cur_Code, NO, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
       LC_CurShort = ENTRY(2,LC_Work)
       LI_CurRound = INTEGER(ENTRY(3,LC_Work)).  


RUN lib\GetCYDes.p ("01", NO, OUTPUT LC_Work).
IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR-GETCYDES".
ASSIGN LC_LocalCY = ENTRY(2,LC_Work)
       LI_LCDec  = INTEGER(ENTRY(3,LC_Work))
       LI_LCDec  = (IF GC_CoDir = "Nisr" THEN LI_LCDec ELSE 0).

ASSIGN LD_MinInception = POLCOM.Inception
       LD_MaxInception = POLCOM.Next_Premium
       LI_NCopy        = POLCOM.Nbr_Copies.

IF POLCOM.Src_of_Bus = "1" THEN
    ASSIGN LI_RoundUp = 0
           LI_RoundLC = 0.
ELSE DO:
  ASSIGN LI_RoundUp = POLCOM.RoundTo
         LI_RoundLC = POLCOM.RoundTo.
  IF POLCOM.Cur_Code <> "01" THEN LI_RoundLC = 1.
END.  

{insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
{insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}  

ASSIGN LL_TaxExempt = POLCOM.Computation
       LL_StpExempt = POLCOM.StpExempt
       LD_StpRate   = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
       LD_TaxRate   = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate).

IF PRODUCT.Long_Term AND PRODUCT.Prod_Scod <> "X" THEN
    ASSIGN LD_MinInception = (IF POLCOM.EndInception = ?
                             THEN POLCOM.Inception
                             ELSE POLCOM.EndInception).

IF PRODUCT.Category = "M" THEN DO:
      ASSIGN LD_MaxInception  = POLCOM.Inception.
             
      IF PRODUCT.Open_Cover THEN DO:
          FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo 
                        AND POLSMA.SMA_No    = 1 NO-LOCK NO-ERROR.
          IF AVAILABLE POLSMA THEN DO:
              ASSIGN LL_Floating = (POLSMA.OpenCover = "2").
              IF LL_Floating THEN  /* Floating */
                  ASSIGN LD_FloatingRatio = (POLSMA.TotalLimit - POLSMA.TotalUsed) / POLSMA.TotalLimit.
              IF POLCOM.Policy_Seq = 0 THEN DO:
                  FIND FIRST B-Polcom WHERE B-Polcom.Rec_Type = "1"
                                        AND B-Polcom.Product   = POLCOM.Product
                                        AND B-Polcom.Policy_No = POLCOM.Policy_No
                                        AND B-Polcom.Policy_Seq > 0 
                                        AND B-Polcom.Status_Code = "I" NO-LOCK NO-ERROR.
                  IF AVAILABLE B-Polcom THEN
                      ASSIGN LD_MinInception = B-Polcom.Inception + 1 
                             LD_MaxInception = B-Polcom.Inception + 1  .
              END.
          END.
      END.
END.  

IF PD_Inception = ? OR
   PD_Inception < LD_MinInception OR
   PD_Inception > LD_MaxInception THEN DO:
   IF PD_Inception <> ? THEN
      RETURN  "Invalid Inception Date! Acceptable Range: " + STRING(LD_MinInception, "99/99/9999") +
              " - " + STRING(LD_MaxInception, "99/99/9999").
   ELSE 
       RETURN "Inception Date is Unknown!" .
END.
IF PD_Inception = POLCOM.Expiry THEN 
    RETURN  "You Cannot Cancel a Policy with an Effective Cancellation  Date = to the Policy Expiry! Just leave the policy to normally Expire." .

RUN CheckSuspension.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RUN CheckPackage.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

ASSIGN LL_MinRefPrem = NO.

IF LL_Floating THEN DO:
    ASSIGN LD_RefPrem      = 0
           LD_TotalIssued  = 0
           LD_TotalCharges = 0
           LD_PosIssued = POLCOM.Issued.
    IF POLCOM.Policy_Seq = 0 THEN DO:
        RUN lib\GetCYRat.p (LD_PosIssued, POLCOM.Cur_Code, OUTPUT LD_CVRate).
        IF RETURN-VALUE = "ERROR" THEN LD_CVRate = LD_PolCurRate.

        FIND B-SUBFYL WHERE B-SUBFYL.Product   = POLCOM.Product
                        AND B-SUBFYL.Policy_No = POLCOM.Policy_No
                        AND B-SUBFYL.Endors_No = 0
                        AND B-SUBFYL.Sub_Type  = "0" NO-LOCK NO-ERROR.
        IF AVAILABLE B-SUBFYL THEN DO:
            ASSIGN LD_RefPrem      = - ROUND(B-SUBFYL.FC_Net * LD_FloatingRatio,LI_CurRound)
                   LD_TotalIssued  = B-SUBFYL.FC_Net  
                   LD_TotalCharges = B-SUBFYL.FC_Charges 
                   LD_PosIssued    = B-SUBFYL.Issued .
        END.
    END.
END.
ELSE DO:  
    IF (POLCOM.Src_of_Bus = "0") AND
       ((PRODUCT.Long_Term AND
        INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) = 0) OR
       POLCOM.Pay_Frq = "S" OR
       (NOT PRODUCT.Long_Term AND
        NOT PRODUCT.WholePeriod AND
        PRODUCT.Category <> "M")) THEN DO:

        ASSIGN LI_NDays = (PD_Inception - POLCOM.Inception)
               LI_Work  = LI_NDays
               LL_MinRefPrem = NO .
              
        RUN lib\ShortPer.p (PRODSTR.Product, PRODSTR.Str_No, YES, INPUT-OUTPUT LI_Work).
        ASSIGN LL_ShortPerDays = (PRODUCT.ShortPeriod = "D").
        IF NOT LL_ShortPerDays THEN
           LI_Work = ROUND(DECIMAL(365 * LI_Work / 100) + .49, 0).
        IF LI_Work <> LI_NDays THEN DO:
           ASSIGN LD_NewDate = POLCOM.Inception + LI_Work
                  LD_NewDate = MINIMUM(LD_NewDate, LD_MaxInception).
           IF LD_NewDate > PD_Inception AND
              LD_NewDate <= LD_MaxInception THEN DO:
              RUN insur\KclPrem.p(BUFFER POLCOM, BUFFER PRODUCT, LD_NewDate,
                                  OUTPUT LD_MinRefPrem, 
                                  OUTPUT LD_TotalIssued, 
                                  OUTPUT LD_TotalCharges, 
                                  OUTPUT LD_TotalDisc, 
                                  OUTPUT LD_PosIssued,
                                  OUTPUT LD_CVRate).
              IF LD_CVRate = ? OR LD_CVRate = 0 THEN DO:   
                  RUN lib\GetCYRat.p (PD_Inception, POLCOM.Cur_Code, OUTPUT LD_CVRate).
                  IF RETURN-VALUE = "ERROR" THEN DO:
                      RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_CVRate).
                      IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR-CYRATE".
                  END.
              END.
              ASSIGN LL_MinRefPrem = YES.
           END.
        END.
    END.
    
    RUN insur\KclPrem.p(BUFFER POLCOM, BUFFER PRODUCT, PD_Inception,
                        OUTPUT LD_RefPrem, 
                        OUTPUT LD_TotalIssued, 
                        OUTPUT LD_TotalCharges, 
                        OUTPUT LD_TotalDisc, 
                        OUTPUT LD_PosIssued,
                        OUTPUT LD_CVRate).
    IF LD_CVRate = ? OR LD_CVRate = 0 THEN DO:
        RUN lib\GetCYRat.p (PD_Inception, POLCOM.Cur_Code, OUTPUT LD_CVRate).
        IF RETURN-VALUE = "ERROR" THEN DO: 
            RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_CVRate).
            IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR-CYRATE".
        END.
    END.
END.

ASSIGN LD_RefCharges  = ROUND(LD_RefPrem * POLCOM.ChargesPct / 100,LI_CurRound)
       LD_RefDiscount = LD_TotalDisc
       LD_CRefPrem    = LD_RefPrem. /* Save Computed Refund Premium */
       
RUN GetCommissions.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
RUN ComputeRefund.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
/* RUN CancelPolicy .
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.  */

IF LD_RefPrem > 0 THEN 
    RETURN "Refund Premium Cannot be Positive!" .
IF LD_RefCharges > 0 THEN 
    RETURN "Refund Charges Premium Cannot be Positive!" .
IF LD_Cost < 0 THEN 
    RETURN "Policy Cost Cannot be Negative!" .
IF PRODUCT.Category <> "M" THEN DO:
    IF PD_Inception < POLCOM.Inception OR
        PD_Inception > LD_MaxInception THEN DO:
        RETURN "Invalid Inception Date! Acceptable Range: " + STRING(POLCOM.Inception, "99/99/9999") + " - " + STRING(LD_MaxInception, "99/99/9999") .
    END.
END.
RUN CheckNotIssued.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

IF NOT LL_Package THEN DO:
    RUN CheckClaims (POLCOM.Product, POLCOM.Policy_No, POLCOM.Pol_SerNo).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE. 
END.
ELSE DO:
    FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy NO-LOCK,
        EACH B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                        AND B-POLCOM.Product   = PACKAGES.Product
                        AND B-POLCOM.Policy_No = PACKAGES.Policy_No NO-LOCK:
        RUN CheckClaims (B-POLCOM.Product, B-POLCOM.Policy_No, B-POLCOM.Pol_SerNo).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.
END.

RUN CheckSuspension.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
ASSIGN PL_Done = NO.

/* revoir */
/* IF LL_MinRefPrem AND
    LD_MinRefPrem > LD_RefPrem THEN DO:
    ASSIGN LL_Work = NO.
    MESSAGE "             A T T E N T I O N!" SKIP(1)
            "You're Refunding More than you Should." SKIP(1)
            "  - Refunded Premium:" TRIM(STRING(ABSOLUTE(LD_RefPrem),"->>>,>>>,>>>,>>9.99<")) LC_CurShort SKIP
            "  - Exceeds Suggested Amount of:" TRIM(STRING(ABSOLUTE(LD_MinRefPrem),"->>>,>>>,>>>,>>9.99<")) LC_CurShort SKIP(1)
            "           Would you like to Proceed?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
     UPDATE LL_Work.
    IF NOT LL_Work THEN DO:
       APPLY "ENTRY" TO LD_Inception.
       RETURN NO-APPLY.
    END.
END.  */

/* MESSAGE "LD_RefPrem: " LD_RefPrem SKIP "LD_RefCharges: " LD_RefCharges SKIP "LD_Cost: " LD_Cost SKIP "LD_CanRefund: " LD_CanRefund
         SKIP "LD_RefTotal: " LD_RefTotal SKIP "SUBFYL.FC_Net: " SUBFYL.FC_Net SKIP "SUBFYL.LC_Net: " SUBFYL.LC_Net 
       SKIP "SUBFYL.FC_Charges: " SUBFYL.FC_Charges SKIP "SUBFYL.LC_Charges: " SUBFYL.LC_Charges 
       SKIP "SUBFYL.FC_Cost: " SUBFYL.FC_Cost   SKIP "SUBFYL.LC_Cost: " SUBFYL.LC_Cost 
       SKIP "SUBFYL.FC_Fixed: " SUBFYL.FC_Fixed   SKIP "SUBFYL.LC_Fixed: " SUBFYL.LC_Fixed 
       SKIP "SUBFYL.FC_Stamps: " SUBFYL.FC_Stamps   SKIP "SUBFYL.LC_Stamps: " SUBFYL.LC_Stamps 
       SKIP "SUBFYL.FC_Tax: " SUBFYL.FC_Tax   SKIP "SUBFYL.LC_Tax: " SUBFYL.LC_Tax 
       SKIP "SUBFYL.FC_Total: " SUBFYL.FC_Total   SKIP "SUBFYL.LC_Total: " SUBFYL.LC_Total.  */


   /* SUBFYL.FC_FrqChg  
    SUBFYL.FC_StpCost SUBFYL.FC_TaxCost 
      
    SUBFYL.LC_StpCost  SUBFYL.LC_TaxCost */

CANCEL-TRN:
 DO TRANSACTION
   ON ERROR  UNDO CANCEL-TRN, LEAVE CANCEL-TRN
   ON QUIT   UNDO CANCEL-TRN, LEAVE CANCEL-TRN
   ON ENDKEY UNDO CANCEL-TRN, LEAVE CANCEL-TRN
   ON STOP   UNDO CANCEL-TRN, LEAVE CANCEL-TRN:   

   FIND CURRENT POLCOM EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO:
         UNDO CANCEL-TRN, RETURN "Policy is Currently Locked".
   END.
   
   ASSIGN Polcom.CancelReason = "I0"  /* No payment done */
          POLCOM.Status_Code  = "C"         /* Cancelled  */
          POLCOM.Status_Date  = PD_Inception
          POLCOM.EndPrem = (IF POLCOM.EndPrem = "" THEN "," ELSE POLCOM.EndPrem) +
                           "," + TRIM(STRING(LD_RefPrem, "->>>>>>>>>>>9.99<")) +
                           "," + STRING(LD_PosIssued, "99/99/9999").

   RUN IssueCancellation.
   ASSIGN LC_WORK = RETURN-VALUE.
   IF LC_WORK <> "" THEN DO:
      UNDO CANCEL-TRN, RETURN  "An Error Occured During Cancellation Process Error Code:" + LC_Work 
                              + " Cancellation was Not Committed!" .
   END.

   ASSIGN PL_Done = YES
          LC_Work = "Cancellation of: " + 
                      " Policy# " + TRIM(POLCOM.Product) + "/" +
                                    TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                              "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                      " Serial# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")).
   RUN SYSLOG IN DQ-LIB1 (LC_Work).
   IF LL_MinRefPrem THEN DO:
      LC_Work = "Cancellation of: " + 
                " Policy# " + TRIM(POLCOM.Product) + "/" +
                              TRIM(STRING(POLCOM.Policy_No, ">>>>>>>9")) + 
                        "-" + STRING(POLCOM.Policy_Seq, "9999") + 
                " Serial# " + TRIM(STRING(POLCOM.Pol_SerNo, ">>>>>>>9")) + 
                " - Suggested Refund: " + TRIM(STRING(ABSOLUTE(LD_MinRefPrem),"->>>>>>>>>>>9.99<")) + " " + LC_CurShort + 
                " and Refunded: " + TRIM(STRING(ABSOLUTE(LD_RefPrem),"->>>,>>>,>>>,>>9.99<")) + " " + LC_CurShort +
                cPackageLog.
      RUN DBSysLog IN DQ-LIB1 ("U/W", "Cancellation", 31, LC_Work).
   END.



END.  /*end transaction */
FIND CURRENT Polcom NO-LOCK NO-ERROR.




RETURN "".



PROCEDURE CheckSuspension:
   DEF VAR LL_Work AS LOG NO-UNDO.

   RUN Insur\Suspended.p (BUFFER POLCOM, PD_Inception, NO /*YES*/, OUTPUT LL_Work).
   IF LL_Work THEN
       RETURN "Policy was Suspended" + 
              /* "From:" STRING(LD_SusFrom,"99/99/9999") " To:" STRING(LD_SusTo,"99/99/9999") +  */
              "Invalid Operation at:"  + STRING(PD_Inception,"99/99/9999") .

RETURN "".
END PROCEDURE.

PROCEDURE CheckPackage:
    DEF VAR LD_Inception     AS DATE  NO-UNDO.
    
    ASSIGN  LD_Inception  = PD_Inception.
    {insur\PackageMember.i}

RETURN "".
END PROCEDURE.

PROCEDURE GetCommissions:
   DEF VAR LD_TotIntrodCom   AS DEC  NO-UNDO.
   DEF VAR LD_AvgChgRate     AS DEC  NO-UNDO.
   DEF VAR LD_TotNet         AS DEC  NO-UNDO.
   DEF VAR LD_TotChg         AS DEC  NO-UNDO.
   DEF VAR LD_Ratio          AS DEC  NO-UNDO.
   DEF VAR LD_ComAmt         AS DEC  NO-UNDO.

   ASSIGN LD_TotalAgtCom  = 0
          LD_TotIntrodCom = 0
          LD_AvgComRate   = 0
          LD_AvgIntRate   = 0
          LD_AvgChgRate   = 0
          LD_TotNet       = 0
          LD_TotChg       = 0.

   FOR EACH B-SUBFYL WHERE B-SUBFYL.Product = POLCOM.Product
                       AND B-SUBFYL.Policy_No = POLCOM.Policy_No
                       AND B-SUBFYL.FC_Net <> 0
                       AND B-SUBFYL.Inception >= POLCOM.Inception
                       AND (B-SUBFYL.Expiry > PD_Inception OR B-SUBFYL.Expiry = ?) NO-LOCK:
       LD_Ratio = 1.
       
       IF B-SUBFYL.Inception < PD_Inception THEN
          ASSIGN LD_Ratio = (B-SUBFYL.Expiry - PD_Inception) / 
                     (B-SUBFYL.Expiry - B-SUBFYL.Inception).
       ASSIGN LD_TotNet       = LD_TotNet      + (B-SUBFYL.FC_Net * LD_Ratio)
              LD_TotChg       = LD_TotChg      + (B-SUBFYL.FC_Charges  * LD_Ratio)
              LD_ComAmt       = ROUND(B-SUBFYL.FC_Net  * LD_Ratio * B-SUBFYL.Com_Rate / 100, LI_CurRound)
              LD_TotIntrodCom = LD_TotIntrodCom + (LD_ComAmt * B-SUBFYL.IntrodComRate / 100)
              LD_TotalAgtCom  = LD_TotalAgtCom + LD_ComAmt.
      
   END.

   IF LD_TotNet <> 0 THEN
      ASSIGN LD_AvgComRate = ROUND(LD_TotalAgtCom  * 100 / LD_TotNet, 2)
             LD_AvgIntRate = ROUND(LD_TotIntrodCom * 100 / LD_TotalAgtCom, 2)
             LD_AvgChgRate = ROUND(LD_TotChg       * 100 / LD_TotNet, 2).
   


RETURN "".
END PROCEDURE.


PROCEDURE ComputeRefund:
    
    IF LD_RefPrem = 0 AND
        LD_RefCharges = 0 THEN DO:
        ASSIGN LD_RefTotal  = 0  LD_RefCharges  = 0   LD_NetFirst = 0  LD_ChargesFirst = 0
               LD_CostFirst = 0  LD_StampsFirst = 0   LD_TaxFirst = 0  LD_NetLC = 0
               LD_ChargesLC = 0  LD_CostLC = 0        LD_StampsLC = 0  LD_TaxLC = 0
               LD_FixedLC    = (IF LL_StpExempt THEN 0 ELSE (LI_NCopy * LD_1CopyLC))
               LD_TotalLC = LD_FixedLC
               LD_FixedFirst = (IF LL_StpExempt THEN 0 ELSE ROUND(LD_FixedLC / LD_PolCurRate, LI_CurRound))
               LD_TotalFirst = LD_FixedFirst
               /*LD_Cost:SCREEN-VALUE = "0.00"*/
               LC_Refund = "1"
               LD_CanRefund = 0 LD_CanRefundLC = 0 LD_StpTaxRef = 0 LD_StpTaxRefLC = 0
               LD_AgtShare  = 0 LD_AgtShareLC  = 0 LD_OurShare = 0.
        RETURN "".
    END.
    ASSIGN LD_NetFirst   = LD_RefPrem
           LD_NetLC      = ROUND((LD_NetFirst * LD_CVRate), LI_LCDec)
           LD_FixedLC    = (IF LL_StpExempt THEN 0 ELSE (LI_NCopy * LD_1CopyLC)).
           LD_FixedFirst = (IF LL_StpExempt THEN 0 ELSE ROUND(LD_FixedLC / LD_PolCurRate,LI_CurRound)).

    
    IF POLCOM.Src_of_Bus = "0" THEN DO:         /* Direct Business */
        ASSIGN LD_ChargesFirst = LD_RefCharges
               LD_CostFirst    = LD_Cost
               LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_CVRate), LI_LCDec)
               LD_CostLC       = ROUND((LD_Cost * LD_PolCurRate), LI_LCDec).
    END.
    ELSE DO:
       ASSIGN LD_ChargesFirst = 0 LD_CostFirst = 0 LD_ChargesLC = 0 LD_CostLC = 0.
    END.

    RUN lib\NegPrem.p (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, 
                      INPUT-OUTPUT LD_ChargesFirst, 
                      LD_CostFirst, 
                      INPUT-OUTPUT LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp, 
                      TODAY,
                      TODAY,              /* Assume Today */
                      LI_StpFrq,                /* Stamps Declaration Frq */
                      LI_TaxFrq,                /* Tax    Declaration Frq */
                      OUTPUT  LD_StampsFirst,
                      OUTPUT  LD_TaxFirst,
                      OUTPUT  LD_StpCost,
                      OUTPUT  LD_TaxCost,
                      OUTPUT  LD_TotalFirst).
    ASSIGN LD_CanRefund = LD_StampsFirst + LD_TaxFirst.
    RUN lib\NegPrem.p (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, 
                      INPUT-OUTPUT LD_ChargesFirst, 
                      LD_CostFirst, 
                      INPUT-OUTPUT LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp, 
                      TODAY,
                      LD_PosIssued,           /* Date of Cancelled Premium */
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
    ASSIGN LD_CanRefund   = LD_CanRefund - (LD_StampsFirst + LD_TaxFirst)
           LD_CanRefundLC = ROUND((LD_CanRefund * LD_CVRate), LI_LCDec).

    IF LD_RefPrem = 0 THEN
      ASSIGN LD_CanRefund   = 0
             LD_CanRefundLC = 0.

    IF {&APPLY-REFUND} AND
      POLCOM.Src_of_Bus = "0" AND 
      LD_CanRefund < 0 THEN DO:
      RUN SetTaxRefund.
    END.
    ELSE DO:
       ASSIGN LL_RefundTaxes = NO
              LC_Refund = "1"
              LD_StpTaxRef = 0 LD_StpTaxRefLC = 0
              LD_AgtShare  = 0 LD_AgtShareLC  = 0 LD_OurShare = 0.
    END.

    ASSIGN LD_RefTotal    = LD_TotalFirst  + LD_StpTaxRef
           LD_StampsFirst = LD_StampsFirst + LD_StpCost
           LD_TaxFirst    = LD_TaxFirst    + LD_TaxCost
           LD_RefTotal    = LD_TotalFirst  + LD_StpTaxRef
        /* LD_ChargesLC   = ROUND((LD_ChargesFirst * LD_PolCurRate), LI_CurRound) */
           LD_ChargesLC   = ROUND((LD_ChargesFirst * LD_CVRate), LI_LCDec)
           LD_RefCharges  = LD_ChargesFirst.

    RUN lib\NegPrem.p (POLCOM.Src_of_Bus, "01", LD_NetLC, 
                       INPUT-OUTPUT LD_ChargesLC, 
                       LD_CostLC, 
                       INPUT-OUTPUT LD_FixedLC, LD_StpRate, LD_TaxRate, LI_RoundLC,
                       TODAY,
                       LD_PosIssued,            /* Date of Cancelled Premium */
                       LI_StpFrq,                /* Stamps Declaration Frq */
                       LI_TaxFrq,                /* Tax    Declaration Frq */
                       OUTPUT  LD_StampsLC,
                       OUTPUT  LD_TaxLC,
                       OUTPUT  LD_StpCostLC,
                       OUTPUT  LD_TaxCostLC,
                       OUTPUT  LD_TotalLC).

    IF GC_CoDir = "Nisr" THEN
        ASSIGN LD_TotalLC  = LD_TotalLC - LD_StampsLC
               LD_StampsLC = 0.
    ASSIGN LD_StampsLC = LD_StampsLC + LD_StpCostLC
           LD_TaxLC    = LD_TaxLC    + LD_TaxCostLC.
    IF LD_TotalFirst = 0 AND
        LD_NetFirst = 0   AND
        LD_CostFirst = 0  AND
        LD_ChargesFirst <> 0 AND
        (LD_ChargesLC + LD_FixedLC) <> 0 AND
        (LD_ChargesLC + LD_FixedLC) = LD_TotalLC THEN DO:

        ASSIGN LD_ChargesLC = - LD_FixedLC
               LD_TotalLC   = LD_ChargesLC + LD_FixedLC.
    END.

RETURN "".
END PROCEDURE.


PROCEDURE SetTaxRefund :

    IF LL_RefundTaxes THEN DO:
        RUN GetCommissions.
        ASSIGN LD_TotalAgtCom = LD_TotalAgtCom +
                                ROUND(LD_RefPrem * LD_AvgComRate / 100, LI_CurRound).

        IF LC_Refund = "2" THEN DO:
            ASSIGN LD_AgtShare = 0
                   LD_AgtShareLC = 0
                   LD_OurShare = ABSOLUTE(LD_CanRefund).
        END.
        ELSE DO:
            ASSIGN /* LD_AgtShare = MINIMUM(ABSOLUTE(LD_CanRefund), LD_TotalAgtCom) */
                   LD_AgtShare = ABSOLUTE(LD_CanRefund)
                   LD_OurShare = ABSOLUTE(LD_CanRefund) - LD_AgtShare.
        END.
        ASSIGN LD_StpTaxRef   = LD_CanRefund
               LD_StpTaxRefLC = LD_CanRefundLC.
    END.
    ELSE DO:
       ASSIGN LD_StpTaxRef   = 0
              LD_StpTaxRefLC = 0
              LD_AgtShare    = 0 LD_AgtShareLC  = 0 LD_OurShare = 0.             
   END.

RETURN "".
END PROCEDURE .  

PROCEDURE CheckNotIssued:
   DEF VAR LL_Found   AS LOG NO-UNDO.
   
   FOR EACH S-SUBFYL WHERE S-SUBFYL.Product = POLCOM.Product
                       AND S-SUBFYL.Policy_No = POLCOM.Policy_No
                       AND S-SUBFYL.Is_Issued = NO NO-LOCK:
       LL_Found = YES.
       LEAVE.
   END.
   IF LL_Found THEN RETURN "SUFFYL-NOTISSUED".

RETURN "".
END PROCEDURE.

PROCEDURE CheckClaims :

    DEF INPUT PARAMETER P_Product  LIKE POLCOM.Product   NO-UNDO.
    DEF INPUT PARAMETER P_PolicyNo LIKE POLCOM.Policy_No NO-UNDO.
    DEF INPUT PARAMETER P_PolSerNo LIKE POLCOM.Pol_SerNo NO-UNDO.
    
    DEF VAR cPackageMsg  AS CHAR NO-UNDO.
    DEF VAR LL_Work      AS LOG  NO-UNDO.
    DEF VAR LC_ReturnMsg AS CHAR NO-UNDO.
    
    ASSIGN LL_Work = YES 
           cPackageMsg = (IF LL_Package THEN ("Member of Package: " + cMainPolicy) ELSE "").
    FIND B-PRODUCT WHERE B-PRODUCT.Product = P_Product NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-PRODUCT THEN RETURN "NO-PRODUCT".
    IF NOT B-PRODUCT.Open_Cover OR LL_Floating THEN DO:
        FOR EACH CLAIMS WHERE CLAIMS.Product   = P_Product
                          AND CLAIMS.Policy_No = P_PolicyNo
                          AND CLAIMS.VoidClaim = NO NO-LOCK:
            IF CLAIMS.DateOccured >= PD_Inception THEN DO:  
                RUN CheckMedicalClaim.
                IF RETURN-VALUE = "" THEN DO:
                    ASSIGN LL_Work = NO
                           LC_ReturnMsg = "Claim no:" + CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear) + "/" + STRING(CLAIMS.ClaimNo) 
                                          + "on Policy:" + TRIM(P_Product) + "/" + TRIM(STRING(P_PolicyNo)) + cPackageMsg 
                                          + " Occured on:" + STRING(CLAIMS.DateOccured,"99/99/9999") + ", Therefore" 
                                          + "Cancellation Date:" + STRING(PD_Inception,"99/99/9999")+  "is INVALID!" .
                    LEAVE.
                END. 
            END.  
        END.
    END.
    ELSE DO:
        FOR EACH CLAIMS WHERE CLAIMS.Product   = P_Product
                          AND CLAIMS.Policy_No = P_PolicyNo 
                          AND CLAIMS.Pol_SerNo = P_PolSerNo
                          AND CLAIMS.VoidClaim = NO NO-LOCK:

            IF CLAIMS.DateOccured >= PD_Inception THEN DO:
                ASSIGN LL_Work      = NO
                       LC_ReturnMsg = "Claim no:" + CLAIMS.Sub_Journal +  "/" + STRING(CLAIMS.ClaimYear) + "/" + STRING(CLAIMS.ClaimNo) + " Occured on:" + STRING(CLAIMS.DateOccured,"99/99/9999") 
                       +  "Cancellation Date:" + STRING(PD_Inception,"99/99/9999") + "is Invalid!" .
                LEAVE.
            END.
        END.
    END.
    IF NOT LL_Work THEN RETURN LC_ReturnMsg.


RETURN "".
END PROCEDURE .

PROCEDURE CheckMedicalClaim:

    IF B-PRODUCT.Category <> "H" THEN RETURN "".
    IF LOOKUP("CS$3$VOID",CLAIMS.MedIndex) = 0 AND
       LOOKUP("CS$3$RJCT",CLAIMS.MedIndex) = 0 THEN RETURN "VOID".

RETURN "".
END PROCEDURE.


PROCEDURE IssueCancellation:

    DEF VAR LI_EndorsNo     AS INT      NO-UNDO.
    DEF VAR LI_SubSerNo     AS INT      NO-UNDO.
    DEF VAR LI_PolYear      AS INT      NO-UNDO.
    DEF VAR LC_SubType      AS CHAR     NO-UNDO.
    DEF VAR LD_ComRate      AS DEC      NO-UNDO.
    DEF VAR LD_IntComRate   AS DEC      NO-UNDO.
    DEF VAR LC_Collector    AS CHAR     NO-UNDO.
    DEF VAR LC_SubStatus    AS CHAR     NO-UNDO.
    DEF VAR LC_PaidIn       AS CHAR     NO-UNDO.
    DEF VAR LR_DocRecID     AS RECID    NO-UNDO.
    DEF VAR LD_RIPrem       AS DEC      NO-UNDO.
    DEF VAR LD_DiscountLC   AS DEC      NO-UNDO.
    DEF VAR LR_RecID        AS RECID    NO-UNDO.
    
   /* DEF VAR LN_CoverPrem    AS DEC      NO-UNDO.
    DEF VAR LN_CvrTotPrem   AS DEC      NO-UNDO.
    DEF VAR LN_CoverChrg    AS DEC      NO-UNDO.
    DEF VAR LD_Issued       AS DATE FORMAT "99/99/9999" NO-UNDO.
    
    DEF VAR LC_MBSIprog     AS CHAR     NO-UNDO.  */
    
    DEF BUFFER B-MSMADEP FOR MSMADEP.
  /*  DEF BUFFER B-GRPMBSI FOR GRPMBSI.*/


    ISSUE-BLOCK:
    DO TRANSACTION
        ON ERROR  UNDO ISSUE-BLOCK, RETURN "ERROR"
        ON ENDKEY UNDO ISSUE-BLOCK, RETURN "ERROR"
        ON STOP   UNDO ISSUE-BLOCK, RETURN "ERROR"
        ON QUIT   UNDO ISSUE-BLOCK, RETURN "ERROR":

        IF LD_RefPrem < 0 THEN DO:
           RUN CheckRICessions.  
           IF RETURN-VALUE <> "" THEN 
              UNDO ISSUE-BLOCK, RETURN "NO-RI-CESS".
        END.
       
        FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
        IF NOT AVAILABLE BRANCH THEN RETURN "NO-BRANCH".
    
        FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE POLGEN THEN DO:
            IF LOCKED POLGEN THEN
                UNDO ISSUE-BLOCK, RETURN "GEN-LOCKED".
            UNDO ISSUE-BLOCK, RETURN "GEN-MISSING".
        END.
        ASSIGN LI_EndorsNo       = POLGEN.End_SeqGen   + 1
               POLGEN.End_SeqGen = LI_EndorsNo
               LI_PolYear        = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
               LC_SubType        = "1"                /* Amendment  */
               LD_Expiry         = POLCOM.Next_Premium /* POLCOM.Expiry */
               LD_ComRate        = LD_AvgComRate
               LD_IntComRate     = LD_AvgIntRate.

        IF POLCOM.InsPIN > 0 THEN DO:
            /* Is it a Medical Individual Plan?
               - If so, then Create Insureds from MSMADEP,
               - Else Create 1 Record from POLCOM.InsPIN */

            IF CAN-FIND (FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                                         AND MSMADEP.Policy_No = POLCOM.Pol_SerNo) THEN DO:
                FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                                   AND MSMADEP.Policy_No = POLCOM.Pol_SerNo NO-LOCK :
                    FIND B-MSMADEP WHERE RECID(B-MSMADEP) = RECID(MSMADEP) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                    IF NOT AVAIL B-MSMADEP THEN DO:
                        IF LOCKED B-MSMADEP THEN
                            UNDO ISSUE-BLOCK, RETURN "MSMADEP-LOCKED".
                        UNDO ISSUE-BLOCK, RETURN "MSMADEP-MISSING".
                    END.
                    ASSIGN B-MSMADEP.Cancelled = YES 
                           B-MSMADEP.Last_Modified = TODAY
                           B-MSMADEP.StatusDate    = PD_Inception.
                    FIND CURRENT B-MSMADEP NO-LOCK NO-ERROR.
                    FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                                   AND INSURED.Policy_No = POLCOM.Policy_No
                                   AND INSURED.PIN       = MSMADEP.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                    IF AVAILABLE INSURED THEN DO:
                        ASSIGN INSURED.InsStatus = "2".             /* Not Covered */
                        FIND CURRENT Insured NO-LOCK NO-ERROR.
                    END.
                END.
            END.
            ELSE DO:
                FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                               AND INSURED.Policy_No = POLCOM.Policy_No
                               AND INSURED.PIN       = POLCOM.InsPIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF AVAILABLE INSURED THEN DO:
                    ASSIGN  INSURED.InsStatus = "2".                 /* Not Covered */
                    FIND CURRENT Insured NO-LOCK NO-ERROR.
                END.
                   
            END.
        END.
         /******* Created SUBFYL Record ********************/
        ASSIGN LC_Collector = (IF POLCOM.Col_Code = "" OR YES
                                   THEN "%" + POLCOM.Agt_Code
                                   ELSE POLCOM.Col_Code).
        CASE POLCOM.Pay_Mode:
            WHEN "A" THEN DO:                /* in Account  */
                ASSIGN LC_SubStatus = "P"          /* Paid     */
                       LC_PaidIn    = "A".         /* In A/c   */
            END.
            OTHERWISE DO:
                ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                       LC_PaidIn    = "0".         /* n/a      */
            END.
        END CASE.

        IF LD_NetFirst < 0 THEN
            ASSIGN LC_SubType        = "7".
        CREATE SUBFYL.
        ASSIGN SUBFYL.Sub_Type    = LC_SubType
               SUBFYL.Product     = POLCOM.Product
               SUBFYL.Policy_No   = POLCOM.Policy_No
               SUBFYL.Endors_No   = LI_EndorsNo
               SUBFYL.Sub_SerNo   = - ((GI_UserNo * 1000) + INTEGER(GC_Station)).

        GET-SUBSERNO:
        REPEAT:
            FIND LAST S-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
            ASSIGN LI_SubSerNo = S-SUBFYL.Sub_SerNo + 1.
            ASSIGN SUBFYL.Sub_SerNo = LI_SubSerNo NO-ERROR.
            IF NOT ERROR-STATUS:ERROR AND LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO. /*Reina i added LI_SubSerNo > 0 */
        END.  

        ASSIGN SUBFYL.Sub_Type    = LC_SubType
               SUBFYL.Product     = POLCOM.Product
               SUBFYL.Policy_No   = POLCOM.Policy_No
               SUBFYL.Endors_No   = LI_EndorsNo
               POLCOM.EndPrem     = POLCOM.EndPrem + "," + TRIM(STRING(LI_EndorsNo, ">>>>>>>>9"))
                                                   + "," + TRIM(STRING(LI_SubSerNo, ">>>>>>>>9"))
               SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
               SUBFYL.Cur_Code    = POLCOM.Cur_Code
               SUBFYL.Src_of_Bus  = POLCOM.Src_of_Bus
               SUBFYL.PIN         = POLCOM.PIN
               SUBFYL.Inception   = PD_Inception
               SUBFYL.Expiry      = LD_Expiry
               SUBFYL.Issued      = TODAY
               SUBFYL.Is_Issued   = YES
               SUBFYL.Sub_Journal = BRANCH.Sub_Journal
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
               SUBFYL.FC_StpCost  = LD_StpCost
               SUBFYL.FC_TaxCost  = LD_TaxCost
               SUBFYL.LC_StpCost  = LD_StpCostLC
               SUBFYL.LC_TaxCost  = LD_TaxCostLC
               SUBFYL.Discount    = LD_RefDiscount
               SUBFYL.AddDiscount = 0
               SUBFYL.FC_Net      = LD_NetFirst
               SUBFYL.FC_Charges  = LD_ChargesFirst + LD_StpTaxRef
               SUBFYL.FC_Cost     = LD_CostFirst
               SUBFYL.FC_Fixed    = LD_FixedFirst
               SUBFYL.FC_Stamps   = LD_StampsFirst
               SUBFYL.FC_Tax      = LD_TaxFirst
               SUBFYL.FC_Total    = LD_TotalFirst   + LD_StpTaxRef
               SUBFYL.LC_Net      = LD_NetLC
               SUBFYL.LC_Charges  = LD_ChargesLC    + LD_StpTaxRefLC
               SUBFYL.LC_Cost     = LD_CostLC
               SUBFYL.LC_Fixed    = LD_FixedLC
               SUBFYL.LC_Stamps   = LD_StampsLC
               SUBFYL.LC_Tax      = LD_TaxLC
               SUBFYL.LC_Total    = LD_TotalLC      + LD_StpTaxRefLC
               SUBFYL.PrmRefDate  = LD_PosIssued.

        {insur\AddStamps.i}
        IF SUBFYL.FC_Total <> 0 OR
           SUBFYL.LC_Total <> 0 THEN DO:
           CREATE UNPAID.
           ASSIGN UNPAID.ReferCode     = (IF LC_SubType = "7" THEN "REF#" ELSE "POL#")
                  UNPAID.SerialNo      = LI_SubSerNo
                  UNPAID.Product       = POLCOM.Product
                  UNPAID.Policy_No     = POLCOM.Policy_No
                  UNPAID.ReferNo       = POLCOM.Pol_SerNo
                  UNPAID.PIN           = POLCOM.Acc_PIN 
                  UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
                  UNPAID.Agt_Code      = POLCOM.Agt_Code
                  UNPAID.DueDate       = SUBFYL.Issued
                  UNPAID.Discount      = SUBFYL.Discount
                  LD_DiscountLC        = ROUND((SUBFYL.Discount * LD_PolCurRate), 0)
                  /* Collector Based on Mode of Payment */
                  UNPAID.CollectorCode = LC_Collector
                  UNPAID.Col_Code      = POLCOM.Agt_Code  /* POLCOM.Col_Code */
                  UNPAID.Cur_Code      = POLCOM.Cur_Code
                  UNPAID.TotalFC       = SUBFYL.FC_Total
                  UNPAID.TotalLC       = SUBFYL.LC_Total
                  UNPAID.DiffXchng     = 0.
    
           CASE SUBFYL.Sub_Status:
               WHEN "P" THEN DO:
                   ASSIGN UNPAID.PaidDate    = TODAY
                          UNPAID.PaidFC      = UNPAID.TotalFC - UNPAID.Discount
                          UNPAID.PaidLC      = UNPAID.TotalLC - LD_DiscountLC
                          UNPAID.UnclearedFC = 0 
                          UNPAID.UnclearedLC = 0
                          UNPAID.Prm_Status = "P".
               END.
               OTHERWISE DO:
                   ASSIGN UNPAID.PaidDate    = ?
                          UNPAID.PaidFC      = 0
                          UNPAID.PaidLC      = 0
                          UNPAID.UnclearedFC = 0
                          UNPAID.UnclearedLC = 0
                          UNPAID.Prm_Status  = "U".
               END.
           END CASE.

           IF UNPAID.TotalFC = 0 THEN 
               ASSIGN UNPAID.PaidDate   = TODAY
                      UNPAID.Prm_Status = "P"
                      SUBFYL.Sub_Status = "P".
                
           /****** IF PAID CREATE COMFYL Record ***********************/
           IF UNPAID.Prm_Status = "P" AND 
               SUBFYL.Is_Issued       AND
               SUBFYL.Com_Rate <> 0   AND
               SUBFYL.FC_Net   <> 0   THEN DO:
               RUN insur\CrSubCom.p (BUFFER POLCOM, 
                                     BUFFER SUBFYL,
                                     BUFFER PRODUCT,
                                     BUFFER PRODSTR).
               IF RETURN-VALUE <> "" THEN DO:
                   LC_WORK = RETURN-VALUE.
                   UNDO ISSUE-BLOCK, RETURN LC_WORK.
               END.
           END.
        END.
        ELSE DO:
           ASSIGN SUBFYL.Sub_Status = "P".
        END.
    /*    IF PRODUCT.Category = "H" THEN DO:
           IF LD_CRefPrem = LD_NetFirst THEN DO:
               FOR EACH GRPMBSI WHERE GRPMBSI.Grp_Serno = POLCOM.Pol_SerNo:
                   LC_MBSIprog = GetProgram("Insur\KnclPremCover.p",GL_Develop).
                   RUN VALUE(LC_MBSIprog)(BUFFER POLCOM, BUFFER PRODUCT, GRPMBSI.PIN, GRPMBSI.GCV_BNFID, PD_Inception,
                                                  OUTPUT LN_CoverPrem, OUTPUT LN_CvrTotPrem, OUTPUT LN_CoverChrg, OUTPUT LD_Issued).
                   CREATE B-GRPMBSI.
                   BUFFER-COPY GRPMBSI TO B-GRPMBSI
                       ASSIGN GRPMBSI.BordNo = LI_EndorsNo.
               END.
           END.
           ELSE DO:
               FOR EACH GRPMBSI WHERE GRPMBSI.Grp_Serno = POLCOM.Pol_SerNo:
                   LC_MBSIprog = GetProgram("Insur\KnclPremCoverRat.p",GL_Develop).
                   RUN VALUE(LC_MBSIprog)(BUFFER POLCOM, BUFFER PRODUCT, GRPMBSI.PIN, GRPMBSI.GCV_BNFID, PD_Inception, (LD_CRefPrem / LD_NetFirst),
                                                     OUTPUT LN_CoverPrem, OUTPUT LN_CvrTotPrem, OUTPUT LN_CoverChrg, OUTPUT LD_Issued).
                   CREATE B-GRPMBSI.
                   BUFFER-COPY GRPMBSI TO B-GRPMBSI
                       ASSIGN GRPMBSI.BordNo = LI_EndorsNo.
               END.
           END.
        END.  */

        ASSIGN LD_RIPrem = (IF PRODUCT.Category = "M" 
                                 THEN LD_RefPrem
                            ELSE SUBFYL.FC_Net).
        RUN insur\RICancel.p (BUFFER POLCOM, BUFFER PRODUCT, LD_RIPrem, LI_EndorsNo).
        IF RETURN-VALUE <> "" THEN
            UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
        LR_DocRecID = ?.
        /****** Create Accounting Document *************************/   
        IF SUBFYL.Is_Issued THEN DO:
            IF SUBFYL.FC_Total <> 0 OR
                SUBFYL.LC_Total <> 0 THEN DO:
                RUN insur\GSubAcc.p (BUFFER POLCOM, 
                                     BUFFER SUBFYL,
                                     BUFFER PRODUCT,
                                     0,
                                     0,
                                     OUTPUT LR_DocRecID).
                IF RETURN-VALUE <> "" THEN DO:
                    ASSIGN LC_WORK = RETURN-VALUE.
                    UNDO ISSUE-BLOCK, RETURN LC_WORK.
                END.
            END.
            DO: 
                IF LD_StpTaxRef <> 0 THEN DO:   /* Generate Stamps & Taxes Document */
                    ASSIGN LL_Work    = (LC_Refund = "1")   /* On Agent? */
                           LC_Program = GetProgram("insur\GStpTax.p", GL_Develop).
                    RUN VALUE(LC_Program) (BUFFER SUBFYL, 
                                           BUFFER PRODUCT,
                                           BUFFER SYSENV,
                                           - LD_StpTaxRef, 
                                           - LD_StpTaxRefLC,
                                           LL_Work,
                                           "C",            /* Cancellation */
                                           OUTPUT LR_RecID).
                    IF RETURN-VALUE <> "" THEN DO:
                        ASSIGN LC_WORK = RETURN-VALUE.
                        UNDO ISSUE-BLOCK, RETURN LC_WORK.
                    END.
                END.  
                IF LD_AgtShare <> 0 THEN DO:
                    LD_AgtShareLC = ROUND((LD_AgtShare * LD_CVRate), LI_LCDec).
                    RUN insur\CrStpTax.p (BUFFER SUBFYL, 
                                          LD_AgtShare,
                                          LD_AgtShareLC).
                    IF RETURN-VALUE <> "" THEN DO:
                        ASSIGN LC_WORK = RETURN-VALUE.
                        UNDO ISSUE-BLOCK, RETURN LC_WORK.
                    END.
                END.
            END.
            IF LL_RollBack THEN DO:
                IF LR_DocRecID <> ? THEN DO:
                    FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_DocRecID NO-LOCK NO-ERROR.
                    IF NOT AVAILABLE GLDOCHDR THEN DO:
                        MESSAGE "Could not Find Document!" SKIP(1)
                            VIEW-AS ALERT-BOX ERROR.
                        UNDO ISSUE-BLOCK, RETURN "ERROR".
                    END.
                END.
                ASSIGN LL_WORK = NO.
                MESSAGE "ROLL-BACK OPTION" SKIP(1)
                    "Commit Transaction?" SKIP(1)
                    VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                    TITLE "Roll-Back Option..."
                    UPDATE LL_WORK.
                IF NOT LL_Work THEN DO:
                    LC_Work = GC_Dir + "GLDocErr.txt".
                    IF LR_DocRecID <> ? THEN
                        RUN acc\gl\R-AcDoc.p (RECID(GLDOCHDR), OUTPUT LC_WORK).
                    RUN DumpRIRecords.
                    RUN util\ViewFilD.w (LC_WORK).
                    IF LD_StpTaxRef <> 0 THEN DO:
                        RUN acc\gl\R-AcDoc.p (LR_RecID, OUTPUT LC_WORK).
                        RUN util\ViewFilD.w (LC_WORK).
                    END.
                    UNDO ISSUE-BLOCK, RETURN "ERROR".
                END.  
            END.
        END.

        /****** Create DOCPRINT Record *************************/   
        IF SUBFYL.Is_Issued THEN DO:
            RUN insur\CrPrnDoc.p (BUFFER POLCOM,
                                  "11",         /* Policy Cancellation */
                                  SUBFYL.Sub_SerNo,
                                  "").
            IF RETURN-VALUE <> "" THEN
                UNDO ISSUE-BLOCK, RETURN "ERROR".
        END.
    END.  /*end issue-block */


RETURN "".
END PROCEDURE .

PROCEDURE CheckRICessions :

    {insur\ManRICss.i}

RETURN "".
END PROCEDURE.



        
