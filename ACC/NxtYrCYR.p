/*   File: acc\NxtYrCYR.p
  Purpose: Create Next Year C/Y Rates
*/
DEF INPUT  PARAMETER PC_FYear   AS CHAR     NO-UNDO.

{incl\sysvar.i}

DEF VAR i       AS INT          NO-UNDO.
DEF VAR j       AS INT          NO-UNDO.
DEF VAR LD_Rate AS DEC          NO-UNDO.
DEF VAR LC_Year AS CHAR         NO-UNDO.
DEF VAR LL_Work AS LOG          NO-UNDO.

ASSIGN LC_Year = STRING(INTEGER(PC_FYear) - 1, "9999").

/* FOR ADIR ONLY
IF LC_Year <> GC_Fiscal THEN DO:
   MESSAGE "Creating Next Fiscal Year:" PC_FYear "C/Y Rates is Invalid!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
*/

FIND CYRATES WHERE CYRATES.Fiscal_Year = PC_FYear
               AND CYRATES.Cur_Code    = "01"
               AND CYRATES.Cur_Month   = 1 NO-LOCK NO-ERROR.
IF AVAILABLE CYRATES THEN DO:
   MESSAGE "C/Y Rates of Fiscal Year:" PC_FYear "Already Exist!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "ERROR".
END.

FOR EACH CURRENCY NO-LOCK:
    FIND CYRATES WHERE CYRATES.Fiscal_Year = LC_Year
                   AND CYRATES.Cur_Code    = CURRENCY.Cur_Code
                   AND CYRATES.Cur_Month   = 12 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CYRATES THEN 
       LD_Rate = 0.
    ELSE
       LD_Rate = CYRATES.Cur_Rate[31].

    DO i = 1 TO 12:
       CREATE CYRATES.
       ASSIGN CYRATES.Fiscal_Year = PC_FYear
              CYRATES.Cur_Code    = CURRENCY.Cur_Code
              CYRATES.Cur_Month   = i.
       DO j = 1 TO 31:
          ASSIGN CYRATES.Cur_Rate[j] = LD_Rate.
       END.
    END.
END.
    
RUN SysLog IN DQ-LIB1 ("C/Y RATES FOR: " + PC_FYear + " CREATED.").
RETURN "".

/* eof acc\NxtYrCYR.p */
