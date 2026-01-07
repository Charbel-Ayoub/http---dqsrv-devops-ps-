/*
    Profile Switching.
    A. El-Khoury.              
*/

DEF INPUT   PARAMETER PI_SERNO AS INT  NO-UNDO.
DEF INPUT   PARAMETER PC_PROF  AS CHAR NO-UNDO.
DEF INPUT   PARAMETER PL_LOCAL AS LOG  NO-UNDO.
DEF OUTPUT  PARAMETER PC_Sale  AS CHAR NO-UNDO.
DEF OUTPUT  PARAMETER PC_Pur   AS CHAR NO-UNDO.

DEF VAR LD_DATE     AS DATE     NO-UNDO.
DEF VAR LD_vTOTAL   AS DEC      NO-UNDO.
DEF VAR LD_pTOTAL   AS DEC      NO-UNDO.
DEF VAR LD_TOTAL    AS DEC      NO-UNDO.
DEF VAR cAccountNo  AS CHAR     NO-UNDO.
DEF VAR LC_PRDSTR   AS CHAR     NO-UNDO.
DEF VAR Li_FltSeq   AS INT      NO-UNDO.
DEF VAR LC_WORK     AS CHAR     NO-UNDO.
DEF VAR LD_Work     AS DEC      NO-UNDO.
DEF VAR LI_WORK     AS INT      NO-UNDO.
DEF VAR dBalUnits   AS DEC      NO-UNDO.
DEF VAR dBalValue   AS DEC      NO-UNDO.
DEF VAR dUnitsHeld  AS DEC      NO-UNDO.
DEF VAR LC_FUND     AS CHAR     NO-UNDO.
DEF VAR LD_PCT      AS DEC      NO-UNDO.
DEF VAR LC_prffund  AS CHAR     NO-UNDO.
DEF VAR LC_prfpct   AS CHAR     NO-UNDO.
DEF VAR Ld_Currate  AS DEC      NO-UNDO.
DEF VAR Li_adec     AS INT      NO-UNDO.
DEF VAR LD_LPCT     AS DEC      NO-UNDO.
DEF VAR LD_LtPCT    AS DEC      NO-UNDO.
DEF VAR LD_caPCT    AS DEC      NO-UNDO.
DEF VAR LD_Lmin     AS DEC      NO-UNDO.

DEF TEMP-TABLE T-FUNDS NO-UNDO
    FIELD FUNDCODE      AS CHAR
    FIELD FUNDtype      AS CHAR
    FIELD FUNDUNIT      AS DEC 
    FIELD FUNDdec       AS INT
    FIELD FUNDPCT       AS DEC
    FIELD NEWPCT        AS DEC
    FIELD DIFPCT        AS DEC
    FIELD NEWSPCT       AS DEC
    FIELD NEWvalue      AS DEC
    FIELD AvailNow      AS DEC
    FIELD PolAvailNow   AS DEC
    FIELD NEWPPCT       AS DEC
    FIELD BIDRATE       AS DEC
    FIELD ASKRATE       AS DEC
    FIELD Local_FI      AS LOG
  INDEX T-FUNDS FUNDCODE.
    
    ASSIGN PC_Sale = ""
           PC_Pur  = "".
    
    ASSIGN LD_DATE  = TODAY
           LD_pTOTAL = 0.
    FIND POLCOM WHERE POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "Polcom not Found".
    ASSIGN cAccountNo = TRIM(polcom.product) + "/" + TRIM(STRING(polcom.policy_no)).
    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT LC_PRDSTR, output Li_FltSeq).

    For Each FUNDBAL WHERE FUNDBAL.Fiscal_Year = STRING(YEAR(Ld_date),"9999")
                       AND FUNDBAL.PIN         = POLCOM.PIN
                       AND FUNDBAL.Acc_Key     = cAccountNo NO-LOCK,
        EACH FUNDS   WHERE FUNDS.FUNDCODE      = FUNDBAL.FUNDCODE NO-LOCK,
        EACH currency OF funds NO-LOCK,
        EACH PRODFUND WHERE PRODFUND.PRODUCT  = LC_PRDSTR 
                        AND PRODFUND.STR_NO   = Li_FltSeq
                        AND PRODFUND.FUNDCODE = FUNDBAL.FUNDCODE NO-LOCK:
       
       RUN insur\funds\GetFundAt.p (BUFFER FUNDBAL,
                                       LD_DATE,
                                       OUTPUT LD_Work, OUTPUT LD_Work,
                                       OUTPUT dBalUnits,
                                       OUTPUT LD_Work, OUTPUT LD_Work,
                                       OUTPUT dBalValue,
                                       OUTPUT dUnitsHeld).
       CREATE T-FUNDS.
       ASSIGN T-FUNDS.FUNDCODE = FUNDS.FUNDCODE
              t-funds.FUNDdec  = CURRENCY.Nbr_Dec
              t-FUNDS.FUNDtype = FUNDS.FUNDtype
              T-Funds.Local_FI = FUNDS.LocalFund.
       ld_work = dBalUnits - (IF t-FUNDS.FUNDtype = "3" THEN 0 ELSE dUnitsHeld).
       IF ld_work > 0 THEN DO:
          ASSIGN  T-FUNDS.FUNDUNIT = ld_work.
          run insur\funds\getfdrate.p(buffer funds, TODAY, output t-funds.BIDRATE,output T-FUNDs.ASKRATE).
          ASSIGN LD_WORK = (IF T-FUNDs.fundUnit < 0 THEN T-FUNDs.ASKRATE ELSE T-FUNDs.BIDRATE)
                          /*ROUND((T-FUNDs.ASKRATE + T-FUNDs.BIDRATE) / 2,6)*/
                 T-FUNDS.AvailNow = round(T-FUNDs.fundUnit * ld_work ,CURRENCY.Nbr_Dec).
             RUN lib\Getcycvrat.p (FUNDS.Cur_Code,polcom.cur_code,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
             T-FUNDS.PolAvailNow  = ROUND(T-FUNDS.AvailNow * Ld_Currate ,Li_adec).
             LD_pTOTAL = LD_pTOTAL + T-FUNDS.PolAvailNow.
       END.
    END.
    ASSIGN LC_FUND = ""
           LD_PCT  = 0
           LD_WORK = 0.
    FOR EACH T-FUNDS:
        ASSIGN T-FUNDS.FUNDPCT = ROUND(T-FUNDS.PolAvailNow / LD_pTOTAL * 100,2).
        IF T-FUNDS.FUNDPCT > LD_PCT THEN ASSIGN LC_FUND = T-FUNDS.FUNDCODE
                                                LD_PCT  = T-FUNDS.FUNDPCT.
        LD_WORK = LD_WORK + T-FUNDS.FUNDPCT.
    END.
    IF LD_WORK <> 0 AND LD_WORK <> 100 THEN DO:
       FOR EACH T-FUNDS WHERE T-FUNDS.FUNDCODE = LC_FUND:
           ASSIGN T-FUNDS.FUNDPCT = T-FUNDS.FUNDPCT + (100 - LD_WORK).
       END.
    END.
    IF ENTRY(1,PC_PROF,"|") = "Local Fund" THEN DO:
       LD_Lmin = DEC(ENTRY(2,PC_PROF,"|")).
       LD_LtPCT  = 0.
       ld_capct  = 0.
       FOR EACH T-FUNDS WHERE T-Funds.Local_FI:
           LD_LtPCT  = LD_LtPCT + T-FUNDS.FUNDPCT.
           IF t-FUNDS.FUNDtype = "3" THEN LD_caPCT  = LD_caPCT + T-FUNDS.FUNDPCT.
       END.
       IF LD_LtPCT < LD_Lmin THEN DO:
          ASSIGN LD_LPCT = LD_Lmin - LD_LtPCT.
          ASSIGN LC_FUND = ""
                 LD_PCT  = 0
                 LD_WORK = 0.
          FOR EACH T-FUNDS WHERE T-Funds.Local_FI:
              IF t-FUNDS.FUNDtype = "3" THEN DO:
                 ASSIGN T-FUNDS.NEWPCT = T-FUNDS.FUNDPCT.
                 NEXT.
              END.
              ASSIGN T-FUNDS.NEWPCT = T-FUNDS.FUNDPCT + ROUND(T-FUNDS.FUNDPCT / LD_LtPCT * LD_LPCT,2).
              IF LD_caPCT > 0 THEN do:
                 T-FUNDS.NEWPCT = T-FUNDS.NEWPCT + ROUND(LD_caPCT * T-FUNDS.FUNDPCT / (LD_LtPCT - LD_caPCT),2).
              END.
              IF T-FUNDS.NEWPCT > LD_PCT THEN ASSIGN LC_FUND = T-FUNDS.FUNDCODE
                                                     LD_PCT  = T-FUNDS.NEWPCT.
              LD_WORK = LD_WORK + T-FUNDS.NEWPCT.
          END.
          IF LD_WORK <> 0 AND LD_WORK <> LD_Lmin THEN DO:
             FOR EACH T-FUNDS WHERE T-FUNDS.FUNDCODE = LC_FUND:
                 ASSIGN T-FUNDS.NEWPCT = T-FUNDS.NEWPCT + (LD_Lmin - LD_WORK).
             END.
          END.
          ASSIGN LD_LtPCT = 100 - LD_LtPCT.
          ASSIGN LC_FUND = ""
                 LD_PCT  = 0
                 LD_WORK = 0.
          FOR EACH T-FUNDS WHERE T-Funds.Local_FI = NO:
              ASSIGN T-FUNDS.NEWPCT = T-FUNDS.FUNDPCT - ROUND(T-FUNDS.FUNDPCT / LD_LtPCT * LD_LPCT,2).
              IF T-FUNDS.NEWPCT > LD_PCT THEN ASSIGN LC_FUND = T-FUNDS.FUNDCODE
                                                     LD_PCT  = T-FUNDS.NEWPCT.
              LD_WORK = LD_WORK + T-FUNDS.NEWPCT.
          END.
          IF LD_WORK <> 0 AND LD_WORK <> (100 - LD_Lmin) THEN DO:
             FOR EACH T-FUNDS WHERE T-FUNDS.FUNDCODE = LC_FUND:
                 ASSIGN T-FUNDS.NEWPCT = T-FUNDS.NEWPCT + ((100 - LD_Lmin) - LD_WORK).
             END.
          END.
       END.
       ELSE DO:
          RETURN "".
       END.
    END.
    ELSE DO:
        ASSIGN LC_FUND = ""
               LD_PCT  = 0
               LD_WORK = 0
               LD_TOTAL = 0
               LC_prffund = ENTRY(1,PC_PROF,"|")
               LC_prfpct  = ENTRY(2,PC_PROF,"|").
        DO LI_WORK = 1 TO NUM-ENTRIES(LC_prffund):
           ASSIGN LC_WORK = ENTRY(LI_WORK,LC_prffund).
           FIND T-FUNDS WHERE T-FUNDS.FUNDCODE = LC_WORK NO-ERROR.
           IF NOT AVAILABLE T-FUNDS THEN DO:
              CREATE T-FUNDS.
              ASSIGN T-FUNDS.FUNDCODE = LC_WORK.
           END.
           ASSIGN T-FUNDS.NEWPCT  = DEC(ENTRY(li_work,LC_prfpct)).
        END.
    END.
    FOR EACH T-FUNDS:
        ASSIGN T-FUNDS.DIFPCT  = T-FUNDS.NEWPCT - T-FUNDS.FUNDPCT.
        IF T-FUNDS.DIFPCT < 0 THEN DO:
            IF T-FUNDS.NEWPCT = 0 THEN ASSIGN T-FUNDS.NEWvalue = T-FUNDS.PolAvailNow
                                              T-FUNDS.NEWSPCT  = 100.
            ELSE ASSIGN T-FUNDS.NEWvalue = round(ABS(T-FUNDS.DIFPCT) * ld_ptotal / 100,t-funds.FUNDdec)
                        T-FUNDS.NEWSPCT = ROUND(T-FUNDS.NEWvalue / T-FUNDS.PolAvailNow * 100,2).
        END.
        ELSE LD_TOTAL = LD_TOTAL + T-FUNDS.DIFPCT.
    END.
    IF LD_TOTAL <> 0 THEN DO:
       ASSIGN LC_FUND = ""
              LD_PCT  = 0
              LD_WORK = 0.
       FOR EACH T-FUNDS WHERE T-FUNDS.DIFPCT > 0:
           ASSIGN T-FUNDS.NEWPPCT = ROUND(T-FUNDS.DIFPCT / LD_TOTAL * 100,2).
           IF T-FUNDS.NEWPPCT > LD_PCT THEN ASSIGN LC_FUND = T-FUNDS.FUNDCODE
                                                   LD_PCT  = T-FUNDS.NEWPPCT.
           LD_WORK = LD_WORK + T-FUNDS.NEWPPCT.
       END.
       IF LD_WORK <> 0 AND LD_WORK <> 100 THEN DO:
          FOR EACH T-FUNDS WHERE T-FUNDS.FUNDCODE = LC_FUND:
              ASSIGN T-FUNDS.NEWPPCT = T-FUNDS.NEWPPCT + (100 - LD_WORK).
          END.
       END.
    END.

    FOR EACH T-FUNDS:
        IF T-FUNDS.NEWsPCT > 0 THEN ASSIGN PC_Sale = PC_Sale + "," + T-FUNDS.FUNDCODE + "=" + STRING(T-FUNDS.NEWsPCT).
        IF T-FUNDS.NEWPPCT > 0  THEN ASSIGN PC_Pur  = PC_Pur  + "," + T-FUNDS.FUNDCODE + "=" + STRING(T-FUNDS.NEWPPCT).
    END.
    ASSIGN PC_SALE = SUBSTR(PC_SALE,2)
           PC_PUR  = SUBSTR(PC_PUR,2).
RETURN "".
