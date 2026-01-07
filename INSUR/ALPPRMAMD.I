/*    File: insur\ALPPRMAMD.i
   Purpose: ALP Amendment PREMIUM ISSUING  
*/
DEF VAR LRTRN AS LOG NO-UNDO.
LRTRN = TRUE.

IF LOOKUP(gc_codir,"ADIR") > 0  THEN LRTRN = FALSE.
IF  LRTRN THEN DO:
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
				   ALPSUBS.POL_ACC_NO   = SMAALP.POL_ACC_NO + SMAALP.POL_CPT_NO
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
				   ALPSUBS.Issu_Type    = "A"
				   ALPSUBS.Pol_year     = SMAALP.Pol_year.
		END.
        ASSIGN ALPSUBS.Status_date  = TODAY
			   ALPSUBS.Sub_Status   = UNPAID.Prm_Status.
        IF PRODUCT.ULPRODUCT THEN DO:
           RUN INSUR\FUNDS\FIXAMDORD.P (BUFFER B-POLCOM,BUFFER POLCOM, unpaid.refercode, UNPAID.SERIALNO, 
                                        OUTPUT ALPSUBS.Aloc_amt, OUTPUT ALPSUBS.Rsk_Prm, 
                                        OUTPUT ALPSUBS.Fees_ins, OUTPUT ALPSUBS.Acq_Ins).
           IF RETURN-VALUE <> "" THEN LRTRN = FALSE.
           ASSIGN ALPSUBS.Cr_acc_done  = YES.
        END.
    END.
END.

IF LOOKUP(gc_codir,"ADIR") > 0  THEN LRTRN = TRUE.
