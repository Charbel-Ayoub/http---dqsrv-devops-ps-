/*    File: insur\ALPIrgPrem.i
   Purpose: Issue ALP Irregular Premium if any 
*/
DEF BUFFER R-ULPTRANS FOR ULPTRANS.
IF PRODUCT.ALProduct and LOOKUP(GC_CODIR,"ADIR") > 0 THEN DO:
   FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
   IF AVAILABLE SMAALP AND SMAALP.Bst_amt <> 0 THEN DO:
      /* If New Policy then Create ULPTRANS Record */
      IF LL_NewPolicy THEN DO:
         CREATE ULPTRANS.
         ASSIGN ULPTRANS.TRN_TYPE = "I"
                ULPTRANS.Trn_Fiscal = GC_FISCAL
                ULPTRANS.Trn_refer  = NEXT-VALUE(TrnSeq).
		/*		
				- ((GI_UserNo * 1000) + INTEGER(GC_Station)).
         GET-TRSREF:
         REPEAT:
            FIND LAST R-ULPTRANS WHERE R-ULPTRANS.TRN_TYPE   = ULPTRANS.TRN_TYPE
                                   AND R-ULPTRANS.Trn_Fiscal = ULPTRANS.Trn_Fiscal
								   and R-ULPTRANS.Trn_refer  > 0
                                 NO-LOCK NO-ERROR.
            LI_WORK = (IF AVAILABLE R-ULPTRANS THEN R-ULPTRANS.Trn_refer ELSE 0) + 1.
            ASSIGN ULPTRANS.Trn_refer = LI_WORK NO-ERROR.
            IF NOT ERROR-STATUS:ERROR AND LI_WORK > 0 THEN LEAVE GET-TRSREF.
         END.
		 */
         ASSIGN ULPTRANS.Trn_date     = TODAY
                ULPTRANS.trn_Time     = STRING(TIME,"HH:MM:SS")
                ULPTRANS.trn_rectyp   = "2"
                ULPTRANS.AgencyNo     = INT(GC_AGENCY)
                ULPTRANS.Cur_Code     = POLCOM.CUR_CODE
                ULPTRANS.PIN          = POLCOM.INSPIN
                ULPTRANS.Product      = POLCOM.PRODUCT
                ULPTRANS.Policy_No    = POLCOM.POLICY_NO
                ULPTRANS.Pol_SerNo    = POLCOM.POL_SERNO
                ULPTRANS.trn_status   = "W"
                ULPTRANS.User_No      = GI_USERNO
                ULPTRANS.trn_dCost    = (ENTRY(5,smaalp.BstFnd,"|") = "yes")
                ULPTRANS.trn_cost     = dec(ENTRY(6,smaalp.BstFnd,"|"))
                ULPTRANS.Trn_Amount   = SMAALP.Bst_amt - (IF ENTRY(5,smaalp.BstFnd,"|") = "yes" then dec(ENTRY(6,smaalp.BstFnd,"|")) else 0)
                ULPTRANS.Trn_Fees     = DEC(ENTRY(7,smaalp.BstFnd,"|"))
                ULPTRANS.Fund_out     = ""
                ULPTRANS.Fee_OutDisc  = 0
                ULPTRANS.Surr_out_Acc = "" 
                ULPTRANS.Fee_InDisc   = 0
                ULPTRANS.Fund_in      = "".

         DO LI_WORK = 1 TO NUM-ENTRIES(ENTRY(3,smaalp.BstFnd,"|")):
             ASSIGN ULPTRANS.Fund_in = ULPTRANS.Fund_in  + "," + ENTRY(LI_WORK,ENTRY(3,smaalp.BstFnd,"|")) + "=" +
                                                                       ENTRY(LI_WORK,ENTRY(4,smaalp.BstFnd,"|")).
         END.
         ASSIGN ULPTRANS.Fund_in    = SUBSTR(ULPTRANS.Fund_in,2).
             
         RUN insur\IssueIrregular.p (BUFFER POLCOM,
                                     BUFFER PRODUCT,
                                     BUFFER PRODSTR,
                                     BUFFER SYSENV,
                                     BUFFER ULPTRANS).
         IF RETURN-VALUE <> "" THEN 
            UNDO ISSUE-BLOCK, RETURN RETURN-VALUE.
      END.
   END.
END.
