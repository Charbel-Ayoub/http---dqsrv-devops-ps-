/*
   Compute freq. premium for ALP Products on premium renewal process.
*/

{INCL\SYSVAR.I}

DEF INPUT PARAMETER Ppol_serno AS INT  NO-UNDO.
DEF OUTPUT PARAMETER Pfrq_prem   AS DEC NO-UNDO.

DEF VAR ld_prm          AS DEC  NO-UNDO.
DEF VAR ld_work         AS DEC  NO-UNDO.
DEF VAR lc_work         AS CHAR NO-UNDO.
DEF VAR li_work         AS INT  NO-UNDO.
DEF VAR Lrndup          AS dec  init 0.40   NO-UNDO.
DEF VAR LC_prdalp       AS CHAR NO-UNDO.
DEF VAR li_fltseq       AS INT  NO-UNDO.
DEF VAR lc_param        AS CHAR NO-UNDO.

DEF BUFFER FRQ-POLCOM FOR POLCOM.
DEF BUFFER FRQ-SMAALP FOR SMAALP.

ASSIGN lc_param     = ""
       Lc_work      = "".

FIND FRQ-POLCOM WHERE FRQ-POLCOM.POL_SERNO = Ppol_serno NO-LOCK NO-ERROR.
IF NOT AVAIL frq-polcom THEN DO:
    ASSIGN Pfrq_prem = 0.
    RETURN "Invalid Policy Record".
END.          
ASSIGN ld_prm   = FRQ-POLCOM.Anl_Premium.

RUN INSUR\PROD\GETFLEETPRD.P (BUFFER FRQ-POLCOM, OUTPUT LC_prdalp,OUTPUT li_fltseq).
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

CASE FRQ-POLCOM.Pay_Frq:
    WHEN "M" THEN ASSIGN lc_param = "FrqChargesMonthly".
    WHEN "Q" THEN ASSIGN lc_param = "FrqChargesQuarterly".
    WHEN "H" THEN ASSIGN lc_param = "FrqChargesHalfYearly".
END.

RUN INSUR\PROD\ALPGETSTR.P (LC_prdalp,li_fltseq,lc_param,FRQ-POLCOM.CUR_CODE,output Lc_work).
IF RETURN-VALUE <> "" THEN Lc_work = "".

IF Lc_work <> "" AND GC_CODIR = "SNA" THEN DO:
   FIND FRQ-SMAALP WHERE FRQ-SMAALP.POL_SERNO = FRQ-POLCOM.POL_SERNO NO-LOCK NO-ERROR.
   IF AVAILABLE FRQ-SMAALP THEN DO:
      IF LOOKUP(TRIM(FRQ-POLCOM.PRODUCT),"KYN,KEX,KUN,VL") > 0 AND 
         FRQ-POLCOM.PAY_MODE = "K" AND FRQ-SMAALP.Islamic_fund AND 
         LOOKUP(TRIM(frq-polcom.col_code),"/LA,/21,VIE") = 0 THEN LC_WORK = "".
   END.
END.

IF Lc_work <> "" THEN DO:
   run insur\computeFees.p(FRQ-POLCOM.Anl_Premium,LC_work,2, output ld_prm).
   If Return-value <> "" then assign ld_prm = 0.
   ASSIGN ld_prm  = FRQ-POLCOM.Anl_Premium + ld_prm.
END.

ASSIGN li_work = MAX(INDEX("YH Q       M",FRQ-POLCOM.Pay_Frq),1)
       ld_work = ROUND((ld_prm / Li_work) + Lrndup,0).

ASSIGN Pfrq_prem = Ld_work.

RETURN "".
