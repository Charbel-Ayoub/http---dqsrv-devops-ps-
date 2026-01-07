/*------------------------------------------------------------------------
 still testing - terry
------------------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"

{INCL\DQ-LOOKUP.I}

DEF       PARAMETER BUFFER LETTERS FOR LETTERS.
DEF INPUT PARAMETER        PC_Type     AS char          NO-UNDO.

DEF VAR LC_DELEM                       AS CHAR          NO-UNDO.                           
DEF VAR LC_Delm                        AS CHAR init "^" NO-UNDO. 

/* Local Variable Definitions ---                                       */

DEF VAR LC_curd          AS CHAR    NO-UNDO. 
DEF VAR LC_curfull       AS CHAR    NO-UNDO.
DEF VAR LC_LtrTyp        AS CHAR    NO-UNDO.
DEF VAR LC_LtrRef        AS CHAR    NO-UNDO.
DEF VAR LC_REFCODE       AS CHAR    NO-UNDO.
DEF VAR LC_SERNO         AS CHAR    NO-UNDO.
DEF VAR LC_NAME          AS CHAR    NO-UNDO.
DEF VAR LC_ADR1          AS CHAR    NO-UNDO.
DEF VAR LC_ADR2          AS CHAR    NO-UNDO.
DEF VAR LC_ADR3          AS CHAR    NO-UNDO.
DEF VAR LC_fiscal        AS CHAR    NO-UNDO.
DEF VAR LC_refr          AS CHAR    NO-UNDO.
DEF VAR LI_refr          AS INT     NO-UNDO.
DEF VAR LC_CONAME        AS CHAR    NO-UNDO.
DEF VAR LC_TYPE          AS CHAR    NO-UNDO.
DEF VAR LC_PRD_NAME      AS CHAR    NO-UNDO.

/***************************************/

    LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.

    ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_TYPE,"/"))
           LC_LtrRef = substring(PC_TYPE, length(ENTRY(1,PC_TYPE,"/")) + 2).

    FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp 
                         and Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
    IF NOT AVAILABLE LETTERS THEN RETURN "LETTER NOT FOUND:" + PC_TYPE.

    ASSIGN LC_REFCODE = DQ-LOOKUP("PC_REFCODE",LETTERS.DETAILS,"",LC_DELEM)
           LC_SERNO   = DQ-LOOKUP("PC_SERNO"  ,LETTERS.DETAILS,"",LC_DELEM)
           LC_Type    = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 
    
    /*FOR EACH docdet WHERE DOCDET.DocType  = LC_Type:
        DELETE docdet.
    END.*/

    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "1- Letter not found".

    FIND SUBFYL WHERE SUBFYL.Product   = POLCOM.PRODUCT 
                  AND SUBFYL.Policy_No = POLCOM.POLICY_NO
                  AND SUBFYL.Endors_No = INT(LC_REFCODE)
                  AND SUBFYL.Sub_Type  = "1" NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SUBFYL THEN RETURN "3- Letter not found".

    /*FIND UNPAID WHERE UNPAID.ReferCode = LC_REFCODE 
                  AND UNPAID.SerialNo  = INT(LC_SERNO) NO-LOCK  NO-ERROR.
    IF NOT AVAILABLE UNPAID THEN RETURN "2- Letter not found".

    FIND SUBFYL WHERE SUBFYL.Sub_SerNo  = UNPAID.SerialNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SUBFYL THEN RETURN "3- Letter not found".
 
    FIND alpsubs WHERE alpsubs.refercode  = unpaid.refercode
                   AND alpsubs.serialno   = unpaid.serialno    NO-LOCK NO-ERROR. 
    IF NOT AVAILABLE ALPSUBS THEN RETURN "4- Letter not found".

    FIND CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "5- Letter not found".*/
    
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_NAME = "".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, letters.cor_lang , NO,OUTPUT LC_NAME). /**/
 
    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN ASSIGN LC_PRD_NAME = "".
    ELSE DO:
        ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN PRODUCT.Arab_Desc ELSE PRODUCT.Prod_Desc).
    END.

    /*
    FIND ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN
                   AND ADDRESS.ADR_SEQ = PERSONS.Col_Adr
                 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ADDRESS THEN ASSIGN LC_ADR1 = ""
                                         LC_ADR2 = ""
                                         LC_ADR3 = "".
    ELSE ASSIGN LC_ADR1 = ADDRESS.Adr_Line1  
                LC_ADR2 = ADDRESS.Adr_Line2
                LC_ADR3 = ADDRESS.Adr_Line3.
    */

    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).

    ASSIGN LC_curfull = IF letters.cor_lang = "2" THEN ENTRY(1,LC_CurD) ELSE ENTRY(2,LC_CurD) 
           LC_CONAME  = "SNA".
    
    /**** Create DocDet ****/
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = LC_Type
           DOCDET.Pol_SerNo   = Letters.POL_SERNO
           DOCDET.Sub_SerNo   = SUBFYL.Sub_SerNo
           DOCDET.Det_Section = Pc_type                  
           DOCDET.Det_Seq     = 0                         
           DOCDET.Det_Fld1    = POLCOM.Product + lc_delm + SUBSTR(STRING(POLCOM.Und_Yr,"9999"),3,2) + lc_delm + STRING(POLCOM.Policy_No) 
           DOCDET.Det_Fld2    = STRING(SUBFYL.Endors_No)
           DOCDET.Det_Fld3    = STRING(POLCOM.EndInception,"99/99/9999")
           DOCDET.Det_Fld4    = LC_NAME + "^" + STRING(letters.ltrdate,"99/99/9999")
           DOCDET.Det_Fld5    = STRING(POLCOM.PIN)
           DOCDET.Det_Fld6    = LC_PRD_NAME. 
    RELEASE DOCDET.

RETURN "".
