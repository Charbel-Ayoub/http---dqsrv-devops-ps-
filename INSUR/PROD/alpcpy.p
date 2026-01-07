/*   File: insur\prod\ALPCpy.p
  Purpose: Copy Advanced Life Plan SMA Record
*/
{INCL\SYSVAR.I}
    {INCL\DQ-LOOKUP.I}
DEF INPUT PARAMETER PI_FromSerNo AS INT  NO-UNDO.
DEF INPUT PARAMETER PI_ToSerNo   AS INT  NO-UNDO.
DEF INPUT PARAMETER PL_Policy    AS LOG  NO-UNDO.

DEF BUFFER B-POLCOM     FOR POLCOM.
DEF BUFFER B-SMAALP     FOR SMAALP.
DEF BUFFER B-ALPINS     FOR ALPINS.
DEF BUFFER B-ALPINSCVR  FOR ALPINSCVR.
DEF BUFFER B-ALPDPND    FOR ALPDPND.
DEF BUFFER B-ALPTRM     FOR ALPTRM.
DEF BUFFER B-ALPSTR     FOR ALPSTR.

DEF VAR cProduct    AS CHAR NO-UNDO.
DEF VAR iFltno      AS INT  NO-UNDO.
DEF VAR LL_FRZD     AS LOG  NO-UNDO.
DEF VAR LL_RNW      AS LOG  NO-UNDO.
DEF VAR LC_TYPE     AS CHAR NO-UNDO.
DEF VAR LC_WORK     AS CHAR NO-UNDO.
DEF VAR LI_Year     AS INT  NO-UNDO.
DEF VAR LI_PolSeq   AS INT  NO-UNDO.
DEF VAR LC_return   AS CHAR NO-UNDO.
DEF VAR LL_PaidUp   AS LOG  NO-UNDO.

FIND POLCOM WHERE POLCOM.pol_serno = PI_FromSerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM-FOUND".

FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT-FOUND".

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR-A"
   ON QUIT  UNDO, RETURN "ERROR-B"
   ON STOP  UNDO, RETURN "ERROR-C":

   FIND SMAALP WHERE SMAALP.Pol_SerNo = PI_FromSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SMAALP THEN RETURN "NO-SMAALP-FOUND".
   CREATE B-SMAALP.
   BUFFER-COPY   SMAALP
            TO B-SMAALP
        ASSIGN B-SMAALP.Pol_SerNo = PI_ToSerNo.

   FOR EACH ALPINS WHERE ALPINS.Pol_SerNo = PI_FromSerNo:
       CREATE B-ALPINS.
       BUFFER-COPY   ALPINS
                TO B-ALPINS
            ASSIGN B-ALPINS.Pol_SerNo = PI_ToSerNo.
   END.
    FOR EACH ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = PI_FromSerNo:
       CREATE B-ALPINSCVR.
       BUFFER-COPY   ALPINSCVR
                TO B-ALPINSCVR
            ASSIGN B-ALPINSCVR.Pol_SerNo = PI_ToSerNo.
   END.

   FOR EACH ALPDPND WHERE ALPDPND.Pol_SerNo = PI_FromSerNo:
       CREATE B-ALPDPND.
       BUFFER-COPY   ALPDPND
                TO B-ALPDPND
            ASSIGN B-ALPDPND.Pol_SerNo = PI_ToSerNo.
   END.

   FOR EACH ALPTRM WHERE ALPTRM.Pol_SerNo = PI_FromSerNo:
       CREATE B-ALPTRM.
       BUFFER-COPY   ALPTRM
                TO B-ALPTRM
            ASSIGN B-ALPTRM.Pol_SerNo = PI_ToSerNo.
   END.
   /* DELETE DEROGATION RECORDS IF ANY */
   RUN insur\prod\GetFleetPrd.p (BUFFER POLCOM, OUTPUT cProduct, OUTPUT iFltno).
   FOR EACH ALPSTR WHERE ALPSTR.Product = cProduct + "/" + TRIM(STRING(POLCOM.Pol_SerNo)):
       CREATE B-ALPSTR.
       BUFFER-COPY   ALPSTR
                TO B-ALPSTR
            ASSIGN B-ALPSTR.Product = cProduct + "/" + TRIM(STRING(PI_ToSerNo)).
   END.
   ASSIGN LL_FRZD = LOOKUP("AMD-FRZD",PRODUCT.PRODUCTSCOPE) > 0
          LL_RNW = (DAY(POLCOM.Next_Premium) = DAY(POLCOM.Expiry) AND 
                    MONTH(POLCOM.Next_Premium) = MONTH(POLCOM.Expiry) and
					(POLCOM.Next_Premium - POLCOM.INCEPTION) > 360)
          LL_PaidUp = (IF DQ-LOOKUP("Paid-Up",B-SMAALP.Wrn_Detail ,"", "=|") = "Y" THEN TRUE ELSE FALSE).
   ASSIGN LC_return = "".
   IF PRODUCT.ALPRODUCT AND (LL_RNW OR LL_FRZD) THEN DO:
      LC_TYPE = (IF POLCOM.STATUS_CODE = "A" THEN "T" ELSE "R").
      RUN INSUR\PROD\ALP\NEWIMAGE.P (PI_ToSerNo,PI_FromSerNo, LC_TYPE,FALSE).
      IF RETURN-VALUE <> "" THEN IF LC_TYPE <> "T" THEN UNDO, RETURN RETURN-VALUE.
                            ELSE DO:
                              ASSIGN LC_return = "T: " + RETURN-VALUE.
                              FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = PI_ToSerNo NO-LOCK NO-ERROR.
                              IF AVAILABLE B-POLCOM THEN DO:
                               /*IF LL_RNW THEN DO:*/
                                  RUN CreateRi.
                                  IF RETURN-VALUE <> "" THEN ASSIGN LC_return = LC_return + " AND " + RETURN-VALUE.
                              END.
                              RETURN LC_return.
                            END.
   END.
   ELSE DO:
       FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = PI_ToSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAILABLE B-POLCOM THEN
       ASSIGN LC_WORK   = STRING(B-POLCOM.Policy_Seq,"9999")
              LI_Year   = INTEGER(SUBSTR(LC_WORK,1,2))
              LI_PolSeq = INTEGER(SUBSTR(LC_WORK,3,2)) + 1
              B-POLCOM.Policy_Seq = (LI_Year * 100) + LI_PolSeq
			  b-polcom.EndInception = (IF b-polcom.PAY_FRQ <> "M"  
                                         THEN MAX(TODAY, b-polcom.INCEPTION) ELSE b-polcom.Next_Premium).
   END.
   FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = PI_ToSerNo NO-LOCK NO-ERROR.
   IF AVAILABLE B-POLCOM THEN DO:
   /*IF LL_RNW THEN DO:*/
       RUN CreateRi.
       IF RETURN-VALUE <> "" THEN do:
           UNDO, RETURN RETURN-VALUE.
       END.
   END.
END.
RETURN "".

PROCEDURE CreateRi:
    DEF VAR LI_PrvCess AS INT  NO-UNDO.
    DEF VAR LD_ISSUED  AS DATE NO-UNDO.
    DEF VAR Linsno     AS INT  NO-UNDO.
    DEF VAR LCSERNO    AS INT  NO-UNDO.
    DEF VAR LD_TSROC   AS DEC  NO-UNDO.
    DEF VAR LD_TSIOC   AS DEC  NO-UNDO.
    DEF VAR LD_RIPRM   AS DEC  NO-UNDO.
    DEF VAR ld_ttysar  AS DEC  NO-UNDO.
    DEF VAR LD_FacPct  AS DEC  NO-UNDO.
    DEF VAR LD_QsPct   AS DEC  NO-UNDO.
    DEF VAR LD_S1Pct   AS DEC  NO-UNDO.
    DEF VAR LD_S2Pct   AS DEC  NO-UNDO.
    DEF VAR LD_S3Pct   AS DEC  NO-UNDO.
    DEF VAR LD_F1Pct   AS DEC  NO-UNDO.
    DEF VAR LD_F2Pct   AS DEC  NO-UNDO.
    DEF VAR LD_F3Pct   AS DEC  NO-UNDO.
    DEF VAR LD_XPct    AS DEC  NO-UNDO.

    DEF BUFFER T-CESSION FOR CESSION.
    DEF BUFFER T-FACESS  FOR FACESS.

    FIND CURRENCY WHERE CURRENCY.CUR_CODE = POLCOM.CUR_CODE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "ERROR IN CURRUNCY TABLE".
    /* modified by a.j.  
    FIND LAST CESSION WHERE CESSION.Product   = POLCOM.Product
                        AND CESSION.Policy_No = POLCOM.Policy_No
                        AND (CESSION.CSerNo    <> ((B-POLCOM.Policy_Seq * 100) + 1) OR
                             CESSION.NetPremium < 0 )
                        /*AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                        AND CESSION.CSerNo    < (B-POLCOM.Policy_Seq * 100)
                        AND CESSION.Rec_Sign  = "0" */
                        USE-INDEX CESSION NO-LOCK NO-ERROR.*/

    FIND FIRST CESSION WHERE CESSION.Product   = POLCOM.Product
                        AND CESSION.Policy_No = POLCOM.Policy_No
                        AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo 
                        AND CESSION.CSerNo    = (POLCOM.Policy_Seq * 100)
                        AND CESSION.Rec_Sign  = "0" 
                        USE-INDEX CESSION NO-LOCK NO-ERROR.

    LI_PrvCess = (IF AVAILABLE CESSION THEN CESSION.CSerNo ELSE 0).
    LD_Issued = (IF B-POLCOM.endInception = ? THEN TODAY ELSE B-POLCOM.endInception).
    LCSERNO = (IF AVAILABLE CESSION THEN CESSION.Pol_SerNo ELSE POLCOM.Pol_SerNo).

    RI-BLOCK:
    FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                       AND CESSION.Policy_No = POLCOM.Policy_No
                       AND CESSION.Pol_SerNo = LCSERNO /*POLCOM.Pol_SerNo */
                       AND CESSION.CSerNo    = LI_PrvCess
                       AND CESSION.Rec_Sign  = "0" 
                       USE-INDEX CESSION NO-LOCK
        ON ERROR  UNDO RI-BLOCK, RETURN "ERROR-1"
        ON ENDKEY UNDO RI-BLOCK, RETURN "ERROR-2"
        ON QUIT   UNDO RI-BLOCK, RETURN "ERROR-3"
        ON STOP   UNDO RI-BLOCK, RETURN "ERROR-4":
        
        RUN CheckCession.
        IF RETURN-VALUE <> "" THEN NEXT. /*UNDO RI-BLOCK, RETURN "ERROR".*/

        ASSIGN Linsno   = 2
               LD_TSROC = 0
               LD_TSIOC = 0.
        IF CESSION.PIN  = 0 OR CESSION.PIN = POLCOM.INSPIN THEN Linsno = 1.

        RUN getmaxsar(Linsno,cession.class_code,INPUT-OUTPUT LD_TSROC,INPUT-OUTPUT LD_TSIOC,INPUT-OUTPUT LD_RIPRM).
        IF (cession.sar_base = "3" AND LD_TSROC = 0) OR 
           (cession.sar_base = "1" AND LD_TSIOC = 0) THEN  NEXT.

        CREATE T-CESSION.
        BUFFER-COPY CESSION TO T-CESSION
             ASSIGN T-CESSION.Policy_No   = B-POLCOM.POLICY_NO
                    T-CESSION.Pol_SerNo   = B-POLCOM.Pol_SerNo 
                    T-CESSION.CSerNo      = (B-POLCOM.Policy_Seq - 1) * 100
                    T-CESSION.REC_TYPE    = "0" /*(IF LC_TYPE = "R" THEN "1" ELSE "0")*/
                    T-CESSION.Created_on  = LD_Issued
                    T-CESSION.C_Inception = B-POLCOM.Inception 
                    T-CESSION.C_Expiry    = B-POLCOM.NextRIPrem
                    T-CESSION.EndorsNo    = B-POLCOM.Endors_No.

        ASSIGN T-CESSION.SUM_INSURED      = LD_TSIOC
               T-CESSION.SUM_AT_RISK      = LD_TSROC
               T-CESSION.NetPremium       = LD_RIPRM
               ld_ttysar                  = (IF cession.sar_base = "3" THEN CESSION.SUM_AT_RISK ELSE CESSION.SUM_INSURED).

        IF LL_PaidUp THEN DO:
           ASSIGN T-CESSION.NetPremium = 0
                  T-CESSION.CESSNOTES  = "".
        END.

        ASSIGN LD_FacPct = CESSION.FacPct
               LD_QsPct  = CESSION.QsPct
               LD_S1Pct  = ROUND(max(CESSION.SnSAR[1],0) * 100 / ld_ttysar,2)
               LD_S2Pct  = ROUND(max(CESSION.SnSAR[2],0) * 100 / ld_ttysar,2)
               LD_S3Pct  = ROUND(max(CESSION.SnSAR[3],0) * 100 / ld_ttysar,2)
               LD_F1Pct  = ROUND(max(CESSION.FoSAR[1],0) * 100 / ld_ttysar,2)
               LD_F2Pct  = ROUND(max(CESSION.FoSAR[2],0) * 100 / ld_ttysar,2)
               LD_F3Pct  = ROUND(max(CESSION.FoSAR[3],0) * 100 / ld_ttysar,2).

        ASSIGN LD_XPct   = LD_QsPct + LD_FacPct + LD_S1Pct + LD_S2Pct + LD_S3Pct + LD_F1Pct + LD_F2Pct + LD_F3Pct.
        IF  LD_XPct <> 100 AND LD_F3Pct  > 0 THEN ASSIGN LD_F3Pct  = max(LD_F3Pct  + 100 - LD_XPct,0).
        ASSIGN LD_XPct   = LD_QsPct + LD_FacPct + LD_S1Pct + LD_S2Pct + LD_S3Pct + LD_F1Pct + LD_F2Pct + LD_F3Pct.
        IF  LD_XPct <> 100 AND LD_F2Pct  > 0 THEN ASSIGN LD_F2Pct  = max(LD_F2Pct  + 100 - LD_XPct,0).
        ASSIGN LD_XPct   = LD_QsPct + LD_FacPct + LD_S1Pct + LD_S2Pct + LD_S3Pct + LD_F1Pct + LD_F2Pct + LD_F3Pct.
        IF  LD_XPct <> 100 AND LD_F1Pct  > 0 THEN ASSIGN LD_F1Pct  = max(LD_F1Pct  + 100 - LD_XPct,0).
        ASSIGN LD_XPct   = LD_QsPct + LD_FacPct + LD_S1Pct + LD_S2Pct + LD_S3Pct + LD_F1Pct + LD_F2Pct + LD_F3Pct.
        IF  LD_XPct <> 100 AND LD_S3Pct  > 0 THEN ASSIGN LD_S3Pct  = max(LD_S3Pct  + 100 - LD_XPct,0).
        ASSIGN LD_XPct   = LD_QsPct + LD_FacPct + LD_S1Pct + LD_S2Pct + LD_S3Pct + LD_F1Pct + LD_F2Pct + LD_F3Pct.
        IF  LD_XPct <> 100 AND LD_S2Pct  > 0 THEN ASSIGN LD_S2Pct  = max(LD_S2Pct  + 100 - LD_XPct,0).
        ASSIGN LD_XPct   = LD_QsPct + LD_FacPct + LD_S1Pct + LD_S2Pct + LD_S3Pct + LD_F1Pct + LD_F2Pct + LD_F3Pct.
        IF  LD_XPct <> 100 AND LD_S1Pct  > 0 THEN ASSIGN LD_S1Pct  = max(LD_S1Pct  + 100 - LD_XPct,0).
        ASSIGN LD_XPct   = LD_QsPct + LD_FacPct + LD_S1Pct + LD_S2Pct + LD_S3Pct + LD_F1Pct + LD_F2Pct + LD_F3Pct.
        IF  LD_XPct <> 100 AND LD_QSPct  > 0 THEN ASSIGN LD_QSPct  = max(LD_QSPct  + 100 - LD_XPct,0).
        ASSIGN LD_XPct   = LD_QsPct + LD_FacPct + LD_S1Pct + LD_S2Pct + LD_S3Pct + LD_F1Pct + LD_F2Pct + LD_F3Pct.
        IF  LD_XPct <> 100 AND LD_FACPct  > 0 THEN ASSIGN LD_FACPct  = max(LD_FACPct  + 100 - LD_XPct,0).
        /*
        IF  LD_XPct <> 100 THEN DO:
                 IF LD_F3Pct  > 0 THEN ASSIGN LD_F3Pct  = LD_F3Pct  + 100 - LD_XPct.
            ELSE IF LD_F2Pct  > 0 THEN ASSIGN LD_F2Pct  = LD_F2Pct  + 100 - LD_XPct.
            ELSE IF LD_F1Pct  > 0 THEN ASSIGN LD_F1Pct  = LD_F1Pct  + 100 - LD_XPct.
            ELSE IF LD_S3Pct  > 0 THEN ASSIGN LD_S3Pct  = LD_S3Pct  + 100 - LD_XPct.
            ELSE IF LD_S2Pct  > 0 THEN ASSIGN LD_S2Pct  = LD_S2Pct  + 100 - LD_XPct.
            ELSE IF LD_S1Pct  > 0 THEN ASSIGN LD_S1Pct  = LD_S1Pct  + 100 - LD_XPct.
            ELSE IF LD_FacPct > 0 THEN ASSIGN LD_FacPct = LD_FacPct + 100 - LD_XPct.
            ELSE IF LD_QsPct  > 0 THEN ASSIGN LD_QsPct  = LD_QsPct  + 100 - LD_XPct.
        END.
        */
        ASSIGN ld_ttysar            = (IF t-cession.sar_base = "3" THEN T-CESSION.SUM_AT_RISK ELSE T-CESSION.SUM_INSURED)
               T-CESSION.FacPct     = LD_FacPct
               T-CESSION.FacSar     = ROUND(T-CESSION.FacPct * ld_ttysar / 100,0)
               T-CESSION.QsPct      = LD_QsPct
               T-CESSION.QsSar      = ROUND(T-CESSION.QsPct * ld_ttysar / 100,0)
               T-CESSION.SnSar[1]   = ROUND(LD_S1Pct        * ld_ttysar / 100,0)
               T-CESSION.SnSar[2]   = ROUND(LD_S2Pct        * ld_ttysar / 100,0)
               T-CESSION.SnSar[3]   = ROUND(LD_S3Pct        * ld_ttysar / 100,0)
               T-CESSION.FoSar[1]   = ROUND(LD_F1Pct        * ld_ttysar / 100,0)
               T-CESSION.FoSar[2]   = ROUND(LD_F2Pct        * ld_ttysar / 100,0)
               T-CESSION.FoSar[3]   = ROUND(LD_F3Pct        * ld_ttysar / 100,0).

       ASSIGN LD_XPct = T-CESSION.FacSar + T-CESSION.QsSar + T-CESSION.SnSar[1] + T-CESSION.SnSar[2] + 
                        T-CESSION.SnSar[3] + T-CESSION.FoSar[1] + T-CESSION.FoSar[2] + T-CESSION.FoSar[3].
       IF LD_XPct <> ld_ttysar AND T-CESSION.FoSar[3] > 0 THEN 
                     ASSIGN T-CESSION.FoSar[3] = MAX(T-CESSION.FoSar[3] + ld_ttysar - LD_XPct,0).
       ASSIGN LD_XPct = T-CESSION.FacSar + T-CESSION.QsSar + T-CESSION.SnSar[1] + T-CESSION.SnSar[2] + 
                        T-CESSION.SnSar[3] + T-CESSION.FoSar[1] + T-CESSION.FoSar[2] + T-CESSION.FoSar[3].
       IF LD_XPct <> ld_ttysar AND T-CESSION.FoSar[2] > 0 THEN 
                     ASSIGN T-CESSION.FoSar[2] = MAX(T-CESSION.FoSar[2] + ld_ttysar - LD_XPct,0).
       ASSIGN LD_XPct = T-CESSION.FacSar + T-CESSION.QsSar + T-CESSION.SnSar[1] + T-CESSION.SnSar[2] + 
                        T-CESSION.SnSar[3] + T-CESSION.FoSar[1] + T-CESSION.FoSar[2] + T-CESSION.FoSar[3].
       IF LD_XPct <> ld_ttysar AND T-CESSION.FoSar[1] > 0 THEN 
                     ASSIGN T-CESSION.FoSar[1] = MAX(T-CESSION.FoSar[1] + ld_ttysar - LD_XPct,0).
       ASSIGN LD_XPct = T-CESSION.FacSar + T-CESSION.QsSar + T-CESSION.SnSar[1] + T-CESSION.SnSar[2] + 
                        T-CESSION.SnSar[3] + T-CESSION.FoSar[1] + T-CESSION.FoSar[2] + T-CESSION.FoSar[3].
       IF LD_XPct <> ld_ttysar AND T-CESSION.SnSar[3] > 0 THEN 
                     ASSIGN T-CESSION.SnSar[3] = MAX(T-CESSION.SnSar[3] + ld_ttysar - LD_XPct,0).
       ASSIGN LD_XPct = T-CESSION.FacSar + T-CESSION.QsSar + T-CESSION.SnSar[1] + T-CESSION.SnSar[2] + 
                        T-CESSION.SnSar[3] + T-CESSION.FoSar[1] + T-CESSION.FoSar[2] + T-CESSION.FoSar[3].
       IF LD_XPct <> ld_ttysar AND T-CESSION.SnSar[2] > 0 THEN 
                     ASSIGN T-CESSION.SnSar[2] = MAX(T-CESSION.SnSar[2] + ld_ttysar - LD_XPct,0).
       ASSIGN LD_XPct = T-CESSION.FacSar + T-CESSION.QsSar + T-CESSION.SnSar[1] + T-CESSION.SnSar[2] + 
                        T-CESSION.SnSar[3] + T-CESSION.FoSar[1] + T-CESSION.FoSar[2] + T-CESSION.FoSar[3].
       IF LD_XPct <> ld_ttysar AND T-CESSION.SnSar[1] > 0 THEN 
                     ASSIGN T-CESSION.SnSar[1] = MAX(T-CESSION.SnSar[1] + ld_ttysar - LD_XPct,0).
       ASSIGN LD_XPct = T-CESSION.FacSar + T-CESSION.QsSar + T-CESSION.SnSar[1] + T-CESSION.SnSar[2] + 
                        T-CESSION.SnSar[3] + T-CESSION.FoSar[1] + T-CESSION.FoSar[2] + T-CESSION.FoSar[3].
       IF LD_XPct <> ld_ttysar AND T-CESSION.QsSar > 0 THEN 
                     ASSIGN T-CESSION.QsSar = MAX(T-CESSION.QsSar + ld_ttysar - LD_XPct,0).
       ASSIGN LD_XPct = T-CESSION.FacSar + T-CESSION.QsSar + T-CESSION.SnSar[1] + T-CESSION.SnSar[2] + 
                        T-CESSION.SnSar[3] + T-CESSION.FoSar[1] + T-CESSION.FoSar[2] + T-CESSION.FoSar[3].
       IF LD_XPct <> ld_ttysar AND T-CESSION.FacSar > 0 THEN 
                     ASSIGN T-CESSION.FacSar = MAX(T-CESSION.FacSar + ld_ttysar - LD_XPct,0).
        /*
        IF LD_XPct <> ld_ttysar THEN DO:
                IF T-CESSION.FoSar[3] > 0 THEN ASSIGN T-CESSION.FoSar[3] = T-CESSION.FoSar[3] + ld_ttysar - LD_XPct.
           ELSE IF T-CESSION.FoSar[2] > 0 THEN ASSIGN T-CESSION.FoSar[2] = T-CESSION.FoSar[2] + ld_ttysar - LD_XPct.
           ELSE IF T-CESSION.FoSar[1] > 0 THEN ASSIGN T-CESSION.FoSar[1] = T-CESSION.FoSar[1] + ld_ttysar - LD_XPct.
           ELSE IF T-CESSION.SnSar[3] > 0 THEN ASSIGN T-CESSION.SnSar[3] = T-CESSION.SnSar[3] + ld_ttysar - LD_XPct.
           ELSE IF T-CESSION.SnSar[2] > 0 THEN ASSIGN T-CESSION.SnSar[2] = T-CESSION.SnSar[2] + ld_ttysar - LD_XPct.
           ELSE IF T-CESSION.SnSar[1] > 0 THEN ASSIGN T-CESSION.SnSar[1] = T-CESSION.SnSar[1] + ld_ttysar - LD_XPct.
           ELSE IF T-CESSION.FacSar   > 0 THEN ASSIGN T-CESSION.FacSar   = T-CESSION.FacSar   + ld_ttysar - LD_XPct.
           ELSE IF T-CESSION.QsSar    > 0 THEN ASSIGN T-CESSION.QsSar    = T-CESSION.QsSar    + ld_ttysar - LD_XPct.
        END.
        */
        ASSIGN T-CESSION.CessStatus  = "9".
            /*(IF T-CESSION.FacSAR > 0 
               THEN TRIM(STRING(B-POLCOM.Endors_No,">>>>>>>9")) ELSE "9").*/
        /* IF Facultative > 0 THEN
              - Save Endorsement# because we need it to generate
                Facultative a/c Doc. then we'll replace
                T-CESSION.CessStatus  by "9".  */
        
        IF T-CESSION.FacSAR > 0 THEN DO:
           /*
           FIND LAST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_SerNo 
                              AND FACESS.CSerNo    = LI_PrvCess
                              AND FACESS.CSign     = 0 NO-LOCK NO-ERROR.
           IF NOT AVAILABLE FACESS THEN UNDO RI-BLOCK, RETURN "ERROR".
           */
           /* Facultative Cessions to be printed & A/cc for as per a Bordereau */
           FOR EACH FACESS WHERE FACESS.Pol_SerNo = CESSION.Pol_SerNo
                             AND FACESS.CSerNo    = LI_PrvCess
                             AND FACESS.CSign     = 0 
                             AND FACESS.InsPIN    = CESSION.PIN NO-LOCK:
               CREATE T-FACESS.
               BUFFER-COPY   FACESS TO T-FACESS
                    ASSIGN T-FACESS.Pol_SerNo       = T-CESSION.Pol_SerNo
                           T-FACESS.CSerNo          = T-CESSION.CserNo
                           T-FACESS.C_Inception     = T-CESSION.C_Inception
                           T-FACESS.C_Expiry        = T-CESSION.C_Expiry
                           T-FACESS.FCStatus        = "3" /* Confirmed */
                           T-FACESS.CededPct        = T-CESSION.FacPct
                           T-FACESS.CededPrem       = ROUND(T-CESSION.NetPremium  * T-FACESS.CededPct / 100, CURRENCY.Nbr_Dec)
                           T-FACESS.OrgCededPrem    = T-FACESS.CededPrem
                           T-FACESS.AckDate         = LD_Issued
                           T-FACESS.AckReceived     = yes
                           T-FACESS.CessNotes       = "Receipt#" + TRIM(STRING(B-POLCOM.Endors_No,">>>>>>>9")) +
                                                      ",s/n:" + TRIM(STRING(0,">>>>>>>>>9"))
                           T-FACESS.StatusDate      = LD_Issued.
           END.
        END.
        
    END.
    RETURN "".
END PROCEDURE.

PROCEDURE getmaxsar:
    DEFINE INPUT  PARAMETER Psma       AS INT  NO-UNDO.
    DEFINE INPUT  PARAMETER Pclass     AS CHAR NO-UNDO.
    DEFINE INPUT-OUTPUT PARAMETER Psar AS DEC  NO-UNDO.
    DEFINE INPUT-OUTPUT PARAMETER Psi  AS DEC  NO-UNDO.
    DEFINE INPUT-OUTPUT PARAMETER Pprm AS DEC  NO-UNDO.

    DEFINE VAR Ld_sar AS DEC NO-UNDO.
    DEFINE VAR Ld_tmpsar AS DEC NO-UNDO.
    DEFINE VAR Ld_si  AS DEC NO-UNDO.
    ASSIGN Ld_sar = 0
           Ld_si  = 0
           Pprm   = 0.
    FOR EACH POLATM WHERE POLATM.POL_SERNO = b-POLCOM.POL_SERNO
                      AND POLATM.SMA_NO    = Psma NO-LOCK:
        IF POLATM.Class_Code = Pclass THEN DO:
           ASSIGN Ld_tmpsar = (IF POLATM.SAR_Amt < 0 THEN POLATM.SI_Amt ELSE POLATM.SAR_Amt)
                  Pprm      = Pprm + (IF POLATM.AnnRIPrem = 0 THEN POLATM.AnnCvrPrem ELSE POLATM.AnnRIPrem).
           IF GC_CODIR <> "Medgulf" THEN DO:
              IF Ld_tmpsar > LD_SAR THEN ASSIGN Ld_sar = Ld_tmpsar
                                                Ld_si  = POLATM.SI_Amt.
           END.
           ELSE ASSIGN Ld_sar = Ld_sar + Ld_tmpsar
                       Ld_si  = Ld_si  + POLATM.SI_Amt.
        END.
    END.
    IF Ld_sar > 0 THEN ASSIGN Psar = Ld_sar
                              Psi  = Ld_si.
    RETURN "".
END PROCEDURE.

{insur\ChkRICss.i}

/* eof insur\prod\ALPCpy.p */
