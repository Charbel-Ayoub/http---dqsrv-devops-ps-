/* =======================================================================
      FILE: lib\GetCYRat.p
   PURPOSE: Get the Convert Rate between 2 currencies
              (based on Central Bank Rate) given the Date.
    AUTHOR: A. El-Khoury
==========================================================================*/
DEF input  PARAMETER Lc_cur1 AS char NO-UNDO.
DEF input  PARAMETER Lc_cur2 AS char NO-UNDO.
DEF input  PARAMETER Ld_date AS date NO-UNDO.
DEF output PARAMETER Ld_rate AS dec  NO-UNDO.
DEF output PARAMETER LI_dec  AS INT  NO-UNDO.

    assign ld_rate = 1.
    if lc_cur1 = lc_cur2 then ld_rate = 1.
    else do:
        if lc_cur1 <> "01" THEN DO:
            find cyrates where CYRATES.Fiscal_Year = string(year(Ld_date),"9999")
                           and CYRATES.Cur_Code = lc_cur1
                           and CYRATES.Cur_Month = month(ld_date) no-lock no-error.
            if not available cyrates  then do:
               return ("Invalid Currency Code or Currency rate not updated " + lc_cur1).
            end.
            assign ld_rate = CYRATES.Cur_Rate[day(ld_date)].
        END.
        ELSE assign ld_rate = 1.

        if lc_cur2 <> "01" THEN DO:
            find cyrates where CYRATES.Fiscal_Year = string(year(Ld_date),"9999")
                           and CYRATES.Cur_Code = lc_cur2
                           and CYRATES.Cur_Month = month(ld_date) no-lock no-error.
            if not available cyrates then do:
               return ("Invalid Currency Code or Currency rate not updated " + lc_cur2).
            end.
            assign ld_rate = round(ld_rate / CYRATES.Cur_Rate[day(ld_date)],10).
        END.
    end.
    assign LI_dec = 2.
    FIND CURRENCY WHERE CURRENCY.Cur_Code = Lc_cur2 NO-LOCK NO-ERROR.
    IF AVAILABLE CURRENCY THEN assign LI_dec = CURRENCY.Nbr_Dec.


RETURN "".

/* EOF lib\GetCYcvRat.p */
