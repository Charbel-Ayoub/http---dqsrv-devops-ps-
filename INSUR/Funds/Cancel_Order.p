/***********************************
    File    insur\Funds\cancel_Order.p
            A.El-Khoury
            21/8/2002
************************************/
 &SCOPED-DEFINE allowed_types       "8,9"
 
 DEF INPUT  PARAMETER   PC_FISCAL   AS CHAR     NO-UNDO.
 DEF INPUT  PARAMETER   PC_STATION  AS CHAR     NO-UNDO.
 DEF INPUT  PARAMETER   PI_ORDNO    AS INT      NO-UNDO.
 DEF INPUT  PARAMETER   PC_OPT      AS CHAR     NO-UNDO.
 
 
 DEF VAR LL_work AS LOG NO-UNDO.
 DEF VAR LC_REF  AS CHAR NO-UNDO.
 DEF VAR LR_RECID AS RECID NO-UNDO.
 DEF BUFFER B-ORDHDR FOR ORDHDR.

     FIND ORDHDR WHERE ORDHDR.Fiscal_Year    = PC_FISCAL
                   AND ORDHDR.Station_No     = PC_Station 
                   AND ORDHDR.Order_No       = Pi_ordno NO-LOCK NO-ERROR.
     IF NOT AVAILABLE ORDHDR THEN RETURN "Order Header not Found".
     IF ORDHDR.OrdHdr_Status <> "W" THEN RETURN "Can't Cancel Order (Processed)".
     if lookup( ORDHDR.Trns_Type, {&allowed_types}) = 0 THEN RETURN "Cancellaction not Allowed on this type of orders".

     ll_work = CAN-FIND(FIRST orddet WHERE ORDdet.Fiscal_Year = ORDHDR.Fiscal_Year
                                       AND ORDdet.Station_No  = ORDHDR.Station_No
                                       AND ORDdet.Order_No    = ORDHDR.Order_No
                                       AND INDEX("WU",ORDDET.OrdDet_Status) = 0 NO-LOCK).
     IF LL_WORK THEN RETURN "Can't Cancel Order. Partialy processed".
     IF PC_OPT = "U" THEN DO:   /****cancel Order********/
         CANCL-ORDER:
         DO TRANSACTION 
            ON ERROR  UNDO CANCL-ORDER, RETURN "ERROR"
            ON ENDKEY UNDO CANCL-ORDER, RETURN "ERROR"
            ON STOP   UNDO CANCL-ORDER, RETURN "ERROR"
            ON QUIT   UNDO CANCL-ORDER, RETURN "ERROR":
            FIND B-ORDHDR WHERE RECID(B-ORDHDR) = RECID(ORDHDR) EXCLUSIVE NO-WAIT NO-ERROR.
            IF NOT AVAILABLE B-ORDHDR THEN DO:
                IF LOCKED B-ORDHDR THEN UNDO CANCL-order, RETURN "Order is Locked".
                UNDO CANCL-order, RETURN "Order not Found".
            END.
            FOR EACH orddet WHERE ORDdet.Fiscal_Year = ORDHDR.Fiscal_Year
                              AND ORDdet.Station_No  = ORDHDR.Station_No
                              AND ORDdet.Order_No    = ORDHDR.Order_No:
                IF ORDDET.ORDORG_UNIT <> 0 THEN DO:
                   RUN INSUR\FUNDS\SETFUNDHOLD.P ("R",ORDHDR.PIN,ORDHDR.Acc_Key,ORDDET.FUNDCODE,ORDDET.ORG_CurCode,
                                                  TODAY,ORDDET.ORDORG_UNIT).
                   IF RETURN-VALUE <> "" THEN UNDO CANCL-ORDER, RETURN "Could not Release Hold".
                END.
                ASSIGN ORDDET.OrdDet_Status = "C"
                       ORDDET.OrdDet_SDate  = TODAY.
            END.
            ASSIGN ORDHDR.OrdHdr_Status = "C"
                   ORDHDR.OrdHdr_SDATE  = TODAY.
		   /************/
            LC_REF = "#O" + ORDHDR.Fiscal_Year + "-" + ORDHDR.Station_No + "-" + STRING(ORDHDR.Order_No).
			FOR EACH ulptrans WHERE ULPTRANS.TRN_HDR CONTAINS LC_REF NO-LOCK:
				LR_RECID = RECID(ULPTRANS).
				LEAVE.
			END.
            IF LR_RECID <> ? THEN do:
               FIND ULPTRANS WHERE RECID(ULPTRANS) = LR_RECID exclusive-LOCK no-wait NO-ERROR.
			   if not available ulptrans then do:
			      if locked ulptrans then UNDO CANCL-order, RETURN "Transaction is Locked".
			   end.
			   IF AVAILABLE ULPTRANS THEN DO:
			      ulptrans.trn_rectyp = "4".
			   END.
               IF AVAILABLE ULPTRANS AND NUM-ENTRIES(ULPTRANS.Surr_out_Acc) > 8 AND entry(9,ULPTRANS.Surr_out_Acc) <> "" THEN DO:
  				  FIND FIRST POLCOM WHERE POLCOM.REC_TYPE  = "1" 
					   				  AND POLCOM.PRODUCT   = ULPTRANS.PRODUCT
									  AND POLCOM.POLICY_NO = ULPTRANS.POLICY_NO EXCLUSIVE NO-WAIT NO-ERROR.
				  IF NOT AVAILABLE POLCOM THEN DO:
					 IF LOCKED POLCOM THEN UNDO CANCL-order, RETURN "POLICY is Locked".
					 UNDO CANCL-order, RETURN "POLICY not Found".
				  END.
                  POLCOM.STATUS_CODE = entry(9,ULPTRANS.Surr_out_Acc).
			   END.
			END.
			/*********/
         END.
     END.
 RETURN "".
