/*    File: acc\ChkPaym.p
   Purpose: Check that Payments are in Oder of Inception date 
   Used in: acc\PayBPin.w
*/
DEF INPUT PARAMETER cProduct   AS CHAR   NO-UNDO.
DEF INPUT PARAMETER iPolicyNo  AS INT    NO-UNDO.
DEF INPUT PARAMETER iSerialNo  AS INT    NO-UNDO.
DEF INPUT PARAMETER cFullRefer AS CHAR   NO-UNDO.
{incl\sysvar.i}

DEF SHARED TEMP-TABLE UNPSOA NO-UNDO LIKE UNPSOA.
DEF BUFFER B-SUBFYL FOR SUBFYL.
DEF VAR LL_Override  AS LOG  NO-UNDO.
DEF VAR LC_Work      AS CHAR NO-UNDO.
DEF VAR LL_Inception AS LOG  NO-UNDO.

FIND PRODUCT WHERE PRODUCT.Product = cProduct NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN DO:
   MESSAGE "Could Not Find Product Record:" cProduct SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
IF PRODUCT.Category = "M" THEN RETURN "".

RUN lib\CanDoit.p("PAYBPIN", "Override-Order", OUTPUT LL_Override).

FIND SUBFYL WHERE SUBFYL.Sub_SerNo = iSerialNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SUBFYL THEN DO:
   MESSAGE "Could Not Find Subscription Record s/n:" iSerialNo SKIP
           "For Policy:" cProduct "/" TRIM(STRING(iPolicyNo)) SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
LL_Inception = INDEX("LH", PRODUCT.Category) > 0.
FOR EACH UNPSOA WHERE UNPSOA.OCPaid = 0
                  AND UNPSOA.OCAmount <> 0
                  AND (UNPSOA.ReferCode = "POL#" OR
                       UNPSOA.ReferCode = "REF#")
                  AND UNPSOA.Product = cProduct
                  AND UNPSOA.Policy_No = iPolicyNo NO-LOCK:
    FIND B-SUBFYL WHERE B-SUBFYL.Sub_SerNo = UNPSOA.SerialNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-SUBFYL THEN DO:
       MESSAGE "Subscription of:" UNPSOA.FullRefer "Was NOT Found!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
    END.
    
    IF LL_Inception THEN DO:
       IF B-SUBFYL.Inception < SUBFYL.Inception THEN DO:
          LC_Work = (IF LL_Override
                        THEN "THIS IS JUST A WARNING"
                        ELSE "YOU CANNOT SETTLE AS ENTERED!").
          MESSAGE "Premium:" UNPSOA.FullRefer SKIP
                  "   Period:" STRING(B-SUBFYL.Inception,"99/99/9999")
                             "-"  STRING(B-SUBFYL.Expiry,"99/99/9999") SKIP(1)
                       "          MUST BE SETTLED BEFORE" SKIP(1)
                  "Premium:" cFullRefer SKIP
                  "   Period:" STRING(SUBFYL.Inception,"99/99/9999")
                             "-"  STRING(SUBFYL.Expiry,"99/99/9999") SKIP(1)
                  LC_Work SKIP(1)
             VIEW-AS ALERT-BOX WARNING.
         IF NOT LL_Override THEN 
            RETURN "ERROR".
         ELSE 
            RETURN "OVERRIDE".
       END.
    END.
    ELSE DO:
       IF B-SUBFYL.Issued < SUBFYL.Issued THEN DO:
          LC_Work = (IF LL_Override
                        THEN "THIS IS JUST A WARNING"
                        ELSE "YOU CANNOT SETTLE AS ENTERED!").
          MESSAGE "Premium:" UNPSOA.FullRefer SKIP
                  "   Issued:" STRING(B-SUBFYL.Issued,"99/99/9999")SKIP(1)
                       "          MUST BE SETTLED BEFORE" SKIP(1)
                  "Premium:" cFullRefer SKIP
                  "   Issued:" STRING(SUBFYL.Issued,"99/99/9999") SKIP(1)
                  LC_Work SKIP(1)
             VIEW-AS ALERT-BOX WARNING.
         IF NOT LL_Override THEN 
            RETURN "ERROR".
         ELSE 
            RETURN "OVERRIDE".
       END.
    END.
END.
RETURN "".
