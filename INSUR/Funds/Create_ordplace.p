/*
Create ordplace table for  immediate processed orders 
Reina 
*/
DEF INPUT  PARAMETER PC_REF   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PI_REFNO AS INT  NO-UNDO.
{incl\sysvar.i}

DEF VAR LI AS INT NO-UNDO.
DEF VAR Lj AS INT NO-UNDO.
DEF VAR Lc_msg0     AS CHAR     NO-UNDO.
DEF VAR Lc_msg      AS CHAR     NO-UNDO.
DEF VAR lc_ret      AS CHAR     NO-UNDO.
DEF VAR Li_adec     AS INT      NO-UNDO.
DEF VAR Ld_UNIT     AS DEC      NO-UNDO. 
DEF VAR Ld_RATE     AS DEC      NO-UNDO. 
DEF VAR Ld_bal      AS DEC      NO-UNDO. 
DEF VAR Ld_bal0     AS DEC      NO-UNDO.
DEF VAR Ld_bal1     AS DEC      NO-UNDO.
DEF VAR LD_NEWENTRY AS LOG      NO-UNDO.
DEF VAR LD_VALDATE  AS DATE     INIT TODAY      NO-UNDO.

{INSUR\prod\alp\transactions\ULPTRANS.I}

DEFINE SHARED TEMP-TABLE T-ORDPLACE NO-UNDO LIKE ORDPLACE.

DEFINE BUFFER TT-ORDPLACE FOR T-ORDPLACE.
DEF BUFFER T-ORDDET FOR ORDDET.

ORDERING:
DO TRANSACTION 
   ON ERROR  UNDO ORDERING, RETURN "ERROR"
   ON ENDKEY UNDO ORDERING, RETURN "ERROR"
   ON STOP   UNDO ORDERING, RETURN "ERROR"
   ON QUIT   UNDO ORDERING, RETURN "ERROR":

   FIND LAST ORDPLACE NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ORDPLACE THEN LI = 1.
                             ELSE LI = ORDPLACE_NO + 1.
   assign lj = 1
          PI_REFNO = LI.
   /*
    FIND LAST ORDHDR WHERE ORDHDR.PIN     = B-POLCOM.INSPIN
                       AND ORDHDR.Acc_Key = (B-POLCOM.PRODUCT + "/" + TRIM(STRING(B-POLCOM.POLICY_NO)) + "/PRM")
                       AND ORDHDR.ORDER_DATE >= TODAY
                     NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ORDHDR THEN DO:
        MESSAGE "Not Available Order".
        RETURN "ERROR".
    END.
    */
    FIND ORDHDR WHERE ORDHDR.Fiscal_Year  = ENTRY(1,PC_REF,"-")
                  AND ORDHDR.Station_No   = ENTRY(2,PC_REF,"-")
                  AND ORDHDR.Order_No     = INT(ENTRY(3,PC_REF,"-"))
                NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ORDHDR THEN DO:
        /*MESSAGE "Not Available Order".*/
        ASSIGN PI_REFNO = 0.
        RETURN "".
    END.
    for each t-orddet WHERE T-ORDDET.Fiscal_Year   = ORDHDR.Fiscal_Year
                        AND T-ORDDET.Station_No    = ORDHDR.Station_No
                        AND T-ORDDET.Order_No      = ORDHDR.Order_No
                        /*AND T-ORDDET.ORDDET_STATUS = "P"*/ no-lock,
       each funds where funds.fundcode = t-orddet.fundcode 
                    and FUNDS.FundType = "2" 
                    and FUNDS.StatusCode = "" no-lock:
       find t-ordplace where t-ordplace.ordplace_status = "T" AND
                             t-ordplace.PIN             = FUNDS.FundSrcPIN AND 
                             T-ordplace.curcode         = t-orddet.acc_curcode and
                             t-ordplace.fundcode        = t-orddet.fundcode 
                             exclusive no-wait no-error.
       if not available t-ORDPLACE THEN DO:
          CREATE T-ORDPLACE.
          ASSIGN T-ORDPLACE.CurCode     = t-orddet.acc_curcode
                 T-ORDPLACE.FundCode    = t-orddet.fundcode 
                 T-ORDPLACE.ORDPLACE_Status = "T"
                 T-ORDPLACE.PIN         = FUNDS.FundSrcPIN. 
       END.
       ASSIGN T-ORDPLACE.ORDPLACE_SDate       = today
              T-ORDPLACE.ORDPLACE_Date        = TODAY
              Li                              = (IF t-orddet.orddet_Type = "P" then 1 else 2)
              T-ORDPLACE.ORDPLACE_Amounts[Li] = T-ORDPLACE.ORDPLACE_Amounts[Li] + T-orddet.OrdDet_Amount
              T-ORDPLACE.ORDPLACE_Units[Li]   = T-ORDPLACE.ORDPLACE_Units[Li]   + T-ORDDET.OrdDet_Unit.
       ASSIGN Li                              = (IF t-orddet.orddet_Type = "P" then 3 else 4).
       IF T-ORDDET.ORDORG_UNIT > 0 THEN 
             ASSIGN T-ORDPLACE.ORDPLACE_Units[Li]   = T-ORDPLACE.ORDPLACE_Units[Li] + T-ORDDET.ORDORG_UNIT.
       IF T-ORDDET.ORDORG_Amount > 0 THEN 
             assign T-ORDPLACE.ORDPLACE_Amounts[Li] = T-ORDPLACE.ORDPLACE_Amounts[Li] + T-orddet.OrdDet_Amount.
       /**/
       ASSIGN Ld_bal1 = abs(T-ORDPLACE.ORDPLACE_Units[1]) - abs(T-ORDPLACE.ORDPLACE_Units[2])
              Ld_bal0                       = Ld_bal1
              T-ORDPLACE.Required_trns  = (if ld_bal0 < 0 then "S" ELSE "P" )
              T-ORDPLACE.REQUIRED_Units = abs(ld_bal0)
              T-ORDPLACE.Placed_trns    =  T-ORDPLACE.Required_trns.

       ASSIGN LD_UNIT = T-ORDPLACE.Required_Units / MAX(FUNDS.OfferCoefficient,1)
              LD_UNIT = LD_UNIT * MAX(FUNDS.MAXFRACTION,1).

       ASSIGN T-ORDPLACE.Required_Part  = LD_UNIT
              T-ORDPLACE.REQUIRED_Units = T-ORDPLACE.Required_Part * MAX(FUNDS.OfferCoefficient,1).
       FIND CURRENCY WHERE CURRENCY.CUR_CODE = T-ORDDET.Acc_CurCode NO-LOCK NO-ERROR.
       IF AVAILABLE CURRENCY THEN ASSIGN Li_adec = CURRENCY.Nbr_Dec.
                             ELSE ASSIGN Li_adec = 2.
       FIND FIRST ORDTRN WHERE  ORDTRN.Fiscal_year = T-orddet.Fiscal_year
                            and ORDTRN.Station_no  = T-orddet.Station_no
                            and ORDTRN.Order_No    = T-orddet.Order_no
                            and ORDTRN.Order_SEQ   = T-orddet.Order_SEQ 
                            AND ORDTRN.FundCode    = T-ORDDET.FundCode
                          NO-LOCK NO-ERROR.
       IF AVAILABLE ORDTRN THEN ASSIGN LD_RATE = ORDTRN.OrdTrn_Rate.
       assign T-ORDPLACE.SBIDPVALUE       = LD_RATE
              T-ORDPLACE.SASKPVALUE       = LD_RATE
              T-ORDPLACE.REQUIRED_AMOUNTS = ROUND(T-ORDPLACE.REQUIRED_Units * Ld_rate,Li_adec)
              T-ORDPLACE.Placed_Part      = T-ORDPLACE.Required_Part
              T-ORDPLACE.Placed_Units     = T-ORDPLACE.Placed_Part * MAX(FUNDS.OfferCoefficient,1)
              T-ORDPLACE.Placed_Amounts   = ROUND(T-ORDPLACE.Placed_Units * Ld_rate,Li_adec)
              T-ORDPLACE.Stock_Units_after = t-ordplace.Stock_Units_before - t-ordplace.ORDPLACE_Units[1] + 
                                             t-ordplace.ORDPLACE_Units[2] + 
                            (T-ORDPLACE.Placed_Units * (if t-ordplace.Required_Trns = "S" THEN - 1 ELSE 1)).

       FIND ORDDET WHERE RECID(ORDDET) = RECID(T-ORDDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE ORDDET THEN UNDO ORDERING, RETURN "ERROR".
       ASSIGN ORDDET.ORDPLACE_NO = PI_REFNO.


   end. 
   /*
   for each t-ordplace WHERE T-ORDPLACE.ORDPLACE_Status = "T" and
                             t-ORDPLACE.ordplace_no = 0 
                             use-index placebystat: 
       FIND FUNDS WHERE FUNDS.FundCode = t-ordplace.fundcode 
                    and FUNDS.StatusCode = "" NO-LOCK NO-ERROR.
       IF NOT AVAILABLE FUNDS THEN DO:
          assign Lc_msg0 = " Could Not Locate Fund Strategy: " + t-ordplace.fundcode.
          if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
          assign lc_ret = "error".
          Next.
       END.
       FIND CURRENCY WHERE CURRENCY.Cur_Code = t-ordplace.CURCODE NO-LOCK NO-ERROR.
       IF NOT AVAILABLE CURRENCY THEN DO:
          assign Lc_msg0 = " Could not find Currency Code: " + t-ordplace.CURCODE.
          if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
          assign lc_ret = "error".          
          Next.
       END.
       assign Li_adec       = CURRENCY.Nbr_Dec
              Ld_bal        = 0
              Ld_bal0       = 0
              LD_NEWENTRY   = true.
       FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = gc_fiscal   AND
                          FUNDBAL.PIN         = 0  AND 
                          FUNDBAL.ACC_KEY     = "" AND
                          FUNDBAL.Fundcode    = t-ordplace.fundcode
                          NO-LOCK NO-ERROR.
       IF AVAILABLE FUNDBAL THEN DO:
          ASSIGN LD_NEWENTRY   = false.
          assign Ld_bal0 = ld_bal.
       END.
       find fundrate where Fundrate.RateYear   = STRING(year(LD_VALDATE),"9999") AND 
                           Fundrate.FundCode   = t-ordplace.fundcode AND
                           Fundrate.FundMonth  = month(LD_VALDATE) no-lock no-error. 
       IF NOT AVAILABLE FUNDRATE or (FUNDRATE.Updatd_Rate[DAY(LD_VALDATE)] <> "Y" AND FUNDS.FUNDTYPE <> "1") 
       THEN DO:
           assign Lc_msg0 = " Could Not Locate Fund Rates or rate not updated: " + t-ordplace.fundcode.
           if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
           assign lc_ret = "error".
           Next.
       END.
       assign Li_adec = CURRENCY.Nbr_Dec.
              Ld_bal1 = abs(T-ORDPLACE.ORDPLACE_Units[1]) - abs(T-ORDPLACE.ORDPLACE_Units[2]).
       ASSIGN T-ORDPLACE.Stock_Units_before = Ld_bal
              Ld_bal0                       = Ld_bal1 - ld_bal0.
       assign T-ORDPLACE.Required_trns  = (if ld_bal0 < 0 then "S" ELSE "P" )
              T-ORDPLACE.REQUIRED_Units = abs(ld_bal0).

       if not FUNDS.LiquidStock AND ld_bal1 > 0 and T-ORDPLACE.Required_trns = "S" 
          THEN assign T-ORDPLACE.REQUIRED_Units = 0.

       if not FUNDS.LiquidStock AND ld_bal1 < 0 
          THEN assign T-ORDPLACE.REQUIRED_Units = abs(ld_bal1)
                      T-ORDPLACE.Required_trns  = "S".

       assign T-ORDPLACE.Placed_trns  =  T-ORDPLACE.Required_trns.

       ASSIGN LD_UNIT = T-ORDPLACE.Required_Units / MAX(FUNDS.OfferCoefficient,1)
              LD_UNIT = LD_UNIT * MAX(FUNDS.MAXFRACTION,1).

       ASSIGN T-ORDPLACE.Required_Part  = LD_UNIT
              T-ORDPLACE.REQUIRED_Units = T-ORDPLACE.Required_Part * MAX(FUNDS.OfferCoefficient,1).
       if T-ORDPLACE.Required_trns = "P" then assign Ld_rate = SASKValue[DAY(LD_VALDATE)].
                                         else assign Ld_rate = SBIDValue[DAY(LD_VALDATE)].

       assign T-ORDPLACE.SBIDPVALUE       = ROUND(SBIDValue[DAY(LD_VALDATE)] * MAX(FUNDS.OfferCoefficient,1),7)
              T-ORDPLACE.SASKPVALUE       = ROUND(SASKValue[DAY(LD_VALDATE)] * MAX(FUNDS.OfferCoefficient,1),7)
              T-ORDPLACE.REQUIRED_AMOUNTS = ROUND(T-ORDPLACE.REQUIRED_Units * Ld_rate,Li_adec)
              T-ORDPLACE.Placed_Part      = T-ORDPLACE.Required_Part.


       assign T-ORDPLACE.Placed_Units     = T-ORDPLACE.Placed_Part * MAX(FUNDS.OfferCoefficient,1)
              T-ORDPLACE.Placed_Amounts   = ROUND(T-ORDPLACE.Placed_Units * Ld_rate,Li_adec)
              T-ORDPLACE.Stock_Units_after = t-ordplace.Stock_Units_before - t-ordplace.ORDPLACE_Units[1] + 
                                             t-ordplace.ORDPLACE_Units[2] + 
                            (T-ORDPLACE.Placed_Units * (if t-ordplace.Required_Trns = "S" THEN - 1 ELSE 1)).
    END. 
    */ 
   FIND FIRST T-ORDPLACE NO-LOCK NO-ERROR.
   IF NOT AVAILABLE T-ORDPLACE THEN ASSIGN PI_REFNO = 0.
   FOR EACH T-ORDPLACE NO-LOCK:
       FIND TT-ORDPLACE WHERE RECID(TT-ORDPLACE) = RECID(T-ORDPLACE) NO-WAIT NO-ERROR.
       CREATE ORDPLACE.
       buffer-copy T-ordplace to ordplace NO-ERROR.
       IF ERROR-STATUS:ERROR THEN do:
          message "could not place fund manager orders".
          UNDO ORDERING, RETURN "ERROR".
       end.
       assign ordplace.ordplace_no  = PI_REFNO
              ordplace.ordplace_seq = lj
              lj = lj + 1
              ordplace.ordplace_status = "P"
              ordplace.ordplace_sdate  = today.
   END.
END.
return "".
