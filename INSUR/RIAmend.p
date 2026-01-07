/*   File: insur\RIAmend.p
  Purpose: Reverse Related R/I Cessions (TTY and Facultative)
*/

DEF PARAMETER BUFFER POLCOM      FOR  POLCOM.
DEF PARAMETER BUFFER PRODUCT     FOR  PRODUCT.
DEF INPUT  PARAMETER  PD_AmendPrem LIKE FACESS.CededPrem NO-UNDO.
DEF INPUT  PARAMETER  PL_Issue     AS LOG NO-UNDO.
DEF OUTPUT PARAMETER  PD_PremDif   LIKE FACESS.CededPrem NO-UNDO.


DEF SHARED VAR GC_Dir AS CHAR NO-UNDO.
DEF VAR LI_PolSerNo  AS INT      NO-UNDO.
DEF VAR LI_PathSeq   AS INT      NO-UNDO.
DEF VAR LI_CSerNo    AS INT      NO-UNDO.
DEF VAR LI_Work      AS INT      NO-UNDO.
DEF VAR LI_PolYear   AS INT      NO-UNDO.
DEF VAR LI_AmdNo     AS INT      NO-UNDO.
DEF VAR LC_Work      AS CHAR     NO-UNDO.
DEF VAR LC_RecSign   AS CHAR     NO-UNDO.
DEF VAR i            AS INT      NO-UNDO.
DEF VAR LD_EndDate   AS DATE     NO-UNDO.
DEF VAR LD_Ratio     AS DEC      NO-UNDO.
DEF VAR LC_PremList  AS CHAR     NO-UNDO.
DEF VAR LI_NOldCess  AS INT      NO-UNDO.
DEF VAR LD_Prem LIKE FACESS.CededPrem NO-UNDO.
DEF VAR LD_TotRIPrm LIKE FACESS.CededPrem NO-UNDO.
DEF VAR LD_Premium LIKE FACESS.CededPrem NO-UNDO.
DEF VAR LD_PrmDif LIKE FACESS.CededPrem NO-UNDO.
DEF VAR LD_OldPrmDif LIKE FACESS.CededPrem NO-UNDO.
DEF VAR LL_BackDate  AS LOG      NO-UNDO.
DEF VAR LI_Days      AS INT      NO-UNDO.
DEF VAR LL_Work      AS LOG      NO-UNDO.
DEF VAR LI_CurDec    AS INT      NO-UNDO.
DEF VAR LD_WDate     AS DATE     NO-UNDO.
DEF VAR LI_DaysSuspended AS INT  NO-UNDO.
DEF VAR LL_OneYearRI     AS LOG  NO-UNDO.
DEF VAR LL_PeriodExtension AS LOG  NO-UNDO.
DEF VAR LI_PolicySeq AS INT      NO-UNDO.
DEF VAR LL_Debug     AS LOG      NO-UNDO.
DEF VAR LI_PrvPolSerNo  AS INT   NO-UNDO.
DEF VAR LI_PrvPolicySeq AS INT   NO-UNDO.
DEF VAR LL_PrvOldSystem AS LOG   NO-UNDO.
DEF VAR LC_PrvNext_Premium AS DATE NO-UNDO.
DEF VAR LC_PrvPay_Frq   AS CHAR  NO-UNDO.
DEF VAR LL_AdjustRIPremium AS LOG NO-UNDO.
DEF VAR cClassData  AS CHAR NO-UNDO.
DEF VAR dClassNet LIKE FACESS.CededPrem NO-UNDO.
DEF VAR LL_OpenCover    AS LOG NO-UNDO.
 
DEF TEMP-TABLE T-CESSION NO-UNDO LIKE CESSION.
DEF TEMP-TABLE T-FACESS  NO-UNDO LIKE FACESS.
DEF SHARED TEMP-TABLE P-FACESS  NO-UNDO LIKE FACESS.

DEF BUFFER B-POLCOM              FOR  POLCOM.
DEF BUFFER T-POLCOM              FOR  POLCOM.

DEF TEMP-TABLE T-POLSERNO NO-UNDO
    FIELD Pol_SerNo LIKE POLCOM.Pol_SerNo
    INDEX T-POLSERNO Pol_SerNo.

LL_Debug = NO.

RUN insur\SuspDays.p (BUFFER POLCOM, OUTPUT LI_DaysSuspended).

RUN insur\PeriodExt.p (BUFFER POLCOM, OUTPUT LL_PeriodExtension).

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-C/Y".
ASSIGN LI_CurDec    = INTEGER(ENTRY(3,LC_Work))
       LL_BackDate  = no
       LD_OldPrmDif = 0
       LL_OneYearRI = no
       PD_PremDif   = 0
       LL_AdjustRIPremium = yes.  /* Note: Consider a Company Parameter here? */

IF PRODUCT.ALPRODUCT THEN LL_AdjustRIPremium = NO.

RUN lib\ProdExt.p ("OneYear-RI", POLCOM.Product, OUTPUT LL_OneYearRI).

IF NOT PL_Issue THEN DO:
   FOR EACH P-FACESS:
       DELETE P-FACESS.
   END.
END.
/* Locate Amended Policy Record to Get Pol_SerNo and Policy_Seq */
IF PRODUCT.Open_Cover THEN DO:
   FIND B-POLCOM WHERE B-POLCOM.Rec_Type   = "1"
                   AND B-POLCOM.Product    = POLCOM.Product
                   AND B-POLCOM.Policy_No  = POLCOM.Policy_No 
                   AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN RETURN "NO-PREV-OCPOL".
END.
ELSE DO:
   FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                   AND B-POLCOM.Product   = POLCOM.Product
                   AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN RETURN "NO-PREV-POL".
   IF B-POLCOM.EndInception <> ? AND
      B-POLCOM.EndInception > POLCOM.EndInception THEN
      LL_BackDate = yes.
END.
ASSIGN LI_PolSerNo     = B-POLCOM.Pol_SerNo
       LI_PrvPolSerNo  = B-POLCOM.Pol_SerNo
       LI_PolicySeq    = B-POLCOM.Policy_Seq * 100
       LI_PrvPolicySeq = B-POLCOM.Policy_Seq
       LC_PrvPay_Frq   = B-POLCOM.Pay_Frq
       LC_PrvNext_Premium = B-POLCOM.Next_Premium
       LL_PrvOldSystem = B-POLCOM.OldSystem.

IF LL_BackDate THEN DO:
   FOR EACH B-POLCOM WHERE B-POLCOM.Rec_Type  = "2"
                       AND B-POLCOM.Product   = POLCOM.Product
                       AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK
         BY B-POLCOM.Policy_Seq DESCENDING:
       IF B-POLCOM.EndInception = ? OR
          B-POLCOM.EndInception <= POLCOM.EndInception THEN DO:
          ASSIGN LI_PolSerNo  = B-POLCOM.Pol_SerNo
                 LI_PolicySeq = B-POLCOM.Policy_Seq * 100.
          IF LL_Debug THEN 
             MESSAGE "BACK-DATED ENDORSEMENT!" SKIP(1)
                     "Current  Inception:" POLCOM.EndInception SKIP
                     "Previous Inception:" B-POLCOM.EndInception "Policy Seq:" LI_PolicySeq SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
          LEAVE.
       END.
       ELSE DO:
          LEAVE.
       END.
   END.
END.

ASSIGN LD_EndDate  = POLCOM.EndInception
       LI_CSerNo   = 0
       LD_TotRIPrm = 0.
IF PRODUCT.Long_Term THEN DO:
   ASSIGN LC_Work    = STRING(B-POLCOM.Policy_Seq,"9999")
          LI_PolYear = INTEGER(SUBSTR(LC_Work,1,2))
          LI_AmdNo   = INTEGER(SUBSTR(LC_Work,3,2)).
   IF LI_AmdNo = 0 THEN
      LI_CSerNo = LI_PolYear * 10000.
   ELSE
      LI_CSerNo = LI_PolYear * 10000.
END.

ASSIGN LI_NOldCess = 0.

FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                   AND CESSION.Policy_No  = POLCOM.Policy_No
                   AND CESSION.Pol_SerNo  <> POLCOM.Pol_SerNo
                   AND CESSION.C_Inception >= POLCOM.Inception 
                   AND (CESSION.C_Expiry   >= LD_EndDate OR
                        CESSION.C_Expiry = ?)
                   AND CESSION.Rec_Sign <= "3"
                   AND CESSION.Rec_Type =  "1" NO-LOCK:

    /* ADDED BY MC */
    LL_OpenCover = NO.
    IF PRODUCT.OPEN_COVER THEN DO:
       LL_OpenCover = YES.
       FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = CESSION.POL_SERNO NO-LOCK NO-ERROR.
       IF AVAILABLE B-POLCOM AND B-POLCOM.POLICY_SEQ <> POLCOM.POLICY_SEQ THEN NEXT.
    END.

    /* For Non Back-dated Amendments then Consider Only the Previous Policy
           Cession Records */
    IF NOT LL_BackDate THEN DO: 
       IF CESSION.Pol_SerNo <> LI_PolSerNo OR
          CESSION.CSerno    <> LI_PolicySeq THEN NEXT.
    END.
    ELSE DO: /* IF Back-dated then:
                   For Policy Image found above, consider Only its Cession and
                   For ALL other Policy Images' Cessions which fit in the 
                       Endorsement Period CANCEL ALL OF THEM */
       IF CESSION.Pol_SerNo = LI_PolSerNo THEN DO:
          IF CESSION.CSerno <> LI_PolicySeq THEN NEXT.
       END.
       ELSE DO:
          IF CESSION.C_Inception < LD_EndDate OR
             CESSION.CSerno < LI_PolicySeq THEN NEXT. 
       END.
    END.

    /* IF Cession Expiry is BEHIND Endorsement Date then DISREGARD it */
    IF CESSION.C_Expiry <> ? AND
       (CESSION.C_Expiry + LI_DaysSuspended) < LD_EndDate THEN NEXT. /* Testing C_Expiry concerns Long_Term */

    ASSIGN LI_NOldCess = LI_NOldCess + 1.
    /* Viviane: Request# 3816 07-Aug-2006 */
    LI_Work = POLCOM.Und_Yr.
    IF LL_OpenCover AND POLCOM.Policy_Seq > 0 THEN DO:
        FIND T-POLCOM WHERE T-POLCOM.Rec_Type   = "1"
                        AND T-POLCOM.Product    = POLCOM.Product
                        AND T-POLCOM.Policy_No  = POLCOM.Policy_No
                        AND T-POLCOM.Policy_Seq = 0 NO-LOCK NO-ERROR.
        IF AVAILABLE T-POLCOM THEN LI_Work = T-POLCOM.Und_Yr.
    END.
    /* Request# 3816 end */
    RUN insur\GetRISeq.p (CESSION.Class_Code, TODAY, LI_Work /*POLCOM.Und_Yr*/, OUTPUT LI_PathSeq).
    IF RETURN-VALUE = "ERROR" THEN DO:
       LI_PathSeq = CESSION.Path_Seq.
       MESSAGE "Could not Find Active R/I Path for:" CESSION.Class_Code SKIP(1)
               "Same Old Path:" CESSION.Path_Seq "will be Used!"
          VIEW-AS ALERT-BOX WARNING.
    END.

    IF CESSION.C_Inception >= LD_EndDate OR
       PRODUCT.Category = "M" THEN DO:
       ASSIGN LD_Ratio   = 1
              LC_RecSign = "1".     /* Amendment */
    END.
    ELSE DO:
       ASSIGN LC_RecSign = "1"     /* Amendment */
              LI_Days    = (CESSION.C_Expiry - CESSION.C_Inception)
              LD_Ratio   = ((CESSION.C_Expiry + LI_DaysSuspended) - LD_EndDate) / LI_Days.
    END.
    IF LL_Debug THEN DO:
       MESSAGE "C#" CESSION.CSerNo "::" LI_PolicySeq SKIP
               "Inception:" STRING(CESSION.C_Inception,"99/99/9999") SKIP
               "Expiry:" STRING(CESSION.C_Expiry + LI_DaysSuspended,"99/99/9999") SKIP
               "End.Date:" STRING(LD_EndDate,"99/99/9999") SKIP
               "Ratio:" LD_Ratio "x Premium:" CESSION.NetPremium.
    END.
    
    IF LD_Ratio <> 0 THEN DO:
       LI_Work = 0.
       DO WHILE TRUE:
          LI_Work = LI_Work + 1.
          FIND T-CESSION WHERE T-CESSION.Product = CESSION.Product
                           AND T-CESSION.Policy_No = CESSION.Policy_No
                           AND T-CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                           AND T-CESSION.CSerNo = CESSION.CSerNo + LI_Work
                           AND T-CESSION.Rec_Sign = LC_RecSign 
                           AND T-CESSION.Class_Code = CESSION.Class_Code
                           AND T-CESSION.Path_Seq = LI_PathSeq 
                           AND T-CESSION.PIN = CESSION.PIN NO-LOCK NO-ERROR.
          IF NOT AVAILABLE T-CESSION THEN LEAVE.
       END.
       CREATE T-CESSION.
       BUFFER-COPY CESSION
                TO T-CESSION
            ASSIGN T-CESSION.Pol_SerNo   = POLCOM.Pol_SerNo
                   T-CESSION.Path_Seq    = LI_PathSeq
                   T-CESSION.C_Inception = (IF LC_RecSign = "1" AND
                                               NOT LL_PeriodExtension 
                                               THEN LD_EndDate 
                                               ELSE CESSION.C_Inception)
                   T-CESSION.CSerNo      = CESSION.CSerNo + LI_Work
                   T-CESSION.NetPremium  = - ROUND(CESSION.NetPremium * LD_Ratio, LI_CurDec)
                   T-CESSION.Rec_Sign    = LC_RecSign
                   T-CESSION.Created_On  = TODAY
                   LD_TotRIPrm           = LD_TotRIPrm + T-CESSION.NetPremium.
                                                    
    END.
    FIND T-POLSERNO WHERE T-POLSERNO.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-POLSERNO THEN DO:
       CREATE T-POLSERNO.
       ASSIGN T-POLSERNO.Pol_SerNo = CESSION.Pol_SerNo.
    END.
    
    IF POLCOM.Status_Code = "C" THEN
       ASSIGN T-CESSION.Rec_Sign = "3".
    IF LL_PrvOldSystem THEN DO:
       LD_OldPrmDif = LD_OldPrmDif + ROUND(CESSION.NetPremium * 1 / 365, LI_CurDec).
    END.
    IF LL_Debug THEN 
       MESSAGE "Previous Records:" SKIP(1)
               "Product:" CESSION.Product "/" CESSION.Policy_No SKIP
               "s/n:" CESSION.Pol_SerNo SKIP
               " - Inception:" CESSION.C_Inception "- Expiry:" CESSION.C_Expiry SKIP
               " - Org. Sign:" CESSION.Rec_Sign " - Net:"  CESSION.NetPremium SKIP
               " - New. Sign:" T-CESSION.Rec_Sign " - Net:"  T-CESSION.NetPremium SKIP
               " - Ratio:" LD_Ratio SKIP
               " - Total R/I:" LD_TotRIPrm.
END.

/* Add Current Policy Record Cessions */
FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                   AND CESSION.Policy_No  = POLCOM.Policy_No
                   AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                   AND CESSION.Rec_Type   < "2" NO-LOCK:
    LD_TotRIPrm  = LD_TotRIPrm + CESSION.NetPremium.
    IF LL_Debug THEN 
       MESSAGE "Adding Current Records:" SKIP(1)
               " - Product:" CESSION.Product "/" CESSION.Policy_No SKIP
               " - s/n:" CESSION.Pol_SerNo "End.Date:" LD_EndDate SKIP
               " - Inception:" POLCOM.Inception "Expiry:" POLCOM.Expiry SKIP
               " - Sign:" CESSION.Rec_Sign "Net:"  CESSION.NetPremium SKIP
               " - Total R/I:" LD_TotRIPrm.
END.

/* LD_Premium is the Premium to use for R/I Cessions Premium Adjustments:
      if Policy Frequency is Annual we use the Amendment Premium, otherwise
         we Compute the Annual Net Premium by dividing by LD_Ratio */

IF LL_AdjustRIPremium THEN DO:
   IF (PRODUCT.Category = "M") OR
      (POLCOM.Pay_Frq = "S" AND NOT PRODUCT.WholePeriod) OR 
      (PRODUCT.WholePeriod) OR
      (PRODUCT.Long_Term) OR
      (POLCOM.Pay_Frq = "Y" AND LC_PrvPay_Frq = "Y" AND 
       POLCOM.Next_Premium = LC_PrvNext_Premium) THEN DO:
      ASSIGN LD_Premium = PD_AmendPrem.
      IF LL_Debug THEN DO:
         MESSAGE "Amendment Premium Considered" SKIP(1)
                 "Amendment Premium:" LD_Premium SKIP
                 "R/I Premium:" LD_TotRIPrm SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
   ELSE DO:
      FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = LI_PrvPolSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-POLCOM THEN DO:
         MESSAGE "Could not Find the Previous Policy Record!" SKIP(1)
                 "Policy Seq:" LI_PrvPolicySeq SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      ASSIGN LD_Premium = ROUND((  POLCOM.Net_Premium *
                                (  POLCOM.Expiry - LD_EndDate) / (  POLCOM.Expiry -   POLCOM.Inception)), LI_CurDec)
                        - ROUND((B-POLCOM.Net_Premium *
                                (B-POLCOM.Expiry - LD_EndDate) / (B-POLCOM.Expiry - B-POLCOM.Inception)), LI_CurDec).
      IF LL_Debug THEN DO:
         MESSAGE "Amendment Premium was NOT Considered" SKIP(1)
                 "Amended on:" STRING(LD_EndDate,"99/99/9999") SKIP
                 "Old Period:" STRING(B-POLCOM.Inception,"99/99/9999") "-" STRING(B-POLCOM.Expiry,"99/99/9999") SKIP
                 "   Premium:" B-POLCOM.Net_Premium SKIP
                 "New Period:" STRING(POLCOM.Inception,"99/99/9999") "-" STRING(POLCOM.Expiry,"99/99/9999") SKIP
                 "   Premium:" POLCOM.Net_Premium SKIP(1)
                 "Amendment Premium:" PD_AmendPrem SKIP
                 "Computed R/I Prem:" LD_Premium SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
      END.
   END.
   LD_PrmDif = LD_Premium - LD_TotRIPrm.
   /* MESSAGE "Difference of" LD_PrmDif "=" LD_Premium "-" LD_TotRIPrm. */
   IF ABSOLUTE(LD_PrmDif) <= 1 OR
      ( (POLCOM.Pay_Frq <> "S" OR ((POLCOM.Expiry - POLCOM.Inception) < 365) OR PRODUCT.WholePeriod) AND
        NOT LL_OneYearRI AND
        (LD_TotRIPrm <> LD_Premium)
      ) THEN DO:
       /*MESSAGE "Difference:" LD_PrmDif. */
      IF ABSOLUTE(LD_PrmDif) >= 1 AND 
         NOT LL_PeriodExtension THEN DO:
         IF NOT LL_PrvOldSystem THEN DO:
            MESSAGE "                     ATTENTION!" SKIP(1)
                    "Discrepancy between R/I & Amendment Premiums!" SKIP(1)
                    "Total Cessions Premiums:" TRIM(STRING(LD_TotRIPrm,"->>>,>>>,>>>,>>9.99<")) SKIP
                    "      Amendment Premium:" TRIM(STRING(LD_Premium,"->>>,>>>,>>>,>>9.99<")) SKIP
                    "                       Difference:" TRIM(STRING(LD_PrmDif,"->>>,>>>,>>>,>>9.99<")) SKIP(1)
                    "         Please Check, Correct and Retry." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         ELSE DO:
            LL_Work = no.
            MESSAGE "ATTENTION!          OLD SYSTEM POLICY" SKIP(1)
                    "Discrepancy between R/I & Amendment Premiums!" SKIP(1)
                    "Total Cessions Premiums:" TRIM(STRING(LD_TotRIPrm,"->>>,>>>,>>>,>>9.99<")) SKIP
                    "      Amendment Premium:" TRIM(STRING(LD_Premium,"->>>,>>>,>>>,>>9.99<")) SKIP
                    "                       Difference:" TRIM(STRING(LD_PrmDif,"->>>,>>>,>>>,>>9.99<")) SKIP(1)
                    "                 1 Day Difference:" TRIM(STRING(LD_OldPrmDif,"->>>,>>>,>>>,>>9.99<")) SKIP(1)
                    "System will Adjust Difference - Would you like to Proceed?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
                 TITLE "Please Confirm..."
                UPDATE LL_Work.
            IF NOT LL_WORK THEN RETURN "ERROR".
         END.
      END.
      ASSIGN PD_PremDif = LD_PrmDif.
      IF PL_Issue THEN DO:
         FIND FIRST CESSION WHERE CESSION.Product    = POLCOM.Product
                              AND CESSION.Policy_No  = POLCOM.Policy_No
                              AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                              EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE CESSION THEN DO:
            MESSAGE "Could Not Adjust R/I Cession Premium!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            RETURN "ERROR".
         END.
         ASSIGN CESSION.NetPremium = CESSION.NetPremium + LD_PrmDif.
         FIND FIRST CESSION WHERE CESSION.Product    = POLCOM.Product
                              AND CESSION.Policy_No  = POLCOM.Policy_No
                              AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                               NO-LOCK NO-ERROR.
      END.
   END.
END. /* LL_AdjustPremium */

/* Process Facultative Cessions */
FOR EACH T-POLSERNO NO-LOCK,
    EACH FACESS WHERE FACESS.Pol_SerNo = T-POLSERNO.Pol_SerNo 
                  AND FACESS.CSerNo   >= LI_CSerNo 
                  AND FACESS.CSign    <= 3   /* Consider Premiums only */
                  AND FACESS.FCStatus > "4"  /* Consider Issued only */
                   NO-LOCK:
    IF FACESS.CSerno <> LI_PolicySeq THEN NEXT.
    IF (FACESS.C_Expiry + LI_DaysSuspended) < LD_EndDate THEN NEXT.   /* Testing C_Expiry concerns Long_Term */
    IF FACESS.C_Inception > LD_EndDate THEN DO:
       ASSIGN LD_Ratio   = 1
              LC_RecSign = "3".     /* Cancellation */
    END.
    ELSE DO:
       ASSIGN LC_RecSign = "1".     /* Amendment */
       IF PRODUCT.Category = "M" OR
          (PRODUCT.WholePeriod AND
           LL_PeriodExtension) THEN DO:
          ASSIGN LD_Ratio = 1.
       END.
       ELSE DO:
          ASSIGN LI_Days  = (FACESS.C_Expiry + LI_DaysSuspended - FACESS.C_Inception)
                 LD_Ratio = (FACESS.C_Expiry + LI_DaysSuspended - LD_EndDate) / LI_Days.
          /*
          IF PRODUCT.Long_Term THEN DO:
             LD_Ratio = (FACESS.C_Expiry + LI_DaysSuspended - LD_EndDate) / LI_Days.
          END.
          IF PRODUCT.WholePeriod THEN DO:
             LD_Ratio = (FACESS.C_Expiry + LI_DaysSuspended - LD_EndDate) / LI_Days.
             IF LL_PeriodExtension THEN
                LD_Ratio = 1.
          END.
          */
       END.
     END.
    ASSIGN LC_PremList = "".
    
    LI_Work = 0.
    DO WHILE TRUE:
       LI_Work = LI_Work + 1.
       FIND T-FACESS WHERE T-FACESS.Pol_SerNo = POLCOM.Pol_SerNo
                       AND T-FACESS.CSerNo    = FACESS.CSerNo + LI_Work
                       AND T-FACESS.CSign     = INTEGER(LC_RecSign) 
                       AND T-FACESS.PIN       = FACESS.PIN 
                       AND T-FACESS.INSPIN    = FACESS.INSPIN 
                       NO-LOCK NO-ERROR.
       IF NOT AVAILABLE T-FACESS THEN LEAVE.
    END.
    
    CREATE T-FACESS.
    BUFFER-COPY FACESS
             TO T-FACESS
         ASSIGN T-FACESS.Pol_SerNo    = POLCOM.Pol_SerNo
                T-FACESS.CSign        = INTEGER(LC_RecSign)
                T-FACESS.FCStatus     = "3"        /* Confirmed */
                T-FACESS.CSerNo       = FACESS.CSerNo + LI_Work
                T-FACESS.C_Inception  = (IF LC_RecSign = "1" THEN LD_EndDate ELSE FACESS.C_Inception)
                T-FACESS.StatusDate   = TODAY
                T-FACESS.CededPrem    = - ROUND(FACESS.CededPrem    * LD_Ratio, LI_CurDec)
                T-FACESS.OrgCededPrem = - ROUND(FACESS.OrgCededPrem * LD_Ratio, LI_CurDec).

    IF POLCOM.Status_Code = "C" THEN
       ASSIGN T-FACESS.CSign = 3.

    ASSIGN LI_Work = NUM-ENTRIES(FACESS.PremList).
    DO i = 1 TO LI_Work:
       ASSIGN LD_Prem = - ROUND(DECIMAL(ENTRY(i,FACESS.PremList)) * LD_Ratio, LI_CurDec)
              LC_PremList = LC_PremList + "," +
                            TRIM(STRING(LD_Prem,"->>>>>>>>>>9.99<")).
    END.
    ASSIGN T-FACESS.PremList = SUBSTR(LC_PremList,2)
           LI_Work = NUM-ENTRIES(FACESS.CoversList, "|").
    IF LI_Work > 4 THEN DO:   /* X/Loss Cessions */
       DO i = 1 TO LI_Work:
          ASSIGN cClassData = ENTRY(i, FACESS.CoversList,"|")
                 dClassNet  = - ROUND(DECIMAL(ENTRY(2, cClassData)) * LD_Ratio, LI_CurDec)
                 ENTRY(i, FACESS.CoversList,"|") = ENTRY(1, cClassData) + "," +
                                                   TRIM(STRING(dClassNet,"->>>>>>>>>>>>9.99<")) + "," +
                                                   ENTRY(3, cClassData) + "," +
                                                   ENTRY(4, cClassData).
       END.
    END.
END.
IF PL_Issue THEN DO:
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
END.
IF NOT PL_Issue OR
   LL_Debug THEN DO:
   OUTPUT TO VALUE(GC_Dir + "RIAMCESS.D").
   FOR EACH T-CESSION NO-LOCK:
       EXPORT T-CESSION.
   END.
   OUTPUT CLOSE.
   OUTPUT TO VALUE(GC_Dir + "RIAMFAC.D").
   FOR EACH T-FACESS NO-LOCK:
       EXPORT T-FACESS.
       CREATE P-FACESS.  /* Copy Facultative Reverse Records to TEMP-TABLE */
       BUFFER-COPY T-FACESS
                TO P-FACESS.
   END.
   OUTPUT CLOSE.
   /* Copy Proposal Facultative Records (if any) to TEMP-TABLE */
   FOR EACH FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
      CREATE P-FACESS.
       BUFFER-COPY   FACESS
                TO P-FACESS.
   END.
   IF LL_Debug THEN DO:
      OUTPUT TO VALUE(GC_Dir + "POLSERNO.D").
      FOR EACH T-POLSERNO NO-LOCK:
          DISPLAY T-POLSERNO.Pol_SerNo 
             WITH FRAME PPP DOWN STREAM-IO WIDTH 240.
      END.
      OUTPUT CLOSE.
   END.
END.
RETURN "".
/* eof insur\RIAmend.p */
