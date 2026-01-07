/*---------------------------------------------------------------------
         File: acc\gl\DocAdjLC.p
       AUTHOR: Nabil J. Salloum
         DATE: Sep. 27th, 1999
      Purpose: Check & Adjust G/L Document LC Amounts
    Parameter: DOC-RECID    RECID(GLDOCHDR)
         Note: Called from GSubAcc.p
----------------------------------------------------------------------*/
{incl\sysvar.i}

DEF INPUT PARAMETER DOC-RECID  AS RECID  NO-UNDO.
   
DEF VAR LC_WORK     AS CHAR  NO-UNDO.    
DEF VAR LD_BalLC    AS DEC   NO-UNDO.    /* Total of All LC Amounts */
DEF VAR LD_MaxLC    AS DEC   NO-UNDO.    /* Maximum ABS(LC Amount) */
DEF VAR LI_MaxNo    AS INT   NO-UNDO.    /* Seq. of Maximum ABS(LC Amount) */
DEF VAR LI_NFCTrn   AS DEC   NO-UNDO.    /* Nbr. of FC Details */
DEF VAR LD_Tolerate AS DEC   NO-UNDO.    /* Maximum Tolerance per Document */
DEF VAR LD_DifPTrn  AS DEC   NO-UNDO.    /* Max Dif. per Transaction */

FIND GLDOCHDR WHERE RECID(GLDOCHDR) = DOC-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN DO:
   MESSAGE "Could Not Find G/L Document Header!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "NO-HDR".
END.
ASSIGN LD_BalLC   = 0
       LD_MaxLC   = 0
       LI_MaxNo   = 0
       LI_NFCTrn  = 0
       LD_DifPTrn = (IF GC_Codir = "Nisr" THEN 0.001 ELSE 0.01).

FOR EACH GLDOCDET OF GLDOCHDR NO-LOCK:
    ASSIGN LD_BalLC = LD_BalLC + GLDOCDET.LC_Amount.
    IF GLDOCDET.Cur_Code > "01" THEN DO:
       LI_NFCTrn = LI_NFCTrn + 1.
       IF ABSOLUTE(GLDOCDET.LC_Amount) > LD_MaxLC THEN
          ASSIGN LD_MaxLC = ABSOLUTE(GLDOCDET.LC_Amount)
                 LI_MaxNo = GLDOCDET.Doc_Seq.
    END.
END.
IF LD_BalLC  = 0 THEN RETURN "".
IF LI_NFCTrn = 0 THEN RETURN "NO-FCAMT".
LD_Tolerate = LI_NFCTrn * LD_DifPTrn.     /* Maximum Tolerance per Document */
IF ABSOLUTE(LD_BalLC) > LD_Tolerate THEN DO:
   LC_Work = "DIF=" + TRIM(STRING(LD_BalLC, "->>>,>>>,>>>,>>9.99<")).
   RETURN LC_Work.
END.
FIND GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                AND GLDOCDET.Doc_Seq     = LI_MaxNo
              EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF NOT AVAILABLE GLDOCDET THEN RETURN "GLDET-LOCKED".
/*
MESSAGE "Dif:" LD_BalLC SKIP
        "Seq:" LI_MaxNo SKIP
        "Amt.Before:" GLDOCDET.LC_Amount SKIP(1)
        "Amt.After:" (GLDOCDET.LC_Amount - LD_BalLC).
*/
ASSIGN GLDOCDET.LC_Amount = GLDOCDET.LC_Amount - LD_BalLC.
IF GLDOCDET.Org_Cur = "01" THEN
   GLDOCDET.OC_Amount = ABSOLUTE(GLDOCDET.LC_Amount).
FIND GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                AND GLDOCDET.Doc_Seq     = LI_MaxNo NO-LOCK NO-ERROR.
RETURN "".
/* EOF acc\gl\DocAdjLC.p */
