/*----------------------------------------------------------------
/*** Surrender letter***/
Jocelyne 
-----------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"

{INCL\DQ-LOOKUP.I}

DEF       PARAMETER BUFFER LETTERS FOR LETTERS.
DEF INPUT PARAMETER        PC_Type     AS char          NO-UNDO.

DEF VAR LC_DELEM                       AS CHAR          NO-UNDO.                           
DEF VAR LC_Delm                        AS CHAR init "^" NO-UNDO. 

/* Local Variable Definitions ---                                 */

DEF VAR LC_curd          AS CHAR    NO-UNDO. 
DEF VAR LC_curfull       AS CHAR    NO-UNDO.
DEF VAR LC_curshort      AS CHAR    NO-UNDO.
DEF VAR LC_LtrTyp        AS CHAR    NO-UNDO.
DEF VAR LC_LtrRef        AS CHAR    NO-UNDO.
DEF VAR LC_REFCODE       AS CHAR    NO-UNDO.
DEF VAR LC_SERNO         AS CHAR    NO-UNDO.
DEF VAR LC_NAME          AS CHAR    NO-UNDO.
DEF VAR LC_refr          AS CHAR    NO-UNDO.
DEF VAR LC_TYPE          AS CHAR    NO-UNDO.
DEF VAR LC_PRD_NAME      AS CHAR    NO-UNDO.
DEF VAR LC_AGTPRD        AS CHAR    NO-UNDO.
DEF VAR LC_contract      AS CHAR    NO-UNDO.
DEF VAR LC_SOPamt        AS CHAR    NO-UNDO.
DEF VAR LC_APSamt        AS CHAR    NO-UNDO.
DEF VAR LC_APSint        AS CHAR    NO-UNDO.
DEF VAR LC_Loanamt       AS CHAR    NO-UNDO.
DEF VAR LC_Loanint       AS CHAR    NO-UNDO.
DEF VAR LD_Surrdate      AS DATE    NO-UNDO.
DEF VAR LC_stamp         AS CHAR    NO-UNDO.
DEF VAR LC_cashvalue     AS CHAR    NO-UNDO.
DEF VAR LC_adr1          AS CHAR    NO-UNDO.
DEF VAR LC_adr2          AS CHAR    NO-UNDO.
DEF VAR LC_adr3          AS CHAR    NO-UNDO.
DEF VAR LC_POBOX         AS CHAR    NO-UNDO.
DEF VAR LC_coAdr         AS CHAR    NO-UNDO.
DEF VAR LC_IRREV         AS CHAR    NO-UNDO.
DEF VAR LC_Irrevocable   AS CHAR     NO-UNDO.
/***************************************/

    LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.

    ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_TYPE,"/"))
           LC_LtrRef = substring(PC_TYPE, length(ENTRY(1,PC_TYPE,"/")) + 2).

    FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp
                         and Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
    IF NOT AVAILABLE LETTERS THEN RETURN "LETTER NOT FOUND:" + PC_TYPE.

    ASSIGN LC_Type = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 
    
    FOR EACH docdet WHERE DOCDET.DocType  = LC_Type:
        DELETE docdet.
    END.

    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "1- Policy Record not avail!".

    FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF AVAIL SMAALP AND SMAALP.benfcvbl THEN DO:
        ASSIGN LC_IRREV       = "YES"
               LC_Irrevocable = DQ-LOOKUP("BenfIrv",SMAALP.Amnd_Data,"","=|"). /*SH*/
    END.

    FIND CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "3- Currency Not found!".
    
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_NAME = "-".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, letters.cor_lang , NO,OUTPUT LC_NAME). /**/
    
    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN ASSIGN LC_PRD_NAME = "-".
    ELSE DO:
        ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN PRODUCT.Arab_Desc ELSE PRODUCT.Prod_Desc).
    END.

    ASSIGN LC_AGTPRD = (POLCOM.PRODUCT + "-" + TRIM(POLCOM.Agt_Code)).
    FIND CODES WHERE CODES.TBL_NAME = "_ALPBAS-NAME"
                 AND CODES.CODE     = LC_AGTPRD
               NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
        ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN CODES.Arb_Full ELSE CODES.Eng_Full).
    END.
    
    FIND ADDRESS WHERE ADDRESS.PIN     = POLCOM.PIN /*PERSONS.PIN*/
                   AND ADDRESS.ADR_SEQ = POLCOM.Adr_Seq /*PERSONS.Col_Adr */
                 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ADDRESS THEN ASSIGN LC_ADR1  = "-"
                                         LC_ADR2  = "-"
                                         LC_ADR3  = "-"
                                         LC_CoAdr = ""
                                         LC_POBOX = "".
    ELSE ASSIGN LC_ADR1   = ADDRESS.Adr_Line1  
                LC_ADR2   = ADDRESS.Adr_Line2
                LC_ADR3   = ADDRESS.Adr_Line3
                LC_CoAdr  = (IF ADDRESS.Adr_Type = "B" THEN ADDRESS.CoName ELSE "")
                LC_POBOX  = (IF ADDRESS.Adr_Pobox <> "" THEN "P.O.Box:" + ADDRESS.Adr_Pobox ELSE ADDRESS.Adr_Pobox).

        

    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).

    ASSIGN LC_curfull   = (IF letters.cor_lang = "2" THEN ENTRY(1,LC_CurD) ELSE ENTRY(2,LC_CurD))
           LC_curshort  = (IF letters.cor_lang = "2" THEN ENTRY(2,LC_CurD) ELSE "-") 
           lc_contract  = TRIM(string(polcom.policy_no,">>>>>>>9")) + "/" + trim(STRING(polcom.und_yr,"9999")) + "/" + letters.product
           LD_Surrdate  = DATE(DQ-LOOKUP("Surrender_Date",LETTERS.DETAILS,"",LC_DELEM))
           LC_cashvalue = STRING(DEC(DQ-LOOKUP("Cash_Value",LETTERS.DETAILS,"0",LC_DELEM)),"->>>>>>>>9.99")
           LC_SOPamt    = STRING(DEC(DQ-LOOKUP("SOP",LETTERS.DETAILS,"0",LC_DELEM)),"->>>>>>>>9.99")
           LC_APSamt    = STRING(DEC(DQ-LOOKUP("APS_amt",LETTERS.DETAILS,"0",LC_DELEM)), "->>>>>>>>9.99")
           LC_APSInt    = STRING(DEC(DQ-LOOKUP("APS_int",LETTERS.DETAILS,"0",LC_DELEM)), "->>>>>>>>9.99") 
           LC_Loanamt   = STRING(DEC(DQ-LOOKUP("Loan_amt",LETTERS.DETAILS,"0",LC_DELEM)),"->>>>>>>>9.99")
           LC_LoanInt   = STRING(DEC(DQ-LOOKUP("Loan_int",LETTERS.DETAILS,"0",LC_DELEM)),"->>>>>>>>9.99")
           LC_stamp     = STRING(DEC(DQ-LOOKUP("STAMP",LETTERS.DETAILS,"0",LC_DELEM)),   "->>>>>>>>9.99").

/**** Create DocDet ****/
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = LC_Type
           DOCDET.Pol_SerNo   = Letters.POL_SERNO
           DOCDET.Sub_SerNo   = 0
           DOCDET.Det_Section = Pc_type                  
           DOCDET.Det_Seq     = 0                         
           DOCDET.Det_Fld1    = LC_contract + LC_delm + LC_name + LC_delm +
                                string(letters.ltrdate,"99/99/9999")
           DOCDET.Det_Fld2    = LC_CURFULL + LC_delm + LC_curshort + LC_Delm + LC_prd_name
           DOCDET.Det_Fld3    = string(Polcom.inception,"99/99/9999") + LC_delm + 
                                string(Polcom.expiry,"99/99/9999")    + LC_delm + 
                                (IF lD_surrdate <> ? THEN string(LD_Surrdate,"99/99/9999") ELSE "-")
           DOCDET.Det_Fld4    = (IF DEC(LC_SOPamt) <> 0 THEN string(abs(DEC(LC_SOPamt))) ELSE "-") + LC_delm +
                                (IF DEC(LC_APSamt) <> 0 THEN string(abs(DEC(LC_APSamt))) ELSE "-") + LC_delm + 
                                (IF DEC(LC_APSint) <> 0 THEN LC_APSint ELSE "-") + LC_delm + 
                                (IF DEC(lc_stamp) <> 0  THEN lc_stamp  ELSE "-") + lc_delm + 
                                (IF DEC(lc_cashvalue) <> 0  THEN string(abs(DEC(LC_cashvalue))) ELSE "-") + LC_delm +
                                (IF DEC(LC_Loanamt) <> 0  THEN string(abs(DEC(LC_Loanamt))) ELSE "-") + LC_delm + 
                                (IF DEC(LC_Loanint) <> 0  THEN LC_Loanint ELSE "-") 
           DOCDET.Det_Fld5    = LC_adr1 + LC_delm + LC_adr2 + LC_delm + LC_adr3 + LC_delm + LC_coAdr + LC_delm + LC_POBOX
           DOCDET.Det_Fld8    = LC_delm + LC_IRREV + LC_Delm + LC_Irrevocable.

    RELEASE DOCDET.
RETURN "".
