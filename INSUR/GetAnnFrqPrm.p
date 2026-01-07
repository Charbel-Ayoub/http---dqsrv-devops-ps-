/**********
	insur\GetAnnfrqPrm.p

************/
{INCL\SYSVAR.I}
{incl\getprog.i}

DEF        PARAMETER BUFFER POLCOM  FOR         POLCOM.
DEF OUTPUT PARAMETER LD_TotalFrq    AS DEC 		NO-UNDO.

DEF VAR LC_program     AS CHAR NO-UNDO.
DEF VAR LD_NetFrq      AS DEC  NO-UNDO.
DEF VAR LD_ChargesFrq  AS DEC  NO-UNDO.
DEF VAR LD_CostFrq     AS DEC  NO-UNDO.
DEF VAR LD_FixedFrq    AS DEC  NO-UNDO.
DEF VAR LD_StampsRate  AS DEC  NO-UNDO.
DEF VAR LD_MunTaxRate  AS DEC  NO-UNDO.
DEF VAR LD_StpRate     AS DEC  NO-UNDO.
DEF VAR LD_TaxRate     AS DEC  NO-UNDO.
DEF VAR LI_RoundUp     AS INT  NO-UNDO.
DEF VAR LD_StampsFrq   AS DEC  NO-UNDO.
DEF VAR LD_TaxFrq      AS DEC  NO-UNDO.
DEF VAR LI_NbrPaym     AS INT  NO-UNDO.
DEF VAR LL_StpExempt   AS LOG  NO-UNDO.
DEF VAR LL_TaxExempt   AS LOG  NO-UNDO.
def var lc_freq        as char no-undo.
DEF VAR LL_APFP        AS LOG  NO-UNDO.

FIND Currency OF polcom NO-LOCK NO-ERROR.
IF NOT AVAIL CURRENCY THEN DO:
    MESSAGE "CURRENCY NOT FOUND!".
    RETURN "CUR-NOT-AVAIL".
END.

FIND PRODUCT  OF polcom NO-LOCK NO-ERROR.
IF NOT AVAIL PRODUCT THEN DO:
    MESSAGE "PRODUCT NOT FOUND!".
    RETURN "PROD-NOT-AVAIL".
END.

ASSIGN LL_APFP = (LOOKUP("APFP",PRODUCT.PRODUCTSCOPE) > 0).

{insur\SeekProdStr.i}

IF LL_APFP THEN ASSIGN lc_freq = ENTRY(3,POLCOM.BASPREMIUM,"|").
           ELSE ASSIGN lc_freq = POLCOM.Pay_Frq.

{insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StampsRate}
{insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_MunTaxRate}

CASE lc_freq:
    WHEN "H" THEN ASSIGN  LI_NbrPaym = 2.
    WHEN "Q" THEN ASSIGN  LI_NbrPaym = 4.
    WHEN "M" THEN ASSIGN  LI_NbrPaym = 12.
    WHEN "Y" OR WHEN "S" THEN ASSIGN  LI_NbrPaym = 1.
END.

ASSIGN LD_TotalFrq = ROUND((POLCOM.Total_Premium - POLCOM.Fixed_Stamps - POLCOM.Policy_Cost) / LI_NbrPaym, CURRENCY.Nbr_Dec).
IF POLCOM.RoundTo > 0 THEN RUN lib\RoundUp.p (POLCOM.RoundTo, INPUT-OUTPUT LD_TotalFrq).

RETURN "".
