/*------------------------------------------------------------------------
         File: Insur\Letters\Rep-NA.P
  Description: Printing non tech amd letter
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
DEF VAR LC_fiscal        AS CHAR    NO-UNDO.
DEF VAR LC_refr          AS CHAR    NO-UNDO.
DEF VAR LI_refr          AS INT     NO-UNDO.
DEF VAR LC_CONAME        AS CHAR    NO-UNDO.
DEF VAR LC_TYPE          AS CHAR    NO-UNDO.
DEF VAR LC_PRD_NAME      AS CHAR    NO-UNDO.
DEF VAR LC_DETAILS      AS CHAR     NO-UNDO.
DEF VAR LC_WORK         AS CHAR     NO-UNDO.
DEF VAR LC_LIST         AS CHAR     NO-UNDO.
DEF VAR LC_ENDRNO       AS CHAR     NO-UNDO.
DEF VAR LC_DISP         AS CHAR     NO-UNDO.
DEF VAR lc_agency       AS CHAR     NO-UNDO.
DEF VAR LC_prmlst        AS CHAR    NO-UNDO.
DEF VAR LC_fndnam        AS CHAR    NO-UNDO.
DEF VAR li_nfndprm       AS INT     NO-UNDO.
DEF VAR LC_fndlst        AS CHAR    NO-UNDO.
DEF VAR LC_pctlst        AS CHAR    NO-UNDO.
DEF VAR li_fnd           AS INT     NO-UNDO.
DEF VAR PC_ANAME         AS CHAR    NO-UNDO.
DEF VAR bstCond          AS CHAR    NO-UNDO.
DEF VAR LC_bstlst        AS CHAR    NO-UNDO.
DEF VAR LC_bstfndlst     AS CHAR    NO-UNDO.
DEF VAR LC_bstpctlst     AS CHAR    NO-UNDO.
DEF VAR li_bstfnd        AS INT     NO-UNDO.
DEF VAR li               AS INT     NO-UNDO.
DEF VAR LL_NTFund        AS LOG     NO-UNDO.

DEF VAR LC_NTADD        AS CHAR     NO-UNDO.
DEF VAR LC_NTACC        AS CHAR     NO-UNDO.
DEF VAR LC_NTBENEF      AS CHAR     NO-UNDO.
DEF VAR ld_effdate      AS CHAR     NO-UNDO.
DEF VAR LC_LtrDate      AS CHAR     NO-UNDO.
DEF VAR LC_AGTPRD       AS CHAR     NO-UNDO.
DEF VAR LC_paymode      AS CHAR     NO-UNDO.
DEF VAR LC_no           AS CHAR     NO-UNDO.
DEF VAR LC_endorno      AS CHAR     NO-UNDO.
DEF VAR LC_IRREV        AS CHAR     NO-UNDO.
DEF VAR LC_NTFREQ       AS CHAR     NO-UNDO.
DEF VAR LC_NTPAYOPT     AS CHAR     NO-UNDO.
DEF VAR LC_OTPAYOPT     AS CHAR     NO-UNDO.
DEF VAR LC_CODEFRQ      AS CHAR     NO-UNDO.
DEF VAR LC_frqmode      AS CHAR     NO-UNDO.
DEF VAR LC_boxAA        AS CHAR     NO-UNDO. 
DEF VAR LC_boxEE        AS CHAR     NO-UNDO. 
DEF VAR LC_boxBB        AS CHAR     NO-UNDO. 
DEF VAR LC_boxWW        AS CHAR     NO-UNDO. 
DEF VAR LC_boxMM        AS CHAR     NO-UNDO. 
DEF VAR LC_boxTT        AS CHAR     NO-UNDO. 
DEF VAR LC_boxA         AS CHAR     NO-UNDO. 
DEF VAR LC_boxE         AS CHAR     NO-UNDO. 
DEF VAR LC_boxB         AS CHAR     NO-UNDO. 
DEF VAR LC_boxW         AS CHAR     NO-UNDO. 
DEF VAR LC_boxM         AS CHAR     NO-UNDO. 
DEF VAR LC_boxT         AS CHAR     NO-UNDO. 

    ASSIGN LC_DELEM = {&LETTER-EQUAL-DLM} + {&LETTER-SEPAR-DLM}.

    ASSIGN LC_LtrTyp = TRIM(ENTRY(1,PC_TYPE,"/"))
           LC_LtrRef = TRIM(ENTRY(2,PC_TYPE,"/")) + "/" + TRIM(ENTRY(3,PC_TYPE,"/"))
           PC_TYPE   = TRIM(ENTRY(1,PC_TYPE,"/")) + "/" + TRIM(ENTRY(2,PC_TYPE,"/")) + "/" +
                       TRIM(STRING(INT(ENTRY(3,PC_TYPE,"/")))).

    FIND FIRST LETTERS WHERE Letters.Ltrtype = LC_LtrTyp
                         AND Letters.LtrRef  = LC_LtrRef NO-LOCK NO-ERROR.
    IF NOT AVAILABLE LETTERS THEN RETURN "LETTER NOT FOUND:" + PC_TYPE.

    ASSIGN LC_Type    = {&REPORT-LETTER} + ":" + Letters.Ltrtype + "-" + Letters.COR_LANG. 
   
    FOR EACH docdet WHERE DOCDET.DocType BEGINS LC_Type:
        DELETE docdet.
    END.

    FOR EACH alpdocdet WHERE alpdocdet.alpDocType  BEGINS LC_Type  :
        DELETE alpdocdet.
    END.
    
    FIND POLCOM WHERE POLCOM.POL_SERNO = LETTERS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "1- Letter not found".

    FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF AVAIL SMAALP AND SMAALP.benfcvbl THEN ASSIGN LC_IRREV = "YES".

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

    ASSIGN LC_AGTPRD = (POLCOM.PRODUCT + "-" + TRIM(POLCOM.Agt_Code)).

    FIND CODES WHERE CODES.TBL_NAME = "_ALPBAS-NAME"
                 AND CODES.CODE     = LC_AGTPRD
               NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
        ASSIGN LC_PRD_NAME = (IF letters.cor_lang = "2" THEN CODES.Arb_Full ELSE CODES.Eng_Full).
    END.
    
    
    RUN LIB\GETCYDES.P(POLCOM.cur_code + Letters.COR_LANG, TRUE, OUTPUT LC_CurD).
    
    IF Letters.COR_LANG = "2" THEN DO:
       LC_DISP = LC_LtrTyp + "/" + CHR(254) + entry(1,trim(LC_LtrRef),"/") + "/"
                                 +  string(int(entry(2,LC_LtrRef,"/"))).
    END.
    ELSE DO: 
       LC_DISP = LC_LtrTyp + "/" + entry(1,trim(LC_LtrRef),"/") + "/" + 
                                   string(int(entry(2,LC_LtrRef,"/"))).
    END.
    FIND persons WHERE persons.pin = GI_CoPIN  NO-LOCK NO-ERROR.
    IF AVAILABLE persons THEN DO:
       IF letters.cor_lang = "2" THEN ASSIGN LC_CONAME = {incl\aFULLNAME.i "persons"}.
       ELSE ASSIGN LC_coname = {incl\fullname.i}.
    END.
    ELSE ASSIGN LC_CONAME  = GC_CoName.


    
    ASSIGN LC_NTADD   = DQ-LOOKUP("NT_ADR",LETTERS.DETAILS,"-1",LC_DELEM) 
           LC_NTACC   = DQ-LOOKUP("New_Paymode",LETTERS.DETAILS,"-1",LC_DELEM)
           LC_NTBENEF = DQ-LOOKUP("New_BENEF",LETTERS.DETAILS,"-1",LC_DELEM)
           LC_NTFREQ  = DQ-LOOKUP("New_FreqMode",LETTERS.DETAILS,"-1",LC_DELEM)
           LC_NTPAYOPT= DQ-LOOKUP("New_PayOption",LETTERS.DETAILS,"-1",LC_DELEM)
           LC_OTPAYOPT= DQ-LOOKUP("OLD_PayOption",LETTERS.DETAILS,"-1",LC_DELEM)
           LL_NTFund  = (DQ-LOOKUP("New_Fund",LETTERS.DETAILS,"-1",LC_DELEM) = "Y")
           ld_effdate = DQ-LOOKUP("EFFDate",LETTERS.DETAILS,"-1",LC_DELEM)
           LC_endorno = DQ-LOOKUP("Endors_no",LETTERS.DETAILS,"-1",LC_DELEM).
           LC_LIST    = ((IF LC_NTBENEF <> "-1"  THEN "bf@" else "")  +
                         (IF LC_NTACC   <>  "-1" THEN "ac@" else "")  + 
                         (IF LC_NTADD   <>  "-1" THEN "AD@" else "")  +
                         (IF LC_NTfreq  <>  "-1" THEN "ae@" else "")  +
                         (IF LL_NTfund           THEN "af@" else "")  ) +
                         (IF LC_NTPAYOPT  <>  "-1" THEN "po@" else "") .                 
           /*LC_LtrDate  = DQ-LOOKUP("OP_DATE",LETTERS.DETAILS,"-1",LC_DELEM)*/.
           LC_LtrDate = string(letters.LtrDate,"99/99/9999").
           LC_NTBENEF = replace(REPLACE(LC_NTBENEF,CHR(13)," , "),CHR(10)," , ") .
           IF ld_effdate = "-1" OR ld_effdate = "" THEN ASSIGN ld_effdate = STRING(TODAY,"99/99/9999").
           ELSE ASSIGN ld_effdate = ld_effdate.
     FIND SMAALP WHERE SMAALP.POL_SERNO = Polcom.pol_Serno NO-LOCK NO-ERROR.
     IF NOT AVAIL SMAALP THEN DO:
        MESSAGE "Advanced Life product Record is Missing " .
        RETURN "Advanced Life product Record is Missing " .
     END.

     ASSIGN LC_prmlst  = "0&0&0&0&0&0"
            LC_fndnam  = "-&-&-&-&-&-"
            li_nfndprm = 0
            LC_boxA   = ""
            LC_boxE   = ""
            LC_boxB   = ""
            LC_boxW   = ""
            LC_boxM   = ""
            LC_boxT   = "".

     IF LL_NTFund THEN DO:
         IF entry(3,smaalp.prmfnd,"|") <> "" THEN do:
             ASSIGN LC_fndlst = ENTRY(3,smaalp.prmfnd,"|")
                    LC_pctlst = ENTRY(4,smaalp.prmfnd,"|").
             DO li_fnd = 1 TO num-entries(LC_fndlst):
                FIND funds WHERE funds.fundcode = entry(li_fnd,lc_fndlst) NO-LOCK NO-ERROR.
                IF AVAIL funds THEN DO: 
                   CASE funds.offfundcode :
                       WHEN "A" OR WHEN "" THEN ASSIGN lc_boxA = lc_boxA  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "") + trim(string(int(entry(li_fnd,LC_pctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE "").
                       WHEN "E"            THEN ASSIGN LC_boxE = lc_boxE  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "") + trim(string(int(entry(li_fnd,LC_pctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE "").
                       WHEN "B"            THEN ASSIGN LC_boxB = lc_boxB  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "") + trim(string(int(entry(li_fnd,LC_pctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE ""). 
                       WHEN "W"            THEN ASSIGN LC_boxW = lc_boxW  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "") + trim(string(int(entry(li_fnd,LC_pctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE ""). 
                       WHEN "P"            THEN ASSIGN LC_boxM = lc_boxM  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "") + trim(string(int(entry(li_fnd,LC_pctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE ""). 
                       WHEN "T"            THEN ASSIGN LC_boxT = lc_boxT  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "") + trim(string(int(entry(li_fnd,LC_pctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE ""). 
                   END CASE.
                END.
                ASSIGN LC_prmlst = (IF lc_boxA <> "" THEN LC_boxA ELSE "-") + "&" + 
                                   (IF lc_boxE <> "" THEN LC_boxE ELSE "-") + "&" +
                                   (IF LC_boxB <> "" THEN LC_boxB ELSE "-") + "&" + 
                                   (IF lc_boxW <> "" THEN LC_boxW ELSE "-") + "&" + 
                                   (IF LC_boxM <> "" THEN LC_boxM ELSE "-") + "&" + 
                                   (IF lc_boxT <> "" THEN LC_boxT ELSE "-") + "&".
             END. 
             LC_prmlst = SUBSTR(LC_prmlst,1,LENGTH(LC_prmlst) - 1).
          END. /*End premium fund*/
      
          bstCond = "-".
          ASSIGN LC_bstlst = "-&-&-&-&-&-"
                 LC_boxAA   = ""
                 LC_boxEE   = ""
                 LC_boxBB   = ""
                 LC_boxWW   = ""
                 LC_boxMM   = ""
                 LC_boxTT   = "".
    
          IF smaalp.bst_amt > 0 THEN DO:
              bstCond = "1".
              IF entry(3,smaalp.bstfnd,"|") <> "" THEN do:
                 ASSIGN LC_bstfndlst = ENTRY(3,smaalp.bstfnd,"|")
                        LC_bstpctlst = ENTRY(4,smaalp.bstfnd,"|").
                 DO li_bstfnd = 1 TO num-entries(LC_bstfndlst):
                    FIND funds WHERE funds.fundcode = entry(li_bstfnd,lc_bstfndlst) NO-LOCK NO-ERROR.
                    IF AVAIL funds THEN DO: 
                       CASE funds.offfundcode :
                           WHEN "A" OR WHEN "" THEN ASSIGN lc_boxAA = lc_boxAA  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "")  + trim(string(int(entry(li_bstfnd,LC_bstpctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE "").
                           WHEN "E"            THEN ASSIGN LC_boxEE = lc_boxEE  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "")  + trim(string(int(entry(li_bstfnd,LC_bstpctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE "").
                           WHEN "B"            THEN ASSIGN LC_boxBB = lc_boxBB  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "")  + trim(string(int(entry(li_bstfnd,LC_bstpctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE "").
                           WHEN "W"            THEN ASSIGN LC_boxWW = lc_boxWW  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "")  + trim(string(int(entry(li_bstfnd,LC_bstpctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE "").
                           WHEN "P"            THEN ASSIGN LC_boxMM = lc_boxMM  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "")  + trim(string(int(entry(li_bstfnd,LC_bstpctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE "").
                           WHEN "T"            THEN ASSIGN LC_boxTT = lc_boxTT  + (IF polcom.lang <> "0" THEN (chr(254) + "%")  ELSE "")  + trim(string(int(entry(li_bstfnd,LC_bstpctlst)),">>9")) + (IF polcom.lang = "0" THEN  "%"  ELSE "").
                       END CASE.
                    END.
                    ASSIGN LC_BstLST = (IF LC_boxAA <> "" THEN LC_boxAA ELSE "-") + "&" + 
                                       (IF lc_boxEE <> "" THEN LC_boxEE ELSE "-") + "&" + 
                                       (IF LC_boxBB <> "" THEN LC_boxBB ELSE "-") + "&" + 
                                       (IF LC_boxWW <> "" THEN LC_boxWW ELSE "-") + "&" +
                                       (IF LC_boxMM <> "" THEN LC_boxMM ELSE "-") + "&" +
                                       (IF LC_boxTT <> "" THEN LC_boxTT ELSE "-") + "&". 
                 END. /*End Do*/
                 LC_bstlst = SUBSTR(LC_bstlst,1,LENGTH(LC_bstlst) - 1).
              END. /*End booster fund*/  
          END.
     END.

         /* old code **************************************
         IF entry(3,smaalp.prmfnd,"|") <> "" THEN do:
            ASSIGN LC_fndlst = ENTRY(3,smaalp.prmfnd,"|")
                   LC_pctlst = ENTRY(4,smaalp.prmfnd,"|").
            DO li_fnd = 1 TO num-entries(LC_fndlst):
               IF dec(entry(li_fnd,LC_pctlst)) > 0 THEN DO:
                   PC_ANAME = entry(li_fnd,lc_fndlst).
                   FIND funds WHERE funds.fundcode = entry(li_fnd,lc_fndlst) NO-LOCK NO-ERROR.
                   IF AVAIL funds THEN DO: 
                      /*RUN lib\get_arname.p(funds.offfundcode,YES,"View",input-output PC_ANAME).
                      IF RETURN-VALUE <> "" OR PC_ANAME = "" THEN*/ PC_ANAME = funds.offfundcode. 
                      IF PC_ANAME = "" THEN ASSIGN PC_ANAME = "A". /* to ask about it!!!*/
                   END.
                   ASSIGN li_nfndprm = li_nfndprm + 1
                          ENTRY(li_nfndprm,LC_fndnam,"&") = PC_ANAME
                          ENTRY(li_nfndprm,LC_prmlst,"&") = entry(li_fnd,LC_pctlst).
               END.
               IF li_nfndprm = 5 THEN LEAVE.
            END. 
         END. /*End premium fund*/
          
         ASSIGN bstCond = "0"
                LC_bstlst = "0&0&0&0&0".
    
         IF smaalp.bst_amt > 0 THEN DO:
             ASSIGN bstCond = "1".
             IF entry(3,smaalp.bstfnd,"|") <> "" THEN do:
                ASSIGN LC_bstfndlst = ENTRY(3,smaalp.bstfnd,"|")
                       LC_bstpctlst = ENTRY(4,smaalp.bstfnd,"|").
                DO li_bstfnd = 1 TO num-entries(LC_bstfndlst):
                   IF dec(entry(li_bstfnd,LC_bstpctlst)) > 0 THEN DO:
                      PC_ANAME = entry(li_bstfnd,lc_bstfndlst).
                      FIND funds WHERE funds.fundcode = entry(li_bstfnd,lc_bstfndlst) NO-LOCK NO-ERROR.
                      IF AVAIL funds THEN DO: 
                         /*RUN lib\get_arname.p(funds.offfundcode,YES,"View",input-output PC_ANAME).
                         IF RETURN-VALUE <> "" OR PC_ANAME = "" THEN*/ PC_ANAME = funds.offfundcode. 
                         IF PC_ANAME = "" THEN ASSIGN PC_ANAME = "A". /* to ask about it!!!*/
                      END.
                      IF LOOKUP(PC_ANAME,LC_fndnam,"&") = 0 THEN DO:
                         IF li_nfndprm < 5 THEN 
                            ASSIGN li_nfndprm = li_nfndprm + 1
                                   ENTRY(li_nfndprm,LC_fndnam,"&") = PC_ANAME
                                   ENTRY(li_nfndprm,LC_bstlst,"&") = entry(li_bstfnd,LC_bstpctlst).
                      END.
                      ELSE DO:
                           ASSIGN li = LOOKUP(PC_ANAME,LC_fndnam,"&")
                                  ENTRY(li,LC_bstlst,"&") = entry(li_bstfnd,LC_bstpctlst).
                      END.
                   END.
                END.
             END.
         END.
         */
     /*****************/
  
    FIND codes WHERE codes.tbl_name = "_pay-mode" AND codes.CODE = LC_NTACC NO-LOCK NO-ERROR.
    IF AVAILABLE codes THEN do:
        IF letters.cor_lang = "2" THEN  ASSIGN LC_paymode = chr(254) + codes.Arb_full.
        ELSE ASSIGN LC_paymode = codes.eng_full.
    END.
    ELSE ASSIGN LC_paymode = LC_NTACC.
    IF INDEX("YHQM",LC_NTFREQ) <> 0 THEN DO:
        ASSIGN LC_CODEFRQ = ENTRY(INDEX("YHQM",LC_NTFREQ), "1,2,3,4").
        FIND codes WHERE codes.tbl_name = "FRQ_CODE" AND codes.CODE = LC_CODEFRQ NO-LOCK NO-ERROR.
        IF AVAILABLE codes THEN do:
            IF letters.cor_lang = "2" THEN  ASSIGN LC_frqmode = chr(254) + codes.Arb_full.
            ELSE ASSIGN LC_frqmode = codes.eng_full.
        END.
        ELSE ASSIGN LC_frqmode = LC_NTFREQ.
    END.
    ASSIGN LC_no = product.product + "\" + string(POLCOM.Und_Yr) + "\" + STRING(polcom.policy_no).

    IF num-entries(LC_list,"@") > 1 AND ENTRY(2,LC_LIST,"@") = "" THEN ASSIGN LC_LIST = SUBSTR(LC_LIST,1,(LENGTH(LC_LIST) - 1)). 
    /*IF LC_NTADD <> "-1" THEN DO:          
       run insur\alpcompute\getadr.p(POLCOM.PIN,LC_NTADD,"p",no,Letters.COR_LANG,output lc_ntadd).
       IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    END.*/



DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
    /****CREATE DOCDET.**************/
           
        CREATE DOCDET.
            ASSIGN DOCDET.DocType     = LC_Type
                   DOCDET.Pol_SerNo   = Letters.Pol_SerNo
                   DOCDET.Sub_SerNo   = 0
                   DOCDET.Det_Section = Pc_type
                   DOCDET.Det_Seq     = 0
                   DOCDET.Det_Fld1    = lc_name + lc_delm + ld_effdate + lc_delm +
                                        LC_PRD_NAME + lc_delm + LC_no
                   DOCDET.Det_Fld2    = (IF lC_LtrDate = ? THEN STRING(TODAY,"99/99/9999") ELSE LC_LtrDate) + LC_delm + LC_CONAME + LC_delm + STRING(polcom.pin) + LC_delm + LC_endorno
                   DOCDET.Det_Fld3    = LC_LIST
                   DOCDET.Det_Fld4    = LC_ntadd
                   DOCDET.Det_Fld6    = LC_DISP
                   DOCDET.Det_Fld5    = LC_paymode + LC_delm + LC_OTPAYOPT
                   DOCDET.Det_Fld7    = LC_details
                   DOCDET.Det_Fld8    = lc_ntbenef + LC_delm + LC_IRREV.
        RELEASE Docdet.

         DO li = 1 TO NUM-ENTRIES(LC_list,"@") :
            IF ENTRY(li,LC_list,"@") <> "" THEN DO:
                IF ENTRY(li,LC_list,"@") = "BF" THEN ASSIGN LC_details = (IF polcom.lang <> "0" THEN chr(254)  ELSE "") + lc_ntbenef + (IF polcom.lang <> "0" THEN chr(254)  ELSE "").
                IF ENTRY(li,LC_list,"@") = "ac" THEN ASSIGN LC_details = LC_paymode.
                IF ENTRY(li,LC_list,"@") = "ad" THEN ASSIGN LC_details = LC_NTADD.
                IF ENTRY(li,LC_list,"@") = "ae" THEN ASSIGN LC_details = LC_frqmode.
                IF ENTRY(li,LC_list,"@") = "af" THEN ASSIGN LC_details = "FUND".
                IF ENTRY(li,LC_list,"@") = "po" THEN ASSIGN LC_details = LC_NTPAYOPT.
                                           
                IF LC_details <> "FUND" THEN DO:
                    CREATE DOCDET.
                    ASSIGN DOCDET.DocType     = LC_Type
                           DOCDET.Pol_SerNo   = Letters.Pol_SerNo
                           DOCDET.Sub_SerNo   = li
                           DOCDET.Det_Section = Pc_type /*+ "|" + ENTRY(li,LC_list,"@")    */
                           DOCDET.Det_Seq     = li_nfndprm
                           DOCDET.Det_Type    = ENTRY(li,LC_list,"@")
                           DOCDET.Det_Fld1    = lc_name + lc_delm + ld_effdate + lc_delm +
                                                LC_PRD_NAME + lc_delm + LC_no
                           DOCDET.Det_Fld2    = (IF lC_LtrDate = ? THEN STRING(TODAY,"99/99/9999") ELSE LC_LtrDate) + LC_delm + LC_CONAME + LC_delm + STRING(polcom.pin) + LC_delm + LC_endorno
                           DOCDET.Det_Fld3    = LC_LIST
                           DOCDET.Det_Fld4    = LC_ntadd + "^" + LC_frqmode
                           DOCDET.Det_Fld6    = LC_DISP
                           DOCDET.Det_Fld5    = LC_paymode + LC_delm + LC_OTPAYOPT
                           DOCDET.Det_Fld7    = LC_details + LC_DELM + "-"
                           DOCDET.Det_Fld8    = lc_ntbenef.
                    RELEASE DOCDET.

                END.

                ELSE DO:
                    CREATE DOCDET.
                    ASSIGN DOCDET.DocType     = LC_Type
                           DOCDET.Pol_SerNo   = Letters.POL_SERNO
                           DOCDET.Sub_SerNo   = li
                           DOCDET.Det_Section = Pc_type /*+ "|" + ENTRY(li,LC_list,"@")    */
                           DOCDET.Det_Seq     = li_nfndprm
                           DOCDET.Det_Type    = ENTRY(li,LC_list,"@")
                           DOCDET.Det_Fld1    = lc_name + lc_delm + ld_effdate + lc_delm +
                                                LC_PRD_NAME + lc_delm + LC_no
                           DOCDET.Det_Fld2    = (IF lC_LtrDate = ? THEN STRING(TODAY,"99/99/9999") ELSE LC_LtrDate) + LC_delm + LC_CONAME + LC_delm + STRING(polcom.pin) + LC_delm + LC_endorno
                           DOCDET.Det_Fld3    = LC_LIST
                           DOCDET.Det_Fld4    = LC_ntadd + "^" + LC_frqmode
                           DOCDET.Det_Fld6    = LC_DISP
                           DOCDET.Det_Fld5    = LC_paymode + LC_delm + LC_OTPAYOPT
                           DOCDET.Det_Fld7    = LC_prmlst + LC_delm + LC_bstlst + LC_delm + LC_fndnam + LC_delm + bstCond
                           DOCDET.Det_Fld8    = "FUND" + LC_delm.
                    RELEASE DOCDET.
                END.
               CREATE AlpDocdet.
               ASSIGN alpdocdet.alpDocType      = LC_Type
                      alpdocdet.alpPol_SerNo    = Letters.Pol_SerNo
                      alpdocdet.alpSub_SerNo    = li
                      alpdocdet.alpdet_Section  = Pc_type /*+ "|" + ENTRY(li,LC_list,"@") */
                      alpdocdet.alpdet_Seq      = li_nfndprm
                      alpDOCDET.alpDet_Type     = ENTRY(li,LC_list,"@")
                      alpdocdet.alpdet_Fld7     = LC_details.
               RELEASE alpdocdet.
            END.
        END.

END.

RETURN "".
