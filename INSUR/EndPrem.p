DEF PARAMETER BUFFER POLCOM     FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT    FOR PRODUCT.
DEF OUTPUT PARAMETER PD_AmdPrem AS DEC  NO-UNDO.
DEF OUTPUT PARAMETER PD_Issued  AS DATE NO-UNDO.

{incl\sysvar.i}
{incl\dq-lookup.i}
DEF VAR LI_RoundTo              AS INT  NO-UNDO.
DEF VAR LC_Work                 AS CHAR NO-UNDO.
DEF VAR LI_EndPeriod            AS INT  NO-UNDO.
DEF VAR LI_PolPeriod            AS INT  NO-UNDO.
DEF VAR LD_FromDate             AS DATE NO-UNDO.
DEF VAR LD_Total                AS DEC  NO-UNDO.
DEF VAR LD_Reverse              AS DEC  NO-UNDO.
DEF VAR LI_PolSerNo             AS INT  NO-UNDO.
DEF VAR LC_Disregard            AS CHAR NO-UNDO.
DEF VAR LD_WDate                AS DATE NO-UNDO.
DEF VAR LI_Days                 AS INT  NO-UNDO.
DEF VAR LI_DaysSuspended        AS INT  NO-UNDO.

DEF VAR dPrvDate                AS DATE NO-UNDO.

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
    FIELD T-OldInception AS DATE
    INDEX T-ENDFYL T-Issued DESCENDING T-OldInception DESCENDING T-PolSerNo DESCENDING.
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
  IF RETURN-VALUE = "ERROR" THEN RETURN "NO-C/Y".
ASSIGN LI_RoundTo = INTEGER(ENTRY(3,LC_Work))
       LI_PolPeriod = POLCOM.Next_Premium - POLCOM.Inception
       LI_EndPeriod = POLCOM.Next_Premium - POLCOM.EndInception.
/*
IF product.alproduct THEN DO:
   RUN cmp_alp_endprem.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   RETURN "".
END.
*/
IF PRODUCT.Category = "M" THEN DO:
   ASSIGN PD_AmdPrem = 0
          PD_Issued  = TODAY.
   IF PRODUCT.Open_Cover THEN DO:
      /* Find Original Policy Certificate Record */
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type   = "1"
                      AND B-POLCOM.Product    = POLCOM.Product
                      AND B-POLCOM.Policy_No  = POLCOM.Policy_No
                      AND B-POLCOM.Policy_Seq = POLCOM.Policy_Seq
                       NO-LOCK NO-ERROR.
      IF AVAILABLE B-POLCOM THEN DO:
         ASSIGN PD_AmdPrem = - B-POLCOM.Net_Premium
                PD_Issued  = B-POLCOM.Issued.
      END.
   END.
   ELSE DO:
      FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                        AND SUBFYL.Policy_No = POLCOM.Policy_No 
                        AND SUBFYL.FC_Net    <> 0 NO-LOCK:
          ASSIGN PD_AmdPrem = PD_AmdPrem - SUBFYL.FC_Net
                 PD_Issued  = SUBFYL.Issued.
      END.
   END.
   RETURN "".
END.

RUN insur\SuspDays.p (BUFFER POLCOM, OUTPUT LI_DaysSuspended).
FOR EACH SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                  AND SUBFYL.Policy_No = POLCOM.Policy_No 
                  AND SUBFYL.FC_Net    <> 0
                  AND SUBFYL.Inception >= POLCOM.Inception NO-LOCK:

    LC_Disregard = "DQ" + (IF GC_CoDir = "SNA" AND SUBFYL.Issued < DATE(12,13,1999)
                              THEN "C" 
                              ELSE "").
    /*MESSAGE "Read:" SUBFYL.Sub_Type SUBFYL.Inception SUBFYL.Sub_Status Subfyl.FC_Net. */
    IF INDEX(LC_Disregard, SUBFYL.Sub_Status) > 0 OR
       INDEX("68", SUBFYL.Sub_Type)   > 0 THEN NEXT.
    /*MESSAGE "Considered:" SUBFYL.Sub_Type SUBFYL.Inception SUBFYL.Sub_Status Subfyl.FC_Net.*/
    CREATE T-ENDFYL.
    ASSIGN T-Inception   = SUBFYL.Inception
           T-Expiry      = SUBFYL.Expiry
           T-Issued      = SUBFYL.Issued
           T-Endno       = SUBFYL.Endors_No
           T-PolSerNo    = SUBFYL.Pol_SerNo
           T-Net         = SUBFYL.FC_Net
           T-Premium     = 0
           T-RIPathList  = ""
           T-RIPremList  = ""
           T-OldInception = SUBFYL.Inception.
END.
ASSIGN dPrvDate = POLCOM.EndInception
       dPrvDate = POLCOM.Expiry + 1.

FOR EACH T-ENDFYL:
    IF T-Inception >= dPrvDate THEN DO:
        T-Inception = dPrvDate. 
    END.
    ELSE DO:
       dPrvDate = T-Inception.
    END.
END.

ASSIGN LD_Total   = 0
       LD_Reverse = 0
       dPrvDate   = ?. /* used from now on to store Previous Expiry of SUBFYL */
FOR EACH T-ENDFYL ,
    EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = T-ENDFYL.T-PolSerNo NO-LOCK:
    IF NOT PRODUCT.ALPRODUCT AND dPrvDate <> ? AND
                            T-Expiry > dPrvDate THEN NEXT.
    dPrvDate = T-Expiry.
    IF T-Inception >= POLCOM.EndInception AND
       T-Inception = T-OldInception THEN DO:
       ASSIGN T-Premium  = T-Net
              LD_Reverse = LD_Reverse + T-Premium.

    /* MESSAGE "S-Issued:" T-Issued SKIP
            "Previous:" dPrvDate SKIP(1)
            "S-Inception:" T-Inception SKIP
            "E-Inception:" POLCOM.EndInception SKIP(1)
            "Premium:" T-Net SKIP(1)
            "Reverse:" LD_Reverse SKIP
            "Total:" LD_Total.  */
    END.
    ELSE DO:
       IF PRODUCT.WholePeriod OR 
          B-POLCOM.Pay_Frq = "S" OR
          B-POLCOM.OldSystem THEN DO:
          IF POLCOM.EndInception < T-Expiry THEN DO:
             ASSIGN T-Premium = - (T-Net  * 
                                  ((T-Expiry + LI_DaysSuspended) - POLCOM.EndInception)) / 
                                  (T-Expiry - T-Inception).
          END.
          ELSE DO:
             ASSIGN T-Premium = - (T-Net  * 
                                  ((T-Expiry + LI_DaysSuspended) - POLCOM.EndInception)) / 
                                  (T-Expiry - T-Inception).
          END.
          IF PRODUCT.WholePeriod THEN DO:
             IF T-Expiry = POLCOM.EndInception THEN  /* Period Extension */
                T-Premium = - T-Net.
             
          END.
          /* MESSAGE "Old Net:" T-Net SKIP
                     "End.Days:" ((T-Expiry + LI_DaysSuspended) - POLCOM.EndInception) SKIP
                     "Suspended for:" LI_DaysSuspended "Days" SKIP
                     "Period Days:" (T-Expiry - T-Inception) SKIP
                     "Ratio1:" (T-Expiry - POLCOM.EndInception) / 
                                  (T-Expiry - T-Inception) SKIP
                     "Ratio2:" ((T-Expiry + LI_DaysSuspended) - POLCOM.EndInception) / 
                                  (T-Expiry - T-Inception) SKIP
                     "Premium:" T-Premium
                     "Total:" (LD_Total + T-Premium). */
       END.
       ELSE DO:
           ASSIGN LI_Days  = T-Expiry - T-Inception
                 T-Premium = - (T-Net *
                               ((T-Expiry + LI_DaysSuspended )- POLCOM.EndInception) / LI_Days).
          /* MESSAGE "End.Inception:" POLCOM.EndInception SKIP
                     "Expiry:" T-Expiry SKIP
                     "Suspended for:" LI_DaysSuspended "Days" SKIP
                     "#Days:"  STRING(LI_Days,">>>9") SKIP
                     "Ratio:"  STRING(((T-Expiry + LI_DaysSuspended - POLCOM.EndInception) / LI_Days),"->>>9.99999999") SKIP
                     "Premium:" B-POLCOM.Net_Premium SKIP
                     "End.Premium:" T-Premium SKIP(1)
                     "Total:" (LD_Total + T-Premium). */
       END.
       IF T-Expiry >= POLCOM.EndInception THEN
          ASSIGN LD_Total = LD_Total + T-Premium.
        /* MESSAGE "Premium:" T-Premium SKIP
               "Total:"   LD_Total SKIP
               "Reverse:" LD_Reverse SKIP(1). */
    END.
    /* MESSAGE "Premium:" T-Premium SKIP
            "Total:"   LD_Total SKIP
            "Reverse:" LD_Reverse SKIP(1)
           "Inception:" T-Inception SKIP
            "Expiry:" T-Expiry SKIP
            "Endors:" T-EndNo SKIP
            "Issued:" T-Issued SKIP
            "I-Net:"  T-Net SKIP(1)
            "Y-Net:"  B-POLCOM.Net_Premium
            "C-Net:"  T-Premium. */
END.
ASSIGN PD_AmdPrem = ROUND(LD_Total - LD_Reverse, LI_RoundTo)
       PD_Issued  = TODAY.

IF PD_AmdPrem <> 0 THEN DO:
   FIND FIRST T-ENDFYL NO-LOCK NO-ERROR.
   IF AVAILABLE T-ENDFYL THEN
      ASSIGN PD_Issued = T-ENDFYL.T-Issued.
END.

/*IF GL_DEVELOP THEN
   MESSAGE "Total:" LD_Total SKIP
         "Reverse:" LD_Reverse SKIP
         "Amendment Premium:" PD_AmdPrem SKIP
         "Date: " PD_ISSUED.*/


OUTPUT TO VALUE(GC_Dir + "End.txt").
FOR EACH T-ENDFYL:
    DISPLAY T-Issued FORMAT "99/99/9999"
            T-PolSerNo
            T-OldInception FORMAT "99/99/9999"
            T-Inception    FORMAT "99/99/9999"
            T-Expiry       FORMAT "99/99/9999"
            T-Net         
            T-Premium
      WITH FRAME XXX DOWN STREAM-IO WIDTH 200.
END.
OUTPUT CLOSE.

RETURN "".
/*
PROCEDURE cmp_alp_endprem:
    DEFINE BUFFER P-POLCOM FOR POLCOM.
    DEF VAR LI_OLDPOLSERNO AS INT NO-UNDO.
    DEF VAR LI_work        AS INT NO-UNDO.
    ASSIGN PD_AmdPrem = 0 
           PD_Issued  = TODAY.
    FIND SMAALP WHERE SMAALP.POLSERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SMAALP  THEN RETURN "Smaalp not found".
    LI_OLDPOLSERNO = int(DQ-LOOKUP("ORG_POL" , SMAALP.AMND_DATA, "" , "=|")).
    FIND P-POLCOM WHERE P-POLCOM.POL_SERNO = LI_OLDPOLSERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE P-POLCOM THEN RETURN "OLD Polcom record not found".

    ASSIGN LD_FROMDATE = POLCOM.EndInception
           LI_WORK = MAX(INDEX("M Q  H     Y",P-POLCOM.PAY_FRQ),1).

    DO WHILE LD_FROMDATE < P-POLCOM.NEXT_PREMIUM:

       ASSIGN LD_OPAMT      = SMAALP.frqAloc_Amt 
              LC_ListFund   = smaalp.PrmFnd .
       
       assign Ld_TODATE =  LD_FROMDATE.
       RUN LIB\ADDMTH.P (INPUT-OUTPUT Ld_TODATE, LI_WORK).

       ASSIGN LD_Ratio = 1.

       /*IF LD_FROMDATE < Pend_inception AND Ld_TODATE > Pend_inception THEN DO:
          ASSIGN ld_ratio = (Ld_TODATE - Pend_inception) / (Ld_TODATE - LD_FROMDATE).
       END.*/

       ASSIGN LD_OPAMT = - ROUND(LD_OPAMT * LD_Ratio , 2)
              Palocamt = Palocamt + LD_OPAMT.

       ASSIGN LC_VARDRG   = (IF O-POLCOM.Pay_Frq = "S" THEN "DscSinglePrmFees" ELSE "DscRegularPrmFees").
       ASSIGN LC_ACCKEYTYP = "PRM".
       RUN Lib\GetOrderKey.p (INPUT-OUTPUT LC_ACCKEYTYP,OUTPUT LC_work).

       ASSIGN LC_ListPct  = ENTRY(4,LC_ListFund,"|")
              LC_ListFund = ENTRY(3,LC_ListFund,"|")
              LC_ACCKEY  = TRIM(O-POLCOM.PRODUCT) + "/" + TRIM(STRING(O-POLCOM.POLICY_NO))
              LD_OPdate  = LD_FROMDATE
              LC_ACCKEY  = LC_ACCKEY + "/" + LC_ACCKEYTYP.
       IF LD_OPAMT > 0  THEN DO:
          RUN PLC_ORD(BUFFER O-POLCOM,"IA","P").
          RUN PLC_ORD(BUFFER O-POLCOM,"FUND","P").
       END.
       ELSE IF LD_OPAMT < 0 THEN DO:
           RUN PLC_ORD(BUFFER O-POLCOM,"FUND","S").
           RUN PLC_ORD(BUFFER O-POLCOM,"IA","S").
       END.
       IF RETURN-VALUE <> "" THEN UNDO FIXAMDORD, RETURN "Could not place negative order".
       ASSIGN LD_FROMDATE = LD_TODATE.
    END.


END PROCEDURE.
*/
