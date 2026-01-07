/* -----------------------------------------------------------
  Purpose:     CREATE ORDER FOR LOAN FUND.
  PARAMETERS:  INPUT :  POLSERNO 
                        AMOUNT 
                        PC_TYPE    C=Check - P=Process
                        PC_FNDOPT  A=APL  - L=Loan
               OUTPUT: PL_CHECK  
-------------------------------------------------------------*/

DEFINE INPUT PARAMETER  pi_polserno  AS INT  NO-UNDO.
DEFINE INPUT PARAMETER  PD_AMNT      AS DEC  NO-UNDO.
DEFINE INPUT PARAMETER  PC_TYPE      AS CHAR NO-UNDO.
DEFINE INPUT PARAMETER  PC_FNDOPT    AS CHAR NO-UNDO.
DEFINE OUTPUT PARAMETER PL_CHECK     AS LOG  NO-UNDO.

DEF VAR LD_ToDate       AS DATE  NO-UNDO.
DEF VAR LC_acc          AS CHAR  NO-UNDO.
DEF VAR li_pin          AS INT   NO-UNDO.
DEF VAR ld_work         AS DEC   NO-UNDO.
DEF VAR LL_CHECK        AS LOG   NO-UNDO.
DEF VAR Li_FLTSEQ       AS INT   NO-UNDO.
DEF VAR LC_CUR          AS CHAR  NO-UNDO.
DEF VAR PI_COEF         AS DEC   NO-UNDO.
DEF VAR PC_LIST         AS CHAR  NO-UNDO.
DEF VAR PC_VALUE        AS CHAR  NO-UNDO.
DEF VAR LC_FUND         AS CHAR  NO-UNDO.
DEF VAR ld_vdate        AS DATE  NO-UNDO.
DEF VAR LD_THRSHOLD     AS DEC   NO-UNDO.
DEF VAR LC_msg          AS CHAR  NO-UNDO.
DEF VAR LD_TOTVALUE     AS DEC   NO-UNDO.
DEF VAR LD_TOTLOAN      AS DEC   NO-UNDO.
DEF VAR li_pos          AS INT   NO-UNDO.
DEF VAR ld_amount       AS DEC  NO-UNDO.
DEF VAR LC_PRDALP       AS CHAR NO-UNDO.
DEF VAR LC_work         AS CHAR NO-UNDO.
DEF VAR LC_ACCKEYTYP    AS CHAR NO-UNDO.

{incl\sysvar.i}
{insur\funds\placeorder.i "new"}

ASSIGN LD_ToDate   = TODAY
       ld_vdate    = TODAY
       PI_COEF     = 3
       ld_thrshold = 70
       LC_msg      ="".
 
FIND polcom WHERE polcom.pol_serno =  pi_polserno  NO-LOCK NO-ERROR.
IF NOT AVAILABLE polcom THEN DO:
    RETURN "Polcom Record Not Available!".
END.
FIND product WHERE product.product = polcom.product NO-LOCK NO-ERROR.
IF AVAILABLE product AND NOT PRODUCT.ALProduct THEN RETURN "".
ASSIGN LC_acc      = trim(polcom.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/"
       li_pin      = polcom.pin 
       LC_CUR      = POLCOM.Cur_Code.

RUN INSUR\PROD\GETFLEETPRD.p (BUFFER POLCOM, OUTPUT LC_PRDALP,OUTPUT LI_FLTSEQ).
IF RETURN-VALUE <> "" THEN DO:
   RETURN "Can Not Find Fleet Record !" .
END.

run insur\prod\ALPGETSTR.p (LC_PRDALP,LI_FLTSEQ,"LoanCoefficient",polcom.cur_code,output lc_work).
pi_coef = INT(LC_work).
run insur\prod\ALPGETSTR.p (LC_PRDALP,LI_FLTSEQ,"LoanThreshold",polcom.cur_code,output lc_work).
ld_thrshold = DEC(LC_work).


RUN INSUR\FUNDS\GETCASHVALUE.P(LI_PIN,LC_ACC,LD_ToDate,POLCOM.CUR_CODE + "|!3,*|N|Y",OUTPUT PC_LIST,OUTPUT PC_VALUE).
IF RETURN-VALUE <> "" THEN RETURN "Could not get the Contract Cash Value!".
LD_TOTVALUE = INT(PC_VALUE).
RUN INSUR\FUNDS\GETCASHVALUE.P(LI_PIN,LC_ACC,LD_ToDate,POLCOM.CUR_CODE + "|1|Y|N",OUTPUT PC_LIST,OUTPUT PC_VALUE).
IF RETURN-VALUE <> "" THEN RETURN "Could not get the Contract Loan Value!".
/********************* THRESHOLD TEST ****************************/
ASSIGN LD_TOTLOAN  = (ABS(INT(PC_VALUE)) + ABS(PD_AMNT)) .
/*
       li_pos = LOOKUP(LC_cur,pc_list).
IF li_pos > 0 THEN
    LD_TOTVALUE = dec(ENTRY(li_pos,entry(1,pc_value,"|"))) .
    */
IF LD_TOTLOAN <=  (LD_TOTVALUE * (LD_THRSHOLD / 100)) THEN ASSIGN PL_CHECK = TRUE.
ELSE do:
    ASSIGN pl_check = FALSE                    .
           LC_msg   = "Cannot Generate Loan ! Amount is beyound Threshold." + CHR(10).
END.
/********************END OF THRESHOLD TEST***********************/
/********************cOEFFICIENT TEST **********************/
IF PC_FNDOPT = "A" AND pl_check THEN DO:
   IF ld_Totvalue >= (PD_AMNT * PI_COEF) THEN ASSIGN PL_CHECK = TRUE.
   ELSE do:
       ASSIGN pl_check = FALSE
              LC_msg   = lc_msg + "Cannot Generate Loan! Insufficient Cash Value." .
   END.
END.
/********************END OF TEST***********************/
 
IF PC_TYPE = "C" OR NOT PL_CHECK  THEN RETURN lc_msg. /* if type = "check" then return */

FOR EACH Placeorder:
    DELETE Placeorder.
END.

RUN INSUR\FUNDS\GET_GL_FUND.P(LC_PRDALP,Li_FLTSEQ,LC_CUR, OUTPUT LC_FUND).
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

LC_ACCKEYTYP = "LOAN".
RUN Lib\GetOrderKey.p (INPUT-OUTPUT LC_ACCKEYTYP,OUTPUT LC_work).


PLC_ORD:
DO TRANSACTION
    ON ERROR  UNDO, RETURN "Error in Placing Order!"
    ON ENDKEY UNDO, RETURN "Error in Placing Order!"
    ON STOP   UNDO, RETURN "Error in Placing Order!"
    ON QUIT   UNDO, RETURN "Error in Placing Order!":

    CREATE  PLACEORDER.
    ASSIGN  PLORD_DATE         = LD_ToDate                       /* Date Order Placed */
            PLORD_ACCKEY       = LC_ACC + LC_ACCKEYTYP           /* Account */                                                                                             
            PLORD_ACCCUR       = LC_CUR                          /* Account Cur_Code */                                                                                    
            PLORD_PIN          = LI_PIN                          /* PIN - Exists Account <> "" */                                                                          
            PLORD_PRODUCT      = LC_PRDALP                       /* Product (Optional) */                                                                                  
            PLORD_PRODSTR      = Li_FLTSEQ                       /* Strategy# (Optional) */                                                                                
            PLORD_TRNSTYP      = "5"                             /* 1=Premium Setl, 2=Mgt.Fees, 3=Switching,4=Risk Premium, 5=Surrunder */                              
            PLORD_DETTRNSACT   = "S"                             /* S=Sale, P=Purchase */                                                                                  
            PLORD_LIBELE       = "Loan Transaction "             /* Libelle */ 
            PLORD_OPDATE       = ld_vdate                        /* Payment Date */                                                                                        
            PLORD_OPDATEFIX    = "N"                             /* Yes To force Value Date to Payment Date */                                                             
            PLORD_AMOUNT       = ABS(PD_AMNT)                    /* Amount (if Purchase) */                                                                                
            PLORD_AMTCUR       = LC_CUR                          /* Amount Cur_Code */                                                                                  
            PLORD_UNITS        = 0                               /* #Units (if NOT Purchase) */                                                                            
            PLORD_FUNDS        = LC_FUND                         /* FundCodes CSL */                                                                                    
            PLORD_FUNDPCT      = "100|"                          /* FundPct CSL */                                                                                         
            PLORD_FEESADJ      = 0                               /* Fees Adjustment structure% */                                                                          
            PLORD_NOFEES       = FALSE                           /* Do not consider Fees and commissions  */                                                               
            PLORD_REFER        = ""                              /* Reference code */                                                                                      
            PLORD_Serial       = 0                               /* Serial Number as Subserno  */                                                                          
            PLORD_ALT_ACCKEY   = ""                              /* Alternate Account */                                                                                   
            PLORD_FISCAL       = ""                              /* Returned Fiscal_Year */                                                                                
            PLORD_STATION      = ""                              /* Returned Station# */                                                                                   
            PLORD_ORDNO        = 0 .                             /* Returned Order# */  

     RUN insur\funds\placeorder.p.
     IF RETURN-VALUE <> "" THEN DO:
        ASSIGN pl_check = FALSE.
        UNDO PLC_ORD,RETURN RETURN-VALUE.
     END.
END. /*transaction*/
RETURN "".
