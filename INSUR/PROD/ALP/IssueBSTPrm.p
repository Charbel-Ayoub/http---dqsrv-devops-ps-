/*   File: insur\IssueBSTPrm.p
  Purpose: Issue a Premium in case of Starting State of Portfolio or Booster
    Notes: 
*/
DEF SHARED TEMP-TABLE T-ULPTRANS NO-UNDO LIKE ULPTRANS.

DEF PARAMETER BUFFER POLCOM      FOR  POLCOM.
DEF PARAMETER BUFFER PRODUCT     FOR  PRODUCT.
DEF PARAMETER BUFFER PRODSTR     FOR  PRODSTR.
DEF PARAMETER BUFFER SYSENV      FOR  SYSENV.
DEF PARAMETER BUFFER ULPTRANS    FOR  T-ULPTRANS.

{incl\sysvar.i}
{incl\GetProg.i}
{incl\DQ-LOOKUP.i}

DEF BUFFER B-POLCOM   FOR        POLCOM.
DEF BUFFER B-UNPAID   FOR        UNPAID.
DEF BUFFER B-SUBFYL   FOR        SUBFYL.

DEF VAR LR_DocRecID     AS RECID NO-UNDO.
DEF VAR i             AS INT     NO-UNDO.
DEF VAR j             AS INT     NO-UNDO.
DEF VAR k             AS INT     NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LC_Wrk        AS CHAR    NO-UNDO.
DEF VAR LC_PARAM      AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LL_Work       AS LOG     NO-UNDO.
DEF VAR LD_CYDate     AS DATE    NO-UNDO.
DEF VAR LC_PolCurCode AS CHAR    NO-UNDO.
DEF VAR LD_PolCurRate AS DEC     NO-UNDO.
DEF VAR LL_TaxExempt  AS LOG     NO-UNDO.
DEF VAR LL_StpExempt  AS LOG     NO-UNDO.
DEF VAR LL_FxdStpExempt AS LOG   NO-UNDO.
DEF VAR LI_PolicyNo   AS INT     NO-UNDO.
DEF VAR LI_EndorsNo   AS INT     NO-UNDO.
DEF VAR LC_SubType    AS CHAR    NO-UNDO.
DEF VAR LI_SubSerNo   AS INT     NO-UNDO.

DEF VAR LD_Issued     AS DATE    NO-UNDO.
DEF VAR LC_SubJournal AS CHAR    NO-UNDO.
DEF VAR LC_SubStatus  AS CHAR    NO-UNDO.
DEF VAR LC_PaidIn     AS CHAR    NO-UNDO.
DEF VAR LD_ComRate    AS DEC     NO-UNDO.
DEF VAR LD_IntComRate AS DEC     NO-UNDO.

DEF VAR LD_StampsRate AS DEC     NO-UNDO.
DEF VAR LD_MunTaxRate AS DEC     NO-UNDO.
DEF VAR LD_StpRate    AS DEC     NO-UNDO.
DEF VAR LD_TaxRate    AS DEC     NO-UNDO.
DEF VAR LI_RoundUp    AS INT     NO-UNDO.
DEF VAR LI_RoundLC    AS INT     NO-UNDO.
DEF VAR LD_1CopyLC    AS DEC     NO-UNDO.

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

DEF VAR LL_Facultative  AS LOG   NO-UNDO.
DEF VAR LC_AcDocNo      AS CHAR  NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LD_RoundUp      AS DEC   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LC_Program      AS CHAR  NO-UNDO.
DEF VAR LL_TPProd       AS LOG   NO-UNDO.
DEF VAR LC_FLst         AS CHAR  NO-UNDO.
DEF VAR LC_Plst         AS CHAR  NO-UNDO.
DEF VAR cpPremium       AS CHAR  NO-UNDO.
DEF VAR cpNegPrem       AS CHAR  NO-UNDO.
DEF VAR LL_LRTRN        AS LOG   NO-UNDO.


IF NOT AVAILABLE ULPTRANS THEN RETURN "NO-ULPTRANS".

{INCL\SRC_OF_BUS.I POLCOM.PRODUCT}

IF LOOKUP(GC_CoDir, "Nisr") > 0 THEN
   ASSIGN LD_RoundUp = 0 
          LI_LCDec   = 3.
ELSE
   ASSIGN LD_RoundUp = 0.49
          LI_LCDec   = 0.

ASSIGN LD_DownPaymFC = 0
       LD_DownPaymLC = 0.

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-C/Y".
  ASSIGN LC_PolCurCode = ENTRY(1,LC_Work)
         LI_CurDec     = INTEGER(ENTRY(3,LC_Work))
         LI_WORK       = (POLCOM.Policy_Seq MODULO 100)
         LD_CYDate     = TODAY
         LL_Facultative = no
         LD_1CopyLC   = SYSENV.LC_Fxd_Stp
         cpPremium = GetProgram("lib\Premium.p", GL_Develop)
         cpNegPrem = GetProgram("lib\NegPrem.p", GL_Develop).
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

/* PRODUCT */
  RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-PRODUCT-C/Y".
  FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE BRANCH THEN RETURN "NO-BRANCH".
  LC_SubJournal = BRANCH.Sub_Journal.
  

/************ Issue  *********************************/

ISSUE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON ENDKEY UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON STOP   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON QUIT   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK:
   FIND CURRENT ULPTRANS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE ULPTRANS THEN 
      UNDO ISSUE-BLOCK, RETURN "ULPTRANS-LOCKED".
   FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE POLGEN THEN DO:
      IF LOCKED POLGEN THEN
         UNDO ISSUE-BLOCK, RETURN "GEN-LOCKED".
      UNDO ISSUE-BLOCK, RETURN "GEN-MISSING".
   END.
   ASSIGN LI_EndorsNo       = POLGEN.End_SeqGen + 1
          POLGEN.End_SeqGen = LI_EndorsNo
          LD_Issued         = TODAY.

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
             IF (GC_CoDir = "SNA" AND LOOKUP(POLCOM.Col_Code,"/21,/LA,VIE") > 0) THEN DO:
                 ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                        LC_PaidIn    = "0".         /* n/a      */
             END.
             ELSE DO:
                 FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.ACC_PIN
                                AND CRCARDS.CC_Seq = POLCOM.CC_Seq NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE CRCARDS THEN DO:
                    UNDO ISSUE-BLOCK, RETURN "C/CARD-MISSING".
                 END.
                 ASSIGN LC_SubStatus = "U"          /* Unpaid  */
                        LC_PaidIn    = "K"          /* Crd/Card */
                        LC_Collector = "_" + CRCARDS.CC_ID.
             END.
        END.
        WHEN "B" THEN DO:                /* Bank Order  */
             IF (GC_CoDir = "SNA" AND LOOKUP(POLCOM.Col_Code,"/21,/LA,VIE") > 0) THEN DO:
                  ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                         LC_PaidIn    = "0".         /* n/a      */
             END.
             ELSE DO:
                 FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE BANKS THEN DO:
                    UNDO ISSUE-BLOCK, RETURN "BANK-ORDER-BDL".
                 END.
                 ASSIGN LC_SubStatus = "U"          /* Unpaid   */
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
   ASSIGN SUBFYL.Sub_Type    = "1"
          SUBFYL.Product     = POLCOM.Product
          SUBFYL.Policy_No   = POLCOM.POLICY_NO
          SUBFYL.Endors_No   = LI_EndorsNo
          SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
          SUBFYL.Cur_Code    = POLCOM.Cur_Code
          SUBFYL.Src_of_Bus  = (IF LL_TPProd THEN "1" ELSE POLCOM.Src_of_Bus)
          SUBFYL.PIN         = POLCOM.PIN
          SUBFYL.Inception   = (IF ulptrans.trn_type = "I" THEN ULPTRANS.TRN_VDate ELSE POLCOM.INCEPTION)
          SUBFYL.Expiry      = SUBFYL.Inception
          SUBFYL.Issued      = TODAY
          SUBFYL.Is_Issued   = yes
          SUBFYL.Sub_Journal = LC_SubJournal
          SUBFYL.Sub_Status  = LC_SubStatus
          SUBFYL.Acc_Dest    = PRODUCT.Acc_Dest
          SUBFYL.Agt_Code    = POLCOM.Agt_Code
          SUBFYL.IntrodAgt   = POLCOM.IntrodAgt
          SUBFYL.Com_Rate    = 1
          SUBFYL.IntrodComRate = LD_IntComRate
          SUBFYL.Paid_in     = LC_PaidIn
          SUBFYL.Pay_Frq     = "S"
          SUBFYL.Pay_Mode    = POLCOM.Pay_Mode
          SUBFYL.Who_Pays    = POLCOM.Who_Pays
          SUBFYL.Acc_PIN     = POLCOM.Acc_PIN 
          SUBFYL.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
          SUBFYL.CC_Seq      = POLCOM.CC_Seq
          SUBFYL.AgencyNo    = POLCOM.AgencyNo.

     ASSIGN LL_TaxExempt = POLCOM.Computation
            LL_StpExempt = POLCOM.StpExempt
            LL_FxdStpExempt = (LOOKUP(GC_CoDir, "ADIR,Medgulf") = 0)
            LD_StpRate   = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
            LD_TaxRate   = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate).
  
     ASSIGN LD_NetFirst = ULPTRANS.Trn_Amount 
            LD_NetLC    = ROUND((LD_NetFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
            LD_DiscountFC = 0
            LD_FixedLC    = (IF LL_StpExempt AND LL_FxdStpExempt
                                THEN 0 
                                ELSE (POLCOM.Nbr_Copies * LD_1CopyLC))
            LD_FixedFirst = (IF LL_StpExempt AND LL_FxdStpExempt 
                                THEN 0 
                                ELSE ROUND((LD_FixedLC / LD_PolCurRate), LI_CurDec) ).
                            /*(IF LL_StpExempt AND LL_FxdStpExempt THEN 0 ELSE POLCOM.Fixed_Stamps).*/                                                                              

     IF ULPTRANS.trn_cost = 0 THEN ASSIGN ULPTRANS.trn_cost = LD_FixedFirst.
     
     IF POLCOM.Src_of_Bus = "0" THEN          /* Direct Business */
        ASSIGN LD_ChargesFirst = ROUND(LD_NetFirst * POLCOM.ChargesPct / 100, LI_CurDec)
               LD_CostFirst    = ULPTRANS.trn_cost  - LD_FixedFirst
               LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec)
               LD_CostLC       = (IF POLCOM.Cur_Code = "01" 
                                     THEN ULPTRANS.trn_cost 
                                     ELSE ROUND((ULPTRANS.trn_cost * LD_PolCurRate) + LD_RoundUp, LI_LCDec))
               LD_CostLC       = (IF LD_CostFirst = 0 THEN 0 ELSE LD_CostLC - LD_FixedLC).
     ELSE
        ASSIGN LD_ChargesFirst = 0
               LD_CostFirst    = 0
               LD_ChargesLC    = 0
               LD_CostLC       = 0.
      
     RUN VALUE(cpPremium) (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, 
                        INPUT-OUTPUT LD_ChargesFirst, 
                        LD_CostFirst, LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp,
                        OUTPUT  LD_StampsFirst,
                        OUTPUT  LD_TaxFirst,
                        OUTPUT  LD_TotalFirst).
     
     IF POLCOM.Cur_Code = "01" THEN DO:
        ASSIGN LD_NetLC      = LD_NetFirst
               LD_ChargesLC  = LD_ChargesFirst
               LD_CostLC     = LD_CostFirst
               LD_FixedLC    = LD_FixedFirst
               LD_StampsLC   = LD_StampsFirst
               LD_TaxLC      = LD_TaxFirst
               LD_TotalLC    = LD_TotalFirst.
     END.
     ELSE DO:
        ASSIGN LD_ChargesLC = ROUND((LD_ChargesFirst * LD_PolCurRate) + LD_RoundUp, LI_LCDec).
        RUN VALUE(cpPremium) (POLCOM.Src_of_Bus, "01", LD_NetLC, 
                           INPUT-OUTPUT LD_ChargesLC, 
                           LD_CostLC, LD_FixedLC, LD_StpRate, LD_TaxRate, LI_RoundLC,
                           OUTPUT  LD_StampsLC,
                           OUTPUT  LD_TaxLC,
                           OUTPUT  LD_TotalLC).
     END.
     ASSIGN SUBFYL.Discount    = LD_DiscountFC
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
            SUBFYL.LC_Total    = LD_TotalLC
            SUBFYL.PrmRefDate  = TODAY.
   
   CREATE UNPAID.
   ASSIGN UNPAID.ReferCode     = "POL#" 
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
          UNPAID.CollectorCode = LC_Collector
          UNPAID.Col_Code      = POLCOM.Col_Code
          UNPAID.Cur_Code      = POLCOM.Cur_Code
          UNPAID.TotalFC       = SUBFYL.FC_Total
          UNPAID.TotalLC       = SUBFYL.LC_Total
          UNPAID.DiffXchng     = 0.

   /*IF ulptrans.trn_type = "I" THEN DO:
       ASSIGN LC_FLst = ""
              LC_Plst = "".
       DO LI_WORK = 1 TO NUM-ENTRIES(ULPTRANS.Fund_in):
           ASSIGN LC_WORK = ENTRY(LI_WORK,ULPTRANS.Fund_in)
                  LC_FLst = LC_FLst + "," + ENTRY(1,LC_WORK,"=")
                  LC_Plst = LC_Plst + "," + ENTRY(2,LC_WORK,"=").
        END.
        
        ASSIGN LC_FLst = SUBSTR(LC_FLst,2)
               LC_Plst = SUBSTR(LC_Plst,2)
               UNPAID.OtherData     = "I/FUND:" + LC_FLst + ";" + LC_Plst + "|".
   END.*/
   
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
   LC_Wrk = (IF ulptrans.trn_type = "I" THEN "BST" ELSE "SSOP").
   LC_PARAM = "ACQ_AMT^" + STRING(ULPTRANS.TRN_FEES) + " @" +
              "NET_AMT^" + STRING(ULPTRANS.TRN_AMOUNT - ULPTRANS.TRN_FEES) + " @" +
              "COM_AMT^1:" + DQ-LOOKUP("COM_AMT",ULPTRANS.Surr_out_Acc,"0","=|") + " @" +
              "FUNDCODE^" + ulptrans.fund_in + " @".
   RUN INSUR\PROD\ALP\ALPPREMIUM.P(BUFFER UNPAID, BUFFER SUBFYL, LC_PARAM , LC_Wrk).
   IF RETURN-VALUE <> "" THEN DO:
      UNDO ISSUE-BLOCK, RETURN "ALP PREMIUM ERROR - " + RETURN-VALUE.
   END.
  
   /*
   IF PRODUCT.ALPRODUCT THEN DO:
        IF ulptrans.trn_type = "I" THEN DO: /* irregular premium */
            RUN ALPPremium_BST  (OUTPUT LL_LRTRN).
            IF NOT LL_LRTRN THEN UNDO ISSUE-BLOCK, RETURN "ALP PREMIUM ERROR - " + RETURN-VALUE.
        END.
        ELSE DO: /* starting state of portfolio */
            RUN ALPPremium_PRM (OUTPUT LL_LRTRN).
            IF NOT LL_LRTRN THEN UNDO ISSUE-BLOCK, RETURN "ALP PREMIUM ERROR - " + RETURN-VALUE.
        END.
   END.
   */
   /****** IF PAID CREATE COMFYL Record ***********************/
   IF UNPAID.Prm_Status = "P" AND 
      SUBFYL.Is_Issued       /* AND
      SUBFYL.Com_Rate <> 0    AND
      SUBFYL.FC_Net   <> 0 */   THEN DO:
      ASSIGN SUBFYL.Sub_Status = "P"
             LC_Program = GetProgram("insur\CrSubCom.p", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER SUBFYL,
                            BUFFER PRODUCT, BUFFER PRODSTR).
      IF RETURN-VALUE <> "" THEN DO:
         LC_WORK = RETURN-VALUE.
         UNDO ISSUE-BLOCK, RETURN LC_WORK.
      END.
   END.
  
   /****** Create Accounting Document *************************/        
   IF SUBFYL.Is_Issued THEN DO:
      LC_Program = GetProgram("insur\GSubAcc.p", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER SUBFYL,
                           BUFFER PRODUCT, LD_DownPaymFC, LD_DownPaymLC,
                           OUTPUT LR_DocRecID).
      IF RETURN-VALUE <> "" THEN DO:
         ASSIGN LC_WORK = RETURN-VALUE.
         UNDO ISSUE-BLOCK, RETURN LC_WORK.
      END.
      /*IF LL_Facultative THEN DO:
         FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_DocRecID NO-LOCK NO-ERROR.
         IF NOT AVAILABLE GLDOCHDR THEN DO:
            UNDO ISSUE-BLOCK, RETURN "NEW-DOC-NOT-FOUND".
         END.
         LC_AcDocNo = GLDOCHDR.Fiscal_Year + "/" + STRING(GLDOCHDR.Station_No,"9999") + "/" + 
                      TRIM(STRING(GLDOCHDR.Doc_No,">>>>>>>9")).
         FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                           AND FACESS.FCStatus  = "5":    /* Issued */
             ASSIGN FACESS.DocNo = LC_AcDocNo.
         END.
      END.*/
      
      ASSIGN ULPTRANS.ReferCode = UNPAID.ReferCode
             ULPTRANS.SerialNo  = UNPAID.SerialNo.

      FIND CURRENT ULPTRANS NO-LOCK NO-ERROR.
      /****** Create DOCPRINT Record *************************/ 
      LC_Program = GetProgram("insur\CrPrnDoc.p", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM,
                             "01",         /* Policy/Amendment/Booster */
                             SUBFYL.Sub_SerNo, "").
   END.
     
END. /* ISSUE-BLOCK */
RETURN "".
/*
PROCEDURE ALPPremium_Prm:
DEF OUTPUT PARAM PL_LRTRN AS LOG NO-UNDO.

{INSUR\ALPPREMIUM.I "1"} 
ASSIGN PL_LRTRN = LRTRN.
END PROCEDURE.

PROCEDURE ALPPremium_BST:
DEF OUTPUT PARAM PL_LRTRN AS LOG NO-UNDO.

{INSUR\ALPPREMIUM.I "I"}
ASSIGN PL_LRTRN = LRTRN.
END PROCEDURE.
*/

/* eof insur\IssuePrm.p */
