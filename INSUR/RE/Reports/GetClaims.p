/*   File: insur\re\GetClaims.p
  Purpose: Get Policy Claims
*/

DEF INPUT  PARAMETER cProduct       AS CHAR NO-UNDO.
DEF INPUT  PARAMETER iPolicyNo      AS INT  NO-UNDO.
DEF INPUT  PARAMETER dFromDate      AS DATE NO-UNDO.
DEF INPUT  PARAMETER dToDate        AS DATE NO-UNDO.
DEF OUTPUT PARAMETER cResults       AS CHAR NO-UNDO.

DEF VAR LD_FromDate                 AS DATE NO-UNDO.
DEF VAR LD_ToDate                   AS DATE NO-UNDO.
DEF VAR dDate                       AS DATE NO-UNDO.

DEF VAR dClaimPaid                  AS DEC  NO-UNDO.
DEF VAR dOSClaimAmt                 AS DEC  NO-UNDO.
DEF VAR cCovers  AS CHAR NO-UNDO.
DEF VAR cNbrs    AS CHAR NO-UNDO.
DEF VAR cClaims  AS CHAR NO-UNDO.
DEF VAR cPaidClaims AS CHAR NO-UNDO.
DEF VAR cOSClaims AS CHAR NO-UNDO.

DEF TEMP-TABLE T-CLAIMS NO-UNDO
    FIELD Cover AS CHAR
    FIELD NbrClaims AS INT
    FIELD TotClaims AS DEC
    FIELD TotPaid   AS DEC
    FIELD OSClaims  AS DEC
    INDEX T-CLAIMS IS UNIQUE PRIMARY Cover.
FOR EACH CLAIMS WHERE CLAIMS.Product = cProduct
                  AND CLAIMS.Policy_No = iPolicyNo 
                  USE-INDEX CLMBYPOL NO-LOCK:
    dDate = (IF CLAIMS.DateOccured = ? THEN CLAIMS.DateDeclared ELSE CLAIMS.DateOccured).
    IF dDate < dFromDate OR
       dDate >= dToDate THEN NEXT.
    RUN GetClaimRI.
END.
FOR EACH T-CLAIMS NO-LOCK:
    ASSIGN cCovers = cCovers + "," + T-CLAIMS.Cover
           cNbrs   = cNbrs   + "," + TRIM(STRING(T-CLAIMS.NbrClaims))
           cClaims = cClaims + "," + TRIM(STRING(T-CLAIMS.TotClaims))
           cPaidClaims = cPaidClaims + "," + TRIM(STRING(T-CLAIMS.TotPaid))
           cOSClaims = cOSClaims + "," + TRIM(STRING(T-CLAIMS.OSClaims)).
END.
IF cCovers <> "" THEN DO:
   ASSIGN cResults = SUBSTR(cCovers, 2) + "|" +
                     SUBSTR(cNbrs,   2) + "|" +
                     SUBSTR(cClaims, 2) + "|" +
                     SUBSTR(cPaidClaims, 2) + "|" +
                     SUBSTR(cOSClaims, 2)
                     .
END.
RETURN "".

PROCEDURE GetClaimRI :
DO:
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo
                      AND CLAIMRI.RecType = "1" 
                      AND CLAIMRI.ClaimEval <> 0 NO-LOCK:
       ASSIGN dClaimPaid  = (CLAIMRI.ClaimPaid - CLAIMRI.Recovered) + CLAIMRI.FeesPaid
              dOSClaimAmt = CLAIMRI.ClaimEval + CLAIMRI.FeesEval - dClaimPaid.
       FIND T-CLAIMS WHERE T-CLAIMS.Cover = CLAIMRI.CoverClass NO-ERROR.
       IF NOT AVAILABLE T-CLAIMS THEN DO:
          CREATE T-CLAIMS.
          ASSIGN T-CLAIMS.Cover = CLAIMRI.CoverClass.
       END.
       ASSIGN T-CLAIMS.NbrClaims = T-CLAIMS.NbrClaims + 1
              T-CLAIMS.TotPaid   = T-CLAIMS.TotPaid + dClaimPaid
              T-CLAIMS.OSClaims  = T-CLAIMS.OSClaims + dOSClaimAmt
              T-CLAIMS.TotClaims = T-CLAIMS.TotClaims + dClaimPaid + dOSClaimAmt
              .
   END.
END.
RETURN "".
END PROCEDURE.

/* eof insur\re\GetClaims.p */
