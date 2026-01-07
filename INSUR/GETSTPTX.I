/*  File: {insur\GetStpTax.i {1} {2} {3} }
 Purpose: Get Stamps/Tax Rate 
   Where: {1} (S)tamps or (T)ax
          {2} Regulation No.
          {3) Decimal Returned Value
*/
FIND TAXRULES WHERE TAXRULES.Reg_Code = "{1}"
                AND TAXRULES.Reg_No   = {2} NO-LOCK NO-ERROR.
IF NOT AVAILABLE TAXRULES THEN DO:
   MESSAGE "Tax Rule [" + "{1}" + "-" + STRING({2},">>>9") + "] Not Found!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
{3} = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).
