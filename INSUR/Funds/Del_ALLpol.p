/* =======================================================================
      FILE: lib\del_AlpAll.p
   PURPOSE: Delete ALPRODUCT POLICIES
    AUTHOR: 
==========================================================================*/
DEF BUFFER B-POLCOM FOR POLCOM.

   FOR EACH PRODUCT WHERE LOOKUP(PRODUCT.PRODUCT,"VUP,VUE,IPP,MBA") > 0 NO-LOCK,
       EACH POLCOM WHERE POLCOM.PRODUCT = PRODUCT.PRODUCT NO-LOCK:
       IF CAN-FIND(FIRST FLEETPOL WHERE FLEETPOL.REC_TYPE  = POLCOM.REC_TYPE
                                    AND FLEETPOL.PRODUCT   = POLCOM.PRODUCT
                                    AND FLEETPOL.POLICY_NO = POLCOM.POLICY_NO NO-LOCK) THEN do:

           FOR EACH FLEETDET WHERE ims.FLEETDET.Pol_SerNo = POLCOM.Pol_SerNo:
               DELETE FLEETDET.
           END.
           NEXT.
       END.
       FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-POLCOM THEN RETURN "ERROR".                                    
       FOR EACH POLATM WHERE POLATM.POL_SERNO = POLCOM.POL_SERNO:
           DELETE POLATM.
       END.

       FOR EACH POLSPCL WHERE POLSPCL.POL_SERNO = POLCOM.POL_SERNO:
           DELETE POLSPCL.
       END.
       FOR EACH POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo:
           DELETE POLSMA.
       END.
       FOR EACH POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo:
           DELETE POLSdata.
       END.
       FOR EACH DOCPRINT WHERE DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo:
           DELETE DOCPRINT.
       END.
       FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo:
           DELETE FACESS.
       END.
       FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                          AND CESSION.Policy_No = POLCOM.Policy_No
                          AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo:
           DELETE CESSION.
       END.
       FOR EACH SUBFYL WHERE SUBFYL.Pol_SerNo   = POLCOM.Pol_SerNo:
           FOR EACH COMFILE WHERE COMFILE.ComSerNo    = SUBFYL.Sub_SerNo:
               DELETE COMFILE.
           END.
           DELETE SUBFYL.
       END.
       IF POLCOM.REC_TYPE = "1" THEN DO:
          FOR EACH UNPAID WHERE UNPAID.Product       = POLCOM.Product
                            AND UNPAID.Policy_No     = POLCOM.Policy_No:
              FOR EACH UNPDET WHERE UNPDET.ReferCode = UNPAID.ReferCode
                                AND UNPDET.SerialNo  = UNPAID.SerialNo:
                  DELETE UNPDET.
              END.
              FOR EACH CFLOWSTL WHERE CFLOWSTL.ReferCode = UNPAID.ReferCode
                                  AND CFLOWSTL.SerialNo  = UNPAID.SerialNo:
                  FOR EACH CFLOWTRN WHERE CFLOWTRN.CFYear  = CFLOWSTL.CFYear
                                      AND CFLOWTRN.CFDocNo = CFLOWSTL.CFDocNo:
                      FOR EACH CFLOWDET WHERE CFLOWDET.CFYear  = CFLOWTRN.CFYear
                                          AND CFLOWDET.CFDocNo = CFLOWTRN.CFDocNo:
                          DELETE CFLOWDET.              
                      END.
                      DELETE CFLOWTRN.
                  END.
                  DELETE CFLOWSTL.
              END.
              DELETE UNPAID.
          END.
          FOR EACH INSURED WHERE INSURED.Product   = POLCOM.Product
                             AND INSURED.Policy_No = POLCOM.Policy_No:
              DELETE INSURED.
          END.
       END.
       FOR EACH PACKAGES WHERE PACKAGES.Rec_Type  = POLCOM.REC_TYPE
                           AND PACKAGES.Product   = POLCOM.Product
                           AND PACKAGES.Policy_No = POLCOM.Policy_No:
          DELETE PACKAGES.
       END.
       DELETE B-POLCOM.
   END.
   /*****************************/
   FOR EACH SMAMVI:
       DELETE SMAMVI.
   END.
   /*****************************/
   FOR EACH SMALIFE:
       DELETE SMALIFE.
   END.
   /*****************************/
   FOR EACH SMAALP:
       DELETE SMAALP.
   END.
   FOR EACH ALPINS:
       DELETE ALPINS.
   END.
   FOR EACH ALPINScvr:
       DELETE ALPINScvr.
   END.
   FOR EACH ALPDPND:
       DELETE ALPDPND.
   END.
   FOR EACH ALPTRM:
       DELETE ALPTRM.
   END.
   /*****************************/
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
   FOR EACH ORDMFEE:
       DELETE ORDMFEE.
   END.
   FOR EACH ORDRISK:
       DELETE ORDRISK.
   END.
   
   for each ulpalert:
       delete ulpalert.
   end.
   for each ulptrans:
       delete ulptrans.
   end.
   FOR EACH ccollect:
       DELETE ccollect.
   END.
   FOR EACH ccbatch:
       DELETE ccbatch.
   END.
   RETURN "".

