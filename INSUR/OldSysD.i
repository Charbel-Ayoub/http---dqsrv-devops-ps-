/* Check Old System Policy Rates Date */
IF POLCOM.OldSystem THEN DO:
   FIND CYRATES WHERE CYRATES.Fiscal_Year = STRING(YEAR(LD_CYDate),"9999")
                  AND CYRATES.Cur_Code    = POLCOM.Cur_Code 
                  AND CYRATES.Cur_Month   = Month(LD_CYDate) NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CYRATES THEN DO:
      IF {1} <> "View" THEN 
         MESSAGE "No C/Y Rates were Found for:" LD_CYDate SKIP(1)
                 "Today's Rates are Considered." SKIP
            VIEW-AS ALERT-BOX WARNING.
      ASSIGN LD_CYDate = TODAY.
   END.
END.
