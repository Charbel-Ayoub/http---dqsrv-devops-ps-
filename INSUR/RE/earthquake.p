output to c:\ims\earth.txt.

def var clocation       as char no-undo.
DEF VAR LC_RISKDESC     AS CHAR NO-UNDO. 
DEF VAR LC_INSRISK      AS CHAR NO-UNDO.

export "Product" "Policy No" "SMA No" "Inception" "Expiry" "Location" 
       "Risk No" "Currency" "Sum Insured" "Q/S" "Premium Of Cover" "Risk Desc" "Risk Ins Desc" "S1" "S2" "S3" "Facob 1"
       "Facob 2" "Facob 3" "Fac". 
for each product no-lock,
    each prodtmpl where prodtmpl.product = product.product and
                        prodtmpl.str_no  = product.prod_str and
                        prodtmpl.cover   = "F-Eq" no-lock,
    each polcom where polcom.rec_type = "1" 
                  and polcom.product  = product.product 
                  and polcom.status_code = "I" 
                  and polcom.expiry >= date(06,30,2002) no-lock,
    each currency of polcom no-lock,
    each polatm of polcom where polatm.cover = prodtmpl.cover no-lock,
    each polsma of polatm no-lock,
    each cession where cession.product = polcom.product 
                   and cession.policy_no = polcom.policy_no
                   and cession.pol_serno = polcom.pol_serno
                   and cession.cserno = polcom.policy_seq * 100
                   and cession.class_code = prodtmpl.class_code no-lock:
    
    find location where LOCATION.Loc_Code = substring(POLSMA.Loc_Code,1,2) no-lock no-error.
    if available location then
       cLocation = LOCATION.Latin_Name.
    else
       clocation = POLSMA.Loc_Code.
       
    FIND COBRISK WHERE COBRISK.Class_Code = CESSION.Class_Code and COBRISK.Risk_No = CESSION.Risk_No  NO-LOCK NO-ERROR.
    IF AVAILABLE COBRISK THEN LC_RISKDESC = COBRISK.Risk_Name.
    ELSE LC_RISKDESC = "".
    
    FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code AND 
                        RIPTHRSK.Path_Seq   = CESSION.Path_Seq   AND
                        RIPTHRSK.Risk_ID    = CESSION.Risk_ID   NO-LOCK NO-ERROR.
    
    IF AVAILABLE RIPTHRSK THEN 
         LC_INSRISK = RIPTHRSK.Descr.
    ELSE LC_INSRISK = "".                    
       
    export polcom.product polcom.policy_no polsma.sma_no polcom.Inception 
            polcom.Expiry cLocation polsma.Risk_No currency.cur_short 
            POLATM.SI_Amt CESSION.QsPct 
            POLATM.AnnCvrPrem
            LC_RISKDESC
            LC_INSRISK                           
            /* premium of cover, desc risk, desc ins risk */
            (CESSION.SnSAR[1] / CESSION.Sum_at_Risk * 100) 
            (CESSION.SnSAR[2] / CESSION.Sum_at_Risk * 100) 
            (CESSION.SnSAR[3] / CESSION.Sum_at_Risk * 100)
            (CESSION.FoSAR[1] / CESSION.Sum_at_Risk * 100) 
            (CESSION.FoSAR[2] / CESSION.Sum_at_Risk * 100)
            (CESSION.FoSAR[3] / CESSION.Sum_at_Risk * 100)
            CESSION.FacPct .
end.
output close.
