/* insur\MarkCamp.i
   Purpose: Update MRKDET on Policy Issuing
*/
/*
IF CAN-FIND (FIRST MRKDET WHERE MRKDET.Rec_Type = "0"
                            AND MRKDET.Product = POLCOM.Product
                            AND MRKDET.Policy_No = POLCOM.Policy_No NO-LOCK) THEN DO:
   FIND MRKDET WHERE MRKDET.Rec_Type = "0"
                 AND MRKDET.Product = POLCOM.Product
                 AND MRKDET.Policy_No = POLCOM.Policy_No
               EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE MRKDET THEN DO:
         UNDO ISSUE-BLOCK, RETURN "LOCKED-MRKDET".
      END.
      ASSIGN MRKDET.Rec_Type = "1"
             MRKDET.Policy_No = LI_PolicyNo.
END.
*/
