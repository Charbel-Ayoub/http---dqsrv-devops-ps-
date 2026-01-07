/* Compute Funds Mathematical Reserve into FUNDMR table for a certain date */

DEFINE INPUT  PARAMETER PD_PROCS_DATE AS DATE  NO-UNDO.
DEFINE INPUT  PARAMETER PC_RATETYPE   AS CHAR  NO-UNDO. /* M = MIDDLE RATE, P = ASK RATE OR BID RATE DEPEND ON BALANCE */
DEFINE OUTPUT PARAMETER PC_MSG        AS CHAR  NO-UNDO.

{incl\sysvar.i}
{insur\funds\gen_actg.i}

DEFINE VAR LD_SALUNIT    AS DEC  NO-UNDO.
DEFINE VAR LD_PURUNIT    AS DEC  NO-UNDO.
DEFINE VAR LD_BALUNIT    AS DEC  NO-UNDO.
DEFINE VAR LD_SALVALUE   AS DEC  NO-UNDO.
DEFINE VAR LD_PURVALUE   AS DEC  NO-UNDO.
DEFINE VAR LD_BALVALUE   AS DEC  NO-UNDO.
DEFINE VAR LD_HoldUNIT   AS DEC  NO-UNDO.
DEFINE VAR LD_ACTVALUE   AS DEC  NO-UNDO.
DEFINE VAR LD_BID        AS DEC  NO-UNDO.
DEFINE VAR LD_ASK        AS DEC  NO-UNDO.
DEFINE VAR LC_MSG        AS CHAR NO-UNDO.
DEFINE VAR LC_WORK       AS CHAR NO-UNDO.
DEFINE VAR LC_MRTYPE     AS CHAR NO-UNDO.

IF PD_PROCS_DATE = ? THEN DO:
   PC_MSG = "Invalid Date!".
   RETURN "Error".
END.

ASSIGN LC_MRTYPE = "M".

FOR EACH T-FUNDMR:
    DELETE T-FUNDMR.
END.
FOR EACH T-FUNDMR_DET:
    DELETE T-FUNDMR_DET.
END.

FIND FIRST FUNDMR WHERE FUNDMR.MR_TYPE = LC_MRTYPE AND 
                        FUNDMR.MR_DATE = PD_PROCS_DATE NO-LOCK NO-ERROR.
IF AVAILABLE FUNDMR THEN DO:
   CREATE T-FUNDMR.
   BUFFER-COPY FUNDMR TO T-FUNDMR.
END.
ELSE DO:
   CREATE T-fundmr.
   ASSIGN T-fundmr.mr_type   = lc_mrtype
          T-fundmr.mr_date   = PD_PROCS_DATE
          T-fundmr.mr_status = "C".
END.
IF T-fundmr.mr_status = "C" THEN DO:
   ASSIGN T-fundmr.mr_stat_date = TODAY
          T-FUNDMR.MR_CURLIST   = "".
   FOR EACH CURRENCY NO-LOCK:
       FIND CYRATES WHERE CYRATES.Fiscal_Year   = STRING(YEAR(PD_PROCS_DATE),"9999") AND
                          CYRATES.Cur_Code      = CURRENCY.Cur_Code   AND
                          CYRATES.Cur_Month     = MONTH(PD_PROCS_DATE)
                          NO-LOCK NO-ERROR.
       IF NOT AVAILABLE CYRATES THEN DO:
          PC_MSG = "Currency Rate not found for: " + CURRENCY.Cur_Short.
          RETURN "Error".
       END.
       ASSIGN T-FUNDMR.MR_CURLIST = T-FUNDMR.MR_CURLIST + CURRENCY.Cur_Code + "=" + 
                                    STRING(CYRATES.Cur_Rate[DAY(PD_PROCS_DATE)]) + " # ".
    END.
END.

ASSIGN PC_MSG = "".

FOR EACH PRODUCT WHERE PRODUCT.ALProduct OR PRODUCT.ULProduct NO-LOCK,
    EACH POLCOM  WHERE POLCOM.REC_TYPE = "1" AND
                       POLCOM.PRODUCT  = PRODUCT.PRODUCT NO-LOCK:
    
    ASSIGN LC_WORK = POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO) + "/".
    
    FOR EACH FUNDBAL WHERE fundbal.fiscal_year  = string(year(PD_PROCS_DATE),"9999") AND
                           fundbal.pin          = polcom.pin AND 
                           fundbal.acc_key      BEGINS LC_work  NO-LOCK,
        EACH funds WHERE funds.fundcode = fundbal.fundcode NO-LOCK,
        EACH currency WHERE currency.cur_code = funds.cur_code NO-LOCK:
    
        RUN insur\funds\getfundat.p (BUFFER fundbal, pd_procs_date,OUTPUT LD_SALUNIT,OUTPUT LD_PURUNIT,
                                     OUTPUT LD_BALUNIT,OUTPUT LD_SALVALUE,OUTPUT LD_PURVALUE,OUTPUT LD_BALVALUE,
                                     OUTPUT LD_HoldUNIT).
        IF RETURN-VALUE <> "" THEN DO:
           assign LC_MSG = "Could not get fund balance a/c: " + fundbal.acc_key + " fundcode: " + fundbal.fundcode.
           if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
           NEXT.
        END.
        IF LD_BALUNIT = 0 THEN NEXT.
/*         IF LD_BALUNIT < 0 /*OR LD_BALVALUE < 0 */ THEN DO:                                                    */
/*            assign LC_MSG = "Negative Balance for a/c: " + fundbal.acc_key + " fundcode: " + fundbal.fundcode. */
/*            if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.               */
/*            NEXT.                                                                                              */
/*         END.                                                                                                  */
        
        FIND t-fundmr_det WHERE t-fundmr_det.mr_type    = lc_mrtype AND
                                t-fundmr_det.mr_date    = pd_procs_date AND
                                t-fundmr_det.fundcode   = fundbal.fundcode AND
                                t-fundmr_det.product    = product.product 
                                EXCLUSIVE NO-WAIT NO-ERROR.
        IF  NOT AVAILABLE t-fundmr_det THEN DO:
            IF T-fundmr.mr_status <> "C" THEN DO:
                FIND fundmr_det WHERE fundmr_det.mr_type    = lc_mrtype AND
                                      fundmr_det.mr_date    = pd_procs_date AND
                                      fundmr_det.fundcode   = fundbal.fundcode AND
                                      fundmr_det.product    = product.product 
                                      NO-LOCK NO-ERROR.
                IF NOT AVAILABLE FUNDMR_DET THEN DO:
                   assign LC_MSG = "Discrepancy Between Computed Mathematical Reserve and Contract: " + fundbal.acc_key + " fundcode: " + fundbal.fundcode.
                   if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
                   NEXT.
                END.
                CREATE T-FUNDMR_DET.
                BUFFER-COPY FUNDMR_DET TO T-FUNDMR_DET.
            END.
            ELSE DO:
                CREATE t-fundmr_det.
                ASSIGN t-fundmr_det.mr_type       = lc_mrtype
                       t-fundmr_det.mr_date       = pd_procs_date
                       t-fundmr_det.fundcode      = fundbal.fundcode
                       t-fundmr_det.product       = product.product
                       t-fundmr_det.fund_ac_type  = (IF funds.fundtype = "3" THEN 0 ELSE funds.fund_ac_type)
                       t-fundmr_det.cur_code      = funds.cur_code.
                RUN insur\funds\getfdrate.p (BUFFER funds, pd_procs_date,OUTPUT LD_bid,OUTPUT LD_ask).
                IF RETURN-VALUE <> "" AND SUBSTR(RETURN-VALUE,1,1) <> "2" THEN DO:
                   assign LC_MSG = RETURN-VALUE.
                   if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
                   NEXT.
                END.
                ASSIGN t-fundmr_det.mr_rate  = LD_bid.
                IF PC_RATETYPE = "M"   THEN ASSIGN t-fundmr_det.mr_rate = ROUND((LD_BID + LD_ASK) / 2,7).
            END.
        END.
        ASSIGN LD_ACTVALUE = ROUND(LD_BALUNIT * t-fundmr_det.mr_rate,CURRENCY.Nbr_Dec).
        IF T-fundmr.mr_status = "C" THEN DO:
           ASSIGN t-fundmr_det.FD_Unit_Bal   = t-fundmr_det.FD_Unit_Bal + LD_BALUNIT
                  t-fundmr_det.FD_Value_Bal  = t-fundmr_det.FD_Value_Bal + LD_BALVALUE
                  t-fundmr_det.mr_value      = t-fundmr_det.mr_value + LD_ACTVALUE.
        END.
    END.
END.
FIND FIRST T-FUNDMR_DET NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-FUNDMR_DET THEN DO:
   assign LC_MSG = "No Mathematical Reserve value ".
   if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
   NEXT.
END.
IF PC_MSG <> "" THEN RETURN "ERROR".
RETURN "".

