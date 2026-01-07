/*  File: insur\ResetPayments.p
 Purpose: Reset Scheduled Payments upon Cancellation
*/
DEF PARAMETER BUFFER POLCOM FOR POLCOM.

DEF BUFFER B-UNPAID FOR UNPAID.
DEF BUFFER U-UNPAID FOR UNPAID.
DEF BUFFER B-UNPDET FOR UNPDET.

UPDATE-DUE-DATES:
FOR EACH UNPAID WHERE UNPAID.Product = POLCOM.Product
                  AND UNPAID.Policy_No = POLCOM.Policy_No
                  AND UNPAID.Prm_Status = "W" NO-LOCK:
    FOR EACH UNPDET WHERE UNPDET.ReferCode = UNPAID.ReferCode
                      AND UNPDET.SerialNo  = UNPAID.SerialNo
                      AND UNPDET.DetSeq > 0 NO-LOCK,
        EACH B-UNPAID WHERE B-UNPAID.ReferCode = UNPDET.DetReferCode 
                        AND B-UNPAID.SerialNo  = UNPDET.DetSerialNo NO-LOCK:
        FIND U-UNPAID WHERE RECID(U-UNPAID) = RECID(B-UNPAID) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE U-UNPAID THEN UNDO UPDATE-DUE-DATES, RETURN "ERROR-1".
        ASSIGN U-UNPAID.DueDate = TODAY.
    END.
END.
RETURN "".

