DEF INPUT PARAMETER PI_POLSERNO     AS INT      NO-UNDO.
DEF INPUT PARAMETER PD_DATE         AS DATE     NO-UNDO.
DEF INPUT PARAMETER PC_REASON       AS CHAR     NO-UNDO.
DEF OUTPUT PARAMETER LC_Return      AS CHAR     NO-UNDO.

&SCOPED-DEFINE APPLY-REFUND     (YES)
/* define variables */
{INCL\SYSVAR.I}
{incl\GetProg.i}

DEF VAR LL_Amendment        AS LOG      NO-UNDO.
DEF VAR LL_Proposal         AS LOG      NO-UNDO.
DEF VAR LI_Year             AS INT      NO-UNDO.
DEF VAR LI_DefProposal      AS INT      NO-UNDO.
DEF VAR LD_MinInception     AS DATE     NO-UNDO.
DEF VAR LD_MaxInception     AS DATE     NO-UNDO.
DEF VAR LD_Expiry           AS DATE     NO-UNDO.
DEF VAR LD_PosIssued        AS DATE     NO-UNDO.
DEF VAR LL_Done             AS LOG      NO-UNDO.
DEF VAR LL_OpenCover        AS LOG      NO-UNDO.
DEF VAR LD_PolCurRate       AS DEC      NO-UNDO.
DEF VAR LC_CCurCode         AS CHAR     NO-UNDO.
DEF VAR LD_CCurRate         AS DEC      NO-UNDO.
DEF VAR LL_TaxExempt        AS LOG      NO-UNDO.
DEF VAR LL_StpExempt        AS LOG      NO-UNDO.
DEF VAR LD_StampsRate       AS DEC      NO-UNDO.
DEF VAR LD_MunTaxRate       AS DEC      NO-UNDO.
DEF VAR LD_StpRate          AS DEC      NO-UNDO.
DEF VAR LD_TaxRate          AS DEC      NO-UNDO.
DEF VAR LI_RoundUp          AS INT      NO-UNDO.
DEF VAR LI_RoundLC          AS INT      NO-UNDO.
DEF VAR LD_1CopyLC          AS DEC      NO-UNDO.
DEF VAR LD_NetFrq           AS DEC      NO-UNDO.
DEF VAR LD_FrqChg           AS DEC      NO-UNDO.
DEF VAR LD_Total            AS DEC      NO-UNDO.
DEF VAR LD_NetFirst         AS DEC      NO-UNDO.
DEF VAR LD_ChargesFirst     AS DEC      NO-UNDO.
DEF VAR LD_CostFirst        AS DEC      NO-UNDO.
DEF VAR LD_FixedFirst       AS DEC      NO-UNDO.
DEF VAR LD_StampsFirst      AS DEC      NO-UNDO.
DEF VAR LD_TaxFirst         AS DEC      NO-UNDO.
DEF VAR LD_TotalFirst       AS DEC      NO-UNDO.
DEF VAR LD_NetLC            AS DEC      NO-UNDO.
DEF VAR LD_ChargesLC        AS DEC      NO-UNDO.
DEF VAR LD_CostLC           AS DEC      NO-UNDO.
DEF VAR LD_FixedLC          AS DEC      NO-UNDO.
DEF VAR LD_StampsLC         AS DEC      NO-UNDO.
DEF VAR LD_TaxLC            AS DEC      NO-UNDO.
DEF VAR LD_TotalLC          AS DEC      NO-UNDO.
DEF VAR LD_StpCost          AS DEC      NO-UNDO.
DEF VAR LD_StpCostLC        AS DEC      NO-UNDO.
DEF VAR LD_TaxCostLC        AS DEC      NO-UNDO.
DEF VAR LI_StpFrq           AS INT      NO-UNDO.
DEF VAR LI_TaxFrq           AS INT      NO-UNDO.
DEF VAR LD_TotalIssued      AS DEC      NO-UNDO.
DEF VAR LD_TaxCost          AS DEC      NO-UNDO.
DEF VAR LD_TotalCharges     AS DEC      NO-UNDO.
DEF VAR LD_CostFC           AS DEC      NO-UNDO.
DEF VAR LD_StpTaxRef        AS DEC      NO-UNDO.
DEF VAR LD_StpTaxRefLC      AS DEC      NO-UNDO.
DEF VAR LI_PolSerNo         AS INT      NO-UNDO.
DEF VAR LL_Floating         AS LOG      NO-UNDO.
DEF VAR LD_FloatingRatio    AS DEC      NO-UNDO.
DEF VAR LI_RoundMaxFC       AS INT      NO-UNDO.
DEF VAR LI_RoundMaxLC       AS INT      NO-UNDO.
DEF VAR LD_CRefPrem         AS DEC      NO-UNDO.
DEF VAR LD_TotalDisc        AS DEC      NO-UNDO.
DEF VAR LD_NewDate          AS DATE     NO-UNDO.
DEF VAR LD_MinRefPrem       AS DEC      NO-UNDO.
DEF VAR LI_NDays            AS INT      NO-UNDO.
DEF VAR LL_MinRefPrem       AS LOG      NO-UNDO.
DEF VAR LD_CanRefundLC      AS DEC      NO-UNDO.
DEF VAR LD_CVRate           AS DEC      NO-UNDO.
DEF VAR LI_CurRound         AS INT      NO-UNDO.
DEF VAR LI_LCDec            AS INT      NO-UNDO.
DEF VAR LD_AgtShareLC       AS DEC      NO-UNDO.
DEF VAR LD_AvgIntRate       AS DEC      NO-UNDO.
DEF VAR LD_AvgChgRate       AS DEC      NO-UNDO.
DEF VAR LC_Program          AS CHAR     NO-UNDO.
DEF VAR LI_SuspDays         AS INT      NO-UNDO.
DEF VAR LL_AgentWarning     AS LOG      NO-UNDO.
DEF VAR LL_ShortPerDays     AS LOG      NO-UNDO.
DEF VAR cMainPolicy         AS CHAR     NO-UNDO.
DEF VAR cPackageLog         AS CHAR     NO-UNDO.
DEF VAR LD_RefCost          AS DEC      NO-UNDO.
DEF VAR LL_ClaimsEntered    AS LOG      NO-UNDO.
DEF VAR LD_OldCancelDate    AS DATE     NO-UNDO.
DEF VAR LL_TPPROD           AS LOG      NO-UNDO.
DEF VAR lNoFixedStamps      AS LOG      NO-UNDO.
/**/
DEF VAR LD_Inception        AS DATE     NO-UNDO.
DEF VAR LD_Fxstp            AS DEC      NO-UNDO.
DEF VAR LD_Cost             AS DEC      NO-UNDO.
DEF VAR LC_Editor           AS CHAR     NO-UNDO.
DEF VAR CRLF                AS CHAR     NO-UNDO.  /*INITIAL VALUE = ??*/
DEF VAR LD_RefPrem          AS DEC      NO-UNDO.
DEF VAR LC_CurShort         AS CHAR     NO-UNDO.
DEF VAR LL_Work             AS LOG      NO-UNDO.
DEF VAR LI_Work             AS INT      NO-UNDO.
DEF VAR nDays               AS INT      NO-UNDO.

DEF VAR LD_RefCharges       AS DEC      NO-UNDO.
DEF VAR LD_RefDiscount      AS DEC      NO-UNDO.
DEF VAR LI_FCRoundUp        AS INT      NO-UNDO.
DEF VAR LI_NCopy            AS INT      NO-UNDO.
DEF VAR LC_REFUND           AS CHAR     NO-UNDO.
DEF VAR LL_PACKAGE          AS LOG      NO-UNDO.
DEF VAR LD_TotalAgtCom      AS DEC      NO-UNDO.
DEF VAR LD_AvgComRate       AS DEC      NO-UNDO.
DEF VAR LD_RefTotal         AS DEC      NO-UNDO.
DEF VAR LD_CanRefund        AS DEC      NO-UNDO.
DEF VAR LD_AgtShare         AS DEC      NO-UNDO.
DEF VAR LD_OurShare         AS DEC      NO-UNDO.
DEF VAR LL_RefundTaxes      AS LOG      NO-UNDO.
DEF VAR dClaims             AS DEC      NO-UNDO.
DEF VAR PL_Done             AS LOG      NO-UNDO.
DEF VAR LC_WORK             AS CHAR     NO-UNDO.
DEF VAR LL_RollBack         AS LOG      NO-UNDO.
DEF VAR LC_LocalCY          AS CHAR     NO-UNDO.
DEF VAR LC_CurcODE          AS CHAR     NO-UNDO.
DEF VAR LL_FLEETPOLICY      AS LOG      NO-UNDO.

/*** FOR ISSUECANCELLATION PROCEDURE ***/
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

DEF BUFFER B-UNPAID    FOR UNPAID.
DEF BUFFER B-SUBFYL    FOR SUBFYL.
DEF BUFFER MAIN-BUFFER FOR POLCOM.
DEF BUFFER B-POLCOM    FOR POLCOM.
DEF BUFFER B-PRODUCT   FOR PRODUCT.
DEF BUFFER S-SUBFYL    FOR SUBFYL.
/************************************************************************/

ASSIGN LD_Inception = pd_date
       LC_RETURN    = "".

FIND POLCOM WHERE POLCOM.pol_serno   = Pi_polserno 
              AND POLCOM.rec_type    = "1"     
              AND POLCOM.STATUS_CODE = "I" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF AVAILABLE POLCOM then do:
    FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
    IF AVAILABLE SYSENV THEN ASSIGN LD_Fxstp = SYSENV.LC_Fxd_Stp.
    ELSE ASSIGN LD_Fxstp = 0.
    RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
    FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
    ASSIGN LI_CurRound = CURRENCY.nbr_dec
           LD_FixedLC    = (IF POLCOM.StpExempt THEN 0 ELSE (POLCOM.Nbr_Copies * Ld_FxStp))
           LD_FixedFirst = (IF POLCOM.StpExempt THEN 0 ELSE ROUND(LD_FixedLC / LD_PolCurRate, LI_CurRound)).
END.
ELSE DO:
   LC_Return = "NO-POLCOM".
END.
IF LC_Return <> "" THEN RETURN LC_Return.

ASSIGN LD_PosIssued = POLCOM.Issued.

FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN LC_Return = "NO-PRODUCT".

/*Purpose: Read PRODSTR Record taking into account the Fleet Policy Condition*/
{insur\SeekProdStr.i}  

/*Purpose: Check if it is a third party issuer product in order to treat it as direct business*/
{incl\SRC_OF_BUS.I POLCOM.PRODUCT} 

FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE BRANCH THEN LC_Return = "NO-BRANCH".

/* from here we have to call the procedures ....*/

RUN setvariables.
IF RETURN-VALUE <> "" OR LC_return <> "" THEN RETURN (IF LC_RETURN <> "" THEN LC_RETURN ELSE RETURN-VALUE).

RUN SetTables.
IF RETURN-VALUE <> "" OR LC_return <> "" THEN RETURN (IF LC_RETURN <> "" THEN LC_RETURN ELSE RETURN-VALUE).

RUN DATEvariables.
IF RETURN-VALUE <> "" OR LC_return <> "" THEN RETURN (IF LC_RETURN <> "" THEN LC_RETURN ELSE RETURN-VALUE).

RUN COMMIT_CANCELLATION.
IF RETURN-VALUE <> "" OR LC_return <> "" THEN RETURN (IF LC_RETURN <> "" THEN LC_RETURN ELSE RETURN-VALUE).

RETURN "".

PROCEDURE DATEvariables:
    IF LD_OldCancelDate <> LD_Inception THEN 
       LL_ClaimsEntered = no.
    ASSIGN LD_Cost = (IF POLCOM.Src_of_Bus = "0" THEN LD_CostFC ELSE 0).

    IF LD_Inception = ? OR LD_Inception < LD_MinInception OR LD_Inception > LD_MaxInception THEN DO:
       IF LD_Inception <> ? THEN
          lc_return = "Invalid Inception Date!".
          RETURN LC_return.
    END.

    RUN CheckSuspension.
    IF RETURN-VALUE <> "" THEN RETURN "error-suspension".

    RUN CheckPackage.
    IF RETURN-VALUE <> "" THEN RETURN "error-checkpage".

    ASSIGN LL_MinRefPrem = no
           LC_Editor = (IF LI_SuspDays > 0
                        THEN ("Policy was SUSPENDED for: " + TRIM(STRING(LI_SuspDays, ">,>>9")) + " days." + chr(10))
                        ELSE "") +
                       "- Minimum  Cancellation date: " + STRING(LD_MinInception, "99/99/9999") + CRLF + 
                       "- Maximum Cancellation date: " + STRING(LD_MaxInception, "99/99/9999").
    IF LL_Floating THEN DO:
       ASSIGN LD_RefPrem      = 0
              LD_TotalIssued  = 0
              LD_TotalCharges = 0
              LD_PosIssued = POLCOM.Issued.
       RUN lib\GetCYRat.p (LD_PosIssued, POLCOM.Cur_Code, OUTPUT LD_CVRate).
       IF RETURN-VALUE = "ERROR" THEN LD_CVRate = LD_PolCurRate.

       FIND B-SUBFYL WHERE B-SUBFYL.Product   = POLCOM.Product
                        AND B-SUBFYL.Policy_No = POLCOM.Policy_No
                        AND B-SUBFYL.Endors_No = 0
                        AND SUBFYL.Sub_Type    = "0" NO-LOCK NO-ERROR.
       IF AVAILABLE B-SUBFYL THEN DO:
          ASSIGN LD_RefPrem      = - ROUND(B-SUBFYL.FC_Net * LD_FloatingRatio,LI_CurRound)
                 LD_TotalIssued  = B-SUBFYL.FC_Net
                 LD_TotalCharges = B-SUBFYL.FC_Charges 
                 LD_PosIssued    = B-SUBFYL.Issued
                 LC_Editor = "A T T E N T I O N!  " + 
                          "Cancellation of a Floating Policy Issued on: " + STRING(POLCOM.Issued, "99/99/9999") + CRLF + 
                          "Last Issued Certificate Inception: " + STRING((LD_MaxInception - 1), "99/99/9999") + CRLF +
                          "Unused Ratio: " + TRIM(STRING(LD_FloatingRatio * 100, ">>9.99%")) + CRLF +
                          "Maximum Refund: " + TRIM(STRING(ABSOLUTE(LD_RefPrem),"->>>,>>>,>>>,>>9.99<")) + " " + LC_CurShort.
           
       END.
    END.
    ELSE DO:
         ASSIGN LL_Work = yes
                LD_NewDate = LD_Inception.

         IF LL_Work AND (POLCOM.Src_of_Bus = "0") AND ((PRODUCT.Long_Term AND
            INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) = 0) OR POLCOM.Pay_Frq = "S" OR
            (NOT PRODUCT.Long_Term AND NOT PRODUCT.WholePeriod AND PRODUCT.Category <> "M")) 
         THEN DO:
            ASSIGN LI_NDays = (LD_Inception - POLCOM.Inception)
                   LI_Work  = LI_NDays
                   LL_MinRefPrem = no
                   LD_NewDate = LD_Inception
                   LC_Editor = LC_Editor + CRLF + "- No Penalty is Applied.".
            RUN lib\ShortPer.p (PRODSTR.Product, PRODSTR.Str_No, yes, INPUT-OUTPUT LI_Work).
            
            /*IF GL_DEVELOP THEN ASSIGN  LI_Work =  LI_Work + 10.*/

            IF LI_Work <> LI_NDays AND NOT LL_ShortPerDays THEN DO:
               ASSIGN nDays   = POLCOM.Expiry - LD_Inception. /* 365 */
               IF POLCOM.Pay_Frq <> "S" AND PRODUCT.LONG_Term THEN DO:
                  ASSIGN nDays = POLCOM.Next_Premium - LD_Inception. /* 365 */
               END.
               ASSIGN /* nDays   = POLCOM.Expiry - LD_Inception */
                      LI_Work = ROUND(DECIMAL(nDays * (100 - LI_Work) / 100) + .49, 0)
                     /* LI_Work = MAXIMUM(POLCOM.Expiry - POLCOM.Inception - LI_Work, 0) */
                      LI_Work = LI_Work + LI_NDays.
            END.
            IF LI_Work <> LI_NDays THEN DO:
               ASSIGN LD_NewDate = POLCOM.Inception + (365 - LI_Work)
                      LD_NewDate = MINIMUM(LD_NewDate, LD_MaxInception).
               IF LD_NewDate > LD_Inception AND LD_NewDate <= LD_MaxInception THEN DO:
                  RUN insur\KclPrem.p(BUFFER POLCOM, BUFFER PRODUCT, LD_NewDate,OUTPUT LD_MinRefPrem, 
                                      OUTPUT LD_TotalIssued, OUTPUT LD_TotalCharges, OUTPUT LD_TotalDisc, 
                                      OUTPUT LD_PosIssued,OUTPUT LD_CVRate).

                  IF LD_CVRate = ? THEN DO:
                     RUN lib\GetCYRat.p (LD_Inception, POLCOM.Cur_Code, OUTPUT LD_CVRate).
                  END.
                  ASSIGN LL_MinRefPrem = yes
                         LC_Editor = "A T T E N T I O N!   The Applicable Short Period Cancellation Rule Requires" + CRLF + 
                                     "  a Maximum Refund of: " + TRIM(STRING(ABSOLUTE(LD_MinRefPrem),"->>>,>>>,>>>,>>9.99<")) + " " + LC_CurShort + "," + CRLF +
                                     "  by Simulating a Cancellation date of: " + STRING(LD_NewDate, "99/99/9999") + CRLF +
                                     "  with a " + TRIM(STRING((365 - LI_Work),">>>>9")) + " days Penalty.".
               END.
            END.
         END.
         LD_RefPrem = LD_MinRefPrem.
         /*IF (GC_Codir = "Medgulf" AND PRODUCT.Category = "H") OR
             LI_Work = LI_NDays) THEN DO:*/
          IF (PRODUCT.Category = "H") OR (LI_Work = LI_NDays) THEN DO:
            RUN insur\KclPrem.p(BUFFER POLCOM, BUFFER PRODUCT, LD_Inception,OUTPUT LD_RefPrem, 
                           OUTPUT LD_TotalIssued, OUTPUT LD_TotalCharges, OUTPUT LD_TotalDisc, 
                           OUTPUT LD_PosIssued,OUTPUT LD_CVRate).
            IF LD_CVRate = ? THEN DO:
               RUN lib\GetCYRat.p (LD_Inception, POLCOM.Cur_Code, OUTPUT LD_CVRate).
            END.
         END.
    END.
    IF /*GC_CoDir = "MedGulf" AND*/ PRODUCT.Category = "H" THEN DO:
       RUN RefundCost (OUTPUT LD_RefCost).
    END.
    ASSIGN LD_RefCharges  = ROUND((LD_RefPrem * POLCOM.ChargesPct / 100) - LD_RefCost, LI_CurRound)
           LD_RefDiscount = LD_TotalDisc
           LD_CRefPrem = LD_RefPrem. /* Save Computed Refund Premium */
    RUN GetCommissions.
    RUN ComputeRefund.
END PROCEDURE.

PROCEDURE setvariables:
   ASSIGN LD_MinInception = POLCOM.Inception
          LD_MaxInception = POLCOM.Next_Premium
          LD_Expiry       = POLCOM.Next_Premium /* POLCOM.Expiry */
          LL_Floating     = no
          LI_FCRoundUp    = POLCOM.RoundTo
          LI_NCopy        = POLCOM.Nbr_Copies.
          
   /*IF PRODUCT.Long_Term AND PRODUCT.Prod_Scod <> "X" THEN
      LD_MinInception = (IF POLCOM.EndInception = ? THEN POLCOM.Inception ELSE POLCOM.EndInception).*/
   RUN CheckUW.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   RUN GetCommissions.
END PROCEDURE.

PROCEDURE checkuw:
   IF GL_Develop THEN RETURN "".
   IF (GC_UserDept = PRODUCT.Issue_Unit OR
      CAN-DO(GC_UserUnits, PRODUCT.Issue_Unit)) THEN DO:
      LL_Work = no.
      RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_Work).
      IF NOT LL_Work THEN
         RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_Work).
      IF LL_Work THEN RETURN "".
   END.
   RETURN "ERROR".
END PROCEDURE.

PROCEDURE getcommissions:

    DEF VAR LD_TotNet       AS DEC NO-UNDO.
    DEF VAR LD_TotChg       AS DEC NO-UNDO.
    DEF VAR LD_TotIntrodCom AS DEC NO-UNDO.
    DEF VAR LD_ComAmt       AS DEC NO-UNDO.
    DEF VAR LD_Ratio        AS DEC NO-UNDO.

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
                           AND (B-SUBFYL.Expiry = ? OR 
                                B-SUBFYL.Expiry > LD_Inception) NO-LOCK:
           LD_Ratio = 1.
           IF B-SUBFYL.Inception < LD_Inception AND 
              B-SUBFYL.Expiry <> ? THEN
              LD_Ratio = (B-SUBFYL.Expiry - LD_Inception) / 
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

PROCEDURE SetTables:

    DEF VAR cFleetMain AS CHAR NO-UNDO.
    DEF VAR lFleetMbr  AS LOG  NO-UNDO.
    DEF VAR iFleetStrNo AS INT NO-UNDO.
    DEF VAR cFleetStr  AS CHAR NO-UNDO.

      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
      {insur\GetRound.i POLCOM.Cur_Code LI_RoundMaxFC}
      {insur\GetRound.i POLCOM.Cur_Code LI_RoundMaxLC}
      RUN lib\ProdExt.p ("_NO-FIXED-STAMPS", POLCOM.Product, OUTPUT lNoFixedStamps).
      ASSIGN LL_ShortPerDays = (PRODUCT.ShortPeriod = "D")
             LI_PolSerNo     = POLCOM.Pol_SerNo
             LC_WORK         = STRING(POLCOM.Policy_Seq,"9999")
             LI_Year         = INTEGER(SUBSTR(LC_WORK,1,2))
             LI_Work         = INTEGER(SUBSTR(LC_WORK,3,2))
             LL_Proposal     = (POLCOM.Rec_Type = "0")
             LL_Amendment    = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
             LL_Done         = no
             LL_OpenCover    = no.

      IF PRODUCT.Category = "M" AND PRODUCT.Open_Cover THEN DO:
         ASSIGN LL_Amendment  = no
                LL_OpenCover  = yes.
      END.


      RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
      ASSIGN LC_LocalCY = ENTRY(2,LC_Work)
             LI_LCDec  = INTEGER(ENTRY(3,LC_Work)).

      RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
      ASSIGN LC_CurCode  = ENTRY(1,LC_Work)
             LI_CurRound = INTEGER(ENTRY(3,LC_Work)).
      RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_PolCurRate).
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
      ASSIGN LD_CostFC = ROUND(PRODSTR.LC_Cost_End / LD_PolCurRate, 2)
             LD_Cost   = LD_CostFC.

      /* Get Rounding Data */
      IF POLCOM.Src_of_Bus = "1" THEN
         ASSIGN LI_RoundUp = 0
                LI_RoundLC = 0.
      ELSE DO:
        /* LC_Work = "01".
         insur\GetRound.i LC_WORK         LI_RoundLC
         insur\GetRound.i POLCOM.Cur_Code LI_RoundUp */
        ASSIGN LI_RoundUp = POLCOM.RoundTo
               LI_RoundLC = POLCOM.RoundTo.
        IF POLCOM.Cur_Code <> "01" THEN LI_RoundLC = 1.
      END.
      /* SYSENV */
      FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
        IF NOT AVAILABLE SYSENV THEN ASSIGN LC_RETURN = "NO-SYSENV".
        IF LC_RETURN <> "" THEN RETURN LC_RETURN.
        RUN lib\GetCYDes.p (SYSENV.Budget_Cur, no, OUTPUT LC_Work).
        IF RETURN-VALUE = "ERROR" THEN LC_RETURN = "NO-SYSENV-C/Y".
        IF LC_RETURN <> "" THEN RETURN LC_RETURN.
        ASSIGN LC_CCurCode = ENTRY(2,LC_Work).
        RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
        ASSIGN LD_1CopyLC   = SYSENV.LC_Fxd_Stp
               LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
               LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
               LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
               LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1")).

      /* PRODSTR */
        {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
        {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}  

         ASSIGN LL_TaxExempt = POLCOM.Computation
                LL_StpExempt = POLCOM.StpExempt
                LD_StpRate   = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
                LD_TaxRate   = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
                LC_Program = GetProgram("insur\SuspDays.p", GL_Develop).
        RUN VALUE(LC_Program) (BUFFER POLCOM, OUTPUT LI_SuspDays).
        IF PRODUCT.FleetPolicy THEN DO:    /* Is it a Fleet Policy? */
           {insur\FleetPolicy.i LL_FleetPolicy}
           IF NOT LL_FleetPolicy THEN DO:
              LC_Program = GetProgram("insur\GetFleetData.p", GL_Develop).
              RUN VALUE(LC_Program) (BUFFER POLCOM, OUTPUT lFleetMbr,
                                     OUTPUT cFleetMain, OUTPUT cFleetStr, OUTPUT iFleetStrNo).
              IF RETURN-VALUE <> "" THEN ASSIGN LC_RETURN = "NO-FLEET-MAIN".
              IF LC_RETURN <> "" THEN RETURN LC_RETURN.
              LL_FleetPolicy = lFleetMbr.
           END.
        END.
    RETURN "".
END PROCEDURE.


PROCEDURE RefundCost:
    DEF OUTPUT PARAMETER dRefCost AS DEC NO-UNDO.
    DEF VAR dRatio AS DEC NO-UNDO.

       dRefCost = 0.
       FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                         AND SUBFYL.Policy_No = POLCOM.Policy_No 
                         AND SUBFYL.FC_Net    > 0
                         AND SUBFYL.Inception >= POLCOM.Inception NO-LOCK,
           EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK:
           IF B-POLCOM.Policy_Seq MODULO 100 > 0 THEN NEXT.
           
    /* FOR NOW we'll consider PRORATA
           dRatio = (LD_NewDate - C-POLCOM.Inception) /
                            (C-POLCOM.Expiry - C-POLCOM.Inception).
           */
           dRatio = (LD_Inception - B-POLCOM.Inception) /
                            (B-POLCOM.Expiry - B-POLCOM.Inception).
           
           dRefCost = B-POLCOM.Policy_Cost * dRatio.
       END.
    RETURN "".
END PROCEDURE.

PROCEDURE CheckSuspension:
   /* Purpose: Get #Days Policy was Suspended*/
   LC_Program = GetProgram("insur\Suspended.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, LD_Inception, yes, OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
END PROCEDURE.

PROCEDURE CheckPackage:
    DEF VAR LL_BDCancellation AS LOG NO-UNDO.
    ASSIGN LL_BDCancellation = no.
    {insur\PackageMember.i}
END PROCEDURE.

PROCEDURE ComputeRefund:
   IF LD_RefPrem = 0 AND LD_RefCharges = 0 THEN DO:
      ASSIGN LD_RefTotal     = 0   
             LD_RefCharges   = 0   
             LD_NetFirst     = 0  
             LD_ChargesFirst = 0
             LD_CostFirst    = 0  
             LD_StampsFirst  = 0  
             LD_TaxFirst     = 0  
             LD_NetLC        = 0
             LD_ChargesLC    = 0  
             LD_CostLC       = 0 
             LD_StampsLC     = 0  
             LD_TaxLC        = 0
             LD_FixedLC      = (IF LL_StpExempt THEN 0 ELSE (LI_NCopy * LD_1CopyLC))
             LD_TotalLC      = LD_FixedLC
             LD_FixedFirst   = (IF LL_StpExempt THEN 0 ELSE ROUND(LD_FixedLC / LD_PolCurRate, LI_CurRound))
             LD_TotalFirst   = LD_FixedFirst
             LD_Cost         = 0.00
             LC_Refund       = "1"
             LD_CanRefund    = 0 
             LD_CanRefundLC  = 0 
             LD_StpTaxRef    = 0  
             LD_StpTaxRefLC  = 0
             LD_AgtShare     = 0 
             LD_AgtShareLC   = 0 
             LD_OurShare     = 0.
      RETURN "".
   END.

   ASSIGN LD_NetFirst = LD_RefPrem
       /* LD_NetLC    = ROUND((LD_NetFirst * LD_PolCurRate), LI_CurRound) */
          LD_NetLC    = ROUND((LD_NetFirst * LD_CVRate), LI_LCDec)
          LD_FixedLC    = (IF lNoFixedStamps OR
                              (LL_StpExempt) THEN 0 ELSE (LI_NCopy * LD_1CopyLC)).
          LD_FixedFirst = (IF lNoFixedStamps OR
                              (LL_StpExempt) THEN 0 ELSE ROUND(LD_FixedLC / LD_PolCurRate,LI_CurRound)).
    IF POLCOM.Src_of_Bus = "0" THEN DO:         /* Direct Business */
      ASSIGN LD_ChargesFirst = LD_RefCharges
             LD_CostFirst    = LD_Cost
          /* LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_PolCurRate), LI_CurRound) */
             LD_ChargesLC    = ROUND((LD_ChargesFirst * LD_CVRate), LI_LCDec)
             LD_CostLC       = ROUND((LD_Cost * LD_PolCurRate), LI_LCDec).
   END.
   ELSE DO:
      ASSIGN LD_ChargesFirst = 0 
             LD_CostFirst    = 0 
             LD_ChargesLC    = 0 
             LD_CostLC       = 0.
   END.

   /*Purpose: Compute Stamps, Taxes and Total Premium For Negative Net Premiums*/
   RUN lib\NegPrem.p (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, INPUT-OUTPUT LD_ChargesFirst, 
                      LD_CostFirst, INPUT-OUTPUT LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp, 
                      TODAY,TODAY,  /* Assume Today */
                      LI_StpFrq,    /* Stamps Declaration Frq */
                      LI_TaxFrq,    /* Tax    Declaration Frq */
                      OUTPUT  LD_StampsFirst, OUTPUT  LD_TaxFirst,OUTPUT  LD_StpCost,OUTPUT  LD_TaxCost,
                      OUTPUT  LD_TotalFirst).

   ASSIGN LD_CanRefund = LD_StampsFirst + LD_TaxFirst.
   RUN lib\NegPrem.p (POLCOM.Src_of_Bus, POLCOM.Cur_Code, LD_NetFirst, INPUT-OUTPUT LD_ChargesFirst, 
                      LD_CostFirst, INPUT-OUTPUT LD_FixedFirst, LD_StpRate, LD_TaxRate, LI_RoundUp, 
                      TODAY,LD_PosIssued, /* Date of Cancelled Premium */
                      LI_StpFrq,          /* Stamps Declaration Frq */
                      LI_TaxFrq,          /* Tax    Declaration Frq */
                      OUTPUT  LD_StampsFirst,OUTPUT  LD_TaxFirst,OUTPUT  LD_StpCost,OUTPUT  LD_TaxCost,
                      OUTPUT  LD_TotalFirst).

   
   ASSIGN LD_CanRefund   = LD_CanRefund - (LD_StampsFirst + LD_TaxFirst)
          LD_CanRefundLC = ROUND((LD_CanRefund * LD_CVRate), LI_LCDec).

   IF LD_RefPrem = 0 THEN ASSIGN LD_CanRefund   = 0
                                 LD_CanRefundLC = 0.
   IF {&APPLY-REFUND} AND POLCOM.Src_of_Bus = "0" AND LD_CanRefund < 0 THEN DO:
      RUN SetTaxRefund.
   END.
   ELSE DO:
      ASSIGN LL_RefundTaxes = no
             LC_Refund      = "1"
             LD_StpTaxRef   = 0 
             LD_StpTaxRefLC = 0
             LD_AgtShare    = 0 
             LD_AgtShareLC  = 0 
             LD_OurShare    = 0.
   END.

   ASSIGN LD_RefTotal    = LD_TotalFirst  + LD_StpTaxRef
          LD_StampsFirst = LD_StampsFirst + LD_StpCost
          LD_TaxFirst    = LD_TaxFirst    + LD_TaxCost
          LD_RefTotal    = LD_TotalFirst  + LD_StpTaxRef
          LD_RefCharges  = LD_ChargesFirst.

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
       ASSIGN LD_ChargesLC = ROUND((LD_ChargesFirst * LD_CVRate), LI_LCDec)
              LD_CostLC    = ROUND((LD_CostFirst * LD_PolCurRate), LI_LCDec).
       RUN lib\NegPrem.p (POLCOM.Src_of_Bus, "01", LD_NetLC, INPUT-OUTPUT LD_ChargesLC, 
                          LD_CostLC, INPUT-OUTPUT LD_FixedLC, LD_StpRate, LD_TaxRate, LI_RoundLC,
                          TODAY,LD_PosIssued,            /* Date of Cancelled Premium */
                          LI_StpFrq,                /* Stamps Declaration Frq */
                          LI_TaxFrq,                /* Tax    Declaration Frq */
                          OUTPUT  LD_StampsLC,OUTPUT  LD_TaxLC,OUTPUT  LD_StpCostLC,OUTPUT  LD_TaxCostLC,
                          OUTPUT  LD_TotalLC).
   END.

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

PROCEDURE SetTaxRefund:
   IF LL_RefundTaxes THEN DO:
      RUN GetCommissions.
      ASSIGN LD_TotalAgtCom = LD_TotalAgtCom + ROUND(LD_RefPrem * LD_AvgComRate / 100, LI_CurRound).

      IF LC_Refund = "1" AND /* on Agent */ ABSOLUTE(LD_TotalAgtCom) < ABSOLUTE(LD_CanRefund) AND
         LL_AgentWarning THEN DO:
         MESSAGE "ATTENTION!" SKIP(1)
                 "Agent's Commission is < Refundable Amount!" SKIP(1)
            VIEW-AS ALERT-BOX WARNING.
      END.
      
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
             LD_AgtShare    = 0 
             LD_AgtShareLC  = 0 
             LD_OurShare = 0.             
   END.
RETURN "".
END PROCEDURE.

PROCEDURE COMMIT_CANCELLATION:

    DEF VAR LI_NewSerNo  AS INT   NO-UNDO.
    DEF VAR LI_PolSeq    AS INT   NO-UNDO.
   
    IF LD_RefPrem > 0 THEN DO:
       ASSIGN LC_RETURN = "Refund Premium Cannot be Positive!" .
       RETURN LC_RETURN.
    END.
    IF LD_RefCharges > 0 THEN DO:
       ASSIGN LC_RETURN = "Refund Premium Cannot be Positive!".
       RETURN LC_RETURN.  
    END.
    IF LD_Cost < 0 THEN DO:
       ASSIGN LC_RETURN = "Policy Cost Cannot be Negative!".
       RETURN LC_RETURN.  
    END.
    IF PRODUCT.Category <> "M" THEN DO:
       IF LD_Inception < POLCOM.Inception OR LD_Inception > LD_MaxInception THEN DO:
          ASSIGN LC_RETURN =  "Invalid Inception Date!".
          RETURN LC_RETURN.  
       END.

       IF LD_Inception < LD_MinInception THEN DO:
          LL_Work = no.
          MESSAGE "                  ATTENTION!" SKIP(1)
                  "Cancellation Date is Retroactive." SKIP
                  "Last Amendment Date is: " + STRING(LD_MinInception, "99/99/9999") SKIP(1)
                  "           Do you wish to Proceed?" SKIP(1)
             VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
           UPDATE LL_Work.
          IF NOT LL_Work THEN DO:
             ASSIGN LC_RETURN = "ERROR".
             RETURN LC_RETURN.
          END.
       END.
    END.
    /*********************** TO BE CONTINUED **********************************************/
    RUN CheckNotIssued.
    IF RETURN-VALUE <> "" THEN RETURN "CheckNotIssued".

   IF NOT PRODUCT.Category = "H" THEN DO:
     IF NOT LL_Package THEN DO:
        dClaims = 0.
        RUN CheckClaims (POLCOM.Product, POLCOM.Policy_No, POLCOM.Pol_SerNo).
        IF RETURN-VALUE <> "" THEN RETURN LC_return. 
     END.
     ELSE DO:
        dClaims = 0.
        FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy NO-LOCK,
            EACH B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                            AND B-POLCOM.Product = PACKAGES.Product
                            AND B-POLCOM.Policy_No = PACKAGES.Policy_No NO-LOCK:
            RUN CheckClaims (B-POLCOM.Product, B-POLCOM.Policy_No, B-POLCOM.Pol_SerNo).
            IF RETURN-VALUE <> "" THEN RETURN LC_return.
        END.
     END. 
    END.

    
    IF dClaims > 0 AND LD_RefPrem <> 0 THEN DO:
       MESSAGE "ATTENTION!" GC_UserID SKIP(1)
               "Policy have Claims during its Period" SKIP
               "and you are REFUNDING a Premium!" SKIP(1)
               "Sure you want to Proceed?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Cancelling a Claimed Policy!"
        UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN "ERROR".
    END.
    RUN CheckSuspension.
    IF RETURN-VALUE <> "" THEN RETURN.
    ASSIGN PL_Done = no.
    
    IF LL_MinRefPrem AND
       LD_MinRefPrem > LD_RefPrem THEN DO:
       ASSIGN LL_Work = no.
       MESSAGE "             A T T E N T I O N!" SKIP(1)
               "You're Refunding More than you Should." SKIP(1)
               "  - Refunded Premium:" TRIM(STRING(ABSOLUTE(LD_RefPrem),"->>>,>>>,>>>,>>9.99<")) LC_CurShort SKIP
               "  - Exceeds Suggested Amount of:" TRIM(STRING(ABSOLUTE(LD_MinRefPrem),"->>>,>>>,>>>,>>9.99<")) LC_CurShort SKIP(1)
               "           Would you like to Proceed?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
       IF NOT LL_Work THEN RETURN "ERROR".
    END.
    ASSIGN LL_Work = no.
    MESSAGE "       A T T E N T I O N!" SKIP(1)
            "YOU ARE CANCELLING THE POLICY." SKIP(1)
            "THIS IS AN IRREVOCABLE ACTION," SKIP(1)
            "   Would you like to Proceed?" SKIP(1)
       VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Confirm Policy Cancellation..."
     UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "ERROR".
    
    RUN cancel_procedure.
    IF RETURN-VALUE <> "" THEN ASSIGN LC_RETURN = "Cancellation Returned Error".
    IF LC_RETURN <> "" THEN RETURN LC_RETURN.

END PROCEDURE.

PROCEDURE CheckNotIssued:
    DEF VAR LL_Found   AS LOG NO-UNDO.
       FOR EACH S-SUBFYL WHERE S-SUBFYL.Product = POLCOM.Product
                           AND S-SUBFYL.Policy_No = POLCOM.Policy_No
                           AND S-SUBFYL.Is_Issued = no NO-LOCK:
           LL_Found = yes.
           LEAVE.
       END.
       IF LL_Found THEN RETURN "ERROR".
    RETURN "".
END PROCEDURE.

PROCEDURE CheckClaims:

    DEF INPUT PARAMETER P_Product  LIKE POLCOM.Product NO-UNDO.
    DEF INPUT PARAMETER P_PolicyNo LIKE POLCOM.Policy_No NO-UNDO.
    DEF INPUT PARAMETER P_PolSerNo LIKE POLCOM.Pol_SerNo NO-UNDO.

    DEF VAR cPackageMsg AS CHAR NO-UNDO.
    
       ASSIGN LL_Work = yes
              cPackageMsg = (IF LL_Package THEN ("Member of Package: " + cMainPolicy) ELSE "").
       FIND B-PRODUCT WHERE B-PRODUCT.Product = P_Product NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-PRODUCT THEN RETURN "NO-PRODUCT".
       IF NOT B-PRODUCT.Open_Cover OR LL_Floating THEN DO:
          FOR EACH CLAIMS WHERE CLAIMS.Product   = P_Product
                            AND CLAIMS.Policy_No = P_PolicyNo NO-LOCK:
              IF CLAIMS.DateOccured >= POLCOM.Inception THEN DO:
                 dClaims = dClaims + CLAIMS.ClaimEval[1].
              END.
              IF CLAIMS.DateOccured >= LD_Inception THEN DO:
                 RUN CheckMedicalClaim.
                 IF RETURN-VALUE = "" THEN DO:
                     ASSIGN LC_RETURN = "Claim Occured,Therefore Cancellation Date is INVALID!".
                    /*
                    LL_Work = no.
                    MESSAGE "Claim no:" CLAIMS.Sub_Journal "/" CLAIMS.ClaimYear "/" CLAIMS.ClaimNo 
                            "on Policy:" TRIM(P_Product) + "/" + TRIM(STRING(P_PolicyNo)) cPackageMsg SKIP(1)
                            " Occured on:" STRING(CLAIMS.DateOccured,"99/99/9999") ", Therefore" SKIP(1)
                            "Cancellation Date:" STRING(LD_Inception,"99/99/9999") "is INVALID!" SKIP(1)
                       VIEW-AS ALERT-BOX ERROR.*/
                 END.
              END.
          END.
       END.
       ELSE DO:
          FOR EACH CLAIMS WHERE CLAIMS.Product   = P_Product
                            AND CLAIMS.Policy_No = P_PolicyNo 
                            AND CLAIMS.Pol_SerNo = P_PolSerNo NO-LOCK:
              IF CLAIMS.DateOccured >= POLCOM.Inception THEN DO:
                 dClaims = dClaims + CLAIMS.ClaimEval[1].
              END.
              IF CLAIMS.DateOccured >= LD_Inception THEN DO:
                  ASSIGN LC_RETURN = "Claim Occured,Therefore Cancellation Date is INVALID!".
                 /*
                 LL_Work = no.
                 MESSAGE "Claim no:" CLAIMS.Sub_Journal "/" CLAIMS.ClaimYear "/" CLAIMS.ClaimNo 
                         " Occured on:" STRING(CLAIMS.DateOccured,"99/99/9999") SKIP(1)
                         "Cancellation Date:" STRING(LD_Inception,"99/99/9999") "is Invalid!" SKIP(1)
                    VIEW-AS ALERT-BOX ERROR.*/
              END.
          END.
       END.
       IF LC_return <> "" THEN RETURN LC_return.

    RETURN "".
END PROCEDURE.

PROCEDURE CheckMedicalClaim:
    IF B-PRODUCT.Category <> "H" THEN RETURN "".
    IF LOOKUP("CS$3$VOID",CLAIMS.MedIndex) = 0 AND
       LOOKUP("CS$3$RJCT",CLAIMS.MedIndex) = 0 THEN RETURN "VOID".
    RETURN "".
END PROCEDURE.

/* from here the procedures of the cancellation */

PROCEDURE cancel_procedure:
    CANCEL-TRN:
    DO TRANSACTION
      ON ERROR  UNDO CANCEL-TRN, LEAVE CANCEL-TRN
      ON QUIT   UNDO CANCEL-TRN, LEAVE CANCEL-TRN
      ON ENDKEY UNDO CANCEL-TRN, LEAVE CANCEL-TRN
      ON STOP   UNDO CANCEL-TRN, LEAVE CANCEL-TRN:

      ASSIGN POLCOM.Status_Code = "C"         /* Cancelled  */
             POLCOM.Status_Date = LD_Inception
             POLCOM.EndPrem = (IF POLCOM.EndPrem = "" THEN "," ELSE POLCOM.EndPrem) +
                              "," + TRIM(STRING(LD_RefPrem, "->>>>>>>>>>>9.99<")) +
                              "," + STRING(LD_PosIssued, "99/99/9999").

      RUN IssueCancellation.
      IF RETURN-VALUE <> "" OR LC_RETURN <> "" THEN RETURN (IF LC_RETURN <> "" THEN LC_RETURN ELSE RETURN-VALUE).
      IF LL_TPPROD THEN ASSIGN POLCOM.SRC_OF_BUS = "1".
      ASSIGN LC_WORK = RETURN-VALUE.

      IF LC_WORK <> "" THEN DO:
         MESSAGE "An Error Occured During Cancellation Process" SKIP
                 "Error Code:" LC_Work SKIP(1)
                 "Cancellation was Not Committed!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         UNDO CANCEL-TRN, LEAVE CANCEL-TRN.
      END.
      ASSIGN PL_Done = yes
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
                   " and Refunded: " + TRIM(STRING(ABSOLUTE(LD_RefPrem),"->>>,>>>,>>>,>>9.99<")) + " " + LC_CurShort.
      END.
      LC_Work = LC_Work + (IF cPackageLog <> "" THEN (" - " + cPackageLog) ELSE "").
      RUN DBSysLog IN DQ-LIB1 ("U/W", "Cancellation", 31, LC_Work).
      
    END. /*transcation*/
    RETURN "".
END PROCEDURE.

PROCEDURE IssueCancellation:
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
    
       FIND POLGEN WHERE POLGEN.PolGenerator = PRODUCT.PolGenerator
                   EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
       IF NOT AVAILABLE POLGEN THEN DO:
          IF LOCKED POLGEN THEN
             UNDO ISSUE-BLOCK, RETURN "GEN-LOCKED".
          UNDO ISSUE-BLOCK, RETURN "GEN-MISSING".
       END.
       ASSIGN LI_EndorsNo       = POLGEN.End_SeqGen   + 1
              POLGEN.End_SeqGen = LI_EndorsNo
              LI_PolYear        = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
              LC_SubType        = "1"                /* Amendment  */
              LD_Expiry         = POLCOM.Next_Premium. /* POLCOM.Expiry */

       ASSIGN LD_ComRate    = LD_AvgComRate
              LD_IntComRate = LD_AvgIntRate.
    
       /******* UPDATE INSUREDS (if applicable) **********************/
       IF POLCOM.InsPIN > 0 THEN DO:
           FOR EACH ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.POL_SERNO NO-LOCK:
               FIND INSURED WHERE INSURED.Product   = POLCOM.Product
                              AND INSURED.Policy_No = POLCOM.Policy_No
                              AND INSURED.PIN       = ALPINS.PIN NO-ERROR.
               IF AVAILABLE INSURED THEN ASSIGN INSURED.InsStatus = "2".  /* Not Covered */ 
           END.
       END.

       /******* Created SUBFYL Record ********************/
       RUN CREAT_SUBFYL.

       ASSIGN POLCOM.EndPrem     = POLCOM.EndPrem + "," + TRIM(STRING(LI_EndorsNo, ">>>>>>>>9"))
                                                  + "," + TRIM(STRING(LI_SubSerNo, ">>>>>>>>9")).
       {insur\AddStamps.i}

       IF SUBFYL.FC_Total <> 0 OR SUBFYL.LC_Total <> 0 THEN DO:
           /******* Created UNPAID Record ********************/
           RUN CREAT_UNPAID.
          IF UNPAID.TotalFC = 0 THEN ASSIGN SUBFYL.Sub_Status = "P".

          /****** IF PAID CREATE COMFYL Record ***********************/
          IF UNPAID.Prm_Status = "P" AND SUBFYL.Is_Issued AND SUBFYL.Com_Rate <> 0 AND SUBFYL.FC_Net <> 0 THEN DO:
             LC_Program = GetProgram("insur\CrSubCom.p", GL_Develop).
             RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER SUBFYL,
                                    BUFFER PRODUCT, BUFFER PRODSTR).
             IF RETURN-VALUE <> "" THEN DO:
                LC_WORK = RETURN-VALUE.
                UNDO ISSUE-BLOCK, RETURN LC_WORK.
             END.
          END.
       END.
       ELSE DO:
          ASSIGN SUBFYL.Sub_Status = "P".
       END.
       
       ASSIGN LD_RIPrem = (IF PRODUCT.Category = "M" THEN LD_RefPrem ELSE SUBFYL.FC_Net)
              LC_Program = GetProgram("insur\RICancel.p", GL_Develop).
       RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER PRODUCT, LD_RIPrem, LI_EndorsNo).
       IF RETURN-VALUE <> "" THEN
          UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
       LR_DocRecID = ?.
       /****** Create Accounting Document *************************/        
       IF SUBFYL.Is_Issued THEN DO:
          IF SUBFYL.FC_Total <> 0 OR
             SUBFYL.LC_Total <> 0 THEN DO:
             LC_Program = GetProgram("insur\GSubAcc.p", GL_Develop).
             RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER SUBFYL, BUFFER PRODUCT,
                                    0, 0, OUTPUT LR_DocRecID).
             IF RETURN-VALUE <> "" THEN DO:
                ASSIGN LC_RETURN = RETURN-VALUE.
                UNDO ISSUE-BLOCK, RETURN LC_RETURN.
             END.
          END.
          DO: 
             IF LD_StpTaxRef <> 0 THEN DO:   /* Generate Stamps & Taxes Document */
                ASSIGN LL_Work = (LC_Refund = "1")   /* On Agent? */
                       LC_Program = GetProgram("insur\GStpTax.p", GL_Develop).
                RUN VALUE(LC_Program) (BUFFER SUBFYL, BUFFER PRODUCT,BUFFER SYSENV,- LD_StpTaxRef,
                                       - LD_StpTaxRefLC,LL_Work,"C",            /* Cancellation */
                                       OUTPUT LR_RecID).
                IF RETURN-VALUE <> "" THEN DO:
                   ASSIGN LC_RETURN = RETURN-VALUE.
                   UNDO ISSUE-BLOCK, RETURN LC_RETURN.
                END.
             END.
    
             IF LD_AgtShare <> 0 THEN DO:
                ASSIGN LD_AgtShareLC = ROUND((LD_AgtShare * LD_CVRate), LI_LCDec)
                       LC_Program = GetProgram("insur\CrStpTax.p", GL_Develop).
                RUN VALUE(LC_Program) (BUFFER SUBFYL, LD_AgtShare,LD_AgtShareLC).
                IF RETURN-VALUE <> "" THEN DO:
                   ASSIGN LC_RETURN = RETURN-VALUE.
                   UNDO ISSUE-BLOCK, RETURN LC_RETURN.
                END.
             END.
         END.
         LC_Program = GetProgram("acc\ResetPayments.p", GL_Develop).
         RUN VALUE(LC_Program) (BUFFER POLCOM).
         IF LL_RollBack THEN DO:
            IF LR_DocRecID <> ? THEN DO:
               FIND GLDOCHDR WHERE RECID(GLDOCHDR) = LR_DocRecID NO-LOCK NO-ERROR.
               IF NOT AVAILABLE GLDOCHDR THEN DO:
                  MESSAGE "Could not Find Document!" SKIP(1)
                     VIEW-AS ALERT-BOX ERROR.
                  UNDO ISSUE-BLOCK, RETURN "ERROR".
               END.
            END.
            ASSIGN LL_WORK = no.
            MESSAGE "ROLL-BACK OPTION" SKIP(1)
                    "Commit Transaction?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Roll-Back Option..."
             UPDATE LL_WORK.
            IF NOT LL_Work THEN DO:
               LC_Work = GC_Dir + "GLDocErr.txt".
               IF LR_DocRecID <> ? THEN RUN acc\gl\R-AcDoc.p (RECID(GLDOCHDR), OUTPUT LC_WORK).
               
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
          LC_Program = GetProgram("insur\CrPrnDoc.p", GL_Develop).
          RUN VALUE(LC_Program) (BUFFER POLCOM,
                                 "11",         /* Policy Cancellation */
                                 SUBFYL.Sub_SerNo, "").
          IF RETURN-VALUE <> "" THEN
             UNDO ISSUE-BLOCK, RETURN "ERROR".
       END.
    END.
    RETURN "".
END PROCEDURE.

PROCEDURE CREAT_SUBFYL:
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

           IF LD_NetFirst < 0 THEN ASSIGN LC_SubType = "7".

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
              IF NOT ERROR-STATUS:ERROR AND LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
           END.
           ASSIGN SUBFYL.Sub_Type    = LC_SubType
                  SUBFYL.Product     = POLCOM.Product
                  SUBFYL.Policy_No   = POLCOM.Policy_No
                  SUBFYL.Endors_No   = LI_EndorsNo
                  SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo
                  SUBFYL.Cur_Code    = POLCOM.Cur_Code
                  SUBFYL.Src_of_Bus  = (IF LL_TPPROD THEN "1" ELSE POLCOM.Src_of_Bus)
                  SUBFYL.PIN         = POLCOM.PIN
                  SUBFYL.Inception   = LD_Inception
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
                  SUBFYL.PrmRefDate  = LD_PosIssued
                  SUBFYL.AgencyNo    = INT(GC_AGENCY). 
RETURN "".
END PROCEDURE.

PROCEDURE CREAT_UNPAID:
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
                           UNPAID.Prm_Status  = "P".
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
    
          IF UNPAID.TotalFC = 0 THEN ASSIGN UNPAID.PaidDate   = TODAY
                                            UNPAID.Prm_Status = "P".
END PROCEDURE.
PROCEDURE CheckRICessions:
    /*Purpose: CONTROL ON R/I Cessions & Facultative*/
    {insur\ManRICss.i}
END PROCEDURE.
