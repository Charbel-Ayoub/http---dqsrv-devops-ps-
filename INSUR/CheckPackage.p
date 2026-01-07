/*   File: insur\CheckPackage.p
  Purpose: Check if Policies Member of a Package are Compatible */
  

DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.

DEF VAR cMainPolicy AS CHAR NO-UNDO.
DEF VAR cPol AS CHAR NO-UNDO.
DEF VAR cMain AS CHAR NO-UNDO.
DEF VAR cFlag AS CHAR NO-UNDO.

DEF BUFFER B-POLCOM   FOR POLCOM.

DO WITH FRAME MAIN-FRAME:
   FIND PACKAGES WHERE PACKAGES.Rec_Type = POLCOM.Rec_Type
                   AND PACKAGES.Product = POLCOM.Product
                   AND PACKAGES.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PACKAGES THEN RETURN "".
   ASSIGN cMainPolicy = PACKAGES.MainPolicyNo
          cFlag = (IF PACKAGES.MainFlag = "0" THEN "1" ELSE "0")
          cMain = POLCOM.Rec_Type + "/" + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)).
   FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy 
                       AND PACKAGES.Product <> POLCOM.Product NO-LOCK:
       cPol = PACKAGES.Rec_Type + "/" + TRIM(PACKAGES.Product) + "/" + TRIM(STRING(PACKAGES.Policy_No)).
       FIND B-POLCOM WHERE B-POLCOM.Rec_Type = PACKAGES.Rec_Type
                       AND B-POLCOM.Product  = PACKAGES.Product
                       AND B-POLCOM.Policy_NO = PACKAGES.Policy_No NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-POLCOM THEN RETURN "PKGPOL-" + cPol + "-MISSING".
       IF B-POLCOM.Rec_Type = "1" AND
          B-POLCOM.Status_Code = "A" THEN DO:
          FIND B-POLCOM WHERE B-POLCOM.Rec_Type = "0"
                          AND B-POLCOM.Product  = PACKAGES.Product
                          AND B-POLCOM.Policy_NO = PACKAGES.Policy_No NO-LOCK NO-ERROR.
          IF NOT AVAILABLE B-POLCOM THEN RETURN "PKGPROP-" + cPol + "-MISSING".
       END.
       RUN CompareData.
       IF RETURN-VALUE <> "" THEN DO:
          RETURN (cMain + "-DIFF-" + cPol + "[" + RETURN-VALUE + "]").
       END.
   END.
END.
RETURN "".

PROCEDURE CompareData:
DO:

 IF PACKAGES.MainFlag <> cFlag THEN DO:
   IF POLCOM.AB_Ref <> B-POLCOM.AB_Ref OR
      POLCOM.AB_Share <> B-POLCOM.AB_Share OR
      POLCOM.Acc_PIN <> B-POLCOM.Acc_PIN OR
      POLCOM.Acc_PIN_Seq <> B-POLCOM.Acc_PIN_Seq OR
      POLCOM.Adr_Seq <> B-POLCOM.Adr_Seq OR
      POLCOM.Agt_Area <> B-POLCOM.Agt_Area OR
      POLCOM.Agt_Code <> B-POLCOM.Agt_Code OR
      POLCOM.Agt_Type <> B-POLCOM.Agt_Type OR
      POLCOM.CC_Seq <> B-POLCOM.CC_Seq OR
      POLCOM.Col_Code <> B-POLCOM.Col_Code OR
      POLCOM.Computation <> B-POLCOM.Computation OR
      POLCOM.Cur_Code <> B-POLCOM.Cur_Code OR
      POLCOM.Expiry <> B-POLCOM.Expiry OR
      POLCOM.Inception <> B-POLCOM.Inception OR
      POLCOM.InsPIN <> B-POLCOM.InsPIN OR
      POLCOM.IntrodAgt <> B-POLCOM.IntrodAgt OR
      POLCOM.Lang <> B-POLCOM.Lang  OR
      POLCOM.Level <> B-POLCOM.Level OR
      POLCOM.Pay_Frq <> B-POLCOM.Pay_Frq  OR
      POLCOM.Pay_Mode <> B-POLCOM.Pay_Mode OR
      POLCOM.PIN <> B-POLCOM.PIN OR
      POLCOM.PolicyName <> B-POLCOM.PolicyName OR
      POLCOM.PremFormat <> B-POLCOM.PremFormat OR
      POLCOM.PropSigned <> B-POLCOM.PropSigned OR
      POLCOM.Src_of_Bus <> B-POLCOM.Src_of_Bus OR
      POLCOM.StpExempt <> B-POLCOM.StpExempt OR
      POLCOM.Who_Pays <> B-POLCOM.Who_Pays THEN RETURN "DIF-DATA".
 END.   
   FIND SMALIFE WHERE SMALIFE.Pol_SerNo = POLCOM.Pol_SerNo
                  AND SMALIFE.SMA_No = 1 NO-LOCK NO-ERROR.
   IF AVAILABLE SMALIFE THEN DO:
      IF SMALIFE.PIN <> POLCOM.InsPIN THEN RETURN "LIFE-DIFF-INSPIN".
      FIND SMAPA WHERE SMAPA.Pol_SerNo = B-POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
      IF AVAILABLE SMAPA THEN DO:
         IF SMAPA.InsDOB <> SMALIFE.InsDOB THEN RETURN "LIFE-PA-DIFF-DOB".
         IF SMAPA.Prof_Code <> SMALIFE.Prof_Code THEN RETURN "LIFE-PA-DIFF-PROF".
      END.
   END.
   ELSE DO:
      FIND SMAPA WHERE SMAPA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
      IF AVAILABLE SMAPA THEN DO:
         FIND SMALIFE WHERE SMALIFE.Pol_SerNo = B-POLCOM.Pol_SerNo
                        AND SMALIFE.SMA_No = 1 NO-LOCK NO-ERROR.
         IF AVAILABLE SMALIFE THEN DO:
            IF SMAPA.InsDOB <> SMALIFE.InsDOB THEN RETURN "PA-LIFE-DIFF-DOB".
            IF SMAPA.Prof_Code <> SMALIFE.Prof_Code THEN RETURN "PA-LIFE-DIFF-PROF".
         END.
      END.
   END.
END.
RETURN "".
END PROCEDURE.
