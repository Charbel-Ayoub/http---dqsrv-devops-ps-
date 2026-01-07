/*     File: insur\ALPCrSubCom.p
    Purpose: Create Subscription Commission Record(s)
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

{incl\sysvar.i}

DEF VAR LC_Work       AS CHAR           NO-UNDO.
DEF VAR LC_SIGN       AS CHAR           NO-UNDO.
DEF VAR LI_RoundTo    AS INT            NO-UNDO.
DEF VAR LI_COMSEQ     AS INT            NO-UNDO.
DEF VAR LI_RoundLC    AS INT            NO-UNDO.
DEF VAR LD_AgtComRate AS DEC            NO-UNDO.
DEF VAR Ld_realcompct AS DEC            NO-UNDO.
DEF VAR LD_Amt        AS DEC            NO-UNDO.
DEF VAR LD_ComAmt_AGT AS DEC            NO-UNDO.
DEF VAR LD_ComAmt_Int AS DEC            NO-UNDO.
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
DEF VAR LI_IntrLevel  AS INT            NO-UNDO.
DEF VAR LC_Agent      AS CHAR           NO-UNDO.
DEF VAR LC_Parents    AS CHAR           NO-UNDO.
DEF VAR LI_Nbr        AS INT            NO-UNDO.
DEF VAR i             AS INT            NO-UNDO.
DEF VAR Li            AS INT            NO-UNDO.
DEF VAR LI_Level      AS INT            NO-UNDO.
DEF VAR LD_ComRate    AS DEC            NO-UNDO.
DEF VAR LI_PolYear    AS INT            NO-UNDO.
DEF VAR LI_PolYear1   AS INT            NO-UNDO.
DEF VAR LI_Duration   AS INT            NO-UNDO.
DEF VAR LD_Discount   AS DEC            NO-UNDO.
DEF VAR LD_DiscShare  AS DEC            NO-UNDO.
DEF VAR LD_TotalCom   AS DEC            NO-UNDO.
DEF VAR LC_COMSTRING  AS CHAR           NO-UNDO.
DEF VAR LC_tlp        AS CHAR           NO-UNDO.
DEF VAR LD_TComAgt    AS DEC            NO-UNDO.
DEF VAR LD_TComInt    AS DEC            NO-UNDO.
DEF VAR LD_TComOvr    AS DEC            NO-UNDO.

DEF TEMP-TABLE T-COMFILE NO-UNDO LIKE COMFILE.

IF NOT PRODUCT.ALPRODUCT THEN DO:
   RUN INSUR\CrSubCom.P(BUFFER POLCOM,BUFFER SUBFYL,BUFFER PRODUCT,BUFFER PRODSTR).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
   RETURN "".
END.

RUN INSUR\PROD\ALPGETSTR.P (POLCOM.PRODUCT,POLCOM.STR_NO,"TermLifePlan",POLCOM.CUR_CODE,output LC_tlp).
IF RETURN-VALUE <> "" OR LC_tlp = "" THEN LC_tlp = "NO".

FIND UNPAID WHERE UNPAID.REFERCODE = "POL#"
              AND UNPAID.SERIALNO  = SUBFYL.SUB_SERNO 
              NO-LOCK NO-ERROR.
IF AVAILABLE UNPAID AND UNPAID.PRM_STATUS = "P" THEN DO:
   RUN insur\funds\payplcord.p (BUFFER unpaid).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
END.

FIND ALPSUBS WHERE ALPSUBS.REFERCODE = "POL#"
               AND ALPSUBS.SERIALNO  = SUBFYL.SUB_SERNO 
               NO-LOCK NO-ERROR.
IF NOT AVAILABLE ALPSUBS THEN DO:
    FIND ALPSUBS WHERE ALPSUBS.REFERCODE = "REF#"
                   AND ALPSUBS.SERIALNO  = SUBFYL.SUB_SERNO 
                   NO-LOCK NO-ERROR.
END.
IF AVAILABLE ALPSUBS AND ALPSUBS.POL_ACC_NO <> "" AND PRODUCT.ULPRODUCT
    THEN ASSIGN LC_COMSTRING = ALPSUBS.POL_ACC_NO.
    ELSE ASSIGN LI_PolYear    = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
                LD_TotalCom   = ROUND(SUBFYL.FC_Net * SUBFYL.Com_Rate / 100,2)
                LD_TotalCom   = (IF LD_TotalCom = ? THEN 0.00 ELSE LD_TotalCom)
                LC_COMSTRING  = STRING(LI_PolYear) + ":" + STRING(LD_TotalCom) + "|".

ASSIGN LI_PolYear1 = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1.

RUN lib\GetCYDes.p  ("01", no, OUTPUT LC_Work).
    ASSIGN LI_RoundLC = INTEGER(ENTRY(3, LC_Work)).
RUN lib\GetCYDes.p  (SUBFYL.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LI_RoundTo = INTEGER(ENTRY(3, LC_Work)).
RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PolCurRate).

ASSIGN LI_Duration  = Year(POLCOM.Expiry) - Year(POLCOM.FirstInception)
       LI_AgtLevel  = INTEGER(POLCOM.Level)
       LD_Discount  = ROUND(SUBFYL.Discount + SUBFYL.AddDiscount,LI_RoundTo)
       LD_Discount  = (IF LD_Discount = ? THEN 0.00 ELSE LD_Discount)
       LI_ValueDate = (YEAR(TODAY) * 100) + MONTH(TODAY)
       LI_COMSEQ    = 0 
       LD_TotalCom  = 0
       Ld_realcompct = 100
       LD_OvrRates  = 100.

/*IF POLCOM.Agt_Type = "P" THEN DO:*/
   FIND PYRCATEG WHERE PYRCATEG.PYR_ID = PRODSTR.Pyr_ID
                   AND PYRCATEG.AGT_TYPE = POLCOM.Agt_Type NO-LOCK NO-ERROR.
   IF AVAILABLE PYRCATEG THEN ASSIGN Ld_realcompct = (IF PYRCATEG.Com_pct = ? THEN 100 ELSE PYRCATEG.Com_pct).
/*END.*/

IF POLCOM.DiscPayer = "C" THEN LD_Discount = 0.
/*
IF POLCOM.Agt_Type = "M" AND               /* Marketing Sales Force */
   LI_AgtLevel > 1       THEN DO:          /* and Not a UNIT-HEAD   */
*/
   FIND PYRAMID WHERE PYRAMID.Pyr_ID = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
   IF AVAILABLE PYRAMID THEN DO:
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
/*
END.
*/
/* SNA TRANSPOSITION DATE */
ASSIGN LD_TComAgt = 0 
       LD_TComInt = 0 
       LD_TComOvr = 0.

DO LI = 1 TO NUM-ENTRIES(LC_COMSTRING,"|"):
   ASSIGN lc_work = ENTRY(LI,LC_COMSTRING,"|").
   ASSIGN LI_AgtLevel  = INTEGER(POLCOM.Level).
   IF NUM-ENTRIES(LC_work,":") < 2 THEN NEXT.
   ASSIGN LI_PolYear    = INT(ENTRY(1,LC_work,":"))
          LD_Amt        = DEC(ENTRY(2,LC_work,":"))
          LC_SIGN       = (IF LD_AMT < 0 THEN "N" ELSE "P")
          LD_ComAmt_AGT = round(LD_Amt * Ld_realcompct / 100,2)
          LD_OvrComRate = 0.

   IF (POLCOM.Agt_Type = "P" OR POLCOM.Agt_Type = "D") AND LC_tlp = "NO" AND LI_PolYear > 1 THEN LD_ComAmt_AGT = 0.

   IF PRODSTR.Ovrd_Period >= LI_PolYear THEN DO:
      IF SUBFYL.Issued < 10/1/2003 THEN ASSIGN LD_Amt = ROUND(LD_ComAmt_AGT * 100 / LD_OvrRates[LI_AgtLevel], LI_RoundTo).
                                   ELSE ASSIGN LD_ComAmt_AGT = ROUND(LD_ComAmt_AGT * LD_OvrRates[LI_AgtLevel] / 100, LI_RoundTo).
      ASSIGN LD_OvrComRate = 100 - LD_OvrRates[LI_AgtLevel].
   END.
   ASSIGN LD_IntComRate = (IF SUBFYL.IntrodComRate = ? THEN 0.00 ELSE SUBFYL.IntrodComRate)
          LD_ComAmt_INT = ROUND(LD_ComAmt_AGT * (LD_IntComRate / 100), LI_RoundTo)
          LD_ComAmt_AGT = LD_ComAmt_AGT - LD_ComAmt_INT.

   ASSIGN LD_AgtComFC   = LD_ComAmt_AGT
          LD_AgtComLC   = ROUND((LD_AgtComFC   * LD_PolCurRate), LI_RoundLC)
          LD_IntComFC   = LD_ComAmt_INT
          LD_IntComLC   = ROUND((LD_IntComFC   * LD_PolCurRate), LI_RoundLC)
          LD_TComAgt    = LD_TComAgt + LD_AgtComFC
          LD_TComInt    = LD_TComInt + LD_IntComFC
          LD_TotalCom   = LD_TotalCom + LD_Amt.
   /*
   IF LD_Discount <> 0 THEN 
       ASSIGN LD_Discount = (IF LD_Discount > 0
                                THEN MINIMUM(LD_Discount, LD_TotalCom)
                                ELSE MAXIMUM(LD_Discount, LD_TotalCom)).*/

   IF LD_AgtComFC <> 0 THEN DO:   /* Main Agent Record */
      CREATE T-COMFILE.
      /*
      ASSIGN LD_DiscShare        = - Round(LD_Discount * 
                                           (LD_AgtComRate / SUBFYL.Com_Rate), LI_RoundTo)
      */                                     
      ASSIGN LD_DiscShare = 0
             LI_COMSEQ = LI_COMSEQ + 1.
      ASSIGN T-COMFILE.Agt_Code    = SUBFYL.Agt_Code
             T-COMFILE.SrcAgt      = SUBFYL.Agt_Code
             T-COMFILE.COMSEQ      = LI_COMSEQ
             T-COMFILE.Cur_Code    = SUBFYL.Cur_Code
             T-COMFILE.RecType     = "0"      /* Commission */
             T-COMFILE.ComStatus   = LC_SIGN
             T-COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
             T-COMFILE.PolYear     = LI_PolYear1
             T-COMFILE.PolDuration = LI_Duration
             T-COMFILE.ComValue    = LI_ValueDate
             T-COMFILE.ComType     = "C"      /* Commission */
             T-COMFILE.FC_ComAmt   = LD_AgtComFC
             T-COMFILE.LC_ComAmt   = LD_AgtComLC
             T-COMFILE.FC_Discount = LD_DiscShare
             T-COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
             T-COMFILE.ComRate     = ROUND(LD_AgtComFC * 100 / SUBFYL.FC_Net,2)
             T-COMFILE.ComRate     = (IF T-COMFILE.ComRate = ? THEN 0.00 ELSE T-COMFILE.ComRate)
             T-COMFILE.IntRate     = LD_IntComRate
             T-COMFILE.OvrRate     = LD_OvrComRate
             T-COMFILE.AppliedRate = T-COMFILE.ComRate.
   END.
   
   IF LD_IntComFC <> 0 THEN DO:   /* Introductory Agent Record */
      CREATE T-COMFILE.      
      /*
      ASSIGN LD_DiscShare        = - Round(LD_Discount * 
                                           (LD_IntComRate / SUBFYL.Com_Rate), LI_RoundTo)
      */
      ASSIGN LD_DiscShare = 0
             LI_COMSEQ = LI_COMSEQ + 1.

      ASSIGN T-COMFILE.Agt_Code    = SUBFYL.IntrodAgt
             T-COMFILE.COMSEQ      = LI_COMSEQ
             T-COMFILE.Cur_Code    = SUBFYL.Cur_Code
             T-COMFILE.SrcAgt      = SUBFYL.Agt_Code
             T-COMFILE.RecType     = "1"      /* Introductory Com. */
             T-COMFILE.ComStatus   = LC_SIGN
             T-COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
             T-COMFILE.PolYear     = LI_PolYear1
             T-COMFILE.PolDuration = LI_Duration
             T-COMFILE.ComValue    = LI_ValueDate
             T-COMFILE.ComType     = "I"      /* Introd.Com. */
             T-COMFILE.FC_ComAmt   = LD_IntComFC
             T-COMFILE.LC_ComAmt   = LD_IntComLC
             T-COMFILE.FC_Discount = LD_DiscShare
             T-COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
             T-COMFILE.ComRate     = LD_AgtComRate
             T-COMFILE.IntRate     = LD_IntComRate
             T-COMFILE.OvrRate     = LD_OvrComRate
             T-COMFILE.AppliedRate = LD_IntComRate.
   END.
   IF POLCOM.Agt_Type = "M" AND LD_OvrComRate > 0 AND LI_AgtLevel > 1 THEN DO:          /* Distribute Override */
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
            ASSIGN LD_ComRate  = (LD_OvrRates[Li_Level] - LD_OvrRates[LI_AgtLevel])
                   LD_AgtComFC = ROUND(LD_Amt * LD_ComRate / 100, LI_RoundTo)
                   LD_AgtComLC = ROUND((LD_AgtComFC  * LD_PolCurRate), LI_RoundLC)
                   LD_TComOvr  = LD_TComOvr + LD_AgtComFC
                   LI_AgtLevel = LI_Level /*LI_AgtLevel - 1*/.

            IF LD_AgtComFC <> 0 THEN DO:
               CREATE T-COMFILE.
               /*
               ASSIGN LD_DiscShare        = - Round(LD_Discount * 
                                                    (LD_ComRate / SUBFYL.Com_Rate), LI_RoundTo)
               */                                     
               ASSIGN LD_DiscShare = 0
                      LI_COMSEQ = LI_COMSEQ + 1.
               ASSIGN T-COMFILE.Agt_Code    = LC_Agent
                      T-COMFILE.Cur_Code    = SUBFYL.Cur_Code
                      T-COMFILE.COMSEQ      = LI_COMSEQ
                      T-COMFILE.SrcAgt      = SUBFYL.Agt_Code
                      T-COMFILE.RecType     = "2"    /* Override Com.*/
                      T-COMFILE.ComStatus   = LC_SIGN
                      T-COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
                      T-COMFILE.PolYear     = LI_PolYear
                      T-COMFILE.PolDuration = LI_Duration
                      T-COMFILE.ComValue    = LI_ValueDate
                      T-COMFILE.ComType     = "O"      /* Overriding */
                      T-COMFILE.FC_ComAmt   = LD_AgtComFC
                      T-COMFILE.LC_ComAmt   = LD_AgtComLC
                      T-COMFILE.FC_Discount = LD_DiscShare
                      T-COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
                      T-COMFILE.ComRate     = LD_AgtComRate
                      T-COMFILE.IntRate     = LD_IntComRate
                      T-COMFILE.OvrRate     = LD_OvrComRate
                      T-COMFILE.AppliedRate = LD_ComRate.
            END.
         END.
      END.
   END.
END.
COMMIT-COM:
DO TRANSACTION ON ERROR  UNDO COMMIT-COM,  RETURN "ERROR"
               ON ENDKEY UNDO COMMIT-COM,  RETURN "ERROR"
               ON STOP   UNDO COMMIT-COM,  RETURN "ERROR"
               ON QUIT   UNDO COMMIT-COM,  RETURN "ERROR":

    ASSIGN LD_AgtComFC = 0.

    FOR EACH T-COMFILE NO-LOCK
        BREAK BY T-COMFILE.ComStatus
              BY T-COMFILE.AGT_CODE 
              BY T-COMFILE.RECTYPE :

        ASSIGN LD_AgtComFC = LD_AgtComFC + T-COMFILE.FC_ComAmt.

        IF LAST-OF(T-COMFILE.RECTYPE) THEN DO:
            ASSIGN LD_DiscShare  =  0.
            IF LD_Discount <> 0 AND T-COMFILE.AGT_CODE = SUBFYL.Agt_Code THEN DO:
                ASSIGN LD_DiscShare  = - (IF LD_Discount > 0
                                         THEN MINIMUM(LD_Discount, LD_TotalCom)
                                         ELSE MAXIMUM(LD_Discount, LD_TotalCom)).
            END.
            CREATE COMFILE.
            ASSIGN COMFILE.Agt_Code     = T-COMFILE.Agt_Code
                   COMFILE.SrcAgt       = T-COMFILE.SrcAgt
                   COMFILE.COMSEQ       = (IF LD_AgtComFC > 0 THEN 1 ELSE 2)
                   COMFILE.Cur_Code     = T-COMFILE.Cur_Code
                   COMFILE.RecType      = T-COMFILE.RecType      
                   COMFILE.ComStatus    = "U"
                   COMFILE.ComSerNo     = T-COMFILE.ComSerNo
                   COMFILE.PolYear      = T-COMFILE.PolYear
                   COMFILE.PolDuration  = T-COMFILE.PolDuration
                   COMFILE.ComValue     = T-COMFILE.ComValue
                   COMFILE.ComType      = T-COMFILE.ComType      
                   COMFILE.FC_ComAmt    = LD_AgtComFC
                   COMFILE.LC_ComAmt    = Round(COMFILE.FC_ComAmt * LD_PolCurRate, LI_RoundLC)
                   COMFILE.ComRate      = ROUND(COMFILE.FC_ComAmt * 100 / SUBFYL.FC_Net,2)
                   COMFILE.ComRate      = (IF COMFILE.ComRate = ? THEN 0.00 ELSE COMFILE.ComRate).
            IF COMFILE.ComRate < 0 OR COMFILE.ComRate > 99.99 THEN COMFILE.ComRate = 0.
            ASSIGN COMFILE.AppliedRate  = COMFILE.ComRate.

            ASSIGN COMFILE.ComRate = ROUND(LD_TComAgt * 100 / SUBFYL.FC_Net,2)
                   COMFILE.IntRate = ROUND(LD_TComInt * 100 / SUBFYL.FC_Net,2)
                   COMFILE.OvrRate = ROUND(LD_TComOvr * 100 / SUBFYL.FC_Net,2).

            IF  COMFILE.ComRate = ? THEN COMFILE.ComRate = 0.
            IF  COMFILE.IntRate = ? THEN COMFILE.IntRate = 0.
            IF  COMFILE.OvrRate = ? THEN COMFILE.OvrRate = 0.

            ASSIGN COMFILE.ComRate = MAX(COMFILE.ComRate,0)  
                   COMFILE.IntRate = MAX(COMFILE.IntRate,0)  
                   COMFILE.OvrRate = MAX(COMFILE.OvrRate,0).  


/*             ASSIGN COMFILE.IntRate      = T-COMFILE.IntRate */
/*                    COMFILE.OvrRate      = T-COMFILE.OvrRate */
                   
            ASSIGN COMFILE.FC_Discount  = LD_DiscShare 
                   COMFILE.LC_Discount  = Round(COMFILE.FC_Discount * LD_PolCurRate, LI_RoundLC).
            ASSIGN LD_AgtComFC = 0.
            IF LD_DiscShare <> 0 THEN ASSIGN LD_Discount = 0
                                             LD_DiscShare = 0.
        END.
        
    END.
END.

RETURN "".
  
/* eof insur\ALPCrSubCom.p */
