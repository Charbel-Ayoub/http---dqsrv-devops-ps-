/*   File: acc\NxtYrFDR.p
  Purpose: Create Next Year FUND Rates
*/
DEF INPUT  PARAMETER PC_FYear   AS CHAR     NO-UNDO.

{incl\sysvar.i}

DEF VAR i          AS INT          NO-UNDO.
DEF VAR j          AS INT          NO-UNDO.
DEF VAR LD_BIDRate AS DEC          NO-UNDO.
DEF VAR LD_ASKRate AS DEC          NO-UNDO.
DEF VAR ld_snmrate AS DEC          NO-UNDO.
DEF VAR LC_Year    AS CHAR         NO-UNDO.
DEF VAR LL_Work    AS LOG          NO-UNDO.

ASSIGN LC_Year = STRING(INTEGER(PC_FYear) - 1, "9999").

FIND FIRST FUNDRATE WHERE FUNDRATE.RATEYear = PC_FYear
                      AND FUNDRATE.FUNDMonth   = 1 NO-LOCK NO-ERROR.
IF AVAILABLE FUNDRATE THEN DO:
   MESSAGE "Fund Rates of Fiscal Year:" PC_FYear "Already Exist!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "ERROR".
END.

FOR EACH FUNDS NO-LOCK:
    FIND FUNDRATE WHERE FUNDRATE.RATEYear  = LC_Year
                    AND FUNDRATE.FUNDCode  = FUNDS.FUNDCode
                    AND FUNDRATE.FUNDMonth = 12 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE FUNDRATE THEN 
       ASSIGN LD_BIDRate = 0
              LD_ASKRate = 0.
    ELSE
       ASSIGN ld_snmrate = FUNDRATE.SNMLVALUE[31]
              LD_BIDRate = FUNDRATE.SBIDVALUE[31]
              LD_ASKRate = FUNDRATE.SASKVALUE[31].

    DO i = 1 TO 12:
       CREATE FUNDRATE.
       ASSIGN FUNDRATE.RATEYear  = PC_FYear
              FUNDRATE.FUNDCode  = FUNDS.FUNDCode
              FUNDRATE.FUNDMonth = i.
       DO j = 1 TO 31:
          ASSIGN FUNDRATE.SNMLVALUE[j] = ld_snmrate
                 FUNDRATE.SBIDVALUE[j] = LD_BIDRate
                 FUNDRATE.SASKVALUE[j] = LD_ASKRate.
       END.
    END.
END.
    
RUN SysLog IN DQ-LIB1 ("FUND RATES FOR: " + PC_FYear + " CREATED.").
RETURN "".

/* eof acc\NxtYrFDR.p */
