/********************************************************************************************************/ 
/*   Author R.Kouzoudjian                                     */
/*   Date August 22, 2006                                     */
/*                                                            */
/*   This .p IS used ==> insur\prod\alp\transactions\SOPTRN.W */
/********************************************************************************************************/   
{incl\sysvar.i}
{INCL\DQ-LOOKUP.I}
{incl\getprog.i}
/*********************************************************************************************************/
DEF         PARAMETER BUFFER B-Polcom   FOR Polcom.
DEF INPUT   PARAMETER        ld_prvAnv      AS DATE  NO-UNDO.
DEF INPUT   PARAMETER        ld_AnvDate     AS DATE  NO-UNDO.
DEF INPUT   PARAMETER        LC_option      AS CHAR  NO-UNDO.
DEF INPUT   PARAMETER        PI_SerialNo    AS INT   NO-UNDO.

/************************** Variables for Report *********************************************************/
/* characters */
DEF VAR LC_RepLib           AS CHAR NO-UNDO.
DEF VAR LC_RepName          AS CHAR NO-UNDO.
DEF VAR LC_Filter           AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType       AS CHAR NO-UNDO.
DEF VAR LC_Title            AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters  AS CHAR NO-UNDO.
DEF VAR LC_TYPFLTR          AS CHAR NO-UNDO.
DEF VAR LC_DELM             AS CHAR INIT "^" NO-UNDO.
DEF VAR LC_TransUNITS       AS CHAR INIT "-|-|-|-|-|-|-|-|-|-|-|" NO-UNDO. /* "A,E,B,W,P,T,M,R,D,O,U" */
DEF VAR LC_FundCurrency     AS CHAR NO-UNDO.                    /* holds in it Currency for the Fund Type A */
DEF VAR LC_Control          AS CHAR NO-UNDO.                    /* holds in it a value which informs which button was pressed from the form */
/*DEF VAR LC_detSection       AS CHAR INIT "A" NO-UNDO.*/
DEF VAR LC_detSection       AS CHAR INIT "A" NO-UNDO.
DEF VAR LC_PolStr           AS CHAR NO-UNDO.
DEF VAR LC_payFrq           AS CHAR NO-UNDO.
DEF VAR LC_payType          AS CHAR NO-UNDO.
DEF VAR LC_TransPurchase    AS CHAR INIT "-|-|-|-|-|-|-|-|-|-|-|" NO-UNDO. /*request 6486 & 6485 */
/*DEF VAR LI_FndCounter       AS INT  NO-UNDO.*/
DEF VAR Li_FndLine          AS INT INIT 5 NO-UNDO.
/* integers */
DEF VAR LI_Copies           AS INT  NO-UNDO.
DEF VAR LI_DocdetSec        AS INT  NO-UNDO.
DEF VAR LI_Z                AS INT  NO-UNDO.
DEF VAR LI_Records          AS INT  NO-UNDO.
DEF VAR li_counter          AS INT  NO-UNDO.
/* Logic */
DEF VAR LL_FlagInc          AS LOG INIT TRUE NO-UNDO.

/* Date */
DEF VAR LD_temp-Date        AS DATE NO-UNDO.


DEF BUFFER b-alpdocdet FOR alpdocdet.
DEF BUFFER BB-POLCOM   FOR Polcom. /*RS*/

/********************************************************************************************************/
    FIND LAST BB-polcom WHERE BB-POLCOM.Rec_Type    = "2"   
                          AND BB-POLCOM.Product     = B-POLCOM.Product       
                          AND BB-POLCOM.Policy_No   = B-POLCOM.Policy_No        NO-LOCK NO-ERROR.

    ASSIGN  LC_PolStr       = B-Polcom.product + "/" + TRIM(STRING(B-polcom.und_yr,"9999")) + "/" + TRIM(string(B-polcom.policy_no,">>>>>>>9")) 
            LC_payFrq       = IF LC_Control <> "SU" AND AVAIL(BB-polcom) THEN BB-POLCOM.Pay_Frq ELSE  B-POLCOM.Pay_Frq /*RS*/
            LD_temp-Date    = TODAY
            LC_Control      = substr(LC_option,1,2).

    /*IF LC_Control <> "SU" THEN DO:
        CASE LC_payFrq :
           WHEN "S" THEN  RUN lib\SubMth.p (INPUT-OUTPUT LD_AnvDate, 1).
           WHEN "M" THEN  RUN lib\SubMth.p (INPUT-OUTPUT LD_AnvDate, 1).
           WHEN "Q" THEN  RUN lib\SubMth.p (INPUT-OUTPUT LD_AnvDate, 3).
           WHEN "H" THEN  RUN lib\SubMth.p (INPUT-OUTPUT LD_AnvDate, 6).
           WHEN "Y" THEN  RUN lib\SubMth.p (INPUT-OUTPUT LD_AnvDate, 12).
        END. 
    END.*/

    CASE LC_payFrq :
       WHEN "S" THEN ASSIGN LC_payFrq = "Single premium".
       WHEN "M" THEN ASSIGN LC_payFrq = "Monthly premium".
       WHEN "Q" THEN ASSIGN LC_payFrq = "Quarterly premium".
       WHEN "H" THEN ASSIGN LC_payFrq = "Half Yearly premium".
       WHEN "Y" THEN ASSIGN LC_payFrq = "Yearly premium".
    END.

    ASSIGN LI_Z          = 0
           LI_Records    = 0.
           /*LI_FndCounter = 0.*/

    
    IF LC_Control = "SU" THEN DO:
        /*ld_prvAnv  = B-POLCOM.EndInception. request 6486*/
   
        FOR EACH docdet WHERE DOCDET.DocType  = "SU-" + gc_station:
        DELETE docdet.
        END.
        FOR EACH alpdocdet WHERE alpDOCDET.alpDocType  = "SU-" + gc_station:
        DELETE alpdocdet.
        END.
          
        CREATE  DOCDET.
        ASSIGN  DOCDET.DocType     = "SU-" + GC_STATION /*LC_station*/
                DOCDET.Pol_SerNo   = B-POLCOM.Pol_SerNo
                DOCDET.Sub_SerNo   = 0
                DOCDET.Det_Section = "B" /*LC_detSection*/
                DOCDET.Det_type    = ""
                DOCDET.Det_Seq     = 0
                DOCDET.Det_Fld1    = string(ld_prvAnv,"99/99/9999") + LC_DELM 
                DOCDET.Det_Fld2    = B-POLCOM.PolicyName + LC_DELM + LC_PolStr + LC_DELM + "" + LC_DELM        
                DOCDET.Det_Fld7    = STRING(TODAY,"99/99/9999") + LC_DELM.
    END.

    FOR EACH SUBFYL WHERE SUBFYL.Product     = B-Polcom.Product
                      AND SUBFYL.Policy_no   = B-Polcom.Policy_no 
                      AND SUBFYL.Inception  >= ld_prvAnv
                     /* AND SUBFYL.Inception  <= ld_AnvDate NO-LOCK,*/
                     AND (IF LC_Control = "SU"  THEN SUBFYL.Inception  <= ld_AnvDate ELSE SUBFYL.SUB_SERNO  <= PI_SerialNo) /*FOR req 9089*/    NO-LOCK,
        EACH UNPAID WHERE UNPAID.ReferCode  = "POL#"
                      AND UNPAID.SerialNo   = SUBFYL.Sub_SerNo NO-LOCK,
        EACH Ordtrn WHERE OrdTrn.ReferCode  = UNPAID.ReferCode
                      AND OrdTrn.SerialNo   = UNPAID.SerialNo 
                      AND OrdTrn.PIN        = B-Polcom.PIN NO-LOCK,
        EACH Funds  WHERE FUNDS.FundCode    = ORDTRN.FundCode
                      AND FUNDS.FundType    <> "3" NO-LOCK BREAK BY OrdTrn.SerialNo: 
        /*ASSIGN LI_FndCounter = LI_FndCounter + 1.*/
        CASE funds.offfundcode :
                   WHEN "A" OR WHEN "" 
                       THEN ASSIGN entry(1,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit)) /*the unit was rounded to 3 then canceled by request#9829*/
                                   ENTRY(1,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).                     
                   WHEN "E"                                      
                       THEN ASSIGN entry(2,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(2,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "B"                                      
                       THEN ASSIGN entry(3,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(3,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "W"                                      
                       THEN ASSIGN entry(4,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(4,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "P"                                      
                       THEN ASSIGN entry(5,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(5,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "T"                                      
                       THEN ASSIGN entry(6,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(6,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "M"                                      
                       THEN ASSIGN entry(7,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(7,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "R"                                      
                       THEN ASSIGN entry(8,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(8,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "D"                                      
                       THEN ASSIGN entry(9,LC_TransUNITS,"|")     = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(9,LC_TransPurchase,"|")  = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "O" 
                       THEN ASSIGN entry(10,LC_TransUNITS,"|")    = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(10,LC_TransPurchase,"|") = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
                   WHEN "U" 
                       THEN ASSIGN entry(11,LC_TransUNITS,"|")    = (IF FUNDS.FundType = "1" THEN string(ORDTRN.OrdTrn_value) ELSE string(ORDTRN.OrdTrn_Unit))
                                   ENTRY(11,LC_TransPurchase,"|") = (IF FUNDS.FundType = "1" THEN "-" ELSE string(round(ORDTRN.OrdTrn_Rate,3))).
        END CASE.
        IF LAST-OF(OrdTrn.SerialNo) THEN DO:
           RUN SAVE-ALPDOCDET.
           ASSIGN LC_TransUNITS    = "-|-|-|-|-|-|-|-|-|-|-|"
                  LC_TransPurchase = "-|-|-|-|-|-|-|-|-|-|-|". 
        END.
    END. 
    
    /* This Docdet field is used in order to save in it  the currency */
    IF LC_Control = "SU" THEN DO:
        FIND currency WHERE currency.cur_code = B-polcom.cur_code NO-LOCK NO-ERROR.
        IF AVAIL(currency) THEN DO:
            ASSIGN LC_FundCurrency = "(" + CURRENCY.Cur_Short + ")"
                   DOCDET.Det_Fld2 = DOCDET.Det_Fld2 + LC_FundCurrency  +  LC_DELM.
        END.
    END.

    
    /*RELEASE DOCDET.*/
    /* Sending DOCDET to report */
    IF LC_Control = "SU" THEN DO:
        FIND FIRST DOCDET WHERE DOCDET.DocType = "SU-" + GC_STATION NO-LOCK NO-ERROR.
        IF NOT AVAILABLE DOCDET THEN DO:
            MESSAGE "Nothing To Print!".
            RETURN "".
        END.
        ASSIGN  LC_TYPFLTR = "SU-" + GC_STATION
                LC_RepLib  = "INSUR\LETTERS\SNA\Letters.prl"
                LC_RepName = "SU"
                LC_Title   = "Statement of Units"
                LC_OtherParameters = ""
                LI_Copies = 0  
                LC_FilterType = "O"
                LC_Filter = "DOCDET.DocType = '" + LC_TYPFLTR + "'" .
        
        RUN util\r-print.w (LC_RepLib, 
                            LC_RepName, 
                            LC_Title, 
                            LC_FilterType, 
                            LC_Filter, 
                            LC_OtherParameters, 
                            LI_Copies).
    END.

/************************************************ PROCEDURES ********************************************/
PROCEDURE SAVE-ALPDOCDET:

    ASSIGN LD_temp-Date = SUBFYL.Inception .

    IF ENTRY(3,ORDTRN.Acc_Key,"/") <> "BST" THEN DO:
        ASSIGN LI_Z = LI_Z + 1
               LI_Records = LI_Records + 1.
        ASSIGN LC_payType = "PRM:  ".
        /* request 6486 & 6485 
        CASE LI_Z:
            WHEN 1 THEN ASSIGN LC_payType = STRING(LI_Z) + "st" + " " + LC_payFrq.
            WHEN 2 THEN ASSIGN LC_payType = string(LI_Z) + "nd" + " " + LC_payFrq.
            WHEN 3 THEN ASSIGN LC_payType = STRING(LI_Z) + "rd" + " " + LC_payFrq.
            OTHERWISE ASSIGN LC_payType = STRING(LI_Z) + "th" + " " + LC_payFrq.
        END CASE.
        */
    END.
    ELSE DO:
        IF ENTRY(3,ORDTRN.Acc_Key,"/") = "BST" THEN ASSIGN LC_payType = "BST:  ".
        ELSE DO:
            FIND codes WHERE CODES.Tbl_Name = "ORdTYPE_STATUS" 
                         AND codes.code     = ENTRY(1,ORDTRN.OrdTrn_type,"-") NO-LOCK NO-ERROR.  
            ASSIGN LC_payType = (IF AVAIL Codes THEN CODES.eng_full ELSE "Unknown").
        END.
        ASSIGN LI_Records = LI_Records + 1.
    END.
    
    FIND LAST b-alpdocdet WHERE b-alpDOCDET.alpDocType     = LC_option    
                           AND  b-alpdocdet.alpPol_Serno   = B-POLCOM.Pol_SerNo  
                           AND  b-alpDOCDET.alpSub_SerNo   = 0   
                           AND  b-alpdocdet.alpDet_Section = LC_detSection NO-LOCK NO-ERROR.
    IF AVAILABLE b-alpdocdet THEN ASSIGN li_counter = b-alpdocdet.alpDet_seq + 1.
                             ELSE ASSIGN li_counter = 1.
    CREATE  alpdocdet.
    ASSIGN  alpDOCDET.alpDocType     = LC_option    
            alpdocdet.alpPol_Serno   = B-POLCOM.Pol_SerNo  
            alpDOCDET.alpSub_SerNo   = 0   
            alpdocdet.alpDet_Section = "B" /*LC_detSection*/
            alpdocdet.alpDet_seq     = 1 /*li_counter  */
            alpdocdet.alpdet_fld1    = LC_payType + LC_DELM + string(LD_temp-Date,"99/99/9999")
            alpdocdet.alpdet_fld2    = LC_TransUNITS + LC_DELM + string(LI_Records)
            alpdocdet.alpdet_fld3    = LC_TransPurchase + LC_DELM + string(ld_AnvDate,"99/99/9999")
            alpdocdet.alpdet_fld4    = "A1" + LC_DELM. /*LC_detSection.*/
    RELEASE alpdocdet.
    
    CREATE  alpdocdet.
    ASSIGN  alpDOCDET.alpDocType     = LC_option    
            alpdocdet.alpPol_Serno   = B-POLCOM.Pol_SerNo  
            alpDOCDET.alpSub_SerNo   = 0   
            alpdocdet.alpDet_Section = "B1" /*LC_detSection*/
            alpdocdet.alpDet_seq     = 2 /*li_counter + 1*/
            alpdocdet.alpdet_fld1    = LC_payType + LC_DELM + string(LD_temp-Date,"99/99/9999")
            alpdocdet.alpdet_fld2    = LC_TransUNITS + LC_DELM + string(LI_Records + 100)
            alpdocdet.alpdet_fld3    = LC_TransPurchase + LC_DELM + string(ld_AnvDate,"99/99/9999")
            alpdocdet.alpdet_fld4    = "A2" + LC_DELM. /*LC_detSection.*/
    RELEASE alpdocdet.
    
END.

/********************************************************************************************************/
          
RETURN "".



