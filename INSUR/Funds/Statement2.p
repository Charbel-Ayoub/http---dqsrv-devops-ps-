/* Subject  : Statement Of Account 
   Author   : J.Roukoz 
   Created  : 14/01/2003  
   Modified : 03/06/2003  (Report Builder Version) */
   
/****Define Variables And Temp Tables ****/
{incl\sysvar.i}
{incl\getprog.i}

DEF INPUT PARAMETER pi_polserno  AS INT  NO-UNDO.
DEF INPUT PARAMETER pc_value     AS CHAR NO-UNDO.
def var lc_pcurdes    as char no-undo. 
def var lc_cif        as char no-undo.
def var li_partnerpin as int  no-undo.
def var lc_order      as char no-undo.
def var pc_session    as char no-undo.
def var AccNo         as char no-undo.
def var Ld_AskRate    as dec  no-undo.
def var Ld_BidRate    as dec  no-undo.
def var Pd_SalUnit    as dec  no-undo.
def var Pd_PurUnit    as dec  no-undo.
def var Pd_BalUnit    as dec  no-undo.
def var Pd_SalValue   as dec  no-undo.
def var Pd_PurValue   as dec  no-undo.
def var Pd_BalValue   as dec  no-undo.
def var Pd_HoldUnit   as dec  no-undo.	 
def var Ld_Qty        as dec  no-undo.
def var Ld_Work       as dec  no-undo.
def var li_dec        as int  no-undo.
def var ld_Rate       as dec  no-undo.
def var ld_MFValue    as dec  no-undo.
def var ld_BFValue    as dec  no-undo.
def var ld_MValue     as dec  no-undo.
def var ld_BValue     as dec  no-undo.
def var li_Fund       as int  no-undo.
def var Lc_Fund       as char no-undo.
def var Ld_MPerc      as dec  no-undo.
def var CFundsList    as char no-undo.
def var pc_pin_info   as char no-undo.
def var pc_adr_info   as char no-undo.
def var J             as Int  no-undo.
def var Lc_Address    as char no-undo.
def var Lc_Gender     as char no-undo.
def var Lc_Matricule  as char no-undo.
def var Ld_FrDate     as date no-undo.
def var Ld_ToDate     as date no-undo.
def var lc_fdtype     as char no-undo.
def var lc_symbol     as char no-undo.
def var lc_cydes      as char no-undo.
def var Lc_FdDesc     as char no-undo.
def var Ld_MTOT       as dec  no-undo.
def var	Ld_Change     as dec  no-undo.
def var lc_pct        as char no-undo.
def var cFundsPct     as char no-undo.
def var LD_FcValue    as dec  no-undo.
def var ld_fromdate   as date no-undo.
def var Lc_LongDes    as char no-undo.
def var Ld_RunU       as dec  no-undo.
def var Ld_RunV       as dec  no-undo.
def var Ld_RunC       as dec  no-undo.
def var Lc_Desc       as char no-undo.
def var ld_fdpct      as dec  no-undo.
def var ld_ordqty     as dec  no-undo.
def var Ld_Rat        as dec  no-undo.
def var ld_amount     as dec  no-undo.
def var li_year       as int  no-undo.
def var lc_cbvalue    as char no-undo.
def var li_work       as int  no-undo.
def var lc_action     as char no-undo.
DEF VAR lc_title      AS CHAR NO-UNDO.
DEF VAR LC_sign       AS CHAR NO-UNDO.
DEF BUFFER b-codes for codes.
DEF STREAM r-stream.

DEFINE TEMP-TABLE T-TRNTYPE NO-UNDO
       FIELD TCODE     AS CHAR
       FIELD TDESC     AS CHAR
INDEX T-TRNTYPE TCODE.

DEFINE Temp-Table T-Position no-undo
       FIELD Qty       AS DEC  
       FIELD FdType    AS CHAR
	   FIELD LFUND     AS LOG
       FIELD Symbol    AS CHAR
	   FIELD CyCode    AS CHAR
       FIELD CyDes     AS CHAR  
       FIELD FdDesc    AS CHAR  
       FIELD MValue    AS DEC
       FIELD MFValue   AS DEC                    
       FIELD MPCT      AS DEC                             
       FIELD BValue    AS DEC
       FIELD BFValue   AS DEC                     
       FIELD CHANGE    AS DEC                 
       FIELD PCT       AS CHAR  
       FIELD FDPCT     AS DEC
	   FIELD BidRate   AS DEC                          
	   FIELD AskRate   AS DEC
	   FIELD FITYPE    AS CHAR
	   FIELD CyLongDes AS CHAR
	   FIELD Nbr_Dec   AS INT 
INDEX Idx_Symbol Symbol.

DEFINE Temp-Table T-Openbal NO-UNDO
       FIELD FundCode AS CHAR
  	   FIELD OpenU    AS DEC
  	   FIELD OpenV    AS DEC
	   FIELD OpenC    AS DEC
INDEX Idx_Fund FundCode.

/****Procedure Logic ****/

Find Polcom where Polcom.Pol_Serno = pi_polserno no-lock no-error.
IF Avail Polcom then do:
   Find Currency where Currency.Cur_Code = Polcom.Cur_code no-lock no-error.
   IF AVAIL currency THEN Assign lc_pcurdes = currency.cur_short.
   Find Product OF polcom no-lock no-error.
   IF NOT AVAIL product THEN RETURN "Product not available!".
   Assign AccNo   = Trim(Polcom.product) + "/" + Trim(String(Polcom.Policy_no))
          LC_sign = (IF polcom.product = "VUE" THEN "1" ELSE (IF polcom.product = "VUP" THEN "2" ELSE "-")).


   FIND FIRST posolet WHERE posolet.agt_code = Polcom.agt_code USE-INDEX BYAGTCODE NO-LOCK NO-ERROR.
   IF AVAIL posolet THEN DO:
      FIND banks WHERE banks.bankno = posolet.posno NO-LOCK NO-ERROR.
      IF AVAIL banks THEN li_partnerpin = banks.pin.
   END.
   
   Run Set_Dates.
   Run Get_Cif.   
   Run Get_Address.  /*Get Address For PolicyHolder*/
   Run Get_Fdlist_Pct.
   Run Get_Position. /*Investment Details*/

   If polcom.pin <> polcom.inspin then LC_title = "Policyholder   : " .
   ELSE                                LC_title = "Holder/Assured : ".
                                       
   FOR EACH T-Position no-lock
        break BY T-Position.FdType
              by T-Position.CyCode
              by T-Position.Symbol:

	    if first-of(T-Position.CyCode) then do: 
    	   Assign Ld_MValue  = 0
	    	      Ld_BValue  = 0
				  Ld_Change  = 0
				  Ld_MPERC   = 0.
        end.   
        Assign Ld_MValue  = LD_MValue + T-Position.MFValue
		       Ld_BValue  = LD_BValue + T-Position.BFValue
		       Ld_MPERC   = LD_MPERC  + T-Position.MPct
		       Ld_Change  = LD_Change + T-Position.Change.

        IF t-position.fdtype = "2" THEN DO:  /* Investment Funds */
            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = "Stat-" + GC_STATION 
                   DOCDET.Det_Section = AccNo
                   DOCDET.Det_Type    = T-Position.CyDes + "A"
                   DOCDET.DET_FLD1    = lc_title + "@" + product.prod_desc + "@" + Polcom.policyname + "@" + string(polcom.pin) + "@" + LC_CIF 
                   DOCDET.DET_FLD2    = lc_address
                   DOCDET.DET_FLD3    = (IF t-position.lfund THEN t-position.symbol + "*" ELSE t-position.symbol) + "@" + t-position.fdDesc + "@" +  LC_sign + "@" + string(ld_todate,"99/99/9999")
                   DOCDET.DET_FLD4    = T-Position.FiType + ":"  + T-Position.CyDes
                   DOCDET.DET_FLD8    = (IF t-position.Qty     <> 0 THEN string(t-position.Qty,"->>>,>>>,>>9.99<<<<") ELSE "-") + "@" + 
                                        (IF t-position.Qty     <> 0 THEN string(t-position.BidRate,"->>>,>>9.999999") ELSE "-") + "@" + 
                                        (IF t-position.MFValue <> 0 THEN string(t-position.MFValue,"->>>,>>>,>>9.99") ELSE "-") + "@" +
                                        (IF t-position.BFValue <> 0 THEN string(t-position.BFValue,"->>>,>>>,>>9.99") ELSE "-") + "@" +
                                        (IF t-position.Change  <> 0 THEN string(t-position.Change,"->>>,>>>,>>9.99")  ELSE "-") + "@" +
                                        (IF t-position.MPCT    <> 0 THEN string(t-position.MPCT,"->>9.99")            ELSE "-").
            RELEASE DOCDET.
        END.

        IF t-position.fdtype = "1" THEN DO:   /* General Funds */
            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = "Stat-" + GC_STATION 
                   DOCDET.Det_Section = AccNo
                   DOCDET.Det_Type    = T-Position.CyDes + "B"
                   DOCDET.DET_FLD1    = lc_title + "@" + product.prod_desc + "@" + Polcom.policyname + "@" + string(polcom.pin) + "@" + LC_CIF 
                   DOCDET.DET_FLD2    = lc_address
                   DOCDET.DET_FLD3    = (IF t-position.lfund THEN t-position.symbol + "*" ELSE t-position.symbol) + "@" + t-position.fdDesc + "@" +  LC_sign + "@" + string(ld_todate,"99/99/9999")
                   DOCDET.DET_FLD4    = T-Position.FiType + ":"  + T-Position.CyDes
                   DOCDET.DET_FLD8    = " " + "@" + " " + "@" + 
                                        (IF t-position.MFValue <> 0 THEN string(t-position.MFValue,"->>>,>>>,>>9.99") ELSE "-") + "@" +
                                        (IF t-position.BFValue <> 0 THEN string(t-position.BFValue,"->>>,>>>,>>9.99") ELSE "-") + "@" +
                                        (IF t-position.Change  <> 0 THEN string(t-position.Change,"->>>,>>>,>>9.99")  ELSE "-") + "@" +
                                        (IF t-position.MPCT    <> 0 THEN string(t-position.MPCT,"->>9.99")            ELSE "-").
            RELEASE DOCDET.
        END.

        IF t-position.fdtype = "3" THEN DO:   /* Internal Funds */
            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = "Stat-" + GC_STATION 
                   DOCDET.Det_Section = AccNo
                   DOCDET.Det_Type    = T-Position.CyDes + "C"
                   DOCDET.DET_FLD1    = lc_title + "@" + product.prod_desc + "@" + Polcom.policyname + "@" + string(polcom.pin) + "@" + LC_CIF 
                   DOCDET.DET_FLD2    = lc_address
                   DOCDET.DET_FLD3    = (IF t-position.lfund THEN t-position.symbol + "*" ELSE t-position.symbol) + "@" + t-position.fdDesc + "@" +  LC_sign + "@" + string(ld_todate,"99/99/9999")
                   DOCDET.DET_FLD4    = T-Position.FiType + ":"  + T-Position.CyDes                   
                   DOCDET.DET_FLD8    = " " + "@" + " " + "@" + 
                                        (IF t-position.MFValue <> 0 THEN string(t-position.MFValue,"->>>,>>>,>>9.99") ELSE "-") + "@" +
                                        (IF t-position.BFValue <> 0 THEN string(t-position.BFValue,"->>>,>>>,>>9.99") ELSE "-") + "@" +
                                        (IF t-position.Change  <> 0 THEN string(t-position.Change,"->>>,>>>,>>9.99")  ELSE "-") + "@" +
                                        (IF t-position.MPCT    <> 0 THEN string(t-position.MPCT,"->>9.99")            ELSE "-").
            RELEASE DOCDET.
        END.

        /*IF last-of(T-Position.CyCode) then do:
             CREATE DOCDET.                                                                                                                     
             ASSIGN DOCDET.DocType     = "Stat-" + GC_STATION                                                                                   
                    DOCDET.Det_Section = AccNo                                                                                                  
                    DOCDET.Det_Type    = T-Position.CyDes + "T"                                                                                      
                    DOCDET.DET_FLD4    = "TOTAL " + T-Position.CyLongDes.
             RELEASE DOCDET.                                                                                                                    
        END. /*End Last-Of*/  */
    END. /*End For Each t-position*/
           
IF pc_value <> "S" THEN DO:

/* Get Order Transactions */
    For each OrdTrn where OrdTrn.PIN           = Polcom.pin
                      and OrdTrn.Acc_Key       = AccNo
           		      and OrdTrn.Op_Date      >= LD_FrDate
    				  and OrdTrn.Op_Date      <= LD_ToDate no-lock,
    	each OrdHdr where OrdHdr.Fiscal_Year   = OrdTrn.Fiscal_Year
                      and Ordhdr.station_no    = ordtrn.station_no
    		          and OrdHdr.Order_No      = OrdTrn.Order_No no-lock,
     	each codes  where Codes.Tbl_Name       = "OrdType_status"
    	              and Codes.Code           = OrdHdr.Trns_Type no-lock
        break by ordTrn.Acc_CurCode
    	      by ordTrn.FundCode
    	 	  by OrdTrn.Op_Date:
    
        FIND T-TRNTYPE WHERE T-TRNTYPE.TCODE = CODES.Eng_Short NO-LOCK NO-ERROR.
    	IF NOT AVAIL T-TRNTYPE THEN DO:
    	   /*DO TRANSACTION:*/
    		  CREATE  T-TRNTYPE.
    		  ASSIGN  T-TRNTYPE.TCODE = CODES.Eng_Short
    		    	  T-TRNTYPE.TDESC = CODES.Eng_FULL.
              RELEASE T-TRNTYPE.
    	   /*END.               */
    	END.			
       
        if first-of(ordTrn.Fundcode) then do:
            Assign ld_RunU = 0
                   ld_RunV = 0
                   Ld_RunC = 0.
            find T-Position where T-Position.Symbol = OrdTrn.FundCode no-lock no-error.
            Lc_FdType = T-Position.FdType.
            if lookup(Lc_FdType ,"1,2") > 0 then do:
               find funds where funds.fundcode = T-Position.Symbol no-lock no-error.
            end.
            find T-OpenBal where T-OpenBal.FundCode = ordTrn.Fundcode no-lock no-error.
            if avail T-OpenBal then Assign ld_RunU = T-OpenBal.OpenU
                                           ld_RunV = T-OpenBal.OpenV
                                           Ld_RunC = T-OpenBal.OpenC.
        
/*         DISP STREAM R-STREAM SKIP (2) "Account " + ordTrn.Fundcode + " " + T-Position.FdDesc + "      C/Y: " + T-Position.CyLongDes FORMAT "X(120)" WITH FRAME line-a.


           /*** Types ("1": General ; "2":Investment ; "3":Internal) ***/

            if Lc_FdType = "2" then do:			
               "                                                                                                    _______________________ Units ________________"
               "DATE       Reference    Opr Description                    Value               Debit         Credit          Debit         Credit          Balance" AT 1
               "---------- ------------ --- ------------------------------ ---------- -------------- -------------- -------------- -------------- ----------------" AT 1
            end. /*End Of Type 2*/
               
            if Lc_Fdtype = "3" THEN do:
                "DATE       Reference    Opr Description                    Value               Debit         Credit          Balance" AT 1
                "---------- ------------ --- ------------------------------ ---------- -------------- -------------- ----------------" AT 1
            end. /*End Of Type 3*/
            
            if Lc_Fdtype = "1" then do:			
                "DATE       Reference    Opr Description                    Value               Debit         Credit          Balance       Cash Value" AT 1
                "---------- ------------ --- ------------------------------ ---------- -------------- -------------- ---------------- ----------------" AT 1
            end. /*End of Type 1*/
    
            if Lc_FdType = "3" then do:
               DISP STREAM R-STREAM "Opening Balance" AT 12
                                    ld_RunV FORMAT "(>>>,>>>,>>9.99)" AT 101
            end. /*End Of Type 3*/
    
            if Lc_FdType = "2"  then do:
               DISP STREAM R-STREAM "Opening Balance" AT 12
                   abs(ld_RunV) FORMAT "(>>>,>>>,>>9.99)" WHEN ld_runv < 0 AT 68
                   ld_RunV FORMAT "(>>>,>>>,>>9.99)" WHEN ld_runv > 0 
                   ld_Runu FORMAT "(>>>,>>>,>>9.99<<<<)" AT 131             
            end. /*End Of Type 2*/
    
            if Lc_FdType = "1" then do:
               DISP STREAM R-STREAM "Opening Balance" AT 12
                    ld_RunV FORMAT "(>>>,>>>,>>9.99)" AT 101
                    ld_RunC FORMAT "(>>>,>>>,>>9.99)"   
            end  /*end of type "1" */  
            
            */
     End. /*End First-Of*/
        
        Find OrdDet where OrdDet.Fiscal_Year   = OrdTrn.Fiscal_Year
                      and OrdDet.Station_No    = OrdTrn.Station_no
    	  	          and OrdDet.Order_No      = OrdTrn.Order_No
    				  and OrdDet.Order_Seq     = OrdTrn.Order_Seq  no-lock no-error.
        Lc_Desc = (IF AVAIL ORDDET THEN ORDDET.Order_Libelle else "").
    	if num-entries (ORDTRN.ORDTRN_TYPE,"-") > 1 then do:
           find b-codes where b-codes.tbl_name = "ORDTRN_TYPE"
    	                  and b-codes.code = TRIM(entry(2,ORDTRN.ORDTRN_TYPE,"-")) no-lock no-error.
           if avail b-codes and b-codes.eng_short <> "" then do:
    	      ASSIGN lc_desc = trim(b-codes.eng_short) + " " + lc_desc.
    	   end.
    	end.
        Assign ld_RunU = ld_RunU + OrdTrn.OrdTrn_Unit
     		   ld_RunV = ld_RunV + OrdTrn.OrdTrn_Value
    		   ld_runC = 0.
    	if ld_RunU <> 0 and Lc_FdType = "1" then do:
           Run value(getprogram("Insur\Funds\GetFdRate.p",gl_develop)) (buffer funds,OrdTrn.Op_Date, output ld_BIDRATE,output ld_ASKRATE).
           if return-value <> "" then return return-value. 
    	   ASSIGN LD_WORK = (IF ld_RunU < 0 THEN ld_ASKRATE ELSE ld_BIDRATE)
    		  	  ld_runC = round(ld_RunU * ld_work ,T-POSITION.Nbr_Dec).
    	end.
      
        if Lc_FdType = "2" then do:
           Run value(getprogram("Insur\Funds\GetFdRate.p",gl_develop)) (buffer funds,OrdTrn.Op_Date, output ld_BIDRATE,output ld_ASKRATE).
           if return-value <> "" then return return-value. 
    	   ASSIGN LD_WORK = (IF OrdTrn.OrdTrn_Unit < 0 THEN ld_ASKRATE ELSE ld_BIDRATE).
           /*  DISP STREAM R-STREAM OrdTrn.Op_Date FORMAT "99/99/9999"
                                 STRING(OrdDet.Station_No,"9999") + "-" + TRIM(STRING(OrdDet.Order_No))   FORMAT "X(12)"
                                 Codes.Eng_Short   FORMAT "X(3)"
                                 Lc_Desc           FORMAT "X(30)"
                                 OrdTrn.Value_Date FORMAT "99/99/9999"
                                 abs(OrdTrn.OrdTrn_Value) FORMAT ">>>,>>>,>>9.99" WHEN OrdTrn.OrdTrn_Value < 0
                                 OrdTrn.OrdTrn_Value      FORMAT ">>>,>>>,>>9.99" WHEN OrdTrn.OrdTrn_Value > 0
                                 abs(OrdTrn.OrdTrn_Unit)  FORMAT ">>>,>>>,>>9.99<<<<" WHEN OrdTrn.OrdTrn_Unit < 0
                                 OrdTrn.OrdTrn_Unit       FORMAT ">>>,>>>,>>9.99<<<<" WHEN OrdTrn.OrdTrn_Unit > 0
                                 ld_RunU                  FORMAT "(>>>,>>>,>>9.99<<<<)"                          
           */
        end. /*End of Type 2*/
    
        if Lc_FdType = "3" then do:  
           /* DISP STREAM R-STREAM OrdTrn.Op_Date FORMAT "99/99/9999"
                                 STRING(OrdDet.Station_No,"9999") + "-" + TRIM(STRING(OrdDet.Order_No))   FORMAT "X(12)"
                                 Codes.Eng_Short   FORMAT "X(3)"
                                 Lc_Desc           FORMAT "X(30)"
                                 OrdTrn.Value_Date FORMAT "99/99/9999"
                                 abs(OrdTrn.OrdTrn_Value) FORMAT ">>>,>>>,>>9.99" WHEN OrdTrn.OrdTrn_Value < 0
                                 OrdTrn.OrdTrn_Value      FORMAT ">>>,>>>,>>9.99" WHEN OrdTrn.OrdTrn_Value > 0
                                 ld_RunV FORMAT "(>>>,>>>,>>9.99)"                           */
        end. /* End Of Type 3*/  
    
    	if Lc_FdType = "1" then do:
          /*  DISP STREAM R-STREAM OrdTrn.Op_Date FORMAT "99/99/9999"
                                 STRING(OrdDet.Station_No,"9999") + "-" + TRIM(STRING(OrdDet.Order_No))   FORMAT "X(12)"
                                 Codes.Eng_Short   FORMAT "X(3)"
                                 Lc_Desc           FORMAT "X(30)"
                                 OrdTrn.Value_Date FORMAT "99/99/9999"
                                 abs(OrdTrn.OrdTrn_Value) FORMAT ">>>,>>>,>>9.99" WHEN OrdTrn.OrdTrn_Value < 0
                                 OrdTrn.OrdTrn_Value      FORMAT ">>>,>>>,>>9.99" WHEN OrdTrn.OrdTrn_Value > 0
                                 ld_RunV FORMAT "(>>>,>>>,>>9.99)"
                                 ld_RunC FORMAT "(>>>,>>>,>>9.99)"  */
        end. /* End Of Type 1*/
    
        IF LAST-OF (ordTrn.FundCode) then DO:
           if lc_FdType = "3" then do:
           /*    DISP STREAM R-STREAM "Closing Balance" AT 12
                                    ld_RunV FORMAT "(>>>,>>>,>>9.99)" AT 101
                                    WITH FRAME line-LA3.
                                    DOWN STREAM R-STREAM with frame line-LA3.    */
           end. /*End Of Type 3*/
    
           if Lc_FdType = "2" then do:
/*               DISP STREAM R-STREAM "Closing Balance" AT 12
                                    abs(ld_RunV) FORMAT "(>>>,>>>,>>9.99)" WHEN ld_runv < 0 AT 68
                                    ld_RunV      FORMAT "(>>>,>>>,>>9.99)" WHEN ld_runv > 0
                                    ld_RunU      FORMAT ">>>,>>>,>>9.99<<<<" AT 132  */
           end. /* End Of Type 2*/
    
           if lc_FdType = "1" then do:
              if ld_RunU <> 0 and Lc_FdType = "1" then do:
                 ld_runC = 0.
              	 Run value(getprogram("Insur\Funds\GetFdRate.p",gl_develop)) (buffer funds,LD_TODATE, output ld_BIDRATE,output ld_ASKRATE).
                 if return-value <> "" then return return-value. 
        		 ASSIGN Ld_work = (IF ld_RunU < 0 THEN ld_ASKRATE ELSE ld_BIDRATE)
        		        ld_runC = round(ld_RunU * ld_work ,T-POSITION.Nbr_Dec).
        	  end.
/*              DISP STREAM R-STREAM "Closing Balance" AT 12
                                   ld_RunV FORMAT "(>>>,>>>,>>9.99)" AT 101
        	                       ld_RunC FORMAT "(>>>,>>>,>>9.99)"     */
           end. /*End Of Type 1*/
        end. /*End of Last-of*/ 
    END. /*End For each OrdTrn*/

/*   FOR EACH T-TRNTYPE NO-LOCK:
        DISP STREAM R-STREAM T-TRNTYPE.TCODE LABEL "Opr"
    		                 T-TRNTYPE.TDESC LABEL "Description"
    END. */ 

/*    FIND first OrdHdr where OrdHDR.OrdHDR_Status = "W" 
                        and OrdHdr.Acc_Key  = AccNo 
                        AND OrdHdr.Pin      = Polcom.pin NO-LOCK NO-ERROR.
    IF AVAIL OrdHdr then do:
       DISP STREAM R-STREAM SKIP (2) "Pending Transactions" 
       WITH FRAME line-b1.    */
    
       /*DISP STREAM R-STREAM                                        
           "Trade Date  Value Date   Order           Units             Fund                                 C/y  Amount in " AT 1  
           lc_pcurdes            
           "----------- -----------  --------------  ----------------- -----------------------------------  ---  -----------------------------------" AT 1
       WITH FRAME line-b2.  */

    /* Pending Orders */			
       For each OrdHdr where OrdHdr.Pin         = Polcom.pin
    	                 and OrdHdr.Acc_Key     = AccNo No-lock,
           each OrdDet where OrdDet.Fiscal_Year = OrdHdr.Fiscal_Year
      	                 and OrdDet.Station_No  = OrdHdr.Station_No
    					 and OrdDet.Order_No    = OrdHdr.Order_No
    					 and index("UW",OrdDet.OrdDet_Status) > 0   No-lock,
       	   each Funds  where Funds.FundCode     = OrdDet.FundCode   No-lock,
    	   each currency of Funds No-Lock
    	   break by OrdHdr.Order_Date
    	         By OrdHdr.Fiscal_Year
    			 by OrdHdr.Station_No
    			 by OrdHdr.Order_No
    			 by Orddet.MinTrnDate:
    
           Assign  Ld_OrdQty  =  round(OrdDet.OrdDet_Unit,2).
    
           If OrdDet.Acc_CurCode <>	Polcom.Cur_Code then do:		  
              Run value(getprogram("Lib\GetCyCvRat.p",gl_develop)) (OrdDet.Acc_CurCode,Polcom.Cur_Code,ld_todate,output Ld_Rat,output Li_Dec).			  
              if return-value <> "" then return return-value. 
    		  Assign  Ld_Amount = round(OrdDet.OrdDet_Amount * ld_Rat,Li_Dec).  /* Allocation Amount */	  
    	   end.  
    	   else do:
    	      Assign ld_Amount = OrdDet.OrdDet_Amount.
    	   end.
           LC_order = (IF OrdDet_Type = "S" THEN "Sale" ELSE "Purchase").
    
    	   if (ld_Amount = 0 and ld_ordqty = 0) 
               	             and  OrdDet_Type = "P" 
       	                     and  ORDHDR.Trns_Type = "8" then do:
    	        Assign ld_ordqty = orddet.ordDet_Perc.
                LC_order = "Pur-Switch".
           end.
           ELSE DO:
               if FUNDS.FundType <> "2"  and Ld_OrdQty <> 0 AND ld_amount = 0 THEN DO:
                  run value(getprogram("insur\funds\getfdrate.p",gl_develop))(buffer funds, OrdHdr.Order_Date, output LD_BIDRATE,output LD_ASKRATE).
                  if return-value <> "" then return return-value. 
                  ASSIGN LD_WORK = (IF Ld_OrdQty < 0 THEN LD_ASKRATE ELSE LD_BIDRATE)
                         ld_amount = round(Ld_OrdQty * ld_work ,CURRENCY.Nbr_Dec)
                         Ld_OrdQty = 0.
               end.
           END.
    
/*          DISP STREAM R-STREAM OrdHdr.Order_Date FORMAT "99/99/9999" WHEN (FIRST-OF(OrdHdr.Order_No)) LABEL "Trade Date"
                               Orddet.MinTrnDate FORMAT "99/99/9999" LABEL "Value Date"
                               LC_order FORMAT "X(12)" LABEL "Order"
                               string(ld_ordqty,IF LC_order = "Pur-Switch" THEN ">>>,>>9.99%" ELSE ">>>,>>>,>>9.99<<<") FORMAT "x(17)" WHEN (ld_ordqty > 0) LABEL "Units"
                               OrdDet.FundCode + " " + Funds.FundDesc FORMAT "X(30)"  LABEL "Fund"
                               Currency.Cur_Short FORMAT "X(3)" LABEL "C/y"
                               ld_amount FORMAT ">>>,>>>,>>9.99" WHEN (ld_amount > 0) LABEL "Amount"      */
       End. /* For Each OrdHdr*/
END. /*pc_value <> "S"*/
END. /*avail Polcom*/ 

RETURN "".

/***************************Internal Procedures************************/   
Procedure Set_Dates:
li_year = YEAR(TODAY).
lc_cbvalue = STRING(MONTH(TODAY)).
Case pc_value:
   when "C" then do:
      Assign    Ld_FrDate     = date(1,1,year(polcom.status_date))
                Ld_ToDate     = polcom.status_date
                li_year       = YEAR(Ld_ToDate).
   end.
   when "S" then do:
      Assign    Ld_FrDate     = TODAY
                Ld_ToDate     = TODAY.
   end.
   when "T" then do:
      Assign    Ld_FrDate     = date(1,1,li_year)
                Ld_ToDate     = TODAY.
   end.
   when "Q" then do:
      Assign    li_work       = int(entry(month(today),"1,1,1,4,4,4,7,7,7,10,10,10"))
	            Ld_FrDate     = date(li_work,1,li_year)
                Ld_ToDate     = TODAY.
   end.
   when "H" then do:
      Assign    li_work       = (IF month(today) <= 6 THEN 1 ELSE 7)
	            Ld_FrDate     = date(li_work,1,li_year)
                Ld_ToDate     = today.
   end.
   OTHERWISE DO:
      Assign    li_work       = INT(lc_cbvalue)
	            Ld_FrDate     = date(li_work,1,li_year).
      RUN value(getprogram("LIB\Lastday.p",gl_develop)) (ld_frdate, output li_work).
      if return-value <> "" then return return-value.
      assign   Ld_ToDate     = Min(date(month(ld_frdate),li_work,li_year),today).
   END.
end.
End Procedure.

Procedure Get_CIF:
   Find PerforId Where PerforId.PIN = Polcom.Pin 
                   and PerforId.SourcePIN = Li_Partnerpin NO-LOCK NO-ERROR.
   IF Avail PerforId THEN 
	  ASSIGN LC_CIF = " , Bank CIF: " + string(PerforId.PersonID).
   ELSE 
	  ASSIGN LC_CIF = "".
End Procedure.	  


Procedure Get_Address:
   Find persons where persons.pin = polcom.pin no-lock no-error.
   if avail persons then Assign Lc_Gender = Persons.Gender.
   RUN value(getprogram("insur\adir\PinInfo.p",gl_develop))  (polcom.pin,OUTPUT Pc_Pin_Info,OUTPUT Pc_Adr_Info).
   if return-value <> "" then return return-value. 
   IF NUM-ENTRIES(Pc_Pin_Info) > 2 THEN ASSIGN Lc_Matricule = ENTRY(2,Pc_Pin_Info,"^").

   IF Pc_Adr_Info <> "" THEN DO:
      DO J = 1 TO NUM-ENTRIES(Pc_Adr_Info,"^") : 
      if trim(Lc_Address) = "" or ENTRY(J,Pc_Adr_Info,"^") = "" then 
	     Assign Lc_Address = Lc_Address + ENTRY(J,Pc_Adr_Info,"^").
	  else
         ASSIGN Lc_Address = Lc_Address + "<BR>" + ENTRY(J,Pc_Adr_Info,"^"). 
      END.
   END.  
End Procedure.

/***/
Procedure Get_Fdlist_Pct:
   Find SMAALP where SMAALP.pol_serno = Polcom.Pol_Serno NO-LOCK NO-ERROR.
   if avail SMAALP then DO:
      if  num-entries(smaalp.prmfnd , "|") > 1 then do:
		  Assign cFundsList	  = entry(3,smaalp.prmfnd,"|")
       	         cFundsPct    = entry(4,smaalp.prmfnd,"|").
 	  end.
   end.    
End Procedure.

/***/
Procedure Get_Position:
IF pc_value <> "S" THEN DO:
    Assign ld_fromdate = ld_frdate - 1.
    For each FundBal where Fundbal.Fiscal_Year = string(YEAR(ld_fromdate),"9999")
                       and Fundbal.Pin         = Polcom.pin
                       and FundBal.Acc_Key     = AccNo            no-lock,
        each Funds  where  Funds.FundCode      = FundBal.FundCode no-lock,
        each currency of Funds no-lock:

        Run value(getprogram("Insur\Funds\GetFundAt.P",gl_develop)) (BUFFER FUNDBAL,ld_fromdate,Output Pd_SalUnit ,Output Pd_PurUnit, Output Pd_BalUnit,
                                                                Output Pd_SalValue,Output Pd_PurValue,Output Pd_BalValue,   
                                                                Output Pd_HoldUnit).
        IF return-value <> "" then return return-value.
        Create T-Openbal.
        Assign T-Openbal.FundCode = Funds.FundCode
               T-OpenBal.OpenU    = Pd_BalUnit
               T-OpenBal.OpenV    = Pd_BalValue.

        if T-OpenBal.OpenU <> 0 and funds.fundtype = "1" then do:
           Run value(getprogram("Insur\Funds\GetFdRate.p",gl_develop)) (buffer funds,ld_fromdate, output ld_BIDRATE,output ld_ASKRATE).
           if return-value <> "" then return return-value. 
           ASSIGN LD_WORK = (IF T-OpenBal.OpenU < 0 THEN ld_ASKRATE ELSE ld_BIDRATE)
                  T-OpenBal.OpenC = round(T-OpenBal.OpenU * ld_work ,CURRENCY.Nbr_Dec).
        end.
    end.
END.
 
For each FundBal where Fundbal.Fiscal_Year = string(YEAR(Ld_ToDate),"9999")
			       and Fundbal.Pin         = Polcom.pin
   				   and FundBal.Acc_Key     = AccNo            no-lock,
	each Funds  where  Funds.FundCode      = FundBal.FundCode no-lock,
    each currency of Funds no-lock:

    Run value(getprogram("Insur\Funds\GetFundAt.P",gl_develop)) (BUFFER FUNDBAL,ld_ToDate,Output Pd_SalUnit ,Output Pd_PurUnit, Output Pd_BalUnit,
                                                          Output Pd_SalValue,Output Pd_PurValue,Output Pd_BalValue,   
     			       	 		                          Output Pd_HoldUnit).	 
    if return-value <> "" then return return-value.  														  
    Assign Ld_Qty      = Pd_BalUnit
	       lc_fdtype   = funds.fundtype
	       Lc_Symbol   = Funds.FundCode
		   Lc_CyDes    = currency.cur_short
		   Lc_LongDes  = currency.cur_Desc
		   Lc_FdDesc   = Funds.FundDesc.
		   
    Run value(getprogram("Insur\Funds\GetFdRate.p",gl_develop)) (buffer funds,ld_todate, output ld_BIDRATE,output ld_ASKRATE).				 
    if return-value <> "" then return return-value. 
	Assign Ld_MFvalue = 0
    	   Ld_BFvalue = 0.
	IF Ld_Qty <> 0 THEN DO:
	   ASSIGN LD_WORK = (IF Ld_Qty < 0 THEN ld_ASKRATE ELSE ld_BIDRATE)
		  	  Ld_MFvalue = round(Ld_Qty * ld_work ,CURRENCY.Nbr_Dec)
			  Ld_BFvalue  = round(Ld_Qty * FUNDBAL.FD_BookRate , CURRENCY.Nbr_Dec).
	END.
				 
    If FundBal.Acc_CurCode <> Polcom.Cur_Code then do:
       Run value(getprogram("Lib\GetCyCvRat.p",gl_develop)) (FundBal.Acc_CurCode,Polcom.Cur_Code,ld_todate,output Ld_Rate,output Li_Dec).	 
       if return-value <> "" then return return-value. 
	   Assign Ld_Mvalue   = Round(Ld_MFvalue * Ld_Rate,Li_Dec)
		      Ld_Bvalue   = Round(Ld_BFvalue * Ld_Rate,Li_Dec).
    End.			   
    Else do: 
       Assign Ld_Mvalue   = Ld_MFvalue 
			  Ld_Bvalue   = Ld_BFvalue.
    End.
	Assign LD_MTOT   = LD_MTOT  + LD_MVALUE
	       LD_Change = (if lc_fdtype = "3" then 0 else (Ld_MFvalue - Ld_BFvalue)).
    lc_pct = "0.00".	  
    IF ld_BFValue <> 0.00 then  Assign Lc_Pct = String((Ld_change * 100) / Ld_BFValue,"->>9.99").
    Find Codes where Codes.Tbl_Name = "_fund_type" 
                 and Codes.Code     =  lc_fdtype no-lock no-error.
    if not avail codes THEN RETURN "Fund Type not available!".

	/* Creation Of Temp Table Position */
	CREATE T-Position.     
	Assign T-Position.Qty       = Ld_Qty
	       T-POSITION.FDTYPE    = Lc_FdType
		   T-Position.LFUND     = funds.LocalFund
		   T-Position.Symbol    = Lc_Symbol
		   T-Position.CyCode    = Funds.Cur_Code
		   T-Position.CyDes     = Lc_CyDes
		   T-Position.FdDesc    = Lc_FdDesc
		   T-Position.MFValue   = Ld_MFValue
		   T-Position.BFValue   = Ld_BFValue
		   T-Position.MValue    = Ld_MValue
		   T-Position.BValue    = Ld_BValue
	       T-Position.Change    = Ld_change
		   T-Position.Pct       = Lc_Pct
		   T-Position.BidRate   = ld_BIDRATE
		   T-Position.AskRate   = ld_ASKRATE
		   T-Position.CyLongDes = Lc_LongDes
		   T-Position.FITYPE    = Codes.Eng_Short
		   T-POSITION.Nbr_Dec   = CURRENCY.Nbr_Dec
		   li_fund   = lookup(lc_symbol,cfundslist).
           If li_fund > 0 then do:
			  T-Position.FdPct = Dec(Entry(li_fund,CFundsPct)).
		   end.
End. /* For Each FundBal */

if Ld_Mtot <> 0 then do:
	ASSIGN LC_FUND = ""
		   LD_MPERC = 0
		   LD_WORK = 0.
	FOR EACH T-POSITION :
	   ASSIGN T-POSITION.MPCT = ROUND(T-POSITION.MVALUE / LD_MTOT * 100,2).
	   IF T-POSITION.MPCT > LD_MPERC THEN ASSIGN LC_FUND   = T-Position.Symbol
												 LD_MPERC  = T-POSITION.MPCT.
	   Assign LD_WORK     = LD_WORK + T-POSITION.MPCT.
	END. 
	
	IF LD_WORK <> 0 AND LD_WORK <> 100 THEN DO:
	   FIND T-POSITION WHERE T-POSITION.SYMBOL = LC_FUND.
	   ASSIGN T-POSITION.MPCT = T-POSITION.MPCT + (100 - LD_WORK).
	END.
end.
	FIND FIRST T-POSITION NO-LOCK NO-ERROR.
	IF AVAIL T-POSITION THEN DO:
	   do li_fund = 1 to num-entries(cfundslist):
		  find t-position where t-position.symbol =  entry(li_fund,cfundslist) no-lock no-error.
		  if not avail t-position then do: 
			 lc_symbol = entry(li_fund,cfundslist).
			  find	Funds  where Funds.FundCode  = lc_symbol no-lock no-error.
              IF NOT AVAIL funds THEN RETURN "Fund not available!".
			  find currency of Funds no-lock no-error.
              IF NOT AVAIL currency THEN RETURN "Currency related to this fund is not available!".
			  Assign Lc_CyDes    = currency.cur_short
                     Lc_LongDes  = currency.cur_Desc
                     Lc_fdtype   = funds.fundtype
 		 	         Lc_FdDesc   = Funds.FundDesc.
             Find Codes where Codes.Tbl_Name = "_fund_type" 
                          and Codes.Code     =  lc_fdtype no-lock no-error.
			  IF NOT AVAIL codes THEN RETURN "Fund type does not exist!".
			  create  T-Position.
			  Assign  T-Position.Symbol    = Lc_Symbol
	                  T-Position.FDTYPE    = Lc_FdType
 		              T-Position.CyCode    = Funds.Cur_Code
		              T-Position.Nbr_Dec   = currency.Nbr_Dec
		              T-Position.LFUND     = funds.LocalFund
					  T-Position.CyDes     = Lc_CyDes
					  T-Position.FdDesc    = Lc_FdDesc
		              T-Position.CyLongDes = Lc_LongDes
		              T-Position.FITYPE    = Codes.Eng_Short
					  T-Position.FdPct     = Dec(Entry(li_fund,CFundsPct))
					  T-Position.Pct       = "0.00".
		  end.
	   end.
	END. /* end avail t-position */
End Procedure.

PROCEDURE Clear_DocDet:
    FOR EACH DOCDET   WHERE DOCDET.DocType  BEGINS "Stat-" + GC_STATION:
        DELETE DOCDET.
    END.             
END PROCEDURE.

