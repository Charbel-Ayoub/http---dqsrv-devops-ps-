/*
  Create Fundbal from previous year or as new
*/    
    
    DEF INPUT PARAMETER PC_FISCAL   AS CHAR NO-UNDO.
    DEF INPUT PARAMETER PI_PIN      AS INT  NO-UNDO.
    DEF INPUT PARAMETER PC_ACCKEY   AS CHAR NO-UNDO.
    DEF INPUT PARAMETER PC_FUNDCODE AS CHAR NO-UNDO.
    
    DEF BUFFER  B-FUNDBAL       FOR FUNDBAL.
    DEF VAR     LCC_FISCAL      AS CHAR NO-UNDO.
    DEF VAR     LD_WORK         AS DEC NO-UNDO.

    FIND B-FUNDBAL WHERE B-FUNDBAL.Fiscal_Year = PC_FISCAL
                     AND B-FUNDBAL.PIN         = PI_PIN
                     AND B-FUNDBAL.Acc_Key     = PC_ACCKEY
                     AND B-FUNDBAL.FundCode    = PC_FUNDCODE 
                     NO-LOCK no-error.
    IF AVAILABLE B-FUNDBAL THEN RETURN "".

    ASSIGN LCC_FISCAL = STRING(INTEGER(PC_FISCAL) - 1,"9999").

    FIND FUNDS WHERE FUNDS.FUNDCODE = PC_FUNDCODE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE FUNDS THEN RETURN "ERROR! FUND CODE NOT AVAILABLE!".

    FIND B-FUNDBAL WHERE B-FUNDBAL.Fiscal_Year = LCC_FISCAL
                     AND B-FUNDBAL.PIN         = PI_PIN
                     AND B-FUNDBAL.Acc_Key     = PC_ACCKEY
                     AND B-FUNDBAL.FundCode    = PC_FUNDCODE 
                     NO-LOCK no-error.
    CREAT-TRANS:
    DO TRANSACTION:
        CREATE FUNDBAL.
        ASSIGN FUNDBAL.Fiscal_Year = PC_FISCAL
               FUNDBAL.PIN         = PI_PIN
               FUNDBAL.Acc_Key     = PC_AccKey
               FUNDBAL.FundCode    = PC_FundCode
               FUNDBAL.Acc_CurCode = FUNDS.CUR_CODE
               FUNDBAL.Fees_Date   = TODAY
               FUNDBAL.FD_BookRate = 0.
        IF NOT AVAILABLE B-FUNDBAL THEN RETURN "".
        
        ASSIGN FUNDBAL.Fees_Date          = B-FUNDBAL.Fees_Date
               FUNDBAL.FD_BookRate        = B-FUNDBAL.FD_BookRate
               FUNDBAL.ADDVAL_FOREIGN     = B-FUNDBAL.ADDVAL_FOREIGN
               FUNDBAL.ADDVAL_LOCAL       = B-FUNDBAL.ADDVAL_LOCAL.

        ASSIGN LD_WORK = B-FUNDBAL.FD_PURUNIT[14] - B-FUNDBAL.FD_SALUNIT[14].
        IF LD_WORK < 0  THEN ASSIGN FUNDBAL.FD_SALUNIT[13] = ABS(LD_WORK).
                        ELSE ASSIGN FUNDBAL.FD_PURUNIT[13] = LD_WORK.
                        
        ASSIGN LD_WORK = B-FUNDBAL.FD_PURVALUE[14] - B-FUNDBAL.FD_SALVALUE[14].
        IF LD_WORK < 0  THEN ASSIGN FUNDBAL.FD_SALVALUE[13] = ABS(LD_WORK).
                        ELSE ASSIGN FUNDBAL.FD_PURVALUE[13] = LD_WORK.

        ASSIGN LD_WORK = B-FUNDBAL.FD_BR_PurValue[14] - B-FUNDBAL.FD_BR_SalValue[14].
        IF LD_WORK < 0  THEN ASSIGN FUNDBAL.FD_BR_SalValue[13] = ABS(LD_WORK).
                        ELSE ASSIGN FUNDBAL.FD_BR_PurValue[13] = LD_WORK.

        ASSIGN FUNDBAL.FD_HoldUnit[13]    = B-FUNDBAL.FD_HoldUnit[14] 
               FUNDBAL.FD_MgtFees[13]     = B-FUNDBAL.FD_MgtFees[14] 
               FUNDBAL.FD_PurFees[13]     = B-FUNDBAL.FD_PurFees[14] 
               FUNDBAL.FD_RiskPrm[13]     = B-FUNDBAL.FD_RiskPrm[14]
               FUNDBAL.FD_SalFees[13]     = B-FUNDBAL.FD_SalFees[14].

        ASSIGN FUNDBAL.FD_SalUnit[14]     = FUNDBAL.FD_SalUnit[13]
               FUNDBAL.FD_PurUnit[14]     = FUNDBAL.FD_PurUnit[13] 
               FUNDBAL.FD_SalValue[14]    = FUNDBAL.FD_SalValue[13]
               FUNDBAL.FD_PurValue[14]    = FUNDBAL.FD_PurValue[13]
               FUNDBAL.FD_BR_SalValue[14] = FUNDBAL.FD_BR_SalValue[13]
               FUNDBAL.FD_BR_PurValue[14] = FUNDBAL.FD_BR_PurValue[13]
               FUNDBAL.FD_HoldUnit[14]    = FUNDBAL.FD_HoldUnit[13]
               FUNDBAL.FD_MgtFees[14]     = FUNDBAL.FD_MgtFees[13]
               FUNDBAL.FD_PurFees[14]     = FUNDBAL.FD_PurFees[13] 
               FUNDBAL.FD_RiskPrm[14]     = FUNDBAL.FD_RiskPrm[13]
               FUNDBAL.FD_SalFees[14]     = FUNDBAL.FD_SalFees[13].

    END.

RETURN "".
