/* Processe Order records to ORDTRN from ORDHDR and ORDDET Table 
*  Author: Antoine Jabbour  on 8/12/2001 */

DEFINE INPUT  PARAMETER PD_PRSSDATE AS DATE  NO-UNDO.
DEFINE INPUT  PARAMETER PC_STATUS   AS CHAR  NO-UNDO.
DEFINE INPUT  PARAMETER PC_FISCAL   AS CHAR  NO-UNDO.
DEFINE INPUT  PARAMETER PC_STATION  AS CHAR  NO-UNDO.
DEFINE INPUT  PARAMETER PI_ORDERNO  AS INT   NO-UNDO.
DEFINE INPUT  PARAMETER PI_ORDERSS  AS INT   NO-UNDO.
DEFINE INPUT  PARAMETER PL_SIMULATE AS LOG   NO-UNDO.
DEFINE OUTPUT PARAMETER PC_MSG      AS CHAR  NO-UNDO.

{incl\sysvar.i}

Define SHARED temp-table T-ORDTRN   no-undo LIKE ORDTRN.
Define SHARED temp-table T-ORDDET   no-undo LIKE ORDDET.
Define SHARED temp-table T-ORDPLACE no-undo LIKE ORDPLACE.
Define Buffer B-ORDDET FOR T-ORDDET.
Define Buffer B-PRODFUND FOR PRODFUND.
Define Buffer B-FUNDS    FOR FUNDS.
Define Buffer B-ordhdr   FOR ordhdr.

Define Var Lr_recdet     as recid no-undo.
Define Var Ld_rate       as dec   no-undo.
Define Var Ld_finrate    as dec   no-undo.
Define Var Ld_Currate    as dec   no-undo.
Define Var Ld_bal        as dec   no-undo.
Define Var Ld_unit       as dec   no-undo.
Define Var Ld_Amt        as dec   no-undo.
Define Var Ld_Amt_trns   as dec   no-undo.
Define Var Ld_Amt0       as dec   no-undo.
Define Var Ld_Amtfund    as dec   no-undo.
Define Var Ld_FeesAmt    as dec   no-undo.
Define Var Ld_feescom    as dec   no-undo.
DEFINE VAR LC_CUR        AS CHAR  NO-UNDO.
DEFINE VAR LD_VALDATE    AS DATE NO-UNDO.
Define Var Ld_remain_amt as dec   no-undo.
Define Var Ld_minunits   as dec   no-undo.
Define Var Ld_minvalue   as dec   no-undo.
Define Var Lc_feesstruc  as char  no-undo.
Define Var LD_NEWENTRY   as log   no-undo.
Define Var LL_SWPURFEES  as log   no-undo.
Define Var Li_ordno      as int   no-undo.
Define Var Li_seq        as int   no-undo.
Define Var Li_fdec       as int   no-undo.
Define Var Li_adec       as int   no-undo.
Define Var Lc_msg        as char  no-undo.
Define Var Lc_msg0       as char  no-undo.
Define Var Lc_ret        as char  no-undo.
Define Var Lc_work       as char  no-undo.
Define Var Lc_gnfund     as char  no-undo.
Define Var Li            as int  no-undo.
Define Var Ld_shortbal   as dec   no-undo.
Define Var LL_FROMOUT    as LOG   no-undo.
Define Var LL_FEESTRNS   as LOG   no-undo.
Define Var Lc_Gfcod      as char  no-undo.
Define Var Li_feespin    as INT   no-undo.

assign Ld_remain_amt = 0
       Li_seq = 0
       Li_ordno = 0 
       Li_fdec = 6
       Li_adec = 2
       Lc_msg = ""
       Lc_ret = "".

find first t-orddet no-lock NO-ERROR.
if not available t-orddet then do:
    FOR EACH ORDDET WHERE ORDDET.ORDDET_STATUS = PC_STATUS AND 
                          ORDDET.MinTrnDate <= PD_PRSSDATE and
                         (ORDdet.fiscal_year =  PC_FISCAL or PC_FISCAL = "") AND
                         (ORDDET.STATION_NO  =  PC_STATION or PC_STATION = "") AND
                         (ORDDET.Order_No    = PI_ORDERNO or PI_ORDERNO = 0) and
                         (ORDDET.Order_Seq   = PI_ORDERSS OR PI_ORDERSS = 0) use-index ordstatus NO-LOCK,
        EACH ORDHDR WHERE ORDHDR.fiscal_year = ORDdet.fiscal_year and
                          ORDHDR.STATION_NO =  ORDDET.STATION_NO AND
                          ORDHDR.Order_No = ORDDET.Order_No and
                          ORDHDR.ORDHDR_STATUS = "W" NO-LOCK 
                          BREAK by ORDdet.fiscal_year
                                by ORDDET.STATION_NO
                                BY ORDDET.Order_No
                                BY ORDDET.ORDER_SEQ:
        CREATE T-ORDDET.
        BUFFER-COPY ORDDET TO T-ORDDET no-error.
    END.
end.

if can-find(first t-orddet where t-ORDDET.ORDDET_STATUS <> PC_STATUS) THEN DO:
   assign Pc_msg = " At least one record has status <> Waiting ! Can not process !!! << Error >> ".
   assign lc_ret = "error".
   RETURN LC_RET.
end.

PROCSSGET:
FOR EACH T-ORDDET NO-LOCK USE-INDEX ORDDET,
    EACH ORDHDR WHERE ORDHDR.fiscal_year = T-ORDDET.fiscal_year and
                      ORDHDR.STATION_NO =  T-ORDDET.STATION_NO AND
                      ORDHDR.Order_No = T-ORDDET.Order_No and
                      ORDHDR.ORDHDR_STATUS = "W"  NO-LOCK 
                        BREAK by ordhdr.trns_type
                              by t-ORDdet.fiscal_year
                              by t-ORDDET.STATION_NO
                              BY t-ORDDET.Order_No
                              BY t-ORDDET.ORDER_SEQ:
                      
/*    IF T-ORDDET.MinTrnDate <> PD_PRSSDATE AND PC_STATUS = "W" THEN DO:
 *        assign Lc_msg0 = " Could not Process orders for more than one date: " +
 *                          string(T-ORDDET.MinTrnDate,"99/99/9999") + "  << Error >> ".
 *        if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
 *        assign lc_ret = "error".
 *        next.
 *     END.*/
    ASSIGN LD_VALDATE = TODAY. /* CHANGE IT TO MINTRNDATE IF NEEDED OR TO PD_PRSSDATE  */
    
    FIND FUNDS WHERE FUNDS.FundCode = t-ORDDET.FUNDCODE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE FUNDS THEN DO:
       assign Lc_msg0 = " Could Not Locate Fund Strategy: " + t-ORDDET.FUNDCODE.
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       Next.
    END.
    FIND CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.CUR_CODE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN DO:
       assign Lc_msg0 = " Could not find Currency Code: " + FUNDS.CUR_CODE.
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       Next.
    END.
    assign Li_adec = CURRENCY.Nbr_Dec.


    ASSIGN LL_FROMOUT   = (ORDHDR.TRNS_TYPE = "0")
           LL_FEESTRNS  = (ORDHDR.TRNS_TYPE = "2" or ORDHDR.TRNS_TYPE = "4" or 
                           SUBSTR(ORDHDR.ACC_KEY,1,3) = "#FA" OR SUBSTR(t-ORDDET.ALT_Acc_Key,1,3) = "#FA")
           LD_NEWENTRY  = false
           LL_SWPURFEES = FALSE
           Ld_remain_amt = 0.  /* get remaining from general a/c  */        

    FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = gc_fiscal   AND
                       FUNDBAL.PIN         = ORDHDR.PIN  AND 
                       FUNDBAL.ACC_KEY     = (IF LL_FROMOUT THEN "" ELSE ORDHDR.ACC_KEY) AND
                       FUNDBAL.Fundcode    = t-ORDDET.Fundcode NO-LOCK NO-ERROR.
    
    IF NOT AVAILABLE FUNDBAL THEN DO:
        CREATE FUNDBAL.
        ASSIGN FUNDBAL.Fiscal_Year = gc_fiscal
               FUNDBAL.PIN         = ORDHDR.PIN
               FUNDBAL.Acc_Key     = (IF LL_FROMOUT THEN "" ELSE ORDHDR.ACC_KEY)
               FUNDBAL.FundCode    = t-ORDDET.Fundcode
               FUNDBAL.Acc_CurCode = FUNDS.CUR_CODE
               FUNDBAL.Fees_Date   = TODAY.
        RELEASE FUNDBAL.
/*      /* JUST TO CREATE ACCOUNT BALLANCE RECORD IF DOES NOT EXIST */ 
 *       RUN INSUR\FUNDS\SETFUNDHOLD.P ("A",ORDHDR.PIN,(IF LL_FROMOUT THEN "" ELSE ORDHDR.ACC_KEY),
 *                                      t-ORDDET.Fundcode,FUNDS.CUR_CODE,TODAY,0).*/
      ASSIGN LD_NEWENTRY = true.
      FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = gc_fiscal   AND
                         FUNDBAL.PIN         = ORDHDR.PIN  AND 
                         FUNDBAL.ACC_KEY     = (IF LL_FROMOUT THEN "" ELSE ORDHDR.ACC_KEY) AND
                         FUNDBAL.Fundcode    = t-ORDDET.Fundcode NO-LOCK NO-ERROR.
    END.

    if first-of(ordhdr.trns_type) or first-of(t-ORDDET.Fiscal_year) or first-of(t-ORDDET.station_no) or
       first-of(t-ORDDET.Order_no) then assign LI_SEQ = 0.

    find fundrate where Fundrate.RateYear   = STRING(year(today),"9999") AND 
                        Fundrate.FundCode   = t-ORDDET.FUNDCODE AND
                        Fundrate.FundMonth  = month(today) no-lock no-error. 
    IF FUNDS.FundType <> "3"  AND 
       (NOT AVAILABLE FUNDRATE or (FUNDRATE.Updatd_Rate[DAY(today)] <> "Y" AND FUNDS.FUNDTYPE <> "1")) 
       THEN DO:
       assign Lc_msg0 = " Could Not Locate Fund Rates or rate not updated: " + t-ORDDET.FUNDCODE.
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       Next.
    END.    

    assign Lc_gnfund = "".
    IF NOT LL_FROMOUT AND NOT LL_FEESTRNS THEN DO:
       FIND PRODFUND WHERE PRODFUND.Product     = ORDHDR.PRODUCT AND 
                           PRODFUND.Str_No      = ORDHDR.prodstr AND
                           PRODFUND.FundCode    = t-ORDDET.FUNDCODE NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PRODFUND THEN DO:
          assign Lc_msg0 = " Could Not Locate Fund Strategy per Product: " + t-ORDDET.FUNDCODE + 
                 "- Product strategy: " + ORDHDR.PRODUCT + "-" + string(ORDHDR.prodstr).
          if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
          Next.
       END.
       IF ORDHDR.TRNS_TYPE = "8" THEN DO:
          assign LL_SWPURFEES  = PRODFUND.SwitchApplyAskFee.
       END.
       ASSIGN Lc_gnfund = "".
       RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,t-ORDDET.ACC_CURCODE,OUTPUT Lc_gnfund).
       IF Lc_gnfund = "" THEN DO:
          assign Lc_msg0 = " Could Not Locate Internal Account per Product and Currency: " +
                 " Product strategy: " + ORDHDR.PRODUCT + "-" + string(ORDHDR.prodstr) +
                 " - Currency: " + t-ORDDET.ACC_CURCODE.
          if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
          Next.
       END.
    END.
    else do:
       ASSIGN Lc_gnfund = "".
       RUN INSUR\FUNDS\GET_IA_FUND.P (t-ORDDET.FUNDCODE,0,t-ORDDET.ACC_CURCODE,OUTPUT Lc_gnfund).
       IF Lc_gnfund = "" THEN DO:
          assign Lc_msg0 = " Could Not Locate Internal Account per Product and Currency: " +
                 " Fund Code : " + t-ORDDET.FUNDCODE +
                 " - Currency: " + t-ORDDET.ACC_CURCODE.
          if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
          Next.
       END.
    end.
    
    ASSIGN Ld_Currate = 1
           ld_rate      = 1
           Ld_minunits  = 0 
           Ld_minvalue  = 0
           Lc_feesstruc = "".

    IF t-ORDDET.ORDDET_TYPE = "S" then 
       do:
            assign ld_rate = (IF FUNDS.FundType = "3" THEN 1 ELSE SBIDValue[DAY(today)]) 
                   Ld_unit = t-ORDDET.Orddet_Unit.
            if t-ORDDET.Orddet_Amount > 0 and Ld_unit = 0 then do:
               assign ld_unit = round(t-ORDDET.Orddet_Amount / ld_rate,li_fdec).
            end.
            assign Ld_amt  = 0
                   Ld_bal  = FUNDBAL.FD_PurUnit[14] -  FUNDBAL.FD_SalUnit[14].
            IF Ld_unit = 0  THEN DO:
               assign Lc_msg0 = " Invalid number of units for Sale: " + t-ORDDET.FUNDCODE + 
                      " A/c: " + ORDHDR.ACC_KEY  + "-" + " Pin: " + STRING(ORDHDR.PIN).
               if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
               NEXT.
            end.   
            IF Ld_bal < Ld_unit and not ll_fromout THEN DO:
               assign Lc_msg0 = " Fund Bal. Insuficient for Sale: " + t-ORDDET.FUNDCODE + 
                      " A/c: " + ORDHDR.ACC_KEY  + "-" + " Pin: " + STRING(ORDHDR.PIN).
               if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
               NEXT.
            end.   

            if available PRODFUND then assign Ld_minvalue  = PRODFUND.MinBidValue
                                              Lc_feesstruc = PRODFUND.BidFees.
            else  assign Ld_minvalue  = FUNDS.MinBidValue
                         Lc_feesstruc = FUNDS.BidFees.
       end.                               

    IF t-ORDDET.ORDDET_TYPE = "P" then 
       do:
            assign Ld_unit = 0
                   Ld_amt  = (IF t-ORDDET.Orddet_Amount <> 0 THEN t-ORDDET.Orddet_Amount + Ld_remain_amt ELSE 0)
                   ld_rate = (IF FUNDS.FundType = "3" THEN 1 ELSE SASKValue[DAY(today)]). 
            
            if ld_amt = 0 and t-orddet.ordorg_unit > 0 then do:
               ld_amt = round(t-orddet.ordorg_unit * ld_rate,li_adec).
            end.
                                   
            if ld_amt = 0 THEN DO:
/*               assign Lc_msg0 = " Invalid Amount for Purchase: " + t-ORDDET.FUNDCODE + 
 *                      " A/c: " + ORDHDR.ACC_KEY  + "-" + " Pin: " + STRING(ORDHDR.PIN).
 *                if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.*/
               NEXT.
            END.   
            assign ld_rate = (IF FUNDS.FundType = "3" THEN 1 ELSE SASKValue[DAY(today)]). 
            if available PRODFUND then assign Ld_minunits  = PRODFUND.MinASKUnits
                                              Lc_feesstruc = PRODFUND.ASKFees.
            else if LD_NEWENTRY then assign Ld_minunits  = FUNDS.EntMinBidValue /* WRING NAME SHOUKD  */
                                            Lc_feesstruc = FUNDS.EntBidFees.    /* BE EntMinASKValue */
            else assign Ld_minunits  = FUNDS.MinASKUnits
                        Lc_feesstruc = FUNDS.ASKFees.
       end.
       
    
    IF ORDHDR.TRNS_TYPE = "8" then DO:
       ASSIGN Ld_minunits  = 0 
              Ld_minvalue  = 0. 
       IF t-ORDDET.ORDDET_TYPE = "S" THEN 
          ASSIGN Lc_feesstruc = (IF AVAILABLE PRODFUND THEN PRODFUND.SWITCHFees ELSE FUNDS.SWITCHINGFees).
    END.
    
    IF FUNDS.FundType = "3" then assign ld_rate      = 1
                                        Ld_minunits  = 0
                                        Lc_feesstruc = ""
                                        Ld_minvalue  = 0.
    
    assign Ld_finrate = LD_RATE.
    
    IF t-ORDDET.ORDDET_TYPE = "S" THEN ASSIGN Ld_amt = ROUND(Ld_unit * Ld_finrate,Li_adec).

    assign Ld_Amtfund = Ld_amt
           Ld_feescom = 0
           Ld_FeesAmt = 0.
    IF LL_FROMOUT THEN DO:
         RUN INSUR\COMPUTEFEES.P (Ld_Amtfund,Lc_feesstruc,Li_adec,OUTPUT Ld_FeesAmt).
         Ld_FeesAmt = 0.
    END.
    ELSE IF LL_FEESTRNS THEN DO:
       ASSIGN Ld_feescom = t-orddet.orddet_feesadj.
    END.
    else RUN INSUR\COMPUTEDRGFEES.P (Ld_Amtfund,t-orddet.orddet_feesadj,Lc_feesstruc,Li_adec,OUTPUT Ld_FeesAmt,OUTPUT Ld_feescom).
    if return-value <> "" THEN DO:
       assign Lc_msg0 = "Invalid Fees Structure ? " + T-ORDDET.Fiscal_Year + "-" +
              T-ORDDET.Station_No + "-" + string(T-ORDDET.Order_No) + "-" + string(T-ORDDET.Order_Seq) +
              " Fund: " + T-ORDDET.FUNDCODE + " (" + return-value + ") ".
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       Next.
    END.         

    IF t-ORDDET.ORDDET_TYPE = "P" AND ORDHDR.TRNS_TYPE = "8" AND NOT LL_SWPURFEES 
       THEN ASSIGN Ld_FeesAmt = 0.

    ASSIGN Ld_amt     = MAX(Ld_amt - Ld_FeesAmt,0).

    IF t-ORDDET.ORDDET_TYPE = "P" THEN ASSIGN Ld_unit = round(Ld_amt / Ld_finrate,li_fdec)
                                              Ld_Amt0 = Ld_Amt
                                              Ld_amt  = ROUND(Ld_unit * Ld_finrate,Li_adec).
                                              /*Ld_remain_amt = ld_amt0 - ld_amt.*/
    IF Ld_Amt = 0 THEN DO:
       assign Lc_msg0 = "Fees Amount Greater than Amount ??? " + T-ORDDET.Fiscal_Year + "-" +
              T-ORDDET.Station_No + "-" + string(T-ORDDET.Order_No) + "-" + string(T-ORDDET.Order_Seq) +
              " Fund: " + T-ORDDET.FUNDCODE.
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       next.
    end.   
                                            
/*    IF Ld_Amt  < Ld_minvalue THEN do:
 *        assign Lc_msg0 = "Amount Less than Minimum Value! Fund: " + T-ORDDET.FUNDCODE.
 *        if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
 *        NEXT.
 *     end.   
 *     IF Ld_Unit < Ld_minunits THEN do:
 *        assign Lc_msg0 = "Number of Units Less than Minimum! Fund: " + T-ORDDET.FUNDCODE.
 *        if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
 *        NEXT.
 *     end.   */
    
    IF (t-ORDDET.ORDDET_TYPE = "S" and NOT LL_FROMOUT) OR 
       (t-ORDDET.ORDDET_TYPE = "P" and LL_FROMOUT)     Then ASSIGN Ld_Amt      = - Ld_Amt
                                                                   Ld_Unit     = - Ld_Unit
                                                                   Ld_FeesAmt  = - Ld_FeesAmt.
    assign Ld_Amt_trns = ld_amt.
    IF (t-ORDDET.ORDDET_TYPE = "S" and NOT LL_FROMOUT) OR 
       (t-ORDDET.ORDDET_TYPE = "P" and LL_FROMOUT)     Then assign Ld_Amt_trns = ld_amt + Ld_FeesAmt.

/*    assign Ld_Amt_trns = ld_amt.
 *     if t-ORDDET.ORDDET_TYPE = "S" and NOT LL_FROMOUT then assign Ld_Amt_trns = ld_amt + Ld_FeesAmt.*/
    
    assign Ld_shortbal = 0.
    
/*  IF FUNDS.FundType <> "3" THEN DO:
 *     IF (t-ORDDET.ORDDET_TYPE = "P" and NOT LL_FROMOUT ) OR 
 *        (t-ORDDET.ORDDET_TYPE = "S" and LL_FROMOUT     ) THEN DO:
 *        RUN allow_short (output Ld_shortbal).
 *        IF RETURN-VALUE <> "" THEN DO:
 *             assign Lc_msg0 = RETURN-VALUE.
 *             if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
 *             next. 
 *        END.
 *        IF ABS(Ld_unit) > Ld_shortbal THEN DO:
 *           assign Lc_msg0 = "Going Short more than allowed: " + " Fund: " + T-ORDDET.FUNDCODE.
 *             if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
 *             next. 
 *        END.
 *     END.
 *   END.*/

    ASSIGN Li_feespin = 0.
    RUN INSUR\FUNDS\GETBANKPIN.P (ORDHDR.ACC_KEY,ORDHDR.PIN, OUTPUT Li_feespin).
    IF RETURN-VALUE <> "" THEN ASSIGN Li_feespin = 0.
 
    ASSIGN Lr_recdet = RECID(T-ORDDET).
    FIND B-ORDDET WHERE RECID(B-ORDDET) = Lr_recdet EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    if not available B-orddet OR B-ORDDET.ORDDET_STATUS <> PC_STATUS then do:
       assign Lc_msg0 = " Could not find Order Detail any more ??? << Error >>".
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       assign lc_ret = "error".
       next.
    end.   
    
    IF LI_SEQ = 0 THEN do:
       FIND LAST ORDTRN WHERE ORDTRN.Ordtrn_Fiscal  = GC_FISCAL AND
                              ORDTRN.Ordtrn_STATION = GC_Station NO-LOCK NO-ERROR.
       assign LI_ORDNO = LI_ORDNO + 1.
       IF AVAILABLE ORDTRN then assign LI_ORDNO = ORDTRN.OrdTrn_No + LI_ORDNO.
    END.   

    create T-ORDTRN.
    assign LI_SEQ                  = li_seq + 1 
           T-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
           T-ORDTRN.Ordtrn_STATION = GC_Station
           T-ORDTRN.OrdTrn_No      = LI_ORDNO
           T-ORDTRN.OrdTrn_Seq     = LI_seq
           T-ORDTRN.Acc_Key        = ORDHDR.ACC_KEY
           T-ORDTRN.PIN            = ORDHDR.PIN
           T-ORDTRN.FUNDCODE       = t-ORDDET.FUNDCODE
           T-ORDTRN.VALUE_DATE     = LD_VALDATE
           T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
           T-ORDTRN.ORDTRN_UNIT    = Ld_Unit
           T-ORDTRN.ORDTRN_VALUE   = Ld_Amt_trns
           T-ORDTRN.ORDTRN_FEES    = (if LL_FROMOUT then 0 else abs(Ld_FeesAmt))
           T-ORDTRN.ORDTRN_ComRate = Ld_Feescom
           T-ORDTRN.OP_DATE        = TODAY
           T-ORDTRN.OrdTrn_recseq  = 0
           T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
           T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
           T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
           T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.

    IF LL_FEESTRNS THEN ASSIGN T-ORDTRN.ORDTRN_FEES    = ABS(T-ORDTRN.ORDTRN_VALUE).

    ASSIGN B-ORDDET.ORDDET_STATUS  = "P"
           B-ORDDET.OrdDet_SDate   = TODAY 
           b-orddet.OrdDet_Amount  = ABS(Ld_Amt) + abs(Ld_FeesAmt)
           B-ORDDET.OrdDet_Unit    = ABS(Ld_Unit)
           B-ORDDET.Order_Libelle  = B-ORDDET.Order_Libelle + " (" + trim(string(B-ORDDET.OrdDet_Unit)) +
                                     " units @ " + trim(string(Ld_rate)) + ")".
    RELEASE T-ORDTRN.
    
    create T-ORDTRN.
    assign LI_SEQ                  = li_seq + 1 
           T-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
           T-ORDTRN.Ordtrn_STATION = GC_Station
           T-ORDTRN.OrdTrn_No      = LI_ORDNO
           T-ORDTRN.OrdTrn_Seq     = LI_seq
           T-ORDTRN.Acc_Key        = t-ORDDET.ALT_Acc_Key
           T-ORDTRN.PIN            = 0
           T-ORDTRN.FUNDCODE       = t-ORDDET.FUNDCODE
           T-ORDTRN.VALUE_DATE     = LD_VALDATE
           T-ORDTRN.Acc_Curcode    = FUNDS.CUR_CODE
           T-ORDTRN.ORDTRN_UNIT    = - Ld_Unit
           T-ORDTRN.ORDTRN_VALUE   = - Ld_Amt 
           T-ORDTRN.ORDTRN_FEES    = (if not LL_FROMOUT then 0 else abs(Ld_FeesAmt))
           T-ORDTRN.ORDTRN_ComRate = Ld_Feescom
           T-ORDTRN.OP_DATE        = TODAY
           T-ORDTRN.OrdTrn_recseq  = 0
           T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
           T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
           T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
           T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.
    
    IF LL_FEESTRNS THEN ASSIGN T-ORDTRN.ORDTRN_FEES    = abs(T-ORDTRN.ORDTRN_VALUE).
    
    IF SUBSTR(t-ORDDET.ALT_Acc_Key,1,3) = "#FA" THEN DO:
        ASSIGN T-ORDTRN.PIN  = Li_feespin.
    END.
    
    RELEASE T-ORDTRN.
    
    IF Lc_gnfund <> "" and Lc_gnfund <> t-ORDDET.FUNDCODE then do:
        create T-ORDTRN.
        assign LI_SEQ                  = li_seq + 1 
               T-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
               T-ORDTRN.Ordtrn_STATION = GC_Station
               T-ORDTRN.OrdTrn_No      = LI_ORDNO
               T-ORDTRN.OrdTrn_Seq     = LI_seq
               T-ORDTRN.Acc_Key        = ORDHDR.ACC_KEY
               T-ORDTRN.PIN            = ORDHDR.PIN
               T-ORDTRN.FUNDCODE       = Lc_gnfund 
               T-ORDTRN.VALUE_DATE     = LD_VALDATE
               T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
               T-ORDTRN.ORDTRN_UNIT    = - Ld_Amt_trns
               T-ORDTRN.ORDTRN_VALUE   = - Ld_Amt_trns
               T-ORDTRN.ORDTRN_FEES    = 0
               T-ORDTRN.ORDTRN_ComRate = 0
               T-ORDTRN.OP_DATE        = TODAY
               T-ORDTRN.OrdTrn_recseq  = 0
               T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
               T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
               T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
               T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.
        
        IF LL_FEESTRNS THEN ASSIGN T-ORDTRN.ORDTRN_FEES     = ABS(T-ORDTRN.ORDTRN_VALUE)
                                   T-ORDTRN.ORDTRN_ComRate  = Ld_Feescom.
        RELEASE T-ORDTRN.

        create T-ORDTRN.
        assign LI_SEQ                  = li_seq + 1 
               T-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
               T-ORDTRN.Ordtrn_STATION = GC_Station
               T-ORDTRN.OrdTrn_No      = LI_ORDNO
               T-ORDTRN.OrdTrn_Seq     = LI_seq
               T-ORDTRN.Acc_Key        = ""             
               T-ORDTRN.PIN            = 0
               T-ORDTRN.FUNDCODE       = Lc_gnfund 
               T-ORDTRN.VALUE_DATE     = LD_VALDATE
               T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
               T-ORDTRN.ORDTRN_UNIT    = Ld_Amt_trns
               T-ORDTRN.ORDTRN_VALUE   = Ld_Amt_trns
               T-ORDTRN.ORDTRN_FEES    = 0
               T-ORDTRN.ORDTRN_ComRate = 0
               T-ORDTRN.OP_DATE        = TODAY
               T-ORDTRN.OrdTrn_recseq  = 0
               T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
               T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
               T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
               T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.

        IF LL_FEESTRNS THEN ASSIGN T-ORDTRN.ORDTRN_FEES     = ABS(T-ORDTRN.ORDTRN_VALUE)
                                   T-ORDTRN.ORDTRN_ComRate  = Ld_Feescom.

        RELEASE T-ORDTRN.
        
        if Ld_FeesAmt <> 0 then do:
              create T-ORDTRN.
              assign LI_SEQ                  = li_seq + 1 
                     T-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
                     T-ORDTRN.Ordtrn_STATION = GC_Station
                     T-ORDTRN.OrdTrn_No      = LI_ORDNO
                     T-ORDTRN.OrdTrn_Seq     = LI_seq
                     T-ORDTRN.Acc_Key        = ORDHDR.ACC_KEY
                     T-ORDTRN.PIN            = ORDHDR.PIN
                     T-ORDTRN.FUNDCODE       = Lc_gnfund 
                     T-ORDTRN.VALUE_DATE     = LD_VALDATE
                     T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
                     T-ORDTRN.ORDTRN_UNIT    = - abs(Ld_FeesAmt)
                     T-ORDTRN.ORDTRN_VALUE   = - abs(Ld_FeesAmt)
                     T-ORDTRN.ORDTRN_FEES    = abs(Ld_FeesAmt)
                     T-ORDTRN.ORDTRN_ComRate = Ld_Feescom
                     T-ORDTRN.OP_DATE        = TODAY
                     T-ORDTRN.OrdTrn_recseq  = 0
                     T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
                     T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
                     T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
                     T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.
              RELEASE T-ORDTRN.
      
              create T-ORDTRN.
              assign LI_SEQ                  = li_seq + 1 
                     T-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
                     T-ORDTRN.Ordtrn_STATION = GC_Station
                     T-ORDTRN.OrdTrn_No      = LI_ORDNO
                     T-ORDTRN.OrdTrn_Seq     = LI_seq
                     T-ORDTRN.Acc_Key        = "#FA_TRNS#"
                     T-ORDTRN.PIN            = Li_feespin
                     T-ORDTRN.FUNDCODE       = Lc_gnfund 
                     T-ORDTRN.VALUE_DATE     = LD_VALDATE
                     T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
                     T-ORDTRN.ORDTRN_UNIT    = abs(Ld_FeesAmt)
                     T-ORDTRN.ORDTRN_VALUE   = abs(Ld_FeesAmt)
                     T-ORDTRN.ORDTRN_FEES    = abs(Ld_FeesAmt)
                     T-ORDTRN.ORDTRN_ComRate = Ld_Feescom
                     T-ORDTRN.OP_DATE        = TODAY
                     T-ORDTRN.OrdTrn_recseq  = 0
                     T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
                     T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
                     T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
                     T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.

              
              RELEASE T-ORDTRN.
        end.
    end.
    RELEASE B-ORDDET.
 
    IF ORDHDR.TRNS_TYPE = "8" AND t-ORDDET.ORDDET_TYPE = "S" THEN DO: 
       FOR EACH B-ORDDET WHERE B-ORDDET.FISCAL_YEAR = ORDHDR.fiscal_year and
                               B-ORDDET.STATION_NO  = ORDHDR.STATION_NO  AND
                               B-ORDDET.Order_No    = ORDHDR.Order_No AND
                               B-ORDDET.ORDDET_STATUS <> "P" AND
                               B-ORDDET.ORDDET_TYPE = "P" EXCLUSIVE-LOCK:
           IF B-ORDDET.ORDORG_Amount = 0 THEN DO:
                ASSIGN B-ORDDET.ORDORG_Amount   = abs(Ld_AMT)
                       B-ORDDET.ORG_CURCODE     = t-ORDDET.ACC_CURCODE.
                IF B-ORDDET.ORG_CURCODE = B-ORDDET.ACC_CURCODE THEN 
                   ASSIGN B-ORDDET.ORDDET_Amount = ROUND(B-ORDDET.ORDORG_Amount * B-ORDDET.ORDDET_Perc / 100,Li_adec).
                ELSE ASSIGN B-ORDDET.OrdDet_Status = "U".
           END.
       END.
    END.

end. /* FOR EACH */

/*  Prepare summary for placement with fund manager */
IF PL_SIMULATE and lc_ret = "" AND PC_STATUS = "W" then DO:
   for each t-orddet WHERE T-ORDDET.ORDDET_STATUS = "P" no-lock,
       each funds where funds.fundcode = t-orddet.fundcode and FUNDS.FundType = "2" no-lock:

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
              T-ORDPLACE.ORDPLACE_Date        = PD_PRSSDATE
              Li                              = (IF t-orddet.orddet_Type = "P" then 1 else 2)
              T-ORDPLACE.ORDPLACE_Amounts[Li] = T-ORDPLACE.ORDPLACE_Amounts[Li] + T-orddet.OrdDet_Amount
              T-ORDPLACE.ORDPLACE_Units[Li]   = T-ORDPLACE.ORDPLACE_Units[Li]   + T-ORDDET.OrdDet_Unit.
       ASSIGN Li                              = (IF t-orddet.orddet_Type = "P" then 3 else 4).
       IF T-ORDDET.ORDORG_UNIT > 0 THEN 
             ASSIGN T-ORDPLACE.ORDPLACE_Units[Li]   = T-ORDPLACE.ORDPLACE_Units[Li] + T-ORDDET.ORDORG_UNIT.
       IF T-ORDDET.ORDORG_Amount > 0 THEN 
             assign T-ORDPLACE.ORDPLACE_Amounts[Li] = T-ORDPLACE.ORDPLACE_Amounts[Li] + T-orddet.OrdDet_Amount.

   end. 
   for each t-ordplace WHERE T-ORDPLACE.ORDPLACE_Status = "T" and
                             t-ORDPLACE.ordplace_no = 0 
                             use-index placebystat: 
       FIND FUNDS WHERE FUNDS.FundCode = t-ordplace.fundcode NO-LOCK NO-ERROR.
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
              LD_NEWENTRY   = true.
       FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = gc_fiscal   AND
                          FUNDBAL.PIN         = 0  AND 
                          FUNDBAL.ACC_KEY     = "" AND
                          FUNDBAL.Fundcode    = t-ordplace.fundcode
                          NO-LOCK NO-ERROR.
       IF AVAILABLE FUNDBAL THEN DO:
          ASSIGN Ld_bal = FUNDBAL.FD_PurUnit[14] -  FUNDBAL.FD_SalUnit[14] - FUNDBAL.FD_HoldUnit[14]
                 LD_NEWENTRY   = false.
       END.
       find fundrate where Fundrate.RateYear   = STRING(year(today),"9999") AND 
                           Fundrate.FundCode   = t-ordplace.fundcode AND
                           Fundrate.FundMonth  = month(today) no-lock no-error. 
       IF NOT AVAILABLE FUNDRATE or (FUNDRATE.Updatd_Rate[DAY(today)] <> "Y" AND FUNDS.FUNDTYPE <> "1") 
       THEN DO:
           assign Lc_msg0 = " Could Not Locate Fund Rates or rate not updated: " + t-ordplace.fundcode.
           if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
           assign lc_ret = "error".
           Next.
       END.
       assign Li_adec = CURRENCY.Nbr_Dec.
       ASSIGN T-ORDPLACE.Stock_Units_before = Ld_bal
              Ld_bal                 = abs(T-ORDPLACE.ORDPLACE_Units[1]) - 
                                       abs(T-ORDPLACE.ORDPLACE_Units[2]) - ld_bal.
       assign T-ORDPLACE.Required_trns  = (if ld_bal < 0 then "S" ELSE (if ld_bal > 0 then "P" ELSE ""))
              T-ORDPLACE.REQUIRED_Units = abs(ld_bal).
       ASSIGN LD_UNIT = T-ORDPLACE.Required_Units / MAX(FUNDS.OfferCoefficient,1)
              LD_UNIT = LD_UNIT * MAX(FUNDS.MAXFRACTION,1).
       IF TRUNCATE(LD_UNIT,0) <> LD_UNIT and T-ORDPLACE.Required_trns = "P" THEN 
               ASSIGN LD_UNIT = (TRUNCATE(LD_UNIT,0) + 1) / MAX(FUNDS.MAXFRACTION,1).
          ELSE ASSIGN LD_UNIT = TRUNCATE(LD_UNIT,0) / MAX(FUNDS.MAXFRACTION,1).
       ASSIGN T-ORDPLACE.Required_Part  = LD_UNIT
              T-ORDPLACE.REQUIRED_Units = T-ORDPLACE.Required_Part * MAX(FUNDS.OfferCoefficient,1).
       if T-ORDPLACE.Required_trns = "P" then assign Ld_rate = SASKValue[DAY(today)].
                                         else assign Ld_rate = SBIDValue[DAY(today)].
       assign T-ORDPLACE.REQUIRED_AMOUNTS = ROUND(T-ORDPLACE.REQUIRED_Units * Ld_rate,Li_adec)
              T-ORDPLACE.Placed_Part      = T-ORDPLACE.Required_Part.

       ASSIGN Ld_minunits  = FUNDS.MinBidUnits 
              Ld_minvalue  = FUNDS.MinBidValue. 
       
       if T-ORDPLACE.Required_trns = "P" then do:
          if LD_NEWENTRY or (FUNDBAL.FD_PurUnit[14] = 0 and FUNDBAL.FD_SalUnit[14] = 0)  
             then assign Ld_minunits  = FUNDS.EntMinBidUnits 
                         Ld_minvalue  = FUNDS.EntMinBidValue.
             else assign Ld_minunits  = FUNDS.MinAskUnits
                         Ld_minvalue  = FUNDS.MinAskValue.
       end.
       if T-ORDPLACE.Required_Part < Ld_minunits or  T-ORDPLACE.REQUIRED_AMOUNTS < Ld_minvalue then do:
          if T-ORDPLACE.Required_trns = "S" THEN assign T-ORDPLACE.Placed_Part = 0.
          ELSE DO:
            assign Ld_Amtfund = ROUND(Ld_minunits * MAX(FUNDS.OfferCoefficient,1) * Ld_rate,Li_adec).
            if Ld_AmtFund >= Ld_minvalue then assign T-ORDPLACE.Placed_Part = Ld_minunits.
            else do:
                  assign T-ORDPLACE.Placed_Amounts   = Ld_minvalue
                         T-ORDPLACE.Placed_Units     = ROUND(T-ORDPLACE.Placed_Amounts / Ld_rate,Li_fdec)
                         LD_UNIT = T-ORDPLACE.Placed_Units / MAX(FUNDS.OfferCoefficient,1)
                         LD_UNIT = LD_UNIT * MAX(FUNDS.MAXFRACTION,1).
                  IF TRUNCATE(LD_UNIT,0) <> LD_UNIT and T-ORDPLACE.Required_trns = "P" THEN 
                       ASSIGN LD_UNIT = (TRUNCATE(LD_UNIT,0) + 1) / MAX(FUNDS.MAXFRACTION,1).
                  ELSE ASSIGN LD_UNIT = TRUNCATE(LD_UNIT,0) / MAX(FUNDS.MAXFRACTION,1).
                  ASSIGN T-ORDPLACE.Placed_Part  = LD_UNIT.
            end.
          END.
       end.
       assign T-ORDPLACE.Placed_Units     = T-ORDPLACE.Placed_Part * MAX(FUNDS.OfferCoefficient,1)
              T-ORDPLACE.Placed_Amounts   = ROUND(T-ORDPLACE.Placed_Units * Ld_rate,Li_adec)
              T-ORDPLACE.Stock_Units_after = t-ordplace.Stock_Units_before - t-ordplace.ORDPLACE_Units[1] + 
                                             t-ordplace.ORDPLACE_Units[2] + 
                            (T-ORDPLACE.Placed_Units * (if t-ordplace.Required_Trns = "S" THEN - 1 ELSE 1)).
       assign Ld_Amtfund = ROUND(T-ORDPLACE.Stock_Units_after * Ld_rate,Li_adec).
       if (T-ORDPLACE.Stock_Units_after < 0 and not FUNDS.AllowShort) or  
          (abs(Ld_Amtfund) > FUNDS.ShortLimit and  FUNDS.AllowShort)  then do:
               assign T-ORDPLACE.Placed_Part       = 0
                      T-ORDPLACE.Placed_Units      = T-ORDPLACE.Placed_Part * MAX(FUNDS.OfferCoefficient,1)
                      T-ORDPLACE.Placed_Amounts    = ROUND(T-ORDPLACE.Placed_Units * Ld_rate,Li_adec)
                      T-ORDPLACE.Stock_Units_after = t-ordplace.Stock_Units_before - t-ordplace.ORDPLACE_Units[1] + 
                                                     t-ordplace.ORDPLACE_Units[2] + 
                           (T-ORDPLACE.Placed_Units * (if t-ordplace.Required_Trns = "S" THEN - 1 ELSE 1)).
          end.
    END.   
end.
IF NOT PL_SIMULATE and lc_ret = "" then DO:
   for each t-orddet WHERE T-ORDDET.ORDDET_STATUS = "P" no-lock,
       EACH b-ORDHDR WHERE b-ORDHDR.fiscal_year   = T-ORDdet.fiscal_year and
                           b-ORDHDR.STATION_NO    = T-ORDDET.STATION_NO AND
                           b-ORDHDR.Order_No      = T-ORDDET.Order_No and
                           b-ORDHDR.ORDHDR_STATUS = "W" NO-LOCK 
                           BREAK by b-ORDHDR.TRNS_TYPE
                                 by t-ORDDET.Fiscal_year
                                 by t-ORDDET.Station_no
                                 by t-ORDDET.Order_no
                                 by t-ORDDET.Order_SEQ:
        if first-of(b-ORDHDR.TRNS_TYPE) OR first-of(t-ORDDET.Fiscal_year) or first-of(t-ORDDET.station_no) or
           first-of(t-ORDDET.Order_no) then DO:
            assign li = 0.
            POSTING:
            do transaction
                    ON ERROR  UNDO POSTING, LEAVE POSTING
                    ON ENDKEY UNDO POSTING, LEAVE POSTING
                    ON STOP   UNDO POSTING, LEAVE POSTING
                    ON QUIT   UNDO POSTING, LEAVE POSTING:

                assign li = li + 1.
                FIND ORDHDR WHERE ORDHDR.Fiscal_Year      = T-ORDDET.Fiscal_Year and
                                    ORDHDR.Station_No     = T-ORDDET.Station_No  and
                                    ORDHDR.Order_No       = T-ORDDET.Order_No 
                                    EXCLUSIVE NO-WAIT NO-ERROR.
                IF NOT AVAILABLE ORDHDR THEN DO:
                   IF LOCKED ORDHDR THEN UNDO POSTING, RETRY.
                   ELSE DO:
                          assign Lc_msg0 = " Could not find Order Header any more: " + 
                                            t-ORDDET.Fiscal_Year + "-" + t-ORDDET.Station_No + "-" + 
                                            string(t-ORDDET.Order_No) + " << Error >> ".
                          if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
                          assign lc_ret = "error".
                          UNDO POSTING, LEAVE POSTING.
                        END.
                END.
 
/*                run updat_ordtrn.
 *                 IF RETURN-VALUE <> "" THEN DO:
 *                     assign lc_ret = "error".
 *                     UNDO POSTING, LEAVE POSTING.
 *                 end.    
 * */
                for each b-orddet where b-ORDDET.Fiscal_Year    = T-ORDDET.Fiscal_Year and
                                        b-ORDDET.Station_No     = T-ORDDET.Station_No  and
                                        B-ORDDET.Order_No       = T-ORDDET.Order_No AND
                                        B-ORDDET.ORDDET_STATUS  =  "P" NO-LOCK:
                     FIND ORDDET WHERE ORDDET.Fiscal_Year    = B-ORDDET.Fiscal_Year and
                                       ORDDET.Station_No     = B-ORDDET.Station_No  and
                                       ORDDET.Order_No       = B-ORDDET.Order_No    and
                                       ORDDET.Order_Seq      = B-ORDDET.Order_Seq 
                                       exclusive NO-WAIT no-error.
                     if not available orddet OR ORDDET.ORDDET_STATUS <> PC_STATUS THEN DO:
                        IF LOCKED ORDDET THEN UNDO POSTING, RETRY. 
                        ELSE do:
                             assign Lc_msg0 = " Could not find Order Detail any more : " + 
                                             B-ORDDET.Fiscal_Year + "-" + B-ORDDET.Station_No + "-" + 
                                             string(B-ORDDET.Order_No) + "-" + string(B-ORDDET.Order_Seq) +
                                              " << Error >> ".
                             if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
                             assign lc_ret = "error".
                             UNDO POSTING, LEAVE POSTING.
                        END.     
                     end.
                     buffer-copy b-orddet to orddet NO-ERROR.
                     IF ERROR-STATUS:ERROR THEN do:
                         assign Lc_msg0 = " Could not update order detail: " + 
                                         B-ORDDET.Fiscal_Year + "-" + B-ORDDET.Station_No + "-" + 
                                         string(B-ORDDET.Order_No) + "-" + string(B-ORDDET.Order_Seq) +
                                          " << Error >> ".
                        if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
                        assign lc_ret = "error".
                        UNDO POSTING, LEAVE POSTING.
                     end.
                     run updat_ordtrn.
                     IF RETURN-VALUE <> "" THEN DO:
                         assign lc_ret = "error".
                         UNDO POSTING, LEAVE POSTING.
                     end.    
                     IF ORDHDR.PRODUCT <> "" AND ORDDET.Orddet_type = "P" THEN DO:
                        ASSIGN Lc_Gfcod = "".
                        RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,ORDDET.ACC_CURCODE,
                                                       OUTPUT Lc_Gfcod).
                        IF Lc_Gfcod <> "" AND Lc_Gfcod <> ORDDET.FundCode THEN do:
                           Ld_amt0 = ORDDET.ORDDET_Amount.
                           RUN INSUR\FUNDS\SETFUNDHOLD.P("R",ORDHDR.PIN,ORDHDR.Acc_Key,Lc_Gfcod,
                                                         ORDDET.ACC_CURCODE,ORDDET.OrdDet_SDate,Ld_amt0).
                        end.
                     END.
                     IF ORDHDR.PRODUCT <> "" AND ORDDET.Orddet_type = "S" THEN DO:
                        ASSIGN Lc_Gfcod = "".
                        RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,ORDDET.ACC_CURCODE,
                                                       OUTPUT Lc_Gfcod).
                        IF ORDDET.FundCode <> Lc_Gfcod THEN DO:
                           RUN INSUR\FUNDS\SETFUNDHOLD.P("R",ORDHDR.PIN,ORDHDR.Acc_Key,ORDDET.FundCode,
                                                         ORDDET.ACC_CURCODE,ORDDET.OrdDet_SDate,ORDDET.ORDORG_UNIT).
                        END.
                        IF ORDHDR.TRNS_TYPE = "8" THEN DO:
                           RUN updat_switch.
                           IF RETURN-VALUE <> "" THEN DO:
                              assign lc_ret = "error".
                              UNDO POSTING, LEAVE POSTING.
                           end.    
                        END.
                     END.
                END.
/*                assign ordhdr.ordhdr_status = "Y"
 *                        ORDHDR.OrdHdr_SDATE  = TODAY.*/
                IF NOT CAN-FIND(FIRST ORDDET WHERE ORDDET.Fiscal_Year    = T-ORDDET.Fiscal_Year and
                                                   ORDDET.Station_No     = T-ORDDET.Station_No  and
                                                   ORDDET.Order_No       = T-ORDDET.Order_No AND 
                                                   ORDDET.ORDDET_STATUS  <> "P" NO-LOCK) THEN DO:
                   assign ordhdr.ordhdr_status = "P"
                          ORDHDR.OrdHdr_SDATE  = TODAY.
                END.
                RELEASE ORDHDR.
            end. /* TRANSACTION */
        END.  /* IF FIRST */
   end. /* FOR EACH */  
END.

if lc_msg <> "" then do:
   assign pc_msg = substring(lc_msg,2).
   assign lc_ret = "error".
   end.

RETURN Lc_ret.

Procedure allow_short:
    DEF output PARAMETER Ld_availbal AS dec NO-UNDO.
    def var ld_balf as dec no-undo.
    FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = ORDHDR.fiscal_year AND
                       FUNDBAL.PIN         = 0                  AND 
                       FUNDBAL.ACC_KEY     = ""                 AND
                       FUNDBAL.Fundcode    = t-ORDDET.Fundcode NO-LOCK NO-ERROR.
    if not available fundbal then return ("Could Not Locate the Balance of Fund: " + t-ORDDET.Fundcode).
    assign ld_balf = FUNDBAL.FD_PurUnit[14] - FUNDBAL.FD_SalUnit[14].
    if NOT LL_FROMOUT then do:
        assign ld_balf = ld_balf + (if funds.allowshort then funds.shortlimit else 0).
    end.
    for each T-ORDTRN where T-ORDTRN.pin = 0 and T-ORDTRN.FUNDCODE = t-ORDDET.FUNDCODE no-lock:
        assign ld_balf = ld_balf + T-ORDTRN.ORDTRN_UNIT.        
    end.
    assign Ld_availbal = ld_balf.
    return "".
end. 

Procedure updat_ordtrn:
POSTING_ORDTRN:
do transaction
        ON ERROR  UNDO POSTING_ORDTRN, RETURN "ERROR"
        ON ENDKEY UNDO POSTING_ORDTRN, RETURN "ERROR"
        ON STOP   UNDO POSTING_ORDTRN, RETURN "ERROR"
        ON QUIT   UNDO POSTING_ORDTRN, RETURN "ERROR":
    for each t-ordtrn where t-ORDTRN.Fiscal_year  = ORDDET.Fiscal_year  and 
                            t-ORDTRN.Station_no   = ORDDET.Station_no   and 
                            t-ORDTRN.Order_No     = ORDDET.Order_no     and
                            t-ORDTRN.Order_Seq    = ORDDET.Order_seq    no-lock:
        create ordtrn.
        buffer-copy t-ordtrn to ordtrn 
        ASSIGN ORDTRN.OrdTrn_recseq  = next-value(ordtrn_seq) no-error.
        IF ERROR-STATUS:ERROR THEN do:
           assign Lc_msg0 = " Could not create transaction: " + 
                             t-ORDTRN.OrdTrn_Fiscal + "-" + t-ORDTRN.OrdTrn_Station + "-" + 
                             string(t-ORDTRN.OrdTrn_No) + "-" + string(t-ORDTRN.OrdTrn_Seq) +
                            " << Error >> ".
           if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
           assign lc_ret = "error".
           UNDO POSTING_ORDTRN, RETURN "ERROR".
        end.
        run insur\funds\setfundbal.p (buffer ordtrn).
        IF RETURN-VALUE <> "" THEN DO:
           assign Lc_msg0 = " Could not update A/c Balance: " + 
                             T-ORDTRN.ACC_KEY + "-" + STRING(T-ORDTRN.PIN) + " << Error >> ".
           if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
           assign lc_ret = "error".
           UNDO POSTING_ORDTRN, RETURN "ERROR".
        END.
    END.
END.    
return "".
END PROCEDURE.

Procedure updat_switch:
POSTING_SWITCH:
do transaction
        ON ERROR  UNDO POSTING_SWITCH, RETURN "ERROR"
        ON ENDKEY UNDO POSTING_SWITCH, RETURN "ERROR"
        ON STOP   UNDO POSTING_SWITCH, RETURN "ERROR"
        ON QUIT   UNDO POSTING_SWITCH, RETURN "ERROR":

        find ordtrn where ORDTRN.Fiscal_year  = ORDDET.Fiscal_year  and 
                          ORDTRN.Station_no   = ORDDET.Station_no and 
                          ORDTRN.Order_No     = ORDDET.Order_no and
                          ORDTRN.Order_seq    = ORDDET.Order_seq and 
                          ordtrn.pin          = ordhdr.pin and
                          ordtrn.fundcode     = orddet.fundcode no-lock no-error.
        if available ordtrn then do:
           ASSIGN LD_AMT0 = abs(ordtrn.Ordtrn_value) - abs(ordtrn.Ordtrn_Fees)
                  LC_CUR  = ORDDET.ACC_CURCODE.
           IF Lc_Gfcod <> "" THEN do:
              RUN INSUR\FUNDS\SETFUNDHOLD.P("A",ORDHDR.PIN,ORDHDR.Acc_Key,Lc_Gfcod,
                                     ORDDET.ACC_CURCODE,ORDDET.OrdDet_SDate,Ld_amt0).
           end.
           FOR EACH ORDDET WHERE ORDDET.FISCAL_YEAR     = ORDHDR.fiscal_year and
                                 ORDDET.STATION_NO      = ORDHDR.STATION_NO  AND
                                 ORDDET.Order_No        = ORDHDR.Order_No    AND
                                 ORDDET.ORDDET_STATUS   <> "P" AND
                                 ORDDET.ORDDET_TYPE     = "P" EXCLUSIVE-LOCK:
               IF ORDDET.ORDORG_Amount = 0 THEN DO:
                  ASSIGN ORDDET.ORDORG_Amount = LD_AMT0
                         ORDDET.ORG_CURCODE   = LC_CUR.
                  IF ORDDET.ORG_CURCODE = ORDDET.ACC_CURCODE THEN 
                     ASSIGN ORDDET.ORDDET_Amount = ROUND(ORDDET.ORDORG_Amount * ORDDET.ORDDET_Perc / 100,Li_adec).
                  ELSE ASSIGN ORDDET.OrdDet_Status = "U".                       
               END.
            END.
        END.
END.
RETURN "".
END PROCEDURE.
