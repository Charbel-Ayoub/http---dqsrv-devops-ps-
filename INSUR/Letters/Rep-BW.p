/*-------------------------------------------+-----------------------------
         File: Insur\Letters\Rep-BW.P
  Description: Preparing to print Partial Surrender From Booster
  Author     : Raffi S. Kouzoudjian
  Date       : 14 November 2006
------------------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"

{INCL\DQ-LOOKUP.I}

/* INPUT PArameters */
DEF       PARAMETER BUFFER LETTERS FOR LETTERS.
DEF INPUT PARAMETER        PC_Type     AS char          NO-UNDO.

DEF VAR LC_DELEM                       AS CHAR          NO-UNDO.                           
DEF VAR LC_Delm                        AS CHAR init "^" NO-UNDO. 

/* Local Variable Definitions ---*/

DEF VAR LC_curd          AS CHAR     NO-UNDO. 
DEF VAR LC_curfull       AS CHAR     NO-UNDO.
DEF VAR LC_LtrTyp        AS CHAR     NO-UNDO.
DEF VAR LC_LtrRef        AS CHAR     NO-UNDO.
DEF VAR LC_REFCODE       AS CHAR     NO-UNDO.
DEF VAR LC_SERNO         AS CHAR     NO-UNDO.
DEF VAR LC_NAME          AS CHAR     NO-UNDO.
DEF VAR LC_CONAME        AS CHAR     NO-UNDO.
DEF VAR LC_TYPE          AS CHAR     NO-UNDO.
DEF VAR LC_PRD_NAME      AS CHAR     NO-UNDO.
DEF VAR LD_TOAMOUNT      AS DEC      NO-UNDO.
DEF VAR LC_LIST          AS CHAR     NO-UNDO.
DEF VAR LC_ULPDETAIL     AS CHAR     NO-UNDO.
DEF VAR LC_ENDRNO        AS CHAR     NO-UNDO.
DEF VAR LC_AGTPRD        AS CHAR     NO-UNDO.
DEF VAR li               AS INT      NO-UNDO.

    ASSIGN LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}
           LC_LtrTyp = TRIM(ENTRY(1,PC_TYPE,"/"))
           LC_LtrRef = TRIM(ENTRY(2,PC_TYPE,"/")) + "/" + TRIM(ENTRY(3,PC_TYPE,"/"))
           PC_TYPE   = TRIM(ENTRY(1,PC_TYPE,"/")) + "/" + TRIM(ENTRY(2,PC_TYPE,"/")) + "/" +
                       TRIM(STRING(INT(ENTRY(3,PC_TYPE,"/")))).

    FIND FIRST LETTERS WHERE LETTERS.Ltrtype = LC_LtrTyp
                         AND LETTERS.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
    IF NOT AVAILABLE LETTERS THEN RETURN "LETTER NOT FOUND:" + PC_TYPE.

    ASSIGN LC_ULPDETAIL = DQ-LOOKUP("PC_ULPDETAIL",LETTERS.DETAILS,"",LC_DELEM)
           LC_Type      = {&REPORT-LETTER} + ":" + LETTERS.Ltrtype + "-" + LETTERS.COR_LANG. 
    
    FOR EACH docdet WHERE DOCDET.DocType BEGINS LC_Type:
        DELETE docdet.
    END.
    
    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "1- Letter not found".

    FIND CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "5- Letter not found".
    
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_NAME = "".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, letters.cor_lang , NO,OUTPUT LC_NAME). /**/
 
    ASSIGN LC_AGTPRD = (POLCOM.PRODUCT + "-" + TRIM(POLCOM.Agt_Code)).
    FIND CODES WHERE CODES.TBL_NAME = "_ALPBAS-NAME"
                 AND CODES.CODE     = LC_AGTPRD NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
        ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN CODES.Arb_Full ELSE CODES.Eng_Full).
    END.
    ELSE DO:
        FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODUCT THEN ASSIGN LC_PRD_NAME = "".
        ELSE ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN PRODUCT.Arab_Desc ELSE PRODUCT.Prod_Desc).
    END.

    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).
    ASSIGN LC_curfull  = (IF letters.cor_lang = "2" THEN ENTRY(1,LC_CurD) ELSE ENTRY(2,LC_CurD)).

    DO LI = 1 TO NUM-ENTRIES(LC_ULPDETAIL,"!"):
        ASSIGN LC_LIST = ENTRY(LI,LC_ULPDETAIL,"!").
        
        FIND ULPTRANS WHERE ULPTRANS.Trn_Type   = ENTRY(1,LC_LIST,"^")
                        AND ULPTRANS.Trn_Fiscal = ENTRY(2,LC_LIST,"^")
                        AND ULPTRANS.Trn_refer  = INT(ENTRY(3,LC_LIST,"^")) NO-LOCK NO-ERROR. 
        IF AVAILABLE ULPTRANS THEN DO:
            ASSIGN LC_REFCODE = ULPTRANS.ReferCode
                   LC_SERNO   = STRING(ULPTRANS.SerialNo)
                   LC_ENDRNO  = "0".
    
            FIND UNPAID WHERE UNPAID.REFERCODE = LC_REFCODE 
                          AND UNPAID.SERIALNO  = INT(LC_SERNO) NO-LOCK NO-ERROR.
            IF AVAILABLE UNPAID THEN LC_ENDRNO = STRING(UNPAID.ReferNo).
    
            ASSIGN LD_TOAMOUNT = abs(ULPTRANS.Trn_Amount). 
                                                     
            CREATE DOCDET.
            ASSIGN DOCDET.DocType     = LC_Type 
                   DOCDET.Pol_SerNo   = Letters.POL_SERNO
                   DOCDET.Sub_SerNo   = 0
                   DOCDET.Det_Section = Pc_type 
                   DOCDET.Det_Seq     = 1
                   DOCDET.Det_Fld1    = Letters.Product + lc_delm + STRING(POLCOM.Policy_No) + LC_DELM + STRING(POLCOM.Und_Yr) + LC_DELM + LC_NAME
                   DOCDET.Det_Fld2    = LC_CURFULL + lc_delm 
                   DOCDET.Det_Fld4    = string(letters.ltrdate,"99/99/9999")
                   DOCDET.Det_Fld7    = LC_PRD_NAME
                   DOCDET.Det_Fld8    = LC_ENDRNO + LC_Delm +  trim(STRING(LD_TOAMOUNT,">>>>>>>>>>>9.99")) + LC_Delm +
                                        STRING(ULPTRANS.TRN_VDate,"99/99/9999").
            RELEASE DOCDET. 
        END.
    END.

RETURN "".

