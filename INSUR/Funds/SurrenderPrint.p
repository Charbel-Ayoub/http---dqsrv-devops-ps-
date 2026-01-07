/* Subject : Partial/Total Surrender Printing 
   Author  : J.Roukoz 
   Created : 17/01/2003 
   Modified  : 15/04/2003 */
   
/**** Define Variables ****/
{incl\sysvar.i}
{incl\getprog.i}

DEF PARAMETER BUFFER B-UlPTRANS FOR UlPTRANS.

DEF VAR LC_list      AS CHAR NO-UNDO.
DEF VAR LC_value     AS CHAR NO-UNDO.
DEF VAR lc_fund      AS CHAR NO-UNDO.
DEF VAR ld_vdate     AS DATE NO-UNDO.
DEF VAR LC_disinvest AS CHAR NO-UNDO.
DEF VAR LC_prod      AS CHAR NO-UNDO.
DEF VAR li_trnseq    AS INT  NO-UNDO.
DEF VAR lc_curdesc   AS CHAR NO-UNDO.
DEF VAR lc_bank      AS CHAR NO-UNDO.
DEF VAR Lc_Branch    AS CHAR NO-UNDO.
DEF VAR lc_endno     AS CHAR NO-UNDO.
DEF VAR LC_fcode     AS CHAR NO-UNDO.
DEF VAR ld_oprPct    AS DEC  NO-UNDO.
DEF VAR li_i         AS INT  NO-UNDO.
DEF VAR c            AS INT  NO-UNDO.
DEF VAR lc_cost      AS CHAR NO-UNDO.
DEF VAR lc_trnref    AS CHAR NO-UNDO.
DEF VAR lc_cycode    AS CHAR NO-UNDO.
DEF VAR lc_agtcode   AS CHAR NO-UNDO.
DEF VAR li_posno     AS INT  NO-UNDO.
DEF VAR lc_ref       AS CHAR NO-UNDO.
DEF VAR lc_afulname  AS CHAR NO-UNDO.
DEF VAR LC_GENDER    AS CHAR NO-UNDO.
DEF VAR LC_InsDob    AS CHAR NO-UNDO.
DEF VAR lc_prof      AS CHAR NO-UNDO.
DEF VAR lc_curshort  AS CHAR NO-UNDO.
DEF VAR LC_AADDRESS  AS CHAR NO-UNDO.
DEF VAR LC_APHONES   AS CHAR NO-UNDO.
DEF VAR LC_AOTHERS   AS CHAR NO-UNDO.
DEF VAR LC_ADDRESS   AS CHAR NO-UNDO.
DEF VAR LC_PHONES    AS CHAR NO-UNDO.
DEF VAR LC_inception AS CHAR NO-UNDO.
DEF VAR LC_OTHERS    AS CHAR NO-UNDO.
DEF VAR LC_ATYPE     AS CHAR NO-UNDO.
DEF VAR lc_title     AS CHAR NO-UNDO.
DEF VAR lc_titlesc   AS CHAR NO-UNDO.
DEF VAR lc_DOB       AS CHAR NO-UNDO.
DEF VAR LC_LTYPE     AS CHAR NO-UNDO.
DEF VAR lc_fullname  AS CHAR NO-UNDO.
DEF VAR LC_Gcond     AS CHAR NO-UNDO.
DEF VAR lc_declare   AS CHAR NO-UNDO.
DEF VAR lc_cid       AS CHAR NO-UNDO.
DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR ll_showlocal AS LOG  NO-UNDO.
DEF VAR LC_report    AS CHAR NO-UNDO.
DEF VAR LC_filter    AS CHAR NO-UNDO.
DEF VAR LC_Work      AS CHAR NO-UNDO.
DEF VAR lc_funddesc  AS CHAR NO-UNDO.
DEF VAR LC_Program   AS CHAR NO-UNDO.
DEF VAR ll_localfund AS LOG  NO-UNDO.
DEF VAR Ld_inunits   AS DEC  NO-UNDO.
DEF VAR Ld_inamount  AS DEC  NO-UNDO.
DEF VAR LC_WRK       AS CHAR NO-UNDO.
DEF VAR LI_WORK      AS INT  NO-UNDO.
DEF VAR LC_Transtype AS CHAR NO-UNDO.
DEF VAR LC_sign      AS CHAR NO-UNDO.
DEF VAR LC_adr       AS CHAR NO-UNDO.
DEF VAR lc_fundsyml  AS CHAR NO-UNDO.

DEF TEMP-TABLE T-ORDTRN NO-UNDO
    FIELD Sign       AS CHAR FORMAT "X(1)"
    FIELD Acc_Key         AS CHAR FORMAT "X(20)"
    FIELD FUNDCode        AS CHAR FORMAT "X(15)"
    FIELD FUNDDESC        AS CHAR FORMAT "x(40)"
    FIELD CURCODE         AS CHAR FORMAT "X(2)"
    FIELD curDesc         AS CHAR FORMAT "X(5)"
    FIELD OprUnit         AS DEC  FORMAT ">>>,>>>,>>>,>>9.99<<<<<<"
    FIELD OprValue        AS DEC  FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD SDATE           AS DATE FORMAT "99/99/9999"
    FIELD Rate            LIKE Ordtrn.Ordtrn_Rate
INDEX t-ord AS PRIMARY FUNDCode Acc_Key .

/**** Procedure Logic ****/

IF AVAIL B-ulptrans THEN DO:

    IF b-ulptrans.trn_typ = "9"      THEN ASSIGN LC_Transtype = "Partial".
    ELSE IF b-ulptrans.trn_typ = "T" THEN ASSIGN LC_Transtype = "Total".

    find subfyl where subfyl.sub_serno = B-ulptrans.serialno no-lock no-error.
    if avail subfyl then do:
       ASSIGN lc_endno = string(subfyl.Endors_No).
    end.  

    RUN Get_PersonInfo.
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

    DO li_i = 1 TO num-entries(B-ULPTRANS.FUND_OUT,","):
        FOR EACH T-ORDTRN: 
            DELETE T-ORDTRN.
        END.
        LC_WRK = ENTRY(li_i,B-ULPTRANS.FUND_OUT,",").
        IF LC_wrk <> "" then do:
            ASSIGN LC_FCODE    = ENTRY(1,LC_WRK,"=")
                   LC_WRK      = ENTRY(2,LC_WRK,"=")
                   ld_oprPct   = DEC(ENTRY(1,LC_WRK,":"))
                   Ld_inunits  = DEC(ENTRY(2,LC_WRK,":"))
                   Ld_inamount = DEC(ENTRY(3,LC_WRK,":")).
            
            
            FIND funds where funds.fundcode = LC_FCODE no-lock no-error.
            IF avail funds then do:                   
                lc_fundsyml = (if funds.OffFundCode = "" then funds.fundcode else funds.OffFundCode).
                ASSIGN lc_funddesc  = Funds.FundDesc 
                       ll_localfund = Funds.LocalFund.
                find currency where currency.Cur_Code = Funds.Cur_Code no-lock no-error.
                if avail currency then ASSIGN lc_curshort = currency.cur_short
                                              lc_curdesc  = currency.cur_desc.
                else                   ASSIGN lc_curshort = ""
                                              lc_curdesc  = "".
            END.

            lc_fund = LC_funddesc.

             IF funds.fundtype <> "2" AND Ld_inamount = 0  THEN DO:

                 DO LI_WORK = 1 TO NUM-ENTRIES(b-ULPTRANS.TRN_HDR," "):
                    LC_WORK = ENTRY(LI_WORK,b-ULPTRANS.TRN_HDR," ").
                    IF SUBSTR(LC_WORK,1,2) = "#O" THEN DO:
                        LC_WORK = SUBSTR(LC_work,3).
                        LEAVE.
                    END.
                 END.
            END.
/*
                      EACH FUNDS    WHERE FUNDS.FundCode      = ORDTRN.FundCode
                                      AND FUNDS.fundtype      <> "3"   NO-LOCK,*/
            DO LI_WORK = 1 TO NUM-ENTRIES(B-ULPTRANS.trn_hdr," "):
               LC_WORK = ENTRY(LI_WORK,B-ULPTRANS.trn_hdr," ").
               IF SUBSTR(LC_WORK,1,2) = "#O" THEN DO:
                  LC_WORK = substr(LC_WORK,3).
                  FOR EACH ORDHDR WHERE ORDHDR.Fiscal_Year = ENTRY(1,LC_WORK,"-")
                                    AND ORDHDR.Station_No  = ENTRY(2,LC_WORK,"-")
                                    AND ORDHDR.Order_No    = int(entry(3,LC_WORK,"-")) NO-LOCK ,
                      EACH ORDDET WHERE ORDDET.Fiscal_Year    = ORDHDR.Fiscal_Year
                                    AND ORDDET.Station_No     = ORDHDR.Station_No 
                                    AND ORDDET.Order_No       = ORDHDR.Order_No 
                                    AND ORDDET.FundCode       = Funds.FundCode  NO-LOCK ,
                      EACH ORDTRN WHERE ORDTRN.Fiscal_Year    = ORDDET.Fiscal_Year
                                    AND ORDTRN.Station_No     = ORDDET.Station_No 
                                    AND ORDTRN.Order_No       = ORDDET.Order_No  
                                    AND ORDTRN.Order_Seq      = ORDDET.Order_Seq
                                    AND ORDTRN.Fundcode       = ORDDET.FundCode
                                    AND ORDTRN.Acc_key        <> ""    NO-LOCK, 
                      EACH CURRENCY WHERE CURRENCY.Cur_Code   = FUNDS.Cur_Code NO-LOCK:
                      
                      IF LD_VDATE = ? OR LD_VDATE < ORDTRN.Value_Date THEN 
                         LD_VDATE = ORDTRN.Value_Date.
                      FIND T-ORDTRN WHERE T-ORDTRN.FundCode = Funds.FundCode
                                      AND T-ORDTRN.Acc_Key  = Ordtrn.Acc_Key  EXCLUSIVE NO-WAIT NO-ERROR.
                      IF NOT AVAIL T-ORDTRN THEN DO:
                         CREATE T-ORDTRN.
                         ASSIGN T-ORDTRN.FundCode       = Funds.FundCode
                                T-ORDTRN.Acc_Key        = ORDTRN.Acc_Key
                                T-ORDTRN.Funddesc       = Funds.FundDesc
                                T-ORDTRN.CurDesc        = CURRENCY.Cur_Short
                                T-ORDTRN.CurCode        = CURRENCY.Cur_Code
                                T-ORDTRN.SDATE          = ORDTRN.Value_Date
                                T-ORDTRN.Rate           = ORDTRN.ORDTRN_Rate
                                T-ORDTRN.Sign           = (IF ORDTRN.OrdTrn_Unit < 0 THEN "0" ELSE "2").
                      END.
                      ASSIGN T-ORDTRN.OprValue = T-ORDTRN.OprValue + ORDTRN.OrdTrn_Value
                             T-ORDTRN.OprUnit  = T-ORDTRN.OprUnit  + ORDTRN.OrdTrn_Unit.
                  END. /*end for each*/
               END. /*end if*/
           END. /*end do */
           
           RUN Insur\Funds\GetCashValue.p (B-Ulptrans.PIN,LC_prod,ld_vdate,"99|*|A",OUTPUT LC_list,OUTPUT LC_value).
           if return-value <> "" then RETURN return-value.
           IF LC_list = "99" THEN LC_list = LC_cycode.
        
            /* Reference for Total/Partial Surrender */
            ASSIGN li_trnseq = B-ULPTRANS.Trn_refer.
            FIND codes where codes.tbl_name = "ulptrs_type"
            		   and codes.code       = b-ulptrans.trn_type no-lock no-error.
            IF AVAIL CODES THEN 
               ASSIGN lc_trnref = CODES.Eng_Short + "/" + string(gc_fiscal,"9999") + "/" + string(li_trnseq,"999999").

            /* Creation of DOCDET Record */
            FOR EACH T-ORDTRN NO-LOCK: 
                CREATE DOCDET.
                ASSIGN DOCDET.DocType     = "Trns-" + GC_STATION + "-9"
                       DOCDET.Det_Section = b-ulptrans.trn_type + "-" + b-ulptrans.trn_fiscal + "-" + string(b-ulptrans.trn_refer,"999999999") 
                       DOCDET.DET_FLD1    = LC_fullname 
                       DOCDET.DET_FLD2    = lc_dob + "@" + (IF FUNDS.fundtype <> "2" THEN "            ---- " ELSE string(abs(T-ORDTRN.OprUnit),"->>>,>>9.999999"))
                       DOCDET.DET_FLD3    = LC_adr 
                       DOCDET.DET_FLD4    = LC_inception + "@" + string(b-ulptrans.trn_DATE,"99/99/9999") + "@" + lc_cid
                       DOCDET.DET_FLD5    = LC_cost + "@" + LC_trnref + "@" + LC_Gcond + "@" + LC_branch + "@" + LC_endno 
                       DOCDET.DET_FLD6    = string(abs(T-ORDTRN.OprValue),"->>>,>>>,>>9.99<") + "@" + string(T-ORDTRN.SDATE,"99/99/9999") + "@" + 
                                            (IF FUNDS.fundtype <> "2" THEN "         ---- " ELSE string(T-ORDTRN.Rate,">>>,>>>,>>9.999999")) 
                       DOCDET.DET_FLD7    = LC_fund + "@" + lc_curshort + "@" + lc_fundsyml 
                       DOCDET.DET_FLD8    = LC_Transtype + "@" + LC_sign + "@" + LC_prod + "@" + LC_bank + "@" + LC_ref.
               RELEASE DOCDET.
            END.
       END. /*lc_wrk <> ""*/
    END. /*do*/
END. /*avail b-trans*/

/********** Internal Procedures *****************/
PROCEDURE Get_PersonInfo:
    FIND Polcom where polcom.pol_serno = B-ULPTRANS.POL_SERNO no-lock no-error.
    if avail polcom then do:
       ASSIGN LC_sign = (IF polcom.product = "VUE" THEN "1" ELSE (IF polcom.product = "VUP" THEN "2" ELSE ""))
              LC_prod = trim(polcom.product) + "/" + trim(string(polcom.policy_no))
              LC_inception = string(polcom.inception,"99/99/9999").
       
       find currency where currency.cur_code = polcom.cur_code no-lock no-error.
       if avail currency then assign LC_cycode = currency.cur_short.

       lc_cost = STRING(b-ulptrans.trn_cost,">>,>>9.99<") + " " + LC_cycode.
       find agents where agents.agt_code = polcom.agt_code no-lock no-error.
       if avail agents then do:
          ASSIGN lc_agtcode = entry(2,agents.outletcode,".").
       end.
       

       /*insured info*/
       if polcom.pin <> polcom.inspin then do: 
          find persons where persons.pin = polcom.inspin no-lock no-error.
          if available persons then do:
             assign lc_afulname = persons.per_title + " " + persons.firstname + " " + persons.father + " " + persons.family.
             assign lc_gender = (if lc(persons.gender) = "m" then "Male" else "Female").
             find profession where profession.prof_code = persons.prof_code.
             if avail profession then assign lc_prof = profession.prof_desc. 
             if (persons.dob_day <> 0 and persons.dob_month <> 0 and persons.dob_day <> 0) then 
                 assign lc_InsDOB = string(persons.dob_day,"99") + "/" + string(persons.dob_month,"99") + "/" + string(persons.dob_year,"9999").
             else assign lc_InsDOB = string(persons.dob_year,"9999").
          end.
          RUN  value(getprogram('LIB\GetAddress.p',gl_develop)) (polcom.inspin,polcom.adr_seq,OUTPUT LC_AADDRESS, OUTPUT LC_APHONES, OUTPUT LC_AOTHERS, OUTPUT LC_ATYPE). 
          if return-value <> "" then RETURN return-value.
        end.

         /*policy holder info*/	
         find persons where persons.pin = polcom.pin no-lock no-error.
         if avail persons then do:
             if (persons.dob_day <> 0 and persons.dob_month <> 0 and persons.dob_day <> 0) then 
                  assign lc_DOB = string(persons.dob_day,"99") + "/" + string(persons.dob_month,"99") + "/" + string(persons.dob_year,"9999").
             else assign lc_DOB = string(persons.dob_year,"9999").
         end.
         RUN value(getprogram('LIB\GetAddress.p',gl_develop)) (polcom.pin,polcom.adr_seq,OUTPUT LC_ADDRESS, OUTPUT LC_PHONES, OUTPUT LC_OTHERS, OUTPUT LC_LTYPE). 
         if return-value <> "" then RETURN return-value.

         if polcom.pin = polcom.inspin then assign  lc_title = "Policyholder/Insured".
         assign lc_fullname  = polcom.policyname .
         LC_GCond = POLCOM.GCondRef.
         IF LC_GCond = "" THEN DO:
             RUN value(getprogram('lib\GetGCond.p',gl_develop)) (POLCOM.Product, POLCOM.FirstInception, POLCOM.Inception, OUTPUT LC_GCond).
             if return-value <> "" then RETURN return-value.
         END.

         lc_adr = (IF polcom.pin <> polcom.inspin THEN LC_Aaddress ELSE LC_address).
             

         FIND POFSALE WHERE POFSALE.agencyno = polcom.agencyno NO-LOCK NO-ERROR.
         IF AVAIL pofsale THEN DO:
            FIND POSOLET WHERE POSOLET.POSType  = "B"
                           AND POSOLET.POSNo    = POFSALE.POSNO
                           AND POSOLET.OutletNo = int(ENTRY(2,POLCOM.SOURCECODE,".")) NO-LOCK NO-ERROR.
            IF AVAIL POSOLET THEN  DO:
               ASSIGN LC_BRANCH = POSOLET.OutletName.

               FIND PERFORID WHERE PERFORID.PIN       = polcom.pin
                               AND PERFORID.SourcePIN = POFSALE.Pin NO-LOCK NO-ERROR.
               IF AVAIL PERFORID THEN do:
                  ASSIGN lc_cid = string(polcom.pin) + "- CIF: " + PERFORID.PersonID.
               END. 
               ASSIGN lc_ref = trim(string(posolet.posno)) + "-" + trim(string(POSOLET.CO_AgtCode))  + "-" + trim(string(POSOLET.BranchCode)).
           
               FIND persons WHERE persons.PIN = pofsale.pin NO-LOCK NO-ERROR.
               IF AVAIL PERSONS THEN do:
                  ASSIGN lc_bank = PERSONS.FirstName.
               end.  
            END. /*posolet*/
         END. /* pofsale */
    END. /*End Polcom*/
RETURN "".
END PROCEDURE.




