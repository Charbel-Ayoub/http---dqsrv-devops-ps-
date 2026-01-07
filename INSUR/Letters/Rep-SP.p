/*-----------------------------------------------------------
         File: Insur\Letters\Rep-sp.P
  Description: Printing statement of account
  author : Raffi Kouzoudjian 
------------------------------------------------------------*/
{incl\sysvar.i}
{INCL\DQ-LOOKUP.I}
{incl\getprog.i}

&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"


DEF       PARAMETER BUFFER LETTERS FOR LETTERS.
DEF INPUT PARAMETER        PC_Type AS CHAR          NO-UNDO.

DEF VAR LC_DELEM                   AS CHAR          NO-UNDO.                           
DEF VAR LC_Delm                    AS CHAR init "^" NO-UNDO. 
DEF BUFFER b-persons FOR persons.
DEF BUFFER B-Polcom  FOR Polcom.

{INSUR\prod\alp\transactions\ALPTRN.I "NEW"}
{insur\PROD\ALP\AlpTch.i "New"}
{INSUR\PROD\ALP\KYNCVRS.I}  

/* Local Variable Definitions --- */
DEF VAR LC_LtrTyp       AS CHAR     NO-UNDO.
DEF VAR LC_LtrRef       AS CHAR     NO-UNDO.
DEF VAR LC_TYPE         AS CHAR     NO-UNDO.
DEF VAR LC_curd         AS CHAR     NO-UNDO. 
DEF VAR LC_curfull      AS CHAR     NO-UNDO.
DEF VAR LC_CurShort     AS CHAR     NO-UNDO.
DEF VAR LC_CurShort1    AS CHAR     NO-UNDO.
DEF VAR LC_NAME         AS CHAR     NO-UNDO.
DEF VAR LC_INSNAME      AS CHAR     NO-UNDO.
DEF VAR LC_PRD_NAME     AS CHAR     NO-UNDO.
DEF VAR LC_CoAdr        AS CHAR     NO-UNDO.
DEF VAR LC_ADR1         AS CHAR     NO-UNDO.
DEF VAR LC_ADR2         AS CHAR     NO-UNDO.
DEF VAR LC_ADR3         AS CHAR     NO-UNDO.
DEF VAR LC_contract     AS CHAR     NO-UNDO.
DEF VAR LC_proposal     AS CHAR     NO-UNDO.
DEF VAR LC_CoName       AS CHAR     NO-UNDO.
DEF VAR LC_payfrq       AS CHAR     NO-UNDO.
DEF VAR LC_PoBox        AS CHAR     NO-UNDO.
DEF VAR LC_FUNDS        AS CHAR     NO-UNDO.
DEF VAR LC_Temp_FUNDS   AS CHAR     NO-UNDO.
DEF VAR LI_I            AS INT      NO-UNDO.
DEF VAR LC_TEMP-FUNDS   AS CHAR     NO-UNDO.
DEF VAR LC_UNITS        AS CHAR     NO-UNDO.
DEF VAR LC_RATE         AS CHAR     NO-UNDO.
DEF VAR LC_AMNT         AS CHAR     NO-UNDO.
DEF VAR LC_ALLOC        AS CHAR     NO-UNDO.
DEF VAR lD_AllocTmp     AS DEC      NO-UNDO.
DEF VAR LC_LIST         AS CHAR     NO-UNDO.
DEF VAR LC_ENDATE       AS CHAR     NO-UNDO.
DEF VAR LC_FUND         AS CHAR     NO-UNDO.
DEF VAR LC_IA-AMNT      AS CHAR     NO-UNDO. /* used to hold the Transition Value */
DEF VAR LC_FRMDATE      AS CHAR     NO-UNDO.
DEF VAR LD_TODATE       AS DATE     NO-UNDO.
DEF VAR LC_ACCKEY       AS CHAR     NO-UNDO.
DEF VAR LD_SOP          AS DEC      NO-UNDO.
DEF VAR LD_SPSOP        AS DEC      NO-UNDO.
DEF VAR LD_Cash         AS DEC      NO-UNDO.
DEF VAR LC_SPDATE       AS CHAR     NO-UNDO.
DEF VAR LC_SPTYPE       AS CHAR     NO-UNDO.
DEF VAR LC_intrs        AS CHAR     NO-UNDO.
DEF VAR LD_CASHVALUE    AS DEC      NO-UNDO.
DEF VAR LD_AVIALBLE     AS DEC      NO-UNDO.
DEF VAR LD_ANNIV        AS DATE     NO-UNDO.
DEF VAR Ld_Loan         AS DEC      NO-UNDO.
DEF VAR Ld_LoanInt      AS DEC      NO-UNDO.
DEF VAR ld_SubTotal     AS DEC      NO-UNDO.
DEF VAR Ld_APS          AS DEC      NO-UNDO.
DEF VAR Ld_APSInt       AS DEC      NO-UNDO.
DEF VAR LC_AGTPRD       AS CHAR     NO-UNDO.
DEF VAR LC_PRDALP       AS CHAR     NO-UNDO. /*SH*/ 
DEF VAR LI_FLTSEQ       AS INT      NO-UNDO. /*SH*/
DEF VAR LD_TempDate     AS DATE     NO-UNDO. /*SH*/
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_X            AS INT INIT 0 NO-UNDO. /* used to control the printing of 2 Benefits on the same line on the Report Builder */
DEF VAR LD_AllocTot     AS DEC      NO-UNDO.   /* used to hold the Total Allocation in percentage */
DEF VAR LD_Transition   AS DEC      NO-UNDO.   /* used to hold the LD_Transition in percentage */
DEF VAR LD_SopTemp      AS DEC      NO-UNDO.   /* used to hold the SOP + Transition Account */
DEF VAR Ld_TrnDate      AS DATE     NO-UNDO.
DEF VAR LI_SerialNo     AS INT      NO-UNDO.

DEF VAR ld_prvAnv       AS DATE     NO-UNDO.
DEF VAR licntr          AS INT      NO-UNDO.
DEF VAR LD_PolNxtRen    AS DATE     NO-UNDO.
DEF VAR LD_AnvDate      AS DATE     NO-UNDO.
DEF VAR li_counter      AS INT      NO-UNDO.
DEF VAR LC_ExcludAgt    AS CHAR     NO-UNDO. /*request 6649*/
DEF VAR LC_exl          AS CHAR     NO-UNDO.

    LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.
               
    ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_TYPE,"/"))
           LC_LtrRef = substr(PC_TYPE, length(ENTRY(1,PC_TYPE,"/")) + 2)
           LC_ExcludAgt = "D061".    

    /* getting current letter */
    FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp
                         and Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
    IF NOT AVAIL LETTERS THEN RETURN "LETTER NOT FOUND:" + PC_TYPE.

    ASSIGN LC_Type    = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG.

    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAIL POLCOM THEN RETURN "1- Policy not found".

    FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "2- Currency not found".    

    FIND SMAALP WHERE SMAALP.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAIL SMAALP THEN RETURN "3- SMAALP not found".

    LC_coname = "-".
    FIND PERSONS WHERE PERSONS.PIN = GI_COPIN NO-LOCK NO-ERROR.
    IF AVAIL PERSONS THEN DO:
       IF letters.cor_lang = "2" THEN LC_coname = {incl\aFullName.i persons}.
                                 ELSE LC_coname = {incl\FullName.i persons}.
    END.

    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_NAME = "-".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, letters.cor_lang , NO,OUTPUT LC_NAME). /**/
 
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.INSPIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_INSNAME = "-".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, letters.cor_lang , NO,OUTPUT LC_INSNAME).

    /*SH*/
    ASSIGN LC_AGTPRD = (POLCOM.PRODUCT + "-" + TRIM(POLCOM.Agt_Code)).
    FIND CODES WHERE CODES.TBL_NAME = "_ALPBAS-NAME"
                 AND CODES.CODE     = LC_AGTPRD
               NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
        ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN CODES.Arb_Full ELSE CODES.Eng_Full).
    END.
    ELSE DO:
        FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODUCT THEN ASSIGN LC_PRD_NAME = "".
        ELSE DO:
            ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN PRODUCT.Arab_Desc ELSE PRODUCT.Prod_Desc).
        END.
    END.
    /*SH*/

    /*RS*/
        FIND LAST B-polcom WHERE B-POLCOM.Rec_Type    = "2"   
                             AND B-POLCOM.Product     = POLCOM.Product       
                             AND B-POLCOM.Policy_No   = POLCOM.Policy_No        NO-LOCK NO-ERROR.
    /*RS*/

    FIND ADDRESS WHERE ADDRESS.PIN     = POLCOM.PIN /*PERSONS.PIN*/
                   AND ADDRESS.ADR_SEQ = POLCOM.Adr_Seq /*PERSONS.Col_Adr */
                 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ADDRESS THEN ASSIGN LC_ADR1  = "-"
                                         LC_ADR2  = "-"
                                         LC_ADR3  = "-"
                                         LC_CoAdr = ""
                                         LC_POBOX = "-".
    ELSE ASSIGN LC_ADR1   = ADDRESS.Adr_Line1  
                LC_ADR2   = ADDRESS.Adr_Line2
                LC_ADR3   = ADDRESS.Adr_Line3
                LC_CoAdr  = (IF ADDRESS.Adr_Type = "B" THEN ADDRESS.CoName ELSE "")
                LC_PoBox  = (IF ADDRESS.Adr_PoBox <> "" THEN "P.O.Box:" + ADDRESS.Adr_PoBox ELSE "-").
    
    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).

   /* LC_PayFrq = STRING(index("YHQM",POLCOM.Pay_Frq)). */
    ASSIGN  LC_PayFrq = STRING(index("YHQM",(IF AVAIL B-polcom THEN B-POLCOM.Pay_Frq ELSE POLCOM.Pay_Frq))). /*RS*/
    RUN Lib\GETFULL.p ("FRQ_CODE", LC_PayFrq, Letters.COR_LANG ,NO, OUTPUT LC_PayFrq). 
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
 
    ASSIGN LC_CurShort  = ENTRY(2,LC_CurD)
           LC_CurShort1 = "(" + ENTRY(2,LC_CurD) + ")"
           LC_curfull   = IF letters.cor_lang = "2" THEN ENTRY(1,LC_CurD) ELSE ENTRY(2,LC_CurD) 
           lc_contract  = (IF letters.cor_lang = "2" THEN
                          TRIM(string(polcom.policy_no,">>>>>>>9")) + "/" + trim(STRING(polcom.und_yr,"9999")) + "/" + letters.product ELSE
                          letters.product + "/" + trim(STRING(polcom.und_yr,"9999")) + "/" + TRIM(string(polcom.policy_no,">>>>>>>9")))
           LC_proposal  = string(polcom.proposal)
           LC_SPDATE    = DQ-LOOKUP("SP-DATE",LETTERS.DETAILS,"",LC_DELEM)
          /* Ld_TrnDate   = DATE(DQ-LOOKUP("trndate",LETTERS.DETAILS,"",LC_DELEM))*/
           LI_SerialNo   = INT(DQ-LOOKUP("SerialNo",LETTERS.DETAILS,"",LC_DELEM)).
    /*SH*/ /* SOP DATE */
    RUN VALUE(GetProgram("INSUR\PROD\GETFLEETPRD.p",GL_Develop)) (BUFFER POLCOM, OUTPUT LC_PRDALP,OUTPUT LI_FLTSEQ).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    RUN VALUE(GetProgram("INSUR\PROD\ALPGETSTR.p",GL_Develop)) (LC_PRDALP,LI_FLTSEQ,"UnitLnkPlan",POLCOM.Cur_Code,OUTPUT LC_Work).
    ASSIGN LD_TempDate = DATE(LC_SPDATE).
    IF LC_Work = "Yes" THEN DO:
        RUN Lib\SUBMTH.P(INPUT-OUTPUT LD_TempDate,1).
        ASSIGN LD_TempDate = DATE("15/" + STRING(MONTH(LD_TempDate)) + "/" + STRING(YEAR(LD_TempDate))).
    END.
    /*SH*/
           /* get last anniv date before the sa-date */
           LD_ANNIV = POLCOM.Expiry.
           REPEAT WHILE LD_ANNIV >= DATE(LC_SPDATE):
               RUN lib\SubMth.p (INPUT-OUTPUT LD_ANNIV, 12).
           END.
           IF LD_ANNIV > DATE(LC_SPDATE) THEN RUN lib\SubMth.p (INPUT-OUTPUT LD_ANNIV, 12).

    ASSIGN LC_FRMDATE  = STRING(LD_ANNIV,"99/99/9999")
           LD_TODATE   = DATE(LC_SPDATE)
           LD_SPSOP    = DEC(DQ-LOOKUP("SP-SOP",LETTERS.DETAILS,"",LC_DELEM))
           LD_Cash     = DEC(DQ-LOOKUP("SP-CASH",LETTERS.DETAILS,"",LC_DELEM))
           LC_SPType   = DQ-LOOKUP("SP-TYPE",LETTERS.DETAILS,"",LC_DELEM)
           LC_intrs    = DQ-LOOKUP("LIST-INTRS",LETTERS.DETAILS,"",LC_DELEM)
           LC_funds    = DQ-LOOKUP("LIST-FUNDS",LETTERS.DETAILS,"",LC_DELEM)
           Lc_IA-AMNT  = DQ-LOOKUP("IA-AMOUNT",LETTERS.DETAILS,"",LC_DELEM)
           Ld_Loan     = dec(DQ-LOOKUP("Loan",LETTERS.DETAILS,"",LC_DELEM))
           Ld_LoanInt  = dec(DQ-LOOKUP("LoanInt",LETTERS.DETAILS,"",LC_DELEM))
           Ld_APS      = dec(DQ-LOOKUP("APS",LETTERS.DETAILS,"",LC_DELEM))
           Ld_APSInt   = dec(DQ-LOOKUP("APSInt",LETTERS.DETAILS,"",LC_DELEM))
           LC_ACCKEY   = (TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/")
           ld_SubTotal = Ld_Loan + Ld_LoanInt + Ld_APS + Ld_APSInt
           LC_exl      = (IF LOOKUP(POLCOM.Agt_Code,LC_ExcludAgt) > 0 THEN "" ELSE "-").
    
    /*RUN VALUE(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY, 0, LD_TODATE, OUTPUT LD_SOP, OUTPUT LD_CASHVALUE,OUTPUT LD_AVIALBLE).*/

    /**** Create DocDet ****/      
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = LC_Type
           DOCDET.Pol_SerNo   = Letters.POL_SERNO
           DOCDET.Sub_SerNo   = 0
           DOCDET.Det_Section = Pc_type                  
           DOCDET.Det_Seq     = 0                         
           DOCDET.Det_Fld1    = LC_contract + LC_delm + lc_proposal + lc_delm + LC_PRD_NAME 
           DOCDET.Det_Fld2    = LC_CurShort + lc_delm + LC_curFull + LC_DELM + POLCOM.Agt_Code + LC_delm + LC_CurShort1 + LC_delm + LC_exl
           DOCDET.Det_Fld3    = LC_Name + LC_delm + LC_INSNAME + LC_delm + LC_SPType + LC_delm + LC_intrs + LC_delm
                                + string(Ld_Loan) + LC_Delm + string(Ld_LoanInt) + LC_Delm + string(Ld_APS) + LC_delm + string(Ld_APSInt) + LC_delm + STRING(ld_SubTotal) + LC_delm
           DOCDET.Det_Fld4    = LC_ADR1 + LC_delm + LC_ADR2 + LC_delm + LC_ADR3 + LC_delm + LC_PoBox
           DOCDET.Det_Fld5    = lc_CoName + lc_delm + string(letters.ltrdate,"99/99/9999") + LC_delm + LC_payfrq + LC_DELM + LC_CoAdr
           DOCDET.Det_Fld6    = (LC_SPDATE + LC_delm + LC_FRMDATE + LC_delm + STRING(LD_Cash) + LC_delm + 
                                LC_IA-AMNT + LC_delm + LC_ENDATE + LC_Delm + STRING(LD_TempDate,"99/99/9999")) + LC_Delm + STRING(LD_SopTemp).
            /*MESSAGE "DOCDET.Det_Fld6: " + ENTRY(3,DOCDET.Det_Fld6,"^") .*/
    /*********************************************************************************************/
    /* This loop is used in order to calculate(addition) the Total Account Value so that it can  */
    /* be used for calculating the percentages of the Funds                            ***********/
    DO li_i = 1 TO NUM-ENTRIES(LC_FUNDS,"/"):
        ASSIGN LC_TEMP-FUNDS = ENTRY(LI_I,LC_FUNDS,"/").
        FIND FUNDS WHERE FUNDS.FUNDCODE = ENTRY(1,LC_TEMP-FUNDS,"^") NO-LOCK NO-ERROR.
        IF NOT AVAILABLE funds  THEN NEXT.
        IF FUNDS.FundType = "3" THEN NEXT.  
            ASSIGN LC_AMNT     = (IF NUM-ENTRIES(ENTRY(LI_I,LC_FUNDS,"/"),"^") >= 4 
                                  THEN ENTRY(4,ENTRY(LI_I,LC_FUNDS,"/"),"^") ELSE "")
                   LD_SopTemp  = LD_SopTemp + DEC(LC_AMNT).

    END.

    /* we add the transition account value to the SOP Value */
    IF LC_IA-AMNT <> "" THEN DO:
       ASSIGN LD_SopTemp = LD_SopTemp + dec(LC_IA-AMNT).
    END.
    
    /* In this DO loop according to the number of FUNDS we assign the UNIT,RATE,AMOUNT and the  */
    /* ALLOCATION (%) of each Fund in DOCDET.Det_Fld7 & DOCDET.Det_Fld8 */
    
    DO li_i = 1 TO NUM-ENTRIES(LC_FUNDS,"/"):
        ASSIGN LC_TEMP-FUNDS = ENTRY(LI_I,LC_FUNDS,"/").
        FIND FUNDS WHERE FUNDS.FUNDCODE = ENTRY(1,LC_TEMP-FUNDS,"^") NO-LOCK NO-ERROR.
        IF NOT AVAILABLE funds  THEN NEXT.
        IF FUNDS.FundType = "3" THEN NEXT.  
        ASSIGN LC_units = (IF NUM-ENTRIES(ENTRY(LI_I,LC_FUNDS,"/"),"^") >= 2 
                           THEN ENTRY(2,ENTRY(LI_I,LC_FUNDS,"/"),"^") ELSE "")
               LC_RATE = (IF NUM-ENTRIES(ENTRY(LI_I,LC_FUNDS,"/"),"^") >= 3 
                           THEN ENTRY(3,ENTRY(LI_I,LC_FUNDS,"/"),"^") ELSE "")
               LC_AMNT = (IF NUM-ENTRIES(ENTRY(LI_I,LC_FUNDS,"/"),"^") >= 4 
                           THEN ENTRY(4,ENTRY(LI_I,LC_FUNDS,"/"),"^") ELSE "").
        
        /* Getting the Allocation in percentage by dividing the FUNDS Value of each Fund with  */
        /* the LD_SOPTemp (LD_SOP + LD_Transition)                                             */                                                                            
        IF (LC_AMNT <> "") THEN DO:
            ASSIGN LC_ALLOC    = (IF LD_SPSOP = 0 THEN "" ELSE STRING(ROUND((DEC(LC_AMNT) / LD_SopTemp) * 100 ,2)))
                   LD_AllocTot = LD_AllocTot + (IF LD_SPSOP = 0 THEN 0 ELSE ROUND((DEC(LC_AMNT) / LD_SopTemp * 100),2)).
        END.
        ASSIGN LC_LIST = LC_UNITS + "*" + LC_RATE + "*" + LC_AMNT + "*" + LC_ALLOC.
        
        IF DEC(LC_AMNT) <> 0 THEN DO:
            ASSIGN DOCDET.Det_Fld7 = (IF DOCDET.Det_Fld7 = "" THEN LC_LIST ELSE DOCDET.Det_Fld7 + LC_delm + LC_LIST).
            /*THE ENTRIES OF FIELD7 AND FIELD8 MUST BE IN THE SAME ORDER*/
            IF Letters.Cor_Lang = "0" THEN DO:
               ASSIGN DOCDET.Det_Fld8 = (IF DOCDET.Det_Fld8 = "" THEN FUNDS.FundDesc ELSE DOCDET.Det_Fld8 + LC_delm + FUNDS.FundDesc).
            END.
            ELSE DO:
               ASSIGN DOCDET.Det_Fld8 = (IF DOCDET.Det_Fld8 = "" THEN (IF FUNDS.offFundCode = "" THEN "A" ELSE offFundCode) ELSE DOCDET.Det_Fld8 + LC_delm +  IF FUNDS.offFundCode = "" THEN "A" ELSE offFundCode).
            END.               
        END.
    END.
   
    /* In this IF-Statement if there is a Transition Account Value it will be added */
    /* to the Total Allocation                                                      */
    IF LC_IA-AMNT <> "" THEN DO:
       ASSIGN LD_Transition = (ROUND((DEC(LC_IA-AMNT) / LD_SOPTemp) * 100 , 2))
              LD_AllocTot = LD_AllocTot + LD_Transition . 
    END.
    ASSIGN LD_AllocTot = 100.

    ASSIGN DOCDET.Det_Fld6 = DOCDET.Det_Fld6 + LC_delm + string(LD_AllocTot) + LC_delm + string(LD_Transition) + LC_delm + string(LD_SopTemp)
           li_i = 0.    

    /************************************ Cover *************************************/  
    ASSIGN li_counter = 100.
    FOR EACH PRODTMPL WHERE PRODTMPL.Product = LC_PRDALP
                        AND PRODTMPL.Str_No  = LI_FLTSEQ NO-LOCK BY PRODTMPL.Order:

        FIND FIRST AlpinsCvr WHERE alpinscvr.Pol_SerNo = LETTERS.POL_SERNO
                               AND alpinscvr.PIN = POLCOM.INSPIN
                               AND LOOKUP(PRODTMPL.Cover,ALPINSCVR.CvrOption) > 0 NO-LOCK NO-ERROR.
        /*IF AVAIL AlpinsCvr THEN DO:*/
            FIND COVERAGE WHERE COVERAGE.Cover = PRODTMPL.Cover NO-LOCK NO-ERROR.
            IF AVAIL COVERAGE AND COVERAGE.Cover <> "L-INV" THEN DO:
                ASSIGN li_counter = li_counter + 1.
                 IF LI_X = 0 THEN DO:
      
                    CREATE  alpdocdet.
                    ASSIGN  alpDOCDET.alpDocType     = DOCDET.DocType     
                            alpdocdet.alpPol_Serno   = DOCDET.Pol_SerNo   
                            alpDOCDET.alpSub_SerNo   = DOCDET.Sub_SerNo   
                            alpdocdet.alpDet_Section = "B" 
                            alpdocdet.alpDet_seq     = li_counter
                            alpdocdet.alpdet_fld1    = string(LI_I) + LC_delm  
                            alpdocdet.alpdet_fld5    = COVERAGE.Eng_Desc   
                            alpdocdet.alpdet_fld4    = "B"
                            alpdocdet.alpDet_Fld6    = (if entry(1,Det_Fld2,"^") = "USD" THEN "$" ELSE "") + (IF AVAIL ALPINSCVR THEN STRING(alpinscvr.SI_Amt,">>>,>>>,>>9")  ELSE "0") + (if entry(1,Det_Fld2,"^") = "USD" THEN "" ELSE entry(4,Det_Fld2,"^"))                        
                            LI_X = LI_X + 1
                            li_i = li_i + 1.
                 END.
                 ELSE DO:
                    ASSIGN  alpdocdet.alpdet_fld7 = COVERAGE.Eng_Desc
                            alpdocdet.alpDet_Fld8 = (if entry(1,Det_Fld2,"^") = "USD" THEN "$" ELSE "") + (IF AVAIL ALPINSCVR THEN STRING(alpinscvr.SI_Amt,">>>,>>>,>>9") ELSE "0") + (if entry(1,Det_Fld2,"^") = "USD" THEN "" ELSE entry(4,Det_Fld2,"^"))                        
                            LI_X = 0.                   
                    RELEASE alpdocdet.
                 END.
                
            /*END. */     
            END. 
    END.  
    IF LI_X > 0 THEN RELEASE alpdocdet.
    IF POLCOM.EndInception <> ? THEN DO:
        ASSIGN ld_AnvDate      =  POLCOM.EndInception 
               ld_prvAnv       = ld_AnvDate.
        RUN lib\SubMth.p (INPUT-OUTPUT ld_prvAnv, 12).

        ASSIGN DOCDET.Det_Fld1 = DOCDET.Det_Fld1 + LC_delm + string(ld_prvAnv,"99/99/9999").

       /* ASSIGN ld_AnvDate      = IF Ld_TrnDate <> ?  THEN Ld_TrnDate ELSE POLCOM.EndInception. /*Ld_date for req 9089*/*/

        /*RUN insur\prod\alp\transactions\SOPUnits.p(BUFFER polcom,INPUT LD_prvAnv, INPUT LD_AnvDate, INPUT LC_Type). */
         RUN insur\prod\alp\transactions\SOPUnits.p(BUFFER polcom,INPUT LD_prvAnv, INPUT LD_AnvDate, INPUT LC_Type, INPUT LI_SerialNo). /*FOR req 9089*/
    END.
      
    /**/
    RELEASE DOCDET.
    /***********************************end ******************************************/
 
RETURN "".
