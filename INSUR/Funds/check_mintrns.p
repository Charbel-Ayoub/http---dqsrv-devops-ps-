define input parameter p_ordno  as int  no-undo.
define input parameter p_pin    as int  no-undo.
define input parameter p_fund   as char no-undo.
{incl\sysvar.i}.

DEFINE SHARED TEMP-TABLE t-ordplace NO-UNDO LIKE ORDPLACE.


def var Ld_minunits as dec  no-undo.
def var Ld_minvalue as dec  no-undo.
def var Li_adec     as int  no-undo.
def var Li_fdec     as int  no-undo.
def var LD_NEWENTRY as log  no-undo.
def var Ld_Amtfund  as dec  no-undo.
def var Ld_rate     as dec  no-undo.
def var LD_UNIT     as dec  no-undo.
def var lc_msg      as char no-undo.

    assign lc_msg = "".
    find t-ordplace where t-ordplace.ordplace_no    = p_ordno and
                          t-ordplace.pin            = p_pin and
                          t-ordplace.fundcode       = p_fund 
                          no-wait no-error.
    if not available t-ordplace then return "Could Not find Order Placement record".
    find funds where funds.fundcode = t-ordplace.fundcode NO-LOCK NO-ERROR.
    IF NOT AVAILABLE FUNDS THEN 
       return " Could Not Locate Fund Strategy: " + t-ordplace.fundcode.
    FIND CURRENCY WHERE CURRENCY.Cur_Code = t-ordplace.CURCODE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN 
       return " Could not find Currency Code: " + t-ordplace.CURCODE.
    assign Li_adec       = CURRENCY.Nbr_Dec
           Li_fdec       = 6
           LD_NEWENTRY   = true.
    FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = gc_fiscal   AND
                          FUNDBAL.PIN         = 0  AND 
                          FUNDBAL.ACC_KEY     = "" AND
                          FUNDBAL.Fundcode    = t-ordplace.fundcode
                          NO-LOCK NO-ERROR.
    IF AVAILABLE FUNDBAL THEN ASSIGN LD_NEWENTRY   = false.
    find fundrate where Fundrate.RateYear   = STRING(year(today),"9999") AND 
                        Fundrate.FundCode   = t-ordplace.fundcode AND
                        Fundrate.FundMonth  = month(today) no-lock no-error. 
    IF NOT AVAILABLE FUNDRATE or (FUNDRATE.Updatd_Rate[DAY(today)] <> "Y" AND FUNDS.FUNDTYPE <> "1") 
       THEN return " Could Not Locate Fund Rates or rate not updated: " + t-ordplace.fundcode.
    if T-ORDPLACE.Placed_trns = "P" then assign Ld_rate = SASKValue[DAY(today)].
                                      else assign Ld_rate = SBIDValue[DAY(today)].

    ASSIGN Ld_minunits  = FUNDS.MinBidUnits 
           Ld_minvalue  = FUNDS.MinBidValue. 
    if T-ORDPLACE.Placed_trns = "P" then do:
       if LD_NEWENTRY or (FUNDBAL.FD_PurUnit[14] = 0 and FUNDBAL.FD_SalUnit[14] = 0)  
          then assign Ld_minunits  = FUNDS.EntMinBidUnits 
                      Ld_minvalue  = FUNDS.EntMinBidValue.
          else assign Ld_minunits  = FUNDS.MinAskUnits
                      Ld_minvalue  = FUNDS.MinAskValue.
    end.
    IF FUNDS.MAXFRACTION > 0 THEN DO:
       ASSIGN T-ORDPLACE.Placed_Part = TRUNCATE(T-ORDPLACE.Placed_Part * FUNDS.MAXFRACTION ,0) / FUNDS.MAXFRACTION.
    END.
    if T-ORDPLACE.Placed_Part < Ld_minunits or  T-ORDPLACE.Placed_AMOUNTS < Ld_minvalue then do:
       assign Ld_Amtfund = ROUND(Ld_minunits * MAX(FUNDS.OfferCoefficient,1) * Ld_rate,Li_adec).
       if Ld_AmtFund >= Ld_minvalue then assign T-ORDPLACE.Placed_Part = Ld_minunits.
       else do:
             assign T-ORDPLACE.Placed_Amounts   = Ld_minvalue
                    T-ORDPLACE.Placed_Units     = ROUND(T-ORDPLACE.Placed_Amounts / Ld_rate,Li_fdec)
                    LD_UNIT = T-ORDPLACE.Placed_Units / MAX(FUNDS.OfferCoefficient,1)
                    LD_UNIT = LD_UNIT * MAX(FUNDS.MAXFRACTION,1).
             IF TRUNCATE(LD_UNIT,0) <> LD_UNIT and T-ORDPLACE.Placed_trns = "P" THEN 
                  ASSIGN LD_UNIT = (TRUNCATE(LD_UNIT,0) + 1) / MAX(FUNDS.MAXFRACTION,1).
             ELSE ASSIGN LD_UNIT = TRUNCATE(LD_UNIT,0) / MAX(FUNDS.MAXFRACTION,1).
             ASSIGN T-ORDPLACE.Placed_Part  = LD_UNIT.
       end.
       assign lc_msg = (if T-ORDPLACE.Placed_trns = "P" THEN "Purchase " else "Sale ") + 
                       " of Fund " + t-ordplace.fundcode + " is under limit, the minimum is used instead".
    end.
    assign T-ORDPLACE.Placed_Units     = T-ORDPLACE.Placed_Part * MAX(FUNDS.OfferCoefficient,1)
           T-ORDPLACE.Placed_Amounts   = ROUND(T-ORDPLACE.Placed_Units * Ld_rate,Li_adec)
           T-ORDPLACE.Stock_Units_after = t-ordplace.Stock_Units_before - t-ordplace.ORDPLACE_Units[1] + 
                                          t-ordplace.ORDPLACE_Units[2] + 
                         (T-ORDPLACE.Placed_Units * (if t-ordplace.Placed_trns = "S" THEN - 1 ELSE 1)).

    assign Ld_Amtfund = ROUND(T-ORDPLACE.Stock_Units_after * Ld_rate,Li_adec).
    if (T-ORDPLACE.Stock_Units_after < 0 and not FUNDS.AllowShort) or  
       (T-ORDPLACE.Placed_trns = "S" and abs(Ld_Amtfund) > FUNDS.ShortLimit and
        FUNDS.AllowShort)  then do:
            assign T-ORDPLACE.Placed_Part       = 0
                   T-ORDPLACE.Placed_Units      = T-ORDPLACE.Placed_Part * MAX(FUNDS.OfferCoefficient,1)
                   T-ORDPLACE.Placed_Amounts    = ROUND(T-ORDPLACE.Placed_Units * Ld_rate,Li_adec)
                   T-ORDPLACE.Stock_Units_after = t-ordplace.Stock_Units_before - t-ordplace.ORDPLACE_Units[1] + 
                                                  t-ordplace.ORDPLACE_Units[2] + 
                        (T-ORDPLACE.Placed_Units * (if t-ordplace.Placed_trns = "S" THEN - 1 ELSE 1)).
       assign lc_msg = " Fund stock is under the allowed Limit, transaction is considered nill".
       end.

return lc_msg.
