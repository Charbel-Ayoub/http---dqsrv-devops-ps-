/* 
*   Transact Acc from ALPSUBS, POLCOM Into ORDTRN,ORDHDR, ORDDET Table 
*   Author: Antoine Jabbour  on 12/02/2002 
*/

DEFINE INPUT  PARAMETER Pc_refrcode AS char  NO-UNDO.
DEFINE INPUT  PARAMETER Pi_serialno AS INT   NO-UNDO.
DEFINE INPUT  PARAMETER Pd_vdate    AS DATE  NO-UNDO.
DEFINE OUTPUT PARAMETER PC_MSG      AS CHAR  NO-UNDO.

{incl\sysvar.i}

Define Buffer ALPSUBS    FOR ALPSUBS.
Define Buffer POLCOM     FOR POLCOM.

Define Var Li_ordno      as int   no-undo.
Define Var Li_seq        as int   no-undo.
Define Var Lc_msg        as char  no-undo.
Define Var Lc_ret        as char  no-undo.

assign Li_seq = 0
       Li_ordno = 0 
       Lc_msg = ""
       Lc_ret = "".

    FIND ALPSUBS WHERE ALPSUBS.ReferCode = Pc_refrcode 
                   and ALPSUBS.SerialNo  = Pi_serialno NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ALPSUBS THEN DO:
       assign Pc_msg = " << Error >> !!! (2) Could not find Subscription record: " + string(Pi_serialno).
       assign lc_ret = "ERROR".
       RETURN LC_RET.
    END.
    IF ALPSUBS.CR_ACC_DONE THEN DO:
       RETURN "".
    END.
    FIND POLCOM WHERE polcom.POL_SERNO = ALPSUBS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN DO:
       assign Pc_msg = " << Error >> !!! Could not find Contract record: " + string(ALPSUBS.POL_SERNO).
       assign lc_ret = "ERROR".
       RETURN LC_RET.
    END.
    
    creat_transac:
    do transaction
            ON ERROR  UNDO creat_transac, LEAVE creat_transac
            ON ENDKEY UNDO creat_transac, LEAVE creat_transac
            ON STOP   UNDO creat_transac, LEAVE creat_transac
            ON QUIT   UNDO creat_transac, LEAVE creat_transac:

            FIND LAST ORDTRN WHERE ORDTRN.Ordtrn_Fiscal  = GC_FISCAL AND
                                   ORDTRN.Ordtrn_STATION = GC_Station NO-LOCK NO-ERROR.
            assign  LI_ORDNO = 1
                    LI_SEQ   = 0.
            IF AVAILABLE ORDTRN then assign LI_ORDNO = ORDTRN.OrdTrn_No + LI_ORDNO.
            
            create ORDTRN.
            assign LI_SEQ                = li_seq + 1 
                   ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
                   ORDTRN.Ordtrn_STATION = GC_Station
                   ORDTRN.OrdTrn_No      = LI_ORDNO
                   ORDTRN.OrdTrn_Seq     = LI_seq
                   ORDTRN.Acc_Key        = TRIM(polcom.Product) + "/" + TRIM(STRING(polcom.Policy_No)) 
                                                                + "/" + (IF ALPSUBS.ISSU_TYPE = "I" THEN "BST" ELSE "PRM")
                   ORDTRN.PIN            = polcom.pin
                   ORDTRN.FUNDCODE       = alpsubs.FUNDCODE
                   ORDTRN.VALUE_DATE     = Pd_vdate
                   ORDTRN.Acc_Curcode    = polcom.CUR_CODE
                   ORDTRN.ORDTRN_UNIT    = ALPSUBS.ALOC_AMT
                   ORDTRN.ORDTRN_VALUE   = ALPSUBS.ALOC_AMT
                   ORDTRN.ORDTRN_FEES    = 0
                   ORDTRN.OP_DATE        = TODAY
                   ORDTRN.OrdTrn_recseq  = next-value(ordtrn_seq)
                   ORDTRN.FISCAL_YEAR    = ""
                   ORDTRN.STATION_NO     = ""
                   ORDTRN.ORDER_NO       = 0
                   ORDTRN.ORDER_SEQ      = 0
                   ORDTRN.ORDTRN_AmToday = 0
                   ORDTRN.ReferCode      = ALPSUBS.ReferCode
                   ORDTRN.SerialNo       = ALPSUBS.SerialNo
                   ORDTRN.ORDTRN_type    = ALPSUBS.Issu_Type.
            
            run insur\funds\setfundbal.p (buffer ordtrn).
            IF RETURN-VALUE = "ERROR" THEN DO:
               assign Lc_msg = " Could not update A/c Balance: " + ORDTRN.ACC_KEY + 
                               "-" + STRING(ORDTRN.PIN) + " << Error >> ".
               assign lc_ret = "error".
               UNDO creat_transac, LEAVE creat_transac.
            END.   
            RELEASE ORDTRN.
        
            create ORDTRN.
            assign LI_SEQ                = li_seq + 1 
                   ORDTRN.Ordtrn_Fiscal  = GC_FISCAL
                   ORDTRN.Ordtrn_STATION = GC_Station
                   ORDTRN.OrdTrn_No      = LI_ORDNO
                   ORDTRN.OrdTrn_Seq     = LI_seq
                   ORDTRN.Acc_Key        = ""             
                   ORDTRN.PIN            = 0
                   ORDTRN.FUNDCODE       = alpsubs.FUNDCODE
                   ORDTRN.VALUE_DATE     = Pd_vdate
                   ORDTRN.Acc_Curcode    = polcom.CUR_CODE
                   ORDTRN.ORDTRN_UNIT    = - ALPSUBS.ALOC_AMT
                   ORDTRN.ORDTRN_VALUE   = - ALPSUBS.ALOC_AMT
                   ORDTRN.ORDTRN_FEES    = 0
                   ORDTRN.OP_DATE        = TODAY
                   ORDTRN.OrdTrn_recseq  = next-value(ordtrn_seq)
                   ORDTRN.FISCAL_YEAR    = ""
                   ORDTRN.STATION_NO     = ""
                   ORDTRN.ORDER_NO       = 0
                   ORDTRN.ORDER_SEQ      = 0
                   ORDTRN.ORDTRN_AmToday = 0
                   ORDTRN.SerialNo       = 0
                   ORDTRN.ORDTRN_type    = ALPSUBS.Issu_Type.
        
            run insur\funds\setfundbal.p (buffer ordtrn).
            IF RETURN-VALUE = "ERROR" THEN DO:
               assign Lc_msg = " Could not update Global A/c Balance fund: " + ORDTRN.FUNDCODE + " << Error >> ".
               assign lc_ret = "error".
               UNDO creat_transac, LEAVE creat_transac.
            END.   
            RELEASE ORDTRN.
            
            FIND CURRENT ALPSUBS EXCLUSIVE-LOCK NO-ERROR.
            IF NOT AVAILABLE ALPSUBS THEN DO:
               IF LOCKED ALPSUBS THEN DO:
                  assign Lc_msg = " << Error >> !!! (2) Could not LOCK Subscription record: " + string(Pi_serialno).
                  UNDO creat_transac, LEAVE creat_transac.
               END.
               assign Lc_msg = " << Error >> !!! (2) Could not find Subscription record: " + string(Pi_serialno).
               UNDO creat_transac, LEAVE creat_transac.
            END.
            ASSIGN ALPSUBS.CR_ACC_DONE = YES.
            RELEASE ALPSUBS.
    
    end. /* End Transaction */

    if lc_msg <> "" then assign pc_msg = substring(lc_msg,2).

RETURN Lc_ret.
