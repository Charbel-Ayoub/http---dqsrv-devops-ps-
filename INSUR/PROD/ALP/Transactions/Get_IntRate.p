/*------------------------------------------------------------------------
    File: Insur\prod\Alp\Transactions\Get_IntRate.P
    Description: Get corresponding Rate
    By: Rima Semaan
    Date: 03/10/2006  
------------------------------------------------------------------------*/

DEFINE INPUT PARAMETER   Pyear      AS INT NO-UNDO.
DEFINE PARAMETER BUFFER  b-polcom   FOR polcom .
DEFINE OUTPUT PARAMETER  Ld_int     AS DEC NO-UNDO.
DEFINE VARIABLE          LD_ZTECH   AS DEC NO-UNDO. 
DEFINE VARIABLE          LC_work    AS CHAR NO-UNDO. 


    run insur\prod\alpgetstr.p(b-polcom.product,b-polcom.Str_No,"TchRate", b-polcom.cur_code,OUTPUT LC_work).
    IF RETURN-VALUE <> "" THEN lc_work = "0". 
    ASSIGN LD_ZTECH = dec(lc_work).
    

    RUN INSUR\PROD\ALPGETSTR.P (b-polcom.PRODUCT,b-polcom.STR_NO,"LoanFundCode",b-polcom.CUR_CODE,output LC_work).
    IF RETURN-VALUE <> "" OR LC_work = "" THEN DO:
       MESSAGE "Fund Code for Loan Transactions Not Declared !".
       RETURN "Error".
    END.    
    FIND funds WHERE funds.fundcode = LC_work NO-LOCK NO-ERROR.
    IF AVAIL funds THEN DO:
        IF FUNDS.LOANACCOUNT THEN DO:
            FIND FIRST FUNDINTR WHERE FUNDINTR.FundCode = funds.FUNDCODE
                                 AND  FUNDINTR.RateYear <= STRING(Pyear,"9999")
                                 NO-LOCK NO-PREFETCH NO-ERROR.
            IF AVAILABLE FUNDINTR THEN ASSIGN ld_int = (IF FUNDINTR.Adjusted THEN FUNDINTR.FinalRate ELSE FUNDINTR.PreAnnRate).
                                  ELSE ASSIGN ld_int = LD_ZTECH.
        

        END.
        ELSE DO:
            FIND FIRST FUNDINTR WHERE FUNDINTR.FundCode = funds.FUNDCODE
                                 AND  FUNDINTR.RateYear = STRING(Pyear,"9999")
                                 AND  FUNDINTR.Adjusted
                                 NO-LOCK NO-PREFETCH NO-ERROR.
            IF AVAILABLE FUNDINTR THEN ASSIGN ld_int = MAX(FUNDINTR.FinalRate,LD_ZTECH ).
                                  ELSE ASSIGN ld_int = LD_ZTECH.
        END.
   END.
RETURN "".
