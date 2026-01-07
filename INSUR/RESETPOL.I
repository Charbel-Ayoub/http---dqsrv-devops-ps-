/*    File: insur\ResetPol.i 
   Used in: insur\PolCom.w, insur\PolMain.w
   Purpose: Reset Policy Record when Amendment/Renewal Proposal
            is Cancelled or Rejected */
   IF LL_Amendment OR 
      LL_Renewal THEN DO:
      FIND FIRST MAIN-BUFFER WHERE MAIN-BUFFER.Rec_Type   = "1"
                               AND MAIN-BUFFER.Product    = POLCOM.Product
                               AND MAIN-BUFFER.Policy_No  = POLCOM.Policy_No
                             EXCLUSIVE-LOCK NO-ERROR NO-WAIT.
      IF NOT AVAILABLE MAIN-BUFFER THEN DO:
         MESSAGE "Could not Find Policy Record!"
            VIEW-AS ALERT-BOX ERROR.
         UNDO, LEAVE.
      END.
      /*
      ASSIGN MAIN-BUFFER.User_No     = GI_UserNo
             POLCOM.Rec_Type         = "2".        /* Set as History Record */
      */
      ASSIGN LC_Program = GetProgram("insur\PolDel.p", GL_Develop).
      RUN VALUE(LC_Program) (BUFFER POLCOM).        /* DELETE POLICY TREE */
      IF RETURN-VALUE <> "" THEN UNDO, RETURN "ERROR".
      
      IF LL_Amendment THEN DO:
         ASSIGN MAIN-BUFFER.Status_Code = "I".     /* Reset as In Force Policy */
      END.
      ELSE DO:  /* Renewal */
         IF MAIN-BUFFER.Status_Code = "I" AND
            MAIN-BUFFER.Expiry <= TODAY THEN
            ASSIGN MAIN-BUFFER.Status_Code = "X"   /* Policy Expired */
                   MAIN-BUFFER.Status_Date = MAIN-BUFFER.Expiry.
      END.
      FIND CURRENT MAIN-BUFFER NO-LOCK NO-ERROR.
      FIND POLCOM WHERE RECID(POLCOM) = RECID(MAIN-BUFFER) NO-LOCK NO-ERROR.
   END.
