/*
   Compute freq. premium for ALP Products.
*/

{INSUR\PROD\ALPSTR.I "NEW" "SHARED"}
{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}

DEF PARAMETER BUFFER BT-STRALP FOR T-STRALP.
DEF INPUT  PARAMETER Panl_Premium AS DEC  NO-UNDO.
DEF INPUT  PARAMETER Pfrq         AS CHAR NO-UNDO.
DEF INPUT  PARAMETER Pothr_param  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER Pfrq_prem   AS DEC NO-UNDO.

DEF VAR ld_prm          AS DEC  NO-UNDO.
DEF VAR ld_work         AS DEC  NO-UNDO.
DEF VAR lc_work         AS CHAR NO-UNDO.
DEF VAR lI_POLSERNO     AS INT  NO-UNDO.
DEF VAR li_work         AS INT  NO-UNDO.
DEF VAR Lrndup          AS dec  init 0.40   NO-UNDO.

DEF BUFFER FRQ-POLCOM FOR POLCOM.
DEF BUFFER FRQ-SMAALP FOR SMAALP.

ASSIGN ld_prm  = Panl_Premium
       Lc_work = "".

CASE Pfrq:
    WHEN "M" THEN ASSIGN LC_work = bt-stralp.FrqChargesMonthly.
    WHEN "Q" THEN ASSIGN LC_work = bt-stralp.FrqChargesQuarterly.
    WHEN "H" THEN ASSIGN LC_work = bt-stralp.FrqChargesHalfYearly.
END.

IF Lc_work <> "" AND GC_CODIR = "SNA" THEN DO:
   lI_POLSERNO = INT(DQ-LOOKUP("POL_SERNO",Pothr_param,"","=|")).
   IF LI_POLSERNO > 0 THEN DO:
      FIND FRQ-POLCOM WHERE FRQ-POLCOM.POL_SERNO = LI_POLSERNO NO-LOCK NO-ERROR.
      FIND FRQ-SMAALP WHERE FRQ-SMAALP.POL_SERNO = LI_POLSERNO NO-LOCK NO-ERROR.
      IF AVAILABLE FRQ-POLCOM AND AVAILABLE FRQ-SMAALP THEN DO:
         IF LOOKUP(TRIM(FRQ-POLCOM.PRODUCT),"KYN,KEX,KUN,VL") > 0 AND 
            FRQ-POLCOM.PAY_MODE = "K" AND FRQ-SMAALP.Islamic_fund AND 
            LOOKUP(TRIM(frq-polcom.col_code),"/LA,/21,VIE") = 0 THEN LC_WORK = "".
      END.
   END.
END.

IF Lc_work <> "" THEN DO:
   run insur\computeFees.p(Panl_Premium,LC_work,2, output ld_prm).
   If Return-value <> "" then assign ld_prm = 0.
   ASSIGN ld_prm  = Panl_Premium + ld_prm.
END.

ASSIGN li_work = MAX(INDEX("YH Q       M",Pfrq),1)
       ld_work = ROUND((ld_prm / Li_work) + Lrndup,0).
ASSIGN Pfrq_prem = Ld_work.

RETURN "".
