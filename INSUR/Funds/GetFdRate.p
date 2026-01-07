/************************

     returns the fund rates.
*************************/
    def        parameter buffer b-funds for funds.
    def input  parameter pd_date as date no-undo.
    def output parameter pd_bid  as dec  no-undo.
    def output parameter pd_ask  as dec  no-undo.
    
    find fundrate where Fundrate.RateYear   = STRING(year(pd_date),"9999")
                    AND Fundrate.FundCode   = b-funds.fundcode
                    AND Fundrate.FundMonth  = month(pd_date) no-lock no-error. 
    IF b-FUNDS.FundType <> "3"  AND NOT AVAILABLE FUNDRATE THEN DO:
       return "1 - Fund Rate not found, Fund: " + b-funds.fundcode.
    end.

    IF b-FUNDS.FundType = "3" THEN assign pd_bid  = 1
                                          pd_ask  = 1. 
                              ELSE assign pd_bid  = SBIDValue[DAY(pd_date)]
                                          pd_ask  = SASKValue[DAY(pd_date)].
    
    IF b-FUNDS.FUNDTYPE = "2" AND FUNDRATE.Updatd_Rate[DAY(pd_date)] <> "Y" THEN DO:
       RETURN "2 - Rate Not Updated, Fund: " + b-funds.fundcode.
    END. 

return "".
