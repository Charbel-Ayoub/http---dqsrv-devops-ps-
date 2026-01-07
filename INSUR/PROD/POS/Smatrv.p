DEF INPUT PARAM PI_SERNO  AS INT  NO-UNDO.
DEF INPUT PARAM LI_SRCPIN AS CHAR NO-UNDO.
DEF INPUT PARAM LC_TYPE   AS CHAR NO-UNDO.

&SCOPED-DEFINE PRODUCT-TABLE    SMATRV
&SCOPED-DEFINE TEMPLATE-KEY     "_$trv"
&SCOPED-DEFINE CVR-MED           "TRV"
&SCOPED-DEFINE TO-LIMITS-RATE   (XLD_PolCurRate / XLD_LimCurRate)
&SCOPED-DEFINE TO-POLICY-RATE   (XLD_LimCurRate / XLD_PolCurRate)
&SCOPED-DEFINE Sec-CType         "TRV" 

DEF BUFFER B-CODES     FOR Codes. 
DEF BUFFER TempB-CODES FOR Codes.

DEF VAR LC_SI             AS CHAR NO-UNDO.
DEF VAR LI_PSEQ           AS INT  NO-UNDO.
DEF VAR LCProdKey         AS CHAR NO-UNDO.
DEF VAR LC_CLASS          AS CHAR NO-UNDO.

DEF VAR LL_AccumPIN       AS LOG  NO-UNDO.
DEF VAR LC_AccumList      AS CHAR NO-UNDO.
DEF VAR LD_AccumSAR       AS DEC  NO-UNDO.
DEF VAR LD_CYConvRate     AS DEC  NO-UNDO.
DEF VAR LC_WORK           AS CHAR NO-UNDO.
DEF VAR LI_NBRERR         AS INT  NO-UNDO.
DEF VAR nI                AS INT  NO-UNDO.
DEF VAR nD                AS DEC  NO-UNDO.
DEF VAR nC                AS CHAR NO-UNDO.

DEF VAR LI_WORK           AS INT  NO-UNDO.
DEF VAR P_Action          AS CHAR NO-UNDO INIT "Edit".
DEF VAR LC_Product        AS CHAR NO-UNDO.
DEF VAR LI_PIN            AS INT NO-UNDO.
DEF VAR LC_PINName        AS CHAR NO-UNDO.
DEF VAR LC_Message        AS CHAR NO-UNDO.
DEF VAR CRLF              AS CHAR NO-UNDO.

DEF VAR Ld_SI             AS DEC NO-UNDO.
DEF VAR Ld_CurRate        AS DEC NO-UNDO.
DEF VAR Ld_PolRate        AS DEC NO-UNDO.
DEF VAR LI_RISKNO         AS INT  NO-UNDO INIT 1.

DEF SHARED VAR LC_OriginalStatus  AS CHAR NO-UNDO.

DEF TEMP-TABLE T-SMATRV     LIKE SMATRV.
DEF TEMP-TABLE T-TrvPersons LIKE TrvInsured
    FIELD T-AgeGroup    AS CHAR.

{Incl\SYSVAR.I}
{Incl\GetProg.i}

FIND SysEnv  WHERE SysEnv.Co_No    = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAIL SysEnv THEN
    RETURN "TRAVEL -  SYSENV NOT AVAILABLE-POLICY SERIAL NUMBER " +  STRING(PI_SERNO).

FIND Polcom WHERE Polcom.Pol_SerNo = PI_SERNO NO-ERROR.
IF NOT AVAIL Polcom  THEN
    RETURN "TRAVEL - POLCOM RECORD NOT FOUND :SERIAL NUMBER" + STRING(PI_SERNO).

FIND Product WHERE Product.Product = Polcom.Product NO-LOCK NO-ERROR.

IF AVAILABLE Product THEN DO:
    ASSIGN LCProdKey = "_$" + Product.TemplateCode
           LCProdKey = "_(" + LCProdKey + ")" + Product.Product 
                    + "-" + STRING(Product.Prod_Str,"9999")  .
END.     
ELSE
    RETURN   "TRAVEL - PRODUCT " + POLCOM.PRODUCT  + "DOES NOT EXIST. POLICY SERIAL NUMBER " + 
    POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).

FIND PRODSTR WHERE PRODSTR.PRODUCT = POLCOM.PRODUCT 
               AND PRODSTR.STR_NO  = POLCOM.STR_NO NO-LOCK NO-ERROR.
IF NOT AVAIL PRODSTR THEN
    RETURN "TRAVEL -  PRODUCT STRATEGY NOT AVAILABLE " + POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).

{insur\prod\SMADef.i}    /* Definitions for SMA Programs */
{insur\prod\SMAMain.i}
{insur\prod\SMALIB.i}    /* SMA Library #01 */
{insur\prod\SMALIB01.i}       
  
RUN lib\GetCYRat.p (TODAY, "02", OUTPUT Ld_CurRate).
RUN lib\GetCyRat.p (TODAY,Polcom.Cur_Code,OUTPUT Ld_PolRate).
ASSIGN Ld_PolRate = Ld_CurRate /  Ld_PolRate.  
FIND Tempstr WHERE T-Section = {&Sec-CType} NO-LOCK NO-ERROR.
IF NOT AVAIL Tempstr THEN DO:
    MESSAGE "An error occured while saving the covers!"
          VIEW-AS ALERT-BOX ERROR.
    RETURN "Error".
END.
/*cel*/
ASSIGN Smatrv.CoverDuration = "01"
       Smatrv.CoverType     = "01"
       Smatrv.GetInsured    = TRUE.

IF Smatrv.CPPhone <> "" THEN DO:
    IF INDEX(Smatrv.CPPhone,"-") = 0 THEN
        ASSIGN Smatrv.CPPhone = "961-01-" + Smatrv.CPPhone. /* 12345 to be 961-01-12345*/
    ELSE DO:
        IF NUM-ENTRIES(Smatrv.CPPhone,"-") = 2 THEN
            ASSIGN Smatrv.CPPhone = "961-" + Smatrv.CPPhone. /*123-12345 to be 961-123-12345*/
    END.
END.

IF Smatrv.CPMobile <> "" THEN DO:
    IF INDEX(Smatrv.CPMobile,"-") = 0 THEN
        ASSIGN Smatrv.CPMobile = "961-01-" + Smatrv.CPMobile. /* 1231 to be 961-01-1231*/
    ELSE DO:
        IF NUM-ENTRIES(Smatrv.CPMobile,"-") = 2 THEN
            ASSIGN Smatrv.CPMobile = "961-" + Smatrv.CPMobile. /*123-123*/
    END.
END.
/**/

Ld_SI = INT(ENTRY(INT(SMATRV.CoverType),Tempstr.T-ValList)) * Ld_PolRate .

RUN SetCover ({&CVR-MED},Ld_SI,0,SmaTrv.TotalNet, "").
RUN CreateCovers ("1").

FOR EACH TrvInsured WHERE TrvInsured.Pol_Serno = Pi_Serno :
    ASSIGN TrvInsured.STATUS_Code = "1". /*cel*/
    FIND Insured WHERE Insured.Product   = Polcom.Product 
                   AND Insured.Policy_no = Polcom.Policy_no 
                   AND Insured.Pin       = TrvInsured.Pin  NO-ERROR.
    IF NOT AVAIL Insured THEN DO:
        CREATE Insured.
        ASSIGN Insured.PIN       = TrvInsured.Pin 
               Insured.Policy_No = Polcom.Policy_No
               Insured.Product   = Polcom.Product
               Insured.CertNo    = 0
               Insured.InsStatus = "1".
    END.
END.

ASSIGN Polcom.Pay_Frq = "S". 

RUN VALUE(GETPROGRAM("INSUR\ValidPrp.P",Gl_Develop)) (BUFFER Polcom, BUFFER Product, BUFFER Prodstr, BUFFER Sysenv,
                 3, TRUE, OUTPUT nI, OUTPUT nD, OUTPUT nC) .
ASSIGN POLCOM.Status_Code = nC.

IF nC >= "5" THEN DO:
    RUN DistributeRisk.
    IF RETURN-VALUE = "" THEN DO:
        RUN CheckCessions.
        ASSIGN POLCOM.UW_Eval = 5.    /* Very Good */
        RUN UpdateError .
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
ELSE DO:
    IF LOOKUP("POS-NOISSUE",Product.ProductScope) > 0 AND LOOKUP(Polcom.STATUS_Code,"5,6,9") > 0 THEN
        RETURN "".    
    FIND Codes WHERE Codes.Tbl_Name = "_Pol-Status"
                 AND Codes.CODE     = Polcom.Status_Code NO-LOCK NO-ERROR.
    RETURN "Proposal was not issued: " + Codes.Eng_Full.
END.


PROCEDURE TEMPLATE_VALUE:
    
    DEF INPUT  PARAMETER PC_Prod  AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PC_Sec   AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PC_Val   AS CHAR NO-UNDO.  
    DEF OUTPUT PARAMETER Pc_param AS CHAR NO-UNDO.

    DEF VAR LC_Work    AS CHAR NO-UNDO.
    DEF VAR LC_Key     AS CHAR NO-UNDO.
    DEF VAR j          AS INT  NO-UNDO.
    DEF VAR LC_ProdKey AS CHAR NO-UNDO.
    DEF VAR LC_ProdStr AS CHAR NO-UNDO.

    FIND PRODUCT WHERE PRODUCT.PRODUCT = PC_Prod NO-LOCK NO-ERROR.
    IF AVAIL PRODUCT THEN DO:
        ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode
               LC_ProdStr = "_(" + LC_ProdKey + ")" + PRODUCT.PRODUCT 
                          + "-" + string(PRODUCT.Prod_Str,"9999") /*"0001" */ .
    END.                                      

    IF PC_SEC = "" OR PC_SEC = ? THEN ASSIGN PC_SEC = "A01".

    FIND TempB-CODES WHERE TempB-CODES.Tbl_Name = LC_ProdStr 
                       AND TempB-CODES.Code     = PC_Sec
                       AND TempB-CODES.Code_Status NO-LOCK NO-ERROR.

    IF NOT AVAILABLE TempB-CODES THEN RETURN "ERROR CODES RECORD NOT AVAILABLE FOR " + PC_sEC .

    ASSIGN LC_Key   = "\" + Pc_Val
                j   = LOOKUP(LC_Key, TempB-CODES.Eng_Full)
           PC_Param = (IF j = 0 THEN "" ELSE ENTRY(j + 1, TempB-CODES.Eng_Full)).

RETURN Pc_Param.

END PROCEDURE.

 

PROCEDURE InitialiseVariables:

RETURN "".
END PROCEDURE.

 /*Reinsurance*/
{insur\DistributeRisk.i}
{insur\DistributePath.i}
{insur\DistPINAccum.i}
{insur\CheckCessions.i}
/*{Lib\UpdateError.i}*/
/*Claudia*/
/*{incl\TM-InitX.i}*/

/**************************************************************************/

