DEF PARAMETER BUFFER POLCOM     FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT    FOR PRODUCT.
DEF INPUT  PARAMETER PD_KclDate AS DATE NO-UNDO.
DEF OUTPUT PARAMETER PD_AmdPrem AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_TotPrem AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_TotChrg AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_TotDisc AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_Issued  AS DATE NO-UNDO.
DEF OUTPUT PARAMETER PD_CVRate  AS DEC  NO-UNDO.

DEF VAR LI_Round        AS INT NO-UNDO.
DEF VAR LI_RoundLC      AS INT NO-UNDO.
DEF VAR LD_Ratio        AS DEC NO-UNDO.
DEF VAR LD_AmdPremLC    AS DEC NO-UNDO.
DEF VAR LI_SuspDays     AS INT NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.

DEF TEMP-TABLE T-ENDFYL NO-UNDO
    FIELD T-Inception   AS DATE
    FIELD T-Expiry      AS DATE
    FIELD T-Issued      AS DATE
    FIELD T-Endno       AS INT
    FIELD T-PolSerNo    AS INT
    FIELD T-Net         LIKE SUBFYL.FC_Net 
    FIELD T-Premium     LIKE SUBFYL.FC_Net 
    FIELD T-RIPathList  AS CHAR
    FIELD T-RIPRemList  AS CHAR
    INDEX T-ENDFYL T-Inception.

FIND CURRENCY WHERE CURRENCY.Cur_Code = "01" NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN DO:
     MESSAGE "Serious Error - Currency:" POLCOM.Cur_Code "was DELETED!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
ASSIGN LI_RoundLC = CURRENCY.Nbr_Dec.

FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN DO:
     MESSAGE "Serious Error - Currency:" POLCOM.Cur_Code "was DELETED!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
ASSIGN PD_TotPrem = 0
       PD_TotChrg = 0
       PD_AmdPrem = 0
       PD_TotDisc = 0
       LD_AmdPremLC = 0
       LI_Round     = CURRENCY.Nbr_Dec.

IF PRODUCT.Category = "M" THEN DO:
   ASSIGN PD_AmdPrem = 0.
          PD_Issued  = POLCOM.Issued.
   IF PRODUCT.Open_Cover AND
      POLCOM.Policy_Seq > 0 THEN DO:
      FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                        AND SUBFYL.Policy_No = POLCOM.Policy_No 
                        AND SUBFYL.FC_Net    <> 0 NO-LOCK,
          EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo  = SUBFYL.Pol_SerNo
                          AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq NO-LOCK:
          ASSIGN PD_AmdPrem   = PD_AmdPrem   + SUBFYL.FC_Net
                 LD_AmdPremLC = LD_AmdPremLC + SUBFYL.LC_Net
                 PD_Issued    = (IF SUBFYL.Sub_Type = "0" THEN SUBFYL.Issued ELSE PD_Issued)
                 PD_TotPrem   = PD_TotPrem + SUBFYL.FC_Net
                 PD_TotChrg   = PD_TotChrg + SUBFYL.FC_Charges + SUBFYL.FC_Cost
                 PD_TotDisc   = PD_TotDisc + SUBFYL.Discount   + SUBFYL.AddDiscount.
      END.
   END.
   ELSE DO:
      FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                        AND SUBFYL.Policy_No = POLCOM.Policy_No 
                        AND SUBFYL.FC_Net    <> 0 NO-LOCK,
          EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo /*
                          AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq */ NO-LOCK:
          ASSIGN PD_AmdPrem   = PD_AmdPrem   + SUBFYL.FC_Net
                 LD_AmdPremLC = LD_AmdPremLC + SUBFYL.LC_Net
                 PD_Issued    = (IF SUBFYL.Sub_Type = "0" THEN SUBFYL.Issued ELSE PD_Issued)
                 PD_TotPrem   = PD_TotPrem + SUBFYL.FC_Net
                 PD_TotChrg   = PD_TotChrg + SUBFYL.FC_Charges + SUBFYL.FC_Cost
                 PD_TotDisc   = PD_TotDisc + SUBFYL.Discount   + SUBFYL.AddDiscount.
      END.
   END.
   ASSIGN PD_AmdPrem   = - PD_AmdPrem
          LD_AmdPremLC = - LD_AmdPremLC
          PD_TotDisc   = - PD_TotDisc.
   IF POLCOM.Cur_Code = "01" THEN PD_CVRate = 1.
                             ELSE PD_CVRate = LD_AmdPremLC / PD_AmdPrem.
   RETURN "".
END.
RUN insur\SuspDays.p(BUFFER POLCOM, OUTPUT LI_SuspDays).
FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                  AND SUBFYL.Policy_No = POLCOM.Policy_No 
                  AND SUBFYL.FC_Net    <> 0
                  AND SUBFYL.Inception >= POLCOM.Inception 
                  AND (SUBFYL.Expiry + LI_SuspDays) >= PD_KclDate NO-LOCK,
    EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = SUBFYL.Pol_SerNo NO-LOCK:
    CREATE T-ENDFYL.
    ASSIGN T-Inception   = SUBFYL.Inception
           T-Expiry      = SUBFYL.Expiry + LI_SuspDays
           T-Issued      = SUBFYL.Issued
           T-Endno       = SUBFYL.Endors_No
           T-PolSerNo    = SUBFYL.Pol_SerNo
           T-Net         = SUBFYL.FC_Net
           T-Premium     = 0
           T-RIPathList  = ""
           T-RIPremList  = "".
    IF PRODUCT.Long_Term THEN DO:
       IF T-Expiry > PD_KclDate THEN DO:
          ASSIGN PD_TotPrem = PD_TotPrem + SUBFYL.FC_Net
                 PD_TotChrg = PD_TotChrg + SUBFYL.FC_Charges + SUBFYL.FC_Cost.
          IF T-Inception < PD_KclDate THEN DO:
             ASSIGN LD_Ratio     = (T-Expiry - PD_KclDate) / (T-Expiry - T-Inception)
                    PD_AmdPrem   = PD_AmdPrem   - ROUND(SUBFYL.FC_Net * LD_Ratio, LI_Round)
                    LD_AmdPremLC = LD_AmdPremLC - ROUND(SUBFYL.LC_Net * LD_Ratio, LI_RoundLC)
                    PD_TotDisc   = PD_TotDisc - ROUND((SUBFYL.Discount + SUBFYL.AddDiscount) * LD_Ratio, LI_Round).
          END.
          ELSE DO:
             ASSIGN PD_AmdPrem   = PD_AmdPrem   - SUBFYL.FC_Net
                    LD_AmdPremLC = LD_AmdPremLC - SUBFYL.LC_Net
                    PD_TotDisc   = PD_TotDisc - (SUBFYL.Discount + SUBFYL.AddDiscount).
          END.
       END.
    END.
    ELSE DO:
       ASSIGN PD_TotPrem = PD_TotPrem + SUBFYL.FC_Net.
       IF T-Inception < PD_KclDate THEN DO:
          ASSIGN LD_Ratio = (T-Expiry - PD_KclDate) / (T-Expiry - T-Inception).
          
          ASSIGN PD_AmdPrem   = PD_AmdPrem   - ROUND(SUBFYL.FC_Net * LD_Ratio, LI_Round)
                 LD_AmdPremLC = LD_AmdPremLC - ROUND(SUBFYL.LC_Net * LD_Ratio, LI_RoundLC)
                 PD_TotChrg   = PD_TotChrg + ROUND(SUBFYL.FC_Charges + SUBFYL.FC_Cost * LD_Ratio, LI_Round)
                 PD_TotDisc   = PD_TotDisc - ROUND((SUBFYL.Discount + SUBFYL.AddDiscount) * LD_Ratio, LI_Round).
       END.
       ELSE DO:
          ASSIGN PD_AmdPrem   = PD_AmdPrem   - SUBFYL.FC_Net
                 LD_AmdPremLC = LD_AmdPremLC - SUBFYL.LC_Net
                 PD_TotChrg   = PD_TotChrg + (SUBFYL.FC_Charges + SUBFYL.FC_Cost)
                 PD_TotDisc   = PD_TotDisc - (SUBFYL.Discount + SUBFYL.AddDiscount).
       END.
       /* MESSAGE PD_AmdPrem. */
       /*
       ASSIGN PD_TotPrem = PD_TotPrem + SUBFYL.FC_Net
              PD_TotChrg = PD_TotChrg + SUBFYL.FC_Charges + SUBFYL.FC_Cost
              PD_TotDisc = PD_TotDisc - (SUBFYL.Discount + SUBFYL.AddDiscount).
       */
    END.
END.
FIND LAST T-ENDFYL WHERE T-Inception <= PD_KclDate NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-ENDFYL THEN
   PD_Issued = POLCOM.Issued.
ELSE 
   PD_Issued = T-ENDFYL.T-Issued.

/*
IF NOT PRODUCT.Long_Term THEN DO:
   ASSIGN LD_Ratio   = (POLCOM.Next_Premium - PD_KclDate) / (POLCOM.Next_Premium - POLCOM.Inception).
   MESSAGE "Inception:" POLCOM.Inception SKIP
           "Next Premium:" POLCOM.Next_Premium SKIP
           "Cancellation on:" PD_KclDate SKIP
           "Total Premium:" PD_TotPrem SKIP
           "Ratio:" LD_Ratio.
   ASSIGN PD_AmdPrem = - ROUND(PD_TotPrem * LD_Ratio, LI_Round)
          PD_TotDisc = - ROUND(PD_TotDisc * LD_Ratio, LI_Round).
END.
*/
IF PD_KclDate = POLCOM.Next_Premium OR
   PD_AmdPrem > 0 THEN
   ASSIGN PD_AmdPrem = 0
          PD_CVRate  = 0.
ELSE DO:
   IF POLCOM.Cur_Code = "01" THEN PD_CVRate = 1.
                             ELSE PD_CVRate = LD_AmdPremLC / PD_AmdPrem.
END.
RETURN "".

/* eof insur\KclPrem.p */
