/* Facultative Accounts Definition */
ASSIGN LC_LocalFacAcc = "FAC-LOCAL"
       LC_IntlFacAcc  = "FAC-INTL".
CASE GC_CoDir:
     WHEN "NISR" THEN DO:
          ASSIGN LC_LocalFacAcc = LC_LocalFacAcc + 
                                  (IF INDEX("LH",PRODUCT.Category) = 0 THEN "-N" ELSE "")
                 LC_IntlFacAcc  = LC_IntlFacAcc  + 
                                  (IF INDEX("LH",PRODUCT.Category) = 0 THEN "-N" ELSE "").
      END.
     WHEN "AROPE" THEN DO:
          ASSIGN LC_LocalFacAcc = LC_LocalFacAcc + 
                                  (IF INDEX("L",PRODUCT.Category) = 0 THEN "-N" ELSE "")
                 LC_IntlFacAcc  = LC_IntlFacAcc  + 
                                  (IF INDEX("L",PRODUCT.Category) = 0 THEN "-N" ELSE "").
      END.
     OTHERWISE DO:
      END.
END CASE.
