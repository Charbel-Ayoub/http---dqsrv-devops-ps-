/*    File: util\DblTableFUNDS.i {1} 
   Purpose: Clean a DOUBLE PIN Replacing it by another one.
 Arguments: {1} TABLE Name.
*/ 

DEF BUFFER B-{1}   FOR {1}.
ASSIGN LI_Ctr = 0.

FOR EACH {1} WHERE {1}.FundSrcPIN = PI_OrgPIN NO-LOCK
    ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
    ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
    ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
    ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
    FIND B-{1} WHERE RECID(B-{1}) = RECID({1}) 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-{1} THEN UNDO CLEAN-PIN, RETURN "ERR-{1}".
    ASSIGN {1}.FundSrcPIN = PI_NewPIN
           LI_Ctr  = LI_Ctr + 1
           LI_Next = {1}.FundSrcPINSeq.
    IF LI_Next > 0 AND
       NUM-ENTRIES(LC_OrgAccList) >= LI_Next THEN DO:
       {1}.FundSrcPINSeq = INTEGER(ENTRY(LI_Next, LC_OrgAccList)).
    END.
END.
IF LI_Ctr > 0 THEN DO:
   LC_Msg = "- Table {1} " + TRIM(STRING(LI_Ctr)) + " Record(s) Changed.".
   DISPLAY STREAM DblStream 
           LC_Msg AT 15
      WITH FRAME XXX-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
END.
