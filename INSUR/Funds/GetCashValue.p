/****************
    File insur\Funds\GetCashValue.p
    
    Options:    "F"  List of Values by Funds
                "C"  List of Values by Currenccies
                "99" Converted to a currency.
                99|FUNDTYPE CAN-DO|LOAN(Y/N)|SUBSTRACT HOLD (Y/N)
******************/
DEF INPUT   PARAMETER PI_PIN    AS INT      NO-UNDO.
DEF INPUT   PARAMETER PC_ACC    AS CHAR     NO-UNDO.
DEF INPUT   PARAMETER PD_DATE   AS DATE     NO-UNDO.
DEF INPUT   PARAMETER PC_OPT    AS CHAR     NO-UNDO.
DEF OUTPUT  PARAMETER PC_List   AS CHAR     NO-UNDO.
DEF OUTPUT  PARAMETER PC_value  AS CHAR     NO-UNDO.

DEF VAR LC_FISCAL   AS CHAR NO-UNDO.
DEF VAR LC_CUR      AS CHAR NO-UNDO.
DEF VAR LD_Work     AS DEC  NO-UNDO.
DEF VAR LI_WORK     AS INT  NO-UNDO.
DEF VAR dBalUnits   AS DEC  NO-UNDO.
DEF VAR dBalValue   AS DEC  NO-UNDO.
DEF VAR Ld_Currate  AS DEC  NO-UNDO.
DEF VAR Li_adec     AS INT  NO-UNDO.
DEF VAR ld_brate    AS DEC  NO-UNDO.
DEF VAR ld_arate    AS DEC  NO-UNDO.
DEF VAR LC_FDList   as CHAR NO-UNDO.
DEF VAR LC_CYList   as CHAR NO-UNDO.
DEF VAR LC_FDLstA   as CHAR NO-UNDO.
DEF VAR LC_CYLstA   as CHAR NO-UNDO.
DEF VAR LD_TOTAL    AS DEC  NO-UNDO.
DEF VAR LD_HOLD     AS DEC  NO-UNDO.
DEF VAR LC_OPT      AS CHAR NO-UNDO.
DEF VAR LC_TYPE     AS CHAR NO-UNDO.
DEF VAR LC_LOAN     AS CHAR NO-UNDO.
DEF VAR LC_HOLD     AS CHAR NO-UNDO.

    LC_OPT  = ENTRY(1,PC_OPT,"|").
    LC_TYPE = (IF NUM-ENTRIES(PC_OPT) > 1 THEN ENTRY(2,PC_OPT,"|") ELSE "*").
    LC_LOAN = (IF NUM-ENTRIES(PC_OPT) > 2 THEN ENTRY(3,PC_OPT,"|") ELSE "N").
    LC_HOLD = (IF NUM-ENTRIES(PC_OPT) > 3 THEN ENTRY(4,PC_OPT,"|") ELSE "N").
    /**************/
    ASSIGN LC_FISCAL = STRING(YEAR(PD_DATE),"9999").

    For Each FUNDBAL  WHERE FUNDBAL.Fiscal_Year = LC_Fiscal
                        AND FUNDBAL.PIN         = PI_PIN
                        AND FUNDBAL.Acc_Key     BEGINS PC_ACC NO-LOCK,
        EACH FUNDS    WHERE FUNDS.FUNDCODE      = FUNDBAL.FUNDCODE NO-LOCK,
        EACH CURRENCY WHERE CURRENCY.CUR_CODE   = FUNDBAL.Acc_CurCode NO-LOCK
        BREAK BY FUNDBAL.FUNDCODE:
        IF NOT CAN-DO(LC_TYPE, funds.fundtype) THEN NEXT.
        IF (LC_LOAN = "Y" AND NOT FUNDS.LoanAccount) OR 
           (LC_LOAN = "N" AND FUNDS.LoanAccount)  THEN NEXT.
        RUN insur\funds\GetFundAt.p (BUFFER FUNDBAL,
                                       PD_DATE,
                                       OUTPUT LD_Work, OUTPUT LD_Work,
                                       OUTPUT dBalUnits,
                                       OUTPUT LD_Work, OUTPUT LD_Work,
                                       OUTPUT dBalValue,
                                       OUTPUT LD_HOLD).

           run insur\funds\getfdrate.p (buffer funds, pd_date, output ld_brate,output ld_arate).
           IF LC_HOLD = "Y" THEN dBalUnits = dBalUnits - LD_HOLD.
           dBalValue = round(dBalUnits * ld_brate ,CURRENCY.Nbr_Dec).

           IF LC_OPT = "F" THEN DO:
              LI_WORK = LOOKUP(FUNDBAL.FUNDCODE,LC_FDList).
              IF LI_WORK = 0 THEN ASSIGN LC_FDList = LC_FDList + "," + FUNDBAL.FUNDCODE
                                         LC_FDLstA = LC_FDLstA + ",0"
                                         LI_WORK = LOOKUP(FUNDBAL.FUNDCODE,LC_FDList).
              ASSIGN LD_WORK = DEC(ENTRY(LI_WORK,LC_FDLstA)) + dBalValue
                     ENTRY(LI_WORK,LC_FDLstA) = STRING(LD_WORK).
           END.
           ELSE DO:
              LI_WORK = LOOKUP(FUNDBAL.Acc_CurCode,LC_cyList).
              IF LI_WORK = 0 THEN ASSIGN LC_cyList   = LC_cyList   + "," + FUNDBAL.Acc_CurCode
                                         LC_cyLstA   = LC_cyLstA   + ",0"
                                         LI_WORK = LOOKUP(FUNDBAL.Acc_CurCode,LC_cyList).
              ASSIGN LD_WORK = DEC(ENTRY(LI_WORK,LC_cyLstA)) + dBalValue.
              ASSIGN ENTRY(LI_WORK,LC_cyLstA) = STRING(LD_WORK). 
              
           END.           
    END. /*FOR EACH*/
    CASE LC_OPT:
        WHEN "F" THEN DO:
             ASSIGN PC_LIST    = SUBSTR(LC_FDList,2)
                    PC_VALUE   = SUBSTR(LC_FDLstA,2).
        END.
        WHEN "C" THEN DO:
            ASSIGN PC_LIST    = SUBSTR(LC_CYList,2)
                   PC_VALUE   = SUBSTR(LC_CYLstA,2).
        END.
        OTHERWISE DO:
           ASSIGN LD_TOTAL = 0.
           DO LI_WORK = 1 TO NUM-ENTRIES(LC_CYList):
              IF ENTRY(LI_WORK,LC_CYList) = LC_OPT THEN DO:
                 LD_WORK  = DEC(ENTRY(LI_WORK,LC_CYLstA)).
              END.
              ELSE DO:
                  RUN lib\Getcycvrat.p (ENTRY(LI_WORK,LC_CYList),LC_OPT,pd_date, OUTPUT Ld_Currate, OUTPUT Li_adec).
                  LD_WORK  = ROUND(DEC(ENTRY(LI_WORK,LC_CYLstA)) * Ld_Currate ,Li_adec).
              END.
              IF LD_WORK <> 0 THEN DO:
                 ASSIGN LD_TOTAL = LD_TOTAL + LD_WORK.
              END.
           END.
           ASSIGN PC_LIST    = LC_OPT
                  PC_VALUE   = STRING(LD_TOTAL).
        END.
    END.
RETURN "".
