/*   File: insur\group\AddGMbr.p
  Purpose: Add a New Group Member */

DEF PARAMETER BUFFER GROUPS FOR GROUPS.
DEF PARAMETER BUFFER GRPPOL FOR GRPPOL.
DEF OUTPUT PARAMETER PR-NEWREC AS RECID NO-UNDO.
DEF VAR LI_CertNo              AS INT   NO-UNDO.

DO TRANSACTION 
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":

   FIND LAST GRPMBR WHERE GRPMBR.Grp_SerNo = GROUPS.Grp_SerNo 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GRPMBR THEN DO:
      IF LOCKED GRPMBR THEN DO:
         MESSAGE "Someone else is Locking Needed Resource" SKIP
                 "Please try sometimes later."
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
      ASSIGN LI_CertNo = 1.
   END.
   ELSE DO:
      ASSIGN LI_CertNo = GRPMBR.Grp_CertNo + 1.
   END.
   CREATE GRPMBR.
   ASSIGN GRPMBR.Grp_SerNo   = GROUPS.Grp_SerNo
          GRPMBR.Grp_Serial  = GRPPOL.Grp_Serial
          GRPMBR.Grp_CertNo  = LI_CertNo
          GRPMBR.RecType     = "1"          /* New */
          GRPMBR.Entry_Date  = (IF GROUPS.Grp_Offer 
                                   THEN GRPPOL.Inception
                                   ELSE TODAY)
          GRPMBR.Status_Date = GRPMBR.Entry_Date
          GRPMBR.MbrName     = "||||"
          PR-NEWREC          = RECID(GRPMBR).
END.
RETURN "".
                   
