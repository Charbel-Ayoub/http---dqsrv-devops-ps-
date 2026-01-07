/*  File: LIB\ComputeCom.p
    Purpose: Compute  Agent,Introducer,Override Commissions rates & amounts.
    Input  Parameters: SUBFYL BUFFER.
    output Parameters: Agent,Introducer,Overide Commission rates And Commission Amounts in LC,FC,CC. */

DEF PARAMETER BUFFER SUBFYL  FOR SUBFYL.
DEF OUTPUT PARAMETER pd_AgtComRate  AS DEC.
DEF OUTPUT PARAMETER pd_IntComRate  AS DEC.
DEF OUTPUT PARAMETER pd_OvrComRate  AS DEC.
DEF OUTPUT PARAMETER pd_AgtComFC AS DEC.
DEF OUTPUT PARAMETER pd_AgtComLC AS DEC.
DEF OUTPUT PARAMETER pd_AgtComCC AS DEC.
DEF OUTPUT PARAMETER pd_IntComFC AS DEC.
DEF OUTPUT PARAMETER pd_IntComLC AS DEC.
DEF OUTPUT PARAMETER pd_IntComCC AS DEC.
DEF OUTPUT PARAMETER pd_OvrComFC AS DEC.
DEF OUTPUT PARAMETER pd_OvrComLC AS DEC.
DEF OUTPUT PARAMETER pd_OvrComCC AS DEC.

{incl\sysvar.i}
{insur\DefAgtGrp.i "NEW"}

DEF VAR LI_CCDec        AS INT   NO-UNDO.
DEF VAR LC_CCCur        AS CHAR  NO-UNDO.
DEF VAR LC_PRDSTR       AS CHAR  NO-UNDO.
DEF VAR LI_PRD_NO       AS INT   NO-UNDO.
DEF VAR LC_Work       AS CHAR           NO-UNDO.
DEF VAR LI_RoundTo    AS INT            NO-UNDO.
DEF VAR LI_RoundLC    AS INT            NO-UNDO.
DEF VAR LD_AgtComRate AS DEC            NO-UNDO.
DEF VAR LD_AgtComFC   AS DEC            NO-UNDO.
DEF VAR LD_AgtComLC   AS DEC            NO-UNDO.
DEF VAR LD_CCRate     AS DEC            NO-UNDO.
DEF VAR LD_IntComRate AS DEC            NO-UNDO.
DEF VAR LD_IntComFC   AS DEC            NO-UNDO.
DEF VAR LD_IntComLC   AS DEC            NO-UNDO.
DEF VAR LD_PolCurRate AS DEC            NO-UNDO.
DEF VAR LI_ValueDate  AS INT            NO-UNDO.
DEF VAR LD_AdjComRate AS DEC            NO-UNDO.
DEF VAR LD_OvrComRate AS DEC            NO-UNDO.
DEF VAR LD_OvrRates   AS DEC  EXTENT 4  NO-UNDO.
DEF VAR LI_AgtLevel   AS INT            NO-UNDO.
DEF VAR LC_Agent      AS CHAR           NO-UNDO.
DEF VAR LC_Parents    AS CHAR           NO-UNDO.
DEF VAR LI_Nbr        AS INT            NO-UNDO.
DEF VAR i             AS INT            NO-UNDO.
DEF VAR LI_Level      AS INT            NO-UNDO.
DEF VAR LD_ComRate    AS DEC            NO-UNDO.
DEF VAR LI_PolYear    AS INT            NO-UNDO.
DEF VAR LI_Duration   AS INT            NO-UNDO.
/*DEF VAR LD_Discount   AS DEC            NO-UNDO.
DEF VAR LD_DiscShare  AS DEC            NO-UNDO.*/
DEF VAR LD_TotalCom   AS DEC            NO-UNDO.
DEF VAR dComBasisAmt  AS DEC            NO-UNDO.

FIND POLCOM WHERE POLCOM.Pol_Serno = SUBFYL.Pol_serno NO-LOCK NO-ERROR.
 IF NOT AVAILABLE POLCOM THEN DO:
     RETURN "NO-POLCOM".
 END.
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODUCT THEN DO:
     RETURN "NO-PRODUCT".
 END.
RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, OUTPUT LI_PRD_NO).
FIND PRODSTR WHERE PRODSTR.Product = LC_PRDSTR
               AND PRODSTR.Str_No  = LI_PRD_NO NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODSTR THEN DO:
     RETURN "NO-PRODSTR".
 END.

IF PRODUCT.ALPRODUCT THEN DO:
   RUN Lib\ALPComputeCom.P(BUFFER POLCOM, BUFFER SUBFYL, BUFFER PRODUCT, BUFFER PRODSTR, OUTPUT pd_AgtComRate, OUTPUT pd_IntComRate,
                           OUTPUT pd_OvrComRate, OUTPUT pd_AgtComFC, OUTPUT pd_AgtComLC, OUTPUT pd_AgtComCC, OUTPUT pd_IntComFC,
                           OUTPUT pd_IntComLC, OUTPUT pd_IntComCC, OUTPUT pd_OvrComFC, OUTPUT pd_OvrComLC, OUTPUT pd_OvrComCC).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
   RETURN "".
END.

FIND FIRST SYSENV NO-LOCK NO-ERROR.
 IF NOT AVAILABLE SYSENV THEN DO:
    RETURN "NO-SYSENV".
 END.
 RUN lib\GetCYDes.p(SYSENV.Budget_Cur, no, OUTPUT LC_Work).
 ASSIGN LC_CCCur   = SYSENV.Budget_Cur
        LI_CCDec   = INTEGER(ENTRY(3,LC_Work)).
RUN lib\GetCYRat.p (SUBFYL.Issued, SYSENV.Budget_Cur, OUTPUT LD_CCRate).
IF SUBFYL.Com_Rate = 0 THEN RETURN "".
CASE POLCOM.Com_Type:
    WHEN ""  THEN dComBasisAmt = SUBFYL.FC_Net.
    WHEN "1" THEN dComBasisAmt = SUBFYL.FC_Net + SUBFYL.FC_Charges.
    WHEN "2" THEN dComBasisAmt = SUBFYL.FC_Net + SUBFYL.FC_Charges + SUBFYL.FC_Cost.
    WHEN "3" THEN dComBasisAmt = SUBFYL.FC_Total.
END CASE.
IF dComBasisAmt = 0 THEN RETURN "".

RUN lib\GetCYDes.p  ("01", no, OUTPUT LC_Work).
    ASSIGN LI_RoundLC = INTEGER(ENTRY(3, LC_Work)).
RUN lib\GetCYDes.p  (SUBFYL.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LI_RoundTo = INTEGER(ENTRY(3, LC_Work)).
RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PolCurRate).

ASSIGN LI_PolYear    = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))
       LI_Duration   = (IF PRODUCT.Category <> "L" 
                           THEN 1
                           ELSE (Year(POLCOM.Expiry) - Year(POLCOM.Inception)))
       LI_AgtLevel   = INTEGER(POLCOM.Level).
     /*  LD_Discount   = SUBFYL.Discount + SUBFYL.AddDiscount.*/

/*IF POLCOM.DiscPayer = "C" THEN
   LD_Discount = 0. */
IF GC_CoDir = "Nisr" THEN DO:
   FIND CODES WHERE CODES.Tbl_Name = "KYNETIC"
                AND CODES.Code = "PRODUCTS" NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      IF LOOKUP(POLCOM.Product, CODES.Eng_Full) > 0 THEN DO:
         IF SUBFYL.Issued < SUBFYL.Inception THEN DO:
            LI_PolYear = 0.
         END.
         ELSE DO:
            RUN lib\DateMDif.p (SUBFYL.Inception, SUBFYL.Issued, OUTPUT LI_PolYear).
            ASSIGN LI_PolYear = TRUNCATE(LI_PolYear / 12, 0).
         END.
      END.
   END.
END.

IF POLCOM.Agt_Type = "M" AND               /* Marketing Sales Force */
   LI_AgtLevel > 1       THEN DO:          /* and Not a UNIT-HEAD   */
   FIND PYRAMID WHERE PYRAMID.Pyr_ID = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PYRAMID THEN
      ASSIGN LD_OvrRates = 100.
   ELSE DO:
      IF PYRAMID.Effective > SUBFYL.Issued THEN DO:
         ASSIGN LD_OvrRates [1] = PYRAMID.Previous_Pct[1] 
                LD_OvrRates [2] = PYRAMID.Previous_Pct[2] 
                LD_OvrRates [3] = PYRAMID.Previous_Pct[3] 
                LD_OvrRates [4] = PYRAMID.Previous_Pct[4].
      END.
      ELSE DO:
         ASSIGN LD_OvrRates [1] = PYRAMID.Override_Pct[1] 
                LD_OvrRates [2] = PYRAMID.Override_Pct[2] 
                LD_OvrRates [3] = PYRAMID.Override_Pct[3] 
                LD_OvrRates [4] = PYRAMID.Override_Pct[4].
      END.
   END.
   ASSIGN LD_AdjComRate = ROUND(SUBFYL.Com_Rate * 
                                LD_OvrRates[LI_AgtLevel] / 100, LI_RoundTo)
          LD_OvrComRate = ROUND(SUBFYL.Com_Rate * ((100 - LD_OvrRates[LI_AgtLevel]) / 100) , LI_RoundTo).
   IF PRODSTR.Ovrd_Period < LI_PolYear + 1 THEN
      LD_OvrComRate = 0.
END.
ELSE DO:
   ASSIGN LD_AdjComRate = SUBFYL.Com_Rate
          LD_OvrComRate = 0.
END.

ASSIGN LI_ValueDate  = (YEAR(TODAY) * 100) + MONTH(TODAY)
       LD_AgtComRate = ROUND(LD_AdjComRate  * 
                            (100 - SUBFYL.IntrodComRate) / 100, LI_RoundTo)
       LD_AgtComFC   = ROUND(dComBasisAmt  * LD_AgtComRate / 100,LI_RoundTo)
       LD_AgtComLC   = ROUND((LD_AgtComFC   * LD_PolCurRate), LI_RoundLC)
       LD_IntComRate = LD_AdjComRate - LD_AgtComRate
       LD_IntComFC   = ROUND(dComBasisAmt  * LD_IntComRate / 100,LI_RoundTo) 
       LD_IntComLC   = ROUND((LD_IntComFC   * LD_PolCurRate), LI_RoundLC)
                       /* Agent pays Maximum his Commission and Co. pays the balance (if any) */
       LD_TotalCom   = ROUND(dComBasisAmt  * SUBFYL.Com_Rate / 100,LI_RoundTo).

/*IF LD_Discount <> 0 THEN 
   ASSIGN LD_Discount = (IF LD_Discount > 0
                            THEN MINIMUM(LD_Discount, LD_TotalCom)
                            ELSE MAXIMUM(LD_Discount, LD_TotalCom)).*/
ASSIGN pd_AgtComRate = LD_AgtComRate
       pd_IntComRate = LD_IntComRate
       pd_OvrComRate = LD_OvrComRate.
IF LD_AgtComFC <> 0 THEN DO:   /* Main Agent Record */
  /*ASSIGN LD_DiscShare = - Round(LD_Discount * 
                                (LD_AgtComRate / SUBFYL.Com_Rate), LI_RoundTo).*/
  ASSIGN pd_AgtComFC = LD_AgtComFC
         pd_AgtComLC = LD_AgtComLC.
  IF SUBFYL.CUR_CODE <> LC_CCCur THEN DO:
      pd_AgtComCC = ROUND(pd_AgtComLC / LD_CCRATE, LI_CCDec). 
  END.
  ELSE DO:
      pd_AgtComCC = pd_AgtComFC.
  END.
END.

IF LD_IntComFC <> 0 THEN DO:   /* Introductory Agent Record */
  /*ASSIGN LD_DiscShare = - Round(LD_Discount * 
                                (LD_IntComRate / SUBFYL.Com_Rate), LI_RoundTo).*/
  ASSIGN pd_IntComFC = LD_IntComFC
         pd_IntComLC = LD_IntComLC.
  IF SUBFYL.CUR_CODE <> LC_CCCur THEN DO:
      pd_IntComCC = ROUND(pd_IntComLC / LD_CCRATE, LI_CCDec). 
  END.
  ELSE DO:
      pd_IntComCC = pd_IntComFC.
  END.
END.

IF LD_OvrComRate > 0 AND
  LI_AgtLevel   > 1 THEN DO:          /* Distribute Override */
  FIND AGTPYR WHERE AGTPYR.Agt_Code = SUBFYL.Agt_Code
                AND AGTPYR.Pyr_ID   = PRODSTR.Pyr_ID
                AND AGTPYR.Level    = POLCOM.Level NO-LOCK NO-ERROR.
  IF AVAILABLE AGTPYR THEN DO:
     IF LI_AgtLevel = 2 THEN 
        ASSIGN LC_Parents = AGTPYR.UH_Code.
     ELSE 
        IF LI_AgtLevel = 3 THEN 
           ASSIGN LC_Parents = AGTPYR.CN_Code + "," + AGTPYR.UH_Code.
        ELSE
           ASSIGN LC_Parents = AGTPYR.SL_Code + "," + 
                               AGTPYR.CN_Code + "," + AGTPYR.UH_Code.
     ASSIGN LI_Nbr   = LI_AgtLevel - 1
            LI_Level = LI_AgtLevel.

     DO i = 1 TO LI_Nbr:
        ASSIGN LC_Agent = ENTRY(i, LC_Parents)
               LI_Level = LI_Level - 1.
        IF LC_Agent = "" THEN NEXT.
        ASSIGN LD_ComRate  = ROUND(SUBFYL.Com_Rate * 
                                   (LD_OvrRates[Li_Level] - 
                                     LD_OvrRates[LI_AgtLevel])
                                                   / 100, 2)
               LD_AgtComFC = ROUND(dComBasisAmt * LD_ComRate / 100, LI_RoundTo)
               LD_AgtComLC = ROUND((LD_AgtComFC * LD_PolCurRate), LI_RoundLC).
        IF LD_AgtComFC <> 0 THEN DO:
           /*ASSIGN LD_DiscShare = - Round(LD_Discount * 
                                         (LD_ComRate / SUBFYL.Com_Rate), LI_RoundTo).*/
           ASSIGN pd_OvrComFC = pd_OvrComFC + LD_AgtComFC 
                  pd_OvrComLC = pd_OvrComLC + LD_AgtComLC.
        END.
     END.
     IF SUBFYL.CUR_CODE <> LC_CCCur THEN DO:
         pd_OvrComCC = ROUND(pd_OvrComLC / LD_CCRATE, LI_CCDec). 
     END.
     ELSE DO:
         pd_OvrComCC = pd_OvrComFC.
     END.


  END.
END.
RETURN "".
/* eof lib\ComputeCom.p */

