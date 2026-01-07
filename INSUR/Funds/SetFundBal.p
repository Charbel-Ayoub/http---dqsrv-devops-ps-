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
DEF        VAR LD_BR      AS DEC           NO-UNDO.
DEF        VAR LD_BAL     AS DEC           NO-UNDO.

DEF        VAR LD_UNIT1   AS DEC           NO-UNDO.
DEF        VAR LD_UNIT2   AS DEC           NO-UNDO.

DO TRANSACTION 
      ON ERROR  UNDO, RETURN "ERROR 1"
      ON ENDKEY UNDO, RETURN "ERROR 2"
      ON STOP   UNDO, RETURN "ERROR 3"
      ON QUIT   UNDO, RETURN "ERROR 4":
        ASSIGN LC_FISCAL = B-ORDTRN.Ordtrn_Fiscal 
               LI_MONTH  = MONTH(B-ORDTRN.op_date).
        RUN nop.
        FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = LC_FISCAL
                       AND FUNDBAL.PIN         = B-ORDTRN.PIN
                       AND FUNDBAL.Acc_Key     = B-ORDTRN.Acc_Key
                       AND FUNDBAL.FundCode    = B-ORDTRN.FundCode    
                       EXCLUSIVE no-wait no-error.
        IF NOT AVAILABLE FUNDBAL THEN DO:
           RUN insur\funds\creat_fundbal.p (LC_FISCAL,B-ORDTRN.PIN,B-ORDTRN.Acc_Key,B-ORDTRN.FundCode).
           IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
           FIND FIRST FUNDBAL WHERE FUNDBAL.Fiscal_Year = LC_FISCAL
                          AND FUNDBAL.PIN         = B-ORDTRN.PIN
                          AND FUNDBAL.Acc_Key     = B-ORDTRN.Acc_Key
                          AND FUNDBAL.FundCode    = B-ORDTRN.FundCode    
                          EXCLUSIVE no-wait no-error.
           /*
           CREATE FUNDBAL.
           ASSIGN FUNDBAL.Fiscal_Year = LC_FISCAL
                  FUNDBAL.PIN         = B-ORDTRN.PIN
                  FUNDBAL.Acc_Key     = B-ORDTRN.Acc_Key
                  FUNDBAL.FundCode    = B-ORDTRN.FundCode
                  FUNDBAL.Acc_CurCode = B-ORDTRN.Acc_CurCode
                  FUNDBAL.Fees_Date   = TODAY
                  FUNDBAL.FD_BookRate = 0.
           */                   
        END.
        IF NOT AVAILABLE FUNDBAL THEN UNDO, RETURN "Not Available Fund Account Record".
        /**** UPDATE Fees Date if the Transaction type is "2" *********/
        IF B-ordtrn.Ordtrn_type = "2-1" THEN DO:
           ASSIGN FUNDBAL.Fees_Date   = B-ORDTRN.VALUE_DATE + 1
                  FUNDBAL.FD_MgtFees[LI_MONTH]  = FUNDBAL.FD_MgtFees[LI_MONTH]  + abs(B-ORDTRN.ORDTRN_VALUE)
                  FUNDBAL.FD_MgtFees[14]        = FUNDBAL.FD_MgtFees[14]        + abs(B-ORDTRN.ORDTRN_VALUE).
        END.
        ELSE DO:
            /**************** UPDATE Fees Fields *****************************/
           FIND ORDHDR WHERE ORDHDR.Fiscal_Year = B-ORDTRN.Fiscal_Year
                         AND ORDHDR.Station_No  = B-ORDTRN.Station_No
                         AND ORDHDR.Order_No    = B-ORDTRN.Order_No NO-LOCK NO-ERROR.
        END.
        
        /******  Update Sales/Purchase Units & Values ********/
        
        ASSIGN LD_BAL = (FD_PURUNIT[14] - FD_SALUNIT[14]).
        IF (B-ORDTRN.ORDTRN_Unit < 0 AND LD_BAL <= 0) OR (B-ORDTRN.ORDTRN_Unit > 0 AND LD_BAL >= 0) 
           THEN ASSIGN LD_BR  = B-ORDTRN.OrdTrn_Rate
                       LD_AMT = round(B-ORDTRN.ORDTRN_Unit * B-ORDTRN.OrdTrn_Rate,6).
           ELSE DO:
                IF ABS(LD_BAL) >= ABS(B-ORDTRN.ORDTRN_Unit) 
                   THEN ASSIGN LD_AMT = ROUND(B-ORDTRN.ORDTRN_Unit * FUNDBAL.FD_BookRate,6)
                               LD_BR  = FUNDBAL.FD_BookRate.
                ELSE DO:   
                    ASSIGN LD_UNIT1 = LD_BAL + B-ORDTRN.ORDTRN_Unit
                           LD_UNIT2 = B-ORDTRN.ORDTRN_Unit - LD_UNIT1
                           LD_AMT   = LD_UNIT2 * FUNDBAL.FD_BookRate
                           LD_AMT   = ROUND(LD_AMT + (LD_UNIT1 * B-ORDTRN.OrdTrn_Rate),6)
                           LD_BR    = ROUND(LD_AMT / B-ORDTRN.ORDTRN_Unit,6).
                END.
           END.
        IF AVAILABLE ORDHDR AND ORDHDR.Trns_Type = "D" THEN DO:
           ASSIGN LD_BR  = FUNDBAL.FD_BookRate
                  LD_AMT = 0 /*round(B-ORDTRN.ORDTRN_Unit * FUNDBAL.FD_BookRate,6)*/. /*all dividend as interest*/
        END.
        IF AVAILABLE ORDHDR AND ORDHDR.Trns_Type = "4" THEN DO:
           ASSIGN FD_RiskPrm[LI_MONTH]  = FD_RiskPrm[LI_MONTH]  + B-ORDTRN.ORDTRN_VALUE
                  FD_RiskPrm[14]        = FD_RiskPrm[14]        + B-ORDTRN.ORDTRN_VALUE.
        END.
        IF B-ORDTRN.ORDTRN_Unit < 0 THEN DO: /* Sale */
           ASSIGN FD_SALUNIT[LI_MONTH]  = FD_SALUNIT[LI_MONTH]  + ABS(B-ORDTRN.ORDTRN_UNIT)
                  FD_SALUNIT[14]        = FD_SALUNIT[14]        + ABS(B-ORDTRN.ORDTRN_UNIT)
                  FD_SALVALUE[LI_MONTH] = FD_SALVALUE[LI_MONTH] + ABS(B-ORDTRN.ORDTRN_VALUE)
                  FD_SALVALUE[14]       = FD_SALVALUE[14]       + ABS(B-ORDTRN.ORDTRN_VALUE)
                  FD_BR_SalValue[LI_MONTH] = FD_BR_SalValue[LI_MONTH] + ABS(LD_AMT)
                  FD_BR_SalValue[14]       = FD_BR_SalValue[14] + ABS(LD_AMT).
           IF AVAILABLE ORDHDR AND LOOKUP(ORDHDR.Trns_Type,"2,4") = 0 AND B-ORDTRN.OrdTrn_Fees <> 0 THEN
              ASSIGN FD_SALFees[LI_MONTH]  = FD_SALFees[LI_MONTH]  + ABS(B-ORDTRN.OrdTrn_Fees)
                     FD_SALFees[14]        = FD_SALFees[14]        + ABS(B-ORDTRN.OrdTrn_Fees).
        END.
        ELSE DO: /* Purchase */
            ASSIGN FD_PURUNIT[LI_MONTH]  = FD_PURUNIT[LI_MONTH]  + ABS(B-ORDTRN.ORDTRN_UNIT)
                   FD_PURUNIT[14]        = FD_PURUNIT[14]        + ABS(B-ORDTRN.ORDTRN_UNIT)
                   FD_PURVALUE[LI_MONTH] = FD_PURVALUE[LI_MONTH] + ABS(B-ORDTRN.ORDTRN_VALUE)
                   FD_PURVALUE[14]       = FD_PURVALUE[14]       + ABS(B-ORDTRN.ORDTRN_VALUE)
                   FD_BR_PurValue[LI_MONTH] = FD_BR_PurValue[LI_MONTH] + ABS(LD_AMT)
                   FD_BR_PurValue[14]       = FD_BR_PurValue[14] + ABS(LD_AMT).
           IF AVAILABLE ORDHDR AND LOOKUP(ORDHDR.Trns_Type,"2,4") = 0 AND B-ORDTRN.OrdTrn_Fees <> 0 THEN
              ASSIGN FD_PurFees[LI_MONTH]  = FD_PurFees[LI_MONTH]  + ABS(B-ORDTRN.OrdTrn_Fees)
                     FD_PurFees[14]        = FD_PurFees[14]        + ABS(B-ORDTRN.OrdTrn_Fees).
        END.
        IF (FD_PURUNIT[14] - FD_SALUNIT[14]) = 0 THEN ASSIGN FD_BookRate = 0.
        ELSE ASSIGN FUNDBAL.FD_BookRate = ROUND(abs(FD_BR_PurValue[14] - FD_BR_SalValue[14]) / abs(FD_PURUNIT[14] - FD_SALUNIT[14]),6).
        FIND CURRENT B-ORDTRN EXCLUSIVE NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-ORDTRN THEN UNDO, RETURN "ERROR 5".

        IF B-ORDTRN.OrdTrn_BR_Value = 0 THEN DO:
           ASSIGN B-ORDTRN.OrdTrn_BR_Value = LD_AMT.
        END.

        if gc_codir = "adir" then do: /* stoped for sna and simular */
        IF B-ORDTRN.ORDTRN_Unit < 0 AND AVAILABLE ORDHDR THEN DO:
           RUN INSUR\FUNDS\FIX_IA_ADDVAL.P(BUFFER B-ORDTRN, BUFFER ORDHDR).
           IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
        END.
        end.
/*         IF NOT ((SUBSTR(B-ORDTRN.Acc_Key,1,1) = "#") OR (B-ORDTRN.PIN > 0 AND B-ORDTRN.Acc_Key = "" )) then DO:      */
/*            assign b-ORDTRN.Added_Value = max(abs(b-ordtrn.Ordtrn_value) - abs(round(b-ORDTRN.OrdTrn_BR_Value,2)),0). */
/*         end.                                                                                                         */
        IF INT(B-ORDTRN.ORDTRN_FISCAL) < INT(GC_FISCAL) THEN DO: /* ADJUST NEXT YEARS STARTING BALANCES */
           RUN INSUR\FUNDS\FIX_YR_FUNDBAL.P(BUFFER B-ORDTRN).
           IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
        END.
END.               
RETURN "".
/* EOF lib\SetFundBal.p */

PROCEDURE nop:
    RETURN "".
END.
