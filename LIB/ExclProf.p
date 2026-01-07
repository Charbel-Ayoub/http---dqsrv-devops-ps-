/* =======================================================================
      FILE: lib\ExclProf.p
   PURPOSE: Check if Profession is Excluded under a Product
==========================================================================*/

DEF INPUT  PARAMETER cProduct AS CHAR NO-UNDO.
DEF INPUT  PARAMETER iProfCode AS INT NO-UNDO.
DEF OUTPUT PARAMETER lExcluded AS LOG NO-UNDO.

lExcluded = no.
FIND CODES WHERE CODES.Tbl_Name = "_BAS-PRODXPROF"
             AND CODES.Code = cProduct NO-LOCK NO-ERROR.
IF AVAILABLE CODES THEN DO:
   lExcluded = (LOOKUP(TRIM(STRING(iProfCode)), CODES.Eng_Full) > 0).
END.
RETURN "".

