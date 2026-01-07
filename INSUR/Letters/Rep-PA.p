/*------------------------------------------------------------------------
         File: Insur\Letters\Rep-PA.P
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
DEF VAR LC_ENDRNO       AS CHAR     NO-UNDO.
DEF VAR li_j            AS INT      NO-UNDO.
DEF VAR LD_TOT          AS DEC      NO-UNDO.
DEF VAR LC_AGTPRD       AS CHAR     NO-UNDO.
DEF VAR LC_CoAdr        AS CHAR    NO-UNDO.
DEF VAR LC_IRREV        AS CHAR    NO-UNDO.
DEF VAR LC_Irrevocable  AS CHAR    NO-UNDO.
DEF VAR ld_int          AS DEC     NO-UNDO.
    ASSIGN LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.

    ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_TYPE,"/"))
           LC_LtrRef = TRIM(ENTRY(2,PC_TYPE,"/")) + "/" + TRIM(ENTRY(3,PC_TYPE,"/"))
           PC_TYPE   = TRIM(ENTRY(1,PC_TYPE,"/")) + "/" + TRIM(ENTRY(2,PC_TYPE,"/")) + "/" +
                       TRIM(STRING(INT(ENTRY(3,PC_TYPE,"/")))).

    FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp
                         AND Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
    IF NOT AVAILABLE LETTERS THEN RETURN "LETTER NOT FOUND:" + PC_TYPE.

    ASSIGN LC_ULPDETAIL = DQ-LOOKUP("PC_ULPDETAIL"  ,LETTERS.DETAILS,"",LC_DELEM)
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
                LC_POBOX  = (IF ADDRESS.Adr_Pobox <> "" THEN "P.O.BOX: " + ADDRESS.Adr_Pobox ELSE ADDRESS.Adr_Pobox).
   
    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).

    ASSIGN LC_curfull = IF letters.cor_lang = "2" THEN ENTRY(1,LC_CurD) ELSE ENTRY(2,LC_CurD) 
           LC_CONAME  = GC_CoName.

ASSIGN  LC_DETAILS = ""
        li_j = 0
        LD_INCDATE1 = ?
        LD_INCDATE2 = ?.
DO LI = 1 TO NUM-ENTRIES(LC_ULPDETAIL,"!") :
    /*IF li =  NUM-ENTRIES(LC_ULPDETAIL,"!") + 1 THEN ASSIGN LC_LIST = ENTRY((LI - 1),LC_ULPDETAIL,"!").*/
    ASSIGN LC_LIST = ENTRY(LI,LC_ULPDETAIL,"!").
    
    FIND ULPTRANS WHERE ULPTRANS.Trn_Type   = ENTRY(1,LC_LIST,"^")
                    AND ULPTRANS.Trn_Fiscal = ENTRY(2,LC_LIST,"^")
                    AND ULPTRANS.Trn_refer  = INT(ENTRY(3,LC_LIST,"^")) 
                    NO-LOCK NO-ERROR.
    
    IF AVAILABLE ULPTRANS THEN DO:

        DO LJ = 1 TO NUM-ENTRIES(ULPTRANS.TRN_HDR," "):
           ASSIGN LC_WORK = TRIM(ENTRY(LJ,ULPTRANS.TRN_HDR," ")).

           IF LC_WORK BEGINS "#U" THEN DO:
              ASSIGN LC_REFCODE = SUBSTR(LC_WORK,3,4)
                     LC_SERNO   = SUBSTR(LC_WORK,8).
           END.
        END.
        
        ASSIGN LD_FEES     = abs(ULPTRANS.Trn_Fees)
               LD_TOAMOUNT = abs(ULPTRANS.Trn_Amount) - LD_FEES
               LD_TOT      = LD_TOAMOUNT + LD_FEES.
        
        FIND SUBFYL WHERE SUBFYL.Sub_SerNo = integer(LC_SERNO) NO-LOCK NO-ERROR.
        IF AVAILABLE SUBFYL THEN DO:
             ASSIGN LC_ENDRNO = STRING(SUBFYL.Endors_No).
             IF LD_INCDATE1 = ? OR LD_INCDATE1 > SUBFYL.INCEPTION THEN ASSIGN LD_INCDATE1 = SUBFYL.INCEPTION.
             IF LD_INCDATE2 = ? OR LD_INCDATE2 < SUBFYL.EXPIRY    THEN ASSIGN LD_INCDATE2 = SUBFYL.EXPIRY.
        END.
        ELSE ASSIGN LC_ENDRNO = "- Error -".

        ASSIGN LC_DETAILS = LC_ENDRNO + LC_Delm +  trim(STRING(LD_TOAMOUNT,">>>>>>>>>>>9.99")) + LC_Delm + 
                            trim(STRING(LD_FEES,">>>>>>>>>>>9.99")) + LC_Delm + trim(STRING(LD_TOT,">>>>>>>>>>>9.99")) + LC_Delm +
                            STRING(ULPTRANS.TRN_VDate,"99/99/9999").

         /*RUN FIND_INT_RATE (STRING(year(ULPTRANS.TRN_VDate),"9999")).**/
        ASSIGN ld_int = DEC(DQ-LOOKUP("Int_Rate",ULPTRANS.Surr_out_Acc,"0","=|")).
        CREATE DOCDET.
        ASSIGN DOCDET.DocType     = LC_Type 
               DOCDET.Pol_SerNo   = Letters.POL_SERNO
               DOCDET.Sub_SerNo   = 0
               DOCDET.Det_Section = Pc_type + "/" + POLCOM.Agt_Code   
               li_J               = li_J + 1
               DOCDET.Det_Seq     = li_J
               DOCDET.Det_Type    = "new" 
               DOCDET.Det_Fld1    = Letters.Product + lc_delm + STRING(POLCOM.Policy_No) + LC_DELM + STRING(POLCOM.Und_Yr) + LC_DELM + LC_NAME
               DOCDET.Det_Fld2    = LC_CURFULL + "^" + STRING(ld_int) + "^" + STRING(year(ULPTRANS.TRN_VDate),"9999") /*ask rein about date*/
               DOCDET.Det_Fld3    = LC_PRD_NAME                               
               DOCDET.Det_Fld5    = LC_CONAME 
               DOCDET.Det_Fld7    = /*LC_PRD_NAME*/ LC_ADR1 + LC_DELM + LC_ADR2 + LC_DELM + LC_ADR3 + LC_DELM + "-" + LC_DELM + LC_POBOX 
               DOCDET.Det_Fld8    = LC_DETAILS.
        RELEASE DOCDET. 
    END.
END.
/**** Create DocDet ****/
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = LC_Type 
           DOCDET.Pol_SerNo   = Letters.POL_SERNO
           DOCDET.Sub_SerNo   = 0
           DOCDET.Det_Section = Pc_type + "/" + POLCOM.Agt_Code  
           DOCDET.Det_Seq     = 0                         
           DOCDET.Det_Type    = "A"
           DOCDET.Det_Fld1    = Letters.Product + lc_delm + STRING(POLCOM.Policy_No) + LC_DELM + STRING(POLCOM.Und_Yr) + LC_DELM + LC_NAME
           DOCDET.Det_Fld2    = LC_CURFULL + "^" + STRING(ld_int) + "^" + STRING(year(ULPTRANS.TRN_VDate),"9999") /*ask rein about date*/
           DOCDET.Det_Fld3    = LC_PRD_NAME                                   
           DOCDET.Det_Fld4    = STRING(LD_INCDATE1,"99/99/9999")                                                             
           DOCDET.Det_Fld5    = LC_CONAME + "^" + STRING(letters.ltrdate,"99/99/9999")
           DOCDET.Det_Fld6    = STRING(LD_INCDATE2,"99/99/9999")
           DOCDET.Det_Fld7    = /*LC_PRD_NAME */ LC_ADR1 + LC_DELM + LC_ADR2 + LC_DELM + LC_ADR3 + LC_DELM + LC_CoAdr + LC_DELM + LC_POBOX
           DOCDET.Det_Fld8    = LC_delm + LC_IRREV + LC_Delm + LC_Irrevocable.
    RELEASE DOCDET.
 
RETURN "".


