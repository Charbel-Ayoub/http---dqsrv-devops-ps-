IF TRIM(PRODUCT.TemplateCode) = "MFP" THEN DO:
   MESSAGE "You Are Not Allow To Run This Process" SKIP(1)
           "With Motor Group Products" VIEW-AS ALERT-BOX Error.
   RETURN.
END.
