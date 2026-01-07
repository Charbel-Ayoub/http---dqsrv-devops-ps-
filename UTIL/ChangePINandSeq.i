/*    File: util\ChangePINandSeq.i {1} {2} {3}
   Purpose: Change PIN and *_Seq of Passed TABLE
 Arguments: {1} TABLE Name
            {2} PINFiledName
            {3} PINSeqFieldName
*/     
    FIND {1} WHERE RECID({1}) = CLEANDBL.RecordID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE {1} THEN UNDO, RETURN "{1}-ERROR".
    IF {2} = PI_OrgPIN THEN DO:
        ASSIGN {2} = PI_NewPIN
               LI_Next = {3}
               LC_Msg = "- Table {1} RecID: " + TRIM(STRING(CLEANDBL.RecordID)) + " Field(s): {2} ".
        IF LI_Next > 0 AND
           NUM-ENTRIES(LC_OrgAccList) >= LI_Next THEN DO:
           ASSIGN {3} = INTEGER(ENTRY(LI_Next, LC_OrgAccList))
                  LC_Msg = LC_Msg + "and {3} ".
        END.
        LC_Msg = LC_Msg + "Changed.".
        DISPLAY STREAM DblStream 
                LC_Msg AT 15
           WITH FRAME XXX-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
    END.      
