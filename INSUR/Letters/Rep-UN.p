/*------------------------------------------------------------------------
         File: Insur\Letters\Rep-PA.P
  Description: Preparing to print Loan Automatic Requested/not requested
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
DEF VAR LC_fiscal        AS CHAR    NO-UNDO.
DEF VAR LC_refr          AS CHAR    NO-UNDO.
DEF VAR LI_refr          AS INT     NO-UNDO.
DEF VAR LC_CONAME        AS CHAR    NO-UNDO.
DEF VAR LC_TYPE          AS CHAR    NO-UNDO.
DEF VAR LD_INCDATE1      AS DATE    NO-UNDO.
DEF VAR LD_INCDATE2      AS DATE    NO-UNDO.
DEF VAR LC_PRD_NAME      AS CHAR    NO-UNDO.
DEF VAR LD_TOAMOUNT     AS DEC      NO-UNDO.
DEF VAR LD_FEES         AS DEC      NO-UNDO.
DEF VAR LC_DETAILS      AS CHAR     NO-UNDO.
DEF VAR ld_ChargePct    AS DEC      NO-UNDO.
DEF VAR LC_WORK         AS CHAR     NO-UNDO.
DEF VAR LI              AS INT      NO-UNDO.
DEF VAR LJ              AS INT      NO-UNDO.
DEF VAR LC_LIST         AS CHAR     NO-UNDO.
DEF VAR LC_ULPDETAIL    AS CHAR     NO-UNDO.
DEF VAR LC_seq          AS CHAR    NO-UNDO.
DEF VAR LC_DName         AS CHAR    NO-UNDO.
DEF VAR LC_UnivYear     AS CHAR    NO-UNDO.
DEF VAR LC_ENDRNO       AS CHAR     NO-UNDO.
DEF VAR li_j            AS INT      NO-UNDO.
DEF VAR LD_TOT          AS DEC      NO-UNDO.
DEF VAR LC_CURSHORT     AS CHAR     NO-UNDO.
DEF VAR LC_IRREV         AS CHAR    NO-UNDO.
DEF VAR LC_Irrevocable  AS CHAR     NO-UNDO.

    ASSIGN LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.

    ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_TYPE,"/"))
           LC_LtrRef = TRIM(ENTRY(2,PC_TYPE,"/")) + "/" + TRIM(ENTRY(3,PC_TYPE,"/"))
           PC_TYPE   = TRIM(ENTRY(1,PC_TYPE,"/")) + "/" + TRIM(ENTRY(2,PC_TYPE,"/")) + "/" +
                       TRIM(STRING(INT(ENTRY(3,PC_TYPE,"/")))).

    FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp
                         AND Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
    IF NOT AVAILABLE LETTERS THEN RETURN "LETTER NOT FOUND:" + PC_TYPE.

    ASSIGN LC_ULPDETAIL = DQ-LOOKUP("PC_ULPDETAIL"  ,LETTERS.DETAILS,"",LC_DELEM)
           LC_seq       = DQ-LOOKUP("dpndnt_seq",LETTERS.DETAILS,"",LC_DELEM) 
           LC_DName      = DQ-LOOKUP("dpndnt_Name",LETTERS.DETAILS,"",LC_DELEM) 
           LC_UnivYear  = DQ-LOOKUP("dpndnt_UnivYear",LETTERS.DETAILS,"",LC_DELEM)
           LC_Type    = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 

    FOR EACH docdet WHERE DOCDET.DocType BEGINS LC_Type:
        DELETE docdet.
    END.

    ASSIGN LC_LIST = ENTRY(1,LC_ULPDETAIL,"!").

    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "1- Letter not found".

    FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF AVAIL SMAALP AND SMAALP.benfcvbl THEN DO:
        ASSIGN LC_IRREV       = "YES"
               LC_Irrevocable = DQ-LOOKUP("BenfIrv",SMAALP.Amnd_Data,"","=|"). /*SH*/
    END.

    FIND CURRENCY WHERE CURRENCY.Cur_Code =  POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "5- Letter not found".
    
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_NAME = "".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, letters.cor_lang , NO,OUTPUT LC_NAME). /**/
 
    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN ASSIGN LC_PRD_NAME = "".
    ELSE DO:
        ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN PRODUCT.Arab_Desc ELSE PRODUCT.Prod_Desc).
    END.

    FIND ADDRESS WHERE ADDRESS.PIN     = POLCOM.PIN /*PERSONS.PIN*/          
                   AND ADDRESS.ADR_SEQ = POLCOM.Adr_Seq /*PERSONS.Col_Adr */ 
                   NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ADDRESS THEN ASSIGN LC_ADR1 = ""
                                         LC_ADR2 = ""
                                         LC_ADR3 = "".
    ELSE ASSIGN LC_ADR1 = ADDRESS.Adr_Line1  
                LC_ADR2 = ADDRESS.Adr_Line2
                LC_ADR3 = ADDRESS.Adr_Line3.
    
    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).

    ASSIGN LC_curfull  = (IF letters.cor_lang = "2" THEN ENTRY(1,LC_CurD) ELSE ENTRY(2,LC_CurD))
           LC_CURSHORT = ENTRY(2,LC_CurD)
           LC_CONAME   = GC_CoName.


ASSIGN  LC_DETAILS = ""
        li_j = 0
        LD_INCDATE1 = ?
        LD_INCDATE2 = ?.

/********************************* august 16 2005 *****************************************/
IF LC_UnivYear <> "" THEN DO:
    CASE LC_UnivYear:
        WHEN "1" THEN 
            ASSIGN LC_UnivYear = "ÇáÃæáì".
        WHEN "2" THEN 
            ASSIGN LC_UnivYear = "ÇáËÇäíÉ".
        WHEN "3" THEN 
            ASSIGN LC_UnivYear = "ÇáËÇáËÉ".
        WHEN "4" THEN 
            ASSIGN LC_UnivYear = "ÇáÑÇÈÚÉ".
        WHEN "5" THEN 
            ASSIGN LC_UnivYear = "ÇáÎÇãÓÉ".
        WHEN "6" THEN 
            ASSIGN LC_UnivYear = "ÇáÓÇÏÓÉ".
        WHEN "7" THEN 
            ASSIGN LC_UnivYear = "ÇáÓÇÈÚÉ".
        WHEN "8" THEN 
            ASSIGN LC_UnivYear = "ÇáËÇãäÉ".
        WHEN "9" THEN 
            ASSIGN LC_UnivYear = "ÇáÊÇÓÚÉ".            
    END CASE.
END.
/*****************************************************************************************/

DO LI = 1 TO NUM-ENTRIES(LC_ULPDETAIL,"!"):
    ASSIGN LC_LIST = ENTRY(LI,LC_ULPDETAIL,"!").
    
    FIND ULPTRANS WHERE ULPTRANS.Trn_Type   = ENTRY(1,LC_LIST,"^")
                    AND ULPTRANS.Trn_Fiscal = ENTRY(2,LC_LIST,"^")
                    AND ULPTRANS.Trn_refer  = INT(ENTRY(3,LC_LIST,"^")) 
                    NO-LOCK NO-ERROR.
    
    IF AVAILABLE ULPTRANS THEN DO:
        ASSIGN LC_REFCODE = ULPTRANS.ReferCode
               LC_SERNO   = STRING(ULPTRANS.SerialNo)
               LC_ENDRNO  = "0".
        FIND UNPAID WHERE UNPAID.REFERCODE = LC_REFCODE 
                      AND UNPAID.SERIALNO  = INT(LC_SERNO) 
                      NO-LOCK NO-ERROR.
        IF AVAILABLE UNPAID THEN LC_ENDRNO = STRING(UNPAID.ReferNo).

        ASSIGN LD_FEES     = abs(ULPTRANS.Trn_Fees)
               LD_TOAMOUNT = abs(ULPTRANS.Trn_Amount) - LD_FEES
               LD_TOT      = LD_TOAMOUNT + LD_FEES.
        
        ASSIGN LC_DETAILS = LC_ENDRNO + LC_Delm +  trim(STRING(LD_TOAMOUNT,">>>>>>>>>>>9.99")) + LC_Delm + 
                            trim(STRING(LD_FEES,">>>>>>>>>>>9.99")) + LC_Delm + trim(STRING(LD_TOT,">>>>>>>>>>>9.99")) + LC_Delm +
                            STRING(ULPTRANS.TRN_VDate,"99/99/9999").
        CREATE DOCDET.
        ASSIGN DOCDET.DocType     = LC_Type 
               DOCDET.Pol_SerNo   = Letters.POL_SERNO
               DOCDET.Sub_SerNo   = 0
               DOCDET.Det_Section = Pc_type 
               Li_j               = Li_j + 1
               DOCDET.Det_Seq     = Li_j
               DOCDET.Det_Type    = "new" 
               DOCDET.Det_Fld1    = Letters.Product + lc_delm + STRING(POLCOM.Policy_No) + LC_DELM + STRING(POLCOM.Und_Yr) + LC_DELM + LC_NAME
               DOCDET.Det_Fld2    = LC_CURFULL
               DOCDET.Det_Fld3    = LC_CURSHORT + lc_delm + LC_seq  + lc_delm +
                                    LC_DName + lc_delm + LC_UnivYear
               DOCDET.Det_Fld4    = string(letters.ltrdate,"99/99/9999")
               DOCDET.Det_Fld5    = LC_CONAME 
               DOCDET.Det_Fld7    = LC_PRD_NAME
               DOCDET.Det_Fld8    = LC_DETAILS + LC_delm + LC_IRREV + LC_Delm + LC_Irrevocable.
        RELEASE DOCDET. 
    END.
END.

RETURN "".
