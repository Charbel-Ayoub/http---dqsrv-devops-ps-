/*-----------------------------------------------------------
         File: Insur\Letters\Rep-BT.P
  Description: Printing Booster Letter
------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"

{INCL\DQ-LOOKUP.I}

DEF       PARAMETER BUFFER LETTERS FOR LETTERS.
DEF INPUT PARAMETER        PC_Type AS CHAR          NO-UNDO.
DEF VAR LC_DELEM                   AS CHAR          NO-UNDO.                           
DEF VAR LC_Delm                    AS CHAR init "^" NO-UNDO. 

/* Local Variable Definitions ---                           */

DEF VAR LC_curd          AS CHAR    NO-UNDO. 
DEF VAR LC_curfull       AS CHAR    NO-UNDO.
DEF VAR LC_LtrTyp        AS CHAR    NO-UNDO.
DEF VAR LC_LtrRef        AS CHAR    NO-UNDO.
DEF VAR LC_NAME          AS CHAR    NO-UNDO.
DEF VAR LC_ADR1          AS CHAR    NO-UNDO.
DEF VAR LC_ADR2          AS CHAR    NO-UNDO.
DEF VAR LC_ADR3          AS CHAR    NO-UNDO.
DEF VAR LC_TYPE          AS CHAR    NO-UNDO.
DEF VAR LC_PRD_NAME      AS CHAR    NO-UNDO.
DEF VAR LC_AGTPRD        AS CHAR    NO-UNDO.
DEF VAR LC_contract      AS CHAR    NO-UNDO.
DEF VAR LC_CoAdr         AS CHAR    NO-UNDO.
DEF VAR LC_IRREV         AS CHAR    NO-UNDO.
DEF VAR LD_BSTdate       AS DATE    NO-UNDO.
DEF VAR LC_NetAmt        AS CHAR    NO-UNDO. 
DEF VAR LC_SubSerno      AS CHAR    NO-UNDO. 
DEF VAR LC_AccAmt        AS CHAR    NO-UNDO. 
DEF VAR LC_EndorsNo      AS CHAR    NO-UNDO. 
DEF VAR LC_Stamp         AS CHAR    NO-UNDO.
DEF VAR LC_CurShort      AS CHAR    NO-UNDO.
/******************************************/
DEF VAR LC_UL            AS CHAR    NO-UNDO.
DEF VAR LC_IntPct        AS CHAR    NO-UNDO.
/******************************************/
/*RIMA*/
DEF VAR LC_FUNDLIST  AS CHAR NO-UNDO.
DEF VAR LC_FUNDPCT   AS CHAR NO-UNDO.
DEF VAR LC_TotAmt    AS CHAR NO-UNDO.
/*END RIMA*/
/***************************************/

    LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.

    ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_TYPE,"/"))
           LC_LtrRef = substr(PC_TYPE, length(ENTRY(1,PC_TYPE,"/")) + 2).

    FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp
                         and Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
    IF NOT AVAIL LETTERS THEN RETURN "LETTER NOT FOUND:" + PC_TYPE.

    ASSIGN LC_Type    = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 
    
    FOR EACH docdet WHERE DOCDET.DocType  = LC_Type:
        DELETE docdet.
    END.

    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAIL POLCOM THEN RETURN "1- Policy not found".

    FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF AVAIL SMAALP AND SMAALP.benfcvbl THEN ASSIGN LC_IRREV = "YES".

    FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "2- Currency not found".
    
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_NAME = "-".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, letters.cor_lang , NO,OUTPUT LC_NAME). /**/
 
    ASSIGN LC_AGTPRD = (POLCOM.PRODUCT + "-" + TRIM(POLCOM.Agt_Code)).
    FIND CODES WHERE CODES.TBL_NAME = "_ALPBAS-NAME"
                 AND CODES.CODE     = LC_AGTPRD NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
        ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN CODES.Arb_Full ELSE CODES.Eng_Full).
    END.
    ELSE DO:
        FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODUCT THEN ASSIGN LC_PRD_NAME = "-".
        ELSE DO:
            ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN PRODUCT.Arab_Desc ELSE PRODUCT.Prod_Desc).
        END.
    END.
    
    FIND ADDRESS WHERE ADDRESS.PIN     = POLCOM.PIN /*PERSONS.PIN*/
                   AND ADDRESS.ADR_SEQ = POLCOM.Adr_Seq /*PERSONS.Col_Adr */
                 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ADDRESS THEN ASSIGN LC_ADR1 = "-"
                                         LC_ADR2 = "-"
                                         LC_ADR3 = "-".
    ELSE ASSIGN LC_ADR1   = ADDRESS.Adr_Line1  
                LC_ADR2   = ADDRESS.Adr_Line2
                LC_ADR3   = ADDRESS.Adr_Line3
                LC_CoAdr  = (IF TRIM(ADDRESS.CoName) <> "" THEN ADDRESS.CoName ELSE "").
    
    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).

    ASSIGN LC_curfull  = IF letters.cor_lang = "2" THEN ENTRY(1,LC_CurD) ELSE ENTRY(2,LC_CurD) 
           lc_contract = TRIM(string(polcom.policy_no,">>>>>>>9")) + "/" + trim(STRING(polcom.und_yr,"9999")) + "/" + letters.product                           
           LD_BSTdate  = DATE(DQ-LOOKUP("Booster_Date",LETTERS.DETAILS,"",LC_DELEM))
           LC_NetAmt   = STRING(DEC(DQ-LOOKUP("NET_AMT",LETTERS.DETAILS,"0",LC_DELEM)), "->>>>>>>>9.99")
           LC_SubSerno = DQ-LOOKUP("SUBSERNO",LETTERS.DETAILS,"0",LC_DELEM)
           LC_AccAmt   = STRING(DEC(DQ-LOOKUP("ACC_AMT",LETTERS.DETAILS,"0",LC_DELEM)), "->>>>>>>>9.99")
           LC_CurShort = ENTRY(2,LC_CurD)
           LC_UL       = DQ-LOOKUP("LC_UL",LETTERS.DETAILS,"0",LC_DELEM)
           LC_IntPct   = STRING(DEC(DQ-LOOKUP("LD_IntPct",LETTERS.DETAILS,"0",LC_DELEM)), ">>9.99")
           LC_FUNDLIST = DQ-LOOKUP("LC_FUNDLIST",LETTERS.DETAILS,"",LC_DELEM)
           LC_FUNDPCT  = DQ-LOOKUP("LC_FUNDPCT",LETTERS.DETAILS,"",LC_DELEM).
  
    FIND SUBFYL WHERE SUBFYL.SUB_SERNO = INT(LC_SubSerno) NO-LOCK NO-ERROR.
    IF NOT AVAIL SUBFYL THEN RETURN "SUBFYL-NOT-FOUND".
    ASSIGN LC_EndorsNo = STRING(SUBFYL.ENDORS_NO)
           LC_Stamp    = STRING((SUBFYL.FC_Total - SUBFYL.FC_Net),">>>>>>>9.99")
           LC_TotAmt   = STRING((SUBFYL.FC_Total - SUBFYL.FC_Net) + DEC(DQ-LOOKUP("NET_AMT",LETTERS.DETAILS,"0",LC_DELEM)), "->>>>>>>>9.99").
  
    /**** Create DocDet ****/
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = LC_Type
           DOCDET.Pol_SerNo   = Letters.POL_SERNO
           DOCDET.Sub_SerNo   = 0
           DOCDET.Det_Section = Pc_type                  
           DOCDET.Det_Seq     = 0                         
           DOCDET.Det_Fld1    = LC_contract + LC_delm + LC_NAME 
           DOCDET.Det_Fld2    = LC_CURFULL + LC_delm + LC_PRD_NAME + LC_delm + string(polcom.pin,">>>>>>>9")
           DOCDET.Det_Fld3    = LC_ADR1 + LC_Delm + LC_ADR2 + LC_delm + LC_ADR3 + LC_delm + LC_CoAdr
           DOCDET.Det_Fld4    = string(letters.ltrdate,"99/99/9999") + LC_delm + STRING(polcom.expiry,"99/99/9999")
           DOCDET.Det_Fld5    = STRING(LD_BSTdate,"99/99/9999") + LC_Delm  + LC_NetAmt + LC_Delm + LC_AccAmt + LC_Delm + LC_EndorsNo
           DOCDET.Det_Fld6    = LC_Stamp + LC_Delm + LC_CurShort + LC_Delm +
                                LC_TotAmt            
           /********************IntPct*************/
           DOCDET.Det_Fld7    = LC_IntPct   + LC_Delm + LC_UL  + LC_Delm + 
                                LC_FUNDLIST + LC_Delm +  LC_FUNDPCT .  
           /***************************************/ 

           DOCDET.Det_Fld8    = LC_IRREV.

           RELEASE DOCDET.
RETURN "".

                                                    


