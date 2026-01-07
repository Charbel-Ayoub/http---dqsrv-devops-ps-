DEF INPUT PARAMETER li_polserno AS INT NO-UNDO.

DEF VAR LC_Action  AS CHAR NO-UNDO.
DEF VAR LC_Program AS CHAR NO-UNDO.
DEF VAR LC_WORK    AS CHAR NO-UNDO.
DEF VAR LI_polNb   AS INT  NO-UNDO.
DEF VAR LC_Product AS CHAR NO-UNDO.
DEF VAR LC_Msg     AS CHAR NO-UNDO.
DEF VAR LC_polstat AS CHAR NO-UNDO.
DEF BUFFER B-PACKAGES FOR PACKAGES.

{incl\SYSVar.i}
{incl\GetProg.i}

   DELETE-BLOCK:
   DO ON ERROR UNDO DELETE-BLOCK, LEAVE DELETE-BLOCK:
      FIND POLCOM WHERE POLCOM.pol_serno = li_polserno EXCLUSIVE-LOCK NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         MESSAGE "Record is Currently Locked by Another User" SKIP
                 "Please, Try Sometimes Later.".
         UNDO DELETE-BLOCK, RETURN "".
      END.
      LC_Msg = "Proposal# " + TRIM(STRING(POLCOM.Proposal)) + 
               " of Policy# " + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) + 
               " Was DELETED.".
      IF num-entries(polcom.otherdata) > 9 THEN
         LC_polstat = entry(10,polcom.otherdata).

      ASSIGN LC_Product = polcom.product
             li_polNb   = polcom.policy_no
             LC_Action = "Delete"
             LC_Program = GetProgram("insur\PolDel.p", NO).
      
      /*IF LL_Package THEN DO:*/
      FIND PACKAGES WHERE PACKAGES.REC_TYPE  = POLCOM.REC_TYPE
                      AND PACKAGES.PRODUCT   = POLCOM.PRODUCT
                      AND PACKAGES.Policy_No = POLCOM.POLICY_NO NO-LOCK NO-ERROR.
      IF AVAIL PACKAGES THEN DO:
         FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
         IF NOT PRODUCT.Package THEN DO:
            MESSAGE "Proposal is a Member of a Package!" SKIP(1)
                    "You Must Delete the Main Proposal." SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
            UNDO DELETE-BLOCK, LEAVE DELETE-BLOCK.
         END.
         LC_Work = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)).
         FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = LC_Work NO-LOCK:
             FIND POLCOM WHERE POLCOM.Rec_Type = PACKAGES.Rec_Type
                           AND POLCOM.Product  = PACKAGES.Product
                           AND POLCOM.Policy_No = PACKAGES.Policy_No EXCLUSIVE-LOCK NO-ERROR.
             IF NOT AVAILABLE POLCOM THEN DO:
                MESSAGE "Package Proposal:" TRIM(PACKAGES.Product) "/" TRIM(STRING(PACKAGES.Policy_No)) "is Currently Locked by Another User" SKIP
                        "Please, Try Sometimes Later.".
                UNDO DELETE-BLOCK, LEAVE DELETE-BLOCK.
             END.
             RUN VALUE(LC_Program) (BUFFER POLCOM). /* DELETE POLICY TREE */
             LC_Work = RETURN-VALUE.
             IF LC_Work <> "" THEN UNDO DELETE-BLOCK, LEAVE DELETE-BLOCK.
             FIND B-PACKAGES WHERE RECID(B-PACKAGES) = RECID(PACKAGES) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
             IF NOT AVAILABLE B-PACKAGES THEN DO:
                MESSAGE "Could Not Lock Package Record to Delete!".
                UNDO DELETE-BLOCK, LEAVE DELETE-BLOCK.
             END.
             DELETE B-PACKAGES.
         END.
      END.
      ELSE DO:
         RUN VALUE(LC_Program) (BUFFER POLCOM).        /* DELETE POLICY TREE */
         ASSIGN LC_WORK = RETURN-VALUE.
      END.
   END. /*DO*/
   IF LC_WORK <> "" THEN DO:
      MESSAGE "Error [" LC_Work "]Occured - Proposal Was Not Deleted".
      UNDO, RETURN "".
   END.
   ELSE DO:
      FIND polcom WHERE polcom.rec_type = "1" AND polcom.product = LC_product 
                    AND polcom.policy_no = li_polNb AND polcom.STATUS_code = "A" EXCLUSIVE-LOCK NO-ERROR.
      IF AVAIL polcom THEN DO: 
         if LC_polstat <> "" then 
            ASSIGN polcom.STATUS_code = LC_polstat.
         else
            ASSIGN polcom.STATUS_code = "I".
      END.
   END.

   RUN value(getprogram("lib\DBSysLog.p",NO)) ("U/W", "DeleteProposal", 61, LC_Msg).




