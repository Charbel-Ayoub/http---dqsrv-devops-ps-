DEF INPUT PARAM Pi_Serno  AS INT  NO-UNDO.
DEF INPUT PARAM OLD_Serno AS INT  NO-UNDO.
DEF INPUT PARAM LI_SRCPIN AS INT  NO-UNDO.
DEF INPUT PARAMETER LC_TYPE   AS CHAR NO-UNDO.
DEF VAR Li_Entries        AS INT  NO-UNDO.
DEF VAR I                 AS INT  NO-UNDO.
DEF VAR J                 AS INT  NO-UNDO.
DEF VAR Lc_Cvr            AS CHAR NO-UNDO EXTENT 6.
DEF VAR Li_Pseq           AS INT  NO-UNDO.
DEF VAR Lc_DeductFrom     AS CHAR NO-UNDO.
DEF VAR Lc_DeductMin      AS CHAR NO-UNDO.
DEF VAR Lc_ProdKey        AS CHAR NO-UNDO.

DEF VAR LL_AccumPIN       AS LOG  NO-UNDO.
DEF VAR Lc_AccumList      AS CHAR NO-UNDO.
DEF VAR Ld_AccumSAR       AS DEC  NO-UNDO.
DEF VAR Ld_CYConvRate     AS DEC  NO-UNDO.
DEF VAR Lc_Work           AS CHAR NO-UNDO.
DEF VAR nI                AS INT  NO-UNDO.
DEF VAR nD                AS DEC  NO-UNDO.
DEF VAR nC                AS CHAR NO-UNDO.

DEF SHARED VAR LC_OriginalStatus  AS CHAR NO-UNDO.

{INCL\SYSVAR.I}
{incl\GetProg.i}
{TheCompanyName.I}

FIND sysenv  WHERE sysenv.Co_No    = Gc_CoNo         NO-LOCK NO-ERROR.
IF NOT AVAIL SYSENV  THEN  RETURN "Polatm - Sysenv Not Available-Policy Serial Number " +  STRING(Pi_Serno).
FIND Polcom WHERE Polcom.POL_SERNO = Pi_Serno NO-ERROR.
IF NOT AVAIL Polcom  THEN  RETURN "Polatm - Polcom Record Not Found :Serial Number" + STRING(Pi_Serno).
FIND Product WHERE Product.Product = Polcom.Product NO-LOCK NO-ERROR.
IF NOT AVAIL Product  THEN RETURN "Polatm - Product " + Polcom.Product  + "Does Not Exist.Policy Serial Number " + 
    Polcom.Product + "\" + STRING(Polcom.Policy_No).

FIND PRODSTR WHERE PRODSTR.Product = Polcom.Product 
               AND PRODSTR.STR_NO  = Polcom.STR_NO NO-LOCK NO-ERROR.
IF NOT AVAIL PRODSTR  THEN RETURN " Polatm -  Product Strategy Not Available" + Polcom.Product + "\" + STRING(Polcom.POLICY_NO).


/*    FOR EACH Polatm WHERE Polatm.Pol_Serno = OLD_Serno
                      AND Polatm.Sma_No    = 1 :
        ASSIGN Polatm.Pol_Serno  = polcom.pol_Serno .
    END.                                               
  */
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
                      AND PRODRI.Class_Code = Prodtmpl.Class_Code 
                       NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODRI THEN RETURN "Polatm - Prodri for class code " + Prodtmpl.Class_Code  +  " was not found "  + Polcom.Product + "\" + STRING(Polcom.Policy_no).
        RUN VALUE(GetProgram("insur\GetRISeq.p",Gl_Develop))(PRODTMPL.CLASS_CODE , ?, Polcom.UND_YR, OUTPUT LI_PSEQ).
        IF RETURN-VALUE <> "" THEN RETURN "Polatm - GetRiSeq : " + RETURN-VALUE.
        /*RUN INSUR\GETRISEQ.P(PRODTMPL.CLASS_CODE , ?, Polcom.UND_YR, OUTPUT LI_PSEQ).  */
         /*
        IF LI_PSEQ <> POLATM.Path_Seq   THEN DO:
            RETURN "Polatm - Error Path Sequence " + Polcom.Product + "\" + STRING(Polcom.Policy_No) + " Cover " + Polatm.Cover.
        END.
        
         */
        ASSIGN POLATM.Ann_Premium = POLATM.AnnCvrPrem
               POLCOM.EndPrem = "" 
               /*POLATM.DeductData    = ""
               POLATM.Prm_Rate      = PRODTMPL.MinRate 
               POLATM.SI_Amt        = */
               POLCOM.EndPrem   = "".
             
        /*********/

        
        IF POLATM.SI_Amt  = 0 THEN DO: 
            RETURN "Polatm - Annual Cover Sum Insured  undefined " + Polcom.Product + "\" + STRING(Polcom.Policy_no).

        END.

        ASSIGN Polatm.Path_Seq       = LI_PSEQ
               POLATM.Class_Code     = PRODTMPL.CLASS_CODE
               POLATM.ANN_PREMIUM    = POLATM.ANNCVRPREM
               POLATM.ANNRIPREM      = /*POLATM.ANNCVRPREM  */ 0
               Polatm.Ind_Period     = 1 .
               POLATM.Deduct_Mode    = "0" 
                .

END.  /*FOR EACH Polatm*/

/*RETURN "". Not needed because when Polatm is not sent in the end of the file, this procedure will not be executed */
RUN VALUE(GETPROGRAM("INSUR\validprp.P",gl_develop)) (BUFFER Polcom, BUFFER Product, BUFFER prodstr, BUFFER sysenv,
                 3, TRUE, OUTPUT nI, OUTPUT nD, OUTPUT nC) .
ASSIGN Polcom.Status_Code = nC.
IF nC >= "5" THEN DO:
  RUN DistributeRisk.
  /*****/
  IF RETURN-VALUE = "" THEN DO:
     RUN CheckCessions.
     ASSIGN Polcom.UW_Eval = 5.    /* Very Good */
     RUN UpdateError("").
  END.
END.
IF POLCOM.Status_Code = "9" AND LC_Type = "New" AND LOOKUP("POS-NOISSUE",Product.ProductScope) = 0  THEN DO:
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

RETURN "".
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
