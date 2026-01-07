{incl\sysvar.i}


DEF VAR dToday      AS DATE NO-UNDO.
DEF VAR cTime       AS CHAR NO-UNDO.
DEF VAR cProgram    AS CHAR NO-UNDO.
DEF VAR cLogMsg     AS CHAR NO-UNDO.

{incl\GetProg.i}
{incl\InBatch.i no}

ASSIGN dToday = TODAY
       cTime  = STRING(TIME,"HH:MM").
       cLogMsg = "Batch Process Launched".
RUN DBSysLog IN DQ-LIB1 ("BM", "BATCH", 1, cLogMsg) NO-ERROR.
IF ERROR-STATUS:ERROR THEN DO:
   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.
   RUN DBSysLog IN DQ-LIB1 ("BM", "BATCH", 1, cLogMsg).
END.

REPEAT:
   FOR EACH SYSCAL WHERE SYSCAL.RecStatus = "0"   /* PENDING */
                     AND SYSCAL.Maturity <= dToday /* = TODAY */
                     AND SYSCAL.ToRun = yes       /* with a Program to Run */
                      NO-LOCK:
       IF SYSCAL.Maturity = dToday AND
          SYSCAL.ToRunTime > cTime THEN NEXT.
       cProgram = GetProgram(SYSCAL.RunProgram, GL_Develop).
       IF SEARCH(cProgram) = ? THEN NEXT.
       cLogMsg = "Running: " + cProgram.
       RUN DBSysLog IN DQ-LIB1 ("BM", "BATCH", 1, cLogMsg).
       /* RUN RunProgram. */
   END.
   PAUSE 5 NO-MESSAGE.
END.
cLogMsg = "Batch Process Stopped".
RUN DBSysLog IN DQ-LIB1 ("BM", "BATCH", 1, cLogMsg) NO-ERROR.
RETURN "".

PROCEDURE RunProgram:
DO:
   IF SYSCAL.PassParam = "" THEN DO:
      RUN VALUE(cProgram) (BUFFER SYSCAL).
   END.
   ELSE DO:
      RUN VALUE(cProgram) (BUFFER SYSCAL, SYSCAL.PassParam).
   END.
   RUN util\CalDone.p (BUFFER SYSCAL).
END.
RETURN "".
END PROCEDURE.
