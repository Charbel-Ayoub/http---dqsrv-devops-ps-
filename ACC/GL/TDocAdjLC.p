/*---------------------------------------------------------------------
         File: acc\gl\TDocAdjLC.p
       AUTHOR: Nabil J. Salloum
         DATE: Sep. 27th, 1999
      Purpose: Same as DocAdkLC.p but works on SHARED TEMP-TABLES
               Check & Adjust G/L Document LC Amounts
    Parameter: DOC-RECID    RECID(T-GLDOCHDR)
         Note: Called from GSubAcc.p
----------------------------------------------------------------------*/
{incl\sysvar.i}

DEF INPUT PARAMETER DOC-RECID  AS RECID  NO-UNDO.

DEF SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.
DEF SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.

DEF VAR LC_WORK     AS CHAR  NO-UNDO.    
DEF VAR LD_BalLC    AS DEC   NO-UNDO.    /* Total of All LC Amounts */
DEF VAR LD_MaxLC    AS DEC   NO-UNDO.    /* Maximum ABS(LC Amount) */
DEF VAR LI_MaxNo    AS INT   NO-UNDO.    /* Seq. of Maximum ABS(LC Amount) */
DEF VAR LI_NFCTrn   AS DEC   NO-UNDO.    /* Nbr. of FC Details */
DEF VAR LD_Tolerate AS DEC   NO-UNDO.    /* Maximum Tolerance per Document */
DEF VAR LD_DifPTrn  AS DEC   NO-UNDO.    /* Max Dif. per Transaction */

FIND T-GLDOCHDR WHERE RECID(T-GLDOCHDR) = DOC-RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-GLDOCHDR THEN DO:
   MESSAGE "Could Not Find G/L Document Header!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "NO-HDR".
END.
ASSIGN LD_BalLC   = 0
       LD_MaxLC   = 0
       LI_MaxNo   = 0
       LI_NFCTrn  = 0
       LD_DifPTrn = (IF GC_Codir = "Nisr" THEN 0.001 ELSE 0.01).

FOR EACH T-GLDOCDET OF T-GLDOCHDR NO-LOCK:
    ASSIGN LD_BalLC = LD_BalLC + T-GLDOCDET.LC_Amount.
    IF T-GLDOCDET.Cur_Code > "01" THEN DO:
       LI_NFCTrn = LI_NFCTrn + 1.
       IF ABSOLUTE(T-GLDOCDET.LC_Amount) > LD_MaxLC THEN
          ASSIGN LD_MaxLC = ABSOLUTE(T-GLDOCDET.LC_Amount)
                 LI_MaxNo = T-GLDOCDET.Doc_Seq.
    END.
END.
IF LD_BalLC  = 0 THEN RETURN "".
IF LI_NFCTrn = 0 THEN RETURN "NO-FCAMT".
LD_Tolerate = LI_NFCTrn * LD_DifPTrn.     /* Maximum Tolerance per Document */
IF ABSOLUTE(LD_BalLC) > LD_Tolerate THEN DO:
   LC_Work = "DIF=" + TRIM(STRING(LD_BalLC, "->>>,>>>,>>>,>>9.99<")).
   RETURN LC_Work.
END.
FIND T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                AND T-GLDOCDET.Doc_Seq     = LI_MaxNo
              EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF NOT AVAILABLE T-GLDOCDET THEN RETURN "GLDET-LOCKED".
/*
MESSAGE "Dif:" LD_BalLC SKIP
        "Seq:" LI_MaxNo SKIP
        "Amt.Before:" T-GLDOCDET.LC_Amount SKIP(1)
        "Amt.After:" (T-GLDOCDET.LC_Amount - LD_BalLC).
*/
ASSIGN T-GLDOCDET.LC_Amount = T-GLDOCDET.LC_Amount - LD_BalLC.
IF T-GLDOCDET.Org_Cur = "01" THEN
   T-GLDOCDET.OC_Amount = ABSOLUTE(T-GLDOCDET.LC_Amount).
FIND T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No
                AND T-GLDOCDET.Doc_Seq     = LI_MaxNo NO-LOCK NO-ERROR.
RETURN "".
/* EOF acc\gl\TDocAdjLC.p */
