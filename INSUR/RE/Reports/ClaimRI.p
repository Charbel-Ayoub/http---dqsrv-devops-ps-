DEF VAR LI_Nbr       AS INT  NO-UNDO.
DEF VAR LI_NoRI      AS INT  NO-UNDO.
DEF VAR LL_wDet      AS LOG  NO-UNDO.
DEF VAR LI_wDet      AS INT  NO-UNDO.
DEF VAR LI_NoPol     AS INT  NO-UNDO.
DEF VAR LL_NoPol     AS LOG  NO-UNDO.

DEF TEMP-TABLE T-CLAIMRI NO-UNDO LIKE CLAIMRI.

OUTPUT TO "C:\IMS\AROPE\CLAIMRI.Prn" PAGED PAGE-SIZE 88.
FOR EACH PRODUCT NO-LOCK,
    EACH PRODRI  WHERE PRODRI.Product = PRODUCT.Product 
                      AND PRODRI.OrderNo = 1 NO-LOCK:
    ASSIGN LI_Nbr  = 0
           LI_NoRI = 0
           LI_wDet = 0.
    FOR EACH CLAIMS  WHERE CLAIMS.Product = PRODUCT.Product 
                       AND CLAIMS.ClaimStatus < "3" USE-INDEX CLMBYPOL NO-LOCK:
        
       FIND POLCOM  WHERE POLCOM.Pol_SerNo  = CLAIMS.Pol_SerNo NO-LOCK NO-ERROR.
       IF NOT CAN-FIND(FIRST CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                                 AND CLAIMRI.RecType    = "2" NO-LOCK) THEN DO:
          FIND FIRST CESSION WHERE CESSION.Product   = CLAIMS.Product
                               AND CESSION.Policy_No = CLAIMS.Policy_No
                               AND CESSION.Pol_SerNo = CLAIMS.Pol_SerNo
                               AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100)
                                NO-LOCK NO-ERROR.
          ASSIGN LI_Nbr  = LI_Nbr + 1
                 LL_NoPol = NOT AVAILABLE POLCOM
                 LI_NoPol = LI_NoPol + (IF LL_NoPol THEN 1 ELSE 0)
                 LI_NoRI = LI_NoRI + (IF AVAILABLE CESSION THEN 0 ELSE 1)
                 LL_wDet = CAN-FIND(FIRST CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                                                    AND CLAIMRI.RecType    = "1" NO-LOCK)
                 LI_wDet = LI_wDet + (IF LL_wDet THEN 1 ELSE 0).
          DISPLAY CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear,"9999") +
                  "/" + TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>9"))
                                     COLUMN-LABEL "Claim No." FORMAT "X(17)"
                  CLAIMS.Product + "/" + 
                  TRIM(STRING(CLAIMS.Policy_No,">>>>>>>9")) 
                                     COLUMN-LABEL "Policy No" FORMAT "X(12)"
                  PRODRI.Class_Code  COLUMN-LABEL "CLS"       FORMAT "X(3)"
                  CESSION.Path_Seq   COLUMN-LABEL "Seq"       FORMAT "999"
                                     WHEN AVAILABLE CESSION
                  CLAIMS.ClaimStatus COLUMN-LABEL "S"         FORMAT "X"
                  LL_wDet            COLUMN-LABEL "w/Det"     FORMAT "/no"
                  LL_NoPol           COLUMN-LABEL "w/Pol"     FORMAT "yes/"
             WITH FRAME XXX DOWN STREAM-IO NO-BOX WIDTH 330.
          FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                             AND CLAIMRI.RecType    = "1" NO-LOCK:
              IF AVAILABLE CESSION THEN DO:
                 CREATE T-CLAIMRI.
                 BUFFER-COPY   CLAIMRI
                          TO T-CLAIMRI
                      ASSIGN T-CLAIMRI.CoverClass = CESSION.Class_Code
                             T-CLAIMRI.Path_Seq   = CESSION.Path_Seq
                             T-CLAIMRI.RecType = "2".
              END.
              DISPLAY CLAIMRI.CoverClass AT 55 COLUMN-LABEL "Cover"
                      CLAIMRI.SumInsured 
                      CLAIMRI.ClaimedAmt 
                      CLAIMRI.Deductible 
                      CLAIMRI.ClaimEval 
                      CLAIMRI.FeesEval 
                      CLAIMRI.RecovEval
                      CLAIMRI.ClaimPaid 
                      CLAIMRI.FeesPaid 
                      CLAIMRI.Recovered
                 WITH FRAME XXX DOWN NO-BOX WIDTH 330.
              PAUSE 0.
          END.
          PAUSE 0.
       END.
   END.
   IF LI_Nbr > 0 THEN DO:
      DISPLAY "" SKIP
              " Product:" PRODUCT.Product "-" 
                TRIM(STRING(LI_Nbr,">>>,>>9")) + " Printed, " +
                TRIM(STRING(LI_NoPol,">>>,>>9")) + " w/o Policy, " +
                TRIM(STRING((LI_Nbr - LI_NoRI),">>>,>>9")) + " w/ RI, " +
                TRIM(STRING(LI_NoRI,">>>,>>9")) + " w/o R/I, " +
                TRIM(STRING(LI_wDet,">>>,>>9")) + " w/Detail." FORMAT "X(120)"
                SKIP(1)
         WITH FRAME SSS NO-BOX NO-LABELS WIDTH 330.
      PAGE.
   END.
END.
OUTPUT CLOSE.
OUTPUT TO "C:\IMS\AROPE\CLAIMRI.D".
FOR EACH T-CLAIMRI NO-LOCK:
    EXPORT T-CLAIMRI.
END.
OUTPUT CLOSE.

        
