/*  File: insur\claims\CaseClaims.p 
 Purpose: Get Total Claims of a given PIN 
          with or Without a Policy No
          for the Given Policy Period OR LIFETIME.
*/
DEF INPUT  PARAMETER iPIN LIKE PERSONS.PIN NO-UNDO.
DEF INPUT  PARAMETER cJournal LIKE CLAIMS.Sub_Journal NO-UNDO.
DEF INPUT  PARAMETER cProduct LIKE PRODUCT.Product NO-UNDO.
DEF INPUT  PARAMETER iPolicy  LIKE POLCOM.Policy_No NO-UNDO.
DEF INPUT  PARAMETER cActCode LIKE MEDACTS.ActCode NO-UNDO.
DEF INPUT  PARAMETER iPeriod AS INT NO-UNDO. /* 0 = Lifetime, 1 = PolicyYear */

DEF VAR cMedAct AS CHAR NO-UNDO.
DEF VAR cReason AS CHAR NO-UNDO.
DEF VAR cProcessed AS CHAR NO-UNDO.
DEF VAR cActsList AS CHAR NO-UNDO.

DEF VAR i AS INT NO-UNDO.
DEF VAR nEntries AS INT NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.

DEF VAR dTotalLC LIKE CLAIMS.ClaimedAmt.
DEF VAR dTotalCC LIKE CLAIMS.ClaimedAmt.

DEF SHARED TEMP-TABLE T-CASECLM NO-UNDO
    FIELD CaseCode LIKE MEDCASE.CaseCode
    FIELD NbrClaims AS INT
    FIELD TotalLC LIKE CLAIMS.ClaimedAmt
    FIELD TotalCC LIKE CLAIMS.ClaimedAmt
    INDEX T-CASECLM IS UNIQUE CaseCode.
FIND MEDACTS WHERE MEDACTS.ActType = "1"
               AND MEDACTS.ActCode = cActCode NO-LOCK NO-ERROR.
IF NOT AVAILABLE MEDACTS THEN DO:
   FIND MEDACTS WHERE MEDACTS.ActType = "0"
                  AND MEDACTS.ActCode = cActCode NO-LOCK NO-ERROR.
   IF NOT AVAILABLE MEDACTS THEN RETURN "NO-MEDACT".
   cMedAct = "0:" + cActCode.
END.
ELSE DO:
   cMedAct = "1:" + cActCode.
END.
cProcessed = "".
FOR EACH MEDCASE WHERE MEDCASE.CaseWordIndex CONTAINS cMedAct NO-LOCK:
    CREATE T-CASECLM.
    ASSIGN T-CASECLM.CaseCode = MEDCASE.CaseCode
           T-CASECLM.NbrClaims = 0
           T-CASECLM.TotalLC = 0
           T-CASECLM.TotalCC = 0
           cActsList = MEDCASE.CaseMedActs
           nEntries  = NUM-ENTRIES(cActsList)
           iNbr = 0 dTotalLC = 0  dTotalCC = 0.
    DO i = 1 TO nEntries:
       cReason = ENTRY(2, ENTRY(i, cActsList), ":").
       IF LOOKUP(cReason, cProcessed) > 0 THEN NEXT.  /* Already Extracted */
       FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS "DC$" + cReason
                         AND CLAIMS.PIN = iPIN 
                         AND CLAIMS.Sub_Journal = cJournal 
                         AND CLAIMS.ClaimEval[1] <> 0 NO-LOCK:
           /* IF SUBSTR(ENTRY(3, CLAIMS.MedIndex, " "),4) <> cReason THEN NEXT. */
           IF cProduct <> "" THEN DO:
              IF CLAIMS.Product <> cProduct OR
                 CLAIMS.Policy_No <> iPolicy THEN NEXT.
              IF iPeriod = 1 THEN DO:
                 FIND POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE POLCOM THEN NEXT.
                 IF CLAIMS.DateOccured < POLCOM.Inception OR
                    CLAIMS.DateOccured > POLCOM.Expiry THEN NEXT.
              END.
           END.
           ASSIGN iNbr = iNbr + 1
                  dTotalLC = dTotalLC + CLAIMS.ClaimEval[2] - CLAIMS.RecoveryAmt[2]
                  dTotalCC = dTotalCC + CLAIMS.ClaimEval[3] - CLAIMS.RecoveryAmt[3].
           cProcessed = cProcessed + "," + cReason.
       END. /* FOR EACH CLAIMS... */
    END. /* DO i= */
    ASSIGN T-CASECLM.NbrClaims = iNbr
           T-CASECLM.TotalLC = dTotalLC
           T-CASECLM.TotalCC = dTotalCC.
END.
