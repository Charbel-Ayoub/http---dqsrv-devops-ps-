/*---------------------------------------------
    File:   insur\Funds\ProcsTrans.p
            To be Executed When the Order Header is set to "Processed"
    
            A. El-Khoury
-----------------------------------------------*/
DEF INPUT PARAMETER PC_FISCAL  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_STATION AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_ORDER   AS INT  NO-UNDO.

DEF BUFFER A-ULPTRANS FOR ULPTRANS.
DEF BUFFER B-ULPTRANS FOR ULPTRANS.
DEF BUFFER R-ULPTRANS FOR ULPTRANS.
DEF BUFFER B-POLCOM   FOR POLCOM.
DEF BUFFER B-ORDTRN   FOR ORDTRN.
DEF BUFFER B-FUNDBAL  FOR FUNDBAL.
DEF TEMP-TABLE T-ORDTRN NO-UNDO LIKE ORDTRN.
DEF VAR LC_CCurCode     AS CHAR         NO-UNDO.
DEF VAR LC_OPCUR        AS CHAR         NO-UNDO.
DEF VAR LI_DocDetail    AS INT          NO-UNDO.
DEF VAR LI_Doc_No       AS INT          NO-UNDO.

DEF VAR vcAccount   AS CHAR     NO-UNDO.
DEF VAR LC_FUND     AS CHAR     NO-UNDO.
DEF VAR LC_invcode  AS CHAR     NO-UNDO.
DEF VAR LR_RECID    AS RECID    NO-UNDO.
DEF VAR LC_REF      AS CHAR     NO-UNDO.
DEF VAR LC_CUR      AS CHAR     NO-UNDO.
DEF VAR LC_CCUR     AS CHAR     NO-UNDO.
DEF VAR LC_WORK     AS CHAR     NO-UNDO.
DEF VAR LD_WORK     AS DEC      NO-UNDO.
DEF VAR LD_WORKlc   AS DEC      NO-UNDO.
DEF VAR li_work     AS INT      NO-UNDO.
DEF VAR LD_AMT      AS DEC      NO-UNDO.
DEF VAR LD_TAX      AS DEC      NO-UNDO.
DEF VAR LD_TOTAL    AS DEC      NO-UNDO.
DEF VAR Ld_Currate  AS DEC      NO-UNDO.
DEF VAR Li_adec     AS INT      NO-UNDO.
DEF VAR LI_FLEETNO  AS INT      NO-UNDO.
DEF VAR vcProduct   AS CHAR     NO-UNDO.
DEF VAR lc_fs       AS CHAR     NO-UNDO.
DEF VAR LI_MONTH    AS INT      NO-UNDO.
DEF VAR LI_RETRY    AS INT      NO-UNDO.
DEF VAR LC_OUT      AS CHAR     NO-UNDO.
DEF VAR LC_IN       AS CHAR     NO-UNDO.
DEF VAR LC_OUT1     AS CHAR     NO-UNDO.
DEF VAR LI_REFER    AS INT      NO-UNDO.
DEF VAR LC_paymod   AS CHAR     NO-UNDO.
DEF VAR LL_SURR     AS LOG      NO-UNDO.
DEF VAR LC_Cause    AS CHAR     NO-UNDO.
DEF VAR LC_unp      AS CHAR     NO-UNDO.
DEF VAR ld_cost     AS DEC      NO-UNDO.
DEF VAR ld_costlc   AS DEC      NO-UNDO.
DEF VAR ld_ucost    AS DEC      NO-UNDO.
DEF VAR ld_ucostlc  AS DEC      NO-UNDO.
DEF VAR li_seq      AS INT      NO-UNDO.
{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}
{insur\funds\PlaceOrder.i "NEW"}

FIND ORDHDR WHERE ORDHDR.Fiscal_Year = PC_FISCAL
              AND ORDHDR.Station_No  = PC_STATION
              AND ORDHDR.Order_No    = PI_ORDER NO-LOCK NO-ERROR.
IF NOT AVAILABLE ORDHDR THEN RETURN "".
IF ORDHDR.Trns_Type = "2" THEN DO:
   RUN MgtStl.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   RETURN "".
END.

LC_REF = "#O" + PC_FISCAL + "-" + PC_STATION + "-" + STRING(PI_ORDER).

FOR EACH ulptrans WHERE ULPTRANS.TRN_HDR CONTAINS LC_REF NO-LOCK:
    LR_RECID = RECID(ULPTRANS).
    LEAVE.
END.
IF LR_RECID = ? THEN RETURN "".

FIND ULPTRANS WHERE RECID(ULPTRANS) = LR_RECID NO-LOCK NO-ERROR.

FIND FIRST POLCOM WHERE POLCOM.REC_TYPE  = "1" 
                    AND POLCOM.PRODUCT   = ULPTRANS.PRODUCT
                    AND POLCOM.POLICY_NO = ULPTRANS.POLICY_NO NO-LOCK NO-ERROR.
FIND SMAALP OF POLCOM NO-LOCK NO-ERROR.

/*vcAccount = trim(ULPTRANS.Product) + "/" + trim(string(ULPTRANS.Policy_No)).*/
vcAccount = ORDHDR.Acc_Key.

UPDT-TRANS:
DO TRANSACTION 
      ON ERROR  undo UPDT-TRANS, RETURN "ERROR"
      ON ENDKEY undo UPDT-TRANS, RETURN "ERROR"
      ON STOP   undo UPDT-TRANS, RETURN "ERROR"
      ON QUIT   undo UPDT-TRANS, RETURN "ERROR":
    FIND B-ULPTRANS WHERE RECID(B-ULPTRANS) = LR_RECID EXCLUSIVE NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-ULPTRANS THEN DO:
       UNDO UPDT-TRANS, RETURN "TRANSACTION NOT FOUND".
    END.
    ASSIGN li_work = lookup(LC_REF,B-ulptrans.trn_HDR," ").
    IF ENTRY(LI_WORK,B-ulptrans.trn_SHDR) = "3" THEN DO:
       UNDO UPDT-TRANS, RETURN "TRANSACTION ALREADY PROCESSED".
    END.

    IF LOOKUP(ULPTRANS.trn_typ,"F") > 0 AND AVAILABLE POLCOM THEN DO:
       LL_SURR = FALSE.
       DO-LOOP:
       DO LI_WORK = 1 TO NUM-ENTRIES(ULPTRANS.TRN_HDR," "):
          LC_WORK = ENTRY(LI_WORK,ULPTRANS.TRN_HDR," ").
          IF SUBSTR(LC_WORK,1,2) = "#L" THEN DO:
             LC_WORK = REPLACE(LC_WORK,"#L","#0").
             FOR-LOOP:
             FOR EACH R-ulptrans WHERE R-ULPTRANS.TRN_HDR CONTAINS LC_WORK NO-LOCK:
                 IF LOOKUP(R-ULPTRANS.trn_typ,"9,T") > 0 THEN LL_SURR = TRUE.
                 LEAVE FOR-LOOP.
             END.
             LEAVE DO-LOOP.
          END.
       END.
       RUN Prc_SurrForex.
       IF RETURN-VALUE <> "" THEN DO:
          IF gl_develop THEN MESSAGE "SURR" RETURN-VALUE.
          UNDO, RETURN RETURN-VALUE.
       END.
    END.

    IF LOOKUP(ULPTRANS.trn_typ,"9,T,D") > 0 AND AVAILABLE POLCOM THEN DO:
       LL_SURR = (LOOKUP(ULPTRANS.trn_typ,"9,T") > 0).
       RUN Prc_Surrend.
       IF RETURN-VALUE <> "" THEN DO:
          UNDO, RETURN RETURN-VALUE.
       END.
       /***********/
       IF ULPTRANS.trn_typ = "T" OR (ULPTRANS.trn_typ = "D" AND POLCOM.STATUS_CODE = "L") THEN DO:
           FIND B-POLCOM WHERE RECID(B-POLCOM) = RECID(POLCOM) EXCLUSIVE NO-WAIT NO-ERROR.
           IF NOT AVAILABLE B-POLCOM THEN DO:
              UNDO UPDT-TRANS, RETRY.
           END.
           ASSIGN LC_CAUSE = (IF NUM-ENTRIES(ULPTRANS.Surr_out_Acc) > 7 THEN ENTRY(8,ULPTRANS.Surr_out_Acc) ELSE "").
           ASSIGN B-POLCOM.STATUS_CODE  = "C"
                  B-POLCOM.STATUS_DATE  = TODAY
                  B-POLCOM.USER_NO      = ULPTRANS.User_No
                  B-POLCOM.CancelReason = LC_Cause.
       END.
    END.

    ASSIGN li_work = lookup(LC_REF,B-ulptrans.trn_HDR," ")
           ENTRY(LI_WORK,B-ulptrans.trn_SHDR) = "3".
    IF B-ulptrans.trn_SHDR = SUBSTR(FILL(",3",NUM-ENTRIES(B-ulptrans.trn_HDR," ")),2) THEN 
       ASSIGN B-ulptrans.trn_rectyp = "3".
END.

return "".

PROCEDURE Prc_Surrend:
    DEF VAR LI_CC AS INT NO-UNDO.
    ASSIGN LC_unp = "".
    /**********
    LD_TOTAL = 0.
    FOR EACH ORDDET WHERE ORDDET.Fiscal_Year  = PC_FISCAL
                       AND ORDDET.Station_No  = PC_STATION
                       AND ORDDET.Order_No    = PI_ORDER NO-LOCK
         BREAK BY ORDDET.Acc_CurCode:
         IF FIRST-OF(ORDDET.Acc_CurCode) THEN DO:
            LD_AMT = 0.
         END.
         LD_AMT = LD_AMT + ORDDET.OrdDet_Amount.
         IF LAST-OF(ORDDET.Acc_CurCode) THEN DO:
            IF ORDDET.Acc_CurCode = POLCOM.CUR_CODE THEN ASSIGN LD_TOTAL = LD_TOTAL + LD_AMT.
            ELSE DO:
               RUN lib\Getcycvrat.p(ORDDET.Acc_CurCode,POLCOM.CUR_CODE,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
               LD_TOTAL = LD_TOTAL + ROUND(LD_AMT * Ld_Currate ,Li_adec).
            END.
         END.
    END.
    IF LD_TOTAL <> 0 THEN DO:
        FOR EACH ALPINSCVR WHERE alpinscvr.pol_SerNo   = POLCOM.pol_SerNo:
            IF LOOKUP(ALPINSCVR.COVER,"DTHGC,L-INV") > 0 THEN NEXT.
            alpinscvr.SI_AMT = MAX(0,alpinscvr.SI_AMT - LD_TOTAL).
        END.
        FOR EACH POLATM WHERE POLATM.pol_SerNo   = POLCOM.pol_SerNo:
            IF LOOKUP(POLATM.COVER,"DTHGC,L-INV") > 0 THEN NEXT.
            POLATM.SI_AMT = MAX(0,POLATM.SI_AMT - LD_TOTAL).
        END.
    END.
    *********************/ 
    ASSIGN LC_FS = ""
           LC_OUT = ""
           LC_IN = "".
    FOR EACH Placeorder:
        DELETE Placeorder.
    END.
    FOR EACH T-ORDTRN:
        DELETE T-ORDTRN.
    END.
    FOR EACH ORDTRN WHERE ORDTRN.Fiscal_Year = PC_FISCAL
                      AND ORDTRN.Station_No  = PC_STATION
                      AND ORDTRN.Order_No    = PI_ORDER
                      AND ORDTRN.ACC_KEY     = vcAccount NO-LOCK,
        EACH FUNDS WHERE FUNDS.FUNDCODE = ORDTRN.FUNDCODE NO-LOCK:
        IF ENTRY(1,ULPTRANS.Surr_out_Acc) = "1"  AND FUNDS.FundType = "3"  THEN do:
            IF NOT (NUM-ENTRIES(ORDTRN.OrdTrn_Type,"-") > 1 AND ENTRY(2,ORDTRN.OrdTrn_Type,"-") = "9") THEN
            NEXT.
        END.
        IF ENTRY(1,ULPTRANS.Surr_out_Acc) <> "1" AND FUNDS.FundType <> "3" THEN NEXT.
        CREATE T-ORDTRN.
        BUFFER-COPY ORDTRN TO T-ORDTRN.
    END.
    DO LI_WORK = 1 TO NUM-ENTRIES(ULPTRANS.Fund_out):
       ASSIGN LC_WORK = ENTRY(LI_WORK,ULPTRANS.Fund_out)
              LC_FUND = ENTRY(1,LC_WORK,"=") 
              LC_WORK = ENTRY(2,LC_WORK,"=")
              LD_WORK = DEC(ENTRY(2,LC_WORK,":"))
              .
       FIND FUNDS WHERE FUNDS.FUNDCODE = LC_FUND NO-LOCK NO-ERROR.
       IF AVAILABLE FUNDS AND FUNDS.FundType = "3" THEN DO:
           ASSIGN LD_AMT = LD_WORK.
           CREATE T-ORDTRN.
           ASSIGN T-ORDTRN.Fiscal_Year  = PC_FISCAL
                  T-ORDTRN.Station_No   = PC_STATION
                  T-ORDTRN.Order_No     = PI_ORDER
                  T-ORDTRN.Order_Seq    = - LI_WORK
                  T-ORDTRN.PIN          = ULPTRANS.PIN
                  T-ORDTRN.ACC_KEY      = vcAccount
                  T-ORDTRN.Acc_CurCode  = FUNDS.CUR_CODE
                  T-ORDTRN.FUNDCODE     = FUNDS.FUNDCODE
                  T-ORDTRN.OrdTrn_Value = LD_AMT
                  .
           RELEASE T-ORDTRN.
       END.
    END.
    CASE ENTRY(1,ULPTRANS.Surr_out_Acc):
       WHEN "1" THEN LC_CUR = "".
       WHEN "2" THEN LC_CUR = POLCOM.CUR_CODE.
       OTHERWISE LC_CUR = ENTRY(2,ULPTRANS.Surr_out_Acc).
    END.
    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT vcProduct, OUTPUT LI_FLEETNO).

    IF ENTRY(1,ULPTRANS.Surr_out_Acc) = "1" THEN DO:
        RUN insur\funds\surrenderamend.p(polcom.pol_serno, OUTPUT ld_cost, OUTPUT ld_costlc, OUTPUT li_seq).
        ASSIGN b-ulptrans.serialno = li_seq
               b-ulptrans.trn_cost = ld_cost.
        LC_CCUR = "".
        FOR EACH T-ORDTRN NO-LOCK
            BREAK BY T-ORDTRN.Acc_CurCode:
            IF T-ORDTRN.Acc_CurCode = POLCOM.CUR_CODE THEN DO:
               ASSIGN LC_CCUR = T-ORDTRN.Acc_CurCode.
               LEAVE.
            END.
            IF LAST-OF(T-ORDTRN.Acc_CurCode) THEN ASSIGN LC_CCUR = T-ORDTRN.Acc_CurCode.
        END.
        IF LC_CCUR = POLCOM.CUR_CODE THEN ld_ucost = ld_cost.
        ELSE DO:
            IF LC_ccur = "01" THEN ld_ucost = ld_costlc.
            ELSE DO:
                RUN lib\Getcycvrat.p(POLCOM.CUR_CODE,lc_CCUR,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
                LD_ucost = ROUND(LD_cost * Ld_Currate ,Li_adec).
            END.
        END.
        ASSIGN LD_ucostlc = ld_costlc.
        FOR EACH T-ORDTRN NO-LOCK,
            EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE NO-LOCK
            break by t-ORDTRN.OrdTrn_Fiscal 
                  by t-ORDTRN.OrdTrn_Station
                  by t-ORDTRN.OrdTrn_No :
            if first-of (t-ORDTRN.OrdTrn_No) then do:
               assign ld_amt = 0
                      ld_tax = 0
                      LD_WORK = 0
                      ld_worklc = 0.
            end.
            IF FUNDS.FundType = "3" THEN DO:
               ASSIGN LD_tax = ABS(T-ORDTRN.OrdTrn_Value).
            END.
            ELSE DO:
                ASSIGN LD_AMT = ABS(T-ORDTRN.OrdTrn_Value).
                LI_CC = INT(DQ-LOOKUP(FUNDS.FUNDCODE,ENTRY(3,ULPTRANS.Surr_out_Acc),"0","=;")) NO-ERROR. 
                IF T-ORDTRN.Acc_CurCode = LC_CCUR THEN
                   ASSIGN LD_WORK    = LD_UCOST
                          ld_worklc  = ld_ucostlc
                          LD_UCOST   = 0
                          LD_UCOSTlc = 0.
            END.
            if LAST-OF (t-ORDTRN.OrdTrn_No) then do:
                RUN Surr_UNPAID(T-ORDTRN.FUNDCODE,T-ORDTRN.Acc_CurCode,LD_AMT,LI_CC,LD_AMT,LD_WORK,ld_worklc,LD_tax).
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            END.
        END.
    END.
    ELSE DO:
        FOR EACH T-ORDTRN WHERE /*ORDTRN.Fiscal_Year = PC_FISCAL
                            AND ORDTRN.Station_No  = PC_STATION
                            AND ORDTRN.Order_No    = PI_ORDER
                            AND ORDTRN.ACC_KEY     = vcAccount */
                           NO-LOCK,
            EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE
                         AND FUNDS.FundType       = "3" NO-LOCK
            BREAK BY T-ORDTRN.Acc_CurCode:
            IF FIRST-OF(T-ORDTRN.Acc_CurCode) THEN ASSIGN LD_AMT = 0
                                                          LD_TAX = 0.
            IF LC_IN = "" AND T-ORDTRN.Acc_CurCode = LC_CUR THEN LC_IN = FUNDS.Fundcode + "=100".
            ASSIGN LD_AMT = LD_AMT + T-ORDTRN.OrdTrn_Value.

            IF NUM-ENTRIES(T-ORDTRN.OrdTrn_Type,"-") > 1 AND ENTRY(2,T-ORDTRN.OrdTrn_Type,"-") = "9" THEN
               ASSIGN LD_TAX = LD_TAX + abs(T-ORDTRN.OrdTrn_Value).

            IF LAST-OF(T-ORDTRN.Acc_CurCode) AND LD_AMT <> 0 THEN DO:
               IF T-ORDTRN.Acc_CurCode <> LC_CUR THEN DO:
                   Create Placeorder.
                   Assign Placeorder.PLORD_DATE         = TODAY
                          Placeorder.PLORD_ACCKEY       = vcAccount
                          Placeorder.PLORD_ACCCUR       = T-ORDTRN.Acc_CurCode
                          Placeorder.PLORD_PIN          = ULPTRANS.PIN
                          Placeorder.PLORD_PRODUCT      = vcProduct
                          Placeorder.PLORD_PRODSTR      = LI_FLEETNO
                          Placeorder.PLORD_TRNSTYP      = "T"
                          Placeorder.PLORD_DETTRNSACT   = "S"
                          Placeorder.PLORD_LIBELE       = "Transfer A/c" 
                          Placeorder.PLORD_OPDATE       = TODAY
                          Placeorder.PLORD_OPDATEFIX    = "Y"
                          Placeorder.PLORD_AMOUNT       = LD_AMT
                          Placeorder.PLORD_AMTCUR       = T-ORDTRN.Acc_CurCode
                          Placeorder.PLORD_UNITS        = 0
                          Placeorder.PLORD_FEESADJ      = 0
                          Placeorder.PLORD_FUNDS        = "#IA#"
                          Placeorder.PLORD_FUNDPCT      = "100|"
                          PLACEORDER.PLORD_FISCAL       = lc_fs
                          .
                   lc_fs = "SAME".
                   ASSIGN LC_OUT = LC_out + "," + FUNDS.Fundcode + "=" +
                                                         STRING(0) + ":" +
                                                         STRING(0) + ":" +
                                                         STRING(LD_AMT) + ":" + 
                                                         STRING(LD_TAX).

                   Create Placeorder.
                   Assign Placeorder.PLORD_DATE         = TODAY
                          Placeorder.PLORD_ACCKEY       = vcAccount
                          Placeorder.PLORD_ACCCUR       = LC_CUR
                          Placeorder.PLORD_PIN          = ULPTRANS.PIN
                          Placeorder.PLORD_PRODUCT      = vcProduct
                          Placeorder.PLORD_PRODSTR      = LI_FLEETNO
                          Placeorder.PLORD_TRNSTYP      = "T"
                          Placeorder.PLORD_DETTRNSACT   = "P"
                          Placeorder.PLORD_LIBELE       = "Transfer A/c" 
                          Placeorder.PLORD_OPDATE       = TODAY
                          Placeorder.PLORD_OPDATEFIX    = "Y"
                          Placeorder.PLORD_AMOUNT       = LD_AMT
                          Placeorder.PLORD_AMTCUR       = T-ORDTRN.Acc_CurCode
                          Placeorder.PLORD_UNITS        = 0
                          Placeorder.PLORD_FEESADJ      = 0
                          Placeorder.PLORD_FUNDS        = "#IA#"
                          Placeorder.PLORD_FUNDPCT      = "100|"
                          PLACEORDER.PLORD_FISCAL       = lc_fs
                          .
               END.
               ELSE DO:
                   ASSIGN LC_OUT1 = FUNDS.Fundcode + "=" + STRING(0) + ":" +
                                                           STRING(0) + ":" +
                                                           STRING(LD_AMT) + ":" + 
                                                           STRING(LD_TAX).
                   IF T-ORDTRN.Order_Seq > 0  THEN DO:
                      RUN INSUR\FUNDS\SETFUNDHOLD.P ("A",T-ORDTRN.PIN, T-ORDTRN.ACC_KEY,T-ORDTRN.FUNDCODE,T-ORDTRN.Acc_CurCode,TODAY,LD_AMT).
                      IF RETURN-VALUE <> "" THEN RETURN "HOLD: " + RETURN-VALUE.
                   END.
               END.
            END.
        END.
    END.
    FIND FIRST Placeorder NO-LOCK NO-ERROR.
    IF NOT AVAILABLE Placeorder AND ENTRY(1,ULPTRANS.Surr_out_Acc) <> "1" THEN DO:
        RUN insur\funds\surrenderamend.p(polcom.pol_serno, OUTPUT ld_cost, OUTPUT ld_costlc, OUTPUT li_seq).
        ASSIGN b-ulptrans.serialno = li_seq
               b-ulptrans.trn_cost = ld_cost.
        IF LC_CUR = POLCOM.CUR_CODE THEN ld_ucost = ld_cost.
        ELSE DO:
            IF LC_ccur = "01" THEN ld_ucost = ld_costlc.
            ELSE DO:
                RUN lib\Getcycvrat.p(POLCOM.CUR_CODE,lc_CUR,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
                LD_ucost = ROUND(LD_cost * Ld_Currate ,Li_adec).
            END.
        END.
        ASSIGN LD_ucostlc = ld_costlc.
        LC_FS = "".
        FOR EACH T-ORDTRN WHERE /*ORDTRN.Fiscal_Year = PC_FISCAL
                          AND ORDTRN.Station_No  = PC_STATION
                          AND ORDTRN.Order_No    = PI_ORDER
                          AND ORDTRN.ACC_KEY     = vcAccount
                          AND */ T-ORDTRN.Acc_CurCode = LC_CUR NO-LOCK,
            EACH FUNDS WHERE FUNDS.FUNDCODE = T-ORDTRN.FUNDCODE
                         AND FUNDS.FundType       = "3" NO-LOCK
            BREAK BY T-ORDTRN.Acc_CurCode:
            IF FIRST-OF(T-ORDTRN.Acc_CurCode) THEN ASSIGN LD_AMT = 0
                                                          LD_TAX = 0.
            ASSIGN LD_AMT = LD_AMT + T-ORDTRN.OrdTrn_Value.
            
            IF NUM-ENTRIES(T-ORDTRN.OrdTrn_Type,"-") > 1 AND ENTRY(2,T-ORDTRN.OrdTrn_Type,"-") = "9" THEN
               ASSIGN LD_TAX = LD_TAX + abs(T-ORDTRN.OrdTrn_Value).

            IF LAST-OF(T-ORDTRN.Acc_CurCode) AND LD_AMT <> 0 THEN DO:
                CASE ENTRY(1,ULPTRANS.Surr_out_Acc):
                    WHEN "2" THEN LI_CC = POLCOM.CC_SEQ.
                    OTHERWISE     LI_CC = INT(ENTRY(3,ULPTRANS.Surr_out_Acc)) NO-ERROR.
                END.
                RUN Surr_UNPAID(T-ORDTRN.FUNDCODE,T-ORDTRN.Acc_CurCode,LD_AMT,LI_CC,0,LD_UCOST,ld_ucostlc,LD_TAX).
                IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
            END.
        END.
    END.
    FIND FIRST Placeorder NO-LOCK NO-ERROR.
    IF AVAILABLE Placeorder THEN DO:
       run insur\funds\placeorder.p.
       IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
       IF LC_OUT <> "" THEN DO:
           CREATE A-ULPTRANS.
           BUFFER-COPY ULPTRANS TO A-ULPTRANS 
                      ASSIGN A-ULPTRANS.TRN_TYPE     = "F"
                             A-ULPTRANS.Trn_Fiscal   = GC_FISCAL
                             A-ULPTRANS.Trn_refer    = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
                             A-ULPTRANS.Trn_date     = TODAY
                             A-ULPTRANS.trn_Time     = STRING(TIME,"HH:MM:SS")
                             A-ULPTRANS.trn_rectyp   = "1"
                             A-ULPTRANS.AgencyNo     = INT(GC_AGENCY)
                             A-ULPTRANS.trn_status   = "W"
                             A-ULPTRANS.User_No      = GI_USERNO
                             A-ULPTRANS.Fund_out     = SUBSTR(LC_OUT,2) + (IF LC_OUT1 <> "" THEN "," + LC_OUT1 ELSE "")
                             A-ULPTRANS.Fund_IN      = LC_IN
                             A-ULPTRANS.Fee_OutDisc  = 0.

           GET-TRSREF:
           REPEAT:
              FIND LAST R-ULPTRANS WHERE R-ULPTRANS.TRN_TYPE   = A-ULPTRANS.TRN_TYPE
                                     AND R-ULPTRANS.Trn_Fiscal = A-ULPTRANS.Trn_Fiscal
                                   NO-LOCK NO-ERROR.
              LI_REFER = R-ULPTRANS.Trn_refer + 1.
              ASSIGN A-ULPTRANS.Trn_refer = LI_REFER NO-ERROR.
              IF NOT ERROR-STATUS:ERROR AND LI_REFER > 0 THEN LEAVE GET-TRSREF.
           END.
           A-ULPTRANS.TRN_HDR = REPLACE(A-ULPTRANS.TRN_HDR,"#O","#L").
           IF A-ULPTRANS.TRN_SHDR = "" AND A-ULPTRANS.TRN_HDR <> "" THEN A-ULPTRANS.TRN_SHDR = "3".
           ELSE DO:
               DO LI_WORK = 1 TO NUM-ENTRIES(A-ULPTRANS.TRN_SHDR):
                  ENTRY(LI_WORK,A-ULPTRANS.TRN_SHDR) = "3".
               END.
           END.
           LC_WORK = "".
           FOR EACH Placeorder
               BREAK BY PLORD_FISCAL
                     BY PLORD_STATION
                     BY PLORD_ORDNO:
               IF FIRST-OF(PLORD_FISCAL) OR 
                  FIRST-OF(PLORD_STATION) OR
                  FIRST-OF(PLORD_ORDNO) THEN DO:
                  ASSIGN LC_WORK = LC_WORK + " #O" +  PLORD_FISCAL + "-" + PLORD_STATION + "-" + STRING(PLORD_ORDNO).
               end.
           END.
           ASSIGN A-ULPTRANS.TRN_HDR = A-ULPTRANS.TRN_HDR + LC_WORK.
           ASSIGN LC_WORK = SUBSTR(LC_WORK,2).
           IF LC_WORK <> "" THEN 
              A-ULPTRANS.TRN_SHDR = A-ULPTRANS.TRN_SHDR + FILL(",",NUM-ENTRIES(LC_WORK," ")).
       END.
       ELSE DO:
           LC_WORK = "".
           FOR EACH Placeorder
               BREAK BY PLORD_FISCAL
                     BY PLORD_STATION
                     BY PLORD_ORDNO:
               IF FIRST-OF(PLORD_FISCAL) OR 
                  FIRST-OF(PLORD_STATION) OR
                  FIRST-OF(PLORD_ORDNO) THEN DO:
                  ASSIGN LC_WORK = LC_WORK + " #T" +  PLORD_FISCAL + "-" + PLORD_STATION + "-" + STRING(PLORD_ORDNO).
               end.
           END.
           ASSIGN B-ULPTRANS.TRN_HDR = B-ULPTRANS.TRN_HDR + LC_WORK.
           ASSIGN LC_WORK = SUBSTR(LC_WORK,2).
           IF LC_WORK <> "" THEN 
              B-ULPTRANS.TRN_SHDR = B-ULPTRANS.TRN_SHDR + FILL(",3",NUM-ENTRIES(LC_WORK," ")).
       END.
    END.
    IF LC_unp <> "" THEN DO:
        RUN creat_Claims(LC_unp).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.
RETURN "".
END PROCEDURE.

PROCEDURE Prc_SurrForex:
    DEF BUFFER B-FUNDS FOR FUNDS.
    DEF VAR LI_CC AS INT NO-UNDO.
    ASSIGN LC_unp = "".
    FOR EACH Placeorder:
        DELETE Placeorder.
    END.
    CASE ENTRY(1,ULPTRANS.Surr_out_Acc):
        WHEN "1" THEN LC_CUR = "".
        WHEN "2" THEN LC_CUR = POLCOM.CUR_CODE.
        OTHERWISE LC_CUR = ENTRY(2,ULPTRANS.Surr_out_Acc).
    END.
    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT vcProduct, OUTPUT LI_FLEETNO).
    RUN insur\funds\surrenderamend.p(polcom.pol_serno, OUTPUT ld_cost, OUTPUT ld_costlc, OUTPUT li_seq).
    ASSIGN b-ulptrans.serialno = li_seq
           b-ulptrans.trn_cost = ld_cost.
    IF LC_CUR = POLCOM.CUR_CODE THEN ld_ucost = ld_cost.
    ELSE DO:
        IF LC_ccur = "01" THEN ld_ucost = ld_costlc.
        ELSE DO:
           RUN lib\Getcycvrat.p(POLCOM.CUR_CODE,lc_CUR,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
           LD_ucost = ROUND(LD_cost * Ld_Currate ,Li_adec).
        END.
    END.
    ASSIGN LD_ucostlc = ld_costlc.

    LC_FS = "".
    FOR EACH ORDTRN WHERE ORDTRN.Fiscal_Year = PC_FISCAL
                      AND ORDTRN.Station_No  = PC_STATION
                      AND ORDTRN.Order_No    = PI_ORDER
                      AND ORDTRN.ACC_KEY     = vcAccount
                      AND ORDTRN.Acc_CurCode = LC_CUR   NO-LOCK,
        EACH FUNDS  WHERE FUNDS.FUNDCODE = ORDTRN.FUNDCODE
                      AND FUNDS.FundType       = "3" NO-LOCK,
        EACH ORDDET WHERE ORDDET.Fiscal_Year   = ORDTRN.Fiscal_Year
                      AND ORDDET.Station_No    = ORDTRN.Station_No 
                      AND ORDDET.Order_No      = ORDTRN.Order_No
                      AND ORDDET.Order_Seq     = ORDTRN.Order_Seq NO-LOCK

        BREAK BY ORDTRN.Acc_CurCode:
        IF FIRST-OF(ORDTRN.Acc_CurCode) THEN ASSIGN LD_AMT = 0
                                                    LD_TAX = 0.

        ASSIGN LD_AMT = LD_AMT + ORDTRN.OrdTrn_Value.
        ld_work = 0.
        do li_work = 1 to num-entries(ULPTRANS.Fund_out):
           LC_WORK = entry(li_work,ULPTRANS.Fund_out).
           IF entry(1,lc_work,"=") = FUNDS.FUNDCODE THEN NEXT.
           find b-funds where b-funds.fundcode = entry(1,lc_work,"=") no-lock no-error.
           if available b-funds and b-funds.cur_code = ORDDET.ORG_CurCode and b-funds.cur_code <> lc_cur then do:
              ASSIGN lc_work = entry(2,lc_work,"=")
                     ld_work = ld_work + dec(DEC(ENTRY(4,LC_WORK,":"))).
           end.
        end.
        IF ld_work <> 0 THEN
           ld_tax = ld_tax + round(ld_work * ( ORDDET.ORDDET_Amount / ORDDET.ORDORG_Amount),2).
        IF LAST-OF(ORDTRN.Acc_CurCode) AND LD_AMT <> 0 THEN DO:
            ASSIGN LC_WORK = DQ-LOOKUP(FUNDS.FUNDCODE,ULPTRANS.Fund_out,"0:0:0:0","=,") 
                   LD_WORK = DEC(ENTRY(3,LC_WORK,":"))
                   LD_AMT = LD_AMT + LD_WORK
                   LD_WORK = DEC(ENTRY(4,LC_WORK,":"))
                   LD_TAX = LD_TAX + LD_WORK.

            CASE ENTRY(1,ULPTRANS.Surr_out_Acc):
                WHEN "1" THEN LI_CC = INT(DQ-LOOKUP(FUNDS.FUNDCODE,ENTRY(3,ULPTRANS.Surr_out_Acc),"0","=;")).
                WHEN "2" THEN LI_CC = POLCOM.CC_SEQ.
                OTHERWISE     LI_CC = INT(ENTRY(3,ULPTRANS.Surr_out_Acc)).
            END.
            RUN Surr_UNPAID(ORDTRN.FUNDCODE,ORDTRN.Acc_CurCode,LD_AMT,LI_CC,LD_AMT - LD_WORK, ld_ucost,ld_ucostlc,LD_TAX).
            IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
        END.
    END.

    FIND FIRST Placeorder NO-LOCK NO-ERROR.
    IF AVAILABLE Placeorder THEN DO:
       run insur\funds\placeorder.p.
       IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
       LC_WORK = "".
       FOR EACH Placeorder
           BREAK BY PLORD_FISCAL
                 BY PLORD_STATION
                 BY PLORD_ORDNO:
           IF FIRST-OF(PLORD_FISCAL) OR 
              FIRST-OF(PLORD_STATION) OR
              FIRST-OF(PLORD_ORDNO) THEN DO:
              ASSIGN LC_WORK = LC_WORK + " #T" +  PLORD_FISCAL + "-" + PLORD_STATION + "-" + STRING(PLORD_ORDNO).
           end.
       END.
       ASSIGN B-ULPTRANS.TRN_HDR = B-ULPTRANS.TRN_HDR + LC_WORK.
       ASSIGN LC_WORK = SUBSTR(LC_WORK,2).
       IF LC_WORK <> "" THEN 
          B-ULPTRANS.TRN_SHDR = B-ULPTRANS.TRN_SHDR + FILL(",3",NUM-ENTRIES(LC_WORK," ")).
    END.
    IF LC_unp <> "" THEN DO:
        RUN creat_Claims(LC_unp).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.
RETURN "".
END PROCEDURE.

PROCEDURE Surr_Unpaid:
DEF INPUT PARAMETER PC_FUNDCODE AS CHAR         NO-UNDO.
DEF INPUT PARAMETER PC_CUR      AS CHAR         NO-UNDO.
DEF INPUT PARAMETER PD_AMT      AS DEC          NO-UNDO.
DEF INPUT PARAMETER PI_CC       AS INT          NO-UNDO.
DEF INPUT PARAMETER PD_HOLD     AS DEC          NO-UNDO.
DEF INPUT PARAMETER PD_cost     AS DEC          NO-UNDO.
DEF INPUT PARAMETER PD_costlc   AS DEC          NO-UNDO.
DEF INPUT PARAMETER PD_TAX      AS DEC          NO-UNDO.

DEF BUFFER  B-UNPAID        FOR UNPAID.
DEF VAR     LI_SerNo        AS INT      NO-UNDO.
DEF VAR     LD_RoundUp      AS DEC      NO-UNDO. 
DEF VAR     LI_LCDec        AS INT      NO-UNDO.
DEF VAR     LC_Collector    AS CHAR     NO-UNDO.
DEF VAR     LC_Status       AS CHAR     NO-UNDO.
DEF VAR     dAmt            AS DEC      NO-UNDO.
DEF VAR     ld_fees         AS DEC      NO-UNDO.
DEF VAR     LD_COM          AS DEC      NO-UNDO.
DEF VAR     LD_Plty         AS DEC      NO-UNDO.
DEF VAR     LC_Fees         AS CHAR     NO-UNDO.
DEF VAR     LC_Plty         AS CHAR     NO-UNDO.
DEF VAR     LD_Drg          AS DEC      NO-UNDO.
DEF VAR     LD_PDAMTLC      AS DEC      NO-UNDO.
DEF VAR     LD_PDTAXLC      AS DEC      NO-UNDO.
DEF VAR     LD_COSTLC       AS DEC      NO-UNDO.
DO TRANSACTION 
    ON ERROR  undo , RETURN "ERROR"
    ON ENDKEY undo , RETURN "ERROR"
    ON STOP   undo , RETURN "ERROR"
    ON QUIT   undo , RETURN "ERROR":
   ASSIGN dAmt    = PD_AMT
          ld_fees = 0
          LD_COM  = 0
          LD_Plty = 0.
   
/*   IF POLCOM.STATUS_CODE <> "C" THEN DO:*/

      RUN INSUR\PROD\ALPGETSTR.P (vcProduct,LI_FLEETNO,"SurrenderFees","",output LC_Fees).
      RUN INSUR\PROD\ALPGETSTR.P (vcProduct,LI_FLEETNO,"SurrenderPenality","",output LC_Plty).
      LC_WORK = vcProduct + "/" + TRIM(STRING(POLCOM.POL_SERNO)) + (IF SMAALP.PolDeroga <> "" THEN "/" + SMAALP.PolDeroga ELSE "").
      RUN INSUR\PROD\ALPGETSTR.P (LC_WORK,LI_FLEETNO,"DscSurrenderFees","",output LD_Drg).

      RUN insur\ComputeDrgFees.p (dAmt, LD_Drg, LC_Fees, 2, OUTPUT LD_Fees, OUTPUT LD_COM).
      IF LL_SURR THEN DO:
         RUN insur\ComputeRate.p (smaalp.pol_year, dAmt, LC_Plty, 2, OUTPUT LD_Plty).
      END.
/*   END.*/
   assign dAmt = dAmt - LD_Fees - LD_Plty - PD_cost.
   IF ld_Fees <> 0 THEN DO:
       Create Placeorder.
       Assign Placeorder.PLORD_DATE         = TODAY
              Placeorder.PLORD_ACCKEY       = vcAccount
              Placeorder.PLORD_ACCCUR       = PC_CUR
              Placeorder.PLORD_PIN          = ULPTRANS.PIN
              Placeorder.PLORD_PRODUCT      = vcProduct
              Placeorder.PLORD_PRODSTR      = LI_FLEETNO
              Placeorder.PLORD_ALT_ACCKEY   = "#FA_Wfee#"
              Placeorder.PLORD_TRNSTYP      = "T"
              Placeorder.PLORD_DETTRNSACT   = "S"
              Placeorder.PLORD_LIBELE       = "Surrender Fees on A/c" 
              Placeorder.PLORD_OPDATE       = TODAY
              Placeorder.PLORD_OPDATEFIX    = "Y"
              Placeorder.PLORD_AMOUNT       = abs(ld_Fees)
              Placeorder.PLORD_AMTCUR       = PC_CUR
              Placeorder.PLORD_UNITS        = 0
              Placeorder.PLORD_FEESADJ      = LD_COM
              Placeorder.PLORD_FUNDS        = "#IA#"
              Placeorder.PLORD_FUNDPCT      = "100|"
              PLACEORDER.PLORD_FISCAL       = lc_fs
              .
       lc_fs = "SAME".
   END.
   IF LD_Plty <> 0 THEN DO:
       Create Placeorder.
       Assign Placeorder.PLORD_DATE         = TODAY
              Placeorder.PLORD_ACCKEY       = vcAccount
              Placeorder.PLORD_ACCCUR       = PC_CUR
              Placeorder.PLORD_PIN          = ULPTRANS.PIN
              Placeorder.PLORD_PRODUCT      = vcProduct
              Placeorder.PLORD_PRODSTR      = LI_FLEETNO
              Placeorder.PLORD_ALT_ACCKEY   = "#FA_Wplty#"
              Placeorder.PLORD_TRNSTYP      = "T"
              Placeorder.PLORD_DETTRNSACT   = "S"
              Placeorder.PLORD_LIBELE       = "Surrender Penality on A/c" 
              Placeorder.PLORD_OPDATE       = TODAY
              Placeorder.PLORD_OPDATEFIX    = "Y"
              Placeorder.PLORD_AMOUNT       = abs(LD_Plty)
              Placeorder.PLORD_AMTCUR       = PC_CUR
              Placeorder.PLORD_UNITS        = 0
              Placeorder.PLORD_FEESADJ      = 0
              Placeorder.PLORD_FUNDS        = "#IA#"
              Placeorder.PLORD_FUNDPCT      = "100|"
              PLACEORDER.PLORD_FISCAL       = lc_fs
              .
       lc_fs = "SAME".
   END.
   IF PD_Cost <> 0 THEN DO:
       Create Placeorder.
       Assign Placeorder.PLORD_DATE         = TODAY
              Placeorder.PLORD_ACCKEY       = vcAccount
              Placeorder.PLORD_ACCCUR       = PC_CUR
              Placeorder.PLORD_PIN          = ULPTRANS.PIN
              Placeorder.PLORD_PRODUCT      = vcProduct
              Placeorder.PLORD_PRODSTR      = LI_FLEETNO
              Placeorder.PLORD_ALT_ACCKEY   = "#FA_SETL#"
              Placeorder.PLORD_TRNSTYP      = "T"
              Placeorder.PLORD_DETTRNSACT   = "S"
              Placeorder.PLORD_LIBELE       = "Surrender Cost on A/c" 
              Placeorder.PLORD_OPDATE       = TODAY
              Placeorder.PLORD_OPDATEFIX    = "Y"
              Placeorder.PLORD_AMOUNT       = abs(PD_Cost)
              Placeorder.PLORD_AMTCUR       = PC_CUR
              Placeorder.PLORD_UNITS        = 0
              Placeorder.PLORD_FEESADJ      = 0
              Placeorder.PLORD_FUNDS        = "#IA#"
              Placeorder.PLORD_FUNDPCT      = "100|"
              PLACEORDER.PLORD_FISCAL       = lc_fs
              .
       lc_fs = "SAME".
   END.
   /******************/
   IF LOOKUP(GC_CoDir, "Nisr") > 0 THEN
       ASSIGN LD_RoundUp = 0 
              LI_LCDec   = 3.
   ELSE
       ASSIGN LD_RoundUp = 0.49
              LI_LCDec   = 0.
   IF PI_CC = 0 THEN PI_CC = POLCOM.CC_Seq.
   /***** Created UNPAID Record **********************************************/
   ASSIGN LC_Collector = (IF POLCOM.Col_Code = ""
                             THEN "%" + POLCOM.Agt_Code
                             ELSE POLCOM.Col_Code).
   LC_paymod = ENTRY(7,ULPTRANS.Surr_out_Acc).
   CASE LC_paymod:
        WHEN "A" THEN DO:                /* in Account  */
             ASSIGN LC_Status = "P"          /* Paid     */.
        END.
        WHEN "K" THEN DO:                /* Credit Card */

             FIND CRCARDS WHERE CRCARDS.PIN    = POLCOM.ACC_PIN
                            AND CRCARDS.CC_Seq = PI_CC NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CRCARDS THEN DO:
                UNDO, RETURN "C/CARD-MISSING".
             END.
             ASSIGN LC_Status = "W"          /* Waiting  */
                    LC_Collector = "_" + CRCARDS.CC_ID.
        END.
        WHEN "B" THEN DO:                /* Bank Order  */
             FIND BANKS WHERE BANKS.PIN = POLCOM.Acc_PIN NO-LOCK NO-ERROR.
             IF NOT AVAILABLE BANKS THEN DO:
                UNDO, RETURN "BANK-ORDER-BDL".
             END.
             ASSIGN LC_Status = "W"          /* Unpaid   */
                    LC_Collector = "$" + STRING(BANKS.BankNo,"999") +
                                         STRING(POLCOM.Acc_PIN_Seq,"999").
        END.
        OTHERWISE DO:
             ASSIGN LC_Status = "U"          /* Unpaid   */.
        END.
   END CASE. 

   CREATE UNPAID.
   ASSIGN UNPAID.ReferCode     = "SRV#"
          UNPAID.SerialNo      = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
          UNPAID.Product       = POLCOM.Product
          UNPAID.Policy_No     = POLCOM.Policy_No
          UNPAID.ReferNo       = POLCOM.Pol_SerNo
          UNPAID.PIN           = POLCOM.Acc_PIN 
          UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
          UNPAID.Agt_Code      = POLCOM.Agt_Code
          UNPAID.DueDate       = TODAY
          UNPAID.CollectorCode = LC_Collector
          UNPAID.Col_Code      = POLCOM.Col_Code
          UNPAID.Cur_Code      = PC_CUR
          UNPAID.TotalFC       = - dAmt /*PD_AMT*/
          UNPAID.Prm_Status    = LC_Status.
   
   GET-SERNO:
   REPEAT:
      FIND LAST B-UNPAID WHERE B-UNPAID.ReferCode = "SRV#" 
                           AND B-UNPAID.SerialNo > 0  NO-LOCK NO-ERROR.
      LI_SerNo = (IF AVAILABLE B-UNPAID THEN B-UNPAID.SerialNo ELSE 0) + 1.
      ASSIGN UNPAID.SerialNo = LI_SerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND LI_SerNo > 0 THEN LEAVE GET-SERNO.
   END.
   IF UNPAID.Cur_Code <> "01" THEN DO:
       RUN lib\GetCYRat.p (TODAY, UNPAID.Cur_Code, OUTPUT LD_CurRate).
       IF RETURN-VALUE <> "" THEN UNDO, RETURN "C/Y RATE NOT FOUND".
       UNPAID.TotalLC = ROUND((UNPAID.TotalFC * LD_CurRate) + LD_RoundUp, LI_LCDec).
       LD_PDAMTLC = ROUND((PD_AMT  * LD_CurRate) + LD_RoundUp, LI_LCDec).
       LD_PDTAXLC = ROUND((PD_TAX  * LD_CurRate) + LD_RoundUp, LI_LCDec).
   END.
   ELSE ASSIGN UNPAID.TotalLC = UNPAID.TotalFC
               LD_PDAMTLC     = PD_AMT
               LD_PDTAXLC     = PD_TAX.
   ASSIGN LD_COSTLC  = PD_COSTLC.

   CASE UNPAID.Prm_Status:
        WHEN "P" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = UNPAID.TotalFC
                    UNPAID.PaidLC      = UNPAID.TotalLC
                    UNPAID.UnclearedFC = 0 
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = "P".
         END.
        WHEN "W" THEN DO:
             ASSIGN UNPAID.PaidDate    = TODAY
                    UNPAID.PaidFC      = UNPAID.TotalFC
                    UNPAID.PaidLC      = UNPAID.TotalLC
                    UNPAID.UnclearedFC = UNPAID.TotalFC
                    UNPAID.UnclearedLC = UNPAID.TotalLC
                    UNPAID.Prm_Status  = "W".
         END.
        OTHERWISE DO:
             ASSIGN UNPAID.PaidDate    = ?
                    UNPAID.PaidFC      = 0
                    UNPAID.PaidLC      = 0
                    UNPAID.UnclearedFC = 0
                    UNPAID.UnclearedLC = 0
                    UNPAID.Prm_Status  = "U".
         END.
   END CASE.
   RUN CREAT_ACCTG(PD_AMT,LD_PDAMTLC,PD_COST,LD_COSTLC,PD_TAX,LD_PDTAXLC).
   IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
   Create Placeorder.
   Assign Placeorder.PLORD_DATE         = TODAY
          Placeorder.PLORD_ACCKEY       = vcAccount
          Placeorder.PLORD_ACCCUR       = unpaid.CUR_CODE
          Placeorder.PLORD_PIN          = ULPTRANS.PIN
          Placeorder.PLORD_PRODUCT      = vcProduct
          Placeorder.PLORD_PRODSTR      = LI_FLEETNO
          Placeorder.PLORD_TRNSTYP      = "T"
          Placeorder.PLORD_DETTRNSACT   = "S"
          Placeorder.PLORD_LIBELE       = "Transfer A/c" 
          Placeorder.PLORD_OPDATE       = TODAY
          Placeorder.PLORD_OPDATEFIX    = "Y"
          Placeorder.PLORD_AMOUNT       = abs(UNPAID.TotalFC)
          Placeorder.PLORD_AMTCUR       = unpaid.CUR_CODE
          Placeorder.PLORD_UNITS        = 0
          Placeorder.PLORD_FEESADJ      = 0
          Placeorder.PLORD_FUNDS        = "#IA#"
          Placeorder.PLORD_FUNDPCT      = "100|"
          PLACEORDER.PLORD_FISCAL       = lc_fs
          .
   lc_fs = "SAME".

   /*
   RUN INSUR\FUNDS\SETFUNDHOLD.P ("A",ORDTRN.PIN, ORDTRN.ACC_KEY,ORDTRN.FUNDCODE,PC_CUR,TODAY,PD_HOLD).
   IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
   */
   IF PD_AMT <> PD_HOLD THEN DO:
      RUN INSUR\FUNDS\SETFUNDHOLD.P ("R",ULPTRANS.PIN, vcAccount,PC_FUNDCODE,PC_CUR,TODAY,PD_AMT - PD_HOLD).
      IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
   END.

   ASSIGN LC_unp = (IF LC_unp <> "" THEN LC_unp + "," ELSE "") + TRIM(STRING(UNPAID.SerialNo))
          B-ulptrans.trn_HDR  = trim(B-ulptrans.trn_HDR + " " + "#U" + TRIM(STRING(UNPAID.SerialNo)))
          B-ulptrans.trn_SHDR = trim(B-ulptrans.trn_SHDR + ",3").
   IF B-ulptrans.trn_SHDR = SUBSTR(FILL(",3",NUM-ENTRIES(B-ulptrans.trn_HDR," ")),2) THEN 
      ASSIGN B-ulptrans.trn_rectyp = "3".
END.
END PROCEDURE.

PROCEDURE CREAT_ACCTG:
DEF INPUT PARAMETER PD_SAMTFC   AS DEC NO-UNDO.
DEF INPUT PARAMETER PD_SAMTLC   AS DEC NO-UNDO.
DEF INPUT PARAMETER PD_SCOST    AS DEC NO-UNDO.
DEF INPUT PARAMETER PD_SCOSTLC  AS DEC NO-UNDO.
DEF INPUT PARAMETER PD_STAXFC   AS DEC NO-UNDO.
DEF INPUT PARAMETER PD_STAXLC   AS DEC NO-UNDO.

DEF VAR LC_OPCode       AS CHAR    INIT "CA"  NO-UNDO.

DEF VAR LD_AMTFC        AS DEC          NO-UNDO.
DEF VAR LD_AMTLC        AS DEC          NO-UNDO.
DEF VAR LC_TABLE        AS CHAR         NO-UNDO.
DEF VAR LC_SURCODE      AS CHAR         NO-UNDO.
DEF VAR LC_TAXCODE      AS CHAR         NO-UNDO.
DEF VAR LC_PAYCODE      AS CHAR         NO-UNDO.
DEF VAR LC_PAYABLE      AS CHAR         NO-UNDO.
DEF VAR LC_SURRENDER    AS CHAR         NO-UNDO.
DEF VAR LC_TAX          AS CHAR         NO-UNDO.
DEF VAR LC_SURRFEES     AS CHAR         NO-UNDO.
DEF VAR LC_COSTFEES     AS CHAR         NO-UNDO.
DEF VAR LD_REV          AS DEC          NO-UNDO.
DEF VAR LD_REVLC        AS DEC          NO-UNDO.
DEF VAR LR_HdrRecID     AS RECID        NO-UNDO.

   ASSIGN LC_OPCUR = UNPAID.Cur_Code
          LD_AMTFC = ABS(UNPAID.TotalFC)
          LD_AMTLC = ABS(UNPAID.TotalLC).
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
   ASSIGN LC_CCurCode = SYSENV.Budget_Cur.

   FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                        AND GLDOCHDR.Station_No  = INTEGER(GC_Station) 
                      NO-LOCK NO-ERROR.
   IF AVAILABLE GLDOCHDR THEN LI_Doc_No = GLDOCHDR.Doc_No + 1.
                         ELSE LI_Doc_No = 1.

DO TRANSACTION 
    ON ERROR  undo , RETURN "ERROR"
    ON ENDKEY undo , RETURN "ERROR"
    ON STOP   undo , RETURN "ERROR"
    ON QUIT   undo , RETURN "ERROR":

   CREATE GLDOCHDR.
   ASSIGN GLDOCHDR.Fiscal_Year  = GC_Fiscal
          GLDOCHDR.Station_No   = INTEGER(GC_Station)
          GLDOCHDR.Doc_No       = LI_Doc_No
          GLDOCHDR.Doc_Date     = TODAY
          GLDOCHDR.Doc_Source   = LC_OPCode
          GLDOCHDR.Doc_Desc     = "(" + Trim(String(UNPAID.PIN,">>>>>>>9")) + "-PIN)" /* + LC_DocDesc */
          GLDOCHDR.LC_Credit    = LD_AMTLC
          GLDOCHDR.LC_Debit     = LD_AMTLC
          GLDOCHDR.Link_Type    = ""
          GLDOCHDR.Link_Refer   = ""
          GLDOCHDR.User_No      = GI_UserNo
          GLDOCHDR.Balanced     = YES
          GLDOCHDR.Posted       = no
          GLDOCHDR.Reversed     = no
          LI_DocDetail          = 0
          LR_HdrRecID           = RECID(GLDOCHDR).
   
   ASSIGN LC_TABLE   = "_GL-END-MONTH"
          LC_PAYCODE = "PAYABLE-SURRENDER".
   
   RUN lib\GetGLAcc.p (LC_TABLE , LC_PAYCODE, LC_OPCUR, OUTPUT LC_PAYABLE).
   IF RETURN-VALUE <> "" THEN UNDO, RETURN "CTRL-ACC-PAYABLE".
   GLDOCHDR.Nbr_Details  = GLDOCHDR.Nbr_Details + 1.
   RUN CreateDocDetail (no, 0, 0, 
                        LC_PAYABLE,
                        "Payable",
                        LC_OPCUR,
                        LD_AMTFC,
                        LD_AMTLC,
                        ABSOLUTE(LD_AMTFC)).
   IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
   FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "PRODUCT NOT FOUND".
   /***************************/
   IF PD_SAMTFC - LD_AMTFC <> 0 THEN DO:
      ASSIGN LD_REV   = (PD_SAMTFC - LD_AMTFC) - PD_SCOST
             LD_REVLC = (PD_SAMTLC - LD_AMTLC) - PD_SCOSTLC.
      IF LD_REV <> 0 THEN DO:
          ASSIGN LC_TABLE   = "_GL-CLAIMS"
                 LC_PAYCODE = "SURRENDER-REVENU"
                 LC_WORK    = PRODUCT.Br_Code + PRODUCT.Acc_Dest.

          RUN lib\GetGLAcc.p (LC_TABLE , LC_PAYCODE, LC_WORK, OUTPUT LC_SURRFEES).
          IF RETURN-VALUE <> "" THEN UNDO, RETURN "CTRL-ACC-REVENU".
          GLDOCHDR.Nbr_Details  = GLDOCHDR.Nbr_Details + 1.
          RUN CreateDocDetail (no, 0, 0, 
                               LC_SURRFEES,
                               "Surrender Fees/Penality",
                               "01",
                               LD_REVLC,
                               LD_REVLC,
                               ABSOLUTE(LD_rev)).
          IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
      END.
      IF PD_SCOST <> 0 THEN DO:
          ASSIGN LC_TABLE   = "_GL-TRANSITORY"
                 LC_PAYCODE = "REG-ACC-PROD"
                 LC_WORK    = "01".

          RUN lib\GetGLAcc.p (LC_TABLE , LC_PAYCODE, LC_WORK, OUTPUT LC_COSTFEES).
          IF RETURN-VALUE <> "" THEN UNDO, RETURN "CTRL-ACC-REGACCPROD".
          GLDOCHDR.Nbr_Details  = GLDOCHDR.Nbr_Details + 1.
          RUN CreateDocDetail (no, 0, 0, 
                               LC_COSTFEES,
                               "COST On Surrender",
                               "01",
                               pd_scostLC,
                               pd_scostLC,
                               ABSOLUTE(pd_scost)).
          IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
      END.
   END.
   /************************/   
   /***********************/
   IF PD_STAXFC <> 0 THEN DO:
       ASSIGN LC_TABLE   = "_GL-CLAIMS"
              LC_TAXCODE = "TAX-VALUE"
              LC_WORK    = PRODUCT.Br_Code + PRODUCT.Acc_Dest.

       RUN lib\GetGLAcc.p (LC_TABLE , LC_TAXCODE, LC_WORK, OUTPUT LC_TAX).
       IF RETURN-VALUE <> "" THEN UNDO, RETURN "CTRL-ACC".
       GLDOCHDR.Nbr_Details  = GLDOCHDR.Nbr_Details + 1.
       RUN CreateDocDetail (no, 0, 0, 
                            LC_TAX,
                            "TAX",
                            "01",
                            PD_STAXLC,
                            PD_STAXLC,
                            ABSOLUTE(PD_STAXFC)).
       IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
   END.
   ASSIGN LC_TABLE   = "_GL-CLAIMS"
          LC_SURCODE = "SURRENDER-VALUE"
          LC_WORK    = PRODUCT.Br_Code + PRODUCT.Acc_Dest.
   
   RUN lib\GetGLAcc.p (LC_TABLE , LC_SURCODE, LC_WORK, OUTPUT LC_SURRENDER).
   IF RETURN-VALUE <> "" THEN UNDO, RETURN "CTRL-ACC".
   GLDOCHDR.Nbr_Details  = GLDOCHDR.Nbr_Details + 1.
   RUN CreateDocDetail (no, 0, 0, 
                        LC_SURRENDER,
                        "Surrender",
                        "01",
                        - (PD_SAMTLC + PD_STAXLC),
                        - (PD_SAMTLC + PD_STAXLC),
                        ABSOLUTE(PD_SAMTFC + PD_STAXFC)).
   IF RETURN-VALUE <> "" THEN UNDO, RETURN RETURN-VALUE.
                         
   RUN acc\gl\DOC-POST.p (LR_HdrRecID).
   IF RETURN-VALUE <> "" THEN UNDO, RETURN "POSTING".
END.
END PROCEDURE.

PROCEDURE CreateDocDetail:
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF INPUT PARAMETER    XL_Third_Party    AS LOG    NO-UNDO.
DEF INPUT PARAMETER    XI_PIN            AS INT    NO-UNDO.
DEF INPUT PARAMETER    XI_PIN_Seq        AS INT    NO-UNDO.
DEF INPUT PARAMETER    XC_GL_No          AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XC_Libelle        AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XC_Cur_Code       AS CHAR   NO-UNDO.
DEF INPUT PARAMETER    XFC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XLC_Amount        AS DEC    NO-UNDO.
DEF INPUT PARAMETER    XOC_Amount        AS DEC    NO-UNDO.

DEF VAR LD_CCAmount    AS DEC     NO-UNDO.
DEF VAR LD_Rate        AS DEC     NO-UNDO.

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":

   /* Compute Control C/Y Amount */
   IF LC_CCurCode = LC_OPCUR THEN
      ASSIGN LD_CCAmount = (IF XFC_Amount < 0 THEN - XOC_Amount ELSE XOC_Amount).
   ELSE
      IF LC_CCurCode = XC_Cur_Code THEN 
         ASSIGN LD_CCAmount = XFC_Amount.
      ELSE DO:
          RUN lib\GetCYDes.p (LC_CCurCode, no, OUTPUT LC_WORK).
          IF RETURN-VALUE <> "" THEN UNDO, RETURN "C/Y NOT FOUND " + LC_CCurCode.
          RUN lib\GetCYRat.p (TODAY, LC_CCurCode, OUTPUT LD_Rate).
          IF RETURN-VALUE <> "" THEN UNDO, RETURN "C/Y RATE NOT FOUND" + LC_CCurCode.
          ASSIGN LD_CCAmount = ROUND (XLC_Amount / LD_Rate, INTEGER(ENTRY(3,LC_Work)) ).
      END.

   CREATE GLDOCDET.
   ASSIGN LI_DocDetail         = LI_DocDetail + 1
          GLDOCDET.Fiscal_Year = GC_Fiscal
          GLDOCDET.Station_No  = INTEGER(GC_Station)
          GLDOCDET.Doc_No      = LI_Doc_No
          GLDOCDET.Doc_Seq     = LI_DocDetail
          GLDOCDET.Doc_Date    = TODAY
          GLDOCDET.Third_Party = XL_Third_Party
          GLDOCDET.PIN         = XI_PIN
          GLDOCDET.PIN_Seq     = XI_PIN_Seq
          GLDOCDET.GL_No       = XC_GL_No
          GLDOCDET.Cur_Code    = XC_Cur_Code
          GLDOCDET.Doc_Libelle = XC_Libelle
          GLDOCDET.Org_Cur     = LC_OPCur
          GLDOCDET.OC_Amount   = XOC_Amount
          GLDOCDET.FC_Amount   = XFC_Amount
          GLDOCDET.LC_Amount   = XLC_Amount
          GLDOCDET.CC_Amount   = LD_CCAmount
          GLDOCDET.Anl_Status  = ""
          GLDOCDET.Formula_ID  = "".
END.  
RETURN "".
END PROCEDURE.


procedure MgtStl:
    FOR EACH ORDDET WHERE ORDDET.Fiscal_Year  = PC_FISCAL
                       AND ORDDET.Station_No  = PC_STATION
                       AND ORDDET.Order_No    = PI_ORDER NO-LOCK:
        RUN INSUR\FUNDS\SETFUNDHOLD.P("R",ORDHDR.PIN,ORDHDR.Acc_Key,orddet.fundcode,
                                      ORDDET.ACC_CURCODE,ORDDET.OrdDet_SDate,ORDDET.ORDDET_Unit).

    END.
    /*
    FOR EACH ORDMFEE where ORDMFEE.Fee_Fiscal    = ORDHDR.FISCAL_YEAR
                       AND ORDMFEE.Fee_Station   = ORDHDR.Station_no
                       AND ORDMFEE.Fee_No        = ORDHDR.Order_no    NO-LOCK, 
        EACH ORDTRN  WHERE ORDTRN.OrdTrn_Fiscal  = ORDMFEE.Ord_Fiscal
                       AND ORDTRN.OrdTrn_Station = ORDMFEE.Ord_Station
                       AND ORDTRN.OrdTrn_No      = ORDMFEE.Ord_No
                       AND ORDTRN.OrdTrn_Seq     = ORDMFEE.Ord_Seq NO-LOCK,
        EACH B-ORDTRN WHERE B-ORDTRN.Fiscal_Year = ORDHDR.FISCAL_YEAR
                        AND B-ORDTRN.Station_No  = ORDHDR.Station_no
                        and B-ORDTRN.Order_No    = ordhdr.Order_no
                        AND B-ORDTRN.FUNDCODE    = ORDTRN.FUNDCODE
                        AND B-ORDTRN.OrdTrn_Seq  = 1 NO-LOCK,
        EACH FUNDBAL WHERE FUNDBAL.Fiscal_Year = ORDTRN.OrdTrn_Fiscal
                       AND FUNDBAL.PIN         = ORDTRN.PIN
                       AND FUNDBAL.Acc_Key     = ORDTRN.ACC_KEY
                       AND FUNDBAL.FundCode    = ORDTRN.FundCode NO-LOCK,
        EACH CURRENCY WHERE CURRENCY.CUR_CODE = FUNDBAL.Acc_CurCode NO-LOCK :
        ASSIGN LD_WORK = ROUND( (ORDMFEE.Mgt_Unit + ORDMFEE.Ri_Unit) * ROUND(B-ORDTRN.OrdTrn_Value / B-ORDTRN.OrdTrn_Unit,6), CURRENCY.Nbr_Dec).
        IF LD_WORK <> 0 THEN DO:
           LI_RETRY = 0.
           REPL-LOOP:
           DO TRANSACTION:
                ASSIGN LI_RETRY = LI_RETRY + 1.
                FIND B-FUNDBAL WHERE B-FUNDBAL.Fiscal_Year = FUNDBAL.Fiscal_YEAR
                                 AND B-FUNDBAL.PIN         = FUNDBAL.PIN
                                 AND B-FUNDBAL.Acc_Key     = FUNDBAL.ACC_KEY
                                 AND B-FUNDBAL.FundCode    = FUNDBAL.FundCode EXCLUSIVE NO-WAIT NO-ERROR.
                IF NOT AVAILABLE B-FUNDBAL THEN UNDO REPL-LOOP, RETRY.
                ASSIGN LI_MONTH  = MONTH(ORDTRN.op_date)
                       B-FUNDBAL.FD_MgtFees[LI_MONTH] = B-FUNDBAL.FD_MgtFees[LI_MONTH] + LD_WORK
                       B-FUNDBAL.FD_MgtFees[14]       = B-FUNDBAL.FD_MgtFees[14]       + LD_WORK
                       .
                IF FUNDBAL.Fiscal_Year <> GC_FISCAL THEN DO:
                   FIND B-FUNDBAL WHERE B-FUNDBAL.Fiscal_Year = GC_FISCAL
                                    AND B-FUNDBAL.PIN         = FUNDBAL.PIN
                                    AND B-FUNDBAL.Acc_Key     = FUNDBAL.ACC_KEY
                                    AND B-FUNDBAL.FundCode    = FUNDBAL.FundCode EXCLUSIVE NO-WAIT NO-ERROR.
                   IF NOT AVAILABLE B-FUNDBAL THEN UNDO REPL-LOOP, RETRY.
                   ASSIGN B-FUNDBAL.FD_MgtFees[13] = B-FUNDBAL.FD_MgtFees[13] + LD_WORK
                          B-FUNDBAL.FD_MgtFees[14] = B-FUNDBAL.FD_MgtFees[14] + LD_WORK
                          .
                END.
           END.
        END.
    END.
    */
END PROCEDURE.

PROCEDURE creat_claims:
DEF INPUT PARAMETER PC_unp AS CHAR         NO-UNDO.
DEF BUFFER B-CLAIMS FOR CLAIMS.
DEF VAR LI_NewClaimSerNo    AS INT  NO-UNDO.
DEF VAR LI_ClaimNo          AS INT  NO-UNDO.
DEF VAR     LI_SerNo        AS INT      NO-UNDO.

FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE BRANCH THEN DO:
   RETURN "Could not find Insurance Branch: " + PRODUCT.Br_Code.
   /*RETURN "ERROR".*/
END.
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
ASSIGN LC_CCurCode = SYSENV.Budget_Cur.
RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT vcProduct, OUTPUT LI_FLEETNO).
RUN INSUR\PROD\ALPGETSTR.P (vcProduct,LI_FLEETNO,"InvCoverCode","",output LC_invcode).
IF LC_invcode = "" THEN LC_invcode = "L-INV".

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR":
    

 FIND LAST B-CLAIMS USE-INDEX CLAIMS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
 IF NOT AVAILABLE B-CLAIMS THEN DO:
    IF LOCKED B-CLAIMS THEN DO:
       UNDO, RETURN "Someone else is Creating a New Claim Right Now " + 
               "Please, Retry in a few Seconds.".
          /*VIEW-AS ALERT-BOX INFORMATION.*/
       /*UNDO, RETURN "ERROR".*/
    END.
    ASSIGN LI_NewClaimSerNo = 1.
 END.
 ELSE DO:
    ASSIGN LI_NewClaimSerNo = B-CLAIMS.ClaimSerNo + 1.
 END.

 CREATE CLAIMS.
 ASSIGN CLAIMS.ClaimSerNo     = LI_NewClaimSerNo
        CLAIMS.Pol_SerNo      = POLCOM.Pol_SerNo
        CLAIMS.Product        = POLCOM.Product
        CLAIMS.Policy_No      = POLCOM.Policy_No
        CLAIMS.Src_of_Bus     = POLCOM.Src_of_Bus
        CLAIMS.Cur_Code       = POLCOM.Cur_Code
        CLAIMS.PIN            = POLCOM.InsPIN
        CLAIMS.AgencyNo       = INT(GC_AGENCY)
        CLAIMS.SMA_No         = 1
        CLAIMS.SMA_Desc       = ""
        CLAIMS.DateOccured    = TODAY
        CLAIMS.DateDeclared   = TODAY
        CLAIMS.ClaimYear      = YEAR(CLAIMS.DateDeclared)
        CLAIMS.DeclSigned     = YES
        CLAIMS.ClaimedAmt     = 0
        CLAIMS.Claimants      = ""
        CLAIMS.ClaimLink      = 0
        CLAIMS.ClaimStatus    = "3"           /* closed */
        CLAIMS.Sub_Journal    = BRANCH.Sub_Journal
        CLAIMS.ClaimNo        = 0
        CLAIMS.StatusDate     = TODAY
        CLAIMS.StatusNotes    = "New Claim"
        CLAIMS.LastUpdate     = TODAY
        CLAIMS.User_No        = GI_UserNo
        CLAIMS.ToReview       = NO
        CLAIMS.ReviewDate     = TODAY
        CLAIMS.CashLoss       = no
        CLAIMS.CatastrophyNo  = 0
        CLAIMS.ClaimDesc      = ""
        CLAIMS.ClaimEval      = 0
        CLAIMS.ClaimPaid      = 0
        CLAIMS.ClassList      = ""
        CLAIMS.CoverList      = LC_invcode
        CLAIMS.CriticalClaim  = no
        CLAIMS.ExpertNotified = ?
        CLAIMS.ExpertPIN      = 0
        CLAIMS.ExpertReport   = no
        CLAIMS.FeesEval       = 0
        CLAIMS.LegalAction    = no
        CLAIMS.LegalFileRef   = ""
        CLAIMS.LFeesPaid      = 0
        CLAIMS.Liability      = 0
        CLAIMS.RecoverFrom    = ""
        CLAIMS.RecoveryAmt    = 0
        CLAIMS.RecoveryEval   = 0
        CLAIMS.WordIdx        = ""
        CLAIMS.XFeesPaid      = 0
        CLAIMS.ClaimErrors    = ""
        CLAIMS.XGracia        = NO
        CLAIMS.XGUser         = 0.

   FIND LAST B-CLAIMS WHERE B-CLAIMS.Sub_Journal = CLAIMS.Sub_Journal
                        AND B-CLAIMS.ClaimYear   = CLAIMS.ClaimYear
                        USE-INDEX CLMOFFICIAL EXCLUSIVE-LOCK 
                         NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-CLAIMS THEN DO:
      IF LOCKED B-CLAIMS THEN DO:
         UNDO, RETURN "Someone else is Getting an New Official Claim# " +
                 "Right Now.  -  Please, Retry in a few Seconds.".
            /*VIEW-AS ALERT-BOX INFORMATION.*/
         /*UNDO, RETURN "ERROR".*/
      END.
      ASSIGN LI_ClaimNo = 1.
   END.
   ELSE DO:
      ASSIGN LI_ClaimNo = B-CLAIMS.ClaimNo + 1.
   END.
   ASSIGN CLAIMS.ClaimNo = LI_ClaimNo.
    
   DO li_work = 1 TO NUM-ENTRIES(PC_unp):
       LI_SerNo = INT(ENTRY(LI_WORK,PC_unp)).
       FIND UNPAID WHERE UNPAID.ReferCode = "SRV#"
                     AND UNPAID.SerialNo  = LI_SerNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE UNPAID THEN UNDO, RETURN "UNPAID NOT FOUND".
       create claimdet.
       assign 
              CLAIMDET.ClaimSerNo   = claims.ClaimSerNo
              CLAIMDET.ClaimSeq     = li_work + 1
              CLAIMDET.ClaimSerial  = UNPAID.SerialNo
              CLAIMDET.RecType      = "4"
              CLAIMDET.RecDate      = today
              CLAIMDET.User_No      = gi_userno
              CLAIMDET.Cur_Code     = POLCOM.CUR_CODE
              CLAIMDET.OPCurCode    = UNPAID.Cur_Code
              CLAIMDET.PIN          = POLCOM.Acc_PIN
              CLAIMDET.FC_Amount    = ABS(UNPAID.TotalFC)
              CLAIMDET.LC_Amount    = ABS(UNPAID.TotalLC)
              CLAIMDET.CoverAmt     = LC_invcode
              CLAIMDET.CoverList    = STRING(CLAIMDET.FC_Amount)
              CLAIMDET.CoverRecEval = STRING(CLAIMDET.FC_Amount)
              .
       CASE POLCOM.CUR_CODE:
            WHEN UNPAID.Cur_Code THEN ASSIGN CLAIMDET.OC_Amount   = ABS(UNPAID.TotalFC).
            WHEN  "01"           THEN ASSIGN CLAIMDET.OC_Amount   = ABS(UNPAID.TotalLC).
            OTHERWISE DO:
                RUN lib\Getcycvrat.p(UNPAID.Cur_Code,POLCOM.CUR_CODE,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
                CLAIMDET.OC_Amount   = ROUND(ABS(UNPAID.TotalFC) * Ld_Currate ,Li_adec).
            END.
       END CASE.
       CASE LC_CCurCode:
            WHEN POLCOM.CUR_CODE THEN ASSIGN CLAIMDET.CC_Amount   = CLAIMDET.OC_Amount.
            WHEN UNPAID.Cur_Code THEN ASSIGN CLAIMDET.CC_Amount   = ABS(UNPAID.TotalFC).
            WHEN  "01"           THEN ASSIGN CLAIMDET.CC_Amount   = ABS(UNPAID.TotalLC).
            OTHERWISE DO:
                RUN lib\Getcycvrat.p(UNPAID.Cur_Code,LC_CCurCode,TODAY, OUTPUT Ld_Currate, OUTPUT Li_adec).
                CLAIMDET.CC_Amount   = ROUND(ABS(UNPAID.TotalFC) * Ld_Currate ,Li_adec).
            END.
       END CASE.
/*
              CLAIMDET.Cancelled
              CLAIMDET.CancelSerial
              CLAIMDET.ClaimantName
              CLAIMDET.CoverAmt 
              CLAIMDET.CoverList
              CLAIMDET.CoverRecEval
              CLAIMDET.DetailDesc
              CLAIMDET.FacDocNo
              CLAIMDET.FacFCAmount 
              CLAIMDET.FeesEval 
              CLAIMDET.ItemAmt 
              CLAIMDET.ItemList 
              CLAIMDET.ItemRecEval 
              CLAIMDET.RecoveryEval 
  */
      ASSIGN CLAIMS.ClaimedAmt     = CLAIMS.ClaimedAmt + CLAIMDET.OC_Amount
             claims.claimeval[1]   = claims.claimeval[1] + CLAIMDET.OC_Amount
             claims.claimpaid[1]   = claims.claimpaid[1] + CLAIMDET.OC_Amount
             claims.claimeval[2]   = claims.claimeval[2] + CLAIMDET.LC_Amount
             claims.claimpaid[2]   = claims.claimpaid[2] + CLAIMDET.LC_Amount
             claims.claimeval[3]   = claims.claimeval[3] + CLAIMDET.CC_Amount
             claims.claimpaid[3]   = claims.claimpaid[3] + CLAIMDET.CC_Amount
             .

   END.
   create claimdet.
   assign 
          CLAIMDET.ClaimSerNo  = claims.ClaimSerNo
          CLAIMDET.ClaimSeq    =  1
          CLAIMDET.ClaimSerial = 0
          CLAIMDET.RecType     = "1"
          CLAIMDET.RecDate     = today
          CLAIMDET.User_No     = gi_userno
          CLAIMDET.Cur_Code    = polcom.cur_code
          CLAIMDET.OPCurCode   = polcom.cur_code
          CLAIMDET.PIN         = POLCOM.Acc_PIN
          CLAIMDET.FC_Amount   = ABS(CLAIMS.ClaimedAmt)
          /*CLAIMDET.LC_Amount   = ABS(UNPAID.TotalLC)
          CLAIMDET.OC_Amount   = ABS(UNPAID.TotalFC)*/
         /* CLAIMDET.CC_Amount   = */
         .
   FIND POLATM WHERE POLATM.POL_SERNO = POLCOM.POL_SERNO
                 AND POLATM.SMA_No    = 1
                 AND POLATM.Cover     = LC_invcode NO-LOCK NO-ERROR.
   CREATE claimri.
   ASSIGN
       CLAIMRI.ClaimSerNo = claims.ClaimSerNo
       CLAIMRI.RecType    = "1"
       CLAIMRI.CoverClass = LC_invcode
       CLAIMRI.Path_Seq   = POLATM.Path_Seq
       CLAIMRI.SumInsured = POLATM.SI_Amt
       CLAIMRI.ClaimedAmt = CLAIMS.ClaimedAmt
       CLAIMRI.ClaimEval  = CLAIMS.ClaimedAmt
       CLAIMRI.ClaimPaid  = CLAIMS.ClaimedAmt
       /*
       CLAIMRI.CashLoss 
       CLAIMRI.CashLossAmt 
       CLAIMRI.CashLossDate 
       CLAIMRI.Deductible 
       CLAIMRI.FacStatus 
       CLAIMRI.FacStatusDate 
       CLAIMRI.FeesEval 
       CLAIMRI.FeesPaid 
       CLAIMRI.LossAdvDate 
       CLAIMRI.LossAdvice 
       CLAIMRI.NbrUnits 
       CLAIMRI.NCDesc 
       CLAIMRI.NCReason 
       CLAIMRI.QtyUsed 
       CLAIMRI.Recovered 
       CLAIMRI.RecovEval 
       CLAIMRI.RIAction 
       CLAIMRI.SumInsured 
       CLAIMRI.UnitCode 
       CLAIMRI.UnitPrice 
       CLAIMRI.WxoLoss 
       CLAIMRI.WxoLossAmt 
       CLAIMRI.WxoLossDate 
       CLAIMRI.WxoLRecovery
       */
       .
   CREATE claimri.
   ASSIGN
       CLAIMRI.ClaimSerNo = claims.ClaimSerNo
       CLAIMRI.RecType    = "2"
       CLAIMRI.CoverClass = LC_invcode
       CLAIMRI.Path_Seq   = POLATM.Path_Seq
       CLAIMRI.ClaimedAmt = CLAIMS.ClaimedAmt
       CLAIMRI.ClaimEval  = CLAIMS.ClaimedAmt
       CLAIMRI.ClaimPaid  = CLAIMS.ClaimedAmt
       CLAIMRI.SumInsured = POLATM.SI_Amt.

END.
RETURN "".
END PROCEDURE.
