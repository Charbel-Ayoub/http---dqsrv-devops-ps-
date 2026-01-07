/* =======================================================================
      FILE: lib\del_order.p
   PURPOSE: Delete orders for a specific pin.
    AUTHOR: Reina
==========================================================================*/

&SCOPED-DEFINE  TEST-ACC        4444

DEFINE INPUT PARAMETER LALL AS LOG NO-UNDO.

DEF VAR LI_COUNTER      AS INT   INIT 0   NO-UNDO.
DEF BUFFER B-ORDHDR      FOR ORDHDR.
DEF BUFFER B-ORDDET      FOR ORDDET.
DEF BUFFER B-ORDTRN      FOR ORDTRN.
DEF BUFFER B-FUNDBAL     FOR FUNDBAL.

/*IF LALL THEN DO:*/
   FOR EACH PRODUCT WHERE PRODUCT.ALPRODUCT NO-LOCK:
       FIND FIRST POLCOM WHERE POLCOM.PRODUCT       = PRODUCT.PRODUCT
                           AND POLCOM.REC_TYPE      = "1"
                           AND POLCOM.STATUS_CODE   = "I" NO-LOCK NO-ERROR.
       IF AVAILABLE POLCOM THEN RETURN "".
   END.
   FOR EACH ORDHDR:
       DELETE ORDHDR.
   END.

   FOR EACH ORDDET:
       DELETE ORDDET.
   END.
   FOR EACH ORDTRN:
       DELETE ORDTRN.
   END.
   FOR EACH FUNDBAL:
       DELETE FUNDBAL.
   END.
   FOR EACH ORDPLACE:
       DELETE ORDPLACE.
   END.
   FOR EACH ORDSUM:
       DELETE ORDSUM.
   END.
   /*
   FOR EACH ORDMFEE:
       DELETE ORDMFEE.
   END.
   for each ulptrans:
       delete ulptrans.
   end.
   */
   RETURN "". 
/*END.*/

/*
del-trns:
DO TRANSACTION 
      ON ERROR  undo del-trns, RETURN "ERROR"
      ON ENDKEY undo del-trns, RETURN "ERROR"
      ON STOP   undo del-trns, RETURN "ERROR"
      ON QUIT   undo del-trns, RETURN "ERROR":
        
        IF LI_COUNTER > 100 THEN undo del-trns, LEAVE.
        ASSIGN LI_COUNTER = LI_COUNTER + 1.        
        
        FOR EACH B-ORDHDR WHERE B-ORDHDR.PIN                = {&TEST-ACC}               NO-LOCK,
            EACH B-ORDDET WHERE B-ORDDET.Fiscal_Year        = B-ORDDET.Fiscal_Year
                            AND B-ORDDET.Station_No         = B-ORDHDR.Station_No
                            AND B-ORDDET.Order_No           = B-ORDHDR.Order_No         NO-LOCK:
            
            FOR EACH B-ORDTRN WHERE B-ORDTRN.Fiscal_Year    = B-ORDDET.Fiscal_Year
                                AND B-ORDTRN.Station_No     = B-ORDDET.Station_No
                                AND B-ORDTRN.Order_No       = B-ORDDET.Order_No 
                                AND B-ORDTRN.Order_Seq      = B-ORDDET.Order_Seq        NO-LOCK:
                    FIND FUNDBAL WHERE FUNDBAL.Fiscal_Year  = B-ORDTRN.Fiscal_Year
                                 AND FUNDBAL.PIN            = B-ORDTRN.PIN
                                 AND FUNDBAL.Acc_Key        = B-ORDTRN.Acc_Key
                                 AND FUNDBAL.FundCode       = B-ORDTRN.FundCode
                               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                    IF NOT AVAILABLE FUNDBAL THEN DO:
                        IF LOCKED FUNDBAL THEN undo del-trns, RETRY.
                    END.
                    ELSE DO:
                        IF FUNDBAL.PIN = {&TEST-ACC} THEN DELETE FUNDBAL.
                        ELSE DO:
                            RUN INSUR\FUNDS\fixFundBal.p(BUFFER B-ORDTRN).
                            IF RETURN-VALUE <> ""  THEN undo del-trns, RETURN RETURN-VALUE.
                        END.
                    END.
                    
                    FIND ORDTRN WHERE RECID(ORDTRN) = RECID(B-ORDTRN) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                    IF NOT AVAILABLE ORDTRN THEN DO:
                        IF LOCKED ORDTRN THEN undo del-trns, RETRY.
                        ELSE undo del-trns, RETURN "1-ORDTRN Not Available".
                    END.
                    DELETE ORDTRN.                    
                    
            END.  /* FOR EACH ORDTRN*/
            
            FIND ORDDET WHERE RECID(ORDDET) = RECID(B-ORDDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE ORDDET THEN DO:
                IF LOCKED ORDDET THEN undo del-trns, RETRY.
                ELSE undo del-trns, RETURN "1-ORDDET Not Available".
            END.
            DELETE ORDDET.
    END.  /* EACH ORDHDR*/
    FOR EACH B-ORDHDR WHERE B-ORDHDR.PIN                = {&TEST-ACC}               NO-LOCK:
        FIND ORDHDR WHERE RECID(ORDHDR) = RECID(B-ORDHDR) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE ORDHDR THEN DO:
            IF LOCKED ORDHDR THEN undo del-trns, RETRY.
            ELSE undo del-trns, RETURN "1-ORDHDR Not Available".
        END.
        DELETE ORDHDR.
    END.
END.      /*TRANSACTION*/              
*/
/* EOF lib\fixFundBal.p */
