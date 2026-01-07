/*******************************
    LIB\CANUPDATEPol.P
    CHECK IF YOUR BUFFER STILL UNCHANGED BY OTHER USERS.
    
    A.El-Khoury 12/11/2003
********************************/

DEF        PARAMETER BUFFER B-POLCOM FOR POLCOM.
DEF OUTPUT PARAMETER        LL_CAN   AS  LOG     NO-UNDO.

DEF TEMP-TABLE T-POLCOM LIKE POLCOM.
DEF BUFFER C-POLCOM FOR POLCOM.
DEF VAR LC_RESULT   AS CHAR NO-UNDO.
DEF VAR LC_msg      AS CHAR NO-UNDO.
LC_msg = "Your Policy/Proposal can not be updated".
DO TRANSACTION:
    
    CREATE T-POLCOM.
    BUFFER-COPY B-POLCOM TO T-POLCOM.
    FIND C-POLCOM WHERE C-POLCOM.pol_serno = B-POLCOM.pol_serno exclusive NO-WAIT NO-ERROR.
    IF AVAILABLE C-POLCOM THEN DO:
        BUFFER-COMPARE T-POLCOM TO c-POLCOM SAVE RESULT IN LC_RESULT NO-ERROR.
        IF LC_RESULT = "" THEN LL_CAN = TRUE.
        ELSE LC_msg = "Your Policy/Proposal was modified. Please refresh".
    END.
    ELSE do:
     IF LOCKED C-POLCOM THEN LC_msg = "Your Policy/Proposal is locked by another user".
     ELSE LC_msg = "Your Policy/Proposal was not found".
    END.
END.
IF NOT LL_CAN THEN DO:
   MESSAGE LC_msg.
END.
RETURN "".
