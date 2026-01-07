/*   File: acc\RSPGen.p 
  Purpose: Generate Reschedule of Payments
*/

DEF INPUT PARAMETER PC_ReferCode LIKE UNPAID.ReferCode NO-UNDO.
DEF INPUT PARAMETER PI_SerialNo  LIKE UNPAID.SerialNo NO-UNDO.
DEF INPUT PARAMETER PC_LinkReferCode LIKE UNPAID.ReferCode NO-UNDO.
{incl\sysvar.i}


DEFINE BUFFER B-UNPAID FOR UNPAID.
DEFINE BUFFER S-UNPAID FOR UNPAID.

DEFINE SHARED TEMP-TABLE T-UNPAID NO-UNDO LIKE UNPAID.
DEFINE SHARED TEMP-TABLE T-UNPDET NO-UNDO LIKE UNPDET
       FIELD NDays AS INT LABEL "#Days" FORMAT ">>>,>>9"
       FIELD Ratio AS DEC DECIMALS 9 LABEL "Ratio" FORMAT ">,>>9.999999999"
       FIELD DueDate LIKE UNPAID.DueDate.

DEF VAR dTotIntFC  AS DEC NO-UNDO.
DEF VAR dTotIntLC  AS DEC NO-UNDO.

DEF VAR dTotStpFC  AS DEC NO-UNDO.
DEF VAR dTotStpLC  AS DEC NO-UNDO.
DEF VAR dTotCostFC AS DEC NO-UNDO.
DEF VAR dTotCostLC AS DEC NO-UNDO.
DEF VAR dOrgAmtFC  AS DEC NO-UNDO.
DEF VAR dOrgAmtLC  AS DEC NO-UNDO.
DEF VAR dCYRate    AS DEC DECIMALS 6 NO-UNDO.
DEF VAR dOCYRate   AS DEC DECIMALS 6 NO-UNDO.
DEF VAR cCCurCode  AS CHAR NO-UNDO.

DEF VAR cLCurCode  AS CHAR NO-UNDO.
DEF VAR nLCurDec   AS INT  NO-UNDO.
DEF VAR nCCurDec   AS INT  NO-UNDO.
DEF VAR iSeq       AS INT  NO-UNDO.

DEF VAR iDetSerNo  AS INT NO-UNDO.
DEF VAR LL_Work    AS LOG NO-UNDO.

FIND FIRST SYSENV NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".
ASSIGN cLCurCode = SYSENV.Base_Cur 
       cCCurCode = SYSENV.Budget_Cur.
FIND CURRENCY WHERE CURRENCY.Cur_Code = cLCurCode NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN RETURN "NO-LCUR".
ASSIGN nLCurDec = CURRENCY.Nbr_Dec.   

FIND CURRENCY WHERE CURRENCY.Cur_Code = cCCurCode NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN RETURN "NO-LCUR".
ASSIGN nCCurDec = CURRENCY.Nbr_Dec
       iSeq = 0.

RSP-LOOP:
DO TRANSACTION
   ON ERROR  UNDO RSP-LOOP, RETURN "ERROR"
   ON ENDKEY UNDO RSP-LOOP, RETURN "ERROR"
   ON QUIT   UNDO RSP-LOOP, RETURN "ERROR"
   ON STOP   UNDO RSP-LOOP, RETURN "ERROR":
   FIND UNPAID WHERE UNPAID.ReferCode = PC_ReferCode
                 AND UNPAID.SerialNo = PI_SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN UNDO RSP-LOOP, RETURN "NO-UNPAID".
   ASSIGN dTotIntFC = 0  dTotIntLC = 0
          dTotStpFC = 0  dTotStpLC = 0
          dTotCostFC = 0 dTotCostLC = 0
          dOrgAmtFC = 0  dOrgAmtLC = 0
          dOCYRate = UNPAID.TotalLC / UNPAID.TotalFC
          UNPAID.LinkReferCode = UNPAID.ReferCode
          UNPAID.LinkSerialNo  = UNPAID.SerialNo.
   RUN lib\GetCYRat.p (TODAY, UNPAID.Cur_Code, OUTPUT dCYRate).
   IF RETURN-VALUE <> "" THEN UNDO RSP-LOOP, RETURN "NO-CY-RATE".
   FOR EACH T-UNPDET:
       IF UNPAID.Cur_Code = "01" THEN DO:
          ASSIGN T-UNPDET.InterestLC = T-UNPDET.InterestFC
                 T-UNPDET.OpCostLC   = T-UNPDET.OpCostFC
                 T-UNPDET.StampsLC   = T-UNPDET.StampsLC.
       END.
       ELSE DO:
          ASSIGN T-UNPDET.OrgAmtLC   = ROUND(T-UNPDET.OrgAmtFC * dOCYRate, nLCurDec)
                 T-UNPDET.InterestLC = ROUND(T-UNPDET.InterestFC * dCYRate, nLCurDec)
                 T-UNPDET.OpCostLC   = ROUND(T-UNPDET.OpCostFC * dCYRate, nLCurDec)
                 T-UNPDET.StampsLC   = ROUND(T-UNPDET.StampsFC * dCYRate, nLCurDec).
       END.
       IF T-UNPDET.DetSeq = 0 THEN DO:
          ASSIGN dTotIntFC  = dTotIntFC  + T-UNPDET.InterestFC
                 dTotIntLC  = dTotIntLC  + T-UNPDET.InterestLC
                 dTotStpFC  = dTotStpFC  + T-UNPDET.StampsFC
                 dTotStpLC  = dTotStpLC  + T-UNPDET.StampsLC
                 dTotCostFC = dTotCostFC + T-UNPDET.OpCostFC
                 dTotCostLC = dTotCostLC + T-UNPDET.OpCostLC.
       END.
       ELSE DO:
          ASSIGN iSeq = iSeq + 1
                 dOrgAmtFC = dOrgAmtFC + T-UNPDET.OrgAmtFC
                 dOrgAmtLC = dOrgAmtLC + T-UNPDET.OrgAmtLC.
       END.
       ASSIGN T-UNPDET.TotalLC = T-UNPDET.OrgAmtLC + T-UNPDET.InterestLC +
                                 T-UNPDET.StampsLC + T-UNPDET.OPCostLC.
       IF T-UNPDET.DetSeq > 0 THEN DO:
          CREATE B-UNPAID.
          BUFFER-COPY   UNPAID
                   TO B-UNPAID
               ASSIGN B-UNPAID.ReferCode = PC_LinkReferCode
                      B-UNPAID.SerialNo  = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
                      B-UNPAID.AddDiscountFC = 0
                      B-UNPAID.AddDiscountLC = 0
                      B-UNPAID.Discount = 0
                      B-UNPAID.DueDate = T-UNPDET.DueDate
                      B-UNPAID.InterestFC = T-UNPDET.InterestFC
                      B-UNPAID.InterestLC = T-UNPDET.InterestLC
                      B-UNPAID.LinkReferCode = UNPAID.ReferCode
                      B-UNPAID.LinkSerialNo  = UNPAID.SerialNo
                      B-UNPAID.PaidDate = ?
                      B-UNPAID.PaidFC = 0
                      B-UNPAID.PaidLC = 0
                      B-UNPAID.CollectorCode = ""
                      B-UNPAID.Prm_Status = "U"
                      B-UNPAID.TotalFC = T-UNPDET.TotalFC
                      B-UNPAID.TotalLC = T-UNPDET.TotalLC
                      B-UNPAID.UnclearedFC = 0
                      B-UNPAID.UnclearedLC = 0
.         GET-SerNo:
          REPEAT:
             FIND LAST S-UNPAID WHERE S-UNPAID.ReferCode = PC_LinkReferCode NO-LOCK NO-ERROR.
             IF AVAILABLE S-UNPAID THEN 
                iDetSerNo = S-UNPAID.SerialNo + 1.
             ELSE
                iDetSerNo = 1.
             ASSIGN B-UNPAID.SerialNo  = iDetSerNo NO-ERROR.
             IF NOT ERROR-STATUS:ERROR AND
                iDetSerNo > 0 THEN LEAVE GET-SerNo.
          END.
       END.
       CREATE UNPDET.
       BUFFER-COPY T-UNPDET
                TO   UNPDET
            ASSIGN   UNPDET.DetSeq = iSeq
                     UNPDET.DetReferCode = PC_LinkReferCode
                     UNPDET.DetSerialNo  = iDetSerNo.
   END.
   ASSIGN UNPAID.Prm_Status = "W"
          UNPAID.CollectorCode = ""
          UNPAID.PaidFC = UNPAID.PaidFC + dOrgAmtFC
          UNPAID.PaidLC = UNPAID.PaidLC + dOrgAmtLC
          UNPAID.UnclearedFC = dOrgAmtFC
          UNPAID.UnclearedLC = dOrgAmtLC
          UNPAID.PaidDate = TODAY.

   IF dTotIntFC <> 0 THEN DO:
      /* Generate a/c Document */
   END.
   IF dTotStpFC <> 0 THEN DO:
      /* Generate a/c Document */
   END.
   IF dTotCostFC <> 0 THEN DO:
      /* Generate a/c Document */
   END.
   IF GL_Develop THEN DO:
      LL_Work = no.
      MESSAGE "ROLL-BACK Option" SKIP(1)
              "Would you like to Commit?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN DO:
         RUN DumpResults.
         UNDO RSP-LOOP, RETURN "ROLLED-BACK".
      END.
   END.
END. /* TRANSACTION */
RETURN "".

PROCEDURE DumpResults :
DO:
   OUTPUT TO VALUE(GC_Dir + "RSPDet.prn") PAGED PAGE-SIZE 240.

   DISPLAY "MAIN UNPAID RECORD..." WITH FRAME DUMP-01 DOWN STREAM-IO WIDTH 240.
   DISPLAY UNPAID WITH FRAME DUMP-02 1 COL STREAM-IO WIDTH 240.
   PAGE.
   DISPLAY "UNPDET RECORDS..." WITH FRAME DUMP-03 DOWN STREAM-IO WIDTH 240.
   FOR EACH UNPDET WHERE UNPDET.ReferCode = UNPAID.ReferCode
                     AND UNPDET.SerialNo  = UNPAID.SerialNo NO-LOCK:
       DISPLAY UNPDET.DetSeq COLUMN-LABEL "Seq" FORMAT ">>>9"
               UNPDET.DetReferCode COLUMN-LABEL "Ref" 
               UNPDET.DetSerialNo  COLUMN-LABEL "Serial#" 
               UNPDET.OrgAmtFC AT 25
               UNPDET.InterestFC 
               UNPDET.OpCostFC
               UNPDET.StampsFC 
               UNPDET.TotalFC
               UNPDET.OrgAmtLC AT 25 NO-LABEL
               UNPDET.InterestLC NO-LABEL
               UNPDET.OpCostLC NO-LABEL
               UNPDET.StampsLC NO-LABEL
               UNPDET.TotalLC NO-LABEL
          WITH FRAME DUMP-04 DOWN STREAM-IO WIDTH 240.
       /* DOWN 1 WITH FRAME DUMP-04. */
   END.
   PAGE.
   DISPLAY "UNPAID RECORDS..." WITH FRAME DUMP-06 DOWN STREAM-IO WIDTH 240.
   FOR EACH UNPDET WHERE UNPDET.ReferCode = UNPAID.ReferCode
                     AND UNPDET.SerialNo  = UNPAID.SerialNo NO-LOCK,
       EACH B-UNPAID WHERE B-UNPAID.ReferCode = UNPDET.DetReferCode
                       AND B-UNPAID.SerialNo  = UNPDET.DetSerialNo NO-LOCK:
       DISPLAY UNPDET.DetSeq COLUMN-LABEL "Seq" FORMAT ">>>9"
               UNPDET.ReferCode COLUMN-LABEL "Ref"
               UNPDET.SerialNo  COLUMN-LABEL "Serial#"
               B-UNPAID.TotalFC AT 25
               B-UNPAID.InterestFC
               B-UNPAID.PaidLC
               B-UNPAID.UnclearedFC
               B-UNPAID.DueDate 
               B-UNPAID.PIN
               B-UNPAID.PINSeq FORMAT ">>9"
               B-UNPAID.Agt_Code 
               B-UNPAID.CollectorCode 
               B-UNPAID.Col_Code 
               B-UNPAID.Cur_Code 
               
B-UNPAID.Product
               B-UNPAID.Policy_No 
               B-UNPAID.Prm_Status 
               B-UNPAID.ReferNo 
               B-UNPAID.TotalLC AT 25  NO-LABEL
               B-UNPAID.InterestLC NO-LABEL
               B-UNPAID.PaidLC NO-LABEL
               B-UNPAID.UnclearedLC NO-LABEL
               "Ref:" B-UNPAID.ReferCode + TRIM(STRING(B-UNPAID.SerialNo)) FORMAT "X(20)"
          WITH FRAME DUMP-05 DOWN STREAM-IO WIDTH 240.
       /* DOWN 1 WITH FRAME DUMP-05. */
   END.
   OUTPUT CLOSE.
   RUN util\ViewFilD.w (GC_Dir + "RSPDet.prn").
   RETURN "".
END.
END PROCEDURE.
