/*   File: insur\prod\SNA\CILCopy.p
  Purpose: Copy Medical Individual SMA Record
*/

DEF INPUT PARAMETER PI_FromSerNo AS INT  NO-UNDO.
DEF INPUT PARAMETER PI_ToSerNo   AS INT  NO-UNDO.
DEF INPUT PARAMETER PL_Policy    AS LOG  NO-UNDO.

DEF BUFFER B-MSMADEP FOR MSMADEP.

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR":
   FOR EACH MSMADEP WHERE MSMADEP.PRODUCT   = "MDI"
                      AND MSMADEP.Policy_No = PI_FromSerNo NO-LOCK:
       /* If we're creating a New Bus. Proposal then we copy only the Self
          Insured, otherwise we copy all records */
       IF NOT PL_Policy AND
          MSMADEP.DepRelation <> "0" THEN NEXT.

       CREATE B-MSMADEP.
       BUFFER-COPY   MSMADEP
                TO B-MSMADEP
            ASSIGN B-MSMADEP.Policy_No = PI_ToSerNo.
       /* If we're creating a New Bus. Proposal then we set DOB to 0 */
       IF NOT PL_Policy THEN
          ASSIGN B-MSMADEP.DOB_Day   = 0
                 B-MSMADEP.DOB_Month = 0
                 B-MSMADEP.DOB_Year  = 0.
   END.
END.
RETURN "".

/* eof insur\prod\SNA\CILCopy.p */
