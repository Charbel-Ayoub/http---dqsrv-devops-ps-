/* =======================================================================
      FILE: lib\SetFundBal.p
   PURPOSE: Update Fund Balances In FundBal Table.
    AUTHOR: J.Roukoz
==========================================================================*/
DEF PARAMETER BUFFER B-ORDTRN FOR ORDTRN.

{INCL\SYSVAR.I}

DEF        VAR LC_WORK  AS CHAR           NO-UNDO.
DEF        VAR LC_FISCAL AS CHAR          NO-UNDO.
DEF        VAR LI_MONTH  AS INT           NO-UNDO.
DEF        VAR LL_STATUS AS LOG INIT TRUE NO-UNDO.

DEF        VAR LD_AMT     AS DEC           NO-UNDO.
DEF        VAR LD_UNIT1   AS DEC           NO-UNDO.
DEF        VAR LD_UNIT2   AS DEC           NO-UNDO.

DO TRANSACTION 
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
      
        ASSIGN LC_FISCAL = B-ORDTRN.Ordtrn_Fiscal 
               LI_MONTH  = MONTH(B-ORDTRN.op_date).
        FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = LC_FISCAL
                       AND FUNDBAL.PIN         = B-ORDTRN.PIN
                       AND FUNDBAL.Acc_Key     = B-ORDTRN.Acc_Key
                       AND FUNDBAL.FundCode    = B-ORDTRN.FundCode    
                       EXCLUSIVE no-wait no-error.
        IF NOT AVAILABLE FUNDBAL THEN DO:
           CREATE FUNDBAL.
           ASSIGN FUNDBAL.Fiscal_Year = LC_FISCAL
                  FUNDBAL.PIN         = B-ORDTRN.PIN
                  FUNDBAL.Acc_Key     = B-ORDTRN.Acc_Key
                  FUNDBAL.FundCode    = B-ORDTRN.FundCode
                  FUNDBAL.Acc_CurCode = B-ORDTRN.Acc_CurCode
                  FUNDBAL.Fees_Date   = TODAY
                  FUNDBAL.FD_BookRate = 0.
        END.
        /**** UPDATE Fees Date if the Transaction type is "MF" *********/
        IF B-ordtrn.Ordtrn_type = "MF" THEN DO:
           FUNDBAL.Fees_Date   = B-ORDTRN.VALUE_DATE + 1.
        END.
        /*****************************************************************/
        /******  Update Sales/Purchase Units & Values ********/
        
        IF B-ORDTRN.ORDTRN_Unit < 0 THEN DO: /* Sale */

           IF B-ORDTRN.ORDTRN_Unit <= (FD_PURUNIT[14] - FD_SALUNIT[14]) THEN 
              ASSIGN LD_AMT = ROUND (FUNDBAL.FD_BookRate * B-ORDTRN.ORDTRN_Unit,2).
           ELSE     
              ASSIGN LD_UNIT1 = (IF (FD_PURUNIT[14] - FD_SALUNIT[14]) > 0 THEN (FD_PURUNIT[14] - FD_SALUNIT[14]) ELSE 0)
                     LD_UNIT2 = B-ORDTRN.ORDTRN_Unit - LD_UNIT1
                     LD_AMT   = ROUND (FUNDBAL.FD_BookRate * LD_UNIT1,2)
                     LD_AMT   = LD_AMT + ROUND ((ORDTRN_VALUE / ORDTRN_UNIT) * LD_UNIT2,2).
                     
           ASSIGN FD_SALUNIT[LI_MONTH]  = FD_SALUNIT[LI_MONTH]  + ABS(ORDTRN_UNIT)
                  FD_SALUNIT[14]        = FD_SALUNIT[14]        + ABS(ORDTRN_UNIT)
                  FD_SALVALUE[LI_MONTH] = FD_SALVALUE[LI_MONTH] + ABS(ORDTRN_VALUE)
                  FD_SALVALUE[14]       = FD_SALVALUE[14]       + ABS(ORDTRN_VALUE)
                  FD_BR_SalValue[LI_MONTH] = FD_BR_SalValue[LI_MONTH] + ABS(LD_AMT)
                  FD_BR_SalValue[14]       = FD_BR_SalValue[14] + ABS(LD_AMT).
                  
           
        END.
        ELSE DO: /* Purchase */
           ASSIGN FD_PURUNIT[LI_MONTH]  = FD_PURUNIT[LI_MONTH]  + ABS(ORDTRN_UNIT)
                  FD_PURUNIT[14]        = FD_PURUNIT[14]        + ABS(ORDTRN_UNIT)
                  FD_PURVALUE[LI_MONTH] = FD_PURVALUE[LI_MONTH] + ABS(ORDTRN_VALUE)
                  FD_PURVALUE[14]       = FD_PURVALUE[14]       + ABS(ORDTRN_VALUE).
        END.
        ASSIGN FD_BookRate = ROUND((FD_PURVALUE[14] - FD_BR_SalValue[14]) / (FD_PURUNIT[14] - FD_SALUNIT[14]),10).
        IF B-ORDTRN.ORDTRN_Unit >= 0 THEN 
           ASSIGN LD_AMT = ROUND (FUNDBAL.FD_BookRate * B-ORDTRN.ORDTRN_Unit,2).
        /* IF FD_PURUNIT[14] = 0 then FUNDBAL.FD_BookRate = 0.*/ 
        FIND CURRENT B-ORDTRN EXCLUSIVE NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-ORDTRN THEN UNDO, RETURN "ERROR".
        ASSIGN B-ORDTRN.OrdTrn_BR_Value = LD_AMT.
        IF B-ORDTRN.ORDTRN_Unit < 0 AND B-ORDTRN.Acc_Key <> ""  AND 
           SUBSTR(B-ORDTRN.Acc_Key,1,1) <> "#" AND B-ORDTRN.PIN > 0 then do:
            find funds where funds.fundcode = B-ORDTRN.FundCode no-lock no-error.
            if available funds and not FUNDS.LocalFund THEN do:
               assign b-ORDTRN.Added_Value = max(abs(b-ordtrn.Ordtrn_value) - abs(b-ORDTRN.OrdTrn_BR_Value),0).
            end.
        end.
END.               

/* EOF lib\SetFundBal.p */
