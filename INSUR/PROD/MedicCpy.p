/*   File: insur\prod\MDICopy.p
  Purpose: Copy Medical Individual SMA Record
*/

DEF INPUT PARAMETER PI_FromSerNo AS INT  NO-UNDO.
DEF INPUT PARAMETER PI_ToSerNo   AS INT  NO-UNDO.
DEF INPUT PARAMETER PL_Policy    AS LOG  NO-UNDO.

DEF VAR LI_Work                  AS INT  NO-UNDO.
DEF VAR LD_EntryDate             AS DATE NO-UNDO.
DEF VAR LD_NewEntryDate          AS DATE NO-UNDO.
DEF VAR LL_AdjEntryDate          AS LOG  NO-UNDO.
DEF VAR LD_Date                  AS DATE NO-UNDO.

DEF BUFFER B-MSMADEP FOR MSMADEP.

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR"
   ON QUIT  UNDO, RETURN "ERROR"
   ON STOP  UNDO, RETURN "ERROR":
   LL_AdjEntryDate = no.
   IF PL_Policy THEN DO:
      FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_ToSerNo NO-LOCK NO-ERROR.
        IF NOT AVAILABLE POLCOM THEN UNDO, RETURN "ERROR".
      ASSIGN LD_NewEntryDate = POLCOM.Inception
             LI_Work         = POLCOM.Policy_Seq MODULO 100
             LL_AdjEntryDate = (LI_Work = 0).    /* Renewal */
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "ERROR".
   END.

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
                   
       IF LL_AdjEntryDate THEN DO:
          B-MSMADEP.EntryDate = LD_NewEntryDate.
          IF B-MSMADEP.DOB_Month > 0 THEN DO:
             IF B-MSMADEP.DOB_Day > 0 THEN
                ASSIGN LD_DATE = DATE(B-MSMADEP.DOB_Month, B-MSMADEP.DOB_Day, B-MSMADEP.DOB_Year).
             ELSE
                ASSIGN LD_DATE = DATE(B-MSMADEP.DOB_Month, 1, B-MSMADEP.DOB_Year).
             RUN lib\Get-Age.p (LD_Date, B-MSMADEP.EntryDate, PRODUCT.AgeMode,
                                OUTPUT LI_Work).
             ASSIGN B-MSMADEP.Age = LI_Work.
          END.
          ELSE DO:
            ASSIGN B-MSMADEP.Age = YEAR(B-MSMADEP.EntryDate) - B-MSMADEP.DOB_Year.
          END.
       END.

       /* If we're creating a New Bus. Proposal then we set DOB to 0
       IF NOT PL_Policy THEN
          ASSIGN B-MSMADEP.DOB_Day   = 0
                 B-MSMADEP.DOB_Month = 0
                 B-MSMADEP.DOB_Year  = 0. */
   END.
END.
RETURN "".

/* eof insur\prod\MDICopy.p */
