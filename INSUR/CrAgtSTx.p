/*     File: insur\CrAgtSTx.p
    Purpose: Create Agent(s) Stamps & Tax Refund Record(s)
 Parameters: Record Type     Code
             -----------     ----
             Commission      "0"
             Introd.Com      "1"
             Override Com.   "2"
             Adjustment      "3"
             Tax/Stamps      "4"       
             Discount        "5"
             Adv/Commission  "6"
*/

DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER SUBFYL  FOR SUBFYL.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
DEF INPUT PARAMETER  PD_StpTax   AS DEC  NO-UNDO.

{incl\sysvar.i}

DEF VAR LC_Work       AS CHAR           NO-UNDO.
DEF VAR LI_RoundTo    AS INT            NO-UNDO.
DEF VAR LI_RoundLC    AS INT            NO-UNDO.
DEF VAR LD_AgtComRate AS DEC            NO-UNDO.
DEF VAR LD_AgtComFC   AS DEC            NO-UNDO.
DEF VAR LD_AgtComLC   AS DEC            NO-UNDO.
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
DEF VAR LD_Discount   AS DEC            NO-UNDO.
DEF VAR LD_DiscShare  AS DEC            NO-UNDO.
DEF VAR LD_TotalCom   AS DEC            NO-UNDO.

IF SUBFYL.FC_Net   = 0 OR
   SUBFYL.Com_Rate = 0 THEN RETURN "".

RUN lib\GetCYDes.p  ("01", no, OUTPUT LC_Work).
    ASSIGN LI_RoundLC = INTEGER(ENTRY(3, LC_Work)).
RUN lib\GetCYDes.p  (SUBFYL.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LI_RoundTo = INTEGER(ENTRY(3, LC_Work)).
RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PolCurRate).

ASSIGN LI_PolYear    = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))
       LI_Duration   = (IF PRODUCT.Category <> "L" 
                           THEN 1
                           ELSE (Year(POLCOM.Expiry) - Year(POLCOM.Inception)))
       LI_AgtLevel   = INTEGER(POLCOM.Level)
       LD_Discount   = 0.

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
   ASSIGN LD_AdjComRate = ROUND(100 *      /* 100% */
                                LD_OvrRates[LI_AgtLevel] / 100, LI_RoundTo)
          LD_OvrComRate = 100 - LD_OvrRates[LI_AgtLevel].
END.
ELSE DO:
   ASSIGN LD_AdjComRate = 100              /* 100% */
          LD_OvrComRate = 0.
END.

ASSIGN LI_ValueDate  = (YEAR(TODAY) * 100) + MONTH(TODAY)
       LD_AgtComRate = ROUND(LD_AdjComRate  * 
                            (100 - SUBFYL.IntrodComRate) / 100, LI_RoundTo)
       LD_AgtComFC   = ROUND(PD_StpTax  * LD_AgtComRate / 100,LI_RoundTo)
       LD_AgtComLC   = ROUND((LD_AgtComFC   * LD_PolCurRate), LI_RoundLC)
       LD_IntComRate = LD_AdjComRate - LD_AgtComRate
       LD_IntComFC   = ROUND(PD_StpTax  * LD_IntComRate / 100,LI_RoundTo) 
       LD_IntComLC   = ROUND((LD_IntComFC   * LD_PolCurRate), LI_RoundLC)
                       /* Agent pays Maximum his Commission and Co. pays the balance (if any) */
       LD_TotalCom   = ROUND(PD_StpTax  * 100 / 100,LI_RoundTo).
IF LD_Discount <> 0 THEN 
   ASSIGN LD_Discount = (IF LD_Discount > 0
                            THEN MINIMUM(LD_Discount, LD_TotalCom)
                            ELSE MAXIMUM(LD_Discount, LD_TotalCom)).

DO TRANSACTION
   ON ERROR  UNDO,  RETURN "ERROR"
   ON ENDKEY UNDO,  RETURN "ERROR"
   ON STOP   UNDO,  RETURN "ERROR"
   ON QUIT   UNDO,  RETURN "ERROR":

   IF LD_AgtComFC <> 0 THEN DO:   /* Main Agent Record */
      CREATE COMFILE.
      ASSIGN LD_DiscShare        = - Round(LD_Discount * 
                                          (LD_AgtComRate / 100), LI_RoundTo)
             COMFILE.Agt_Code    = SUBFYL.Agt_Code
             COMFILE.Cur_Code    = SUBFYL.Cur_Code
             COMFILE.RecType     = "0"      /* Commission */
             COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
             COMFILE.ComStatus   = "U"
             COMFILE.PolYear     = LI_PolYear
             COMFILE.PolDuration = LI_Duration
             COMFILE.ComValue    = LI_ValueDate
             COMFILE.FC_ComAmt   = LD_AgtComFC
             COMFILE.LC_ComAmt   = LD_AgtComLC
             COMFILE.FC_Discount = LD_DiscShare
             COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
             COMFILE.ComType     = "C"      /* Commission */
             COMFILE.ComRate     = LD_AgtComRate
             COMFILE.IntRate     = LD_IntComRate
             COMFILE.OvrRate     = LD_OvrComRate
             COMFILE.AppliedRate = LD_AgtComRate
             COMFILE.SrcAgt      = SUBFYL.Agt_Code.
   END.
   
   IF LD_IntComFC <> 0 THEN DO:   /* Introductory Agent Record */
      CREATE COMFILE.      
      ASSIGN LD_DiscShare        = - Round(LD_Discount * 
                                           (LD_IntComRate / 100), LI_RoundTo)
             COMFILE.Agt_Code    = SUBFYL.IntrodAgt
             COMFILE.Cur_Code    = SUBFYL.Cur_Code
             COMFILE.RecType     = "1"      /* Introductory Com. */
             COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
             COMFILE.ComStatus   = "U"
             COMFILE.PolYear     = LI_PolYear
             COMFILE.PolDuration = LI_Duration
             COMFILE.ComValue    = LI_ValueDate
             COMFILE.FC_ComAmt   = LD_IntComFC
             COMFILE.LC_ComAmt   = LD_IntComLC
             COMFILE.FC_Discount = LD_DiscShare
             COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
             COMFILE.ComType     = "I"      /* Introd.Com. */
             COMFILE.ComRate     = LD_AgtComRate
             COMFILE.IntRate     = LD_IntComRate
             COMFILE.OvrRate     = LD_OvrComRate
             COMFILE.AppliedRate = LD_IntComRate
             COMFILE.SrcAgt      = SUBFYL.Agt_Code.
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
            ASSIGN LD_ComRate  = ROUND(100 * 
                                       (LD_OvrRates[Li_Level] - 
                                         LD_OvrRates[LI_AgtLevel])
                                                       / 100, 2)
                   LD_AgtComFC = ROUND(PD_StpTax * LD_ComRate / 100, LI_RoundTo)
                   LD_AgtComLC = ROUND((LD_AgtComFC  * LD_PolCurRate), LI_RoundLC).
            IF LD_AgtComFC <> 0 THEN DO:
               CREATE COMFILE.
               ASSIGN LD_DiscShare        = - Round(LD_Discount * 
                                                    (LD_ComRate / 100), LI_RoundTo)
                      COMFILE.Agt_Code    = LC_Agent
                      COMFILE.Cur_Code    = SUBFYL.Cur_Code
                      COMFILE.RecType     = "2"    /* Override Com.*/
                      COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
                      COMFILE.ComStatus   = "U"
                      COMFILE.PolYear     = LI_PolYear
                      COMFILE.PolDuration = LI_Duration
                      COMFILE.ComValue    = LI_ValueDate
                      COMFILE.FC_ComAmt   = LD_AgtComFC
                      COMFILE.LC_ComAmt   = LD_AgtComLC
                      COMFILE.FC_Discount = LD_DiscShare
                      COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
                      COMFILE.ComType     = "O"      /* Overriding */
                      COMFILE.ComRate     = LD_AgtComRate
                      COMFILE.IntRate     = LD_IntComRate
                      COMFILE.OvrRate     = LD_OvrComRate
                      COMFILE.AppliedRate = LD_ComRate
                      COMFILE.SrcAgt      = SUBFYL.Agt_Code.            
            END.
         END.
      END.
   END.
END. /* TRANSACTION */
RETURN "".
  
/* eof insur\CrAgtSTx.p */
