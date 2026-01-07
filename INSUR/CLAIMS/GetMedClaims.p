/*   File: insur\claims\GetMedClaims.p
  Purpose: Get Medical Claims of a Given Insured 
            or those of a Given Policy.

                              I M P O R T A N T
                              
     Note: When lCurrent is TRUE then CLAIMS Declared/Occured 
            outside the Given Date Span will be disregarded but
            the Selected Claims Status (Evaluation, Paid, O/S and Recovered)
            reflects their Updated Figures at the time the Process is RUN.
*/

DEF INPUT  PARAMETER cProduct       AS CHAR NO-UNDO.
DEF INPUT  PARAMETER iPolicyNo      AS INT  NO-UNDO.
DEF INPUT  PARAMETER iPolSerNo      AS INT  NO-UNDO.
DEF INPUT  PARAMETER iInsured       AS INT  NO-UNDO.
DEF INPUT  PARAMETER lCurrent       AS LOG  NO-UNDO.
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

DEF SHARED STREAM C-STREAM.

DEF TEMP-TABLE T-CLAIMS NO-UNDO
    FIELD Cover AS CHAR
    FIELD NbrClaims AS INT
    FIELD TotClaims AS DEC
    FIELD TotPaid   AS DEC
    FIELD OSClaims  AS DEC
    INDEX T-CLAIMS IS UNIQUE PRIMARY Cover.

IF iInsured > 0 THEN DO:
   CLM-LOOP:
   FOR EACH CLAIMS WHERE CLAIMS.PIN = iInsured 
                     AND CLAIMS.Product = cProduct
                     AND CLAIMS.Policy_No = iPolicyNo 
                     AND CLAIMS.Pol_SerNo = iPolSerNo
                     USE-INDEX CLMBYPIN NO-LOCK:
       IF lCurrent THEN DO:
          dDate = (IF CLAIMS.DateOccured = ? THEN CLAIMS.DateDeclared ELSE CLAIMS.DateOccured).
          IF dDate < dFromDate OR
             dDate >= dToDate THEN NEXT CLM-LOOP.
       END.
       RUN GetClaimRI.
   END.
END.
ELSE DO:
   POLICY-LOOP:
   FOR EACH CLAIMS WHERE CLAIMS.Product = cProduct
                     AND CLAIMS.Policy_No = iPolicyNo 
                     AND CLAIMS.Pol_SerNo = iPolSerNo
                     USE-INDEX CLMBYPOL NO-LOCK:
       IF lCurrent THEN DO:
          dDate = (IF CLAIMS.DateOccured = ? THEN CLAIMS.DateDeclared ELSE CLAIMS.DateOccured).
          IF dDate < dFromDate OR
             dDate > dToDate THEN NEXT POLICY-LOOP.
       END.
       RUN GetClaimRI.
   END.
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
DEF VAR iTCPos AS INT NO-UNDO.
DEF VAR cTPARef AS CHAR NO-UNDO.
DEF VAR cName AS CHAR NO-UNDO.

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
        ASSIGN cTPARef = ""
               iTCPos = INDEX(CLAIMS.MedIndex, "TC$")
               cName = "".
        IF iTCPos > 0 THEN DO:
           cTPARef = ENTRY(1, SUBSTR(CLAIMS.MedIndex, iTCPos + 3), " ").
        END.
        FIND PERSONS WHERE PERSONS.PIN = CLAIMS.PIN NO-LOCK NO-ERROR.
        IF AVAILABLE PERSONS THEN DO:
           cName = {incl\FullName.i}.
           cName = REPLACE(cName, ",", " ").
        END.
        EXPORT STREAM C-STREAM
               
CLAIMS.ClaimSerNo
               cTPARef
               STRING(CLAIMS.ClaimYear,"9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo))
               TRIM(CLAIMS.Product) + "/" + TRIM(STRING(CLAIMS.Policy_No))
               CLAIMS.Pol_SerNo 
               CLAIMS.PIN 
               cName
               (IF CLAIMS.DateDeclared = ? THEN "" ELSE STRING(CLAIMS.DateDeclared, "99/99/9999"))
               (IF CLAIMS.DateOccured = ?  THEN "" ELSE STRING(CLAIMS.DateOccured, "99/99/9999"))
               CLAIMS.Cur_Code
               CLAIMRI.CoverClass
               dClaimPaid
               dOSClaimAmt
               (dClaimPaid + dOSClaimAmt)
               .
    END.
END.
RETURN "".
END PROCEDURE.

/* eof insur\claims\GetMedClaims.p */
