/*-----------------------------------------------------------
         File: Insur\Letters\Rep-AN.P
  Description: Printing Cancellation Letters
  Jocelyne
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
DEF VAR LC_POBOX          AS CHAR    NO-UNDO.
DEF VAR LC_fiscal        AS CHAR    NO-UNDO.
DEF VAR LC_TYPE          AS CHAR    NO-UNDO.
DEF VAR LC_PRD_NAME      AS CHAR    NO-UNDO.
DEF VAR LC_AGTPRD        AS CHAR    NO-UNDO.
DEF VAR LC_contract      AS CHAR    NO-UNDO.
DEF VAR LC_flag          AS CHAR    NO-UNDO.
DEF VAR LC_amount        AS CHAR    NO-UNDO.
DEF VAR lc_apsamt        AS CHAR    NO-UNDO.
DEF VAR lc_refamt        AS CHAR    NO-UNDO.
DEF VAR ld_cnldate       AS DATE    NO-UNDO.
DEF VAR Ld_ldate         AS DATE    NO-UNDO.
DEF VAR Ld_tdate         AS DATE    NO-UNDO.
DEF VAR LC_header        AS CHAR    NO-UNDO.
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

    ASSIGN LC_Type    = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 
    
    FOR EACH docdet WHERE DOCDET.DocType  = LC_Type:
        DELETE docdet.
    END.

    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "1- Letter not found".
    
    FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN ASSIGN LC_NAME = "-".
    ELSE RUN Lib\GetP_Name.p (PERSONS.PIN, letters.cor_lang , NO,OUTPUT LC_NAME). /**/
 
    ASSIGN LC_AGTPRD = (POLCOM.PRODUCT + "-" + TRIM(POLCOM.Agt_Code)).
    FIND CODES WHERE CODES.TBL_NAME = "_ALPBAS-NAME"
                 AND CODES.CODE     = LC_AGTPRD
               NO-LOCK NO-ERROR.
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
                                         LC_ADR3 = "-"
                                         LC_POBOX= "-".
    ELSE ASSIGN LC_ADR1   = ADDRESS.Adr_Line1  
                LC_ADR2   = ADDRESS.Adr_Line2
                LC_ADR3   = ADDRESS.Adr_Line3
                LC_CoAdr  = (IF ADDRESS.Adr_Type = "B" THEN ADDRESS.CoName ELSE "")
                LC_POBOX  = (IF ADDRESS.Adr_Pobox <> "" THEN "P.O.Box:" + ADDRESS.Adr_Pobox ELSE ADDRESS.Adr_Pobox).
    

    ASSIGN lc_contract = TRIM(string(polcom.policy_no,">>>>>>>9")) + "/" + trim(STRING(polcom.und_yr,"9999")) + "/" + letters.product.                           
    
    ASSIGN  LD_TDate   = DATE(DQ-LOOKUP("TDate",LETTERS.DETAILS,"",LC_DELEM)).

   /**** Create DocDet ****/
    CREATE DOCDET.
    ASSIGN DOCDET.DocType     = LC_Type
           DOCDET.Pol_SerNo   = Letters.POL_SERNO
           DOCDET.Sub_SerNo   = 0
           DOCDET.Det_Section = Pc_type                  
           DOCDET.Det_Seq     = 0                         
           DOCDET.Det_Fld1    = LC_contract + LC_delm + LC_NAME + LC_delm + LC_header 
           DOCDET.Det_Fld2    = LC_CURFULL + LC_delm + LC_PRD_NAME
           DOCDET.Det_Fld3    = trim(LC_ADR1) + LC_Delm + trim(LC_ADR2) + LC_delm + trim(LC_ADR3) + LC_delm + trim(LC_CoAdr) + LC_delm + LC_POBOX                                    
           DOCDET.Det_Fld4    = LC_flag + LC_Delm + string(LD_tdate ,"99/99/9999"). 
          
    RELEASE DOCDET.
RETURN "".

                                                    


