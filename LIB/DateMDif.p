/* =======================================================================
      FILE: lib\DateMDif.p
   PURPOSE: Returns Months Difference between 2 dates
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER Date1     AS DATE    NO-UNDO.
DEF INPUT  PARAMETER Date2     AS DATE    NO-UNDO.
DEF OUTPUT PARAMETER NbrMonths AS INTEGER NO-UNDO.

DEF VAR LD_Date     AS DATE               NO-UNDO.
DEF VAR LD_UpTo     AS DATE               NO-UNDO.
DEF VAR LI_DayDif   AS INT                NO-UNDO.

IF Date1 > Date2 THEN DO:
   MESSAGE "INVALID PARAMETERS PASSED".
   RETURN "ERROR".
END.
IF Date1 = Date2 THEN DO:
   ASSIGN NbrMonths = 0.
   RETURN "".
END.
ASSIGN NbrMonths = 0
       LD_Date   = DATE(Month(Date1), 1, Year(Date1))
       LD_UpTo   = DATE(Month(Date2), 1, Year(Date2)).
DO WHILE LD_Date < LD_UpTo.
   RUN lib\AddMth.p (INPUT-OUTPUT LD_Date, 1).
   ASSIGN NbrMonths = NbrMonths + 1.
END.
ASSIGN LI_DayDif = Day(Date1)
       LD_UpTo   = DATE(Month(Date2), LI_DayDif, Year(Date2)) NO-ERROR.
REPEAT WHILE ERROR-STATUS:ERROR:
   ASSIGN LI_DayDif = LI_DayDif - 1
          LD_UpTo   = DATE(Month(Date2), LI_DayDif, Year(Date2)) NO-ERROR.
END.
LI_DayDif = LD_UpTo - Date2.
IF ABSOLUTE(LI_DayDif) > 14 THEN
   ASSIGN NbrMonths = NbrMonths + (IF LI_DayDif < 0 THEN 1 ELSE -1).
RETURN "".

/* eof lib\DateMDif.p */
