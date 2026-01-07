DEF INPUT PARAMETER PC_PaySchd  AS CHAR   NO-UNDO.
DEF INPUT PARAMETER LL_End      AS LOG    NO-UNDO.
DEF INPUT PARAMETER pIssued     AS DATE   NO-UNDO.

DEF SHARED VAR GL_DEVELOP AS LOG  NO-UNDO.

DEFINE SHARED TEMP-TABLE T-UNPAID NO-UNDO LIKE UNPAID.

DEFINE SHARED TEMP-TABLE X-UNPAID NO-UNDO LIKE UNPAID.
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

DEF VAR LI_Serial   AS INT   NO-UNDO.
DEF VAR LI_Seq      AS INT   NO-UNDO.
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
DEF VAR LD_Date     AS DATE  NO-UNDO.
DEF VAR LD_Rate     AS DEC   NO-UNDO.
DEF VAR LC_LinkReferCode LIKE UNPAID.ReferCode NO-UNDO INIT "RSP#".

FIND LAST X-UNPAID NO-LOCK NO-ERROR.
IF NOT AVAILABLE X-UNPAID THEN RETURN "NO-XUNPAID".

ASSIGN LD_PAIDFC   = X-UNPAID.PaidFC  
       LD_PAIDLC   = X-UNPAID.PaidLC
       LD_TotalFC  = X-UNPAID.TotalFC
       LD_TotalLC  = X-UNPAID.TotalLC.
IF X-UNPAID.DISCOUNT <> 0 THEN DO:
   ASSIGN LD_TotalFC  = X-UNPAID.TotalFC - X-UNPAID.DISCOUNT  
          LD_RATE     = ROUND((X-UNPAID.TotalLC / X-UNPAID.TotalFC),2)
          LD_TotalLC  = LD_TotalFC * LD_RATE.
END.
       
LI_TotIter = NUM-ENTRIES(PC_PaySchd, ",").
REPEAT LI_Iter = 1 TO LI_TotIter:
   LC_EntryVal = ENTRY(LI_Iter,PC_PaySchd).
   ASSIGN LD_PerCent = DEC(ENTRY(1,LC_EntryVal,":"))
          LI_NbrMM   = INT(ENTRY(2,LC_EntryVal,":"))
          LD_DATE    = pIssued.
   RUN lib\ADDmth.p (input-output LD_DATE, input LI_NbrMM).
   CREATE  T-Payments.
   ASSIGN T-Payments.T-Date     = LD_DATE
          T-Payments.T-PerCent  = LD_PerCent
          T-Payments.T-AmtFC    = ROUND((LD_TotalFC * LD_PerCent) / 100 , 2) 
          T-Payments.T-AmtLC    = ROUND((LD_TotalLC * LD_PerCent) / 100 , 0).
   ASSIGN LD_TotFC = LD_TotFC + T-Payments.T-AmtFC
          LD_TotLC = LD_TotLC + T-Payments.T-AmtLC.
END.

IF GL_Develop THEN DO:
   OUTPUT TO C:\IMS\T-Payments.D.
   FOR EACH T-Payments NO-LOCK:
       EXPORT T-Payments.
   END.
   OUTPUT CLOSE.
END.
FIND FIRST T-Payments NO-ERROR.
IF NOT AVAILABLE T-Payments THEN RETURN "NO-T-Payments".
LD_Diff = LD_TotFC - LD_TotalFC.
IF LD_Diff < 0 THEN T-Payments.T-AmtFC = T-Payments.T-AmtFC + ABS(LD_Diff).
               ELSE T-Payments.T-AmtFC = T-Payments.T-AmtFC - ABS(LD_Diff).
ASSIGN LD_Diff   = LD_TotLC - LD_TotalLC
       LD_DiffLC = X-UNPAID.TotalLC - LD_TotLC.
IF LD_Diff < 0 THEN T-Payments.T-AmtLC = T-Payments.T-AmtLC + ABS(LD_Diff).
               ELSE T-Payments.T-AmtLC = T-Payments.T-AmtLC - ABS(LD_Diff).
ASSIGN LD_TotFC   = 0
       LD_TotLC   = 0
       LD_TotPer  = 0.
FIND FIRST T-Payments NO-LOCK NO-ERROR.
IF LL_END = yes THEN DO:
   FOR EACH T-Payments WHERE T-Payments.T-Date <= TODAY:
       ASSIGN LD_TotFC   = LD_TotFC  + T-Payments.T-AmtFC
              LD_TotLC   = LD_TotLC  + T-Payments.T-AmtLC
              LD_TotPer  = LD_TotPer + T-Payments.T-PerCent.
       DELETE T-Payments.
   END.             
   IF LD_TotPer <> 0 THEN DO:
      CREATE  T-Payments.
      ASSIGN T-Payments.T-Date     = TODAY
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
FIND LAST T-UNPAID WHERE T-UNPAID.REFERCODE = LC_LinkReferCode NO-LOCK NO-ERROR.
IF AVAILABLE T-UNPAID THEN LI_Serial = T-UNPAID.SerialNo + 1.
RUN Create-T-UnpDet (TODAY, 0, 0, 0). /*CREATE UNPDET HEADER*/
LI_Seq = 0.
FOR EACH T-Payments NO-LOCK:
    ASSIGN LI_Serial = LI_Serial + 1
           LI_Seq = LI_Seq + 1.
   RUN Create-T-Unpaid (T-Payments.T-Date, T-Payments.T-AmtFC, T-Payments.T-AmtLC).
   RUN Create-T-UnpDet (T-Payments.T-Date, T-Payments.T-AmtFC, T-Payments.T-AmtLC, LI_Seq).
END.
/****Apply Discount to Last Unpaid Record in payment schedule if Exists *******/
IF X-UNPAID.DISCOUNT <> 0 THEN DO:
FIND T-UNPAID WHERE T-UNPAID.REFERCODE = LC_LinkReferCode 
                AND T-UNPAID.SerialNo  = LI_Serial NO-ERROR.
IF NOT AVAILABLE T-UNPAID THEN RETURN "NO-T-UNPAID".
ASSIGN T-UNPAID.DISCOUNT = X-UNPAID.DISCOUNT
       T-UNPAID.totalFC  = T-UNPAID.totalFC + X-UNPAID.DISCOUNT 
       T-UNPAID.totalLC  = T-UNPAID.totalLC + ABS(LD_DiffLC). 
END.
/* Dump Temptables************/
IF GL_Develop THEN DO:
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
END.

/***************************************************************/
  
RETURN "".

PROCEDURE Create-T-Unpaid:
/*------------------------------------------------------------------------------
  Purpose: Create Record On T-Unpaid for "RSP#". 
------------------------------------------------------------------------------*/
DEFINE INPUT PARAMETER PD_Date   AS Date NO-UNDO.
DEFINE INPUT PARAMETER P_AmtFC   AS DEC  NO-UNDO.
DEFINE INPUT PARAMETER P_AmtLC   AS DEC  NO-UNDO.
   
   CREATE  T-UNPAID.
   ASSIGN  T-UNPAID.REFERCODE          = LC_LinkReferCode 
           T-UNPAID.SerialNo           = LI_Serial
           T-UNPAID.pin                = X-UNPAID.PIN
           T-UNPAID.pinSEQ             = X-UNPAID.pinSEQ
           T-UNPAID.Agt_Code           = X-UNPAID.Agt_Code
           T-UNPAID.CollectorCode      = X-UNPAID.CollectorCode
           T-UNPAID.Col_CODE           = X-UNPAID.Col_Code
           T-UNPAID.PRM_STATUS         = "U"
           T-UNPAID.Product            = X-UNPAID.Product
           T-UNPAID.Policy_No          = X-UNPAID.Policy_No
           T-UNPAID.ReferNo            = X-UNPAID.ReferNo
           T-UNPAID.DueDate            = PD_Date
           T-UNPAID.LinkReferCode      = X-UNPAID.ReferCode
           T-UNPAID.LinkSerialNo       = X-UNPAID.SerialNo
           T-UNPAID.Cur_code           = X-UNPAID.Cur_code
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
DEFINE INPUT PARAMETER PD_Date   AS Date NO-UNDO.
DEFINE INPUT PARAMETER P_AmtFC   AS DEC  NO-UNDO.
DEFINE INPUT PARAMETER P_AmtLC   AS DEC  NO-UNDO.
DEFINE INPUT PARAMETER P_Seq     AS INT  NO-UNDO.
    CREATE T-UNPDET.        
    ASSIGN T-UNPDET.ReferCode          = X-UNPAID.ReferCode
           T-UNPDET.SerialNo           = X-UNPAID.SerialNo
           T-UNPDET.DetSeq             = P_Seq
           T-UNPDET.DetReferCode       = LC_LinkReferCode
           T-UNPDET.DetSerialNo        = LI_Serial
           T-UNPDET.RecType            = "" 
           T-UNPDET.TotalFC            = P_AmtFC 
           T-UNPDET.TotalLC            = P_AmtLC
           T-UNPDET.DueDate            = PD_Date.
           
RETURN "".
END PROCEDURE.
