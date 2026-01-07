
/* Argument 
   {1} = "ONE" process one else process all
*/

/*  Parameters
    PD_PRSSDATE is used as operation date if entry 2 of PC_STATUS = "old"
    PC_STATUS   entry 2 might = "old"
                entry 1 = "W" if orders to be simulated or executed without placement
                entry 1 = "L" if orders to be executed after placement
                entry 1 = "G" if orders are only General Fund it will be changed to "W"
                entry 1 = "I" if orders are to be executed immediatly it will be changed to "W"
    PC_FISCAL   If a specific order detail to be processed                 
    PC_STATION  If a specific order detail to be processed                              
    PI_ORDERNO  If a specific order detail to be processed                              
    PI_ORDERSS  If a specific order detail to be processed                              
    PL_SIMULATE If to simulate only          
    PC_MSG      Return list of errors messages          
*/

DEFINE INPUT  PARAMETER PD_PRSSDATE AS DATE  NO-UNDO.
DEFINE INPUT  PARAMETER PC_STATUS   AS CHAR  NO-UNDO.
DEFINE INPUT  PARAMETER PC_FISCAL   AS CHAR  NO-UNDO.
DEFINE INPUT  PARAMETER PC_STATION  AS CHAR  NO-UNDO.
DEFINE INPUT  PARAMETER PI_ORDERNO  AS INT   NO-UNDO.
DEFINE INPUT  PARAMETER PI_ORDERSS  AS INT   NO-UNDO.
DEFINE INPUT  PARAMETER PL_SIMULATE AS LOG   NO-UNDO.
DEFINE OUTPUT PARAMETER PC_MSG      AS CHAR  NO-UNDO.

{incl\sysvar.i}

Define Buffer B-ORDDET FOR T-ORDDET.
Define Buffer B-FUNDS    FOR FUNDS.
Define Buffer B-ordhdr   FOR ordhdr.

Define temp-table To-Procs NO-UNDO
       FIELD Proc_type   AS CHAR FORMAT "X(2)"
       FIELD Fiscal_Year LIKE ordtrn.Fiscal_Year
       FIELD Station_No  LIKE ordtrn.Station_No
       FIELD Order_No    LIKE ordtrn.Order_No
       FIELD Order_Seq   LIKE ORDDET.Order_Seq
       FIELD MinTrnDate  LIKE ORDDET.MinTrnDate
       INDEX To-Procs Proc_type Fiscal_Year Station_No Order_No Order_Seq.

DEFINE VAR ll_onlygf     AS LOG   NO-UNDO.
Define Var Lr_recdet     as recid no-undo.
Define Var Ld_rate       as dec   no-undo.
Define Var Ld_Currate    as dec   no-undo.
Define Var Ld_bal        as dec   no-undo.
Define Var Ld_bal0       as dec   no-undo.
Define Var Ld_bal1       as dec   no-undo.
Define Var Ld_unit       as dec   no-undo.
Define Var Ld_Amt        as dec   no-undo.
Define Var Ld_ORGAmt     as dec   no-undo.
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
Define Var Li_ordno0     as int   no-undo.
Define Var Li_seq        as int   no-undo.
Define Var Li_fdec       as int   no-undo.
Define Var Li_adec       as int   no-undo.
Define Var Lc_msg        as char  no-undo.
Define Var Lc_msg0       as char  no-undo.
Define Var Lc_ret        as char  no-undo.
Define Var Lc_work       as char  no-undo.
Define Var Lc_gnfund     as char  no-undo.
Define Var Li            as int  no-undo.
Define Var LL_FROMOUT    as LOG   no-undo.
Define Var LL_FEESTRNS   as LOG   no-undo.
Define Var LL_RSKPRM     as LOG   no-undo.
Define Var ll_imediat    as LOG   no-undo.
Define Var Lc_Gfcod      as char  no-undo.
Define Var Li_feespin    as INT   no-undo.
Define Var LD_GLBOOKRATE AS DEC   NO-UNDO.
Define Var LD_WORK       AS DEC   NO-UNDO.
Define Var LD_TAX        AS DEC   NO-UNDO.
Define Var LD_TAXRATE    AS DEC   NO-UNDO.
Define Var LD_TODAY      AS DATE  NO-UNDO.
Define Var LC_GCFISCAL   AS CHAR  NO-UNDO.
Define Var Pc_prod       AS char NO-UNDO.
Define Var Pi_prodstr    AS int  NO-UNDO.
Define Var Lc_Dealfrq    AS CHAR NO-UNDO.
Define Var LD_MSG        AS CHAR NO-UNDO.
Define Var LL_ONE        AS LOG  NO-UNDO.
Define Var LL_old        AS LOG  NO-UNDO.

assign LL_One = ("{1}" = "ONE") 
       Ld_remain_amt = 0
       Li_seq = 0
       Li_ordno = 0 
       Li_ordno0 = 0 
       Li_fdec = 6
       Li_adec = 2
       Lc_msg = ""
       Lc_ret = ""
       LD_TODAY = TODAY
       LC_GCFISCAL = GC_FISCAL.

IF  num-entries(PC_STATUS) > 1 THEN do:
    IF ENTRY(2,PC_STATUS) = "OLD" THEN DO:
       ASSIGN ll_old      = TRUE
              LD_TODAY    = PD_PRSSDATE
              LC_GCFISCAL = STRING(YEAR(PD_PRSSDATE)).
    END.
    ASSIGN PC_STATUS = ENTRY(1,PC_STATUS).
END.

ASSIGN ll_imediat = (PC_STATUS = "I")
       ll_onlygf = (PC_STATUS = "G")
       PC_STATUS = (IF PC_STATUS = "G" THEN "W" ELSE PC_STATUS)
       PC_STATUS = (IF PC_STATUS = "I" THEN "W" ELSE PC_STATUS).

find first t-orddet no-lock NO-ERROR.
if not available t-orddet AND PC_FISCAL <> "" AND PC_STATION <> "" AND PI_ORDERNO <> 0 then do:
    FOR EACH ORDDET WHERE ORDdet.fiscal_year   = PC_FISCAL
                      AND ORDDET.STATION_NO    = PC_STATION
                      AND ORDDET.Order_No      = PI_ORDERNO
                      AND (ORDDET.Order_Seq    = PI_ORDERSS OR PI_ORDERSS = 0)
                      AND ORDDET.ORDDET_STATUS = PC_STATUS 
                      AND ORDDET.MinTrnDate   <= PD_PRSSDATE NO-LOCK,
        EACH ORDHDR WHERE ORDHDR.fiscal_year   = ORDDET.fiscal_year and
                          ORDHDR.STATION_NO    = ORDDET.STATION_NO AND
                          ORDHDR.Order_No      = ORDDET.Order_No and
                          ORDHDR.ORDHDR_STATUS = "W" NO-LOCK:
        CREATE T-ORDDET.
        BUFFER-COPY ORDDET TO T-ORDDET no-error.
    END.
end.

if can-find(first t-orddet where t-ORDDET.ORDDET_STATUS <> PC_STATUS) THEN DO:
   assign Pc_msg = " At least one record has status <> Waiting ! Can not process !!! << Error >> ".
   assign lc_ret = "error".
   RETURN LC_RET.
end.
FOR EACH T-ORDDET USE-INDEX ORDDET,
    EACH ORDHDR WHERE ORDHDR.fiscal_year = T-ORDDET.fiscal_year and
                      ORDHDR.STATION_NO =  T-ORDDET.STATION_NO AND
                      ORDHDR.Order_No = T-ORDDET.Order_No and
                      ORDHDR.ORDHDR_STATUS = "W"  NO-LOCK:
    IF ordhdr.trns_type = "0" AND T-ordDET.ORDDET_type = "S" THEN ASSIGN T-ORDDET.ORDTRN_FISCAL = "ZZ". 
    ELSE ASSIGN T-ORDDET.ORDTRN_FISCAL = ordhdr.trns_type + STRING(t-ORDDET.ORDER_SEQ).
END.
PROCSSGET:
FOR EACH T-ORDDET NO-LOCK USE-INDEX ORDDET,
    EACH ORDHDR WHERE ORDHDR.fiscal_year = T-ORDDET.fiscal_year and
                      ORDHDR.STATION_NO =  T-ORDDET.STATION_NO AND
                      ORDHDR.Order_No = T-ORDDET.Order_No and
                      ORDHDR.ORDHDR_STATUS = "W"  NO-LOCK 
                        BREAK by T-ORDDET.ORDTRN_FISCAL 
                              by t-ORDdet.fiscal_year
                              by t-ORDDET.STATION_NO
                              BY t-ORDDET.Order_No
                              BY t-ORDDET.ORDER_SEQ:
    ASSIGN LD_VALDATE = LD_TODAY. 
   
    if PC_STATUS = "L" THEN DO:
       FIND T-ORDPLACE WHERE T-ORDPLACE.FUNDCODE = T-ORDDET.FUNDCODE NO-LOCK NO-ERROR.
       IF AVAILABLE T-ORDPLACE AND T-ORDPLACE.RECEIVED_VDATE <> ? THEN 
          ASSIGN LD_VALDATE = T-ORDPLACE.RECEIVED_VDATE.
    END.
    
    FIND FUNDS WHERE FUNDS.FundCode = t-ORDDET.FUNDCODE 
                 and FUNDS.StatusCode = "" NO-LOCK NO-ERROR.
    IF NOT AVAILABLE FUNDS THEN DO:
       assign Lc_msg0 = " Could Not Locate Fund Strategy: " + t-ORDDET.FUNDCODE.
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       Next.
    END.
    if PC_STATUS <> "L" THEN DO:
       IF FUNDS.FundType <> "2" THEN ASSIGN LD_VALDATE = t-ORDDET.MinTrnDate. 
       ELSE IF NOT PL_SIMULATE  THEN ASSIGN LD_VALDATE = t-ORDDET.MinTrnDate.
    END.
    FIND CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.CUR_CODE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN DO:
       assign Lc_msg0 = " Could not find Currency Code: " + FUNDS.CUR_CODE.
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       Next.
    END.
    assign Li_adec = CURRENCY.Nbr_Dec.

    ASSIGN LL_FROMOUT   = (ORDHDR.TRNS_TYPE = "0")
           LL_RSKPRM    = (ORDHDR.TRNS_TYPE = "4")
           LL_FEESTRNS  = ((ORDHDR.TRNS_TYPE = "2" or 
                           SUBSTR(ORDHDR.ACC_KEY,1,3) = "#FA" OR SUBSTR(t-ORDDET.ALT_Acc_Key,1,3) = "#FA") 
                           AND NOT LL_RSKPRM)
           LD_NEWENTRY  = false
           LL_SWPURFEES = FALSE
           Ld_remain_amt = 0.  /* get remaining from general a/c  */        

    FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = LC_GCFISCAL   AND
                       FUNDBAL.PIN         = ORDHDR.PIN  AND 
                       FUNDBAL.ACC_KEY     = (IF LL_FROMOUT THEN "" ELSE ORDHDR.ACC_KEY) AND
                       FUNDBAL.Fundcode    = t-ORDDET.Fundcode NO-LOCK NO-ERROR.
    
    IF NOT AVAILABLE FUNDBAL THEN DO:
        RUN insur\funds\creat_fundbal.p (LC_GCFISCAL,ORDHDR.PIN,(IF LL_FROMOUT THEN "" ELSE ORDHDR.ACC_KEY),t-ORDDET.Fundcode).
        IF RETURN-VALUE <> "" THEN DO:
           assign Lc_msg0 = " Could not Create account: " + return-value.
           if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
           Next.
        END.
        ASSIGN LD_NEWENTRY = true.
        FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = LC_GCFISCAL   AND
                           FUNDBAL.PIN         = ORDHDR.PIN  AND 
                           FUNDBAL.ACC_KEY     = (IF LL_FROMOUT THEN "" ELSE ORDHDR.ACC_KEY) AND
                           FUNDBAL.Fundcode    = t-ORDDET.Fundcode NO-LOCK NO-ERROR.
    END.
    
    if FIRST-OF(T-ORDDET.ORDTRN_FISCAL) or first-of(t-ORDDET.Fiscal_year) or first-of(t-ORDDET.station_no) or
       first-of(t-ORDDET.Order_no) then assign LI_SEQ = 0.

    find fundrate where Fundrate.RateYear   = STRING(year(LD_VALDATE),"9999") AND 
                        Fundrate.FundCode   = t-ORDDET.FUNDCODE AND
                        Fundrate.FundMonth  = month(LD_VALDATE) no-lock no-error.
    IF FUNDS.FundType <> "3"  AND 
       (NOT AVAILABLE FUNDRATE or (FUNDRATE.Updatd_Rate[DAY(LD_VALDATE)] <> "Y" AND FUNDS.FUNDTYPE <> "1")) 
       THEN DO:
           assign Lc_msg0 = " 1 - Could Not Locate Fund Rates or rate not updated for date: " + t-ORDDET.FUNDCODE + STRING(LD_VALDATE,"99/99/9999").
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
    
    ASSIGN Ld_Currate   = 1
           ld_rate      = 1
           Ld_minunits  = 0 
           Ld_minvalue  = 0
           LD_TAX       = 0
           LD_GLBOOKRATE = 0
           LD_TAXRATE   = 0
           Lc_feesstruc = "".

    IF t-ORDDET.ORDDET_TYPE = "S" then 
       do:
            assign ld_rate = (IF FUNDS.FundType = "3" THEN 1 ELSE SBIDValue[DAY(LD_VALDATE)]) 
                   Ld_unit = t-ORDDET.Orddet_Unit
                   Ld_amt  = t-ORDDET.Orddet_Amount.
            if t-ORDDET.Orddet_Amount > 0 and Ld_unit = 0 then do:
               assign ld_unit = round(t-ORDDET.Orddet_Amount / ld_rate,li_fdec).
               if ld_unit = 0 and (LL_FEESTRNS OR LL_RSKPRM) then assign ld_unit = 0.000001.
            end.
            IF t-ORDDET.Orddet_Unit > 0 AND t-ORDDET.Orddet_Amount = 0 THEN DO:
               ASSIGN Ld_amt = ROUND(Ld_unit * ld_rate,Li_adec).
            END.
            IF NOT ll_imediat THEN DO:
                ASSIGN Ld_bal  = FUNDBAL.FD_PurUnit[14]  -  FUNDBAL.FD_SalUnit[14] - 
                                 FUNDBAL.FD_HoldUnit[14] + t-ORDDET.ORDORG_UNIT.
                IF Ld_bal < Ld_unit and not ll_fromout AND 
                   ORDHDR.TRNS_TYPE <> "5" AND ORDHDR.TRNS_TYPE <> "L" AND ORDHDR.TRNS_TYPE <> "W" THEN 
                   assign ld_unit = Ld_bal.
                IF Ld_unit <= 0  THEN NEXT.
                ASSIGN Ld_amt = ROUND(Ld_unit * ld_rate,Li_adec).
            END.
            IF ORDHDR.TRNS_TYPE = "8" then 
               ASSIGN Lc_feesstruc = (IF AVAILABLE PRODFUND THEN PRODFUND.SWITCHFees ELSE FUNDS.SWITCHINGFees).
            else do:
               ASSIGN Lc_feesstruc = (IF AVAILABLE PRODFUND THEN PRODFUND.BidFees ELSE FUNDS.BidFees).
            end.
            IF FUNDS.FundType = "3" then assign Lc_feesstruc = "".
       end.                               

    IF t-ORDDET.ORDDET_TYPE = "P" then 
       do:
            assign Ld_amt  = t-ORDDET.Orddet_Amount
                   Ld_unit = t-orddet.ordorg_unit
                   ld_rate = (IF FUNDS.FundType = "3" THEN 1 ELSE SASKValue[DAY(LD_VALDATE)]). 
            if t-orddet.ordorg_unit > 0 then do:
               assign ld_amt  = round(t-orddet.ordorg_unit * ld_rate,li_adec).
            end.
            if ld_amt = 0 THEN NEXT.
            ASSIGN Lc_feesstruc = (IF AVAILABLE PRODFUND   THEN PRODFUND.ASKFees ELSE FUNDS.ASKFees).
            IF ORDHDR.TRNS_TYPE = "8" AND NOT LL_SWPURFEES THEN ASSIGN Lc_feesstruc = "".
            IF FUNDS.FundType = "3" then assign Lc_feesstruc = "".
       end.
    
    assign Ld_feescom = 0
           Ld_FeesAmt = 0.
    
    IF LL_FEESTRNS THEN ASSIGN Ld_feescom = t-orddet.orddet_feesadj.

    IF NOT T-ORDDET.ORDDET_NOFEES AND NOT LL_FEESTRNS AND NOT LL_RSKPRM THEN DO:
        IF LL_FROMOUT or 
           (t-ORDDET.ORDDET_TYPE = "P" and t-ORDDET.Orddet_Amount > 0 and t-orddet.ordorg_unit > 0) THEN DO:
             if t-ORDDET.Orddet_Amount <> ld_amt then DO:
                IF t-ORDDET.ORDDET_TYPE = "P" THEN assign Ld_FeesAmt = t-ORDDET.Orddet_Amount - Ld_amt
                                                          Ld_amt     = t-ORDDET.Orddet_Amount.
                   ELSE assign Ld_FeesAmt = LD_AMT - t-ORDDET.Orddet_Amount.
             END.  
        END.
        else RUN INSUR\COMPUTEDRGFEES.P (Ld_Amt,t-orddet.orddet_feesadj,Lc_feesstruc,Li_adec,OUTPUT Ld_FeesAmt,OUTPUT Ld_feescom).
        if return-value <> "" THEN DO:
           assign Lc_msg0 = "Invalid Fees Structure ? " + T-ORDDET.Fiscal_Year + "-" +
                  T-ORDDET.Station_No + "-" + string(T-ORDDET.Order_No) + "-" + string(T-ORDDET.Order_Seq) +
                  " Fund: " + T-ORDDET.FUNDCODE + " (" + return-value + ") ".
           if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
           Next.
        END.         
    END.
    IF ABS(LD_FEESAMT) > ABS(LD_AMT) THEN DO:
       assign Lc_msg0 = "Invalid Fees Amount > Original Amount !" + T-ORDDET.Fiscal_Year + "-" +
                  T-ORDDET.Station_No + "-" + string(T-ORDDET.Order_No) + "-" + string(T-ORDDET.Order_Seq) +
                  " Fund: " + T-ORDDET.FUNDCODE.
           if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
           next.
    END.
    ASSIGN Ld_amt     = MAX(Ld_amt - Ld_FeesAmt,0).

    IF t-ORDDET.ORDDET_TYPE = "P" and t-ORDDET.Orddet_Amount = 0 then do:
       ASSIGN Ld_amt = Ld_amt + Ld_FeesAmt.
    end.
    else IF t-ORDDET.ORDDET_TYPE = "P" and t-ORDDET.Orddet_Amount > 0 and t-orddet.ordorg_unit = 0 then do:
         ASSIGN Ld_unit = round(Ld_amt / Ld_rate,li_fdec).
         /* must recompute the amount and the remaining amount */          
    end.
    IF Ld_Amt = 0 or Ld_unit = 0 THEN next.
    IF (t-ORDDET.ORDDET_TYPE = "S" and NOT LL_FROMOUT) OR 
       (t-ORDDET.ORDDET_TYPE = "P" and LL_FROMOUT)     Then ASSIGN Ld_Amt      = - Ld_Amt
                                                                   Ld_Unit     = - Ld_Unit
                                                                   Ld_FeesAmt  = - Ld_FeesAmt.
    assign Ld_Amt_trns = ld_amt.

    /* IF (t-ORDDET.ORDDET_TYPE = "S" and NOT LL_FROMOUT) OR 
       (t-ORDDET.ORDDET_TYPE = "P" and LL_FROMOUT)  Then assign Ld_Amt_trns = ld_amt + Ld_FeesAmt.*/
    
    IF t-ORDDET.ORDDET_TYPE = "S" Then assign Ld_Amt_trns = ld_amt + Ld_FeesAmt.

    ASSIGN Li_feespin = 0.
    RUN INSUR\FUNDS\GETBANKPIN.P (ORDHDR.ACC_KEY,ORDHDR.PIN, OUTPUT Li_feespin).
    IF RETURN-VALUE <> "" THEN ASSIGN Li_feespin = 0.
    
    /* GET GLOBAL BOOK RATE */

    RUN INSUR\FUNDS\GT_GLBOOKRATE.P(buffer ORDHDR, FUNDS.FUNDCODE, OUTPUT LD_GLBOOKRATE, OUTPUT LD_TAXRATE).
    IF RETURN-VALUE <> "" THEN DO:
       assign Lc_msg0 = " Could Not compute Global Book Rate: " + RETURN-VALUE.
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       Next.
    END. 

    ASSIGN Lr_recdet = RECID(T-ORDDET).
    FIND B-ORDDET WHERE RECID(B-ORDDET) = Lr_recdet EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    if not available B-orddet OR B-ORDDET.ORDDET_STATUS <> PC_STATUS then do:
       assign Lc_msg0 = " Could not find Order Detail any more ??? << Error >>".
       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
       assign lc_ret = "error".
       next.
    end.   
    
    IF LI_SEQ = 0 THEN do:
       FIND LAST ORDTRN WHERE ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL AND
                              ORDTRN.Ordtrn_STATION = GC_Station NO-LOCK NO-ERROR.
       assign LI_ORDNO0 = LI_ORDNO0 + 1.
       IF AVAILABLE ORDTRN then assign LI_ORDNO = ORDTRN.OrdTrn_No + LI_ORDNO0.
                           ELSE ASSIGN li_ordno = LI_ORDNO0.
    END.   

    create T-ORDTRN.
    assign LI_SEQ                  = li_seq + 1 
           T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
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
           T-ORDTRN.OrdTrn_Rate    = Ld_rate
           T-ORDTRN.ORDTRN_FEES    = (if LL_FROMOUT then - abs(Ld_FeesAmt) else abs(Ld_FeesAmt))
           T-ORDTRN.ORDTRN_ComRate = Ld_Feescom
           T-ORDTRN.OP_DATE        = LD_TODAY
           T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-1"
           T-ORDTRN.OrdTrn_recseq  = 0
           T-ORDTRN.ReferCode      = ORDHDR.ReferCode
           T-ORDTRN.SerialNo       = ORDHDR.SerialNo
           T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
           T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
           T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
           T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.

    IF LL_FEESTRNS THEN ASSIGN T-ORDTRN.ORDTRN_FEES    = ABS(T-ORDTRN.ORDTRN_VALUE).

    ASSIGN B-ORDDET.ORDDET_STATUS  = "P"
           B-ORDDET.OrdDet_SDate   = TODAY 
           b-orddet.OrdDet_Amount  = ABS(Ld_Amt) + abs(Ld_FeesAmt)
           B-ORDDET.OrdDet_Unit    = ABS(Ld_Unit).
           
    IF Lc_gnfund <> "" and Lc_gnfund <> t-ORDDET.FUNDCODE AND FUNDS.FundType = "2" then 
       assign B-ORDDET.Order_Libelle  = B-ORDDET.Order_Libelle + " (" + trim(string(B-ORDDET.OrdDet_Unit)) +
                                        " units @ " + trim(string(Ld_rate)) + ")".
    
    IF LD_GLBOOKRATE > 0 THEN DO:
       ASSIGN LD_WORK = ROUND(ABS(T-ORDTRN.ORDTRN_VALUE) * LD_GLBOOKRATE,2)
              T-ORDTRN.Added_Value = LD_WORK
              LD_TAX = ROUND(T-ORDTRN.Added_Value * LD_TAXRATE / 100,2)
              T-ORDTRN.TAX_AMOUNT = LD_TAX.
    END.
    RELEASE T-ORDTRN.
    create T-ORDTRN.
    assign LI_SEQ                  = li_seq + 1.

    assign T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
           T-ORDTRN.Ordtrn_STATION = GC_Station
           T-ORDTRN.OrdTrn_No      = LI_ORDNO
           T-ORDTRN.OrdTrn_Seq     = LI_seq
           T-ORDTRN.Acc_Key        = t-ORDDET.ALT_Acc_Key
           T-ORDTRN.PIN            = 0
           T-ORDTRN.FUNDCODE       = t-ORDDET.FUNDCODE
           T-ORDTRN.VALUE_DATE     = LD_VALDATE
           T-ORDTRN.Acc_Curcode    = FUNDS.CUR_CODE
           T-ORDTRN.ORDTRN_UNIT    = - Ld_Unit
           T-ORDTRN.ORDTRN_VALUE   = - Ld_Amt_trns /* Ld_Amt */
           T-ORDTRN.OrdTrn_Rate    = Ld_rate
           T-ORDTRN.ORDTRN_FEES    = (if not LL_FROMOUT then 0 else abs(Ld_FeesAmt))
           T-ORDTRN.ORDTRN_ComRate = 0 /*Ld_Feescom*/
           T-ORDTRN.OP_DATE        = LD_TODAY
           T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-2"
           T-ORDTRN.OrdTrn_recseq  = 0
           T-ORDTRN.ReferCode      = ORDHDR.ReferCode
           T-ORDTRN.SerialNo       = ORDHDR.SerialNo
           T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
           T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
           T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
           T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.
    
    /*IF LL_FEESTRNS THEN ASSIGN T-ORDTRN.ORDTRN_FEES    = abs(T-ORDTRN.ORDTRN_VALUE).*/
    
    IF SUBSTR(t-ORDDET.ALT_Acc_Key,1,3) = "#FA" THEN DO:
        ASSIGN T-ORDTRN.PIN  = Li_feespin.
    END.
    
    RELEASE T-ORDTRN.
    
    IF Lc_gnfund <> "" and Lc_gnfund <> t-ORDDET.FUNDCODE then do:
        create T-ORDTRN.
        assign LI_SEQ                  = li_seq + 1 
               T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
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
               T-ORDTRN.OrdTrn_Rate    = 1
               T-ORDTRN.ORDTRN_FEES    = 0
               T-ORDTRN.ORDTRN_ComRate = 0
               T-ORDTRN.OP_DATE        = LD_TODAY
               T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-3"
               T-ORDTRN.OrdTrn_recseq  = 0
               T-ORDTRN.ReferCode      = ORDHDR.ReferCode
               T-ORDTRN.SerialNo       = ORDHDR.SerialNo
               T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
               T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
               T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
               T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.
        
/*        IF LL_FEESTRNS THEN ASSIGN T-ORDTRN.ORDTRN_FEES     = ABS(T-ORDTRN.ORDTRN_VALUE)
                                   T-ORDTRN.ORDTRN_ComRate  = Ld_Feescom.*/
        RELEASE T-ORDTRN.
        create T-ORDTRN.
        assign LI_SEQ                  = li_seq + 1.

        assign T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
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
               T-ORDTRN.OrdTrn_Rate    = 1
               T-ORDTRN.ORDTRN_FEES    = 0
               T-ORDTRN.ORDTRN_ComRate = 0
               T-ORDTRN.OP_DATE        = LD_TODAY
               T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-4"
               T-ORDTRN.OrdTrn_recseq  = 0
               T-ORDTRN.ReferCode      = ORDHDR.ReferCode
               T-ORDTRN.SerialNo       = ORDHDR.SerialNo
               T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
               T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
               T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
               T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.

/*        IF LL_FEESTRNS THEN ASSIGN T-ORDTRN.ORDTRN_FEES     = ABS(T-ORDTRN.ORDTRN_VALUE)
                                   T-ORDTRN.ORDTRN_ComRate  = Ld_Feescom.*/

        RELEASE T-ORDTRN.
        
        IF LD_TAX > 0 THEN DO:
            create T-ORDTRN.
            assign LI_SEQ                  = li_seq + 1 
                   T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
                   T-ORDTRN.Ordtrn_STATION = GC_Station
                   T-ORDTRN.OrdTrn_No      = LI_ORDNO
                   T-ORDTRN.OrdTrn_Seq     = LI_seq
                   T-ORDTRN.Acc_Key        = ORDHDR.ACC_KEY /*(if not LL_FROMOUT then ORDHDR.ACC_KEY else "")*/
                   T-ORDTRN.PIN            = ORDHDR.PIN /*(if not LL_FROMOUT then ORDHDR.PIN else 0)*/
                   T-ORDTRN.FUNDCODE       = Lc_gnfund 
                   T-ORDTRN.VALUE_DATE     = LD_VALDATE
                   T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
                   T-ORDTRN.ORDTRN_UNIT    = - LD_TAX
                   T-ORDTRN.ORDTRN_VALUE   = - LD_TAX
                   T-ORDTRN.OrdTrn_Rate    = 1
                   T-ORDTRN.ORDTRN_FEES    = 0 /*abs(Ld_FeesAmt)*/
                   T-ORDTRN.ORDTRN_ComRate = 0 /*Ld_Feescom*/
                   T-ORDTRN.OP_DATE        = LD_TODAY
                   T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-9"
                   T-ORDTRN.OrdTrn_recseq  = 0
                   T-ORDTRN.ReferCode      = ORDHDR.ReferCode
                   T-ORDTRN.SerialNo       = ORDHDR.SerialNo
                   T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
                   T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
                   T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
                   T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.

            RELEASE T-ORDTRN.
            create T-ORDTRN.
            assign LI_SEQ                  = li_seq + 1.
            assign T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
                   T-ORDTRN.Ordtrn_STATION = GC_Station
                   T-ORDTRN.OrdTrn_No      = LI_ORDNO
                   T-ORDTRN.OrdTrn_Seq     = LI_seq
                   T-ORDTRN.Acc_Key        = "#FA_TAX#"
                   T-ORDTRN.PIN            = Li_feespin
                   T-ORDTRN.FUNDCODE       = Lc_gnfund 
                   T-ORDTRN.VALUE_DATE     = LD_VALDATE
                   T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
                   T-ORDTRN.ORDTRN_UNIT    = LD_TAX
                   T-ORDTRN.ORDTRN_VALUE   = LD_TAX
                   T-ORDTRN.OrdTrn_Rate    = 1
                   T-ORDTRN.ORDTRN_FEES    = 0 /*abs(Ld_FeesAmt)*/
                   T-ORDTRN.ORDTRN_ComRate = 0 /*Ld_Feescom*/
                   T-ORDTRN.OP_DATE        = LD_TODAY
                   T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-A"
                   T-ORDTRN.OrdTrn_recseq  = 0
                   T-ORDTRN.ReferCode      = ORDHDR.ReferCode
                   T-ORDTRN.SerialNo       = ORDHDR.SerialNo
                   T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
                   T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
                   T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
                   T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.


            RELEASE T-ORDTRN.

        END.
        
        if Ld_FeesAmt <> 0 then do:
              create T-ORDTRN.
              assign LI_SEQ                  = li_seq + 1 
                     T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
                     T-ORDTRN.Ordtrn_STATION = GC_Station
                     T-ORDTRN.OrdTrn_No      = LI_ORDNO
                     T-ORDTRN.OrdTrn_Seq     = LI_seq
                     T-ORDTRN.Acc_Key        = ORDHDR.ACC_KEY /*(if not LL_FROMOUT then ORDHDR.ACC_KEY else "")*/
                     T-ORDTRN.PIN            = ORDHDR.PIN /*(if not LL_FROMOUT then ORDHDR.PIN else 0)*/
                     T-ORDTRN.FUNDCODE       = Lc_gnfund 
                     T-ORDTRN.VALUE_DATE     = LD_VALDATE
                     T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
                     T-ORDTRN.ORDTRN_UNIT    = abs(Ld_FeesAmt) * (if not LL_FROMOUT then -1 else 1)
                     T-ORDTRN.ORDTRN_VALUE   = abs(Ld_FeesAmt) * (if not LL_FROMOUT then -1 else 1)
                     T-ORDTRN.OrdTrn_Rate    = 1
                     T-ORDTRN.ORDTRN_FEES    = 0 /*abs(Ld_FeesAmt)*/
                     T-ORDTRN.ORDTRN_ComRate = 0 /*Ld_Feescom*/
                     T-ORDTRN.OP_DATE        = LD_TODAY
                     T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-5"
                     T-ORDTRN.OrdTrn_recseq  = 0
                     T-ORDTRN.ReferCode      = ORDHDR.ReferCode
                     T-ORDTRN.SerialNo       = ORDHDR.SerialNo
                     T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
                     T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
                     T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
                     T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.
        
              RELEASE T-ORDTRN.
              create T-ORDTRN.
              assign LI_SEQ                  = li_seq + 1.
              assign T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
                     T-ORDTRN.Ordtrn_STATION = GC_Station
                     T-ORDTRN.OrdTrn_No      = LI_ORDNO
                     T-ORDTRN.OrdTrn_Seq     = LI_seq
                     T-ORDTRN.Acc_Key        = (if not LL_FROMOUT THEN "#FA_TRNS#" ELSE "#FA_F/M#")
                     T-ORDTRN.PIN            = Li_feespin
                     T-ORDTRN.FUNDCODE       = Lc_gnfund 
                     T-ORDTRN.VALUE_DATE     = LD_VALDATE
                     T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
                     T-ORDTRN.ORDTRN_UNIT    = abs(Ld_FeesAmt) * (if not LL_FROMOUT then 1 else -1)
                     T-ORDTRN.ORDTRN_VALUE   = abs(Ld_FeesAmt) * (if not LL_FROMOUT then 1 else -1)
                     T-ORDTRN.OrdTrn_Rate    = 1
                     T-ORDTRN.ORDTRN_FEES    = 0 /*abs(Ld_FeesAmt)*/
                     T-ORDTRN.ORDTRN_ComRate = 0 /*Ld_Feescom*/
                     T-ORDTRN.OP_DATE        = LD_TODAY
                     T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-6"
                     T-ORDTRN.OrdTrn_recseq  = 0
                     T-ORDTRN.ReferCode      = ORDHDR.ReferCode
                     T-ORDTRN.SerialNo       = ORDHDR.SerialNo
                     T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
                     T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
                     T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
                     T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.

              
              RELEASE T-ORDTRN.
        end.
        IF LL_RSKPRM THEN DO:
              create T-ORDTRN.
              assign LI_SEQ                  = li_seq + 1 
                     T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
                     T-ORDTRN.Ordtrn_STATION = GC_Station
                     T-ORDTRN.OrdTrn_No      = LI_ORDNO
                     T-ORDTRN.OrdTrn_Seq     = LI_seq
                     T-ORDTRN.Acc_Key        = ORDHDR.ACC_KEY 
                     T-ORDTRN.PIN            = ORDHDR.PIN 
                     T-ORDTRN.FUNDCODE       = Lc_gnfund 
                     T-ORDTRN.VALUE_DATE     = LD_VALDATE
                     T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
                     T-ORDTRN.ORDTRN_UNIT    = - abs(Ld_Amt_trns)
                     T-ORDTRN.ORDTRN_VALUE   = - abs(Ld_Amt_trns)
                     T-ORDTRN.OrdTrn_Rate    = 1
                     T-ORDTRN.ORDTRN_FEES    = 0
                     T-ORDTRN.ORDTRN_ComRate = 0
                     T-ORDTRN.OP_DATE        = LD_TODAY
                     T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-7"
                     T-ORDTRN.OrdTrn_recseq  = 0
                     T-ORDTRN.ReferCode      = ORDHDR.ReferCode
                     T-ORDTRN.SerialNo       = ORDHDR.SerialNo
                     T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
                     T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
                     T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
                     T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.
              RELEASE T-ORDTRN.

              create T-ORDTRN.
              assign LI_SEQ                  = li_seq + 1.
              assign T-ORDTRN.Ordtrn_Fiscal  = LC_GCFISCAL
                     T-ORDTRN.Ordtrn_STATION = GC_Station
                     T-ORDTRN.OrdTrn_No      = LI_ORDNO
                     T-ORDTRN.OrdTrn_Seq     = LI_seq
                     T-ORDTRN.Acc_Key        = "#FA_RSKP#"
                     T-ORDTRN.PIN            = 0
                     T-ORDTRN.FUNDCODE       = Lc_gnfund 
                     T-ORDTRN.VALUE_DATE     = LD_VALDATE
                     T-ORDTRN.Acc_Curcode    = t-ORDDET.ACC_CURCODE
                     T-ORDTRN.ORDTRN_UNIT    = abs(Ld_Amt_trns)
                     T-ORDTRN.ORDTRN_VALUE   = abs(Ld_Amt_trns)
                     T-ORDTRN.OrdTrn_Rate    = 1
                     T-ORDTRN.ORDTRN_FEES    = 0
                     T-ORDTRN.ORDTRN_ComRate = 0
                     T-ORDTRN.OP_DATE        = LD_TODAY
                     T-ORDTRN.ORDTRN_TYPE    = ORDHDR.TRNS_TYPE + "-8"
                     T-ORDTRN.OrdTrn_recseq  = 0
                     T-ORDTRN.ReferCode      = ORDHDR.ReferCode
                     T-ORDTRN.SerialNo       = ORDHDR.SerialNo
                     T-ORDTRN.FISCAL_YEAR    = t-ORDDET.FISCAL_YEAR
                     T-ORDTRN.STATION_NO     = t-ORDDET.STATION_NO
                     T-ORDTRN.ORDER_NO       = t-ORDDET.ORDER_NO
                     T-ORDTRN.ORDER_SEQ      = t-ORDDET.ORDER_SEQ.
              RELEASE T-ORDTRN.
        END.
    end.
    RELEASE B-ORDDET.
 
    IF ORDHDR.TRNS_TYPE = "8" AND t-ORDDET.ORDDET_TYPE = "S" THEN DO: 
       ASSIGN Ld_ORGAmt = 0.
       FOR EACH B-ORDDET WHERE B-ORDDET.FISCAL_YEAR = ORDHDR.fiscal_year and
                               B-ORDDET.STATION_NO  = ORDHDR.STATION_NO  AND
                               B-ORDDET.Order_No    = ORDHDR.Order_No AND
                               B-ORDDET.ORDDET_STATUS <> "P" AND
                               B-ORDDET.ORDDET_TYPE = "P" EXCLUSIVE-LOCK
                               BREAK BY B-ORDDET.FISCAL_YEAR
                                     BY B-ORDDET.STATION_NO
                                     BY B-ORDDET.Order_No
                                     BY B-ORDDET.Order_SEQ:
           IF LAST-OF(B-ORDDET.FISCAL_YEAR) OR LAST-OF(B-ORDDET.STATION_NO) OR 
              LAST-OF(B-ORDDET.Order_No) THEN ASSIGN LD_AMT0 = ABS(LD_AMT) - Ld_ORGAmt.
              ELSE ASSIGN LD_AMT0   = ROUND(ABS(LD_AMT) * B-ORDDET.ORDDET_Perc / 100,Li_adec)
                          Ld_ORGAmt = Ld_ORGAmt + LD_AMT0.
           IF B-ORDDET.ORDORG_Amount = 0 THEN DO:
                ASSIGN B-ORDDET.ORDORG_Amount   = abs(Ld_AMT0)
                       B-ORDDET.ORG_CURCODE     = t-ORDDET.ACC_CURCODE.
                IF B-ORDDET.ORG_CURCODE = B-ORDDET.ACC_CURCODE THEN 
                   ASSIGN B-ORDDET.ORDDET_Amount = abs(Ld_AMT0).
                ELSE ASSIGN B-ORDDET.OrdDet_Status = "U".

           END.
       END.
    END.

end. /* FOR EACH */

/*  Prepare summary for placement with fund manager */

IF NOT Ll_One AND PL_SIMULATE and lc_ret = "" AND PC_STATUS = "W" AND NOT ll_onlygf then DO:
   ASSIGN LD_VALDATE = LD_TODAY.
   for each t-orddet WHERE T-ORDDET.ORDDET_STATUS = "P" no-lock,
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
   /*
   FOR EACH funds where FUNDS.FundType = "2" 
                    and FUNDS.StatusCode = "" no-lock:
       find t-ordplace where t-ordplace.ordplace_status = "T" AND
                             t-ordplace.PIN             = FUNDS.FundSrcPIN AND 
                             T-ordplace.curcode         = funds.cur_code and
                             t-ordplace.fundcode        = funds.fundcode 
                             no-lock no-error.
        if not available t-ordplace then do:
            FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = LC_GCFISCAL   AND
                               FUNDBAL.PIN         = 0  AND 
                               FUNDBAL.ACC_KEY     = "" AND
                               FUNDBAL.Fundcode    = funds.fundcode
                               NO-LOCK NO-ERROR.
            IF not AVAILABLE FUNDBAL THEN DO:
                    CREATE FUNDBAL.
                    ASSIGN FUNDBAL.Fiscal_Year = LC_GCFISCAL
                           FUNDBAL.PIN         = 0
                           FUNDBAL.Acc_Key     = ""
                           FUNDBAL.FundCode    = FUNDS.Fundcode
                           FUNDBAL.Acc_CurCode = FUNDS.CUR_CODE
                           FUNDBAL.Fees_Date   = LD_TODAY.
                    RELEASE FUNDBAL.
                    FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = LC_GCFISCAL   AND
                                       FUNDBAL.PIN         = 0  AND 
                                       FUNDBAL.ACC_KEY     = "" AND
                                       FUNDBAL.Fundcode    = funds.fundcode
                                       NO-LOCK NO-ERROR.
            END. 
            ASSIGN Ld_bal = FUNDBAL.FD_PurUnit[14] -  FUNDBAL.FD_SalUnit[14] - FUNDBAL.FD_HoldUnit[14].
            /*if ld_bal = 0 or not FUNDS.LiquidStock then next.*/
            CREATE T-ORDPLACE.
            ASSIGN T-ORDPLACE.CurCode     = funds.cur_code
                   T-ORDPLACE.FundCode    = funds.fundcode 
                   T-ORDPLACE.ORDPLACE_Status = "T"
                   T-ORDPLACE.PIN         = FUNDS.FundSrcPIN
                   T-ORDPLACE.ORDPLACE_SDate       = today
                   T-ORDPLACE.ORDPLACE_Date        = PD_PRSSDATE.
        end.
   end.
   */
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
       FIND FUNDBAL WHERE FUNDBAL.FISCAL_YEAR = LC_GCFISCAL   AND
                          FUNDBAL.PIN         = 0  AND 
                          FUNDBAL.ACC_KEY     = "" AND
                          FUNDBAL.Fundcode    = t-ordplace.fundcode
                          NO-LOCK NO-ERROR.
       IF AVAILABLE FUNDBAL THEN DO:
          ASSIGN LD_NEWENTRY   = false.
                 /*Ld_bal = FUNDBAL.FD_PurUnit[14] -  FUNDBAL.FD_SalUnit[14] - FUNDBAL.FD_HoldUnit[14].*/
          /* if FUNDS.LiquidStock then */ assign Ld_bal0 = ld_bal.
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
       /*
       IF TRUNCATE(LD_UNIT,0) <> LD_UNIT and T-ORDPLACE.Required_trns = "P" THEN 
               ASSIGN LD_UNIT = (TRUNCATE(LD_UNIT,0) + 1) / MAX(FUNDS.MAXFRACTION,1).
          ELSE ASSIGN LD_UNIT = TRUNCATE(LD_UNIT,0) / MAX(FUNDS.MAXFRACTION,1).
       */
       ASSIGN T-ORDPLACE.Required_Part  = LD_UNIT
              T-ORDPLACE.REQUIRED_Units = T-ORDPLACE.Required_Part * MAX(FUNDS.OfferCoefficient,1).
       if T-ORDPLACE.Required_trns = "P" then assign Ld_rate = SASKValue[DAY(LD_VALDATE)].
                                         else assign Ld_rate = SBIDValue[DAY(LD_VALDATE)].

       assign T-ORDPLACE.SBIDPVALUE       = ROUND(SBIDValue[DAY(LD_VALDATE)] * MAX(FUNDS.OfferCoefficient,1),7)
              T-ORDPLACE.SASKPVALUE       = ROUND(SASKValue[DAY(LD_VALDATE)] * MAX(FUNDS.OfferCoefficient,1),7)
              T-ORDPLACE.REQUIRED_AMOUNTS = ROUND(T-ORDPLACE.REQUIRED_Units * Ld_rate,Li_adec)
              T-ORDPLACE.Placed_Part      = T-ORDPLACE.Required_Part.
       /*
       ASSIGN Ld_minunits  = FUNDS.MinBidUnits 
              Ld_minvalue  = FUNDS.MinBidValue. 
       
       if T-ORDPLACE.Required_trns = "P" then do:
          if LD_NEWENTRY or (FUNDBAL.FD_PurUnit[14] = 0 and FUNDBAL.FD_SalUnit[14] = 0)  
             then assign Ld_minunits  = FUNDS.EntMinBidUnits 
                         Ld_minvalue  = FUNDS.EntMinBidValue.
             else assign Ld_minunits  = FUNDS.MinAskUnits
                         Ld_minvalue  = FUNDS.MinAskValue.
       end.
       
       if T-ORDPLACE.Required_Part > 0 AND 
          (T-ORDPLACE.Required_Part < Ld_minunits or  T-ORDPLACE.REQUIRED_AMOUNTS < Ld_minvalue) then do:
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
       */
       assign T-ORDPLACE.Placed_Units     = T-ORDPLACE.Placed_Part * MAX(FUNDS.OfferCoefficient,1)
              T-ORDPLACE.Placed_Amounts   = ROUND(T-ORDPLACE.Placed_Units * Ld_rate,Li_adec)
              T-ORDPLACE.Stock_Units_after = t-ordplace.Stock_Units_before - t-ordplace.ORDPLACE_Units[1] + 
                                             t-ordplace.ORDPLACE_Units[2] + 
                            (T-ORDPLACE.Placed_Units * (if t-ordplace.Required_Trns = "S" THEN - 1 ELSE 1)).
    END.   
end.
IF NOT PL_SIMULATE and lc_ret = "" then DO:

   for each t-orddet WHERE T-ORDDET.ORDDET_STATUS = "P" no-lock,
       EACH b-ORDHDR WHERE b-ORDHDR.fiscal_year   = T-ORDdet.fiscal_year and
                           b-ORDHDR.STATION_NO    = T-ORDDET.STATION_NO AND
                           b-ORDHDR.Order_No      = T-ORDDET.Order_No and
                           b-ORDHDR.ORDHDR_STATUS = "W" NO-LOCK 
                           BREAK BY T-ORDDET.ORDTRN_FISCAL 
                                 by t-ORDDET.Fiscal_year
                                 by t-ORDDET.Station_no
                                 by t-ORDDET.Order_no
                                 by t-ORDDET.Order_SEQ:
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
 
                find b-orddet where b-ORDDET.Fiscal_Year    = T-ORDDET.Fiscal_Year and
                                        b-ORDDET.Station_No     = T-ORDDET.Station_No  and
                                        B-ORDDET.Order_No       = T-ORDDET.Order_No AND
                                        b-ORDDET.Order_Seq      = t-ORDDET.Order_Seq and
                                        B-ORDDET.ORDDET_STATUS  =  "P" NO-LOCK no-error.
                if available b-orddet then do:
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
                                             "-" + (if available orddet then ORDDET.ORDDET_STATUS else " ") + 
                                             "-" + " << Error >> ".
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
                        IF RETURN-VALUE <> "" THEN DO:
                            assign lc_ret = "error".
                            UNDO POSTING, LEAVE POSTING.
                        end.    
                     END.
                END.
                IF NOT CAN-FIND(FIRST ORDDET WHERE ORDDET.Fiscal_Year    = T-ORDDET.Fiscal_Year and
                                                   ORDDET.Station_No     = T-ORDDET.Station_No  and
                                                   ORDDET.Order_No       = T-ORDDET.Order_No AND 
                                                   ORDDET.ORDDET_STATUS  <> "P" NO-LOCK) THEN DO:
                    IF ordhdr.ordhdr_status <> "P" THEN DO:
                       ASSIGN ordhdr.ordhdr_status = "P"
                              ORDHDR.OrdHdr_SDATE  = TODAY.
                       FIND To-Procs WHERE To-procs.Proc_type   = "P"                 AND 
                                           To-Procs.Fiscal_Year = ORDHDR.Fiscal_Year  AND
                                           To-Procs.Station_No  = ORDHDR.Station_No   AND
                                           To-Procs.Order_No    = ORDHDR.Order_No     AND 
                                           To-Procs.Order_Seq   = T-ORDDET.Order_Seq  NO-LOCK NO-ERROR.    
                       IF NOT AVAIL To-Procs THEN DO:
                           CREATE To-Procs.
                           ASSIGN To-procs.Proc_type   = "P"
                                  To-Procs.Fiscal_Year = ORDHDR.Fiscal_Year  
                                  To-Procs.Station_No  = ORDHDR.Station_No   
                                  To-Procs.Order_No    = ORDHDR.Order_No
                                  To-Procs.Order_Seq   = T-ORDDET.Order_Seq
                                  To-Procs.MinTrnDate  = LD_TODAY.    
                       END.
                    END.
                END.
                RELEASE ORDHDR.
            end. /* TRANSACTION */
   end. /* FOR EACH */  
   IF lc_ret = "" THEN DO:
       FOR EACH To-procs NO-LOCK:
           IF To-procs.Proc_type = "P" THEN DO:
               RUN INSUR\FUNDS\PROCSTRANS.P (To-Procs.Fiscal_Year,To-Procs.Station_No,To-Procs.Order_No).
               IF RETURN-VALUE <> "" THEN DO:
                   assign Lc_msg0 = " Could not Proccess Transaction in (PROCSTRANS): " + 
                                   To-Procs.Fiscal_Year + "-" + To-Procs.Station_No + "-" + 
                                   string(To-Procs.Order_No) + " << Error >> " + RETURN-VALUE.
                  if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
                  assign lc_ret = "error".
                  RUN NOP.
               END.
           END.
           IF To-procs.Proc_type = "S" THEN DO:
                /* CHECK IF WE MUST SEND PC_STATUS INSTEAD OF "W" */
                RUN INSUR\FUNDS\PROCESSORDER-one.P(To-Procs.MinTrnDate,"W",To-Procs.Fiscal_Year ,To-Procs.Station_No,
                                                   To-Procs.Order_No,To-Procs.Order_Seq,FALSE, OUTPUT LD_MSG).
                IF RETURN-VALUE <> "" OR LD_MSG <> "" THEN DO:
                   ASSIGN Lc_msg0 =  "Error Processing Current Account Order: " + ld_msg.
                   IF LOOKUP(lc_msg0,lc_msg,chr(10)) = 0 THEN ASSIGN lc_msg = Lc_msg + chr(10) + lc_msg0.
                   ASSIGN lc_ret = "error".
                   RUN NOP.
                END.
           END.
       END.
   END.
END.

if lc_msg <> "" then do:
   assign pc_msg = substring(lc_msg,2).
   assign lc_ret = "error".
END.

RETURN Lc_ret.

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
                            t-ORDTRN.Order_Seq    = ORDDET.Order_seq    :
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
        run insur\funds\CreateAlpCom.p (buffer ordtrn).
        IF RETURN-VALUE <> "" THEN DO:
           assign Lc_msg0 = " Could not update A/c Commission: " + 
                             T-ORDTRN.ACC_KEY + "-" + STRING(T-ORDTRN.PIN) + " << Error >> ".
           if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
           assign lc_ret = "error".
           UNDO POSTING_ORDTRN, RETURN "ERROR".
        END.

        ASSIGN t-ordtrn.ordtrn_br_value = ordtrn.ordtrn_br_value.
    END.
END.    
return "".
END PROCEDURE.

Procedure updat_switch:
DEF VAR LD_AMT1     AS DEC NO-UNDO.
DEF VAR LD_ADD      AS DEC NO-UNDO.
DEF VAR LD_ADD_VAL  AS DEC NO-UNDO.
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
                          ordtrn.fundcode     = orddet.fundcode
                          no-wait no-error.
        if available ordtrn then do:
           ASSIGN LD_AMT0    = abs(ordtrn.Ordtrn_value) - abs(ordtrn.Ordtrn_Fees)
                  LC_CUR     = ORDDET.ACC_CURCODE
                  LD_ADD_VAL = 0.
           IF Lc_Gfcod <> "" THEN do:
              RUN INSUR\FUNDS\SETFUNDHOLD.P("A",ORDHDR.PIN,ORDHDR.Acc_Key,Lc_Gfcod,
                                     ORDDET.ACC_CURCODE,ORDDET.OrdDet_SDate,Ld_amt0).
           end.
           ASSIGN Ld_ORGAmt = 0.
           FOR EACH ORDDET WHERE ORDDET.FISCAL_YEAR     = ORDHDR.fiscal_year and
                                 ORDDET.STATION_NO      = ORDHDR.STATION_NO  AND
                                 ORDDET.Order_No        = ORDHDR.Order_No    AND
                                 ORDDET.ORDDET_STATUS   <> "P" AND
                                 ORDDET.ORDDET_TYPE     = "P" EXCLUSIVE-LOCK
                                 BREAK BY ORDDET.FISCAL_YEAR
                                       BY ORDDET.STATION_NO
                                       BY ORDDET.Order_No
                                       BY ORDDET.Order_SEQ:
               IF LAST-OF(ORDDET.FISCAL_YEAR) OR LAST-OF(ORDDET.STATION_NO) OR 
                  LAST-OF(ORDDET.Order_No) THEN ASSIGN LD_AMT1 = ABS(LD_AMT0) - Ld_ORGAmt.
                  ELSE ASSIGN LD_AMT1   = ROUND(ABS(LD_AMT0) * ORDDET.ORDDET_Perc / 100,Li_adec)
                              Ld_ORGAmt = Ld_ORGAmt + LD_AMT1.
               IF ORDDET.ORDORG_Amount = 0 THEN DO:
                  ASSIGN ORDDET.ORDORG_Amount = LD_AMT1
                         ORDDET.ORG_CURCODE   = LC_CUR.
                  IF ORDDET.ORG_CURCODE = ORDDET.ACC_CURCODE THEN 
                     ASSIGN ORDDET.ORDDET_Amount = LD_AMT1.
                  ELSE ASSIGN ORDDET.OrdDet_Status = "U".
               END.
               RUN GET_DealFrq(ORDDET.FundCode,OUTPUT lc_dealfrq).
                IF Lc_Dealfrq = "D" OR Lc_Dealfrq = "I" THEN DO:
                       FIND To-Procs WHERE To-procs.Proc_type   = "S"                 AND 
                                           To-Procs.Fiscal_Year = ORDDET.Fiscal_Year  AND
                                           To-Procs.Station_No  = ORDDET.Station_No   AND
                                           To-Procs.Order_No    = ORDDET.Order_No     AND 
                                           To-Procs.Order_Seq   = ORDDET.Order_Seq    NO-LOCK NO-ERROR.    
                       IF NOT AVAIL To-Procs THEN DO:
                           CREATE To-Procs.
                           ASSIGN To-procs.Proc_type   = "S"
                                  To-Procs.Fiscal_Year = ORDDET.Fiscal_Year  
                                  To-Procs.Station_No  = ORDDET.Station_No   
                                  To-Procs.Order_No    = ORDDET.Order_No
                                  To-Procs.Order_Seq   = ORDDET.Order_Seq
                                  To-Procs.MinTrnDate  = ORDDET.MinTrnDate.    
                       END.
               END.
            END.
        END.
END.
RETURN "".
END PROCEDURE.

PROCEDURE GET_DealFrq:
DEF INPUT  PARAM PC_FromFund    AS CHAR     NO-UNDO.
DEF OUTPUT PARAM pc_dealfrq     AS CHAR     NO-UNDO.
DEF BUFFER b-prodfund FOR prodfund.
      /*reina*/
       FIND B-PRODFUND WHERE B-PRODFUND.Product     = ORDHDR.PRODUCT  AND 
                             B-PRODFUND.Str_No      = ORDHDR.prodstr  AND
                             B-PRODFUND.FundCode    = PC_FromFund 
                           NO-LOCK NO-ERROR.

       IF NOT AVAILABLE B-PRODFUND OR B-PRODFUND.DealingFrq = "" then DO:
          ASSIGN Pc_prod    = ORDHDR.PRODUCT
                 Pi_prodstr = ORDHDR.PRODstr.
          RUN INSUR\PROD\ALPGETSTR.P (Pc_prod,Pi_prodstr,"DealingFrq","",output lc_work).
          if return-value <> "" THEN ASSIGN LC_WORK = "".
          RUN nop.
          ASSIGN pc_dealfrq= LC_WORK.
       END. 
       ELSE DO:
            ASSIGN pc_dealfrq = B-PRODFUND.DealingFrq.
       END.
       /*reina*/

END PROCEDURE.

PROCEDURE NOP:
    RETURN "".
END PROCEDURE.
