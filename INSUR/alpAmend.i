/*    File: insur\ALPAmend.i
   Purpose: ALP Amendment update on sma file 
*/

IF PRODUCT.ALProduct THEN DO:
   FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO  NO-ERROR.
   IF AVAILABLE SMAALP AND NUM-ENTRIES(smaalp.KSRparam) > 5 THEN DO:
      IF LL_Amendment THEN DO:
         IF INDEX("1Y",ENTRY (5,smaalp.KSRparam,"|")) > 0 THEN DO:
            ASSIGN ENTRY (1,smaalp.KSRparam,"|") = POLCOM.Pay_Frq
                   ENTRY (2,smaalp.KSRparam,"|") = STRING(POLCOM.Net_Frq)
                   ENTRY (3,smaalp.KSRparam,"|") = STRING(SMAALP.VarRate)
                   ENTRY (4,smaalp.KSRparam,"|") = STRING(SMAALP.PayPrd).
         END.
         IF INDEX("1N",ENTRY (5,smaalp.KSRparam,"|")) > 0 THEN DO:
            ASSIGN ENTRY (1,smaalp.KSRparam,"|") = ""
                   ENTRY (2,smaalp.KSRparam,"|") = STRING(0)
                   ENTRY (3,smaalp.KSRparam,"|") = STRING(0)
                   ENTRY (4,smaalp.KSRparam,"|") = STRING(0).
         END.
         IF INDEX("YN",ENTRY (5,smaalp.KSRparam,"|")) > 0 THEN ENTRY (5,smaalp.KSRparam,"|") = "1".
         IF INDEX("YN",ENTRY (6,smaalp.KSRparam,"|")) > 0 THEN ENTRY (6,smaalp.KSRparam,"|") = "1".
      END.
   END.
   IF AVAILABLE SMAALP and SMAALP.PLAMD AND LL_Amendment THEN DO:
      ASSIGN SMAALP.PLAMD = NO.
   END.
END.

