/* File: acc\GetGLBeM.p */

DEF INPUT  PARAMETER P_Fiscal  LIKE LEDGER.Fiscal_Year NO-UNDO.
DEF INPUT  PARAMETER P_GLNO    LIKE LEDGER.GL_No       NO-UNDO.
DEF INPUT  PARAMETER P_CY      AS CHAR                 NO-UNDO.
DEF INPUT  PARAMETER P_Month   AS INT                  NO-UNDO.
DEF OUTPUT PARAMETER P_Balance AS DEC                  NO-UNDO.
DEF VAR    i                   AS INT                  NO-UNDO.

ASSIGN P_Balance = 0.
FIND LEDGER WHERE LEDGER.Fiscal_Year = P_Fiscal
              AND LEDGER.GL_No       = P_GLNO NO-LOCK NO-ERROR.
IF NOT AVAILABLE LEDGER THEN RETURN "".
CASE P_CY:
     WHEN "FC" THEN DO:
          ASSIGN P_Balance = (LEDGER.FC_Credit[13] - LEDGER.FC_Debit[13]).
          DO i = 1 TO P_Month:
             ASSIGN P_Balance = P_Balance + (LEDGER.FC_Credit[i] - LEDGER.FC_Debit[i]).
          END.
      END.
     WHEN "LC" THEN DO:
          ASSIGN P_Balance = (LEDGER.LC_Credit[13] - LEDGER.LC_Debit[13]).
          DO i = 1 TO P_Month:
             ASSIGN P_Balance = P_Balance + (LEDGER.LC_Credit[i] - LEDGER.LC_Debit[i]).
             /* MESSAGE "M:" i SKIP
                     "DB:"  LEDGER.LC_Debit[i] SKIP
                     "CR:"  LEDGER.LC_Credit[i] SKIP
                     "Balance:" P_Balance. */
          END.
      END.
     WHEN "CC" THEN DO:
          ASSIGN P_Balance = (LEDGER.CC_Credit[13] - LEDGER.CC_Debit[13]).
          DO i = 1 TO P_Month:
             ASSIGN P_Balance = P_Balance + (LEDGER.CC_Credit[i] - LEDGER.CC_Debit[i]).
          END.
      END.
     OTHERWISE DO:
          ASSIGN P_Balance = ?.
          RETURN "PARAM-ERROR".
      END.
END CASE.
RETURN "".
              
/* EOF acc\GetGLBeM.p */
