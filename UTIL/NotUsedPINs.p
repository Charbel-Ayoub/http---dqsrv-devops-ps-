DEF STREAM R-STREAM.
DEF VAR iNbr AS INT NO-UNDO.
DEF VAR iNotUsed AS INT NO-UNDO.
DEF VAR dPct AS DEC NO-UNDO.
DEF VAR cPIN AS CHAR NO-UNDO.
DEF VAR iPIN AS INT NO-UNDO.
DEF VAR cYear AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.
DEF VAR j AS INT NO-UNDO.
DEF VAR iFundBalYear AS INT NO-UNDO.
DEF VAR cToken AS CHAR NO-UNDO.
DEF VAR cReturn AS CHAR NO-UNDO.

FIND FIRST FUNDBAL NO-LOCK NO-ERROR.
IF NOT AVAILABLE FUNDBAL THEN iFundBalYear = YEAR(TODAY).
                         ELSE iFundBalYear = INTEGER(FUNDBAL.Fiscal_Year).

OUTPUT STREAM R-STREAM TO "c:\ims\NotUsedPINS.txt".
EXPORT STREAM R-STREAM DELIMITER ","
        "PIN" "Gnd" "Title" "FirstName" "Father" "Family" "Maiden"
              "DD" "MM" "YYYY" "ID-T" "ID-Card" "Nationality" "Prof" "Mobile".

FOR EACH PERSONS WHERE PERSONS.PIN > 0 NO-LOCK:

    IF (iNbr MODULO 5000) = 0 THEN DO:
        dPct = DECIMAL(iNotUsed) * 100 / DECIMAL(iNbr).
        DISPLAY iNbr     COLUMN-LABEL "#Read" FORMAT ">,>>>,>>9"
                iNotUsed COLUMN-LABEL "#Not Used" FORMAT ">,>>>,>>9"
                dPct     COLUMN-LABEL "% !Used" FORMAT ">>9.99 %"
                PERSONS.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9"
            WITH FRAME NU-FRAME DOWN STREAM-IO WIDTH 80.
    END.
    ASSIGN iNbr = iNbr + 1
           iPIN = PERSONS.PIN
           cPIN = TRIM(STRING(iPIN,">>>>>>>>>9")).
    
    {util\CanFind.i ACCOUNTS PIN}
    {util\CanFind.i CRCARDS  PIN}
    {util\CanFind.i INSURED PIN}
    {util\CanFind.i CLAIMS PIN}
    {util\CanFind.i POLCOM PIN}
    {util\CanFind.i GRPMBR PIN}
    {util\CanFind.i MSMADEP PIN}
    {util\CanFind.i AGENTS PIN}
    {util\CanFind.i ALPINSCVR PIN}
    {util\CanFind.i COLLECTOR PIN}
    {util\CanFind.i DOCTORS PIN}
    {util\CanFind.i UNPAID PIN}
    {util\CanFind.i HOSPITAL PIN}
    {util\CanFind.i EMPLOYEE PIN}
    {util\CanFind.i EXPERT PIN}
    {util\CanFind.i INSURCO PIN}
    {util\CanFind.i FACESS PIN}
    {util\CanFind.i FUNDS FundSrcPIN}
    {util\CanFind.i BANKS PIN}
    {util\CanFind.i GROUPS PIN}
    {util\CanFind.i PERFORID PIN}
    {util\CanFind.i PERFORID SourcePIN}
    {util\CanFind.i TPAREF PIN}
    RUN OtherTables.
    IF RETURN-VALUE <> "" THEN NEXT.

    ASSIGN iNotUsed = iNotUsed + 1.
    EXPORT STREAM R-STREAM DELIMITER ","
        PERSONS.PIN
        PERSONS.Gender
        PERSONS.Per_Title
        PERSONS.FirstName
        PERSONS.Father
        PERSONS.Family
        PERSONS.Maiden
        PERSONS.DOB_Day 
        PERSONS.DOB_Month 
        PERSONS.DOB_Year 
        PERSONS.ID_Type 
        PERSONS.ID_Card 
        PERSONS.Nationality 
        PERSONS.Prof_Code
        PERSONS.Mobile.
END.
OUTPUT STREAM R-STREAM CLOSE.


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
