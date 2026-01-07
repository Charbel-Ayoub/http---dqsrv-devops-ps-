/*    File: util\ChangePIN.i {1} {2}
   Purpose: Change PIN of Passed TABLE
 Arguments: {1} TABLE Name
            {2} PINFieldName
*/     
    FIND {1} WHERE RECID({1}) = CLEANDBL.RecordID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE {1} THEN UNDO, RETURN "{1}-ERROR".
    IF {2} = PI_OrgPIN THEN DO:
        ASSIGN {2} = PI_NewPIN
               LC_Msg = "- Table {1} RecID: " + TRIM(STRING(CLEANDBL.RecordID)) + " Field: {2} Changed.".
       DISPLAY STREAM DblStream 
               LC_Msg AT 15
          WITH FRAME XXX-FRAME NO-LABELS NO-BOX STREAM-IO WIDTH 180.
    END.      
