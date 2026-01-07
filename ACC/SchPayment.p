DEFINE    PARAMETER BUFFER UNPAID FOR UNPAID.
DEF INPUT PARAMETER PC_PaySchd  AS CHAR   NO-UNDO.

DEFINE SHARED TEMP-TABLE T-UNPAID NO-UNDO LIKE UNPAID.
DEFINE SHARED TEMP-TABLE T-UNPDET NO-UNDO LIKE UNPDET
       FIELD NDays AS INT LABEL "#Days" FORMAT ">>>,>>9"
       FIELD Ratio AS DEC DECIMALS 9 LABEL "Ratio" FORMAT ">,>>9.999999999"
       FIELD DueDate LIKE UNPAID.DueDate.

DEF TEMP-TABLE T-Payments NO-UNDO
    FIELD T-Date    AS Date       FORMAT "99/99/9999"
    FIELD T-PerCent AS Dec        FORMAT "99.99"
    FIELD T-AmtFC   AS Dec        FORMAT ">>>,>>>,>>9.99<"
    FIELD T-AmtLC   AS Dec        FORMAT ">>>,>>>,>>9.99<"
    INDEX BY-Date IS PRIMARY  T-Date ASCENDING.

DEF VAR LL_End      AS LOG   NO-UNDO.
DEF VAR LI_Serial   AS INT   NO-UNDO.
DEF VAR LI_TotIter  AS INT   NO-UNDO.
DEF VAR LI_Iter     AS INT   NO-UNDO.
DEF VAR LI_NbrMM    AS INT   NO-UNDO.
DEF VAR LD_PerCent  AS DEC   NO-UNDO.
DEF VAR LD_Diff     AS DEC   NO-UNDO.
DEF VAR LD_DiffLC   AS DEC   NO-UNDO.
DEF VAR LD_TotFC    AS DEC   NO-UNDO.
DEF VAR LD_TotLC    AS DEC   NO-UNDO.
DEF VAR LD_TotPer   AS DEC   NO-UNDO.
DEF VAR LD_PaidFC   AS DEC   NO-UNDO.
DEF VAR LD_PaidLC   AS DEC   NO-UNDO.
DEF VAR LD_TotalFC  AS DEC   NO-UNDO.
DEF VAR LD_TotalLC  AS DEC   NO-UNDO.
DEF VAR LC_EntryVal AS CHAR  NO-UNDO.
DEF VAR LC_PolSeq   AS CHAR  NO-UNDO.
DEF VAR LD_Date     AS DATE  NO-UNDO.
DEF VAR LD_Rate     AS DEC   NO-UNDO.
DEF VAR LC_LinkReferCode LIKE UNPAID.ReferCode NO-UNDO INIT "RSP#".
ASSIGN LD_PAIDFC   = UNPAID.PaidFC  
       LD_PAIDLC   = UNPAID.PaidLC
       LD_TotalFC  = UNPAID.TotalFC
       LD_TotalLC  = UNPAID.TotalLC.
IF UNPAID.DISCOUNT <> 0 THEN DO:
   ASSIGN LD_TotalFC  = UNPAID.TotalFC - UNPAID.DISCOUNT  
          LD_RATE     = ROUND((UNPAID.TotalLC / UNPAID.TotalFC),2)
          LD_TotalLC  = LD_TotalFC * LD_RATE.
END.
       
FIND SUBFYL WHERE SUBFYL.Sub_Serno = UNPAID.SerialNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SUBFYL THEN RETURN "NO-SUBFYL".
FIND POLCOM WHERE POLCOM.Pol_Serno = SUBFYL.Pol_Serno NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".
IF SUBSTR(STRING(POLCOM.Policy_Seq, "9999"),3) = "00" THEN LL_End = no.
                                                      ELSE LL_End = yes.
IF LL_END = yes THEN DO:
   LC_PolSeq = SUBSTR(STRING(POLCOM.Policy_Seq, "9999"),1,2) + "00".
   FIND POLCOM WHERE POLCOM.Rec_Type   = "2" 
                 AND POLCOM.Product    = UNPAID.Product  
                 AND POLCOM.Policy_No  = UNPAID.Policy_no
                 AND POLCOM.Policy_Seq = INT(LC_PolSeq)
               NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN DO: 
      IF LOOKUP(UNPAID.Product, "GRL,GRH,GRA") = 0 THEN DO:
         RETURN "NO-HISTORY-POLCOM".
      END.
      ELSE DO:
         FIND POLCOM WHERE POLCOM.Pol_Serno = SUBFYL.Pol_Serno NO-LOCK NO-ERROR.
      END.
   END.
END.
LI_TotIter = NUM-ENTRIES(PC_PaySchd, ",").
REPEAT LI_Iter = 1 TO LI_TotIter:
   LC_EntryVal = ENTRY(LI_Iter,PC_PaySchd).
   ASSIGN LD_PerCent = DEC(ENTRY(1,LC_EntryVal,":"))
          LI_NbrMM   = INT(ENTRY(2,LC_EntryVal,":"))
          LD_DATE    = POLCOM.Issued.
   RUN lib\ADDmth.p (input-output LD_DATE, input LI_NbrMM).
   CREATE  T-Payments.
   ASSIGN T-Payments.T-Date     = LD_DATE
          T-Payments.T-PerCent  = LD_PerCent
          T-Payments.T-AmtFC    = ROUND((LD_TotalFC * LD_PerCent) / 100 , 2) 
          T-Payments.T-AmtLC    = ROUND((LD_TotalLC * LD_PerCent) / 100 , 0).
   ASSIGN LD_TotFC = LD_TotFC + T-Payments.T-AmtFC
          LD_TotLC = LD_TotLC + T-Payments.T-AmtLC.
END.
FIND FIRST T-Payments NO-ERROR.
IF NOT AVAILABLE T-Payments THEN RETURN "NO-T-Payments".
LD_Diff = LD_TotFC - LD_TotalFC.
IF LD_Diff < 0 THEN T-Payments.T-AmtFC = T-Payments.T-AmtFC + ABS(LD_Diff).
               ELSE T-Payments.T-AmtFC = T-Payments.T-AmtFC - ABS(LD_Diff).
ASSIGN LD_Diff   = LD_TotLC - LD_TotalLC
       LD_DiffLC = UNPAID.TotalLC - LD_TotLC.
IF LD_Diff < 0 THEN T-Payments.T-AmtLC = T-Payments.T-AmtLC + ABS(LD_Diff).
               ELSE T-Payments.T-AmtLC = T-Payments.T-AmtLC - ABS(LD_Diff).
ASSIGN LD_TotFC   = 0
       LD_TotLC   = 0
       LD_TotPer  = 0.
FIND FIRST T-Payments NO-LOCK NO-ERROR.
IF LL_END = yes THEN DO:
   FIND POLCOM WHERE POLCOM.Pol_Serno = SUBFYL.Pol_Serno NO-LOCK NO-ERROR.
   FOR EACH T-Payments WHERE T-Payments.T-Date <= TODAY: /* POLCOM.Issued: */
       ASSIGN LD_TotFC   = LD_TotFC  + T-Payments.T-AmtFC
              LD_TotLC   = LD_TotLC  + T-Payments.T-AmtLC
              LD_TotPer  = LD_TotPer + T-Payments.T-PerCent.
       DELETE T-Payments.
   END.             
   IF LD_TotPer <> 0 THEN DO:
      CREATE T-Payments.
      ASSIGN T-Payments.T-Date     = TODAY /* POLCOM.Issued */
             T-Payments.T-PerCent  = LD_TotPer
             T-Payments.T-AmtFC    = LD_TotFC
             T-Payments.T-AmtLC    = LD_TotLC.
   END.
END.

/********Deduce Paid amount from FIRST Payment SCHEDULE***/

IF LD_PAIDFC <> 0 THEN DO:
   FOR EACH T-Payments :
       IF T-Payments.T-AmtFC = LD_PAIDFC THEN DO:
          DELETE T-Payments.
          ASSIGN LD_PAIDFC = 0 
                 LD_PAIDLC = 0. 
          LEAVE.  
       END. 
       IF ABSOLUTE(T-Payments.T-AmtFC) > ABSOLUTE(LD_PAIDFC) THEN DO:
          ASSIGN T-Payments.T-AmtFC = T-Payments.T-AmtFC - LD_PAIDFC
                 T-Payments.T-AmtLC = T-Payments.T-AmtLC - LD_PAIDLC 
                 LD_PAIDFC = 0 
                 LD_PAIDLC = 0. 
          LEAVE.  
       END. 
       IF ABSOLUTE(T-Payments.T-AmtFC) < ABSOLUTE(LD_PAIDFC) THEN DO:
          ASSIGN LD_PAIDFC = LD_PAIDFC - T-Payments.T-AmtFC  
                 LD_PAIDLC = LD_PAIDLC - T-Payments.T-AmtLC.  
          DELETE T-Payments.
       END. 
   END.             

END.
/*********************************************************/    
LI_Serial = 0.
RUN Create-T-UnpDet (Buffer UNPAID, TODAY, 0, 0). /*CREATE UNPDET HEADER*/
FOR EACH T-Payments NO-LOCK:
   LI_Serial = LI_Serial + 1. 
   RUN Create-T-Unpaid (Buffer UNPAID, T-Payments.T-Date, T-Payments.T-AmtFC, T-Payments.T-AmtLC).
   RUN Create-T-UnpDet (Buffer UNPAID, T-Payments.T-Date, T-Payments.T-AmtFC, T-Payments.T-AmtLC).
END.
/****Apply Discount to Last Unpaid Record in payment schedule if Exists *******/
IF UNPAID.DISCOUNT <> 0 THEN DO:
FIND T-UNPAID WHERE T-UNPAID.REFERCODE = LC_LinkReferCode 
                AND T-UNPAID.SerialNo  = LI_Serial NO-ERROR.
IF NOT AVAILABLE T-UNPAID THEN RETURN "NO-T-UNPAID".
ASSIGN T-UNPAID.DISCOUNT = UNPAID.DISCOUNT
       T-UNPAID.totalFC  = T-UNPAID.totalFC + UNPAID.DISCOUNT 
       T-UNPAID.totalLC  = T-UNPAID.totalLC + ABS(LD_DiffLC). 

END.
/* Dump Temptables************/
OUTPUT TO C:\IMS\T-UNPAID.D.
FOR EACH T-UNPAID NO-LOCK:
EXPORT T-UNPAID.
END.
OUTPUT CLOSE.
OUTPUT TO C:\IMS\T-UNPDET.D.
FOR EACH T-UNPDET NO-LOCK:
EXPORT T-UNPDET.
END.
OUTPUT CLOSE.

/***************************************************************/
  
RETURN "".

PROCEDURE Create-T-Unpaid:
/*------------------------------------------------------------------------------
  Purpose: Create Record On T-Unpaid for "RSP#". 
------------------------------------------------------------------------------*/
DEFINE PARAMETER BUFFER B-UNPAID FOR UNPAID. 
DEFINE INPUT PARAMETER PD_Date   AS Date NO-UNDO.
DEFINE INPUT PARAMETER P_AmtFC   AS DEC  NO-UNDO.
DEFINE INPUT PARAMETER P_AmtLC   AS DEC  NO-UNDO.
   
   CREATE  T-UNPAID.
   ASSIGN  T-UNPAID.REFERCODE          = LC_LinkReferCode 
           T-UNPAID.SerialNo           = LI_Serial
           T-UNPAID.pin                = B-UNPAID.PIN
           T-UNPAID.pinSEQ             = B-UNPAID.pinSEQ
           T-UNPAID.Agt_Code           = B-UNPAID.Agt_Code
           T-UNPAID.CollectorCode      = ""
           T-UNPAID.Col_CODE           = B-UNPAID.Col_Code
           T-UNPAID.PRM_STATUS         = "U"
           T-UNPAID.Product            = B-UNPAID.Product
           T-UNPAID.Policy_No          = B-UNPAID.Policy_No
           T-UNPAID.ReferNo            = B-UNPAID.ReferNo
           T-UNPAID.DueDate            = PD_Date
           T-UNPAID.LinkReferCode      = B-UNPAID.ReferCode
           T-UNPAID.LinkSerialNo       = B-UNPAID.SerialNo
           T-UNPAID.Cur_code           = B-UNPAID.Cur_code
           T-UNPAID.totalLC            = P_AmtLC
           T-UNPAID.totalFC            = P_AmtFC
           T-UNPAID.PaidDate           = ?
           T-UNPAID.PaidFC             = 0
           T-UNPAID.PaidLC             = 0
           T-UNPAID.UnclearedFC        = 0
           T-UNPAID.UnclearedLC        = 0
           T-UNPAID.DIFFXCHNG          = 0
           T-UNPAID.DISCOUNT           = 0
           T-UNPAID.ADDDISCOUNTFC      = 0
           T-UNPAID.ADDDISCOUNTLC      = 0
           T-UNPAID.InterestFC         = 0
           T-UNPAID.InterestLC         = 0.
RETURN "".
END PROCEDURE.

PROCEDURE Create-T-UnpDet:
/*------------------------------------------------------------------------------
  Purpose: Create Record On T-UnpDet for "RSP#". 
------------------------------------------------------------------------------*/
DEFINE PARAMETER BUFFER B-UNPAID FOR UNPAID. 
DEFINE INPUT PARAMETER PD_Date   AS Date NO-UNDO.
DEFINE INPUT PARAMETER P_AmtFC   AS DEC  NO-UNDO.
DEFINE INPUT PARAMETER P_AmtLC   AS DEC  NO-UNDO.
    CREATE T-UNPDET.        
    ASSIGN T-UNPDET.ReferCode          = B-UNPAID.ReferCode
           T-UNPDET.SerialNo           = B-UNPAID.SerialNo
           T-UNPDET.DetSeq             = LI_Serial 
           T-UNPDET.DetReferCode       = LC_LinkReferCode
           T-UNPDET.DetSerialNo        = LI_Serial
           T-UNPDET.RecType            = "" 
           T-UNPDET.TotalFC            = P_AmtFC 
           T-UNPDET.TotalLC            = P_AmtLC
           T-UNPDET.DueDate            = PD_Date.
RETURN "".
END PROCEDURE.
