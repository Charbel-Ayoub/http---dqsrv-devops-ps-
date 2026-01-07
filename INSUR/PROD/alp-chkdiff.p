{incl\VarFunctions.i}
      
DEF INPUT PARAMETER PI_Polserno     AS INT  NO-UNDO.
DEF INPUT PARAMETER PC_SESSION_KEY  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_type         AS CHAR NO-UNDO.
DEF INPUT PARAMETER pc_ref          AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_result      AS CHAR NO-UNDO.

DEF VAR LC_benef                    AS CHAR NO-UNDO.
DEF VAR LC_Nbenef                   AS CHAR NO-UNDO.
DEF VAR LC_PAIDBY                   AS CHAR NO-UNDO.
DEF VAR LC_PRDALP                   AS CHAR NO-UNDO.
DEF VAR LI_FLTSEQ                   AS INT  NO-UNDO.
DEF VAR ll_educationPlan            AS LOG  NO-UNDO.
DEF VAR LC_work                     AS CHAR NO-UNDO.
DEF VAR LC_idepend                  AS CHAR NO-UNDO.
DEF VAR LC_detail                   AS CHAR NO-UNDO.
DEF VAR LC_old                      AS CHAR NO-UNDO.
DEF VAR LC_delm                     AS CHAR NO-UNDO.
DEF VAR LC_work1                    AS CHAR NO-UNDO.
DEF VAR lc_nwdetail                 AS CHAR NO-UNDO.
DEF VAR LC_occup                    AS CHAR NO-UNDO.
DEF VAR LC_loc                      AS CHAR NO-UNDO.
DEF VAR Li_agenow                   AS INT  NO-UNDO.
DEF VAR li_rtage                    AS INT  NO-UNDO.
DEF VAR li_strno                    AS INT  NO-UNDO.
DEF VAR ld_inc                      AS DATE NO-UNDO.
DEF VAR i                           AS INT  NO-UNDO.
DEF VAR LD_Sum                      AS DEC  NO-UNDO. 
DEF VAR LC_Type                     AS CHAR NO-UNDO.
DEF VAR LC_string                   AS CHAR NO-UNDO.

ASSIGN LC_delm = "^".


IF NUM-ENTRIES(PC_Type,",") > 1 THEN DO: 
    ASSIGN LC_Type = ENTRY(2,PC_Type,",")
           PC_Type = ENTRY(1,PC_Type,",").
END.
ELSE ASSIGN LC_Type = "C".
FIND POLCOM WHERE POLCOM.POL_SERNO = PI_PolSerno NO-LOCK NO-ERROR.
if avail polcom then do:
   
   	RUN INSUR\PROD\GETFLEETPRD.p (BUFFER POLCOM, OUTPUT LC_PRDALP,OUTPUT LI_FLTSEQ).
    RUN INSUR\PROD\ALPGETSTR.p (LC_PRDALP,LI_FLTSEQ,"EducationPlan",polcom.cur_code,output lc_work).
    FIND PRODSTR WHERE PRODSTR.Product = LC_PRDALP 
                   AND PRODSTR.STR_NO  = LI_FLTSEQ NO-LOCK NO-ERROR.
    if available prodstr then assign li_strno = PRODSTR.str_no.

    ASSIGN ll_EducationPlan = (trim(lc(lc_work)) = "yes" or trim(lc(lc_work)) = "true").
 

    IF POLCOM.CC_SEQ > 0 THEN DO:
		FIND CRCARDS WHERE CRCARDS.PIN     = POLCOM.ACC_PIN
					   AND CRCARDS.CC_SEQ  = POLCOM.CC_SEQ NO-LOCK NO-ERROR.
 	    IF AVAIL CRCARDS THEN ASSIGN LC_PAIDBY =  string(CRCARDS.CC_NO).
	END.
    
    
    find SMAALP where SMAALP.pol_serno = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    if avail SMAALP then DO:

    find alpins where alpins.pol_serno = polcom.pol_serno and 
    	    			  alpins.pin       = polcom.inspin no-lock no-error.
        if available alpins THEN do:
            IF alpins.InsDOB <> ? then do:
               RUN lib\Get-Age.p (ALPINS.InsDob,polcom.inception, SMAALP.AgeCompMthod,OUTPUT LI_AgeNow).
            end.
            find Location WHERE LOCATION.Loc_code = string(alpins.AnsOfQuestions) no-lock no-error.
        	IF available location then assign lc_loc = location.loc_code.
            FIND PROFESSION WHERE PROFESSION.Prof_code = alpins.Prof_Code NO-LOCK NO-ERROR.
        	if available profession then ASSIGN lc_occup = trim(string(alpins.Prof_Code)).
        end.
        ASSIGN li_rtage = SMAALP.payprd + li_ageNow.
        FIND FIRST polspcl WHERE polspcl.pol_serno = polcom.pol_serno 
                             AND polspcl.rectype = "8" 
                             AND POLSPCL.RecNo = 1 
                           NO-LOCK NO-ERROR.
	    IF AVAILABLE POLSPCL THEN ASSIGN LC_Benef = replace(POLSPCL.DETAILS,CHR(13),"&").
        
        IF smaalp.BenfType = "N" THEN DO:
           FIND FIRST POLSPCL WHERE POLSPCL.Pol_SerNo   = Pi_PolSerNo
		                        AND POLSPCL.RecType     = "T"   
        		                AND POLSPCL.RecNo       = 1 
                              NO-LOCK NO-ERROR.
            IF AVAILABLE POLSPCL THEN DO:    
                ASSIGN LC_nbenef = POLSPCL.DETAILS.
            END.
        END.
        IF ll_EducationPlan  then do:
           for each ALPDPND WHERE ALPDPND.POL_SERNO = Pi_POLSERNO NO-LOCK:
            	assign lc_idepend = lc_idepend + "@" + ALPDPND.dp_name  + "@" + 
    		                        string(ALPDPND.Dp_unv_st_Age) + "@" + 
	           		               (IF ALPDPND.Dp_DoBirth   <> ?  THEN string(ALPDPND.Dp_DoBirth,"99/99/9999")
                                    else "") + "@" +
			                        string(ALPDPND.Dp_CvrC_pct).
           END.
        END.
        ASSIGN lc_idepend = SUBSTR(lc_idepend,2,LENGTH(lc_idepend)).
        
        
        ASSIGN LC_detail = string(POLCOM.Pay_Frq)           + LC_delm +      /* frequency*/
                           string(POLCOM.Net_Frq)           + LC_delm +      /* premium*/
                           string(SMAALP.bst_amt)           + LC_delm +      /*Irregular Premium */   
                           string(SMAALP.varrate)           + LC_delm +      /* yearly variation*/
                           string(SMAALP.payprd)            + LC_delm +      /* payment period */
                           string(polcom.NEXT_premium)      + LC_delm +      /* differ by  */
                           string(SMAALP.Retir_opt)         + LC_delm +      /* Benefits Payable*/
                           string(SMAALP.annuity_year)      + LC_delm +      /* Annuity # of years  */
                           string(smaalp.PrmFnd)            + LC_delm +      /* regular Fund*/
                           string(smaalp.BstFnd)            + LC_delm +      /* Irregular Fund*/
                           string(smaalp.BenfType)          + LC_delm +      /* Beneficiary type*/
                           string(LC_Benef)                 + LC_delm +      /* Beneficiary Details*/
                           string(smaalp.benfcvbl)          + LC_delm +      /* Irrevocable */  
                           string(LC_IDEPEND)               + LC_delm +      /* dEPENDANT */
                           string(SMAALP.polderoga)         + LC_delm +      /* Derogation */
                           string(LC_PAIDBY)                + LC_delm +      /* Account Number*/ 
                           STRING(li_rtage)                 + LC_delm +      /* Retirement Age */
                           STRING(lc_occup)                 + LC_delm +      /* Occupation */
                           STRING(lc_loc)                   + LC_delm +      /* Location */                 
                           STRING(smaalp.cvra_decreasing)   + LC_delm +      /* Decreasing ? */
                           STRING(smaalp.ptd_pct_dth)       + LC_delm +      /* PTD ?  */
                          /* STRING(smaalp.ann_year)          + LC_delm +  */    /* Amount */
                           STRING(smaalp.cvra_var)          + LC_delm +      /* Variable */
                           STRING(smaalp.sar_type)          + LC_delm +      /* (Cash + AccCash) or Max()*/
                           STRING(smaalp.cvra_amt)          + LC_delm +      /* Capital */
                           STRING(polcom.rec_type)          + LC_delm +      /* Rec type*/
                           STRING(polcom.policy_no)         + LC_delm +      /* Policy no*/
                           STRING(polcom.product) .                           /* Product*/

        /*IF pc_ref = "chkdiff" THEN do:*/
            FOR EACH UWQANSWER WHERE UWQANSWER.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
               ASSIGN LC_STRING = LC_STRING + TRIM(UWQANSWER.QS_CODE) + "@" +  TRIM(UWQANSWER.UR_Code) 
                                + "@" + TRIM(UWQANSWER.UW_ANSWER) + "@" + TRIM(UWQANSWER.UW_detail).
            END.
            ASSIGN LC_detail = LC_detail + LC_delm + STRING(polcom.uwreq) + LC_delm + LC_string.
       /* END.*/
        RUN insur\prod\getascisum.p (LC_detail,2, OUTPUT ld_sum).
        ASSIGN LC_detail = STRING(ld_sum).
        
    END. /*Available SMAALP*/
    ELSE RETURN "error".
END. /* Available Polcom*/
ELSE RETURN "error".

/* CRT = Create */
IF PC_type = "crt" THEN DO:
    IF pc_ref = "compare" THEN DO:
        FIND FIRST polspcl WHERE polspcl.pol_serno = pi_polserno 
                             AND polspcl.rectype   = LC_Type 
    					     and POLSPCL.RecNo     = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE polspcl THEN DO:
             CREATE polspcl.
             ASSIGN polspcl.pol_serno = pi_polserno
                    polspcl.rectype   = LC_Type
        		    POLSPCL.RecNo     = 1.
        END.
        IF LC_Type = "UW" THEN ASSIGN ENTRY(3,POLSPCL.DETAILS,"#")  = LC_detail.
                          ELSE ASSIGN POLSPCL.DETAILS = LC_detail.
    END.
    ELSE DO:
        Set_Str(PC_SESSION_KEY,"","compdetails",string(lc_detail)).
    END.
end.
/*CMP = compare */
IF PC_type = "cmp" THEN DO: 
    IF pc_ref = "compare" THEN DO:
       FIND FIRST polspcl WHERE polspcl.pol_serno = pi_polserno 
                            AND polspcl.rectype   = LC_Type 
                            AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.

       IF AVAILABLE POLSPCL THEN ASSIGN LC_Old = (IF LC_Type = "UW" THEN ENTRY(3,POLSPCL.DETAILS,"#") /*signature*/
                                                                    ELSE POLSPCL.DETAILS).
       
       IF TRIM(LC_old) <> TRIM(LC_detail) THEN ASSIGN PC_result = "D". /* DIfferent*/
       ELSE ASSIGN PC_result = "S". /*Same */ 
      
    END.
    ELSE DO:
       ASSIGN LC_nwdetail = Get_Str(PC_SESSION_KEY,"","compdetails").
       IF trim(LC_nwdetail) <> trim(LC_detail) THEN DO:
          ASSIGN PC_result = "D".
       END.
       ELSE DO: 
          ASSIGN pc_result = "S".
       END.
    END.
END.
RETURN "".
