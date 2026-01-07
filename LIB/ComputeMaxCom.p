/*  File: LIB\ComputeMaxCom.p
    Purpose: Compute  Agent, Commissions rates & amounts.
    Input  Parameters: SUBFYL BUFFER.
    output Parameters: Agent Commission rates And Commission Amounts in FC. */

DEF PARAMETER BUFFER SUBFYL  FOR SUBFYL.
DEF OUTPUT PARAMETER pd_ComRate  AS DEC.
DEF OUTPUT PARAMETER pd_ComFC    AS DEC.

{incl\sysvar.i}
{insur\DefAgtGrp.i "NEW"}

DEF VAR LI_CCDec        AS INT   NO-UNDO.
DEF VAR LC_CCCur        AS CHAR  NO-UNDO.
DEF VAR LC_PRDSTR       AS CHAR  NO-UNDO.
DEF VAR LI_PRD_NO       AS INT   NO-UNDO.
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

IF SUBFYL.Com_Rate = 0 THEN RETURN "".
CASE POLCOM.Com_Type:
    WHEN ""  THEN dComBasisAmt = SUBFYL.FC_Net.
    WHEN "1" THEN dComBasisAmt = SUBFYL.FC_Net + SUBFYL.FC_Charges.
    WHEN "2" THEN dComBasisAmt = SUBFYL.FC_Net + SUBFYL.FC_Charges + SUBFYL.FC_Cost.
    WHEN "3" THEN dComBasisAmt = SUBFYL.FC_Total.
END CASE.
IF dComBasisAmt = 0 THEN RETURN "".

ASSIGN LI_PolYear    = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))
       LI_AgtLevel   = INTEGER(POLCOM.Level).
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

I = 1.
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


   FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = SUBFYL.Agt_Code
                       AND AGTPYR.Pyr_ID   = PRODSTR.Pyr_ID
                       AND AGTPYR.Level    = POLCOM.Level NO-LOCK NO-ERROR.
   I = LI_AgtLevel.
   IF AVAILABLE AGTPYR THEN DO:
      IF AGTPYR.UH_Code <> "" THEN I = 1.
      ELSE DO:
          IF AGTPYR.CN_Code <> "" THEN I = 2.
          ELSE IF AGTPYR.SL_Code <> "" THEN I = 3.
      END.
   END.

   ASSIGN LD_AdjComRate = ROUND(SUBFYL.Com_Rate * 
                                LD_OvrRates[LI_AgtLevel] / 100, 2).
   IF PRODSTR.Ovrd_Period <> 0 AND PRODSTR.Ovrd_Period >= LI_PolYear + 1 AND I < LI_AgtLevel THEN 
      ASSIGN LD_AdjComRate = ROUND(SUBFYL.Com_Rate * 
                                   LD_OvrRates[I] / 100, 2).
END.
ELSE DO:
   ASSIGN LD_AdjComRate = SUBFYL.Com_Rate.
END.
   
ASSIGN pd_ComFC   = ROUND((dComBasisAmt  * LD_AdjComRate) / 100, 2)
       pd_ComRate = LD_AdjComRate.

RETURN "".
/* eof lib\ComputeCom.p */

