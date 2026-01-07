DEF INPUT PARAM PI_SERNO  AS INT  NO-UNDO.
DEF INPUT PARAM LI_SRCPIN AS INT  NO-UNDO.
DEF INPUT PARAM LC_Type   AS CHAR NO-UNDO.
DEF VAR LI_ENTRIES        AS INT  NO-UNDO.
DEF VAR I                 AS INT  NO-UNDO.
DEF VAR J                 AS INT  NO-UNDO.
DEF VAR X                 AS INT  NO-UNDO.
DEF VAR LC_CVR            AS CHAR NO-UNDO EXTENT 6.
DEF VAR LI_PSEQ           AS INT  NO-UNDO.
DEF VAR LC_DEDUCTFROM     AS CHAR NO-UNDO.
DEF VAR LC_DEDUCTMIN      AS CHAR NO-UNDO.
DEF VAR LC_ProdKey        AS CHAR NO-UNDO.

DEF VAR LL_AccumPIN       AS LOG  NO-UNDO.
DEF VAR LC_AccumList      AS CHAR NO-UNDO.
DEF VAR LD_AccumSAR       AS DEC  NO-UNDO.
DEF VAR LD_CYConvRate     AS DEC  NO-UNDO.
DEF VAR LC_WORK           AS CHAR NO-UNDO.
DEF VAR nI                AS INT  NO-UNDO.
DEF VAR nD                AS DEC  NO-UNDO.
DEF VAR nC                AS CHAR NO-UNDO.
DEF SHARED VAR LC_OriginalStatus  AS CHAR NO-UNDO.
{INCL\SYSVAR.I}
{incl\GetProg.i}
{TheCompanyName.I}
FIND sysenv  WHERE sysenv.Co_No    = GC_CoNo         NO-LOCK NO-ERROR.
IF NOT AVAIL SYSENV  THEN  RETURN "POLSDATA -  SYSENV NOT AVAILABLE-POLICY SERIAL NUMBER " +  STRING(PI_SERNO).
FIND POLCOM WHERE POLCOM.POL_SERNO = PI_SERNO NO-ERROR.
IF NOT AVAIL POLCOM  THEN  RETURN "POLSDATA - POLCOM RECORD NOT FOUND :SERIAL NUMBER" + STRING(PI_SERNO).
FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
IF AVAILABLE PRODUCT THEN DO:
   ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode
          LC_Prodkey = "_(" + LC_ProdKey + ")" + PRODUCT.PRODUCT 
                   + "-" + string(PRODUCT.Prod_Str,"9999")  .
END.     
ELSE RETURN "POLSDATA - PRODUCT " + POLCOM.PRODUCT  + "DOES NOT EXIST. POLICY SERIAL NUMBER " + 
    POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).
FIND PRODSTR WHERE PRODSTR.PRODUCT = POLCOM.PRODUCT 
               AND PRODSTR.STR_NO  = POLCOM.STR_NO NO-LOCK NO-ERROR.
IF NOT AVAIL PRODSTR  THEN RETURN " POLSDATA -  PRODUCT STRATEGY NOT AVAILABLE " + POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).
/*Celine */
FOR EACH Polatm WHERE Polatm.Pol_Serno = Pi_Serno 
                  AND Polatm.Sma_No    = 1  :
    
    FIND COVERAGE WHERE COVERAGE.Cover = Polatm.Cover NO-LOCK NO-ERROR.
    IF NOT AVAILABLE COVERAGE THEN  RETURN "Polatm - Error : Cover Code " + Polatm.Cover + " does not exist " + Polcom.Product  + "/" + STRING(Polcom.Policy_No).
        
    FIND PRODTMPL WHERE PRODTMPL.Product = Polcom.Product 
                    AND PRODTMPL.STR_NO  = Polcom.Str_No
                    AND PRODTMPL.COVER   = Polatm.Cover NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODTMPL  THEN RETURN "Polatm: Product TEMPLATE FOR COVER  " + Polatm.Cover + 
                                           "Was Not Found" + Polcom.Product + "\" + STRING(Polcom.POLICY_NO).
    FIND PRODRI WHERE PRODRI.Product    = POLCOM.Product
                  AND PRODRI.Class_Code = Prodtmpl.Class_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODRI THEN RETURN "Polatm - Prodri for class code " + Prodtmpl.Class_Code  +  " was not found "  + Polcom.Product + "\" + STRING(Polcom.Policy_no).
    RUN VALUE(GetProgram("insur\GetRISeq.p",Gl_Develop))(PRODTMPL.CLASS_CODE , ?, Polcom.UND_YR, OUTPUT LI_PSEQ).
    IF RETURN-VALUE <> "" THEN RETURN "Polsdata - GetRiSeq " + RETURN-VALUE.
    
    ASSIGN POLATM.Ann_Premium = POLATM.AnnCvrPrem
           POLCOM.EndPrem = "" 
           POLCOM.EndPrem   = "".
    
    IF POLATM.SI_Amt  = 0 THEN RETURN "Polatm - Annual Cover Sum Insured  undefined " + Polcom.Product + "\" + STRING(Polcom.Policy_no).
    
    ASSIGN Polatm.Path_Seq       = LI_PSEQ
           POLATM.Class_Code     = PRODTMPL.CLASS_CODE
           POLATM.ANN_PREMIUM    = POLATM.ANNCVRPREM
           POLATM.ANNRIPREM      = /*POLATM.ANNCVRPREM  */ 0
           Polatm.Ind_Period     = 1 .
           POLATM.Deduct_Mode    = "0" .
END.  /*FOR EACH Polatm*//**/

/*
FOR EACH POLSDATA WHERE POLSDATA.POL_SERNO = PI_SERNO 
                    AND POLSDATA.SumIns  > 0 :
    LI_ENTRIES = NUM-ENTRIES(POLSDATA.RATES) / 6.
    DO I = 1 TO LI_ENTRIES:
        DO J = 1 TO 6:
            ASSIGN X         = 6 * (I - 1) + J
                   LC_CVR[J] = ENTRY(X ,POLSDATA.RATES).
        END.
        FIND POLATM WHERE POLATM.POL_SERNO = PI_SERNO 
                      AND POLATM.COVER     = LC_CVR[1] NO-ERROR.
        IF NOT AVAILABLE POLATM THEN DO:
            FIND PRODTMPL WHERE PRODTMPL.PRODUCT = POLCOM.PRODUCT 
                            AND PRODTMPL.STR_NO  = POLCOM.STR_NO
                            AND PRODTMPL.COVER   = LC_CVR[1] NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PRODTMPL  THEN RETURN "POLSDATA: PRODUCT TEMPLATE FOR COVER  " + LC_CVR[1] + 
                            "WAS NOT FOUND" + POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).
            RUN INSUR\GETRISEQ.P(PRODTMPL.CLASS_CODE , ?, POLCOM.UND_YR, OUTPUT LI_PSEQ).  
            CREATE POLATM.
            ASSIGN POLATM.POL_SERNO     = PI_SERNO
                   POLATM.SMA_NO        = 1
                   POLATM.COVER         = LC_CVR[1]
                   POLATM.Class_Code    = PRODTMPL.CLASS_CODE
                   POLATM.Path_Seq      = LI_PSEQ
                   POLATM.SI_Amt        = POLSDATA.SumIns
                   POLATM.anncvrprem    = DEC(LC_CVR[3])
                   POLATM.ANN_PREMIUM   = POLATM.ANNCVRPREM
                   POLATM.ANNRIPREM     = POLATM.ANNCVRPREM
                   POLATM.prm_rate      = DEC(LC_CVR[2])
                   POLATM.Deduct_Min    = DEC(LC_CVR[6])
                   POLATM.Deduct_Mode   = LC_CVR[4]
                   POLATM.Deduct_Pct    = DEC(LC_CVR[5]) .    
            IF DEDUCT_MODE = "0" THEN POLATM.DeductData = "N/A".
            ELSE DO:
                CASE POLATM.DEDUCT_MODE:
                    WHEN "1" THEN LC_DEDUCTFROM = "E&E Claim".
                    WHEN "2" THEN LC_DEDUCTFROM = "Sum Insured".
                END CASE.
                IF POLATM.Deduct_Min = 0 THEN LC_DEDUCTMIN = "".
                ELSE LC_DEDUCTMIN = "WITH A MINIMUM OF " + STRING(POLATM.DEDUCT_MIN) + "USD".
                ASSIGN POLATM.DEDUCTDATA = STRING(POLATM.prm_rate) + " %of " + LC_DEDUCTFROM + LC_DEDUCTMIN.
            END.
            /*MESSAGE " FIRST TIME " SKIP
                    "POLATM.SI_AMT" POLATM.SI_AMT SKIP
                    "POLATM.ANNCVRPREM" POLATM.ANNCVRPREM SKIP
                    "POLATM.prm_rate" POLATM.prm_rate SKIP
                    "POLATM.Deduct_Min" POLATM.Deduct_Min SKIP
                    "POLATM.Deduct_PCT" POLATM.Deduct_PCT SKIP
                    "POLATM.Deduct_MODE" POLATM.Deduct_MODE SKIP
                    "POLATM.DeductDATA" POLATM.DeductDATA .*/
                  
        END.
        ELSE DO:
            ASSIGN POLATM.SI_Amt        = POLATM.SI_Amt + POLSDATA.SumIns
                   POLATM.anncvrprem    = POLATM.anncvrprem + DEC(LC_CVR[3])
                   POLATM.ANN_PREMIUM   = POLATM.ANNCVRPREM
                   POLATM.ANNRIPREM     = POLATM.ANNCVRPREM
                   POLATM.prm_rate      = ROUND((POLATM.anncvrprem / POLATM.SI_Amt) * 1000, 3).
            /*MESSAGE "SUM " POLATM.SI_AMT  SKIP "PRM " POLATM.ANNCVRPREM  SKIP "RATE" POLATM.PRM_RATE.*/
            IF DEC(LC_CVR[6]) <> POLATM.DEDUCT_MIN OR LC_CVR[4] <> POLATM.Deduct_Mode 
                 OR  DEC(LC_CVR[5]) <>  POLATM.Deduct_Pct THEN DO:
                ASSIGN  POLATM.DeductData    = "Refer to SMA Details"
                        POLATM.Deduct_Min    = 0
                        POLATM.Deduct_Mode   = "+"
                        POLATM.Deduct_Pct    = 0 .    
            END.
            /*MESSAGE "UPDATING POLATM" SKIP
                    "POLATM.SI_AMT" POLATM.SI_AMT SKIP
                    "POLATM.ANNCVRPREM" POLATM.ANNCVRPREM SKIP
                    "POLATM.prm_rate" POLATM.prm_rate SKIP
                    "POLATM.Deduct_Min" POLATM.Deduct_Min SKIP
                    "POLATM.Deduct_PCT" POLATM.Deduct_PCT SKIP
                    "POLATM.Deduct_MODE" POLATM.Deduct_MODE SKIP
                    "POLATM.DeductDATA" POLATM.DeductDATA .*/

        END. /*IF AVAIL POLATM*/ 
    END.  /*DO I*/
END.  /*FOR EACH POLSDATA*/
*/
RUN VALUE(GETPROGRAM("INSUR\validprp.P",gl_develop)) (BUFFER polcom, BUFFER product, BUFFER prodstr, BUFFER sysenv,
                 3, TRUE, OUTPUT nI, OUTPUT nD, OUTPUT nC) .

ASSIGN POLCOM.Status_Code = nC.
IF nC >= "5" THEN DO:
  RUN DistributeRisk.
  /*****/
  IF RETURN-VALUE = "" THEN DO:
     RUN CheckCessions.
     ASSIGN POLCOM.UW_Eval = 5.    /* Very Good */
     RUN UpdateError("").
  END.                  
END.

IF POLCOM.Status_Code = "9" AND LC_Type = "New" AND LOOKUP("POS-NOISSUE",Product.ProductScope) = 0 THEN DO:
    RUN VALUE(GETPROGRAM("insur\prod\pos\ISSUEPROPOSAL.P",gl_develop)) (POLCOM.POL_SERNO) .
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    IF LC_OriginalStatus = "B" THEN DO: /*born dead */
        RUN VALUE(GetProgram("Insur\Prod\Pos\IssueBornDead.p",GL_Develop))(BUFFER Polcom).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.
END.
ELSE DO :
    IF LOOKUP("POS-NOISSUE",Product.ProductScope) > 0 AND LOOKUP(Polcom.STATUS_Code,"5,6,9") > 0 THEN
        RETURN "".  
    FIND codes WHERE codes.tbl_name = "_pol-status"
             AND codes.CODE     = polcom.STATUS_code NO-LOCK NO-ERROR.
    RETURN "Proposal was not issued: " + codes.eng_Full.

END. 


/*Reinsurance*/


{incl\IsCompany.i "FIDELITY"} 
    {insur\{&TheCompanyName}\DistributeRisk.i}
    {insur\{&TheCompanyName}\DistributePath.i}
&Else
    {insur\DistributeRisk.i}
    {insur\DistributePath.i}

&ENDIF

{insur\DistPINAccum.i}
{insur\CheckCessions.i}
{Lib\UpdateError.i}
/**************************************************************************/
