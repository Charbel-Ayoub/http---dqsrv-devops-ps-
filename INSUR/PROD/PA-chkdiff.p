
DEF INPUT PARAMETER PI_Polserno     AS INT  NO-UNDO.
DEF INPUT PARAMETER PC_SESSION_KEY  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_type         AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_ref          AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_result      AS CHAR NO-UNDO.

DEF VAR LC_frq      AS CHAR NO-UNDO.   
DEF VAR LC_detail   AS CHAR NO-UNDO.
DEF VAR LC_Delm     AS CHAR NO-UNDO.
DEF VAR LC_old      AS CHAR NO-UNDO.
DEF VAR LC_benef    AS CHAR NO-UNDO.
DEF VAR LC_nbenef   AS CHAR NO-UNDO.
DEF VAR LC_PAIDBY   AS CHAR NO-UNDO.
DEF VAR HFldNo      AS CHAR NO-UNDO.
DEF VAR WFldNo      AS CHAR NO-UNDO.
DEF VAR tHeight     AS CHAR NO-UNDO.
DEF VAR tWeight        AS CHAR NO-UNDO.
DEF VAR LC_rectype     AS CHAR NO-UNDO.
DEF VAR Li_policyno    AS INT NO-UNDO.
DEF VAR LC_product     AS CHAR NO-UNDO.
DEF VAR lc_nwdetail    AS CHAR NO-UNDO.
DEF VAR LC_return      AS CHAR NO-UNDO.

DEF VAR LD_Sum         AS DEC  NO-UNDO. 
DEF VAR LC_Type     AS CHAR NO-UNDO.
ASSIGN LC_delm = "^".
       
{incl\VarFunctions.i}


IF NUM-ENTRIES(PC_Type,",") > 1 THEN DO: 
    ASSIGN LC_Type = ENTRY(2,PC_Type,",")
           PC_Type = ENTRY(1,PC_Type,",").
END.
ELSE ASSIGN LC_Type = "C".

FIND POLCOM WHERE POLCOM.POL_SERNO = PI_PolSerno NO-ERROR.
if avail polcom then do:
    ASSIGN lc_frq = POLCOM.Pay_Frq 
           LC_rectype  = polcom.rec_type
           Li_policyno = polcom.policy_no
           LC_product  = polcom.product.
	
    IF POLCOM.CC_SEQ > 0 THEN DO:
		FIND CRCARDS WHERE CRCARDS.PIN     = POLCOM.ACC_PIN
					   AND CRCARDS.CC_SEQ  = POLCOM.CC_SEQ NO-LOCK NO-ERROR.
 	    IF AVAIL CRCARDS THEN ASSIGN LC_PAIDBY =  string(CRCARDS.CC_NO).
	END.
    find SMAPA where SMAPA.pol_serno = PI_PolSerno EXCLUSIVE-LOCK NO-ERROR.
	if avail smapa then do:
        FIND FIRST polspcl WHERE polspcl.pol_serno = pi_polserno 
                             AND polspcl.rectype = "8" 
                             AND POLSPCL.RecNo = 1 NO-LOCK NO-ERROR.
        IF AVAILABLE POLSPCL THEN ASSIGN LC_Benef = replace(POLSPCL.DETAILS,CHR(13),"&").
        IF smapa.uwnotes = "N" THEN DO:
            FIND FIRST POLSPCL WHERE POLSPCL.Pol_SerNo   = pi_polserno
                                 AND POLSPCL.RecType     = "T"   
                                 AND POLSPCL.RecNo       = 1  NO-LOCK NO-ERROR.
            IF AVAILABLE POLSPCL THEN DO:    
                ASSIGN LC_nbenef = POLSPCL.DETAILS.
            END.
        END.
        ASSIGN LC_detail =  STRING (SMAPA.uwnotes)       + LC_delm +         
                            STRING (SMAPA.PTDCover)      + LC_delm +         
                            STRING (SMAPA.PPDCover)      + LC_delm +         
                            STRING (SMAPA.SumInsured)    + LC_delm +         
                            STRING (SMAPA.PTDRate)       + LC_delm +         
                            STRING (SMAPA.PPDRate)       + LC_delm +         
                            STRING (SMAPA.DthRate)       + LC_delm +         
                            STRING (SMAPA.AccPrem)       + LC_delm +         
                            STRING (SMAPA.TotalPrem)     + LC_delm +         
                            STRING (SMAPA.Prof_Code)     + LC_delm +         
                            STRING (SMAPA.Loc_Code)      + LC_delm +         
                            STRING (LC_frq)              + LC_delm +         
                            STRING (LC_PAIDBY)           + LC_delm +         
                            STRING (LC_benef)            + LC_delm +         
                            STRING (LC_nbenef)           + LC_delm +         
                            STRING (lc_rectype)          + LC_delm +         
                            STRING (li_policyno)         + LC_delm +         
                            STRING (lc_product).                                        
    END. /*avail SMAPA */
    ELSE DO:
        IF LOCKED SMAPA THEN do:
            MESSAGE "Personal Accident SMA record is locked.".
            RETURN "ERROR". 
        end.
        ELSE do:
            MESSAGE "Personal Accident SMA record not available.".
            RETURN "ERROR". 
        end.
    END. /*IF NOT AVAIL SMAPA*/ 

end.   
else do:
    IF LOCKED POLCOM THEN do:
        MESSAGE "Policy record is locked by another user.".
        RETURN "ERROR". 
    end.
    ELSE do:
        MESSAGE "Policy record is not available.".
        RETURN "ERROR".
    end.	 
end.

/*subs*/       
RUN insur\prod\getascisum.p (LC_detail,2, OUTPUT ld_sum).
ASSIGN LC_detail = STRING(ld_sum).

IF PC_type = "crt" THEN DO:
    IF pc_ref = "compare" THEN DO:
        FIND FIRST polspcl WHERE polspcl.pol_serno = pi_polserno 
                             AND polspcl.rectype = LC_Type 
    						 and POLSPCL.RecNo  = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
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
                            AND POLSPCL.RecNo = 1 NO-LOCK NO-ERROR.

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
