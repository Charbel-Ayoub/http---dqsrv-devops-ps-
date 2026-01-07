/*   File: insur\SeekProdStr.i
  Purpose: Read PRODSTR Record taking into account the Fleet Policy Condition
*/
IF CAN-FIND(FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                       AND FLEETDET.Product  = POLCOM.Product
                       AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK) THEN DO:
   FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                   AND FLEETDET.Product  = POLCOM.Product
                   AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF AVAILABLE FLEETDET THEN DO:
      FIND PRODSTR WHERE PRODSTR.Product = TRIM(POLCOM.Product) + "-" + TRIM(STRING(FLEETDET.Pol_SerNo))
                     AND PRODSTR.Str_No  = FLEETDET.FleetSeq NO-LOCK NO-ERROR.
   END.
END.
ELSE DO:
   FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                  AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
END.
 
