/*    File: RedFract.p
   Purpose: Get a Numerator and a Denominator and it 
            Returns the Reduced Fraction
     Usage: RUN lib\RedFract.p (Numerator, Denominator, output cFraction).
*/

DEF INPUT  PARAMETER iNum   AS INT   NO-UNDO.
DEF INPUT  PARAMETER iDenom AS INT   NO-UNDO.
DEF OUTPUT PARAMETER cFract AS CHAR  NO-UNDO.
DEF VAR iFactor             AS INT   NO-UNDO.

IF (iDenom MODULO iNum) = 0 THEN DO:
   ASSIGN iDenom = iDenom / iNum
          iNum = 1.
END.
ELSE DO:
   ASSIGN iFactor = INTEGER(iNum / 2).
   DO WHILE iFactor <> 1:
      IF (iNum   MODULO iFactor) = 0 AND 
         (iDenom MODULO iFactor) = 0 THEN
         ASSIGN iNum    = iNum   / iFactor
                iDenom  = iDenom / iFactor
                iFactor = INTEGER(iNum / 2).
      ELSE
         ASSIGN iFactor = iFactor - 1.
   END.
END.
ASSIGN cFract = TRIM(STRING(iNum)) + "/" + TRIM(STRING(iDenom)).

/* eof lib\RedFract.p */
