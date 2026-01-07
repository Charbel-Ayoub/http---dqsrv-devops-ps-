/* Place Order records to ORDHDR and ORDDET Table from PLACEORDER Temp table 
*  Author: Antoine Jabbour  on 7/12/2001 */

{incl\sysvar.i}
{incl\GetNewDate.i}
{insur\funds\placeorder.i}

Define NEW SHARED temp-table T-ORDTRN no-undo LIKE ORDTRN .
Define NEW SHARED temp-table T-ORDDET no-undo LIKE ORDDET .
Define NEW SHARED temp-table T-ORDPLACE no-undo LIKE ORDPLACE.


Define Var Li_ordno  as int  no-undo.
Define Var Li_seq    as int  no-undo.
Define Var Li        as int  no-undo.
Define Var Li_dec    as int  no-undo.
Define Var Ld_amt    as dec  no-undo.
Define Var Ld_orgamt as dec  no-undo.
Define Var Ld_work   as dec  no-undo.
Define Var Lc_libel  as char no-undo.
Define Var Lc_fcod   as char no-undo.
Define Var Lc_IAcod  as char no-undo.
Define Var Ld_date   as date no-undo.
Define Var Ld_date0  as date no-undo.   /******* check with Mr Jabbour *********/
Define Var Ld_msg    as char no-undo.
Define Var Lc_msg    as char no-undo.
Define Var ll_u      as log no-undo.
DEFINE VAR ld_swtchsaledate AS DATE NO-UNDO.
DEF VAR Lc_work             as char no-undo.
DEF VAR Ld                  as date no-undo.
def var lc_fiscal   as char no-undo.
def var lc_station  as char no-undo.
def var li_OrdNo_prv   as int no-undo.
DEF VAR LC_dealauto AS LOG NO-UNDO.

ORDERING:
DO TRANSACTION 
   ON ERROR  UNDO ORDERING, RETURN "ERROR"
   ON ENDKEY UNDO ORDERING, RETURN "ERROR"
   ON STOP   UNDO ORDERING, RETURN "ERROR"
   ON QUIT   UNDO ORDERING, RETURN "ERROR":
   
   FOR EACH PLACEORDER EXCLUSIVE-LOCK 
             ON ERROR  UNDO ORDERING, RETURN "ERROR"
             ON ENDKEY UNDO ORDERING, RETURN "ERROR"
             ON STOP   UNDO ORDERING, RETURN "ERROR"
             ON QUIT   UNDO ORDERING, RETURN "ERROR":

       ASSIGN PLACEORDER.PLORD_DATE = (IF PLACEORDER.PLORD_DATE = ? THEN TODAY ELSE PLACEORDER.PLORD_DATE).

       if PLACEORDER.PLORD_FISCAL <> "" then do:
            if PLACEORDER.PLORD_Station <> "" and PLACEORDER.PLORD_OrdNo > 0 then 
                 assign lc_fiscal    =  PLACEORDER.PLORD_FISCAL
                        lc_station   =  PLACEORDER.PLORD_Station
                        li_OrdNo_prv =  PLACEORDER.PLORD_OrdNo.
            find ordhdr where ORDHDR.Fiscal_Year = lc_fiscal and 
                              ORDHDR.Station_No  = lc_station and 
                              ORDHDR.Order_No    = li_OrdNo_prv 
                              EXCLUSIVE-lock NO-WAIT no-error.  
            IF NOT AVAILABLE ORDHDR AND LOCKED ORDHDR THEN DO:
               Lc_msg = "ERROR - Order Header Record Locked by another user !".
               UNDO ORDERING, RETURN lc_msg.
            END.
            if available ordhdr then do:
                ASSIGN li_ordno = ORDHDR.Order_No.
                find last orddet where ORDDET.Fiscal_Year = ORDHDR.Fiscal_Year and
                                       ORDDET.Station_No  = ORDHDR.Station_No and
                                       ORDDET.Order_No    = ORDHDR.Order_No 
                                       no-lock no-error.
                if not available orddet then li_seq = 0.
                else li_seq = ORDDET.Order_Seq.

                IF ORDHDR.Trns_Type <> PLACEORDER.PLORD_TRNSTYP OR
                   ORDHDR.Acc_Key   <> PLACEORDER.PLORD_ACCKEY OR
                   ORDHDR.PIN       <> PLACEORDER.PLORD_PIN OR
                   ORDHDR.PRODUCT   <> PLACEORDER.PLORD_PRODUCT OR
                   ORDHDR.PRODSTR   <> PLACEORDER.PLORD_PRODSTR OR
                   ORDHDR.acc_CurCode <> PLACEORDER.PLORD_ACCcur
                   THEN DO:
                    PLACEORDER.PLORD_FISCAL = "".
                END.
            END.

       END.
       if PLACEORDER.PLORD_FISCAL = "" or  not available ordhdr then do:
            find last ordhdr where ORDHDR.Fiscal_Year = GC_FISCAL and 
                                   ORDHDR.Station_No  = GC_Station no-lock no-error.
            if available ordhdr then li_ordno = ORDHDR.Order_No + 1.
                                else li_ordno = 1.

            CREATE ORDHDR.
            ASSIGN ORDHDR.Fiscal_Year    = GC_FISCAL
                   ORDHDR.Station_No     = GC_Station 
                   ORDHDR.Order_No       = li_ordno
                   ORDHDR.Order_Date     = PLACEORDER.PLORD_DATE
                   ORDHDR.Ord_recseq     = next-value(ordtrn_seq)
                   ORDHDR.User_No        = GI_UserNo
                   ORDHDR.Trns_Type      = PLACEORDER.PLORD_TRNSTYP
                   ORDHDR.Acc_Key        = PLACEORDER.PLORD_ACCKEY
                   ORDHDR.PIN            = PLACEORDER.PLORD_PIN
                   ORDHDR.PRODUCT        = PLACEORDER.PLORD_PRODUCT
                   ORDHDR.PRODSTR        = PLACEORDER.PLORD_PRODSTR
                   ORDHDR.OrdHdr_Status  = "W"
                   ORDHDR.OrdHdr_SDATE   = TODAY
                   ORDHDR.ReferCode      = PLACEORDER.PLORD_REFER
                   ORDHDR.SerialNo       = PLACEORDER.PLORD_SERIAL
                   ORDHDR.acc_CurCode    = PLACEORDER.PLORD_ACCcur. /* policy currency */
            assign Li_seq = 0
                   ld_swtchsaledate = ?.
          end.

          ASSIGN PLACEORDER.PLORD_FISCAL       = ORDHDR.Fiscal_Year
                 PLACEORDER.PLORD_Station      = ORDHDR.Station_No
                 PLACEORDER.PLORD_OrdNo        = ORDHDR.Order_No
                 lc_fiscal                     = ORDHDR.Fiscal_Year
                 lc_station                    = ORDHDR.Station_No
                 li_OrdNo_prv                  = ORDHDR.Order_No
                 Ld_orgamt                     = 0.
          
          IF ORDHDR.Trns_Type <> "8" THEN ASSIGN ld_swtchsaledate = ?.

          ASSIGN PLACEORDER.PLORD_FUNDS    = REPLACE(PLACEORDER.PLORD_FUNDS,",","|")
                 PLACEORDER.PLORD_FUNDPCT  = REPLACE(PLACEORDER.PLORD_FUNDPCT,",","|").          
          DO Li = 1 to num-entries(PLACEORDER.PLORD_FUNDS,"|"):

            IF ENTRY(Li,PLACEORDER.PLORD_FUNDS,"|") = "" THEN NEXT.
            assign Li_seq       = Li_seq + 1
                   Lc_fcod      = entry(Li,PLACEORDER.PLORD_FUNDS,"|")
                   Lc_IAcod     = ""
                   Ld_orgamt    = (if Li = 1 then 0 else Ld_orgamt).

            IF LC_FCOD = "#IA#" Then do:
/*               RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,PLACEORDER.PLORD_AMTCUR,OUTPUT Lc_IAcod).*/
               RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,PLACEORDER.PLORD_ACCcur,OUTPUT Lc_IAcod).               
               IF Lc_IAcod = "" THEN DO:
                  Lc_msg = "ERROR - Current Account for: " + ORDHDR.PRODUCT + " / " + PLACEORDER.PLORD_AMTCUR + " not found!".
                  UNDO ORDERING, RETURN lc_msg.
               END.
               Lc_fcod = Lc_IAcod.
            end.

            FIND FUNDS WHERE FUNDS.FundCode = Lc_fcod NO-LOCK NO-ERROR.
            IF NOT AVAILABLE FUNDS THEN DO:
               Lc_msg =  "Could not Find Fund code: " + Lc_fcod.
               UNDO ORDERING, RETURN Lc_msg.            
            END.
            
            FIND CURRENCY WHERE CURRENCY.Cur_Code = FUNDS.CUR_CODE NO-LOCK NO-ERROR.
            IF NOT AVAILABLE CURRENCY THEN DO:
               Lc_msg =  "ERROR - Could not find Currency Code: " + FUNDS.CUR_CODE.
               UNDO ORDERING, RETURN Lc_msg .
            END.
            assign Li_dec = CURRENCY.Nbr_Dec.

            CREATE ORDDET.
            ASSIGN ORDDET.Fiscal_Year       = ORDHDR.Fiscal_Year
                   ORDDET.Station_No        = ORDHDR.Station_No
                   ORDDET.Order_No          = ORDHDR.Order_No
                   ORDDET.Order_Seq         = Li_seq
                   ORDDET.Orddet_type       = PLACEORDER.PLORD_DETTRNSACT
                   ORDDET.FundCode          = Lc_fcod
                   ORDDET.OrdDet_SDate      = TODAY
                   ORDDET.Acc_CurCode       = FUNDS.CUR_CODE
                   ORDDET.ORDORG_Amount     = PLACEORDER.PLORD_AMOUNT
                   ORDDET.ORG_CurCode       = PLACEORDER.PLORD_AMTCUR
                   ORDDET.OrdDet_FeesAdj    = PLACEORDER.PLORD_FEESADJ
                   ORDDET.OrdDet_NoFees     = PLACEORDER.PLORD_NOFEES
                   ORDDET.ALT_Acc_Key       = PLORD_ALT_ACCKEY.               
            IF ORDDET.Orddet_type = "P" THEN DO:
               ASSIGN ORDDET.ORDDET_Perc       = DECIMAL(entry(Li,PLACEORDER.PLORD_FUNDPCT,"|")).
               IF Li < num-entries(PLACEORDER.PLORD_FUNDS,"|") 
                  THEN ASSIGN LD_AMT    = ROUND(PLACEORDER.PLORD_AMOUNT * ORDDET.ORDDET_Perc / 100,Li_dec)
                              Ld_OrgAmt = Ld_OrgAmt + LD_AMT.
                  ELSE ASSIGN LD_AMT    = PLACEORDER.PLORD_AMOUNT - Ld_OrgAmt.

               ASSIGN ORDDET.OrdDet_Status     = (if ORDDET.Acc_CurCode = ORDDET.ORG_CurCode OR ORDHDR.Trns_Type = "8" then "W" else "U")
                      ORDDET.ORDDET_Amount     = (if ORDDET.Acc_CurCode = ORDDET.ORG_CurCode THEN LD_AMT ELSE 0)
                      ORDDET.OrdDet_Unit       = PLACEORDER.PLORD_UNITS
                      ORDDET.ORDORG_UNIT       = ORDDET.OrdDet_Unit
                      ORDDET.ORDORG_Amount     = LD_AMT.
            END.       

            IF ORDDET.Orddet_type = "S" THEN DO:
               ASSIGN ORDDET.ORDDET_Perc       = DECIMAL(entry(Li,PLACEORDER.PLORD_FUNDPCT,"|"))
                      ORDDET.OrdDet_Unit       = PLACEORDER.PLORD_UNITS
                      ORDDET.ORDDET_Amount     = ORDDET.ORDORG_Amount
                      ld_amt                   = ORDDET.OrdDet_Unit
                      ORDDET.OrdDet_Status     = "W".

                IF ORDDET.Acc_CurCode <> ORDDET.ORG_CurCode  THEN DO:
                    Lc_msg =  "Sale Transaction with different Currencies not allowed !".
                    UNDO ORDERING, RETURN Lc_msg.
                END.

                IF ORDDET.OrdDet_Unit = 0 AND Lc_IAcod <> "" THEN
                   ASSIGN ORDDET.OrdDet_Unit = ORDDET.ORDORG_Amount.
                ASSIGN ORDDET.ORDORG_UNIT = ORDDET.OrdDet_Unit.
                IF FUNDS.FUNDTYPE <> "3" AND Lc_IAcod = "" and ORDDET.OrdDet_Unit = 0 AND ORDDET.ORDDET_Amount > 0 THEN DO:
                   find fundrate where Fundrate.RateYear   = ORDDET.Fiscal_Year  AND
                                       Fundrate.FundCode   = ORDDET.FUNDCODE AND
                                       Fundrate.FundMonth  = month(TODAY)
                                       no-lock no-error.
                   IF NOT AVAILABLE FUNDRATE THEN DO:
                      Lc_msg =  "Could not Find any rate for: " + ORDDET.FUNDCODE.
                      UNDO ORDERING, RETURN Lc_msg.
                   END. 
                   IF fundrate.SBIDValue[DAY(TODAY)] = 0 THEN DO:
                       Lc_msg =  "Invalid Fund Rate zero for: " + ORDDET.FUNDCODE.
                      UNDO ORDERING, RETURN Lc_msg .
                   END.
                   assign lc_work = "".
                   if ORDHDR.PRODUCT <> "" then do:
                      RUN INSUR\PROD\ALPGETSTR.P (ORDHDR.PRODUCT,ORDHDR.PRODstr,"SwitchMarge","",output lc_work).
                      if return-value <> "" then assign lc_work = "".
                   end.
                   assign Ld_work = 1 + (decimal(Lc_work) / 100)
                          ld_amt = round(ORDDET.ORDDET_Amount / fundrate.SBIDValue[DAY(TODAY)],10)
                          ld_amt = round(ld_amt * ld_work,6)
                          ORDDET.ORDORG_UNIT = ld_amt.
                END.
            END.       

            ASSIGN ORDHDR.OrdHdr_Status  = "W".
            ASSIGN Ld_Date                  = PLACEORDER.PLORD_OPDATE.
            
            IF ORDHDR.Trns_Type = "8" AND ORDDET.Orddet_type = "P" AND ld_swtchsaledate <> ? THEN DO:
               ASSIGN Ld_Date = ld_swtchsaledate.
            END.
            ASSIGN ld_date0 = ld_date.
                      
            /**********IF PLACEORDER.PLORD_OPDATEFIX <> "Y" THEN do:*/
               run form_valu_date(ORDHDR.PRODUCT,ORDHDR.PRODSTR,FUNDS.fundcode,ORDHDR.Trns_Type,
                                  ORDDET.Orddet_type,INPUT-OUTPUT Ld_date). 
               IF RETURN-VALUE <> "" THEN DO:
                  Lc_msg =  "Could not Create Orders Error in data, Transaction Aborted".
                  UNDO ORDERING, RETURN Lc_msg .
               END.    
            /*end.  */
            
            IF PLACEORDER.PLORD_OPDATEFIX <> "N" THEN do:
               ASSIGN ld_date = ld_date0.
            END.
            IF PLACEORDER.PLORD_OPDATEFIX = "P" THEN do: 
               ASSIGN LC_dealauto = TRUE.
            END.


            run form_libele(OUTPUT Lc_libel).
            ASSIGN ORDDET.Order_Libelle  = Lc_libel
                   ORDDET.MinTrnDate     = Ld_Date.

            IF ORDHDR.Trns_Type = "8" AND ORDDET.Orddet_type = "S" THEN DO:
               ASSIGN ld_swtchsaledate = ORDDET.MinTrnDate.
            END.
            /* process order IA */ 
            IF Lc_IAcod <> "" OR LC_dealauto THEN DO:
/*                ASSIGN ORDDET.OrdDet_Status  = "W".*/
                FOR EACH T-ORDDET:
                    DELETE T-ORDDET.
                END.
                FOR EACH T-ORDTRN:
                    DELETE T-ORDTRN.
                END.
                RUN INSUR\FUNDS\PROCESSORDER.P(ORDDET.MinTrnDate,"I",ORDDET.Fiscal_Year,ORDDET.Station_No,
                                               ORDDET.Order_No,ORDDET.Order_Seq,FALSE, OUTPUT LD_MSG).
                if return-value <> "" or ld_msg <> "" then do:
                   Lc_msg =  "Error Processing Current Account Order: " + ld_msg.
                   UNDO ORDERING, RETURN Lc_msg .
                end.
                
            END.
           
            IF ORDHDR.PRODUCT <> "" AND Ld_amt > 0 AND Lc_IAcod = "" 
               AND NOT LC_dealauto THEN DO:
               IF ORDDET.Orddet_type = "P" then do:
                    RUN INSUR\FUNDS\GET_IA_FUND.P (ORDHDR.PRODUCT,ORDHDR.PRODSTR,ORDDET.ORG_CurCode,OUTPUT Lc_IAcod).
                    IF Lc_IAcod = "" THEN DO:
                       Lc_msg = "ERROR - Current Account for: " + ORDHDR.PRODUCT + " / " + ORDDET.ORG_CurCode + " not found!".
                       UNDO ORDERING, RETURN Lc_msg .
                    END.
               end.
               else assign Lc_IAcod = Lc_fcod. 
               RUN INSUR\FUNDS\SETFUNDHOLD.P ("A",ORDHDR.PIN,ORDHDR.Acc_Key,Lc_IAcod,ORDDET.ORG_CurCode,
                                              ORDDET.OrdDet_SDate,Ld_amt).               
               IF RETURN-VALUE <> "" THEN DO:
                  Lc_msg =  "ERROR - Could not place Hold: " + string(ORDHDR.PIN) + "/" + 
                                             ORDHDR.Acc_Key + "/" + Lc_IAcod + "/" + ORDDET.ORG_CurCode + "/" + string(Ld_amt).
                  UNDO ORDERING, RETURN Lc_msg .
               END.
            END.
            RELEASE ORDDET.
          END.
          
          RELEASE ORDHDR.
          
       /* FIND CURRENT ORDHDR NO-LOCK NO-ERROR. */
       
   END. /* FOR EACH */
  
END. /* TRANSACTION */

Procedure form_libele:
    DEF output PARAMETER Lc_des AS char NO-UNDO.
    Define Var Lc_fdes  as char no-undo.
    
    ASSIGN lc_fdes = Funds.FundDesc.
    IF PLACEORDER.PLORD_LIBELE <> "" AND NUM-ENTRIES(PLACEORDER.PLORD_LIBELE,"|") >= LI THEN DO:
       ASSIGN Lc_des = ENTRY(LI,PLACEORDER.PLORD_LIBELE,"|").       
       return "".
    END.

    ASSIGN Lc_des = "".    

    IF ORDDET.ORDDET_TYPE = "P" THEN 
       ASSIGN Lc_des = "Purchase of " + Lc_fdes.

    IF ORDDET.ORDDET_TYPE = "S" THEN 
       ASSIGN Lc_des = "Sale of " + Lc_fdes.
/*       TRIM(STRING(PLACEORDER.PLORD_UNITS,">>>>>>>>>>>9.9<<<<<<<<<")) + 
 *                        " units of " + Lc_fdes.*/

    return "".
End Procedure.

Procedure form_valu_date:
    DEF input PARAMETER Pc_prod     AS char NO-UNDO.
    DEF input PARAMETER Pi_prodstr  AS int  NO-UNDO.
    DEF input PARAMETER Pc_fundcode AS char NO-UNDO.
    DEF input PARAMETER Pc_trns     AS char NO-UNDO.
    DEF input PARAMETER Pc_trnstype AS char NO-UNDO.
    DEF input-output PARAMETER Ld_dat AS date NO-UNDO.
    
    def var li_switchpurdelay as int no-undo.
    def var li_switchpladelay as int no-undo.
    DEF VAR Lc_work             as char no-undo.
    DEF VAR Li_ndaysafterpay    as int  no-undo.
    DEF VAR Li                  as int  no-undo.
    DEF VAR Lj                  as int  no-undo.
    DEF VAR Lc_cal              as char no-undo.
    DEF VAR Ld                  as date no-undo.
    DEF VAR Lsav_date           as date no-undo.
    DEF VAR Lc_Dealfrq          as char no-undo.
    DEF VAR Lc_Dealdow          as char no-undo.
    DEF VAR Lc_Dealdom          as char no-undo.
    
    define buffer prodfund  for prodfund.
    define buffer funds     for funds.

    ASSIGN Lsav_date            = Ld_dat
           Li_ndaysafterpay     = 0
           li_switchpladelay    = 0
           Lc_Dealfrq           = ""
           Lc_Dealdow           = ""
           Lc_Dealdom           = ""
           Lc_cal               = "01".

    FIND FUNDS WHERE FUNDS.FundCode = Pc_fundcode NO-LOCK NO-ERROR.
    IF AVAILABLE FUNDS THEN Lc_cal = funds.calcode.

    IF Pc_prod <> "" THEN DO:
       FIND PRODFUND WHERE PRODFUND.Product     = Pc_prod AND 
                           PRODFUND.Str_No      = Pi_prodstr AND
                           PRODFUND.FundCode    = Pc_fundcode 
                           NO-LOCK NO-ERROR.

       IF NOT AVAILABLE PRODFUND OR PRODFUND.DealingFrq = "" then DO:
          RUN INSUR\PROD\ALPGETSTR.P (Pc_prod,Pi_prodstr,"DealingFrq","",output lc_work).
          if return-value <> "" THEN ASSIGN LC_WORK = "".
          ASSIGN Lc_Dealfrq = LC_WORK.
          RUN INSUR\PROD\ALPGETSTR.P (Pc_prod,Pi_prodstr,"DealingDOW","",output lc_work).
          if return-value <> "" THEN ASSIGN LC_WORK = "".
          ASSIGN Lc_Dealdow = LC_WORK.
          RUN INSUR\PROD\ALPGETSTR.P (Pc_prod,Pi_prodstr,"DealingDOM","",output lc_work).
          if return-value <> "" THEN ASSIGN LC_WORK = "".
          ASSIGN Lc_Dealdom = LC_WORK.
       END. 
       ELSE DO:
            ASSIGN Lc_Dealfrq = PRODFUND.DealingFrq
                   Lc_Dealdow = PRODFUND.DealingDays
                   Lc_Dealdom = PRODFUND.DealingDays.

       END.
       IF AVAILABLE PRODFUND THEN DO:
           IF Pc_trns <> "8" THEN 
                  ASSIGN Li_ndaysafterpay  = (if Pc_trnstype = "P" then PRODFUND.OrderDelay else PRODFUND.OrderSaleDelay).
           ELSE   ASSIGN li_switchpladelay = PRODFUND.SwitchPlaDelay
                         Li_ndaysafterpay  = (IF Pc_trnstype = "P" THEN PRODFUND.SwitchPurDelay ELSE PRODFUND.SwitchSaleDelay) .
       END.
    END.
    else do:
            ASSIGN Lc_Dealfrq = FUNDS.DealingFrq
                   Lc_Dealdow = FUNDS.DealingDays
                   Lc_Dealdom = FUNDS.DealingDays.
            IF Pc_trns = "2" THEN DO:
               ASSIGN  Li_ndaysafterpay = 2.
            END.
    end.
    
/*     IF Pc_trns = "8" AND Pc_trnstype = "P" THEN DO:        */
/*        ASSIGN  Li_ndaysafterpay = PRODFUND.SwitchPurDelay. */
/*     END.                                                   */

    ASSIGN LD_DAT = LD_DAT + Li_ndaysafterpay
           Ld     = Ld_dat
           LC_dealauto = (Lc_Dealfrq = "I" OR FUNDS.FUNDTYPE = "1").

    IF Lc_Dealfrq = "M" THEN DO:
       do Li = 0 to 31:
          assign Ld      = Ld + Li
                 Lc_work = string(day(ld)).
          IF CAN-DO(Lc_Dealdom,lc_work) then leave.
          assign ld = ld_dat.
       end.
       assign ld_dat = ld.       
    END.

    IF Lc_Dealfrq = "W" THEN DO:
       do Li = 0 to 7:
          assign Ld = Ld + Li
                 lc_work = string(WEEKDAY(ld)).
          IF CAN-DO(Lc_Dealdow,lc_work) then leave.
          assign ld = ld_dat.
       end.
       assign ld_dat = ld.       
    END.

    IF Pc_trns = "8" AND Pc_trnstype = "P" THEN DO:
       ASSIGN Lj = LD_DAT - Lsav_date.
       IF lj < li_switchpladelay THEN ASSIGN ld_dat = ld_dat + li_switchpladelay.
    END.
    
    assign Ld =  GetNewDate(funds.calcode, ld_dat, "0D", TRUE, TRUE, FALSE).
    assign ld_dat = ld.
    

    return "".
End Procedure.

