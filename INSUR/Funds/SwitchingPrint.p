/* Subject : Switching Printing 
   Author : J.Roukoz 
   Created   : 27/01/2003
   Modified  : 15/04/2003 */
   
/**** Define Variables & Temp Tables ****/
{incl\sysvar.i}
{incl\getprog.i}

DEF PARAMETER BUFFER B-UlPTRANS FOR UlPTRANS.

DEF VAR  LC_fullname AS CHAR NO-UNDO.
DEF VAR  LC_dob      AS CHAR NO-UNDO.
DEF VAR  LC_address  AS CHAR NO-UNDO.
DEF VAR  LC_phones   AS CHAR NO-UNDO.
DEF VAR  LC_others   AS CHAR NO-UNDO.
DEF VAR  LC_LType    AS CHAR NO-UNDO.
DEF VAR  LC_prod     AS CHAR NO-UNDO.
DEF VAR  lc_cid      AS CHAR NO-UNDO.
DEF VAR  LC_ref      AS CHAR NO-UNDO.
DEF VAR  LD_SharePct AS DEC  NO-UNDO.
DEF VAR  LC_FundCode AS CHAR NO-UNDO.
DEF VAR  LI_WORK     AS INT  NO-UNDO.
DEF VAR  LC_WORK     AS CHAR NO-UNDO.
DEF VAR  ld_OprValue AS DEC  NO-UNDO.
DEF VAR  li_wrk      AS INT  NO-UNDO.
DEF VAR  li_i        AS INT  NO-UNDO.
DEF VAR  LC_WRK      AS CHAR NO-UNDO.
DEF VAR  LC_proddesc AS CHAR NO-UNDO.
DEF VAR  LD_VDATE    AS DATE NO-UNDO.
DEF VAR  LD_MAXVDATE AS DATE NO-UNDO.
DEF VAR  LC_list     AS CHAR NO-UNDO.
DEF VAR  LC_value    AS CHAR NO-UNDO.
DEF VAR  LC_CyCode   AS CHAR NO-UNDO.
DEF VAR  LC_sign     AS CHAR NO-UNDO.

DEF TEMP-TABLE T-ORDTRN NO-UNDO
    FIELD Sign  AS CHAR FORMAT "X(1)"
    FIELD Acc_Key         AS CHAR FORMAT "X(20)"
    FIELD FUNDCode        AS CHAR FORMAT "X(15)"
    FIELD FUNDDESC        AS CHAR FORMAT "x(40)"
    FIELD fundtype        AS CHAR FORMAT "X"
    FIELD CURCODE         AS CHAR FORMAT "X(2)"
    FIELD curDesc         AS CHAR FORMAT "X(5)"
    FIELD OprUnit         AS DEC  FORMAT ">>>,>>>,>>>,>>9.99<<<<<<"
    FIELD OprValue        AS DEC  FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD SDATE           AS DATE FORMAT "99/99/9999"
    FIELD Rate            LIKE Ordtrn.Ordtrn_Rate
INDEX t-ord AS PRIMARY FUNDCode Acc_Key .

/************* logic *******************/

  FIND POLCOM WHERE POLCOM.pol_serno = B-Ulptrans.pol_serno NO-LOCK NO-ERROR.
  IF AVAIL POLCOM THEN DO:
     RUN Get_PersonInfo.
     IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
  END.


   DO LI_WORK = 1 TO NUM-ENTRIES(B-ULPTRANS.trn_hdr," "):
      LC_WORK = ENTRY(LI_WORK,B-ULPTRANS.trn_hdr," ").
      IF SUBSTR(LC_WORK,1,2) = "#O" THEN DO:
          LC_WORK = substr(LC_WORK,3).
          FOR EACH ORDHDR WHERE ORDHDR.Fiscal_Year = ENTRY(1,LC_WORK,"-")
                            AND ORDHDR.Station_No  = ENTRY(2,LC_WORK,"-")
                            AND ORDHDR.Order_No    = int(entry(3,LC_WORK,"-")) NO-LOCK ,
              EACH ORDDET WHERE ORDDET.Fiscal_Year    = ORDHDR.Fiscal_Year
                            AND ORDDET.Station_No     = ORDHDR.Station_No 
                            AND ORDDET.Order_No       = ORDHDR.Order_No   NO-LOCK ,
              EACH ORDTRN WHERE ORDTRN.Fiscal_Year    = ORDDET.Fiscal_Year
                            AND ORDTRN.Station_No     = ORDDET.Station_No 
                            AND ORDTRN.Order_No       = ORDDET.Order_No  
                            AND ORDTRN.order_Seq      = ORDDET.Order_Seq
                            AND ORDTRN.Fundcode       = ORDDET.FundCode
                            AND ORDTRN.Acc_key        <> ""    NO-LOCK, 
              EACH FUNDS    WHERE FUNDS.FundCode      = ORDTRN.FundCode
                              AND FUNDS.fundtype      <> "3"   NO-LOCK,
              EACH CURRENCY WHERE CURRENCY.Cur_Code   = funds.Cur_Code NO-LOCK:

              IF LD_VDATE = ? OR LD_VDATE < ORDTRN.Value_Date THEN 
                 LD_VDATE = ORDTRN.Value_Date.


              FIND T-ORDTRN WHERE T-ORDTRN.FundCode = FUNDS.FundCode
                              AND T-ORDTRN.Acc_Key  = ORDTRN.Acc_Key  EXCLUSIVE NO-WAIT NO-ERROR.
              IF NOT AVAIL T-ORDTRN THEN DO:
                 CREATE T-ORDTRN.
                 ASSIGN T-ORDTRN.FundCode       = FUNDS.FundCode
                        T-ORDTRN.Acc_Key        = ORDTRN.Acc_Key
                        T-ORDTRN.Funddesc       = Funds.FundDesc
                        T-ORDTRN.fundtype       = FUNDS.fundtype
                        T-ORDTRN.CurDesc        = CURRENCY.Cur_Short
                        T-ORDTRN.CurCode        = CURRENCY.Cur_Code
                        T-ORDTRN.SDATE          = ORDTRN.Value_Date
                        T-ORDTRN.Rate           = ORDTRN.ORDTRN_rate.
                        T-ORDTRN.Sign           = (IF ORDTRN.OrdTrn_Unit < 0 THEN "0" ELSE "2").
              END.
              ASSIGN T-ORDTRN.OprValue = T-ORDTRN.OprValue + ORDTRN.OrdTrn_Value
                     T-ORDTRN.OprUnit  = T-ORDTRN.OprUnit  + ORDTRN.OrdTrn_Unit.
          END. /*end for each*/
      END. /*end if*/
   END. /*end do */

   RUN Insur\Funds\GetCashValue.p (B-Ulptrans.PIN,LC_prod,ld_vdate,"99|*|A",OUTPUT LC_list,OUTPUT LC_value).
   if return-value <> "" then RETURN RETURN-VALUE.
   IF LC_list = "99" THEN LC_list = LC_cycode.

   /*Creation of DocDet*/
   FOR EACH T-ORDTRN NO-LOCK:
       CREATE DOCDET.
       ASSIGN DOCDET.DocType     = "Trns-" + GC_STATION + "-8"
              DOCDET.Det_Section = b-ulptrans.trn_type + "-" + b-ulptrans.trn_fiscal + "-" + string(b-ulptrans.trn_refer,"999999999") + "-" + "0"
              DOCDET.det_seq     = INT(T-Ordtrn.Sign)
              DOCDET.Det_Type    = T-Ordtrn.Sign
              DOCDET.DET_FLD1    = LC_fullname
              DOCDET.DET_FLD2    = lc_dob + "@" + LC_prod + "@" + LC_ref + "@" + LC_proddesc
              DOCDET.DET_FLD3    = LC_address
              DOCDET.DET_FLD4    = T-ORDTRN.FundCode + "@" + T-ORDTRN.Funddesc + "@" + LC_sign
              DOCDET.DET_FLD5    = T-ORDTRN.CurCode  + "@" + T-ORDTRN.Curdesc + "@" + string(b-ulptrans.trn_DATE,"99/99/9999")
              DOCDET.DET_FLD6    = string(T-ORDTRN.SDATE,"99/99/9999") + "@" + LC_list + "@" + string(dec(LC_value),">>>,>>>,>>>") + "@" + string(Ld_VDate,"99/99/9999")
              DOCDET.DET_FLD7    = (IF T-ORDTRN.fundtype <> "2" THEN "    -----" ELSE string(T-ORDTRN.Rate,">>>,>>>,>>9.999999"))
              DOCDET.DET_FLD8    = (IF T-ORDTRN.fundtype <> "2" THEN "    -----" ELSE string(abs(T-ORDTRN.OprUnit),"->>>,>>9.999999")) + "@" + string(abs(T-ORDTRN.OprValue),"->>>,>>>,>>9.99<").
       RELEASE DOCDET.
   END.

/****************************Internal Procedures****************************************/

PROCEDURE Get_PersonInfo:
ASSIGN LC_fullname = polcom.policyname
       LC_prod     = trim(polcom.product) + "/" + trim(string(polcom.policy_no))
       LC_sign     = (IF polcom.product = "VUE" THEN "1" ELSE (IF polcom.product = "VUP" THEN "2" ELSE "-")).

FIND currency WHERE currency.cur_code = Polcom.Cur_Code NO-LOCK NO-ERROR.
IF AVAIL currency  THEN ASSIGN LC_CyCode = currency.cur_short. 
FIND posprod WHERE posprod.product = polcom.product NO-LOCK NO-ERROR.
IF AVAIL posprod THEN DO:
   LC_proddesc = posprod.EngProdName.
END.

FIND persons where persons.pin = polcom.pin no-lock no-error.
IF AVAIL persons then do:
    if (persons.dob_day <> 0 and persons.dob_month <> 0 and persons.dob_day <> 0) then 
         assign lc_DOB = string(persons.dob_day,"99") + "/" + string(persons.dob_month,"99") + "/" + string(persons.dob_year,"9999").
    else assign lc_DOB = string(persons.dob_year,"9999").
END.
RUN Lib\GetAddress.p (polcom.pin,polcom.adr_seq,OUTPUT LC_Address,OUTPUT LC_Phones,OUTPUT LC_Others, OUTPUT LC_LType). 
if return-value <> "" then RETURN return-value.

FIND POFSALE WHERE POFSALE.agencyno = polcom.agencyno NO-LOCK NO-ERROR.
IF AVAIL pofsale THEN DO:
    FIND POSOLET WHERE POSOLET.POSType  = "B"
                   AND POSOLET.POSNo    = POFSALE.POSNO
                   AND POSOLET.OutletNo = int(ENTRY(2,POLCOM.SOURCECODE,".")) NO-LOCK NO-ERROR.
    IF AVAIL POSOLET THEN  DO:
       FIND PERFORID WHERE PERFORID.PIN       = polcom.pin
                       AND PERFORID.SourcePIN = POFSALE.Pin NO-LOCK NO-ERROR.
       IF AVAIL PERFORID THEN do:
          lc_cid = string(polcom.pin) + "- CIF: " + PERFORID.PersonID.
       END. 
       lc_ref = trim(string(posolet.posno)) + "-" + trim(string(POSOLET.CO_AgtCode))  + "-" + trim(string(POSOLET.BranchCode)).
    END.
END.
RETURN "".
END PROCEDURE.


                                                          
