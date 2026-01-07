
DEF INPUT PARAMETER PI_Polserno     AS INT  NO-UNDO.
DEF INPUT PARAMETER PC_SESSION_KEY  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_type         AS CHAR NO-UNDO.
DEF INPUT PARAMETER pc_ref          AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_result      AS CHAR NO-UNDO.
DEF VAR LC_frq          AS CHAR NO-UNDO.   
DEF VAR LC_detail       AS CHAR NO-UNDO.
DEF VAR LC_Delm         AS CHAR NO-UNDO.
DEF VAR LC_old          AS CHAR NO-UNDO.
DEF VAR LC_benef        AS CHAR NO-UNDO.
DEF VAR LC_nbenef       AS CHAR NO-UNDO.
DEF VAR LC_PAIDBY       AS CHAR NO-UNDO.
DEF VAR HFldNo          AS CHAR NO-UNDO.
DEF VAR WFldNo          AS CHAR NO-UNDO.
DEF VAR tHeight         AS CHAR NO-UNDO.
DEF VAR tWeight         AS CHAR NO-UNDO.
DEF VAR lc_nwdetail     AS CHAR NO-UNDO.
DEF VAR LC_return       AS CHAR NO-UNDO.
DEF VAR LC_rectype      AS CHAR NO-UNDO.
DEF VAR Li_policyno     AS INT  NO-UNDO.
DEF VAR LC_product      AS CHAR NO-UNDO.
DEF VAR LC_Type         AS CHAR NO-UNDO.                        
ASSIGN LC_delm = "^".
DEF VAR LD_Sum          AS DEC  NO-UNDO. 

{incl\VarFunctions.i}

IF NUM-ENTRIES(PC_Type,",") > 1 THEN DO: 
    ASSIGN LC_Type = ENTRY(2,PC_Type,",")
           PC_Type = ENTRY(1,PC_Type,",").
END.
ELSE ASSIGN LC_Type = "C".

find codes where codes.tbl_name = "web-defaults"
             and codes.code     = "life-height" no-lock no-error.
if avail codes then assign HFldNo = codes.eng_short.			 
find codes where codes.tbl_name = "web-defaults"
             and codes.code     = "life-weight" no-lock no-error.
if avail codes then assign WFldNo = codes.eng_short.

FIND POLCOM WHERE POLCOM.POL_SERNO = PI_PolSerno NO-ERROR.
if avail polcom then do:
    ASSIGN lc_frq      = POLCOM.Pay_Frq 
           LC_rectype  = polcom.rec_type
           Li_policyno = polcom.policy_no
           LC_product  = polcom.product.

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

find POLSDATA where POLSDATA.pol_serno = PI_PolSerno 
                and POLSDATA.SMA_no    = 1 
                and POLSDATA.FieldNo   = int(HFldNo)  no-LOCK NO-ERROR.
if avail polsdata then do:
    assign  tHeight = POLSDATA.FieldValue.
end.
ELSE DO:
    IF LOCKED POLSDATA THEN do:
        MESSAGE "POLSDATA record is locked.".
        RETURN "ERROR". 
    end.
    ELSE do:
        MESSAGE "POLSDATA record not available.".
        RETURN "ERROR". 
    end.
END. /*IF NOT AVAIL POLSDATA*/ 

find POLSDATA where POLSDATA.pol_serno = PI_PolSerno 
                and POLSDATA.SMA_no    = 1 
                and POLSDATA.FieldNo   = int(WFldNo) no-LOCK NO-ERROR.
if avail polsdata then do:
    assign tWeight = POLSDATA.FieldValue.
end.
ELSE DO:
    IF LOCKED POLSDATA THEN do:
        MESSAGE "POLSDATA record is locked.".
        RETURN "ERROR". 
    end.
    ELSE do:
        MESSAGE "POLSDATA record not available.".
        RETURN "ERROR". 
    end.
END. /*IF NOT AVAIL POLSDATA*/ 

find SMALife where SMAlife.pol_serno = PI_PolSerno 
       and SMAlife.SMA_no    = 1 NO-LOCK NO-ERROR.
if avail smalife then do:
    ASSIGN LC_detail =  string(smalife.DeathSI)           + LC_delm +
                        string(smalife.DeathCover)        + LC_delm +
                        string(smalife.DthRate)           + LC_delm +
                        string(smalife.DeathPrem)         + LC_delm +
                        string(smalife.AccPctSi)          + LC_delm +
                        string(smalife.AccSI)             + LC_delm +
                        string(smalife.AccCover)          + LC_delm +
                        string(smalife.AccDthRate)        + LC_delm +
                        string(smalife.AccPrem)           + LC_delm +
                        string(smalife.TotalPrem)         + LC_delm +
                        string(smalife.ClaimPaymPeriod)   + LC_delm +
                        string(smalife.BenfType)          + LC_delm +
                        string(smalife.inception)         + LC_delm +
                        string(smalife.expiry)            + LC_delm +
                        string(SMALIFE.Loc_Code)          + LC_delm +
                        string(SMALIFE.Prof_Code)         + LC_delm +
                        string(LC_frq)                    + LC_delm + 
                        string(tWeight)                   + LC_delm + 
                        string(tWeight)                   + LC_delm + 
                        STRING(LC_benef)                  + LC_delm +
                        STRING(LC_nbenef)                 + LC_delm + 
                        STRING(lc_rectype)                + LC_delm + 
                        STRING(li_policyno)               + LC_delm + 
                        STRING(lc_product).                 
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
