DEF INPUT  PARAMETER pi_polserno   AS INT  NO-UNDO.

DEF OUTPUT PARAMETER Ld_AmdAmt     AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER Ld_AmdAmtLc   AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER LI_subSeq     AS INT  NO-UNDO.

DEF VAR LD_CCurRate     AS DEC NO-UNDO.
DEF VAR LD_1CopyLC      AS DEC NO-UNDO.
DEF VAR LI_RoundUp      AS INT NO-UNDO.
DEF VAR LL_TaxExempt    AS LOG NO-UNDO.
DEF VAR LL_StpExempt    AS LOG NO-UNDO.
DEF VAR LD_TOTAL_PREMIUM AS DEC NO-UNDO.
def var LC_PRDALP	AS CHAR NO-UNDO.
def var LI_FLTSEQ	AS INT	NO-UNDO.
DEF VAR LD_StrCost  AS DEC  NO-UNDO.
DEF VAR LI_SeqNo    AS INT  NO-UNDO.
DEF VAR             Lc_BrCode      AS CHAR  NO-UNDO.
DEF VAR             LC_Collector   AS CHAR  NO-UNDO.
DEF VAR             LC_SubStatus   AS CHAR  NO-UNDO.
DEF VAR             LC_PaidIn      AS CHAR  NO-UNDO.
DEF VAR             LI_SubSerNo    AS INT   NO-UNDO.
DEF VAR             LI_EndorsNo    AS INT   NO-UNDO.
DEF VAR             LR_DocRecID    AS RECID NO-UNDO.
DEF VAR             LR_NewRec      AS RecId NO-UNDO.
DEF VAR             LC_LogMsg      AS CHAR  NO-UNDO.
DEF VAR             LI_NDays       AS INT   NO-UNDO.
DEF VAR             LD_StampsLC    AS DEC   NO-UNDO.
DEF VAR             LD_TaxLc       AS DEC   NO-UNDO.
DEF VAR             LD_TotalLc     AS DEC   NO-UNDO.
DEF VAR             LI_RoundLc     AS INT   NO-UNDO.
DEF VAR             LL_TPPROD      AS LOG   NO-UNDO.
DEF VAR             LD_ChargesLC   AS DEC   NO-UNDO.
DEF VAR             Ld_Charges     AS DEC   NO-UNDO.
DEF VAR             LD_FixedLc     AS DEC   NO-UNDO.
DEF VAR             LD_Tax         AS DEC   NO-UNDO.
DEF VAR             LD_StampsRate  AS DEC   NO-UNDO.
DEF VAR             LD_MunTaxRate  AS DEC   NO-UNDO.
DEF VAR             LD_Costlc      AS DEC   NO-UNDO.
DEF VAR             LD_COST        AS DEC   NO-UNDO.
DEF VAR             LI_Copies      AS INT  /*INIT 2*/ NO-UNDO.
DEF VAR             LD_Fixed_Stamps AS DEC  NO-UNDO.
DEF VAR             LD_Stamps       AS DEC  NO-UNDO.
DEF VAR             LD_Total        AS DEC  NO-UNDO.
DEF VAR             LD_PolCurRate   AS DEC  NO-UNDO.
DEF VAR             LC_WORK         AS CHAR NO-UNDO.
DEF VAR             LC_CURDES       AS CHAR NO-UNDO.
DEF VAR             LI_CurDec       AS INT  NO-UNDO.
DEF VAR             LC_CurDesc      AS CHAR NO-UNDO.
DEF VAR             LI_LCDec        AS INT  NO-UNDO.
DEF VAR             LD_StpRate      AS DEC  NO-UNDO.
DEF VAR             LD_TaxRate      AS DEC  NO-UNDO.
DEF BUFFER          S-Subfyl  FOR SUBFYL.

   {incl\sysvar.i}
   {incl\GetProg.i}

    ISSUE-BLOCK:
    DO TRANSACTION
       ON ERROR  UNDO ISSUE-BLOCK, RETURN "ERROR"
       ON ENDKEY UNDO ISSUE-BLOCK, RETURN "ERROR"
       ON STOP   UNDO ISSUE-BLOCK, RETURN "ERROR"
       ON QUIT   UNDO ISSUE-BLOCK, RETURN "ERROR":
/********************/
        FIND POLCOM WHERE POLCOM.POL_SERNO = PI_POLSERNO NO-LOCK NO-ERROR.
        IF NOT AVAIL POLCOM THEN RETURN "NO-POLCOM".
        FIND PRODUCT WHERE PRODUCT.PRODUCT  = POLCOM.PRODUCT NO-LOCK NO-ERROR.
        IF NOT AVAIL PRODUCT THEN RETURN "NO-PRODUCT".

        IF CAN-FIND(FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                               AND FLEETDET.Product  = POLCOM.Product
                               AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK) THEN DO:
           FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                           AND FLEETDET.Product  = POLCOM.Product
                           AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
           IF AVAILABLE FLEETDET THEN DO:
              FIND PRODSTR WHERE PRODSTR.Product = TRIM(POLCOM.Product) + "-" + TRIM(STRING(FLEETDET.Pol_SerNo))
                             AND PRODSTR.Str_No  = FLEETDET.FleetSeq NO-LOCK NO-ERROR.
           END.
        END.
        ELSE DO:
           FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                          AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
        END.
        IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".


        {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
        {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}

        FIND SYSENV WHERE SYSENV.Co_No = GC_CONO NO-LOCK NO-ERROR.
        IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
        RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
        ASSIGN LD_1CopyLC   = SYSENV.LC_Fxd_Stp. 

        RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
        IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
        ASSIGN LC_CURDES   = ENTRY(2,LC_WORK)
               LI_CurDec   = INTEGER(ENTRY(3,LC_Work)). 

        RUN lib\GetCYDes.p ("01", no, OUTPUT LC_CurDesc).
        IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
        ASSIGN LI_LCDec   = INTEGER(ENTRY(3,LC_CurDesc)).

        RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
        IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
        ASSIGN LD_Cost = ROUND(PRODSTR.LC_Cost_End / LD_PolCurRate, LI_CurDec).

      /* Get Rounding Data */
        IF POLCOM.Src_of_Bus = "1" THEN 
            ASSIGN LI_RoundUp = 0.
        ELSE DO:
          ASSIGN LI_RoundUp = POLCOM.RoundTo.
          IF POLCOM.Cur_Code <> "01" AND GC_CoDir <> "Nisr" THEN 
              ASSIGN LI_RoundUp = 1.
        END.

         ASSIGN LL_TaxExempt = POLCOM.Computation
                LL_StpExempt = POLCOM.StpExempt
                LD_StpRate   = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
                LD_TaxRate   = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
                LD_Fixed_Stamps = ROUND(Li_Copies * LD_1CopyLC  / LD_PolCurRate, LI_CurDec)
                LD_Fixed_Stamps = (IF LL_StpExempt THEN 0 ELSE LD_Fixed_Stamps)
                LD_Charges      = 0
                LD_FixedLC      = (IF LL_StpExempt 
                                   THEN 0 
                                   ELSE (Li_Copies * LD_1CopyLC)).

          IF POLCOM.Src_of_Bus = "0" THEN     
             ASSIGN LD_Charges   = 0
                    LD_ChargesLC = 0
                    LD_CostLC    = ROUND((LD_Cost * LD_PolCurRate),LI_LCDec).
          ELSE
             ASSIGN LD_Charges   = 0
                    LD_Cost = 0
                    LD_ChargesLC = 0
                    LD_CostLC    = 0.
          RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                            POLCOM.Cur_Code, 
                            0, 
                            INPUT-OUTPUT LD_Charges, 
                            LD_Cost,
                            LD_Fixed_Stamps,
                            LD_StpRate,
                            LD_TaxRate,
                            LI_RoundUp,
                            OUTPUT  LD_Stamps,
                            OUTPUT  LD_Tax,
                            OUTPUT  LD_Total_premium).
          if product.alproduct then do:
             RUN INSUR\PROD\GETFLEETPRD.p (BUFFER POLCOM, OUTPUT LC_PRDALP,OUTPUT LI_FLTSEQ).
             RUN INSUR\PROD\ALPGETSTR.p (LC_PRDALP,LI_FLTSEQ,"PolicyAmndCost",polcom.cur_code,output lc_work).
             ASSIGN lD_StrCost = DEC(LC_WORK).
             LD_Charges = lD_StrCost - (LD_Cost + LD_Fixed_Stamps + LD_Stamps + LD_Tax + LD_Charges).
             RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                            POLCOM.Cur_Code, 
                            0, 
                            INPUT-OUTPUT LD_Charges, 
                            LD_Cost,
                            LD_Fixed_Stamps,
                            LD_StpRate,
                            LD_TaxRate,
                            LI_RoundUp,
                            OUTPUT  LD_Stamps,
                            OUTPUT  LD_Tax,
                            OUTPUT  LD_Total_premium).
          end.
          Assign lD_Total = round(ld_total_premium,0).

/***************/
   Ld_AmdAmt = lD_Total.
   ASSIGN LC_BrCode = PRODUCT.Br_Code.

   /*** Calculation Of Cost ***/
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".

	   




   FIND BRANCH WHERE BRANCH.Br_Code = LC_BrCode  NO-LOCK NO-ERROR.
   IF NOT AVAILABLE BRANCH THEN UNDO ISSUE-BLOCK, RETURN "NO-BRANCH".
   IF POLCOM.Cur_Code = "01" THEN DO:
      ASSIGN LD_ChargesLC = LD_Charges
             LD_CostLC    = LD_Cost
             LD_FixedLC   = LD_Fixed_Stamps
             LD_StampsLC  = LD_Stamps
             LD_TaxLC     = LD_Tax
             LD_TotalLC   = LD_Total.
   END.
   ELSE DO:
      ASSIGN LD_ChargesLC = ROUND((LD_Charges * LD_PolCurRate), LI_LCDec).
      /*MESSAGE "before calling Premium.......".
      MESSAGE "ld_chargeslc" ld_chargeslc.
      MESSAGE "ld_costlc" ld_costlc.
      MESSAGE "ld_fixedlc" ld_fixedlc.
      MESSAGE "ld_stprate" ld_stprate.
      MESSAGE "ld_taxrate" ld_taxrate.
      MESSAGE "li_roundlc" li_roundlc.*/
      RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                         "01",
                         0, 
                         INPUT-OUTPUT LD_ChargesLC, 
                         LD_CostLC,
                         LD_FixedLC,
                         LD_StpRate,
                         LD_TaxRate,
                         LI_RoundLC,
                         OUTPUT  LD_StampsLC,
                         OUTPUT  LD_TaxLC,
                         OUTPUT  LD_TotalLC).

      /*MESSAGE "After Calling premium ........".
      MESSAGE "local stamps"  ld_stampslc.
      MESSAGE "local tax"     ld_taxlc.
      MESSAGE "local total"   ld_totallc.*/
   END.
   Ld_AmdAmtLc = LD_TotalLC.
   FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
               EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
   IF NOT AVAILABLE POLGEN THEN DO:
      IF LOCKED POLGEN THEN
         UNDO ISSUE-BLOCK, RETURN "GEN-LOCKED".
         UNDO ISSUE-BLOCK, RETURN "GEN-MISSING".
   END.

 /* Creation Of Polend Record */
     FIND FIRST POLEND WHERE POLEND.Product    = POLCOM.Product
                          AND POLEND.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE POLEND THEN
         ASSIGN LI_SeqNo = 0.
      ELSE 
           ASSIGN LI_SeqNo = POLEND.NTEndNo.
       CREATE POLEND.
       ASSIGN POLEND.Product        = POLCOM.Product
              POLEND.Policy_No      = POLCOM.Policy_No
              POLEND.NTEndNo        = LI_SeqNo + 1
              POLEND.Pol_SerNo      = POLCOM.Pol_SerNo
              POLEND.Endors_No      = 0
              POLEND.Sub_SerNo      = 0
              POLEND.EndDetails     = ""
              LR_NewRec             = RECID(POLEND)
              POLEND.Nbr_Copies     = 0
              POLEND.Policy_Cost    = LD_Cost
              POLEND.User_No        = GI_USERNO
              POLEND.UWLevel        = 3
              POLEND.EndType        = ""
              POLEND.Charges        = LD_Charges
              POLEND.EndInception   = today
              POLEND.Fixed_Stamps   = LD_Fixed_Stamps
              POLEND.Stamps         = LD_Stamps
              POLEND.Tax            = LD_Tax
              POLEND.Total_Premium  = LD_Total.
  
 /******* Created SUBFYL Record ********************/
  ASSIGN LC_Collector = (IF POLCOM.Col_Code = ""
                            THEN "%" + POLCOM.Agt_Code
                            ELSE POLCOM.Col_Code).
  /*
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
  */
  ASSIGN LC_SubStatus = "P"          /* Unpaid   */
         LC_PaidIn    = "0".         /* n/a      */

   
   CREATE SUBFYL.
   ASSIGN SUBFYL.Sub_Type    = "1"      /* Amendment */
          SUBFYL.Product     = POLCOM.Product
          SUBFYL.Policy_No   = POLCOM.Policy_No
          LI_EndorsNo        = POLGEN.End_SeqGen   + 1
          POLGEN.End_SeqGen  = LI_EndorsNo
          POLEND.Endors_No   = LI_EndorsNo
          SUBFYL.Endors_No   = LI_EndorsNo
          SUBFYL.Sub_SerNo   = - ((Gi_Userno * 1000) + INTEGER(GC_Station))
          SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
          SUBFYL.Cur_Code    = POLCOM.Cur_Code
          SUBFYL.Src_of_Bus  = (IF LL_TPPROD THEN "1" ELSE POLCOM.Src_of_Bus)
          SUBFYL.PIN         = POLCOM.PIN
          SUBFYL.Inception   = today
          SUBFYL.Expiry      = POLCOM.Expiry
          SUBFYL.Issued      = TODAY
          SUBFYL.Is_Issued   = yes
          SUBFYL.Sub_Journal = BRANCH.Sub_Journal
          SUBFYL.Sub_Status  = LC_SubStatus
          SUBFYL.Acc_Dest    = PRODUCT.Acc_Dest
          SUBFYL.Agt_Code    = POLCOM.Agt_Code
          SUBFYL.IntrodAgt   = POLCOM.IntrodAgt
          SUBFYL.Com_Rate    = 0
          SUBFYL.IntrodComRate = 0
          SUBFYL.Paid_in     = LC_PaidIn
          SUBFYL.Pay_Frq     = POLCOM.Pay_Frq
          SUBFYL.Pay_Mode    = POLCOM.Pay_Mode
          SUBFYL.Who_Pays    = POLCOM.Who_Pays
          SUBFYL.Acc_PIN     = POLCOM.Acc_PIN 
          SUBFYL.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
          SUBFYL.CC_Seq      = POLCOM.CC_Seq
          SUBFYL.Discount    = 0
          SUBFYL.AddDiscount = 0
          SUBFYL.FC_Net      = 0
          SUBFYL.FC_Charges  = LD_Charges
          SUBFYL.FC_Cost     = LD_Cost
          SUBFYL.FC_Fixed    = LD_Fixed_Stamps
          SUBFYL.FC_Stamps   = LD_Stamps
          SUBFYL.FC_Tax      = LD_Tax
          SUBFYL.FC_Total    = LD_Total
          SUBFYL.LC_Net      = 0
          SUBFYL.LC_Charges  = LD_ChargesLC
          SUBFYL.LC_Cost     = LD_CostLC
          SUBFYL.LC_Fixed    = LD_FixedLC
          SUBFYL.LC_Stamps   = LD_StampsLC
          SUBFYL.LC_Tax      = LD_TaxLC
          SUBFYL.LC_Total    = LD_TotalLC
          SUBFYL.PrmRefDate  = today.

   GET-SUBSERNO:
   REPEAT:
      FIND LAST S-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
      LI_SubSerNo = S-SUBFYL.Sub_SerNo + 1.
      ASSIGN SUBFYL.Sub_SerNo = LI_SubSerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
   END.
   
   ASSIGN POLEND.SUB_SERNO     = LI_SubSerNo
          LI_subSeq            = LI_SubSerNo.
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
                    UNPAID.PaidFC      = UNPAID.TotalFC
                    UNPAID.PaidLC      = UNPAID.TotalLC
                    UNPAID.UnclearedFC = 0 
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = "P".
         END.
        WHEN "W" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = UNPAID.TotalFC
                    UNPAID.PaidLC      = UNPAID.TotalLC
                    UNPAID.UnclearedFC = UNPAID.TotalFC
                    UNPAID.UnclearedLC = UNPAID.TotalLC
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
      
   /****** Create Accounting Document *************************
   IF SUBFYL.Is_Issued THEN DO:
      RUN value(getprogram("insur\GSubAcc.p",NO)) (BUFFER POLCOM, 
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
   *************/

   /****** Create DOCPRINT Record *************************
   IF SUBFYL.Is_Issued THEN DO:
      RUN value(GetProgram("insur\CrPrnDoc.p",NO)) (BUFFER POLCOM,
                            "21",         /* Non-Technical Endorsement */
                            SUBFYL.Sub_SerNo,
                            "NTEND").
   END.
   *************/
END. /* End Transaction*/
RETURN "".
