    /*
      Fix starting balance of Next Years Fundbal
    
    */
DEF PARAMETER BUFFER B-ORDTRN FOR ORDTRN.
DEF BUFFER B-FUNDBAL FOR FUNDBAL.
DEF VAR LYR AS INT NO-UNDO.

{incl\sysvar.i}

DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
  
   LYR = INT(B-ORDTRN.Ordtrn_Fiscal).
   
   IF LYR >= INT(GC_FISCAL) THEN RETURN "".

   DO LYR = (INT(B-ORDTRN.Ordtrn_Fiscal) + 1) TO INT(GC_FISCAL):
        FIND B-FUNDBAL WHERE B-FUNDBAL.Fiscal_Year = STRING(LYR,"9999")
                       AND B-FUNDBAL.PIN         = B-ORDTRN.PIN
                       AND B-FUNDBAL.Acc_Key     = B-ORDTRN.ACC_KEY
                       AND B-FUNDBAL.FundCode    = B-ORDTRN.FUNDCODE EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAIL b-fundbal THEN DO:
           RUN insur\funds\creat_fundbal.p (STRING(LYR,"9999"),B-ORDTRN.PIN,B-ORDTRN.Acc_Key,B-ORDTRN.FundCode).
        END.
        ELSE DO:
        /*IF AVAILABLE B-FUNDBAL THEN DO:*/
           IF B-ORDTRN.ORDTRN_Unit < 0 THEN DO: /* Sale */
             ASSIGN FD_SALUNIT [13] = FD_SALUNIT [13] + ABS(B-ORDTRN.ORDTRN_UNIT)
                    FD_SALUNIT [14] = FD_SALUNIT [14] + ABS(B-ORDTRN.ORDTRN_UNIT)
                    FD_SALVALUE[13] = FD_SALVALUE[13] + ABS(B-ORDTRN.ORDTRN_VALUE)
                    FD_SALVALUE[14] = FD_SALVALUE[14] + ABS(B-ORDTRN.ORDTRN_VALUE)
                    FD_BR_SalValue[13] = FD_BR_SalValue[13] + ABS(B-ORDTRN.OrdTrn_BR_Value)
                    FD_BR_SalValue[14] = FD_BR_SalValue[14] + ABS(B-ORDTRN.OrdTrn_BR_Value).
           END.
           ELSE DO: /* Purchase */
             ASSIGN FD_PURUNIT [13] = FD_PURUNIT [13] + ABS(B-ORDTRN.ORDTRN_UNIT)
                    FD_PURUNIT [14] = FD_PURUNIT [14] + ABS(B-ORDTRN.ORDTRN_UNIT)
                    FD_PURVALUE[13] = FD_PURVALUE[13] + ABS(B-ORDTRN.ORDTRN_VALUE)
                    FD_PURVALUE[14] = FD_PURVALUE[14] + ABS(B-ORDTRN.ORDTRN_VALUE)
                    FD_BR_PurValue[13] = FD_BR_PurValue[13] + ABS(B-ORDTRN.OrdTrn_BR_Value)
                    FD_BR_PurValue[14] = FD_BR_PurValue[14] + ABS(B-ORDTRN.OrdTrn_BR_Value).

           END.
           IF (FD_PURUNIT[14] - FD_SALUNIT[14]) = 0 THEN ASSIGN FD_BookRate = 0.
           ELSE ASSIGN b-FUNDBAL.FD_BookRate = ROUND(abs(FD_BR_PurValue[14] - FD_BR_SalValue[14]) / abs(FD_PURUNIT[14] - FD_SALUNIT[14]),6).
        END.
   END.
   IF AVAIL B-FUNDBAL THEN RELEASE b-fundbal.
END.
RETURN "".

