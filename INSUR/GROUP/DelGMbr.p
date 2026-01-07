/*   File: insur\group\DelGMbr.p
  Purpose: Delete a Group Member */

DEF PARAMETER BUFFER GRPMBR FOR GRPMBR.

DO TRANSACTION 
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":

   FIND CURRENT GRPMBR EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GRPMBR THEN DO:
      IF LOCKED GRPMBR THEN DO:
         MESSAGE "Someone else is Locking this Member" SKIP(1)
                 "Please try sometimes later."(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      MESSAGE "Someone else Already Deleted this Member" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   FOR EACH MSMADEP WHERE MSMADEP.Product = "_GR"
                      AND MSMADEP.Policy  = GRPMBR.Grp_SerNo
                      AND MSMADEP.CertNo  = GRPMBR.Grp_CertNo
                      AND MSMADEP.RecType > "0"
                      AND MSMADEP.RecType < "D":
       IF GRPMBR.RecType = "1" THEN DO:
          FIND INSURED WHERE INSURED.Product = "_GR"
                         AND INSURED.Policy_No = GRPMBR.Grp_SerNo
                         AND INSURED.PIN       = MSMADEP.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF AVAILABLE INSURED THEN 
             DELETE INSURED.
       END.
       DELETE MSMADEP.
   END.
   IF GRPMBR.RecType = "1" THEN DO:
      FIND INSURED WHERE INSURED.Product = "_GR"
                     AND INSURED.Policy_No = GRPMBR.Grp_SerNo
                     AND INSURED.PIN       = GRPMBR.PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE INSURED THEN 
         DELETE INSURED.
   END.
   DELETE GRPMBR.
END.
RETURN "".
                   
