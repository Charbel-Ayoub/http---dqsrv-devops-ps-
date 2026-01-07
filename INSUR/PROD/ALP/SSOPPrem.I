/*    File: insur\SSOPPrem.i
   Purpose: Issue ALP Starting State of Portfolio Premium if any 
*/


DEFINE NEW SHARED TEMP-TABLE T-ULPTRANS NO-UNDO LIKE ULPTRANS.

LRTRN = TRUE.
FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
IF AVAILABLE SMAALP AND PRODUCT.ALProduct AND SMAALP.SoPortFolio > 0 THEN DO:
     CREATE T-ULPTRANS.
     ASSIGN T-ULPTRANS.TRN_TYPE     = "B"
            T-ULPTRANS.Trn_Fiscal   = GC_FISCAL
            T-ULPTRANS.Trn_refer    = 0
            T-ULPTRANS.Trn_date     = TODAY
            T-ULPTRANS.trn_Time     = STRING(TIME,"HH:MM:SS")
            T-ULPTRANS.trn_rectyp   = "B"
            T-ULPTRANS.AgencyNo     = INT(GC_AGENCY)
            T-ULPTRANS.Cur_Code     = POLCOM.CUR_CODE
            T-ULPTRANS.PIN          = POLCOM.INSPIN
            T-ULPTRANS.Product      = POLCOM.PRODUCT
            T-ULPTRANS.Policy_No    = POLCOM.POLICY_NO
            T-ULPTRANS.Pol_SerNo    = POLCOM.POL_SERNO
            T-ULPTRANS.trn_status   = "W"
            T-ULPTRANS.User_No      = GI_USERNO
            T-ulptrans.trn_vdate    = TODAY 
            T-ULPTRANS.TRN_SHDR     = "3" 
            T-ULPTRANS.Acc_Type     = "PRM" 
            T-ULPTRANS.Trn_Amount   = SMAALP.SoPortFolio
            T-ULPTRANS.Trn_Fees     = 0
            T-ULPTRANS.trn_dCost    = NO 
            T-ULPTRANS.trn_cost     = POLCOM.Fixed_Stamps 
            T-ULPTRANS.Fund_out     = "" 
            T-ULPTRANS.Fee_OutDisc  = 0
            T-ULPTRANS.Surr_out_Acc = "" 
            T-ULPTRANS.Fee_InDisc   = 0
            T-ULPTRANS.Fund_in      = SMAALP.PRMFND.

         RUN insur\Prod\ALP\IssueBSTPrm.p (BUFFER POLCOM,
                                           BUFFER PRODUCT,
                                           BUFFER PRODSTR,
                                           BUFFER SYSENV,
                                           BUFFER T-ULPTRANS).
         IF RETURN-VALUE <> "" THEN LRTRN = FALSE.
END.
