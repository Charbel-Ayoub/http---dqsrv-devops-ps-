/* =======================================================================
      FILE: lib\SetFundHold.p
   PURPOSE: Update Fund Balances In FundBal Table.
    AUTHOR: 
==========================================================================*/
DEF INPUT PARAMETER PC_ACT  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_PIN  AS INT  NO-UNDO.
DEF INPUT PARAMETER PC_ACC  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_FUND AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_CUR  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PD_DATE AS DATE NO-UNDO.
DEF INPUT PARAMETER PD_UNIT AS DEC  NO-UNDO.


{INCL\SYSVAR.I}

DEF        VAR LC_WORK      AS CHAR          NO-UNDO.
DEF        VAR LC_FISCAL    AS CHAR          NO-UNDO.
DEF        VAR LI_MONTH     AS INT           NO-UNDO.
DEF        VAR LD_UNIT      AS DEC           NO-UNDO.
DEF        VAR LD_BALUNIT   AS DEC           NO-UNDO.
SetHold:
DO TRANSACTION 
      ON ERROR  UNDO SetHold, RETURN "SetHold-ERROR"
      ON ENDKEY UNDO SetHold, RETURN "SetHold-ENDKEY"
      ON STOP   UNDO SetHold, RETURN "SetHold-STOP"
      ON QUIT   UNDO SetHold, RETURN "SetHold-QUIT":

/* MESSAGE LC_FISCAL SKIP  PI_PIN SKIP PC_Acc SKIP  PC_Fund SKIP PD_UNIT SKIP PC_ACT.*/

        ASSIGN LC_FISCAL = STRING(YEAR(PD_DATE),"9999")
               LI_MONTH  = MONTH(PD_DATE).
        FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = LC_FISCAL
                       AND FUNDBAL.PIN         = PI_PIN
                       AND FUNDBAL.Acc_Key     = PC_Acc
                       AND FUNDBAL.FundCode    = PC_Fund    
                       EXCLUSIVE no-wait no-error.
        IF NOT AVAILABLE FUNDBAL THEN DO:
           RUN insur\funds\creat_fundbal.p (LC_FISCAL,PI_PIN,PC_Acc,PC_FUND).
           IF RETURN-VALUE <> "" THEN do:
               UNDO SetHold, RETURN "Create fundbal " + RETURN-VALUE.
           END.
           /*
           CREATE FUNDBAL.
           ASSIGN FUNDBAL.Fiscal_Year = LC_FISCAL
                  FUNDBAL.PIN         = PI_PIN
                  FUNDBAL.Acc_Key     = PC_Acc
                  FUNDBAL.FundCode    = PC_Fund
                  FUNDBAL.Acc_CurCode = PC_CUR
                  FUNDBAL.Fees_Date   = TODAY.
           */
           FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year = LC_FISCAL
                          AND FUNDBAL.PIN         = PI_PIN
                          AND FUNDBAL.Acc_Key     = PC_Acc
                          AND FUNDBAL.FundCode    = PC_Fund    
                          EXCLUSIVE no-wait no-error.
        END.
        IF NOT AVAILABLE FUNDBAL THEN do:
           UNDO SetHold, RETURN "Not Available Fund Account Balance.".
        END.
        
        /******  Loan A/C ********/

        FIND FUNDS WHERE FUNDS.FUNDCODE = FUNDBAL.FundCode NO-LOCK NO-ERROR.
        IF AVAILABLE FUNDS THEN DO:
           IF FUNDS.LOANACCOUNT THEN RETURN "".
        END.
        /*IF FUNDBAL.FundCode BEGINS "GL-"  THEN RETURN "".*/
        
        /******  Add/Release Hold Units ********/

        ASSIGN LD_UNIT = ABS(PD_UNIT) * (IF PC_ACT = "R" THEN -1 ELSE 1).

        if PC_ACT <> "R" THEN DO:
           ASSIGN LD_BALUNIT = FUNDBAL.FD_PURUNIT[14] - FUNDBAL.Fd_SALUNIT[14] - FD_HoldUNIT[14].
           IF LD_BALUNIT < LD_UNIT AND PC_ACT = "A" THEN DO:
               /*MESSAGE FUNDBAL.Fiscal_Year SKIP FUNDBAL.PIN SKIP
                       FUNDBAL.Acc_Key SKIP FUNDBAL.FundCode SKIP
                       PC_Fund SKIP LD_BALUNIT SKIP LD_UNIT. */               
              UNDO SetHold, RETURN "ERROR: " + LC_FISCAL + " " + STRING(PI_PIN) + " " + PC_Acc + " " + PC_Fund + " Balunit < unit: " + string(LD_BALUNIT) + " " + STRING(LD_UNIT) + "::" + string(FUNDBAL.FD_PURUNIT[14]) + " " + STRING(FUNDBAL.Fd_SALUNIT[14]) + " " + string(FD_HoldUNIT[14]).
           END.
           ELSE DO:
               IF LD_BALUNIT < LD_UNIT THEN LD_UNIT = LD_BALUNIT.
               IF LD_UNIT < 0 THEN LD_UNIT = 0.
           END.
        END.
        if PC_ACT = "R" AND (FD_HoldUNIT[14] + LD_UNIT) < 0  THEN ASSIGN LD_UNIT = - FD_HoldUNIT[14].
        assign FD_HoldUNIT[LI_MONTH]  = FD_HoldUNIT[LI_MONTH]  + LD_UNIT
               FD_HoldUNIT[14]        = FD_HoldUNIT[14]        + LD_UNIT.
END.               
RETURN "".
/* EOF lib\SetFundHold.p */
