/*   File: insur\claims\PolLossR.p
  Purpose: Compute Policy Loss Ratio
*/

DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF INPUT  PARAMETER PL_Current     AS LOG  NO-UNDO.
DEF INPUT  PARAMETER PD_FromDate    AS DATE NO-UNDO.
DEF INPUT  PARAMETER PD_ToDate      AS DATE NO-UNDO.
DEF INPUT  PARAMETER PI_SusPeriod   AS INT  NO-UNDO.
DEF OUTPUT PARAMETER PD_Premiums    AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_ClaimsPaid  AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_OSClaimAmt  AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_LossRatio   AS DEC  NO-UNDO.

DEF VAR LI_PolicyYear               AS INT  NO-UNDO.
DEF VAR LI_PremYear                 AS INT  NO-UNDO.
DEF VAR LI_ClaimYear                AS INT  NO-UNDO.
DEF VAR LD_ClaimPaid                AS DEC  NO-UNDO.
DEF VAR LD_Ratio                    AS DEC  NO-UNDO.
DEF VAR LD_FromDate                 AS DATE NO-UNDO.
DEF VAR LD_ToDate                   AS DATE NO-UNDO.
DEF VAR LL_Certificate              AS LOG  NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.
FIND PRODUCT OF POLCOM NO-LOCK NO-ERROR.
ASSIGN LI_PolicyYear = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2))
       PD_Premiums   = 0
       PD_ClaimsPaid = 0
       PD_OSClaimAmt = 0
       LD_FromDate   = PD_FromDate
       LD_ToDate     = PD_ToDate
       LL_Certificate =  (PRODUCT.Category = "M" AND
                          PRODUCT.Open_Cover AND
                          POLCOM.Policy_Seq > 0).

CLM-LOOP:
FOR EACH CLAIMS WHERE CLAIMS.Product = POLCOM.Product
                  AND CLAIMS.Policy_No = POLCOM.Policy_No NO-LOCK,
    EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK:
    ASSIGN LI_ClaimYear = INTEGER(SUBSTR(STRING(B-POLCOM.Policy_Seq,"9999"),1,2)).

    IF LL_Certificate AND 
       CLAIMS.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT CLM-LOOP.

    IF PL_Current THEN DO:
       IF yes OR POLCOM.OldSystem THEN DO:
          IF CLAIMS.DateOccured < POLCOM.Inception OR
             (POLCOM.Expiry <> ? AND
              CLAIMS.DateOccured >= POLCOM.Expiry) THEN NEXT CLM-LOOP.
       END.
       ELSE DO:
          IF LI_ClaimYear <> LI_PolicyYear THEN NEXT CLM-LOOP.
       END.
    END.
    IF PD_FromDate <> ? THEN DO:
       IF CLAIMS.DateOccured < LD_FromDate OR
          CLAIMS.DateOccured > LD_ToDate THEN NEXT CLM-LOOP.
    END.
    
    ASSIGN LD_ClaimPaid  = (CLAIMS.ClaimPaid [1] - CLAIMS.RecoveryAmt [1]) +
                           (CLAIMS.XFeesPaid [1] + CLAIMS.LFeesPaid [1])
           PD_ClaimsPaid = PD_ClaimsPaid + LD_ClaimPaid
           PD_OSClaimAmt = PD_OSClaimAmt +
                           (CLAIMS.ClaimEval [1] + CLAIMS.FeesEval [1]  -
                           (CLAIMS.ClaimPaid [1] +
                            CLAIMS.XFeesPaid [1] + CLAIMS.LFeesPaid [1])).
END.
SUB-LOOP:
FOR EACH SUBFYL WHERE SUBFYL.Product   = POLCOM.Product
                  AND SUBFYL.Policy_No = POLCOM.Policy_No 
                  AND SUBFYL.FC_Net   <> 0 NO-LOCK,
    EACH CURRENCY OF SUBFYL NO-LOCK,
    EACH B-POLCOM OF SUBFYL NO-LOCK:
    ASSIGN LI_PremYear = INTEGER(SUBSTR(STRING(B-POLCOM.Policy_Seq,"9999"),1,2)).
    IF LL_Certificate AND 
       SUBFYL.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT SUB-LOOP.

    IF PL_Current THEN DO:
       IF yes or POLCOM.OldSystem THEN DO:
          IF SUBFYL.Inception < POLCOM.Inception OR
             (POLCOM.Expiry <> ? AND
              SUBFYL.Inception >= POLCOM.Expiry) THEN NEXT SUB-LOOP.
       END.
       ELSE DO:
          IF LI_PremYear <> LI_PolicyYear THEN NEXT SUB-LOOP.
       END.
       
       ASSIGN LD_FromDate = POLCOM.Inception
              LD_ToDate   = MINIMUM(POLCOM.Expiry, TODAY).
       IF SUBFYL.Expiry = ? OR 
          PRODUCT.Category = "M" OR
          SUBFYL.Expiry <= TODAY THEN LD_Ratio = 1.
       ELSE DO:
          LD_Ratio = (TODAY - SUBFYL.Inception) / 
                     (SUBFYL.Expiry - SUBFYL.Inception).
       END.
       ASSIGN PD_Premiums = PD_Premiums + ROUND(SUBFYL.FC_Net * LD_Ratio, CURRENCY.Nbr_Dec).
       IF PI_SusPeriod > 0 AND
          TODAY < POLCOM.Expiry THEN DO:
          ASSIGN PD_Premiums = ROUND(PD_Premiums * 
                    (1 - (PI_SusPeriod / (TODAY - POLCOM.Inception))), CURRENCY.Nbr_Dec).
       END.
    END.
    ELSE DO:
       IF SUBFYL.Inception >= PD_ToDate OR
          SUBFYL.Expiry <= PD_FromDate THEN NEXT SUB-LOOP.
       /* 
         Premium Period:         +---------------+
         L/Ratio Period +------+                                 Ratio = 0
                                                   +--------+    Ratio = 0
                        +--------=================----------+    Ratio = 1
                        +--------========+                       Ratio = Compute
                                         +========----------+    Ratio = Compute
                                    +========+                   Ratio = Compute
       */
       IF PRODUCT.Category = "M" OR
          (SUBFYL.Inception >= PD_FromDate AND
           SUBFYL.Expiry <= PD_ToDate) THEN LD_Ratio = 1.
       ELSE DO:
          LD_Ratio = (MINIMUM(PD_ToDate,SUBFYL.Expiry) -
                      MAXIMUM(PD_FromDate,SUBFYL.Inception)) / 
                     (SUBFYL.Expiry - SUBFYL.Inception).
       END.
       ASSIGN PD_Premiums = PD_Premiums + ROUND(SUBFYL.FC_Net * LD_Ratio, CURRENCY.Nbr_Dec).
       IF PI_SusPeriod > 0 AND
          TODAY < POLCOM.Expiry THEN DO:
          ASSIGN PD_Premiums = ROUND(PD_Premiums * 
                    (1 - (PI_SusPeriod / (TODAY - POLCOM.Inception))), CURRENCY.Nbr_Dec).
       END.
    END.
END.

IF PD_Premiums > 0 THEN
   ASSIGN PD_LossRatio = ROUND((PD_ClaimsPaid + PD_OSClaimAmt) * 100 / PD_Premiums, 2).

RETURN "".

/* eof insur\claims\PolLossR.p */
