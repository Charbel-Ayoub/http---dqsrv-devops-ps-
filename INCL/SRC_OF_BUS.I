/*------------------------------------------------------------------------------
  Purpose: Check if it is a third party issuer product in order to treat it as direct business
------------------------------------------------------------------------------*/

FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
             AND CODES.Code     = "_PRODUCT-TP-ISSUER" NO-LOCK NO-ERROR.

IF NOT AVAILABLE CODES THEN DO:
   ASSIGN LL_TPProd = false.
END.
ELSE DO:
   LL_TPProd = (IF LOOKUP({1}, CODES.Eng_Full) = 0 THEN NO ELSE YES).
END.
