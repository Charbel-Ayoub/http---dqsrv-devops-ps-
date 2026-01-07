/*------------------------------------------------------------------------
         File: Insur\Letters\Rep-MD.P
  Description: Printing FIRST WARNING Letters
  reina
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
DEF VAR LC_POBOX         AS CHAR    NO-UNDO.
DEF VAR LC_fiscal        AS CHAR    NO-UNDO.
DEF VAR LC_refr          AS CHAR    NO-UNDO.
DEF VAR LI_refr          AS INT     NO-UNDO.
DEF VAR LC_CONAME        AS CHAR    NO-UNDO.
DEF VAR LC_TYPE          AS CHAR    NO-UNDO.
DEF VAR LC_PRD_NAME      AS CHAR    NO-UNDO.
DEF VAR LC_AGTPRD        AS CHAR    NO-UNDO.
DEF VAR LC_CoAdr         AS CHAR    NO-UNDO.
DEF VAR LC_IRREV         AS CHAR    NO-UNDO.
DEF VAR LC_Irrevocable   AS CHAR    NO-UNDO.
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
    
    FOR EACH Docdet WHERE DOCDET.DocType  = LC_Type:
        DELETE Docdet.
    END.

    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "1- Letter not found".
    
    FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF AVAIL SMAALP AND SMAALP.benfcvbl THEN DO:
        ASSIGN LC_IRREV       = "YES"
               LC_Irrevocable = DQ-LOOKUP("BenfIrv",SMAALP.Amnd_Data,"","=|"). /*SH*/
    END.

    FIND UNPAID WHERE UNPAID.ReferCode = LC_REFCODE 
                  AND UNPAID.SerialNo  = INT(LC_SERNO) NO-LOCK  NO-ERROR.
    IF NOT AVAILABLE UNPAID THEN RETURN "2- Letter not found".

    FIND SUBFYL WHERE SUBFYL.Sub_SerNo  = UNPAID.SerialNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SUBFYL THEN RETURN "3- Letter not found".

    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAIL Product THEN  RETURN "4- Letter not found".

    IF Product.AlProduct THEN DO:
        FIND alpsubs WHERE alpsubs.refercode  = unpaid.refercode
                       AND alpsubs.serialno   = unpaid.serialno    NO-LOCK NO-ERROR. 
        IF NOT AVAILABLE ALPSUBS THEN RETURN "5- Letter not found".  
    END.

    FIND CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "6- Letter not found".
    
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_NAME = "".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, "0" , NO,OUTPUT LC_NAME). /*letters.cor_lang*/
 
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

    FIND ADDRESS WHERE ADDRESS.PIN     = POLCOM.PIN /*PERSONS.PIN*/          
                   AND ADDRESS.ADR_SEQ = POLCOM.Adr_Seq /*PERSONS.Col_Adr */ 
                 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ADDRESS THEN ASSIGN LC_ADR1  = ""
                                         LC_ADR2  = ""
                                         LC_ADR3  = ""
                                         LC_CoAdr = ""
                                         LC_POBOX = "".
    ELSE ASSIGN LC_ADR1   = ADDRESS.Adr_Line1  
                LC_ADR2   = ADDRESS.Adr_Line2
                LC_ADR3   = ADDRESS.Adr_Line3
                LC_CoAdr  = (IF ADDRESS.Adr_Type = "B" THEN ADDRESS.CoName ELSE "")
                LC_POBOX  = (IF ADDRESS.Adr_Pobox <> "" THEN "P.O.Box:" + ADDRESS.Adr_Pobox ELSE ADDRESS.Adr_Pobox).
 
    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).

    ASSIGN LC_curfull = IF letters.cor_lang = "2" THEN ENTRY(1,LC_CurD) ELSE ENTRY(2,LC_CurD) 
           LC_CONAME  = GC_CoName.

/**** Create DocDet ****/
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = LC_Type
           DOCDET.Pol_SerNo   = Letters.POL_SERNO
           DOCDET.Sub_SerNo   = SUBFYL.Sub_SerNo
           DOCDET.Det_Section = Pc_type + "/" + POLCOM.Agt_Code                   
           DOCDET.Det_Seq     = 0                         
           DOCDET.Det_Fld1    = Letters.Product + lc_delm + STRING(POLCOM.Policy_No) + LC_DELM + LC_NAME
           DOCDET.Det_Fld2    = LC_CURFULL + lc_delm +  STRING(SUBFYL.FC_Total) + LC_DELM + STRING(SUBFYL.Endors_No)
           /*DOCDET.Det_Fld3    = LC_ADR1 + LC_DELM + LC_ADR2 + LC_DELM + LC_ADR3 + LC_DELM + LC_CoAdr + LC_DELM + LC_POBOX*/                                       
           DOCDET.Det_Fld4    = (IF Product.ALProduct THEN STRING(ALPSUBS.Inception,"99/99/9999") + LC_Delm + "ALP" ELSE STRING(Unpaid.DueDate,"99/99/9999") + LC_Delm + "")                                                             
           DOCDET.Det_Fld5    = LC_CONAME + "^" + STRING(letters.ltrdate,"99/99/9999")
           DOCDET.Det_Fld6    = LC_PRD_NAME
           DOCDET.Det_Fld7    = LC_ADR1 + LC_DELM + LC_ADR2 + LC_DELM + LC_ADR3 + LC_DELM + LC_CoAdr + LC_DELM + LC_POBOX 
           DOCDET.Det_Fld8    = LC_delm + LC_IRREV + LC_Delm + LC_Irrevocable. 

    RELEASE DOCDET.

RETURN "".
