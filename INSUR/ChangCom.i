/* File: insur\ChangCom.i */
DEF VAR LD_NewComRate    AS DEC NO-UNDO.
DEF VAR LD_NewIntComRate AS DEC NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Work = "Changing Commission Rates for" + chr(10) + " - Agent: " + UNPAID.Agt_Code + 
                    " - " + LC_AgtName + chr(10) + " - on Policy: " + 
                    UNPAID.Product + "/" + TRIM(STRING(UNPAID.Policy_No)) +
                    (IF SUBFYL.Endors_No > 0 THEN "/" + TRIM(STRING(SUBFYL.Endors_No)) ELSE "")
          LD_NewComRate = LD_ComRate
          LD_NewIntComRate = LD_IntComRate.

   RUN insur\ChngUCom.w (BUFFER SUBFYL, LC_Work, 
                         OUTPUT LD_NewComRate, 
                         OUTPUT LD_NewIntComRate).
   IF LD_NewComRate <> LD_ComRate OR
      LD_NewIntComRate <> LD_IntComRate THEN DO:
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE SUBFYL THEN DO:
         MESSAGE "Premium Subscription Record is Currently Locked by another User" SKIP(1)
                 "Please Try sometimes later." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      ASSIGN SUBFYL.Com_Rate = LD_NewComRate
             SUBFYL.IntrodComRate = LD_NewIntComRate.
             LC_Work = "".
      IF LD_NewComRate <> LD_ComRate THEN
         LC_Work = "Commission Rate Changed from:" + STRING(LD_ComRate,">>>9.99%") +
                                            " To:" + STRING(LD_NewComRate,">>>9.99%").
      IF LD_NewIntComRate <> LD_IntComRate THEN
         LC_Work = (IF LC_Work <> "" THEN (LC_Work + ", and ") ELSE "") +
                   "Introducer % of Commission Changed from:" + STRING(LD_IntComRate,">>>9.99%") +
                                         " To:" + STRING(LD_NewIntComRate,">>>9.99%").
      LC_Work = LC_Work + " on Policy: " + SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No)) +
                (IF SUBFYL.Endors_No = 0 THEN "" ELSE "/" + TRIM(STRING(SUBFYL.Endors_No))) + 
                " Agent: " + SUBFYL.Agt_Code + 
                (IF SUBFYL.IntrodAgt = "" THEN "" ELSE " Introducer: " + SUBFYL.IntrodAgt).
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
      RUN SysLog IN DQ-LIB1 (LC_Work).
      RUN DBSysLog IN DQ-LIB1 ("U/W","Commission",20,LC_Work).  
      LC_Work = "".
   END.
   ASSIGN CURRENT-WINDOW = THIS-PROCEDURE:CURRENT-WINDOW.
   APPLY "ENTRY" TO UNPAID-BRW.
   APPLY "VALUE-CHANGED" TO UNPAID-BRW.
END.
RETURN "".
