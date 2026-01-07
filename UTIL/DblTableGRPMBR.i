/*    File: util\DblTableGRPMBR.i {1}
   Purpose: Clean a DOUBLE PIN Replacing it by another one.
 Arguments: {1} TABLE Name.
*/ 

DEF BUFFER B-{1}   FOR {1}.
ASSIGN LI_Ctr = 0.
FOR EACH {1} WHERE {1}.PIN = PI_OrgPIN NO-LOCK
    ON ERROR  UNDO CLEAN-PIN,  RETURN "ERROR"
    ON ENDKEY UNDO CLEAN-PIN,  RETURN "ERROR"
    ON STOP   UNDO CLEAN-PIN,  RETURN "ERROR"
    ON QUIT   UNDO CLEAN-PIN,  RETURN "ERROR":
    FIND B-{1} WHERE RECID(B-{1}) = RECID({1}) 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE B-{1} THEN UNDO CLEAN-PIN, RETURN "ERR-{1}".
    FOR EACH GRPMBSI WHERE GRPMBSI.Grp_SerNo = GRPMBR.Grp_SerNo
                       AND GRPMBSI.Grp_CertNo = GRPMBR.Grp_CertNo
                       AND GRPMBSI.Dep_no = 0
                       AND GRPMBSI.PIN = PI_OrgPIN NO-LOCK:
        FIND B-GRPMBSI WHERE RECID(B-GRPMBSI) = RECID(GRPMBSI) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-GRPMBSI THEN UNDO CLEAN-PIN, RETURN "ERR-GRPMBR".
        ASSIGN B-GRPMBSI.PIN = PI_NewPIN.
        IF B-GRPMBSI.PayerPIN = PI_OrgPIN THEN DO:
           B-GRPMBSI.PayerPIN = PI_NewPIN.
        END.
    END.
    ASSIGN {1}.PIN = PI_NewPIN
           LI_Ctr  = LI_Ctr + 1.
    IF {1}.PayerPIN = PI_OrgPIN THEN DO:
       {1}.PayerPIN = PI_NewPIN.
    END.
END.
IF LI_Ctr > 0 THEN DO:
   LC_Msg = "- Table {1} " + TRIM(STRING(LI_Ctr)) + " Record(s) Changed".
   DISPLAY STREAM DblStream 
           LC_Msg AT 15
      WITH FRAME XXX-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
END.
