/*
   Update Error on POLSPCL and modify POlcom.status.
*/

DEF INPUT PARAMETER pi_polserno AS int NO-UNDO. 
DEF INPUT PARAMETER cMessage AS CHAR NO-UNDO. 
DEF VAR LI_DTStamp AS INT   NO-UNDO.
DEF VAR ll_Flag    AS LOG   NO-UNDO.


DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
   
   FIND polcom WHERE POLCOM.Pol_SerNo = pi_polserno NO-WAIT NO-ERROR.
   IF NOT AVAILABLE polcom THEN RETURN "Could Not find Polcom record".

   IF POLCOM.Status_Code = "F" THEN POLCOM.Status_Code ="9".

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
      ASSIGN POLCOM.Status_Code = "0"
             polcom.Status_date = TODAY.
   END.
   ELSE DO:
      IF AVAILABLE POLSPCL THEN DO:
         DELETE POLSPCL.
      END.
   END.   
END.
RETURN "".
