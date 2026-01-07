PROCEDURE UpdateError:
DEF INPUT PARAMETER cMessage AS CHAR NO-UNDO. 
DEF VAR LI_DTStamp AS INT   NO-UNDO.
DEF VAR ll_Flag    AS LOG   NO-UNDO.
DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType   = "9"   /* Error */
                  AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-ERROR.
   IF cMessage <> ""  THEN DO:
      IF NOT AVAILABLE POLSPCL THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                POLSPCL.RecType     = "9"
                POLSPCL.RecNo       = 0
                POLSPCL.UserDefined = yes.
      END.
      ASSIGN POLSPCL.Details = cMessage.
      POLSPCL.UserDefined = yes.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "9"   /* Error */
                     AND POLSPCL.RecNo     = 0 NO-LOCK NO-ERROR.
      IF NOT LOCKED polcom THEN DO:
         FIND CURRENT polcom EXCLUSIVE-LOCK.
         ll_flag = TRUE.
      END.
      ASSIGN POLCOM.Status_Code = "0"
             polcom.Status_date = TODAY.
         IF ll_flag THEN FIND CURRENT polcom NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      IF AVAILABLE POLSPCL THEN DO:
         DELETE POLSPCL.
      END.
   END.   
END.
RETURN "".
END PROCEDURE.
