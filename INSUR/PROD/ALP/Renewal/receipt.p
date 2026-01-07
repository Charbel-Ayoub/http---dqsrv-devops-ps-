/*
*/

DEF INPUT  PARAMETER LI_PolSERNO    AS INT  NO-UNDO.
DEF INPUT  PARAMETER Pi_prmno       AS INT  NO-UNDO.
DEF INPUT  PARAMETER Pc_type        AS char NO-UNDO.
DEF OUTPUT PARAMETER Pc_msg         AS char NO-UNDO.

{incl\sysvar.i}    
{incl\getprog.i}
{incl\dq-lookup.i}
{INSUR\PROD\ALPSTR.I "NEW" "SHARED"}
{TheCompanyName.I}

DEF BUFFER B-SUBFYL  FOR SUBFYL.
DEF BUFFER POLCOM    FOR POLCOM.
DEF BUFFER SMAALP    FOR SMAALP.
DEF BUFFER B-UNPAID  FOR UNPAID.

DEF VAR LC_prdalp       AS CHAR NO-UNDO.
DEF VAR li_fltseq       AS INT  NO-UNDO.

DEF VAR Lc_unpref       AS CHAR NO-UNDO.
DEF VAR Li_endref       AS INT  NO-UNDO.
DEF VAR Ld_enddat       AS DATE NO-UNDO.
DEF VAR Ld_totfc        AS DEC  NO-UNDO.
DEF VAR Ld_totlc        AS DEC  NO-UNDO.
DEF VAR LI_SubSerNo     AS INT  NO-UNDO.
DEF VAR LD_PolCurRate   AS DEC  NO-UNDO.
DEF VAR LC_fund         AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LD_Work         AS DEC  NO-UNDO.
DEF VAR Li_clmserno     AS INT  NO-UNDO.

DEF VAR LD_Expiry       AS DATE NO-UNDO.
DEF VAR LD_NextPremium  AS DATE NO-UNDO.
DEF VAR LI_NbrMonth     AS INT  NO-UNDO. 
DEF VAR LC_SubStatus    AS CHAR NO-UNDO.
DEF VAR LC_PaidIn       AS CHAR NO-UNDO.
DEF VAR LD_ComRate      AS DEC  NO-UNDO.
DEF VAR LD_IntComRate   AS DEC  NO-UNDO.
DEF VAR LI_PolYear      AS INT  NO-UNDO.

/***************************************/
DEF VAR LI_RoundUp      AS INT   NO-UNDO.
DEF VAR LC_Months       AS CHAR  NO-UNDO.
DEF VAR LI_Month        AS INT   NO-UNDO.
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
DEF VAR LD_DiscountLC   AS DEC   NO-UNDO.
DEF VAR LC_Collector    AS CHAR  NO-UNDO.
DEF VAR LL_TaxExempt    AS LOG   NO-UNDO.
DEF VAR LL_StpExempt    AS LOG   NO-UNDO.
DEF VAR LL_FxdStpExempt AS LOG   NO-UNDO.
DEF VAR LD_StampsRate   AS DEC   NO-UNDO.
DEF VAR LD_MunTaxRate   AS DEC   NO-UNDO.
DEF VAR LD_StpRate      AS DEC   NO-UNDO.
DEF VAR LD_TaxRate      AS DEC   NO-UNDO.
DEF VAR LD_costfc       AS DEC   NO-UNDO.
DEF VAR LD_costlc       AS DEC   NO-UNDO.
DEF VAR LI_Frq          AS INT   NO-UNDO.
DEF VAR LI_LCDec        AS INT   NO-UNDO.
DEF VAR LI_CurDec       AS INT   NO-UNDO.
DEF VAR LI_CCDec        AS INT   NO-UNDO.
DEF VAR LI_FixedStp     AS INT   NO-UNDO.
DEF VAR LD_1CopyLC      AS DEC   NO-UNDO.
DEF VAR LI_RoundLC      AS INT   NO-UNDO.
DEF VAR ll_aniv         AS LOG   NO-UNDO.
DEF VAR LD_Date         AS DATE  NO-UNDO.
DEF VAR ld_nxtPrm       AS DATE  NO-UNDO.
DEF VAR ld_prvPrm       AS DATE  NO-UNDO.
DEF VAR licntr          AS INT   NO-UNDO.
DEF VAR LI_EndNo        AS INT   NO-UNDO.
           
DEFINE BUFFER BF-SMAALP FOR SMAALP.
/***************************************/

ASSIGN Pc_msg       = ""
       LD_Date      = GD_ISSUDATE.
       /*DATE(MONTH(GD_ISSUDATE),1,YEAR(GD_ISSUDATE)).*/

RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-FIXED-STP", OUTPUT LC_Work).
IF RETURN-VALUE <> "" THEN LC_Work = "0".
LI_FixedStp = INTEGER(LC_Work).

FIND FIRST SYSENV NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "Could Not find System Environment record".
ASSIGN LD_1CopyLC = SYSENV.LC_Fxd_Stp.

FIND polcom WHERE polcom.pol_serno = Li_polserno NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLCOM THEN RETURN "Could not find Contract !".

ASSIGN LD_PolCurRate = 1.
IF POLCOM.Cur_Code <> "01" THEN DO:
    RUN lib\GetCYRat.p (LD_Date , POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
    IF RETURN-VALUE <> "" THEN RETURN "Could not find Currency rate !".
END.

FIND smaalp WHERE SMAALP.pol_serno = polcom.pol_serno NO-LOCK NO-ERROR.
IF NOT AVAILABLE smaalp THEN RETURN "Could not find Contract Subject Mater Assured !".

FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "Could not find product !".

FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE BRANCH THEN RETURN "Could not find Branch code !".

{insur\seekprodstr.i}
IF NOT AVAIL PRODSTR THEN RETURN "Product Strategy record not found".
{insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
{insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}

ASSIGN LL_TaxExempt  = POLCOM.Computation
       LL_StpExempt  = POLCOM.StpExempt
       LD_StpRate    = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
       LD_TaxRate    = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
       LI_Frq        = INTEGER(ENTRY(INDEX("YHQM", POLCOM.Pay_Frq), "1,2,4,12"))
       LI_LCDec      = 0 
       LI_CurDec     = 2.

ISSUE_RCPT:
DO TRANSACTION
        ON ERROR  UNDO ISSUE_RCPT, RETURN "ERROR-ISSUE_RCPT"
        ON ENDKEY UNDO ISSUE_RCPT, RETURN "ERROR-ISSUE_RCPT"
        ON STOP   UNDO ISSUE_RCPT, RETURN "ERROR-ISSUE_RCPT"
        ON QUIT   UNDO ISSUE_RCPT, RETURN "ERROR-ISSUE_RCPT":

/*     RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_prdalp,OUTPUT li_fltseq). */
/*     IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.                                  */
/*                                                                                      */
/*     CREATE T-STRALP.                                                                 */
/*     ASSIGN T-STRALP.Product = LC_prdalp                                              */
/*            T-STRALP.Str_No  = li_fltseq                                              */
/*            T-STRALP.LstCur  = polcom.cur_code.                                       */
/*     RELEASE T-STRALP.                                                                */
/*                                                                                      */
/*     RUN INSUR\PROD\ALPFILLSTR.P.                                                     */
/*     IF RETURN-VALUE <> "" THEN RETURN "Could Not Get Product Strategy".              */
/*     FIND FIRST T-STRALP NO-LOCK NO-ERROR.                                            */
   

    FIND polcom WHERE polcom.pol_serno = Li_polserno EXCLUSIVE-LOCK NO-ERROR.
    IF NOT AVAIL polcom THEN UNDO ISSUE_RCPT, RETURN "polcom not avail".

/*     RUN insur\prod\alp\GET_frqprm.p(BUFFER t-stralp,POLCOM.Anl_Premium,POLCOM.Pay_Frq,  */
/*                                     "POL_SERNO=" + STRING(POLCOM.POL_SERNO) + "|",      */
/*                                     OUTPUT POLCOM.NET_FRQ).                             */
    
    RUN insur\prod\alp\GET_frqprmrnw.p(Li_polserno, OUTPUT POLCOM.NET_FRQ).
    IF RETURN-VALUE <> "" THEN UNDO ISSUE_RCPT, RETURN "Could not compute frq. premium".

    FIND polcom WHERE polcom.pol_serno = Li_polserno NO-LOCK NO-ERROR.

/*    ASSIGN LD_NextPremium = POLCOM.EndInception */
    ASSIGN LD_NextPremium = date(DQ-LOOKUP("RNW-NEXTPRM",POLCOM.OtherData, string(POLCOM.EndInception,"99/99/9999"), "=|")) 
           LI_EndNo       = INT(DQ-LOOKUP("RNW-ENDNO",POLCOM.OtherData, string(POLCOM.endors_no), "=|"))
           LD_Expiry      = POLCOM.Next_Premium 
           LI_Work        = INDEX("YHQM",POLCOM.Pay_Frq)
           LI_NbrMonth    = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
           LI_PolYear     = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
           ll_aniv        = (Pi_prmno = 0)
           LC_Collector = (IF POLCOM.Col_Code = ""
                           THEN "%" + POLCOM.Agt_Code
                           ELSE POLCOM.Col_Code)                      NO-ERROR.
    IF LD_NextPremium = ? THEN ASSIGN LD_NextPremium = POLCOM.EndInception.
    IF LI_EndNo       = 0 THEN ASSIGN LI_EndNo       = POLCOM.endors_no.
    /* get com. rate and int. com. rate */
    IF POLCOM.Src_of_Bus = "0" AND LI_PolYear > 1 THEN DO:
        ASSIGN LD_ComRate    = (IF LI_PolYear <= (POLCOM.Com2_Period + 1)
                                THEN POLCOM.Com2_Rate
                                ELSE (IF LI_PolYear <= (POLCOM.Com2_Period + POLCOM.Com3_Period + 1)
                                         THEN POLCOM.Com3_Rate ELSE 0))
               LD_IntComRate = (IF LI_PolYear = 1 THEN POLCOM.IntrodCom[1] ELSE POLCOM.IntrodCom[2]).
    END.
    ELSE DO:
        ASSIGN LD_ComRate    = POLCOM.Com1_Rate
               LD_IntComRate = POLCOM.IntrodCom[1].
    END.

    /* get sub_status and paid_in */
    CASE POLCOM.Pay_Mode:
         WHEN "A" THEN DO:                          /* in Account  */
              ASSIGN LC_SubStatus = "P"             /* Paid     */
                     LC_PaidIn    = "A".            /* In A/c   */
         END.
         WHEN "K" THEN DO:                          /* Credit Card */
              IF (GC_CoDir = "SNA" AND LOOKUP(POLCOM.Col_Code,"/21,/LA,VIE") > 0) THEN DO:
                 ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                        LC_PaidIn    = "0".         /* n/a      */
              END.
              ELSE DO:
                 FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.ACC_PIN
                                AND CRCARDS.CC_Seq = POLCOM.CC_Seq NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE CRCARDS THEN DO:
                    ASSIGN LC_SubStatus = "U"        /* Unpaid   */
                           LC_PaidIn    = "0".       /* n/a      */
                    ASSIGN Pc_msg = "Contract " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO) +
                                    " - MISSING C/Card# " + TRIM(STRING(POLCOM.PIN,">>>>>>>9")) + "-" + STRING(POLCOM.CC_Seq,"99") + " Considered UNPAID".
                 END.
                 ELSE DO:
                    ASSIGN LC_SubStatus = "W"        /* Waiting  */
                           LC_PaidIn    = "K"       /* Crd/Card */
                           LC_Collector = "_" + CRCARDS.CC_ID.
                 END.
              END.
         END.
         WHEN "B" THEN DO:                           /* Bank Order  */
              IF (GC_CoDir = "SNA" AND LOOKUP(POLCOM.Col_Code,"/21,/LA,VIE") > 0) THEN DO:
                  ASSIGN LC_SubStatus = "U"          /* Unpaid   */
                         LC_PaidIn    = "0".         /* n/a      */
              END.
              ELSE DO:
                  FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
                  IF NOT AVAILABLE BANKS THEN DO:
                     ASSIGN LC_SubStatus = "U"       /* Unpaid   */
                            LC_PaidIn    = "0".      /* n/a      */
                            
                     ASSIGN Pc_msg = "Contract " + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO) +
                                     " - MISSING Bank - PIN: " + TRIM(STRING(POLCOM.PIN,">>>>>>>9")).
                  END.
                  ELSE
                     ASSIGN LC_SubStatus = "W"       /* Waiting  */
                            LC_PaidIn    = "0"       /* n/a      */
                            LC_Collector = "$" + STRING(BANKS.BankNo,"999") + STRING(POLCOM.Acc_PIN_Seq,"999").
                  END.
          END.
          OTHERWISE DO:
              ASSIGN LC_SubStatus = "U"              /* Unpaid   */
                     LC_PaidIn    = "0".             /* n/a      */
          END.
    END CASE.

    /* Create SUBFYL Record */
    CREATE SUBFYL.
    ASSIGN SUBFYL.Sub_Type    = ""
           SUBFYL.Product     = GC_UserID
           SUBFYL.Policy_No   = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
           SUBFYL.Endors_No   = SUBFYL.Policy_No
           SUBFYL.Sub_SerNo   = SUBFYL.Endors_No.
   
    GET-SUBSERNO:
    REPEAT:
       FIND LAST B-SUBFYL where B-SUBFYL.Sub_SerNo > 0 AND B-SUBFYL.Sub_SerNo < 999999999 USE-INDEX SUBSER NO-LOCK NO-ERROR.
       IF AVAILABLE B-SUBFYL THEN LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
       ELSE LI_SubSerNo = 1.
       ASSIGN SUBFYL.Sub_SerNo = LI_SubSerNo NO-ERROR.
       IF NOT ERROR-STATUS:ERROR AND LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
    END.
    
    ASSIGN SUBFYL.Sub_Type      = Pc_type /* "3" = receipt*/
           SUBFYL.Product       = POLCOM.Product
           SUBFYL.Policy_No     = POLCOM.POLICY_NO
           SUBFYL.Endors_No     = LI_EndNo /*POLCOM.Endors_No */
           SUBFYL.Pol_SerNo     = POLCOM.Pol_SerNo
           SUBFYL.Cur_Code      = POLCOM.Cur_Code
           SUBFYL.Src_of_Bus    = POLCOM.Src_of_Bus
           SUBFYL.PIN           = POLCOM.PIN
           SUBFYL.Inception     = LD_NextPremium 
           SUBFYL.Expiry        = LD_Expiry      
           SUBFYL.Issued        = LD_Date 
           SUBFYL.Is_Issued     = NO /* set it to YES when accounting is done */
           SUBFYL.Sub_Journal   = BRANCH.Sub_Journal 
           SUBFYL.Sub_Status    = LC_SubStatus
           SUBFYL.Acc_Dest      = PRODUCT.Acc_Dest
           SUBFYL.Agt_Code      = POLCOM.Agt_Code
           SUBFYL.IntrodAgt     = POLCOM.IntrodAgt
           SUBFYL.Com_Rate      = LD_ComRate    
           SUBFYL.IntrodComRate = LD_IntComRate 
           SUBFYL.Paid_in       = LC_PaidIn
           SUBFYL.Pay_Frq       = POLCOM.Pay_Frq
           SUBFYL.Pay_Mode      = POLCOM.Pay_Mode
           SUBFYL.Who_Pays      = POLCOM.Who_Pays
           SUBFYL.Acc_PIN       = POLCOM.Acc_PIN 
           SUBFYL.Acc_PIN_Seq   = POLCOM.Acc_PIN_Seq
           SUBFYL.CC_Seq        = POLCOM.CC_Seq
           SUBFYL.AgencyNo      = POLCOM.AgencyNo
           SUBFYL.FC_FrqChg     = MAX(0, POLCOM.Net_Frq - ROUND(POLCOM.Net_Premium / LI_Frq, (IF POLCOM.Cur_Code = "01" THEN LI_LCDec ELSE LI_CurDec))).
           /* MESSAGE "SUBFYL.Issued " SUBFYL.Issued.*/
           ASSIGN LD_NetFrq     = POLCOM.Net_Frq
                  LD_costfc     = (IF ll_aniv /*OR POLICYCOST BY FREQ*/ THEN POLCOM.POLICY_COST ELSE 0)
                  LD_COSTLC     = ROUND((LD_costfc * LD_PolCurRate), LI_LCDec)
                  LD_ChargesFC  = ROUND(LD_NetFrq * POLCOM.ChargesPct / 100, LI_CurDec)
                  LD_NetLC      = ROUND((LD_NetFrq * LD_PolCurRate), LI_LCDec)
                  LD_ChargesLC  = ROUND((LD_ChargesFC * LD_PolCurRate), LI_LCDec)
                  LD_FixedLC    = (IF PC_Type = "1" THEN /*amd*/  
                                      (IF LL_StpExempt AND LL_FxdStpExempt
                                          THEN 0 
                                          ELSE (POLCOM.Nbr_Copies * LD_1CopyLC)) 
                                  ELSE 0)
                  LD_FixedFC    = ROUND(LD_FixedLC / LD_PolCurRate, LI_CurDec)
                  LI_RoundLC    = (IF POLCOM.Cur_Code = "01" THEN POLCOM.RoundTo ELSE 1)
                  LD_DiscountFC = 0.
          
            /* Discount */
            IF POLCOM.Disc_Type > "1" THEN DO:     /* Compute Discount */
               /*IF MONTH(POLCOM.Inception) = MONTH(LD_NextPremium) THEN
                  ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1).
               ELSE
                  ASSIGN LI_Work = (INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))    ).*/
               ASSIGN LI_WORK = SMAALP.POL_YEAR.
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
                
            /* Distribution in FC */
            RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                               POLCOM.Cur_Code,
                               LD_NetFrq, 
                               INPUT-OUTPUT LD_ChargesFC, 
                               LD_COSTFC,           /* Cost */
                               LD_FixedFC,  /* Fixed */
                               LD_StpRate,
                               LD_TaxRate,
                               POLCOM.RoundTo,
                               OUTPUT  LD_StampsFC,
                               OUTPUT  LD_TaxFC,
                               OUTPUT  LD_TotalFC).
            LD_ChargesLC  = ROUND((LD_ChargesFC * LD_PolCurRate), LI_LCDec).
                
            /* Distribution in LC */
            RUN lib\Premium.p (POLCOM.Src_of_Bus, 
                               "01",
                               LD_NetLC, 
                               INPUT-OUTPUT LD_ChargesLC, 
                               LD_COSTLC,           /* Cost */
                               LD_FixedLC,  /* Fixed */
                               LD_StpRate,
                               LD_TaxRate,
                               LI_RoundLC,
                               OUTPUT  LD_StampsLC,
                               OUTPUT  LD_TaxLC,
                               OUTPUT  LD_TotalLC).

            ASSIGN SUBFYL.Discount    = LD_DiscountFC
                   SUBFYL.AddDiscount = 0
                   SUBFYL.FC_Net      = LD_NetFrq
                   SUBFYL.FC_Charges  = LD_ChargesFC
                   SUBFYL.FC_Cost     = LD_COSTFC
                   SUBFYL.FC_Fixed    = LD_FixedFC
                   SUBFYL.FC_Stamps   = LD_StampsFC
                   SUBFYL.FC_Tax      = LD_TaxFC
                   SUBFYL.FC_Total    = LD_TotalFC
                   SUBFYL.LC_Net      = LD_NetLC
                   SUBFYL.LC_Charges  = LD_ChargesLC
                   SUBFYL.LC_Cost     = LD_COSTLC
                   SUBFYL.LC_Fixed    = LD_FixedLC
                   SUBFYL.LC_Stamps   = LD_StampsLC
                   SUBFYL.LC_Tax      = LD_TaxLC
                   SUBFYL.LC_Total    = LD_TotalLC.
     IF SUBFYL.FC_Total = 0 OR SUBFYL.LC_Total = 0 THEN ASSIGN SUBFYL.Sub_Status = "P".
    /* Create Unpaid Record */    
    CREATE UNPAID.
    ASSIGN UNPAID.ReferCode     = "POL#"
           UNPAID.SerialNo      = SUBFYL.Sub_SerNo
           UNPAID.Product       = POLCOM.Product
           UNPAID.Policy_No     = POLCOM.Policy_No
           UNPAID.ReferNo       = POLCOM.Pol_SerNo
           UNPAID.PIN           = POLCOM.Acc_PIN 
           UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
           UNPAID.Agt_Code      = POLCOM.Agt_Code
           UNPAID.DueDate       = SUBFYL.Inception 
           UNPAID.Discount      = SUBFYL.Discount
           UNPAID.CollectorCode = LC_Collector    /* Collector Based on Mode of Payment */
           UNPAID.Col_Code      = POLCOM.Col_Code 
           UNPAID.Cur_Code      = POLCOM.Cur_Code
           UNPAID.TotalFC       = SUBFYL.FC_Total
           UNPAID.TotalLC       = SUBFYL.LC_Total
           UNPAID.DiffXchng     = 0
           UNPAID.Prm_Status    = SUBFYL.Sub_Status.
        
       ASSIGN LD_DiscountLC     = ROUND((SUBFYL.Discount * LD_PolCurRate), 0).

       CASE SUBFYL.Sub_Status:
           WHEN "P" THEN DO:
                 ASSIGN UNPAID.PaidDate    = LD_Date
                        UNPAID.PaidFC      = SUBFYL.FC_Total - UNPAID.Discount
                        UNPAID.PaidLC      = SUBFYL.LC_Total - LD_DiscountLC
                        UNPAID.UnclearedFC = 0 
                        UNPAID.UnclearedLC = 0
                        UNPAID.Prm_Status  = "P".
            END.
            WHEN "W" THEN DO:
                 ASSIGN UNPAID.PaidDate    = LD_Date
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
    
    /* Create ALP SUBS */   
    RUN INSUR\PROD\ALP\ALPPREMIUM.P(BUFFER UNPAID, BUFFER SUBFYL, "", "PRM").
    IF RETURN-VALUE <> "" THEN DO:
       UNDO ISSUE_RCPT, RETURN "Could Not create ALP subscription record and could not process fund" + RETURN-VALUE.
    END.
    /*
    IF PRODUCT.ALPRODUCT THEN DO:
        {INSUR\ALPPREMIUM.I "P"}
        IF NOT LRTRN THEN DO:
            UNDO ISSUE_RCPT, RETURN "Could Not create ALP subscription record and could not process fund" + RETURN-VALUE.
        END.
    END.
    */
END. /* End Transaction */ 

RETURN "".
