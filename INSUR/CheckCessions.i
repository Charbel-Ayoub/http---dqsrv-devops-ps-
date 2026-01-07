
PROCEDURE CheckCessions: 

DEF VAR LC_CessStatus AS CHAR NO-UNDO.
DEF VAR dSumAtRisk AS DEC NO-UNDO.

/*IF LI_UWLevel < 2 AND 
   POLCOM.UW_Eval < PRODUCT.Eval_Limit THEN DO:
   ASSIGN POLCOM.Status_Code = "4"
          POLCOM.Status_Date = TODAY.
   RETURN "".
END.*/

ASSIGN  LC_CessStatus = "".
FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                  AND CESSION.Policy_No = POLCOM.Policy_No
                  AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo,
   EACH PRODRI  WHERE PRODRI.Class_Code = CESSION.Class_Code 
                  AND PRODRI.Product    = CESSION.Product NO-LOCK:
   dSumAtRisk = ROUND((CESSION.Sum_at_Risk * LD_CYConvRate), 0).
   IF dSumAtRisk > PRODRI.TTYShieldLimit and PRODRI.TTYShieldLimit <> 0 THEN
      ASSIGN CESSION.CessStatus = "1".
   LC_CessStatus = LC_CessStatus + CESSION.CessStatus.
END.

IF INDEX(LC_CessStatus, "8") > 0 THEN           /* Rejected */
  ASSIGN POLCOM.Status_Code = "R".                /* Reject Proposal */
ELSE DO:
  IF INDEX(LC_CessStatus, "2") > 0 THEN        /* Waiting for R/I */
     ASSIGN POLCOM.Status_Code = (IF GC_CoDir = "AMI"
                                     THEN "9"
                                     ELSE "5"). /* Send to 3rd U/W */
  ELSE DO:
     IF INDEX(LC_CessStatus, "1") > 0 THEN     /* Needs Facultative */
        ASSIGN POLCOM.Status_Code = "6".          /* Send to 3rd U/W */
     ELSE DO:
        IF INDEX(LC_CessStatus, "0") > 0 THEN  /* Pending */
           ASSIGN POLCOM.Status_Code = "3".       /* Needs Evaluation */
        ELSE
           ASSIGN POLCOM.Status_Code = "9".       /* Ready to Issue */
     END.
  END.
END.
POLCOM.Status_Date = TODAY.
RETURN "".
END PROCEDURE.
