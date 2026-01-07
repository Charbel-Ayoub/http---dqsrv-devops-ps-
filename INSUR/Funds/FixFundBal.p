/* =======================================================================
      FILE: fixFundBal.p
   PURPOSE: Fix Fund Balances.
    AUTHOR: Reina
==========================================================================*/
DEF PARAMETER BUFFER B-ORDTRN FOR ORDTRN.

{INCL\SYSVAR.I}

DEF        VAR LI_MONTH  AS INT           NO-UNDO.

DEF        VAR LD_AMT    AS DEC           NO-UNDO.

DO TRANSACTION 
      ON ERROR  UNDO, RETURN "ERROR"
      ON ENDKEY UNDO, RETURN "ERROR"
      ON STOP   UNDO, RETURN "ERROR"
      ON QUIT   UNDO, RETURN "ERROR":
      
        ASSIGN LI_MONTH  = MONTH(B-ORDTRN.op_date).
        FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = B-ORDTRN.Ordtrn_Fiscal
                       AND FUNDBAL.PIN         = B-ORDTRN.PIN
                       AND FUNDBAL.Acc_Key     = B-ORDTRN.Acc_Key
                       AND FUNDBAL.FundCode    = B-ORDTRN.FundCode    
                       EXCLUSIVE no-wait no-error.
        IF NOT AVAILABLE FUNDBAL THEN DO:
            IF LOCKED FUNDBAL THEN UNDO, RETRY.
            ELSE RETURN "2-FUNDBAL Not Available".
        END.
        
        /******  Update Sales/Purchase Units & Values ********/
        
        IF B-ORDTRN.ORDTRN_Unit < 0 THEN DO: 
           ASSIGN FD_SALUNIT[LI_MONTH]  = FD_SALUNIT[LI_MONTH]  - ABS(ORDTRN_UNIT)
                  FD_SALUNIT[14]        = FD_SALUNIT[14]        - ABS(ORDTRN_UNIT)
                  FD_SALVALUE[LI_MONTH] = FD_SALVALUE[LI_MONTH] - ABS(ORDTRN_VALUE)
                  FD_SALVALUE[14]       = FD_SALVALUE[14]       - ABS(ORDTRN_VALUE)
                  LD_AMT = B-ORDTRN.OrdTrn_BR_Value
                  FD_BR_SalValue[LI_MONTH] = FD_BR_SalValue[LI_MONTH] - ABS(LD_AMT)
                  FD_BR_SalValue[14]       = FD_BR_SalValue[14] - ABS(LD_AMT).
        END.
        ELSE DO: 
           ASSIGN FD_PURUNIT[LI_MONTH]  = FD_PURUNIT[LI_MONTH]  - ABS(ORDTRN_UNIT)
                  FD_PURUNIT[14]        = FD_PURUNIT[14]        - ABS(ORDTRN_UNIT)
                  FD_PURVALUE[LI_MONTH] = FD_PURVALUE[LI_MONTH] - ABS(ORDTRN_VALUE)
                  FD_PURVALUE[14]       = FD_PURVALUE[14]       - ABS(ORDTRN_VALUE).
        END.
        ASSIGN FUNDBAL.FD_BookRate = ROUND(FD_PURVALUE[14] / FD_PURUNIT[14],10).
        if FD_PURUNIT[14] = 0 then FUNDBAL.FD_BookRate = 0. 

END.               

/* EOF fixFundBal.p */
