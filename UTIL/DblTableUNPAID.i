/*    File: util\DblTableUNPAID.i {1}
   Purpose: Clean a DOUBLE PIN Replacing it by another one.
 Arguments: {1} TABLE Name.
*/ 

DEF BUFFER B-{1}   FOR {1}.
ASSIGN LI_Ctr = 0
       LI_GSUBFYL = 0.
FOR EACH {1} WHERE {1}.PIN = PI_OrgPIN NO-LOCK
    ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
    ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
    ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
    ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
    FIND B-{1} WHERE RECID(B-{1}) = RECID({1}) 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-{1} THEN UNDO CLEAN-PIN, RETURN "ERR-{1}".
    ASSIGN {1}.PIN = PI_NewPIN
           LI_Ctr  = LI_Ctr + 1.
    IF {1}.PINSeq > 0 THEN DO:
       FIND SUBFYL WHERE SUBFYL.Sub_SerNo = {1}.SerialNo NO-LOCK NO-ERROR.
       IF AVAILABLE SUBFYL THEN DO:
          IF SUBFYL.Pay_mode = "A" THEN DO:
             LI_Next = UNPAID.PINSeq.
             IF NUM-ENTRIES(LC_OrgAccList) > LI_Next THEN DO:
                UNPAID.PINSeq = INTEGER(ENTRY(LI_Next, LC_OrgAccList)).
             END.
          END.
       END.
    END.
    IF B-UNPAID.ReferCode = "GPL#" THEN DO:
       FIND GSUBFYL WHERE GSUBFYL.TrnNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE GSUBFYL THEN DO:
          IF LOCKED GSUBFYL THEN UNDO CLEAN-PIN, RETURN "ERR-GSUBFYL-LOCKED".
          IF GSUBFYL.PayerPIN = PI_OrgPIN THEN DO:
              ASSIGN GSUBFYL.PayerPIN = PI_NewPIN
                     LI_GSUBFYL = LI_GSUBFYL + 1.
              FIND GSUBFYL WHERE GSUBFYL.TrnNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
          END.
       END.
    END.
END.
IF LI_Ctr > 0 THEN DO:
   LC_Msg = "- Table {1} " + TRIM(STRING(LI_Ctr)) + " Record(s) Changed" +
            (IF LI_GSUBFYL > 0 
                THEN (", and " + TRIM(STRING(LI_GSUBFYL)) + " GSUBFYL Record(s) Updated.") 
                ELSE ".").
   DISPLAY STREAM DblStream 
           LC_Msg AT 15
      WITH FRAME XXX-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
END.
