/*
  Prepare to reverse orders after cancelation of a premium 
*/

DEF PARAMETER BUFFER UNPAID FOR UNPAID.
{INCL\SYSVAR.I}

DEF VAR LC_ACCKEY AS CHAR NO-UNDO.
DEF VAR LI_DO     AS INT  NO-UNDO.
DEF VAR LD_DATE   AS DATE NO-UNDO.
DEF VAR LI_ORDNO  AS INT  NO-UNDO.
DEF VAR LI_NO     AS INT  NO-UNDO.
DEF VAR LI_seq    AS INT  NO-UNDO.

DEFINE BUFFER B-ORDHDR  FOR ORDHDR.
DEFINE BUFFER B-orddet  FOR orddet.
DEFINE BUFFER B-ORDTRN  FOR ORDTRN.
DEFINE BUFFER BB-ORDTRN  FOR ORDTRN.

FIND polcom WHERE polcom.rec_type   = "1" 
              AND polcom.product    = unpaid.product
              AND polcom.policy_no  = unpaid.policy_no NO-LOCK NO-ERROR.
IF NOT AVAIL polcom THEN RETURN "Polcom Record Not found".

FIND alpsubs WHERE alpsubs.refercode = unpaid.refercode
               AND alpsubs.serialno  = unpaid.serialno NO-LOCK NO-ERROR.
IF NOT AVAIL alpsubs THEN RETURN "ALP subscription record not found !".

ASSIGN LC_ACCKEY = POLCOM.PRODUCT + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/"
       LI_DO     = 0.

/* validation */
FOR EACH ORDHDR WHERE ORDHDR.PIN            = POLCOM.PIN
                  AND ORDHDR.ACC_KEY        BEGINS LC_ACCKEY
                  AND ORDHDR.OrdHdr_Status  = "W" 
                  AND ORDHDR.ReferCode      = UNPAID.REFERCODE
                  AND ORDHDR.SerialNo       = UNPAID.SERIALNO NO-LOCK,
    EACH ORDDET WHERE ORDdet.Fiscal_Year    = ORDHDR.Fiscal_Year
                  AND ORDdet.Station_No     = ORDHDR.Station_No
                  AND ORDdet.Order_No       = ORDHDR.Order_No NO-LOCK,
    EACH FUNDS  WHERE FUNDS.FUNDCODE        = ORDDET.FUNDCODE
                  AND FUNDS.FundType        <> "3" NO-LOCK:
                  
     IF ORDDET.OrdDet_Status <> "W" THEN DO:
         RETURN "There is at least one Processed Order! Cannot Continue!".
     END.
END.

cancel_order:
DO TRANSACTION 
   ON ERROR  UNDO cancel_order, RETURN "ERROR-1"
   ON ENDKEY UNDO cancel_order, RETURN "ERROR-2"
   ON STOP   UNDO cancel_order, RETURN "ERROR-3"
   ON QUIT   UNDO cancel_order, RETURN "ERROR-4":

    /* CASE ORDER IS WAITING */
    FOR EACH ORDHDR WHERE ORDHDR.PIN = POLCOM.PIN
                      AND ORDHDR.ACC_KEY BEGINS LC_ACCKEY
                      AND ORDHDR.ReferCode     = UNPAID.REFERCODE   
                      AND ORDHDR.SerialNo      = UNPAID.SERIALNO NO-LOCK:        
                     
        IF ORDHDR.OrdHdr_Status = "W" THEN DO:
            FIND B-ORDHDR WHERE RECID(B-ORDHDR) = RECID(ORDHDR) EXCLUSIVE NO-WAIT NO-ERROR.
            IF NOT AVAILABLE B-ORDHDR THEN DO:
                IF LOCKED B-ORDHDR THEN UNDO cancel_order, RETURN "Order Header is Locked by another user!".
                                   ELSE UNDO cancel_order, RETURN "Order Header not Found!".
            END.
            FOR EACH B-orddet WHERE B-ORDdet.Fiscal_Year = ORDHDR.Fiscal_Year
                                AND B-ORDdet.Station_No  = ORDHDR.Station_No
                                AND B-ORDdet.Order_No    = ORDHDR.Order_No NO-LOCK,
                EACH FUNDS WHERE FUNDS.FUNDCODE = B-ORDDET.FUNDCODE NO-LOCK:
                
                IF B-ORDDET.OrdDet_Status = "P" THEN DO:
                   IF FUNDS.FundType = "3" THEN DO:
                      RUN INSUR\FUNDS\SETFUNDHOLD.P ("R",ORDHDR.PIN,ORDHDR.Acc_Key,B-ORDDET.FUNDCODE,B-ORDDET.ORG_CurCode,
                                                      TODAY,B-ORDDET.ORDDET_Amount).
                      IF RETURN-VALUE <> "" THEN UNDO cancel_order, RETURN "Could not Release Hold on Internal A/C - " + RETURN-VALUE.
                   END.
                   NEXT.
                END.

                IF B-ORDDET.OrdDet_Status <> "W" THEN NEXT.

                FIND ORDDET WHERE RECID(ORDDET) = RECID(B-ORDDET) EXCLUSIVE NO-WAIT NO-ERROR.
                IF NOT AVAILABLE ORDDET THEN DO:
                    IF LOCKED ORDDET THEN UNDO cancel_order, RETURN "Order Detail is Locked by another user".
                                     ELSE UNDO cancel_order, RETURN "Order Detail not Found!".
                END.
    
                IF ORDDET.ORDORG_UNIT <> 0 THEN DO:
                   RUN INSUR\FUNDS\SETFUNDHOLD.P ("R",ORDHDR.PIN,ORDHDR.Acc_Key,ORDDET.FUNDCODE,ORDDET.ORG_CurCode,
                                                  TODAY,ORDDET.ORDORG_UNIT).
                   IF RETURN-VALUE <> "" THEN UNDO cancel_order, RETURN "Could not Release Hold on units a/c - " + RETURN-VALUE.
                END.
                ASSIGN ORDDET.OrdDet_Status = "C"
                       ORDDET.OrdDet_SDate  = TODAY.
            END. /*FOR EACH ORDDET */
    
            ASSIGN ORDHDR.OrdHdr_Status = "C"
                   ORDHDR.OrdHdr_SDATE  = TODAY
                   LI_Do = 1.
        END.
    END. /*FOR EACH ORDHDR */
    
    /* CASE ORDER IS PROCESSED */
    IF LI_DO = 0 THEN DO:
        ASSIGN LI_NO    = 0
               LI_ORDNO = 0
               LI_SEQ   = 0.
        /*FIND LAST ORDTRN WHERE ORDTRN.Ordtrn_Fiscal  = GC_FISCAL   
                           AND ORDTRN.Ordtrn_STATION = GC_Station NO-LOCK NO-ERROR.
        IF AVAILABLE ORDTRN THEN ASSIGN LI_ORDNO = ORDTRN.OrdTrn_No.*/           
        
        FOR EACH ORDTRN WHERE ORDTRN.REFERCODE = UNPAID.REFERCODE
                          AND ORDTRN.SERIAL    = UNPAID.SERIALNO NO-LOCK,
            EACH FUNDS  WHERE FUNDS.FUNDCODE   = ORDTRN.FUNDCODE NO-LOCK

            BREAK by ORDTRN.Ordtrn_Fiscal 
                   by ORDTRN.Ordtrn_STATION
                   by ORDTRN.OrdTrn_No     
                   BY ORDTRN.OrdTrn_Seq :

            IF FIRST-OF(ORDTRN.Ordtrn_Fiscal) 
            OR FIRST-OF(ORDTRN.Ordtrn_STATION)
            OR FIRST-OF(ORDTRN.OrdTrn_No) THEN ASSIGN LI_SEQ = 0.

            /**
            IF LI_ORDNO = 0 THEN do:
               FIND LAST BB-ORDTRN WHERE BB-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL AND
                                         BB-ORDTRN.Ordtrn_STATION = GC_Station NO-LOCK NO-ERROR.
               assign LI_ORDNO = (IF AVAILABLE BB-ORDTRN then BB-ORDTRN.OrdTrn_No  else 0 ) + 1
                      li_Seq = 0.
        
            END.   
            **/

            IF LI_SEQ = 0 THEN do:
               FIND LAST BB-ORDTRN WHERE BB-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL AND
                                         BB-ORDTRN.Ordtrn_STATION = GC_Station NO-LOCK NO-ERROR.
               IF AVAILABLE BB-ORDTRN then assign LI_ORDNO = BB-ORDTRN.OrdTrn_No.
               LI_ORDNO = LI_ORDNO + 1.
            END.   
            
            ASSIGN LI_SEQ   = LI_SEQ   + 1 . 
            
            CREATE B-ORDTRN.
            BUFFER-COPY ORDTRN TO B-ORDTRN
                ASSIGN B-ORDTRN.Ordtrn_Fiscal  = GC_FISCAL   
                       B-ORDTRN.Ordtrn_STATION = GC_Station  
                       B-ORDTRN.OrdTrn_No      = LI_ORDNO    
                       B-ORDTRN.OrdTrn_Seq     = LI_SEQ     
                       B-ORDTRN.Ordtrn_RecSeq  = NEXT-VALUE(ordtrn_seq) 
                       B-ORDTRN.OrdTrn_Value   = - ORDTRN.OrdTrn_Value
                       B-ORDTRN.OrdTrn_Unit    = - ORDTRN.OrdTrn_Unit .
            run insur\funds\setfundbal.p (buffer B-ORDTRN).
            IF RETURN-VALUE <> "" THEN UNDO cancel_order, RETURN "Could not update A/c Balance - " + RETURN-VALUE.
        END.
    END.
    /*
    RUN insur\funds\ReverseOrder.p (BUFFER UNPAID,LD_DATE).
    IF RETURN-VALUE <> "" THEN UNDO cancel_order, RETURN "Could not reverse order - " + RETURN-VALUE.
    RUN insur\funds\ReverseIAOrder.p (BUFFER UNPAID).
    IF RETURN-VALUE <> "" THEN UNDO cancel_order, RETURN "Could not reverse Internal A/C order - " + RETURN-VALUE.
    */
END.
RETURN "".

