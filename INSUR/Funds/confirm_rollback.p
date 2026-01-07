/*------------------------------------------------------------------------------
  Purpose: Roll Back of an order place    
  Parameters:  ORDPLACE_NO
               ORDPLACE_seq
  Notes:       
------------------------------------------------------------------------------*/

{incl\sysvar.i}

DEF INPUT PARAMETER pi_placeno      AS INT      NO-UNDO.
DEF INPUT PARAMETER pi_placeseq     AS INT      NO-UNDO.

DEF VAR NW_DOCNO                    AS CHAR     NO-UNDO.
DEF VAR NW_RECID                    AS RECID    NO-UNDO.
DEF VAR li_coeff                    AS INT      NO-UNDO.
DEF VAR ld_bidval                   AS DEC      NO-UNDO.
DEF VAR ld_saskval                  AS DEC      NO-UNDO.
DEF VAR I                           AS INT      NO-UNDO.
DEF VAR cLogMsg                     AS CHAR     NO-UNDO.
DEF VAR Ld_dat                      AS DATE     NO-UNDO.

DEF BUFFER B-ORDTRN  FOR ORDTRN.
DEF BUFFER B-ORDHDR  FOR ORDHDR.
DEF BUFFER B-ORDDET  FOR ORDDET.
DEF BUFFER BF-ORDTRN FOR ORDTRN.
DEF BUFFER BF-ORDHDR FOR ORDHDR.
DEF BUFFER BF-ORDDET FOR ORDDET.



find codes where codes.tbl_name = "_semaphores" and 
                  codes.CODE = "order_place"  exclusive-lock no-error.
if NOT available codes then do:
   CREATE codes.
   ASSIGN codes.tbl_name = "_semaphores"
              codes.CODE = "order_place".
END.       
if  CODES.Eng_Short <> "" and (CODES.Eng_Short <> string(pi_placeno) or CODES.Frn_Short <> string(pi_placeseq)) then do:
    RETURN "Last roll back of order: " + CODES.Eng_Short + "/" + CODES.Frn_Short + " Was not terminated normaly!".
end.
assign  CODES.Eng_Short = string(pi_placeno) 
        CODES.FRN_Short = string(pi_placeseq).


FIND ORDPLACE WHERE ORDPLACE.ORDPLACE_NO  = pi_placeno     
                AND ORDPLACE.ORDPLACE_seq = pi_placeseq
                AND ORDPLACE.ORDPLACE_Status = "P" 
                EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF NOT AVAILABLE ORDPLACE THEN DO:
   RETURN "Could not find Order Placed with Fund Manager no: " + string(pi_placeno) + "/" + string(pi_placeseq).
END.

Main_rollback:
FOR EACH OrdDet WHERE ORDDET.ORDPLACE_NO   = ORDPLACE.ORDPLACE_NO and 
                      ORDDET.FundCode      = ORDPLACE.fundcode    AND 
                      ORDDET.OrdDet_Status = "P" NO-LOCK:
    
    Roll_back:
    DO ON ERROR  UNDO Roll_back, LEAVE Main_rollback
       ON ENDKEY UNDO Roll_back, LEAVE Main_rollback
       ON QUIT   UNDO Roll_back, LEAVE Main_rollback
       ON STOP   UNDO Roll_back, LEAVE Main_rollback:
        
        FOR EACH BF-ORDHDR WHERE BF-ORDHDR.Fiscal_Year   = ORDDET.Fiscal_Year
                             AND BF-ORDHDR.Station_No    = ORDDET.Station_No
                             AND BF-ORDHDR.Order_No      = ORDDET.Order_No  NO-LOCK,
            EACH bf-OrdDet WHERE bf-ORDDET.Fiscal_Year   = BF-ORDHDR.Fiscal_Year
                             AND bf-ORDDET.Station_No    = BF-ORDHDR.Station_No
                             AND bf-ORDDET.Order_No      = BF-ORDHDR.Order_No   
                             AND bf-ORDDET.ORDPLACE_NO   = ORDPLACE.ORDPLACE_NO
                             AND bf-ORDDET.FundCode      = ORDPLACE.fundcode
                             AND bf-ORDDET.OrdDet_Status = "P" NO-LOCK:
                                                       
                FIND B-ORDDET WHERE RECID(B-ORDDET) = RECID(BF-ORDDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF AVAILABLE B-ORDDET THEN DO:
                   ASSIGN  B-ORDDET.OrdDet_Status  = "L"
                           B-ORDDET.OrdDet_SDate   = TODAY
                           B-ORDDET.OrdTrn_Station = ""    
                           B-ORDDET.OrdTrn_Fiscal  = ""    
                           B-ORDDET.OrdTrn_Doc     = 0     
                           B-ORDDET.OrdTrn_Seq     = 0     
                           B-ORDDET.OrdDet_Amount  = (IF B-ORDDET.OrdOrg_Amount > 0 THEN B-ORDDET.OrdDet_Amount ELSE 0)
                           B-ORDDET.OrdDet_Unit    = (IF B-ORDDET.OrdORG_Unit > 0 THEN B-ORDDET.OrdDet_Unit ELSE 0)
                           B-ORDDET.Order_Libelle  = ENTRY(1,B-ORDDET.Order_Libelle,"(").
                   
                   FIND GLDOCHDR where GLDOCHDR.Fiscal_Year = B-OrdDet.actg_Fiscal_Year AND
                                       GLDOCHDR.Station_No  = B-ORDDet.actg_Station_No  AND
                                       GLDOCHDR.Doc_No      = B-ORDDet.actg_doc_No
                                  no-lock no-error.  
                   If available GLDOCHDR then do:
                       IF NOT GLDOCHDR.Reversed then do:
                          run acc\gl\doc-revr.p(recid(GLDOCHDR),output nw_docno,output NW_RECID).
                          IF RETURN-VALUE <> "" THEN UNDO Roll_back,RETURN "Could not Reverse A/c Mvt.".
                       END.
                   end.
                   ASSIGN B-ORDDET.ACTG_FISCAL_YEAR = ""
                          B-ORDDET.ACTG_STATION_NO  = 0    
                          B-ORDDET.ACTG_DOC_NO      = 0.
                END.            
                FIND B-OrdHDR WHERE RECID(B-OrdHDR) = RECID(BF-OrdHDR) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                IF AVAILABLE B-OrdHDR THEN DO:
                   ASSIGN B-OrdHDR.OrdHdr_Status = "W"
                          B-OrdHdr.OrdHdr_SDate  = TODAY.
                END.
                
                FOR EACH BF-ORDTRN WHERE BF-ORDTRN.Fiscal_Year   = BF-ORDDET.Fiscal_Year
                                     AND BF-ORDTRN.Station_No    = BF-ORDDET.Station_No
                                     AND BF-ORDTRN.Order_No      = BF-ORDDET.Order_No
                                     AND BF-ORDTRN.Order_Seq     = BF-ORDDET.Order_Seq
                                   EXCLUSIVE-LOCK:
                    FIND FUNDBAL WHERE FUNDBAL.Fiscal_year = BF-ORDTRN.ORDTRN_FISCAL 
                                   AND FUNDBAL.Pin         = BF-ORDTRN.PIN
                                   AND FUNDBAL.acc_key     = BF-ORDTRN.ACC_key
                                   AND FUNDBAL.FundCode    = BF-ORDTRN.FundCode 
                                  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                    IF AVAILABLE fundbal THEN DO:
                        assign FUNDBAL.Fees_Date     = ?
                               FUNDBAL.FD_BookRate   = 0.
                               DO I = 1 TO 14:
                                  If i = 13 then next.
                                  assign FUNDBAL.FD_BR_PurValue[i]  = 0
                                         FUNDBAL.FD_BR_SalValue[i]  = 0
                                         FUNDBAL.FD_MgtFees[i]      = 0
                                         FUNDBAL.FD_PurFees[i]      = 0
                                         FUNDBAL.FD_PurUnit[i]      = 0
                                         FUNDBAL.FD_PurValue[i]     = 0
                                         FUNDBAL.FD_RiskPrm[i]      = 0  
                                         FUNDBAL.FD_SalFees[i]      = 0
                                         FUNDBAL.FD_SalUnit[i]      = 0
                                         FUNDBAL.FD_SalValue[i]     = 0.  
                               End. /* do */
                    END. /* avail fundbal*/
                    DELETE BF-ORDTRN.
                    ASSIGN Ld_dat = DATE(1,1,INT(FUNDBAL.Fiscal_year)).
                    FOR EACH B-ORDTRN WHERE B-ORDTRN.pin         = FUNDBAL.Pin
                                        AND B-ORDTRN.acc_key     = FUNDBAL.acc_key
                                        AND B-ORDTRN.FundCode    = FUNDBAL.FundCode
                                        AND B-ORDTRN.OP_DATE     >= LD_DAT  NO-LOCK:
                        RUN insur\funds\SetFundBal.p (BUFFER B-ORDTRN).
                        IF RETURN-VALUE <> "" THEN UNDO Roll_back,RETURN "Could Not set Fund Balance".
                    END.
                END.
        END. /*for each*/
    END. /*do*/
END. /* for each*/

FIND FUNDRATE WHERE FUNDRATE.RateYear  = string(year(ordplace.ORDPLACE_DATE)) and
                    FUNDRATE.FundMonth = int(MONTH(ordplace.ORDPLACE_DATE)) AND 
                    FUNDRATE.FundCode  = ordplace.fundcode NO-LOCK NO-ERROR.
IF NOT AVAILABLE Fundrate THEN RETURN "Couldn't find FundRate Record" + FUNDRATE.FundCode + "- " + string(FUNDRATE.FundMonth) + "/" + string(FUNDRATE.RateYear) .
   
FIND funds WHERE funds.fundcode = ordplace.fundcode NO-LOCK NO-ERROR.
IF NOT AVAILABLE funds THEN RETURN "Funds Records not found: " + ordplace.fundcode.

ASSIGN ORDPLACE.ORDPLACE_Status  = "W"
       ORDPLACE.ORDPLACE_DATE    = TODAY
       ORDPLACE.Received_Part    = 0
       ORDPLACE.Received_Units   = 0
       ORDPLACE.Received_Amounts = 0
       ORDPLACE.Received_VDate   = ?
       ORDPLACE.SBIDPVALUE       = ROUND(FUNDRATE.SBIDValue[DAY(ordplace.ORDPLACE_DATE)] * MAX(FUNDS.OfferCoefficient,1),7)
       ORDPLACE.SASKPVALUE       = ROUND(FUNDRATE.SASKValue[DAY(ordplace.ORDPLACE_DATE)] * MAX(FUNDS.OfferCoefficient,1),7).

 cLogMsg = "Order Place record No: " + string(ordplace.ORDPLACE_NO) + "/" + string(ordplace.ORDPLACE_SEQ) + " was deleted on " + string(TODAY,"99/99/9999").
 RUN DBSysLog IN DQ-LIB1 ("Funds", "confirm_rollback", 90, cLogMsg) NO-ERROR.


find codes where codes.tbl_name = "_semaphores" and 
                  codes.CODE    = "order_place"  
            exclusive-lock no-wait no-error.
if available codes then do:
   assign CODES.Eng_Short  = ""
          CODES.Frn_Short = "". 
end.   

RETURN "".
