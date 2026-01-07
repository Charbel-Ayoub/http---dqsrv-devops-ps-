/*   File: insur\NxtRecpt.p
  Purpose: Issue Next Premium for an In Force Policy
*/
{incl\sysvar.i}
{incl\GetProg.i}
{incl\RollBack.i}

&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE  TRANSITORY-ACC   "_GL-TRANSITORY"
&SCOPED-DEFINE  PREMIUM-INCOME   "REG-ACC-PROD"
&SCOPED-DEFINE  GL-COMMISSION    "_GL-COMMISSION"
&SCOPED-DEFINE  DUE-DISCOUNTS    "DUE-DISCOUNTS"

DEF PARAMETER BUFFER POLCOM FOR POLCOM.

DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR i               AS INT   NO-UNDO.
DEF VAR LC_Program      AS CHAR  NO-UNDO.

DEF VAR LD_1CopyLC      AS DEC   NO-UNDO.
DEF VAR LD_CYRate       AS DEC   NO-UNDO.
DEF VAR LI_Rounding     AS INT   NO-UNDO.
DEF VAR LD_Rate         AS DEC   NO-UNDO.
DEF VAR LC_Journal      AS CHAR  NO-UNDO.
DEF VAR LI_RoundUp      AS INT   NO-UNDO.

DEF VAR LD_NetFrq       AS DEC   NO-UNDO.
DEF VAR LD_ChargesFC    AS DEC   NO-UNDO.
DEF VAR LD_FixedFC      AS DEC   NO-UNDO.
DEF VAR LD_StampsFC     AS DEC   NO-UNDO.
DEF VAR LD_TaxFC        AS DEC   NO-UNDO.
DEF VAR LD_TotalFC      AS DEC   NO-UNDO.
DEF VAR LD_NetLC        AS DEC   NO-UNDO.
DEF VAR LD_ChargesLC    AS DEC   NO-UNDO.
DEF VAR LD_FixedLC      AS DEC   NO-UNDO.
DEF VAR LD_StampsLC     AS DEC   NO-UNDO.
DEF VAR LD_TaxLC        AS DEC   NO-UNDO.
DEF VAR LD_TotalLC      AS DEC   NO-UNDO.
DEF VAR LD_DiscountFC   AS DEC   NO-UNDO.
DEF VAR LC_Collector    AS CHAR  NO-UNDO.
DEF VAR LL_TaxExempt    AS LOG   NO-UNDO.
DEF VAR LL_StpExempt    AS LOG   NO-UNDO.
DEF VAR LL_FxdStpExempt AS LOG   NO-UNDO.
DEF VAR LD_StampsRate   AS DEC   NO-UNDO.
DEF VAR LD_MunTaxRate   AS DEC   NO-UNDO.
DEF VAR LD_StpRate      AS DEC   NO-UNDO.
DEF VAR LD_TaxRate      AS DEC   NO-UNDO.
DEF VAR LI_NbrMonth     AS INT   NO-UNDO.

DEF VAR LC_SubStatus    AS CHAR  NO-UNDO.
DEF VAR LC_PaidIn       AS CHAR  NO-UNDO.
DEF VAR LI_PolYear      AS INT   NO-UNDO.
DEF VAR LD_ComRate      AS DEC   NO-UNDO.
DEF VAR LD_IntComRate   AS DEC   NO-UNDO.
DEF VAR LI_SubSerNo     AS INT   NO-UNDO.
DEF VAR LD_NextPremium  AS DATE  NO-UNDO.
DEF VAR LD_Expiry       AS DATE  NO-UNDO.

DEF VAR LC_PremIncAcc AS CHAR    NO-UNDO.
DEF VAR LC_UnpPremAcc AS CHAR    NO-UNDO.
DEF VAR LC_DiscGLAcc  AS CHAR    NO-UNDO.

DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR LI_DocSeq     AS INT     NO-UNDO.

DEF VAR LR_RECID      AS RECID   NO-UNDO.
DEF VAR LI_FirstDocNo AS INT     NO-UNDO.

DEF VAR LD_CCTotal    AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DEC     NO-UNDO.
DEF VAR LD_FCurRate   AS DEC     NO-UNDO.
DEF VAR LD_CYDate     AS DATE    NO-UNDO.
DEF VAR LD_TotDBLC    AS DEC     NO-UNDO.
DEF VAR LD_TotCRLC    AS DEC     NO-UNDO.

DEF VAR LD_DiscountLC AS DEC     NO-UNDO.
DEF VAR LD_DiscountCC AS DEC     NO-UNDO.
DEF VAR LD_AccNetFC   AS DEC     NO-UNDO.
DEF VAR LD_AccNetLC   AS DEC     NO-UNDO.
DEF VAR LD_AccNetCC   AS DEC     NO-UNDO.

DEF VAR LI_PrvCess    AS INT     NO-UNDO.
DEF VAR LD_RINetPrm   AS DEC     NO-UNDO.

DEF VAR LI_FixedStp      AS INT  NO-UNDO.
DEF VAR LL_UseRenewalNos AS LOG  NO-UNDO.
DEF VAR LI_EndorsNo      AS INT  NO-UNDO.

DEF VAR LL_Facultative  AS LOG   NO-UNDO.
DEF VAR LC_AcDocNo      AS CHAR  NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LD_RoundUp      AS DEC   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LI_CCDec        AS INT   NO-UNDO.
DEF VAR LI_MaxEarlyReceipt AS INT  NO-UNDO.
DEF VAR LL_EarlyReceipt    AS LOG  NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-CESSION  NO-UNDO LIKE CESSION.
DEF NEW SHARED TEMP-TABLE T-FACESS   NO-UNDO LIKE FACESS.
DEF NEW SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.
DEF NEW SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.
DEF NEW SHARED TEMP-TABLE T-SUBFYL   NO-UNDO LIKE SUBFYL.

IF LOOKUP(GC_CoDir, "Nisr") > 0 THEN
   ASSIGN LD_RoundUp = 0 
          LI_LCDec   = 3.
ELSE
   ASSIGN LD_RoundUp = 0.49
          LI_LCDec   = 0.

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-POL-CY".
ASSIGN LI_CurDec = INTEGER(ENTRY(3,LC_Work)).

   ASSIGN LL_Work = no
          LC_Work = ""
          LL_Facultative = no
          LI_MaxEarlyReceipt = 30
          LL_FxdStpExempt = (GC_CoDir <> "ADIR")
          LI_Work = POLCOM.Next_Premium - TODAY.
RUN lib\CanDoIt.p ("PolCom", "EarlyReceipt", OUTPUT LL_EarlyReceipt).

RUN lib\SysParam.p ("_SYSTEM.INI", "EARLY-RECEIPT-DAYS", OUTPUT LC_Work).
 IF RETURN-VALUE = "" 
    THEN LI_MaxEarlyReceipt = INTEGER(LC_Work).

 IF LI_Work > LI_MaxEarlyReceipt THEN DO:
    LC_Work = "ATTENTION: There's still " + Trim(String(LI_Work, ">>>9")) + " days for Next Receipt Date.".
    IF NOT LL_EarlyReceipt THEN DO:
       MESSAGE "Policy" POLCOM.Product "/" POLCOM.Policy_No "Still have"
               Trim(String(LI_Work, ">>>9")) + " days till Next RECEIPT." SKIP(1)
               CAPS(GC_CoDir) "SOP Require that, Receipt Issuance Prior to more than" 
               Trim(String(LI_MaxEarlyReceipt, ">>>9")) + " days" SKIP
               "from Next Receipt, should be done by an Authorized User." SKIP(1)
               "Sorry, You're not Authorized to Issue Next Receipt for this Policy Now." SKIP(1)
          VIEW-AS ALERT-BOX INFORMATION.
       RETURN "ERROR".
    END.

 END.
    MESSAGE "Sure you want to Issue Premium Receipt:" SKIP(1)
            "for Policy:" POLCOM.Product "/" POLCOM.Policy_No SKIP
            "Effective:"  STRING(POLCOM.Next_Premium,"99/99/9999") SKIP
            "Net Premium:" TRIM(STRING(POLCOM.Net_Frq,">>>,>>>,>>>,>>9.99<")) "?" SKIP(1)
            LC_Work SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm..."
     UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "ERROR".

    FIND FIRST SYSENV NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
    ASSIGN LD_1CopyLC = SYSENV.LC_Fxd_Stp.
    RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
     IF RETURN-VALUE = "ERROR" THEN RETURN "NO-CC-CY".
    ASSIGN LI_CCDec = INTEGER(ENTRY(3,LC_Work)).

    RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-FIXED-STP", OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN LC_Work = "0".
    LI_FixedStp = INTEGER(LC_Work).

    RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-USE-RNWNO", OUTPUT LC_Work).
    IF RETURN-VALUE = "ERROR" THEN LC_Work = "no".
    LL_UseRenewalNos = (LC_Work = "yes").

    ASSIGN LI_Rounding = (IF POLCOM.Cur_Code <> "01" 
                             THEN (IF GC_CoDir = "Nisr" THEN 0 ELSE 1)
                             ELSE POLCOM.RoundTo).
    RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_CYRate).
    IF RETURN-VALUE <> "" AND NOT GL_Develop THEN RETURN "ERROR".
    RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
    IF RETURN-VALUE = "ERROR" THEN RETURN "OLD-CY-RATES".

    FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN DO:
       MESSAGE "Product:" POLCOM.Product "Not Found!"
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code  NO-LOCK NO-ERROR.
    IF NOT AVAILABLE BRANCH THEN DO:
       MESSAGE "Branch:" PRODUCT.Br_Code "Not Found!"
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    {insur\SeekProdStr.i}
    /* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                   AND PRODSTR.Str_No  = POLCOM.Str_No  NO-LOCK NO-ERROR. */
    IF NOT AVAILABLE PRODSTR THEN DO:
       MESSAGE "Product Strategy:" POLCOM.Str_No "Not Found!"
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.

    FIND TAXRULES WHERE TAXRULES.Reg_Code = "S"
                    AND TAXRULES.Reg_No   = PRODSTR.Stamp_RegNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TAXRULES THEN DO:
       MESSAGE "Stamps Rule#" PRODSTR.Stamp_RegNo "Not Found!"
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    LD_StampsRate = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).
         
    FIND TAXRULES WHERE TAXRULES.Reg_Code = "T"
                    AND TAXRULES.Reg_No   = PRODSTR.Tax_RegNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE TAXRULES THEN DO:
       MESSAGE "Tax Rule#" PRODSTR.Stamp_RegNo "Not Found!"
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    ASSIGN LD_MunTaxRate  = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5))
           LD_NextPremium = POLCOM.Next_Premium.

    RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&UNPAID-PREMIUM}, 
                        (PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                        OUTPUT LC_UnpPremAcc).
    IF RETURN-VALUE = "ERROR" THEN DO:
       MESSAGE "Control A/c: " + {&GL-END-MONTH} + "-" + {&UNPAID-PREMIUM} SKIP
               "Branch: " + PRODUCT.Br_Code + 
               "A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND!"
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END. 
    RUN lib\GetGLAcc.p ({&TRANSITORY-ACC} , {&PREMIUM-INCOME}, 
                        (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                        OUTPUT LC_PremIncAcc).
    IF RETURN-VALUE = "ERROR" THEN DO:
       MESSAGE "Control A/c: " + {&TRANSITORY-ACC} + "-" + {&PREMIUM-INCOME} SKIP
               "Branch: " + PRODUCT.Br_Code + 
               "A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND!"
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END. 
    RUN lib\GetGLAcc.p ({&GL-COMMISSION} , {&DUE-DISCOUNTS}, 
                        (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                        OUTPUT LC_DiscGLAcc).
    IF RETURN-VALUE = "ERROR" THEN DO:
       MESSAGE "Control A/c: " + {&GL-COMMISSION} + "-" + {&DUE-DISCOUNTS} SKIP
               "Branch: " + PRODUCT.Br_Code + 
               "A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND!"
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END. 
    
    ISSUE-RECEIPT:
    DO TRANSACTION
       ON ERROR  UNDO ISSUE-RECEIPT, RETURN "ERROR"
       ON ENDKEY UNDO ISSUE-RECEIPT, RETURN "ERROR"
       ON QUIT   UNDO ISSUE-RECEIPT, RETURN "ERROR"
       ON STOP   UNDO ISSUE-RECEIPT, RETURN "ERROR":
       FIND CURRENT POLCOM EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE POLCOM THEN DO:
          MESSAGE "Policy Record Currently Locked by Another User" SKIP(1)
                  "           Please, Try Sometimes Later."
             VIEW-AS ALERT-BOX INFORMATION.
          UNDO ISSUE-RECEIPT, RETURN "ERROR".
       END.
       FIND LAST SUBFYL USE-INDEX SUBSER EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE SUBFYL THEN DO:
          MESSAGE "Another Subscription is being Issued Now" SKIP(1)
                  "        Please, Try Sometimes Later."
             VIEW-AS ALERT-BOX INFORMATION.
          UNDO ISSUE-RECEIPT, RETURN "ERROR".
       END.
       ASSIGN LI_SubSerNo = SUBFYL.Sub_SerNo + 1.

       FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
                   EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE POLGEN THEN DO:
          MESSAGE "Another Premium Receipt is being Issued Now." SKIP(1)
                  "         Please, Try Sometimes Later."
             VIEW-AS ALERT-BOX INFORMATION.
          UNDO ISSUE-RECEIPT, RETURN "ERROR".
       END.

       /******* Created SUBFYL Record ********************/
       ASSIGN LC_Collector = (IF POLCOM.Col_Code = ""
                                 THEN "%" + POLCOM.Agt_Code
                                 ELSE POLCOM.Col_Code)
              LD_Expiry   = LD_NextPremium
              LI_PolYear  = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
              LI_Work     = INDEX("YHQM",POLCOM.Pay_Frq)
              LI_NbrMonth = INTEGER(ENTRY(LI_Work, "12,6,3,1")).
       IF POLCOM.OldSystem THEN
          LI_PolYear = YEAR(LD_Expiry) - YEAR(POLCOM.Inception) + 1.
       
       RUN lib\AddMth.p (INPUT-OUTPUT LD_Expiry, LI_NbrMonth).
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

       CASE POLCOM.Pay_Mode:
            WHEN "A" THEN DO:                /* in Account  */
                 ASSIGN LC_SubStatus = "P"          /* Paid     */
                        LC_PaidIn    = "A".         /* In A/c   */
             END.
            WHEN "K" THEN DO:                /* Credit Card */
                 FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.ACC_PIN
                                AND CRCARDS.CC_Seq = POLCOM.CC_Seq NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE CRCARDS THEN DO:
                    ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                           LC_PaidIn    = "0".         /* n/a      */
                    MESSAGE "MISSING C/Card#" + TRIM(STRING(POLCOM.PIN,">>>>>>>9")) + "-" + STRING(POLCOM.CC_Seq,"99") SKIP
                            "Receipt Will be Issued As UNPAID."
                        VIEW-AS ALERT-BOX INFORMATION.
                 END.
                 ELSE DO:
                    IF CRCARDS.CC_Expiry < TODAY THEN DO:
                       ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                              LC_PaidIn    = "0".         /* n/a      */
                       MESSAGE "C/Card#" + TRIM(STRING(POLCOM.PIN,">>>>>>>9")) + "-" + STRING(POLCOM.CC_Seq,"99") SKIP
                               "Expired on:" STRING(CRCARDS.CC_Expiry,"99/99/9999") ", therefore" SKIP
                               "Receipt Will be Issued As UNPAID." SKIP(1)
                        VIEW-AS ALERT-BOX INFORMATION.
                    END.
                    ELSE DO:
                       ASSIGN LC_SubStatus = "W"          /* Waiting  */
                              LC_PaidIn    = "K"          /* Crd/Card */
                              LC_Collector = "_" + CRCARDS.CC_ID.
                    END.
                 END.
             END.
            WHEN "B" THEN DO:                /* Bank Order  */
                  FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
                  IF NOT AVAILABLE BANKS THEN DO:
                     ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                            LC_PaidIn    = "0".         /* n/a      */
                     MESSAGE "MISSING Bank - PIN:" + TRIM(STRING(POLCOM.PIN,">>>>>>>9"))
                        VIEW-AS ALERT-BOX ERROR.
                     UNDO ISSUE-RECEIPT, RETURN "ERROR".
                  END.
                  ELSE DO:
                     ASSIGN LC_SubStatus = "W"          /* Unpaid   */
                            LC_PaidIn    = "0"          /* n/a      */
                            LC_Collector = "$" + STRING(BANKS.BankNo,"999") +
                                                 STRING(POLCOM.Acc_PIN_Seq,"999").
                  END.
              END.
             OTHERWISE DO:
                  ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                         LC_PaidIn    = "0".         /* n/a      */
              END.
        END CASE. 

        IF LL_UseRenewalNos THEN
           ASSIGN POLGEN.Rnw_SeqGen  = POLGEN.Rnw_SeqGen + 1
                  LI_EndorsNo        = POLGEN.Rnw_SeqGen.
        ELSE
           ASSIGN POLGEN.End_SeqGen  = POLGEN.End_SeqGen + 1
                  LI_EndorsNo        = POLGEN.End_SeqGen.
        CREATE SUBFYL.
        ASSIGN SUBFYL.Sub_Type    = "3"
               SUBFYL.Product     = POLCOM.Product
               SUBFYL.Policy_No   = POLCOM.Policy_No
               SUBFYL.Endors_No   = LI_EndorsNo
               SUBFYL.Sub_SerNo   = LI_SubSerNo
               SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
               SUBFYL.Cur_Code    = POLCOM.Cur_Code
               SUBFYL.Src_of_Bus  = POLCOM.Src_of_Bus
               SUBFYL.PIN         = POLCOM.PIN
               SUBFYL.Inception   = LD_NextPremium
               SUBFYL.Expiry      = LD_Expiry
               SUBFYL.Issued      = TODAY
               SUBFYL.Is_Issued   = yes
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
               SUBFYL.CC_Seq      = POLCOM.CC_Seq.
        
        ASSIGN LL_TaxExempt  = POLCOM.Computation
               LL_StpExempt  = POLCOM.StpExempt
               LD_StpRate    = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
               LD_TaxRate    = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
               LD_NetFrq     = POLCOM.Net_Frq
               LD_ChargesFC  = ROUND(LD_NetFrq * POLCOM.ChargesPct / 100, LI_CurDec)
               LI_Work       = INTEGER(POLCOM.Cur_Code)
               LD_NetLC      = ROUND((POLCOM.Net_Frq * LD_CYRate) + LD_RoundUp, LI_LCDec)
               LD_ChargesLC  = ROUND((LD_ChargesFC   * LD_CYRate) + LD_RoundUp, LI_LCDec)
               LD_DiscountFC = 0
               LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt 
                                   THEN 0 
                                   ELSE (LI_FixedStp * LD_1CopyLC))
               LD_FixedFC    = ROUND(LD_FixedLC / LD_CYRate, 2).

        IF POLCOM.Disc_Type > "1" THEN DO:     /* Compute Discount */
           IF MONTH(POLCOM.Inception) = MONTH(LD_NextPremium) THEN
              ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1).
           ELSE
              ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))    ).
           IF POLCOM.Disc_Type = "3" OR    /* Renewable Discount */
              (POLCOM.Disc_Type = "2" AND LI_Work = 1) THEN DO:
              IF POLCOM.Disc_Pct = 0 THEN
                 ASSIGN LI_Work = INDEX("YHQM", POLCOM.Pay_Frq)
                        LI_Work = INTEGER(ENTRY(LI_Work, "1,2,4,12"))
                        LD_DiscountFC = ROUND(POLCOM.DiscAmt / LI_Work, 0).
              ELSE
                 ASSIGN LD_DiscountFC = ROUND(LD_NetFrq * POLCOM.Disc_Pct / 100, 0).
           END.
        END.  
         
        RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                           POLCOM.Cur_Code,
                           LD_NetFrq, 
                           INPUT-OUTPUT LD_ChargesFC, 
                           0,        /* Cost */
                           LD_FixedFC,  /* Fixed */
                           LD_StpRate,
                           LD_TaxRate,
                           POLCOM.RoundTo,
                           OUTPUT  LD_StampsFC,
                           OUTPUT  LD_TaxFC,
                           OUTPUT  LD_TotalFC).

        LD_ChargesLC  = ROUND((LD_ChargesFC   * LD_CYRate) + LD_RoundUp, LI_LCDec).
        RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                           "01",
                           LD_NetLC, 
                           INPUT-OUTPUT LD_ChargesLC, 
                           0,           /* Cost */
                           LD_FixedLC,  /* Fixed */
                           LD_StpRate,
                           LD_TaxRate,
                           LI_Rounding,
                           OUTPUT  LD_StampsLC,
                           OUTPUT  LD_TaxLC,
                           OUTPUT  LD_TotalLC).

        ASSIGN SUBFYL.Discount    = LD_DiscountFC
               SUBFYL.AddDiscount = 0
               SUBFYL.FC_Net      = LD_NetFrq
               SUBFYL.FC_Charges  = LD_ChargesFC
               SUBFYL.FC_Cost     = 0
               SUBFYL.FC_Fixed    = LD_FixedFC
               SUBFYL.FC_Stamps   = LD_StampsFC
               SUBFYL.FC_Tax      = LD_TaxFC
               SUBFYL.FC_Total    = LD_TotalFC
               SUBFYL.LC_Net      = LD_NetLC
               SUBFYL.LC_Charges  = LD_ChargesLC
               SUBFYL.LC_Cost     = 0
               SUBFYL.LC_Fixed    = LD_FixedLC
               SUBFYL.LC_Stamps   = LD_StampsLC
               SUBFYL.LC_Tax      = LD_TaxLC
               SUBFYL.LC_Total    = LD_TotalLC
               POLCOM.Next_Premium = SUBFYL.Expiry
               POLCOM.NextRIPrem   = SUBFYL.Expiry.
       IF PRODUCT.Long_Term THEN DO:
          IF MONTH(SUBFYL.Inception) = MONTH(POLCOM.Expiry) THEN DO:
             ASSIGN LI_PrvCess  = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)))
                    LI_Work     = (LI_PrvCess + 1) * 100
                    LI_PrvCess  = POLCOM.Policy_Seq
                    POLCOM.Policy_Seq = LI_Work
                    LD_RINetPrm = POLCOM.Net_Premium.
             RUN CreateRICession.
             IF RETURN-VALUE <> "" THEN
                UNDO ISSUE-RECEIPT, RETURN "ERROR".
          END.
       END.

       {insur\AddStamps.i}
       
       CREATE UNPAID.
       ASSIGN UNPAID.ReferCode     = "POL#"
              UNPAID.SerialNo      = SUBFYL.Sub_SerNo
              UNPAID.Product       = POLCOM.Product
              UNPAID.Policy_No     = POLCOM.Policy_No
              UNPAID.ReferNo       = POLCOM.Pol_SerNo
              UNPAID.PIN           = POLCOM.Acc_PIN 
              UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
              UNPAID.Agt_Code      = POLCOM.Agt_Code
              UNPAID.DueDate       = SUBFYL.Issued
              UNPAID.Discount      = SUBFYL.Discount
              LI_Work              = INTEGER(POLCOM.Cur_Code)
              LD_DiscountLC        = ROUND((SUBFYL.Discount * LD_CYRate) + LD_RoundUp, LI_LCDec)
              /* Collector Based on Mode of Payment */
              UNPAID.CollectorCode = LC_Collector
              UNPAID.Col_Code      = POLCOM.Col_Code
              UNPAID.Cur_Code      = POLCOM.Cur_Code
              UNPAID.TotalFC       = SUBFYL.FC_Total
              UNPAID.TotalLC       = SUBFYL.LC_Total
              UNPAID.DiffXchng     = 0.

       CASE SUBFYL.Sub_Status:
            WHEN "P" THEN DO:
                 ASSIGN UNPAID.PaidDate    = TODAY
                        UNPAID.PaidFC      = SUBFYL.FC_Total - UNPAID.Discount
                        UNPAID.PaidLC      = SUBFYL.LC_Total - LD_DiscountLC
                        UNPAID.UnclearedFC = 0 
                        UNPAID.UnclearedLC = 0
                        UNPAID.Prm_Status  = "P".
             END.
            WHEN "W" THEN DO:
                 ASSIGN UNPAID.PaidDate    = TODAY
                        UNPAID.PaidFC      = SUBFYL.FC_Total - UNPAID.Discount
                        UNPAID.PaidLC      = SUBFYL.LC_Total - LD_DiscountLC
                        UNPAID.UnclearedFC = UNPAID.PaidFC
                        UNPAID.UnclearedLC = UNPAID.PaidLC
                        UNPAID.Prm_Status  = "W".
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

       /* Create A/c Document */
       FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                            AND GLDOCHDR.Station_No  = INTEGER(GC_Station) 
                             NO-LOCK NO-ERROR.
       IF AVAILABLE GLDOCHDR
          THEN LI_DocNo = GLDOCHDR.Doc_No + 1.
          ELSE LI_DocNo = 1.

       ASSIGN LC_Libelle = "Receipt# " + SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>9")) +
                           "/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9")) +
                           " (" + STRING(SUBFYL.Inception,"99/99/9999") + " - " +
                           STRING(SUBFYL.Expiry,"99/99/9999") + ")"
              LD_DiscountLC  = ROUND((SUBFYL.Discount * LD_CYRate) + LD_RoundUp, LI_LCDec).
       RUN CreateDocHdr (LC_Libelle, LI_DocNo).
       IF SUBFYL.Cur_Code = SYSENV.Budget_Cur THEN
          ASSIGN LD_CCTotal    = SUBFYL.FC_Total
                 LD_DiscountCC = SUBFYL.Discount.
       ELSE
          ASSIGN LD_CCTotal    = ROUND(LD_TotalLC    / LD_CCurRate, LI_CCDec)
                 LD_DiscountCC = ROUND(LD_DiscountLC / LD_CCurRate, LI_CCDec).
       /* DEBIT Transaction */
       IF SUBFYL.Pay_Mode = "A" THEN DO:
          FIND ACCOUNTS WHERE ACCOUNTS.PIN     = SUBFYL.Acc_PIN
                          AND ACCOUNTS.PIN_Seq = SUBFYL.Acc_PIN_Seq
                           NO-LOCK NO-ERROR.
          IF NOT AVAILABLE ACCOUNTS THEN DO:
             MESSAGE "A/c: " + TRIM(STRING(SUBFYL.Acc_PIN,">>>>>>>9")) + "-" +
                                   STRING(SUBFYL.Acc_PIN_Seq,"99") + " Not Found"
                VIEW-AS ALERT-BOX ERROR.
             UNDO ISSUE-RECEIPT, RETURN "ERROR".
          END.
          ASSIGN LD_AccNetFC = (SUBFYL.FC_Total - SUBFYL.Discount)
                 LD_AccNetLC = (SUBFYL.LC_Total - LD_DiscountLC)
                 LD_AccNetCC = (LD_CCTotal - LD_DiscountCC)
                 LI_DocSeq   = 1.
          RUN CreateDocDetail (LI_DocNo, LI_DocSeq, SUBFYL.Acc_PIN, SUBFYL.Acc_PIN_Seq, LC_Libelle, SUBFYL.Cur_Code, SUBFYL.Cur_Code,
                               ACCOUNTS.GL_No, -1, 
                               LD_AccNetFC, 
                               LD_AccNetLC,
                               LD_AccNetCC,
                               LD_AccNetFC).
          /* DEBIT Discount if Any */
          IF SUBFYL.Discount > 0 THEN DO:
             LI_DocSeq = LI_DocSeq + 1.
             RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                                  LC_DiscGLAcc, -1,
                                  LD_DiscountLC,
                                  LD_DiscountLC,
                                  LD_DiscountCC, 
                                  SUBFYL.Discount).
          END.
       END.
       ELSE DO:     /* Non Current A/c Receipts */
          LI_DocSeq = 1.
          RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                               LC_UnpPremAcc, -1, 
                               LD_TotalLC, 
                               LD_TotalLC, 
                               LD_CCTotal, 
                               LD_TotalFC).
       END.

       /* CREDIT Transaction */
       LI_DocSeq = LI_DocSeq + 1.
       RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                            LC_PremIncAcc, 1, 
                            LD_TotalLC, 
                            LD_TotalLC, 
                            LD_CCTotal, 
                            LD_TotalFC).
       FOR EACH T-CESSION WHERE T-CESSION.FacSAR > 0 NO-LOCK:
           RUN insur\GRecFac.p (T-CESSION.Pol_SerNo, SUBFYL.Endors_No).
           IF RETURN-VALUE  <> "" THEN
              UNDO ISSUE-RECEIPT, RETURN "ERROR".
           FOR EACH T-GLDOCHDR WHERE T-GLDOCHDR.Doc_No > LI_FirstDocNo:
               DELETE T-GLDOCHDR.
           END.
           FIND LAST T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = GC_Fiscal
                                  AND T-GLDOCDET.Station_No  = INTEGER(GC_Station)
                                  AND T-GLDOCDET.Doc_No      = LI_FirstDocNo NO-LOCK NO-ERROR.
           LI_Work = (IF AVAILABLE T-GLDOCDET THEN T-GLDOCDET.Doc_Seq ELSE 0).
           FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Doc_No > LI_FirstDocNo:
               ASSIGN LI_Work = LI_Work + 1
                      T-GLDOCDET.Doc_No   = LI_FirstDocNo
                      T-GLDOCDET.Doc_Seq  = LI_Work
                      T-GLDOCDET.Doc_Date = TODAY.
           END.
       END.

       IF UNPAID.Prm_Status = "P" AND 
          SUBFYL.Is_Issued        AND
          SUBFYL.Com_Rate <> 0    AND
          SUBFYL.FC_Net   <> 0    THEN DO:
          RUN insur\CrSubCom.p (BUFFER POLCOM, 
                                BUFFER SUBFYL,
                                BUFFER PRODUCT,
                                BUFFER PRODSTR).
          IF RETURN-VALUE <> "" THEN DO:
             MESSAGE "Error:" RETURN-VALUE "Occured while Creating Commission Records!" SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             UNDO ISSUE-RECEIPT, RETURN "ERROR".
          END.
       END.

       RUN UpdateDocHdr.
       IF RETURN-VALUE <> "" THEN 
          UNDO ISSUE-RECEIPT, RETURN "ERROR".

       IF LL_Facultative THEN DO:
          FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                            AND FACESS.CSerNo    = (POLCOM.Policy_Seq * 100)
                            AND FACESS.CSign     = 0
                            AND FACESS.FCStatus  = "5":    /* Issued */
              ASSIGN FACESS.DocNo = LC_AcDocNo.
          END.
       END.
       CREATE T-SUBFYL.
       BUFFER-COPY   SUBFYL
                TO T-SUBFYL.

       IF LL_RollBack THEN DO:
          ASSIGN LL_Work = no.
          MESSAGE "ROLL-BACK OPTION" SKIP(1)
                  "Commit Transaction?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Roll-Back Option..."
           UPDATE LL_Work.
          IF NOT LL_Work THEN DO:
             RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
             RUN DumpRIRecords.
             RUN util\ViewFilD.w (LC_WORK).
             UNDO ISSUE-RECEIPT, RETURN "ERROR".
          END.
       END.
    END. /* TRANSACTION */

    /* Print Due From Advice Now? */
    ASSIGN LL_Work = no.
    MESSAGE "Receipt no:" TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9")) "was Generated" SKIP
            "for Policy:" SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>9")) SKIP
            "From:" STRING(SUBFYL.Inception,"99/99/9999") "To:" STRING(SUBFYL.Expiry,"99/99/9999") SKIP(1)
            "     Would you like to Print the Due From Advice Now?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Print Due From Advice Now?"
     UPDATE LL_Work.
   IF LL_Work THEN DO:
      ASSIGN LC_Work = GC_Dir + "DueFrom.Prn"
             LC_Program = GetProgram("insur\reports\D-DueFrm.w", GL_Develop).
      RUN VALUE(LC_Program) (LC_Work, RECID(T-SUBFYL)).
      RUN util\ViewFilD.w (LC_WORK).
   END.

RETURN "".

PROCEDURE CreateRICession :
/*------------------------------------------------------------------------------
  Purpose: Create Long Term Receipt Anniversary R/I Cessions.
------------------------------------------------------------------------------*/
RI-BLOCK:
FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                   AND CESSION.Policy_No = POLCOM.Policy_No
                   AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                   AND CESSION.CSerNo    = (LI_PrvCess * 100)
                   AND CESSION.Rec_Sign  = "0" NO-LOCK
    ON ERROR  UNDO RI-BLOCK, RETURN "ERROR"
    ON ENDKEY UNDO RI-BLOCK, RETURN "ERROR"
    ON QUIT   UNDO RI-BLOCK, RETURN "ERROR"
    ON STOP   UNDO RI-BLOCK, RETURN "ERROR":

    RUN CheckCession.
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".

    CREATE T-CESSION.
    BUFFER-COPY   CESSION
             TO T-CESSION
         ASSIGN T-CESSION.CSerNo      = POLCOM.Policy_Seq * 100
                T-CESSION.Created_on  = SUBFYL.Issued
                T-CESSION.EndorsNo    = LI_EndorsNo
                T-CESSION.C_Inception = SUBFYL.Inception 
                T-CESSION.C_Expiry    = SUBFYL.Expiry
                T-CESSION.NetPremium  = LD_RINetPrm
                T-CESSION.CessStatus  = "9".    /* Proceed */

    IF T-CESSION.FacSAR > 0 THEN DO:
       FIND LAST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                          AND FACESS.CSerNo    = (LI_PrvCess * 100)
                          AND FACESS.CSign     = 0 NO-LOCK NO-ERROR.
       IF NOT AVAILABLE FACESS THEN RETURN "ERROR".
       FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                         AND FACESS.CSerNo    = (LI_PrvCess * 100)
                         AND FACESS.CSign     = 0 NO-LOCK:
           CREATE T-FACESS.
           BUFFER-COPY   FACESS
                    TO T-FACESS
                ASSIGN T-FACESS.CSerNo      = POLCOM.Policy_Seq * 100
                       T-FACESS.C_Inception = SUBFYL.Inception
                       T-FACESS.C_Expiry    = SUBFYL.Expiry
                       T-FACESS.FCStatus    = "5"   /* Issued */
                       T-FACESS.StatusDate  = SUBFYL.Issued
                       T-FACESS.CededPrem   = ROUND(LD_RINetPrm * FACESS.CededPct / 100, LI_CurDec)
                       T-FACESS.OrgCededPrem = T-FACESS.CededPrem
                       T-FACESS.AckDate     = SUBFYL.Issued
                       T-FACESS.AckReceived = yes
                       T-FACESS.CessNotes   = "Renewal#" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9")) +
                                              ",s/n:" + TRIM(STRING(SUBFYL.Sub_SerNo,">>>>>>>>>9"))
                       T-FACESS.StatusDate  = SUBFYL.Issued.
       END.
    END.
END.
RETURN "".
END PROCEDURE.

PROCEDURE CreateDocDetail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PI_DocNo    AS INT      NO-UNDO.
DEF INPUT PARAMETER PI_DocSeq   AS INT      NO-UNDO.
DEF INPUT PARAMETER PI_PIN      AS INT      NO-UNDO.
DEF INPUT PARAMETER PI_PINSeq   AS INT      NO-UNDO.
DEF INPUT PARAMETER PC_Libelle  AS CHAR     NO-UNDO.
DEF INPUT PARAMETER PC_AccCur   AS CHAR     NO-UNDO.
DEF INPUT PARAMETER PC_OrgCur   AS CHAR     NO-UNDO.
DEF INPUT PARAMETER PC_GLNO     AS CHAR     NO-UNDO.
DEF INPUT PARAMETER PI_SIGN     AS INT      NO-UNDO.
DEF INPUT PARAMETER PD_FCAmt    AS DEC      NO-UNDO.
DEF INPUT PARAMETER PD_LCAmt    AS DEC      NO-UNDO.
DEF INPUT PARAMETER PD_CCAmt    AS DEC      NO-UNDO.
DEF INPUT PARAMETER PD_OCAmt    AS DEC      NO-UNDO.

CREATE T-GLDOCDET.
ASSIGN T-GLDOCDET.Fiscal_Year = GC_Fiscal
       T-GLDOCDET.Station_No  = INTEGER(GC_Station)
       T-GLDOCDET.Doc_No      = PI_DocNo
       T-GLDOCDET.Doc_Seq     = PI_DocSeq
       T-GLDOCDET.Doc_Date    = TODAY
       T-GLDOCDET.Third_Party = (PI_PIN > 0)
       T-GLDOCDET.PIN         = PI_PIN
       T-GLDOCDET.PIN_Seq     = PI_PINSeq
       T-GLDOCDET.GL_No       = PC_GLNO
       T-GLDOCDET.Cur_Code    = PC_AccCur
       T-GLDOCDET.Doc_Libelle = PC_Libelle
       T-GLDOCDET.FC_Amount   = (PD_FCAmt * PI_Sign)
       T-GLDOCDET.LC_Amount   = (PD_LCAmt * PI_Sign)
       T-GLDOCDET.CC_Amount   = (PD_CCAmt * PI_Sign)
       T-GLDOCDET.OC_Amount   = PD_OCAmt
       T-GLDOCDET.Org_Cur     = PC_OrgCur
       T-GLDOCDET.Anl_Status  = ""
       T-GLDOCDET.Formula_ID  = "".

RETURN "".
END PROCEDURE.

PROCEDURE CreateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Libel AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_DocNo LIKE GLDOCHDR.Doc_No NO-UNDO.

CREATE T-GLDOCHDR.
ASSIGN T-GLDOCHDR.Fiscal_Year  = GC_Fiscal
       T-GLDOCHDR.Station_No   = INTEGER(GC_Station)
       T-GLDOCHDR.Doc_No       = PI_DocNo
       T-GLDOCHDR.Doc_Date     = TODAY
       T-GLDOCHDR.Doc_Source   = "S3"
       T-GLDOCHDR.Doc_Desc     = PC_Libel
       T-GLDOCHDR.LC_Credit    = 0
       T-GLDOCHDR.LC_Debit     = 0
       T-GLDOCHDR.Link_Type    = ""
       T-GLDOCHDR.Link_Refer   = ""
       T-GLDOCHDR.Nbr_Details  = 0
       T-GLDOCHDR.User_No      = GI_UserNo
       T-GLDOCHDR.Balanced     = no
       T-GLDOCHDR.Posted       = no
       T-GLDOCHDR.Reversed     = no
       LI_FirstDocNo = PI_DocNo.

RETURN "".
END PROCEDURE.

PROCEDURE UpdateDocHdr :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Balanced AS LOG NO-UNDO.
ASSIGN LL_Balanced = no.
FOR EACH T-GLDOCHDR:
    FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                          AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                          AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
        ASSIGN T-GLDOCHDR.Nbr_Details = T-GLDOCHDR.Nbr_Details + 1.
        IF T-GLDOCDET.LC_Amount < 0
           THEN T-GLDOCHDR.LC_Debit  = T-GLDOCHDR.LC_Debit  - T-GLDOCDET.LC_Amount.
           ELSE T-GLDOCHDR.LC_Credit = T-GLDOCHDR.LC_Credit + T-GLDOCDET.LC_Amount.
    END.
    ASSIGN T-GLDOCHDR.Balanced = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit)
           LL_Balanced = T-GLDOCHDR.Balanced.
END.

IF NOT LL_Balanced THEN RETURN "ERROR".

FOR EACH T-GLDOCHDR NO-LOCK:
    CREATE GLDOCHDR.
    BUFFER-COPY T-GLDOCHDR
             TO   GLDOCHDR.
    ASSIGN LR_RECID = RECID(GLDOCHDR).
    FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                          AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                          AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
        CREATE GLDOCDET.
        BUFFER-COPY T-GLDOCDET
                 TO   GLDOCDET.
    END.
    /* Post Created Document */
    RUN acc\gl\Doc-Post.p (LR_RECID).
    IF RETURN-VALUE <> "" THEN DO:
       MESSAGE "Error [" + RETURN-VALUE + "] Occured While Posting Document!" SKIP(1)
              "Please Inform Data Quest Immediately." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       LC_Work = GC_Dir + "GLDocErr.txt".
       RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
       RUN util\ViewFilD.w (LC_WORK).
       RETURN "ERROR".
    END.
    LC_AcDocNo = GLDOCHDR.Fiscal_Year + "/" + STRING(GLDOCHDR.Station_No,"99") + "/" + 
                 TRIM(STRING(GLDOCHDR.Doc_No,">>>>>>>9")).
END.

FOR EACH T-CESSION NO-LOCK:
    CREATE CESSION.
    BUFFER-COPY T-CESSION
             TO   CESSION.
END.
FOR EACH T-FACESS NO-LOCK:
    LL_Facultative = yes.
    CREATE FACESS.
    BUFFER-COPY T-FACESS
             TO   FACESS.
END.

RETURN "".
END PROCEDURE.

{insur\ChkRICss.i}

PROCEDURE DumpRIRecords:
OUTPUT TO VALUE(LC_Work) PAGED PAGE-SIZE 60 APPEND.
DISPLAY "" SKIP "REINSURANCE CESSIONS:" SKIP(1)
   WITH FRAME RIC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH T-CESSION WHERE T-CESSION.Product   = POLCOM.Product
                     AND T-CESSION.Policy_No = POLCOM.Policy_No
                     AND T-CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                     AND T-CESSION.Rec_Sign  <= "3" NO-LOCK:
    DISPLAY T-CESSION.Product + "/" + trim(String(T-CESSION.Policy_No,">>>>>>>9"))
                                 COLUMN-LABEL "Policy No" FORMAT "X(13)"
            T-CESSION.Pol_SerNo  COLUMN-LABEL "Policy s/n"
            T-CESSION.CSerNo     COLUMN-LABEL "Cession#"
            T-CESSION.Class_Code + "-" + STRING(T-CESSION.Path_Seq,"999")
                                 COLUMN-LABEL "R/I Path" FORMAT "X(8)"
            T-CESSION.Created_on COLUMN-LABEL "Created on"
            T-CESSION.Rec_Type   COLUMN-LABEL "T"
            T-CESSION.Rec_Sign   COLUMN-LABEL "+"
            T-CESSION.CessStatus COLUMN-LABEL "S"
            T-CESSION.NetPremium COLUMN-LABEL "Net Premium"
            T-CESSION.Cur_Code   COLUMN-LABEL "CY"
            T-CESSION.Sum_at_Risk
            T-CESSION.Sum_Insured
            T-CESSION.FacPct     COLUMN-LABEL "Fac%"
            T-CESSION.FacSAR
            T-CESSION.QsPct      COLUMN-LABEL "Q/S%"
            T-CESSION.QsSAR 
            T-CESSION.Risk_ID    COLUMN-LABEL "Risk"
            T-CESSION.Risk_No    COLUMN-LABEL "Risk#"
            T-CESSION.C_Inception 
            T-CESSION.C_Expiry 
            T-CESSION.EndorsNo
       WITH FRAME RIC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.
DISPLAY "" SKIP "FACULTATIVE CESSIONS:" AT 15 SKIP(1)
   WITH FRAME FAC-01 DOWN NO-BOX STREAM-IO WIDTH 240.

FOR EACH T-FACESS WHERE T-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                    AND T-FACESS.CSign     < 3 NO-LOCK:
    DISPLAY T-FACESS.Pol_SerNo AT 15 COLUMN-LABEL "Policy s/n"
            T-FACESS.CSerNo          COLUMN-LABEL "Cession#"
            T-FACESS.CSign           COLUMN-LABEL "+"
            T-FACESS.PIN             COLUMN-LABEL "Carrier"
            T-FACESS.FCStatus        COLUMN-LABEL "S"
            T-FACESS.StatusDate      COLUMN-LABEL "Created on"
            T-FACESS.CededPct        COLUMN-LABEL "Ceded%"
            T-FACESS.CededPrem       COLUMN-LABEL "Ceded Net"
            T-FACESS.ComRate         COLUMN-LABEL "Com%"
            T-FACESS.FxdStp          COLUMN-LABEL "Fixed"
            T-FACESS.OrgCededPrem    COLUMN-LABEL "Org.Ceded Net"
            T-FACESS.DocNo           COLUMN-LABEL "A/c Document"
       WITH FRAME FAC-02 DOWN NO-BOX STREAM-IO WIDTH 240.
END.

PAGE.
DISPLAY POLCOM 
   WITH FRAME POL-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

PAGE.
DISPLAY "SUBSCRIPTION RECORD:" SKIP(1)
   WITH FRAME SUB-01 DOWN NO-BOX STREAM-IO WIDTH 240.
DISPLAY SUBFYL 
   WITH FRAME SUB-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

PAGE.
DISPLAY "UNPAID RECORD:" SKIP(1)
   WITH FRAME UNP-01 DOWN NO-BOX STREAM-IO WIDTH 240.
DISPLAY UNPAID
   WITH FRAME UNP-02 SIDE-LABELS COL 10 1 COL NO-BOX STREAM-IO WIDTH 340.

OUTPUT CLOSE.
END PROCEDURE.
