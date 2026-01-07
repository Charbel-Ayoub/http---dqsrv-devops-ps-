DEF INPUT PARAMETER iPIN AS INT NO-UNDO.
DEF INPUT PARAMETER pcGender AS CHAR NO-UNDO.

DEF VAR cPIN AS CHAR NO-UNDO.
DEF VAR cYear AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR iFundBalYear AS INT NO-UNDO.
DEF VAR cToken AS CHAR NO-UNDO.
DEF VAR cReturn AS CHAR NO-UNDO.

FIND FIRST FUNDBAL NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDBAL THEN iFundBalYear = YEAR(TODAY).
                         ELSE iFundBalYear = INTEGER(FUNDBAL.Fiscal_Year).

ASSIGN cPIN = TRIM(STRING(iPIN,"->>>>>>>>>9"))
       cReturn = "Yes".
DO j = 1 TO 1.
    {util\CanFind.i POLCOM PIN}
    {util\CanFind.i INSURED PIN}
    {util\CanFind.i GRPMBR PIN}
    {util\CanFind.i MSMADEP PIN}
    {util\CanFind.i AGENTS PIN}
    {util\CanFind.i ACCOUNTS PIN}
    {util\CanFind.i INSURCO PIN}
    {util\CanFind.i UNPAID PIN}
    {util\CanFind.i BANKS PIN}
    {util\CanFind.i BLACKLST PIN}
    {util\CanFind.i CCARDSP PIN}
    {util\CanFind.i CRCARDS PIN}
    {util\CanFind.i CLAIMS PIN}
    {util\CanFind.i ALPINSCVR PIN}
    {util\CanFind.i COLLECTOR PIN}
    {util\CanFind.i DOCTORS PIN}
    {util\CanFind.i HOSPITAL PIN}
    {util\CanFind.i EMPLOYEE PIN}
    {util\CanFind.i EXPERT PIN}
    {util\CanFind.i FACESS PIN}
    {util\CanFind.i FUNDS FundSrcPIN}
    {util\CanFind.i GROUPS PIN}
    /*
    {util\CanFind.i PERFORID PIN}
    */
    {util\CanFind.i PERFORID SourcePIN}
    {util\CanFind.i TPAREF PIN}
    RUN OtherTables.
    IF RETURN-VALUE <> "" THEN NEXT.
    IF pcGender <> "J" THEN DO:
        FOR EACH RELATIONS WHERE RELATIONS.PIN = iPIN
                             AND RELATIONS.Relation = "J" NO-LOCK,
            EACH PERSONS WHERE PERSONS.PIN = RELATIONS.TO_PIN NO-LOCK:
            RUN util\IsPINUsed.p (RELATIONS.TO_PIN, PERSONS.Gender).
            IF RETURN-VALUE = "Yes" THEN DO:
               RETURN "Yes".
            END.
        END.
    END.
    cReturn = "NO".
END.
RETURN cReturn.

PROCEDURE OtherTables:
DO:
   IF CAN-FIND(FIRST INVOICES WHERE INVOICES.InvType = "P"
                                AND INVOICES.PIN = iPIN NO-LOCK) THEN RETURN "ERROR".
   IF CAN-FIND(FIRST INVOICES WHERE INVOICES.InvType = "R"
                                AND INVOICES.PIN = iPIN NO-LOCK) THEN RETURN "ERROR".

   DO i = iFundBalYear TO YEAR(TODAY):
      cYear = STRING(i, "9999").
      IF CAN-FIND (FIRST FUNDBAL WHERE FUNDBAL.Fiscal_Year = cYear
                                   AND FUNDBAL.PIN = iPIN NO-LOCK) THEN RETURN "ERROR".
   END.
   
   cToken = "HC$" + cPIN.
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       RETURN "ERROR".
   END.

   cToken = "DR$" + cPIN.
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       RETURN "ERROR".
   END.
   cToken = "CP$" + cPIN.
   FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS cToken NO-LOCK:
       RETURN "ERROR".
   END.
END.
RETURN "".
END PROCEDURE.
