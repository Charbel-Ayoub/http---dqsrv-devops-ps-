PROCEDURE PrepareCheck:
DEF VAR I          AS  INT NO-UNDO.
DEF VAR LC_DBT     AS CHAR NO-UNDO.
DEF VAR LC_CRD     AS CHAR NO-UNDO.
DEF VAR LC_REF     AS CHAR NO-UNDO.
DEF VAR LC_TITLE   AS CHAR NO-UNDO.
DEF VAR LC_STR     AS CHAR NO-UNDO.
DEF VAR LC_BR      AS CHAR NO-UNDO.
DEF VAR LC_NAME    AS CHAR NO-UNDO.
DEF VAR LI_FLAG    AS INT  NO-UNDO. 
DEF VAR LC_PINDESC AS CHAR NO-UNDO.
DEF VAR LD_AMNT    AS DEC  NO-UNDO.
DEF VAR LC_STRING  AS CHAR NO-UNDO.
DEF VAR LC_SHORT   AS CHAR NO-UNDO.
DEF VAR LC_DESC    AS CHAR NO-UNDO.
DEF VAR LC_DRAWER  AS CHAR NO-UNDO.
DEF VAR LI_WORK    AS INT  NO-UNDO.
DEF VAR LI_PIN     AS INT  NO-UNDO.
DEF VAR LI_PINSEQ  AS INT  NO-UNDO.
DEF VAR LC_INVTYPE AS CHAR NO-UNDO.
DEF VAR LC_PAYMODE AS CHAR NO-UNDO.
DEF VAR LI_NBR     AS INT  NO-UNDO.
DEF VAR LC_ACC     AS CHAR NO-UNDO.
DEF VAR LD_DBT     AS DEC  NO-UNDO.
DEF VAR LD_CDT     AS DEC  NO-UNDO.
DEF VAR LI_LINES   AS DEC  NO-UNDO.
DEF VAR LC_EXPIRY  AS CHAR NO-UNDO.
DEF BUFFER B-CUR FOR CURRENCY. 

    FOR EACH T-CHECKS NO-LOCK,
        EACH CFLOWDET WHERE CFLOWDET.CFYear  = T-CHECKS.T-CFYear
                        AND CFLOWDET.CFDocNo = T-CHECKS.T-CFDocNo
                        /*AND CFLOWDET.CFSeq   = T-CHECKS.T-CFSeq*/ NO-LOCK,
        EACH CFLOWSTL WHERE CFLOWSTL.CFYear  = CFLOWDET.CFYear
                        AND CFLOWSTL.CFDocNo = CFLOWDET.CFDocNo NO-LOCK,
        EACH CFLOWTRN WHERE CFLOWTRN.CFYear  = CFLOWSTL.CFYear
                        AND CFLOWTRN.CFDocNo = CFLOWSTL.CFDocNo NO-LOCK,
        EACH CURRENCY OF CFLOWTRN NO-LOCK
        BREAK BY CFLOWDET.CFYear BY CFLOWDET.CFDocNo:
        ASSIGN I       = I + 1
               LI_FLAG = -1
               LC_REF  = CFLOWSTL.ReferCode + " " + STRING(CFLOWSTL.SerialNo,"9999999999")
               LI_NBR  = CFLOWSTL.SerialNo
               LC_WORK = "".
        IF CFLOWSTL.FCPaid < 0 THEN DO:
           ASSIGN LC_DBT = STRING(ABSOLUTE(CFLOWSTL.FCPaid),">>>>,>>>,>>9.99")
                  LD_DBT = LD_DBT + ABSOLUTE(CFLOWSTL.OCPaid)
                  LC_CRD = "".
        END. 
        ELSE DO:
             IF CFLOWSTL.ReferCode = "STP#" THEN DO:
              ASSIGN LC_CRD = STRING(ABSOLUTE(CFLOWSTL.LCPaid),">>>>,>>>,>>9.99")
                     LD_CDT = LD_CDT + ABSOLUTE(CFLOWSTL.OCPaid)
                     LC_DBT = "".
             END.
             ELSE DO:
                 ASSIGN LC_CRD = STRING(ABSOLUTE(CFLOWSTL.FCPaid),">>>>,>>>,>>9.99")
                        LD_CDT = LD_CDT + ABSOLUTE(CFLOWSTL.OCPaid)
                        LC_DBT = "".
             END.     
        END.
        FIND CODES WHERE CODES.TBL_NAME = "_Unpaid-Refer-Code" 
                     and codes.code = CFLOWSTL.refercode no-lock no-error.
        IF NOT AVAILABLE CODES THEN
           ASSIGN LC_TITLE = "ERROR".
        ELSE
           ASSIGN LC_TITLE = CODES.Eng_Full.

        CASE CFLOWSTL.ReferCode:
           WHEN "#ACC" THEN DO:
              IF LOOKUP(GC_CoDir, "AMI,MEDGULF") = 0 THEN DO:
                 ASSIGN LC_WORK = STRING(CFLOWSTL.SerialNo,"999999999")
                        LI_Work = INTEGER(SUBSTR(LC_Work,1,7)).
                 RUN lib\CKCif.p (INPUT-OUTPUT LI_Work).
                 ASSIGN LI_PIN       = LI_Work
                        LI_PINSeq    = INTEGER(SUBSTR(LC_Work,8)).
              END.
              ELSE DO:
                 ASSIGN LI_PIN       = CFLOWSTL.ACCPIN
                        LI_PINSeq    = CFLOWSTL.ACCPIN_SEQ.
              END.          
              FIND ACCOUNTS WHERE ACCOUNTS.PIN     = LI_PIN
                              AND ACCOUNTS.PIN_Seq = LI_PINSeq NO-LOCK NO-ERROR.
              FIND B-CUR WHERE B-CUR.CUR_CODE = ACCOUNTS.CUR_CODE NO-LOCK NO-ERROR.                                              
              IF NOT AVAILABLE ACCOUNTS THEN
                 ASSIGN LC_Work = TRIM(STRING(LI_PIN,">>>>>>>>9")) + "-" 
                                + STRING(LI_PINSeq,"99") + " ** PIN A/C Not Found **".
              ELSE
                 ASSIGN LC_Work = TRIM(STRING(LI_PIN,">>>>>>>>9")) + "-" 
                                + STRING(LI_PINSeq,"99") + " " + ACCOUNTS.Acc_Name.
              RUN CreateDocDet("2-DET", "STL", I, LC_TITLE, LC_WORK, B-CUR.Cur_Short, LC_DBT, LC_CRD,
                               LC_REF).
              LI_LINES = LI_LINES + 1.                  
           END.
           WHEN "STP#" THEN DO:
        /*      FIND B-CUR WHERE B-CUR.CUR_CODE = CFLOWSTL.CUR_CODE NO-LOCK NO-ERROR.                      */
              FIND B-CUR WHERE B-CUR.CUR_CODE = "01" NO-LOCK NO-ERROR.                      
              RUN CreateDocDet("2-DET", "STL", I, LC_TITLE, LC_WORK, B-CUR.Cur_Short, LC_DBT, LC_CRD,
                               LC_REF).
              LI_LINES = LI_LINES + 1.                 
           END.
           OTHERWISE DO:
              FIND UNPAID WHERE UNPAID.ReferCode = CFLOWSTL.ReferCode
                      AND UNPAID.SerialNo        = CFLOWSTL.SerialNo NO-LOCK NO-ERROR.
              FIND B-CUR WHERE B-CUR.CUR_CODE = UNPAID.CUR_CODE NO-LOCK NO-ERROR.                      
              IF NOT AVAILABLE UNPAID THEN DO:
                 ASSIGN LC_Work  = "** UNPAID Record Not Found **".
              END.   
              ELSE DO:
                IF LOOKUP("CLAIMS",CODES.Frn_Full,"|") > 0 THEN DO:
                   FIND CLAIMDET WHERE CLAIMDET.ClaimSerial = UNPAID.SerialNo NO-LOCK NO-ERROR.
                   IF AVAILABLE CLAIMDET THEN DO:
                      FIND CLAIMS OF CLAIMDET NO-LOCK NO-ERROR.
                      IF NOT AVAILABLE CLAIMS THEN LC_Work  = "** CLAIMS Record Not Found **".
                      ELSE LC_Work  = STRING(CLAIMS.Sub_Journal,"99") + "-" + 
                                      STRING(CLAIMS.ClaimYear,"9999") + "/" +
                                      TRIM(STRING(CLAIMS.ClaimNo,">>>>>>>>>>>9")) + " on pol: " +
                                      CLAIMS.PRODUCT + "/" + TRIM((STRING(CLAIMS .POLICY_NO,">>>>>>>>>9"))).
                   END.   
                   ELSE ASSIGN LC_Work  = "** CLAIMDET Record Not Found **".
                END.
                ELSE IF UNPAID.ReferCode = "PAR#" THEN DO:
                     FIND ARRHES WHERE ARRHES.Pol_SerNo = UNPAID.REFERNO AND ARRHES.Policy_No = UNPAID.POLICY_NO 
                                   AND ARRHES.Product = UNPAID.PRODUCT AND ARRHES.PIN = UNPAID.PIN NO-LOCK NO-ERROR.
                     IF NOT AVAILABLE ARRHES THEN 
                         MESSAGE ARRHES.ArrSeq ARRHES.Pol_SerNo ARRHES.Proposal.
                     FIND PERSONS WHERE PERSONS.PIN = ARRHES.PIN NO-LOCK NO-ERROR. 
                     IF NOT AVAILABLE PERSONS THEN 
                        ASSIGN LC_PINDESC = "** PERSONS Record Not Found **".
                     ELSE DO:
                        ASSIGN LC_PINDESC = PERSONS.Per_Title + " " + PERSONS.FIRSTNAME + " ".
                        IF PERSONS.FATHER <> "" THEN LC_PINDESC = LC_PINDESC + SUBSTRING(PERSONS.FATHER,1,1) + ". ".
                        ASSIGN LC_PINDESC = LC_PINDESC + (IF PERSONS.GENDER = "M" OR PERSONS.GENDER = "F" THEN PERSONS.FAMILY ELSE "").
                     END.                       
                     LC_Work = "PIN: " + TRIM(STRING(ARRHES.PIN,">>>>>>>>>9")) + " " + LC_PINDESC.    
                     IF ARRHES.PRODUCT <> "" AND ARRHES.PRODUCT <> "XTR" THEN DO:
                        FIND PRODUCT WHERE PRODUCT.PRODUCT = ARRHES.PRODUCT NO-LOCK NO-ERROR.
                        IF AVAILABLE PRODUCT THEN DO:
                           LC_WORK = LC_WORK + " Prod:" + ARRHES.PRODUCT + " " + PRODUCT.Prod_Desc.
                        END.
                     END.
                 END.
                ELSE IF UNPAID.ReferCode = "RSP#" THEN DO:
                      LC_Work = UNPAID.PRODUCT + "/" + TRIM((STRING(UNPAID.POLICY_NO,">>>>>>>>>9"))) 
                                + " From " + STRING(UNPAID.DueDate,"99/99/9999").

                   END.
                ELSE IF CODES.ENG_SHORT = "POLCOM" OR CODES.ENG_SHORT = "SUBFYL" OR UNPAID.REFERCODE = "DUE#" THEN DO:
                   FIND POLCOM WHERE POLCOM.POL_SERNO = UNPAID.ReferNo NO-LOCK NO-ERROR.
                   IF NOT AVAILABLE POLCOM THEN DO:
                      LC_WORK = "** POLCOM Record Not Found **".
                   END.
                   ELSE DO:
                   IF POLCOM.EXPIRY = ? THEN 
                                        LC_EXPIRY = "". 
                      ELSE 
                                        LC_EXPIRY = " To " + STRING(POLCOM.EXPIRY,"99/99/9999").
/*                   ASSIGN LC_Work  = POLCOM.PRODUCT + "/" + TRIM((STRING(POLCOM.POLICY_NO,">>>>>>>>>9"))) +
                                      " From " + STRING(POLCOM.INCEPTION,"99/99/9999") + LC_EXPIRY.*/
                   IF POLCOM.ENDORS_NO = 0 THEN DO:
                      ASSIGN LC_Work  = POLCOM.PRODUCT + "/" + TRIM((STRING(POLCOM.POLICY_NO,">>>>>>>>>9"))) +
                                           " From " + STRING(POLCOM.INCEPTION,"99/99/9999") + LC_EXPIRY.
                      END.
                      ELSE DO:
                         ASSIGN LC_WORK = STRING(TRUNCATE(POLCOM.POLICY_SEQ / 100,0) + 1,">9") + "-" + 
                                          SUBSTRING(STRING(POLCOM.POLICY_SEQ,"9999"),3,2)
                                LC_Work = POLCOM.PRODUCT + "/" + TRIM((STRING(POLCOM.POLICY_NO,">>>>>>>>>9"))) + "-" + LC_Work +
                                          " From " + STRING(POLCOM.EndInception,"99/99/9999") + LC_EXPIRY.

                      END.
                   END.
                   END.
/*                   ELSE 
 *                       LC_WORK = "** POLCOM Record Not Found **".
 *                 END.              */
                
                ELSE IF UNPAID.REFERCODE = "MCR#" OR UNPAID.REFERCODE = "MDR#" THEN DO:
                   LC_INVTYPE = STRING((UNPAID.REFERCODE = "MCR#") ,"P/R").
                   FIND INVOICES WHERE INVOICES.InvType  = LC_INVTYPE 
                                   AND INVOICES.SerialNo = UNPAID.Serialno NO-LOCK NO-ERROR.
                   IF AVAILABLE INVOICES THEN DO:
                      FIND CODES WHERE CODES.TBL_NAME = "_INV-REFER-" + LC_INVTYPE 
                                   AND CODES.CODE     = INVOICES.ReferCode NO-LOCK NO-ERROR.
                      IF NOT AVAILABLE CODES THEN DO:
                         ASSIGN LC_WORK = "** CODES Record Not Found".
                         END.
                      ELSE DO:
                         ASSIGN LC_WORK = "INV. " + TRIM(INVOICES.Reference) + "-" + CODES.Eng_Full.    
                      END.             
                   END.                
                   ELSE DO: 
                        ASSIGN LC_WORK = "** INVOICES Record Not Found".
                   END.
                END.
              END.
              RUN CreateDocDet("2-DET", "STL", I, LC_TITLE, LC_WORK, B-CUR.Cur_Short, LC_DBT, LC_CRD,
                               LC_REF).   
              LI_LINES = LI_LINES + 1.                 
           END.
        END.   

        IF LAST-OF(CFLOWDET.CFDocNo) THEN DO:
            /*HEADER*/           
            ASSIGN I = 0.
            IF CFLOWTRN.CFMODE = "A" THEN DO :
               LC_STR = "To".
               IF CFLOWTRN.CFTYPE <> "I" THEN ASSIGN LC_NAME = "C R E D I T   N O T E" LI_FLAG = 0.
               ELSE ASSIGN LC_NAME = "D E B I T   N O T E" LI_FLAG = 1.
            END.
            ELSE DO:
                IF CFLOWTRN.CFTYPE = "O" THEN ASSIGN LC_NAME = "P A Y M E N T   V O U C H E R" LC_STR = "Paid To".
/* UPDATE ON 13/03/2002 */
                ELSE IF CFLOWTRN.CFMode = "L" THEN ASSIGN LC_NAME = "C R E D I T   N O T E" LC_STR = "To" LI_FLAG = 0.
                ELSE ASSIGN LC_NAME = "O F F I C I A L   R E C E I P T" LC_STR = "Received from".            
             END.
    
            IF CFLOWTRN.PIN > 0 THEN DO:    
               FIND PERSONS WHERE PERSONS.PIN = CFLOWTRN.PIN NO-LOCK NO-ERROR. 
               IF NOT AVAILABLE PERSONS THEN 
                  ASSIGN LC_PINDESC = "** PERSONS Record Not Found **".
               ELSE DO:
                  ASSIGN LC_PINDESC = PERSONS.Per_Title + " " + PERSONS.FIRSTNAME + " ".
                  IF PERSONS.FATHER <> "" THEN LC_PINDESC = LC_PINDESC + SUBSTRING(PERSONS.FATHER,1,1) + ". ".
                  ASSIGN LC_PINDESC = LC_PINDESC + PERSONS.FAMILY.
               END.                       
            END.   
            ELSE IF AVAILABLE CFLOWDET THEN LC_PINDESC = CFLOWDET.DRAWER.
    
            ASSIGN LD_AMNT = ABSOLUTE(CFLOWTRN.OCAMOUNT)
                 LC_STRING = "We have to advise a " +
                             (IF LI_Flag = 0 THEN "CREDIT" ELSE "DEBIT") +
                             " to your account as hereunder".
            
            IF LI_FLAG = 0 OR LI_FLAG = 1 THEN LC_SHORT = "Amount".
            ELSE ASSIGN LC_SHORT = "The sum of" LC_STRING = "".
  
            RUN lib\DecToWrd.P(LD_AMNT, OUTPUT LC_WORDING).
            LC_WORDING = "ONLY " + CAPS(LC_WORDING) + " " + CAPS(CURRENCY.Cur_Desc).
            IF LENGTH(LC_WORDING) > LI_Length THEN DO:
                RUN lib\StringCut.p (LI_Length , INPUT-OUTPUT LC_Wording).
                ASSIGN LC_WORDING1 = ENTRY(1, LC_WORDING, "|")
                       LC_WORDING2 = ENTRY(2, LC_WORDING, "|").
            END.
            ELSE DO :
                 ASSIGN LC_WORDING1 = LC_WORDING
                        LC_WORDING2 = "".                   
            END.
                 
            ASSIGN LC_Work    = STRING(CFLOWDET.CFDocNo,"99999999999")
                   LI_Station = INTEGER(SUBSTR(LC_Work,1,4))
                   LI_DocNo   = INTEGER(SUBSTR(LC_Work,5))
                   LC_CheckNo = (IF CFLOWTRN.CFMODE = "K" AND CFLOWTRN.CFTYPE = "O" THEN CFLOWDET.ChkNo ELSE "").
                
            FIND FIRST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(CFLOWDET.CFYear,"9999") 
                                  AND GLDOCHDR.Station_No  = LI_Station 
                                  AND GLDOCHDR.Doc_No      = LI_DocNo NO-LOCK NO-ERROR.
            
            IF AVAILABLE GLDOCHDR THEN
               ASSIGN   LC_DESC = REPLACE(GLDOCHDR.Doc_Desc,CHR(13)," ")
                        LC_DESC = REPLACE(LC_Desc,CHR(10),"")
                        LC_REF  = GLDOCHDR.Fiscal_Year + "/" +
                                  STRING(GLDOCHDR.Station_No,"9999") + "-" +
                                  STRING(GLDOCHDR.Doc_No,"9999999").
            ELSE ASSIGN LC_DESC = "".   
            ASSIGN LC_Name = (IF GLDOCHDR.Reversed THEN "REVERSED " ELSE "") + LC_Name.
            LC_DRAWER = REPLACE(CFLOWDET.Drawer, "|", "/").
    
            LC_BR = "".
            FIND STATIONS WHERE STATIONS.Stno = string(LI_Station,"9999") NO-LOCK NO-ERROR.
            IF AVAILABLE STATIONS THEN DO:
               FIND AGENCY WHERE AGENCY.AgencyNo = STATIONS.AgencyNo NO-LOCK NO-ERROR.
               IF AVAILABLE AGENCY THEN ASSIGN LC_BR = AGENCY.AgencyName.
            END.
            
    /*        CFLOWTR.PIN CFLOWTRN.PIN_SEQ                      
            STRING(CFLOWDET.ChkDate, "99/99/9999").*/
            CASE CFLOWTRN.CFMODE : 
               WHEN "C" THEN ASSIGN LC_PAYMODE = "Cash" LC_DRAWER = "".
               WHEN "K" THEN ASSIGN LC_PAYMODE = "Check" LC_DRAWER = "Drawer: " + LC_Drawer.
               WHEN "T" THEN ASSIGN LC_PAYMODE = "Transfer" LC_DRAWER = "".
               WHEN "A" THEN ASSIGN LC_PAYMODE = "In Account" LC_DRAWER = "".
               WHEN "L" THEN ASSIGN LC_PAYMODE = "Clearing" LC_DRAWER = "".                
            END CASE.             
            ASSIGN LC_BANK = ""
                   LC_EXP  = "".
                                 
            IF CFLOWTRN.CFmode = "K" THEN DO:               
               FIND PERSONS WHERE PERSONS.PIN = CFLOWDET.drawee NO-LOCK NO-ERROR.
               ASSIGN LC_Bank  = " ".
               IF Cflowdet.chkno <> "" THEN 
                  LC_EXP = "Bank: " + (IF AVAILABLE PERSONS 
                           THEN REPLACE(PERSONS.FirstName, "|", "/")
                           ELSE "") + " Check no: " + cflowdet.chkno + " " .
               IF DAY(cflowdet.valuedate) > 0  THEN 
                  LC_EXP = LC_EXP + "date: " + string(cflowdet.valuedate, "99/99/9999").
               ELSE IF DAY(CFLOWDET.CHKDATE) > 0 THEN
                       LC_EXP = LC_EXP + "date: " + string(CFLOWDET.ChkDate, "99/99/9999").   
            END.
            if cflowdet.cfmode = "C" then do :
                if length(cflowdet.signedby) > 0 then lc_EXP = "Bills: " + Cflowdet.signedby.
            end.
            
            IF CFLOWTRN.Pin_Seq <> 0 THEN 
               LC_ACC = "Account: " + trim(string(cflowtrn.pin,">>>>>>>9")) + "-" + string(cflowtrn.pin_seq,"99").

            RUN CreateDocDet("1-UP", "A000", 1, LC_REF, LC_BR, LC_NAME, LC_CheckNo, 
                                                STRING(GLDOCHDR.Doc_Date,"99-99-9999"),LC_STRING).   
            RUN CreateDocDet("1-UP", "A000", 2, CURRENCY.Cur_Short, STRING(LD_AMNT,">>>>,>>>,>>9.99"), LC_PAYMODE, 
                                                LC_ACC, LC_STR, LC_PinDesc).   
            RUN CreateDocDet("1-UP", "A000", 3, LC_DESC, CFLOWDET.ChkNo, STRING(LD_AMNT,">>>>,>>>,>>9.99"), 
                                                STRING(LI_LINES), "", "").                                       

            RUN CreateDocDet("3-DOWN", "X000", 1, LC_SHORT, REPLACE(LC_WORDING,"|", " "), STRING(LD_DBT,">>>>,>>>,>>9.99"), 
                                                STRING(LD_CDT,">>>>,>>>,>>9.99"), "", "").                                       
            RUN CreateDocDet("3-DOWN", "X000", 2, LC_DRAWER, LC_BANK, LC_EXP, 
                                                "", "", "").                                       

            RUN CreateDocDet("4-FOOTER", "FTR", 1, STRING(LD_AMNT,"****,***,**9.99"), LC_PinDesc, LC_WORDING1, 
                                                LC_WORDING2, "BEIRUT", STRING(GLDOCHDR.Doc_Date,"99-99-9999")).                 
            ASSIGN LD_DBT  = 0 LD_CDT  = 0.
        END.
        
    END. /* cflowdet */
    
END PROCEDURE.

PROCEDURE CreateDocDet:
DEF INPUT  PARAMETER PC_Section  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_DetType  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_SeqNo    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Field1   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field2   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field3   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field4   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field5   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field6   AS CHAR NO-UNDO.

   CREATE T-DOCDET.
   ASSIGN T-DOCDET.DocType     = "CK"
          T-DOCDET.Pol_SerNo   = LI_Stno
          T-DOCDET.Sub_SerNo   = CFLOWDET.CFDocNo /*INTEGER(SUBSTRING(STRING(CFLOWDET.CFYear,"9999"),3,2) 
                                       + STRING(CFLOWDET.CFDocNo,"999999999"))*/
          T-DOCDET.Det_Section = PC_Section
          T-DOCDET.Det_Seq     = PI_SeqNo
          T-DOCDET.Det_Type    = PC_DetType
          T-DOCDET.Det_Fld1    = PC_Field1
          T-DOCDET.Det_Fld2    = PC_Field2
          T-DOCDET.Det_Fld3    = PC_Field3
          T-DOCDET.Det_Fld4    = PC_Field4
          T-DOCDET.Det_Fld5    = PC_Field5
          T-DOCDET.Det_Fld6    = PC_Field6.
RETURN "".
END PROCEDURE.

PROCEDURE CopyDocDet:
   FOR EACH T-DOCDET NO-LOCK:
       CREATE DOCDET.
       BUFFER-COPY T-DOCDET
                TO   DOCDET.
   END.

   /* DUMP FOR TESTING */
   IF GL_Develop THEN DO:
      OUTPUT STREAM X-STREAM TO VALUE(GC_Dir + "DocDetK.d").
      FOR EACH T-DOCDET NO-LOCK:
          EXPORT STREAM X-STREAM T-DOCDET.
      END.
      OUTPUT STREAM X-STREAM CLOSE.
   END.
   
RETURN "".
END PROCEDURE.

PROCEDURE CleanDocDet:
   FOR EACH DOCDET WHERE DOCDET.DocType     = "CK"
                     AND DOCDET.Pol_SerNo   = LI_Stno NO-LOCK:
       FIND B-DOCDET WHERE RECID(B-DOCDET) = RECID(DOCDET) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE B-DOCDET THEN DO:
          DELETE B-DOCDET.
       END.
       ELSE DO:
          IF LL_Before THEN DO:
             MESSAGE "Could Not Clean Checks of Station" LI_Stno SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
       END.
   END.
RETURN "".
END PROCEDURE.
