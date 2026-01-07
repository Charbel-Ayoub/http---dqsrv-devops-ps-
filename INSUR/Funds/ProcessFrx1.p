/* Processe Order for forex convertion ORDHDR and ORDDET Table */


{incl\sysvar.i}
{insur\funds\placeorder.i "new"}

DEFINE SHARED TEMP-TABLE T-OrdDet NO-UNDO LIKE ORDDET.
DEFINE SHARED TEMP-TABLE T-ORDSUM NO-UNDO LIKE ORDSUM
       FIELD Amt_Execute AS log.
Define Buffer B-ORDDET FOR ORDDET.

Define Var Lr_recdet     as recid no-undo.
Define Var Ld_rate       as dec   no-undo.
Define Var Ld_Currate    as dec   no-undo.
Define Var Ld_Amt        as dec   no-undo.
Define Var Ld_Amt0       as dec   no-undo.
Define Var Li_adec       as int   no-undo.
Define Var Lc_msg        as char  no-undo.
Define Var Ld_msg        as char  no-undo.
Define Var Lc_msg0       as char  no-undo.
Define Var Lc_ret        as char  no-undo.
Define Var Li            as int  no-undo.
Define Var Lc_Gfcod      as char  no-undo.
Define Var Lc_orgdesc    as char  no-undo.
Define Var Lc_curdesc    as char  no-undo.

DEF VAR LC_LST_CUR      AS CHAR     NO-UNDO.
DEF VAR LC_ORG_CUR      AS CHAR     NO-UNDO.
DEF VAR LC_TYPE         AS CHAR     NO-UNDO.

assign Li_adec = 2
       Lc_msg = ""
       Lc_ret = "".


PROCSSGET:
FOR EACH T-orddet NO-LOCK USE-INDEX ORDDET,
    EACH ORDHDR WHERE ORDHDR.fiscal_year = T-orddet.fiscal_year and
                      ORDHDR.STATION_NO =  T-orddet.STATION_NO AND
                      ORDHDR.Order_No = T-orddet.Order_No NO-LOCK 
                       BREAK by T-orddet.fiscal_year
                             by T-orddet.STATION_NO
                             BY T-orddet.Order_No
                             BY T-orddet.ORDER_SEQ:
    
    ASSIGN LC_ORG_CUR  = T-ORDDET.Org_CurCode + "," + T-ORDDET.Acc_CurCode.
    RUN LIB\CUR_IMP.P(T-ORDDET.Org_CurCode,T-ORDDET.Acc_CurCode, OUTPUT LC_LST_CUR).
    IF LC_ORG_CUR <> LC_LST_CUR THEN ASSIGN LC_TYPE = "P".
                                ELSE ASSIGN LC_TYPE = "S".
    RUN GETCURRATE(ENTRY(1,LC_LST_CUR),ENTRY(2,LC_LST_CUR),LC_TYPE, OUTPUT Ld_Currate).
    if return-value <> ""  THEN DO:
       assign Lc_msg0 = RETURN-VALUE.
        message Lc_msg0.
        undo PROCSSGET, return "error".
    END.   
    if LC_TYPE = "P" THEN ASSIGN Ld_Currate = 1 / Ld_Currate.
    assign Li_adec      = 2
           Lc_orgdesc   = "(" + T-orddet.ORG_CurCode + ")"
           Lc_curdesc   = "(" + T-ORDDET.Acc_CurCode + ")".
    FIND CURRENCY WHERE CURRENCY.Cur_Code = T-orddet.ORG_CurCode NO-LOCK NO-ERROR.
    IF AVAILABLE CURRENCY THEN assign Lc_orgdesc = CURRENCY.Cur_Short.

    FIND CURRENCY WHERE CURRENCY.Cur_Code = T-ORDDET.Acc_CurCode NO-LOCK NO-ERROR.
    IF AVAILABLE CURRENCY THEN assign Li_adec = CURRENCY.Nbr_Dec
                                      Lc_curdesc = CURRENCY.Cur_Short.
    ASSIGN LD_AMT0 = T-orddet.ORDORG_Amount 
           LD_AMT  = ROUND(T-orddet.ORDORG_Amount * Ld_Currate ,Li_adec).

    FIND B-ORDDET WHERE B-ORDDET.Fiscal_Year    = t-orddet.Fiscal_Year and
                        B-ORDDET.Station_No     = t-orddet.Station_No  and
                        B-ORDDET.Order_No       = t-orddet.Order_No    and
                        B-ORDDET.Order_Seq      = t-orddet.Order_Seq 
                        exclusive NO-WAIT no-error.

    if not available B-orddet OR B-ORDDET.ORDDET_STATUS <> "U" then do:
       assign Lc_msg0 = " Could not find Order Detail any more ??? << Error >>".
/*       if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
 *        assign lc_ret = "error".
 *        next.*/
        message Lc_msg0.
        undo PROCSSGET, return "error".
    end.   

    ASSIGN B-ORDDET.ORDDET_Amount = LD_AMT
           B-ORDDET.ORDDET_STATUS = "W".

        ASSIGN Lc_Gfcod = "".
        RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,b-ORDDET.Acc_CurCode, OUTPUT Lc_Gfcod).

        IF Lc_Gfcod =  B-ORDDET.FundCode THEN DO:
            RUN insur\funds\process_ia.p(B-ORDDET.MinTrnDate,"W",B-ORDDET.Fiscal_Year,B-ORDDET.Station_No,
                                         B-ORDDET.Order_No,B-ORDDET.Order_Seq,FALSE, OUTPUT LD_MSG).
            if return-value <> "" then do:
               message "Error Processing Current Account Order" skip ld_msg.
               UNDO PROCSSGET, RETURN "ERROR".
            end.
            NEXT.
        END.

        FOR EACH Placeorder:
            DELETE PLACEORDER.
        END.
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = today
               Placeorder.PLORD_ACCKEY       = ORDHDR.Acc_Key
               Placeorder.PLORD_ACCCUR       = T-orddet.ORG_CurCode
               Placeorder.PLORD_PIN          = ORDHDR.PIN
               Placeorder.PLORD_PRODUCT      = ORDHDR.PRODUCT
               Placeorder.PLORD_PRODSTR      = ORDHDR.PRODSTR
               Placeorder.PLORD_TRNSTYP      = ORDHDR.Trns_Type
               Placeorder.PLORD_DETTRNSACT   = "S"
               Placeorder.PLORD_LIBELE       = "Forex Operation " + lc_orgdesc + "/" + Lc_curdesc + " @ " + string(Ld_Currate)
               Placeorder.PLORD_OPDATE       = TODAY
               Placeorder.PLORD_OPDATEFIX    = "Y"
               Placeorder.PLORD_AMOUNT       = LD_AMT0
               Placeorder.PLORD_AMTCUR       = T-orddet.ORG_CurCode
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = 0
               Placeorder.PLORD_FUNDS        = "#IA#"
               Placeorder.PLORD_FUNDPCT      = "100|"
               PLACEORDER.PLORD_FISCAL       = ORDHDR.Fiscal_Year
               PLACEORDER.PLORD_Station      = ORDHDR.Station_No
               PLACEORDER.PLORD_OrdNo        = ORDHDR.Order_No.
               
        Create Placeorder.
        Assign Placeorder.PLORD_DATE         = today
               Placeorder.PLORD_ACCKEY       = ORDHDR.Acc_Key
               Placeorder.PLORD_ACCCUR       = T-orddet.ACC_CURCODE
               Placeorder.PLORD_PIN          = ORDHDR.PIN
               Placeorder.PLORD_PRODUCT      = ORDHDR.PRODUCT
               Placeorder.PLORD_PRODSTR      = ORDHDR.PRODSTR
               Placeorder.PLORD_TRNSTYP      = ORDHDR.Trns_Type
               Placeorder.PLORD_DETTRNSACT   = "P"
               Placeorder.PLORD_LIBELE       = "Forex Operation " + lc_orgdesc + "/" + Lc_curdesc + " @ " + string(Ld_Currate)
               Placeorder.PLORD_OPDATE       = TODAY
               Placeorder.PLORD_OPDATEFIX    = "Y"
               Placeorder.PLORD_AMOUNT       = LD_AMT
               Placeorder.PLORD_AMTCUR       = T-orddet.ACC_CURCODE
               Placeorder.PLORD_UNITS        = 0
               Placeorder.PLORD_FEESADJ      = 0
               Placeorder.PLORD_FUNDS        = "#IA#"
               Placeorder.PLORD_FUNDPCT      = "100|"
               PLACEORDER.PLORD_FISCAL       = ORDHDR.Fiscal_Year
               PLACEORDER.PLORD_Station      = ORDHDR.Station_No
               PLACEORDER.PLORD_OrdNo        = ORDHDR.Order_No.


          run insur\funds\placeorder.p.

          IF RETURN-VALUE <> "" THEN do:
            assign Lc_msg0 = "Could Not Place order for Internal Accounts for " +
                   ORDHDR.Fiscal_Year + "/" + ORDHDR.Station_No + "/" + string(ORDHDR.Order_No) +
                   "  -  " + RETURN-VALUE.
/*            if lookup(lc_msg0,lc_msg,chr(10)) = 0 then assign lc_msg = Lc_msg + chr(10) + lc_msg0.
 *             next.*/
            message Lc_msg0.
            undo PROCSSGET, return "error".
          end.

          ASSIGN Lc_Gfcod = "".
          RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,T-orddet.ORG_CurCode, OUTPUT Lc_Gfcod).
          if lc_gfcod <> "" then do:  
             RUN INSUR\FUNDS\SETFUNDHOLD.P("R",ORDHDR.PIN,ORDHDR.Acc_Key,Lc_Gfcod,
                                               T-orddet.ORG_CurCode,today,Ld_amt0).
             IF RETURN-VALUE <> "" THEN DO:
                  MESSAGE "Could not RELEASE Hold: " + string(ORDHDR.PIN) + "/" + 
                                             ORDHDR.Acc_Key + "/" + Lc_GFcod + "/" + T-orddet.ORG_CurCode.
                  undo PROCSSGET, return "error".
             END.
          end.             

          ASSIGN Lc_Gfcod = "".
          RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,T-orddet.ACC_CURCODE, OUTPUT Lc_Gfcod).
          if lc_gfcod <> "" then do:  
             RUN INSUR\FUNDS\SETFUNDHOLD.P("A",ORDHDR.PIN,ORDHDR.Acc_Key,Lc_Gfcod,
                                               T-orddet.ACC_CURCODE,today,Ld_amt).
             IF RETURN-VALUE <> "" THEN DO:
                  MESSAGE "Could not place Hold: " + string(ORDHDR.PIN) + "/" + 
                                             ORDHDR.Acc_Key + "/" + Lc_GFcod + "/" + T-orddet.ACC_CURCODE.
                  undo PROCSSGET, return "error".
             END.
          end.
 
end. /* FOR EACH */

RETURN "".

Procedure getcurrate:
    DEF input PARAMETER  Lc_cur1 AS char NO-UNDO.
    DEF input PARAMETER  Lc_cur2 AS char NO-UNDO.
    DEF INPUT PARAMETER  LC_ACT  AS CHAR NO-UNDO.
    DEF output PARAMETER Ld_rate AS dec  NO-UNDO.
    
    assign ld_rate = 1.
    if lc_cur1 = lc_cur2 then ld_rate = 1.
    else do:
        FIND T-ORDSUM WHERE T-ORDSUM.Fst_CurCode = LC_CUR1
                        AND T-ORDSUM.Scd_CurCode = LC_CUR2 
                        AND T-ORDSUM.Sum_Act     = LC_ACT
                        NO-LOCK NO-ERROR.
        if not available t-ordsum then RETURN "ERROR".
        ASSIGN LD_RATE = T-ORDSUM.Sum_Rate.
    end.
    return "".
End Procedure.

