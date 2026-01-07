/* insur\GetPolicyIssued.i */

DEF VAR LL_End AS LOG NO-UNDO.
DEF VAR dPolIssueDate AS DATE NO-UNDO.
DEF VAR LC_PolSeq AS CHAR NO-UNDO.
DEF BUFFER X-POLCOM FOR POLCOM.

IF SUBSTR(STRING(C-POLCOM.Policy_Seq, "9999"),3) = "00" THEN LL_End = no.
                                                        ELSE LL_End = yes.
IF LL_END = yes THEN DO:
   LC_PolSeq = SUBSTR(STRING(C-POLCOM.Policy_Seq, "9999"),1,2) + "00".
   FIND X-POLCOM WHERE X-POLCOM.Rec_Type   = "2" 
                   AND X-POLCOM.Product    = C-POLCOM.Product  
                   AND X-POLCOM.Policy_No  = C-POLCOM.Policy_no
                   AND X-POLCOM.Policy_Seq = INT(LC_PolSeq)
               NO-LOCK NO-ERROR.
   IF NOT AVAILABLE X-POLCOM THEN DO: 
      IF LOOKUP(C-POLCOM.Product, "GRL,GRH,GRA") = 0 THEN DO:
         FIND X-POLCOM WHERE X-POLCOM.Pol_Serno = SUBFYL.Pol_Serno NO-LOCK NO-ERROR.
         IF NOT PRODUCT.Open_Cover THEN DO:
            dPolIssueDate = X-POLCOM.Issued.
         END.
         ELSE DO:
            dPolIssueDate = X-POLCOM.Issued.
         END.
      END.
      ELSE DO:
         FIND X-POLCOM WHERE X-POLCOM.Pol_Serno = SUBFYL.Pol_Serno NO-LOCK NO-ERROR.
         dPolIssueDate = X-POLCOM.Issued.
      END.
   END.
   ELSE DO:
      dPolIssueDate = X-POLCOM.Issued.
   END.
END.
ELSE DO:
   dPolIssueDate = C-POLCOM.Issued.
END.
