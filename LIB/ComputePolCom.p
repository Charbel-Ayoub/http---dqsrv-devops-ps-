/*  File: LIB\ComputeCurCom.p
    Purpose: Compute  Agent, Commissions rates & amounts.
    Input  Parameters: SUBFYL BUFFER.
    output Parameters: Agent Commission rates And Commission Amounts in FC. */

DEF PARAM  BUFFER POLCOM            FOR POLCOM.
DEF INPUT  PARAMETER LL_TAX         AS LOG.
DEF INPUT  PARAMETER LC_DISCOUNT    AS CHAR. /* "N FOR NONE, O FOR ORIGINAL POLCOM DISCOUNT ONLY, A FOR ALL DISCOUNTS" */
DEF OUTPUT PARAMETER LD_COMAMT      AS DEC.
DEF OUTPUT PARAMETER LD_OvrComRate  AS DEC.

DEF VAR LI_CCDec      AS INT            NO-UNDO.
DEF VAR LC_CCCur      AS CHAR           NO-UNDO.
DEF VAR LC_PRDSTR     AS CHAR           NO-UNDO.
DEF VAR LI_PRD_NO     AS INT            NO-UNDO.
DEF VAR LC_Work       AS CHAR           NO-UNDO.
DEF VAR LD_AgtComRate AS DEC            NO-UNDO.
DEF VAR LD_AgtComFC   AS DEC            NO-UNDO.
DEF VAR LD_CCRate     AS DEC            NO-UNDO.
DEF VAR LD_AdjComRate AS DEC            NO-UNDO.
DEF VAR LD_OvrRates   AS DEC  EXTENT 4  NO-UNDO.
DEF VAR LI_AgtLevel   AS INT            NO-UNDO.
DEF VAR LI_Nbr        AS INT            NO-UNDO.
DEF VAR i             AS INT            NO-UNDO.
DEF VAR LI_Level      AS INT            NO-UNDO.
DEF VAR LD_ComRate    AS DEC            NO-UNDO.
DEF VAR LI_PolYear    AS INT            NO-UNDO.
DEF VAR LI_Duration   AS INT            NO-UNDO.
DEF VAR Ld_date       AS DATE           NO-UNDO.
DEF VAR ld_ComPol     AS DEC            NO-UNDO.
DEF VAR dComBasisAmt  AS DEC            NO-UNDO.
DEF VAR ld_IntRate    AS DEC            NO-UNDO.

ASSIGN LD_ComAmt   = 0.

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

FIND CURRENCY OF POLCOM NO-LOCK NO-ERROR.

       CASE POLCOM.Com_Type:
           WHEN ""  THEN dComBasisAmt = POLCOM.Net_Premium.
           WHEN "1" THEN dComBasisAmt = POLCOM.Net_Premium + Polcom.Charges.
           WHEN "2" THEN dComBasisAmt = POLCOM.Net_Premium + Polcom.Charges + POLCOM.POLICY_Cost.
           WHEN "3" THEN dComBasisAmt = POLCOM.Total_Premium.
       END CASE.
       
       ASSIGN LI_AGTLEVEL = INTEGER(POLCOM.Level)
              LI_PolYear  = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)).

       LD_COMPOL = POLCOM.Com1_Rate.
       IF LI_PolYear = POLCOM.Com2_Period + 1 THEN LD_COMPOL = POLCOM.Com3_Rate.
       ELSE IF LI_PolYear > 1 THEN LD_COMPOL = POLCOM.Com2_Rate.
       
       IF POLCOM.Agt_Type = "M" AND               /* Marketing Sales Force */
          LI_AgtLevel > 1 AND AVAIL PRODSTR THEN DO:          /* and Not a UNIT-HEAD   */

           FIND PYRAMID WHERE PYRAMID.Pyr_ID = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PYRAMID THEN
              ASSIGN LD_OvrRates = 100.
           ELSE DO:
              ld_Date = POLCOM.Issued.
              IF ld_Date = ? THEN ld_Date = TODAY.
              IF PYRAMID.Effective > ld_date THEN DO:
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
           ASSIGN LD_AdjComRate = ROUND(LD_COMPOL * 
                                        LD_OvrRates[LI_AgtLevel] / 100, 2)
                  LD_OvrComRate = 100 - LD_OvrRates[LI_AgtLevel].
           IF PRODSTR.Ovrd_Period < LI_PolYear + 1 THEN
              LD_OvrComRate = 0.
       END.
       ELSE 
       ASSIGN LD_AdjComRate = LD_COMPOL
              LD_OvrComRate = 0.
/*       DISPLAY "LD_AdjComRate = " LD_AdjComRate "LD_OvrRates[LI_AgtLevel] = " LD_OvrRates[LI_AgtLevel] "LD_OvrComRate = " LD_OvrComRate. */
       ld_IntRate = (IF LI_PolYear = 1 THEN POLCOM.IntrodCom[1] ELSE POLCOM.IntrodCom[2]).
       ASSIGN LD_AgtComRate = ROUND(LD_AdjComRate  * 
                              (100 - ld_IntRate) / 100, 2)
              LD_ComAmt     = ROUND(dComBasisAmt * LD_AdjComRate / 100, CURRENCY.Nbr_Dec).

       IF LL_TAX THEN DO:
          RUN lib\GetParam.p ("_SYSTEM.INI", "TAX-ON-COMMIS", OUTPUT LC_WORK).
          ASSIGN LD_ComAmt  = ROUND(LD_ComAmt * (1 - (DECIMAL(LC_WORK) / 100)),CURRENCY.Nbr_Dec).
       END.
       IF POLCOM.DiscAmt <> 0 AND LC_DISCOUNT = "A" THEN DO:
           IF POLCOM.DiscPayer <> "C"  THEN LD_ComAmt = LD_ComAmt - POLCOM.DiscAmt.
       END.
