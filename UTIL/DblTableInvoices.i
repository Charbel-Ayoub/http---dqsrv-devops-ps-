/*    File: util\DblTableInvoices.i {1}
   Purpose: Clean a DOUBLE PIN Replacing it by another one.
 Arguments: {1} TABLE Name.
*/ 

DEF BUFFER B-{1}   FOR {1}.
ASSIGN LI_Ctr = 0.

FOR EACH {1} WHERE {1}.InvType = "P"
               AND {1}.PIN = PI_OrgPIN NO-LOCK
    ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
    ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
    ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
    ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
    FIND B-{1} WHERE RECID(B-{1}) = RECID({1}) 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-{1} THEN UNDO CLEAN-PIN, RETURN "ERR-{1}".
    ASSIGN {1}.PIN = PI_NewPIN
           LI_Ctr  = LI_Ctr + 1.
    IF INVOICES.PIN_Seq > 0 THEN DO:
       IF NUM-ENTRIES(LC_OrgAccList) >= {1}.PIN_Seq THEN
          {1}.PIN_Seq = INTEGER(ENTRY({1}.PIN_Seq, LC_OrgAccList)).
    END.
END.
FOR EACH {1} WHERE {1}.InvType = "R"
               AND {1}.PIN = PI_OrgPIN NO-LOCK
    ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
    ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
    ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
    ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
    FIND B-{1} WHERE RECID(B-{1}) = RECID({1}) 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-{1} THEN UNDO CLEAN-PIN, RETURN "ERR-{1}".
    ASSIGN {1}.PIN = PI_NewPIN
           LI_Ctr  = LI_Ctr + 1.
    IF INVOICES.PIN_Seq > 0 THEN DO:
       IF NUM-ENTRIES(LC_OrgAccList) >= {1}.PIN_Seq THEN
          {1}.PIN_Seq = INTEGER(ENTRY({1}.PIN_Seq, LC_OrgAccList)).
    END.
END.
IF LI_Ctr > 0 THEN DO:
   LC_Msg = "- Table {1} " + TRIM(STRING(LI_Ctr)) + " Record(s) Changed.".
DISPLAY STREAM DblStream 
           LC_Msg AT 15
      WITH FRAME XXX-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
END.
