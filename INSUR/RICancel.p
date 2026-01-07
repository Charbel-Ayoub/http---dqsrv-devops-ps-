/*   File: insur\RICancel.p
  Purpose: Cancellation Reverse Related R/I Cessions (TTY and Facultative)
*/

DEF PARAMETER BUFFER POLCOM     FOR  POLCOM.
DEF PARAMETER BUFFER PRODUCT    FOR  PRODUCT.
DEF INPUT PARAMETER PD_NetPrem  AS DEC  NO-UNDO.
DEF INPUT PARAMETER PI_EndorsNo AS INT  NO-UNDO.

{incl\sysvar.i}

DEF VAR LI_PolSerNo AS INT      NO-UNDO.
DEF VAR LI_PathSeq  AS INT      NO-UNDO.
DEF VAR LI_CSerNo   AS INT      NO-UNDO.
DEF VAR LI_FCSerNo   AS INT      NO-UNDO.
DEF VAR LI_Work     AS INT      NO-UNDO.
DEF VAR LI_PolYear  AS INT      NO-UNDO.
DEF VAR LI_AmdNo    AS INT      NO-UNDO.
DEF VAR LC_Work     AS CHAR     NO-UNDO.
DEF VAR LC_RecSign  AS CHAR     NO-UNDO.
DEF VAR i           AS INT      NO-UNDO.
DEF VAR j           AS INT      NO-UNDO.
DEF VAR k           AS INT      NO-UNDO.
DEF VAR LD_EndDate  AS DATE     NO-UNDO.
DEF VAR LD_Ratio    AS DEC      NO-UNDO.
DEF VAR LD_Prem     AS DEC      NO-UNDO.
DEF VAR LC_PremList AS CHAR     NO-UNDO.
DEF VAR LD_TotRIPrem AS DEC     NO-UNDO.
DEF VAR LD_TInitPrem AS DEC     NO-UNDO.
DEF VAR LR_MaxCRecID AS RECID   NO-UNDO.
DEF VAR LD_MaxRIPrem AS DEC     NO-UNDO.
DEF VAR LD_FacRIPrem AS DEC     NO-UNDO.
DEF VAR LD_RIDifPrem AS DEC     NO-UNDO.
DEF VAR LI_NbrCess   AS INT     NO-UNDO.
DEF VAR LL_BackDate  AS LOG     NO-UNDO.
DEF VAR LI_Days      AS INT     NO-UNDO.
DEF VAR LC_AcDocNo   AS CHAR    NO-UNDO.
DEF VAR LI_CurDec    AS INT     NO-UNDO.
DEF VAR LI_SuspDays  AS INT     NO-UNDO.
DEF VAR dRIDif       AS DEC     NO-UNDO.
DEF VAR LI_FPol_SerNo  AS INT     NO-UNDO.
DEF VAR f              AS INT      NO-UNDO.
DEF VAR cPol_SerNos    AS CHAR NO-UNDO.

DEF BUFFER B-POLCOM      FOR POLCOM.
DEF BUFFER B-CESSION     FOR CESSION.
DEF BUFFER B-FACESS      FOR FACESS.
DEF TEMP-TABLE T-CESSION NO-UNDO LIKE CESSION.
DEF TEMP-TABLE T-FACESS  NO-UNDO LIKE FACESS.

IF PD_NetPrem = 0 AND
   POLCOM.Expiry = POLCOM.Next_Premium THEN RETURN "".
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-C/Y".
ASSIGN LI_CurDec   = INTEGER(ENTRY(3,LC_Work))
       LI_PolSerNo = POLCOM.Pol_SerNo
       LD_EndDate  = (IF POLCOM.Status_Code <> "I"
                         THEN POLCOM.Status_Date     /* Cancellation Date */
                         ELSE POLCOM.Next_Premium)
       LI_CSerNo   = 0
       LL_BackDate = no
       LI_SuspDays = 0.
IF LOOKUP("FRQ-RI", PRODUCT.ProductScope) > 0 OR 
   LOOKUP("MTH-RI", PRODUCT.ProductScope) > 0 THEN DO:
   FIND FIRST SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                       AND SUBFYL.Policy_No = POLCOM.Policy_No
                       AND SUBFYL.Endors_No = PI_EndorsNo NO-LOCK NO-ERROR.
   IF AVAILABLE SUBFYL THEN DO:
      LD_EndDate = SUBFYL.Inception.
   END.
END.
IF PRODUCT.Category <> "M" THEN DO:
   IF POLCOM.EndInception <> ? AND
      POLCOM.EndInception >= LD_EndDate THEN /*Marie*/
      LL_BackDate = yes.
   IF POLCOM.Next_Premium <> POLCOM.Expiry AND 
      LOOKUP("NO-RI", PRODUCT.ProductScope) = 0 AND
      LOOKUP("FRQ-RI", PRODUCT.ProductScope) = 0 AND
      LOOKUP("MTH-RI", PRODUCT.ProductScope) = 0 THEN
      LL_BackDate = yes.
   RUN insur\SuspDays.p(BUFFER POLCOM, OUTPUT LI_SuspDays).
END.

IF NOT Product.AlProduct THEN ASSIGN ll_BackDate = YES. /* Marie*/
IF PRODUCT.Long_Term THEN DO:
   ASSIGN LC_Work    = STRING(POLCOM.Policy_Seq,"9999")
          LI_PolYear = INTEGER(SUBSTR(LC_Work,1,2))
          LI_AmdNo   = INTEGER(SUBSTR(LC_Work,3,2)).
   IF LI_AmdNo = 0 THEN
      LI_CSerNo = POLCOM.Policy_Seq * 100.
   ELSE
      LI_CSerNo = POLCOM.Policy_Seq * 100. /* 0. */
END.
ASSIGN LD_TotRIPrem = 0
       LR_MaxCRecID = ?
       LD_MaxRIPrem = 0
       LD_TInitPrem = 0
       LI_NbrCess   = 0.

/* FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                   AND CESSION.Policy_No  = POLCOM.Policy_No
                   AND CESSION.Pol_SerNo  = LI_PolSerNo NO-LOCK: */
FOR EACH CESSION WHERE CESSION.Product     = POLCOM.Product
                   AND CESSION.Policy_No   = POLCOM.Policy_No
                   AND CESSION.C_Inception >= POLCOM.Inception
                   AND (CESSION.C_Inception < POLCOM.Expiry OR
                        PRODUCT.Category = "M")
                   /* AND CESSION.C_Expiry    >  LD_EndDate */
                   AND CESSION.NetPremium <> 0
                   AND CESSION.Rec_Sign    <= "3"
                   AND CESSION.Rec_Type    <  "2" NO-LOCK,
    EACH RIPATH WHERE RIPATH.Class_Code = CESSION.Class_Code
                  AND RIPATH.Path_Seq = CESSION.Path_Seq NO-LOCK,
    EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = CESSION.Pol_SerNo 
                    AND B-POLCOM.Rec_Type <> "3" NO-LOCK:
    /* MESSAGE CESSION.C_Expiry "::" LD_EndDate SKIP
            CESSION.Rec_Sign SKIP
            CESSION.CSerno ":" POLCOM.Policy_Seq. */
    IF PRODUCT.Category = "M" AND
       PRODUCT.Open_Cover AND
       CESSION.Pol_SerNo <> POLCOM.Pol_SerNo THEN NEXT.
    IF PRODUCT.Category <> "M" AND
       (CESSION.C_Expiry + LI_SuspDays) < LD_EndDate THEN NEXT.
    IF CESSION.Rec_Sign > "3" OR
       (CESSION.C_Expiry + LI_SuspDays) < LD_EndDate THEN NEXT.   /* Testing C_Expiry concerns Long_Term */
    IF NOT LL_BackDate AND 
       CESSION.Pol_SerNo <> LI_PolSerNo AND
       NOT PRODUCT.WholePeriod AND 
       LI_SuspDays = 0 THEN NEXT.

    IF CESSION.CSerNo = (POLCOM.Policy_Seq * 100) AND
       CESSION.Rec_Sign = "0" THEN
       ASSIGN LD_TInitPrem = LD_TInitPrem + CESSION.NetPremium.

    
    IF RIPATH.UY_Based THEN DO:
       LI_PathSeq = CESSION.Path_Seq.
    END.
    ELSE DO:
       RUN insur\GetRISeq.p (CESSION.Class_Code, TODAY, POLCOM.Und_Yr, OUTPUT LI_PathSeq).
       IF RETURN-VALUE = "ERROR" THEN DO:
          LI_PathSeq = CESSION.Path_Seq.
          MESSAGE "Could not Find Active R/I Path for:" CESSION.Class_Code SKIP(1)
                  "Same Old Path:" CESSION.Path_Seq "will be Used!"
             VIEW-AS ALERT-BOX WARNING.
       END.
    END.

    IF CESSION.C_Inception >= LD_EndDate THEN DO:
       ASSIGN LD_Ratio   = 1
              LC_RecSign = "3".     /* Cancellation */
    END.
    ELSE DO:
       /* IF CESSION.Rec_Sign > "0" THEN NEXT. */
       ASSIGN LI_Days  = (CESSION.C_Expiry + LI_SuspDays - CESSION.C_Inception)
              LD_Ratio = (CESSION.C_Expiry + LI_SuspDays - LD_EndDate) / LI_Days
              LC_RecSign = "1".     /* Amendment */
    END.

    IF LD_Ratio = 0 THEN NEXT.

    IF POLCOM.Status_Code = "C" THEN ASSIGN LC_RecSign = "3".

    k = 0.
    DO WHILE true:
       j = ((((POLCOM.Pol_SerNo - CESSION.Pol_SerNo) MODULO 10) + k) * 10000) + CESSION.CSerNo.
       IF NOT CAN-FIND (B-CESSION WHERE B-CESSION.Product = POLCOM.Product
                                    AND B-CESSION.Policy_no = POLCOM.Policy_No
                                    AND B-CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                                    AND B-CESSION.CSerNo    = j
                                    AND B-CESSION.Rec_Sign  = LC_RecSign
                                    AND B-CESSION.Class_Code = CESSION.Class_Code
                                    AND B-CESSION.Path_Seq   = LI_PathSeq NO-LOCK) AND
          NOT CAN-FIND (T-CESSION WHERE T-CESSION.Product = POLCOM.Product
                                    AND T-CESSION.Policy_no = POLCOM.Policy_No
                                    AND T-CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                                    AND T-CESSION.CSerNo    = j
                                    AND T-CESSION.Rec_Sign  = LC_RecSign
                                    AND T-CESSION.Class_Code = CESSION.Class_Code
                                    AND T-CESSION.Path_Seq   = LI_PathSeq NO-LOCK)
          THEN LEAVE.
       k = k + 1.
    END.
    /*
    MESSAGE CAN-FIND (T-CESSION WHERE T-CESSION.Product = POLCOM.Product
                              AND T-CESSION.Policy_no = POLCOM.Policy_No
                              AND T-CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                              AND T-CESSION.CSerNo    = j
                              AND T-CESSION.Rec_Sign  = LC_RecSign
                              AND T-CESSION.Class_Code = CESSION.Class_Code
                              AND T-CESSION.Path_Seq   = LI_PathSeq NO-LOCK).

    MESSAGE "product: " POLCOM.Product "/" POLCOM.Policy_No "/" LC_RecSign "/" CESSION.Class_Code "/" LI_PathSeq "/" k SKIP
            "Policy:" CESSION.Product "/" CESSION.Policy_No "s/n:" CESSION.Pol_SerNo SKIP
            "Inception:" CESSION.C_Inception " - Expiry:" CESSION.C_Expiry SKIP
            "Sign:" CESSION.Rec_Sign  " Premium:" CESSION.NetPremium
            "Ratio:" LD_Ratio SKIP(2)
            "C.s/n:" CESSION.CSerNo SKIP
            "CPs/n:" CESSION.Pol_SerNo SKIP
            "P.s/n:" POLCOM.Pol_SerNo SKIP
            "Diff:" (POLCOM.Pol_SerNo - CESSION.Pol_SerNo) SKIP
            "Modulo:" ((POLCOM.Pol_SerNo - CESSION.Pol_SerNo) MODULO 10) SKIP
            "J=" j. 
    */       
    IF  LOOKUP(STRING(B-POLCOM.Pol_SerNo), cPol_SerNos) = 0 THEN
                 cPol_SerNos = cPol_SerNos + "," + STRING(B-POLCOM.Pol_SerNo).
    CREATE T-CESSION.
    BUFFER-COPY CESSION
             TO T-CESSION
         ASSIGN T-CESSION.Pol_SerNo   = POLCOM.Pol_SerNo
                T-CESSION.Path_Seq    = LI_PathSeq
                T-CESSION.C_Inception = (IF LC_RecSign = "1" THEN LD_EndDate ELSE CESSION.C_Inception)
                T-CESSION.CSerNo      = j
                T-CESSION.NetPremium  = - ROUND(CESSION.NetPremium * LD_Ratio, LI_CurDec)
                T-CESSION.Rec_Sign    = LC_RecSign
                T-CESSION.Created_On  = TODAY
                T-CESSION.EndorsNo    = PI_EndorsNo
                LI_NbrCess   = LI_NbrCess   + 1
                LD_TotRIPrem = LD_TotRIPrem + T-CESSION.NetPremium.
    RUN CheckCession.
    IF RETURN-VALUE <> "" THEN RETURN "RI-ERROR".
    /* MESSAGE T-CESSION.NetPremium "=" CESSION.NetPremium "*" LD_Ratio. */
    IF ABSOLUTE(CESSION.NetPremium) > LD_MaxRIPrem THEN DO:
       ASSIGN LD_MaxRIPrem = ABSOLUTE(CESSION.NetPremium)
              LR_MaxCRecID = RECID(T-CESSION).
    END.

    /*IF POLCOM.Status_Code = "C" THEN ASSIGN T-CESSION.Rec_Sign = "3".*/
    
END.
IF product.alproduct THEN ASSIGN PD_NetPrem = LD_TotRIPrem.
ASSIGN LD_RIDifPrem = PD_NetPrem - LD_TotRIPrem.
/* MESSAGE "Init:" LD_TInitPrem SKIP
        "ANet:" PD_NetPrem   SKIP
        "RNet:" LD_TotRIPrem SKIP
        "Dif.:" LD_RIDifPrem. */
        

IF LD_RIDifPrem <> 0 AND 
   ABSOLUTE(LD_RIDifPrem) > LI_NbrCess THEN DO:
   /* MESSAGE "ATTENTION! Net Premium Discrepancy Between:" SKIP(1)
           "- Cancelled:" TRIM(STRING(PD_NetPrem,"->>>,>>>,>>>,>>9.99<")) SKIP
           "- R/I Cess.:" TRIM(STRING(LD_TotRIPrem,"->>>,>>>,>>>,>>9.99<")) SKIP
           " Difference:" TRIM(STRING(LD_RIDifPrem,"->>>,>>>,>>>,>>9.99<")) SKIP(1)
           "I can */
END.


IF /* PD_NetPrem <> 0 AND */
   LD_RIDifPrem <> 0 THEN DO:
   IF ABSOLUTE(LD_RIDifPrem) < LI_NbrCess OR LI_NbrCess = 1
      THEN DO: /* Round Dif. 1 Unit /Cession */
      FIND T-CESSION WHERE RECID(T-CESSION) = LR_MaxCRecID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE T-CESSION THEN DO:
         MESSAGE "Could Not Round R/I Refund Cessions!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      ASSIGN T-CESSION.NetPremium = T-CESSION.NetPremium + LD_RIDifPrem.
      RUN CheckCession.
      IF RETURN-VALUE <> "" THEN RETURN "RI-ERROR".
   END.
   ELSE DO:  /* CREATE a NEW CESSION for EACH CLASS based on Last Premium Cession */
    IF POLCOM.Pay_Frq = "Y" OR 
       POLCOM.Pay_Frq = "S" OR
       PRODUCT.Category = "M" OR
       PRODUCT.WholePeriod THEN DO:  /* June 21, 1999 */
      FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                         AND CESSION.Policy_No  = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo  = LI_PolSerNo 
                         AND CESSION.CSerNo     = (POLCOM.Policy_Seq * 100)
                         AND CESSION.Rec_Sign   = "0"
                         AND CESSION.NetPremium <> 0
                         AND CESSION.Rec_Type   < "2" NO-LOCK,
          EACH RIPATH WHERE RIPATH.Class_Code = CESSION.Class_Code
                        AND RIPATH.Path_Seq = CESSION.Path_Seq NO-LOCK:
          IF RIPATH.UY_Based THEN DO:
             LI_PathSeq = CESSION.Path_Seq.
          END.
          ELSE DO:
             RUN insur\GetRISeq.p (CESSION.Class_Code, TODAY, POLCOM.Und_Yr, OUTPUT LI_PathSeq).
             IF RETURN-VALUE = "ERROR" THEN DO:
                LI_PathSeq = CESSION.Path_Seq.
             END.
          END.
          j = ((((POLCOM.Pol_SerNo - CESSION.Pol_SerNo) MODULO 10) + 1) * 200000) + CESSION.CSerNo.
          IF CESSION.NetPremium = 0 AND
             LD_TInitPrem = 0 THEN DO:
             dRIDif = ROUND(LD_RIDifPrem, LI_CurDec).
          END.
          ELSE DO:
             dRIDif = ROUND(LD_RIDifPrem * CESSION.NetPremium / LD_TInitPrem, LI_CurDec).
          END.
          CREATE T-CESSION.
          BUFFER-COPY CESSION
                   TO T-CESSION
               ASSIGN T-CESSION.Pol_SerNo   = POLCOM.Pol_SerNo
                      T-CESSION.Path_Seq    = LI_PathSeq
                      T-CESSION.C_Inception = LD_EndDate
                      T-CESSION.CSerNo      = j
                      T-CESSION.NetPremium  = dRIDif /* ROUND(LD_RIDifPrem * CESSION.NetPremium / LD_TInitPrem, LI_CurDec) */
                      T-CESSION.Rec_Sign    = (IF POLCOM.Status_Code = "C" THEN "3" ELSE "1")
                      T-CESSION.Created_On  = TODAY
                      T-CESSION.EndorsNo    = PI_EndorsNo.
          RUN CheckCession.
          IF RETURN-VALUE <> "" THEN RETURN "RI-ERROR".
      END.
    END.
   END.
END.

/* Process Facultative Cessions */
FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                     AND GLDOCHDR.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN
   LC_AcDocNo = GC_Fiscal + "/" + GC_Station + "/1".
ELSE
   LC_AcDocNo = GLDOCHDR.Fiscal_Year + "/" + STRING(GLDOCHDR.Station_No,"9999") + "/" +  /*celine format of station was "99" */
                TRIM(STRING(GLDOCHDR.Doc_No,">>>>>>>9")).

ASSIGN LI_FCSerNo = TRUNCATE(POLCOM.POLICY_Seq / 100,0) * 100
      cPol_SerNos = SUBSTR(cPol_SerNos,2).
DO f = 1 TO NUM-ENTRIES(cPol_SerNos):
       LI_FPol_SerNo = INT(ENTRY(f,cPol_SerNos)).
       FOR EACH FACESS WHERE FACESS.Pol_SerNo = LI_FPol_SerNo 
                         AND FACESS.CSerNo   >= LI_FCSerNo  NO-LOCK:
    IF FACESS.FCStatus <= "4" OR         /* Rejected */
       FACESS.CSign > 3 OR
       FACESS.C_Expiry <= LD_EndDate THEN NEXT.   /* Testing C_Expiry concerns Long_Term */
    IF FACESS.C_Inception >= LD_EndDate THEN DO:
       ASSIGN LD_Ratio   = 1
              LC_RecSign = "3".     /* Cancellation */
    END.
    ELSE DO:
       /* IF FACESS.CSign > 0 THEN NEXT. */
       ASSIGN LI_Days  = (FACESS.C_Expiry + LI_SuspDays - FACESS.C_Inception)
              LD_Ratio   = (FACESS.C_Expiry + LI_SuspDays - LD_EndDate) / LI_Days
              LC_RecSign = "1".     /* Amendment */
    END.

    IF LD_Ratio = 0 THEN NEXT.

    IF POLCOM.Status_Code = "C" THEN ASSIGN LC_RecSign = "3".

    /* MESSAGE "F-Inception:" STRING(FACESS.C_Inception,"99/99/9999") SKIP
            "F-Expiry:" STRING(FACESS.C_Expiry,"99/99/9999") SKIP
            "E-Inception:" STRING(LD_EndDate,"99/99/9999") SKIP
            "Ratio:" LD_Ratio. */
    ASSIGN LC_PremList = "".
    k = 0.
    DO WHILE true:
       j = ((((POLCOM.Pol_SerNo - FACESS.Pol_SerNo) MODULO 10) + k) * 10000) + FACESS.CSerNo.
       IF NOT CAN-FIND(B-FACESS WHERE B-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                                     AND B-FACESS.CSerNo = J
                                 AND B-FACESS.CSign = INTEGER(LC_RecSign)
                                 AND B-FACESS.PIN = FACESS.PIN NO-LOCK) AND
          NOT CAN-FIND(T-FACESS WHERE T-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                                 AND T-FACESS.CSerNo = J
                                 AND T-FACESS.CSign = INTEGER(LC_RecSign)
                                 AND T-FACESS.PIN = FACESS.PIN NO-LOCK)
          THEN LEAVE.
       k = k + 1.
    END.
    CREATE T-FACESS.
    BUFFER-COPY FACESS
             TO T-FACESS
         ASSIGN T-FACESS.Pol_SerNo    = POLCOM.Pol_SerNo
                T-FACESS.CSign        = INTEGER(LC_RecSign)
                T-FACESS.FCStatus     = "5"        /* Confirmed */
                T-FACESS.CSerNo       = j
                T-FACESS.C_Inception  = (IF LC_RecSign = "1" THEN LD_EndDate ELSE FACESS.C_Inception)
                T-FACESS.StatusDate   = TODAY
                T-FACESS.CededPrem    = - ROUND(FACESS.CededPrem    * LD_Ratio, LI_CurDec)
                T-FACESS.OrgCededPrem = - ROUND(FACESS.OrgCededPrem * LD_Ratio, LI_CurDec)
                T-FACESS.DocNo        = LC_AcDocNo.

    /*IF POLCOM.Status_Code = "C" THEN
       ASSIGN T-FACESS.CSign = 3.*/

    ASSIGN LI_Work = NUM-ENTRIES(FACESS.PremList).
    DO i = 1 TO LI_Work:
       ASSIGN LD_Prem = - ROUND(DECIMAL(ENTRY(i,FACESS.PremList)) * LD_Ratio, LI_CurDec)
              LC_PremList = LC_PremList + "," +
                            TRIM(STRING(LD_Prem,"->>>,>>>,>>,>>9.99<")).
        END.
        ASSIGN T-FACESS.PremList = SUBSTR(LC_PremList,2).
    END.
END.

IF /* PD_NetPrem <> 0 AND */
   ABSOLUTE(LD_RIDifPrem) > LI_NbrCess THEN DO:   /* Adjust Fac.Cessions if Any */
   IF POLCOM.Pay_Frq = "Y" OR 
      PRODUCT.Category = "M" OR
      PRODUCT.WholePeriod THEN DO:  /* June 21, 1999 */
    FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                     AND FACESS.CSerNo    = (POLCOM.Policy_Seq * 100)
                     AND FACESS.CSign     = 0
                     AND FACESS.FCStatus  > "4" NO-LOCK:

       ASSIGN LC_PremList = "".
       CREATE T-FACESS.
       BUFFER-COPY FACESS
                TO T-FACESS
            ASSIGN T-FACESS.Pol_SerNo   = POLCOM.Pol_SerNo
                   T-FACESS.CSign       = (IF POLCOM.Status_Code = "C" THEN 3 ELSE 1)
                   T-FACESS.FCStatus    = "5"        /* Confirmed */
                   T-FACESS.CSerNo      = (FACESS.CSerNo * 100) + 2
                   T-FACESS.C_Inception = LD_EndDate
                   T-FACESS.StatusDate  = TODAY
                   T-FACESS.CededPrem   = ROUND(LD_RIDifPrem * FACESS.CededPct / 100, LI_CurDec)
                   T-FACESS.OrgCededPrem = T-FACESS.CededPrem.
    END.
   END.
END.
FOR EACH T-CESSION NO-LOCK:
    CREATE CESSION.
    BUFFER-COPY T-CESSION
             TO   CESSION.
END.
FOR EACH T-FACESS NO-LOCK:
    CREATE FACESS.
    BUFFER-COPY T-FACESS
             TO   FACESS.
END.
/*
FOR EACH T-CESSION NO-LOCK:
    DISPLAY T-CESSION.Product
            T-CESSION.Policy_No
            T-CESSION.Pol_SerNo
            T-CESSION.C_Inception
            T-CESSION.Rec_Sign
            T-CESSION.NetPremium
       WITH FRAME XXX DOWN STREAM-IO.
END.
*/
RETURN "".
PROCEDURE CheckCession:
   IF T-CESSION.NetPremium = ? OR
      T-CESSION.Sum_at_Risk = ? OR
      T-CESSION.Sum_Insured  = ? OR
      T-CESSION.FacPct = ? OR
      T-CESSION.QsPct  = ? OR
      (T-CESSION.FacSAR + T-CESSION.QsSAR +
       T-CESSION.SnSAR[1] + T-CESSION.SnSAR[2] + T-CESSION.SnSAR[3] +
       T-CESSION.FoSAR[1] + T-CESSION.FoSAR[2] + T-CESSION.FoSAR[3] = 0)
      THEN RETURN "ERROR".
RETURN "".
END PROCEDURE.

/* eof insur\RICancel.p */
