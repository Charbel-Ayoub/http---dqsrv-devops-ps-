/*  File: insur\lib\PolicyReserves.p
 Purpose: Compute One Policy Earned & Reserves as at dDate
*/

&SCOPED-DEFINE MARINE-PRODUCT       (PRODUCT.Category = "M")
&SCOPED-DEFINE OPEN-COVER           PRODUCT.Open_Cover
&SCOPED-DEFINE MARINE-PCT           .25
&SCOPED-DEFINE HEALTH-PRODUCT       (PRODUCT.Category = "H")
&SCOPED-DEFINE LIFE-PRODUCT         (PRODUCT.Category = "L")
&SCOPED-DEFINE SINGLE-PREMIUM       (POLCOM.Pay_Frq = "S")

DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF INPUT  PARAMETER iCur           AS INT  NO-UNDO.  /* 1=FC, 2=LC, 3=CC */
DEF INPUT  PARAMETER cCCCur         AS CHAR NO-UNDO.
DEF INPUT  PARAMETER dDate          AS DATE NO-UNDO.
DEF INPUT  PARAMETER dIssued        AS DATE NO-UNDO.
DEF OUTPUT PARAMETER dEarned        AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER dReserves      AS DEC  NO-UNDO.

DEF BUFFER B-POLCOM     FOR POLCOM.

DEF VAR LD_BegYear      AS DATE NO-UNDO.
DEF VAR LD_Inception    AS DATE NO-UNDO.
DEF VAR LD_SubInception AS DATE NO-UNDO.
DEF VAR LD_IssuedPrm    AS DEC  NO-UNDO.
DEF VAR LD_EarnedPrm    AS DEC  NO-UNDO.
DEF VAR LD_PrmReserv    AS DEC  NO-UNDO.
DEF VAR dEarnedRatio    AS DEC  NO-UNDO.
DEF VAR dEarnedPrm      AS DEC  NO-UNDO.
DEF VAR dPrmReserv      AS DEC  NO-UNDO.
DEF VAR iRound          AS INT  NO-UNDO.
DEF VAR dNetPrem        AS DEC  NO-UNDO.
DEF VAR dCYRate         AS DEC  DECIMALS 6 NO-UNDO.

ASSIGN dEarned    = 0
       dReserves  = 0
       iRound     = 0
       LD_BegYear = dDate.

RUN lib\SubMth.p (INPUT-OUTPUT LD_BegYear, 12).
LD_BegYear = LD_BegYear + 1.
/*
IF {&MARINE-PRODUCT} THEN DO:
   IF POLCOM.Inception < LD_BegYear THEN DO:
      IF NOT CAN-FIND(FIRST SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                                     AND SUBFYL.Policy_No = POLCOM.Policy_No
                                     AND SUBFYL.FC_Net > 0
                                     AND SUBFYL.Issued >= LD_BegYear NO-LOCK)
         THEN RETURN "".
   END.
   ELSE DO:
      IF POLCOM.Expiry <= dDate THEN RETURN "".
   END.
END.
*/
ASSIGN LD_IssuedPrm = 0
       LD_EarnedPrm = 0
       LD_PrmReserv = 0
       LD_Inception = (IF PRODUCT.WholePeriod /*OR POLCOM.Pay_Frq = "S" *MC* */
                          THEN DATE(01,01,1900) 
                          ELSE POLCOM.Inception).
IF NOT PRODUCT.WholePeriod AND 
   POLCOM.Inception >= dDate AND
   dDate < TODAY THEN DO:
   FIND LAST B-POLCOM WHERE B-POLCOM.Rec_Type  = "2"
                        AND B-POLCOM.PRODUCT   = POLCOM.PRODUCT
                        AND B-POLCOM.POLICY_NO = POLCOM.POLICY_NO
                        AND B-POLCOM.EXPIRY   >= dDate NO-LOCK NO-ERROR.
   IF AVAILABLE B-POLCOM THEN DO:
      ASSIGN LD_Inception = B-POLCOM.Inception.
   END.
END.

SUBSCRIPTION-RECORD:
FOR EACH SUBFYL WHERE SUBFYL.Product    = POlCOM.Product
                  AND SUBFYL.Policy_No  = POLCOM.Policy_No
                  AND SUBFYL.LC_Net    <> 0
                  AND SUBFYL.Inception >= LD_Inception
                  AND SUBFYL.Issued    <= dDate NO-LOCK:
    IF dIssued <> ? AND
       SUBFYL.Issued < dIssued THEN NEXT SUBSCRIPTION-RECORD.

    IF {&OPEN-COVER} AND
       SUBFYL.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT SUBSCRIPTION-RECORD.

    IF SUBFYL.Issued < LD_BegYear AND
       SUBFYL.Expiry < LD_BegYear THEN NEXT SUBSCRIPTION-RECORD.
        
    IF {&MARINE-PRODUCT} THEN DO:
       IF SUBFYL.Issued < LD_BegYear THEN DO:
          ASSIGN dEarnedRatio = 1.
       END.
       ELSE DO:
          IF SUBFYL.Inception > dDate THEN DO:
             ASSIGN dEarnedRatio = 0.
          END.
          ELSE DO:
             ASSIGN dEarnedRatio = 1 - {&MARINE-PCT}.
          END.
       END.
    END. 
    ELSE DO:
       IF SUBFYL.Expiry <= dDate THEN DO:
          ASSIGN dEarnedRatio = 1.
       END.
       ELSE DO:
          IF SUBFYL.Inception > dDate THEN DO:
             ASSIGN dEarnedRatio = 0.
          END.
          ELSE DO:
             ASSIGN dEarnedRatio = ((dDate - SUBFYL.Inception) + .5) /
                                   (SUBFYL.Expiry - SUBFYL.Inception).
          END.
       END.
    END.
    CASE iCur:
         WHEN 1 THEN dNetPrem = SUBFYL.FC_Net.
         WHEN 2 THEN dNetPrem = SUBFYL.LC_Net.
         WHEN 3 THEN DO:
              IF SUBFYL.Cur_Code = cCCCur THEN DO:
                 dNetPrem = SUBFYL.FC_Net.
              END.
              ELSE DO:
                 RUN lib\GetCYRat.p (SUBFYL.Issued, cCCCur, OUTPUT dCYRate).
                 IF RETURN-VALUE <> "" THEN DO:
                    RUN lib\GetCYRat.p (TODAY, cCCCur, OUTPUT dCYRate).
                 END.
                 dNetPrem = ROUND(SUBFYL.LC_Net / dCYRate, 2).
              END.
          END.
    END CASE.

    ASSIGN LD_IssuedPrm = LD_IssuedPrm + dNetPrem
           dEarnedPrm   = ROUND(dNetPrem * dEarnedRatio, iRound)
           dPrmReserv   = (dNetPrem - dEarnedPrm).
     ASSIGN LD_EarnedPrm = LD_EarnedPrm + dEarnedPrm
           LD_PrmReserv = LD_PrmReserv + dPrmReserv.

    /*     MESSAGE dDate "-" SUBFYL.Inception "-" SUBFYL.Expiry SKIP
            "Earned%:" dEarnedRatio SKIP(1)
            "Net:" dNetPrem  " - Total Issued:" LD_IssuedPrm SKIP
            "Earned:" dEarnedPrm " - Total Earned:" LD_EarnedPrm SKIP
            "Reserves:" dPrmReserv " - Total Reserves:" LD_PrmReserv SKIP.
    */      

END. /* SUBSCRIPTION-RECORD */

IF (INDEX("XC", POLCOM.Status_Code) > 0 AND
    dIssued <> ? AND POLCOM.Status_Date <= dIssued) OR
   (LD_PrmReserv < 0) THEN DO:
   ASSIGN dEarnedPrm = LD_IssuedPrm
          dPrmReserv = 0.
END.
IF LD_IssuedPrm <= 0 THEN DO:
   ASSIGN dEarned   = 0
          dReserves = 0.
   RETURN "".
END.
ASSIGN dEarned   = LD_EarnedPrm
       dReserves = LD_PrmReserv.
IF INDEX("AIS",POLCOM.Status_Code) = 0 AND
   POLCOM.Status_Date <= dDate THEN DO:
   ASSIGN dEarned = LD_IssuedPrm
          dReserves = 0.
END.       
RETURN "".
       
