/*   File: insur\group\DelGDpn.p
  Purpose: Delete a Group Dependant */

DEF PARAMETER BUFFER MSMADEP FOR MSMADEP.

DO TRANSACTION 
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":

   FIND CURRENT MSMADEP EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE MSMADEP THEN DO:
      IF LOCKED MSMADEP THEN DO:
         MESSAGE "Someone else is Locking this Dependant" SKIP
                 "Please try sometimes later."
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      MESSAGE "Someone else Already Deleted this Dependant" SKIP
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FIND INSURED WHERE INSURED.Product = "_GR"
                  AND INSURED.Policy_No = MSMADEP.Policy
                  AND INSURED.PIN       = MSMADEP.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE INSURED THEN DELETE INSURED.
   DELETE MSMADEP.
END.
RETURN "".
                   
