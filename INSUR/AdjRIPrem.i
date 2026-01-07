
/* insur\AdjRIPrem.i - Adjust R/I Premium with Issued Net Premium? */
      IF GC_Codir = "MedGulf" THEN DO:
         LL_AdjRI = no.
         IF (LOOKUP(PRODUCT.Category, "L,H") > 0) THEN
            LL_AdjRI = no.
      END.
      IF LOOKUP("NO-RIADJ", PRODUCT.ProductScope) > 0 OR
         LOOKUP("NO-RI", PRODUCT.ProductScope) > 0 OR
         LOOKUP("FRQ-RI", PRODUCT.ProductScope) > 0 THEN DO:
         LL_AdjRI = no.
      END.
