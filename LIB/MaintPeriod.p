/* =======================================================================
      FILE: lib\MaintPeriod.p
   PURPOSE: Get Policy Maintenance Period if Any.
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Product  LIKE POLCOM.Product   NO-UNDO.
DEF INPUT  PARAMETER P_PolSerNo LIKE POLCOM.Pol_SerNo NO-UNDO.
DEF INPUT  PARAMETER P_SMANo    LIKE POLSDATA.SMA_No  NO-UNDO.
DEF OUTPUT PARAMETER P_Period   AS INT NO-UNDO.

ASSIGN P_Period = 0.
FIND CODES WHERE CODES.Tbl_Name = "_PRODUCT-EXTENDED"
             AND CODES.Code     = "MAINT-PERIOD" NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CODES THEN RETURN "".
IF LOOKUP(P_Product, CODES.Eng_Full) = 0 THEN RETURN "". 
IF CODES.Eng_Short = "" OR
   INTEGER(CODES.Eng_Short) = 0 THEN RETURN "".

FIND POLSDATA WHERE POLSDATA.Pol_SerNo = P_PolSerNo
                AND POLSDATA.SMA_No    = P_SMANo 
                AND POLSDATA.FieldNo   = INT(CODES.Eng_Short) NO-LOCK NO-ERROR.
IF NOT AVAILABLE POLSDATA THEN RETURN "".
P_Period = INTEGER(POLSDATA.FieldValue) NO-ERROR.
IF ERROR-STATUS:ERROR THEN RETURN "".
P_Period = P_Period * 30.
  
RETURN "".

/* EOF lib\MainPeriod.p */
