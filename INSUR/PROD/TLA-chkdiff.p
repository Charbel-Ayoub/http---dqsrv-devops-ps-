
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
DEF VAR LC_rectype  AS CHAR NO-UNDO.
DEF VAR Li_policyno AS INT NO-UNDO.
DEF VAR LC_product  AS CHAR NO-UNDO.
DEF VAR lc_nwdetail AS CHAR NO-UNDO.
DEF VAR LC_return   AS CHAR NO-UNDO.
DEF VAR LC_uwreq    AS CHAR NO-UNDO.
DEF VAR LC_Type     AS CHAR NO-UNDO.
DEF VAR LC_string     AS CHAR NO-UNDO.
DEF VAR LD_Sum      AS DEC  NO-UNDO.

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
           LC_product  = polcom.product
           LC_uwreq    = polcom.uwreq.
	
    IF POLCOM.CC_SEQ > 0 THEN DO:
		FIND CRCARDS WHERE CRCARDS.PIN     = POLCOM.ACC_PIN
					   AND CRCARDS.CC_SEQ  = POLCOM.CC_SEQ NO-LOCK NO-ERROR.
 	    IF AVAIL CRCARDS THEN ASSIGN LC_PAIDBY =  string(CRCARDS.CC_NO).
	END.
    find SMALife where SMAlife.pol_serno   = pI_PolSerno 
					   and SMAlife.SMA_no  = 1 no-LOCK NO-ERROR.
    IF AVAILABLE SMALife THEN DO:
        FIND FIRST polspcl WHERE polspcl.pol_serno = SMALife.pol_serno 
                             AND polspcl.rectype = "8" 
                             AND POLSPCL.RecNo = 1 NO-LOCK NO-ERROR.
        IF AVAILABLE POLSPCL THEN ASSIGN LC_Benef = replace(POLSPCL.DETAILS,CHR(13),"&").
        IF SMALife.BenfType = "N" THEN DO:
            FIND FIRST POLSPCL WHERE POLSPCL.Pol_SerNo   = SMALife.pol_serno
                                 AND POLSPCL.RecType     = "T"   
                                 AND POLSPCL.RecNo       = 1  NO-LOCK NO-ERROR.
            IF AVAILABLE POLSPCL THEN DO:    
                ASSIGN LC_nbenef = POLSPCL.DETAILS.
            END.
        END.
    END. /*avail SMALife */
    ELSE RETURN "error".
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


find SMALife where SMAlife.pol_serno = PI_PolSerno 
       and SMAlife.SMA_no    = 1 NO-LOCK NO-ERROR.
if avail smalife then do:
    ASSIGN LC_detail =  string(SMALIFE.PolTerm)           + LC_delm +
                        string(SMALIFE.PayTerm)           + LC_delm +
                        string(SMALIFE.PolTermMonths)     + LC_delm +
                        string(smalife.DeathSI)           + LC_delm +     
                        string(SMALIFE.PTD-Option)        + LC_delm +         
                        STRING(SMALIFE.WarCover)          + LC_delm +  
                        string(smalife.AccCover)          + LC_delm +
                        string(smalife.DeathCover)        + LC_delm +
                        string(smalife.BenfType)          + LC_delm +
                        string(smalife.inception)         + LC_delm +
                        string(smalife.expiry)            + LC_delm +
                        string(SMALIFE.Loc_Code)          + LC_delm +
                        string(SMALIFE.Prof_Code)         + LC_delm +
                        string(SMALIFE.WoPCover)          + LC_delm +      
                        string(SMALIFE.WoPRate)           + LC_delm +       
                        string(SMALIFE.WoPPrem)           + LC_delm +       
                        string(SMALIFE.WaivedPremium)     + LC_delm + 
                        string(SMALIFE.GuarRenew)         + LC_delm +     
                        string(SMALIFE.WholeLifeOption)   + LC_delm +        
                        string(LC_frq)                    + LC_delm + 
                        STRING(LC_PAIDBY)                 + LC_delm + 
                        STRING(LC_benef)                  + LC_delm +
                        STRING(LC_nbenef)                 + LC_delm +
                        STRING(lc_rectype)                + LC_delm + 
                        STRING(li_policyno)               + LC_delm + 
                        STRING(lc_product).                 
    /*IF pc_ref = "chkdiff" THEN do:*/
        FOR EACH UWQANSWER WHERE UWQANSWER.POL_SERNO = POLCOM.POL_SERNO NO-LOCK:
           ASSIGN LC_STRING = LC_STRING + TRIM(UWQANSWER.QS_CODE) + "@" +  TRIM(UWQANSWER.UR_Code) 
                            + "@" + TRIM(UWQANSWER.UW_ANSWER) + "@" + TRIM(UWQANSWER.UW_detail).
        END.
        ASSIGN LC_detail = LC_detail + LC_delm + STRING(polcom.uwreq) + LC_delm + LC_string.
    /*END.*/
end. 
ELSE DO:
    IF LOCKED SMAlife THEN do:
        MESSAGE "Life SMA record is locked.".
        RETURN "ERROR". 
    end.
    ELSE do:
        MESSAGE "Life SMA record not available.".
        RETURN "ERROR". 
    end.
END. /*IF NOT AVAIL SMAlife*/ 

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
