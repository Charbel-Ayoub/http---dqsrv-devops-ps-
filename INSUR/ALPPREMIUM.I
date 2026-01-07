/* Generate extra premium records for alp products 
    parameter {1} = "P" Premium
*/

DEF VAR Lrtrn    AS LOG     NO-UNDO.

ASSIGN Lrtrn    = TRUE.

IF LOOKUP(gc_codir,"ADIR") = 0  THEN do:
	FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
	IF NOT AVAILABLE SMAALP THEN do:
	   Lrtrn = FALSE.
	end.
	IF Lrtrn THEN DO:
		FIND ALPSUBS WHERE ALPSUBS.ReferCode = UNPAID.REFERCODE 
					   AND ALPSUBS.SerialNo  = UNPAID.SerialNo 
					   EXCLUSIVE NO-WAIT NO-ERROR.
		IF NOT AVAILABLE ALPSUBS THEN DO:
		   CREATE  ALPSUBS.
		   ASSIGN  ALPSUBS.ReferCode    = UNPAID.REFERCODE 
				   ALPSUBS.SerialNo     = UNPAID.SerialNo
				   ALPSUBS.Pol_SerNo    = polcom.pol_serno
				   ALPSUBS.Policy_No    = polcom.policy_no
				   ALPSUBS.Product      = polcom.product
				   ALPSUBS.AgencyNo     = POLCOM.AgencyNo
				   ALPSUBS.Cur_Code     = POLCOM.CUR_CODE
				   ALPSUBS.Endors_No    = SUBFYL.Endors_No
				   ALPSUBS.Inception    = subfyl.inception
				   ALPSUBS.Issued       = subfyl.issued
				   ALPSUBS.CPT_REF      = ""
				   ALPSUBS.POL_ACC_NO   = smaalp.pol_acc_no
				   ALPSUBS.Cr_acc_done  = (NOT PRODUCT.ULPRODUCT) /* NO*/
				   ALPSUBS.Prem_no      = 0
				   ALPSUBS.Fees_bank    = 0
				   ALPSUBS.Acq_bank     = 0 
				   ALPSUBS.InsAge       = 0
				   ALPSUBS.Fees_ins     = SMAALP.frqFees_Amt 
				   ALPSUBS.Acq_Ins      = SMAALP.FRQAcq_Amt 
				   ALPSUBS.Aloc_amt     = SMAALP.frqAloc_Amt 
				   ALPSUBS.Rsk_Prm      = SMAALP.frqRsk_Prm 
				   ALPSUBS.Fundcode     = smaalp.PrmFnd 
				   ALPSUBS.Issu_Type    = "{1}"
				   ALPSUBS.Pol_year     = SMAALP.Pol_year.
           IF ALPSUBS.Issu_Type = "P" THEN ASSIGN ALPSUBS.Issu_Type = "A".
           IF ALPSUBS.Issu_Type = "1" THEN ASSIGN ALPSUBS.Aloc_amt = SUBFYL.FC_Net 
                                                  ALPSUBS.Fees_ins = 0
                                                  ALPSUBS.Acq_Ins  = 0
                                                  ALPSUBS.Rsk_Prm  = 0
                                                  ALPSUBS.POL_ACC_NO = "".
           IF ALPSUBS.Issu_Type = "1" THEN ASSIGN ALPSUBS.Issu_Type = "A".
           IF ALPSUBS.Issu_Type = "I" THEN ASSIGN ALPSUBS.Aloc_amt = SUBFYL.FC_Net 
                                                  ALPSUBS.Fees_ins = 0
                                                  ALPSUBS.Acq_Ins  = 0
                                                  ALPSUBS.Rsk_Prm  = 0
                                                  ALPSUBS.POL_ACC_NO = "".



        END.
        ASSIGN ALPSUBS.Status_date  = TODAY
			   ALPSUBS.Sub_Status   = UNPAID.Prm_Status.
        RUN INSUR\FUNDS\PLCUNPORDR.P(BUFFER UNPAID).
		IF RETURN-VALUE <> "" THEN Lrtrn = FALSE.
        
	END.
end.
